@tool
class_name Guidepost
extends Node2D

## Dřevěný rozcestník (tutoriál): počátek uzlu = pata kůlu na zemi, na desce klávesa (`key_text`).
## Když hráč přijde blízko, nad cedulí se rozvine pergamen s návodem (`text`), po odchodu zmizí.

const POST_HEIGHT := 18.0
const BOARD_HEIGHT := 12.0
const SHOW_RANGE := Vector2(56.0, 72.0) # vodorovně / svisle od paty kůlu
const FADE_SPEED := 5.0
const POST := preload("res://assets/props/sign_post.png")
const INK := Color(0.25, 0.16, 0.08)

@export var key_text: String = "W":
	set(val):
		key_text = val
		queue_redraw()
@export_multiline var text: String = ""
@export var pad_key: String = "" ## totéž pro ovladač (prázdné = stejné)
@export_multiline var pad_text: String = ""

var panel: Label = null
var sign_box := PropArt.bar(preload("res://assets/props/sign.png"), 4, 4)

func _ready():
	z_index = -1 # za hráčem
	if Engine.is_editor_hint():
		return
	panel = Label.new()
	panel.text = text
	panel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_theme_font_size_override("font_size", 8)
	panel.add_theme_color_override("font_color", INK)
	panel.add_theme_constant_override("line_spacing", -3)
	var paper := PropArt.bar(preload("res://assets/props/paper.png"), 3, 3)
	paper.set_content_margin_all(4)
	panel.add_theme_stylebox_override("normal", paper)
	panel.modulate.a = 0.0
	panel.z_index = 10 # nad hráčem i dlaždicemi
	add_child(panel)
	Pad.track(panel, pad_text)
	Pad.changed.connect(_layout)
	_layout()

func _layout():
	panel.reset_size()
	var size := panel.get_combined_minimum_size()
	panel.size = size
	panel.position = Vector2(-size.x / 2.0, -POST_HEIGHT - BOARD_HEIGHT - 4.0 - size.y).round()
	panel.set_meta("home", panel.position)
	queue_redraw()

func _process(delta):
	if Engine.is_editor_hint() or panel == null:
		return
	var player := get_tree().get_first_node_in_group("player") as Node2D
	var d := player.global_position - global_position if player else SHOW_RANGE * 2.0
	var near := absf(d.x) < SHOW_RANGE.x and absf(d.y) < SHOW_RANGE.y
	panel.modulate.a = move_toward(panel.modulate.a, 1.0 if near else 0.0, FADE_SPEED * delta)
	# Pergamen nesmí vyjet z obrazu (cedule u kraje místnosti nebo vysoko pod stropem)
	var view := get_viewport().get_canvas_transform().affine_inverse() * get_viewport().get_visible_rect()
	var home: Vector2 = global_position + panel.get_meta("home")
	panel.global_position = Vector2(clampf(home.x, view.position.x + 2.0, view.end.x - panel.size.x - 2.0),
		maxf(home.y, view.position.y + 2.0)).round()

func _key() -> String:
	if pad_key != "" and not Engine.is_editor_hint() and Pad.active:
		return " ".join(Array(pad_key.split(" ")).map(Pad.button))
	return key_text

func _board_width() -> float:
	return maxf(16.0, _key().length() * 5.0 + 6.0)

func _draw():
	draw_texture(POST, Vector2(-2, -POST_HEIGHT))
	var w := _board_width()
	var board := Rect2(roundf(-w / 2.0), -POST_HEIGHT - BOARD_HEIGHT + 2.0, w, BOARD_HEIGHT)
	draw_style_box(sign_box, board)
	draw_string(ThemeDB.fallback_font, Vector2(board.position.x, board.end.y - 3.0), _key(), HORIZONTAL_ALIGNMENT_CENTER, w, 8, Color(1.0, 0.92, 0.7))
