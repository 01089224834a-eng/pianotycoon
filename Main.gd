extends ColorRect

const VIEW := Vector2(1152,648)
const ECONOMY_HUD := preload("res://economy_hud.gd")
const WORLD := preload("res://AcademyWorld.gd")
const ICONS := preload("res://academy_icons.png")
const CREST := preload("res://academy_crest.png")
const INK := Color("#362921")
const CREAM := Color("#f8e2bd")
const GOLD := Color("#b89962")
var stage := Control.new()
var viewport_box := SubViewportContainer.new()
var scene_view := SubViewport.new()
var world: Node3D
var chrome := Control.new()
var play_ui := Control.new()
var hint := PanelContainer.new()
var hint_text: Label
var menu := Panel.new()
var scrim := ColorRect.new()
var title: Label
var panel_icon: TextureRect
var body := VBoxContainer.new()
var performance := preload("res://performance.gd").new()
var roll := preload("res://roll.gd").new()
var hud := ECONOMY_HUD.new()
var rhythm: Label
var busy := false
var playing := false
var active_menu := ""
var hovered := -1
var camera_amount := 0.0
var facility := -1
var facility_amount := 0.0

func _ready():
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(stage)
	stage.size = VIEW
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(viewport_box)
	viewport_box.size = VIEW
	viewport_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	viewport_box.add_child(scene_view)
	scene_view.size = Vector2i(VIEW)
	scene_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	scene_view.msaa_3d = Viewport.MSAA_2X
	scene_view.own_world_3d = true
	world = WORLD.new()
	scene_view.add_child(world)
	performance.state = $GameState
	add_child(performance)
	performance.set_process_input(false)
	configure_roll()
	performance.began.connect(func(index,time):
		world.set_key_state(index,true)
		roll.start_note(index,time))
	performance.ended.connect($GameState.completed)
	performance.ended.connect(func(index,_start,_end,_duration): finish_note(index))
	performance.canceled.connect(finish_note)
	for index in 12:
		if not $GameState.unlocked(index):
			world.set_key_state(index,false,false)
	for layer in [chrome,play_ui]:
		stage.add_child(layer)
		layer.size = VIEW
		layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint.add_theme_stylebox_override("panel",style(Color("#221a16ec"),7))
	chrome.add_child(hint)
	hint_text = label(hint,"",17,CREAM)
	hint_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint.hide()

	$GameState.inventory.changed.connect(refresh_rhythm)
	set_up_lobby()
	set_up_play()
	set_up_menu()
	stage.add_child(hud)
	hud.position = Vector2(803,21)
	hud.size = Vector2(321,51)
	hud.state = $GameState
	hud.connect_balance()
	resized.connect(fit_stage)
	fit_stage()

func fit_stage():
	var ratio := minf(size.x/VIEW.x,size.y/VIEW.y)
	stage.scale = Vector2.ONE*ratio
	stage.position = (size-VIEW*ratio)/2

func set_up_lobby():
	var mast := Panel.new()
	mast.position = Vector2(30,22)
	mast.size = Vector2(370,82)
	mast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mast.add_theme_stylebox_override("panel",style(Color("#221913e9"),10))
	chrome.add_child(mast)
	var crest := TextureRect.new()
	crest.texture = CREST
	crest.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	crest.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	crest.mouse_filter = Control.MOUSE_FILTER_IGNORE
	crest.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	crest.position = Vector2(14,8)
	crest.size = Vector2(66,66)
	mast.add_child(crest)
	var brand := label(mast,"PIANO TYCOON",33,CREAM)
	var serif := SystemFont.new()
	serif.font_names = PackedStringArray(["Georgia","Times New Roman"])
	brand.add_theme_font_override("font",serif)
	brand.position = Vector2(89,9)
	var subtitle := label(mast,"음악 아카데미",14,Color("#dfbf88"))
	subtitle.position = Vector2(92,52)
	var dock := Panel.new()
	dock.position = Vector2(253,577)
	dock.size = Vector2(646,53)
	dock.add_theme_stylebox_override("panel",style(Color("#211914ed"),11))
	chrome.add_child(dock)
	var names := ["재료","악보","상점","설정"]
	for i in names.size():
		var action := button(dock,names[i],Rect2(7+i*158,6,156,41),open_menu.bind(names[i]))
		action.icon = icon_for(i)
		action.expand_icon = true
		action.add_theme_constant_override("icon_max_width",27)
		action.add_theme_constant_override("h_separation",11)

func icon_for(index: int) -> AtlasTexture:
	var icon := AtlasTexture.new()
	icon.atlas = ICONS
	icon.region = Rect2((index%2)*64,floori(index/2.0)*64,64,64)
	return icon

func configure_roll():
	var panel_view := SubViewport.new()
	panel_view.size = Vector2i(840,280)
	panel_view.transparent_bg = true
	panel_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(panel_view)
	panel_view.add_child(roll)
	roll.size = Vector2(840,280)
	roll.background_opacity = 0.55
	roll.background_tint = Color("#2f2622")
	roll.line_tint = Color("#e1be94")
	for i in 12:
		var x: float = world.keys[i].position.x
		var dark := i in [1,3,6,8,10]
		roll.lanes[i] = Vector2((x/2.584+0.5)*840,38 if dark else 66)
	world.set_up_roll(panel_view.get_texture())

