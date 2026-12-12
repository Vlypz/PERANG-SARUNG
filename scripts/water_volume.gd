extends Area3D
class_name WaterVolume

@export var surface_height: float = 0.0


func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	monitoring = true
	monitorable = false
	add_to_group("water_volumes")
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node3D) -> void:
	if body.has_method("set_swimming"):
		body.call("set_swimming", true, global_position.y + surface_height)


func _on_body_exited(body: Node3D) -> void:
	if body.has_method("set_swimming"):
		body.call("set_swimming", false, global_position.y + surface_height)
