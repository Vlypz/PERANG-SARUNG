extends Area3D
class_name LootPickup

@export var item_id: String = "bandage"
@export var display_name: String = "Perban"
@export var healing_value: float = 20.0
@export var item_kind: String = "heal"
@export var item_value: float = 20.0
@export var item_color: Color = Color(0.3, 0.85, 0.55)

func configure(new_id: String, label: String, heal: float, color: Color, kind: String = "heal", value: float = 0.0) -> void:
	item_id = new_id
	display_name = label
	healing_value = heal
	item_color = color
	item_kind = kind
	item_value = value


func _ready() -> void:
	monitoring = true
	collision_layer = 0
	collision_mask = 1
	body_entered.connect(_on_body_entered)
	var shape_node := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 1.0
	shape_node.shape = shape
	add_child(shape_node)
	var mesh_node := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.62, 0.62, 0.62)
	mesh_node.mesh = mesh
	mesh_node.material_override = _make_material(item_color)
	mesh_node.position.y = 0.48
	add_child(mesh_node)
	var light := OmniLight3D.new()
	light.light_color = item_color
	light.light_energy = 0.35
	light.omni_range = 2.2
	light.position.y = 0.65
	add_child(light)


func _process(delta: float) -> void:
	rotate_y(delta * 0.8)


func _on_body_entered(body: Node3D) -> void:
	if body is PlayerActor:
		var actor := body as PlayerActor
		if actor.is_local_player and actor.collect_loot(item_id, display_name, healing_value, item_kind, item_value):
			queue_free()


func _make_material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = 0.08
	material.roughness = 0.38
	material.emission_enabled = true
	material.emission = color * 0.24
	return material
