extends Node3D
class_name HeroVisual

# Lightweight articulated character rig built from original procedural meshes.
# Animation is driven by the owning CharacterBody3D, so every local and bot hero
# uses the same locomotion, hit, action, skill, and knockdown animation system.

var _rig_root: Node3D
var _torso: Node3D
var _head: Node3D
var _arm_l: Node3D
var _arm_r: Node3D
var _leg_l: Node3D
var _leg_r: Node3D
var _knee_l: Node3D
var _knee_r: Node3D
var _sash: Node3D
var _action_ring: MeshInstance3D
var _ring_material: StandardMaterial3D
var _phase: float = 0.0
var _run_blend: float = 0.0
var _action_timer: float = 0.0
var _skill_timer: float = 0.0
var _ultimate_timer: float = 0.0
var _hit_timer: float = 0.0
var _talk_timer: float = 0.0
var _revive_timer: float = 0.0
var _victory_timer: float = 0.0
var _land_timer: float = 0.0
var _was_airborne: bool = false
var _built: bool = false
var _uses_blender_model: bool = false
var _imported_model: Node3D
var _skeleton: Skeleton3D
var _animation_player: AnimationPlayer
var _active_animation: String = ""
var _combo_step: int = 1


func build(profile: Dictionary) -> void:
	for child in get_children():
		child.queue_free()

	var style_id := int(profile.get("style", 0))
	var skin_palette: Array[Color] = [
		Color(0.77, 0.55, 0.39),
		Color(0.68, 0.45, 0.31),
		Color(0.84, 0.65, 0.49),
		Color(0.58, 0.38, 0.27),
		Color(0.74, 0.49, 0.34)
	]
	var skin: Color = skin_palette[posmod(style_id + int(hash(str(profile.get("id", ""))) % 5), skin_palette.size())]
	var primary: Color = profile.get("primary", Color(0.2, 0.4, 0.7))
	var sarong: Color = profile.get("sarong", Color(0.8, 0.15, 0.15))
	var accent: Color = profile.get("accent", Color(0.95, 0.75, 0.25))
	var hair: Color = profile.get("hair", Color(0.08, 0.05, 0.035))

	_rig_root = Node3D.new()
	_rig_root.name = "RigRoot"
	add_child(_rig_root)

	if _load_blender_model(profile):
		_create_action_ring()
		_built = true
		return

	var pelvis := Node3D.new()
	pelvis.name = "Pelvis"
	pelvis.position = Vector3(0.0, 0.99, 0.0)
	_rig_root.add_child(pelvis)

	_torso = Node3D.new()
	_torso.name = "TorsoPivot"
	_torso.position = Vector3(0.0, 0.38, 0.0)
	pelvis.add_child(_torso)
	_add_capsule(_torso, "Jacket", 0.31, 0.84, Vector3.ZERO, primary)
	_add_box(_torso, "ChestPanel", Vector3(0.43, 0.42, 0.075), Vector3(0.0, -0.02, -0.27), primary.lightened(0.12))
	_add_box(_torso, "Collar", Vector3(0.28, 0.09, 0.12), Vector3(0.0, 0.37, -0.23), accent)
	_add_box(_torso, "ChestEmblem", Vector3(0.15, 0.17, 0.035), Vector3(0.16, 0.08, -0.31), accent)

	_head = Node3D.new()
	_head.name = "HeadPivot"
	_head.position = Vector3(0.0, 0.69, 0.0)
	_torso.add_child(_head)
	_add_sphere(_head, "Head", 0.235, Vector3.ZERO, skin)
	_add_sphere(_head, "HairCap", 0.247, Vector3(0.0, 0.105, 0.025), hair, Vector3(1.05, 0.48, 1.04))
	_add_box(_head, "HairFringe", Vector3(0.30, 0.075, 0.12), Vector3(0.0, 0.045, -0.19), hair)
	_add_sphere(_head, "EyeL", 0.024, Vector3(-0.078, -0.025, -0.213), Color(0.035, 0.028, 0.022))
	_add_sphere(_head, "EyeR", 0.024, Vector3(0.078, -0.025, -0.213), Color(0.035, 0.028, 0.022))
	_add_box(_head, "BrowL", Vector3(0.085, 0.022, 0.025), Vector3(-0.078, 0.028, -0.225), hair)
	_add_box(_head, "BrowR", Vector3(0.085, 0.022, 0.025), Vector3(0.078, 0.028, -0.225), hair)
	_add_sphere(_head, "Nose", 0.026, Vector3(0.0, -0.075, -0.225), skin)
	_add_box(_head, "Mouth", Vector3(0.075, 0.014, 0.018), Vector3(0.0, -0.13, -0.22), Color(0.27, 0.09, 0.08))

	match posmod(style_id, 4):
		0:
			_add_box(_head, "Headband", Vector3(0.43, 0.065, 0.29), Vector3(0.0, 0.08, 0.0), accent)
		1:
			_add_sphere(_head, "HairSideL", 0.105, Vector3(-0.19, 0.015, 0.035), hair, Vector3(0.8, 1.2, 0.9))
			_add_sphere(_head, "HairSideR", 0.105, Vector3(0.19, 0.015, 0.035), hair, Vector3(0.8, 1.2, 0.9))
		2:
			_add_sphere(_head, "TopKnot", 0.105, Vector3(0.0, 0.24, 0.035), hair)
		3:
			_add_box(_head, "SportBand", Vector3(0.47, 0.08, 0.28), Vector3(0.0, 0.105, 0.0), accent.darkened(0.12))

	_arm_l = _build_arm(_torso, "ArmL", -0.405, skin, primary, accent)
	_arm_r = _build_arm(_torso, "ArmR", 0.405, skin, primary, accent)
	_arm_l.rotation.z = -0.07
	_arm_r.rotation.z = 0.07

	_leg_l = _build_leg(pelvis, "LegL", -0.16)
	_leg_r = _build_leg(pelvis, "LegR", 0.16)
	_knee_l = _leg_l.get_node("Knee") as Node3D
	_knee_r = _leg_r.get_node("Knee") as Node3D

	var sarong_mesh := CylinderMesh.new()
	sarong_mesh.top_radius = 0.275
	sarong_mesh.bottom_radius = 0.365
	sarong_mesh.height = 0.58
	sarong_mesh.radial_segments = 20
	_add_mesh(pelvis, "SarongWrap", sarong_mesh, Vector3(0.0, -0.015, 0.0), sarong)

	_sash = Node3D.new()
	_sash.name = "WovenWaistSash"
	_sash.position = Vector3(0.0, 0.28, 0.0)
	pelvis.add_child(_sash)
	var sash_mesh := CylinderMesh.new()
	sash_mesh.top_radius = 0.295
	sash_mesh.bottom_radius = 0.295
	sash_mesh.height = 0.085
	sash_mesh.radial_segments = 20
	_add_mesh(_sash, "SashBand", sash_mesh, Vector3.ZERO, accent)
	for stripe_index in range(4):
		_add_box(pelvis, "SarongStripe%d" % stripe_index, Vector3(0.53, 0.035, 0.025), Vector3(0.0, -0.20 + stripe_index * 0.095, -0.345), accent.darkened(0.12))

	_add_box(pelvis, "SarongKnot", Vector3(0.15, 0.22, 0.09), Vector3(0.25, 0.25, -0.25), accent)
	match posmod(style_id, 6):
		1:
			_add_box(_torso, "Backpack", Vector3(0.38, 0.48, 0.22), Vector3(0.0, -0.04, 0.28), accent.darkened(0.18))
		2:
			_add_box(_torso, "ShoulderSash", Vector3(0.19, 0.59, 0.11), Vector3(-0.25, 0.02, -0.21), sarong.lightened(0.15))
		3:
			_add_box(_torso, "ShoulderGuard", Vector3(0.30, 0.16, 0.29), Vector3(0.36, 0.34, 0.0), accent)
		4:
			_add_sphere(_torso, "Pendant", 0.075, Vector3(0.0, -0.18, -0.32), accent)
		5:
			_add_box(_torso, "SleeveMark", Vector3(0.20, 0.18, 0.035), Vector3(-0.31, 0.18, -0.19), accent)

	_create_action_ring()

	_built = true



