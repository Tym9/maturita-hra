extends Node2D

## Epilog po otočení ventilem: krátké obrazy (pozadí RoomDecor + postavy + dialog), titulky a závěrečná tabulka.
## Text posouvá DialogueManager, Esc přeskočí všechno rovnou na tabulku.

const NEXT_SCENE := "res://ui/grand_summary_screen.tscn"
const FLOOR_Y := 112.0 # nad dialogovým oknem
const FADE := 0.5
const CREDITS_TIME := 16.0

## cast: [postava, x]; "robin" = hráč, "miner" = horník ze směny 3 (Nela ve stínu). lines: [mluvčí, portrét ("" = bez něj), věty]
const SCENES := [
	{"style": RoomDecor.STYLE_REACTOR, "cast": [["robin", 160]], "lines": [
		["Reaktor", "", ["Ventil dosedl. Hukot slábne, až docela utichne.", "Kameny, které visely ve vzduchu, pomalu klesají k zemi. Zůstal jen zpěv. A blíží se."]]]},
	{"style": RoomDecor.STYLE_MINES, "cast": [["robin", 100], ["nela", 150], ["rusty", 200], ["miner", 240], ["miner", 272]], "lines": [
		["Rusty", "rusty", ["SMĚNA 3, VŠICHNI NAHORU!"]],
		["Nela", "nela", ["Robin! Trvalo ti to. Už nám docházely sloky.", "Půjdeme domů?"]]]},
	{"style": RoomDecor.STYLE_VILLAGE, "cast": [["elda", 135], ["tobi", 180]], "lines": [
		["Tobi", "tobi", ["Slyšíte ten zvon? To my! Babička mě nechala tahat za provaz."]],
		["Elda", "elda", ["Krystaly v polích pomalu hasnou. Na jaře tu zase poroste tráva."]]]},
	{"style": RoomDecor.STYLE_OUTPOST, "cast": [["mira", 80], ["brann", 125], ["otis", 195], ["vesper", 240]], "lines": [
		["Mira", "mira", ["Hlídky ruším. Už není před kým hlídat."]],
		["Otis", "otis", ["A ten hasák bych rád zpátky.", "...No dobře. Nech si ho."]]]},
	{"style": RoomDecor.STYLE_CITY, "cast": [["hron", 60], ["kvido", 160]], "pile": true, "lines": [
		["Hron", "hron", ["Za lisem už nestojím. Teď ho rozebírám."]],
		["Kvido", "kvido", ["Suvenýry! Pravé krystaly, skoro zadarmo!", "...Dobře, tak úplně zadarmo.", "...Připlatím vám, když si je odnesete."]]]},
]

## Navíc, když hráč našel všechny velké krystaly (jejich vzkazy od Nely).
const GRAND_SCENE := {"style": RoomDecor.STYLE_MOUNTAIN, "cast": [["robin", 140], ["nela", 180]], "crystals": true, "lines": [
	["Nela", "nela", ["Počkej, ty máš všech sedm? I ten o šále?", "Tak to už víš všechno. Až na poslední sloku. Tu jsem si nechala na cestu domů."]],
	["Krystaly", "", ["Velké krystaly se rozezní všechny naráz. Poprvé zpívají přesně, ne o půl tónu níž."]]]}

## Věty navíc podle toho, jak hráč hrál (Global.pill_count, kill_count): [obraz ve SCENES, řádek].
static func consequences() -> Array:
	var out := []
	if Global.pill_count == 0:
		out.append([1, ["Nela", "nela", ["Celou cestu bez jediné pilulky? Kvido z tebe musí být nešťastný."]]])
	elif Global.pill_count >= Global.PILLS_HOOKED:
		out.append([1, ["Nela", "nela", ["Počkej. Máš úplně fialové oči.", "Tohle už nikdy, slyšíš? Ten prach je ze stejných krystalů, co nás drželi dole."]]])
	if Global.kill_count <= Global.KILLS_PEACEFUL:
		out.append([3, ["Brann", "brann", ["Hlídky se po kapitulaci hlásily skoro všechny. Prý kolem nich jen někdo proběhl."]]])
	elif Global.kill_count >= Global.KILLS_RUTHLESS:
		out.append([3, ["Brann", "brann", ["Počítali jsme rozbité stráže. U osmdesáté jsem přestal.", "Vyhráli jsme. Jen nevím, jestli se mi líbí ten zvuk, když je takové ticho."]]])
	return out

static func scenes() -> Array:
	var out := SCENES.duplicate(true)
	for c in consequences():
		out[c[0]].lines.append(c[1])
	return out

const CREDITS := "STEAMPUNK ODYSSEY\n\nAutor\nMatěj Kročil\n\nHudba\nJuhani Junkala (SubspaceAudio)\n\nZvukové efekty\nKenney\n\nVytvořeno v Godot Engine\n\nMaturitní práce\n\n\nDěkuji za hraní"

var decor := RoomDecor.new()
var actors := Node2D.new()
var fade := ColorRect.new()
var hint := Label.new()
var pile := false
var crystals := false
var done := false

