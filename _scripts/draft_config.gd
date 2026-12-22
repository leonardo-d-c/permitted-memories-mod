extends Reference

#===================================================================================================
# DRAFT MODE CONFIGURATION
#===================================================================================================
#Every tunable value of Draft Mode lives here, so the rules can be changed without touching the
#draft logic (draft_mode.gd) or the screens (draft_scene.gd, draft_tournament.gd).
#
#To make a different draft format later (special events, other pools, ranked...), copy this file,
#change the values, and pass the new config to DraftMode.start_new_draft(config). Every draft
#session stores the values it was created with, so changing this file never breaks a draft that
#is already in progress.
#===================================================================================================

#Name saved with the session, useful once there are several formats
const FORMAT_ID : String = "standard"

#---------------------------------------------------------------------------------------------------
# Drafting
#---------------------------------------------------------------------------------------------------
#How many cards are offered in each round (the player keeps 1 of them)
const CARDS_PER_SELECTION : int = 3

#How many cards the drafted deck has. One pick per round, so this is also the number of rounds.
const DECK_SIZE : int = 40

#Max copies of the same card in a drafted deck. Once a deck has this many, the card is no longer offered.
#Cards in CardList.deck_limited_ids follow the normal deck rule instead (max 1 copy).
const MAX_COPIES_PER_CARD : int = 3

#Chance (in %) of each offered card being of each rarity. They don't need to add up to 100:
#they are used as weights. A rarity with no cards left to offer has its chance shared among the others.
const RARITY_WEIGHTS : Dictionary = {
	"C"  : 25,
	"R"  : 59.5,
	"SR" : 12,
	"UR" : 3,
	"MR" : 0.5, #Mega Rare = the overframe version of a card (only cards with an overframe, see overframes.gd)
}

#---------------------------------------------------------------------------------------------------
# Card pool
#---------------------------------------------------------------------------------------------------
#The pool is every card that appears in any NPC's drop list in npc_decks.gd. A card's rarity is the
#one most NPCs list it under (ties go to the higher rarity).

#Card IDs that are never offered in the draft, e.g. ["01810", "01811"]
const EXCLUDED_CARD_IDS : Array = []

#Card IDs added to the pool even if no NPC lists them, with the rarity to use, e.g. {"00001": "R"}
const EXTRA_CARDS : Dictionary = {}

#Force a card's rarity in the draft, e.g. {"00240": "UR"}
const RARITY_OVERRIDES : Dictionary = {}

#Only use the drop lists of these NPCs to build the pool. Empty = every NPC.
const POOL_FROM_NPCS : Array = []

#---------------------------------------------------------------------------------------------------
# Tournament
#---------------------------------------------------------------------------------------------------
#How many NPCs the player has to beat in a row
const TOURNAMENT_OPPONENTS : int = 5

#NPCs that are never picked as opponents (same ones the regular tournament leaves out)
const EXCLUDED_OPPONENTS : Array = ["tenma", "nitemare", "nightshroud"]

#---------------------------------------------------------------------------------------------------
# NPC drafting intelligence
#---------------------------------------------------------------------------------------------------
#0.0 = picks completely at random, 1.0 = always picks the card it rates highest.
#The first opponent uses the MIN value, the last one the MAX, the others are in between.
const NPC_INTELLIGENCE_MIN : float = 0.2
const NPC_INTELLIGENCE_MAX : float = 0.95

#How much an NPC likes each thing when rating a card (see DraftMode.rate_card_for_npc)
const NPC_WEIGHTS : Dictionary = {
	"stat_value"        : 1.0,   #the monster's best stat (ATK, or DEF * 0.8)
	"effect_bonus"      : 250,   #monsters with an effect
	"fusion_bonus"      : 0.35,  #multiplied by the ATK gained by each fusion possible with the cards it already has
	"fusion_bonus_cap"  : 1800,  #max fusion bonus per card
	"spell_base"        : 1500,  #base rating of a spell/trap
	"equip_per_monster" : 45,    #equips are better with more monsters already drafted
	"ideal_monster_ratio" : 0.75,#share of monsters an NPC aims for in its deck
	"balance_penalty"   : 1200,  #rating lost by a card type the deck already has too much of
	"random_noise"      : 350,   #random value added to every rating, so decks are never the same
}

#---------------------------------------------------------------------------------------------------
# Rewards
#---------------------------------------------------------------------------------------------------
#Starchips given for each rewarded copy that doesn't fit in the trunk (trunk max is 3 per card),
#same as the regular duel rewards
const STARCHIPS_PER_OVERFLOW_COPY : int = 10

#---------------------------------------------------------------------------------------------------
#Everything above as a Dictionary, stored inside each draft session
static func as_dictionary() -> Dictionary:
	return {
		"format_id" : FORMAT_ID,
		"cards_per_selection" : CARDS_PER_SELECTION,
		"deck_size" : DECK_SIZE,
		"max_copies_per_card" : MAX_COPIES_PER_CARD,
		"rarity_weights" : RARITY_WEIGHTS.duplicate(),
		"excluded_card_ids" : EXCLUDED_CARD_IDS.duplicate(),
		"extra_cards" : EXTRA_CARDS.duplicate(),
		"rarity_overrides" : RARITY_OVERRIDES.duplicate(),
		"pool_from_npcs" : POOL_FROM_NPCS.duplicate(),
		"tournament_opponents" : TOURNAMENT_OPPONENTS,
		"excluded_opponents" : EXCLUDED_OPPONENTS.duplicate(),
		"npc_intelligence_min" : NPC_INTELLIGENCE_MIN,
		"npc_intelligence_max" : NPC_INTELLIGENCE_MAX,
		"npc_weights" : NPC_WEIGHTS.duplicate(),
		"starchips_per_overflow_copy" : STARCHIPS_PER_OVERFLOW_COPY,
	}
