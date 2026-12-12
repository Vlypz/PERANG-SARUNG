extends CharacterBody3D
class_name PlayerActor

signal stats_changed(actor: PlayerActor)
signal life_state_changed(actor: PlayerActor, new_state: int)
signal action_feedback(actor: PlayerActor, message: String)
signal eliminated(actor: PlayerActor, by_actor: PlayerActor)

enum LifeState { ALIVE, KNOCKED_DOWN, ELIMINATED }

const MAX_HEALTH: float = 200.0
const KNOCKDOWN_HEALTH: float = 100.0
const REVIVE_HEALTH: float = 50.0
const REVIVE_DURATION: float = 6.0
const MAX_INVENTORY_SLOTS: int = 8

@export var actor_name: String = "Pemain"
@export var team_id: int = 0
@export var match_mode: int = MatchRules.Mode.SQUAD
@export var is_local_player: bool = false
@export var is_bot: bool = false
@export var move_speed: float = 5.5

var character_data: Dictionary = {}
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
var camera_yaw: float = 0.0
var inventory: Dictionary = {}
var eliminations: int = 0
var damage_dealt: float = 0.0
var damage_received: float = 0.0
var bot_difficulty: int = 1
var _bot_revive_hold_timer: float = 0.0
var ultimate_charge: float = 0.0
var skill_cooldown: float = 0.0
var ultimate_ready: bool = false
var vehicle_mode: bool = false
var active_vehicle: Node3D
var _action_cooldown: float = 0.0
var _combo_window: float = 0.0
var combo_step: int = 0
var _dodge_timer: float = 0.0
var _dodge_iframe_timer: float = 0.0
var _dodge_cooldown: float = 0.0
var _dodge_direction: Vector3 = Vector3.ZERO
var _manual_guard_timer: float = 0.0
var _bot_strafe_timer: float = 0.0
var _bot_strafe_sign: float = 1.0
var _bot_defense_timer: float = 0.0
var is_dodging: bool = false
var is_guarding: bool = false
var _bot_action_timer: float = 0.0
var _ai_retarget_timer: float = 0.0
var _ai_target: PlayerActor
var _ai_actors: Array = []
var _roam_direction := Vector2.ZERO
var _roam_timer := 0.0
var _speed_boost_timer := 0.0
var _guard_timer := 0.0
var _guard_bonus := 0.0
var _revive_token := 0
var _base_speed := 5.5
var stamina: float = 100.0
var is_sprinting: bool = false
var is_reviving: bool = false
var _sprint_button_active: bool = false
var _sprint_requested: bool = false
var _stamina_regen_delay: float = 0.0
var _jump_key_was_down: bool = false
var _visual: HeroVisual
var is_swimming: bool = false
var water_surface_height: float = 0.0


func setup(profile: Dictionary, new_team_id: int, new_mode: int, local_player: bool, bot: bool) -> void:
	character_data = profile.duplicate(true)
	actor_name = str(profile.get("name", "Pemain"))
	team_id = new_team_id
	match_mode = new_mode
	is_local_player = local_player
	is_bot = bot
	_base_speed = move_speed


func _ready() -> void:
	add_to_group("players")
	floor_snap_length = 0.22
	motion_mode = CharacterBody3D.MOTION_MODE_GROUNDED
	_build_collision()
	_visual = HeroVisual.new()
	_visual.name = "HeroVisual"
	add_child(_visual)
	_visual.build(character_data)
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


func set_sprint_active(active: bool) -> void:
	_sprint_button_active = active
	_sprint_requested = active


func _update_stamina(delta: float) -> void:
	var moving := Vector2(velocity.x, velocity.z).length() > 0.35
	if is_local_player:
		moving = moving or mobile_input.length() > 0.12
		moving = moving or Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_A)
		moving = moving or Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_D)
	if is_sprinting and moving and life_state == LifeState.ALIVE:
		stamina = maxf(0.0, stamina - 23.0 * delta)
		_stamina_regen_delay = 1.05
		if stamina <= 0.0:
			_sprint_requested = false
	else:
		_stamina_regen_delay = maxf(0.0, _stamina_regen_delay - delta)
		if _stamina_regen_delay <= 0.0 and life_state == LifeState.ALIVE:
			stamina = minf(100.0, stamina + 17.0 * delta)


