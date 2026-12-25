extends Control

## Hlavní menu. Vlevo nabídka nad pozadím hry (RoomDecor, Severní stěna) s padajícím sněhem, vpravo se hrdina ohřívá u ohně.
## Výběr kapitoly: seznam vlevo (kolečko myši, šipky, posuvník) + karta vybrané kapitoly vpravo;
## pozadí se prolne do stylu vybrané kapitoly. Nastavení: hlasitost hudby a efektů (posuvníky), lezení, celá obrazovka.
## Celé UI se staví v kódu z tabulky CHAPTERS.

const SCREEN := Vector2(320, 180)
const BRASS := Color(0.88, 0.66, 0.28)
const BRASS_LIGHT := Color(1.0, 0.86, 0.5)
const CREAM := Color(0.93, 0.88, 0.78)
const DIM := Color(0.66, 0.61, 0.54)
const CRYSTAL := Color(0.35, 0.95, 1.0)
const INK := Color(0.03, 0.025, 0.04)
const ROW_H := 14.0
const COG := preload("res://assets/hud/cog.png") # 12 snímků
const PIP := preload("res://assets/hud/pip.png") # sebraný krystal, chybějící
const LEDGE := preload("res://assets/hud/menu_ledge.png")
const CAMPFIRE := preload("res://assets/hud/campfire.png") # 6 snímků
const CAMPFIRE_GLOW := preload("res://assets/hud/campfire_glow.png")
const LEDGE_AT := Vector2(192, 138)

## Kapitoly v pořadí kampaně. Nová kapitola = nový řádek (prefix = začátek id krystalů, total = počet krystalů).
const CHAPTERS := [
	{"scene": "res://tutorial_level.tscn", "tag": "P", "label": "PROLOG", "name": "Na povrchu", "prefix": "crystal_tut", "total": 3,
		"style": RoomDecor.STYLE_OUTPOST, "burning": false,
		"desc": "Krajina rozbitá těžbou krystalů. Naučíš se běhat, skákat a šplhat a sestoupíš do staré šachty.",
		"new": "Běh, skok, dvojskok, šplhání po stěnách"},
	{"scene": "res://levels/c1/chapter1.tscn", "tag": "1", "label": "KAPITOLA 1", "name": "Základna odboje", "prefix": "c1_", "total": 7,
		"style": RoomDecor.STYLE_OUTPOST, "burning": true,
		"desc": "Tábor odboje z plechu a prken ukrytý v rokli. Najdeš hasák, poznáš Otise a Miru a přežiješ nálet korporace.",
		"new": "Hasák, pružiny, strážní, pára, dopravník"},
	{"scene": "res://levels/c2/chapter2.tscn", "tag": "2", "label": "KAPITOLA 2", "name": "Smallville", "prefix": "c2_", "total": 12,
		"style": RoomDecor.STYLE_VILLAGE, "burning": false,
		"desc": "Vesnice na úpatí hory prorostlá fialovou nákazou. Vzhůru po terasách, střechách a zvonici.",
		"new": "Krystalové bodce, dron, padající kameny"},
	{"scene": "res://levels/c3/chapter3.tscn", "tag": "3", "label": "KAPITOLA 3", "name": "Parní město", "prefix": "c3_", "total": 12,
		"style": RoomDecor.STYLE_CITY, "burning": false,
		"desc": "Sídlo korporace stoupá po svahu patro za patrem. Parní lisy, pásy, hlídky a drony.",
		"new": "Parní lis, pásy, pneumatické výtahy"},
	{"scene": "res://levels/c4/chapter4.tscn", "tag": "4", "label": "KAPITOLA 4", "name": "Severní stěna", "prefix": "c4_", "total": 12,
		"style": RoomDecor.STYLE_MOUNTAIN, "burning": false,
		"desc": "Holá skála, sníh a vítr nad mořem mraků. Nárazy větru přečkej v závětří, vyraz v klidu.",
		"new": "Horský vítr, drolící se římsy, sesuvy"},
	{"scene": "res://levels/c5/chapter5.tscn", "tag": "5", "label": "KAPITOLA 5", "name": "Slévárna", "prefix": "c5_", "total": 12,
		"style": RoomDecor.STYLE_FOUNDRY, "burning": false,
		"desc": "Hora je dutá: velká šachta, patra pecí a proudy strusky. Gravitační cívka ti dá výpad.",
		"new": "Výpad, struska, úlomky, ozubené pily, záplava"},
	{"scene": "res://levels/c6/chapter6.tscn", "tag": "6", "label": "KAPITOLA 6", "name": "Krystalové doly", "prefix": "c6_", "total": 12,
		"style": RoomDecor.STYLE_MINES, "burning": false,
		"desc": "Staré štoly a žíly živého krystalu. Od Rustyho dostaneš hák, hlouběji najdeš důlní vrták.",
		"new": "Hák, kotvy, miny, jeskynní plazi, vrták"},
	{"scene": "res://levels/c7/chapter7.tscn", "tag": "7", "label": "KAPITOLA 7", "name": "Těžební komplex", "prefix": "c7_", "total": 12,
		"style": RoomDecor.STYLE_REACTOR, "burning": false,
		"desc": "Anomálie prosakují celým komplexem: pole, kde vše padá vzhůru, a stěny, které tam napůl nejsou.",
		"new": "Gravitační pole, teslovy oblouky, anomálie, ozvěna"},
	{"scene": "res://boss_room.tscn", "tag": "F", "label": "FINÁLE", "name": "Správce reaktoru", "prefix": "", "total": 0,
		"style": RoomDecor.STYLE_REACTOR, "burning": false,
		"desc": "Obrněný strážce reaktoru. Jádro odkryje jen po úderu pístu a ve druhé fázi obrátí gravitaci v sále.",
		"new": "Salvy, úder pístu, obrácená gravitace"},
]

