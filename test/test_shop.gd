extends SceneTree

## Krystaly jako měna + krámky kramáře Kvida (PLAN_EXTRAS B + C):
## peněženka = sebrané krystaly (velký 5) − utracené, utrácení nemění sbírku; v každé kapitole c1–c7 stojí jeden Kvido;
## první [X] = jeho věty a pak krám, další [X] rovnou krám; nákup jde do batohu, bez krystalů / s plným batohem / se 3 lékárničkami nic,
## hra během nákupu stojí, Esc krám zavře (pauza se neotevře). Zálohuje a vrací user://save.json a progress.json.
## Spuštění: godot --headless --path . -s res://test/test_shop.gd

const CHAPTERS := ["res://levels/c1/chapter1.tscn", "res://levels/c2/chapter2.tscn", "res://levels/c3/chapter3.tscn",
	"res://levels/c4/chapter4.tscn", "res://levels/c5/chapter5.tscn", "res://levels/c6/chapter6.tscn", "res://levels/c7/chapter7.tscn"]

var fails := 0
var SaveManager: Node
var DialogueManager: Node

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

func _load(path: String):
	change_scene_to_file(path)
	for i in 120:
		await process_frame
		if current_scene and current_scene.scene_file_path == path:
			break
	for i in 4:
		await physics_frame

func _key(code: Key):
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.pressed = true
	root.push_input(ev)

func _shops() -> Array:
	return root.get_tree().get_nodes_in_group("shopkeepers").filter(func(s): return current_scene.is_ancestor_of(s))

func _key_blocks(room_id: String) -> Array:
	return current_scene._find(room_id).get_children().filter(func(n): return n.is_in_group("key_blocks") and not n.is_queued_for_deletion())

func _init():
	call_deferred("_run")

