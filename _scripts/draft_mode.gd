extends Node

#===================================================================================================
# DRAFT MODE (autoload "DraftMode")
#===================================================================================================
#The player drafts a deck by picking 1 of 3 random cards, DECK_SIZE times. Then NPCs draft their own
#decks with the very same rules, and the player has to beat them all in a row. Winning gives the
#player one copy of every drafted card.
#
#This script has all the rules and the session data. The screens are draft_scene.gd (the picks) and
#draft_tournament.gd (the opponents, results and reward). All tunable values are in draft_config.gd.
#
#The session is a plain Dictionary in PlayerData.draft_session, saved with the rest of the save file:
#  version             : int, format of this dictionary
#  config              : the draft_config.gd values used when this draft started
#  state               : "drafting", "tournament", "won" or "lost" ("" or empty dict = no draft)
#  player_deck         : card IDs picked by the player, in pick order
#  player_deck_rarity  : the rarity each of those picks was offered with
#  options             : card IDs offered in the current round
#  options_rarity      : the rarity each option was rolled with
#  opponents           : [{name, deck, intelligence}], in the order they are fought
#  opponent_index      : the opponent the player has to beat next
#  in_duel             : true while a draft duel is being played
#  last_result         : "win"/"lose" of the last duel, until the player sees its results screen
#  reward_granted      : true once the drafted cards were added to the trunk (never granted twice)
#  reward_summary      : {added:{ID:copies}, overflow:int, starchips:int}
#===================================================================================================

const DraftConfig = preload("res://_scripts/draft_config.gd")
const SESSION_VERSION : int = 1
const RARITIES : Array = ["C", "R", "SR", "UR", "MR"] #from lowest to highest
const BASE_RARITIES : Array = ["C", "R", "SR", "UR"] #rarities the NPC lists use. "MR" (Mega Rare) is every
#card of the pool that has an overframe (see overframes.gd): picking one gives its overframe version.
const RETURN_SCENE : String = "draft_tournament" #PlayerData.scene_to_return_after_duel during draft duels

#Built the first time it's needed (see build_card_pool)
var card_rarity : Dictionary = {} #card ID -> rarity
var cards_by_rarity : Dictionary = {} #rarity -> [card IDs]
var pool_built_for : String = "" #which pool settings 'card_rarity' was built with

var rng : RandomNumberGenerator = RandomNumberGenerator.new()
var fusion_checker = null #instance of fusions.gd, used by the NPCs to look for fusions
var fusion_cache : Dictionary = {} #"ID_ID" -> fusion result ID or ""

func _ready():
	rng.randomize()

#===================================================================================================
# SESSION
#===================================================================================================
func session() -> Dictionary:
	if typeof(PlayerData.draft_session) != TYPE_DICTIONARY:
		PlayerData.draft_session = {}
	return PlayerData.draft_session

func get_state() -> String:
	return String(session().get("state", ""))

func has_session() -> bool:
	return get_state() != ""

#A draft is still being played (drafting or in the tournament)
func is_in_progress() -> bool:
	return get_state() in ["drafting", "tournament"]

func config() -> Dictionary:
	var cfg = session().get("config", {})
	if typeof(cfg) != TYPE_DICTIONARY or cfg.empty():
		return DraftConfig.as_dictionary()
	return cfg

func deck_size() -> int:
	return int(config().get("deck_size", DraftConfig.DECK_SIZE))

func opponent_count() -> int:
	return session().get("opponents", []).size()

#Start a brand new draft. Whatever draft was there before is replaced (its reward, if any, was already given).
#'custom_config' lets future formats use different values, see draft_config.gd.
func start_new_draft(custom_config : Dictionary = {}) -> bool:
	if is_in_progress():
		push_warning("DraftMode: a draft is already in progress, it will be replaced")

	var cfg : Dictionary = DraftConfig.as_dictionary()
	for key in custom_config.keys():
		cfg[key] = custom_config[key]

	build_card_pool(cfg)
	if card_rarity.empty():
		push_error("DraftMode: the card pool is empty, can't start a draft")
		return false

	PlayerData.draft_session = {
		"version" : SESSION_VERSION,
		"config" : cfg,
		"state" : "drafting",
		"started_at" : OS.get_unix_time(),
		"player_deck" : [],
		"player_deck_rarity" : [],
		"options" : [],
		"options_rarity" : [],
		"opponents" : [],
		"opponent_index" : 0,
		"in_duel" : false,
		"last_result" : "",
		"reward_granted" : false,
		"reward_summary" : {},
	}
	roll_new_options()
	save_now()
	return true

