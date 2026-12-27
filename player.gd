class_name Player
extends CharacterBody2D

signal player_died

const SPEED = 150.0
const ACCELERATION = 800.0
const FRICTION = 1000.0
const JUMP_VELOCITY = -300.0
const JUMP_CUT_MULTIPLIER = 0.5

const WALL_JUMP_VELOCITY = Vector2(200.0, -250.0)
const WALL_SLIDE_SPEED = 50.0
const CLIMB_SPEED = 60.0

const DASH_SPEED = 400.0
const DASH_DURATION = 0.2
const DASH_COOLDOWN = 7.0 # cívka se nabíjí; krystal dashe, pružina a dupnutí ji nabijí hned
const DASH_MIN_GAP = 0.4 # mezi dvěma dashi (stimulant, cheaty)

# Dvojskok: kolik skoků navíc má hráč ve vzduchu
const MAX_AIR_JUMPS = 1

# Hák (grappling hook) = lano: hráč se na něm houpe, držené tlačítko háku lano navíjí
const GRAPPLE_RANGE = 88.0
const ROPE_MIN = 18.0 # kratší už se nenavíjí, hráč visí pod kotvou
const ROPE_REEL_SPEED = 300.0
const SWING_ACCEL = 450.0 # rozhoupání směrem doleva / doprava
const SWING_MAX_SPEED = 430.0
const SWING_DRAG = 230.0 # po puštění lana ubírá rychlost nad běh pomaleji než běžné tření
const HOOK_HIT_COOLDOWN = 0.5

@export var double_jump_enabled: bool = true
@export var grapple_enabled: bool = true
@export var hook_damage: int = 1 # z dálky slabší než hasák zblízka
## Životy jsou body 0–100 (ukazatel zdraví), ne srdíčka.
const MAX_HEALTH: int = 100
const HIT_DAMAGE: int = 25 # běžný zásah (nepřítel, střela, bodce, pára): 4 zásahy = smrt
const HEALTH_PACK_HEAL: int = 40
@export var max_health: int = MAX_HEALTH

var health: int = MAX_HEALTH
var invulnerable_timer: float = 0.0
const INVULNERABILITY_TIME: float = 1.0

const MELEE_SLASH_SCENE = preload("res://mechanics/melee_slash.tscn")
const MELEE_COOLDOWN_TIME: float = 0.28
const MELEE_RANGE: float = 40.0
const MELEE_DAMAGE: int = 2

# Vybraný slot hotbaru (0 / 1): LMB použije nástroj, který v něm je
var active_slot: int = 0
var is_hook_equipped: bool = false
var is_grappling: bool = false
var grapple_point_pos: Vector2 = Vector2.ZERO
var rope_length: float = 0.0
var swing_flight := false # letí s hybností z lana, dokud nedopadne
var hook_cooldown := 0.0
var melee_cooldown: float = 0.0

var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")

# 1.0 = gravitace dolů (normál), -1.0 = gravitace nahoru (gravitační anomálie)
var gravity_dir: float = 1.0

var is_dashing = false
var dash_timer = 0.0
var dash_cooldown = 0.0
var can_dash = true
var dash_hit_enemies: Array = []
const DASH_DAMAGE: int = 2

# Vrták: hráč visí na místě (i ve vzduchu), obrazovka se třese, po DRILL_TIME se skála rozpadne
const DRILL_TIME: float = 2.0
const DRILL_RANGE: float = 28.0 # od středu hráče = skála do ~1 dlaždice od jeho okraje
var is_drilling: bool = false
var drill_timer: float = 0.0
var drill_target: DrillableRock = null

var coyote_timer = 0.0
var wall_coyote := 0.0 # odraz od zdi jde i COYOTE_TIME po puštění (směr pryč člověk stiskne o pár snímků dřív než skok)
var wall_side := 0.0 # kam mířila normála poslední zdi
const COYOTE_TIME = 0.1
# Místnosti mají 11 řad (176 px) na 180px obrazovku: na švu místností různé výšky vznikne schod 4-12 px.
# Takový schod (menší než dlaždice) se přejde chůzí, skutečné zdi a schody od 16 px dál blokují.
const STEP_HEIGHT: int = 12

var air_jumps_left = MAX_AIR_JUMPS
var is_crouching = false

@onready var sprite = $Sprite2D
@onready var collision_shape = $CollisionShape2D
@onready var original_shape_extents = Vector2(14, 18)
@onready var death_label = $CanvasLayer/DeathLabel
@onready var kill_label = $CanvasLayer/KillLabel
@onready var stamina_bar = $StaminaBar
@onready var stamina_fill = $StaminaBar/Fill
@onready var grapple_line = get_node_or_null("GrappleLine")
@onready var inventory_ui = get_node_or_null("CanvasLayer/InventoryUI")
@onready var hearts_ui = get_node_or_null("CanvasLayer/HeartsUI")
@onready var crystal_ui = get_node_or_null("CanvasLayer/CrystalUI")
@onready var reticle = get_node_or_null("HookReticle")
@onready var camera = get_node_or_null("Camera2D")
@onready var backpack_window = get_node_or_null("CanvasLayer/BackpackWindow")

var spawn_point = Vector2.ZERO
# Po vstupu do místnosti bez spawn markeru se checkpoint upřesní při prvním bezpečném přistání
var awaiting_room_spawn: bool = false
# Smrt: záblesk + zatmění, respawn ve chvíli plné tmy (~0.25 s), obraz zpět za ~0.5 s
const DEATH_FADE_TIME: float = 0.25
var is_dying: bool = false
var death_fade := ColorRect.new()
const BASE_STAMINA: float = 8.0
var stamina_max: float = BASE_STAMINA
var stamina: float = 8.0

var crystals: int = 0
var max_crystals: int = 5
# Krystaly, které za hráčem letí a čekají na započítání (fronta, viz mechanics/crystal.gd)
var crystal_trail: Array = []
# Jak dlouho hráč nepřetržitě stojí na pevné bezpečné zemi (krystal se započítá po 0.15 s)
var safe_ground_time: float = 0.0
# Unášení prvky prostředí (pružiny, vozíky, pohyblivé kotvy) - viz API pro prvky níže
const LIFT_GRACE: float = 0.1 # skok do 0.1 s po opuštění pohyblivé věci přičte její rychlost
const LIFT_LOCK: float = 0.15 # tak dlouho vstup neubírá unášenou vodorovnou rychlost
var lift_velocity: Vector2 = Vector2.ZERO
var lift_timer: float = 0.0
var momentum_lock: float = 0.0
var can_jump_cut: bool = true
var grapple_anchor: Node2D = null
# Tlumicí pole: zdroj -> potlačené schopnosti (&"dash", &"grapple", &"double_jump", &"climb")
var ability_blocks: Dictionary = {}
# Anomální zeď: průlet rovně skrz těleso `glide_through`
var is_gliding: bool = false
var glide_velocity: Vector2 = Vector2.ZERO
var glide_through: PhysicsBody2D = null
# Vítr (měchy) v aktuálním fyzikálním snímku
var wind: Vector2 = Vector2.ZERO
var wind_frame: int = -1
var collected_crystal_ids: Array[String] = []
var is_talking: bool = false

