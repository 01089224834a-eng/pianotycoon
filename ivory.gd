extends "res://surface.gd"
var black := false
var locked := true
var shortcut := ""
var note := ""
var depth := 0.0:
	set(value):
		depth = value
		queue_redraw()
var motion: Tween
var voice = preload("res://voice.gd").new()

func animate(down: bool, index: int):
	if motion:
		motion.kill()
	motion = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	motion.tween_property(self,"depth",1.0 if down else 0.0,0.055 if down else 0.15)
	if down:
		voice.strike(index)
	else:
		voice.damp()

var slope := 0.0

func outline(h: float, inset: float = 0.0) -> PackedVector2Array:
	var shift := slope*h
	var spread := h*0.008
	return PackedVector2Array([Vector2(inset,0),Vector2(size.x-inset,0),
		Vector2(size.x-inset+shift+spread,h),Vector2(inset+shift-spread,h)])

func _has_point(point: Vector2) -> bool:
	return Geometry2D.is_point_in_polygon(point,outline(size.y))

func _draw():
	var h := size.y - (15 if black else 12) + depth*8
	var face := Color("24262b") if black else Color("faf8f2")
	var ink := Color("edece7") if black else Color("252932")
	if locked:
		face = Color("37393e") if black else Color("929698")
	else:
		face = face.lerp(Color("7362bb") if black else Color("7ce2ca"),depth)
	if black:
		draw_set_transform(Vector2(3,4))
		draw_colored_polygon(outline(size.y+2),Color(0,0,0,0.19))
		draw_set_transform(Vector2.ZERO)
	draw_colored_polygon(outline(size.y),Color("0b0c10") if black else Color("c6c3bb"))
	draw_colored_polygon(outline(h,3 if black else 0),face)
	var edge := slope*h
	draw_line(Vector2(edge+4,h-2),Vector2(edge+size.x-4,h-2),Color(1,1,1,0.18 if black else 0.85),2)
	if not black:
		draw_rect(Rect2(0,0,size.x,7),Color(0,0,0,0.09))
	caption(note if not locked else "–",Rect2(edge,h-68,size.x,32),16 if black else 20,ink)
	caption(shortcut,Rect2(edge,h-37,size.x,26),14,Color(ink,0.72))
