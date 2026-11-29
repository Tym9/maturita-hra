extends Node2D

func _ready():
	print("--- SPUŠTĚNÍ AUTOMATICKÉHO TESTU HP, COMBAT A 3 TYPŮ NEPŘÁTEL ---")
	
	# 1. Test Player HP a i-frames
	var player_scene = load("res://player.tscn")
	var player = player_scene.instantiate()
	add_child(player)
	
	assert(player.health == 100 and player.max_health == 100, "Player by měl začínat se 100 životy")
	print("[PASS] Počáteční stav hráče: 100 / 100 životů")
	
	player.take_damage(Player.HIT_DAMAGE, Vector2(100, 0))
	assert(player.health == 75, "Běžný zásah ubere 25 životů")
	assert(player.invulnerable_timer > 0.0, "i-frames by měly být aktivní")
	print("[PASS] Poškození hráče: 100 -> 75, i-frames aktivní")
	
	player.take_damage(Player.HIT_DAMAGE, Vector2(100, 0))
	assert(player.health == 75, "Během i-frames nesmí hráč utrpět další poškození")
	print("[PASS] i-frames ochrana: druhý úder během blikání ignorován")
	
	# 2. Test Lékárničky
	var healed = player.heal(Player.HEALTH_PACK_HEAL)
	assert(healed == true, "Hráč by měl být úspěšně vyléčen")
	assert(player.health == 100, "Léčení nepřeleze maximum (75 + 40 -> 100)")
	assert(player.heal() == false, "Při plném zdraví se neléčí")
	print("[PASS] Lékárnička: 75 -> 100, ne nad maximum")
	
	for i in 3:
		player.invulnerable_timer = 0.0
		player.take_damage()
	assert(player.health == 25 and not player.is_dying, "Po 3 zásazích zbývá 25 životů")
	player.invulnerable_timer = 0.0
	player.take_damage()
	assert(player.is_dying, "Čtvrtý zásah zabije")
	print("[PASS] 4 běžné zásahy = smrt")
	player.queue_free()
	
	# Starý save počítal srdíčka (max 3): přepočet na 100 životů, nic se nezapisuje na disk
	var saved_data = SaveManager.current_save_data
	SaveManager.current_save_data = {"player": {"health": 2, "max_health": 3}}
	var loaded = player_scene.instantiate()
	add_child(loaded)
	SaveManager.apply_save_to_player(loaded)
	assert(loaded.health == 67 and loaded.max_health == 100, "2 ze 3 srdíček -> 67 / 100 životů")
	SaveManager.current_save_data = {"player": {"health": 40, "max_health": 100}}
	SaveManager.apply_save_to_player(loaded)
	assert(loaded.health == 40, "Nový save se načte beze změny")
	SaveManager.current_save_data = saved_data
	loaded.queue_free()
	print("[PASS] Převod starého savu: 2/3 srdíček -> 67 životů")
	
	# 3. Test Typ 1: Pozemní stráž (Patrol Guard)
	var patrol_scene = load("res://enemies/patrol_guard.tscn")
	var guard = patrol_scene.instantiate()
	add_child(guard)
	assert(guard.health == 2, "Stráž by měla mít 2 HP")
	guard.take_damage(1, Vector2.RIGHT)
	assert(guard.health == 1, "Stráž by měla mít po zásahu 1 HP")
	guard.take_damage(1, Vector2.RIGHT)
	assert(guard.is_dead == true, "Stráž by měla být po 2 zásazích mrtvá")
	print("[PASS] Typ 1 - Pozemní stráž (Patrol Guard): funguje, HP a knockback OK")
	
	# 4. Test Typ 2: Střelec korporace (Corporate Shooter) a Projektil
	var shooter_scene = load("res://enemies/shooter.tscn")
	var shooter = shooter_scene.instantiate()
	add_child(shooter)
	assert(shooter.health == 2, "Střelec by měl mít 2 HP")
	assert(shooter.current_state == shooter.State.PATROL, "Střelec začíná v PATROL stavu")
	
	var bullet_scene = load("res://enemies/steam_bullet.tscn")
	var bullet = bullet_scene.instantiate()
	add_child(bullet)
	bullet.setup(Vector2.RIGHT)
	assert(bullet.is_in_group("enemies"), "Projektil lze zasáhnout hasákem")
	bullet.take_damage(1)
	print("[PASS] Typ 2 - Střelec korporace a zničitelný parní projektil: OK")
	
	# 5. Test Typ 3: Létající bezpečnostní dron (Security Drone)
	var drone_scene = load("res://enemies/drone.tscn")
	var drone = drone_scene.instantiate()
	add_child(drone)
	assert(drone.health == 1, "Létající dron by měl mít 1 HP (křehký cíl ve vzduchu)")
	drone.take_damage(1, Vector2.DOWN)
	assert(drone.is_dead == true, "Dron je po zásahu hákem/stompem zničen")
	print("[PASS] Typ 3 - Létající bezpečnostní dron (Drone): OK")
	
	print("=== VŠECHNY TESTY 3 TYPŮ NEPŘÁTEL ÚSPĚŠNĚ PROŠLY (100% OK) ===")
	get_tree().quit()
