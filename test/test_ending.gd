extends SceneTree

## Konec hry: po smrti Správce se objeví ventil, bez něj hra nekončí; [X] ho otočí -> epilog -> titulky -> tabulka.
## Taky hlídá, že v kapitolách nezůstalo staré jméno hrdiny a že Kvidova zrada je na hlavní cestě.
## Spuštění: godot --headless --path . -s res://test/test_ending.gd

const EPILOGUE := "res://ui/epilogue.tscn"
const SUMMARY := "res://ui/grand_summary_screen.tscn"
var _save_backup := FileAccess.get_file_as_string("user://save.json")
var fails := 0

func _finalize():
	if not _save_backup.is_empty():
		FileAccess.open("user://save.json", FileAccess.WRITE).store_string(_save_backup)

func _init():
	_run.call_deferred()

func _ok(cond: bool, msg: String):
	if cond:
		print("[PASS] ", msg)
	else:
		fails += 1
		printerr("[FAIL] ", msg)

func _key(code: Key):
	for down in [true, false]:
		var e := InputEventKey.new()
		e.keycode = code
		e.pressed = down
		Input.parse_input_event(e)
		await process_frame

func _path() -> String:
	return current_scene.scene_file_path if current_scene else ""

func _wait_scene(path: String, limit: int) -> bool:
	for i in limit:
		if _path() == path:
			return true
		await process_frame
	return false

## Porazí bosse a vrátí ventil.
func _beat_boss():
	change_scene_to_file("res://boss_room.tscn")
	await _wait_scene("res://boss_room.tscn", 60)
	for i in 5:
		await physics_frame
	var room = current_scene.get_node("c7_boss")
	room.get_node("Warden")._die()
	for i in 200:
		await physics_frame
		for c in room.get_children():
			if c.has_signal("turned"):
				return c
	return null

func _run():
	await process_frame
	var dialogue = root.get_node("DialogueManager")
	var old_name := 0
	for ch in range(1, 8):
		for f in DirAccess.get_files_at("res://levels/c%d" % ch):
			old_name += int("Matěj" in FileAccess.get_file_as_string("res://levels/c%d/%s" % [ch, f]))
	_ok(old_name == 0, "V kapitolách nikdo neříká Matěj")
	_ok("KVIDO, OBCHOD" in FileAccess.get_file_as_string("res://levels/c7/c7_c07.tscn") and "klíč od ventilu" in FileAccess.get_file_as_string("res://levels/c7/c7_d01.tscn"), "Kniha je v c7_c07 a přiznání v c7_d01")

	# Následky: pilulky a zabité stráže mění epilog a Kvidovy ceny
	var global = root.get_node("Global")
	var epilogue = load("res://ui/epilogue.gd")
	var shop = load("res://ui/shop_window.gd")
	var seen := []
	for state in [[0, 8], [3, 50], [12, 90]]:
		global.pill_count = state[0]
		global.kill_count = state[1]
		seen.append([epilogue.consequences().size(), epilogue.scenes().size(), shop.price_of("stim_pill"), shop.price_of("health_pack")])
	_ok(seen == [[2, 5, 4, 3], [0, 5, 4, 3], [2, 5, 5, 3]], "Čistý i závislý hráč slyší v epilogu věty navíc, stálý zákazník platí za pilulku víc %s" % [seen])
	global.load_stats({"pills": 7})
	_ok(global.pill_count == 7 and global.stats_to_save().pills == 7, "Počet pilulek přežije uložení")
	global.reset_all_stats()
	_ok(global.pill_count == 0, "Nová hra začíná s nulou pilulek")

	var valve = await _beat_boss()
	_ok(valve != null and _path() == "res://boss_room.tscn", "Po Správci se objeví ventil a hra čeká")
	var player = current_scene.get_node("Player")
	player.global_position = valve.global_position + Vector2(-90, -9)
	await process_frame
	await _key(KEY_X)
	_ok(not valve.turning, "Zdálky ventil otočit nejde")
	player.global_position = valve.global_position + Vector2(-12, -9)
	await process_frame
	await _key(KEY_X)
	_ok(valve.turning, "[X] u ventilu ho otočí")
	_ok(await _wait_scene(EPILOGUE, 600), "Ventil vede do epilogu")

	var speakers := []
	Engine.time_scale = 4.0
	for i in 6000:
		if _path() != EPILOGUE:
			break
		if dialogue.is_active:
			var who: String = dialogue.dialogue_box.name_label.text
			if speakers.is_empty() or speakers.back() != who:
				speakers.append(who)
			await _key(KEY_X)
		await process_frame
	Engine.time_scale = 1.0
	# "Brann" = věta navíc za málo zabitých stráží (v testu jen Správce)
	_ok(speakers == ["Reaktor", "Rusty", "Nela", "Tobi", "Elda", "Mira", "Otis", "Brann", "Hron", "Kvido"], "Epilog odehraje všechny obrazy %s" % [speakers])
	_ok(await _wait_scene(SUMMARY, 60), "Po titulcích přijde závěrečná tabulka")
	var stages: Array = root.get_node("Global").completed_stages
	_ok(stages.any(func(s): return s.stage_index == 8), "Sál reaktoru je v tabulce")

	change_scene_to_file(EPILOGUE)
	await _wait_scene(EPILOGUE, 60)
	for i in 60:
		await process_frame
	await _key(KEY_ESCAPE)
	_ok(await _wait_scene(SUMMARY, 60) and not dialogue.is_active, "Esc epilog přeskočí a dialog zavře")
	# Se všemi velkými krystaly je na konci epilogu scéna navíc
	var saves = root.get_node("SaveManager")
	var grand: Dictionary = saves.progress.grand
	saves.progress.grand = {}
	for i in saves.GRAND_TOTAL:
		saves.progress.grand[str(i)] = true
	change_scene_to_file(EPILOGUE)
	await _wait_scene(EPILOGUE, 60)
	Engine.time_scale = 4.0
	var last := []
	for i in 6000:
		if _path() != EPILOGUE:
			break
		if dialogue.is_active:
			var who: String = dialogue.dialogue_box.name_label.text
			if last.is_empty() or last.back() != who:
				last.append(who)
			await _key(KEY_X)
		await process_frame
	Engine.time_scale = 1.0
	saves.progress.grand = grand
	_ok(last.slice(-3) == ["Kvido", "Nela", "Krystaly"], "Sedm velkých krystalů přidá scénu s Nelou %s" % [last])
	print("Výsledek: %d chyb" % fails)
	quit(1 if fails else 0)
