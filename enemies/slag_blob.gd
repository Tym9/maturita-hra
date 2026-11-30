class_name SlagBlob
extends Area2D

## Hrouda strusky, kterou hází Struskový golem (nebo kámen z gondoly): letí obloukem, hráče zasáhne (běžný zásah),
## o zeď nebo zem se rozprskne. Skupina enemy_projectiles = smrt hráče ji uklidí.

const GRAVITY := 420.0
const RADIUS := 4.0

var velocity := Vector2.ZERO
var life: float = 4.0
var rock: bool = false # kámen (lanovková hlídka) místo strusky: jen jiná barva

## Rychlost, se kterou hrouda z `from` dopadne na `to` za `time` s.
static func aim(from: Vector2, to: Vector2, time: float) -> Vector2:
	return Vector2((to.x - from.x) / time, (to.y - from.y) / time - 0.5 * GRAVITY * time)

func _ready():
	add_to_group("enemy_projectiles")
	collision_layer = 0
	collision_mask = 1
	var c := CollisionShape2D.new()
	c.shape = CircleShape2D.new()
	c.shape.radius = RADIUS
	add_child(c)
	body_entered.connect(_on_body_entered)

func _physics_process(delta):
	velocity.y += GRAVITY * delta
	position += velocity * delta
	life -= delta
	if life <= 0.0:
		queue_free()
	queue_redraw()

func _on_body_entered(body):
	if body.is_in_group("player"):
		body.take_damage(Player.HIT_DAMAGE, global_position)
	queue_free()

func _draw():
	if rock:
		draw_circle(Vector2.ZERO, RADIUS + 1.0, Color(0.25, 0.22, 0.22))
		draw_circle(Vector2(-1, -1), RADIUS * 0.6, Color(0.55, 0.52, 0.5))
		return
	draw_circle(Vector2.ZERO, RADIUS + 1.5, Color(1.0, 0.35, 0.05, 0.35))
	draw_circle(Vector2.ZERO, RADIUS, Color(1.0, 0.45, 0.1))
	draw_circle(Vector2(-1, -1), RADIUS * 0.45, Color(1.0, 0.9, 0.4))
