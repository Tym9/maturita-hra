class_name DroneMother
extends MiniBoss

## Miniboss c2: Matka dronů. Velký létající dron v lodi kostela. Cyklus: vznáší se nad hráčem, každý
## druhý cyklus vypustí dva malé drony (když jich lítá míň), pak se zamkne (LOCK_TIME s míří rudým
## paprskem = telegraf) a vyrazí rovně na místo, kde hráč stál. Náraz do zdi, podlahy nebo brány ji
## omráčí: spadne na zem a STUN_TIME s se dá mlátit hasákem i dupnout (nejvýš STUN_DAMAGE za omráčení),
## jinak ji pancíř chrání. Probouzí se WAKE_GRACE s neškodně (oko ještě šedé), ať hráč stihne
## odstoupit. Od půlky životů míří a letí o 25 % rychleji. Malé drony zmizí s ní.

enum State { HOVER, SPAWN, LOCK, CHARGE, STUN, RISE }

const DRONE := preload("res://enemies/drone.tscn")
const HOVER_SPEED := 70.0
const CHARGE_SPEED := 230.0
const LOCK_TIME := 0.7
const SPAWN_TIME := 0.6
const STUN_TIME := 1.5
const RISE_TIME := 1.5
const WAKE_GRACE := 0.4 # s: začátek zvedání po omráčení ještě nezraňuje
const STUN_DAMAGE := 6
const MAX_DRONES := 2
const MAX_CHARGE := 420.0
const R := 12.0

const SHEET := preload("res://assets/bosses/drone_mother.png")
const BODY := Rect2(0, 0, 48, 40)
const BLADES := [Rect2(49, 0, 17, 3), Rect2(67, 0, 17, 3), Rect2(85, 0, 17, 3)]
const EYE := Rect2(103, 0, 9, 9)
const EYE_HOT := Rect2(113, 0, 9, 9)
const EYE_OFF := Rect2(123, 0, 9, 9)
const HATCH := Rect2(133, 0, 12, 4)
const HATCH_OPEN := Rect2(146, 0, 12, 5)

var state: State = State.HOVER
var timer: float = 0.0
var home := Vector2.ZERO
var target := Vector2.ZERO
var charge_dir := Vector2.ZERO
var charged: float = 0.0
var drones: Array = []
var cycle: int = 0
var clock: float = 0.0
var hurt_area: Area2D = null

func _ready():
	collision_layer = 2
	collision_mask = 1
	var col := CollisionShape2D.new()
	col.shape = CircleShape2D.new()
	col.shape.radius = R
	add_child(col)
	hurt_area = Area2D.new()
	hurt_area.collision_layer = 0
	hurt_area.collision_mask = 1
	var hs := CollisionShape2D.new()
	hs.shape = CircleShape2D.new()
	hs.shape.radius = R + 2.0
	hurt_area.add_child(hs)
	add_child(hurt_area)
	home = position
	hovering = true
	super()

## Malé drony nepřežijí matku (ani reset místnosti po smrti hráče, kdy room_camera matku nahradí).
func _exit_tree():
	super()
	_free_drones()

func _free_drones():
	for d in drones:
		if is_instance_valid(d):
			d.queue_free()
	drones.clear()

func _fast() -> float:
	return 1.25 if hp <= max_hp / 2.0 else 1.0

func _set_state(s: State, t: float):
	state = s
	timer = t

func _on_fight_started():
	say("CHRÁNIT ÚL!", 1.2)
	_set_state(State.HOVER, 1.0)

