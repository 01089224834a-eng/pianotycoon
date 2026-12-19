extends "res://surface.gd"

var academy_layout := false

func _draw():
	if academy_layout:
		draw_academy_case()
		return
	box(Rect2(2,284,928,293),Color("080a0c"),13)
	draw_colored_polygon(PackedVector2Array([Vector2(19,278),Vector2(913,278),Vector2(930,560),Vector2(2,560)]),Color("292c31"))
	box(Rect2(18,273,896,29),Color("111316"),6)
	draw_rect(Rect2(21,275,890,2),Color("494c51"))
	draw_rect(Rect2(46,294,840,6),Color("983b45"))
	box(Rect2(4,555,924,12),Color("191b20"),5)


func draw_academy_case():
	box(Rect2(0,20,932,563),Color("#120e0dcc"),18)
	box(Rect2(3,14,926,562),Color("#1b1717"),16)
	box(Rect2(9,19,914,551),Color("#362927"),12)
	box(Rect2(13,23,906,541),Color("#221b1c"),10)
	box(Rect2(19,28,894,24),Color("#3a2b27"),5)
	draw_line(Vector2(27,34),Vector2(905,34),Color("#af874f"),2,true)
	draw_line(Vector2(27,40),Vector2(905,40),Color("#66503a"),1,true)
	for x in [28,885]:
		draw_rect(Rect2(x,35,16,6),Color("#cc9a5f"))
	box(Rect2(34,49,864,223),Color("#130f10"),6)
	draw_rect(Rect2(45,271,842,8),Color("#78403e"))
	draw_line(Vector2(45,270),Vector2(886,270),Color("#ad8656"),2,true)
	box(Rect2(12,562,908,8),Color("#46312b"),4)
	draw_line(Vector2(27,566),Vector2(905,566),Color("#ad8656"),1,true)
