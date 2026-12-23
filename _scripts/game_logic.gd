extends Node

#Record with GAME_PHASE it is, so it does the commands in the proper moment
var GAME_PHASE : String

#These values are used to properly scale the 'card_design.tscn' when it's placed on the field
const atk_orientation_x_scale : float = 0.518
const atk_orientation_y_scale : float = 0.517
const def_orientation_y_scale : float = 0.517 #when in def position, shorten it just a little

signal battle_finished

#------------------------------------------------------------------------------
#EFFECTS LOGIC
func effect_activation(card_node : Node, type_of_activation : String, only_names : Array = [], skip_names : Array = [], extra_triggers : Array = []):
	#pass this exactly as is to the effects script (the extra arguments are only used by monsters with multiple effects)
	var effect_return = $effects.call_effect(card_node, type_of_activation, only_names, skip_names, extra_triggers)
	
	#Check for game End after effect activation (for stuff that burn damage and so)
	check_for_game_end()
	
	return effect_return 

func check_for_trap_cards(attacking_card : Node):
	#Pyramid of Light: against a Divine attacker it goes first, even past ignore_spelltrap / ignore_effects_gods
	var pyramid_of_light = find_pyramid_of_light(attacking_card)
	if pyramid_of_light != null:
		return pyramid_of_light
	
	#If the attacking has the ignore_spelltrap effect, return null
	if ((CardList.has_effect(attacking_card.this_card_id, attacking_card, 1, ["ignore_spelltrap"])) if CardList.has_multiple_effects(attacking_card.this_card_id, attacking_card) else (CardList.card_list[attacking_card.this_card_id].effect.size() > 1 and CardList.card_list[attacking_card.this_card_id].effect[1] == "ignore_spelltrap")):
		return null
	elif ((CardList.find_effect(attacking_card.this_card_id, attacking_card, 1, ["ignore_effects_gods"]).size() > 2 and CardList.find_effect(attacking_card.this_card_id, attacking_card, 1, ["ignore_effects_gods"])[2] == "ignore_spelltrap") if CardList.has_multiple_effects(attacking_card.this_card_id, attacking_card) else (CardList.card_list[attacking_card.this_card_id].effect.size() > 1 and CardList.card_list[attacking_card.this_card_id].effect[1] == "ignore_effects_gods" and CardList.card_list[attacking_card.this_card_id].effect[2] == "ignore_spelltrap")):
		return null
	
	#Figure out which side is attacking to check the other side for set trap cards
	var trap_side : String = "enemy"
	if attacking_card.get_parent().get_name().find("player") != 0:
		trap_side = "player"
	
	var side_to_check = get_node("../duel_field/" + trap_side + "_side_zones")
	for i in range(5):
		var card_to_check = side_to_check.get_node("spelltrap_" + String(i))
		if card_to_check.is_visible() and CardList.card_list[card_to_check.this_card_id].attribute == "trap":
			if CardList.card_list[card_to_check.this_card_id].effect[0] == "pyramid_of_light":
				continue #Pyramid of Light stays set unless the attacker is Divine (handled above)
			return card_to_check #Node
	
	return null

func find_pyramid_of_light(attacking_card : Node):
	if CardList.card_list[attacking_card.this_card_id].attribute != "divine":
		return null
	var trap_side : String = "enemy"
	if attacking_card.get_parent().get_name().find("player") != 0:
		trap_side = "player"
	var side_to_check = get_node("../duel_field/" + trap_side + "_side_zones")
	for i in range(5):
		var card_to_check = side_to_check.get_node("spelltrap_" + String(i))
		if card_to_check.is_visible() and CardList.card_list[card_to_check.this_card_id].attribute == "trap" and CardList.card_list[card_to_check.this_card_id].effect[0] == "pyramid_of_light":
			return card_to_check
	return null

#------------------------------------------------------------------------------
#FUSION LOGIC
#const fusion_list_gd = preload("res://_scripts/fusions.gd")
onready var fusion_list = $fusions

func fusing_cards_logic(card_1 : Node, card_2 : Node):
	var card_1_id : String = card_1.this_card_id
	var card_2_id : String = card_2.this_card_id
	
	#All the kinds of fusion checks are handled there, this is just passing the ID:String ahead
	var fusion_result : Array #[ID:String, Extra Info]
	fusion_result = fusion_list.check_for_fusion(card_1_id, card_2_id, Modifiers.blocks_player_fusions()) #NPCs call check_for_fusion directly
	
	#Add to the history if it's a successfull monster fusion
	if typeof(fusion_result[1]) == TYPE_BOOL and fusion_result[1] == true:
		get_node("../side_menu").list_of_fusions_in_this_duel.append([card_1_id, card_2_id, fusion_result[0]])
	elif typeof(fusion_result[1]) == TYPE_ARRAY and fusion_result[1][1] != 0:
		var monster_involved = card_1_id
		if CardList.card_list[card_1_id].attribute in ["spell", "trap"]:
			monster_involved = card_2_id
		get_node("../side_menu").list_of_fusions_in_this_duel.append([card_1_id, card_2_id, monster_involved])
	
	return fusion_result

#------------------------------------------------------------------------------
func reset_a_card_node_properties(card_node_to_reset):
	#Reset ALL flags
	card_node_to_reset.this_card_flags = {
	"is_defense_position" : false,
	"has_field_boost" : false,
	"is_facedown" : false,
	"has_battled" : false,
	"fusion_type" : null,
	"atk_up" : 0,
	"def_up" : 0,
	"has_activated_effect" : false,
	"multiple_attacks" : 0,
	"ignore_effects" : false,
	"guardian_star" : ""
	}
	
	card_node_to_reset.get_node("card_design/darken_card").hide()

func destroy_a_card(card_node_to_destroy):
	#If it's a ritual monster, check for it's on_ritual_death effects
	if card_node_to_destroy.this_card_flags.fusion_type == "ritual" and CardList.card_list[card_node_to_destroy.this_card_id].card_name in ["Five-Headed Dragon", "Arcana Knight Joker", "Valkyrion the Magna Warrior", "Lord of the Red", "Paladin of White Dragon", "Paladin of Dark Dragon", "Knight of Armor Dragon", "Chakra", "Demise, Agent of Armageddon", "Demise, King of Armageddon",
																																			"Cyber Angel Natasha", "Cyber Angel Idaten", "Cyber Angel Benten", "Cyber Angel Izana", "Cyber Angel Dakini", "Cyber Angel Vrash"]:
		$effects.ritual_effects_activation(card_node_to_destroy, "on_ritual_death")
		#yield($effects, "effect_fully_executed")
	
	#first reset the nodes properties so it's wiped clean
	reset_a_card_node_properties(card_node_to_destroy)
	
	#Force reset rotation back to attack position for cards in defense position
	if card_node_to_destroy.get_node("card_design").rect_rotation == -90 or card_node_to_destroy.get_node("card_design").rect_rotation == 90:
		card_node_to_destroy.get_node("card_design").rect_rotation = 0
	
	#Then remove the card from the field (by making it invisible)
	card_node_to_destroy.hide()
	
	#Clear the bottom bar of it's information
	get_node("../user_interface/card_info_box/colored_bar").hide()
	get_node("../user_interface/card_info_box/card_name").hide()
	get_node("../user_interface/card_info_box/atk_def").hide()
	get_node("../user_interface/card_info_box/extra_icons").hide()
	get_node("../user_interface/card_info_box/card_text").hide()
	

#------------------------------------------------------------------------------
#SWORD OF REVEALING LIGHT: the locked side can't attack until it has played this many of its own turns
var attack_lock_turns : Dictionary = {"player": 0, "enemy": 0}
var attack_lock_card : Dictionary = {"player": "", "enemy": ""} #card_id that started the lock, for the banner text

func is_attack_locked(side : String) -> bool:
	return attack_lock_turns[side] > 0

#While the lock is active that side's monsters are also revealed: no face-down monsters, every new summon lands face up
func is_revealed(side : String) -> bool:
	return is_attack_locked(side)

func reveal_face_down_monsters(side : String): #flips them without calling their flip effects (same as Shadow of Eyes)
	for i in range(5):
		var monster = get_node("../duel_field/" + side + "_side_zones/monster_" + String(i))
		if monster.is_visible() and monster.this_card_flags.is_facedown == true:
			monster.this_card_flags.is_facedown = false
			monster.get_node("card_design/card_back").modulate = Color(1, 1, 1, 1)
			monster.update_card_information(monster.this_card_id)

func start_attack_lock(side : String, turns : int, card_id : String):
	attack_lock_card[side] = card_id
	attack_lock_turns[side] = turns #playing another one resets the counter, it doesn't stack
	update_attack_lock_banner(side)

