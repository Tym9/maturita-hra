extends SceneTree

## Pilulky (PLAN_EXTRAS D): stimulant (rychlost, dash navíc, dojezd), Krystalový prach (falešné zdi, krystaly
## prosvítají, šipka k nejbližšímu krystalu), toxicita (držení do konce účinku + 10 s, pokles, poškození nad 50,
## smrt na 100), kombinace dvou pilulek, smrt vše vynuluje; sortiment Kvida v c3. Časovače se krokují ručně po 0.25 s (přesné v binárce).
## Zálohuje a vrací user://save.json a progress.json.
## Spuštění: godot --headless --path . -s res://test/test_pills.gd

const CHAPTER := "res://levels/c3/chapter3.tscn"
const DT := 0.25

var fails := 0
var SaveManager: Node
var player: Node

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

func _step(seconds: float):
	for i in roundi(seconds / DT):
		player._process_pills(DT)

func _init():
	call_deferred("_run")

func _run():
	SaveManager = root.get_node("SaveManager")
	var save_backup := _read(SaveManager.SAVE_PATH)
	var progress_backup := _read(SaveManager.PROGRESS_PATH)
	SaveManager.reset_progress() # žádné krystaly nejsou duchové

	change_scene_to_file(CHAPTER)
	for i in 120:
		await process_frame
		if current_scene and current_scene.scene_file_path == CHAPTER:
			break
	for i in 4:
		await physics_frame
	player = current_scene.get_node("Player")
	player.set_physics_process(false) # časovače krokuje test

	# --- Stimulant a dojezd ---
	player.take_pill("stim_pill")
	_ok(player.toxicity == 30.0 and player.pill_speed_multiplier() == 1.4, "Stimulant: toxicita 30, běh ×1,4")
	_step(player.STIM_TIME)
	_ok(player.stim_timer == 0.0 and player.comedown_timer > 0.0, "Po %d s účinek skončí a začne dojezd" % player.STIM_TIME)
	_ok(player.pill_speed_multiplier() == 0.7 and player.stamina_max == 4.0 and player.stamina <= 4.0, "Dojezd: běh ×0,7, stamina na lezení 4 s místo 8")
	_step(9.75)
	_ok(player.toxicity == 30.0, "Toxicita drží do konce účinku + 10 s (po 9,75 s pořád 30)")
	_step(DT)
	_ok(player.toxicity < 30.0, "Konec účinku + 10 s: toxicita začne klesat (%.2f)" % player.toxicity)
	_ok(player.comedown_timer == 0.0 and player.pill_speed_multiplier() == 1.0 and player.stamina_max == 8.0, "Dojezd trvá 10 s, pak běh i stamina normál")
	_step(8.0)
	_ok(player.toxicity == 0.0, "Toxicita klesne 4/s až na 0")

	# --- Opakovaná pilulka ---
	player.take_pill("stim_pill")
	_step(3.0)
	player.take_pill("stim_pill")
	_ok(player.stim_timer == player.STIM_TIME and player.toxicity == 60.0, "Druhý stimulant: účinek znovu na plnou délku, toxicita se sečte (60)")
	player.clear_pills()

	# --- Dash navíc ve vzduchu (jen s cívkou) ---
	player.grid_inventory.clear()
	player.grid_inventory.add_item_auto(player.ItemData.create("gravity_coil"))
	player.can_dash = false
	player.dash_cooldown = 0.0
	player.perform_dash()
	_ok(not player.is_dashing, "Bez stimulantu a s vypotřebovaným dashem se dashnout nedá")
	player.take_pill("stim_pill")
	player.perform_dash()
	_ok(player.is_dashing and player.stim_air_dashes == 0, "Stimulant: druhý dash ve vzduchu")
	player.is_dashing = false
	player.clear_pills()

	# --- Poškození toxicitou ---
	player.health = 100
	player.toxicity = 40.0
	player.tox_hold_timer = 10.0
	_step(4.0)
	_ok(player.health == 100, "Toxicita 40 (pod 50) neubírá")
	player.toxicity = 60.0
	player.tox_hold_timer = 10.0
	_step(2.0)
	_ok(player.health == 95, "Toxicita 60: za 2 s -5 HP (je %d)" % player.health)
	player.toxicity = 90.0
	_step(2.0)
	_ok(player.health == 75, "Toxicita 90: za 2 s -20 HP (je %d)" % player.health)
	_ok(not player.is_dying and player.invulnerable_timer <= 0.0, "Toxicita neodhazuje a nedává neviditelnost")

	# --- Tlumič ---
	player.clear_pills()
	player.health = 100
	player.invulnerable_timer = 0.0
	player.take_pill("damp_pill")
	_ok(player.toxicity == 25.0 and player.pill_speed_multiplier() == 0.75 and player.stamina_max == 8.0, "Tlumič: toxicita 25, běh ×0,75, stamina beze změny")
	player.take_damage(25)
	_ok(player.health == 88, "Tlumič: zásah 25 ubere jen 12 (zdraví %d)" % player.health)
	player.invulnerable_timer = 0.0
	player.take_pill("stim_pill")
	_ok(is_equal_approx(player.pill_speed_multiplier(), 1.05), "Tlumič + stimulant: násobiče se násobí (1,4 × 0,75)")
	player.clear_pills()
	player.take_pill("damp_pill")
	_step(player.DAMP_TIME)
	_ok(player.damp_timer == 0.0 and player.pill_speed_multiplier() == 1.0 and player.comedown_timer == 0.0, "Po %d s tlumič skončí: normální běh, žádný dojezd" % player.DAMP_TIME)
	player.health = 100
	player.invulnerable_timer = 0.0
	player.take_damage(25)
	_ok(player.health == 75, "Bez tlumiče zase plný zásah 25")
	player.invulnerable_timer = 0.0
	player.clear_pills()

	# --- Kombinace ---
	var clock = root.get_node("BeatClock")
	player.take_pill("stim_pill")
	_ok(player.active_combos().is_empty() and player.world_speed() == 1.0, "Jedna pilulka: žádná kombinace")
	player.take_pill("vision_pill")
	_ok(player.active_combos() == (["Pomalý tep"] as Array[String]), "Stimulant + prach = %s" % [player.active_combos()])
	clock.time = 0.0
	clock._physics_process(1.0)
	_ok(is_equal_approx(clock.time, 0.5), "Pomalý tep: hodiny strojů jdou napůl (%.2f)" % clock.time)
	player.clear_pills()
	clock.time = 0.0
	clock._physics_process(1.0)
	_ok(is_equal_approx(clock.time, 1.0), "Po smrti jdou hodiny zase naplno")
	var seen := false
	for drone in get_nodes_in_group("enemies").filter(func(e): return e.has_method("_sees")):
		for offset in [Vector2(40, 0), Vector2(-40, 0), Vector2(0, 40), Vector2(0, -40)]:
			player.global_position = drone.global_position + offset
			if not seen and drone._sees(player):
				seen = true
				player.take_pill("vision_pill")
				player.take_pill("damp_pill")
				_ok(not drone._sees(player) and player.active_combos() == (["Duch"] as Array[String]), "Prach + tlumič = Duch: dron hráče nevidí")
				player.clear_pills()
				_ok(drone._sees(player), "Bez Ducha ho zase vidí")
	_ok(seen, "Test Ducha našel dron s výhledem na hráče")
	player.take_pill("stim_pill")
	player.take_pill("damp_pill")
	player.velocity = Vector2.ZERO
	player.health = 100
	player.take_damage(25, player.global_position + Vector2(10, 0))
	_ok(player.stomp_power() > 1.0 and player.velocity == Vector2.ZERO, "Stimulant + tlumič = Parní píst: silnější odraz, zásah neodhodí")
	player.invulnerable_timer = 0.0
	player.clear_pills()

	# --- Stupně toxicity a přelud ---
	var mirage = load("res://mechanics/mirage.tscn").instantiate()
	player.get_parent().add_child(mirage)
	mirage.global_position = player.global_position + Vector2(400, 0) # hráč v něm nestojí
	var got := []
	for tox in [0.0, 30.0, 60.0, 80.0]:
		player.toxicity = tox
		mirage._physics_process(DT)
		got.append([player.tox_stage(), mirage.solid, is_equal_approx(player.grip_drain(), 1.0), player.pill_speed_multiplier()])
	_ok(got == [[0, false, true, 1.0], [1, false, false, 1.0], [2, true, false, 1.0], [3, true, false, player.EDGE_SPEED]], "Stupně toxicity: výdrž na zdi od 25, pevný přelud nad 50, rychlost od 75 %s" % [got])
	mirage.queue_free()
	player.clear_pills()

	# --- Z batohu ---
	player.clear_pills()
	player.grid_inventory.clear()
	_ok(not player.use_pill("vision_pill"), "Bez pilulky v batohu se nic nestane")
	player.grid_inventory.add_item_auto(player.ItemData.create("vision_pill"))
	_ok(player.use_pill("vision_pill") and player.vision_timer == 8.0 and not player.grid_inventory.has_item("vision_pill"), "[V] z batohu: Krystalový prach působí 8 s a spotřebuje se")

	# --- Psychedelikum ---
	var walls := get_nodes_in_group("fake_walls")
	_ok(walls.size() > 0 and walls.all(func(w): return w.vision), "Falešné zdi (%d) o psychedeliku vědí" % walls.size())
	# zeď se dotweenuje jen v aktivní místnosti (ostatní stojí), proto test skočí do místnosti s jednou z nich
	var wall_room = walls[0].get_parent()
	while not wall_room.get("room_id"):
		wall_room = wall_room.get_parent()
	current_scene.teleport_to(wall_room.room_id)
	await create_timer(0.4).timeout
	_ok(is_equal_approx(walls[0].modulate.a, walls[0].FADED_ALPHA), "Falešná zeď v %s zprůhledněla" % wall_room.room_id)
	var crystals := get_nodes_in_group("collectibles").filter(func(c): return c.has_method("set_vision"))
	_ok(crystals.size() > 0 and crystals.all(func(c): return c.z_index == 5), "Krystaly (%d) prosvítají nad zdmi" % crystals.size())
	var compass = player.crystal_compass
	var nearest = null
	for c in crystals:
		if nearest == null or player.global_position.distance_to(c.global_position) < player.global_position.distance_to(nearest.global_position):
			nearest = c
	_ok(compass.visible and compass.nearest_crystal() == nearest, "Šipka ukazuje na nejbližší krystal (%s)" % nearest.id)
	nearest.collect(player)
	var next = compass.nearest_crystal()
	_ok(next != null and next != nearest, "Po sebrání šipka přeskočí na další krystal (%s)" % (next.id if next else "nic"))
	_step(8.0)
	_ok(not compass.visible and walls.all(func(w): return not w.vision) and crystals.all(func(c): return c.z_index == 0), "Po 8 s vidění skončí (zdi, krystaly, šipka)")

	# --- Smrt na 100 a vynulování ---
	player.clear_pills()
	player.take_pill("vision_pill")
	player.take_pill("stim_pill")
	_ok(not player.is_dying, "Dvě pilulky (65) ještě nezabijí")
	player.take_pill("vision_pill")
	_ok(player.is_dying, "Třetí pilulka (100+) = okamžitá smrt")
	await create_timer(0.7).timeout
	_ok(player.toxicity == 0.0 and player.stim_timer == 0.0 and player.vision_timer == 0.0 and player.comedown_timer == 0.0 and not compass.visible, "Smrt vynuluje účinky, dojezd i toxicitu")
	_ok(player.health == player.max_health and not player.pill_filter.visible, "Po respawnu plné zdraví a bez filtru")

	# --- Krám ---
	var shop = get_nodes_in_group("shopkeepers").filter(func(s): return current_scene.is_ancestor_of(s))[0]
	_ok("stim_pill" in shop.stock and "vision_pill" in shop.stock and "damp_pill" in shop.stock, "Kvido v c3 prodává všechny tři pilulky")
	var prices: Dictionary = load("res://ui/shop_window.gd").PRICES # bez class_name: v -s skriptu se kompiluje před autoloady
	_ok(prices.get("stim_pill") == 4 and prices.get("vision_pill") == 5 and prices.get("damp_pill") == 4, "Ceny: stimulant 4, prach 5, tlumič 4")

	_restore(SaveManager.SAVE_PATH, save_backup)
	_restore(SaveManager.PROGRESS_PATH, progress_backup)
	print("FAILS: ", fails)
	quit(1 if fails else 0)
