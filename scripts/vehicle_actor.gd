extends CharacterBody3D
class_name RideableVehicle

signal driver_changed(driver: PlayerActor)

const WORLD_ASSETS := preload("res://scripts/world_asset_library.gd")

@export var vehicle_name: String = "Motor Nusantara"
@export var top_speed: float = 15.0
@export var acceleration: float = 13.0
@export var braking: float = 18.0

var driver: PlayerActor
var _speed: float = 0.0
var _seat_offset := Vector3(0.0, 0.95, 0.0)
var _visual_root: Node3D
var _handlebar: Node3D
var _wheel_nodes: Array[Node3D] = []
var _metal_material: StandardMaterial3D
var _frame_material: StandardMaterial3D
var _paint_material: StandardMaterial3D
var _dark_paint_material: StandardMaterial3D
var _rubber_material: StandardMaterial3D


func _ready() -> void:
	add_to_group("vehicles")
	floor_snap_length = 0.2
	_build_vehicle()


func _make_material(color: Color, roughness_value: float, metallic_value: float = 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness_value
	material.metallic = metallic_value
	return material


func _build_vehicle() -> void:
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.45, 1.2, 2.65)
	collision.shape = shape
	collision.position.y = 0.78
	add_child(collision)

	_visual_root = Node3D.new()
	_visual_root.name = "MotorcycleVisual"
	add_child(_visual_root)

	_metal_material = WORLD_ASSETS.make_pbr_material("metal", 1.25)
	if _metal_material == null:
		_metal_material = _make_material(Color(0.44, 0.49, 0.53), 0.3, 0.82)
	_frame_material = _make_material(Color(0.075, 0.09, 0.105), 0.42, 0.74)
	_paint_material = _make_material(Color(0.72, 0.085, 0.045), 0.23, 0.38)
	_dark_paint_material = _make_material(Color(0.055, 0.075, 0.09), 0.25, 0.42)
	_rubber_material = _make_material(Color(0.022, 0.026, 0.03), 0.94, 0.0)

	# Wheels sit on independent pivots, so tyres, brake discs and spokes rotate together.
	_add_wheel(Vector3(0.0, 0.37, -0.96), "FrontWheel")
	_add_wheel(Vector3(0.0, 0.37, 1.02), "RearWheel")

	# Main chassis and rear swingarm.
	_add_rod(_visual_root, "MainFrameLeft", Vector3(-0.27, 0.76, 0.62), Vector3(-0.22, 1.13, -0.48), 0.065, _frame_material)
	_add_rod(_visual_root, "MainFrameRight", Vector3(0.27, 0.76, 0.62), Vector3(0.22, 1.13, -0.48), 0.065, _frame_material)
	_add_rod(_visual_root, "LowerFrameLeft", Vector3(-0.28, 0.72, 0.6), Vector3(-0.2, 0.54, -0.34), 0.055, _metal_material)
	_add_rod(_visual_root, "LowerFrameRight", Vector3(0.28, 0.72, 0.6), Vector3(0.2, 0.54, -0.34), 0.055, _metal_material)
	_add_rod(_visual_root, "SwingarmLeft", Vector3(-0.24, 0.57, 0.48), Vector3(-0.12, 0.37, 1.02), 0.075, _frame_material)
	_add_rod(_visual_root, "SwingarmRight", Vector3(0.24, 0.57, 0.48), Vector3(0.12, 0.37, 1.02), 0.075, _frame_material)

	# Engine block with cooling fins, crankcase and exhaust system.
	_add_ellipsoid(_visual_root, "EngineBlock", Vector3(0.0, 0.79, 0.05), Vector3(0.34, 0.34, 0.43), Color(0.22, 0.25, 0.27), _metal_material)
	_add_ellipsoid(_visual_root, "Crankcase", Vector3(0.0, 0.61, 0.19), Vector3(0.32, 0.2, 0.3), Color(0.34, 0.36, 0.37), _metal_material)
	for fin in range(6):
		var fin_y := 0.82 + float(fin) * 0.07
		_add_rod(_visual_root, "EngineCoolingFin%d" % fin, Vector3(-0.31, fin_y, -0.08), Vector3(0.31, fin_y, -0.08), 0.022, _frame_material)
	_add_rod(_visual_root, "ExhaustHeader", Vector3(0.22, 0.73, -0.22), Vector3(0.38, 0.48, 0.72), 0.07, _metal_material)
	_add_ellipsoid(_visual_root, "ExhaustSilencer", Vector3(0.47, 0.53, 0.74), Vector3(0.12, 0.13, 0.43), Color(0.45, 0.48, 0.51), _metal_material)
	_add_ellipsoid(_visual_root, "ExhaustTip", Vector3(0.47, 0.53, 1.12), Vector3(0.13, 0.13, 0.08), Color(0.16, 0.18, 0.2), _frame_material)

	# Sculpted tank, side fairings, seat and rear tail.
	_add_ellipsoid(_visual_root, "FuelTank", Vector3(0.0, 1.34, -0.13), Vector3(0.37, 0.29, 0.57), Color(0.72, 0.085, 0.045), _paint_material)
	_add_ellipsoid(_visual_root, "LeftSideFairing", Vector3(-0.31, 0.98, -0.39), Vector3(0.18, 0.3, 0.48), Color(0.66, 0.065, 0.035), _paint_material)
	_add_ellipsoid(_visual_root, "RightSideFairing", Vector3(0.31, 0.98, -0.39), Vector3(0.18, 0.3, 0.48), Color(0.66, 0.065, 0.035), _paint_material)
	_add_ellipsoid(_visual_root, "FrontCowl", Vector3(0.0, 1.19, -0.88), Vector3(0.39, 0.37, 0.29), Color(0.055, 0.075, 0.09), _dark_paint_material)
	_add_ellipsoid(_visual_root, "RearTail", Vector3(0.0, 1.12, 0.77), Vector3(0.34, 0.22, 0.42), Color(0.72, 0.085, 0.045), _paint_material)
	_add_ellipsoid(_visual_root, "RiderSeat", Vector3(0.0, 1.12, 0.38), Vector3(0.3, 0.13, 0.62), Color(0.035, 0.04, 0.045), _dark_paint_material)
	_add_ellipsoid(_visual_root, "FrontMudguard", Vector3(0.0, 0.72, -1.02), Vector3(0.34, 0.09, 0.42), Color(0.66, 0.07, 0.04), _paint_material)
	_add_ellipsoid(_visual_root, "RearMudguard", Vector3(0.0, 0.69, 1.03), Vector3(0.31, 0.07, 0.36), Color(0.07, 0.085, 0.095), _dark_paint_material)

	# Front telescopic forks and rear shock absorbers.
	for side in [-1.0, 1.0]:
		var x: float = side * 0.22
		_add_rod(_visual_root, "FrontFork%d" % int(side), Vector3(x, 1.22, -0.78), Vector3(x * 0.9, 0.39, -0.95), 0.055, _metal_material)
		_add_rod(_visual_root, "ForkLower%d" % int(side), Vector3(x, 0.82, -0.88), Vector3(x * 0.9, 0.39, -0.95), 0.075, _frame_material)
		_add_rod(_visual_root, "RearShock%d" % int(side), Vector3(side * 0.2, 0.98, 0.48), Vector3(side * 0.13, 0.48, 0.93), 0.045, _metal_material)
		_add_rod(_visual_root, "FootPeg%d" % int(side), Vector3(side * 0.28, 0.53, 0.32), Vector3(side * 0.54, 0.53, 0.32), 0.045, _frame_material)

	# Fuel cap, tank stripe, brake levers and compact rear indicators.
	_add_ellipsoid(_visual_root, "FuelCap", Vector3(0.0, 1.625, -0.15), Vector3(0.11, 0.025, 0.13), Color(0.64, 0.68, 0.7), _metal_material)
	_add_rod(_visual_root, "TankPinstripe", Vector3(0.0, 1.59, -0.49), Vector3(0.0, 1.59, 0.19), 0.012, _metal_material)
	_add_ellipsoid(_visual_root, "TailLamp", Vector3(0.0, 1.14, 1.16), Vector3(0.16, 0.07, 0.045), Color(1.0, 0.07, 0.045), _make_emissive(Color(1.0, 0.035, 0.025)))
	var headlamp := _add_ellipsoid(_visual_root, "HeadLamp", Vector3(0.0, 1.23, -1.13), Vector3(0.2, 0.18, 0.065), Color(1.0, 0.88, 0.58), _make_emissive(Color(1.0, 0.76, 0.38)))
	headlamp.rotation.x = -0.12
	for side in [-1.0, 1.0]:
		_add_ellipsoid(_visual_root, "FrontIndicator%d" % int(side), Vector3(side * 0.42, 1.02, -0.94), Vector3(0.075, 0.055, 0.07), Color(1.0, 0.54, 0.12), _make_emissive(Color(1.0, 0.42, 0.06)))
		_add_ellipsoid(_visual_root, "RearIndicator%d" % int(side), Vector3(side * 0.3, 0.99, 1.08), Vector3(0.055, 0.045, 0.055), Color(1.0, 0.5, 0.1), _make_emissive(Color(1.0, 0.36, 0.03)))

	# Steering assembly, grips, levers and rear-view mirrors.
	_handlebar = Node3D.new()
	_handlebar.name = "SteeringAssembly"
	_handlebar.position = Vector3(0.0, 1.37, -0.78)
	_visual_root.add_child(_handlebar)
	_add_rod(_handlebar, "Handlebar", Vector3(-0.58, 0.0, 0.0), Vector3(0.58, 0.0, 0.0), 0.035, _frame_material)
	for side in [-1.0, 1.0]:
		_add_ellipsoid(_handlebar, "Grip%d" % int(side), Vector3(side * 0.53, 0.0, 0.0), Vector3(0.12, 0.055, 0.07), Color(0.025, 0.03, 0.035), _rubber_material)
		_add_rod(_handlebar, "MirrorStem%d" % int(side), Vector3(side * 0.39, 0.04, 0.0), Vector3(side * 0.43, 0.39, -0.18), 0.018, _metal_material)
		_add_ellipsoid(_handlebar, "Mirror%d" % int(side), Vector3(side * 0.43, 0.43, -0.2), Vector3(0.13, 0.09, 0.045), Color(0.18, 0.24, 0.28), _metal_material)
		_add_rod(_handlebar, "BrakeLever%d" % int(side), Vector3(side * 0.38, -0.015, -0.01), Vector3(side * 0.68, -0.025, -0.05), 0.012, _metal_material)

	var badge := Label3D.new()
	badge.text = "NUSANTARA"
	badge.position = Vector3(0.0, 1.84, 0.2)
	badge.font_size = 18
	badge.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_visual_root.add_child(badge)


