class_name ShadowEcho
extends MiniBoss

## Miniboss c7: Stín. Anomální ozvěna hráče: od začátku souboje si každý snímek zapíše hráčovu pozici
## a o DELAY s později ji přesně opakuje. Dotyk zraní (běžný zásah), útoky hráče jím projdou. Zranit ho
## jde jen tesla obloukem: když hráč proběhne obloukem ve chvíli, kdy je vypnutý, stín tam dorazí
## o DELAY později, kdy už nejspíš svítí (oblouk 1 s z 2 s). Tři zásahy (max_hp 3) a je po něm.
## Po zásahu ZAP_COOLDOWN s nic. Poslední život má kratší zpoždění. Stojící hráč ho nechá dojít k sobě.

const DELAY := 1.2
const DELAY_LAST := 0.9
const ZAP_COOLDOWN := 1.5
const TELEGRAPH := 0.5
const SMEAR := 5 # snímků mezi obrazy rozmazané stopy

var path: Array[Vector2] = []
var flips: Array[Vector2] = [] # otočení hráče (vodorovně, svisle)
var looks: Array[Texture2D] = [] # snímek jeho animace
var clock: float = 0.0
var hurt_area: Area2D = null

func _ready():
	collision_layer = 0
	collision_mask = 0
	hurt_area = Area2D.new()
	hurt_area.collision_layer = 0
	hurt_area.collision_mask = 1
	var hs := CollisionShape2D.new()
	hs.shape = RectangleShape2D.new()
	hs.shape.size = Vector2(8, 12) # o 3 px z každé strany menší než hráč
	hurt_area.add_child(hs)
	add_child(hurt_area)
	hovering = true
	super()

func _delay_frames() -> int:
	return roundi((DELAY_LAST if hp <= 1 else DELAY) * Engine.physics_ticks_per_second)

func _on_fight_started():
	say("JSEM TVŮJ STÍN.", 1.6)
	path.clear()
	flips.clear()
	looks.clear()

func _fight(delta: float):
	clock += delta
	path.append(player.global_position)
	var s: AnimatedSprite2D = player.sprite
	flips.append(Vector2(-1.0 if s and s.flip_h else 1.0, -1.0 if s and s.flip_v else 1.0))
	looks.append(BossArt.look(player))
	var i := path.size() - 1 - _delay_frames()
	if i < 0:
		global_position = path[0] # zhmotňuje se na začátku cesty
		return
	global_position = path[i]
	if path.size() > _delay_frames() * 4: # starou historii zahodit
		path = path.slice(path.size() - _delay_frames() * 2)
		flips = flips.slice(flips.size() - _delay_frames() * 2)
		looks = looks.slice(looks.size() - _delay_frames() * 2)
	# Dotyk zraní (normála dolů = na stín se nedá dupnout)
	EnemyContact.resolve(self, hurt_area, Vector2.DOWN, true)
	if hit_cooldown <= 0.0 and _in_arc():
		zap()

## Je stín právě v paprsku zapnutého tesla oblouku své místnosti?
func _in_arc() -> bool:
	for n in get_parent().get_children():
		if n is TeslaArc and n.dangerous:
			var local: Vector2 = (global_position - n.global_position).rotated(-n.direction.angle())
			if local.x >= 0.0 and local.x <= n.length * 16.0 and absf(local.y) < 8.0:
				return true
	return false

## Zásah obloukem: -1 život, pak chvíli nic.
func zap():
	if dead or hit_cooldown > 0.0:
		return
	hit_cooldown = ZAP_COOLDOWN
	damage(1)
	if not dead:
		say("AU!" if hp > 1 else "POSLEDNÍ JISKRA...", 0.8)

## Útoky hráče stínem projdou.
func take_hit(_amount: int = 1, _from_dir: Vector2 = Vector2.ZERO):
	if fighting and not dead:
		say("PROJDE TO SKRZ!", 0.5)

func _draw():
	if path.is_empty():
		return
	var i := maxi(path.size() - 1 - _delay_frames(), 0)
	var a := 0.85
	if fighting and path.size() <= _delay_frames(): # telegraf: zhmotňuje se
		a = clampf(float(path.size()) / _delay_frames(), 0.0, 1.0) * 0.6
	if hit_cooldown > 0.0:
		a *= 0.5 + 0.5 * sin(clock * 40.0)
	for k in [3, 2, 1]: # rozmazaná stopa: kde byl před chvílí
		var j: int = i - k * SMEAR
		if j >= 0 and path[j].distance_to(path[i]) > 3.0:
			art.echo(looks[j], to_local(path[j]), flips[j], a * 0.12 * (4 - k))
	art.echo(looks[i], Vector2.ZERO, flips[i], a, flash > 0.0)
	_draw_msg(-16)
