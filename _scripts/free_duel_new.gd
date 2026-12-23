extends Node2D

var cards_per_line = 13 #Shows 13 cards per line, use this to count how many have to be hidden
var active_duelist_name = ""

#Load the "wins" and "losses" text only once, to reduce lag
var language_wins = GameLanguage.free_duel.wins[PlayerData.game_language]
var language_losses = GameLanguage.free_duel.losses[PlayerData.game_language]

func _ready():
	#Animate the transition when starting this scene
	$scene_transitioner.entering_this_scene()
	
	#Get everything on the correct language
	$user_interface/top_info_box/window_title.text = GameLanguage.free_duel.scene_title[PlayerData.game_language]
	$duelist_focus/go_duel/label.text = GameLanguage.system.duel[PlayerData.game_language]
	
	#Initialize stuff on 'card_info_box' hidden
	$user_interface/card_info_box/colored_bar.hide()
	$user_interface/card_info_box/card_name.hide()
	$user_interface/card_info_box/atk_def.hide()
	$user_interface/card_info_box/extra_icons.hide()
	$user_interface/card_info_box/card_text.hide()
	
	#Show the buttons for each unlocked duelist
	
	#Game modifiers: what is active and what is left to beat (see modifiers.gd)
	show_modifiers_progress()

#---------------------------------------------------------------------------------------------------
# GAME MODIFIERS (see modifiers.gd). Nothing of this is shown when they are all off.
#---------------------------------------------------------------------------------------------------
const DraftUI = preload("res://_scripts/draft_ui.gd")
const BLOCKED_COLOR = Color(0.392157, 0.392157, 0.392157, 1)
var modifiers_panel : Panel #S rank and battles left of the duelist on focus

func show_modifiers_progress():
	if not Modifiers.any_active():
		return
	var _indicator = Modifiers.add_indicator($user_interface, 1270, 11)
	
	var counter = DraftUI.label(Modifiers.text("s_ranks") + ": " + String(Modifiers.s_rank_count()) + "/" + String(Modifiers.npc_names().size()), 18, false, DraftUI.GOLD)
	counter.rect_position = Vector2(70, 14)
	$user_interface.add_child(counter)
	
	for duelist_button in $duelist_faces/duelist_buttons/GridContainer.get_children():
		if duelist_button.get("duelist_name") != null:
			add_progress_to_face(duelist_button.get_node("visuals"), duelist_button.duelist_name, 113, 5)

#A golden "S" for the duelists already beaten with an S rank, and how many battles are left
func add_progress_to_face(face_parent : Node, duelist_name : String, face_size : int, face_offset : int):
	if Modifiers.has_s_rank(duelist_name):
		var badge = DraftUI.label("S", 24, true, Color(0.15, 0.08, 0))
		badge.add_color_override("font_color_shadow", Color(0, 0, 0, 0))
		badge.align = Label.ALIGN_CENTER
		badge.valign = Label.VALIGN_CENTER
		badge.add_stylebox_override("normal", DraftUI.style(DraftUI.GOLD, Color(0, 0, 0), 2, 5))
		badge.rect_position = Vector2(face_offset + face_size - 34, face_offset)
		face_parent.add_child(badge)
		badge.rect_size = Vector2(34, 34)
	
	var battles_left = Modifiers.battles_left(duelist_name)
	if battles_left >= 0:
		var left = DraftUI.label(Modifiers.text("left_short") % battles_left, 13, false, Color(1, 0.4, 0.35) if battles_left == 0 else Color(1, 1, 1))
		left.align = Label.ALIGN_CENTER
		left.valign = Label.VALIGN_CENTER
		var strip = StyleBoxFlat.new()
		strip.bg_color = Color(0, 0, 0, 0.75)
		left.add_stylebox_override("normal", strip)
		left.rect_position = Vector2(face_offset, face_offset + face_size - 20)
		left.rect_size = Vector2(face_size, 20)
		face_parent.add_child(left)
		if battles_left == 0:
			face_parent.get_node("face").modulate = BLOCKED_COLOR

