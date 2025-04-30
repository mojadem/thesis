@tool
extends Node
class_name AudioAnalyzer

@export var bus_name := "Speech"

const MIN_HZ = 250.0
const MAX_HZ = 4000.0

var is_analyzing := false

var instance: AudioEffectSpectrumAnalyzerInstance


func _ready() -> void:
	var i := AudioServer.get_bus_index(bus_name)
	instance = AudioServer.get_bus_effect_instance(i, 0)


func get_audio_magnitude() -> float:
	return instance.get_magnitude_for_frequency_range(MIN_HZ, MAX_HZ).x
