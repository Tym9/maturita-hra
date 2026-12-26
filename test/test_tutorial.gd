extends SceneTree

## Prolog (levels/c0): cedule učí všechny základní pohyby na klávesnici i gamepadu a co tools/level_check.py neumí, projde
## hráč sám jen přes vstupy: plazení pod skálou v c0_a06 (cesta dál i ke krystalu)
## a sestup do rokle v c0_a10 až k LevelEnd.
## Spuštění: godot --headless --path . -s res://test/test_tutorial.gd

var _save_backup := FileAccess.get_file_as_string("user://save.json")
var _progress_backup := FileAccess.get_file_as_string("user://progress.json")
var fails := 0
var chapter
var player

func _finalize():
	if _progress_backup.is_empty():
		DirAccess.remove_absolute("user://progress.json")
	else:
		FileAccess.open("user://progress.json", FileAccess.WRITE).store_string(_progress_backup)
	if _save_backup.is_empty():
		DirAccess.remove_absolute("user://save.json")
	else:
		FileAccess.open("user://save.json", FileAccess.WRITE).store_string(_save_backup)

func _init():
	_run.call_deferred()

func _ok(cond: bool, msg: String):
	if cond:
		print("[PASS] ", msg)
	else:
		fails += 1
		printerr("[FAIL] ", msg)

func _hold(actions: Array):
	for a in ["move_left", "move_right", "crouch", "jump"]:
		if a in actions:
			Input.action_press(a)
		else:
			Input.action_release(a)

## Drží vstupy, dokud neplatí podmínka (nejvýš `seconds`); vrací, jestli se splnila.
func _until(actions: Array, seconds: float, done: Callable) -> bool:
	_hold(actions)
	for i in int(seconds * 60):
		await physics_frame
		if done.call():
			_hold([])
			return true
	_hold([])
	return false

func _enter(id: String):
	_hold([])
	chapter.teleport_to(id)
	for i in 20:
		await physics_frame

func _local() -> Vector2:
	return player.global_position - chapter.current.global_position

func _run():
	root.get_node("SaveManager").progress.crystals = {} # jinak by dřív sebraný krystal v místnosti nebyl
	change_scene_to_file("res://levels/c0/chapter0.tscn")
	for i in 10:
		await process_frame
	chapter = current_scene
	player = chapter.get_node("Player")

	var keys := ""
	var pad := ""
	for s in chapter.find_children("Sign*", "Node2D", true, false):
		keys += s.text + "\n"
		pad += s.pad_text + "\n"
	for part in ["A / D", "Drž W", "BODÁKY", "DVOJSKOK", "[Shift]", "ODRAZ OD STĚNY", "Drž S", "MOST", "[E]", "[Tab]", "[Q]"]:
		_ok(part in keys, "cedule na klávesnici učí: %s" % part)
	for part in ["Levá páčka", "[A]", "[LT]", "Páčka dolů", "[Y]", "[View]", "křížek nahoru"]:
		_ok(part in pad, "cedule na gamepadu učí: %s" % part)

	await _enter("c0_a06")
	var stuck: bool = not await _until(["move_right"], 2.0, func(): return _local().x > 7 * 16)
	_ok(stuck, "c0_a06: vestoje se pod skálu nevejde (x %.0f)" % _local().x)
	_ok(await _until(["move_right", "crouch"], 6.0, func(): return _local().x > 13.5 * 16), "c0_a06: plazení pod skálou")
	await _until([], 2.0, func(): return player.is_on_floor() and _local().y > 8 * 16)
	_ok(await _until(["move_left", "crouch"], 8.0, func(): return "c0_a06_0" in player.collected_crystal_ids), "c0_a06: spodní chodbou ke krystalu %s (je na %s, smrti %d)" % [player.collected_crystal_ids, (_local() / 16.0).snapped(Vector2(0.1, 0.1)), root.get_node("Global").death_count])

	await _enter("c0_a10")
	await _until(["move_right"], 4.0, func(): return _local().x > 9.6 * 16)
	await _until([], 6.0, func(): return player.is_on_floor())
	_hold(["move_right"])
	for i in 600:
		await physics_frame
		if current_scene != chapter:
			break
	_hold([])
	_ok(root.get_node("Global").last_stage_result.get("title", "") == "PROLOG: NA POVRCHU", "c0_a10: sestup do rokle končí prologem")
	print("FAILS: ", fails)
	quit(1 if fails else 0)
