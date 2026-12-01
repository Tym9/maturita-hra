extends SceneTree

## Animace hráče: každá animace z Player.EXTRA_ANIMS je ve SpriteFrames se správným počtem snímků 128×128
## a pick_animation() vybírá podle stavu (vzduch nahoru / dolů, zeď, lezení, dash, hák, úder, vrták, zásah,
## skrčení, chůze, stání). Úder hasákem a zásah spustí svou animaci i skutečnou akcí.
## Hráč stojí v prázdném světě s podlahou, nic se neukládá (save.json a progress.json se pro jistotu vrátí).
## Spuštění: godot --headless --path . -s res://test/test_player_anims.gd

var fails := 0

func _ok(cond: bool, msg: String):
	if cond:
		print("[PASS] ", msg)
	else:
		fails += 1
		printerr("[FAIL] ", msg)

func _init():
	_run.call_deferred()

func _reset(p):
	for k in ["hurt_anim", "attack_anim", "hook_fire_anim"]:
		p.set(k, 0.0)
	for k in ["is_drilling", "is_grappling", "is_dashing", "is_crouching", "is_grabbing_wall", "is_talking"]:
		p.set(k, false)
	p.velocity = Vector2.ZERO

func _run():
	var backups := {}
	for path in ["user://save.json", "user://progress.json"]:
		backups[path] = FileAccess.get_file_as_string(path) if FileAccess.file_exists(path) else ""
	var world := Node2D.new()
	root.add_child(world)
	var floor_body := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	shape.shape.size = Vector2(400, 20)
	floor_body.add_child(shape)
	floor_body.position = Vector2(0, 40)
	world.add_child(floor_body)
	var p = load("res://player.tscn").instantiate()
	world.add_child(p)
	for i in 30: # dopadne na podlahu
		await physics_frame
	var sprite: AnimatedSprite2D = p.get_node("Sprite2D")
	var frames := sprite.sprite_frames

	for anim in p.EXTRA_ANIMS:
		var want: int = p.EXTRA_ANIMS[anim][1].size()
		var ok: bool = frames.has_animation(anim) and frames.get_frame_count(anim) == want
		if ok:
			var tex := frames.get_frame_texture(anim, 0)
			ok = tex != null and tex.get_size() == Vector2(128, 128)
		_ok(ok, "animace %s: %d snímků 128×128" % [anim, want])

	_ok(p.is_on_floor(), "hráč stojí na podlaze")
	p.set_physics_process(false) # stav nastavuje test, ne vstup a fyzika
	var cases := [
		["idle", {}],
		["walk", {"velocity": Vector2(60, 0)}],
		["crouch", {"is_crouching": true}],
		["hurt", {"hurt_anim": 0.2, "is_drilling": true}],
		["drill", {"is_drilling": true, "attack_anim": 0.2}],
		["attack", {"attack_anim": 0.2, "is_grappling": true}],
		["hook_pull", {"is_grappling": true, "is_dashing": true}],
		["hook_fire", {"hook_fire_anim": 0.1}],
		["dash", {"is_dashing": true}],
		["idle", {"is_talking": true, "velocity": Vector2(60, 0)}],
	]
	for c in cases:
		_reset(p)
		for k in c[1]:
			p.set(k, c[1][k])
		_ok(p.pick_animation() == StringName(c[0]), "stav %s → %s (je %s)" % [c[1], c[0], p.pick_animation()])

	# ve vzduchu: podlahu odsunout a nechat jeden krok fyziky, ať is_on_floor() zhasne
	floor_body.position.y = 4000
	p.set_physics_process(true)
	for i in 3:
		await physics_frame
	p.set_physics_process(false)
	var air := [
		["fall", {"velocity": Vector2(0, 120)}],
		["jump", {"velocity": Vector2(0, -120)}],
		["wall", {"is_grabbing_wall": true}],
		["climb", {"is_grabbing_wall": true, "velocity": Vector2(0, -50)}],
	]
	for c in air:
		_reset(p)
		for k in c[1]:
			p.set(k, c[1][k])
		_ok(p.pick_animation() == StringName(c[0]), "ve vzduchu %s → %s (je %s)" % [c[1], c[0], p.pick_animation()])

	# skutečné akce: úder hasákem a zásah
	_reset(p)
	floor_body.position.y = 40
	p.global_position = Vector2(0, 0)
	p.set_physics_process(true)
	for i in 20:
		await physics_frame
	var wrench = load("res://mechanics/item_data.gd").create("wrench")
	p.grid_inventory.equip_item(wrench, 0)
	p.select_hotbar_slot(0)
	p.melee_cooldown = 0.0
	p.perform_melee_attack()
	await process_frame
	_ok(sprite.animation == &"attack" and p.attack_anim > 0.0, "úder hasákem pustí animaci attack (%s)" % sprite.animation)
	await create_timer(0.4).timeout # bez okna běží snímky rychleji než v reálném čase
	await process_frame
	_ok(sprite.animation != &"attack", "po úderu se vrátí zpět (%s)" % sprite.animation)
	p.invulnerable_timer = 0.0
	p.take_damage(1)
	await process_frame
	_ok(sprite.animation == &"hurt", "zásah pustí animaci hurt (%s)" % sprite.animation)

	for path in backups:
		if backups[path].is_empty():
			if FileAccess.file_exists(path):
				DirAccess.remove_absolute(path)
		else:
			FileAccess.open(path, FileAccess.WRITE).store_string(backups[path])
	print("FAILS: ", fails)
	quit(1 if fails else 0)
