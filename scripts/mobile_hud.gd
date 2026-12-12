extends CanvasLayer
class_name MobileHUD

signal movement_changed(value: Vector2)
signal camera_look_changed(delta: Vector2)
signal action_pressed
signal skill_pressed
signal ultimate_pressed
signal revive_pressed
signal item_pressed
signal vehicle_pressed
signal interact_pressed
signal dodge_pressed
signal guard_pressed
signal jump_pressed
signal sprint_changed(active: bool)
signal start_match(mode: int, bots: bool, character_index: int, match_size: int, bot_difficulty: int, loadout_id: String)
signal restart_pressed
signal mission_claim_requested(mission_id: String)
signal settings_changed(settings: Dictionary)

const JOYSTICK_SCRIPT = preload("res://scripts/virtual_joystick.gd")
const MINIMAP_SCRIPT = preload("res://scripts/minimap.gd")
const HERO_VISUAL_SCRIPT = preload("res://scripts/hero_visual.gd")

var _status_label: Label
var _message_label: Label
var _stamina_bar: ProgressBar
var _profile_label: Label
var _character_info_label: Label
var _character_portrait: TextureRect
var _character_preview_world: Node3D
var _character_preview_hero: HeroVisual
var _character_preview_viewport: SubViewport
var _bots_check: CheckButton
var _mode_select: OptionButton
var _character_select: OptionButton
var _bot_count_select: OptionButton
var _difficulty_select: OptionButton
var _loadout_select: OptionButton
var _lobby: Control
var _result_panel: Control
var _result_label: Label
var _look_finger: int = -1
var _last_match_settings: Dictionary = {}
var _in_match := false
var _minimap: MatchMiniMap
var _profile_data: Dictionary = {}
var _missions_panel: PanelContainer
var _missions_stack: VBoxContainer
var _settings_panel: PanelContainer
var _sensitivity_slider: HSlider
var _volume_slider: HSlider
var _graphics_select: OptionButton
var _achievement_dialog: AcceptDialog
var _game_root: Control


func _ready() -> void:
	_build_hud()
	_build_lobby()
	_build_results()
	_build_missions_panel()
	_build_settings_panel()
	_build_achievement_dialog()
	_apply_modern_theme()
	_show_lobby()


func _build_hud() -> void:
	var root := Control.new()
	root.name = "GameHUD"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_game_root = root
	add_child(root)

	var joystick = JOYSTICK_SCRIPT.new()
	joystick.name = "MovementJoystick"
	joystick.anchor_left = 0.0
	joystick.anchor_top = 1.0
	joystick.anchor_right = 0.0
	joystick.anchor_bottom = 1.0
	joystick.offset_left = 22.0
	joystick.offset_top = -188.0
	joystick.offset_right = 190.0
	joystick.offset_bottom = -20.0
	root.add_child(joystick)
	joystick.connect("vector_changed", func(value: Vector2) -> void: movement_changed.emit(value))

	_status_label = Label.new()
	_status_label.position = Vector2(22, 18)
	_status_label.size = Vector2(760, 118)
	_status_label.add_theme_font_size_override("font_size", 17)
	_status_label.add_theme_color_override("font_color", Color(1, 1, 1))
	root.add_child(_status_label)

	_message_label = Label.new()
	_message_label.position = Vector2(22, 116)
	_message_label.size = Vector2(560, 42)
	_message_label.add_theme_font_size_override("font_size", 17)
	_message_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.38))
	root.add_child(_message_label)

	_stamina_bar = ProgressBar.new()
	_stamina_bar.name = "SprintStamina"
	_stamina_bar.anchor_left = 0.0
	_stamina_bar.anchor_top = 1.0
	_stamina_bar.anchor_right = 0.0
	_stamina_bar.anchor_bottom = 1.0
	_stamina_bar.offset_left = 24.0
	_stamina_bar.offset_top = -218.0
	_stamina_bar.offset_right = 190.0
	_stamina_bar.offset_bottom = -202.0
	_stamina_bar.min_value = 0.0
	_stamina_bar.max_value = 100.0
	_stamina_bar.value = 100.0
	_stamina_bar.show_percentage = false
	_stamina_bar.tooltip_text = "Stamina untuk sprint dan melompat"
	root.add_child(_stamina_bar)

	_minimap = MINIMAP_SCRIPT.new()
	_minimap.name = "MatchMiniMap"
	_minimap.anchor_left = 1.0
	_minimap.anchor_top = 0.0
	_minimap.anchor_right = 1.0
	_minimap.anchor_bottom = 0.0
	_minimap.offset_left = -190.0
	_minimap.offset_top = 18.0
	_minimap.offset_right = -22.0
	_minimap.offset_bottom = 186.0
	root.add_child(_minimap)

	_add_action_button(root, "AKSI", -166, -98, -22, -38, func() -> void: action_pressed.emit())
	_add_action_button(root, "SKILL", -310, -98, -174, -38, func() -> void: skill_pressed.emit())
	_add_action_button(root, "ULTI", -166, -170, -22, -110, func() -> void: ultimate_pressed.emit())
	_add_action_button(root, "REVIVE", -310, -170, -174, -110, func() -> void: revive_pressed.emit())
	_add_action_button(root, "ITEM", -238, -242, -94, -182, func() -> void: item_pressed.emit())
	_add_action_button(root, "KENDARAAN", -310, -242, -166, -182, func() -> void: vehicle_pressed.emit())
	_add_action_button(root, "LOMPAT", -166, -314, -22, -254, func() -> void: jump_pressed.emit())
	_add_hold_button(root, "SPRINT", -310, -314, -166, -254)
	_add_action_button(root, "INTERAKSI", -310, -386, -166, -326, func() -> void: interact_pressed.emit())
	_add_action_button(root, "DODGE", -166, -386, -22, -326, func() -> void: dodge_pressed.emit())
	_add_action_button(root, "TANGKIS", -310, -458, -166, -398, func() -> void: guard_pressed.emit())