func finish_note(index: int):
	world.set_key_state(index,false)
	roll.stop_note(index)

func set_up_play():
	button(play_ui,"‹  아카데미",Rect2(28,22,125,42),travel.bind(false))
	button(play_ui,"재료",Rect2(163,22,81,42),open_menu.bind("재료"))
	var count_panel := PanelContainer.new()
	count_panel.position = Vector2(255,22)
	count_panel.size = Vector2(142,42)
	count_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	count_panel.add_theme_stylebox_override("panel",style(Color("#261c16e8"),8))
	play_ui.add_child(count_panel)
	rhythm = label(count_panel,"",17,CREAM)
	rhythm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rhythm.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	refresh_rhythm()
	play_ui.hide()

func refresh_rhythm():
	if rhythm:
		rhythm.text = "4분음표   × %d" % $GameState.inventory.rhythms.get("quarter",0)

func pointer_position(global_point: Vector2) -> Vector2:
	return stage.get_global_transform().affine_inverse()*global_point

func _process(_delta):
	if busy or playing or facility >= 0 or menu.visible:
		change_hover(-1)
		return
	var local := pointer_position(get_viewport().get_mouse_position())
	var dock := Rect2(253,577,646,53)
	var candidate: int = world.target_at(local) if Rect2(Vector2.ZERO,VIEW).has_point(local) and not dock.has_point(local) else -1
	change_hover(candidate)
	if hovered >= 0:
		hint.position = (local+Vector2(20,-38)).clamp(Vector2(8,8),VIEW-hint.size-Vector2(8,8))

func change_hover(index: int):
	if index == hovered:
		return
	hovered = index
	world.show_hover(hovered)
	hint.visible = index >= 0
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if index >= 0 else Input.CURSOR_ARROW)
	if index >= 0:
		hint_text.text = world.targets[index].name

func _unhandled_input(event):
	if busy or menu.visible:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var at := pointer_position(event.position)
		if not Rect2(Vector2.ZERO,VIEW).has_point(at):
			return
		if playing:
			var note: int = world.note_at(at)
			if note >= 0:
				performance.press(note,"mouse")
		elif facility < 0:
			var index: int = world.target_at(at)
			if index >= 0:
				var action: String = world.targets[index].name
				if action == "피아노 연주":
					travel(true)
				else:
					visit(index)
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ENTER and not playing and facility < 0:
		travel(true)

func set_up_menu():
	stage.add_child(scrim)
	scrim.size = VIEW
	scrim.color = Color(0.05,0.03,0.02,0.41)
	scrim.gui_input.connect(func(event):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			dismiss_menu())
	scrim.hide()
	stage.add_child(menu)
	menu.position = Vector2(287,133)
	menu.size = Vector2(578,366)
	menu.add_theme_stylebox_override("panel",style(Color("#ead4b4"),17))
	title = label(menu,"",28,INK)
	title.position = Vector2(85,23)
	panel_icon = TextureRect.new()
	panel_icon.position = Vector2(32,17)
	panel_icon.size = Vector2(43,43)
	panel_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	panel_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu.add_child(panel_icon)
	var rule := ColorRect.new()
	rule.position = Vector2(31,72)
	rule.size = Vector2(520,1)
	rule.color = Color("#ba9b66")
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu.add_child(rule)
	button(menu,"닫기",Rect2(475,23,76,40),dismiss_menu)
	menu.add_child(body)
	body.position = Vector2(33,91)
	body.size = Vector2(513,0)
	body.add_theme_constant_override("separation",14)
	menu.hide()
	$GameState.inventory.changed.connect(func():
		if active_menu == "재료":
			open_menu("재료"))



func open_menu(name: String):
	if busy or (playing and name != "재료"):
		return
	active_menu = name
	menu.position = Vector2(35,142) if facility >= 0 else Vector2(287,133)
	title.text = name
	menu.size.y = 350 if name == "재료" else 230
	scrim.color.a = 0.20 if facility >= 0 else 0.41
	var icon_index := ["재료","악보","상점","설정"].find(name)
	panel_icon.texture = icon_for(icon_index) if icon_index >= 0 else CREST
	menu.show()
	scrim.show()
	performance.reset()
	performance.set_process_input(false)

	for child in body.get_children():
		body.remove_child(child)
		child.queue_free()
	match name:
		"재료":
			var state = $GameState
			var grid := GridContainer.new()
			grid.columns = 4
			body.add_child(grid)
			for i in state.data.notes.size():
				var entry := label(grid,"%s   × %d" % [state.data.notes[i],state.inventory.pitches.get(i,0)],18,INK)
				entry.custom_minimum_size = Vector2(115,37)
			label(body,"4분음표   × %d" % state.inventory.rhythms.get("quarter",0),17,INK)
		"설정":
			label(body,"피아노 음량",20,INK)
			var volume := HSlider.new()
			volume.min_value = 0
			volume.max_value = 100
			volume.custom_minimum_size.y = 24
			var master := AudioServer.get_bus_index("Master")
			volume.value = roundf(db_to_linear(AudioServer.get_bus_volume_db(master))*100)
			body.add_child(volume)
			volume.value_changed.connect(func(value): AudioServer.set_bus_volume_db(master,linear_to_db(maxf(value/100.0,0.0001))))
		"연구실":
			label(body,"건반 연구",20,INK)
			var state = $GameState
			var count := 0
			for i in state.data.notes.size():
				count += int(state.unlocked(i))
			label(body,"연주 가능   %d / %d" % [count,state.data.notes.size()],17,INK)
			panel_action("피아노 연습",travel.bind(true))
		"악보 작업실":
			label(body,"악보를 준비할 작업 공간입니다.",18,INK)
			panel_action("악보 보관함 보기",open_menu.bind("악보"))
		"악보":
			label(body,"보관 중인 악보가 없습니다.",18,INK)
			panel_action("악보 작업실 보기",open_menu.bind("악보 작업실"))
		"상점":
			label(body,"현재 진열된 상품이 없습니다.",18,INK)
			panel_action("보유 재료 보기",open_menu.bind("재료"))

