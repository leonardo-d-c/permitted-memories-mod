extends Node2D

onready var npc_decks_gd_script = preload("res://_scripts/npc_decks.gd")
onready var npc_decks_gd = npc_decks_gd_script.new()
var exiting_reward = false #prevent multiple clicking


#These are passed by the Duel Logic
var duel_winner : String

var duel_deck_count :int #= 33
var duel_fusion_count :int #= 22
var duel_effect_count : int #= 22
var duel_spelltrap_count : int #= 5
var defeated_duelist : String #= PlayerData.going_to_duel
var last_rewards_variant : Array = ["", "", ""] #variant of each of the 3 rewards: "", "alt" (alternate) or "of" (overframe / Mega Rare), see alt_cards.gd
var horakhty_condition = false

var final_turn_count : int
var final_player_LP : int
var final_field_atk : int


func start_reward_scene():
	#Reset game speed in case the psycopath of a player speed it up. Ah essa geração tik tok viu...
	Engine.set_time_scale(1.0)
	
	get_node("../game_logic").GAME_PHASE = "duel_reward"
	
	#Animate the transition when starting this scene
	SoundControl.bgm_fadeout(true) #true for longer fadeout
	#Properly load the text in the correct language
	$user_interface/top_info_box/window_title.text = GameLanguage.reward_scene.scene_title[PlayerData.game_language]
	$BIG_LETTERS/YOU.text = GameLanguage.reward_scene.you[PlayerData.game_language]
	$duel_info/title.text = GameLanguage.reward_scene.duel_info[PlayerData.game_language]
	
	#Show the YOU WIN/LOSE first
	show_big_letters()
	#Hold a little before starting the reward bgm
	$final_timer.start(0.5); yield($final_timer, "timeout")
	
	#Play the correct BGM intro
	var sound_name = ""
	match duel_winner:
		"player":
			sound_name = "lohweo_duel_win"
		_:
			sound_name = "lohweo_duel_lose"
	SoundControl.play_sound(sound_name, "music")
	
	#Show facedown for reward cards
	$cards_reward/HBoxContainer/reward_1/card_design/card_back.show()
	$cards_reward/HBoxContainer/reward_2/card_design/card_back.show()
	$cards_reward/HBoxContainer/reward_3/card_design/card_back.show()
	
	#Initialize stuff on 'card_info_box' hidden
	$user_interface/card_info_box/card_name.hide()
	$user_interface/card_info_box/atk_def.hide()
	$user_interface/card_info_box/extra_icons.hide()
	$user_interface/card_info_box/card_text.hide()
	
	#Initial state of things
	$duel_info/deck_used.text = "00"
	$duel_info/fusion_used.text = "00"
	$duel_info/effects_used.text = "00"
	$duel_info/spelltrap_used.text = "00"
	$rank_info.hide()
	$starchip_reward.hide()
	
	#Draft Mode: record the result right away (and save it), so closing the game now can't undo it.
	#Draft duels give no cards or Starchips, the drafted deck is the only reward (see draft_mode.gd)
	if DraftMode.is_draft_return():
		DraftMode.record_duel_result(duel_winner == "player")
		$cards_reward.hide()
		show_draft_progress()
	
	#If it's free duel, increment the Win and Lose count
	if PlayerData.scene_to_return_after_duel == "free_duel":
		var win_or_lose = "W"
		if duel_winner != "player":
			win_or_lose = "L"
		
		if PlayerData.recorded_duels.keys().has(PlayerData.going_to_duel):
			PlayerData.recorded_duels[PlayerData.going_to_duel][win_or_lose] += 1
		else:
			PlayerData.recorded_duels[PlayerData.going_to_duel] = {"W":0, "L":0}
			PlayerData.recorded_duels[PlayerData.going_to_duel][win_or_lose] = 1
	
	#Game modifiers: S ranks, win limit and permadeath (see modifiers.gd). Also right away, so closing the game can't undo it
	Modifiers.record_duel_result(duel_winner == "player", get_duel_rank() if duel_winner == "player" else "", PlayerData.going_to_duel)
	
	#If it's campaign mode, store all duel results so Dialogic can do the proper checks. And yes, the "true" here has to be a String. I hate dialogic.
	#if PlayerData.scene_to_return_after_duel == "game_dialog" and duel_winner == "player":
		#var make_dialogic_var_name = "campaign_defeat_" + PlayerData.going_to_duel.to_upper()
		#Dialogic.set_variable(make_dialogic_var_name, "true")
		#PlayerData.recorded_campaign_defeats.append(make_dialogic_var_name)

