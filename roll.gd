extends "res://surface.gd"
const SPEED := 138.0
var background_opacity := 1.0
var background_tint := Color("#191d23")
var line_tint := Color("#98a7a7")
var bars: Array[Dictionary] = []
var lanes := {}
var grid_positions := PackedFloat32Array([0,120,240,360,480,600,720,840])

func start_note(index: int, start_us: int):
	bars.append({"index":index,"start":start_us,"end":0})

func stop_note(index: int):
	for bar in bars:
		if bar.index == index and bar.end == 0:
			bar.end = Time.get_ticks_usec()

func _process(_delta):
	if bars.is_empty():
		return
	var cutoff: float = Time.get_ticks_usec() - (size.y+14)*1000000.0/SPEED
	for i in range(bars.size()-1,-1,-1):
		if bars[i].end and bars[i].end < cutoff:
			bars.remove_at(i)
	queue_redraw()

func _draw():
	draw_rect(Rect2(Vector2.ZERO,size),Color(background_tint,background_opacity))
	for x in grid_positions:
		draw_line(Vector2(x,0),Vector2(x,size.y),Color(line_tint,0.21))
	for i in range(1,4):
		draw_line(Vector2(0,i*size.y/4),Vector2(size.x,i*size.y/4),Color(line_tint,0.12))
	var now := Time.get_ticks_usec()
	for bar in bars:
		var lane: Vector2 = lanes[bar.index]
		var bottom: float = size.y - (now-bar.end)*SPEED/1000000.0 if bar.end else size.y
		var top := minf(bottom-10,size.y-(now-bar.start)*SPEED/1000000.0)
		top = maxf(-10,top)
		if bottom <= 0:
			continue
		var accent := Color("b8a2ff") if bar.index in [1,3,6,8,10] else Color("77dfc7")
		box(Rect2(lane.x-lane.y/2,top,lane.y,bottom-top),accent,5)
		if not bar.end:
			draw_rect(Rect2(lane.x-lane.y/2,size.y-4,lane.y,4),Color.WHITE)
