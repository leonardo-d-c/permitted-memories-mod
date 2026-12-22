extends Node

#ALTERNATE CARDS
#An "alternate" card is the same card (same ID, stats, fusions, guardian stars) with its alternate
#artwork, a rainbow foil on its artwork and borders, and a golden name. Only the player can own them: they come from duel rewards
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

#How many overframes (Mega Rares) the player's deck has, all cards together
func count_overframes_in_deck() -> int:
	sanitize_deck_alt()
	var total : int = 0
	for card_id in PlayerData.player_deck_of.keys():
		total += int(PlayerData.player_deck_of[card_id])
	return total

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

#CHROME RAINBOW FOIL: polished rainbow metal on the outer border, the frame around the artwork and the
#artwork itself. The card color, stars, attribute, text boxes and ATK/DEF are never touched.
#The rainbow flows diagonally without end and, every 'shine_period' seconds, one line of light crosses the card.
#Uses TIME, so it keeps moving on its own; the same few materials are shared by every alternate card.
const FOIL_FLOW_PERIOD : float = 8.0 #seconds the rainbow takes to flow through the whole card once
const FOIL_SHINE_PERIOD : float = 4.0 #seconds between two lines of light
const FOIL_SHINE_TIME : float = 1.8 #seconds the line takes to cross the card

#One turn of the rainbow, [position, color]: dark indigo metal, blue, green, yellow, red, dark purple metal.
#The last color must be the same as the first one, because it repeats.
const FOIL_COLORS : Array = [
	[0.0, Color(0.40, 0.45, 0.76)],
	[0.04, Color(0.27, 0.21, 0.47)],
	[0.12, Color(0.22, 0.15, 0.40)],
	[0.19, Color(0.18, 0.15, 0.62)],
	[0.25, Color(0.02, 0.06, 0.90)],
	[0.31, Color(0.00, 0.12, 0.98)],
	[0.355, Color(0.00, 0.36, 0.96)],
	[0.39, Color(0.02, 0.62, 0.78)],
	[0.43, Color(0.00, 0.76, 0.52)],
	[0.47, Color(0.10, 0.88, 0.25)],
	[0.5, Color(0.55, 0.92, 0.10)],
	[0.53, Color(1.00, 0.80, 0.12)],
	[0.56, Color(1.00, 0.42, 0.14)],
	[0.595, Color(0.98, 0.08, 0.16)],
	[0.65, Color(0.96, 0.01, 0.32)],
	[0.7, Color(0.74, 0.02, 0.34)],
	[0.77, Color(0.36, 0.06, 0.34)],
	[0.86, Color(0.25, 0.13, 0.40)],
	[0.95, Color(0.25, 0.20, 0.50)],
	[1.0, Color(0.40, 0.45, 0.76)]
]

const FOIL_SHADER_CODE = """
shader_type canvas_item;

uniform sampler2D rainbow; //FOIL_COLORS as a 1 pixel tall texture
uniform bool is_artwork = true; //true for the artwork, false for the card frame
uniform vec2 sprite_position; //where the sprite is in card_design, so the foil lines up between sprites
uniform float sprite_scale = 1.0;
uniform float mask_radius = 0.0; //above 0 cuts the art into a circle (the round summon art on card_node)
uniform float flow_period = 8.0;
uniform float shine_period = 4.0;
uniform float shine_time = 1.8;

const vec2 CARD_SIZE = vec2(330.0, 480.0);

float luminance(vec3 color) {
	return dot(color, vec3(0.299, 0.587, 0.114));
}
float random(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}
float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(random(i), random(i + vec2(1.0, 0.0)), f.x),
		mix(random(i + vec2(0.0, 1.0)), random(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	vec4 base = texture(TEXTURE, UV);
	vec3 color = base.rgb;
	float lum = luminance(color);
	vec2 px = sprite_position + (UV - 0.5) / TEXTURE_PIXEL_SIZE * sprite_scale; //pixel of card_design
	vec2 card_uv = px / CARD_SIZE;

	//Diagonal rainbow, always flowing
	float flow = card_uv.x * 0.55 + card_uv.y * 0.8 - TIME / flow_period;
	vec3 foil = textureLod(rainbow, vec2(fract(flow), 0.5), 0.0).rgb;

	//The line of light: a soft glow with a thin sharp line next to it
	float crossing = clamp(mod(TIME, shine_period) / shine_time, 0.0, 1.0);
	float shine_dist = (card_uv.y + card_uv.x * 0.6 - mix(-0.4, 2.0, crossing)) * 0.8;
	float shine = 0.55 * exp(-pow(shine_dist / 0.055, 2.0)) + 0.8 * smoothstep(0.012, 0.004, abs(shine_dist - 0.095));

	if (is_artwork) {
		//Dark and smooth areas (the background) are bare foil; bright or detailed ones (the monster) are
		//"printed" on it and keep most of their colors
		vec3 blurred = vec3(0.0);
		float detail = 0.0;
		for (int i = 0; i < 8; i++) {
			float angle = float(i) * 0.785398;
			vec3 near = texture(TEXTURE, UV + vec2(cos(angle), sin(angle)) * TEXTURE_PIXEL_SIZE * 4.0).rgb;
			blurred += near;
			detail += abs(luminance(near) - lum);
		}
		float bare = 1.0 - smoothstep(0.30, 0.80, luminance(blurred / 8.0));
		bare *= 1.0 - 0.65 * smoothstep(0.05, 0.17, detail / 8.0);

		float flecks = smoothstep(0.62, 0.95, noise(vec2(px.x * 0.45 + px.y * 0.25, px.y * 2.1 - px.x * 0.3)));
		vec3 bare_foil = foil * (0.22 + 1.55 * lum) + color * 0.12 + flecks * (0.10 + 0.30 * foil) * (0.4 + lum);
		vec3 printed = color * mix(vec3(1.0), foil * 0.85 + 0.42, 0.36);

		//Outlines of the drawing catch the light
		vec2 d = TEXTURE_PIXEL_SIZE;
		float darkest = min(
			min(luminance(texture(TEXTURE, UV + vec2(d.x, 0.0)).rgb), luminance(texture(TEXTURE, UV - vec2(d.x, 0.0)).rgb)),
			min(luminance(texture(TEXTURE, UV + vec2(0.0, d.y)).rgb), luminance(texture(TEXTURE, UV - vec2(0.0, d.y)).rgb)));

		color = mix(printed, bare_foil, bare * 0.88);
		color += smoothstep(0.07, 0.35, lum - darkest) * (0.20 + 0.30 * foil);
		color += shine * (0.18 + 0.42 * foil) * (0.30 + 0.9 * lum);

		if (mask_radius > 0.0 && distance(UV, vec2(0.5)) > mask_radius) {
			base.a = 0.0;
		}
	} else {
		//Only the outer border and the frame around the artwork are metal
		float edge = min(min(px.x, CARD_SIZE.x - px.x), min(px.y, CARD_SIZE.y - px.y));
		bool is_border = edge < 11.5;
		bool is_art_frame = px.x > 25.5 && px.x < 303.5 && px.y > 101.5 && px.y < 379.0;
		if (is_border || is_art_frame) {
			vec3 metal;
			if (is_border) { //rounded: bright ridge in the middle
				float ridge = exp(-pow((edge - 5.0) / 2.6, 2.0));
				metal = foil * (0.80 + 0.34 * ridge) + vec3(0.16) * ridge * ridge + (lum - 0.45) * 0.10;
			} else { //lighter metal that keeps the bevel of the frame
				metal = mix(foil, vec3(1.0), 0.16) * (0.62 + 1.05 * lum) + vec3(0.03);
			}
			metal += shine * (0.45 + 0.45 * foil);
			color = mix(color, metal, smoothstep(0.55, 0.95, base.a)); //not on the soft shadows
		}
	}
	COLOR = vec4(clamp(color, 0.0, 1.0), base.a);
}
"""

