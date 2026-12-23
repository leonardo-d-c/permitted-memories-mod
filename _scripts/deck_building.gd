extends Node2D

var player_trunk : Dictionary = PlayerData.player_trunk
var current_highlighted_card : Node
var initial_new_count = PlayerData.last_reward_cards.size()

#---------------------------------------------------------------------------------------------------
#The trunk (left panel) is VIRTUALIZED: instead of creating one 0175card node per card in the trunk
#(thousands of nodes with ~70 children each, plus loading every card's artwork), only a small pool
#of nodes is created, enough to cover what fits on screen plus a buffer. When the player scrolls,
#the pool nodes are re-used to show the cards of the rows that are now visible, and the margins of
#the MarginContainer are adjusted so the scroll bar still behaves as if every card were there.
const TRUNK_COLUMNS = 9 #must match GridContainer.columns
const TRUNK_ROW_HEIGHT = 88 #0175card height (84) + GridContainer vseparation (4)
const TRUNK_POOL_ROWS = 8 #rows of nodes in the pool: ~5 visible rows + buffer above/below

onready var trunk_scroll : ScrollContainer = $panel_left/ScrollContainer
onready var trunk_margin : MarginContainer = $panel_left/ScrollContainer/MarginContainer
onready var trunk_grid : GridContainer = $panel_left/ScrollContainer/MarginContainer/GridContainer
onready var trunk_margin_top_base : int = trunk_margin.get("custom_constants/margin_top")
onready var trunk_margin_bottom_base : int = trunk_margin.get("custom_constants/margin_bottom")

#Trunk and deck entries are "keys": the card ID, or "ID_alt" / "ID_of" for alternate / overframe copies (see alt_cards.gd)
var left_panel_cards : Array = [] #the whole sorted trunk currently being displayed (keys)
var left_panel_new_ids : Dictionary = {} #cards that get the "New" tag
var left_panel_copies_in_deck : Dictionary = {} #key -> copies currently in the deck
var left_panel_first_row : int = 0 #first trunk row shown by the node pool
var left_panel_drawn_ids : Dictionary = {} #pool node -> key it currently has drawn
var right_panel_drawn_ids : Array = [] #deck slot index -> key it currently has drawn

func _ready():
		
	#Animate the transition when starting this scene
	$scene_transitioner.entering_this_scene()
	
	#Get everything on the correct language
	load_text_in_correct_language()
	
	#Initialize stuff on 'card_info_box' hidden
	$user_interface/card_info_box/colored_bar.hide()
	$user_interface/card_info_box/card_name.hide()
	$user_interface/card_info_box/atk_def.hide()
	$user_interface/card_info_box/extra_icons.hide()
	$user_interface/card_info_box/card_text.hide()
	
	#If the player is about to start a duel, show only the correct buttons for it
	if PlayerData.going_to_duel != "":
		about_to_duel_correct_buttons()
	
	#Make sure the alternate copies registered in the deck are valid (see alt_cards.gd)
	AltCards.sanitize_deck_alt()
	
	#Game modifiers that are on, and the warning of the ATK clause (see modifiers.gd)
	var _indicator = Modifiers.add_indicator($user_interface, 1270, 11)
	create_atk_clause_warning()
	
	#Do the first sort of cards for the trunk byNEW
	var first_sorted_left = $panel_left/sortables.sort_trunk("new")
	
	#Update the screen with the correct cards
	generate_necessary_left_side_nodes()
	update_right_panel()
	update_left_panel(first_sorted_left)

