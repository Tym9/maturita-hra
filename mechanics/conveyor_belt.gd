@tool
class_name ConveyorBelt
extends StaticBody2D

## Pás dopravníku: kdo na něm stojí (shora i s obrácenou gravitací zespodu), toho veze rychlostí
## `speed` (constant_linear_velocity); seskok do 0.1 s přičte rychlost pásu (player.set_lift_velocity).
## Šipky na pásu ukazují směr. Počátek = levý horní roh, `width` v dlaždicích, záporná `speed` = doleva.

const FRAME := preload("res://assets/props/belt.png")
const MOVE := preload("res://assets/props/belt_move.png") # řádek 0 doprava, 1 doleva
const WHEEL := preload("res://assets/props/belt_wheel.png")
const TILE := 16.0

@export var width: int = 4:
	set(val):
		width = maxi(1, val)
		queue_redraw()
@export var speed: float = 60.0

var frame_box := PropArt.bar(FRAME, 8)
var rider_area: Area2D = null
var anim: float = 0.0

func _ready():
	if Engine.is_editor_hint():
		return
	collision_layer = 1
	constant_linear_velocity = Vector2(speed, 0.0)
	var col := CollisionShape2D.new()
	col.shape = RectangleShape2D.new()
	col.shape.size = Vector2(width * TILE, TILE)
	col.position = Vector2(width * TILE, TILE) / 2.0
	add_child(col)
	rider_area = Area2D.new()
	rider_area.collision_layer = 0
	rider_area.collision_mask = 1
	var rc := CollisionShape2D.new()
	rc.shape = RectangleShape2D.new()
	rc.shape.size = Vector2(width * TILE, TILE + 4.0)
	rc.position = Vector2(width * TILE, TILE) / 2.0
	rider_area.add_child(rc)
	add_child(rider_area)

func _physics_process(delta):
	anim += delta
	queue_redraw()
	if Engine.is_editor_hint():
		return
	var rider = HazardKill.player_in(rider_area)
	if rider and rider.is_on_floor():
		rider.set_lift_velocity(constant_linear_velocity)

func _draw():
	var w := width * TILE
	draw_style_box(frame_box, Rect2(0, 0, w, TILE))
	# Články a šipky plují ve směru pásu (vzor se opakuje po 8 px)
	var from := Rect2(floorf(fposmod(-anim * speed, TILE)), 16.0 if speed < 0.0 else 0.0, TILE, TILE)
	for i in width:
		draw_texture_rect_region(MOVE, Rect2(i * TILE, 0, TILE, TILE), from)
	var turn := Rect2(8.0 * (int(anim * absf(speed) / 6.0) % 2), 0, 8, 8)
	for x in [0.0, w - 8.0]:
		draw_texture_rect_region(WHEEL, Rect2(x, 6, 8, 8), turn)
