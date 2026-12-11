extends SceneTree

const Rules = preload("res://scripts/match_rules.gd")
const Actor = preload("res://scripts/player_actor.gd")


func _initialize() -> void:
	assert(Rules.team_size(Rules.Mode.SOLO) == 1)
	assert(Rules.team_size(Rules.Mode.DUO) == 2)
	assert(Rules.team_size(Rules.Mode.SQUAD) == 4)
	assert(Rules.MAX_PLAYERS == 50)

	var solo = Actor.new()
	solo.setup("Solo test", 0, Rules.Mode.SOLO, false, false, Color.BLUE, Color.RED, Color.YELLOW, Color.BLACK)
	root.add_child(solo)
	solo.apply_game_damage(200.0)
	assert(solo.life_state == Actor.LifeState.ELIMINATED)
	solo.queue_free()

	var squad = Actor.new()
	squad.setup("Squad test", 1, Rules.Mode.SQUAD, false, false, Color.BLUE, Color.RED, Color.YELLOW, Color.BLACK)
	root.add_child(squad)
	squad.apply_game_damage(200.0)
	assert(squad.life_state == Actor.LifeState.KNOCKED_DOWN)
	squad.set_armor(2, 100.0)
	assert(is_equal_approx(squad.armor_durability, 100.0))
	squad.queue_free()

	print("PERANG SARUNG smoke tests passed: match sizes, Solo elimination, Squad knockdown, and armor setup.")
	quit()
