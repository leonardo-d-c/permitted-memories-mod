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
			
		_: #monsters
			#Show monster-related information, such as ATK/DEF and Level
			$atk_def.show()
			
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
			if ((CardList.get_effects(card_node.this_card_id, card_node).size() == 0) if CardList.has_multiple_effects(card_node.this_card_id, card_node) else (this_card.effect.size() == 0)):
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
	layout_bar(this_card)
	$colored_bar.show()
	
	#update card descriptive text
	text_tween.stop_all()
	$card_text/Container/description_line1.rect_position.y = 5
	$card_text.show()
	var card_text = $card_text_gd.get_card_text(card_node.this_card_id, null, CardList.is_overframe_variant(card_node))
	$card_text/Container/description_line1.text = card_text
	start_auto_scroll()
	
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
		holder.rect_position = Vector2(-108, 3) #x is set by layout_bar()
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

#-------------------------------------------------------------------------------
#BAR LAYOUT: everything is measured with the real font, then packed from the right side:
#[card name ...........][ATK/DEF][guardian stars][level][type][attribute]
#The name gets whatever space is left. If it doesn't fit, it's clipped and scrolls sideways on mouse over.
const BAR_GAP : float = 12.0 #space between groups
const NAME_LEFT : float = 8.0 #where the name text starts on the bar
const NAME_CLIP_LEFT : float = 4.0 #where the clipping area of the name starts
const ATK_DEF_DEFAULT_X : float = 458.0
const TEXT_SHADOW : float = 3.0
const NAME_SCROLL_SPEED : float = 110.0 #pixels per second
const NAME_SCROLL_PAUSE : float = 0.8 #seconds to wait on each end

var name_overflow : float = 0.0 #how many pixels of the name are hidden
var name_hovered : bool = false
var name_scroll_time : float = 0.0

func _ready():
	set_process(false)
	auto_scroll_timer = Timer.new()
	auto_scroll_timer.one_shot = true
	add_child(auto_scroll_timer)

func text_width(label : Label, text : String) -> float:
	return label.get_font("font").get_string_size(text).x + TEXT_SHADOW

func layout_bar(this_card : Dictionary):
	var extra_x : float = $extra_icons.rect_position.x
	var name_label : Label = $card_name/card_name
	var name_right_limit : float
	
	if this_card.attribute in ["spell", "trap"]:
		#Only the type and attribute icons are on the right side
		var type_icon : Sprite = $extra_icons/type_indicator
		name_right_limit = extra_x + type_icon.position.x - type_icon.texture.get_width() * type_icon.scale.x / 2 - BAR_GAP
	else:
		#Level number is right-aligned against the level star, measure where it really starts
		var level_label : Label = $extra_icons/level
		var level_left : float = level_label.rect_position.x + level_label.rect_size.x - text_width(level_label, level_label.text)
		var right_group_left : float = extra_x + level_left
		
		#Guardian stars sit right before the level number
		var stars = $extra_icons.get_node_or_null("guardian_stars")
		if stars != null and stars.visible:
			var stars_width : float = 2 * GUARDIAN_ICON_SIZE.x + 2
			stars.rect_position.x = level_left - 6 - stars_width
			right_group_left = extra_x + stars.rect_position.x
		
		#ATK/DEF goes right after the name, but never past the right group
		var atk_def_width : float = $atk_def/def.rect_position.x + text_width($atk_def/def, $atk_def/def.text)
		var atk_def_max_x : float = right_group_left - BAR_GAP - atk_def_width
		var wanted_x : float = NAME_LEFT + text_width(name_label, name_label.text) + BAR_GAP
		$atk_def.rect_position = Vector2(clamp(wanted_x, min(ATK_DEF_DEFAULT_X, atk_def_max_x), atk_def_max_x), 0)
		name_right_limit = $atk_def.rect_position.x - BAR_GAP
	
	#The name box clips its content, the label inside is as wide as the whole text
	var name_box : Control = $card_name
	name_box.rect_clip_content = true
	name_box.rect_min_size = Vector2.ZERO
	name_box.rect_position = Vector2(NAME_CLIP_LEFT, 0)
	name_box.rect_size = Vector2(name_right_limit - NAME_CLIP_LEFT, 55)
	name_box.mouse_filter = Control.MOUSE_FILTER_PASS
	if not name_box.is_connected("mouse_entered", self, "_on_card_name_mouse_entered"):
		name_box.connect("mouse_entered", self, "_on_card_name_mouse_entered")
		name_box.connect("mouse_exited", self, "_on_card_name_mouse_exited")
	name_label.clip_text = false
	var full_width : float = text_width(name_label, name_label.text)
	name_label.rect_size = Vector2(full_width, 45)
	name_overflow = max(0.0, (NAME_LEFT + full_width) - name_right_limit)
	name_scroll_time = 0.0
	name_label.rect_position.x = NAME_LEFT - NAME_CLIP_LEFT
	set_process(name_hovered and name_overflow > 0)

