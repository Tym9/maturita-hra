extends SceneTree

## Rozcestí c6_c07 (PLAN_EXTRAS §7): dvě závory, každou otevře páka na konci jedné větve. Bot projde všechny přechody,
## obě hákové cesty nahoru, šikmý vozík i výtahový vozík; stav přežije nové načtení kapitoly.
## Průchodnost samotných místností hlídá tools/level_check.py. Spuštění: godot --headless --fixed-fps 60 -s res://test/test_hub_c6.gd

var _save := FileAccess.get_file_as_string("user://save.json")
var _progress := FileAccess.get_file_as_string("user://progress.json")
var fails := 0
var deaths := 0
var ch
var player

func _finalize():
	for f in [["user://save.json", _save], ["user://progress.json", _progress]]:
		if not f[1].is_empty():
			FileAccess.open(f[0], FileAccess.WRITE).store_string(f[1])
		elif FileAccess.file_exists(f[0]):
			DirAccess.remove_absolute(f[0])

func _init():
	_run.call_deferred()

func _ok(cond: bool, msg: String):
	fails += 0 if cond else 1
	print("[%s] %s" % ["PASS" if cond else "FAIL", msg])

func _wait(n: int):
	for i in n:
		await physics_frame
		var dm = root.get_node("DialogueManager")
		if dm.is_active:
			dm.close_dialogue()

func _load():
	change_scene_to_file("res://levels/c6/chapter6.tscn")
	await _wait(20)
	ch = current_scene
	player = ch.get_node("Player")
	player.player_died.connect(func(): deaths += 1)
	player.grid_inventory.equip_item(load("res://mechanics/item_data.gd").create("grapple_hook"), 0)
	for d in ch.find_children("*", "CharacterBody2D", true, false): # tady se zkouší cesta, ne boj
		if d != player:
			d.queue_free()

func _pos() -> Vector2:
	return player.global_position - ch.current.global_position

## Postaví hráče do buňky (sloupec, výška podlahy jako v LEVEL_c6.md).
func _put(room: String, col: float, h: int):
	_release()
	ch.teleport_to(room)
	await _wait(20)
	var rows := int((ch.current.bounds().size.y - 4.0) / 16.0)
	player.health = player.max_health
	player.velocity = Vector2.ZERO
	player.global_position = ch.current.global_position + Vector2(col * 16 + 8, (rows - 1 - h) * 16 + 7)
	deaths = 0

func _release():
	for a in ["move_left", "move_right", "jump", "grapple"]:
		Input.action_release(a)

func _steer(col: float):
	var d := col * 16.0 + 8.0 - _pos().x
	Input.action_release("move_right" if d < 0.0 else "move_left")
	if absf(d) > 4.0:
		Input.action_press("move_left" if d < 0.0 else "move_right")
	else:
		_release()

## Řídí ke sloupci, dokud hráč nestojí v dané místnosti; ve vzduchu umí jeden dvojskok, když padá.
func _land(room: String, col: float, what: String, air_jump := false, frames := 300):
	for i in frames:
		var here: bool = ch.current.room_id == room and not ch.transitioning
		if here and i > 8 and player.is_on_floor() and absf(col * 16.0 + 8.0 - _pos().x) < 12.0:
			break
		if here:
			_steer(col)
			if air_jump and player.velocity.y > 20.0 and not player.is_on_floor():
				air_jump = false
				Input.action_release("jump")
				await _wait(1)
				Input.action_press("jump")
		await _wait(1)
	_release()
	await _wait(25)
	_ok(ch.current.room_id == room and deaths == 0 and player.is_on_floor(), "%s (%s %s, smrti %d)" % [what, ch.current.room_id, _pos().round(), deaths])

func _hook(i: int):
	Input.action_release("jump")
	player.fire_hook(ch.current.find_children("Anchor*", "", false, false)[i].global_position)
	Input.action_press("grapple") # navíjí
	for k in 40:
		if not player.is_grappling or player.global_position.distance_to(player.grapple_point_pos) < 28.0:
			break
		await _wait(1)
	Input.action_release("grapple")

