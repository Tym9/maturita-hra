extends Control

## UI Menu pauzy (vyvolá se klávesou ESC).
## Umožňuje pokračovat ve hře, uložit hru (SaveManager), vrátit se na checkpoint nebo odejít do menu.

@onready var status_label = $CenterContainer/Panel/VBoxContainer/StatusLabel
@onready var btn_resume = $CenterContainer/Panel/VBoxContainer/BtnResume
@onready var btn_save = $CenterContainer/Panel/VBoxContainer/BtnSave
@onready var btn_checkpoint = $CenterContainer/Panel/VBoxContainer/BtnCheckpoint
@onready var btn_menu = $CenterContainer/Panel/VBoxContainer/BtnMainMenu
@onready var btn_grab_mode = $CenterContainer/Panel/VBoxContainer/BtnGrabMode
@onready var crystals_label = $CenterContainer/Panel/VBoxContainer/CrystalsLabel

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	if btn_resume:
		btn_resume.pressed.connect(_on_resume_pressed)
	if btn_save:
		btn_save.pressed.connect(_on_save_pressed)
	if btn_checkpoint:
		btn_checkpoint.pressed.connect(_on_checkpoint_pressed)
	if btn_grab_mode:
		btn_grab_mode.text = Global.grab_mode_label()
		btn_grab_mode.pressed.connect(func():
			Global.toggle_grab_mode()
			btn_grab_mode.text = Global.grab_mode_label())
	if btn_menu:
		btn_menu.pressed.connect(_on_menu_pressed)
	if btn_grab_mode: # hlasitost: posuvníky hudby a efektů v jednom řádku, jinak se pauza nevejde do 180 px
		var row := HBoxContainer.new()
		row.custom_minimum_size.y = btn_grab_mode.get_combined_minimum_size().y
		row.add_theme_constant_override("separation", 3)
		for bus in ["Music", "SFX"]:
			var label := Label.new()
			label.text = "Hudba" if bus == "Music" else "Efekty"
			label.add_theme_font_size_override("font_size", 7)
			label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			row.add_child(label)
			row.add_child(_volume_slider(bus))
		btn_grab_mode.add_sibling(row)
		var panel: Control = $CenterContainer/Panel
		panel.custom_minimum_size.y = panel.get_node("VBoxContainer").get_combined_minimum_size().y + 8 # panel neroste s obsahem

## Tenký mosazný posuvník (výchozí vzhled Godotu je na 320 × 180 px moc velký).
func _volume_slider(bus: String) -> HSlider:
	var s := HSlider.new()
	s.name = "Volume" + bus
	s.max_value = 1.0
	s.step = 0.05
	s.value = Audio.get_volume(bus)
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var track := StyleBoxFlat.new()
	track.bg_color = Color(0.22, 0.18, 0.28)
	track.content_margin_top = 1.5
	track.content_margin_bottom = 1.5
	var fill := track.duplicate()
	fill.bg_color = Color(0.85, 0.65, 0.28)
	s.add_theme_stylebox_override("slider", track)
	s.add_theme_stylebox_override("grabber_area", fill)
	s.add_theme_stylebox_override("grabber_area_highlight", fill)
	var img := Image.create(3, 8, false, Image.FORMAT_RGBA8)
	img.fill(Color(1.0, 0.86, 0.5))
	var grab := ImageTexture.create_from_image(img)
	for icon in ["grabber", "grabber_highlight"]:
		s.add_theme_icon_override(icon, grab)
	s.value_changed.connect(func(v: float): Audio.set_volume(bus, v))
	return s

func _unhandled_input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			# Pokud je otevřen dialog nebo inventář, ESC je může zavřít přednostně
			if DialogueManager.is_active:
				DialogueManager.close_dialogue()
				get_viewport().set_input_as_handled()
				return
			# Otevřený krám, batoh nebo truhla se zavře jako první, pauza až dalším Esc
			for w in get_tree().get_nodes_in_group("shop_windows"):
				w.close()
				get_viewport().set_input_as_handled()
				return
			for w in get_tree().get_nodes_in_group("backpack_windows"):
				if w.visible:
					w.close_backpack()
					get_viewport().set_input_as_handled()
					return
			for c in get_tree().get_nodes_in_group("chests"):
				if c.is_window_active:
					c.chest_window.close_window()
					get_viewport().set_input_as_handled()
					return
			toggle_pause()
			get_viewport().set_input_as_handled()

func toggle_pause():
	var new_state = not get_tree().paused
	get_tree().paused = new_state
	visible = new_state
	if visible and status_label:
		status_label.text = ""
	if visible and crystals_label:
		# Krystaly této kapitoly podle trvalých záznamů (velké tajemství zvlášť)
		var s := CollectibleCrystal.scene_stats(get_tree())
		crystals_label.text = "Krystaly: %d/%d" % [s.got, s.total] + ("   Velký: %d/%d" % [s.grand_got, s.grand_total] if s.grand_total > 0 else "") \
			+ "   K utracení: %d" % SaveManager.wallet()
		crystals_label.visible = s.total + s.grand_total > 0 or SaveManager.wallet() > 0

func _on_resume_pressed():
	toggle_pause()

func _on_save_pressed():
	var ok = SaveManager.save_game()
	if status_label:
		if ok:
			status_label.text = "✓ HRA ULOŽENA!"
			status_label.modulate = Color(0.4, 1.0, 0.4)
		else:
			status_label.text = "✗ CHYBA PŘI UKLÁDÁNÍ"
			status_label.modulate = Color(1.0, 0.4, 0.4)

func _on_checkpoint_pressed():
	toggle_pause()
	var players = get_tree().get_nodes_in_group("player")
	if not players.is_empty():
		# Jako Retry v Celeste: počítá se jako smrt (vrátí krystaly, klíče a resetuje místnost)
		players[0].die()

func _on_menu_pressed():
	get_tree().paused = false
	visible = false
	get_tree().change_scene_to_file("res://main_menu.tscn")