#---------------------------------------------------------------------------------------------------
func load_text_in_correct_language():
	$user_interface/top_info_box/window_title.text = GameLanguage.deck_building.scene_title[PlayerData.game_language]
	$panel_left/sortables/HBoxContainer/byNAME/label.text = GameLanguage.deck_building.name[PlayerData.game_language]
	$panel_left/sortables/HBoxContainer/byATK/label.text = GameLanguage.deck_building.atk[PlayerData.game_language]
	$panel_left/sortables/HBoxContainer/byDEF/label.text = GameLanguage.deck_building.def[PlayerData.game_language]
	$panel_left/sortables/HBoxContainer/byTYPE/label.text = GameLanguage.deck_building.type[PlayerData.game_language]
	$panel_left/sortables/HBoxContainer/byATTR/label.text = GameLanguage.deck_building.attr[PlayerData.game_language]
	$panel_right/deck_buttons/button_clear/label.text = GameLanguage.deck_building.clear[PlayerData.game_language]
	$panel_right/deck_buttons/button_go_duel/label.text = GameLanguage.system.duel[PlayerData.game_language]
	
	$import_export_canvas/export_window/export_description.text = GameLanguage.deck_building.export_message[PlayerData.game_language]
	$import_export_canvas/import_window/import_description.text = GameLanguage.deck_building.import_message_1[PlayerData.game_language]
	$import_export_canvas/import_window/import_description/import_description2.text = GameLanguage.deck_building.import_message_2[PlayerData.game_language]
	$import_export_canvas/import_window/import_string_input.placeholder_text = GameLanguage.deck_building.import_placeholder[PlayerData.game_language]
	$import_export_canvas/export_window/button_close/label.text = GameLanguage.system.close[PlayerData.game_language]
	$import_export_canvas/import_window/button_close/label.text = GameLanguage.system.close[PlayerData.game_language]

#---------------------------------------------------------------------------------------------------
func update_right_panel():
	#At first, sort the deck by atk so it's indiretely sorted by atk and type by the end
	PlayerData.player_deck = $panel_left/sortables.sort_with_duplicates(PlayerData.player_deck, "atk")
	
	#Organize the player cards by type
	var player_deck_normal_cards = []; var player_deck_effect_cards = []; var player_deck_spell_cards = []; var player_deck_trap_cards = []; var player_deck_ritual_cards = []
	for i in range(PlayerData.player_deck.size()):
		if CardList.card_list[PlayerData.player_deck[i]].effect.size() == 0:
			player_deck_normal_cards.append(PlayerData.player_deck[i])
		else:
			match CardList.card_list[PlayerData.player_deck[i]].attribute:
				"spell":
					if CardList.card_list[PlayerData.player_deck[i]].type == "ritual":
						player_deck_ritual_cards.append(PlayerData.player_deck[i])
					else:
						player_deck_spell_cards.append(PlayerData.player_deck[i])
				"trap":
					player_deck_trap_cards.append(PlayerData.player_deck[i])
				_: #monsters
					player_deck_effect_cards.append(PlayerData.player_deck[i])
	#'Re-sort' player_deck at the end
	PlayerData.player_deck = player_deck_normal_cards + player_deck_effect_cards + player_deck_spell_cards + player_deck_trap_cards + player_deck_ritual_cards
	#player_deck = PlayerData.player_deck
	
	#Update the CardIndicators
	$panel_right/CardsIndicator/count_deck.text = String(PlayerData.player_deck.size())
	$panel_right/CardsIndicator/count_normal.text = String(player_deck_normal_cards.size())
	$panel_right/CardsIndicator/count_effect.text = String(player_deck_effect_cards.size())
	$panel_right/CardsIndicator/count_spell.text = String(player_deck_spell_cards.size())
	$panel_right/CardsIndicator/count_trap.text = String(player_deck_trap_cards.size())
	$panel_right/CardsIndicator/count_ritual.text = String(player_deck_ritual_cards.size())
	
	#Unable the button to leave the Deck Building screen if the Deck doesn't have 40 cards
	if PlayerData.player_deck.size() < 40:
		$user_interface/back_button.modulate = Color(0.5, 0.5, 0.5, 0.9)
		$panel_right/deck_buttons/button_go_duel.modulate = Color(0.5, 0.5, 0.5, 0.9)
	else:
		$user_interface/back_button.modulate = Color(1, 1, 1, 1)
		$panel_right/deck_buttons/button_go_duel.modulate = Color(1, 1, 1, 1)
	
	#ATK clause: can't duel with monsters over the limit
	var cards_over_limit = Modifiers.deck_cards_over_atk_limit()
	atk_clause_warning.visible = cards_over_limit > 0
	if cards_over_limit > 0:
		atk_clause_warning.text = Modifiers.text("deck_over_atk") % [cards_over_limit, int(Modifiers.get_value("atk_limit", 0))]
		$panel_right/deck_buttons/button_go_duel.modulate = Color(0.5, 0.5, 0.5, 0.9)
	
	#Hide the nodes that don't correspond to a card in deck
	for i in range(40 - (40 - PlayerData.player_deck.size()), 40):
		var visual_deck_card = $panel_right/deck_cards/MarginContainer/GridContainer.get_child(i)
		visual_deck_card.hide()
	
	#Update the visual cards (only redraw slots whose card changed)
	if right_panel_drawn_ids.size() < 40:
		right_panel_drawn_ids.resize(40)
	var variants_left : Dictionary = AltCards.new_variants_left() #the first copies of a card are shown as the overframes, then alternates
	for i in range(PlayerData.player_deck.size()):
		var visual_deck_card = $panel_right/deck_cards/MarginContainer/GridContainer.get_child(i)
		var card_id = PlayerData.player_deck[i]
		var variant = AltCards.deck_copy_variants(variants_left, card_id)
		var key = AltCards.make_key(card_id, variant)
		if right_panel_drawn_ids[i] != key:
			visual_deck_card.update_card_information(card_id, variant)
			right_panel_drawn_ids[i] = key
		visual_deck_card.modulate = OVER_ATK_LIMIT_TINT if Modifiers.is_over_atk_limit(card_id) else Color(1, 1, 1, 1)
		visual_deck_card.show()