var btn_continue: Button
var btn_new_game: Button
var btn_chapters: Button
var btn_settings: Button
var btn_grab_mode: Button
var btn_fullscreen: Button
var btn_quit: Button
var btn_back: Button
var volume_sliders: Array[VolumeSlider] = []
var chapter_scroll: ScrollContainer
var chapter_buttons: Array[Button] = []

var _serif: Font
var _bold: Font
var _caps: Font
var _main_page: Control
var _chapter_page: Control
var _settings_page: Control
var _camp: Control
var _fx: Control
var _info: Label
var _card: PanelContainer
var _card_label: Label
var _card_name: Label
var _card_desc: Label
var _card_new: Label
var _card_count: Label
var _card_crystals: Control
var _pips: Control
var _layers: Array[CanvasLayer] = []
var _decors: Array[RoomDecor] = []
var _front := 0
var _style := -1
var _burning := false
var _fade: Tween
var _confirm_new := false
var _selected := 0
var _time := 0.0
var _particles: Array[Dictionary] = []

func _ready():
	theme = _build_theme()
	_build_backdrop()
	_build_camp()
	_fx = Control.new()
	_fx.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fx.draw.connect(_draw_fx)
	add_child(_fx)
	_build_main_page()
	_build_chapter_page()
	_build_settings_page()
	_show_main(true)
	for i in 46:
		_particles.append(_new_particle(true))

# --- Stavba UI ----------------------------------------------------------------------------------

