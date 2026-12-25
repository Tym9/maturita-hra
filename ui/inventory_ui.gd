extends Control

## Hotbar v HUD: dva sloty výstroje [1] [2]. V každém může být kterýkoli nástroj (hasák, hák, cívka);
## LMB použije nástroj ve vybraném slotu. Vedle slotů jsou ikony lékárniček [Q] a pilulek [R] [V] [T] z batohu s počtem.

const ItemData = preload("res://mechanics/item_data.gd")
const SLOT := preload("res://assets/hud/slot.png") # běžný, vybraný
const INK := Color(0.08, 0.06, 0.1)
const USES := [["health_pack", "Q", "↑"], ["stim_pill", "R", "←"], ["vision_pill", "V", "→"], ["damp_pill", "T", "↓"]] # předmět, klávesa, ovladač

@onready var slot_btns: Array = [$HBoxContainer/Slot1, $HBoxContainer/Slot2]
@onready var hint_label = $HintLabel

var player: CharacterBody2D = null

func _ready():
	player = owner as CharacterBody2D
	if not player and get_parent() is CanvasLayer:
		player = get_parent().get_parent() as CharacterBody2D
	$HBoxContainer/Slot3.visible = false # dřív třetí slot; hráč má naráz jen dva nástroje
	for i in slot_btns.size():
		slot_btns[i].pressed.connect(_on_slot_clicked.bind(i))
		slot_btns[i].flat = true # vzhled kreslí _draw
		slot_btns[i].text = ""
		slot_btns[i].add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		slot_btns[i].focus_mode = Control.FOCUS_NONE # jinak by ho skok nebo dash stiskl jako tlačítko
	$HBoxContainer.sort_children.connect(queue_redraw)
	Pad.changed.connect(update_ui)
	var inv = player.get("grid_inventory") if is_instance_valid(player) else null
	if inv and not inv.inventory_changed.is_connected(update_ui):
		inv.inventory_changed.connect(update_ui)
	update_ui()

func _on_slot_clicked(slot_index: int):
	if is_instance_valid(player) and player.has_method("select_hotbar_slot"):
		player.select_hotbar_slot(slot_index)
	update_ui()

func update_ui():
	if not is_instance_valid(player):
		return
	if hint_label:
		hint_label.text = Pad.names("LB: slot | RT: použít\nRB: hák | View: batoh") if Pad.active else "[1-2]: slot | LMB: použít\nRMB: hák | Tab: batoh"
	queue_redraw()

func _draw():
	var inv = player.get("grid_inventory") if is_instance_valid(player) else null
	if inv == null:
		return
	for i in slot_btns.size():
		var at: Vector2 = $HBoxContainer.position + slot_btns[i].position
		var active: bool = i == player.active_slot
		var item: ItemData = inv.get_equipped(i)
		draw_texture_rect_region(SLOT, Rect2(at, Vector2(24, 24)), Rect2(24.0 if active else 0.0, 0, 24, 24))
		if item and item.icon:
			draw_texture(item.icon, at + Vector2(4, 4), Color.WHITE if active else Color(0.6, 0.6, 0.65))
		_text(at + Vector2(3, 9), str(i + 1), Color(1.0, 0.88, 0.45) if active else Color(0.7, 0.7, 0.75))
	var x: float = $HBoxContainer.position.x + slot_btns[1].position.x + 32.0
	for use in USES:
		var n: int = inv.items.filter(func(it): return it["data"].id == use[0]).size()
		if n > 0:
			draw_texture(ItemData.create(use[0]).icon, Vector2(x, 10))
			_text(Vector2(x - 1.0, 11), use[2] if Pad.active else use[1], Color(1.0, 0.88, 0.45))
			_text(Vector2(x + 11.0, 26), str(n), Color.WHITE)
			x += 20.0

func _text(at: Vector2, text: String, color: Color):
	draw_string_outline(ThemeDB.fallback_font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 7, 3, INK)
	draw_string(ThemeDB.fallback_font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 7, color)
