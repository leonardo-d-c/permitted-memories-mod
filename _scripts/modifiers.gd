extends Node
# Autoload "Modifiers". Rules and progress of the game modifiers (permadeath, win limit, ATK clause,
# no fusion and insanity). The menu is modifiers_menu.gd, the end screens are permadeath_screen.gd
# challenge_failed.gd and challenge_complete.gd, and the reward is picked in modifier_reward.gd.
#
# To beat a challenge the player needs at least an S rank against every NPC of npc_decks.gd in Free Duel,
# earned while the modifiers are on. Running out of wins against one of them without an S rank fails it:
# the S ranks and wins restart, or with permadeath and insanity the player dies.
# Changing any modifier restarts the S ranks and the win counts.
# Draft Mode ignores every modifier, and is closed while permadeath or insanity is on.

const DraftUI = preload("res://_scripts/draft_ui.gd")

const WIN_LIMITS : Array = [10, 30, 50]
const ATK_LIMITS : Array = [2500, 3500, 4000]
const INSANITY_WIN_LIMIT : int = 20
const INSANITY_NPC_DECK : Dictionary = {"UR":30, "SR":10, "R":0, "C":0} #highest tier of npc_decks.gd
#Cards the player picks after beating the challenge. With several modifiers on, they add up.
#Insanity isn't here because it gives every card, see give_all_cards().
const REWARDS : Dictionary = {
	"permadeath" : 5,
	"no_fusion" : 5,
	"win_limit" : {50 : 1, 30 : 2, 10 : 3},
	"atk_limit" : {4000 : 1, 3500 : 2, 2500 : 3},
}
const WINNING_RANKS : Array = ["S", "S+"]

const SAVE_PATH = "user://savegame.save"

#Spells that fusions.gd treats as upgrades of a monster, not as fusions
const NOT_REALLY_FUSIONS : Array = ["Metalmorph", "Level Up!"]

var player_is_dead : bool = false #from the lost duel until the permadeath screen resets everything
var last_run : Dictionary = {} #what the end screens show about the run that just ended
var _npc_names : Array = []

#---------------------------------------------------------------------------------------------------
# STATE, stored in PlayerData.modifiers so it goes in the save file
#---------------------------------------------------------------------------------------------------
#"permadeath", "no_fusion", "insanity" : bool
#"win_limit", "atk_limit" : int, 0 = off
#"wins" : {npc : int}, "s_ranks" : {npc : "S" or "S+"}
#"duel_in_progress" : npc being fought, only used with permadeath and insanity
#"reward_picks" : int, cards of a beaten challenge that weren't picked yet. The only one used with every modifier off
#"failed" : npc that has no wins left and no S rank, until the player sees the final screen
#"finished" : bool, every S rank was earned and the player still has to see the final screen
func get_value(key : String, default = null):
	return PlayerData.modifiers.get(key, default)

func is_on(key : String) -> bool:
	if key in ["win_limit", "atk_limit"]:
		return int(get_value(key, 0)) > 0
	return bool(get_value(key, false))

func active_keys() -> Array:
	var active : Array = []
	for key in ["permadeath", "win_limit", "atk_limit", "no_fusion", "insanity"]:
		if is_on(key):
			active.append(key)
	return active

func any_active() -> bool:
	return active_keys().size() > 0

#Modifiers that end the run on a loss, and that can't be turned off
func is_hardcore() -> bool:
	return is_on("permadeath") or is_on("insanity")

func has_progress() -> bool:
	return Dictionary(get_value("wins", {})).size() > 0 or Dictionary(get_value("s_ranks", {})).size() > 0

func reset_progress():
	PlayerData.modifiers["wins"] = {}
	PlayerData.modifiers["s_ranks"] = {}
	PlayerData.modifiers["duel_in_progress"] = ""
	PlayerData.modifiers["finished"] = false
	PlayerData.modifiers["failed"] = ""

#Turns on, off or changes one of the modifiers that don't wipe the save
func set_modifier(key : String, value):
	PlayerData.modifiers[key] = value
	reset_progress()
	if is_hardcore():
		save_now()

#Permadeath and insanity start from zero. Returns false, without changing anything, if the backup failed.
func start_hardcore(key : String) -> bool:
	if not backup_save():
		return false
	
	var kept : Dictionary = {}
	if key != "insanity": #insanity can't be combined with the others
		for other in ["win_limit", "atk_limit", "no_fusion"]:
			if is_on(other):
				kept[other] = get_value(other)
	
	PlayerData.reset_to_new_game()
	var _new_deck = PlayerData.create_player_deck()
	PlayerData.game_loaded = true
	PlayerData.modifiers = kept
	PlayerData.modifiers[key] = true
	reset_progress()
	return save_now()

#---------------------------------------------------------------------------------------------------
# RULES
#---------------------------------------------------------------------------------------------------
func npc_names() -> Array:
	if _npc_names.empty():
		#Not a preload: npc_decks.gd uses Modifiers, so preloading it here would be a cyclic reference
		var npc_decks = load("res://_scripts/npc_decks.gd").new()
		_npc_names = npc_decks.list_of_decks.keys()
		npc_decks.free()
	return _npc_names

