@tool
extends Node3D

@onready var map_origin: Node3D = %MapOrigin
@onready var collision_shape: CollisionShape3D = %CollisionShape3D
@onready var mesh_instance: MeshInstance3D = %MeshInstance3D

@export var params: MapParams:
	set(new_params):
		if not is_node_ready():
			await ready

		params = new_params
		if not params:
			return

		map_origin.position = Vector3(-params.size / 2, 0, -params.size / 2)

		update_mesh()
		params.changed.connect(update_mesh)

var map: Map


func _ready() -> void:
	params = MapParams.new()


func update_mesh() -> void:
	map = Map.create(params)

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	for v in map.get_mesh_vertices():
		st.add_vertex(v)

	st.generate_normals()

	var mesh := st.commit()
	var shape := mesh.create_trimesh_shape()

	mesh_instance.mesh = mesh
	collision_shape.shape = shape
