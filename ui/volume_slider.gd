class_name VolumeSlider
extends HSlider

## Posuvník hlasitosti (pauza, Nastavení v hlavním menu): tenká mosazná dráha, hodnota 0–1 jde rovnou
## do Audio.set_volume (platí hned a uloží se). Výchozí vzhled Godotu je na 320 × 180 px moc velký.
## Výběr z klávesnice ukazuje světlejší a vyšší jezdec, šipky vlevo / vpravo mění hlasitost po 5 %.

const TRACK := Color(0.22, 0.18, 0.28)
const FILL := Color(0.85, 0.65, 0.28)

var bus := "Music"

func _init(p_bus := "Music"):
	bus = p_bus
	name = "Volume" + bus
	max_value = 1.0
	step = 0.05
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var track := StyleBoxFlat.new()
	track.bg_color = TRACK
	track.content_margin_top = 1.5
	track.content_margin_bottom = 1.5
	var fill := track.duplicate()
	fill.bg_color = FILL
	add_theme_stylebox_override("slider", track)
	add_theme_stylebox_override("grabber_area", fill)
	add_theme_stylebox_override("grabber_area_highlight", fill)
	add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	add_theme_icon_override("grabber", _grabber(Color(1.0, 0.86, 0.5), 8))
	add_theme_icon_override("grabber_highlight", _grabber(Color(1.0, 0.97, 0.85), 10))
	value = Audio.get_volume(bus)
	value_changed.connect(func(v: float): Audio.set_volume(bus, v))

func _grabber(color: Color, height: int) -> ImageTexture:
	var img := Image.create(3, height, false, Image.FORMAT_RGBA8)
	img.fill(color)
	return ImageTexture.create_from_image(img)
