extends Node
class_name ProceduralAudio

const SAMPLE_RATE := 22050
var ambience_player: AudioStreamPlayer
var effect_player: AudioStreamPlayer
var _effects: Dictionary = {}


func _ready() -> void:
	ambience_player = AudioStreamPlayer.new()
	ambience_player.name = "GeneratedIslandAmbience"
	ambience_player.volume_db = -25.0
	add_child(ambience_player)
	effect_player = AudioStreamPlayer.new()
	effect_player.name = "GeneratedGameEffects"
	effect_player.volume_db = -8.0
	add_child(effect_player)
	_effects["action"] = _build_tone(190.0, 0.20, 0.12, 0.72)
	_effects["pickup"] = _build_tone(740.0, 0.13, 0.10, 1.42)
	_effects["skill"] = _build_tone(420.0, 0.34, 0.14, 1.8)
	_effects["win"] = _build_tone(520.0, 0.72, 0.16, 2.0)
	_effects["start"] = _build_tone(320.0, 0.36, 0.11, 1.4)
	_effects["jump"] = _build_tone(260.0, 0.24, 0.13, 2.2)
	_effects["land"] = _build_tone(92.0, 0.18, 0.18, 0.62)
	_effects["sprint"] = _build_tone(175.0, 0.32, 0.08, 1.55)
	_effects["revive"] = _build_tone(380.0, 0.62, 0.12, 2.4)
	_effects["vehicle"] = _build_tone(105.0, 0.52, 0.14, 2.8)
	ambience_player.stream = _build_ambience()
	ambience_player.play()


func play_effect(effect_name: String) -> void:
	if not _effects.has(effect_name) or not is_instance_valid(effect_player):
		return
	effect_player.stream = _effects[effect_name]
	effect_player.play()


func _build_tone(start_frequency: float, duration: float, amplitude: float, end_multiplier: float) -> AudioStreamWAV:
	var sample_count := int(SAMPLE_RATE * duration)
	var bytes := PackedByteArray()
	bytes.resize(sample_count * 2)
	for index in range(sample_count):
		var progress := float(index) / maxf(1.0, float(sample_count - 1))
		var envelope := sin(PI * progress) * (1.0 - progress * 0.3)
		var frequency := lerpf(start_frequency, start_frequency * end_multiplier, progress)
		var sample := sin(TAU * frequency * float(index) / SAMPLE_RATE) * amplitude * envelope
		bytes.encode_s16(index * 2, int(clampf(sample, -1.0, 1.0) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.data = bytes
	return stream


func _build_ambience() -> AudioStreamWAV:
	var duration := 8.0
	var sample_count := int(SAMPLE_RATE * duration)
	var bytes := PackedByteArray()
	bytes.resize(sample_count * 2)
	for index in range(sample_count):
		var time := float(index) / SAMPLE_RATE
		var swell := 0.55 + 0.45 * sin(TAU * time / duration)
		var low_wind := sin(TAU * 82.0 * time) * 0.022
		var soft_tone := sin(TAU * 137.0 * time + sin(time * 0.4)) * 0.012
		var noise := randf_range(-0.012, 0.012)
		var sample := (low_wind + soft_tone + noise) * swell
		bytes.encode_s16(index * 2, int(clampf(sample, -1.0, 1.0) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = sample_count
	stream.data = bytes
	return stream