# Pilulky (PLAN_EXTRAS D): účinek pár sekund, toxicita 0–100 (nad 50 ubírá životy, 100 = smrt),
# po stimulantu dojezd. Toxicita neklesá, dokud trvá účinek a pak ještě TOX_HOLD. Smrt vše vynuluje.
const STIM_TIME: float = 10.0
const VISION_TIME: float = 8.0
const STIM_TOX: float = 30.0
const VISION_TOX: float = 35.0
const TOX_HOLD: float = 10.0 # držení toxicity po účinku = i délka dojezdu stimulantu
const TOX_DECAY: float = 4.0 # za sekundu
const TOX_TICK: float = 2.0
const TOX_LIMIT: float = 50.0
const TOX_MAX: float = 100.0
# Stupně toxicity se sčítají: Rozjetý (výdrž na zdi, ale nepřátelé míří rychleji), Otrávený (ubývá zdraví, přeludy jsou pevné), Na hraně (rychlost)
const TOX_STAGES: Array[String] = ["", "Rozjetý", "Otrávený", "Na hraně"]
const TOX_WIRED: float = 25.0
const TOX_EDGE: float = 75.0
const WIRED_GRIP: float = 0.6 # úbytek výdrže na zdi
const WIRED_WARNING: float = 0.6 # délka varování dronů a věží
const EDGE_SPEED: float = 1.2
const STIM_SPEED: float = 1.4
const COMEDOWN_SPEED: float = 0.7
const COMEDOWN_STAMINA: float = 0.5
# Tlumič: chvíli bereš poloviční zásahy, ale běžíš pomaleji (stamina beze změny, bez dojezdu)
const DAMP_TIME: float = 8.0
const DAMP_TOX: float = 25.0
const DAMP_SPEED: float = 0.75
const DAMP_DAMAGE: float = 0.5
# Kombinace (PLAN_EXTRAS 10): dvě různé pilulky najednou, dokud obě působí. Hráč je objevuje sám, jednu naznačí Kvido (c4).
const COMBO_WORLD: float = 0.5 # stimulant + prach „Pomalý tep“: rychlost všeho, co jde podle BeatClock
const COMBO_STOMP: float = 1.4 # stimulant + tlumič „Parní píst“: síla odrazu od nepřítele (a žádné odhození)
const CrystalCompass = preload("res://ui/crystal_compass.gd")
const PILL_SHADER := """
shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, filter_nearest;
uniform float stim = 0.0;
uniform float vision = 0.0;
uniform float comedown = 0.0;
uniform float damp = 0.0;
vec3 hue(vec3 c, float a) {
	vec3 k = vec3(0.57735);
	return c * cos(a) + cross(k, c) * sin(a) + k * dot(k, c) * (1.0 - cos(a));
}
void fragment() {
	vec2 uv = SCREEN_UV;
	uv.x += sin(uv.y * 40.0 + TIME * 4.0) * 0.004 * vision;
	vec3 c = texture(screen_tex, uv).rgb;
	vec3 trip = hue(c, 0.45 * sin(TIME * 1.5 + uv.y * 6.0)) * vec3(1.05, 0.7, 1.3); // vlnící se posun barev do fialova
	c = mix(c, trip, 0.65 * vision);
	c = mix(c, vec3(dot(c, vec3(0.3, 0.59, 0.11))), 0.5 * comedown);
	float edge = smoothstep(0.3, 0.75, distance(UV, vec2(0.5)));
	c = mix(c, vec3(1.0, 0.45, 0.1), edge * 0.5 * stim);
	c = mix(c, vec3(0.3, 0.9, 0.85), edge * 0.35 * damp);
	COLOR = vec4(c, 1.0);
}
"""
var toxicity: float = 0.0
var stim_timer: float = 0.0
var vision_timer: float = 0.0
var comedown_timer: float = 0.0
var damp_timer: float = 0.0
var tox_hold_timer: float = 0.0
var tox_tick_timer: float = 0.0
var stim_air_dashes: int = 0 # stimulant: dash navíc ve vzduchu (jen s cívkou, tedy od c5)
var pill_filter := ColorRect.new()
var crystal_compass: Node2D = CrystalCompass.new()

const GridInventory = preload("res://mechanics/grid_inventory.gd")
const ItemData = preload("res://mechanics/item_data.gd")
var grid_inventory = GridInventory.new(6, 4, true)

## Animace navíc ke snímkům v player.tscn (stání, chůze, skok, lezení): list v assets/player (snímky 32×32
## vedle sebe, generuje tools/create_player_art.py) → [soubor, snímky, snímků za sekundu, dokola].
const EXTRA_ANIMS := {
	&"crouch": ["skrceni", [0, 1], 14.0, false],
	&"wall": ["zed", [0], 1.0, false],
	&"attack": ["hasak", [0, 1, 2], 12.0, false],
	&"drill": ["vrtak", [0, 1, 2], 18.0, true],
	&"hook_fire": ["hak", [0], 1.0, false],
	&"hook_pull": ["hak", [1], 1.0, false],
	&"dash": ["dash", [0], 1.0, false],
	&"hurt": ["zasah", [0], 1.0, false],
}
const ATTACK_ANIM_TIME := 0.25 # 3 snímky hasáku při 12 fps
const HOOK_FIRE_ANIM_TIME := 0.15
const HURT_ANIM_TIME := 0.3
const DASH_GHOST_EVERY := 0.035

var is_grabbing_wall := false # drží se zdi (počítá _physics_process, čte výběr animace)
var attack_anim := 0.0
var hook_fire_anim := 0.0
var hurt_anim := 0.0
var _ghost_timer := 0.0

func _ready():
	_add_animations()
	add_to_group("player")
	grid_inventory.has_equip_slots = true
	spawn_point = global_position
	if collision_shape and collision_shape.shape is RectangleShape2D:
		collision_shape.shape = collision_shape.shape.duplicate()
		original_shape_extents = collision_shape.shape.size
	if get_parent() and get_parent().has_meta("use_legacy_grass"):
		call_deferred("_texture_platforms")
	call_deferred("_init_ui")
	if Global and Global.has_persistent_player:
		Global.load_player_state(self)
	elif SaveManager and SaveManager.pending_load:
		SaveManager.apply_save_to_player(self)
	if backpack_window and backpack_window.has_method("setup"):
		backpack_window.setup(grid_inventory)
	# Nosnou rychlost plošiny přidává jen skok (lift, viz set_lift_velocity), jako v Celeste
	platform_on_leave = PLATFORM_ON_LEAVE_DO_NOTHING
	death_fade.color = Color(0, 0, 0, 0)
	death_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	death_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	if has_node("CanvasLayer"):
		$CanvasLayer.add_child(death_fade)
		# Filtr pilulek: první v HUD vrstvě, takže zabarví svět, ale ne ukazatele nad ním
		pill_filter.visible = false
		pill_filter.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pill_filter.set_anchors_preset(Control.PRESET_FULL_RECT)
		var mat := ShaderMaterial.new()
		mat.shader = Shader.new()
		mat.shader.code = PILL_SHADER
		pill_filter.material = mat
		$CanvasLayer.add_child(pill_filter)
		$CanvasLayer.move_child(pill_filter, 0)
	add_child(crystal_compass)

func _init_ui():
	var crystal_stats := CollectibleCrystal.scene_stats(get_tree()) if is_inside_tree() else {"total": 0}
	if crystal_stats.total > 0:
		max_crystals = crystal_stats.total # počet běžných krystalů v této kapitole
	if inventory_ui and inventory_ui.has_method("update_ui"):
		inventory_ui.update_ui()
	if hearts_ui and hearts_ui.has_method("set_hearts"):
		hearts_ui.set_hearts(health, max_health)
	if crystal_ui and crystal_ui.has_method("set_crystals"):
		crystal_ui.set_crystals(crystals, max_crystals)

func _unhandled_input(event):
	if is_talking or is_dying:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_TAB:
		if backpack_window: # batoh a oba sloty jdou spravovat kdekoli; otevřená truhla si Tab vezme dřív
			backpack_window.toggle_backpack()
			get_viewport().set_input_as_handled()
		return
	if backpack_window and backpack_window.visible:
		return # s otevřeným batohem se neútočí ani nepřepíná
	if is_drilling:
		return # během vrtání je hráč zamčený
	if event.is_action_pressed("use_tool"): # ovladač RT
		use_active_tool()
	elif event.is_action_pressed("next_slot"): # ovladač LB
		cycle_hotbar(1)
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			cycle_hotbar(-1)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			cycle_hotbar(1)
		elif event.button_index == MOUSE_BUTTON_LEFT:
			use_active_tool()
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			# Pravé tlačítko myši vždy vystřelí přitahovací hák
			fire_hook()
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_1:
			select_hotbar_slot(0)
		elif event.keycode == KEY_2:
			select_hotbar_slot(1)
		elif event.keycode == KEY_F:
			perform_melee_attack()
		elif event.keycode in [KEY_Q, KEY_R, KEY_V, KEY_T] and get_tree().get_nodes_in_group("chests").any(func(c): return c.is_window_active):
			return # v otevřené truhle R otáčí předmět; pilulky ani lékárnička se tam nepoužijí
		elif event.keycode == KEY_Q:
			use_health_pack()
		elif event.keycode == KEY_R:
			use_pill("stim_pill")
		elif event.keycode == KEY_V:
			use_pill("vision_pill")
		elif event.keycode == KEY_T:
			use_pill("damp_pill")

func use_active_tool():
	match active_item_id():
		"wrench": perform_melee_attack()
		"grapple_hook": fire_hook()
		"gravity_coil": perform_dash()
		"drill": start_drill()

## Kam hráč míří: kurzor myši, nebo páčka ovladače.
func aim_point() -> Vector2:
	return global_position + Pad.aim_offset(-1.0 if sprite and sprite.flip_h else 1.0) if Pad.active else get_global_mouse_position()

## Směr nahoru (lezení, dash). Na klávesnici je to W jako skok, na ovladači páčka: držené A nesmí dash zvednout.
func up_action() -> StringName:
	return &"move_up" if Pad.active else &"jump"

func cycle_hotbar(_delta_idx: int):
	select_hotbar_slot(1 - active_slot) # dva sloty: kolečko přepíná mezi nimi

func select_hotbar_slot(idx: int):
	if idx < 0 or idx >= grid_inventory.SLOT_COUNT:
		return
	active_slot = idx
	is_hook_equipped = active_item_id() == "grapple_hook"
	if is_instance_valid(inventory_ui) and inventory_ui.has_method("update_ui"):
		inventory_ui.update_ui()