func _apply_modern_theme() -> void:
	var theme := Theme.new()
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.035, 0.075, 0.105, 0.94)
	panel_style.border_color = Color(0.18, 0.62, 0.74, 0.68)
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(22)
	panel_style.content_margin_left = 18.0
	panel_style.content_margin_right = 18.0
	panel_style.content_margin_top = 16.0
	panel_style.content_margin_bottom = 16.0
	panel_style.shadow_color = Color(0.0, 0.0, 0.0, 0.22)
	panel_style.shadow_size = 10
	panel_style.shadow_offset = Vector2(0.0, 4.0)
	theme.set_stylebox("panel", "PanelContainer", panel_style)
	var normal := _make_modern_button_style(Color(0.075, 0.15, 0.19, 0.96), Color(0.17, 0.47, 0.55, 0.7))
	var hover := _make_modern_button_style(Color(0.10, 0.25, 0.30, 1.0), Color(0.24, 0.78, 0.88, 0.95))
	var pressed := _make_modern_button_style(Color(0.04, 0.38, 0.47, 1.0), Color(0.38, 0.86, 0.94, 1.0))
	var disabled := _make_modern_button_style(Color(0.07, 0.10, 0.12, 0.8), Color(0.18, 0.25, 0.27, 0.6))
	for type_name in ["Button", "OptionButton"]:
		theme.set_stylebox("normal", type_name, normal)
		theme.set_stylebox("hover", type_name, hover)
		theme.set_stylebox("pressed", type_name, pressed)
		theme.set_stylebox("focus", type_name, hover)
		theme.set_stylebox("disabled", type_name, disabled)
		theme.set_color("font_color", type_name, Color(0.90, 0.97, 1.0))
		theme.set_color("font_hover_color", type_name, Color(1.0, 1.0, 1.0))
		theme.set_color("font_pressed_color", type_name, Color(0.95, 1.0, 1.0))
		theme.set_color("font_disabled_color", type_name, Color(0.48, 0.58, 0.62))
		theme.set_font_size("font_size", type_name, 16)
	var progress_bg := StyleBoxFlat.new()
	progress_bg.bg_color = Color(0.035, 0.075, 0.09, 0.94)
	progress_bg.set_corner_radius_all(8)
	var progress_fill := StyleBoxFlat.new()
	progress_fill.bg_color = Color(0.12, 0.78, 0.69, 1.0)
	progress_fill.set_corner_radius_all(8)
	theme.set_stylebox("background", "ProgressBar", progress_bg)
	theme.set_stylebox("fill", "ProgressBar", progress_fill)
	for control in [_game_root, _lobby, _result_panel, _missions_panel, _settings_panel]:
		if is_instance_valid(control):
			control.theme = theme


