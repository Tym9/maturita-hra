class_name Gate
extends StaticBody2D

## Mosazná brána otevíraná přepínačem (GateSwitch). Počátek = levý horní roh.
## Otevřená brána ztratí kolizi a zasune se nahoru. Brána arény (`arena`, ASCII `|`) začíná otevřená:
## miniboss ji zavře, když hráč vejde do arény, a po porážce zase otevře.

@export var size: Vector2 = Vector2(16, 48)
@export var arena: bool = false
## Brána, kterou otevírá přepínač v jiné místnosti (ASCII `"`): klíč jeho vlajky, např. "c3_c04g/Switch".
## Otevře se, až když ji hráč uvidí (vstup do její místnosti).
@export var flag: String = ""

var col: CollisionShape2D = null
var tween: Tween = null

func _ready():
	collision_layer = 1
	col = CollisionShape2D.new()
	col.shape = RectangleShape2D.new()
	col.shape.size = size
	col.position = size / 2.0
	if arena and position.y < 1.0:
		# brána až k hornímu okraji otevřené místnosti: nad okrajem je 24 px volného pásu, kolize sahá i tam
		col.shape.size.y += 32.0
		col.position.y -= 16.0
	add_child(col)
	if arena:
		add_to_group("arena_gates")
		open(false)
	if flag != "":
		add_to_group("flag_gates")
		if SaveManager.get_flag(flag):
			open(false)
		Global.room_entered.connect(func(id: String):
			if Room.of(self) and id == Room.of(self).room_id:
				check_flag())

func check_flag():
	if not is_open() and SaveManager.get_flag(flag):
		open()

func is_open() -> bool:
	return col.disabled

func open(animate: bool = true):
	col.set_deferred("disabled", true)
	if tween:
		tween.kill()
	if not animate:
		hide()
		return
	Audio.play("gate_open")
	tween = create_tween()
	tween.tween_property(self, "scale:y", 0.05, 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_callback(hide)

## Zavře bránu (aréna minibosse): vysune se dolů, kolize hned.
func close():
	col.set_deferred("disabled", false)
	if tween:
		tween.kill()
	show()
	scale.y = 0.05
	Audio.play("gate_close")
	tween = create_tween()
	tween.tween_property(self, "scale:y", 1.0, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func _draw():
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.2, 0.14, 0.08))
	for x in range(2, int(size.x), 5):
		draw_rect(Rect2(x, 0, 2, size.y), Color(0.85, 0.65, 0.28))
	draw_rect(Rect2(0, 0, size.x, 3), Color(0.55, 0.4, 0.2))
