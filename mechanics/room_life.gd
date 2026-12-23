class_name RoomLife
extends Node2D

## Život místnosti (vzor Celeste): jen kresba, kolize ani scény se nemění. Přidává ho Chapter všem místnostem s RoomDecor.
## Surface (na každou vrstvu dlaždic): zdi jako jedna hmota místo mřížky kostek: vnitřek tmavne, okraj svítí, na hranách něco
## roste nebo visí, pod římsou leží stín. Tenhle uzel: částice kapitoly, houpající se řetězy, světlo lamp, ptáci.
## Nic tu není oranžové, červené ani tyrkysové: ty barvy patří pastem a užitečným věcem.

const TILE := 16
const FRAMED := [Vector2i(0, 0), Vector2i(1, 0)] # dlaždice s vlastním rámečkem (kámen, mosaz): uvnitř zdi se zakryje
const N8 := [Vector2i(-1, -1), Vector2i(0, -1), Vector2i(1, -1), Vector2i(-1, 0), Vector2i(1, 0), Vector2i(-1, 1), Vector2i(0, 1), Vector2i(1, 1)]
const LAMP_WAKE := 64.0 # px, na tuhle vzdálenost se lucerna rozsvítí a už svítí
const BIRD_FEAR := 46.0 # px, na tuhle vzdálenost ptáci uletí
## Částice podle stylu RoomDecor: [barva, rychlost px/s, počet na obrazovku]
const MOTES := {
	RoomDecor.STYLE_OUTPOST: [Color(0.75, 0.68, 0.6, 0.35), Vector2(9, 7), 12],
	RoomDecor.STYLE_VILLAGE: [Color(0.72, 0.62, 0.9, 0.35), Vector2(-6, 5), 12],
	RoomDecor.STYLE_CITY: [Color(0.8, 0.76, 0.62, 0.3), Vector2(7, -9), 14],
	RoomDecor.STYLE_MOUNTAIN: [Color(0.92, 0.95, 1.0, 0.6), Vector2(-26, 24), 26],
	RoomDecor.STYLE_FOUNDRY: [Color(0.85, 0.7, 0.55, 0.35), Vector2(4, -20), 16],
	RoomDecor.STYLE_MINES: [Color(0.7, 0.62, 1.0, 0.45), Vector2(2, -4), 12],
	RoomDecor.STYLE_REACTOR: [Color(0.68, 0.55, 1.0, 0.45), Vector2(0, -12), 14],
}
const OUTDOOR := [RoomDecor.STYLE_OUTPOST, RoomDecor.STYLE_VILLAGE, RoomDecor.STYLE_CITY, RoomDecor.STYLE_MOUNTAIN]

static var _colors := {} # nejčastější barva dlaždice atlasu
static var _glow: GradientTexture2D = null

var style: int = 0
var size := Vector2.ZERO
var player: Node2D = null
var hangers: Array = [] # [bod závěsu, délka]
var swings: Array[Vector2] = [] # ke každému závěsu [výchylka px, rychlost]
var lamps: Array = [] # [DecorProp, světlo]
var eyes: Array = [] # korporátní sloupy, dívají se za hráčem
var birds: Array = [] # [místo, letí od (s, -1 = sedí), směr]
var t: float = 0.0

static func add_to_rooms(rooms: Array[Room], who: Node2D):
	for room in rooms:
		var decor := room.get_node_or_null("Decor") as RoomDecor
		var tiles := room.get_node_or_null("Tiles") as TileMapLayer
		if decor == null or tiles == null:
			continue
		var life := RoomLife.new()
		life.name = "Life"
		life.style = decor.style
		life.size = room.bounds().size
		life.player = who
		life.z_index = -1
		var fake := room.get_node_or_null("FakeWall") as TileMapLayer
		var shared: Array = [tiles] + ([fake] if fake else [])
		for layer in shared: # falešná zeď dostane stejný povrch jako okolí, jinak by tajemství prozradil
			life._skin(room, layer, shared, false)
		for group in ["FrontLayer", "BackLayer"]:
			var own := room.get_node_or_null(group + "/Tiles") as TileMapLayer
			if own:
				life._skin(room, own, shared + [own], true)
		life._place_birds(room, shared)
		room.add_child(life)
		life._light_lamps(room)

func _skin(room: Room, layer: TileMapLayer, solids: Array, plain: bool):
	var skin := Surface.new()
	skin.layer = layer
	skin.solids = solids
	skin.plain = plain
	skin.style = style
	skin.back = room.get_node_or_null("Back")
	skin.cells = Rect2i(0, 0, int(size.x / TILE), int(size.y / TILE))
	layer.add_child(skin)
	if not plain:
		hangers.append_array(skin.find_hangers())

