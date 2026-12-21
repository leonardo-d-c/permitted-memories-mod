extends Node2D

#When each part of the intro starts, in seconds. Click anywhere to skip.
const RENDERS_START = 0.2
const LOGO_START = 1.1
const LOGO_IMPACT = 1.45
const CREDITS_START = 2.2
const GODOT_START = 2.8
const INTRO_END = 6.0

const INVISIBLE = Color(1,1,1,0)
const VISIBLE = Color(1,1,1,1)

var leaving = false

func _ready():
	SoundControl.play_sound("lohweo_game_over", "music")
	
	#Initial status of stuff
	for node in [$render_left, $render_right, $logo, $logo_glow, $dust, $original_version, $canal, $godot]:
		node.modulate = INVISIBLE
	
	#RENDERS SLIDE IN FROM THE SIDES, then keep drifting slowly until the end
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
	
	#MADE USING GODOT
	fade_in($godot, 0.7, GODOT_START)
	
	#Fade out into game main menu
	$tween.interpolate_callback(self, INTRO_END, "go_to_main_menu")
	$tween.start()

func slide_render_in(render, offset, drift):
	var final_pos = render.position
	var slide_time = 0.9
	fade_in(render, slide_time, RENDERS_START)
	$tween.interpolate_property(render, "position", final_pos + offset, final_pos, slide_time, Tween.TRANS_CUBIC, Tween.EASE_OUT, RENDERS_START)
	$tween.interpolate_property(render, "position", final_pos, final_pos + drift, INTRO_END - RENDERS_START - slide_time, Tween.TRANS_SINE, Tween.EASE_IN_OUT, RENDERS_START + slide_time)

func fade_in(node, duration, delay):
	$tween.interpolate_property(node, "modulate", INVISIBLE, VISIBLE, duration, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT, delay)

func play_sfx(sound_name):
	#Stay quiet if the player already skipped
	if not leaving:
		SoundControl.play_sound(sound_name, "sfx")

func go_to_main_menu():
	if not leaving:
		leaving = true
		$scene_transitioner.scene_transition("main_menu")

func _on_SKIP_button_up():
	go_to_main_menu()