func tick_attack_lock(side : String): #called at the end of 'side' own turn
	if attack_lock_turns[side] > 0:
		attack_lock_turns[side] -= 1
		update_attack_lock_banner(side)

#Small dark pill under that side's LP in the top bar: "Sword of Revealing Light: 3 turns" (player on the left, COM on the right)
func update_attack_lock_banner(side : String):
	var info_box : Control = get_node("../user_interface/top_info_box/" + ("player_info" if side == "player" else "com_info"))
	var banner : Label = info_box.get_node_or_null("revealing_light_banner")
	if banner == null:
		var banner_font = DynamicFont.new()
		banner_font.font_data = load("res://_resources/fonts/BankGothic Md BT.ttf")
		banner_font.size = 16
		banner_font.outline_size = 1
		banner_font.outline_color = Color(0, 0, 0, 1)
		banner_font.use_filter = true
		var pill = StyleBoxFlat.new()
		pill.bg_color = Color(0, 0, 0, 0.6)
		pill.border_color = Color("fff3a0")
		pill.set_border_width_all(1)
		pill.set_corner_radius_all(8)
		pill.content_margin_left = 10
		pill.content_margin_right = 10
		pill.content_margin_top = 3
		pill.content_margin_bottom = 3
		banner = Label.new()
		banner.name = "revealing_light_banner"
		banner.add_font_override("font", banner_font)
		banner.add_stylebox_override("normal", pill)
		banner.add_color_override("font_color", Color("fff3a0"))
		banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
		info_box.add_child(banner)
	
	var turns_left : int = attack_lock_turns[side]
	if turns_left <= 0:
		banner.hide()
		return
	var turns_text : String = GameLanguage.revealing_light_banner.one[PlayerData.game_language] if turns_left == 1 else String(turns_left) + GameLanguage.revealing_light_banner.many[PlayerData.game_language]
	banner.text = CardList.card_list[attack_lock_card[side]].card_name + ": " + turns_text
	
	#Size the pill to the text, then keep it clear of the history button (left) or flush with the screen edge (right)
	banner.rect_size = Vector2.ZERO #shrinks to its minimum size, which fits the text
	banner.rect_size = banner.get_combined_minimum_size()
	var top_y : float = 56
	if side == "player":
		banner.rect_position = Vector2(76 - info_box.rect_position.x, top_y)
	else:
		banner.rect_position = Vector2(1272 - info_box.rect_position.x - banner.rect_size.x, top_y)
	banner.show()

#------------------------------------------------------------------------------
#Colors the Guardian Star icons of COM monsters while the player picks a battle target. Pass null to clear them.
func show_guardian_star_matchups(attacking_card):
	for i in range(5):
		var enemy_monster = get_node("../duel_field/enemy_side_zones/monster_" + String(i))
		var tint : Color = GuardianStars.COLOR_NEUTRAL
		if attacking_card != null and enemy_monster.is_visible() and enemy_monster.this_card_flags.is_facedown == false:
			match GuardianStars.get_battle_advantage(attacking_card, enemy_monster):
				"attacker": tint = GuardianStars.COLOR_ADVANTAGE
				"defender": tint = GuardianStars.COLOR_DISADVANTAGE
		enemy_monster.set_guardian_star_tint(tint)

