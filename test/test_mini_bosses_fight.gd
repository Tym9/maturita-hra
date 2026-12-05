extends SceneTree

## Poctivý souboj s každým minibossem. Na rozdíl od test_mini_bosses.gd (který stavy přepíná ručně) tu
## boss běží celou dobu se svou vlastní AI: test mu nemění stav, časovač, pozici ani životy a nevolá
## take_hit. Hráče ovládá bot jen tím, co má hráč: akce move_left/right, jump, crouch, dash, grab
## a hasák = perform_melee_attack (to, co dělá klávesa F), mířený myší. Změny stavu bosse (telegrafy)
## bot vidí až po REACT snímcích (reakce člověka); pohyb bosse a střel vidí hned, jako člověk na obrazovce.
## Hráč dostává skutečné zásahy a nepoužívá lékárničky. Když umře, hra místnost resetuje (boss znovu
## s plnými životy) a bot to zkusí znovu od dveří arény (cesta od checkpointu ke dveřím se netestuje).
## Výsledek každého bosse: vyhrál / pokusy / čas / ztracené zdraví.
## Režim lezení je hráčův (settings.cfg); `--grab=auto|button` ho na dobu testu přepne (soubor se pak vrátí).
## Spuštění: godot --headless --path . --fixed-fps 60 -s res://test/test_mini_bosses_fight.gd [-- --boss=c1 --runs=3 --grab=auto --log --trace]

const REACT := 12 # snímků = 0.2 s
const ATTEMPTS := 4
const FIGHT_LIMIT := 150.0 # s na jeden pokus
const SWING_GAP := 20 # snímků mezi údery hasákem (~3 rány/s, jako mačkání F)
const KEYS := ["move_left", "move_right", "jump", "crouch", "dash", "grab"]

## door = kde bot stojí před arénou (px v místnosti), items = výbava, kterou hráč v té kapitole má
const BOSSES := [
	{"id": "c1", "chapter": "res://levels/c1/chapter1.tscn", "room": "c1_c04", "door": Vector2(56, 119), "items": ["wrench"]},
	{"id": "c2", "chapter": "res://levels/c2/chapter2.tscn", "room": "c2_c01", "door": Vector2(40, 151), "items": ["wrench"]},
	{"id": "c3", "chapter": "res://levels/c3/chapter3.tscn", "room": "c3_d01", "door": Vector2(372, 151), "items": ["wrench"]},
	{"id": "c4", "chapter": "res://levels/c4/chapter4.tscn", "room": "c4_c07", "door": Vector2(40, 103), "items": ["wrench"]},
	{"id": "c5", "chapter": "res://levels/c5/chapter5.tscn", "room": "c5_d01", "door": Vector2(296, 135), "items": ["wrench", "gravity_coil"]},
	{"id": "c6", "chapter": "res://levels/c6/chapter6.tscn", "room": "c6_d01", "door": Vector2(312, 135), "items": ["wrench", "gravity_coil"]},
	{"id": "c7", "chapter": "res://levels/c7/chapter7.tscn", "room": "c7_d01", "door": Vector2(392, 135), "items": ["wrench", "gravity_coil"]},
]

var fails := 0
var verbose := false
var trace := false
var SaveManager: Node
var player: Node
var room: Node2D
var boss: Node
var keys := {}
var prev := {}
var jump_hold := 0
var swing_wait := 0
var hist: Array = []
var mem := {}
var t := 0.0
var log_lines: Array = []
var mouse_k := Vector2.ONE # obrazovka -> viewport (kalibrace)
var mouse_c := Vector2.ZERO

func _ok(cond: bool, msg: String):
	if cond:
		print("[PASS] ", msg)
	else:
		fails += 1
		printerr("[FAIL] ", msg)

func _read(path: String) -> String:
	return FileAccess.get_file_as_string(path) if FileAccess.file_exists(path) else ""

func _restore(path: String, content: String):
	if content.is_empty():
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
		return
	FileAccess.open(path, FileAccess.WRITE).store_string(content)

func _init():
	call_deferred("_run")