#Makes sure a session loaded from the save file is usable. Called after loading the game.
func validate_session():
	var s = PlayerData.draft_session
	if typeof(s) != TYPE_DICTIONARY or s.empty():
		PlayerData.draft_session = {}
		return

	var required = ["state", "player_deck", "options", "opponents", "opponent_index", "reward_granted"]
	for key in required:
		if not s.has(key):
			push_warning("DraftMode: saved draft is missing '" + key + "', discarding it")
			PlayerData.draft_session = {}
			return

	#JSON turns every number into a float, turn them back
	s.opponent_index = int(s.opponent_index)
	s.player_deck = clean_card_list(s.player_deck)
	s.options = clean_card_list(s.options)
	if not s.has("player_deck_rarity") or s.player_deck_rarity.size() != s.player_deck.size():
		s.player_deck_rarity = []
		for card_id in s.player_deck:
			s.player_deck_rarity.append(get_rarity(card_id))
	s.options_rarity = []
	for card_id in s.options:
		s.options_rarity.append(get_rarity(card_id))
	for opponent in s.opponents:
		opponent.deck = clean_card_list(opponent.get("deck", []))
		if typeof(opponent.get("deck_of")) != TYPE_DICTIONARY: #drafts saved before NPCs could use Mega Rares
			opponent["deck_of"] = {}
		opponent.intelligence = float(opponent.get("intelligence", 0.5))

	#Fix the state if something is off
	match String(s.state):
		"drafting":
			if s.player_deck.size() >= deck_size():
				finish_draft()
			elif s.options.size() == 0:
				roll_new_options()
		"tournament":
			if s.opponents.size() == 0:
				generate_opponents()
			for opponent in s.opponents:
				if opponent.deck.size() != deck_size():
					push_warning("DraftMode: " + String(opponent.get("name", "?")) + " had an invalid deck, drafting a new one")
					opponent.deck_of = {}
					opponent.deck = draft_npc_deck(float(opponent.intelligence), opponent.deck_of)
			if s.opponent_index >= s.opponents.size():
				s.state = "won"
		"won":
			#Save was interrupted between the last win and the reward: give it now (only once)
			grant_reward()
		"lost":
			pass
		_:
			PlayerData.draft_session = {}

#Removes unknown card IDs and fixes their format (some lists use "0123" instead of "00123")
func clean_card_list(list) -> Array:
	var cleaned : Array = []
	if typeof(list) != TYPE_ARRAY:
		return cleaned
	for card_id in list:
		var fixed_id = String(card_id).pad_zeros(5)
		if CardList.card_list.has(fixed_id):
			cleaned.append(fixed_id)
		else:
			push_warning("DraftMode: unknown card '" + String(card_id) + "' removed")
	return cleaned

#Draft progress is always saved, even with the auto-save option off, so it can't be lost
#and the reward can't be claimed twice
func save_now() -> bool:
	var save_logic = load("res://_scripts/save_load_logic.gd").new()
	var result = save_logic.save_game()
	save_logic.free()
	if result != "sucess" or not File.new().file_exists("user://savegame.save"):
		push_error("DraftMode: the game couldn't be saved")
		return false
	return true

