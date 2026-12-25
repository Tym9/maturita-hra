extends Area2D

## Časovaná parní tryska (SteamVent).
## Periodicky chrlí horkou páru, která hráče popálí (1 HP) a odhodí tlakem.
## Fáze ze sdílených hodin (BeatClock): IDLE -> WARN (syčení/varování) -> BLAST (výtrysk páry);
## trysky se stejným `offset` jsou synchronní a po room_reset začínají znovu od IDLE.

enum State { IDLE, WARN, BLAST }

const TEXTURE := preload("res://assets/props/vent.png") # snímek = State
const STEAM := preload("res://assets/props/steam.png") # obláček ve 4 velikostech
const HITBOX_MARGIN := 3.0

@export var idle_time: float = 2.0
@export var warn_time: float = 0.5
@export var blast_time: float = 1.0
@export var offset: float = 0.0
@export var blast_length: float = 64.0
@export var blast_direction: Vector2 = Vector2.UP # UP, DOWN, LEFT, RIGHT

var current_state: State = State.IDLE
var anim_time: float = 0.0
var player_was_hit: bool = false

@onready var collision_shape = $CollisionShape2D

func _ready():
	add_to_group("hazards")
	blast_direction = blast_direction.normalized()
	# Oblast páry podle směru a délky výtrysku, o pár px užší než kreslený sloup (16 px).
	# Vlastní tvar: sdílený zdroj ze scény by změna velikosti přepsala všem tryskám.
	collision_shape.shape = RectangleShape2D.new()
	collision_shape.shape.size = Vector2(16.0 - 2.0 * HITBOX_MARGIN, blast_length - HITBOX_MARGIN)
	collision_shape.rotation = Vector2.UP.angle_to(blast_direction)
	collision_shape.position = blast_direction * (blast_length / 2.0)

func _physics_process(delta):
	anim_time += delta
	var p := BeatClock.phase(idle_time + warn_time + blast_time, offset)
	if p < idle_time:
		current_state = State.IDLE
	elif p < idle_time + warn_time:
		current_state = State.WARN
	else:
		current_state = State.BLAST
	# Zásah jen při vstupu do páry (ne každý snímek), jinak by se odhoz sčítal
	var player = HazardKill.player_in(self) if current_state == State.BLAST else null
	if player and not player_was_hit:
		_hit_player(player)
	player_was_hit = player != null
	queue_redraw()

func _hit_player(player: CharacterBody2D):
	if player.has_method("take_damage"):
		player.take_damage(Player.HIT_DAMAGE, global_position)
	player.velocity += blast_direction * 260.0

func _draw():
	draw_set_transform(Vector2.ZERO, Vector2.UP.angle_to(blast_direction))
	match current_state:
		State.IDLE: # drobné unikání páry
			var t := fmod(anim_time * 0.8, 1.0)
			_puff(Vector2(0, -7.0 - 9.0 * t), 0, Color(1, 1, 1, 0.5 * (1.0 - t)))
		State.WARN: # syčí a rozžhaví se
			for i in 3:
				var t := fmod(anim_time * 3.0 + i / 3.0, 1.0)
				_puff(Vector2(randf_range(-2.0, 2.0) + (i - 1) * 3.0, -6.0 - 12.0 * t), 0, Color(1.0, 0.75, 0.5, 1.0 - t))
		State.BLAST: # sloup páry: u trysky žhavě oranžový, nahoře bílý
			draw_rect(Rect2(-6.0, -blast_length, 12.0, blast_length), Color(1.0, 0.95, 0.9, 0.35))
			var count := ceili(blast_length / 4.0)
			for i in count:
				var up := fposmod(i * 4.0 + anim_time * 170.0, blast_length)
				var heat := clampf(1.0 - up / 26.0, 0.0, 1.0)
				_puff(Vector2(sin(i * 2.4) * 4.0, -4.0 - up), 2 if up < 14.0 else 3, Color.WHITE.lerp(Color(1.0, 0.5, 0.2), heat))
	draw_texture_rect_region(TEXTURE, Rect2(-9, -6, 18, 7), Rect2(18.0 * current_state, 0, 18, 7))

func _puff(at: Vector2, step: int, tint: Color):
	draw_texture_rect_region(STEAM, Rect2(at - Vector2(6, 6), Vector2(12, 12)), Rect2(step * 12.0, 0, 12, 12), tint)