func win_limit() -> int:
	return INSANITY_WIN_LIMIT if is_on("insanity") else int(get_value("win_limit", 0))

func wins_against(npc_name : String) -> int:
	return int(Dictionary(get_value("wins", {})).get(npc_name, 0))

#-1 = no limit
func battles_left(npc_name : String) -> int:
	if win_limit() == 0:
		return -1
	return int(max(0, win_limit() - wins_against(npc_name)))

func can_duel(npc_name : String) -> bool:
	return battles_left(npc_name) != 0

func has_s_rank(npc_name : String) -> bool:
	return Dictionary(get_value("s_ranks", {})).has(npc_name)

func npcs_without_s_rank() -> Array:
	var left : Array = []
	for npc_name in npc_names():
		if not has_s_rank(npc_name):
			left.append(npc_name)
	return left

func s_rank_count() -> int:
	return npc_names().size() - npcs_without_s_rank().size()

#ATK clause: only for the cards the player puts in the deck. A monster with exactly the limit is allowed.
func is_over_atk_limit(card_id : String) -> bool:
	if not is_on("atk_limit"):
		return false
	var card = CardList.card_list[card_id]
	return not card.attribute in ["spell", "trap"] and int(card.atk) > int(get_value("atk_limit", 0))

func deck_cards_over_atk_limit() -> int:
	var count : int = 0
	for card_id in PlayerData.player_deck:
		if is_over_atk_limit(card_id):
			count += 1
	return count

#Only the player's fusions, NPCs keep theirs. Equips are checked before this in fusions.gd.
func blocks_player_fusions() -> bool:
	return is_on("no_fusion") and not DraftMode.is_draft_return()

#---------------------------------------------------------------------------------------------------
# DUELS
#---------------------------------------------------------------------------------------------------
#With permadeath, the save remembers the duel that is being played, so closing the game is a loss
func duel_started():
	if is_hardcore() and not DraftMode.is_draft_return():
		PlayerData.modifiers["duel_in_progress"] = PlayerData.going_to_duel
		var _saved = save_now()

func record_duel_result(player_won : bool, rank : String, npc_name : String):
	if not any_active() or DraftMode.is_draft_return():
		return
	
	PlayerData.modifiers["duel_in_progress"] = ""
	if not player_won:
		if is_hardcore():
			die(npc_name)
		return
	
	if PlayerData.scene_to_return_after_duel == "free_duel":
		PlayerData.modifiers["wins"][npc_name] = wins_against(npc_name) + 1
		if rank in WINNING_RANKS:
			PlayerData.modifiers["s_ranks"][npc_name] = rank
		elif not has_s_rank(npc_name) and battles_left(npc_name) == 0:
			if is_hardcore():
				die(npc_name, true)
				return
			PlayerData.modifiers["failed"] = npc_name
		if npcs_without_s_rank().empty():
			PlayerData.modifiers["finished"] = true
	if is_hardcore():
		var _saved = save_now()

#The save is deleted right away. What is in memory is wiped by the permadeath screen, because the
#duel is still on screen and needs it.
#'out_of_wins' = the duel was won, but it was the last one against that duelist and there is no S rank.
func die(npc_name : String, out_of_wins : bool = false):
	remember_run(npc_name)
	last_run["out_of_wins"] = out_of_wins
	player_is_dead = true
	var directory = Directory.new()
	if directory.file_exists(SAVE_PATH):
		var error = directory.remove(SAVE_PATH)
		if error != OK:
			push_error("Modifiers: the save file couldn't be deleted, error " + String(error))

func remember_run(npc_name : String = ""):
	var total_wins : int = 0
	for npc in Dictionary(get_value("wins", {})).keys():
		total_wins += wins_against(npc)
	last_run = {
		"modifiers" : active_names(),
		"insanity" : is_on("insanity"),
		"win_limit" : win_limit(),
		"reward" : total_reward(),
		"killer" : npc_name,
		"s_ranks" : s_rank_count(),
		"wins" : total_wins,
	}

#Scene that has to interrupt the normal flow ("" = none). Used after a duel and after loading a save.
func pending_scene() -> String:
	if player_is_dead:
		return "permadeath_screen"
	if any_active() and bool(get_value("finished", false)):
		return "challenge_complete"
	if any_active() and String(get_value("failed", "")) != "":
		return "challenge_failed"
	if reward_picks_left() > 0:
		return "modifier_reward"
	return ""

func check_loaded_save():
	var unfinished_duel = String(get_value("duel_in_progress", ""))
	if is_hardcore() and unfinished_duel != "":
		die(unfinished_duel)

#The challenge was beaten: modifiers go off, and the player gets the reward. Always saved, so it can't be lost.
func finish_run():
	remember_run()
	if is_on("insanity"):
		give_all_cards()
	PlayerData.modifiers = {"reward_picks" : last_run.reward}
	var _saved = save_now()

