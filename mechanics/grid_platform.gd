@tool
class_name GridPlatform
extends StaticBody2D

## Modulární čtvercová plošina (16x16 px dlaždice)
## Automaticky spravuje kolizní tvar CollisionShape2D a kreslí se texturami bloků (BlockArt) podle motivu.

const THEME_STEAM_BRONZE = 0
const THEME_INDUSTRIAL_SLATE = 1
const THEME_RUST_MINES = 2
const THEME_HIGH_TECH = 3
const THEME_SURFACE_GRASS = 4
const THEME_WOOD_TIMBER = 5
const THEME_STONE_MASONRY = 6
## Materiál (BlockArt) ke každému motivu
const MATERIALS := [BlockArt.BRASS, BlockArt.STONE, BlockArt.SCRAP, BlockArt.STONE, BlockArt.EARTH, BlockArt.WOOD, BlockArt.STONE]

@export var tiles_x: int = 4:
	set(val):
		tiles_x = maxi(1, val)
		_update_collision()
		queue_redraw()

@export var tiles_y: int = 1:
	set(val):
		tiles_y = maxi(1, val)
		_update_collision()
		queue_redraw()

@export var cell_size: int = 16:
	set(val):
		cell_size = maxi(4, val)
		_update_collision()
		queue_redraw()

@export_enum("Steam Bronze", "Industrial Slate", "Rust Mines", "High Tech", "Surface Grass", "Wood Timber", "Stone Masonry") var theme: int = 0:
	set(val):
		theme = val
		queue_redraw()

@export var one_way: bool = false:
	set(val):
		one_way = val
		_update_collision()

@export var has_top_ledge: bool = true:
	set(val):
		has_top_ledge = val
		queue_redraw()

@export var has_left_ledge: bool = true:
	set(val):
		has_left_ledge = val
		queue_redraw()

@export var has_right_ledge: bool = true:
	set(val):
		has_right_ledge = val
		queue_redraw()

var col_shape: CollisionShape2D = null

func _ready():
	_update_collision()
	queue_redraw()

func _update_collision():
	col_shape = get_node_or_null("CollisionShape2D")
	if not col_shape:
		col_shape = CollisionShape2D.new()
		col_shape.name = "CollisionShape2D"
		add_child(col_shape)
		if Engine.is_editor_hint() and is_inside_tree() and get_tree():
			col_shape.owner = get_tree().edited_scene_root
	
	var total_w = float(tiles_x * cell_size)
	var total_h = float(tiles_y * cell_size)
	
	var rect_shape = col_shape.shape as RectangleShape2D
	if not rect_shape:
		rect_shape = RectangleShape2D.new()
		col_shape.shape = rect_shape
	
	rect_shape.size = Vector2(total_w, total_h)
	# Plošina má počátek (0, 0) v levém horním rohu
	col_shape.position = Vector2(total_w * 0.5, total_h * 0.5)
	col_shape.one_way_collision = one_way

func _draw():
	var cell := Vector2(cell_size, cell_size)
	var at := Vector2i((global_position / cell_size).round())
	for y in tiles_y:
		for x in tiles_x:
			var sides := (BlockArt.UP if y == 0 and has_top_ledge else 0) | (BlockArt.DOWN if y == tiles_y - 1 else 0) \
				| (BlockArt.LEFT if x == 0 and has_left_ledge else 0) | (BlockArt.RIGHT if x == tiles_x - 1 and has_right_ledge else 0)
			var o := Vector2(x, y) * cell
			draw_texture_rect_region(BlockArt.SHEET, Rect2(o, cell), BlockArt.region(MATERIALS[theme], at + Vector2i(x, y), sides))
			if theme == THEME_SURFACE_GRASS and y == 0 and has_top_ledge:
				_draw_grass(o, x)

## Stébla trávy vyrůstající z horní hrany.
func _draw_grass(o: Vector2, tx: int):
	draw_rect(Rect2(o, Vector2(cell_size, 2)), Color(0.42, 0.55, 0.26))
	draw_rect(Rect2(o + Vector2(0, 2), Vector2(cell_size, 1)), Color(0.25, 0.34, 0.18))
	for k in 5:
		var h := float((tx * 3 + k * 5) % 4)
		draw_rect(Rect2(o + Vector2(k * 3.0 + float((tx + k) % 3), -h), Vector2(1, h + 1.0)), Color(0.5, 0.64, 0.3) if (tx + k) % 3 else Color(0.36, 0.48, 0.24))
		draw_rect(Rect2(o + Vector2(k * 3.0 + float((tx * 2 + k) % 3), 3), Vector2(1, 1.0 + h * 0.5)), Color(0.25, 0.34, 0.18))