#===================================================================================================
# CARD POOL AND RARITIES
#===================================================================================================
func build_card_pool(cfg : Dictionary = {}):
	if cfg.empty():
		cfg = config()
	var pool_key = to_json([cfg.get("excluded_card_ids", []), cfg.get("extra_cards", {}), cfg.get("rarity_overrides", {}), cfg.get("pool_from_npcs", [])])
	if pool_key == pool_built_for and not card_rarity.empty():
		return

	card_rarity = {}
	cards_by_rarity = {}
	for rarity in RARITIES:
		cards_by_rarity[rarity] = []

	#Count how many NPCs list each card under each rarity
	var npc_decks = load("res://_scripts/npc_decks.gd").new()
	var only_npcs : Array = cfg.get("pool_from_npcs", [])
	var rarity_votes : Dictionary = {} #card ID -> {rarity: votes}
	for npc_name in npc_decks.list_of_decks.keys():
		if only_npcs.size() > 0 and not npc_name in only_npcs:
			continue
		var npc_lists : Dictionary = npc_decks.list_of_decks[npc_name]
		for rarity in BASE_RARITIES:
			if not npc_lists.has(rarity):
				continue
			var seen_in_this_list : Dictionary = {}
			for raw_id in npc_lists[rarity]:
				var card_id = String(raw_id).pad_zeros(5)
				if seen_in_this_list.has(card_id):
					continue
				seen_in_this_list[card_id] = true
				if not rarity_votes.has(card_id):
					rarity_votes[card_id] = {}
				rarity_votes[card_id][rarity] = int(rarity_votes[card_id].get(rarity, 0)) + 1
	npc_decks.free()

	#The rarity of a card is the one most NPCs use. Ties go to the higher rarity.
	for card_id in rarity_votes.keys():
		var best_rarity = ""
		var best_votes = -1
		for rarity in BASE_RARITIES: #lowest to highest, so '>=' makes ties go to the higher one
			var votes = int(rarity_votes[card_id].get(rarity, 0))
			if votes > 0 and votes >= best_votes:
				best_votes = votes
				best_rarity = rarity
		card_rarity[card_id] = best_rarity

	var extra_cards : Dictionary = cfg.get("extra_cards", {})
	for card_id in extra_cards.keys():
		card_rarity[String(card_id).pad_zeros(5)] = String(extra_cards[card_id])
	var overrides : Dictionary = cfg.get("rarity_overrides", {})
	for card_id in overrides.keys():
		card_rarity[String(card_id).pad_zeros(5)] = String(overrides[card_id])

	#Remove excluded and unknown cards, then group them by rarity
	var excluded : Array = []
	for card_id in cfg.get("excluded_card_ids", []):
		excluded.append(String(card_id).pad_zeros(5))
	for card_id in card_rarity.keys():
		var rarity = card_rarity[card_id]
		if card_id in excluded or not CardList.card_list.has(card_id) or not rarity in BASE_RARITIES:
			if not CardList.card_list.has(card_id):
				push_warning("DraftMode: card " + card_id + " from the NPC lists isn't in the card list, skipped")
			card_rarity.erase(card_id)
			continue
		cards_by_rarity[rarity].append(card_id)
	#Mega Rares: EVERY card with an overframe (see overframes.gd), even if no NPC lists it, unless excluded
	for card_id in Overframes.get_all_overframe_ids():
		if not card_id in excluded:
			cards_by_rarity[Overframes.RARITY].append(card_id)
	for rarity in RARITIES:
		cards_by_rarity[rarity].sort()
		if cards_by_rarity[rarity].size() == 0:
			push_warning("DraftMode: no cards of rarity " + rarity + " in the draft pool")

	pool_built_for = pool_key

func get_rarity(card_id : String) -> String:
	build_card_pool()
	return String(card_rarity.get(card_id, "C"))

#How many copies of a card a drafted deck may have, following the normal deck rules
func copy_limit(card_id : String) -> int:
	if card_id in CardList.deck_limited_ids:
		return 1
	return int(config().get("max_copies_per_card", DraftConfig.MAX_COPIES_PER_CARD))

func can_add_to_deck(card_id : String, deck : Array) -> bool:
	return deck.count(card_id) < copy_limit(card_id)

#Rolls one selection of cards for a deck. Returns [[card IDs], [rarities]].
#Every slot: roll a rarity with the configured weights, then a random card of that rarity.
#Rarities with no cards left to offer are left out of the roll, so their chance goes to the others.
func generate_selection(deck : Array) -> Array:
	build_card_pool()
	var cfg = config()
	var amount = int(cfg.get("cards_per_selection", DraftConfig.CARDS_PER_SELECTION))
	var weights : Dictionary = cfg.get("rarity_weights", DraftConfig.RARITY_WEIGHTS)
	var picked_ids : Array = []
	var picked_rarities : Array = []

	for _slot in range(amount):
		var result = roll_one_card(deck, picked_ids, weights)
		if result.size() == 0:
			#Not enough different cards: allow repeating a card already in this selection
			result = roll_one_card(deck, [], weights)
		if result.size() == 0:
			push_error("DraftMode: no card can be offered for this deck")
			break
		picked_ids.append(result[0])
		picked_rarities.append(result[1])

	return [picked_ids, picked_rarities]

