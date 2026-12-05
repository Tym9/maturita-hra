class_name SlagGolem
extends MiniBoss

## Miniboss c5: Struskový golem ve stavidlové galerii. Rozžhavený: dotyk pálí a rány nic nedělají.
## Útoky: hází hroudy strusky obloukem na hráče (LOB_WINDUP s zvedá žhnoucí ruku) a po dvou až třech
## hodech udeří pěstmi do země (SLAM_WINDUP s obě ruce nahoře, oranžově): struska zaplaví podlahu arény
## o FLOOD_RISE px (zabíjí hned jako každá struska), FLOOD_HOLD s drží, pak opadne. Přečkat se dá na
## kamenných římsách. Potom golem COOL_TIME s chladne (šedý, neškodný): dash skrz něj ubere 4, hasák 2,
## nejvýš COOL_DAMAGE za jedno vychladnutí. Od půlky životů je všechno o 30 % rychlejší.
## Počátek = střed těla, paty na +20.

enum State { WALK, LOB, SLAM_WINDUP, FLOOD, COOL }

const WALK_SPEED := 25.0
const LOB_WINDUP := 0.5
const LOB_TIME := 0.9 # let hroudy
const SLAM_WINDUP := 0.7
const FLOOD_RISE := 24.0
const FLOOD_UP := 0.8
const FLOOD_HOLD := 1.6
const COOL_TIME := 2.5
const COOL_DAMAGE := 8
const FOOT := 20.0
const WALL_GAP := 16.0 # px: o tolik se zastaví před zdí nebo bokem římsy

const COL_ROCK := Color(0.22, 0.17, 0.16)
const COL_COOL := Color(0.45, 0.45, 0.48)
const COL_HOT := Color(1.0, 0.45, 0.1)

## Šířka záplavy od levé brány arény doprava (px)
@export var flood_width: float = 288.0

var state: State = State.WALK
var timer: float = 0.0
var step: int = 0
var facing: int = -1
var clock: float = 0.0
var flood: MoltenSlag = null
var hurt_area: Area2D = null

func _ready():
	collision_layer = 2
	collision_mask = 1
	var col := CollisionShape2D.new()
	col.shape = RectangleShape2D.new()
	col.shape.size = Vector2(24, 38)
	col.position = Vector2(0, 1)
	add_child(col)
	hurt_area = Area2D.new()
	hurt_area.collision_layer = 0
	hurt_area.collision_mask = 1
	var hs := CollisionShape2D.new()
	hs.shape = RectangleShape2D.new()
	hs.shape.size = Vector2(28, 40)
	hurt_area.add_child(hs)
	add_child(hurt_area)
	super()
	if is_queued_for_deletion():
		return
	# Záplava je dítě golema (top_level, aby nejezdila s ním): po smrti hráče zmizí s ním a nový si udělá svou
	flood = MoltenSlag.new()
	flood.top_level = true
	flood.size = Vector2(flood_width, 0.0)
	flood.max_rise = FLOOD_RISE
	add_child(flood)
	var left := arena_x.x if arena_x.x > -INF else position.x - flood_width / 2.0
	flood.global_position = get_parent().to_global(Vector2(left + flood_width / 2.0, position.y + FOOT))

func _speed() -> float:
	return 1.3 if hp <= max_hp / 2.0 else 1.0

func _set_state(s: State, t: float):
	state = s
	timer = t

func _on_fight_started():
	say("ROZTAVÍM TĚ!", 1.4)
	_set_state(State.WALK, 1.2)