func _build_theme() -> Theme:
	var t := Theme.new()
	var names := PackedStringArray(["Palatino Linotype", "Book Antiqua", "Georgia", "Cambria", "Times New Roman", "serif"])
	var serif := SystemFont.new()
	serif.font_names = names
	_serif = serif
	var bold := SystemFont.new()
	bold.font_names = names
	bold.font_weight = 700
	_bold = bold
	var caps := FontVariation.new() # rozpálené písmo pro malé nadpisy ("KAPITOLA 4")
	caps.base_font = bold
	caps.spacing_glyph = 1
	_caps = caps
	t.default_font = serif
	t.default_font_size = 8

	var plain := StyleBoxEmpty.new()
	plain.content_margin_left = 9
	plain.content_margin_right = 6
	var lit := StyleBoxFlat.new() # vybraná položka: mosazný proužek vlevo a teplý nádech
	lit.bg_color = Color(BRASS, 0.16)
	lit.border_width_left = 2
	lit.border_color = BRASS_LIGHT
	lit.content_margin_left = 9
	lit.content_margin_right = 6
	var pressed := lit.duplicate() as StyleBoxFlat
	pressed.bg_color = Color(BRASS, 0.32)
	for s in ["normal", "hover", "disabled"]:
		t.set_stylebox(s, "Button", plain)
	t.set_stylebox("focus", "Button", lit)
	t.set_stylebox("pressed", "Button", pressed)
	t.set_stylebox("hover_pressed", "Button", pressed)
	t.set_color("font_color", "Button", CREAM)
	t.set_color("font_hover_color", "Button", BRASS_LIGHT)
	t.set_color("font_focus_color", "Button", BRASS_LIGHT)
	t.set_color("font_pressed_color", "Button", Color(1, 0.95, 0.8))
	t.set_color("font_hover_pressed_color", "Button", Color(1, 0.95, 0.8))
	t.set_color("font_disabled_color", "Button", Color(0.5, 0.47, 0.44, 0.85))
	t.set_color("font_outline_color", "Button", INK)
	t.set_constant("outline_size", "Button", 2)
	t.set_constant("h_separation", "Button", 4)

	t.set_color("font_color", "Label", CREAM)
	t.set_color("font_outline_color", "Label", INK)
	t.set_constant("outline_size", "Label", 2)
	t.set_constant("line_spacing", "Label", 0)

	var track := StyleBoxFlat.new()
	track.bg_color = Color(0, 0, 0, 0.4)
	track.content_margin_left = 2
	track.content_margin_right = 2
	var grab := StyleBoxFlat.new()
	grab.bg_color = Color(BRASS, 0.8)
	grab.content_margin_left = 2
	grab.content_margin_right = 2
	grab.content_margin_top = 6
	var grab_hi := grab.duplicate() as StyleBoxFlat
	grab_hi.bg_color = BRASS_LIGHT
	t.set_stylebox("scroll", "VScrollBar", track)
	t.set_stylebox("scroll_focus", "VScrollBar", track)
	t.set_stylebox("grabber", "VScrollBar", grab)
	t.set_stylebox("grabber_highlight", "VScrollBar", grab_hi)
	t.set_stylebox("grabber_pressed", "VScrollBar", grab_hi)
	t.set_stylebox("panel", "ScrollContainer", StyleBoxEmpty.new())

	var card := PropArt.bar(GameTheme.WINDOW, 12, 12) # stejný rám jako okna ve hře
	card.content_margin_left = 10
	card.content_margin_right = 8
	card.content_margin_top = 8
	card.content_margin_bottom = 7
	t.set_stylebox("panel", "PanelContainer", card)
	return t

func _label(text: String, font_size: int, color: Color, font: Font = null) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	if font:
		l.add_theme_font_override("font", font)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func _place(c: Control, pos: Vector2, sz := Vector2.ZERO) -> Control:
	c.position = pos
	if sz != Vector2.ZERO:
		c.size = sz
	return c

func _button(text: String, parent: Control) -> Button:
	var b := Button.new()
	b.text = text
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(0, ROW_H + 1)
	b.mouse_entered.connect(func():
		if not b.disabled:
			b.grab_focus())
	parent.add_child(b)
	return b

func _build_backdrop():
	# Dvě pozadí na vlastních CanvasLayer (pod UI): přední se při změně kapitoly prolne přes zadní.
	# RoomDecor kreslí podle světové pozice, hloubka (y) přidá doly a šachtě žár / záři.
	for i in 2:
		var layer := CanvasLayer.new()
		layer.layer = -2 + i
		add_child(layer)
		var d := RoomDecor.new()
		d.size = SCREEN
		layer.add_child(d)
		_layers.append(layer)
		_decors.append(d)
	_front = 1

## Hrdina u ohně na římse; patří k horskému pozadí, u výběru kapitoly se schová.
func _build_camp():
	_camp = Control.new()
	_camp.position = LEDGE_AT
	_camp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_camp.draw.connect(func():
		_camp.draw_texture(CAMPFIRE_GLOW, Vector2(42, -19), Color(1, 1, 1, 0.85 + 0.1 * sin(_time * 9.0) + 0.05 * sin(_time * 5.3)))
		_camp.draw_texture(LEDGE, Vector2.ZERO)
		_camp.draw_texture_rect_region(CAMPFIRE, Rect2(67, -5, 14, 18), Rect2(int(_time * 9.0) % 6 * 14.0, 0, 14, 18)))
	add_child(_camp)
	var player := (load("res://player.tscn") as PackedScene).instantiate()
	var robin := AnimatedSprite2D.new()
	robin.sprite_frames = player.get_node("Sprite2D").sprite_frames
	robin.scale = player.get_node("Sprite2D").scale
	player.free()
	robin.position = Vector2(50, 1)
	_camp.add_child(robin)
	robin.play(&"idle")