static func _hash(x: float, y: float) -> float:
	return fposmod(sin(x * 127.1 + y * 311.7 + x * y * 0.37) * 43758.5453, 1.0)

static func tile_color(layer: TileMapLayer, atlas: Vector2i) -> Color:
	if not _colors.has(atlas):
		var img := (layer.tile_set.get_source(0) as TileSetAtlasSource).texture.get_image()
		if img.is_compressed():
			img.decompress()
		var counts := {}
		var best := Color.BLACK
		for i in 100: # vnitřek dlaždice bez rámečku
			var c := img.get_pixel(atlas.x * TILE + 3 + i % 10, atlas.y * TILE + 3 + int(i / 10.0))
			counts[c] = counts.get(c, 0) + 1
			if counts[c] > counts.get(best, 0):
				best = c
		_colors[atlas] = best
	return _colors[atlas]

func _light_lamps(room: Room):
	if _glow == null:
		_glow = GradientTexture2D.new()
		_glow.gradient = Gradient.new()
		_glow.gradient.set_color(0, Color.WHITE)
		_glow.gradient.set_color(1, Color(1, 1, 1, 0))
		_glow.fill = GradientTexture2D.FILL_RADIAL
		_glow.fill_from = Vector2(0.5, 0.5)
		_glow.fill_to = Vector2(1.0, 0.5)
	for p in room.find_children("*", "Node2D", true, false):
		if p is DecorProp and p.kind == DecorProp.Kind.CORP_PYLON:
			eyes.append(p)
		if not (p is DecorProp and p.kind in [DecorProp.Kind.LANTERN, DecorProp.Kind.BLIGHT_CRYSTAL]):
			continue
		var lamp: bool = p.kind == DecorProp.Kind.LANTERN
		var light := Sprite2D.new()
		light.texture = _glow
		light.material = CanvasItemMaterial.new()
		light.material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		light.scale = Vector2.ONE * (2.0 if lamp else 1.1)
		light.modulate = Color(1.0, 0.72, 0.4, 0.2) if lamp else Color(0.6, 0.35, 1.0, 0.3)
		light.position = Vector2(0, -24 if lamp else -8)
		p.add_child(light)
		if lamp:
			p.lit = 0.0
			light.modulate.a = 0.03
			lamps.append([p, light])

func _place_birds(room: Room, solids: Array):
	if not style in OUTDOOR:
		return
	var back := room.get_node_or_null("Back") as TileMapLayer
	var busy: Array = room.find_children("*", "Node2D", true, false).filter(func(n): return not n is TileMapLayer and n.position != Vector2.ZERO)
	for y in range(2, int(size.y / TILE)):
		for x in range(1, int(size.x / TILE) - 1):
			var c := Vector2i(x, y)
			if _hash(x + global_position.x + room.position.x, y + room.position.y) > 0.07 or not Surface.filled(solids, c):
				continue
			if Surface.filled(solids, c + Vector2i.UP) or Surface.filled(solids, c + Vector2i(0, -2)) or (back and back.get_cell_source_id(c + Vector2i.UP) != -1):
				continue
			var at := Vector2(x * TILE + 8, y * TILE)
			if busy.any(func(n): return n.position.distance_to(at) < 28.0):
				continue
			for i in 1 + int(_hash(y, x) * 3.0):
				birds.append([at + Vector2(i * 6 - 6, 0), -1.0, 1.0 if _hash(i, x) > 0.5 else -1.0])
			if birds.size() > 5:
				return

func _process(delta):
	t += delta
	if player:
		var p := to_local(player.global_position)
		_notice_player(delta)
		for b in birds:
			if b[1] < 0.0 and p.distance_to(b[0]) < BIRD_FEAR:
				b[1] = t
				b[2] = signf(b[0].x - p.x) if absf(b[0].x - p.x) > 2.0 else b[2]
	queue_redraw()

