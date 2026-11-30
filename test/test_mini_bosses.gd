extends SceneTree

## Minibossové (PLAN_EXTRAS E): aréna se zavře, když hráč vejde mezi brány; štít Kapitána hlídky (c1)
## odrazí ránu zepředu, rána do zad a omráčení po nárazu do zdi zraní (omráčení nejvýš 6); rána štítem
## pošle 2 rázové vlny; smrt hráče postaví bosse znovu s plnými životy a otevře brány; porážka otevře
## brány, uloží příznak a připíše 5 krystalů; poražený se po novém načtení už neobjeví.
## Zálohuje a vrací user://save.json a progress.json.
## Spuštění: godot --headless --path . -s res://test/test_mini_bosses.gd

const CHAPTER := "res://levels/c1/chapter1.tscn"
const ROOM := "c1_c04"
const STUN := 4 # GuardCaptain.State.STUN (třídy se v -s skriptu kompilují před autoloady, proto číslo)
const LUNGE := 3

var fails := 0
var SaveManager: Node
var player: Node
var room: Node2D

func _ok(cond: bool, msg: String):
	if cond:
		print("[PASS] ", msg)
	else:
		fails += 1
		printerr("[FAIL] ", msg)

func _read(path: String) -> String:
	return FileAccess.get_file_as_string(path) if FileAccess.file_exists(path) else ""

func _restore(path: String, content: String):
	if content.is_empty():
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
		return
	FileAccess.open(path, FileAccess.WRITE).store_string(content)

func _frames(n: int):
	for i in n:
		await physics_frame

func _load():
	change_scene_to_file(CHAPTER)
	for i in 120:
		await process_frame
		if current_scene and current_scene.scene_file_path == CHAPTER:
			break
	await _frames(4)
	current_scene.teleport_to(ROOM)
	await _frames(6)
	player = current_scene.get_node("Player")
	room = current_scene.find_child(ROOM, true, false)

func _boss() -> Node:
	for n in room.get_children():
		if n.has_method("start_fight") and not n.is_queued_for_deletion():
			return n
	return null

func _gates() -> Array:
	return room.get_children().filter(func(n): return n.is_in_group("arena_gates"))

## Hráč do arény (sloupec 8, vlevo od Kapitána) a počkat, až se souboj spustí.
func _enter_arena() -> Node:
	player.global_position = room.global_position + Vector2(8 * 16 + 8, 119)
	var boss := _boss()
	for i in 20:
		await physics_frame
		if boss.fighting:
			break
	boss.set_physics_process(false) # dál krokuje test, ať boss neútočí
	await _frames(2)
	return boss

func _init():
	call_deferred("_run")

func _run():
	SaveManager = root.get_node("SaveManager")
	var save_backup := _read(SaveManager.SAVE_PATH)
	var progress_backup := _read(SaveManager.PROGRESS_PATH)
	SaveManager.reset_progress()
	await _load()

	# --- Před soubojem ---
	var boss := _boss()
	var gates := _gates()
	_ok(boss != null and boss.title == "KAPITÁN HLÍDKY" and boss.hp == boss.max_hp, "V %s stojí Kapitán hlídky s plnými životy" % ROOM)
	_ok(gates.size() == 2 and gates.all(func(g): return g.is_open()), "Dvě brány arény jsou otevřené")
	_ok(not boss.fighting and not boss.bar.visible, "Před vstupem do arény souboj neběží, ukazatel skrytý")

	# --- Vstup do arény ---
	boss = await _enter_arena()
	_ok(boss.fighting and boss.bar.visible, "Hráč vešel mezi brány: souboj začal, ukazatel je vidět")
	_ok(gates.all(func(g): return not g.is_open()), "Brány se zavřely")

	# --- Štít a rána do zad (hráč vlevo, Kapitán kouká vlevo) ---
	boss.facing = -1
	boss.take_hit(2, Vector2.RIGHT)
	_ok(boss.hp == boss.max_hp, "Rána zepředu: štít ji odrazí")
	boss.take_hit(2, Vector2.LEFT)
	_ok(boss.hp == boss.max_hp - 2, "Rána do zad: -2")
	boss.take_hit(2, Vector2.LEFT)
	_ok(boss.hp == boss.max_hp - 2, "Hned další rána nic (krátká ochrana po zásahu)")

	# --- Omráčení ---
	boss._set_state(STUN, 1.6)
	boss.stun_damage = 0
	for i in 4:
		boss.hit_cooldown = 0.0
		boss.take_hit(2, Vector2.RIGHT)
	_ok(boss.hp == boss.max_hp - 8, "Omráčený: zraní i rána zepředu, ale nejvýš 6 za omráčení (hp %d)" % boss.hp)

	# --- Výpad do brány = omráčení ---
	player.global_position = room.global_position + Vector2(16 * 16 + 8, 119) # vpravo, za ním
	boss.facing = -1
	boss._set_state(LUNGE, 3.0)
	boss.set_physics_process(true)
	var stunned := false
	for i in 120:
		await physics_frame
		if boss.state == STUN:
			stunned = true
			break
	boss.set_physics_process(false)
	_ok(stunned and boss.position.x < 7 * 16, "Výpad doleva skončí o bránu a Kapitán je omráčený (x %.0f)" % boss.position.x)

	# --- Rána štítem ---
	var before := get_nodes_in_group("enemy_projectiles").size()
	boss._shockwave()
	_ok(get_nodes_in_group("enemy_projectiles").size() == before + 2, "Rána štítem pošle 2 rázové vlny po podlaze")

	# --- Smrt hráče ---
	var old := boss
	player.die()
	await create_timer(0.8).timeout
	boss = _boss()
	_ok(boss != null and boss != old and boss.hp == boss.max_hp and not boss.fighting, "Po smrti hráče je Kapitán znovu s plnými životy")
	await _frames(2)
	_ok(gates.all(func(g): return g.is_open()), "Po smrti hráče jsou brány zase otevřené (hráč je u vchodu)")
	_ok(get_nodes_in_group("enemy_projectiles").is_empty(), "Rázové vlny po smrti zmizely")

	# --- Porážka ---
	boss = await _enter_arena()
	var wallet: int = SaveManager.wallet()
	boss.facing = -1
	boss.hp = 2
	boss.take_hit(2, Vector2.LEFT)
	await _frames(2)
	_ok(boss.dead and SaveManager.get_flag("boss_c1"), "Porážka: Kapitán padl, příznak boss_c1 je uložený")
	_ok(SaveManager.wallet() == wallet + 5, "Odměna +5 krystalů do peněženky (%d -> %d)" % [wallet, SaveManager.wallet()])
	_ok(SaveManager.progress.crystals.is_empty(), "Odměna nemění sbírku krystalů")
	_ok(gates.all(func(g): return g.is_open()), "Po porážce se brány otevřou")

	# --- Znovu načtená kapitola ---
	await _load()
	await _frames(2)
	_ok(_boss() == null, "Poražený Kapitán se po novém načtení neobjeví")
	_ok(_gates().all(func(g): return g.is_open()), "Brány arény zůstanou otevřené")

	_restore(SaveManager.SAVE_PATH, save_backup)
	_restore(SaveManager.PROGRESS_PATH, progress_backup)
	print("FAILS: ", fails)
	quit(1 if fails else 0)
