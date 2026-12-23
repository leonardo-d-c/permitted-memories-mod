extends Button
var this_card_id : String = String(101).pad_zeros(5)
var this_card_variant : String = "" #"alt" = alternate (rainbow) copy, "of" = overframe. See alt_cards.gd

#This card personal flags
var this_card_flags : Dictionary = {
	"is_defense_position" : false,
	"has_field_boost" : false,
	"is_facedown" : false,
	"has_battled" : false,
	"fusion_type" : null,
	"atk_up" : 0,
	"def_up" : 0,
	"has_activated_effect" : false,
	"multiple_attacks" : 0,
	"ignore_effects": false
}

#-------------------------------------------------------------------------------
func update_card_information(card_id : String, variant : String = ""):
	#Get from the CardList Dictionary 'this_card' information, based on passed 'card_id'
	var this_card : Dictionary = CardList.card_list[card_id]
	
	#Set the global variable on this script
	this_card_id = card_id
	this_card_variant = variant
	var is_alt : bool = variant == AltCards.VARIANT_ALT
	
	#The only basic ones are setting the card Artwork and Attribute
	$z_indexer/card_design/artwork.texture = AltCards.get_artwork(card_id, is_alt) #cached between scenes
	#$summon_controls/faceup_summon/artwork.texture = load("res://_resources/_card_artwork/" + card_id + ".png")
	$z_indexer/card_design/attribute.texture = load("res://_resources/_attributes/" + this_card.attribute + ".png")
	
	#try to fit the card name as much as it can on the card
	$z_indexer/card_design/card_name.text = this_card.card_name
	var card_name_length : int = this_card.card_name.length()
	$z_indexer/card_design/card_name.rect_scale.x = 1
	$z_indexer/card_design/card_name.clip_text = false
	
	if card_name_length > 42 :
		var correction : float = clamp(((card_name_length - 14) * 0.02), 0, 0.67) #completely arbitrary, try-and-error based, values
		$z_indexer/card_design/card_name.rect_scale.x = 1 - correction
		$z_indexer/card_design/card_name.clip_text = false
		
	elif card_name_length > 28 :
		var correction : float = clamp(((card_name_length - 6) * 0.018), 0, 0.67) #completely arbitrary, try-and-error based, values
		$z_indexer/card_design/card_name.rect_scale.x = 1 - correction
		$z_indexer/card_design/card_name.clip_text = false
		
	elif card_name_length > 14 :
		var correction : float = clamp(((card_name_length - 14) * 0.03), 0.1, 0.67) #completely arbitrary, try-and-error based, values
		$z_indexer/card_design/card_name.rect_scale.x = 1 - correction
		$z_indexer/card_design/card_name.clip_text = false
	
	#Determine background texture color and type of 'card_frame'
	match this_card.attribute:
		"spell":
			$z_indexer/card_design/card_frame.texture = load("res://_resources/card_design/frame_spelltrap.png")
			$z_indexer/card_design/background_texture.texture = load("res://_resources/card_design/texture_green.png")
			if this_card.type == "ritual":
				$z_indexer/card_design/background_texture.texture = load("res://_resources/card_design/texture_blue.png")
		
		"trap":
			$z_indexer/card_design/card_frame.texture = load("res://_resources/card_design/frame_spelltrap.png")
			$z_indexer/card_design/background_texture.texture = load("res://_resources/card_design/texture_pink.png")
		
		_: #monsters
			if this_card.count_as == "link" or this_card.count_as == "xyz":
				$z_indexer/card_design/card_frame.texture = load("res://_resources/card_design/frame_monster_white.png")
			else:
				$z_indexer/card_design/card_frame.texture = load("res://_resources/card_design/frame_monster.png")
			$z_indexer/card_design/background_texture.texture = load("res://_resources/card_design/texture_yellow.png")
			#Special cases where the background color will change. Effect, Fusion, Rituals, Synchro
			if ((CardList.get_effects(card_id, variant == AltCards.VARIANT_OF).size() > 0) if CardList.has_multiple_effects(card_id, variant == AltCards.VARIANT_OF) else (this_card.effect.size() > 0)):
				$z_indexer/card_design/background_texture.texture = load("res://_resources/card_design/texture_orange.png")
			if this_card.count_as == "synchro":
				$z_indexer/card_design/background_texture.texture = load("res://_resources/card_design/texture_white.png")
			if this_card.count_as == "link":
				$z_indexer/card_design/background_texture.texture = load("res://_resources/card_design/texture_link.png")
			if this_card.count_as == "xyz":
				$z_indexer/card_design/background_texture.texture = load("res://_resources/card_design/texture_black.png")
			if this_card.count_as == "ritual":
				$z_indexer/card_design/background_texture.texture = load("res://_resources/card_design/texture_blue.png")
	
	#Determine if it will show 'monster_features' or 'spelltrap_features' on the design
	match this_card.attribute:
		"spell", "trap": 
			$z_indexer/card_design/card_name.add_color_override("font_color", Color(1,1,1))
			$z_indexer/card_design/monster_features.hide()
			$z_indexer/card_design/spelltrap_features.show()
			
			if this_card.type != this_card.attribute:
				$z_indexer/card_design/spelltrap_features/type_of_spelltrap.text = this_card.type + " " + this_card.attribute + " card"
			else:
				$z_indexer/card_design/spelltrap_features/type_of_spelltrap.text = this_card.attribute + " card"
			
		_: 
			if this_card.count_as == "link" or this_card.count_as == "xyz":
				$z_indexer/card_design/card_name.add_color_override("font_color", Color(1,1,1))
			else:
				$z_indexer/card_design/card_name.add_color_override("font_color", Color(0,0,0))
			$z_indexer/card_design/spelltrap_features.hide()
			$z_indexer/card_design/monster_features.show()
			
			#Show correct amount of Level Stars
			if this_card.level == 12:
				$z_indexer/card_design/monster_features/level/upto11.hide()
				$z_indexer/card_design/monster_features/level_xyz/upto11.hide()
				$z_indexer/card_design/monster_features/level/level12.show()
				$z_indexer/card_design/monster_features/level_xyz/level12.hide()
				if this_card.count_as == "xyz":
					$z_indexer/card_design/monster_features/level/level12.hide()
					$z_indexer/card_design/monster_features/level_xyz/level12.show()
			else:
				$z_indexer/card_design/monster_features/level/level12.hide()
				$z_indexer/card_design/monster_features/level_xyz/level12.hide()
				$z_indexer/card_design/monster_features/level/upto11.show()
				$z_indexer/card_design/monster_features/level_xyz/upto11.hide()
				if this_card.count_as == "xyz":
					$z_indexer/card_design/monster_features/level/upto11.hide()
					$z_indexer/card_design/monster_features/level_xyz/upto11.show()
				
				for i in range(1, 12):
					get_node("z_indexer/card_design/monster_features/level/upto11/level" + String(i)).hide()
					get_node("z_indexer/card_design/monster_features/level_xyz/upto11/level" + String(i)).hide()
				for i in range(0, this_card.level):
					get_node("z_indexer/card_design/monster_features/level/upto11/level" + String(i+1)).show()
					get_node("z_indexer/card_design/monster_features/level_xyz/upto11/level" + String(i+1)).show()
			
			#Show ATK and DEF
			$z_indexer/card_design/monster_features/atk_def/atk.text = String(this_card.atk)
			$z_indexer/card_design/monster_features/atk_def/def.text = String(this_card.def)
			if this_card.count_as == "link" or this_card.count_as == "xyz":
				$z_indexer/card_design/monster_features/atk_def/atk.add_color_override("font_color", Color(1,1,1))
				$z_indexer/card_design/monster_features/atk_def/def.add_color_override("font_color", Color(1,1,1))
			else:
				$z_indexer/card_design/monster_features/atk_def/atk.add_color_override("font_color", Color(0,0,0))
				$z_indexer/card_design/monster_features/atk_def/def.add_color_override("font_color", Color(0,0,0))
	
	#Overframe design (or back to the normal one), see overframes.gd
	Overframes.apply_design($z_indexer/card_design, card_id, variant == AltCards.VARIANT_OF)
	AltCards.apply_design($z_indexer/card_design, variant) #alternate foil, see alt_cards.gd