func _run():
	SaveManager = root.get_node("SaveManager")
	var args := OS.get_cmdline_user_args()
	trace = args.has("--trace")
	verbose = args.has("--log") or trace
	var only := ""
	var runs := 1
	var grab := ""
	for a in args:
		if a.begins_with("--boss="):
			only = a.trim_prefix("--boss=")
		if a.begins_with("--runs="):
			runs = int(a.trim_prefix("--runs="))
		if a.begins_with("--grab="):
			grab = a.trim_prefix("--grab=")
	var save_backup := _read(SaveManager.SAVE_PATH)
	var progress_backup := _read(SaveManager.PROGRESS_PATH)
	var global := root.get_node("Global")
	var settings_backup := _read(global.SETTINGS_PATH)
	if grab != "":
		global.grab_mode = 1 if grab == "auto" else 0
	print("Lezení: ", "automaticky" if global.grab_mode == 1 else "tlačítkem")
	Input.use_accumulated_input = false
	var results := []
	for spec in BOSSES:
		if only != "" and spec.id != only:
			continue
		for i in runs:
			SaveManager.reset_progress()
			var r: Dictionary = await _fight(spec)
			results.append(r)
	_restore(SaveManager.SAVE_PATH, save_backup)
	_restore(SaveManager.PROGRESS_PATH, progress_backup)
	if grab != "":
		_restore(global.SETTINGS_PATH, settings_backup)
	print("\n=== SOUHRN ===")
	for r in results:
		print("%s %-18s %s  pokusů %d, čas posledního %.1f s, zásahů %d (ztráta %d HP), poslední pokus skončil s %d HP" % [
			r.id, r.title, "PORAŽEN" if r.won else "NEPORAŽEN", r.attempts, r.time, r.hits, r.lost, r.end_hp])
	print("FAILS: ", fails)
	quit(1 if fails else 0)

# ---------------------------------------------------------------- souboj

func _load(spec: Dictionary):
	_release_all()
	paused = false # přechod místnosti zmrazí strom; nová scéna by jinak zůstala stát
	change_scene_to_file(spec.chapter)
	for i in 120:
		await process_frame
		if current_scene and current_scene.scene_file_path == spec.chapter:
			break
	await _frames(4)
	current_scene.teleport_to(spec.room)
	await _frames(6)
	player = current_scene.get_node("Player")
	room = current_scene.find_child(spec.room, true, false)
	var item_data = load("res://mechanics/item_data.gd")
	var inv = player.grid_inventory
	for i in inv.SLOT_COUNT:
		inv.unequip_item(i)
	for id in spec.items:
		if not inv.has_item(id):
			inv.add_item_auto(item_data.create(id))
	for i in spec.items.size():
		player.is_item_ready(spec.items[i]) # nasadí do volného slotu jako hra
	player.select_hotbar_slot(0)
	_calibrate_mouse()

func _frames(n: int):
	for i in n:
		await physics_frame

func _boss() -> Node:
	for n in room.get_children():
		if n.has_method("start_fight") and not n.is_queued_for_deletion():
			return n
	return null

func _fight(spec: Dictionary) -> Dictionary:
	await _load(spec)
	boss = _boss()
	var res := {"id": spec.id, "title": boss.title if boss else "?", "won": false, "attempts": 0, "time": 0.0, "hits": 0, "lost": 0, "end_hp": 0}
	if boss == null:
		_ok(false, "%s: v %s není boss" % [spec.id, spec.room])
		return res
	print("\n--- %s %s (%s) ---" % [spec.id, boss.title, spec.room])
	for attempt in ATTEMPTS:
		res.attempts = attempt + 1
		log_lines.clear()
		var outcome: String = await _attempt(spec, res)
		res.time = t
		res.end_hp = player.health if outcome != "death" else 0
		print("  pokus %d: %s za %.1f s, %d HP" % [attempt + 1, outcome, t, res.end_hp])
		if verbose or outcome != "won":
			for l in log_lines:
				print("    ", l)
		if outcome == "won":
			res.won = true
			break
		if outcome.begins_with("limit"):
			player.die() # vypršel čas: reset místnosti jako po smrti, ať další pokus začne od dveří s novým bossem
		await _wait_respawn()
	_ok(res.won, "%s: %s jde porazit skutečným soubojem (pokusů %d)" % [spec.id, res.title, res.attempts])
	if res.won:
		await _frames(3)
		_ok(SaveManager.get_flag("boss_" + spec.id), "%s: příznak boss_%s uložený" % [spec.id, spec.id])
		var gates := room.get_children().filter(func(n): return n.is_in_group("arena_gates"))
		await _frames(40)
		_ok(gates.all(func(g): return g.is_open()), "%s: brány se po výhře otevřely" % spec.id)
	_release_all()
	return res

func _wait_respawn():
	_release_all()
	for i in 240:
		await physics_frame
		if not player.is_dying and _boss() != null and _boss() != boss:
			break
	await _frames(10)
	boss = _boss()