const OVER_ATK_LIMIT_TINT = Color(1, 0.35, 0.35, 1)
var atk_clause_warning : Label
func create_atk_clause_warning():
	atk_clause_warning = Modifiers.DraftUI.label("", 15, false, Color(1, 0.45, 0.4))
	atk_clause_warning.align = Label.ALIGN_CENTER
	atk_clause_warning.rect_position = Vector2(645, 564)
	atk_clause_warning.rect_size = Vector2(630, 22)
	atk_clause_warning.hide()
	$panel_right.add_child(atk_clause_warning)

func generate_necessary_left_side_nodes():
	#Create the pool of trunk nodes (only once). See the comment about virtualization at the top.
	var trunk_card_node_file = preload("res://_scenes/0175card.tscn")
	var pool_size = TRUNK_COLUMNS * TRUNK_POOL_ROWS
	
	for _i in range(trunk_grid.get_child_count(), pool_size):
		var instance_of_card_node = trunk_card_node_file.instance()
		trunk_grid.add_child(instance_of_card_node)
		instance_of_card_node.hide()
	
	var scrollbar = trunk_scroll.get_v_scrollbar()
	if not scrollbar.is_connected("value_changed", self, "_on_trunk_scrolled"):
		scrollbar.connect("value_changed", self, "_on_trunk_scrolled")

