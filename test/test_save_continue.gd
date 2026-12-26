extends SceneTree

## Jednotné ukládání ve všech kapitolách (prolog, c1–c7, staré level1–3): příchod do kapitoly a checkpoint uloží hru,
## Pokračovat vrátí místo, batoh i obsah truhel, i když hráč přišel z předchozí kapitoly (přenášený stav).
## Batoh se sám neplní: startovní předměty kapitoly leží v truhle. Zálohuje a vrací user://save.json a progress.json.
## Spuštění: godot --headless --path . -s res://test/test_save_continue.gd

const SCENES := ["res://levels/c0/chapter0.tscn", "res://levels/c1/chapter1.tscn", "res://levels/c3/chapter3.tscn",
	"res://levels/c5/chapter5.tscn", "res://levels/c6/chapter6.tscn", "res://levels/c7/chapter7.tscn", "res://level1.tscn", "res://level2.tscn", "res://level3.tscn"]

var fails := 0
var Global: Node
var SaveManager: Node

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
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(content)

func _frames(n: int):
	for i in n:
		await physics_frame

func _load(path: String):
	for i in 120:
		await process_frame
		if current_scene and current_scene.scene_file_path == path:
			break
	await _frames(4)

func _ids(inv) -> Array:
	return inv.to_save_data().map(func(e): return e.id)

func _init():
	call_deferred("_run")

func _run():
	Global = root.get_node("Global")
	SaveManager = root.get_node("SaveManager")
	var save_backup := _read(SaveManager.SAVE_PATH)
	var progress_backup := _read(SaveManager.PROGRESS_PATH)
	for path in SCENES:
		await _check(path)
	await _check_old_scene()
	await _check_stats()
	_restore(SaveManager.SAVE_PATH, save_backup)
	_restore(SaveManager.PROGRESS_PATH, progress_backup)
	print("FAILS: ", fails)
	quit(1 if fails else 0)

## Uložená hra ze scény, která už ve hře není (starý tutoriál): Pokračovat začne na startu prologu, stav hráče zůstane.
func _check_old_scene():
	var save := FileAccess.open(SaveManager.SAVE_PATH, FileAccess.WRITE)
	save.store_string(JSON.stringify({"current_scene": "res://tutorial_level.tscn", "room_id": "", "player": {"health": 60, "max_health": 100, "crystals": 2,
		"spawn_point_x": 3240.0, "spawn_point_y": 130.0}}))
	save.close()
	change_scene_to_file("res://main_menu.tscn")
	await _load("res://main_menu.tscn")
	current_scene._on_continue_pressed()
	await _load("res://levels/c0/chapter0.tscn")
	_ok(current_scene.name == "Chapter0" and current_scene.current == current_scene.rooms[0], "starý tutoriál: Pokračovat začne na startu prologu")
	_ok(current_scene.get_node("Player").health == 60, "starý tutoriál: stav hráče zůstal")

## Závěrečná tabulka po vypnutí hry: čas, dokončené kapitoly i rozehraná kapitola se vrátí z uložené hry.
func _check_stats():
	Global.reset_all_stats()
	Global.completed_stages.append({"stage_index": 0, "title": "PROLOG", "time": 100.0, "deaths": 1, "kills": 0, "crystals": 2, "max_crystals": 3})
	change_scene_to_file("res://levels/c1/chapter1.tscn")
	await _load("res://levels/c1/chapter1.tscn")
	Global.total_time = 500.0
	Global.stage_time = 60.0
	Global.death_count += 2
	Global.kill_count += 3
	current_scene.get_node("Player/CanvasLayer/PauseMenu")._on_save_pressed()
	change_scene_to_file("res://main_menu.tscn")
	await _load("res://main_menu.tscn")
	Global.reset_all_stats() # jako po vypnutí hry
	current_scene._on_continue_pressed()
	await _load("res://levels/c1/chapter1.tscn")
	_ok(Global.total_time >= 500.0 and Global.total_time < 510.0, "statistiky: celkový čas po Pokračovat (%.1f)" % Global.total_time)
	_ok(Global.stage_time >= 60.0 and Global.stage_time < 70.0 and Global.stage_deaths == 2 and Global.stage_kills == 3, "statistiky: rozehraná kapitola pokračuje (%.1f s, %d smrti, %d zabití)" % [Global.stage_time, Global.stage_deaths, Global.stage_kills])
	SaveManager.progress.crystals = {}
	SaveManager.record_crystal(root.get_tree().get_nodes_in_group("collectibles").filter(func(c): return current_scene.is_ancestor_of(c))[0].id)
	Global.finish_stage("KAPITOLA 1", 7, "")
	_ok(Global.completed_stages.size() == 2 and Global.last_stage_result.crystals == 1, "statistiky: prolog zůstal a krystal ze záznamů se počítá")
	var screen = load("res://ui/grand_summary_screen.tscn").instantiate()
	root.add_child(screen)
	_ok(screen.total_crystals_val.text.begins_with("3 / 10"), "souhrn: krystaly jsou součet kapitol (%s)" % screen.total_crystals_val.text)
	for i in 7: # všech 9 řádků (prolog, 7 kapitol, boss) se musí vejít na obrazovku
		Global.completed_stages.append({"title": "KAPITOLA", "crystals": 1, "max_crystals": 12})
	screen._populate_grand_summary()
	await _frames(3)
	_ok(screen.get_node("CenterContainer/Panel").size.y <= 180.0, "souhrn: panel s 9 řádky se vejde na 180 px (%.0f)" % screen.get_node("CenterContainer/Panel").size.y)
	screen.queue_free()
	Global.load_stats({"deaths": 4.0, "kills": 5.0})
	_ok(Global.death_count == 4 and Global.total_time == 0.0 and Global.completed_stages.is_empty(), "statistiky: starší uložená hra bez časů se načte")
	change_scene_to_file("res://main_menu.tscn")
	await _load("res://main_menu.tscn")
	Global.total_time = 99.0
	current_scene._start_level("res://levels/c1/chapter1.tscn")
	await _load("res://levels/c1/chapter1.tscn")
	_ok(Global.total_time < 10.0 and Global.stage_time < 10.0, "statistiky: výběr kapitoly začíná od nuly")

