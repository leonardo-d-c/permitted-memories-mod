extends Node

const DraftUI = preload("res://_scripts/draft_ui.gd")

#CARD VIEWER (autoload "CardViewer")
#Right-click a card to see it full size (same size as in the shop) with all of its information on the right.
#Right-click again, left-click anywhere or press Esc to close it. While it's open, nothing behind it can be clicked.
#
#Where it works (see viewable_cards()):
#	duel_scene     -> the cards in your hand only (cards on the field already have the info box at the bottom)
#	deck_building  -> your trunk (left) and your deck (right)
#	reward_scene   -> the 3 reward cards, once they are turned face up
#	free_duel      -> the drop list of a duelist, before the duel (Mega Rare row included)
#	draft_scene    -> the cards offered on the Draft Mode picking screen
#Cards showing their back are never opened, so nothing hidden can be revealed.
#Alternates (rainbow) and overframes are shown as they are, because the big card copies the variant of the clicked card.

const CARD_SIZE : Vector2 = Vector2(331, 480) #card_visual_only at scale 1, the size of the card in the shop
const CARD_POSITION : Vector2 = Vector2(150, 120)
const INFO_POSITION : Vector2 = Vector2(540, 134) #the panel lines up with the card (top 120, bottom 600)
const INFO_WIDTH : float = 690.0
const TEXT_BOX_MIN_HEIGHT : float = 90.0 #the text box takes the rest of the panel, long texts scroll
const DIM_COLOR : Color = Color(0, 0, 0, 0.82)
const FADE_TIME : float = 0.12

const TEXTS : Dictionary = {
	"level" : {"en" : "Level", "pt" : "Nível"},
	"rank" : {"en" : "Rank", "pt" : "Classe"},
	"guardian_stars" : {"en" : "Guardian Stars", "pt" : "Estrelas Guardiãs"},
	"rarity" : {"en" : "Rarity", "pt" : "Raridade"},
	"password" : {"en" : "Password", "pt" : "Senha"},
	"owned" : {"en" : "You own", "pt" : "Você tem"},
	"normal" : {"en" : "normal", "pt" : "normal"},
	"alternate" : {"en" : "alternate", "pt" : "alternativa"},
	"overframe" : {"en" : "overframe", "pt" : "overframe"},
	"alternate_version" : {"en" : "Alternate version (rainbow)", "pt" : "Versão alternativa (arco-íris)"},
	"overframe_version" : {"en" : "Overframe version", "pt" : "Versão overframe"},
	"close_hint" : {"en" : "Right-click, click or Esc to close", "pt" : "Clique direito, clique ou Esc para fechar"},
}

var is_open : bool = false

var layer : CanvasLayer
var root : Control
var big_card : Node #card_visual_only instance
var card_text_gd : Node #card_text.gd, to build the card text exactly like the info box does
var name_label : Label
var version_label : Label
var type_row : HBoxContainer
var stats_label : Label
var stars_row : HBoxContainer
var rarity_row : HBoxContainer
var password_label : Label
var owned_label : Label
var text_label : RichTextLabel
var tween : Tween

#---------------------------------------------------------------------------------------------------
func _ready():
	pause_mode = Node.PAUSE_MODE_PROCESS
	build_ui()

func _input(event):
	if is_open:
		var close = false
		if event is InputEventMouseButton and event.pressed and event.button_index in [BUTTON_LEFT, BUTTON_RIGHT]:
			close = true
		elif event is InputEventKey and event.pressed and not event.echo and event.scancode == KEY_ESCAPE:
			close = true
		if close:
			get_tree().set_input_as_handled()
			close_viewer()
		return

	if event is InputEventMouseButton and event.pressed and event.button_index == BUTTON_RIGHT:
		var card = card_under_mouse()
		if card != null:
			get_tree().set_input_as_handled()
			open_viewer(card)

#---------------------------------------------------------------------------------------------------
# Which cards can be opened
#---------------------------------------------------------------------------------------------------
func viewable_cards() -> Array:
	var scene = get_tree().get_current_scene()
	if scene == null:
		return []
	var cards : Array = []
	match scene.get_name():
		"duel_scene":
			if scene.has_node("player_hand"):
				cards += scene.get_node("player_hand").get_children()
		"deck_building":
			for grid_path in ["panel_left/ScrollContainer/MarginContainer/GridContainer", "panel_right/deck_cards/MarginContainer/GridContainer"]:
				if scene.has_node(grid_path):
					cards += scene.get_node(grid_path).get_children()
		"reward_scene":
			if scene.has_node("cards_reward/HBoxContainer"):
				cards += scene.get_node("cards_reward/HBoxContainer").get_children()
		"free_duel": #the duelist's drop list, before the duel
			if scene.has_node("panel_right/duelist_cards/MarginContainer/GridContainer"):
				cards += scene.get_node("panel_right/duelist_cards/MarginContainer/GridContainer").get_children()
		"modifier_reward":
			cards += scene.pool
		"draft_scene":
			if "option_nodes" in scene:
				cards += scene.option_nodes
	return cards

