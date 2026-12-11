extends SceneTree

const Rules = preload("res://scripts/match_rules.gd")
const Actor = preload("res://scripts/player_actor.gd")
const Catalog = preload("res://scripts/character_catalog.gd")
const Profile = preload("res://scripts/local_profile.gd")
const Progression = preload("res://scripts/progression_system.gd")
const Settings = preload("res://scripts/local_settings.gd")
const HeroVisualScript = preload("res://scripts/hero_visual.gd")


func _initialize() -> void:
	assert(Rules.team_size(Rules.Mode.SOLO) == 1)
	assert(Rules.team_size(Rules.Mode.DUO) == 2)
	assert(Rules.team_size(Rules.Mode.SQUAD) == 4)
	assert(Rules.MAX_PLAYERS == 50)
	assert(Catalog.all_characters().size() == 12)
	for hero_profile in Catalog.all_characters():
		assert(str(hero_profile.get("skill", "")).length() > 0)
		assert(str(hero_profile.get("ultimate", "")).length() > 0)

	var hero_visual = HeroVisualScript.new()
	root.add_child(hero_visual)
	hero_visual.build(Catalog.get_character(0))
	await process_frame
	assert(hero_visual.get_node_or_null("RigRoot/Pelvis/TorsoPivot/ArmL") != null)
	assert(hero_visual.get_node_or_null("RigRoot/Pelvis/TorsoPivot/ArmR") != null)
	assert(hero_visual.get_node_or_null("RigRoot/Pelvis/LegL/Knee") != null)
	hero_visual.play_action_animation()
	assert(hero_visual.is_animation_active())
	hero_visual.play_skill_animation()
	assert(hero_visual.is_animation_active())
	hero_visual.queue_free()

	var solo = Actor.new()
	solo.setup(Catalog.get_character(0), 0, Rules.Mode.SOLO, false, false)
	root.add_child(solo)
	solo.apply_game_damage(200.0)
	assert(solo.life_state == Actor.LifeState.ELIMINATED)
	solo.queue_free()

	var squad = Actor.new()
	squad.setup(Catalog.get_character(1), 1, Rules.Mode.SQUAD, false, false)
	root.add_child(squad)
	squad.apply_game_damage(200.0)
	assert(squad.life_state == Actor.LifeState.KNOCKED_DOWN)
	squad.set_armor(2, 100.0)
	assert(is_equal_approx(squad.armor_durability, 100.0))
	squad.queue_free()

	var career := {
		"level":1, "xp":0, "coins":0, "matches":0, "wins":0,
		"eliminations":0, "best_placement":50, "missions":[], "achievements":[]
	}
	Progression.record_match(career, true, 10, 1, 240)
	assert(int(career["matches"]) == 1)
	assert(int(career["wins"]) == 1)
	assert(int(career["damage_dealt"]) == 240)
	assert(career["achievements"].has("first_win"))
	assert(career["achievements"].has("ten_eliminations"))
	assert(Progression.claim_mission(career, "eliminations_10"))
	assert(not Progression.claim_mission(career, "eliminations_10"))
	assert(int(career["coins"]) > 0)

	var settings := Settings.load_data()
	assert(float(settings.get("camera_sensitivity", 0.0)) > 0.0)
	assert(int(settings.get("target_fps", 0)) >= 30)

	var profile := Profile.load_data()
	assert(int(profile.get("level", 0)) >= 1)
	assert(Profile.save_data(profile))

	var game_scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(game_scene)
	await process_frame
	game_scene.call("_start_match", Rules.Mode.SQUAD, true, 0)
	await process_frame
	var participants: Array = game_scene.get("all_actors")
	assert(participants.size() == 50)

	game_scene.call("_start_match", Rules.Mode.DUO, true, 2, 24, 2, "armor-one")
	await process_frame
	participants = game_scene.get("all_actors")
	assert(participants.size() == 24)
	assert((participants[1] as PlayerActor).bot_difficulty == 2)
	assert((participants[0] as PlayerActor).inventory.has("armor-one"))

	game_scene.call("_start_match", Rules.Mode.SOLO, false, 0, 1, 0, "medical-kit")
	await process_frame
	participants = game_scene.get("all_actors")
	assert(participants.size() == 1)
	assert((participants[0] as PlayerActor).inventory.has("medical-kit"))
	var hud = game_scene.get("hud")
	assert(is_instance_valid(hud))
	assert(is_instance_valid(hud.get("_minimap")))
	assert(game_scene.get_node_or_null("NusantaraWorldDetails") != null)
	var character_info: Label = hud.get("_character_info_label")
	assert(is_instance_valid(character_info))
	assert(character_info.text.contains("SKILL:"))
	assert(character_info.text.contains("ULTIMATE:"))

	game_scene.queue_free()
	await process_frame

	print("PERANG SARUNG V1.02 smoke tests passed: 12 hero abilities, articulated hero rig, action/skill animation hooks, damage states, map detail layer, hero lobby profile, match rules, progression, settings, minimap, loadouts, bot matches and training.")
	quit()