func _fight(delta: float):
	clock += delta
	timer -= delta * _fast()
	match state:
		State.HOVER:
			var px: float = get_parent().to_local(player.global_position).x
			var want := Vector2(clampf(px, arena_x.x + 24.0, arena_x.y - 24.0), home.y + sin(clock * 2.0) * 6.0)
			var to := want - position
			velocity = to.normalized() * minf(HOVER_SPEED, to.length() * 4.0)
			if timer <= 0.0:
				cycle += 1
				drones = drones.filter(func(d): return is_instance_valid(d) and not d.is_dead)
				if cycle % 2 == 1 and drones.size() < MAX_DRONES:
					_set_state(State.SPAWN, SPAWN_TIME)
				else:
					_set_state(State.LOCK, LOCK_TIME)
		State.SPAWN:
			velocity = Vector2.ZERO
			if timer <= 0.0:
				_spawn_drones()
				_set_state(State.HOVER, 1.0)
		State.LOCK:
			velocity = Vector2.ZERO
			target = player.global_position
			if timer <= 0.0:
				charge_dir = (target - global_position).normalized()
				charged = 0.0
				_set_state(State.CHARGE, 0.0)
		State.CHARGE:
			velocity = charge_dir * CHARGE_SPEED * _fast()
			charged += velocity.length() * delta
		State.STUN:
			velocity.x = move_toward(velocity.x, 0.0, 400.0 * delta)
			velocity.y += ProjectSettings.get_setting("physics/2d/default_gravity") * delta
			if timer <= 0.0:
				_set_state(State.RISE, RISE_TIME)
		State.RISE:
			velocity = Vector2(0.0, -70.0)
			if timer <= 0.0 or position.y <= home.y:
				_set_state(State.HOVER, 1.2)
	move_and_slide()
	if state == State.CHARGE:
		if get_slide_collision_count() > 0:
			window_damage = 0
			velocity = -charge_dir * 60.0 # odraz od zdi
			say("KRACH!", 0.5)
			_set_state(State.STUN, STUN_TIME)
		elif charged > MAX_CHARGE:
			_set_state(State.HOVER, 0.8)
	# Dotyk zraní (nálet silněji); omráčená je neškodná a dupnutí shora ji zraní, jinak se od ní jen odrazíš
	var res := EnemyContact.resolve(self, hurt_area, Vector2.ZERO, state != State.STUN and not _waking(), STRONG_DAMAGE if state == State.CHARGE else Player.HIT_DAMAGE)
	if res == EnemyContact.STOMP and state == State.STUN:
		_stun_hit(2)

## Prvních WAKE_GRACE s zvedání (skutečný čas, i když od půlky životů běží časovač rychleji).
func _waking() -> bool:
	return state == State.RISE and timer > RISE_TIME - WAKE_GRACE * _fast()

func _spawn_drones():
	for side in [-1.0, 1.0]:
		var d := DRONE.instantiate()
		d.position = position + Vector2(14.0 * side, 10.0)
		d.sight_range = 140.0
		d.patrol_distance = 30.0
		get_parent().add_child(d)
		drones.append(d)

## Zásah hráčem: jen omráčenou (po nárazu), jinak pancíř.
func take_hit(amount: int = 1, _from_dir: Vector2 = Vector2.ZERO):
	if dead or not fighting:
		return
	if state == State.STUN:
		_stun_hit(amount)
	else:
		say("PANCÍŘ!", 0.4)

func _stun_hit(amount: int):
	if window_hit(amount, STUN_DAMAGE) and window_damage >= STUN_DAMAGE and not dead:
		timer = minf(timer, 0.3)

func _defeat():
	_free_drones()
	super()

func _draw():
	if state == State.LOCK: # telegraf: rudý paprsek k cíli
		draw_line(_eye_dir(), to_local(target), Color(1.0, 0.2, 0.15, 0.45 + 0.4 * sin(clock * 30.0)), 1.0)
	if state in [State.SPAWN, State.LOCK]:
		art.rim(_draw_body, 0.55 + 0.45 * sin(clock * 30.0))
	if flash > 0.0:
		art.tint = BossArt.FLASH
	_draw_body()
	art.tint = Color.WHITE
	if state == State.STUN:
		art.sparks(Vector2.ZERO, clock, Vector2(R + 5.0, R + 3.0))
	_draw_msg(-R - 12.0)

func _eye_dir() -> Vector2:
	if state == State.STUN or not is_instance_valid(player):
		return Vector2.ZERO
	return ((player.global_position - global_position).normalized() * 2.5).round()

func _draw_body():
	var stunned := state == State.STUN
	art.part(SHEET, BODY, Vector2.ZERO, Vector2(24, 20))
	for side in [-1.0, 1.0]: # vrtule (stojí, když je omráčená)
		var blade: Rect2 = BLADES[0 if stunned else int(clock * 24.0) % 3]
		art.part(SHEET, blade, Vector2(side * 16.0, -14), Vector2(8.5, 1.5))
	art.part(SHEET, HATCH_OPEN if state == State.SPAWN else HATCH, Vector2(0, 8), Vector2(6, 0))
	var eye := EYE_OFF if stunned or _waking() else EYE_HOT if state == State.LOCK and sin(clock * 30.0) > 0.0 else EYE
	art.part(SHEET, eye, _eye_dir(), Vector2(4.5, 4.5))