## Hráč nástroj má (s cheaty vždy, Global.cheats).
func _has_tool(item_id: String) -> bool:
	return Global.cheats or grid_inventory.has_item(item_id)

## Id nástroje ve vybraném slotu ("" = prázdný slot).
func active_item_id() -> String:
	var item = grid_inventory.get_equipped(active_slot) if grid_inventory else null
	return item.id if item else ""

## Nástroj funguje, jen když je v jednom ze dvou slotů. Když ho hráč má jen v batohu a slot je volný, nasadí se sám.
func is_item_ready(item_id: String) -> bool:
	if not grid_inventory:
		return false
	if Global.cheats or grid_inventory.is_equipped(item_id):
		return true
	if grid_inventory.free_slot() != -1:
		for item in grid_inventory.items:
			if item["data"].id == item_id:
				grid_inventory.remove_item(item)
				grid_inventory.equip_item(item["data"])
				if is_instance_valid(inventory_ui) and inventory_ui.has_method("update_ui"):
					inventory_ui.update_ui()
				return true
	return false

func is_consumable(item_id: String) -> bool:
	return item_id in ["health_pack", "stim_pill", "vision_pill", "damp_pill"]

## Dvojklik v batohu: totéž co klávesy Q / R / V / T.
func use_consumable(item_id: String) -> bool:
	if is_dying or not is_consumable(item_id):
		return false
	return use_health_pack() if item_id == "health_pack" else use_pill(item_id)

## Lékárnička z batohu [Q]: doplní HEALTH_PACK_HEAL životů a spotřebuje se.
func use_health_pack() -> bool:
	for item in grid_inventory.items:
		if item["data"].id == "health_pack":
			if not heal(HEALTH_PACK_HEAL):
				_show_missing_item_popup("Zdraví je plné")
				return false
			grid_inventory.remove_item(item)
			if is_instance_valid(inventory_ui) and inventory_ui.has_method("update_ui"):
				inventory_ui.update_ui()
			return true
	_show_missing_item_popup("Chybí lékárnička!")
	return false

## Pilulka z batohu [R] stimulant / [V] Krystalový prach / [T] Tlumič: spustí účinek a spotřebuje se.
func use_pill(item_id: String) -> bool:
	for item in grid_inventory.items:
		if item["data"].id == item_id:
			grid_inventory.remove_item(item)
			if is_instance_valid(inventory_ui) and inventory_ui.has_method("update_ui"):
				inventory_ui.update_ui()
			take_pill(item_id)
			return true
	_show_missing_item_popup("Chybí %s!" % ItemData.create(item_id).name)
	return false

## Stimulant + Krystalový prach: lisy, pily, bloky, pára, vítr a posuvné kotvy běží pomaleji.
func world_speed() -> float:
	return COMBO_WORLD if stim_timer > 0.0 and vision_timer > 0.0 else 1.0

## Krystalový prach + Tlumič: drony a věže hráče nevidí (minibossové ano).
func is_ghost() -> bool:
	return vision_timer > 0.0 and damp_timer > 0.0

## Stimulant + Tlumič: vyšší odraz od nepřítele, zásah neodhodí.
func stomp_power() -> float:
	return COMBO_STOMP if stim_timer > 0.0 and damp_timer > 0.0 else 1.0

func active_combos() -> Array[String]:
	var out: Array[String] = []
	if world_speed() < 1.0:
		out.append("Pomalý tep")
	if is_ghost():
		out.append("Duch")
	if stomp_power() > 1.0:
		out.append("Parní píst")
	return out

func tox_stage() -> int:
	if toxicity >= TOX_EDGE:
		return 3
	if toxicity > TOX_LIMIT:
		return 2
	return 1 if toxicity >= TOX_WIRED else 0

func grip_drain() -> float:
	return WIRED_GRIP if tox_stage() > 0 else 1.0

func warning_scale() -> float:
	return WIRED_WARNING if tox_stage() > 0 else 1.0

## Účinek pilulky: stejný druh během účinku začne znovu na plnou délku, toxicita se přičte vždy.
func take_pill(item_id: String):
	var before := active_combos()
	if item_id == "stim_pill":
		stim_timer = STIM_TIME
		stim_air_dashes = 1
		comedown_timer = 0.0 # nový stimulant dojezd přeruší, přijde znovu po jeho účinku
		stamina_max = BASE_STAMINA
		toxicity += STIM_TOX
	elif item_id == "vision_pill":
		if vision_timer <= 0.0:
			_set_vision(true)
		vision_timer = VISION_TIME
		toxicity += VISION_TOX
	elif item_id == "damp_pill":
		damp_timer = DAMP_TIME
		toxicity += DAMP_TOX
	else:
		return
	Audio.play("pill")
	Global.pill_count += 1
	for combo in active_combos():
		if combo not in before:
			_show_popup(combo, Color(0.45, 1.0, 0.9))
	tox_hold_timer = TOX_HOLD
	_update_pill_hud()
	if toxicity >= TOX_MAX:
		die()

## Časovače účinků, dojezdu a toxicity (volá _physics_process každý snímek).
func _process_pills(delta: float):
	if toxicity <= 0.0 and stim_timer <= 0.0 and vision_timer <= 0.0 and comedown_timer <= 0.0 and damp_timer <= 0.0:
		return
	if stim_timer > 0.0:
		stim_timer -= delta
		if stim_timer <= 0.0:
			stim_timer = 0.0
			stim_air_dashes = 0
			comedown_timer = TOX_HOLD
			stamina_max = BASE_STAMINA * COMEDOWN_STAMINA
			stamina = minf(stamina, stamina_max)
	elif comedown_timer > 0.0:
		comedown_timer -= delta
		if comedown_timer <= 0.0:
			comedown_timer = 0.0
			stamina_max = BASE_STAMINA
	if vision_timer > 0.0:
		vision_timer -= delta
		if vision_timer <= 0.0:
			vision_timer = 0.0
			_set_vision(false)
	if damp_timer > 0.0:
		damp_timer = maxf(damp_timer - delta, 0.0)
	if stim_timer > 0.0 or vision_timer > 0.0 or damp_timer > 0.0:
		tox_hold_timer = TOX_HOLD
	elif tox_hold_timer > 0.0:
		tox_hold_timer -= delta
	else:
		toxicity = maxf(toxicity - TOX_DECAY * delta, 0.0)
	if toxicity > TOX_LIMIT:
		tox_tick_timer += delta
		if tox_tick_timer >= TOX_TICK:
			tox_tick_timer -= TOX_TICK
			_toxic_damage(ceili((toxicity - TOX_LIMIT) / 2.0))
	else:
		tox_tick_timer = 0.0
	_update_pill_hud()

## Násobič rychlosti běhu: stimulant 1,4, dojezd 0,7, na hraně 1,2, tlumič 0,75 (tlumič se se stimulantem násobí).
func pill_speed_multiplier() -> float:
	var m := 1.0
	if stim_timer > 0.0:
		m = STIM_SPEED
	elif comedown_timer > 0.0:
		m = COMEDOWN_SPEED
	if tox_stage() == 3:
		m *= EDGE_SPEED
	return m * (DAMP_SPEED if damp_timer > 0.0 else 1.0)

## Toxicita nad 50 ubírá životy mimo take_damage: bez odhození a bez neviditelnosti, jen bliknutí.
func _toxic_damage(amount: int):
	health -= amount
	if hearts_ui and hearts_ui.has_method("set_hearts"):
		hearts_ui.set_hearts(health, max_health)
	if sprite:
		var tw = create_tween()
		tw.tween_property(sprite, "modulate", Color(2.2, 0.5, 1.4), 0.1)
		tw.tween_property(sprite, "modulate", Color.WHITE, 0.15)
	if health <= 0:
		die()

## Psychedelikum: falešné zdi zprůhlední, krystaly prosvítají, šipka k nejbližšímu krystalu.
func _set_vision(on: bool):
	get_tree().call_group("fake_walls", "set_vision", on)
	get_tree().call_group("collectibles", "set_vision", on)
	crystal_compass.visible = on

## Smrt (respawn) ruší účinky, dojezd i toxicitu.
func clear_pills():
	if vision_timer > 0.0:
		_set_vision(false)
	toxicity = 0.0
	stim_timer = 0.0
	vision_timer = 0.0
	comedown_timer = 0.0
	damp_timer = 0.0
	tox_hold_timer = 0.0
	tox_tick_timer = 0.0
	stim_air_dashes = 0
	stamina_max = BASE_STAMINA
	_update_pill_hud()

