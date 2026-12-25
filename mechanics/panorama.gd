@tool
class_name Panorama
extends Node2D

## Krajina za místnostmi s paralaxou (textury assets/backgrounds, dělá je tools/create_backgrounds.py).
## Venku se vrstvy posouvají jen vodorovně a obzor drží u spodku záběru, uvnitř hory se vzor opakuje oběma směry.
## Poloha se bere ze světových souřadnic a kamery, takže přes hranici místností obraz pokračuje. Dědí RoomDecor a RoomBackdrop.

const VIEW := Vector2(320, 180)
const SCROLL := [0.04, 0.14, 0.3, 0.52] # obloha, dálka, střed, blízko: kolik z pohybu kamery vrstva udělá
const SINK := [0.9, 0.6, 0.85, 1.0] # jak rychle vrstva klesá s výškou (vrcholky mizí později než mraky)
const FIRE_AFTER := 1 # žár a dým náletu leží za vrstvou středu
const LANDS := {
	&"surface": [preload("res://assets/backgrounds/surface_sky.png"), preload("res://assets/backgrounds/surface_far.png"), preload("res://assets/backgrounds/surface_mid.png"), preload("res://assets/backgrounds/surface_near.png")],
	&"outpost": [preload("res://assets/backgrounds/outpost_sky.png"), preload("res://assets/backgrounds/outpost_far.png"), preload("res://assets/backgrounds/outpost_mid.png"), preload("res://assets/backgrounds/outpost_near.png")],
	&"village": [preload("res://assets/backgrounds/village_sky.png"), preload("res://assets/backgrounds/village_far.png"), preload("res://assets/backgrounds/village_mid.png"), preload("res://assets/backgrounds/village_near.png")],
	&"city": [preload("res://assets/backgrounds/city_sky.png"), preload("res://assets/backgrounds/city_far.png"), preload("res://assets/backgrounds/city_mid.png"), preload("res://assets/backgrounds/city_near.png")],
	&"mountain": [preload("res://assets/backgrounds/mountain_sky.png"), preload("res://assets/backgrounds/mountain_far.png"), preload("res://assets/backgrounds/mountain_mid.png"), preload("res://assets/backgrounds/mountain_near.png")],
}
const FIRE := preload("res://assets/backgrounds/outpost_fire.png")
const TOPS := {&"surface": Color("1a2347"), &"outpost": Color("15111d"), &"village": Color("11111b"), &"city": Color("12120f"), &"mountain": Color("080a18")}
## Uvnitř hory: [stěna, konstrukce před ní, nádech nahoře, nádech v hloubce]
const CAVES := {
	&"foundry": [preload("res://assets/backgrounds/foundry_wall.png"), preload("res://assets/backgrounds/foundry_front.png"), Color(0.85, 0.9, 1.05), Color(1.4, 1.08, 0.95)],
	&"mines": [preload("res://assets/backgrounds/mines_wall.png"), preload("res://assets/backgrounds/mines_front.png"), Color(1.05, 1.0, 0.95), Color(0.95, 0.92, 1.35)],
	&"reactor": [preload("res://assets/backgrounds/reactor_wall.png"), preload("res://assets/backgrounds/reactor_front.png"), Color(0.95, 1.0, 1.05), Color(1.15, 1.0, 1.25)],
}

var _cam := Vector2.INF # záběr, pro který je pozadí nakreslené

func _init():
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	process_priority = 100 # až po kameře
	process_mode = Node.PROCESS_MODE_ALWAYS # kamera jede i během zmrazeného přechodu mezi místnostmi

func _area() -> Vector2:
	return VIEW

## Levý horní roh záběru ve světě (v editoru spodní obrazovka místnosti).
func _view() -> Vector2:
	if Engine.is_editor_hint():
		return global_position + Vector2(0, _area().y - VIEW.y)
	return get_canvas_transform().affine_inverse().origin

func _process(_delta: float):
	var cam := _view()
	if cam != _cam and Rect2(cam, VIEW).intersects(Rect2(global_position, _area())):
		queue_redraw()

func _draw_land(land: StringName, sink := 0.0, fire := false):
	var s := _area()
	_cam = _view()
	var above := s.y - VIEW.y - clampf(_cam.y - global_position.y, 0.0, s.y - VIEW.y) # o kolik je záběr nad spodkem místnosti
	draw_rect(Rect2(Vector2.ZERO, s), TOPS[land])
	for i in 4:
		_draw_strip(LANDS[land][i], s, s.y - (1.0 - SCROLL[i]) * above + sink * SINK[i], SCROLL[i])
		if fire and i == FIRE_AFTER:
			_draw_strip(FIRE, s, s.y - (1.0 - SCROLL[i]) * above, SCROLL[i])

func _draw_strip(tex: Texture2D, s: Vector2, bottom: float, scroll: float):
	var from := maxf(0.0, bottom - tex.get_height())
	var to := minf(s.y, bottom)
	if to > from:
		draw_texture_rect_region(tex, Rect2(0, from, s.x, to - from), Rect2(_shift(scroll).x, from - bottom + tex.get_height(), s.x, to - from))

## Kde ve vzoru leží levý horní roh místnosti.
func _shift(scroll: float) -> Vector2:
	return global_position - _cam * (1.0 - scroll)

func _draw_cave(cave: StringName):
	var s := _area()
	_cam = _view()
	var tint: Color = CAVES[cave][2].lerp(CAVES[cave][3], clampf(_cam.y / 3600.0, 0.0, 1.0))
	draw_texture_rect_region(CAVES[cave][0], Rect2(Vector2.ZERO, s), Rect2(_shift(0.35), s), tint)
	draw_texture_rect_region(CAVES[cave][1], Rect2(Vector2.ZERO, s), Rect2(_shift(0.62), s), tint)
