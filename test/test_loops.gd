extends SceneTree

## Druhé cesty (okruhy) v kapitolách: skutečný hráč opustí novou místnost každým hlavním východem a musí přistát živý
## v cílové místnosti, a z hostitelské místnosti se do nové dostane. Spuštění: godot --headless --fixed-fps 60 -s res://test/test_loops.gd
## Průchodnost samotných místností hlídá tools/level_check.py.

## [z místnosti, do místnosti, sloupec, řádek (jako v LEVEL_cN.md), počáteční rychlost, držený směr; u východu stropem sloupec, kam v cíli doskočit]
const UP := Vector2(0, -300)
const CASES := [
	["c1_b03", "c1_b02b", 4, 10, UP, 1], ["c1_b02b", "c1_b05", 37, 0, Vector2.ZERO, 0], ["c1_c02", "c1_c02b", 8, 10, Vector2(0, -470), 5],
	["c1_c02", "c1_c02c", 12, 1, Vector2.ZERO, 0], ["c1_c02c", "c1_c03", 30, 9, Vector2(0, -470), 16],
	["c2_a02", "c2_a02b", 19, 12, Vector2.ZERO, 1], ["c2_a02b", "c2_a04", 5, 10, UP, 2],
	["c2_a06", "c2_a06b", 18, 16, Vector2.ZERO, 1], ["c2_a06b", "c2_b01", 4, 10, UP, 1],
	["c2_d03", "c2_d03b", 18, 2, Vector2.ZERO, 1], ["c2_d03b", "c2_d04", 15, 9, Vector2(0, -470), 18],
	["c3_a02", "c3_a02b", 18, 1, Vector2.ZERO, 1], ["c3_a02b", "c3_a03", 11, 10, UP, 8],
	["c3_b01", "c3_b01b", 34, 10, UP, 11], ["c3_b01b", "c3_b02", 18, 5, Vector2.ZERO, 1],
	["c4_a02", "c4_a02b", 18, 13, Vector2(120, -200), 1], ["c4_a02b", "c4_a04", 9, 10, UP, 7],
	["c4_b02", "c4_b02b", 18, 2, Vector2.ZERO, 1], ["c4_b02b", "c4_b03", 33, 9, Vector2(0, -470), 35], ["c4_b03", "c4_b02b", 15, 0, Vector2.ZERO, 0],
	["c4_d02", "c4_d02b", 18, 5, Vector2.ZERO, 1], ["c4_d02b", "c4_d03", 14, 10, UP, 16],
	["c5_a02", "c5_a02b", 17, 7, Vector2(150, -200), 1], ["c5_a02b", "c5_a04", 9, 1, Vector2.ZERO, 0],
	["c5_a04", "c5_a04b", 39, 6, Vector2.ZERO, 1], ["c5_b03", "c5_b03b", 34, 9, Vector2(150, -300), 1], ["c6_a02", "c6_a02b", 15, 6, Vector2(150, -300), 1], ["c7_a04", "c7_a04b", 39, 6, Vector2.ZERO, 1],
	["c5_a04b", "c5_a06", 5, 1, Vector2.ZERO, 0], ["c5_b03b", "c5_b05", 16, 1, Vector2.ZERO, 0],
	["c6_a02b", "c6_a04", 4, 1, Vector2.ZERO, 0], ["c6_b03", "c6_b03b", 38, 3, Vector2.ZERO, 1], ["c6_b03b", "c6_b05", 13, 1, Vector2.ZERO, 0],
	["c6_c03", "c6_c03b", 37, 3, Vector2.ZERO, 1], ["c6_c03b", "c6_c05", 17, 1, Vector2.ZERO, 0],
	["c7_a02", "c7_a02b", 18, 3, Vector2.ZERO, 1], ["c7_a02b", "c7_a04", 1, 1, Vector2.ZERO, 0],
	["c7_a04b", "c7_a06", 2, 1, Vector2.ZERO, 0], ["c7_b03", "c7_b03b", 39, 2, Vector2.ZERO, 1], ["c7_b03b", "c7_b05", 18, 1, Vector2.ZERO, 0],
]

var _save := FileAccess.get_file_as_string("user://save.json")
var deaths := 0
var fails := 0

func _init():
	_run.call_deferred()

func _finalize():
	if not _save.is_empty():
		FileAccess.open("user://save.json", FileAccess.WRITE).store_string(_save)

func _run():
	var settings = root.get_node("Global")
	var grab: int = settings.grab_mode
	settings.grab_mode = settings.GRAB_BUTTON # s automatickým lezením by se bot chytal zdí
	var chapter := ""
	for c in CASES:
		var n: String = c[0].substr(1, 1)
		if n != chapter:
			chapter = n
			change_scene_to_file("res://levels/c%s/chapter%s.tscn" % [n, n])
			for i in 10:
				await process_frame
			current_scene.get_node("Player").player_died.connect(func(): deaths += 1)
		await _case(c)
	settings.grab_mode = grab
	print("Výsledek: %d chyb z %d" % [fails, CASES.size()])
	quit(1 if fails else 0)

func _case(c: Array):
	var ch = current_scene
	var player = ch.get_node("Player")
	var talk = root.get_node("DialogueManager")
	ch.teleport_to(c[0])
	for i in 20:
		await physics_frame
	var room = ch.current
	var rows := int((room.bounds().size.y - 4.0) / 16.0)
	deaths = 0
	player.health = player.max_health
	player.global_position = room.global_position + Vector2(c[2] * 16 + 8, (rows - 1 - c[3]) * 16 + 7)
	player.velocity = c[4]
	root.get_node("BeatClock").time = 0.0 # vítr a rytmus vždy od začátku, ať výsledek nezávisí na pořadí případů
	var key := "move_right" if c[5] > 0 else "move_left"
	var up: bool = c[4].y < 0.0 and c[4].x == 0.0 # východ stropem: směr až po přechodu, pak dvojskok nebo šplh po zdi
	if c[5] != 0 and not up:
		Input.action_press(key)
	var landed := false
	for i in 420:
		await physics_frame
		if up and ch.current.room_id == c[1] and not ch.transitioning:
			var dx: float = ch.current.global_position.x + c[5] * 16 + 8 - player.global_position.x
			key = "move_right" if dx > 0.0 else "move_left"
			for k in ["move_left", "move_right"]:
				if k == key and absf(dx) > 5.0 and player.velocity.y > -150.0:
					Input.action_press(k)
				else:
					Input.action_release(k)
			Input.action_press("grab")
			if not player.is_on_wall() and player.velocity.y < -20.0: # na zdi drží skok = šplhá
				Input.action_release("jump")
			elif not Input.is_action_pressed("jump"):
				Input.action_press("jump")
		if talk.is_active:
			talk.close_dialogue()
		if deaths > 0:
			break
		if ch.current.room_id == c[1] and not ch.transitioning and player.is_on_floor():
			landed = true
			break
	for k in ["move_left", "move_right", "grab", "jump"]:
		Input.action_release(k)
	for i in 30: # přistál a nic ho hned nezabije
		await physics_frame
	var ok: bool = landed and deaths == 0 and ch.current.room_id == c[1]
	fails += 0 if ok else 1
	print("[%s] %s -> %s%s" % ["PASS" if ok else "FAIL", c[0], c[1], "" if ok else "  (je v %s, smrti %d, přistál %s, %s)" % [ch.current.room_id, deaths, landed, player.global_position - ch.current.global_position]])
