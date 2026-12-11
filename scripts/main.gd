extends Node3D

const ACTOR_SCRIPT = preload("res://scripts/player_actor.gd")
const ZONE_SCRIPT = preload("res://scripts/dynamic_safe_zone.gd")
const HUD_SCRIPT = preload("res://scripts/mobile_hud.gd")
const LOOT_SCRIPT = preload("res://scripts/loot_pickup.gd")

var local_player: PlayerActor
var teammate: PlayerActor
var opponents: Array[PlayerActor] = []
var safe_zone: DynamicSafeZone
var hud: MobileHUD
var active_mode: int = MatchRules.Mode.SQUAD
var bots_enabled: bool = true
var camera: Camera3D


func _ready() -> void:
	_build_environment()
	_build_arena()
	_spawn_characters()
	_build_safe_zone()
	_spawn_loot()
	_build_camera()
	_build_hud()
	_update_status()


func _process(delta: float) -> void:
	if is_instance_valid(local_player) and is_instance_valid(camera):
		var camera_target := local_player.global_position + Vector3(0.0, 7.0, 10.5)
		camera.global_position = camera.global_position.lerp(camera_target, minf(1.0, delta * 5.0))
		camera.look_at(local_player.global_position + Vector3(0.0, 1.0, 0.0), Vector3.UP)


func _build_environment() -> void:
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.43, 0.67, 0.82)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.72, 0.78, 0.82)
	environment.ambient_light_energy = 0.8
	world.environment = environment
	add_child(world)

	var sunlight := DirectionalLight3D.new()
	sunlight.rotation_degrees = Vector3(-48.0, -28.0, 0.0)
	sunlight.light_energy = 1.15
	sunlight.shadow_enabled = true
	add_child(sunlight)


func _build_arena() -> void:
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(160.0, 160.0)
	ground.mesh = plane
	ground.material_override = _material(Color(0.23, 0.42, 0.25))
	add_child(ground)

	var floor_body := StaticBody3D.new()
	floor_body.name = "IslandGroundCollision"
	var floor_shape := CollisionShape3D.new()
	var box_shape := BoxShape3D.new()
	box_shape.size = Vector3(160.0, 1.0, 160.0)
	floor_shape.shape = box_shape
	floor_shape.position.y = -0.55
	floor_body.add_child(floor_shape)
	add_child(floor_body)

	_add_building(Vector3(-15, 2.0, -13), Vector3(11, 4, 9), Color(0.75, 0.66, 0.48))
	_add_building(Vector3(17, 2.2, -12), Vector3(10, 4.4, 10), Color(0.72, 0.76, 0.68))
	_add_building(Vector3(-17, 1.8, 15), Vector3(9, 3.6, 8), Color(0.77, 0.61, 0.43))
	_add_building(Vector3(18, 2.1, 16), Vector3(12, 4.2, 8), Color(0.62, 0.7, 0.74))
	_add_building(Vector3(0, 1.5, -28), Vector3(14, 3, 7), Color(0.68, 0.57, 0.46))

	_add_tree(Vector3(-31, 0, -8))
	_add_tree(Vector3(-28, 0, 18))
	_add_tree(Vector3(31, 0, -20))
	_add_tree(Vector3(29, 0, 22))
	_add_tree(Vector3(0, 0, 34))
	_add_tree(Vector3(-42, 0, 34))
	_add_tree(Vector3(42, 0, -36))

	var road := MeshInstance3D.new()
	var road_mesh := BoxMesh.new()
	road_mesh.size = Vector3(7.0, 0.08, 94.0)
	road.mesh = road_mesh
	road.position = Vector3(0.0, 0.045, 0.0)
	road.material_override = _material(Color(0.27, 0.29, 0.3))
	add_child(road)


