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
const HIT_COOLDOWN := 0.3

const COL_IRON := Color(0.34, 0.35, 0.42)
const COL_DARK := Color(0.12, 0.11, 0.15)
const COL_BRASS := Color(0.85, 0.65, 0.28)
const COL_WARN := Color(1.0, 0.45, 0.1)

var state: State = State.WALK
var timer: float = 0.0
var facing: int = -1
var stun_damage: int = 0
var attacks: int = 0
var hit_cooldown: float = 0.0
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
	hit_cooldown = maxf(hit_cooldown - delta, 0.0)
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
		stun_damage = 0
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
	if stun_damage >= STUN_DAMAGE or hit_cooldown > 0.0:
		return
	hit_cooldown = HIT_COOLDOWN * 0.5
	stun_damage += amount
	damage(amount)
	if stun_damage >= STUN_DAMAGE and not dead:
		timer = minf(timer, 0.3) # vydržel nejvíc, probírá se

func _shockwave():
	for side in [-1.0, 1.0]:
		var b := BULLET.instantiate()
		b.position = position + Vector2(16.0 * side, 9.0) # 7 px nad podlahou, ať ji nezasáhne
		b.speed = WAVE_SPEED * _speed()
		b.setup(Vector2(side, 0.0))
		get_parent().add_child(b)

func _draw():
	var body := COL_IRON.lerp(Color.WHITE, 0.7) if flash > 0.0 else COL_IRON
	var warn := state in [State.LUNGE_WINDUP, State.SLAM_WINDUP]
	var f := float(facing)
	var step := sin(clock * 9.0) * 2.0 if state == State.WALK and fighting else 0.0
	if state == State.LUNGE: # čáry pohybu za ním
		for i in 3:
			draw_line(Vector2(-f * (16 + i * 6), -8 + i * 8), Vector2(-f * (24 + i * 6), -8 + i * 8), Color(1, 1, 1, 0.5), 1.0)
	if warn: # telegraf: oranžová záře kolem těla
		var a := 0.35 + 0.35 * sin(clock * 30.0)
		draw_rect(Rect2(-13, -19, 26, 36), Color(COL_WARN, a), false, 2.0)
	# nohy, tělo, přilba s rudým hledím
	draw_rect(Rect2(-8, 10 + step, 6, 6 - step), COL_DARK)
	draw_rect(Rect2(2, 10 - step, 6, 6 + step), COL_DARK)
	draw_rect(Rect2(-10, -10, 20, 21), body)
	draw_rect(Rect2(-10, -10, 20, 3), COL_BRASS)
	draw_rect(Rect2(-7, -17, 14, 8), body.darkened(0.15))
	draw_rect(Rect2(-7, -17, 14, 2), COL_BRASS)
	var eye := Color(1.0, 0.25, 0.15) if state != State.STUN else Color(0.4, 0.3, 0.3)
	draw_rect(Rect2(f * 1.0 - 1.0 + (f * 2.0), -14, 5, 2), eye)
	# natahovací klíček na zádech: při výpadu se točí rychle, omráčený visí
	var key := Vector2(-f * 12.0, -2.0)
	var spin := clock * (40.0 if state == State.LUNGE_WINDUP else 6.0)
	var arm := Vector2(0, 5) if state == State.STUN else Vector2.RIGHT.rotated(spin) * 5.0
	draw_line(key - arm, key + arm, COL_WARN if state == State.LUNGE_WINDUP else COL_BRASS, 2.0)
	draw_circle(key, 1.5, COL_DARK)
	# štít: vepředu, při ráně zvednutý nad hlavu, omráčený ho upustí k zemi
	var shield := Rect2(f * 10.0 - (6.0 if f < 0 else 0.0), -14, 6, 26)
	if state == State.SLAM_WINDUP:
		shield = Rect2(-12, -27, 24, 6)
	elif state == State.STUN:
		shield = Rect2(f * 6.0 - (14.0 if f < 0 else 0.0) + f * 4.0, 12, 14, 4)
	draw_rect(shield, COL_BRASS.lerp(COL_WARN, 0.6) if state == State.SLAM_WINDUP and timer < 0.25 else COL_BRASS)
	draw_rect(shield, COL_DARK, false, 1.0)
	if state == State.STUN: # hvězdičky kolem hlavy
		for i in 3:
			var p := Vector2(cos(clock * 5.0 + i * TAU / 3.0) * 9.0, -21 + sin(clock * 5.0 + i * TAU / 3.0) * 2.0)
			draw_rect(Rect2(p - Vector2(1, 1), Vector2(2, 2)), Color(1, 0.95, 0.5))
	_draw_msg(-26)