#---------------------------------------------------------------------------------------------------
func update_left_panel(player_trunk_as_array):
	#If sorting by Name, show the Newest cards first
	left_panel_new_ids = {}
	if PlayerData.last_reward_cards.size() != 0 and $panel_left/sortables.last_sorted_type == "name":
		for card in PlayerData.last_reward_cards:
			if player_trunk_as_array.has(card):
				player_trunk_as_array.erase(card)
				player_trunk_as_array.push_front(card)
		
		#These cards get the "New" tag (no duplicates)
		for card_id in PlayerData.last_reward_cards:
			left_panel_new_ids[card_id] = true
	
	if current_highlighted_card != null:
		var node_onScreen_position_X = current_highlighted_card.get_global_transform_with_canvas()[2][0]
		if node_onScreen_position_X <= 1280/2:
			current_highlighted_card = null
	
	#Count the deck copies once, instead of searching the deck for every trunk card
	left_panel_copies_in_deck = {}
	for card_id in PlayerData.player_deck:
		left_panel_copies_in_deck[card_id] = left_panel_copies_in_deck.get(card_id, 0) + 1
	for variant in AltCards.VARIANTS:
		for card_id in AltCards.variant_deck(variant).keys():
			var variant_copies = AltCards.in_deck(card_id, variant)
			left_panel_copies_in_deck[AltCards.make_key(card_id, variant)] = variant_copies
			left_panel_copies_in_deck[card_id] = left_panel_copies_in_deck.get(card_id, 0) - variant_copies
	
	left_panel_cards = player_trunk_as_array
	refresh_trunk_window(true)

func _on_trunk_scrolled(_value):
	refresh_trunk_window(false)

#Show, on the node pool, the trunk rows that are currently inside the ScrollContainer view
func refresh_trunk_window(force_refresh : bool):
	var pool = trunk_grid.get_children()
	var pool_rows = pool.size() / TRUNK_COLUMNS
	var total_rows = int(ceil(float(left_panel_cards.size()) / TRUNK_COLUMNS))
	
	var first_row = int(floor(max(0, trunk_scroll.scroll_vertical - trunk_margin_top_base) / TRUNK_ROW_HEIGHT))
	#keep one buffer row above the first visible row
	first_row = int(clamp(first_row - 1, 0, max(0, total_rows - pool_rows)))
	if not force_refresh and first_row == left_panel_first_row:
		return
	left_panel_first_row = first_row
	
	#Rows above and below the pool become empty space, so the scroll size stays the same
	var rows_below = max(0, total_rows - first_row - pool_rows)
	trunk_margin.add_constant_override("margin_top", trunk_margin_top_base + first_row * TRUNK_ROW_HEIGHT)
	trunk_margin.add_constant_override("margin_bottom", trunk_margin_bottom_base + rows_below * TRUNK_ROW_HEIGHT)
	
	#Cards that must be on screen now, in order
	var first_index = first_row * TRUNK_COLUMNS
	var window_ids : Array = []
	for i in range(first_index, min(first_index + pool.size(), left_panel_cards.size())):
		window_ids.append(left_panel_cards[i])
	
	#Re-use nodes that already have one of those cards drawn, so only new cards get redrawn
	var wanted : Dictionary = {}
	for card_id in window_ids:
		wanted[card_id] = true
	var node_for_id : Dictionary = {}
	var free_nodes : Array = []
	for node in pool:
		var drawn_id = left_panel_drawn_ids.get(node)
		if drawn_id != null and wanted.has(drawn_id) and not node_for_id.has(drawn_id):
			node_for_id[drawn_id] = node
		else:
			free_nodes.append(node)
	
	for i in range(window_ids.size()):
		var card_id = window_ids[i]
		var node = node_for_id.get(card_id)
		if node == null:
			node = free_nodes.pop_back()
			_draw_trunk_node(node, card_id)
		trunk_grid.move_child(node, i)
		_update_trunk_node_counters(node, card_id)
		if not node.is_visible():
			node.show()
	
	#Unused nodes (end of the trunk)
	for node in free_nodes:
		if node.is_visible():
			node.hide()

func _draw_trunk_node(node, card_id):
	#If the node being re-used was the highlighted card, un-highlight it first
	var card_info_box = $user_interface/card_info_box
	if card_info_box.current_highlighted_card == node:
		node.get_node("z_indexer").z_index = 0
		node.get_node("z_indexer/card_design").rect_scale = node.init_scale
		node.get_node("z_indexer/trunk_counter").rect_position = Vector2(-1, 54)
		card_info_box.current_highlighted_card = null
	
	node.update_card_information(AltCards.base_id(card_id), AltCards.key_variant(card_id))
	left_panel_drawn_ids[node] = card_id

