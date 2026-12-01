class_name CablePatrol
extends MiniBoss

## Miniboss c4: Lanovková hlídka. Pancéřovaná gondola s dělem na laně nad sedlem. Jezdí sem a tam:
## cestou shazuje kameny (DROP_WARN s předem se otevře poklop), na konci jízdy zamíří a vystřelí salvu
## 3 střel. Každou druhou jízdu (tedy při každém dojezdu ke sloupu na pravé straně; salva je jen vlevo) zakotví
## u sloupu (DOCK_TIME s, z kotle syčí tyrkysová pára): dupnutí na střechu ubere 4, hasák 2, nejvýš DOCK_DAMAGE za jedno zakotvení. Na střechu se
## skočí ze sloupu nebo z vysokého kraje sedla. Vítr nad sedlem mění směr s každou jízdou.
## Od půlky životů jezdí rychleji. Počátek = střed kabiny; lano vede ve výšce `home.y - 18`.

enum State { RIDE, AIM, FIRE, DOCK }

const BULLET := preload("res://enemies/steam_bullet.tscn")
const RIDE_SPEED := 60.0
const DROP_GAP := 1.1
const DROP_WARN := 0.35
const AIM_TIME := 0.5
const SHOT_GAP := 0.18
const SHOTS := 3
const DOCK_TIME := 2.5
const DOCK_DAMAGE := 8
const DOCK_DROP := 14.0 # o kolik u sloupu klesne (střecha je pak ve výšce sloupu)

const COL_BODY := Color(0.55, 0.12, 0.1)
const COL_BRASS := Color(0.85, 0.65, 0.28)
const COL_WARN := Color(1.0, 0.45, 0.1)
const COL_OPEN := Color(0.3, 0.95, 0.9)

## Kde jízda končí (x v místnosti): vlevo a u sloupu vpravo, kde gondola kotví
@export var ride_from: float = 72.0
@export var dock_x: float = 224.0

var state: State = State.RIDE
var timer: float = 0.0
var dir: float = 1.0
var drop_timer: float = DROP_GAP
var shots_left: int = 0
var home := Vector2.ZERO
var clock: float = 0.0
var wind: BellowsWind = null
var hurt_area: Area2D = null

func _ready():
	collision_layer = 2
	collision_mask = 0
	hurt_area = Area2D.new()
	hurt_area.collision_layer = 0
	hurt_area.collision_mask = 1
	var hs := CollisionShape2D.new()
	hs.shape = RectangleShape2D.new()
	hs.shape.size = Vector2(30, 20)
	hurt_area.add_child(hs)
	add_child(hurt_area)
	home = position
	hovering = true
	super()
	if is_queued_for_deletion():
		return
	# vítr nad sedlem (dítě gondoly, aby po smrti hráče zmizel s ní); fouká jen během souboje
	wind = BellowsWind.new()
	wind.top_level = true
	wind.bellows = false
	wind.strength = 70.0
	wind.period = 3.0
	wind.on_time = 1.4
	wind.size = Vector2(maxf(dock_x - ride_from + 96.0, 96.0), 128.0)
	wind.visible = false
	wind.process_mode = Node.PROCESS_MODE_DISABLED
	add_child(wind)
	wind.global_position = get_parent().to_global(Vector2(ride_from - 48.0, home.y - 24.0))

func _speed() -> float:
	return 1.3 if hp <= max_hp / 2.0 else 1.0

func _set_state(s: State, t: float):
	state = s
	timer = t

func _on_fight_started():
	say("HLÍDKA NA LANĚ!", 1.4)
	wind.visible = true
	wind.process_mode = Node.PROCESS_MODE_INHERIT
	_set_state(State.RIDE, 0.0)

