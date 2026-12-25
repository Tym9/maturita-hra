extends Node2D

# Mířidlo a indikátor akcí (útok hasákem / přitahovací hák) podle kurzoru myši (nebo páčky) a aktivního slotu.

const TEXTURE := preload("res://assets/props/reticle.png") # hasák: mimo, v dosahu, nepřítel; hák: mimo, kotva

var player: CharacterBody2D = null
var pulse_time: float = 0.0

func _ready():
	player = get_parent() as CharacterBody2D
	z_index = 20

func _process(delta):
	pulse_time += delta
	if not is_instance_valid(player):
		visible = false
		return
	
	visible = true
	global_position = player.aim_point()
	queue_redraw()

func _draw():
	if not is_instance_valid(player):
		return
	match player.active_item_id():
		"wrench":
			var enemy_near: bool = get_tree().get_nodes_in_group("enemies").any(func(e): return is_instance_valid(e) and player.global_position.distance_to(e.global_position) <= 46.0)
			if enemy_near:
				_sight(2)
			elif player.global_position.distance_to(global_position) <= 42.0:
				_sight(1)
			else:
				_sight(0, 0.6)
		"grapple_hook":
			var info: Dictionary = player.get_hook_aim_info()
			match info.get("type", "none"):
				"enemy":
					_dots(info.pos, Color(1.0, 0.29, 0.17, 0.6))
					_sight(2)
				"anchor":
					_dots(info.pos, Color(0.44, 0.94, 0.82, 0.6))
					_sight(4)
				_:
					_sight(3, 0.6)
		_: # prázdný slot
			draw_rect(Rect2(-1, -1, 2, 2), Color(0.6, 0.6, 0.6, 0.3))

## Mířidlo `frame` z TEXTURE; barevná (něco jde trefit) jemně pulzují.
func _sight(frame: int, alpha := 1.0):
	var px := Vector2(17, 17) * (1.0 + 0.08 * sin(pulse_time * 6.0) if alpha == 1.0 else 1.0)
	draw_texture_rect_region(TEXTURE, Rect2(-px / 2.0, px), Rect2(frame * 17.0, 0, 17, 17), Color(1, 1, 1, alpha))

## Tečkovaná dráha háku od hráče k zásahu.
func _dots(hit: Vector2, color: Color):
	var from := to_local(player.global_position)
	var to := to_local(hit)
	for d in range(8, int(from.distance_to(to)), 6):
		draw_rect(Rect2(from.move_toward(to, d).floor(), Vector2(2, 2)), color)