func set_swimming(active: bool, surface_height: float) -> void:
	is_swimming = active and life_state == LifeState.ALIVE and not vehicle_mode
	water_surface_height = surface_height
	if is_swimming:
		is_sprinting = false
		_sprint_requested = false
		is_guarding = false
		_manual_guard_timer = 0.0
		action_feedback.emit(self, "Berenang")


func perform_dodge() -> bool:
	if life_state != LifeState.ALIVE or vehicle_mode or is_swimming or is_dodging:
		return false
	if _dodge_cooldown > 0.0 or stamina < 22.0:
		return false
	var dodge_direction := Vector3(mobile_input.x, 0.0, mobile_input.y).rotated(Vector3.UP, camera_yaw)
	if dodge_direction.length_squared() < 0.02:
		dodge_direction = -global_basis.z
	_dodge_direction = dodge_direction.normalized()
	_dodge_timer = 0.34
	_dodge_iframe_timer = 0.19
	_dodge_cooldown = 2.25
	stamina = maxf(0.0, stamina - 22.0)
	_stamina_regen_delay = 1.0
	is_dodging = true
	is_guarding = false
	_manual_guard_timer = 0.0
	is_sprinting = false
	_sprint_requested = false
	action_feedback.emit(self, "Menghindar!")
	stats_changed.emit(self)
	return true


func activate_guard() -> bool:
	if life_state != LifeState.ALIVE or vehicle_mode or is_swimming or is_dodging or stamina < 5.0:
		return false
	stamina = maxf(0.0, stamina - 5.0)
	_stamina_regen_delay = 0.7
	_manual_guard_timer = 0.82
	is_guarding = true
	action_feedback.emit(self, "Tangkisan aktif")
	stats_changed.emit(self)
	return true


func perform_jump() -> bool:
	if life_state != LifeState.ALIVE or vehicle_mode or stamina < 8.0:
		return false
	if is_swimming:
		velocity.y = 3.4
		stamina = maxf(0.0, stamina - 8.0)
		_stamina_regen_delay = 0.5
		action_feedback.emit(self, "Kayuhan renang")
		stats_changed.emit(self)
		return true
	if not is_on_floor() or stamina < 18.0:
		return false
	velocity.y = 8.1
	stamina = maxf(0.0, stamina - 18.0)
	_stamina_regen_delay = 0.8
	is_sprinting = false
	action_feedback.emit(self, "Lompatan!")
	stats_changed.emit(self)
	return true


func celebrate() -> void:
	if is_instance_valid(_visual):
		_visual.play_victory_animation()


func set_vehicle_mode(enabled: bool, vehicle: Node3D = null) -> void:
	vehicle_mode = enabled
	active_vehicle = vehicle
	if enabled:
		_sprint_button_active = false
		_sprint_requested = false
		is_sprinting = false
	if is_instance_valid(_visual):
		_visual.visible = not enabled
	set_physics_process(not enabled)


func set_ai_context(actors: Array) -> void:
	_ai_actors = actors


func set_bot_active(enabled: bool) -> void:
	bot_active = enabled
	visible = enabled if is_bot else true
	set_physics_process(enabled if is_bot else true)


