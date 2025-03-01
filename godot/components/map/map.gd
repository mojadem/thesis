@tool
extends Node3D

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
		params.changed.connect(regenerate)

const ground_material: ShaderMaterial = preload("res://materials/ground.tres")
const wall_material: ShaderMaterial = preload("res://materials/wall.tres")

var map: Map


func _ready() -> void:
	params = MapParams.new()


func regenerate() -> void:
	print("regen")
	map = Map.create(params)

	map_origin.position = Vector3(-params.size / 2, 0, -params.size / 2)

	generate_ground_mesh()
	generate_wall_mesh()
	generate_flowers()

	var flower


func generate_ground_mesh() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	for v in map.get_mesh_vertices():
		st.add_vertex(v)

	st.generate_normals()

	var mesh := st.commit()
	mesh.surface_set_material(0, ground_material)
	ground_mesh.mesh = mesh

	var shape := mesh.create_trimesh_shape()
	collision_shape.shape = shape


func generate_wall_mesh() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	for v in map.get_wall_mesh_vertices():
		st.add_vertex(v)

	st.generate_normals()

	var mesh := st.commit()
	mesh.surface_set_material(0, wall_material)
	wall_mesh.mesh = mesh


func generate_flowers() -> void:
	print("flower")
	var mesh := flower_mesh.mesh
	var multimesh := map.populate_ground(mesh, 10000, basis)
	flower_multimesh.multimesh = multimesh