func _create_action_ring() -> void:
	_action_ring = MeshInstance3D.new()
	_action_ring.name = "AbilityRing"
	var ring_mesh := TorusMesh.new()
	ring_mesh.inner_radius = 0.58
	ring_mesh.outer_radius = 0.66
	ring_mesh.rings = 24
	ring_mesh.ring_segments = 8
	_action_ring.mesh = ring_mesh
	_action_ring.position = Vector3(0.0, 0.11, 0.0)
	_action_ring.visible = false
	_ring_material = StandardMaterial3D.new()
	_ring_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_ring_material.albedo_color = Color(0.35, 0.88, 1.0, 0.88)
	_ring_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_ring_material.emission_enabled = true
	_ring_material.emission = Color(0.12, 0.62, 1.0)
	_ring_material.emission_energy_multiplier = 1.6
	_action_ring.material_override = _ring_material
	_rig_root.add_child(_action_ring)


func _load_blender_model(profile: Dictionary) -> bool:
	var hero_id := str(profile.get("id", "")).to_lower()
	var model_path := "res://assets/characters/%s.glb" % hero_id
	if hero_id.is_empty() or not ResourceLoader.exists(model_path):
		return false
	var packed := load(model_path) as PackedScene
	if packed == null:
		push_warning("Blender hero asset could not be loaded: " + model_path)
		return false
	var instance := packed.instantiate() as Node3D
	if instance == null:
		push_warning("Blender hero asset has no Node3D root: " + model_path)
		return false
	instance.name = "BlenderHero_" + hero_id
	_rig_root.add_child(instance)
	_skeleton = _find_skeleton(instance)
	if _skeleton == null or _skeleton.get_bone_count() < 23:
		instance.queue_free()
		_skeleton = null
		return false
	_imported_model = instance
	_animation_player = _find_animation_player(instance)
	_uses_blender_model = true
	return true


