extends Node2D

## Vykresluje plovoucí pixel-art odznak [E] Otevřít nad truhlou

func _ready():
	Pad.changed.connect(queue_redraw)

func _draw():
	PropArt.badge(self, Pad.text("[E] Otevřít"))
