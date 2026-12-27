@tool
class_name TeslaArc
extends Node2D

## Tesla oblouk: mezi dvěma cívkami v rytmu sdílených hodin (BeatClock) přeskakuje smrtící výboj.
## 0.4 s předem cívky zjasní a jiskří (ještě bez nebezpečí). Počátek = první cívka, druhá leží
## `length` dlaždic ve směru `direction`.

const TILE := 16.0
const BEAM_HITBOX := 4.0 # tloušťka smrtící oblasti (výboj se kreslí ~9 px)
const HITBOX_MARGIN := 3.0
const COIL := preload("res://assets/props/tesla_coil.png") # klid, 2× varování, 2× výboj (tools/create_prop_assets.py)
const GLOW := preload("res://assets/props/glow_warm.png")
const FPS := 15.0 # výboj se mění po snímcích jako ostatní pixel art, ne každý tik
const BALL := 7.0 # kde končí koule cívky a začíná výboj

@export var length: int = 4:
	set(val):
		length = maxi(1, val)
		queue_redraw()
@export var direction: Vector2 = Vector2.RIGHT:
	set(val):
		direction = val
		queue_redraw()
@export var period: float = 2.0
@export var on_time: float = 1.0
@export var offset: float = 0.0
@export var warn_time: float = 0.4

var warning: bool = false
var dangerous: bool = false
var kill_area: Area2D = null
var progress: float = 0.0 # varování 0..1
var frame: int = 0

func _ready():
	if Engine.is_editor_hint():
		return
	kill_area = Area2D.new()
	kill_area.collision_layer = 0
	kill_area.collision_mask = 1
	kill_area.rotation = Vector2.RIGHT.angle_to(direction)
	var col := CollisionShape2D.new()
	col.shape = RectangleShape2D.new()
	col.shape.size = Vector2(length * TILE - 2.0 * HITBOX_MARGIN, BEAM_HITBOX)
	col.position = Vector2(length * TILE / 2.0, 0.0)
	kill_area.add_child(col)
	add_child(kill_area)

func _physics_process(_delta):
	if Engine.is_editor_hint():
		return
	var p := BeatClock.phase(period, offset)
	warning = p < warn_time
	dangerous = p >= warn_time and p < warn_time + on_time
	if dangerous:
		HazardKill.check(kill_area)
	progress = clampf(p / warn_time, 0.0, 1.0) if warn_time > 0.0 else 1.0
	var now := int(p * FPS) * 3 + (2 if dangerous else 1 if warning else 0) # stav v čísle: začátek výboje se kreslí hned
	if now != frame:
		frame = now
		queue_redraw()

func _draw():
	var angle := Vector2.RIGHT.angle_to(direction)
	var end := length * TILE
	var tile := 0
	draw_set_transform(Vector2.ZERO, angle)
	if dangerous or warning:
		var rng := RandomNumberGenerator.new()
		rng.seed = hash(Vector3(position.x, position.y, frame))
		for x in [0.0, end]:
			draw_texture(GLOW, Vector2(x - 28.0, -28.0), Color(1, 1, 1, 0.9 if dangerous else 0.6 * progress))
		if dangerous:
			tile = 3 + int(frame / 3.0) % 2
			var path := _path(BALL, end - BALL, 0, rng)
			for i in 2: # vedlejší jiskry odskakující od výboje
				var from: Vector2i = path[rng.randi_range(0, path.size() - 1)]
				_bolt(_fork(from, rng), [[1, Color("e2501e")]])
			_bolt(path, [[9, Color(0.89, 0.31, 0.12, 0.22)], [6, Color("a82a1c")], [4, Color("ff8e2e")], [2, Color("fff4d8")]])
		else:
			tile = 1 if progress < 0.5 else 2
			for x in range(int(BALL) + 2, int(end - BALL), 4): # kudy výboj povede
				draw_rect(Rect2(x, -1, 1, 2), Color(0.89, 0.31, 0.12, 0.3 + 0.4 * progress))
			var reach := lerpf(3.0, end * 0.35, progress)
			_bolt(_path(BALL, BALL + reach, 3, rng), [[2, Color("e2501e")]])
			_bolt(_path(end - BALL - reach, end - BALL, -3, rng), [[2, Color("e2501e")]])
	draw_texture_rect_region(COIL, Rect2(-8, -8, 16, 16), Rect2(tile * 16, 0, 16, 16))
	draw_set_transform(direction * end, angle, Vector2(-1, 1))
	draw_texture_rect_region(COIL, Rect2(-8, -8, 16, 16), Rect2(tile * 16, 0, 16, 16))
	if Engine.is_editor_hint():
		draw_set_transform(Vector2.ZERO, angle)
		draw_line(Vector2.ZERO, Vector2(end, 0.0), Color(1.0, 0.35, 0.1, 0.4), 1.0)

## Klikatá cesta po celých pixelech (x, y) od `from` do `to`. loose: 0 = oba konce v ose, 1.. = konec volný, záporné = začátek volný.
func _path(from: float, to: float, loose: int, rng: RandomNumberGenerator) -> Array[Vector2i]:
	var pts: Array[Vector2i] = []
	var at := Vector2i(int(from), rng.randi_range(-3, 3) if loose < 0 else 0)
	while at.x < int(to):
		var next := Vector2i(mini(int(to), at.x + rng.randi_range(3, 7)), rng.randi_range(-3, 3))
		if next.x == int(to) and loose <= 0:
			next.y = 0
		for x in range(at.x, next.x):
			pts.append(Vector2i(x, roundi(lerpf(at.y, next.y, float(x - at.x) / (next.x - at.x)))))
		at = next
	return pts

func _fork(from: Vector2i, rng: RandomNumberGenerator) -> Array[Vector2i]:
	var pts: Array[Vector2i] = []
	var side := 1 if rng.randf() < 0.5 else -1
	var slope := rng.randf_range(0.5, 1.2)
	for i in rng.randi_range(4, 8):
		pts.append(from + Vector2i(i, side * roundi(i * slope)))
	return pts

## Vrstvy [tloušťka, barva] od nejširší; sloupec sahá i k výšce sousedního, aby se čára nepřerušila.
func _bolt(path: Array[Vector2i], layers: Array) -> void:
	for layer in layers:
		var last: int = path[0].y if path else 0
		for p in path:
			var top := mini(p.y, last)
			draw_rect(Rect2(p.x, top - layer[0] / 2, 1, absi(p.y - last) + layer[0]), layer[1])
			last = p.y