func _fight(delta: float):
	clock += delta
	timer -= delta * _speed()
	velocity.y += ProjectSettings.get_setting("physics/2d/default_gravity") * delta
	var dx: float = player.global_position.x - global_position.x
	velocity.x = 0.0
	match state:
		State.WALK:
			facing = 1 if dx > 0.0 else -1
			# ke zdi / boku římsy dojde jen na dlaždici, ať žhavá hlava nesahá na hráče stojícího na římse
			var wall := move_and_collide(Vector2(facing * WALL_GAP, 0.0), true)
			if absf(dx) > 24.0 and not (wall and absf(wall.get_normal().x) > 0.5):
				velocity.x = facing * WALK_SPEED * _speed()
			if timer <= 0.0:
				step += 1
				var lobs := 3 if hp <= max_hp / 2.0 else 2
				if step % (lobs + 1) == 0:
					_set_state(State.SLAM_WINDUP, SLAM_WINDUP)
				else:
					_set_state(State.LOB, LOB_WINDUP)
		State.LOB:
			if timer <= 0.0:
				_lob()
				_set_state(State.WALK, 0.7)
		State.SLAM_WINDUP:
			if timer <= 0.0:
				say("ŽÁR!", 0.8)
				_set_state(State.FLOOD, FLOOD_UP * 2.0 + FLOOD_HOLD)
		State.FLOOD:
			var t := FLOOD_UP * 2.0 + FLOOD_HOLD - timer # čas od úderu
			flood.risen = FLOOD_RISE * clampf(minf(t, FLOOD_UP * 2.0 + FLOOD_HOLD - t) / FLOOD_UP, 0.0, 1.0)
			if timer <= 0.0:
				flood.risen = 0.0
				window_damage = 0
				say("SYČÍ...", 0.8)
				_set_state(State.COOL, COOL_TIME)
		State.COOL:
			if timer <= 0.0:
				_set_state(State.WALK, 1.0)
	if arena_x.x > -INF: # nevyleze z arény
		var lo := arena_x.x + 16.0
		var hi := arena_x.x + flood_width - 16.0
		if (position.x <= lo and velocity.x < 0.0) or (position.x >= hi and velocity.x > 0.0):
			velocity.x = 0.0
	move_and_slide()
	var cool := state == State.COOL
	EnemyContact.resolve(self, hurt_area, Vector2.UP, not cool)

func _lob():
	var hand := position + Vector2(facing * 12.0, -18.0)
	var b := SlagBlob.new()
	b.position = hand
	var target: Vector2 = get_parent().to_local(player.global_position)
	b.velocity = SlagBlob.aim(hand, target, LOB_TIME / _speed())
	get_parent().add_child(b)

## Zásah: jen vychladlého (dash 4, ostatní 2), rozžhavený ránu nevnímá.
func take_hit(amount: int = 1, _from_dir: Vector2 = Vector2.ZERO):
	if dead or not fighting:
		return
	if state != State.COOL:
		say("ŽHAVÝ!", 0.4)
		return
	var dashing: bool = is_instance_valid(player) and player.is_dashing
	if window_hit(4 if dashing else amount, COOL_DAMAGE) and window_damage >= COOL_DAMAGE and not dead:
		timer = minf(timer, 0.3)

func _defeat():
	if flood:
		flood.risen = 0.0
	super()

func _draw():
	var cool := state == State.COOL
	var reheat := cool and timer < 0.4
	var body := COL_COOL if cool and not reheat else COL_ROCK
	if flash > 0.0:
		body = body.lerp(Color.WHITE, 0.7)
	var glow := COL_HOT if not cool else COL_HOT.darkened(0.8)
	var warn := state in [State.LOB, State.SLAM_WINDUP]
	var f := float(facing)
	if warn:
		draw_rect(Rect2(-16, -23, 32, 44), Color(COL_HOT, 0.35 + 0.35 * sin(clock * 30.0)), false, 2.0)
	# nohy, tělo, hlava
	draw_rect(Rect2(-11, 12, 8, 8), body.darkened(0.2))
	draw_rect(Rect2(3, 12, 8, 8), body.darkened(0.2))
	draw_rect(Rect2(-12, -10, 24, 23), body)
	draw_rect(Rect2(-8, -19, 16, 10), body)
	# žhnoucí praskliny
	draw_line(Vector2(-6, -6), Vector2(-2, 2), glow, 1.0)
	draw_line(Vector2(-2, 2), Vector2(-5, 9), glow, 1.0)
	draw_line(Vector2(5, -8), Vector2(2, 0), glow, 1.0)
	draw_line(Vector2(2, 0), Vector2(7, 6), glow, 1.0)
	# oči
	var eye := Color(1.0, 0.9, 0.3) if not cool else Color(0.3, 0.3, 0.3)
	draw_rect(Rect2(f * 2.0 - 4.0, -16, 3, 2), eye)
	draw_rect(Rect2(f * 2.0 + 1.0, -16, 3, 2), eye)
	# ruce: při ráně obě nahoře, při hodu jedna nahoře s hroudou
	for side in [-1.0, 1.0]:
		var up: bool = state == State.SLAM_WINDUP or (state == State.LOB and side == f)
		var arm := Rect2(side * 12.0 - (6.0 if side < 0 else 0.0), -24.0 if up else -8.0, 6, 16)
		draw_rect(arm, body.darkened(0.1))
		if up:
			draw_circle(Vector2(arm.get_center().x, arm.position.y), 4.0, COL_HOT)
	if cool and not reheat: # pára
		for i in 3:
			var y := -22.0 - fmod(clock * 12.0 + i * 6.0, 18.0)
			draw_circle(Vector2(-6 + i * 6, y), 2.0, Color(1, 1, 1, 0.35))
	_draw_msg(-30)
