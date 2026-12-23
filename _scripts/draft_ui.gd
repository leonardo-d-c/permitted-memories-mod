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
	"MR" : Color(1.0, 0.32, 0.32),
}
const RARITY_NAMES = {
	"C"  : {"en" : "Common", "pt" : "Comum"},
	"R"  : {"en" : "Rare", "pt" : "Rara"},
	"SR" : {"en" : "Super Rare", "pt" : "Super Rara"},
	"UR" : {"en" : "Ultra Rare", "pt" : "Ultra Rara"},
	"MR" : {"en" : "Mega Rare", "pt" : "Mega Rara"},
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

#Same silver button and font as the main menu buttons (big_menu_button.png + BankGothic with outline)
const MENU_BUTTON_TEXTURE = "res://_resources/menu_screen/big_menu_button.png"
const MENU_BUTTON_MARGIN = 22 #keeps the cut corners of the texture from stretching

static func menu_button_style(tint : Color) -> StyleBoxTexture:
	var s = StyleBoxTexture.new()
	s.texture = load(MENU_BUTTON_TEXTURE)
	s.margin_left = MENU_BUTTON_MARGIN
	s.margin_right = MENU_BUTTON_MARGIN
	s.margin_top = MENU_BUTTON_MARGIN
	s.margin_bottom = MENU_BUTTON_MARGIN
	s.modulate_color = tint
	#The texture margins would otherwise also pad the text and make the button grow
	s.content_margin_left = 12
	s.content_margin_right = 12
	s.content_margin_top = 2
	s.content_margin_bottom = 2
	return s

static func button(text : String, size : Vector2, font_size : int = 26) -> Button:
	var b = Button.new()
	b.text = text
	b.rect_min_size = size
	b.rect_size = size
	b.rect_pivot_offset = size / 2
	b.focus_mode = Control.FOCUS_NONE
	
	var f = font(font_size)
	f.outline_size = 2
	f.outline_color = Color(0, 0, 0, 1)
	f.extra_spacing_char = -1
	b.add_font_override("font", f)
	b.add_color_override("font_color", Color(1, 1, 1))
	b.add_color_override("font_color_hover", Color(1, 1, 1))
	b.add_color_override("font_color_pressed", Color(0.9, 0.9, 0.9))
	b.add_color_override("font_color_disabled", Color(0.6, 0.6, 0.6))
	b.add_stylebox_override("normal", menu_button_style(Color(1, 1, 1)))
	b.add_stylebox_override("hover", menu_button_style(Color(1.25, 1.25, 1.25)))
	b.add_stylebox_override("pressed", menu_button_style(Color(0.85, 0.85, 0.85)))
	b.add_stylebox_override("disabled", menu_button_style(Color(0.5, 0.5, 0.5)))
	
	#Black shadow behind it, like the main menu buttons
	var shadow = NinePatchRect.new()
	shadow.texture = load(MENU_BUTTON_TEXTURE)
	shadow.patch_margin_left = MENU_BUTTON_MARGIN
	shadow.patch_margin_right = MENU_BUTTON_MARGIN
	shadow.patch_margin_top = MENU_BUTTON_MARGIN
	shadow.patch_margin_bottom = MENU_BUTTON_MARGIN
	shadow.modulate = Color(0, 0, 0, 1)
	shadow.show_behind_parent = true
	shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shadow.rect_position = Vector2(6, 6)
	shadow.rect_size = size
	b.add_child(shadow)
	
	#Same click "squish" as the other menus
	b.connect("button_down", b, "set_scale", [Vector2(0.92, 0.92)])
	b.connect("button_up", b, "set_scale", [Vector2(1, 1)])
	b.connect("mouse_exited", b, "set_scale", [Vector2(1, 1)])
	return b

#Yes/No popup over the whole screen. Calls target.method() only if the player confirms.
static func confirm_popup(parent : Node, text : String, confirm_text : String, cancel_text : String, target : Object, method : String, extra_height : int = 0) -> Control:
	var blocker = ColorRect.new()
	blocker.color = Color(0, 0, 0, 0.7)
	blocker.rect_size = Vector2(1280, 720)
	blocker.mouse_filter = Control.MOUSE_FILTER_STOP #nothing behind it can be clicked
	parent.add_child(blocker)
	
	var box = panel(Rect2(290, 220 - extra_height / 2, 700, 260 + extra_height))
	blocker.add_child(box)
	var message = label(text, 20)
	message.align = Label.ALIGN_CENTER
	message.rect_position = Vector2(30, 30)
	box.add_child(message)
	make_wrapping(message, Vector2(640, 100 + extra_height))
	
	var confirm = button(confirm_text, Vector2(280, 56), 28)
	confirm.rect_position = Vector2(50, 170 + extra_height)
	box.add_child(confirm)
	var cancel = button(cancel_text, Vector2(280, 56), 28)
	cancel.rect_position = Vector2(370, 170 + extra_height)
	box.add_child(cancel)
	
	confirm.connect("pressed", blocker, "queue_free")
	confirm.connect("pressed", target, method)
	cancel.connect("pressed", blocker, "queue_free")
	cancel.connect("pressed", SoundControl, "play_sound", ["poc_decide"])
	return blocker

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
#Mega Rare copies (overframes) get a line of their own, marked "(MR)".
static func fill_deck_list(list : ItemList, deck : Array, rarities : Array) -> Array:
	list.clear()
	var counts : Dictionary = {} #line key ("ID" or "ID_of") -> copies
	var card_rarity : Dictionary = {}
	for i in range(deck.size()):
		var rarity = rarities[i] if i < rarities.size() else DraftMode.get_rarity(deck[i])
		var key = deck[i] + "_of" if rarity == "MR" else deck[i]
		counts[key] = int(counts.get(key, 0)) + 1
		card_rarity[key] = rarity

	var keys : Array = counts.keys()
	keys.sort_custom(DeckSorter.new(), "sort")
	var ids : Array = []
	for key in keys:
		var card_id = AltCards.base_id(key)
		var card = CardList.card_list[card_id]
		var line = String(counts[key]) + "x  " + card.card_name
		if card_rarity[key] == "MR":
			line += "  (MR)"
		var tooltip = card.card_name + "\n" + rarity_name(card_rarity[key])
		if not card.attribute in ["spell", "trap"]:
			tooltip += "\nATK " + String(card.atk) + " / DEF " + String(card.def)
		list.add_item(line, CardSorter.get_artwork(card_id))
		list.set_item_custom_fg_color(list.get_item_count() - 1, RARITY_COLORS.get(card_rarity[key], Color(1, 1, 1)))
		list.set_item_tooltip(list.get_item_count() - 1, tooltip)
		list.set_item_metadata(list.get_item_count() - 1, key) #"ID_of" for Mega Rare (overframe) lines
		ids.append(card_id)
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
		var card_a = CardList.card_list[AltCards.base_id(a)]
		var card_b = CardList.card_list[AltCards.base_id(b)]
		var a_monster = not card_a.attribute in ["spell", "trap"]
		var b_monster = not card_b.attribute in ["spell", "trap"]
		if a_monster != b_monster:
			return a_monster
		if a_monster and card_a.atk != card_b.atk:
			return card_a.atk > card_b.atk
		if card_a.card_name != card_b.card_name:
			return card_a.card_name < card_b.card_name
		return a < b #normal copies before the Mega Rare ones

#Something card_info_box.update_user_interface() can read, for cards that aren't on screen as a card node
class InfoProxy extends Node:
	var this_card_id : String = "00000"
	var this_card_variant : String = "" #"of" = overframe (Mega Rare)
	
	#Shows the card of an ItemList line filled by fill_deck_list()
	func show_list_item(list : ItemList, index : int, card_id : String):
		this_card_id = card_id
		var key = list.get_item_metadata(index)
		this_card_variant = AltCards.key_variant(key) if typeof(key) == TYPE_STRING else ""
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
