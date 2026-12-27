@tool
class_name MoltenSlag
extends Node2D

## Roztavená struska: smrtící jezírko. Počátek = střed hladiny, `size` = šířka a hloubka v px.
## Volitelně stoupá (`rise_speed` > 0): když je hráč v její místnosti, po `rise_delay` začne hladina
## stoupat až o `max_rise` px; 0.4 s předem víc bublá a vlní se (telegraf). room_reset ji vrátí dolů.
## `direction` = směr stoupání (UP; LEFT/RIGHT pro žhavou stěnu, která se valí do strany).

const TEXTURE := preload("res://assets/props/lava.png") # 8 snímků 32x44: hladina 12 px, pod ní navazující hloubka
const BUBBLE := preload("res://assets/props/lava_bubble.png") # malá, velká, praská
const HITBOX_MARGIN := 3.0

@export var size: Vector2 = Vector2(64, 32):
	set(val):
		size = val
		queue_redraw()
@export var direction: Vector2 = Vector2.UP:
	set(val):
		direction = val
		queue_redraw()
## Rychlost stoupání v px/s (0 = klidné jezírko)
@export var rise_speed: float = 0.0
@export var rise_delay: float = 1.0
@export var max_rise: float = 64.0:
	set(val):
		max_rise = val
		queue_redraw()
@export var warn_time: float = 0.4

var risen: float = 0.0
var timer: float = 0.0
var warning: bool = false
var anim: float = 0.0
var kill_area: Area2D = null
var kill_col: CollisionShape2D = null

func _ready():
	if Engine.is_editor_hint():
		return
	kill_area = Area2D.new()
	kill_area.collision_layer = 0
	kill_area.collision_mask = 1
	kill_area.rotation = Vector2.UP.angle_to(direction)
	kill_col = CollisionShape2D.new()
	kill_col.shape = RectangleShape2D.new()
	kill_area.add_child(kill_col)
	add_child(kill_area)
	Global.room_reset.connect(func():
		risen = 0.0
		timer = 0.0)

func _physics_process(delta):
	if Engine.is_editor_hint():
		return
	anim += delta
	warning = false
	if rise_speed > 0.0 and _player_in_room():
		timer += delta
		warning = timer >= rise_delay - warn_time and timer < rise_delay
		if timer >= rise_delay:
			risen = minf(risen + rise_speed * delta, max_rise)
	# Smrtící oblast = celé jezírko, hladina o pár px níž a boky o pár px užší než grafika
	var top := -risen + HITBOX_MARGIN
	var depth := size.y - top
	if depth > 0.0: # záplava (hloubka 0) nezabíjí, dokud se nerozteče
		kill_col.shape.size = Vector2(size.x - 2.0 * HITBOX_MARGIN, depth)
		kill_col.position = Vector2(0.0, (top + size.y) / 2.0)
		HazardKill.check(kill_area)
	queue_redraw()

func _player_in_room() -> bool:
	var p = get_tree().get_first_node_in_group("player")
	return p != null and p.camera != null and p.camera.current_rect().has_point(global_position)

func _draw():
	draw_set_transform(Vector2.ZERO, Vector2.UP.angle_to(direction))
	var hw := size.x / 2.0
	if Engine.is_editor_hint() and rise_speed > 0.0:
		draw_rect(Rect2(-hw, -max_rise, size.x, max_rise), Color(1.0, 0.45, 0.1, 0.15))
	var surface := -risen
	var depth := size.y + risen
	if depth <= 0.0 and not warning:
		return # záplava ještě neteče: jinak by bubliny prosvítaly do místnosti nad ní a díra by vypadala jako skok do lávy
	draw_rect(Rect2(-hw, surface - 10.0, size.x, 10.0), Color(1.0, 0.45, 0.1, 0.10)) # žár nad hladinou
	draw_rect(Rect2(-hw, surface - 5.0, size.x, 5.0), Color(1.0, 0.5, 0.15, 0.14))
	var frame := int(anim * (16.0 if warning else 6.0)) % 8
	for x in range(0, ceili(size.x), 32):
		var w := minf(32.0, size.x - x)
		var strip := 6.0 + minf(6.0, depth) # nad hladinu sahají vlny, pod ní jen kam je hluboko
		draw_texture_rect_region(TEXTURE, Rect2(-hw + x, surface - 6.0, w, strip), Rect2(frame * 32.0, 0, w, strip))
		for y in range(6, ceili(depth), 32):
			var h := minf(32.0, depth - y)
			draw_texture_rect_region(TEXTURE, Rect2(-hw + x, surface + y, w, h), Rect2(frame * 32.0, 12, w, h))
	# Bubliny rostou a praskají; při telegrafu víc a rychleji
	for i in int(size.x / (12.0 if warning else 26.0)):
		var cycle := fmod(anim * (1.6 if warning else 0.7) + i * 0.37, 1.0)
		var step := 0 if cycle < 0.4 else 1 if cycle < 0.8 else 2
		if cycle < 0.92:
			draw_texture_rect_region(BUBBLE, Rect2(-hw + 1.0 + fmod(i * 23.0 + 5.0, maxf(size.x - 8.0, 1.0)), surface - 5.0, 7, 7), Rect2(step * 7.0, 0, 7, 7))
	# Jiskry stoupají z hladiny
	for i in int(size.x / 24.0):
		var up := fposmod(anim * 0.6 + i * 0.41, 1.0)
		draw_rect(Rect2(-hw + fmod(i * 37.0 + 9.0, size.x) + sin(anim * 2.0 + i) * 2.0, surface - 3.0 - up * 20.0, 1, 1), Color(1.0, 0.75, 0.35, 1.0 - up))
