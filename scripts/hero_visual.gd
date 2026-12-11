extends Node3D
class_name HeroVisual

# Procedural original hero blockout. Distinct silhouettes, palette, cloth details,
# and accessories are generated without external copyrighted character assets.
func build(profile: Dictionary) -> void:
	var primary: Color = profile.get("primary", Color(0.2, 0.4, 0.7))
	var sarong: Color = profile.get("sarong", Color(0.8, 0.15, 0.15))
	var accent: Color = profile.get("accent", Color(0.95, 0.75, 0.25))
	var hair: Color = profile.get("hair", Color(0.08, 0.05, 0.035))
	var style_id: int = int(profile.get("style", 0))

	_add_capsule("Jacket", 0.31, 0.86, Vector3(0, 1.43, 0), primary)
	_add_box("Shoulder trim", Vector3(0.76, 0.15, 0.3), Vector3(0, 1.78, 0), accent)
	_add_sphere("Head", 0.24, Vector3(0, 2.1, 0), Color(0.72, 0.49, 0.34))
	_add_sphere("Hair", 0.252, Vector3(0, 2.24, 0.025), hair)
	_add_box("Hair fringe", Vector3(0.34, 0.09, 0.17), Vector3(0, 2.16, -0.12), hair)
	_add_sphere("Eye L", 0.025, Vector3(-0.078, 2.11, -0.212), Color(0.055, 0.04, 0.03))
	_add_sphere("Eye R", 0.025, Vector3(0.078, 2.11, -0.212), Color(0.055, 0.04, 0.03))
	_add_box("Face band", Vector3(0.27, 0.045, 0.035), Vector3(0, 2.0, -0.235), accent)

	_add_capsule("Arm L", 0.115, 0.68, Vector3(-0.405, 1.35, 0), Color(0.72, 0.49, 0.34), Vector3(0, 0, -0.16))
	_add_capsule("Arm R", 0.115, 0.68, Vector3(0.405, 1.35, 0), Color(0.72, 0.49, 0.34), Vector3(0, 0, 0.16))
	_add_capsule("Leg L", 0.13, 0.8, Vector3(-0.155, 0.48, 0), Color(0.12, 0.15, 0.2))
	_add_capsule("Leg R", 0.13, 0.8, Vector3(0.155, 0.48, 0), Color(0.12, 0.15, 0.2))
	_add_box("Shoe L", Vector3(0.26, 0.14, 0.4), Vector3(-0.155, 0.09, -0.055), Color(0.075, 0.07, 0.065))
	_add_box("Shoe R", Vector3(0.26, 0.14, 0.4), Vector3(0.155, 0.09, -0.055), Color(0.075, 0.07, 0.065))

	var cloth := CylinderMesh.new()
	cloth.top_radius = 0.27
	cloth.bottom_radius = 0.38
	cloth.height = 0.5
	cloth.radial_segments = 16
	_add_mesh("Sarong wrap", cloth, Vector3(0, 0.99, 0), sarong)

	var sash := CylinderMesh.new()
	sash.top_radius = 0.29
	sash.bottom_radius = 0.29
	sash.height = 0.08
	sash.radial_segments = 16
	_add_mesh("Waist sash", sash, Vector3(0, 1.2, 0), accent)

	for stripe in range(3):
		var stripe_mesh := BoxMesh.new()
		stripe_mesh.size = Vector3(0.57, 0.035, 0.035)
		_add_mesh("Sarong pattern %d" % stripe, stripe_mesh, Vector3(0, 0.89 + stripe * 0.09, -0.335), accent.darkened(0.15))

	_add_box("Wrist band L", Vector3(0.17, 0.1, 0.17), Vector3(-0.49, 1.04, 0), accent)
	_add_box("Wrist band R", Vector3(0.17, 0.1, 0.17), Vector3(0.49, 1.04, 0), accent)

	match posmod(style_id, 4):
		0:
			_add_box("Chest patch", Vector3(0.18, 0.18, 0.035), Vector3(0.13, 1.52, -0.29), accent)
		1:
			_add_capsule("Backpack strap", 0.055, 0.7, Vector3(0.19, 1.38, 0.18), accent, Vector3(0, 0, -0.2))
		2:
			_add_box("Headband", Vector3(0.42, 0.08, 0.28), Vector3(0, 2.18, 0), accent)
		3:
			_add_box("Shoulder scarf", Vector3(0.22, 0.5, 0.09), Vector3(-0.22, 1.47, -0.19), sarong.lightened(0.15))


func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.78
	return material


func _add_mesh(label: String, mesh_resource: Mesh, at: Vector3, color: Color) -> void:
	var instance := MeshInstance3D.new()
	instance.name = label
	instance.mesh = mesh_resource
	instance.position = at
	instance.material_override = _material(color)
	add_child(instance)


func _add_capsule(label: String, radius: float, height: float, at: Vector3, color: Color, tilt: Vector3 = Vector3.ZERO) -> void:
	var mesh_resource := CapsuleMesh.new()
	mesh_resource.radius = radius
	mesh_resource.height = height
	var instance := MeshInstance3D.new()
	instance.name = label
	instance.mesh = mesh_resource
	instance.position = at
	instance.rotation = tilt
	instance.material_override = _material(color)
	add_child(instance)


func _add_sphere(label: String, radius: float, at: Vector3, color: Color) -> void:
	var mesh_resource := SphereMesh.new()
	mesh_resource.radius = radius
	mesh_resource.height = radius * 2.0
	var instance := MeshInstance3D.new()
	instance.name = label
	instance.mesh = mesh_resource
	instance.position = at
	instance.material_override = _material(color)
	add_child(instance)


func _add_box(label: String, dimensions: Vector3, at: Vector3, color: Color) -> void:
	var mesh_resource := BoxMesh.new()
	mesh_resource.size = dimensions
	_add_mesh(label, mesh_resource, at, color)
