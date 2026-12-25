extends Control

## Hotbar v HUD, malý pod ukazatelem zdraví: dva sloty výstroje [1] [2], vybraný má mosaznou linku, prázdné se nekreslí. V každém může být kterýkoli nástroj (hasák, hák, cívka);
## LMB použije nástroj ve vybraném slotu. Vedle slotů jsou ikony lékárniček [Q] a pilulek [R] [V] [T] z batohu s počtem.

const ItemData = preload("res://mechanics/item_data.gd")
const INK := Color(0.08, 0.06, 0.1)
const USES := [["health_pack", "Q", "↑"], ["stim_pill", "R", "←"], ["vision_pill", "V", "→"], ["damp_pill", "T", "↓"]] # předmět, klávesa, ovladač

@onready var slot_btns: Array = [$HBoxContainer/Slot1, $HBoxContainer/Slot2]
@onready var hint_label = $HintLabel

var player: CharacterBody2D = null
var _drawn_cooldown := 0.0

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

func _process(_delta):
	if is_instance_valid(player) and player.dash_cooldown != _drawn_cooldown:
		_drawn_cooldown = player.dash_cooldown
		queue_redraw()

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
		var item: ItemData = inv.get_equipped(i)
		slot_btns[i].mouse_filter = MOUSE_FILTER_STOP if item else MOUSE_FILTER_IGNORE
		if item == null or item.icon == null:
			continue
		var at: Vector2 = slot_btns[i].position
		var active: bool = i == player.active_slot
		var tint := Color.WHITE if active else Color(0.5, 0.5, 0.56)
		if item.id == "gravity_coil" and player.dash_cooldown > 0.0: # cívka se nabíjí odspodu, číslo = sekundy
			var full := int(16.0 * (1.0 - player.dash_cooldown / player.DASH_COOLDOWN))
			draw_texture(item.icon, at, Color(0.28, 0.26, 0.34))
			draw_texture_rect_region(item.icon, Rect2(at + Vector2(0, 16 - full), Vector2(16, full)), Rect2(0, 16 - full, 16, full), tint)
			_text(at + Vector2(6, 11), str(ceili(player.dash_cooldown)), Color.WHITE)
		else:
			draw_texture(item.icon, at, tint)
		if active:
			draw_rect(Rect2(at + Vector2(1, 16), Vector2(14, 3)), INK)
			draw_rect(Rect2(at + Vector2(2, 17), Vector2(12, 1)), Color(1.0, 0.82, 0.4))
	var x: float = slot_btns[1].position.x + 22.0
	for use in USES:
		var n: int = inv.items.filter(func(it): return it["data"].id == use[0]).size()
		if n > 0:
			draw_texture(ItemData.create(use[0]).icon, Vector2(x, 0))
			_text(Vector2(x - 1.0, 5), use[2] if Pad.active else use[1], Color(1.0, 0.88, 0.45))
			_text(Vector2(x + 12.0, 17), str(n), Color.WHITE)
			x += 20.0

func _text(at: Vector2, text: String, color: Color):
	draw_string_outline(ThemeDB.fallback_font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 6, 3, INK)
	draw_string(ThemeDB.fallback_font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 6, color)
