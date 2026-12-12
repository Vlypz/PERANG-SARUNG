extends Node3D

const ACTOR_SCRIPT = preload("res://scripts/player_actor.gd")
const ZONE_SCRIPT = preload("res://scripts/dynamic_safe_zone.gd")
const HUD_SCRIPT = preload("res://scripts/mobile_hud.gd")
const LOOT_SCRIPT = preload("res://scripts/loot_pickup.gd")
const VEHICLE_SCRIPT = preload("res://scripts/vehicle_actor.gd")
const AUDIO_SCRIPT = preload("res://scripts/procedural_audio.gd")
const WORLD_ASSETS = preload("res://scripts/world_asset_library.gd")
const WATER_VOLUME_SCRIPT = preload("res://scripts/water_volume.gd")
const DOOR_SCRIPT = preload("res://scripts/door_interactable.gd")
const GRASS_SHADER = preload("res://shaders/wind_grass.gdshader")
const WATER_SHADER = preload("res://shaders/water_surface.gdshader")
const WEATHER_SCRIPT = preload("res://scripts/world_weather.gd")
const SUPPLY_DROP_SCRIPT = preload("res://scripts/supply_drop.gd")
const VILLAGE_NPC_SCRIPT = preload("res://scripts/village_npc.gd")

var local_player: PlayerActor
var all_actors: Array[PlayerActor] = []
var safe_zone: DynamicSafeZone
var vehicles: Array[RideableVehicle] = []
var hud: MobileHUD
var active_mode: int = MatchRules.Mode.SQUAD
var bots_enabled: bool = true
var match_target_size: int = MatchRules.MAX_PLAYERS
var bot_difficulty: int = 1
var selected_loadout_id: String = "medical-kit"
var settings_data: Dictionary = {}
var camera_sensitivity: float = 0.004
var sunlight: DirectionalLight3D
var _world_environment: Environment
var _sky_material: PanoramaSkyMaterial
var _world_clock_seconds: float = 140.0
var _world_cycle_seconds: float = 600.0
var _world_update_timer: float = 0.0
var _world_daylight: float = 0.45
var game_audio: ProceduralAudio
var camera: Camera3D
var camera_yaw: float = 0.0
var camera_pitch: float = 0.28
var match_started := false
var match_finished := false
var match_time := 0.0
var ai_update_timer := 0.0
var kills := 0
var alive_count := 0
var profile_data: Dictionary = {}
var selected_character: Dictionary = {}
var _selected_character_index: int = 0
var _district_markers: Array[Label3D] = []
var _building_asset_index: int = 0
var _grass_material: ShaderMaterial
var _grass_instance: MultiMeshInstance3D
var _interior_scene: PackedScene
var world_weather: WorldWeather
var _supply_drop_count: int = 0
var _next_supply_drop_time: float = 70.0
var _supply_drop_warning_sent: bool = false
var _village_population: Node3D
var _village_npcs: Array[Node3D] = []
var _population_update_timer: float = 0.0


func _ready() -> void:
	randomize()
	profile_data = LocalProfile.load_data()
	settings_data = LocalSettings.load_data()
	_interior_scene = load("res://assets/interiors/rumah_nusantara.glb") as PackedScene
	_build_environment()
	world_weather = WEATHER_SCRIPT.new()
	world_weather.name = "NusantaraWeather"
	add_child(world_weather)
	world_weather.configure(_world_environment, sunlight)
	game_audio = AUDIO_SCRIPT.new()
	add_child(game_audio)
	_apply_local_settings(settings_data)
	_build_nusantara_map()
	_build_map_details()
	_spawn_village_population()
	_build_imported_vegetation()
	_build_road_asset_props()
	_build_dynamic_grass()
	_spawn_vehicles()
	_build_camera()
	_build_hud()
	hud.update_profile(profile_data)
	_update_status()


func _process(delta: float) -> void:
	_update_world_cycle(delta)
	_update_grass_reaction()
	if is_instance_valid(world_weather):
		var weather_focus := local_player.global_position if is_instance_valid(local_player) else Vector3.ZERO
		world_weather.update_weather(delta, _world_daylight, weather_focus)
	_update_village_population(delta)
	if not match_started or match_finished:
		return
	match_time += delta
	_update_supply_drop_event()
	ai_update_timer -= delta
	if ai_update_timer <= 0.0:
		ai_update_timer = 0.8
		_refresh_bot_targets()
	_update_match_state()
	_update_status()
	_update_camera(delta)


func _build_environment() -> void:
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	var sky_material := PanoramaSkyMaterial.new()
	sky_material.panorama = load("res://assets/world/sky/kloppenheim_02_puresky_2k.hdr") as Texture2D
	var sky := Sky.new()
	sky.sky_material = sky_material
	environment.background_mode = Environment.BG_SKY
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.ambient_light_color = Color(0.78, 0.82, 0.86)
	environment.ambient_light_energy = 0.95
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.62, 0.75, 0.79)
	environment.fog_density = 0.0008
	world.environment = environment
	_world_environment = environment
	_sky_material = sky_material
	add_child(world)
	sunlight = DirectionalLight3D.new()
	sunlight.rotation_degrees = Vector3(-48.0, -28.0, 0.0)
	sunlight.light_energy = 1.2
	sunlight.shadow_enabled = true
	add_child(sunlight)


func _build_nusantara_map() -> void:
	_add_ground(Vector3(0, -0.55, 0), Vector3(320, 1, 320), Color(0.23, 0.42, 0.25), "Pulau Nusantara")
	_add_ground(Vector3(0, -0.38, 153), Vector3(320, 0.3, 16), Color(0.83, 0.72, 0.48), "Pantai")
	_add_ground(Vector3(-115, -0.35, -75), Vector3(65, 0.25, 70), Color(0.31, 0.48, 0.25), "Sawah")
	_add_ground(Vector3(105, -0.34, 88), Vector3(72, 0.25, 68), Color(0.27, 0.42, 0.22), "Hutan")

	_add_road(Vector3(0, 0.02, 0), Vector3(9, 0.08, 270))
	_add_road(Vector3(0, 0.025, -28), Vector3(245, 0.08, 8))
	_add_road(Vector3(-58, 0.03, 38), Vector3(8, 0.08, 210))
	_add_road(Vector3(62, 0.03, 36), Vector3(8, 0.08, 210))

	# Kampung Nusantara — western district.
	for i in range(9):
		var x := -104.0 + float(i % 3) * 21.0
		var z := -28.0 + float(i / 3) * 22.0
		_add_house(Vector3(x, 0, z), Color(0.72, 0.58, 0.39), i % 2 == 0)

	# Town and market — north-east.
	for i in range(8):
		var x := 45.0 + float(i % 4) * 19.0
		var z := -105.0 + float(i / 4) * 22.0
		_add_building(Vector3(x, 0, z), Vector3(13, randf_range(7, 11), 13), Color(0.66, 0.71, 0.72), true)
	for i in range(8):
		var x := 39.0 + float(i % 4) * 20.0
		var z := -57.0 + float(i / 4) * 17.0
		_add_building(Vector3(x, 0, z), Vector3(13, 8.0 + float(i % 3), 13), Color(0.62, 0.68, 0.7), true)
	_add_market_stalls(Vector3(-12, 0, -70))

	# Rice fields, plantation and village details.
	for i in range(8):
		var x := -145.0 + float(i % 4) * 17.0
		var z := -118.0 + float(i / 4) * 24.0
		_add_rice_patch(Vector3(x, 0, z))
	for i in range(18):
		var x := randf_range(-145.0, 145.0)
		var z := randf_range(-140.0, 130.0)
		if absf(x) < 18.0 or absf(z) < 16.0:
			continue
		_add_tree(Vector3(x, 0, z))

	# Industrial zone — south-east.
	for i in range(5):
		_add_building(Vector3(75 + i * 18, 0, 75), Vector3(15, 8, 18), Color(0.48, 0.52, 0.55), true)
	_add_cylinder_prop(Vector3(125, 0, 105), 5.0, 12.0, Color(0.55, 0.58, 0.6))
	_add_cylinder_prop(Vector3(140, 0, 105), 5.0, 12.0, Color(0.55, 0.58, 0.6))

	# Coastal houses and low hills.
	for i in range(5):
		_add_house(Vector3(-65 + i * 28, 0, 112), Color(0.72, 0.55, 0.38), true)
	_add_hill(Vector3(-112, -2, 70), Vector3(28, 15, 30))
	_add_hill(Vector3(115, -2, -18), Vector3(34, 19, 42))

	_add_district_marker("KAMPUNG NUSANTARA", Vector3(-105, 5, -6))
	_add_district_marker("PASAR RAKYAT", Vector3(-10, 5, -74))
	_add_district_marker("KOTA PESISIR", Vector3(82, 5, -93))
	_add_district_marker("SAWAH HIJAU", Vector3(-122, 4, -135))
	_add_district_marker("HUTAN TROPIS", Vector3(110, 4, 83))
	_add_district_marker("KAWASAN INDUSTRI", Vector3(106, 5, 65))
	_add_city_plaza()


func _add_city_plaza() -> void:
	var plaza := MeshInstance3D.new()
	plaza.name = "KotaConcretePlaza"
	var mesh := PlaneMesh.new()
	mesh.size = Vector2(58.0, 42.0)
	plaza.mesh = mesh
	plaza.position = Vector3(78.0, -0.018, -74.0)
	var material := WORLD_ASSETS.make_pbr_material("concrete", 4.0)
	plaza.material_override = material if material != null else _material(Color(0.48, 0.5, 0.49))
	add_child(plaza)


