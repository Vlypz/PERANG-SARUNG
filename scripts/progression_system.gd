extends RefCounted
class_name ProgressionSystem

const MISSION_DEFINITIONS: Array[Dictionary] = [
	{"id":"matches_3","title":"Turun ke Pulau","description":"Selesaikan 3 pertandingan.","target":3,"reward_xp":180,"reward_coins":90},
	{"id":"eliminations_10","title":"Ahli Strategi","description":"Raih total 10 eliminasi.","target":10,"reward_xp":220,"reward_coins":110},
	{"id":"podium_1","title":"Masuk Tiga Besar","description":"Selesaikan 1 pertandingan di posisi tiga besar.","target":1,"reward_xp":200,"reward_coins":100},
	{"id":"wins_1","title":"Juara Nusantara","description":"Menangkan 1 pertandingan.","target":1,"reward_xp":300,"reward_coins":150}
]

const ACHIEVEMENTS: Array[Dictionary] = [
	{"id":"first_match","title":"Langkah Pertama","description":"Selesaikan pertandingan pertama.","xp":50,"coins":25},
	{"id":"first_win","title":"Juara Pertama","description":"Menangkan pertandingan pertama.","xp":100,"coins":50},
	{"id":"first_elimination","title":"Poin Pertama","description":"Raih eliminasi pertama.","xp":50,"coins":25},
	{"id":"ten_eliminations","title":"Pengumpul Poin","description":"Raih 10 eliminasi kumulatif.","xp":100,"coins":50},
	{"id":"podium","title":"Podium Nusantara","description":"Masuk tiga besar.","xp":100,"coins":50},
	{"id":"five_wins","title":"Lima Kemenangan","description":"Menangkan 5 pertandingan.","xp":250,"coins":125},
	{"id":"ten_matches","title":"Pejuang Konsisten","description":"Selesaikan 10 pertandingan.","xp":150,"coins":75}
]


static func ensure_profile(data: Dictionary) -> Dictionary:
	if not data.has("missions") or not data["missions"] is Array or data["missions"].is_empty():
		var missions: Array[Dictionary] = []
		for definition in MISSION_DEFINITIONS:
			var mission := definition.duplicate(true)
			mission["progress"] = 0
			mission["claimed"] = false
			missions.append(mission)
		data["missions"] = missions
	if not data.has("achievements") or not data["achievements"] is Array:
		data["achievements"] = []
	if not data.has("damage_dealt"):
		data["damage_dealt"] = 0
	if not data.has("best_kills"):
		data["best_kills"] = 0
	return data


static func record_match(data: Dictionary, won: bool, eliminations: int, placement: int, damage_dealt: int = 0) -> Dictionary:
	ensure_profile(data)
	data["matches"] = int(data.get("matches", 0)) + 1
	data["wins"] = int(data.get("wins", 0)) + (1 if won else 0)
	data["eliminations"] = int(data.get("eliminations", 0)) + eliminations
	data["damage_dealt"] = int(data.get("damage_dealt", 0)) + maxi(0, damage_dealt)
	data["best_kills"] = maxi(int(data.get("best_kills", 0)), eliminations)
	data["xp"] = int(data.get("xp", 0)) + 100 + eliminations * 25 + (250 if won else 0)
	data["coins"] = int(data.get("coins", 0)) + 30 + eliminations * 5 + (100 if won else 0)
	data["best_placement"] = mini(int(data.get("best_placement", 50)), placement)

	for mission in data["missions"]:
		if bool(mission.get("claimed", false)):
			continue
		match str(mission.get("id", "")):
			"matches_3":
				mission["progress"] = mini(int(mission["target"]), int(mission.get("progress", 0)) + 1)
			"eliminations_10":
				mission["progress"] = mini(int(mission["target"]), int(mission.get("progress", 0)) + eliminations)
			"podium_1":
				if placement <= 3:
					mission["progress"] = int(mission["target"])
			"wins_1":
				if won:
					mission["progress"] = int(mission["target"])

	var unlocked: Array = data["achievements"]
	var newly_unlocked: Array[String] = []
	if int(data["matches"]) >= 1:
		_unlock(data, "first_match", newly_unlocked)
	if won:
		_unlock(data, "first_win", newly_unlocked)
	if eliminations > 0:
		_unlock(data, "first_elimination", newly_unlocked)
	if int(data["eliminations"]) >= 10:
		_unlock(data, "ten_eliminations", newly_unlocked)
	if placement <= 3:
		_unlock(data, "podium", newly_unlocked)
	if int(data["wins"]) >= 5:
		_unlock(data, "five_wins", newly_unlocked)
	if int(data["matches"]) >= 10:
		_unlock(data, "ten_matches", newly_unlocked)

	for achievement_id in newly_unlocked:
		var achievement := _achievement_by_id(achievement_id)
		data["xp"] = int(data["xp"]) + int(achievement.get("xp", 0))
		data["coins"] = int(data["coins"]) + int(achievement.get("coins", 0))

	_apply_level_progress(data)
	return data


static func claim_mission(data: Dictionary, mission_id: String) -> bool:
	ensure_profile(data)
	for mission in data["missions"]:
		if str(mission.get("id", "")) != mission_id:
			continue
		if bool(mission.get("claimed", false)) or int(mission.get("progress", 0)) < int(mission.get("target", 1)):
			return false
		mission["claimed"] = true
		data["xp"] = int(data.get("xp", 0)) + int(mission.get("reward_xp", 0))
		data["coins"] = int(data.get("coins", 0)) + int(mission.get("reward_coins", 0))
		_apply_level_progress(data)
		return true
	return false


static func mission_summary(data: Dictionary) -> String:
	ensure_profile(data)
	var lines := PackedStringArray()
	for mission in data["missions"]:
		var state := "DIKLAIM" if bool(mission.get("claimed", false)) else "%d/%d" % [int(mission.get("progress", 0)), int(mission.get("target", 1))]
		lines.append("%s — %s\n%s | Hadiah %d XP + %d koin" % [
			str(mission.get("title", "Misi")), state,
			str(mission.get("description", "")),
			int(mission.get("reward_xp", 0)), int(mission.get("reward_coins", 0))
		])
	return "\n\n".join(lines)


static func achievement_summary(data: Dictionary) -> String:
	ensure_profile(data)
	var unlocked: Array = data["achievements"]
	var lines := PackedStringArray()
	for achievement in ACHIEVEMENTS:
		var state := "TERBUKA" if unlocked.has(str(achievement["id"])) else "TERKUNCI"
		lines.append("%s — %s\n%s" % [str(achievement["title"]), state, str(achievement["description"])])
	return "\n\n".join(lines)


static func _unlock(data: Dictionary, achievement_id: String, newly_unlocked: Array[String]) -> void:
	var unlocked: Array = data["achievements"]
	if unlocked.has(achievement_id):
		return
	unlocked.append(achievement_id)
	newly_unlocked.append(achievement_id)


static func _achievement_by_id(achievement_id: String) -> Dictionary:
	for achievement in ACHIEVEMENTS:
		if str(achievement["id"]) == achievement_id:
			return achievement
	return {}


static func _apply_level_progress(data: Dictionary) -> void:
	while int(data.get("xp", 0)) >= int(data.get("level", 1)) * 500:
		data["xp"] = int(data["xp"]) - int(data["level"]) * 500
		data["level"] = int(data["level"]) + 1