## Jeden pokus: od dveří do arény, pak souboj do výhry, smrti nebo limitu.
func _attempt(spec: Dictionary, res: Dictionary) -> String:
	_release_all()
	player.global_position = room.to_global(spec.door)
	player.velocity = Vector2.ZERO
	await _frames(20)
	boss = _boss()
	mem = {}
	hist.clear()
	t = 0.0
	jump_hold = 0
	swing_wait = 0
	var last_hp: int = player.health
	var last_boss_hp: int = boss.hp
	var entered := false
	for f in int(FIGHT_LIMIT * 60):
		await physics_frame
		if player.is_talking:
			root.get_node("DialogueManager").close_dialogue()
		if not is_instance_valid(boss):
			return "boss zmizel"
		if boss.dead:
			_log("boss poražen")
			_release_all() # jinak by hráč běžel dál do otevřeného východu
			return "won"
		if player.is_dying:
			_log("SMRT (%s)" % _nearest_threat())
			res.hits += 1
			res.lost += last_hp
			return "death"
		if player.health < last_hp:
			res.hits += 1
			res.lost += last_hp - player.health
			_log("zásah %d -> %d HP (%s)" % [last_hp, player.health, _nearest_threat()])
		last_hp = player.health
		if boss.hp != last_boss_hp:
			_log("boss %d -> %d (stav %s)" % [last_boss_hp, boss.hp, str(boss.get("state"))])
			last_boss_hp = boss.hp
		hist.append({"state": boss.get("state")})
		if hist.size() > 120:
			hist.pop_front()
		for k in KEYS:
			keys[k] = false
		if not entered:
			entered = boss.fighting
			if not entered:
				call("_enter_" + spec.id) if has_method("_enter_" + spec.id) else _enter()
			_apply()
			continue
		t += 1.0 / 60.0
		swing_wait -= 1
		call("_bot_" + spec.id)
		_apply()
		if trace and f % 3 == 0:
			_log("p %s v %s  b %s st %s/%s hp %d keys %s" % [P().round(), player.velocity.round(), B().round(), str(boss.get("state")), str(seen()), boss.hp, ",".join(KEYS.filter(func(k): return keys[k]))])
	return "limit %.0f s" % FIGHT_LIMIT

func _enter():
	keys.move_right = true
	if player.is_on_wall() and player.is_on_floor():
		want_jump(16)

func _log(s: String):
	log_lines.append("t=%5.2f %s" % [t, s])

func _nearest_threat() -> String:
	var best := "boss"
	var d: float = player.global_position.distance_to(boss.global_position)
	for n in get_nodes_in_group("enemy_projectiles"):
		var e: float = player.global_position.distance_to(n.global_position)
		if e < d:
			d = e
			best = "střela" if n.scene_file_path.ends_with("steam_bullet.tscn") else ("kámen" if n.get("rock") else "struska")
	for n in get_nodes_in_group("enemies") + get_nodes_in_group("hazards"):
		if n != boss and is_instance_valid(n) and n is Node2D:
			var e: float = player.global_position.distance_to(n.global_position)
			if e < d:
				d = e
				best = String(n.name)
	return "%s %.0f px, boss stav %s" % [best, d, str(boss.get("state"))]

# ---------------------------------------------------------------- vstupy

func _apply():
	if jump_hold > 0:
		keys.jump = true
		jump_hold -= 1
	for k in KEYS:
		var on: bool = keys[k]
		if on and not Input.is_action_pressed(k):
			Input.action_press(k)
		elif not on and Input.is_action_pressed(k):
			Input.action_release(k)
		prev[k] = on

func _release_all():
	for k in KEYS:
		keys[k] = false
		if Input.is_action_pressed(k):
			Input.action_release(k)
		prev[k] = false
	jump_hold = 0

## Skok (na zemi), dvojskok (ve vzduchu) nebo odraz od zdi: skok se drží `hold` snímků (pak jump-cut).
func want_jump(hold: int = 18):
	if not prev.get("jump", false) and jump_hold == 0:
		jump_hold = hold

func go(x: float, tol: float = 3.0) -> bool:
	var dx := x - P().x
	if absf(dx) <= tol:
		return true
	if player.is_on_wall() and signf(player.get_wall_normal().x) == -signf(dx):
		want_jump(10) # schod / hrana před cílem (i visí na zdi): vyskočit nahoru a přes
	var v: float = player.velocity.x
	if signf(v) == signf(dx) and v * v / 2000.0 >= absf(dx) - tol:
		return false # pustit klávesu a dobrzdit třením (1000 px/s², i ve vzduchu), jinak by hráč cíl přejel
	keys["move_right" if dx > 0.0 else "move_left"] = true
	return false

