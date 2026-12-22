extends Node2D

#Draft Tournament screen: shows the opponents, starts each duel, shows the result after each duel,
#the defeat screen and the final reward. All the rules and the saved progress are in draft_mode.gd.

const DraftUI = preload("res://_scripts/draft_ui.gd")

onready var ui : Control = $ui
onready var card_info_box = $user_interface/card_info_box
var info_proxy : Node

var title_label : Label
var slots_holder : Control
var message_panel : Panel
var deck_list : ItemList
var deck_list_ids : Array = []
var reward_list : ItemList
var reward_list_ids : Array = []
var busy : bool = false

func _ready():
	$scene_transitioner.entering_this_scene()

	card_info_box.get_node("card_name").hide()
	card_info_box.get_node("atk_def").hide()
	card_info_box.get_node("extra_icons").hide()
	card_info_box.get_node("card_text").hide()
	card_info_box.get_node("colored_bar").hide()
	info_proxy = DraftUI.InfoProxy.new()
	add_child(info_proxy)

	#Coming back from a duel: this isn't a duel anymore
	if PlayerData.scene_to_return_after_duel == DraftMode.RETURN_SCENE:
		PlayerData.scene_to_return_after_duel = ""
		PlayerData.going_to_duel = ""
		PlayerData.last_duel_result = ""

	#Safety net: if the reward screen was skipped somehow, a finished duel is still pending here.
	#There's no way to know the result, so the duel is simply played again.
	if DraftMode.session().get("in_duel", false):
		DraftMode.session().in_duel = false

	#Gives the reward if the game closed right after the last win (only once, see grant_reward)
	DraftMode.grant_reward()

	build_screen()
	if not DraftMode.has_session() or DraftMode.get_state() == "drafting":
		$scene_transitioner.scene_transition("draft_scene")
		return
	refresh()

#---------------------------------------------------------------------------------------------------
func build_screen():
	var bg = TextureRect.new()
	bg.texture = load("res://_resources/tournament/bg_stadium.png")
	bg.expand = true
	bg.rect_size = Vector2(1280, 720)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(bg)
	var darken = ColorRect.new()
	darken.color = Color(0, 0, 0, 0.35)
	darken.rect_size = Vector2(1280, 720)
	darken.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(darken)

	var top_box = TextureRect.new()
	top_box.texture = load("res://_resources/scene_duel/top_info_box.png")
	top_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(top_box)
	title_label = DraftUI.label(DraftMode.text("tournament_title"), 40, true)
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
	back_button.connect("pressed", self, "_on_main_menu_pressed")
	ui.add_child(back_button)

	slots_holder = Control.new()
	slots_holder.rect_position = Vector2(20, 62)
	slots_holder.rect_size = Vector2(905, 200)
	slots_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(slots_holder)

	message_panel = DraftUI.panel(Rect2(20, 272, 905, 310))
	ui.add_child(message_panel)

	var deck_panel = DraftUI.panel(Rect2(940, 58, 330, 525))
	ui.add_child(deck_panel)
	var deck_header = DraftUI.label(DraftMode.text("your_deck"), 22, true, DraftUI.GOLD)
	deck_header.rect_position = Vector2(12, 6)
	deck_header.rect_size = Vector2(306, 28)
	deck_panel.add_child(deck_header)
	var s = DraftMode.session()
	var monsters = 0
	for card_id in s.get("player_deck", []):
		if DraftMode.is_monster(card_id):
			monsters += 1
	var deck_subheader = DraftUI.label(DraftMode.text("monsters") + " " + String(monsters) + "   " + DraftMode.text("spelltraps") + " " + String(s.get("player_deck", []).size() - monsters), 14, false, Color(0.8, 0.8, 0.8))
	deck_subheader.rect_position = Vector2(12, 38)
	deck_subheader.rect_size = Vector2(306, 20)
	deck_panel.add_child(deck_subheader)
	var still_playing = DraftMode.get_state() == "tournament"
	deck_list = DraftUI.deck_list(Rect2(8, 64, 314, 391 if still_playing else 453))
	deck_list.connect("item_selected", self, "_on_deck_item_selected", [false])
	deck_panel.add_child(deck_list)
	
	#Give up on this draft between duels (asks first)
	if still_playing:
		var retire_button = DraftUI.button(DraftMode.text("retire"), Vector2(290, 50), 26)
		retire_button.rect_position = Vector2(17, 462)
		retire_button.connect("pressed", self, "_on_retire_pressed")
		deck_panel.add_child(retire_button)
	deck_list_ids = DraftUI.fill_deck_list(deck_list, s.get("player_deck", []), s.get("player_deck_rarity", []))

