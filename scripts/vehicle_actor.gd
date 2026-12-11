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
var _visual_root: Node3D
var _handlebar: Node3D
var _wheel_nodes: Array[MeshInstance3D] = []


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

	_visual_root = Node3D.new()
	_visual_root.name = "MotorcycleVisual"
	add_child(_visual_root)
	_add_box("Vehicle frame", Vector3(1.0, 0.48, 2.0), Vector3(0, 0.72, 0), Color(0.12, 0.17, 0.2))
	_add_box("Front cover", Vector3(0.92, 0.55, 0.72), Vector3(0, 1.0, -0.58), Color(0.82, 0.25, 0.13))
	_add_box("Fuel tank", Vector3(0.76, 0.34, 0.58), Vector3(0, 1.17, -0.06), Color(0.91, 0.39, 0.15))
	_add_box("Side fairing L", Vector3(0.12, 0.34, 0.88), Vector3(-0.48, 0.68, 0.05), Color(0.72, 0.2, 0.12))
	_add_box("Side fairing R", Vector3(0.12, 0.34, 0.88), Vector3(0.48, 0.68, 0.05), Color(0.72, 0.2, 0.12))
	_add_box("Seat", Vector3(0.65, 0.18, 0.82), Vector3(0, 1.08, 0.26), Color(0.055, 0.06, 0.065))
	_add_box("Rear cowl", Vector3(0.72, 0.3, 0.54), Vector3(0, 0.97, 0.78), Color(0.18, 0.25, 0.3))
	_add_box("Handlebar", Vector3(1.18, 0.08, 0.12), Vector3(0, 1.35, -0.82), Color(0.12, 0.13, 0.14))
	_add_box("Footrest L", Vector3(0.4, 0.09, 0.13), Vector3(-0.62, 0.49, 0.26), Color(0.12, 0.13, 0.14))
	_add_box("Footrest R", Vector3(0.4, 0.09, 0.13), Vector3(0.62, 0.49, 0.26), Color(0.12, 0.13, 0.14))
	_add_box("Front mudguard", Vector3(0.82, 0.12, 0.8), Vector3(0, 0.79, -0.87), Color(0.18, 0.23, 0.28))
	_add_box("Rear mudguard", Vector3(0.8, 0.11, 0.74), Vector3(0, 0.77, 0.85), Color(0.16, 0.2, 0.24))
	_add_wheel(Vector3(0, 0.42, -0.85))
	_add_wheel(Vector3(0, 0.42, 0.88))

	_handlebar = Node3D.new()
	_handlebar.name = "SteeringAssembly"
	_handlebar.position = Vector3(0.0, 1.36, -0.82)
	_visual_root.add_child(_handlebar)
	_add_local_box(_handlebar, "SteeringStem", Vector3(0.13, 0.4, 0.13), Vector3(0.0, -0.08, 0.0), Color(0.23, 0.25, 0.26))
	_add_local_box(_handlebar, "SteeringBar", Vector3(1.18, 0.075, 0.1), Vector3(0.0, 0.08, 0.0), Color(0.12, 0.13, 0.14))
	for side in [-1.0, 1.0]:
		_add_local_box(_handlebar, "Grip", Vector3(0.23, 0.12, 0.14), Vector3(side * 0.52, 0.08, 0.0), Color(0.045, 0.05, 0.055))
		_add_local_box(_handlebar, "MirrorArm", Vector3(0.055, 0.35, 0.055), Vector3(side * 0.42, 0.25, -0.12), Color(0.16, 0.18, 0.2))
		_add_local_box(_handlebar, "Mirror", Vector3(0.27, 0.18, 0.07), Vector3(side * 0.42, 0.43, -0.12), Color(0.22, 0.3, 0.34))

	_add_sphere("HeadLamp", Vector3(0.0, 1.13, -0.96), 0.23, Color(1.0, 0.86, 0.55), true)
	_add_sphere("TailLamp", Vector3(0.0, 1.02, 1.12), 0.13, Color(1.0, 0.12, 0.08), true)
	for side in [-1.0, 1.0]:
		_add_sphere("FrontIndicator", Vector3(side * 0.49, 0.93, -0.9), 0.075, Color(1.0, 0.62, 0.16), true)
		_add_sphere("RearIndicator", Vector3(side * 0.42, 0.91, 1.03), 0.065, Color(1.0, 0.56, 0.12), true)
	_add_cylinder("Exhaust", Vector3(-0.58, 0.55, 0.68), 0.09, 0.78, Color(0.28, 0.3, 0.32), Vector3(0, 0, 90))
	_add_cylinder("ExhaustTip", Vector3(-0.58, 0.55, 1.08), 0.105, 0.12, Color(0.56, 0.58, 0.6), Vector3(0, 0, 90))
	_add_detail_stripe("TankStripe", Vector3(0.06, 1.345, -0.08), Vector3(0.055, 0.02, 0.45), Color(0.98, 0.78, 0.35))
	var sign := Label3D.new()
	sign.text = "NUSANTARA"
	sign.position = Vector3(0, 1.78, 0.15)
	sign.font_size = 23
	sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_visual_root.add_child(sign)