#Draft Mode: in place of the reward cards, show how far the player is in the draft tournament
func show_draft_progress():
	var DraftUI = load("res://_scripts/draft_ui.gd")
	var s = DraftMode.session()
	var text = DraftMode.text("tournament_title") + "\n" + String(int(s.get("opponent_index", 0))) + "/" + String(DraftMode.opponent_count()) + " " + DraftMode.text("defeated").to_lower()
	var progress_label = DraftUI.label(text, 44, true, DraftUI.GOLD)
	progress_label.name = "draft_progress"
	progress_label.align = Label.ALIGN_CENTER
	progress_label.valign = Label.VALIGN_CENTER
	progress_label.rect_position = Vector2(240, 200)
	progress_label.rect_size = Vector2(1000, 200)
	add_child(progress_label)

####################################################################################################
func auto_save():
	#If the "Auto-Save" option is enabled, check for the conditions where it can happen
	#print("Game Autosave is: ", PlayerData.game_autosave)
	
	if PlayerData.game_autosave == true or Modifiers.is_hardcore(): #permadeath runs are always saved
		#After all free Duels, Wins or Losses, auto-save
		if PlayerData.scene_to_return_after_duel == "free_duel":
			$save_load_logic.save_game()
		
		#print("Game auto-saved")

####################################################################################################
# CALCULATE REWARDS FUNCTIONS
####################################################################################################
func get_duel_rank():
	var rank_letter_colors = {
		#"rank" : ["font_color", "font_color_shadow"]
		"S+" : ["e6c95d", "c49320"], #dourado
		"S" : ["e6c95d", "c49320"], #dourado
		"A" : ["ff3434", "840b33"], #vermelho
		"B" : ["b427d6", "540b86"], #roxo
		"C" : ["2a7ade", "0b2286"], #azul
		"D" : ["31c437", "08743c"], #verde
		"F" : ["b8b8b8", "4f4f4f"], #cinza
	}
	
	var final_duel_score : int = 0 #Debug value is 100, for release is 0
	
	#For deck count
	if duel_deck_count >= 32: final_duel_score += 4
	elif duel_deck_count >= 27: final_duel_score += 3
	elif duel_deck_count >= 16: final_duel_score += 2
	elif duel_deck_count >= 3: final_duel_score += 1
	else: final_duel_score += 3
	
	#For fusion count, the more the better
	if duel_fusion_count >= 11: final_duel_score += 4
	elif duel_fusion_count >= 8: final_duel_score += 3
	elif duel_fusion_count >= 4: final_duel_score += 2
	else: final_duel_score += 1
	
	#For effect count, the more the better
	if duel_effect_count >= 9: final_duel_score += 4
	elif duel_effect_count >= 6: final_duel_score += 3
	elif duel_effect_count >= 3: final_duel_score += 2
	else: final_duel_score += 1
	
	#For spelltrap count, the more the better
	if duel_spelltrap_count >= 9: final_duel_score += 4
	elif duel_spelltrap_count >= 6: final_duel_score += 3
	elif duel_spelltrap_count >= 3: final_duel_score += 2
	else: final_duel_score += 1
	
	#Extra points
	if final_turn_count <= 2: final_duel_score += 4
	elif final_turn_count <= 4: final_duel_score += 3
	elif final_turn_count <= 6: final_duel_score += 2
	elif final_turn_count >= 7: final_duel_score += 1
	if final_turn_count >= 33: final_duel_score += 2
	
	if final_player_LP >= 8000: final_duel_score += 3
	elif final_player_LP >= 6000: final_duel_score += 2
	elif final_player_LP >= 4000: final_duel_score += 1
	if final_player_LP < 1000: final_duel_score += 2
	
	if final_field_atk > 9000: final_duel_score += 4
	elif final_field_atk >= 5500: final_duel_score += 3
	elif final_field_atk >= 4500: final_duel_score += 2
	
	#Get a letter from the score
	var final_rank_letter : String = ""
	if final_duel_score <= 4: final_rank_letter = "F"
	elif final_duel_score <= 6: final_rank_letter = "D"
	elif final_duel_score <= 9: final_rank_letter = "C"
	elif final_duel_score <= 12: final_rank_letter = "B"
	elif final_duel_score <= 15: final_rank_letter = "A"
	else: final_rank_letter = "S"
	
	if horakhty_condition:
		final_rank_letter = "S+"
	
	#Update it visually
	$rank_info/rank_letter.text = final_rank_letter
	$rank_info/rank_letter.add_color_override("font_color", rank_letter_colors[final_rank_letter][0])
	$rank_info/rank_letter.add_color_override("font_color_shadow", rank_letter_colors[final_rank_letter][1])
	
	return final_rank_letter

