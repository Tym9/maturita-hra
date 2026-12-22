extends SceneTree

## Důlní vozíky v c6: bot projede c6_a08 a c6_b07 jen vstupy hráče. Kdo na vozíku stojí, dojede v a08 na druhou plošinu;
## v b07 stojícího hráče trefí bodáky pod skálou, skrčený projede a skokem na konci přeletí zbytek jámy.
## Spuštění: godot --headless --path . -s res://test/test_c6_carts.gd

var _save_backup := FileAccess.get_file_as_string("user://save.json")
const IDLE := 0 # MineCart.State.IDLE; jméno třídy by se v -s skriptu zkompilovalo dřív než autoloady
var fails := 0
var chapter
var player
var hurt := false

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

func _release():
	for a in ["move_right", "jump", "crouch"]:
		Input.action_release(a)

func _enter(room_id: String):
	_release()
	chapter.teleport_to(room_id)
	for i in 20:
		await physics_frame
	player.health = player.max_health
	player.invulnerable_timer = 0.0
	hurt = false

## Jízda v b07; vrací true, když hráč přistál na druhé straně bez zásahu.
func _ride_b07(duck: bool, jump: bool) -> bool:
	await _enter("c6_b07")
	var room = chapter.current
	var cart = room.get_node("Cart")
	Input.action_press("move_right")
	for i in 240:
		var x: float = player.global_position.x - room.global_position.x
		if cart.state == IDLE or x < 118.0:
			pass
		elif x > 480.0 and player.is_on_floor():
			break
		elif x < 270.0: # před skálou a pod ní
			Input.action_release("move_right")
			if duck:
				Input.action_press("crouch")
		else:
			Input.action_release("crouch")
			Input.action_press("move_right")
			if jump and cart.travelled > 170.0:
				Input.action_press("jump")
		await physics_frame
		if hurt or player.is_dying or player.health < player.max_health:
			hurt = true
			break
	var landed: bool = not hurt and player.is_on_floor() and player.global_position.x > room.global_position.x + 480.0
	print("  duck=%s jump=%s x=%.0f hurt=%s" % [duck, jump, player.global_position.x - room.global_position.x, hurt])
	_release()
	for i in 60:
		await physics_frame
	return landed

func _run():
	change_scene_to_file("res://levels/c6/chapter6.tscn")
	for i in 10:
		await process_frame
	chapter = current_scene
	player = chapter.get_node("Player")
	player.player_died.connect(func(): hurt = true)
	var dialogue = root.get_node("DialogueManager")

	# a08: dojít na vozík (dva skoky po schodech) a dál jen stát
	await _enter("c6_a08")
	var room = chapter.current
	var cart = room.get_node("Cart")
	Input.action_press("move_right")
	var read := false
	var jumped_at := -99
	for i in 600:
		if dialogue.is_active:
			read = true
			dialogue.close_dialogue()
		if cart.state != IDLE and player.global_position.x > cart.global_position.x - 8.0: # oběma nohama na vozíku
			break
		if player.is_on_wall() and player.is_on_floor() and i - jumped_at > 30:
			jumped_at = i
			Input.action_press("jump")
		elif i - jumped_at == 25:
			Input.action_release("jump")
		await physics_frame
	_release()
	for i in 150:
		await physics_frame
	var x: float = player.global_position.x - room.global_position.x
	_ok(read, "a08: cedule u kolejí se otevřela")
	_ok(not hurt and x > 540.0 and player.is_on_floor(), "a08: kdo na vozíku jen stojí, dojede přes bodáky (x=%.0f)" % x)
	Input.action_press("move_right")
	for i in 120:
		if chapter.current.room_id == "c6_b01":
			break
		await physics_frame
	_ok(chapter.current.room_id == "c6_b01", "a08 vede do b01")

	_ok(not await _ride_b07(false, true) and hurt, "b07: stojícího hráče trefí bodáky pod skálou")
	_ok(await _ride_b07(true, true), "b07: skrčený projede a skokem na konci přeletí jámu")
	Input.action_press("move_right")
	for i in 180:
		if chapter.current.room_id == "c6_c01":
			break
		await physics_frame
	_ok(chapter.current.room_id == "c6_c01", "b07 vede do c01")
	_release()
	print("Výsledek: %d chyb" % fails)
	quit(1 if fails else 0)
