extends Reference

#Small helpers shared by the Draft Mode screens (draft_scene.gd and draft_tournament.gd).
#The screens build their UI in code, reusing the game's fonts, card visuals and card_info_box.

const FONT_TITLE = "res://_resources/fonts/Yu-Gi-Oh! Matrix Regular Small Caps 2.ttf"
const FONT_TEXT = "res://_resources/fonts/BankGothic Md BT.ttf"

const RARITY_COLORS = {
	"C"  : Color(0.85, 0.85, 0.85),
	"R"  : Color(0.45, 0.75, 1.0),
	"SR" : Color(1.0, 0.82, 0.3),
	"UR" : Color(1.0, 0.45, 0.95),
}
const RARITY_NAMES = {
	"C"  : {"en" : "Common", "pt" : "Comum"},
	"R"  : {"en" : "Rare", "pt" : "Rara"},
	"SR" : {"en" : "Super Rare", "pt" : "Super Rara"},
	"UR" : {"en" : "Ultra Rare", "pt" : "Ultra Rara"},
}

const GOLD = Color(0.9, 0.75, 0.35)
const PANEL_BG = Color(0.03, 0.05, 0.12, 0.85)

static func font(size : int, title : bool = false) -> DynamicFont:
	var f = DynamicFont.new()
	f.font_data = load(FONT_TITLE if title else FONT_TEXT)
	f.size = size
	f.use_filter = true
	return f

static func label(text : String, size : int, title : bool = false, color : Color = Color(1, 1, 1)) -> Label:
	var l = Label.new()
	l.text = text
	l.add_font_override("font", font(size, title))
	l.add_color_override("font_color", color)
	l.add_color_override("font_color_shadow", Color(0, 0, 0, 1))
	l.add_constant_override("shadow_offset_x", 2)
	l.add_constant_override("shadow_offset_y", 2)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

#Autowrap only works if it's turned on after the label is in the tree and has its width
static func make_wrapping(l : Label, size : Vector2):
	l.autowrap = true
	l.rect_min_size = Vector2(size.x, 0)
	l.rect_size = size

static func style(bg : Color, border : Color, border_width : int = 2, radius : int = 6) -> StyleBoxFlat:
	var s = StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(border_width)
	s.set_corner_radius_all(radius)
	s.content_margin_left = 10
	s.content_margin_right = 10
	s.content_margin_top = 6
	s.content_margin_bottom = 6
	return s

static func panel(rect : Rect2) -> Panel:
	var p = Panel.new()
	p.rect_position = rect.position
	p.rect_size = rect.size
	p.add_stylebox_override("panel", style(PANEL_BG, Color(GOLD.r, GOLD.g, GOLD.b, 0.6)))
	return p

static func button(text : String, size : Vector2, font_size : int = 26) -> Button:
	var b = Button.new()
	b.text = text
	b.rect_min_size = size
	b.rect_size = size
	b.focus_mode = Control.FOCUS_NONE
	b.add_font_override("font", font(font_size, true))
	b.add_stylebox_override("normal", style(Color(0.1, 0.13, 0.3, 0.95), GOLD))
	b.add_stylebox_override("hover", style(Color(0.18, 0.22, 0.45, 0.95), Color(1, 0.9, 0.5)))
	b.add_stylebox_override("pressed", style(Color(0.06, 0.08, 0.2, 0.95), Color(1, 0.9, 0.5)))
	b.add_stylebox_override("disabled", style(Color(0.1, 0.1, 0.12, 0.8), Color(0.4, 0.4, 0.4)))
	b.add_color_override("font_color_disabled", Color(0.5, 0.5, 0.5))
	return b

static func rarity_name(rarity : String) -> String:
	if not RARITY_NAMES.has(rarity):
		return rarity
	return RARITY_NAMES[rarity].get(PlayerData.game_language, RARITY_NAMES[rarity].en)

static func rarity_badge(rarity : String, scale : float = 2.0) -> TextureRect:
	var t = TextureRect.new()
	t.texture = load("res://_resources/free_duel/rarity_" + rarity + ".png")
	t.expand = true
	t.rect_size = Vector2(30, 16) * scale
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t

#Fills an ItemList with a deck: one line per card with its artwork, copies, name, rarity and stats.
#Monsters first (highest ATK first), then spells and traps. Returns the card ID of each line.
static func fill_deck_list(list : ItemList, deck : Array, rarities : Array) -> Array:
	list.clear()
	var counts : Dictionary = {}
	var card_rarity : Dictionary = {}
	for i in range(deck.size()):
		counts[deck[i]] = int(counts.get(deck[i], 0)) + 1
		card_rarity[deck[i]] = rarities[i] if i < rarities.size() else DraftMode.get_rarity(deck[i])

	var ids : Array = counts.keys()
	ids.sort_custom(DeckSorter.new(), "sort")
	for card_id in ids:
		var card = CardList.card_list[card_id]
		var line = String(counts[card_id]) + "x  " + card.card_name
		var tooltip = card.card_name + "\n" + rarity_name(card_rarity[card_id])
		if not card.attribute in ["spell", "trap"]:
			tooltip += "\nATK " + String(card.atk) + " / DEF " + String(card.def)
		list.add_item(line, CardSorter.get_artwork(card_id))
		list.set_item_custom_fg_color(list.get_item_count() - 1, RARITY_COLORS.get(card_rarity[card_id], Color(1, 1, 1)))
		list.set_item_tooltip(list.get_item_count() - 1, tooltip)
	return ids

static func deck_list(rect : Rect2) -> ItemList:
	var list = ItemList.new()
	list.rect_position = rect.position
	list.rect_size = rect.size
	list.fixed_icon_size = Vector2(34, 34)
	list.icon_mode = ItemList.ICON_MODE_LEFT
	list.add_font_override("font", font(14))
	list.add_stylebox_override("bg", style(Color(0, 0, 0, 0.35), Color(0, 0, 0, 0), 0, 4))
	list.add_stylebox_override("selected", style(Color(0.3, 0.3, 0.6, 0.6), GOLD, 1, 3))
	list.add_stylebox_override("selected_focus", style(Color(0.3, 0.3, 0.6, 0.6), GOLD, 1, 3))
	list.focus_mode = Control.FOCUS_NONE
	return list

class DeckSorter:
	func sort(a, b) -> bool:
		var card_a = CardList.card_list[a]
		var card_b = CardList.card_list[b]
		var a_monster = not card_a.attribute in ["spell", "trap"]
		var b_monster = not card_b.attribute in ["spell", "trap"]
		if a_monster != b_monster:
			return a_monster
		if a_monster and card_a.atk != card_b.atk:
			return card_a.atk > card_b.atk
		return card_a.card_name < card_b.card_name

#Something card_info_box.update_user_interface() can read, for cards that aren't on screen as a card node
class InfoProxy extends Node:
	var this_card_id : String = "00000"
	var this_card_flags : Dictionary = {
		"is_defense_position" : false,
		"has_field_boost" : false,
		"is_facedown" : false,
		"has_battled" : false,
		"fusion_type" : null,
		"atk_up" : 0,
		"def_up" : 0,
		"ignore_effects" : false,
	}
