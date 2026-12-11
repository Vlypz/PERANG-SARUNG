extends CharacterBody3D
class_name RideableVehicle

signal driver_changed(driver: PlayerActor)

@export var vehicle_name: String = "Motor Nusantara"
@export var top_speed: float = 15.0
@export var acceleration: float = 13.0
@export var braking: float = 18.0

var driver: PlayerActor
var _speed: float = 0.0
var _seat_offset := Vector3(0.0, 0.95, 0.0)


func _ready() -> void:
	add_to_group("vehicles")
	floor_snap_length = 0.2
	_build_vehicle()


func _build_vehicle() -> void:
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.25, 0.8, 2.2)
	collision.shape = shape
	collision.position.y = 0.65
	add_child(collision)

	_add_box("Vehicle frame", Vector3(1.0, 0.48, 2.0), Vector3(0, 0.72, 0), Color(0.18, 0.25, 0.3))
	_add_box("Front cover", Vector3(0.92, 0.55, 0.72), Vector3(0, 1.0, -0.58), Color(0.82, 0.25, 0.13))
	_add_box("Seat", Vector3(0.65, 0.18, 0.82), Vector3(0, 1.08, 0.26), Color(0.08, 0.08, 0.08))
	_add_box("Handle", Vector3(1.18, 0.08, 0.12), Vector3(0, 1.35, -0.82), Color(0.12, 0.13, 0.14))
	_add_wheel(Vector3(0, 0.42, -0.85))
	_add_wheel(Vector3(0, 0.42, 0.88))
	var sign := Label3D.new()
	sign.text = "KENDARAAN"
	sign.position = Vector3(0, 1.8, 0)
	sign.font_size = 28
	sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(sign)


func _add_box(label: String, size: Vector3, at: Vector3, color: Color) -> void:
	var mesh_node := MeshInstance3D.new()
	mesh_node.name = label
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_node.mesh = mesh
	mesh_node.position = at
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.6
	mesh_node.material_override = material
	add_child(mesh_node)


func _add_wheel(at: Vector3) -> void:
	var wheel := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.34
	mesh.bottom_radius = 0.34
	mesh.height = 0.2
	wheel.mesh = mesh
	wheel.rotation_degrees.z = 90.0
	wheel.position = at
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.06, 0.065, 0.07)
	wheel.material_override = material
	add_child(wheel)


func interact(actor: PlayerActor) -> bool:
	if actor == null:
		return false
	if driver == actor:
		_exit_vehicle()
		return true
	if driver != null or actor.vehicle_mode:
		return false
	if actor.life_state != PlayerActor.LifeState.ALIVE:
		return false
	if global_position.distance_to(actor.global_position) > 4.2:
		return false
	driver = actor
	_speed = 0.0
	actor.set_vehicle_mode(true, self)
	actor.global_position = global_position + _seat_offset
	driver_changed.emit(driver)
	return true


func _exit_vehicle() -> void:
	if not is_instance_valid(driver):
		driver = null
		return
	var old_driver := driver
	driver = null
	_speed = 0.0
	old_driver.global_position = global_position + global_basis.x * 1.8 + Vector3.UP * 0.15
	old_driver.set_vehicle_mode(false)
	driver_changed.emit(null)


func _physics_process(delta: float) -> void:
	if not is_instance_valid(driver):
		velocity.x = move_toward(velocity.x, 0.0, braking * delta)
		velocity.z = move_toward(velocity.z, 0.0, braking * delta)
		_apply_gravity(delta)
		move_and_slide()
		return

	if driver.life_state != PlayerActor.LifeState.ALIVE:
		_exit_vehicle()
		return

	var input := driver.mobile_input
	if input.length_squared() < 0.01:
		input.x = float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A))
		input.y = float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W))
	var direction := Vector3(input.x, 0.0, -input.y).rotated(Vector3.UP, driver.camera_yaw)
	direction = direction.limit_length(1.0)
	var target_speed := top_speed if direction.length_squared() > 0.01 else 0.0
	_speed = move_toward(_speed, target_speed, (acceleration if target_speed > _speed else braking) * delta)
	if direction.length_squared() > 0.01:
		var desired := atan2(-direction.x, -direction.z)
		rotation.y = lerp_angle(rotation.y, desired, minf(1.0, delta * 6.0))
	var forward := -global_basis.z
	velocity.x = forward.x * _speed
	velocity.z = forward.z * _speed
	_apply_gravity(delta)
	move_and_slide()
	if is_instance_valid(driver):
		driver.global_position = global_position + _seat_offset


func _apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= 24.0 * delta
	else:
		velocity.y = 0.0