func _fight(delta: float):
	clock += delta
	timer -= delta * _speed()
	match state:
		State.RIDE:
			position.y = move_toward(position.y, home.y, 40.0 * delta)
			position.x += dir * RIDE_SPEED * _speed() * delta
			drop_timer -= delta * _speed()
			if drop_timer <= 0.0:
				_drop_rock()
				drop_timer = DROP_GAP
			var end := dock_x if dir > 0.0 else ride_from
			if (dir > 0.0 and position.x >= end) or (dir < 0.0 and position.x <= end):
				position.x = end
				wind.direction = Vector2(-dir, 0.0) # vítr se otočí proti další jízdě
				if dir > 0.0: # u sloupu kotví vždy (dřív parita počítala obě strany a ke sloupu nikdy nevyšla)
					window_damage = 0
					say("KOTVÍ!", 0.6)
					_set_state(State.DOCK, DOCK_TIME)
				else:
					_set_state(State.AIM, AIM_TIME)
		State.AIM:
			if timer <= 0.0:
				shots_left = SHOTS
				_set_state(State.FIRE, 0.0)
		State.FIRE:
			if timer <= 0.0:
				_fire()
				shots_left -= 1
				timer = SHOT_GAP
				if shots_left <= 0:
					dir = -dir
					drop_timer = DROP_GAP
					_set_state(State.RIDE, 0.0)
		State.DOCK:
			position.y = move_toward(position.y, home.y + DOCK_DROP, 60.0 * delta)
			if timer <= 0.0:
				dir = -1.0
				drop_timer = DROP_GAP
				_set_state(State.RIDE, 0.0)
	var docked := state == State.DOCK
	if EnemyContact.resolve(self, hurt_area, Vector2.UP, not docked) == EnemyContact.STOMP:
		if docked:
			window_hit(4, DOCK_DAMAGE)
		else:
			say("PANCÍŘ!", 0.4)

func _drop_rock():
	var r := SlagBlob.new()
	r.rock = true
	r.position = position + Vector2(0, 12)
	r.velocity = Vector2(dir * RIDE_SPEED * 0.3, 20.0)
	get_parent().add_child(r)

func _fire():
	var aim: Vector2 = (get_parent().to_local(player.global_position) - position).normalized()
	var b := BULLET.instantiate()
	b.position = position + aim * 16.0
	b.speed = 160.0 * _speed()
	b.setup(aim)
	get_parent().add_child(b)

## Zásah hasákem / hákem: jen zakotvenou gondolu.
func take_hit(amount: int = 1, _from_dir: Vector2 = Vector2.ZERO):
	if dead or not fighting:
		return
	if state != State.DOCK:
		say("PANCÍŘ!", 0.4)
		return
	window_hit(amount, DOCK_DAMAGE)

func _defeat():
	if wind:
		wind.process_mode = Node.PROCESS_MODE_DISABLED
		wind.visible = false
	super()

func _draw():
	var cable_y := home.y - 18.0 - position.y
	if arena_x.x > -INF:
		draw_line(Vector2(arena_x.x - position.x, cable_y), Vector2(arena_x.y - position.x, cable_y), Color(0.15, 0.13, 0.12), 1.0)
	draw_line(Vector2(0, cable_y), Vector2(0, -10), Color(0.2, 0.18, 0.16), 2.0) # závěs
	draw_circle(Vector2(0, cable_y), 2.5, COL_BRASS)
	var body := COL_BODY.lerp(Color.WHITE, 0.6) if flash > 0.0 else COL_BODY
	if state == State.AIM or (state == State.RIDE and drop_timer < DROP_WARN):
		draw_rect(Rect2(-17, -12, 34, 24), Color(COL_WARN, 0.4 + 0.4 * sin(clock * 30.0)), false, 2.0)
	draw_rect(Rect2(-15, -10, 30, 20), body)
	draw_rect(Rect2(-15, -10, 30, 3), COL_BRASS) # střecha
	draw_rect(Rect2(-11, -5, 8, 6), Color(0.15, 0.2, 0.25)) # okna
	draw_rect(Rect2(3, -5, 8, 6), Color(0.15, 0.2, 0.25))
	var hatch := COL_WARN if state == State.RIDE and drop_timer < DROP_WARN else COL_BRASS.darkened(0.4)
	draw_rect(Rect2(-4, 8, 8, 2), hatch)
	if is_instance_valid(player): # dělo pod kabinou míří na hráče
		var aim: Vector2 = (get_parent().to_local(player.global_position) - position).normalized()
		draw_line(Vector2(0, 6), Vector2(0, 6) + aim * 10.0, Color(0.25, 0.25, 0.3), 3.0)
	if state == State.DOCK: # tyrkysová pára = slabé místo
		for i in 3:
			var y := -12.0 - fmod(clock * 14.0 + i * 5.0, 15.0)
			draw_circle(Vector2(-8 + i * 8, y), 2.0, Color(COL_OPEN, 0.6))
	_draw_msg(-24)
