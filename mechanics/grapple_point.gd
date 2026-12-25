@tool
extends Node2D

# Kotva pro přitahovací hák. Hráč se k ní může přitáhnout klávesou E (hák),
# pokud je v dosahu a nic nestojí v cestě.
# Pohyblivá (`rail_end` ≠ 0): jezdí tam a zpět podle sdílených hodin, hák ji sleduje a odskok
# z háku přičte její rychlost. Křehká (`breakable`): `break_delay` s po zachycení praskne a hák pustí.
# room_reset křehkou kotvu obnoví.

const TEXTURE := preload("res://assets/props/anchor.png") # klid, zaměřená, křehká, praskající

@export var rail_end: Vector2 = Vector2.ZERO:
	set(val):
		rail_end = val
		queue_redraw()
@export var period: float = 3.0
@export var offset: float = 0.0
@export var breakable: bool = false:
	set(val):
		breakable = val
		queue_redraw()
@export var break_delay: float = 0.6

var highlighted: bool = false
var time: float = 0.0
var home: Vector2 = Vector2.ZERO
var crack_timer: float = -1.0
var grappler: CharacterBody2D = null

func _ready():
	home = position
	if Engine.is_editor_hint():
		return
	add_to_group("grapple_points")
	Global.room_reset.connect(_restore)

func set_highlight(value: bool):
	highlighted = value
	queue_redraw()

func _process(delta):
	time += delta
	if highlighted or rail_end != Vector2.ZERO or crack_timer >= 0.0:
		queue_redraw()

func _physics_process(delta):
	if Engine.is_editor_hint():
		return
	var hooked: bool = is_instance_valid(grappler) and grappler.grapple_anchor == self
	if rail_end != Vector2.ZERO:
		var prev := position
		var u := BeatClock.phase(period, offset) / period
		position = home + rail_end * (1.0 - absf(2.0 * u - 1.0))
		if hooked:
			grappler.set_lift_velocity((position - prev) / delta)
	if crack_timer >= 0.0:
		crack_timer -= delta
		if crack_timer < 0.0:
			# Ulomí se: z háku se pustí, hák ji už nenajde
			remove_from_group("grapple_points")
			hide()
			if hooked:
				grappler.release_grapple()

## Volá hráč při zachycení háku.
func on_grappled(player: CharacterBody2D):
	grappler = player
	if breakable and crack_timer < 0.0 and visible:
		crack_timer = break_delay

func _restore():
	crack_timer = -1.0
	queue_redraw()
	show()
	if not is_in_group("grapple_points"):
		add_to_group("grapple_points")

func _draw():
	if rail_end != Vector2.ZERO: # kolejnice: tmavá tyč s mosaznými nýty
		var from := home - position
		draw_line(from, from + rail_end, Color(0.09, 0.07, 0.1), 3.0)
		draw_line(from, from + rail_end, Color(0.48, 0.32, 0.15), 1.0)
		for end in [from, from + rail_end]:
			draw_rect(Rect2(end - Vector2(2, 2), Vector2(4, 4)), Color(0.73, 0.54, 0.24))
	var cracking := crack_timer >= 0.0
	var shake := Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) if cracking else Vector2.ZERO
	var frame := (3 if cracking else 2) if breakable else (1 if highlighted else 0)
	var tint := Color.WHITE
	if highlighted: # zaměřená kotva pulzuje světlem
		var glow := 1.15 + 0.15 * sin(time * 8.0)
		tint = Color(glow, glow, glow)
		draw_circle(shake, 12.0, Color(0.44, 0.94, 0.82, 0.2))
	draw_texture_rect_region(TEXTURE, Rect2(shake - Vector2(9.5, 9.5), Vector2(19, 19)), Rect2(frame * 19.0, 0, 19, 19), tint)