func _physics_process(delta: float) -> void:
	if life_state == LifeState.ELIMINATED:
		velocity = Vector3.ZERO
		return

	if is_local_player:
		_sprint_requested = _sprint_button_active or Input.is_key_pressed(KEY_SHIFT)
		var jump_key_down := Input.is_key_pressed(KEY_SPACE)
		if jump_key_down and not _jump_key_was_down:
			perform_jump()
		_jump_key_was_down = jump_key_down
	var has_movement_input := mobile_input.length() > 0.1
	if is_local_player:
		has_movement_input = has_movement_input or Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_A)
		has_movement_input = has_movement_input or Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_D)
	elif is_bot:
		has_movement_input = _sprint_requested
	is_sprinting = _sprint_requested and has_movement_input and stamina > 0.5 and life_state == LifeState.ALIVE and not vehicle_mode and not is_swimming
	_update_stamina(delta)

	if life_state == LifeState.KNOCKED_DOWN:
		is_sprinting = false
		knockdown_time_left -= delta
		if knockdown_time_left <= 0.0:
			eliminate(null)
		velocity.x = move_toward(velocity.x, 0.0, 10.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 10.0 * delta)
		velocity.y -= 24.0 * delta
		move_and_slide()
		return

	_action_cooldown = maxf(0.0, _action_cooldown - delta)
	_combo_window = maxf(0.0, _combo_window - delta)
	if _combo_window <= 0.0:
		combo_step = 0
	_dodge_timer = maxf(0.0, _dodge_timer - delta)
	_dodge_iframe_timer = maxf(0.0, _dodge_iframe_timer - delta)
	_dodge_cooldown = maxf(0.0, _dodge_cooldown - delta)
	_manual_guard_timer = maxf(0.0, _manual_guard_timer - delta)
	is_dodging = _dodge_timer > 0.0
	is_guarding = _manual_guard_timer > 0.0
	skill_cooldown = maxf(0.0, skill_cooldown - delta)
	_speed_boost_timer = maxf(0.0, _speed_boost_timer - delta)
	_guard_timer = maxf(0.0, _guard_timer - delta)
	if _guard_timer <= 0.0:
		_guard_bonus = 0.0

	if is_dodging:
		var dash_factor := 0.74 + 0.26 * clampf(_dodge_timer / 0.34, 0.0, 1.0)
		velocity.x = _dodge_direction.x * 10.8 * dash_factor
		velocity.z = _dodge_direction.z * 10.8 * dash_factor
		_apply_gravity(delta)
		move_and_slide()
		return

	var movement := Vector2.ZERO
	if is_local_player:
		movement = mobile_input
		if movement.length_squared() < 0.01:
			movement.x = float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A))
			movement.y = float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W))
		# Touch input uses screen coordinates: up is Y < 0 and must map to world -Z.
		var local_direction := Vector3(movement.x, 0.0, movement.y).rotated(Vector3.UP, camera_yaw)
		_apply_movement(local_direction, delta)
	elif is_bot and bot_active:
		_bot_update(delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, 12.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 12.0 * delta)
		_apply_gravity(delta)
		move_and_slide()


func _apply_movement(direction: Vector3, delta: float) -> void:
	direction = direction.limit_length(1.0)
	var was_airborne := not is_on_floor()
	var speed_multiplier := 1.45 if _speed_boost_timer > 0.0 else (1.32 if is_sprinting else 1.0)
	var speed := _base_speed * speed_multiplier
	if is_swimming:
		speed = 2.9
	elif is_sprinting:
		speed *= 1.0
	if is_bot:
		speed *= [0.88, 1.0, 1.12][clampi(bot_difficulty, 0, 2)]
	var target_horizontal := Vector2(direction.x, direction.z) * speed
	var current_horizontal := Vector2(velocity.x, velocity.z)
	var moving := direction.length_squared() > 0.015
	var acceleration_rate := 17.0 if moving else 21.0
	if not is_on_floor() and not is_swimming:
		acceleration_rate = 7.5
	if is_swimming:
		acceleration_rate = 8.5 if moving else 5.0
	current_horizontal = current_horizontal.move_toward(target_horizontal, acceleration_rate * delta)
	velocity.x = current_horizontal.x
	velocity.z = current_horizontal.y
	if is_swimming:
		var float_target := water_surface_height - 1.55
		var buoyancy_velocity := clampf((float_target - global_position.y) * 2.4, -1.8, 1.8)
		velocity.y = move_toward(velocity.y, buoyancy_velocity, 4.8 * delta)
	else:
		_apply_gravity(delta)
	if moving:
		var target_yaw := atan2(-direction.x, -direction.z)
		rotation.y = lerp_angle(rotation.y, target_yaw, minf(1.0, delta * (7.2 if is_swimming else 8.5)))
	move_and_slide()
	if was_airborne and is_on_floor() and is_local_player:
		action_feedback.emit(self, "Mendarat")


func _apply_gravity(delta: float) -> void:
	if is_on_floor():
		if velocity.y < 0.0:
			velocity.y = 0.0
	else:
		velocity.y -= 24.0 * delta