func _update_trunk_node_counters(node, card_id):
	#"New" tag
	var new_indicator = node.get_node("z_indexer/new_indicator")
	if left_panel_new_ids.has(card_id):
		if not new_indicator.is_visible():
			new_indicator.position = Vector2(29, -10)
			new_indicator.show()
	elif new_indicator.is_visible():
		new_indicator.hide()
	
	#Indicate the number of copies and visibility to add/remove to deck
	var copies_owned : int
	copies_owned = AltCards.owned(AltCards.base_id(card_id), AltCards.key_variant(card_id))
	var copies_counter = copies_owned - left_panel_copies_in_deck.get(card_id, 0)
	var trunk_counter_label = node.get_child(0).get_child(1)
	trunk_counter_label.text = String(copies_counter)
	trunk_counter_label.show()
	
	#Change the opacity of cards with 0 copies
	if Modifiers.is_over_atk_limit(AltCards.base_id(card_id)):
		node.modulate = OVER_ATK_LIMIT_TINT * Color(0.6, 0.6, 0.6, 1)
	elif copies_counter == 0:
		node.modulate = Color(0.42,0.42,0.42,1)
	else:
		node.modulate = Color(1,1,1,1)

#---------------------------------------------------------------------------------------------------
# DECK BUTTONS
#---------------------------------------------------------------------------------------------------
func about_to_duel_correct_buttons():
	#Un-nable the go_back button
	$user_interface/back_button.hide()
	
	#Show the go_duel button
	$panel_right/deck_buttons/button_go_duel.show()
	
	#Hide the other deck buttons
	$panel_right/deck_buttons/button_auto.hide()
	#$panel_right/deck_buttons/button_clear.hide()
	$panel_right/deck_buttons/button_import.hide()
	$panel_right/deck_buttons/button_export.hide()

#Only visible if the player is about to enter a duel
func _on_go_duel_button_up():
	#Check if the player deck has 40 cards
	if PlayerData.player_deck.size() == 40 and Modifiers.deck_cards_over_atk_limit() == 0:
		
		button_click_animation("panel_right/deck_buttons/button_go_duel")
		$scene_transitioner.scene_transition("duel_scene")
	else:
		SoundControl.play_sound("poc_unable")

func _on_clear_deck_button_up():
	button_click_animation("panel_right/deck_buttons/button_clear")
	PlayerData.player_deck.clear()
	PlayerData.player_deck_alt = {}
	PlayerData.player_deck_of = {}
	update_right_panel()
	var resorted_trunk = $panel_left/sortables.sort_trunk("new")
	update_left_panel(resorted_trunk)

func _on_export_deck_button_up():
	button_click_animation("panel_right/deck_buttons/button_export")
	get_node("panel_right/deck_cards/MarginContainer/GridContainer/0175card").reset_highlighted_card()
	export_player_deck()
func export_player_deck():
	#Generate the deck string
	var deck_string : String = ""
	var player_deck : Array = PlayerData.player_deck
	
	var temp_deck_as_dictionary = {}
	for card in player_deck:
		if card in temp_deck_as_dictionary:
			temp_deck_as_dictionary[card] += 1 #register another copy of the card to the already existing id key
		else: 
			temp_deck_as_dictionary[card] = 1 #card is not in trunk, so add it's key:value pair as id:count
	
	for card in temp_deck_as_dictionary.keys():
		deck_string += card + String(temp_deck_as_dictionary[card])
	$import_export_canvas/export_window/exported_string.text = deck_string
	
	#Show everything
	$import_export_canvas.show()
	$import_export_canvas/export_window.show()
	$import_export_canvas/import_window.hide()
func _on_export_close_button_up():
	button_click_animation("import_export_canvas/export_window/button_close")
	$import_export_canvas.hide()

