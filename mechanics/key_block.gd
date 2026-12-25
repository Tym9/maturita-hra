extends StaticBody2D

## Klíčový blok / brána ve stylu Celeste (KeyBlock).
## Pevný blok v prostředí s klíčovou dírkou.
## Když se přiblíží hráč s letícím CelesteKey, klíč vletí do dírky, odemkne ho a blok zmizí.
## Bez létajícího klíče stačí Klíč v batohu (`mine_key`, prodává ho Kvido): spotřebuje se.
## Odemčení v místnosti kapitoly se uloží (příznak lock_<room_id>_<jméno> v progress.json), takže koupený
## klíč nepřijde nazmar smrtí ani novým načtením a zámek pak zůstane otevřený i s klíčem místnosti.

signal unlocked

const PLATE := preload("res://assets/props/lock_plate.png")
const LOCK := preload("res://assets/props/lock.png") # klid, záře dírky

@export var block_width: float = 16.0
@export var block_height: float = 32.0

var plate_box := PropArt.bar(PLATE, 4, 4)
var is_unlocked: bool = false
var is_unlocking: bool = false
var glow_time: float = 0.0

@onready var collision_shape = $CollisionShape2D
@onready var trigger_zone = $TriggerZone

func _ready():
	add_to_group("key_blocks")
	if not _flag().is_empty() and SaveManager.get_flag(_flag()):
		for n in get_parent().get_children():
			if n.has_method("start_unlock"): # létající klíč místnosti už nemá co otevřít
				n.queue_free()
		queue_free()
		return
	if trigger_zone:
		trigger_zone.body_entered.connect(_on_trigger_body_entered)
	if collision_shape and collision_shape.shape is RectangleShape2D:
		collision_shape.shape = collision_shape.shape.duplicate()
		collision_shape.shape.size = Vector2(block_width, block_height)

func _process(delta):
	if is_unlocked:
		return
	glow_time += delta
	queue_redraw()

func _on_trigger_body_entered(body):
	if is_unlocked or is_unlocking:
		return
	if body.is_in_group("player"):
		_check_for_key(body)

func _check_for_key(player: CharacterBody2D):
	var keys = get_tree().get_nodes_in_group("celeste_keys")
	for key in keys:
		if is_instance_valid(key) and key.state == 1 and key.target_player == player: # State.FOLLOWING = 1
			is_unlocking = true
			var hole_pos = global_position
			key.start_unlock(hole_pos, Callable(self, "_on_key_unlocked"))
			return
	for item in player.grid_inventory.items:
		if item["data"].id == "mine_key":
			player.grid_inventory.remove_item(item)
			if is_instance_valid(player.inventory_ui) and player.inventory_ui.has_method("update_ui"):
				player.inventory_ui.update_ui()
			_on_key_unlocked()
			return

func _flag() -> String:
	var rid = get_parent().get("room_id") # jen místnosti kapitol mají room_id (staré úrovně se neukládají)
	return "lock_%s_%s" % [rid, name] if rid else ""

func _on_key_unlocked():
	is_unlocked = true
	if not _flag().is_empty():
		SaveManager.set_flag(_flag())
	Audio.play("gate_open")
	is_unlocking = false
	if collision_shape:
		collision_shape.disabled = true
	unlocked.emit()
	_play_unlock_fx()

func _play_unlock_fx():
	var tw = create_tween()
	tw.set_parallel(true)
	tw.tween_property(self, "scale", Vector2(1.2, 1.2), 0.12)
	tw.tween_property(self, "modulate", Color(1.8, 1.5, 0.8, 0.0), 0.35)
	tw.chain().tween_callback(queue_free)

func _draw():
	if is_unlocked:
		return
	var px := Vector2(block_width, block_height)
	draw_style_box(plate_box, Rect2(-px / 2.0, px))
	draw_texture_rect_region(LOCK, Rect2(-7, -7, 14, 14), Rect2(0, 0, 14, 14))
	# Dírka jemně pulzuje, při odemykání svítí naplno
	var glow := 1.0 if is_unlocking else 0.25 + 0.25 * sin(glow_time * 4.0)
	draw_texture_rect_region(LOCK, Rect2(-7, -7, 14, 14), Rect2(14, 0, 14, 14), Color(1, 1, 1, glow))