func _bot_update(delta: float) -> void:
	if _bot_revive_hold_timer > 0.0:
		_bot_revive_hold_timer = maxf(0.0, _bot_revive_hold_timer - delta)
		_apply_movement(Vector3.ZERO, delta)
		return

	var knocked_ally := _find_nearby_knocked_teammate()
	if is_instance_valid(knocked_ally) and global_position.distance_to(knocked_ally.global_position) <= 2.8:
		if try_revive(knocked_ally):
			_bot_revive_hold_timer = REVIVE_DURATION + 0.3
			_apply_movement(Vector3.ZERO, delta)
			return

	if current_health <= 75.0 and str(character_data.get("skill_type", "")) == "heal" and skill_cooldown <= 0.0:
		perform_skill()
	elif ultimate_charge >= 100.0:
		perform_ultimate()

	_ai_retarget_timer -= delta
	if _ai_retarget_timer <= 0.0 or not is_instance_valid(_ai_target) or _ai_target.life_state == LifeState.ELIMINATED:
		_ai_target = _find_nearest_enemy()
		_ai_retarget_timer = randf_range(0.45, 0.85)

	var direction := Vector3.ZERO
	if is_instance_valid(_ai_target):
		var offset: Vector3 = _ai_target.global_position - global_position
		offset.y = 0.0
		var distance := offset.length()
		var reach: float = [3.25, 3.45, 3.7][clampi(bot_difficulty, 0, 2)]
		_sprint_requested = distance > 18.0 and stamina > 12.0
		is_sprinting = _sprint_requested and life_state == LifeState.ALIVE

		_bot_defense_timer = maxf(0.0, _bot_defense_timer - delta)
		if bot_difficulty >= 1 and distance < 5.0 and current_health < MAX_HEALTH * 0.48 and _bot_defense_timer <= 0.0:
			_bot_defense_timer = randf_range(1.7, 2.4)
			if randf() < 0.42:
				if perform_dodge():
					return
			elif activate_guard():
				direction = offset.normalized() * 0.08
		var toward := offset.normalized() if distance > 0.01 else Vector3.ZERO
		var side := Vector3(-toward.z, 0.0, toward.x)
		if distance > 8.0:
			direction = toward
		elif distance > reach:
			_bot_strafe_timer -= delta
			if _bot_strafe_timer <= 0.0:
				_bot_strafe_sign *= -1.0
				_bot_strafe_timer = randf_range(1.2, 2.1)
			direction = (toward + side * _bot_strafe_sign * 0.28).normalized()
		else:
			_bot_strafe_timer -= delta
			if _bot_strafe_timer <= 0.0:
				_bot_strafe_sign *= -1.0
				_bot_strafe_timer = randf_range(0.9, 1.7)
			direction = toward * 0.10 + side * _bot_strafe_sign * 0.08
			_bot_action_timer -= delta
			if _bot_action_timer <= 0.0:
				perform_action()
				var attack_intervals := [1.02, 0.82, 0.66]
				_bot_action_timer = randf_range(attack_intervals[bot_difficulty] * 0.86, attack_intervals[bot_difficulty] * 1.14)
	else:
		_sprint_requested = false
		_roam_timer -= delta
		if _roam_timer <= 0.0:
			_roam_direction = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)).normalized()
			_roam_timer = randf_range(2.0, 4.0)
		direction = Vector3(_roam_direction.x, 0.0, _roam_direction.y)
	_apply_movement(direction, delta)


