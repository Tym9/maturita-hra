class_name BlockArt
extends RefCounted

## Textury bloků (assets/blocks/blocks.png, dělá je tools/make_room_tiles.py). Každý materiál je navazující vzor 5x5 dlaždic
## v 16 verzích podle volných stran, takže zeď vypadá jako jedna hmota s okraji a ne jako mřížka stejných kostek.
## TileSet místností zůstává kvůli kolizím a editoru; ve hře přes něj kreslí RoomLife.

enum { STONE, BRASS, WOOD, SCRAP, ROOF, BLIGHT, EARTH, BRICK, ROCK, SNOW, BASALT, HOT, BACK_WOOD, BACK_METAL, BACK_BRICK, BACK_ROCK }

const SHEET := preload("res://assets/blocks/blocks.png")
const TILE := 16
const PERIOD := 5 # dlaždic, po kterých se vzor opakuje
## Volné strany dlaždice (bity masky)
const UP := 1
const DOWN := 2
const LEFT := 4
const RIGHT := 8
## Dlaždice TileSetu -> materiál
const ATLAS := {
	Vector2i(0, 0): STONE, Vector2i(1, 0): BRASS, Vector2i(2, 0): WOOD, Vector2i(3, 0): SCRAP,
	Vector2i(4, 0): ROOF, Vector2i(5, 0): BLIGHT, Vector2i(6, 0): EARTH, Vector2i(7, 0): BRICK,
	Vector2i(0, 2): ROCK, Vector2i(1, 2): SNOW, Vector2i(2, 2): BASALT, Vector2i(3, 2): HOT,
	Vector2i(0, 1): BACK_WOOD, Vector2i(1, 1): BACK_METAL, Vector2i(6, 1): BACK_BRICK, Vector2i(7, 1): BACK_ROCK,
}
## Okno, zatlučené okno, dveře a plachta: díl s průhledným okolím, pod ním pokračuje okolní zeď
const OPENINGS := {Vector2i(2, 1): 0, Vector2i(3, 1): 1, Vector2i(4, 1): 2, Vector2i(5, 1): 3}

## Výřez dlaždice materiálu na buňce `cell` (podle ní se vybírá místo ve vzoru).
static func region(material: int, cell: Vector2i, open_sides: int) -> Rect2:
	var at := Vector2(material * PERIOD + posmod(cell.x, PERIOD), open_sides * PERIOD + posmod(cell.y, PERIOD))
	return Rect2(at * TILE, Vector2(TILE, TILE))

static func opening(atlas: Vector2i) -> Rect2:
	return Rect2(OPENINGS[atlas] * TILE, 16 * PERIOD * TILE, TILE, TILE)
