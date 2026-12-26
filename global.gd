extends Node

## Globální správce statistik a stavu etap (Celeste-style per-chapter & total metrics).

# Systém místností kapitoly (mechanics/chapter.gd); pro dialogy a spouštěče událostí
signal room_entered(room_id: String)
signal room_exited(room_id: String)
# Po respawnu hráče: nepřátelé, plošiny a nesebrané krystaly se vrátí do výchozího stavu
signal room_reset

# Celkové statistiky napříč celou hrou
var death_count: int = 0:
	set(val):
		if val > death_count and stage_active:
			stage_deaths += (val - death_count)
		death_count = val

var kill_count: int = 0:
	set(val):
		if val > kill_count and stage_active:
			stage_kills += (val - kill_count)
		kill_count = val

var pill_count: int = 0 # spolknuté pilulky za celou hru: Kvidovy ceny, epilog, souhrn (PLAN_EXTRAS 10)
const PILLS_REGULAR := 5 # od kolika je hráč Kvidův stálý zákazník (a platí víc)
const PILLS_HOOKED := 12 # od kolika si toho v epilogu všimne Nela
const KILLS_PEACEFUL := 20 # do kolika prošel hráč hlídkami potichu (sedm minibossů a Správce padnout musí)
const KILLS_RUTHLESS := 80

var total_time: float = 0.0

# Přenášení stavu hráče a inventáře mezi kapitolami
var persistent_player_inventory: Array = []
var persistent_player_health: int = 100
var persistent_player_max_health: int = 100
var persistent_player_crystals: int = 0
var persistent_collected_crystal_ids: Array[String] = []
var has_persistent_player: bool = false

# Statistika aktuální probíhající etapy
var current_stage_index: int = 1
var current_stage_title: String = "ETAPA 1: STARÉ DÍLNY"
var stage_time: float = 0.0
var stage_deaths: int = 0
var stage_kills: int = 0
var stage_crystals: int = 0
var stage_max_crystals: int = 5
var stage_active: bool = false
var pending_next_scene: String = ""

# Poslední dokončená etapa (data pro zobrazení na obrazovce po dokončení etapy)
var last_stage_result: Dictionary = {}

# Historie všech dokončených etap (pro závěrečnou celkovou tabulku)
var completed_stages: Array[Dictionary] = []

# Rozehraná kapitola z uložené hry; start_stage() ji po Pokračovat použije místo nul
var resumed_stage: Dictionary = {}

var last_detected_scene_path: String = ""

# Nastavení hry (ukládá se do user://settings.cfg)
const SETTINGS_PATH = "user://settings.cfg"
const GRAB_BUTTON = 0 # Celeste: držení zdi jen se stisknutým Grab (Shift)
const GRAB_AUTO = 1   # přilepení ke zdi automaticky při dotyku
var grab_mode: int = GRAB_BUTTON:
	set(val):
		grab_mode = val
		var cfg = ConfigFile.new()
		cfg.load(SETTINGS_PATH)
		cfg.set_value("controls", "grab_mode", val)
		cfg.save(SETTINGS_PATH)

var fullscreen := true # projekt startuje přes celou obrazovku (display/window/size/mode)

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	var cfg = ConfigFile.new()
	if cfg.load(SETTINGS_PATH) == OK:
		grab_mode = cfg.get_value("controls", "grab_mode", GRAB_BUTTON)
		if cfg.has_section_key("video", "fullscreen"): # bez uložené volby nechá okno, jak ho nastavil projekt (i editor)
			fullscreen = cfg.get_value("video", "fullscreen")
			_apply_fullscreen()

func grab_mode_label() -> String:
	return "Lezení: %s (Grab)" % (Pad.button("LT") if Pad.active else "Shift") if grab_mode == GRAB_BUTTON else "Lezení: Automaticky"

func toggle_grab_mode():
	grab_mode = GRAB_AUTO if grab_mode == GRAB_BUTTON else GRAB_BUTTON

func fullscreen_label() -> String:
	return "Celá obrazovka: " + ("Ano" if fullscreen else "Ne")

## F11 nebo tlačítko v Nastavení: přepne celou obrazovku / okno a volbu uloží.
func toggle_fullscreen():
	fullscreen = not fullscreen
	_apply_fullscreen()
	var cfg = ConfigFile.new()
	cfg.load(SETTINGS_PATH)
	cfg.set_value("video", "fullscreen", fullscreen)
	cfg.save(SETTINGS_PATH)

func _apply_fullscreen():
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)