func _find_skeleton(node: Node) -> Skeleton3D:
	if node is Skeleton3D:
		return node as Skeleton3D
	for child in node.get_children():
		var found := _find_skeleton(child)
		if found != null:
			return found
	return null


func _find_animation_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for child in node.get_children():
		var found := _find_animation_player(child)
		if found != null:
			return found
	return null


func has_blender_model() -> bool:
	return _uses_blender_model


func get_skeleton_bone_count() -> int:
	return _skeleton.get_bone_count() if is_instance_valid(_skeleton) else 0


func has_animated_sarong_cloth() -> bool:
	return is_instance_valid(_skeleton) and _skeleton.find_bone("sarong_tail") >= 0


func get_model_animation_names() -> PackedStringArray:
	return _animation_player.get_animation_list() if is_instance_valid(_animation_player) else PackedStringArray()


func _resolve_animation_name(clip_name: String) -> String:
	if not is_instance_valid(_animation_player):
		return ""
	for animation_name in _animation_player.get_animation_list():
		if str(animation_name).to_lower().ends_with(clip_name.to_lower()):
			return str(animation_name)
	return ""


func _play_imported_animation(clip_name: String, looped: bool) -> bool:
	var resolved := _resolve_animation_name(clip_name)
	if resolved.is_empty():
		return false
	var animation := _animation_player.get_animation(resolved)
	animation.loop_mode = Animation.LOOP_LINEAR if looped else Animation.LOOP_NONE
	if _active_animation != resolved:
		_animation_player.play(resolved, 0.32, 1.0)
		_active_animation = resolved
	elif not _animation_player.is_playing() and looped:
		_animation_player.play(resolved, 0.24, 1.0)
	return true


func _update_imported_animation(
	planar_speed: float,
	life_state: int,
	grounded: bool,
	vertical_speed: float,
	sprinting: bool,
	reviving: bool,
	swimming: bool,
	dodging: bool,
	guarding: bool,
	combo_step: int
) -> void:
	var desired := "Idle"
	var looped := true
	if life_state >= 2:
		desired = "Death"
	elif life_state == 1:
		desired = "Knockdown"
	elif dodging:
		desired = "Dodge"
	elif guarding:
		desired = "Guard"
	elif _victory_timer > 0.0:
		desired = "Victory"
	elif swimming:
		desired = "Swim" if planar_speed > 0.18 else "SwimIdle"
	elif reviving:
		desired = "Revive"
	elif _ultimate_timer > 0.0:
		desired = "Ultimate"
	elif _skill_timer > 0.0:
		desired = "Skill"
	elif _action_timer > 0.0:
		desired = "SarungAction" if combo_step == 1 else ("SarungCombo2" if combo_step == 2 else "SarungCombo3")
	elif _hit_timer > 0.0:
		desired = "Hit"
	elif _talk_timer > 0.0:
		desired = "Talk"
	elif not grounded and vertical_speed > 1.0:
		desired = "Jump"
	elif not grounded:
		desired = "Fall"
	elif _land_timer > 0.0:
		desired = "Land"
	elif planar_speed > 0.22:
		if sprinting:
			desired = "Sprint"
		elif planar_speed < 2.65:
			desired = "Walk"
		else:
			desired = "Run"
	if desired in ["SarungAction", "SarungCombo2", "SarungCombo3", "Dodge", "Skill", "Ultimate", "Hit", "Jump", "Land", "Victory", "Knockdown", "Death"]:
		looped = false
	if not _play_imported_animation(desired, looped):
		_drive_imported_rig(planar_speed, life_state)