func _build_map_details() -> void:
	var detail_layer := Node3D.new()
	detail_layer.name = "NusantaraWorldDetails"
	detail_layer.add_to_group("map_detail_layer")
	add_child(detail_layer)

	# River and sea use the same animated surface and swim volume.
	_add_water_volume(detail_layer, "KaliNusantara", Vector3(-37.0, 0.035, 28.0), Vector2(13.0, 142.0), Vector3(13.0, 3.8, 142.0))
	_add_water_volume(detail_layer, "LautNusantara", Vector3(0.0, 0.04, 171.0), Vector2(320.0, 28.0), Vector3(320.0, 4.0, 28.0))
	for bank_side in [-1.0, 1.0]:
		for index in range(18):
			var stone := MeshInstance3D.new()
			var stone_mesh := SphereMesh.new()
			stone_mesh.radius = randf_range(0.32, 0.72)
			stone_mesh.height = randf_range(0.3, 0.7)
			stone.mesh = stone_mesh
			stone.scale = Vector3(1.5, 0.55, 0.8)
			stone.position = Vector3(-37.0 + bank_side * randf_range(6.9, 8.0), 0.05, -40.0 + index * 4.0)
			stone.material_override = _material(Color(0.37, 0.4, 0.36))
			detail_layer.add_child(stone)

	for bridge_z in [-22.0, 43.0, 101.0]:
		_add_detail_box(detail_layer, "JembatanKampung", Vector3(18.0, 0.42, 5.2), Vector3(-37.0, 0.22, bridge_z), Color(0.42, 0.27, 0.16))
		for rail_side in [-1.0, 1.0]:
			_add_detail_box(detail_layer, "BridgeRail", Vector3(18.0, 0.18, 0.16), Vector3(-37.0, 0.72, bridge_z + rail_side * 2.35), Color(0.28, 0.19, 0.13))
		for plank_index in range(12):
			_add_detail_box(detail_layer, "BridgePlank", Vector3(0.16, 0.035, 4.4), Vector3(-45.3 + plank_index * 1.5, 0.45, bridge_z), Color(0.64, 0.46, 0.27))

	# Fences divide the village gardens and rice plots without blocking movement.
	for fence_z in [-48.0, 22.0]:
		_add_detail_box(detail_layer, "VillageFenceRail", Vector3(54.0, 0.13, 0.16), Vector3(-101.0, 0.82, fence_z), Color(0.43, 0.29, 0.17))
		_add_detail_box(detail_layer, "VillageFenceRail", Vector3(54.0, 0.13, 0.16), Vector3(-101.0, 0.42, fence_z), Color(0.43, 0.29, 0.17))
		for post_index in range(13):
			_add_detail_box(detail_layer, "VillageFencePost", Vector3(0.18, 1.05, 0.2), Vector3(-128.0 + post_index * 4.5, 0.52, fence_z), Color(0.33, 0.22, 0.13))

	# Warm street furniture and signboards give the market and town scale.
	for lamp_position in [
		Vector3(-18.0, 0.0, -78.0), Vector3(12.0, 0.0, -78.0),
		Vector3(55.0, 0.0, -92.0), Vector3(92.0, 0.0, -92.0),
		Vector3(52.0, 0.0, -18.0), Vector3(72.0, 0.0, 16.0)
	]:
		_add_street_lamp(detail_layer, lamp_position)
	_add_detail_box(detail_layer, "MarketBench", Vector3(3.0, 0.18, 0.55), Vector3(-3.0, 0.72, -58.0), Color(0.39, 0.24, 0.13))
	_add_detail_box(detail_layer, "MarketCrateA", Vector3(0.9, 0.9, 0.9), Vector3(8.0, 0.48, -64.0), Color(0.55, 0.34, 0.16))
	_add_detail_box(detail_layer, "MarketCrateB", Vector3(0.8, 0.7, 0.8), Vector3(9.0, 0.38, -64.0), Color(0.62, 0.43, 0.22))

	# Coastal pier, boat, palms and shoreline rocks.
	_add_detail_box(detail_layer, "CoastalPier", Vector3(26.0, 0.42, 7.0), Vector3(42.0, 0.25, 145.0), Color(0.43, 0.3, 0.19))
	for pier_index in range(7):
		_add_detail_box(detail_layer, "PierPlank", Vector3(0.13, 0.04, 6.8), Vector3(30.0 + pier_index * 4.0, 0.49, 145.0), Color(0.67, 0.5, 0.31))
	for pier_side in [-1.0, 1.0]:
		for post_index in range(5):
			_add_cylinder_detail(detail_layer, Vector3(30.0 + post_index * 6.0, 0.0, 145.0 + pier_side * 3.0), 0.16, 1.35, Color(0.29, 0.2, 0.13))
	_add_detail_box(detail_layer, "FishingBoatHull", Vector3(7.0, 0.55, 1.65), Vector3(61.0, 0.22, 149.0), Color(0.24, 0.3, 0.32))
	_add_detail_box(detail_layer, "FishingBoatSeat", Vector3(1.3, 0.55, 1.3), Vector3(61.0, 0.72, 149.0), Color(0.72, 0.42, 0.18))
	for palm_x in [-122.0, -92.0, -62.0, 92.0, 118.0, 140.0]:
		_add_palm(detail_layer, Vector3(palm_x, 0.0, 132.0 + randf_range(-7.0, 5.0)))

	# Street furniture and district-specific landmarks.
	for bench_at in [Vector3(-94.0, 0.0, -16.0), Vector3(67.0, 0.0, -72.0), Vector3(34.0, 0.0, 24.0)]:
		_add_detail_box(detail_layer, "KampungBench", Vector3(2.8, 0.18, 0.52), bench_at + Vector3(0, 0.72, 0), Color(0.4, 0.25, 0.13))
		for leg_x in [-1.0, 1.0]:
			_add_detail_box(detail_layer, "BenchLeg", Vector3(0.15, 0.72, 0.18), bench_at + Vector3(leg_x, 0.36, 0), Color(0.25, 0.19, 0.13))
	_add_detail_box(detail_layer, "MarketSignBoard", Vector3(8.0, 1.2, 0.18), Vector3(-11.0, 4.0, -74.0), Color(0.18, 0.28, 0.22))
	_add_detail_box(detail_layer, "TownBusStopRoof", Vector3(6.0, 0.22, 2.6), Vector3(112.0, 2.8, -56.0), Color(0.26, 0.35, 0.38))
	for post_x in [-2.5, 2.5]:
		_add_cylinder_detail(detail_layer, Vector3(112.0 + post_x, 0.0, -56.0), 0.08, 2.8, Color(0.2, 0.25, 0.28))
	_add_detail_box(detail_layer, "BusStopBench", Vector3(4.2, 0.16, 0.48), Vector3(112.0, 0.72, -56.0), Color(0.38, 0.27, 0.18))

	# Rice-field irrigation and walking paths add useful visual landmarks.
	for channel_z in [-130.0, -106.0]:
		_add_detail_box(detail_layer, "RiceIrrigationChannel", Vector3(68.0, 0.12, 0.7), Vector3(-112.0, 0.045, channel_z), Color(0.12, 0.38, 0.42))
	for path_z in [-142.0, -94.0]:
		_add_detail_box(detail_layer, "RiceFieldPath", Vector3(70.0, 0.12, 1.3), Vector3(-112.0, 0.08, path_z), Color(0.53, 0.43, 0.28))
	_add_detail_box(detail_layer, "ScarecrowBody", Vector3(0.18, 1.8, 0.18), Vector3(-116.0, 1.0, -119.0), Color(0.35, 0.24, 0.14))
	_add_detail_box(detail_layer, "ScarecrowArms", Vector3(2.0, 0.14, 0.15), Vector3(-116.0, 1.5, -119.0), Color(0.35, 0.24, 0.14))
	_add_detail_box(detail_layer, "ScarecrowHat", Vector3(0.8, 0.15, 0.7), Vector3(-116.0, 2.1, -119.0), Color(0.3, 0.24, 0.12))

	# Beach umbrellas and a small coastal service kiosk.
	var umbrella_colors: Array[Color] = [Color(0.82, 0.26, 0.18), Color(0.88, 0.78, 0.4), Color(0.2, 0.48, 0.58), Color(0.82, 0.82, 0.75)]
	for umbrella_index in range(4):
		var umbrella_at := Vector3(-62.0 + umbrella_index * 35.0, 0.0, 150.0)
		_add_cylinder_detail(detail_layer, umbrella_at, 0.07, 2.8, Color(0.42, 0.34, 0.22))
		var canopy := MeshInstance3D.new()
		var canopy_mesh := SphereMesh.new()
		canopy_mesh.radius = 1.7
		canopy_mesh.height = 0.62
		canopy.mesh = canopy_mesh
		canopy.scale = Vector3(1.0, 0.48, 1.0)
		canopy.position = umbrella_at + Vector3(0.0, 2.72, 0.0)
		canopy.material_override = _material(umbrella_colors[umbrella_index])
		detail_layer.add_child(canopy)
	_add_detail_box(detail_layer, "BeachKiosk", Vector3(6.0, 2.6, 4.0), Vector3(116.0, 1.3, 139.0), Color(0.7, 0.51, 0.31))
	_add_detail_box(detail_layer, "BeachKioskAwning", Vector3(7.0, 0.24, 4.8), Vector3(116.0, 2.78, 139.0), Color(0.8, 0.33, 0.18))

	# Low-cost grass clusters soften open ground around villages and road edges.
	for grass_index in range(72):
		var grass_x := randf_range(-146.0, 146.0)
		var grass_z := randf_range(-142.0, 137.0)
		if absf(grass_x) < 20.0 or absf(grass_z) < 17.0:
			continue
		_add_grass_tuft(detail_layer, Vector3(grass_x, 0.0, grass_z))


