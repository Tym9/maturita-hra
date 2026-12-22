extends SceneTree

## Minibossové (PLAN_EXTRAS E). Pro každého z tabulky BOSSES: brány arény jsou otevřené a zavřou se,
## když hráč vejde mezi ně; mimo okno zranitelnosti zásah neprojde, v okně nejvýš 6; smrt hráče postaví
## bosse znovu s plnými životy a otevře brány; porážka otevře brány, uloží příznak a připíše 5 krystalů;
## poražený se po novém načtení neobjeví. Navíc zvlášť: štít, rána do zad, výpad a rázové vlny Kapitána
## (c1), malé drony Matky dronů (c2). Zálohuje a vrací user://save.json a progress.json.
## Spuštění: godot --headless --path . -s res://test/test_mini_bosses.gd

## enter = kde hráč stojí v aréně (px v místnosti); stun = číslo stavu okna zranitelnosti, cap = strop poškození v okně (třídy se v -s
## skriptu kompilují před autoloady, proto čísla)
const BOSSES := [
	{"chapter": "res://levels/c1/chapter1.tscn", "room": "c1_c04", "id": "c1", "title": "KAPITÁN HLÍDKY", "enter": Vector2(136, 119), "stun": 4, "cap": 6},
	{"chapter": "res://levels/c2/chapter2.tscn", "room": "c2_c01", "id": "c2", "title": "MATKA DRONŮ", "enter": Vector2(136, 151), "stun": 4, "cap": 6},
	{"chapter": "res://levels/c5/chapter5.tscn", "room": "c5_d01", "id": "c5", "title": "STRUSKOVÝ GOLEM", "enter": Vector2(360, 119), "stun": 4, "cap": 8},
	{"chapter": "res://levels/c6/chapter6.tscn", "room": "c6_d01", "id": "c6", "title": "KRYSTALOVÝ ČERV", "enter": Vector2(376, 135), "stun": 3, "cap": 6},
	{"chapter": "res://levels/c3/chapter3.tscn", "room": "c3_d01", "id": "c3", "title": "VĚŽNÍ KANONÝR", "enter": Vector2(488, 151), "stun": 3, "cap": 6},
	{"chapter": "res://levels/c4/chapter4.tscn", "room": "c4_c07", "id": "c4", "title": "LANOVKOVÁ HLÍDKA", "enter": Vector2(152, 119), "stun": 3, "cap": 8},
	{"chapter": "res://levels/c7/chapter7.tscn", "room": "c7_d01", "id": "c7", "title": "STÍN", "enter": Vector2(456, 135), "zap": true, "cap": 2, "last": 1},
]
const CAPTAIN_LUNGE := 3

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

func _load(spec: Dictionary):
	change_scene_to_file(spec.chapter)
	for i in 120:
		await process_frame
		if current_scene and current_scene.scene_file_path == spec.chapter:
			break
	await _frames(4)
	current_scene.teleport_to(spec.room)
	await _frames(6)
	player = current_scene.get_node("Player")
	room = current_scene.find_child(spec.room, true, false)

func _boss() -> Node:
	for n in room.get_children():
		if n.has_method("start_fight") and not n.is_queued_for_deletion():
			return n
	return null

func _gates() -> Array:
	return room.get_children().filter(func(n): return n.is_in_group("arena_gates"))

## Hráč do arény a počkat, až se souboj spustí; pak boss stojí (dál krokuje test).
func _enter_arena(spec: Dictionary) -> Node:
	player.global_position = room.global_position + spec.enter
	var boss := _boss()
	for i in 20:
		await physics_frame
		if boss.fighting:
			break
	root.get_node("DialogueManager").close_dialogue() # hlášení u vstupu do místnosti drží hráče na místě
	boss.set_physics_process(false)
	await _frames(2)
	return boss

func _window_hits(boss: Node, spec: Dictionary, hits: int):
	if spec.get("zap", false): # Stín: zraní ho jen tesla oblouk
		for i in hits:
			boss.hit_cooldown = 0.0
			boss.zap()
		return
	boss._set_state(spec.stun, 1.5)
	boss.window_damage = 0
	for i in hits:
		boss.hit_cooldown = 0.0
		boss.take_hit(2, (boss.global_position - player.global_position).normalized())

func _init():
	call_deferred("_run")