func _find_nearby_knocked_teammate() -> PlayerActor:
	var nearest: PlayerActor
	var nearest_distance := 3.0 * 3.0
	for node in _ai_actors:
		if not is_instance_valid(node) or node == self or not node is PlayerActor:
			continue
		var candidate := node as PlayerActor
		if candidate.team_id != team_id or candidate.life_state != LifeState.KNOCKED_DOWN or candidate.revive_locked:
			continue
		var distance := global_position.distance_squared_to(candidate.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = candidate
	return nearest

func _find_nearest_enemy() -> PlayerActor:
	var nearest: PlayerActor
	var nearest_distance := 999999.0
	for node in _ai_actors:
		if not is_instance_valid(node) or node == self:
			continue
		if not node is PlayerActor:
			continue
		var candidate := node as PlayerActor
		if candidate.team_id == team_id or candidate.life_state == LifeState.ELIMINATED or not candidate.visible:
			continue
		var distance := global_position.distance_squared_to(candidate.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = candidate
	return nearest


func perform_action() -> void:
	if life_state != LifeState.ALIVE or vehicle_mode or is_swimming or is_dodging or _action_cooldown > 0.0:
		return
	if stamina < 7.0:
		action_feedback.emit(self, "Stamina belum cukup untuk menyerang")
		return
	if _combo_window <= 0.0:
		combo_step = 0
	combo_step = (combo_step % 3) + 1
	_combo_window = 1.0
	var damage_values := [30.0, 42.0, 58.0]
	var reach_values := [3.25, 3.4, 3.7]
	var cooldown_values := [0.40, 0.47, 0.66]
	var stamina_costs := [7.0, 8.0, 11.0]
	var combo_index := combo_step - 1
	_action_cooldown = cooldown_values[combo_index]
	stamina = maxf(0.0, stamina - stamina_costs[combo_index])
	_stamina_regen_delay = 0.72
	_manual_guard_timer = 0.0
	is_guarding = false
	if is_instance_valid(_visual):
		_visual.play_action_animation(combo_step)

	var facing := -global_basis.z
	var selected: PlayerActor
	var selected_distance: float = reach_values[combo_index]
	var selected_score := INF
	for node in get_tree().get_nodes_in_group("players"):
		if not node is PlayerActor or node == self:
			continue
		var candidate := node as PlayerActor
		if candidate.team_id == team_id or candidate.life_state == LifeState.ELIMINATED:
			continue
		var offset := candidate.global_position - global_position
		var distance := offset.length()
		if distance > selected_distance or distance < 0.01 or absf(offset.y) > 1.8:
			continue
		var direction := Vector3(offset.x, 0.0, offset.z).normalized()
		if facing.dot(direction) < 0.24:
			continue
		var score := distance - facing.dot(direction) * 0.35
		if score < selected_score:
			selected = candidate
			selected_score = score
	if selected != null:
		var damage: float = damage_values[combo_index]
		selected.apply_game_damage(damage, self)
		var knockback := selected.global_position - global_position
		knockback.y = 0.0
		if knockback.length_squared() > 0.01:
			selected.apply_knockback(knockback.normalized(), 2.2 + combo_step * 0.9, 1.0 if combo_step == 3 else 0.0)
		ultimate_charge = minf(100.0, ultimate_charge + 12.0 + combo_step * 3.0)
		action_feedback.emit(self, "Kombo %d mengenai %s — %d damage" % [combo_step, selected.actor_name, int(damage)])
	else:
		action_feedback.emit(self, "Kombo %d meleset — arahkan karakter ke lawan" % combo_step)
	stats_changed.emit(self)


func apply_knockback(direction: Vector3, horizontal_strength: float, vertical_strength: float = 0.0) -> void:
	if life_state == LifeState.ELIMINATED or is_dodging:
		return
	var push := Vector3(direction.x, 0.0, direction.z).normalized()
	velocity.x = push.x * horizontal_strength
	velocity.z = push.z * horizontal_strength
	if is_on_floor():
		velocity.y = maxf(velocity.y, vertical_strength)


func perform_skill() -> void:
	if life_state != LifeState.ALIVE or skill_cooldown > 0.0:
		return
	skill_cooldown = 18.0
	if is_instance_valid(_visual):
		_visual.play_skill_animation()
	var skill_type := str(character_data.get("skill_type", "guard"))
	match skill_type:
		"heal":
			restore_health(55.0)
			action_feedback.emit(self, "Skill pemulihan digunakan")
		"sprint":
			_speed_boost_timer = 6.0
			action_feedback.emit(self, "Kecepatan meningkat")
		"scan":
			action_feedback.emit(self, "Area sekitar berhasil dipindai")
		_:
			_guard_timer = 7.0
			_guard_bonus = 0.22
			action_feedback.emit(self, "Perlindungan sementara aktif")
	ultimate_charge = minf(100.0, ultimate_charge + 8.0)


func perform_ultimate() -> void:
	if life_state != LifeState.ALIVE or ultimate_charge < 100.0:
		action_feedback.emit(self, "Ultimate belum terisi penuh")
		return
	ultimate_charge = 0.0
	if is_instance_valid(_visual):
		_visual.play_ultimate_animation()
	var ultimate_type := str(character_data.get("ultimate_type", "team_guard"))
	match ultimate_type:
		"team_heal":
			_apply_team_effect("heal", 65.0)
			action_feedback.emit(self, "Ultimate pemulihan tim aktif")
		"team_speed":
			_apply_team_effect("speed", 8.0)
			action_feedback.emit(self, "Ultimate kecepatan tim aktif")
		"team_scan":
			action_feedback.emit(self, "Pemetaan area untuk tim aktif")
			_apply_team_effect("scan", 0.0)
		_:
			_apply_team_effect("guard", 0.3)
			action_feedback.emit(self, "Perlindungan tim aktif")


func _apply_team_effect(effect: String, value: float) -> void:
	for node in get_tree().get_nodes_in_group("players"):
		if not node is PlayerActor:
			continue
		var ally := node as PlayerActor
		if ally.team_id != team_id or ally.life_state != LifeState.ALIVE:
			continue
		if global_position.distance_to(ally.global_position) > 18.0:
			continue
		match effect:
			"heal":
				ally.restore_health(value)
			"speed":
				ally._speed_boost_timer = value
			"guard":
				ally._guard_timer = 8.0
				ally._guard_bonus = value


func apply_game_damage(points: float, attacker: PlayerActor = null, ignore_armor: bool = false) -> void:
	if points <= 0.0 or life_state == LifeState.ELIMINATED:
		return
	if life_state == LifeState.ALIVE and _dodge_iframe_timer > 0.0:
		return
	damage_sequence += 1
	if life_state == LifeState.KNOCKED_DOWN:
		knockdown_health = maxf(0.0, knockdown_health - points)
		damage_received += points
		if is_instance_valid(_visual):
			_visual.play_hit_reaction()
		_spawn_damage_feedback(points, true)
		if is_instance_valid(attacker) and attacker != self:
			attacker.damage_dealt += points
		if knockdown_health <= 0.0:
			eliminate(attacker)
		return

	var reduction := 0.0
	if not ignore_armor and armor_durability > 0.0:
		match armor_level:
			1: reduction = 0.15
			2: reduction = 0.30
			3: reduction = 0.45
		reduction *= clampf(armor_durability / 100.0, 0.0, 1.0)
	reduction = minf(0.76, reduction + _guard_bonus)
	if _manual_guard_timer > 0.0 and is_instance_valid(attacker):
		var incoming := attacker.global_position - global_position
		incoming.y = 0.0
		if incoming.length_squared() > 0.01 and (-global_basis.z).dot(incoming.normalized()) > 0.18:
			reduction = minf(0.78, reduction + 0.38)

	var absorbed := points * reduction
	var final_damage := points - absorbed
	damage_received += final_damage
	if final_damage > 0.0:
		if is_instance_valid(_visual):
			_visual.play_hit_reaction()
		_spawn_damage_feedback(final_damage, absorbed > 0.0)
	if is_instance_valid(attacker) and attacker != self:
		attacker.damage_dealt += final_damage
	if absorbed > 0.0:
		armor_durability = maxf(0.0, armor_durability - absorbed * 0.8)
		if armor_durability <= 0.0:
			armor_level = 0
	current_health = maxf(0.0, current_health - final_damage)
	stats_changed.emit(self)
	if current_health <= 0.0:
		if match_mode == MatchRules.Mode.SOLO:
			eliminate(attacker)
		else:
			enter_knockdown()


func apply_zone_pressure(points: float) -> void:
	apply_game_damage(points, null, true)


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


func eliminate(attacker: PlayerActor = null) -> void:
	if life_state == LifeState.ELIMINATED:
		return
	life_state = LifeState.ELIMINATED
	current_health = 0.0
	is_swimming = false
	is_sprinting = false
	revive_locked = false
	_revive_token += 1
	if is_instance_valid(_visual):
		_visual.play_death_animation()
	life_state_changed.emit(self, life_state)
	eliminated.emit(self, attacker)
	stats_changed.emit(self)


func try_revive(target: PlayerActor) -> bool:
	if target == null or life_state != LifeState.ALIVE:
		return false
	if match_mode == MatchRules.Mode.SOLO or target.match_mode == MatchRules.Mode.SOLO:
		return false
	if target.life_state != LifeState.KNOCKED_DOWN or target.revive_locked:
		return false
	if team_id != target.team_id or team_id < 0 or global_position.distance_to(target.global_position) > 3.0:
		return false
	target.revive_locked = true
	is_reviving = true
	target._revive_token += 1
	var token := target._revive_token
	target._complete_revive_after(self, damage_sequence, token)
	return true


func _complete_revive_after(reviver: PlayerActor, start_damage_sequence: int, token: int) -> void:
	await get_tree().create_timer(REVIVE_DURATION).timeout
	if not is_instance_valid(self) or token != _revive_token:
		return
	var valid_reviver := is_instance_valid(reviver)
	if valid_reviver:
		valid_reviver = (
			reviver.life_state == LifeState.ALIVE
			and reviver.damage_sequence == start_damage_sequence
			and reviver.global_position.distance_to(global_position) <= 3.5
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
	if is_instance_valid(reviver):
		reviver.is_reviving = false


func restore_health(points: float) -> void:
	if life_state != LifeState.ALIVE or points <= 0.0:
		return
	current_health = minf(MAX_HEALTH, current_health + points)
	stats_changed.emit(self)


func set_armor(level: int, durability: float = 100.0) -> void:
	armor_level = clampi(level, 0, 3)
	armor_durability = clampf(durability, 0.0, 100.0) if armor_level > 0 else 0.0
	stats_changed.emit(self)


func collect_loot(item_id: String, display_name: String, healing_value: float = 0.0, item_kind: String = "heal", item_value: float = 0.0) -> bool:
	if item_id.is_empty() or life_state != LifeState.ALIVE:
		return false
	if inventory.has(item_id):
		var current: Dictionary = inventory[item_id]
		current["count"] = int(current.get("count", 0)) + 1
		inventory[item_id] = current
	elif inventory.size() < MAX_INVENTORY_SLOTS:
		inventory[item_id] = {
			"name":display_name, "count":1, "heal":healing_value,
			"kind":item_kind, "value":item_value
		}
	else:
		action_feedback.emit(self, "Tas penuh")
		return false
	action_feedback.emit(self, "Mengambil " + display_name)
	return true


func use_item() -> bool:
	if life_state != LifeState.ALIVE:
		return false
	for item_id in inventory.keys():
		var entry: Dictionary = inventory[item_id]
		if int(entry.get("count", 0)) <= 0:
			continue
		var kind := str(entry.get("kind", "heal"))
		var value := float(entry.get("value", entry.get("heal", 0.0)))
		match kind:
			"heal":
				if current_health >= MAX_HEALTH:
					continue
				restore_health(value)
			"armor":
				set_armor(int(value), 100.0)
			"speed":
				_speed_boost_timer = value
			"ultimate":
				ultimate_charge = minf(100.0, ultimate_charge + value)
			_:
				continue
		entry["count"] = int(entry["count"]) - 1
		if int(entry["count"]) <= 0:
			inventory.erase(item_id)
		else:
			inventory[item_id] = entry
		stats_changed.emit(self)
		action_feedback.emit(self, str(entry.get("name", "Perlengkapan")) + " digunakan")
		return true
	return false


func _spawn_damage_feedback(points: float, blocked: bool = false) -> void:
	if points <= 0.0 or not is_inside_tree():
		return
	var label := Label3D.new()
	label.name = "DamageFeedback"
	label.text = str(roundi(points)) + (" •" if blocked else "")
	label.font_size = 38
	label.outline_size = 8
	label.modulate = Color(0.42, 0.9, 1.0, 1.0) if blocked else Color(1.0, 0.42, 0.3, 1.0)
	label.position = Vector3(randf_range(-0.22, 0.22), 2.5, -0.08)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(label)
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(label, "position", label.position + Vector3(0.0, 0.9, 0.0), 0.72).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(label, "modulate", Color(label.modulate.r, label.modulate.g, label.modulate.b, 0.0), 0.72)
	tween.chain().tween_callback(label.queue_free)


func get_status_text() -> String:
	var state_text := "AKTIF"
	if life_state == LifeState.KNOCKED_DOWN:
		state_text = "KNOCKDOWN"
	elif life_state == LifeState.ELIMINATED:
		state_text = "TERELIMINASI"
	return "%s  |  HP %d/%d  |  Armor %d  |  Ult %d%%" % [
		state_text, int(current_health), int(MAX_HEALTH),
		int(armor_durability), int(ultimate_charge)
	]
