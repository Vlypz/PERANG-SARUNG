extends RefCounted
class_name LocalSettings

const SAVE_PATH := "user://perang_sarung_settings.cfg"
const DEFAULTS := {
	"camera_sensitivity":0.004,
	"master_volume":0.75,
	"graphics_quality":1,
	"target_fps":60
}


static func load_data() -> Dictionary:
	var config := ConfigFile.new()
	var data := DEFAULTS.duplicate(true)
	if config.load(SAVE_PATH) == OK:
		for key in DEFAULTS.keys():
			data[key] = config.get_value("settings", key, DEFAULTS[key])
	return data


static func save_data(data: Dictionary) -> bool:
	var config := ConfigFile.new()
	for key in DEFAULTS.keys():
		config.set_value("settings", key, data.get(key, DEFAULTS[key]))
	return config.save(SAVE_PATH) == OK


static func apply_audio(data: Dictionary) -> void:
	var master_index := AudioServer.get_bus_index("Master")
	if master_index >= 0:
		var volume := clampf(float(data.get("master_volume", 0.75)), 0.0, 1.0)
		AudioServer.set_bus_volume_db(master_index, linear_to_db(maxf(volume, 0.001)))