func _run():
	SaveManager = root.get_node("SaveManager")
	var save_backup := _read(SaveManager.SAVE_PATH)
	var progress_backup := _read(SaveManager.PROGRESS_PATH)
	SaveManager.reset_progress()
	for spec in BOSSES:
		await _test_boss(spec)
	_restore(SaveManager.SAVE_PATH, save_backup)
	_restore(SaveManager.PROGRESS_PATH, progress_backup)
	print("FAILS: ", fails)
	quit(1 if fails else 0)

func _test_boss(spec: Dictionary):
	var tag: String = spec.id
	await _load(spec)
	var boss := _boss()
	var gates := _gates()
	_ok(boss != null and boss.title == spec.title and boss.hp == boss.max_hp, "%s: v %s je %s s plnými životy" % [tag, spec.room, spec.title])
	_ok(gates.size() == 2 and gates.all(func(g): return g.is_open()), "%s: dvě brány arény jsou otevřené" % tag)
	_ok(not boss.fighting and not boss.bar.visible, "%s: před vstupem do arény souboj neběží, ukazatel skrytý" % tag)

	boss = await _enter_arena(spec)
	_ok(boss.fighting and boss.bar.visible, "%s: hráč vešel mezi brány, souboj začal, ukazatel je vidět" % tag)
	_ok(gates.all(func(g): return not g.is_open()), "%s: brány se zavřely" % tag)

	boss.take_hit(2, (boss.global_position - player.global_position).normalized())
	_ok(boss.hp == boss.max_hp, "%s: zásah zepředu / mimo okno zranitelnosti neprojde" % tag)
	_window_hits(boss, spec, spec.cap / 2 + 1)
	_ok(boss.hp == boss.max_hp - spec.cap, "%s: v okně zranitelnosti projde nejvýš %d (hp %d)" % [tag, spec.cap, boss.hp])

	match tag:
		"c1": await _captain_extra(boss)
		"c2": await _mother_extra(boss)
		"c5": await _golem_extra(boss)
		"c6": await _worm_extra(boss)
		"c3": await _gunner_extra(boss)
		"c4": await _gondola_extra(boss)
		"c7": await _shadow_extra(boss)

	var old := boss
	var old_drones: Array = boss.drones.duplicate() if tag == "c2" else []
	player.die()
	await create_timer(0.8).timeout
	boss = _boss()
	_ok(boss != null and boss != old and boss.hp == boss.max_hp and not boss.fighting, "%s: po smrti hráče je boss znovu s plnými životy" % tag)
	await _frames(2)
	_ok(gates.all(func(g): return g.is_open()), "%s: po smrti hráče jsou brány otevřené (hráč je u vchodu)" % tag)
	_ok(get_nodes_in_group("enemy_projectiles").is_empty(), "%s: střely po smrti zmizely" % tag)
	if tag == "c2":
		await _frames(2)
		_ok(old_drones.size() == 2 and old_drones.all(func(d): return not is_instance_valid(d)), "c2: malé drony po smrti hráče zmizely")

	boss = await _enter_arena(spec)
	var wallet: int = SaveManager.wallet()
	var collected: int = SaveManager.progress.crystals.size()
	boss.hp = spec.get("last", 2)
	_window_hits(boss, spec, 1)
	await _frames(2)
	_ok(boss.dead and SaveManager.get_flag("boss_" + tag), "%s: porážka, příznak boss_%s je uložený" % [tag, tag])
	_ok(SaveManager.wallet() == wallet + 5 and SaveManager.progress.crystals.size() == collected, "%s: +5 krystalů do peněženky, sbírka beze změny" % tag)
	_ok(gates.all(func(g): return g.is_open()), "%s: po porážce se brány otevřou" % tag)

	await _load(spec)
	await _frames(2)
	_ok(_boss() == null, "%s: poražený boss se po novém načtení neobjeví" % tag)
	_ok(_gates().all(func(g): return g.is_open()), "%s: brány arény zůstanou otevřené" % tag)

