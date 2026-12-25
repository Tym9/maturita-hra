class_name BossArt
extends RefCounted

## Skládá minibosse a Správce z dílů v assets/bosses (dělá je tools/create_boss_assets.py). Boss ve svém
## _draw() volá part(); rim() nakreslí totéž tělo jako žhavý obrys (telegraf útoku).

const FX := preload("res://assets/bosses/fx.png")
const PUFFS := [Rect2(0, 0, 4, 4), Rect2(5, 0, 7, 7), Rect2(13, 0, 7, 7)]
const SPARK := Rect2(21, 0, 5, 5)
const WARN := Color(12.0, 4.0, 0.8) # násobí barvy textury: i tmavý obrys (#16111a) se rozsvítí do oranžova
const FLASH := Color(3.5, 3.5, 3.5) # zásah
const ECHO := Color(0.62, 0.3, 1.0) # stín hráče
const ECHO_RIM := Color(7.0, 2.5, 11.0)

const PLAYER_SCALE := 0.1875 # jako Sprite2D v player.tscn

var on: CanvasItem
var tint := Color.WHITE
var shift := Vector2.ZERO

func _init(item: CanvasItem):
	on = item

## Díl `r` z archu `sheet`: bod `pivot` (px v dílu) leží na `at`, kolem něj se otáčí a zrcadlí (`flip`).
func part(sheet: Texture2D, r: Rect2, at: Vector2, pivot := Vector2.ZERO, rot := 0.0, flip := Vector2.ONE):
	on.draw_set_transform(at + shift, rot, flip)
	on.draw_texture_rect_region(sheet, Rect2(-pivot, r.size), r, tint)
	on.draw_set_transform(Vector2.ZERO)

## Žhavý obrys přesně podle tvaru: `body` (funkce, která kreslí díly) čtyřikrát posunuté o 1 px pod tělem.
func rim(body: Callable, alpha: float, color := WARN):
	tint = Color(color, alpha)
	for d in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		shift = d
		body.call()
	shift = Vector2.ZERO
	tint = Color.WHITE

## Snímek animace, který má hráč právě teď (stíny ho s odstupem zopakují).
static func look(player: Node2D) -> Texture2D:
	var s: AnimatedSprite2D = player.sprite
	return s.sprite_frames.get_frame_texture(s.animation, s.frame) if s else null

## Stín hráče: jeho zaznamenaný snímek fialově, se svítícím obrysem.
func echo(tex: Texture2D, at: Vector2, flip: Vector2, alpha: float, flashing := false):
	if tex == null:
		return
	var size := tex.get_size()
	var body := part.bind(tex, Rect2(Vector2.ZERO, size), at, size / 2.0, 0.0, flip * PLAYER_SCALE)
	rim(body, alpha * 0.6, ECHO_RIM)
	tint = Color(FLASH if flashing else ECHO, alpha)
	body.call()
	tint = Color.WHITE

## Pára: tři obláčky stoupají z `at` v rozestupu `gap`; tyrkysová = odkryté slabé místo.
func steam(at: Vector2, clock: float, gap: float, color: Color):
	for i in 3:
		var k := fposmod(clock * 0.9 + i * 0.37, 1.0)
		var r: Rect2 = PUFFS[int(k * 3.0)]
		tint = Color(color, color.a * (1.0 - k * 0.6))
		part(FX, r, at + Vector2((i - 1) * gap, -16.0 * k).round(), (r.size / 2.0).floor())
	tint = Color.WHITE

## Omráčení: jiskry krouží po elipse kolem `at`.
func sparks(at: Vector2, clock: float, radius: Vector2):
	for i in 3:
		var a := clock * 5.0 + i * TAU / 3.0
		part(FX, SPARK, (at + Vector2(cos(a), sin(a)) * radius).round(), Vector2(2, 2))
