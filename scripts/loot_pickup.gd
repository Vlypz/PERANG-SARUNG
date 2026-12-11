extends Area3D
class_name LootPickup

@export var item_id: String = "bandage"
@export var display_name: String = "Perban"
@export var healing_value: float = 20.0
@export var item_color: Color = Color(0.3, 0.85, 0.55)

func configure(new_id: String, label: String, heal: float, color: Color) -> void:
	item_id = new_id
	display_name = label
	healing_value = heal
	item_color = color


func _ready() -> void:
	monitoring = true
	collision_layer = 0
	collision_mask = 1
	body_entered.connect(_on_body_entered)

	var shape_node := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 0.95
	shape_node.shape = shape
	add_child(shape_node)

	var mesh_node := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.34
	mesh.height = 0.68
	mesh_node.mesh = mesh
	mesh_node.material_override = _make_material(item_color)
	mesh_node.position.y = 0.4
	add_child(mesh_node)

	var light := OmniLight3D.new()
	light.light_color = item_color
	light.light_energy = 0.45
	light.omni_range = 2.4
	light.position.y = 0.55
	add_child(light)


func _process(delta: float) -> void:
	rotate_y(delta * 0.8)


func _on_body_entered(body: Node3D) -> void:
	if body is PlayerActor:
		var actor := body as PlayerActor
		actor.collect_loot(item_id, display_name, healing_value)
		queue_free()


func _make_material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = 0.12
	material.roughness = 0.32
	material.emission_enabled = true
	material.emission = color * 0.3
	return material
