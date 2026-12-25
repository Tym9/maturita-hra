@tool
class_name DrillableRock
extends StaticBody2D

## Vrtatelná skála: pevný popraskaný blok, který hráč provrtá vrtákem (nástroj "drill" ve slotu, viz
## player.start_drill) - po 2 s vrtání se rozpadne. Bez vrtáku je to obyčejná zeď.
## Počátek = levý horní roh, `size` v dlaždicích. Obnoví se při room_reset (skupina "room_reset").

const TILE := 16.0
const CRACK := [Vector2(2, 3), Vector2(3, 4), Vector2(4, 4), Vector2(5, 5), Vector2(6, 6), Vector2(7, 7), Vector2(8, 7), Vector2(9, 6), Vector2(10, 6), Vector2(11, 5), Vector2(12, 4), Vector2(13, 4), Vector2(7, 8), Vector2(7, 9), Vector2(6, 10), Vector2(6, 11), Vector2(5, 12), Vector2(5, 13), Vector2(9, 8), Vector2(10, 9), Vector2(11, 10)]

@export var size: Vector2i = Vector2i(1, 3):
	set(val):
		size = val
		queue_redraw()

var col: CollisionShape2D = null
var broken: bool = false

func _ready():
	if Engine.is_editor_hint():
		return
	add_to_group("room_reset")
	collision_layer = 1
	var px := Vector2(size) * TILE
	col = CollisionShape2D.new()
	col.shape = RectangleShape2D.new()
	col.shape.size = px
	col.position = px / 2.0
	add_child(col)

func shatter():
	if broken:
		return
	broken = true
	Audio.play("crumble")
	col.disabled = true
	var debris := CPUParticles2D.new()
	debris.one_shot = true
	debris.explosiveness = 1.0
	debris.amount = 10 * size.x * size.y
	debris.lifetime = 0.6
	debris.spread = 180.0
	debris.gravity = Vector2(0, 400)
	debris.initial_velocity_min = 40.0
	debris.initial_velocity_max = 110.0
	debris.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	debris.emission_rect_extents = Vector2(size) * TILE / 2.0
	debris.position = Vector2(size) * TILE / 2.0
	debris.color = Color(0.35, 0.3, 0.32)
	add_child(debris)
	debris.emitting = true
	queue_redraw()

func _draw():
	if broken:
		return
	var px := Vector2(size) * TILE
	for x in size.x:
		for y in size.y:
			var sides := (BlockArt.UP if y == 0 else 0) | (BlockArt.DOWN if y == size.y - 1 else 0) | (BlockArt.LEFT if x == 0 else 0) | (BlockArt.RIGHT if x == size.x - 1 else 0)
			draw_texture_rect_region(BlockArt.SHEET, Rect2(Vector2(x, y) * TILE, Vector2(TILE, TILE)), BlockArt.region(BlockArt.ROCK, Vector2i(x, y), sides), Color(0.82, 0.76, 0.74))
	# Praskliny po dlaždicích = čitelný signál "tohle jde prorazit"
	for x in size.x:
		for y in size.y:
			var o := Vector2(x, y) * TILE
			for p in CRACK: # tmavá puklina se světlou hranou
				draw_rect(Rect2(o + p + Vector2(0, 1), Vector2.ONE), Color(0.78, 0.7, 0.62))
			for p in CRACK:
				draw_rect(Rect2(o + p, Vector2.ONE), Color(0.07, 0.05, 0.07))