## Kapitán: štít jen vepředu, rána do zad, výpad do brány = omráčení, rázové vlny.
func _captain_extra(boss: Node):
	boss._set_state(0, 1.0)
	boss.facing = -1
	var hp: int = boss.hp
	boss.hit_cooldown = 0.0
	boss.take_hit(2, Vector2.LEFT)
	_ok(boss.hp == hp - 2, "c1: rána do zad projde")
	boss.take_hit(2, Vector2.LEFT)
	_ok(boss.hp == hp - 2, "c1: hned další rána ne (krátká ochrana po zásahu)")
	player.global_position = room.global_position + Vector2(16 * 16 + 8, 119) # vpravo, za ním
	boss.facing = -1
	boss._set_state(CAPTAIN_LUNGE, 3.0)
	boss.set_physics_process(true)
	var stunned := false
	for i in 120:
		await physics_frame
		if boss.state == 4:
			stunned = true
			break
	boss.set_physics_process(false)
	_ok(stunned and boss.position.x < 7 * 16, "c1: výpad doleva skončí o bránu omráčením (x %.0f)" % boss.position.x)
	var before := get_nodes_in_group("enemy_projectiles").size()
	boss._shockwave()
	_ok(get_nodes_in_group("enemy_projectiles").size() == before + 2, "c1: rána štítem pošle 2 rázové vlny")

## Matka dronů: vypustí 2 malé drony, náraz do zdi = omráčení, probuzení chvíli neškodné.
func _mother_extra(boss: Node):
	boss._spawn_drones()
	await _frames(1)
	_ok(boss.drones.size() == 2 and boss.drones.all(func(d): return d.is_in_group("enemies")), "c2: vypustí 2 malé drony")
	boss._set_state(3, 0.0) # CHARGE
	boss.charge_dir = Vector2.UP # do klenby
	boss.charged = 0.0
	boss.set_physics_process(true)
	var stunned := false
	for i in 90:
		await physics_frame
		if boss.state == 4:
			stunned = true
			break
	boss.set_physics_process(false)
	_ok(stunned, "c2: nálet do klenby ji omráčí")
	# probuzení: prvních WAKE_GRACE s zvedání dotyk nezraňuje (hráč stihne odstoupit), potom už ano
	for rise_left in [boss.RISE_TIME, boss.RISE_TIME - boss.WAKE_GRACE - 0.05]:
		player.health = player.max_health
		player.invulnerable_timer = 0.0
		boss.position = boss.home + Vector2(0, 60) # níž než domov, jinak by hned přešla do vznášení
		boss._set_state(5, rise_left) # RISE
		player.global_position = boss.global_position
		player.velocity = Vector2.ZERO
		boss.set_physics_process(true)
		await _frames(3)
		boss.set_physics_process(false)
		if rise_left == boss.RISE_TIME:
			_ok(player.health == player.max_health, "c2: hned po probuzení se zvedá neškodně (hráč v ní, %d HP)" % player.health)
		else:
			_ok(player.health == player.max_health - 25, "c2: po %.1f s zvedání dotyk zase zraní (%d HP)" % [boss.WAKE_GRACE, player.health])
	player.health = player.max_health
	player.invulnerable_timer = 0.0

## Struskový golem: hodí hroudu, záplava stoupne a opadne, vychladlého dash ubere 4.
func _golem_extra(boss: Node):
	var before := get_nodes_in_group("enemy_projectiles").size()
	boss._lob()
	await _frames(1)
	_ok(get_nodes_in_group("enemy_projectiles").size() == before + 1, "c5: hodí hroudu strusky")
	call_group("enemy_projectiles", "queue_free")
	player.global_position = room.global_position + Vector2(22 * 16 + 8, 103) # na římse
	boss._set_state(3, boss.FLOOD_UP * 2.0 + boss.FLOOD_HOLD) # FLOOD
	boss.set_physics_process(true)
	var peak := 0.0
	for i in 240:
		await physics_frame
		peak = maxf(peak, boss.flood.risen)
		if boss.state == 4:
			break
	boss.set_physics_process(false)
	_ok(peak >= boss.FLOOD_RISE - 0.5 and boss.flood.risen == 0.0 and boss.state == 4, "c5: záplava stoupne o %d px a opadne, golem pak chladne" % boss.FLOOD_RISE)
	_ok(not player.is_dying, "c5: na kamenné římse záplava hráče nezabije")
	boss.window_damage = 0
	boss.hit_cooldown = 0.0
	var hp: int = boss.hp
	player.is_dashing = true
	boss.take_hit(2, Vector2.RIGHT)
	player.is_dashing = false
	_ok(boss.hp == hp - 4, "c5: dash skrz vychladlého golema ubere 4")
	# golem dojde k boku římsy za hráčem, pak hráč popojde až na vnitřní hranu římsy (x 336-384)
	player.global_position = room.global_position + Vector2(360, 103)
	boss.position.x = 470.0
	boss._set_state(0, 99.0) # WALK, bez hodů
	boss.set_physics_process(true)
	await _frames(240)
	player.global_position = room.global_position + Vector2(383, 103)
	player.health = player.max_health
	player.invulnerable_timer = 0.0
	await _frames(30)
	boss.set_physics_process(false)
	_ok(player.health == player.max_health, "c5: golem u římsy (x %.0f) nespálí hráče na její hraně" % boss.position.x)
	player.global_position = room.global_position + Vector2(360, 119) # zpět na podlahu

