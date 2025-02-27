@tool
extends MeshInstance3D

@onready var collision_shape: CollisionShape3D = $StaticBody3D/CollisionShape3D
@onready var sphere: MeshInstance3D = $MeshInstance3D

@export var params: MapParams = null:
	set(new_params):
		params = new_params
		if not params:
			return

		update_mesh()
		params.changed.connect(update_mesh)

var map: Map


func update_mesh() -> void:
	map = Map.create(params)

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	for v in map.get_mesh_vertices():
		st.add_vertex(v)

	st.generate_normals()

	mesh = st.commit()

	var shape := mesh.create_trimesh_shape()
	collision_shape.shape = shape


func _process(_delta: float) -> void:
	sphere.position.y = map.get_height(Vector2(sphere.position.x, sphere.position.z))
