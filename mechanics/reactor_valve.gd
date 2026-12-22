class_name ReactorValve
extends Node2D

## Ventil za poraženým Správcem: [X] ho otočí, sál potemní, reaktor utichne a `turned` pustí epilog.
## Vytvoří ho reactor_warden.gd po smrti bosse. Počátek = podlaha.

signal turned

const TURN_TIME := 2.5
const REACH := 28.0

var turning := false
var angle := 0.0
var clock := 0.0
var player: Node2D = null
var prompt := Node2D.new()
var dark := ColorRect.new()

func _ready():
	prompt.set_script(preload("res://npc/interact_prompt.gd"))
	prompt.text = "[X] Ventil"
	prompt.position = Vector2(0, -48)
	add_child(prompt)
	dark.color = Color(0.02, 0.03, 0.06, 0.0)
	dark.size = Room.SCREEN * 2.0
	dark.position = -Room.SCREEN
	dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dark.z_index = 20
	add_child(dark)

func _process(delta):
	clock += delta
	player = get_tree().get_first_node_in_group("player")
	prompt.visible = not turning and _in_reach()
	queue_redraw()

func _in_reach() -> bool:
	return is_instance_valid(player) and not player.is_dying and absf(player.global_position.x - global_position.x) < REACH and absf(player.global_position.y - global_position.y) < 40.0

func _unhandled_input(event):
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_X and not turning and _in_reach():
		get_viewport().set_input_as_handled()
		turn()

func turn():
	turning = true
	player.is_talking = true # hráč stojí a drží kolo
	Audio.play("gate_open")
	var tw := create_tween()
	tw.tween_property(self, "angle", TAU * 1.5, TURN_TIME).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_property(dark, "color:a", 1.0, TURN_TIME).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tw.tween_callback(func(): turned.emit())

func _draw():
	var brass := Color(0.88, 0.66, 0.28)
	var hub := Vector2(0, -22)
	draw_rect(Rect2(-4, -22, 8, 22), Color(0.28, 0.28, 0.34))
	draw_rect(Rect2(-9, -4, 18, 4), Color(0.4, 0.32, 0.2))
	draw_circle(hub, 15.0 + sin(clock * 4.0), Color(0.3, 0.95, 0.85, 0.12))
	draw_arc(hub, 11.0, 0.0, TAU, 24, brass, 3.0)
	for i in 3:
		var d := Vector2.from_angle(angle + PI * i / 3.0) * 11.0
		draw_line(hub - d, hub + d, brass, 2.0)
	draw_circle(hub, 3.0, Color(0.75, 0.25, 0.2))
