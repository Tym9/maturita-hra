@tool
class_name Shopkeeper
extends NPCBase

## Potulný kramář Kvido: stojí v každé kapitole u jednoho checkpointu. Při prvním oslovení řekne
## své věty (dialogue_pages z props kapitoly), pak a při každém dalším [X] otevře okno krámku.

@export var stock: Array[String] = ["health_pack"]

const REGULAR_PAGE := "Tebe už poznám podle kroku. Pro stálé zákazníky mám na pilulky novou cenu. Vyšší. Stejně si je koupíš."

var window: ShopWindow = null

func _ready():
	super()
	if Engine.is_editor_hint():
		return
	add_to_group("shopkeepers")
	if not "mine_key" in stock: # klíč k zámkům s krystaly prodává Kvido všude
		var s := stock.duplicate()
		s.append("mine_key")
		stock = s
	if prompt:
		prompt.text = "[X] Krám"

func _unhandled_input(event):
	if window == null:
		super(event)

func talk():
	if window or DialogueManager.is_active or nearby_player == null:
		return
	if sprite:
		sprite.flip_h = nearby_player.global_position.x < global_position.x
	if has_talked or dialogue_pages.is_empty():
		open_shop()
		return
	var pages := dialogue_pages.duplicate()
	if Global.pill_count >= Global.PILLS_REGULAR:
		pages.append(REGULAR_PAGE)
	DialogueManager.start_dialogue(npc_name, npc_title, pages, portrait_texture, func():
		has_talked = true
		open_shop.call_deferred()) # až po klávese, která dialog zavřela (jinak by okno hned zavřela)

func open_shop():
	if window or nearby_player == null:
		return
	window = ShopWindow.open(nearby_player, stock)
	window.closed.connect(func(): window = null)
