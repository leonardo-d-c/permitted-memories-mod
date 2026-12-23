extends Node

#Pool of general cards to be used for basic deck building and duel rewards
var general_card_pool = ["00000", "00001", "00002", "00003", "00004", "00005", "00006", "00008", "00009", "00010", "00011", "00014", "00015", "00016", "00018", "00019", "00020", "00021", "00022", "00023", "00024", "00025", "00026", "00027", "00030", "00031", "00032", "00036", "00037", "00038", "00039", "00041", "00042", "00043", "00044", "00046", "00047", "00048", "00049", "00051", "00052", "00053", "00056", "00057", "00058", "00060", "00061", "00062", "00064", "00065", "00069", "00070", "00077", "00078", "00081", "00082", "00083", "00084", "00085", "00086", "00087", "00088", "00089", "00090", "00091", "00092", "00093", "00094", "00095", "00096", "00097", "00098", "00099", "00100", "00105", "00106", "00107", "00108", "00109", "00110", "00111", "00112", "00113", "00114", "00115", "00116", "00121", "00122", "00123", "00124", "00125", "00126", "00127", "00128", "00129", "00130", "00131", "00132", "00133", "00134", "00135", "00136", "00137", "00138", "00139", "00140", "00141", "00142", "00143", "00146", "00147", "00148", "00149", "00150", "00151", "00152", "00153", "00163", "00167", "00169", "00172", "00173", "00175", "00176", "00180", "00181", "00184", "00185", "00186", "00191", "00192", "00196", "00197", "00198", "00199", "00200", "00201", "00202", "00203", "00204", "00205", "00206", "00207", "00208", "00209", "00210", "00215", "00220", "00221", "00222", "00223", "00224", "00225", "00226", "00227", "00228", "00229", "00230", "00237", "00247", "00248", "00250", "00251", "00253", "00254", "00255", "00260", "00261", "00262", "00267", "00268", "00269", "00274", "00275", "00276", "00281", "00282", "00283", "00284", "00285", "00286", "00287", "00288", "00289", "00290", "00291", "00292", "00299", "00302", "00305", "00308", "00311", "00314", "00319", "00322", "00323", "00324", "00325", "00326", "00327", "00328", "00329", "00330", "00331", "00332", "00335", "00336", "00337", "00338", "00339", "00343", "00350", "00351", "00354", "00356", "00364", "00365", "00366", "00370", "00371", "00374", "00377", "00382", "00387", "00391", "00394", "00407", "00410", "00417", "00419", "00420", "00422", "00440", "00441", "00442", "00443", "00445", "00446", "00447", "00457", "00458", "00465", "00466", "00467", "00468", "00469", "00470", "00472", "00473", "00474", "00475", "00476", "00477", "00478", "00479", "00480", "00481", "00482", "00507", "00508", "00509", "00512", "00513", "00514", "00516", "00518", "00522", "00523", "00530", "00531", "00532", "00533", "00541", "00542", "00543", "00545", "00546", "00547", "00548", "00568", "00571", "00574", "00577", "00578", "00579", "00586", "00588", "00590", "00591", "00592", "00595", "00596", "00597", "00599", "00601", "00602", "00613", "00615", "00624", "00625", "00626", "00653", "00654", "00655", "00656", "00663", "00669", "00670", "00671", "00672", "00673", "00674", "00675", "00676", "00677", "00678", "00679", "00727", "00749", "00752", "00753", "00754", "00755", "00756", "00795", "00796", "00815", "00849", "00864", "00865", "00866", "00867", "00869", "00878", "00879", "00881", "00882", "00917", "00918", "00928", "00929", "00930", "00935", "00940", "00943", "00958", "00964", "00966", "00992", "01002", "01030", "01036", "01037", "01039", "01055", "01056", "01062", "01063", "01065", "01286", "01112", "01118", "01122", "01126", "01127", "01129", "01133", "01134", "01140", "01145", "01146", "01147", "01150", "01161", "01162", "01166", "01167", "01172", "01186", "01193", "01196", "01199", "01198", "01212", "01213", "01216", "01217", "01218", "01223", "01254", "01255", "01257", "01260", "01261", "01263", "01264", "01271", "01272", "01297", "01307", "01308", "01318", "01334", "01342", "01343", "01344", "01354", "01355", "01356", "01358", "01359", "01368", "01370", "01371", "01372", "01373", "01376", "01378", "01379", "01382", "01384", "01386", "01388", "01391", "01410", "01411", "01416"]

#Cards a deck can only have 1 copy of (Exodia pieces and a few others)
var deck_limited_ids = ["01604", "01631", "01579", "01810", "01811", "01812", "01813", "01814"]

#MULTIPLE EFFECTS (OVERFRAMES ONLY)
#Every card keeps its normal "effect", like ["on_summon", "friends_power_up", 300].
#A card can also have an optional "overframe_effect". Only the overframe version of the card uses it, and it can be
#one effect or a list of effects, like [["on_summon", "friends_power_up", 300], ["on_attack", "piercing"]].
#Normal and alternate versions always use "effect", which can't hold a list of effects (it's ignored, with a warning).
#Cards that don't use "overframe_effect" keep running the original code everywhere.
#
#'variant' in the helpers below is the duel card node (its overframe flag is checked) or a bool (true = overframe).
const OVERFRAME_EFFECT_KEY : String = "overframe_effect"

func _ready():
	for card_id in card_list.keys():
		if is_effect_list(card_list[card_id].effect):
			print("WARNING: card ", card_id, " has a list of effects in \"effect\". Multiple effects only work in \"overframe_effect\", so this card's effect is ignored.")

func is_effect_list(effect : Array) -> bool:
	return effect.size() > 0 and typeof(effect[0]) == TYPE_ARRAY

func is_overframe_variant(variant) -> bool:
	if typeof(variant) == TYPE_BOOL:
		return variant
	if typeof(variant) == TYPE_OBJECT and variant != null:
		if "this_card_variant" in variant: #deck builder, drop lists, rewards, shop and draft cards keep it in this variable
			return variant.this_card_variant == AltCards.VARIANT_OF
		return AltCards.node_variant(variant) == AltCards.VARIANT_OF #duel cards keep it in their flags
	return false

#True when this card's effects must be read with the helpers below instead of the original code:
#an overframe with its own "overframe_effect", or a (wrongly) declared list in "effect"
func has_multiple_effects(card_id : String, variant = null) -> bool:
	var entry : Dictionary = card_list[card_id]
	if entry.has(OVERFRAME_EFFECT_KEY) and is_overframe_variant(variant):
		return true
	return is_effect_list(entry.effect)

#Always returns a list of effects: [] for no effect, [effect] for a single effect
func get_effects(card_id : String, variant = null) -> Array:
	var entry : Dictionary = card_list[card_id]
	var effect : Array
	if entry.has(OVERFRAME_EFFECT_KEY) and is_overframe_variant(variant):
		effect = entry[OVERFRAME_EFFECT_KEY]
	else:
		effect = entry.effect
		if is_effect_list(effect):
			return [] #lists of effects are only for overframes
	if is_effect_list(effect):
		return effect
	if effect.size() == 0:
		return []
	return [effect]

#First effect of the card whose value at 'slot' is one of 'values' (and whose trigger matches, if given). [] if none.
func find_effect(card_id : String, variant, slot : int, values : Array, trigger = null) -> Array:
	for effect in get_effects(card_id, variant):
		if effect.size() > slot and values.has(effect[slot]) and (trigger == null or effect[0] == trigger):
			return effect
	return []

func has_effect(card_id : String, variant, slot : int, values : Array, trigger = null) -> bool:
	return find_effect(card_id, variant, slot, values, trigger).size() > 0

#The names (slot 1) of all the card's effects, in order
func get_effect_names(card_id : String, variant = null) -> Array:
	var names : Array = []
	for effect in get_effects(card_id, variant):
		if effect.size() > 1:
			names.append(effect[1])
	return names

#Effects of the card with one of the given triggers, in the order they are listed.
#'only_names' keeps only effects named in it (slot 1), 'skip_names' removes effects named in it.
func get_triggered_effects(card_id : String, variant, triggers : Array, only_names : Array = [], skip_names : Array = []) -> Array:
	var result : Array = []
	for effect in get_effects(card_id, variant):
		if effect.size() == 0 or not triggers.has(effect[0]):
			continue
		var effect_name = effect[1] if effect.size() > 1 else null
		if only_names.size() > 0 and not only_names.has(effect_name):
			continue
		if skip_names.has(effect_name):
			continue
		result.append(effect)
	return result

const card_list = {
  "00000": {
	"card_name": "Shiny Black \"C\" Squadder",
	"attribute": "earth",
	"level": 4,
	"atk": 2000,
	"def": 0,
	"type": "insect",
	"count_as": "warrior",
	"effect": [],
	"passcode": "04148264"
  },
  "00001": {
	"card_name": "Dragon Statue",
	"attribute": "earth",
	"level": 3,
	"atk": 1100,
	"def": 900,
	"type": "warrior",
	"count_as": "dragon",
	"effect": [],
	"passcode": "09197735"
  },
  "00002": {
	"card_name": "Dragoness the Wicked Knight",
	"attribute": "wind",
	"level": 3,
	"atk": 1200,
	"def": 900,
	"type": "warrior",
	"count_as": "dragon",
	"effect": [],
	"passcode": "70681994"
  },
  "00003": {
	"card_name": "D. Human",
	"attribute": "earth",
	"level": 4,
	"atk": 1300,
	"def": 1100,
	"type": "warrior",
	"count_as": null,
	"effect": [],
	"passcode": "81057959"
  },
  "00004": {
	"card_name": "Sword Arm of Dragon",
	"attribute": "earth",
	"level": 6,
	"atk": 1750,
	"def": 2030,
	"type": "dinosaur",
	"count_as": "dragon",
	"effect": [],
	"passcode": "13069066"
  },
  "00005": {
	"card_name": "Charubin the Fire Knight",
	"attribute": "fire",
	"level": 3,
	"atk": 1100,
	"def": 800,
	"type": "pyro",
	"count_as": "warrior",
	"effect": [],
	"passcode": "37421579"
  },
  "00006": {
	"card_name": "Flame Swordsman",
	"attribute": "fire",
	"level": 5,
	"atk": 1800,
	"def": 1600,
	"type": "warrior",
	"count_as": "pyro",
	"effect": [],
	"passcode": "45231177"
  },
  "00007": {
	"card_name": "Vermillion Sparrow",
	"attribute": "fire",
	"level": 5,
	"atk": 1900,
	"def": 1500,
	"type": "pyro",
	"count_as": null,
	"effect": [],
	"passcode": "35752363"
  },
  "00008": {
	"card_name": "Zombie Warrior",
	"attribute": "dark",
	"level": 3,
	"atk": 1200,
	"def": 900,
	"type": "zombie",
	"count_as": "warrior",
	"effect": [],
	"passcode": "31339260"
  },
  "00009": {
	"card_name": "Armored Zombie",
	"attribute": "dark",
	"level": 3,
	"atk": 1500,
	"def": 0,
	"type": "zombie",
	"count_as": "warrior",
	"effect": [],
	"passcode": "20277860"
  },
  "00010": {
	"card_name": "Koumori Dragon",
	"attribute": "dark",
	"level": 4,
	"atk": 1500,
	"def": 1200,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "67724379"
  },
  "00011": {
	"card_name": "Dragon Zombie",
	"attribute": "dark",
	"level": 3,
	"atk": 1600,
	"def": 0,
	"type": "zombie",
	"count_as": "dragon",
	"effect": [],
	"passcode": "66672569"
  },
  "00012": {
	"card_name": "Skelgon",
	"attribute": "dark",
	"level": 6,
	"atk": 1700,
	"def": 1900,
	"type": "zombie",
	"count_as": "dragon",
	"effect": [],
	"passcode": "32355828"
  },
  "00013": {
	"card_name": "Curse of Dragon",
	"attribute": "dark",
	"level": 5,
	"atk": 2000,
	"def": 1500,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "28279543"
  },
  "00014": {
	"card_name": "Celtic Guardian",
	"attribute": "earth",
	"level": 4,
	"atk": 1400,
	"def": 1200,
	"type": "warrior",
	"count_as": "fairy",
	"effect": [],
	"passcode": "91152256"
  },
  "00015": {
	"card_name": "Tiger Axe",
	"attribute": "earth",
	"level": 4,
	"atk": 1300,
	"def": 1100,
	"type": "beast-warrior",
	"count_as": null,
	"effect": [],
	"passcode": "49791927"
  },
  "00016": {
	"card_name": "Spike Seadra",
	"attribute": "water",
	"level": 5,
	"atk": 1600,
	"def": 1300,
	"type": "sea serpent",
	"count_as": "dragon",
	"effect": [],
	"passcode": "85326399"
  },
  "00017": {
	"card_name": "Kairyu-Shin",
	"attribute": "water",
	"level": 5,
	"atk": 1800,
	"def": 1500,
	"type": "sea serpent",
	"count_as": "dragon",
	"effect": [],
	"passcode": "76634149"
  },
  "00018": {
	"card_name": "Wood Remains",
	"attribute": "dark",
	"level": 3,
	"atk": 1000,
	"def": 900,
	"type": "zombie",
	"count_as": "plant",
	"effect": [],
	"passcode": "17733394"
  },
  "00019": {
	"card_name": "Pumpking the King of Ghosts",
	"attribute": "dark",
	"level": 6,
	"atk": 1800,
	"def": 2000,
	"type": "zombie",
	"count_as": "plant",
	"effect": [
	  "on_summon",
	  "friends_power_up",
	  300
	],
	"passcode": "29155212"
  },
  "00020": {
	"card_name": "Fire Reaper",
	"attribute": "dark",
	"level": 2,
	"atk": 700,
	"def": 500,
	"type": "zombie",
	"count_as": "pyro",
	"effect": [],
	"passcode": "53581214"
  },
  "00021": {
	"card_name": "Flame Ghost",
	"attribute": "dark",
	"level": 3,
	"atk": 1000,
	"def": 800,
	"type": "zombie",
	"count_as": "pyro",
	"effect": [],
	"passcode": "58528964"
  },
  "00022": {
	"card_name": "Firegrass",
	"attribute": "earth",
	"level": 2,
	"atk": 700,
	"def": 600,
	"type": "plant",
	"count_as": "pyro",
	"effect": [],
	"passcode": "53293545"
  },
  "00023": {
	"card_name": "Tatsunootoshigo",
	"attribute": "earth",
	"level": 5,
	"atk": 1350,
	"def": 1600,
	"type": "beast",
	"count_as": "fish",
	"effect": [],
	"passcode": "47922711"
  },
  "00024": {
	"card_name": "Rare Fish",
	"attribute": "water",
	"level": 4,
	"atk": 1500,
	"def": 1200,
	"type": "fish",
	"count_as": "beast",
	"effect": [],
	"passcode": "80516007"
  },
  "00025": {
	"card_name": "Marine Beast",
	"attribute": "water",
	"level": 5,
	"atk": 1700,
	"def": 1600,
	"type": "fish",
	"count_as": "beast",
	"effect": [],
	"passcode": "29929832"
  },
  "00026": {
	"card_name": "Dissolverock",
	"attribute": "earth",
	"level": 3,
	"atk": 900,
	"def": 1000,
	"type": "rock",
	"count_as": "pyro",
	"effect": [],
	"passcode": "40826495"
  },
  "00027": {
	"card_name": "Mavelus",
	"attribute": "wind",
	"level": 4,
	"atk": 1300,
	"def": 900,
	"type": "winged beast",
	"count_as": "pyro",
	"effect": [],
	"passcode": "59036972"
  },
  "00028": {
	"card_name": "Crimson Sunbird",
	"attribute": "fire",
	"level": 6,
	"atk": 2300,
	"def": 1800,
	"type": "winged beast",
	"count_as": "pyro",
	"effect": [],
	"passcode": "46696593"
  },
  "00029": {
	"card_name": "Metal Dragon",
	"attribute": "wind",
	"level": 6,
	"atk": 1850,
	"def": 1700,
	"type": "machine",
	"count_as": "dragon",
	"effect": [],
	"passcode": "09293977"
  },
  "00030": {
	"card_name": "Giga-Tech Wolf",
	"attribute": "fire",
	"level": 4,
	"atk": 1200,
	"def": 1400,
	"type": "machine",
	"count_as": "beast",
	"effect": [],
	"passcode": "08471389"
  },
  "00031": {
	"card_name": "Dice Armadillo",
	"attribute": "earth",
	"level": 5,
	"atk": 1650,
	"def": 1800,
	"type": "machine",
	"count_as": "beast",
	"effect": [],
	"passcode": "69893315"
  },
  "00032": {
	"card_name": "Cyber Soldier",
	"attribute": "dark",
	"level": 5,
	"atk": 1500,
	"def": 1700,
	"type": "machine",
	"count_as": "warrior",
	"effect": [],
	"passcode": "44865098"
  },
  "00033": {
	"card_name": "Thunder Dragon",
	"attribute": "light",
	"level": 5,
	"atk": 1600,
	"def": 1500,
	"type": "thunder",
	"count_as": "dragon",
	"effect": [],
	"passcode": "31786629"
  },
  "00034": {
	"card_name": "Twin-Headed Thunder Dragon",
	"attribute": "light",
	"level": 7,
	"atk": 2800,
	"def": 2100,
	"type": "thunder",
	"count_as": "dragon",
	"effect": [],
	"passcode": "54752875"
  },
  "00035": {
	"card_name": "Stone Dragon",
	"attribute": "earth",
	"level": 7,
	"atk": 2000,
	"def": 2300,
	"type": "rock",
	"count_as": "dragon",
	"effect": [],
	"passcode": "68171737"
  },
  "00036": {
	"card_name": "Ice Water",
	"attribute": "water",
	"level": 3,
	"atk": 1150,
	"def": 900,
	"type": "aqua",
	"count_as": "female",
	"effect": [],
	"passcode": "20848593"
  },
  "00037": {
	"card_name": "Enchanting Mermaid",
	"attribute": "water",
	"level": 3,
	"atk": 1200,
	"def": 900,
	"type": "fish",
	"count_as": "female",
	"effect": [],
	"passcode": "75376965"
  },
  "00038": {
	"card_name": "Amazon of the Seas",
	"attribute": "water",
	"level": 4,
	"atk": 1300,
	"def": 1400,
	"type": "fish",
	"count_as": "female",
	"effect": [],
	"passcode": "17968114"
  },
  "00039": {
	"card_name": "Misairuzame",
	"attribute": "water",
	"level": 5,
	"atk": 1400,
	"def": 1600,
	"type": "fish",
	"count_as": "machine",
	"effect": [],
	"passcode": "33178416"
  },
  "00040": {
	"card_name": "Metal Fish",
	"attribute": "water",
	"level": 5,
	"atk": 1600,
	"def": 1900,
	"type": "machine",
	"count_as": "fish",
	"effect": [],
	"passcode": "55998462"
  },
  "00041": {
	"card_name": "7 Colored Fish",
	"attribute": "water",
	"level": 4,
	"atk": 1800,
	"def": 800,
	"type": "fish",
	"count_as": null,
	"effect": [],
	"passcode": "23771716"
  },
  "00042": {
	"card_name": "Minomushi Warrior",
	"attribute": "earth",
	"level": 4,
	"atk": 1300,
	"def": 1200,
	"type": "rock",
	"count_as": "warrior",
	"effect": [],
	"passcode": "46864967"
  },
  "00043": {
	"card_name": "Stone Ghost",
	"attribute": "earth",
	"level": 4,
	"atk": 1200,
	"def": 1000,
	"type": "rock",
	"count_as": "zombie",
	"effect": [],
	"passcode": "72269672"
  },
  "00044": {
	"card_name": "The Immortal of Thunder",
	"attribute": "light",
	"level": 4,
	"atk": 1500,
	"def": 1300,
	"type": "thunder",
	"count_as": "spellcaster",
	"effect": [
	  "on_flip",
	  "lifepoint_up",
	  1000
	],
	"passcode": "84926738"
  },
  "00045": {
	"card_name": "Kaminari Attack",
	"attribute": "wind",
	"level": 5,
	"atk": 1900,
	"def": 1400,
	"type": "thunder",
	"count_as": "spellcaster",
	"effect": [],
	"passcode": "09653271"
  },
  "00046": {
	"card_name": "Tripwire Beast",
	"attribute": "earth",
	"level": 4,
	"atk": 1200,
	"def": 1300,
	"type": "thunder",
	"count_as": "beast",
	"effect": [],
	"passcode": "45042329"
  },
  "00047": {
	"card_name": "Bolt Escargot",
	"attribute": "water",
	"level": 5,
	"atk": 1400,
	"def": 1500,
	"type": "thunder",
	"count_as": "aqua",
	"effect": [],
	"passcode": "12146024"
  },
  "00048": {
	"card_name": "Magical Ghost",
	"attribute": "dark",
	"level": 4,
	"atk": 1300,
	"def": 1400,
	"type": "zombie",
	"count_as": "spellcaster",
	"effect": [],
	"passcode": "46474915"
  },
  "00049": {
	"card_name": "Cockroach Knight",
	"attribute": "earth",
	"level": 3,
	"atk": 800,
	"def": 900,
	"type": "insect",
	"count_as": "warrior",
	"effect": [],
	"passcode": "33413638"
  },
  "00050": {
	"card_name": "Garvas",
	"attribute": "earth",
	"level": 6,
	"atk": 2000,
	"def": 1700,
	"type": "beast",
	"count_as": "winged beast",
	"effect": [],
	"passcode": "69780745"
  },
  "00051": {
	"card_name": "Flower Wolf",
	"attribute": "earth",
	"level": 5,
	"atk": 1800,
	"def": 1400,
	"type": "beast",
	"count_as": "plant",
	"effect": [],
	"passcode": "95952802"
  },
  "00052": {
	"card_name": "Cyber Saurus",
	"attribute": "earth",
	"level": 5,
	"atk": 1800,
	"def": 1400,
	"type": "machine",
	"count_as": "dinosaur",
	"effect": [],
	"passcode": "89112729"
  },
  "00053": {
	"card_name": "Bean Soldier",
	"attribute": "earth",
	"level": 4,
	"atk": 1400,
	"def": 1300,
	"type": "plant",
	"count_as": "warrior",
	"effect": [],
	"passcode": "84990171"
  },
  "00054": {
	"card_name": "Flame Cerebrus",
	"attribute": "fire",
	"level": 6,
	"atk": 2100,
	"def": 1800,
	"type": "pyro",
	"count_as": "beast",
	"effect": [],
	"passcode": "60862676"
  },
  "00055": {
	"card_name": "Mystical Sand",
	"attribute": "earth",
	"level": 6,
	"atk": 2100,
	"def": 1700,
	"type": "rock",
	"count_as": "female",
	"effect": [],
	"passcode": "32751480"
  },
  "00056": {
	"card_name": "Corroding Shark",
	"attribute": "dark",
	"level": 3,
	"atk": 1100,
	"def": 700,
	"type": "zombie",
	"count_as": "fish",
	"effect": [],
	"passcode": "34290067"
  },
  "00057": {
	"card_name": "Wow Warrior",
	"attribute": "water",
	"level": 4,
	"atk": 1250,
	"def": 900,
	"type": "fish",
	"count_as": "warrior",
	"effect": [],
	"passcode": "69750536"
  },
  "00058": {
	"card_name": "Dark Elf",
	"attribute": "dark",
	"level": 4,
	"atk": 2000,
	"def": 800,
	"type": "spellcaster",
	"count_as": "female",
	"effect": [
	  "on_attack",
	  "lifepoint_cost",
	  1000
	],
	"passcode": "21417692"
  },
  "00059": {
	"card_name": "B. Dragon Jungle King",
	"attribute": "earth",
	"level": 6,
	"atk": 2100,
	"def": 1800,
	"type": "dragon",
	"count_as": "plant",
	"effect": [],
	"passcode": "89832901"
  },
  "00060": {
	"card_name": "Dark Witch",
	"attribute": "light",
	"level": 5,
	"atk": 1800,
	"def": 1700,
	"type": "fairy",
	"count_as": "female",
	"effect": [],
	"passcode": "35565537"
  },
  "00061": {
	"card_name": "Electric Lizard",
	"attribute": "earth",
	"level": 3,
	"atk": 850,
	"def": 800,
	"type": "thunder",
	"count_as": "reptile",
	"effect": [],
	"passcode": "55875323"
  },
  "00062": {
	"card_name": "Snakeyashi",
	"attribute": "earth",
	"level": 4,
	"atk": 1000,
	"def": 1200,
	"type": "plant",
	"count_as": "reptile",
	"effect": [],
	"passcode": "29802344"
  },
  "00063": {
	"card_name": "Nekogal #2",
	"attribute": "earth",
	"level": 6,
	"atk": 1900,
	"def": 2000,
	"type": "beast-warrior",
	"count_as": "female",
	"effect": [],
	"passcode": "43352213"
  },
  "00064": {
	"card_name": "Queen of Autumn Leaves",
	"attribute": "earth",
	"level": 5,
	"atk": 1800,
	"def": 1500,
	"type": "plant",
	"count_as": "female",
	"effect": [],
	"passcode": "04179849"
  },
  "00065": {
	"card_name": "Disk Magician",
	"attribute": "dark",
	"level": 4,
	"atk": 1350,
	"def": 1000,
	"type": "machine",
	"count_as": "spellcaster",
	"effect": [],
	"passcode": "76446915"
  },
  "00066": {
	"card_name": "Gaia the Dragon Champion",
	"attribute": "wind",
	"level": 7,
	"atk": 2600,
	"def": 2100,
	"type": "dragon",
	"count_as": "warrior",
	"effect": [],
	"passcode": "66889139"
  },
  "00067": {
	"card_name": "Gaia The Fierce Knight",
	"attribute": "earth",
	"level": 7,
	"atk": 2300,
	"def": 2100,
	"type": "warrior",
	"count_as": null,
	"effect": [],
	"passcode": "06368038"
  },
  "00068": {
	"card_name": "Rabid Horseman",
	"attribute": "earth",
	"level": 6,
	"atk": 2000,
	"def": 1700,
	"type": "beast-warrior",
	"count_as": null,
	"effect": [],
	"passcode": "94905343"
  },
  "00069": {
	"card_name": "Battle Ox",
	"attribute": "earth",
	"level": 4,
	"atk": 1700,
	"def": 1000,
	"type": "beast-warrior",
	"count_as": null,
	"effect": [],
	"passcode": "05053103"
  },
  "00070": {
	"card_name": "Mystic Horseman",
	"attribute": "earth",
	"level": 4,
	"atk": 1300,
	"def": 1550,
	"type": "beast",
	"count_as": null,
	"effect": [],
	"passcode": "68516705"
  },
  "00071": {
	"card_name": "Black Skull Dragon",
	"attribute": "dark",
	"level": 9,
	"atk": 3200,
	"def": 2500,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "11901678"
  },
  "00072": {
	"card_name": "Summoned Skull",
	"attribute": "dark",
	"level": 6,
	"atk": 2500,
	"def": 1200,
	"type": "fiend",
	"count_as": "zombie",
	"effect": [],
	"passcode": "70781052"
  },
  "00073": {
	"card_name": "Red-Eyes Black Dragon",
	"attribute": "dark",
	"level": 7,
	"atk": 2400,
	"def": 2000,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "74677422"
  },
  "00074": {
	"card_name": "Meteor Black Dragon",
	"attribute": "fire",
	"level": 8,
	"atk": 3500,
	"def": 2000,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "90660762"
  },
  "00075": {
	"card_name": "Meteor Dragon",
	"attribute": "earth",
	"level": 6,
	"atk": 1800,
	"def": 2000,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "64271667"
  },
  "00076": {
	"card_name": "Thousand Dragon",
	"attribute": "wind",
	"level": 7,
	"atk": 2400,
	"def": 2000,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "41462083"
  },
  "00077": {
	"card_name": "Baby Dragon",
	"attribute": "wind",
	"level": 3,
	"atk": 1200,
	"def": 700,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "88819587"
  },
  "00078": {
	"card_name": "Time Wizard",
	"attribute": "light",
	"level": 2,
	"atk": 500,
	"def": 400,
	"type": "spellcaster",
	"count_as": null,
	"effect": [
	  "special_description"
	],
	"passcode": "71625222"
  },
  "00079": {
	"card_name": "Dark Sage",
	"attribute": "dark",
	"level": 9,
	"atk": 2800,
	"def": 3200,
	"type": "spellcaster",
	"count_as": null,
	"effect": [],
	"passcode": "92377303"
  },
  "00080": {
	"card_name": "Dark Magician",
	"attribute": "dark",
	"level": 7,
	"atk": 2500,
	"def": 2100,
	"type": "spellcaster",
	"count_as": null,
	"effect": [],
	"passcode": "46986414"
  },
  "00081": {
	"card_name": "Fiend Kraken",
	"attribute": "water",
	"level": 4,
	"atk": 1200,
	"def": 1400,
	"type": "aqua",
	"count_as": null,
	"effect": [],
	"passcode": "77456781"
  },
  "00082": {
	"card_name": "Jellyfish",
	"attribute": "water",
	"level": 4,
	"atk": 1200,
	"def": 1500,
	"type": "aqua",
	"count_as": "thunder",
	"effect": [],
	"passcode": "14851496"
  },
  "00083": {
	"card_name": "Catapult Turtle",
	"attribute": "water",
	"level": 5,
	"atk": 1000,
	"def": 2000,
	"type": "aqua",
	"count_as": "turtle",
	"effect": [
	  "on_attack",
	  "burn",
	  1000
	],
	"passcode": "95727991"
  },
  "00084": {
	"card_name": "Octoberser",
	"attribute": "water",
	"level": 5,
	"atk": 1600,
	"def": 1400,
	"type": "aqua",
	"count_as": null,
	"effect": [],
	"passcode": "74637266"
  },
  "00085": {
	"card_name": "Turtle Tiger",
	"attribute": "water",
	"level": 4,
	"atk": 1000,
	"def": 1500,
	"type": "aqua",
	"count_as": "turtle",
	"effect": [],
	"passcode": "37313348"
  },
  "00086": {
	"card_name": "Mammoth Graveyard",
	"attribute": "earth",
	"level": 3,
	"atk": 1200,
	"def": 800,
	"type": "dinosaur",
	"count_as": "zombie",
	"effect": [],
	"passcode": "40374923"
  },
  "00087": {
	"card_name": "Uraby",
	"attribute": "earth",
	"level": 4,
	"atk": 1500,
	"def": 800,
	"type": "dinosaur",
	"count_as": null,
	"effect": [],
	"passcode": "01784619"
  },
  "00088": {
	"card_name": "Crawling Dragon #2",
	"attribute": "earth",
	"level": 4,
	"atk": 1600,
	"def": 1200,
	"type": "dinosaur",
	"count_as": "dragon",
	"effect": [],
	"passcode": "38289717"
  },
  "00089": {
	"card_name": "Doma the Angel of Silence",
	"attribute": "dark",
	"level": 5,
	"atk": 1600,
	"def": 1400,
	"type": "fairy",
	"count_as": null,
	"effect": [],
	"passcode": "16972957"
  },
  "00090": {
	"card_name": "Gyakutenno Megami",
	"attribute": "light",
	"level": 6,
	"atk": 1800,
	"def": 2000,
	"type": "fairy",
	"count_as": "female",
	"effect": [],
	"passcode": "31122090"
  },
  "00091": {
	"card_name": "Orion the Battle King",
	"attribute": "light",
	"level": 5,
	"atk": 1800,
	"def": 1500,
	"type": "fairy",
	"count_as": "female",
	"effect": [],
	"passcode": "02971090"
  },
  "00092": {
	"card_name": "LaMoon",
	"attribute": "light",
	"level": 5,
	"atk": 1200,
	"def": 1700,
	"type": "fairy",
	"count_as": "female",
	"effect": [],
	"passcode": "75850803"
  },
  "00093": {
	"card_name": "Big Insect",
	"attribute": "earth",
	"level": 4,
	"atk": 1200,
	"def": 1500,
	"type": "insect",
	"count_as": null,
	"effect": [],
	"passcode": "53606874"
  },
  "00094": {
	"card_name": "Basic Insect",
	"attribute": "earth",
	"level": 2,
	"atk": 500,
	"def": 700,
	"type": "insect",
	"count_as": null,
	"effect": [],
	"passcode": "89091579"
  },
  "00095": {
	"card_name": "Hercules Beetle",
	"attribute": "earth",
	"level": 5,
	"atk": 1500,
	"def": 2000,
	"type": "insect",
	"count_as": null,
	"effect": [],
	"passcode": "52584282"
  },
  "00096": {
	"card_name": "Killer Needle",
	"attribute": "wind",
	"level": 4,
	"atk": 1200,
	"def": 1000,
	"type": "insect",
	"count_as": null,
	"effect": [],
	"passcode": "88979991"
  },
  "00097": {
	"card_name": "Gokibore",
	"attribute": "earth",
	"level": 4,
	"atk": 1200,
	"def": 1400,
	"type": "insect",
	"count_as": null,
	"effect": [],
	"passcode": "15367030"
  },
  "00098": {
	"card_name": "Ancient Elf",
	"attribute": "light",
	"level": 4,
	"atk": 1450,
	"def": 1200,
	"type": "spellcaster",
	"count_as": "female",
	"effect": [],
	"passcode": "93221206"
  },
  "00099": {
	"card_name": "The Stern Mystic",
	"attribute": "light",
	"level": 4,
	"atk": 1500,
	"def": 1200,
	"type": "spellcaster",
	"count_as": null,
	"effect": [],
	"passcode": "87557188"
  },
  "00100": {
	"card_name": "Neo the Magic Swordsman",
	"attribute": "light",
	"level": 4,
	"atk": 1700,
	"def": 1000,
	"type": "spellcaster",
	"count_as": "warrior",
	"effect": [],
	"passcode": "50930991"
  },
  "00101": {
	"card_name": "Megamorph",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "equip",
	"count_as": null,
	"effect": [
	  "stats_up",
	  1000,
	  "any"
	],
	"passcode": "22046459"
  },
  "00102": {
	"card_name": "Axe of Despair",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "equip",
	"count_as": null,
	"effect": [
	  "atk_up",
	  1000,
	  "any"
	],
	"passcode": "40619825"
  },
  "00103": {
	"card_name": "Horn of the Unicorn",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "equip",
	"count_as": null,
	"effect": [
	  "atk_up",
	  700,
	  "any"
	],
	"passcode": "64047146"
  },
  "00104": {
	"card_name": "Black Pendant",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "equip",
	"count_as": null,
	"effect": [
	  "atk_up",
	  500,
	  "any"
	],
	"passcode": "65169794"
  },
  "00105": {
	"card_name": "Sword of Dark Destruction",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "equip",
	"count_as": null,
	"effect": [
	  "atk_up",
	  500,
	  "dark"
	],
	"passcode": "37120512"
  },
  "00106": {
	"card_name": "Invigoration",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "equip",
	"count_as": null,
	"effect": [
	  "atk_up",
	  500,
	  "earth"
	],
	"passcode": "98374133"
  },
  "00107": {
	"card_name": "Burning Spear",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "equip",
	"count_as": null,
	"effect": [
	  "atk_up",
	  500,
	  "fire"
	],
	"passcode": "18937875"
  },
  "00108": {
	"card_name": "Elf's Light",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "equip",
	"count_as": null,
	"effect": [
	  "atk_up",
	  500,
	  "light"
	],
	"passcode": "39897277"
  },
  "00109": {
	"card_name": "Steel Shell",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "equip",
	"count_as": null,
	"effect": [
	  "atk_up",
	  500,
	  "water"
	],
	"passcode": "02370081"
  },
  "00110": {
	"card_name": "Gust Fan",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "equip",
	"count_as": null,
	"effect": [
	  "atk_up",
	  500,
	  "wind"
	],
	"passcode": "55321970"
  },
  "00111": {
	"card_name": "Mystic Plasma Zone",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "field",
	"count_as": null,
	"effect": [
	  "dark"
	],
	"passcode": "18161786"
  },
  "00112": {
	"card_name": "Gaia Power",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "field",
	"count_as": null,
	"effect": [
	  "earth"
	],
	"passcode": "56594520"
  },
  "00113": {
	"card_name": "Molten Destruction",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "field",
	"count_as": null,
	"effect": [
	  "fire"
	],
	"passcode": "19384334"
  },
  "00114": {
	"card_name": "Luminous Spark",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "field",
	"count_as": null,
	"effect": [
	  "light"
	],
	"passcode": "81777047"
  },
  "00115": {
	"card_name": "Umiiruka",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "field",
	"count_as": null,
	"effect": [
	  "water"
	],
	"passcode": "82999629"
  },
  "00116": {
	"card_name": "Rising Air Current",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "field",
	"count_as": null,
	"effect": [
	  "wind"
	],
	"passcode": "45778932"
  },
  "00117": {
	"card_name": "Raigeki",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "spell",
	"count_as": null,
	"effect": [
	  "destroy_card",
	  "enemy_monsters"
	],
	"passcode": "12580477"
  },
  "00118": {
	"card_name": "Harpie's Feather Duster",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "spell",
	"count_as": null,
	"effect": [
	  "destroy_card",
	  "enemy_spelltraps"
	],
	"passcode": "18144506"
  },
  "00119": {
	"card_name": "Negate Attack",
	"attribute": "trap",
	"level": null,
	"atk": null,
	"def": null,
	"type": "trap",
	"count_as": null,
	"effect": [
	  "negate_attacker",
	  9999
	],
	"passcode": "14315573"
  },
  "00120": {
	"card_name": "Widespread Ruin",
	"attribute": "trap",
	"level": null,
	"atk": null,
	"def": null,
	"type": "trap",
	"count_as": null,
	"effect": [
	  "destroy_attacker",
	  9999
	],
	"passcode": "77754944"
  },
  "00121": {
	"card_name": "Armaill",
	"attribute": "earth",
	"level": 3,
	"atk": 700,
	"def": 1300,
	"type": "warrior",
	"count_as": null,
	"effect": [],
	"passcode": "53153481"
  },
  "00122": {
	"card_name": "One-Eyed Shield Dragon",
	"attribute": "wind",
	"level": 3,
	"atk": 700,
	"def": 1300,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "33064647"
  },
  "00123": {
	"card_name": "Monster Egg",
	"attribute": "earth",
	"level": 3,
	"atk": 600,
	"def": 900,
	"type": "warrior",
	"count_as": "egg",
	"effect": [],
	"passcode": "36121917"
  },
  "00124": {
	"card_name": "Hinotama Soul",
	"attribute": "fire",
	"level": 2,
	"atk": 600,
	"def": 500,
	"type": "pyro",
	"count_as": null,
	"effect": [],
	"passcode": "96851799"
  },
  "00125": {
	"card_name": "Flame Manipulator",
	"attribute": "fire",
	"level": 3,
	"atk": 900,
	"def": 1000,
	"type": "spellcaster",
	"count_as": "pyro",
	"effect": [],
	"passcode": "34460851"
  },
  "00126": {
	"card_name": "Masaki the Legendary Swordsman",
	"attribute": "earth",
	"level": 4,
	"atk": 1100,
	"def": 1100,
	"type": "warrior",
	"count_as": null,
	"effect": [],
	"passcode": "44287299"
  },
  "00127": {
	"card_name": "Rhaimundos of the Red Sword",
	"attribute": "earth",
	"level": 4,
	"atk": 1200,
	"def": 1300,
	"type": "warrior",
	"count_as": "pyro",
	"effect": [],
	"passcode": "62403074"
  },
  "00128": {
	"card_name": "Fireyarou",
	"attribute": "fire",
	"level": 4,
	"atk": 1300,
	"def": 1000,
	"type": "pyro",
	"count_as": null,
	"effect": [],
	"passcode": "71407486"
  },
  "00129": {
	"card_name": "Skull Servant",
	"attribute": "dark",
	"level": 1,
	"atk": 300,
	"def": 200,
	"type": "zombie",
	"count_as": null,
	"effect": [],
	"passcode": "32274490"
  },
  "00130": {
	"card_name": "Battle Warrior",
	"attribute": "earth",
	"level": 3,
	"atk": 700,
	"def": 1000,
	"type": "warrior",
	"count_as": null,
	"effect": [],
	"passcode": "55550921"
  },
  "00131": {
	"card_name": "The Snake Hair",
	"attribute": "dark",
	"level": 4,
	"atk": 1500,
	"def": 1200,
	"type": "zombie",
	"count_as": "female",
	"effect": [],
	"passcode": "29491031"
  },
  "00132": {
	"card_name": "Blackland Fire Dragon",
	"attribute": "dark",
	"level": 4,
	"atk": 1500,
	"def": 800,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "87564352"
  },
  "00133": {
	"card_name": "Fusionist",
	"attribute": "earth",
	"level": 3,
	"atk": 900,
	"def": 700,
	"type": "beast",
	"count_as": "winged beast",
	"effect": [],
	"passcode": "01641882"
  },
  "00134": {
	"card_name": "Petit Angel",
	"attribute": "light",
	"level": 3,
	"atk": 600,
	"def": 900,
	"type": "fairy",
	"count_as": "winged beast",
	"effect": [],
	"passcode": "38142739"
  },
  "00135": {
	"card_name": "Mystical Sheep #2",
	"attribute": "earth",
	"level": 3,
	"atk": 800,
	"def": 1000,
	"type": "beast",
	"count_as": null,
	"effect": [],
	"passcode": "83464209"
  },
  "00136": {
	"card_name": "Mystical Sheep #1",
	"attribute": "earth",
	"level": 3,
	"atk": 1150,
	"def": 900,
	"type": "beast",
	"count_as": null,
	"effect": [],
	"passcode": "30451366"
  },
  "00137": {
	"card_name": "Water Magician",
	"attribute": "water",
	"level": 4,
	"atk": 1400,
	"def": 1000,
	"type": "aqua",
	"count_as": "spellcaster",
	"effect": [],
	"passcode": "93343894"
  },
  "00138": {
	"card_name": "Behegon",
	"attribute": "water",
	"level": 4,
	"atk": 1350,
	"def": 1000,
	"type": "aqua",
	"count_as": "beast",
	"effect": [],
	"passcode": "94022093"
  },
  "00139": {
	"card_name": "Tyhone",
	"attribute": "wind",
	"level": 4,
	"atk": 1200,
	"def": 1400,
	"type": "winged beast",
	"count_as": null,
	"effect": [],
	"passcode": "72842870"
  },
  "00140": {
	"card_name": "Tyhone #2",
	"attribute": "fire",
	"level": 6,
	"atk": 1700,
	"def": 1900,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "56789759"
  },
  "00141": {
	"card_name": "Wings of Wicked Flame",
	"attribute": "fire",
	"level": 2,
	"atk": 700,
	"def": 600,
	"type": "pyro",
	"count_as": "winged beast",
	"effect": [],
	"passcode": "92944626"
  },
  "00142": {
	"card_name": "Steel Ogre Grotto #1",
	"attribute": "earth",
	"level": 5,
	"atk": 1400,
	"def": 1800,
	"type": "machine",
	"count_as": null,
	"effect": [],
	"passcode": "29172562"
  },
  "00143": {
	"card_name": "Rock Ogre Grotto #1",
	"attribute": "earth",
	"level": 3,
	"atk": 800,
	"def": 1200,
	"type": "rock",
	"count_as": null,
	"effect": [],
	"passcode": "68846917"
  },
  "00144": {
	"card_name": "Steel Ogre Grotto #2",
	"attribute": "earth",
	"level": 6,
	"atk": 1900,
	"def": 2200,
	"type": "machine",
	"count_as": null,
	"effect": [],
	"passcode": "90908427"
  },
  "00145": {
	"card_name": "Rock Ogre Grotto #2",
	"attribute": "earth",
	"level": 3,
	"atk": 700,
	"def": 1400,
	"type": "rock",
	"count_as": null,
	"effect": [],
	"passcode": "62193699"
  },
  "00146": {
	"card_name": "Lesser Dragon",
	"attribute": "wind",
	"level": 4,
	"atk": 1200,
	"def": 1000,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "55444629"
  },
  "00147": {
	"card_name": "Ocubeam",
	"attribute": "light",
	"level": 5,
	"atk": 1550,
	"def": 1650,
	"type": "fairy",
	"count_as": "winged beast",
	"effect": [],
	"passcode": "86088138"
  },
  "00148": {
	"card_name": "Mega Thunderball",
	"attribute": "wind",
	"level": 2,
	"atk": 750,
	"def": 600,
	"type": "thunder",
	"count_as": null,
	"effect": [],
	"passcode": "21817254"
  },
  "00149": {
	"card_name": "Silver Fang",
	"attribute": "earth",
	"level": 3,
	"atk": 1200,
	"def": 800,
	"type": "beast",
	"count_as": null,
	"effect": [],
	"passcode": "90357090"
  },
  "00150": {
	"card_name": "Darkworld Thorns",
	"attribute": "earth",
	"level": 3,
	"atk": 1200,
	"def": 900,
	"type": "plant",
	"count_as": null,
	"effect": [],
	"passcode": "43500484"
  },
  "00151": {
	"card_name": "Blast Juggler",
	"attribute": "fire",
	"level": 3,
	"atk": 800,
	"def": 900,
	"type": "machine",
	"count_as": "pyro",
	"effect": [],
	"passcode": "70138455"
  },
  "00152": {
	"card_name": "Two-Headed King Rex",
	"attribute": "earth",
	"level": 4,
	"atk": 1600,
	"def": 1200,
	"type": "dinosaur",
	"count_as": null,
	"effect": [],
	"passcode": "94119974"
  },
  "00153": {
	"card_name": "Giant Soldier of Stone",
	"attribute": "earth",
	"level": 3,
	"atk": 1300,
	"def": 2000,
	"type": "rock",
	"count_as": "warrior",
	"effect": [],
	"passcode": "13039848"
  },
  "00154": {
	"card_name": "Great Mammoth of Goldfine",
	"attribute": "dark",
	"level": 6,
	"atk": 2200,
	"def": 1800,
	"type": "zombie",
	"count_as": null,
	"effect": [],
	"passcode": "54622031"
  },
  "00155": {
	"card_name": "Metalmorph",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "spell",
	"count_as": null,
	"effect": [
	  "special_description"
	],
	"passcode": "68540058"
  },
  "00156": {
	"card_name": "Super Armored Robot Armed Black Iron \"C\"",
	"attribute": "earth",
	"level": 8,
	"atk": 2400,
	"def": 2800,
	"type": "insect",
	"count_as": "machine",
	"effect": [],
	"passcode": "77754169"
  },
  "00157": {
	"card_name": "Metalzoa",
	"attribute": "dark",
	"level": 8,
	"atk": 3000,
	"def": 2300,
	"type": "machine",
	"count_as": null,
	"effect": [],
	"passcode": "50705071"
  },
  "00158": {
	"card_name": "Zoa",
	"attribute": "dark",
	"level": 7,
	"atk": 2600,
	"def": 1900,
	"type": "fiend",
	"count_as": null,
	"effect": [],
	"passcode": "24311372"
  },
  "00159": {
	"card_name": "Red-Eyes Black Metal Dragon",
	"attribute": "dark",
	"level": 8,
	"atk": 2800,
	"def": 2400,
	"type": "machine",
	"count_as": "dragon",
	"effect": [],
	"passcode": "64335804"
  },
  "00160": {
	"card_name": "Launcher Spider",
	"attribute": "fire",
	"level": 7,
	"atk": 2200,
	"def": 2500,
	"type": "machine",
	"count_as": "insect",
	"effect": [],
	"passcode": "87322377"
  },
  "00161": {
	"card_name": "Jirai Gumo",
	"attribute": "earth",
	"level": 4,
	"atk": 2200,
	"def": 100,
	"type": "insect",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "lifepoint_cost",
	  1000
	],
	"passcode": "94773007"
  },
  "00162": {
	"card_name": "Level Up!",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "spell",
	"count_as": null,
	"effect": [
	  "special_description"
	],
	"passcode": "25290459"
  },
  "00163": {
	"card_name": "Armed Dragon LV3",
	"attribute": "wind",
	"level": 3,
	"atk": 1200,
	"def": 900,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "00980973"
  },
  "00164": {
	"card_name": "Armed Dragon LV5",
	"attribute": "wind",
	"level": 5,
	"atk": 2400,
	"def": 1700,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "46384672"
  },
  "00165": {
	"card_name": "Armed Dragon LV7",
	"attribute": "wind",
	"level": 7,
	"atk": 2800,
	"def": 1000,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "73879377"
  },
  "00166": {
	"card_name": "Armed Dragon LV10",
	"attribute": "wind",
	"level": 10,
	"atk": 3000,
	"def": 2000,
	"type": "dragon",
	"count_as": null,
	"effect": [
		"on_summon",
		"destroy_card",
		"all_enemy_spelltraps"
	],
	"passcode": "59464593"
  },
  "00167": {
	"card_name": "Silent Magician LV4",
	"attribute": "light",
	"level": 4,
	"atk": 1000,
	"def": 1000,
	"type": "spellcaster",
	"count_as": "female",
	"effect": [],
	"passcode": "73665146"
  },
  "00168": {
	"card_name": "Silent Magician LV8",
	"attribute": "light",
	"level": 8,
	"atk": 3500,
	"def": 1000,
	"type": "spellcaster",
	"count_as": "female",
	"effect": [],
	"passcode": "72443568"
  },
  "00169": {
	"card_name": "Silent Swordsman LV3",
	"attribute": "light",
	"level": 3,
	"atk": 1000,
	"def": 1000,
	"type": "warrior",
	"count_as": null,
	"effect": [],
	"passcode": "01995985"
  },
  "00170": {
	"card_name": "Silent Swordsman LV5",
	"attribute": "light",
	"level": 5,
	"atk": 2300,
	"def": 1000,
	"type": "warrior",
	"count_as": null,
	"effect": [],
	"passcode": "74388798"
  },
  "00171": {
	"card_name": "Silent Swordsman LV7",
	"attribute": "light",
	"level": 7,
	"atk": 2800,
	"def": 1000,
	"type": "warrior",
	"count_as": null,
	"effect": [],
	"passcode": "37267041"
  },
  "00172": {
	"card_name": "Dark Lucius LV4",
	"attribute": "earth",
	"level": 4,
	"atk": 1000,
	"def": 300,
	"type": "fiend",
	"count_as": null,
	"effect": [],
	"passcode": "85313220"
  },
  "00173": {
	"card_name": "Dark Lucius LV6",
	"attribute": "earth",
	"level": 6,
	"atk": 1700,
	"def": 600,
	"type": "fiend",
	"count_as": null,
	"effect": [],
	"passcode": "12817939"
  },
  "00174": {
	"card_name": "Dark Lucius LV8",
	"attribute": "earth",
	"level": 8,
	"atk": 2800,
	"def": 900,
	"type": "fiend",
	"count_as": null,
	"effect": [],
	"passcode": "58206034"
  },
  "00175": {
	"card_name": "Ultimate Insect LV1",
	"attribute": "wind",
	"level": 1,
	"atk": 0,
	"def": 0,
	"type": "insect",
	"count_as": null,
	"effect": [],
	"passcode": "49441499"
  },
  "00176": {
	"card_name": "Ultimate Insect LV3",
	"attribute": "wind",
	"level": 3,
	"atk": 1400,
	"def": 900,
	"type": "insect",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "friends_power_up",
	  300
	],
	"passcode": "34088136"
  },
  "00177": {
	"card_name": "Ultimate Insect LV5",
	"attribute": "wind",
	"level": 5,
	"atk": 2300,
	"def": 900,
	"type": "insect",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "friends_power_up",
	  500
	],
	"passcode": "34830502"
  },
  "00178": {
	"card_name": "Ultimate Insect LV7",
	"attribute": "wind",
	"level": 7,
	"atk": 2600,
	"def": 1200,
	"type": "insect",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "friends_power_up",
	  700
	],
	"passcode": "19877898"
  },
  "00179": {
	"card_name": "Cocoon of Evolution",
	"attribute": "earth",
	"level": 3,
	"atk": 0,
	"def": 2000,
	"type": "insect",
	"count_as": null,
	"effect": [
	  "special_description"
	],
	"passcode": "40240595"
  },
  "00180": {
	"card_name": "Petit Moth",
	"attribute": "earth",
	"level": 1,
	"atk": 300,
	"def": 200,
	"type": "insect",
	"count_as": null,
	"effect": [],
	"passcode": "58192742"
  },
  "00181": {
	"card_name": "Larvae Moth",
	"attribute": "earth",
	"level": 2,
	"atk": 500,
	"def": 400,
	"type": "insect",
	"count_as": null,
	"effect": [],
	"passcode": "87756343"
  },
  "00182": {
	"card_name": "Great Moth",
	"attribute": "earth",
	"level": 8,
	"atk": 2600,
	"def": 2500,
	"type": "insect",
	"count_as": null,
	"effect": [],
	"passcode": "14141448"
  },
  "00183": {
	"card_name": "Perfectly Ultimate Great Moth",
	"attribute": "earth",
	"level": 8,
	"atk": 3500,
	"def": 3000,
	"type": "insect",
	"count_as": null,
	"effect": [],
	"passcode": "48579379"
  },
  "00184": {
	"card_name": "X-Head Cannon",
	"attribute": "light",
	"level": 4,
	"atk": 1800,
	"def": 1500,
	"type": "machine",
	"count_as": null,
	"effect": [],
	"passcode": "62651957"
  },
  "00185": {
	"card_name": "Y-Dragon Head",
	"attribute": "light",
	"level": 4,
	"atk": 1500,
	"def": 1600,
	"type": "machine",
	"count_as": null,
	"effect": [],
	"passcode": "65622692"
  },
  "00186": {
	"card_name": "Z-Metal Tank",
	"attribute": "light",
	"level": 4,
	"atk": 1500,
	"def": 1300,
	"type": "machine",
	"count_as": null,
	"effect": [],
	"passcode": "64500000"
  },
  "00187": {
	"card_name": "XY-Dragon Cannon",
	"attribute": "light",
	"level": 6,
	"atk": 2200,
	"def": 1900,
	"type": "machine",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "02111707"
  },
  "00188": {
	"card_name": "YZ-Tank Dragon",
	"attribute": "light",
	"level": 6,
	"atk": 2100,
	"def": 2200,
	"type": "machine",
	"count_as": null,
	"effect": [],
	"passcode": "25119460"
  },
  "00189": {
	"card_name": "XZ-Tank Cannon",
	"attribute": "light",
	"level": 6,
	"atk": 2400,
	"def": 2100,
	"type": "machine",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "99724761"
  },
  "00190": {
	"card_name": "XYZ-Dragon Cannon",
	"attribute": "light",
	"level": 8,
	"atk": 2800,
	"def": 2600,
	"type": "machine",
	"count_as": null,
	"effect": [],
	"passcode": "91998119"
  },
  "00191": {
	"card_name": "V-Tiger Jet",
	"attribute": "light",
	"level": 4,
	"atk": 1600,
	"def": 1800,
	"type": "machine",
	"count_as": null,
	"effect": [],
	"passcode": "51638941"
  },
  "00192": {
	"card_name": "W-Wing Catapult",
	"attribute": "light",
	"level": 4,
	"atk": 1300,
	"def": 1500,
	"type": "machine",
	"count_as": null,
	"effect": [],
	"passcode": "96300057"
  },
  "00193": {
	"card_name": "VW-Tiger Catapult",
	"attribute": "light",
	"level": 6,
	"atk": 2000,
	"def": 2100,
	"type": "machine",
	"count_as": null,
	"effect": [],
	"passcode": "58859575"
  },
  "00194": {
	"card_name": "VWXYZ-Dragon Catapult Cannon",
	"attribute": "light",
	"level": 8,
	"atk": 3000,
	"def": 2800,
	"type": "machine",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "piercing"
	],
	"passcode": "84243274"
  },
  "00195": {
	"card_name": "Armed Dragon Catapult Cannon",
	"attribute": "light",
	"level": 10,
	"atk": 3500,
	"def": 3000,
	"type": "machine",
	"count_as": "dragon",
	"effect": [],
	"passcode": "75906310"
  },
  "00196": {
	"card_name": "Beast Fangs",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "equip",
	"count_as": null,
	"effect": [
	  "stats_up",
	  300,
	  "beast"
	],
	"passcode": "46009906"
  },
  "00197": {
	"card_name": "Book of Secret Arts",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "equip",
	"count_as": null,
	"effect": [
	  "stats_up",
	  300,
	  "spellcaster"
	],
	"passcode": "91595718"
  },
  "00198": {
	"card_name": "Dragon Treasure",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "equip",
	"count_as": null,
	"effect": [
	  "stats_up",
	  300,
	  "dragon"
	],
	"passcode": "01435851"
  },
  "00199": {
	"card_name": "Electro-Whip",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "equip",
	"count_as": null,
	"effect": [
	  "stats_up",
	  300,
	  "thunder"
	],
	"passcode": "37820550"
  },
  "00200": {
	"card_name": "Follow Wind",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "equip",
	"count_as": null,
	"effect": [
	  "stats_up",
	  300,
	  "winged beast"
	],
	"passcode": "98252586"
  },
  "00201": {
	"card_name": "Laser Cannon Armor",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "equip",
	"count_as": null,
	"effect": [
	  "stats_up",
	  300,
	  "insect"
	],
	"passcode": "77007920"
  },
  "00202": {
	"card_name": "Legendary Sword",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "equip",
	"count_as": null,
	"effect": [
	  "stats_up",
	  300,
	  "warrior"
	],
	"passcode": "61854111"
  },
  "00203": {
	"card_name": "Machine Conversion Factory",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "equip",
	"count_as": null,
	"effect": [
	  "stats_up",
	  300,
	  "machine"
	],
	"passcode": "25769732"
  },
  "00204": {
	"card_name": "Mystical Moon",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "equip",
	"count_as": null,
	"effect": [
	  "stats_up",
	  300,
	  "beast-warrior"
	],
	"passcode": "36607978"
  },
  "00205": {
	"card_name": "Power of Kaishin",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "equip",
	"count_as": null,
	"effect": [
	  "stats_up",
	  300,
	  "aqua"
	],
	"passcode": "77027445"
  },
  "00206": {
	"card_name": "Raise Body Heat",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "equip",
	"count_as": null,
	"effect": [
	  "stats_up",
	  300,
	  "dinosaur"
	],
	"passcode": "51267887"
  },
  "00207": {
	"card_name": "Silver Bow and Arrow",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "equip",
	"count_as": null,
	"effect": [
	  "stats_up",
	  300,
	  "fairy"
	],
	"passcode": "01557499"
  },
  "00208": {
	"card_name": "Vile Germs",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "equip",
	"count_as": null,
	"effect": [
	  "stats_up",
	  300,
	  "plant"
	],
	"passcode": "39774685"
  },
  "00209": {
	"card_name": "Violet Crystal",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "equip",
	"count_as": null,
	"effect": [
	  "stats_up",
	  300,
	  "zombie"
	],
	"passcode": "15052462"
  },
  "00210": {
	"card_name": "Dark Energy",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "equip",
	"count_as": null,
	"effect": [
	  "stats_up",
	  300,
	  "fiend"
	],
	"passcode": "04614116"
  },
  "00211": {
	"card_name": "Noble Knight Joan",
	"attribute": "light",
	"level": 4,
	"atk": 1900,
	"def": 1300,
	"type": "warrior",
	"count_as": "female",
	"effect": [],
	"passcode": "18426196"
  },
  "00212": {
	"card_name": "St. Joan",
	"attribute": "light",
	"level": 7,
	"atk": 2800,
	"def": 2000,
	"type": "fairy",
	"count_as": "female",
	"effect": [],
	"passcode": "21175632"
  },
  "00213": {
	"card_name": "Darklord Marie",
	"attribute": "dark",
	"level": 5,
	"atk": 1700,
	"def": 1200,
	"type": "fiend",
	"count_as": "female",
	"effect": [
	  "on_attack",
	  "lifepoint_up",
	  200
	],
	"passcode": "57579381"
  },
  "00214": {
	"card_name": "Oracle King d'Arc",
	"attribute": "dark",
	"level": 7,
	"atk": 2800,
	"def": 2000,
	"type": "fiend",
	"count_as": "female",
	"effect": [],
	"passcode": "82956492"
  },
  "00215": {
	"card_name": "The Forgiving Maiden",
	"attribute": "light",
	"level": 4,
	"atk": 850,
	"def": 2000,
	"type": "fairy",
	"count_as": "female",
	"effect": [],
	"passcode": "84080938"
  },
  "00216": {
	"card_name": "Amaterasu",
	"attribute": "light",
	"level": 9,
	"atk": 3000,
	"def": 3000,
	"type": "fairy",
	"count_as": "female",
	"effect": [],
	"passcode": "20073910"
  },
  "00217": {
	"card_name": "Magician's Rod",
	"attribute": "dark",
	"level": 3,
	"atk": 1600,
	"def": 100,
	"type": "spellcaster",
	"count_as": null,
	"effect": [],
	"passcode": "07084129"
  },
  "00218": {
	"card_name": "Magician's Robe",
	"attribute": "dark",
	"level": 2,
	"atk": 700,
	"def": 2000,
	"type": "spellcaster",
	"count_as": null,
	"effect": [],
	"passcode": "71696014"
  },
  "00219": {
	"card_name": "Magician of Dark Illusion",
	"attribute": "dark",
	"level": 7,
	"atk": 2100,
	"def": 2500,
	"type": "spellcaster",
	"count_as": null,
	"effect": [],
	"passcode": "35191415"
  },
  "00220": {
	"card_name": "Airknight Parshath",
	"attribute": "light",
	"level": 5,
	"atk": 1900,
	"def": 1400,
	"type": "fairy",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "piercing"
	],
	"passcode": "18036057"
  },
  "00221": {
	"card_name": "Warrior Elimination",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "spell",
	"count_as": null,
	"effect": [
	  "destroy_card",
	  "warrior"
	],
	"passcode": "90873992"
  },
  "00222": {
	"card_name": "Exile of the Wicked",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "spell",
	"count_as": null,
	"effect": [
	  "destroy_card",
	  "fiend"
	],
	"passcode": "26725158"
  },
  "00223": {
	"card_name": "Acid Rain",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "spell",
	"count_as": null,
	"effect": [
	  "destroy_card",
	  "machine"
	],
	"passcode": "21323861"
  },
  "00224": {
	"card_name": "Breath of Light",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "spell",
	"count_as": null,
	"effect": [
	  "destroy_card",
	  "rock"
	],
	"passcode": "20101223"
  },
  "00225": {
	"card_name": "Eradicating Aerosol",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "spell",
	"count_as": null,
	"effect": [
	  "destroy_card",
	  "insect"
	],
	"passcode": "94716515"
  },
  "00226": {
	"card_name": "Eternal Drought",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "spell",
	"count_as": null,
	"effect": [
	  "destroy_card",
	  "fish"
	],
	"passcode": "56606928"
  },
  "00227": {
	"card_name": "Eternal Rest",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "spell",
	"count_as": null,
	"effect": [
	  "destroy_card",
	  "zombie"
	],
	"passcode": "95051344"
  },
  "00228": {
	"card_name": "Cold Wave",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "spell",
	"count_as": null,
	"effect": [
	  "destroy_card",
	  "dinosaur"
	],
	"passcode": "60682203"
  },
  "00229": {
	"card_name": "Dragon Capture Jar",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "spell",
	"count_as": null,
	"effect": [
	  "destroy_card",
	  "dragon"
	],
	"passcode": "50045299"
  },
  "00230": {
	"card_name": "Last Day of Witch",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "spell",
	"count_as": null,
	"effect": [
	  "destroy_card",
	  "spellcaster"
	],
	"passcode": "90330453"
  },
  "00231": {
	"card_name": "Dark Magician Girl",
	"attribute": "dark",
	"level": 6,
	"atk": 2000,
	"def": 1700,
	"type": "spellcaster",
	"count_as": "female",
	"effect": [
	  "on_summon",
	  "self_power_up",
	  200
	],
	"passcode": "38033121"
  },
  "00232": {
	"card_name": "Dark Magician Girl the Dragon Knight",
	"attribute": "dark",
	"level": 7,
	"atk": 2600,
	"def": 1700,
	"type": "dragon",
	"count_as": "female",
	"effect": [],
	"passcode": "43892408"
  },
  "00233": {
	"card_name": "Dark Magician the Dragon Knight",
	"attribute": "dark",
	"level": 8,
	"atk": 3000,
	"def": 2500,
	"type": "dragon",
	"count_as": null,
	"effect": [
		"on_summon",
		"ignore_effects"
	],
	"passcode": "41721210"
  },
  "00234": {
	"card_name": "The Dark Magicians",
	"attribute": "dark",
	"level": 8,
	"atk": 2800,
	"def": 2300,
	"type": "spellcaster",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "50237654"
  },
  "00235": {
	"card_name": "Buster Blader",
	"attribute": "earth",
	"level": 7,
	"atk": 2600,
	"def": 2300,
	"type": "warrior",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "self_power_up",
	  "buster_blader"
	],
	"passcode": "78193831"
  },
  "00236": {
	"card_name": "Dark Paladin",
	"attribute": "dark",
	"level": 8,
	"atk": 2900,
	"def": 2400,
	"type": "spellcaster",
	"count_as": "warrior",
	"effect": [
	  "on_summon",
	  "self_power_up",
	  "buster_blader"
	],
	"passcode": "98502113"
  },
  "00237": {
	"card_name": "Magician's Valkyria",
	"attribute": "light",
	"level": 4,
	"atk": 1600,
	"def": 1800,
	"type": "spellcaster",
	"count_as": "female",
	"effect": [],
	"passcode": "80304126"
  },
  "00238": {
	"card_name": "Red-Eyes Dark Dragoon",
	"attribute": "dark",
	"level": 8,
	"atk": 3000,
	"def": 2500,
	"type": "spellcaster",
	"count_as": "dragon",
	"effect": [
	  "on_attack",
	  "burn",
	  "enemy_atk"
	],
	"passcode": "37818794"
  },
  "00239": {
	"card_name": "Dark Cavalry",
	"attribute": "dark",
	"level": 8,
	"atk": 2800,
	"def": 2300,
	"type": "spellcaster",
	"count_as": "warrior",
	"effect": [
	  "on_attack",
	  "piercing"
	],
	"passcode": "73452089"
  },
  "00240": {
	"card_name": "Blue-Eyes White Dragon",
	"attribute": "light",
	"level": 8,
	"atk": 3000,
	"def": 2500,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "89631139"
  },
  "00241": {
	"card_name": "Blue-Eyes Twin Burst Dragon",
	"attribute": "light",
	"level": 10,
	"atk": 3000,
	"def": 2500,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "multiple_attacker"
	],
	"passcode": "02129638"
  },
  "00242": {
	"card_name": "Blue-Eyes Ultimate Dragon",
	"attribute": "light",
	"level": 12,
	"atk": 4500,
	"def": 3800,
	"type": "dragon",
	"count_as": "ritual",
	"effect": [],
	"passcode": "23995346"
  },
  "00243": {
	"card_name": "Blue-Eyes Shining Dragon",
	"attribute": "light",
	"level": 10,
	"atk": 3000,
	"def": 2500,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "self_power_up",
	  300
	],
	"passcode": "53347303"
  },
  "00244": {
	"card_name": "Dragon Spirit of White",
	"attribute": "light",
	"level": 8,
	"atk": 2500,
	"def": 2000,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "45467446"
  },
  "00245": {
	"card_name": "Kaibaman",
	"attribute": "light",
	"level": 3,
	"atk": 200,
	"def": 700,
	"type": "warrior",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "summon_friend",
	  00240
	],
	"passcode": "34627841"
  },
  "00246": {
	"card_name": "Silent Magician LV6",
	"attribute": "light",
	"level": 6,
	"atk": 2500,
	"def": 1000,
	"type": "spellcaster",
	"count_as": "female",
	"effect": [],
	"passcode": "41175645"
  },
  "00247": {
	"card_name": "Lyna the Light Charmer",
	"attribute": "light",
	"level": 3,
	"atk": 500,
	"def": 1500,
	"type": "spellcaster",
	"count_as": "female",
	"effect": [],
	"passcode": "73318863"
  },
  "00248": {
	"card_name": "Happy Lover",
	"attribute": "light",
	"level": 2,
	"atk": 800,
	"def": 500,
	"type": "fairy",
	"count_as": "winged beast",
	"effect": [],
	"passcode": "99030164"
  },
  "00249": {
	"card_name": "Lyna - Familiar-Possessed",
	"attribute": "light",
	"level": 4,
	"atk": 1850,
	"def": 1500,
	"type": "spellcaster",
	"count_as": "female",
	"effect": [
	  "on_attack",
	  "piercing"
	],
	"passcode": "40542825"
  },
  "00250": {
	"card_name": "Dharc the Dark Charmer",
	"attribute": "dark",
	"level": 3,
	"atk": 500,
	"def": 1500,
	"type": "spellcaster",
	"count_as": "female",
	"effect": [],
	"passcode": "19327348"
  },
  "00251": {
	"card_name": "Meda Bat",
	"attribute": "dark",
	"level": 2,
	"atk": 800,
	"def": 400,
	"type": "fiend",
	"count_as": "winged beast",
	"effect": [],
	"passcode": "76211194"
  },
  "00252": {
	"card_name": "Dharc - Familiar-Possessed",
	"attribute": "dark",
	"level": 4,
	"atk": 1850,
	"def": 1500,
	"type": "spellcaster",
	"count_as": "female",
	"effect": [
	  "on_attack",
	  "piercing"
	],
	"passcode": "21390858"
  },
  "00253": {
	"card_name": "Aussa the Earth Charmer",
	"attribute": "earth",
	"level": 3,
	"atk": 500,
	"def": 1500,
	"type": "spellcaster",
	"count_as": "female",
	"effect": [],
	"passcode": "37970940"
  },
  "00254": {
	"card_name": "Archfiend Marmot of Nefariousness",
	"attribute": "earth",
	"level": 2,
	"atk": 400,
	"def": 600,
	"type": "beast",
	"count_as": "winged beast",
	"effect": [],
	"passcode": "75889523"
  },
  "00255": {
	"card_name": "Avalanching Aussa",
	"attribute": "earth",
	"level": 4,
	"atk": 800,
	"def": 1500,
	"type": "spellcaster",
	"count_as": "female",
	"effect": [],
	"passcode": "29139104"
  },
  "00256": {
	"card_name": "Nefarious Archfiend Eater of Nefariousness",
	"attribute": "earth",
	"level": 4,
	"atk": 1500,
	"def": 200,
	"type": "beast",
	"count_as": "winged beast",
	"effect": [],
	"passcode": "60666820"
  },
  "00257": {
	"card_name": "Nefariouser Archfiend - Awakening",
	"attribute": "earth",
	"level": 5,
	"atk": 2000,
	"def": 200,
	"type": "beast",
	"count_as": "winged beast",
	"effect": [],
	"passcode": "65268179"
  },
  "00258": {
	"card_name": "Aussa - Familiar-Possessed",
	"attribute": "earth",
	"level": 4,
	"atk": 1850,
	"def": 1500,
	"type": "spellcaster",
	"count_as": "female",
	"effect": [
	  "on_attack",
	  "piercing"
	],
	"passcode": "31887905"
  },
  "00259": {
	"card_name": "Cataclysmic Crusted Calcifida",
	"attribute": "earth",
	"level": 8,
	"atk": 2600,
	"def": 200,
	"type": "fairy",
	"count_as": null,
	"effect": [],
	"passcode": "09028399"
  },
  "00260": {
	"card_name": "Hiita the Fire Charmer",
	"attribute": "fire",
	"level": 3,
	"atk": 500,
	"def": 1500,
	"type": "spellcaster",
	"count_as": "female",
	"effect": [],
	"passcode": "00759393"
  },
  "00261": {
	"card_name": "Fox Fire",
	"attribute": "fire",
	"level": 2,
	"atk": 300,
	"def": 200,
	"type": "pyro",
	"count_as": "beast",
	"effect": [],
	"passcode": "88753985"
  },
  "00262": {
	"card_name": "Blazing Hiita",
	"attribute": "fire",
	"level": 4,
	"atk": 800,
	"def": 1500,
	"type": "spellcaster",
	"count_as": "female",
	"effect": [],
	"passcode": "92518817"
  },
  "00263": {
	"card_name": "Inari Fire",
	"attribute": "fire",
	"level": 4,
	"atk": 1500,
	"def": 200,
	"type": "pyro",
	"count_as": "beast",
	"effect": [],
	"passcode": "62953041"
  },
  "00264": {
	"card_name": "Greater Inari Fire - Awakening",
	"attribute": "fire",
	"level": 5,
	"atk": 2000,
	"def": 200,
	"type": "pyro",
	"count_as": "beast",
	"effect": [],
	"passcode": "92652813"
  },
  "00265": {
	"card_name": "Hiita - Familiar-Possessed",
	"attribute": "fire",
	"level": 4,
	"atk": 1850,
	"def": 1500,
	"type": "spellcaster",
	"count_as": "female",
	"effect": [
	  "on_attack",
	  "piercing"
	],
	"passcode": "04376658"
  },
  "00266": {
	"card_name": "Cataclysmic Scorching Sunburner",
	"attribute": "fire",
	"level": 8,
	"atk": 2600,
	"def": 200,
	"type": "fairy",
	"count_as": null,
	"effect": [],
	"passcode": "39505816"
  },
  "00267": {
	"card_name": "Eria the Water Charmer",
	"attribute": "water",
	"level": 3,
	"atk": 500,
	"def": 1500,
	"type": "spellcaster",
	"count_as": "female",
	"effect": [],
	"passcode": "74364659"
  },
  "00268": {
	"card_name": "Gigobyte",
	"attribute": "water",
	"level": 1,
	"atk": 350,
	"def": 300,
	"type": "reptile",
	"count_as": null,
	"effect": [],
	"passcode": "53776525"
  },
  "00269": {
	"card_name": "Raging Eria",
	"attribute": "water",
	"level": 4,
	"atk": 800,
	"def": 1500,
	"type": "spellcaster",
	"count_as": "female",
	"effect": [],
	"passcode": "56524813"
  },
  "00270": {
	"card_name": "Jigabyte",
	"attribute": "water",
	"level": 4,
	"atk": 1500,
	"def": 200,
	"type": "reptile",
	"count_as": "thunder",
	"effect": [],
	"passcode": "40894584"
  },
  "00271": {
	"card_name": "Gagigobyte - Awakening",
	"attribute": "water",
	"level": 5,
	"atk": 2000,
	"def": 200,
	"type": "reptile",
	"count_as": "thunder",
	"effect": [],
	"passcode": "74426895"
  },
  "00272": {
	"card_name": "Eria - Familiar-Possessed",
	"attribute": "water",
	"level": 4,
	"atk": 1850,
	"def": 1500,
	"type": "spellcaster",
	"count_as": "female",
	"effect": [
	  "on_attack",
	  "piercing"
	],
	"passcode": "68881649"
  },
  "00273": {
	"card_name": "Cataclysmic Circumpolar Chilblainia",
	"attribute": "water",
	"level": 8,
	"atk": 2600,
	"def": 200,
	"type": "fairy",
	"count_as": "female",
	"effect": [],
	"passcode": "62850093"
  },
  "00274": {
	"card_name": "Wynn the Wind Charmer",
	"attribute": "wind",
	"level": 3,
	"atk": 500,
	"def": 1500,
	"type": "spellcaster",
	"count_as": "female",
	"effect": [],
	"passcode": "37744402"
  },
  "00275": {
	"card_name": "Petit Dragon",
	"attribute": "wind",
	"level": 2,
	"atk": 600,
	"def": 700,
	"type": "dragon",
	"count_as": "winged beast",
	"effect": [],
	"passcode": "75356564"
  },
  "00276": {
	"card_name": "Storming Wynn",
	"attribute": "wind",
	"level": 4,
	"atk": 800,
	"def": 1500,
	"type": "spellcaster",
	"count_as": "female",
	"effect": [],
	"passcode": "29013526"
  },
  "00277": {
	"card_name": "Ranryu",
	"attribute": "wind",
	"level": 4,
	"atk": 1500,
	"def": 200,
	"type": "dragon",
	"count_as": "winged beast",
	"effect": [],
	"passcode": "44680819"
  },
  "00278": {
	"card_name": "Rasenryu - Awakening",
	"attribute": "wind",
	"level": 5,
	"atk": 2000,
	"def": 200,
	"type": "dragon",
	"count_as": "winged beast",
	"effect": [],
	"passcode": "00410904"
  },
  "00279": {
	"card_name": "Wynn - Familiar-Possessed",
	"attribute": "wind",
	"level": 4,
	"atk": 1850,
	"def": 1500,
	"type": "spellcaster",
	"count_as": "female",
	"effect": [
	  "on_attack",
	  "piercing"
	],
	"passcode": "31764353"
  },
  "00280": {
	"card_name": "Cataclysmic Cryonic Coldo",
	"attribute": "wind",
	"level": 8,
	"atk": 2600,
	"def": 200,
	"type": "fairy",
	"count_as": null,
	"effect": [],
	"passcode": "19420830"
  },
  "00281": {
	"card_name": "Hoshiningen",
	"attribute": "light",
	"level": 2,
	"atk": 500,
	"def": 700,
	"type": "fairy",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "attribute_booster"
	],
	"passcode": "67629977"
  },
  "00282": {
	"card_name": "Witch's Apprentice",
	"attribute": "dark",
	"level": 2,
	"atk": 550,
	"def": 500,
	"type": "spellcaster",
	"count_as": "female",
	"effect": [
	  "on_summon",
	  "attribute_booster"
	],
	"passcode": "80741828"
  },
  "00283": {
	"card_name": "Milus Radiant",
	"attribute": "earth",
	"level": 1,
	"atk": 300,
	"def": 250,
	"type": "beast",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "attribute_booster"
	],
	"passcode": "07489323"
  },
  "00284": {
	"card_name": "Little Chimera",
	"attribute": "fire",
	"level": 2,
	"atk": 600,
	"def": 550,
	"type": "beast",
	"count_as": "pyro",
	"effect": [
	  "on_summon",
	  "attribute_booster"
	],
	"passcode": "68658728"
  },
  "00285": {
	"card_name": "Star Boy",
	"attribute": "water",
	"level": 2,
	"atk": 550,
	"def": 500,
	"type": "aqua",
	"count_as": "fiend",
	"effect": [
	  "on_summon",
	  "attribute_booster"
	],
	"passcode": "08201910"
  },
  "00286": {
	"card_name": "Bladefly",
	"attribute": "wind",
	"level": 2,
	"atk": 600,
	"def": 700,
	"type": "insect",
	"count_as": "winged beast",
	"effect": [
	  "on_summon",
	  "attribute_booster"
	],
	"passcode": "28470714"
  },
  "00287": {
	"card_name": "Dawn Knight",
	"attribute": "light",
	"level": 4,
	"atk": 1400,
	"def": 1200,
	"type": "warrior",
	"count_as": "fairy",
	"effect": [],
	"passcode": "06351548"
  },
  "00288": {
	"card_name": "Armageddon Knight",
	"attribute": "dark",
	"level": 4,
	"atk": 1400,
	"def": 1200,
	"type": "warrior",
	"count_as": "fiend",
	"effect": [],
	"passcode": "28985331"
  },
  "00289": {
	"card_name": "Dust Knight",
	"attribute": "earth",
	"level": 4,
	"atk": 1400,
	"def": 1200,
	"type": "warrior",
	"count_as": "rock",
	"effect": [],
	"passcode": "35195612"
  },
  "00290": {
	"card_name": "Brushfire Knight",
	"attribute": "fire",
	"level": 4,
	"atk": 1400,
	"def": 1200,
	"type": "warrior",
	"count_as": "pyro",
	"effect": [],
	"passcode": "36569343"
  },
  "00291": {
	"card_name": "Shore Knight",
	"attribute": "water",
	"level": 4,
	"atk": 1400,
	"def": 1200,
	"type": "warrior",
	"count_as": "aqua",
	"effect": [],
	"passcode": "14771222"
  },
  "00292": {
	"card_name": "Altitude Knight",
	"attribute": "wind",
	"level": 4,
	"atk": 1400,
	"def": 1200,
	"type": "warrior",
	"count_as": "winged beast",
	"effect": [],
	"passcode": "27632240"
  },
  "00293": {
	"card_name": "Radiant Spirit",
	"attribute": "light",
	"level": 7,
	"atk": 2000,
	"def": 1500,
	"type": "reptile",
	"count_as": null,
	"effect": [],
	"passcode": "12624008"
  },
  "00294": {
	"card_name": "Umbral Soul",
	"attribute": "dark",
	"level": 7,
	"atk": 2000,
	"def": 1500,
	"type": "reptile",
	"count_as": null,
	"effect": [],
	"passcode": "86229493"
  },
  "00295": {
	"card_name": "Raging Earth",
	"attribute": "earth",
	"level": 7,
	"atk": 2000,
	"def": 1500,
	"type": "reptile",
	"count_as": null,
	"effect": [],
	"passcode": "50957346"
  },
  "00296": {
	"card_name": "Firestorm Prominence",
	"attribute": "fire",
	"level": 7,
	"atk": 2000,
	"def": 1500,
	"type": "reptile",
	"count_as": null,
	"effect": [],
	"passcode": "13846680"
  },
  "00297": {
	"card_name": "Silent Abyss",
	"attribute": "water",
	"level": 7,
	"atk": 2000,
	"def": 1500,
	"type": "reptile",
	"count_as": null,
	"effect": [],
	"passcode": "86442081"
  },
  "00298": {
	"card_name": "Destruction Cyclone",
	"attribute": "wind",
	"level": 7,
	"atk": 2000,
	"def": 1500,
	"type": "reptile",
	"count_as": null,
	"effect": [],
	"passcode": "59235795"
  },
  "00299": {
	"card_name": "Mithra the Thunder Vassal",
	"attribute": "light",
	"level": 2,
	"atk": 800,
	"def": 1000,
	"type": "thunder",
	"count_as": "warrior",
	"effect": [],
	"passcode": "22404675"
  },
  "00300": {
	"card_name": "Zaborg the Thunder Monarch",
	"attribute": "light",
	"level": 5,
	"atk": 2400,
	"def": 1000,
	"type": "thunder",
	"count_as": null,
	"effect": [],
	"passcode": "51945556"
  },
  "00301": {
	"card_name": "Zaborg the Mega Monarch",
	"attribute": "light",
	"level": 8,
	"atk": 2800,
	"def": 1000,
	"type": "thunder",
	"count_as": null,
	"effect": [],
	"passcode": "87602890"
  },
  "00302": {
	"card_name": "Lucius the Shadow Vassal",
	"attribute": "dark",
	"level": 1,
	"atk": 800,
	"def": 1000,
	"type": "fiend",
	"count_as": "warrior",
	"effect": [],
	"passcode": "58786132"
  },
  "00303": {
	"card_name": "Caius the Shadow Monarch",
	"attribute": "dark",
	"level": 6,
	"atk": 2400,
	"def": 1000,
	"type": "fiend",
	"count_as": null,
	"effect": [],
	"passcode": "09748752"
  },
  "00304": {
	"card_name": "Caius the Mega Monarch",
	"attribute": "dark",
	"level": 8,
	"atk": 2800,
	"def": 1000,
	"type": "fiend",
	"count_as": null,
	"effect": [],
	"passcode": "87288189"
  },
  "00305": {
	"card_name": "Landrobe the Rock Vassal",
	"attribute": "earth",
	"level": 4,
	"atk": 800,
	"def": 1000,
	"type": "rock",
	"count_as": "warrior",
	"effect": [],
	"passcode": "95993388"
  },
  "00306": {
	"card_name": "Granmarg the Rock Monarch",
	"attribute": "earth",
	"level": 6,
	"atk": 2400,
	"def": 1000,
	"type": "rock",
	"count_as": null,
	"effect": [],
	"passcode": "60229110"
  },
  "00307": {
	"card_name": "Granmarg the Mega Monarch",
	"attribute": "earth",
	"level": 8,
	"atk": 2800,
	"def": 1000,
	"type": "rock",
	"count_as": null,
	"effect": [],
	"passcode": "15545291"
  },
  "00308": {
	"card_name": "Berlineth the Firestorm Vassal",
	"attribute": "fire",
	"level": 3,
	"atk": 800,
	"def": 1000,
	"type": "pyro",
	"count_as": "warrior",
	"effect": [],
	"passcode": "59808784"
  },
  "00309": {
	"card_name": "Thestalos the Firestorm Monarch",
	"attribute": "fire",
	"level": 6,
	"atk": 2400,
	"def": 1000,
	"type": "pyro",
	"count_as": null,
	"effect": [],
	"passcode": "26205777"
  },
  "00310": {
	"card_name": "Thestalos the Mega Monarch",
	"attribute": "fire",
	"level": 8,
	"atk": 2800,
	"def": 1000,
	"type": "pyro",
	"count_as": null,
	"effect": [],
	"passcode": "69230391"
  },
  "00311": {
	"card_name": "Escher the Frost Vassal",
	"attribute": "water",
	"level": 4,
	"atk": 800,
	"def": 1000,
	"type": "aqua",
	"count_as": "warrior",
	"effect": [],
	"passcode": "24326617"
  },
  "00312": {
	"card_name": "Mobius the Frost Monarch",
	"attribute": "water",
	"level": 6,
	"atk": 2400,
	"def": 1000,
	"type": "aqua",
	"count_as": null,
	"effect": [],
	"passcode": "04929256"
  },
  "00313": {
	"card_name": "Mobius the Mega Monarch",
	"attribute": "water",
	"level": 8,
	"atk": 2800,
	"def": 1000,
	"type": "aqua",
	"count_as": null,
	"effect": [],
	"passcode": "23689697"
  },
  "00314": {
	"card_name": "Garum the Storm Vassal",
	"attribute": "wind",
	"level": 3,
	"atk": 800,
	"def": 1000,
	"type": "winged beast",
	"count_as": "warrior",
	"effect": [],
	"passcode": "22382087"
  },
  "00315": {
	"card_name": "Raiza the Storm Monarch",
	"attribute": "wind",
	"level": 6,
	"atk": 2400,
	"def": 1000,
	"type": "winged beast",
	"count_as": null,
	"effect": [],
	"passcode": "73125233"
  },
  "00316": {
	"card_name": "Raiza the Mega Monarch",
	"attribute": "wind",
	"level": 8,
	"atk": 2800,
	"def": 1000,
	"type": "winged beast",
	"count_as": null,
	"effect": [],
	"passcode": "69327790"
  },
  "00317": {
	"card_name": "Sengenjin",
	"attribute": "earth",
	"level": 8,
	"atk": 2750,
	"def": 2500,
	"type": "beast-warrior",
	"count_as": null,
	"effect": [],
	"passcode": "76232340"
  },
  "00318": {
	"card_name": "Millennium Golem",
	"attribute": "earth",
	"level": 6,
	"atk": 2000,
	"def": 2200,
	"type": "rock",
	"count_as": null,
	"effect": [],
	"passcode": "47986555"
  },
  "00319": {
	"card_name": "Destroyer Golem",
	"attribute": "earth",
	"level": 4,
	"atk": 1500,
	"def": 1000,
	"type": "rock",
	"count_as": null,
	"effect": [],
	"passcode": "73481154"
  },
  "00320": {
	"card_name": "Millennium Shield",
	"attribute": "earth",
	"level": 5,
	"atk": 0,
	"def": 3000,
	"type": "warrior",
	"count_as": null,
	"effect": [],
	"passcode": "32012841"
  },
  "00321": {
	"card_name": "Alexandrite Dragon",
	"attribute": "light",
	"level": 4,
	"atk": 2000,
	"def": 100,
	"type": "dragon",
	"count_as": "rock",
	"effect": [],
	"passcode": "43096270"
  },
  "00322": {
	"card_name": "Lord of the Lamp",
	"attribute": "dark",
	"level": 4,
	"atk": 1400,
	"def": 1200,
	"type": "fiend",
	"count_as": "spellcaster",
	"effect": [],
	"passcode": "99510761"
  },
  "00323": {
	"card_name": "Key Mace",
	"attribute": "light",
	"level": 1,
	"atk": 400,
	"def": 300,
	"type": "fairy",
	"count_as": "female",
	"effect": [],
	"passcode": "01929294"
  },
  "00324": {
	"card_name": "Key Mace #2",
	"attribute": "dark",
	"level": 4,
	"atk": 1050,
	"def": 1200,
	"type": "fiend",
	"count_as": "female",
	"effect": [],
	"passcode": "20541432"
  },
  "00325": {
	"card_name": "Barrel Rock",
	"attribute": "earth",
	"level": 4,
	"atk": 1000,
	"def": 1300,
	"type": "rock",
	"count_as": null,
	"effect": [],
	"passcode": "10476868"
  },
  "00326": {
	"card_name": "Ray & Temperature",
	"attribute": "light",
	"level": 3,
	"atk": 1000,
	"def": 1000,
	"type": "fairy",
	"count_as": null,
	"effect": [],
	"passcode": "85309439"
  },
  "00327": {
	"card_name": "The Melting Red Shadow",
	"attribute": "water",
	"level": 2,
	"atk": 500,
	"def": 700,
	"type": "aqua",
	"count_as": "fiend",
	"effect": [],
	"passcode": "98898173"
  },
  "00328": {
	"card_name": "Shadow Specter",
	"attribute": "dark",
	"level": 1,
	"atk": 500,
	"def": 200,
	"type": "zombie",
	"count_as": null,
	"effect": [],
	"passcode": "40575313"
  },
  "00329": {
	"card_name": "Change Slime",
	"attribute": "water",
	"level": 1,
	"atk": 400,
	"def": 300,
	"type": "aqua",
	"count_as": null,
	"effect": [],
	"passcode": "18914778"
  },
  "00330": {
	"card_name": "Bone Mouse",
	"attribute": "dark",
	"level": 1,
	"atk": 400,
	"def": 300,
	"type": "zombie",
	"count_as": null,
	"effect": [],
	"passcode": "21239280"
  },
  "00331": {
	"card_name": "Fungi of the Musk",
	"attribute": "dark",
	"level": 1,
	"atk": 400,
	"def": 300,
	"type": "fiend",
	"count_as": null,
	"effect": [],
	"passcode": "53830602"
  },
  "00332": {
	"card_name": "Dark Plant",
	"attribute": "dark",
	"level": 1,
	"atk": 300,
	"def": 400,
	"type": "plant",
	"count_as": null,
	"effect": [],
	"passcode": "13193642"
  },
  "00333": {
	"card_name": "Goblin Attack Force",
	"attribute": "earth",
	"level": 4,
	"atk": 2300,
	"def": 0,
	"type": "warrior",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "change_position"
	],
	"passcode": "78658564"
  },
  "00334": {
	"card_name": "Slate Warrior",
	"attribute": "wind",
	"level": 4,
	"atk": 1900,
	"def": 400,
	"type": "fiend",
	"count_as": "warrior",
	"effect": [
	  "on_flip",
	  "slate_warrior"
	],
	"passcode": "78636495"
  },
  "00335": {
	"card_name": "Serpentine Princess",
	"attribute": "water",
	"level": 4,
	"atk": 1400,
	"def": 2000,
	"type": "reptile",
	"count_as": "female",
	"effect": [],
	"passcode": "71829750"
  },
  "00336": {
	"card_name": "Needle Worm",
	"attribute": "earth",
	"level": 2,
	"atk": 750,
	"def": 600,
	"type": "insect",
	"count_as": null,
	"effect": [
	  "on_flip",
	  "mill",
	  5
	],
	"passcode": "81843628"
  },
  "00337": {
	"card_name": "Mystic Lamp",
	"attribute": "dark",
	"level": 1,
	"atk": 400,
	"def": 300,
	"type": "spellcaster",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "can_direct"
	],
	"passcode": "98049915"
  },
  "00338": {
	"card_name": "Leghul",
	"attribute": "earth",
	"level": 1,
	"atk": 300,
	"def": 350,
	"type": "insect",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "can_direct"
	],
	"passcode": "12472242"
  },
  "00339": {
	"card_name": "Alligator's Sword",
	"attribute": "earth",
	"level": 4,
	"atk": 1500,
	"def": 1200,
	"type": "beast",
	"count_as": "reptile",
	"effect": [],
	"passcode": "64428736"
  },
  "00340": {
	"card_name": "Alligator's Sword Dragon",
	"attribute": "wind",
	"level": 5,
	"atk": 1700,
	"def": 1500,
	"type": "dragon",
	"count_as": "reptile",
	"effect": [
	  "on_attack",
	  "can_direct"
	],
	"passcode": "03366982"
  },
  "00341": {
	"card_name": "Cyber-Tech Alligator",
	"attribute": "wind",
	"level": 5,
	"atk": 2500,
	"def": 1600,
	"type": "machine",
	"count_as": "reptile",
	"effect": [],
	"passcode": "48766543"
  },
  "00342": {
	"card_name": "Spawn Alligator",
	"attribute": "water",
	"level": 5,
	"atk": 2200,
	"def": 1000,
	"type": "reptile",
	"count_as": "warrior",
	"effect": [],
	"passcode": "39984786"
  },
  "00343": {
	"card_name": "Oshaleon",
	"attribute": "water",
	"level": 3,
	"atk": 1400,
	"def": 800,
	"type": "reptile",
	"count_as": "aqua",
	"effect": [],
	"passcode": "71519605"
  },
  "00344": {
	"card_name": "Majioshaleon",
	"attribute": "water",
	"level": 5,
	"atk": 2000,
	"def": 800,
	"type": "reptile",
	"count_as": "aqua",
	"effect": [
	  "on_attack",
	  "piercing"
	],
	"passcode": "67211766"
  },
  "00345": {
	"card_name": "Granadora",
	"attribute": "water",
	"level": 4,
	"atk": 1900,
	"def": 700,
	"type": "reptile",
	"count_as": "fiend",
	"effect": [],
	"passcode": "13944422"
  },
  "00346": {
	"card_name": "Lion Alligator",
	"attribute": "water",
	"level": 4,
	"atk": 1900,
	"def": 200,
	"type": "reptile",
	"count_as": "beast",
	"effect": [
	  "on_attack",
	  "piercing"
	],
	"passcode": "04611269"
  },
  "00347": {
	"card_name": "Archfiend Soldier",
	"attribute": "dark",
	"level": 4,
	"atk": 1900,
	"def": 1500,
	"type": "fiend",
	"count_as": "warrior",
	"effect": [],
	"passcode": "49881766"
  },
  "00348": {
	"card_name": "Beast of Talwar",
	"attribute": "dark",
	"level": 6,
	"atk": 2400,
	"def": 2150,
	"type": "fiend",
	"count_as": "warrior",
	"effect": [],
	"passcode": "11761845"
  },
  "00349": {
	"card_name": "Belial - Marquis of Darkness",
	"attribute": "dark",
	"level": 8,
	"atk": 2800,
	"def": 2400,
	"type": "fiend",
	"count_as": "warrior",
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "33655493"
  },
  "00350": {
	"card_name": "Possessed Dark Soul",
	"attribute": "dark",
	"level": 3,
	"atk": 1200,
	"def": 800,
	"type": "fiend",
	"count_as": null,
	"effect": [],
	"passcode": "52860176"
  },
  "00351": {
	"card_name": "Frontier Wiseman",
	"attribute": "earth",
	"level": 3,
	"atk": 1600,
	"def": 800,
	"type": "spellcaster",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "38742075"
  },
  "00352": {
	"card_name": "Dark Balter the Terrible",
	"attribute": "dark",
	"level": 5,
	"atk": 2000,
	"def": 1200,
	"type": "fiend",
	"count_as": "spellcaster",
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "80071763"
  },
  "00353": {
	"card_name": "Dark Ruler Ha Des",
	"attribute": "dark",
	"level": 6,
	"atk": 2450,
	"def": 1600,
	"type": "fiend",
	"count_as": "spellcaster",
	"effect": [
	  "on_attack",
	  "anti_flip"
	],
	"passcode": "53982768"
  },
  "00354": {
	"card_name": "Des Feral Imp",
	"attribute": "dark",
	"level": 4,
	"atk": 1600,
	"def": 1800,
	"type": "reptile",
	"count_as": "fiend",
	"effect": [],
	"passcode": "81985784"
  },
  "00355": {
	"card_name": "Archfiend Giant",
	"attribute": "dark",
	"level": 6,
	"atk": 2400,
	"def": 1600,
	"type": "fiend",
	"count_as": "beast-warrior",
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "84341431"
  },
  "00356": {
	"card_name": "Element Doom",
	"attribute": "dark",
	"level": 4,
	"atk": 1500,
	"def": 1200,
	"type": "fiend",
	"count_as": "winged beast",
	"effect": [
	  "on_attack",
	  "anti_flip"
	],
	"passcode": "23118924"
  },
  "00357": {
	"card_name": "Archfiend of Gilfer",
	"attribute": "dark",
	"level": 6,
	"atk": 2200,
	"def": 2500,
	"type": "fiend",
	"count_as": null,
	"effect": [
	  "on_defend",
	  "debuff",
	  500
	],
	"passcode": "50287060"
  },
  "00358": {
	"card_name": "Dragon Seeker",
	"attribute": "dark",
	"level": 6,
	"atk": 2000,
	"def": 2100,
	"type": "fiend",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "dragon"
	],
	"passcode": "28563545"
  },
  "00359": {
	"card_name": "Gil Garth",
	"attribute": "dark",
	"level": 4,
	"atk": 1800,
	"def": 1200,
	"type": "fiend",
	"count_as": "machine",
	"effect": [],
	"passcode": "38445524"
  },
  "00360": {
	"card_name": "Divine Dragon Aquabizarre",
	"attribute": "water",
	"level": 5,
	"atk": 2100,
	"def": 1500,
	"type": "sea serpent",
	"count_as": "aqua",
	"effect": [],
	"passcode": "67964209"
  },
  "00361": {
	"card_name": "Spiral Serpent",
	"attribute": "water",
	"level": 8,
	"atk": 2900,
	"def": 2900,
	"type": "sea serpent",
	"count_as": "aqua",
	"effect": [],
	"passcode": "32626733"
  },
  "00362": {
	"card_name": "Aqua Dragon",
	"attribute": "water",
	"level": 6,
	"atk": 2250,
	"def": 1900,
	"type": "sea serpent",
	"count_as": "dragon",
	"effect": [],
	"passcode": "86164529"
  },
  "00363": {
	"card_name": "Water Dragon",
	"attribute": "water",
	"level": 8,
	"atk": 2800,
	"def": 2600,
	"type": "sea serpent",
	"count_as": "dragon",
	"effect": [
	  "on_summon",
	  "attribute_booster"
	],
	"passcode": "85066822"
  },
  "00364": {
	"card_name": "The Dragon Dwelling in the Deep",
	"attribute": "water",
	"level": 4,
	"atk": 1700,
	"def": 1400,
	"type": "sea serpent",
	"count_as": "dragon",
	"effect": [
	  "on_summon",
	  "friends_power_up",
	  200
	],
	"passcode": "04404099"
  },
  "00365": {
	"card_name": "Airorca",
	"attribute": "wind",
	"level": 3,
	"atk": 1400,
	"def": 300,
	"type": "sea serpent",
	"count_as": "winged beast",
	"effect": [],
	"passcode": "84747429"
  },
  "00366": {
	"card_name": "Denko Sekka",
	"attribute": "light",
	"level": 4,
	"atk": 1700,
	"def": 1000,
	"type": "thunder",
	"count_as": "female",
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "13974207"
  },
  "00367": {
	"card_name": "Lightning Rod Lord",
	"attribute": "light",
	"level": 4,
	"atk": 1800,
	"def": 100,
	"type": "thunder",
	"count_as": "zombie",
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "40672993"
  },
  "00368": {
	"card_name": "Thunder Sea Horse",
	"attribute": "light",
	"level": 4,
	"atk": 1600,
	"def": 1200,
	"type": "thunder",
	"count_as": "aqua",
	"effect": [],
	"passcode": "48049769"
  },
  "00369": {
	"card_name": "Thunderclap Skywolf",
	"attribute": "light",
	"level": 7,
	"atk": 2500,
	"def": 2000,
	"type": "thunder",
	"count_as": "beast",
	"effect": [],
	"passcode": "13683298"
  },
  "00370": {
	"card_name": "Batteryman Micro-Cell",
	"attribute": "light",
	"level": 1,
	"atk": 100,
	"def": 100,
	"type": "thunder",
	"count_as": "machine",
	"effect": [],
	"passcode": "56839613"
  },
  "00371": {
	"card_name": "Batteryman 9-Volt",
	"attribute": "light",
	"level": 4,
	"atk": 1000,
	"def": 1000,
	"type": "thunder",
	"count_as": "machine",
	"effect": [
	  "on_summon",
	  "self_power_up",
	  200
	],
	"passcode": "60549248"
  },
  "00372": {
	"card_name": "Batteryman Charger",
	"attribute": "light",
	"level": 5,
	"atk": 1800,
	"def": 1200,
	"type": "thunder",
	"count_as": "machine",
	"effect": [
	  "on_summon",
	  "self_power_up",
	  300
	],
	"passcode": "83446909"
  },
  "00373": {
	"card_name": "Batteryman Industrial Strength",
	"attribute": "light",
	"level": 8,
	"atk": 2600,
	"def": 0,
	"type": "thunder",
	"count_as": "machine",
	"effect": [],
	"passcode": "19441018"
  },
  "00374": {
	"card_name": "Hunter of Black Feathers",
	"attribute": "light",
	"level": 4,
	"atk": 1700,
	"def": 1000,
	"type": "beast-warrior",
	"count_as": "winged beast",
	"effect": [],
	"passcode": "73018302"
  },
  "00375": {
	"card_name": "Manticore of Darkness",
	"attribute": "fire",
	"level": 6,
	"atk": 2300,
	"def": 1000,
	"type": "beast-warrior",
	"count_as": "winged beast",
	"effect": [],
	"passcode": "77121851"
  },
  "00376": {
	"card_name": "Garoozis",
	"attribute": "fire",
	"level": 5,
	"atk": 1800,
	"def": 1500,
	"type": "beast-warrior",
	"count_as": "reptile",
	"effect": [],
	"passcode": "14977074"
  },
  "00377": {
	"card_name": "Woodland Archer",
	"attribute": "earth",
	"level": 3,
	"atk": 1400,
	"def": 1300,
	"type": "beast-warrior",
	"count_as": "fairy",
	"effect": [],
	"passcode": "09848939"
  },
  "00378": {
	"card_name": "Cybernetic Cyclopean",
	"attribute": "earth",
	"level": 4,
	"atk": 1400,
	"def": 200,
	"type": "beast-warrior",
	"count_as": "machine",
	"effect": [],
	"passcode": "96428622"
  },
  "00379": {
	"card_name": "Cyber Dinosaur",
	"attribute": "light",
	"level": 7,
	"atk": 2500,
	"def": 1900,
	"type": "machine",
	"count_as": "dinosaur",
	"effect": [],
	"passcode": "39439590"
  },
  "00380": {
	"card_name": "Super Conductor Tyranno",
	"attribute": "light",
	"level": 8,
	"atk": 3300,
	"def": 1400,
	"type": "dinosaur",
	"count_as": "machine",
	"effect": [],
	"passcode": "85520851"
  },
  "00381": {
	"card_name": "Bracchio-raidus",
	"attribute": "water",
	"level": 6,
	"atk": 2200,
	"def": 2000,
	"type": "dinosaur",
	"count_as": null,
	"effect": [],
	"passcode": "16507828"
  },
  "00382": {
	"card_name": "Destroyersaurus",
	"attribute": "earth",
	"level": 4,
	"atk": 1800,
	"def": 1100,
	"type": "dinosaur",
	"count_as": null,
	"effect": [],
	"passcode": "80186010"
  },
  "00383": {
	"card_name": "Black Tyranno",
	"attribute": "earth",
	"level": 7,
	"atk": 2600,
	"def": 1800,
	"type": "dinosaur",
	"count_as": null,
	"effect": [],
	"passcode": "38670435"
  },
  "00384": {
	"card_name": "Ultimate Tyranno",
	"attribute": "earth",
	"level": 8,
	"atk": 3000,
	"def": 2200,
	"type": "dinosaur",
	"count_as": null,
	"effect": [],
	"passcode": "15894048"
  },
  "00385": {
	"card_name": "Megalosmasher X",
	"attribute": "water",
	"level": 4,
	"atk": 2000,
	"def": 0,
	"type": "dinosaur",
	"count_as": "sea serpent",
	"effect": [],
	"passcode": "81823360"
  },
  "00386": {
	"card_name": "Oxygeddon",
	"attribute": "wind",
	"level": 4,
	"atk": 1800,
	"def": 800,
	"type": "dinosaur",
	"count_as": "winged beast",
	"effect": [],
	"passcode": "58071123"
  },
  "00387": {
	"card_name": "Hydrogeddon",
	"attribute": "water",
	"level": 4,
	"atk": 1600,
	"def": 1000,
	"type": "dinosaur",
	"count_as": "aqua",
	"effect": [],
	"passcode": "22587018"
  },
  "00388": {
	"card_name": "Duoterion",
	"attribute": "water",
	"level": 5,
	"atk": 2000,
	"def": 1400,
	"type": "dinosaur",
	"count_as": "aqua",
	"effect": [],
	"passcode": "43017476"
  },
  "00389": {
	"card_name": "Spirit of the Fall Wind",
	"attribute": "wind",
	"level": 4,
	"atk": 1800,
	"def": 900,
	"type": "fairy",
	"count_as": "female",
	"effect": [],
	"passcode": "26517393"
  },
  "00390": {
	"card_name": "Iris the Earth Mother",
	"attribute": "light",
	"level": 6,
	"atk": 2400,
	"def": 1200,
	"type": "fairy",
	"count_as": "female",
	"effect": [],
	"passcode": "09628664"
  },
  "00391": {
	"card_name": "Hysteric Fairy",
	"attribute": "light",
	"level": 4,
	"atk": 1800,
	"def": 500,
	"type": "fairy",
	"count_as": "female",
	"effect": [],
	"passcode": "21297224"
  },
  "00392": {
	"card_name": "Soul of Purity and Light",
	"attribute": "light",
	"level": 6,
	"atk": 2000,
	"def": 1800,
	"type": "fairy",
	"count_as": "female",
	"effect": [],
	"passcode": "77527210"
  },
  "00393": {
	"card_name": "Wingweaver",
	"attribute": "light",
	"level": 7,
	"atk": 2750,
	"def": 2400,
	"type": "fairy",
	"count_as": "female",
	"effect": [],
	"passcode": "31447217"
  },
  "00394": {
	"card_name": "Deep Sweeper",
	"attribute": "water",
	"level": 4,
	"atk": 1600,
	"def": 1300,
	"type": "fish",
	"count_as": "insect",
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "08649148"
  },
  "00395": {
	"card_name": "Cyber Shark",
	"attribute": "water",
	"level": 5,
	"atk": 2100,
	"def": 2000,
	"type": "fish",
	"count_as": "machine",
	"effect": [],
	"passcode": "32393580"
  },
  "00396": {
	"card_name": "Hyper-Ancient Shark Megalodon",
	"attribute": "water",
	"level": 8,
	"atk": 2900,
	"def": 1300,
	"type": "fish",
	"count_as": "machine",
	"effect": [],
	"passcode": "10532969"
  },
  "00397": {
	"card_name": "Aztekipede the Worm Warrior",
	"attribute": "earth",
	"level": 4,
	"atk": 1900,
	"def": 400,
	"type": "insect",
	"count_as": "rock",
	"effect": [
	  "on_attack",
	  "mill",
	  1
	],
	"passcode": "75081613"
  },
  "00398": {
	"card_name": "Hundred-Footed Horror",
	"attribute": "dark",
	"level": 7,
	"atk": 2600,
	"def": 1300,
	"type": "insect",
	"count_as": "rock",
	"effect": [
	  "on_attack",
	  "mill",
	  1
	],
	"passcode": "36029076"
  },
  "00399": {
	"card_name": "Doom Dozer",
	"attribute": "earth",
	"level": 8,
	"atk": 2800,
	"def": 2600,
	"type": "insect",
	"count_as": "rock",
	"effect": [
	  "on_attack",
	  "mill",
	  1
	],
	"passcode": "76039636"
  },
  "00400": {
	"card_name": "Millennium Scorpion",
	"attribute": "earth",
	"level": 5,
	"atk": 2000,
	"def": 1800,
	"type": "insect",
	"count_as": null,
	"effect": [],
	"passcode": "82482194"
  },
  "00401": {
	"card_name": "Mystical Beast of Serket",
	"attribute": "earth",
	"level": 6,
	"atk": 2500,
	"def": 2000,
	"type": "fairy",
	"count_as": null,
	"effect": [
		"on_summon",
		"accept_all_equips"
	],
	"passcode": "89194033"
  },
  "00402": {
	"card_name": "Insect Princess",
	"attribute": "wind",
	"level": 6,
	"atk": 1900,
	"def": 1200,
	"type": "insect",
	"count_as": "female",
	"effect": [],
	"passcode": "37957847"
  },
  "00403": {
	"card_name": "Insect Queen",
	"attribute": "earth",
	"level": 7,
	"atk": 2200,
	"def": 2400,
	"type": "insect",
	"count_as": "female",
	"effect": [
	  "on_summon",
	  "self_power_up",
	  200
	],
	"passcode": "91512835"
  },
  "00404": {
	"card_name": "Cybernetic Magician",
	"attribute": "light",
	"level": 6,
	"atk": 2400,
	"def": 1000,
	"type": "spellcaster",
	"count_as": "machine",
	"effect": [],
	"passcode": "59023523"
  },
  "00405": {
	"card_name": "Boar Soldier",
	"attribute": "earth",
	"level": 4,
	"atk": 2000,
	"def": 500,
	"type": "beast-warrior",
	"count_as": null,
	"effect": [],
	"passcode": "21340051"
  },
  "00406": {
	"card_name": "Garnecia Elefantis",
	"attribute": "earth",
	"level": 7,
	"atk": 2400,
	"def": 2000,
	"type": "beast-warrior",
	"count_as": null,
	"effect": [],
	"passcode": "49888191"
  },
  "00407": {
	"card_name": "Takriminos",
	"attribute": "water",
	"level": 4,
	"atk": 1500,
	"def": 1200,
	"type": "sea serpent",
	"count_as": "fish",
	"effect": [],
	"passcode": "44073668"
  },
  "00408": {
	"card_name": "Amphibian Beast",
	"attribute": "water",
	"level": 6,
	"atk": 2400,
	"def": 2000,
	"type": "fish",
	"count_as": null,
	"effect": [],
	"passcode": "67371383"
  },
  "00409": {
	"card_name": "Gearfried the Iron Knight",
	"attribute": "earth",
	"level": 4,
	"atk": 1800,
	"def": 1600,
	"type": "warrior",
	"count_as": "machine",
	"effect": [],
	"passcode": "00423705"
  },
  "00410": {
	"card_name": "Jerry Beans Man",
	"attribute": "earth",
	"level": 3,
	"atk": 1750,
	"def": 0,
	"type": "plant",
	"count_as": "warrior",
	"effect": [],
	"passcode": "23635815"
  },
  "00411": {
	"card_name": "Master Kyonshee",
	"attribute": "earth",
	"level": 4,
	"atk": 1750,
	"def": 1000,
	"type": "zombie",
	"count_as": "warrior",
	"effect": [],
	"passcode": "24530661"
  },
  "00412": {
	"card_name": "Heavy Knight of the Flame",
	"attribute": "fire",
	"level": 4,
	"atk": 1800,
	"def": 200,
	"type": "zombie",
	"count_as": "pyro",
	"effect": [],
	"passcode": "34761062"
  },
  "00413": {
	"card_name": "Skull Flame",
	"attribute": "fire",
	"level": 8,
	"atk": 2600,
	"def": 2000,
	"type": "zombie",
	"count_as": "pyro",
	"effect": [],
	"passcode": "99899504"
  },
  "00414": {
	"card_name": "Great Dezard",
	"attribute": "dark",
	"level": 6,
	"atk": 1900,
	"def": 2300,
	"type": "spellcaster",
	"count_as": "zombie",
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "88989706"
  },
  "00415": {
	"card_name": "Fushioh Richie",
	"attribute": "dark",
	"level": 7,
	"atk": 2600,
	"def": 2900,
	"type": "zombie",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "39711336"
  },
  "00416": {
	"card_name": "Skelesaurus",
	"attribute": "dark",
	"level": 4,
	"atk": 1700,
	"def": 1400,
	"type": "zombie",
	"count_as": "rock",
	"effect": [],
	"passcode": "89362180"
  },
  "00417": {
	"card_name": "Darkfire Dragon",
	"attribute": "dark",
	"level": 4,
	"atk": 1500,
	"def": 1250,
	"type": "dragon",
	"count_as": "pyro",
	"effect": [],
	"passcode": "17881964"
  },
  "00418": {
	"card_name": "Twin-Headed Fire Dragon",
	"attribute": "fire",
	"level": 6,
	"atk": 2200,
	"def": 1700,
	"type": "pyro",
	"count_as": "dragon",
	"effect": [],
	"passcode": "78984772"
  },
  "00419": {
	"card_name": "High Tide Gyojin",
	"attribute": "water",
	"level": 4,
	"atk": 1650,
	"def": 1300,
	"type": "aqua",
	"count_as": "fish",
	"effect": [],
	"passcode": "54579801"
  },
  "00420": {
	"card_name": "Fire Kraken",
	"attribute": "fire",
	"level": 4,
	"atk": 1600,
	"def": 1500,
	"type": "aqua",
	"count_as": "pyro",
	"effect": [],
	"passcode": "46534755"
  },
  "00421": {
	"card_name": "Rare Metal Dragon",
	"attribute": "dark",
	"level": 4,
	"atk": 2400,
	"def": 1200,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "25236056"
  },
  "00422": {
	"card_name": "Blazewing Butterfly",
	"attribute": "fire",
	"level": 4,
	"atk": 1500,
	"def": 1500,
	"type": "insect",
	"count_as": "pyro",
	"effect": [],
	"passcode": "16984449"
  },
  "00423": {
	"card_name": "Arcana Knight Joker",
	"attribute": "light",
	"level": 9,
	"atk": 3800,
	"def": 2500,
	"type": "warrior",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "06150044"
  },
  "00424": {
	"card_name": "Valkyrion the Magna Warrior",
	"attribute": "earth",
	"level": 8,
	"atk": 3500,
	"def": 3850,
	"type": "rock",
	"count_as": "warrior",
	"effect": [],
	"passcode": "75347539"
  },
  "00425": {
	"card_name": "Sorcerer of Dark Magic",
	"attribute": "dark",
	"level": 9,
	"atk": 3200,
	"def": 2800,
	"type": "spellcaster",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "88619463"
  },
  "00426": {
	"card_name": "Black Luster Soldier",
	"attribute": "earth",
	"level": 8,
	"atk": 3000,
	"def": 2500,
	"type": "warrior",
	"count_as": null,
	"effect": [],
	"passcode": "05405694"
  },
  "00427": {
	"card_name": "Dark Master of Chaos",
	"attribute": "dark",
	"level": 8,
	"atk": 3000,
	"def": 2500,
	"type": "spellcaster",
	"count_as": "warrior",
	"effect": [],
	"passcode": "85059922"
  },
  "00428": {
	"card_name": "Magician of Black Chaos",
	"attribute": "dark",
	"level": 8,
	"atk": 2800,
	"def": 2600,
	"type": "spellcaster",
	"count_as": null,
	"effect": [],
	"overframe_effect": [
		["on_summon", "ignore_effects_gods"]
	],
	"passcode": "30208479"
  },
  "00429": {
	"card_name": "Mirror Force",
	"attribute": "trap",
	"level": null,
	"atk": null,
	"def": null,
	"type": "trap",
	"count_as": null,
	"effect": [
	  "mirror_force"
	],
	"passcode": "44095762"
  },
  "00430": {
	"card_name": "Magic Cylinder",
	"attribute": "trap",
	"level": null,
	"atk": null,
	"def": null,
	"type": "trap",
	"count_as": null,
	"effect": [
	  "magic_cylinder"
	],
	"passcode": "62279055"
  },
  "00431": {
	"card_name": "Mirage Knight",
	"attribute": "light",
	"level": 8,
	"atk": 2800,
	"def": 2000,
	"type": "warrior",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "burn",
	  "enemy_atk"
	],
	"passcode": "49217579"
  },
  "00432": {
	"card_name": "Des Volstgalph",
	"attribute": "earth",
	"level": 6,
	"atk": 2200,
	"def": 1700,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "burn",
	  500
	],
	"passcode": "81059524"
  },
  "00433": {
	"card_name": "Dark Flare Knight",
	"attribute": "dark",
	"level": 6,
	"atk": 2200,
	"def": 800,
	"type": "warrior",
	"count_as": "pyro",
	"effect": [
	  "on_defend",
	  "no_damage"
	],
	"passcode": "13722870"
  },
  "00434": {
	"card_name": "Chimera the Flying Mythical Beast",
	"attribute": "wind",
	"level": 6,
	"atk": 2100,
	"def": 1800,
	"type": "beast",
	"count_as": "winged beast",
	"effect": [],
	"passcode": "04796100"
  },
  "00435": {
	"card_name": "Gandora the Dragon of Destruction",
	"attribute": "dark",
	"level": 8,
	"atk": 0,
	"def": 0,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "gandora"
	],
	"passcode": "64681432"
  },
  "00436": {
	"card_name": "Black Luster Ritual",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "ritual",
	"count_as": null,
	"effect": [
	  "ritual",
	  426
	],
	"passcode": "55761792"
  },
  "00437": {
	"card_name": "Black Magic Ritual",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "ritual",
	"count_as": null,
	"effect": [
	  "ritual",
	  428
	],
	"passcode": "76792184"
  },
  "00438": {
	"card_name": "Face Card Fusion",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "ritual",
	"count_as": null,
	"effect": [
	  "ritual",
	  423
	],
	"passcode": "29062925"
  },
  "00439": {
	"card_name": "Magnetic Field",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "ritual",
	"count_as": null,
	"effect": [
	  "ritual",
	  424
	],
	"passcode": "04740489"
  },
  "00440": {
	"card_name": "Mystical Elf",
	"attribute": "light",
	"level": 4,
	"atk": 800,
	"def": 2000,
	"type": "spellcaster",
	"count_as": "female",
	"effect": [],
	"passcode": "15025844"
  },
  "00441": {
	"card_name": "Kuriboh",
	"attribute": "dark",
	"level": 1,
	"atk": 300,
	"def": 200,
	"type": "fiend",
	"count_as": null,
	"effect": [
	  "on_defend",
	  "no_damage"
	],
	"passcode": "40640057"
  },
  "00442": {
	"card_name": "Gazelle the King of Mythical Beasts",
	"attribute": "earth",
	"level": 4,
	"atk": 1500,
	"def": 1200,
	"type": "beast",
	"count_as": null,
	"effect": [],
	"passcode": "05818798"
  },
  "00443": {
	"card_name": "Berfomet",
	"attribute": "dark",
	"level": 5,
	"atk": 1400,
	"def": 1800,
	"type": "fiend",
	"count_as": null,
	"effect": [],
	"passcode": "77207191"
  },
  "00444": {
	"card_name": "Big Shield Gardna",
	"attribute": "earth",
	"level": 4,
	"atk": 100,
	"def": 2600,
	"type": "warrior",
	"count_as": null,
	"effect": [
	  "on_defend",
	  "change_position"
	],
	"passcode": "65240384"
  },
  "00445": {
	"card_name": "Alpha The Magnet Warrior",
	"attribute": "earth",
	"level": 4,
	"atk": 1400,
	"def": 1700,
	"type": "rock",
	"count_as": "warrior",
	"effect": [],
	"passcode": "99785935"
  },
  "00446": {
	"card_name": "Beta The Magnet Warrior",
	"attribute": "earth",
	"level": 4,
	"atk": 1700,
	"def": 1600,
	"type": "rock",
	"count_as": "warrior",
	"effect": [],
	"passcode": "39256679"
  },
  "00447": {
	"card_name": "Gamma The Magnet Warrior",
	"attribute": "earth",
	"level": 4,
	"atk": 1500,
	"def": 1800,
	"type": "rock",
	"count_as": "warrior",
	"effect": [],
	"passcode": "11549357"
  },
  "00448": {
	"card_name": "Jack's Knight",
	"attribute": "light",
	"level": 5,
	"atk": 1900,
	"def": 1000,
	"type": "warrior",
	"count_as": null,
	"effect": [],
	"passcode": "90876561"
  },
  "00449": {
	"card_name": "Queen's Knight",
	"attribute": "light",
	"level": 4,
	"atk": 1500,
	"def": 1600,
	"type": "warrior",
	"count_as": "female",
	"effect": [],
	"passcode": "25652259"
  },
  "00450": {
	"card_name": "King's Knight",
	"attribute": "light",
	"level": 4,
	"atk": 1600,
	"def": 1400,
	"type": "warrior",
	"count_as": null,
	"effect": [],
	"passcode": "64788463"
  },
  "00451": {
	"card_name": "Green Gadget",
	"attribute": "earth",
	"level": 4,
	"atk": 1400,
	"def": 600,
	"type": "machine",
	"count_as": "gadget",
	"effect": [],
	"passcode": "41172955"
  },
  "00452": {
	"card_name": "Red Gadget",
	"attribute": "earth",
	"level": 4,
	"atk": 1300,
	"def": 1500,
	"type": "machine",
	"count_as": "gadget",
	"effect": [],
	"passcode": "86445415"
  },
  "00453": {
	"card_name": "Yellow Gadget",
	"attribute": "earth",
	"level": 4,
	"atk": 1200,
	"def": 1200,
	"type": "machine",
	"count_as": "gadget",
	"effect": [],
	"passcode": "13839120"
  },
  "00454": {
	"card_name": "Gold Gadget",
	"attribute": "light",
	"level": 4,
	"atk": 1700,
	"def": 800,
	"type": "machine",
	"count_as": "gadget",
	"effect": [],
	"passcode": "55010259"
  },
  "00455": {
	"card_name": "Silver Gadget",
	"attribute": "light",
	"level": 4,
	"atk": 1500,
	"def": 1000,
	"type": "machine",
	"count_as": "gadget",
	"effect": [],
	"passcode": "29021114"
  },
  "00456": {
	"card_name": "Marshmallon",
	"attribute": "light",
	"level": 3,
	"atk": 300,
	"def": 500,
	"type": "fairy",
	"count_as": null,
	"effect": [
	  "on_defend",
	  "cant_die",
	  "dark"
	],
	"passcode": "31305911"
  },
  "00457": {
	"card_name": "Watapon",
	"attribute": "light",
	"level": 1,
	"atk": 200,
	"def": 300,
	"type": "fairy",
	"count_as": null,
	"effect": [],
	"passcode": "87774234"
  },
  "00458": {
	"card_name": "Breaker the Magical Warrior",
	"attribute": "dark",
	"level": 4,
	"atk": 1600,
	"def": 1000,
	"type": "spellcaster",
	"count_as": "warrior",
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "71413901"
  },
  "00459": {
	"card_name": "Zombyra the Dark",
	"attribute": "dark",
	"level": 4,
	"atk": 2100,
	"def": 500,
	"type": "warrior",
	"count_as": "fiend",
	"effect": [],
	"passcode": "88472456"
  },
  "00460": {
	"card_name": "Kuribabylon",
	"attribute": "dark",
	"level": 5,
	"atk": 1500,
	"def": 1000,
	"type": "fiend",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "self_power_up",
	  300
	],
	"passcode": "70914287"
  },
  "00461": {
	"card_name": "Kuribandit",
	"attribute": "dark",
	"level": 3,
	"atk": 1000,
	"def": 700,
	"type": "fiend",
	"count_as": null,
	"effect": [],
	"passcode": "16404809"
  },
  "00462": {
	"card_name": "The Tricky",
	"attribute": "wind",
	"level": 5,
	"atk": 2000,
	"def": 1200,
	"type": "spellcaster",
	"count_as": null,
	"effect": [],
	"passcode": "14778250"
  },
  "00463": {
	"card_name": "Beginning Knight",
	"attribute": "light",
	"level": 4,
	"atk": 500,
	"def": 2000,
	"type": "warrior",
	"count_as": null,
	"effect": [],
	"passcode": "06628343"
  },
  "00464": {
	"card_name": "Evening Twilight Knight",
	"attribute": "dark",
	"level": 4,
	"atk": 500,
	"def": 2000,
	"type": "warrior",
	"count_as": null,
	"effect": [],
	"passcode": "32013448"
  },
  "00465": {
	"card_name": "Beaver Warrior",
	"attribute": "earth",
	"level": 4,
	"atk": 1200,
	"def": 1500,
	"type": "beast-warrior",
	"count_as": null,
	"effect": [],
	"passcode": "32452818"
  },
  "00466": {
	"card_name": "Feral Imp",
	"attribute": "dark",
	"level": 4,
	"atk": 1300,
	"def": 1400,
	"type": "fiend",
	"count_as": "winged beast",
	"effect": [],
	"passcode": "41392891"
  },
  "00467": {
	"card_name": "Mushroom Man",
	"attribute": "earth",
	"level": 2,
	"atk": 800,
	"def": 600,
	"type": "plant",
	"count_as": null,
	"effect": [],
	"passcode": "14181608"
  },
  "00468": {
	"card_name": "Griffore",
	"attribute": "earth",
	"level": 4,
	"atk": 1200,
	"def": 1500,
	"type": "beast",
	"count_as": null,
	"effect": [],
	"passcode": "53829412"
  },
  "00469": {
	"card_name": "Man-Eater Bug",
	"attribute": "earth",
	"level": 2,
	"atk": 450,
	"def": 600,
	"type": "insect",
	"count_as": null,
	"effect": [],
	"passcode": "54652250"
  },
  "00470": {
	"card_name": "Great White",
	"attribute": "water",
	"level": 4,
	"atk": 1600,
	"def": 800,
	"type": "fish",
	"count_as": null,
	"effect": [],
	"passcode": "13429800"
  },
  "00471": {
	"card_name": "Maha Vailo",
	"attribute": "light",
	"level": 4,
	"atk": 1550,
	"def": 1400,
	"type": "spellcaster",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "equip_boost"
	],
	"passcode": "93013676"
  },
  "00472": {
	"card_name": "Blockman",
	"attribute": "earth",
	"level": 4,
	"atk": 1000,
	"def": 1500,
	"type": "rock",
	"count_as": null,
	"effect": [],
	"passcode": "48115277"
  },
  "00473": {
	"card_name": "Alchemist of Black Spells",
	"attribute": "wind",
	"level": 4,
	"atk": 1200,
	"def": 1800,
	"type": "spellcaster",
	"count_as": null,
	"effect": [],
	"passcode": "78121572"
  },
  "00474": {
	"card_name": "Toy Magician",
	"attribute": "light",
	"level": 4,
	"atk": 1600,
	"def": 1500,
	"type": "spellcaster",
	"count_as": "machine",
	"effect": [
	  "on_flip",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "58132856"
  },
  "00475": {
	"card_name": "Dunames Dark Witch",
	"attribute": "light",
	"level": 4,
	"atk": 1800,
	"def": 1050,
	"type": "fairy",
	"count_as": "female",
	"effect": [],
	"passcode": "12493482"
  },
  "00476": {
	"card_name": "Battle Steer",
	"attribute": "earth",
	"level": 5,
	"atk": 1800,
	"def": 1300,
	"type": "beast-warrior",
	"count_as": null,
	"effect": [],
	"passcode": "18246479"
  },
  "00477": {
	"card_name": "Rude Kaiser",
	"attribute": "earth",
	"level": 5,
	"atk": 1800,
	"def": 1600,
	"type": "beast-warrior",
	"count_as": null,
	"effect": [],
	"passcode": "26378150"
  },
  "00478": {
	"card_name": "Torike",
	"attribute": "earth",
	"level": 3,
	"atk": 1200,
	"def": 600,
	"type": "beast",
	"count_as": null,
	"effect": [],
	"passcode": "80813021"
  },
  "00479": {
	"card_name": "Skull Stalker",
	"attribute": "dark",
	"level": 3,
	"atk": 900,
	"def": 800,
	"type": "warrior",
	"count_as": null,
	"effect": [],
	"passcode": "54844990"
  },
  "00480": {
	"card_name": "Ryu-Kishin",
	"attribute": "dark",
	"level": 3,
	"atk": 1000,
	"def": 500,
	"type": "fiend",
	"count_as": "winged beast",
	"effect": [],
	"passcode": "15303296"
  },
  "00481": {
	"card_name": "Terra the Terrible",
	"attribute": "dark",
	"level": 4,
	"atk": 1200,
	"def": 1300,
	"type": "fiend",
	"count_as": "beast-warrior",
	"effect": [],
	"passcode": "63308047"
  },
  "00482": {
	"card_name": "Ansatsu",
	"attribute": "earth",
	"level": 5,
	"atk": 1700,
	"def": 1200,
	"type": "warrior",
	"count_as": "ninja",
	"effect": [],
	"passcode": "48365709"
  },
  "00483": {
	"card_name": "Blue-Eyes Tyrant Dragon",
	"attribute": "light",
	"level": 8,
	"atk": 3400,
	"def": 2900,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "11443677"
  },
  "00484": {
	"card_name": "Mirror Force Dragon",
	"attribute": "light",
	"level": 8,
	"atk": 2800,
	"def": 1200,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "84687358"
  },
  "00485": {
	"card_name": "Tyrant Burst Dragon",
	"attribute": "light",
	"level": 8,
	"atk": 2900,
	"def": 2500,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "self_power_up",
	  400
	],
	"passcode": "58293343"
  },
  "00486": {
	"card_name": "Chaos Emperor Dragon - Envoy of the End",
	"attribute": "dark",
	"level": 8,
	"atk": 3000,
	"def": 2500,
	"type": "dragon",
	"count_as": null,
	"effect": [
		"on_attack",
		"burn",
		1000
	],
	"passcode": "82301904"
  },
  "00487": {
	"card_name": "Mosaic Manticore",
	"attribute": "earth",
	"level": 8,
	"atk": 2800,
	"def": 2500,
	"type": "beast",
	"count_as": "machine",
	"effect": [],
	"passcode": "08483333"
  },
  "00488": {
	"card_name": "Pandemic Dragon",
	"attribute": "dark",
	"level": 7,
	"atk": 2500,
	"def": 1000,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_defend",
	  "debuff",
	  1000
	],
	"passcode": "68299524"
  },
  "00489": {
	"card_name": "Blue-Eyes Chaos MAX Dragon",
	"attribute": "dark",
	"level": 8,
	"atk": 4000,
	"def": 0,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "piercing"
	],
	"passcode": "55410871"
  },
  "00490": {
	"card_name": "Chaos Form",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "ritual",
	"count_as": null,
	"effect": [
	  "ritual",
	  489
	],
	"passcode": "21082832"
  },
  "00491": {
	"card_name": "Cyber-Stein",
	"attribute": "dark",
	"level": 2,
	"atk": 700,
	"def": 500,
	"type": "machine",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "cyber_stein"
	],
	"passcode": "69015963"
  },
  "00492": {
	"card_name": "White-Horned Dragon",
	"attribute": "dark",
	"level": 6,
	"atk": 2200,
	"def": 1400,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "white_horned"
	],
	"passcode": "73891874"
  },
  "00493": {
	"card_name": "Thunder Dragon Titan",
	"attribute": "light",
	"level": 10,
	"atk": 3200,
	"def": 3200,
	"type": "thunder",
	"count_as": "dragon",
	"effect": [],
	"passcode": "41685633"
  },
  "00494": {
	"card_name": "Doom Virus Dragon",
	"attribute": "dark",
	"level": 4,
	"atk": 1900,
	"def": 1500,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "22804644"
  },
  "00495": {
	"card_name": "Destruction Dragon",
	"attribute": "fire",
	"level": 8,
	"atk": 2000,
	"def": 3000,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "burn",
	  "enemy_atk"
	],
	"passcode": "44373896"
  },
  "00496": {
	"card_name": "Crush Card Virus",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "spell",
	"count_as": null,
	"effect": [
	  "destroy_card",
	  "enemy_monsters"
	],
	"passcode": "57728570"
  },
  "00497": {
	"card_name": "Ring of Destruction",
	"attribute": "trap",
	"level": null,
	"atk": null,
	"def": null,
	"type": "trap",
	"count_as": null,
	"effect": [
	  "ring_of_destruction"
	],
	"passcode": "83555666"
  },
  "00498": {
	"card_name": "Hyozanryu",
	"attribute": "light",
	"level": 7,
	"atk": 2100,
	"def": 2800,
	"type": "dragon",
	"count_as": "gem",
	"effect": [],
	"passcode": "62397231"
  },
  "00499": {
	"card_name": "Kaiser Glider",
	"attribute": "light",
	"level": 6,
	"atk": 2400,
	"def": 2200,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "52824910"
  },
  "00500": {
	"card_name": "Luster Dragon #2",
	"attribute": "wind",
	"level": 6,
	"atk": 2400,
	"def": 1400,
	"type": "dragon",
	"count_as": "rock",
	"effect": [],
	"passcode": "17658803"
  },
  "00501": {
	"card_name": "Vampire Lord",
	"attribute": "dark",
	"level": 5,
	"atk": 2000,
	"def": 1500,
	"type": "zombie",
	"count_as": "vampire",
	"effect": [],
	"passcode": "53839837"
  },
  "00502": {
	"card_name": "Victory Dragon",
	"attribute": "dark",
	"level": 8,
	"atk": 2400,
	"def": 3000,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "44910027"
  },
  "00503": {
	"card_name": "Kaiser Dragon",
	"attribute": "light",
	"level": 7,
	"atk": 2300,
	"def": 2000,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "94566432"
  },
  "00504": {
	"card_name": "Blue-Eyes Jet Dragon",
	"attribute": "light",
	"level": 8,
	"atk": 3000,
	"def": 0,
	"type": "dragon",
	"count_as": "machine",
	"effect": [],
	"passcode": "30576089"
  },
  "00505": {
	"card_name": "Blue-Eyes Solid Dragon",
	"attribute": "light",
	"level": 8,
	"atk": 2500,
	"def": 2000,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "57043986"
  },
  "00506": {
	"card_name": "The Fang of Critias",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "spell",
	"count_as": null,
	"effect": [
	  "special_description"
	],
	"passcode": "11082056"
  },
  "00507": {
	"card_name": "Hitotsu-Me Giant",
	"attribute": "earth",
	"level": 4,
	"atk": 1200,
	"def": 1000,
	"type": "beast-warrior",
	"count_as": null,
	"effect": [],
	"passcode": "76184692"
  },
  "00508": {
	"card_name": "Saggi the Dark Clown",
	"attribute": "dark",
	"level": 3,
	"atk": 600,
	"def": 1500,
	"type": "spellcaster",
	"count_as": "clown",
	"effect": [],
	"passcode": "66602787"
  },
  "00509": {
	"card_name": "The Dragon Dwelling in the Cave",
	"attribute": "wind",
	"level": 4,
	"atk": 1300,
	"def": 2000,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "93346024"
  },
  "00510": {
	"card_name": "Empress Judge",
	"attribute": "earth",
	"level": 6,
	"atk": 2100,
	"def": 1700,
	"type": "warrior",
	"count_as": "female",
	"effect": [],
	"passcode": "15237615"
  },
  "00511": {
	"card_name": "Judge Man",
	"attribute": "earth",
	"level": 6,
	"atk": 2200,
	"def": 1500,
	"type": "warrior",
	"count_as": null,
	"effect": [],
	"passcode": "30113682"
  },
  "00512": {
	"card_name": "The Judgement Hand",
	"attribute": "earth",
	"level": 3,
	"atk": 1400,
	"def": 700,
	"type": "warrior",
	"count_as": null,
	"effect": [],
	"passcode": "28003512"
  },
  "00513": {
	"card_name": "La Jinn the Mystical Genie of the Lamp",
	"attribute": "dark",
	"level": 4,
	"atk": 1800,
	"def": 1000,
	"type": "fiend",
	"count_as": "spellcaster",
	"effect": [],
	"passcode": "97590747"
  },
  "00514": {
	"card_name": "Ryu-Kishin Powered",
	"attribute": "dark",
	"level": 4,
	"atk": 1600,
	"def": 1200,
	"type": "fiend",
	"count_as": null,
	"effect": [],
	"passcode": "24611934"
  },
  "00515": {
	"card_name": "Cyber Jar",
	"attribute": "dark",
	"level": 3,
	"atk": 900,
	"def": 900,
	"type": "rock",
	"count_as": "machine",
	"effect": [
	  "on_flip",
	  "destroy_card",
	  "both_sides_monsters"
	],
	"passcode": "34124316"
  },
  "00516": {
	"card_name": "Lord of D.",
	"attribute": "dark",
	"level": 4,
	"atk": 1200,
	"def": 1100,
	"type": "spellcaster",
	"count_as": null,
	"effect": [],
	"passcode": "17985575"
  },
  "00517": {
	"card_name": "Divine Dragon Ragnarok",
	"attribute": "light",
	"level": 4,
	"atk": 1500,
	"def": 1000,
	"type": "dragon",
	"count_as": "thunder",
	"effect": [],
	"passcode": "62113340"
  },
  "00518": {
	"card_name": "Lady of D.",
	"attribute": "dark",
	"level": 4,
	"atk": 1500,
	"def": 1100,
	"type": "spellcaster",
	"count_as": "female",
	"effect": [],
	"passcode": "67511500"
  },
  "00519": {
	"card_name": "King Dragun",
	"attribute": "dark",
	"level": 7,
	"atk": 2400,
	"def": 1100,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "anti_flip"
	],
	"passcode": "13756293"
  },
  "00520": {
	"card_name": "Thunder Dragondark",
	"attribute": "dark",
	"level": 5,
	"atk": 1600,
	"def": 1500,
	"type": "thunder",
	"count_as": "dragon",
	"effect": [],
	"passcode": "56713174"
  },
  "00521": {
	"card_name": "Kaiser Sea Horse",
	"attribute": "light",
	"level": 4,
	"atk": 1700,
	"def": 1650,
	"type": "sea serpent",
	"count_as": "warrior",
	"effect": [],
	"passcode": "17444133"
  },
  "00522": {
	"card_name": "Vorse Raider",
	"attribute": "dark",
	"level": 4,
	"atk": 1900,
	"def": 1200,
	"type": "beast-warrior",
	"count_as": "fiend",
	"effect": [],
	"passcode": "14898066"
  },
  "00523": {
	"card_name": "Luster Dragon",
	"attribute": "wind",
	"level": 4,
	"atk": 1900,
	"def": 1600,
	"type": "dragon",
	"count_as": "rock",
	"effect": [],
	"passcode": "11091375"
  },
  "00524": {
	"card_name": "Spear Dragon",
	"attribute": "wind",
	"level": 4,
	"atk": 1900,
	"def": 0,
	"type": "dragon",
	"count_as": "dinosaur",
	"effect": [
	  "on_attack",
	  "piercing"
	],
	"passcode": "31553716"
  },
  "00525": {
	"card_name": "Block Attack",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "spell",
	"count_as": null,
	"effect": [
	  "block_attack"
	],
	"passcode": "25880422"
  },
  "00526": {
	"card_name": "Stop Defense",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "spell",
	"count_as": null,
	"effect": [
	  "stop_defense"
	],
	"passcode": "63102017"
  },
  "00527": {
	"card_name": "De-Fusion",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "spell",
	"count_as": null,
	"effect": [
	  "destroy_card",
	  "fusion"
	],
	"passcode": "95286165"
  },
  "00528": {
	"card_name": "Ritual Sealing",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "spell",
	"count_as": null,
	"effect": [
	  "destroy_card",
	  "ritual"
	],
	"passcode": "09145181"
  },
  "00529": {
	"card_name": "Swordstalker",
	"attribute": "dark",
	"level": 6,
	"atk": 2000,
	"def": 1600,
	"type": "warrior",
	"count_as": "fiend",
	"effect": [],
	"passcode": "50005633"
  },
  "00530": {
	"card_name": "Trap Master",
	"attribute": "earth",
	"level": 3,
	"atk": 500,
	"def": 1100,
	"type": "warrior",
	"count_as": "machine",
	"effect": [
	  "on_flip",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "46461247"
  },
  "00531": {
	"card_name": "Dark Zebra",
	"attribute": "earth",
	"level": 4,
	"atk": 1800,
	"def": 400,
	"type": "beast",
	"count_as": null,
	"effect": [],
	"passcode": "59784896"
  },
  "00532": {
	"card_name": "Gadget Soldier",
	"attribute": "fire",
	"level": 6,
	"atk": 1800,
	"def": 2000,
	"type": "machine",
	"count_as": "gadget",
	"effect": [],
	"passcode": "86281779"
  },
  "00533": {
	"card_name": "Blade Knight",
	"attribute": "light",
	"level": 4,
	"atk": 1600,
	"def": 1000,
	"type": "warrior",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "anti_flip"
	],
	"passcode": "39507162"
  },
  "00534": {
	"card_name": "Cave Dragon",
	"attribute": "wind",
	"level": 4,
	"atk": 2000,
	"def": 100,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "93220472"
  },
  "00535": {
	"card_name": "Fiend Skull Dragon",
	"attribute": "wind",
	"level": 5,
	"atk": 2000,
	"def": 1200,
	"type": "dragon",
	"count_as": "fiend",
	"effect": [
	  "on_attack",
	  "anti_flip"
	],
	"passcode": "66235877"
  },
  "00536": {
	"card_name": "Giant Germ",
	"attribute": "dark",
	"level": 2,
	"atk": 1000,
	"def": 100,
	"type": "fiend",
	"count_as": null,
	"effect": [],
	"passcode": "95178994"
  },
  "00537": {
	"card_name": "Paladin of White Dragon",
	"attribute": "light",
	"level": 4,
	"atk": 1900,
	"def": 1200,
	"type": "dragon",
	"count_as": "warrior",
	"effect": [
	  "on_attack",
	  "piercing"
	],
	"passcode": "73398797"
  },
  "00538": {
	"card_name": "White Dragon Ritual",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "ritual",
	"count_as": null,
	"effect": [
	  "ritual",
	  537
	],
	"passcode": "09786492"
  },
  "00539": {
	"card_name": "Thunder Dragonhawk",
	"attribute": "light",
	"level": 6,
	"atk": 1800,
	"def": 2200,
	"type": "thunder",
	"count_as": "winged beast",
	"effect": [],
	"passcode": "83107873"
  },
  "00540": {
	"card_name": "Spirit Ryu",
	"attribute": "wind",
	"level": 4,
	"atk": 1000,
	"def": 1000,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "self_power_up",
	  1000
	],
	"passcode": "67957315"
  },
  "00541": {
	"card_name": "Twin-Headed Behemoth",
	"attribute": "wind",
	"level": 3,
	"atk": 1500,
	"def": 1200,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "43586926"
  },
  "00542": {
	"card_name": "Pitch-Dark Dragon",
	"attribute": "dark",
	"level": 3,
	"atk": 900,
	"def": 600,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "47415292"
  },
  "00543": {
	"card_name": "Dark Blade",
	"attribute": "dark",
	"level": 4,
	"atk": 1800,
	"def": 1500,
	"type": "warrior",
	"count_as": null,
	"effect": [],
	"passcode": "11321183"
  },
  "00544": {
	"card_name": "Dark Blade the Dragon Knight",
	"attribute": "dark",
	"level": 6,
	"atk": 2200,
	"def": 1500,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "piercing"
	],
	"passcode": "86805855"
  },
  "00545": {
	"card_name": "Acrobat Monkey",
	"attribute": "earth",
	"level": 3,
	"atk": 1000,
	"def": 1800,
	"type": "machine",
	"count_as": null,
	"effect": [],
	"passcode": "47372349"
  },
  "00546": {
	"card_name": "Familiar Knight",
	"attribute": "dark",
	"level": 3,
	"atk": 1200,
	"def": 1400,
	"type": "warrior",
	"count_as": null,
	"effect": [],
	"passcode": "89731911"
  },
  "00547": {
	"card_name": "Axe Dragonute",
	"attribute": "dark",
	"level": 4,
	"atk": 2000,
	"def": 1200,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "change_position"
	],
	"passcode": "84914462"
  },
  "00548": {
	"card_name": "Electric Virus",
	"attribute": "light",
	"level": 3,
	"atk": 1000,
	"def": 1000,
	"type": "thunder",
	"count_as": null,
	"effect": [],
	"passcode": "24725825"
  },
  "00549": {
	"card_name": "Blue-Eyes Toon Dragon",
	"attribute": "light",
	"level": 8,
	"atk": 3000,
	"def": 2500,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "toon"
	],
	"passcode": "53183600"
  },
  "00550": {
	"card_name": "Toon Summoned Skull",
	"attribute": "dark",
	"level": 6,
	"atk": 2500,
	"def": 1200,
	"type": "fiend",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "toon"
	],
	"passcode": "91842653"
  },
  "00551": {
	"card_name": "Toon Ancient Gear Golem",
	"attribute": "earth",
	"level": 8,
	"atk": 3000,
	"def": 3000,
	"type": "machine",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "toon"
	],
	"passcode": "07171149"
  },
  "00552": {
	"card_name": "Toon Barrel Dragon",
	"attribute": "dark",
	"level": 7,
	"atk": 2600,
	"def": 2200,
	"type": "machine",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "toon"
	],
	"passcode": "28112535"
  },
  "00553": {
	"card_name": "Toon Black Luster Soldier",
	"attribute": "earth",
	"level": 8,
	"atk": 3000,
	"def": 2500,
	"type": "warrior",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "toon"
	],
	"passcode": "28711704"
  },
  "00554": {
	"card_name": "Toon Buster Blader",
	"attribute": "earth",
	"level": 7,
	"atk": 2600,
	"def": 2300,
	"type": "warrior",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "toon"
	],
	"passcode": "61190918"
  },
  "00555": {
	"card_name": "Toon Dark Magician",
	"attribute": "dark",
	"level": 7,
	"atk": 2500,
	"def": 2100,
	"type": "spellcaster",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "toon"
	],
	"passcode": "21296502"
  },
  "00556": {
	"card_name": "Relinquished",
	"attribute": "dark",
	"level": 1,
	"atk": 0,
	"def": 0,
	"type": "spellcaster",
	"count_as": "fiend",
	"effect": [
	  "on_summon",
	  "accept_all_equips"
	],
	"passcode": "64631466"
  },
  "00557": {
	"card_name": "Black Illusion Ritual",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "ritual",
	"count_as": null,
	"effect": [
	  "ritual",
	  556
	],
	"passcode": "41426869"
  },
  "00558": {
	"card_name": "Thousand-Eyes Restrict",
	"attribute": "dark",
	"level": 1,
	"atk": 0,
	"def": 0,
	"type": "spellcaster",
	"count_as": "fiend",
	"effect": [
	  "on_summon",
	  "copy_atk"
	],
	"passcode": "63519819"
  },
  "00559": {
	"card_name": "Ryu-Ran",
	"attribute": "fire",
	"level": 7,
	"atk": 2200,
	"def": 2600,
	"type": "dragon",
	"count_as": "egg",
	"effect": [],
	"passcode": "02964201"
  },
  "00560": {
	"card_name": "Manga Ryu-Ran",
	"attribute": "fire",
	"level": 7,
	"atk": 2200,
	"def": 2600,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "toon"
	],
	"passcode": "38369349"
  },
  "00561": {
	"card_name": "Toon Gemini Elf",
	"attribute": "earth",
	"level": 4,
	"atk": 1900,
	"def": 900,
	"type": "spellcaster",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "toon"
	],
	"passcode": "42386471"
  },
  "00562": {
	"card_name": "Toon Dark Magician Girl",
	"attribute": "dark",
	"level": 6,
	"atk": 2000,
	"def": 1700,
	"type": "spellcaster",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "toon"
	],
	"passcode": "90960358"
  },
  "00563": {
	"card_name": "Red-Eyes Toon Dragon",
	"attribute": "dark",
	"level": 7,
	"atk": 2400,
	"def": 2000,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "toon"
	],
	"passcode": "31733941"
  },
  "00564": {
	"card_name": "Toon Goblin Attack Force",
	"attribute": "earth",
	"level": 4,
	"atk": 2300,
	"def": 0,
	"type": "warrior",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "toon"
	],
	"passcode": "15270885"
  },
  "00565": {
	"card_name": "Toon Cyber Dragon",
	"attribute": "light",
	"level": 5,
	"atk": 2100,
	"def": 1600,
	"type": "machine",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "toon"
	],
	"passcode": "83629030"
  },
  "00566": {
	"card_name": "Bickuribox",
	"attribute": "dark",
	"level": 7,
	"atk": 2300,
	"def": 2000,
	"type": "fiend",
	"count_as": "clown",
	"effect": [],
	"passcode": "25655502"
  },
  "00567": {
	"card_name": "Neo Aqua Madoor",
	"attribute": "water",
	"level": 6,
	"atk": 1200,
	"def": 3000,
	"type": "spellcaster",
	"count_as": null,
	"effect": [],
	"passcode": "49563947"
  },
  "00568": {
	"card_name": "Red Archery Girl",
	"attribute": "water",
	"level": 4,
	"atk": 1400,
	"def": 1500,
	"type": "aqua",
	"count_as": "female",
	"effect": [],
	"passcode": "65570596"
  },
  "00569": {
	"card_name": "Toon Mermaid",
	"attribute": "water",
	"level": 4,
	"atk": 1400,
	"def": 1500,
	"type": "aqua",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "toon"
	],
	"passcode": "65458948"
  },
  "00570": {
	"card_name": "Gemini Elf",
	"attribute": "earth",
	"level": 4,
	"atk": 1900,
	"def": 900,
	"type": "spellcaster",
	"count_as": "female",
	"effect": [],
	"passcode": "69140098"
  },
  "00571": {
	"card_name": "Masked Sorcerer",
	"attribute": "dark",
	"level": 4,
	"atk": 900,
	"def": 1400,
	"type": "spellcaster",
	"count_as": "machine",
	"effect": [],
	"passcode": "10189126"
  },
  "00572": {
	"card_name": "Toon Masked Sorcerer",
	"attribute": "dark",
	"level": 4,
	"atk": 900,
	"def": 1400,
	"type": "spellcaster",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "toon"
	],
	"passcode": "16392422"
  },
  "00573": {
	"card_name": "Toon Cannon Soldier",
	"attribute": "dark",
	"level": 4,
	"atk": 1400,
	"def": 1300,
	"type": "machine",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "toon"
	],
	"passcode": "79875176"
  },
  "00574": {
	"card_name": "Cannon Soldier",
	"attribute": "dark",
	"level": 4,
	"atk": 1400,
	"def": 1300,
	"type": "machine",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "burn",
	  500
	],
	"passcode": "11384280"
  },
  "00575": {
	"card_name": "Cannon Soldier MK-2",
	"attribute": "earth",
	"level": 5,
	"atk": 1900,
	"def": 1200,
	"type": "machine",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "burn",
	  1500
	],
	"passcode": "14702066"
  },
  "00576": {
	"card_name": "Toon Harpie Lady",
	"attribute": "wind",
	"level": 4,
	"atk": 1300,
	"def": 1400,
	"type": "winged beast",
	"count_as": "harpie",
	"effect": [
	  "on_attack",
	  "toon"
	],
	"passcode": "64116319"
  },
  "00577": {
	"card_name": "Toon Alligator",
	"attribute": "water",
	"level": 4,
	"atk": 800,
	"def": 1600,
	"type": "reptile",
	"count_as": null,
	"effect": [],
	"passcode": "59383041"
  },
  "00578": {
	"card_name": "Crass Clown",
	"attribute": "dark",
	"level": 4,
	"atk": 1350,
	"def": 1400,
	"type": "fiend",
	"count_as": "clown",
	"effect": [],
	"passcode": "93889755"
  },
  "00579": {
	"card_name": "Dream Clown",
	"attribute": "earth",
	"level": 3,
	"atk": 1200,
	"def": 900,
	"type": "warrior",
	"count_as": "clown",
	"effect": [],
	"passcode": "13215230"
  },
  "00580": {
	"card_name": "Hungry Burger",
	"attribute": "dark",
	"level": 6,
	"atk": 2000,
	"def": 1850,
	"type": "warrior",
	"count_as": null,
	"effect": [],
	"passcode": "30243636"
  },
  "00581": {
	"card_name": "Hamburger Recipe",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "ritual",
	"count_as": null,
	"effect": [
	  "ritual",
	  580
	],
	"passcode": "80811661"
  },
  "00582": {
	"card_name": "Toon World",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "spell",
	"count_as": null,
	"effect": [
	  "special_description"
	],
	"passcode": "15259703"
  },
  "00583": {
	"card_name": "Dark-Eyes Illusionist",
	"attribute": "dark",
	"level": 2,
	"atk": 0,
	"def": 1400,
	"type": "spellcaster",
	"count_as": null,
	"effect": [],
	"passcode": "38247752"
  },
  "00584": {
	"card_name": "Dragon Piper",
	"attribute": "fire",
	"level": 3,
	"atk": 200,
	"def": 1800,
	"type": "pyro",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "dragon"
	],
	"passcode": "55763552"
  },
  "00585": {
	"card_name": "Jigen Bakudan",
	"attribute": "fire",
	"level": 2,
	"atk": 200,
	"def": 1000,
	"type": "pyro",
	"count_as": "machine",
	"effect": [
	  "on_flip",
	  "jigen_bakudan"
	],
	"passcode": "90020065"
  },
  "00586": {
	"card_name": "Aqua Madoor",
	"attribute": "water",
	"level": 4,
	"atk": 1200,
	"def": 2000,
	"type": "spellcaster",
	"count_as": null,
	"effect": [],
	"passcode": "85639257"
  },
  "00587": {
	"card_name": "Soul Hunter",
	"attribute": "dark",
	"level": 6,
	"atk": 2200,
	"def": 1800,
	"type": "fiend",
	"count_as": "clown",
	"effect": [],
	"passcode": "72869010"
  },
  "00588": {
	"card_name": "Mystic Clown",
	"attribute": "dark",
	"level": 4,
	"atk": 1500,
	"def": 1000,
	"type": "fiend",
	"count_as": "clown",
	"effect": [],
	"passcode": "47060154"
  },
  "00589": {
	"card_name": "Parrot Dragon",
	"attribute": "wind",
	"level": 5,
	"atk": 2000,
	"def": 1300,
	"type": "dragon",
	"count_as": "winged beast",
	"effect": [],
	"passcode": "62762898"
  },
  "00590": {
	"card_name": "Illusionist Faceless Mage",
	"attribute": "dark",
	"level": 5,
	"atk": 1200,
	"def": 2200,
	"type": "spellcaster",
	"count_as": null,
	"effect": [],
	"passcode": "28546905"
  },
  "00591": {
	"card_name": "Rogue Doll",
	"attribute": "light",
	"level": 4,
	"atk": 1600,
	"def": 1000,
	"type": "spellcaster",
	"count_as": "female",
	"effect": [],
	"passcode": "91939608"
  },
  "00592": {
	"card_name": "Dark Rabbit",
	"attribute": "dark",
	"level": 4,
	"atk": 1100,
	"def": 1500,
	"type": "beast",
	"count_as": null,
	"effect": [],
	"passcode": "99261403"
  },
  "00593": {
	"card_name": "Harpie Lady",
	"attribute": "wind",
	"level": 4,
	"atk": 1300,
	"def": 1400,
	"type": "winged beast",
	"count_as": "harpie",
	"effect": [],
	"passcode": "76812113"
  },
  "00594": {
	"card_name": "Phantom Skyblaster",
	"attribute": "dark",
	"level": 4,
	"atk": 1100,
	"def": 800,
	"type": "fiend",
	"count_as": "winged beast",
	"effect": [
	  "on_attack",
	  "burn",
	  300
	],
	"passcode": "12958919"
  },
  "00595": {
	"card_name": "Genin",
	"attribute": "light",
	"level": 3,
	"atk": 600,
	"def": 900,
	"type": "spellcaster",
	"count_as": "clown",
	"effect": [],
	"passcode": "49370026"
  },
  "00596": {
	"card_name": "Niwatori",
	"attribute": "earth",
	"level": 3,
	"atk": 900,
	"def": 800,
	"type": "winged beast",
	"count_as": null,
	"effect": [],
	"passcode": "07805359"
  },
  "00597": {
	"card_name": "Stuffed Animal",
	"attribute": "earth",
	"level": 3,
	"atk": 1200,
	"def": 900,
	"type": "warrior",
	"count_as": null,
	"effect": [],
	"passcode": "71068263"
  },
  "00598": {
	"card_name": "Thousand-Eyes Idol",
	"attribute": "dark",
	"level": 1,
	"atk": 0,
	"def": 0,
	"type": "spellcaster",
	"count_as": null,
	"effect": [],
	"passcode": "27125110"
  },
  "00599": {
	"card_name": "Wattkid",
	"attribute": "light",
	"level": 3,
	"atk": 1000,
	"def": 500,
	"type": "thunder",
	"count_as": null,
	"effect": [],
	"passcode": "27324313"
  },
  "00600": {
	"card_name": "Flying Elephant",
	"attribute": "wind",
	"level": 4,
	"atk": 1850,
	"def": 1300,
	"type": "beast",
	"count_as": "winged beast",
	"effect": [],
	"passcode": "66765023"
  },
  "00601": {
	"card_name": "Sonic Bird",
	"attribute": "wind",
	"level": 4,
	"atk": 1400,
	"def": 1000,
	"type": "winged beast",
	"count_as": null,
	"effect": [],
	"passcode": "57617178"
  },
  "00602": {
	"card_name": "Wood Clown",
	"attribute": "earth",
	"level": 3,
	"atk": 800,
	"def": 1200,
	"type": "warrior",
	"count_as": "clown",
	"effect": [],
	"passcode": "17511156"
  },
  "00603": {
	"card_name": "Tyrant Dragon",
	"attribute": "fire",
	"level": 8,
	"atk": 2900,
	"def": 2500,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "94568601"
  },
  "00604": {
	"card_name": "Dark Dust Spirit",
	"attribute": "earth",
	"level": 6,
	"atk": 2200,
	"def": 1800,
	"type": "zombie",
	"count_as": null,
	"effect": [],
	"passcode": "89111398"
  },
  "00605": {
	"card_name": "Mystical Knight of Jackal",
	"attribute": "light",
	"level": 7,
	"atk": 2700,
	"def": 1200,
	"type": "beast-warrior",
	"count_as": null,
	"effect": [],
	"passcode": "98745000"
  },
  "00606": {
	"card_name": "Firewing Pegasus",
	"attribute": "fire",
	"level": 6,
	"atk": 2250,
	"def": 1800,
	"type": "beast",
	"count_as": "pyro",
	"effect": [],
	"passcode": "27054370"
  },
  "00607": {
	"card_name": "Guardian Sphinx",
	"attribute": "earth",
	"level": 5,
	"atk": 1700,
	"def": 2400,
	"type": "rock",
	"count_as": null,
	"effect": [],
	"passcode": "40659562"
  },
  "00608": {
	"card_name": "Hieracosphinx",
	"attribute": "earth",
	"level": 6,
	"atk": 2400,
	"def": 1200,
	"type": "rock",
	"count_as": "winged beast",
	"effect": [],
	"passcode": "82260502"
  },
  "00609": {
	"card_name": "The End of Anubis",
	"attribute": "dark",
	"level": 6,
	"atk": 2500,
	"def": 0,
	"type": "fiend",
	"count_as": null,
	"effect": [],
	"passcode": "65403020"
  },
  "00610": {
	"card_name": "Ra's Disciple",
	"attribute": "light",
	"level": 4,
	"atk": 1100,
	"def": 600,
	"type": "fairy",
	"count_as": null,
	"effect": [],
	"passcode": "74875003"
  },
  "00611": {
	"card_name": "Ghost Knight of Jackal",
	"attribute": "earth",
	"level": 5,
	"atk": 1700,
	"def": 1600,
	"type": "beast-warrior",
	"count_as": null,
	"effect": [],
	"passcode": "13386503"
  },
  "00612": {
	"card_name": "Emissary of the Afterlife",
	"attribute": "dark",
	"level": 4,
	"atk": 1600,
	"def": 600,
	"type": "fiend",
	"count_as": null,
	"effect": [],
	"passcode": "75043725"
  },
  "00613": {
	"card_name": "Wandering Mummy",
	"attribute": "earth",
	"level": 4,
	"atk": 1500,
	"def": 1500,
	"type": "zombie",
	"count_as": null,
	"effect": [],
	"passcode": "42994702"
  },
  "00614": {
	"card_name": "Exploder Dragon",
	"attribute": "earth",
	"level": 3,
	"atk": 1000,
	"def": 0,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_defend",
	  "no_damage"
	],
	"passcode": "20586572"
  },
  "00615": {
	"card_name": "Pyramid Turtle",
	"attribute": "earth",
	"level": 4,
	"atk": 1200,
	"def": 1400,
	"type": "zombie",
	"count_as": "turtle",
	"effect": [],
	"passcode": "77044671"
  },
  "00616": {
	"card_name": "Royal Keeper",
	"attribute": "earth",
	"level": 4,
	"atk": 1600,
	"def": 1700,
	"type": "zombie",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "self_power_up",
	  300
	],
	"passcode": "16509093"
  },
  "00617": {
	"card_name": "Poison Mummy",
	"attribute": "earth",
	"level": 4,
	"atk": 1000,
	"def": 1800,
	"type": "zombie",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "burn",
	  500
	],
	"passcode": "43716289"
  },
  "00618": {
	"card_name": "Guardian Statue",
	"attribute": "earth",
	"level": 4,
	"atk": 800,
	"def": 1400,
	"type": "rock",
	"count_as": null,
	"effect": [],
	"passcode": "75209824"
  },
  "00619": {
	"card_name": "Swarm of Scarabs",
	"attribute": "dark",
	"level": 3,
	"atk": 500,
	"def": 1000,
	"type": "insect",
	"count_as": null,
	"effect": [],
	"passcode": "15383415"
  },
  "00620": {
	"card_name": "Night Assailant",
	"attribute": "dark",
	"level": 3,
	"atk": 200,
	"def": 500,
	"type": "fiend",
	"count_as": null,
	"effect": [],
	"passcode": "16226786"
  },
  "00621": {
	"card_name": "Swarm of Locusts",
	"attribute": "dark",
	"level": 3,
	"atk": 1000,
	"def": 500,
	"type": "insect",
	"count_as": null,
	"effect": [
	  "on_flip",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "41872150"
  },
  "00622": {
	"card_name": "Cobraman Sakuzy",
	"attribute": "earth",
	"level": 3,
	"atk": 800,
	"def": 1400,
	"type": "reptile",
	"count_as": null,
	"effect": [
	  "on_flip",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "75109441"
  },
  "00623": {
	"card_name": "Makyura the Destructor",
	"attribute": "dark",
	"level": 4,
	"atk": 1600,
	"def": 1200,
	"type": "warrior",
	"count_as": "fiend",
	"effect": [],
	"passcode": "21593977"
  },
  "00624": {
	"card_name": "Fairy Dragon",
	"attribute": "wind",
	"level": 4,
	"atk": 1100,
	"def": 1200,
	"type": "dragon",
	"count_as": "fairy",
	"effect": [],
	"passcode": "20315854"
  },
  "00625": {
	"card_name": "Sinister Serpent",
	"attribute": "water",
	"level": 1,
	"atk": 300,
	"def": 250,
	"type": "reptile",
	"count_as": null,
	"effect": [],
	"passcode": "08131171"
  },
  "00626": {
	"card_name": "Prisman",
	"attribute": "light",
	"level": 3,
	"atk": 800,
	"def": 1000,
	"type": "rock",
	"count_as": null,
	"effect": [],
	"passcode": "80234301"
  },
  "00627": {
	"card_name": "Gilford the Lightning",
	"attribute": "light",
	"level": 8,
	"atk": 2800,
	"def": 1400,
	"type": "warrior",
	"count_as": "thunder",
	"effect": [],
	"passcode": "36354007"
  },
  "00628": {
	"card_name": "Red-Eyes Darkness Metal Dragon",
	"attribute": "dark",
	"level": 10,
	"atk": 2800,
	"def": 2400,
	"type": "dragon",
	"count_as": "machine",
	"effect": [
	  "on_summon",
	  "self_power_up",
	  300
	],
	"passcode": "88264978"
  },
  "00629": {
	"card_name": "Red-Eyes Slash Dragon",
	"attribute": "dark",
	"level": 7,
	"atk": 2800,
	"def": 2400,
	"type": "dragon",
	"count_as": "warrior",
	"effect": [
	  "on_summon",
	  "self_power_up",
	  200
	],
	"passcode": "21140872"
  },
  "00630": {
	"card_name": "Gilti-Gearfried the Magical Steel Knight",
	"attribute": "light",
	"level": 8,
	"atk": 2700,
	"def": 1600,
	"type": "warrior",
	"count_as": "spellcaster",
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "49161188"
  },
  "00631": {
	"card_name": "Jinzo - Lord",
	"attribute": "dark",
	"level": 8,
	"atk": 2600,
	"def": 1600,
	"type": "machine",
	"count_as": "psychic",
	"effect": [
	  "on_summon",
	  "jinzo",
	  300
	],
	"passcode": "35803249"
  },
  "00632": {
	"card_name": "Red-Eyes Black Dragon Sword",
	"attribute": "dark",
	"level": 7,
	"atk": 2400,
	"def": 2000,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "friends_power_up",
	  500
	],
	"passcode": "19747827"
  },
  "00633": {
	"card_name": "Jinzo",
	"attribute": "dark",
	"level": 6,
	"atk": 2400,
	"def": 1500,
	"type": "machine",
	"count_as": "psychic",
	"effect": [
	  "on_summon",
	  "jinzo",
	  0
	],
	"passcode": "77585513"
  },
  "00634": {
	"card_name": "Fortress Whale",
	"attribute": "water",
	"level": 7,
	"atk": 2350,
	"def": 2150,
	"type": "fish",
	"count_as": null,
	"effect": [],
	"passcode": "62337487"
  },
  "00635": {
	"card_name": "Fortress Whale's Oath",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "ritual",
	"count_as": null,
	"effect": [
	  "ritual",
	  634
	],
	"passcode": "77454922"
  },
  "00636": {
	"card_name": "Gearfried the Swordmaster",
	"attribute": "light",
	"level": 7,
	"atk": 2600,
	"def": 2200,
	"type": "warrior",
	"count_as": null,
	"effect": [],
	"passcode": "57046845"
  },
  "00637": {
	"card_name": "Release Restraint",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "ritual",
	"count_as": null,
	"effect": [
	  "ritual",
	  636
	],
	"passcode": "75417459"
  },
  "00638": {
	"card_name": "Sword Hunter",
	"attribute": "earth",
	"level": 7,
	"atk": 2450,
	"def": 1700,
	"type": "warrior",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "self_power_up",
	  200
	],
	"passcode": "51345461"
  },
  "00639": {
	"card_name": "Lord of the Red",
	"attribute": "fire",
	"level": 8,
	"atk": 2400,
	"def": 2100,
	"type": "dragon",
	"count_as": "warrior",
	"effect": [],
	"passcode": "19025379"
  },
  "00640": {
	"card_name": "Red-Eyes Transmigration",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "ritual",
	"count_as": null,
	"effect": [
	  "ritual",
	  639
	],
	"passcode": "45410988"
  },
  "00641": {
	"card_name": "Maximum Six",
	"attribute": "earth",
	"level": 6,
	"atk": 1900,
	"def": 1600,
	"type": "warrior",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "self_power_up",
	  "random_dice"
	],
	"passcode": "30707994"
  },
  "00642": {
	"card_name": "Divine Knight Ishzark",
	"attribute": "light",
	"level": 6,
	"atk": 2300,
	"def": 1800,
	"type": "warrior",
	"count_as": "fairy",
	"effect": [],
	"passcode": "57902462"
  },
  "00643": {
	"card_name": "Red-Eyes Black Flare Dragon",
	"attribute": "dark",
	"level": 7,
	"atk": 2400,
	"def": 2000,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "burn",
	  2400
	],
	"passcode": "30079770"
  },
  "00644": {
	"card_name": "Time Wizard of Tomorrow",
	"attribute": "light",
	"level": 5,
	"atk": 2000,
	"def": 1900,
	"type": "spellcaster",
	"count_as": null,
	"effect": [
	  "special_description"
	],
	"passcode": "26273196"
  },
  "00645": {
	"card_name": "Red-Eyes Darkness Dragon",
	"attribute": "dark",
	"level": 9,
	"atk": 2400,
	"def": 2000,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "self_power_up",
	  300
	],
	"passcode": "96561011"
  },
  "00646": {
	"card_name": "Red-Eyes Zombie Dragon",
	"attribute": "dark",
	"level": 7,
	"atk": 2400,
	"def": 2000,
	"type": "zombie",
	"count_as": "dragon",
	"effect": [],
	"passcode": "05186893"
  },
  "00647": {
	"card_name": "Copycat",
	"attribute": "light",
	"level": 1,
	"atk": 0,
	"def": 0,
	"type": "spellcaster",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "copy_atk"
	],
	"passcode": "26376390"
  },
  "00648": {
	"card_name": "Shield & Sword",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "spell",
	"count_as": null,
	"effect": [
	  "sword_shield"
	],
	"passcode": "52097679"
  },
  "00649": {
	"card_name": "Graceful Dice",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "spell",
	"count_as": null,
	"effect": [
	  "atk_up",
	  "random_dice",
	  "player_monsters"
	],
	"passcode": "74137509"
  },
  "00650": {
	"card_name": "Skull Dice",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "spell",
	"count_as": null,
	"effect": [
	  "atk_down",
	  "random_dice",
	  "enemy_monsters"
	],
	"passcode": "00126218"
  },
  "00651": {
	"card_name": "Panther Warrior",
	"attribute": "earth",
	"level": 4,
	"atk": 2000,
	"def": 1600,
	"type": "beast-warrior",
	"count_as": null,
	"effect": [],
	"passcode": "42035044"
  },
  "00652": {
	"card_name": "Giltia the D. Knight",
	"attribute": "light",
	"level": 5,
	"atk": 1850,
	"def": 1500,
	"type": "warrior",
	"count_as": "spellcaster",
	"effect": [],
	"passcode": "51828629"
  },
  "00653": {
	"card_name": "Axe Raider",
	"attribute": "earth",
	"level": 4,
	"atk": 1700,
	"def": 1150,
	"type": "warrior",
	"count_as": null,
	"effect": [],
	"passcode": "48305365"
  },
  "00654": {
	"card_name": "Armored Lizard",
	"attribute": "earth",
	"level": 4,
	"atk": 1500,
	"def": 1200,
	"type": "reptile",
	"count_as": null,
	"effect": [],
	"passcode": "15480588"
  },
  "00655": {
	"card_name": "Little-Winguard",
	"attribute": "wind",
	"level": 4,
	"atk": 1400,
	"def": 1800,
	"type": "warrior",
	"count_as": null,
	"effect": [],
	"passcode": "90790253"
  },
  "00656": {
	"card_name": "Swordsman of Landstar",
	"attribute": "earth",
	"level": 3,
	"atk": 500,
	"def": 1200,
	"type": "warrior",
	"count_as": null,
	"effect": [],
	"passcode": "03573512"
  },
  "00657": {
	"card_name": "The Legendary Fisherman",
	"attribute": "water",
	"level": 5,
	"atk": 1850,
	"def": 1600,
	"type": "warrior",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "03643300"
  },
  "00658": {
	"card_name": "Rocket Warrior",
	"attribute": "light",
	"level": 4,
	"atk": 1500,
	"def": 1300,
	"type": "warrior",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "rocket_warrior"
	],
	"passcode": "30860696"
  },
  "00659": {
	"card_name": "The Fiend Megacyber",
	"attribute": "dark",
	"level": 6,
	"atk": 2200,
	"def": 1200,
	"type": "warrior",
	"count_as": "fiend",
	"effect": [],
	"passcode": "66362965"
  },
  "00660": {
	"card_name": "Command Knight",
	"attribute": "fire",
	"level": 4,
	"atk": 1200,
	"def": 1900,
	"type": "warrior",
	"count_as": "female",
	"effect": [
	  "on_summon",
	  "friends_power_up",
	  400
	],
	"passcode": "10375182"
  },
  "00661": {
	"card_name": "D.D. Warrior Lady",
	"attribute": "light",
	"level": 4,
	"atk": 1500,
	"def": 1600,
	"type": "warrior",
	"count_as": "female",
	"effect": [
	  "on_attack",
	  "mutual_banish"
	],
	"passcode": "07572887"
  },
  "00662": {
	"card_name": "D.D. Warrior",
	"attribute": "earth",
	"level": 4,
	"atk": 1200,
	"def": 1000,
	"type": "warrior",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "mutual_banish"
	],
	"passcode": "37043180"
  },
  "00663": {
	"card_name": "Red-Eyes Baby Dragon",
	"attribute": "dark",
	"level": 3,
	"atk": 1200,
	"def": 700,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "58257569"
  },
  "00664": {
	"card_name": "Red-Eyes Wyvern",
	"attribute": "wind",
	"level": 4,
	"atk": 1800,
	"def": 1600,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "67300516"
  },
  "00665": {
	"card_name": "Red-Eyes Retro Dragon",
	"attribute": "dark",
	"level": 4,
	"atk": 1700,
	"def": 1600,
	"type": "dragon",
	"count_as": "machine",
	"effect": [],
	"passcode": "53485634"
  },
  "00666": {
	"card_name": "Paladin of Dark Dragon",
	"attribute": "dark",
	"level": 4,
	"atk": 1900,
	"def": 1200,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "piercing"
	],
	"passcode": "71408082"
  },
  "00667": {
	"card_name": "Dark Dragon Ritual",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "ritual",
	"count_as": null,
	"effect": [
	  "ritual",
	  666
	],
	"passcode": "18803791"
  },
  "00668": {
	"card_name": "Hundred Dragon",
	"attribute": "wind",
	"level": 4,
	"atk": 1800,
	"def": 1000,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "self_power_up",
	  100
	],
	"passcode": "90788081"
  },
  "00669": {
	"card_name": "Jinzo - Returner",
	"attribute": "dark",
	"level": 3,
	"atk": 600,
	"def": 1400,
	"type": "machine",
	"count_as": "psychic",
	"effect": [
	  "on_attack",
	  "can_direct"
	],
	"passcode": "09418534"
  },
  "00670": {
	"card_name": "Karbonala Warrior",
	"attribute": "earth",
	"level": 4,
	"atk": 1500,
	"def": 1200,
	"type": "warrior",
	"count_as": null,
	"effect": [],
	"passcode": "54541900"
  },
  "00671": {
	"card_name": "Kagemusha of the Blue Flame",
	"attribute": "earth",
	"level": 2,
	"atk": 800,
	"def": 400,
	"type": "warrior",
	"count_as": null,
	"effect": [],
	"passcode": "15401633"
  },
  "00672": {
	"card_name": "M-Warrior #1",
	"attribute": "earth",
	"level": 3,
	"atk": 1000,
	"def": 500,
	"type": "warrior",
	"count_as": null,
	"effect": [],
	"passcode": "56342351"
  },
  "00673": {
	"card_name": "M-Warrior #2",
	"attribute": "earth",
	"level": 3,
	"atk": 500,
	"def": 1000,
	"type": "warrior",
	"count_as": null,
	"effect": [],
	"passcode": "92731455"
  },
  "00674": {
	"card_name": "Kojikocy",
	"attribute": "earth",
	"level": 4,
	"atk": 1500,
	"def": 1200,
	"type": "warrior",
	"count_as": null,
	"effect": [],
	"passcode": "01184620"
  },
  "00675": {
	"card_name": "Marauding Captain",
	"attribute": "earth",
	"level": 3,
	"atk": 1200,
	"def": 400,
	"type": "warrior",
	"count_as": null,
	"effect": [],
	"passcode": "02460565"
  },
  "00676": {
	"card_name": "Leogun",
	"attribute": "earth",
	"level": 5,
	"atk": 1750,
	"def": 1550,
	"type": "beast",
	"count_as": null,
	"effect": [],
	"passcode": "10538007"
  },
  "00677": {
	"card_name": "Anthrosaurus",
	"attribute": "earth",
	"level": 3,
	"atk": 1000,
	"def": 850,
	"type": "dinosaur",
	"count_as": null,
	"effect": [],
	"passcode": "89904598"
  },
  "00678": {
	"card_name": "Claw Reacher",
	"attribute": "dark",
	"level": 3,
	"atk": 1000,
	"def": 800,
	"type": "fiend",
	"count_as": null,
	"effect": [],
	"passcode": "41218256"
  },
  "00679": {
	"card_name": "Armed Ninja",
	"attribute": "earth",
	"level": 1,
	"atk": 300,
	"def": 300,
	"type": "warrior",
	"count_as": "ninja",
	"effect": [
	  "on_flip",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "09076207"
  },
  "00680": {
	"card_name": "Easter Egg Controller",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "spell",
	"count_as": null,
	"effect": [
	  "special_description"
	],
	"passcode": "40028922"
  },
  "00681": {
	"card_name": "Rainbow Neos",
	"attribute": "light",
	"level": 10,
	"atk": 4500,
	"def": 3000,
	"type": "warrior",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "all_enemy_spelltraps"
	],
	"passcode": "86346643"
  },
  "00682": {
	"card_name": "Elemental HERO Divine Neos",
	"attribute": "light",
	"level": 12,
	"atk": 2500,
	"def": 2500,
	"type": "warrior",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "monster_count_boost",
	  500
	],
	"passcode": "31111109"
  },
  "00683": {
	"card_name": "Elemental HERO Cosmo Neos",
	"attribute": "light",
	"level": 11,
	"atk": 3500,
	"def": 3000,
	"type": "warrior",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "90050480"
  },
  "00684": {
	"card_name": "Elemental HERO Magma Neos",
	"attribute": "fire",
	"level": 9,
	"atk": 3000,
	"def": 2500,
	"type": "warrior",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "monster_count_boost",
	  400
	],
	"passcode": "78512663"
  },
  "00685": {
	"card_name": "Elemental HERO Nebula Neos",
	"attribute": "earth",
	"level": 9,
	"atk": 3000,
	"def": 2500,
	"type": "warrior",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "anti_flip"
	],
	"passcode": "40080312"
  },
  "00686": {
	"card_name": "Elemental HERO Chaos Neos",
	"attribute": "dark",
	"level": 9,
	"atk": 3000,
	"def": 2500,
	"type": "warrior",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "17032740"
  },
  "00687": {
	"card_name": "Elemental HERO Electrum",
	"attribute": "light",
	"level": 10,
	"atk": 2900,
	"def": 2600,
	"type": "warrior",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "monster_count_boost",
	  300
	],
	"passcode": "29343734"
  },
  "00688": {
	"card_name": "Elemental HERO Core",
	"attribute": "earth",
	"level": 9,
	"atk": 2700,
	"def": 2200,
	"type": "warrior",
	"count_as": null,
	"effect": [
	  "on_defend",
	  "ehero_core"
	],
	"passcode": "95486586"
  },
  "00689": {
	"card_name": "Contrast HERO Chaos",
	"attribute": "dark",
	"level": 9,
	"atk": 3000,
	"def": 2600,
	"type": "warrior",
	"count_as": "masked",
	"effect": [
	  "on_attack",
	  "anti_flip"
	],
	"passcode": "23204029"
  },
  "00690": {
	"card_name": "Masked HERO Divine Wind",
	"attribute": "wind",
	"level": 8,
	"atk": 2700,
	"def": 1900,
	"type": "warrior",
	"count_as": "masked",
	"effect": [
	  "on_defend",
	  "cant_die",
	  "earth"
	],
	"passcode": "22093873"
  },
  "00691": {
	"card_name": "Masked HERO Dian",
	"attribute": "earth",
	"level": 8,
	"atk": 2800,
	"def": 3000,
	"type": "warrior",
	"count_as": "masked",
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "62624486"
  },
  "00692": {
	"card_name": "Masked HERO Koga",
	"attribute": "light",
	"level": 8,
	"atk": 2500,
	"def": 1800,
	"type": "warrior",
	"count_as": "masked",
	"effect": [
	  "on_summon",
	  "monster_count_boost",
	  500
	],
	"passcode": "50608164"
  },
  "00693": {
	"card_name": "Masked HERO Acid",
	"attribute": "water",
	"level": 8,
	"atk": 2600,
	"def": 2100,
	"type": "warrior",
	"count_as": "masked",
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "all_enemy_spelltraps"
	],
	"passcode": "29095552"
  },
  "00694": {
	"card_name": "Masked HERO Anki",
	"attribute": "dark",
	"level": 8,
	"atk": 2800,
	"def": 1200,
	"type": "warrior",
	"count_as": "masked",
	"effect": [
	  "on_attack",
	  "can_direct"
	],
	"passcode": "59642500"
  },
  "00695": {
	"card_name": "Mask Change",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "spell",
	"count_as": null,
	"effect": [
	  "special_description"
	],
	"passcode": "21143940"
  },
  "00696": {
	"card_name": "Elemental HERO Terra Firma",
	"attribute": "earth",
	"level": 8,
	"atk": 2500,
	"def": 2000,
	"type": "warrior",
	"count_as": "rock",
	"effect": [
	  "on_summon",
	  "self_power_up",
	  300
	],
	"passcode": "74711057"
  },
  "00697": {
	"card_name": "Elemental HERO Thunder Giant",
	"attribute": "light",
	"level": 6,
	"atk": 2400,
	"def": 1500,
	"type": "warrior",
	"count_as": "thunder",
	"effect": [],
	"passcode": "61204971"
  },
  "00698": {
	"card_name": "Elemental HERO Mudballman",
	"attribute": "earth",
	"level": 6,
	"atk": 1900,
	"def": 3000,
	"type": "warrior",
	"count_as": "aqua",
	"effect": [],
	"passcode": "52031567"
  },
  "00699": {
	"card_name": "Elemental HERO Shining Flare Wingman",
	"attribute": "light",
	"level": 8,
	"atk": 2500,
	"def": 2100,
	"type": "warrior",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "burn",
	  "enemy_atk"
	],
	"passcode": "25366484"
  },
  "00700": {
	"card_name": "Elemental HERO Bladedge",
	"attribute": "earth",
	"level": 7,
	"atk": 2600,
	"def": 1800,
	"type": "warrior",
	"count_as": "machine",
	"effect": [
	  "on_attack",
	  "piercing"
	],
	"passcode": "59793705"
  },
  "00701": {
	"card_name": "Elemental HERO Wildedge",
	"attribute": "earth",
	"level": 8,
	"atk": 2600,
	"def": 2300,
	"type": "warrior",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "piercing"
	],
	"passcode": "10526791"
  },
  "00702": {
	"card_name": "Elemental HERO Plasma Vice",
	"attribute": "earth",
	"level": 8,
	"atk": 2600,
	"def": 2300,
	"type": "warrior",
	"count_as": "thunder",
	"effect": [
	  "on_attack",
	  "piercing"
	],
	"passcode": "60493189"
  },
  "00703": {
	"card_name": "Elemental HERO Neos",
	"attribute": "light",
	"level": 7,
	"atk": 2500,
	"def": 2000,
	"type": "warrior",
	"count_as": null,
	"effect": [],
	"passcode": "89943723"
  },
  "00704": {
	"card_name": "Elemental HERO Air Neos",
	"attribute": "wind",
	"level": 7,
	"atk": 2500,
	"def": 2000,
	"type": "warrior",
	"count_as": "winged beast",
	"effect": [
	  "on_summon",
	  "air_neos"
	],
	"passcode": "11502550"
  },
  "00705": {
	"card_name": "Elemental HERO Flare Neos",
	"attribute": "fire",
	"level": 7,
	"atk": 2500,
	"def": 2000,
	"type": "warrior",
	"count_as": "pyro",
	"effect": [
	  "on_summon",
	  "self_power_up",
	  "spelltrap_count"
	],
	"passcode": "81566151"
  },
  "00706": {
	"card_name": "Elemental HERO Grand Neos",
	"attribute": "earth",
	"level": 7,
	"atk": 2500,
	"def": 2000,
	"type": "warrior",
	"count_as": "rock",
	"effect": [],
	"passcode": "48996569"
  },
  "00707": {
	"card_name": "Elemental HERO Glow Neos",
	"attribute": "light",
	"level": 7,
	"atk": 2500,
	"def": 2000,
	"type": "warrior",
	"count_as": "fairy",
	"effect": [],
	"passcode": "85507811"
  },
  "00708": {
	"card_name": "Elemental HERO Aqua Neos",
	"attribute": "water",
	"level": 7,
	"atk": 2500,
	"def": 2000,
	"type": "warrior",
	"count_as": "fish",
	"effect": [
	  "on_attack",
	  "mill",
	  1
	],
	"passcode": "55171412"
  },
  "00709": {
	"card_name": "Elemental HERO Dark Neos",
	"attribute": "dark",
	"level": 7,
	"atk": 2500,
	"def": 2000,
	"type": "warrior",
	"count_as": "fiend",
	"effect": [
	  "on_attack",
	  "anti_flip"
	],
	"passcode": "28677304"
  },
  "00710": {
	"card_name": "Masked HERO Blast",
	"attribute": "wind",
	"level": 6,
	"atk": 2200,
	"def": 1800,
	"type": "warrior",
	"count_as": "masked",
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "89870349"
  },
  "00711": {
	"card_name": "Masked HERO Goka",
	"attribute": "fire",
	"level": 6,
	"atk": 2200,
	"def": 1800,
	"type": "warrior",
	"count_as": "masked",
	"effect": [
	  "on_summon",
	  "self_power_up",
	  100
	],
	"passcode": "58147549"
  },
  "00712": {
	"card_name": "Masked HERO Vapor",
	"attribute": "water",
	"level": 6,
	"atk": 2400,
	"def": 2000,
	"type": "warrior",
	"count_as": "masked",
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "10920352"
  },
  "00713": {
	"card_name": "Masked HERO Dark Law",
	"attribute": "dark",
	"level": 6,
	"atk": 2400,
	"def": 1800,
	"type": "warrior",
	"count_as": "masked",
	"effect": [
	  "on_attack",
	  "mill",
	  1
	],
	"passcode": "58481572"
  },
  "00714": {
	"card_name": "Elemental HERO Avian",
	"attribute": "wind",
	"level": 3,
	"atk": 1000,
	"def": 1000,
	"type": "warrior",
	"count_as": "winged beast",
	"effect": [],
	"passcode": "21844576"
  },
  "00715": {
	"card_name": "Elemental HERO Burstinatrix",
	"attribute": "fire",
	"level": 3,
	"atk": 1200,
	"def": 800,
	"type": "warrior",
	"count_as": "female",
	"effect": [],
	"passcode": "58932615"
  },
  "00716": {
	"card_name": "Elemental HERO Clayman",
	"attribute": "earth",
	"level": 4,
	"atk": 800,
	"def": 2000,
	"type": "warrior",
	"count_as": "rock",
	"effect": [],
	"passcode": "84327329"
  },
  "00717": {
	"card_name": "Elemental HERO Sparkman",
	"attribute": "light",
	"level": 4,
	"atk": 1600,
	"def": 1400,
	"type": "warrior",
	"count_as": "thunder",
	"effect": [],
	"passcode": "20721928"
  },
  "00718": {
	"card_name": "Elemental HERO Bubbleman",
	"attribute": "water",
	"level": 4,
	"atk": 800,
	"def": 1200,
	"type": "warrior",
	"count_as": "aqua",
	"effect": [],
	"passcode": "79979666"
  },
  "00719": {
	"card_name": "Elemental HERO Shadow Mist",
	"attribute": "dark",
	"level": 4,
	"atk": 1000,
	"def": 1500,
	"type": "warrior",
	"count_as": "female",
	"effect": [],
	"passcode": "50720316"
  },
  "00720": {
	"card_name": "Elemental HERO Stratos",
	"attribute": "wind",
	"level": 4,
	"atk": 1800,
	"def": 300,
	"type": "warrior",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "40044918"
  },
  "00721": {
	"card_name": "Elemental HERO Blazeman",
	"attribute": "fire",
	"level": 4,
	"atk": 1200,
	"def": 1800,
	"type": "warrior",
	"count_as": "pyro",
	"effect": [],
	"passcode": "63060238"
  },
  "00722": {
	"card_name": "Elemental HERO Wildheart",
	"attribute": "earth",
	"level": 4,
	"atk": 1500,
	"def": 1600,
	"type": "warrior",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "86188410"
  },
  "00723": {
	"card_name": "Elemental HERO Prisma",
	"attribute": "light",
	"level": 4,
	"atk": 1700,
	"def": 1100,
	"type": "warrior",
	"count_as": "rock",
	"effect": [],
	"passcode": "89312388"
  },
  "00724": {
	"card_name": "Elemental HERO Necroshade",
	"attribute": "dark",
	"level": 5,
	"atk": 1600,
	"def": 1800,
	"type": "warrior",
	"count_as": "fiend",
	"effect": [],
	"passcode": "89252153"
  },
  "00725": {
	"card_name": "Elemental HERO Neos Alius",
	"attribute": "light",
	"level": 4,
	"atk": 1900,
	"def": 1300,
	"type": "warrior",
	"count_as": null,
	"effect": [],
	"passcode": "69884162"
  },
  "00726": {
	"card_name": "Neo Space Connector",
	"attribute": "light",
	"level": 4,
	"atk": 800,
	"def": 1800,
	"type": "warrior",
	"count_as": null,
	"effect": [],
	"passcode": "85840608"
  },
  "00727": {
	"card_name": "Winged Kuriboh",
	"attribute": "light",
	"level": 1,
	"atk": 300,
	"def": 200,
	"type": "fairy",
	"count_as": "winged beast",
	"effect": [
	  "on_defend",
	  "no_damage"
	],
	"passcode": "57116033"
  },
  "00728": {
	"card_name": "Elemental HERO Necroid Shaman",
	"attribute": "dark",
	"level": 6,
	"atk": 1900,
	"def": 1800,
	"type": "warrior",
	"count_as": null,
	"effect": [],
	"passcode": "81003500"
  },
  "00729": {
	"card_name": "Elemental HERO Wild Wingman",
	"attribute": "earth",
	"level": 8,
	"atk": 1900,
	"def": 2300,
	"type": "warrior",
	"count_as": "winged beast",
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "55615891"
  },
  "00730": {
	"card_name": "Elemental HERO Mariner",
	"attribute": "water",
	"level": 5,
	"atk": 1400,
	"def": 1000,
	"type": "warrior",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "can_direct"
	],
	"passcode": "14225239"
  },
  "00731": {
	"card_name": "Elemental HERO Steam Healer",
	"attribute": "water",
	"level": 5,
	"atk": 1800,
	"def": 1000,
	"type": "warrior",
	"count_as": "machine",
	"effect": [
	  "on_attack",
	  "lifepoint_up",
	  1000
	],
	"passcode": "81197327"
  },
  "00732": {
	"card_name": "Neo-Spacian Air Hummingbird",
	"attribute": "wind",
	"level": 3,
	"atk": 800,
	"def": 600,
	"type": "winged beast",
	"count_as": "warrior",
	"effect": [
	  "on_summon",
	  "lifepoint_up",
	  2000
	],
	"passcode": "54959865"
  },
  "00733": {
	"card_name": "Neo-Spacian Flare Scarab",
	"attribute": "fire",
	"level": 3,
	"atk": 500,
	"def": 500,
	"type": "insect",
	"count_as": "pyro",
	"effect": [
	  "on_summon",
	  "self_power_up",
	  "spelltrap_count"
	],
	"passcode": "89621922"
  },
  "00734": {
	"card_name": "Neo-Spacian Grand Mole",
	"attribute": "earth",
	"level": 3,
	"atk": 900,
	"def": 300,
	"type": "rock",
	"count_as": "beast",
	"effect": [],
	"passcode": "80344569"
  },
  "00735": {
	"card_name": "Neo-Spacian Glow Moss",
	"attribute": "light",
	"level": 3,
	"atk": 300,
	"def": 900,
	"type": "plant",
	"count_as": "fairy",
	"effect": [
	  "on_attack",
	  "change_position"
	],
	"passcode": "17732278"
  },
  "00736": {
	"card_name": "Neo-Spacian Aqua Dolphin",
	"attribute": "water",
	"level": 3,
	"atk": 600,
	"def": 800,
	"type": "warrior",
	"count_as": "fish",
	"effect": [
	  "on_attack",
	  "burn",
	  500
	],
	"passcode": "17955766"
  },
  "00737": {
	"card_name": "Neo-Spacian Dark Panther",
	"attribute": "dark",
	"level": 3,
	"atk": 1000,
	"def": 500,
	"type": "beast",
	"count_as": "fiend",
	"effect": [
	  "on_summon",
	  "copy_atk"
	],
	"passcode": "43237273"
  },
  "00738": {
	"card_name": "Elemental HERO Voltic",
	"attribute": "light",
	"level": 4,
	"atk": 1000,
	"def": 1500,
	"type": "thunder",
	"count_as": "warrior",
	"effect": [],
	"passcode": "09327502"
  },
  "00739": {
	"card_name": "Elemental HERO Ocean",
	"attribute": "water",
	"level": 4,
	"atk": 1500,
	"def": 1200,
	"type": "warrior",
	"count_as": "fish",
	"effect": [],
	"passcode": "37195861"
  },
  "00740": {
	"card_name": "Elemental HERO Woodsman",
	"attribute": "earth",
	"level": 4,
	"atk": 1000,
	"def": 2000,
	"type": "warrior",
	"count_as": "plant",
	"effect": [],
	"passcode": "75434695"
  },
  "00741": {
	"card_name": "Elemental HERO Poison Rose",
	"attribute": "earth",
	"level": 6,
	"atk": 1900,
	"def": 2000,
	"type": "plant",
	"count_as": "female",
	"effect": [
	  "on_summon",
	  "self_power_up",
	  200
	],
	"passcode": "51085303"
  },
  "00742": {
	"card_name": "Elemental HERO Heat",
	"attribute": "fire",
	"level": 4,
	"atk": 1600,
	"def": 1200,
	"type": "pyro",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "self_power_up",
	  200
	],
	"passcode": "98266377"
  },
  "00743": {
	"card_name": "Elemental HERO Lady Heat",
	"attribute": "fire",
	"level": 4,
	"atk": 1300,
	"def": 1000,
	"type": "pyro",
	"count_as": "female",
	"effect": [
	  "on_attack",
	  "burn",
	  200
	],
	"passcode": "95362816"
  },
  "00744": {
	"card_name": "Honest",
	"attribute": "light",
	"level": 4,
	"atk": 1100,
	"def": 1900,
	"type": "fairy",
	"count_as": "winged beast",
	"effect": [
	  "on_summon",
	  "honest"
	],
	"passcode": "37742478"
  },
  "00745": {
	"card_name": "Elemental HERO Darkbright",
	"attribute": "dark",
	"level": 6,
	"atk": 2000,
	"def": 1000,
	"type": "warrior",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "piercing"
	],
	"passcode": "41517968"
  },
  "00746": {
	"card_name": "Elemental HERO Inferno",
	"attribute": "fire",
	"level": 8,
	"atk": 2300,
	"def": 1600,
	"type": "pyro",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "self_power_up",
	  400
	],
	"passcode": "68745629"
  },
  "00747": {
	"card_name": "Elemental HERO Rampart Blaster",
	"attribute": "earth",
	"level": 6,
	"atk": 2000,
	"def": 2500,
	"type": "warrior",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "change_position"
	],
	"passcode": "47737087"
  },
  "00748": {
	"card_name": "Elemental HERO Flame Wingman",
	"attribute": "wind",
	"level": 6,
	"atk": 2100,
	"def": 1200,
	"type": "warrior",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "burn",
	  "enemy_atk"
	],
	"passcode": "35809262"
  },
  "00749": {
	"card_name": "Dark Catapulter",
	"attribute": "earth",
	"level": 4,
	"atk": 1000,
	"def": 1500,
	"type": "machine",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "33875961"
  },
  "00750": {
	"card_name": "Hero Kid",
	"attribute": "earth",
	"level": 2,
	"atk": 300,
	"def": 600,
	"type": "warrior",
	"count_as": null,
	"effect": [],
	"passcode": "32679370"
  },
  "00751": {
	"card_name": "Wroughtweiler",
	"attribute": "earth",
	"level": 3,
	"atk": 800,
	"def": 1200,
	"type": "machine",
	"count_as": "beast",
	"effect": [],
	"passcode": "06480253"
  },
  "00752": {
	"card_name": "Card Blocker",
	"attribute": "earth",
	"level": 3,
	"atk": 400,
	"def": 400,
	"type": "warrior",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "deck_for_stat",
	  "def"
	],
	"passcode": "42256406"
  },
  "00753": {
	"card_name": "Spell Striker",
	"attribute": "earth",
	"level": 3,
	"atk": 600,
	"def": 200,
	"type": "warrior",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "can_direct"
	],
	"passcode": "93187568"
  },
  "00754": {
	"card_name": "Card Trooper",
	"attribute": "earth",
	"level": 3,
	"atk": 400,
	"def": 400,
	"type": "machine",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "deck_for_stat",
	  "atk"
	],
	"passcode": "85087012"
  },
  "00755": {
	"card_name": "Rallis the Star Bird",
	"attribute": "wind",
	"level": 3,
	"atk": 800,
	"def": 800,
	"type": "winged beast",
	"count_as": null,
	"effect": [],
	"passcode": "41382147"
  },
  "00756": {
	"card_name": "Gallis the Star Beast",
	"attribute": "earth",
	"level": 3,
	"atk": 800,
	"def": 800,
	"type": "beast",
	"count_as": null,
	"effect": [],
	"passcode": "30915572"
  },
  "00757": {
	"card_name": "Chrysalis Dolphin",
	"attribute": "water",
	"level": 2,
	"atk": 400,
	"def": 600,
	"type": "fish",
	"count_as": null,
	"effect": [],
	"passcode": "42682609"
  },
  "00758": {
	"card_name": "Chrysalis Chicky",
	"attribute": "wind",
	"level": 2,
	"atk": 600,
	"def": 400,
	"type": "winged beast",
	"count_as": null,
	"effect": [],
	"passcode": "17363041"
  },
  "00759": {
	"card_name": "Chrysalis Larva",
	"attribute": "fire",
	"level": 2,
	"atk": 300,
	"def": 300,
	"type": "insect",
	"count_as": null,
	"effect": [],
	"passcode": "16241441"
  },
  "00760": {
	"card_name": "Chrysalis Mole",
	"attribute": "earth",
	"level": 2,
	"atk": 700,
	"def": 100,
	"type": "rock",
	"count_as": null,
	"effect": [],
	"passcode": "42239546"
  },
  "00761": {
	"card_name": "Chrysalis Pantail",
	"attribute": "dark",
	"level": 2,
	"atk": 800,
	"def": 300,
	"type": "beast",
	"count_as": null,
	"effect": [],
	"passcode": "43751755"
  },
  "00762": {
	"card_name": "Chrysalis Pinny",
	"attribute": "light",
	"level": 2,
	"atk": 100,
	"def": 700,
	"type": "plant",
	"count_as": null,
	"effect": [],
	"passcode": "29246354"
  },
  "00763": {
	"card_name": "Elemental HERO Knospe",
	"attribute": "earth",
	"level": 3,
	"atk": 600,
	"def": 1000,
	"type": "plant",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "can_direct"
	],
	"passcode": "62107981"
  },
  "00764": {
	"card_name": "Elemental HERO Ice Edge",
	"attribute": "water",
	"level": 3,
	"atk": 800,
	"def": 900,
	"type": "warrior",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "can_direct"
	],
	"passcode": "41077745"
  },
  "00765": {
	"card_name": "Elemental HERO Flash",
	"attribute": "light",
	"level": 4,
	"atk": 1100,
	"def": 1600,
	"type": "warrior",
	"count_as": "thunder",
	"effect": [],
	"passcode": "69572169"
  },
  "00766": {
	"card_name": "Elemental HERO Great Tornado",
	"attribute": "wind",
	"level": 8,
	"atk": 2800,
	"def": 2200,
	"type": "warrior",
	"count_as": "winged beast",
	"effect": [],
	"passcode": "03642509"
  },
  "00767": {
	"card_name": "Elemental HERO Nova Master",
	"attribute": "fire",
	"level": 8,
	"atk": 2600,
	"def": 2100,
	"type": "warrior",
	"count_as": "pyro",
	"effect": [],
	"passcode": "01945387"
  },
  "00768": {
	"card_name": "Elemental HERO Gaia",
	"attribute": "earth",
	"level": 6,
	"atk": 2200,
	"def": 2600,
	"type": "warrior",
	"count_as": "rock",
	"effect": [],
	"passcode": "16304628"
  },
  "00769": {
	"card_name": "Elemental HERO The Shining",
	"attribute": "light",
	"level": 8,
	"atk": 2600,
	"def": 2100,
	"type": "warrior",
	"count_as": "fairy",
	"effect": [],
	"passcode": "22061412"
  },
  "00770": {
	"card_name": "Elemental HERO Absolute Zero",
	"attribute": "water",
	"level": 8,
	"atk": 2500,
	"def": 2000,
	"type": "warrior",
	"count_as": "aqua",
	"effect": [],
	"passcode": "40854197"
  },
  "00771": {
	"card_name": "Elemental HERO Escuridao",
	"attribute": "dark",
	"level": 8,
	"atk": 2500,
	"def": 2000,
	"type": "warrior",
	"count_as": "fiend",
	"effect": [],
	"passcode": "33574806"
  },
  "00772": {
	"card_name": "Elemental HERO Storm Neos",
	"attribute": "wind",
	"level": 9,
	"atk": 3000,
	"def": 2500,
	"type": "warrior",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "all_enemy_spelltraps"
	],
	"passcode": "49352945"
  },
  "00773": {
	"card_name": "Divine Neos Ritual",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "ritual",
	"count_as": null,
	"effect": [
	  "ritual",
	  682
	],
	"passcode": "69270537"
  },
  "00774": {
	"card_name": "Dark Honest",
	"attribute": "dark",
	"level": 4,
	"atk": 1100,
	"def": 1900,
	"type": "fairy",
	"count_as": "fiend",
	"effect": [
	  "on_summon",
	  "honest"
	],
	"passcode": "26914168"
  },
  "00775": {
	"card_name": "Rainbow Dragon",
	"attribute": "light",
	"level": 10,
	"atk": 4000,
	"def": 0,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "monster_count_boost",
	  250
	],
	"passcode": "79856792"
  },
  "00776": {
	"card_name": "Rainbow Dark Dragon",
	"attribute": "dark",
	"level": 10,
	"atk": 4000,
	"def": 0,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "monster_count_boost",
	  250
	],
	"passcode": "79407975"
  },
  "00777": {
	"card_name": "Rainbow Overdragon",
	"attribute": "light",
	"level": 12,
	"atk": 4000,
	"def": 0,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "monster_count_boost",
	  500
	],
	"passcode": "37440988"
  },
  "00778": {
	"card_name": "Gem-Knight Lady Brilliant Diamond",
	"attribute": "earth",
	"level": 10,
	"atk": 3400,
	"def": 2000,
	"type": "rock",
	"count_as": "female",
	"effect": [],
	"passcode": "19355597"
  },
  "00779": {
	"card_name": "Gem-Knight Master Diamond",
	"attribute": "earth",
	"level": 9,
	"atk": 2900,
	"def": 2500,
	"type": "rock",
	"count_as": "gem",
	"effect": [
	  "on_summon",
	  "self_power_up",
	  100
	],
	"passcode": "39512984"
  },
  "00780": {
	"card_name": "Gem-Knight Zirconia",
	"attribute": "earth",
	"level": 8,
	"atk": 2900,
	"def": 2500,
	"type": "rock",
	"count_as": "gem",
	"effect": [],
	"passcode": "08692301"
  },
  "00781": {
	"card_name": "The Tripper Mercury",
	"attribute": "water",
	"level": 8,
	"atk": 2000,
	"def": 2000,
	"type": "aqua",
	"count_as": "female",
	"effect": [
	  "on_summon",
	  "stop_defense"
	],
	"passcode": "03912064"
  },
  "00782": {
	"card_name": "Gem-Knight Citrine",
	"attribute": "earth",
	"level": 7,
	"atk": 2200,
	"def": 1950,
	"type": "pyro",
	"count_as": "gem",
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "67985943"
  },
  "00783": {
	"card_name": "Gem-Knight Crystal",
	"attribute": "earth",
	"level": 7,
	"atk": 2450,
	"def": 1950,
	"type": "rock",
	"count_as": "gem",
	"effect": [],
	"passcode": "76908448"
  },
  "00784": {
	"card_name": "Gem-Knight Lady Lapis Lazuli",
	"attribute": "earth",
	"level": 5,
	"atk": 2400,
	"def": 1000,
	"type": "rock",
	"count_as": "gem",
	"effect": [
	  "on_attack",
	  "burn",
	  500
	],
	"passcode": "47611119"
  },
  "00785": {
	"card_name": "Gem-Knight Prismaura",
	"attribute": "earth",
	"level": 7,
	"atk": 2450,
	"def": 1400,
	"type": "thunder",
	"count_as": "gem",
	"effect": [],
	"passcode": "93379652"
  },
  "00786": {
	"card_name": "Gem-Knight Ruby",
	"attribute": "earth",
	"level": 6,
	"atk": 2500,
	"def": 1300,
	"type": "pyro",
	"count_as": "gem",
	"effect": [
	  "on_attack",
	  "piercing"
	],
	"passcode": "76614340"
  },
  "00787": {
	"card_name": "Gem-Knight Seraphinite",
	"attribute": "earth",
	"level": 5,
	"atk": 2300,
	"def": 1400,
	"type": "fairy",
	"count_as": "gem",
	"effect": [],
	"passcode": "03113836"
  },
  "00788": {
	"card_name": "Crystal Beast Amber Mammoth",
	"attribute": "earth",
	"level": 4,
	"atk": 1700,
	"def": 1600,
	"type": "beast",
	"count_as": "crystal",
	"effect": [],
	"passcode": "69937550"
  },
  "00789": {
	"card_name": "Crystal Beast Emerald Tortoise",
	"attribute": "water",
	"level": 3,
	"atk": 600,
	"def": 2000,
	"type": "aqua",
	"count_as": "crystal",
	"effect": [],
	"passcode": "68215963"
  },
  "00790": {
	"card_name": "Crystal Beast Sapphire Pegasus",
	"attribute": "wind",
	"level": 4,
	"atk": 1800,
	"def": 1200,
	"type": "beast",
	"count_as": "crystal",
	"effect": [],
	"passcode": "07093411"
  },
  "00791": {
	"card_name": "Crystal Beast Topaz Tiger",
	"attribute": "earth",
	"level": 4,
	"atk": 1600,
	"def": 1000,
	"type": "beast",
	"count_as": "crystal",
	"effect": [],
	"passcode": "95600067"
  },
  "00792": {
	"card_name": "Crystal Beast Ruby Carbuncle",
	"attribute": "light",
	"level": 3,
	"atk": 300,
	"def": 300,
	"type": "fairy",
	"count_as": "crystal",
	"effect": [],
	"passcode": "32710364"
  },
  "00793": {
	"card_name": "Crystal Beast Amethyst Cat",
	"attribute": "earth",
	"level": 3,
	"atk": 1200,
	"def": 400,
	"type": "beast",
	"count_as": "crystal",
	"effect": [],
	"passcode": "32933942"
  },
  "00794": {
	"card_name": "Crystal Beast Cobalt Eagle",
	"attribute": "wind",
	"level": 4,
	"atk": 1400,
	"def": 800,
	"type": "winged beast",
	"count_as": "crystal",
	"effect": [],
	"passcode": "21698716"
  },
  "00795": {
	"card_name": "4-Starred Ladybug of Doom",
	"attribute": "wind",
	"level": 3,
	"atk": 800,
	"def": 1200,
	"type": "insect",
	"count_as": null,
	"effect": [
	  "on_flip",
	  "destroy_card",
	  "level4_enemy_monsters"
	],
	"passcode": "83994646"
  },
  "00796": {
	"card_name": "Primitive Butterfly",
	"attribute": "wind",
	"level": 5,
	"atk": 1200,
	"def": 900,
	"type": "insect",
	"count_as": null,
	"effect": [],
	"passcode": "98154550"
  },
  "00797": {
	"card_name": "Gem-Armadillo",
	"attribute": "earth",
	"level": 4,
	"atk": 1700,
	"def": 500,
	"type": "rock",
	"count_as": "gem",
	"effect": [],
	"passcode": "27004302"
  },
  "00798": {
	"card_name": "Gem-Elephant",
	"attribute": "earth",
	"level": 3,
	"atk": 400,
	"def": 1900,
	"type": "rock",
	"count_as": "gem",
	"effect": [],
	"passcode": "19019586"
  },
  "00799": {
	"card_name": "Gem-Merchant",
	"attribute": "earth",
	"level": 3,
	"atk": 1000,
	"def": 1000,
	"type": "spellcaster",
	"count_as": "gem",
	"effect": [
	  "on_summon",
	  "count_as_power_up",
	  500
	],
	"passcode": "53408006"
  },
  "00800": {
	"card_name": "Gem-Turtle",
	"attribute": "earth",
	"level": 4,
	"atk": 0,
	"def": 2000,
	"type": "rock",
	"count_as": "gem",
	"effect": [],
	"passcode": "64734090"
  },
  "00801": {
	"card_name": "Gem-Knight Alexandrite",
	"attribute": "earth",
	"level": 4,
	"atk": 1800,
	"def": 1200,
	"type": "rock",
	"count_as": "gem",
	"effect": [],
	"passcode": "90019393"
  },
  "00802": {
	"card_name": "Gem-Knight Amber",
	"attribute": "earth",
	"level": 4,
	"atk": 1600,
	"def": 1400,
	"type": "thunder",
	"count_as": "gem",
	"effect": [],
	"passcode": "72056560"
  },
  "00803": {
	"card_name": "Gem-Knight Amethyst",
	"attribute": "earth",
	"level": 7,
	"atk": 1950,
	"def": 2450,
	"type": "aqua",
	"count_as": "gem",
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "all_enemy_spelltraps"
	],
	"passcode": "71616908"
  },
  "00804": {
	"card_name": "Gem-Knight Aquamarine",
	"attribute": "earth",
	"level": 6,
	"atk": 1400,
	"def": 2600,
	"type": "aqua",
	"count_as": "gem",
	"effect": [
	  "on_attack",
	  "change_position"
	],
	"passcode": "13108445"
  },
  "00805": {
	"card_name": "Gem-Knight Emerald",
	"attribute": "earth",
	"level": 4,
	"atk": 1800,
	"def": 800,
	"type": "rock",
	"count_as": "gem",
	"effect": [],
	"passcode": "69243722"
  },
  "00806": {
	"card_name": "Gem-Knight Garnet",
	"attribute": "earth",
	"level": 4,
	"atk": 1900,
	"def": 0,
	"type": "pyro",
	"count_as": "gem",
	"effect": [],
	"passcode": "91731841"
  },
  "00807": {
	"card_name": "Gem-Knight Iolite",
	"attribute": "earth",
	"level": 4,
	"atk": 1300,
	"def": 2000,
	"type": "aqua",
	"count_as": "gem",
	"effect": [],
	"passcode": "45662855"
  },
  "00808": {
	"card_name": "Gem-Knight Obsidian",
	"attribute": "earth",
	"level": 3,
	"atk": 1500,
	"def": 1200,
	"type": "rock",
	"count_as": "gem",
	"effect": [],
	"passcode": "19163116"
  },
  "00809": {
	"card_name": "Gem-Knight Sapphire",
	"attribute": "earth",
	"level": 4,
	"atk": 0,
	"def": 2100,
	"type": "aqua",
	"count_as": "gem",
	"effect": [],
	"passcode": "27126980"
  },
  "00810": {
	"card_name": "Gem-Knight Sardonyx",
	"attribute": "earth",
	"level": 4,
	"atk": 1800,
	"def": 900,
	"type": "pyro",
	"count_as": "gem",
	"effect": [],
	"passcode": "43114901"
  },
  "00811": {
	"card_name": "Gem-Knight Topaz",
	"attribute": "earth",
	"level": 6,
	"atk": 1800,
	"def": 1800,
	"type": "thunder",
	"count_as": "gem",
	"effect": [
	  "on_attack",
	  "burn",
	  "enemy_atk"
	],
	"passcode": "49597193"
  },
  "00812": {
	"card_name": "Gem-Knight Tourmaline",
	"attribute": "earth",
	"level": 4,
	"atk": 1600,
	"def": 1800,
	"type": "thunder",
	"count_as": "gem",
	"effect": [],
	"passcode": "54620698"
  },
  "00813": {
	"card_name": "Gem-Knight Lapis",
	"attribute": "earth",
	"level": 3,
	"atk": 1200,
	"def": 100,
	"type": "rock",
	"count_as": "gem",
	"effect": [],
	"passcode": "99645428"
  },
  "00814": {
	"card_name": "Gem-Knight Lazuli",
	"attribute": "earth",
	"level": 1,
	"atk": 600,
	"def": 100,
	"type": "rock",
	"count_as": "gem",
	"effect": [],
	"passcode": "81846636"
  },
  "00815": {
	"card_name": "Stealth Bird",
	"attribute": "dark",
	"level": 3,
	"atk": 700,
	"def": 1700,
	"type": "winged beast",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "lifepoint_up",
	  1000
	],
	"passcode": "03510565"
  },
  "00816": {
	"card_name": "Mobile Base - Super Vehicroid",
	"attribute": "earth",
	"level": 10,
	"atk": 0,
	"def": 5000,
	"type": "machine",
	"count_as": "roid",
	"effect": [
	  "on_summon",
	  "count_as_power_up",
	  1000
	],
	"passcode": "17745969"
  },
  "00817": {
	"card_name": "Barbaroid, the Ultimate Battle Machine",
	"attribute": "earth",
	"level": 12,
	"atk": 4000,
	"def": 4000,
	"type": "machine",
	"count_as": "roid",
	"effect": [
	  "on_attack",
	  "anti_flip"
	],
	"passcode": "54702678"
  },
  "00818": {
	"card_name": "Super Vehicroid - Stealth Union",
	"attribute": "earth",
	"level": 9,
	"atk": 3600,
	"def": 3000,
	"type": "machine",
	"count_as": "roid",
	"effect": [
	  "on_attack",
	  "piercing"
	],
	"passcode": "03897065"
  },
  "00819": {
	"card_name": "Super Vehicroid Jumbo Drill",
	"attribute": "earth",
	"level": 8,
	"atk": 3000,
	"def": 2000,
	"type": "machine",
	"count_as": "roid",
	"effect": [
	  "on_attack",
	  "piercing"
	],
	"passcode": "36256625"
  },
  "00820": {
	"card_name": "UFOroid Fighter",
	"attribute": "light",
	"level": 10,
	"atk": 0,
	"def": 0,
	"type": "machine",
	"count_as": "roid",
	"effect": [
	  "on_summon",
	  "copy_atk"
	],
	"passcode": "32752319"
  },
  "00821": {
	"card_name": "Dragonroid",
	"attribute": "wind",
	"level": 8,
	"atk": 2900,
	"def": 1000,
	"type": "machine",
	"count_as": "roid",
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "09069157"
  },
  "00822": {
	"card_name": "Ambulance Rescueroid",
	"attribute": "fire",
	"level": 6,
	"atk": 2300,
	"def": 1800,
	"type": "machine",
	"count_as": "roid",
	"effect": [],
	"passcode": "98927491"
  },
  "00823": {
	"card_name": "Cyber Dragon",
	"attribute": "light",
	"level": 5,
	"atk": 2100,
	"def": 1600,
	"type": "machine",
	"count_as": "dragon",
	"effect": [],
	"passcode": "70095154"
  },
  "00824": {
	"card_name": "Armoroid",
	"attribute": "earth",
	"level": 8,
	"atk": 2700,
	"def": 2000,
	"type": "machine",
	"count_as": "roid",
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "all_enemy_spelltraps"
	],
	"passcode": "73333463"
  },
  "00825": {
	"card_name": "Machine King",
	"attribute": "earth",
	"level": 6,
	"atk": 2200,
	"def": 2000,
	"type": "machine",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "self_power_up",
	  100
	],
	"passcode": "46700124"
  },
  "00826": {
	"card_name": "Red Hypernova Dragon",
	"attribute": "dark",
	"level": 12,
	"atk": 4500,
	"def": 3000,
	"type": "dragon",
	"count_as": "synchro",
	"effect": [
		"on_summon",
		"ignore_effects"
	],
	"overframe_effect": [
		["on_summon", "self_power_up",500],
		["on_summon", "ignore_effects"]
	],
	"passcode": "30698243"
  },
  "00827": {
	"card_name": "Drillroid",
	"attribute": "earth",
	"level": 4,
	"atk": 1600,
	"def": 1600,
	"type": "machine",
	"count_as": "roid",
	"effect": [
	  "on_attack",
	  "mutual_banish"
	],
	"passcode": "71218746"
  },
  "00828": {
	"card_name": "Expressroid",
	"attribute": "earth",
	"level": 4,
	"atk": 400,
	"def": 1600,
	"type": "machine",
	"count_as": "roid",
	"effect": [],
	"passcode": "00984114"
  },
  "00829": {
	"card_name": "Jetroid",
	"attribute": "wind",
	"level": 4,
	"atk": 1200,
	"def": 1800,
	"type": "machine",
	"count_as": "roid",
	"effect": [],
	"passcode": "43697559"
  },
  "00830": {
	"card_name": "Kiteroid",
	"attribute": "wind",
	"level": 1,
	"atk": 200,
	"def": 400,
	"type": "machine",
	"count_as": "roid",
	"effect": [
	  "on_defend",
	  "no_damage"
	],
	"passcode": "88284331"
  },
  "00831": {
	"card_name": "Patroid",
	"attribute": "earth",
	"level": 4,
	"atk": 1200,
	"def": 1200,
	"type": "machine",
	"count_as": "roid",
	"effect": [],
	"passcode": "71930383"
  },
  "00832": {
	"card_name": "Stealthroid",
	"attribute": "dark",
	"level": 4,
	"atk": 1200,
	"def": 0,
	"type": "machine",
	"count_as": "roid",
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "98049038"
  },
  "00833": {
	"card_name": "Steamroid",
	"attribute": "earth",
	"level": 4,
	"atk": 1800,
	"def": 1800,
	"type": "machine",
	"count_as": "roid",
	"effect": [
	  "on_summon",
	  "count_as_power_up",
	  100
	],
	"passcode": "44729197"
  },
  "00834": {
	"card_name": "Truckroid",
	"attribute": "earth",
	"level": 4,
	"atk": 1000,
	"def": 2000,
	"type": "machine",
	"count_as": "roid",
	"effect": [
	  "on_summon",
	  "count_as_power_up",
	  100
	],
	"passcode": "61538782"
  },
  "00835": {
	"card_name": "UFOroid",
	"attribute": "light",
	"level": 6,
	"atk": 1200,
	"def": 1200,
	"type": "machine",
	"count_as": "roid",
	"effect": [],
	"passcode": "07602840"
  },
  "00836": {
	"card_name": "Pair Cycroid",
	"attribute": "earth",
	"level": 5,
	"atk": 1600,
	"def": 1200,
	"type": "machine",
	"count_as": "roid",
	"effect": [
	  "on_attack",
	  "can_direct"
	],
	"passcode": "16114248"
  },
  "00837": {
	"card_name": "Cyber Phoenix",
	"attribute": "fire",
	"level": 4,
	"atk": 1200,
	"def": 1600,
	"type": "machine",
	"count_as": "cyber",
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "03370104"
  },
  "00838": {
	"card_name": "Infernal Dragon",
	"attribute": "dark",
	"level": 4,
	"atk": 2000,
	"def": 0,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "change_position"
	],
	"passcode": "47754278"
  },
  "00839": {
	"card_name": "Rescueroid",
	"attribute": "fire",
	"level": 6,
	"atk": 1600,
	"def": 1800,
	"type": "machine",
	"count_as": "roid",
	"effect": [],
	"passcode": "24311595"
  },
  "00840": {
	"card_name": "Carrierroid",
	"attribute": "water",
	"level": 4,
	"atk": 1000,
	"def": 800,
	"type": "machine",
	"count_as": "roid",
	"effect": [
	  "on_attack",
	  "anti_flip"
	],
	"passcode": "46848859"
  },
  "00841": {
	"card_name": "Shuttleroid",
	"attribute": "wind",
	"level": 4,
	"atk": 1000,
	"def": 1200,
	"type": "machine",
	"count_as": "roid",
	"effect": [
	  "on_attack",
	  "burn",
	  1000
	],
	"passcode": "10449150"
  },
  "00842": {
	"card_name": "Steam Gyroid",
	"attribute": "earth",
	"level": 6,
	"atk": 2200,
	"def": 1600,
	"type": "machine",
	"count_as": "roid",
	"effect": [],
	"passcode": "05368615"
  },
  "00843": {
	"card_name": "Mixeroid",
	"attribute": "wind",
	"level": 4,
	"atk": 0,
	"def": 2200,
	"type": "machine",
	"count_as": "roid",
	"effect": [],
	"passcode": "71340250"
  },
  "00844": {
	"card_name": "Ambulanceroid",
	"attribute": "earth",
	"level": 3,
	"atk": 300,
	"def": 1200,
	"type": "machine",
	"count_as": "roid",
	"effect": [],
	"passcode": "36378213"
  },
  "00845": {
	"card_name": "Gyroid",
	"attribute": "wind",
	"level": 3,
	"atk": 1000,
	"def": 1000,
	"type": "machine",
	"count_as": "roid",
	"effect": [
	  "on_defend",
	  "cant_die",
	  "earth"
	],
	"passcode": "18325492"
  },
  "00846": {
	"card_name": "Submarineroid",
	"attribute": "water",
	"level": 4,
	"atk": 800,
	"def": 1800,
	"type": "machine",
	"count_as": "roid",
	"effect": [
	  "on_attack",
	  "can_direct"
	],
	"passcode": "99861526"
  },
  "00847": {
	"card_name": "Cycroid",
	"attribute": "earth",
	"level": 3,
	"atk": 800,
	"def": 1000,
	"type": "machine",
	"count_as": "roid",
	"effect": [],
	"passcode": "45945685"
  },
  "00848": {
	"card_name": "Cyber Falcon",
	"attribute": "wind",
	"level": 4,
	"atk": 1400,
	"def": 1200,
	"type": "machine",
	"count_as": "winged beast",
	"effect": [],
	"passcode": "30655537"
  },
  "00849": {
	"card_name": "Bokoichi the Freightening Car",
	"attribute": "dark",
	"level": 2,
	"atk": 500,
	"def": 500,
	"type": "machine",
	"count_as": "train",
	"effect": [],
	"passcode": "08715625"
  },
  "00850": {
	"card_name": "Dekoichi the Battlechanted Locomotive",
	"attribute": "dark",
	"level": 4,
	"atk": 1400,
	"def": 1000,
	"type": "machine",
	"count_as": "train",
	"effect": [
	  "on_summon",
	  "count_as_power_up",
	  500
	],
	"passcode": "87621407"
  },
  "00851": {
	"card_name": "Heavy Mech Support Platform",
	"attribute": "dark",
	"level": 3,
	"atk": 500,
	"def": 500,
	"type": "machine",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "friends_power_up",
	  200
	],
	"passcode": "23265594"
  },
  "00852": {
	"card_name": "Heavy Mech Support Armor",
	"attribute": "light",
	"level": 3,
	"atk": 500,
	"def": 500,
	"type": "machine",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "39890958"
  },
  "00853": {
	"card_name": "Fossil Dragon Skullgios",
	"attribute": "earth",
	"level": 8,
	"atk": 3500,
	"def": 0,
	"type": "rock",
	"count_as": "dinosaur",
	"effect": [
	  "on_attack",
	  "piercing"
	],
	"passcode": "21225115"
  },
  "00854": {
	"card_name": "Sauropod Brachion",
	"attribute": "earth",
	"level": 8,
	"atk": 1500,
	"def": 3000,
	"type": "dinosaur",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "flip_enemy_down"
	],
	"passcode": "41753322"
  },
  "00855": {
	"card_name": "Ultimate Conductor Tyranno",
	"attribute": "light",
	"level": 10,
	"atk": 3500,
	"def": 3200,
	"type": "dinosaur",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "burn",
	  1000
	],
	"passcode": "18940556"
  },
  "00856": {
	"card_name": "Overtex Qoatlus",
	"attribute": "dark",
	"level": 7,
	"atk": 2700,
	"def": 2100,
	"type": "dinosaur",
	"count_as": "fiend",
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "41782653"
  },
  "00857": {
	"card_name": "Dark Driceratops",
	"attribute": "earth",
	"level": 6,
	"atk": 2400,
	"def": 1500,
	"type": "dinosaur",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "piercing"
	],
	"passcode": "65287621"
  },
  "00858": {
	"card_name": "Giant Rex",
	"attribute": "earth",
	"level": 4,
	"atk": 2000,
	"def": 1200,
	"type": "dinosaur",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "self_power_up",
	  200
	],
	"passcode": "80280944"
  },
  "00859": {
	"card_name": "Tyranno Infinity",
	"attribute": "earth",
	"level": 4,
	"atk": 0,
	"def": 0,
	"type": "dinosaur",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "graveyard_power_up",
	  100
	],
	"passcode": "83235263"
  },
  "00860": {
	"card_name": "Super-Ancient Dinobeast",
	"attribute": "earth",
	"level": 8,
	"atk": 2700,
	"def": 1400,
	"type": "dinosaur",
	"count_as": null,
	"effect": [],
	"passcode": "06849042"
  },
  "00861": {
	"card_name": "Frostosaurus",
	"attribute": "water",
	"level": 6,
	"atk": 2600,
	"def": 1700,
	"type": "dinosaur",
	"count_as": null,
	"effect": [],
	"passcode": "06631034"
  },
  "00862": {
	"card_name": "Sabersaurus",
	"attribute": "earth",
	"level": 4,
	"atk": 1900,
	"def": 500,
	"type": "dinosaur",
	"count_as": null,
	"effect": [],
	"passcode": "37265642"
  },
  "00863": {
	"card_name": "Megazowler",
	"attribute": "earth",
	"level": 6,
	"atk": 1800,
	"def": 2000,
	"type": "dinosaur",
	"count_as": null,
	"effect": [],
	"passcode": "75390004"
  },
  "00864": {
	"card_name": "Gilasaurus",
	"attribute": "earth",
	"level": 3,
	"atk": 1400,
	"def": 400,
	"type": "dinosaur",
	"count_as": null,
	"effect": [],
	"passcode": "45894482"
  },
  "00865": {
	"card_name": "Hyper Hammerhead",
	"attribute": "earth",
	"level": 4,
	"atk": 1500,
	"def": 1200,
	"type": "dinosaur",
	"count_as": null,
	"effect": [],
	"passcode": "02671330"
  },
  "00866": {
	"card_name": "Gale Lizard",
	"attribute": "water",
	"level": 4,
	"atk": 1400,
	"def": 700,
	"type": "reptile",
	"count_as": null,
	"effect": [],
	"passcode": "77491079"
  },
  "00867": {
	"card_name": "Mad Sword Beast",
	"attribute": "earth",
	"level": 4,
	"atk": 1400,
	"def": 1200,
	"type": "dinosaur",
	"count_as": "beast",
	"effect": [
	  "on_attack",
	  "piercing"
	],
	"passcode": "79870141"
  },
  "00868": {
	"card_name": "Souleating Oviraptor",
	"attribute": "dark",
	"level": 4,
	"atk": 1800,
	"def": 500,
	"type": "dinosaur",
	"count_as": "fiend",
	"effect": [],
	"passcode": "44335251"
  },
  "00869": {
	"card_name": "Kabazauls",
	"attribute": "water",
	"level": 4,
	"atk": 1700,
	"def": 1500,
	"type": "dinosaur",
	"count_as": "aqua",
	"effect": [],
	"passcode": "51934376"
  },
  "00870": {
	"card_name": "Black Stego",
	"attribute": "earth",
	"level": 4,
	"atk": 1200,
	"def": 2000,
	"type": "dinosaur",
	"count_as": "fiend",
	"effect": [
	  "on_defend",
	  "change_position"
	],
	"passcode": "79409334"
  },
  "00871": {
	"card_name": "Black Ptera",
	"attribute": "wind",
	"level": 3,
	"atk": 1000,
	"def": 500,
	"type": "dinosaur",
	"count_as": "fiend",
	"effect": [],
	"passcode": "90654356"
  },
  "00872": {
	"card_name": "Black Brachios",
	"attribute": "earth",
	"level": 4,
	"atk": 1800,
	"def": 1100,
	"type": "dinosaur",
	"count_as": "fiend",
	"effect": [
	  "on_attack",
	  "change_position"
	],
	"passcode": "50896944"
  },
  "00873": {
	"card_name": "Black Veloci",
	"attribute": "earth",
	"level": 4,
	"atk": 1800,
	"def": 300,
	"type": "dinosaur",
	"count_as": "fiend",
	"effect": [
	  "on_summon",
	  "self_power_up",
	  300
	],
	"passcode": "52319752"
  },
  "00874": {
	"card_name": "Balloon Lizard",
	"attribute": "earth",
	"level": 4,
	"atk": 500,
	"def": 1900,
	"type": "reptile",
	"count_as": null,
	"effect": [],
	"passcode": "39892082"
  },
  "00875": {
	"card_name": "Beatraptor",
	"attribute": "earth",
	"level": 4,
	"atk": 1400,
	"def": 2000,
	"type": "dinosaur",
	"count_as": "winged beast",
	"effect": [
	  "on_attack",
	  "anti_flip"
	],
	"passcode": "46924949"
  },
  "00876": {
	"card_name": "Stegocyber",
	"attribute": "dark",
	"level": 6,
	"atk": 1200,
	"def": 2400,
	"type": "dinosaur",
	"count_as": "machine",
	"effect": [
	  "on_defend",
	  "no_damage"
	],
	"passcode": "99733359"
  },
  "00877": {
	"card_name": "Re: EX",
	"attribute": "light",
	"level": 4,
	"atk": 1900,
	"def": 1200,
	"type": "dinosaur",
	"count_as": null,
	"effect": [],
	"passcode": "18000338"
  },
  "00878": {
	"card_name": "Babycerasaurus",
	"attribute": "earth",
	"level": 2,
	"atk": 500,
	"def": 500,
	"type": "dinosaur",
	"count_as": "egg",
	"effect": [],
	"passcode": "36042004"
  },
  "00879": {
	"card_name": "Petiteranodon",
	"attribute": "earth",
	"level": 2,
	"atk": 500,
	"def": 500,
	"type": "dinosaur",
	"count_as": "egg",
	"effect": [],
	"passcode": "82946847"
  },
  "00880": {
	"card_name": "Servant of Catabolism",
	"attribute": "light",
	"level": 3,
	"atk": 700,
	"def": 500,
	"type": "aqua",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "can_direct"
	],
	"passcode": "02792265"
  },
  "00881": {
	"card_name": "Mad Lobster",
	"attribute": "water",
	"level": 3,
	"atk": 1700,
	"def": 1000,
	"type": "aqua",
	"count_as": "fiend",
	"effect": [],
	"passcode": "97240270"
  },
  "00882": {
	"card_name": "Little D",
	"attribute": "earth",
	"level": 3,
	"atk": 1100,
	"def": 700,
	"type": "dinosaur",
	"count_as": null,
	"effect": [],
	"passcode": "42625254"
  },
  "00883": {
	"card_name": "Cyberdark End Dragon",
	"attribute": "dark",
	"level": 12,
	"atk": 5000,
	"def": 3800,
	"type": "machine",
	"count_as": "cyber",
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "37542782"
  },
  "00884": {
	"card_name": "Cyber End Dragon",
	"attribute": "light",
	"level": 10,
	"atk": 4000,
	"def": 2800,
	"type": "machine",
	"count_as": "cyber",
	"effect": [
	  "on_attack",
	  "piercing"
	],
	"passcode": "01546123"
  },
  "00885": {
	"card_name": "Chimeratech Overdragon",
	"attribute": "dark",
	"level": 9,
	"atk": 0,
	"def": 0,
	"type": "machine",
	"count_as": "cyber",
	"effect": [
	  "on_summon",
	  "monster_count_boost",
	  800
	],
	"passcode": "64599569"
  },
  "00886": {
	"card_name": "Cyber Twin Dragon",
	"attribute": "light",
	"level": 8,
	"atk": 2800,
	"def": 2100,
	"type": "machine",
	"count_as": "cyber",
	"effect": [
	  "on_attack",
	  "multiple_attacker"
	],
	"passcode": "74157028"
  },
  "00887": {
	"card_name": "Cyber Eltanin",
	"attribute": "light",
	"level": 10,
	"atk": 0,
	"def": 0,
	"type": "machine",
	"count_as": "cyber",
	"effect": [
	  "on_summon",
	  "graveyard_power_up",
	  250
	],
	"passcode": "33093439"
  },
  "00888": {
	"card_name": "Chimeratech Fortress Dragon",
	"attribute": "dark",
	"level": 8,
	"atk": 0,
	"def": 0,
	"type": "machine",
	"count_as": "cyber",
	"effect": [
	  "on_summon",
	  "monster_count_boost",
	  1000
	],
	"passcode": "79229522"
  },
  "00889": {
	"card_name": "Chimeratech Megafleet Dragon",
	"attribute": "dark",
	"level": 10,
	"atk": 0,
	"def": 0,
	"type": "machine",
	"count_as": "cyber",
	"effect": [
	  "on_summon",
	  "monster_count_boost",
	  1200
	],
	"passcode": "87116928"
  },
  "00890": {
	"card_name": "Perfect Machine King",
	"attribute": "earth",
	"level": 8,
	"atk": 2700,
	"def": 1500,
	"type": "machine",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "self_power_up",
	  500
	],
	"passcode": "18891691"
  },
  "00891": {
	"card_name": "Cyber Barrier Dragon",
	"attribute": "light",
	"level": 6,
	"atk": 800,
	"def": 2800,
	"type": "machine",
	"count_as": "cyber",
	"effect": [],
	"passcode": "68774379"
  },
  "00892": {
	"card_name": "Cyber Laser Dragon",
	"attribute": "light",
	"level": 7,
	"atk": 2400,
	"def": 1800,
	"type": "machine",
	"count_as": "cyber",
	"effect": [],
	"passcode": "04162088"
  },
  "00893": {
	"card_name": "Cyberdark Dragon",
	"attribute": "dark",
	"level": 8,
	"atk": 1000,
	"def": 1000,
	"type": "machine",
	"count_as": "cyber",
	"effect": [
	  "on_summon",
	  "graveyard_power_up",
	  100
	],
	"passcode": "40418351"
  },
  "00894": {
	"card_name": "Chimeratech Rampage Dragon",
	"attribute": "dark",
	"level": 5,
	"atk": 2100,
	"def": 1600,
	"type": "machine",
	"count_as": "cyber",
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "all_enemy_spelltraps"
	],
	"passcode": "84058253"
  },
  "00895": {
	"card_name": "Cyberdarkness Dragon",
	"attribute": "dark",
	"level": 10,
	"atk": 2000,
	"def": 2000,
	"type": "machine",
	"count_as": "cyberdark",
	"effect": [
	  "on_summon",
	  "graveyard_power_up",
	  200
	],
	"passcode": "18967507"
  },
  "00896": {
	"card_name": "Cyber Ogre 2",
	"attribute": "earth",
	"level": 7,
	"atk": 2600,
	"def": 1900,
	"type": "machine",
	"count_as": "cyber",
	"effect": [],
	"passcode": "37057012"
  },
  "00897": {
	"card_name": "Cyber Ogre",
	"attribute": "earth",
	"level": 5,
	"atk": 1900,
	"def": 1200,
	"type": "machine",
	"count_as": "cyber",
	"effect": [],
	"passcode": "64268668"
  },
  "00898": {
	"card_name": "Cyber Kirin",
	"attribute": "light",
	"level": 3,
	"atk": 300,
	"def": 800,
	"type": "machine",
	"count_as": "cyber",
	"effect": [
	  "on_defend",
	  "no_damage"
	],
	"passcode": "76986005"
  },
  "00899": {
	"card_name": "Proto-Cyber Dragon",
	"attribute": "light",
	"level": 3,
	"atk": 1100,
	"def": 600,
	"type": "machine",
	"count_as": "cyber",
	"effect": [
		"on_summon",
		"summon_friend",
		00823
	],
	"passcode": "26439287"
  },
  "00900": {
	"card_name": "Cyber Larva",
	"attribute": "light",
	"level": 1,
	"atk": 400,
	"def": 600,
	"type": "machine",
	"count_as": "cyber",
	"effect": [
	  "on_defend",
	  "no_damage"
	],
	"passcode": "35050257"
  },
  "00901": {
	"card_name": "Cyber Ouroboros",
	"attribute": "dark",
	"level": 2,
	"atk": 100,
	"def": 600,
	"type": "machine",
	"count_as": "cyber",
	"effect": [],
	"passcode": "30042158"
  },
  "00902": {
	"card_name": "Deep-Eyes White Dragon, the Blue Abyss",
	"attribute": "light",
	"level": 10,
	"atk": 0,
	"def": 0,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "wicked_avatar"
	],
	"passcode": "67886895"
  },
  "00903": {
	"card_name": "Cyber Dragon Zwei",
	"attribute": "light",
	"level": 4,
	"atk": 1500,
	"def": 1000,
	"type": "machine",
	"count_as": "cyber",
	"effect": [
	  "on_summon",
	  "friends_power_up",
	  200
	],
	"passcode": "05373478"
  },
  "00904": {
	"card_name": "Cyber Dragon Drei",
	"attribute": "light",
	"level": 4,
	"atk": 1800,
	"def": 800,
	"type": "machine",
	"count_as": "cyber",
	"effect": [
	  "on_summon",
	  "friends_power_up",
	  300
	],
	"passcode": "59281922"
  },
  "00905": {
	"card_name": "Cyber Dragon Vier",
	"attribute": "light",
	"level": 4,
	"atk": 1100,
	"def": 1600,
	"type": "machine",
	"count_as": "cyber",
	"effect": [
	  "on_summon",
	  "friends_power_up",
	  400
	],
	"passcode": "29975188"
  },
  "00906": {
	"card_name": "Cyberdark Edge",
	"attribute": "dark",
	"level": 4,
	"atk": 800,
	"def": 800,
	"type": "machine",
	"count_as": "cyberdark",
	"effect": [
	  "on_attack",
	  "can_direct"
	],
	"passcode": "77625948"
  },
  "00907": {
	"card_name": "Cyberdark Horn",
	"attribute": "dark",
	"level": 4,
	"atk": 800,
	"def": 800,
	"type": "machine",
	"count_as": "cyberdark",
	"effect": [
	  "on_attack",
	  "piercing"
	],
	"passcode": "41230939"
  },
  "00908": {
	"card_name": "Cyberdark Keel",
	"attribute": "dark",
	"level": 4,
	"atk": 800,
	"def": 800,
	"type": "machine",
	"count_as": "cyberdark",
	"effect": [
	  "on_attack",
	  "burn",
	  300
	],
	"passcode": "03019642"
  },
  "00909": {
	"card_name": "Cyberdark Cannon",
	"attribute": "dark",
	"level": 3,
	"atk": 1600,
	"def": 800,
	"type": "dragon",
	"count_as": "cyberdark",
	"effect": [],
	"passcode": "45078193"
  },
  "00910": {
	"card_name": "Cyberdark Chimera",
	"attribute": "dark",
	"level": 4,
	"atk": 800,
	"def": 2100,
	"type": "machine",
	"count_as": "cyberdark",
	"effect": [],
	"passcode": "05370235"
  },
  "00911": {
	"card_name": "Cyberdark Claw",
	"attribute": "dark",
	"level": 3,
	"atk": 1600,
	"def": 800,
	"type": "dragon",
	"count_as": "cyberdark",
	"effect": [],
	"passcode": "82562802"
  },
  "00912": {
	"card_name": "Armored Cybern",
	"attribute": "wind",
	"level": 4,
	"atk": 0,
	"def": 2000,
	"type": "machine",
	"count_as": null,
	"effect": [],
	"passcode": "67159705"
  },
  "00913": {
	"card_name": "Attachment Cybern",
	"attribute": "light",
	"level": 3,
	"atk": 1600,
	"def": 800,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "79875526"
  },
  "00914": {
	"card_name": "Cyber Soldier of Darkworld",
	"attribute": "dark",
	"level": 4,
	"atk": 1400,
	"def": 1200,
	"type": "machine",
	"count_as": "warrior",
	"effect": [],
	"passcode": "75559356"
  },
  "00915": {
	"card_name": "Cyber Archfiend",
	"attribute": "dark",
	"level": 4,
	"atk": 1000,
	"def": 2000,
	"type": "fiend",
	"count_as": "machine",
	"effect": [],
	"passcode": "59907935"
  },
  "00916": {
	"card_name": "Cyber Esper",
	"attribute": "fire",
	"level": 4,
	"atk": 1200,
	"def": 1800,
	"type": "machine",
	"count_as": null,
	"effect": [],
	"passcode": "91663373"
  },
  "00917": {
	"card_name": "Mechanicalchaser",
	"attribute": "dark",
	"level": 4,
	"atk": 1850,
	"def": 800,
	"type": "machine",
	"count_as": null,
	"effect": [],
	"passcode": "07359741"
  },
  "00918": {
	"card_name": "Nanobreaker",
	"attribute": "earth",
	"level": 4,
	"atk": 1600,
	"def": 1800,
	"type": "machine",
	"count_as": "female",
	"effect": [],
	"passcode": "70948327"
  },
  "00919": {
	"card_name": "Infernal Incinerator",
	"attribute": "fire",
	"level": 6,
	"atk": 2800,
	"def": 1800,
	"type": "fiend",
	"count_as": "insect",
	"effect": [
	  "on_summon",
	  "monster_count_boost",
	  200
	],
	"passcode": "23309606"
  },
  "00920": {
	"card_name": "Despair from the Dark",
	"attribute": "dark",
	"level": 8,
	"atk": 2800,
	"def": 3000,
	"type": "zombie",
	"count_as": "fiend",
	"effect": [],
	"passcode": "71200730"
  },
  "00921": {
	"card_name": "Dark Armed Dragon",
	"attribute": "dark",
	"level": 7,
	"atk": 2800,
	"def": 1000,
	"type": "dragon",
	"count_as": "fiend",
	"effect": [],
	"passcode": "65192027"
  },
  "00922": {
	"card_name": "Light and Darkness Dragon",
	"attribute": "light",
	"level": 8,
	"atk": 2800,
	"def": 2400,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "anti_flip"
	],
	"passcode": "47297616"
  },
  "00923": {
	"card_name": "Ojama King",
	"attribute": "light",
	"level": 6,
	"atk": 0.00000002,
	"def": 3000,
	"type": "beast",
	"count_as": "ojama",
	"effect": [
	  "on_summon",
	  "count_as_power_up",
	  1000
	],
	"passcode": "90140980"
  },
  "00924": {
	"card_name": "Ojama Knight",
	"attribute": "light",
	"level": 5,
	"atk": 0.00000001,
	"def": 2500,
	"type": "beast",
	"count_as": "ojama",
	"effect": [
	  "on_summon",
	  "count_as_power_up",
	  500
	],
	"passcode": "40391316"
  },
  "00925": {
	"card_name": "Mecha Ojama King",
	"attribute": "light",
	"level": 6,
	"atk": 0.00000003,
	"def": 3000,
	"type": "machine",
	"count_as": "ojama",
	"effect": [
	  "on_summon",
	  "count_as_power_up",
	  1000
	],
	"passcode": "08904109"
  },
  "00926": {
	"card_name": "Dragonic Knight",
	"attribute": "fire",
	"level": 7,
	"atk": 2800,
	"def": 2300,
	"type": "dragon",
	"count_as": "warrior",
	"effect": [],
	"passcode": "38109772"
  },
  "00927": {
	"card_name": "Chthonian Emperor Dragon",
	"attribute": "fire",
	"level": 6,
	"atk": 2400,
	"def": 1500,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "multiple_attacker"
	],
	"passcode": "95888876"
  },
  "00928": {
	"card_name": "Ojama Yellow",
	"attribute": "light",
	"level": 2,
	"atk": 0,
	"def": 1000,
	"type": "beast",
	"count_as": "ojama",
	"effect": [],
	"passcode": "42941100"
  },
  "00929": {
	"card_name": "Ojama Black",
	"attribute": "light",
	"level": 2,
	"atk": 0,
	"def": 1000,
	"type": "beast",
	"count_as": "ojama",
	"effect": [],
	"passcode": "79335209"
  },
  "00930": {
	"card_name": "Ojama Green",
	"attribute": "light",
	"level": 2,
	"atk": 0,
	"def": 1000,
	"type": "beast",
	"count_as": "ojama",
	"effect": [],
	"passcode": "12482652"
  },
  "00931": {
	"card_name": "Ojama Blue",
	"attribute": "light",
	"level": 2,
	"atk": 0,
	"def": 1000,
	"type": "beast",
	"count_as": "ojama",
	"effect": [
	  "on_summon",
	  "count_as_power_up",
	  200
	],
	"passcode": "64627453"
  },
  "00932": {
	"card_name": "Ojama Red",
	"attribute": "light",
	"level": 2,
	"atk": 0,
	"def": 1000,
	"type": "beast",
	"count_as": "ojama",
	"effect": [
	  "on_summon",
	  "count_as_power_up",
	  400
	],
	"passcode": "37132349"
  },
  "00933": {
	"card_name": "Ojama Pink",
	"attribute": "light",
	"level": 2,
	"atk": 0,
	"def": 1000,
	"type": "beast",
	"count_as": "ojama",
	"effect": [
	  "on_summon",
	  "count_as_power_up",
	  100
	],
	"passcode": "42517468"
  },
  "00934": {
	"card_name": "Chaos Necromancer",
	"attribute": "dark",
	"level": 1,
	"atk": 0,
	"def": 0,
	"type": "fiend",
	"count_as": "spellcaster",
	"effect": [
	  "on_summon",
	  "graveyard_power_up",
	  300
	],
	"passcode": "01434352"
  },
  "00935": {
	"card_name": "Chthonian Soldier",
	"attribute": "dark",
	"level": 4,
	"atk": 1200,
	"def": 1400,
	"type": "warrior",
	"count_as": null,
	"effect": [
	  "on_defend",
	  "return_damage"
	],
	"passcode": "50916353"
  },
  "00936": {
	"card_name": "Mefist the Infernal General",
	"attribute": "dark",
	"level": 5,
	"atk": 1800,
	"def": 1700,
	"type": "fiend",
	"count_as": "warrior",
	"effect": [
	  "on_attack",
	  "piercing"
	],
	"passcode": "46820049"
  },
  "00937": {
	"card_name": "Helpoemer",
	"attribute": "dark",
	"level": 5,
	"atk": 2000,
	"def": 1400,
	"type": "fiend",
	"count_as": null,
	"effect": [],
	"passcode": "76052811"
  },
  "00938": {
	"card_name": "Reborn Zombie",
	"attribute": "dark",
	"level": 4,
	"atk": 1000,
	"def": 1600,
	"type": "zombie",
	"count_as": null,
	"effect": [
	  "on_defend",
	  "cant_die",
	  "light"
	],
	"passcode": "23421244"
  },
  "00939": {
	"card_name": "Knight of Armor Dragon",
	"attribute": "wind",
	"level": 4,
	"atk": 1900,
	"def": 1200,
	"type": "dragon",
	"count_as": "warrior",
	"effect": [],
	"passcode": "75901113"
  },
  "00940": {
	"card_name": "Golem Dragon",
	"attribute": "earth",
	"level": 4,
	"atk": 200,
	"def": 2000,
	"type": "dragon",
	"count_as": "rock",
	"effect": [],
	"passcode": "09666558"
  },
  "00941": {
	"card_name": "Lancer Lindwurm",
	"attribute": "wind",
	"level": 4,
	"atk": 1800,
	"def": 1200,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "piercing"
	],
	"passcode": "46272804"
  },
  "00942": {
	"card_name": "Genesis Dragon",
	"attribute": "light",
	"level": 6,
	"atk": 2200,
	"def": 1800,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "31038159"
  },
  "00943": {
	"card_name": "Gemini Imps",
	"attribute": "dark",
	"level": 4,
	"atk": 1000,
	"def": 1000,
	"type": "fiend",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "anti_flip"
	],
	"passcode": "67688478"
  },
  "00944": {
	"card_name": "Gyaku-Gire Panda",
	"attribute": "earth",
	"level": 3,
	"atk": 800,
	"def": 1600,
	"type": "beast",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "monster_count_boost",
	  500
	],
	"passcode": "09817927"
  },
  "00945": {
	"card_name": "KA-2 Des Scissors",
	"attribute": "dark",
	"level": 4,
	"atk": 1000,
	"def": 1000,
	"type": "machine",
	"count_as": "insect",
	"effect": [
	  "on_attack",
	  "burn",
	  500
	],
	"passcode": "52768103"
  },
  "00946": {
	"card_name": "Blood Sucker",
	"attribute": "dark",
	"level": 4,
	"atk": 1300,
	"def": 1500,
	"type": "zombie",
	"count_as": "vampire",
	"effect": [
	  "on_attack",
	  "mill",
	  1
	],
	"passcode": "97783659"
  },
  "00947": {
	"card_name": "Ultimate Baseball Kid",
	"attribute": "fire",
	"level": 3,
	"atk": 500,
	"def": 1000,
	"type": "warrior",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "self_power_up",
	  "same_attribute"
	],
	"passcode": "67934141"
  },
  "00948": {
	"card_name": "Fear from the Dark",
	"attribute": "dark",
	"level": 4,
	"atk": 1700,
	"def": 1500,
	"type": "zombie",
	"count_as": "fiend",
	"effect": [],
	"passcode": "34193084"
  },
  "00949": {
	"card_name": "Mystic Dragon",
	"attribute": "wind",
	"level": 8,
	"atk": 3600,
	"def": 1600,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "85110220"
  },
  "00950": {
	"card_name": "House Dragonmaid",
	"attribute": "light",
	"level": 9,
	"atk": 3000,
	"def": 2000,
	"type": "dragon",
	"count_as": "female",
	"effect": [],
	"passcode": "41232647"
  },
  "00951": {
	"card_name": "Dragonmaid Sheou",
	"attribute": "light",
	"level": 10,
	"atk": 3500,
	"def": 2000,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "24799107"
  },
  "00952": {
	"card_name": "Injection Fairy Lily",
	"attribute": "earth",
	"level": 3,
	"atk": 400,
	"def": 1500,
	"type": "spellcaster",
	"count_as": "female",
	"effect": [
	  "on_attack",
	  "injection_fairy"
	],
	"passcode": "79575620"
  },
  "00953": {
	"card_name": "Splendid Venus",
	"attribute": "light",
	"level": 8,
	"atk": 2800,
	"def": 2400,
	"type": "fairy",
	"count_as": "female",
	"effect": [
	  "on_summon",
	  "friends_power_up",
	  500
	],
	"passcode": "05645210"
  },
  "00954": {
	"card_name": "Dragonmaid Ernus",
	"attribute": "earth",
	"level": 7,
	"atk": 2600,
	"def": 1600,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "anti_flip"
	],
	"passcode": "76782778"
  },
  "00955": {
	"card_name": "Dragonmaid Tinkhec",
	"attribute": "fire",
	"level": 8,
	"atk": 2700,
	"def": 1700,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "42055234"
  },
  "00956": {
	"card_name": "Dragonmaid Nudyarl",
	"attribute": "water",
	"level": 7,
	"atk": 2600,
	"def": 1600,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "anti_flip"
	],
	"passcode": "49575521"
  },
  "00957": {
	"card_name": "Dragonmaid Lorpar",
	"attribute": "wind",
	"level": 8,
	"atk": 2700,
	"def": 1700,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "15848542"
  },
  "00958": {
	"card_name": "Outstanding Dog Marron",
	"attribute": "light",
	"level": 1,
	"atk": 100,
	"def": 100,
	"type": "beast",
	"count_as": null,
	"effect": [],
	"passcode": "11548522"
  },
  "00959": {
	"card_name": "Maiden in Love",
	"attribute": "light",
	"level": 2,
	"atk": 400,
	"def": 300,
	"type": "spellcaster",
	"count_as": "female",
	"effect": [
	  "on_defend",
	  "cant_die",
	  "dark"
	],
	"passcode": "20060914"
  },
  "00960": {
	"card_name": "Mad Dog of Darkness",
	"attribute": "dark",
	"level": 4,
	"atk": 1900,
	"def": 1400,
	"type": "beast",
	"count_as": "fiend",
	"effect": [],
	"passcode": "79182538"
  },
  "00961": {
	"card_name": "Mecha-Dog Marron",
	"attribute": "light",
	"level": 4,
	"atk": 1000,
	"def": 1000,
	"type": "machine",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "burn",
	  1000
	],
	"passcode": "94667532"
  },
  "00962": {
	"card_name": "Skull Dog Marron",
	"attribute": "earth",
	"level": 4,
	"atk": 1350,
	"def": 2000,
	"type": "beast",
	"count_as": "zombie",
	"effect": [],
	"passcode": "86652646"
  },
  "00963": {
	"card_name": "Mystic Baby Dragon",
	"attribute": "wind",
	"level": 4,
	"atk": 1200,
	"def": 1600,
	"type": "dragon",
	"count_as": "egg",
	"effect": [],
	"passcode": "85110219"
  },
  "00964": {
	"card_name": "Ebon Magician Curran",
	"attribute": "dark",
	"level": 2,
	"atk": 1200,
	"def": 0,
	"type": "spellcaster",
	"count_as": "female",
	"effect": [
	  "on_summon",
	  "damage_monster_count",
	  300
	],
	"passcode": "46128076"
  },
  "00965": {
	"card_name": "Princess Curran",
	"attribute": "dark",
	"level": 4,
	"atk": 2000,
	"def": 0,
	"type": "spellcaster",
	"count_as": "female",
	"effect": [
	  "on_summon",
	  "damage_monster_count",
	  600
	],
	"passcode": "02316186"
  },
  "00966": {
	"card_name": "White Magician Pikeru",
	"attribute": "light",
	"level": 2,
	"atk": 1200,
	"def": 0,
	"type": "spellcaster",
	"count_as": "female",
	"effect": [
	  "on_summon",
	  "lifeup_monster_count",
	  400
	],
	"passcode": "81383947"
  },
  "00967": {
	"card_name": "Princess Pikeru",
	"attribute": "light",
	"level": 4,
	"atk": 2000,
	"def": 0,
	"type": "spellcaster",
	"count_as": "female",
	"effect": [
	  "on_summon",
	  "lifeup_monster_count",
	  800
	],
	"passcode": "75917088"
  },
  "00968": {
	"card_name": "Fire Princess",
	"attribute": "fire",
	"level": 4,
	"atk": 1300,
	"def": 1500,
	"type": "pyro",
	"count_as": "female",
	"effect": [
	  "on_attack",
	  "burn",
	  500
	],
	"passcode": "64752646"
  },
  "00969": {
	"card_name": "Dancing Fairy",
	"attribute": "wind",
	"level": 4,
	"atk": 1700,
	"def": 1000,
	"type": "fairy",
	"count_as": "female",
	"effect": [
	  "on_summon",
	  "lifepoint_up",
	  1000
	],
	"passcode": "90925163"
  },
  "00970": {
	"card_name": "Darklord Nurse Reficule",
	"attribute": "dark",
	"level": 4,
	"atk": 1400,
	"def": 600,
	"type": "fairy",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "burn",
	  "enemy_atk"
	],
	"passcode": "67316075"
  },
  "00971": {
	"card_name": "Chamber Dragonmaid",
	"attribute": "dark",
	"level": 4,
	"atk": 500,
	"def": 1800,
	"type": "dragon",
	"count_as": "female",
	"effect": [],
	"passcode": "32600024"
  },
  "00972": {
	"card_name": "Nurse Dragonmaid",
	"attribute": "earth",
	"level": 2,
	"atk": 500,
	"def": 1600,
	"type": "dragon",
	"count_as": "female",
	"effect": [],
	"passcode": "40398073"
  },
  "00973": {
	"card_name": "Kitchen Dragonmaid",
	"attribute": "fire",
	"level": 3,
	"atk": 500,
	"def": 1700,
	"type": "dragon",
	"count_as": "female",
	"effect": [],
	"passcode": "16960120"
  },
  "00974": {
	"card_name": "Laundry Dragonmaid",
	"attribute": "water",
	"level": 2,
	"atk": 500,
	"def": 1600,
	"type": "dragon",
	"count_as": "female",
	"effect": [],
	"passcode": "13171876"
  },
  "00975": {
	"card_name": "Parlor Dragonmaid",
	"attribute": "wind",
	"level": 3,
	"atk": 500,
	"def": 1700,
	"type": "dragon",
	"count_as": "female",
	"effect": [],
	"passcode": "88453933"
  },
  "00976": {
	"card_name": "Cyber Angel Vrash",
	"attribute": "light",
	"level": 10,
	"atk": 3000,
	"def": 2000,
	"type": "fairy",
	"count_as": "female",
	"effect": [
	  "on_attack",
	  "multiple_attacker"
	],
	"passcode": "78316184"
  },
  "00977": {
	"card_name": "Cyber Angel Dakini",
	"attribute": "light",
	"level": 8,
	"atk": 2700,
	"def": 2400,
	"type": "fairy",
	"count_as": "female",
	"effect": [],
	"passcode": "39618799"
  },
  "00978": {
	"card_name": "White Night Dragon",
	"attribute": "water",
	"level": 8,
	"atk": 3000,
	"def": 2500,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "79473793"
  },
  "00979": {
	"card_name": "Ice Queen",
	"attribute": "water",
	"level": 8,
	"atk": 2900,
	"def": 2100,
	"type": "spellcaster",
	"count_as": "female",
	"effect": [],
	"passcode": "14462257"
  },
  "00980": {
	"card_name": "Blizzard Princess",
	"attribute": "water",
	"level": 8,
	"atk": 2800,
	"def": 2100,
	"type": "spellcaster",
	"count_as": "female",
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "28348537"
  },
  "00981": {
	"card_name": "Snowdust Dragon",
	"attribute": "water",
	"level": 8,
	"atk": 2800,
	"def": 1800,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "67675300"
  },
  "00982": {
	"card_name": "Cosmo Queen",
	"attribute": "dark",
	"level": 8,
	"atk": 2900,
	"def": 2450,
	"type": "spellcaster",
	"count_as": "female",
	"effect": [],
	"passcode": "38999506"
  },
  "00983": {
	"card_name": "Cyber Prima",
	"attribute": "light",
	"level": 6,
	"atk": 2300,
	"def": 1600,
	"type": "warrior",
	"count_as": "female",
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "all_enemy_spelltraps"
	],
	"passcode": "02158562"
  },
  "00984": {
	"card_name": "Cyber Angel Izana",
	"attribute": "light",
	"level": 8,
	"atk": 2500,
	"def": 2600,
	"type": "fairy",
	"count_as": "female",
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "91668401"
  },
  "00985": {
	"card_name": "Cyber Blader",
	"attribute": "earth",
	"level": 7,
	"atk": 2100,
	"def": 800,
	"type": "warrior",
	"count_as": "female",
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "10248389"
  },
  "00986": {
	"card_name": "Inferno Hammer",
	"attribute": "dark",
	"level": 6,
	"atk": 2400,
	"def": 0,
	"type": "fiend",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "flip_enemy_down"
	],
	"passcode": "17185260"
  },
  "00987": {
	"card_name": "Cyber Angel Idaten",
	"attribute": "light",
	"level": 6,
	"atk": 1600,
	"def": 2000,
	"type": "fairy",
	"count_as": "female",
	"effect": [
	  "on_summon",
	  "friends_power_up",
	  1000
	],
	"passcode": "03629090"
  },
  "00988": {
	"card_name": "Ice Master",
	"attribute": "water",
	"level": 8,
	"atk": 2500,
	"def": 2000,
	"type": "spellcaster",
	"count_as": "female",
	"effect": [],
	"passcode": "32750510"
  },
  "00989": {
	"card_name": "The Suppression Pluto",
	"attribute": "dark",
	"level": 8,
	"atk": 2600,
	"def": 2000,
	"type": "fiend",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "24413299"
  },
  "00990": {
	"card_name": "Machine Angel Ritual",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "ritual",
	"count_as": null,
	"effect": [
	  "ritual",
	  998
	],
	"passcode": "39996157"
  },
  "00991": {
	"card_name": "Ritual Weapon",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "equip",
	"count_as": null,
	"effect": [
	  "atk_up",
	  1500,
	  "ritual"
	],
	"passcode": "54351224"
  },
  "00992": {
	"card_name": "Blade Skater",
	"attribute": "earth",
	"level": 4,
	"atk": 1400,
	"def": 1500,
	"type": "warrior",
	"count_as": "female",
	"effect": [],
	"passcode": "97023549"
  },
  "00993": {
	"card_name": "Cyber Gymnast",
	"attribute": "earth",
	"level": 4,
	"atk": 800,
	"def": 1800,
	"type": "warrior",
	"count_as": "female",
	"effect": [],
	"passcode": "76763417"
  },
  "00994": {
	"card_name": "Cyber Tutu",
	"attribute": "earth",
	"level": 3,
	"atk": 1000,
	"def": 800,
	"type": "warrior",
	"count_as": "female",
	"effect": [
	  "on_attack",
	  "can_direct"
	],
	"passcode": "49375719"
  },
  "00995": {
	"card_name": "Etoile Cyber",
	"attribute": "earth",
	"level": 4,
	"atk": 1200,
	"def": 1600,
	"type": "warrior",
	"count_as": "female",
	"effect": [
	  "on_attack",
	  "can_direct"
	],
	"passcode": "11460577"
  },
  "00996": {
	"card_name": "Cyber Tutubon",
	"attribute": "earth",
	"level": 5,
	"atk": 1800,
	"def": 1600,
	"type": "warrior",
	"count_as": "female",
	"effect": [],
	"passcode": "42600274"
  },
  "00997": {
	"card_name": "Cyber Angel Benten",
	"attribute": "light",
	"level": 6,
	"atk": 1800,
	"def": 1500,
	"type": "fairy",
	"count_as": "female",
	"effect": [
	  "on_attack",
	  "burn",
	  "enemy_atk"
	],
	"passcode": "77235086"
  },
  "00998": {
	"card_name": "Cyber Angel Natasha",
	"attribute": "light",
	"level": 5,
	"atk": 1000,
	"def": 1000,
	"type": "fairy",
	"count_as": "female",
	"effect": [
	  "on_attack",
	  "lifepoint_up",
	  1000
	],
	"passcode": "99427357"
  },
  "00999": {
	"card_name": "White Night Queen",
	"attribute": "light",
	"level": 7,
	"atk": 2100,
	"def": 800,
	"type": "fairy",
	"count_as": "female",
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "20193924"
  },
  "01000": {
	"card_name": "Cold Enchanter",
	"attribute": "water",
	"level": 4,
	"atk": 1600,
	"def": 1200,
	"type": "aqua",
	"count_as": "female",
	"effect": [
	  "on_summon",
	  "self_power_up",
	  200
	],
	"passcode": "24661486"
  },
  "01001": {
	"card_name": "Aquarian Alessa",
	"attribute": "water",
	"level": 4,
	"atk": 1500,
	"def": 500,
	"type": "aqua",
	"count_as": "female",
	"effect": [],
	"passcode": "22377815"
  },
  "01002": {
	"card_name": "Crystal Girl",
	"attribute": "water",
	"level": 1,
	"atk": 200,
	"def": 100,
	"type": "spellcaster",
	"count_as": "female",
	"effect": [],
	"passcode": "93169863"
  },
  "01003": {
	"card_name": "Snow Dragon",
	"attribute": "water",
	"level": 4,
	"atk": 1400,
	"def": 900,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "03070049"
  },
  "01004": {
	"card_name": "Snowman Eater",
	"attribute": "water",
	"level": 3,
	"atk": 0,
	"def": 1900,
	"type": "aqua",
	"count_as": "fiend",
	"effect": [],
	"passcode": "91133740"
  },
  "01005": {
	"card_name": "Freya, Spirit of Victory",
	"attribute": "light",
	"level": 1,
	"atk": 100,
	"def": 100,
	"type": "fairy",
	"count_as": "female",
	"effect": [
	  "on_summon",
	  "friends_power_up",
	  400
	],
	"passcode": "12398280"
  },
  "01006": {
	"card_name": "Cyber Petit Angel",
	"attribute": "light",
	"level": 2,
	"atk": 300,
	"def": 200,
	"type": "fairy",
	"count_as": "machine",
	"effect": [],
	"passcode": "76103404"
  },
  "01007": {
	"card_name": "Mind on Air",
	"attribute": "dark",
	"level": 6,
	"atk": 1000,
	"def": 1600,
	"type": "spellcaster",
	"count_as": "psychic",
	"effect": [
	  "on_attack",
	  "anti_flip"
	],
	"passcode": "66690411"
  },
  "01008": {
	"card_name": "Warrior Lady of the Wasteland",
	"attribute": "earth",
	"level": 4,
	"atk": 1100,
	"def": 1200,
	"type": "warrior",
	"count_as": "female",
	"effect": [],
	"passcode": "05438492"
  },
  "01009": {
	"card_name": "Beautiful Headhuntress",
	"attribute": "earth",
	"level": 4,
	"atk": 1600,
	"def": 800,
	"type": "warrior",
	"count_as": "female",
	"effect": [],
	"passcode": "16899564"
  },
  "01010": {
	"card_name": "Chaos Ancient Gear Giant",
	"attribute": "dark",
	"level": 10,
	"atk": 4500,
	"def": 3000,
	"type": "machine",
	"count_as": "gear",
	"effect": [
	  "on_attack",
	  "anti_flip"
	],
	"passcode": "51788412"
  },
  "01011": {
	"card_name": "Ultimate Ancient Gear Golem",
	"attribute": "earth",
	"level": 10,
	"atk": 4400,
	"def": 3400,
	"type": "machine",
	"count_as": "gear",
	"effect": [
	  "on_attack",
	  "piercing"
	],
	"passcode": "12652643"
  },
  "01012": {
	"card_name": "Ancient Gear Megaton Golem",
	"attribute": "earth",
	"level": 9,
	"atk": 3300,
	"def": 3300,
	"type": "machine",
	"count_as": "gear",
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "37663536"
  },
  "01013": {
	"card_name": "Ancient Gear Golem",
	"attribute": "earth",
	"level": 8,
	"atk": 3000,
	"def": 3000,
	"type": "machine",
	"count_as": "gear",
	"effect": [
	  "on_attack",
	  "piercing"
	],
	"passcode": "83104731"
  },
  "01014": {
	"card_name": "Ancient Gear Reactor Dragon",
	"attribute": "earth",
	"level": 9,
	"atk": 3000,
	"def": 3000,
	"type": "machine",
	"count_as": "gear",
	"effect": [
	  "on_attack",
	  "piercing"
	],
	"passcode": "44874522"
  },
  "01015": {
	"card_name": "Ancient Gear Gadjiltron Dragon",
	"attribute": "earth",
	"level": 8,
	"atk": 3000,
	"def": 2000,
	"type": "machine",
	"count_as": "gear",
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "50933533"
  },
  "01016": {
	"card_name": "Emes the Infinity",
	"attribute": "light",
	"level": 7,
	"atk": 2500,
	"def": 2000,
	"type": "machine",
	"count_as": "warrior",
	"effect": [
	  "on_summon",
	  "self_power_up",
	  300
	],
	"passcode": "43580269"
  },
  "01017": {
	"card_name": "Ancient Gear Gadjiltron Chimera",
	"attribute": "earth",
	"level": 6,
	"atk": 2300,
	"def": 1300,
	"type": "machine",
	"count_as": "gear",
	"effect": [
	  "on_attack",
	  "burn",
	  700
	],
	"passcode": "86321248"
  },
  "01018": {
	"card_name": "Ancient Gear Hydra",
	"attribute": "earth",
	"level": 7,
	"atk": 2700,
	"def": 1700,
	"type": "machine",
	"count_as": "gear",
	"effect": [],
	"passcode": "81269231"
  },
  "01019": {
	"card_name": "The Big Saturn",
	"attribute": "dark",
	"level": 8,
	"atk": 2800,
	"def": 2200,
	"type": "machine",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "burn",
	  "enemy_atk"
	],
	"passcode": "34004470"
  },
  "01020": {
	"card_name": "Ancient Gear Beast",
	"attribute": "earth",
	"level": 6,
	"atk": 2000,
	"def": 2000,
	"type": "machine",
	"count_as": "gear",
	"effect": [
	  "on_attack",
	  "anti_flip"
	],
	"passcode": "10509340"
  },
  "01021": {
	"card_name": "Ancient Gear Engineer",
	"attribute": "earth",
	"level": 5,
	"atk": 1500,
	"def": 1500,
	"type": "machine",
	"count_as": "gear",
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "01953925"
  },
  "01022": {
	"card_name": "Ancient Gear Soldier",
	"attribute": "earth",
	"level": 4,
	"atk": 1300,
	"def": 1300,
	"type": "machine",
	"count_as": "gear",
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "56094445"
  },
  "01023": {
	"card_name": "Ancient Gear Knight",
	"attribute": "earth",
	"level": 4,
	"atk": 1800,
	"def": 500,
	"type": "machine",
	"count_as": "gear",
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "39303359"
  },
  "01024": {
	"card_name": "Ancient Gear Frame",
	"attribute": "earth",
	"level": 4,
	"atk": 1600,
	"def": 500,
	"type": "machine",
	"count_as": "gear",
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "01278431"
  },
  "01025": {
	"card_name": "Ancient Gear Wyvern",
	"attribute": "earth",
	"level": 4,
	"atk": 1700,
	"def": 1200,
	"type": "machine",
	"count_as": "gear",
	"effect": [
	  "on_attack",
	  "anti_flip"
	],
	"passcode": "17663375"
  },
  "01026": {
	"card_name": "Ancient Gear Gadget",
	"attribute": "earth",
	"level": 4,
	"atk": 500,
	"def": 2000,
	"type": "machine",
	"count_as": "gear",
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "18486927"
  },
  "01027": {
	"card_name": "Ancient Gear Howitzer",
	"attribute": "earth",
	"level": 8,
	"atk": 1000,
	"def": 1800,
	"type": "machine",
	"count_as": "gear",
	"effect": [
	  "on_attack",
	  "burn",
	  1000
	],
	"passcode": "87182127"
  },
  "01028": {
	"card_name": "Ancient Gear Hunting Hound",
	"attribute": "earth",
	"level": 3,
	"atk": 1000,
	"def": 1000,
	"type": "machine",
	"count_as": "gear",
	"effect": [
	  "on_attack",
	  "burn",
	  600
	],
	"passcode": "42878636"
  },
  "01029": {
	"card_name": "Ancient Gear",
	"attribute": "earth",
	"level": 2,
	"atk": 100,
	"def": 800,
	"type": "machine",
	"count_as": "gear",
	"effect": [
	  "on_summon",
	  "summon_friend",
	  01013
	],
	"passcode": "31557782"
  },
  "01030": {
	"card_name": "Robotic Knight",
	"attribute": "fire",
	"level": 4,
	"atk": 1600,
	"def": 1800,
	"type": "machine",
	"count_as": null,
	"effect": [],
	"passcode": "44203504"
  },
  "01031": {
	"card_name": "Gear Golem the Moving Fortress",
	"attribute": "earth",
	"level": 4,
	"atk": 800,
	"def": 2200,
	"type": "machine",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "change_position"
	],
	"passcode": "30190809"
  },
  "01032": {
	"card_name": "Boot-Up Soldier - Dread Dynamo",
	"attribute": "earth",
	"level": 4,
	"atk": 0,
	"def": 2000,
	"type": "machine",
	"count_as": "gadget",
	"effect": [
	  "on_summon",
	  "count_as_power_up",
	  1000
	],
	"passcode": "13316346"
  },
  "01033": {
	"card_name": "Jumbo Drill",
	"attribute": "earth",
	"level": 4,
	"atk": 1800,
	"def": 100,
	"type": "machine",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "change_position"
	],
	"passcode": "42851643"
  },
  "01034": {
	"card_name": "Ancient Gear Box",
	"attribute": "earth",
	"level": 4,
	"atk": 500,
	"def": 2000,
	"type": "machine",
	"count_as": "gear",
	"effect": [],
	"passcode": "60953949"
  },
  "01035": {
	"card_name": "Ancient Gear Cannon",
	"attribute": "earth",
	"level": 2,
	"atk": 500,
	"def": 500,
	"type": "machine",
	"count_as": "gear",
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "80045583"
  },
  "01036": {
	"card_name": "Geargiauger",
	"attribute": "earth",
	"level": 4,
	"atk": 500,
	"def": 500,
	"type": "machine",
	"count_as": null,
	"effect": [],
	"passcode": "47687766"
  },
  "01037": {
	"card_name": "Minefieldriller",
	"attribute": "earth",
	"level": 4,
	"atk": 1500,
	"def": 1500,
	"type": "machine",
	"count_as": null,
	"effect": [],
	"passcode": "24419823"
  },
  "01038": {
	"card_name": "Mecha Bunny",
	"attribute": "earth",
	"level": 2,
	"atk": 800,
	"def": 100,
	"type": "machine",
	"count_as": null,
	"effect": [],
	"passcode": "10110717"
  },
  "01039": {
	"card_name": "Mighty Guard",
	"attribute": "earth",
	"level": 4,
	"atk": 500,
	"def": 1200,
	"type": "machine",
	"count_as": "warrior",
	"effect": [],
	"passcode": "62327910"
  },
  "01040": {
	"card_name": "Five-Headed Dragon",
	"attribute": "dark",
	"level": 12,
	"atk": 5000,
	"def": 5000,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_defend",
	  "cant_die",
	  "light"
	],
	"passcode": "99267150"
  },
  "01041": {
	"card_name": "Darkness Neosphere",
	"attribute": "dark",
	"level": 10,
	"atk": 4000,
	"def": 4000,
	"type": "fiend",
	"count_as": null,
	"effect": [
	  "on_defend",
	  "cant_die",
	  "light"
	],
	"passcode": "60417395"
  },
  "01042": {
	"card_name": "Gate Guardian",
	"attribute": "dark",
	"level": 11,
	"atk": 3750,
	"def": 3400,
	"type": "warrior",
	"count_as": null,
	"effect": [],
	"passcode": "25833572"
  },
  "01043": {
	"card_name": "Zera the Mant",
	"attribute": "dark",
	"level": 8,
	"atk": 2800,
	"def": 2300,
	"type": "fiend",
	"count_as": null,
	"effect": [],
	"passcode": "69123138"
  },
  "01044": {
	"card_name": "Zera Ritual",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "ritual",
	"count_as": null,
	"effect": [
	  "ritual",
	  1043
	],
	"passcode": "81756897"
  },
  "01045": {
	"card_name": "Sanga of the Thunder",
	"attribute": "light",
	"level": 7,
	"atk": 2600,
	"def": 2200,
	"type": "thunder",
	"count_as": "spellcaster",
	"effect": [
	  "on_defend",
	  "debuff",
	  500
	],
	"passcode": "25955164"
  },
  "01046": {
	"card_name": "Suijin",
	"attribute": "water",
	"level": 7,
	"atk": 2500,
	"def": 2400,
	"type": "aqua",
	"count_as": "spellcaster",
	"effect": [
	  "on_defend",
	  "debuff",
	  500
	],
	"passcode": "98434877"
  },
  "01047": {
	"card_name": "Kazejin",
	"attribute": "wind",
	"level": 7,
	"atk": 2400,
	"def": 2200,
	"type": "spellcaster",
	"count_as": "winged beast",
	"effect": [
	  "on_defend",
	  "debuff",
	  500
	],
	"passcode": "62340868"
  },
  "01048": {
	"card_name": "Tri-Horned Dragon",
	"attribute": "dark",
	"level": 8,
	"atk": 2850,
	"def": 2350,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "39111158"
  },
  "01049": {
	"card_name": "Skull Knight",
	"attribute": "dark",
	"level": 7,
	"atk": 2650,
	"def": 2250,
	"type": "spellcaster",
	"count_as": "warrior",
	"effect": [],
	"passcode": "02504891"
  },
  "01050": {
	"card_name": "Darkness Destroyer",
	"attribute": "dark",
	"level": 7,
	"atk": 2300,
	"def": 1800,
	"type": "fiend",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "piercing"
	],
	"passcode": "93709215"
  },
  "01051": {
	"card_name": "Dragon Master Knight",
	"attribute": "light",
	"level": 12,
	"atk": 5000,
	"def": 5000,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "self_power_up",
	  500
	],
	"passcode": "62873545"
  },
  "01052": {
	"card_name": "Gren Maju Da Eiza",
	"attribute": "fire",
	"level": 3,
	"atk": 0,
	"def": 0,
	"type": "fiend",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "graveyard_power_up",
	  400
	],
	"passcode": "36584821"
  },
  "01053": {
	"card_name": "Buster Blader, the Dragon Destroyer Swordsman",
	"attribute": "light",
	"level": 8,
	"atk": 2800,
	"def": 2500,
	"type": "warrior",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "self_power_up",
	  "buster_blader"
	],
	"passcode": "86240887"
  },
  "01054": {
	"card_name": "Elemental HERO Shining Neos Wingman",
	"attribute": "light",
	"level": 8,
	"atk": 3100,
	"def": 2500,
	"type": "warrior",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "graveyard_power_up",
	  300
	],
	"passcode": "56733747"
  },
  "01055": {
	"card_name": "Vampire Baby",
	"attribute": "dark",
	"level": 3,
	"atk": 700,
	"def": 1000,
	"type": "zombie",
	"count_as": "vampire",
	"effect": [],
	"passcode": "56387350"
  },
  "01056": {
	"card_name": "Vampire Retainer",
	"attribute": "dark",
	"level": 2,
	"atk": 1200,
	"def": 0,
	"type": "zombie",
	"count_as": "vampire",
	"effect": [],
	"passcode": "70645913"
  },
  "01057": {
	"card_name": "Vampire Dragon",
	"attribute": "dark",
	"level": 5,
	"atk": 2400,
	"def": 0,
	"type": "zombie",
	"count_as": "vampire",
	"effect": [],
	"passcode": "36352429"
  },
  "01058": {
	"card_name": "Vampire Lady",
	"attribute": "dark",
	"level": 4,
	"atk": 1550,
	"def": 1550,
	"type": "zombie",
	"count_as": "vampire",
	"effect": [
	  "on_attack",
	  "mill",
	  1
	],
	"passcode": "26495087"
  },
  "01059": {
	"card_name": "Vampire Genesis",
	"attribute": "dark",
	"level": 8,
	"atk": 3000,
	"def": 2100,
	"type": "zombie",
	"count_as": "vampire",
	"effect": [
	  "on_summon",
	  "count_as_power_up",
	  300
	],
	"passcode": "22056710"
  },
  "01060": {
	"card_name": "Vampire Sorcerer",
	"attribute": "dark",
	"level": 4,
	"atk": 1500,
	"def": 1500,
	"type": "zombie",
	"count_as": "vampire",
	"effect": [],
	"passcode": "88728507"
  },
  "01061": {
	"card_name": "Vampire Vamp",
	"attribute": "dark",
	"level": 7,
	"atk": 2000,
	"def": 2000,
	"type": "zombie",
	"count_as": "vampire",
	"effect": [
	  "on_summon",
	  "copy_atk"
	],
	"passcode": "82962242"
  },
  "01062": {
	"card_name": "Lady Ninja Yae",
	"attribute": "wind",
	"level": 3,
	"atk": 1100,
	"def": 200,
	"type": "warrior",
	"count_as": "ninja",
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "82005435"
  },
  "01063": {
	"card_name": "Masked Ninja Ebisu",
	"attribute": "wind",
	"level": 4,
	"atk": 1200,
	"def": 1800,
	"type": "warrior",
	"count_as": "ninja",
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "22512406"
  },
  "01064": {
	"card_name": "Kunoichi",
	"attribute": "wind",
	"level": 4,
	"atk": 1800,
	"def": 1000,
	"type": "warrior",
	"count_as": "ninja",
	"effect": [
	  "on_attack",
	  "mill",
	  1
	],
	"passcode": "56514812"
  },
  "01065": {
	"card_name": "Nin-Ken Dog",
	"attribute": "wind",
	"level": 4,
	"atk": 1800,
	"def": 1000,
	"type": "beast-warrior",
	"count_as": "ninja",
	"effect": [],
	"passcode": "11987744"
  },
  "01066": {
	"card_name": "Crimson Ninja",
	"attribute": "earth",
	"level": 1,
	"atk": 300,
	"def": 300,
	"type": "warrior",
	"count_as": "ninja",
	"effect": [
	  "on_flip",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "14618326"
  },
  "01067": {
	"card_name": "Red Dragon Ninja",
	"attribute": "fire",
	"level": 6,
	"atk": 2400,
	"def": 1200,
	"type": "winged beast",
	"count_as": "ninja",
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "58165765"
  },
  "01068": {
	"card_name": "White Ninja",
	"attribute": "light",
	"level": 4,
	"atk": 1500,
	"def": 800,
	"type": "warrior",
	"count_as": "ninja",
	"effect": [],
	"passcode": "01571945"
  },
  "01069": {
	"card_name": "White Dragon Ninja",
	"attribute": "light",
	"level": 7,
	"atk": 2700,
	"def": 1200,
	"type": "dragon",
	"count_as": "ninja",
	"effect": [
	  "on_attack",
	  "anti_flip"
	],
	"passcode": "99212922"
  },
  "01070": {
	"card_name": "Yellow Ninja",
	"attribute": "wind",
	"level": 4,
	"atk": 1900,
	"def": 1800,
	"type": "warrior",
	"count_as": "ninja",
	"effect": [
	  "on_flip",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "64749612"
  },
  "01071": {
	"card_name": "Yellow Dragon Ninja",
	"attribute": "wind",
	"level": 8,
	"atk": 3000,
	"def": 1500,
	"type": "dinosaur",
	"count_as": "ninja",
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "90247311"
  },
  "01072": {
	"card_name": "Senior Silver Ninja",
	"attribute": "earth",
	"level": 6,
	"atk": 2300,
	"def": 2200,
	"type": "warrior",
	"count_as": "ninja",
	"effect": [],
	"passcode": "87483942"
  },
  "01073": {
	"card_name": "War Ninja Meisen",
	"attribute": "dark",
	"level": 6,
	"atk": 2500,
	"def": 1500,
	"type": "warrior",
	"count_as": "ninja",
	"effect": [
	  "on_attack",
	  "can_direct"
	],
	"passcode": "11825276"
  },
  "01074": {
	"card_name": "Cyber Harpie Lady",
	"attribute": "wind",
	"level": 4,
	"atk": 1800,
	"def": 1300,
	"type": "winged beast",
	"count_as": "harpie",
	"effect": [],
	"passcode": "80316585"
  },
  "01075": {
	"card_name": "Athena",
	"attribute": "light",
	"level": 7,
	"atk": 2600,
	"def": 800,
	"type": "fairy",
	"count_as": "female",
	"effect": [
	  "on_attack",
	  "burn",
	  600
	],
	"passcode": "48964966"
  },
  "01076": {
	"card_name": "Harpie Lady 1",
	"attribute": "wind",
	"level": 4,
	"atk": 1300,
	"def": 1400,
	"type": "winged beast",
	"count_as": "harpie",
	"effect": [
	  "on_summon",
	  "attribute_booster"
	],
	"passcode": "91932350"
  },
  "01077": {
	"card_name": "Harpie Lady 2",
	"attribute": "wind",
	"level": 4,
	"atk": 1300,
	"def": 1400,
	"type": "winged beast",
	"count_as": "harpie",
	"effect": [
	  "on_attack",
	  "anti_flip"
	],
	"passcode": "27927359"
  },
  "01078": {
	"card_name": "Harpie Lady 3",
	"attribute": "wind",
	"level": 4,
	"atk": 1300,
	"def": 1400,
	"type": "winged beast",
	"count_as": "harpie",
	"effect": [
	  "on_defend",
	  "no_damage"
	],
	"passcode": "54415063"
  },
  "01079": {
	"card_name": "Harpie Lady Sisters",
	"attribute": "wind",
	"level": 6,
	"atk": 1950,
	"def": 2100,
	"type": "winged beast",
	"count_as": "harpie",
	"effect": [],
	"passcode": "12206212"
  },
  "01080": {
	"card_name": "Harpie's Pet Baby Dragon",
	"attribute": "wind",
	"level": 4,
	"atk": 1200,
	"def": 600,
	"type": "dragon",
	"count_as": "harpie",
	"effect": [
	  "on_summon",
	  "count_as_power_up",
	  200
	],
	"passcode": "06924874"
  },
  "01081": {
	"card_name": "Harpie's Pet Dragon",
	"attribute": "wind",
	"level": 7,
	"atk": 2000,
	"def": 2500,
	"type": "dragon",
	"count_as": "harpie",
	"effect": [
	  "on_summon",
	  "count_as_power_up",
	  300
	],
	"passcode": "52040216"
  },
  "01082": {
	"card_name": "Swift Birdman Joe",
	"attribute": "wind",
	"level": 6,
	"atk": 2300,
	"def": 1400,
	"type": "winged beast",
	"count_as": "harpie",
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "81896370"
  },
  "01083": {
	"card_name": "Stray Lambs",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "spell",
	"count_as": null,
	"effect": [
	  "tokens",
	  2
	],
	"passcode": "60764581"
  },
  "01084": {
	"card_name": "Token",
	"attribute": "earth",
	"level": 1,
	"atk": 0,
	"def": 0,
	"type": "beast",
	"count_as": null,
	"effect": [
	  "token_monster"
	],
	"passcode": "45681076"
  },
  "01085": {
	"card_name": "Fires of Doomsday",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "spell",
	"count_as": null,
	"effect": [
	  "tokens",
	  2
	],
	"passcode": "46173679"
  },
  "01086": {
	"card_name": "Token",
	"attribute": "dark",
	"level": 1,
	"atk": 0,
	"def": 0,
	"type": "fiend",
	"count_as": null,
	"effect": [
	  "token_monster"
	],
	"passcode": "63467917"
  },
  "01087": {
	"card_name": "Haunted Zombies",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "spell",
	"count_as": null,
	"effect": [
	  "tokens",
	  2
	],
	"passcode": "32335697"
  },
  "01088": {
	"card_name": "Token",
	"attribute": "dark",
	"level": 2,
	"atk": 0,
	"def": 0,
	"type": "zombie",
	"count_as": null,
	"effect": [
	  "token_monster"
	],
	"passcode": "73256933"
  },
  "01089": {
	"card_name": "Jam Breeding Machine",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "spell",
	"count_as": null,
	"effect": [
	  "tokens",
	  2
	],
	"passcode": "21770260"
  },
  "01090": {
	"card_name": "Token",
	"attribute": "water",
	"level": 1,
	"atk": 500,
	"def": 500,
	"type": "aqua",
	"count_as": null,
	"effect": [
	  "token_monster"
	],
	"passcode": "76210702"
  },
  "01091": {
	"card_name": "Multiplication of Ants",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "spell",
	"count_as": null,
	"effect": [
	  "tokens",
	  2
	],
	"passcode": "22493811"
  },
  "01092": {
	"card_name": "Token",
	"attribute": "earth",
	"level": 4,
	"atk": 500,
	"def": 1200,
	"type": "insect",
	"count_as": null,
	"effect": [
	  "token_monster"
	],
	"passcode": "81293124"
  },
  "01093": {
	"card_name": "Wild Fire",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "spell",
	"count_as": null,
	"effect": [
	  "tokens",
	  2
	],
	"passcode": "68815401"
  },
  "01094": {
	"card_name": "Token",
	"attribute": "fire",
	"level": 3,
	"atk": 1000,
	"def": 1000,
	"type": "pyro",
	"count_as": null,
	"effect": [
	  "token_monster"
	],
	"passcode": "15481068"
  },
  "01095": {
	"card_name": "Gadget Box",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "spell",
	"count_as": null,
	"effect": [
	  "tokens",
	  3
	],
	"passcode": "08025950"
  },
  "01096": {
	"card_name": "Token",
	"attribute": "earth",
	"level": 1,
	"atk": 0,
	"def": 0,
	"type": "machine",
	"count_as": null,
	"effect": [
	  "token_monster"
	],
	"passcode": "75805090"
  },
  "01097": {
	"card_name": "Spider Egg",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "spell",
	"count_as": null,
	"effect": [
	  "tokens",
	  3
	],
	"passcode": "56051648"
  },
  "01098": {
	"card_name": "Token",
	"attribute": "earth",
	"level": 1,
	"atk": 100,
	"def": 100,
	"type": "insect",
	"count_as": null,
	"effect": [
	  "token_monster"
	],
	"passcode": "16456058"
  },
  "01099": {
	"card_name": "Scapegoat",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "spell",
	"count_as": null,
	"effect": [
	  "tokens",
	  4
	],
	"passcode": "73915051"
  },
  "01100": {
	"card_name": "Token",
	"attribute": "earth",
	"level": 1,
	"atk": 0,
	"def": 0,
	"type": "beast",
	"count_as": null,
	"effect": [
	  "token_monster"
	],
	"passcode": "15073951"
  },
  "01101": {
	"card_name": "Shield Wall",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "spell",
	"count_as": null,
	"effect": [
	  "tokens",
	  4
	],
	"passcode": "01146550"
  },
  "01102": {
	"card_name": "Token",
	"attribute": "earth",
	"level": 1,
	"atk": 0,
	"def": 1000,
	"type": "rock",
	"count_as": null,
	"effect": [
	  "token_monster"
	],
	"passcode": "65145010"
  },
  "01103": {
	"card_name": "Lair of Darkness",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "spell",
	"count_as": null,
	"effect": [
	  "tokens",
	  4
	],
	"passcode": "59160188"
  },
  "01104": {
	"card_name": "Token",
	"attribute": "dark",
	"level": 3,
	"atk": 1000,
	"def": 1000,
	"type": "fiend",
	"count_as": null,
	"effect": [
	  "token_monster"
	],
	"passcode": "89518160"
  },
  "01105": {
	"card_name": "Cloning",
	"attribute": "trap",
	"level": null,
	"atk": null,
	"def": null,
	"type": "trap",
	"count_as": null,
	"effect": [
	  "copy_as_token"
	],
	"passcode": "86871614"
  },
  "01106": {
	"card_name": "Sealing Ceremony of Mokuton",
	"attribute": "trap",
	"level": null,
	"atk": null,
	"def": null,
	"type": "trap",
	"count_as": null,
	"effect": [
	  "transform_in_token"
	],
	"passcode": "01802450"
  },
  "01107": {
	"card_name": "Token Stampede",
	"attribute": "trap",
	"level": null,
	"atk": null,
	"def": null,
	"type": "trap",
	"count_as": null,
	"effect": [
	  "fortify_tokens",
	  "non_interrupt_battle"
	],
	"passcode": "14342283"
  },
  "01108": {
	"card_name": "Token Thanksgiving",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "spell",
	"count_as": null,
	"effect": [
	  "tokens_for_life"
	],
	"passcode": "57182235"
  },
  "01109": {
	"card_name": "Token Feastevil",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "spell",
	"count_as": null,
	"effect": [
	  "tokens_for_damage"
	],
	"passcode": "83675475"
  },
  "01110": {
	"card_name": "Royal Straight Slasher",
	"attribute": "light",
	"level": 6,
	"atk": 2400,
	"def": 1350,
	"type": "warrior",
	"count_as": null,
	"effect": [],
	"passcode": "11020863"
  },
  "01111": {
	"card_name": "Potato & Chips",
	"attribute": "earth",
	"level": 2,
	"atk": 200,
	"def": 200,
	"type": "plant",
	"count_as": null,
	"effect": [],
	"passcode": "54112932"
  },
  "01112": {
	"card_name": "Warrior of Zera",
	"attribute": "earth",
	"level": 4,
	"atk": 1600,
	"def": 1600,
	"type": "warrior",
	"count_as": null,
	"effect": [],
	"passcode": "66073051"
  },
  "01113": {
	"card_name": "Zeradias, Herald of Heaven",
	"attribute": "light",
	"level": 4,
	"atk": 2100,
	"def": 800,
	"type": "fairy",
	"count_as": null,
	"effect": [],
	"passcode": "12171659"
  },
  "01114": {
	"card_name": "Archlord Zerato",
	"attribute": "light",
	"level": 8,
	"atk": 2800,
	"def": 2300,
	"type": "fairy",
	"count_as": null,
	"effect": [],
	"passcode": "18378582"
  },
  "01115": {
	"card_name": "Mazera DeVille",
	"attribute": "dark",
	"level": 8,
	"atk": 2800,
	"def": 2300,
	"type": "fiend",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "mill",
	  3
	],
	"passcode": "06133894"
  },
  "01116": {
	"card_name": "Alghoul Mazera",
	"attribute": "earth",
	"level": 8,
	"atk": 2800,
	"def": 2300,
	"type": "zombie",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "change_position"
	],
	"passcode": "45154513"
  },
  "01117": {
	"card_name": "Berserk Dragon",
	"attribute": "dark",
	"level": 8,
	"atk": 3500,
	"def": 0,
	"type": "zombie",
	"count_as": "dragon",
	"effect": [
	  "on_attack",
	  "multiple_attacker"
	],
	"passcode": "85605684"
  },
  "01118": {
	"card_name": "Hayabusa Knight",
	"attribute": "earth",
	"level": 3,
	"atk": 1000,
	"def": 700,
	"type": "warrior",
	"count_as": "winged beast",
	"effect": [
	  "on_attack",
	  "multiple_attacker"
	],
	"passcode": "21015833"
  },
  "01119": {
	"card_name": "Dragon Revival Ritual",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "ritual",
	"count_as": null,
	"effect": [
	  "ritual",
	  1040
	],
	"passcode": "67195092"
  },
  "01120": {
	"card_name": "Armor Dragon Ritual",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "ritual",
	"count_as": null,
	"effect": [
	  "ritual",
	  939
	],
	"passcode": "58827995"
  },
  "01121": {
	"card_name": "Spirit of the Pharaoh",
	"attribute": "light",
	"level": 6,
	"atk": 2500,
	"def": 2000,
	"type": "zombie",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "summon_pharaoh",
	  1122,
	  1199
	],
	"passcode": "25343280"
  },
  "01122": {
	"card_name": "Pharaohs Servant",
	"attribute": "dark",
	"level": 2,
	"atk": 900,
	"def": 0,
	"type": "zombie",
	"count_as": null,
	"effect": [],
	"passcode": "52550973"
  },
  "01123": {
	"card_name": "Seiyaryu",
	"attribute": "light",
	"level": 7,
	"atk": 2500,
	"def": 2300,
	"type": "dragon",
	"count_as": "fairy",
	"effect": [],
	"passcode": "06740720"
  },
  "01124": {
	"card_name": "Change of Heart",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "spell",
	"count_as": null,
	"effect": [
	  "change_of_heart"
	],
	"passcode": "04031928"
  },
  "01125": {
	"card_name": "Waboku",
	"attribute": "trap",
	"level": null,
	"atk": null,
	"def": null,
	"type": "trap",
	"count_as": null,
	"effect": [
	  "waboku",
	  "non_interrupt_battle"
	],
	"passcode": "12607053"
  },
  "01126": {
	"card_name": "Royal Knight",
	"attribute": "light",
	"level": 3,
	"atk": 1300,
	"def": 800,
	"type": "fairy",
	"count_as": "warrior",
	"effect": [
	  "on_attack",
	  "lifepoint_up",
	  500
	],
	"passcode": "68280530"
  },
  "01127": {
	"card_name": "Fairy Archer",
	"attribute": "light",
	"level": 3,
	"atk": 1400,
	"def": 600,
	"type": "fairy",
	"count_as": "female",
	"effect": [
	  "on_attack",
	  "burn",
	  400
	],
	"passcode": "48742406"
  },
  "01128": {
	"card_name": "Radiant Jeral",
	"attribute": "light",
	"level": 4,
	"atk": 1000,
	"def": 2000,
	"type": "fairy",
	"count_as": "machine",
	"effect": [
	  "on_summon",
	  "lifepoint_up",
	  1000
	],
	"passcode": "84177693"
  },
  "01129": {
	"card_name": "Nimble Momonga",
	"attribute": "earth",
	"level": 2,
	"atk": 1000,
	"def": 100,
	"type": "beast",
	"count_as": null,
	"effect": [
	  "on_flip",
	  "lifepoint_up",
	  1000
	],
	"passcode": "22567609"
  },
  "01130": {
	"card_name": "Mage Power",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "equip",
	"count_as": null,
	"effect": [
	  "stats_up",
	  500,
	  "special_case"
	],
	"passcode": "83746708"
  },
  "01131": {
	"card_name": "Enchanted Javelin",
	"attribute": "trap",
	"level": null,
	"atk": null,
	"def": null,
	"type": "trap",
	"count_as": null,
	"effect": [
	  "enchanted_javelin"
	],
	"passcode": "96355986"
  },
  "01132": {
	"card_name": "Gift of The Mystical Elf",
	"attribute": "trap",
	"level": null,
	"atk": null,
	"def": null,
	"type": "trap",
	"count_as": null,
	"effect": [
	  "gift_of_elf",
	  "non_interrupt_battle"
	],
	"passcode": "98299011"
  },
  "01133": {
	"card_name": "Fairy's Gift",
	"attribute": "light",
	"level": 4,
	"atk": 1400,
	"def": 1000,
	"type": "spellcaster",
	"count_as": "female",
	"effect": [],
	"passcode": "68401546"
  },
  "01134": {
	"card_name": "Shining Friendship",
	"attribute": "light",
	"level": 4,
	"atk": 1300,
	"def": 1100,
	"type": "fairy",
	"count_as": "winged beast",
	"effect": [],
	"passcode": "82085619"
  },
  "01135": {
	"card_name": "Fire Sorcerer",
	"attribute": "fire",
	"level": 4,
	"atk": 1000,
	"def": 1500,
	"type": "spellcaster",
	"count_as": "female",
	"effect": [
	  "on_attack",
	  "burn",
	  800
	],
	"passcode": "27132350"
  },
  "01136": {
	"card_name": "Maiden of the Moonlight",
	"attribute": "light",
	"level": 4,
	"atk": 1500,
	"def": 1300,
	"type": "spellcaster",
	"count_as": "female",
	"effect": [],
	"passcode": "79629370"
  },
  "01137": {
	"card_name": "Magical Exemplar",
	"attribute": "earth",
	"level": 4,
	"atk": 1700,
	"def": 1400,
	"type": "spellcaster",
	"count_as": "female",
	"effect": [],
	"passcode": "06061630"
  },
  "01138": {
	"card_name": "Summoner Monk",
	"attribute": "dark",
	"level": 4,
	"atk": 800,
	"def": 1600,
	"type": "spellcaster",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "change_position"
	],
	"passcode": "00423585"
  },
  "01139": {
	"card_name": "Lady of Faith",
	"attribute": "light",
	"level": 3,
	"atk": 1100,
	"def": 800,
	"type": "spellcaster",
	"count_as": "female",
	"effect": [],
	"passcode": "17358176"
  },
  "01140": {
	"card_name": "Doriado",
	"attribute": "earth",
	"level": 4,
	"atk": 1200,
	"def": 1400,
	"type": "spellcaster",
	"count_as": "female",
	"effect": [],
	"passcode": "84916669"
  },
  "01141": {
	"card_name": "Water Omotics",
	"attribute": "water",
	"level": 4,
	"atk": 1400,
	"def": 1200,
	"type": "aqua",
	"count_as": "female",
	"effect": [],
	"passcode": "02483611"
  },
  "01142": {
	"card_name": "Lady Assailant of Flames",
	"attribute": "fire",
	"level": 4,
	"atk": 1500,
	"def": 1000,
	"type": "pyro",
	"count_as": "female",
	"effect": [
	  "on_attack",
	  "burn",
	  800
	],
	"passcode": "90147755"
  },
  "01143": {
	"card_name": "Spirit of the Breeze",
	"attribute": "wind",
	"level": 3,
	"atk": 0,
	"def": 1800,
	"type": "fairy",
	"count_as": "female",
	"effect": [
	  "on_summon",
	  "lifepoint_up",
	  1000
	],
	"passcode": "53530069"
  },
  "01144": {
	"card_name": "Dancing Elf",
	"attribute": "wind",
	"level": 1,
	"atk": 300,
	"def": 200,
	"type": "fairy",
	"count_as": "female",
	"effect": [],
	"passcode": "59983499"
  },
  "01145": {
	"card_name": "Skelengel",
	"attribute": "light",
	"level": 2,
	"atk": 900,
	"def": 400,
	"type": "fairy",
	"count_as": "winged beast",
	"effect": [],
	"passcode": "60694662"
  },
  "01146": {
	"card_name": "Queen's Double",
	"attribute": "earth",
	"level": 1,
	"atk": 350,
	"def": 300,
	"type": "warrior",
	"count_as": "female",
	"effect": [
	  "on_attack",
	  "can_direct"
	],
	"passcode": "05901497"
  },
  "01147": {
	"card_name": "Queen Bird",
	"attribute": "wind",
	"level": 5,
	"atk": 1200,
	"def": 2000,
	"type": "winged beast",
	"count_as": null,
	"effect": [],
	"passcode": "73081602"
  },
  "01148": {
	"card_name": "Robolady",
	"attribute": "earth",
	"level": 3,
	"atk": 450,
	"def": 900,
	"type": "machine",
	"count_as": "female",
	"effect": [],
	"passcode": "92421852"
  },
  "01149": {
	"card_name": "Roboyarou",
	"attribute": "earth",
	"level": 3,
	"atk": 900,
	"def": 450,
	"type": "machine",
	"count_as": "warrior",
	"effect": [],
	"passcode": "38916461"
  },
  "01150": {
	"card_name": "Thunder Kid",
	"attribute": "wind",
	"level": 2,
	"atk": 700,
	"def": 600,
	"type": "thunder",
	"count_as": null,
	"effect": [],
	"passcode": "15510988"
  },
  "01151": {
	"card_name": "Dark Master - Zorc",
	"attribute": "dark",
	"level": 8,
	"atk": 2700,
	"def": 1500,
	"type": "fiend",
	"count_as": null,
	"effect": [],
	"passcode": "97642679"
  },
  "01152": {
	"card_name": "Contract with the Dark Master",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "ritual",
	"count_as": null,
	"effect": [
	  "ritual",
	  1151
	],
	"passcode": "96420087"
  },
  "01153": {
	"card_name": "Dark Necrofear",
	"attribute": "dark",
	"level": 8,
	"atk": 2200,
	"def": 2800,
	"type": "fiend",
	"count_as": "female",
	"effect": [],
	"passcode": "31829185"
  },
  "01154": {
	"card_name": "Diabound Kernel",
	"attribute": "dark",
	"level": 5,
	"atk": 1800,
	"def": 1200,
	"type": "fiend",
	"count_as": "reptile",
	"effect": [
	  "on_attack",
	  "get_power",
	  600
	],
	"passcode": "51644030"
  },
  "01155": {
	"card_name": "Ryu Kokki",
	"attribute": "dark",
	"level": 6,
	"atk": 2400,
	"def": 2000,
	"type": "zombie",
	"count_as": null,
	"effect": [],
	"passcode": "57281778"
  },
  "01156": {
	"card_name": "Vampire's Curse",
	"attribute": "dark",
	"level": 6,
	"atk": 2000,
	"def": 800,
	"type": "zombie",
	"count_as": "vampire",
	"effect": [
	  "on_summon",
	  "self_power_up",
	  100
	],
	"passcode": "34294855"
  },
  "01157": {
	"card_name": "The Duke of Demise",
	"attribute": "dark",
	"level": 6,
	"atk": 2000,
	"def": 1700,
	"type": "fiend",
	"count_as": "zombie",
	"effect": [
	  "on_defend",
	  "cant_die",
	  "light"
	],
	"passcode": "66984080"
  },
  "01158": {
	"card_name": "Necroface",
	"attribute": "dark",
	"level": 4,
	"atk": 1200,
	"def": 1800,
	"type": "zombie",
	"count_as": "fiend",
	"effect": [
	  "on_summon",
	  "graveyard_power_up",
	  100
	],
	"passcode": "28297833"
  },
  "01159": {
	"card_name": "Jowgen the Spiritualist",
	"attribute": "light",
	"level": 3,
	"atk": 200,
	"def": 1300,
	"type": "spellcaster",
	"count_as": null,
	"effect": [
	  "on_flip",
	  "destroy_card",
	  "both_sides_monsters"
	],
	"passcode": "41855169"
  },
  "01160": {
	"card_name": "White Magical Hat",
	"attribute": "light",
	"level": 3,
	"atk": 1000,
	"def": 700,
	"type": "spellcaster",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "mill",
	  1
	],
	"passcode": "15150365"
  },
  "01161": {
	"card_name": "Earthbound Spirit",
	"attribute": "earth",
	"level": 4,
	"atk": 500,
	"def": 2000,
	"type": "fiend",
	"count_as": null,
	"effect": [],
	"passcode": "67105242"
  },
  "01162": {
	"card_name": "Gernia",
	"attribute": "dark",
	"level": 4,
	"atk": 1300,
	"def": 1200,
	"type": "zombie",
	"count_as": "fiend",
	"effect": [],
	"passcode": "77936940"
  },
  "01163": {
	"card_name": "Goblin Zombie",
	"attribute": "dark",
	"level": 4,
	"atk": 1100,
	"def": 1050,
	"type": "zombie",
	"count_as": "fiend",
	"effect": [
	  "on_attack",
	  "mill",
	  1
	],
	"passcode": "63665875"
  },
  "01164": {
	"card_name": "Headless Knight",
	"attribute": "earth",
	"level": 4,
	"atk": 1450,
	"def": 1700,
	"type": "fiend",
	"count_as": "warrior",
	"effect": [],
	"passcode": "05434080"
  },
  "01165": {
	"card_name": "The Earl of Demise",
	"attribute": "dark",
	"level": 5,
	"atk": 2000,
	"def": 700,
	"type": "fiend",
	"count_as": null,
	"effect": [],
	"passcode": "66989694"
  },
  "01166": {
	"card_name": "The Gross Ghost of Fled Dreams",
	"attribute": "dark",
	"level": 4,
	"atk": 1300,
	"def": 1800,
	"type": "fiend",
	"count_as": null,
	"effect": [],
	"passcode": "68049471"
  },
  "01167": {
	"card_name": "The Portrait's Secret",
	"attribute": "earth",
	"level": 4,
	"atk": 1200,
	"def": 1500,
	"type": "fiend",
	"count_as": null,
	"effect": [],
	"passcode": "32541773"
  },
  "01168": {
	"card_name": "Castle of Dark Illusions",
	"attribute": "dark",
	"level": 4,
	"atk": 920,
	"def": 1930,
	"type": "fiend",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "castle_power_up",
	  200
	],
	"passcode": "00062121"
  },
  "01169": {
	"card_name": "Kryuel",
	"attribute": "dark",
	"level": 4,
	"atk": 1000,
	"def": 1700,
	"type": "fiend",
	"count_as": "winged beast",
	"effect": [],
	"passcode": "82642348"
  },
  "01170": {
	"card_name": "Doomcaliber Knight",
	"attribute": "dark",
	"level": 4,
	"atk": 1900,
	"def": 1800,
	"type": "fiend",
	"count_as": "warrior",
	"effect": [
	  "on_attack",
	  "anti_flip"
	],
	"passcode": "78700060"
  },
  "01171": {
	"card_name": "Nuvia the Wicked",
	"attribute": "dark",
	"level": 4,
	"atk": 2000,
	"def": 800,
	"type": "fiend",
	"count_as": null,
	"effect": [],
	"passcode": "12953226"
  },
  "01172": {
	"card_name": "Souls of the Forgotten",
	"attribute": "dark",
	"level": 2,
	"atk": 900,
	"def": 200,
	"type": "fiend",
	"count_as": null,
	"effect": [],
	"passcode": "04920010"
  },
  "01173": {
	"card_name": "Gogiga Gagagigo",
	"attribute": "water",
	"level": 8,
	"atk": 2950,
	"def": 2800,
	"type": "reptile",
	"count_as": "aqua",
	"effect": [],
	"passcode": "39674352"
  },
  "01174": {
	"card_name": "Combo Master",
	"attribute": "wind",
	"level": 5,
	"atk": 2200,
	"def": 1500,
	"type": "warrior",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "multiple_attacker"
	],
	"passcode": "44800181"
  },
  "01175": {
	"card_name": "Garma Sword",
	"attribute": "dark",
	"level": 7,
	"atk": 2550,
	"def": 2150,
	"type": "warrior",
	"count_as": null,
	"effect": [],
	"passcode": "90844184"
  },
  "01176": {
	"card_name": "Garma Sword Oath",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "ritual",
	"count_as": null,
	"effect": [
	  "ritual",
	  1175
	],
	"passcode": "78577570"
  },
  "01177": {
	"card_name": "Super Roboyarou",
	"attribute": "earth",
	"level": 6,
	"atk": 1200,
	"def": 500,
	"type": "machine",
	"count_as": "warrior",
	"effect": [
	  "on_summon",
	  "super_robo"
	],
	"passcode": "01412158"
  },
  "01178": {
	"card_name": "Super Robolady",
	"attribute": "earth",
	"level": 6,
	"atk": 1200,
	"def": 500,
	"type": "machine",
	"count_as": "female",
	"effect": [
	  "on_summon",
	  "super_robo"
	],
	"passcode": "75923050"
  },
  "01179": {
	"card_name": "Mikazukinoyaiba",
	"attribute": "dark",
	"level": 7,
	"atk": 2200,
	"def": 2350,
	"type": "dragon",
	"count_as": "reptile",
	"effect": [],
	"passcode": "38277918"
  },
  "01180": {
	"card_name": "Giga Gagagigo",
	"attribute": "water",
	"level": 5,
	"atk": 2450,
	"def": 1500,
	"type": "reptile",
	"count_as": "aqua",
	"effect": [],
	"passcode": "43793530"
  },
  "01181": {
	"card_name": "Rai-Jin",
	"attribute": "light",
	"level": 4,
	"atk": 0,
	"def": 1000,
	"type": "thunder",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "graveyard_power_up",
	  100
	],
	"passcode": "37829468"
  },
  "01182": {
	"card_name": "Super War-Lion",
	"attribute": "earth",
	"level": 7,
	"atk": 2300,
	"def": 2100,
	"type": "beast",
	"count_as": null,
	"effect": [],
	"passcode": "33951077"
  },
  "01183": {
	"card_name": "War-Lion Ritual",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "ritual",
	"count_as": null,
	"effect": [
	  "ritual",
	  1182
	],
	"passcode": "54539105"
  },
  "01184": {
	"card_name": "Dokurorider",
	"attribute": "dark",
	"level": 6,
	"atk": 1900,
	"def": 1850,
	"type": "zombie",
	"count_as": "warrior",
	"effect": [],
	"passcode": "99721536"
  },
  "01185": {
	"card_name": "Revival of Dokurorider",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "ritual",
	"count_as": null,
	"effect": [
	  "ritual",
	  1184
	],
	"passcode": "31066283"
  },
  "01186": {
	"card_name": "Cyber Commander",
	"attribute": "dark",
	"level": 2,
	"atk": 750,
	"def": 700,
	"type": "machine",
	"count_as": "warrior",
	"effect": [],
	"passcode": "06400512"
  },
  "01187": {
	"card_name": "Deepsea Warrior",
	"attribute": "water",
	"level": 5,
	"atk": 1600,
	"def": 1800,
	"type": "warrior",
	"count_as": "fish",
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "24128274"
  },
  "01188": {
	"card_name": "Voltic Kong",
	"attribute": "light",
	"level": 4,
	"atk": 1800,
	"def": 1000,
	"type": "beast",
	"count_as": "thunder",
	"effect": [
	  "on_attack",
	  "mill",
	  1
	],
	"passcode": "93151201"
  },
  "01189": {
	"card_name": "Akz, the Pumer",
	"attribute": "earth",
	"level": 6,
	"atk": 1500,
	"def": 1000,
	"type": "beast-warrior",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "can_direct"
	],
	"passcode": "38837163"
  },
  "01190": {
	"card_name": "Gagagigo",
	"attribute": "water",
	"level": 4,
	"atk": 1850,
	"def": 1000,
	"type": "reptile",
	"count_as": "aqua",
	"effect": [],
	"passcode": "49003308"
  },
  "01191": {
	"card_name": "Lava Battleguard",
	"attribute": "earth",
	"level": 5,
	"atk": 1550,
	"def": 1800,
	"type": "warrior",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "self_power_up",
	  100
	],
	"passcode": "20394040"
  },
  "01192": {
	"card_name": "Swamp Battleguard",
	"attribute": "earth",
	"level": 5,
	"atk": 1800,
	"def": 1500,
	"type": "warrior",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "self_power_up",
	  100
	],
	"passcode": "40453765"
  },
  "01193": {
	"card_name": "Shovel Crusher",
	"attribute": "earth",
	"level": 3,
	"atk": 900,
	"def": 1200,
	"type": "machine",
	"count_as": null,
	"effect": [],
	"passcode": "71950093"
  },
  "01194": {
	"card_name": "Ryu Senshi",
	"attribute": "earth",
	"level": 6,
	"atk": 2000,
	"def": 1200,
	"type": "warrior",
	"count_as": "dragon",
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "49868263"
  },
  "01195": {
	"card_name": "30,000-Year White Turtle",
	"attribute": "water",
	"level": 5,
	"atk": 1250,
	"def": 2100,
	"type": "aqua",
	"count_as": "turtle",
	"effect": [],
	"passcode": "11714098"
  },
  "01196": {
	"card_name": "Prevent Rat",
	"attribute": "earth",
	"level": 4,
	"atk": 500,
	"def": 2000,
	"type": "beast",
	"count_as": null,
	"effect": [],
	"passcode": "00549481"
  },
  "01197": {
	"card_name": "Combo Fighter",
	"attribute": "wind",
	"level": 4,
	"atk": 1600,
	"def": 800,
	"type": "warrior",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "multiple_attacker"
	],
	"passcode": "08806072"
  },
  "01198": {
	"card_name": "Warrior Dai Grepher",
	"attribute": "earth",
	"level": 4,
	"atk": 1700,
	"def": 1600,
	"type": "warrior",
	"count_as": null,
	"effect": [],
	"passcode": "75953262"
  },
  "01199": {
	"card_name": "Pharaonic Protector",
	"attribute": "earth",
	"level": 2,
	"atk": 900,
	"def": 0,
	"type": "zombie",
	"count_as": null,
	"effect": [],
	"passcode": "89959682"
  },
  "01200": {
	"card_name": "B.E.S. Big Core MK-3",
	"attribute": "light",
	"level": 8,
	"atk": 2700,
	"def": 1900,
	"type": "machine",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "piercing"
	],
	"passcode": "82821760"
  },
  "01201": {
	"card_name": "Barrel Dragon",
	"attribute": "dark",
	"level": 7,
	"atk": 2600,
	"def": 2200,
	"type": "machine",
	"count_as": null,
	"effect": [],
	"passcode": "81480460"
  },
  "01202": {
	"card_name": "Brain Golem",
	"attribute": "dark",
	"level": 6,
	"atk": 2500,
	"def": 1800,
	"type": "fiend",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "multiple_attacker"
	],
	"passcode": "17313545"
  },
  "01203": {
	"card_name": "Ambitious Gofer",
	"attribute": "dark",
	"level": 6,
	"atk": 2400,
	"def": 100,
	"type": "fiend",
	"count_as": null,
	"effect": [],
	"passcode": "41224658"
  },
  "01204": {
	"card_name": "B.E.S. Big Core MK-2",
	"attribute": "fire",
	"level": 6,
	"atk": 2400,
	"def": 1100,
	"type": "machine",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "piercing"
	],
	"passcode": "75937826"
  },
  "01205": {
	"card_name": "B.E.S. Big Core",
	"attribute": "dark",
	"level": 6,
	"atk": 2300,
	"def": 1100,
	"type": "machine",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "piercing"
	],
	"passcode": "14148099"
  },
  "01206": {
	"card_name": "Orgoth the Relentless",
	"attribute": "earth",
	"level": 7,
	"atk": 2500,
	"def": 2450,
	"type": "warrior",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "self_power_up",
	  "random_dice"
	],
	"passcode": "15744417"
  },
  "01207": {
	"card_name": "Victory Viper XX03",
	"attribute": "light",
	"level": 4,
	"atk": 1200,
	"def": 1000,
	"type": "machine",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "self_power_up",
	  400
	],
	"passcode": "93130021"
  },
  "01208": {
	"card_name": "Gaia Soul the Combustible Collective",
	"attribute": "fire",
	"level": 4,
	"atk": 2000,
	"def": 0,
	"type": "pyro",
	"count_as": "rock",
	"effect": [
	  "on_summon",
	  "self_power_up",
	  "same_attribute"
	],
	"passcode": "51355346"
  },
  "01209": {
	"card_name": "Flint Lock",
	"attribute": "light",
	"level": 4,
	"atk": 1500,
	"def": 800,
	"type": "machine",
	"count_as": null,
	"effect": [
	  "on_defend",
	  "cant_die",
	  "dark"
	],
	"passcode": "83812099"
  },
  "01210": {
	"card_name": "Gradius Option",
	"attribute": "light",
	"level": 1,
	"atk": 0,
	"def": 0,
	"type": "machine",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "copy_atk"
	],
	"passcode": "14291024"
  },
  "01211": {
	"card_name": "Fire Darts",
	"attribute": "trap",
	"level": null,
	"atk": null,
	"def": null,
	"type": "trap",
	"count_as": null,
	"effect": [
	  "fire_darts",
	  "non_interrupt_battle"
	],
	"passcode": "43061293"
  },
  "01212": {
	"card_name": "Dark Bat",
	"attribute": "wind",
	"level": 3,
	"atk": 1000,
	"def": 1000,
	"type": "winged beast",
	"count_as": "vampire",
	"effect": [],
	"passcode": "67049542"
  },
  "01213": {
	"card_name": "Gradius",
	"attribute": "light",
	"level": 4,
	"atk": 1200,
	"def": 800,
	"type": "machine",
	"count_as": null,
	"effect": [],
	"passcode": "10992251"
  },
  "01214": {
	"card_name": "Oni Tank T-34",
	"attribute": "earth",
	"level": 4,
	"atk": 1400,
	"def": 1700,
	"type": "machine",
	"count_as": null,
	"effect": [],
	"passcode": "66927994"
  },
  "01215": {
	"card_name": "Spikebot",
	"attribute": "dark",
	"level": 5,
	"atk": 1800,
	"def": 1700,
	"type": "machine",
	"count_as": null,
	"effect": [],
	"passcode": "87511987"
  },
  "01216": {
	"card_name": "Dark Assailant",
	"attribute": "dark",
	"level": 4,
	"atk": 1200,
	"def": 1200,
	"type": "zombie",
	"count_as": null,
	"effect": [],
	"passcode": "41949033"
  },
  "01217": {
	"card_name": "The 13th Grave",
	"attribute": "dark",
	"level": 3,
	"atk": 1200,
	"def": 900,
	"type": "zombie",
	"count_as": null,
	"effect": [],
	"passcode": "00032864"
  },
  "01218": {
	"card_name": "Yaranzo",
	"attribute": "dark",
	"level": 4,
	"atk": 1300,
	"def": 1500,
	"type": "zombie",
	"count_as": null,
	"effect": [],
	"passcode": "71280811"
  },
  "01219": {
	"card_name": "Roulette Barrel",
	"attribute": "light",
	"level": 4,
	"atk": 1000,
	"def": 2000,
	"type": "machine",
	"count_as": null,
	"effect": [],
	"passcode": "46303688"
  },
  "01220": {
	"card_name": "Snipe Hunter",
	"attribute": "dark",
	"level": 4,
	"atk": 1500,
	"def": 600,
	"type": "fiend",
	"count_as": null,
	"effect": [],
	"passcode": "84290642"
  },
  "01221": {
	"card_name": "Blue Thunder T-45",
	"attribute": "light",
	"level": 4,
	"atk": 1700,
	"def": 1000,
	"type": "machine",
	"count_as": null,
	"effect": [],
	"passcode": "14089428"
  },
  "01222": {
	"card_name": "Lord British Space Fighter",
	"attribute": "light",
	"level": 4,
	"atk": 1200,
	"def": 800,
	"type": "machine",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "multiple_attacker"
	],
	"passcode": "35514096"
  },
  "01223": {
	"card_name": "Lizard Soldier",
	"attribute": "wind",
	"level": 3,
	"atk": 1100,
	"def": 800,
	"type": "dragon",
	"count_as": "beast-warrior",
	"effect": [],
	"passcode": "20831168"
  },
  "01224": {
	"card_name": "Dicelops",
	"attribute": "fire",
	"level": 4,
	"atk": 1800,
	"def": 200,
	"type": "machine",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "mill",
	  1
	],
	"passcode": "62893810"
  },
  "01225": {
	"card_name": "Darklord Nergal",
	"attribute": "dark",
	"level": 8,
	"atk": 2700,
	"def": 2500,
	"type": "fairy",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "piercing"
	],
	"passcode": "18168997"
  },
  "01226": {
	"card_name": "Trigon",
	"attribute": "fire",
	"level": 3,
	"atk": 500,
	"def": 1700,
	"type": "dragon",
	"count_as": "pyro",
	"effect": [],
	"passcode": "48568432"
  },
  "01227": {
	"card_name": "Vic Viper T301",
	"attribute": "light",
	"level": 4,
	"atk": 1200,
	"def": 800,
	"type": "machine",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "friends_power_up",
	  300
	],
	"passcode": "10642488"
  },
  "01228": {
	"card_name": "FalchionB",
	"attribute": "light",
	"level": 4,
	"atk": 1200,
	"def": 800,
	"type": "machine",
	"count_as": null,
	"effect": [],
	"passcode": "86170989"
  },
  "01229": {
	"card_name": "Space Mambo",
	"attribute": "water",
	"level": 4,
	"atk": 1700,
	"def": 1000,
	"type": "fish",
	"count_as": null,
	"effect": [],
	"passcode": "36119641"
  },
  "01230": {
	"card_name": "Nimble Sunfish",
	"attribute": "water",
	"level": 2,
	"atk": 1000,
	"def": 100,
	"type": "fish",
	"count_as": null,
	"effect": [],
	"passcode": "02843014"
  },
  "01231": {
	"card_name": "Soitsu",
	"attribute": "wind",
	"level": 3,
	"atk": 0,
	"def": 0,
	"type": "fairy",
	"count_as": "itsu",
	"effect": [],
	"passcode": "60246171"
  },
  "01232": {
	"card_name": "Doitsu",
	"attribute": "earth",
	"level": 4,
	"atk": 100,
	"def": 200,
	"type": "fairy",
	"count_as": "itsu",
	"effect": [
	  "on_summon",
	  "count_as_power_up",
	  1000
	],
	"passcode": "57062206"
  },
  "01233": {
	"card_name": "Koitsu",
	"attribute": "water",
	"level": 10,
	"atk": 200,
	"def": 100,
	"type": "fairy",
	"count_as": "itsu",
	"effect": [
	  "on_summon",
	  "count_as_power_up",
	  1000
	],
	"passcode": "69456283"
  },
  "01234": {
	"card_name": "Aitsu",
	"attribute": "fire",
	"level": 5,
	"atk": 100,
	"def": 100,
	"type": "fairy",
	"count_as": "itsu",
	"effect": [],
	"passcode": "48202661"
  },
  "01235": {
	"card_name": "Skull Guardian",
	"attribute": "light",
	"level": 7,
	"atk": 2050,
	"def": 2500,
	"type": "warrior",
	"count_as": null,
	"effect": [],
	"passcode": "03627449"
  },
  "01236": {
	"card_name": "Novox's Prayer",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "ritual",
	"count_as": null,
	"effect": [
	  "ritual",
	  1235
	],
	"passcode": "43694075"
  },
  "01237": {
	"card_name": "Chakra",
	"attribute": "dark",
	"level": 7,
	"atk": 2450,
	"def": 2000,
	"type": "fiend",
	"count_as": null,
	"effect": [],
	"passcode": "65393205"
  },
  "01238": {
	"card_name": "Resurrection of Chakra",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "ritual",
	"count_as": null,
	"effect": [
	  "ritual",
	  1237
	],
	"passcode": "39399168"
  },
  "01239": {
	"card_name": "Javelin Beetle",
	"attribute": "earth",
	"level": 8,
	"atk": 2450,
	"def": 2550,
	"type": "insect",
	"count_as": null,
	"effect": [],
	"passcode": "26932788"
  },
  "01240": {
	"card_name": "Javelin Beetle Pact",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "ritual",
	"count_as": null,
	"effect": [
	  "ritual",
	  1239
	],
	"passcode": "41182875"
  },
  "01241": {
	"card_name": "Crab Turtle",
	"attribute": "water",
	"level": 8,
	"atk": 2550,
	"def": 2500,
	"type": "aqua",
	"count_as": "turtle",
	"effect": [],
	"passcode": "91782219"
  },
  "01242": {
	"card_name": "Turtle Oath",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "ritual",
	"count_as": null,
	"effect": [
	  "ritual",
	  1241
	],
	"passcode": "76806714"
  },
  "01243": {
	"card_name": "The Masked Beast",
	"attribute": "dark",
	"level": 8,
	"atk": 3200,
	"def": 1800,
	"type": "fiend",
	"count_as": null,
	"effect": [],
	"passcode": "49064413"
  },
  "01244": {
	"card_name": "Curse of the Masked Beast",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "ritual",
	"count_as": null,
	"effect": [
	  "ritual",
	  1243
	],
	"passcode": "94377247"
  },
  "01245": {
	"card_name": "Battleguard King",
	"attribute": "earth",
	"level": 8,
	"atk": 3000,
	"def": 1100,
	"type": "warrior",
	"count_as": "beast-warrior",
	"effect": [
	  "on_attack",
	  "multiple_attacker"
	],
	"passcode": "39389320"
  },
  "01246": {
	"card_name": "Token",
	"attribute": "dark",
	"level": 1,
	"atk": 0,
	"def": 0,
	"type": "fiend",
	"count_as": null,
	"effect": [
	  "token_monster"
	],
	"passcode": "06441394"
  },
  "01247": {
	"card_name": "Ultimate Great Insect",
	"attribute": "earth",
	"level": 9,
	"atk": 3000,
	"def": 2600,
	"type": "insect",
	"count_as": null,
	"effect": [
	  "on_defend",
	  "cant_die",
	  "wind"
	],
	"passcode": "87804747"
  },
  "01248": {
	"card_name": "Metamorphosed Insect Queen",
	"attribute": "earth",
	"level": 7,
	"atk": 2800,
	"def": 2400,
	"type": "insect",
	"count_as": "female",
	"effect": [
	  "on_summon",
	  "friends_power_up",
	  300
	],
	"passcode": "41456841"
  },
  "01249": {
	"card_name": "Grasschopper",
	"attribute": "earth",
	"level": 5,
	"atk": 2350,
	"def": 1000,
	"type": "insect",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "multiple_attacker"
	],
	"passcode": "95166228"
  },
  "01250": {
	"card_name": "Chainsaw Insect",
	"attribute": "earth",
	"level": 4,
	"atk": 2400,
	"def": 0,
	"type": "insect",
	"count_as": "machine",
	"effect": [
	  "on_attack",
	  "mill",
	  1
	],
	"passcode": "77252217"
  },
  "01251": {
	"card_name": "Saber Beetle",
	"attribute": "earth",
	"level": 6,
	"atk": 2400,
	"def": 600,
	"type": "insect",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "piercing"
	],
	"passcode": "49645921"
  },
  "01252": {
	"card_name": "Empress Mantis",
	"attribute": "wind",
	"level": 6,
	"atk": 2200,
	"def": 1400,
	"type": "insect",
	"count_as": "female",
	"effect": [],
	"passcode": "58818411"
  },
  "01253": {
	"card_name": "Insect Armor with Laser Cannon",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "equip",
	"count_as": null,
	"effect": [
	  "stats_up",
	  700,
	  "insect"
	],
	"passcode": "03492538"
  },
  "01254": {
	"card_name": "Kamakiriman",
	"attribute": "earth",
	"level": 4,
	"atk": 1150,
	"def": 1400,
	"type": "insect",
	"count_as": null,
	"effect": [],
	"passcode": "68928540"
  },
  "01255": {
	"card_name": "Flying Kamakiri #2",
	"attribute": "wind",
	"level": 4,
	"atk": 1500,
	"def": 800,
	"type": "insect",
	"count_as": null,
	"effect": [],
	"passcode": "03134241"
  },
  "01256": {
	"card_name": "Insect Soldiers of the Sky",
	"attribute": "wind",
	"level": 3,
	"atk": 1000,
	"def": 800,
	"type": "insect",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "self_power_up",
	  "same_attribute"
	],
	"passcode": "07019529"
  },
  "01257": {
	"card_name": "Pinch Hopper",
	"attribute": "earth",
	"level": 4,
	"atk": 1000,
	"def": 1200,
	"type": "insect",
	"count_as": null,
	"effect": [],
	"passcode": "26185991"
  },
  "01258": {
	"card_name": "Skull-Mark Ladybug",
	"attribute": "earth",
	"level": 4,
	"atk": 500,
	"def": 1500,
	"type": "insect",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "lifepoint_up",
	  1000
	],
	"passcode": "64306248"
  },
  "01259": {
	"card_name": "Giant Flea",
	"attribute": "earth",
	"level": 4,
	"atk": 1500,
	"def": 1200,
	"type": "insect",
	"count_as": null,
	"effect": [],
	"passcode": "41762634"
  },
  "01260": {
	"card_name": "Kwagar Hercules",
	"attribute": "earth",
	"level": 6,
	"atk": 1900,
	"def": 1700,
	"type": "insect",
	"count_as": null,
	"effect": [],
	"passcode": "95144193"
  },
  "01261": {
	"card_name": "Kuwagata A",
	"attribute": "earth",
	"level": 4,
	"atk": 1250,
	"def": 1000,
	"type": "insect",
	"count_as": null,
	"effect": [],
	"passcode": "60802233"
  },
  "01262": {
	"card_name": "Rose Spectre of Dunn",
	"attribute": "dark",
	"level": 6,
	"atk": 2000,
	"def": 1800,
	"type": "plant",
	"count_as": "female",
	"effect": [],
	"passcode": "32485271"
  },
  "01263": {
	"card_name": "Beetron",
	"attribute": "dark",
	"level": 4,
	"atk": 1600,
	"def": 900,
	"type": "insect",
	"count_as": "machine",
	"effect": [],
	"passcode": "30587695"
  },
  "01264": {
	"card_name": "Scary Moth",
	"attribute": "wind",
	"level": 6,
	"atk": 1800,
	"def": 2300,
	"type": "insect",
	"count_as": null,
	"effect": [],
	"passcode": "68087897"
  },
  "01265": {
	"card_name": "Anteatereatingant",
	"attribute": "earth",
	"level": 5,
	"atk": 2000,
	"def": 500,
	"type": "insect",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "13250922"
  },
  "01266": {
	"card_name": "Armored Bee",
	"attribute": "wind",
	"level": 4,
	"atk": 1600,
	"def": 1200,
	"type": "insect",
	"count_as": "machine",
	"effect": [
	  "on_attack",
	  "rocket_warrior"
	],
	"passcode": "86915847"
  },
  "01267": {
	"card_name": "Cross-Sword Beetle",
	"attribute": "wind",
	"level": 4,
	"atk": 1800,
	"def": 1200,
	"type": "insect",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "piercing"
	],
	"passcode": "74976215"
  },
  "01268": {
	"card_name": "Guardian Grarl",
	"attribute": "earth",
	"level": 5,
	"atk": 2500,
	"def": 1000,
	"type": "dinosaur",
	"count_as": null,
	"effect": [],
	"passcode": "47150851"
  },
  "01269": {
	"card_name": "Serpent Night Dragon",
	"attribute": "dark",
	"level": 7,
	"atk": 2350,
	"def": 2400,
	"type": "dragon",
	"count_as": "fiend",
	"effect": [],
	"passcode": "66516792"
  },
  "01270": {
	"card_name": "Horned Saurus",
	"attribute": "dark",
	"level": 6,
	"atk": 2000,
	"def": 1800,
	"type": "dinosaur",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "can_direct"
	],
	"passcode": "86239173"
  },
  "01271": {
	"card_name": "Trakodon",
	"attribute": "earth",
	"level": 3,
	"atk": 1300,
	"def": 800,
	"type": "dinosaur",
	"count_as": null,
	"effect": [],
	"passcode": "42348802"
  },
  "01272": {
	"card_name": "Kaitoptera",
	"attribute": "wind",
	"level": 4,
	"atk": 1400,
	"def": 1000,
	"type": "dinosaur",
	"count_as": "winged beast",
	"effect": [],
	"passcode": "50834074"
  },
  "01273": {
	"card_name": "Pragtical",
	"attribute": "earth",
	"level": 5,
	"atk": 1900,
	"def": 1500,
	"type": "dinosaur",
	"count_as": null,
	"effect": [],
	"passcode": "33691040"
  },
  "01274": {
	"card_name": "Reinforcements",
	"attribute": "trap",
	"level": null,
	"atk": null,
	"def": null,
	"type": "trap",
	"count_as": null,
	"effect": [
	  "battle_trap",
	  "non_interrupt_battle"
	],
	"passcode": "17814387"
  },
  "01275": {
	"card_name": "Castle Walls",
	"attribute": "trap",
	"level": null,
	"atk": null,
	"def": null,
	"type": "trap",
	"count_as": null,
	"effect": [
	  "battle_trap",
	  "non_interrupt_battle"
	],
	"passcode": "44209392"
  },
  "01276": {
	"card_name": "Amazoness Augusta",
	"attribute": "earth",
	"level": 10,
	"atk": 3200,
	"def": 2800,
	"type": "warrior",
	"count_as": "amazon",
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "all_enemy_spelltraps"
	],
	"passcode": "23965033"
  },
  "01277": {
	"card_name": "Amazoness Pet Liger King",
	"attribute": "earth",
	"level": 9,
	"atk": 2900,
	"def": 2800,
	"type": "beast",
	"count_as": "amazon",
	"effect": [
	  "on_summon",
	  "stop_defense"
	],
	"passcode": "59353647"
  },
  "01278": {
	"card_name": "Amazoness Empress",
	"attribute": "earth",
	"level": 8,
	"atk": 2800,
	"def": 2400,
	"type": "warrior",
	"count_as": "amazon",
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "04591250"
  },
  "01279": {
	"card_name": "Amazoness Pet Liger",
	"attribute": "earth",
	"level": 7,
	"atk": 2500,
	"def": 2400,
	"type": "beast",
	"count_as": "amazon",
	"effect": [
	  "on_summon",
	  "count_as_power_up",
	  200
	],
	"passcode": "68507541"
  },
  "01280": {
	"card_name": "Amazoness Queen",
	"attribute": "earth",
	"level": 6,
	"atk": 2400,
	"def": 1800,
	"type": "warrior",
	"count_as": "amazon",
	"effect": [
	  "on_defend",
	  "cant_die",
	  "wind"
	],
	"passcode": "15951532"
  },
  "01281": {
	"card_name": "Amazoness Paladin",
	"attribute": "earth",
	"level": 4,
	"atk": 1700,
	"def": 300,
	"type": "warrior",
	"count_as": "amazon",
	"effect": [
	  "on_summon",
	  "count_as_power_up",
	  100
	],
	"passcode": "47480070"
  },
  "01282": {
	"card_name": "Amazoness Archer",
	"attribute": "earth",
	"level": 4,
	"atk": 1400,
	"def": 1000,
	"type": "warrior",
	"count_as": "amazon",
	"effect": [
	  "on_attack",
	  "burn",
	  600
	],
	"passcode": "91869203"
  },
  "01283": {
	"card_name": "Shadow of Eyes",
	"attribute": "trap",
	"level": null,
	"atk": null,
	"def": null,
	"type": "trap",
	"count_as": null,
	"effect": [
	  "reveal_face_down",
	  "non_interrupt_battle"
	],
	"passcode": "58621589"
  },
  "01284": {
	"card_name": "Harpie Channeler",
	"attribute": "wind",
	"level": 4,
	"atk": 1400,
	"def": 1300,
	"type": "winged beast",
	"count_as": "harpie",
	"effect": [],
	"passcode": "90238142"
  },
  "01285": {
	"card_name": "Harpie Dancer",
	"attribute": "wind",
	"level": 4,
	"atk": 1200,
	"def": 1000,
	"type": "winged beast",
	"count_as": "harpie",
	"effect": [],
	"passcode": "68815132"
  },
  "01286": {
	"card_name": "Harpie Girl",
	"attribute": "wind",
	"level": 2,
	"atk": 500,
	"def": 500,
	"type": "winged beast",
	"count_as": "harpie",
	"effect": [],
	"passcode": "34100324"
  },
  "01287": {
	"card_name": "Harpie Harpist",
	"attribute": "wind",
	"level": 4,
	"atk": 1700,
	"def": 600,
	"type": "winged beast",
	"count_as": "harpie",
	"effect": [],
	"passcode": "56585883"
  },
  "01288": {
	"card_name": "Amazoness Tiger",
	"attribute": "earth",
	"level": 4,
	"atk": 1100,
	"def": 1500,
	"type": "beast",
	"count_as": "amazon",
	"effect": [
	  "on_summon",
	  "count_as_power_up",
	  400
	],
	"passcode": "10979723"
  },
  "01289": {
	"card_name": "Amazoness Trainee",
	"attribute": "earth",
	"level": 4,
	"atk": 1500,
	"def": 1300,
	"type": "warrior",
	"count_as": "amazon",
	"effect": [
	  "on_attack",
	  "get_power",
	  200
	],
	"passcode": "89567993"
  },
  "01290": {
	"card_name": "Amazoness War Chief",
	"attribute": "earth",
	"level": 5,
	"atk": 1900,
	"def": 0,
	"type": "warrior",
	"count_as": "amazon",
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "50486289"
  },
  "01291": {
	"card_name": "Harpie Oracle",
	"attribute": "wind",
	"level": 4,
	"atk": 1300,
	"def": 1400,
	"type": "winged beast",
	"count_as": "harpie",
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "66386380"
  },
  "01292": {
	"card_name": "Harpie Perfumer",
	"attribute": "wind",
	"level": 4,
	"atk": 1400,
	"def": 1300,
	"type": "winged beast",
	"count_as": "harpie",
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "39392286"
  },
  "01293": {
	"card_name": "Harpie Queen",
	"attribute": "wind",
	"level": 4,
	"atk": 1900,
	"def": 1200,
	"type": "winged beast",
	"count_as": "harpie",
	"effect": [
	  "on_summon",
	  "count_as_power_up",
	  200
	],
	"passcode": "75064463"
  },
  "01294": {
	"card_name": "Amazoness Baby Tiger",
	"attribute": "earth",
	"level": 2,
	"atk": 500,
	"def": 500,
	"type": "beast",
	"count_as": "amazon",
	"effect": [
	  "on_summon",
	  "count_as_power_up",
	  100
	],
	"passcode": "10928224"
  },
  "01295": {
	"card_name": "Amazoness Sage",
	"attribute": "earth",
	"level": 4,
	"atk": 1400,
	"def": 700,
	"type": "warrior",
	"count_as": "amazon",
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "53162898"
  },
  "01296": {
	"card_name": "Phantom Gryphon",
	"attribute": "wind",
	"level": 4,
	"atk": 2000,
	"def": 0,
	"type": "winged beast",
	"count_as": null,
	"effect": [],
	"passcode": "74852097"
  },
  "01297": {
	"card_name": "Birdface",
	"attribute": "wind",
	"level": 4,
	"atk": 1600,
	"def": 1600,
	"type": "winged beast",
	"count_as": null,
	"effect": [],
	"passcode": "45547649"
  },
  "01298": {
	"card_name": "Amazoness Fighter",
	"attribute": "earth",
	"level": 4,
	"atk": 1500,
	"def": 1300,
	"type": "warrior",
	"count_as": "amazon",
	"effect": [
	  "on_defend",
	  "no_damage"
	],
	"passcode": "55821894"
  },
  "01299": {
	"card_name": "Amazoness Swords Woman",
	"attribute": "earth",
	"level": 4,
	"atk": 1500,
	"def": 1600,
	"type": "warrior",
	"count_as": "amazon",
	"effect": [
	  "on_defend",
	  "return_damage"
	],
	"passcode": "94004268"
  },
  "01300": {
	"card_name": "Amazoness Chain Master",
	"attribute": "earth",
	"level": 4,
	"atk": 1500,
	"def": 1300,
	"type": "warrior",
	"count_as": "amazon",
	"effect": [],
	"passcode": "29654737"
  },
  "01301": {
	"card_name": "The Unfriendly Amazon",
	"attribute": "earth",
	"level": 4,
	"atk": 2000,
	"def": 1000,
	"type": "warrior",
	"count_as": "amazon",
	"effect": [],
	"passcode": "65475294"
  },
  "01302": {
	"card_name": "Amazoness Blowpiper",
	"attribute": "earth",
	"level": 3,
	"atk": 800,
	"def": 1500,
	"type": "warrior",
	"count_as": "amazon",
	"effect": [
	  "on_attack",
	  "rocket_warrior"
	],
	"passcode": "73574678"
  },
  "01303": {
	"card_name": "Amazoness Princess",
	"attribute": "earth",
	"level": 3,
	"atk": 1200,
	"def": 900,
	"type": "warrior",
	"count_as": "amazon",
	"effect": [],
	"passcode": "84539520"
  },
  "01304": {
	"card_name": "Amazoness Scouts",
	"attribute": "earth",
	"level": 2,
	"atk": 500,
	"def": 1100,
	"type": "warrior",
	"count_as": "amazon",
	"effect": [
	  "on_attack",
	  "anti_flip"
	],
	"passcode": "71209500"
  },
  "01305": {
	"card_name": "Sky Scout",
	"attribute": "wind",
	"level": 4,
	"atk": 1800,
	"def": 600,
	"type": "winged beast",
	"count_as": "warrior",
	"effect": [],
	"passcode": "30532390"
  },
  "01306": {
	"card_name": "Blue-Winged Crown",
	"attribute": "wind",
	"level": 4,
	"atk": 1600,
	"def": 1200,
	"type": "winged beast",
	"count_as": "pyro",
	"effect": [],
	"passcode": "41396436"
  },
  "01307": {
	"card_name": "Peacock",
	"attribute": "wind",
	"level": 5,
	"atk": 1700,
	"def": 1500,
	"type": "winged beast",
	"count_as": null,
	"effect": [],
	"passcode": "20624263"
  },
  "01308": {
	"card_name": "Kujakujaku",
	"attribute": "wind",
	"level": 3,
	"atk": 1200,
	"def": 900,
	"type": "winged beast",
	"count_as": null,
	"effect": [],
	"passcode": "24384095"
  },
  "01309": {
	"card_name": "Ocean Dragon Lord - Neo-Daedalus",
	"attribute": "water",
	"level": 8,
	"atk": 2900,
	"def": 1600,
	"type": "sea serpent",
	"count_as": "dragon",
	"effect": [],
	"passcode": "10485110"
  },
  "01310": {
	"card_name": "Poseidra, the Atlantean Dragon",
	"attribute": "water",
	"level": 7,
	"atk": 2800,
	"def": 1600,
	"type": "sea serpent",
	"count_as": "dragon",
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "all_enemy_spelltraps"
	],
	"passcode": "47826112"
  },
  "01311": {
	"card_name": "Levia-Dragon - Daedalus",
	"attribute": "water",
	"level": 7,
	"atk": 2600,
	"def": 1500,
	"type": "sea serpent",
	"count_as": "dragon",
	"effect": [],
	"passcode": "37721209"
  },
  "01312": {
	"card_name": "Mega Fortress Whale",
	"attribute": "water",
	"level": 7,
	"atk": 2550,
	"def": 2350,
	"type": "fish",
	"count_as": "machine",
	"effect": [
	  "on_attack",
	  "can_direct"
	],
	"passcode": "96546575"
  },
  "01313": {
	"card_name": "The Legendary Fisherman II",
	"attribute": "water",
	"level": 5,
	"atk": 2200,
	"def": 1800,
	"type": "warrior",
	"count_as": "fish",
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "19801646"
  },
  "01314": {
	"card_name": "Orca Mega-Fortress of Darkness",
	"attribute": "water",
	"level": 5,
	"atk": 2100,
	"def": 1200,
	"type": "fish",
	"count_as": "machine",
	"effect": [],
	"passcode": "63120904"
  },
  "01315": {
	"card_name": "Amphibious Bugroth MK-11",
	"attribute": "water",
	"level": 5,
	"atk": 1850,
	"def": 1500,
	"type": "machine",
	"count_as": null,
	"effect": [],
	"passcode": "04754691"
  },
  "01316": {
	"card_name": "Maiden of the Aqua",
	"attribute": "water",
	"level": 4,
	"atk": 700,
	"def": 2000,
	"type": "aqua",
	"count_as": "female",
	"effect": [
	  "on_summon",
	  "monster_change_field"
	],
	"passcode": "17214465"
  },
  "01317": {
	"card_name": "Amphibious Bugroth MK-3",
	"attribute": "water",
	"level": 4,
	"atk": 1500,
	"def": 1300,
	"type": "machine",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "can_direct"
	],
	"passcode": "64342551"
  },
  "01318": {
	"card_name": "Cannonball Spear Shellfish",
	"attribute": "water",
	"level": 2,
	"atk": 1000,
	"def": 1000,
	"type": "aqua",
	"count_as": "machine",
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "95614612"
  },
  "01319": {
	"card_name": "Codarus",
	"attribute": "water",
	"level": 4,
	"atk": 1400,
	"def": 1200,
	"type": "sea serpent",
	"count_as": "dragon",
	"effect": [],
	"passcode": "65496056"
  },
  "01320": {
	"card_name": "Mermaid Knight",
	"attribute": "water",
	"level": 4,
	"atk": 1500,
	"def": 700,
	"type": "aqua",
	"count_as": "female",
	"effect": [
	  "on_attack",
	  "multiple_attacker"
	],
	"passcode": "24435369"
  },
  "01321": {
	"card_name": "Ocean Dragon Lord - Kairyu-Shin",
	"attribute": "water",
	"level": 5,
	"atk": 2000,
	"def": 1700,
	"type": "sea serpent",
	"count_as": "dragon",
	"effect": [],
	"passcode": "23931679"
  },
  "01322": {
	"card_name": "Torpedo Fish",
	"attribute": "water",
	"level": 3,
	"atk": 1000,
	"def": 1000,
	"type": "fish",
	"count_as": "machine",
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "90337190"
  },
  "01323": {
	"card_name": "Warrior of Atlantis",
	"attribute": "water",
	"level": 4,
	"atk": 1900,
	"def": 1200,
	"type": "aqua",
	"count_as": "warrior",
	"effect": [],
	"passcode": "43797906"
  },
  "01324": {
	"card_name": "Yorishiro of the Aqua",
	"attribute": "water",
	"level": 4,
	"atk": 700,
	"def": 2000,
	"type": "aqua",
	"count_as": "female",
	"effect": [
	  "on_attack",
	  "change_position"
	],
	"passcode": "57511992"
  },
  "01325": {
	"card_name": "Sentinel of the Seas",
	"attribute": "water",
	"level": 4,
	"atk": 1300,
	"def": 1000,
	"type": "aqua",
	"count_as": "fish",
	"effect": [],
	"passcode": "85448931"
  },
  "01326": {
	"card_name": "Deepsea Macrotrema",
	"attribute": "water",
	"level": 1,
	"atk": 600,
	"def": 100,
	"type": "fish",
	"count_as": "fiend",
	"effect": [
	  "on_summon",
	  "attribute_booster"
	],
	"passcode": "13314457"
  },
  "01327": {
	"card_name": "Lost Blue Breaker",
	"attribute": "water",
	"level": 3,
	"atk": 1400,
	"def": 0,
	"type": "sea serpent",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "95231062"
  },
  "01328": {
	"card_name": "Abyss Warrior",
	"attribute": "water",
	"level": 4,
	"atk": 1800,
	"def": 1300,
	"type": "aqua",
	"count_as": "warrior",
	"effect": [],
	"passcode": "88409165"
  },
  "01329": {
	"card_name": "Gemini Lancer",
	"attribute": "water",
	"level": 4,
	"atk": 1800,
	"def": 1400,
	"type": "sea serpent",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "piercing"
	],
	"passcode": "26254876"
  },
  "01330": {
	"card_name": "Hammer Shark",
	"attribute": "water",
	"level": 4,
	"atk": 1700,
	"def": 1500,
	"type": "fish",
	"count_as": null,
	"effect": [],
	"passcode": "17201174"
  },
  "01331": {
	"card_name": "Needle Sunfish",
	"attribute": "water",
	"level": 3,
	"atk": 1500,
	"def": 100,
	"type": "fish",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "rocket_warrior"
	],
	"passcode": "56223084"
  },
  "01332": {
	"card_name": "Piercing Moray",
	"attribute": "water",
	"level": 4,
	"atk": 1500,
	"def": 500,
	"type": "fish",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "piercing"
	],
	"passcode": "69846323"
  },
  "01333": {
	"card_name": "Yomi Ship",
	"attribute": "water",
	"level": 3,
	"atk": 800,
	"def": 1400,
	"type": "aqua",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "mutual_banish"
	],
	"passcode": "51534754"
  },
  "01334": {
	"card_name": "Atlantean Pikeman",
	"attribute": "water",
	"level": 2,
	"atk": 1400,
	"def": 0,
	"type": "sea serpent",
	"count_as": null,
	"effect": [],
	"passcode": "26976414"
  },
  "01335": {
	"card_name": "Atlantean Attack Squad",
	"attribute": "water",
	"level": 3,
	"atk": 1400,
	"def": 0,
	"type": "sea serpent",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "self_power_up",
	  "same_attribute"
	],
	"passcode": "08078366"
  },
  "01336": {
	"card_name": "Atlantean Dragoons",
	"attribute": "water",
	"level": 4,
	"atk": 1800,
	"def": 0,
	"type": "sea serpent",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "can_direct"
	],
	"passcode": "74311226"
  },
  "01337": {
	"card_name": "Atlantean Heavy Infantry",
	"attribute": "water",
	"level": 2,
	"atk": 0,
	"def": 1600,
	"type": "sea serpent",
	"count_as": null,
	"effect": [],
	"passcode": "37104630"
  },
  "01338": {
	"card_name": "Atlantean Marksman",
	"attribute": "water",
	"level": 3,
	"atk": 1400,
	"def": 0,
	"type": "sea serpent",
	"count_as": null,
	"effect": [],
	"passcode": "00706925"
  },
  "01339": {
	"card_name": "Legendary Atlantean Tridon",
	"attribute": "water",
	"level": 3,
	"atk": 1600,
	"def": 800,
	"type": "sea serpent",
	"count_as": "dragon",
	"effect": [],
	"passcode": "28754338"
  },
  "01340": {
	"card_name": "Neptabyss, the Atlantean Prince",
	"attribute": "water",
	"level": 1,
	"atk": 800,
	"def": 0,
	"type": "sea serpent",
	"count_as": "warrior",
	"effect": [
	  "on_summon",
	  "self_power_up",
	  "same_attribute"
	],
	"passcode": "21565445"
  },
  "01341": {
	"card_name": "Creeping Doom Manta",
	"attribute": "water",
	"level": 3,
	"atk": 1300,
	"def": 1200,
	"type": "fish",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "52571838"
  },
  "01342": {
	"card_name": "Flying Fish",
	"attribute": "wind",
	"level": 4,
	"atk": 800,
	"def": 500,
	"type": "fish",
	"count_as": null,
	"effect": [],
	"passcode": "31987274"
  },
  "01343": {
	"card_name": "Root Water",
	"attribute": "water",
	"level": 3,
	"atk": 900,
	"def": 800,
	"type": "fish",
	"count_as": null,
	"effect": [],
	"passcode": "39004808"
  },
  "01344": {
	"card_name": "Deep Diver",
	"attribute": "water",
	"level": 3,
	"atk": 1000,
	"def": 1000,
	"type": "aqua",
	"count_as": "machine",
	"effect": [],
	"passcode": "17559367"
  },
  "01345": {
	"card_name": "Piranha Army",
	"attribute": "water",
	"level": 2,
	"atk": 800,
	"def": 200,
	"type": "fish",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "can_direct"
	],
	"passcode": "50823978"
  },
  "01346": {
	"card_name": "Master Gig",
	"attribute": "earth",
	"level": 8,
	"atk": 2600,
	"def": 1400,
	"type": "psychic",
	"count_as": "machine",
	"effect": [],
	"passcode": "16191953"
  },
  "01347": {
	"card_name": "The Last Warrior from Another Planet",
	"attribute": "earth",
	"level": 7,
	"atk": 2350,
	"def": 2300,
	"type": "warrior",
	"count_as": "machine",
	"effect": [
	  "on_flip",
	  "destroy_card",
	  "both_sides_monsters"
	],
	"passcode": "86099788"
  },
  "01348": {
	"card_name": "Armored Axon Kicker",
	"attribute": "earth",
	"level": 6,
	"atk": 2200,
	"def": 1800,
	"type": "psychic",
	"count_as": "machine",
	"effect": [
	  "on_attack",
	  "burn",
	  "enemy_atk"
	],
	"passcode": "62742651"
  },
  "01349": {
	"card_name": "Batteryman Fuel Cell",
	"attribute": "light",
	"level": 6,
	"atk": 2100,
	"def": 0,
	"type": "thunder",
	"count_as": "machine",
	"effect": [
	  "on_summon",
	  "self_power_up",
	  400
	],
	"passcode": "74730899"
  },
  "01350": {
	"card_name": "Mutant Mindmaster",
	"attribute": "dark",
	"level": 6,
	"atk": 0,
	"def": 2500,
	"type": "spellcaster",
	"count_as": "psychic",
	"effect": [
	  "on_summon",
	  "copy_atk"
	],
	"passcode": "11508758"
  },
  "01351": {
	"card_name": "Cyber Raider",
	"attribute": "dark",
	"level": 4,
	"atk": 1400,
	"def": 1000,
	"type": "machine",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "equip_boost"
	],
	"passcode": "39978267"
  },
  "01352": {
	"card_name": "Jinzo - Jector",
	"attribute": "dark",
	"level": 4,
	"atk": 800,
	"def": 2000,
	"type": "machine",
	"count_as": "psychic",
	"effect": [
	  "on_summon",
	  "jinzo",
	  0
	],
	"passcode": "51916032"
  },
  "01353": {
	"card_name": "Reflect Bounder",
	"attribute": "light",
	"level": 4,
	"atk": 1700,
	"def": 1000,
	"type": "machine",
	"count_as": null,
	"effect": [
	  "on_defend",
	  "return_damage"
	],
	"passcode": "02851070"
  },
  "01354": {
	"card_name": "UFO Turtle",
	"attribute": "fire",
	"level": 4,
	"atk": 1400,
	"def": 1200,
	"type": "machine",
	"count_as": "turtle",
	"effect": [],
	"passcode": "60806437"
  },
  "01355": {
	"card_name": "The Illusory Gentleman",
	"attribute": "dark",
	"level": 4,
	"atk": 1500,
	"def": 1600,
	"type": "spellcaster",
	"count_as": "psychic",
	"effect": [],
	"passcode": "83764996"
  },
  "01356": {
	"card_name": "Guardian of the Throne Room",
	"attribute": "light",
	"level": 4,
	"atk": 1650,
	"def": 1600,
	"type": "machine",
	"count_as": null,
	"effect": [],
	"passcode": "47879985"
  },
  "01357": {
	"card_name": "Batteryman D",
	"attribute": "light",
	"level": 1,
	"atk": 0,
	"def": 1900,
	"type": "thunder",
	"count_as": "machine",
	"effect": [],
	"passcode": "55401221"
  },
  "01358": {
	"card_name": "Psychic Kappa",
	"attribute": "water",
	"level": 2,
	"atk": 400,
	"def": 1000,
	"type": "aqua",
	"count_as": "psychic",
	"effect": [],
	"passcode": "07892180"
  },
  "01359": {
	"card_name": "Dharma Cannon",
	"attribute": "dark",
	"level": 2,
	"atk": 900,
	"def": 500,
	"type": "machine",
	"count_as": "psychic",
	"effect": [],
	"passcode": "96967123"
  },
  "01360": {
	"card_name": "End of the World",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "ritual",
	"count_as": null,
	"effect": [
	  "ritual",
	  1361
	],
	"passcode": "08198712"
  },
  "01361": {
	"card_name": "Demise, Agent of Armageddon",
	"attribute": "dark",
	"level": 4,
	"atk": 1800,
	"def": 1000,
	"type": "fiend",
	"count_as": "zombie",
	"effect": [],
	"passcode": "86124104"
  },
  "01362": {
	"card_name": "Demise, King of Armageddon",
	"attribute": "dark",
	"level": 8,
	"atk": 2400,
	"def": 2000,
	"type": "fiend",
	"count_as": "zombie",
	"effect": [],
	"passcode": "72426662"
  },
  "01363": {
	"card_name": "Demise, Supreme King of Armageddon",
	"attribute": "dark",
	"level": 10,
	"atk": 3000,
	"def": 3000,
	"type": "fiend",
	"count_as": null,
	"effect": [],
	"passcode": "59913418"
  },
  "01364": {
	"card_name": "King of the Skull Servants",
	"attribute": "dark",
	"level": 1,
	"atk": 0,
	"def": 0,
	"type": "zombie",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "graveyard_power_up",
	  500
	],
	"passcode": "36021814"
  },
  "01365": {
	"card_name": "Ushi Oni",
	"attribute": "dark",
	"level": 6,
	"atk": 2150,
	"def": 1950,
	"type": "fiend",
	"count_as": "beast",
	"effect": [],
	"passcode": "48649353"
  },
  "01366": {
	"card_name": "Shadow Ghoul",
	"attribute": "dark",
	"level": 5,
	"atk": 1600,
	"def": 1300,
	"type": "zombie",
	"count_as": "fiend",
	"effect": [
	  "on_summon",
	  "graveyard_power_up",
	  100
	],
	"passcode": "30778711"
  },
  "01367": {
	"card_name": "The Lady in Wight",
	"attribute": "dark",
	"level": 3,
	"atk": 0,
	"def": 2200,
	"type": "zombie",
	"count_as": "female",
	"effect": [
	  "on_defend",
	  "cant_die",
	  "light"
	],
	"passcode": "40991587"
  },
  "01368": {
	"card_name": "Clown Zombie",
	"attribute": "dark",
	"level": 2,
	"atk": 1350,
	"def": 0,
	"type": "zombie",
	"count_as": "clown",
	"effect": [],
	"passcode": "92667214"
  },
  "01369": {
	"card_name": "Zombie Mammoth",
	"attribute": "earth",
	"level": 4,
	"atk": 1900,
	"def": 0,
	"type": "zombie",
	"count_as": null,
	"effect": [],
	"passcode": "43642620"
  },
  "01370": {
	"card_name": "Zanki",
	"attribute": "earth",
	"level": 5,
	"atk": 1500,
	"def": 1700,
	"type": "warrior",
	"count_as": null,
	"effect": [],
	"passcode": "30090452"
  },
  "01371": {
	"card_name": "Crawling Dragon",
	"attribute": "earth",
	"level": 5,
	"atk": 1600,
	"def": 1400,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "67494157"
  },
  "01372": {
	"card_name": "Baron of the Fiend Sword",
	"attribute": "dark",
	"level": 4,
	"atk": 1550,
	"def": 800,
	"type": "fiend",
	"count_as": null,
	"effect": [],
	"passcode": "86325596"
  },
  "01373": {
	"card_name": "Gozuki",
	"attribute": "earth",
	"level": 4,
	"atk": 1700,
	"def": 800,
	"type": "zombie",
	"count_as": "beast",
	"effect": [],
	"passcode": "52467217"
  },
  "01374": {
	"card_name": "Zombie Master",
	"attribute": "dark",
	"level": 4,
	"atk": 1800,
	"def": 0,
	"type": "zombie",
	"count_as": "spellcaster",
	"effect": [
	  "on_summon",
	  "friends_power_up",
	  200
	],
	"passcode": "17259470"
  },
  "01375": {
	"card_name": "Immortal Ruler",
	"attribute": "earth",
	"level": 4,
	"atk": 1800,
	"def": 200,
	"type": "zombie",
	"count_as": "spellcaster",
	"effect": [],
	"passcode": "32485518"
  },
  "01376": {
	"card_name": "Vampire Familiar",
	"attribute": "dark",
	"level": 1,
	"atk": 500,
	"def": 0,
	"type": "zombie",
	"count_as": "vampire",
	"effect": [],
	"passcode": "34250214"
  },
  "01377": {
	"card_name": "Chopman the Desperate Outlaw",
	"attribute": "dark",
	"level": 3,
	"atk": 1100,
	"def": 500,
	"type": "zombie",
	"count_as": null,
	"effect": [],
	"passcode": "40884383"
  },
  "01378": {
	"card_name": "Blue-Eyed Silver Zombie",
	"attribute": "dark",
	"level": 3,
	"atk": 900,
	"def": 700,
	"type": "zombie",
	"count_as": "winged beast",
	"effect": [],
	"passcode": "35282433"
  },
  "01379": {
	"card_name": "Blocker",
	"attribute": "dark",
	"level": 4,
	"atk": 850,
	"def": 1800,
	"type": "machine",
	"count_as": "plant",
	"effect": [],
	"passcode": "34743446"
  },
  "01380": {
	"card_name": "Wightbaking",
	"attribute": "dark",
	"level": 1,
	"atk": 300,
	"def": 200,
	"type": "zombie",
	"count_as": null,
	"effect": [],
	"passcode": "06128460"
  },
  "01381": {
	"card_name": "Wightprincess",
	"attribute": "light",
	"level": 3,
	"atk": 1600,
	"def": 0,
	"type": "zombie",
	"count_as": "female",
	"effect": [],
	"passcode": "90243945"
  },
  "01382": {
	"card_name": "Psi-Beast",
	"attribute": "earth",
	"level": 2,
	"atk": 700,
	"def": 500,
	"type": "psychic",
	"count_as": "beast",
	"effect": [],
	"passcode": "46291010"
  },
  "01383": {
	"card_name": "Pandaborg",
	"attribute": "water",
	"level": 4,
	"atk": 1700,
	"def": 1400,
	"type": "psychic",
	"count_as": "beast",
	"effect": [],
	"passcode": "39091951"
  },
  "01384": {
	"card_name": "Grapple Blocker",
	"attribute": "earth",
	"level": 4,
	"atk": 1200,
	"def": 2000,
	"type": "psychic",
	"count_as": "warrior",
	"effect": [],
	"passcode": "32907538"
  },
  "01385": {
	"card_name": "Space-Time Police",
	"attribute": "wind",
	"level": 5,
	"atk": 2300,
	"def": 1500,
	"type": "psychic",
	"count_as": "warrior",
	"effect": [],
	"passcode": "47126872"
  },
  "01386": {
	"card_name": "Risebell the Star Adjuster",
	"attribute": "wind",
	"level": 3,
	"atk": 800,
	"def": 800,
	"type": "psychic",
	"count_as": "spellcaster",
	"effect": [],
	"passcode": "25788011"
  },
  "01387": {
	"card_name": "Psychic Ace",
	"attribute": "dark",
	"level": 2,
	"atk": 1000,
	"def": 0,
	"type": "psychic",
	"count_as": "machine",
	"effect": [],
	"passcode": "84453939"
  },
  "01388": {
	"card_name": "Wattsychic Fighter",
	"attribute": "light",
	"level": 3,
	"atk": 1500,
	"def": 300,
	"type": "psychic",
	"count_as": "thunder",
	"effect": [],
	"passcode": "81028112"
  },
  "01389": {
	"card_name": "Telekinetic Shocker",
	"attribute": "earth",
	"level": 4,
	"atk": 1700,
	"def": 700,
	"type": "psychic",
	"count_as": "thunder",
	"effect": [],
	"passcode": "84847656"
  },
  "01390": {
	"card_name": "Psychic Snail",
	"attribute": "earth",
	"level": 4,
	"atk": 1900,
	"def": 1200,
	"type": "psychic",
	"count_as": "thunder",
	"effect": [
	  "on_attack",
	  "multiple_attacker"
	],
	"passcode": "58453942"
  },
  "01391": {
	"card_name": "Hypnosister",
	"attribute": "wind",
	"level": 4,
	"atk": 1300,
	"def": 1400,
	"type": "psychic",
	"count_as": "female",
	"effect": [],
	"passcode": "22200403"
  },
  "01392": {
	"card_name": "Power Injector",
	"attribute": "earth",
	"level": 4,
	"atk": 1300,
	"def": 1400,
	"type": "psychic",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "friends_power_up",
	  250
	],
	"passcode": "89547299"
  },
  "01393": {
	"card_name": "Overdrive Teleporter",
	"attribute": "light",
	"level": 6,
	"atk": 2100,
	"def": 1200,
	"type": "psychic",
	"count_as": null,
	"effect": [],
	"passcode": "01834753"
  },
  "01394": {
	"card_name": "Psychic Emperor",
	"attribute": "light",
	"level": 6,
	"atk": 2400,
	"def": 1000,
	"type": "psychic",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "lifepoint_up",
	  1000
	],
	"passcode": "77600660"
  },
  "01395": {
	"card_name": "The Wicked Dreadroot",
	"attribute": "dark",
	"level": 10,
	"atk": 4000,
	"def": 4000,
	"type": "fiend",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "wicked_dreadroot"
	],
	"passcode": "62180201"
  },
  "01396": {
	"card_name": "The Wicked Avatar",
	"attribute": "dark",
	"level": 10,
	"atk": 0,
	"def": 0,
	"type": "fiend",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "wicked_avatar"
	],
	"passcode": "21208154"
  },
  "01397": {
	"card_name": "The Wicked Eraser",
	"attribute": "dark",
	"level": 10,
	"atk": 0,
	"def": 0,
	"type": "fiend",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "wicked_eraser"
	],
	"passcode": "57793869"
  },
  "01398": {
	"card_name": "Beast Machine King Barbaros Ur",
	"attribute": "earth",
	"level": 8,
	"atk": 3800,
	"def": 1200,
	"type": "beast-warrior",
	"count_as": "machine",
	"effect": [
	  "on_defend",
	  "no_damage"
	],
	"passcode": "19028307"
  },
  "01399": {
	"card_name": "Beast King Barbaros",
	"attribute": "earth",
	"level": 8,
	"atk": 3000,
	"def": 1200,
	"type": "beast-warrior",
	"count_as": null,
	"effect": [],
	"passcode": "78651105"
  },
  "01400": {
	"card_name": "Van'Dalgyon the Dark Dragon Lord",
	"attribute": "dark",
	"level": 8,
	"atk": 2800,
	"def": 2500,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "24857466"
  },
  "01401": {
	"card_name": "Tualatin",
	"attribute": "light",
	"level": 8,
	"atk": 2800,
	"def": 2500,
	"type": "fairy",
	"count_as": null,
	"effect": [],
	"passcode": "27769400"
  },
  "01402": {
	"card_name": "Gorz the Emissary of Darkness",
	"attribute": "dark",
	"level": 7,
	"atk": 2700,
	"def": 2500,
	"type": "fiend",
	"count_as": "warrior",
	"effect": [
	  "on_defend",
	  "return_damage"
	],
	"passcode": "44330098"
  },
  "01403": {
	"card_name": "Voltanis the Adjudicator",
	"attribute": "light",
	"level": 8,
	"atk": 2800,
	"def": 1400,
	"type": "fairy",
	"count_as": null,
	"effect": [],
	"passcode": "20951752"
  },
  "01404": {
	"card_name": "Dark Voltanis",
	"attribute": "dark",
	"level": 8,
	"atk": 2800,
	"def": 1400,
	"type": "fairy",
	"count_as": null,
	"effect": [],
	"passcode": "65282484"
  },
  "01405": {
	"card_name": "Angel O7",
	"attribute": "light",
	"level": 7,
	"atk": 2500,
	"def": 1500,
	"type": "fairy",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "anti_flip"
	],
	"passcode": "56784842"
  },
  "01406": {
	"card_name": "Alector, Sovereign of Birds",
	"attribute": "wind",
	"level": 6,
	"atk": 2400,
	"def": 2000,
	"type": "winged beast",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "anti_flip"
	],
	"passcode": "17573739"
  },
  "01407": {
	"card_name": "Gaap the Divine Soldier",
	"attribute": "dark",
	"level": 6,
	"atk": 2200,
	"def": 2000,
	"type": "fiend",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "stop_defense"
	],
	"passcode": "37955049"
  },
  "01408": {
	"card_name": "Leraje the God of Archery",
	"attribute": "dark",
	"level": 4,
	"atk": 1800,
	"def": 1600,
	"type": "fiend",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "graveyard_power_up",
	  100
	],
	"passcode": "49922726"
  },
  "01409": {
	"card_name": "Angel O1",
	"attribute": "light",
	"level": 1,
	"atk": 200,
	"def": 300,
	"type": "fairy",
	"count_as": null,
	"effect": [],
	"passcode": "82243738"
  },
  "01410": {
	"card_name": "Cassimolar",
	"attribute": "dark",
	"level": 3,
	"atk": 1000,
	"def": 1200,
	"type": "fiend",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "burn",
	  "enemy_atk"
	],
	"passcode": "12527118"
  },
  "01411": {
	"card_name": "Hourglass of Life",
	"attribute": "light",
	"level": 2,
	"atk": 700,
	"def": 600,
	"type": "fairy",
	"count_as": null,
	"effect": [],
	"passcode": "08783685"
  },
  "01412": {
	"card_name": "Machine Lord Ur",
	"attribute": "earth",
	"level": 4,
	"atk": 1600,
	"def": 1500,
	"type": "machine",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "multiple_attacker"
	],
	"passcode": "96938777"
  },
  "01413": {
	"card_name": "Votis",
	"attribute": "dark",
	"level": 4,
	"atk": 1700,
	"def": 1900,
	"type": "fiend",
	"count_as": "reptile",
	"effect": [],
	"passcode": "75311421"
  },
  "01414": {
	"card_name": "Hardened Armed Dragon",
	"attribute": "earth",
	"level": 4,
	"atk": 1500,
	"def": 800,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "68473226"
  },
  "01415": {
	"card_name": "Goddess of Sweet Revenge",
	"attribute": "light",
	"level": 5,
	"atk": 1800,
	"def": 2000,
	"type": "fairy",
	"count_as": "female",
	"effect": [],
	"passcode": "72589042"
  },
  "01416": {
	"card_name": "Lancer Dragonute",
	"attribute": "dark",
	"level": 4,
	"atk": 1500,
	"def": 1800,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "piercing"
	],
	"passcode": "11125718"
  },
  "01417": {
	"card_name": "Dark Red Enchanter",
	"attribute": "dark",
	"level": 6,
	"atk": 1700,
	"def": 2200,
	"type": "spellcaster",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "self_power_up",
	  "spelltrap_count"
	],
	"passcode": "45462639"
  },
  "01418": {
	"card_name": "Gate Guardian of Thunder and Wind",
	"attribute": "light",
	"level": 9,
	"atk": 2500,
	"def": 2000,
	"type": "thunder",
	"count_as": null,
	"effect": [],
	"passcode": "34904525"
  },
  "01419": {
	"card_name": "Gate Guardian of Water and Thunder",
	"attribute": "water",
	"level": 9,
	"atk": 2550,
	"def": 2300,
	"type": "aqua",
	"count_as": null,
	"effect": [],
	"passcode": "97783338"
  },
  "01420": {
	"card_name": "Gate Guardian of Wind and Water",
	"attribute": "wind",
	"level": 9,
	"atk": 2450,
	"def": 2300,
	"type": "spellcaster",
	"count_as": null,
	"effect": [],
	"passcode": "61398234"
  },
  "01421": {
	"card_name": "Goblin Elite Attack Force",
	"attribute": "earth",
	"level": 4,
	"atk": 2200,
	"def": 1500,
	"type": "fiend",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "change_position"
	],
	"passcode": "85306040"
  },
  "01422": {
	"card_name": "Insect Knight",
	"attribute": "earth",
	"level": 4,
	"atk": 1900,
	"def": 1500,
	"type": "insect",
	"count_as": "warrior",
	"effect": [],
	"passcode": "35052053"
  },
  "01423": {
	"card_name": "Bowganian",
	"attribute": "dark",
	"level": 3,
	"atk": 1300,
	"def": 1000,
	"type": "machine",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "burn",
	  600
	],
	"passcode": "52090844"
  },
  "01424": {
	"card_name": "Chiron the Mage",
	"attribute": "earth",
	"level": 4,
	"atk": 1800,
	"def": 1000,
	"type": "beast-warrior",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "16956455"
  },
  "01425": {
	"card_name": "Battle Footballer",
	"attribute": "fire",
	"level": 4,
	"atk": 1000,
	"def": 2100,
	"type": "machine",
	"count_as": null,
	"effect": [],
	"passcode": "48094997"
  },
  "01426": {
	"card_name": "Searchlightman",
	"attribute": "light",
	"level": 3,
	"atk": 1000,
	"def": 1000,
	"type": "machine",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "anti_flip"
	],
	"passcode": "67646312"
  },
  "01427": {
	"card_name": "Giant Mech-Soldier",
	"attribute": "earth",
	"level": 6,
	"atk": 1750,
	"def": 1900,
	"type": "machine",
	"count_as": null,
	"effect": [],
	"passcode": "72299832"
  },
  "01428": {
	"card_name": "The Trojan Horse",
	"attribute": "earth",
	"level": 4,
	"atk": 1600,
	"def": 1200,
	"type": "beast",
	"count_as": null,
	"effect": [],
	"passcode": "38479725"
  },
  "01429": {
	"card_name": "A-to-Z Dragon Buster Cannon",
	"attribute": "light",
	"level": 10,
	"atk": 4000,
	"def": 4000,
	"type": "machine",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "65172015"
  },
  "01430": {
	"card_name": "ABC-Dragon Buster",
	"attribute": "light",
	"level": 8,
	"atk": 3000,
	"def": 2800,
	"type": "machine",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "01561110"
  },
  "01431": {
	"card_name": "Burning Dragon",
	"attribute": "fire",
	"level": 8,
	"atk": 2500,
	"def": 2100,
	"type": "dragon",
	"count_as": "pyro",
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "all_enemy_spelltraps"
	],
	"passcode": "20230320"
  },
  "01432": {
	"card_name": "Legendary Fiend",
	"attribute": "dark",
	"level": 6,
	"atk": 1500,
	"def": 1800,
	"type": "fiend",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "get_power",
	  700
	],
	"passcode": "99747800"
  },
  "01433": {
	"card_name": "Castle Gate",
	"attribute": "earth",
	"level": 6,
	"atk": 0,
	"def": 2400,
	"type": "rock",
	"count_as": null,
	"effect": [
	  "on_defend",
	  "cant_die",
	  "wind"
	],
	"passcode": "36931229"
  },
  "01434": {
	"card_name": "A-Assault Core",
	"attribute": "light",
	"level": 4,
	"atk": 1900,
	"def": 200,
	"type": "machine",
	"count_as": null,
	"effect": [],
	"passcode": "30012506"
  },
  "01435": {
	"card_name": "B-Buster Drake",
	"attribute": "light",
	"level": 4,
	"atk": 1500,
	"def": 1800,
	"type": "machine",
	"count_as": null,
	"effect": [],
	"passcode": "77411244"
  },
  "01436": {
	"card_name": "C-Crush Wyvern",
	"attribute": "light",
	"level": 4,
	"atk": 1200,
	"def": 2000,
	"type": "machine",
	"count_as": null,
	"effect": [],
	"passcode": "03405259"
  },
  "01437": {
	"card_name": "Armed Dragon, the Armored Dragon",
	"attribute": "wind",
	"level": 4,
	"atk": 1900,
	"def": 1400,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "75220074"
  },
  "01438": {
	"card_name": "Wish Dragon",
	"attribute": "light",
	"level": 2,
	"atk": 700,
	"def": 100,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "64583600"
  },
  "01439": {
	"card_name": "Soul Tiger",
	"attribute": "earth",
	"level": 4,
	"atk": 0,
	"def": 2000,
	"type": "beast",
	"count_as": null,
	"effect": [],
	"passcode": "15734813"
  },
  "01440": {
	"card_name": "Decayed Commander",
	"attribute": "earth",
	"level": 4,
	"atk": 1000,
	"def": 1500,
	"type": "zombie",
	"count_as": "warrior",
	"effect": [
	  "on_attack",
	  "mill",
	  1
	],
	"passcode": "10209545"
  },
  "01441": {
	"card_name": "Zombie Tiger",
	"attribute": "earth",
	"level": 3,
	"atk": 1400,
	"def": 1600,
	"type": "zombie",
	"count_as": "beast",
	"effect": [
	  "on_attack",
	  "mill",
	  2
	],
	"passcode": "47693640"
  },
  "01442": {
	"card_name": "Pandemonium Watchbear",
	"attribute": "dark",
	"level": 4,
	"atk": 1300,
	"def": 1800,
	"type": "beast",
	"count_as": "fiend",
	"effect": [],
	"passcode": "75375465"
  },
  "01443": {
	"card_name": "Disc Fighter",
	"attribute": "earth",
	"level": 4,
	"atk": 1000,
	"def": 1000,
	"type": "warrior",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "mutual_banish"
	],
	"passcode": "19612721"
  },
  "01444": {
	"card_name": "Catnipped Kitty",
	"attribute": "earth",
	"level": 2,
	"atk": 0,
	"def": 500,
	"type": "beast",
	"count_as": null,
	"effect": [
	  "on_defend",
	  "cant_die",
	  "wind"
	],
	"passcode": "96501677"
  },
  "01445": {
	"card_name": "The Tyrant Neptune",
	"attribute": "water",
	"level": 10,
	"atk": 0,
	"def": 0,
	"type": "reptile",
	"count_as": "dinosaur",
	"effect": [
	  "on_summon",
	  "get_atk_from_field",
	  "sum"
	],
	"passcode": "88071625"
  },
  "01446": {
	"card_name": "Imperion Magnum the Superconductive Battlebot",
	"attribute": "earth",
	"level": 10,
	"atk": 4000,
	"def": 4000,
	"type": "rock",
	"count_as": "machine",
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "all_enemy_spelltraps"
	],
	"passcode": "04628897"
  },
  "01447": {
	"card_name": "Berserkion the Electromagna Warrior",
	"attribute": "earth",
	"level": 8,
	"atk": 3000,
	"def": 2800,
	"type": "rock",
	"count_as": "machine",
	"effect": [],
	"passcode": "42901635"
  },
  "01448": {
	"card_name": "Daidara-Bocchi",
	"attribute": "earth",
	"level": 10,
	"atk": 2900,
	"def": 2500,
	"type": "zombie",
	"count_as": "fiend",
	"effect": [
	  "on_summon",
	  "self_power_up",
	  200
	],
	"passcode": "69133798"
  },
  "01449": {
	"card_name": "Red Ogre",
	"attribute": "earth",
	"level": 7,
	"atk": 2800,
	"def": 2100,
	"type": "zombie",
	"count_as": "fiend",
	"effect": [],
	"passcode": "68722455"
  },
  "01450": {
	"card_name": "Diamond Head Dragon",
	"attribute": "light",
	"level": 8,
	"atk": 0,
	"def": 2800,
	"type": "dragon",
	"count_as": "rock",
	"effect": [
	  "on_summon",
	  "self_power_up",
	  1000
	],
	"passcode": "16519319"
  },
  "01451": {
	"card_name": "The Blazing Mars",
	"attribute": "fire",
	"level": 8,
	"atk": 2600,
	"def": 2200,
	"type": "pyro",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "burn",
	  500
	],
	"passcode": "15033525"
  },
  "01452": {
	"card_name": "Frost and Flame Dragon",
	"attribute": "water",
	"level": 6,
	"atk": 2300,
	"def": 2000,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "55589254"
  },
  "01453": {
	"card_name": "Nine-Tailed Fox",
	"attribute": "fire",
	"level": 6,
	"atk": 2200,
	"def": 2000,
	"type": "zombie",
	"count_as": "beast",
	"effect": [
	  "on_attack",
	  "piercing"
	],
	"passcode": "27198001"
  },
  "01454": {
	"card_name": "Goka, the Pyre of Malice",
	"attribute": "fire",
	"level": 6,
	"atk": 2200,
	"def": 1900,
	"type": "zombie",
	"count_as": "pyro",
	"effect": [
	  "on_summon",
	  "self_power_up",
	  "same_attribute"
	],
	"passcode": "23116808"
  },
  "01455": {
	"card_name": "Kasha",
	"attribute": "earth",
	"level": 8,
	"atk": 0,
	"def": 1000,
	"type": "zombie",
	"count_as": "pyro",
	"effect": [
	  "on_summon",
	  "monster_count_boost",
	  1000
	],
	"passcode": "52512994"
  },
  "01456": {
	"card_name": "Litmus Doom Swordsman",
	"attribute": "dark",
	"level": 8,
	"atk": 0,
	"def": 0,
	"type": "warrior",
	"count_as": null,
	"effect": [
	  "on_defend",
	  "cant_die",
	  "light"
	],
	"passcode": "72566043"
  },
  "01457": {
	"card_name": "Litmus Doom Ritual",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "ritual",
	"count_as": null,
	"effect": [
	  "ritual",
	  1456
	],
	"passcode": "08955148"
  },
  "01458": {
	"card_name": "Carboneddon",
	"attribute": "earth",
	"level": 3,
	"atk": 800,
	"def": 600,
	"type": "dinosaur",
	"count_as": "rock",
	"effect": [],
	"passcode": "15981690"
  },
  "01459": {
	"card_name": "Golden Homunculus",
	"attribute": "light",
	"level": 6,
	"atk": 1500,
	"def": 1500,
	"type": "warrior",
	"count_as": "rock",
	"effect": [
	  "on_summon",
	  "graveyard_power_up",
	  100
	],
	"passcode": "27408609"
  },
  "01460": {
	"card_name": "Mathematician",
	"attribute": "earth",
	"level": 3,
	"atk": 1500,
	"def": 500,
	"type": "spellcaster",
	"count_as": null,
	"effect": [],
	"passcode": "41386308"
  },
  "01461": {
	"card_name": "The Calculator",
	"attribute": "light",
	"level": 2,
	"atk": 0,
	"def": 0,
	"type": "thunder",
	"count_as": "machine",
	"effect": [
	  "on_summon",
	  "get_atk_from_field",
	  "level"
	],
	"passcode": "51196174"
  },
  "01462": {
	"card_name": "Delta the Magnet Warrior",
	"attribute": "earth",
	"level": 4,
	"atk": 1600,
	"def": 1400,
	"type": "rock",
	"count_as": "machine",
	"effect": [],
	"passcode": "12262393"
  },
  "01463": {
	"card_name": "Epsilon the Magnet Warrior",
	"attribute": "earth",
	"level": 4,
	"atk": 1300,
	"def": 1500,
	"type": "rock",
	"count_as": "machine",
	"effect": [],
	"passcode": "52566270"
  },
  "01464": {
	"card_name": "Solar Flare Dragon",
	"attribute": "fire",
	"level": 4,
	"atk": 1500,
	"def": 1000,
	"type": "pyro",
	"count_as": "dragon",
	"effect": [
	  "on_attack",
	  "burn",
	  500
	],
	"passcode": "45985838"
  },
  "01465": {
	"card_name": "Labradorite Dragon",
	"attribute": "dark",
	"level": 6,
	"atk": 0,
	"def": 2400,
	"type": "dragon",
	"count_as": "rock",
	"effect": [],
	"passcode": "62514770"
  },
  "01466": {
	"card_name": "Crow Tengu",
	"attribute": "earth",
	"level": 4,
	"atk": 1400,
	"def": 1200,
	"type": "zombie",
	"count_as": "winged beast",
	"effect": [],
	"passcode": "64806765"
  },
  "01467": {
	"card_name": "Mezuki",
	"attribute": "earth",
	"level": 4,
	"atk": 1700,
	"def": 800,
	"type": "zombie",
	"count_as": "beast",
	"effect": [],
	"passcode": "92826944"
  },
  "01468": {
	"card_name": "Onmoraki",
	"attribute": "earth",
	"level": 4,
	"atk": 1200,
	"def": 1000,
	"type": "zombie",
	"count_as": "winged beast",
	"effect": [],
	"passcode": "95990456"
  },
  "01469": {
	"card_name": "Shutendoji",
	"attribute": "earth",
	"level": 4,
	"atk": 1500,
	"def": 800,
	"type": "zombie",
	"count_as": null,
	"effect": [],
	"passcode": "65422840"
  },
  "01470": {
	"card_name": "Samurai Skull",
	"attribute": "dark",
	"level": 4,
	"atk": 1700,
	"def": 0,
	"type": "zombie",
	"count_as": "warrior",
	"effect": [],
	"passcode": "68989981"
  },
  "01471": {
	"card_name": "Rigorous Reaver",
	"attribute": "fire",
	"level": 3,
	"atk": 1600,
	"def": 100,
	"type": "plant",
	"count_as": "pyro",
	"effect": [
	  "on_flip",
	  "mill",
	  1
	],
	"passcode": "39180960"
  },
  "01472": {
	"card_name": "Barrier Statue of the Drought",
	"attribute": "earth",
	"level": 4,
	"atk": 1000,
	"def": 1000,
	"type": "rock",
	"count_as": null,
	"effect": [],
	"passcode": "19740112"
  },
  "01473": {
	"card_name": "Abaki",
	"attribute": "fire",
	"level": 4,
	"atk": 1700,
	"def": 1000,
	"type": "fiend",
	"count_as": "pyro",
	"effect": [
	  "on_attack",
	  "burn",
	  500
	],
	"passcode": "12694768"
  },
  "01474": {
	"card_name": "Meteor Rush - Monochroid",
	"attribute": "earth",
	"level": 10,
	"atk": 0,
	"def": 0,
	"type": "machine",
	"count_as": "roid",
	"effect": [
	  "on_summon",
	  "monster_count_boost",
	  1000
	],
	"passcode": "99748883"
  },
  "01475": {
	"card_name": "Super-Electromagnetic Voltech Dragon",
	"attribute": "light",
	"level": 5,
	"atk": 2400,
	"def": 1000,
	"type": "thunder",
	"count_as": "dragon",
	"effect": [
	  "on_attack",
	  "piercing"
	],
	"passcode": "20529766"
  },
  "01476": {
	"card_name": "Thunder Nyan Nyan",
	"attribute": "light",
	"level": 4,
	"atk": 1900,
	"def": 800,
	"type": "thunder",
	"count_as": "female",
	"effect": [],
	"passcode": "70797118"
  },
  "01477": {
	"card_name": "Decoyroid",
	"attribute": "wind",
	"level": 2,
	"atk": 300,
	"def": 500,
	"type": "machine",
	"count_as": "roid",
	"effect": [],
	"passcode": "25034083"
  },
  "01478": {
	"card_name": "Cosmo Brain",
	"attribute": "dark",
	"level": 7,
	"atk": 1500,
	"def": 2450,
	"type": "spellcaster",
	"count_as": "female",
	"effect": [
	  "on_summon",
	  "get_atk_from_field",
	  "level"
	],
	"passcode": "85679527"
  },
  "01479": {
	"card_name": "Illusion Ice Sculpture",
	"attribute": "light",
	"level": 1,
	"atk": 0,
	"def": 0,
	"type": "rock",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "copy_atk"
	],
	"passcode": "49654355"
  },
  "01480": {
	"card_name": "Kelbek",
	"attribute": "earth",
	"level": 4,
	"atk": 1500,
	"def": 1800,
	"type": "fairy",
	"count_as": null,
	"effect": [],
	"passcode": "54878498"
  },
  "01481": {
	"card_name": "Mudora",
	"attribute": "earth",
	"level": 4,
	"atk": 1500,
	"def": 1800,
	"type": "fairy",
	"count_as": "warrior",
	"effect": [
	  "on_summon",
	  "self_power_up",
	  200
	],
	"passcode": "82108372"
  },
  "01482": {
	"card_name": "Crystal Beast Rainbow Dragon",
	"attribute": "light",
	"level": 8,
	"atk": 3000,
	"def": 0,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "monster_count_boost",
	  100
	],
	"passcode": "36795102"
  },
  "01483": {
	"card_name": "Queen Butterfly Danaus",
	"attribute": "wind",
	"level": 8,
	"atk": 2800,
	"def": 1900,
	"type": "insect",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "anti_flip"
	],
	"passcode": "13302026"
  },
  "01484": {
	"card_name": "Crystal Keeper",
	"attribute": "fire",
	"level": 4,
	"atk": 1500,
	"def": 1800,
	"type": "warrior",
	"count_as": "crystal",
	"effect": [
	  "on_summon",
	  "count_as_power_up",
	  300
	],
	"passcode": "14469229"
  },
  "01485": {
	"card_name": "Crystal Master",
	"attribute": "dark",
	"level": 3,
	"atk": 1300,
	"def": 1000,
	"type": "spellcaster",
	"count_as": "crystal",
	"effect": [
	  "on_summon",
	  "count_as_power_up",
	  100
	],
	"passcode": "87475570"
  },
  "01486": {
	"card_name": "Crystal Release",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "equip",
	"count_as": null,
	"effect": [
	  "atk_up",
	  800,
	  "crystal"
	],
	"passcode": "10004783"
  },
  "01487": {
	"card_name": "Counter Gem",
	"attribute": "trap",
	"level": null,
	"atk": null,
	"def": null,
	"type": "trap",
	"count_as": null,
	"effect": [
	  "crystal_spam"
	],
	"passcode": "11136371"
  },
  "01488": {
	"card_name": "Rose Papillon",
	"attribute": "wind",
	"level": 3,
	"atk": 1400,
	"def": 800,
	"type": "insect",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "can_direct"
	],
	"passcode": "14002332"
  },
  "01489": {
	"card_name": "Cyber Eternity Dragon",
	"attribute": "light",
	"level": 10,
	"atk": 2800,
	"def": 4000,
	"type": "machine",
	"count_as": "cyber",
	"effect": [
	  "on_attack",
	  "anti_flip"
	],
	"passcode": "82315403"
  },
  "01490": {
	"card_name": "Red-Eyes Flare Metal Dragon",
	"attribute": "dark",
	"level": 7,
	"atk": 2800,
	"def": 2400,
	"type": "dragon",
	"count_as": "machine",
	"effect": [
	  "on_attack",
	  "burn",
	  2800
	],
	"passcode": "44405066"
  },
  "01491": {
	"card_name": "Red-Eyes Zombie Dragon Lord",
	"attribute": "dark",
	"level": 10,
	"atk": 2800,
	"def": 2400,
	"type": "zombie",
	"count_as": "dragon",
	"effect": [
	  "on_summon",
	  "graveyard_power_up",
	  200
	],
	"passcode": "38192988"
  },
  "01492": {
	"card_name": "Red-Eyes Zombie Necro Dragon",
	"attribute": "dark",
	"level": 7,
	"atk": 2400,
	"def": 2000,
	"type": "zombie",
	"count_as": "dragon",
	"effect": [
	  "on_summon",
	  "graveyard_power_up",
	  100
	],
	"passcode": "28240337"
  },
  "01493": {
	"card_name": "Troposphere",
	"attribute": "wind",
	"level": 6,
	"atk": 2400,
	"def": 2000,
	"type": "winged beast",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "72144675"
  },
  "01494": {
	"card_name": "Indomitable Fighter Lei Lei",
	"attribute": "earth",
	"level": 4,
	"atk": 2300,
	"def": 0,
	"type": "beast-warrior",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "change_position"
	],
	"passcode": "84173492"
  },
  "01495": {
	"card_name": "The Atmosphere",
	"attribute": "wind",
	"level": 8,
	"atk": 1000,
	"def": 800,
	"type": "winged beast",
	"count_as": "dragon",
	"effect": [
	  "on_summon",
	  "copy_atk"
	],
	"passcode": "14466224"
  },
  "01496": {
	"card_name": "Black Dragon's Chick",
	"attribute": "dark",
	"level": 1,
	"atk": 800,
	"def": 500,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "36262024"
  },
  "01497": {
	"card_name": "Black Metal Dragon",
	"attribute": "dark",
	"level": 1,
	"atk": 600,
	"def": 600,
	"type": "dragon",
	"count_as": "machine",
	"effect": [
	  "on_summon",
	  "friends_power_up",
	  100
	],
	"passcode": "93969023"
  },
  "01498": {
	"card_name": "Transforming Sphere",
	"attribute": "wind",
	"level": 3,
	"atk": 100,
	"def": 100,
	"type": "winged beast",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "copy_atk"
	],
	"passcode": "66094973"
  },
  "01499": {
	"card_name": "Battlestorm",
	"attribute": "dark",
	"level": 4,
	"atk": 1700,
	"def": 1000,
	"type": "winged beast",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "self_power_up",
	  100
	],
	"passcode": "69695704"
  },
  "01500": {
	"card_name": "Hunter Dragon",
	"attribute": "dark",
	"level": 3,
	"atk": 1700,
	"def": 100,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "96005454"
  },
  "01501": {
	"card_name": "Mirage Dragon",
	"attribute": "light",
	"level": 4,
	"atk": 1600,
	"def": 600,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "15960641"
  },
  "01502": {
	"card_name": "Pitch-Black Warwolf",
	"attribute": "dark",
	"level": 4,
	"atk": 1600,
	"def": 600,
	"type": "beast-warrior",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "88975532"
  },
  "01503": {
	"card_name": "Destiny HERO - Dogma",
	"attribute": "dark",
	"level": 8,
	"atk": 3400,
	"def": 2400,
	"type": "warrior",
	"count_as": "d-hero",
	"effect": [
	  "on_summon",
	  "halve_opp_LP"
	],
	"passcode": "17132130"
  },
  "01504": {
	"card_name": "Destiny End Dragoon",
	"attribute": "dark",
	"level": 10,
	"atk": 3000,
	"def": 3000,
	"type": "warrior",
	"count_as": "d-hero",
	"effect": [
	  "on_attack",
	  "burn",
	  "enemy_atk"
	],
	"passcode": "76263644"
  },
  "01505": {
	"card_name": "Destiny HERO - Dusktopia",
	"attribute": "dark",
	"level": 10,
	"atk": 3000,
	"def": 3000,
	"type": "warrior",
	"count_as": "d-hero",
	"effect": [
	  "on_defend",
	  "cant_die",
	  "light"
	],
	"passcode": "93657021"
  },
  "01506": {
	"card_name": "Destiny HERO - Dominance",
	"attribute": "dark",
	"level": 10,
	"atk": 2900,
	"def": 2600,
	"type": "warrior",
	"count_as": "d-hero",
	"effect": [
	  "on_attack",
	  "mill",
	  3
	],
	"passcode": "69394324"
  },
  "01507": {
	"card_name": "Destiny HERO - Dystopia",
	"attribute": "dark",
	"level": 8,
	"atk": 2800,
	"def": 2400,
	"type": "warrior",
	"count_as": "d-hero",
	"effect": [],
	"passcode": "90579153"
  },
  "01508": {
	"card_name": "Destiny HERO - Destroyer Phoenix Enforcer",
	"attribute": "dark",
	"level": 8,
	"atk": 2500,
	"def": 2100,
	"type": "warrior",
	"count_as": "d-hero",
	"effect": [
	  "on_summon",
	  "debuff_for_graveyard",
	  200
	],
	"passcode": "60461804"
  },
  "01509": {
	"card_name": "Destiny HERO - Plasma",
	"attribute": "dark",
	"level": 8,
	"atk": 1900,
	"def": 600,
	"type": "warrior",
	"count_as": "d-hero",
	"effect": [
	  "on_summon",
	  "accept_all_equips"
	],
	"passcode": "83965310"
  },
  "01510": {
	"card_name": "Vision HERO Adoration",
	"attribute": "dark",
	"level": 8,
	"atk": 2800,
	"def": 2100,
	"type": "warrior",
	"count_as": "v-hero",
	"effect": [
	  "on_summon",
	  "friends_power_up",
	  300
	],
	"passcode": "45170821"
  },
  "01511": {
	"card_name": "Vision HERO Witch Raider",
	"attribute": "dark",
	"level": 8,
	"atk": 2700,
	"def": 1900,
	"type": "warrior",
	"count_as": "v-hero",
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "all_enemy_spelltraps"
	],
	"passcode": "82697428"
  },
  "01512": {
	"card_name": "The Grand Jupiter",
	"attribute": "dark",
	"level": 8,
	"atk": 2500,
	"def": 2000,
	"type": "warrior",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "accept_all_equips"
	],
	"passcode": "16255173"
  },
  "01513": {
	"card_name": "Vision HERO Trinity",
	"attribute": "dark",
	"level": 8,
	"atk": 2500,
	"def": 2000,
	"type": "warrior",
	"count_as": "v-hero",
	"effect": [
	  "on_attack",
	  "multiple_attacker"
	],
	"passcode": "46759931"
  },
  "01514": {
	"card_name": "Destiny HERO - Dangerous",
	"attribute": "dark",
	"level": 6,
	"atk": 2000,
	"def": 2600,
	"type": "warrior",
	"count_as": "d-hero",
	"effect": [
	  "on_summon",
	  "friends_power_up",
	  200
	],
	"passcode": "30757127"
  },
  "01515": {
	"card_name": "Destiny HERO - Dasher",
	"attribute": "dark",
	"level": 6,
	"atk": 2100,
	"def": 1000,
	"type": "warrior",
	"count_as": "d-hero",
	"effect": [
	  "on_attack",
	  "change_position"
	],
	"passcode": "81866673"
  },
  "01516": {
	"card_name": "Destiny HERO - Defender",
	"attribute": "dark",
	"level": 4,
	"atk": 100,
	"def": 2700,
	"type": "warrior",
	"count_as": "d-hero",
	"effect": [],
	"passcode": "54749427"
  },
  "01517": {
	"card_name": "Destiny HERO - Dreadmaster",
	"attribute": "dark",
	"level": 8,
	"atk": 0,
	"def": 0,
	"type": "warrior",
	"count_as": "d-hero",
	"effect": [
	  "on_summon",
	  "get_atk_from_field",
	  "sum"
	],
	"passcode": "40591390"
  },
  "01518": {
	"card_name": "Destiny HERO - Dynatag",
	"attribute": "dark",
	"level": 5,
	"atk": 1000,
	"def": 1000,
	"type": "warrior",
	"count_as": "d-hero",
	"effect": [
	  "on_summon",
	  "honest"
	],
	"passcode": "37780349"
  },
  "01519": {
	"card_name": "Destiny HERO - Blade Master",
	"attribute": "dark",
	"level": 3,
	"atk": 300,
	"def": 600,
	"type": "warrior",
	"count_as": "d-hero",
	"effect": [
	  "on_summon",
	  "count_as_power_up",
	  800
	],
	"passcode": "55461064"
  },
  "01520": {
	"card_name": "Destiny HERO - Celestial",
	"attribute": "dark",
	"level": 4,
	"atk": 1600,
	"def": 1400,
	"type": "warrior",
	"count_as": "d-hero",
	"effect": [
	  "on_attack",
	  "burn",
	  500
	],
	"passcode": "63362460"
  },
  "01521": {
	"card_name": "Destiny HERO - Decider",
	"attribute": "dark",
	"level": 4,
	"atk": 1600,
	"def": 1000,
	"type": "warrior",
	"count_as": "d-hero",
	"effect": [
	  "on_defend",
	  "no_damage"
	],
	"passcode": "64184058"
  },
  "01522": {
	"card_name": "Destiny HERO - Denier",
	"attribute": "dark",
	"level": 3,
	"atk": 1100,
	"def": 600,
	"type": "warrior",
	"count_as": "d-hero",
	"effect": [],
	"passcode": "16605586"
  },
  "01523": {
	"card_name": "Destiny HERO - Diamond Dude",
	"attribute": "dark",
	"level": 4,
	"atk": 1400,
	"def": 600,
	"type": "warrior",
	"count_as": "d-hero",
	"effect": [],
	"passcode": "13093792"
  },
  "01524": {
	"card_name": "Destiny HERO - Double Dude",
	"attribute": "dark",
	"level": 6,
	"atk": 1000,
	"def": 1000,
	"type": "warrior",
	"count_as": "d-hero",
	"effect": [
	  "on_attack",
	  "multiple_attacker"
	],
	"passcode": "28355718"
  },
  "01525": {
	"card_name": "Destiny HERO - Drawhand",
	"attribute": "dark",
	"level": 4,
	"atk": 1600,
	"def": 800,
	"type": "warrior",
	"count_as": "d-hero",
	"effect": [],
	"passcode": "48150362"
  },
  "01526": {
	"card_name": "Destiny HERO - Drilldark",
	"attribute": "dark",
	"level": 4,
	"atk": 1600,
	"def": 1200,
	"type": "warrior",
	"count_as": "d-hero",
	"effect": [
	  "on_attack",
	  "piercing"
	],
	"passcode": "91691605"
  },
  "01527": {
	"card_name": "Destiny HERO - Dunker",
	"attribute": "dark",
	"level": 4,
	"atk": 1200,
	"def": 1700,
	"type": "warrior",
	"count_as": "d-hero",
	"effect": [
	  "on_attack",
	  "burn",
	  500
	],
	"passcode": "93431862"
  },
  "01528": {
	"card_name": "Destiny HERO - Malicious",
	"attribute": "dark",
	"level": 6,
	"atk": 800,
	"def": 800,
	"type": "warrior",
	"count_as": "d-hero",
	"effect": [],
	"passcode": "09411399"
  },
  "01529": {
	"card_name": "Destiny HERO - Disk Commander",
	"attribute": "dark",
	"level": 1,
	"atk": 300,
	"def": 300,
	"type": "warrior",
	"count_as": "d-hero",
	"effect": [],
	"passcode": "56570271"
  },
  "01530": {
	"card_name": "Destiny HERO - Doom Lord",
	"attribute": "dark",
	"level": 3,
	"atk": 600,
	"def": 800,
	"type": "warrior",
	"count_as": "d-hero",
	"effect": [],
	"passcode": "41613948"
  },
  "01531": {
	"card_name": "Destiny HERO - Dread Servant",
	"attribute": "dark",
	"level": 3,
	"atk": 400,
	"def": 700,
	"type": "warrior",
	"count_as": "d-hero",
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "36625827"
  },
  "01532": {
	"card_name": "Destiny HERO - Captain Tenacious",
	"attribute": "dark",
	"level": 3,
	"atk": 800,
	"def": 800,
	"type": "warrior",
	"count_as": "d-hero",
	"effect": [],
	"passcode": "77608643"
  },
  "01533": {
	"card_name": "Destiny HERO - Dark Angel",
	"attribute": "dark",
	"level": 1,
	"atk": 0,
	"def": 0,
	"type": "warrior",
	"count_as": "d-hero",
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "26964762"
  },
  "01534": {
	"card_name": "Destiny HERO - Departed",
	"attribute": "dark",
	"level": 2,
	"atk": 1000,
	"def": 0,
	"type": "warrior",
	"count_as": "d-hero",
	"effect": [
	  "on_defend",
	  "cant_die",
	  "light"
	],
	"passcode": "39829561"
  },
  "01535": {
	"card_name": "Destiny HERO - Dreamer",
	"attribute": "dark",
	"level": 1,
	"atk": 0,
	"def": 600,
	"type": "warrior",
	"count_as": "d-hero",
	"effect": [
	  "on_defend",
	  "cant_die",
	  "light"
	],
	"passcode": "66262416"
  },
  "01536": {
	"card_name": "Destiny HERO - Fear Monger",
	"attribute": "dark",
	"level": 4,
	"atk": 1000,
	"def": 1000,
	"type": "warrior",
	"count_as": "d-hero",
	"effect": [],
	"passcode": "80744121"
  },
  "01537": {
	"card_name": "D Cubed",
	"attribute": "dark",
	"level": 1,
	"atk": 0,
	"def": 0,
	"type": "machine",
	"count_as": "v-hero",
	"effect": [],
	"passcode": "99357565"
  },
  "01538": {
	"card_name": "Vision HERO Faris",
	"attribute": "dark",
	"level": 5,
	"atk": 1600,
	"def": 1800,
	"type": "warrior",
	"count_as": "v-hero",
	"effect": [],
	"passcode": "18094166"
  },
  "01539": {
	"card_name": "Vision HERO Gravito",
	"attribute": "dark",
	"level": 4,
	"atk": 500,
	"def": 2000,
	"type": "warrior",
	"count_as": "v-hero",
	"effect": [],
	"passcode": "54185227"
  },
  "01540": {
	"card_name": "Vision HERO Increase",
	"attribute": "dark",
	"level": 3,
	"atk": 900,
	"def": 1100,
	"type": "warrior",
	"count_as": "v-hero",
	"effect": [
	  "on_defend",
	  "no_damage"
	],
	"passcode": "22865492"
  },
  "01541": {
	"card_name": "Vision HERO Minimum Ray",
	"attribute": "dark",
	"level": 3,
	"atk": 1200,
	"def": 700,
	"type": "warrior",
	"count_as": "v-hero",
	"effect": [
	  "on_defend",
	  "no_damage"
	],
	"passcode": "61320914"
  },
  "01542": {
	"card_name": "Vision HERO Multiply Guy",
	"attribute": "dark",
	"level": 3,
	"atk": 800,
	"def": 700,
	"type": "warrior",
	"count_as": "v-hero",
	"effect": [
	  "on_summon",
	  "friends_power_up",
	  200
	],
	"passcode": "96693371"
  },
  "01543": {
	"card_name": "Vision HERO Poisoner",
	"attribute": "dark",
	"level": 3,
	"atk": 900,
	"def": 700,
	"type": "warrior",
	"count_as": "v-hero",
	"effect": [
	  "on_defend",
	  "debuff",
	  500
	],
	"passcode": "83414006"
  },
  "01544": {
	"card_name": "Vision HERO Vyon",
	"attribute": "dark",
	"level": 4,
	"atk": 1000,
	"def": 1200,
	"type": "warrior",
	"count_as": "v-hero",
	"effect": [],
	"passcode": "27780618"
  },
  "01545": {
	"card_name": "Mystical Shine Ball",
	"attribute": "light",
	"level": 2,
	"atk": 500,
	"def": 500,
	"type": "fairy",
	"count_as": null,
	"effect": [],
	"passcode": "39552864"
  },
  "01546": {
	"card_name": "Sealmaster Meisei",
	"attribute": "dark",
	"level": 3,
	"atk": 1100,
	"def": 900,
	"type": "spellcaster",
	"count_as": null,
	"effect": [],
	"passcode": "02468169"
  },
  "01547": {
	"card_name": "The Agent of Wisdom - Mercury",
	"attribute": "light",
	"level": 4,
	"atk": 0,
	"def": 1700,
	"type": "fairy",
	"count_as": "winged beast",
	"effect": [],
	"passcode": "38730226"
  },
  "01548": {
	"card_name": "Phantom Magician",
	"attribute": "dark",
	"level": 3,
	"atk": 600,
	"def": 700,
	"type": "spellcaster",
	"count_as": null,
	"effect": [],
	"passcode": "24103628"
  },
  "01549": {
	"card_name": "Dark Horus",
	"attribute": "dark",
	"level": 8,
	"atk": 3000,
	"def": 1800,
	"type": "dragon",
	"count_as": "winged beast",
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "66214679"
  },
  "01550": {
	"card_name": "The Supremacy Sun",
	"attribute": "dark",
	"level": 10,
	"atk": 3000,
	"def": 3000,
	"type": "fiend",
	"count_as": null,
	"effect": [
	  "on_defend",
	  "cant_die",
	  "light"
	],
	"passcode": "51402908"
  },
  "01551": {
	"card_name": "Clear Vice Dragon",
	"attribute": "dark",
	"level": 8,
	"atk": 0,
	"def": 0,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "clear_vice"
	],
	"passcode": "97811903"
  },
  "01552": {
	"card_name": "The Despair Uranus",
	"attribute": "light",
	"level": 8,
	"atk": 2900,
	"def": 2300,
	"type": "rock",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "white_horned"
	],
	"passcode": "32588805"
  },
  "01553": {
	"card_name": "Dark Nephthys",
	"attribute": "dark",
	"level": 8,
	"atk": 2400,
	"def": 1600,
	"type": "winged beast",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "38107923"
  },
  "01554": {
	"card_name": "The Dark Creator",
	"attribute": "dark",
	"level": 8,
	"atk": 2300,
	"def": 3000,
	"type": "thunder",
	"count_as": null,
	"effect": [],
	"passcode": "92719314"
  },
  "01555": {
	"card_name": "Dark General Freed",
	"attribute": "dark",
	"level": 5,
	"atk": 2300,
	"def": 1700,
	"type": "warrior",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "70676581"
  },
  "01556": {
	"card_name": "Darknight Parshath",
	"attribute": "dark",
	"level": 5,
	"atk": 1900,
	"def": 1400,
	"type": "fairy",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "get_power",
	  100
	],
	"passcode": "76925842"
  },
  "01557": {
	"card_name": "Genro Ryu-Ge Hakva",
	"attribute": "wind",
	"level": 10,
	"atk": 3000,
	"def": 1500,
	"type": "wyrm",
	"count_as": null,
	"effect": [],
	"passcode": "56499179"
  },
  "01558": {
	"card_name": "Lady Labrynth of the Silver Castle",
	"attribute": "dark",
	"level": 8,
	"atk": 3000,
	"def": 2900,
	"type": "fiend",
	"count_as": null,
	"effect": [
		"on_attack",
		"ignore_spelltrap"
	],
	"passcode": "81497285"
  },
  "01559": {
	"card_name": "Lovely Labrynth of the Silver Castle",
	"attribute": "dark",
	"level": 8,
	"atk": 2900,
	"def": 1900,
	"type": "fiend",
	"count_as": null,
	"effect": [
		"on_attack",
		"anti_flip"
	],
	"passcode": "02347656"
  },
  "01560": {
	"card_name": "Diabellstar the Black Witch",
	"attribute": "dark",
	"level": 8,
	"atk": 2500,
	"def": 2000,
	"type": "spellcaster",
	"count_as": null,
	"effect": [],
	"passcode": "72270339"
  },
  "01561": {
	"card_name": "Horus the Black Flame Deity",
	"attribute": "fire",
	"level": 8,
	"atk": 3000,
	"def": 1800,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "99307040"
  },
  "01562": {
	"card_name": "Vanquish Soul Caesar Valius",
	"attribute": "earth",
	"level": 8,
	"atk": 3000,
	"def": 1500,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "91073013"
  },
  "01563": {
	"card_name": "Guardian Chimera",
	"attribute": "dark",
	"level": 9,
	"atk": 3300,
	"def": 3300,
	"type": "beast",
	"count_as": null,
	"effect": [],
	"passcode": "11321089"
  },
  "01564": {
	"card_name": "Tearlaments Rulkallos",
	"attribute": "water",
	"level": 8,
	"atk": 3000,
	"def": 2500,
	"type": "aqua",
	"count_as": null,
	"effect": [
	  "on_defend",
	  "cant_die",
	  "fire"
	],
	"passcode": "84330567"
  },
  "01565": {
	"card_name": "Gaia Prominence, the Fierce Force",
	"attribute": "fire",
	"level": 11,
	"atk": 3500,
	"def": 3100,
	"type": "pyro",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "all_enemy_spelltraps"
	],
	"passcode": "95095116"
  },
  "01566": {
	"card_name": "Drytron Meteonis DA Draconids",
	"attribute": "light",
	"level": 12,
	"atk": 5000,
	"def": 5000,
	"type": "machine",
	"count_as": "ritual",
	"effect": [],
	"passcode": "56863746"
  },
  "01567": {
	"card_name": "Raidraptor - Rising Rebellion Falcon",
	"attribute": "dark",
	"level": 12,
	"atk": 4000,
	"def": 3500,
	"type": "winged beast",
	"count_as": "xyz",
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "71222868"
  },
  "01568": {
	"card_name": "Mementotlan-Horned Dragon",
	"attribute": "dark",
	"level": 8,
	"atk": 2850,
	"def": 2350,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "55272555"
  },
  "01569": {
	"card_name": "Mementotlan Angwitch",
	"attribute": "dark",
	"level": 3,
	"atk": 800,
	"def": 1000,
	"type": "spellcaster",
	"count_as": null,
	"effect": [],
	"passcode": "54550967"
  },
  "01570": {
	"card_name": "Saint Azamina",
	"attribute": "dark",
	"level": 10,
	"atk": 0,
	"def": 4000,
	"type": "illusion",
	"count_as": null,
	"effect": [],
	"passcode": "85065943"
  },
  "01571": {
	"card_name": "Veda Kalanta",
	"attribute": "dark",
	"level": 8,
	"atk": 2500,
	"def": 2100,
	"type": "warrior",
	"count_as": null,
	"effect": [],
	"passcode": "27015862"
  },
  "01572": {
	"card_name": "Crystal Clear Wing Over Synchro Dragon",
	"attribute": "wind",
	"level": 12,
	"atk": 3500,
	"def": 3000,
	"type": "dragon",
	"count_as": "synchro",
	"effect": [],
	"passcode": "84343351"
  },
  "01573": {
	"card_name": "Galaxy-Eyes Afterglow Dragon",
	"attribute": "light",
	"level": 8,
	"atk": 3000,
	"def": 2500,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "attribute_booster",
	  "part1",
	  "light"
	],
	"passcode": "62968263"
  },
  "01574": {
	"card_name": "Despian Luluwalilith",
	"attribute": "light",
	"level": 12,
	"atk": 2500,
	"def": 2500,
	"type": "spellcaster",
	"count_as": "synchro",
	"effect": [
	  "on_summon",
	  "friends_power_up",
	  500
	],
	"passcode": "53971455"
  },
  "01575": {
	"card_name": "Tri-Brigade Arms Bucephalus II",
	"attribute": "dark",
	"level": 0,
	"atk": 3500,
	"def": 0,
	"type": "winged beast",
	"count_as": "link",
	"effect": [
		"on_summon",
		"ignore_effects"
	],
	"passcode": "10019086"
  },
  "01576": {
	"card_name": "Dinomorphia Kentregina",
	"attribute": "dark",
	"level": 6,
	"atk": 4000,
	"def": 0,
	"type": "dinosaur",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "ignore_effects"
	],
	"passcode": "48832775"
  },
  "01577": {
	"card_name": "Beelzeus of the Diabolic Dragons",
	"attribute": "dark",
	"level": 10,
	"atk": 4000,
	"def": 4000,
	"type": "dragon",
	"count_as": "synchro",
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "08763963"
  },
  "01578": {
	"card_name": "GranSolfachord Coolia",
	"attribute": "light",
	"level": 0,
	"atk": 2700,
	"def": 0,
	"type": "fairy",
	"count_as": "link",
	"effect": [
	  "on_summon",
	  "attribute_booster",
	  "light",
	  500
	],
	"passcode": "84521924"
  },
  "01579": {
	"card_name": "The Winged Dragon of Ra",
	"attribute": "divine",
	"level": 10,
	"atk": 5000,
	"def": 5000,
	"type": "divine-beast",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "ignore_effects_gods",
	  "ignore_spelltrap"
	],
	"overframe_effect" : [
		["on_summon", "ignore_effects_gods", "ignore_spelltrap"],
		["on_attack", "piercing"]
	],
	"passcode": "52614555"
  },
  "01580": {
	"card_name": "Golden Allure Queen",
	"attribute": "dark",
	"level": 0,
	"atk": 2500,
	"def": 0,
	"type": "spellcaster",
	"count_as": "link",
	"effect": [
	  "on_summon",
	  "attribute_booster",
	  "dark",
	  500
	],
	"passcode": "95937545"
  },
  "01581": {
	"card_name": "Abominable Unchained Soul",
	"attribute": "dark",
	"level": 8,
	"atk": 3000,
	"def": 1500,
	"type": "fiend",
	"count_as": null,
	"effect": [],
	"passcode": "01966438"
  },
  "01582": {
	"card_name": "Full Armored Dark Knight Lancer",
	"attribute": "water",
	"level": 7,
	"atk": 2800,
	"def": 1500,
	"type": "aqua",
	"count_as": "xyz",
	"effect": [
	  "on_summon",
	  "attribute_booster",
	  "dark",
	  500
	],
	"passcode": "67630394"
  },
  "01583": {
	"card_name": "Rciela, Sinister Soul of the White Forest",
	"attribute": "light",
	"level": 6,
	"atk": 2000,
	"def": 1500,
	"type": "spellcaster",
	"count_as": "synchro",
	"effect": [
	  "on_summon",
	  "friends_power_up",
	  500
	],
	"passcode": "77313225"
  },
  "01584": {
	"card_name": "Dark Magician the Magician of Black Magic",
	"attribute": "dark",
	"level": 7,
	"atk": 2500,
	"def": 2100,
	"type": "spellcaster",
	"count_as": null,
	"effect": [],
	"passcode": "00342673"
  },
  "01585": {
	"card_name": "Swordsoul Sinister Sovereign - Qixing Longyuan",
	"attribute": "fire",
	"level": 10,
	"atk": 2900,
	"def": 2300,
	"type": "wyrm",
	"count_as": "synchro",
	"effect": [
	  "on_attack",
	  "burn",
	  1200
	],
	"passcode": "47710198"
  },
  "01586": {
	"card_name": "Unchained Soul of Shyama",
	"attribute": "water",
	"level": 6,
	"atk": 2000,
	"def": 1500,
	"type": "fiend",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "88554436"
  },
  "01587": {
	"card_name": "Firewall Dragon Singularity",
	"attribute": "dark",
	"level": 0,
	"atk": 3500,
	"def": 0,
	"type": "cyberse",
	"count_as": "link",
	"effect": [
	  "on_summon",
	  "graveyard_power_up",
	  100
	],
	"passcode": "21637210"
  },
  "01588": {
	"card_name": "Number C107: Neo Galaxy-Eyes Tachyon Dragon",
	"attribute": "light",
	"level": 9,
	"atk": 4500,
	"def": 3000,
	"type": "dragon",
	"count_as": "xyz",
	"effect": [
	  "on_summon",
	  "ignore_effects_gods",
	  "ignore_spelltrap"
	],
	"passcode": "68396121"
  },
  "01589": {
	"card_name": "Kairo Ryu-Ge Emva",
	"attribute": "water",
	"level": 10,
	"atk": 3000,
	"def": 2000,
	"type": "sea serpent",
	"count_as": null,
	"effect": [],
	"passcode": "20904475"
  },
  "01590": {
	"card_name": "Firewall Dragon Darkfluid - Neo Tempest Terahertz",
	"attribute": "dark",
	"level": 0,
	"atk": 3000,
	"def": 0,
	"type": "cyberse",
	"count_as": "link",
	"effect": [
	  "on_summon",
	  "graveyard_power_up",
	  100
	],
	"passcode": "64211118"
  },
  "01591": {
	"card_name": "Mannadium Trisukta",
	"attribute": "light",
	"level": 6,
	"atk": 2300,
	"def": 1300,
	"type": "fairy",
	"count_as": "synchro",
	"effect": [],
	"passcode": "21368273"
  },
  "01592": {
	"card_name": "Guiding Quem, the Virtuous",
	"attribute": "light",
	"level": 4,
	"atk": 1500,
	"def": 1500,
	"type": "spellcaster",
	"count_as": null,
	"effect": [],
	"passcode": "45883110"
  },
  "01593": {
	"card_name": "Galaxy-Eyes Tachyon Primal",
	"attribute": "light",
	"level": 8,
	"atk": 3000,
	"def": 2500,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "45710945"
  },
  "01594": {
	"card_name": "Ame no Murakumo no Mitsurugi",
	"attribute": "dark",
	"level": 8,
	"atk": 3200,
	"def": 800,
	"type": "reptile",
	"count_as": "ritual",
	"effect": [],
	"passcode": "19899073"
  },
  "01595": {
	"card_name": "Mementomictlan Tecuhtlica - Creation King",
	"attribute": "earth",
	"level": 9,
	"atk": 3000,
	"def": 2000,
	"type": "illusion",
	"count_as": null,
	"effect": [],
	"passcode": "14529511"
  },
  "01596": {
	"card_name": "Wandering Titan of Tartarus",
	"attribute": "earth",
	"level": 9,
	"atk": 2600,
	"def": 0,
	"type": "zombie",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "graveyard_power_up",
	  100
	],
	"passcode": "43363035"
  },
  "01597": {
	"card_name": "CXyz Gimmick Puppet Fanatix Machinix",
	"attribute": "dark",
	"level": 9,
	"atk": 3100,
	"def": 1500,
	"type": "machine",
	"count_as": "xyz",
	"effect": [
	  "on_attack",
	  "burn",
	  900
	],
	"passcode": "03685372"
  },
  "01598": {
	"card_name": "Mighty Dino King Rex",
	"attribute": "earth",
	"level": 9,
	"atk": 3200,
	"def": 1200,
	"type": "dinosaur",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "multiple_attacker"
	],
	"passcode": "81743801"
  },
  "01599": {
	"card_name": "Cosmic Tree Irmistil",
	"attribute": "earth",
	"level": 0,
	"atk": 2000,
	"def": 0,
	"type": "plant",
	"count_as": "link",
	"effect": [],
	"passcode": "74139959"
  },
  "01600": {
	"card_name": "Galaxy-Eyes Cipher Dragon",
	"attribute": "light",
	"level": 8,
	"atk": 3000,
	"def": 2500,
	"type": "dragon",
	"count_as": "xyz",
	"effect": [],
	"passcode": "18963306"
  },
  "01601": {
	"card_name": "Apollousa, Bow of the Goddess",
	"attribute": "wind",
	"level": 0,
	"atk": 0,
	"def": 0,
	"type": "fairy",
	"count_as": "link",
	"effect": [
	  "on_summon",
	  "graveyard_power_up",
	  250
	],
	"passcode": "04280258"
  },
  "01602": {
	"card_name": "Veidos the Eruption Dragon of Extinction",
	"attribute": "dark",
	"level": 9,
	"atk": 2800,
	"def": 1500,
	"type": "pyro",
	"count_as": null,
	"effect": [],
	"passcode": "78783557"
  },
  "01603": {
	"card_name": "Azure-Eyes Silver Dragon",
	"attribute": "light",
	"level": 9,
	"atk": 2500,
	"def": 3000,
	"type": "dragon",
	"count_as": "synchro",
	"effect": [],
	"passcode": "40908371"
  },
  "01604": {
	"card_name": "Slifer the Sky Dragon",
	"attribute": "divine",
	"level": 10,
	"atk": 0,
	"def": 0,
	"type": "divine-beast",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "graveyard_power_up",
	  1000
	],
	"overframe_effect": [
		["on_summon", "graveyard_power_up", 1000],
		["on_attack", "ignore_spelltrap"]
	],
	"passcode": "56315645"
  },
  "01605": {
	"card_name": "Saffira, Dragon Queen of the Voiceless Voice",
	"attribute": "light",
	"level": 10,
	"atk": 2500,
	"def": 2400,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "friends_power_up",
	  500
	],
	"passcode": "51296484"
  },
  "01606": {
	"card_name": "Laevatein, Generaider Boss of Shadows",
	"attribute": "fire",
	"level": 9,
	"atk": 2500,
	"def": 2500,
	"type": "fairy",
	"count_as": "xyz",
	"effect": [],
	"passcode": "74615388"
  },
  "01607": {
	"card_name": "Magicians of Bonds and Unity",
	"attribute": "light",
	"level": 8,
	"atk": 2500,
	"def": 2500,
	"type": "spellcaster",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "graveyard_power_up",
	  100
	],
	"passcode": "15845914"
  },
  "01608": {
	"card_name": "Protecting Spirit Loagaeth",
	"attribute": "light",
	"level": 7,
	"atk": 2400,
	"def": 2100,
	"type": "fairy",
	"count_as": null,
	"effect": [],
	"passcode": "84339249"
  },
  "01609": {
	"card_name": "Varar, Vaalmonican Concord",
	"attribute": "water",
	"level": 0,
	"atk": 3000,
	"def": 0,
	"type": "spellcaster",
	"count_as": "link",
	"effect": [],
	"passcode": "01340142"
  },
  "01610": {
	"card_name": "Dogmatika Alba Zoa",
	"attribute": "light",
	"level": 12,
	"atk": 4000,
	"def": 4000,
	"type": "spellcaster",
	"count_as": "ritual",
	"effect": [
	  "on_summon",
	  "ignore_effects"
	],
	"passcode": "51522296"
  },
  "01611": {
	"card_name": "Kashtira Arise-Heart",
	"attribute": "dark",
	"level": 7,
	"atk": 3000,
	"def": 3000,
	"type": "machine",
	"count_as": "xyz",
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "48626373"
  },
  "01612": {
	"card_name": "Ragnaraika Chain Coils",
	"attribute": "fire",
	"level": 0,
	"atk": 2900,
	"def": 0,
	"type": "reptile",
	"count_as": "link",
	"effect": [
	  "on_summon",
	  "attribute_booster",
	  "fire",
	  500
	],
	"passcode": "06908161"
  },
  "01613": {
	"card_name": "Gandora-G the Dragon of Destruction",
	"attribute": "dark",
	"level": 8,
	"atk": 0,
	"def": 0,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "graveyard_power_up",
	  300
	],
	"passcode": "02333466"
  },
  "01614": {
	"card_name": "Oneiros, the Dream Mirror Tormentor",
	"attribute": "dark",
	"level": 10,
	"atk": 3000,
	"def": 3000,
	"type": "fiend",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "ignore_effects"
	],
	"passcode": "37678339"
  },
  "01615": {
	"card_name": "Lacrima the Crimson Tears",
	"attribute": "light",
	"level": 4,
	"atk": 1200,
	"def": 1200,
	"type": "fiend",
	"count_as": null,
	"effect": [],
	"passcode": "28803166"
  },
  "01616": {
	"card_name": "Azamina Mu Rcielago",
	"attribute": "dark",
	"level": 6,
	"atk": 2000,
	"def": 2400,
	"type": "illusion",
	"count_as": null,
	"effect": [
		"on_summon",
		"attribute_booster",
		"dark",
		500
	],
	"passcode": "73391962"
  },
  "01617": {
	"card_name": "Azamina Moa Regina",
	"attribute": "dark",
	"level": 8,
	"atk": 3000,
	"def": 2000,
	"type": "illusion",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "46174776"
  },
  "01618": {
	"card_name": "Chimera the Illusion Beast",
	"attribute": "dark",
	"level": 8,
	"atk": 3100,
	"def": 2800,
	"type": "illusion",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "multiple_attacker"
	],
	"passcode": "38264974"
  },
  "01619": {
	"card_name": "Mannadium Prime-Heart",
	"attribute": "light",
	"level": 10,
	"atk": 3000,
	"def": 3000,
	"type": "fairy",
	"count_as": "synchro",
	"effect": [
	  "on_attack",
	  "multiple_attacker"
	],
	"passcode": "90465153"
  },
  "01620": {
	"card_name": "Darklord Desire",
	"attribute": "dark",
	"level": 10,
	"atk": 3000,
	"def": 2800,
	"type": "fairy",
	"count_as": null,
	"effect": [
		"on_summon",
		"atk_on_field_down"
	],
	"passcode": "55690251"
  },
  "01621": {
	"card_name": "Ragnaraika Mantis Monk",
	"attribute": "wind",
	"level": 0,
	"atk": 2300,
	"def": 0,
	"type": "insect",
	"count_as": "link",
	"effect": [],
	"passcode": "70514456"
  },
  "01622": {
	"card_name": "Transcendosaurus Exaraptor",
	"attribute": "dark",
	"level": 0,
	"atk": 3000,
	"def": 0,
	"type": "dinosaur",
	"count_as": "link",
	"effect": [
	  "on_defend",
	  "cant_die",
	  "light"
	],
	"passcode": "56818742"
  },
  "01623": {
	"card_name": "Beargram, Shelled Emperor of the Forest Crown",
	"attribute": "earth",
	"level": 9,
	"atk": 3400,
	"def": 2800,
	"type": "insect",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "27134209"
  },
  "01624": {
	"card_name": "Nephilabyss, the Ogdoadic Overlord",
	"attribute": "dark",
	"level": 10,
	"atk": 2200,
	"def": 3100,
	"type": "reptile",
	"count_as": null,
	"effect": [],
	"passcode": "46518210"
  },
  "01625": {
	"card_name": "Supreme King Z-ARC - Synchro Universe",
	"attribute": "dark",
	"level": 12,
	"atk": 4000,
	"def": 4000,
	"type": "dragon",
	"count_as": "synchro",
	"effect": [
	  "on_summon",
	  "ignore_effects"
	],
	"passcode": "48654267"
  },
  "01626": {
	"card_name": "Gizmek Orochi, the Serpentron Sky Slasher",
	"attribute": "dark",
	"level": 8,
	"atk": 2450,
	"def": 2450,
	"type": "machine",
	"count_as": null,
	"effect": [],
	"passcode": "71197066"
  },
  "01627": {
	"card_name": "Krishnerd Witch",
	"attribute": "light",
	"level": 4,
	"atk": 1800,
	"def": 700,
	"type": "spellcaster",
	"count_as": null,
	"effect": [],
	"passcode": "37006702"
  },
  "01628": {
	"card_name": "Unchained Soul of Sharvara",
	"attribute": "fire",
	"level": 6,
	"atk": 2000,
	"def": 1500,
	"type": "fiend",
	"count_as": null,
	"effect": [],
	"passcode": "41165831"
  },
  "01629": {
	"card_name": "Vicious Astraloud",
	"attribute": "dark",
	"level": 8,
	"atk": 3000,
	"def": 3000,
	"type": "fairy",
	"count_as": null,
	"effect": [
	  "on_defend",
	  "cant_die",
	  "light"
	],
	"passcode": "65815684"
  },
  "01630": {
	"card_name": "Icejade Gymir Aegirine",
	"attribute": "water",
	"level": 10,
	"atk": 3000,
	"def": 1500,
	"type": "aqua",
	"count_as": "synchro",
	"effect": [],
	"passcode": "86682165"
  },
  "01631": {
	"card_name": "Obelisk the Tormentor",
	"attribute": "divine",
	"level": 10,
	"atk": 4000,
	"def": 4000,
	"type": "divine-beast",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "ignore_effects_gods",
	  "ignore_spelltrap"
	],
	"passcode": "68435248"
  },
  "01632": {
	"card_name": "Fiendsmith's Rextremende",
	"attribute": "light",
	"level": 9,
	"atk": 3000,
	"def": 3600,
	"type": "fiend",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "ignore_effects"
	],
	"passcode": "11464648"
  },
  "01633": {
	"card_name": "Aiza the Dragoness of Deranged Devotion",
	"attribute": "fire",
	"level": 4,
	"atk": 1500,
	"def": 0,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "63378869"
  },
  "01634": {
	"card_name": "Maiden of the Millennium Moon",
	"attribute": "light",
	"level": 4,
	"atk": 1500,
	"def": 1300,
	"type": "illusion",
	"count_as": null,
	"effect": [],
	"passcode": "37552929"
  },
  "01635": {
	"card_name": "Duamutef, Blessing of Horus",
	"attribute": "water",
	"level": 8,
	"atk": 0,
	"def": 0,
	"type": "beast",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "graveyard_power_up",
	  300
	],
	"passcode": "11335209"
  },
  "01636": {
	"card_name": "Divine Dragon Titanomakhia",
	"attribute": "light",
	"level": 10,
	"atk": 3000,
	"def": 2000,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_defend",
	  "cant_die",
	  "dark"
	],
	"passcode": "32975247"
  },
  "01637": {
	"card_name": "Cosmic Quasar Dragon",
	"attribute": "light",
	"level": 12,
	"atk": 4000,
	"def": 4000,
	"type": "dragon",
	"count_as": "synchro",
	"effect": [
	  "on_summon",
	  "ignore_effects"
	],
	"passcode": "37442336"
  },
  "01638": {
	"card_name": "Embers of the Ashened",
	"attribute": "dark",
	"level": 8,
	"atk": 2900,
	"def": 2400,
	"type": "pyro",
	"count_as": null,
	"effect": [
		"on_attack",
		"multiple_attacker"
	],
	"passcode": "35035985"
  },
  "01639": {
	"card_name": "Witchcrafter Genni",
	"attribute": "wind",
	"level": 1,
	"atk": 300,
	"def": 500,
	"type": "spellcaster",
	"count_as": null,
	"effect": [],
	"passcode": "64756282"
  },
  "01640": {
	"card_name": "Witchcrafter Haine",
	"attribute": "dark",
	"level": 7,
	"atk": 2400,
	"def": 1000,
	"type": "spellcaster",
	"count_as": null,
	"effect": [],
	"passcode": "84523092"
  },
  "01641": {
	"card_name": "Witchcrafter Vice-Madame",
	"attribute": "dark",
	"level": 8,
	"atk": 2700,
	"def": 2800,
	"type": "spellcaster",
	"count_as": null,
	"effect": [],
	"overframe_effect": [
		["on_defend", "cant_die", "light"]
	],
	"passcode": "09603252"
  },
  "01642": {
	"card_name": "Scareclaw Tri-Heart",
	"attribute": "dark",
	"level": 0,
	"atk": 3000,
	"def": 0,
	"type": "warrior",
	"count_as": "link",
	"effect": [],
	"passcode": "59120809"
  },
  "01643": {
	"card_name": "The Zombie Vampire",
	"attribute": "dark",
	"level": 8,
	"atk": 3000,
	"def": 2800,
	"type": "zombie",
	"count_as": "xyz",
	"effect": [
		"on_summon",
		"ignore_effects"
	],
	"passcode": "73082255"
  },
  "01644": {
	"card_name": "Number C62: Neo Galaxy-Eyes Prime Photon Dragon",
	"attribute": "light",
	"level": 8,
	"atk": 4000,
	"def": 3000,
	"type": "dragon",
	"count_as": "xyz",
	"effect": [
		"on_attack",
		"ignore_spelltrap"
	],
	"passcode": "48348921"
  },
  "01645": {
	"card_name": "Kyoro Ryu-Ge Kaiva",
	"attribute": "earth",
	"level": 10,
	"atk": 3000,
	"def": 1200,
	"type": "dinosaur",
	"count_as": null,
	"effect": [],
	"passcode": "93509766"
  },
  "01646": {
	"card_name": "Transcendosaurus Meteorus",
	"attribute": "fire",
	"level": 12,
	"atk": 3500,
	"def": 700,
	"type": "dinosaur",
	"count_as": null,
	"effect": [],
	"passcode": "31241087"
  },
  "01647": {
	"card_name": "Red-Eyes Black Fullmetal Dragon",
	"attribute": "dark",
	"level": 8,
	"atk": 3400,
	"def": 2400,
	"type": "machine",
	"count_as": null,
	"effect": [
		"on_attack",
		"burn",
		600
	],
	"passcode": "80870883"
  },
  "01648": {
	"card_name": "Chaos Angel",
	"attribute": "dark",
	"level": 10,
	"atk": 3500,
	"def": 2800,
	"type": "fiend",
	"count_as": "synchro",
	"effect": [
		"on_summon",
		"ignore_effects"
	],
	"passcode": "22850702"
  },
  "01649": {
	"card_name": "Ohime the Manifested Mikanko",
	"attribute": "light",
	"level": 6,
	"atk": 0,
	"def": 0,
	"type": "fairy",
	"count_as": "ritual",
	"effect": [
	  "on_defend",
	  "return_damage"
	],
	"passcode": "81260679"
  },
  "01650": {
	"card_name": "Khaos Starsource Dragon",
	"attribute": "light",
	"level": 8,
	"atk": 2500,
	"def": 2500,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "72578374"
  },
  "01651": {
	"card_name": "D/D/D Deviser King Deus Machinex",
	"attribute": "dark",
	"level": 10,
	"atk": 3000,
	"def": 3000,
	"type": "fiend",
	"count_as": "xyz",
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "46593546"
  },
  "01652": {
	"card_name": "Vagnawa the Moon-Eating Dragon",
	"attribute": "dark",
	"level": 7,
	"atk": 1500,
	"def": 1500,
	"type": "dragon",
	"count_as": "synchro",
	"effect": [
	  "on_summon",
	  "graveyard_power_up",
	  100
	],
	"passcode": "09839115"
  },
  "01653": {
	"card_name": "Cosmic Blazar Dragon",
	"attribute": "wind",
	"level": 12,
	"atk": 4000,
	"def": 4000,
	"type": "dragon",
	"count_as": "synchro",
	"effect": [
	  "on_summon",
	  "ignore_effects"
	],
	"passcode": "21123811"
  },
  "01654": {
	"card_name": "Thelematech Clatis",
	"attribute": "dark",
	"level": 8,
	"atk": 3000,
	"def": 900,
	"type": "spellcaster",
	"count_as": "xyz",
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "98986900"
  },
  "01655": {
	"card_name": "Promethean Princess, Bestower of Flames",
	"attribute": "fire",
	"level": 0,
	"atk": 2700,
	"def": 0,
	"type": "fiend",
	"count_as": "link",
	"effect": [
	  "on_summon",
	  "friends_power_up",
	  300
	],
	"passcode": "02772337"
  },
  "01656": {
	"card_name": "Carnot the Eternal Machine",
	"attribute": "light",
	"level": 10,
	"atk": 3000,
	"def": 2500,
	"type": "machine",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "ignore_effects"
	],
	"passcode": "13567610"
  },
  "01657": {
	"card_name": "Primite Imperial Dragon",
	"attribute": "earth",
	"level": 6,
	"atk": 2600,
	"def": 0,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "81418467"
  },
  "01658": {
	"card_name": "Shooting Majestic Star Dragon",
	"attribute": "wind",
	"level": 11,
	"atk": 4000,
	"def": 3300,
	"type": "dragon",
	"count_as": "synchro",
	"effect": [
		"on_summon",
		"ignore_effects"
	],
	"passcode": "40939228"
  },
  "01659": {
	"card_name": "Dark Hole Dragon",
	"attribute": "dark",
	"level": 8,
	"atk": 3000,
	"def": 2000,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "72880377"
  },
  "01660": {
	"card_name": "Maliss <Q> Hearts Crypter",
	"attribute": "dark",
	"level": 0,
	"atk": 2500,
	"def": 0,
	"type": "cyberse",
	"count_as": "link",
	"effect": [
	  "on_summon",
	  "graveyard_power_up",
	  100
	],
	"passcode": "21848500"
  },
  "01661": {
	"card_name": "Maliss <Q> Red Ransom",
	"attribute": "dark",
	"level": 0,
	"atk": 2300,
	"def": 0,
	"type": "cyberse",
	"count_as": "link",
	"effect": [
	  "on_summon",
	  "friends_power_up",
	  300
	],
	"passcode": "68059897"
  },
  "01662": {
	"card_name": "Maliss <Q> White Binder",
	"attribute": "dark",
	"level": 0,
	"atk": 2300,
	"def": 0,
	"type": "cyberse",
	"count_as": "link",
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "95454996"
  },
  "01663": {
	"card_name": "Starving Venom Predapower Fusion Dragon",
	"attribute": "dark",
	"level": 10,
	"atk": 3600,
	"def": 2500,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "39915560"
  },
  "01664": {
	"card_name": "Veidos the Dragon of Endless Darkness",
	"attribute": "dark",
	"level": 10,
	"atk": 3000,
	"def": 1700,
	"type": "pyro",
	"count_as": null,
	"effect": [
		"on_summon",
		"ignore_effects"
	],
	"passcode": "08540986"
  },
  "01665": {
	"card_name": "Unchained Soul Lord of Yama",
	"attribute": "dark",
	"level": 0,
	"atk": 2000,
	"def": 0,
	"type": "fiend",
	"count_as": "link",
	"effect": [],
	"passcode": "24269961"
  },
  "01666": {
	"card_name": "Transcendosaurus Glaciasaurus",
	"attribute": "water",
	"level": 12,
	"atk": 3600,
	"def": 2700,
	"type": "dinosaur",
	"count_as": "synchro",
	"effect": [
	  "on_defend",
	  "cant_die",
	  "fire"
	],
	"passcode": "94130731"
  },
  "01667": {
	"card_name": "Teardrop the Rikka Queen",
	"attribute": "water",
	"level": 8,
	"atk": 2800,
	"def": 2800,
	"type": "plant",
	"count_as": "xyz",
	"effect": [
	  "on_summon",
	  "friends_power_up",
	  600
	],
	"passcode": "33779875"
  },
  "01668": {
	"card_name": "Tearlaments Kaleido-Heart",
	"attribute": "dark",
	"level": 9,
	"atk": 3000,
	"def": 3000,
	"type": "fiend",
	"count_as": null,
	"effect": [
	  "on_defend",
	  "cant_die",
	  "light"
	],
	"passcode": "28226490"
  },
  "01669": {
	"card_name": "Tearlaments Havnis",
	"attribute": "dark",
	"level": 3,
	"atk": 1600,
	"def": 1000,
	"type": "aqua",
	"count_as": "tearlaments",
	"effect": [],
	"passcode": "37961969"
  },
  "01670": {
	"card_name": "Tearlaments Kitkallos",
	"attribute": "dark",
	"level": 5,
	"atk": 2300,
	"def": 1200,
	"type": "aqua",
	"count_as": "tearlaments",
	"effect": [],
	"passcode": "92731385"
  },
  "01671": {
	"card_name": "Tearlaments Merrli",
	"attribute": "dark",
	"level": 2,
	"atk": 800,
	"def": 2000,
	"type": "aqua",
	"count_as": "tearlaments",
	"effect": [],
	"passcode": "74078255"
  },
  "01672": {
	"card_name": "Tearlaments Reinoheart",
	"attribute": "water",
	"level": 4,
	"atk": 1500,
	"def": 2100,
	"type": "warrior",
	"count_as": "tearlaments",
	"effect": [],
	"passcode": "73956664"
  },
  "01673": {
	"card_name": "Tearlaments Scheiren",
	"attribute": "dark",
	"level": 4,
	"atk": 1800,
	"def": 1300,
	"type": "aqua",
	"count_as": "tearlaments",
	"effect": [],
	"passcode": "00572850"
  },
  "01674": {
	"card_name": "Number 107: Galaxy-Eyes Tachyon Dragon",
	"attribute": "light",
	"level": 8,
	"atk": 3000,
	"def": 2500,
	"type": "dragon",
	"count_as": "xyz",
	"effect": [
		"on_summon",
		"ignore_effects"
	],
	"passcode": "88177324"
  },
  "01675": {
	"card_name": "Mekk-Knight Crusadia Avramax",
	"attribute": "light",
	"level": 0,
	"atk": 3000,
	"def": 0,
	"type": "cyberse",
	"count_as": "link",
	"effect": [
		"on_summon",
		"ignore_effects"
	],
	"passcode": "21887175"
  },
  "01676": {
	"card_name": "Queen Azamina",
	"attribute": "dark",
	"level": 8,
	"atk": 2500,
	"def": 2000,
	"type": "illusion",
	"count_as": null,
	"effect": [],
	"passcode": "65033975"
  },
  "01677": {
	"card_name": "Abyss Dweller",
	"attribute": "water",
	"level": 4,
	"atk": 1700,
	"def": 1400,
	"type": "sea serpent",
	"count_as": "xyz",
	"effect": [
		"on_summon",
		"attribute_booster",
		"water",
		500
	],
	"passcode": "21044178"
  },
  "01678": {
	"card_name": "Mementoal Tecuhtlica - Combined Creation",
	"attribute": "earth",
	"level": 11,
	"atk": 5000,
	"def": 5000,
	"type": "wyrm",
	"count_as": null,
	"effect": [],
	"passcode": "23288411"
  },
  "01679": {
	"card_name": "Tsumuha-Kutsunagi the Lord of Swords",
	"attribute": "wind",
	"level": 11,
	"atk": 3000,
	"def": 3000,
	"type": "warrior",
	"count_as": null,
	"effect": [],
	"passcode": "78098950"
  },
  "01680": {
	"card_name": "Diabell, Queen of the White Forest",
	"attribute": "light",
	"level": 8,
	"atk": 2500,
	"def": 2000,
	"type": "illusion",
	"count_as": "synchro",
	"effect": [
		"on_summon",
		"destroy_card",
		"random_spelltrap"
	],
	"passcode": "14307929"
  },
  "01681": {
	"card_name": "The Abyss Dragon Swordsoul",
	"attribute": "fire",
	"level": 8,
	"atk": 3000,
	"def": 2900,
	"type": "wyrm",
	"count_as": null,
	"effect": [],
	"passcode": "05141117"
  },
  "01682": {
	"card_name": "Bystial Dis Pater",
	"attribute": "dark",
	"level": 10,
	"atk": 3500,
	"def": 3500,
	"type": "dragon",
	"count_as": "synchro",
	"effect": [
		"on_summon",
		"ignore_effects"
	],
	"passcode": "27572350"
  },
  "01683": {
	"card_name": "Gigantic \"Champion\" Sargas",
	"attribute": "fire",
	"level": 8,
	"atk": 2800,
	"def": 1500,
	"type": "machine",
	"count_as": "xyz",
	"effect": [],
	"passcode": "11132674"
  },
  "01684": {
	"card_name": "Psychic End Punisher",
	"attribute": "light",
	"level": 11,
	"atk": 3500,
	"def": 3500,
	"type": "psychic",
	"count_as": "synchro",
	"effect": [
		"on_attack",
		"ignore_spelltrap"
	],
	"passcode": "60465049"
  },
  "01685": {
	"card_name": "Altergeist Adminia",
	"attribute": "dark",
	"level": 0,
	"atk": 3000,
	"def": 0,
	"type": "spellcaster",
	"count_as": "link",
	"effect": [],
	"passcode": "61470213"
  },
  "01686": {
	"card_name": "Mementotlan Dark Blade",
	"attribute": "dark",
	"level": 4,
	"atk": 1800,
	"def": 1500,
	"type": "warrior",
	"count_as": null,
	"effect": [
		"on_summon",
		"destroy_card",
		"random_spelltrap"
	],
	"passcode": "18165869"
  },
  "01687": {
	"card_name": "A Bao A Qu, the Lightless Shadow",
	"attribute": "dark",
	"level": 0,
	"atk": 2800,
	"def": 0,
	"type": "fiend",
	"count_as": "link",
	"effect": [],
	"passcode": "04731783"
  },
  "01688": {
	"card_name": "Diabolantis the Menacing Mantis",
	"attribute": "dark",
	"level": 8,
	"atk": 2500,
	"def": 2200,
	"type": "insect",
	"count_as": "synchro",
	"effect": [],
	"passcode": "24634594"
  },
  "01689": {
	"card_name": "Silvera, Wolf Tamer of the White Forest",
	"attribute": "light",
	"level": 6,
	"atk": 1900,
	"def": 2400,
	"type": "spellcaster",
	"count_as": "synchro",
	"effect": [
		"on_summon",
		"flip_enemy_down"
	],
	"passcode": "41924516"
  },
  "01690": {
	"card_name": "Evilswarm Ouroboros",
	"attribute": "dark",
	"level": 4,
	"atk": 2750,
	"def": 1950,
	"type": "dragon",
	"count_as": "xyz",
	"effect": [
		"on_summon",
		"destroy_card",
		"random_spelltrap"
	],
	"passcode": "38273745"
  },
  "01691": {
	"card_name": "Varudras, the Final Bringer of the End Times",
	"attribute": "dark",
	"level": 10,
	"atk": 3000,
	"def": 3000,
	"type": "wyrm",
	"count_as": "xyz",
	"effect": [
		"on_summon",
		"ignore_effects"
	],
	"passcode": "70636044"
  },
  "01692": {
	"card_name": "The Bystial Alba Los",
	"attribute": "light",
	"level": 12,
	"atk": 3500,
	"def": 3500,
	"type": "dragon",
	"count_as": null,
	"effect": [
		"on_summon",
		"ignore_effects"
	],
	"passcode": "69120785"
  },
  "01693": {
	"card_name": "The Bystial Lubellion",
	"attribute": "light",
	"level": 8,
	"atk": 2500,
	"def": 3000,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "32731036"
  },
  "01694": {
	"card_name": "Tistina, the Divinity that Defies Darkness",
	"attribute": "light",
	"level": 10,
	"atk": 2000,
	"def": 3000,
	"type": "aqua",
	"count_as": "xyz",
	"effect": [
		"on_summon",
		"attribute_booster",
		"light",
		500
	],
	"passcode": "87676171"
  },
  "01695": {
	"card_name": "Minerva, the Athenian Lightsworn",
	"attribute": "light",
	"level": 8,
	"atk": 2800,
	"def": 1800,
	"type": "fairy",
	"count_as": "synchro",
	"effect": [
		"on_summon",
		"ignore_effects"
	],
	"passcode": "18843291"
  },
  "01696": {
	"card_name": "Draco Berserker of the Tenyi",
	"attribute": "dark",
	"level": 8,
	"atk": 3000,
	"def": 0,
	"type": "wyrm",
	"count_as": "synchro",
	"effect": [
		"on_attack",
		"multiple_attacker"
	],
	"passcode": "05041348"
  },
  "01697": {
	"card_name": "Snake-Eyes Flamberge Dragon",
	"attribute": "fire",
	"level": 8,
	"atk": 3000,
	"def": 2500,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "48452496"
  },
  "01698": {
	"card_name": "Accel Synchro Stardust Dragon",
	"attribute": "wind",
	"level": 8,
	"atk": 2500,
	"def": 2000,
	"type": "dragon",
	"count_as": "synchro",
	"effect": [
		"on_summon",
		"ignore_effects"
	],
	"passcode": "30983281"
  },
  "01699": {
	"card_name": "Crimson Blade Dragon",
	"attribute": "dark",
	"level": 7,
	"atk": 2400,
	"def": 2600,
	"type": "dragon",
	"count_as": "synchro",
	"effect": [
		"on_summon",
		"summon_friend",
		01978
	],
	"passcode": "03294539"
  },
  "01700": {
	"card_name": "Ultimate Dragon of Pride and Soul",
	"attribute": "dark",
	"level": 12,
	"atk": 4500,
	"def": 4500,
	"type": "dragon",
	"count_as": null,
	"effect": [
		"on_summon",
		"ignore_effects_gods",
		"ignore_spelltrap"
	],
	"passcode": "03149401"
  },
  "01701": {
	"card_name": "Ragnaraika Stag Sovereign",
	"attribute": "earth",
	"level": 0,
	"atk": 3300,
	"def": 0,
	"type": "insect",
	"count_as": "link",
	"effect": [],
	"passcode": "42307760"
  },
  "01702": {
	"card_name": "Shooting Star Dragon",
	"attribute": "wind",
	"level": 10,
	"atk": 3300,
	"def": 2500,
	"type": "dragon",
	"count_as": "synchro",
	"effect": [
		"on_attack",
		"multiple_attacker"
	],
	"passcode": "24696097"
  },
  "01703": {
	"card_name": "Horus the Black Flame Dragon LV6",
	"attribute": "fire",
	"level": 6,
	"atk": 2300,
	"def": 1600,
	"type": "dragon",
	"count_as": null,
	"effect": [
		"on_attack",
		"ignore_spelltrap"
	],
	"passcode": "11224103"
  },
  "01704": {
	"card_name": "Horus the Black Flame Dragon LV8",
	"attribute": "fire",
	"level": 8,
	"atk": 3000,
	"def": 1800,
	"type": "dragon",
	"count_as": null,
	"effect": [
		"on_attack",
		"ignore_spelltrap"
	],
	"passcode": "48229808"
  },
  "01705": {
	"card_name": "Vanquish Soul Jiaolong",
	"attribute": "fire",
	"level": 5,
	"atk": 2400,
	"def": 2100,
	"type": "wyrm",
	"count_as": null,
	"effect": [
		"on_attack",
		"change_position"
	],
	"passcode": "09091064"
  },
  "01706": {
	"card_name": "Vanquish Soul Heavy Borger",
	"attribute": "dark",
	"level": 7,
	"atk": 2500,
	"def": 1500,
	"type": "machine",
	"count_as": null,
	"effect": [
		"on_attack",
		"burn",
		1000
	],
	"passcode": "92895501"
  },
  "01707": {
	"card_name": "Drytron Alpha Thuban",
	"attribute": "light",
	"level": 1,
	"atk": 2000,
	"def": 0,
	"type": "machine",
	"count_as": "drytron",
	"effect": [],
	"passcode": "97148796"
  },
  "01708": {
	"card_name": "Drytron Beta Rastaban",
	"attribute": "light",
	"level": 1,
	"atk": 2000,
	"def": 0,
	"type": "machine",
	"count_as": "drytron",
	"effect": [],
	"passcode": "33543890"
  },
  "01709": {
	"card_name": "Drytron Gamma Eltanin",
	"attribute": "light",
	"level": 1,
	"atk": 2000,
	"def": 0,
	"type": "machine",
	"count_as": "drytron",
	"effect": [],
	"passcode": "60037599"
  },
  "01710": {
	"card_name": "Drytron Delta Altais",
	"attribute": "light",
	"level": 1,
	"atk": 2000,
	"def": 0,
	"type": "machine",
	"count_as": "drytron",
	"effect": [],
	"passcode": "22420202"
  },
  "01711": {
	"card_name": "Drytron Zeta Aldhibah",
	"attribute": "light",
	"level": 1,
	"atk": 2000,
	"def": 0,
	"type": "machine",
	"count_as": "drytron",
	"effect": [],
	"passcode": "96026108"
  },
  "01712": {
	"card_name": "Drytron Nu II",
	"attribute": "light",
	"level": 1,
	"atk": 2000,
	"def": 0,
	"type": "machine",
	"count_as": "drytron",
	"effect": [],
	"passcode": "22435424"
  },
  "01713": {
	"card_name": "Drytron Meteonis Draconids",
	"attribute": "light",
	"level": 12,
	"atk": 4000,
	"def": 4000,
	"type": "machine",
	"count_as": "drytron",
	"effect": [
	  "on_summon",
	  "ignore_effects"
	],
	"passcode": "69815951"
  },
  "01714": {
	"card_name": "Dinomorphia Diplos",
	"attribute": "dark",
	"level": 4,
	"atk": 1000,
	"def": 0,
	"type": "dinosaur",
	"count_as": "dinomorphia",
	"effect": [],
	"passcode": "38628859"
  },
  "01715": {
	"card_name": "Dinomorphia Therizia",
	"attribute": "dark",
	"level": 4,
	"atk": 1500,
	"def": 0,
	"type": "dinosaur",
	"count_as": "dinomorphia",
	"effect": [],
	"passcode": "92133240"
  },
  "01716": {
	"card_name": "Dinomorphia Rexterm",
	"attribute": "dark",
	"level": 8,
	"atk": 3000,
	"def": 0,
	"type": "dinosaur",
	"count_as": "dinomorphia",
	"effect": [],
	"passcode": "92798873"
  },
  "01717": {
	"card_name": "Oneiros, the Dream Mirror Erlking",
	"attribute": "light",
	"level": 10,
	"atk": 3000,
	"def": 3000,
	"type": "fairy",
	"count_as": null,
	"effect": [],
	"passcode": "35187185"
  },
  "01718": {
	"card_name": "Phantasos, the Dream Mirror Friend",
	"attribute": "light",
	"level": 4,
	"atk": 900,
	"def": 1900,
	"type": "beast-warrior",
	"count_as": null,
	"effect": [],
	"passcode": "62393472"
  },
  "01719": {
	"card_name": "Neiroy, the Dream Mirror Disciple",
	"attribute": "light",
	"level": 3,
	"atk": 1000,
	"def": 1000,
	"type": "fairy",
	"count_as": null,
	"effect": [],
	"passcode": "18189187"
  },
  "01720": {
	"card_name": "Phantasos, the Dream Mirror Foe",
	"attribute": "dark",
	"level": 4,
	"atk": 1900,
	"def": 900,
	"type": "fairy",
	"count_as": "beast-warrior",
	"effect": [],
	"passcode": "99792080"
  },
  "01721": {
	"card_name": "Neiroy, the Dream Mirror Traitor",
	"attribute": "dark",
	"level": 3,
	"atk": 1000,
	"def": 1000,
	"type": "fiend",
	"count_as": null,
	"effect": [],
	"passcode": "90176467"
  },
  "01722": {
	"card_name": "Visas Starfrost",
	"attribute": "light",
	"level": 6,
	"atk": 2100,
	"def": 1500,
	"type": "warrior",
	"count_as": null,
	"effect": [],
	"passcode": "56099748"
  },
  "01723": {
	"card_name": "Azamina",
	"attribute": "light",
	"level": 12,
	"atk": 4000,
	"def": 4000,
	"type": "illusion",
	"count_as": null,
	"effect": [
		"on_summon",
		"atk_on_field_down"
	],
	"passcode": "17749468"
  },
  "01724": {
	"card_name": "Azamina Sol Erysichthon",
	"attribute": "dark",
	"level": 6,
	"atk": 2700,
	"def": 0,
	"type": "illusion",
	"count_as": null,
	"effect": [],
	"passcode": "09785661"
  },
  "01725": {
	"card_name": "Mokomoko",
	"attribute": "aqua",
	"level": 1,
	"atk": 300,
	"def": 300,
	"type": "illusion",
	"count_as": null,
	"effect": [],
	"passcode": "85401123"
  },
  "01726": {
	"card_name": "Artmage Power Patron",
	"attribute": "earth",
	"level": 1,
	"atk": 300,
	"def": 200,
	"type": "illusion",
	"count_as": null,
	"effect": [],
	"passcode": "23829452"
  },
  "01727": {
	"card_name": "Emissary from the House of Wax",
	"attribute": "fire",
	"level": 3,
	"atk": 800,
	"def": 1800,
	"type": "illusion",
	"count_as": null,
	"effect": [],
	"passcode": "87462901"
  },
  "01728": {
	"card_name": "Fiend Reflection of the Millennium",
	"attribute": "wind",
	"level": 4,
	"atk": 1300,
	"def": 1400,
	"type": "illusion",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "lifeup_monster_count",
	  500
	],
	"passcode": "63947968"
  },
  "01729": {
	"card_name": "Silhouhatte Rabbit",
	"attribute": "light",
	"level": 0,
	"atk": 1500,
	"def": 0,
	"type": "illusion",
	"count_as": "link",
	"effect": [],
	"passcode": "01528054"
  },
  "01730": {
	"card_name": "Blue-Eyes Toon Ultimate Dragon",
	"attribute": "light",
	"level": 12,
	"atk": 4500,
	"def": 3800,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "toon"
	],
	"passcode": "71808988"
  },
  "01731": {
	"card_name": "Nightmare Apprentice",
	"attribute": "dark",
	"level": 6,
	"atk": 2000,
	"def": 1700,
	"type": "illusion",
	"count_as": null,
	"effect": [],
	"passcode": "58143852"
  },
  "01732": {
	"card_name": "Heretical Phobos Covos",
	"attribute": "dark",
	"level": 4,
	"atk": 2100,
	"def": 1500,
	"type": "illusion",
	"count_as": "xyz",
	"effect": [],
	"passcode": "76078185"
  },
  "01733": {
	"card_name": "Darklord Eveningstar",
	"attribute": "dark",
	"level": 12,
	"atk": 3000,
	"def": 3000,
	"type": "fairy",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "ignore_effects"
	],
	"overframe_effect" : [
		["on_summon", "ignore_effects"],
		["on_summon", "keyword_power_up", "darklord" ,500]
	],
	"passcode": "10136446"
  },
  "01734": {
	"card_name": "Sakuretsu Armor",
	"attribute": "trap",
	"level": null,
	"atk": null,
	"def": null,
	"type": "trap",
	"count_as": null,
	"effect": [
	  "destroy_attacker",
	  9999
	],
	"passcode": "56120475"
  },
  "01735": {
	"card_name": "Acid Trap Hole",
	"attribute": "trap",
	"level": null,
	"atk": null,
	"def": null,
	"type": "trap",
	"count_as": null,
	"effect": [
	  "destroy_attacker",
	  9999
	],
	"passcode": "41356845"
  },
  "01736": {
	"card_name": "Dark Hole",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "spell",
	"count_as": null,
	"effect": [
	  "destroy_card",
	  "dark_hole"
	],
	"passcode": "53129443"
  },
  "01737": {
	"card_name": "Torrential Tribute",
	"attribute": "trap",
	"level": null,
	"atk": null,
	"def": null,
	"type": "trap",
	"count_as": null,
	"effect": [
	  "torrential_tribute"
	],
	"passcode": "53582587"
  },
  "01738": {
	"card_name": "Spellbinding Circle",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "spell",
	"count_as": null,
	"effect": [
	  "remove_attack",
	  700
	],
	"passcode": "18807108"
  },
  "01739": {
	"card_name": "Shadow Spell",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "spell",
	"count_as": null,
	"effect": [
	  "remove_attack2",
	  1000
	],
	"passcode": "29267084"
  },
  "01740": {
	"card_name": "Chaos Sorcerer",
	"attribute": "dark",
	"level": 6,
	"atk": 2300,
	"def": 2000,
	"type": "spellcaster",
	"count_as": null,
	"effect": [],
	"passcode": "09596126"
  },
  "01741": {
	"card_name": "Trance the Magic Swordsman",
	"attribute": "earth",
	"level": 6,
	"atk": 2600,
	"def": 200,
	"type": "spellcaster",
	"count_as": null,
	"effect": [],
	"passcode": "14214060"
  },
  "01742": {
	"card_name": "Imsety, Glory of Horus",
	"attribute": "dark",
	"level": 8,
	"atk": 3000,
	"def": 1800,
	"type": "spellcaster",
	"count_as": null,
	"effect": [],
	"passcode": "84941194"
  },
  "01743": {
	"card_name": "Quintet Magician",
	"attribute": "dark",
	"level": 12,
	"atk": 4500,
	"def": 4500,
	"type": "spellcaster",
	"count_as": null,
	"effect": [],
	"passcode": "84433295"
  },
  "01744": {
	"card_name": "Black Rose Moonlight Dragon",
	"attribute": "light",
	"level": 7,
	"atk": 2400,
	"def": 1800,
	"type": "dragon",
	"count_as": "synchro",
	"effect": [],
	"passcode": "33698022"
  },
  "01745": {
	"card_name": "Odd-Eyes Saber Dragon",
	"attribute": "light",
	"level": 7,
	"atk": 2800,
	"def": 2000,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "19221310"
  },
  "01746": {
	"card_name": "Albion the Sanctifire Dragon",
	"attribute": "light",
	"level": 8,
	"atk": 3000,
	"def": 2500,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "38811586"
  },
  "01747": {
	"card_name": "Darklord Zerato",
	"attribute": "dark",
	"level": 8,
	"atk": 2800,
	"def": 2300,
	"type": "fairy",
	"count_as": null,
	"effect": [
	  "on_flip",
	  "destroy_card",
	  "both_sides_monsters"
	],
	"passcode": "40921744"
  },
  "01748": {
	"card_name": "Colossal Fighter/Assault Mode",
	"attribute": "dark",
	"level": 10,
	"atk": 3300,
	"def": 1500,
	"type": "warrior",
	"count_as": null,
	"effect": [
		"on_summon",
		"atk_on_field_down"
	],
	"passcode": "38898779"
  },
  "01749": {
	"card_name": "Number XX: Utopic Dark Infinity",
	"attribute": "dark",
	"level": 10,
	"atk": 4000,
	"def": 4000,
	"type": "warrior",
	"count_as": "xyz",
	"effect": [],
	"passcode": "21858819"
  },
  "01750": {
	"card_name": "Infinitrack Tunneller",
	"attribute": "earth",
	"level": 5,
	"atk": 2200,
	"def": 500,
	"type": "machine",
	"count_as": null,
	"effect": [],
	"passcode": "97316367"
  },
  "01751": {
	"card_name": "Heavy Freight Train Derricrane",
	"attribute": "earth",
	"level": 10,
	"atk": 2800,
	"def": 2000,
	"type": "machine",
	"count_as": null,
	"effect": [],
	"passcode": "13647631"
  },
  "01752": {
	"card_name": "Myutant Arsenal",
	"attribute": "fire",
	"level": 8,
	"atk": 3000,
	"def": 1000,
	"type": "machine",
	"count_as": null,
	"effect": [],
	"passcode": "07574904"
  },
  "01753": {
	"card_name": "Machina Force",
	"attribute": "earth",
	"level": 10,
	"atk": 4600,
	"def": 4100,
	"type": "machine",
	"count_as": null,
	"effect": [],
	"passcode": "58054262"
  },
  "01754": {
	"card_name": "Vampire Scarlet Scourge",
	"attribute": "dark",
	"level": 6,
	"atk": 2200,
	"def": 2200,
	"type": "zombie",
	"count_as": null,
	"effect": [],
	"passcode": "79523365"
  },
  "01755": {
	"card_name": "Vampire Red Baron",
	"attribute": "dark",
	"level": 6,
	"atk": 2400,
	"def": 1000,
	"type": "zombie",
	"count_as": null,
	"effect": [],
	"passcode": "06917479"
  },
  "01756": {
	"card_name": "Eldlich the Mad Golden Lord",
	"attribute": "light",
	"level": 10,
	"atk": 3800,
	"def": 3500,
	"type": "zombie",
	"count_as": null,
	"effect": [],
	"passcode": "74889525"
  },
  "01757": {
	"card_name": "Lunalight Crimson Fox",
	"attribute": "dark",
	"level": 4,
	"atk": 1800,
	"def": 600,
	"type": "beast-warrior",
	"count_as": null,
	"effect": [],
	"passcode": "94919024"
  },
  "01758": {
	"card_name": "Lunalight Cat Dancer",
	"attribute": "dark",
	"level": 7,
	"atk": 2400,
	"def": 2000,
	"type": "beast-warrior",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "burn",
	  100
	],
	"passcode": "51777272"
  },
  "01759": {
	"card_name": "Lunalight Sabre Dancer",
	"attribute": "dark",
	"level": 9,
	"atk": 3000,
	"def": 2600,
	"type": "beast-warrior",
	"count_as": null,
	"effect": [],
	"passcode": "88753594"
  },
  "01760": {
	"card_name": "Lunalight Leo Dancer",
	"attribute": "dark",
	"level": 10,
	"atk": 3500,
	"def": 3000,
	"type": "beast-warrior",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "24550676"
  },
  "01761": {
	"card_name": "Gladiator Beast Andal",
	"attribute": "earth",
	"level": 4,
	"atk": 1900,
	"def": 1500,
	"type": "beast",
	"count_as": "beast-warrior",
	"effect": [],
	"passcode": "90582719"
  },
  "01762": {
	"card_name": "Gladiator Beast Alexander",
	"attribute": "light",
	"level": 6,
	"atk": 2400,
	"def": 600,
	"type": "beast",
	"count_as": null,
	"effect": [],
	"passcode": "42592719"
  },
  "01763": {
	"card_name": "Alpha, the Master of Beasts",
	"attribute": "earth",
	"level": 8,
	"atk": 3000,
	"def": 2500,
	"type": "beast",
	"count_as": null,
	"effect": [],
	"passcode": "73304257"
  },
  "01764": {
	"card_name": "Fenrir the Nordic Wolf",
	"attribute": "dark",
	"level": 10,
	"atk": 4000,
	"def": 4000,
	"type": "beast",
	"count_as": null,
	"effect": [],
	"passcode": "91697229"
  },
  "01765": {
	"card_name": "Raidraptor - Revolution Falcon",
	"attribute": "dark",
	"level": 6,
	"atk": 2000,
	"def": 3000,
	"type": "winged beast",
	"count_as": "xyz",
	"effect": [],
	"passcode": "81927732"
  },
  "01766": {
	"card_name": "Raidraptor - Arsenal Falcon",
	"attribute": "dark",
	"level": 7,
	"atk": 2500,
	"def": 2000,
	"type": "winged beast",
	"count_as": "xyz",
	"effect": [
	  "on_attack",
	  "multiple_attacker"
	],
	"passcode": "96157835"
  },
  "01767": {
	"card_name": "Raidraptor - Satellite Cannon Falcon",
	"attribute": "dark",
	"level": 8,
	"atk": 3000,
	"def": 2000,
	"type": "winged beast",
	"count_as": "xyz",
	"effect": [
		"on_summon",
		"atk_on_field_down"
	],
	"passcode": "23603403"
  },
  "01768": {
	"card_name": "Raidraptor - Final Fortress Falcon",
	"attribute": "dark",
	"level": 12,
	"atk": 3800,
	"def": 2800,
	"type": "winged beast",
	"count_as": "xyz",
	"effect": [],
	"passcode": "43047672"
  },
  "01769": {
	"card_name": "Magnum the Reliever",
	"attribute": "light",
	"level": 8,
	"atk": 2800,
	"def": 2000,
	"type": "fiend",
	"count_as": null,
	"effect": [],
	"passcode": "00043227"
  },
  "01770": {
	"card_name": "Diabolica the Draconique General",
	"attribute": "dark",
	"level": 8,
	"atk": 2300,
	"def": 0,
	"type": "fiend",
	"count_as": null,
	"effect": [],
	"passcode": "78077209"
  },
  "01771": {
	"card_name": "Crimson Nova the Dark Cubic Lord",
	"attribute": "dark",
	"level": 10,
	"atk": 3000,
	"def": 0,
	"type": "fiend",
	"count_as": null,
	"effect": [],
	"passcode": "30270176"
  },
  "01772": {
	"card_name": "Crimson Nova Trinity the Dark Cubic Lord",
	"attribute": "dark",
	"level": 10,
	"atk": 4500,
	"def": 3000,
	"type": "fiend",
	"count_as": null,
	"effect": [],
	"passcode": "72664875"
  },
  "01773": {
	"card_name": "Darklord Amdusc",
	"attribute": "dark",
	"level": 6,
	"atk": 1800,
	"def": 2800,
	"type": "fairy",
	"count_as": null,
	"effect": [],
	"passcode": "51728779"
  },
  "01774": {
	"card_name": "Darklord Ixchel",
	"attribute": "dark",
	"level": 10,
	"atk": 2500,
	"def": 2900,
	"type": "fairy",
	"count_as": null,
	"effect": [],
	"passcode": "52840267"
  },
  "01775": {
	"card_name": "Darklord Morningstar",
	"attribute": "dark",
	"level": 11,
	"atk": 3000,
	"def": 3000,
	"type": "fairy",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "lifepoint_up",
	  500
	],
	"passcode": "25451652"
  },
  "01776": {
	"card_name": "The First Darklord",
	"attribute": "dark",
	"level": 12,
	"atk": 4000,
	"def": 4000,
	"type": "fairy",
	"count_as": null,
	"effect": [],
	"passcode": "04167084"
  },
  "01777": {
	"card_name": "Koaki Meiru Beetle",
	"attribute": "earth",
	"level": 4,
	"atk": 1900,
	"def": 1500,
	"type": "insect",
	"count_as": null,
	"effect": [],
	"passcode": "39037517"
  },
  "01778": {
	"card_name": "Heavy Cavalry of the Indestructible Insects",
	"attribute": "earth",
	"level": 7,
	"atk": 2500,
	"def": 1800,
	"type": "insect",
	"count_as": null,
	"effect": [],
	"passcode": "50123605"
  },
  "01779": {
	"card_name": "Ultra Beetrooper Absolute Hercules",
	"attribute": "earth",
	"level": 11,
	"atk": 4000,
	"def": 4000,
	"type": "insect",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "50855622"
  },
  "01780": {
	"card_name": "Bayerock Dragon",
	"attribute": "earth",
	"level": 6,
	"atk": 2300,
	"def": 1800,
	"type": "dinosaur",
	"count_as": null,
	"effect": [],
	"passcode": "04472318"
  },
  "01781": {
	"card_name": "Dinowrestler Giga Spinosavate",
	"attribute": "earth",
	"level": 8,
	"atk": 3000,
	"def": 0,
	"type": "dinosaur",
	"count_as": "synchro",
	"effect": [],
	"passcode": "58672736"
  },
  "01782": {
	"card_name": "Transcendosaurus Gigantozowler",
	"attribute": "earth",
	"level": 12,
	"atk": 3800,
	"def": 2000,
	"type": "dinosaur",
	"count_as": null,
	"effect": [],
	"passcode": "67745632"
  },
  "01783": {
	"card_name": "Flogos, the Ogdoadic Boundless",
	"attribute": "light",
	"level": 4,
	"atk": 1800,
	"def": 1400,
	"type": "reptile",
	"count_as": null,
	"effect": [],
	"passcode": "09400127"
  },
  "01784": {
	"card_name": "King of the Feral Imps",
	"attribute": "dark",
	"level": 4,
	"atk": 2300,
	"def": 2000,
	"type": "reptile",
	"count_as": "xyz",
	"effect": [],
	"passcode": "11398059"
  },
  "01785": {
	"card_name": "Divine Serpent Apophis",
	"attribute": "earth",
	"level": 6,
	"atk": 2800,
	"def": 2600,
	"type": "reptile",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "all_enemy_spelltraps"
	],
	"passcode": "97800311"
  },
  "01786": {
	"card_name": "Liberator Eto",
	"attribute": "dark",
	"level": 8,
	"atk": 4000,
	"def": 0	,
	"type": "reptile",
	"count_as": null,
	"effect": [
	  "on_defend",
	  "cant_die",
	  "light"
	],
	"passcode": "24643913"
  },
  "01787": {
	"card_name": "Volcanic Emperor",
	"attribute": "fire",
	"level": 8,
	"atk": 3100,
	"def": 2400,
	"type": "pyro",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "burn",
	  500
	],
	"passcode": "46412900"
  },
  "01788": {
	"card_name": "Thunder King Rai-Oh",
	"attribute": "light",
	"level": 4,
	"atk": 1900,
	"def": 800,
	"type": "thunder",
	"count_as": null,
	"effect": [],
	"passcode": "71564252"
  },
  "01789": {
	"card_name": "Thunder Dragonduo",
	"attribute": "dark",
	"level": 8,
	"atk": 2800,
	"def": 0,
	"type": "thunder",
	"count_as": null,
	"effect": [],
	"passcode": "55591586"
  },
  "01790": {
	"card_name": "Thunder Dragonlord",
	"attribute": "light",
	"level": 9,
	"atk": 3000,
	"def": 2000,
	"type": "thunder",
	"count_as": null,
	"effect": [],
	"passcode": "05206415"
  },
  "01791": {
	"card_name": "Hamon, Lord of Striking Thunder",
	"attribute": "light",
	"level": 10,
	"atk": 4000,
	"def": 4000,
	"type": "thunder",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "burn",
	  1000
	],
	"passcode": "32491822"
  },
  "01792": {
	"card_name": "Megalith Phuloch",
	"attribute": "earth",
	"level": 4,
	"atk": 2000,
	"def": 300,
	"type": "rock",
	"count_as": null,
	"effect": [],
	"passcode": "08805651"
  },
  "01793": {
	"card_name": "Megalith Phaleg",
	"attribute": "earth",
	"level": 8,
	"atk": 2500,
	"def": 1200,
	"type": "rock",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "friends_power_up",
	  300
	],
	"passcode": "63233638"
  },
  "01794": {
	"card_name": "Gem-Knight Master Diamond Dispersion",
	"attribute": "earth",
	"level": 9,
	"atk": 3000,
	"def": 2600,
	"type": "rock",
	"count_as": null,
	"effect": [],
	"passcode": "25342956"
  },
  "01795": {
	"card_name": "Megalith Nortra Phulra",
	"attribute": "earth",
	"level": 12,
	"atk": 3700,
	"def": 2700,
	"type": "rock",
	"count_as": null,
	"effect": [],
	"passcode": "44293356"
  },
  "01796": {
	"card_name": "World Carrotweight Champion",
	"attribute": "dark",
	"level": 4,
	"atk": 1900,
	"def": 0,
	"type": "plant",
	"count_as": null,
	"effect": [],
	"passcode": "44928016"
  },
  "01797": {
	"card_name": "Aromage Bergamot",
	"attribute": "fire",
	"level": 6,
	"atk": 2400,
	"def": 1800,
	"type": "plant",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "piercing"
	],
	"passcode": "85967160"
  },
  "01798": {
	"card_name": "Sylvan Hermitree",
	"attribute": "fire",
	"level": 8,
	"atk": 2700,
	"def": 1800,
	"type": "plant",
	"count_as": null,
	"effect": [],
	"passcode": "25824484"
  },
  "01799": {
	"card_name": "Predaplant Triphyoverutum",
	"attribute": "dark",
	"level": 9,
	"atk": 3000,
	"def": 3000,
	"type": "plant",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "friends_power_up",
	  300
	],
	"passcode": "79864860"
  },
  "01800": {
	"card_name": "Kozmoll Dark Lady",
	"attribute": "dark",
	"level": 5,
	"atk": 2200,
	"def": 1800,
	"type": "psychic",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "lifepoint_up",
	  1000
	],
	"passcode": "12408276"
  },
  "01801": {
	"card_name": "Myutant Synthesis",
	"attribute": "dark",
	"level": 9,
	"atk": 2500,
	"def": 2000,
	"type": "psychic",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "79194594"
  },
  "01802": {
	"card_name": "Myutant Ultimus",
	"attribute": "dark",
	"level": 10,
	"atk": 3500,
	"def": 3000,
	"type": "psychic",
	"count_as": null,
	"effect": [],
	"passcode": "06182103"
  },
  "01803": {
	"card_name": "Number C69: Heraldry Crest of Horror",
	"attribute": "light",
	"level": 5,
	"atk": 4000,
	"def": 1800,
	"type": "psychic",
	"count_as": "xyz",
	"effect": [],
	"passcode": "11522979"
  },
  "01804": {
	"card_name": "Mudragon of the Swamp",
	"attribute": "water",
	"level": 4,
	"atk": 1900,
	"def": 1600,
	"type": "wyrm",
	"count_as": null,
	"effect": [],
	"passcode": "54757758"
  },
  "01805": {
	"card_name": "Darklord Gulgolet",
	"attribute": "dark",
	"level": 6,
	"atk": 2400,
	"def": 800,
	"type": "fairy",
	"count_as": null,
	"effect": [
		"on_summon",
		"summon_friend",
		01775
	],
	"passcode": "84031359"
  },
  "01806": {
	"card_name": "Darklord Asmodeus",
	"attribute": "dark",
	"level": 8,
	"atk": 3000,
	"def": 2500,
	"type": "fairy",
	"count_as": null,
	"effect": [],
	"passcode": "85771019"
  },
  "01807": {
	"card_name": "Jupiter the Power Patron of Destruction",
	"attribute": "wind",
	"level": 10,
	"atk": 3500,
	"def": 2500,
	"type": "machine",
	"count_as": "xyz",
	"effect": [
	  "on_summon",
	  "graveyard_power_up",
	  100
	],
	"passcode": "68231287"
  },
  "01808": {
	"card_name": "Dragon Master Lords",
	"attribute": "dark",
	"level": 12,
	"atk": 5000,
	"def": 5000,
	"type": "dragon",
	"count_as": "xyz",
	"effect": [
	  "on_attack",
	  "piercing"
	],
	"passcode": "58931850"
  },
  "01809": {
	"card_name": "Dragon Master Magia",
	"attribute": "light",
	"level": 12,
	"atk": 5000,
	"def": 4000,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "12381100"
  },
  "01810": {
	"card_name": "Exodia the Forbidden One",
	"attribute": "divine",
	"level": 3,
	"atk": 1000,
	"def": 1000,
	"type": "divine-beast",
	"count_as": null,
	"effect": [],
	"passcode": "33396948"
  },
  "01811": {
	"card_name": "Left Arm of the Forbidden One",
	"attribute": "divine",
	"level": 1,
	"atk": 200,
	"def": 300,
	"type": "divine-beast",
	"count_as": null,
	"effect": [],
	"passcode": "07902349"
  },
  "01812": {
	"card_name": "Left Leg of the Forbidden One",
	"attribute": "divine",
	"level": 1,
	"atk": 200,
	"def": 300,
	"type": "divine-beast",
	"count_as": null,
	"effect": [],
	"passcode": "44519536"
  },
  "01813": {
	"card_name": "Right Arm of the Forbidden One",
	"attribute": "divine",
	"level": 1,
	"atk": 200,
	"def": 300,
	"type": "divine-beast",
	"count_as": null,
	"effect": [],
	"passcode": "70903634"
  },
  "01814": {
	"card_name": "Right Leg of the Forbidden One",
	"attribute": "divine",
	"level": 1,
	"atk": 200,
	"def": 300,
	"type": "divine-beast",
	"count_as": null,
	"effect": [],
	"passcode": "08124921"
  },
  "01815": {
	"card_name": "Exxod, Master of The Guard",
	"attribute": "divine",
	"level": 8,
	"atk": 0,
	"def": 4000,
	"type": "divine-beast",
	"count_as": null,
	"effect": [
	  "on_defend",
	  "debuff",
	  1000
	],
	"passcode": "55737443"
  },
  "01816": {
	"card_name": "The Unstoppable Exodia Incarnate",
	"attribute": "divine",
	"level": 10,
	"atk": 0,
	"def": 0,
	"type": "divine-beast",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "exodia_incarnate"
	],
	"passcode": "83257480"
  },
  "01817": {
	"card_name": "Horakhty, the Creator of Light",
	"attribute": "divine",
	"level": 12,
	"atk": 0,
	"def": 0,
	"type": "divine-beast",
	"count_as": "ritual",
	"effect": [
	  "on_summon",
	  "horakhty"
	],
	"passcode": "58390217"
  },
  "01818": {
	"card_name": "Egyptian God Slime",
	"attribute": "water",
	"level": 10,
	"atk": 3000,
	"def": 3000,
	"type": "divine-beast",
	"count_as": null,
	"effect": [
	  "on_defend",
	  "cant_die",
	  "fire"
	],
	"passcode": "42166000"
  },
  "01819": {
	"card_name": "Majestic Star Dragon",
	"attribute": "wind",
	"level": 10,
	"atk": 3800,
	"def": 3000,
	"type": "dragon",
	"count_as": "synchro",
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "07841112"
  },
  "01820": {
	"card_name": "Stardust Dragon",
	"attribute": "wind",
	"level": 8,
	"atk": 2500,
	"def": 2000,
	"type": "dragon",
	"count_as": "synchro",
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "44508094"
  },
  "01821": {
	"card_name": "Greedy Venom Fusion Dragon",
	"attribute": "dark",
	"level": 10,
	"atk": 3300,
	"def": 2500,
	"type": "dragon",
	"count_as": null,
	"effect": [
	   "on_summon",
	   "set_atk_0"
	],
	"passcode": "51570882"
  },
  "01822": {
	"card_name": "Starving Venom Fusion Dragon",
	"attribute": "dark",
	"level": 8,
	"atk": 2800,
	"def": 2000,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "get_power",
	  500
	],
	"passcode": "41209827"
  },
  "01823": {
	"card_name": "Clear Wing Synchro Dragon",
	"attribute": "wind",
	"level": 7,
	"atk": 2500,
	"def": 2000,
	"type": "dragon",
	"count_as": "synchro",
	"effect": [
	  "on_summon",
	  "accept_all_equips"
	],
	"passcode": "82044279"
  },
  "01824": {
	"card_name": "Predaplant Banksiogre",
	"attribute": "dark",
	"level": 6,
	"atk": 2000,
	"def": 100,
	"type": "plant",
	"count_as": null,
	"effect": [],
	"passcode": "22138839"
  },
  "01825": {
	"card_name": "Predaplant Dragostapelia",
	"attribute": "dark",
	"level": 8,
	"atk": 2700,
	"def": 1900,
	"type": "plant",
	"count_as": null,
	"effect": [
		"on_summon",
		"ignore_effects"
	],
	"passcode": "69946549"
  },
  "01826": {
	"card_name": "Predaplant Chimerafflesia",
	"attribute": "dark",
	"level": 7,
	"atk": 2500,
	"def": 2000,
	"type": "plant",
	"count_as": null,
	"effect": [
	  "on_defend",
	  "debuff",
	  1000
	],
	"passcode": "25586143"
  },
  "01827": {
	"card_name": "Predaplant Triantis",
	"attribute": "dark",
	"level": 8,
	"atk": 2400,
	"def": 1000,
	"type": "plant",
	"count_as": null,
	"effect": [],
	"passcode": "17825378"
  },
  "01828": {
	"card_name": "Number 87: Queen of the Night",
	"attribute": "water",
	"level": 8,
	"atk": 3200,
	"def": 2800,
	"type": "plant",
	"count_as": "xyz",
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "89516305"
  },
  "01829": {
	"card_name": "Rosaria, the Stately Fallen Angel",
	"attribute": "earth",
	"level": 8,
	"atk": 2900,
	"def": 2400,
	"type": "plant",
	"count_as": null,
	"effect": [
		"on_summon",
		"ignore_effects"
	],
	"passcode": "81146288"
  },
  "01830": {
	"card_name": "Mariña, Princess of Sunflowers",
	"attribute": "fire",
	"level": 8,
	"atk": 2800,
	"def": 1600,
	"type": "plant",
	"count_as": null,
	"effect": [],
	"passcode": "78540593"
  },
  "01831": {
	"card_name": "Orea, the Sylvan High Arbiter",
	"attribute": "dark",
	"level": 7,
	"atk": 2800,
	"def": 2500,
	"type": "plant",
	"count_as": "xyz",
	"effect": [],
	"passcode": "95239444"
  },
  "01832": {
	"card_name": "Hellebore the Rikka Fairy",
	"attribute": "water",
	"level": 8,
	"atk": 2600,
	"def": 1200,
	"type": "plant",
	"count_as": null,
	"effect": [
		"on_summon",
		"ignore_effects"
	],
	"passcode": "60880471"
  },
  "01833": {
	"card_name": "Talaya, Princess of Cherry Blossoms",
	"attribute": "water",
	"level": 8,
	"atk": 2800,
	"def": 1200,
	"type": "plant",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "self_power_up",
	  "same_attribute"
	],
	"passcode": "80190753"
  },
  "01834": {
	"card_name": "Tytannial, Princess of Camellias",
	"attribute": "wind",
	"level": 8,
	"atk": 2800,
	"def": 2600,
	"type": "plant",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "11819616"
  },
  "01835": {
	"card_name": "Dark Rebellion Xyz Dragon",
	"attribute": "dark",
	"level": 4,
	"atk": 2500,
	"def": 2000,
	"type": "dragon",
	"count_as": "xyz",
	"effect": [
	  "on_summon",
	  "steal_half_atk"
	],
	"passcode": "16195942"
  },
  "01836": {
	"card_name": "Odd-Eyes Rebellion Dragon",
	"attribute": "dark",
	"level": 7,
	"atk": 3000,
	"def": 2500,
	"type": "dragon",
	"count_as": "xyz",
	"effect": [
	  "on_attack",
	  "multiple_attacker_burn"
	],
	"passcode": "45627618"
  },
  "01837": {
	"card_name": "Nirvana High Paladin",
	"attribute": "dark",
	"level": 10,
	"atk": 3300,
	"def": 2500,
	"type": "spellcaster",
	"count_as": "synchro",
	"effect": [
	  "on_attack",
	  "halve_opp_LP"
	],
	"passcode": "80896940"
  },
  "01838": {
	"card_name": "Enlightenment Paladin",
	"attribute": "dark",
	"level": 8,
	"atk": 2500,
	"def": 2000,
	"type": "spellcaster",
	"count_as": "synchro",
	"effect": [
	  "on_attack",
	  "burn",
	  "enemy_atk"
	],
	"passcode": "59123194"
  },
  "01839": {
	"card_name": "Odd-Eyes Pendulum Dragon",
	"attribute": "dark",
	"level": 7,
	"atk": 2500,
	"def": 2000,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "multiple_attacker"
	],
	"passcode": "16178681"
  },
  "01840": {
	"card_name": "Performapal Bubblebowwow",
	"attribute": "earth",
	"level": 6,
	"atk": 2300,
	"def": 1000,
	"type": "beast",
	"count_as": null,
	"effect": [
	  "on_defend",
	  "cant_die",
	  "wind"
	],
	"passcode": "34379489"
  },
  "01841": {
	"card_name": "Acrobatic Magician",
	"attribute": "dark",
	"level": 5,
	"atk": 800,
	"def": 2300,
	"type": "spellcaster",
	"count_as": null,
	"effect": [],
	"passcode": "33656832"
  },
  "01842": {
	"card_name": "Red Dragon Archfiend",
	"attribute": "dark",
	"level": 8,
	"atk": 3000,
	"def": 2000,
	"type": "dragon",
	"count_as": "synchro",
	"effect": [
	  "on_attack",
	  "piercing"
	],
	"passcode": "70902743"
  },
  "01843": {
	"card_name": "Red Nova Dragon",
	"attribute": "dark",
	"level": 12,
	"atk": 3500,
	"def": 3000,
	"type": "dragon",
	"count_as": "synchro",
	"effect": [
	  "on_summon",
	  "self_power_up",
	  "same_attribute"
	],
	"passcode": "97489701"
  },
  "01844": {
	"card_name": "Exploder Dragonwing",
	"attribute": "dark",
	"level": 7,
	"atk": 2400,
	"def": 1600,
	"type": "dragon",
	"count_as": "synchro",
	"effect": [
	  "on_attack",
	  "burn",
	  "enemy_atk"
	],
	"passcode": "40529384"
  },
  "01845": {
	"card_name": "Crimson Blader",
	"attribute": "fire",
	"level": 8,
	"atk": 2800,
	"def": 2600,
	"type": "warrior",
	"count_as": "synchro",
	"effect": [],
	"passcode": "80321197"
  },
  "01846": {
	"card_name": "Road Fighter",
	"attribute": "light",
	"level": 8,
	"atk": 3000,
	"def": 1500,
	"type": "warrior",
	"count_as": "synchro",
	"effect": [],
	"passcode": "02322421"
  },
  "01847": {
	"card_name": "Number C39: Utopia Ray V",
	"attribute": "light",
	"level": 5,
	"atk": 2600,
	"def": 2000,
	"type": "warrior",
	"count_as": "xyz",
	"effect": [
	  "on_attack",
	  "burn",
	  "enemy_atk"
	],
	"passcode": "66970002"
  },
  "01848": {
	"card_name": "Timaeus the United Magical Dragon",
	"attribute": "light",
	"level": 10,
	"atk": 2800,
	"def": 1800,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "graveyard_power_up",
	  100
	],
	"passcode": "85899505"
  },
  "01849": {
	"card_name": "Number 6: Chronomaly Atlandis",
	"attribute": "light",
	"level": 6,
	"atk": 2600,
	"def": 3000,
	"type": "machine",
	"count_as": "xyz",
	"effect": [
	  "on_summon",
	  "halve_opp_LP"
	],
	"passcode": "09161357"
  },
  "01850": {
	"card_name": "Firewall Dragon",
	"attribute": "light",
	"level": 0,
	"atk": 2500,
	"def": 0,
	"type": "cyberse",
	"count_as": "link",
	"effect": [],
	"passcode": "05043010"
  },
  "01851": {
	"card_name": "Firewall Dragon Darkfluid",
	"attribute": "dark",
	"level": 0,
	"atk": 3000,
	"def": 0,
	"type": "cyberse",
	"count_as": "link",
	"effect": [
	  "on_summon",
	  "self_power_up",
	  "buster_blader"
	],
	"passcode": "68934651"
  },
  "01852": {
	"card_name": "Borreload Savage Dragon",
	"attribute": "dark",
	"level": 8,
	"atk": 3000,
	"def": 2500,
	"type": "dragon",
	"count_as": "synchro",
	"effect": [
	  "on_summon",
	  "ignore_effects"
	],
	"passcode": "27548199"
  },
  "01853": {
	"card_name": "Borreload eXcharge Dragon",
	"attribute": "dark",
	"level": 4,
	"atk": 3000,
	"def": 2500,
	"type": "dragon",
	"count_as": "xyz",
	"effect": [
		"on_summon",
		"set_atk_0"
	],
	"passcode": "06247535"
  },
  "01854": {
	"card_name": "Borrelguard Dragon",
	"attribute": "dark",
	"level": 0,
	"atk": 3000,
	"def": 0,
	"type": "dragon",
	"count_as": "link",
	"effect": [
	  "on_summon",
	  "flip_enemy_down"
	],
	"passcode": "68987122"
  },
  "01855": {
	"card_name": "Transcode Talker",
	"attribute": "earth",
	"level": 0,
	"atk": 2300,
	"def": 0,
	"type": "cyberse",
	"count_as": "link",
	"effect": [
	  "on_summon",
	  "friends_power_up",
	  500
	],
	"passcode": "46947713"
  },
  "01856": {
	"card_name": "Decode Talker",
	"attribute": "dark",
	"level": 0,
	"atk": 2300,
	"def": 0,
	"type": "cyberse",
	"count_as": "link",
	"effect": [
	  "on_summon",
	  "monster_count_boost",
	  500
	],
	"passcode": "01861629"
  },
  "01857": {
	"card_name": "Shootingcode Talker",
	"attribute": "water",
	"level": 0,
	"atk": 2300,
	"def": 0,
	"type": "cyberse",
	"count_as": "link",
	"effect": [
	  "on_attack",
	  "multiple_attacker"
	],
	"passcode": "33897356"
  },
  "01858": {
	"card_name": "Encode Talker",
	"attribute": "light",
	"level": 0,
	"atk": 2300,
	"def": 0,
	"type": "cyberse",
	"count_as": "link",
	"effect": [
	  "on_attack",
	  "get_power",
	  700
	],
	"passcode": "06622715"
  },
  "01859": {
	"card_name": "Cyberse Clock Dragon",
	"attribute": "dark",
	"level": 7,
	"atk": 2500,
	"def": 2000,
	"type": "cyberse",
	"count_as": "dragon",
	"effect": [
	  "on_summon",
	  "graveyard_power_up",
	  100
	],
	"passcode": "42717221"
  },
  "01860": {
	"card_name": "Cyberse Quantum Dragon",
	"attribute": "dark",
	"level": 7,
	"atk": 2500,
	"def": 2000,
	"type": "cyberse",
	"count_as": "synchro",
	"effect": [
	  "on_attack",
	  "multiple_attacker"
	],
	"passcode": "63533837"
  },
  "01861": {
	"card_name": "Firewall eXceed Dragon",
	"attribute": "dark",
	"level": 4,
	"atk": 2500,
	"def": 2000,
	"type": "cyberse",
	"count_as": "xyz",
	"effect": [
	  "on_summon",
	  "monster_count_boost",
	  1000
	],
	"passcode": "21065189"
  },
  "01862": {
	"card_name": "Borreload Dragon",
	"attribute": "dark",
	"level": 0,
	"atk": 3000,
	"def": 0,
	"type": "dragon",
	"count_as": "link",
	"effect": [
		"on_summon",
		"atk_on_field_down"
	],
	"passcode": "31833038"
  },
  "01863": {
	"card_name": "Borrelsword Dragon",
	"attribute": "dark",
	"level": 0,
	"atk": 3000,
	"def": 0,
	"type": "dragon",
	"count_as": "link",
	"effect": [
	  "on_summon",
	  "steal_half_atk"
	],
	"passcode": "85289965"
  },
  "01864": {
	"card_name": "Topologic Bomber Dragon",
	"attribute": "dark",
	"level": 0,
	"atk": 3000,
	"def": 0,
	"type": "cyberse",
	"count_as": "link",
	"effect": [
	  "on_attack",
	  "burn",
	  "enemy_atk"
	],
	"passcode": "05821478"
  },
  "01865": {
	"card_name": "Topologic Gumblar Dragon",
	"attribute": "dark",
	"level": 0,
	"atk": 3000,
	"def": 0,
	"type": "cyberse",
	"count_as": "link",
	"effect": [
	  "on_summon",
	  "halve_opp_LP"
	],
	"passcode": "22593417"
  },
  "01866": {
	"card_name": "Topologic Trisbaena",
	"attribute": "dark",
	"level": 0,
	"atk": 2500,
	"def": 0,
	"type": "cyberse",
	"count_as": "link",
	"effect": [
	  "on_summon",
	  "jinzo",
	  500
	],
	"passcode": "72529749"
  },
  "01867": {
	"card_name": "Triple Burst Dragon",
	"attribute": "dark",
	"level": 0,
	"atk": 2400,
	"def": 0,
	"type": "dragon",
	"count_as": "link",
	"effect": [
	  "on_attack",
	  "ignore_spelltrap"
	],
	"passcode": "49725936"
  },
  "01868": {
	"card_name": "Flash Charge Dragon",
	"attribute": "dark",
	"level": 0,
	"atk": 2300,
	"def": 0,
	"type": "dragon",
	"count_as": "link",
	"effect": [
	  "on_attack",
	  "burn",
	  500
	],
	"passcode": "95372220"
  },
  "01869": {
	"card_name": "Cracking Dragon",
	"attribute": "dark",
	"level": 8,
	"atk": 3000,
	"def": 0,
	"type": "machine",
	"count_as": "dragon",
	"effect": [
	  "on_defend",
	  "cant_die",
	  "light"
	],
	"passcode": "60349525"
  },
  "01870": {
	"card_name": "Topologic Zeroboros",
	"attribute": "dark",
	"level": 0,
	"atk": 3000,
	"def": 0,
	"type": "cyberse",
	"count_as": "link",
	"effect": [
	  "on_summon",
	  "graveyard_power_up",
	  200
	],
	"passcode": "66403530"
  },
  "01871": {
	"card_name": "Segmental Dragon",
	"attribute": "light",
	"level": 7,
	"atk": 2600,
	"def": 2400,
	"type": "cyberse",
	"count_as": "dragon",
	"effect": [
	  "on_flip",
	  "destroy_card",
	  "both_sides_monsters"
	],
	"passcode": "15066114"
  },
  "01872": {
	"card_name": "Accesscode Talker",
	"attribute": "dark",
	"level": 0,
	"atk": 2300,
	"def": 0,
	"type": "cyberse",
	"count_as": "link",
	"effect": [
	  "on_summon",
	  "self_power_up",
	  "random_dice"
	],
	"passcode": "86066372"
  },
  "01873": {
	"card_name": "Mereologic Aggregator",
	"attribute": "dark",
	"level": 9,
	"atk": 2600,
	"def": 3000,
	"type": "cyberse",
	"count_as": "xyz",
	"effect": [
		"on_summon",
		"ignore_effects"
	],
	"passcode": "09940036"
  },
  "01874": {
	"card_name": "Chaos Dragon Levianeer",
	"attribute": "dark",
	"level": 8,
	"atk": 3000,
	"def": 0,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "55878038"
  },
  "01875": {
	"card_name": "Odd-Eyes Venom Dragon",
	"attribute": "dark",
	"level": 10,
	"atk": 3300,
	"def": 2500,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "steal_half_atk"
	],
	"passcode": "45014450"
  },
  "01876": {
	"card_name": "Avida, Rebuilder of Worlds",
	"attribute": "light",
	"level": 11,
	"atk": 3500,
	"def": 3500,
	"type": "cyberse",
	"count_as": null,
	"effect": [],
	"passcode": "17469113"
  },
  "01877": {
	"card_name": "Dual Assembwurm",
	"attribute": "dark",
	"level": 8,
	"atk": 2800,
	"def": 1000,
	"type": "cyberse",
	"count_as": null,
	"effect": [],
	"passcode": "07445307"
  },
  "01878": {
	"card_name": "The Chaotic Phantasmal Sacred Beasts",
	"attribute": "dark",
	"level": 10,
	"atk": 5000,
	"def": 5000,
	"type": "fiend",
	"count_as": null,
	"effect": [
		"on_defend",
		"cant_die",
		"light"
	],
	"passcode": "07894706"
  },
  "01879": {
	"card_name": "Dark Templar @Ignister",
	"attribute": "dark",
	"level": 0,
	"atk": 2300,
	"def": 0,
	"type": "cyberse",
	"count_as": null,
	"effect": [],
	"passcode": "97383507"
  },
  "01880": {
	"card_name": "Nekroz of Sophia",
	"attribute": "light",
	"level": 11,
	"atk": 3600,
	"def": 3400,
	"type": "spellcaster",
	"count_as": null,
	"effect": [],
	"passcode": "21105106"
  },
  "01881": {
	"card_name": "Red Supernova Dragon",
	"attribute": "dark",
	"level": 12,
	"atk": 4000,
	"def": 3000,
	"type": "dragon",
	"count_as": "synchro",
	"effect": [
		"on_summon",
		"ignore_effects"
	],
	"passcode": "99585850"
  },
  "01882": {
	"card_name": "Hot Red Dragon Archfiend King Calamity",
	"attribute": "dark",
	"level": 12,
	"atk": 4000,
	"def": 3500,
	"type": "dragon",
	"count_as": "synchro",
	"effect": [
	  "on_attack",
	  "burn",
	  "enemy_atk"
	],
	"passcode": "62242678"
  },
  "01883": {
	"card_name": "Hot Red Dragon Archfiend Bane",
	"attribute": "dark",
	"level": 10,
	"atk": 3500,
	"def": 3000,
	"type": "dragon",
	"count_as": "synchro",
	"effect": [
	  "on_summon",
	  "summon_friend",
	  1842
	],
	"passcode": "36857073"
  },
  "01884": {
	"card_name": "Theinen the Great Sphinx",
	"attribute": "light",
	"level": 10,
	"atk": 3500,
	"def": 3000,
	"type": "beast",
	"count_as": null,
	"effect": [],
	"passcode": "87997872"
  },
  "01885": {
	"card_name": "Andro Sphinx",
	"attribute": "light",
	"level": 10,
	"atk": 3000,
	"def": 2500,
	"type": "beast",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "burn",
	  "enemy_atk"
	],
	"passcode": "15013468"
  },
  "01886": {
	"card_name": "Sphinx Teleia",
	"attribute": "light",
	"level": 10,
	"atk": 2500,
	"def": 3000,
	"type": "beast",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "burn",
	  500
	],
	"passcode": "51402177"
  },
  "01887": {
	"card_name": "Cerulean Sacred Phoenix of Nephthys",
	"attribute": "fire",
	"level": 8,
	"atk": 3000,
	"def": 1000,
	"type": "winged beast",
	"count_as": "ritual",
	"effect": [],
	"passcode": "24175232"
  },
  "01888": {
	"card_name": "The Winged Dragon of Ra - Sphere Mode",
	"attribute": "divine",
	"level": 8,
	"atk": 0,
	"def": 3000,
	"type": "divine-beast",
	"count_as": null,
	"effect": [
	  "on_defend",
	  "debuff",
	  1500
	],
	"passcode": "18570242"
  },
  "01889": {
	"card_name": "Palladium Oracle Mana",
	"attribute": "light",
	"level": 6,
	"atk": 2000,
	"def": 1700,
	"type": "spellcaster",
	"count_as": null,
	"effect": [
	  "on_defend",
	  "cant_die",
	  "dark"
	],
	"passcode": "42006475"
  },
  "01890": {
	"card_name": "Regenerating Mummy",
	"attribute": "dark",
	"level": 4,
	"atk": 1800,
	"def": 1500,
	"type": "zombie",
	"count_as": null,
	"effect": [
	  "on_defend",
	  "cant_die",
	  "light"
	],
	"passcode": "70821187"
  },
  "01891": {
	"card_name": "Palladium Oracle Mahad",
	"attribute": "light",
	"level": 7,
	"atk": 2500,
	"def": 2100,
	"type": "spellcaster",
	"count_as": null,
	"effect": [
	  "on_defend",
	  "cant_die",
	  "dark"
	],
	"passcode": "71703785"
  },
  "01892": {
	"card_name": "Darklord Nasten",
	"attribute": "dark",
	"level": 7,
	"atk": 2600,
	"def": 2600,
	"type": "fairy",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "random_spelltrap"
	],
	"passcode": "25339070"
  },
  "01893": {
	"card_name": "Darklord Tezcatlipoca",
	"attribute": "dark",
	"level": 9,
	"atk": 2800,
	"def": 2100,
	"type": "fairy",
	"count_as": null,
	"effect": [
	  "on_defend",
	  "cant_die",
	  "light"
	],
	"passcode": "88234365"
  },
  "01894": {
	"card_name": "Horus the Black Flame Dragon LV4",
	"attribute": "fire",
	"level": 4,
	"atk": 1600,
	"def": 1000,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "75830094"
  },
  "01895": {
	"card_name": "Yubel - The Ultimate Nightmare",
	"attribute": "dark",
	"level": 12,
	"atk": 4000,
	"def": 0,
	"type": "fiend",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "burn",
	  1000
	],
	"passcode": "31764700"
  },
  "01896": {
	"card_name": "Yubel - Terror Incarnate",
	"attribute": "dark",
	"level": 11,
	"atk": 0,
	"def": 0,
	"type": "fiend",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "copy_atk"
	],
	"passcode": "04779091"
  },
  "01897": {
	"card_name": "Yubel",
	"attribute": "dark",
	"level": 10,
	"atk": 0,
	"def": 0,
	"type": "fiend",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "summon_friend",
	  1896
	],
	"passcode": "78371393"
  },
  "01898": {
	"card_name": "Yubel - The Loving Defender Forever",
	"attribute": "dark",
	"level": 12,
	"atk": 0,
	"def": 5000,
	"type": "fiend",
	"count_as": null,
	"effect": [],
	"passcode": "47172959"
  },
  "01899": {
	"card_name": "Raviel, Lord of Phantasms - Shimmering Scraper",
	"attribute": "dark",
	"level": 10,
	"atk": 4000,
	"def": 4000,
	"type": "fiend",
	"count_as": null,
	"effect": [],
	"passcode": "28651380"
  },
  "01900": {
	"card_name": "Raviel, Lord of Phantasms",
	"attribute": "dark",
	"level": 10,
	"atk": 4000,
	"def": 4000,
	"type": "fiend",
	"count_as": null,
	"effect": [
		"on_summon",
		"atk_on_field_down"
	],
	"passcode": "69890967"
  },
  "01901": {
	"card_name": "Uria, Lord of Searing Flames",
	"attribute": "fire",
	"level": 10,
	"atk": 0,
	"def": 0,
	"type": "pyro",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "graveyard_power_up",
	  700
	],
	"passcode": "06007213"
  },
  "01902": {
	"card_name": "Armityle the Chaos Phantasm",
	"attribute": "dark",
	"level": 12,
	"atk": 5000,
	"def": 5000,
	"type": "fiend",
	"count_as": null,
	"effect": [
	  "on_defend",
	  "cant_die",
	  "light"
	],
	"passcode": "43378048"
  },
  "01903": {
	"card_name": "Geistgrinder Golem",
	"attribute": "dark",
	"level": 8,
	"atk": 3000,
	"def": 300,
	"type": "fiend",
	"count_as": null,
	"effect": [],
	"passcode": "26913989"
  },
  "01904": {
	"card_name": "Phantasmal Summoning Beast",
	"attribute": "dark",
	"level": 7,
	"atk": 0,
	"def": 0,
	"type": "fiend",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "copy_atk"
	],
	"passcode": "53134520"
  },
  "01905": {
	"card_name": "Elemental HERO Neos Kluger",
	"attribute": "light",
	"level": 9,
	"atk": 3000,
	"def": 2500,
	"type": "spellcaster",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "burn",
	  "enemy_atk"
	],
	"passcode": "90307498"
  },
  "01906": {
	"card_name": "Armed Neos",
	"attribute": "wind",
	"level": 9,
	"atk": 3500,
	"def": 3000,
	"type": "warrior",
	"count_as": null,
	"effect": [],
	"passcode": "31817415"
  },
  "01907": {
	"card_name": "Evil HERO Neos Lord",
	"attribute": "dark",
	"level": 10,
	"atk": 2500,
	"def": 2000,
	"type": "fiend",
	"count_as": null,
	"effect": [
		"on_summon",
		"ignore_effects"
	],
	"passcode": "13708888"
  },
  "01908": {
	"card_name": "Evil HERO Dark Gaia",
	"attribute": "earth",
	"level": 10,
	"atk": 0,
	"def": 0,
	"type": "fiend",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "get_atk_from_field",
	  "sum"
	],
	"passcode": "58332301"
  },
  "01909": {
	"card_name": "Evil HERO Malicious Bane",
	"attribute": "dark",
	"level": 8,
	"atk": 3000,
	"def": 3000,
	"type": "fiend",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "burn",
	  200
	],
	"passcode": "86165817"
  },
  "01910": {
	"card_name": "Elemental HERO Brave Neos",
	"attribute": "light",
	"level": 7,
	"atk": 2500,
	"def": 2000,
	"type": "warrior",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "self_power_up",
	  200
	],
	"passcode": "64655485"
  },
  "01911": {
	"card_name": "Elemental HERO Neos Knight",
	"attribute": "light",
	"level": 7,
	"atk": 2500,
	"def": 1000,
	"type": "warrior",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "multiple_attacker"
	],
	"passcode": "72926163"
  },
  "01912": {
	"card_name": "Samsara D Lotus",
	"attribute": "dark",
	"level": 1,
	"atk": 0,
	"def": 0,
	"type": "fiend",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "all_enemy_spelltraps"
	],
	"passcode": "62318994"
  },
  "01913": {
	"card_name": "Gruesome Grave Squirmer",
	"attribute": "dark",
	"level": 1,
	"atk": 0,
	"def": 0,
	"type": "fiend",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "all_enemy_spelltraps"
	],
	"passcode": "24215921"
  },
  "01914": {
	"card_name": "Tricorn the Cacophonous Concert",
	"attribute": "dark",
	"level": 2,
	"atk": 0,
	"def": 0,
	"type": "fiend",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "copy_atk"
	],
	"passcode": "78905039"
  },
  "01915": {
	"card_name": "Dark Beckoning Beast",
	"attribute": "dark",
	"level": 2,
	"atk": 0,
	"def": 0,
	"type": "fiend",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "summon_friend",
	  1914
	],
	"passcode": "81034083"
  },
  "01916": {
	"card_name": "Evil HERO Darkest Knight",
	"attribute": "earth",
	"level": 8,
	"atk": 1600,
	"def": 0,
	"type": "fiend",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "multiple_attacker"
	],
	"passcode": "86282581"
  },
  "01917": {
	"card_name": "Mystic Potato",
	"attribute": "dark",
	"level": 4,
	"atk": 1400,
	"def": 1100,
	"type": "plant",
	"count_as": null,
	"effect": [],
	"passcode": "97534104"
  },
  "01918": {
	"card_name": "Mystic Tomato",
	"attribute": "dark",
	"level": 4,
	"atk": 1400,
	"def": 1100,
	"type": "plant",
	"count_as": null,
	"effect": [],
	"passcode": "83011277"
  },
  "01919": {
	"card_name": "Amulet Dragon",
	"attribute": "dark",
	"level": 8,
	"atk": 2900,
	"def": 2500,
	"type": "dragon",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "graveyard_power_up",
	  100
	],
	"passcode": "75380687"
  },
  "01920": {
	"card_name": "Timaeus the Knight of Destiny",
	"attribute": "light",
	"level": 10,
	"atk": 0,
	"def": 0,
	"type": "warrior",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "copy_atk"
	],
	"passcode": "53315891"
  },
  "01921": {
	"card_name": "The Winged Dragon of Ra - Immortal Phoenix",
	"attribute": "divine",
	"level": 10,
	"atk": 4000,
	"def": 4000,
	"type": "divine-beast",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "ignore_effects_gods"
	],
	"passcode": "54097472"
  },
  "01922": {
	"card_name": "Black Luster Soldier - Super Soldier",
	"attribute": "earth",
	"level": 10,
	"atk": 3000,
	"def": 2500,
	"type": "warrior",
	"count_as": "ritual",
	"effect": [
	  "on_attack",
	  "burn",
	  "enemy_atk"
	],
	"passcode": "54484652"
  },
  "01923": {
	"card_name": "Black Luster Soldier - Soldier of Chaos",
	"attribute": "earth",
	"level": 0,
	"atk": 3000,
	"def": 0,
	"type": "warrior",
	"count_as": "link",
	"effect": [
	  "on_attack",
	  "multiple_attacker"
	],
	"passcode": "49202162"
  },
  "01924": {
	"card_name": "The Arrival Cyberse @Ignister",
	"attribute": "dark",
	"level": 0,
	"atk": 0,
	"def": 0,
	"type": "cyberse",
	"count_as": "link",
	"effect": [
	  "on_summon",
	  "graveyard_power_up",
	  500
	],
	"passcode": "11738489"
  },
  "01925": {
	"card_name": "Gussari @Ignister",
	"attribute": "earth",
	"level": 8,
	"atk": 3000,
	"def": 3000,
	"type": "cyberse",
	"count_as": null,
	"effect": [
	  "on_attack",
	  "burn",
	  "enemy_atk"
	],
	"passcode": "55762976"
  },
  "01926": {
	"card_name": "Fire Phoenix @Ignister",
	"attribute": "fire",
	"level": 0,
	"atk": 2300,
	"def": 0,
	"type": "cyberse",
	"count_as": "link",
	"effect": [
	  "on_attack",
	  "burn",
	  2300
	],
	"passcode": "24882256"
  },
  "01927": {
	"card_name": "Wind Pegasus @Ignister",
	"attribute": "wind",
	"level": 7,
	"atk": 2300,
	"def": 1500,
	"type": "cyberse",
	"count_as": "synchro",
	"effect": [
	  "on_summon",
	  "destroy_card",
	  "all_enemy_spelltraps"
	],
	"passcode": "98506199"
  },
  "01928": {
	"card_name": "Decode Talker Heatsoul",
	"attribute": "fire",
	"level": 0,
	"atk": 2300,
	"def": 0,
	"type": "cyberse",
	"count_as": "link",
	"effect": [
	  "on_attack",
	  "burn",
	  500
	],
	"passcode": "61245672"
  },
  "01929": {
	"card_name": "Gatchiri @Ignister",
	"attribute": "earth",
	"level": 8,
	"atk": 0,
	"def": 3000,
	"type": "cyberse",
	"count_as": null,
	"effect": [
	  "on_defend",
	  "cant_die",
	  "wind"
	],
	"passcode": "82257671"
  },
  "01930": {
	"card_name": "Water Leviathan @Ignister",
	"attribute": "water",
	"level": 0,
	"atk": 2300,
	"def": 0,
	"type": "cyberse",
	"count_as": "link",
	"effect": [
	   "on_summon",
	   "set_atk_0"
	],
	"passcode": "37061511"
  },
  "01931": {
	"card_name": "Light Dragon @Ignister",
	"attribute": "light",
	"level": 4,
	"atk": 2300,
	"def": 1500,
	"type": "cyberse",
	"count_as": "xyz",
	"effect": [],
	"passcode": "61399402"
  },
  "01932": {
	"card_name": "Update Jammer",
	"attribute": "wind",
	"level": 0,
	"atk": 2000,
	"def": 0,
	"type": "cyberse",
	"count_as": "link",
	"effect": [
		"on_summon",
		"ignore_effects"
	],
	"passcode": "88093706"
  },
  "01933": {
	"card_name": "Gishki Zielgigas",
	"attribute": "water",
	"level": 10,
	"atk": 3200,
	"def": 0,
	"type": "aqua",
	"count_as": "ritual",
	"effect": [
		"on_attack",
		"burn",
		1000
	],
	"passcode": "66729231"
  },
  "01934": {
	"card_name": "Master of Oz",
	"attribute": "earth",
	"level": 9,
	"atk": 4200,
	"def": 3700,
	"type": "beast",
	"count_as": null,
	"effect": [],
	"passcode": "27134689"
  },
  "01935": {
	"card_name": "Ultimate Obedient Fiend",
	"attribute": "fire",
	"level": 10,
	"atk": 3500,
	"def": 3000,
	"type": "fiend",
	"count_as": null,
	"effect": [
		"on_summon",
		"ignore_effects"
	],
	"passcode": "32240937"
  },
  "01936": {
	"card_name": "Doomkaiser Dragon/Assault Mode",
	"attribute": "fire",
	"level": 8,
	"atk": 2900,
	"def": 2000,
	"type": "zombie",
	"count_as": null,
	"effect": [
		"on_summon",
		"ignore_effects"
	],
	"passcode": "01764972"
  },
  "01937": {
	"card_name": "Hino-Kagu-Tsuchi",
	"attribute": "fire",
	"level": 8,
	"atk": 2800,
	"def": 2900,
	"type": "pyro",
	"count_as": null,
	"effect": [],
	"passcode": "75745607"
  },
  "01938": {
	"card_name": "Evigishki Soul Ogre",
	"attribute": "water",
	"level": 8,
	"atk": 2800,
	"def": 2800,
	"type": "aqua",
	"count_as": "ritual",
	"effect": [],
	"passcode": "57272170"
  },
  "01939": {
	"card_name": "Cloudian - Eye of the Typhoon",
	"attribute": "wind",
	"level": 8,
	"atk": 3000,
	"def": 1000,
	"type": "aqua",
	"count_as": null,
	"effect": [
		"on_defend",
		"cant_die",
		"earth"
	],
	"passcode": "57610714"
  },
  "01940": {
	"card_name": "Volcanic Doomfire",
	"attribute": "fire",
	"level": 8,
	"atk": 3000,
	"def": 1800,
	"type": "pyro",
	"count_as": null,
	"effect": [
		"on_attack",
		"burn",
		500
	],
	"passcode": "32543380"
  },
  "01941": {
	"card_name": "Number 100: Numeron Dragon",
	"attribute": "light",
	"level": 1,
	"atk": 0,
	"def": 0,
	"type": "dragon",
	"count_as": "xyz",
	"effect": [
		"on_summon",
		"monster_count_boost",
		1000
	],
	"passcode": "57314798"
  },
  "01942": {
	"card_name": "Galaxy-Eyes Cipher Blade Dragon",
	"attribute": "light",
	"level": 9,
	"atk": 3200,
	"def": 2800,
	"type": "dragon",
	"count_as": "xyz",
	"effect": [
		"on_attack",
		"piercing"
	],
	"passcode": "02530830"
  },
  "01943": {
	"card_name": "Number 95: Galaxy-Eyes Dark Matter Dragon",
	"attribute": "dark",
	"level": 9,
	"atk": 4000,
	"def": 0,
	"type": "dragon",
	"count_as": "xyz",
	"effect": [
		"on_summon",
		"ignore_effects_gods"
	],
	"passcode": "58820923"
  },
  "01944": {
	"card_name": "Indigo-Eyes Silver Dragon",
	"attribute": "light",
	"level": 8,
	"atk": 4000,
	"def": 0,
	"type": "dragon",
	"count_as": "xyz",
	"effect": [
		"on_attack",
		"burn",
		1000
	],
	"passcode": "19030372"
  },
  "01945": {
	"card_name": "Galaxy-Eyes Full Armor Photon Dragon",
	"attribute": "light",
	"level": 8,
	"atk": 4000,
	"def": 3500,
	"type": "dragon",
	"count_as": "xyz",
	"effect": [
		"on_attack",
		"ignore_spelltrap"
	],
	"passcode": "39030163"
  },
  "01946": {
	"card_name": "Number 9: Dyson Sphere",
	"attribute": "light",
	"level": 9,
	"atk": 2800,
	"def": 3000,
	"type": "machine",
	"count_as": "xyz",
	"effect": [
		"on_defend",
		"cant_die",
		"dark"
	],
	"passcode": "01992816"
  },
  "01947": {
	"card_name": "Number 46: Dragluon",
	"attribute": "light",
	"level": 8,
	"atk": 3000,
	"def": 3000,
	"type": "dragon",
	"count_as": "xyz",
	"effect": [
		"on_summon",
		"ignore_effects"
	],
	"passcode": "02978414"
  },
  "01948": {
	"card_name": "Evolzar Solda",
	"attribute": "fire",
	"level": 6,
	"atk": 2600,
	"def": 1000,
	"type": "dragon",
	"count_as": "xyz",
	"effect": [
		"on_summon",
		"ignore_effects"
	],
	"passcode": "18511599"
  },
  "01949": {
	"card_name": "Eclipse, Dragon Ruler of Catastrophes",
	"attribute": "dark",
	"level": 7,
	"atk": 2700,
	"def": 1900,
	"type": "dragon",
	"count_as": "xyz",
	"effect": [
		"on_attack",
		"ignore_spelltrap"
	],
	"passcode": "30350202"
  },
  "01950": {
	"card_name": "Thunder End Dragon",
	"attribute": "light",
	"level": 8,
	"atk": 3000,
	"def": 2000,
	"type": "dragon",
	"count_as": "xyz",
	"effect": [],
	"passcode": "00698785"
  },
  "01951": {
	"card_name": "Blaze, Supreme Ruler of All Dragons",
	"attribute": "fire",
	"level": 7,
	"atk": 2800,
	"def": 1800,
	"type": "dragon",
	"count_as": "xyz",
	"effect": [],
	"passcode": "47132793"
  },
  "01952": {
	"card_name": "Galaxy Stealth Dragon",
	"attribute": "dark",
	"level": 4,
	"atk": 2000,
	"def": 1600,
	"type": "dragon",
	"count_as": "xyz",
	"effect": [
		"on_summon",
		"ignore_effects"
	],
	"passcode": "54358015"
  },
  "01953": {
	"card_name": "Schwarzschild Limit Dragon",
	"attribute": "dark",
	"level": 8,
	"atk": 2000,
	"def": 0,
	"type": "dragon",
	"count_as": null,
	"effect": [],
	"passcode": "06930746"
  },
  "01954": {
	"card_name": "Galaxy Photon Dragon",
	"attribute": "light",
	"level": 4,
	"atk": 2000,
	"def": 0,
	"type": "dragon",
	"count_as": "xyz",
	"effect": [
	  "on_summon",
	  "attribute_booster",
	  "light",
	  500
	],
	"passcode": "85747929"
  },
  "01955": {
	"card_name": "Supreme King Dragon Dark Rebellion",
	"attribute": "dark",
	"level": 4,
	"atk": 2500,
	"def": 2000,
	"type": "dragon",
	"count_as": "xyz",
	"effect": [
	   "on_summon",
	   "set_atk_0"
	],
	"passcode": "42160203"
  },
  "01956": {
	"card_name": "Banner of Courage",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "spell",
	"count_as": null,
	"effect": [
	  "buff_field",
	  800
	],
	"passcode": "10012614"
  },
  "01957": {
	"card_name": "Superdreadnought Rail Cannon Gustav Max",
	"attribute": "earth",
	"level": 10,
	"atk": 3000,
	"def": 3000,
	"type": "machine",
	"count_as": "xyz",
	"effect": [
	   "on_attack",
	   "burn",
		2000
	],
	"passcode": "56910167"
  },
  "01958": {
	"card_name": "Skypalace Gangaridai",
	"attribute": "wind",
	"level": 10,
	"atk": 3400,
	"def": 3000,
	"type": "machine",
	"count_as": "xyz",
	"effect": [
	   "on_attack",
	   "burn",
		1000
	],
	"passcode": "03814632"
  },
  "01959": {
	"card_name": "Shinato, King of a Higher Plane",
	"attribute": "light",
	"level": 8,
	"atk": 3300,
	"def": 3000,
	"type": "fairy",
	"count_as": "ritual",
	"effect": [
	  "on_attack",
	  "burn",
	  "enemy_atk"
	],
	"passcode": "86327225"
  },
  "01960": {
	"card_name": "Darklord Djehuty",
	"attribute": "dark",
	"level": 4,
	"atk": 0,
	"def": 0,
	"type": "fairy",
	"count_as": null,
	"effect": [
	  "on_summon",
	  "summon_friend",
	  01805
	],
	"passcode": "10426067"
  },
  "01961": {
	"card_name": "Number C39: Utopia Ray Victory",
	"attribute": "light",
	"level": 5,
	"atk": 2800,
	"def": 2500,
	"type": "warrior",
	"count_as": "xyz",
	"effect": [
	   "on_summon",
	   "set_atk_0"
	],
	"passcode": "87911394"
  },
  "01962": {
	"card_name": "Number C73: Abyss Supra Splash",
	"attribute": "water",
	"level": 6,
	"atk": 3000,
	"def": 2000,
	"type": "warrior",
	"count_as": "xyz",
	"effect": [
	   "on_summon",
	   "ignore_effects"
	],
	"passcode": "96864105"
  },
  "01963": {
	"card_name": "Number 99: Utopic Dragon",
	"attribute": "light",
	"level": 10,
	"atk": 4000,
	"def": 2000,
	"type": "dragon",
	"count_as": "xyz",
	"effect": [
	   "on_summon",
	   "ignore_effects"
	],
	"passcode": "51543904"
  },
  "01964": {
	"card_name": "Number 39: Utopia",
	"attribute": "light",
	"level": 4,
	"atk": 2500,
	"def": 2000,
	"type": "warrior",
	"count_as": "xyz",
	"effect": [
	  "on_defend",
	  "no_damage"
	],
	"passcode": "84013237"
  },
  "01965": {
	"card_name": "Number C39: Utopia Ray",
	"attribute": "light",
	"level": 4,
	"atk": 2500,
	"def": 2000,
	"type": "warrior",
	"count_as": "xyz",
	"effect": [
		"on_summon",
		"atk_on_field_down"
	],
	"passcode": "56840427"
  },
  "01966": {
	"card_name": "Number 25: Force Focus",
	"attribute": "light",
	"level": 6,
	"atk": 2800,
	"def": 2000,
	"type": "machine",
	"count_as": "xyz",
	"effect": [
		"on_summon",
		"ignore_effects"
	],
	"passcode": "64554883"
  },
  "01967": {
	"card_name": "Number 32: Shark Drake",
	"attribute": "water",
	"level": 4,
	"atk": 2800,
	"def": 2100,
	"type": "sea serpent",
	"count_as": "xyz",
	"effect": [
		"on_attack",
		"multiple_attacker"
	],
	"passcode": "65676461"
  },
  "01968": {
	"card_name": "Number 39: Utopia Beyond",
	"attribute": "light",
	"level": 6,
	"atk": 3000,
	"def": 2500,
	"type": "sea serpent",
	"count_as": "xyz",
	"effect": [
	   "on_summon",
	   "set_atk_0"
	],
	"passcode": "21521304"
  },
  "01969": {
	"card_name": "Sword of Revealing Light",
	"attribute": "spell",
	"level": null,
	"atk": null,
	"def": null,
	"type": "spell",
	"count_as": null,
	"effect": [
	  "revealing_light",
	  3
	],
	"passcode": "72302403"
  },
  "01970": {
	"card_name": "Pyramid of Light",
	"attribute": "trap",
	"level": null,
	"atk": null,
	"def": null,
	"type": "trap",
	"count_as": null,
	"effect": [
	  "pyramid_of_light"
	],
	"passcode": "53569894"
  },
  "01971": {
	"card_name": "Soul Drain",
	"attribute": "trap",
	"level": null,
	"atk": null,
	"def": null,
	"type": "trap",
	"count_as": null,
	"effect": [
	  "soul_drain",
	  1000
	],
	"passcode": "73599290"
  },
  "01972": {
	"card_name": "Soul Absorption",
	"attribute": "trap",
	"level": null,
	"atk": null,
	"def": null,
	"type": "trap",
	"count_as": null,
	"effect": [
	  "soul_absorption",
	  300
	],
	"passcode": "68073522"
  },
  "01973": {
	"card_name": "Nutrient Z",
	"attribute": "trap",
	"level": null,
	"atk": null,
	"def": null,
	"type": "trap",
	"count_as": null,
	"effect": [
	  "nutrient_z",
	  3000,
	  350
	],
	"passcode": "29389368"
  },
  "01974": {
	"card_name": "Chthonian Blast",
	"attribute": "trap",
	"level": null,
	"atk": null,
	"def": null,
	"type": "trap",
	"count_as": null,
	"effect": [
	  "chthonian_blast",
	  350
	],
	"passcode": "18271561"
  },
  "01975": {
	"card_name": "Des Counterblow",
	"attribute": "trap",
	"level": null,
	"atk": null,
	"def": null,
	"type": "trap",
	"count_as": null,
	"effect": [
	  "des_counterblow"
	],
	"passcode": "39131963"
  },
  "01976": {
	"card_name": "Underworld Goddess of the Closed World",
	"attribute": "light",
	"level": 0,
	"atk": 3000,
	"def": 0,
	"type": "fiend",
	"count_as": "link",
	"effect": [
		"on_summon", 
		"ignore_effects"
	],
	"passcode": "98127546"
  },
  "01977": {
	"card_name": "Kurikara Divincarnate",
	"attribute": "fire",
	"level": 1,
	"atk": 1500,
	"def": 1500,
	"type": "fairy",
	"count_as": null,
	"effect": [
		"on_summon",
		"steal_half_atk"
	],
	"overframe_effect": [
		["on_summon", "steal_half_atk"],
		["on_attack", "halve_atk"],
		["on_attack", "ignore_spelltrap"]
	],
	"passcode": "35405755"
  },
  "01978": {
	"card_name": "The Crimson King",
	"attribute": "dark",
	"level": 8,
	"atk": 3000,
	"def": 2500,
	"type": "dragon",
	"count_as": "synchro",
	"effect": [
		"on_summon",
		"ignore_effects"
	],
	"passcode": "67809530"
  },
  "01979": {
	"card_name": "Junora the Power Patron of Tuning",
	"attribute": "fire",
	"level": 10,
	"atk": 3100,
	"def": 3800,
	"type": "fiend",
	"count_as": "synchro",
	"effect": [
		"on_summon",
		"ignore_effects"
	],
	"overframe_effect" : [
		["on_summon", "ignore_effects"],
		["on_death", "halve_atk"]
	],
	"passcode": "05914858"
  },
  "01980": {
	"card_name": "Odd-Eyes Absolute Dragon",
	"attribute": "water",
	"level": 7,
	"atk": 2800,
	"def": 2500,
	"type": "dragon",
	"count_as": "xyz",
	"effect": [
		"on_summon",
		"ignore_effects"
	],
	"passcode": "16691074"
  },
  "01981": {
	"card_name": "Odd-Eyes Meteorburst Dragon",
	"attribute": "fire",
	"level": 7,
	"atk": 2500,
	"def": 2000,
	"type": "dragon",
	"count_as": "synchro",
	"effect": [
		"on_summon",
		"summon_friend",
		01980
	],
	"passcode": "80696379"
  },
  "01982": {
	"card_name": "Number 62: Galaxy-Eyes Prime Photon Dragon",
	"attribute": "dark",
	"level": 8,
	"atk": 4000,
	"def": 3000,
	"type": "dragon",
	"count_as": "xyz",
	"effect": [
		"on_attack",
		"get_power",
		300
	],
	"overframe_effect": [
		["on_attack", "get_power", 300],
		["on_summon", "keyword_power_up", "galaxy-eyes", 200]
	],
	"passcode": "31801517"
  },
  "01983": {
	"card_name": "Starliege Lord Galaxion",
	"attribute": "light",
	"level": 4,
	"atk": 2000,
	"def": 2100,
	"type": "warrior",
	"count_as": "xyz",
	"effect": [
		"on_summon",
		"summon_friend",
		1982
	],
	"passcode": "40390147"
  },
  "01984": {
	"card_name": "Starliege Paladynamo",
	"attribute": "light",
	"level": 4,
	"atk": 2000,
	"def": 2100,
	"type": "warrior",
	"count_as": "xyz",
	"effect": [
		"on_summon",
		"set_atk_0"
	],
	"passcode": "61344030"
  },
  "01985": {
	"card_name": "Number 30: Acid Golem of Destruction",
	"attribute": "water",
	"level": 3,
	"atk": 3000,
	"def": 3000,
	"type": "rock",
	"count_as": "xyz",
	"effect": [],
	"passcode": "81330115"
  },
  "01986": {
	"card_name": "Number 20: Giga-Brilliant",
	"attribute": "light",
	"level": 3,
	"atk": 1800,
	"def": 1800,
	"type": "insect",
	"count_as": "xyz",
	"effect": [
		"on_summon",
		"count_as_power_up",
		300
	],
	"passcode": "47805931"
  },
  "01987": {
	"card_name": "Number 10: Illumiknight",
	"attribute": "light",
	"level": 4,
	"atk": 2400,
	"def": 2400,
	"type": "warrior",
	"count_as": "xyz",
	"effect": [
		"on_summon",
		"flip_enemy_down"
	],
	"passcode": "11411223"
  },
  "01988": {
	"card_name": "Neo Galaxy-Eyes Photon Dragon",
	"attribute": "light",
	"level": 8,
	"atk": 4500,
	"def": 3000,
	"type": "dragon",
	"count_as": "xyz",
	"effect": [
		"on_summon",
		"friends_power_up",
		500
	],
	"overframe_effect": [
		["on_summon", "friends_power_up", 500],
		["on_attack", "can_direct"]
	],
	"passcode": "39272762"
  },
  "01989": {
	"card_name": "Unchained Abomination",
	"attribute": "dark",
	"level": 0,
	"atk": 3000,
	"def": 0,
	"type": "fiend",
	"count_as": "link",
	"effect": [
		"on_attack",
		"multiple_attacker"
	],
	"passcode": "29479265"
  },
  "01990": {
	"card_name": "Red-Eyes Black Dragon Exceed",
	"attribute": "dark",
	"level": 9,
	"atk": 3400,
	"def": 3000,
	"type": "dragon",
	"count_as": null,
	"effect": [
		"on_attack",
		"ignore_spelltrap"
	],
	"overframe_effect": [
		["on_attack", "ignore_spelltrap"],
		["on_attack", "burn", 1000]
	],
	"passcode": "17242022"
  },
  "01991": {
	"card_name": "CXyz Hope Chaos Barian Dragon",
	"attribute": "dark",
	"level": 7,
	"atk": 0,
	"def": 0,
	"type": "dragon",
	"count_as": "xyz",
	"effect": [
		"on_summon",
		"keyword_power_up",
		"Number",
		500
	],
	"overframe_effect": [
		["on_summon", "keyword_power_up", "Number", 1000],
		["on_attack", "piercing"]
	],
	"passcode": "79791695"
  },
  "01992": {
	"card_name": "Dominusteer Rosepamela",
	"attribute": "light",
	"level": 4,
	"atk": 0,
	"def": 2000,
	"type": "spellcaster",
	"count_as": null,
	"effect": [
		"on_summon",
		"ignore_effects"
	],
	"overframe_effect": [
		["on_summon", "ignore_effects"],
		["on_defend", "cant_die", "dark"],
		["on_death", "set_atk_0"]
	],
	"passcode": "65302903"
  },
  "01993": {
	"card_name": "Diabellze The Original Sinkeeper",
	"attribute": "light",
	"level": 7,
	"atk": 2500,
	"def": 2000,
	"type": "illusion",
	"count_as": null,
	"effect": [
		"on_summon",
		"destroy_card",
		"random_spelltrap"
	],
	"overframe_effect": [
		["on_summon", "destroy_card", "all_enemy_spelltraps"]
	],
	"passcode": "53765052"
  },
  "01994": {
	"card_name": "Blue-Eyes Chaos MAXIMUM Dragon",
	"attribute": "light",
	"level": 8,
	"atk": 4000,
	"def": 0,
	"type": "dragon",
	"count_as": null,
	"effect": [
		"on_attack",
		"piercing"
	],
	"overframe_effect": [
		["on_attack", "piercing"],
		["on_attack", "halve_atk"]
	],
	"passcode": "58391724"
  },
  "01995": {
	"card_name": "Diabellstar, the Seeker of Sinful Spoils",
	"attribute": "dark",
	"level": 7,
	"atk": 2500,
	"def": 2000,
	"type": "spellcaster",
	"count_as": null,
	"effect": [
		"on_summon",
		"destroy_card",
		"all_enemy_spelltraps"
	],
	"overframe_effect": [
		["on_summon", "destroy_card", "all_enemy_spelltraps"],
		["on_summon", "destroy_card", "all_enemy_monsters"]
	],
	"passcode": "07184629"
  },
  "01996": {
	"card_name": "Elzette of the White Forest",
	"attribute": "light",
	"level": 2,
	"atk": 0,
	"def": 0,
	"type": "spellcaster",
	"count_as": null,
	"effect": [
		"on_defend",
		"cant_die",
		"dark"
	],
	"overframe_effect": [
		["on_defend", "cant_die", "dark"],
		["on_death", "set_atk_0"]
	],
	"passcode": "61980241"
  },
  "01997": {
	"card_name": "Astellar of the White Forest",
	"attribute": "light",
	"level": 2,
	"atk": 0,
	"def": 0,
	"type": "spellcaster",
	"count_as": null,
	"effect": [
		"on_defend",
		"cant_die",
		"dark"
	],
	"overframe_effect": [
		["on_defend", "cant_die", "dark"],
		["on_death", "set_atk_0"]
	],
	"passcode": "25592142"
  },
  "01998": {
	"card_name": "Galaxy-Eyes Photon Change Dragon",
	"attribute": "light",
	"level": 8,
	"atk": 3000,
	"def": 2500,
	"type": "dragon",
	"count_as": null,
	"effect": [
		"on_summon",
		"halve_atk"
	],
	"overframe_effect": [
		["on_summon", "halve_atk"],
		["on_summon", "destroy_card", "random_spelltrap"]
	],
	"passcode": "54725177"
  },
  "01999": {
	"card_name": "Neo Galaxy-Eyes Photon Dragon - Photon Howling",
	"attribute": "light",
	"level": 8,
	"atk": 4500,
	"def": 3000,
	"type": "dragon",
	"count_as": "xyz",
	"effect": [
		"on_summon",
		"ignore_effects_gods"
	],
	"overframe_effect": [
		["on_summon", "ignore_effects_gods"],
		["on_summon", "summon_friend", 1593]
	],
	"passcode": "28331069"
  }
}
