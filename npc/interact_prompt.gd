extends Node2D

## Vykresluje plovoucí pixel-art odznak [X] Mluvit nad hlavou NPC (kramář si text mění)

var text: String = "[X] Mluvit"

func _ready():
	Pad.changed.connect(queue_redraw)

func _draw():
	PropArt.badge(self, Pad.text(text))