func _make_modern_button_style(background: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(16)
	style.content_margin_left = 14.0
	style.content_margin_right = 14.0
	style.content_margin_top = 8.0
	style.content_margin_bottom = 8.0
	style.shadow_color = Color(0.0, 0.0, 0.0, 0.20)
	style.shadow_size = 5
	style.shadow_offset = Vector2(0.0, 2.0)
	return style


func _add_action_button(root: Control, label_text: String, left: float, top: float, right: float, bottom: float, callback: Callable) -> void:
	var button := Button.new()
	button.text = label_text
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 17)
	button.anchor_left = 1.0
	button.anchor_top = 1.0
	button.anchor_right = 1.0
	button.anchor_bottom = 1.0
	button.offset_left = left
	button.offset_top = top
	button.offset_right = right
	button.offset_bottom = bottom
	button.pressed.connect(callback)
	root.add_child(button)


func _add_hold_button(root: Control, label_text: String, left: float, top: float, right: float, bottom: float) -> void:
	var button := Button.new()
	button.text = label_text
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 17)
	button.anchor_left = 1.0
	button.anchor_top = 1.0
	button.anchor_right = 1.0
	button.anchor_bottom = 1.0
	button.offset_left = left
	button.offset_top = top
	button.offset_right = right
	button.offset_bottom = bottom
	button.button_down.connect(func() -> void: sprint_changed.emit(true))
	button.button_up.connect(func() -> void: sprint_changed.emit(false))
	root.add_child(button)


func set_stamina(value: float) -> void:
	if is_instance_valid(_stamina_bar):
		_stamina_bar.value = clampf(value, 0.0, 100.0)


func get_stamina_value() -> float:
	return float(_stamina_bar.value) if is_instance_valid(_stamina_bar) else 0.0


