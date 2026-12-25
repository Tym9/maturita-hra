extends SceneTree

## Velké krystaly: v každé kapitole c1–c7 bot vejde falešnou zdí do tajné místnosti, sebere krystal a přečte vzkaz od Nely;
## krystal se zapíše zvlášť a běžné počítadlo se nezmění. Časované pasti (lisy v c3, vítr v c4), které level_check.py
## ignoruje, bot projede s různým zpožděním: aspoň jedno musí vyjít.
## Spuštění: godot --headless --path . -s res://test/test_big_crystals.gd

## [hostitel, start v dlaždicích hostitele (x, výška podlahy), směr]
const ENTRIES := {
	1: ["c1_b06", Vector2(18, 1), 1], 2: ["c2_c05", Vector2(16, 1), 1], 3: ["c3_c03", Vector2(18, 1), 1], 4: ["c4_c06", Vector2(14, 5), 1],
	5: ["c5_b01", Vector2(38, 4), 1], 6: ["c6_c02", Vector2(2, 6), -1], 7: ["c7_b01", Vector2(37, 6), 1],
}
var fails := 0
var chapter
var player
var dialogue
var saves
var died := false

func _init():
	_run.call_deferred()

func _ok(cond: bool, msg: String):
	if cond:
		print("[PASS] ", msg)
	else:
		fails += 1
		printerr("[FAIL] ", msg)

func _phys(n: int):
	for i in n:
		await physics_frame

func _release():
	for a in ["move_right", "move_left", "jump"]:
		Input.action_release(a)

## Hráč do místnosti na dlaždici (x, výška podlahy).
func _put(room_id: String, tile: Vector2):
	_release()
	chapter.teleport_to(room_id)
	await _phys(3)
	dialogue.close_dialogue()
	var room = chapter.current
	var rows: int = room.screens.y * 11
	player.global_position = room.global_position + Vector2(tile.x * 16.0 + 8.0, (rows - tile.y) * 16.0 - 9.0)
	player.velocity = Vector2.ZERO
	player.health = player.max_health
	died = false

## Běh jedním směrem, dokud hráč nedojde na dlaždici `to`; `jumps` = [x v dlaždicích, délka stisku ve snímcích].
func _dash_run(dir: int, to: float, jumps := []) -> bool:
	var act := "move_right" if dir > 0 else "move_left"
	Input.action_press(act)
	var hold := 0
	var next := 0
	for i in 420:
		await physics_frame
		hold -= 1
		if hold == 0:
			Input.action_release("jump")
		if died or player.is_dying or player.health < player.max_health:
			break
		var x: float = (player.global_position.x - chapter.current.global_position.x) / 16.0
		if next < jumps.size() and x >= jumps[next][0] and player.is_on_floor():
			Input.action_press("jump")
			hold = jumps[next][1]
			next += 1
		if (x - to) * dir >= 0.0 and player.is_on_floor():
			_release()
			return true
	if OS.has_environment("TRACE"): print("  stop ", ((player.global_position - chapter.current.global_position) / 16.0).snapped(Vector2(0.1, 0.1)), " died=", died, " hp=", player.health)
	_release()
	return false

func _any_delay(room_id: String, from: Vector2, dir: int, to: float, jumps := []) -> int:
	var good := 0
	for d in range(0, 200, 20):
		await _put(room_id, from)
		await _phys(1 + d)
		if player.is_dying or died:
			continue
		good += int(await _dash_run(dir, to, jumps))
		await _phys(5)
	return good

func _run():
	Engine.time_scale = 4.0 # čtyřikrát rychleji, krok fyziky zůstává 1/60 s
	Engine.physics_ticks_per_second = 240
	await process_frame
	dialogue = root.get_node("DialogueManager")
	saves = root.get_node("SaveManager")
	var backup: Dictionary = saves.progress.duplicate(true)
	var save_backup := FileAccess.get_file_as_string("user://save.json")
	var settings = root.get_node("Global")
	var grab: int = settings.grab_mode
	settings.grab_mode = settings.GRAB_BUTTON # s automatickým lezením by se bot chytal zdí
	saves.progress = {"crystals": {}, "grand": {}, "flags": {}, "wallet": {}}
	for n in ENTRIES:
		var e: Array = ENTRIES[n]
		change_scene_to_file("res://levels/c%d/chapter%d.tscn" % [n, n])
		await _phys(10)
		chapter = current_scene
		player = chapter.get_node("Player")
		player.player_died.connect(func(): died = true)
		var secret: String = e[0] + "h"
		await _put(e[0], e[1])
		Input.action_press("move_right" if e[2] > 0 else "move_left")
		for i in 200:
			await physics_frame
			if chapter.current.room_id == secret:
				break
		_ok(chapter.current.room_id == secret and not died, "c%d: falešná zeď v %s vede do %s" % [n, e[0], secret])
		_release()
		await _phys(40)
		_ok(not died and player.is_on_floor() and player.health == player.max_health, "c%d: za zdí hráč bezpečně stojí" % n)
		await _phys(150)
		_ok(player.health == player.max_health, "c%d: u vchodu na hráče nic nestřílí" % n)

		var big: Array = chapter.find_children("*", "Area2D", true, false).filter(func(c): return "variant" in c and "message" in c and c.variant == 3)
		_ok(big.size() == 1 and big[0].message.size() == 2, "c%d: jeden velký krystal se vzkazem" % n)
		var normal: int = saves.progress.crystals.size()
		chapter.teleport_to(secret)
		await _phys(3)
		big[0].start_follow(player) # cestu ke krystalu ověřuje level_check.py
		for i in 120:
			await physics_frame
			if dialogue.is_active:
				break
		_ok(dialogue.is_active and dialogue.dialogue_box.name_label.text.begins_with("Nela"), "c%d: po sebrání mluví Nela" % n)
		dialogue.close_dialogue()
		_ok(saves.progress.grand.has(big[0].id) and saves.progress.grand.size() == n and saves.progress.crystals.size() == normal, "c%d: zapsaný zvlášť (%s)" % [n, big[0].id])
		if n == 3:
			var low := await _any_delay(secret, Vector2(3, 1), 1, 16.0)
			_ok(low > 0, "c3: spodní lisy jdou proběhnout (%d z 10 časů)" % low)
			var top := await _any_delay(secret, Vector2(16, 7), -1, 5.5)
			_ok(top > 0, "c3: horní lisy jdou proběhnout (%d z 10 časů)" % top)
		elif n == 4:
			var calm := await _any_delay(secret, Vector2(2, 5), 1, 17.0, [[8.8, 1], [12.3, 14]])
			_ok(calm > 0 and calm < 10, "c4: rošty jdou přejít v bezvětří, ne kdykoli (%d z 10 časů)" % calm)
	_ok(saves.wallet() == 7 * saves.GRAND_VALUE + saves.progress.crystals.size() and saves.progress.grand.size() == saves.GRAND_TOTAL, "Sedm velkých krystalů = %d k utracení" % saves.wallet())
	settings.grab_mode = grab
	saves.progress = backup
	saves._save_progress()
	if not save_backup.is_empty():
		FileAccess.open("user://save.json", FileAccess.WRITE).store_string(save_backup)
	print("FAILS: ", fails)
	quit(1 if fails else 0)