func _on_card_name_mouse_entered():
	name_hovered = true
	name_scroll_time = 0.0
	if name_overflow > 0 and $card_name.visible:
		$interface_timer.start(20.0) #don't hide the bar while the name is being read
		set_process(true)

func _on_card_name_mouse_exited():
	name_hovered = false

#Ping-pong scroll: slide to the end, wait, slide back to the start, wait, repeat
func _process(delta):
	var name_label : Label = $card_name/card_name
	var start_x : float = NAME_LEFT - NAME_CLIP_LEFT
	if not name_hovered:
		#Slide back to the start quickly, then stop
		name_label.rect_position.x = min(start_x, name_label.rect_position.x + NAME_SCROLL_SPEED * 3 * delta)
		if name_label.rect_position.x >= start_x:
			set_process(false)
		return
	
	name_scroll_time += delta
	var slide_time : float = name_overflow / NAME_SCROLL_SPEED
	var cycle : float = 2 * (NAME_SCROLL_PAUSE + slide_time)
	var t : float = fmod(name_scroll_time + NAME_SCROLL_PAUSE, cycle) #starts sliding right away, the pause only happens at the ends
	var offset : float
	if t < NAME_SCROLL_PAUSE:
		offset = 0
	elif t < NAME_SCROLL_PAUSE + slide_time:
		offset = (t - NAME_SCROLL_PAUSE) * NAME_SCROLL_SPEED
	elif t < 2 * NAME_SCROLL_PAUSE + slide_time:
		offset = name_overflow
	else:
		offset = name_overflow - (t - 2 * NAME_SCROLL_PAUSE - slide_time) * NAME_SCROLL_SPEED
	name_label.rect_position.x = start_x - clamp(offset, 0, name_overflow)

func _on_interface_timer_timeout():
	#Reset all info about a card on user_interface
	name_hovered = false
	auto_scroll_run += 1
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

#Descriptions longer than the box (two lines) scroll down by themselves and back up, over and over,
#so every line can be read while the mouse stays on the card
const AUTO_SCROLL_WAIT : float = 2.0 #seconds before scrolling down, and at the bottom before going back up
const DESCRIPTION_LINE_HEIGHT : float = 32.0
var auto_scroll_run : int = 0 #a new number stops the previous loop
var auto_scroll_timer : Timer

func hidden_description_lines() -> int:
	var hidden_lines : int = text_node.get_line_count() - 2
	if text_node.text.ends_with("\n"):
		hidden_lines -= 1 #the empty line at the end doesn't need to be shown
	return hidden_lines

func start_auto_scroll():
	auto_scroll_run += 1
	var this_run : int = auto_scroll_run
	var hidden_lines : int = hidden_description_lines()
	if hidden_lines <= 0:
		return
	var scroll_down_time : float = scroll_time/2 * hidden_lines
	while this_run == auto_scroll_run and $card_text.is_visible():
		auto_scroll_timer.start(AUTO_SCROLL_WAIT); yield(auto_scroll_timer, "timeout")
		if this_run != auto_scroll_run:
			return
		text_tween.interpolate_property(text_node, "rect_position:y", 5, 5 - DESCRIPTION_LINE_HEIGHT * hidden_lines, scroll_down_time, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
		text_tween.start()
		auto_scroll_timer.start(scroll_down_time + AUTO_SCROLL_WAIT); yield(auto_scroll_timer, "timeout")
		if this_run != auto_scroll_run:
			return
		text_tween.interpolate_property(text_node, "rect_position:y", text_node.rect_position.y, 5, scroll_time/3, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
		text_tween.start()
		auto_scroll_timer.start(scroll_time/3); yield(auto_scroll_timer, "timeout")

func _on_description_mouse_over_mouse_entered():
	auto_scroll_run += 1 #the mouse takes over from the automatic scroll
	text_tween.stop_all()
	text_node.rect_position.y = 5
	if text_node.get_line_count() > 2:
		if text_node.rect_position.y == 5:
			#Scroll far enough to show the last line (one line of 32 px for most cards; more for long texts, like overframes with several effects)
			var hidden_lines : int = text_node.get_line_count() - 2
			if text_node.text.ends_with("\n"):
				hidden_lines -= 1 #the empty line at the end doesn't need to be shown
			hidden_lines = int(max(hidden_lines, 1))
			text_tween.interpolate_property(text_node, "rect_position:y", text_node.rect_position.y, 5 - 32 * hidden_lines, scroll_time/2 * hidden_lines, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
			text_tween.start()

func _on_description_mouse_over_mouse_exited():
	text_tween.interpolate_property(text_node, "rect_position:y", text_node.rect_position.y, 5, scroll_time/3, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
	text_tween.start()
	start_auto_scroll()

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
