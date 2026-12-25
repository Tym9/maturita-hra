@tool
class_name GridSpikes
extends Area2D

## Modulární čtvercové nebezpečné bodáky (16x16 px)
## Kované trny rozžhavené k hrotu do ruda (textura z tools/create_enemy_assets.py), okamžitá smrt při dotyku.

const ORIENTATION_UP = 0
const ORIENTATION_DOWN = 1
const ORIENTATION_LEFT = 2
const ORIENTATION_RIGHT = 3

@export var count: int = 1:
	set(val):
		count = maxi(1, val)
		_update_collision()
		queue_redraw()

@export_enum("UP", "DOWN", "LEFT", "RIGHT") var orientation: int = 0:
	set(val):
		orientation = val
		_update_collision()
		queue_redraw()

@export var cell_size: int = 16:
	set(val):
		cell_size = maxi(8, val)
		_update_collision()
		queue_redraw()

var col_shape: CollisionShape2D = null

const TEXTURE := preload("res://assets/hazards/spikes.png") # 4 varianty 16x16, hrot nahoru, pata na spodním okraji

func _ready():
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	_update_collision()
	queue_redraw()

func _on_body_entered(body):
	if (body.name == "Player" or body.is_in_group("player")) and not Global.cheats:
		if body.has_method("take_damage"):
			body.take_damage(Player.HIT_DAMAGE, global_position)
		if body.has_method("die"):
			body.die()

func _update_collision():
	col_shape = get_node_or_null("CollisionShape2D")
	if not col_shape:
		col_shape = CollisionShape2D.new()
		col_shape.name = "CollisionShape2D"
		add_child(col_shape)
		if Engine.is_editor_hint() and is_inside_tree() and get_tree():
			col_shape.owner = get_tree().edited_scene_root
	
	var rect_shape = col_shape.shape as RectangleShape2D
	if not rect_shape:
		rect_shape = RectangleShape2D.new()
		col_shape.shape = rect_shape
	
	match orientation:
		ORIENTATION_UP:
			rect_shape.size = Vector2(count * cell_size - 4.0, cell_size + 8.0)
			col_shape.position = Vector2(count * cell_size * 0.5, -cell_size * 0.5 + 2.0)
		ORIENTATION_DOWN:
			rect_shape.size = Vector2(count * cell_size - 4.0, cell_size + 8.0)
			col_shape.position = Vector2(count * cell_size * 0.5, cell_size * 0.5 - 2.0)
		ORIENTATION_LEFT:
			rect_shape.size = Vector2(cell_size + 8.0, count * cell_size - 4.0)
			col_shape.position = Vector2(-cell_size * 0.5 + 2.0, count * cell_size * 0.5)
		ORIENTATION_RIGHT:
			rect_shape.size = Vector2(cell_size + 8.0, count * cell_size - 4.0)
			col_shape.position = Vector2(cell_size * 0.5 - 2.0, count * cell_size * 0.5)

func _draw():
	var s := float(cell_size)
	for i in count:
		match orientation: # pata trnů leží na povrchu, hrot míří ven
			ORIENTATION_UP: draw_set_transform(Vector2(i * s, 0.0))
			ORIENTATION_DOWN: draw_set_transform(Vector2((i + 1) * s, 0.0), PI)
			ORIENTATION_LEFT: draw_set_transform(Vector2(0.0, (i + 1) * s), -PI / 2.0)
			ORIENTATION_RIGHT: draw_set_transform(Vector2(0.0, i * s), PI / 2.0)
		var variant := posmod(i * 3 + int(position.x / s) + int(position.y / s), 4)
		draw_texture_rect_region(TEXTURE, Rect2(0.0, -s, s, s), Rect2(variant * 16.0, 0.0, 16.0, 16.0))