func _update_pill_hud():
	if hearts_ui and hearts_ui.has_method("set_pills"):
		var labels := active_combos()
		if tox_stage() > 0:
			labels.append(TOX_STAGES[tox_stage()])
		hearts_ui.set_pills(toxicity, stim_timer, vision_timer, comedown_timer, damp_timer, labels)
	if sprite:
		sprite.self_modulate.a = 0.45 if is_ghost() else 1.0
	var mat := pill_filter.material as ShaderMaterial
	pill_filter.visible = stim_timer > 0.0 or vision_timer > 0.0 or comedown_timer > 0.0 or damp_timer > 0.0
	if mat and pill_filter.visible:
		mat.set_shader_parameter("stim", minf(stim_timer, 1.0)) # poslední sekundu účinek slábne
		mat.set_shader_parameter("vision", minf(vision_timer, 1.0))
		mat.set_shader_parameter("comedown", minf(comedown_timer, 1.0))
		mat.set_shader_parameter("damp", minf(damp_timer, 1.0))

func toggle_hook_equip():
	select_hotbar_slot(1 - active_slot)

func set_hook_equipped(value: bool):
	var slot: int = grid_inventory.slot_of("grapple_hook")
	if slot != -1:
		select_hotbar_slot(slot if value else 1 - slot)

func perform_melee_attack():
	if not _has_tool("wrench"):
		_show_missing_item_popup("Chybí Hasák!")
		return
	if not is_item_ready("wrench"):
		_show_missing_item_popup("Hasák není ve slotu! Batoh: [Tab]")
		return
	if melee_cooldown > 0:
		return
	melee_cooldown = MELEE_COOLDOWN_TIME
	Audio.play("melee")
	attack_anim = ATTACK_ANIM_TIME
	if sprite is AnimatedSprite2D:
		sprite.stop() # další úder hraje od nápřahu
		sprite.play(&"attack")
	
	var mouse_pos = aim_point()
	var to_mouse = mouse_pos - global_position
	var aim_dir = to_mouse.normalized()
	if aim_dir == Vector2.ZERO:
		aim_dir = Vector2.LEFT if (sprite and sprite.flip_h) else Vector2.RIGHT
		
	if sprite:
		sprite.flip_h = (to_mouse.x < 0)
		
	# Instancovat vizuální efekt švihu hasákem
	var slash = MELEE_SLASH_SCENE.instantiate()
	slash.position = global_position + aim_dir * 8.0
	slash.setup(aim_dir)
	var p = get_parent()
	if p:
		p.add_child(slash)
	else:
		add_child(slash)
		
	# Detekce a poškození nepřátel v dosahu a úhlu
	var enemies = get_tree().get_nodes_in_group("enemies")
	for enemy in enemies:
		if not is_instance_valid(enemy):
			continue
		var to_enemy = enemy.global_position - global_position
		var dist = to_enemy.length()
		if dist <= MELEE_RANGE + 8.0:
			var dot = aim_dir.dot(to_enemy.normalized())
			if dot > 0.15 or dist <= 22.0:
				var kb_dir = (enemy.global_position - global_position).normalized()
				if kb_dir == Vector2.ZERO:
					kb_dir = aim_dir
				if not _hit_enemy(enemy, MELEE_DAMAGE, kb_dir) and enemy is CharacterBody2D:
					enemy.velocity = kb_dir * 180.0 + Vector2(0, -90.0)

## Vstát jde jen tam, kde se vejde plná výška hráče (jinak by uvízl v nízkém tunelu).
func _process(delta: float):
	attack_anim = maxf(attack_anim - delta, 0.0)
	hook_fire_anim = maxf(hook_fire_anim - delta, 0.0)
	hurt_anim = maxf(hurt_anim - delta, 0.0)
	if not sprite is AnimatedSprite2D or is_dying:
		return
	var anim := pick_animation()
	if sprite.animation != anim:
		sprite.play(anim)
	if anim == &"climb": # na místě stojí snímek, při lezení běží
		if absf(velocity.y) < 1.0:
			sprite.pause()
		elif not sprite.is_playing():
			sprite.play()
	_ghost_timer -= delta
	if is_dashing and _ghost_timer <= 0.0:
		_ghost_timer = DASH_GHOST_EVERY
		_spawn_dash_ghost()

## Animace podle stavu, od nejdůležitější: zásah, vrták, úder, hák, dash, rozhovor, zeď, vzduch (skok), skrčení, chůze.
func pick_animation() -> StringName:
	if hurt_anim > 0.0:
		return &"hurt"
	if is_drilling:
		return &"drill"
	if attack_anim > 0.0:
		return &"attack"
	if is_grappling:
		return &"hook_pull"
	if hook_fire_anim > 0.0:
		return &"hook_fire"
	if is_dashing:
		return &"dash"
	if is_talking:
		return &"idle"
	if is_grabbing_wall and not is_on_floor():
		return &"climb" if absf(velocity.y) >= 1.0 else &"wall"
	if not is_on_floor(): # nahoru i při pádu animace skoku (vlastní snímek pádu se nelíbil)
		return &"jump"
	if is_crouching:
		return &"crouch"
	return &"walk" if absf(velocity.x) > 1.0 else &"idle"

func _add_animations():
	if not sprite is AnimatedSprite2D:
		return
	var frames: SpriteFrames = sprite.sprite_frames # sdílený zdroj ze scény, přidá se jen jednou
	for anim in EXTRA_ANIMS:
		if frames.has_animation(anim):
			continue
		var d: Array = EXTRA_ANIMS[anim]
		var sheet: Texture2D = load("res://assets/player/%s.png" % d[0])
		frames.add_animation(anim)
		frames.set_animation_speed(anim, d[2])
		frames.set_animation_loop(anim, d[3])
		for i in d[1]:
			var tex := AtlasTexture.new()
			tex.atlas = sheet
			tex.region = Rect2(i * 32, 0, 32, 32)
			frames.add_frame(anim, tex)

## Fialový stín na místě, kudy hráč při dashi proletěl (zmizí za 0,22 s).
func _spawn_dash_ghost():
	var g := Sprite2D.new()
	g.texture = sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	g.flip_h = sprite.flip_h
	g.flip_v = sprite.flip_v
	g.offset = sprite.offset
	g.scale = sprite.scale
	g.top_level = true
	g.global_position = sprite.global_position
	g.modulate = Color(0.75, 0.4, 1.0, 0.5)
	g.show_behind_parent = true
	add_child(g)
	var tw := g.create_tween()
	tw.tween_property(g, "modulate:a", 0.0, 0.22)
	tw.tween_callback(g.queue_free)

func _has_headroom() -> bool:
	var standing = RectangleShape2D.new()
	standing.size = original_shape_extents - Vector2(2, 2) # 1 px rezerva, aby se nepočítala podlaha a stěny, o které se hráč opírá
	var query = PhysicsShapeQueryParameters2D.new()
	query.shape = standing
	query.transform = Transform2D(0.0, global_position)
	query.collision_mask = collision_mask
	query.exclude = [get_rid()]
	return get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty()