#The challenge can't be beaten anymore: no reward, and it starts again with the same modifiers.
#Permadeath and insanity never get here, for them it's a death (see record_duel_result).
#Returns the duelist that had no wins left.
func fail_run() -> String:
	var npc_name = String(get_value("failed", ""))
	remember_run()
	reset_progress()
	if PlayerData.game_autosave:
		var _saved = save_now()
	return npc_name

#Cards to pick for one modifier with the given option (10, 2500...). Insanity has none, it gives every card.
func reward_for(key : String, option) -> int:
	var reward = REWARDS.get(key, 0)
	if typeof(reward) == TYPE_DICTIONARY:
		return int(reward.get(int(option), 0))
	return int(reward)

func total_reward() -> int:
	var total : int = 0
	for key in active_keys():
		total += reward_for(key, get_value(key))
	return total

func reward_picks_left() -> int:
	return int(get_value("reward_picks", 0))

#'picked' has card keys: ID, "ID_alt" or "ID_of" (see alt_cards.gd)
func claim_reward(picked : Array):
	for key in picked:
		var card_id = AltCards.base_id(key)
		var variant = AltCards.key_variant(key)
		var copies = AltCards.owned(card_id, variant)
		if copies < AltCards.MAX_COPIES:
			AltCards.variant_trunk(variant)[card_id] = copies + 1
			PlayerData.last_reward_cards.append(key) #"New" tag in the deck building screen
	PlayerData.modifiers = {}
	var _saved = save_now()

#3 copies of every card, alternate and overframe, like the debug button of the deck building screen
func give_all_cards():
	for card_id in CardList.card_list.keys():
		PlayerData.player_trunk[card_id] = AltCards.MAX_COPIES
	for card_id in AltCards.get_all_alt_ids():
		PlayerData.player_alt_trunk[card_id] = AltCards.MAX_COPIES
	for card_id in Overframes.get_all_overframe_ids():
		PlayerData.player_of_trunk[card_id] = AltCards.MAX_COPIES

#---------------------------------------------------------------------------------------------------
# SAVE FILE
#---------------------------------------------------------------------------------------------------
func save_now() -> bool:
	var save_logic = load("res://_scripts/save_load_logic.gd").new()
	var result = save_logic.save_game()
	save_logic.free()
	return result == "sucess"

#Copies the save file, and the current progress too if it wasn't saved yet, before starting from zero.
#To get one back: rename it to savegame.save, in the same folder.
func backup_save() -> bool:
	var now = OS.get_datetime()
	var backup_name = "user://savegame_backup_%04d-%02d-%02d_%02d-%02d-%02d" % [now.year, now.month, now.day, now.hour, now.minute, now.second]
	var save_logic = load("res://_scripts/save_load_logic.gd").new()
	var worked : bool = true
	
	var directory = Directory.new()
	if directory.file_exists(SAVE_PATH):
		worked = directory.copy(SAVE_PATH, backup_name + ".save") == OK
	if worked and not save_logic.is_progress_saved():
		worked = save_logic.write_save(backup_name + "_unsaved.save")
	
	save_logic.free()
	return worked

#---------------------------------------------------------------------------------------------------
# TEXTS AND INDICATORS
#---------------------------------------------------------------------------------------------------
func text(key : String) -> String:
	var entry = GameLanguage.modifiers.get(key, null)
	if entry == null:
		return key
	return String(entry.get(PlayerData.game_language, entry.get("en", key)))

func npc_display_name(npc_name : String) -> String:
	if GameLanguage.free_duel.duelist_names.has(npc_name):
		return GameLanguage.free_duel.duelist_names[npc_name][PlayerData.game_language]
	return npc_name.capitalize()

func short_name(key : String) -> String:
	match key:
		"win_limit":
			return text("win_limit_short") % win_limit()
		"atk_limit":
			return text("atk_limit_short") % int(get_value("atk_limit", 0))
	return text(key)

func active_names() -> Array:
	var names : Array = []
	for key in active_keys():
		names.append(short_name(key))
	return names

#Row of small tags with the active modifiers, ending at 'right_x'. Returns null if there are none.
func add_indicator(parent : Node, right_x : float, y : float) -> Control:
	if not any_active():
		return null
	var row = HBoxContainer.new()
	row.name = "modifiers_indicator"
	row.alignment = BoxContainer.ALIGN_END
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_constant_override("separation", 5)
	parent.add_child(row)
	for key in active_keys():
		var hardcore = key in ["permadeath", "insanity"]
		var tag = DraftUI.label(short_name(key).to_upper(), 12)
		var background = DraftUI.style(Color(0.5, 0.04, 0.02, 0.95) if hardcore else Color(0.05, 0.1, 0.2, 0.95), Color(1, 0.45, 0.15) if hardcore else DraftUI.GOLD, 1, 5)
		background.content_margin_left = 7
		background.content_margin_right = 7
		background.content_margin_top = 5
		background.content_margin_bottom = 5
		tag.add_stylebox_override("normal", background)
		row.add_child(tag)
	row.rect_size = Vector2(440, 26)
	row.rect_position = Vector2(right_x - 440, y)
	return row