func _add_grass_tuft(parent: Node3D, at: Vector3) -> void:
	var grass_material := _material(Color(0.19, randf_range(0.35, 0.48), 0.18))
	for blade_index in range(3):
		var blade := MeshInstance3D.new()
		var blade_mesh := CapsuleMesh.new()
		blade_mesh.radius = 0.045
		blade_mesh.height = randf_range(0.42, 0.78)
		blade.mesh = blade_mesh
		blade.position = at + Vector3(randf_range(-0.12, 0.12), blade_mesh.height * 0.48, randf_range(-0.12, 0.12))
		blade.rotation_degrees = Vector3(randf_range(-12.0, 12.0), randf_range(0.0, 360.0), randf_range(-20.0, 20.0))
		blade.material_override = grass_material
		parent.add_child(blade)


func _add_detail_box(parent: Node3D, label: String, dimensions: Vector3, at: Vector3, color: Color) -> void:
	var prop := MeshInstance3D.new()
	prop.name = label
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	prop.mesh = mesh
	prop.position = at
	prop.material_override = _material(color)
	parent.add_child(prop)


func _add_cylinder_detail(parent: Node3D, at: Vector3, radius: float, height: float, color: Color) -> void:
	var prop := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	prop.mesh = mesh
	prop.position = at + Vector3(0.0, height * 0.5, 0.0)
	prop.material_override = _material(color)
	parent.add_child(prop)


func _add_street_lamp(parent: Node3D, at: Vector3) -> void:
	_add_cylinder_detail(parent, at, 0.09, 4.4, Color(0.2, 0.23, 0.23))
	_add_detail_box(parent, "LampArm", Vector3(0.9, 0.09, 0.09), at + Vector3(0.38, 4.25, 0.0), Color(0.2, 0.23, 0.23))
	var lamp := MeshInstance3D.new()
	var lamp_mesh := SphereMesh.new()
	lamp_mesh.radius = 0.24
	lamp_mesh.height = 0.35
	lamp.mesh = lamp_mesh
	lamp.position = at + Vector3(0.72, 4.12, 0.0)
	var lamp_material := StandardMaterial3D.new()
	lamp_material.albedo_color = Color(1.0, 0.79, 0.42)
	lamp_material.emission_enabled = true
	lamp_material.emission = Color(1.0, 0.56, 0.2)
	lamp_material.emission_energy_multiplier = 1.5
	lamp.material_override = lamp_material
	parent.add_child(lamp)


func _add_palm(parent: Node3D, at: Vector3) -> void:
	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.17
	trunk_mesh.bottom_radius = 0.31
	trunk_mesh.height = 7.0
	trunk.mesh = trunk_mesh
	trunk.position = at + Vector3(0.0, 3.5, 0.0)
	trunk.material_override = _material(Color(0.42, 0.29, 0.17))
	parent.add_child(trunk)
	for frond_index in range(8):
		var angle := TAU * float(frond_index) / 8.0
		var frond := MeshInstance3D.new()
		var frond_mesh := CapsuleMesh.new()
		frond_mesh.radius = 0.085
		frond_mesh.height = 3.7
		frond.mesh = frond_mesh
		frond.position = at + Vector3(cos(angle) * 1.05, 6.45, sin(angle) * 1.05)
		frond.rotation = Vector3(-0.82, angle, 0.58)
		frond.material_override = _material(Color(0.13, 0.39, 0.2))
		parent.add_child(frond)
	for coconut_index in range(4):
		var coconut := MeshInstance3D.new()
		var coconut_mesh := SphereMesh.new()
		coconut_mesh.radius = 0.18
		coconut_mesh.height = 0.3
		coconut.mesh = coconut_mesh
		var coconut_angle := TAU * float(coconut_index) / 4.0
		coconut.position = at + Vector3(cos(coconut_angle) * 0.28, 6.35, sin(coconut_angle) * 0.28)
		coconut.material_override = _material(Color(0.37, 0.25, 0.12))
		parent.add_child(coconut)


func _add_ground(at: Vector3, dimensions: Vector3, color: Color, object_name: String) -> void:
	var body := StaticBody3D.new()
	body.name = object_name
	body.position = at
	var shape_node := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = dimensions
	shape_node.shape = shape
	body.add_child(shape_node)
	var mesh_node := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = dimensions
	mesh_node.mesh = box
	var ground_material: StandardMaterial3D = null
	if object_name == "Pulau Nusantara" or object_name == "Sawah":
		ground_material = WORLD_ASSETS.make_pbr_material("grass", 13.0)
	elif object_name == "Pantai" or object_name == "Hutan":
		ground_material = WORLD_ASSETS.make_pbr_material("ground", 5.0)
	mesh_node.material_override = ground_material if ground_material != null else _material(color)
	body.add_child(mesh_node)
	add_child(body)


func _add_road(at: Vector3, dimensions: Vector3) -> void:
	var road := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	road.mesh = mesh
	road.position = at
	var road_kind := "road" if maxf(dimensions.x, dimensions.z) > 100.0 else "asphalt"
	var road_material := WORLD_ASSETS.make_pbr_material(road_kind, 7.0)
	road.material_override = road_material if road_material != null else _material(Color(0.25, 0.28, 0.29))
	add_child(road)


func _add_building(at: Vector3, dimensions: Vector3, color: Color, use_imported_asset: bool = false) -> void:
	var body := StaticBody3D.new()
	body.position = at + Vector3(0, dimensions.y * 0.5, 0)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = dimensions
	collision.shape = shape
	body.add_child(collision)
	add_child(body)
	if use_imported_asset:
		body.add_to_group("imported_city_buildings")
		var imported := WORLD_ASSETS.spawn_model(body, WORLD_ASSETS.building_path(_building_asset_index), Vector3.ZERO, 1.0)
		_building_asset_index += 1
		if imported != null:
			_fit_imported_model(imported, dimensions)
		else:
			_add_procedural_building_visual(body, dimensions, color)
	else:
		_add_procedural_building_visual(body, dimensions, color)


func _add_procedural_building_visual(body: StaticBody3D, dimensions: Vector3, color: Color) -> void:
	var mesh_node := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	mesh_node.mesh = mesh
	var wall_material := WORLD_ASSETS.make_pbr_material("bricks" if dimensions.y < 6.5 else "concrete", 2.0)
	mesh_node.material_override = wall_material if wall_material != null else _material(color)
	body.add_child(mesh_node)
	var roof := MeshInstance3D.new()
	var roof_mesh := BoxMesh.new()
	roof_mesh.size = Vector3(dimensions.x + 0.8, 0.5, dimensions.z + 0.8)
	roof.mesh = roof_mesh
	roof.position.y = dimensions.y * 0.5 + 0.25
	var roof_material := WORLD_ASSETS.make_pbr_material("metal", 1.4)
	roof.material_override = roof_material if roof_material != null else _material(Color(0.35, 0.2, 0.14))
	body.add_child(roof)
	var facade_z := -dimensions.z * 0.5 - 0.045
	var door_height := minf(2.15, dimensions.y * 0.48)
	var door := MeshInstance3D.new()
	var door_mesh := BoxMesh.new()
	door_mesh.size = Vector3(minf(1.35, dimensions.x * 0.22), door_height, 0.075)
	door.mesh = door_mesh
	door.position = Vector3(0.0, -dimensions.y * 0.5 + door_height * 0.5, facade_z)
	door.material_override = _material(Color(0.22, 0.13, 0.09))
	body.add_child(door)
	var window_width := minf(1.65, dimensions.x * 0.2)
	var window_height := minf(1.2, dimensions.y * 0.22)
	for side in [-1.0, 1.0]:
		var window := MeshInstance3D.new()
		var window_mesh := BoxMesh.new()
		window_mesh.size = Vector3(window_width, window_height, 0.07)
		window.mesh = window_mesh
		window.position = Vector3(side * dimensions.x * 0.27, dimensions.y * 0.12, facade_z)
		window.material_override = _material(Color(0.12, 0.32, 0.42))
		body.add_child(window)
		var sill := MeshInstance3D.new()
		var sill_mesh := BoxMesh.new()
		sill_mesh.size = Vector3(window_width + 0.16, 0.12, 0.14)
		sill.mesh = sill_mesh
		sill.position = window.position + Vector3(0.0, -window_height * 0.5 - 0.07, 0.015)
		sill.material_override = _material(Color(0.78, 0.7, 0.55))
		body.add_child(sill)
	if dimensions.y > 6.5:
		for side in [-1.0, 1.0]:
			var upper_window := MeshInstance3D.new()
			var upper_mesh := BoxMesh.new()
			upper_mesh.size = Vector3(window_width * 0.88, window_height * 0.82, 0.075)
			upper_window.mesh = upper_mesh
			upper_window.position = Vector3(side * dimensions.x * 0.27, dimensions.y * 0.32, facade_z)
			upper_window.material_override = _material(Color(0.12, 0.3, 0.39))
			body.add_child(upper_window)
			var awning := MeshInstance3D.new()
			var awning_mesh := BoxMesh.new()
			awning_mesh.size = Vector3(window_width + 0.3, 0.12, 0.52)
			awning.mesh = awning_mesh
			awning.position = upper_window.position + Vector3(0.0, window_height * 0.5 + 0.12, 0.2)
			awning.material_override = _material(Color(0.34, 0.23, 0.16))
			body.add_child(awning)


