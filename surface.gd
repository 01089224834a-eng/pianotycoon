extends Control

func box(rect: Rect2, color: Color, radius: int):
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(radius)
	draw_style_box(style,rect)

func caption(value: String, rect: Rect2, px: int, color: Color):
	var font := ThemeDB.fallback_font
	draw_string(font,rect.position+Vector2(0,(rect.size.y-font.get_height(px))/2+font.get_ascent(px)),value,HORIZONTAL_ALIGNMENT_CENTER,rect.size.x,px,color)