## Krystalový červ: výpad obloukem skončí uvíznutím, bodce zraní hráče na podlaze, ne na pilíři.
func _worm_extra(boss: Node):
	boss.x0 = boss._floor_lo() + 40.0
	boss.x1 = boss.x0 + 100.0
	boss._set_state(2, boss.BURST_TIME) # BURST
	boss.set_physics_process(true)
	var top := INF
	for i in 120:
		await physics_frame
		top = minf(top, boss.position.y)
		if boss.state == 3:
			break
	boss.set_physics_process(false)
	_ok(boss.state == 3 and boss.home.y - top > 60.0, "c6: výpad obloukem (%.0f px nad podlahu) skončí uvíznutím hlavy" % (boss.home.y - top))
	player.global_position = room.global_position + Vector2(376, 135)
	await _frames(3)
	var hp: int = player.health
	boss.spikes_hit = false
	boss._set_state(6, 1.0) # SPIKES
	boss.set_physics_process(true)
	await _frames(3)
	boss.set_physics_process(false)
	_ok(player.health == hp - 25, "c6: krystalové bodce zraní hráče na podlaze (%d -> %d)" % [hp, player.health])
	player.health = player.max_health
	player.invulnerable_timer = 0.0
	player.global_position = room.global_position + Vector2(35 * 16 + 8, 71) # na pilíři
	await _frames(6)
	boss.spikes_hit = false
	boss._set_state(6, 1.0)
	boss.set_physics_process(true)
	await _frames(3)
	boss.set_physics_process(false)
	_ok(player.health == player.max_health, "c6: na pilíři bodce nezraní")
	player.global_position = room.global_position + Vector2(376, 135)

## Věžní kanonýr: salva 3 střel, pak přebíjí; z pružiny se k němu hráč dostane na dosah hasáku.
func _gunner_extra(boss: Node):
	call_group("enemy_projectiles", "queue_free")
	await _frames(1)
	player.global_position = room.global_position + Vector2(26 * 16 + 8, 151) # stranou, ať střely neschytá hned
	var fired := [0]
	var count_shot := func(n: Node): if n.scene_file_path.ends_with("steam_bullet.tscn"): fired[0] += 1
	node_added.connect(count_shot)
	boss._set_state(1, 0.0) # AIM -> FIRE
	boss.set_physics_process(true)
	for i in 90:
		await physics_frame
		if boss.state == 3:
			break
	boss.set_physics_process(false)
	node_added.disconnect(count_shot)
	_ok(boss.state == 3 and fired[0] == 3, "c3: salva 3 střel, pak přebíjí (stav %d, střel %d)" % [boss.state, fired[0]])
	call_group("enemy_projectiles", "queue_free")
	var spring: Node2D = room.get_children().filter(func(n): return n.name.begins_with("Spring"))[0]
	player.global_position = spring.global_position + Vector2(0, -12)
	var top := INF
	for i in 90:
		await physics_frame
		top = minf(top, player.global_position.y)
	_ok(top - boss.global_position.y < 40.0, "c3: pružina vynese hráče na dosah hasáku (%.0f px pod dělo)" % (top - boss.global_position.y))
	player.global_position = room.global_position + Vector2(488, 151)
	await _frames(30)

