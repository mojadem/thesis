extends MeshInstance3D

@export var audio_analyzer: AudioAnalyzer
@export var scale_multiplier := 2.0
@export var interpolation_speed := 4.0

var mat: ShaderMaterial = preload("res://res/materials/npc.tres")
var current_scale := 1.0


func _ready() -> void:
	mesh.surface_set_material(0, mat.duplicate())


func _physics_process(delta: float) -> void:
	var magnitude := audio_analyzer.get_audio_magnitude() * scale_multiplier
	var target_scale := 1.0 + magnitude
	current_scale = lerp(current_scale, target_scale, delta * interpolation_speed)
	mesh.surface_get_material(0).set_shader_parameter("scale", current_scale)