func _build_lobby() -> void:
	_lobby = Control.new()
	_lobby.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_lobby.z_index = 20
	add_child(_lobby)

	var shade := ColorRect.new()
	shade.color = Color(0.025, 0.055, 0.08, 0.9)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_lobby.add_child(shade)

	var panel := PanelContainer.new()
	panel.anchor_left = 0.5
	panel.anchor_top = 0.5
	panel.anchor_right = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -285
	panel.offset_top = -340
	panel.offset_right = 285
	panel.offset_bottom = 340
	_lobby.add_child(panel)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_child(scroll)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 7)
	stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(stack)

	var title := Label.new()
	title.text = "PERANG SARUNG"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 34)
	stack.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "BATTLE ISLAND • V1.09"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 15)
	stack.add_child(subtitle)

	_profile_label = Label.new()
	_profile_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_profile_label.add_theme_font_size_override("font_size", 16)
	stack.add_child(_profile_label)

	var mode_label := Label.new()
	mode_label.text = "MODE PERTANDINGAN"
	stack.add_child(mode_label)
	_mode_select = OptionButton.new()
	_mode_select.add_item("Solo")
	_mode_select.add_item("Duo")
	_mode_select.add_item("Squad")
	_mode_select.select(2)
	stack.add_child(_mode_select)

	var character_label := Label.new()
	character_label.text = "PILIH KARAKTER"
	stack.add_child(character_label)
	_character_select = OptionButton.new()
	for character in CharacterCatalog.all_characters():
		_character_select.add_item("%s — %s" % [character["name"], character["role"]])
	_character_select.item_selected.connect(_on_character_selected)
	stack.add_child(_character_select)

	_character_portrait = TextureRect.new()
	_character_portrait.name = "SelectedHeroPortrait"
	_character_portrait.custom_minimum_size = Vector2(0.0, 176.0)
	_character_portrait.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_character_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_character_portrait.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	stack.add_child(_character_portrait)

	_character_info_label = Label.new()
	_character_info_label.name = "SelectedHeroAbilities"
	_character_info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_character_info_label.custom_minimum_size = Vector2(0.0, 72.0)
	_character_info_label.add_theme_font_size_override("font_size", 15)
	_character_info_label.add_theme_color_override("font_color", Color(0.83, 0.91, 1.0))
	stack.add_child(_character_info_label)
	_create_character_preview(stack)
	_on_character_selected(_character_select.selected)

	_bots_check = CheckButton.new()
	_bots_check.text = "Aktifkan BOT offline"
	_bots_check.button_pressed = true
	stack.add_child(_bots_check)

	var bot_count_label := Label.new()
	bot_count_label.text = "JUMLAH PESERTA (TERMASUK KAMU)"
	stack.add_child(bot_count_label)
	_bot_count_select = OptionButton.new()
	for amount in [12, 24, 36, 50]:
		_bot_count_select.add_item("%d peserta" % amount)
	_bot_count_select.select(3)
	stack.add_child(_bot_count_select)

	var difficulty_label := Label.new()
	difficulty_label.text = "KESULITAN BOT"
	stack.add_child(difficulty_label)
	_difficulty_select = OptionButton.new()
	_difficulty_select.add_item("Santai")
	_difficulty_select.add_item("Normal")
	_difficulty_select.add_item("Tangguh")
	_difficulty_select.select(1)
	stack.add_child(_difficulty_select)

	var loadout_label := Label.new()
	loadout_label.text = "PERLENGKAPAN AWAL"
	stack.add_child(loadout_label)
	_loadout_select = OptionButton.new()
	_loadout_select.add_item("Kotak P3K")
	_loadout_select.add_item("Pelindung Dasar")
	_loadout_select.add_item("Minuman Energi")
	stack.add_child(_loadout_select)

	var note := Label.new()
	note.text = "Tanpa BOT = latihan solo. Bot mengisi pertandingan offline sampai jumlah peserta yang dipilih."
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(note)

	var start := Button.new()
	start.text = "MULAI PERTANDINGAN"
	start.custom_minimum_size = Vector2(0, 52)
	start.add_theme_font_size_override("font_size", 21)
	start.pressed.connect(_on_start_pressed)
	stack.add_child(start)

	var menu_row := HBoxContainer.new()
	stack.add_child(menu_row)
	var missions_button := Button.new()
	missions_button.text = "MISI"
	missions_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	missions_button.pressed.connect(_show_missions)
	menu_row.add_child(missions_button)
	var achievements_button := Button.new()
	achievements_button.text = "PRESTASI"
	achievements_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	achievements_button.pressed.connect(_show_achievements)
	menu_row.add_child(achievements_button)
	var settings_button := Button.new()
	settings_button.text = "PENGATURAN"
	settings_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	settings_button.pressed.connect(_show_settings)
	menu_row.add_child(settings_button)


func _build_results() -> void:
	_result_panel = Control.new()
	_result_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_result_panel.z_index = 30
	_result_panel.visible = false
	add_child(_result_panel)

	var shade := ColorRect.new()
	shade.color = Color(0.02, 0.04, 0.06, 0.86)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_result_panel.add_child(shade)

	var panel := PanelContainer.new()
	panel.anchor_left = 0.5
	panel.anchor_top = 0.5
	panel.anchor_right = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -250
	panel.offset_top = -170
	panel.offset_right = 250
	panel.offset_bottom = 170
	_result_panel.add_child(panel)

	var stack := VBoxContainer.new()
	panel.add_child(stack)
	_result_label = Label.new()
	_result_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_result_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_result_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_result_label.add_theme_font_size_override("font_size", 22)
	stack.add_child(_result_label)

	var replay := Button.new()
	replay.text = "MAIN LAGI"
	replay.custom_minimum_size = Vector2(0, 54)
	replay.pressed.connect(func() -> void:
		_result_panel.visible = false
		restart_pressed.emit()
	)
	stack.add_child(replay)

	var lobby_button := Button.new()
	lobby_button.text = "KEMBALI KE LOBBY"
	lobby_button.pressed.connect(_show_lobby)
	stack.add_child(lobby_button)


