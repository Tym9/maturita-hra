extends Node

## Záznam pro testování s lidmi (jen testovací verze, Chapter.SHOW_ROOM_NUMBER): za každý pobyt v místnosti jeden řádek
## CSV: kdy; místnost; sekundy; smrti; kde. „Kde“ = sloupec:řádek dlaždice jako v LEVEL_cN.md. Žádné osobní údaje.
## V exportu leží soubor vedle hry, aby ho tester našel a poslal; když tam nejde zapisovat, a při vývoji, v user://.

const FILE_NAME := "prubeh_hry.csv"

var room: Room = null
var seconds: float = 0.0
var deaths: Array[String] = []

func _physics_process(delta):
	seconds += delta

func _exit_tree():
	enter(null) # konec kapitoly nebo zavření hry

func enter(next: Room):
	if room and next != room:
		_write([Time.get_datetime_string_from_system(false, true), room.room_id, "%.1f" % seconds, str(deaths.size()), " ".join(deaths)])
	if next != room:
		seconds = 0.0
		deaths.clear()
	room = next

func on_death(pos: Vector2):
	if room == null:
		return
	var b := room.bounds()
	var rows := int((b.size.y - 4.0) / 16.0)
	deaths.append("%d:%d" % [floori((pos.x - b.position.x) / 16.0), rows - 1 - floori((pos.y - b.position.y) / 16.0)])

func _write(row: PackedStringArray):
	var file: FileAccess = null
	if not OS.has_feature("editor"):
		file = _open(OS.get_executable_path().get_base_dir().path_join(FILE_NAME))
	if file == null:
		file = _open("user://" + FILE_NAME)
	if file == null:
		push_warning("RoomLog: záznam nejde uložit")
		return
	if file.get_length() == 0:
		file.store_line("kdy;mistnost;sekundy;smrti;kde")
	file.seek_end()
	file.store_line(";".join(row))

func _open(path: String) -> FileAccess:
	return FileAccess.open(path, FileAccess.READ_WRITE if FileAccess.file_exists(path) else FileAccess.WRITE_READ)
