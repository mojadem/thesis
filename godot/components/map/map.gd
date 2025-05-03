@tool
extends Map

@export_tool_button("Generate", "Callable") var generate_action = generate

@export var params := MapParams.new()
@export var palette: ColorPaletteGenerator = ColorPaletteGenerator.new()
@export var use_heightmap: bool = true

@onready var ground_mesh: MeshInstance3D = %GroundMesh
@onready var ground_collision: CollisionShape3D = %GroundCollisionShape
@onready var wall_mesh: MeshInstance3D = %WallMesh
@onready var wall_collision: CollisionShape3D = %WallCollisionShape
@onready var flower_multimesh: MultiMeshInstance3D = %FlowerMultiMesh
@onready var tree_multimesh: MultiMeshInstance3D = %TreeMultiMesh

var noise_tex: NoiseTexture2D = preload("res://res/seamless_noise.tres")
var flower_mesh: Mesh = preload("res://res/mesh/flower_mesh.tres")
var tree_mesh: Mesh = preload("res://res/mesh/tree_mesh.tres")

var ground_mat: ShaderMaterial = preload("res://res/materials/ground.tres")
var stone_mat: ShaderMaterial = preload("res://res/materials/stone.tres")
var flower_mat: ShaderMaterial = preload("res://res/materials/flower.tres")
var leaves_mat: ShaderMaterial = preload("res://res/materials/leaves.tres")
var wood_mat: ShaderMaterial = preload("res://res/materials/wood.tres")


func generate() -> void:
	_generate_geometry()
	_assign_palette()


func _generate_geometry() -> void:
	_clear_geometry()

	if not params:
		params = MapParams.new()

	set_params(params)

	noise_tex.noise = FastNoiseLite.new()
	set_noise(noise_tex.noise)

	ground_mesh.mesh = generate_ground_mesh(use_heightmap)
	ground_mesh.mesh.surface_set_material(0, ground_mat.duplicate())
	ground_collision.shape = ground_mesh.mesh.create_trimesh_shape()

	if use_heightmap:
		wall_mesh.mesh = generate_wall_mesh()
		wall_mesh.mesh.surface_set_material(0, stone_mat.duplicate())
		wall_collision.shape = wall_mesh.mesh.create_trimesh_shape()

	flower_multimesh.multimesh = generate_flower_multimesh(flower_mesh)
	flower_multimesh.multimesh.mesh.surface_set_material(0, flower_mat.duplicate())

	tree_multimesh.multimesh = generate_tree_multimesh(tree_mesh)
	tree_multimesh.multimesh.mesh.surface_set_material(0, leaves_mat.duplicate())
	tree_multimesh.multimesh.mesh.surface_set_material(1, wood_mat.duplicate())


func _clear_geometry() -> void:
	clear_geometry()
	ground_mesh.mesh = null
	ground_collision.shape = null
	wall_mesh.mesh = null
	wall_collision.shape = null
	flower_multimesh.multimesh = null
	tree_multimesh.multimesh = null


func _assign_palette() -> void:
	if not palette:
		palette = ColorPaletteGenerator.new()

	palette.randomize()

	ground_mesh.mesh.surface_get_material(0).set_shader_parameter(
		"horizontal_color", palette.stone_color
	)
	ground_mesh.mesh.surface_get_material(0).set_shader_parameter(
		"vertical_color", palette.grass_color
	)

	if wall_mesh.mesh:
		wall_mesh.mesh.surface_get_material(0).set_shader_parameter("color", palette.stone_color)

	tree_mesh.surface_get_material(0).set_shader_parameter("color", palette.leaves_color)
	tree_mesh.surface_get_material(1).set_shader_parameter("color", palette.wood_color)

	flower_mesh.surface_get_material(0).set_shader_parameter("color1", palette.flower_colors[0])
	flower_mesh.surface_get_material(0).set_shader_parameter("color2", palette.flower_colors[1])
	flower_mesh.surface_get_material(0).set_shader_parameter("color3", palette.flower_colors[2])
