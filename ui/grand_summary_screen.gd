extends Control

## Celková souhrnná tabulka po dohrání hry (Grand Total Summary / Game Completed).
## Zobrazuje:
## - Celkový herní čas
## - Celkový počet sebraných krystalů (X / součet dohraných kapitol)
## - Celkový počet úmrtí hráče
## - Celkový počet eliminovaných nepřátel a spolknutých pilulek (obojí mění epilog)
## - Detailní rozpad statistik po jednotlivých etapách (prolog, kapitoly 1–7, boss)
## - Tlačítko pro návrat do hlavního menu.
## Otevře ji poražený Správce reaktoru (reactor_warden.gd, end_scene).

@onready var total_time_val = $CenterContainer/Panel/Margin/VBox/TotalStats/TimeVal
@onready var total_crystals_val = $CenterContainer/Panel/Margin/VBox/TotalStats/CrystalsVal
@onready var total_deaths_val = $CenterContainer/Panel/Margin/VBox/TotalStats/DeathsVal
@onready var total_kills_val = $CenterContainer/Panel/Margin/VBox/TotalStats/KillsVal
@onready var stage_rows_container = $CenterContainer/Panel/Margin/VBox/StageRows
@onready var btn_main_menu = $CenterContainer/Panel/Margin/VBox/BtnMainMenu

func _ready():
	theme = GameTheme.make()
	GameTheme.backdrop(self, RoomDecor.STYLE_MOUNTAIN)
	GameTheme.sink(stage_rows_container)
	_populate_grand_summary()
	if btn_main_menu:
		btn_main_menu.pressed.connect(_on_main_menu_pressed)
		btn_main_menu.grab_focus()

func _populate_grand_summary():
	if total_time_val:
		total_time_val.text = Global.format_time(Global.total_time)
	if total_crystals_val:
		var got := 0
		var total := 0
		for st in Global.completed_stages:
			got += int(st.get("crystals", 0))
			total += int(st.get("max_crystals", 0))
		total_crystals_val.text = "%d / %d" % [got, total]
		if not SaveManager.progress.grand.is_empty():
			total_crystals_val.text += " + velké %d / %d" % [SaveManager.progress.grand.size(), SaveManager.GRAND_TOTAL]
	if total_deaths_val:
		total_deaths_val.text = str(Global.death_count)
	if total_kills_val:
		total_kills_val.text = str(Global.kill_count)
		var icon := TextureRect.new()
		icon.texture = ItemData.create("stim_pill").icon
		icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		var pills := total_kills_val.duplicate()
		pills.text = str(Global.pill_count)
		total_kills_val.add_sibling(icon)
		icon.add_sibling(pills)
		
	# Vyplnění řádků pro jednotlivé etapy
	if stage_rows_container:
		for child in stage_rows_container.get_children():
			child.queue_free()
			
		var stages = Global.completed_stages
		for st in stages:
			var row = HBoxContainer.new()
			row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			
			row.add_child(_cell(st.get("title", "Etapa"), GameTheme.CREAM))
			row.get_child(0).size_flags_horizontal = Control.SIZE_EXPAND_FILL
			if int(st.get("max_crystals", 0)) > 0: # sál bosse krystaly nemá
				row.add_child(_cell("%d/%d" % [st.get("crystals", 0), st.max_crystals], Color(0.35, 0.95, 1.0)))
			var time := _cell(Global.format_time(st.get("time", 0.0)), GameTheme.GOLD)
			time.custom_minimum_size.x = 34
			time.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			row.add_child(time)
			
			stage_rows_container.add_child(row)

func _cell(text: String, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 6)
	l.add_theme_color_override("font_color", color)
	return l

func _on_main_menu_pressed():
	Global.reset_all_stats()
	get_tree().change_scene_to_file("res://main_menu.tscn")