func roll_one_card(deck : Array, already_offered : Array, weights : Dictionary) -> Array:
	#Rarities that still have a card that can be offered
	var available : Array = []
	var total_weight : float = 0.0
	for rarity in RARITIES:
		if rarity_has_candidate(rarity, deck, already_offered):
			available.append(rarity)
			total_weight += max(0.0, float(weights.get(rarity, 0)))
	
	if available.empty():
		return []
	
	#Roll the rarity
	var chosen_rarity = ""
	if total_weight <= 0.0:
		#Every available rarity has 0% chance: fall back to an even chance
		chosen_rarity = available[rng.randi() % available.size()]
	else:
		var roll = rng.randf() * total_weight
		for rarity in available:
			var weight = max(0.0, float(weights.get(rarity, 0)))
			if weight <= 0.0:
				continue
			chosen_rarity = rarity
			roll -= weight
			if roll < 0.0:
				break
	
	return [random_candidate(chosen_rarity, deck, already_offered), chosen_rarity]

func is_candidate(card_id : String, deck : Array, already_offered : Array) -> bool:
	return not card_id in already_offered and can_add_to_deck(card_id, deck)

#Fast check: almost every card is a candidate, so a few random tries nearly always find one.
#Only when they all fail the whole list is checked.
func rarity_has_candidate(rarity : String, deck : Array, already_offered : Array) -> bool:
	var cards : Array = cards_by_rarity[rarity]
	if cards.size() == 0:
		return false
	for _try in range(8):
		if is_candidate(cards[rng.randi() % cards.size()], deck, already_offered):
			return true
	for card_id in cards:
		if is_candidate(card_id, deck, already_offered):
			return true
	return false

#Uniform random card of this rarity among the candidates
func random_candidate(rarity : String, deck : Array, already_offered : Array) -> String:
	var cards : Array = cards_by_rarity[rarity]
	for _try in range(32):
		var card_id = cards[rng.randi() % cards.size()]
		if is_candidate(card_id, deck, already_offered):
			return card_id
	var candidates : Array = []
	for card_id in cards:
		if is_candidate(card_id, deck, already_offered):
			candidates.append(card_id)
	return candidates[rng.randi() % candidates.size()]

#===================================================================================================
# PLAYER DRAFT
#===================================================================================================
func current_pick_number() -> int: #1 to deck_size
	return int(min(session().get("player_deck", []).size() + 1, deck_size()))

func roll_new_options():
	var s = session()
	var selection = generate_selection(s.player_deck)
	s.options = selection[0]
	s.options_rarity = selection[1]

#The player keeps option 'index'. Returns true if the pick was valid.
func pick_option(index : int) -> bool:
	var s = session()
	if get_state() != "drafting":
		return false
	if index < 0 or index >= s.options.size():
		push_warning("DraftMode: invalid pick " + String(index))
		return false
	var card_id : String = s.options[index]
	if not can_add_to_deck(card_id, s.player_deck):
		push_warning("DraftMode: " + card_id + " can't be added to the deck anymore")
		roll_new_options()
		save_now()
		return false

	s.player_deck.append(card_id)
	s.player_deck_rarity.append(s.options_rarity[index] if index < s.options_rarity.size() else get_rarity(card_id))

	if s.player_deck.size() >= deck_size():
		finish_draft()
	else:
		roll_new_options()
	save_now()
	return true

#All picks made: NPCs draft their decks and the tournament starts
func finish_draft():
	var s = session()
	s.options = []
	s.options_rarity = []
	if s.player_deck.size() != deck_size():
		push_error("DraftMode: the drafted deck has " + String(s.player_deck.size()) + " cards")
	generate_opponents()
	s.opponent_index = 0
	s.last_result = ""
	s.in_duel = false
	s.state = "tournament"

#Cards in a deck, {ID: copies}
func get_deck_counts(deck : Array) -> Dictionary:
	var counts : Dictionary = {}
	for card_id in deck:
		counts[card_id] = int(counts.get(card_id, 0)) + 1
	return counts