func _build_main_page():
	_main_page = Control.new()
	_main_page.set_anchors_preset(Control.PRESET_FULL_RECT)
	_main_page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_main_page)
	_main_page.add_child(_place(_label("PPJ 2D", 6, BRASS, _caps), Vector2(48, 13)))
	_main_page.add_child(_place(_label("STEAMPUNK ODYSSEY", 17, BRASS_LIGHT, _bold), Vector2(46, 19)))
	_main_page.add_child(_place(_label("Odboj proti korporaci, která drancuje gravitační krystaly", 7, DIM), Vector2(48, 42)))

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 1)
	_place(col, Vector2(22, 64), Vector2(132, 0))
	_main_page.add_child(col)
	btn_continue = _button("Pokračovat", col)
	btn_new_game = _button("Nová hra", col)
	btn_chapters = _button("Výběr kapitoly", col)
	btn_settings = _button("Nastavení", col)
	btn_quit = _button("Ukončit", col)
	btn_continue.disabled = not SaveManager.has_save_file()
	if btn_continue.disabled:
		btn_continue.focus_mode = Control.FOCUS_NONE
	btn_continue.pressed.connect(_on_continue_pressed)
	btn_new_game.pressed.connect(_on_new_game_pressed)
	btn_new_game.focus_exited.connect(_cancel_new_game)
	btn_chapters.pressed.connect(func(): _show_chapters())
	btn_settings.pressed.connect(_show_settings)
	btn_quit.pressed.connect(_on_quit_pressed)

	_info = _label("", 7, DIM)
	_main_page.add_child(_place(_info, Vector2(31, 146)))
	_refresh_info()
	var hint := _label("Šipky + Enter  ·  myš", 6, Color(DIM, 0.8))
	Pad.track(hint)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_main_page.add_child(_place(hint, Vector2(160, 166), Vector2(150, 10)))

func _build_chapter_page():
	_chapter_page = Control.new()
	_chapter_page.set_anchors_preset(Control.PRESET_FULL_RECT)
	_chapter_page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_chapter_page)
	_chapter_page.add_child(_place(_label("VÝBĚR KAPITOLY", 11, BRASS_LIGHT, _caps), Vector2(18, 10)))
	var total := _label("Krystaly  %d / %d" % _crystals_all(), 7, CRYSTAL)
	total.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_chapter_page.add_child(_place(total, Vector2(150, 14), Vector2(154, 10)))

	# Seznam: každá kapitola je tlačítko (Enter / klik = hrát). Kolečko myši posune o jeden řádek
	# (výchozí krok je 1/8 výšky okna, tedy pár pixelů), follow_focus posouvá seznam za výběrem z klávesnice.
	chapter_scroll = ScrollContainer.new()
	chapter_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	chapter_scroll.follow_focus = true
	chapter_scroll.gui_input.connect(_on_list_input)
	_place(chapter_scroll, Vector2(14, 32), Vector2(132, ROW_H * 9))
	_chapter_page.add_child(chapter_scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 0)
	chapter_scroll.add_child(list)
	for i in CHAPTERS.size():
		chapter_buttons.append(_chapter_button(i, list))

	_card = PanelContainer.new()
	_place(_card, Vector2(156, 32), Vector2(150, 128))
	_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chapter_page.add_child(_card)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	_card.add_child(v)
	_card_label = _label("", 6, BRASS, _caps)
	_card_name = _label("", 12, BRASS_LIGHT, _bold)
	_card_desc = _label("", 7, CREAM)
	_card_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_card_desc.custom_minimum_size = Vector2(132, 0)
	var rule := ColorRect.new()
	rule.color = Color(BRASS, 0.55)
	rule.custom_minimum_size = Vector2(0, 1)
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card_crystals = HBoxContainer.new()
	_card_crystals.add_theme_constant_override("separation", 5)
	_card_crystals.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pips = Control.new()
	_pips.custom_minimum_size = Vector2(86, 9)
	_pips.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pips.draw.connect(_draw_pips)
	_card_count = _label("", 7, CRYSTAL)
	_card_crystals.add_child(_pips)
	_card_crystals.add_child(_card_count)
	var new_head := _label("NOVÉ", 6, BRASS, _caps)
	_card_new = _label("", 7, BRASS_LIGHT.darkened(0.1))
	_card_new.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_card_new.custom_minimum_size = Vector2(132, 0)
	var play := _label("Enter / klik  ›  hrát", 6, Color(DIM, 0.85))
	Pad.track(play)
	for c in [_card_label, _card_name, rule, _card_desc, spacer, new_head, _card_new, _card_crystals, play]:
		v.add_child(c)

	btn_back = Button.new()
	btn_back.text = "‹  Zpět   (Esc)"
	Pad.track(btn_back)
	btn_back.add_theme_font_size_override("font_size", 7)
	btn_back.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn_back.mouse_entered.connect(btn_back.grab_focus)
	btn_back.pressed.connect(func(): _show_main())
	_chapter_page.add_child(_place(btn_back, Vector2(14, 161)))

