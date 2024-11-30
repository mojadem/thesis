extends AudioStreamPlayer

@export var sample_rate := 16000

const EFFECT_NAME = "Capture"

var is_recording := false

var effect: AudioEffectCapture
var recording: PackedVector2Array

signal recorded(recording: PackedVector2Array)


func _ready() -> void:
	var bus_i := AudioServer.get_bus_index(EFFECT_NAME)
	effect = AudioServer.get_bus_effect(bus_i, 0)


func _process(_delta: float) -> void:
	if is_recording:
		_fill_buffer()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("push_to_talk"):
		_start_recording()

	if event.is_action_released("push_to_talk"):
		_stop_recording()


func _start_recording() -> void:
	print("start recording")
	is_recording = true
	recording.clear()
	effect.clear_buffer()


func _stop_recording() -> void:
	print("stop recording")
	is_recording = false
	recorded.emit(recording)


func _fill_buffer() -> void:
	var num_frames := effect.get_frames_available()
	recording.append_array(effect.get_buffer(num_frames))
