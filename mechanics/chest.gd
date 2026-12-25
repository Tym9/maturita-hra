extends Area2D

## Interaktivní steampunková truhla s mřížkovým inventářem (6x4).
## Při příchodu hráče zobrazí [E] Otevřít a po stisku klávesy E otevře Split-Screen UI
## pro přeskládání předmětů mezi batohem hráče a truhlou.

const GridInventory = preload("res://mechanics/grid_inventory.gd")
const ItemData = preload("res://mechanics/item_data.gd")
const TEXTURE := preload("res://assets/props/chest.png") # zavřená, otevřená

@export var initial_items: Array[String] = ["wrench", "grapple_hook", "gravity_coil", "health_pack", "mine_key"]

var inventory = null
var is_open: bool = false
var player_in_range: CharacterBody2D = null
var is_window_active: bool = false

@onready var prompt = $InteractPrompt
@onready var chest_window = $CanvasLayer/ChestWindow

func _ready():
	z_index = 2
	add_to_group("chests")
	inventory = GridInventory.new(6, 4)
	for item_id in initial_items:
		var item = ItemData.create(item_id)
		inventory.add_item_auto(item)
		
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	
	if prompt:
		prompt.visible = false
	if chest_window:
		chest_window.visible = false
		chest_window.closed.connect(_on_chest_window_closed)

func _unhandled_input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_E and player_in_range and not is_window_active:
			open_chest()
			get_viewport().set_input_as_handled()

func open_chest():
	is_open = true
	Audio.play("chest")
	is_window_active = true
	if prompt:
		prompt.visible = false
	if chest_window and player_in_range:
		chest_window.open_window(player_in_range, self)
	queue_redraw()

func _on_chest_window_closed():
	is_window_active = false
	if player_in_range and prompt:
		prompt.visible = true
	queue_redraw()

func on_window_closed():
	_on_chest_window_closed()

func _on_body_entered(body):
	if body.is_in_group("player"):
		player_in_range = body
		if prompt and not is_window_active:
			prompt.visible = true

func _on_body_exited(body):
	if body == player_in_range:
		player_in_range = null
		if prompt:
			prompt.visible = false
		if is_window_active and chest_window:
			chest_window.close_window()

func _draw():
	draw_texture_rect_region(TEXTURE, Rect2(-14, -14, 28, 24), Rect2(28.0 if is_open else 0.0, 0, 28, 24))
