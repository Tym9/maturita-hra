extends Control

## Samostatné okno batohu hráče (otevírá se klávesou Tab, kdekoli): mřížka batohu a oba sloty nástrojů.
## Zobrazuje mřížku batohu, informace o předmětu a ovládání rotace.

const GridInventory = preload("res://mechanics/grid_inventory.gd")
const ItemData = preload("res://mechanics/item_data.gd")

@onready var grid_view = $CenterContainer/Panel/VBoxContainer/GridInventoryView
@onready var equip_view = $CenterContainer/Panel/VBoxContainer/EquipHotbarView
@onready var info_label = $CenterContainer/Panel/VBoxContainer/InfoLabel
@onready var btn_close = $CenterContainer/Panel/VBoxContainer/Header/BtnClose

var player_inventory = null

func _ready():
	theme = GameTheme.make()
	Pad.track($CenterContainer/Panel/VBoxContainer/HintLabel)
	visible = false
	add_to_group("backpack_windows") # Esc v pauze ho zavře jako první
	if btn_close:
		btn_close.pressed.connect(close_backpack)
	if grid_view:
		grid_view.item_selected.connect(_on_item_selected)
		grid_view.item_double_clicked.connect(_on_item_double_clicked)
	if equip_view:
		equip_view.item_selected.connect(_on_item_selected)

func setup(inv: GridInventory):
	player_inventory = inv
	if grid_view:
		grid_view.setup(player_inventory, "Batoh")
	if equip_view:
		equip_view.setup(player_inventory)

func open_backpack():
	visible = true
	if player_inventory:
		if grid_view:
			grid_view.setup(player_inventory, "Batoh")
		if equip_view:
			equip_view.setup(player_inventory)
	if info_label:
		var crystal: ItemData = ItemData.create("gravity_crystal")
		info_label.text = "%s: %d   Velké: %d
%s" % [crystal.name, SaveManager.progress.crystals.size(), SaveManager.progress.grand.size(), Pad.text("2× [LMB] použije lékárničku nebo pilulku.")]

func close_backpack():
	if grid_view:
		grid_view.return_held_item()
		if grid_view.held_item_data != null and player_inventory: # nástroj vyjmutý ze slotu a nepoložený: zpět do batohu
			player_inventory.add_item_auto(grid_view.held_item_data)
			grid_view.held_item_data = null
	visible = false

func toggle_backpack():
	if visible:
		close_backpack()
	else:
		open_backpack()

## Dvojklik použije lékárničku nebo pilulku, u ostatních předmětů nic nedělá.
func _on_item_double_clicked(item_entry):
	var data: ItemData = item_entry["data"]
	var player = owner # okno je součástí player.tscn
	if player == null or not player.is_consumable(data.id):
		return
	# Hráč bere první kus daného druhu: ať zmizí ten, na který se kliklo
	player_inventory.items.erase(item_entry)
	player_inventory.items.push_front(item_entry)
	if player.use_consumable(data.id):
		info_label.text = "Použito: %s" % data.name
	elif data.id == "health_pack":
		info_label.text = "Zdraví je plné."

func _on_item_selected(item_entry):
	if info_label and not item_entry.is_empty():
		var data: ItemData = item_entry["data"]
		info_label.text = "%s (%dx%d): %s" % [data.name, data.width, data.height, Pad.text(data.description)]
