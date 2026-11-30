extends Control

# Ukazatel zdraví (0–100 životů) vlevo nahoře: mosazný rámeček jako u bosse, ryska po každém
# běžném zásahu (25), ubraný kus chvíli svítí a dojíždí. Otřes při zásahu, zelený záblesk při léčení,
# při nízkém zdraví výplň pulzuje. Jméno a metoda set_hearts zůstaly ze srdíček, ať se nemění volající.

const BAR_W: float = 50.0
const BAR_H: float = 5.0
const LAG_DELAY: float = 0.4 # jak dlouho ubraný kus stojí, než začne dojíždět
const LAG_SPEED: float = 60.0 # životů za sekundu
const LOW_HEALTH: int = 25

const COL_FRAME := Color(0.72, 0.55, 0.25)
const COL_BACK := Color(0.08, 0.06, 0.1)
const COL_FILL := Color(0.9, 0.3, 0.25)
const COL_LAG := Color(1, 0.95, 0.8)
const COL_HEAL := Color(0.45, 1.0, 0.6)
const COL_TICK := Color(0.08, 0.06, 0.1, 0.55)
# Toxicita (pilulky) pod ukazatelem zdraví: zelená -> fialová, ryska na 50, nad 50 bliká
const TOX_LIMIT: float = 50.0
const COL_TOX_LOW := Color(0.45, 0.9, 0.35)
const COL_TOX_HIGH := Color(0.75, 0.3, 1.0)

var max_hearts: int = 100
var current_hearts: int = 100
var lag_value: float = 100.0
var lag_timer: float = 0.0
var shake_timer: float = 0.0
var flash_timer: float = 0.0
var pulse_time: float = 0.0
var first_set: bool = true
var toxicity: float = 0.0
var pill_text: String = "" # aktivní účinky a dojezd se zbývajícím časem, vedle počtu smrtí (nahoře je ukazatel bosse)

## Stav pilulek od hráče (každý snímek, dokud nějaký účinek nebo toxicita trvá).
func set_pills(tox: float, stim: float, vision: float, comedown: float, damp: float = 0.0):
	toxicity = tox
	var parts: PackedStringArray = []
	if stim > 0.0:
		parts.append("▲ %d s" % ceili(stim))
	if vision > 0.0:
		parts.append("◉ %d s" % ceili(vision))
	if damp > 0.0:
		parts.append("▼ %d s" % ceili(damp))
	if comedown > 0.0:
		parts.append("dojezd %d s" % ceili(comedown))
	pill_text = "  ".join(parts)
	queue_redraw()

func set_hearts(current: int, maximum: int):
	current = maxi(current, 0)
	if first_set: # načtení / start: bez otřesu a dojíždění
		first_set = false
		lag_value = current
	elif current < current_hearts:
		shake_timer = 0.25
		lag_timer = LAG_DELAY
		lag_value = maxf(lag_value, current_hearts) # rychlé zásahy za sebou se sčítají do jednoho kusu
	elif current > current_hearts:
		flash_timer = 0.35
		lag_value = current
	current_hearts = current
	max_hearts = maxi(maximum, 1)
	queue_redraw()

func _process(delta):
	var redraw := false
	if shake_timer > 0:
		shake_timer -= delta
		redraw = true
	if flash_timer > 0:
		flash_timer -= delta
		redraw = true
	if lag_value > current_hearts:
		if lag_timer > 0:
			lag_timer -= delta
		else:
			lag_value = move_toward(lag_value, current_hearts, LAG_SPEED * delta)
		redraw = true
	if (current_hearts > 0 and current_hearts <= LOW_HEALTH) or toxicity > TOX_LIMIT:
		pulse_time += delta
		redraw = true
	if redraw:
		queue_redraw()

func _draw():
	var o := Vector2(2, 2)
	if shake_timer > 0:
		o += Vector2(randf_range(-1.2, 1.2), randf_range(-1.2, 1.2))
	draw_rect(Rect2(o - Vector2(2, 2), Vector2(BAR_W + 4, BAR_H + 4)), COL_FRAME)
	draw_rect(Rect2(o - Vector2(1, 1), Vector2(BAR_W + 2, BAR_H + 2)), COL_BACK)
	var lag_w := BAR_W * lag_value / max_hearts
	draw_rect(Rect2(o, Vector2(lag_w, BAR_H)), COL_LAG)
	var fill := COL_FILL
	if flash_timer > 0:
		fill = COL_HEAL
	elif current_hearts <= LOW_HEALTH:
		fill = COL_FILL.lightened(0.35 * (sin(pulse_time * 8.0) + 1.0) * 0.5)
	draw_rect(Rect2(o, Vector2(BAR_W * current_hearts / max_hearts, BAR_H)), fill)
	var hp := 25
	while hp < max_hearts:
		draw_rect(Rect2(o + Vector2(roundf(BAR_W * hp / max_hearts), 0), Vector2(1, BAR_H)), COL_TICK)
		hp += 25
	if toxicity > 0.0:
		var ty := o.y + BAR_H + 3
		draw_rect(Rect2(o.x - 1, ty - 1, BAR_W + 2, 4), COL_BACK)
		var tox_col := COL_TOX_LOW.lerp(COL_TOX_HIGH, clampf(toxicity / 100.0, 0.0, 1.0))
		if toxicity > TOX_LIMIT and sin(pulse_time * 10.0) > 0.0:
			tox_col = tox_col.lightened(0.45)
		draw_rect(Rect2(o.x, ty, BAR_W * minf(toxicity, 100.0) / 100.0, 2), tox_col)
		draw_rect(Rect2(o.x + BAR_W * TOX_LIMIT / 100.0, ty - 1, 1, 4), COL_FRAME)
	if not pill_text.is_empty():
		draw_string(ThemeDB.fallback_font, Vector2(52, 23), pill_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, COL_TOX_HIGH.lightened(0.3))