## Cheaty na předvádění (jako Cheat Mode v Celeste, tam tajná kombinace v prologu): kód ↑ ↑ ↓ ↓ ← → ← → B A
## kdekoli (menu, hra, pauza) je zapne / vypne. Hráče nic nezraní ani nezabije (kromě pádu do propasti),
## má nekonečnou výdrž a dashe, hasák / cívka / hák fungují i bez předmětu a v kapitole F1 ukáže id místností,
## F2 / Shift+F2 skočí na další / předchozí místnost. Neukládá se: po spuštění hry jsou vypnuté.
const CHEAT_CODE: Array[Key] = [KEY_UP, KEY_UP, KEY_DOWN, KEY_DOWN, KEY_LEFT, KEY_RIGHT, KEY_LEFT, KEY_RIGHT, KEY_B, KEY_A]
var cheats := false
var _cheat_step := 0
var _cheat_label: Label

func _input(event):
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	if event.keycode == KEY_F11: # celá obrazovka / okno
		toggle_fullscreen()
	if event.keycode == CHEAT_CODE[_cheat_step]:
		_cheat_step += 1
	elif _cheat_step != 2 or event.keycode != KEY_UP: # ↑ ↑ ↑ nechá rozepsané poslední dvě ↑
		_cheat_step = int(event.keycode == KEY_UP)
	if _cheat_step == CHEAT_CODE.size():
		_cheat_step = 0
		toggle_cheats()

func toggle_cheats():
	cheats = not cheats
	Audio.play("checkpoint" if cheats else "error")
	if not _cheat_label:
		var layer := CanvasLayer.new()
		layer.layer = 100
		_cheat_label = Label.new()
		_cheat_label.text = "CHEATY · F2 / Shift+F2 místnost"
		_cheat_label.add_theme_font_size_override("font_size", 6)
		_cheat_label.add_theme_color_override("font_color", Color(0.4, 1.0, 0.9))
		_cheat_label.add_theme_color_override("font_outline_color", Color.BLACK)
		_cheat_label.add_theme_constant_override("outline_size", 2)
		layer.add_child(_cheat_label)
		add_child(layer)
		_cheat_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE, 2) # až ve stromu: velikost podle písma
	_cheat_label.visible = cheats

func _process(delta):
	# Automatická detekce načtené úrovně
	var current_scene = get_tree().current_scene
	if current_scene and is_instance_valid(current_scene):
		var path = current_scene.scene_file_path
		if path != last_detected_scene_path and not path.is_empty():
			last_detected_scene_path = path
			_on_scene_changed(path)
	
	if stage_active:
		stage_time += delta
		total_time += delta

func _on_scene_changed(path: String):
	Audio.on_scene(path)
	match path:
		"res://levels/c0/chapter0.tscn":
			start_stage(0, "PROLOG: NA POVRCHU", 3)
		"res://levels/c1/chapter1.tscn":
			start_stage(1, "KAPITOLA 1: ZÁKLADNA ODBOJE", 7)
		"res://levels/c2/chapter2.tscn":
			start_stage(2, "KAPITOLA 2: SMALLVILLE", 12)
		"res://levels/c3/chapter3.tscn":
			start_stage(3, "KAPITOLA 3: PARNÍ MĚSTO", 12)
		"res://levels/c4/chapter4.tscn":
			start_stage(4, "KAPITOLA 4: SEVERNÍ STĚNA", 12)
		"res://levels/c5/chapter5.tscn":
			start_stage(5, "KAPITOLA 5: SLÉVÁRNA", 12)
		"res://levels/c6/chapter6.tscn":
			start_stage(6, "KAPITOLA 6: KRYSTALOVÉ DOLY", 12)
		"res://levels/c7/chapter7.tscn":
			start_stage(7, "KAPITOLA 7: TĚŽEBNÍ KOMPLEX", 12)
		"res://level1.tscn": # staré úrovně 1-3 mimo kampaň (testy je používají jako přípravek)
			start_stage(5, "KAPITOLA 5: STARÉ DÍLNY", 5)
		"res://level2.tscn":
			start_stage(6, "KAPITOLA 6: KRYSTALOVÉ DOLY", 3)
		"res://level3.tscn":
			start_stage(7, "KAPITOLA 7: PŘEDPOLÍ REAKTORU", 3)
		"res://boss_room.tscn":
			start_stage(8, "SÁL REAKTORU: SPRÁVCE", 0)
		"res://ui/stage_clear_screen.tscn":
			stage_active = false
		"res://main_menu.tscn":
			stage_active = false
		_:
			return # jiná scéna (test) nic neukládá
	if stage_active:
		SaveManager.save_game() # příchod do kapitoly = checkpoint (i po Pokračovat, uloží totéž)

func start_stage(stage_idx: int, title: String = "", max_crystals: int = 5):
	current_stage_index = stage_idx
	current_stage_title = title if not title.is_empty() else ("ETAPA " + str(stage_idx))
	stage_time = 0.0
	stage_deaths = 0
	stage_kills = 0
	stage_crystals = 0
	stage_max_crystals = max_crystals
	if int(resumed_stage.get("index", -1)) == stage_idx:
		stage_time = float(resumed_stage.get("time", 0.0))
		stage_deaths = int(resumed_stage.get("deaths", 0))
		stage_kills = int(resumed_stage.get("kills", 0))
	resumed_stage = {}
	stage_active = true

