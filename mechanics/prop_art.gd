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
