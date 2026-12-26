extends SceneTree

## Záznam průchodu pro testery (mechanics/room_log.gd): řádek za místnost, čas, smrti a jejich dlaždice.
## Spuštění: godot --headless --fixed-fps 60 -s res://test/test_room_log.gd

const PATH := "user://prubeh_hry.csv"
var _save := FileAccess.get_file_as_string("user://save.json")
var _log := FileAccess.get_file_as_string(PATH)
var fails := 0

func _init():
	_run.call_deferred()

func _finalize(): # rozehraná hra i záznam hráče zůstanou, jak byly
	if not _save.is_empty():
		FileAccess.open("user://save.json", FileAccess.WRITE).store_string(_save)
	if _log.is_empty():
		DirAccess.remove_absolute(PATH)
	else:
		FileAccess.open(PATH, FileAccess.WRITE).store_string(_log)

func _ok(cond: bool, what: String):
	print("[PASS] " if cond else "[FAIL] ", what)
	fails += 0 if cond else 1

func _wait(n: int):
	for i in n:
		await physics_frame

func _run():
	if FileAccess.file_exists(PATH):
		DirAccess.remove_absolute(PATH)
	change_scene_to_file("res://levels/c1/chapter1.tscn")
	await _wait(20)
	var ch = current_scene
	var player = ch.get_node("Player")
	ch.teleport_to("c1_a03")
	await _wait(60)
	var b: Rect2 = ch.current.bounds()
	player.global_position = b.position + Vector2(5 * 16 + 8, 3 * 16 + 8) # sloupec 5, řádek 7 (11 řádků, odspodu od nuly)
	player.die()
	await _wait(90)
	ch.teleport_to("c1_a05")
	await _wait(30)
	var lines := FileAccess.get_file_as_string(PATH).strip_edges().split("\n")
	_ok(lines[0] == "kdy;mistnost;sekundy;smrti;kde", "hlavička")
	var row := lines[lines.size() - 1].split(";")
	_ok(lines.size() == 3 and row[1] == "c1_a03", "řádek za start a za c1_a03 (%s)" % [lines])
	_ok(float(row[2]) > 2.0 and float(row[2]) < 4.0, "čas v místnosti %s s" % row[2])
	_ok(row[3] == "1" and row[4] == "5:7", "smrt i její místo (%s, %s)" % [row[3], row[4]])
	change_scene_to_file("res://main_menu.tscn")
	await _wait(10)
	lines = FileAccess.get_file_as_string(PATH).strip_edges().split("\n")
	_ok(lines.size() == 4 and lines[3].contains(";c1_a05;"), "odchod ze hry zapíše poslední místnost")
	print("FAILS: ", fails)
	quit(1 if fails else 0)