func P() -> Vector2:
	return room.to_local(player.global_position)

func B() -> Vector2:
	return boss.position

## Stav bosse, jak ho bot vidí (o REACT snímků starší).
func seen() -> Variant:
	return hist[maxi(0, hist.size() - 1 - REACT)].state

## Úder hasákem mířený myší na `target` (souřadnice místnosti), jako stisk F.
func swing(target: Vector2):
	if swing_wait > 0 or player.melee_cooldown > 0.0 or player.is_dying or player.is_talking:
		return
	_aim(room.to_global(target))
	player.perform_melee_attack()
	swing_wait = SWING_GAP

func dash(dir: Vector2):
	if dir.x > 0.0: keys.move_right = true
	if dir.x < 0.0: keys.move_left = true
	if dir.y < 0.0: keys.jump = true
	if dir.y > 0.0: keys.crouch = true
	if not prev.get("dash", false):
		keys.dash = true

# Myš: v headless režimu bere viewport polohu z Input; kalibrace obrazovka -> viewport ze dvou bodů.
func _mouse_screen(s: Vector2):
	var ev := InputEventMouseMotion.new()
	ev.position = s
	ev.global_position = s
	Input.parse_input_event(ev)

func _calibrate_mouse():
	var vp := player.get_viewport()
	_mouse_screen(Vector2.ZERO)
	var a: Vector2 = vp.get_mouse_position()
	_mouse_screen(Vector2(400, 300))
	var b: Vector2 = vp.get_mouse_position()
	mouse_k = (b - a) / Vector2(400, 300)
	mouse_c = a

func _aim(world: Vector2):
	var v: Vector2 = player.get_canvas_transform() * world
	_mouse_screen((v - mouse_c) / mouse_k)
	var err: float = player.get_global_mouse_position().distance_to(world)
	if err > 2.0 and not mem.get("aim_warned", false):
		mem.aim_warned = true
		_log("VAROVÁNÍ: míření myší ujelo o %.1f px" % err)

## Projektily bosse (střely, hroudy, kameny) v souřadnicích místnosti s rychlostí.
func shots() -> Array:
	var out := []
	for n in get_nodes_in_group("enemy_projectiles"):
		if not is_instance_valid(n) or n.is_queued_for_deletion():
			continue
		var v: Vector2 = n.velocity if "velocity" in n else n.direction * n.speed
		out.append({"pos": room.to_local(n.global_position), "vel": v})
	return out

## Přiletí něco k hráči do `within` s? (lineární odhad, nejbližší přiblížení pod `r` px)
func incoming(within: float, r: float = 14.0) -> Dictionary:
	var p := P()
	for s in shots():
		var rel: Vector2 = s.pos - p
		var v: Vector2 = s.vel
		var vv := v.length_squared()
		if vv < 1.0:
			continue
		var tc := clampf(-rel.dot(v) / vv, 0.0, within)
		if tc <= 0.0 and rel.length() > r:
			continue
		if (rel + v * tc).length() < r:
			return {"t": tc, "shot": s}
	return {}

# ---------------------------------------------------------------- boti