func _fit_imported_model(model: Node3D, target_size: Vector3) -> void:
	var points: Array[Vector3] = []
	_collect_asset_bounds(model, model, points)
	if points.is_empty():
		model.scale = Vector3.ONE * 0.85
		return
	var minimum := points[0]
	var maximum := points[0]
	for point in points:
		minimum = minimum.min(point)
		maximum = maximum.max(point)
	var extent := maximum - minimum
	var factor := minf(target_size.x / maxf(extent.x, 0.01), minf(target_size.y / maxf(extent.y, 0.01), target_size.z / maxf(extent.z, 0.01))) * 0.96
	model.scale = Vector3.ONE * factor
	model.position.y = -target_size.y * 0.5 - minimum.y * factor


func _collect_asset_bounds(root: Node3D, current: Node, points: Array[Vector3]) -> void:
	if current is VisualInstance3D:
		var visual := current as VisualInstance3D
		var bounds := visual.get_aabb()
		var relative := root.global_transform.affine_inverse() * visual.global_transform
		var corners := [
			bounds.position,
			bounds.position + Vector3(bounds.size.x, 0.0, 0.0),
			bounds.position + Vector3(0.0, bounds.size.y, 0.0),
			bounds.position + Vector3(0.0, 0.0, bounds.size.z),
			bounds.position + Vector3(bounds.size.x, bounds.size.y, 0.0),
			bounds.position + Vector3(bounds.size.x, 0.0, bounds.size.z),
			bounds.position + Vector3(0.0, bounds.size.y, bounds.size.z),
			bounds.position + bounds.size
		]
		for corner in corners:
			points.append(relative * corner)
	for child in current.get_children():
		_collect_asset_bounds(root, child, points)


func _add_house(at: Vector3, wall_color: Color, has_veranda: bool) -> void:
	var house := Node3D.new()
	house.name = "EnterableHouse"
	house.position = at
	house.add_to_group("enterable_houses")
	add_child(house)

	var floor_body := StaticBody3D.new()
	floor_body.name = "InteriorFloorCollision"
	var floor_collision := CollisionShape3D.new()
	var floor_shape := BoxShape3D.new()
	floor_shape.size = Vector3(11.8, 0.20, 9.8)
	floor_collision.shape = floor_shape
	floor_body.add_child(floor_collision)
	var floor_mesh := MeshInstance3D.new()
	var floor_box := BoxMesh.new()
	floor_box.size = floor_shape.size
	floor_mesh.mesh = floor_box
	floor_mesh.position.y = -0.02
	floor_mesh.material_override = WORLD_ASSETS.make_pbr_material("concrete", 2.2)
	if floor_mesh.material_override == null:
		floor_mesh.material_override = _material(Color(0.56, 0.49, 0.39))
	floor_body.add_child(floor_mesh)
	house.add_child(floor_body)

	# Four wall sections leave a real doorway opening at the front.
	_add_house_wall(house, Vector3(0.52, 3.25, 10.0), Vector3(-5.74, 1.62, 0.0), wall_color)
	_add_house_wall(house, Vector3(0.52, 3.25, 10.0), Vector3(5.74, 1.62, 0.0), wall_color)
	_add_house_wall(house, Vector3(12.0, 3.25, 0.52), Vector3(0.0, 1.62, 4.74), wall_color)
	_add_house_wall(house, Vector3(5.05, 3.25, 0.52), Vector3(-3.47, 1.62, -4.74), wall_color)
	_add_house_wall(house, Vector3(5.05, 3.25, 0.52), Vector3(3.47, 1.62, -4.74), wall_color)
	_add_house_wall(house, Vector3(1.90, 0.56, 0.52), Vector3(0.0, 2.97, -4.74), wall_color)

	var roof := MeshInstance3D.new()
	roof.name = "HouseRoof"
	var roof_mesh := BoxMesh.new()
	roof_mesh.size = Vector3(13.0, 0.48, 11.0)
	roof.mesh = roof_mesh
	roof.position = Vector3(0.0, 3.52, 0.0)
	roof.material_override = WORLD_ASSETS.make_pbr_material("metal", 1.4)
	if roof.material_override == null:
		roof.material_override = _material(Color(0.35, 0.16, 0.11))
	house.add_child(roof)

	var door = DOOR_SCRIPT.new()
	door.name = "FrontDoor"
	door.position = Vector3(0.0, 0.0, -4.78)
	house.add_child(door)

	# The furniture is authored and exported from Blender, not generated as empty placeholders.
	if _interior_scene != null:
		var interior := _interior_scene.instantiate() as Node3D
		if interior != null:
			interior.name = "BlenderFurnishedInterior"
			house.add_child(interior)

	if has_veranda:
		_add_detail_box(house, "VerandaDeck", Vector3(4.6, 0.34, 3.4), Vector3(0.0, 0.13, 6.65), Color(0.45, 0.31, 0.2))
		for side in [-1.0, 1.0]:
			for post_z in [5.3, 8.4]:
				_add_cylinder_detail(house, Vector3(side * 1.8, 0.0, post_z), 0.11, 2.65, Color(0.34, 0.22, 0.14))
			_add_detail_box(house, "VerandaRail", Vector3(0.12, 0.12, 3.25), Vector3(side * 1.8, 1.05, 6.85), Color(0.52, 0.34, 0.2))
		_add_detail_box(house, "VerandaStep", Vector3(2.2, 0.18, 0.75), Vector3(0.0, 0.12, 9.55), Color(0.48, 0.34, 0.22))


func _add_house_wall(parent: Node3D, dimensions: Vector3, at: Vector3, color: Color) -> void:
	var body := StaticBody3D.new()
	body.name = "HouseWallCollision"
	body.position = at
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = dimensions
	collision.shape = shape
	body.add_child(collision)
	var visual := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	visual.mesh = mesh
	var wall_material := WORLD_ASSETS.make_pbr_material("bricks", 2.0)
	visual.material_override = wall_material if wall_material != null else _material(color)
	body.add_child(visual)
	parent.add_child(body)


func _add_water_volume(parent: Node3D, water_name: String, at: Vector3, plane_size: Vector2, volume_size: Vector3) -> void:
	var surface := MeshInstance3D.new()
	surface.name = water_name
	var plane := PlaneMesh.new()
	plane.size = plane_size
	plane.subdivide_width = 48
	plane.subdivide_depth = 48
	surface.mesh = plane
	surface.position = at
	var water_material := ShaderMaterial.new()
	water_material.shader = WATER_SHADER
	water_material.set_shader_parameter("wave_strength", 0.045)
	water_material.set_shader_parameter("wave_speed", 1.25)
	surface.material_override = water_material
	surface.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(surface)

	var volume = WATER_VOLUME_SCRIPT.new()
	volume.name = water_name + "SwimVolume"
	volume.position = at
	var water_collision := CollisionShape3D.new()
	var water_shape := BoxShape3D.new()
	water_shape.size = volume_size
	water_collision.shape = water_shape
	water_collision.position.y = -volume_size.y * 0.5 + 0.30
	volume.add_child(water_collision)
	parent.add_child(volume)


func _add_market_stalls(origin: Vector3) -> void:
	for i in range(7):
		var stall := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(7, 2.8, 5)
		stall.mesh = mesh
		stall.position = origin + Vector3(float(i % 4) * 10.0, 1.4, float(i / 4) * 9.0)
		stall.material_override = _material(Color(0.69, 0.48, 0.28))
		add_child(stall)
		var awning := MeshInstance3D.new()
		var awning_mesh := BoxMesh.new()
		awning_mesh.size = Vector3(7.8, 0.35, 5.8)
		awning.mesh = awning_mesh
		awning.position = stall.position + Vector3(0, 1.65, 0)
		awning.material_override = _material([Color(0.74,0.18,0.16),Color(0.17,0.42,0.7),Color(0.75,0.62,0.22)][i % 3])
		add_child(awning)


func _add_rice_patch(at: Vector3) -> void:
	var patch := MeshInstance3D.new()
	var mesh := PlaneMesh.new()
	mesh.size = Vector2(13, 18)
	patch.mesh = mesh
	patch.position = at + Vector3(0, 0.08, 0)
	patch.material_override = _material(Color(0.3, 0.56, 0.24))
	add_child(patch)
	for i in range(5):
		_add_box_prop(at + Vector3(-5 + i * 2.5, 0.45, 0), Vector3(0.12, 0.8, 14), Color(0.42, 0.67, 0.3))


func _add_tree(at: Vector3) -> void:
	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.28
	trunk_mesh.bottom_radius = 0.42
	trunk_mesh.height = 4.2
	trunk.mesh = trunk_mesh
	trunk.position = at + Vector3(0, 2.1, 0)
	trunk.material_override = _material(Color(0.32, 0.2, 0.12))
	add_child(trunk)
	for offset in [Vector3(0, 4.1, 0), Vector3(1.1, 3.7, 0), Vector3(-1.0, 3.7, 0.25), Vector3(0, 3.7, 1.0)]:
		var leaves := MeshInstance3D.new()
		var leaf_mesh := SphereMesh.new()
		leaf_mesh.radius = randf_range(1.25, 1.75)
		leaf_mesh.height = 2.1
		leaves.mesh = leaf_mesh
		leaves.position = at + offset
		leaves.material_override = _material(Color(0.12, 0.37, 0.18))
		add_child(leaves)


func _add_hill(at: Vector3, dimensions: Vector3) -> void:
	var hill := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 1.0
	mesh.height = 2.0
	mesh.radial_segments = 12
	mesh.rings = 8
	hill.mesh = mesh
	hill.scale = dimensions
	hill.position = at
	hill.material_override = _material(Color(0.25, 0.38, 0.22))
	add_child(hill)


func _add_cylinder_prop(at: Vector3, radius: float, height: float, color: Color) -> void:
	var prop := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	prop.mesh = mesh
	prop.position = at + Vector3(0, height * 0.5, 0)
	var industrial_material := WORLD_ASSETS.make_pbr_material("metal", 1.4)
	prop.material_override = industrial_material if industrial_material != null else _material(color)
	add_child(prop)


