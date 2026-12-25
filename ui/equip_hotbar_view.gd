extends Control

## Sloty výstroje v okně truhly: dva sloty [1] [2], do každého jde kterýkoli nástroj (hasák, hák, cívka).
## Klik s drženým nástrojem ho do slotu vloží (a vezme do ruky ten, který tam byl), klik bez předmětu nástroj vyjme.

signal item_selected(item_entry)

const GridInventoryView = preload("res://ui/grid_inventory_view.gd")
const ItemData = preload("res://mechanics/item_data.gd")

var inventory = null

@onready var slot_btns: Array = [$HBox/Slot0, $HBox/Slot1]

func _ready():
	custom_minimum_size = Vector2(96, 22)
	$HBox/Slot2.visible = false # dřív třetí slot; hráč má naráz jen dva nástroje
	var title := get_node_or_null("Label") as Label
	if title:
		title.text = "VÝSTROJ [1-2], jen dva nástroje:"
	for i in slot_btns.size():
		for state in ["normal", "hover", "pressed"]: # stejný rámeček jako sloty v HUD
			var box := PropArt.bar(preload("res://assets/hud/slot.png"), 3, 3)
			box.region_rect = Rect2(0 if state == "normal" else 24, 0, 24, 24)
			box.set_content_margin_all(2)
			slot_btns[i].add_theme_stylebox_override(state, box)
		slot_btns[i].icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		slot_btns[i].pressed.connect(_on_slot_pressed.bind(i))
		slot_btns[i].mouse_entered.connect(_on_slot_hovered.bind(i))

func setup(p_inventory):
	inventory = p_inventory
	if inventory:
		if not inventory.inventory_changed.is_connected(update_slots):
			inventory.inventory_changed.connect(update_slots)
	update_slots()

func update_slots():
	if not is_instance_valid(inventory):
		return
	for i in slot_btns.size():
		var btn: Button = slot_btns[i]
		var item: ItemData = inventory.get_equipped(i)
		btn.icon = item.icon if item != null else null
		if item != null:
			btn.text = "[%d]" % [i + 1] # jméno a popis ukáže okno po najetí
			btn.add_theme_color_override("font_color", Color(1.0, 0.9, 0.4, 1.0))
			btn.modulate = Color(1.15, 1.1, 0.95, 1.0)
		else:
			btn.text = "[%d] --" % [i + 1]
			btn.add_theme_color_override("font_color", Color(0.55, 0.55, 0.6, 0.8))
			btn.modulate = Color(0.7, 0.7, 0.75, 0.9)

func _on_slot_pressed(slot_idx: int):
	if not inventory:
		return
	var held = GridInventoryView.held_item_data
	var current = inventory.get_equipped(slot_idx)
	if held != null:
		if not inventory.is_equippable(held.id):
			return # lékárnička, vrták, klíč: do slotu nepatří, fungují z batohu
		inventory.equip_item(held, slot_idx)
		GridInventoryView.held_item_data = current
		GridInventoryView.source_view = null
	elif current != null:
		GridInventoryView.held_item_data = inventory.unequip_item(slot_idx)
		GridInventoryView.source_view = null
	update_slots()

func _on_slot_hovered(slot_idx: int):
	if not inventory:
		return
	var item = inventory.get_equipped(slot_idx)
	if item != null:
		item_selected.emit({"data": item, "x": -1, "y": -1, "equipped_slot": slot_idx})