func _make_emissive(color: Color) -> StandardMaterial3D:
	var material := _make_material(color, 0.24, 0.12)
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = 1.2
	return material


func _add_ellipsoid(
	parent: Node3D,
	label: String,
	at: Vector3,
	shape_scale: Vector3,
	color: Color,
	material: Material = null
) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = label
	var mesh := SphereMesh.new()
	mesh.radial_segments = 32
	mesh.rings = 20
	node.mesh = mesh
	node.position = at
	node.scale = shape_scale
	node.material_override = material if material != null else _make_material(color, 0.52)
	parent.add_child(node)
	return node


func _add_rod(
	parent: Node3D,
	label: String,
	start: Vector3,
	finish: Vector3,
	radius: float,
	material: Material
) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = label
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.radial_segments = 16
	mesh.height = maxf(0.01, start.distance_to(finish))
	node.mesh = mesh
	node.position = (start + finish) * 0.5
	node.quaternion = Quaternion(Vector3.UP, (finish - start).normalized())
	node.material_override = material
	parent.add_child(node)
	return node


func _add_wheel(at: Vector3, wheel_name: String) -> void:
	var pivot := Node3D.new()
	pivot.name = wheel_name
	pivot.position = at
	_visual_root.add_child(pivot)
	_wheel_nodes.append(pivot)

	var tyre := MeshInstance3D.new()
	tyre.name = "RubberTyre"
	var tyre_mesh := TorusMesh.new()
	tyre_mesh.inner_radius = 0.245
	tyre_mesh.outer_radius = 0.34
	tyre_mesh.rings = 32
	tyre_mesh.ring_segments = 16
	tyre.mesh = tyre_mesh
	tyre.rotation.y = PI * 0.5
	tyre.material_override = _rubber_material
	pivot.add_child(tyre)

	var rim := MeshInstance3D.new()
	rim.name = "AlloyRim"
	var rim_mesh := TorusMesh.new()
	rim_mesh.inner_radius = 0.185
	rim_mesh.outer_radius = 0.225
	rim_mesh.rings = 32
	rim_mesh.ring_segments = 12
	rim.mesh = rim_mesh
	rim.rotation.y = PI * 0.5
	rim.material_override = _metal_material
	pivot.add_child(rim)

	for side in [-0.105, 0.105]:
		var disc := MeshInstance3D.new()
		disc.name = "BrakeDisc"
		var disc_mesh := TorusMesh.new()
		disc_mesh.inner_radius = 0.13
		disc_mesh.outer_radius = 0.19
		disc_mesh.rings = 24
		disc_mesh.ring_segments = 8
		disc.mesh = disc_mesh
		disc.position.x = side
		disc.rotation.y = PI * 0.5
		disc.material_override = _metal_material
		pivot.add_child(disc)

		for spoke in range(8):
			var angle := TAU * float(spoke) / 8.0
			var outer := Vector3(side, cos(angle) * 0.19, sin(angle) * 0.19)
			var inner := Vector3(side, cos(angle) * 0.055, sin(angle) * 0.055)
			_add_rod(pivot, "RimSpoke", inner, outer, 0.012, _metal_material)

	_add_rod(pivot, "WheelAxle", Vector3(-0.14, 0.0, 0.0), Vector3(0.14, 0.0, 0.0), 0.055, _metal_material)


