extends Node2D

#Reward for beating a challenge: pick cards from every card in the game, alternates and overframes included.
#How many is decided in modifiers.gd (REWARDS). The picks still to be made are in the save, so closing the
#game here doesn't lose them.
#The grid works like the trunk of the deck building screen: a few card nodes are re-used while scrolling.

const DraftUI = preload("res://_scripts/draft_ui.gd")
const CardScene = preload("res://_scenes/0175card.tscn")

const COLUMNS = 13
const CELL = Vector2(65, 92)
const GRID_RECT = Rect2(22, 112, 876, 468)
const POOL_ROWS = 7 #rows on screen + buffer
const GRID_MARGIN = Vector2(8, 10)
const SELECTED_TINT = Color(1.5, 1.15, 0.35)
const NORMAL_SCALE = Vector2(0.175, 0.175)
const BIG_SCALE = Vector2(0.205, 0.205)

onready var ui : Control = $ui
onready var card_info_box = $user_interface/card_info_box

var picks_total : int = 0
var picked : Array = [] #keys: card ID, "ID_alt" or "ID_of" (see alt_cards.gd)
var shown_keys : Array = [] #cards that match the search and the filter, sorted
var sort_type : String = "name"
var version_filter : String = "all" #"all", "" (normal), "alt" or "of"
var highlighted_key : String = ""

var scroll : ScrollContainer
var grid : Control
var pool : Array = []
var drawn_keys : Dictionary = {} #pool node -> key it has drawn
var first_row : int = -1
var search_box : LineEdit
var no_results : Label
var picked_title : Label
var picked_list : VBoxContainer
var confirm_button : Button
var sort_buttons : Dictionary = {}
var filter_buttons : Dictionary = {}

func _ready():
	$scene_transitioner.entering_this_scene()
	for node_name in ["colored_bar", "card_name", "atk_def", "extra_icons", "card_text"]:
		card_info_box.get_node(node_name).hide()
	
	picks_total = int(min(Modifiers.reward_picks_left(), copies_available()))
	build_background()
	build_filters()
	build_grid()
	build_picked_panel()
	refresh_cards()
	refresh_picked()

#---------------------------------------------------------------------------------------------------
# RULES
#---------------------------------------------------------------------------------------------------
#The "Token" monsters only exist on the field, so they can't be picked
func is_pickable(card_id : String) -> bool:
	return CardList.card_list[card_id].card_name != "Token"

#Every version of a card has its own limit of 3 copies in the trunk
func copies_left(key : String) -> int:
	var owned = AltCards.owned(AltCards.base_id(key), AltCards.key_variant(key))
	return int(max(0, AltCards.MAX_COPIES - owned - picked.count(key)))

func card_versions(card_id : String) -> Array:
	var keys : Array = [card_id]
	if Overframes.can_be_overframe(card_id):
		keys.append(AltCards.make_key(card_id, AltCards.VARIANT_OF))
	if AltCards.can_be_alt(card_id):
		keys.append(AltCards.make_key(card_id, AltCards.VARIANT_ALT))
	return keys

#Someone who already owns (almost) everything can't be asked for more cards than there are
func copies_available() -> int:
	var total : int = 0
	for card_id in CardList.card_list.keys():
		if is_pickable(card_id):
			for key in card_versions(card_id):
				total += copies_left(key)
	return total

func pick(key : String):
	if picked.size() >= picks_total or copies_left(key) == 0:
		SoundControl.play_sound("poc_unable")
		return
	SoundControl.play_sound("poc_move")
	picked.append(key)
	refresh_picked()
	refresh_grid(true)

func unpick(index : int):
	if index >= picked.size():
		return
	SoundControl.play_sound("poc_move")
	picked.remove(index)
	refresh_picked()
	refresh_grid(true)

#---------------------------------------------------------------------------------------------------
# SCREEN
#---------------------------------------------------------------------------------------------------
func build_background():
	var bg = TextureRect.new()
	bg.texture = load("res://_resources/tournament/bg_stadium_blur.png")
	bg.expand = true
	bg.rect_size = Vector2(1280, 720)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(bg)
	var darken = ColorRect.new()
	darken.color = Color(0, 0, 0, 0.6)
	darken.rect_size = Vector2(1280, 720)
	darken.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(darken)
	var top_box = TextureRect.new()
	top_box.texture = load("res://_resources/scene_duel/top_info_box.png")
	top_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(top_box)
	var title = DraftUI.label(Modifiers.text("reward_title"), 46)
	title.get_font("font").outline_size = 2
	title.get_font("font").outline_color = Color(0, 0, 0)
	title.align = Label.ALIGN_CENTER
	title.valign = Label.VALIGN_CENTER
	title.rect_position = Vector2(0, -12)
	title.rect_size = Vector2(1280, 64)
	ui.add_child(title)