func _build_settings_page():
	_settings_page = Control.new()
	_settings_page.set_anchors_preset(Control.PRESET_FULL_RECT)
	_settings_page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_settings_page)
	_settings_page.add_child(_place(_label("NASTAVENÍ", 11, BRASS_LIGHT, _caps), Vector2(18, 10)))
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 1)
	_place(col, Vector2(22, 40), Vector2(170, 0))
	_settings_page.add_child(col)
	# Hlasitost: název, posuvník (šipky vlevo / vpravo po 5 %), procenta
	for bus in ["Music", "SFX"]:
		var row := HBoxContainer.new()
		row.custom_minimum_size.y = ROW_H + 1
		row.add_theme_constant_override("separation", 6)
		var title := _label("Hudba" if bus == "Music" else "Efekty", 8, CREAM)
		title.custom_minimum_size.x = 36
		var slider := VolumeSlider.new(bus)
		var pct := _label("%d %%" % roundi(slider.value * 100), 7, DIM)
		pct.custom_minimum_size.x = 24
		pct.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		var indent := Control.new() # zarovnání s texty tlačítek pod posuvníky
		indent.custom_minimum_size.x = 3
		for c in [indent, title, slider, pct]:
			c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			row.add_child(c)
		slider.value_changed.connect(func(v: float): pct.text = "%d %%" % roundi(v * 100))
		slider.mouse_entered.connect(slider.grab_focus)
		slider.focus_entered.connect(func(): title.add_theme_color_override("font_color", BRASS_LIGHT))
		slider.focus_exited.connect(func(): title.add_theme_color_override("font_color", CREAM))
		volume_sliders.append(slider)
		col.add_child(row)
	btn_grab_mode = _button(Global.grab_mode_label(), col)
	Pad.changed.connect(func(): btn_grab_mode.text = Global.grab_mode_label())
	btn_grab_mode.pressed.connect(func():
		Global.toggle_grab_mode()
		btn_grab_mode.text = Global.grab_mode_label())
	btn_fullscreen = _button(Global.fullscreen_label(), col)
	btn_fullscreen.pressed.connect(func():
		Global.toggle_fullscreen()
		btn_fullscreen.text = Global.fullscreen_label())
	var hint := _label("Šipky vlevo / vpravo mění hlasitost  ·  F11 celá obrazovka i ve hře", 6, Color(DIM, 0.8))
	_settings_page.add_child(_place(hint, Vector2(24, 112)))
	var back := Button.new()
	back.text = "‹  Zpět   (Esc)"
	back.add_theme_font_size_override("font_size", 7)
	back.alignment = HORIZONTAL_ALIGNMENT_LEFT
	back.mouse_entered.connect(back.grab_focus)
	back.pressed.connect(func(): _show_main(false, btn_settings))
	_settings_page.add_child(_place(back, Vector2(14, 161)))