## c1 Kapitán hlídky (jak radí Brann: výpad do zdi = omráčení, pak mlátit i shora). Pod dřevěnými římsami
## (sloupce 6-8 a 14-16) se nedá vyskočit nad kapitána, takže bot stojí na římse: kapitán dojde pod ni
## nebo vyrazí výpadem do zdi pod druhou římsou; omráčeného bot seskočí a mlátí (hasák, dupnutí), pak
## uteče volným pruhem uprostřed na druhou římsu. Rázové vlny přeskakuje.
const C1_PERCH := [104.0, 264.0] # kde na římse stát (u vnější hrany, odkud se seskočí na kapitána u zdi)
const C1_LAUNCH := [[88.0, 158.0], [210.0, 288.0]] # odkud se na římsu vyskočí (volné sloupce)
func _bot_c1():
	var p := P()
	var b := B()
	var dx := b.x - p.x
	var adx := absf(dx)
	var on_floor: bool = player.is_on_floor()
	var st = seen()
	var lunging: bool = absf(boss.velocity.x) > 150.0
	var perched: bool = on_floor and p.y < 60.0
	var plank_i: int = 0 if p.x < 184.0 else 1
	if boss.state == 4 and st == 4: # omráčený u zdi: seskočit na něj a mlátit
		var wall := -1.0 if b.x < 184.0 else 1.0
		if perched:
			keys["move_left" if wall < 0.0 else "move_right"] = true # přes vnější hranu římsy dolů na něj
		elif not on_floor and p.y < 100.0:
			go(b.x, 3.0)
		else:
			go(b.x - wall * 20.0, 4.0)
		if p.distance_to(b) < 40.0:
			swing(b)
		mem.target = 1 - (0 if b.x < 184.0 else 1)
		return
	if perched:
		if mem.get("hop", -1) == plank_i:
			mem.hop = -1 # doskočil na druhou římsu
		if mem.get("hop", -1) == -1 and adx < 64.0 and not lunging and st != 2 and st != 5:
			mem.hop = 1 - plank_i # kapitán je pod římsou: přeskok na druhou
		if mem.hop != -1:
			go(C1_PERCH[mem.hop], 2.0)
			want_jump(30)
			mem.target = mem.hop
		else:
			go(C1_PERCH[plank_i], 3.0)
			mem.target = plank_i
		return
	if not on_floor:
		var tgt: int = mem.get("target", plank_i)
		if p.y < 58.0:
			go(C1_PERCH[tgt], 2.0)
		elif player.velocity.y > -40.0 and player.air_jumps_left > 0:
			want_jump(30) # dvojskok nahoru k římse
		return
	mem.hop = -1
	if not incoming(0.3, 16.0).is_empty():
		want_jump(14) # rázová vlna
		return
	# na zemi: na římsu dál od kapitána, odrazit se z volného sloupce na téhle straně od něj
	var tgt := 0 if b.x > 184.0 else 1
	var best := INF
	var launch := p.x
	for i in 2:
		for lx in C1_LAUNCH[i]:
			if signf(lx - b.x) == signf(p.x - b.x) and absf(lx - b.x) > 30.0:
				var cost := absf(lx - p.x) + (0.0 if i == tgt else 60.0)
				if cost < best:
					best = cost
					launch = lx
					mem.target = i
	if go(launch, 2.0):
		want_jump(30)

## c2 Matka dronů: čekat na podlaze mimo mříž (narazila by do ní), na konci zamíření (rudý paprsek 0.7 s)
## uskočit stranou, ať narazí do podlahy; omráčenou mlátit, když se zvedá, odstoupit; malé drony srazit hasákem.
const C2_HOME := 216.0 # podlaha vpravo od mříže (mříž sloupce 8-11), vlevo od galerie
func _bot_c2():
	var p := P()
	var b := B()
	var st = seen()
	var on_floor: bool = player.is_on_floor()
	for d in get_nodes_in_group("enemies"):
		if d != boss and is_instance_valid(d) and not d.is_dead:
			var dp: Vector2 = room.to_local(d.global_position)
			if dp.distance_to(p) < 44.0:
				swing(dp)
	if boss.state == 4 and st == 4: # omráčená na zemi
		go(b.x + (-28.0 if p.x < b.x else 28.0), 4.0) # hasák dosáhne, ale hráč se jí nedotýká (probudí se bez varování)
		if p.distance_to(b) < 40.0:
			swing(b)
		mem.erase("lock_t")
		return
	if boss.state == 5 or boss.state == 4: # zvedá se: pryč z cesty
		if absf(b.x - p.x) < 30.0:
			keys["move_left" if p.x < b.x or p.x > 228.0 else "move_right"] = true
		return
	if st == 2 and not mem.has("lock_t"):
		mem.lock_t = t # rudý paprsek vidět (o reakci později než začal)
	if mem.has("lock_t") and t - mem.lock_t >= 0.7 - REACT / 60.0 - 0.12:
		mem.dodge_until = t + 0.45
		mem.erase("lock_t")
	if mem.get("dodge_until", 0.0) > t:
		keys.move_left = true
		return
	if st != 2:
		mem.erase("lock_t")
	if on_floor and not incoming(0.25, 14.0).is_empty():
		want_jump(14)
	go(C2_HOME, 6.0)