func _add_building(at: Vector3, dimensions: Vector3, color: Color) -> void:
	var body := StaticBody3D.new()
	body.position = at
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = dimensions
	collision.shape = shape
	body.add_child(collision)

	var mesh_node := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	mesh_node.mesh = mesh
	mesh_node.material_override = _material(color)
	body.add_child(mesh_node)

	var roof := MeshInstance3D.new()
	var roof_mesh := BoxMesh.new()
	roof_mesh.size = Vector3(dimensions.x + 0.6, 0.3, dimensions.z + 0.6)
	roof.mesh = roof_mesh
	roof.position.y = dimensions.y * 0.5 + 0.12
	roof.material_override = _material(Color(0.34, 0.19, 0.13))
	body.add_child(roof)
	add_child(body)


func _add_tree(at: Vector3) -> void:
	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.3
	trunk_mesh.bottom_radius = 0.42
	trunk_mesh.height = 3.8
	trunk.mesh = trunk_mesh
	trunk.position = at + Vector3(0, 1.9, 0)
	trunk.material_override = _material(Color(0.34, 0.22, 0.12))
	add_child(trunk)

	for offset in [Vector3(0, 3.9, 0), Vector3(1.0, 3.4, 0), Vector3(-0.9, 3.5, 0.2), Vector3(0, 3.45, 0.9)]:
		var leaves := MeshInstance3D.new()
		var leaf_mesh := SphereMesh.new()
		leaf_mesh.radius = 1.45
		leaf_mesh.height = 2.1
		leaves.mesh = leaf_mesh
		leaves.position = at + offset
		leaves.material_override = _material(Color(0.12, 0.38, 0.19))
		add_child(leaves)


func _spawn_characters() -> void:
	local_player = ACTOR_SCRIPT.new()
	local_player.setup(
		"BIMA",
		0,
		active_mode,
		true,
		false,
		Color(0.12, 0.34, 0.72),
		Color(0.77, 0.12, 0.12),
		Color(0.97, 0.72, 0.22),
		Color(0.08, 0.055, 0.04)
	)
	local_player.position = Vector3(0, 0, 4)
	add_child(local_player)

	teammate = ACTOR_SCRIPT.new()
	teammate.setup(
		"SARI",
		0,
		active_mode,
		false,
		false,
		Color(0.83, 0.33, 0.13),
		Color(0.25, 0.2, 0.64),
		Color(0.95, 0.77, 0.36),
		Color(0.12, 0.07, 0.045)
	)
	teammate.position = Vector3(4, 0, 5)
	add_child(teammate)

	var bot_a := _create_opponent("Raka • Bot", Vector3(10, 0, -4), Color(0.24, 0.48, 0.36), Color(0.2, 0.12, 0.1))
	var bot_b := _create_opponent("Naya • Bot", Vector3(-11, 0, 3), Color(0.54, 0.28, 0.64), Color(0.84, 0.38, 0.16))
	opponents.append(bot_a)
	opponents.append(bot_b)


func _create_opponent(label: String, at: Vector3, primary: Color, sarong: Color) -> PlayerActor:
	var actor: PlayerActor = ACTOR_SCRIPT.new()
	actor.setup(label, 1, active_mode, false, true, primary, sarong, Color(0.9, 0.7, 0.25), Color(0.07, 0.05, 0.04))
	actor.position = at
	actor.set_ai_target(local_player)
	actor.set_bot_active(bots_enabled)
	add_child(actor)
	return actor


func _build_safe_zone() -> void:
	safe_zone = ZONE_SCRIPT.new()
	safe_zone.name = "Dynamic Safe Zone"
	safe_zone.position = Vector3.ZERO
	add_child(safe_zone)