func _chapter_button(i: int, list: VBoxContainer) -> Button:
	var ch: Dictionary = CHAPTERS[i]
	var b := Button.new()
	b.custom_minimum_size = Vector2(0, ROW_H)
	var row := HBoxContainer.new()
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 4
	row.offset_right = -3
	row.add_theme_constant_override("separation", 3)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(row)
	var tag := _label(ch.tag, 8, DIM, _bold)
	tag.custom_minimum_size = Vector2(10, 0)
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var title := _label(ch.name, 8, CREAM)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.clip_text = true
	var got := _crystals_got(ch)
	var count := _label("%d/%d" % [got, ch.total] if ch.total > 0 else "", 6, DIM)
	for l in [tag, title, count]:
		l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(l)
	b.set_meta("labels", [tag, title, count])
	b.set_meta("complete", ch.total > 0 and got >= ch.total)
	_paint_item(b, false)
	b.mouse_entered.connect(func():
		# Najetí myší vybere řádek, ale neposouvá seznam (follow_focus by škubal u okraje)
		chapter_scroll.follow_focus = false
		b.grab_focus()
		chapter_scroll.follow_focus = true)
	b.focus_entered.connect(func():
		_paint_item(b, true)
		_select_chapter(i))
	b.focus_exited.connect(func(): _paint_item(b, false))
	b.pressed.connect(func(): _start_level(ch.scene))
	list.add_child(b)
	return b

func _paint_item(b: Button, on: bool):
	var l: Array = b.get_meta("labels")
	l[0].add_theme_color_override("font_color", BRASS_LIGHT if on else DIM)
	l[1].add_theme_color_override("font_color", BRASS_LIGHT if on else CREAM)
	l[2].add_theme_color_override("font_color", CRYSTAL if on or b.get_meta("complete") else DIM)

# --- Stránky a výběr -------------------------------------------------------------------------------

func _show_main(first := false, focus: Button = null):
	_chapter_page.visible = false
	_settings_page.visible = false
	_main_page.visible = true
	_camp.visible = true
	_set_backdrop(RoomDecor.STYLE_MOUNTAIN, false, first)
	if first:
		(btn_new_game if btn_continue.disabled else btn_continue).grab_focus()
	else:
		(focus if focus else btn_chapters).grab_focus()

func _show_settings():
	_main_page.visible = false
	_settings_page.visible = true
	btn_fullscreen.text = Global.fullscreen_label() # F11 ji mohla mezitím přepnout
	volume_sliders[0].grab_focus()

func _show_chapters():
	_main_page.visible = false
	_camp.visible = false
	_chapter_page.visible = true
	var save_scene := str(SaveManager.load_game_data().get("current_scene", ""))
	var idx := 0
	for i in CHAPTERS.size():
		if CHAPTERS[i].scene == save_scene:
			idx = i
	chapter_buttons[idx].grab_focus()
	_select_chapter(idx)

func _select_chapter(i: int):
	_selected = i
	var ch: Dictionary = CHAPTERS[i]
	_card_label.text = ch.label
	_card_name.text = ch.name
	_card_desc.text = ch.desc
	_card_new.text = ch.new
	_card_crystals.visible = ch.total > 0
	_card_count.text = "%d / %d" % [_crystals_got(ch), ch.total] + ("  + velký" if _count(ch, "grand") > 0 else "") # nenalezený se neprozradí
	_pips.custom_minimum_size.x = ch.total * 7.0
	_pips.queue_redraw()
	_set_backdrop(ch.style, ch.burning)

func _set_backdrop(style: int, burning: bool, instant := false):
	if style == _style and burning == _burning:
		return
	_style = style
	_burning = burning
	_front = 1 - _front
	var d := _decors[_front]
	d.style = style
	d.burning = burning
	var depth := 0.0
	match style:
		RoomDecor.STYLE_FOUNDRY: depth = 2200.0
		RoomDecor.STYLE_MINES: depth = 2600.0
		RoomDecor.STYLE_REACTOR: depth = 2600.0
	d.position = Vector2(0, depth)
	d.queue_redraw()
	_layers[_front].offset = -d.position
	_layers[_front].layer = -1
	_layers[1 - _front].layer = -2
	for p in _particles: # staré částice brzy dohasnou a vrátí se v novém stylu
		p.life = minf(p.life, randf() * 0.8)
	if _fade:
		_fade.kill()
	d.modulate.a = 1.0 if instant else 0.0
	if not instant:
		_fade = create_tween()
		_fade.tween_property(d, "modulate:a", 1.0, 0.35)

func _on_list_input(event: InputEvent):
	var mb := event as InputEventMouseButton
	if mb and mb.pressed and mb.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		var dir := 1.0 if mb.button_index == MOUSE_BUTTON_WHEEL_DOWN else -1.0
		chapter_scroll.scroll_vertical += roundi(dir * ROW_H * maxf(mb.factor, 1.0))
		chapter_scroll.accept_event() # vlastní krok místo vestavěného