func _build_missions_panel() -> void:
	_missions_panel = PanelContainer.new()
	_missions_panel.anchor_left = 0.5
	_missions_panel.anchor_top = 0.5
	_missions_panel.anchor_right = 0.5
	_missions_panel.anchor_bottom = 0.5
	_missions_panel.offset_left = -245
	_missions_panel.offset_top = -260
	_missions_panel.offset_right = 245
	_missions_panel.offset_bottom = 260
	_missions_panel.z_index = 50
	_missions_panel.visible = false
	add_child(_missions_panel)

	var outer := VBoxContainer.new()
	_missions_panel.add_child(outer)
	var heading := Label.new()
	heading.text = "MISI PERJALANAN"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 24)
	outer.add_child(heading)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	outer.add_child(scroll)
	_missions_stack = VBoxContainer.new()
	_missions_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_missions_stack)
	var close := Button.new()
	close.text = "TUTUP"
	close.pressed.connect(func() -> void: _missions_panel.visible = false)
	outer.add_child(close)


func _build_settings_panel() -> void:
	_settings_panel = PanelContainer.new()
	_settings_panel.anchor_left = 0.5
	_settings_panel.anchor_top = 0.5
	_settings_panel.anchor_right = 0.5
	_settings_panel.anchor_bottom = 0.5
	_settings_panel.offset_left = -235
	_settings_panel.offset_top = -220
	_settings_panel.offset_right = 235
	_settings_panel.offset_bottom = 220
	_settings_panel.z_index = 60
	_settings_panel.visible = false
	add_child(_settings_panel)

	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 12)
	_settings_panel.add_child(stack)
	var title := Label.new()
	title.text = "PENGATURAN PERMAINAN"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 23)
	stack.add_child(title)

	var sensitivity_label := Label.new()
	sensitivity_label.text = "Sensitivitas kamera"
	stack.add_child(sensitivity_label)
	_sensitivity_slider = HSlider.new()
	_sensitivity_slider.min_value = 0.0015
	_sensitivity_slider.max_value = 0.009
	_sensitivity_slider.step = 0.0005
	_sensitivity_slider.value = 0.004
	stack.add_child(_sensitivity_slider)

	var volume_label := Label.new()
	volume_label.text = "Volume utama"
	stack.add_child(volume_label)
	_volume_slider = HSlider.new()
	_volume_slider.min_value = 0
	_volume_slider.max_value = 100
	_volume_slider.step = 5
	_volume_slider.value = 75
	stack.add_child(_volume_slider)

	var quality_label := Label.new()
	quality_label.text = "Kualitas grafis"
	stack.add_child(quality_label)
	_graphics_select = OptionButton.new()
	_graphics_select.add_item("Hemat baterai (30 FPS)")
	_graphics_select.add_item("Seimbang (45 FPS)")
	_graphics_select.add_item("Tinggi (60 FPS)")
	_graphics_select.select(1)
	stack.add_child(_graphics_select)

	var actions := HBoxContainer.new()
	stack.add_child(actions)
	var save := Button.new()
	save.text = "SIMPAN"
	save.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	save.pressed.connect(_save_settings)
	actions.add_child(save)
	var cancel := Button.new()
	cancel.text = "BATAL"
	cancel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cancel.pressed.connect(func() -> void: _settings_panel.visible = false)
	actions.add_child(cancel)


func _build_achievement_dialog() -> void:
	_achievement_dialog = AcceptDialog.new()
	_achievement_dialog.title = "PRESTASI"
	_achievement_dialog.dialog_text = "Belum ada pencapaian."
	add_child(_achievement_dialog)