func _check(path: String):
	var label: String = path.get_file()
	# Hráč přišel z předchozí kapitoly s prázdným batohem (LevelEnd nastaví přenášený stav)
	Global.has_persistent_player = true
	Global.persistent_player_inventory = []
	change_scene_to_file(path)
	await _load(path)
	var player = current_scene.get_node("Player")
	_ok(_ids(player.grid_inventory).is_empty(), "%s: batoh se při vstupu sám nenaplní %s" % [label, _ids(player.grid_inventory)])
	_ok(SaveManager.load_game_data().get("current_scene") == path, "%s: příchod do kapitoly uloží hru" % label)
	var is_chapter: bool = current_scene.get("rooms") != null # kořen Chapter (třídy autoloadů tu nejsou známé)
	var chests: Array = root.get_tree().get_nodes_in_group("chests").filter(func(c): return current_scene.is_ancestor_of(c))
	if is_chapter and not current_scene.start_items.is_empty():
		var supply = current_scene.find_child("SupplyChest", true, false)
		_ok(supply != null and _ids(supply.inventory) == Array(current_scene.start_items), "%s: startovní předměty leží v truhle u startu" % label)

	if is_chapter: # ruční uložení uprostřed kapitoly
		current_scene.teleport_to(current_scene.rooms[3].room_id)
		await _frames(2)

	# Checkpoint u starých levelů: přechod do jiné místnosti uloží po prvním bezpečném přistání
	if not is_chapter:
		var cam = player.camera
		var other: Vector2i = cam.valid_rooms.filter(func(r): return cam._group_of(r) != cam.current_group)[0]
		var target := Vector2(other) * Vector2(cam.ROOM_WIDTH, cam.ROOM_HEIGHT) + Vector2(100, 60)
		player.global_position = target
		cam._transition_to_room(other)
		player.spawn_point = target # jako první bezpečné přistání
		player.awaiting_room_spawn = false
		await process_frame
		await process_frame
		var d: Dictionary = SaveManager.load_game_data()
		_ok(Vector2(d.player.spawn_point_x, d.player.spawn_point_y) == player.spawn_point, "%s: vstup do další místnosti uloží checkpoint" % label)

	# Hráč si vezme vše z truhel, ručně uloží v pauze, odejde do menu a dá Pokračovat
	player.grid_inventory.clear()
	player.grid_inventory.add_item_auto(ItemData.create("mine_key"))
	for c in chests:
		c.inventory.clear()
	var spawn: Vector2 = player.spawn_point
	player.get_node("CanvasLayer/PauseMenu")._on_save_pressed()
	change_scene_to_file("res://main_menu.tscn")
	await _load("res://main_menu.tscn")
	current_scene._on_continue_pressed()
	await _load(path)
	_ok(current_scene.scene_file_path == path, "%s: Pokračovat načte stejnou scénu (%s)" % [label, current_scene.scene_file_path])
	var p2 = current_scene.get_node("Player")
	_ok(p2.global_position.distance_to(spawn) < 24.0, "%s: Pokračovat vrátí hráče na uložené místo %s (je %s)" % [label, spawn, p2.global_position])
	_ok(_ids(p2.grid_inventory) == ["mine_key"], "%s: batoh z uložené hry %s" % [label, _ids(p2.grid_inventory)])
	var refilled: Array = root.get_tree().get_nodes_in_group("chests").filter(func(c): return current_scene.is_ancestor_of(c) and not c.inventory.items.is_empty())
	_ok(refilled.is_empty(), "%s: vybrané truhly zůstanou po Pokračovat prázdné (%d plných)" % [label, refilled.size()])
