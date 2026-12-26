@tool
class_name RoomDecor
extends Panorama

## Pozadí místnosti (Room) bez kolize: styl kapitoly vybere krajinu nebo nitro hory, kreslí je Panorama.
## Velikost bere z rodičovské Room.

const STYLE_OUTPOST = 0 # tábor odboje za soumraku, za ním rypadla, těžní věže a komíny korporace
const STYLE_VILLAGE = 1 # Smallville po těžbě: chalupy, větrné mlýny, krystalové jehly
const STYLE_CITY = 2 # Parní město: továrny, kopule, hodinová věž, vzducholoď, žlutý smog
const STYLE_MOUNTAIN = 3 # Severní stěna: štíty nad mořem mraků, lanovka, výš hvězdy a polární záře
const STYLE_MINES = 5 # Krystalové doly: vrstvy sloje, ústí štol s výdřevou, shluky krystalů
const STYLE_REACTOR = 6 # Těžební komplex: ocelové pláty, trubice s fialovou anomálií, průzory do jádra
const STYLE_SURFACE = 7 # horská cesta nad roklí (prolog)
const STYLE_FOUNDRY = 4 # Slévárna: stěna velké šachty s pecemi, potrubí, kola a řetězy; hlouběji je tepleji

const BLIGHT = Color(0.62, 0.36, 1.0)

@export_enum("Outpost", "Village", "City", "Mountain", "Foundry", "Mines", "Reactor", "Surface") var style: int = STYLE_OUTPOST:
	set(val):
		style = val
		queue_redraw()

## Nálet: oranžová záře požárů u obzoru a dým
@export var burning: bool = false:
	set(val):
		burning = val
		queue_redraw()

## Horská kapitola: obzor klesá s výškou místnosti (svět y < 0), takže vesnice při stoupání mizí pod hráčem.
@export var altitude: bool = false:
	set(val):
		altitude = val
		queue_redraw()

## Velikost mimo Room (staré mřížkové úrovně, např. konec tutoriálu); nula = jedna obrazovka.
@export var size := Vector2.ZERO:
	set(val):
		size = val
		queue_redraw()

func _ready():
	z_index = -9
	queue_redraw()

func _area() -> Vector2:
	var room := get_parent() as Room
	if room:
		return Vector2(room.screens) * Room.SCREEN
	return size if size != Vector2.ZERO else Room.SCREEN

func _draw():
	match style:
		STYLE_FOUNDRY: _draw_cave(&"foundry")
		STYLE_MINES: _draw_cave(&"mines")
		STYLE_REACTOR: _draw_cave(&"reactor")
		_:
			_draw_land({STYLE_OUTPOST: &"outpost", STYLE_VILLAGE: &"village", STYLE_CITY: &"city", STYLE_MOUNTAIN: &"mountain", STYLE_SURFACE: &"surface"}[style], maxf(0.0, -global_position.y) * 0.035 if altitude else 0.0, burning)
