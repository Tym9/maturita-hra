class_name CrystalWorm
extends MiniBoss

## Miniboss c6: Krystalový červ. Žije pod podlahou arény a nemá kolizi se světem. Útoky:
## - Výpad ze země: WARN_TIME s praská podlaha u hráče (telegraf), pak se vymrští obloukem přes hráče
##   (zásah 35) a zaryje se o kus dál. Hlava pak STUCK_TIME s trčí ze země: zraní ji hasák, dash i hák,
##   dupnutí shora taky, nejvýš STUCK_DAMAGE za jedno uvíznutí.
## - Krystalové bodce (každý třetí útok): podlaha arény SPIKE_WARN s svítí, pak SPIKE_TIME s z ní trčí
##   bodce (zásah 25). Uhnout se dá na pilíř nebo hákem na kotvy nad arénou.
## Od půlky životů je o 30 % rychlejší. Počátek uzlu = hlava; `home` = povrch podlahy pod ní.

enum State { HIDDEN, WARN, BURST, STUCK, SINK, SPIKE_WARN, SPIKES }

const WARN_TIME := 0.8
const BURST_TIME := 1.0
const BURST_HEIGHT := 72.0
const BURST_LENGTH := 128.0
const STUCK_TIME := 1.8
const STUCK_DAMAGE := 6
const SPIKE_WARN := 0.6
const SPIKE_TIME := 1.5
const HEAD_R := 9.0
const TRAIL := 26

const SHEET := preload("res://assets/bosses/worm.png")
const HEAD := Rect2(0, 0, 29, 17)
const HEAD_STUCK := Rect2(30, 0, 29, 17) # prasklý pancíř, svítí tyrkysově = zranitelná
const SEGMENTS := [Rect2(60, 0, 17, 22), Rect2(78, 0, 17, 22), Rect2(96, 0, 17, 22)]
const SPIKE := [Rect2(114, 0, 16, 16), Rect2(131, 0, 16, 16)]
const MOUND := Rect2(148, 0, 27, 5)
const COL_WARN := Color(1.0, 0.45, 0.1)

## Šířka podlahy arény od levé brány doprava, kde rostou bodce a odkud červ vyráží (px)
@export var floor_width: float = 192.0

var state: State = State.HIDDEN
var timer: float = 0.0
var step: int = 0
var home := Vector2.ZERO
var x0: float = 0.0
var x1: float = 0.0
var trail: Array[Vector2] = []
var clock: float = 0.0
var spikes_hit: bool = false
var hurt_area: Area2D = null

func _ready():
	collision_layer = 0
	collision_mask = 0
	hurt_area = Area2D.new()
	hurt_area.collision_layer = 0
	hurt_area.collision_mask = 1
	var hs := CollisionShape2D.new()
	hs.shape = CircleShape2D.new()
	hs.shape.radius = HEAD_R + 1.0
	hurt_area.add_child(hs)
	add_child(hurt_area)
	home = position
	hovering = true
	super() # před soubojem zůstává na povrchu (nekreslí se): reset místnosti bere jen uzly uvnitř místnosti

func _speed() -> float:
	return 1.3 if hp <= max_hp / 2.0 else 1.0

func _set_state(s: State, t: float):
	state = s
	timer = t

func _floor_lo() -> float:
	return arena_x.x if arena_x.x > -INF else home.x - floor_width / 2.0

func _on_fight_started():
	say("ZEMĚ SE TŘESE...", 1.4)
	_set_state(State.HIDDEN, 1.2)

func _fight(delta: float):
	clock += delta
	timer -= delta * _speed()
	var lo := _floor_lo() + 12.0
	var hi := _floor_lo() + floor_width - 12.0
	var px: float = clampf(get_parent().to_local(player.global_position).x, lo, hi)
	match state:
		State.HIDDEN:
			position = Vector2(px, home.y + 40.0)
			if timer <= 0.0:
				step += 1
				if step % 3 == 0:
					spikes_hit = false
					_set_state(State.SPIKE_WARN, SPIKE_WARN)
				else:
					# vyrazí z kraje blíž ke středu a přeletí hráče směrem ven
					var side := -1.0 if px > (lo + hi) / 2.0 else 1.0
					x0 = clampf(px - side * BURST_LENGTH * 0.4, lo, hi)
					x1 = clampf(x0 + side * BURST_LENGTH, lo, hi)
					_set_state(State.WARN, WARN_TIME)
		State.WARN:
			position = Vector2(x0, home.y + 40.0)
			if timer <= 0.0:
				trail.clear()
				_set_state(State.BURST, BURST_TIME)
		State.BURST:
			var t := clampf(1.0 - timer / BURST_TIME, 0.0, 1.0)
			position = Vector2(lerpf(x0, x1, t), home.y - 4.0 * BURST_HEIGHT * t * (1.0 - t) + (1.0 - t) * 0.0)
			if timer <= 0.0:
				position = Vector2(x1, home.y - 6.0)
				window_damage = 0
				say("UVÍZL!", 0.6)
				_set_state(State.STUCK, STUCK_TIME)
		State.STUCK:
			position = Vector2(x1, home.y - 6.0)
			if timer <= 0.0:
				_set_state(State.SINK, 0.4)
		State.SINK:
			position.y += 80.0 * delta
			if timer <= 0.0:
				trail.clear()
				_set_state(State.HIDDEN, 1.0)
		State.SPIKE_WARN:
			if timer <= 0.0:
				_set_state(State.SPIKES, SPIKE_TIME)
		State.SPIKES:
			if not spikes_hit and _player_on_floor():
				spikes_hit = true
				player.take_damage(Player.HIT_DAMAGE, player.global_position + Vector2(0, 10))
			if timer <= 0.0:
				_set_state(State.HIDDEN, 0.8)
	if state in [State.BURST, State.STUCK, State.SINK]:
		trail.push_front(position)
		if trail.size() > TRAIL:
			trail.pop_back()
	# Dotyk: výpad zraní silně; uvízlá hlava je neškodná a dupnutí na ni zraní
	var res := EnemyContact.NONE
	if state in [State.BURST, State.STUCK]:
		res = EnemyContact.resolve(self, hurt_area, Vector2.ZERO, state == State.BURST, STRONG_DAMAGE)
	if res == EnemyContact.STOMP and state == State.STUCK:
		window_hit(2, STUCK_DAMAGE)

