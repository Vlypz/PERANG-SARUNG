extends Node3D
class_name SupplyDrop

var _elapsed: float = 0.0
var _beacon: OmniLight3D
var _beam: MeshInstance3D
var _top_indicator: MeshInstance3D


func _ready() -> void:
	add_to_group("supply_drops")
	_build_visual()


func _process(delta: float) -> void:
	_elapsed += delta
	rotate_y(delta * 0.22)
	if is_instance_valid(_beacon):
		_beacon.light_energy = 2.4 + sin(_elapsed * 3.2) * 0.75
	if is_instance_valid(_top_indicator):
		_top_indicator.rotate_y(delta * 1.8)
	if is_instance_valid(_beam):
		var pulse := 0.94 + sin(_elapsed * 2.0) * 0.06
		_beam.scale = Vector3(pulse, 1.0, pulse)
	if _elapsed >= 150.0:
		queue_free()


func _build_visual() -> void:
	var dark_metal := _make_material(Color(0.12, 0.17, 0.21), 0.82, Color(0.015, 0.025, 0.035))
	var crate_red := _make_material(Color(0.72, 0.12, 0.075), 0.28, Color(0.16, 0.025, 0.01))
	var signal_gold := _make_material(Color(1.0, 0.62, 0.16), 0.42, Color(0.55, 0.22, 0.025))
	var beam_material := StandardMaterial3D.new()
	beam_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	beam_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	beam_material.albedo_color = Color(1.0, 0.23, 0.055, 0.14)
	beam_material.emission_enabled = true
	beam_material.emission = Color(0.9, 0.12, 0.025)
	beam_material.emission_energy_multiplier = 1.8

	_add_box("CrateBody", Vector3(2.65, 1.55, 2.25), Vector3(0.0, 0.92, 0.0), crate_red)
	_add_box("CrateLid", Vector3(2.78, 0.2, 2.38), Vector3(0.0, 1.8, 0.0), signal_gold)
	for strap_x in [-0.86, 0.86]:
		_add_box("ReinforcedStrap", Vector3(0.16, 1.72, 2.30), Vector3(strap_x, 0.95, 0.0), dark_metal)
	for corner_x in [-1.12, 1.12]:
		for corner_z in [-0.92, 0.92]:
			_add_box("CrateFoot", Vector3(0.24, 0.28, 0.24), Vector3(corner_x, 0.13, corner_z), dark_metal)
	_add_box("FrontSignalPanel", Vector3(1.05, 0.52, 0.08), Vector3(0.0, 1.06, -1.17), signal_gold)
	var beam_mesh := CylinderMesh.new()
	beam_mesh.top_radius = 0.16
	beam_mesh.bottom_radius = 0.48
	beam_mesh.height = 18.0
	_beam = MeshInstance3D.new()
	_beam.name = "SupplyDropBeam"
	_beam.mesh = beam_mesh
	_beam.material_override = beam_material
	_beam.position.y = 10.5
	add_child(_beam)
	var beacon_mesh := SphereMesh.new()
	beacon_mesh.radius = 0.34
	beacon_mesh.height = 0.68
	_top_indicator = MeshInstance3D.new()
	_top_indicator.name = "TopBeacon"
	_top_indicator.mesh = beacon_mesh
	_top_indicator.material_override = signal_gold
	_top_indicator.position = Vector3(0.0, 2.25, 0.0)
	add_child(_top_indicator)
	_beacon = OmniLight3D.new()
	_beacon.name = "BeaconLight"
	_beacon.light_color = Color(1.0, 0.28, 0.08)
	_beacon.light_energy = 2.4
	_beacon.omni_range = 16.0
	_beacon.position.y = 3.0
	add_child(_beacon)
	for side in [-1.0, 1.0]:
		_add_box("SignalBracket", Vector3(0.12, 0.3, 0.12), Vector3(side * 1.38, 1.86, 0.0), dark_metal)


func _add_box(label: String, dimensions: Vector3, at: Vector3, material: Material) -> void:
	var mesh_node := MeshInstance3D.new()
	mesh_node.name = label
	var box := BoxMesh.new()
	box.size = dimensions
	mesh_node.mesh = box
	mesh_node.material_override = material
	mesh_node.position = at
	add_child(mesh_node)


func _make_material(color: Color, metalness: float, glow: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metalness
	material.roughness = 0.36
	material.emission_enabled = true
	material.emission = glow
	return material