## Svět si hráče všímá: lucerny se za ním rozsvěcejí (je vidět, kudy už šel), řetězy se rozhoupou, oči korporace ho sledují.
func _notice_player(delta: float):
	var at := player.global_position
	for l in lamps:
		if l[0].lit < 1.0 and (l[0].lit > 0.0 or l[0].global_position.distance_to(at) < LAMP_WAKE):
			l[0].lit = minf(l[0].lit + delta * 2.5, 1.0)
			l[1].modulate.a = 0.03 + 0.17 * l[0].lit + 0.25 * sin(l[0].lit * PI) # při zapálení krátce blikne
	for e in eyes:
		e.look = e.look.lerp((at - e.global_position - Vector2(0, -22)).normalized(), minf(delta * 6.0, 1.0))
	swings.resize(hangers.size())
	var p := to_local(at)
	for i in hangers.size():
		var from: Vector2 = hangers[i][0]
		var s := swings[i]
		if absf(p.x - from.x) < 8.0 and p.y - 9.0 < from.y + hangers[i][1] and p.y + 9.0 > from.y:
			s.y = clampf(player.velocity.x * 0.5, -70.0, 70.0)
		s.y += (-40.0 * s.x - 2.0 * s.y) * delta
		s.x += s.y * delta
		swings[i] = s

func _draw():
	var m: Array = MOTES.get(style, MOTES[RoomDecor.STYLE_CITY])
	for i in int(m[2] * size.x * size.y / (320.0 * 180.0)):
		var h := _hash(i, 3.0)
		var speed: Vector2 = m[1] * (0.6 + 0.8 * h)
		var pos := Vector2(_hash(i, 1.0) * size.x + speed.x * t + sin(t * 0.8 + i) * 5.0, _hash(i, 2.0) * size.y + speed.y * t)
		var c: Color = m[0]
		c.a *= 0.6 + 0.4 * sin(t * 1.7 + i * 2.0)
		draw_rect(Rect2(Vector2(fposmod(pos.x, size.x), fposmod(pos.y, size.y)).floor(), Vector2.ONE * (2.0 if h > 0.8 else 1.0)), c)
	for i in hangers.size(): # řetěz / kabel / kořen, dole se houpe nejvíc
		var hang: Array = hangers[i]
		var from: Vector2 = hang[0]
		var sway := sin(t * 1.1 + from.x * 0.05) * 2.0 + (swings[i].x if i < swings.size() else 0.0)
		var n := int(hang[1] / 3.0)
		for k in n:
			var q := from + Vector2(roundf(sway * k * k / float(n * n)), k * 3.0)
			draw_rect(Rect2(q, Vector2(1, 2)), Color(0.27, 0.25, 0.28))
		if style == RoomDecor.STYLE_MOUNTAIN: # rampouch: kapka na konci
			draw_rect(Rect2(from + Vector2(0, hang[1]), Vector2(1, 1)), Color(0.8, 0.88, 1.0, 0.7))
	for b in birds:
		_draw_bird(b)

func _draw_bird(b: Array):
	var col := Color(0.55, 0.56, 0.64)
	var pos: Vector2 = b[0]
	var dir: float = b[2]
	if b[1] < 0.0:
		var peck := 1.0 if fposmod(t + pos.x, 2.6) < 0.25 else 0.0
		draw_rect(Rect2(pos + Vector2(-2, -3), Vector2(4, 2)), col)
		draw_rect(Rect2(pos + Vector2(1 if dir > 0.0 else -3, -5 + peck * 2.0), Vector2(2, 2)), col.lightened(0.15))
		draw_rect(Rect2(pos + Vector2(0, -1), Vector2(1, 1)), col.darkened(0.4))
		return
	var a: float = t - b[1]
	if a > 3.0:
		return # odletěl; vrátí se s novým načtením kapitoly
	pos += Vector2(dir * (30.0 * a + 45.0 * a * a), -70.0 * a - 12.0 * a * a)
	var flap := 2.0 if fmod(a, 0.16) < 0.08 else -2.0
	draw_line(pos, pos + Vector2(-3, -flap), col, 1.0)
	draw_line(pos, pos + Vector2(3, -flap), col, 1.0)
	draw_rect(Rect2(pos - Vector2(1, 0), Vector2(3, 1)), col)


