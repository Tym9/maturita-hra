class_name GameTheme
extends RefCounted

## Společný vzhled oken (batoh, truhla, krámek, pauza, dialog, konec kapitoly): mosazný rám, tlačítka a tři druhy popisků
## (theme_type_variation): "Title" = štítek s nadpisem, "Info" = text v prohlubni, "Hint" = nápověda ovládání.

const WINDOW := preload("res://assets/hud/window.png")
const TITLE := preload("res://assets/hud/title.png")
const INSET := preload("res://assets/hud/inset.png")
const BUTTON := preload("res://assets/hud/button.png") # klid, vybrané, stisknuté

const CREAM := Color(0.93, 0.88, 0.78)
const DIM := Color(0.7, 0.65, 0.58)
const GOLD := Color(1.0, 0.86, 0.5)

static func make() -> Theme:
	var t := Theme.new()
	t.default_font_size = 8
	var window := PropArt.bar(WINDOW, 12, 12)
	window.content_margin_left = 11
	window.content_margin_right = 11
	window.content_margin_top = 9
	window.content_margin_bottom = 9
	t.set_stylebox("panel", "Panel", window)
	t.set_stylebox("panel", "PanelContainer", window)
	for state in ["normal", "disabled", "hover", "focus", "pressed", "hover_pressed"]:
		var box := PropArt.bar(BUTTON, 10, 4)
		box.region_rect = Rect2(0 if state in ["normal", "disabled"] else 56 if "pressed" in state else 28, 0, 28, 16)
		box.content_margin_left = 11
		box.content_margin_right = 11
		box.content_margin_top = 0
		box.content_margin_bottom = 0
		t.set_stylebox(state, "Button", box)
	t.set_color("font_color", "Button", CREAM)
	t.set_color("font_disabled_color", "Button", DIM)
	for state in ["font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
		t.set_color(state, "Button", GOLD)
	t.set_color("font_color", "Label", CREAM)
	var plate := PropArt.bar(TITLE, 7, 8) # nýty leží celé v horním okraji, opakováním by se rozpůlily
	plate.texture_margin_bottom = 4
	_label(t, "Title", Color(0.13, 0.08, 0.06), 8, plate, Vector2(12, 1))
	_label(t, "Info", CREAM, 6, inset(), Vector2(5, 2))
	_label(t, "Hint", GOLD.darkened(0.15), 6, null, Vector2.ZERO)
	return t

## Prohlubeň: pod textem a kolem mřížky předmětů.
static func inset() -> StyleBoxTexture:
	return PropArt.bar(INSET, 3, 3)

## Prohlubeň kreslená za obsahem prvku, který sám pozadí nemá (tabulky statistik).
static func sink(c: Control):
	var box := inset()
	c.draw.connect(func(): c.draw_style_box(box, Rect2(Vector2(-5, -2), c.size + Vector2(10, 4))))

## Pozadí celoobrazovkového okna: ztmavená krajina ve stylu kapitoly.
static func backdrop(screen: Control, style: int):
	var decor := RoomDecor.new()
	decor.style = style
	decor.modulate = Color(0.45, 0.42, 0.5)
	screen.add_child(decor)
	screen.move_child(decor, 0)

static func _label(t: Theme, type: String, color: Color, font_size: int, box: StyleBox, margin: Vector2):
	t.set_type_variation(type, "Label")
	t.set_color("font_color", type, color)
	t.set_font_size("font_size", type, font_size)
	t.set_constant("line_spacing", type, 0)
	if box:
		box.content_margin_left = margin.x
		box.content_margin_right = margin.x
		box.content_margin_top = margin.y
		box.content_margin_bottom = margin.y
		t.set_stylebox("normal", type, box)
