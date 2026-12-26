@tool
class_name RhythmBlock
extends StaticBody2D

## Rytmický blok: dvě sady (A / B) se v rytmu sdílených hodin střídají pevné / duch: sada A je
## pevná v první půlce cyklu `period`, sada B ve druhé. 0.4 s před přepnutím bloky blikají.
## Blok nezpevní, dokud v něm hráč je (jako kazetové bloky v Celeste). Počátek = levý horní roh.

const TILE := 16.0
const PLATE := preload("res://assets/hazards/clock_block.png") # rám 24x24: vlevo sada A (mosaz), vpravo B (tyrkys)
const GEAR := preload("res://assets/hazards/clock_gear.png") # 9x9, stejné pořadí

@export var size: Vector2i = Vector2i(2, 1):
	set(val):
		size = val
		queue_redraw()
@export var set_b: bool = false:
	set(val):
		set_b = val
		queue_redraw()
@export var period: float = 2.0
@export var offset: float = 0.0
@export var warn_time: float = 0.4

var col: CollisionShape2D = null
var overlap: Area2D = null
var solid: bool = true
var warning: bool = false
var plate := StyleBoxTexture.new()

func _ready():
	plate.texture = PLATE
	plate.set_texture_margin_all(6.0)
	plate.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	plate.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	if Engine.is_editor_hint():
		return
	collision_layer = 1
	var px := Vector2(size) * TILE
	col = CollisionShape2D.new()
	col.shape = RectangleShape2D.new()
	col.shape.size = px
	col.position = px / 2.0
	add_child(col)
	overlap = Area2D.new()
	overlap.collision_layer = 0
	overlap.collision_mask = 1
	var oc := CollisionShape2D.new()
	oc.shape = RectangleShape2D.new()
	oc.shape.size = px - Vector2(2, 2)
	oc.position = px / 2.0
	overlap.add_child(oc)
	add_child(overlap)

func _physics_process(_delta):
	if Engine.is_editor_hint():
		return
	var should_be_solid := _wants_solid()
	if should_be_solid and not solid and HazardKill.player_in(overlap):
		should_be_solid = false # počká, až hráč odejde
	if should_be_solid != solid:
		solid = should_be_solid
		col.disabled = not solid
	queue_redraw()

## Má být blok teď pevný? Nastaví i varování (přelud v mirage.gd si to řídí jinak).
func _wants_solid() -> bool:
	var half := period / 2.0
	var p := BeatClock.phase(period, offset)
	warning = fmod(p, half) > half - warn_time
	return (p < half) != set_b

func _draw():
	var px := Vector2(size) * TILE
	var base := Color(0.25, 0.9, 0.75) if set_b else Color(0.85, 0.65, 0.28)
	var blink := warning and fmod(BeatClock.time if not Engine.is_editor_hint() else 0.0, 0.1) < 0.05
	if solid or Engine.is_editor_hint():
		var tint := Color(0.7, 0.7, 0.7) if blink else Color.WHITE
		var set_x := 1.0 if set_b else 0.0
		plate.region_rect = Rect2(set_x * 24.0, 0.0, 24.0, 24.0)
		plate.modulate_color = tint
		draw_style_box(plate, Rect2(Vector2.ZERO, px))
		var bar := Rect2(5.0, floorf(px.y / 2.0) - 2.0, px.x - 10.0, 4.0)
		if size.x > 1: # vlevo ozubené kolečko, vedle něj budík se zbývajícím časem
			draw_texture_rect_region(GEAR, Rect2(4.0, floorf(px.y / 2.0) - 5.0, 9.0, 9.0), Rect2(set_x * 9.0, 0.0, 9.0, 9.0), tint)
			bar = Rect2(15.0, bar.position.y, px.x - 20.0, 4.0)
		if not Engine.is_editor_hint(): # ubývající proužek: kolik času blok ještě vydrží
			var half := period / 2.0
			var left := 1.0 - fmod(BeatClock.phase(period, offset), half) / half
			draw_rect(bar, Color(0.09, 0.07, 0.1))
			draw_rect(Rect2(bar.position + Vector2.ONE, Vector2(floorf((bar.size.x - 2.0) * left), 2)), base.lightened(0.45))
	else:
		# Duch: čárkovaný obrys; před zpevněním bliká
		var c := Color(base.r, base.g, base.b, 0.8 if blink else 0.35)
		for x in range(0, int(px.x), 4):
			draw_line(Vector2(x, 0), Vector2(x + 2, 0), c, 1.0)
			draw_line(Vector2(x, px.y - 1), Vector2(x + 2, px.y - 1), c, 1.0)
		for y in range(0, int(px.y), 4):
			draw_line(Vector2(0, y), Vector2(0, y + 2), c, 1.0)
			draw_line(Vector2(px.x - 1, y), Vector2(px.x - 1, y + 2), c, 1.0)