func _ready():
	add_child(decor)
	add_child(actors)
	var ui := CanvasLayer.new()
	add_child(ui)
	fade.color = Color.BLACK
	fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.add_child(fade)
	hint.text = "[Esc] Přeskočit"
	Pad.track(hint)
	hint.position = Vector2(258, 4)
	hint.add_theme_font_size_override("font_size", 6)
	hint.modulate.a = 0.5
	ui.add_child(hint)
	_play(ui)

func _play(ui: CanvasLayer):
	for spec in scenes() + ([GRAND_SCENE] if SaveManager.progress.grand.size() >= SaveManager.GRAND_TOTAL else []):
		_stage(spec)
		await create_tween().tween_property(fade, "color:a", 0.0, FADE).finished
		for line in spec.lines:
			var portrait: Texture2D = load("res://assets/npc/%s_portrait.png" % line[1]) if line[1] != "" else null
			DialogueManager.start_dialogue(line[0], "", line[2], portrait)
			await DialogueManager.dialogue_finished
			if done:
				return
		await create_tween().tween_property(fade, "color:a", 1.0, FADE).finished
	var credits := Label.new()
	credits.text = CREDITS
	credits.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	credits.size.x = Room.SCREEN.x
	credits.position.y = Room.SCREEN.y
	credits.add_theme_font_size_override("font_size", 9)
	credits.add_theme_color_override("font_color", Color(0.95, 0.85, 0.55))
	ui.add_child(credits)
	await create_tween().tween_property(credits, "position:y", -credits.get_minimum_size().y, CREDITS_TIME).finished
	_finish()

func _stage(spec: Dictionary):
	decor.style = spec.style
	pile = spec.get("pile", false)
	crystals = spec.get("crystals", false)
	for c in actors.get_children():
		c.queue_free()
	for who in spec.cast:
		var s := Sprite2D.new()
		s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		s.texture = _robin_texture() if who[0] == "robin" else load("res://assets/npc/%s_sprite.png" % ("nela" if who[0] == "miner" else who[0]))
		if who[0] != "robin":
			s.hframes = 2 # dýchání, tady stačí první snímek
		if who[0] == "miner":
			s.modulate = Color(0.45, 0.45, 0.55)
		s.scale = Vector2(2, 2)
		s.position = Vector2(who[1], FLOOR_Y - (18.0 if who[0] == "robin" else 16.0) - (26.0 if who[0] == "kvido" else 0.0))
		actors.add_child(s)
	queue_redraw()

func _robin_texture() -> Texture2D:
	var player := (load("res://player.tscn") as PackedScene).instantiate()
	var tex: Texture2D = player.get_node("Sprite2D").sprite_frames.get_frame_texture(&"idle", 0)
	player.free()
	return tex

func _draw():
	draw_rect(Rect2(0, FLOOR_Y, Room.SCREEN.x, Room.SCREEN.y - FLOOR_Y), Color(0.09, 0.08, 0.11))
	draw_line(Vector2(0, FLOOR_Y), Vector2(Room.SCREEN.x, FLOOR_Y), Color(0.45, 0.36, 0.22), 2.0)
	if crystals: # sedm velkých krystalů v oblouku nad sourozenci
		for i in SaveManager.GRAND_TOTAL:
			var p := Vector2(160, 92) + Vector2.from_angle(PI + PI * (i + 0.5) / SaveManager.GRAND_TOTAL) * Vector2(92, 66)
			draw_circle(p, 13.0, Color(1.0, 0.8, 0.3, 0.15))
			draw_colored_polygon(PackedVector2Array([p + Vector2(0, -10), p + Vector2(7, 0), p + Vector2(0, 10)]), Color(1.0, 0.8, 0.3))
			draw_colored_polygon(PackedVector2Array([p + Vector2(0, -10), p + Vector2(-7, 0), p + Vector2(0, 10)]), Color(0.7, 0.56, 0.21))
	if not pile:
		return
	# Hromada zhaslých krystalů: řady kosočtverců, nahoře úzká
	for row in 4:
		for i in 11 - row * 2:
			var p := Vector2(160 + (i - (10 - row * 2) / 2.0) * 13.0, FLOOR_Y - 5 - row * 7)
			var pts := PackedVector2Array([p + Vector2(0, -9), p + Vector2(7, 0), p + Vector2(0, 7), p + Vector2(-7, 0)])
			draw_colored_polygon(pts, Color(0.36, 0.3, 0.46).lightened(0.08 * ((i + row) % 3)))
			draw_line(pts[0], pts[2], Color(0.6, 0.52, 0.72), 1.0)
	# Cedule
	draw_rect(Rect2(226, 66, 2, 46), Color(0.4, 0.28, 0.16))
	draw_rect(Rect2(203, 58, 48, 14), Color(0.55, 0.38, 0.2))
	draw_string(ThemeDB.fallback_font, Vector2(203, 68), "VÝPRODEJ", HORIZONTAL_ALIGNMENT_CENTER, 48, 8, Color(1.0, 0.9, 0.6))

func _input(event):
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		_finish()

func _finish():
	if done:
		return
	done = true
	DialogueManager.close_dialogue()
	get_tree().change_scene_to_file(NEXT_SCENE)