#===================================================================================================
# NPC DRAFT
#===================================================================================================
func generate_opponents():
	var s = session()
	var cfg = config()
	var npc_decks = load("res://_scripts/npc_decks.gd").new()
	var pool : Array = npc_decks.list_of_decks.keys()
	npc_decks.free()
	for excluded in cfg.get("excluded_opponents", []):
		pool.erase(excluded)

	var amount = int(cfg.get("tournament_opponents", DraftConfig.TOURNAMENT_OPPONENTS))
	if amount > pool.size():
		push_warning("DraftMode: only " + String(pool.size()) + " NPCs available for " + String(amount) + " opponents")
		amount = pool.size()

	var smart_min = float(cfg.get("npc_intelligence_min", DraftConfig.NPC_INTELLIGENCE_MIN))
	var smart_max = float(cfg.get("npc_intelligence_max", DraftConfig.NPC_INTELLIGENCE_MAX))

	s.opponents = []
	for i in range(amount):
		var npc_name = pool[rng.randi() % pool.size()]
		pool.erase(npc_name)
		var intelligence = smart_min
		if amount > 1:
			intelligence = lerp(smart_min, smart_max, float(i) / float(amount - 1))
		var deck_of : Dictionary = {}
		var deck : Array = draft_npc_deck(intelligence, deck_of)
		s.opponents.append({
			"name" : npc_name,
			"intelligence" : intelligence,
			"deck" : deck,
			"deck_of" : deck_of, #which cards of the deck are Mega Rares (overframes), {ID: copies}
		})

#Builds a deck exactly like the player does: 'deck_size' rounds of 'cards_per_selection' options,
#with the same rarities and copy limits, keeping 1 card per round.
#The Mega Rares it picks are counted in 'deck_of', {ID: copies}.
func draft_npc_deck(intelligence : float, deck_of : Dictionary) -> Array:
	var deck : Array = []
	var weights : Dictionary = config().get("npc_weights", DraftConfig.NPC_WEIGHTS)
	var safety = deck_size() * 3
	while deck.size() < deck_size() and safety > 0:
		safety -= 1
		var selection : Array = generate_selection(deck)
		var options : Array = selection[0]
		var rarities : Array = selection[1]
		if options.size() == 0:
			push_error("DraftMode: an NPC couldn't get any options to draft")
			break
		var choice : int = npc_choose(options, rarities, deck, intelligence, weights)
		deck.append(options[choice])
		if rarities[choice] == Overframes.RARITY:
			deck_of[options[choice]] = int(deck_of.get(options[choice], 0)) + 1
	if deck.size() != deck_size():
		push_error("DraftMode: an NPC deck ended with " + String(deck.size()) + " cards")
	return deck

#Returns the index of the option the NPC keeps
func npc_choose(options : Array, rarities : Array, deck : Array, intelligence : float, weights : Dictionary) -> int:
	#Less intelligent NPCs often just pick something at random
	if rng.randf() > intelligence:
		return rng.randi() % options.size()

	var best_option : int = 0
	var best_rating = -INF
	for i in range(options.size()):
		var rating = rate_card_for_npc(options[i], deck, weights, rarities[i] == Overframes.RARITY)
		if rating > best_rating:
			best_rating = rating
			best_option = i
	return best_option

#How much an NPC wants a card, given what it already drafted
func rate_card_for_npc(card_id : String, deck : Array, weights : Dictionary, is_overframe : bool = false) -> float:
	var card : Dictionary = CardList.card_list[card_id]
	var monsters_in_deck = 0
	for other_id in deck:
		if is_monster(other_id):
			monsters_in_deck += 1
	var monster_ratio = 1.0
	if deck.size() > 0:
		monster_ratio = float(monsters_in_deck) / float(deck.size())
	var ideal_ratio = float(weights.get("ideal_monster_ratio", 0.75))
	var rating : float = 0.0

	if is_monster(card_id):
		var stat : float = max(float(card.atk), float(card.def) * 0.8)
		if is_overframe and card.atk == 0:
			stat = max(stat, expected_overframe_atk(card_id))
		rating = stat * float(weights.get("stat_value", 1.0))
		if card.effect.size() > 0:
			rating += float(weights.get("effect_bonus", 0))
		rating += fusion_rating(card_id, deck, weights)
		if deck.size() >= 5 and monster_ratio < ideal_ratio - 0.15:
			rating += float(weights.get("balance_penalty", 0)) * 0.5 #needs more monsters
	else:
		rating = float(weights.get("spell_base", 1500))
		if card.type == "equip":
			rating += float(weights.get("equip_per_monster", 0)) * monsters_in_deck
		if deck.size() >= 5 and monster_ratio < ideal_ratio:
			rating -= float(weights.get("balance_penalty", 0)) #already has enough spells/traps
		elif deck.size() >= 5 and monster_ratio > ideal_ratio + 0.1:
			rating += float(weights.get("balance_penalty", 0)) * 0.4 #deck needs some spells/traps

	var noise = float(weights.get("random_noise", 0))
	rating += rng.randf_range(-noise, noise)
	return rating