func update_modifiers_panel(duelist_name : String):
	if not Modifiers.any_active():
		return
	if modifiers_panel != null:
		modifiers_panel.free()
	var has_limit = Modifiers.win_limit() > 0
	var panel_height = 106 if has_limit else 80
	modifiers_panel = DraftUI.panel(Rect2(8, 482 - panel_height, 400, panel_height)) #right above the name
	$duelist_focus.add_child(modifiers_panel)
	
	var done = Modifiers.has_s_rank(duelist_name)
	#The challenge fails when the wins run out without an S rank
	var is_last_chance = not done and Modifiers.battles_left(duelist_name) == 1
	var s_rank = DraftUI.label(Modifiers.text("s_rank_done" if done else ("s_rank_last_chance" if is_last_chance else "s_rank_missing")), 18, false, DraftUI.GOLD if done else Color(1, 0.55, 0.45))
	s_rank.rect_position = Vector2(12, 8)
	modifiers_panel.add_child(s_rank)
	
	if has_limit:
		var battles_left = Modifiers.battles_left(duelist_name)
		var left = DraftUI.label(Modifiers.text("battles_left") % [battles_left, Modifiers.win_limit()], 18, false, Color(1, 0.4, 0.35) if battles_left == 0 else Color(1, 1, 1))
		left.rect_position = Vector2(12, 34)
		modifiers_panel.add_child(left)
	
	var show_list = DraftUI.button(Modifiers.text("show_s_left") % Modifiers.npcs_without_s_rank().size(), Vector2(376, 34), 16)
	show_list.rect_position = Vector2(12, modifiers_panel.rect_size.y - 41)
	show_list.connect("pressed", self, "show_s_ranks_left")
	modifiers_panel.add_child(show_list)
	
	$duelist_focus/go_duel.modulate = Color(1, 1, 1, 1) if Modifiers.can_duel(duelist_name) else BLOCKED_COLOR

#Every duelist that still has to be beaten with an S rank
func show_s_ranks_left():
	SoundControl.play_sound("poc_decide")
	var layer = CanvasLayer.new() #over the cards of the drop list
	layer.name = "s_ranks_left"
	layer.layer = 5
	add_child(layer)
	var blocker = Button.new()
	blocker.focus_mode = Control.FOCUS_NONE
	for state in ["normal", "hover", "pressed"]:
		blocker.add_stylebox_override(state, DraftUI.style(Color(0, 0, 0, 0.75), Color(0, 0, 0, 0), 0, 0))
	blocker.rect_size = Vector2(1280, 720)
	blocker.connect("pressed", layer, "queue_free")
	layer.add_child(blocker)
	
	var box = DraftUI.panel(Rect2(125, 60, 1030, 600))
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	blocker.add_child(box)
	var title = DraftUI.label(Modifiers.text("s_left_title") + " (" + String(Modifiers.npcs_without_s_rank().size()) + ")", 24)
	title.align = Label.ALIGN_CENTER
	title.rect_position = Vector2(0, 14)
	title.rect_size = Vector2(1030, 34)
	box.add_child(title)
	var hint = DraftUI.label(Modifiers.text("close_hint"), 14, false, Color(0.75, 0.75, 0.75))
	hint.align = Label.ALIGN_CENTER
	hint.rect_position = Vector2(0, 572)
	hint.rect_size = Vector2(1030, 20)
	box.add_child(hint)
	
	var columns = 10
	var index = 0
	for npc_name in Modifiers.npcs_without_s_rank():
		var holder = Control.new()
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.rect_position = Vector2(20 + (index % columns) * 100, 56 + (index / columns) * 102)
		var face = TextureRect.new()
		face.name = "face"
		face.texture = load("res://_resources/character_faces/" + npc_name + "0.png")
		face.expand = true
		face.rect_size = Vector2(90, 90)
		face.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.add_child(face)
		box.add_child(holder)
		add_progress_to_face(holder, npc_name, 90, 0)
		index += 1

