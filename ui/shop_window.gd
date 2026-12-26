class_name ShopWindow
extends CanvasLayer

## Okno krámku (potulný kramář Kvido): zboží s cenou v krystalech, platí se z peněženky (SaveManager.wallet()).
## Koupený předmět jde do batohu. Hra stojí, dokud je okno otevřené; Esc / X / E / Tab ho zavře.
## Vzhled společný s batohem a pauzou (GameTheme).

signal closed

const ItemData = preload("res://mechanics/item_data.gd")
## Ceny v krystalech (PLAN_EXTRAS §6).
const PRICES := {"health_pack": 3, "stim_pill": 4, "vision_pill": 5, "damp_pill": 4, "mine_key": 2}
## Kolik kusů smí být v batohu, aby krám prodal další: bohatý hráč jinak bosse přetankuje (PLAN_EXTRAS §4 krok 11).
const LIMITS := {"health_pack": 3}
const DIM := Color(0.66, 0.61, 0.54)
const CRYSTAL := Color(0.35, 0.95, 1.0)
const BAD := Color(1.0, 0.5, 0.42)

var player: Node = null
var stock: Array[String] = []
var _wallet: Label
var _info: Label
var _rows: Array[Button] = []

## Otevře krám pro hráče: okno se přidá do aktuální scény a pozastaví hru.
static func open(player_node: Node, items: Array[String]) -> ShopWindow:
	var w := ShopWindow.new()
	w.player = player_node
	w.stock = items
	player_node.get_tree().current_scene.add_child(w)
	return w

func _ready():
	layer = 5 # nad HUD hráče
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group("shop_windows")
	get_tree().paused = true
	_build()
	_refresh()
	_say("Vyber zboží. Platí se krystaly, sbírka ti zůstane.", DIM)

## Cena kusu: kdo spolkl hodně pilulek, je stálý zákazník a za každou platí o krystal víc.
static func price_of(item_id: String) -> int:
	return PRICES.get(item_id, 0) + (1 if item_id.ends_with("_pill") and Global.pill_count >= Global.PILLS_REGULAR else 0)

## Koupí jeden kus; vrací false (a napíše proč), když je v batohu už limit kusů, chybí krystaly nebo místo.
func buy(item_id: String) -> bool:
	var price := price_of(item_id)
	var item = ItemData.create(item_id)
	if _at_limit(item_id):
		_say("%s: v batohu už máš %d, víc ti Kvido neprodá." % [item.name, LIMITS[item_id]], BAD)
		return false
	if SaveManager.wallet() < price:
		_say("Nemáš dost krystalů (chybí %d)." % (price - SaveManager.wallet()), BAD)
		return false
	if not player.grid_inventory.add_item_auto(item):
		_say("Batoh je plný.", BAD)
		return false
	SaveManager.spend(price)
	Audio.play("buy")
	if is_instance_valid(player.inventory_ui) and player.inventory_ui.has_method("update_ui"):
		player.inventory_ui.update_ui()
	_say("Koupeno: %s. Leží v batohu." % item.name, CRYSTAL)
	_refresh()
	return true

func close():
	if is_queued_for_deletion():
		return
	get_tree().paused = false
	closed.emit()
	queue_free()

func _unhandled_input(event):
	if event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_ESCAPE, KEY_X, KEY_E, KEY_TAB]:
		close()
		get_viewport().set_input_as_handled()

func _refresh():
	_wallet.text = "Krystaly k utracení: %d" % SaveManager.wallet()
	for i in _rows.size():
		var ok: bool = SaveManager.wallet() >= price_of(stock[i]) and not _at_limit(stock[i])
		_rows[i].modulate.a = 1.0 if ok else 0.55

func _at_limit(item_id: String) -> bool:
	return item_id in LIMITS and player.grid_inventory.items.filter(func(e): return e["data"].id == item_id).size() >= LIMITS[item_id]

func _say(text: String, color: Color):
	if color == BAD:
		Audio.play("error")
	_info.text = Pad.text(text)
	_info.add_theme_color_override("font_color", color)

func _build():
	var root := Control.new()
	root.theme = GameTheme.make()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.45)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(center)
	var panel := PanelContainer.new()
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(176, 0)
	box.add_theme_constant_override("separation", 2)
	panel.add_child(box)
	var title := _label("Kvido · potulný kramář", "Title")
	title.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(title)
	_wallet = _label("", "")
	_wallet.add_theme_color_override("font_color", CRYSTAL)
	var purse := HBoxContainer.new()
	purse.alignment = BoxContainer.ALIGNMENT_CENTER
	purse.add_child(_wallet)
	purse.add_child(_gem())
	box.add_child(purse)
	for id in stock:
		var item = ItemData.create(id)
		var b := Button.new()
		b.icon = item.icon
		b.text = item.name
		b.custom_minimum_size.y = 16
		var price := HBoxContainer.new() # cena u pravého okraje řádku
		price.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		price.offset_right = -12
		price.alignment = BoxContainer.ALIGNMENT_END
		price.mouse_filter = Control.MOUSE_FILTER_IGNORE
		price.add_child(_label(str(price_of(id)), ""))
		price.add_child(_gem())
		b.add_child(price)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.pressed.connect(buy.bind(id))
		b.focus_entered.connect(_say.bind(item.description, DIM))
		b.mouse_entered.connect(b.grab_focus)
		box.add_child(b)
		_rows.append(b)
	_info = _label("", "Info")
	_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_info.custom_minimum_size = Vector2(176, 22)
	box.add_child(_info)
	var leave := _label("[Esc] odejít", "Hint")
	leave.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Pad.track(leave)
	box.add_child(leave)
	if not _rows.is_empty():
		_rows[0].grab_focus.call_deferred()

func _label(text: String, variation: String) -> Label:
	var l := Label.new()
	l.text = text
	l.theme_type_variation = variation
	return l

func _gem() -> TextureRect:
	var g := TextureRect.new()
	g.texture = preload("res://assets/props/crystal_icon.png")
	g.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return g
