extends RefCounted
class_name MatchRules

enum Mode {
	SOLO,
	DUO,
	SQUAD
}

const MAX_PLAYERS: int = 50
const REVIVE_SECONDS: float = 6.0
const REVIVE_HEALTH: float = 50.0
const STARTING_HEALTH: float = 200.0

static func team_size(mode: int) -> int:
	match mode:
		Mode.DUO:
			return 2
		Mode.SQUAD:
			return 4
		_:
			return 1

static func mode_name(mode: int) -> String:
	match mode:
		Mode.DUO:
			return "DUO"
		Mode.SQUAD:
			return "SQUAD"
		_:
			return "SOLO"
