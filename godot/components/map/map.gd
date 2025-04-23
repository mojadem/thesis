@tool
extends Map

@export_tool_button("Regenerate", "Callable") var regenerate_action = regenerate

@export var params: MapParams

@export var palette: ColorPaletteGenerator:
	set(value):
		palette = value
		if not palette:
			return

		_assign_palette()
		palette.changed.connect(_assign_palette)

@export var noise_tex: NoiseTexture2D
@export var use_heightmap: bool = true
@export var flower_mesh: Mesh
@export var tree_mesh: Mesh
@export var ground_material: ShaderMaterial
@export var wall_material: ShaderMaterial

@onready var collision_shape: CollisionShape3D = %CollisionShape3D
@onready var ground_mesh: MeshInstance3D = %GroundMesh
@onready var wall_mesh: MeshInstance3D = %WallMesh
@onready var flower_multimesh: MultiMeshInstance3D = %FlowerMultiMesh
@onready var tree_multimesh: MultiMeshInstance3D = %TreeMultiMesh


func _ready() -> void:
	_assign_palette()

	if not params:
		print("ERROR: no params in map.gd")
	# else:
	# 	regenerate()


func regenerate() -> void:
	if not params:
		params = MapParams.new()

	_clear_geometry()
	set_params(params)

	if noise_tex and noise_tex.noise:
		set_noise(noise_tex.noise)

	ground_mesh.mesh = generate_ground_mesh(use_heightmap)
	ground_mesh.mesh.surface_set_material(0, ground_material)
	collision_shape.shape = ground_mesh.mesh.create_trimesh_shape()

	if use_heightmap:
		wall_mesh.mesh = generate_wall_mesh()
		wall_mesh.mesh.surface_set_material(0, wall_material)

	flower_multimesh.multimesh = generate_flower_multimesh(flower_mesh)
	tree_multimesh.multimesh = generate_tree_multimesh(tree_mesh)


func _clear_geometry() -> void:
	clear_geometry()
	ground_mesh.mesh = null
	wall_mesh.mesh = null
	flower_multimesh.multimesh = null
	tree_multimesh.multimesh = null
	collision_shape.shape = null


func _assign_palette() -> void:
	if not palette:
		palette = ColorPaletteGenerator.new()

	ground_material.set_shader_parameter("horizontal_color", palette.stone_color)
	ground_material.set_shader_parameter("vertical_color", palette.grass_color)
	wall_material.set_shader_parameter("color", palette.stone_color)

	tree_mesh.surface_get_material(0).set_shader_parameter("color", palette.leaves_color)
	tree_mesh.surface_get_material(1).set_shader_parameter("color", palette.wood_color)

	flower_mesh.surface_get_material(0).set_shader_parameter("color1", palette.flower_colors[0])
	flower_mesh.surface_get_material(0).set_shader_parameter("color2", palette.flower_colors[1])
	flower_mesh.surface_get_material(0).set_shader_parameter("color3", palette.flower_colors[2])
