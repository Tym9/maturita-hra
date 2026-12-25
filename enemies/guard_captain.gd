class_name GuardCaptain
extends MiniBoss

## Miniboss c1: Kapitán hlídky. Velký hodinový strážný s mosazným štítem vepředu (štít odrazí hasák).
## Útoky: výpad přes arénu (LUNGE_WINDUP s natahuje klíček a svítí oranžově, pak se řítí až do zdi
## nebo brány) a rána štítem do země (zvedne štít, pak rázové vlny po podlaze do obou stran: přeskočit).
## Zranitelný zezadu: přeskočit ho a praštit hasákem do zad (pak se otočí). Po nárazu do zdi je
## omráčený STUN_TIME s: zraní ho i rána zepředu a dupnutí, nejvýš STUN_DAMAGE za jedno omráčení.
## Od půlky životů je všechno o 30 % rychlejší. Počátek = střed těla, paty na +16.

enum State { WALK, TURN, LUNGE_WINDUP, LUNGE, STUN, SLAM_WINDUP, RECOVER }

const BULLET := preload("res://enemies/steam_bullet.tscn")
const WALK_SPEED := 40.0
const LUNGE_SPEED := 250.0
const LUNGE_WINDUP := 0.6
const SLAM_WINDUP := 0.6
const STUN_TIME := 1.6
const STUN_DAMAGE := 6
const TURN_TIME := 0.45
const ATTACK_GAP := 1.3 # chůze mezi útoky
const RECOVER_TIME := 0.8
const WAVE_SPEED := 150.0
const LUNGE_RANGE := 64.0 # hráč dál = výpad, blíž = rána štítem (a každý třetí útok je rána štítem)

const SHEET := preload("res://assets/bosses/captain.png")
const BODY := Rect2(0, 0, 21, 28)
const LEG := Rect2(22, 0, 7, 6)
const KEY := Rect2(30, 0, 12, 11)
const SHIELD := Rect2(43, 0, 9, 28)

var state: State = State.WALK
var timer: float = 0.0
var facing: int = -1
var attacks: int = 0
var clock: float = 0.0
var hurt_area: Area2D = null

func _ready():
	collision_layer = 2
	collision_mask = 1
	var col := CollisionShape2D.new()
	col.shape = RectangleShape2D.new()
	col.shape.size = Vector2(20, 30)
	col.position = Vector2(0, 1)
	add_child(col)
	hurt_area = Area2D.new()
	hurt_area.collision_layer = 0
	hurt_area.collision_mask = 1
	var hs := CollisionShape2D.new()
	hs.shape = RectangleShape2D.new()
	hs.shape.size = Vector2(26, 32)
	hurt_area.add_child(hs)
	add_child(hurt_area)
	super()

func _speed() -> float:
	return 1.3 if hp <= max_hp / 2.0 else 1.0

func _set_state(s: State, t: float):
	state = s
	timer = t

func _on_fight_started():
	facing = -1 if player.global_position.x < global_position.x else 1
	say("STŮJ, VZBOUŘENČE!", 1.5)
	_set_state(State.WALK, ATTACK_GAP)

func _fight(delta: float):
	clock += delta
	timer -= delta * _speed()
	velocity.y += ProjectSettings.get_setting("physics/2d/default_gravity") * delta
	var dx: float = player.global_position.x - global_position.x
	match state:
		State.WALK:
			if signf(dx) != facing and absf(dx) > 4.0:
				_set_state(State.TURN, TURN_TIME)
			elif timer <= 0.0:
				attacks += 1
				if absf(dx) > LUNGE_RANGE and attacks % 3 != 0:
					_set_state(State.LUNGE_WINDUP, LUNGE_WINDUP)
				else:
					_set_state(State.SLAM_WINDUP, SLAM_WINDUP)
			velocity.x = facing * WALK_SPEED * _speed() if state == State.WALK and absf(dx) > 20.0 else 0.0
		State.TURN:
			velocity.x = 0.0
			if timer <= 0.0:
				facing = -facing
				_set_state(State.WALK, ATTACK_GAP * 0.5)
		State.LUNGE_WINDUP:
			velocity.x = 0.0
			if timer <= 0.0:
				_set_state(State.LUNGE, 3.0)
		State.SLAM_WINDUP:
			velocity.x = 0.0
			if timer <= 0.0:
				_shockwave()
				_set_state(State.RECOVER, RECOVER_TIME)
		State.LUNGE:
			velocity.x = facing * LUNGE_SPEED * _speed()
		State.STUN, State.RECOVER:
			velocity.x = move_toward(velocity.x, 0.0, 600.0 * delta)
			if timer <= 0.0:
				_set_state(State.WALK, ATTACK_GAP)
	move_and_slide()
	if state == State.LUNGE and (is_on_wall() or timer <= 0.0):
		velocity.x = 0.0
		window_damage = 0
		say("BUM!", 0.5)
		_set_state(State.STUN, STUN_TIME)
	# Dotyk: zraní (výpad silněji); omráčený ne. Dupnutí shora zraní jen omráčeného, jinak přilba odrazí.
	var res := EnemyContact.resolve(self, hurt_area, Vector2.UP, state != State.STUN, STRONG_DAMAGE if state == State.LUNGE else Player.HIT_DAMAGE)
	if res == EnemyContact.STOMP:
		if state == State.STUN:
			_stun_hit(2)
		else:
			say("PŘILBA!", 0.4)

