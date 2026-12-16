extends Node

#ALTERNATE CARDS
#An "alternate" card is the same card (same ID, stats, fusions, guardian stars) with its alternate
#artwork and a flowing rainbow shader on it. Only the player can own them: they come from duel rewards
#(never the shop) and are never put in NPC decks.
#
#HOW TO ADD AN ALTERNATE: put its artwork in ALT_ARTWORK_FOLDER named after the card ID
#(e.g. "00240.png" for Blue-Eyes White Dragon) and open the project in Godot once so the image is imported.
#That's all: from then on, every time a duel drops that card it has DROP_CHANCE to be the alternate.
#Cards without an image there never have an alternate.
#
#How they are stored (all in PlayerData, saved with the game):
#	player_alt_trunk : {card_id : copies}  -> alternate copies owned, separate from 'player_trunk' (0 to 3 each)
#	player_deck_alt  : {card_id : copies}  -> how many of the copies of 'card_id' in 'player_deck' are alternates
#	list_of_player_decks[deck].alt         -> the same as 'player_deck_alt', for every saved deck
#'player_deck' itself keeps plain card IDs, so everything else in the game keeps working unchanged.
#A deck can have at most 3 copies of a card, normal and alternate combined.
#
#Inside the deck building screen and in 'last_reward_cards' an alternate is written as a "key":
#the card ID + KEY_SUFFIX (e.g. "00240_alt"). Use base_id() to get the card ID back.
#
#During a duel, a card node is an alternate when this_card_flags.alt_id == this_card_id.
#Fusion results get a different ID, so they are never rainbow.

const DROP_CHANCE : float = 0.05 #5% chance for a dropped monster to be the alternate version
const MAX_COPIES : int = 3
const KEY_SUFFIX : String = "_alt"

#Cards that have an image here are the only ones with an alternate version (see above)
const ALT_ARTWORK_FOLDER : String = "res://_resources/_card_artwork/alternate/"

#FOR TESTING: beating TEST_DUELIST always gives TEST_CARD as the first reward, as the alternate if
#TEST_AS_ALTERNATE is true and the card has one. Duelist names are the keys in npc_decks.gd (e.g. "shadi").
#Leave TEST_DUELIST as "" to turn it off.
const TEST_DUELIST : String = ""
const TEST_CARD : String = "00240" #Blue-Eyes White Dragon
const TEST_AS_ALTERNATE : bool = true

#---------------------------------------------------------------------------------------------------
# Keys
#---------------------------------------------------------------------------------------------------
func make_key(card_id : String, is_alt : bool) -> String:
	if is_alt:
		return card_id + KEY_SUFFIX
	return card_id

func is_alt_key(key : String) -> bool:
	return key.ends_with(KEY_SUFFIX)

func base_id(key : String) -> String:
	if key.ends_with(KEY_SUFFIX):
		return key.left(key.length() - KEY_SUFFIX.length())
	return key

#---------------------------------------------------------------------------------------------------
# Drops
#---------------------------------------------------------------------------------------------------
#Only monsters with an image in ALT_ARTWORK_FOLDER have an alternate
func can_be_alt(card_id : String) -> bool:
	if not CardList.card_list.has(card_id):
		return false
	if CardList.card_list[card_id].attribute in ["spell", "trap"]:
		return false
	return has_alt_artwork(card_id)

#Every card that has an alternate version (used by the debug "add all cards" button)
func get_all_alt_ids() -> Array:
	var alt_ids : Array = []
	for card_id in CardList.card_list.keys():
		if can_be_alt(card_id):
			alt_ids.append(card_id)
	return alt_ids

var _has_alt_artwork_cache : Dictionary = {}
func has_alt_artwork(card_id : String) -> bool:
	if not _has_alt_artwork_cache.has(card_id):
		_has_alt_artwork_cache[card_id] = ResourceLoader.exists(ALT_ARTWORK_FOLDER + card_id + ".png")
	return _has_alt_artwork_cache[card_id]

#Called after a reward card was already picked: should it be the alternate version?
func roll_alt(card_id : String) -> bool:
	return can_be_alt(card_id) and randf() < DROP_CHANCE

#---------------------------------------------------------------------------------------------------
# Deck helpers
#---------------------------------------------------------------------------------------------------
func alt_owned(card_id : String) -> int:
	return int(PlayerData.player_alt_trunk.get(card_id, 0))

func alt_in_deck(card_id : String) -> int:
	return int(PlayerData.player_deck_alt.get(card_id, 0))