## c3 Věžní kanonýr: salvu přečkat pod mosaznou římsou (střely do ní narazí; vpravo od ventilu pod ní),
## při přebíjení vyskočit ze schodu u pravé brány na římsu a mlátit otevřený kotel, pak zpátky pod římsu.
const C3_HIDE := 535.0 # pod římsou (x 496-560), vpravo od ventilu x 520, vlevo od schodu x 544
const C3_LAUNCH := 572.0 # ze schodu (podlaha x 544+ o 16 px výš) se na římsu dá vyskočit
func _bot_c3():
	var p := P()
	var b := B()
	var st = seen()
	var on_floor: bool = player.is_on_floor()
	var on_ledge: bool = on_floor and p.y < 60.0
	if boss.state == 3 and st == 3: # přebíjí: nahoru a mlátit
		if p.distance_to(b) < 44.0:
			swing(b)
		if on_ledge:
			go(clampf(b.x + 12.0, 503.0, 553.0), 3.0)
		elif on_floor:
			if go(C3_LAUNCH, 3.0):
				want_jump(18) # pustit ve vrcholu, hned dvojskok
		elif p.y > 110.0:
			go(C3_LAUNCH, 3.0) # ještě skok na schod
		else:
			if p.y < 58.0:
				go(clampf(b.x + 12.0, 503.0, 553.0), 3.0)
			elif player.velocity.y > -40.0 and player.air_jumps_left > 0:
				want_jump(30)
		return
	if p.y < 100.0: # na římse / ve vzduchu: přes pravý konec římsy dolů na schod
		go(580.0, 3.0)
		return
	if on_floor and p.x > 414.0 and p.x < 430.0 and player.velocity.x > 0.0:
		want_jump(5) # nízký skok přes pružinu (x 440), jinak vystřelí hráče do děla
	go(C3_HIDE, 1.5)

## c4 Lanovková hlídka (jak radí text sedla): vylézt na sloup, když gondola odjíždí doleva, nahoře držet
## místo proti větru, salvu přeskočit a zakotvenou gondolu mlátit hasákem z vrcholu sloupu.
const C4_TOP := 251.0 # na vrcholu sloupu (x 240-272, vrch y 48), u levé hrany
const C4_CLIMB_X := 233.0 # podlaha mezi h3 a sloupem, hned u jeho levé stěny
func _bot_c4():
	var p := P()
	var b := B()
	var st = seen()
	var on_floor: bool = player.is_on_floor()
	var on_top: bool = on_floor and p.y < 45.0
	var inc := incoming(0.25, 14.0)
	if boss.state == 3 and st == 3 and p.distance_to(b) < 46.0:
		swing(b)
	if on_top:
		mem.climb = false
		if not incoming(0.08, 14.0).is_empty():
			want_jump(16) # salva letí vodorovně: vyskočit až těsně před první střelou
		go(C4_TOP, 2.0)
		return
	var behind: bool = p.x > 256.0 and p.y > 45.0 # za sloupem (u pravé brány)
	if mem.get("climb", false) or behind: # leze po stěně sloupu (zleva, nebo zprava, když spadl za něj)
		mem.climb = true
		keys.grab = true
		keys.jump = p.y > 45.0
		if p.y > 46.0:
			keys["move_right" if p.x < 256.0 else "move_left"] = true # do stěny
		else:
			go(C4_TOP, 2.0) # nad vrcholem: nepřeletět ho
		if on_floor and (p.x > C4_CLIMB_X - 4.0) and not prev.get("jump", false):
			want_jump(30)
		return
	if not on_floor:
		if p.y < 45.0:
			go(C4_TOP, 2.0) # nad vrcholem sloupu (skok přes salvu, vítr)
			if player.velocity.y > 0.0 and not incoming(0.15, 14.0).is_empty():
				want_jump(16) # ještě letí další střela: dvojskok
		return
	if not inc.is_empty(): # kámen nebo střela: uhnout
		keys["move_left" if inc.shot.vel.x > 0.0 or p.x > 228.0 else "move_right"] = true
		return
	if go(C4_CLIMB_X, 2.0):
		var leaving: bool = boss.state == 0 and boss.dir < 0.0 and b.x < 200.0
		if leaving or boss.state == 3:
			mem.climb = true

