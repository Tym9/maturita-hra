extends SceneTree

## Zvuk (autoload Audio): každý `Audio.play("…")` v kódu má svůj soubor v assets/audio/sfx, každá skladba ze
## SCENE_MUSIC existuje; kapitola pustí svou hudbu, souboj s minibossem přepne na "boss" a výhra vrátí hudbu kapitoly;
## hlasitost z posuvníku v pauze hned platí a ukládá se do settings.cfg. Zálohuje a vrací user://save.json, progress.json a settings.cfg.
## Spuštění: godot --headless --path . -s res://test/test_audio.gd

var fails := 0
var Audio: Node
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
	FileAccess.open(path, FileAccess.WRITE).store_string(content)

func _scripts(dir: String, out: Array):
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".gd"):
			out.append(dir.path_join(f))
	for d in DirAccess.get_directories_at(dir):
		if not d.begins_with(".") and d not in ["graphify-out", "assets", "levels", "test", "x"]:
			_scripts(dir.path_join(d), out)

func _load(path: String):
	change_scene_to_file(path)
	for i in 120:
		await process_frame
		if current_scene and current_scene.scene_file_path == path:
			break
	for i in 4:
		await process_frame

func _init():
	call_deferred("_run")

func _run():
	Audio = root.get_node("Audio")
	SaveManager = root.get_node("SaveManager")
	var backups := {}
	for p in [SaveManager.SAVE_PATH, SaveManager.PROGRESS_PATH, "user://settings.cfg"]:
		backups[p] = _read(p)

	# --- Soubory ---
	_ok(AudioServer.get_bus_index("Music") > 0 and AudioServer.get_bus_index("SFX") > 0, "Sběrnice Music a SFX existují")
	var files: Array = []
	_scripts("res://", files)
	var re := RegEx.create_from_string("Audio\\.play\\(\"([a-z_]+)\"")
	var names := {}
	for f in files:
		for m in re.search_all(FileAccess.get_file_as_string(f)):
			names[m.get_string(1)] = f
	var missing: Array = names.keys().filter(func(n): return not ResourceLoader.exists(Audio.SFX_DIR + n + ".ogg"))
	_ok(names.size() >= 30 and missing.is_empty(), "%d zvuků v kódu, každý má soubor (chybí: %s)" % [names.size(), missing])
	var tracks: Array = Audio.SCENE_MUSIC.values().filter(func(t): return t != "") + ["boss"]
	var no_track: Array = tracks.filter(func(t): return not ResourceLoader.exists(Audio.MUSIC_DIR + t + ".ogg"))
	_ok(no_track.is_empty(), "Všechny skladby existují (chybí: %s)" % [no_track])

	# --- Hudba ---
	Audio.music("c3")
	Audio.music("c3")
	_ok(Audio.current_track() == "c3", "music(\"c3\") hraje c3, druhé volání ji nepřeruší")
	Audio.music("")
	_ok(Audio.current_track() == "", "music(\"\") = ticho")

	SaveManager.reset_progress()
	await _load("res://levels/c1/chapter1.tscn")
	_ok(Audio.current_track() == "c1" and Audio.chapter_track == "c1", "Kapitola 1 pustí svou hudbu (%s)" % Audio.current_track())
	current_scene.teleport_to("c1_c04")
	for i in 6:
		await physics_frame
	var bosses: Array = root.get_tree().get_nodes_in_group("enemies").filter(func(e): return e.has_method("start_fight")) # bez jména třídy: v -s režimu by se MiniBoss kompiloval dřív než autoloady
	_ok(bosses.size() == 1, "V c1_c04 je miniboss")
	if bosses.size() == 1:
		var boss = bosses[0]
		boss.start_fight()
		_ok(Audio.current_track() == "boss", "Začátek souboje přepne na bossovou hudbu")
		boss.damage(boss.max_hp)
		_ok(Audio.current_track() == "c1", "Výhra vrátí hudbu kapitoly")

	# --- Hlasitost ---
	Audio.set_volume("Music", 0.35)
	var cfg := ConfigFile.new()
	cfg.load("user://settings.cfg")
	_ok(is_equal_approx(Audio.get_volume("Music"), 0.35) and is_equal_approx(cfg.get_value("audio", "music", -1.0), 0.35), "Hlasitost hudby 35 % platí a je uložená v settings.cfg")
	Audio.set_volume("SFX", 0.0)
	_ok(AudioServer.is_bus_mute(AudioServer.get_bus_index("SFX")), "Efekty na 0 % = ztlumená sběrnice")
	Audio.set_volume("SFX", 2.0)
	_ok(is_equal_approx(Audio.get_volume("SFX"), 1.0) and not AudioServer.is_bus_mute(AudioServer.get_bus_index("SFX")), "Víc než 100 % se ořízne na 100 %, sběrnice hraje")
	var pause_menu = current_scene.get_node("Player/CanvasLayer/PauseMenu")
	var slider: HSlider = pause_menu.find_child("VolumeMusic", true, false)
	_ok(slider != null, "V pauze je posuvník hlasitosti hudby")
	if slider:
		slider.value = 0.6
		_ok(is_equal_approx(Audio.get_volume("Music"), 0.6), "Posunutí posuvníku změní hlasitost hudby")

	for p in backups:
		_restore(p, backups[p])
	print("FAILS: ", fails)
	quit(1 if fails else 0)