## Povrch jedné vrstvy dlaždic. Kreslí se jednou (statický), je potomkem vrstvy, takže s ní i mizí a bledne.
class Surface extends Node2D:
	var layer: TileMapLayer
	var solids: Array
	var back: TileMapLayer
	var cells: Rect2i
	var style: int
	var plain: bool # vrstva DepthLayer: bez stínů (kazily by obrys CanvasGroup)

	static func filled(layers: Array, c: Vector2i) -> bool:
		for l in layers:
			if l.get_cell_source_id(c) != -1:
				return true
		return false

	## Za okrajem místnosti zeď pokračuje.
	func _solid(c: Vector2i) -> bool:
		return not cells.has_point(c) or filled(solids, c)

	func find_hangers() -> Array:
		var out := []
		for c in layer.get_used_cells():
			if RoomLife._hash(c.x + style * 7.0, c.y) < 0.13 and not _solid(c + Vector2i.DOWN) and not _solid(c + Vector2i(0, 2)) and not _solid(c + Vector2i(0, 3)):
				out.append([Vector2(c * TILE) + Vector2(3 + int(RoomLife._hash(c.y, c.x) * 10.0), TILE), 7.0 + RoomLife._hash(c.x, c.y + 5.0) * 14.0])
		return out

	func _draw():
		for c in layer.get_used_cells():
			var o := Vector2(c * TILE)
			var atlas := layer.get_cell_atlas_coords(c)
			var base := RoomLife.tile_color(layer, atlas)
			var up := _solid(c + Vector2i.UP)
			var down := _solid(c + Vector2i.DOWN)
			var left := _solid(c + Vector2i.LEFT)
			var right := _solid(c + Vector2i.RIGHT)
			var h := RoomLife._hash(c.x, c.y)
			if atlas in FRAMED: # spáry mezi kostkami pryč, místo nich jen občas prasklina
				if up: draw_rect(Rect2(o, Vector2(16, 2)), base)
				if down: draw_rect(Rect2(o + Vector2(0, 15), Vector2(16, 1)), base)
				if left: draw_rect(Rect2(o, Vector2(1, 16)), base)
				if right: draw_rect(Rect2(o + Vector2(15, 0), Vector2(1, 16)), base)
				if h < 0.22:
					draw_line(o + Vector2(3, 5), o + Vector2(7, 9), base.darkened(0.35), 1.0)
					draw_line(o + Vector2(7, 9), o + Vector2(6, 13), base.darkened(0.35), 1.0)
				elif h > 0.8:
					draw_rect(Rect2(o + Vector2(4, 6), Vector2(7, 1)), base.lightened(0.1))
			if N8.all(func(d): return _solid(c + d)):
				var deep := N8.all(func(d): return _solid(c + d * 2))
				draw_rect(Rect2(o, Vector2(16, 16)), Color(0.04, 0.035, 0.06, 0.68 if deep else 0.42))
			if not up:
				_top(o, c, base)
			if not down:
				draw_rect(Rect2(o + Vector2(0, 14), Vector2(16, 2)), Color(0, 0, 0, 0.3))
			if plain or back == null:
				continue
			if not down and back.get_cell_source_id(c + Vector2i.DOWN) != -1: # stín římsy na zadní stěně
				for k in 4:
					draw_rect(Rect2(o + Vector2(0, 16 + k * 3), Vector2(16, 3)), Color(0, 0, 0, 0.32 - k * 0.08))
			if not right and back.get_cell_source_id(c + Vector2i.RIGHT) != -1:
				for k in 3:
					draw_rect(Rect2(o + Vector2(16 + k * 2, 0), Vector2(2, 16)), Color(0, 0, 0, 0.24 - k * 0.08))

	## Horní hrana: světlá linka a podle kapitoly tráva, sníh, saze nebo úlomky (nejvýš 4 px, ať nesplývají s bodáky).
	func _top(o: Vector2, c: Vector2i, base: Color):
		draw_rect(Rect2(o, Vector2(16, 1)), base.lightened(0.3))
		for i in 6:
			var h := RoomLife._hash(c.x * 6.0 + i, c.y + 40.0)
			var x := i * 3.0 - 1.0 + floorf(h * 3.0)
			match style:
				RoomDecor.STYLE_OUTPOST, RoomDecor.STYLE_VILLAGE:
					if h > 0.45:
						draw_rect(Rect2(o + Vector2(x, -1.0 - floorf(h * 3.0)), Vector2(1, 2.0 + floorf(h * 3.0))), Color(0.42, 0.4, 0.28) if h < 0.8 else Color(0.5, 0.46, 0.34))
				RoomDecor.STYLE_MOUNTAIN:
					draw_rect(Rect2(o + Vector2(i * 3.0 - 1.0, -floorf(h * 2.0)), Vector2(3, 2.0 + floorf(h * 2.0))), Color(0.8, 0.85, 0.93))
				RoomDecor.STYLE_CITY, RoomDecor.STYLE_FOUNDRY:
					if h > 0.6: # saze a mech v hraně, občas nýt
						draw_rect(Rect2(o + Vector2(x, 0), Vector2(2, 1.0 + floorf(h * 3.0))), base.darkened(0.4))
				_:
					if h > 0.72:
						draw_rect(Rect2(o + Vector2(x, -1), Vector2(2, 1)), base.lightened(0.15))
