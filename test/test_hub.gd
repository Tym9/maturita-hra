extends SceneTree

## Rozcestí c3_c04 (PLAN_EXTRAS §7): bot projde obě větve jen vstupy hráče (proměnlivé bloky v rytmu, oblouky v letu, lis),
## každá páka otevře svou bránu v rozcestí i dveře zpátky a stav přežije nové načtení kapitoly.
## Spuštění: godot --headless --fixed-fps 60 --path . -s res://test/test_hub.gd [-- --trace]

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
	if cond:
		print("[PASS] ", msg)
	else:
		fails += 1
		printerr("[FAIL] ", msg)
		_release()
		quit(1) # další kroky na tomhle stojí

func _wait(n: int):
	for i in n:
		await physics_frame
		var dm = root.get_node("DialogueManager")
		if dm.is_active:
			dm.close_dialogue()

func _load():
	change_scene_to_file("res://levels/c3/chapter3.tscn")
	await _wait(20)
	ch = current_scene
	player = ch.get_node("Player")
	player.player_died.connect(func(): deaths += 1)

func _rows() -> int:
	return int(ch.current.bounds().size.y / 180.0) * 11

func _x() -> float:
	return player.global_position.x - ch.current.global_position.x

func _release():
	for a in ["move_left", "move_right", "jump"]:
		Input.action_release(a)

func _steer(x: float):
	var d := x - _x()
	Input.action_release("move_right" if d < 0.0 else "move_left")
	if absf(d) > 3.0:
		Input.action_press("move_left" if d < 0.0 else "move_right")
	else:
		Input.action_release("move_left")
		Input.action_release("move_right")

func _walk(col: float, room := ""):
	for i in 300:
		if (room != "" and ch.current.room_id == room) or (room == "" and absf(col * 16.0 + 8.0 - _x()) <= 4.0):
			break
		_steer(col * 16.0 + 8.0)
		await _wait(1)
	_release()

## Rytmický blok aktuální místnosti nejblíž sloupci a výšce.
func _block(col: float, h: int) -> Node:
	var at: Vector2 = ch.current.global_position + Vector2(col * 16.0 + 8.0, (_rows() - 1 - h) * 16.0 + 8.0)
	for b in ch.current.get_children():
		if "set_b" in b and Rect2(b.global_position, Vector2(b.size) * 16.0).has_point(at):
			return b
	return null

func _to_swap(b) -> float:
	var half: float = b.period / 2.0
	return half - fmod(root.get_node("BeatClock").phase(b.period, b.offset), half)

## Skok na sloupec a výšku podlahy h; na rytmický blok skáče těsně před tím, než zpevní.
func _hop(col: float, h: int, what: String):
	await _wait(3) # puštění a stisk skoku v jednom snímku by hra brala jako krátký skok
	var died := deaths
	var room = ch.current
	var b = _block(col, h)
	if b:
		for i in 400:
			if not b.solid and _to_swap(b) < 0.3:
				break
			await _wait(1)
	var top: float = room.global_position.y + (_rows() - 1 - h) * 16.0 - 9.0
	Input.action_press("jump")
	var second := false
	var near := absf(col * 16.0 + 8.0 - _x()) < 56.0
	for i in 150:
		if not near or player.global_position.y < top + 2.0: # římsa hned vedle: nejdřív nahoru, pak nad ni
			_steer(col * 16.0 + 8.0)
		await _wait(1)
		if "--trace" in OS.get_cmdline_user_args() and i % 4 == 0:
			print("  ", i, " ", (player.global_position - room.global_position).round(), " v ", player.velocity.round(), " floor ", player.is_on_floor(), " cíl ", top - room.global_position.y)
		if not second and player.velocity.y > -20.0 and i > 4 and player.global_position.y > top - 14.0:
			second = true
			Input.action_release("jump")
			await _wait(1)
			Input.action_press("jump")
		if (i > 6 and player.is_on_floor()) or ch.current != room or deaths > died:
			break
	_release()
	if what != "":
		_ok(deaths == died and player.is_on_floor() and absf(player.global_position.y - top) < 6.0, "%s: %s (%s)" % [room.room_id, what, (player.global_position - room.global_position).round()])
	if deaths > died:
		await _wait(60)

func _enter(room: String, how: String, land := -1.0):
	for i in 90: # po výskoku otvorem ještě doletět na podlahu vedle něj
		if land < 0.0 or (i > 24 and player.is_on_floor()):
			break
		_steer(land * 16.0 + 8.0)
		await _wait(1)
	_release()
	await _wait(25)
	_ok(ch.current.room_id == room, "%s -> %s (jsem v %s, smrtí %d)" % [how, room, ch.current.room_id, deaths])
	if ch.current.room_id != room:
		ch.teleport_to(room)
		await _wait(20)

func _gates() -> Array:
	return ch._find("c3_c04").get_children().filter(func(n): return n.has_method("check_flag"))

