extends Node2D

#The player lost a duel with permadeath or insanity on, or ran out of wins against a duelist without an S rank. The save file was already deleted by
#Modifiers.die(), here everything in memory goes back to a new game, without closing it.

const DraftUI = preload("res://_scripts/draft_ui.gd")

func _ready():
	$scene_transitioner.entering_this_scene()
	var run : Dictionary = Modifiers.last_run
	PlayerData.reset_to_new_game()
	Modifiers.player_is_dead = false
	
	var bg = TextureRect.new()
	bg.texture = load("res://_resources/game_over/background.png")
	bg.expand = true
	bg.rect_size = Vector2(1280, 720)
	bg.modulate = Color(0.45, 0.08, 0.06)
	$ui.add_child(bg)
	var aura = TextureRect.new()
	aura.texture = load("res://_resources/tournament/dark_aura.png")
	aura.expand = true
	aura.rect_size = Vector2(1280, 720)
	$ui.add_child(aura)
	
	add_text(Modifiers.text("died").to_upper(), 130, 110, Color(0.95, 0.12, 0.08), true)
	add_text(Modifiers.text("died_text"), 290, 26, Color(1, 1, 1))
	if run.get("out_of_wins", false):
		add_text(Modifiers.text("failed_text") % [run.win_limit, Modifiers.npc_display_name(run.killer)], 370, 24, Color(1, 0.55, 0.45))
	elif run.get("killer", "") != "":
		add_text(Modifiers.text("killed_by") % Modifiers.npc_display_name(run.killer), 370, 24, Color(1, 0.55, 0.45))
	add_text(PoolStringArray(run.get("modifiers", [])).join("   +   "), 412, 20, DraftUI.GOLD)
	add_text(Modifiers.text("run_summary") % [int(run.get("s_ranks", 0)), Modifiers.npc_names().size(), int(run.get("wins", 0))], 450, 20, Color(0.85, 0.85, 0.85))
	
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
