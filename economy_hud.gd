extends Control

var state: Node
var balance: Label
var passive: Label

func _ready():
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)
	balance = create_value(Color("#f9e5b9"))
	passive = create_value(Color("#c8d8a2"))
	balance.position = Vector2(33,1)
	balance.size = Vector2(116,49)
	passive.position = Vector2(157,1)
	passive.size = Vector2(134,49)

func connect_balance():
	state.economy_changed.connect(refresh)
	refresh()

func create_value(tint: Color) -> Label:
	var item := Label.new()
	item.mouse_filter = Control.MOUSE_FILTER_IGNORE
	item.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	item.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	item.add_theme_font_size_override("font_size",19)
	item.add_theme_color_override("font_color",tint)
	item.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	add_child(item)
	return item

func format_money(value: float) -> String:
	var amount := floorf(maxf(0.0,value)*100.0 + 0.00001)/100.0
	return "%d" % int(amount) if is_equal_approx(amount,floorf(amount)) else "%.2f" % amount

func refresh():
	balance.text = "$" + format_money(state.cash)
	passive.text = "+$" + format_money(state.passive_income_per_second) + " /초"
	tooltip_text = "잔액 %s · 초당 자동 수익 %s" % [balance.text, passive.text]

func _draw():
	var width := size.x
	var height := size.y
	var corners := PackedVector2Array([Vector2(0,height/2),Vector2(23,0),Vector2(width-23,0),
		Vector2(width,height/2),Vector2(width-23,height),Vector2(23,height)])
	draw_set_transform(Vector2(0,3))
	draw_colored_polygon(corners,Color("#17100d68"))
	draw_set_transform(Vector2.ZERO)
	draw_colored_polygon(corners,Color("#261c16ed"))
	var outline := corners.duplicate()
	outline.append(corners[0])
	draw_polyline(outline,Color("#d0ab71"),1.6,true)
	draw_line(Vector2(153,11),Vector2(153,height-11),Color("#92734c"),1.1,true)
	for y in [19,23,27]:
		draw_arc(Vector2(32,y),7,0.0,TAU,22,Color("#d7ad71"),1.1,true)
