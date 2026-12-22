extends Node2D

#Draft Mode screen: start a draft, then pick 1 of 3 cards until the deck is complete.
#All the rules and the saved progress are in draft_mode.gd (autoload DraftMode).

const DraftUI = preload("res://_scripts/draft_ui.gd")
const CARD_SCALE = 0.82
const CARD_SIZE = Vector2(330, 480)

onready var ui : Control = $ui
onready var card_info_box = $user_interface/card_info_box
var info_proxy : Node

#Picking screen nodes
var title_label : Label
var progress_bar : ProgressBar
var option_nodes : Array = [] #card_visual_only instances
var option_frames : Array = [] #highlight behind each option
var option_badges : Array = []
var option_rarity_labels : Array = []
var hint_label : Label
var pick_button : Button
var deck_header : Label
var deck_subheader : Label
var deck_list : ItemList
var deck_list_ids : Array = []
var busy_label : Label

var selected_index : int = -1
var busy : bool = false #true while a pick is being saved or the NPCs are drafting

func _ready():
	$scene_transitioner.entering_this_scene()

	#Initialize stuff on 'card_info_box' hidden, like the other screens do
	card_info_box.get_node("card_name").hide()
	card_info_box.get_node("atk_def").hide()
	card_info_box.get_node("extra_icons").hide()
	card_info_box.get_node("card_text").hide()
	card_info_box.get_node("colored_bar").hide()

	info_proxy = DraftUI.InfoProxy.new()
	add_child(info_proxy)

	build_background()

	match DraftMode.get_state():
		"drafting":
			build_picking_screen()
			refresh_picking_screen()
		"tournament":
			#Draft is done, the tournament screen takes over
			$scene_transitioner.scene_transition("draft_tournament")
		_:
			build_intro_screen()

#---------------------------------------------------------------------------------------------------
func build_background():
	var bg = TextureRect.new()
	bg.texture = load("res://_resources/tournament/bg_stadium_blur.png")
	bg.expand = true
	bg.rect_size = Vector2(1280, 720)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(bg)
	var darken = ColorRect.new()
	darken.color = Color(0, 0, 0, 0.45)
	darken.rect_size = Vector2(1280, 720)
	darken.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(darken)

	var top_box = TextureRect.new()
	top_box.texture = load("res://_resources/scene_duel/top_info_box.png")
	top_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(top_box)
	title_label = DraftUI.label(DraftMode.text("title"), 40, true)
	title_label.align = Label.ALIGN_CENTER
	title_label.valign = Label.VALIGN_CENTER
	title_label.rect_position = Vector2(0, -12)
	title_label.rect_size = Vector2(1280, 64)
	ui.add_child(title_label)

	var back_button = Button.new()
	back_button.icon = load("res://_resources/scene_deck_building/back_button.png")
	back_button.flat = true
	back_button.focus_mode = Control.FOCUS_NONE
	back_button.rect_position = Vector2(2, 2)
	back_button.connect("pressed", self, "_on_back_pressed")
	ui.add_child(back_button)

