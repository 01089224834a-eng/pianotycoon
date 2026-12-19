extends Node

signal economy_changed
var cash := 0.0
var passive_income_per_second := 0.0
var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://piano.json"))
var inventory = preload("res://materials.gd").new()

func _init():
	var economy: Dictionary = data.get("economy",{})
	cash = maxf(0.0,float(economy.get("starting_cash",0.0)))
	set_passive_income_per_second(float(economy.get("passive_income_per_second",0.0)))
	data.unlocked = data.unlocked.map(func(value): return int(value))

func unlocked(index: int) -> bool:
	return (data.get("dev_unlock_all", false) and index >= 0 and index < data.notes.size()) or index in data.unlocked

func completed(index: int, _start_us: int, _end_us: int, _duration_us: int):
	# Temporary: one rhythm per completed gesture, independent of length.
	if unlocked(index):
		inventory.collect(index, data.temporary_rhythm)


func set_passive_income_per_second(rate: float):
	passive_income_per_second = maxf(0.0,rate)
	set_process(passive_income_per_second > 0.0)
	economy_changed.emit()

func _process(delta: float):
	var cents_before := floori(cash * 100.0 + 0.00001)
	cash += passive_income_per_second * delta
	if floori(cash * 100.0 + 0.00001) != cents_before:
		economy_changed.emit()
