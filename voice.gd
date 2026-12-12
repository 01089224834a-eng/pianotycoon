extends Node

const SAMPLES := [
	preload("res://salamander/C4.mp3"),
	preload("res://salamander/Ds4.mp3"),
	preload("res://salamander/Fs4.mp3"),
	preload("res://salamander/A4.mp3"),
	preload("res://salamander/C5.mp3")
]
const PIANO_BUS := &"PianoRoom"
var current: AudioStreamPlayer

func _ready():
	if AudioServer.get_bus_index(PIANO_BUS) >= 0:
		return
	AudioServer.add_bus()
	var idx := AudioServer.bus_count - 1
	AudioServer.set_bus_name(idx, PIANO_BUS)
	AudioServer.set_bus_send(idx, &"Master")
	var room := AudioEffectReverb.new()
	room.room_size = 0.68
	room.predelay_msec = 24.0
	room.damping = 0.38
	room.dry = 1.0
	room.wet = 0.16
	AudioServer.add_bus_effect(idx, room)

func strike(index: int):
	damp()
	var nearest := roundi(index / 3.0)
	var player := AudioStreamPlayer.new()
	player.stream = SAMPLES[nearest]
	player.pitch_scale = pow(2.0, (index - nearest * 3) / 12.0)
	player.volume_db = -4.0
	player.bus = PIANO_BUS
	add_child(player)
	player.finished.connect(player.queue_free)
	current = player
	player.play()

func damp():
	if not is_instance_valid(current):
		return
	# Each strike owns its release so a repeated note keeps the previous tail.
	var tail := current
	current = null
	var fade := tail.create_tween()
	fade.tween_interval(0.07)
	fade.tween_property(tail, "volume_db", -15.0, 0.39)
	fade.tween_property(tail, "volume_db", -54.0, 1.35)
	fade.tween_callback(tail.queue_free)