## Lanovková hlídka: cestou shodí kámen, u sloupu zakotví, dupnutí na střechu ubere 4, vítr se otočí.
func _gondola_extra(boss: Node):
	boss.position = boss.home # ze startu: první dojezd ke sloupu musí zakotvit (dřív nezakotvila nikdy)
	boss.dir = 1.0
	boss.drop_timer = 0.05
	boss._set_state(0, 0.0) # RIDE
	var wind_before: Vector2 = boss.wind.direction
	var rocks := [0]
	var count_rock := func(n: Node): if n is Area2D and n.get("rock") == true: rocks[0] += 1
	node_added.connect(count_rock)
	boss.set_physics_process(true)
	for i in 240:
		await physics_frame
		if boss.state == 3:
			break
	node_added.disconnect(count_rock)
	_ok(rocks[0] >= 1, "c4: cestou shodí kámen")
	_ok(boss.state == 3 and boss.wind.direction != wind_before, "c4: u sloupu zakotví a vítr se otočí")
	for i in 30:
		await physics_frame # dosedne níž ke sloupu
	boss.set_physics_process(false)
	call_group("enemy_projectiles", "queue_free")
	var hp: int = boss.hp
	boss.window_damage = 0
	boss.hit_cooldown = 0.0
	player.global_position = boss.global_position + Vector2(0, -24)
	player.velocity = Vector2(0, 120)
	await _frames(1)
	boss.set_physics_process(true)
	for i in 20:
		await physics_frame
		if boss.hp < hp:
			break
	boss.set_physics_process(false)
	_ok(boss.hp == hp - 4, "c4: dupnutí na střechu zakotvené gondoly ubere 4 (hp %d)" % boss.hp)
	player.global_position = room.global_position + Vector2(152, 119)

## Stín: opakuje hráčovu cestu se zpožděním, útoky jím projdou, zapnutý tesla oblouk ho zraní.
func _shadow_extra(boss: Node):
	var hp: int = boss.hp
	boss.hit_cooldown = 0.0
	boss.take_hit(2, Vector2.RIGHT)
	_ok(boss.hp == hp, "c7: útoky hráče stínem projdou")
	boss.set_physics_process(true)
	var start: Vector2 = player.global_position
	for i in 10:
		await physics_frame
	player.global_position = start + Vector2(48, 0) # hráč se přesune, stín zůstane na staré stopě
	for i in 30:
		await physics_frame
	var lag: float = boss.global_position.distance_to(player.global_position)
	for i in 60:
		await physics_frame
	boss.set_physics_process(false)
	_ok(lag > 30.0 and boss.global_position.distance_to(player.global_position) < 4.0, "c7: stín jde po hráčově stopě se zpožděním (odstup %.0f px, pak dorazí)" % lag)
	var arc: Node2D = room.get_children().filter(func(n): return n.name.begins_with("Tesla"))[0]
	boss.global_position = arc.global_position + arc.direction * 16.0
	arc.dangerous = true # oblouk stojí (test krokuje ručně), stav jde nastavit napřímo
	var hit_on: bool = boss._in_arc()
	arc.dangerous = false
	var hit_off: bool = boss._in_arc()
	boss.global_position = arc.global_position + Vector2(40, 0)
	arc.dangerous = true
	var hit_beside: bool = boss._in_arc()
	_ok(hit_on and not hit_off and not hit_beside, "c7: zapnutý oblouk ho zasáhne, vypnutý ani vedle ne")
	# skutečný vstup: rozběh od x 540 doleva, skok, ve vrcholu dvojskok, přes levý oblouk, když svítí
	boss.global_position = room.global_position + Vector2(608, 70) # z cesty (stín stojí)
	player.global_position = room.global_position + Vector2(540, 135)
	player.health = player.max_health
	player.invulnerable_timer = 0.0
	await _frames(20)
	for i in 300: # na začátek zapnutí (svítí 1 s)
		var was: bool = arc.dangerous
		await physics_frame
		if arc.dangerous and not was:
			break
	var live_cross := false
	var hurt := false
	var prev_x: float = player.global_position.x - room.global_position.x
	Input.action_press("move_left")
	for i in 70:
		if i == 2 or i == 18:
			Input.action_press("jump")
		elif i == 16:
			Input.action_release("jump")
		await physics_frame
		var x: float = player.global_position.x - room.global_position.x
		if prev_x > arc.position.x and x <= arc.position.x:
			live_cross = arc.dangerous
		prev_x = x
		hurt = hurt or player.is_dying or player.health < player.max_health
	Input.action_release("move_left")
	Input.action_release("jump")
	_ok(live_cross and not hurt, "c7: skok s dvojskokem přenese hráče přes zapnutý oblouk (x %.0f)" % prev_x)
	await _frames(30)
	player.health = player.max_health
	player.invulnerable_timer = 0.0