## Statistiky do uložené hry (SaveManager), aby závěrečná tabulka platila i po Pokračovat.
func stats_to_save() -> Dictionary:
	return {
		"deaths": death_count,
		"kills": kill_count,
		"pills": pill_count,
		"total_time": total_time,
		"completed_stages": completed_stages,
		"stage": {"index": current_stage_index, "time": stage_time, "deaths": stage_deaths, "kills": stage_kills}
	}

## Starší uložené hry mají jen smrti a zabití, zbytek začne od nuly.
func load_stats(stats: Dictionary):
	death_count = int(stats.get("deaths", 0))
	kill_count = int(stats.get("kills", 0))
	pill_count = int(stats.get("pills", 0))
	total_time = float(stats.get("total_time", 0.0))
	completed_stages.assign(stats.get("completed_stages", []))
	resumed_stage = stats.get("stage", {})

func finish_stage(title: String, max_crystals: int, next_scene: String):
	stage_active = false
	pending_next_scene = next_scene
	# Podle trvalých záznamů: krystal sebraný po posledním uložení se po Pokračovat neztratí
	stage_crystals = maxi(stage_crystals, CollectibleCrystal.scene_stats(get_tree()).got)

	# Bezpečnostní pojistka: pokud stav ještě nebyl uložen, uložíme hráče ze scény
	if not has_persistent_player:
		var players = get_tree().get_nodes_in_group("player")
		if players.size() > 0:
			save_player_state(players[0])

	var result = {
		"stage_index": current_stage_index,
		"title": title if not title.is_empty() else current_stage_title,
		"time": stage_time,
		"deaths": stage_deaths,
		"kills": stage_kills,
		"crystals": stage_crystals,
		"max_crystals": max_crystals,
		"next_scene": next_scene
	}
	last_stage_result = result
	
	# Uložení do historie pro závěrečnou celkovou tabulku
	var found = false
	for i in range(completed_stages.size()):
		if completed_stages[i]["stage_index"] == current_stage_index:
			completed_stages[i] = result
			found = true
			break
	if not found:
		completed_stages.append(result)
	
	print("[Global] Etapa dokončena: ", result["title"], " | Čas: ", format_time(result["time"]), " | Krystaly: ", result["crystals"], "/", result["max_crystals"], " | Smrti: ", result["deaths"])

func save_player_state(player: CharacterBody2D):
	if not is_instance_valid(player):
		return
	if player.has_method("get_inventory_save_data"):
		persistent_player_inventory = player.get_inventory_save_data()
	persistent_player_health = player.health
	persistent_player_max_health = player.max_health
	persistent_player_crystals = player.crystals
	persistent_collected_crystal_ids.clear()
	for cid in player.collected_crystal_ids:
		persistent_collected_crystal_ids.append(str(cid))
	has_persistent_player = true
	print("[Global] Stav hráče uložen pro přenos do další kapitoly (položek v inventáři: ", persistent_player_inventory.size(), ").")

func load_player_state(player: CharacterBody2D):
	if not has_persistent_player:
		return
	if player.has_method("load_inventory_save_data"):
		player.load_inventory_save_data(persistent_player_inventory)
	player.health = persistent_player_health
	player.max_health = persistent_player_max_health
	player.crystals = persistent_player_crystals
	player.collected_crystal_ids.clear()
	for cid in persistent_collected_crystal_ids:
		player.collected_crystal_ids.append(str(cid))
	if player.has_method("_init_ui"):
		player._init_ui()
	print("[Global] Stav hráče úspěšně načten z předchozí kapitoly.")

func on_player_died():
	death_count += 1

func on_enemy_killed():
	kill_count += 1

func on_crystal_collected(amount: int = 1):
	if stage_active:
		stage_crystals += amount

func format_time(seconds: float) -> String:
	var total_sec = int(floor(seconds))
	var minutes = total_sec / 60
	var sec = total_sec % 60
	var millis = int((seconds - float(total_sec)) * 10.0)
	return "%02d:%02d.%01d" % [minutes, sec, millis]

func reset_all_stats():
	death_count = 0
	kill_count = 0
	pill_count = 0
	total_time = 0.0
	current_stage_index = 1
	current_stage_title = "ETAPA 1: STARÉ DÍLNY"
	stage_time = 0.0
	stage_deaths = 0
	stage_kills = 0
	stage_crystals = 0
	stage_max_crystals = 5
	stage_active = false
	last_detected_scene_path = ""
	last_stage_result.clear()
	completed_stages.clear()
	resumed_stage = {}
	persistent_player_inventory.clear()
	persistent_player_health = 100
	persistent_player_max_health = 100
	persistent_player_crystals = 0
	persistent_collected_crystal_ids.clear()
	has_persistent_player = false