func _physics_process(delta):
	if is_dying:
		return
	if is_talking or Pad.cursor_on():
		velocity.x = move_toward(velocity.x, 0.0, FRICTION * delta)
		if not is_on_floor():
			velocity.y += gravity * delta * gravity_dir
		move_and_slide()
		return
	_process_pills(delta)
	if is_dying:
		return # toxicita mohla právě zabít
	if Global.cheats: # nekonečná výdrž a dashe (jako Assist Mode v Celeste)
		stamina = stamina_max
		can_dash = true
		dash_cooldown = minf(dash_cooldown, DASH_MIN_GAP)

	if is_gliding:
		velocity = glide_velocity # anomální zeď: rovný let bez gravitace a ovládání
		move_and_slide()
		return

	# Na laně háku platí jen jeho fyzika
	if is_grappling:
		_tick_timers(delta)
		_process_grapple(delta)
		return

	if is_dashing:
		dash_timer -= delta
		_process_dash_attack()
		if dash_timer <= 0:
			is_dashing = false
			velocity.y = 0
			if sprite and invulnerable_timer <= 0:
				sprite.modulate = Color.WHITE
		else:
			move_and_slide()
			return

	_tick_timers(delta)

	if is_drilling:
		_process_drill(delta)
		return

	# Kontrola vstupu pro hák přes Input map (pokud už nebyl zachycen v _unhandled_input)
	if Input.is_action_just_pressed("grapple"):
		fire_hook()
		if is_grappling:
			_process_grapple(delta)
			return

	# Základní směr pohybu A / D
	var direction = signf(Input.get_axis("move_left", "move_right")) # páčka je analogová, běh ne

	# Gravitace a lezení po stěnách se staminou
	var on_wall = is_on_wall() and not is_on_floor()
	var wall_normal = get_wall_normal()
	# Držení zdi podle nastavení: tlačítko Grab (Shift, jako Celeste) nebo automaticky při dotyku
	var pressing_away = on_wall and direction == sign(wall_normal.x)
	# Auto režim chytá až když hráč nestoupá rychleji než lezení, aby skok podél zdi nezastavil
	var grabbing = on_wall and stamina > 0 and not pressing_away and not _ability_blocked(&"climb") and (
		Input.is_action_pressed("grab") if Global.grab_mode == Global.GRAB_BUTTON
		else velocity.y * gravity_dir >= -CLIMB_SPEED)
	is_grabbing_wall = grabbing
	wall_coyote = COYOTE_TIME if on_wall else wall_coyote - delta
	if on_wall:
		wall_side = signf(wall_normal.x)

	if on_wall:
		if grabbing:
			# Celeste lezení a držení se na zdi
			if Input.is_action_pressed(up_action()):
				velocity.y = -CLIMB_SPEED
			elif Input.is_action_pressed("crouch"):
				velocity.y = CLIMB_SPEED
			else:
				velocity.y = 0.0
			
			stamina -= delta * grip_drain()
			if stamina < 0:
				stamina = 0.0
			if stamina_bar:
				stamina_bar.visible = true
				var ratio = clamp(stamina / stamina_max, 0.0, 1.0)
				stamina_fill.size.x = 30.0 * ratio
				stamina_fill.color = Color(1.0 - ratio, ratio, 0.0)
		else:
			if stamina <= 0:
				velocity.y += gravity * gravity_dir * delta
			else:
				var slid_velocity = velocity.y + gravity * gravity_dir * delta
				if gravity_dir > 0:
					velocity.y = min(slid_velocity, WALL_SLIDE_SPEED)
				else:
					velocity.y = max(slid_velocity, -WALL_SLIDE_SPEED)
			
			if stamina_bar:
				stamina_bar.visible = false
		coyote_timer -= delta
	elif not is_on_floor():
		velocity.y += gravity * gravity_dir * delta
		coyote_timer -= delta
		if stamina_bar:
			stamina_bar.visible = false
	else:
		coyote_timer = COYOTE_TIME
		can_dash = true
		swing_flight = false
		if dash_cooldown <= 0.0: # stimulant: ke každému nabití cívky jeden dash navíc
			stim_air_dashes = 1 if stim_timer > 0.0 else 0
		if velocity.y * gravity_dir >= 0.0: # vymrštění ze země (pružina, vozík) unášení neruší
			momentum_lock = 0.0
		air_jumps_left = MAX_AIR_JUMPS
		stamina = stamina_max
		if stamina_bar:
			stamina_bar.visible = false

	# Skrčení
	if Input.is_action_pressed("crouch") and is_on_floor():
		is_crouching = true
		if collision_shape and collision_shape.shape is RectangleShape2D:
			collision_shape.shape.size.y = original_shape_extents.y / 2
			collision_shape.position.y = original_shape_extents.y / 4 * gravity_dir
	elif is_crouching and _has_headroom():
		is_crouching = false
		if collision_shape and collision_shape.shape is RectangleShape2D:
			collision_shape.shape.size.y = original_shape_extents.y
			collision_shape.position.y = 0

	# Horizontální pohyb
	var current_speed = SPEED
	if is_crouching:
		current_speed = SPEED * 0.4
	current_speed *= pill_speed_multiplier()
		
	if momentum_lock > 0.0:
		momentum_lock -= delta # unášená rychlost (pružina, vozík) - vstup ani tření ji hned neuberou
	elif swing_flight and not on_wall and absf(velocity.x) > current_speed and direction * velocity.x >= 0.0:
		velocity.x = move_toward(velocity.x, 0.0, SWING_DRAG * delta)
	elif direction:
		velocity.x = move_toward(velocity.x, direction * current_speed, ACCELERATION * delta)
		sprite.flip_h = direction < 0
	elif grabbing:
		velocity.x = -wall_normal.x * 10.0 # lehký tlak do zdi, jinak by is_on_wall() zhaslo
	else:
		velocity.x = move_toward(velocity.x, 0, FRICTION * delta)

	# Skok a dvojskok
	if Input.is_action_just_pressed("jump"):
		var jumped := true
		if coyote_timer > 0 and not is_crouching:
			velocity.y = JUMP_VELOCITY * gravity_dir
			coyote_timer = 0
			Audio.play("jump")
		elif (on_wall or (wall_coyote > 0.0 and direction == wall_side and not is_on_floor())) and stamina > 0:
			wall_coyote = 0.0
			stamina -= 0.3
			if stamina < 0:
				stamina = 0
			
			if direction == -wall_side or (grabbing and not direction):
				velocity.y = JUMP_VELOCITY * 0.9 * gravity_dir
				velocity.x = -wall_side * SPEED
			else:
				velocity.x = wall_side * WALL_JUMP_VELOCITY.x
				velocity.y = WALL_JUMP_VELOCITY.y * gravity_dir
				
			sprite.flip_h = wall_side < 0
			air_jumps_left = MAX_AIR_JUMPS
			Audio.play("wall_jump")
		elif double_jump_enabled and air_jumps_left > 0 and not is_on_floor() and not _ability_blocked(&"double_jump"):
			velocity.y = JUMP_VELOCITY * 0.9 * gravity_dir
			air_jumps_left -= 1
			Audio.play("double_jump")
			if sprite is AnimatedSprite2D:
				sprite.stop()
				sprite.play("jump")
		else:
			jumped = false
		if jumped:
			can_jump_cut = true
			_apply_lift()

	# Jump Cut (ne po vymrštění pružinou / vozíkem)
	if can_jump_cut and Input.is_action_just_released("jump") and velocity.y * gravity_dir < 0:
		velocity.y *= JUMP_CUT_MULTIPLIER

	# Dash (Gravity Coil jako zbraň a pohon)
	if Input.is_action_just_pressed("dash"):
		perform_dash()

	var vx := velocity.x
	var fall_speed: float = velocity.y * gravity_dir
	var was_on_floor := is_on_floor()
	move_and_slide()
	if is_on_floor() and not was_on_floor and fall_speed > 150.0:
		Audio.play("land")
	_step_up(direction, vx)
	if wind_frame == Engine.get_physics_frames() and wind != Vector2.ZERO:
		move_and_collide(wind * delta) # vítr hráče posune, rychlost ani ovládání nemění
	
	if death_label:
		death_label.text = str(Global.death_count)
	if kill_label:
		kill_label.text = str(Global.kill_count)
	
	# Checkpoint = vchod do místnosti (Celeste); bez markeru první bezpečné přistání po vstupu
	var on_safe_floor := is_on_safe_floor()
	safe_ground_time = safe_ground_time + delta if on_safe_floor else 0.0
	if awaiting_room_spawn and on_safe_floor:
		var rx = int(floor(global_position.x / 320.0))
		var ry = int(floor(global_position.y / 180.0))
		if not camera or camera.valid_rooms.is_empty() or camera.valid_rooms.has(Vector2i(rx, ry)):
			spawn_point = global_position
			awaiting_room_spawn = false
	
	# Okamžitá detekce vypadnutí z mapy
	if camera and not camera.valid_rooms.is_empty():
		var rx = int(floor(global_position.x / 320.0))
		var ry = int(floor(global_position.y / 180.0))
		if not camera.valid_rooms.has(Vector2i(rx, ry)):
			die()
	elif not (camera and camera.chapter) and (global_position.y > 600 or global_position.y < -400):
		die()

func _tick_timers(delta: float):
	if dash_cooldown > 0:
		dash_cooldown -= delta
		if dash_cooldown <= 0.0 and is_item_ready("gravity_coil"):
			Audio.play("crystal", -10.0, 1.5) # cívka je nabitá

	if lift_timer > 0.0:
		lift_timer -= delta

	if melee_cooldown > 0:
		melee_cooldown -= delta

	if hook_cooldown > 0.0:
		hook_cooldown -= delta

	if invulnerable_timer > 0:
		invulnerable_timer -= delta
		if sprite:
			sprite.modulate.a = 0.35 if fmod(invulnerable_timer, 0.16) > 0.08 else 0.95
		if invulnerable_timer <= 0 and sprite:
			sprite.modulate = Color.WHITE

## Stojí na pevné geometrii levelu (GridPlatform) - ne na drolící se plošině, bráně ani pohyblivém bloku.
## Chůze do schodu nižšího než STEP_HEIGHT hráče vysadí nahoru a zachová rychlost (bez skoku).
func _step_up(direction: float, vx: float):
	if direction == 0.0 or not is_on_floor() or not is_on_wall():
		return
	var forward := Vector2(signf(direction) * 2.0, 0.0)
	for h in range(1, STEP_HEIGHT + 1):
		var lift: Vector2 = up_direction * h
		if test_move(global_transform, lift):
			return # nad hlavou strop
		if not test_move(global_transform.translated(lift), forward):
			global_position += lift
			velocity.x = vx
			return

