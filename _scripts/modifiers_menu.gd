extends Node2D

#Menu to turn the game modifiers on and off. The rules and the progress are in modifiers.gd (autoload Modifiers).

const DraftUI = preload("res://_scripts/draft_ui.gd")
const SELECTED_TINT = Color(1.5, 1.15, 0.35)
const RED_TINT = Color(1.35, 0.22, 0.16)
const WARNING_COLOR = Color(1, 0.5, 0.4)

onready var ui : Control = $ui
var content : Control #everything that changes with the modifiers, rebuilt after each change

#Change waiting for the player's confirmation
var pending_key : String = ""
var pending_value = null

func _ready():
	$scene_transitioner.entering_this_scene()
	build_background()
	rebuild()

#---------------------------------------------------------------------------------------------------
func build_background():
	var bg = TextureRect.new()
	bg.texture = load("res://_resources/tournament/bg_stadium_blur.png")
	bg.expand = true
	bg.rect_size = Vector2(1280, 720)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(bg)
	var darken = ColorRect.new()
	darken.color = Color(0, 0, 0, 0.55)
	darken.rect_size = Vector2(1280, 720)
	darken.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(darken)
	
	var top_box = TextureRect.new()
	top_box.texture = load("res://_resources/scene_duel/top_info_box.png")
	top_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(top_box)
	var title = DraftUI.label(Modifiers.text("title"), 46)
	title.get_font("font").outline_size = 2
	title.get_font("font").outline_color = Color(0, 0, 0)
	title.align = Label.ALIGN_CENTER
	title.valign = Label.VALIGN_CENTER
	title.rect_position = Vector2(0, -12)
	title.rect_size = Vector2(1280, 64)
	ui.add_child(title)
	
	var back_button = Button.new()
	back_button.icon = load("res://_resources/scene_deck_building/back_button.png")
	back_button.flat = true
	back_button.focus_mode = Control.FOCUS_NONE
	back_button.rect_position = Vector2(2, 2)
	back_button.connect("pressed", self, "_on_back_pressed")
	ui.add_child(back_button)

func rebuild():
	if content != null:
		content.queue_free()
	content = Control.new()
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.rect_size = Vector2(1280, 720)
	ui.add_child(content)
	
	add_row(54, "permadeath", [true])
	add_row(142, "win_limit", Modifiers.WIN_LIMITS)
	add_row(230, "atk_limit", Modifiers.ATK_LIMITS)
	add_row(318, "no_fusion", [true])
	add_insanity(494) #the flames go 74 pixels above the button
	
	var goal = Modifiers.text("goal") % Modifiers.npc_names().size()
	if Modifiers.any_active():
		goal += "  " + Modifiers.text("s_ranks") + ": " + String(Modifiers.s_rank_count()) + "/" + String(Modifiers.npc_names().size())
	add_centered_text(goal, 676, 16, DraftUI.GOLD)
	if Modifiers.total_reward() > 0:
		add_centered_text(Modifiers.text("reward_total") % Modifiers.total_reward(), 650, 18, DraftUI.GOLD)

func add_centered_text(text : String, y : float, size : int, color : Color):
	var label = DraftUI.label(text, size, false, color)
	label.align = Label.ALIGN_CENTER
	label.rect_position = Vector2(0, y)
	label.rect_size = Vector2(1280, 26)
	content.add_child(label)

#One modifier: name and description on the left, one button per option on the right
func add_row(y : float, key : String, options : Array):
	var row = DraftUI.panel(Rect2(60, y, 1160, 84))
	content.add_child(row)
	
	var blocked_by_insanity = Modifiers.is_on("insanity")
	var locked = key == "permadeath" and Modifiers.is_on("permadeath") #only death turns it off
	
	var name_label = DraftUI.label(Modifiers.text(key), 26, false, DraftUI.GOLD if Modifiers.is_on(key) else Color(1, 1, 1))
	name_label.rect_position = Vector2(20, 6)
	row.add_child(name_label)
	var description = DraftUI.label(Modifiers.text(key + "_text"), 15, false, Color(0.85, 0.85, 0.85))
	description.rect_position = Vector2(20, 40)
	row.add_child(description)
	DraftUI.make_wrapping(description, Vector2(650, 40))
	if locked:
		description.text = Modifiers.text("locked")
		description.add_color_override("font_color", WARNING_COLOR)
	elif key == "permadeath":
		var warning = DraftUI.label(Modifiers.text("no_turning_off"), 15, false, WARNING_COLOR)
		warning.rect_position = Vector2(20, 59)
		row.add_child(warning)
	
	var button_size = Vector2(130, 46) if options.size() > 1 else Vector2(200, 46)
	var x = 1160 - 20 - options.size() * (button_size.x + 12) + 12
	for option in options:
		var is_selected = Modifiers.is_on(key) and (typeof(option) == TYPE_BOOL or int(Modifiers.get_value(key, 0)) == option)
		var button_text = String(option)
		if typeof(option) == TYPE_BOOL:
			button_text = Modifiers.text("on" if is_selected else "off")
		var button = DraftUI.button(button_text, button_size, 24)
		button.name = key + "_" + String(option)
		button.rect_position = Vector2(x, 8)
		
		var cards = Modifiers.reward_for(key, option)
		var reward = DraftUI.label(Modifiers.text("reward_one" if cards == 1 else "reward_many") % cards, 14, false, DraftUI.GOLD)
		reward.align = Label.ALIGN_CENTER
		reward.rect_position = Vector2(x, 60)
		reward.rect_size = Vector2(button_size.x, 18)
		row.add_child(reward)
		
		x += button_size.x + 12
		if is_selected:
			for state in ["normal", "hover"]:
				button.add_stylebox_override(state, DraftUI.menu_button_style(SELECTED_TINT))
			if locked:
				button.add_stylebox_override("disabled", DraftUI.menu_button_style(SELECTED_TINT * Color(0.45, 0.45, 0.45)))
		button.disabled = blocked_by_insanity or locked
		#Clicking the option that is already on turns it off
		var new_value = option
		if is_selected:
			new_value = false if typeof(option) == TYPE_BOOL else 0
		button.connect("pressed", self, "_on_option_pressed", [key, new_value])
		row.add_child(button)