func _drive_imported_rig(planar_speed: float, life_state: int) -> void:
	if not is_instance_valid(_skeleton):
		return
	var stride := sin(_phase) * clampf(planar_speed / 5.5, 0.0, 1.0)
	for bone_index in range(_skeleton.get_bone_count()):
		_skeleton.set_bone_pose_rotation(bone_index, Quaternion.IDENTITY)
	_set_bone_rotation("upper_arm.L", Vector3(stride * 0.65, 0.0, 0.0))
	_set_bone_rotation("upper_arm.R", Vector3(-stride * 0.65, 0.0, 0.0))
	_set_bone_rotation("thigh.L", Vector3(-stride * 0.6, 0.0, 0.0))
	_set_bone_rotation("thigh.R", Vector3(stride * 0.6, 0.0, 0.0))
	if life_state >= 1:
		_set_bone_rotation("spine", Vector3(0.0, 0.0, 0.75))


func _set_bone_rotation(bone_name: String, euler: Vector3) -> void:
	if not is_instance_valid(_skeleton):
		return
	var bone_index := _skeleton.find_bone(bone_name)
	if bone_index >= 0:
		_skeleton.set_bone_pose_rotation(bone_index, Quaternion.from_euler(euler))


func _update_ability_ring() -> void:
	if not is_instance_valid(_action_ring):
		return
	var ability_time := maxf(_skill_timer / 1.1, _ultimate_timer / 1.5)
	_action_ring.visible = ability_time > 0.01
	_action_ring.scale = Vector3.ONE * (1.0 + (1.0 - ability_time) * 0.9)
	var ring_color: Color = _ring_material.albedo_color
	ring_color.a = clampf(ability_time, 0.0, 0.88)
	_ring_material.albedo_color = ring_color

func _build_arm(parent: Node3D, label: String, x: float, skin: Color, sleeve: Color, accent: Color) -> Node3D:
	var shoulder := Node3D.new()
	shoulder.name = label
	shoulder.position = Vector3(x, 0.25, 0.0)
	parent.add_child(shoulder)
	_add_sphere(shoulder, "ShoulderJoint", 0.145, Vector3.ZERO, sleeve)
	_add_capsule(shoulder, "UpperArm", 0.115, 0.57, Vector3(0.0, -0.25, 0.0), sleeve)
	var elbow := Node3D.new()
	elbow.name = "Elbow"
	elbow.position = Vector3(0.0, -0.48, 0.0)
	shoulder.add_child(elbow)
	_add_sphere(elbow, "ElbowJoint", 0.095, Vector3.ZERO, skin)
	_add_capsule(elbow, "Forearm", 0.092, 0.48, Vector3(0.0, -0.20, 0.0), skin)
	_add_sphere(elbow, "Hand", 0.105, Vector3(0.0, -0.43, -0.015), skin)
	_add_box(elbow, "Cuff", Vector3(0.19, 0.10, 0.18), Vector3(0.0, -0.05, 0.0), accent)
	return shoulder


func _build_leg(parent: Node3D, label: String, x: float) -> Node3D:
	var hip := Node3D.new()
	hip.name = label
	hip.position = Vector3(x, -0.07, 0.0)
	parent.add_child(hip)
	_add_sphere(hip, "HipJoint", 0.145, Vector3.ZERO, Color(0.12, 0.15, 0.19))
	_add_capsule(hip, "Thigh", 0.135, 0.56, Vector3(0.0, -0.25, 0.0), Color(0.16, 0.19, 0.23))
	var knee := Node3D.new()
	knee.name = "Knee"
	knee.position = Vector3(0.0, -0.47, 0.0)
	hip.add_child(knee)
	_add_sphere(knee, "KneeJoint", 0.105, Vector3.ZERO, Color(0.16, 0.19, 0.23))
	_add_capsule(knee, "Shin", 0.105, 0.47, Vector3(0.0, -0.19, 0.0), Color(0.12, 0.15, 0.2))
	_add_box(knee, "Shoe", Vector3(0.25, 0.14, 0.39), Vector3(0.0, -0.42, -0.07), Color(0.055, 0.06, 0.07))
	return hip


