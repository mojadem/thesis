extends MeshInstance3D

@export var audio_analyzer: AudioAnalyzer
@export var scale_multiplier := 2.0
@export var interpolation_speed := 4.0

var mat: ShaderMaterial = preload("res://res/materials/npc.tres")
var current_scale := 1.0

var origin_y := 1.5
var float_speed := 1.0
var float_distance := 0.15
var time_accumulator := 0.0


func _ready() -> void:
	mesh.surface_set_material(0, mat.duplicate())
	time_accumulator = randf()


func _process(delta: float) -> void:
	time_accumulator += delta
	position.y = origin_y + sin(time_accumulator * float_speed) * float_distance


func _physics_process(delta: float) -> void:
	var magnitude := audio_analyzer.get_audio_magnitude() * scale_multiplier
	var target_scale := 1.0 + magnitude
	current_scale = lerp(current_scale, target_scale, delta * interpolation_speed)
	mesh.surface_get_material(0).set_shader_parameter("scale", current_scale)