func card_under_mouse() -> Node:
	var found : Node = null
	for card in viewable_cards():
		if not is_instance_valid(card) or not (card is Control) or not ("this_card_id" in card):
			continue
		if not CardList.card_list.has(card.this_card_id):
			continue
		if not is_mouse_over(card) or is_showing_back(card):
			continue
		#Overlapping cards: the one drawn last (on top) wins
		if found == null or card.z_index > found.z_index or (card.z_index == found.z_index and card.is_greater_than(found)):
			found = card
	return found

#Works for rotated and scaled cards (hand) and cards inside scrolling panels (trunk)
func is_mouse_over(control : Control) -> bool:
	if not control.is_visible_in_tree():
		return false
	if not Rect2(Vector2.ZERO, control.rect_size).has_point(control.get_local_mouse_position()):
		return false
	var parent = control.get_parent()
	while parent != null:
		if parent is Control and parent.rect_clip_content:
			if not Rect2(Vector2.ZERO, parent.rect_size).has_point(parent.get_local_mouse_position()):
				return false
		parent = parent.get_parent()
	return true

func is_showing_back(card : Node) -> bool:
	#Empty slots of the drop list keep their button but hide the card itself
	var z_indexer = card.get_node_or_null("z_indexer")
	if z_indexer != null and not z_indexer.is_visible():
		return true
	if "this_card_flags" in card and card.this_card_flags.get("is_facedown", false):
		return true
	for back_path in ["card_design/card_back", "z_indexer/card_design/card_back"]:
		var back = card.get_node_or_null(back_path)
		if back != null and back.is_visible():
			return true
	return false

func card_variant(card : Node) -> String:
	if "this_card_variant" in card: #deck builder (0175card) and card_visual_only
		return card.this_card_variant
	return AltCards.node_variant(card) #duel cards keep it in their flags

#---------------------------------------------------------------------------------------------------
# Open / close
#---------------------------------------------------------------------------------------------------
func open_viewer(card : Node):
	var card_id : String = card.this_card_id
	var variant : String = card_variant(card)

	#The big card copies the clicked card's flags (fusion color, ATK/DEF changes) and variant
	var flags : Dictionary = card.this_card_flags if "this_card_flags" in card else {}
	big_card.this_card_flags.fusion_type = flags.get("fusion_type", null)
	big_card.this_card_flags.atk_up = flags.get("atk_up", 0)
	big_card.this_card_flags.def_up = flags.get("def_up", 0)
	big_card.this_card_flags.is_facedown = false
	AltCards.set_node_variant(big_card, card_id, variant)
	big_card.update_card_information(card_id, variant)

	fill_info(card_id, variant, flags)

	is_open = true
	root.show()
	tween.stop_all()
	tween.interpolate_property(root, "modulate", Color(1, 1, 1, 0), Color(1, 1, 1, 1), FADE_TIME, Tween.TRANS_LINEAR, Tween.EASE_OUT)
	tween.start()

func close_viewer():
	is_open = false
	tween.stop_all()
	root.hide()

