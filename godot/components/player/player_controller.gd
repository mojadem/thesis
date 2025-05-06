extends CharacterBody3D
class_name Player

const SPEED = 5.0
const JUMP_VELOCITY = 4.5

@export var controller_sensitivity := 10.0
@export var mouse_sensitivity := 0.1

@onready var head: Node3D = $Head

const MAX_PITCH := 90
const MIN_PITCH := -90


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_handle_mouse_look(event)

	if event.is_action_pressed("debug_tp"):
		var space_state = get_world_3d().direct_space_state
		var cam = $Head/Camera3D
		var center = get_viewport().get_visible_rect().size / 2

		var origin = cam.project_ray_origin(center)
		var end = origin + cam.project_ray_normal(center) * 1500
		var query = PhysicsRayQueryParameters3D.create(origin, end)
		query.collide_with_areas = true

		var result := space_state.intersect_ray(query)
		var new_pos = result.get("position")
		if new_pos:
			position = new_pos


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	_handle_move()
	_handle_controller_look()

	move_and_slide()


func _handle_move() -> void:
	var input_dir := Input.get_vector("move_left", "move_right", "move_forwards", "move_backwards")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)


func _handle_mouse_look(event: InputEventMouseMotion) -> void:
	var yaw := -event.relative.x * mouse_sensitivity
	var pitch := -event.relative.y * mouse_sensitivity
	_handle_look(yaw, pitch)


func _handle_controller_look() -> void:
	var look_dir := Input.get_vector("look_left", "look_right", "look_up", "look_down")
	var yaw := -look_dir.x * controller_sensitivity
	var pitch := -look_dir.y * controller_sensitivity
	_handle_look(yaw, pitch)


func _handle_look(yaw: float, pitch: float) -> void:
	rotation_degrees.y += yaw
	head.rotation_degrees.x += pitch
	head.rotation_degrees.x = clamp(head.rotation_degrees.x, MIN_PITCH, MAX_PITCH)


func player_look_at(position: Vector3) -> void:
	look_at(Vector3(position.x, self.position.y, position.x))
