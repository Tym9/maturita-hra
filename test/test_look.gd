extends SceneTree

## Vzhled (jen data, bez vykreslení): bloky mají texturu pro každou dlaždici a pozadí pokryje záběr a přes hranici místností navazuje.

var fails := 0

func _check(ok: bool, what: String):
	print(("[PASS] " if ok else "[FAIL] ") + what)
	fails += 0 if ok else 1

func _init():
	_run.call_deferred()

func _run():
	var atlas := (load("res://mechanics/room_tileset.tres") as TileSet).get_source(0) as TileSetAtlasSource
	var missing := []
	for i in atlas.get_tiles_count():
		var id := atlas.get_tile_id(i)
		if not BlockArt.ATLAS.has(id) and not BlockArt.OPENINGS.has(id):
			missing.append(id)
	_check(missing.is_empty(), "každá dlaždice TileSetu má texturu bloku %s" % [missing])

	var sheet := BlockArt.SHEET.get_image()
	var holes := []
	for material in BlockArt.ATLAS.values():
		for sides in 16:
			var r := BlockArt.region(material, Vector2i(-1, 7), sides)
			if not Rect2(Vector2.ZERO, sheet.get_size()).encloses(r) or sheet.get_pixelv(Vector2i(r.get_center())).a < 1.0:
				holes.append([material, sides])
	_check(holes.is_empty(), "každý materiál má všech 16 verzí okrajů %s" % [holes])
	_check(BlockArt.region(0, Vector2i(-1, 0), 0) == BlockArt.region(0, Vector2i(4, 0), 0), "vzor se opakuje i v záporných souřadnicích")

	for land in Panorama.LANDS:
		var layers: Array = Panorama.LANDS[land]
		_check(layers.all(func(t): return t.get_width() == layers[0].get_width()), "%s: vrstvy jsou stejně široké" % land)
		var sky: Image = layers[0].get_image()
		_check(sky.detect_alpha() == Image.ALPHA_NONE, "%s: obloha nemá díry" % land)
		# nejvyšší místnost má 3 obrazovky; obloha musí dosáhnout nahoru i u horního okraje
		_check(sky.get_height() >= 180 + int(Panorama.SCROLL[0] * 360.0), "%s: obloha stačí i ve třípatrové místnosti" % land)
		var near: Image = layers[3].get_image()
		var solid := true
		for x in near.get_width():
			solid = solid and near.get_pixel(x, near.get_height() - 1).a == 1.0
		_check(solid, "%s: popředí sahá až dolů" % land)
	for cave in Panorama.CAVES:
		_check((Panorama.CAVES[cave][0] as Texture2D).get_image().detect_alpha() == Image.ALPHA_NONE, "%s: stěna nemá díry" % cave)

	var left := Panorama.new()
	var right := Panorama.new()
	root.add_child(left)
	root.add_child(right)
	left.global_position = Vector2(640, 0)
	right.global_position = Vector2(960, 0)
	left._cam = Vector2(800, 0)
	right._cam = Vector2(800, 0)
	_check(Panorama.SCROLL.all(func(f): return is_equal_approx(left._shift(f).x + 320.0, right._shift(f).x)), "krajina přes hranici místností navazuje")
	print("Hotovo, chyb: %d" % fails)
	quit(1 if fails else 0)
