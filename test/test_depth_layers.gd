extends SceneTree

## Dvě vrstvy v místnosti (DepthLayer, DepthArch) na místnosti c3_c04b: bot ji projde jen vstupy hráče,
## neaktivní vrstva nemá kolizi a nezabíjí, smrt vrátí vrstvu respawnu.
## Spuštění: godot --headless --fixed-fps 60 --path . -s res://test/test_depth_layers.gd

var _save_backup := FileAccess.get_file_as_string("user://save.json")
var fails := 0
var player
var o := Vector2.ZERO # počátek místnosti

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

func _wait(n: int):
	for i in n:
		await physics_frame

## Drží směr doleva, dokud hráč nedojde na x (nebo nevyprší čas).
func _left_to(x: float):
	Input.action_press("move_left")
	for i in 180:
		if player.global_position.x - o.x <= x:
			break
		await physics_frame
	Input.action_release("move_left")

## Skok doleva, volitelně dvojskok; čeká na dopad.
func _jump_left(double: bool):
	Input.action_press("move_left")
	Input.action_press("jump")
	await _wait(18)
	if double:
		Input.action_release("jump")
		await _wait(1)
		Input.action_press("jump")
	for i in 120:
		await physics_frame
		if player.is_on_floor():
			break
	Input.action_release("jump")
	Input.action_release("move_left")
	await _wait(10)

## Pevná dlaždice v bodě (fyzikální dotaz, ne stav uzlu).
func _solid(pos: Vector2) -> bool:
	var q := PhysicsPointQueryParameters2D.new()
	q.position = pos
	q.collision_mask = 1
	q.exclude = [player.get_rid()]
	return not player.get_world_2d().direct_space_state.intersect_point(q).is_empty()

func _run():
	change_scene_to_file("res://levels/c3/chapter3.tscn")
	await _wait(20)
	player = current_scene.get_node("Player")
	current_scene.teleport_to("c3_c04b")
	o = current_scene.current.global_position
	await _wait(20)
	var room = current_scene.current
	var front = room.get_node("FrontLayer")
	var back = room.get_node("BackLayer")
	var front_wall := o + Vector2(200, 136)
	var back_step := o + Vector2(184, 120)
	_ok(front.active and not back.active, "start v popředí")
	_ok(_solid(front_wall) and not _solid(back_step), "v popředí platí cihlová zeď, mosazný schod ne")

	# bodáky v neaktivní vrstvě
	var spikes := Area2D.new()
	spikes.set_script(load("res://mechanics/grid_spikes.gd"))
	spikes.position = Vector2(264, 160)
	back.add_child(spikes)
	await _wait(5)
	var died := [0]
	player.player_died.connect(func(): died[0] += 1)
	var home: Vector2 = player.global_position
	await _left_to(274.0)
	await _wait(5)
	_ok(died[0] == 0 and front.active, "bodáky z pozadí v popředí nezabíjí")

	# oblouk: přepne vrstvu; stejné bodáky teď zabíjí a smrt vrátí popředí
	await _left_to(248.0)
	await _wait(5)
	_ok(back.active and not front.active, "první oblouk přepne do pozadí")
	_ok(_solid(back_step) and not _solid(front_wall), "v pozadí platí mosazný schod, cihlová zeď ne")
	await _left_to(236.0) # z oblouku ven, ať se vrstva nepřepne podruhé
	await _wait(15)
	spikes.position.x = player.global_position.x - o.x - 8.0
	await _wait(60)
	_ok(died[0] == 1 and player.global_position.distance_to(home) < 4.0, "bodáky aktivní vrstvy zabíjí")
	_ok(front.active and _solid(front_wall), "smrt vrátí vrstvu respawnu")
	spikes.free()

	# celý průchod
	await _wait(10)
	await _left_to(240.0)
	await _wait(15)
	await _jump_left(false)
	_ok(back.active and absf(player.global_position.y - o.y - 103.0) < 3.0, "skok na mosazný schod (%s)" % player.global_position.round())
	await _jump_left(true)
	_ok(absf(player.global_position.y - o.y - 39.0) < 3.0, "dvojskok ze schodu na římsu (%s)" % player.global_position.round())
	await _left_to(116.0)
	await _wait(5)
	_ok(front.active, "druhý oblouk vrátí popředí")
	await _left_to(104.0)
	await _jump_left(false)
	await _left_to(12.0)
	_ok(current_scene.current.room_id == "c3_c04c" or (player.global_position.x - o.x < 13.0 and player.global_position.y - o.y < 60.0), "východ vlevo (%s)" % player.global_position.round())
	print("Výsledek: %d chyb" % fails)
	quit(1 if fails else 0)
