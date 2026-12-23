extends Node2D

#Every duelist was beaten with an S rank while the modifiers were on (see modifiers.gd)

const DraftUI = preload("res://_scripts/draft_ui.gd")

func _ready():
	$scene_transitioner.entering_this_scene()
	Modifiers.finish_run() #turns the modifiers off, and gives every card if it was insanity
	var run : Dictionary = Modifiers.last_run
	
	var bg = TextureRect.new()
	bg.texture = load("res://_resources/tournament/bg_stadium_blur.png")
	bg.expand = true
	bg.rect_size = Vector2(1280, 720)
	$ui.add_child(bg)
	var darken = ColorRect.new()
	darken.color = Color(0.12, 0.0, 0.0, 0.6) if run.insanity else Color(0, 0, 0, 0.5)
	darken.rect_size = Vector2(1280, 720)
	$ui.add_child(darken)
	
	add_text(Modifiers.text("complete"), 110, 84, DraftUI.GOLD, true)
	add_text(Modifiers.text("complete_text") % Modifiers.npc_names().size(), 250, 24, Color(1, 1, 1))
	add_text(PoolStringArray(run.modifiers).join("   +   "), 300, 30, Color(1, 0.3, 0.2) if run.insanity else DraftUI.GOLD)
	if run.insanity:
		var prize = add_text(Modifiers.text("insanity_prize"), 372, 26, Color(1, 1, 1))
		prize.rect_position.x = 190
		DraftUI.make_wrapping(prize, Vector2(900, 100))
	elif int(run.reward) > 0:
		add_text(Modifiers.text("reward_earned") % int(run.reward), 372, 26, Color(1, 1, 1))
		add_text(Modifiers.text("reward_earned_2"), 412, 18, Color(0.85, 0.85, 0.85))
	add_text(Modifiers.text("complete_off"), 500, 18, Color(0.85, 0.85, 0.85))
	
	var button = DraftUI.button(Modifiers.text("reward_choose" if Modifiers.reward_picks_left() > 0 else "main_menu"), Vector2(360, 64), 30)
	button.name = "continue"
	button.rect_position = Vector2(460, 570)
	button.connect("pressed", self, "_on_continue_pressed", [button])
	$ui.add_child(button)

func add_text(text : String, y : float, size : int, color : Color, title : bool = false) -> Label:
	var label = DraftUI.label(text, size, title, color)
	label.align = Label.ALIGN_CENTER
	label.rect_position = Vector2(0, y)
	label.rect_size = Vector2(1280, size + 10)
	$ui.add_child(label)
	return label

func _on_continue_pressed(button : Button):
	button.disabled = true
	SoundControl.play_sound("poc_decide")
	$scene_transitioner.scene_transition("modifier_reward" if Modifiers.reward_picks_left() > 0 else "main_menu")