#---------------------------------------------------------------------------------------------------
# Intro: no draft yet, or the last one is over
#---------------------------------------------------------------------------------------------------
func build_intro_screen():
	var box = DraftUI.panel(Rect2(240, 90, 800, 470))
	ui.add_child(box)

	var intro = DraftUI.label(DraftMode.text("intro"), 20)
	intro.align = Label.ALIGN_CENTER
	intro.rect_position = Vector2(30, 25)
	box.add_child(intro)
	DraftUI.make_wrapping(intro, Vector2(740, 100))

	#Rarity chances, straight from the config
	var odds_title = DraftUI.label(DraftMode.text("odds"), 24, true, DraftUI.GOLD)
	odds_title.align = Label.ALIGN_CENTER
	odds_title.rect_position = Vector2(0, 150)
	odds_title.rect_size = Vector2(800, 30)
	box.add_child(odds_title)
	var weights : Dictionary = DraftMode.DraftConfig.RARITY_WEIGHTS
	var total = 0.0
	for rarity in DraftMode.RARITIES:
		total += max(0.0, float(weights.get(rarity, 0)))
	#One column per rarity, spread evenly across the panel (800 wide, 20 of margin on each side)
	var column_width = 760.0 / DraftMode.RARITIES.size()
	var x = 20.0
	for rarity in DraftMode.RARITIES:
		var badge = DraftUI.rarity_badge(rarity, 2.5)
		badge.rect_position = Vector2(x + (column_width - badge.rect_size.x) / 2.0, 195)
		box.add_child(badge)
		var percent = 0.0 if total <= 0 else float(weights.get(rarity, 0)) * 100.0 / total
		var odds = DraftUI.label(DraftUI.rarity_name(rarity) + "\n" + String(stepify(percent, 0.1)) + "%", 18, false, DraftUI.RARITY_COLORS[rarity])
		odds.align = Label.ALIGN_CENTER
		odds.rect_position = Vector2(x, 240)
		odds.rect_size = Vector2(column_width, 50)
		box.add_child(odds)
		x += column_width

	#How the last draft ended
	var last_text = ""
	var s = DraftMode.session()
	match DraftMode.get_state():
		"won":
			last_text = DraftMode.text("champion")
		"lost":
			if DraftMode.was_retired():
				last_text = DraftMode.text("last_draft") + ": " + DraftMode.text("retired")
			else:
				var opponent = DraftMode.get_current_opponent()
				last_text = DraftMode.text("defeat") + " - " + DraftMode.npc_display_name(String(opponent.get("name", "")))
	if last_text != "":
		var last = DraftUI.label(last_text, 20, false, Color(0.8, 0.8, 0.8))
		last.align = Label.ALIGN_CENTER
		last.rect_position = Vector2(0, 315)
		last.rect_size = Vector2(800, 30)
		box.add_child(last)

	var start = DraftUI.button(DraftMode.text("new_draft") if DraftMode.has_session() else DraftMode.text("start_draft"), Vector2(320, 64), 32)
	start.rect_position = Vector2(240, 362)
	start.connect("pressed", self, "_on_start_pressed")
	box.add_child(start)

	var hint = DraftUI.label(DraftMode.text("abandon_hint"), 14, false, Color(0.7, 0.7, 0.7))
	hint.align = Label.ALIGN_CENTER
	hint.rect_position = Vector2(0, 440)
	hint.rect_size = Vector2(800, 20)
	box.add_child(hint)

func _on_start_pressed():
	if busy:
		return
	busy = true
	SoundControl.play_sound("poc_decide")
	if DraftMode.start_new_draft():
		$scene_transitioner.scene_transition("draft_scene") #reload this screen in picking mode
	else:
		busy = false
		SoundControl.play_sound("poc_unable")
		show_error()

func show_error():
	var error = DraftUI.label(DraftMode.text("error"), 20, false, Color(1, 0.4, 0.4))
	error.align = Label.ALIGN_CENTER
	error.rect_position = Vector2(0, 565)
	error.rect_size = Vector2(1280, 20)
	ui.add_child(error)