#---------------------------------------------------------------------------------------------------
#null when the card is shown in another screen (modifier_reward.gd)
onready var deck_building_root = get_node_or_null("/root/deck_building")
onready var card_info_box = get_node_or_null("/root/deck_building/user_interface/card_info_box")
var init_scale = Vector2(0.175, 0.175)
var big_scale = Vector2(0.22, 0.22)

func _on_0175card_button_up():
	#Reset previous card, if any
	reset_highlighted_card()
	
	#If the card is one of the "New" cards, move the indicator a little bit
	if $z_indexer/new_indicator.is_visible():
		var start_pos = Vector2(29, -10) #[Vector2(194,144), Vector2(132, 144), Vector2(70,144)]
		var final_pos = Vector2(22, -22) #[Vector2(187,132), Vector2(125, 132), Vector2(63,132)]
		$card_self_tween2.interpolate_property($z_indexer/new_indicator, "position", start_pos, final_pos, 0.1, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
		$card_self_tween2.start()
	
	#The first click should highlight the card, and a second one move it to the other side
	card_info_box.current_highlighted_card = self
	card_info_box.update_user_interface(self)
	$z_indexer.z_index = 1
	$card_self_tween.interpolate_property($z_indexer/card_design, "rect_scale", $z_indexer/card_design.rect_scale, big_scale, 0.1, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
	$card_self_tween.start()
	
	#Figure out where to move on second click
	if $z_indexer/card_design.rect_scale == big_scale:
		var self_onScreen_position_X = self.get_global_transform_with_canvas()[2][0]
		if self_onScreen_position_X >= 1280/2: #Right side, click should remove from deck
			if PlayerData.player_deck.has(this_card_id):
				SoundControl.play_sound("poc_move")
				#Remove the card and update the visual list
				PlayerData.player_deck.erase(this_card_id)
				if this_card_variant != "" and AltCards.in_deck(this_card_id, this_card_variant) > 0:
					AltCards.change_in_deck(this_card_id, this_card_variant, -1)
			
		else: #Left side, click should add to deck if possible
			var allowed = true
			if this_card_id in CardList.deck_limited_ids and PlayerData.player_deck.count(this_card_id) >= 1:
				allowed = false
			if Modifiers.is_over_atk_limit(this_card_id): #ATK clause
				allowed = false
			#Max 3 copies per deck, normal, alternate and overframe combined
			if int($z_indexer/trunk_counter.text) > 0 and PlayerData.player_deck.size() < 40 and PlayerData.player_deck.count(this_card_id) < AltCards.MAX_COPIES and allowed:
				SoundControl.play_sound("poc_move")
				PlayerData.player_deck.append(this_card_id)
				AltCards.change_in_deck(this_card_id, this_card_variant, 1)
			else:
				SoundControl.play_sound("poc_unable")
		
		#update both sides' panels
		var sorter =  deck_building_root.get_child(0).get_child(2)
		var newly_sorted_trunk = sorter.get_sorted_trunk() #cached, the trunk didn't change
		reset_highlighted_card()
		deck_building_root.update_left_panel(newly_sorted_trunk)
		deck_building_root.update_right_panel()
		
	else:
		SoundControl.play_sound("poc_cursor")
	
	#move the trunk_counter indicator
	var onBig_trunk_counter_position = Vector2(4, 64)
	var original_counter_position = Vector2(-1, 54)
	if $z_indexer/trunk_counter.rect_position == original_counter_position:
		$card_self_tween2.interpolate_property($z_indexer/trunk_counter, "rect_position", $z_indexer/trunk_counter.rect_position, onBig_trunk_counter_position, 0.1, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
		$card_self_tween2.start()
	else:
		$card_self_tween2.interpolate_property(card_info_box.current_highlighted_card.get_node("z_indexer/trunk_counter"), "rect_position", card_info_box.current_highlighted_card.get_node("z_indexer/trunk_counter").rect_position, original_counter_position, 0.1, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
		$card_self_tween2.start()

func reset_highlighted_card():
	if card_info_box.current_highlighted_card != null:
		card_info_box.current_highlighted_card.get_child(0).z_index = 0
		$card_self_tween.interpolate_property(card_info_box.current_highlighted_card.get_child(0).get_child(0), "rect_scale", card_info_box.current_highlighted_card.get_child(0).get_child(0).rect_scale, init_scale, 0.1, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
		$card_self_tween.start()
		
		#move the trunk_counter indicator back to small position
		var original_counter_position = Vector2(-1, 54)
		$card_self_tween2.interpolate_property(card_info_box.current_highlighted_card.get_node("z_indexer/trunk_counter"), "rect_position", card_info_box.current_highlighted_card.get_node("z_indexer/trunk_counter").rect_position, original_counter_position, 0.1, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
		$card_self_tween2.start()
		
		#Reset any "New" indicator that has been interacted with
		var final_pos = Vector2(29, -10)
		var start_pos = Vector2(22, -22)
		$card_self_tween2.interpolate_property(card_info_box.current_highlighted_card.get_node("z_indexer/new_indicator"), "position", start_pos, final_pos, 0.1, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
		$card_self_tween2.start()
		
		card_info_box.current_highlighted_card.get_node("z_indexer/new_indicator").hide()
		PlayerData.last_reward_cards.erase(AltCards.make_key(card_info_box.current_highlighted_card.this_card_id, card_info_box.current_highlighted_card.this_card_variant))
