extends CharacterBody3D
class_name PlayerActor

signal stats_changed(actor: PlayerActor)
signal life_state_changed(actor: PlayerActor, new_state: int)
signal action_feedback(actor: PlayerActor, message: String)

enum LifeState {
	ALIVE,
	KNOCKED_DOWN,
	ELIMINATED
}

const MAX_HEALTH: float = 200.0
const KNOCKDOWN_HEALTH: float = 100.0
const REVIVE_HEALTH: float = 50.0
const REVIVE_DURATION: float = 6.0

@export var actor_name: String = "Pemain"
@export var team_id: int = 0
@export var match_mode: int = MatchRules.Mode.SQUAD
@export var is_local_player: bool = false
@export var is_bot: bool = false
@export var move_speed: float = 5.5

var current_health: float = MAX_HEALTH
var armor_level: int = 0
var armor_durability: float = 0.0
var life_state: int = LifeState.ALIVE
var knockdown_health: float = KNOCKDOWN_HEALTH
var knockdown_time_left: float = 90.0
var damage_sequence: int = 0
var revive_locked: bool = false
var bot_active: bool = true
var mobile_input: Vector2 = Vector2.ZERO
var inventory: Dictionary = {}
var _action_cooldown: float = 0.0
var _bot_action_timer: float = 0.0
var _ai_target: PlayerActor
var _primary_color: Color = Color(0.12, 0.44, 0.78)
var _sarong_color: Color = Color(0.8, 0.12, 0.12)
var _accent_color: Color = Color(0.95, 0.72, 0.22)
var _hair_color: Color = Color(0.08, 0.06, 0.05)


func setup(
	new_name: String,
	new_team_id: int,
	new_mode: int,
	local_player: bool,
	bot: bool,
	primary: Color,
	sarong: Color,
	accent: Color,
	hair: Color
) -> void:
	actor_name = new_name
	team_id = new_team_id
	match_mode = new_mode
	is_local_player = local_player
	is_bot = bot
	_primary_color = primary
	_sarong_color = sarong
	_accent_color = accent
	_hair_color = hair


func _ready() -> void:
	add_to_group("players")
	floor_snap_length = 0.22
	motion_mode = CharacterBody3D.MOTION_MODE_GROUNDED
	_build_collision()
	var visual := HeroVisual.new()
	visual.name = "HeroVisual"
	add_child(visual)
	visual.build(_primary_color, _sarong_color, _accent_color, _hair_color)
	stats_changed.emit(self)


func _build_collision() -> void:
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.37
	capsule.height = 2.05
	collision.shape = capsule
	collision.position.y = 1.02
	add_child(collision)


func set_mobile_input(value: Vector2) -> void:
	mobile_input = value.limit_length(1.0)


func set_ai_target(target: PlayerActor) -> void:
	_ai_target = target


func set_bot_active(enabled: bool) -> void:
	bot_active = enabled
	visible = enabled or not is_bot
	set_physics_process(true)


func _physics_process(delta: float) -> void:
	if life_state == LifeState.ELIMINATED:
		velocity = Vector3.ZERO
		return

	if life_state == LifeState.KNOCKED_DOWN:
		knockdown_time_left -= delta
		if knockdown_time_left <= 0.0:
			eliminate()
		velocity.x = move_toward(velocity.x, 0.0, 10.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 10.0 * delta)
		velocity.y -= 24.0 * delta
		move_and_slide()
		return

	_action_cooldown = maxf(0.0, _action_cooldown - delta)
	var movement := Vector2.ZERO

	if is_local_player:
		movement = mobile_input
		if movement.length_squared() < 0.01:
			movement.x = float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A))
			movement.y = float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W))
	elif is_bot and bot_active and is_instance_valid(_ai_target):
		var offset: Vector3 = _ai_target.global_position - global_position
		offset.y = 0.0
		if offset.length() > 2.6:
			movement = Vector2(offset.normalized().x, offset.normalized().z)
		else:
			_bot_action_timer -= delta
			if _bot_action_timer <= 0.0:
				_ai_target.apply_game_damage(7.0)
				_bot_action_timer = 2.2

	var direction := Vector3(movement.x, 0.0, movement.y).limit_length(1.0)
	velocity.x = direction.x * move_speed
	velocity.z = direction.z * move_speed
	if not is_on_floor():
		velocity.y -= 24.0 * delta
	else:
		velocity.y = 0.0

	if direction.length_squared() > 0.015:
		look_at(global_position + direction, Vector3.UP)
	move_and_slide()


func perform_action() -> void:
	if life_state != LifeState.ALIVE or _action_cooldown > 0.0:
		return
	_action_cooldown = 0.75

	var selected: PlayerActor
	var selected_distance := 2.8
	for node in get_tree().get_nodes_in_group("players"):
		if node == self or not node is PlayerActor:
			continue
		var candidate := node as PlayerActor
		if candidate.team_id == team_id or candidate.life_state != LifeState.ALIVE or not candidate.visible:
			continue
		var distance := global_position.distance_to(candidate.global_position)
		if distance < selected_distance:
			selected = candidate
			selected_distance = distance

	if selected != null:
		selected.apply_game_damage(30.0)
		action_feedback.emit(self, "Aksi berhasil mengenai " + selected.actor_name)
	else:
		action_feedback.emit(self, "Tidak ada lawan di dekatmu")