func _add_box_prop(at: Vector3, dimensions: Vector3, color: Color) -> void:
	var prop := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	prop.mesh = mesh
	prop.position = at
	prop.material_override = _material(color)
	add_child(prop)


func _add_district_marker(label_text: String, at: Vector3) -> void:
	var label := Label3D.new()
	label.text = label_text
	label.position = at
	label.font_size = 48
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.modulate = Color(1.0, 0.92, 0.66)
	add_child(label)
	_district_markers.append(label)



func _build_imported_vegetation() -> void:
	var vegetation_ids := WORLD_ASSETS.VEGETATION_NAMES
	var tree_names := ["Tree", "Pine", "Twisted Tree", "Dead Tree"]

	# Put detailed, textured canopy models in readable forest clusters rather than
	# scattering only a few trees among small decorative plants.
	for index in range(36):
		var at := Vector3.ZERO
		if index < 24:
			at = Vector3(randf_range(91.0, 151.0), 0.0, randf_range(99.0, 147.0))
		else:
			at = Vector3(randf_range(-151.0, -92.0), 0.0, randf_range(7.0, 64.0))
		var tree_name := str(tree_names[index % tree_names.size()])
		var tree_scale := randf_range(0.98, 1.32)
		var tree := WORLD_ASSETS.spawn_model(
			self, WORLD_ASSETS.vegetation_path(tree_name), at,
			tree_scale, randf_range(0.0, TAU)
		)
		if is_instance_valid(tree):
			tree.add_to_group("imported_realistic_trees")

	# Retain the smaller plants and ground dressing, but do not use tiny tree variants
	# as substitutes for the full-size canopy models above.
	for index in range(56):
		var region := index % 3
		var at := Vector3.ZERO
		if region == 0:
			at = Vector3(randf_range(77.0, 148.0), 0.0, randf_range(52.0, 130.0))
		elif region == 1:
			at = Vector3(randf_range(-154.0, -77.0), 0.0, randf_range(-150.0, -88.0))
		else:
			at = Vector3(randf_range(-145.0, 142.0), 0.0, randf_range(112.0, 142.0))
		var name := str(vegetation_ids[index % vegetation_ids.size()])
		if name in tree_names:
			continue
		var scale_value := randf_range(0.72, 1.18)
		WORLD_ASSETS.spawn_model(
			self, WORLD_ASSETS.vegetation_path(name), at,
			scale_value, randf_range(0.0, TAU)
		)

func _build_road_asset_props() -> void:
	var props := [
		["light-square.glb", Vector3(-8.0, 0.0, -26.0), 1.2],
		["light-square-cross.glb", Vector3(8.0, 0.0, -30.0), 1.1],
		["light-curved.glb", Vector3(-63.0, 0.0, 36.0), 1.0],
		["light-curved-double.glb", Vector3(66.0, 0.0, 34.0), 1.0],
		["sign-highway.glb", Vector3(12.0, 0.0, -16.0), 1.3],
		["sign-highway-wide.glb", Vector3(16.0, 0.0, 8.0), 1.1],
		["road-crossing.glb", Vector3(0.0, 0.02, -28.0), 1.0],
		["construction-barrier.glb", Vector3(112.0, 0.0, 64.0), 1.1],
		["construction-cone.glb", Vector3(108.0, 0.0, 68.0), 1.2],
		["construction-cone.glb", Vector3(116.0, 0.0, 68.0), 1.2],
		["construction-light.glb", Vector3(122.0, 0.0, 62.0), 1.0],
		["bridge-pillar.glb", Vector3(-47.0, 0.0, 43.0), 1.0]
	]
	for entry in props:
		var key := str(entry[0]).trim_suffix(".glb")
		WORLD_ASSETS.spawn_model(self, WORLD_ASSETS.road_path(key), entry[1], float(entry[2]))


func _build_dynamic_grass() -> void:
	var vertices := PackedVector3Array([
		Vector3(-0.07, 0.0, 0.0), Vector3(0.07, 0.0, 0.0),
		Vector3(-0.052, 0.48, 0.0), Vector3(0.052, 0.48, 0.0),
		Vector3(-0.004, 1.02, 0.0), Vector3(0.004, 1.02, 0.0)
	])
	var normals := PackedVector3Array()
	for vertex in vertices:
		normals.append(Vector3(0.0, 0.0, 1.0))
	var uvs := PackedVector2Array([
		Vector2(0.0, 0.0), Vector2(1.0, 0.0),
		Vector2(0.0, 0.48), Vector2(1.0, 0.48),
		Vector2(0.48, 1.0), Vector2(0.52, 1.0)
	])
	var indices := PackedInt32Array([0, 2, 1, 1, 2, 3, 2, 4, 3, 3, 4, 5])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices
	var blade_mesh := ArrayMesh.new()
	blade_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = blade_mesh
	multi.instance_count = 2800
	for index in range(multi.instance_count):
		var zone := index % 3
		var position := Vector3.ZERO
		if zone == 0:
			position = Vector3(randf_range(76.0, 151.0), 0.0, randf_range(48.0, 132.0))
		elif zone == 1:
			position = Vector3(randf_range(-157.0, -75.0), 0.0, randf_range(-154.0, -86.0))
		else:
			position = Vector3(randf_range(-148.0, 148.0), 0.0, randf_range(110.0, 144.0))
		if absf(position.x) < 9.0:
			position.x += 13.0
		var width := randf_range(0.72, 1.2)
		var height := randf_range(0.72, 1.35)
		var basis := Basis(Vector3.UP, randf_range(0.0, TAU)).scaled(Vector3(width, height, width))
		multi.set_instance_transform(index, Transform3D(basis, position))
	_grass_instance = MultiMeshInstance3D.new()
	_grass_instance.name = "DynamicGrass"
	_grass_instance.multimesh = multi
	_grass_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_grass_material = ShaderMaterial.new()
	_grass_material.shader = GRASS_SHADER
	_grass_material.set_shader_parameter("grass_albedo", WORLD_ASSETS.load_pbr_texture("res://assets/world/materials/Grass004/Grass004_2K-JPG_Color.pbrdata"))
	_grass_material.set_shader_parameter("grass_normal", WORLD_ASSETS.load_pbr_texture("res://assets/world/materials/Grass004/Grass004_2K-JPG_NormalGL.pbrdata"))
	_grass_material.set_shader_parameter("grass_roughness", WORLD_ASSETS.load_pbr_texture("res://assets/world/materials/Grass004/Grass004_2K-JPG_Roughness.pbrdata"))
	_grass_material.set_shader_parameter("wind_strength", 0.12)
	_grass_material.set_shader_parameter("wind_speed", 1.35)
	_grass_instance.material_override = _grass_material
	add_child(_grass_instance)


func _update_grass_reaction() -> void:
	if _grass_material == null:
		return
	_grass_material.set_shader_parameter("wind_strength", 0.10 + 0.045 * sin(Time.get_ticks_msec() * 0.00017))
	if not match_started or not is_instance_valid(local_player) or local_player.life_state != PlayerActor.LifeState.ALIVE:
		_grass_material.set_shader_parameter("player_position", Vector3(10000.0, 0.0, 10000.0))
		_grass_material.set_shader_parameter("footstep_strength", 0.0)
		return
	var speed := Vector2(local_player.velocity.x, local_player.velocity.z).length()
	var moving := speed > 0.45 and local_player.is_on_floor()
	var stride := 0.55 + 0.45 * sin(match_time * 13.0)
	_grass_material.set_shader_parameter("player_position", local_player.global_position)
	_grass_material.set_shader_parameter("footstep_strength", clampf(speed / 5.5, 0.0, 1.0) * stride if moving else 0.0)


func _build_camera() -> void:
	camera = Camera3D.new()
	camera.name = "ThirdPersonCamera"
	camera.current = true
	camera.fov = 72.0
	add_child(camera)