func is_on_safe_floor() -> bool:
	if not is_on_floor() or is_dashing or is_grappling:
		return false
	# Testovací posun o 2 px "dolů" (bez pohybu) vrátí podlahu i když hráč stojí na místě
	var col: KinematicCollision2D = move_and_collide(-up_direction * 2.0, true)
	return col != null and (col.get_collider() is GridPlatform or col.get_collider() is TileMapLayer)

# --- API pro prvky prostředí (pružiny, krystaly dashe, vozíky, kotvy) ---

## Obnoví dash (a staminu). Vrací false, když hráč dash už má - krystal se pak nespotřebuje.
func refill_dash() -> bool:
	if can_dash and dash_cooldown <= 0.0:
		return false
	can_dash = true
	dash_cooldown = 0.0
	stamina = stamina_max
	return true

## Vymrští hráče rychlostí `v` (pružina, náraz vozíku). Ruší dash i hák a vrací dvojskok;
## `lock_time` = jak dlouho vstup neubírá vodorovnou rychlost. Puštění skoku výskok nezkrátí.
func launch(v: Vector2, lock_time: float = 0.0):
	_end_grapple(false)
	_stop_drill()
	is_dashing = false
	swing_flight = false
	velocity = v
	momentum_lock = lock_time
	can_jump_cut = false
	coyote_timer = 0.0
	wall_coyote = 0.0
	lift_timer = 0.0
	air_jumps_left = MAX_AIR_JUMPS
	stamina = stamina_max

## Pohyblivá věc, na které hráč stojí nebo visí, hlásí každý snímek svou rychlost.
## Skok do LIFT_GRACE po opuštění (nebo zastavení) ji přičte (lift boost z Celeste).
func set_lift_velocity(v: Vector2):
	lift_velocity = v
	lift_timer = LIFT_GRACE

## Pustí hák (např. když se kotva ulomí); hráč si nechá rychlost.
func release_grapple():
	_end_grapple(true)

## Tlumicí pole: `source` potlačí schopnosti (&"dash", &"grapple", &"double_jump", &"climb"); prázdné pole je uvolní.
func set_abilities_blocked(source: Object, abilities: Array):
	if abilities.is_empty():
		ability_blocks.erase(source)
	else:
		ability_blocks[source] = abilities

func _ability_blocked(ability: StringName) -> bool:
	for list in ability_blocks.values():
		if ability in list:
			return true
	return false

## Anomální zeď: hráč letí rychlostí `v` rovně skrz těleso `through` (bez gravitace a ovládání).
func start_glide(v: Vector2, through: PhysicsBody2D):
	_end_grapple(false)
	_stop_drill()
	is_dashing = false
	is_gliding = true
	glide_velocity = v
	glide_through = through
	add_collision_exception_with(through)

## Konec průletu: vrátí dash i dvojskok, rychlost si nechá a vstup ji chvíli neubere.
func end_glide():
	if not is_gliding:
		return
	is_gliding = false
	if is_instance_valid(glide_through):
		remove_collision_exception_with(glide_through)
	glide_through = null
	velocity = glide_velocity
	momentum_lock = LIFT_LOCK
	can_dash = true
	dash_cooldown = 0.0
	air_jumps_left = MAX_AIR_JUMPS

## Vítr (měchy): v tomto snímku hráče posune o v * delta; rychlost a ovládání nemění.
func apply_wind(v: Vector2):
	if wind_frame != Engine.get_physics_frames():
		wind = Vector2.ZERO
		wind_frame = Engine.get_physics_frames()
	wind += v

## Zásah nepřítele útokem hráče (hasák, dash, hák): nové typy mají take_hit, starší take_damage.
func _hit_enemy(enemy: Node, damage: int, dir: Vector2) -> bool:
	if enemy.has_method("take_hit"):
		enemy.take_hit(damage, dir)
	elif enemy.has_method("take_damage"):
		enemy.take_damage(damage, dir)
	else:
		return false
	Audio.play("melee_hit")
	return true

func _apply_lift():
	if lift_timer <= 0.0:
		return
	velocity.x += lift_velocity.x
	if lift_velocity.y * gravity_dir < 0.0: # jen složka proti gravitaci
		velocity.y += lift_velocity.y
	momentum_lock = LIFT_LOCK
	lift_timer = 0.0

func perform_dash():
	if _ability_blocked(&"dash"):
		_show_missing_item_popup("Dash potlačen polem!")
		return
	if not _has_tool("gravity_coil"):
		_show_missing_item_popup("Chybí Gravity Coil!")
		return
	if not is_item_ready("gravity_coil"):
		_show_missing_item_popup("Cívka není ve slotu! Batoh: [Tab]")
		return
	var charged: bool = can_dash and dash_cooldown <= 0.0
	var stim_dash := not charged and stim_air_dashes > 0 and dash_cooldown <= DASH_COOLDOWN - DASH_MIN_GAP
	if (charged or stim_dash) and not is_crouching:
		if stim_dash:
			stim_air_dashes -= 1
		is_dashing = true
		swing_flight = false
		momentum_lock = 0.0
		can_dash = false
		dash_timer = DASH_DURATION
		Audio.play("dash")
		dash_cooldown = DASH_COOLDOWN
		dash_hit_enemies.clear()
		
		if sprite:
			sprite.modulate = Color(1.8, 0.6, 2.5, 0.95)
		
		var dash_dir_x = signf(Input.get_axis("move_left", "move_right"))
		var dash_dir_y = signf(Input.get_axis(up_action(), "crouch"))
		var dash_vec = Vector2(dash_dir_x, dash_dir_y)
		
		if dash_vec == Vector2.ZERO:
			dash_vec = Vector2(-1.0 if (sprite and sprite.flip_h) else 1.0, 0.0)
		else:
			dash_vec = dash_vec.normalized()
			
		velocity = dash_vec * DASH_SPEED

## Vrták ze slotu [LMB]: najde vrtatelnou skálu ve směru `aim_pos` (výchozí = myš) do DRILL_RANGE,
## zastaví hráče na místě (i ve vzduchu) a po DRILL_TIME ji rozbije. Bez skály v dosahu jen hláška.
func start_drill(aim_pos: Vector2 = Vector2.INF):
	if not _has_tool("drill"):
		_show_missing_item_popup("Chybí vrták!")
		return
	if not is_item_ready("drill"):
		_show_missing_item_popup("Vrták není ve slotu! Batoh: [Tab]")
		return
	if is_drilling or is_dashing:
		return
	if aim_pos == Vector2.INF:
		aim_pos = aim_point()
	var aim_dir := (aim_pos - global_position).normalized()
	# Paprsek s maskou hráče: zeď mezi hráčem a skálou vrtání zablokuje
	var query := PhysicsRayQueryParameters2D.create(global_position, global_position + aim_dir * DRILL_RANGE, collision_mask, [get_rid()])
	var rock = get_world_2d().direct_space_state.intersect_ray(query).get("collider")
	if not rock is DrillableRock:
		_show_missing_item_popup("Tady není co vrtat")
		return
	_end_grapple(false)
	is_drilling = true
	Audio.play("drill")
	drill_target = rock
	drill_timer = DRILL_TIME
	velocity = Vector2.ZERO
	if sprite and aim_dir.x != 0.0:
		sprite.flip_h = aim_dir.x < 0.0

func _process_drill(delta):
	velocity = Vector2.ZERO
	drill_timer -= delta
	if camera:
		camera.offset = Vector2(randf_range(-2.0, 2.0), randf_range(-2.0, 2.0))
	if drill_timer <= 0.0:
		if is_instance_valid(drill_target):
			drill_target.shatter()
		_stop_drill()

func _stop_drill():
	is_drilling = false
	drill_target = null
	if camera:
		camera.offset = Vector2.ZERO

func die():
	if is_dying:
		return
	is_dying = true
	Global.death_count += 1
	Audio.play("death")
	player_died.emit()
	get_tree().call_group("celeste_keys", "on_player_died")
	_end_grapple(false)
	_stop_drill()
	velocity = Vector2.ZERO
	var tw = create_tween()
	if sprite:
		tw.tween_property(sprite, "modulate", Color(3.0, 0.5, 0.3, 0.0), DEATH_FADE_TIME)
	tw.parallel().tween_property(death_fade, "color:a", 1.0, DEATH_FADE_TIME)
	tw.tween_callback(respawn)
	tw.tween_property(death_fade, "color:a", 0.0, DEATH_FADE_TIME)

