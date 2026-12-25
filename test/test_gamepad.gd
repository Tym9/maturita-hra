extends SceneTree

## Ovladač (autoload/pad.gd): posílá skutečné události ovladače a kontroluje pohyb, skok, dash, míření, okna, dialogy, menu a texty.

const CHAPTER := "res://levels/c1/chapter1.tscn"
var fails := 0
var pad
var dm
var sm
var player

func _ok(cond: bool, msg: String):
	print("[%s] %s" % ["PASS" if cond else "FAIL", msg])
	if not cond:
		fails += 1

func _btn(button: int, pressed: bool):
	var e := InputEventJoypadButton.new()
	e.button_index = button
	e.pressed = pressed
	Input.parse_input_event(e)

func _tap(button: int, frames := 4):
	_btn(button, true)
	await _phys(frames)
	_btn(button, false)
	await _phys(3)

func _axis(axis: int, value: float):
	var e := InputEventJoypadMotion.new()
	e.axis = axis
	e.axis_value = value
	Input.parse_input_event(e)

func _phys(n: int):
	for i in n:
		await physics_frame
	await process_frame

func _load(path: String):
	change_scene_to_file(path)
	await process_frame
	await process_frame
	await _phys(20)

func _read(p: String) -> String:
	return FileAccess.get_file_as_string(p) if FileAccess.file_exists(p) else ""

func _restore(p: String, text: String):
	if text == "":
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
		return
	FileAccess.open(p, FileAccess.WRITE).store_string(text)

func _init():
	_run.call_deferred()

