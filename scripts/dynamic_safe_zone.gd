extends Node3D
class_name DynamicSafeZone

signal zone_changed(radius: float, phase: int)

@export var starting_radius: float = 135.0
@export var minimum_radius: float = 12.0
@export var enabled: bool = true

var current_radius: float = 135.0
var current_center: Vector3 = Vector3.ZERO
var phase_index: int = 0
var phases: Array[Dictionary] = [
	{"wait":55.0,"shrink":40.0,"scale":0.72,"damage":2.0},
	{"wait":38.0,"shrink":34.0,"scale":0.66,"damage":4.0},
	{"wait":28.0,"shrink":30.0,"scale":0.60,"damage":7.0},
	{"wait":20.0,"shrink":26.0,"scale":0.52,"damage":10.0},
	{"wait":14.0,"shrink":22.0,"scale":0.45,"damage":14.0}
]

var _phase_time := 0.0
var _shrinking := false
var _start_radius := 135.0
var _target_radius := 135.0
var _start_center := Vector3.ZERO
var _target_center := Vector3.ZERO
var _damage_timer := 0.0
var _visual_timer := 0.0
var _ring_mesh: ImmediateMesh
var _ring_instance: MeshInstance3D
var _ring_material: StandardMaterial3D


func _ready() -> void:
	current_radius = starting_radius
	_ring_mesh = ImmediateMesh.new()
	_ring_instance = MeshInstance3D.new()
	_ring_instance.name = "SafeZoneBoundary"
	_ring_instance.mesh = _ring_mesh
	add_child(_ring_instance)
	_ring_material = StandardMaterial3D.new()
	_ring_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_ring_material.albedo_color = Color(0.12, 0.72, 1.0, 0.95)
	_ring_material.emission_enabled = true
	_ring_material.emission = Color(0.04, 0.3, 0.65)
	_redraw_boundary()


func _process(delta: float) -> void:
	if not enabled:
		return
	_advance_zone(delta)
	_damage_timer += delta
	if _damage_timer >= 1.0:
		var elapsed := _damage_timer
		_damage_timer = 0.0
		_apply_outside_pressure(elapsed)
	_visual_timer += delta
	if _visual_timer >= 0.18:
		_visual_timer = 0.0
		_redraw_boundary()


func _advance_zone(delta: float) -> void:
	if phase_index >= phases.size():
		return
	var phase: Dictionary = phases[phase_index]
	if not _shrinking:
		_phase_time += delta
		if _phase_time >= float(phase["wait"]):
			_phase_time = 0.0
			_shrinking = true
			_start_radius = current_radius
			_target_radius = maxf(minimum_radius, current_radius * float(phase["scale"]))
			_start_center = current_center
			var offset := Vector2(randf_range(-current_radius * 0.18, current_radius * 0.18), randf_range(-current_radius * 0.18, current_radius * 0.18))
			_target_center = current_center + Vector3(offset.x, 0.0, offset.y)
	else:
		_phase_time += delta
		var blend := clampf(_phase_time / maxf(0.1, float(phase["shrink"])), 0.0, 1.0)
		current_radius = lerpf(_start_radius, _target_radius, blend)
		current_center = _start_center.lerp(_target_center, blend)
		if blend >= 1.0:
			phase_index += 1
			_phase_time = 0.0
			_shrinking = false
	zone_changed.emit(current_radius, phase_index)


func _apply_outside_pressure(elapsed: float) -> void:
	if phase_index >= phases.size():
		return
	var damage := float(phases[phase_index]["damage"]) * elapsed
	for node in get_tree().get_nodes_in_group("players"):
		if node is PlayerActor:
			var actor := node as PlayerActor
			if actor.visible and actor.life_state == PlayerActor.LifeState.ALIVE and not is_inside(actor.global_position):
				actor.apply_zone_pressure(damage)


func is_inside(world_position: Vector3) -> bool:
	var flat_position := Vector2(world_position.x, world_position.z)
	var flat_center := Vector2(current_center.x, current_center.z)
	return flat_position.distance_to(flat_center) <= current_radius


func _redraw_boundary() -> void:
	if _ring_mesh == null:
		return
	_ring_mesh.clear_surfaces()
	_ring_mesh.surface_begin(Mesh.PRIMITIVE_LINE_STRIP, _ring_material)
	for index in range(97):
		var angle := TAU * float(index) / 96.0
		_ring_mesh.surface_add_vertex(Vector3(cos(angle) * current_radius, 0.18, sin(angle) * current_radius))
	_ring_mesh.surface_end()
	global_position = current_center
