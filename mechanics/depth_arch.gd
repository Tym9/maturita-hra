@tool
class_name DepthArch
extends Area2D

## Svítící oblouk mezi popředím a pozadím (ASCII `/`, svislý běh = výška, ve stejných buňkách obou mřížek).
## Každý dotyk přepne místnost do druhé vrstvy (DepthLayer). Počátek = levý horní roh.
## Kolem musí být v obou vrstvách volno, jinak by hráč po přepnutí uvízl ve zdi (hlídá level_check.py).

@export var height: int = 2 # dlaždice

var anim: float = 0.0

func _ready():
	if Engine.is_editor_hint():
		return
	collision_layer = 0
	collision_mask = 1
	var col := CollisionShape2D.new()
	col.shape = RectangleShape2D.new()
	col.shape.size = Vector2(6, height * 16)
	col.position = Vector2(8, height * 8)
	add_child(col)
	body_entered.connect(func(body):
		if body.is_in_group("player") and not body.is_dying:
			Audio.play("gravity", -4.0, 1.3)
			DepthLayer.flip.call_deferred(Room.of(self))) # uprostřed fyzikálního kroku se kolize měnit nesmí

func _process(delta):
	anim += delta
	queue_redraw()

func _draw():
	var h := height * 16.0
	var glow := 0.5 + 0.2 * sin(anim * 3.0)
	draw_rect(Rect2(1, 2, 14, h - 2), Color(0.25, 0.95, 0.8, glow * 0.45))
	for i in 3: # stoupající proužky světla
		draw_rect(Rect2(3 + i * 4, h - 3 - fmod(anim * 14.0 + i * 11.0, h - 8.0), 2, 3), Color(0.8, 1.0, 0.95, glow))
	var brass := Color(0.85, 0.65, 0.28)
	draw_rect(Rect2(-1, 2, 3, h - 2), brass)
	draw_rect(Rect2(14, 2, 3, h - 2), brass)
	draw_rect(Rect2(1, -1, 14, 3), brass)
	draw_rect(Rect2(6, -3, 4, 4), Color(0.25, 0.95, 0.8))
