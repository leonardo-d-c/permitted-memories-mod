extends Control

var last_sorted_type = "name" #starts as new, can be changed by clicking on the buttons

#The sort orders themselves live in the CardSorter autoload (card_sorter.gd). They are built
#once per game session from CardList, so new cards are sorted correctly and nothing heavy is
#redone when a button or card is clicked.

#Cache of the trunk sorted by 'last_sorted_type', reused while the trunk doesn't change
var _cached_sorted_trunk : Array = []
var _cached_sort_type : String = ""
var _cached_trunk_size : int = -1

#---------------------------------------------------------------------------------------------------
onready var deck_building_node = get_node("../../")
func _on_byNAME_button_up():
	animate_button_click($HBoxContainer/byNAME)
	last_sorted_type = "name"
	var new_sorted_array = get_sorted_trunk()
	deck_building_node.update_left_panel(new_sorted_array)
	
func _on_byATK_button_up():
	animate_button_click($HBoxContainer/byATK)
	last_sorted_type = "atk"
	var new_sorted_array = get_sorted_trunk()
	deck_building_node.update_left_panel(new_sorted_array)
	
func _on_byDEF_button_up():
	animate_button_click($HBoxContainer/byDEF)
	last_sorted_type = "def"
	var new_sorted_array = get_sorted_trunk()
	deck_building_node.update_left_panel(new_sorted_array)
	
func _on_byTYPE_button_up():
	animate_button_click($HBoxContainer/byTYPE)
	last_sorted_type = "type"
	var new_sorted_array = get_sorted_trunk()
	deck_building_node.update_left_panel(new_sorted_array)
	
func _on_byATTR_button_up():
	animate_button_click($HBoxContainer/byATTR)
	last_sorted_type = "attr"
	var new_sorted_array = get_sorted_trunk()
	deck_building_node.update_left_panel(new_sorted_array)

#---------------------------------------------------------------------------------------------------
func sort_cards(list_of_cards_to_sort, type_of_sort):
	#'list_of_cards_to_sort' can be an Array of card IDs or a Dictionary keyed by card ID
	var new_sorted_array = CardSorter.sort_ids(list_of_cards_to_sort, type_of_sort)
	
	if type_of_sort == "new":
		#Sorted by name, then move the newest cards to the front
		for i in range(PlayerData.last_reward_cards.size()):
			new_sorted_array.erase(PlayerData.last_reward_cards[i])
			new_sorted_array.push_front(PlayerData.last_reward_cards[i])
	
	return new_sorted_array #returns the correctly sorted array

#Sorts the player's whole trunk, normal, overframe and alternate copies (see alt_cards.gd). Returns keys:
#a card ID for normal copies, followed by "ID_of" / "ID_alt" when the player owns those versions.
func sort_trunk(type_of_sort):
	var all_ids : Dictionary = PlayerData.player_trunk.duplicate()
	for variant in AltCards.VARIANTS:
		for card_id in AltCards.variant_trunk(variant).keys():
			all_ids[card_id] = true
	
	var sorted_keys : Array = []
	for card_id in CardSorter.sort_ids(all_ids, type_of_sort):
		if PlayerData.player_trunk.has(card_id):
			sorted_keys.append(card_id)
		for variant in AltCards.VARIANTS:
			if AltCards.owned(card_id, variant) > 0:
				sorted_keys.append(AltCards.make_key(card_id, variant))
	
	if type_of_sort == "new":
		#Sorted by name, then move the newest cards to the front
		for key in PlayerData.last_reward_cards:
			if sorted_keys.has(key):
				sorted_keys.erase(key)
				sorted_keys.push_front(key)
	
	return sorted_keys

#Returns the player's trunk sorted by the currently selected sort. The result is cached and only
#recomputed when the sort type or the trunk changes, so adding/removing cards to the deck is cheap.
#Returns a copy, since update_left_panel() may reorder it.
func get_sorted_trunk(type_of_sort = null):
	if type_of_sort == null:
		type_of_sort = last_sorted_type
	var trunk_size = PlayerData.player_trunk.size() + PlayerData.player_alt_trunk.size() + PlayerData.player_of_trunk.size()
	if type_of_sort != _cached_sort_type or trunk_size != _cached_trunk_size:
		_cached_sorted_trunk = sort_trunk(type_of_sort)
		_cached_sort_type = type_of_sort
		_cached_trunk_size = trunk_size
	return _cached_sorted_trunk.duplicate()

#Call after changing which cards are in PlayerData.player_trunk
func invalidate_sorted_trunk():
	_cached_sort_type = ""
	_cached_trunk_size = -1

#---------------------------------------------------------------------------------------------------
func sort_with_duplicates(list_of_cards_to_sort, type_of_sort):
	#Sorts keeping every copy of each card, with copies next to each other
	return CardSorter.sort_ids_with_duplicates(list_of_cards_to_sort, type_of_sort)

#---------------------------------------------------------------------------------------------------
func animate_button_click(button):
	SoundControl.play_sound("poc_decide")
	
	$sortables_tween.interpolate_property(button, "rect_scale", button.rect_scale, Vector2(1.1, 1.1), 0.1, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
	$sortables_tween.start()
	
	yield(get_tree().create_timer(0.1), "timeout")
	
	$sortables_tween.interpolate_property(button, "rect_scale", button.rect_scale, Vector2(1, 1), 0.1, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
	$sortables_tween.start()
	
	#Set the scroll back to the TOP
	var _set_scroll_0 = get_node("../ScrollContainer").set_v_scroll(0)
