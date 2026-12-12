extends "res://surface.gd"

func _draw():
	box(Rect2(2,284,928,293),Color("080a0c"),13)
	draw_colored_polygon(PackedVector2Array([Vector2(19,278),Vector2(913,278),Vector2(930,560),Vector2(2,560)]),Color("292c31"))
	box(Rect2(18,273,896,29),Color("111316"),6)
	draw_rect(Rect2(21,275,890,2),Color("494c51"))
	draw_rect(Rect2(46,294,840,6),Color("983b45"))
	box(Rect2(4,555,924,12),Color("191b20"),5)