func _add_box(label: String, size: Vector3, at: Vector3, color: Color) -> void:
	_add_local_box(_visual_root, label, size, at, color)


func _add_local_box(parent: Node3D, label: String, size: Vector3, at: Vector3, color: Color) -> void:
	var mesh_node := MeshInstance3D.new()
	mesh_node.name = label
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_node.mesh = mesh
	mesh_node.position = at
	mesh_node.material_override = _make_material(color, 0.42, 0.18)
	parent.add_child(mesh_node)


func _add_sphere(label: String, at: Vector3, radius: float, color: Color, emissive: bool = false) -> void:
	var material := _make_emissive(color) if emissive else _make_material(color, 0.35)
	_add_ellipsoid(_visual_root, label, at, Vector3.ONE * radius, color, material)


func _add_cylinder(label: String, at: Vector3, radius: float, height: float, color: Color, rotation_value: Vector3 = Vector3.ZERO) -> void:
	var node := MeshInstance3D.new()
	node.name = label
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 24
	node.mesh = mesh
	node.position = at
	node.rotation_degrees = rotation_value
	node.material_override = _make_material(color, 0.34, 0.66)
	_visual_root.add_child(node)


func _add_detail_stripe(label: String, at: Vector3, size: Vector3, color: Color) -> void:
	_add_box(label, size, at, color)


func _update_vehicle_visual(delta: float, steering: float = 0.0) -> void:
	if is_instance_valid(_visual_root):
		var speed_ratio := clampf(_speed / maxf(1.0, top_speed), 0.0, 1.0)
		var lean := -steering * speed_ratio * 0.13
		_visual_root.rotation.z = lerpf(_visual_root.rotation.z, lean, minf(1.0, delta * 4.8))
	if is_instance_valid(_handlebar):
		_handlebar.rotation.y = lerpf(_handlebar.rotation.y, steering * 0.32, minf(1.0, delta * 6.5))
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
	# Keep the same screen-space Y convention as the on-foot controller.
	var direction := Vector3(input.x, 0.0, input.y).rotated(Vector3.UP, driver.camera_yaw)
	direction = direction.limit_length(1.0)
	_update_vehicle_visual(delta, input.x)
	var target_speed := top_speed * direction.length()
	_speed = move_toward(_speed, target_speed, (acceleration if target_speed > _speed else braking) * delta)
	if direction.length_squared() > 0.01:
		var desired := atan2(-direction.x, -direction.z)
		rotation.y = lerp_angle(rotation.y, desired, minf(1.0, delta * 5.2))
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
