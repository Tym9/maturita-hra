extends StaticBody2D

## Padající / drolící se plošina (CrumblingPlatform).
## Když na ni hráč dopadne, začne se 0.5 s třást, poté se zřítí (ztratí kolizi).
## Po 2.5 s se automaticky obnoví na původním místě.

const TEXTURE := preload("res://assets/hazards/crumble.png") # řádek 0 shnilá prkna, 1 rezavý rošt; levý kraj, střed, pravý kraj
const IRON := [RoomDecor.STYLE_CITY, RoomDecor.STYLE_FOUNDRY, RoomDecor.STYLE_REACTOR]
const FALL_TIME := 0.6 # s, jak dlouho jsou vidět padající kusy

@export var width: float = 32.0
@export var height: float = 10.0
@export var collapse_delay: float = 0.5
@export var respawn_delay: float = 2.5

enum State { SOLID, SHAKING, FALLEN, RESPAWNING }

var state: State = State.SOLID
var shake_timer: float = 0.0
var respawn_timer: float = 0.0
var shake_offset: Vector2 = Vector2.ZERO
var texture_row: int = 0

@onready var collision_shape = $CollisionShape2D
@onready var step_zone = $StepZone

func _ready():
	add_to_group("platforms")
	add_to_group("room_reset")
	var room := Room.of(self)
	var decor := room.get_node_or_null("Decor") as RoomDecor if room else null
	texture_row = 1 if decor and decor.style in IRON else 0
	if step_zone:
		step_zone.body_entered.connect(_on_step_zone_entered)
	if collision_shape and collision_shape.shape is RectangleShape2D:
		collision_shape.shape = collision_shape.shape.duplicate()
		collision_shape.shape.size = Vector2(width, height)

func _physics_process(delta):
	match state:
		State.SOLID:
			return # stojí a nemění se, není co překreslovat
		State.SHAKING:
			shake_timer -= delta
			# Třesení ze strany na stranu
			shake_offset = Vector2(randf_range(-1.5, 1.5), randf_range(-0.5, 0.5))
			if shake_timer <= 0:
				_collapse()
		State.FALLEN:
			respawn_timer -= delta
			if respawn_timer <= 0:
				_respawn()
				
	queue_redraw()

func _on_step_zone_entered(body):
	if state == State.SOLID and body.is_in_group("player"):
		state = State.SHAKING
		shake_timer = collapse_delay
		Audio.play("crumble", -6.0, 1.3)

func _collapse():
	state = State.FALLEN
	Audio.play("crumble")
	respawn_timer = respawn_delay
	shake_offset = Vector2.ZERO
	if collision_shape:
		collision_shape.disabled = true
	if step_zone:
		step_zone.monitoring = false

func _respawn():
	state = State.SOLID
	shake_offset = Vector2.ZERO
	queue_redraw()
	if collision_shape:
		collision_shape.disabled = false
	if step_zone:
		step_zone.monitoring = true
	
	# Plynulé obnovení
	modulate.a = 0.0
	var tw = create_tween()
	tw.tween_property(self, "modulate:a", 1.0, 0.25)

func _draw():
	var tint := Color.WHITE
	if state == State.SHAKING and fmod(shake_timer, 0.12) < 0.06:
		tint = Color(1.5, 1.05, 0.75) # varování: těsně před pádem problikává do oranžova
	var end := minf(16.0, width * 0.5)
	_piece(0.0, 0.0, end, tint)
	var x := end
	while x < width - end:
		var w := minf(16.0, width - end - x)
		_piece(x, 16.0, w, tint)
		x += w
	_piece(width - end, 48.0 - end, end, tint)

## Kus plošiny od `x` široký `w` (`from` = sloupec v textuře). Zřícený kus padá, každý trochu jinak, a mizí.
func _piece(x: float, from: float, w: float, tint: Color):
	var at := Vector2(x - width * 0.5, -height * 0.5 - 1.0) + shake_offset.round()
	if state == State.FALLEN:
		var t := respawn_delay - respawn_timer - fposmod(x * 0.37, 0.1)
		if t > FALL_TIME:
			return
		at.y += roundf(260.0 * maxf(t, 0.0) * maxf(t, 0.0))
		tint.a = 1.0 - maxf(t, 0.0) / FALL_TIME
	draw_texture_rect_region(TEXTURE, Rect2(at, Vector2(w, 16)), Rect2(from, texture_row * 16.0, w, 16), tint)
