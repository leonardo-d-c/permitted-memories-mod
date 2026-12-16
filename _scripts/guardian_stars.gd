extends Node

#GUARDIAN STARS
#Every monster card gets two Guardian Stars, calculated automatically from its attribute and type when the game starts.
#New cards added to card_list.gd get theirs the same way, nothing needs to be written by hand.
#When a monster is placed on the field, one of its two stars is chosen and kept while the card stays on the field.
#In battle, the card whose star beats the other one gets +500 ATK and DEF for that battle only.

#Order used for the secondary star rotation (and for the selection menu)
const STARS = ["sun", "moon", "venus", "mercury", "mars", "jupiter", "saturn", "uranus", "pluto", "neptune"]

const STAR_NAMES = {
	"sun": "Sun", "moon": "Moon", "venus": "Venus", "mercury": "Mercury",
	"mars": "Mars", "jupiter": "Jupiter", "saturn": "Saturn", "uranus": "Uranus", "pluto": "Pluto", "neptune": "Neptune",
}

#Each star beats the one it points to:
#Sun > Moon > Venus > Mercury > Sun
#Mars > Jupiter > Saturn > Uranus > Pluto > Neptune > Mars
const BEATS = {
	"sun": "moon", "moon": "venus", "venus": "mercury", "mercury": "sun",
	"mars": "jupiter", "jupiter": "saturn", "saturn": "uranus", "uranus": "pluto", "pluto": "neptune", "neptune": "mars",
}

#Default star by attribute, used when no type rule matches (GUARDIAN_STAR_MAP)
const GUARDIAN_STAR_MAP = {
	"fire": "mars",
	"water": "neptune",
	"aqua": "neptune",
	"wind": "mercury",
	"earth": "saturn",
	"light": "sun",
	"dark": "pluto",
}

const BATTLE_BOOST : int = 500
const ICON_FOLDER : String = "res://_resources/guardian_stars/"

#Cards that never get Guardian Stars (and skip the selection menu)
const NO_STAR_ATTRIBUTES = ["spell", "trap", "divine"]

#Tints used on the field icons while choosing a battle target
const COLOR_NEUTRAL = Color(1, 1, 1, 1)
const COLOR_ADVANTAGE = Color(0.55, 1.6, 0.55, 1)
const COLOR_DISADVANTAGE = Color(1.7, 0.45, 0.45, 1)

var card_stars : Dictionary = {} #card_id : [primary_star, secondary_star]
var icon_cache : Dictionary = {}

#-------------------------------------------------------------------------------
func _ready():
	calculate_all_card_stars()

func calculate_all_card_stars():
	card_stars.clear()

	#Every type a monster can have. 'count_as' only counts for the type rules when it is one of these
	var monster_types : Array = []
	for card_id in CardList.card_list.keys():
		var card : Dictionary = CardList.card_list[card_id]
		if not card.attribute in NO_STAR_ATTRIBUTES and not card.type in monster_types:
			monster_types.append(card.type)

	#Counter for how many times each secondary star was handed out, for each primary star
	var secondary_star_counter : Dictionary = {}
	for star in STARS:
		secondary_star_counter[star] = {}
		for candidate in get_secondary_candidates(star):
			secondary_star_counter[star][candidate] = 0

	#Go through the cards in ID order so the result never changes when new cards are appended
	var sorted_ids : Array = CardList.card_list.keys()
	sorted_ids.sort()
	for card_id in sorted_ids:
		var card : Dictionary = CardList.card_list[card_id]
		var primary : String = get_guardian1(card, monster_types)
		if primary == "":
			continue
		var secondary : String = get_guardian2(primary, secondary_star_counter)
		card_stars[card_id] = [primary, secondary]