#Shows the star icon and "+500" over the card that won the Guardian Star matchup during the battle animation
func show_guardian_star_boost(boosted_visual_card : Node, star : String):
	var popup = $battle_visuals.get_node_or_null("guardian_star_boost")
	if popup == null:
		popup = Node2D.new()
		popup.name = "guardian_star_boost"
		var badge = TextureRect.new()
		badge.name = "badge"
		badge.texture = load("res://_resources/guardian_stars/badge_bg.png")
		badge.expand = true
		badge.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		badge.rect_size = Vector2(110, 110)
		badge.rect_position = Vector2(0, -5)
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		popup.add_child(badge)
		var icon = TextureRect.new()
		icon.name = "icon"
		icon.expand = true
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.rect_size = Vector2(84, 84)
		icon.rect_position = Vector2(13, 8)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		popup.add_child(icon)
		var label = Label.new()
		label.name = "label"
		label.text = "+" + String(GuardianStars.BATTLE_BOOST)
		label.add_font_override("font", $battle_visuals/LP_damage.get_font("font"))
		label.add_color_override("font_color", Color("4dff6a"))
		label.add_color_override("font_color_shadow", Color(0, 0, 0, 1))
		label.add_constant_override("shadow_offset_x", 4)
		label.add_constant_override("shadow_offset_y", 4)
		label.rect_position = Vector2(115, 0)
		label.rect_scale = Vector2(0.75, 0.75)
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		popup.add_child(label)
		$battle_visuals.add_child(popup)
	
	popup.get_node("icon").texture = GuardianStars.get_star_icon(star)
	
	#Centered above the boosted card
	var card_width : float = boosted_visual_card.rect_size.x * boosted_visual_card.rect_scale.x
	var start_position : Vector2 = boosted_visual_card.rect_position + Vector2(card_width / 2 - 170, -95)
	popup.position = start_position
	popup.modulate = Color(1, 1, 1, 0)
	popup.show()
	
	var boost_time : float = 0.25
	$battle_visuals/tween_battle.interpolate_property(popup, "modulate", Color(1, 1, 1, 0), Color(1, 1, 1, 1), boost_time, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
	$battle_visuals/tween_battle.interpolate_property(popup, "position", start_position, start_position - Vector2(0, 40), boost_time * 2, Tween.TRANS_QUINT, Tween.EASE_OUT)
	$battle_visuals/tween_battle.interpolate_property(boosted_visual_card, "modulate", Color(1.8, 1.8, 1.8, 1), Color(1, 1, 1, 1), boost_time * 2, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
	$battle_visuals/tween_battle.start()

func hide_guardian_star_boost():
	var popup = $battle_visuals.get_node_or_null("guardian_star_boost")
	if popup != null:
		popup.hide()

var card_ready_to_attack : Node #passed by a card node entering in 'selecting_combat_target'
var card_ready_to_defend : Node #passed by a card node when player is in the phase 'selecting_combat_target'

var destroyed_in_last_battle : Array = [] #field slots of the monsters the last do_battle() destroyed. An on_death effect may have put another monster there
var resolving_on_death : bool = false #the player can't end the turn while on_death effects resolve

func do_battle(attacking_card : Node, defending_card : Node):
	GAME_PHASE = "damage_phase"
	destroyed_in_last_battle = []
	show_guardian_star_matchups(null)
	
	if attacking_card.this_card_flags.has_battled == true:
		emit_signal("battle_finished")
		return #failsafe to prevent cards from battling more than once
	if defending_card.is_visible() == false:
		print("do_battle() caught a timming mismatch. This should be safe.")
		emit_signal("battle_finished")
		return #failsafe to prevent multiple attacks on an already destroyed monster in case of timming mismatches
	
	card_ready_to_attack = attacking_card
	card_ready_to_defend = defending_card
	
	#Check for ON_SUMMON Effects before battle when a card is self flipped. 'on_flip' were intentionally removed from this check so player can't trigger it's own on flips
	if attacking_card.this_card_flags.is_facedown == true and ((CardList.has_effect(attacking_card.this_card_id, attacking_card, 0, ["on_summon"])) if CardList.has_multiple_effects(attacking_card.this_card_id, attacking_card) else (CardList.card_list[attacking_card.this_card_id].effect.size() > 0 and CardList.card_list[attacking_card.this_card_id].effect[0] in ["on_summon"])) and attacking_card.this_card_flags.has_activated_effect == false:
		match ("on_summon" if CardList.has_multiple_effects(attacking_card.this_card_id, attacking_card) else CardList.card_list[attacking_card.this_card_id].effect[0]):
			#"on_flip":
			#	effect_activation(attacking_card, "on_flip")
			"on_summon":
				attacking_card.this_card_flags.is_facedown = false
				effect_activation(attacking_card, "on_summon")
		yield($effects, "effect_fully_executed")
		$battle_visuals/battle_timer_node.start(0.3); yield($battle_visuals/battle_timer_node, "timeout")
	
	#Attacker flags
	attacking_card.this_card_flags.has_battled = true
	attacking_card.get_node("card_design/darken_card").show()
	attacking_card.this_card_flags.is_facedown = false
	attacking_card.update_card_information(attacking_card.this_card_id)
	
	#For multiple attackers that still didn't do it's second attack, hide the darken indicator
	if ((CardList.has_effect(attacking_card.this_card_id, attacking_card, 1, ["multiple_attacker"])) if CardList.has_multiple_effects(attacking_card.this_card_id, attacking_card) else (CardList.card_list[attacking_card.this_card_id].effect.size() > 1 and CardList.card_list[attacking_card.this_card_id].effect[1] == "multiple_attacker")) and attacking_card.this_card_flags.multiple_attacks == 0:
		attacking_card.get_node("card_design/darken_card").hide()
	
#	#Catch end of Flip Effect
#	if not attacking_card.is_visible() or not defending_card.is_visible():
#		emit_signal("battle_finished")
#		check_for_camera_movement_on_effect_return(attacking_card)
#		return #battle logic has to stop since one of the involveds in battle is no longer on the field
	
	if defending_card.this_card_flags.is_facedown == true and ((CardList.has_effect(defending_card.this_card_id, defending_card, 0, ["on_flip", "on_summon"])) if CardList.has_multiple_effects(defending_card.this_card_id, defending_card) else (CardList.card_list[defending_card.this_card_id].effect.size() > 0 and CardList.card_list[defending_card.this_card_id].effect[0] in ["on_flip", "on_summon"])) and defending_card.this_card_flags.has_activated_effect == false:
		#Check for attacker having the "anti_flip" effect
		if ((not CardList.has_effect(attacking_card.this_card_id, attacking_card, 1, ["anti_flip"])) if CardList.has_multiple_effects(attacking_card.this_card_id, attacking_card) else (CardList.card_list[attacking_card.this_card_id].effect.size() == 0 or CardList.card_list[attacking_card.this_card_id].effect.size() > 1 and CardList.card_list[attacking_card.this_card_id].effect[1] != "anti_flip")):
			if CardList.has_multiple_effects(defending_card.this_card_id, defending_card):
				#Flipped by an attack: its on_flip and on_summon effects resolve, in the order they are listed
				if CardList.has_effect(defending_card.this_card_id, defending_card, 0, ["on_summon"]):
					attacking_card.this_card_flags.is_facedown = false
				if CardList.has_effect(defending_card.this_card_id, defending_card, 0, ["on_flip"]):
					effect_activation(defending_card, "on_flip", [], [], ["on_summon"])
				else:
					effect_activation(defending_card, "on_summon")
			else:
				match CardList.card_list[defending_card.this_card_id].effect[0]:
					"on_flip":
						effect_activation(defending_card, "on_flip")
					"on_summon":
						attacking_card.this_card_flags.is_facedown = false
						effect_activation(defending_card, "on_summon")
			yield($effects, "effect_fully_executed")
			$battle_visuals/battle_timer_node.start(0.3); yield($battle_visuals/battle_timer_node, "timeout")
	
	#Catch end of Flip Effect
	if not attacking_card.is_visible() or not defending_card.is_visible():
		emit_signal("battle_finished")
		check_for_camera_movement_on_effect_return(attacking_card)
		return #battle logic has to stop since one of the involveds in battle is no longer on the field
	
	#Defender Flags
	defending_card.this_card_flags.is_facedown = false
	defending_card.update_card_information(defending_card.this_card_id)
	
	#Check for on_attack effects right before battle starts
	var on_attack_NOT_before_battle = ["change_position", "toon", "piercing"]
	if ((CardList.get_triggered_effects(attacking_card.this_card_id, attacking_card, ["on_attack"], [], on_attack_NOT_before_battle).size() > 0) if CardList.has_multiple_effects(attacking_card.this_card_id, attacking_card) else (CardList.card_list[attacking_card.this_card_id].effect.size() > 0 and CardList.card_list[attacking_card.this_card_id].effect[0] == "on_attack" and not CardList.card_list[attacking_card.this_card_id].effect[1] in on_attack_NOT_before_battle)):
		effect_activation(attacking_card, "on_attack", [], on_attack_NOT_before_battle)
		yield($effects, "effect_fully_executed")
		$battle_visuals/battle_timer_node.start(0.3); yield($battle_visuals/battle_timer_node, "timeout")
	#Check for Ritual Monsters Attack effects
	if attacking_card.this_card_flags.fusion_type == "ritual" and CardList.card_list[attacking_card.this_card_id].card_name in ["Blue-Eyes Chaos MAX Dragon", "Gearfried the Swordmaster"]:
		effect_activation(attacking_card, "on_attack")
		yield($effects, "effect_fully_executed")
		$battle_visuals/battle_timer_node.start(0.3); yield($battle_visuals/battle_timer_node, "timeout")
	
	#Catch end of Attack Effect
	if not attacking_card.is_visible() or not defending_card.is_visible():
		emit_signal("battle_finished")
		check_for_camera_movement_on_effect_return(attacking_card)
		return #battle logic has to stop since at least one of the involveds in battle is no longer on the field
	
	#Check for Trap Card activations before battle
	var fell_into_trap : Node = check_for_trap_cards(attacking_card)
	if fell_into_trap != null:
		effect_activation(fell_into_trap, "on_flip")
		yield($effects, "effect_fully_executed")
		
		#Set the attacker flags
		attacking_card.this_card_flags.has_battled = true
		attacking_card.get_node("card_design/darken_card").show()
		attacking_card.this_card_flags.is_facedown = false
		attacking_card.update_card_information(attacking_card.this_card_id)
		
		check_for_camera_movement_on_effect_return(attacking_card)
		
		#Check if the trap won't stop battle. By default it does.
		if CardList.card_list[fell_into_trap.this_card_id].effect.size() > 1 and typeof(CardList.card_list[fell_into_trap.this_card_id].effect[1]) == TYPE_STRING and CardList.card_list[fell_into_trap.this_card_id].effect[1] == "non_interrupt_battle":
			pass
		else:
			emit_signal("battle_finished")
			return #battle logic is stopped, since most traps will AT LEAST negate the attack (can do more, but that's on effects.gd to solve)
	
	#Check for SOME on_defend effects that should happen at the start of battle
	var on_defend_before_battle = ["debuff", "ehero_core"]
	if ((CardList.get_triggered_effects(defending_card.this_card_id, defending_card, ["on_defend"], on_defend_before_battle).size() > 0) if CardList.has_multiple_effects(defending_card.this_card_id, defending_card) else (CardList.card_list[defending_card.this_card_id].effect.size() > 0 and CardList.card_list[defending_card.this_card_id].effect[0] == "on_defend" and CardList.card_list[defending_card.this_card_id].effect[1] in on_defend_before_battle)):
		card_ready_to_attack = attacking_card
		effect_activation(defending_card, "on_defend", on_defend_before_battle)
		yield($effects, "effect_fully_executed")
		$battle_visuals/battle_timer_node.start(0.3); yield($battle_visuals/battle_timer_node, "timeout")
	
	var battle_timer_node = $battle_visuals/battle_timer_node
	var battle_timer : float = 0.2 #in seconds
	
	#Guardian Star advantage: the winner gets +500 ATK/DEF only for this battle
	var guardian_advantage : String = GuardianStars.get_battle_advantage(attacking_card, defending_card)
	var guardian_boosted_card : Node = null
	if guardian_advantage == "attacker":
		guardian_boosted_card = attacking_card
	elif guardian_advantage == "defender":
		guardian_boosted_card = defending_card
	if guardian_boosted_card != null:
		guardian_boosted_card.this_card_flags.atk_up += GuardianStars.BATTLE_BOOST
		guardian_boosted_card.this_card_flags.def_up += GuardianStars.BATTLE_BOOST
	
	#First thing is to update the cards involved in battle so I can use them as references for calculations and stuff
	$battle_visuals/visual_cardA.this_card_flags = attacking_card.this_card_flags
	$battle_visuals/visual_cardA.update_card_information(attacking_card.this_card_id)
	$battle_visuals/visual_cardB.this_card_flags = defending_card.this_card_flags
	$battle_visuals/visual_cardB.update_card_information(defending_card.this_card_id)
	
	#Calculation and logic
	var attacker_stats : int = int($battle_visuals/visual_cardA.get_node("card_design/monster_features/atk_def/atk").get_text())
	var defender_stats : int = int($battle_visuals/visual_cardB.get_node("card_design/monster_features/atk_def/atk").get_text())
	if defending_card.this_card_flags.is_defense_position:
		defender_stats = int($battle_visuals/visual_cardB.get_node("card_design/monster_features/atk_def/def").get_text())
	
	#Revert the Guardian Star boost right away: it only exists in this battle's calculation and animation, the cards on the field keep their original values
	if guardian_boosted_card != null:
		guardian_boosted_card.this_card_flags.atk_up -= GuardianStars.BATTLE_BOOST
		guardian_boosted_card.this_card_flags.def_up -= GuardianStars.BATTLE_BOOST
	
	var battle_loser_anim_path : Node = null
	var LP_damage : int = 0
	var LP_position : Vector2
	
	if attacker_stats > defender_stats:
		battle_loser_anim_path = $battle_visuals/visual_cardB
		#Only calculate and show LP Damage if defending is not in defense position
		if defending_card.this_card_flags.is_defense_position == false:
			LP_damage = attacker_stats - defender_stats
			LP_position = Vector2(696, 21)
		#Calculate LP damage in case attacker has piercing effect on a defense position monster
		else:
			if ((CardList.has_effect(attacking_card.this_card_id, attacking_card, 1, ["piercing"])) if CardList.has_multiple_effects(attacking_card.this_card_id, attacking_card) else (CardList.card_list[attacking_card.this_card_id].effect.size() > 1 and CardList.card_list[attacking_card.this_card_id].effect[1] == "piercing")):
				LP_damage = attacker_stats - defender_stats
				LP_position = Vector2(696, 21)
		
	elif defender_stats > attacker_stats:
		battle_loser_anim_path = $battle_visuals/visual_cardA
		LP_damage = defender_stats - attacker_stats
		LP_position = Vector2(120, 21)
	
	#Catch and change the LP Damage if the defender has on_defend no_damage
	if ((CardList.has_effect(defending_card.this_card_id, defending_card, 1, ["no_damage"])) if CardList.has_multiple_effects(defending_card.this_card_id, defending_card) else (CardList.card_list[defending_card.this_card_id].effect.size() > 1 and CardList.card_list[defending_card.this_card_id].effect[1] == "no_damage")):
		LP_damage = 0
	
	#RESET ANIMATION STUFF BEFORE STARTING
	$battle_visuals.modulate = Color(1,1,1,1)
	$battle_visuals/visual_cardA.modulate = Color(1,1,1,1)
	$battle_visuals/visual_cardB.modulate = Color(1,1,1,1)
	$battle_visuals/darken_screen.modulate  = Color(1,1,1,0)
	$battle_visuals/LP_damage.modulate = Color(1,1,1,0)
	$battle_visuals/visual_cardA.rect_scale = Vector2(1.4, 1.4)
	$battle_visuals/visual_cardB.rect_scale = Vector2(1.4, 1.4)
	
	#Do all the animations of this battle
	$battle_visuals/visual_cardA/card_design/card_back.show()
	$battle_visuals/visual_cardB/card_design/card_back.show()
	$battle_visuals/visual_cardB/card_design.show() #this is to make sure the card B is visible even after it's hidden by a direct attack
	$battle_visuals.show()
	
	#First the black background fade in
	$battle_visuals/tween_battle.interpolate_property($battle_visuals/darken_screen, "modulate", Color(1,1,1, 0), Color(1,1,1, 1), battle_timer, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
	$battle_visuals/tween_battle.start()
	battle_timer_node.start(battle_timer*1.5); yield(battle_timer_node, "timeout")
	
	#The card flip
	SoundControl.play_sound("poc_move")
	$battle_visuals/tween_battle.interpolate_property($battle_visuals/visual_cardA, "rect_scale", Vector2(1.4, 1.4), Vector2(0.1, 1.4), battle_timer, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
	$battle_visuals/tween_battle.interpolate_property($battle_visuals/visual_cardB, "rect_scale", Vector2(1.4, 1.4), Vector2(0.1, 1.4), battle_timer, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
	$battle_visuals/tween_battle.start()
	battle_timer_node.start(battle_timer); yield(battle_timer_node, "timeout")
	$battle_visuals/visual_cardA/card_design/card_back.hide()
	$battle_visuals/visual_cardB/card_design/card_back.hide()
	$battle_visuals/tween_battle.interpolate_property($battle_visuals/visual_cardA, "rect_scale", Vector2(0.1, 1.4), Vector2(1.4, 1.4), battle_timer, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
	$battle_visuals/tween_battle.interpolate_property($battle_visuals/visual_cardB, "rect_scale", Vector2(0.1, 1.4), Vector2(1.4, 1.4), battle_timer, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
	$battle_visuals/tween_battle.start()
	battle_timer_node.start(battle_timer); yield(battle_timer_node, "timeout")
	
	#Show the Guardian Star boost before the attack
	if guardian_boosted_card != null:
		var boosted_visual = $battle_visuals/visual_cardA if guardian_advantage == "attacker" else $battle_visuals/visual_cardB
		SoundControl.play_sound("poc_decide")
		show_guardian_star_boost(boosted_visual, GuardianStars.get_active_star(guardian_boosted_card))
		battle_timer_node.start(battle_timer*3); yield(battle_timer_node, "timeout")
	
	#The attacking movements
	SoundControl.play_sound("poc_attack")
	$battle_visuals/tween_battle.interpolate_property($battle_visuals/visual_cardA, "rect_position:x", $battle_visuals/visual_cardA.rect_position.x, $battle_visuals/visual_cardA.rect_position.x + 120, battle_timer, Tween.TRANS_QUINT, Tween.EASE_IN_OUT)
	$battle_visuals/tween_battle.start()
	battle_timer_node.start(battle_timer); yield(battle_timer_node, "timeout")
	$battle_visuals/tween_battle.interpolate_property($battle_visuals/visual_cardA, "rect_position:x", $battle_visuals/visual_cardA.rect_position.x, $battle_visuals/visual_cardA.rect_position.x - 120, battle_timer, Tween.TRANS_QUINT, Tween.EASE_IN_OUT)
	#The defender Shaking
	var original_size_register = $battle_visuals/visual_cardB.rect_scale
	for i in range(4):
		if i%2 == 0:
			$battle_visuals/tween_battle.interpolate_property($battle_visuals/visual_cardB, "rect_scale", $battle_visuals/visual_cardB.rect_scale, Vector2(1.5, 1.5), 0.05, Tween.TRANS_ELASTIC, Tween.EASE_IN_OUT)
		else:
			$battle_visuals/tween_battle.interpolate_property($battle_visuals/visual_cardB, "rect_scale", $battle_visuals/visual_cardB.rect_scale, Vector2(1.3, 1.3), 0.05, Tween.TRANS_ELASTIC, Tween.EASE_IN_OUT)
		if battle_loser_anim_path != null: #animate the attacker as well if both cards had the same stats
			if i%2 == 0:
				$battle_visuals/tween_battle.interpolate_property($battle_visuals/visual_cardA, "rect_scale", $battle_visuals/visual_cardA.rect_scale, Vector2(1.5, 1.5), 0.05, Tween.TRANS_ELASTIC, Tween.EASE_IN_OUT)
			else:
				$battle_visuals/tween_battle.interpolate_property($battle_visuals/visual_cardA, "rect_scale", $battle_visuals/visual_cardA.rect_scale, Vector2(1.3, 1.3), 0.05, Tween.TRANS_ELASTIC, Tween.EASE_IN_OUT)
		$battle_visuals/tween_battle.start()
		battle_timer_node.start(0.1); yield(battle_timer_node, "timeout")
	$battle_visuals/tween_battle.interpolate_property($battle_visuals/visual_cardB, "rect_scale", $battle_visuals/visual_cardB.rect_scale, original_size_register, 0.05, Tween.TRANS_QUINT, Tween.EASE_IN_OUT)
	$battle_visuals/tween_battle.start()
	battle_timer_node.start(battle_timer); yield(battle_timer_node, "timeout")
	
	#Figure out which card should be destroyed (Placed here to be visually hidden by the animations of battle)
	var fix_for_relinquished_ritual_effect = false
	if defending_card.this_card_flags.fusion_type == "ritual" and CardList.card_list[defending_card.this_card_id].card_name == "Relinquished":
		fix_for_relinquished_ritual_effect = true
	
	#start the variable
	var card_to_be_destroyed = null
	var two_destroys = false
	
	if attacker_stats > defender_stats:
		#Check for "on_defend" cant_die
		if ((CardList.has_effect(defending_card.this_card_id, defending_card, 1, ["cant_die"])) if CardList.has_multiple_effects(defending_card.this_card_id, defending_card) else (CardList.card_list[defending_card.this_card_id].effect.size() > 1 and CardList.card_list[defending_card.this_card_id].effect[1] == "cant_die")):
			#pass
			
			#Check for special cases where the monster can die by a fragile attribute
			if ((CardList.find_effect(defending_card.this_card_id, defending_card, 1, ["cant_die"]).size() > 2 and CardList.find_effect(defending_card.this_card_id, defending_card, 1, ["cant_die"])[2] == CardList.card_list[attacking_card.this_card_id].attribute) if CardList.has_multiple_effects(defending_card.this_card_id, defending_card) else (CardList.card_list[defending_card.this_card_id].effect.size() > 2 and CardList.card_list[defending_card.this_card_id].effect[2] == CardList.card_list[attacking_card.this_card_id].attribute)):
				#Destroy defender
				card_to_be_destroyed = defending_card
			
		else:
			#Destroy defender
			card_to_be_destroyed = defending_card
		
	elif attacker_stats == defender_stats:
		#If the stats are equal, destroy neither or both, depending on defender battle position
		if defending_card.this_card_flags.is_defense_position == false: #atk pos, destroy both
			card_to_be_destroyed = attacking_card
			
			
			#Check for "on_defend" cant_die
			if ((CardList.has_effect(defending_card.this_card_id, defending_card, 1, ["cant_die"])) if CardList.has_multiple_effects(defending_card.this_card_id, defending_card) else (CardList.card_list[defending_card.this_card_id].effect.size() > 1 and CardList.card_list[defending_card.this_card_id].effect[1] == "cant_die")):
				#pass
				
				#Check for special cases where the monster can die by a fragile attribute
				if ((CardList.find_effect(defending_card.this_card_id, defending_card, 1, ["cant_die"]).size() > 2 and CardList.find_effect(defending_card.this_card_id, defending_card, 1, ["cant_die"])[2] == CardList.card_list[attacking_card.this_card_id].attribute) if CardList.has_multiple_effects(defending_card.this_card_id, defending_card) else (CardList.card_list[defending_card.this_card_id].effect.size() > 2 and CardList.card_list[defending_card.this_card_id].effect[2] == CardList.card_list[attacking_card.this_card_id].attribute)):
					#Destroy defender
					card_to_be_destroyed = defending_card
					two_destroys = true
				
			else:
				card_to_be_destroyed = defending_card
				two_destroys = true
			
		else: #just flip defense card face up
			defending_card.this_card_flags.is_facedown = false
			defending_card.get_node("card_design/card_back").hide()
		
	elif attacker_stats < defender_stats:
		#If attacker lost, only destroy it if defender is not in defense position
		if defending_card.this_card_flags.is_defense_position == false:
			card_to_be_destroyed = attacking_card
			
		defending_card.this_card_flags.is_facedown = false
		defending_card.get_node("card_design/card_back").hide()
	
	#Get rid of the Battle Loser
	SoundControl.play_sound("poc_destroy")
	if battle_loser_anim_path != null:
		$battle_visuals/tween_battle.interpolate_property(battle_loser_anim_path, "modulate", Color(1,1,1, 1), Color(1,1,1, 0), battle_timer, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
		$battle_visuals/tween_battle.start()
		battle_timer_node.start(battle_timer*1.5); yield(battle_timer_node, "timeout")
	else:
		$battle_visuals/tween_battle.interpolate_property($battle_visuals/visual_cardA, "modulate", Color(1,1,1, 1), Color(1,1,1, 0), battle_timer, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
		$battle_visuals/tween_battle.interpolate_property($battle_visuals/visual_cardB, "modulate", Color(1,1,1, 1), Color(1,1,1, 0), battle_timer, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
		$battle_visuals/tween_battle.start()
		battle_timer_node.start(battle_timer*1.5); yield(battle_timer_node, "timeout")
	
	#Show Lifepoint Damage
	if LP_damage > 0:
		$battle_visuals/LP_damage.text = "-" + String(LP_damage)
		$battle_visuals/LP_damage.rect_position = LP_position
		$battle_visuals/LP_damage.show()
		$battle_visuals/tween_battle.interpolate_property($battle_visuals/LP_damage, "modulate", Color(1,1,1, 0), Color(1,1,1, 1), battle_timer, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
		$battle_visuals/tween_battle.start()
	battle_timer_node.start(battle_timer*2); yield(battle_timer_node, "timeout")
	if LP_damage > 0:
		$battle_visuals/tween_battle.interpolate_property($battle_visuals/LP_damage, "modulate", Color(1,1,1, 1), Color(1,1,1, 0), battle_timer, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
		$battle_visuals/tween_battle.start()
	battle_timer_node.start(battle_timer); yield(battle_timer_node, "timeout")
	
	#Finally destroy the card
	var store_fusion_info = ""
	var fallen_monsters : Array = [] #monsters destroyed by this battle that have on_death effects, attacker first
	if card_to_be_destroyed != null:
		store_fusion_info = card_to_be_destroyed.this_card_flags.fusion_type
		
		#Destroying a card wipes it, so on_death effects have to be registered before that
		destroyed_in_last_battle = [attacking_card, card_to_be_destroyed] if two_destroys else [card_to_be_destroyed]
		for destroyed_card in destroyed_in_last_battle:
			var destroyed_by : Node = null
			if two_destroys == false:
				destroyed_by = attacking_card if destroyed_card == defending_card else defending_card
			var fallen_monster = $effects.capture_fallen_monster(destroyed_card, destroyed_by)
			if fallen_monster != null:
				fallen_monsters.append(fallen_monster)
		
		#Check for mutual destruction
		if two_destroys == true:
			destroy_a_card(attacking_card)
		
		destroy_a_card(card_to_be_destroyed)
	
	#Battle scene fadeout
	$battle_visuals/tween_battle.interpolate_property($battle_visuals, "modulate", Color(1,1,1, 1), Color(1,1,1, 0), battle_timer, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
	$battle_visuals/tween_battle.start()
	battle_timer_node.start(battle_timer*2); yield(battle_timer_node, "timeout")
	$battle_visuals/LP_damage.hide()
	hide_guardian_star_boost()
	$battle_visuals.hide()
	
	#Add some extra time for ritual cards that have on_death effects
	if store_fusion_info == "ritual" and CardList.card_list[card_to_be_destroyed.this_card_id].card_name in ["Five-Headed Dragon", "Arcana Knight Joker", "Valkyrion the Magna Warrior", "Lord of the Red", "Paladin of White Dragon", "Paladin of Dark Dragon", "Knight of Armor Dragon", "Chakra", "Demise, Agent of Armageddon", "Demise, King of Armageddon",
																																			"Cyber Angel Natasha", "Cyber Angel Idaten", "Cyber Angel Benten", "Cyber Angel Izana", "Cyber Angel Dakini", "Cyber Angel Vrash"]:
		battle_timer_node.start(3);
		yield(battle_timer_node, "timeout")
	
	#Finish Battle phase in different ways depending on whose turn it is
	if attacking_card.get_parent().get_name().find("player") != -1: #it's players turn
		#print("Back to Player's Main Phase")
		attacking_card.cancel_all_combat_controls() #hide the combat controls for the card that already attacked
		get_node("../").change_field_view() #return back to player's side of the field
		GAME_PHASE = "main_phase"
		
		#Reduce LP as intended
		if defender_stats > attacker_stats: #Reduce from player LP
			if LP_damage >= int(get_node("../user_interface/top_info_box/player_info/lifepoints").get_text()):
				check_for_game_end("player_lp_out")
			change_lifepoints("player", LP_damage)
		else: #Reduce from COM LP
			if LP_damage >= int(get_node("../user_interface/top_info_box/com_info/lifepoints").get_text()):
				check_for_game_end("com_lp_out")
			change_lifepoints("enemy", LP_damage)
			
			#check for return_damage that Enemy will inflict on the player
			if ((CardList.has_effect(defending_card.this_card_id, defending_card, 1, ["return_damage"])) if CardList.has_multiple_effects(defending_card.this_card_id, defending_card) else (CardList.card_list[defending_card.this_card_id].effect.size() > 1 and CardList.card_list[defending_card.this_card_id].effect[1] == "return_damage")):
				$battle_visuals/battle_timer_node.start(0.9); yield($battle_visuals/battle_timer_node, "timeout")
				if LP_damage >= int(get_node("../user_interface/top_info_box/player_info/lifepoints").get_text()):
					check_for_game_end("player_lp_out")
				change_lifepoints("player", LP_damage)
			#check for Relinquished ritual effect
			if fix_for_relinquished_ritual_effect:
				$battle_visuals/battle_timer_node.start(0.9); yield($battle_visuals/battle_timer_node, "timeout")
				if LP_damage >= int(get_node("../user_interface/top_info_box/player_info/lifepoints").get_text()):
					check_for_game_end("player_lp_out")
				change_lifepoints("player", LP_damage)
			
	else:
		#Reduce LP as intended
		if defender_stats > attacker_stats: #Reduce from player LP
			if LP_damage >= int(get_node("../user_interface/top_info_box/com_info/lifepoints").get_text()):
				check_for_game_end("com_lp_out")
			change_lifepoints("enemy", LP_damage)
		else: #Reduce from COM LP
			if LP_damage >= int(get_node("../user_interface/top_info_box/player_info/lifepoints").get_text()):
				check_for_game_end("player_lp_out")
			change_lifepoints("player", LP_damage)
			
			#check for return_damage that player will inflict on the enemy
			if ((CardList.has_effect(defending_card.this_card_id, defending_card, 1, ["return_damage"])) if CardList.has_multiple_effects(defending_card.this_card_id, defending_card) else (CardList.card_list[defending_card.this_card_id].effect.size() > 1 and CardList.card_list[defending_card.this_card_id].effect[1] == "return_damage")):
				$battle_visuals/battle_timer_node.start(0.9); yield($battle_visuals/battle_timer_node, "timeout")
				if LP_damage >= int(get_node("../user_interface/top_info_box/com_info/lifepoints").get_text()):
					check_for_game_end("com_lp_out")
				change_lifepoints("enemy", LP_damage)
			#check for Relinquished ritual effect
			if fix_for_relinquished_ritual_effect:
				$battle_visuals/battle_timer_node.start(0.9); yield($battle_visuals/battle_timer_node, "timeout")
				if LP_damage >= int(get_node("../user_interface/top_info_box/com_info/lifepoints").get_text()):
					check_for_game_end("com_lp_out")
				change_lifepoints("enemy", LP_damage)
	
	#Revert some temporary effects
	if attacking_card.is_visible() and (CardList.has_effect(attacking_card.this_card_id, attacking_card, 1, ["injection_fairy", "clear_vice"]) if CardList.has_multiple_effects(attacking_card.this_card_id, attacking_card) else (CardList.card_list[attacking_card.this_card_id].effect.size() > 1 and CardList.card_list[attacking_card.this_card_id].effect[1] in ["injection_fairy", "clear_vice"])):
		for revert_effect_name in (CardList.get_effect_names(attacking_card.this_card_id, attacking_card) if CardList.has_multiple_effects(attacking_card.this_card_id, attacking_card) else [CardList.card_list[attacking_card.this_card_id].effect[1]]):
			match revert_effect_name:
				#Remove the 3000 ATK boost from Injection Fairy Lily
				"injection_fairy":
					if attacking_card.this_card_flags.atk_up >= 3000:
						 attacking_card.this_card_flags.atk_up -= 3000
						 attacking_card.update_card_information(attacking_card.this_card_id)
				#Goes to Zero
				"clear_vice":
					if attacking_card.this_card_flags.atk_up >= 0:
						attacking_card.this_card_flags.atk_up = 0
						attacking_card.update_card_information(attacking_card.this_card_id)
	if defending_card.is_visible() and ((CardList.has_effect(defending_card.this_card_id, defending_card, 1, ["ehero_core"])) if CardList.has_multiple_effects(defending_card.this_card_id, defending_card) else (CardList.card_list[defending_card.this_card_id].effect.size() > 1 and CardList.card_list[defending_card.this_card_id].effect[1] in ["ehero_core"])):
		match ("ehero_core" if CardList.has_multiple_effects(defending_card.this_card_id, defending_card) else CardList.card_list[defending_card.this_card_id].effect[1]):
			"ehero_core":
				#Remove the attack bonus it gets
				if defending_card.this_card_flags.atk_up >= CardList.card_list[defending_card.this_card_id].atk:
					defending_card.this_card_flags.atk_up -= CardList.card_list[defending_card.this_card_id].atk
					defending_card.update_card_information(defending_card.this_card_id)
	#Revert the Ritual battle effects (atk and def)
	if attacking_card.this_card_flags.fusion_type == "ritual" and CardList.card_list[attacking_card.this_card_id].card_name in ["Blue-Eyes Chaos MAX Dragon", "Gearfried the Swordmaster"]:
		match CardList.card_list[attacking_card.this_card_id].card_name:
			"Blue-Eyes Chaos MAX Dragon":
				attacking_card.this_card_flags.atk_up -= 4000
				attacking_card.update_card_information(attacking_card.this_card_id)
			"Gearfried the Swordmaster":
				var full_atk_on_field = int(attacking_card.get_node("card_design/monster_features/atk_def/atk").text)
				attacking_card.this_card_flags.atk_up -= full_atk_on_field/2
				attacking_card.update_card_information(attacking_card.this_card_id)
	
	#The "change position" effect should happen after battle for both Attacking and Defense
	for battler in [attacking_card, defending_card]:
		if ((CardList.has_effect(battler.this_card_id, battler, 1, ["change_position"])) if CardList.has_multiple_effects(battler.this_card_id, battler) else (CardList.card_list[battler.this_card_id].effect.size() > 1 and CardList.card_list[battler.this_card_id].effect[1] == "change_position")):
			effect_activation(battler, (CardList.find_effect(battler.this_card_id, battler, 1, ["change_position"])[0] if CardList.has_multiple_effects(battler.this_card_id, battler) else CardList.card_list[battler.this_card_id].effect[0]), ["change_position"])
			yield($effects, "effect_fully_executed")
			$battle_visuals/battle_timer_node.start(0.5); yield($battle_visuals/battle_timer_node, "timeout")
	
	#ON_DEATH effects of the monsters destroyed by this battle, after the battle damage
	if fallen_monsters.size() > 0:
		if game_end_defined == false:
			resolving_on_death = true
			GAME_PHASE = "damage_phase" #hold the player's actions until it's done
			$battle_visuals/battle_timer_node.start(0.9); yield($battle_visuals/battle_timer_node, "timeout") #wait for the LP to finish going down
		for fallen_monster in fallen_monsters:
			if game_end_defined: #the battle damage or a previous on_death already ended the duel
				fallen_monster.queue_free()
				continue
			yield($effects.activate_on_death(fallen_monster), "completed")
		if resolving_on_death and GAME_PHASE == "damage_phase" and attacking_card.get_parent().get_name().find("player") != -1: #it's players turn
			GAME_PHASE = "main_phase"
		resolving_on_death = false
	
	#Reset these to null
	card_ready_to_attack = null
	card_ready_to_defend = null
	
	#Emit signal at the end of battle
	check_for_game_end() #one final check, just to be sure
	emit_signal("battle_finished")

func _on_direct_attack_area_button_up():
	#prevent direct attacks on first turn
	if $player_logic.turn_count <= 1:
		return
	
	#prevent clicking for a direct outside of the battle phase
	if GAME_PHASE != "selecting_combat_target":
		return
	if GAME_PHASE == "damage_phase":
		return
	
	#Check if the player can direct attack the enemy (only when 0 monsters on the field)
	var enemy_monsters_on_field : int = 0
	for i in range(5):
		if get_node("../duel_field/enemy_side_zones/monster_" + String(i)).is_visible():
			enemy_monsters_on_field += 1
			break
	
	if enemy_monsters_on_field == 0 or ((CardList.has_effect(card_ready_to_attack.this_card_id, card_ready_to_attack, 1, ["can_direct", "toon"])) if CardList.has_multiple_effects(card_ready_to_attack.this_card_id, card_ready_to_attack) else (CardList.card_list[card_ready_to_attack.this_card_id].effect.size() > 1 and CardList.card_list[card_ready_to_attack.this_card_id].effect[1] in ["can_direct", "toon"])):
		if ((CardList.has_effect(card_ready_to_attack.this_card_id, card_ready_to_attack, 1, ["toon"])) if CardList.has_multiple_effects(card_ready_to_attack.this_card_id, card_ready_to_attack) else (CardList.card_list[card_ready_to_attack.this_card_id].effect.size() > 1 and CardList.card_list[card_ready_to_attack.this_card_id].effect[1] == "toon")):
			effect_activation(card_ready_to_attack, "on_attack", ["toon"])
		do_direct_attack(card_ready_to_attack)
	else:
		print("can't direct attack")

func do_direct_attack(attacking_card):
	GAME_PHASE = "damage_phase"
	
	#Basically a clone of do_battle() with all the references to a defending card being invisible
	if attacking_card.this_card_flags.has_battled == true:
		return #failsafe to prevent cards from battling more than once
	
#	#Check for Flip Effects before battle
#	if attacking_card.this_card_flags.is_facedown == true and CardList.card_list[attacking_card.this_card_id].effect.size() > 0 and CardList.card_list[attacking_card.this_card_id].effect[0] in ["on_flip", "on_summon"] and attacking_card.this_card_flags.has_activated_effect == false:
#		match CardList.card_list[attacking_card.this_card_id].effect[0]:
#			"on_flip":
#				effect_activation(attacking_card, "on_flip")
#			"on_summon":
#				attacking_card.this_card_flags.is_facedown = false
#				effect_activation(attacking_card, "on_summon")
#		yield($effects, "effect_fully_executed")
#		$battle_visuals/battle_timer_node.start(0.3); yield($battle_visuals/battle_timer_node, "timeout")
	
	#Catch end of Flip Effect
	if not attacking_card.is_visible():
		emit_signal("battle_finished")
		return #battle logic has to stop since one of the involveds in battle is no longer on the field
	
	var battle_timer_node = $battle_visuals/battle_timer_node
	var battle_timer : float = 0.2 #in seconds
	
	#Set the attacker flags
	attacking_card.this_card_flags.has_battled = true
	attacking_card.get_node("card_design/darken_card").show()
	attacking_card.this_card_flags.is_facedown = false
	attacking_card.update_card_information(attacking_card.this_card_id)
	
	#For multiple attackers that still didn't do it's second attack, hide the darken indicator
	if ((CardList.has_effect(attacking_card.this_card_id, attacking_card, 1, ["multiple_attacker"])) if CardList.has_multiple_effects(attacking_card.this_card_id, attacking_card) else (CardList.card_list[attacking_card.this_card_id].effect.size() > 1 and CardList.card_list[attacking_card.this_card_id].effect[1] == "multiple_attacker")) and attacking_card.this_card_flags.multiple_attacks == 0:
		attacking_card.get_node("card_design/darken_card").hide()
	
	#Check for on_attack effects right before battle starts ("halve_atk" needs an attacked monster)
	if ((CardList.get_triggered_effects(attacking_card.this_card_id, attacking_card, ["on_attack"], [], ["piercing", "halve_atk"]).size() > 0) if CardList.has_multiple_effects(attacking_card.this_card_id, attacking_card) else (CardList.card_list[attacking_card.this_card_id].effect.size() > 0 and CardList.card_list[attacking_card.this_card_id].effect[0] == "on_attack" and not CardList.card_list[attacking_card.this_card_id].effect[1] in ["piercing", "halve_atk"])):
		effect_activation(attacking_card, "on_attack", [], ["piercing", "halve_atk"])
		yield($effects, "effect_fully_executed")
		$battle_visuals/battle_timer_node.start(0.3); yield($battle_visuals/battle_timer_node, "timeout")
	#Check for Ritual Monsters Attack effects
	if attacking_card.this_card_flags.fusion_type == "ritual" and CardList.card_list[attacking_card.this_card_id].card_name in ["Blue-Eyes Chaos MAX Dragon", "Gearfried the Swordmaster"]:
		effect_activation(attacking_card, "on_attack")
		yield($effects, "effect_fully_executed")
		$battle_visuals/battle_timer_node.start(0.3); yield($battle_visuals/battle_timer_node, "timeout")
		
	#Catch end of Attack Effect
	if not attacking_card.is_visible():
		emit_signal("battle_finished")
		return #battle logic has to stop since at least one of the involveds in battle is no longer on the field
	
	#Check for Trap Card activations before battle
	var fell_into_trap : Node = check_for_trap_cards(attacking_card)
	if fell_into_trap != null:
		card_ready_to_attack = attacking_card
		effect_activation(fell_into_trap, "on_flip")
		yield($effects, "effect_fully_executed")
		
#		#Set the attacker flags
#		attacking_card.this_card_flags.has_battled = true
#		attacking_card.get_node("card_design/darken_card").show()
#		attacking_card.this_card_flags.is_facedown = false
#		attacking_card.update_card_information(attacking_card.this_card_id)
#
#		#For multiple attackers that still didn't do it's second attack, hide the darken indicator
#		if CardList.card_list[attacking_card.this_card_id].effect.size() > 1 and CardList.card_list[attacking_card.this_card_id].effect[1] == "multiple_attacker" and attacking_card.this_card_flags.multiple_attacks == 0:
#			attacking_card.get_node("card_design/darken_card").hide()
		
		check_for_camera_movement_on_effect_return(attacking_card)
		
		#Check if the trap won't stop battle. By default it does.
		if CardList.card_list[fell_into_trap.this_card_id].effect.size() > 1 and typeof(CardList.card_list[fell_into_trap.this_card_id].effect[1]) == TYPE_STRING and CardList.card_list[fell_into_trap.this_card_id].effect[1] == "non_interrupt_battle":
			pass
		else:
			emit_signal("battle_finished")
			return #battle logic is stopped, since most traps will AT LEAST negate the attack (can do more, but that's on effects.gd to solve)
	
	#First thing is to update the cards involved in battle so I can use them as references for calculations and stuff
	$battle_visuals/visual_cardA.this_card_flags = attacking_card.this_card_flags
	$battle_visuals/visual_cardA.update_card_information(attacking_card.this_card_id)
	
	#Calculation and logic
	var attacker_stats : int = int($battle_visuals/visual_cardA.get_node("card_design/monster_features/atk_def/atk").get_text())
	var LP_damage : int = attacker_stats
	var LP_position : Vector2 = Vector2(696, 21)
	
	#RESET ANIMATION STUFF BEFORE STARTING
	$battle_visuals.modulate = Color(1,1,1,1)
	$battle_visuals/visual_cardA.modulate = Color(1,1,1,1)
	$battle_visuals/darken_screen.modulate  = Color(1,1,1,0)
	$battle_visuals/LP_damage.modulate = Color(1,1,1,0)
	
	#Do all the animations of this battle
	$battle_visuals/visual_cardA/card_design/card_back.show()
	$battle_visuals/visual_cardB/card_design.hide()
	$battle_visuals.show()
	
	#First the black background fade in
	$battle_visuals/tween_battle.interpolate_property($battle_visuals/darken_screen, "modulate", Color(1,1,1, 0), Color(1,1,1, 1), battle_timer, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
	$battle_visuals/tween_battle.start()
	battle_timer_node.start(battle_timer*1.5); yield(battle_timer_node, "timeout")
	
	#The card flip
	SoundControl.play_sound("poc_move")
	$battle_visuals/tween_battle.interpolate_property($battle_visuals/visual_cardA, "rect_scale", Vector2(1.4, 1.4), Vector2(0.1, 1.4), battle_timer, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
	$battle_visuals/tween_battle.start()
	battle_timer_node.start(battle_timer); yield(battle_timer_node, "timeout")
	$battle_visuals/visual_cardA/card_design/card_back.hide()
	$battle_visuals/tween_battle.interpolate_property($battle_visuals/visual_cardA, "rect_scale", Vector2(0.1, 1.4), Vector2(1.4, 1.4), battle_timer, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
	$battle_visuals/tween_battle.start()
	battle_timer_node.start(battle_timer); yield(battle_timer_node, "timeout")
	
	#The attacking movements
	SoundControl.play_sound("poc_attack")
	$battle_visuals/tween_battle.interpolate_property($battle_visuals/visual_cardA, "rect_position:x", $battle_visuals/visual_cardA.rect_position.x, $battle_visuals/visual_cardA.rect_position.x + 120, battle_timer, Tween.TRANS_QUINT, Tween.EASE_IN_OUT)
	$battle_visuals/tween_battle.start()
	battle_timer_node.start(battle_timer); yield(battle_timer_node, "timeout")
	$battle_visuals/tween_battle.interpolate_property($battle_visuals/visual_cardA, "rect_position:x", $battle_visuals/visual_cardA.rect_position.x, $battle_visuals/visual_cardA.rect_position.x - 120, battle_timer, Tween.TRANS_QUINT, Tween.EASE_IN_OUT)
	$battle_visuals/tween_battle.start()
	battle_timer_node.start(battle_timer); yield(battle_timer_node, "timeout")
	
	#Show Lifepoint Damage
	if LP_damage > 0:
		$battle_visuals/LP_damage.text = "-" + String(LP_damage)
		$battle_visuals/LP_damage.rect_position = LP_position
		$battle_visuals/LP_damage.show()
		$battle_visuals/tween_battle.interpolate_property($battle_visuals/LP_damage, "modulate", Color(1,1,1, 0), Color(1,1,1, 1), battle_timer, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
		$battle_visuals/tween_battle.start()
	battle_timer_node.start(battle_timer*2); yield(battle_timer_node, "timeout")
	if LP_damage > 0:
		$battle_visuals/tween_battle.interpolate_property($battle_visuals/LP_damage, "modulate", Color(1,1,1, 1), Color(1,1,1, 0), battle_timer, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
		$battle_visuals/tween_battle.start()
	battle_timer_node.start(battle_timer); yield(battle_timer_node, "timeout")
	
	#Battle scene fadeout
	$battle_visuals/tween_battle.interpolate_property($battle_visuals, "modulate", Color(1,1,1, 1), Color(1,1,1, 0), battle_timer, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
	$battle_visuals/tween_battle.start()
	battle_timer_node.start(battle_timer*2); yield(battle_timer_node, "timeout")
	$battle_visuals/LP_damage.hide()
	$battle_visuals.hide()
	
	#Finish Battle phase in different ways depending on whose turn it is
	if attacking_card.get_parent().get_name().find("player") != -1: #it's players turn
		if LP_damage >= int(get_node("../user_interface/top_info_box/com_info/lifepoints").get_text()):
			check_for_game_end("com_lp_out")
		change_lifepoints("enemy", LP_damage)
		
		#print("Back to Player's Main Phase")
		attacking_card.cancel_all_combat_controls() #hide the combat controls for the card that already attacked
		get_node("../").change_field_view() #return back to the other side of the field
		GAME_PHASE = "main_phase"
	else:
		if LP_damage >= int(get_node("../user_interface/top_info_box/player_info/lifepoints").get_text()):
			check_for_game_end("player_lp_out")
		change_lifepoints("player", LP_damage)
		
		#print("Back to Enemy's Main Phase")
		GAME_PHASE = "enemy_main_phase"
	
	#Revert some temporary effects
	if attacking_card.is_visible() and (CardList.has_effect(attacking_card.this_card_id, attacking_card, 1, ["injection_fairy", "clear_vice"]) if CardList.has_multiple_effects(attacking_card.this_card_id, attacking_card) else (CardList.card_list[attacking_card.this_card_id].effect.size() > 1 and CardList.card_list[attacking_card.this_card_id].effect[1] in ["injection_fairy", "clear_vice"])):
		for revert_effect_name in (CardList.get_effect_names(attacking_card.this_card_id, attacking_card) if CardList.has_multiple_effects(attacking_card.this_card_id, attacking_card) else [CardList.card_list[attacking_card.this_card_id].effect[1]]):
			match revert_effect_name:
				#Remove the 3000 ATK boost from Injection Fairy Lily
				"injection_fairy":
					if attacking_card.this_card_flags.atk_up >= 3000:
						 attacking_card.this_card_flags.atk_up -= 3000
						 attacking_card.update_card_information(attacking_card.this_card_id)
				#Goes to Zero
				"clear_vice":
					if attacking_card.this_card_flags.atk_up >= 0:
						attacking_card.this_card_flags.atk_up = 0
						attacking_card.update_card_information(attacking_card.this_card_id)
	#Revert the Ritual battle effects
	if attacking_card.this_card_flags.fusion_type == "ritual" and CardList.card_list[attacking_card.this_card_id].card_name in ["Blue-Eyes Chaos MAX Dragon", "Gearfried the Swordmaster"]:
		match CardList.card_list[attacking_card.this_card_id].card_name:
			"Blue-Eyes Chaos MAX Dragon":
				attacking_card.this_card_flags.atk_up -= 4000
				attacking_card.update_card_information(attacking_card.this_card_id)
			"Gearfried the Swordmaster":
				var full_atk_on_field = int(attacking_card.get_node("card_design/monster_features/atk_def/atk").text)
				attacking_card.this_card_flags.atk_up -= full_atk_on_field/2
				attacking_card.update_card_information(attacking_card.this_card_id)
	
	check_for_game_end()
	
	#Emit signal at the end of battle
	emit_signal("battle_finished")

#---------------------------------------------------------------------------------------------------
var LP_info_node : Node
var waboku_protection = false
func change_lifepoints(target : String, LP_damage : int, adding = false):
	if LP_damage <= 0:
		return
	
	#If adding is true, ignore waboku_protection and have lifepoints go up
	if waboku_protection == true and adding == false:
		return
	
	var tween_LP : Node = get_node("../user_interface/top_info_box/tween_LP")
	var constant_timer : float = clamp(LP_damage * 0.05, 0.2, 0.8)
	match target:
		"player": LP_info_node = get_node("../user_interface/top_info_box/player_info/lifepoints")
		"enemy": LP_info_node = get_node("../user_interface/top_info_box/com_info/lifepoints")
		_: print("no target to change lifepoints.")
	
	if adding == true: LP_damage = -LP_damage #just inver the signal, math does the rest
	var LP_result = clamp(int(LP_info_node.get_text()) - LP_damage, 0, 9999)
	
	tween_LP.interpolate_method(self, "LP_method_for_tween", int(LP_info_node.get_text()), LP_result, constant_timer, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
	tween_LP.start()
	
	if LP_result <= 0:
		if target == "enemy": target = "com"
		check_for_game_end(target + "_lp_out")

func LP_method_for_tween(value : int):
	LP_info_node.text = String(value)

#---------------------------------------------------------------------------------------------------
func check_for_camera_movement_on_effect_return(attacking_card : Node):
	if attacking_card.get_parent().get_name().find("player") != -1: #it's players turn
		attacking_card.cancel_all_combat_controls() #hide the combat controls for the card that already attacked
		get_node("../").change_field_view() #return back to the other side of the field
		GAME_PHASE = "main_phase"

#---------------------------------------------------------------------------------------------------
var game_end_defined = false
func check_for_game_end(optional_passed_condition : String = "nothing"):
	#Check for game end only if game_ended hasn't been triggered yet 
	if game_end_defined == true:
		return
	
	#COM will always have the losing priority over player
	var game_loser : String = "" #COM or Player
	var horakhty : String = "" 
	
	#Basic loss by LifePoints reaching 0
	if int(self.get_parent().get_node("user_interface/top_info_box/com_info/lifepoints").get_text()) == 0 or optional_passed_condition == "com_lp_out":
		game_loser = "COM"
	elif int(self.get_parent().get_node("user_interface/top_info_box/player_info/lifepoints").get_text()) == 0 or optional_passed_condition == "player_lp_out":
		game_loser = "player"
	
	#Loss by deck out
	if $enemy_logic.enemy_deck.size() <= 0 or optional_passed_condition == "COM_deck_out":
		game_loser = "COM"
	elif $player_logic.player_deck.size() <= 0 or optional_passed_condition == "PLAYER_deck_out":
		game_loser = "player"
	
	#DEBUG menu testing stuff
	if optional_passed_condition == "DEBUG_END_DUEL":
		game_loser = "COM"
		
	#Horakhty win condition that guarantees S rank always
	if optional_passed_condition == "horakhty":
		game_loser = "COM"
		horakhty = "horakhty_won"
	
	#Forfeit button on side_menu
	if optional_passed_condition == "player_forfeit":
		game_loser = "player"
	
	#Decide what to do next
	var reward_scene
	if game_loser != "":
		game_end_defined = true
		reward_scene = get_node("../reward_scene")
		
		match game_loser:
			"COM": #COM lost, go to the rewards screen
				#Pass ahead the important information for Rewards calculations
				reward_scene.duel_winner = "player"
				reward_scene.duel_deck_count = $player_logic.player_deck.size()
				reward_scene.duel_fusion_count = $player_logic.fusion_count
				reward_scene.duel_effect_count = $player_logic.effect_count
				reward_scene.duel_spelltrap_count = $player_logic.spelltrap_count
				reward_scene.defeated_duelist = PlayerData.going_to_duel
				
				reward_scene.final_turn_count = int(self.get_parent().get_node("user_interface/top_info_box/field_info/turn").get_text().split(" ")[1])
				reward_scene.final_player_LP = int(self.get_parent().get_node("user_interface/top_info_box/player_info/lifepoints").get_text())
				var total_field_atk = 0
				for i in range(5):
					var checking_node = self.get_parent().get_node("duel_field/player_side_zones/monster_" + String(i))
					if checking_node.is_visible():
						total_field_atk += int(checking_node.get_node("card_design/monster_features/atk_def/atk").get_text())
				reward_scene.final_field_atk = total_field_atk
				if horakhty == "horakhty_won":
					reward_scene.duel_winner = "player"
					reward_scene.defeated_duelist = PlayerData.going_to_duel
					reward_scene.horakhty_condition = true
			
			"player": #Player lost, go to game over screen
				#Stop COM turn
				$enemy_logic.enemy_end_turn()
				
				reward_scene.duel_winner = "COM"
			
			_: #no one lost yet, do nothing
				return
		
		#Go to the reward scene
		reward_scene.start_reward_scene()
		
		return "endscreen"