func _create_character_preview(parent: VBoxContainer) -> void:
	var title := Label.new()
	title.text = "PRATINJAU KARAKTER 3D"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 14)
	parent.add_child(title)

	var container := SubViewportContainer.new()
	container.name = "Hero3DPreview"
	container.custom_minimum_size = Vector2(0.0, 250.0)
	container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	container.stretch = true
	container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(container)

	_character_preview_viewport = SubViewport.new()
	_character_preview_viewport.name = "HeroPreviewViewport"
	_character_preview_viewport.size = Vector2i(600, 350)
	_character_preview_viewport.own_world_3d = true
	_character_preview_viewport.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	_character_preview_viewport.msaa_3d = Viewport.MSAA_2X
	container.add_child(_character_preview_viewport)

	_character_preview_world = Node3D.new()
	_character_preview_world.name = "HeroPreviewWorld"
	_character_preview_viewport.add_child(_character_preview_world)

	var world_environment := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.055, 0.09, 0.13)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.72, 0.79, 0.88)
	environment.ambient_light_energy = 1.0
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_environment.environment = environment
	_character_preview_world.add_child(world_environment)

	var key_light := DirectionalLight3D.new()
	key_light.name = "HeroPreviewKeyLight"
	key_light.rotation_degrees = Vector3(-32.0, -24.0, 0.0)
	key_light.light_energy = 1.45
	key_light.shadow_enabled = true
	_character_preview_world.add_child(key_light)

	var fill_light := OmniLight3D.new()
	fill_light.name = "HeroPreviewFillLight"
	fill_light.position = Vector3(-2.0, 1.8, -1.5)
	fill_light.light_color = Color(0.45, 0.68, 1.0)
	fill_light.light_energy = 0.65
	fill_light.omni_range = 5.0
	_character_preview_world.add_child(fill_light)

	var camera := Camera3D.new()
	camera.name = "HeroPreviewCamera"
	camera.position = Vector3(0.25, 1.55, -4.8)
	camera.fov = 35.0
	_character_preview_world.add_child(camera)
	camera.look_at(Vector3(0.0, 1.12, 0.0), Vector3.UP)
	camera.current = true

	var floor := MeshInstance3D.new()
	floor.name = "HeroPreviewFloor"
	var floor_mesh := PlaneMesh.new()
	floor_mesh.size = Vector2(4.2, 4.2)
	floor.mesh = floor_mesh
	floor.position.y = 0.012
	var floor_material := StandardMaterial3D.new()
	floor_material.albedo_color = Color(0.12, 0.17, 0.21)
	floor_material.roughness = 0.82
	floor.material_override = floor_material
	_character_preview_world.add_child(floor)


func _refresh_character_preview(index: int) -> void:
	if not is_instance_valid(_character_preview_world):
		return
	if is_instance_valid(_character_preview_hero):
		_character_preview_hero.queue_free()
	_character_preview_hero = HERO_VISUAL_SCRIPT.new()
	_character_preview_hero.name = "SelectedHero3D"
	_character_preview_world.add_child(_character_preview_hero)
	_character_preview_hero.build(CharacterCatalog.get_character(index))


func has_character_preview() -> bool:
	return is_instance_valid(_character_preview_hero) and _character_preview_hero.has_blender_model()


func _process(delta: float) -> void:
	if is_instance_valid(_character_preview_hero) and is_instance_valid(_lobby) and _lobby.visible:
		_character_preview_hero.rotation.y = wrapf(_character_preview_hero.rotation.y + delta * 0.16, -PI, PI)


func _on_character_selected(index: int) -> void:
	if not is_instance_valid(_character_info_label):
		return
	var hero := CharacterCatalog.get_character(index)
	if is_instance_valid(_character_portrait):
		var portrait_path := "res://assets/characters/portraits/%s.png" % str(hero.get("id", "bima"))
		_character_portrait.texture = load(portrait_path) as Texture2D if ResourceLoader.exists(portrait_path) else null
	_character_info_label.text = "%s • %s\nSKILL: %s\nULTIMATE: %s" % [
		str(hero.get("name", "Pahlawan")),
		str(hero.get("role", "Petarung")),
		str(hero.get("skill", "Kemampuan utama")),
		str(hero.get("ultimate", "Kemampuan pamungkas"))
	]

	_refresh_character_preview(index)


func _on_start_pressed() -> void:
	var mode := _mode_select.selected
	var bots := _bots_check.button_pressed
	var character_index := _character_select.selected
	var match_size: int = [12, 24, 36, 50][_bot_count_select.selected]
	var difficulty := _difficulty_select.selected
	var loadout_id: String = ["medical-kit", "armor-one", "energy-drink"][_loadout_select.selected]
	if not bots:
		match_size = 1
	_last_match_settings = {
		"mode":mode, "bots":bots, "character":character_index,
		"match_size":match_size, "difficulty":difficulty, "loadout":loadout_id
	}
	_lobby.visible = false
	_result_panel.visible = false
	_missions_panel.visible = false
	_settings_panel.visible = false
	_in_match = true
	start_match.emit(mode, bots, character_index, match_size, difficulty, loadout_id)


func _show_lobby() -> void:
	_in_match = false
	if is_instance_valid(_lobby):
		_lobby.visible = true
	if is_instance_valid(_result_panel):
		_result_panel.visible = false
	if is_instance_valid(_missions_panel):
		_missions_panel.visible = false
	if is_instance_valid(_settings_panel):
		_settings_panel.visible = false


