class_name DepthLayer
extends CanvasGroup

## Jedna ze dvou vrstev místnosti (popředí / pozadí, v ASCII blok ```back). Co je v obou mřížkách stejné, leží
## přímo v místnosti a platí pořád; tady jsou jen dlaždice ("Tiles") a uzly jediné vrstvy. Aktivní vrstva má plné barvy
## a jemný světlý obrys, neaktivní je vybledlá, tmavší, za hráčem a nic nedělá (bez kolize, nezabíjí). Přepíná DepthArch;
## vstup do místnosti a smrt vrátí vrstvu, ve které leží respawn.
## CanvasGroup: shader dostane celou vrstvu najednou, takže obrys jde kolem tvaru, ne kolem každé dlaždice.
## Uzly ve vrstvě proto nesmí mít vlastní z_index (vypadly by ze skupiny).

const FADE_TIME := 0.15
const SHADER := "
shader_type canvas_item;
uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform float on = 1.0;
void fragment() {
	vec4 c = textureLod(screen_texture, SCREEN_UV, 0.0);
	if (c.a > 0.0001) c.rgb /= c.a;
	vec2 px = vec2(1.0 / 320.0, 1.0 / 180.0); // jeden pixel hry
	float around = min(min(textureLod(screen_texture, SCREEN_UV + vec2(px.x, 0.0), 0.0).a, textureLod(screen_texture, SCREEN_UV - vec2(px.x, 0.0), 0.0).a),
		min(textureLod(screen_texture, SCREEN_UV + vec2(0.0, px.y), 0.0).a, textureLod(screen_texture, SCREEN_UV - vec2(0.0, px.y), 0.0).a));
	vec3 lit = mix(c.rgb, vec3(0.80, 1.0, 0.94), around < 0.5 ? 0.35 : 0.0);
	vec3 dim = mix(vec3(dot(c.rgb, vec3(0.3, 0.59, 0.11))), c.rgb, 0.5) * 0.62;
	COLOR = vec4(mix(dim, lit, on), c.a * mix(0.7, 1.0, on));
}"

@export var is_back: bool = false

var active: bool = true
var tween: Tween = null

func _ready():
	var mat := ShaderMaterial.new()
	mat.shader = Shader.new()
	mat.shader.code = SHADER
	material = mat
	_apply(not is_back, false)
	Global.room_reset.connect(_to_respawn)
	Global.room_entered.connect(func(id: String):
		if id == Room.of(self).room_id:
			_to_respawn())

## Přepne místnost do druhé vrstvy.
static func flip(room: Room):
	for l in room.get_children():
		if l is DepthLayer:
			l._apply(not l.active, true)

func _to_respawn():
	var player = get_tree().get_first_node_in_group("player")
	var room := Room.of(self)
	if player and room.bounds().has_point(player.spawn_point):
		var home := room.nearest_respawn(player.spawn_point).get_parent() as DepthLayer
		_apply(is_back == (home != null and home.is_back), false)

func _apply(on: bool, animate: bool):
	active = on
	z_index = 0 if on else -1
	process_mode = PROCESS_MODE_INHERIT if on else PROCESS_MODE_DISABLED # tělesa a oblasti tím zmizí i z fyziky
	var tiles := get_node_or_null("Tiles") as TileMapLayer
	if tiles:
		tiles.collision_enabled = on
	if tween:
		tween.kill()
	if animate:
		tween = get_tree().create_tween() # ne vlastní tween: ten by ve vypnuté vrstvě stál
		tween.tween_property(material, "shader_parameter/on", float(on), FADE_TIME)
	else:
		material.set_shader_parameter("on", float(on))
