extends SceneTree

const Rules = preload("res://scripts/match_rules.gd")
const Actor = preload("res://scripts/player_actor.gd")
const Catalog = preload("res://scripts/character_catalog.gd")
const Profile = preload("res://scripts/local_profile.gd")


func _initialize() -> void:
	assert(Rules.team_size(Rules.Mode.SOLO) == 1)
	assert(Rules.team_size(Rules.Mode.DUO) == 2)
	assert(Rules.team_size(Rules.Mode.SQUAD) == 4)
	assert(Rules.MAX_PLAYERS == 50)
	assert(Catalog.all_characters().size() == 12)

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
	game_scene.call("_start_match", Rules.Mode.SOLO, false, 0)
	await process_frame
	participants = game_scene.get("all_actors")
	assert(participants.size() == 1)
	game_scene.queue_free()
	await process_frame

	print("PERANG SARUNG V1 smoke tests passed: match rules, 12 heroes, survival systems, local profile, 50-actor bot fill, and bot-free training.")
	quit()
