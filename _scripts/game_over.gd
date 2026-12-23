extends Node2D

# Called when the node enters the scene tree for the first time.
func _ready():
	#Animate the transition when starting this scene
	$scene_transitioner.entering_this_scene()
	
	#Reload all "zeroed" stuff into playerdata
	reset_player_data_to_empty_status()
	
	$timer.start(9.5); yield($timer, "timeout")
	
	SoundControl.play_sound("lohweo_main_menu", "music")
	$scene_transitioner.scene_transition("main_menu")


func reset_player_data_to_empty_status():
	PlayerData.reset_to_new_game()
	
	#Dialogic variables, how I hate this piece of shit addon
	Dialogic.set_variable('act2_tea', 'false')
	Dialogic.set_variable('act2_tristan', 'false')
	Dialogic.set_variable('act2_bakura', 'false')
	Dialogic.set_variable('act2_duke', 'false')
	Dialogic.set_variable('act2_grandpa', 'false')