#Overframes printed with 0 ATK get it from their effect when summoned: roughly how much, in a normal duel
func expected_overframe_atk(card_id : String) -> float:
	var expected : float = 0.0
	for effect in CardList.get_triggered_effects(card_id, true, ["on_summon"]):
		match effect[1]:
			"wicked_avatar": expected += 3000.0 #always above the strongest monster on the field
			"graveyard_power_up": expected += 10.0 * float(effect[2]) #about 10 cards drawn by then
	return expected

#Bonus for the fusions this monster can make with the monsters already drafted
func fusion_rating(card_id : String, deck : Array, weights : Dictionary) -> float:
	var bonus : float = 0.0
	var counts = get_deck_counts(deck)
	for other_id in counts.keys():
		if not is_monster(other_id):
			continue
		var result_id = get_fusion_result(card_id, other_id)
		if result_id == "":
			continue
		var gain = float(CardList.card_list[result_id].atk) - max(float(CardList.card_list[card_id].atk), float(CardList.card_list[other_id].atk))
		if gain > 0:
			bonus += gain * float(weights.get("fusion_bonus", 0)) * counts[other_id]
	return min(bonus, float(weights.get("fusion_bonus_cap", 0)))

#Uses the duel's own fusion rules (fusions.gd). Returns the resulting card ID or "" if they don't fuse.
func get_fusion_result(card_1 : String, card_2 : String) -> String:
	var key = card_1 + "_" + card_2 if card_1 < card_2 else card_2 + "_" + card_1
	if fusion_cache.has(key):
		return fusion_cache[key]
	if fusion_checker == null:
		fusion_checker = load("res://_scripts/fusions.gd").new()
		add_child(fusion_checker)
	var result_id = ""
	#Only monster + monster here: equips need the duel field to be calculated
	if is_monster(card_1) and is_monster(card_2):
		var result = fusion_checker.check_for_fusion(card_1, card_2)
		if typeof(result) == TYPE_ARRAY and result.size() >= 2 and typeof(result[1]) == TYPE_BOOL and result[1] == true:
			if CardList.card_list.has(String(result[0])) and not String(result[0]) in [card_1, card_2]:
				result_id = String(result[0])
	fusion_cache[key] = result_id
	return result_id

func is_monster(card_id : String) -> bool:
	return not CardList.card_list[card_id].attribute in ["spell", "trap"]

#===================================================================================================
# TOURNAMENT AND DUELS
#===================================================================================================
func get_current_opponent() -> Dictionary:
	var s = session()
	if s.get("opponent_index", 0) < s.get("opponents", []).size():
		return s.opponents[s.opponent_index]
	return {}

#Sets up PlayerData for the duel against the next opponent. The duel then uses the drafted decks.
func begin_duel() -> bool:
	var s = session()
	var opponent = get_current_opponent()
	if get_state() != "tournament" or opponent.empty():
		return false
	if s.player_deck.size() != deck_size() or opponent.deck.size() != deck_size():
		push_error("DraftMode: can't start a duel with an incomplete deck")
		return false
	s.in_duel = true
	s.last_result = ""
	PlayerData.going_to_duel = opponent.name
	PlayerData.scene_to_return_after_duel = RETURN_SCENE
	PlayerData.last_duel_result = ""
	save_now()
	return true

#True from the moment a draft duel starts until it ends
func is_draft_duel() -> bool:
	return PlayerData.scene_to_return_after_duel == RETURN_SCENE and bool(session().get("in_duel", false))

#True during a draft duel and its reward screen
func is_draft_return() -> bool:
	return PlayerData.scene_to_return_after_duel == RETURN_SCENE