func play_action_animation(combo_index: int = 1) -> void:
	_combo_step = clampi(combo_index, 1, 3)
	_action_timer = 0.82


func play_skill_animation() -> void:
	_skill_timer = 1.1


func play_ultimate_animation() -> void:
	_ultimate_timer = 1.5
	_skill_timer = maxf(_skill_timer, 0.75)


func play_hit_reaction() -> void:
	_hit_timer = 0.35


func play_death_animation() -> void:
	_active_animation = ""
	if is_instance_valid(_animation_player):
		_animation_player.stop()


func play_talk_animation(duration: float = 1.0) -> void:
	_talk_timer = maxf(0.2, duration)


func play_victory_animation(duration: float = 2.4) -> void:
	_victory_timer = maxf(0.5, duration)


func is_animation_active() -> bool:
	return (
		_action_timer > 0.0 or _skill_timer > 0.0 or _ultimate_timer > 0.0
		or _hit_timer > 0.0 or _talk_timer > 0.0 or _victory_timer > 0.0
	)


func _process(delta: float) -> void:
	if not _built or not is_instance_valid(_rig_root):
		return
	_action_timer = maxf(0.0, _action_timer - delta)
	_skill_timer = maxf(0.0, _skill_timer - delta)
	_ultimate_timer = maxf(0.0, _ultimate_timer - delta)
	_hit_timer = maxf(0.0, _hit_timer - delta)
	_talk_timer = maxf(0.0, _talk_timer - delta)
	_revive_timer = maxf(0.0, _revive_timer - delta)
	_victory_timer = maxf(0.0, _victory_timer - delta)
	_land_timer = maxf(0.0, _land_timer - delta)

	var actor := get_parent()
	var planar_speed := 0.0
	var vertical_speed := 0.0
	var grounded := true
	var life_state := 0
	var sprinting := false
	var reviving := false
	var swimming := false
	var dodging := false
	var guarding := false
	var combo_step := 1
	if actor is CharacterBody3D:
		var body := actor as CharacterBody3D
		planar_speed = Vector2(body.velocity.x, body.velocity.z).length()
		vertical_speed = body.velocity.y
		grounded = body.is_on_floor()
		life_state = int(actor.get("life_state"))
		sprinting = bool(actor.get("is_sprinting"))
		reviving = bool(actor.get("is_reviving"))
		swimming = bool(actor.get("is_swimming"))
		dodging = bool(actor.get("is_dodging"))
		guarding = bool(actor.get("is_guarding"))
		combo_step = int(actor.get("combo_step"))
		if _was_airborne and grounded:
			_land_timer = 0.42
		_was_airborne = not grounded

	if _uses_blender_model:
		_phase += delta * lerpf(2.3, 10.5, clampf(planar_speed / 7.2, 0.0, 1.0))
		_update_imported_animation(planar_speed, life_state, grounded, vertical_speed, sprinting, reviving, swimming, dodging, guarding, combo_step)
		_update_ability_ring()
		return

	_run_blend = move_toward(_run_blend, clampf(planar_speed / 5.5, 0.0, 1.0), delta * 8.0)
	_phase += delta * lerpf(2.3, 10.5, _run_blend)
	var stride := sin(_phase) * _run_blend
	var opposite_stride := sin(_phase + PI) * _run_blend
	var breathing := sin(_phase * 0.32) * 0.012
	var airborne := not grounded and vertical_speed > 0.6

	if life_state == 1:
		_rig_root.rotation.z = lerpf(_rig_root.rotation.z, 0.95, delta * 5.0)
	elif life_state == 2:
		_rig_root.rotation.z = lerpf(_rig_root.rotation.z, 1.25, delta * 7.0)
	else:
		_rig_root.rotation.z = lerpf(_rig_root.rotation.z, 0.0, delta * 7.0)

	_torso.position.y = 0.38 + breathing
	_torso.rotation.x = stride * 0.045 + (0.16 if airborne else 0.0)
	_torso.rotation.z = lerpf(_torso.rotation.z, 0.0, delta * 7.0)
	_head.rotation.y = sin(_phase * 0.23) * 0.035
	_head.rotation.x = -0.035 if airborne else 0.0

	var arm_swing := 0.72
	_arm_l.rotation.x = stride * arm_swing
	_arm_r.rotation.x = opposite_stride * arm_swing
	_arm_l.rotation.z = -0.07
	_arm_r.rotation.z = 0.07
	_torso.rotation.y = lerpf(_torso.rotation.y, 0.0, delta * 7.0)
	_leg_l.rotation.x = opposite_stride * 0.82
	_leg_r.rotation.x = stride * 0.82
	_knee_l.rotation.x = maxf(0.0, stride) * 0.72
	_knee_r.rotation.x = maxf(0.0, opposite_stride) * 0.72
	_sash.rotation.z = sin(_phase * 1.6) * 0.045 * _run_blend
	_sash.rotation.x = sin(_phase * 1.3) * 0.035

	if airborne:
		_arm_l.rotation.x -= 0.32
		_arm_r.rotation.x -= 0.32

	if _action_timer > 0.0:
		var attack_blend := sin((1.0 - _action_timer / 0.48) * PI)
		_arm_r.rotation.x += attack_blend * 1.85
		_arm_r.rotation.z -= attack_blend * 0.25
		_torso.rotation.y = attack_blend * -0.2
	elif guarding:
		_arm_l.rotation.x = lerpf(_arm_l.rotation.x, -0.95, delta * 12.0)
		_arm_r.rotation.x = lerpf(_arm_r.rotation.x, -0.95, delta * 12.0)
		_arm_l.rotation.z = lerpf(_arm_l.rotation.z, -0.38, delta * 12.0)
		_arm_r.rotation.z = lerpf(_arm_r.rotation.z, 0.38, delta * 12.0)
		_torso.rotation.x = lerpf(_torso.rotation.x, -0.08, delta * 10.0)
	elif _hit_timer > 0.0:
		_torso.rotation.z = sin(_hit_timer / 0.22 * PI) * 0.18

	if _skill_timer > 0.0:
		var skill_blend := sin((1.0 - _skill_timer / 0.85) * PI)
		_arm_l.rotation.z = -skill_blend * 0.95
		_arm_r.rotation.z = skill_blend * 0.95
		_arm_l.rotation.x -= skill_blend * 0.35
		_arm_r.rotation.x -= skill_blend * 0.35

	if _ultimate_timer > 0.0:
		var ultimate_blend := sin((1.0 - _ultimate_timer / 1.35) * PI)
		_arm_l.rotation.z = -ultimate_blend * 1.35
		_arm_r.rotation.z = ultimate_blend * 1.35
		_torso.scale = Vector3.ONE * (1.0 + ultimate_blend * 0.035)
	else:
		_torso.scale = Vector3.ONE

	var ability_time := maxf(_skill_timer / 0.85, _ultimate_timer / 1.35)
	_action_ring.visible = ability_time > 0.01
	_action_ring.scale = Vector3.ONE * (1.0 + (1.0 - ability_time) * 0.9)
	var ring_color: Color = _ring_material.albedo_color
	ring_color.a = clampf(ability_time, 0.0, 0.88)
	_ring_material.albedo_color = ring_color


