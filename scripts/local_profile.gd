extends RefCounted
class_name LocalProfile

const SAVE_PATH := "user://perang_sarung_profile.cfg"

static func load_data() -> Dictionary:
	var config := ConfigFile.new()
	var defaults := {
		"player_name":"Pemain",
		"level":1,
		"xp":0,
		"coins":0,
		"matches":0,
		"wins":0,
		"eliminations":0,
		"selected_character":0,
		"best_placement":50,
		"missions":[],
		"achievements":[],
		"damage_dealt":0,
		"best_kills":0
	}
	if config.load(SAVE_PATH) == OK:
		for key in defaults.keys():
			defaults[key] = config.get_value("profile", key, defaults[key])
	return ProgressionSystem.ensure_profile(defaults)


static func save_data(data: Dictionary) -> bool:
	ProgressionSystem.ensure_profile(data)
	var config := ConfigFile.new()
	for key in data.keys():
		config.set_value("profile", key, data[key])
	return config.save(SAVE_PATH) == OK


static func record_match(data: Dictionary, won: bool, eliminations: int, placement: int, damage_dealt: int = 0) -> Dictionary:
	ProgressionSystem.record_match(data, won, eliminations, placement, damage_dealt)
	save_data(data)
	return data


static func claim_mission(data: Dictionary, mission_id: String) -> bool:
	var claimed := ProgressionSystem.claim_mission(data, mission_id)
	if claimed:
		save_data(data)
	return claimed