#---------------------------------------------------------------------------------------------------
func duelist_face_clicked(duelist_name):
	#Update with the correct duelist information
	$duelist_focus/duelist_body.texture = load("res://_resources/character_bodys/" + duelist_name + ".png")
	$duelist_focus/duelist_name_label.text = duelist_name
	
	#Special Adjusts for each duelist art
	match duelist_name:
		"kaiba":
			$duelist_focus/duelist_body.position = Vector2(215, 380)
			$duelist_focus/duelist_body.scale = Vector2(1, 1)
		"pegasus":
			$duelist_focus/duelist_body.position = Vector2(195, 365)
			$duelist_focus/duelist_body.scale = Vector2(0.9, 0.9)
		"nitemare":
			$duelist_focus/duelist_body.position = Vector2(280, 385)
			$duelist_focus/duelist_body.scale = Vector2(1.0, 1.0)
		"crowler":
			$duelist_focus/duelist_body.position = Vector2(250, 380)
			$duelist_focus/duelist_body.scale = Vector2(1, 1)
		"chazz":
			$duelist_focus/duelist_body.position = Vector2(185, 220)
			$duelist_focus/duelist_body.scale = Vector2(0.85, 0.85)
		"blair":
			$duelist_focus/duelist_body.position = Vector2(270, 300)
			$duelist_focus/duelist_body.scale = Vector2(0.9, 0.9)
		"hassleberry":
			$duelist_focus/duelist_body.position = Vector2(270, 340)
			$duelist_focus/duelist_body.scale = Vector2(0.9, 0.9)
		"bastion":
			$duelist_focus/duelist_body.position = Vector2(250, 320)
			$duelist_focus/duelist_body.scale = Vector2(0.85, 0.85)
		"syrus":
			$duelist_focus/duelist_body.position = Vector2(250, 350)
			$duelist_focus/duelist_body.scale = Vector2(0.85, 0.85)
		"alexis":
			$duelist_focus/duelist_body.position = Vector2(310, 310)
			$duelist_focus/duelist_body.scale = Vector2(0.85, 0.85)
		"jesse":
			$duelist_focus/duelist_body.position = Vector2(260, 330)
			$duelist_focus/duelist_body.scale = Vector2(0.85, 0.85)
		"zane":
			$duelist_focus/duelist_body.position = Vector2(260, 320)
			$duelist_focus/duelist_body.scale = Vector2(0.9, 0.9)
		"atticus":
			$duelist_focus/duelist_body.position = Vector2(270, 330)
			$duelist_focus/duelist_body.scale = Vector2(0.85, 0.85)
		"aster":
			$duelist_focus/duelist_body.position = Vector2(290, 360)
			$duelist_focus/duelist_body.scale = Vector2(0.85, 0.85)
		"jaden":
			$duelist_focus/duelist_body.position = Vector2(280, 340)
			$duelist_focus/duelist_body.scale = Vector2(0.9, 0.9)
		"nightshroud":
			$duelist_focus/duelist_body.position = Vector2(210, 330)
			$duelist_focus/duelist_body.scale = Vector2(0.85, 0.85)
		"proxy":
			$duelist_focus/duelist_body.position = Vector2(210, 330)
			$duelist_focus/duelist_body.scale = Vector2(0.13, 0.13)
		"dexterities":
			$duelist_focus/duelist_body.position = Vector2(250, 530)
			$duelist_focus/duelist_body.scale = Vector2(0.25, 0.25)
		"atem":
			$duelist_focus/duelist_body.position = Vector2(200, 430)
			$duelist_focus/duelist_body.scale = Vector2(1, 1)
		"yubel":
			$duelist_focus/duelist_body.position = Vector2(230, 300)
			$duelist_focus/duelist_body.scale = Vector2(0.70, 0.70)
		"ai":
			$duelist_focus/duelist_body.position = Vector2(190, 400)
			$duelist_focus/duelist_body.scale = Vector2(0.70, 0.70)
		"thief bakura":
			$duelist_focus/duelist_body.position = Vector2(200, 320)
			$duelist_focus/duelist_body.scale = Vector2(0.90, 0.90)
		"mizar":
			$duelist_focus/duelist_body.position = Vector2(190, 400)
			$duelist_focus/duelist_body.scale = Vector2(0.70, 0.70)
		"ishizu":
			$duelist_focus/duelist_body.position = Vector2(220, 350)
			$duelist_focus/duelist_body.scale = Vector2(0.70, 0.70)
		"yami marik":
			$duelist_focus/duelist_body.position = Vector2(240, 350)
			$duelist_focus/duelist_body.scale = Vector2(0.70, 0.70)
		"astral":
			$duelist_focus/duelist_body.position = Vector2(220, 370)
			$duelist_focus/duelist_body.scale = Vector2(0.70, 0.70)
		"don1000":
			$duelist_focus/duelist_body.position = Vector2(210, 430)
			$duelist_focus/duelist_body.scale = Vector2(0.80, 0.80)
		"yuma":
			$duelist_focus/duelist_body.position = Vector2(210, 430)
			$duelist_focus/duelist_body.scale = Vector2(0.75, 0.75)
		"revolver":
			$duelist_focus/duelist_body.position = Vector2(230, 430)
			$duelist_focus/duelist_body.scale = Vector2(0.9, 0.9)
		"playmaker":
			$duelist_focus/duelist_body.position = Vector2(200, 380)
			$duelist_focus/duelist_body.scale = Vector2(0.7, 0.7)
		"yuri":
			$duelist_focus/duelist_body.position = Vector2(210, 330)
			$duelist_focus/duelist_body.scale = Vector2(0.80, 0.80)
		"yuya":
			$duelist_focus/duelist_body.position = Vector2(210, 430)
			$duelist_focus/duelist_body.scale = Vector2(0.70, 0.70)
		"jack":
			$duelist_focus/duelist_body.position = Vector2(200, 350)
			$duelist_focus/duelist_body.scale = Vector2(0.7, 0.7)
		"kite tenjo":
			$duelist_focus/duelist_body.position = Vector2(210, 370)
			$duelist_focus/duelist_body.scale = Vector2(1.05, 1.05)
		_: #DEFAULT
			$duelist_focus/duelist_body.position = Vector2(236, 385)
			$duelist_focus/duelist_body.scale = Vector2(1.0, 1.0)
	
	#Check for duelist names in other languages
	if GameLanguage.free_duel.duelist_names.keys().has(duelist_name):
		$duelist_focus/duelist_name_label.text = GameLanguage.free_duel.duelist_names[duelist_name][PlayerData.game_language]
	
	if PlayerData.recorded_duels.keys().has(duelist_name):
		$duelist_focus/duelist_wins.text = language_wins + String(PlayerData.recorded_duels[duelist_name].W)
		$duelist_focus/duelist_losses.text = language_losses + String(PlayerData.recorded_duels[duelist_name].L)
	else:
		$duelist_focus/duelist_wins.text = language_wins + "0"
		$duelist_focus/duelist_losses.text = language_losses + "0"
	update_duelist_cards(duelist_name)
	update_modifiers_panel(duelist_name)
	active_duelist_name = duelist_name
	
	#Duelist Focus animations
	$duelist_focus.modulate = Color(0,0,0,0)
	$duelist_focus.show()
	$duelist_focus/tween.interpolate_property($duelist_focus, "modulate", $duelist_focus.modulate, Color(1,1,1,1), 0.3, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
	$duelist_focus/tween.start()
	#yield($duelist_focus/tween, "tween_completed")
	
	#Panel Right animations
	var out_position = Vector2(1000,0)
	var in_position = Vector2(0,0)
	$panel_right.position = out_position
	$panel_right.show()
	$panel_right/tween.interpolate_property($panel_right, "position", $panel_right.position, in_position, 0.3, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
	$panel_right/tween.start()
	#yield($panel_right/tween, "tween_completed")

func _on_defocus_button_button_up():
	defocus_duelist()

func defocus_duelist():
	#Put stuff on 'card_info_box' hidden
	$user_interface/card_info_box/colored_bar.hide()
	$user_interface/card_info_box/card_name.hide()
	$user_interface/card_info_box/atk_def.hide()
	$user_interface/card_info_box/extra_icons.hide()
	$user_interface/card_info_box/card_text.hide()
	
	#Fade out the duelist focus
	$duelist_focus/tween.interpolate_property($duelist_focus, "modulate", $duelist_focus.modulate, Color(0,0,0,0), 0.3, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
	$duelist_focus/tween.start()
	
	$panel_right/tween.interpolate_property($panel_right, "position", $panel_right.position, Vector2(1000,0), 0.3, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
	$panel_right/tween.start()
	
	yield($duelist_focus/tween, "tween_completed")
	$duelist_focus.hide()
	$panel_right.hide()

#---------------------------------------------------------------------------------------------------
func update_duelist_cards(duelist_name):
	var containter_for_cards = $panel_right/duelist_cards/MarginContainer/GridContainer/
	var duelist_ref = $npc_decks_gd.list_of_decks[duelist_name]
	
	#Starting by making visible only the nodes that are needed
	var total_cards_displayed = containter_for_cards.get_child_count() #duelist_ref.UR.size() + duelist_ref.SR.size() + duelist_ref.R.size() + duelist_ref.C.size()
	for i in range(total_cards_displayed):
		containter_for_cards.get_child(i).show()
	
	#UPDATE CARD LIST
	#Mega Rares (overframes, see overframes.gd) come first, in their own rows, only if the NPC has any
	var card_lists : Dictionary = {"UR" : duelist_ref.UR, "SR" : duelist_ref.SR, "R" : duelist_ref.R, "C" : duelist_ref.C}
	var rarities = ["UR", "SR", "R", "C"]
	var mega_rares : Array = Overframes.npc_mr_pool(duelist_ref)
	if mega_rares.size() > 0:
		card_lists[Overframes.RARITY] = mega_rares
		rarities.push_front(Overframes.RARITY)
	
	#Make sure there are enough card nodes for every row
	var nodes_needed = 0
	for rarity in rarities:
		nodes_needed += int(max(1, ceil(float(card_lists[rarity].size()) / cards_per_line))) * cards_per_line
	while containter_for_cards.get_child_count() < nodes_needed:
		var extra_node = containter_for_cards.get_child(0).duplicate()
		containter_for_cards.add_child(extra_node)
		extra_node.show()
	
	#Every rarity is shown sorted by ATK (high to low), with spells and traps last, whatever order
	#the IDs have in npc_decks.gd (same order as the trunk's ATK sort, see card_sorter.gd)
	for rarity in rarities:
		card_lists[rarity] = sorted_by_atk(card_lists[rarity])
	
	var last_index_already_used = 0
	for rarity in rarities:
		var count_rarity = card_lists[rarity].size()
		var variant = AltCards.VARIANT_OF if rarity == Overframes.RARITY else ""
		for i in range(count_rarity):
			var card_id = String(card_lists[rarity][i]).pad_zeros(5)
			containter_for_cards.get_child(last_index_already_used + i).update_card_information(card_id, variant)
			containter_for_cards.get_child(last_index_already_used + i).get_child(0).get_child(2).texture = load("res://_resources/free_duel/rarity_" + rarity + ".png")
			containter_for_cards.get_child(last_index_already_used + i).get_child(0).show() #rarity_card.z_indexer
			
			#Darken cards that the player doesn't have
			if AltCards.owned(card_id, variant) > 0:
				containter_for_cards.get_child(last_index_already_used + i).get_child(0).modulate = Color(1, 1, 1, 1)
			else:
				containter_for_cards.get_child(last_index_already_used + i).get_child(0).modulate = Color(0.3, 0.3, 0.3, 1)
		
		#Fill the rest of the last row with hidden cards (an empty rarity still takes one row)
		var rows_used = int(max(1, ceil(float(count_rarity) / cards_per_line)))
		var remaining_on_line : int = rows_used * cards_per_line - count_rarity
		
		for i in range(remaining_on_line):
			containter_for_cards.get_child(last_index_already_used + count_rarity + i).get_child(0).hide() #rarity_card.z_indexer
		last_index_already_used += count_rarity + remaining_on_line
	
	#Hide whatever node is left at the end of the process
	var unused_node_count = containter_for_cards.get_children().size() - last_index_already_used
	for i in range(unused_node_count):
		containter_for_cards.get_child(last_index_already_used + i).hide()

func sorted_by_atk(card_ids : Array) -> Array:
	#NPC lists can use 4-digit IDs, so pad them first. The NPC's list itself is not changed.
	var padded_ids : Array = []
	for card_id in card_ids:
		var padded_id : String = String(card_id).pad_zeros(5)
		if CardList.card_list.has(padded_id):
			padded_ids.append(padded_id)
		else:
			print("WARNING: drop list has unknown card ID ", card_id)
	return CardSorter.sort_ids_with_duplicates(padded_ids, "atk")

#---------------------------------------------------------------------------------------------------
func _on_go_duel_button_up():
	#No battles left against this duelist (see modifiers.gd)
	if not Modifiers.can_duel(active_duelist_name):
		SoundControl.play_sound("poc_unable")
		return
	
	SoundControl.play_sound("poc_decide")
	
	$user_interface/UI_tween.interpolate_property($duelist_focus/go_duel, "rect_scale", $duelist_focus/go_duel.rect_scale, Vector2(0.9, 0.9), 0.1, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
	$user_interface/UI_tween.start()
	yield($user_interface/UI_tween, "tween_completed")
	$user_interface/UI_tween.interpolate_property($duelist_focus/go_duel, "rect_scale", $duelist_focus/go_duel.rect_scale, Vector2(1, 1), 0.1, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
	$user_interface/UI_tween.start()
	
	PlayerData.going_to_duel = active_duelist_name
	PlayerData.scene_to_return_after_duel = "free_duel"
	$scene_transitioner.scene_transition("deck_building")

#---------------------------------------------------------------------------------------------------
func _on_back_button_button_up():
	SoundControl.play_sound("poc_decide")
	
	#Animate the button being clicked
	var small_scale = Vector2(0.8 , 0.8)
	var normal_scale = Vector2(1 , 1)
	$user_interface/UI_tween.interpolate_property($user_interface/back_button, "rect_scale", $user_interface/back_button.rect_scale, small_scale, 0.1, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
	$user_interface/UI_tween.start()
	yield($user_interface/UI_tween, "tween_completed")
	$user_interface/UI_tween.interpolate_property($user_interface/back_button, "rect_scale", $user_interface/back_button.rect_scale, normal_scale, 0.1, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
	$user_interface/UI_tween.start()
	
	if $panel_right.is_visible(): #If duelist is on focus, unfocus
		defocus_duelist()
	else: #On usual cases, return to main menu
		$scene_transitioner.scene_transition("main_menu")