func _spawn_village_population() -> void:
	_village_population = Node3D.new()
	_village_population.name = "VillagePopulation"
	add_child(_village_population)
	_village_npcs.clear()
	var residents: Array[Dictionary] = [
		{"name":"Pak Jaya","role":"PEDAGANG","profile":0,"home":Vector3(-42.0,0.0,-92.0),"work":Vector3(-8.0,0.0,-88.0),"route":[Vector3(-8.0,0.0,-88.0),Vector3(18.0,0.0,-88.0),Vector3(30.0,0.0,-73.0),Vector3(16.0,0.0,-48.0),Vector3(-12.0,0.0,-48.0),Vector3(-30.0,0.0,-61.0)]},
		{"name":"Bu Rini","role":"PEDAGANG","profile":1,"home":Vector3(34.0,0.0,-43.0),"work":Vector3(8.0,0.0,-53.0),"route":[Vector3(8.0,0.0,-53.0),Vector3(28.0,0.0,-53.0),Vector3(34.0,0.0,-67.0),Vector3(8.0,0.0,-82.0),Vector3(-18.0,0.0,-82.0)]},
		{"name":"Dedi","role":"KURIR","profile":2,"home":Vector3(39.0,0.0,-43.0),"work":Vector3(32.0,0.0,-86.0),"route":[Vector3(32.0,0.0,-86.0),Vector3(38.0,0.0,-60.0),Vector3(22.0,0.0,-43.0),Vector3(-18.0,0.0,-43.0)]},
		{"name":"Pak Hasan","role":"WARGA DESA","profile":3,"home":Vector3(-137.0,0.0,-32.0),"work":Vector3(-112.0,0.0,-47.0),"route":[Vector3(-112.0,0.0,-47.0),Vector3(-86.0,0.0,-47.0),Vector3(-66.0,0.0,-31.0),Vector3(-82.0,0.0,-9.0),Vector3(-124.0,0.0,-9.0)]},
		{"name":"Mira","role":"WARGA DESA","profile":4,"home":Vector3(-54.0,0.0,35.0),"work":Vector3(-92.0,0.0,28.0),"route":[Vector3(-92.0,0.0,28.0),Vector3(-125.0,0.0,29.0),Vector3(-136.0,0.0,5.0),Vector3(-112.0,0.0,-4.0),Vector3(-78.0,0.0,12.0)]},
		{"name":"Beni","role":"WARGA DESA","profile":5,"home":Vector3(-54.0,0.0,-8.0),"work":Vector3(-53.0,0.0,25.0),"route":[Vector3(-53.0,0.0,25.0),Vector3(-39.0,0.0,45.0),Vector3(-20.0,0.0,45.0),Vector3(-20.0,0.0,12.0),Vector3(-39.0,0.0,-10.0)]},
		{"name":"Pak Tono","role":"PETANI","profile":6,"home":Vector3(-148.0,0.0,-142.0),"work":Vector3(-126.0,0.0,-119.0),"route":[Vector3(-126.0,0.0,-119.0),Vector3(-109.0,0.0,-130.0),Vector3(-97.0,0.0,-108.0),Vector3(-132.0,0.0,-99.0),Vector3(-145.0,0.0,-121.0)]},
		{"name":"Bu Sulasih","role":"PETANI","profile":7,"home":Vector3(-86.0,0.0,-145.0),"work":Vector3(-115.0,0.0,-114.0),"route":[Vector3(-115.0,0.0,-114.0),Vector3(-94.0,0.0,-105.0),Vector3(-81.0,0.0,-123.0),Vector3(-98.0,0.0,-139.0)]},
		{"name":"Pak Made","role":"NELAYAN","profile":8,"home":Vector3(-63.0,0.0,128.0),"work":Vector3(29.0,0.0,137.0),"route":[Vector3(29.0,0.0,137.0),Vector3(45.0,0.0,132.0),Vector3(58.0,0.0,124.0),Vector3(22.0,0.0,118.0),Vector3(-19.0,0.0,118.0)]},
		{"name":"Nisa","role":"NELAYAN","profile":9,"home":Vector3(72.0,0.0,118.0),"work":Vector3(42.0,0.0,145.0),"route":[Vector3(42.0,0.0,145.0),Vector3(56.0,0.0,143.0),Vector3(60.0,0.0,127.0),Vector3(34.0,0.0,118.0)]},
		{"name":"Raka","role":"WARGA KOTA","profile":10,"home":Vector3(116.0,0.0,-48.0),"work":Vector3(112.0,0.0,-88.0),"route":[Vector3(112.0,0.0,-88.0),Vector3(123.0,0.0,-75.0),Vector3(110.0,0.0,-54.0),Vector3(86.0,0.0,-45.0)]},
		{"name":"Intan","role":"WARGA KOTA","profile":11,"home":Vector3(35.0,0.0,-118.0),"work":Vector3(65.0,0.0,-111.0),"route":[Vector3(65.0,0.0,-111.0),Vector3(106.0,0.0,-111.0),Vector3(115.0,0.0,-95.0),Vector3(87.0,0.0,-86.0),Vector3(52.0,0.0,-91.0)]}
	]
	for index in range(residents.size()):
		var resident: Dictionary = residents[index]
		var profile: Dictionary = CharacterCatalog.get_character(int(resident["profile"])).duplicate(true)
		profile["style"] = int(resident["profile"])
		profile["name"] = str(resident["name"])
		var citizen: VillageNPC = VILLAGE_NPC_SCRIPT.new()
		citizen.configure(profile, str(resident["name"]), str(resident["role"]), resident["home"], resident["work"], resident["route"])
		citizen.position = resident["home"]
		citizen.name = "Resident_%02d" % (index + 1)
		_village_population.add_child(citizen)
		_village_npcs.append(citizen)


func _update_village_population(delta: float) -> void:
	_population_update_timer -= delta
	if _population_update_timer > 0.0:
		return
	_population_update_timer = 0.5
	for citizen in _village_npcs:
		if is_instance_valid(citizen) and citizen.has_method("set_daylight"):
			citizen.call("set_daylight", _world_daylight)


func _find_nearest_village_npc(max_distance: float = 4.2) -> Node3D:
	if not is_instance_valid(local_player):
		return null
	var nearest: Node3D
	var best_distance := max_distance
	for candidate in get_tree().get_nodes_in_group("village_npcs"):
		if not is_instance_valid(candidate) or not candidate is Node3D:
			continue
		var citizen := candidate as Node3D
		var distance := local_player.global_position.distance_to(citizen.global_position)
		if distance < best_distance:
			best_distance = distance
			nearest = citizen
	return nearest

func _build_hud() -> void:
	hud = HUD_SCRIPT.new()
	add_child(hud)
	hud.start_match.connect(_start_match)
	hud.movement_changed.connect(_on_movement_changed)
	hud.settings_changed.connect(_on_settings_changed)
	hud.mission_claim_requested.connect(_on_claim_mission)
	hud.set_settings(settings_data)
	hud.restart_pressed.connect(_restart_match)
	hud.camera_look_changed.connect(_on_camera_look)
	hud.action_pressed.connect(_on_action)
	hud.skill_pressed.connect(_on_skill)
	hud.ultimate_pressed.connect(_on_ultimate)
	hud.revive_pressed.connect(_on_revive)
	hud.item_pressed.connect(_on_use_item)
	hud.vehicle_pressed.connect(_on_vehicle)
	hud.interact_pressed.connect(_on_interact)
	hud.dodge_pressed.connect(_on_dodge)
	hud.guard_pressed.connect(_on_guard)
	hud.jump_pressed.connect(_on_jump)
	hud.sprint_changed.connect(_on_sprint_changed)


func _start_match(mode: int, use_bots: bool, character_index: int, requested_count: int = 50, difficulty: int = 1, loadout: String = "medical-kit") -> void:
	_clear_match()
	active_mode = mode
	bots_enabled = use_bots
	match_target_size = clampi(requested_count, 1, MatchRules.MAX_PLAYERS) if use_bots else 1
	bot_difficulty = clampi(difficulty, 0, 2)
	selected_loadout_id = loadout
	match_started = true
	match_finished = false
	if is_instance_valid(game_audio):
		game_audio.play_effect("start")
	match_time = 0.0
	_supply_drop_count = 0
	_next_supply_drop_time = 70.0
	_supply_drop_warning_sent = false
	kills = 0
	selected_character = CharacterCatalog.get_character(character_index)
	selected_character["style"] = character_index
	_selected_character_index = character_index
	_spawn_match_roster()
	_spawn_safe_zone()
	_spawn_match_loot()
	_refresh_bot_targets()
	_update_status()
	hud.show_message("Pertandingan dimulai — cari perlengkapan dan bertahan!")


func _restart_match() -> void:
	_start_match(active_mode, bots_enabled, _selected_character_index, match_target_size, bot_difficulty, selected_loadout_id)


func _clear_match() -> void:
	for vehicle in vehicles:
		if is_instance_valid(vehicle) and is_instance_valid(vehicle.driver):
			vehicle.interact(vehicle.driver)
	for actor in all_actors:
		if is_instance_valid(actor):
			actor.queue_free()
	all_actors.clear()
	if is_instance_valid(safe_zone):
		safe_zone.queue_free()
	safe_zone = null
	for drop in get_tree().get_nodes_in_group("supply_drops"):
		drop.queue_free()
	for node in get_tree().get_nodes_in_group("loot"):
		node.queue_free()
	local_player = null


func _spawn_match_roster() -> void:
	var roster := CharacterCatalog.all_characters()
	var local: PlayerActor = ACTOR_SCRIPT.new()
	local.setup(selected_character, 0, active_mode, true, false)
	local.position = Vector3(0, 0, 8)
	add_child(local)
	local_player = local
	var loadout := _get_loadout_definition(selected_loadout_id)
	local.collect_loot(str(loadout.get("id", "medical-kit")), str(loadout.get("name", "Kotak P3K")), float(loadout.get("heal", 0.0)), str(loadout.get("kind", "heal")), float(loadout.get("value", 0.0)))
	all_actors.append(local)

	var team_size := MatchRules.team_size(active_mode)
	var allies_needed := mini(team_size - 1, match_target_size - 1) if bots_enabled else 0
	var next_character := 1

	for i in range(allies_needed):
		var profile: Dictionary = roster[next_character % roster.size()].duplicate(true)
		profile["style"] = next_character % 12
		next_character += 1
		var ally := _create_bot(profile, 0, _spawn_position(i, 16.0), true)
		all_actors.append(ally)

	if bots_enabled:
		var bot_index := 0
		while all_actors.size() < match_target_size:
			var team_id := 1 + int(bot_index / team_size)
			var profile: Dictionary = roster[(next_character + bot_index) % roster.size()].duplicate(true)
			profile["style"] = (next_character + bot_index) % 12
			var bot := _create_bot(profile, team_id, _spawn_position(bot_index + 4, randf_range(42.0, 112.0)), false)
			all_actors.append(bot)
			bot_index += 1

	for actor in all_actors:
		actor.set_ai_context(all_actors)
		actor.eliminated.connect(_on_actor_eliminated)
		actor.stats_changed.connect(_on_actor_stats_changed)
		actor.action_feedback.connect(_on_actor_action_feedback)

	alive_count = all_actors.size()


