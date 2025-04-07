@tool
extends Map
class_name MapInstance

@export_tool_button("Regenerate", "Callable") var regenerate_action = regenerate

@export var params: MapParams
@export var noise: NoiseTexture2D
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
		print("ERROR: regenerate called with no params")
		return

	update_params(params)
	map_origin.position = get_map_origin()

	ground_mesh.mesh = generate_ground_mesh()
	wall_mesh.mesh = generate_wall_mesh()

	var flower_count := int(params.size) * int(params.flower_density)
	flower_multimesh.multimesh = populate_ground(flower_mesh, basis, flower_count)

	var tree_count := int(params.size) * int(params.tree_density)
	tree_multimesh.multimesh = populate_ground(tree_mesh, basis, tree_count)

	ground_mesh.mesh.surface_set_material(0, ground_material)
	wall_mesh.mesh.surface_set_material(0, wall_material)

	collision_shape.shape = ground_mesh.mesh.create_trimesh_shape()
