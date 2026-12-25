class_name PropArt
extends RefCounted

## Roztažitelné textury herních prvků: okraje zůstanou, střed se opakuje (lis, pás, zámek).
static func bar(texture: Texture2D, side: int, top := 0) -> StyleBoxTexture:
	var box := StyleBoxTexture.new()
	box.texture = texture
	box.texture_margin_left = side
	box.texture_margin_right = side
	box.texture_margin_top = top
	box.texture_margin_bottom = top
	box.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	box.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	return box

## Odznak s klávesou nad postavou nebo truhlou, široký podle textu (střed = počátek).
static func badge(on: CanvasItem, text: String):
	var font := ThemeDB.fallback_font
	var w := ceilf(font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 7).x) + 10.0
	on.draw_style_box(bar(preload("res://assets/hud/prompt.png"), 3, 3), Rect2(roundf(-w / 2.0), -7, w, 14))
	on.draw_string(font, Vector2(roundf(-w / 2.0) + 5.0, 3), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color(1.0, 0.9, 0.55))