#Deck used by player_logic in a draft duel, same format as AltCards.get_deck_entries()
func get_player_duel_deck_entries() -> Array:
	var entries : Array = []
	var deck : Array = session().get("player_deck", [])
	var rarities : Array = session().get("player_deck_rarity", [])
	for i in range(deck.size()):
		#no alternates in drafts; Mega Rare picks are overframes
		var is_mega_rare = i < rarities.size() and rarities[i] == Overframes.RARITY
		entries.append([deck[i], AltCards.VARIANT_OF if is_mega_rare else ""])
	return entries

func get_opponent_duel_deck() -> Array:
	return get_current_opponent().get("deck", []).duplicate()

#Which cards of the opponent's deck are Mega Rares (overframes), {ID: copies}
func get_opponent_duel_deck_of() -> Dictionary:
	return get_current_opponent().get("deck_of", {}).duplicate()

#The player's deck for this duel (some card effects count cards in the deck)
func get_player_deck_in_use() -> Array:
	if is_draft_duel():
		return session().get("player_deck", [])
	return PlayerData.player_deck

#Called by the reward scene as soon as a draft duel ends
func record_duel_result(player_won : bool):
	var s = session()
	if not bool(s.get("in_duel", false)) or get_state() != "tournament":
		return #already recorded
	s.in_duel = false
	if player_won:
		s.last_result = "win"
		s.opponent_index = int(s.opponent_index) + 1
		if s.opponent_index >= s.opponents.size():
			s.state = "won"
			grant_reward() #saves too
			return
	else:
		s.last_result = "lose"
		s.state = "lost"
	save_now()

#The player gives up on the draft (picking or between duels). It ends like a loss: no reward,
#the drafted deck and the opponents are thrown away, and a new draft can be started.
func retire() -> bool:
	if not is_in_progress():
		return false
	var s = session()
	s.state = "lost"
	s.retired = true
	s.in_duel = false
	s.last_result = ""
	s.options = []
	s.options_rarity = []
	s.opponents = []
	s.opponent_index = 0
	save_now()
	return true

func was_retired() -> bool:
	return bool(session().get("retired", false))

#The results screen of the last duel was seen
func acknowledge_result():
	var s = session()
	if s.get("last_result", "") != "":
		s.last_result = ""
		save_now()

#===================================================================================================
# REWARD
#===================================================================================================
#Adds one copy of every drafted card to the trunk. Only runs once per draft: the flag and the cards
#are saved together, so reloading or coming back to the screen never gives the reward again.
func grant_reward() -> bool:
	var s = session()
	if get_state() != "won":
		return false
	if bool(s.get("reward_granted", false)):
		return false

	var added : Dictionary = {}
	var overflow = 0
	var starchips = 0
	var chips_per_copy = int(config().get("starchips_per_overflow_copy", DraftConfig.STARCHIPS_PER_OVERFLOW_COPY))
	var rarities : Array = s.get("player_deck_rarity", [])
	for i in range(s.player_deck.size()):
		var card_id = s.player_deck[i]
		if not CardList.card_list.has(card_id):
			push_warning("DraftMode: reward card " + String(card_id) + " doesn't exist, skipped")
			continue
		#Mega Rare picks are given as overframes, with their own 0-3 count (see overframes.gd)
		var variant = ""
		if i < rarities.size() and rarities[i] == Overframes.RARITY and Overframes.can_be_overframe(card_id):
			variant = AltCards.VARIANT_OF
		var key = AltCards.make_key(card_id, variant)
		var owned = AltCards.owned(card_id, variant)
		if owned >= AltCards.MAX_COPIES:
			#Trunk is full for this card: same as the regular rewards, give Starchips instead
			overflow += 1
			starchips += chips_per_copy
		else:
			AltCards.variant_trunk(variant)[card_id] = owned + 1
			added[key] = int(added.get(key, 0)) + 1
			if not key in PlayerData.last_reward_cards:
				PlayerData.last_reward_cards.append(key) #"New" tag in the deck builder
	PlayerData.player_starchips += starchips

	s.reward_granted = true
	s.reward_summary = {"added" : added, "overflow" : overflow, "starchips" : starchips}
	save_now()
	return true

#===================================================================================================
# TEXTS
#===================================================================================================
func text(key : String) -> String:
	var entry = GameLanguage.draft_mode.get(key, null)
	if entry == null:
		return key
	return String(entry.get(PlayerData.game_language, entry.get("en", key)))

func npc_display_name(npc_name : String) -> String:
	return npc_name.capitalize()
