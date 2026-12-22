extends Node

#OVERFRAME CARDS + MEGA RARE (autoload "Overframes")
#An "overframe" is a version of a monster card where a render of the monster (a transparent PNG)
#pops out of the normal card, over its frame. Only the text box and ATK/DEF box (one overlay per card
#type, in OVERLAY_FOLDER) and the card's texts (name in gold, attribute, level stars, ATK/DEF) stay on
#top of it. Spells and traps never have overframes.
#Overframes are their own rarity, MEGA RARE ("MR"), above Ultra Rare.
#
#HOW TO ADD AN OVERFRAME: put its render in ARTWORK_FOLDER named after the card ID (e.g. "00240.png"
#for Blue-Eyes White Dragon) and open the project in Godot once so it gets imported. The render is a
#TRANSPARENT PNG the size of the whole card, 329:480, ideally 658x960: the monster placed where it
#should be, no background (tools/overframe_art_template.png shows the card under it).
#That's all: the card can be offered in Draft Mode. Add it to the "MR" list of an NPC (npc_decks.gd) and that
#NPC drops it, plays it and shows it in its Free Duel card list.
#
#Overframes are owned and put in decks exactly like alternates (see alt_cards.gd, variant "of"):
#	PlayerData.player_of_trunk : {card_id : copies} -> 0 to 3 each, separate from the normal copies
#	PlayerData.player_deck_of  : {card_id : copies} -> how many copies in 'player_deck' are overframes
#	deck builder / reward key "ID_of", duel flag this_card_flags.of_id
#They are never sold in the shop and never rainbow. NPCs play the ones in their "MR" list to match the
#Mega Rares in the player's deck (see add_mega_rares() in npc_decks.gd).
#
#The overlays are made by tools/make_overframe_frames.py from the normal frame and type textures.

const RARITY : String = "MR"
const ARTWORK_FOLDER : String = "res://_resources/_card_artwork/overframe/"
const OVERLAY_FOLDER : String = "res://_resources/card_design/overframe/"

#When the third duel reward lands on an Ultra Rare, it has this chance of becoming one of the NPC's
#Mega Rares instead (only if the NPC has an "MR" list, see npc_decks.gd). E.g. on S+ (always UR):
#90% UR, 10% MR.
const MR_PER_UR : float = 1.0 / 10.0

#FOR TESTING: beating TEST_DUELIST always gives TEST_CARD's overframe as the first reward (if it has one).
#Leave TEST_DUELIST as "" to turn it off.
const TEST_DUELIST : String = ""
const TEST_CARD : String = "00240" #Blue-Eyes White Dragon

#Which overlay goes with each background texture (the background tells the card type)
const OVERLAY_FOR_BACKGROUND : Dictionary = {
	"texture_yellow" : "normal",
	"texture_orange" : "effect",
	"texture_blue" : "ritual",
	"texture_purple" : "fusion",
	"texture_white" : "synchro",
	"texture_black" : "xyz",
	"texture_link" : "link",
	"texture_gray" : "token",
}

#---------------------------------------------------------------------------------------------------
# Which cards have an overframe
#---------------------------------------------------------------------------------------------------
var _has_artwork_cache : Dictionary = {}
func has_artwork(card_id : String) -> bool:
	if not _has_artwork_cache.has(card_id):
		_has_artwork_cache[card_id] = ResourceLoader.exists(ARTWORK_FOLDER + card_id + ".png")
	return _has_artwork_cache[card_id]

func can_be_overframe(card_id : String) -> bool:
	if not CardList.card_list.has(card_id):
		return false
	if CardList.card_list[card_id].attribute in ["spell", "trap"]:
		return false
	return has_artwork(card_id)

var _all_ids_cache = null
func get_all_overframe_ids() -> Array:
	if _all_ids_cache == null:
		_all_ids_cache = []
		for card_id in CardList.card_list.keys():
			if can_be_overframe(card_id):
				_all_ids_cache.append(card_id)
		_all_ids_cache.sort()
	return _all_ids_cache