#---------------------------------------------------------------------------------------------------
# Picking
#---------------------------------------------------------------------------------------------------
func build_picking_screen():
	progress_bar = ProgressBar.new()
	progress_bar.rect_position = Vector2(20, 60)
	progress_bar.rect_size = Vector2(905, 10)
	progress_bar.percent_visible = false
	progress_bar.add_stylebox_override("bg", DraftUI.style(Color(0, 0, 0, 0.6), Color(0, 0, 0, 0), 0, 3))
	progress_bar.add_stylebox_override("fg", DraftUI.style(DraftUI.GOLD, Color(0, 0, 0, 0), 0, 3))
	progress_bar.max_value = DraftMode.deck_size()
	ui.add_child(progress_bar)

	var card_size = CARD_SIZE * CARD_SCALE
	var amount = int(DraftMode.config().get("cards_per_selection", 3))
	var area_width = 905.0
	var gap = (area_width - card_size.x * amount) / float(amount + 1)
	gap = max(gap, 6)
	for i in range(amount):
		var pos = Vector2(20 + gap + i * (card_size.x + gap), 90)

		var frame = Panel.new()
		frame.rect_position = pos - Vector2(8, 8)
		frame.rect_size = card_size + Vector2(16, 16)
		frame.add_stylebox_override("panel", DraftUI.style(Color(1, 0.85, 0.3, 0.25), Color(1, 0.85, 0.3), 4, 10))
		frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		frame.hide()
		ui.add_child(frame)
		option_frames.append(frame)

		var card = load("res://_scenes/card_visual_only.tscn").instance()
		card.anchor_right = 0
		card.rect_pivot_offset = Vector2.ZERO
		card.rect_min_size = CARD_SIZE
		card.rect_size = CARD_SIZE
		card.rect_position = pos
		card.rect_scale = Vector2(CARD_SCALE, CARD_SCALE)
		card.connect("pressed", self, "_on_option_pressed", [i])
		ui.add_child(card)
		option_nodes.append(card)

		var badge = DraftUI.rarity_badge("C", 2.4)
		badge.rect_position = pos + Vector2(card_size.x - 78, card_size.y - 22)
		ui.add_child(badge)
		option_badges.append(badge)

		var rarity_label = DraftUI.label("", 24, true)
		rarity_label.align = Label.ALIGN_CENTER
		rarity_label.rect_position = Vector2(pos.x, pos.y + card_size.y + 6)
		rarity_label.rect_size = Vector2(card_size.x, 30)
		ui.add_child(rarity_label)
		option_rarity_labels.append(rarity_label)

	hint_label = DraftUI.label(DraftMode.text("select_a_card"), 16, false, Color(0.85, 0.85, 0.85))
	hint_label.align = Label.ALIGN_CENTER
	hint_label.rect_position = Vector2(20, 532)
	hint_label.rect_size = Vector2(905, 20)
	ui.add_child(hint_label)

	pick_button = DraftUI.button(DraftMode.text("pick_card"), Vector2(320, 52), 26)
	pick_button.rect_position = Vector2(20 + 905 / 2 - 160, 522)
	pick_button.connect("pressed", self, "_on_pick_pressed")
	pick_button.hide()
	ui.add_child(pick_button)

	#Drafted deck, on the right
	var deck_panel = DraftUI.panel(Rect2(940, 58, 330, 525))
	ui.add_child(deck_panel)
	deck_header = DraftUI.label("", 22, true, DraftUI.GOLD)
	deck_header.rect_position = Vector2(12, 6)
	deck_header.rect_size = Vector2(306, 28)
	deck_panel.add_child(deck_header)
	deck_subheader = DraftUI.label("", 14, false, Color(0.8, 0.8, 0.8))
	deck_subheader.rect_position = Vector2(12, 38)
	deck_subheader.rect_size = Vector2(306, 20)
	deck_panel.add_child(deck_subheader)
	deck_list = DraftUI.deck_list(Rect2(8, 64, 314, 391))
	deck_list.connect("item_selected", self, "_on_deck_item_selected")
	deck_panel.add_child(deck_list)
	
	#Give up on this draft (asks first)
	var retire_button = DraftUI.button(DraftMode.text("retire"), Vector2(290, 50), 26)
	retire_button.rect_position = Vector2(17, 462)
	retire_button.connect("pressed", self, "_on_retire_pressed")
	deck_panel.add_child(retire_button)

	#Shown while the NPCs draft their decks after the last pick
	busy_label = DraftUI.label(DraftMode.text("preparing"), 34, true, DraftUI.GOLD)
	busy_label.align = Label.ALIGN_CENTER
	busy_label.valign = Label.VALIGN_CENTER
	busy_label.rect_size = Vector2(1280, 720)
	var busy_bg = ColorRect.new()
	busy_bg.color = Color(0, 0, 0, 0.75)
	busy_bg.rect_size = Vector2(1280, 720)
	busy_bg.show_behind_parent = true
	busy_label.add_child(busy_bg)
	busy_label.mouse_filter = Control.MOUSE_FILTER_STOP
	busy_label.hide()
	$overlay.add_child(busy_label)

