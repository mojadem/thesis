@tool
extends Node3D

@onready var map_origin: Node3D = %MapOrigin
@onready var collision_shape: CollisionShape3D = %CollisionShape3D
@onready var mountain_mesh: MeshInstance3D = %MountainMesh
@onready var wall_mesh: MeshInstance3D = %WallMesh

@export var params: MapParams:
	set(new_params):
		if not is_node_ready():
			await ready

		params = new_params
		if not params:
			return

		update_mesh()
		params.changed.connect(update_mesh)

var map: Map


func _ready() -> void:
	params = MapParams.new()


func update_mesh() -> void:
	map = Map.create(params)

	generate_mountain_mesh()
	generate_wall_mesh()

	map_origin.position = Vector3(-params.size / 2, 0, -params.size / 2)


func generate_mountain_mesh() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	for v in map.get_mesh_vertices():
		st.add_vertex(v)

	st.generate_normals()

	var mesh := st.commit()
	var shape := mesh.create_trimesh_shape()

	mountain_mesh.mesh = mesh
	collision_shape.shape = shape


func generate_wall_mesh() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	for v in map.get_wall_mesh_vertices():
		st.add_vertex(v)

	st.generate_normals()

	var mesh := st.commit()

	wall_mesh.mesh = mesh
