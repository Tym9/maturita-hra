extends Control

## Dialogové okno ve společném vzhledu oken (GameTheme).
## Podporuje psací stroj (typewriter effect), portrét mluvčího, jméno a plynulé přepínání stránek.

signal dialogue_finished

@onready var name_label = $NameBadge/NameLabel
@onready var portrait_frame = $PortraitFrame
@onready var portrait_rect = $PortraitFrame/Portrait
@onready var text_label = $TextLabel
@onready var prompt_label = $Prompt/PromptLabel

var current_pages: Array = []
var current_page_idx: int = 0
var is_typing: bool = false
var type_timer: float = 0.0
var visible_chars_count: float = 0.0
const CHARS_PER_SECOND: float = 40.0

var prompt_blink: float = 0.0

func _ready():
	theme = GameTheme.make()
	Pad.track.call_deferred(prompt_label) # Pad se načítá až po DialogueManageru
	visible = false

func start_dialogue(speaker_name: String, speaker_title: String, pages: Array, portrait_tex: Texture2D = null):
	current_pages = pages
	current_page_idx = 0
	
	if speaker_title.is_empty():
		name_label.text = speaker_name
	else:
		name_label.text = "%s  •  %s" % [speaker_name, speaker_title]
		
	# Bez portrétu (cedule, deníky) začíná text u levého okraje
	portrait_rect.texture = portrait_tex
	portrait_frame.visible = portrait_tex != null
	text_label.offset_left = 50.0 if portrait_tex else 11.0
	
	visible = true
	_show_page(0)

func _show_page(idx: int):
	if idx >= current_pages.size():
		_finish_dialogue()
		return
		
	current_page_idx = idx
	var page_text = Pad.text(str(current_pages[idx]))
	text_label.text = page_text
	text_label.visible_characters = 0
	visible_chars_count = 0.0
	is_typing = true
	prompt_label.visible = false

func _process(delta):
	if not visible:
		return
		
	prompt_blink += delta * 4.0
	if prompt_label.visible:
		prompt_label.modulate.v = 0.85 + 0.15 * sin(prompt_blink)
		
	if is_typing:
		visible_chars_count += CHARS_PER_SECOND * delta
		text_label.visible_characters = int(visible_chars_count)
		
		if text_label.visible_characters >= text_label.text.length():
			text_label.visible_characters = -1
			is_typing = false
			prompt_label.visible = true

func handle_input():
	if not visible:
		return
		
	if is_typing:
		# Přeskočit animaci psacího stroje a zobrazit celý text okamžitě
		text_label.visible_characters = -1
		is_typing = false
		prompt_label.visible = true
	else:
		# Přejít na další stránku nebo ukončit dialog
		Audio.play("dialogue_next")
		if current_page_idx + 1 < current_pages.size():
			_show_page(current_page_idx + 1)
		else:
			_finish_dialogue()

func _finish_dialogue():
	visible = false
	current_pages = []
	current_page_idx = 0
	dialogue_finished.emit()