func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.76
	return material


func _add_mesh(parent: Node3D, label: String, mesh_resource: Mesh, at: Vector3, color: Color) -> void:
	var instance := MeshInstance3D.new()
	instance.name = label
	instance.mesh = mesh_resource
	instance.position = at
	instance.material_override = _material(color)
	parent.add_child(instance)


func _add_capsule(parent: Node3D, label: String, radius: float, height: float, at: Vector3, color: Color) -> void:
	var mesh_resource := CapsuleMesh.new()
	mesh_resource.radius = radius
	mesh_resource.height = height
	var instance := MeshInstance3D.new()
	instance.name = label
	instance.mesh = mesh_resource
	instance.position = at
	instance.material_override = _material(color)
	parent.add_child(instance)


func _add_sphere(parent: Node3D, label: String, radius: float, at: Vector3, color: Color, shape_scale: Vector3 = Vector3.ONE) -> void:
	var mesh_resource := SphereMesh.new()
	mesh_resource.radius = radius
	mesh_resource.height = radius * 2.0
	var instance := MeshInstance3D.new()
	instance.name = label
	instance.mesh = mesh_resource
	instance.position = at
	instance.scale = shape_scale
	instance.material_override = _material(color)
	parent.add_child(instance)


func _add_box(parent: Node3D, label: String, dimensions: Vector3, at: Vector3, color: Color) -> void:
	var mesh_resource := BoxMesh.new()
	mesh_resource.size = dimensions
	_add_mesh(parent, label, mesh_resource, at, color)