func _unhandled_input(event: InputEvent):
	if (_chapter_page.visible or _settings_page.visible) and event.is_action_pressed("ui_cancel"):
		_show_main(false, btn_settings if _settings_page.visible else btn_chapters)
		get_viewport().set_input_as_handled()

# --- Krystaly a uložená hra ------------------------------------------------------------------------

func _crystals_got(ch: Dictionary) -> int:
	if ch.prefix.is_empty():
		return 0
	return mini(_count(ch, "crystals"), ch.total)

func _count(ch: Dictionary, kind: String) -> int:
	return SaveManager.progress.get(kind, {}).keys().filter(func(id): return str(id).begins_with(ch.prefix)).size()

func _crystals_all() -> Array:
	var got := 0
	var total := 0
	for ch in CHAPTERS:
		got += _crystals_got(ch)
		total += ch.total
	return [got, total]

func _refresh_info():
	var data := SaveManager.load_game_data()
	if data.is_empty():
		_info.text = "Žádná uložená hra"
		return
	var scene := str(data.get("current_scene", ""))
	var where := scene.get_file().get_basename()
	for ch in CHAPTERS:
		if ch.scene == scene:
			where = "%s · %s" % [ch.label.capitalize(), ch.name]
	_info.text = "Uloženo: " + where

# --- Akce --------------------------------------------------------------------------------------------

func _on_new_game_pressed():
	# Nová hra smaže uložení i sebrané krystaly, proto se při existujícím postupu ptá podruhé
	if not _confirm_new and (SaveManager.has_save_file() or _crystals_all()[0] > 0):
		_confirm_new = true
		btn_new_game.text = "Opravdu smazat postup?"
		btn_new_game.add_theme_color_override("font_focus_color", Color(1.0, 0.55, 0.42))
		_info.text = "Potvrď znovu: smaže uložení i krystaly"
		return
	SaveManager.pending_load = false
	SaveManager.delete_save()
	SaveManager.reset_progress()
	_start_level("res://tutorial_level.tscn")

func _cancel_new_game():
	if _confirm_new:
		_confirm_new = false
		btn_new_game.text = "Nová hra"
		btn_new_game.remove_theme_color_override("font_focus_color")
		_refresh_info()

func _on_continue_pressed():
	SaveManager.continue_game()

func _on_quit_pressed():
	get_tree().quit()

func _start_level(scene_path: String):
	Global.reset_all_stats() # výběr kapitoly = nový průchod: nulové statistiky, prázdný batoh, předměty jsou v truhlách
	get_tree().change_scene_to_file(scene_path)

# --- Efekty: vinětace, částice, ozubené kolo ---------------------------------------------------------

func _process(delta: float):
	_time += delta
	for i in _particles.size():
		var p: Dictionary = _particles[i]
		p.life -= delta
		p.pos += (p.vel + Vector2(sin(_time * 1.3 + p.phase) * p.sway, 0.0)) * delta
		if p.life <= 0.0 or p.pos.y < -4.0 or p.pos.y > SCREEN.y + 4.0 or p.pos.x < -4.0 or p.pos.x > SCREEN.x + 4.0:
			_particles[i] = _new_particle(false)
	_fx.queue_redraw()
	_camp.queue_redraw()

