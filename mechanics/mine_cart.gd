@tool
class_name MineCart
extends AnimatableBody2D

## Důlní vozík na kolejnici (zip mover z Celeste): když na něj hráč stoupne nebo se ho dotkne,
## vozík zarachotí (rozsvítí kolejnici) a rozjede se ke konci. Hráč jede s ním; skok během jízdy
## přičte rychlost vozíku (player.set_lift_velocity). Kdo na konci jen stojí, toho náraz vymrští
## (`fling_factor`). Pak se vozík pomalu vrátí. Počátek = střed vozíku na začátku kolejnice.
## Obnoví se při room_reset (skupina "room_reset").

const RAIL := preload("res://assets/props/cart_rail.png") # klid, jede
const CARGO := preload("res://assets/props/cart_cargo.png")
const WHEEL := preload("res://assets/props/cart_wheel.png") # 2 polohy

enum State { IDLE, RATTLE, RUN, IMPACT, RETURN }

## Konec kolejnice relativně k začátku
@export var rail_end: Vector2 = Vector2(128, 0):
	set(val):
		rail_end = val
		queue_redraw()
@export var size: Vector2 = Vector2(48, 16):
	set(val):
		size = val
		queue_redraw()
@export var max_speed: float = 360.0
@export var accel: float = 900.0
@export var return_speed: float = 60.0
@export var rattle_time: float = 0.15
@export var end_wait: float = 0.5
## Kolik rychlosti vozíku dostane hráč, který na konci jen stojí
@export var fling_factor: float = 0.6

var state: State = State.IDLE
var timer: float = 0.0
var speed: float = 0.0
var travelled: float = 0.0
var cart_velocity: Vector2 = Vector2.ZERO
var home: Vector2 = Vector2.ZERO
var last_target: Vector2 = Vector2.ZERO
var touch_area: Area2D = null
var body_box := PropArt.bar(preload("res://assets/props/cart.png"), 8, 4)

func _ready():
	home = position
	last_target = position
	if Engine.is_editor_hint():
		return
	add_to_group("room_reset")
	sync_to_physics = true
	collision_layer = 1
	var col := CollisionShape2D.new()
	col.shape = RectangleShape2D.new()
	col.shape.size = size
	add_child(col)
	# O 2 px větší oblast: hráč stojící nahoře nebo držící se boku
	touch_area = Area2D.new()
	touch_area.collision_layer = 0
	touch_area.collision_mask = 1
	var touch_col := CollisionShape2D.new()
	touch_col.shape = RectangleShape2D.new()
	touch_col.shape.size = size + Vector2(4, 4)
	touch_area.add_child(touch_col)
	add_child(touch_area)

func _physics_process(delta):
	if Engine.is_editor_hint():
		return
	var dir := rail_end.normalized()
	var length := rail_end.length()
	match state:
		State.IDLE:
			if HazardKill.player_in(touch_area):
				state = State.RATTLE
				timer = rattle_time
		State.RATTLE:
			timer -= delta
			if timer <= 0.0:
				state = State.RUN
				speed = 0.0
		State.RUN:
			speed = minf(speed + accel * delta, max_speed)
			travelled = minf(travelled + speed * delta, length)
			if travelled >= length:
				_impact(dir)
		State.IMPACT:
			timer -= delta
			if timer <= 0.0:
				state = State.RETURN
		State.RETURN:
			travelled = maxf(travelled - return_speed * delta, 0.0)
			if travelled <= 0.0:
				state = State.IDLE
	# Rychlost z cílové pozice: se sync_to_physics se `position` posune až po fyzikálním kroku
	var target := home + dir * travelled
	cart_velocity = (target - last_target) / delta
	last_target = target
	position = target
	if state == State.RUN:
		var rider = HazardKill.player_in(touch_area)
		if rider:
			rider.set_lift_velocity(cart_velocity)
	queue_redraw()

func _impact(dir: Vector2):
	state = State.IMPACT
	timer = end_wait
	var rider = HazardKill.player_in(touch_area)
	if rider and not rider.is_dying:
		rider.launch(dir * speed * fling_factor + Vector2(0, -120.0 * rider.gravity_dir), 0.15)
	speed = 0.0

func _draw():
	# Kolejnice je statická - kreslí se od výchozí pozice vůči skutečné pozici uzlu, vodorovná vede pod koly
	var dir := rail_end.normalized()
	var under := Vector2(0, size.y / 2.0) if absf(dir.x) > 0.5 else Vector2.ZERO
	var lit := 16.0 if state != State.IDLE else 0.0
	draw_set_transform(home - position + under, dir.angle())
	var x := -size.x / 2.0
	while x < rail_end.length() + size.x / 2.0:
		var w := minf(16.0, rail_end.length() + size.x / 2.0 - x)
		draw_texture_rect_region(RAIL, Rect2(x, 0, w, 8), Rect2(lit, 0, w, 8))
		x += 16.0
	var shake := Vector2(randi_range(-1, 1), 0) if state == State.RATTLE or state == State.IMPACT else Vector2.ZERO
	draw_set_transform(shake)
	var hs := size / 2.0
	draw_texture_rect(CARGO, Rect2(-hs.x + 4.0, -hs.y - 4.0, size.x - 8.0, 5), true)
	draw_style_box(body_box, Rect2(-hs, size - Vector2(0, 3)))
	for wheel in [-hs.x + 9.0, hs.x - 9.0]:
		draw_texture_rect_region(WHEEL, Rect2(wheel - 4.5, hs.y - 9.0, 9, 9), Rect2(int(travelled / 6.0) % 2 * 9.0, 0, 9, 9))