## c5 Struskový golem: stát na kamenné římse dál od golema (záplava sahá 24 px nad podlahu, římsa 32 px),
## hroudám uhýbat po římse; když vychladne (šedý), dashovat skrz něj (4) a zpátky (4), pak zpátky na římsu.
## Golem dojde až k boku římsy a jeho žhavá hlava sahá nad ni, takže se stojí jen na vzdálenější části římsy.
const C5_LEDGE := [Vector2(336.0, 384.0), Vector2(528.0, 576.0)] # x od-do kamenných říms (vrch y 112)
const C5_STAND := [[343.0, 365.0], [545.0, 562.0]] # kde na římse stát (mezi konci se uhýbá hroudám)
const C5_LAUNCH := [398.0, 514.0] # odkud na římsu vyskočit (z boku od středu arény)
func _bot_c5():
	var p := P()
	var b := B()
	var st = seen()
	var on_floor: bool = player.is_on_floor()
	var on_ledge: bool = on_floor and p.y < 108.0
	if boss.state == 4 and st == 4: # vychladlý: dash skrz
		if not mem.has("cool_t"):
			mem.cool_t = t
		var dx := b.x - p.x
		var budget: float = 2.5 / boss._speed() - REACT / 60.0 - 0.6
		if boss.window_damage < 8 and t - mem.cool_t < budget:
			var room_left: float = b.x - 336.0
			var dir := signf(dx) if absf(dx) > 10.0 else (-1.0 if room_left > 592.0 - b.x else 1.0)
			if absf(dx) < 70.0 and t - mem.get("dash_t", -9.0) > 0.35 and player.dash_cooldown <= 0.0 and (player.can_dash or on_floor):
				dash(Vector2(dir, 0.0))
				mem.dash_t = t
			elif p.distance_to(b) < 40.0:
				swing(b)
			elif on_floor:
				go(b.x - signf(dx) * 40.0, 8.0)
			return
	else:
		mem.erase("cool_t")
	# jinak na římsu dál od golema
	var li: int = 0 if absf(b.x - 360.0) > absf(b.x - 552.0) else 1
	if on_ledge:
		li = 0 if p.x < 456.0 else 1
		var land := _blob_landing(p, 14.0)
		if land != Vector2.INF:
			mem.end = 0 if absf(land.x - C5_STAND[li][0]) > absf(land.x - C5_STAND[li][1]) else 1
		go(C5_STAND[li][mem.get("end", 0)], 2.0)
		return
	if not on_floor:
		if p.y < 108.0:
			go((C5_STAND[li][0] + C5_STAND[li][1]) / 2.0, 3.0)
		elif player.velocity.y > -40.0 and player.air_jumps_left > 0 and p.y > 120.0:
			want_jump(18)
		else:
			go(C5_LAUNCH[li], 3.0)
		return
	if _blob_landing(p, 16.0) != Vector2.INF:
		keys["move_left" if p.x > 456.0 else "move_right"] = true
		return
	if go(C5_LAUNCH[li], 3.0):
		want_jump(18)

## Kam dopadne hrouda strusky, která letí do `r` px od hráče (let po parabole, gravitace SlagBlob 420); INF = žádná.
func _blob_landing(at: Vector2, r: float) -> Vector2:
	for s in shots():
		var pos: Vector2 = s.pos
		var v: Vector2 = s.vel
		for i in 24:
			pos += v * 0.05
			v.y += 420.0 * 0.05
			if pos.distance_to(at) < r:
				return pos
			if pos.y > 150.0:
				break
	return Vector2.INF

## c6 Krystalový červ: čekat na pilíři vpravo (bodce na podlaze ho nezraní, výpad ho mine), když hlava
## uvízne, seběhnout, dashnout k ní a mlátit hasákem; pak zpátky na pilíř.
const C6_PERCH := 545.0 # na pilíři (x 528+, vrch y 96)
const C6_LAUNCH := 512.0 # odkud na pilíř vyskočit
func _bot_c6():
	var p := P()
	var b := B()
	var st = seen()
	var on_floor: bool = player.is_on_floor()
	var on_perch: bool = on_floor and p.y < 90.0
	if boss.state == 3 and st == 3: # hlava uvízla
		if not mem.has("stuck_t"):
			mem.stuck_t = t
		var budget: float = 1.8 / boss._speed() - REACT / 60.0 - 0.15
		if boss.window_damage < 6 and t - mem.stuck_t < budget:
			var dx := b.x - p.x
			if p.distance_to(b) < 40.0:
				swing(b)
			if absf(dx) < 90.0 and absf(dx) > 30.0 and player.dash_cooldown <= 0.0 and not mem.get("dashed", false):
				dash(Vector2(signf(dx), 0.0))
				mem.dashed = true
			else:
				go(b.x - signf(dx) * 22.0, 4.0)
			return
	else:
		mem.erase("stuck_t")
		mem.dashed = false
	# zpátky na pilíř
	if on_perch:
		go(C6_PERCH, 3.0)
		return
	if not on_floor:
		if p.y < 88.0:
			go(C6_PERCH, 3.0)
		elif player.velocity.y > -40.0 and player.air_jumps_left > 0 and p.y > 95.0:
			want_jump(18)
		elif p.x > C6_LAUNCH - 6.0:
			keys.move_right = p.y < 92.0
		return
	if go(C6_LAUNCH, 3.0):
		want_jump(18)