#---------------------------------------------------------------------------------------------------
# Information on the right
#---------------------------------------------------------------------------------------------------
func fill_info(card_id : String, variant : String, flags : Dictionary):
	var card : Dictionary = CardList.card_list[card_id]
	var is_monster : bool = not card.attribute in ["spell", "trap"]

	#Name (golden for overframes, like on the card)
	name_label.text = card.card_name
	name_label.add_color_override("font_color", DraftUI.GOLD if variant == AltCards.VARIANT_OF else Color(1, 1, 1))

	#Alternate / overframe version
	match variant:
		AltCards.VARIANT_ALT:
			version_label.text = txt("alternate_version")
			version_label.show()
		AltCards.VARIANT_OF:
			version_label.text = txt("overframe_version")
			version_label.show()
		_:
			version_label.hide()

	#Attribute, type and level
	for child in type_row.get_children():
		child.queue_free()
	if is_monster:
		add_icon_and_text(type_row, "res://_resources/_attributes/" + card.attribute + ".png", translated(GameLanguage.attributes, card.attribute))
		add_icon_and_text(type_row, "res://_resources/_types/" + card.type + ".png", translated(GameLanguage.types, card.type))
		if card.level != null and int(card.level) > 0: #Link monsters have no level
			var level_word = txt("rank") if card.count_as == "xyz" else txt("level")
			add_icon_and_text(type_row, "res://_resources/card_design/star_level.png", level_word + " " + String(card.level))
	else:
		var kind : String = translated(GameLanguage.types, card.attribute)
		if card.type != card.attribute:
			kind = translated(GameLanguage.types, card.type) + " " + kind
		add_icon_and_text(type_row, "res://_resources/_attributes/" + card.attribute + ".png", kind)

	#ATK / DEF
	if is_monster:
		var atk = clamp(card.atk + int(flags.get("atk_up", 0)), 0, 9999)
		var def = clamp(card.def + int(flags.get("def_up", 0)), 0, 9999)
		stats_label.text = "ATK " + String(atk) + "   /   DEF " + String(def)
		stats_label.show()
	else:
		stats_label.hide()

	#Guardian Stars
	for child in stars_row.get_children():
		child.queue_free()
	var stars : Array = GuardianStars.get_card_stars(card_id)
	if stars.size() > 0:
		stars_row.add_child(DraftUI.label(txt("guardian_stars") + ":", 20))
		for star in stars:
			add_icon_and_text(stars_row, "", GuardianStars.get_star_name(star), GuardianStars.get_star_icon(star))
		stars_row.show()
	else:
		stars_row.hide()

	#Rarity (the one most NPCs drop it as, like in Draft Mode). Overframes are always Mega Rare.
	for child in rarity_row.get_children():
		child.queue_free()
	var rarity : String = ""
	if variant == AltCards.VARIANT_OF:
		rarity = Overframes.RARITY
	else:
		DraftMode.build_card_pool()
		if DraftMode.card_rarity.has(card_id):
			rarity = DraftMode.get_rarity(card_id)
	if rarity != "":
		rarity_row.add_child(DraftUI.label(txt("rarity") + ":", 20))
		var badge = DraftUI.rarity_badge(rarity, 1.6)
		badge.rect_min_size = badge.rect_size
		rarity_row.add_child(badge)
		rarity_row.add_child(DraftUI.label(DraftUI.rarity_name(rarity), 20, false, DraftUI.RARITY_COLORS.get(rarity, Color(1, 1, 1))))
		rarity_row.show()
	else:
		rarity_row.hide()

	#Password
	var passcode = String(card.get("passcode", ""))
	password_label.text = txt("password") + ": " + passcode
	password_label.visible = passcode != ""

	#Copies owned (not shown in Draft Mode, where the cards aren't from your trunk)
	var scene = get_tree().get_current_scene()
	if scene != null and scene.get_name() == "draft_scene":
		owned_label.hide()
	else:
		var owned_parts : Array = [String(PlayerData.player_trunk.get(card_id, 0)) + " " + txt("normal")]
		if AltCards.can_be_alt(card_id) or AltCards.owned(card_id, AltCards.VARIANT_ALT) > 0:
			owned_parts.append(String(AltCards.owned(card_id, AltCards.VARIANT_ALT)) + " " + txt("alternate"))
		if Overframes.can_be_overframe(card_id) or AltCards.owned(card_id, AltCards.VARIANT_OF) > 0:
			owned_parts.append(String(AltCards.owned(card_id, AltCards.VARIANT_OF)) + " " + txt("overframe"))
		owned_label.text = txt("owned") + ": " + PoolStringArray(owned_parts).join("  ·  ")
		owned_label.show()

	#Card text, built exactly like the info box at the bottom of the screen (one line per effect for multiple effects)
	text_label.text = card_text_gd.get_card_text(card_id, null, variant == AltCards.VARIANT_OF)
	text_label.scroll_to_line(0)

func add_icon_and_text(row : HBoxContainer, icon_path : String, text : String, icon_texture : Texture = null):
	var icon = TextureRect.new()
	icon.texture = icon_texture if icon_texture != null else (load(icon_path) if ResourceLoader.exists(icon_path) else null)
	icon.expand = true
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.rect_min_size = Vector2(30, 30)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if icon.texture != null:
		row.add_child(icon)
	var l = DraftUI.label(text, 20)
	row.add_child(l)
	var spacer = Control.new()
	spacer.rect_min_size = Vector2(14, 0)
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(spacer)

func txt(key : String) -> String:
	return TEXTS[key].get(PlayerData.game_language, TEXTS[key].en)

func translated(dict : Dictionary, key) -> String:
	if key == null:
		return ""
	if dict.has(key):
		return dict[key].get(PlayerData.game_language, dict[key].get("en", String(key).capitalize()))
	return String(key).capitalize()