func _player_on_floor() -> bool:
	var p: Vector2 = get_parent().to_local(player.global_position)
	return player.is_on_floor() and absf(p.y + 9.0 - home.y) < 6.0 and p.x > _floor_lo() and p.x < _floor_lo() + floor_width

## Zásah: jen uvízlou hlavu (hasák, dash, hák), jinak krystalové pláty.
func take_hit(amount: int = 1, _from_dir: Vector2 = Vector2.ZERO):
	if dead or not fighting:
		return
	if state == State.STUCK:
		if window_hit(amount, STUCK_DAMAGE) and window_damage >= STUCK_DAMAGE and not dead:
			timer = minf(timer, 0.3)
	elif state == State.BURST:
		say("PLÁTY!", 0.4)

func _draw():
	var lo := _floor_lo() - position.x # x levého kraje podlahy v lokálních souřadnicích
	var floor_y := home.y - position.y
	if state == State.WARN: # praskliny a drobky v místě výpadu
		var a := 0.5 + 0.5 * sin(clock * 30.0)
		art.part(SHEET, MOUND, Vector2(0, floor_y + 1.0), Vector2(13.5, 5))
		draw_rect(Rect2(-14, floor_y - 2, 28, 2), Color(COL_WARN, a))
		for i in 4: # odletující hlína
			var k := fposmod(clock * 2.5 + i * 0.27, 1.0)
			draw_rect(Rect2(Vector2(-10.0 + i * 6.0, floor_y - 4.0 - 14.0 * k * (1.4 - k)).round(), Vector2(2, 2)), Color("74484a"))
	if state in [State.SPIKE_WARN, State.SPIKES]:
		var rise := 16.0
		if state == State.SPIKES: # rychle vyrazí, na konci zajedou
			rise = roundf(16.0 * clampf(minf((SPIKE_TIME - timer) / 0.06, timer / 0.12), 0.0, 1.0))
		for i in int(floor_width / 16.0):
			var at := Vector2(lo + i * 16.0, floor_y)
			if state == State.SPIKE_WARN:
				draw_rect(Rect2(at + Vector2(2, -2), Vector2(12, 2)), Color(COL_WARN, 0.5 + 0.4 * sin(clock * 30.0)))
			else:
				var r: Rect2 = SPIKE[i % 2]
				draw_texture_rect_region(SHEET, Rect2(at - Vector2(0, rise), Vector2(16, rise)), Rect2(r.position, Vector2(16, rise)))
	if state in [State.HIDDEN, State.WARN, State.SPIKE_WARN, State.SPIKES]:
		_draw_msg(floor_y - 30.0)
		return
	# tělo: články po stopě hlavy, jen nad podlahou; krystaly míří ven z oblouku
	for i in range(trail.size() - 1, 0, -4):
		var p := trail[i] - position
		if p.y <= floor_y and p.length() > 6.0:
			var dir := trail[i - 1] - trail[i]
			art.part(SHEET, SEGMENTS[clampi(i / 9, 0, 2)], p, Vector2(8.5, 13.5), _heading(dir), Vector2(1, _side(dir)))
	if flash > 0.0:
		art.tint = BossArt.FLASH
	var stuck := state in [State.STUCK, State.SINK]
	var ahead := Vector2(signf(x1 - x0), 1.6) if stuck or trail.size() < 2 else trail[0] - trail[1]
	art.part(SHEET, HEAD_STUCK if state == State.STUCK else HEAD, Vector2.ZERO, Vector2(13, 9), _heading(ahead), Vector2(1, _side(ahead)))
	art.tint = Color.WHITE
	if stuck: # hlava zarytá kusadly v zemi: hromádka hlíny a jiskry
		art.part(SHEET, MOUND, Vector2(signf(x1 - x0) * 4.0, floor_y + 1.0), Vector2(13.5, 5))
		if state == State.STUCK:
			art.sparks(Vector2(0, -10), clock, Vector2(10, 3))
	_draw_msg(-HEAD_R - 14.0)

## Úhel letu po osminách kruhu / 2, ať se pixely při otáčení nevlní.
func _heading(dir: Vector2) -> float:
	return snappedf(dir.angle(), PI / 8.0)

## Při letu doleva se díl převrátí, aby krystaly zůstaly nahoře.
func _side(dir: Vector2) -> float:
	return -1.0 if dir.x < 0.0 else 1.0