func _gates_open() -> Array:
	return ch._find("c6_c07").find_children("FlagGate*", "", false, false).map(func(g): return g.is_open())

func _run():
	await process_frame
	root.get_node("SaveManager").reset_progress()
	await _load()
	await _put("c6_c07", 30, 2)
	_ok(_gates_open() == [false, false], "obě závory jsou zavřené")
	Input.action_press("move_right")
	await _wait(60)
	_ok(_pos().x < 33 * 16, "zavřenou závorou se neprojde")

	# dolů: sklad náloží
	await _put("c6_c07", 12, 6)
	await _land("c6_c07e", 12, "dírou do skladu náloží")
	await _put("c6_c07e", 18, 2)
	Input.action_press("move_right")
	await _land("c6_c07f", 2, "ze skladu k vozíku")
	await _put("c6_c07f", 4, 2)
	Input.action_press("move_right")
	await _wait(22)
	_release()
	for i in 200: # na vozíku jen stojí, až ve vzduchu za ním řídí
		if _pos().x > 330.0:
			break
		await _wait(1)
	await _land("c6_c07f", 26, "šikmý vozík vyhodí stojícího hráče na plošinu")
	await _put("c6_c07f", 27, 6)
	await _hook(0)
	Input.action_press("jump")
	await _land("c6_c07g", 33, "hákem nahoru ke střelmistrovi", true)
	await _put("c6_c07", 25, 5)
	await _wait(20)
	for i in 240: # spadl do výtahu ze špatné strany: vozík ho vyhodí zpátky
		if ch.current.room_id == "c6_c07" and i > 30:
			break
		await _wait(1)
	await _land("c6_c07", 21, "kdo spadne do výtahu, toho vozík vrátí do rozcestí", true)
	await _put("c6_c07g", 14, 2)
	var door = ch.current.find_children("FlagGate*", "", false, false)[0]
	_ok(not door.is_open(), "dveře u páky zavřené")
	Input.action_press("move_left")
	await _wait(25)
	_ok(door.is_open(), "páka otevře dveře k výtahu")
	for i in 240:
		if _pos().x < 90.0 or ch.current.room_id == "c6_c07":
			break
		await _wait(1)
	_release()
	for i in 240:
		if ch.current.room_id == "c6_c07":
			break
		_steer(4)
		await _wait(1)
	await _land("c6_c07", 28, "výtahem zpátky do rozcestí", true)
	await _wait(60)
	_ok(_gates_open() == [false, true], "otevřená je jen závora střelmistra")

	# nahoru: zvonice
	await _put("c6_c07", 37, 13)
	Input.action_press("move_right")
	await _land("c6_c07b", 2, "do těžní věže")
	await _put("c6_c07b", 7, 13)
	Input.action_press("jump")
	await _wait(12)
	await _hook(0)
	Input.action_press("jump")
	await _land("c6_c07c", 33, "hákem na chodbu sboru", true)
	await _put("c6_c07c", 2, 6)
	Input.action_press("move_left")
	await _land("c6_c07d", 17, "z chodby do zvonice")
	await _put("c6_c07d", 11, 2)
	var trap = ch.current.find_children("FlagGate*", "", false, false)[0]
	_ok(not trap.is_open(), "poklop zavřený")
	Input.action_press("move_left")
	await _wait(25)
	_ok(trap.is_open(), "páka otevře poklop")
	for i in 120:
		if ch.current.room_id == "c6_c07":
			break
		_steer(5)
		await _wait(1)
	await _land("c6_c07", 5, "poklopem dolů do rozcestí")
	await _wait(60)
	_ok(_gates_open() == [true, true], "obě závory otevřené")
	await _put("c6_c07", 30, 2)
	Input.action_press("move_right")
	await _land("c6_d01", 3, "závorami do sektoru D")

	await _load()
	_ok(_gates_open() == [true, true], "po novém načtení zůstanou otevřené")
	print("Výsledek: %d chyb" % fails)
	quit(1 if fails else 0)
