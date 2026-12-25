@tool
class_name CrystalSpikes
extends Node2D

## Nestabilní krystalové bodce: když se hráč přiblíží (pás `reach`+1 dlaždic před nimi, o dlaždici
## širší na každou stranu), prasklina 0.4 s rudě žhne a pak z povrchu vyrazí bodce o `reach` dlaždic.
## Po `out_time` se zatáhnou a `cooldown` s nereagují - okno pro průchod („vylákej, pak projdi“).
## Počátek = střed základny na povrchu, `direction` = kam bodce míří. Obnoví se při room_reset
## (skupina "room_reset": kamera je po smrti v místnosti postaví znovu ze scény).

const SHARDS := preload("res://assets/hazards/crystal_spikes.png") # 3 varianty 16x48, hrot nahoře
const SEEDS := preload("res://assets/hazards/crystal_seeds.png") # zárodky 16x8: klid, žhnutí
const TILE := 16.0
const HITBOX_MARGIN := 3.0
const BURST_TIME := 0.08
const RETRACT_TIME := 0.25

enum State { IDLE, WARN, OUT, RETRACT, COOLDOWN }

## Šířka v dlaždicích
@export var count: int = 2:
	set(val):
		count = maxi(1, val)
		queue_redraw()
## Délka vyražených bodců v dlaždicích
@export var reach: int = 2:
	set(val):
		reach = maxi(1, val)
		queue_redraw()
@export var direction: Vector2 = Vector2.UP:
	set(val):
		direction = val
		queue_redraw()
@export var warn_time: float = 0.4
@export var out_time: float = 2.0
@export var cooldown: float = 1.0

var state: State = State.IDLE
var timer: float = 0.0
var extension: float = 0.0
var trigger: Area2D = null
var kill_area: Area2D = null
var kill_col: CollisionShape2D = null

func _ready():
	if Engine.is_editor_hint():
		return
	add_to_group("room_reset")
	var rot := Vector2.UP.angle_to(direction)
	trigger = Area2D.new()
	trigger.collision_layer = 0
	trigger.collision_mask = 1
	trigger.rotation = rot
	var trigger_col := CollisionShape2D.new()
	trigger_col.shape = RectangleShape2D.new()
	trigger_col.shape.size = Vector2((count + 2) * TILE, (reach + 1) * TILE)
	trigger_col.position = Vector2(0.0, -(reach + 1) * TILE / 2.0)
	trigger.add_child(trigger_col)
	add_child(trigger)
	kill_area = Area2D.new()
	kill_area.collision_layer = 0
	kill_area.collision_mask = 1
	kill_area.rotation = rot
	kill_col = CollisionShape2D.new()
	kill_col.shape = RectangleShape2D.new()
	kill_area.add_child(kill_col)
	add_child(kill_area)

func _physics_process(delta):
	if Engine.is_editor_hint():
		return
	match state:
		State.IDLE:
			if HazardKill.player_in(trigger):
				state = State.WARN
				timer = warn_time
		State.WARN:
			timer -= delta
			if timer <= 0.0:
				state = State.OUT
				timer = out_time
		State.OUT:
			extension = minf(1.0, extension + delta / BURST_TIME)
			timer -= delta
			if timer <= 0.0:
				state = State.RETRACT
		State.RETRACT:
			extension = maxf(0.0, extension - delta / RETRACT_TIME)
			if extension <= 0.0:
				state = State.COOLDOWN
				timer = cooldown
		State.COOLDOWN:
			timer -= delta
			if timer <= 0.0:
				state = State.IDLE
	if extension > 0.0:
		# Smrtící oblast = vyražené bodce, užší a kratší o pár px než grafika
		var length := extension * reach * TILE
		kill_col.shape.size = Vector2(count * TILE - 2.0 * HITBOX_MARGIN, maxf(1.0, length - HITBOX_MARGIN))
		kill_col.position = Vector2(0.0, -(length - HITBOX_MARGIN) / 2.0)
		HazardKill.check(kill_area)
	queue_redraw()

func _draw():
	draw_set_transform(Vector2.ZERO, Vector2.UP.angle_to(direction))
	var hw := count * TILE / 2.0
	if Engine.is_editor_hint():
		draw_rect(Rect2(-hw, -reach * TILE, count * TILE, reach * TILE), Color(1.0, 0.3, 0.3, 0.15))
	# Krystalové bodce: rudé (smrtící), vyjíždějí ze země; delší než textura pokračují opakovanou patou
	var height := roundf(extension * reach * TILE)
	var glowing := state == State.WARN and fmod(timer, 0.1) < 0.06 or state == State.OUT
	for i in count:
		var x := -hw + i * TILE
		var variant := posmod(i * 2 + int(position.x / TILE), 3) * TILE
		var tip := minf(height, 48.0)
		if tip > 0.0:
			draw_texture_rect_region(SHARDS, Rect2(x, -height, TILE, tip), Rect2(variant, 0.0, TILE, tip))
		var y := -height + tip
		while y < 0.0:
			var h := minf(8.0, -y)
			draw_texture_rect_region(SHARDS, Rect2(x, y, TILE, h), Rect2(variant, 40.0, TILE, h))
			y += h
		# Zárodky v povrchu; 0.4 s před výpadem rudě blikají (telegraf)
		draw_texture_rect_region(SEEDS, Rect2(x, -7.0, TILE, 8.0), Rect2(TILE if glowing else 0.0, 0.0, TILE, 8.0))
