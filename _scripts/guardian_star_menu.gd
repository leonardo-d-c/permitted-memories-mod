extends Node2D

#Menu shown when the player places a monster on the field, to pick which of its two Guardian Stars it will use.
#Built in code and added to the duel scene by duel_scene.gd. Call open_menu(card_id) and wait for the 'star_chosen' signal.

signal star_chosen(star)

const SCREEN_SIZE : Vector2 = Vector2(1280, 720)
const BUTTON_SIZE : Vector2 = Vector2(130, 124) #same size as the round summon buttons on card_node
const FONT_PATH : String = "res://_resources/fonts/BankGothic Md BT.ttf"

var option_stars : Array = []
var option_buttons : Array = []
var menu_tween : Tween
var is_open : bool = false

#-------------------------------------------------------------------------------
func _ready():
	z_index = 50 #above the field, hand and battle visuals
	hide()
	build_menu()

func build_menu():
	menu_tween = Tween.new()
	menu_tween.name = "menu_tween"
	add_child(menu_tween)

	#Darkened background, same as the one behind the hand when choosing how to summon. It also blocks clicks to the field
	var darken_screen = Button.new()
	darken_screen.name = "darken_screen"
	darken_screen.flat = true
	darken_screen.focus_mode = Control.FOCUS_NONE
	darken_screen.enabled_focus_mode = Control.FOCUS_NONE
	darken_screen.rect_size = SCREEN_SIZE
	add_child(darken_screen)
	var dark_sprite = Sprite.new()
	dark_sprite.texture = load("res://_resources/scene_duel/darken_bg.png")
	dark_sprite.position = SCREEN_SIZE / 2
	dark_sprite.scale = Vector2(10, 10)
	dark_sprite.modulate = Color(1, 1, 1, 0.75)
	darken_screen.add_child(dark_sprite)

	#The card being placed
	var card_preview = load("res://_scenes/card_visual_only.tscn").instance()
	card_preview.name = "card_preview"
	card_preview.rect_position = Vector2(170, 130)
	card_preview.rect_scale = Vector2(0.95, 0.95)
	card_preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(card_preview)

	#Title
	var title = Label.new()
	title.name = "title"
	title.add_font_override("font", make_font(44, 3))
	title.add_color_override("font_color_shadow", Color(0, 0, 0, 1))
	title.add_constant_override("shadow_offset_x", 3)
	title.add_constant_override("shadow_offset_y", 3)
	title.align = Label.ALIGN_CENTER
	title.rect_position = Vector2(560, 170)
	title.rect_size = Vector2(620, 60)
	title.text = GameLanguage.duel_scene.guardian_star_title[PlayerData.game_language]
	add_child(title)

	#Two round buttons, one for each star, with the star name under it
	for i in range(2):
		var button = Button.new()
		button.name = "star_option_" + String(i)
		button.flat = true
		button.focus_mode = Control.FOCUS_NONE
		button.enabled_focus_mode = Control.FOCUS_NONE
		button.rect_size = BUTTON_SIZE
		button.rect_pivot_offset = BUTTON_SIZE / 2
		button.rect_position = Vector2(680 + i * 250, 290)
		add_child(button)

		var shadow = TextureRect.new()
		shadow.name = "shadow"
		shadow.texture = load("res://_resources/guardian_stars/badge_bg.png")
		shadow.modulate = Color(0, 0, 0, 1)
		shadow.show_behind_parent = true
		shadow.rect_position = Vector2(8, 6)
		shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(shadow)

		var badge = TextureRect.new()
		badge.name = "badge"
		badge.texture = load("res://_resources/guardian_stars/badge_bg.png")
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(badge)

		var star_icon = TextureRect.new()
		star_icon.name = "star_icon"
		star_icon.expand = true
		star_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		star_icon.rect_position = Vector2(19, 17)
		star_icon.rect_size = Vector2(80, 80)
		star_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(star_icon)

		var star_name = Label.new()
		star_name.name = "star_name"
		star_name.add_font_override("font", make_font(36, 3))
		star_name.add_color_override("font_color_shadow", Color(0, 0, 0, 1))
		star_name.add_constant_override("shadow_offset_x", 3)
		star_name.add_constant_override("shadow_offset_y", 3)
		star_name.align = Label.ALIGN_CENTER
		star_name.rect_position = Vector2(-60, BUTTON_SIZE.y + 12)
		star_name.rect_size = Vector2(BUTTON_SIZE.x + 120, 50)
		star_name.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(star_name)

		button.connect("button_up", self, "_on_star_option_button_up", [i])
		button.connect("mouse_entered", self, "_on_star_option_mouse_entered", [button])
		button.connect("mouse_exited", self, "_on_star_option_mouse_exited", [button])
		option_buttons.append(button)

func make_font(size : int, outline : int) -> DynamicFont:
	var font = DynamicFont.new()
	font.font_data = load(FONT_PATH)
	font.size = size
	font.outline_size = outline
	font.outline_color = Color(0, 0, 0, 1)
	font.use_filter = true
	return font

#-------------------------------------------------------------------------------
func open_menu(card_id : String, card_flags : Dictionary):
	option_stars = GuardianStars.get_card_stars(card_id)

	var card_preview = $card_preview
	card_preview.this_card_flags = card_flags.duplicate()
	card_preview.this_card_flags.is_facedown = false #the player always sees its own card here
	card_preview.update_card_information(card_id)

	for i in range(option_buttons.size()):
		var button = option_buttons[i]
		button.rect_scale = Vector2(1, 1)
		button.get_node("star_icon").texture = GuardianStars.get_star_icon(option_stars[i])
		button.get_node("star_name").text = GuardianStars.get_star_name(option_stars[i])

	is_open = true
	modulate = Color(1, 1, 1, 0)
	show()
	menu_tween.interpolate_property(self, "modulate", Color(1, 1, 1, 0), Color(1, 1, 1, 1), 0.15, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
	menu_tween.start()

func _on_star_option_button_up(option_index : int):
	if not is_open:
		return
	is_open = false
	SoundControl.play_sound("poc_decide")

	menu_tween.interpolate_property(self, "modulate", Color(1, 1, 1, 1), Color(1, 1, 1, 0), 0.15, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
	menu_tween.start()
	yield(menu_tween, "tween_all_completed")
	hide()

	emit_signal("star_chosen", option_stars[option_index])

#Same hover effect as the summon buttons
func _on_star_option_mouse_entered(button : Button):
	SoundControl.play_sound("poc_cursor")
	menu_tween.interpolate_property(button, "rect_scale", button.rect_scale, Vector2(1.2, 1.2), 0.1, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
	menu_tween.start()

func _on_star_option_mouse_exited(button : Button):
	menu_tween.interpolate_property(button, "rect_scale", button.rect_scale, Vector2(1, 1), 0.1, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
	menu_tween.start()
