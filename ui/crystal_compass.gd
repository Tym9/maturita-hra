extends Node2D

## Šipka k nejbližšímu nesebranému krystalu (psychedelikum Krystalový prach). Je to dítě hráče a obíhá
## ho ve vzdálenosti RADIUS (u malé obrazovky čitelnější než šipka u okraje). Hledá ve všech místnostech
## kapitoly, protože kapitola má instancované všechny; když nic nezbývá nebo je krystal u hráče, nekreslí se.

const RADIUS: float = 22.0
const COL := Color(0.8, 0.5, 1.0)

var target: Node2D = null

func _ready():
	visible = false
	z_index = 20

func _process(_delta):
	if visible:
		target = nearest_crystal()
		queue_redraw()

## Nejbližší krystal, který ještě není sebraný (ani dřív), nikoho nenásleduje a neuletěl.
func nearest_crystal() -> Node2D:
	var best: Node2D = null
	var best_d := INF
	for c in get_tree().get_nodes_in_group("collectibles"):
		if not (c is CollectibleCrystal) or c.is_collected or c.follow_player or c.flown or SaveManager.has_crystal(c.id):
			continue
		var d := global_position.distance_squared_to(c.global_position)
		if d < best_d:
			best_d = d
			best = c
	return best

func _draw():
	if target == null:
		return
	var to := to_local(target.global_position) # to_local: hráč může být převrácený gravitací
	if to.length() < RADIUS + 8.0:
		return
	var dir := to.normalized()
	var tip := dir * (RADIUS + 6.0)
	var base := dir * RADIUS
	var side := dir.orthogonal() * 4.0
	var a := 0.7 + 0.3 * sin(Time.get_ticks_msec() * 0.008)
	draw_colored_polygon(PackedVector2Array([tip, base + side, base - side]), Color(COL, a))
	draw_polyline(PackedVector2Array([tip, base + side, base - side, tip]), Color(0.1, 0.03, 0.15, 0.9), 1.0)
