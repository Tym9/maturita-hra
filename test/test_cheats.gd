extends SceneTree

## Cheaty (Global.cheats): kód ↑ ↑ ↓ ↓ ← → ← → B A je zapne (i s ↑ navíc na začátku), hráč pak nebere zásahy,
## má plnou výdrž a dash, nástroje fungují bez předmětu; stejný kód je zase vypne. Nic se neukládá.
## Spuštění: godot --headless --path . -s res://test/test_cheats.gd

var fails := 0
var Global: Node # autoload není při kompilaci -s skriptu vidět

func _ok(cond: bool, msg: String):
	if cond:
		print("[PASS] ", msg)
	else:
		fails += 1
		printerr("[FAIL] ", msg)

func _init():
	_run.call_deferred()

func _type(keys: Array):
	for k in keys:
		var ev := InputEventKey.new()
		ev.keycode = k
		ev.pressed = true
		Global._input(ev)

func _run():
	Global = root.get_node("Global")
	var world := Node2D.new()
	root.add_child(world)
	var p = load("res://player.tscn").instantiate()
	world.add_child(p)
	await physics_frame

	_ok(not Global.cheats, "po spuštění jsou cheaty vypnuté")
	_type([KEY_UP] + Global.CHEAT_CODE.slice(0, 9) + [KEY_X])
	_ok(not Global.cheats, "špatná poslední klávesa cheaty nezapne")
	_type([KEY_UP] + Global.CHEAT_CODE)
	_ok(Global.cheats, "kód (i s ↑ navíc) cheaty zapne")

	var hp: int = p.health
	p.take_damage(p.HIT_DAMAGE)
	_ok(p.health == hp, "s cheaty zásah nebere životy")
	_ok(p.is_item_ready("wrench") and p._has_tool("grapple_hook"), "nástroje fungují bez předmětu v batohu")
	p.stamina = 0.0
	p.can_dash = false
	await physics_frame
	_ok(p.stamina == p.stamina_max and p.can_dash, "výdrž i dash se hned doplní")

	_type(Global.CHEAT_CODE)
	_ok(not Global.cheats, "stejný kód cheaty vypne")
	p.take_damage(p.HIT_DAMAGE)
	_ok(p.health == hp - p.HIT_DAMAGE, "bez cheatů zásah zase bere životy")
	_ok(not p.is_item_ready("wrench"), "bez cheatů hasák bez předmětu nefunguje")

	print("FAILS: ", fails)
	quit(1 if fails else 0)