## Návrat na checkpoint po smrti; nakonec globální room_reset (nepřátelé, plošiny, krystaly).
func respawn():
	clear_pills()
	end_glide()
	ability_blocks.clear()
	set_gravity_dir(1.0)
	global_position = spawn_point
	velocity = Vector2.ZERO
	momentum_lock = 0.0
	lift_timer = 0.0
	can_jump_cut = true
	stamina = stamina_max
	air_jumps_left = MAX_AIR_JUMPS
	melee_cooldown = 0.0
	dash_cooldown = 0.0
	health = max_health
	invulnerable_timer = 0.0
	if sprite:
		sprite.modulate = Color.WHITE
	if hearts_ui and hearts_ui.has_method("set_hearts"):
		hearts_ui.set_hearts(health, max_health)
	if stamina_bar:
		stamina_bar.visible = false
	if camera and camera.has_method("reset_to_spawn"):
		camera.reset_to_spawn()
	is_dying = false
	Global.room_reset.emit()

func take_damage(amount: int = HIT_DAMAGE, from_pos: Vector2 = Vector2.ZERO):
	if invulnerable_timer > 0 or is_dying or Global.cheats:
		return
	var damped := damp_timer > 0.0
	if damped: # tlumič: poloviční zásah (okamžité smrti a toxicita jdou mimo take_damage)
		amount = maxi(1, floori(amount * DAMP_DAMAGE))
	health -= amount
	invulnerable_timer = INVULNERABILITY_TIME
	Audio.play("hurt")
	hurt_anim = HURT_ANIM_TIME
	_stop_drill() # zásah vrtání přeruší

	if hearts_ui and hearts_ui.has_method("set_hearts"):
		hearts_ui.set_hearts(health, max_health)
		
	# Knockback od zdroje poškození
	if stomp_power() > 1.0:
		pass # Parní píst: rána hráče neodhodí
	elif from_pos != Vector2.ZERO:
		var to_player = (global_position - from_pos).normalized()
		if to_player == Vector2.ZERO:
			to_player = Vector2.UP
		velocity = to_player * 170.0 + Vector2(0, -120.0 * gravity_dir)
	else:
		velocity = Vector2(-150.0 if (sprite and sprite.flip_h) else 150.0, -120.0 * gravity_dir)
		
	# Červený záblesk poškození (s tlumičem tyrkysový: rána se odrazila)
	if sprite:
		var tw = create_tween()
		tw.tween_property(sprite, "modulate", Color(0.6, 2.4, 2.2) if damped else Color(3.0, 0.3, 0.3), 0.08)
		tw.tween_property(sprite, "modulate", Color.WHITE, 0.08)
		
	if health <= 0:
		die()

func heal(amount: int = HEALTH_PACK_HEAL) -> bool:
	if health >= max_health:
		return false
	health = min(health + amount, max_health)
	Audio.play("heal")
	if hearts_ui and hearts_ui.has_method("set_hearts"):
		hearts_ui.set_hearts(health, max_health)
	if sprite:
		var tw = create_tween()
		tw.tween_property(sprite, "modulate", Color(0.6, 2.0, 0.9), 0.12)
		tw.tween_property(sprite, "modulate", Color.WHITE, 0.15)
	return true

func add_crystal(amount: int = 1, id: String = ""):
	if not id.is_empty():
		if id in collected_crystal_ids:
			return
		collected_crystal_ids.append(id)
	crystals += amount
	if Global and Global.has_method("on_crystal_collected"):
		Global.on_crystal_collected(amount)
	if crystal_ui and crystal_ui.has_method("set_crystals"):
		crystal_ui.set_crystals(crystals, max_crystals)
	_play_crystal_pickup_fx()

func _play_crystal_pickup_fx():
	var float_label = Label.new()
	float_label.text = "+1 💎"
	float_label.position = Vector2(-12, -26)
	float_label.modulate = Color(0.35, 0.95, 1.0, 1.0)
	float_label.set("theme_override_font_sizes/font_size", 9)
	add_child(float_label)
	
	var tw = create_tween()
	tw.tween_property(float_label, "position:y", -42.0, 0.45)
	tw.parallel().tween_property(float_label, "modulate:a", 0.0, 0.45)
	tw.tween_callback(float_label.queue_free)

func _show_missing_item_popup(msg: String):
	Audio.play("error")
	_show_popup("⚠️ " + Pad.text(msg), Color(1.0, 0.35, 0.25))

## Krátký nápis, který vyletí nad hráčem.
func _show_popup(msg: String, color: Color):
	var float_label = Label.new()
	float_label.text = msg
	float_label.position = Vector2(-36, -30)
	float_label.modulate = color
	float_label.set("theme_override_font_sizes/font_size", 8)
	add_child(float_label)
	
	var tw = create_tween()
	tw.tween_property(float_label, "position:y", -46.0, 0.55)
	tw.parallel().tween_property(float_label, "modulate:a", 0.0, 0.55)
	tw.tween_callback(float_label.queue_free)

func _process_dash_attack():
	if not grid_inventory or not _has_tool("gravity_coil"):
		return
	var enemies = get_tree().get_nodes_in_group("enemies")
	for enemy in enemies:
		if not is_instance_valid(enemy):
			continue
		if enemy in dash_hit_enemies:
			continue
		var dist = global_position.distance_to(enemy.global_position)
		if dist <= 26.0:
			dash_hit_enemies.append(enemy)
			var kb_dir = (enemy.global_position - global_position).normalized()
			if kb_dir == Vector2.ZERO:
				kb_dir = velocity.normalized()
			if not _hit_enemy(enemy, DASH_DAMAGE, kb_dir) and enemy is CharacterBody2D:
				enemy.velocity = kb_dir * 220.0 + Vector2(0, -90.0)

func get_inventory_save_data() -> Array:
	if grid_inventory:
		return grid_inventory.to_save_data()
	return []

func load_inventory_save_data(data: Array):
	if grid_inventory:
		grid_inventory.load_save_data(data)
		if is_instance_valid(backpack_window) and backpack_window.has_method("setup"):
			backpack_window.setup(grid_inventory)
		if is_instance_valid(inventory_ui) and inventory_ui.has_method("update_ui"):
			inventory_ui.update_ui()

func set_gravity_dir(new_dir: float):
	if new_dir == gravity_dir:
		return
	gravity_dir = new_dir
	up_direction = Vector2(0, -gravity_dir)
	Audio.play("gravity")
	velocity.y *= 0.5
	if sprite:
		sprite.flip_v = gravity_dir < 0

# --- HÁK (GRAPPLING HOOK) S MÍŘENÍM MYŠÍ A POŠKOZENÍM ---

func get_hook_aim_info(custom_target_pos: Vector2 = Vector2.INF) -> Dictionary:
	var mouse_pos = custom_target_pos if custom_target_pos != Vector2.INF else aim_point()
	var to_mouse = mouse_pos - global_position
	var aim_dir = to_mouse.normalized()
	if aim_dir == Vector2.ZERO:
		aim_dir = Vector2.LEFT if (sprite and sprite.flip_h) else Vector2.RIGHT
		
	var target_pos = global_position + aim_dir * GRAPPLE_RANGE
	
	var space_state = get_world_2d().direct_space_state
	# Maska 3 = vrstva 1 (zem/zdi) + vrstva 2 (nepřátelé)
	var exclude_list = [get_rid()]
	var hit_enemy = null
	var hit_pos = Vector2.ZERO
	var hit_collider = null
	
	while true:
		var query = PhysicsRayQueryParameters2D.create(global_position, target_pos, 3, exclude_list)
		query.collide_with_areas = true
		var result = space_state.intersect_ray(query)
		if result.is_empty():
			break
		var collider = result.collider
		hit_pos = result.position
		
		# Kontrola, zda je kolidující objekt nepřítel nebo komponenta nepřítele (HurtArea/StompArea)
		var enemy_candidate = null
		if collider.is_in_group("enemies") or collider.has_method("take_hit") or collider.has_method("take_damage") or collider.name.begins_with("Enemy"):
			enemy_candidate = collider
		elif collider.get_parent() and (collider.get_parent().is_in_group("enemies") or collider.get_parent().has_method("take_hit") or collider.get_parent().has_method("take_damage") or collider.get_parent().name.begins_with("Enemy")):
			enemy_candidate = collider.get_parent()
			
		if enemy_candidate != null:
			hit_enemy = enemy_candidate
			break
			
		# Pokud je to Area2D, která není nepřítel (spouštěcí zóna apod.), ignorujeme ji a hledáme dál
		if collider is Area2D:
			exclude_list.append(result.rid)
			continue
			
		# Pevné těleso (svět, stěna, plošina)
		hit_collider = collider
		break
	
	if hit_enemy != null:
		return {"type": "enemy", "target": hit_enemy, "pos": hit_pos, "in_range": true}

	# Hák se chytá jen kotev (GrapplePoints) v přímé viditelnosti; zeď ho jen zastaví
	var best_anchor = null
	var best_anchor_dist = 28.0
	for anchor in get_tree().get_nodes_in_group("grapple_points"):
		var dist_to_player = global_position.distance_to(anchor.global_position)
		if dist_to_player <= GRAPPLE_RANGE:
			var proj = (anchor.global_position - global_position).project(aim_dir)
			if proj.dot(aim_dir) > 0:
				var perp = (anchor.global_position - (global_position + proj)).length()
				if perp < best_anchor_dist and space_state.intersect_ray(PhysicsRayQueryParameters2D.create(global_position, anchor.global_position, 1, [get_rid()])).is_empty():
					best_anchor = anchor
					best_anchor_dist = perp
	
	if best_anchor:
		return {"type": "anchor", "target": best_anchor, "pos": best_anchor.global_position, "in_range": true}
	if hit_collider != null:
		return {"type": "none", "target": null, "pos": hit_pos, "in_range": false}

	return {"type": "none", "target": null, "pos": target_pos, "in_range": false}

