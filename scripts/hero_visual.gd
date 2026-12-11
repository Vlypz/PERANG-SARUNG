extends Node3D
class_name HeroVisual

# Original, procedurally assembled low-poly hero blockout.
# These are replaceable starter models, not final high-detail character art.

func build(primary_color: Color, sarong_color: Color, accent_color: Color, hair_color: Color) -> void:
	_add_capsule("Torso", 0.29, 0.82, Vector3(0, 1.42, 0), primary_color)
	_add_box("Shoulder detail", Vector3(0.72, 0.13, 0.28), Vector3(0, 1.76, 0), accent_color)
	_add_sphere("Head", 0.235, Vector3(0, 2.08, 0), Color(0.72, 0.48, 0.32))
	_add_sphere("Hair", 0.245, Vector3(0, 2.22, 0.025), hair_color)
	_add_sphere("Eye L", 0.025, Vector3(-0.075, 2.105, -0.207), Color(0.06, 0.045, 0.035))
	_add_sphere("Eye R", 0.025, Vector3(0.075, 2.105, -0.207), Color(0.06, 0.045, 0.035))

	_add_capsule("Arm L", 0.105, 0.66, Vector3(-0.39, 1.34, 0), Color(0.72, 0.48, 0.32), Vector3(0, 0, -0.18))
	_add_capsule("Arm R", 0.105, 0.66, Vector3(0.39, 1.34, 0), Color(0.72, 0.48, 0.32), Vector3(0, 0, 0.18))
	_add_capsule("Leg L", 0.125, 0.78, Vector3(-0.15, 0.48, 0), Color(0.12, 0.15, 0.2))
	_add_capsule("Leg R", 0.125, 0.78, Vector3(0.15, 0.48, 0), Color(0.12, 0.15, 0.2))
	_add_box("Shoe L", Vector3(0.25, 0.13, 0.38), Vector3(-0.15, 0.09, -0.055), Color(0.08, 0.075, 0.07))
	_add_box("Shoe R", Vector3(0.25, 0.13, 0.38), Vector3(0.15, 0.09, -0.055), Color(0.08, 0.075, 0.07))

	var cloth := CylinderMesh.new()
	cloth.top_radius = 0.27
	cloth.bottom_radius = 0.37
	cloth.height = 0.48
	cloth.radial_segments = 12
	_add_mesh("Sarong wrap", cloth, Vector3(0, 0.98, 0), sarong_color)

	var sash := CylinderMesh.new()
	sash.top_radius = 0.285
	sash.bottom_radius = 0.285
	sash.height = 0.075
	sash.radial_segments = 12
	_add_mesh("Waist sash", sash, Vector3(0, 1.19, 0), accent_color)

	_add_box("Wrist band L", Vector3(0.16, 0.09, 0.16), Vector3(-0.48, 1.03, 0), accent_color)
	_add_box("Wrist band R", Vector3(0.16, 0.09, 0.16), Vector3(0.48, 1.03, 0), accent_color)


func _material(color: Color) -> StandardMaterial3D:
	var result := StandardMaterial3D.new()
	result.albedo_color = color
	result.roughness = 0.82
	return result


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