var _artwork_cache : Dictionary = {}
func get_artwork(card_id : String) -> Texture:
	if not _artwork_cache.has(card_id):
		_artwork_cache[card_id] = load(ARTWORK_FOLDER + card_id + ".png")
	return _artwork_cache[card_id]

#---------------------------------------------------------------------------------------------------
# Mega Rare drops
#---------------------------------------------------------------------------------------------------
#An NPC's Mega Rares: its optional "MR" list in npc_decks.gd (only cards that have an overframe).
#Used for its drops and for the ones it plays (add_mega_rares() in npc_decks.gd).
func npc_mr_pool(npc_lists : Dictionary) -> Array:
	var pool : Array = []
	for raw_id in npc_lists.get(RARITY, []):
		var card_id = String(raw_id).pad_zeros(5)
		if can_be_overframe(card_id) and not card_id in pool:
			pool.append(card_id)
	pool.sort()
	return pool

#---------------------------------------------------------------------------------------------------
# Visuals
#---------------------------------------------------------------------------------------------------
#Turns a card's design into the overframe one, or back into the normal one. Call it at the very end
#of update_card_information(), after the normal textures and colours were set. 'card_design' is the
#Control that holds background_texture, artwork, card_frame and card_name (same in every card scene).
#
#An overframe is the normal card with a "render" (a transparent PNG of the monster) popping out of it.
#Layers, from the bottom:
#	1. the normal card: type background, normal artwork in its window, normal frame and name bar
#	2. the render, a full-card transparent PNG, so the monster spills over the frame
#	3. the text box and ATK/DEF box of the card type (OVERLAY_FOLDER), so they stay readable
#	4. name (gold), attribute, level stars and ATK/DEF numbers
#	5. the fractal foil (FOIL_SHADER_CODE) over the whole card: faint crystal shards that light up in
#	   rainbow colours when a shine sweeps across the card
func apply_design(card_design : Node, card_id : String, is_overframe : bool):
	var background : Sprite = card_design.get_node("background_texture")
	var frame : Sprite = card_design.get_node("card_frame")
	var card_name : Label = card_design.get_node("card_name")
	
	#Remember the scene's own name font the first time, to restore it on normal cards
	if not card_design.has_meta("of_saved"):
		card_design.set_meta("of_saved", true)
		card_design.set_meta("of_name_font", card_name.get_font("font"))
	
	var render : Sprite = card_design.get_node_or_null("overframe_render")
	var boxes : Sprite = card_design.get_node_or_null("overframe_boxes")
	
	if not is_overframe or not can_be_overframe(card_id):
		if card_design.get_meta("of_on", false):
			card_design.set_meta("of_on", false)
			render.hide()
			boxes.hide()
			card_design.get_node("overframe_foil").hide()
			card_design.get_node("artwork").modulate = Color(1, 1, 1)
			reset_name(card_design)
		return
	
	#Layer 2: the render, right above the normal frame, sized to the whole card
	if render == null:
		render = Sprite.new()
		render.name = "overframe_render"
		card_design.add_child(render)
		card_design.move_child(render, frame.get_index() + 1)
		boxes = Sprite.new()
		boxes.name = "overframe_boxes"
		card_design.add_child(boxes)
		card_design.move_child(boxes, render.get_index() + 1)
	var art : Texture = get_artwork(card_id)
	render.texture = art
	render.position = background.position
	render.scale = background.scale * Vector2(COVER_SIZE.x / art.get_width(), COVER_SIZE.y / art.get_height())
	render.show()
	#the normal artwork stays in its window, dimmed so the render stands out in front of it
	card_design.get_node("artwork").modulate = WINDOW_ART_TINT
	
	#Layer 3: text box + ATK/DEF box of this card's type, picked from the background the card was given
	var background_name : String = background.texture.resource_path.get_file().get_basename() if background.texture != null else ""
	boxes.texture = get_overlay(OVERLAY_FOR_BACKGROUND.get(background_name, "effect"))
	boxes.position = frame.position
	boxes.scale = frame.scale
	boxes.show()
	
	#Layer 5: the fractal foil over the whole card (texts included), below the card back
	var foil : ColorRect = card_design.get_node_or_null("overframe_foil")
	if foil == null:
		foil = ColorRect.new()
		foil.name = "overframe_foil"
		foil.mouse_filter = Control.MOUSE_FILTER_IGNORE
		foil.material = get_foil_material()
		card_design.add_child(foil)
	foil.rect_position = background.position - COVER_SIZE / 2.0
	foil.rect_size = COVER_SIZE
	var card_back = card_design.get_node_or_null("card_back")
	var foil_index = card_design.get_child_count() - 1
	if card_back != null:
		foil_index = card_back.get_index()
		if foil.get_index() < foil_index:
			foil_index -= 1
	card_design.move_child(foil, foil_index)
	foil.show()
	
	#Layer 4 is already on top. Golden name, for every card type
	set_golden_name(card_design)
	card_design.set_meta("of_on", true)

