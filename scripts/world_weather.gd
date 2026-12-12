extends Node3D
class_name WorldWeather

var _environment: Environment
var _sunlight: DirectionalLight3D
var _rain: CPUParticles3D
var _weather_index: int = 0
var _weather_timer: float = 0.0
var _lightning_countdown: float = 12.0
var _lightning_flash: float = 0.0

var _weather_states: Array[Dictionary] = [
	{"name":"CERAH", "duration":48.0, "rain":0.0, "light":1.0, "ambient":1.0, "fog":0.0008, "tint":Color(0.62, 0.75, 0.79), "tint_strength":0.0},
	{"name":"GERIMIS", "duration":30.0, "rain":0.38, "light":0.91, "ambient":0.91, "fog":0.0011, "tint":Color(0.47, 0.61, 0.69), "tint_strength":0.22},
	{"name":"HUJAN TROPIS", "duration":34.0, "rain":1.0, "light":0.74, "ambient":0.78, "fog":0.0018, "tint":Color(0.30, 0.43, 0.56), "tint_strength":0.42},
	{"name":"KABUT PESISIR", "duration":26.0, "rain":0.0, "light":0.82, "ambient":0.84, "fog":0.0025, "tint":Color(0.58, 0.67, 0.72), "tint_strength":0.58}
]


func configure(environment: Environment, sun: DirectionalLight3D) -> void:
	_environment = environment
	_sunlight = sun
	_build_rain()


func _build_rain() -> void:
	_rain = CPUParticles3D.new()
	_rain.name = "RainParticles"
	_rain.amount = 380
	_rain.amount_ratio = 0.0
	_rain.lifetime = 0.82
	_rain.emitting = false
	_rain.local_coords = true
	var particle_material := ParticleProcessMaterial.new()
	particle_material.direction = Vector3(0.0, -1.0, 0.0)
	particle_material.spread = 5.0
	particle_material.initial_velocity_min = 23.0
	particle_material.initial_velocity_max = 29.0
	particle_material.gravity = Vector3(0.0, -7.0, 0.0)
	particle_material.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	particle_material.emission_box_extents = Vector3(18.0, 10.0, 18.0)
	_rain.process_material = particle_material
	var rain_mesh := QuadMesh.new()
	rain_mesh.size = Vector2(0.035, 0.72)
	var rain_material := StandardMaterial3D.new()
	rain_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rain_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rain_material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	rain_material.albedo_color = Color(0.55, 0.76, 0.94, 0.62)
	rain_mesh.material = rain_material
	_rain.draw_pass_1 = rain_mesh
	add_child(_rain)


func update_weather(delta: float, daylight: float, focus_position: Vector3) -> void:
	if _environment == null or _sunlight == null or _rain == null:
		return
	_weather_timer += delta
	var current_state: Dictionary = _weather_states[_weather_index]
	if _weather_timer >= float(current_state["duration"]):
		_weather_timer = 0.0
		_weather_index = (_weather_index + 1) % _weather_states.size()
		current_state = _weather_states[_weather_index]
		if _weather_index != 2:
			_lightning_flash = 0.0
			_lightning_countdown = 12.0
	_rain.emitting = float(current_state["rain"]) > 0.0
	_rain.amount_ratio = float(current_state["rain"])
	_rain.global_position = focus_position + Vector3(0.0, 13.0, 0.0)
	if _weather_index == 2:
		_lightning_countdown -= delta
		if _lightning_countdown <= 0.0:
			_lightning_flash = 1.6
			_lightning_countdown = randf_range(10.0, 17.0)
	if _lightning_flash > 0.0:
		_lightning_flash = maxf(0.0, _lightning_flash - delta * 8.5)
	var blend := 1.0 - exp(-delta * 1.8)
	var base_sunlight := lerpf(0.16, 1.28, clampf(daylight, 0.0, 1.0))
	var target_light := base_sunlight * float(current_state["light"]) + _lightning_flash
	_sunlight.light_energy = lerpf(_sunlight.light_energy, target_light, blend)
	_environment.ambient_light_energy = lerpf(
		_environment.ambient_light_energy,
		lerpf(0.22, 0.96, clampf(daylight, 0.0, 1.0)) * float(current_state["ambient"]),
		blend
	)
	_environment.fog_density = lerpf(_environment.fog_density, float(current_state["fog"]), blend)
	var day_fog := Color(0.10, 0.16, 0.31).lerp(Color(0.62, 0.75, 0.79), clampf(daylight, 0.0, 1.0))
	var target_fog: Color = day_fog.lerp(current_state["tint"], float(current_state["tint_strength"]))
	_environment.fog_light_color = _environment.fog_light_color.lerp(target_fog, blend)


func get_state_name() -> String:
	return str(_weather_states[_weather_index]["name"])


func get_rain_particle_count() -> int:
	return _rain.amount if is_instance_valid(_rain) else 0