func get_starchips_reward():
	var final_stars : int
	match $rank_info/rank_letter.text:
		"S+": final_stars = 25
		"S": final_stars = 10
		"A": final_stars = 5
		"B": final_stars = 4
		"C": final_stars = 3
		"D": final_stars = 2
		"E": final_stars = 1
		"F": final_stars = 1
	
	$starchip_reward/number.text = String(final_stars)
	return final_stars

func get_card_rewards():
	#S: GCR, RS, RSU
	#A: GC, CR, RS
	#B: GC, CR, CR
	#C,D: GC, GCR, CR
	#E,F: GC, GC, C
	var npc_card_pool = npc_decks_gd.list_of_decks[defeated_duelist] #GAME_LOGIC.get_node("enemy_logic/npc_decks_gd").list_of_decks[PlayerData.going_to_duel]
	
	#Get the first card Reward
	var reward_1 : String #card_id
	var pool_for_reward_1 : Array = []
	pool_for_reward_1 = CardList.general_card_pool + npc_card_pool.C
	if $rank_info/rank_letter.text == "S": pool_for_reward_1 = pool_for_reward_1 + npc_card_pool.R
	
	randomize()
	var random_card_index_1 = randi()%pool_for_reward_1.size()
	reward_1 = pool_for_reward_1[random_card_index_1].pad_zeros(5)
	$cards_reward/HBoxContainer/reward_1.update_card_information(reward_1)
	$cards_reward/HBoxContainer/reward_1/card_design/card_back.show()
	
	#Get the second card reward
	var reward_2 : String #card_id
	var pool_for_reward_2 : Array = []
	match $rank_info/rank_letter.text:
		"E", "F":
			pool_for_reward_2 = CardList.general_card_pool + npc_card_pool.C
		"C", "D":
			pool_for_reward_2 = CardList.general_card_pool + npc_card_pool.C + npc_card_pool.R
		"B", "A":
			pool_for_reward_2 = npc_card_pool.C + npc_card_pool.R
		"S", "S+":
			pool_for_reward_2 = npc_card_pool.R 
			var chance_for_SR = 0.8
			randomize()
			if randf() <= chance_for_SR:
				pool_for_reward_2 = pool_for_reward_2 + npc_card_pool.SR
	randomize()
	var random_card_index_2 = randi()%pool_for_reward_2.size()
	reward_2 = pool_for_reward_2[random_card_index_2].pad_zeros(5)
	$cards_reward/HBoxContainer/reward_2.update_card_information(reward_2)
	$cards_reward/HBoxContainer/reward_2/card_design/card_back.show()
	
	#Get the third card reward
	var reward_3 : String #card_id
	var pool_for_reward_3 : Array = []
	match $rank_info/rank_letter.text:
		"E", "F":
			pool_for_reward_2 = npc_card_pool.C
		"C", "D", "B":
			pool_for_reward_3 = npc_card_pool.C + npc_card_pool.R
		"A":
			pool_for_reward_3 = npc_card_pool.R
			var chance_for_SR = 0.8
			randomize()
			if randf() <= chance_for_SR:
				pool_for_reward_3 = npc_card_pool.SR
		"S":
			pool_for_reward_3 = npc_card_pool.SR
			var chance_for_UR = 0.8
			randomize()
			if randf() <= chance_for_UR:
				pool_for_reward_3 += npc_card_pool.UR
		"S+": 
			pool_for_reward_3 = npc_card_pool.UR
	randomize()
	var random_card_index_3 = randi()%pool_for_reward_3.size()
	reward_3 = pool_for_reward_3[random_card_index_3].pad_zeros(5)
	
	#MEGA RARE (see overframes.gd): when the third reward lands on an Ultra Rare, it has a 1/10 chance
	#(Overframes.MR_PER_UR) of becoming one of the NPC's Mega Rares ("MR" list in npc_decks.gd) instead
	var reward_3_is_mega_rare : bool = false
	var mega_rare_pool : Array = Overframes.npc_mr_pool(npc_card_pool)
	var reward_3_is_ultra_rare : bool = false
	match $rank_info/rank_letter.text:
		"S": #the pool is SR + UR (UR only added 80% of the time), so the UR are at the end
			reward_3_is_ultra_rare = pool_for_reward_3.size() > npc_card_pool.SR.size() and random_card_index_3 >= npc_card_pool.SR.size()
		"S+":
			reward_3_is_ultra_rare = true
	if reward_3_is_ultra_rare and mega_rare_pool.size() > 0 and randf() < Overframes.MR_PER_UR:
		reward_3 = mega_rare_pool[randi() % mega_rare_pool.size()]
		reward_3_is_mega_rare = true
	$cards_reward/HBoxContainer/reward_3.update_card_information(reward_3)
	$cards_reward/HBoxContainer/reward_3/card_design/card_back.show()
	
	#Check for duplicates and change the card if it happened