## c7 Stín (jak radí popis arény): oblouk (x 472) přejít, když je vypnutý; stín ho přejde o 1.2 s
## (0.9 s) později, kdy svítí. Stín opakuje hráčovu cestu, takže se hráč s ním potká vždycky chvíli po
## otočce; bot se proto otáčí skokem s dvojskokem (stín pod ním projde po zemi). Smyčka vpravo:
## po zemi doprava k B, skokem zpátky k A u oblouku; když je rytmus oblouku vhodný, z A dál doleva přes
## oblouk po zemi a skokem zpátky doprava přes něj (ještě vypnutý). Rytmus bot čte z BeatClock (člověk
## ho vidí na cívkách: 0.4 s jiskří, 1 s svítí, 0.6 s nic).
const C7_ARC := 472.0
const C7_A := 502.0 # vpravo u oblouku (paprsek zabíjí do x 481)
const C7_B := 556.0 # vpravo (Tesla2 je na x 584)
const C7_TURN := 452.0 # vlevo za obloukem: tady skok zpátky doprava
const C7_LAND := 522.0
func _arc_phase() -> float:
	var arc := _c7_arc()
	return fposmod(root.get_node("BeatClock").time + arc.offset, arc.period)

func _c7_arc() -> Node:
	for n in room.get_children():
		if "warn_time" in n and absf(n.position.x - C7_ARC) < 1.0:
			return n
	return null

func _enter_c7():
	if not mem.has("go") and absf(_arc_phase() - 1.0) > 0.05 and P().x < 400.0:
		return # u dveří počkat na rytmus: do arény vejít tak, aby se oblouk přešel vypnutý
	mem.go = true
	_enter()

## Narazí stín do hráče během `within` s? Stín bude tam, kde byl hráč před zpožděním (boss.path to už zná).
func _shadow_soon(within: float) -> bool:
	var path: Array = boss.path
	var d: int = boss._delay_frames()
	var me: Vector2 = player.global_position
	for k in int(within * 60.0):
		var i: int = path.size() - d + k
		if i < 0 or i >= path.size():
			continue
		var at: Vector2 = path[i]
		var mine: Vector2 = me + player.velocity * (k / 60.0)
		if absf(at.x - mine.x) < 12.0 and absf(at.y - mine.y) < 16.0:
			return true
	return false

func _turn_jump(dir: float):
	keys["move_right" if dir > 0.0 else "move_left"] = true
	if player.is_on_floor() and not mem.get("jumped", false):
		want_jump(18)
		mem.jumped = true
	if not player.is_on_floor() and player.velocity.y > -40.0 and player.air_jumps_left > 0:
		want_jump(18)

func _bot_c7():
	var p := P()
	var ph := _arc_phase()
	var on_floor: bool = player.is_on_floor()
	if on_floor and boss.path.size() > boss._delay_frames() and _shadow_soon(0.2):
		want_jump(16) # záchrana: stín by narazil, přeskočit
	var mode: String = mem.get("mode", "start")
	match mode:
		"start": # vstup je načasovaný: z levé strany přes oblouk doprava
			keys.move_right = true
			if p.x > C7_ARC + 20.0:
				mem.mode = "right"
		"right": # po zemi doprava k B
			if go(C7_B, 4.0) or p.x > C7_B - 6.0:
				mem.mode = "back"
				mem.jumped = false
		"back": # otočka skokem doleva k A
			_turn_jump(-1.0)
			if not on_floor and p.x < C7_B - 20.0:
				mem.mode = "back_air"
		"back_air":
			if not on_floor and player.velocity.y > -40.0 and player.air_jumps_left > 0:
				want_jump(18) # dvojskok, ať stín projde pod ním
			go(C7_A, 3.0)
			if on_floor:
				mem.mode = "cross" if ph >= 1.35 and ph < 1.65 else "right"
				mem.jumped = false
		"cross": # po zemi doleva přes vypnutý oblouk
			keys.move_left = true
			if p.x <= C7_TURN:
				mem.mode = "turn"
		"turn": # otočka skokem doprava přes oblouk (ještě vypnutý)
			_turn_jump(1.0)
			if p.x > C7_ARC + 16.0:
				mem.mode = "turn_air"
		"turn_air":
			if not on_floor and player.velocity.y > -40.0 and player.air_jumps_left > 0:
				want_jump(18)
			go(C7_LAND, 4.0)
			if on_floor:
				mem.mode = "right"
				mem.jumped = false