func _create_bot(profile: Dictionary, assigned_team: int, at: Vector3, ally: bool) -> PlayerActor:
	var bot: PlayerActor = ACTOR_SCRIPT.new()
	bot.setup(profile, assigned_team, active_mode, false, true)
	bot.position = at
	bot.is_bot = true
	bot.bot_difficulty = bot_difficulty
	bot.set_meta("is_ally_bot", ally)
	add_child(bot)
	return bot


func _spawn_position(index: int, radius: float) -> Vector3:
	var angle := float(index) * 2.399963 + randf_range(-0.25, 0.25)
	var distance := radius + randf_range(-8.0, 8.0)
	return Vector3(cos(angle) * distance, 0.0, sin(angle) * distance)


func _refresh_bot_targets() -> void:
	for actor in all_actors:
		if is_instance_valid(actor) and actor.is_bot and actor.bot_active:
			actor.set_ai_context(all_actors)


func _spawn_safe_zone() -> void:
	safe_zone = ZONE_SCRIPT.new()
	safe_zone.name = "Dynamic Safe Zone"
	safe_zone.starting_radius = 135.0
	safe_zone.minimum_radius = 12.0
	add_child(safe_zone)


func _spawn_vehicles() -> void:
	vehicles.clear()
	for data in [
		{"name":"Motor Kampung", "position":Vector3(-20, 0.0, -52)},
		{"name":"Motor Pesisir", "position":Vector3(96, 0.0, 32)}
	]:
		var vehicle: RideableVehicle = VEHICLE_SCRIPT.new()
		vehicle.vehicle_name = str(data["name"])
		vehicle.position = data["position"]
		add_child(vehicle)
		vehicles.append(vehicle)



func _update_supply_drop_event() -> void:
	var time_until_drop := _next_supply_drop_time - match_time
	if time_until_drop <= 10.0 and time_until_drop > 0.0 and not _supply_drop_warning_sent:
		_supply_drop_warning_sent = true
		hud.show_message("PESAWAT LOGISTIK TERDETEKSI — SUPPLY DROP 10 DETIK LAGI!")
	if time_until_drop <= 0.0:
		_spawn_supply_drop(_choose_supply_drop_position())
		_supply_drop_count += 1
		_next_supply_drop_time = match_time + 115.0
		_supply_drop_warning_sent = false
		hud.show_message("SUPPLY DROP MENDARAT! Cari suar merah untuk perlengkapan langka.")
		if is_instance_valid(game_audio):
			game_audio.play_effect("start")


func _choose_supply_drop_position() -> Vector3:
	var center := safe_zone.current_center if is_instance_valid(safe_zone) else Vector3.ZERO
	var search_radius := 62.0
	if is_instance_valid(safe_zone):
		search_radius = minf(search_radius, maxf(18.0, safe_zone.current_radius * 0.55))
	for attempt in range(24):
		var candidate := center + Vector3(randf_range(-search_radius, search_radius), 0.0, randf_range(-search_radius, search_radius))
		candidate.x = clampf(candidate.x, -145.0, 145.0)
		candidate.z = clampf(candidate.z, -140.0, 140.0)
		var inside_river := absf(candidate.x + 37.0) < 10.0 and candidate.z > -45.0 and candidate.z < 112.0
		if not inside_river:
			return candidate
	return Vector3(42.0, 0.0, -18.0)


func _spawn_supply_drop(at: Vector3) -> Node3D:
	var drop: Node3D = SUPPLY_DROP_SCRIPT.new()
	drop.name = "SupplyDrop_%02d" % (_supply_drop_count + 1)
	drop.position = Vector3(at.x, 0.0, at.z)
	add_child(drop)
	var rare_items: Array[Dictionary] = [
		{"id":"medical-kit", "name":"P3K Premium", "heal":90.0, "kind":"heal", "value":90.0, "color":Color(0.98, 0.28, 0.22)},
		{"id":"armor-three", "name":"Pelindung Premium", "heal":0.0, "kind":"armor", "value":3.0, "color":Color(0.94, 0.68, 0.22)},
		{"id":"signal-marker", "name":"Penanda Taktis", "heal":0.0, "kind":"ultimate", "value":45.0, "color":Color(0.22, 0.82, 1.0)},
		{"id":"energy-drink", "name":"Minuman Energi", "heal":0.0, "kind":"speed", "value":10.0, "color":Color(0.25, 0.9, 0.58)}
	]
	for index in range(rare_items.size()):
		var item: Dictionary = rare_items[index]
		var pickup: LootPickup = LOOT_SCRIPT.new()
		pickup.add_to_group("loot")
		pickup.configure(str(item["id"]), str(item["name"]), float(item["heal"]), item["color"], str(item["kind"]), float(item["value"]))
		var angle := TAU * float(index) / float(rare_items.size())
		pickup.position = Vector3(at.x + cos(angle) * 2.8, 0.0, at.z + sin(angle) * 2.8)
		add_child(pickup)
	return drop


func _spawn_match_loot() -> void:
	var items := [
		["medical-kit","Kotak P3K",60.0,"heal",60.0,Color(0.95,0.28,0.3)],
		["bandage","Perban",25.0,"heal",25.0,Color(0.88,0.9,0.9)],
		["water-bottle","Wadah Air",15.0,"ultimate",20.0,Color(0.2,0.65,0.95)],
		["armor-one","Pelindung Dasar",0.0,"armor",1.0,Color(0.65,0.68,0.73)],
		["armor-two","Pelindung Menengah",0.0,"armor",2.0,Color(0.3,0.62,0.78)],
		["armor-three","Pelindung Premium",0.0,"armor",3.0,Color(0.75,0.58,0.25)],
		["energy-drink","Minuman Energi",0.0,"speed",8.0,Color(0.32,0.78,0.66)],
		["signal-marker","Penanda Lokasi",0.0,"ultimate",35.0,Color(0.25,0.85,0.72)],
		["compass","Kompas",0.0,"ultimate",10.0,Color(0.95,0.75,0.2)],
		["woven-protector","Pelindung Anyaman",0.0,"armor",1.0,Color(0.65,0.46,0.25)],
		["hand-fan","Kipas Tradisional",0.0,"speed",5.0,Color(0.95,0.52,0.24)],
		["folding-mat","Tikar Lipat",0.0,"heal",15.0,Color(0.55,0.34,0.18)]
	]
	for i in range(64):
		var item: Array = items[i % items.size()]
		var loot: LootPickup = LOOT_SCRIPT.new()
		loot.add_to_group("loot")
		loot.configure(str(item[0]),str(item[1]),float(item[2]),item[5],str(item[3]),float(item[4]))
		loot.position = Vector3(randf_range(-132,132),0.0,randf_range(-128,135))
		add_child(loot)


func _on_movement_changed(value: Vector2) -> void:
	if is_instance_valid(local_player) and local_player.life_state == PlayerActor.LifeState.ALIVE:
		local_player.set_mobile_input(value)


func _on_camera_look(relative: Vector2) -> void:
	camera_yaw -= relative.x * camera_sensitivity
	camera_pitch = clampf(camera_pitch + relative.y * camera_sensitivity * 0.75, 0.08, 0.62)
	if is_instance_valid(local_player):
		local_player.camera_yaw = camera_yaw


func _update_camera(delta: float) -> void:
	if not is_instance_valid(local_player):
		return
	var camera_target_actor := local_player
	if local_player.life_state == PlayerActor.LifeState.ELIMINATED:
		for actor in all_actors:
			if actor.team_id == local_player.team_id and actor.life_state != PlayerActor.LifeState.ELIMINATED:
				camera_target_actor = actor
				break
	var sprinting := local_player.is_sprinting
	var dodging := local_player.is_dodging
	# Slight right-shoulder framing gives the player more view of the route ahead.
	var offset := Vector3(1.18, 4.55 + camera_pitch * 3.6, 8.1 if not sprinting else 8.8).rotated(Vector3.UP, camera_yaw)
	var focus_position := camera_target_actor.global_position + Vector3(0.0, 1.34, 0.0)
	var target_position := camera_target_actor.global_position + offset
	var ray := PhysicsRayQueryParameters3D.create(focus_position, target_position)
	ray.exclude = [camera_target_actor.get_rid()]
	var camera_hit := get_world_3d().direct_space_state.intersect_ray(ray)
	if not camera_hit.is_empty():
		target_position = camera_hit["position"] + camera_hit["normal"] * 0.32
	var camera_blend := 1.0 - exp(-delta * (9.0 if dodging else (7.0 if sprinting else 5.8)))
	camera.global_position = camera.global_position.lerp(target_position, camera_blend)
	var target_fov := 83.0 if dodging else (80.0 if sprinting else 74.0)
	camera.fov = lerpf(camera.fov, target_fov, 1.0 - exp(-delta * 5.0))
	camera.look_at(focus_position, Vector3.UP)


func _on_action() -> void:
	if is_instance_valid(local_player):
		local_player.perform_action()


func _on_dodge() -> void:
	if not is_instance_valid(local_player):
		return
	if not local_player.perform_dodge():
		hud.show_message("Menghindar belum siap atau stamina kurang")


func _on_guard() -> void:
	if not is_instance_valid(local_player):
		return
	if not local_player.activate_guard():
		hud.show_message("Tangkisan perlu stamina dan tidak bisa saat berenang")


func _on_skill() -> void:
	if is_instance_valid(local_player):
		local_player.perform_skill()


func _on_ultimate() -> void:
	if is_instance_valid(local_player):
		local_player.perform_ultimate()