#Opponent faces, names and status
func build_slots():
	for child in slots_holder.get_children():
		child.queue_free()
	var s = DraftMode.session()
	var opponents : Array = s.get("opponents", [])
	var amount = opponents.size()
	if amount == 0:
		return
	var gap = 10.0
	var slot_width = min(170.0, (905.0 - gap * (amount - 1)) / amount)
	var start_x = (905.0 - (slot_width * amount + gap * (amount - 1))) / 2.0
	var index = int(s.get("opponent_index", 0))
	var state = DraftMode.get_state()

	for i in range(amount):
		var opponent : Dictionary = opponents[i]
		var slot = DraftUI.panel(Rect2(start_x + i * (slot_width + gap), 0, slot_width, 200))
		slots_holder.add_child(slot)

		var face = TextureRect.new()
		face.texture = load("res://_resources/character_faces/" + String(opponent.name) + "0.png")
		face.expand = true
		face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		face.rect_position = Vector2(8, 8)
		face.rect_size = Vector2(slot_width - 16, 120)
		face.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(face)

		var name_label = DraftUI.label(DraftMode.npc_display_name(String(opponent.name)), 20, true)
		name_label.align = Label.ALIGN_CENTER
		name_label.clip_text = true
		name_label.rect_position = Vector2(4, 130)
		name_label.rect_size = Vector2(slot_width - 8, 26)
		slot.add_child(name_label)

		var status_text = String(i + 1) + "/" + String(amount)
		var status_color = Color(0.7, 0.7, 0.7)
		var border = Color(0.4, 0.4, 0.4)
		if i < index:
			status_text = DraftMode.text("defeated")
			status_color = Color(0.4, 1, 0.4)
			border = Color(0.3, 0.8, 0.3)
			face.modulate = Color(0.45, 0.45, 0.45, 1)
		elif i == index and state == "tournament":
			status_text = DraftMode.text("next_opponent")
			status_color = DraftUI.GOLD
			border = Color(1, 0.85, 0.3)
		elif i == index and state == "lost":
			status_text = DraftMode.text("defeat")
			status_color = Color(1, 0.4, 0.4)
			border = Color(1, 0.3, 0.3)
		else:
			face.modulate = Color(0.75, 0.75, 0.75, 1)
		slot.add_stylebox_override("panel", DraftUI.style(DraftUI.PANEL_BG, border, 3 if i == index else 2))
		var status = DraftUI.label(status_text, 15, false, status_color)
		status.align = Label.ALIGN_CENTER
		status.rect_position = Vector2(4, 164)
		status.rect_size = Vector2(slot_width - 8, 22)
		slot.add_child(status)