func _run():
	SaveManager = root.get_node("SaveManager")
	DialogueManager = root.get_node("DialogueManager")
	var save_backup := _read(SaveManager.SAVE_PATH)
	var progress_backup := _read(SaveManager.PROGRESS_PATH)

	# --- Peněženka ---
	SaveManager.reset_progress()
	for id in ["t_1", "t_2", "t_3", "t_4"]:
		SaveManager.record_crystal(id)
	SaveManager.record_crystal("t_g", true)
	_ok(SaveManager.wallet() == 9, "4 krystaly + velký (5) = 9 k utracení (je %d)" % SaveManager.wallet())
	_ok(SaveManager.spend(3) and SaveManager.wallet() == 6, "Utratit 3 -> zbývá 6")
	_ok(not SaveManager.spend(7) and SaveManager.wallet() == 6, "Víc, než je v peněžence, se utratit nedá")
	_ok(SaveManager.progress.crystals.size() == 4 and SaveManager.has_crystal("t_1"), "Utrácení nemění sbírku (4 krystaly zůstávají)")
	var saved: Dictionary = JSON.parse_string(_read(SaveManager.PROGRESS_PATH))
	_ok(int(saved.get("wallet", {}).get("spent", -1)) == 3, "Utracené krystaly se hned zapíší do progress.json")

	# --- Kvido v každé kapitole ---
	for path in CHAPTERS:
		await _load(path)
		var shops := _shops()
		_ok(shops.size() == 1 and "health_pack" in shops[0].stock and "mine_key" in shops[0].stock, "%s: jeden Kvido s lékárničkou a klíčem (%d)" % [path.get_file(), shops.size()])

	# --- Nákup v c7 (poslední načtená kapitola) ---
	var shop = _shops()[0]
	var player = current_scene.get_node("Player")
	var room_id: String = shop.get_parent().room_id
	current_scene.teleport_to(room_id)
	for i in 4:
		await physics_frame
	DialogueManager.close_dialogue() # hlášení u vstupu do místnosti
	player.global_position = shop.global_position + Vector2(-12, 0)
	for i in 6:
		await physics_frame
	_ok(shop.nearby_player == player, "Hráč u Kvida (%s) je v jeho dosahu" % room_id)
	player.grid_inventory.clear()

	shop.talk()
	_ok(DialogueManager.is_active and shop.window == null, "První [X]: Kvido nejdřív mluví")
	DialogueManager.close_dialogue()
	await process_frame
	await process_frame
	var w = shop.window
	_ok(w != null and paused, "Po jeho větách se otevře krám a hra stojí")
	_ok(w.buy("health_pack") and SaveManager.wallet() == 3 and player.grid_inventory.has_item("health_pack"), "Nákup lékárničky: -3 krystaly, je v batohu")
	_ok(w.buy("health_pack") and SaveManager.wallet() == 0, "Druhá lékárnička za poslední 3 krystaly")
	var count: int = player.grid_inventory.items.filter(func(e): return e["data"].id == "health_pack").size()
	_ok(not w.buy("health_pack") and count == 2 and SaveManager.wallet() == 0, "Bez krystalů se nekoupí nic")
	SaveManager.record_crystal("t_g2", true) # +5
	_ok(w.buy("health_pack") and SaveManager.wallet() == 2, "Třetí lékárnička se ještě prodá")
	SaveManager.record_crystal("t_g3", true) # +5
	count = player.grid_inventory.items.filter(func(e): return e["data"].id == "health_pack").size()
	_ok(not w.buy("health_pack") and count == 3 and SaveManager.wallet() == 7, "Čtvrtou lékárničku krám neprodá (limit 3 v batohu), krystaly zůstanou")
	while player.grid_inventory.add_item_auto(ItemData.create("stim_pill")): # 1x1: batoh je pak opravdu plný
		pass
	_ok(not w.buy("stim_pill") and SaveManager.wallet() == 7, "S plným batohem se nekoupí a krystaly zůstanou")
	_key(KEY_ESCAPE)
	await process_frame
	await process_frame
	var pause_menu = player.get_node("CanvasLayer/PauseMenu")
	_ok(shop.window == null and not paused and not pause_menu.visible, "Esc zavře krám, hra běží a pauza se neotevře")

	shop.talk()
	_ok(not DialogueManager.is_active and shop.window != null and paused, "Další [X]: rovnou krám, bez řečí")
	shop.window.close()
	await process_frame
	_ok(not paused, "Zavřený krám pustí hru")

	# --- Koupený klíč: odemkne zámek s krystalem, spotřebuje se a odemčení se pamatuje ---
	current_scene.teleport_to("c7_b02")
	for i in 4:
		await physics_frame
	var block = _key_blocks("c7_b02")[0]
	var other = _key_blocks("c7_c02")[0]
	player.grid_inventory.clear()
	other._check_for_key(player)
	_ok(not other.is_unlocked, "Bez klíče zámek zůstane zamčený")
	player.grid_inventory.add_item_auto(ItemData.create("mine_key"))
	block._check_for_key(player)
	_ok(block.is_unlocked and not player.grid_inventory.has_item("mine_key") and SaveManager.get_flag(block._flag()),
		"Klíč z batohu odemkne zámek v c7_b02, spotřebuje se a odemčení se uloží (%s)" % block._flag())
	var old_scene = current_scene
	change_scene_to_file(CHAPTERS[-1])
	while current_scene == old_scene or current_scene == null:
		await process_frame
	for i in 4:
		await physics_frame
	var room = current_scene._find("c7_b02")
	var leftovers: Array = room.get_children().filter(func(n): return n.is_in_group("key_blocks") or n.has_method("start_unlock"))
	_ok(leftovers.is_empty(), "Po novém načtení je zámek pryč i s klíčem místnosti (%s)" % [leftovers])
	_ok(_key_blocks("c7_c02").size() == 1, "Jiný zámek zůstal zamčený")

	_restore(SaveManager.SAVE_PATH, save_backup)
	_restore(SaveManager.PROGRESS_PATH, progress_backup)
	print("FAILS: ", fails)
	quit(1 if fails else 0)