var _foil_materials : Dictionary = {}

#part: "artwork" and "frame" are the sprites of card_design, "summon" is the round summon art of card_node
func get_foil_material(part : String) -> ShaderMaterial:
	if _foil_materials.empty():
		var shader = Shader.new()
		shader.code = FOIL_SHADER_CODE
		var rainbow : ImageTexture = _create_rainbow_texture()
		for new_part in ["artwork", "frame", "summon"]:
			var material = ShaderMaterial.new()
			material.shader = shader
			material.set_shader_param("rainbow", rainbow)
			material.set_shader_param("flow_period", FOIL_FLOW_PERIOD)
			material.set_shader_param("shine_period", FOIL_SHINE_PERIOD)
			material.set_shader_param("shine_time", FOIL_SHINE_TIME)
			#same position and scale as the sprites in the card scenes
			material.set_shader_param("is_artwork", new_part != "frame")
			material.set_shader_param("sprite_position", Vector2(165, 240) if new_part == "frame" else Vector2(164, 240))
			material.set_shader_param("sprite_scale", 1.01 if new_part == "frame" else 1.02)
			material.set_shader_param("mask_radius", 0.4 if new_part == "summon" else 0.0) #same circle as card_node's own mask (amt/2.5)
			_foil_materials[new_part] = material
	return _foil_materials[part]

func _create_rainbow_texture() -> ImageTexture:
	var width : int = 256
	var image = Image.new()
	image.create(width, 1, false, Image.FORMAT_RGB8)
	image.lock()
	var stop : int = 0
	for x in range(width):
		var position : float = float(x) / width
		while position >= FOIL_COLORS[stop + 1][0]:
			stop += 1
		var weight : float = smoothstep(FOIL_COLORS[stop][0], FOIL_COLORS[stop + 1][0], position)
		image.set_pixel(x, 0, FOIL_COLORS[stop][1].linear_interpolate(FOIL_COLORS[stop + 1][1], weight))
	image.unlock()
	var texture = ImageTexture.new()
	texture.create_from_image(image, Texture.FLAG_FILTER | Texture.FLAG_REPEAT)
	return texture

#Puts the foil and the golden name on a card's 'card_design', or takes them off. Call it at the end of
#update_card_information, after Overframes.apply_design (which also changes the name).
func apply_design(card_design : Node, variant : String):
	var is_alt : bool = variant == VARIANT_ALT
	card_design.get_node("artwork").material = get_foil_material("artwork") if is_alt else null
	card_design.get_node("card_frame").material = get_foil_material("frame") if is_alt else null
	
	if is_alt:
		Overframes.set_golden_name(card_design)
	elif card_design.get_meta("alt_on", false) and not card_design.get_meta("of_on", false):
		Overframes.reset_name(card_design)
	card_design.set_meta("alt_on", is_alt)
