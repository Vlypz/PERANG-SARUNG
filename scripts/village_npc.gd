extends CharacterBody3D
class_name VillageNPC

const HERO_VISUAL_SCRIPT = preload("res://scripts/hero_visual.gd")

enum Routine { WALKING, WORKING, SOCIALIZING, RESTING }

@export var resident_name: String = "Warga"
@export var occupation: String = "Warga Desa"

var life_state: int = 0
var is_sprinting: bool = false
var is_reviving: bool = false
var is_swimming: bool = false
var is_dodging: bool = false
var is_guarding: bool = false
var combo_step: int = 1

var _home_position: Vector3 = Vector3.ZERO
var _work_position: Vector3 = Vector3.ZERO
var _route_points: Array[Vector3] = []
var _route_index: int = 0
var _routine: int = Routine.WALKING
var _pause_timer: float = 0.0
var _conversation_timer: float = 0.0
var _daylight: float = 0.5
var _night_routine: bool = false
var _visual: HeroVisual
var _name_tag: Label3D
var _dialogue_index: int = 0
var _walk_speed: float = 1.45


func configure(profile: Dictionary, new_name: String, new_occupation: String, home: Vector3, work: Vector3, route: Array) -> void:
	character_data = profile.duplicate(true)
	resident_name = new_name
	occupation = new_occupation
	_home_position = home
	_work_position = work
	_route_points.clear()
	for point in route:
		if point is Vector3:
			_route_points.append(point)
	if _route_points.is_empty():
		_route_points.append(work)


var character_data: Dictionary = {}


func _ready() -> void:
	name = "VillageNPC_" + resident_name.replace(" ", "")
	add_to_group("village_npcs")
	collision_layer = 0
	collision_mask = 1
	floor_snap_length = 0.2
	motion_mode = CharacterBody3D.MOTION_MODE_GROUNDED
	_build_collision()
	_build_visual()
	_build_name_tag()
	_route_index = 0
	_routine = Routine.WALKING


func _build_collision() -> void:
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.32
	capsule.height = 1.9
	collision.shape = capsule
	collision.position.y = 0.95
	add_child(collision)


func _build_visual() -> void:
	_visual = HERO_VISUAL_SCRIPT.new()
	_visual.name = "HeroVisual"
	add_child(_visual)
	_visual.build(character_data)


func _build_name_tag() -> void:
	_name_tag = Label3D.new()
	_name_tag.name = "ResidentNameTag"
	_name_tag.text = "%s\n%s" % [resident_name.to_upper(), occupation.to_upper()]
	_name_tag.position = Vector3(0.0, 2.65, 0.0)
	_name_tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_name_tag.font_size = 32
	_name_tag.pixel_size = 0.0034
	_name_tag.modulate = Color(0.96, 0.98, 1.0, 0.92)
	_name_tag.outline_size = 5
	_name_tag.outline_modulate = Color(0.025, 0.045, 0.06, 0.92)
	add_child(_name_tag)


func _physics_process(delta: float) -> void:
	_conversation_timer = maxf(0.0, _conversation_timer - delta)
	if _night_routine:
		_update_night_routine(delta)
	else:
		_update_day_routine(delta)
	velocity.y -= 24.0 * delta
	move_and_slide()


func _update_day_routine(delta: float) -> void:
	if _pause_timer > 0.0:
		_pause_timer = maxf(0.0, _pause_timer - delta)
		_stop_horizontal(delta)
		if _pause_timer <= 0.0:
			_route_index = (_route_index + 1) % _route_points.size()
			_routine = Routine.WALKING
		return
	var target := _route_points[_route_index]
	var offset := target - global_position
	offset.y = 0.0
	if offset.length() <= 0.85:
		_pause_timer = randf_range(2.6, 5.5)
		_routine = Routine.WORKING if occupation in ["PEDAGANG", "PETANI", "NELAYAN"] else Routine.SOCIALIZING
		if is_instance_valid(_visual) and (occupation in ["PEDAGANG", "NELAYAN"] or randf() > 0.45):
			_visual.play_talk_animation(_pause_timer)
		_stop_horizontal(delta)
		return
	_move_toward(offset.normalized(), _walk_speed, delta)