func _spawn_loot() -> void:
	_create_loot("medical-kit", "Kotak P3K", 60.0, Color(0.95, 0.28, 0.3), Vector3(3, 0, 0))
	_create_loot("bandage", "Perban", 20.0, Color(0.88, 0.9, 0.9), Vector3(-3, 0, -2))
	_create_loot("water-bottle", "Wadah Air", 15.0, Color(0.2, 0.65, 0.95), Vector3(0, 0, -6))
	_create_loot("compass", "Kompas", 0.0, Color(0.95, 0.75, 0.2), Vector3(7, 0, 8))
	_create_loot("binoculars", "Teropong Pengamatan", 0.0, Color(0.6, 0.72, 0.76), Vector3(-9, 0, 9))
	_create_loot("signal-marker", "Penanda Lokasi", 0.0, Color(0.25, 0.85, 0.72), Vector3(14, 0, 5))
	_create_loot("hand-fan", "Kipas Tradisional", 0.0, Color(0.95, 0.52, 0.24), Vector3(-14, 0, -4))
	_create_loot("folding-mat", "Tikar Lipat", 0.0, Color(0.55, 0.34, 0.18), Vector3(5, 0, -17))
	_create_loot("woven-protector", "Pelindung Anyaman", 0.0, Color(0.65, 0.46, 0.25), Vector3(-5, 0, 18))
	_create_loot("backpack", "Tas Tambahan", 0.0, Color(0.24, 0.3, 0.35), Vector3(16, 0, -18))


func _create_loot(item_id: String, label: String, healing: float, color: Color, at: Vector3) -> void:
	var loot: LootPickup = LOOT_SCRIPT.new()
	loot.configure(item_id, label, healing, color)
	loot.position = at
	add_child(loot)


func _build_camera() -> void:
	camera = Camera3D.new()
	camera.name = "FollowCamera"
	camera.current = true
	camera.position = Vector3(0, 7, 14)
	camera.fov = 72.0
	add_child(camera)
	camera.look_at(local_player.global_position + Vector3(0, 1, 0), Vector3.UP)


func _build_hud() -> void:
	hud = HUD_SCRIPT.new()
	add_child(hud)
	hud.movement_changed.connect(local_player.set_mobile_input)
	hud.action_pressed.connect(local_player.perform_action)
	hud.revive_pressed.connect(_try_revive)
	hud.item_pressed.connect(_use_item)
	hud.mode_selected.connect(_change_mode)
	hud.bots_toggled.connect(_toggle_bots)
	local_player.stats_changed.connect(func(_actor: PlayerActor) -> void: _update_status())
	local_player.action_feedback.connect(func(_actor: PlayerActor, message: String) -> void: hud.show_message(message))
	for opponent in opponents:
		opponent.action_feedback.connect(func(_actor: PlayerActor, message: String) -> void: hud.show_message(message))


func _try_revive() -> void:
	if active_mode == MatchRules.Mode.SOLO:
		hud.show_message("Mode Solo tidak memiliki revive")
	elif teammate.life_state == PlayerActor.LifeState.KNOCKED_DOWN:
		if local_player.try_revive(teammate):
			hud.show_message("Proses revive dimulai: 6 detik")
		else:
			hud.show_message("Dekati rekan tim untuk revive")
	else:
		hud.show_message("Rekan tim belum knockdown")


func _use_item() -> void:
	if not local_player.use_healing_item():
		hud.show_message("Tidak ada item pemulihan yang bisa digunakan")


func _change_mode(mode: int) -> void:
	active_mode = mode
	local_player.match_mode = mode
	teammate.match_mode = mode
	teammate.visible = mode != MatchRules.Mode.SOLO
	for opponent in opponents:
		opponent.match_mode = mode
	_update_status()
	hud.show_message("Mode pertandingan: " + MatchRules.mode_name(mode))


func _toggle_bots(enabled: bool) -> void:
	bots_enabled = enabled
	for opponent in opponents:
		opponent.set_bot_active(enabled)
	hud.show_message("Bot " + ("diaktifkan" if enabled else "dinonaktifkan"))


func _update_status() -> void:
	if not is_instance_valid(hud) or not is_instance_valid(local_player):
		return
	var visible_count := 1
	if teammate.visible:
		visible_count += 1
	for opponent in opponents:
		if opponent.visible:
			visible_count += 1
	hud.set_status(
		"PERANG SARUNG  |  %s\n%s  |  Pemain demo: %d  |  Target match: %d" % [
			MatchRules.mode_name(active_mode),
			local_player.get_status_text(),
			visible_count,
			MatchRules.MAX_PLAYERS
		]
	)


func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.88
	return material
