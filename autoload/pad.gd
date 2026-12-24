extends CanvasLayer

## Podpora ovladače (autoload Pad). Pohyb, skok, dash, držení zdi, hák a výběr slotu jsou přímo ve vstupních akcích
## (project.godot). Ostatní tlačítka se tu překládají na klávesy, které hra už zná, takže okna, NPC ani truhly
## o ovladači nevědí. V mřížce batohu a truhly posouvá páčka vlastní kurzor a A kliká.

signal changed ## hráč přešel mezi klávesnicí a ovladačem, nebo na ovladač jiné značky

const STICK_MIN := 0.4
const AIM_LENGTH := 60.0
const CURSOR_SPEED := 130.0
const DOUBLE_CLICK_MS := 400

## Texty s klávesami -> ovladač. Nahrazuje se shora dolů, proto je [X] před [Mezerník].
const TEXTS := {
	"Miř myší a pravým tlačítkem ho vystřel": "Miř pravou páčkou a tlačítkem RB ho vystřel",
	"miř myší na": "miř pravou páčkou na",
	"pravé tlačítko myši": "tlačítko RB",
	"pravým tlačítkem [RMB]": "pravou páčkou a střílej [RB]",
	"směrem k myši": "směrem, kam míříš",
	"klávesou Tab": "tlačítkem View",
	"klávesou S": "páčkou dolů",
	"[X / ␣]": "[A]",
	"[X]": "[Y]",
	"[E]": "[Y]",
	"[LMB / F]": "[B]",
	"[LMB] Vzít": "[A] Vzít",
	"[LMB] použije": "[A] použije",
	"[LMB": "[RT",
	"[RMB]": "[RB]",
	"[R/RMB]": "[X]",
	"[I/ESC]": "[B]",
	"[E/ESC]": "[B]",
	"[Mezerník": "[X",
	"[Tab]": "[View]",
	"[Esc]": "[Start]",
	"[Q]": "[křížek nahoru]",
	"[R]": "[křížek vlevo]",
	"[V]": "[křížek vpravo]",
	"[T]": "[křížek dolů]",
	"Šipky + Enter  ·  myš": "Křížek  ·  [A] potvrdit  ·  [B] zpět",
	"Enter / klik": "[A]",
	"(Esc)": "[B]",
}
## Tlačítka na stejném místě ovladače PlayStation (hra je jinak všude pojmenovává podle Xboxu).
const SONY := {
	"A": "✕", "B": "○", "X": "□", "Y": "△", "LB": "L1", "RB": "R1", "LT": "L2", "RT": "R2",
	"View": "Share", "Start": "Options",
}
const ITEM_KEYS := {
	JOY_BUTTON_DPAD_UP: KEY_Q, JOY_BUTTON_DPAD_LEFT: KEY_R,
	JOY_BUTTON_DPAD_RIGHT: KEY_V, JOY_BUTTON_DPAD_DOWN: KEY_T,
}

var active := false
var sony := false
var cursor := Control.new()
var _sending := false # vlastní přeložená událost, ne vstup od hráče
var _trigger_down := false
var _last_click_ms := -DOUBLE_CLICK_MS
var _last_click_pos := Vector2.ZERO
var _names := RegEx.create_from_string("(?<=\\[)[ABXY]\\b|\\b(?:LB|RB|LT|RT|View|Start)\\b") # samotné A je i česká spojka, proto jen v závorce

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 110
	cursor.visible = false
	cursor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cursor.position = Vector2(160, 90)
	cursor.draw.connect(func():
		var pts := PackedVector2Array([Vector2.ZERO, Vector2(0, 9), Vector2(2.5, 7), Vector2(6.5, 6.5)])
		cursor.draw_colored_polygon(pts, Color(1.0, 0.9, 0.5))
		pts.append(Vector2.ZERO)
		cursor.draw_polyline(pts, Color(0.08, 0.06, 0.12), 1.0))
	add_child(cursor)
	var accept := InputEventJoypadButton.new()
	accept.device = -1
	accept.button_index = JOY_BUTTON_A
	InputMap.action_add_event("ui_accept", accept) # Godot má v menu z výroby jen křížek a páčku
	Input.joy_connection_changed.connect(func(_device, connected):
		if not connected:
			_set_active(false))

func text(s: String) -> String:
	if active:
		for key in TEXTS:
			s = s.replace(key, TEXTS[key])
	return names(s)

## Název jednoho tlačítka (podle Xboxu) na připojeném ovladači.
func button(xbox: String) -> String:
	return SONY.get(xbox, xbox) if sony else xbox

## Totéž pro všechna tlačítka v textu psaném pro ovladač.
func names(s: String) -> String:
	if active and sony:
		var found := _names.search_all(s)
		found.reverse()
		for m in found:
			s = s.substr(0, m.get_start()) + SONY[m.get_string()] + s.substr(m.get_end())
	return s

## Popisek, který se při změně ovládání sám přepíše (`pad_text` = vlastní znění pro ovladač).
func track(label: Control, pad_text := ""):
	var original: String = label.text
	var refresh := func(): label.text = names(pad_text) if active and pad_text != "" else text(original)
	changed.connect(refresh)
	label.tree_exiting.connect(func():
		if changed.is_connected(refresh):
			changed.disconnect(refresh))
	refresh.call()

## Kam hráč míří: pravá páčka přesně, jinak levá do osmi směrů, jinak kam je otočený.
func aim_offset(facing: float) -> Vector2:
	var right := _stick(JOY_AXIS_RIGHT_X, JOY_AXIS_RIGHT_Y)
	if right.length() >= STICK_MIN:
		return right.normalized() * AIM_LENGTH
	var dir := Vector2(signf(Input.get_axis("move_left", "move_right")), signf(Input.get_axis("move_up", "crouch")))
	return (dir if dir != Vector2.ZERO else Vector2(facing, 0)).normalized() * AIM_LENGTH

