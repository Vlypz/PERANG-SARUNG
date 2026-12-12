extends SceneTree

const Rules = preload("res://scripts/match_rules.gd")
const Actor = preload("res://scripts/player_actor.gd")
const Catalog = preload("res://scripts/character_catalog.gd")
const Profile = preload("res://scripts/local_profile.gd")
const Progression = preload("res://scripts/progression_system.gd")
const Settings = preload("res://scripts/local_settings.gd")
const HeroVisualScript = preload("res://scripts/hero_visual.gd")
const VehicleScript = preload("res://scripts/vehicle_actor.gd")
const WorldAssets = preload("res://scripts/world_asset_library.gd")
const WaterVolumeScript = preload("res://scripts/water_volume.gd")
const DoorScript = preload("res://scripts/door_interactable.gd")
const WeatherScript = preload("res://scripts/world_weather.gd")
const SupplyDropScript = preload("res://scripts/supply_drop.gd")
const VillageNPCScript = preload("res://scripts/village_npc.gd")


func _check(condition: bool, description: String) -> bool:
	if condition:
		return true
	printerr("SMOKE TEST FAILURE: " + description)
	quit(1)
	return false


func _initialize() -> void:
	if not _check(int(ProjectSettings.get_setting("display/window/handheld/orientation", -1)) == 0, "Android project orientation must be landscape"): return
	if not _check(WorldAssets.catalog_is_complete(), "CC0 world models or PBR data missing/unreadable"): return
	if not _check(Rules.team_size(Rules.Mode.SOLO) == 1, "assertion at smoke_test.gd:21"): return
	if not _check(Rules.team_size(Rules.Mode.DUO) == 2, "assertion at smoke_test.gd:22"): return
	if not _check(Rules.team_size(Rules.Mode.SQUAD) == 4, "assertion at smoke_test.gd:23"): return
	if not _check(Rules.MAX_PLAYERS == 50, "assertion at smoke_test.gd:24"): return
	if not _check(Catalog.all_characters().size() == 12, "assertion at smoke_test.gd:25"): return
	for hero_profile in Catalog.all_characters():
		if not _check(str(hero_profile.get("skill", "")).length() > 0, "assertion at smoke_test.gd:27"): return
		if not _check(str(hero_profile.get("ultimate", "")).length() > 0, "assertion at smoke_test.gd:28"): return

	for hero_profile in Catalog.all_characters():
		var hero_visual = HeroVisualScript.new()
		root.add_child(hero_visual)
		hero_visual.build(hero_profile)
		await process_frame
		if not _check(hero_visual.has_blender_model(), "missing imported Blender model: " + str(hero_profile.get("id"))): return
		if not _check(hero_visual.get_skeleton_bone_count() >= 24, "incomplete sarong cloth armature: " + str(hero_profile.get("id"))): return
		if not _check(hero_visual.has_animated_sarong_cloth(), "missing animated sarong tail bone: " + str(hero_profile.get("id"))): return
		var clips := hero_visual.get_model_animation_names()
		for expected_clip in ["Idle", "Walk", "Run", "Sprint", "Jump", "Fall", "Land", "Revive", "Victory", "SarungAction", "Skill", "Ultimate", "Hit", "Knockdown", "Death", "SwimIdle", "Swim", "SarungCombo2", "SarungCombo3", "Dodge", "Guard", "Blink", "Talk"]:
			var clip_found := false
			for clip_name in clips:
				if str(clip_name).to_lower().ends_with(str(expected_clip).to_lower()):
					clip_found = true
					break
			if not _check(clip_found, "missing " + str(expected_clip) + " animation for " + str(hero_profile.get("id"))): return
		hero_visual.play_action_animation()
		if not _check(hero_visual.is_animation_active(), "action animation hook not activated"): return
		hero_visual.play_skill_animation()
		if not _check(hero_visual.is_animation_active(), "skill animation hook not activated"): return
		hero_visual.play_talk_animation()
		if not _check(hero_visual.is_animation_active(), "facial talk animation hook not activated"): return
		hero_visual.play_victory_animation()
		if not _check(hero_visual.is_animation_active(), "victory animation hook not activated"): return
		hero_visual.queue_free()
		await process_frame

	var solo = Actor.new()
	solo.setup(Catalog.get_character(0), 0, Rules.Mode.SOLO, false, false)
	root.add_child(solo)
	solo.apply_game_damage(200.0)
	if not _check(solo.life_state == Actor.LifeState.ELIMINATED, "assertion at smoke_test.gd:47"): return
	solo.queue_free()

	var squad = Actor.new()
	squad.setup(Catalog.get_character(1), 1, Rules.Mode.SQUAD, false, false)
	root.add_child(squad)
	squad.apply_game_damage(200.0)
	if not _check(squad.life_state == Actor.LifeState.KNOCKED_DOWN, "assertion at smoke_test.gd:54"): return
	squad.set_armor(2, 100.0)
	if not _check(is_equal_approx(squad.armor_durability, 100.0), "assertion at smoke_test.gd:56"): return
	squad.queue_free()

	var door = DoorScript.new()
	root.add_child(door)
	await process_frame
	door.toggle_door()
	if not _check(bool(door.get("is_open")), "door interaction did not change door state"): return
	door.toggle_door()
	door.queue_free()
	await process_frame

	var water_volume = WaterVolumeScript.new()
	root.add_child(water_volume)
	await process_frame
	if not _check(water_volume is Area3D and water_volume.is_in_group("water_volumes"), "swim volume did not initialize"): return
	water_volume.queue_free()
	await process_frame

	# Three-hit combo: each consecutive input advances damage and the matching clip.
	var combo_user = Actor.new()
	combo_user.setup(Catalog.get_character(0), 0, Rules.Mode.SOLO, true, false)
	combo_user.position = Vector3(2000.0, 0.0, 0.0)
	var combo_target = Actor.new()
	combo_target.setup(Catalog.get_character(1), 1, Rules.Mode.SOLO, false, false)
	combo_target.position = Vector3(2000.0, 0.0, -2.0)
	root.add_child(combo_user)
	root.add_child(combo_target)
	await process_frame
	combo_user.perform_action()
	if not _check(combo_target.current_health < Actor.MAX_HEALTH, "first sarong combo did not hit an enemy in front"): return
	var first_combo_health: float = combo_target.current_health
	combo_user.set("_action_cooldown", 0.0)
	combo_user.perform_action()
	if not _check(int(combo_user.get("combo_step")) == 2 and combo_target.current_health < first_combo_health, "second combo stage did not chain"): return
	combo_user.set("_action_cooldown", 0.0)
	combo_user.perform_action()
	if not _check(int(combo_user.get("combo_step")) == 3 and combo_target.current_health < first_combo_health, "third combo stage did not trigger"): return

	# A front-facing guard blocks a meaningful part of incoming damage.
	var guard_attacker = Actor.new()
	guard_attacker.setup(Catalog.get_character(2), 0, Rules.Mode.SOLO, false, false)
	guard_attacker.position = Vector3(2010.0, 0.0, -4.0)
	var guard_target = Actor.new()
	guard_target.setup(Catalog.get_character(3), 1, Rules.Mode.SOLO, false, false)
	guard_target.position = Vector3(2010.0, 0.0, -2.0)
	root.add_child(guard_attacker)
	root.add_child(guard_target)
	await process_frame
	if not _check(guard_target.activate_guard(), "manual guard did not activate"): return
	if not _check(guard_target.is_guarding, "guard animation state was not exposed to the character rig"): return
	guard_target.apply_game_damage(50.0, guard_attacker)
	if not _check(guard_target.current_health > 160.0, "front-facing guard did not reduce damage"): return

	# Dodge has a short defensive window and consumes stamina.
	var dodge_actor = Actor.new()
	dodge_actor.setup(Catalog.get_character(4), 0, Rules.Mode.SOLO, true, false)
	dodge_actor.position = Vector3(2020.0, 0.0, 0.0)
	var dodge_attacker = Actor.new()
	dodge_attacker.setup(Catalog.get_character(5), 1, Rules.Mode.SOLO, false, false)
	dodge_attacker.position = Vector3(2020.0, 0.0, -3.0)
	root.add_child(dodge_actor)
	root.add_child(dodge_attacker)
	await process_frame
	dodge_actor.set_mobile_input(Vector2(0.0, -1.0))
	var health_before_dodge: float = dodge_actor.current_health
	if not _check(dodge_actor.perform_dodge() and dodge_actor.is_dodging, "dodge dash failed to activate"): return
	dodge_actor.apply_game_damage(70.0, dodge_attacker)
	if not _check(is_equal_approx(dodge_actor.current_health, health_before_dodge), "dodge invulnerability window did not prevent the test hit"): return
	if not _check(dodge_actor.stamina < 100.0, "dodge did not consume stamina"): return
	for combat_actor in [combo_user, combo_target, guard_attacker, guard_target, dodge_actor, dodge_attacker]:
		combat_actor.queue_free()
	await process_frame

	var bike = VehicleScript.new()
	root.add_child(bike)
	await process_frame
	if not _check(bike.get_node_or_null("MotorcycleVisual") != null, "motorcycle visual body missing"): return
	if not _check((bike.get("_wheel_nodes") as Array).size() == 2, "motorcycle wheels not built"): return
	if not _check(bike.get_node_or_null("MotorcycleVisual/HeadLamp") != null, "motorcycle headlamp missing"): return
	bike.queue_free()
	await process_frame

	var test_floor := StaticBody3D.new()
	test_floor.name = "SprintJumpTestFloor"
	var test_floor_shape := CollisionShape3D.new()
	var test_floor_box := BoxShape3D.new()
	test_floor_box.size = Vector3(12.0, 0.5, 12.0)
	test_floor_shape.shape = test_floor_box
	test_floor_shape.position.y = -0.25
	test_floor.add_child(test_floor_shape)
	test_floor.position.x = 1000.0
	root.add_child(test_floor)

	var movement_actor = Actor.new()
	movement_actor.setup(Catalog.get_character(2), 0, Rules.Mode.SOLO, true, false)
	movement_actor.position = Vector3(1000.0, 0.04, 0.0)
	root.add_child(movement_actor)
	await physics_frame
	await physics_frame
	movement_actor.set_mobile_input(Vector2(0.0, -1.0))
	movement_actor.set_sprint_active(true)
	await physics_frame
	if not _check(movement_actor.velocity.z < -0.1, "joystick up must move forward along -Z"): return
	if not _check(movement_actor.is_sprinting, "mobile sprint request did not activate"): return
	if not _check(movement_actor.stamina < 100.0, "sprint did not consume stamina"): return
	movement_actor.set_sprint_active(false)
	movement_actor.set_mobile_input(Vector2(0.0, 1.0))
	# Reversing direction must first brake the previous forward velocity.
	# Allow several physics ticks so the assertion checks the final direction,
	# not whether inertia reaches +Z in a single frame.
	for _frame in range(8):
		await physics_frame
	if not _check(movement_actor.velocity.z > 0.1, "joystick down must move backward along +Z"): return
	movement_actor.set_mobile_input(Vector2.ZERO)
	await physics_frame
	movement_actor.stamina = 100.0
	if not _check(movement_actor.is_on_floor(), "jump test actor did not settle on the floor"): return
	if not _check(movement_actor.perform_jump(), "jump should start while grounded with stamina"): return
	if not _check(movement_actor.velocity.y > 0.0, "jump did not apply upward velocity"): return
	var swimmer = Actor.new()
	swimmer.setup(Catalog.get_character(3), 0, Rules.Mode.SOLO, true, false)
	swimmer.position = Vector3(1002.0, 0.04, 0.0)
	root.add_child(swimmer)
	await physics_frame
	swimmer.set_swimming(true, 1.8)
	if not _check(swimmer.is_swimming, "water entry did not activate swimming state"): return
	swimmer.set_mobile_input(Vector2(0.0, -1.0))
	await physics_frame
	if not _check(swimmer.velocity.z < 0.0, "swimming input did not move the character"): return
	swimmer.set_swimming(false, 1.8)
	swimmer.queue_free()
	movement_actor.queue_free()
	test_floor.queue_free()
	await process_frame

	var career := {
		"level":1, "xp":0, "coins":0, "matches":0, "wins":0,
		"eliminations":0, "best_placement":50, "missions":[], "achievements":[]
	}
	Progression.record_match(career, true, 10, 1, 240)
	if not _check(int(career["matches"]) == 1, "assertion at smoke_test.gd:64"): return
	if not _check(int(career["wins"]) == 1, "assertion at smoke_test.gd:65"): return
	if not _check(int(career["damage_dealt"]) == 240, "assertion at smoke_test.gd:66"): return
	if not _check(career["achievements"].has("first_win"), "assertion at smoke_test.gd:67"): return
	if not _check(career["achievements"].has("ten_eliminations"), "assertion at smoke_test.gd:68"): return
	if not _check(Progression.claim_mission(career, "eliminations_10"), "assertion at smoke_test.gd:69"): return
	if not _check(not Progression.claim_mission(career, "eliminations_10"), "assertion at smoke_test.gd:70"): return
	if not _check(int(career["coins"]) > 0, "assertion at smoke_test.gd:71"): return

	var settings := Settings.load_data()
	if not _check(float(settings.get("camera_sensitivity", 0.0)) > 0.0, "assertion at smoke_test.gd:74"): return
	if not _check(int(settings.get("target_fps", 0)) >= 30, "assertion at smoke_test.gd:75"): return

	var profile := Profile.load_data()
	if not _check(int(profile.get("level", 0)) >= 1, "assertion at smoke_test.gd:78"): return
	if not _check(Profile.save_data(profile), "assertion at smoke_test.gd:79"): return

	var game_scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(game_scene)
	await process_frame
	game_scene.call("_start_match", Rules.Mode.SQUAD, true, 0)
	await process_frame
	var participants: Array = game_scene.get("all_actors")
	if not _check(participants.size() == 50, "assertion at smoke_test.gd:87"): return

	game_scene.call("_start_match", Rules.Mode.DUO, true, 2, 24, 2, "armor-one")
	await process_frame
	participants = game_scene.get("all_actors")
	if not _check(participants.size() == 24, "assertion at smoke_test.gd:92"): return
	if not _check((participants[1] as PlayerActor).bot_difficulty == 2, "assertion at smoke_test.gd:93"): return
	if not _check((participants[0] as PlayerActor).inventory.has("armor-one"), "assertion at smoke_test.gd:94"): return

	game_scene.call("_start_match", Rules.Mode.SOLO, false, 0, 1, 0, "medical-kit")
	await process_frame
	participants = game_scene.get("all_actors")
	if not _check(participants.size() == 1, "assertion at smoke_test.gd:99"): return
	if not _check((participants[0] as PlayerActor).inventory.has("medical-kit"), "assertion at smoke_test.gd:100"): return
	var hud = game_scene.get("hud")
	if not _check(is_instance_valid(hud), "assertion at smoke_test.gd:102"): return
	var village_nodes: Array = game_scene.get_tree().get_nodes_in_group("village_npcs")
	if not _check(village_nodes.size() == 12, "12 scheduled village residents did not spawn"): return
	var first_resident: Node = village_nodes[0]
	if not _check(first_resident is CharacterBody3D and first_resident.get_node_or_null("HeroVisual") != null, "resident character visual or body missing"): return
	if not _check(first_resident.has_method("interact_with_player"), "resident interaction endpoint missing"): return
	var resident_dialogue := str(first_resident.call("interact_with_player", (first_resident as Node3D).global_position + Vector3(0.0,0.0,2.0)))
	if not _check(resident_dialogue.contains(":"), "resident did not return a dialogue line"): return
	first_resident.call("set_daylight", 0.0)
	if not _check(bool(first_resident.call("is_night_routine")), "resident did not switch to nighttime home routine"): return
	if not _check(str(first_resident.call("get_routine_state")) in ["PULANG", "ISTIRAHAT"], "night schedule state is invalid"): return
	first_resident.call("set_daylight", 0.65)
	if not _check(not bool(first_resident.call("is_night_routine")), "resident did not resume daytime route"): return
	if not _check(village_nodes.size() == 12, "village residents must remain separate from match roster"): return
	var weather: Node = game_scene.get_node_or_null("NusantaraWeather")
	if not _check(is_instance_valid(weather), "dynamic Nusantara weather controller missing"): return
	if not _check(int(weather.call("get_rain_particle_count")) >= 1, "mobile rain particle system was not created"): return
	var rain_mesh_test := weather.get_node_or_null("RainParticles") as CPUParticles3D
	if not _check(is_instance_valid(rain_mesh_test) and rain_mesh_test.mesh != null, "CPU rain mesh is missing"): return
	weather.call("update_weather", 50.0, 0.55, Vector3.ZERO)
	if not _check(str(weather.call("get_state_name")) == "GERIMIS", "weather did not advance into drizzle"): return
	var rain_particles := weather.get_node_or_null("RainParticles") as CPUParticles3D
	if not _check(is_instance_valid(rain_particles) and rain_particles.emitting, "drizzle did not activate rain particles"): return
	weather.call("update_weather", 31.0, 0.55, Vector3.ZERO)
	if not _check(str(weather.call("get_state_name")) == "HUJAN TROPIS" and rain_particles.emitting, "tropical storm transition failed"): return
	if not _check(int(weather.call("get_rain_particle_count")) == 380, "heavy tropical rain did not increase particle density"): return
	if not _check(SupplyDropScript != null, "supply drop visual script failed to preload"): return
	game_scene.set("match_time", 60.0)
	game_scene.call("_update_supply_drop_event")
	var hud_message: Label = hud.get("_message_label")
	if not _check(is_instance_valid(hud_message) and hud_message.text.contains("10 DETIK"), "supply drop warning did not appear before landing"): return
	var loot_count_before_drop: int = game_scene.get_tree().get_nodes_in_group("loot").size()
	game_scene.set("match_time", 70.1)
	game_scene.call("_update_supply_drop_event")
	await process_frame
	var active_drops: Array = game_scene.get_tree().get_nodes_in_group("supply_drops")
	if not _check(active_drops.size() == 1, "scheduled supply drop did not spawn"): return
	if not _check(game_scene.get_tree().get_nodes_in_group("loot").size() == loot_count_before_drop + 4, "supply drop must grant four rare pickups"): return
	var supply_visual: Node = active_drops[0]
	if not _check(supply_visual.get_node_or_null("CrateBody") != null and supply_visual.get_node_or_null("SupplyDropBeam") != null and supply_visual.get_node_or_null("BeaconLight") != null, "supply crate beacon visual incomplete"): return
	if not _check(int(game_scene.get("_supply_drop_count")) == 1, "supply drop counter did not update"): return
	if not _check(hud.has_signal("dodge_pressed") and hud.has_signal("guard_pressed"), "mobile combat buttons are not connected"): return
	if not _check(is_instance_valid(hud.get("_minimap")), "assertion at smoke_test.gd:103"): return
	if not _check(game_scene.get("_world_environment") != null and game_scene.get("_sky_material") != null, "dynamic world lighting cycle is not initialized"): return
	if not _check(hud.has_character_preview(), "Blender hero preview not displayed in lobby"): return
	if not _check(ResourceLoader.exists("res://assets/characters/portraits/bima.png"), "matching Blender-rendered character portrait missing"): return
	var portrait: TextureRect = hud.get("_character_portrait")
	if not _check(is_instance_valid(portrait) and portrait.texture != null, "character selection portrait is not connected"): return
	if not _check(game_scene.get_tree().get_nodes_in_group("enterable_houses").size() >= 14, "enterable house shells missing"): return
	if not _check(game_scene.get_tree().get_nodes_in_group("interactable_doors").size() >= 14, "animated house doors missing"): return
	if not _check(game_scene.get_tree().get_nodes_in_group("water_volumes").size() >= 2, "river and ocean swim volumes missing"): return
	if not _check(ResourceLoader.exists("res://assets/interiors/rumah_nusantara.glb"), "Blender interior furniture GLB missing"): return
	hud.set_stamina(64.0)
	if not _check(is_equal_approx(hud.get_stamina_value(), 64.0), "stamina meter not connected"): return
	if not _check(game_scene.get_tree().get_nodes_in_group("imported_realistic_trees").size() >= 30, "full-size textured tree assets missing from the forest"): return
	if not _check(game_scene.get_node_or_null("NusantaraWorldDetails") != null, "assertion at smoke_test.gd:104"): return
	var world_details: Node = game_scene.get_node("NusantaraWorldDetails")
	if not _check(game_scene.get_tree().get_nodes_in_group("imported_city_buildings").size() == 21, "21 imported city buildings were not placed"): return
	var dynamic_grass := game_scene.get_node_or_null("DynamicGrass") as MultiMeshInstance3D
	if not _check(is_instance_valid(dynamic_grass) and dynamic_grass.multimesh != null and dynamic_grass.multimesh.instance_count == 2800, "wind and footstep grass field missing"): return
	var grass_material := dynamic_grass.material_override as ShaderMaterial
	if not _check(is_instance_valid(grass_material) and grass_material.shader != null, "grass response shader missing"): return
	var pbr_road := WorldAssets.make_pbr_material("asphalt", 6.0)
	if not _check(pbr_road != null and pbr_road.albedo_texture != null and pbr_road.normal_texture != null, "PBR asphalt maps are not decoded"): return
	if not _check(world_details.find_child("BeachKiosk", true, false) != null, "beach district dressing missing"): return
	var character_info: Label = hud.get("_character_info_label")
	if not _check(is_instance_valid(character_info), "assertion at smoke_test.gd:106"): return
	if not _check(character_info.text.contains("SKILL:"), "assertion at smoke_test.gd:107"): return
	if not _check(character_info.text.contains("ULTIMATE:"), "assertion at smoke_test.gd:108"): return

	game_scene.queue_free()
	await process_frame

	print("PERANG SARUNG V1.10 smoke tests passed: 12 interactive village NPCs with scheduled day/night routines and dialogue, Blender-rigged heroes, 22 animation clips, 3-stage combos, tactical bots, dodge/guard, dynamic weather, supply drops, swimming, enterable homes, CC0 PBR world, Android controls and 50-player offline bot fill.")
	quit()
