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

const SHEET := preload("res://assets/bosses/gunner.png")
const CLOSED := Rect2(0, 0, 32, 27)
const OPEN := Rect2(33, 0, 32, 27) # kotel při přebíjení: tyrkysový = slabé místo
const BARREL := Rect2(66, 0, 18, 8)
const BARREL_HOT := Rect2(85, 0, 18, 8)
const RAIL := Rect2(104, 0, 16, 4)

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
	if fighting and arena_x.x > -INF: # kolejnice pod stropem
		var x := arena_x.x - position.x
		while x < arena_x.y - position.x:
			var w := minf(16.0, arena_x.y - position.x - x)
			draw_texture_rect_region(SHEET, Rect2(x, -13, w, 4), Rect2(RAIL.position, Vector2(w, 4)))
			x += 16.0
	if state == State.AIM: # telegraf: paprsek a oranžový obrys
		var a := 0.45 + 0.4 * sin(clock * 30.0)
		draw_line(aim * 18.0, aim * 140.0, Color(1.0, 0.45, 0.1, a * 0.6), 1.0)
		art.rim(_draw_body, a + 0.15)
	if flash > 0.0:
		art.tint = BossArt.FLASH
	_draw_body()
	art.tint = Color.WHITE
	if state == State.RELOAD: # pára z otevřeného kotle
		art.steam(Vector2(0, -8), clock, 8.0, Color(0.6, 1.0, 0.95, 0.8))
	_draw_msg(30) # pod dělem: nahoře je ukazatel životů

func _draw_body():
	# hlaveň míří na hráče, před výstřelem se rozžhaví
	art.part(SHEET, BARREL_HOT if state in [State.AIM, State.FIRE] else BARREL, aim * 2.0, Vector2(2, 4), aim.angle())
	art.part(SHEET, OPEN if state == State.RELOAD else CLOSED, Vector2.ZERO, Vector2(16, 15))