func add_insanity(y : float):
	var is_on = Modifiers.is_on("insanity")
	var available = not Modifiers.any_active()
	
	var button = DraftUI.button("", Vector2(760, 92), 40)
	button.name = "insanity"
	button.rect_position = Vector2(260, y)
	button.add_stylebox_override("normal", DraftUI.menu_button_style(RED_TINT))
	button.add_stylebox_override("hover", DraftUI.menu_button_style(RED_TINT * Color(1.3, 1.3, 1.3)))
	button.add_stylebox_override("pressed", DraftUI.menu_button_style(RED_TINT * Color(0.8, 0.8, 0.8)))
	button.add_stylebox_override("disabled", DraftUI.menu_button_style(RED_TINT * (Color(0.7, 0.7, 0.7) if is_on else Color(0.35, 0.5, 0.5))))
	button.disabled = not available
	button.connect("pressed", self, "_on_option_pressed", ["insanity", true])
	content.add_child(button)
	
	#Transparent flames over the button, out when it can't be chosen
	if available or is_on:
		var flames = ColorRect.new()
		flames.name = "flames"
		flames.rect_position = Vector2(-30, -74)
		flames.rect_size = Vector2(820, 166)
		flames.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var material = ShaderMaterial.new()
		material.shader = Shader.new()
		material.shader.code = FLAMES_SHADER
		flames.material = material
		button.add_child(flames)
	
	var name_label = DraftUI.label(Modifiers.text("insanity").to_upper(), 42)
	name_label.align = Label.ALIGN_CENTER
	name_label.rect_position = Vector2(0, 6)
	name_label.rect_size = Vector2(760, 50)
	name_label.get_font("font").outline_size = 3
	name_label.get_font("font").outline_color = Color(0, 0, 0)
	button.add_child(name_label)
	var description = DraftUI.label(Modifiers.text("insanity_text"), 18, false, Color(1, 0.9, 0.75))
	description.align = Label.ALIGN_CENTER
	description.rect_position = Vector2(0, 58)
	description.rect_size = Vector2(760, 26)
	description.get_font("font").outline_size = 2
	description.get_font("font").outline_color = Color(0, 0, 0)
	button.add_child(description)
	
	if is_on:
		add_centered_text(Modifiers.text("locked_all"), y + 100, 18, WARNING_COLOR)
	else:
		add_centered_text(Modifiers.text("no_turning_off"), y + 98, 18, WARNING_COLOR)
		var alone = Modifiers.text("insanity_alone")
		if Modifiers.any_active() and not Modifiers.is_on("permadeath"):
			alone += " " + Modifiers.text("insanity_turn_off")
		add_centered_text(alone, y + 124, 16, Color(0.85, 0.85, 0.85))

#Fire made of moving noise, denser and brighter at the bottom. Fades out at the sides and at the top.
const FLAMES_SHADER = """
shader_type canvas_item;
render_mode blend_add;

float hash(vec2 p) {
	p = mod(p, 289.0);
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}
float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
float fbm(vec2 p) {
	return noise(p) * 0.5 + noise(p * 2.1) * 0.3 + noise(p * 4.3) * 0.2;
}
void fragment() {
	vec2 p = vec2(UV.x * 13.0, UV.y * 2.8 + TIME * 1.7);
	p.x += (noise(vec2(UV.x * 6.0, UV.y * 3.0 + TIME * 1.1)) - 0.5) * 1.3;
	float height = 1.0 - UV.y;
	float sides = smoothstep(0.0, 0.08, UV.x) * smoothstep(1.0, 0.92, UV.x);
	float fire = fbm(p) * 1.55 * sides - height * 0.95;
	float flame = smoothstep(0.02, 0.4, fire);
	vec3 color = mix(vec3(0.85, 0.08, 0.0), vec3(1.0, 0.5, 0.05), smoothstep(0.1, 0.45, fire));
	color = mix(color, vec3(1.0, 0.85, 0.35), smoothstep(0.45, 0.85, fire));
	COLOR = vec4(color, flame * 0.8);
}
"""

#---------------------------------------------------------------------------------------------------
func _on_option_pressed(key : String, value):
	SoundControl.play_sound("poc_decide")
	pending_key = key
	pending_value = value
	
	if key in ["permadeath", "insanity"]:
		var _popup = DraftUI.confirm_popup(ui, Modifiers.text("start_warning") % Modifiers.text(key), Modifiers.text("start"), Modifiers.text("cancel"), self, "_on_start_confirmed", 120)
	elif Modifiers.has_progress():
		var _popup = DraftUI.confirm_popup(ui, Modifiers.text("change_warning") % [Modifiers.s_rank_count(), Modifiers.npc_names().size()], Modifiers.text("change"), Modifiers.text("cancel"), self, "_on_change_confirmed")
	else:
		_on_change_confirmed()

func _on_change_confirmed():
	Modifiers.set_modifier(pending_key, pending_value)
	rebuild()

func _on_start_confirmed():
	SoundControl.play_sound("poc_decide")
	var started = Modifiers.start_hardcore(pending_key)
	rebuild()
	if not started:
		add_centered_text(Modifiers.text("backup_failed"), 648, 18, WARNING_COLOR)

func _on_back_pressed():
	SoundControl.play_sound("poc_decide")
	$scene_transitioner.scene_transition("main_menu")