#Make 'player_deck_alt' consistent with 'player_deck' and 'player_alt_trunk' (e.g. after loading a save
#or switching decks): never more alternates than copies in the deck or alternates owned.
func sanitize_deck_alt():
	if typeof(PlayerData.player_deck_alt) != TYPE_DICTIONARY:
		PlayerData.player_deck_alt = {}
	var fixed : Dictionary = {}
	for card_id in PlayerData.player_deck_alt.keys():
		var copies = int(min(int(PlayerData.player_deck_alt[card_id]), min(PlayerData.player_deck.count(card_id), alt_owned(card_id))))
		if copies > 0:
			fixed[card_id] = copies
	PlayerData.player_deck_alt = fixed

#The player's deck for a duel, as [card_id, is_alt] pairs (alternate copies are marked first)
func get_deck_entries() -> Array:
	sanitize_deck_alt()
	var alt_left : Dictionary = PlayerData.player_deck_alt.duplicate()
	var entries : Array = []
	for card_id in PlayerData.player_deck:
		var is_alt = int(alt_left.get(card_id, 0)) > 0
		if is_alt:
			alt_left[card_id] -= 1
		entries.append([card_id, is_alt])
	return entries

#---------------------------------------------------------------------------------------------------
# Visuals
#---------------------------------------------------------------------------------------------------
#Is this duel card node showing an alternate?
func node_is_alt(card_node) -> bool:
	if card_node == null or not ("this_card_flags" in card_node):
		return false
	var alt_id = card_node.this_card_flags.get("alt_id", "")
	return alt_id != "" and alt_id == card_node.this_card_id

var _alt_artwork_cache : Dictionary = {}
func get_artwork(card_id : String, is_alt : bool) -> Texture:
	if is_alt and has_alt_artwork(card_id):
		if not _alt_artwork_cache.has(card_id):
			_alt_artwork_cache[card_id] = load(ALT_ARTWORK_FOLDER + card_id + ".png")
		return _alt_artwork_cache[card_id]
	return CardSorter.get_artwork(card_id)

#Rainbow shader. Uses TIME, so it keeps flowing on its own; one material is shared by every card.
#'mask_radius' > 0 cuts the art into a circle (used by the round summon art on card_node).
const RAINBOW_SHADER_CODE = """
shader_type canvas_item;

uniform float strength : hint_range(0.0, 1.0) = 0.5;
uniform float speed = 0.18;
uniform float mask_radius = 0.0;

vec3 hue_to_rgb(float h) {
	return clamp(abs(mod(h * 6.0 + vec3(0.0, 4.0, 2.0), 6.0) - 3.0) - 1.0, 0.0, 1.0);
}

void fragment() {
	vec4 base = texture(TEXTURE, UV);
	if (mask_radius > 0.0 && distance(UV, vec2(0.5)) > mask_radius) {
		base.a = 0.0;
	}
	float t = TIME * speed;

	//Flowing rainbow: diagonal bands bent by slow waves
	float wave = sin(UV.y * 7.0 + TIME * 1.1) * 0.07 + sin(UV.x * 5.0 - TIME * 0.8) * 0.05;
	float hue = fract((UV.x + UV.y) * 0.75 + wave - t);
	vec3 rainbow = hue_to_rgb(hue);

	//Foil look: brighter parts of the art catch more of the rainbow
	float lum = dot(base.rgb, vec3(0.299, 0.587, 0.114));
	vec3 foil = base.rgb * (1.0 - strength * 0.45) + rainbow * strength * (0.25 + 0.75 * lum);

	//A soft glint that sweeps across the art
	float band = abs(fract((UV.x - UV.y) * 0.5 - t * 1.6) - 0.5);
	foil += vec3(smoothstep(0.06, 0.0, band) * 0.35);

	COLOR = vec4(clamp(foil, 0.0, 1.0), base.a);
}
"""

var _rainbow_material : ShaderMaterial
var _rainbow_masked_material : ShaderMaterial

func get_rainbow_material(masked : bool = false) -> ShaderMaterial:
	if _rainbow_material == null:
		var shader = Shader.new()
		shader.code = RAINBOW_SHADER_CODE
		_rainbow_material = ShaderMaterial.new()
		_rainbow_material.shader = shader
		_rainbow_masked_material = ShaderMaterial.new()
		_rainbow_masked_material.shader = shader
		_rainbow_masked_material.set_shader_param("mask_radius", 0.4) #same circle as card_node's own mask (amt/2.5)
	if masked:
		return _rainbow_masked_material
	return _rainbow_material