func build_filters():
	search_box = LineEdit.new()
	search_box.name = "search"
	search_box.placeholder_text = Modifiers.text("search")
	search_box.clear_button_enabled = true
	search_box.context_menu_enabled = false
	search_box.add_font_override("font", DraftUI.font(18))
	search_box.add_stylebox_override("normal", DraftUI.style(DraftUI.PANEL_BG, DraftUI.GOLD, 1, 5))
	search_box.add_stylebox_override("focus", DraftUI.style(Color(0, 0, 0, 0), DraftUI.GOLD, 2, 5))
	search_box.rect_position = Vector2(22, 62)
	search_box.rect_size = Vector2(270, 40)
	search_box.connect("text_changed", self, "_on_search_changed")
	ui.add_child(search_box)
	
	var x = 304
	for type in ["name", "atk", "def", "type", "attr"]:
		var button = add_filter_button(GameLanguage.deck_building[type][PlayerData.game_language], x, 84, "_on_sort_pressed", type)
		sort_buttons[type] = button
		x += 90
	x = 770
	for version in ["all", "", "alt", "of"]:
		var button = add_filter_button(Modifiers.text("filter_" + (version if version != "" else "normal")), x, 116, "_on_filter_pressed", version)
		filter_buttons[version] = button
		x += 122
	color_filter_buttons()

func add_filter_button(text : String, x : float, width : float, method : String, value : String) -> Button:
	var button = DraftUI.button(text, Vector2(width, 40), 15)
	button.rect_position = Vector2(x, 62)
	button.connect("pressed", self, method, [value])
	ui.add_child(button)
	return button

func color_filter_buttons():
	for type in sort_buttons.keys():
		paint_button(sort_buttons[type], type == sort_type)
	for version in filter_buttons.keys():
		paint_button(filter_buttons[version], version == version_filter)

func paint_button(button : Button, selected : bool):
	for state in ["normal", "hover"]:
		button.add_stylebox_override(state, DraftUI.menu_button_style(SELECTED_TINT if selected else Color(1, 1, 1)))

func build_grid():
	ui.add_child(DraftUI.panel(GRID_RECT))
	scroll = ScrollContainer.new()
	scroll.name = "scroll"
	scroll.scroll_horizontal_enabled = false
	scroll.rect_position = GRID_RECT.position + Vector2(4, 4)
	scroll.rect_size = GRID_RECT.size - Vector2(8, 8)
	ui.add_child(scroll)
	grid = Control.new()
	grid.name = "grid"
	grid.mouse_filter = Control.MOUSE_FILTER_PASS
	scroll.add_child(grid)
	
	for _i in range(COLUMNS * POOL_ROWS):
		var node = CardScene.instance()
		#The node's own click is the one of the deck building screen
		node.disconnect("button_up", node, "_on_0175card_button_up")
		node.connect("button_up", self, "_on_grid_card_pressed", [node])
		node.mouse_filter = Control.MOUSE_FILTER_PASS #so the mouse wheel reaches the scroll
		grid.add_child(node)
		node.hide()
		pool.append(node)
	scroll.get_v_scrollbar().connect("value_changed", self, "_on_scrolled")
	
	no_results = DraftUI.label(Modifiers.text("no_results"), 22, false, Color(0.8, 0.8, 0.8))
	no_results.align = Label.ALIGN_CENTER
	no_results.rect_position = GRID_RECT.position + Vector2(0, 200)
	no_results.rect_size = Vector2(GRID_RECT.size.x, 30)
	ui.add_child(no_results)

func build_picked_panel():
	var panel = DraftUI.panel(Rect2(910, 112, 348, 468))
	ui.add_child(panel)
	picked_title = DraftUI.label("", 22, false, DraftUI.GOLD)
	picked_title.align = Label.ALIGN_CENTER
	picked_title.rect_position = Vector2(0, 10)
	picked_title.rect_size = Vector2(348, 28)
	panel.add_child(picked_title)
	var hint = DraftUI.label(Modifiers.text("reward_hint"), 13, false, Color(0.8, 0.8, 0.8))
	hint.align = Label.ALIGN_CENTER
	hint.rect_position = Vector2(14, 40)
	panel.add_child(hint)
	DraftUI.make_wrapping(hint, Vector2(320, 34))
	
	var list_scroll = ScrollContainer.new()
	list_scroll.scroll_horizontal_enabled = false
	list_scroll.rect_position = Vector2(12, 84)
	list_scroll.rect_size = Vector2(326, 306)
	panel.add_child(list_scroll)
	picked_list = VBoxContainer.new()
	picked_list.name = "picked_list"
	picked_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	picked_list.add_constant_override("separation", 4)
	list_scroll.add_child(picked_list)
	
	confirm_button = DraftUI.button(Modifiers.text("reward_confirm"), Vector2(320, 54), 24)
	confirm_button.rect_position = Vector2(14, 402)
	confirm_button.connect("pressed", self, "_on_confirm_pressed")
	panel.add_child(confirm_button)