func _update_night_routine(delta: float) -> void:
	var offset := _home_position - global_position
	offset.y = 0.0
	if offset.length() > 0.9:
		_routine = Routine.WALKING
		_move_toward(offset.normalized(), _walk_speed * 1.05, delta)
	else:
		_routine = Routine.RESTING
		_stop_horizontal(delta)
		if _pause_timer <= 0.0:
			_pause_timer = randf_range(4.0, 8.0)
		else:
			_pause_timer = maxf(0.0, _pause_timer - delta)


func _move_toward(direction: Vector3, speed: float, delta: float) -> void:
	velocity.x = move_toward(velocity.x, direction.x * speed, delta * 3.4)
	velocity.z = move_toward(velocity.z, direction.z * speed, delta * 3.4)
	if direction.length_squared() > 0.01:
		var target_yaw := atan2(-direction.x, -direction.z)
		rotation.y = lerp_angle(rotation.y, target_yaw, 1.0 - exp(-delta * 5.0))


func _stop_horizontal(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, delta * 4.0)
	velocity.z = move_toward(velocity.z, 0.0, delta * 4.0)


func set_daylight(value: float) -> void:
	_daylight = clampf(value, 0.0, 1.0)
	var should_be_night := _daylight < 0.20
	if should_be_night != _night_routine:
		_night_routine = should_be_night
		_pause_timer = 0.0
		if _night_routine:
			_routine = Routine.WALKING
		else:
			_routine = Routine.WALKING
			_route_index = 0


func is_night_routine() -> bool:
	return _night_routine


func get_routine_state() -> String:
	match _routine:
		Routine.WALKING:
			return "PULANG" if _night_routine else "BERJALAN"
		Routine.WORKING:
			return "BEKERJA"
		Routine.SOCIALIZING:
			return "BERBINCANG"
		Routine.RESTING:
			return "ISTIRAHAT"
	return "BERJALAN"


func get_interaction_prompt() -> String:
	return "%s — %s" % [resident_name, occupation.capitalize()]


func interact_with_player(player_position: Vector3) -> String:
	var facing := player_position - global_position
	facing.y = 0.0
	if facing.length_squared() > 0.02:
		rotation.y = atan2(-facing.x, -facing.z)
	_conversation_timer = 3.0
	_routine = Routine.SOCIALIZING
	_pause_timer = maxf(_pause_timer, 2.5)
	if is_instance_valid(_visual):
		_visual.play_talk_animation(2.8)
	var dialogue := _get_dialogue()
	var response := str(dialogue[posmod(_dialogue_index, dialogue.size())])
	_dialogue_index += 1
	return "%s: %s" % [resident_name, response]


func _get_dialogue() -> Array[String]:
	match occupation:
		"PEDAGANG":
			return ["Silakan mampir, dagangan masih segar!", "Pasar ramai kalau cuaca sedang cerah.", "Terima kasih sudah mampir ke kios kami."]
		"PETANI":
			return ["Sawah perlu dirawat setiap hari.", "Kalau kabut turun, biasanya pagi akan sejuk.", "Jalan kecil di sawah agak licin setelah hujan."]
		"NELAYAN":
			return ["Angin laut berubah cepat di pesisir.", "Perahu kami bersandar dekat dermaga.", "Hujan lebat biasanya datang dari arah laut."]
		"KURIR":
			return ["Aku sedang mengantar barang ke pasar.", "Jalur kampung lebih cepat daripada jalan kota.", "Jangan lupa lihat peta sebelum bergerak."]
		_:
			return ["Pulau ini ramai kalau semua warga beraktivitas.", "Selamat datang di Nusantara!", "Kalau butuh petunjuk, coba tanya warga sekitar."]