func _run():
	await process_frame
	pad = root.get_node("Pad")
	dm = root.get_node("DialogueManager")
	sm = root.get_node("SaveManager")
	var save_backup := _read(sm.SAVE_PATH)
	var progress_backup := _read(sm.PROGRESS_PATH)

	# --- Hlavní menu ---
	await _load("res://main_menu.tscn")
	_ok(not pad.active, "Na začátku je aktivní klávesnice")
	var focus_before = root.gui_get_focus_owner()
	await _tap(JOY_BUTTON_DPAD_DOWN)
	_ok(pad.active and root.gui_get_focus_owner() != focus_before, "Křížek dolů přepne na ovladač a posune výběr v menu")
	current_scene.btn_settings.grab_focus()
	await _tap(JOY_BUTTON_A)
	_ok(current_scene._settings_page.visible, "A potvrdí (otevře nastavení)")
	await _tap(JOY_BUTTON_B)
	_ok(current_scene._main_page.visible and not current_scene._settings_page.visible, "B se vrátí zpět")

	# --- Pohyb ---
	await _load(CHAPTER)
	player = current_scene.get_node("Player")
	for n in current_scene.find_children("*", "Area2D", true, false):
		if n.get_script() and n.get_script().resource_path.ends_with("event_trigger.gd"):
			n.queue_free() # texty by hráče při zkoušce pohybu zastavily
	for id in ["wrench", "gravity_coil"]:
		if not player.grid_inventory.has_item(id):
			player.grid_inventory.add_item_auto(load("res://mechanics/item_data.gd").create(id))
		player.is_item_ready(id)
	await _phys(30)
	dm.close_dialogue() # hlášení u vstupu do kapitoly
	await _phys(30)
	var x0: float = player.global_position.x
	_axis(JOY_AXIS_LEFT_X, 0.6)
	await _phys(20)
	_ok(player.global_position.x > x0 + 10.0 and is_equal_approx(player.velocity.x, player.SPEED), "Napůl vychýlená páčka běží plnou rychlostí (%.0f)" % player.velocity.x)
	_axis(JOY_AXIS_LEFT_X, 0.0)
	await _phys(20)
	_btn(JOY_BUTTON_A, true)
	await _phys(3)
	_ok(player.velocity.y < 0.0, "A skáče")
	_axis(JOY_AXIS_LEFT_X, 1.0)
	await _phys(2)
	_btn(JOY_BUTTON_X, true)
	await _phys(2)
	_ok(player.is_dashing and is_zero_approx(player.velocity.y) and player.velocity.x > 0.0, "X + páčka vpravo: rovný dash, držené A ho nezvedne (%s)" % player.velocity)
	_btn(JOY_BUTTON_X, false)
	_btn(JOY_BUTTON_A, false)
	_axis(JOY_AXIS_LEFT_X, 0.0)
	await _phys(60)
	player.dash_cooldown = 0.0 # cívka se jinak nabíjí 5 s
	_axis(JOY_AXIS_LEFT_Y, -1.0)
	await _tap(JOY_BUTTON_X, 2)
	_ok(player.velocity.y < 0.0, "Páčka nahoru + X: dash nahoru (%s)" % player.velocity)
	_axis(JOY_AXIS_LEFT_Y, 0.0)
	await _phys(60)

	# --- Míření a útoky ---
	_axis(JOY_AXIS_RIGHT_X, -0.6)
	_axis(JOY_AXIS_RIGHT_Y, -0.6)
	await _phys(2)
	var aim: Vector2 = player.aim_point() - player.global_position
	_ok(aim.normalized().distance_to(Vector2(-1, -1).normalized()) < 0.05, "Pravá páčka míří šikmo vlevo nahoru (%s)" % aim)
	_axis(JOY_AXIS_RIGHT_X, 0.0)
	_axis(JOY_AXIS_RIGHT_Y, 0.0)
	var slot: int = player.active_slot
	await _tap(JOY_BUTTON_LEFT_SHOULDER)
	_ok(player.active_slot != slot, "LB přepne slot")
	if player.active_item_id() != "wrench":
		await _tap(JOY_BUTTON_LEFT_SHOULDER)
	player.melee_cooldown = 0.0
	_axis(JOY_AXIS_TRIGGER_RIGHT, 0.7)
	await _phys(2)
	_ok(player.active_item_id() == "wrench" and player.melee_cooldown > 0.0, "RT použije hasák ze slotu")
	player.melee_cooldown = 0.0
	_axis(JOY_AXIS_TRIGGER_RIGHT, 1.0)
	await _phys(2)
	_ok(player.melee_cooldown <= 0.0, "Domáčknutí RT neudeří podruhé")
	_axis(JOY_AXIS_TRIGGER_RIGHT, 0.0)
	await _phys(2)
	await _tap(JOY_BUTTON_B, 2)
	_ok(player.melee_cooldown > 0.0, "B udeří hasákem")

	# --- Lékárnička ---
	player.grid_inventory.add_item_auto(load("res://mechanics/item_data.gd").create("health_pack"))
	player.health = 20
	await _tap(JOY_BUTTON_DPAD_UP)
	_ok(player.health > 20, "Křížek nahoru použije lékárničku")

	# --- Dialog: A posouvá stránky a hráč po něm nevyskočí ---
	await _phys(30)
	dm.start_dialogue("Test", "", ["Jedna [E]", "Dvě"])
	_ok(dm.dialogue_box.text_label.text == "Jedna [Y]", "Text dialogu ukazuje tlačítko ovladače")
	for i in 6:
		if dm.is_active:
			await _tap(JOY_BUTTON_A)
	_ok(not dm.is_active, "A dočte dialog")
	_ok(player.is_on_floor(), "Hráč po zavření dialogu nevyskočil")

	# --- Batoh a kurzor ---
	await _tap(JOY_BUTTON_BACK)
	await _phys(3)
	_ok(player.backpack_window.visible and pad.cursor_on() and pad.cursor.visible, "View otevře batoh s kurzorem")
	x0 = player.global_position.x
	var c0: Vector2 = pad.cursor.position
	_axis(JOY_AXIS_LEFT_X, 1.0)
	await _phys(15)
	_axis(JOY_AXIS_LEFT_X, 0.0)
	await _phys(2)
	_ok(pad.cursor.position.x > c0.x + 5.0 and absf(player.global_position.x - x0) < 2.0, "Páčka hýbe kurzorem, hráč stojí")
	var view = player.backpack_window.grid_view
	while not player.grid_inventory.items.is_empty():
		player.grid_inventory.remove_item(player.grid_inventory.items[0])
	player.grid_inventory.add_item(load("res://mechanics/item_data.gd").create("health_pack"), 0, 0)
	pad.cursor.position = view.get_global_transform_with_canvas() * Vector2(view.cell_size * 0.5, view.cell_size * 0.5)
	await _tap(JOY_BUTTON_A)
	_ok(view.held_item_data != null, "A vezme předmět do ruky")
	pad.cursor.position = view.get_global_transform_with_canvas() * Vector2(view.cell_size * 2.5, view.cell_size * 1.5)
	await _tap(JOY_BUTTON_A)
	_ok(view.held_item_data == null and not player.grid_inventory.get_item_at(2, 1).is_empty(), "A ho položí jinam")
	await create_timer(0.5).timeout # ať další stisk není dvojklik s položením
	player.health = 20
	await _tap(JOY_BUTTON_A)
	await _tap(JOY_BUTTON_A)
	_ok(player.health == 60 and view.held_item_data == null and not player.grid_inventory.has_item("health_pack"), "Dvakrát A použije lékárničku z batohu")
	await _tap(JOY_BUTTON_B)
	_ok(not player.backpack_window.visible and not paused, "B batoh zavře, pauza se neotevře")
	_ok(player.is_on_floor(), "Klikání v batohu neskáče")

	# --- Truhla a postava ---
	var chest = get_nodes_in_group("chests")[0]
	chest.player_in_range = player
	await _tap(JOY_BUTTON_Y)
	_ok(chest.is_window_active, "Y otevře truhlu")
	await _tap(JOY_BUTTON_B)
	_ok(not chest.is_window_active, "B truhlu zavře")
	chest.player_in_range = null
	var npc = null
	for n in current_scene.find_children("*", "CharacterBody2D", true, false):
		if "dialogue_pages" in n and not n.is_in_group("shopkeepers") and not n.dialogue_pages.is_empty():
			npc = n
			break
	current_scene.teleport_to(npc.get_parent().room_id) # postavy v jiných místnostech spí
	await _phys(4)
	dm.close_dialogue()
	npc.is_player_nearby = true
	await _tap(JOY_BUTTON_Y)
	_ok(dm.is_active, "Y osloví postavu")
	dm.close_dialogue()
	npc.is_player_nearby = false

	# --- Hák (RB) a držení zdi (LT) ---
	var global = root.get_node("Global")
	var settings_backup := _read(global.SETTINGS_PATH)
	if global.grab_mode != global.GRAB_BUTTON:
		global.grab_mode = global.GRAB_BUTTON
	current_scene.teleport_to("c1_b01")
	await _phys(30)
	dm.close_dialogue()
	await _phys(10)
	if not player.grid_inventory.has_item("grapple_hook"):
		player.grid_inventory.add_item_auto(load("res://mechanics/item_data.gd").create("grapple_hook"))
	player.grid_inventory.unequip_item(player.grid_inventory.slot_of("gravity_coil")) # sloty jsou jen dva
	_ok(player.is_item_ready("grapple_hook"), "Hák je připravený")
	var anchor = load("res://mechanics/grapple_point.tscn").instantiate()
	current_scene.add_child(anchor)
	anchor.global_position = player.global_position + Vector2(0, -60)
	_axis(JOY_AXIS_RIGHT_Y, -1.0)
	await _phys(2)
	_btn(JOY_BUTTON_RIGHT_SHOULDER, true)
	await _phys(2)
	_ok(player.is_grappling, "Pravá páčka nahoru + RB: hák se chytí kotvy")
	_btn(JOY_BUTTON_RIGHT_SHOULDER, false)
	_axis(JOY_AXIS_RIGHT_Y, 0.0)
	player.release_grapple()
	anchor.queue_free()
	await _phys(60)
	var wall := StaticBody2D.new()
	var wall_shape := CollisionShape2D.new()
	wall_shape.shape = RectangleShape2D.new()
	wall_shape.shape.size = Vector2(16, 120)
	wall.add_child(wall_shape)
	current_scene.add_child(wall)
	wall.global_position = player.global_position + Vector2(16, -50)
	await _phys(2)
	player.global_position.y -= 40.0
	player.velocity = Vector2.ZERO
	_axis(JOY_AXIS_LEFT_X, 1.0)
	_axis(JOY_AXIS_TRIGGER_LEFT, 1.0)
	await _phys(8)
	var y0: float = player.global_position.y
	await _phys(10)
	_ok(player.is_grabbing_wall and absf(player.global_position.y - y0) < 1.0, "LT drží zeď")
	_axis(JOY_AXIS_LEFT_Y, -1.0)
	await _phys(10)
	_ok(player.global_position.y < y0 - 3.0, "LT + páčka nahoru leze")
	_axis(JOY_AXIS_LEFT_Y, 0.0)
	_axis(JOY_AXIS_TRIGGER_LEFT, 0.0)
	await _phys(3)
	_ok(not player.is_grabbing_wall, "Puštěné LT zeď pustí")
	_axis(JOY_AXIS_LEFT_X, 0.0)
	wall.queue_free()
	await _phys(40)
	_restore(global.SETTINGS_PATH, settings_backup)

	# --- Krám ---
	var kvido = current_scene.find_children("*", "Shopkeeper", true, false)[0]
	kvido.is_player_nearby = true
	kvido.nearby_player = player
	sm.reward(20)
	await _tap(JOY_BUTTON_Y)
	for i in 20:
		if dm.is_active:
			await _tap(JOY_BUTTON_A)
	_ok(kvido.window != null and paused, "Y osloví Kvida, A dočte a otevře se krám")
	if kvido.window:
		var wallet: int = sm.wallet()
		await _tap(JOY_BUTTON_DPAD_DOWN)
		_ok(root.gui_get_focus_owner() == kvido.window._rows[1], "Křížek vybírá zboží")
		await _tap(JOY_BUTTON_A)
		_ok(sm.wallet() < wallet, "A koupí")
		await _tap(JOY_BUTTON_B)
		_ok(kvido.window == null and not paused and player.is_on_floor(), "B krám zavře, pauza se neotevře")
	kvido.is_player_nearby = false

	# --- Pauza ---
	await _tap(JOY_BUTTON_START)
	_ok(paused, "Start otevře pauzu")
	var in_pause = root.gui_get_focus_owner()
	await _tap(JOY_BUTTON_DPAD_DOWN)
	_ok(in_pause != null and root.gui_get_focus_owner() != in_pause, "Křížek vybírá v pauze")
	in_pause.grab_focus()
	await _tap(JOY_BUTTON_A)
	_ok(not paused, "A na Pokračovat pauzu zavře")

	# --- PlayStation: stejná místa, jiné názvy ---
	_ok(pad.is_sony("030000004c050000e60c000000000000", "Wireless Controller") and pad.is_sony("", "PS4 Controller"), "Pozná ovladač PlayStation")
	_ok(not pad.is_sony("030000005e040000130b000000000000", "Xbox Series X Controller") and not pad.is_sony("", ""), "Xbox není PlayStation")
	pad._set_active(true, true)
	_ok(player.inventory_ui.hint_label.text.begins_with("L1: slot | R2"), "HUD se přepíše na názvy PlayStation")
	_ok(pad.text("A teď [X] Mluvit, [Mezerník]") == "A teď [△] Mluvit, [□]", "Text má značky PlayStation, spojka A zůstane")
	_ok(root.get_node("Global").grab_mode_label().contains("L2") or root.get_node("Global").grab_mode_label().contains("Automaticky"), "Lezení ukazuje L2")
	await _tap(JOY_BUTTON_LEFT_SHOULDER)
	_ok(player.inventory_ui.hint_label.text.begins_with("LB"), "Jiný ovladač vrátí názvy Xbox")

	# --- Zpět na klávesnici ---
	_ok(player.inventory_ui.hint_label.text.begins_with("LB"), "Nápověda v HUD ukazuje ovladač")
	var key := InputEventKey.new()
	key.keycode = KEY_SHIFT
	key.pressed = true
	Input.parse_input_event(key)
	await _phys(2)
	_ok(not pad.active and player.inventory_ui.hint_label.text.begins_with("[1-2]"), "Klávesa vrátí texty klávesnice")
	_ok(pad.text("[X] Mluvit") == "[X] Mluvit", "Bez ovladače se texty nemění")

	_restore(sm.SAVE_PATH, save_backup)
	_restore(sm.PROGRESS_PATH, progress_backup)
	print("FAILS: ", fails)
	quit(1 if fails else 0)
