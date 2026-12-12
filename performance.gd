extends Node
signal began(index: int, start_us: int)
signal ended(index: int, start_us: int, end_us: int, duration_us: int)
signal canceled(index: int)
var sources := {}
var starts := {}
var state

func press(index: int, source: String):
	if sources.has(source) or not state.unlocked(index):
		return
	sources[source] = index
	if not starts.has(index):
		starts[index] = Time.get_ticks_usec()
		began.emit(index, starts[index])

func release(source: String):
	if not sources.has(source):
		return
	var index: int = sources[source]
	sources.erase(source)
	if index in sources.values():
		return
	var finish := Time.get_ticks_usec()
	var start: int = starts[index]
	starts.erase(index)
	ended.emit(index, start, finish, finish - start)

func _input(event):
	if event is InputEventKey and not event.echo:
		var code = event.physical_keycode if event.physical_keycode else event.keycode
		var index: int = state.data.keys.find(OS.get_keycode_string(code)) if code >= KEY_A and code <= KEY_Z else -1
		if index >= 0:
			if event.pressed and not (event.ctrl_pressed or event.alt_pressed or event.meta_pressed):
				press(index, "key"+str(index))
			elif not event.pressed:
				release("key"+str(index))
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		release("mouse")

func reset():
	sources.clear()
	for index in starts.keys():
		canceled.emit(index)
	starts.clear()

func _notification(what):
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		reset()