#---------------------------------------------------------------------------------------------------
# UI (built once, in code)
#---------------------------------------------------------------------------------------------------
func build_ui():
	layer = CanvasLayer.new()
	layer.layer = 100 #over everything, scene transitions included
	add_child(layer)

	root = Control.new()
	root.rect_size = Vector2(1280, 720)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.add_child(root)

	var dim = ColorRect.new()
	dim.color = DIM_COLOR
	dim.rect_size = Vector2(1280, 720)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP #the duel/deck builder behind can't be clicked
	root.add_child(dim)

	#The big card, same size as in the shop
	big_card = load("res://_scenes/card_visual_only.tscn").instance()
	big_card.anchor_right = 0
	big_card.anchor_bottom = 0
	big_card.rect_pivot_offset = Vector2.ZERO
	big_card.rect_min_size = CARD_SIZE
	big_card.rect_size = CARD_SIZE
	big_card.rect_position = CARD_POSITION
	big_card.rect_scale = Vector2(1, 1)
	big_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	big_card.focus_mode = Control.FOCUS_NONE
	root.add_child(big_card)

	#Information panel
	var panel = DraftUI.panel(Rect2(INFO_POSITION - Vector2(20, 14), Vector2(INFO_WIDTH + 40, CARD_SIZE.y)))
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(panel)

	var box = VBoxContainer.new()
	box.rect_position = INFO_POSITION
	box.rect_size = Vector2(INFO_WIDTH, CARD_POSITION.y + CARD_SIZE.y - INFO_POSITION.y - 12)
	box.add_constant_override("separation", 10)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(box)

	name_label = DraftUI.label("", 46, true)
	name_label.clip_text = true
	name_label.rect_min_size = Vector2(INFO_WIDTH, 0)
	box.add_child(name_label)

	version_label = DraftUI.label("", 18, false, Color(0.8, 0.85, 1.0))
	box.add_child(version_label)

	type_row = new_row()
	box.add_child(type_row)

	stats_label = DraftUI.label("", 36, true, DraftUI.GOLD)
	box.add_child(stats_label)

	stars_row = new_row()
	box.add_child(stars_row)

	rarity_row = new_row()
	box.add_child(rarity_row)

	password_label = DraftUI.label("", 18, false, Color(0.85, 0.85, 0.85))
	box.add_child(password_label)

	owned_label = DraftUI.label("", 18, false, Color(0.85, 0.85, 0.85))
	box.add_child(owned_label)

	var line = ColorRect.new()
	line.color = Color(DraftUI.GOLD.r, DraftUI.GOLD.g, DraftUI.GOLD.b, 0.5)
	line.rect_min_size = Vector2(INFO_WIDTH, 2)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(line)

	text_label = RichTextLabel.new()
	text_label.bbcode_enabled = false
	text_label.scroll_active = true
	text_label.rect_min_size = Vector2(INFO_WIDTH, TEXT_BOX_MIN_HEIGHT)
	text_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	text_label.add_font_override("normal_font", DraftUI.font(20))
	text_label.add_color_override("default_color", Color(1, 1, 1))
	text_label.add_constant_override("line_separation", 6)
	text_label.mouse_filter = Control.MOUSE_FILTER_STOP #mouse wheel scrolls long texts
	box.add_child(text_label)

	var hint = DraftUI.label(txt("close_hint"), 14, false, Color(0.7, 0.7, 0.7))
	hint.rect_position = Vector2(INFO_POSITION.x - 20, CARD_POSITION.y + CARD_SIZE.y + 14)
	root.add_child(hint)

	#card_text.gd builds the card text. It looks for '../card_text/toggle_img_txt' (the info box button it hides),
	#and it must sit deep enough that '../../../../' is not the scene tree root (that's only for duel ritual texts).
	var text_holder = Control.new()
	text_holder.name = "text_holder"
	text_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text_holder.hide()
	root.add_child(text_holder)
	var fake_info_box = Control.new()
	fake_info_box.name = "card_text"
	text_holder.add_child(fake_info_box)
	var fake_toggle = Control.new()
	fake_toggle.name = "toggle_img_txt"
	fake_info_box.add_child(fake_toggle)
	card_text_gd = Node.new()
	card_text_gd.name = "card_text_gd"
	card_text_gd.set_script(load("res://_scripts/card_text.gd"))
	text_holder.add_child(card_text_gd)

	tween = Tween.new()
	add_child(tween)

	root.hide()

func new_row() -> HBoxContainer:
	var row = HBoxContainer.new()
	row.add_constant_override("separation", 6)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return row
