extends Control
class_name MatchMiniMap

var player_position := Vector3.ZERO
var player_team := 0
var zone_radius := 135.0
var actors: Array = []
var world_radius := 160.0


func _ready() -> void:
	custom_minimum_size = Vector2(164, 164)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func set_state(position_value: Vector3, team: int, actor_list: Array, radius: float) -> void:
	player_position = position_value
	player_team = team
	actors = actor_list
	zone_radius = radius
	queue_redraw()


func _draw() -> void:
	var center := size * 0.5
	var map_radius := minf(size.x, size.y) * 0.44
	draw_circle(center, map_radius + 7.0, Color(0.015, 0.035, 0.045, 0.78))
	draw_circle(center, map_radius, Color(0.1, 0.2, 0.17, 0.82))
	draw_arc(center, map_radius, 0.0, TAU, 56, Color(0.8, 0.88, 0.78, 0.7), 2.0)
	var zone_draw_radius := map_radius * clampf(zone_radius / world_radius, 0.05, 1.0)
	draw_arc(center, zone_draw_radius, 0.0, TAU, 56, Color(0.2, 0.75, 1.0, 0.95), 2.2)
	for actor in actors:
		if not is_instance_valid(actor) or actor.life_state == PlayerActor.LifeState.ELIMINATED:
			continue
		var offset := Vector2(actor.global_position.x - player_position.x, actor.global_position.z - player_position.z)
		var point := center + Vector2(offset.x, offset.y) / world_radius * map_radius * 2.0
		if point.distance_to(center) > map_radius:
			continue
		var dot_color := Color(0.25, 0.95, 0.55) if actor.team_id == player_team else Color(1.0, 0.35, 0.25)
		if actor.is_local_player:
			dot_color = Color(0.3, 0.72, 1.0)
		draw_circle(point, 3.4 if not actor.is_local_player else 5.0, dot_color)
