extends Node
var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://piano.json"))
var inventory = preload("res://materials.gd").new()

func _init():
	data.unlocked = data.unlocked.map(func(value): return int(value))

func unlocked(index: int) -> bool:
	return (data.get("dev_unlock_all", false) and index >= 0 and index < data.notes.size()) or index in data.unlocked

func completed(index: int, _start_us: int, _end_us: int, _duration_us: int):
	# Temporary: one rhythm per completed gesture, independent of length.
	if unlocked(index):
		inventory.collect(index, data.temporary_rhythm)