#Golden name, also used by the alternates (alt_cards.gd). apply_design must have been called on the card before.
func set_golden_name(card_design : Node):
	var card_name : Label = card_design.get_node("card_name")
	card_name.add_color_override("font_color", Color(1, 1, 1))
	card_name.add_font_override("font", get_gold_font(card_design.get_meta("of_name_font")))
	card_name.material = get_gold_material()

#Back to the scene's own font. The normal color is set by update_card_information
func reset_name(card_design : Node):
	var card_name : Label = card_design.get_node("card_name")
	card_name.material = null
	card_name.add_font_override("font", card_design.get_meta("of_name_font"))

const WINDOW_ART_TINT : Color = Color(0.55, 0.55, 0.62)
const COVER_SIZE : Vector2 = Vector2(331, 483) #card area covered by the art, in card_design pixels

var _overlay_cache : Dictionary = {}
func get_overlay(overlay_type : String) -> Texture:
	if not _overlay_cache.has(overlay_type):
		_overlay_cache[overlay_type] = load(OVERLAY_FOLDER + "overframe_" + overlay_type + ".png")
	return _overlay_cache[overlay_type]

#Same font as the card name, with a dark brown outline (the gold needs it to stand out)
var _gold_fonts : Dictionary = {}
func get_gold_font(base_font : Font) -> Font:
	if base_font == null or not base_font is DynamicFont:
		return base_font
	if not _gold_fonts.has(base_font):
		var f : DynamicFont = base_font.duplicate()
		f.outline_size = max(2, base_font.outline_size + 1)
		f.outline_color = Color(0.16, 0.08, 0.0, 0.95)
		_gold_fonts[base_font] = f
	return _gold_fonts[base_font]

#Gold gradient for the letters. The outline is drawn with the outline colour (dark) and the letters
#with the font colour (white), so only the bright pixels get the gold.
const GOLD_SHADER_CODE = """
shader_type canvas_item;

uniform float name_height = 45.0;

varying float local_y;

void vertex() {
	local_y = VERTEX.y;
}

void fragment() {
	vec4 glyph = texture(TEXTURE, UV);
	vec4 tint = COLOR;
	float t = clamp(local_y / name_height, 0.0, 1.0);
	if (tint.r + tint.g + tint.b > 1.5) {
		vec3 light = vec3(1.0, 0.97, 0.72);
		vec3 mid = vec3(1.0, 0.80, 0.22);
		vec3 dark = vec3(0.70, 0.42, 0.05);
		vec3 gold = t < 0.45 ? mix(light, mid, t / 0.45) : mix(mid, dark, (t - 0.45) / 0.55);
		//thin shine line across the letters
		gold += vec3(0.25) * smoothstep(0.06, 0.0, abs(t - 0.38));
		tint.rgb = clamp(gold, 0.0, 1.0);
	}
	COLOR = vec4(tint.rgb, tint.a * glyph.a);
}
"""

