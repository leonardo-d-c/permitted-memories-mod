extends Node2D

#When each part of the intro starts, in seconds
const RENDERS_START = 0.2
const LOGO_START = 1.1
const LOGO_IMPACT = 1.45
const CREDITS_START = 2.2
const GODOT_START = 2.8
#From here on, a click anywhere goes to the main menu. Clicks before it do nothing
const TOUCH_START = 3.9

const INVISIBLE = Color(1,1,1,0)
const VISIBLE = Color(1,1,1,1)

var can_start = false

func _ready():
	#Only the window title, set in the first scene. Changing the project name would move the save folder
	OS.set_window_title("Permitted Memories Mod v3")
	
	SoundControl.play_sound("lohweo_game_over", "music")
	
	#Initial status of stuff
	for node in [$render_left, $render_right, $logo, $logo_glow, $dust, $original_version, $canal, $modded_by, $godot, $touch_to_start]:
		node.modulate = INVISIBLE
	
	#RENDERS SLIDE IN FROM THE SIDES, then keep drifting slowly back and forth
	slide_render_in($render_left, Vector2(-160, 0), Vector2(14, 0))
	slide_render_in($render_right, Vector2(160, 0), Vector2(-14, 0))
	fade_in($dust, 1.5, RENDERS_START)
	
	#LOGO DROPS IN, flashing white when it lands
	var logo_scale = $logo.scale
	var fall_time = LOGO_IMPACT - LOGO_START
	$tween.interpolate_callback(self, LOGO_START, "play_sfx", "logo")
	fade_in($logo, fall_time, LOGO_START)
	$tween.interpolate_property($logo, "scale", logo_scale * 2.2, logo_scale, fall_time, Tween.TRANS_QUAD, Tween.EASE_IN, LOGO_START)
	$logo.material.set_shader_param("flash", 1.0)
	$tween.interpolate_property($logo.material, "shader_param/flash", 1.0, 0.0, 0.7, Tween.TRANS_QUAD, Tween.EASE_OUT, LOGO_IMPACT)
	$tween.interpolate_property($logo_glow, "modulate", Color(1,1,1,0.7), INVISIBLE, 0.8, Tween.TRANS_QUAD, Tween.EASE_OUT, LOGO_IMPACT)
	$tween.interpolate_property($logo_glow, "scale", logo_scale, logo_scale * 1.35, 0.8, Tween.TRANS_QUAD, Tween.EASE_OUT, LOGO_IMPACT)
	$tween.interpolate_property($logo.material, "shader_param/shine", -0.3, 1.6, 1.1, Tween.TRANS_SINE, Tween.EASE_IN_OUT, GODOT_START)
	
	#CREDITS TO THE ORIGINAL AUTHOR
	$tween.interpolate_callback(self, CREDITS_START, "play_sfx", "shout_out")
	fade_in($original_version, 0.7, CREDITS_START)
	fade_in($canal, 0.7, CREDITS_START + 0.3)
	fade_in($modded_by, 0.7, CREDITS_START + 0.3)
	
	#MADE USING GODOT
	fade_in($godot, 0.7, GODOT_START)
	
	#TOUCH TO START
	$tween.interpolate_callback(self, TOUCH_START, "wait_for_touch")
	$tween.start()

func slide_render_in(render, offset, drift):
	var final_pos = render.position
	var slide_time = 0.9
	fade_in(render, slide_time, RENDERS_START)
	$tween.interpolate_property(render, "position", final_pos + offset, final_pos, slide_time, Tween.TRANS_CUBIC, Tween.EASE_OUT, RENDERS_START)
	$tween.interpolate_callback(self, RENDERS_START + slide_time, "drift_render", render, final_pos, final_pos + drift)

func drift_render(render, from, to):
	var drift_tween = create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	drift_tween.tween_property(render, "position", to, 5.0)
	drift_tween.tween_property(render, "position", from, 5.0)

func fade_in(node, duration, delay):
	$tween.interpolate_property(node, "modulate", INVISIBLE, VISIBLE, duration, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT, delay)

func play_sfx(sound_name):
	SoundControl.play_sound(sound_name, "sfx")

func wait_for_touch():
	can_start = true
	#The text blinks softly until the player clicks
	var blink_tween = create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	blink_tween.tween_property($touch_to_start, "modulate", VISIBLE, 0.8)
	blink_tween.tween_property($touch_to_start, "modulate", Color(1,1,1,0.25), 0.8)

func _on_touch_area_button_up():
	if can_start:
		can_start = false
		$scene_transitioner.scene_transition("main_menu")