func refresh_picked():
	picked_title.text = Modifiers.text("reward_picked") % [picked.size(), picks_total]
	confirm_button.disabled = picked.size() < picks_total
	for child in picked_list.get_children():
		picked_list.remove_child(child)
		child.queue_free()
	for i in range(picked.size()):
		var card_id = AltCards.base_id(picked[i])
		var row = Button.new()
		row.focus_mode = Control.FOCUS_NONE
		row.mouse_filter = Control.MOUSE_FILTER_PASS
		row.rect_min_size = Vector2(306, 46)
		row.clip_text = true
		row.align = Button.ALIGN_LEFT
		row.text = version_prefix(picked[i]) + CardList.card_list[card_id].card_name
		row.hint_tooltip = CardList.card_list[card_id].card_name
		row.icon = CardSorter.get_artwork(card_id)
		row.expand_icon = true
		row.add_font_override("font", DraftUI.font(14))
		row.add_color_override("font_color", version_color(picked[i]))
		row.add_color_override("font_color_hover", version_color(picked[i]))
		row.add_stylebox_override("normal", DraftUI.style(Color(0, 0, 0, 0.45), Color(0, 0, 0, 0), 0, 4))
		row.add_stylebox_override("hover", DraftUI.style(Color(0.45, 0.08, 0.06, 0.7), Color(1, 0.4, 0.3), 1, 4))
		row.connect("pressed", self, "unpick", [i])
		picked_list.add_child(row)

func version_prefix(key : String) -> String:
	match AltCards.key_variant(key):
		AltCards.VARIANT_ALT: return "(ALT) "
		AltCards.VARIANT_OF: return "(MR) "
	return ""

func version_color(key : String) -> Color:
	match AltCards.key_variant(key):
		AltCards.VARIANT_ALT: return Color(0.65, 0.9, 1)
		AltCards.VARIANT_OF: return DraftUI.GOLD
	return Color(1, 1, 1)

#---------------------------------------------------------------------------------------------------
# GRID
#---------------------------------------------------------------------------------------------------
func refresh_cards():
	var search = search_box.text.strip_edges().to_lower()
	shown_keys = []
	for card_id in CardSorter.get_order(sort_type):
		if not is_pickable(card_id):
			continue
		if search != "" and CardList.card_list[card_id].card_name.to_lower().find(search) == -1:
			continue
		for key in card_versions(card_id):
			if version_filter == "all" or AltCards.key_variant(key) == version_filter:
				shown_keys.append(key)
	
	no_results.visible = shown_keys.empty()
	var rows = int(ceil(float(shown_keys.size()) / COLUMNS))
	grid.rect_min_size = Vector2(GRID_RECT.size.x - 30, rows * CELL.y + GRID_MARGIN.y * 2)
	scroll.scroll_vertical = 0
	refresh_grid(true)

func refresh_grid(force : bool = false):
	var rows = int(ceil(float(shown_keys.size()) / COLUMNS))
	var new_first_row = int(clamp(floor((scroll.scroll_vertical - GRID_MARGIN.y) / CELL.y), 0, max(0, rows - POOL_ROWS)))
	if new_first_row == first_row and not force:
		return
	first_row = new_first_row
	
	#Every cell always uses the same node, so scrolling one row only redraws one row
	for row in range(first_row, first_row + POOL_ROWS):
		for column in range(COLUMNS):
			var node = pool[(row % POOL_ROWS) * COLUMNS + column]
			var index = row * COLUMNS + column
			if index >= shown_keys.size():
				node.hide()
				continue
			var key : String = shown_keys[index]
			if drawn_keys.get(node, "") != key:
				node.update_card_information(AltCards.base_id(key), AltCards.key_variant(key))
				drawn_keys[node] = key
			node.rect_position = GRID_MARGIN + Vector2(column * CELL.x, (row) * CELL.y)
			node.modulate = Color(0.35, 0.35, 0.35) if copies_left(key) == 0 else Color(1, 1, 1)
			var counter = node.get_node("z_indexer/trunk_counter") #copies the player owns
			counter.text = String(AltCards.owned(AltCards.base_id(key), AltCards.key_variant(key)) + picked.count(key))
			counter.show()
			node.get_node("z_indexer/card_design").rect_scale = BIG_SCALE if key == highlighted_key else NORMAL_SCALE
			node.get_node("z_indexer").z_index = 1 if key == highlighted_key else 0
			node.show()

func _on_scrolled(_value):
	refresh_grid()

#Like in the deck building screen: the first click shows the card, the second one picks it
func _on_grid_card_pressed(node):
	var key : String = drawn_keys[node]
	if key == highlighted_key:
		pick(key)
		return
	SoundControl.play_sound("poc_cursor")
	highlighted_key = key
	card_info_box.update_user_interface(node)
	refresh_grid(true)

func _on_search_changed(_text):
	refresh_cards()

func _on_sort_pressed(type : String):
	SoundControl.play_sound("poc_decide")
	sort_type = type
	color_filter_buttons()
	refresh_cards()

func _on_filter_pressed(version : String):
	SoundControl.play_sound("poc_decide")
	version_filter = version
	color_filter_buttons()
	refresh_cards()

#---------------------------------------------------------------------------------------------------
func _on_confirm_pressed():
	SoundControl.play_sound("poc_decide")
	confirm_button.disabled = true
	Modifiers.claim_reward(picked)
	$scene_transitioner.scene_transition("main_menu")