func panel_action(value: String, action: Callable):
	var item := button(body,value,Rect2(),action)
	item.custom_minimum_size.y = 43

func visit(index: int):
	if busy or facility >= 0:
		return
	busy = true
	facility = index
	chrome.hide()
	change_hover(-1)
	var movement := create_tween()
	movement.tween_method(update_facility,0.0,1.0,1.52)
	movement.tween_callback(func():
		busy = false
		open_menu(world.targets[index].name))

func update_facility(value: float):
	facility_amount = value
	world.visit_pose(facility,value)

func leave_facility(then_play: bool = false):
	if busy or facility < 0:
		return
	busy = true
	close_menu()
	var movement := create_tween()
	movement.tween_method(update_facility,facility_amount,0.0,1.34)
	movement.tween_callback(func():
		facility = -1
		busy = false
		chrome.show()
		if then_play:
			travel(true))

func dismiss_menu():
	if facility >= 0:
		leave_facility()
	else:
		close_menu()

func close_menu():
	active_menu = ""
	menu.hide()
	scrim.hide()
	performance.set_process_input(playing and not busy)

func travel(inward: bool):
	if busy or playing == inward:
		return
	if inward and facility >= 0:
		leave_facility(true)
		return
	busy = true
	close_menu()
	chrome.hide()
	play_ui.hide()
	change_hover(-1)
	performance.reset()
	performance.set_process_input(false)
	var animation := create_tween()
	animation.tween_method(
		update_piano_camera,
		camera_amount,1.0 if inward else 0.0,1.22
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	animation.tween_callback(func():
		playing = inward
		busy = false
		chrome.visible = not inward
		play_ui.visible = inward
		performance.set_process_input(inward))

func update_piano_camera(value: float):
	camera_amount = value
	world.pose(value)
	var alpha := smoothstep(0.70,1.0,value)
	world.roll_display.visible = alpha > 0.0
	world.roll_display.material_override.albedo_color.a = alpha

func _unhandled_key_input(event):
	if event.is_action_pressed("ui_cancel"):
		if menu.visible:
			dismiss_menu()
		elif playing:
			travel(false)

func label(parent: Node,value: String,px: int,tint: Color) -> Label:
	var item := Label.new()
	item.text = value
	item.add_theme_font_size_override("font_size",px)
	item.add_theme_color_override("font_color",tint)
	parent.add_child(item)
	return item

func button(parent: Node,value: String,rect: Rect2,action: Callable) -> Button:
	var item := Button.new()
	item.text = value
	item.position = rect.position
	item.size = rect.size
	item.focus_mode = Control.FOCUS_CLICK if value.begins_with("‹") else Control.FOCUS_ALL
	item.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	item.add_theme_font_size_override("font_size",17)
	item.add_theme_color_override("font_color",CREAM)
	item.add_theme_color_override("font_hover_color",Color("#fff0c9"))
	item.add_theme_stylebox_override("normal",style(Color("#32251de8"),7))
	item.add_theme_stylebox_override("hover",style(Color("#5e4632"),7))
	item.add_theme_stylebox_override("pressed",style(Color("#785941"),7))
	var focus_style := style(Color.TRANSPARENT,7)
	focus_style.set_border_width_all(2)
	focus_style.border_color = Color("#f4d594")
	item.add_theme_stylebox_override("focus",focus_style)
	if action.is_valid():
		item.pressed.connect(action)
	parent.add_child(item)
	return item

func style(tint: Color, radius: int) -> StyleBoxFlat:
	var result := StyleBoxFlat.new()
	result.bg_color = tint
	result.set_corner_radius_all(radius)
	result.set_border_width_all(1)
	result.border_color = GOLD
	if tint.a > 0.35:
		result.shadow_color = Color(0.09,0.055,0.04,0.34)
		result.shadow_size = 4
		result.shadow_offset = Vector2(0,2)
	result.content_margin_left = 13
	result.content_margin_right = 13
	result.content_margin_top = 4
	result.content_margin_bottom = 4
	return result
