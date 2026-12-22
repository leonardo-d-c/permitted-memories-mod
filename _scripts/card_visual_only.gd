extends Button
var this_card_id : String = String(101).pad_zeros(5)
var this_card_variant : String = "" #"alt" = alternate (rainbow), "of" = overframe. Used by the card viewer (card_viewer.gd)

#This card personal flags
var this_card_flags : Dictionary = {
	"is_defense_position" : false,
	"has_field_boost" : false,
	"is_facedown" : false,
	"has_battled" : false,
	"fusion_type" : null,
	"atk_up" : 0,
	"def_up" : 0,
	"ignore_effects": false
}

#-------------------------------------------------------------------------------
func _ready():
	pass
	#this_card_id = generate_random_card()
	#update_card_information("00000")
	
	#generate_card_for_printScreen()
#func generate_card_for_printScreen():
	#update_card_information("00120")
	#self.rect_position = Vector2(480, 100)

#-------------------------------------------------------------------------------
func generate_random_card():
	var card_id : String
	
	randomize()
	var random_number : int = randi() % CardList.card_list.keys().size()
	card_id = String(random_number).pad_zeros(5)
	
	return card_id

#-------------------------------------------------------------------------------
func update_card_information(card_id : String, variant : String = ""):
	#Get from the CardList Dictionary 'this_card' information, based on passed 'card_id'
	var this_card : Dictionary = CardList.card_list[card_id]
	
	#Set the global variable on this script
	this_card_id = card_id
	
	#The only basic ones are setting the card Artwork and Attribute
	#Alternate cards (see alt_cards.gd) get their own artwork here and their foil at the end of this function.
	#Overframes (overframes.gd) get their design at the end of this function.
	#Battle/effect visuals copy the flags of the duel card, so 'alt_id'/'of_id' are checked too
	if variant == "":
		variant = AltCards.node_variant(self)
	this_card_variant = variant
	var is_alt : bool = variant == AltCards.VARIANT_ALT
	$card_design/artwork.texture = AltCards.get_artwork(card_id, is_alt)
	#$summon_controls/faceup_summon/artwork.texture = load("res://_resources/_card_artwork/" + card_id + ".png")
	$card_design/attribute.texture = load("res://_resources/_attributes/" + this_card.attribute + ".png")
	
	#try to fit the card name as much as it can on the card
	$card_design/card_name.text = this_card.card_name
	var card_name_length : int = this_card.card_name.length()
	$card_design/card_name.rect_scale.x = 1
	$card_design/card_name.clip_text = false
	
	if card_name_length > 42 :
		var correction : float = clamp(((card_name_length - 14) * 0.02), 0, 0.67) #completely arbitrary, try-and-error based, values
		$card_design/card_name.rect_scale.x = 1 - correction
		$card_design/card_name.clip_text = false
		
	elif card_name_length > 28 :
		var correction : float = clamp(((card_name_length - 6) * 0.018), 0, 0.67) #completely arbitrary, try-and-error based, values
		$card_design/card_name.rect_scale.x = 1 - correction
		$card_design/card_name.clip_text = false
	
	elif card_name_length > 14:
		var correction : float = clamp(((card_name_length - 14) * 0.03), 0.1, 0.67) #completely arbitrary, try-and-error based, values
		$card_design/card_name.rect_scale.x = 1 - correction
		$card_design/card_name.clip_text = false
	
	#Determine background texture color and type of 'card_frame'
	match this_card.attribute:
		"spell":
			$card_design/card_frame.texture = load("res://_resources/card_design/frame_spelltrap.png")
			$card_design/background_texture.texture = load("res://_resources/card_design/texture_green.png")
			if this_card.type == "ritual":
				$card_design/background_texture.texture = load("res://_resources/card_design/texture_blue.png")
		
		"trap":
			$card_design/card_frame.texture = load("res://_resources/card_design/frame_spelltrap.png")
			$card_design/background_texture.texture = load("res://_resources/card_design/texture_pink.png")
		
		_: #monsters
			if this_card.count_as == "link" or this_card.count_as == "xyz":
				$card_design/card_frame.texture = load("res://_resources/card_design/frame_monster_white.png")
			else:
				$card_design/card_frame.texture = load("res://_resources/card_design/frame_monster.png")
			$card_design/background_texture.texture = load("res://_resources/card_design/texture_yellow.png")
			#Special cases where the background color will change. Effect, Fusion, Rituals, Synchro
			if ((CardList.get_effects(card_id, variant == AltCards.VARIANT_OF).size() > 0) if CardList.has_multiple_effects(card_id, variant == AltCards.VARIANT_OF) else (this_card.effect.size() > 0)):
				$card_design/background_texture.texture = load("res://_resources/card_design/texture_orange.png")
			if this_card.count_as == "synchro":
				$card_design/background_texture.texture = load("res://_resources/card_design/texture_white.png")
			if this_card.count_as == "link":
				$card_design/background_texture.texture = load("res://_resources/card_design/texture_link.png")
			if this_card.count_as == "xyz":
				$card_design/background_texture.texture = load("res://_resources/card_design/texture_black.png")
			if this_card.count_as == "ritual":
				$card_design/background_texture.texture = load("res://_resources/card_design/texture_blue.png")
			if this_card_flags.fusion_type == "fusion":
				$card_design/background_texture.texture = load("res://_resources/card_design/texture_purple.png")
			if this_card_flags.fusion_type == "ritual":
				$card_design/background_texture.texture = load("res://_resources/card_design/texture_blue.png")
			if this_card_flags.fusion_type == "token":
				$card_design/background_texture.texture = load("res://_resources/card_design/texture_gray.png")
	
	#Determine if it will show 'monster_features' or 'spelltrap_features' on the design
	match this_card.attribute:
		"spell", "trap": 
			$card_design/card_name.add_color_override("font_color", Color(1,1,1))
			$card_design/monster_features.hide()
			$card_design/spelltrap_features.show()
			
			if this_card.type != this_card.attribute:
				$card_design/spelltrap_features/type_of_spelltrap.text = this_card.type + " " + this_card.attribute + " card"
			else:
				$card_design/spelltrap_features/type_of_spelltrap.text = this_card.attribute + " card"
			
		_: 
			if this_card.count_as == "link" or this_card.count_as == "xyz":
				$card_design/card_name.add_color_override("font_color", Color(1,1,1))
			else:
				$card_design/card_name.add_color_override("font_color", Color(0,0,0))
			$card_design/spelltrap_features.hide()
			$card_design/monster_features.show()
			
			#Show correct amount of Level Stars
			if this_card.level == 12:
				$card_design/monster_features/level/upto11.hide()
				$card_design/monster_features/level_xyz/upto11.hide()
				$card_design/monster_features/level/level12.show()
				$card_design/monster_features/level_xyz/level12.hide()
				if this_card.count_as == "xyz":
					$card_design/monster_features/level/level12.hide()
					$card_design/monster_features/level_xyz/level12.show()
			else:
				$card_design/monster_features/level/level12.hide()
				$card_design/monster_features/level_xyz/level12.hide()
				$card_design/monster_features/level/upto11.show()
				$card_design/monster_features/level_xyz/upto11.hide()
				if this_card.count_as == "xyz":
					$card_design/monster_features/level/upto11.hide()
					$card_design/monster_features/level_xyz/upto11.show()
					$card_design/monster_features/level_xyz/level12.hide()
				
				for i in range(1, 12):
					get_node("card_design/monster_features/level/upto11/level" + String(i)).hide()
					get_node("card_design/monster_features/level_xyz/upto11/level" + String(i)).hide()
				for i in range(0, this_card.level):
					get_node("card_design/monster_features/level/upto11/level" + String(i+1)).show()
					get_node("card_design/monster_features/level_xyz/upto11/level" + String(i+1)).show()
			
			#Show ATK and DEF
			$card_design/monster_features/atk_def/atk.text = String(clamp(this_card.atk + this_card_flags.atk_up, 0, 9999))
			$card_design/monster_features/atk_def/def.text = String(clamp(this_card.def + this_card_flags.def_up, 0, 9999))
			if this_card.count_as == "link" or this_card.count_as == "xyz":
				$card_design/monster_features/atk_def/atk.add_color_override("font_color", Color(1,1,1))
				$card_design/monster_features/atk_def/def.add_color_override("font_color", Color(1,1,1))
			else:
				$card_design/monster_features/atk_def/atk.add_color_override("font_color", Color(0,0,0))
				$card_design/monster_features/atk_def/def.add_color_override("font_color", Color(0,0,0))
	
	#Overframe design (or back to the normal one)
	Overframes.apply_design($card_design, card_id, variant == AltCards.VARIANT_OF)
	AltCards.apply_design($card_design, variant) #alternate foil, see alt_cards.gd
	
	#Show or hide card_back based on 'is_facedown' flag
	if this_card_flags.is_facedown == true:
		$card_design/card_back.show()
	else:
		$card_design/card_back.hide()

#-----------------------------------------------------------
func _on_card_visual_only_mouse_entered():
	#UPDATE USER INTERFACE
	var current_scene_ref = get_tree().get_current_scene()
	if current_scene_ref.get_name() == "duel_scene":
		var user_interface_node = current_scene_ref.get_node("user_interface/card_info_box")
		user_interface_node.update_user_interface(self)
