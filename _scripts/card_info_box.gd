extends Sprite

var current_highlighted_card : Node

#---------------------------------------------------------------------------------------------------
func update_user_interface(card_node):
	#'this_card' is defined by the passed ID when clicking a card on screen
	var this_card : Dictionary = CardList.card_list[card_node.this_card_id]
	
	#On every box update, reset this
	#container_mode = "TXT"
	#update_description_mode()
	
	#Update the specifics that may vary from card to card
	match this_card.attribute:
		"spell", "trap":
			#Hide monster-related information
			$atk_def.hide()
			$extra_icons/level_indicator.hide()
			$extra_icons/level.hide()
			$extra_icons/level_indicator_xyz.hide()
			#Green or Pink bar, very simple
			$colored_bar.texture = load("res://_resources/scene_duel/bar_"+ this_card.attribute +".png")
			#Blue bar for Ritual cards
			if this_card.type == "ritual":
				$colored_bar.texture = load("res://_resources/scene_duel/bar_"+ this_card.type +".png")
			#No need for text clipping in Spell/Trap cards
			$card_name/card_name.clip_text = false
			
		_: #monsters
			#Show monster-related information, such as ATK/DEF and Level
			$atk_def.show()
			var atk_def_base_x_position : Vector2 = Vector2(458, 0)
			var charactere_width : int = 28
			var name_box_total_width : float = this_card.card_name.length() * charactere_width
			
			if name_box_total_width >= atk_def_base_x_position[0]:
				$atk_def.rect_position = Vector2(clamp(name_box_total_width + charactere_width, 458, 590), 0) #max was 660, lowered to leave room for the Guardian Star icons
				$card_name/card_name.rect_size = Vector2(590-charactere_width, 45)
				$card_name/card_name.clip_text = true
			else:
				$atk_def.rect_position = atk_def_base_x_position
			
			$atk_def/atk.text = String(clamp(this_card.atk + card_node.this_card_flags.atk_up, 0, 9999))
			$atk_def/def.text = String(clamp(this_card.def + card_node.this_card_flags.def_up, 0, 9999))
			
			$extra_icons/level_indicator.show()
			$extra_icons/level.show()
			$extra_icons/level_indicator_xyz.hide()
			if this_card.count_as == "xyz":
				$extra_icons/level_indicator.hide()
				$extra_icons/level_indicator_xyz.show()
				
			$extra_icons/level.text = String(this_card.level)
			
			#Colors for the bar: normal, effect, fusion, ritual, synchro
			if this_card.effect.size() == 0:
				$colored_bar.texture = load("res://_resources/scene_duel/bar_normal.png")
			else:
				$colored_bar.texture = load("res://_resources/scene_duel/bar_effect.png")
			if this_card.count_as == "synchro":
				$colored_bar.texture = load("res://_resources/scene_duel/bar_synchro.png")
			if this_card.count_as == "link":
				$colored_bar.texture = load("res://_resources/scene_duel/bar_ritual.png")
			if this_card.count_as == "xyz":
				$colored_bar.texture = load("res://_resources/scene_duel/bar_token.png")
			if this_card.count_as == "ritual":
				$colored_bar.texture = load("res://_resources/scene_duel/bar_ritual.png")
			if card_node.this_card_flags.fusion_type == "fusion":
				$colored_bar.texture = load("res://_resources/scene_duel/bar_fusion.png")
			if card_node.this_card_flags.fusion_type == "ritual":
				$colored_bar.texture = load("res://_resources/scene_duel/bar_ritual.png")
			if card_node.this_card_flags.fusion_type == "token":
				$colored_bar.texture = load("res://_resources/scene_duel/bar_token.png")
	
	#update basic information about the card
	$card_name/card_name.text = this_card.card_name
	$card_name.show()
	$extra_icons/type_indicator.texture = load("res://_resources/_types/"+ this_card.type +".png")
	$extra_icons/type_indicator/icon_shadow.texture = load("res://_resources/_types/"+ this_card.type +".png")
	$extra_icons/attribute_indicator.texture = load("res://_resources/_attributes/"+ this_card.attribute +".png")
	$extra_icons.show()
	update_guardian_stars(card_node)
	$colored_bar.show()
	
	#update card descriptive text
	text_tween.stop_all()
	$card_text/Container/description_line1.rect_position.y = 5
	$card_text.show()
	var card_text = $card_text_gd.get_card_text(card_node.this_card_id)
	$card_text/Container/description_line1.text = card_text
	
	#Start the timer so the information gets cleaned after a while. Pure aesthetic reasons.
	$interface_timer.start(20.0)