func _run():
	await process_frame
	root.get_node("SaveManager").reset_progress()
	await _load()
	ch.teleport_to("c3_c04")
	await _wait(20)
	_ok(_gates().size() == 2 and _gates().all(func(g): return not g.is_open()), "obě brány jsou zavřené (%s)" % [_gates().map(func(g): return [g.flag, g.is_open()])])

	# střechy: bloky se mění po 2 s
	await _walk(12)
	await _hop(5.6, 0, "přes otvor vlevo")
	await _walk(1.8)
	await _hop(4, 4, "mosazná římsa")
	await _hop(7, 12, "") # druhá římsa, nebo rovnou až nahoru
	if ch.current.room_id == "c3_c04":
		await _walk(6)
		await _hop(5.5, 12, "")
	await _enter("c3_c04f", "otvorem nahoru", 9)
	await _walk(9)
	await _hop(8, 3, "první blok")
	await _hop(12, 6, "druhý blok")
	await _hop(15, 8, "střecha")
	await _hop(13, 11, "třetí blok")
	await _hop(9, 13, "čtvrtý blok")
	await _hop(5, 14, "levá střecha")
	await _walk(-1, "c3_c04g")
	await _enter("c3_c04g", "vlevo")
	await _walk(16)
	await _hop(12.5, 14, "blok nad bodáky")
	await _hop(8.5, 15, "druhý blok nad bodáky")
	await _hop(4.5, 14, "třetí blok nad bodáky")
	await _walk(1.2)
	await _wait(90)
	_ok(ch.current.room_id == "c3_c04g" and player.is_on_floor(), "seskok šachtou do haly")
	for wall in [6.0, 11.0]: # zdi z bloků: počkat, až zmizí; za každou parní ventil
		await _walk(wall - 1.0)
		var b = _block(wall, 2)
		for i in 400:
			if not b.solid and _to_swap(b) > 1.2:
				break
			await _wait(1)
		await _walk(wall + 2.0)
		var vent: Node = ch.current.find_children("Vent*", "", false, false)[0 if wall < 8.0 else 1]
		for i in 400:
			var c: float = root.get_node("BeatClock").phase(vent.idle_time + vent.warn_time + vent.blast_time, vent.offset)
			if c < 0.8: # čerstvě po výšlehu
				break
			await _wait(1)
		await _walk(wall + (4.0 if wall < 8.0 else 5.0))
	await _walk(18)
	_ok(root.get_node("SaveManager").get_flag("c3_c04g/Switch"), "páka na střechách")
	await _walk(21, "c3_c04f")
	await _enter("c3_c04f", "dveřmi zpátky")
	await _walk(5, "c3_c04")
	await _enter("c3_c04", "dolů do rozcestí")
	await _wait(60)
	_ok(_gates().filter(func(g): return g.is_open()).size() == 1, "otevřená je právě jedna brána")

	# zákulisí: dvě vrstvy
	ch.teleport_to("c3_c04")
	await _wait(10)
	await _walk(12)
	await _hop(5.6, 0, "přes otvor")
	await _walk(-1, "c3_c04b")
	await _enter("c3_c04b", "vlevo")
	ch.teleport_to("c3_c04c") # první oblouk prochází test_depth_layers.gd
	await _wait(20)
	await _walk(16)
	await _hop(11, 5, "obloukem na mosaznou plošinu")
	await _hop(5, 4, "obloukem na cihlovou plošinu")
	await _walk(1.5)
	await _wait(60)
	await _enter("c3_c04d", "dírou dolů")
	for i in 60:
		if player.is_on_floor(): break
		await _wait(1)
	await _walk(6.6)
	_ok(ch.current.get_node("BackLayer").active, "c3_c04d: vynucený oblouk")
	var clock = root.get_node("BeatClock")
	var presses: Array = ch.current.find_children("Crusher*", "", true, false)
	await _dash_under(presses, 11, clock)
	await _walk(12.6)
	await _dash_under(presses, 17, clock)
	_ok(ch.current.room_id == "c3_c04d" and _x() > 260.0, "c3_c04d: pod oběma lisy (%d smrtí)" % deaths)
	await _walk(21, "c3_c04e")
	await _enter("c3_c04e", "vpravo")
	await _walk(2.4)
	await _hop(7.4, 3, "obloukem na plošinu")
	await _hop(10.5, 5, "blok v rytmu")
	await _hop(15.8, 3, "obloukem na římsu")
	await _walk(18)
	_ok(root.get_node("SaveManager").get_flag("c3_c04e/Switch"), "páka v zákulisí")
	await _walk(21, "c3_c03")
	await _enter("c3_c03", "dveřmi do hodin")
	_ok(player.global_position.y < ch.current.global_position.y + 180.0, "nahoře ve věži")
	ch.teleport_to("c3_c04")
	await _wait(60)
	_ok(_gates().all(func(g): return g.is_open()), "obě brány otevřené")
	await _walk(21, "c3_c05")
	await _enter("c3_c05", "branami dál")

	await _load()
	_ok(_gates().all(func(g): return g.is_open()), "po novém načtení zůstanou otevřené")
	print("Výsledek: %d chyb, %d smrtí" % [fails, deaths])
	quit(1 if fails else 0)

## Rozběhne se pod lisem hned po úderu (hlava se vrací, nejdelší bezpečné okno).
func _dash_under(presses: Array, col: float, clock):
	var died := deaths
	var next: Node = null
	for p in presses:
		if p.process_mode != Node.PROCESS_MODE_DISABLED and p.get_parent().active and absf(p.global_position.x - player.global_position.x) < 90.0 and p.global_position.x > player.global_position.x:
			next = p
	if next:
		for i in 300:
			if absf(clock.phase(next.period, next.offset) - 1.15) < 0.03:
				break
			await _wait(1)
	await _walk(col)
	if deaths > died:
		_ok(false, "lis bota zabil u sloupce %d" % col)
