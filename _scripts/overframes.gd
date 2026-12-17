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
#That's all: the card becomes a Mega Rare drop for every NPC that has it in its lists (npc_decks.gd),
#shows up in their Free Duel card list, and can be offered in Draft Mode.
#
#Overframes are owned and put in decks exactly like alternates (see alt_cards.gd, variant "of"):
#	PlayerData.player_of_trunk : {card_id : copies} -> 0 to 3 each, separate from the normal copies
#	PlayerData.player_deck_of  : {card_id : copies} -> how many copies in 'player_deck' are overframes
#	deck builder / reward key "ID_of", duel flag this_card_flags.of_id
#They are never sold in the shop, never rainbow, and NPCs never put them in their decks.
#
#The overlays are made by tools/make_overframe_frames.py from the normal frame and type textures.

const RARITY : String = "MR"
const ARTWORK_FOLDER : String = "res://_resources/_card_artwork/overframe/"
const OVERLAY_FOLDER : String = "res://_resources/card_design/overframe/"

#MR drop chance = UR chance * MR_PER_UR, then every rarity of that reward is scaled down so the total
#stays 100%. E.g. a reward that was always UR becomes 75% UR / 25% MR (see mr_chance_from_ur()).
const MR_PER_UR : float = 1.0 / 3.0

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
#An NPC's Mega Rares: every card in its drop lists (any rarity) that has an overframe
func npc_mr_pool(npc_lists : Dictionary) -> Array:
	var pool : Array = []
	for rarity in ["UR", "SR", "R", "C"]:
		for raw_id in npc_lists.get(rarity, []):
			var card_id = String(raw_id).pad_zeros(5)
			if can_be_overframe(card_id) and not card_id in pool:
				pool.append(card_id)
	pool.sort()
	return pool

#'ur_chance' is the chance (0 to 1) a reward had of being an Ultra Rare before Mega Rares existed.
#MR gets 1/3 of it, then everything is scaled down so it adds up to 100% again.
func mr_chance_from_ur(ur_chance : float) -> float:
	var mr = ur_chance * MR_PER_UR
	return mr / (1.0 + mr)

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
#	4. name (gold), attribute, level stars and ATK/DEF numbers, on top of everything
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
			card_design.get_node("artwork").modulate = Color(1, 1, 1)
			card_name.material = null
			card_name.add_font_override("font", card_design.get_meta("of_name_font"))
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
	
	#Layer 4 is already on top. Golden name, for every card type
	card_name.add_color_override("font_color", Color(1, 1, 1))
	card_name.add_font_override("font", get_gold_font(card_design.get_meta("of_name_font")))
	card_name.material = get_gold_material()
	card_design.set_meta("of_on", true)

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

var _gold_material : ShaderMaterial
func get_gold_material() -> ShaderMaterial:
	if _gold_material == null:
		var shader = Shader.new()
		shader.code = GOLD_SHADER_CODE
		_gold_material = ShaderMaterial.new()
		_gold_material.shader = shader
	return _gold_material
