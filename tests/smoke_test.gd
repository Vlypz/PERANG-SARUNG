extends SceneTree

const Rules = preload("res://scripts/match_rules.gd")
const Actor = preload("res://scripts/player_actor.gd")
const Catalog = preload("res://scripts/character_catalog.gd")
const Profile = preload("res://scripts/local_profile.gd")
const Progression = preload("res://scripts/progression_system.gd")
const Settings = preload("res://scripts/local_settings.gd")
const HeroVisualScript = preload("res://scripts/hero_visual.gd")


func _check(condition: bool, description: String) -> bool:
	if condition:
		return true
	printerr("SMOKE TEST FAILURE: " + description)
	quit(1)
	return false


func _initialize() -> void:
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
		if not _check(hero_visual.get_skeleton_bone_count() >= 23, "incomplete armature: " + str(hero_profile.get("id"))): return
		var clips := hero_visual.get_model_animation_names()
		for expected_clip in ["Idle", "Run", "SarungAction", "Skill", "Ultimate", "Hit", "Knockdown", "Blink", "Talk"]:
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
	if not _check(is_instance_valid(hud.get("_minimap")), "assertion at smoke_test.gd:103"): return
	if not _check(hud.has_character_preview(), "Blender hero preview not displayed in lobby"): return
	if not _check(game_scene.get_node_or_null("NusantaraWorldDetails") != null, "assertion at smoke_test.gd:104"): return
	var character_info: Label = hud.get("_character_info_label")
	if not _check(is_instance_valid(character_info), "assertion at smoke_test.gd:106"): return
	if not _check(character_info.text.contains("SKILL:"), "assertion at smoke_test.gd:107"): return
	if not _check(character_info.text.contains("ULTIMATE:"), "assertion at smoke_test.gd:108"): return

	game_scene.queue_free()
	await process_frame

	print("PERANG SARUNG V1.02 smoke tests passed: 12 hero abilities, 12 Blender-rigged hero models, nine imported animation clips per hero including blink and talk facial clips, action/skill animation hooks, damage states, map detail layer, hero lobby profile, match rules, progression, settings, minimap, loadouts, bot matches and training.")
	quit()
