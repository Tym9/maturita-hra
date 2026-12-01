extends SceneTree

## Hlavní menu: každá kapitola vede na existující scénu, seznam kapitol se posouvá kolečkem myši
## i nad tlačítky, výběr z klávesnice posune seznam k vybrané kapitole a Esc vrátí hlavní nabídku.
## Nastavení: posuvníky hlasitosti mění Audio, lezení a celá obrazovka se přepínají, Esc vrátí nabídku.
## Menu nemaže uložení (Nová hra se tu nemačká); settings.cfg, který Nastavení mění, test zálohuje a vrátí.
## Spuštění: godot --headless --path . -s res://test/test_main_menu.gd

var fails := 0

func _ok(cond: bool, msg: String):
	if cond:
		print("[PASS] ", msg)
	else:
		fails += 1
		printerr("[FAIL] ", msg)

func _frames(n: int):
	for i in n:
		await process_frame

func _init():
	_run.call_deferred()

func _wheel(at: Vector2, down: bool):
	for pressed in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_WHEEL_DOWN if down else MOUSE_BUTTON_WHEEL_UP
		e.pressed = pressed
		e.factor = 1.0
		e.position = at
		e.global_position = at
		root.push_input(e, true) # souřadnice viewportu 320×180, ne okna

func _run():
	var settings_backup := FileAccess.get_file_as_string("user://settings.cfg") if FileAccess.file_exists("user://settings.cfg") else ""
	change_scene_to_file("res://main_menu.tscn")
	await _frames(5)
	var m = current_scene
	for ch in m.CHAPTERS:
		_ok(ResourceLoader.exists(ch.scene), "kapitola %s vede na existující scénu %s" % [ch.name, ch.scene])
	_ok(m.chapter_buttons.size() == m.CHAPTERS.size(), "seznam má tlačítko pro každou kapitolu (%d)" % m.chapter_buttons.size())

	m._show_chapters()
	await _frames(3)
	_ok(m._chapter_page.visible and not m._main_page.visible, "Výběr kapitoly otevře stránku kapitol")
	var scroll: ScrollContainer = m.chapter_scroll
	_ok(scroll.get_v_scroll_bar().max_value <= scroll.size.y + 1.0, "všech %d kapitol se vejde bez posouvání" % m.CHAPTERS.size())

	# Seznam delší než okno (jako po přidání dalších kapitol): kolečko nad tlačítkem musí posouvat
	scroll.size.y = m.ROW_H * 3
	m.chapter_buttons[0].grab_focus()
	await _frames(3)
	scroll.scroll_vertical = 0
	await _frames(2)
	var over: Vector2 = m.chapter_buttons[1].get_global_rect().get_center()
	_wheel(over, true)
	await _frames(2)
	_ok(scroll.scroll_vertical == int(m.ROW_H), "kolečko dolů nad tlačítkem kapitoly posune seznam o řádek (%d px)" % scroll.scroll_vertical)
	var after_down := scroll.scroll_vertical
	_wheel(over, false)
	await _frames(2)
	_ok(scroll.scroll_vertical == after_down - int(m.ROW_H), "kolečko nahoru posune seznam zpět (%d px)" % scroll.scroll_vertical)

	# Výběr šipkami: poslední kapitola se posune do okna
	var last: Button = m.chapter_buttons[-1]
	last.grab_focus()
	await _frames(3)
	var view := scroll.get_global_rect().grow(0.5)
	_ok(view.encloses(last.get_global_rect()), "vybraná poslední kapitola je vidět (posun %d px)" % scroll.scroll_vertical)
	_ok(m._card_name.text == m.CHAPTERS[-1].name, "karta ukazuje vybranou kapitolu (%s)" % m._card_name.text)
	m.chapter_buttons[0].grab_focus()
	await _frames(3)
	_ok(scroll.scroll_vertical == 0, "výběr první kapitoly vrátí seznam nahoru")

	# Esc = zpět do hlavní nabídky
	var esc := InputEventAction.new()
	esc.action = "ui_cancel"
	esc.pressed = true
	root.push_input(esc)
	await _frames(2)
	_ok(m._main_page.visible and not m._chapter_page.visible, "Esc vrátí hlavní nabídku")
	_ok(m.btn_chapters.has_focus(), "po návratu je vybrané tlačítko Výběr kapitoly")

	# Nastavení
	var audio: Node = root.get_node("Audio")
	var global: Node = root.get_node("Global")
	m.btn_settings.pressed.emit()
	await _frames(2)
	_ok(m._settings_page.visible and not m._main_page.visible, "Nastavení otevře svou stránku")
	_ok(m.volume_sliders.size() == 2 and m.volume_sliders[0].has_focus(), "dva posuvníky hlasitosti, vybraný je první (hudba)")
	m.volume_sliders[0].value = 0.45
	m.volume_sliders[1].value = 0.7
	_ok(is_equal_approx(audio.get_volume("Music"), 0.45) and is_equal_approx(audio.get_volume("SFX"), 0.7), "posuvníky mění hlasitost hudby a efektů")
	var grab_before: int = global.grab_mode
	m.btn_grab_mode.pressed.emit()
	_ok(global.grab_mode != grab_before and m.btn_grab_mode.text == global.grab_mode_label(), "lezení se přepíná v Nastavení (%s)" % m.btn_grab_mode.text)
	var fs_before: bool = global.fullscreen
	m.btn_fullscreen.pressed.emit()
	_ok(global.fullscreen != fs_before and m.btn_fullscreen.text == global.fullscreen_label(), "celá obrazovka se přepíná (%s)" % m.btn_fullscreen.text)
	m.btn_fullscreen.pressed.emit()
	m.btn_grab_mode.pressed.emit()
	root.push_input(esc)
	await _frames(2)
	_ok(m._main_page.visible and not m._settings_page.visible and m.btn_settings.has_focus(), "Esc z Nastavení vrátí nabídku s vybraným Nastavením")

	if settings_backup.is_empty():
		DirAccess.remove_absolute("user://settings.cfg")
	else:
		FileAccess.open("user://settings.cfg", FileAccess.WRITE).store_string(settings_backup)

	print("\n== test_main_menu: %d chyb ==" % fails)
	quit(1 if fails > 0 else 0)
