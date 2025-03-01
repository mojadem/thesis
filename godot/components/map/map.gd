@tool
extends Map

@onready var map_origin: Node3D = %MapOrigin
@onready var collision_shape: CollisionShape3D = %CollisionShape3D
@onready var ground_mesh: MeshInstance3D = %GroundMesh
@onready var wall_mesh: MeshInstance3D = %WallMesh
@onready var flower_multimesh: MultiMeshInstance3D = %MultiMeshInstance3D
# TODO: this can be just a res
@onready var flower_mesh: MeshInstance3D = %FlowerMesh

@export var params: MapParams:
	set(new_params):
		if not is_node_ready():
			await ready

		params = new_params
		if not params:
			return

		regenerate()

		if not params.changed.is_connected(regenerate):
			params.changed.connect(regenerate)

const ground_material: ShaderMaterial = preload("res://materials/ground.tres")
const wall_material: ShaderMaterial = preload("res://materials/wall.tres")


func _ready() -> void:
	params = MapParams.new()


func regenerate() -> void:
	regenerate_map(params)

	ground_mesh.mesh = generate_ground_mesh()
	wall_mesh.mesh = generate_wall_mesh()
	flower_multimesh.multimesh = populate_ground(flower_mesh.mesh, 10000)

	ground_mesh.mesh.surface_set_material(0, ground_material)
	wall_mesh.mesh.surface_set_material(0, wall_material)

	collision_shape.shape = ground_mesh.mesh.create_trimesh_shape()

	map_origin.position = Vector3(-params.size / 2, 0, -params.size / 2)
