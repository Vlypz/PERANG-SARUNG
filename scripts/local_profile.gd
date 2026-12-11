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
		"best_placement":50
	}
	if config.load(SAVE_PATH) != OK:
		return defaults
	for key in defaults.keys():
		defaults[key] = config.get_value("profile", key, defaults[key])
	return defaults


static func save_data(data: Dictionary) -> bool:
	var config := ConfigFile.new()
	for key in data.keys():
		config.set_value("profile", key, data[key])
	return config.save(SAVE_PATH) == OK


static func record_match(data: Dictionary, won: bool, eliminations: int, placement: int) -> Dictionary:
	data["matches"] = int(data.get("matches", 0)) + 1
	data["wins"] = int(data.get("wins", 0)) + (1 if won else 0)
	data["eliminations"] = int(data.get("eliminations", 0)) + eliminations
	data["xp"] = int(data.get("xp", 0)) + 100 + eliminations * 25 + (250 if won else 0)
	data["coins"] = int(data.get("coins", 0)) + 30 + eliminations * 5 + (100 if won else 0)
	data["best_placement"] = mini(int(data.get("best_placement", 50)), placement)
	while int(data["xp"]) >= int(data["level"]) * 500:
		data["xp"] = int(data["xp"]) - int(data["level"]) * 500
		data["level"] = int(data["level"]) + 1
	save_data(data)
	return data