#Primary star, ported from the original get_guardian1()
func get_guardian1(card : Dictionary, monster_types : Array) -> String:
	if card.attribute in NO_STAR_ATTRIBUTES:
		return ""

	var card_type : String = normalize_type(card.type)
	var raw_count_as = card.get("count_as") #many cards have it as null
	var check_type = null
	if typeof(raw_count_as) == TYPE_STRING and raw_count_as in monster_types:
		check_type = normalize_type(raw_count_as)

	if check_type != null:
		match check_type:
			"spellcaster":
				if card.attribute in ["dark", "light"]:
					return "venus"
			"fiend":
				if card.attribute in ["dark", "light"]:
					return "moon"
			"plant":
				return "jupiter"
			"thunder":
				return "pluto"
			"pyro":
				return "mars"
			"fish":
				return "neptune"
			"illusion":
				return "venus"
			"wyrm":
				return "moon"
	else:
		check_type = card_type

	match card.attribute:
		"dark":
			match check_type:
				"fairy":
					return "venus"
				"zombie", "machine":
					return "moon"
		"light":
			if check_type == "fairy":
				return "moon"
		"earth":
			match check_type:
				"insect", "beast", "machine":
					return "jupiter"
				"warrior", "beast-warrior":
					return "uranus"

	match card_type:
		"spellcaster":
			if card.attribute in ["dark", "light"]:
				return "venus"
		"fiend":
			if card.attribute in ["dark", "light"]:
				return "moon"
		"plant":
			return "jupiter"
		"thunder":
			return "pluto"
		"pyro":
			return "mars"
		"fish", "sea-serpent":
			return "neptune"
		"illusion":
			return "venus"
		"wyrm":
			return "moon"

	if GUARDIAN_STAR_MAP.has(card.attribute):
		return GUARDIAN_STAR_MAP[card.attribute]
	print("GuardianStars: no default star for attribute '", card.attribute, "', using sun")
	return "sun"

#Secondary star, ported from the original get_guardian2(): hands out the candidates in rotation so they don't repeat
func get_guardian2(primary : String, secondary_star_counter : Dictionary) -> String:
	var counter : Dictionary = secondary_star_counter[primary]
	var keys : Array = counter.keys()
	var max_secondary : int = 0
	var max_secondary_key : int = 0
	for i in range(keys.size()):
		if counter[keys[i]] >= max_secondary:
			max_secondary = counter[keys[i]]
			max_secondary_key = i
	if max_secondary == 0:
		max_secondary_key = 0
	else:
		max_secondary_key += 1
	max_secondary_key %= keys.size()
	counter[keys[max_secondary_key]] += 1
	return keys[max_secondary_key]

#The 7 possible secondary stars: everything except the primary, the star it beats and the star that beats it
func get_secondary_candidates(primary : String) -> Array:
	var candidates : Array = []
	for star in STARS:
		if star == primary or star == BEATS[primary] or BEATS[star] == primary:
			continue
		candidates.append(star)
	return candidates

#Card types are written with spaces in card_list.gd ("sea serpent"), the rules use dashes
func normalize_type(type_name : String) -> String:
	return type_name.replace(" ", "-")

#-------------------------------------------------------------------------------
func has_stars(card_id : String) -> bool:
	return card_stars.has(card_id)

func get_card_stars(card_id : String) -> Array:
	if card_stars.has(card_id):
		return card_stars[card_id]
	return []

#The star this card node is using on the field. Cards placed without the menu (effects, special summons) use their first star
func get_active_star(card_node : Node) -> String:
	var stars : Array = get_card_stars(card_node.this_card_id)
	if stars.size() == 0:
		return ""
	var chosen : String = card_node.this_card_flags.get("guardian_star", "")
	if chosen in stars:
		return chosen
	return stars[0]

func star_beats(star_a : String, star_b : String) -> bool:
	if star_a == "" or star_b == "":
		return false
	return BEATS[star_a] == star_b

#Returns "attacker", "defender" or "" depending on who has the Guardian Star advantage
func get_battle_advantage(attacking_card : Node, defending_card : Node) -> String:
	var attacker_star : String = get_active_star(attacking_card)
	var defender_star : String = get_active_star(defending_card)
	if star_beats(attacker_star, defender_star):
		return "attacker"
	if star_beats(defender_star, attacker_star):
		return "defender"
	return ""

#COM choice: a star that beats one of the player's face-up monsters, otherwise the first star
func choose_star_for_com(card_id : String, player_field_monsters : Array) -> String:
	var stars : Array = get_card_stars(card_id)
	if stars.size() == 0:
		return ""
	for star in stars:
		for monster in player_field_monsters:
			if monster.is_visible() and monster.this_card_flags.is_facedown == false and star_beats(star, get_active_star(monster)):
				return star
	return stars[0]

func get_star_name(star : String) -> String:
	var translations : Dictionary = GameLanguage.duel_scene.guardian_stars
	if translations.has(star) and translations[star].has(PlayerData.game_language):
		return translations[star][PlayerData.game_language]
	return STAR_NAMES.get(star, star.capitalize())

func get_star_icon(star : String) -> Texture:
	if star == "":
		return null
	if not icon_cache.has(star):
		icon_cache[star] = load(ICON_FOLDER + star + ".png")
	return icon_cache[star]
