class_name TowerGunner
extends MiniBoss

## Miniboss c3: Věžní kanonýr. Parní dělo na kolejnici pod stropem nádvoří citadely. Jezdí za hráčem,
## zamíří (AIM_TIME s svítí hlaveň a ukazuje paprsek) a vystřelí salvu SHOTS střel. Pak RELOAD_TIME s
## přebíjí: kotel se otevře (tyrkysově svítí) a hasák ho zraní, nejvýš RELOAD_DAMAGE za jedno přebíjení.
## Nahoru k němu se hráč dostane z pružin v podlaze nebo z mosazné římsy. Ventily v podlaze bafají
## samy do rytmu BeatClock. Od půlky životů jezdí a míří rychleji a salva má o dvě střely víc.

enum State { TRACK, AIM, FIRE, RELOAD }

const BULLET := preload("res://enemies/steam_bullet.tscn")
const TRACK_SPEED := 50.0
const AIM_TIME := 0.6
const SHOT_GAP := 0.18
const SHOTS := 3
const BULLET_SPEED := 160.0
const RELOAD_TIME := 2.2
const RELOAD_DAMAGE := 6

const COL_BRASS := Color(0.85, 0.65, 0.28)
const COL_IRON := Color(0.3, 0.3, 0.36)
const COL_WARN := Color(1.0, 0.45, 0.1)
const COL_OPEN := Color(0.3, 0.95, 0.9)

var state: State = State.TRACK
var timer: float = 0.0
var shots_left: int = 0
var aim := Vector2.DOWN
var home := Vector2.ZERO
var clock: float = 0.0
var hurt_area: Area2D = null

func _ready():
	collision_layer = 2
	collision_mask = 0
	hurt_area = Area2D.new()
	hurt_area.collision_layer = 0
	hurt_area.collision_mask = 1
	var hs := CollisionShape2D.new()
	hs.shape = RectangleShape2D.new()
	hs.shape.size = Vector2(26, 18)
	hurt_area.add_child(hs)
	add_child(hurt_area)
	home = position
	hovering = true
	super()

func _phase2() -> bool:
	return hp <= max_hp / 2.0

func _speed() -> float:
	return 1.3 if _phase2() else 1.0

func _set_state(s: State, t: float):
	state = s
	timer = t

func _on_fight_started():
	say("CÍL ZAMĚŘEN!", 1.2)
	_set_state(State.TRACK, 1.2)

func _fight(delta: float):
	clock += delta
	timer -= delta * _speed()
	var target: Vector2 = get_parent().to_local(player.global_position)
	if state != State.RELOAD:
		aim = aim.lerp((target - position).normalized(), minf(1.0, delta * 8.0)).normalized()
	match state:
		State.TRACK:
			var lo := arena_x.x + 20.0
			var hi := arena_x.y - 20.0
			position.x = move_toward(position.x, clampf(target.x, lo, hi), TRACK_SPEED * _speed() * delta)
			position.y = home.y
			if timer <= 0.0:
				_set_state(State.AIM, AIM_TIME)
		State.AIM:
			if timer <= 0.0:
				shots_left = SHOTS + (2 if _phase2() else 0)
				_set_state(State.FIRE, 0.0)
		State.FIRE:
			if timer <= 0.0:
				_fire()
				shots_left -= 1
				timer = SHOT_GAP
				if shots_left <= 0:
					window_damage = 0
					say("PŘEBÍJÍ!", 0.6)
					_set_state(State.RELOAD, RELOAD_TIME)
		State.RELOAD:
			if timer <= 0.0:
				_set_state(State.TRACK, 1.0)
	EnemyContact.resolve(self, hurt_area, Vector2.UP, state != State.RELOAD)

func _fire():
	var b := BULLET.instantiate()
	b.position = position + aim * 16.0
	b.speed = BULLET_SPEED * _speed()
	b.setup(aim)
	get_parent().add_child(b)

## Zásah: jen otevřený kotel při přebíjení.
func take_hit(amount: int = 1, _from_dir: Vector2 = Vector2.ZERO):
	if dead or not fighting:
		return
	if state != State.RELOAD:
		say("PANCÍŘ!", 0.4)
		return
	if window_hit(amount, RELOAD_DAMAGE) and window_damage >= RELOAD_DAMAGE and not dead:
		timer = minf(timer, 0.3)

func _draw():
	var open := state == State.RELOAD
	if fighting and arena_x.x > -INF: # kolejnice pod stropem
		draw_line(Vector2(arena_x.x - position.x, -10), Vector2(arena_x.y - position.x, -10), COL_IRON.darkened(0.3), 2.0)
	draw_circle(Vector2(-7, -9), 2.5, COL_IRON) # kolečka vozíku
	draw_circle(Vector2(7, -9), 2.5, COL_IRON)
	var body := COL_BRASS.lerp(Color.WHITE, 0.6) if flash > 0.0 else COL_BRASS
	if state == State.AIM:
		var a := 0.45 + 0.4 * sin(clock * 30.0)
		draw_line(aim * 18.0, aim * 140.0, Color(COL_WARN, a * 0.6), 1.0)
		draw_rect(Rect2(-15, -9, 30, 20), Color(COL_WARN, a), false, 2.0)
	# hlaveň míří na hráče
	var tip := aim * 16.0
	draw_line(Vector2.ZERO, tip, COL_IRON, 5.0)
	draw_circle(tip, 3.0, COL_WARN if state in [State.AIM, State.FIRE] else COL_IRON.darkened(0.2))
	# kotel: při přebíjení otevřený a tyrkysový (slabé místo)
	draw_rect(Rect2(-12, -7, 24, 14), body)
	draw_rect(Rect2(-12, -7, 24, 14), COL_IRON.darkened(0.4), false, 1.0)
	draw_rect(Rect2(-5, -3, 10, 7), COL_OPEN if open else COL_IRON)
	if open: # pára z kotle
		for i in 3:
			var y := -10.0 - fmod(clock * 14.0 + i * 5.0, 15.0)
			draw_circle(Vector2(-6 + i * 6, y), 2.0, Color(1, 1, 1, 0.4))
	_draw_msg(-16)
