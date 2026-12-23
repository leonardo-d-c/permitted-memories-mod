extends Node2D

#The player ran out of wins against a duelist without getting an S rank (see modifiers.gd).
#There is no reward, and the challenge starts again with the same modifiers. With permadeath or insanity
#it's a death instead (permadeath_screen.gd).

const DraftUI = preload("res://_scripts/draft_ui.gd")

func _ready():
	$scene_transitioner.entering_this_scene()
	var npc_name : String = Modifiers.fail_run()
	var run : Dictionary = Modifiers.last_run
	
	var bg = TextureRect.new()
	bg.texture = load("res://_resources/game_over/background.png")
	bg.expand = true
	bg.rect_size = Vector2(1280, 720)
	bg.modulate = Color(0.3, 0.35, 0.45)
	$ui.add_child(bg)
	
	add_text(Modifiers.text("failed"), 120, 84, Color(1, 0.55, 0.35), true)
	add_text(Modifiers.text("failed_text") % [run.win_limit, Modifiers.npc_display_name(npc_name)], 260, 24, Color(1, 1, 1))
	add_text(PoolStringArray(run.modifiers).join("   +   "), 330, 22, DraftUI.GOLD)
	add_text(Modifiers.text("run_summary") % [int(run.s_ranks), Modifiers.npc_names().size(), int(run.wins)], 370, 20, Color(0.85, 0.85, 0.85))
	add_text(Modifiers.text("failed_off"), 450, 18, Color(0.85, 0.85, 0.85))
	
	var button = DraftUI.button(Modifiers.text("main_menu"), Vector2(360, 64), 30)
	button.name = "main_menu"
	button.rect_position = Vector2(460, 560)
	button.connect("pressed", self, "_on_main_menu_pressed", [button])
	$ui.add_child(button)

func add_text(text : String, y : float, size : int, color : Color, title : bool = false):
	var label = DraftUI.label(text, size, title, color)
	label.align = Label.ALIGN_CENTER
	label.rect_position = Vector2(0, y)
	label.rect_size = Vector2(1280, size + 10)
	$ui.add_child(label)

func _on_main_menu_pressed(button : Button):
	button.disabled = true
	SoundControl.play_sound("poc_decide")
	$scene_transitioner.scene_transition("main_menu")