#	randomize()
#	if reward_3 == reward_1 or reward_3 == reward_2:
#		reward_3 = pool_for_reward_3[randi()%pool_for_reward_3.size()].pad_zeros(5)
#	if reward_2 == reward_1 or reward_2 == reward_3:
#		reward_2 = pool_for_reward_2[randi()%pool_for_reward_2.size()].pad_zeros(5)
	
	#ALTERNATE CARDS (see alt_cards.gd): after a card is picked, it can still roll to be the alternate version
	#(Mega Rares are overframes, never alternates)
	var rewards : Array = [reward_1, reward_2, reward_3]
	last_rewards_variant = ["", "", "of" if reward_3_is_mega_rare else ""]
	for i in range(rewards.size()):
		if last_rewards_variant[i] == "" and AltCards.roll_alt(rewards[i]):
			last_rewards_variant[i] = AltCards.VARIANT_ALT
	#For testing (see alt_cards.gd / overframes.gd): these duelists always give the test card as the first reward
	if AltCards.TEST_DUELIST != "" and defeated_duelist == AltCards.TEST_DUELIST:
		rewards[0] = AltCards.TEST_CARD
		last_rewards_variant[0] = AltCards.VARIANT_ALT if AltCards.TEST_AS_ALTERNATE and AltCards.can_be_alt(AltCards.TEST_CARD) else ""
	if Overframes.TEST_DUELIST != "" and defeated_duelist == Overframes.TEST_DUELIST:
		rewards[0] = Overframes.TEST_CARD
		last_rewards_variant[0] = AltCards.VARIANT_OF if Overframes.can_be_overframe(Overframes.TEST_CARD) else ""
	for i in range(rewards.size()):
		var reward_node = get_node("cards_reward/HBoxContainer/reward_" + String(i + 1))
		reward_node.update_card_information(rewards[i], last_rewards_variant[i])
		reward_node.get_node("card_design/card_back").show()
	
	return rewards

