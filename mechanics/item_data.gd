class_name ItemData
extends RefCounted

## Definice předmětu pro mřížkový inventář (velikost width x height v buňkách).

var id: String = ""
var name: String = ""
var description: String = ""
var width: int = 1
var height: int = 1
var color_main: Color = Color(0.6, 0.6, 0.7, 1.0)
var color_accent: Color = Color(1.0, 1.0, 1.0, 1.0)
## Obrázek v plné velikosti (16 px na buňku) a ikona 16x16 do lišt; neznámý předmět nemá nic
var art: Texture2D = null
var icon: Texture2D = null

func _init(p_id: String, p_name: String, p_w: int, p_h: int, p_col: Color, p_desc: String = ""):
	id = p_id
	name = p_name
	width = p_w
	height = p_h
	color_main = p_col
	color_accent = p_col.lightened(0.35)
	description = p_desc
	var path := "res://assets/items/%s.png" % p_id
	if ResourceLoader.exists(path):
		art = load(path)
		var small := "res://assets/items/%s_small.png" % p_id
		icon = load(small) if ResourceLoader.exists(small) else art

static func create(item_id: String) -> RefCounted:
	match item_id:
		"wrench":
			return new("wrench", "Hasák", 1, 2, Color(0.85, 0.55, 0.25), "Hasák [LMB]: útok na blízko (2 poškození).")
		"grapple_hook":
			return new("grapple_hook", "Přitahovací hák", 2, 1, Color(0.92, 0.75, 0.32), "Hák [RMB]: lano na kotvy. Drž = navíjí, skok = odraz s rychlostí. Nepřítele zraní na dálku (1 poškození).")
		"gravity_coil":
			return new("gravity_coil", "Gravitační cívka", 2, 2, Color(0.65, 0.35, 0.95), "Gravity Coil [Mezerník]: bleskový výpad (Dash), který prorazí nepřátele (2 poškození). Nabíjí se 5 s.")
		"health_pack":
			return new("health_pack", "Lékárnička", 1, 1, Color(0.25, 0.85, 0.45), "Lékárnička [Q]: doplní 40 životů. Stačí ji mít v batohu.")
		"stim_pill":
			return new("stim_pill", "Parní stimulant", 1, 1, Color(1.0, 0.55, 0.2), "Stimulant [R]: 10 s rychlejší běh (s cívkou i druhý dash ve vzduchu). Toxicita +30, pak 10 s dojezd: pomalejší běh, půl staminy.")
		"vision_pill":
			return new("vision_pill", "Krystalový prach", 1, 1, Color(0.75, 0.4, 1.0), "Krystalový prach [V]: 8 s vidíš skrz falešné zdi, skryté krystaly prosvítají a šipka ukáže nejbližší krystal. Toxicita +35.")
		"damp_pill":
			return new("damp_pill", "Tlumič", 1, 1, Color(0.3, 0.85, 0.8), "Tlumič [T]: 8 s bereš poloviční zásahy, ale běžíš pomaleji. Okamžitou smrt nezastaví. Toxicita +25.")
		"mine_key":
			return new("mine_key", "Klíč", 1, 2, Color(1.0, 0.85, 0.35), "Klíč: dotkni se zámku s klíčovou dírkou, odemkne ho a spotřebuje se. Prodává ho Kvido.")
		"drill":
			return new("drill", "Důlní vrták", 2, 1, Color(0.6, 0.62, 0.68), "Vrták [LMB, ve slotu]: zastaví tě na místě (i ve vzduchu) a za 2 s provrtá popraskanou skálu směrem k myši.")
		"gravity_crystal":
			return new("gravity_crystal", "Gravitační krystal", 1, 1, Color(0.25, 0.92, 1.0), "Sběratelský krystal (jahoda z Celeste): v batohu se jen počítá, nezabírá místo.")
		"steam_crystal":
			return new("steam_crystal", "Éterický krystal", 1, 1, Color(0.25, 0.92, 1.0), "Zářící krystal z hlubin reaktoru.")
		_:
			return new(item_id, item_id.capitalize(), 1, 1, Color(0.5, 0.5, 0.5), "Neznámý předmět.")
