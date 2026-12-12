extends Node3D
class_name DoorInteractable

var is_open: bool = false
var _hinge: Node3D
var _tween: Tween


func _ready() -> void:
	add_to_group("interactable_doors")
	_hinge = Node3D.new()
	_hinge.name = "DoorHinge"
	_hinge.position = Vector3(-0.92, 0.0, 0.0)
	add_child(_hinge)

	var door_body := StaticBody3D.new()
	door_body.name = "DoorPhysics"
	door_body.position = Vector3(0.92, 1.32, 0.0)
	_hinge.add_child(door_body)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.84, 2.64, 0.14)
	collision.shape = shape
	door_body.add_child(collision)

	var panel := MeshInstance3D.new()
	panel.name = "SolidTimberDoor"
	var panel_mesh := BoxMesh.new()
	panel_mesh.size = Vector3(1.82, 2.62, 0.12)
	panel.mesh = panel_mesh
	panel.position = Vector3(0.92, 1.32, 0.0)
	panel.material_override = _make_material(Color(0.22, 0.105, 0.055), 0.78)
	_hinge.add_child(panel)

	var inset := MeshInstance3D.new()
	inset.name = "RaisedDoorPanel"
	var inset_mesh := BoxMesh.new()
	inset_mesh.size = Vector3(1.42, 1.92, 0.035)
	inset.mesh = inset_mesh
	inset.position = Vector3(0.92, 1.37, -0.078)
	inset.material_override = _make_material(Color(0.31, 0.16, 0.085), 0.72)
	_hinge.add_child(inset)

	var knob := MeshInstance3D.new()
	knob.name = "BrassHandle"
	var knob_mesh := SphereMesh.new()
	knob_mesh.radius = 0.075
	knob_mesh.height = 0.15
	knob.mesh = knob_mesh
	knob.position = Vector3(1.62, 1.28, -0.115)
	knob.material_override = _make_material(Color(0.78, 0.56, 0.19), 0.22)
	_hinge.add_child(knob)


func toggle_door() -> void:
	is_open = not is_open
	if is_instance_valid(_tween):
		_tween.kill()
	_tween = create_tween()
	_tween.set_trans(Tween.TRANS_CUBIC)
	_tween.set_ease(Tween.EASE_IN_OUT)
	var target_angle := deg_to_rad(-108.0) if is_open else 0.0
	_tween.tween_property(_hinge, "rotation:y", target_angle, 0.62)


func _make_material(color: Color, roughness_value: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness_value
	return material