#FRACTAL FOIL: three sizes of crystal shards, one inside the other. At rest they are a faint translucent
#sheen; every 'period' seconds a soft diagonal shine sweeps the card and the shards it passes light up
#in rainbow colours with sparkling edges. Added on top of the card (blend_add), so it never darkens it.
const FOIL_SHADER_CODE = """
shader_type canvas_item;
render_mode blend_add;

uniform float strength = 1.0;
uniform float period = 4.0; //seconds between two shines
uniform float sweep_time = 1.6; //seconds the shine takes to cross the card

vec2 hash2(vec2 p) {
	p = vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)));
	return fract(sin(p) * 43758.5453);
}
//x = distance to the nearest shard edge, y = random value of the shard
vec2 voronoi(vec2 x) {
	vec2 n = floor(x);
	vec2 f = fract(x);
	float d1 = 8.0;
	float d2 = 8.0;
	float id = 0.0;
	for (int j = -1; j <= 1; j++) {
		for (int i = -1; i <= 1; i++) {
			vec2 g = vec2(float(i), float(j));
			vec2 r = g + hash2(n + g) - f;
			float d = dot(r, r);
			if (d < d1) { d2 = d1; d1 = d; id = dot(n + g, vec2(7.0, 113.0)); }
			else if (d < d2) { d2 = d; }
		}
	}
	return vec2(sqrt(d2) - sqrt(d1), fract(sin(id) * 43758.5453));
}
vec3 hue(float h) {
	return clamp(abs(mod(h * 6.0 + vec3(0.0, 4.0, 2.0), 6.0) - 3.0) - 1.0, 0.0, 1.0);
}
void fragment() {
	vec2 uv = UV * vec2(1.0, 1.46); //card proportions
	float edges = 0.0;
	float facet = 0.0;
	float amp = 1.0;
	float scale = 4.0;
	for (int k = 0; k < 3; k++) {
		vec2 v = voronoi(uv * scale + float(k) * 3.7);
		edges += amp * smoothstep(0.06, 0.0, v.x);
		facet += amp * v.y;
		amp *= 0.55;
		scale *= 2.3;
	}
	facet = fract(facet);
	
	float t = mod(TIME, period) / sweep_time; //0 to 1 while the shine crosses, then it rests off the card
	float pos = (UV.x + UV.y * 0.8) * 0.75;
	float band = exp(-pow((pos - (t * 1.6 - 0.3)) / 0.16, 2.0));
	
	vec3 silver = vec3(0.85, 0.88, 1.0);
	vec3 rainbow = hue(facet * 0.8 + pos * 0.9 + TIME * 0.05);
	vec3 glow = mix(silver, rainbow, 0.45) * (0.025 + 0.04 * facet) + silver * edges * 0.03; //at rest
	glow += (rainbow * (0.08 + 0.15 * facet) + mix(silver, rainbow, 0.6) * edges * 0.32) * band; //in the shine
	COLOR = vec4(glow * strength, 1.0);
}
"""

var _foil_material : ShaderMaterial
func get_foil_material() -> ShaderMaterial:
	if _foil_material == null:
		var shader = Shader.new()
		shader.code = FOIL_SHADER_CODE
		_foil_material = ShaderMaterial.new()
		_foil_material.shader = shader
	return _foil_material

var _gold_material : ShaderMaterial
func get_gold_material() -> ShaderMaterial:
	if _gold_material == null:
		var shader = Shader.new()
		shader.code = GOLD_SHADER_CODE
		_gold_material = ShaderMaterial.new()
		_gold_material.shader = shader
	return _gold_material