func _add_box(label: String, size: Vector3, at: Vector3, color: Color) -> void:
	_add_local_box(_visual_root, label, size, at, color)


func _add_local_box(parent: Node3D, label: String, size: Vector3, at: Vector3, color: Color) -> void:
	var mesh_node := MeshInstance3D.new()
	mesh_node.name = label
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_node.mesh = mesh
	mesh_node.position = at
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.48
	mesh_node.material_override = material
	parent.add_child(mesh_node)


func _add_sphere(label: String, at: Vector3, radius: float, color: Color, emissive: bool = false) -> void:
	var node := MeshInstance3D.new()
	node.name = label
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	node.mesh = mesh
	node.position = at
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.28
	if emissive:
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = 1.15
	node.material_override = material
	_visual_root.add_child(node)


func _add_cylinder(label: String, at: Vector3, radius: float, height: float, color: Color, rotation_value: Vector3 = Vector3.ZERO) -> void:
	var node := MeshInstance3D.new()
	node.name = label
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	node.mesh = mesh
	node.position = at
	node.rotation_degrees = rotation_value
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = 0.48
	material.roughness = 0.42
	node.material_override = material
	_visual_root.add_child(node)


func _add_detail_stripe(label: String, at: Vector3, size: Vector3, color: Color) -> void:
	_add_box(label, size, at, color)


func _add_wheel(at: Vector3) -> void:
	var wheel := MeshInstance3D.new()
	wheel.name = "RubberTyre"
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.34
	mesh.bottom_radius = 0.34
	mesh.height = 0.2
	wheel.mesh = mesh
	wheel.rotation_degrees.z = 90.0
	wheel.position = at
	var rubber := StandardMaterial3D.new()
	rubber.albedo_color = Color(0.045, 0.05, 0.055)
	rubber.roughness = 0.96
	wheel.material_override = rubber
	_visual_root.add_child(wheel)
	_wheel_nodes.append(wheel)

	var rim := MeshInstance3D.new()
	rim.name = "AlloyRim"
	var rim_mesh := CylinderMesh.new()
	rim_mesh.top_radius = 0.205
	rim_mesh.bottom_radius = 0.205
	rim_mesh.height = 0.215
	rim.mesh = rim_mesh
	# Rim inherits the tyre's axle orientation.
	var alloy := StandardMaterial3D.new()
	alloy.albedo_color = Color(0.48, 0.53, 0.57)
	alloy.metallic = 0.72
	alloy.roughness = 0.3
	rim.material_override = alloy
	wheel.add_child(rim)

	var hub := MeshInstance3D.new()
	hub.name = "WheelHub"
	var hub_mesh := CylinderMesh.new()
	hub_mesh.top_radius = 0.085
	hub_mesh.bottom_radius = 0.085
	hub_mesh.height = 0.24
	hub.mesh = hub_mesh
	# Hub inherits the tyre's axle orientation.
	hub.material_override = alloy
	wheel.add_child(hub)


func _update_vehicle_visual(delta: float, steering: float = 0.0) -> void:
	if is_instance_valid(_visual_root):
		var lean := -steering * clampf(_speed / maxf(1.0, top_speed), 0.0, 1.0) * 0.095
		_visual_root.rotation.z = lerpf(_visual_root.rotation.z, lean, delta * 5.5)
	if is_instance_valid(_handlebar):
		_handlebar.rotation.y = lerpf(_handlebar.rotation.y, steering * 0.28, delta * 7.0)
	for wheel in _wheel_nodes:
		if is_instance_valid(wheel):
			wheel.rotate_object_local(Vector3.RIGHT, _speed * delta * 2.4)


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
		_speed = move_toward(_speed, 0.0, braking * delta)
		velocity.x = move_toward(velocity.x, 0.0, braking * delta)
		velocity.z = move_toward(velocity.z, 0.0, braking * delta)
		_apply_gravity(delta)
		move_and_slide()
		_update_vehicle_visual(delta)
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
	_update_vehicle_visual(delta, input.x)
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
