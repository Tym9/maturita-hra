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
const COL := Color(0.45, 0.2, 0.75)

var path: Array[Vector2] = []
var flips: Array[bool] = []
var shadow_flip: bool = false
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

func _fight(delta: float):
	clock += delta
	path.append(player.global_position)
	flips.append(player.sprite.flip_h if player.sprite else false)
	var i := path.size() - 1 - _delay_frames()
	if i < 0:
		global_position = path[0] # zhmotňuje se na začátku cesty
		return
	global_position = path[i]
	shadow_flip = flips[i]
	if path.size() > _delay_frames() * 4: # starou historii zahodit
		path = path.slice(path.size() - _delay_frames() * 2)
		flips = flips.slice(flips.size() - _delay_frames() * 2)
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
	if not fighting and not dead:
		return
	var a := 0.75
	if fighting and path.size() <= _delay_frames(): # telegraf: zhmotňuje se
		a = clampf(float(path.size()) / _delay_frames(), 0.0, 1.0) * 0.6
	if hit_cooldown > 0.0:
		a *= 0.5 + 0.5 * sin(clock * 40.0)
	var body := Color(COL, a)
	if flash > 0.0:
		body = Color(1, 1, 1, a)
	draw_rect(Rect2(-7, -9, 14, 18), Color(COL.darkened(0.5), a * 0.4)) # rozmazaný obrys
	draw_rect(Rect2(-6, -8, 12, 16), body)
	var f := -1.0 if shadow_flip else 1.0
	draw_rect(Rect2(f * 1.0 - 1.0 + f * 1.5, -5, 2, 2), Color(1.0, 0.85, 1.0, a))
	draw_rect(Rect2(f * 1.0 + 2.0 + f * 1.5, -5, 2, 2), Color(1.0, 0.85, 1.0, a))
	_draw_msg(-16)