func update_profile(data: Dictionary) -> void:
	_profile_data = data.duplicate(true)
	if is_instance_valid(_profile_label):
		_profile_label.text = "LEVEL %d  •  XP %d  •  KOIN %d  •  MENANG %d  •  MAIN %d" % [
			int(data.get("level", 1)), int(data.get("xp", 0)),
			int(data.get("coins", 0)), int(data.get("wins", 0)), int(data.get("matches", 0))
		]
	_refresh_missions()


func _refresh_missions() -> void:
	if not is_instance_valid(_missions_stack):
		return
	for child in _missions_stack.get_children():
		_missions_stack.remove_child(child)
		child.queue_free()
	ProgressionSystem.ensure_profile(_profile_data)
	for mission in _profile_data["missions"]:
		var card := VBoxContainer.new()
		card.add_theme_constant_override("separation", 3)
		_missions_stack.add_child(card)
		var title := Label.new()
		title.text = "%s — %d/%d" % [
			str(mission.get("title", "Misi")),
			int(mission.get("progress", 0)), int(mission.get("target", 1))
		]
		title.add_theme_font_size_override("font_size", 17)
		card.add_child(title)
		var detail := Label.new()
		detail.text = "%s\nHadiah: %d XP + %d koin" % [
			str(mission.get("description", "")),
			int(mission.get("reward_xp", 0)), int(mission.get("reward_coins", 0))
		]
		detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		card.add_child(detail)
		var claim := Button.new()
		if bool(mission.get("claimed", false)):
			claim.text = "SUDAH DIKLAIM"
			claim.disabled = true
		elif int(mission.get("progress", 0)) >= int(mission.get("target", 1)):
			claim.text = "KLAIM HADIAH"
			var mission_id := str(mission.get("id", ""))
			claim.pressed.connect(func() -> void: mission_claim_requested.emit(mission_id))
		else:
			claim.text = "BELUM SELESAI"
			claim.disabled = true
		card.add_child(claim)


func _show_missions() -> void:
	_refresh_missions()
	_missions_panel.visible = true


func _show_achievements() -> void:
	_achievement_dialog.dialog_text = ProgressionSystem.achievement_summary(_profile_data)
	_achievement_dialog.popup_centered(Vector2i(500, 560))


func _show_settings() -> void:
	_settings_panel.visible = true


func set_settings(settings: Dictionary) -> void:
	if is_instance_valid(_sensitivity_slider):
		_sensitivity_slider.value = float(settings.get("camera_sensitivity", 0.004))
	if is_instance_valid(_volume_slider):
		_volume_slider.value = float(settings.get("master_volume", 0.75)) * 100.0
	if is_instance_valid(_graphics_select):
		_graphics_select.select(clampi(int(settings.get("graphics_quality", 1)), 0, 2))


func _save_settings() -> void:
	var fps_values := [30, 45, 60]
	var settings := {
		"camera_sensitivity":_sensitivity_slider.value,
		"master_volume":_volume_slider.value / 100.0,
		"graphics_quality":_graphics_select.selected,
		"target_fps":fps_values[_graphics_select.selected]
	}
	settings_changed.emit(settings)
	_settings_panel.visible = false


func set_status(value: String) -> void:
	if is_instance_valid(_status_label):
		_status_label.text = value


func show_message(value: String) -> void:
	if is_instance_valid(_message_label):
		_message_label.text = value


func show_results(value: String) -> void:
	_in_match = false
	_result_label.text = value
	_result_panel.visible = true


func update_minimap(position_value: Vector3, team: int, actor_list: Array, radius: float) -> void:
	if is_instance_valid(_minimap):
		_minimap.set_state(position_value, team, actor_list, radius)


func _input(event: InputEvent) -> void:
	if not _in_match:
		return
	if event is InputEventScreenTouch:
		if event.pressed and event.position.x > get_viewport().get_visible_rect().size.x * 0.52:
			_look_finger = event.index
		elif not event.pressed and event.index == _look_finger:
			_look_finger = -1
	elif event is InputEventScreenDrag and event.index == _look_finger:
		camera_look_changed.emit(event.relative)
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		camera_look_changed.emit(event.relative)