#For importing the logic is a bit different
func _on_import_deck_button_up():
	button_click_animation("panel_right/deck_buttons/button_import")
	get_node("panel_right/deck_cards/MarginContainer/GridContainer/0175card").reset_highlighted_card()
	
	#Show everything
	$import_export_canvas.show()
	$import_export_canvas/export_window.hide()
	$import_export_canvas/import_window.show()
func _on_import_string_input_text_changed(entered_string):
	$import_export_canvas/import_window/import_string_visual.text = entered_string
func _on_import_close_button_up():
	button_click_animation("import_export_canvas/import_window/button_close")
	
	#do the checks on the entered string to generate a deck from it
	var entered_string = $import_export_canvas/import_window/import_string_visual.text
	
	#If there is no string inputed, just close the window without doing anything
	if entered_string.length() < 1:
		$import_export_canvas.hide()
		return
	
	#If there is any character that isn't a number, fail to close the window
	if not entered_string.is_valid_integer():
		print("has something else than numbers")
		return
	
	#Splice the entered string into 6 digit packets, since card ID is 5 digits and the 6th is the amount of copies
	var entered_string_splices : Array = []
	var multiples_of_six = entered_string.length()/6
	for _i in range(multiples_of_six):
		var six_digits = entered_string.left(6)
		entered_string_splices.append(six_digits)
		entered_string = entered_string.trim_prefix(six_digits)
	
	#Transform the Array with spliced strings into a deck for the player
	var deck_to_be_generated : Array = []
	for card_code in entered_string_splices:
		var card_id = card_code.left(5)
		var copies = card_code.trim_prefix(card_id)
		#print("FULL: ", card_code, " ID: ", card_id, " COPIES: ", copies)
		
		#If the player has that card in their trunk, add to the new deck
		if PlayerData.player_trunk.has(card_id) and not Modifiers.is_over_atk_limit(card_id):
			var player_number_of_copies = PlayerData.player_trunk[card_id]
			for _i in range(player_number_of_copies):
				if deck_to_be_generated.count(card_id) < int(copies):
					deck_to_be_generated.append(card_id)
	
	#print("Player Deck: ", PlayerData.player_deck)
	#print("Imported Deck: ", deck_to_be_generated)
	
	#Update the actual player Deck and screen visuals
	PlayerData.player_deck = deck_to_be_generated
	PlayerData.player_deck_alt = {} #deck codes don't carry alternates or overframes
	PlayerData.player_deck_of = {}
	update_right_panel()
	var resorted_trunk = $panel_left/sortables.sort_trunk("new")
	update_left_panel(resorted_trunk)
	
	#Finally hide the window
	$import_export_canvas/import_window/import_string_input.clear()
	$import_export_canvas.hide()

#---------------------------------------------------------------------------------------------------
func _on_back_button_button_up():
	#If button isn't enabled, don't change scene
	if $user_interface/back_button.modulate != Color(1, 1, 1, 1):
		SoundControl.play_sound("poc_unable")
		return
	
	#Animate the button being clicked
	button_click_animation("user_interface/back_button")
	
	#Return to Main Menu screen
	if PlayerData.going_to_duel == "":
		$scene_transitioner.scene_transition("main_menu")
	else:
		$scene_transitioner.scene_transition("free_duel")

#---------------------------------------------------------------------------------------------------
func button_click_animation(button_node_path : String):
	SoundControl.play_sound("poc_decide")
	
	#Animate the button being clicked
	var small_scale = Vector2(0.8 , 0.8)
	var normal_scale = Vector2(1 , 1)
	
	$user_interface/UI_tween.interpolate_property(get_node(button_node_path), "rect_scale", get_node(button_node_path).rect_scale, small_scale, 0.1, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
	$user_interface/UI_tween.start()
	yield($user_interface/UI_tween, "tween_completed")
	$user_interface/UI_tween.interpolate_property(get_node(button_node_path), "rect_scale", get_node(button_node_path).rect_scale, normal_scale, 0.1, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
	$user_interface/UI_tween.start()

