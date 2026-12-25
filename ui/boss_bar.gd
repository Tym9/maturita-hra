class_name BossBar
extends CanvasLayer

## Ukazatel životů bosse nahoře uprostřed (ve stropě arény; dole by ho zakryly sloty výstroje).
## Mosazný rámeček, jméno, právě ubraný kus chvíli svítí bíle a dojíždí. Používá ho Správce reaktoru
## i minibossové: vytvoří ho BossBar.create() a každý snímek dostane hodnotu přes set_hp().

const FRAME := preload("res://assets/hud/bar.png") # stejný rámeček má i zdraví hráče
const SHINE := Color(1, 1, 1, 0.28) # lesk a stín skla
const SHADE := Color(0, 0, 0, 0.28)
const X := 70.0 # mezi ukazatelem zdraví vlevo a počtem zabití vpravo
const Y := 12.0
const W := 180.0
const H := 5.0
const LAG_SPEED := 40.0 # px za sekundu
const COL_FILL := Color(0.9, 0.3, 0.25)

var max_hp: int = 1
var fill: ColorRect
var lag: ColorRect

## Ukazatel jako dítě `owner_node`; `marks` = hodnoty životů, kde je ryska (hranice fáze).
static func create(owner_node: Node, title: String, maximum: int, marks: Array = []) -> BossBar:
	var bar := BossBar.new()
	bar.max_hp = maxi(maximum, 1)
	owner_node.add_child(bar)
	bar._build(title, marks)
	return bar

func set_hp(hp: int, color: Color = COL_FILL):
	fill.size.x = W * clampi(hp, 0, max_hp) / max_hp
	fill.color = color

func _process(delta):
	lag.size.x = maxf(fill.size.x, lag.size.x - LAG_SPEED * delta)

func _build(title: String, marks: Array):
	var label := Label.new()
	label.text = title
	label.position = Vector2(X, 0)
	label.size = Vector2(W, 10)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 8)
	label.add_theme_color_override("font_color", Color(1, 0.9, 0.5))
	label.add_theme_color_override("font_outline_color", Color(0.08, 0.06, 0.1))
	label.add_theme_constant_override("outline_size", 3)
	add_child(label)
	var frame := Panel.new()
	frame.add_theme_stylebox_override("panel", PropArt.bar(FRAME, 2, 2))
	frame.position = Vector2(X - 2, Y - 2)
	frame.size = Vector2(W + 4, H + 4)
	add_child(frame)
	lag = _rect(Color(1, 0.95, 0.8), Vector2(X, Y), Vector2(W, H))
	fill = _rect(COL_FILL, Vector2(X, Y), Vector2(W, H))
	_rect(SHINE, Vector2(X, Y), Vector2(W, 1))
	_rect(SHADE, Vector2(X, Y + H - 1), Vector2(W, 1))
	for m in marks:
		_rect(Color(1, 1, 1, 0.8), Vector2(X + W * m / max_hp, Y - 1), Vector2(1, H + 2))

func _rect(color: Color, pos: Vector2, size: Vector2) -> ColorRect:
	var r := ColorRect.new()
	r.color = color
	r.position = pos
	r.size = size
	add_child(r)
	return r
