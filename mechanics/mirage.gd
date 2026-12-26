@tool
class_name Mirage
extends RhythmBlock

## Přelud: plošina z krystalového prachu na zkratce ke krystalu. Pevná je, jen když je hráč otrávený (toxicita nad 50),
## při 25 až 50 je vidět jen obrys, čistý hráč nevidí nic. Hlavní cesta ji nikdy nesmí potřebovat.

const FADE_MARGIN := 6.0 # o kolik nad hranicí už bliká, že zmizí
const COL := Color(0.75, 0.45, 1.0)

var toxicity := 0.0

func _wants_solid() -> bool:
	var player := get_tree().get_first_node_in_group("player") as Player
	toxicity = player.toxicity if player else 0.0
	warning = toxicity > Player.TOX_LIMIT and toxicity < Player.TOX_LIMIT + FADE_MARGIN
	return toxicity > Player.TOX_LIMIT

func _draw():
	var rect := Rect2(Vector2.ZERO, Vector2(size) * TILE)
	if solid or Engine.is_editor_hint():
		var blink := warning and fmod(BeatClock.time, 0.2) < 0.1
		draw_rect(rect, Color(COL, 0.3 if blink else 0.6))
		for x in range(3, int(rect.size.x), 8): # zrnka prachu se pomalu vlní
			var y := 6.0 + 4.0 * sin(Time.get_ticks_msec() * 0.003 + x)
			draw_rect(Rect2(x, y, 2, 2), COL.lightened(0.6))
		draw_rect(rect.grow(-0.5), COL.lightened(0.3), false, 1.0)
	elif toxicity >= Player.TOX_WIRED:
		draw_rect(rect.grow(-0.5), Color(COL, 0.3), false, 1.0)