#---------------------------------------------------------------------------------------------------
func refresh():
	build_slots()
	for child in message_panel.get_children():
		child.queue_free()
	reward_list = null

	var s = DraftMode.session()
	var total = s.opponents.size()
	var index = int(s.opponent_index)

	match DraftMode.get_state():
		"tournament":
			if s.get("last_result", "") == "win" and index > 0:
				#Results screen after a victory
				var beaten = DraftMode.npc_display_name(String(s.opponents[index - 1].name))
				add_message_title(DraftMode.text("victory"), Color(0.5, 1, 0.5))
				add_message_text(DraftMode.text("victory_text") % [beaten, index, total])
				add_message_button(DraftMode.text("continue"), "_on_continue_pressed", Vector2(302, 200))
			else:
				var opponent = DraftMode.get_current_opponent()
				add_message_title(DraftMode.text("next_opponent") + ": " + DraftMode.npc_display_name(String(opponent.name)), DraftUI.GOLD)
				add_message_text(String(index) + "/" + String(total) + " " + DraftMode.text("defeated").to_lower())
				add_message_button(DraftMode.text("duel"), "_on_duel_pressed", Vector2(302, 190))
		"lost":
			var winner = DraftMode.get_current_opponent()
			add_message_title(DraftMode.text("defeat"), Color(1, 0.4, 0.4))
			add_message_text(DraftMode.text("defeat_text") % DraftMode.npc_display_name(String(winner.get("name", ""))))
			add_end_buttons()
		"won":
			add_message_title(DraftMode.text("champion"), DraftUI.GOLD)
			var summary : Dictionary = s.get("reward_summary", {})
			var text_label = add_message_text(DraftMode.text("champion_text") % total, 15)
			text_label.rect_position.y = 56
			var overflow = int(summary.get("overflow", 0))
			if overflow > 0:
				var overflow_label = add_message_text(DraftMode.text("overflow_text") % [overflow, int(summary.get("starchips", 0))], 15)
				overflow_label.rect_position.y = 80
				overflow_label.add_color_override("font_color", Color(0.85, 0.85, 0.85))
			#List of the cards that went to the trunk
			var added : Dictionary = summary.get("added", {})
			var added_deck : Array = []
			var added_rarities : Array = []
			for key in added.keys():
				for _i in range(int(added[key])):
					added_deck.append(AltCards.base_id(key))
					#overframes (Mega Rares) are saved as "ID_of"
					added_rarities.append(Overframes.RARITY if AltCards.key_variant(key) == AltCards.VARIANT_OF else DraftMode.get_rarity(AltCards.base_id(key)))
			reward_list = DraftUI.deck_list(Rect2(20, 106, 865, 118))
			reward_list.max_columns = 3
			reward_list.same_column_width = true
			reward_list.connect("item_selected", self, "_on_deck_item_selected", [true])
			message_panel.add_child(reward_list)
			reward_list_ids = DraftUI.fill_deck_list(reward_list, added_deck, added_rarities)
			add_end_buttons()

func add_message_title(text : String, color : Color) -> Label:
	var l = DraftUI.label(text, 38, true, color)
	l.align = Label.ALIGN_CENTER
	l.rect_position = Vector2(0, 10)
	l.rect_size = Vector2(905, 44)
	message_panel.add_child(l)
	return l

func add_message_text(text : String, font_size : int = 20) -> Label:
	var l = DraftUI.label(text, font_size)
	l.align = Label.ALIGN_CENTER
	l.rect_position = Vector2(40, 80)
	message_panel.add_child(l)
	DraftUI.make_wrapping(l, Vector2(825, 30))
	return l

func add_message_button(text : String, method : String, position : Vector2) -> Button:
	var b = DraftUI.button(text, Vector2(300, 56), 28)
	b.rect_position = position
	b.connect("pressed", self, method)
	message_panel.add_child(b)
	return b

func add_end_buttons():
	add_message_button(DraftMode.text("back_to_menu"), "_on_main_menu_pressed", Vector2(130, 232))
	add_message_button(DraftMode.text("new_draft"), "_on_new_draft_pressed", Vector2(475, 232))

#---------------------------------------------------------------------------------------------------
func _on_continue_pressed():
	if busy:
		return
	SoundControl.play_sound("poc_decide")
	DraftMode.acknowledge_result()
	refresh()

func _on_duel_pressed():
	if busy:
		return
	if not DraftMode.begin_duel():
		SoundControl.play_sound("poc_unable")
		add_message_text(DraftMode.text("error")).rect_position.y = 140
		return
	busy = true
	SoundControl.play_sound("poc_decide")
	#Straight to the duel with the drafted deck, the regular deck is left untouched
	$scene_transitioner.scene_transition("duel_scene")

func _on_new_draft_pressed():
	if busy:
		return
	busy = true
	SoundControl.play_sound("poc_decide")
	if DraftMode.start_new_draft():
		$scene_transitioner.scene_transition("draft_scene")
	else:
		busy = false
		SoundControl.play_sound("poc_unable")

func _on_main_menu_pressed():
	if busy:
		return
	busy = true
	SoundControl.play_sound("poc_decide")
	$scene_transitioner.scene_transition("main_menu")

func _on_deck_item_selected(index : int, from_reward : bool):
	var ids = reward_list_ids if from_reward else deck_list_ids
	if index < 0 or index >= ids.size():
		return
	SoundControl.play_sound("poc_cursor")
	info_proxy.show_list_item(reward_list if from_reward else deck_list, index, ids[index])
	card_info_box.update_user_interface(info_proxy)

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