## Zásah hráčem (hasák, hák, dash): `from_dir` míří od hráče ke kapitánovi, takže rána do zad má stejné znaménko jako `facing`.
func take_hit(amount: int = 1, from_dir: Vector2 = Vector2.ZERO):
	if dead or not fighting:
		return
	if state == State.STUN:
		_stun_hit(amount)
		return
	if hit_cooldown > 0.0:
		return
	if from_dir.x != 0.0 and signf(from_dir.x) == facing:
		hit_cooldown = HIT_COOLDOWN
		damage(amount)
		if not dead and state in [State.WALK, State.RECOVER]:
			_set_state(State.TURN, TURN_TIME * 0.5)
	else:
		say("ŠTÍT!", 0.4)

func _stun_hit(amount: int):
	if window_hit(amount, STUN_DAMAGE) and window_damage >= STUN_DAMAGE and not dead:
		timer = minf(timer, 0.3) # vydržel nejvíc, probírá se

func _shockwave():
	for side in [-1.0, 1.0]:
		var b := BULLET.instantiate()
		b.position = position + Vector2(16.0 * side, 9.0) # 7 px nad podlahou, ať ji nezasáhne
		b.speed = WAVE_SPEED * _speed()
		b.setup(Vector2(side, 0.0))
		get_parent().add_child(b)

func _draw():
	var f := float(facing)
	if state == State.LUNGE: # čáry pohybu za ním
		for i in 3:
			draw_rect(Rect2(-f * (22 + i * 5) - 5.0, -9 + i * 8, 10, 1), Color(1, 1, 1, 0.5))
	if state in [State.LUNGE_WINDUP, State.SLAM_WINDUP]: # telegraf: oranžový obrys
		art.rim(_draw_body, 0.55 + 0.45 * sin(clock * 30.0))
	if flash > 0.0:
		art.tint = BossArt.FLASH
	_draw_body()
	art.tint = Color.WHITE
	if state == State.STUN:
		art.sparks(Vector2(0, -21), clock, Vector2(10, 3))
	_draw_msg(-32)

func _draw_body():
	var f := float(facing)
	var flip := Vector2(f, 1)
	var walking := (state == State.WALK and fighting and absf(velocity.x) > 1.0) or state == State.LUNGE
	var step := roundf(sin(clock * (22.0 if state == State.LUNGE else 9.0)) * 2.0) if walking else 0.0
	# natahovací klíček na zádech: otáčí se kolem hřídele (z boku se zužuje), při nátahu výpadu rychle, omráčený stojí
	var turn := 1.0 if state == State.STUN else cos(clock * (40.0 if state == State.LUNGE_WINDUP else 6.0))
	art.part(SHEET, KEY, Vector2(-f * 9.0, -3), Vector2(11, 5), 0.0, Vector2(f, turn))
	art.part(SHEET, LEG, Vector2(f * (-5.0 + step), 11.0 - maxf(step, 0.0)), Vector2(3, 0), 0.0, flip)
	art.part(SHEET, LEG, Vector2(f * (5.0 - step), 11.0 + minf(step, 0.0)), Vector2(3, 0), 0.0, flip)
	art.part(SHEET, BODY, Vector2(0, 2.0 if state == State.STUN else -absf(step) * 0.5), Vector2(10, 17), 0.0, flip)
	# štít: vepředu, při ráně zvednutý naležato nad hlavou, omráčený ho upustí k zemi
	if state == State.SLAM_WINDUP:
		art.part(SHEET, SHIELD, Vector2(0, -24), Vector2(4.5, 14), -f * PI / 2.0, flip)
	elif state == State.STUN:
		art.part(SHEET, SHIELD, Vector2(f * 14.0, 11.5), Vector2(4.5, 14), f * PI / 2.0, flip)
	else:
		art.part(SHEET, SHIELD, Vector2(f * 13.0, -1), Vector2(4.5, 14), 0.0, flip)