#Shows the two Guardian Stars of a monster next to the type and attribute icons.
#On the field, the star the card is using is fully visible and the other one is faded.
const GUARDIAN_ICON_SIZE : Vector2 = Vector2(50, 50)
func update_guardian_stars(card_node):
	var holder = $extra_icons.get_node_or_null("guardian_stars")
	if holder == null:
		holder = Control.new()
		holder.name = "guardian_stars"
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.rect_position = Vector2(-108, 3)
		for i in range(2):
			var icon = TextureRect.new()
			icon.name = "star_" + String(i)
			icon.texture = load("res://_resources/guardian_stars/badge_bg.png")
			icon.expand = true
			icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			icon.rect_size = GUARDIAN_ICON_SIZE
			icon.rect_position = Vector2(i * (GUARDIAN_ICON_SIZE.x + 2), 0)
			icon.mouse_filter = Control.MOUSE_FILTER_STOP #so the star name shows as a tooltip
			var star_icon = TextureRect.new()
			star_icon.name = "star"
			star_icon.expand = true
			star_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			star_icon.rect_position = GUARDIAN_ICON_SIZE * 0.12
			star_icon.rect_size = GUARDIAN_ICON_SIZE * 0.76
			star_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
			icon.add_child(star_icon)
			holder.add_child(icon)
		$extra_icons.add_child(holder)
	
	var stars : Array = GuardianStars.get_card_stars(card_node.this_card_id)
	if stars.size() == 0:
		holder.hide()
		return
	
	var active_star : String = ""
	if card_node.get_parent() != null and card_node.get_parent().get_name().find("side_zones") != -1:
		active_star = GuardianStars.get_active_star(card_node)
	
	for i in range(2):
		var icon = holder.get_node("star_" + String(i))
		icon.get_node("star").texture = GuardianStars.get_star_icon(stars[i])
		icon.hint_tooltip = GuardianStars.get_star_name(stars[i])
		if active_star == "" or active_star == stars[i]:
			icon.modulate = Color(1, 1, 1, 1)
		else:
			icon.modulate = Color(1, 1, 1, 0.35)
	holder.show()

func _on_interface_timer_timeout():
	#Reset all info about a card on user_interface
	$colored_bar.hide()
	$card_name.hide()
	$atk_def.hide()
	$extra_icons.hide()
	$card_text.hide()
	
	#unhighlight the card
	var init_scale = Vector2(0.175, 0.175)
	if current_highlighted_card != null:
		current_highlighted_card.get_child(0).z_index = 0
		current_highlighted_card.get_child(1).interpolate_property(current_highlighted_card.get_child(0).get_child(0), "rect_scale", current_highlighted_card.get_child(0).get_child(0).rect_scale, init_scale, 0.1, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
		current_highlighted_card.get_child(1).start()
		current_highlighted_card = null

#When mousing over the Description box, it can scroll down to show more text
onready var text_node = $card_text/Container/description_line1
onready var text_tween = $card_text/description_tween
var scroll_time : float = 1

func _on_description_mouse_over_mouse_entered():
	if text_node.get_line_count() > 2:
		if text_node.rect_position.y == 5:
			text_tween.interpolate_property(text_node, "rect_position:y", text_node.rect_position.y, clamp(text_node.rect_position.y-32, 5-32, 5), scroll_time/2, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
			text_tween.start()

func _on_description_mouse_over_mouse_exited():
	text_tween.interpolate_property(text_node, "rect_position:y", text_node.rect_position.y, 5, scroll_time/3, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
	text_tween.start()

#The button to toggle between the Containers for card description: either show TXT form (classic) or IMG form (testing)
#var container_mode = "TXT"
#func _on_toggle_img_txt_button_up():
#	#Figure out which mode to use
#	if container_mode == "TXT":
#		container_mode = "IMG"
#	elif container_mode == "IMG":
#		container_mode = "TXT"
#	update_description_mode()
	
#func update_description_mode():
#	if container_mode == "TXT":
#		$card_text/Container.show()
#		$card_text/Container_images.hide()
#	elif container_mode == "IMG":
#		$card_text/Container.hide()
#		$card_text/Container_images.show()
#
#	#Update toggle button text
#	$card_text/toggle_img_txt.text = container_mode