func fire_hook(custom_target_pos: Vector2 = Vector2.INF):
	if not grapple_enabled:
		return
	if _ability_blocked(&"grapple"):
		_show_missing_item_popup("Hák potlačen polem!")
		return
	if not _has_tool("grapple_hook"):
		_show_missing_item_popup("Chybí Hák!")
		return
	if not is_item_ready("grapple_hook"):
		_show_missing_item_popup("Hák není ve slotu! Batoh: [Tab]")
		return
		
	var info = get_hook_aim_info(custom_target_pos)
	if is_grappling and (info.type != "anchor" or info.target == grapple_anchor):
		return # na laně tlačítko jen navíjí, přehodit jde na jinou kotvu
	if info.type == "enemy" and hook_cooldown > 0.0:
		return
	var mouse_pos = custom_target_pos if custom_target_pos != Vector2.INF else aim_point()
	if sprite:
		sprite.flip_h = (mouse_pos.x < global_position.x)
		
	Audio.play("hook_fire")
	hook_fire_anim = HOOK_FIRE_ANIM_TIME
	match info.type:
		"enemy":
			# Zásah nepřítele: udělí poškození
			var enemy = info.target
			var hook_dir = (info.pos - global_position).normalized()
			hook_cooldown = HOOK_HIT_COOLDOWN
			_hit_enemy(enemy, hook_damage, hook_dir)
			_play_hook_strike_fx(info.pos, true)
			
		"anchor":
			# Záchyt za kotvu: lano dlouhé jako vzdálenost (pohyblivou kotvu hák sleduje, křehká začne praskat)
			grapple_point_pos = info.pos
			grapple_anchor = info.target
			if grapple_anchor.has_method("on_grappled"):
				grapple_anchor.on_grappled(self)
			is_grappling = true
			rope_length = global_position.distance_to(grapple_point_pos)
			swing_flight = false
			momentum_lock = 0.0
			Audio.play("hook_attach")
			is_dashing = false
			can_dash = true
			air_jumps_left = MAX_AIR_JUMPS
			if grapple_line:
				grapple_line.visible = true
				grapple_line.modulate.a = 1.0
				grapple_line.default_color = Color(0.85, 0.65, 0.25, 1.0)
				grapple_line.points = PackedVector2Array([Vector2.ZERO, to_local(grapple_point_pos)])
				
		_:
			# Výstřel do prázdna
			_play_hook_strike_fx(info.pos, false)

## Držené tlačítko háku (nebo útok s hákem ve slotu) navíjí lano.
func _is_reeling() -> bool:
	return Input.is_action_pressed("grapple") or Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) or (
		is_hook_equipped and (Input.is_action_pressed("use_tool") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)))

## Lano: gravitace a vstup mění rychlost, lano nedovolí být dál než jeho délka, tím se pohyb stáčí do oblouku.
## Skok = odraz s hybností, skrčení = jen pustit.
func _process_grapple(delta):
	if is_instance_valid(grapple_anchor):
		grapple_point_pos = grapple_anchor.global_position
	if Input.is_action_just_pressed("jump"):
		_end_grapple(true)
		velocity.y = (minf(velocity.y * gravity_dir, 0.0) * 0.5 + JUMP_VELOCITY * 0.9) * gravity_dir
		can_jump_cut = false
		Audio.play("jump")
		_apply_lift() # pohyblivá kotva přidá svou rychlost
		return
	if Input.is_action_just_pressed("crouch"):
		_end_grapple(true)
		return

	var direction := signf(Input.get_axis("move_left", "move_right"))
	velocity.y += gravity * gravity_dir * delta
	if is_on_floor():
		velocity.x = move_toward(velocity.x, direction * SPEED, ACCELERATION * delta)
	else:
		velocity.x += direction * SWING_ACCEL * delta
	if _is_reeling():
		# Zaseknutý hráč lano nenavine dopředu, jinak by ho pak vystřelilo
		rope_length = maxf(rope_length - ROPE_REEL_SPEED * delta, maxf(ROPE_MIN, global_position.distance_to(grapple_point_pos) - 10.0))
	if rope_length <= ROPE_MIN:
		velocity *= 1.0 - 6.0 * delta # navinuté lano: hráč zůstane viset, netočí se kolem kotvy
	var next: Vector2 = global_position + velocity * delta - grapple_point_pos
	if next.length() > rope_length:
		velocity = (grapple_point_pos + next.limit_length(rope_length) - global_position) / delta
	velocity = velocity.limit_length(SWING_MAX_SPEED)
	if sprite and absf(velocity.x) > 20.0:
		sprite.flip_h = velocity.x < 0.0
	move_and_slide()

	if grapple_line:
		grapple_line.visible = true
		grapple_line.modulate.a = 1.0
		var end := to_local(grapple_point_pos)
		var slack := maxf(rope_length - end.length(), 0.0) # volné lano se prověsí
		grapple_line.points = PackedVector2Array([Vector2.ZERO, end * 0.5 + Vector2(0, slack * 0.4 * gravity_dir), end])

## `keep_momentum`: hráč letí dál rychlostí z houpání a v letu ji ztrácí pomalu.
func _end_grapple(keep_momentum: bool):
	if not is_grappling:
		return
	is_grappling = false
	grapple_anchor = null
	if grapple_line:
		grapple_line.clear_points()
		grapple_line.visible = false
	can_dash = true
	air_jumps_left = MAX_AIR_JUMPS
	swing_flight = keep_momentum
	if not keep_momentum:
		velocity = Vector2.ZERO

func _play_hook_strike_fx(target_pos: Vector2, is_hit: bool):
	if not grapple_line:
		return
	grapple_line.visible = true
	grapple_line.modulate.a = 1.0
	grapple_line.default_color = Color(1.0, 0.25, 0.2, 1.0) if is_hit else Color(0.85, 0.65, 0.25, 0.7)
	grapple_line.points = PackedVector2Array([Vector2.ZERO, to_local(target_pos)])
	var tw = create_tween()
	tw.tween_property(grapple_line, "modulate:a", 0.0, 0.12)
	tw.tween_callback(func():
		if not is_grappling:
			grapple_line.clear_points()
			grapple_line.visible = false
			grapple_line.modulate.a = 1.0
			grapple_line.default_color = Color(0.85, 0.65, 0.25, 1.0)
	)

func _texture_platforms():
	var parent = get_parent()
	if not parent:
		return
	
	var block_texture = load("res://assets/aseprite/block-trava.png")
	var bg_texture = load("res://assets/aseprite/background.png")
	
	var bg = parent.get_node_or_null("Background")
	if bg and bg is ColorRect:
		var canvas_layer = CanvasLayer.new()
		canvas_layer.name = "BackgroundCanvas"
		canvas_layer.layer = -100
		
		var tex_rect = TextureRect.new()
		tex_rect.name = "BackgroundTexture"
		tex_rect.texture = bg_texture
		tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex_rect.stretch_mode = TextureRect.STRETCH_SCALE
		tex_rect.size = Vector2(320, 180)
		tex_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		
		canvas_layer.add_child(tex_rect)
		parent.add_child(canvas_layer)
		
		parent.remove_child(bg)
		bg.queue_free()
	
	if block_texture:
		_texture_node(parent, block_texture)

func _texture_node(node: Node, block_texture: Texture2D):
	if node == self:
		return
		
	if node is ColorRect:
		if node.name == "Background" or node.name == "BackgroundTexture":
			return
			
		var size = node.size
		var pos = node.position
		var color = node.color
		
		var tex_rect = TextureRect.new()
		tex_rect.name = node.name + "_tex"
		tex_rect.texture = block_texture
		tex_rect.stretch_mode = TextureRect.STRETCH_TILE
		tex_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		tex_rect.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		
		var target_scale = 0.25
		tex_rect.scale = Vector2(target_scale, target_scale)
		tex_rect.size = size / target_scale
		tex_rect.position = pos
		tex_rect.modulate = color
		
		var p = node.get_parent()
		var idx = node.get_index()
		p.add_child(tex_rect)
		p.move_child(tex_rect, idx)
		p.remove_child(node)
		node.queue_free()
		return

	var children = node.get_children()
	for child in children:
		if is_instance_valid(child):
			_texture_node(child, block_texture)
