class_name MiniBoss
extends CharacterBody2D

## Společný základ minibossů (jeden v každé kapitole). Stojí v aréně mezi branami `|` (Gate s `arena`)
## své místnosti: když hráč vejde mezi ně, brány se zavřou a ukáže se ukazatel životů. Porážka je trvalá
## (příznak "boss_<id>" v progress.json), otevře brány a dá REWARD krystalů do peněženky. Smrt hráče řeší
## běžný room_reset: miniboss je ve skupině "enemies", takže ho room_camera postaví znovu s plnými životy
## a nový hned otevře brány (hráč se objeví u vchodu, před nimi). Potomci přepíšou _fight() a take_hit().

signal defeated

const REWARD := 5
const STRONG_DAMAGE := 35 # silný útok (běžný zásah je Player.HIT_DAMAGE = 25)
const HIT_COOLDOWN := 0.3 # po zásahu krátká ochrana (hasák má cooldown 0.28 s)

@export var boss_id: String = "c1"
@export var title: String = "MINIBOSS"
@export var max_hp: int = 16

var hp: int = 16
var fighting: bool = false
var dead: bool = false
var player: Node2D = null
var bar: BossBar = null
var gates: Array = []
var arena_x := Vector2(-INF, INF) # vnitřek arény mezi branami (x v souřadnicích místnosti)
var flash: float = 0.0
var hit_cooldown: float = 0.0
var hovering: bool = false # létající boss: před soubojem visí ve vzduchu, padá až poražený
var window_damage: int = 0 # poškození v aktuálním okně zranitelnosti (omráčení apod.)
var msg: String = ""
var msg_timer: float = 0.0
var art := BossArt.new(self)

func flag() -> String:
	return "boss_" + boss_id

func _ready():
	gates = get_parent().get_children().filter(func(n): return n is Gate and n.arena)
	if not Engine.is_editor_hint() and SaveManager.get_flag(flag()):
		queue_free() # už poražený: brány zůstanou otevřené (otevřené začínají)
		return
	add_to_group("enemies")
	hp = max_hp
	if gates.size() >= 2:
		var xs: Array = gates.map(func(g): return g.position.x)
		var left = gates[xs.find(xs.min())]
		arena_x = Vector2(left.position.x + left.size.x, xs.max())
	for g in gates:
		if g.is_node_ready(): # po smrti hráče je nový miniboss otevře, jinak by hráč zůstal venku (nové brány se otevřou samy)
			g.open(false)
	bar = BossBar.create(self, title, max_hp, [int(max_hp / 2.0)])
	bar.visible = false

func _physics_process(delta):
	flash = maxf(flash - delta, 0.0)
	hit_cooldown = maxf(hit_cooldown - delta, 0.0)
	msg_timer = maxf(msg_timer - delta, 0.0)
	queue_redraw()
	if not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player")
	if not dead and not fighting and is_instance_valid(player) and not player.is_dying:
		var px: float = get_parent().to_local(player.global_position).x
		if px > arena_x.x + 8.0 and px < arena_x.y - 8.0:
			start_fight()
	if dead or not fighting:
		velocity.x = 0.0
		if dead or not hovering:
			velocity.y += ProjectSettings.get_setting("physics/2d/default_gravity") * delta
		else:
			velocity.y = 0.0
		move_and_slide()
		return
	_fight(delta)
	bar.set_hp(hp, BossBar.COL_FILL if hp > max_hp / 2.0 else Color(1.0, 0.55, 0.15))

## Hráč vešel do arény: zavřít brány, ukázat ukazatel.
func start_fight():
	fighting = true
	bar.visible = true
	for g in gates:
		g.close()
	if is_instance_valid(player):
		add_collision_exception_with(player) # hráč a boss se míjejí, zraňuje dotyk přes HurtArea
	Audio.music("boss")
	_on_fight_started()

## Zásah v okně zranitelnosti: nejvýš `cap` poškození za okno (potomek nuluje window_damage, když okno
## otevře), mezi ranami HIT_COOLDOWN. Vrací true, když zásah prošel.
func window_hit(amount: int, cap: int) -> bool:
	if dead or window_damage >= cap or hit_cooldown > 0.0:
		return false
	hit_cooldown = HIT_COOLDOWN
	window_damage += amount
	damage(amount)
	return true

## Ubere životy (už po kontrole štítu / okna zranitelnosti v potomkovi).
func damage(amount: int):
	if dead:
		return
	hp = maxi(hp - amount, 0)
	flash = 0.12
	Audio.play("boss_hit")
	if hp == 0:
		_defeat()

func _defeat():
	dead = true
	fighting = false
	Global.kill_count += 1
	SaveManager.set_flag(flag())
	SaveManager.reward(REWARD)
	get_tree().call_group("enemy_projectiles", "queue_free")
	for g in gates:
		g.open()
	bar.set_hp(0)
	say("PORAŽEN!  +%d ◆" % REWARD, 2.5)
	Audio.play("boss_die")
	Audio.music(Audio.chapter_track)
	defeated.emit()
	var tw := create_tween()
	tw.tween_interval(2.0)
	tw.tween_property(self, "modulate:a", 0.0, 0.5)
	tw.tween_callback(queue_free)

## Hráč umřel uprostřed souboje (room_reset bosse nahradí) nebo odešel ze scény: zpátky hudba kapitoly.
func _exit_tree():
	if fighting and not dead:
		Audio.music(Audio.chapter_track)

func say(text: String, time: float = 0.6):
	msg = text
	msg_timer = time

func _draw_msg(y: float):
	if msg_timer > 0.0:
		var font := ThemeDB.fallback_font
		var w := font.get_string_size(msg, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
		draw_string_outline(font, Vector2(-w / 2.0, y), msg, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, 3, Color(0.08, 0.06, 0.1))
		draw_string(font, Vector2(-w / 2.0, y), msg, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(1, 0.9, 0.5))

# --- Pro potomky ---
func _on_fight_started():
	pass

func _fight(_delta: float):
	pass

func take_hit(amount: int = 1, _from_dir: Vector2 = Vector2.ZERO):
	damage(amount)

## Starší jméno zásahu.
func take_damage(amount: int = 1, from_dir: Vector2 = Vector2.ZERO):
	take_hit(amount, from_dir)
