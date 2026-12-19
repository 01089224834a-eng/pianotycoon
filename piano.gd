extends Control
var state
var keys := {}
var academy_layout := false
@onready var performance = $Performance

func _ready():
	if not state:
		state = preload("res://game_state.gd").new()
		add_child(state)
	performance.state = state
	if academy_layout:
		$Case.academy_layout = true
		$Case.queue_redraw()
		$Roll.position.y = 51
		$Roll.size.y = 220
		$Roll.background_opacity = 0.92
		$Roll.background_tint = Color("#231c1b")
		$Roll.line_tint = Color("#d1aa78")
	performance.began.connect(func(i,t):
		keys[i].animate(true,i)
		$Roll.start_note(i,t))
	performance.ended.connect(state.completed)
	performance.ended.connect(func(i,_a,_b,_d): finish(i))
	performance.canceled.connect(finish)
	$Inventory.toggled.connect(func(open): $Contents.visible = open)
	for i in [0,2,4,5,7,9,11,1,3,6,8,10]:
		var key = preload("res://ivory.gd").new()
		var black: bool = i in [1,3,6,8,10]
		var slot: int = [0,1,1,2,2,3,4,4,5,5,6,6][i]
		key.name = "Key_"+state.data.keys[i]
		key.black = black
		key.note = state.data.notes[i]
		key.shortcut = state.data.keys[i]
		key.locked = not state.unlocked(i)
		key.position = Vector2(46+120*slot+(-33 if black else 2),278 if academy_layout else 300)
		key.size = Vector2(66,149) if black else Vector2(116,251)
		if academy_layout:
			key.size.y = 175 if black else 284
		key.slope = (key.position.x+key.size.x/2-466)*0.000136
		$Roll.lanes[i] = Vector2(key.position.x+key.size.x/2-46,40 if black else 60)
		key.add_child(key.voice)
		key.gui_input.connect(on_key.bind(i))
		add_child(key)
		keys[i] = key
	state.inventory.changed.connect(refresh)
	refresh()
	visibility_changed.connect(sync_visibility)
	sync_visibility()

func sync_visibility():
	performance.set_process_input(is_visible_in_tree())
	if not is_visible_in_tree():
		performance.reset()

func on_key(event, i):
	if not performance.is_processing_input():
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		performance.press(i,"mouse")

func finish(i):
	keys[i].animate(false,i)
	$Roll.stop_note(i)

func refresh():
	var inv = state.inventory
	var rhythm = state.data.temporary_rhythm
	$Rhythm.text = "%s   × %d" % [state.data.rhythms[rhythm], inv.rhythms.get(rhythm,0)]
	var grid = $Contents/Grid
	for i in state.data.notes.size():
		if grid.get_child_count() <= i:
			var item := Label.new()
			item.custom_minimum_size = Vector2(120,44)
			item.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			item.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			grid.add_child(item)
		var count: int = inv.pitches.get(i,0)
		var entry: Label = grid.get_child(i)
		entry.text = "%s   × %d" % [state.data.notes[i], count]
		entry.modulate = (Color("b8a2ff") if keys[i].black else Color("77dfc7")) if count else Color("969ca5")
