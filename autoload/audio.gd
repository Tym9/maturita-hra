extends Node

## Zvuk hry (autoload `Audio`): efekty a hudba na pozadí. Zdroje a licence: assets/audio/SOURCES.md.
## Efekt: `Audio.play("jump")` přehraje res://assets/audio/sfx/jump.ogg (výška lehce náhodná, ať to nezní pořád stejně).
## Hudba: `Audio.music("c3")` plynule přejde na res://assets/audio/music/c3.ogg (hraje dokola), "" = ticho.
## Hudbu kapitoly nastaví `on_scene` (volá Global při změně scény); miniboss ji na souboj přepne na "boss" a pak vrátí.
## Hlasitost hudby a efektů zvlášť (sběrnice Music / SFX), ukládá se do user://settings.cfg, sekce [audio].

const SFX_DIR := "res://assets/audio/sfx/"
const MUSIC_DIR := "res://assets/audio/music/"
const FADE := 0.8
const SILENT_DB := -40.0
## Hudba podle scény. Scéna, která tu není (testovací úrovně, okna), hudbu nemění.
const SCENE_MUSIC := {
	"res://main_menu.tscn": "menu",
	"res://levels/c0/chapter0.tscn": "c1",
	"res://levels/c1/chapter1.tscn": "c1",
	"res://levels/c2/chapter2.tscn": "c2",
	"res://levels/c3/chapter3.tscn": "c3",
	"res://levels/c4/chapter4.tscn": "c4",
	"res://levels/c5/chapter5.tscn": "c5",
	"res://levels/c6/chapter6.tscn": "c6",
	"res://levels/c7/chapter7.tscn": "c7",
	"res://boss_room.tscn": "final_boss",
	"res://ui/stage_clear_screen.tscn": "",
	"res://ui/epilogue.tscn": "ending",
	"res://ui/grand_summary_screen.tscn": "ending",
}
## Efekty, které hrají často nebo jsou ostré, o kolik dB tišeji.
const QUIET := {"land": -10.0, "ui_move": -8.0, "dialogue_next": -6.0, "melee": -4.0, "shot": -4.0, "gate_close": -2.0}

var music_volume := 0.8
var sfx_volume := 1.0
var chapter_track := ""
var _track := ""
var _music: Array[AudioStreamPlayer] = [] # dva přehrávače kvůli prolnutí
var _active := 0
var _fade: Tween
var _pool: Array[AudioStreamPlayer] = []
var _next := 0
var _cache := {}
var _last := {}
var _ui_ok: Callable

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS # hudba a zvuky menu hrají i v pauze
	for bus in ["Music", "SFX"]:
		if AudioServer.get_bus_index(bus) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
			AudioServer.set_bus_send(AudioServer.bus_count - 1, "Master")
	for i in 2:
		_music.append(_player("Music"))
	for i in 12:
		_pool.append(_player("SFX"))
	var cfg := ConfigFile.new()
	cfg.load(Global.SETTINGS_PATH)
	music_volume = cfg.get_value("audio", "music", music_volume)
	sfx_volume = cfg.get_value("audio", "sfx", sfx_volume)
	_apply_volumes()
	# zvuky menu bez úprav každého okna: posun výběru a stisk libovolného tlačítka
	get_viewport().gui_focus_changed.connect(func(_c): play("ui_move"))
	_ui_ok = play.bind("ui_ok")
	get_tree().node_added.connect(func(n: Node):
		if n is BaseButton and not n.pressed.is_connected(_ui_ok):
			n.pressed.connect(_ui_ok))

func _player(bus: String) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.bus = bus
	add_child(p)
	return p

## Přehraje efekt sfx/<name>.ogg (12 hlasů najednou, nejstarší se přeruší).
func play(sfx_name: String, volume_db: float = 0.0, pitch: float = 1.0):
	var stream := _load(SFX_DIR + sfx_name + ".ogg")
	var now := Time.get_ticks_msec()
	if stream == null or now - int(_last.get(sfx_name, -1000)) < 40: # stejný zvuk ve stejné chvíli (vějíř střel, dvě brány) jen jednou
		return
	_last[sfx_name] = now
	var p := _pool[_next]
	_next = (_next + 1) % _pool.size()
	p.stream = stream
	p.volume_db = volume_db + QUIET.get(sfx_name, 0.0)
	p.pitch_scale = pitch * randf_range(0.95, 1.05)
	p.play()

## Plynule přejde na skladbu music/<track>.ogg; "" hudbu ztlumí. Stejná skladba hraje dál bez přerušení.
func music(track: String):
	if track == _track:
		return
	_track = track
	if _fade:
		_fade.kill()
	var old := _music[_active]
	_active = 1 - _active
	var cur := _music[_active]
	cur.stop() # mohl ještě doznívat z přerušeného přechodu
	_fade = create_tween().set_parallel()
	if old.playing:
		_fade.tween_property(old, "volume_db", SILENT_DB, FADE)
	var stream := _load(MUSIC_DIR + track + ".ogg") if not track.is_empty() else null
	if stream:
		stream.loop = true
		cur.stream = stream
		cur.volume_db = SILENT_DB
		cur.play()
		_fade.tween_property(cur, "volume_db", 0.0, FADE)
	_fade.chain().tween_callback(old.stop)

func current_track() -> String:
	return _track

## Global hlásí novou scénu: kapitola, menu nebo boss si přepne svou hudbu.
func on_scene(path: String):
	if SCENE_MUSIC.has(path):
		chapter_track = SCENE_MUSIC[path]
		music(chapter_track)

func get_volume(bus: String) -> float:
	return music_volume if bus == "Music" else sfx_volume

## Posuvník v pauze: hlasitost 0–1 hned platí a uloží se. U efektů cvakne, ať je nová hlasitost slyšet.
func set_volume(bus: String, value: float):
	value = clampf(value, 0.0, 1.0)
	if bus == "Music":
		music_volume = value
	else:
		sfx_volume = value
		play("ui_move", 8.0) # QUIET ho jinak ztlumí
	_apply_volumes()
	var cfg := ConfigFile.new()
	cfg.load(Global.SETTINGS_PATH)
	cfg.set_value("audio", "music", music_volume)
	cfg.set_value("audio", "sfx", sfx_volume)
	cfg.save(Global.SETTINGS_PATH)

func _apply_volumes():
	for bus in ["Music", "SFX"]:
		var v := music_volume if bus == "Music" else sfx_volume
		var idx := AudioServer.get_bus_index(bus)
		AudioServer.set_bus_mute(idx, v <= 0.01)
		AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(v, 0.01)))

func _load(path: String) -> AudioStream:
	if not _cache.has(path):
		_cache[path] = load(path) if ResourceLoader.exists(path) else null
		if _cache[path] == null:
			push_warning("Chybí zvuk: " + path)
	return _cache[path]