## Částice podle stylu pozadí: sníh na hoře, jiskry ve slévárně a při náletu, fialové jiskry v komplexu,
## krystalový prach v dolech, popel nad vesnicí a městem.
func _new_particle(anywhere: bool) -> Dictionary:
	var p := {"pos": Vector2(randf() * SCREEN.x, randf() * SCREEN.y), "phase": randf() * TAU, "life": 4.0 + randf() * 6.0,
		"size": 1.0 if randf() < 0.75 else 2.0, "sway": 4.0}
	var up := false
	match _style:
		RoomDecor.STYLE_MOUNTAIN:
			p.vel = Vector2(-6.0 - randf() * 8.0, 10.0 + randf() * 10.0)
			p.color = Color(0.92, 0.95, 1.0, 0.55 + randf() * 0.35)
		RoomDecor.STYLE_FOUNDRY:
			p.vel = Vector2(randf_range(-3.0, 3.0), -10.0 - randf() * 12.0)
			p.color = Color(1.0, 0.45 + randf() * 0.35, 0.15, 0.8)
			p.sway = 7.0
			up = true
		RoomDecor.STYLE_REACTOR:
			p.vel = Vector2(randf_range(-2.0, 2.0), -5.0 - randf() * 7.0)
			p.color = (RoomDecor.BLIGHT if randf() < 0.6 else CRYSTAL) * Color(1, 1, 1, 0.7)
			up = true
		RoomDecor.STYLE_MINES:
			p.vel = Vector2(randf_range(-2.0, 2.0), randf_range(-3.0, 3.0))
			p.color = Color(CRYSTAL, 0.35 + randf() * 0.4)
			p.sway = 2.0
		_:
			if _burning:
				p.vel = Vector2(randf_range(-4.0, 6.0), -8.0 - randf() * 10.0)
				p.color = Color(1.0, 0.5 + randf() * 0.3, 0.2, 0.75) if randf() < 0.6 else Color(0.2, 0.18, 0.18, 0.6)
				up = true
			else:
				p.vel = Vector2(4.0 + randf() * 5.0, 1.0 + randf() * 3.0)
				p.color = Color(0.75, 0.72, 0.68, 0.3 + randf() * 0.25)
	if not anywhere:
		if up:
			p.pos.y = SCREEN.y + 2.0
		elif p.vel.y > 6.0:
			p.pos = Vector2(randf() * (SCREEN.x + 60.0), -2.0)
		elif p.vel.x > 3.0:
			p.pos.x = -2.0
	return p

func _draw_fx():
	var chapters := _chapter_page.visible
	# Vinětace vlevo pod nabídkou / seznamem, aby text četl přes jakékoli pozadí
	var reach := 240.0 if not chapters else 170.0
	var x := 0.0
	while x < reach:
		var a := 0.86 * pow(1.0 - x / reach, 1.2)
		_fx.draw_rect(Rect2(x, 0, 4.0, SCREEN.y), Color(INK, a))
		x += 4.0
	for i in 8: # ztmavení nahoře a dole
		var a := 0.07 * (8 - i)
		_fx.draw_rect(Rect2(0, i * 3.0, SCREEN.x, 3.0), Color(INK, a))
		_fx.draw_rect(Rect2(0, SCREEN.y - (i + 1) * 3.0, SCREEN.x, 3.0), Color(INK, a))
	for p in _particles:
		var flick := 0.75 + 0.25 * sin(_time * 6.0 + p.phase)
		_fx.draw_rect(Rect2(p.pos.floor(), Vector2(p.size, p.size)), Color(p.color, p.color.a * flick))
	if _main_page.visible:
		_fx.draw_texture_rect_region(COG, Rect2(16, 15, 28, 28), Rect2(int(_time * 5.0) % 12 * 28.0, 0, 28, 28))
		_fx.draw_rect(Rect2(48, 52, 175, 1), Color(BRASS, 0.45))
		_fx.draw_rect(Rect2(222, 51, 3, 3), Color(BRASS, 0.7))
	elif _settings_page.visible:
		_fx.draw_rect(Rect2(14, 27, 186, 1), Color(BRASS, 0.45)) # čára pod nadpisem jako u výběru kapitoly
	else:
		_fx.draw_rect(Rect2(14, 27, 292, 1), Color(BRASS, 0.45))
	if chapters and chapter_scroll.get_v_scroll_bar().visible: # šipky naznačí, že seznam pokračuje
		var bar := chapter_scroll.get_v_scroll_bar()
		if bar.value > 0.5:
			_fx.draw_colored_polygon(PackedVector2Array([Vector2(78, 30), Vector2(82, 30), Vector2(80, 28)]), BRASS_LIGHT)
		if bar.value < bar.max_value - bar.page - 0.5:
			_fx.draw_colored_polygon(PackedVector2Array([Vector2(78, 161), Vector2(82, 161), Vector2(80, 163)]), BRASS_LIGHT)

func _draw_pips():
	var ch: Dictionary = CHAPTERS[_selected]
	var got := _crystals_got(ch)
	for i in ch.total:
		_pips.draw_texture_rect_region(PIP, Rect2(i * 7.0, 0, 7, 9), Rect2(0.0 if i < got else 7.0, 0, 7, 9))