func apply_game_damage(points: float) -> void:
	if points <= 0.0 or life_state == LifeState.ELIMINATED:
		return

	damage_sequence += 1
	if life_state == LifeState.KNOCKED_DOWN:
		knockdown_health = maxf(0.0, knockdown_health - points)
		if knockdown_health <= 0.0:
			eliminate()
		return

	var reduction := 0.0
	match armor_level:
		1:
			reduction = 0.15
		2:
			reduction = 0.30
		3:
			reduction = 0.45

	reduction *= clampf(armor_durability / 100.0, 0.0, 1.0)
	var absorbed := points * reduction
	armor_durability = maxf(0.0, armor_durability - absorbed * 0.75)
	if armor_durability <= 0.0:
		armor_level = 0

	current_health = maxf(0.0, current_health - (points - absorbed))
	stats_changed.emit(self)
	if current_health <= 0.0:
		if match_mode == MatchRules.Mode.SOLO:
			eliminate()
		else:
			enter_knockdown()


func apply_zone_pressure(points: float) -> void:
	if life_state != LifeState.ALIVE or points <= 0.0:
		return
	current_health = maxf(0.0, current_health - points)
	stats_changed.emit(self)
	if current_health <= 0.0:
		if match_mode == MatchRules.Mode.SOLO:
			eliminate()
		else:
			enter_knockdown()


func enter_knockdown() -> void:
	if life_state != LifeState.ALIVE:
		return
	life_state = LifeState.KNOCKED_DOWN
	current_health = 0.0
	knockdown_health = KNOCKDOWN_HEALTH
	knockdown_time_left = 90.0
	revive_locked = false
	life_state_changed.emit(self, life_state)
	stats_changed.emit(self)


func eliminate() -> void:
	if life_state == LifeState.ELIMINATED:
		return
	life_state = LifeState.ELIMINATED
	current_health = 0.0
	revive_locked = false
	life_state_changed.emit(self, life_state)
	stats_changed.emit(self)


func try_revive(target: PlayerActor) -> bool:
	if target == null or life_state != LifeState.ALIVE:
		return false
	if match_mode == MatchRules.Mode.SOLO or target.match_mode == MatchRules.Mode.SOLO:
		return false
	if target.life_state != LifeState.KNOCKED_DOWN or target.revive_locked:
		return false
	if team_id != target.team_id or team_id < 0:
		return false
	if global_position.distance_to(target.global_position) > 3.0:
		return false

	target.revive_locked = true
	target._complete_revive_after(self, damage_sequence)
	return true


func _complete_revive_after(reviver: PlayerActor, starting_damage_sequence: int) -> void:
	var reviver_start_position: Vector3 = reviver.global_position
	await get_tree().create_timer(REVIVE_DURATION).timeout
	if not is_instance_valid(self):
		return
	var valid_reviver := is_instance_valid(reviver)
	if valid_reviver:
		valid_reviver = (
			reviver.life_state == LifeState.ALIVE
			and reviver.damage_sequence == starting_damage_sequence
			and reviver.global_position.distance_to(global_position) <= 3.2
		)
	if valid_reviver and life_state == LifeState.KNOCKED_DOWN:
		life_state = LifeState.ALIVE
		current_health = REVIVE_HEALTH
		knockdown_health = KNOCKDOWN_HEALTH
		knockdown_time_left = 90.0
		revive_locked = false
		life_state_changed.emit(self, life_state)
		stats_changed.emit(self)
	else:
		revive_locked = false


func set_armor(level: int, durability: float = 100.0) -> void:
	armor_level = clampi(level, 0, 3)
	armor_durability = clampf(durability, 0.0, 100.0) if armor_level > 0 else 0.0
	stats_changed.emit(self)


func collect_loot(item_id: String, display_name: String, healing_value: float = 0.0) -> void:
	if item_id.is_empty():
		return
	var entry: Dictionary = inventory.get(item_id, {"name": display_name, "count": 0, "heal": healing_value})
	entry["count"] = int(entry["count"]) + 1
	entry["heal"] = healing_value
	inventory[item_id] = entry
	action_feedback.emit(self, "Mendapatkan " + display_name)


func use_healing_item() -> bool:
	if life_state != LifeState.ALIVE or current_health >= MAX_HEALTH:
		return false
	for item_id in inventory.keys():
		var entry: Dictionary = inventory[item_id]
		if float(entry.get("heal", 0.0)) > 0.0 and int(entry.get("count", 0)) > 0:
			current_health = minf(MAX_HEALTH, current_health + float(entry["heal"]))
			entry["count"] = int(entry["count"]) - 1
			inventory[item_id] = entry
			stats_changed.emit(self)
			action_feedback.emit(self, "Item pemulihan digunakan")
			return true
	return false


func get_status_text() -> String:
	var state_text := "AKTIF"
	if life_state == LifeState.KNOCKED_DOWN:
		state_text = "KNOCKDOWN"
	elif life_state == LifeState.ELIMINATED:
		state_text = "TERELIMINASI"
	return "%s  |  HP %d/%d  |  Armor %d" % [
		state_text,
		int(current_health),
		int(MAX_HEALTH),
		int(armor_durability)
	]