## Otevřená mřížka batohu nebo truhly: páčka patří kurzoru, hráč stojí.
func cursor_on() -> bool:
	return active and (get_tree().get_nodes_in_group("backpack_windows").any(func(w): return w.is_visible_in_tree())
		or get_tree().get_nodes_in_group("chests").any(func(c): return c.is_window_active))

func _process(delta):
	var on := cursor_on() and not get_tree().paused
	if on and not cursor.visible:
		cursor.position = Room.SCREEN / 2.0
	cursor.visible = on
	if not on:
		return
	var move := _stick(JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y) + _stick(JOY_AXIS_RIGHT_X, JOY_AXIS_RIGHT_Y)
	if move.length() < 0.2:
		return
	cursor.position = (cursor.position + move.limit_length() * CURSOR_SPEED * delta).clamp(Vector2.ZERO, Room.SCREEN)
	_mouse(InputEventMouseMotion.new())

func _input(event):
	if _sending:
		return
	if event is InputEventKey or event is InputEventMouseButton or (event is InputEventMouseMotion and event.relative.length() > 2.0):
		_set_active(false)
	elif event is InputEventJoypadButton and event.pressed:
		_set_active(true, is_sony(Input.get_joy_guid(event.device), Input.get_joy_name(event.device)))
		if _button(event.button_index):
			get_viewport().set_input_as_handled()
	elif event is InputEventJoypadMotion:
		if absf(event.axis_value) > 0.5:
			_set_active(true, is_sony(Input.get_joy_guid(event.device), Input.get_joy_name(event.device)))
		if event.axis == JOY_AXIS_TRIGGER_RIGHT:
			var down: bool = event.axis_value > 0.5
			if down and not _trigger_down and not cursor_on(): # spoušť je osa: použít jen jednou za stisk
				var use := InputEventAction.new()
				use.action = "use_tool"
				use.pressed = true
				_send(use)
			_trigger_down = down

## Přeloží tlačítko podle toho, co je zrovna otevřené; false = nechat na akcích Godotu.
func _button(button: int) -> bool:
	var playing := get_tree().get_first_node_in_group("player") != null
	var talking: bool = DialogueManager.is_active
	var grid := cursor_on() and not get_tree().paused
	match button:
		JOY_BUTTON_START:
			_key(KEY_ESCAPE)
		JOY_BUTTON_BACK:
			if not playing or talking or get_tree().paused:
				return false
			_key(KEY_TAB)
		JOY_BUTTON_A:
			if talking:
				_after_physics(_key.bind(KEY_X))
			elif grid:
				_after_physics(_click)
			else:
				return false # skok, nebo potvrzení v menu
		JOY_BUTTON_B:
			if talking:
				return true
			_key(KEY_F if playing and not grid and not get_tree().paused else KEY_ESCAPE)
		JOY_BUTTON_X:
			if not grid:
				return false # dash
			_key(KEY_R)
		JOY_BUTTON_Y:
			if grid:
				return true
			var chest: bool = not talking and get_tree().get_nodes_in_group("chests").any(func(c): return c.player_in_range != null)
			_key(KEY_E if chest else KEY_X)
		_:
			if not button in ITEM_KEYS or not playing or talking or grid or get_tree().paused:
				return false # křížek v menu
			_key(ITEM_KEYS[button])
	return true

## Tlačítko A je i skok: okno se zavře až v dalším kroku fyziky, aby po něm hráč nevyskočil.
func _after_physics(what: Callable):
	await get_tree().physics_frame
	await get_tree().physics_frame
	what.call()

func _click():
	_mouse(InputEventMouseMotion.new())
	var now := Time.get_ticks_msec()
	var double := now - _last_click_ms < DOUBLE_CLICK_MS and cursor.position.distance_to(_last_click_pos) < 4.0
	_last_click_ms = -DOUBLE_CLICK_MS if double else now # třetí stisk už je zase obyčejný klik
	_last_click_pos = cursor.position
	for pressed in [true, false]:
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = pressed
		click.double_click = double and pressed
		_mouse(click)

func _mouse(event: InputEventMouse):
	event.position = cursor.position
	event.global_position = cursor.position
	_send(event)

func _key(keycode: Key):
	for pressed in [true, false]:
		var key := InputEventKey.new()
		key.keycode = keycode
		key.pressed = pressed
		_send(key)

func _send(event: InputEvent):
	_sending = true
	get_viewport().push_input(event, true)
	_sending = false

func _stick(x: JoyAxis, y: JoyAxis) -> Vector2:
	for device in 8: # Godot čísluje ovladače od nuly, nepřipojený vrací 0
		var v := Vector2(Input.get_joy_axis(device, x), Input.get_joy_axis(device, y))
		if v.length() >= 0.2:
			return v
	return Vector2.ZERO

## Výrobce je v GUID na 9.-12. znaku (Sony = 4c05); cizí ovladače pro PlayStation se poznají jen podle jména.
func is_sony(guid: String, joy_name: String) -> bool:
	return guid.substr(8, 4) == "4c05" or ["PS3", "PS4", "PS5", "PlayStation", "DualShock", "DualSense"].any(func(n): return joy_name.containsn(n))

func _set_active(on: bool, on_sony := false):
	if active == on and sony == on_sony:
		return
	active = on
	sony = on_sony
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN if on else Input.MOUSE_MODE_VISIBLE
	changed.emit()
