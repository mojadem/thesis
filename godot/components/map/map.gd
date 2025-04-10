@tool
extends Map

@export_tool_button("Regenerate", "Callable") var regenerate_action = regenerate

@export var params: MapParams
@export var noise_tex: NoiseTexture2D
@export var do_assign_heightmap: bool = true
@export var flower_mesh: Mesh
@export var tree_mesh: Mesh
@export var ground_material: ShaderMaterial
@export var wall_material: ShaderMaterial

@onready var map_origin: Node3D = $MapOrigin
@onready var collision_shape: CollisionShape3D = %CollisionShape3D
@onready var ground_mesh: MeshInstance3D = %GroundMesh
@onready var wall_mesh: MeshInstance3D = %WallMesh
@onready var flower_multimesh: MultiMeshInstance3D = %FlowerMultiMesh
@onready var tree_multimesh: MultiMeshInstance3D = %TreeMultiMesh


func _ready() -> void:
	if not params:
		print("ERROR: no params in map.gd")
	else:
		regenerate()


func regenerate() -> void:
	if not params:
		params = MapParams.new()

	_clear_geometry()
	update_params(params)
	regenerate_triangulation()

	if noise_tex and noise_tex.noise:
		set_noise(noise_tex.noise)

	if do_assign_heightmap:
		assign_heightmap()
		wall_mesh.mesh = generate_wall_mesh()
		wall_mesh.mesh.surface_set_material(0, wall_material)

	map_origin.position = get_map_origin()

	ground_mesh.mesh = generate_ground_mesh()
	ground_mesh.mesh.surface_set_material(0, ground_material)
	collision_shape.shape = ground_mesh.mesh.create_trimesh_shape()

	var flower_count := int(params.size) * int(params.flower_density)
	flower_multimesh.multimesh = populate_ground(flower_mesh, basis, flower_count)

	var tree_count := int(params.size) * int(params.tree_density)
	tree_multimesh.multimesh = populate_ground(tree_mesh, basis, tree_count)


func _clear_geometry() -> void:
	ground_mesh.mesh = null
	wall_mesh.mesh = null
	flower_multimesh.multimesh = null
	tree_multimesh.multimesh = null
	collision_shape.shape = null