func _on_revive() -> void:
	if not is_instance_valid(local_player) or active_mode == MatchRules.Mode.SOLO:
		hud.show_message("Mode Solo tidak memiliki revive")
		return
	for actor in all_actors:
		if actor.team_id == local_player.team_id and actor.life_state == PlayerActor.LifeState.KNOCKED_DOWN:
			if local_player.try_revive(actor):
				hud.show_message("Proses revive dimulai: 6 detik")
				if is_instance_valid(game_audio):
					game_audio.play_effect("revive")
			else:
				hud.show_message("Dekati rekan tim untuk revive")
			return
	hud.show_message("Tidak ada rekan tim yang knockdown")


func _on_use_item() -> void:
	if is_instance_valid(local_player) and not local_player.use_item():
		hud.show_message("Tidak ada item yang bisa digunakan")


func _on_jump() -> void:
	if not is_instance_valid(local_player):
		return
	if not local_player.perform_jump():
		hud.show_message("Lompatan perlu tanah dan stamina cukup")


func _on_sprint_changed(active: bool) -> void:
	if is_instance_valid(local_player):
		local_player.set_sprint_active(active)
		if active and is_instance_valid(game_audio):
			game_audio.play_effect("sprint")


func _on_interact() -> void:
	if not is_instance_valid(local_player) or local_player.life_state != PlayerActor.LifeState.ALIVE:
		return
	var nearest_citizen := _find_nearest_village_npc(4.2)
	if nearest_citizen != null:
		var dialogue := str(nearest_citizen.call("interact_with_player", local_player.global_position))
		hud.show_message(dialogue)
		if is_instance_valid(game_audio):
			game_audio.play_effect("action")
		return
	var nearest_door: Node
	var nearest_distance := 3.2
	for node in get_tree().get_nodes_in_group("interactable_doors"):
		if not is_instance_valid(node) or not node.has_method("toggle_door"):
			continue
		var distance := local_player.global_position.distance_to((node as Node3D).global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest_door = node
	if nearest_door != null:
		nearest_door.call("toggle_door")
		hud.show_message("Pintu dibuka" if bool(nearest_door.get("is_open")) else "Pintu ditutup")
		if is_instance_valid(game_audio):
			game_audio.play_effect("action")
	else:
		hud.show_message("Dekati pintu rumah untuk berinteraksi")


func _on_vehicle() -> void:
	if not is_instance_valid(local_player):
		return
	for vehicle in vehicles:
		if is_instance_valid(vehicle) and vehicle.interact(local_player):
			hud.show_message("Kendaraan berhasil digunakan")
			if is_instance_valid(game_audio):
				game_audio.play_effect("vehicle")
			return
	hud.show_message("Dekati kendaraan untuk berinteraksi")


func _on_actor_eliminated(actor: PlayerActor, killer: PlayerActor) -> void:
	if is_instance_valid(killer):
		killer.eliminations += 1
		if killer == local_player:
			kills += 1
			hud.show_message("Eliminasi berhasil! Total: %d" % kills)
	if actor == local_player:
		hud.show_message("Kamu tereliminasi — kamera mengikuti rekan tim jika ada")
	_update_match_state()


func _on_actor_action_feedback(_actor: PlayerActor, message: String) -> void:
	hud.show_message(message)
	if not is_instance_valid(game_audio):
		return
	if message.begins_with("Mengambil"):
		game_audio.play_effect("pickup")
	elif message.to_lower().contains("lompatan"):
		game_audio.play_effect("jump")
	elif message.to_lower().contains("mendarat"):
		game_audio.play_effect("land")
	elif message.to_lower().contains("revive"):
		game_audio.play_effect("revive")
	elif message.to_lower().contains("skill") or message.to_lower().contains("ultimate") or message.to_lower().contains("perlindungan") or message.to_lower().contains("pemulihan"):
		game_audio.play_effect("skill")
	else:
		game_audio.play_effect("action")


func _on_actor_stats_changed(_actor: PlayerActor) -> void:
	_update_status()


func _update_match_state() -> void:
	if match_finished:
		return
	alive_count = 0
	var active_teams: Dictionary = {}
	var local_team_alive := false
	var local_placement_count := 0
	for actor in all_actors:
		if actor.life_state != PlayerActor.LifeState.ELIMINATED:
			alive_count += 1
			active_teams[actor.team_id] = true
			if actor.team_id == local_player.team_id:
				local_team_alive = true
	if not local_team_alive:
		_finish_match(false, match_target_size - alive_count + 1)
	elif not bots_enabled:
		return
	elif active_teams.size() <= 1 and alive_count > 0:
		_finish_match(true, 1)


func _finish_match(won: bool, placement: int) -> void:
	if match_finished:
		return
	match_finished = true
	match_started = false
	if won and is_instance_valid(local_player):
		local_player.celebrate()
	var dealt := int(local_player.damage_dealt) if is_instance_valid(local_player) else 0
	profile_data = LocalProfile.record_match(profile_data, won, kills, placement, dealt)
	if is_instance_valid(game_audio):
		game_audio.play_effect("win" if won else "action")
	hud.update_profile(profile_data)
	var title := "JUARA PULAU!" if won else "PERTANDINGAN SELESAI"
	var result := "%s\nMode: %s\nPosisi: #%d\nEliminasi: %d\nDampak aksi: %d\nWaktu: %02d:%02d\nMisi dan prestasi diperbarui" % [
		title, MatchRules.mode_name(active_mode), placement, kills, dealt,
		int(match_time) / 60, int(match_time) % 60
	]
	hud.show_results(result)


func _update_world_cycle(delta: float) -> void:
	_world_clock_seconds = fposmod(_world_clock_seconds + delta, _world_cycle_seconds)
	_world_update_timer -= delta
	if _world_update_timer > 0.0:
		return
	_world_update_timer = 0.20
	var cycle_phase := _world_clock_seconds / _world_cycle_seconds
	var daylight := clampf(0.5 + 0.5 * sin(cycle_phase * TAU - PI * 0.5), 0.0, 1.0)
	_world_daylight = smoothstep(0.04, 0.96, daylight)
	if is_instance_valid(sunlight):
		sunlight.rotation_degrees = Vector3(lerpf(5.0, -52.0, _world_daylight), -160.0 + cycle_phase * 360.0, 0.0)
		sunlight.light_color = Color(0.42, 0.52, 0.82).lerp(Color(1.0, 0.91, 0.78), _world_daylight)
		sunlight.light_energy = lerpf(0.16, 1.28, _world_daylight)
	if _world_environment != null:
		_world_environment.ambient_light_energy = lerpf(0.22, 0.96, _world_daylight)
		_world_environment.fog_light_color = Color(0.10, 0.16, 0.31).lerp(Color(0.62, 0.75, 0.79), _world_daylight)
	if _sky_material != null:
		_sky_material.energy_multiplier = lerpf(0.18, 1.0, _world_daylight)


func _world_phase_name() -> String:
	if _world_daylight < 0.22:
		return "MALAM"
	if _world_daylight < 0.48:
		return "SENJA / FAJAR"
	return "SIANG"


func _update_status() -> void:
	if not is_instance_valid(hud):
		return
	if not match_started:
		hud.set_status("Pilih mode dan karakter untuk memulai.")
		return
	if not is_instance_valid(local_player):
		return
	var timer_text := "%02d:%02d" % [int(match_time) / 60, int(match_time) % 60]
	var weather_name := world_weather.get_state_name() if is_instance_valid(world_weather) else "CERAH"
	var status_text := "%s  •  %s  •  %d/%d\n%s\nELIMINASI: %d  •  %s  •  %s  •  %s" % [
		"PERANG SARUNG", MatchRules.mode_name(active_mode), alive_count, match_target_size,
		local_player.get_status_text(), kills, timer_text, _world_phase_name(), weather_name
	]
	var nearby_citizen := _find_nearest_village_npc(4.2)
	if nearby_citizen != null:
		status_text += "\nDEKATI %s • TEKAN INTERAKSI" % str(nearby_citizen.call("get_interaction_prompt"))
	hud.set_status(status_text)
	hud.set_stamina(local_player.stamina)
	if is_instance_valid(safe_zone):
		hud.update_minimap(local_player.global_position, local_player.team_id, all_actors, safe_zone.current_radius)


func _get_loadout_definition(loadout_id: String) -> Dictionary:
	match loadout_id:
		"armor-one":
			return {"id":"armor-one", "name":"Pelindung Dasar", "heal":0.0, "kind":"armor", "value":1.0}
		"energy-drink":
			return {"id":"energy-drink", "name":"Minuman Energi", "heal":0.0, "kind":"speed", "value":8.0}
		_:
			return {"id":"medical-kit", "name":"Kotak P3K", "heal":60.0, "kind":"heal", "value":60.0}


func _on_claim_mission(mission_id: String) -> void:
	if LocalProfile.claim_mission(profile_data, mission_id):
		hud.update_profile(profile_data)
		hud.show_message("Hadiah misi berhasil diklaim!")
	else:
		hud.show_message("Misi belum selesai atau sudah diklaim.")


func _on_settings_changed(new_settings: Dictionary) -> void:
	settings_data = new_settings.duplicate(true)
	LocalSettings.save_data(settings_data)
	_apply_local_settings(settings_data)
	hud.show_message("Pengaturan berhasil disimpan di perangkat.")


func _apply_local_settings(data: Dictionary) -> void:
	camera_sensitivity = clampf(float(data.get("camera_sensitivity", 0.004)), 0.0015, 0.009)
	LocalSettings.apply_audio(data)
	Engine.max_fps = clampi(int(data.get("target_fps", 45)), 30, 60)
	if is_instance_valid(sunlight):
		sunlight.shadow_enabled = int(data.get("graphics_quality", 1)) >= 1
		sunlight.light_energy = 1.2 if int(data.get("graphics_quality", 1)) >= 2 else 1.0


func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.86
	return material