func refresh_picking_screen():
	var s = DraftMode.session()
	var pick_number = DraftMode.current_pick_number()
	var total = DraftMode.deck_size()
	title_label.text = DraftMode.text("title") + "  -  " + DraftMode.text("pick") + " " + String(pick_number) + "/" + String(total)
	progress_bar.value = s.player_deck.size()

	for i in range(option_nodes.size()):
		var card = option_nodes[i]
		if i < s.options.size():
			var rarity = s.options_rarity[i] if i < s.options_rarity.size() else DraftMode.get_rarity(s.options[i])
			card.update_card_information(s.options[i], AltCards.VARIANT_OF if rarity == Overframes.RARITY else "") #Mega Rares are overframes
			card.show()
			card.modulate = Color(1, 1, 1, 1)
			option_badges[i].texture = load("res://_resources/free_duel/rarity_" + rarity + ".png")
			option_badges[i].show()
			option_rarity_labels[i].text = DraftUI.rarity_name(rarity)
			option_rarity_labels[i].add_color_override("font_color", DraftUI.RARITY_COLORS.get(rarity, Color(1, 1, 1)))
			option_rarity_labels[i].show()
		else:
			card.hide()
			option_badges[i].hide()
			option_rarity_labels[i].hide()
		option_frames[i].hide()
	selected_index = -1
	pick_button.hide()
	hint_label.show()

	#Deck panel
	var monsters = 0
	for card_id in s.player_deck:
		if DraftMode.is_monster(card_id):
			monsters += 1
	deck_header.text = DraftMode.text("drafted") + ": " + String(s.player_deck.size()) + "/" + String(total)
	deck_subheader.text = DraftMode.text("monsters") + " " + String(monsters) + "   " + DraftMode.text("spelltraps") + " " + String(s.player_deck.size() - monsters)
	deck_list_ids = DraftUI.fill_deck_list(deck_list, s.player_deck, s.player_deck_rarity)

func _on_option_pressed(index : int):
	if busy:
		return
	if index == selected_index:
		return
	SoundControl.play_sound("poc_cursor")
	selected_index = index
	for i in range(option_nodes.size()):
		option_frames[i].visible = (i == index)
		option_nodes[i].modulate = Color(1, 1, 1, 1) if i == index else Color(0.6, 0.6, 0.6, 1)
	card_info_box.update_user_interface(option_nodes[index])
	pick_button.show()
	hint_label.hide()

func _on_pick_pressed():
	if busy or selected_index < 0:
		return
	busy = true
	SoundControl.play_sound("poc_decide")

	var is_last_pick = DraftMode.session().player_deck.size() + 1 >= DraftMode.deck_size()
	if is_last_pick:
		#The NPCs draft their decks now, show a message while they do
		busy_label.show()
		yield(get_tree(), "idle_frame")
		yield(get_tree(), "idle_frame")

	var ok = DraftMode.pick_option(selected_index)
	if not ok:
		SoundControl.play_sound("poc_unable")

	if DraftMode.get_state() == "tournament":
		$scene_transitioner.scene_transition("draft_tournament")
		return

	busy_label.hide()
	refresh_picking_screen()
	busy = false

func _on_deck_item_selected(index : int):
	if index < 0 or index >= deck_list_ids.size():
		return
	SoundControl.play_sound("poc_cursor")
	info_proxy.show_list_item(deck_list, index, deck_list_ids[index])
	card_info_box.update_user_interface(info_proxy)

#---------------------------------------------------------------------------------------------------
func _on_back_pressed():
	if busy:
		return
	SoundControl.play_sound("poc_decide")
	#Nothing to save here: every pick is saved the moment it's made
	$scene_transitioner.scene_transition("main_menu")

#---------------------------------------------------------------------------------------------------
func _on_retire_pressed():
	if busy:
		return
	SoundControl.play_sound("poc_decide")
	DraftUI.confirm_popup($overlay, DraftMode.text("retire_confirm"), DraftMode.text("retire"), DraftMode.text("cancel"), self, "_on_retire_confirmed")

func _on_retire_confirmed():
	if busy:
		return
	busy = true
	SoundControl.play_sound("poc_decide")
	DraftMode.retire()
	$scene_transitioner.scene_transition("draft_scene") #back to the Draft start screen
