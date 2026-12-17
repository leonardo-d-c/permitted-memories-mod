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
#the card ID + "_alt" (e.g. "00240_alt"). Use base_id() to get the card ID back.
#Overframes (overframes.gd) work the same way with "_of"; see "Variants and keys" below.
#
#During a duel, a card node is an alternate when this_card_flags.alt_id == this_card_id.
#Fusion results get a different ID, so they are never rainbow.

const DROP_CHANCE : float = 0.05 #5% chance for a dropped monster to be the alternate version
const MAX_COPIES : int = 3

#Cards that have an image here are the only ones with an alternate version (see above)
const ALT_ARTWORK_FOLDER : String = "res://_resources/_card_artwork/alternate/"

#FOR TESTING: beating TEST_DUELIST always gives TEST_CARD as the first reward, as the alternate if
#TEST_AS_ALTERNATE is true and the card has one. Duelist names are the keys in npc_decks.gd (e.g. "shadi").
#Leave TEST_DUELIST as "" to turn it off.
const TEST_DUELIST : String = ""
const TEST_CARD : String = "00240" #Blue-Eyes White Dragon
const TEST_AS_ALTERNATE : bool = true

#---------------------------------------------------------------------------------------------------
# Variants and keys
#---------------------------------------------------------------------------------------------------
#Every special version of a card is a "variant", owned and put in decks the same way:
#	""   -> the normal card
#	"alt" -> alternate (rainbow), this script
#	"of"  -> overframe (Mega Rare), see overframes.gd
#In the deck builder and in 'last_reward_cards' a variant copy is written as "ID_alt" / "ID_of".
const VARIANT_ALT : String = "alt"
const VARIANT_OF : String = "of"
const VARIANTS : Array = ["of", "alt"] #order in which deck copies get their variant (see get_deck_entries)

func make_key(card_id : String, variant : String) -> String:
	if variant == "":
		return card_id
	return card_id + "_" + variant

func key_variant(key : String) -> String:
	for variant in VARIANTS:
		if key.ends_with("_" + variant):
			return variant
	return ""

func is_alt_key(key : String) -> bool:
	return key_variant(key) == VARIANT_ALT

func base_id(key : String) -> String:
	var variant = key_variant(key)
	if variant != "":
		return key.left(key.length() - variant.length() - 1)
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
#Copies of a variant owned / in the deck, {card_id : copies}
func variant_trunk(variant : String) -> Dictionary:
	match variant:
		VARIANT_ALT: return PlayerData.player_alt_trunk
		VARIANT_OF: return PlayerData.player_of_trunk
	return PlayerData.player_trunk

func variant_deck(variant : String) -> Dictionary:
	if variant == VARIANT_OF:
		return PlayerData.player_deck_of
	return PlayerData.player_deck_alt

func owned(card_id : String, variant : String) -> int:
	return int(variant_trunk(variant).get(card_id, 0))

func in_deck(card_id : String, variant : String) -> int:
	if variant == "":
		return PlayerData.player_deck.count(card_id)
	return int(variant_deck(variant).get(card_id, 0))

#Adds/removes one variant copy to the deck's variant count ('player_deck' itself is changed by the caller)
func change_in_deck(card_id : String, variant : String, amount : int):
	if variant == "":
		return
	var deck_variant : Dictionary = variant_deck(variant)
	var copies = int(deck_variant.get(card_id, 0)) + amount
	if copies > 0:
		deck_variant[card_id] = copies
	else:
		deck_variant.erase(card_id)

func alt_owned(card_id : String) -> int:
	return owned(card_id, VARIANT_ALT)

func alt_in_deck(card_id : String) -> int:
	return in_deck(card_id, VARIANT_ALT)

#Make 'player_deck_alt' and 'player_deck_of' consistent with 'player_deck' and what is owned (e.g. after
#loading a save or switching decks): never more variant copies than copies in the deck or copies owned.
func sanitize_deck_alt():
	if typeof(PlayerData.player_deck_alt) != TYPE_DICTIONARY:
		PlayerData.player_deck_alt = {}
	if typeof(PlayerData.player_deck_of) != TYPE_DICTIONARY:
		PlayerData.player_deck_of = {}
	var used : Dictionary = {} #card_id -> deck copies already given a variant
	for variant in VARIANTS:
		var deck_variant : Dictionary = variant_deck(variant)
		var fixed : Dictionary = {}
		for card_id in deck_variant.keys():
			var free_copies = PlayerData.player_deck.count(card_id) - int(used.get(card_id, 0))
			var copies = int(min(int(deck_variant[card_id]), min(free_copies, owned(card_id, variant))))
			if copies > 0:
				fixed[card_id] = copies
				used[card_id] = int(used.get(card_id, 0)) + copies
		if variant == VARIANT_OF:
			PlayerData.player_deck_of = fixed
		else:
			PlayerData.player_deck_alt = fixed

#The variant of each copy of 'card_id' in the deck, in order: overframes first, then alternates, then normal
func deck_copy_variants(variants_left : Dictionary, card_id : String) -> String:
	for variant in VARIANTS:
		var left : Dictionary = variants_left[variant]
		if int(left.get(card_id, 0)) > 0:
			left[card_id] -= 1
			return variant
	return ""

#Copies of the variant counts, to be used up with deck_copy_variants()
func new_variants_left() -> Dictionary:
	return {VARIANT_OF : PlayerData.player_deck_of.duplicate(), VARIANT_ALT : PlayerData.player_deck_alt.duplicate()}

#The player's deck for a duel, as [card_id, variant] pairs
func get_deck_entries() -> Array:
	sanitize_deck_alt()
	var variants_left : Dictionary = new_variants_left()
	var entries : Array = []
	for card_id in PlayerData.player_deck:
		entries.append([card_id, deck_copy_variants(variants_left, card_id)])
	return entries

#---------------------------------------------------------------------------------------------------
# Visuals
#---------------------------------------------------------------------------------------------------
#Which variant a duel card node is showing. The flags 'alt_id' / 'of_id' hold the card ID they apply to,
#so a card that changes into another one (fusion, effects) goes back to normal.
func node_variant(card_node) -> String:
	if card_node == null or not ("this_card_flags" in card_node):
		return ""
	var of_id = card_node.this_card_flags.get("of_id", "")
	if of_id != "" and of_id == card_node.this_card_id:
		return VARIANT_OF
	var alt_id = card_node.this_card_flags.get("alt_id", "")
	if alt_id != "" and alt_id == card_node.this_card_id:
		return VARIANT_ALT
	return ""

func node_is_alt(card_node) -> bool:
	return node_variant(card_node) == VARIANT_ALT

func set_node_variant(card_node, card_id : String, variant : String):
	card_node.this_card_flags["alt_id"] = card_id if variant == VARIANT_ALT else ""
	card_node.this_card_flags["of_id"] = card_id if variant == VARIANT_OF else ""

#Copies the variant flags of one duel card node to another
func copy_node_variant(from_node, to_node):
	to_node.this_card_flags["alt_id"] = from_node.this_card_flags.get("alt_id", "")
	to_node.this_card_flags["of_id"] = from_node.this_card_flags.get("of_id", "")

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
