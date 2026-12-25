@tool
class_name DecorProp
extends Node2D

## Dekorace bez kolize (textury z tools/create_decor_assets.py). Počátek = podlaha pod předmětem, střed buňky.

enum Kind { LANTERN, BANNER, ANTENNA, DEAD_TREE, BLIGHT_CRYSTAL, CORP_PYLON, FIRE, CORP_BANNER, CLOCK }

const FIRE := preload("res://assets/props/fire.png") # 8 snímků
const LANTERN := preload("res://assets/props/lantern.png") # zhasnutá, svítí
const FLAG := preload("res://assets/props/flag.png") # 6 snímků vlnění
const CORP_FLAG := preload("res://assets/props/corp_flag.png") # 6 snímků vlnění
const ANTENNA := preload("res://assets/props/antenna.png") # světélko zhasnuté, rozsvícené
const TREE := preload("res://assets/props/dead_tree.png")
const CRYSTALS := preload("res://assets/props/blight.png") # 3 různé trsy
const CAMERA := preload("res://assets/props/camera.png") # do strany, šikmo dolů, na diváka
const CLOCK := preload("res://assets/props/clock.png")
const GLOW_WARM := preload("res://assets/props/glow_warm.png")
const GLOW_BLIGHT := preload("res://assets/props/glow_blight.png")
const HAND := Color(0.14, 0.11, 0.12)

@export var kind: Kind = Kind.LANTERN:
	set(val):
		kind = val
		queue_redraw()

## Jen CLOCK: ručička poskočí každou půlku periody, tedy přesně s výměnou rytmických bloků.
@export var period: float = 4.0

var t := 0.0
## Celeste: svět si hráče všímá (nastavuje RoomLife). lit = lucerna už se rozsvítila (0..1), look = směr k hráči (korporátní oko).
var lit := 1.0
var look := Vector2.ZERO

func _ready():
	z_index = -1
	set_process(kind in [Kind.LANTERN, Kind.BANNER, Kind.CORP_BANNER, Kind.ANTENNA, Kind.BLIGHT_CRYSTAL, Kind.CORP_PYLON, Kind.FIRE, Kind.CLOCK] and not Engine.is_editor_hint())

func _process(delta):
	t += delta
	queue_redraw()

func _draw():
	var seed_x := int(absf(global_position.x) / 16.0) # sousední kusy se neliší jen polohou
	match kind:
		Kind.LANTERN: # sloupek s parní lucernou
			draw_texture(GLOW_WARM, Vector2(-28, -49), Color(1, 1, 1, (0.85 + 0.15 * sin(t * 5.0)) * lit))
			_prop(LANTERN, 2, 1 if lit > 0.4 else 0, 5)
		Kind.BANNER: # korouhev odboje (ozubené kolo na tyrkysové)
			_prop(FLAG, 6, (int(t * 7.0) + seed_x) % 6, 4)
		Kind.ANTENNA: # svépomocí slepená anténa odboje, světélko krátce pohasne
			_prop(ANTENNA, 2, 1 if fmod(t + seed_x, 3.0) < 2.4 else 0, 12)
		Kind.DEAD_TREE:
			_prop(TREE, 1, 0, 14, seed_x % 2 == 1)
		Kind.BLIGHT_CRYSTAL: # krystalová nákaza prorůstající zemí
			draw_texture(GLOW_BLIGHT, Vector2(-20, -28), Color(1, 1, 1, 0.75 + 0.25 * sin(t * 2.0 + seed_x)))
			_prop(CRYSTALS, 3, seed_x % 3, 11, seed_x % 2 == 1)
		Kind.FIRE: # hořící trosky (nálet na tábor) - jen dekorace, nezraňuje
			var glow := 13.0 + sin(t * 9.0) + sin(t * 5.3)
			draw_circle(Vector2(0, -9), glow, Color(1.0, 0.45, 0.1, 0.12))
			draw_circle(Vector2(0, -7), glow * 0.6, Color(1.0, 0.6, 0.2, 0.12))
			var frame := (int(t * 11.0) + seed_x * 3) % 8
			draw_texture_rect_region(FIRE, Rect2(-13, -33, 26, 34), Rect2(frame * 26.0, 0, 26, 34))
			for k in 3: # jiskry
				var y := -fposmod(t * 20.0 + k * 9.0, 28.0)
				draw_rect(Rect2(Vector2(sin(t * 3.0 + k) * 6.0, y - 20.0), Vector2(1, 1)), Color(1.0, 0.7, 0.3, 0.8))
		Kind.CORP_PYLON: # kamera korporace, otáčí se za hráčem
			_prop(CAMERA, 3, 2 if absf(look.x) < 0.35 else 1 if look.y > 0.35 else 0, 8, look.x < 0.0)
		Kind.CLOCK: # ciferník věžních hodin (počátek = střed)
			var half := period / 2.0
			var now: float = 0.0 if Engine.is_editor_hint() else BeatClock.time
			var step := floorf(now / half) + smoothstep(0.0, 0.12, fmod(now, half)) - 1.0 # krátké cuknutí po výměně
			draw_texture(CLOCK, Vector2(-29, -29))
			_hand(-PI / 2.0 + step * TAU / 12.0, 18)
			_hand(-PI / 2.0 + step * TAU / 144.0, 11)
			draw_rect(Rect2(-2, -2, 4, 4), Color(0.73, 0.54, 0.24))
		Kind.CORP_BANNER: # propagandistický prapor korporace (rudý s mosazným kruhem)
			_prop(CORP_FLAG, 6, (int(t * 5.0) + seed_x) % 6, 11)

## Snímek listu patou na zemi (spodní obrys je 1 px v ní); `pivot` = sloupec, který stojí na počátku.
func _prop(sheet: Texture2D, frames: int, frame: int, pivot: int, flip := false):
	var s := Vector2(sheet.get_width() / float(frames), sheet.get_height())
	var left := -(s.x - pivot) if flip else -float(pivot)
	draw_texture_rect_region(sheet, Rect2(left, 1.0 - s.y, -s.x if flip else s.x, s.y), Rect2(frame * s.x, 0, s.x, s.y))

## Ručička hodin po pixelech hry.
func _hand(angle: float, length: int):
	for i in length:
		draw_rect(Rect2((Vector2.from_angle(angle) * i).round() - Vector2.ONE, Vector2(2, 2)), HAND)