####################################################################################################
# PLAYER INTERACTION HANDLING
####################################################################################################
func _on_screen_button_button_up():
	if duel_winner == "player":
		#Can't click on You Lose screen, KEEP WAITING
		if $BIG_LETTERS.is_visible():
			return
		
		show_duel_info()
	else:
		#Can't click on You Lose screen, KEEP WAITING
		if $BIG_LETTERS.is_visible():
			return
		
		#Hide everything, otherwise scene transition doesn't work ????
		$user_interface.hide()
		$cards_reward.hide()
		$duel_info.hide()
		$rank_info.hide()
		$starchip_reward.hide()
		
		var tweener = $BIG_LETTERS/tween
		var text_timer : float = 1
		tweener.interpolate_property($BIG_LETTERS, "modulate", Color(1,1,1, 1), Color(1,1,1, 0), text_timer/2, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
		tweener.start()
		yield(tweener, "tween_completed")
		$BIG_LETTERS.hide()
		
		if Modifiers.pending_scene() != "": #Permadeath
			get_node("../scene_transitioner").scene_transition(Modifiers.pending_scene())
			return
		
		match PlayerData.scene_to_return_after_duel:
			"tournament_scene": #When losing in the tournament, we need to show the opponents Win message and there it will send the player to main_menu
				$scene_transitioner.scene_transition("tournament_scene")
			"draft_tournament": #Draft Mode (draft_mode.gd), the draft tournament screen shows the defeat
				get_node("../scene_transitioner").scene_transition("draft_tournament")
				
			_: #default return, should be changed to the Game Over screen I think
				$scene_transitioner.scene_transition("main_menu")

var phase_of_reveal = 0
func show_duel_info():
	match phase_of_reveal:
		0:
			SoundControl.play_sound("lohweo_duel_win_extension", "music")
			
			#Hide the YOU WIN text
			var tweener = $BIG_LETTERS/tween
			var text_timer : float = 1
			tweener.interpolate_property($BIG_LETTERS, "modulate", Color(1,1,1, 1), Color(1,1,1, 0), text_timer/2, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
			tweener.start()
			yield(tweener, "tween_completed")
			$BIG_LETTERS.hide()
			
			SoundControl.play_sound("poc_decide")
			
			#Do the counting animation for each category kept track
			tween_card_count($duel_info/deck_used, duel_deck_count, $tweens/tween_1)
			tween_card_count($duel_info/fusion_used, duel_fusion_count, $tweens/tween_2)
			tween_card_count($duel_info/effects_used, duel_effect_count, $tweens/tween_3)
			tween_card_count($duel_info/spelltrap_used, duel_spelltrap_count, $tweens/tween_4)
			#increment phase
			phase_of_reveal += 1
		
		1:
			#Force the countings to it's final values
			$duel_info/deck_used.text = String(duel_deck_count).pad_zeros(2)
			$duel_info/fusion_used.text = String(duel_fusion_count).pad_zeros(2)
			$duel_info/effects_used.text = String(duel_effect_count).pad_zeros(2)
			$duel_info/spelltrap_used.text = String(duel_spelltrap_count).pad_zeros(2)
			
			SoundControl.play_sound("poc_decide")
			
			#Calculate and show the final Rank
			get_duel_rank()
			$rank_info.show()
			#increment phase
			phase_of_reveal += 1
			
			#Draft duels have no Starchips or card rewards: next click leaves
			if DraftMode.is_draft_return():
				phase_of_reveal = 6
		
		2:
			SoundControl.play_sound("poc_decide")
			
			#Calculate and show the Starchips earned
			get_starchips_reward()
			$starchip_reward.show()
			#increment phase
			phase_of_reveal += 1
		
		3:
			#Flip the first reward
			var rewarded_cards = get_card_rewards()
			register_player_rewards(int($starchip_reward/number.get_text()), rewarded_cards)
			
			flip_a_reward($cards_reward/HBoxContainer/reward_1, $tweens/tween_1)
			$user_interface/card_info_box.update_user_interface($cards_reward/HBoxContainer/reward_1)
			#increment phase
			phase_of_reveal += 1
		
		4:
			#Flip the second reward
			flip_a_reward($cards_reward/HBoxContainer/reward_2, $tweens/tween_2)
			$user_interface/card_info_box.update_user_interface($cards_reward/HBoxContainer/reward_2)
			#increment phase
			phase_of_reveal += 1
		
		5:
			#Flip the third reward
			flip_a_reward($cards_reward/HBoxContainer/reward_3, $tweens/tween_3)
			$user_interface/card_info_box.update_user_interface($cards_reward/HBoxContainer/reward_3)
			#increment phase
			phase_of_reveal += 1
		
		_:
			#prevent multiple clicking, set to true by remove_reward_scene_from_tree()
			if exiting_reward == true:
				return
			
			#Draft duels have no reward cards to look at
			if DraftMode.is_draft_return():
				get_node("../scene_transitioner").scene_transition(PlayerData.scene_to_return_after_duel)
				remove_reward_scene_from_tree()
				return
			
			if get_viewport().get_mouse_position().y >= 75 and get_viewport().get_mouse_position().y <= 562:
				if get_viewport().get_mouse_position().x >= 179 and get_viewport().get_mouse_position().x <= 511:
					$user_interface/card_info_box.update_user_interface($cards_reward/HBoxContainer/reward_1)
				elif get_viewport().get_mouse_position().x >= 541 and get_viewport().get_mouse_position().x <= 873:
					$user_interface/card_info_box.update_user_interface($cards_reward/HBoxContainer/reward_2)
				elif get_viewport().get_mouse_position().x >= 904 and get_viewport().get_mouse_position().x <= 1234:
					$user_interface/card_info_box.update_user_interface($cards_reward/HBoxContainer/reward_3)
				else:
					get_node("../scene_transitioner").scene_transition(scene_after_duel())
					remove_reward_scene_from_tree()
			
			else:
				get_node("../scene_transitioner").scene_transition(scene_after_duel())
				remove_reward_scene_from_tree()

#Where to go when the duel is over. A finished challenge or a death (see modifiers.gd) comes before anything else
func scene_after_duel() -> String:
	if Modifiers.pending_scene() != "":
		return Modifiers.pending_scene()
	if PlayerData.scene_to_return_after_duel != "":
		return PlayerData.scene_to_return_after_duel
	return "main_menu"

func remove_reward_scene_from_tree():
	exiting_reward = true
	
	#For free duels, reset temporarily stored info in PlayerData
	#if PlayerData.scene_to_return_after_duel == "free_duel":
		#PlayerData.scene_to_return_after_duel = ""
	PlayerData.going_to_duel = ""
	if PlayerData.scene_to_return_after_duel != "tournament_scene":
		PlayerData.last_duel_result = ""
	
	#As the last thing to do, call the auto_save function (it does all the needed checks)
	auto_save()


####################################################################################################
# AUXILIARY FUNCTIONS
####################################################################################################
func flip_a_reward(reward_id : Node, tweener : Node):
	var flipping_timer = 0.3
	
	SoundControl.play_sound("poc_move")
	
	tweener.interpolate_property(reward_id, "rect_scale", Vector2(1, 1), Vector2(0.05, 1), flipping_timer, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
	tweener.start()
	tweener.get_node("timer").start(flipping_timer); yield(tweener.get_node("timer"), "timeout")
	reward_id.get_node("card_design/card_back").hide()
	
	tweener.interpolate_property(reward_id, "rect_scale", Vector2(0.05, 1), Vector2(1, 1), flipping_timer, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
	tweener.start()
	tweener.get_node("timer").start(flipping_timer); yield(tweener.get_node("timer"), "timeout")

func tween_card_count(count_label : Node, final_value : int, tweener : Node):
	var step_timer = 0.05
	
	for _i in range(final_value):
		if int(count_label.text) < final_value:
			count_label.text = String(int(count_label.text) + 1).pad_zeros(2)
			tweener.get_node("timer").start(step_timer); yield(tweener.get_node("timer"), "timeout")

func register_player_rewards(starchips : int, array_of_3 : Array):
	#Register the Starchips earned
	PlayerData.player_starchips += starchips
	
	#Register the 3 rewarded cards in the Player's Trunk
	for i in range(array_of_3.size()):
		var card_reward = array_of_3[i]
		
		#Alternates and overframes have their own count, separate from the normal copies (see alt_cards.gd)
		var variant : String = last_rewards_variant[i] if i < last_rewards_variant.size() else ""
		if variant != "":
			PlayerData.last_reward_cards.append(AltCards.make_key(card_reward, variant))
			if AltCards.owned(card_reward, variant) >= AltCards.MAX_COPIES:
				# Card is discarded, give 10 Starchips instead
				PlayerData.player_starchips += 10
			else:
				AltCards.variant_trunk(variant)[card_reward] = AltCards.owned(card_reward, variant) + 1
			continue
		
		#append each new card to the list
		PlayerData.last_reward_cards.append(card_reward)
		
		if card_reward in PlayerData.player_trunk:
			if PlayerData.player_trunk[card_reward] >= 3:
				# Card is discarded, give 10 Starchips instead
				PlayerData.player_starchips += 10
			else:
				# Register another copy
				PlayerData.player_trunk[card_reward] += 1
				PlayerData.last_reward_cards.append(card_reward)
		else:
			# First copy
			PlayerData.player_trunk[card_reward] = 1
			PlayerData.last_reward_cards.append(card_reward)
	
	#Register to be shown first in deck trunk
	#PlayerData.last_reward_cards = array_of_3

func show_big_letters():
	#Pre fade in the scene
	var fade_in_timer = 0.2
	get_node("../dark_transition").modulate = Color(1,1,1,0)
	get_node("../dark_transition").show()
	get_node("../dark_transition/fake_transition_tween").interpolate_property(get_node("../dark_transition"), "modulate", get_node("../dark_transition").modulate, Color(1,1,1,1), fade_in_timer*3, Tween.TRANS_CUBIC, Tween.EASE_IN_OUT)
	get_node("../dark_transition/fake_transition_tween").start()
	yield(get_node("../dark_transition/fake_transition_tween"), "tween_completed")
	self.show() #reward_scene.show()
	get_node("../dark_transition/fake_transition_tween").interpolate_property(get_node("../dark_transition"), "modulate", get_node("../dark_transition").modulate, Color(1,1,1,0), fade_in_timer, Tween.TRANS_CUBIC, Tween.EASE_IN_OUT)
	get_node("../dark_transition/fake_transition_tween").start()
	yield(get_node("../dark_transition/fake_transition_tween"), "tween_completed")
	
	#Regular stuff as it was before directly appending this scene to the duel_scene
	if duel_winner == "player":
		PlayerData.last_duel_result = "win"
		$BIG_LETTERS/YOU.add_color_override("font_color","ff0000") #RED
		$BIG_LETTERS/win_lose.text = GameLanguage.reward_scene.win[PlayerData.game_language]
		$BIG_LETTERS/win_lose.add_color_override("font_color","ff0000") #RED
	else:
		PlayerData.last_duel_result = "lose"
		$BIG_LETTERS/YOU.add_color_override("font_color","0000ff") #BLUE
		$BIG_LETTERS/win_lose.text = GameLanguage.reward_scene.lose[PlayerData.game_language]
		$BIG_LETTERS/win_lose.add_color_override("font_color","0000ff") #BLUE
	
	$BIG_LETTERS.show()
	
	#Do the animation of the words comming in on the screen
	var tweener = $BIG_LETTERS/tween
	var x_position_offset : int = 1000
	var text_timer : float = 3
	
	tweener.interpolate_property($BIG_LETTERS/YOU, "rect_position:x", $BIG_LETTERS/YOU.rect_position.x - x_position_offset, $BIG_LETTERS/YOU.rect_position.x, text_timer, Tween.TRANS_CUBIC, Tween.EASE_IN_OUT)
	tweener.interpolate_property($BIG_LETTERS/win_lose, "rect_position:x", $BIG_LETTERS/win_lose.rect_position.x + x_position_offset, $BIG_LETTERS/win_lose.rect_position.x, text_timer, Tween.TRANS_CUBIC, Tween.EASE_IN_OUT)
	tweener.start()
	$dark_over.modulate = Color(1,1,1,1)
	get_node("../dark_transition/fake_transition_tween").interpolate_property($dark_over, "modulate", $dark_over.modulate, Color(1,1,1,0), 1, Tween.TRANS_CUBIC, Tween.EASE_IN_OUT)
	get_node("../dark_transition/fake_transition_tween").start()
	yield(tweener, "tween_completed")
	
	$BIG_LETTERS/timer.start(3); yield($BIG_LETTERS/timer, "timeout")
	
	tweener.interpolate_property($BIG_LETTERS/YOU, "rect_position:x", $BIG_LETTERS/YOU.rect_position.x, $BIG_LETTERS/YOU.rect_position.x + x_position_offset, text_timer, Tween.TRANS_CUBIC, Tween.EASE_IN_OUT)
	tweener.interpolate_property($BIG_LETTERS/win_lose, "rect_position:x", $BIG_LETTERS/win_lose.rect_position.x, $BIG_LETTERS/win_lose.rect_position.x - x_position_offset, text_timer, Tween.TRANS_CUBIC, Tween.EASE_IN_OUT)
	tweener.start()
	
	$BIG_LETTERS/timer.start(1.5); yield($BIG_LETTERS/timer, "timeout")
	
	if $BIG_LETTERS.is_visible():
		if duel_winner == "player":
			show_duel_info()
		else:
			#Hide stuff so it doesn't overlap before queieng free
			$user_interface.hide()
			$cards_reward.hide()
			$duel_info.hide()
			$rank_info.hide()
			$starchip_reward.hide()
			$screen_button.hide()
			
			tweener.interpolate_property($BIG_LETTERS, "modulate", Color(1,1,1, 1), Color(1,1,1, 0), text_timer/2, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
			tweener.start()
			yield(tweener, "tween_completed")
			$BIG_LETTERS.hide()
			$BIG_LETTERS.z_index = 0
			
			remove_reward_scene_from_tree()
			#SoundControl.play_sound("lohweo_duel_win_extension", "music")
			get_node("../scene_transitioner").scene_transition(scene_after_duel())
