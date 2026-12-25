extends Area2D

# Lékárnička / steampunková souprava první pomoci
# Obnovuje hráči Player.HEALTH_PACK_HEAL životů, s plným zdravím se uloží do batohu. Je jich málo a leží mimo hlavní cestu.

const TEXTURE := preload("res://assets/items/health_pack.png")

var hover_time: float = 0.0
var base_y: float = 0.0
var is_collected: bool = false

func _ready():
	base_y = position.y
	body_entered.connect(_on_body_entered)
	z_index = 5

func _process(delta):
	if is_collected:
		return
	hover_time += delta
	position.y = base_y + sin(hover_time * 3.5) * 3.0
	queue_redraw()

func _draw():
	if is_collected:
		return
	draw_circle(Vector2.ZERO, 10.0 + sin(hover_time * 4.0), Color(0.3, 0.95, 0.6, 0.16)) # léčivá záře
	draw_texture(TEXTURE, Vector2(-8, -8))

func _on_body_entered(body):
	if is_collected:
		return
	if body.name == "Player":
		if body.has_method("heal"):
			if body.heal(Player.HEALTH_PACK_HEAL) or _store(body):
				is_collected = true
				_play_pickup_fx()

func _store(player) -> bool:
	var inv = player.grid_inventory
	if inv.items.filter(func(e): return e["data"].id == "health_pack").size() >= ShopWindow.LIMITS["health_pack"]:
		return false
	var stored: bool = inv.add_item_auto(ItemData.create("health_pack"))
	if stored:
		Audio.play("buy")
	return stored

func _play_pickup_fx():
	var tw = create_tween()
	tw.set_parallel(true)
	tw.tween_property(self, "scale", Vector2(1.5, 1.5), 0.15)
	tw.tween_property(self, "modulate:a", 0.0, 0.15)
	tw.chain().tween_callback(queue_free)
