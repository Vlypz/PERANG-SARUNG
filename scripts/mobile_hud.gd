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
signal start_match(mode: int, bots: bool, character_index: int)
signal restart_pressed

const JOYSTICK_SCRIPT = preload("res://scripts/virtual_joystick.gd")
const MINIMAP_SCRIPT = preload("res://scripts/minimap.gd")

var _status_label: Label
var _message_label: Label
var _profile_label: Label
var _bots_check: CheckButton
var _mode_select: OptionButton
var _character_select: OptionButton
var _lobby: Control
var _result_panel: Control
var _result_label: Label
var _look_finger: int = -1
var _last_match_settings: Dictionary = {}
var _in_match := false
var _minimap: MatchMiniMap


func _ready() -> void:
	_build_hud()
	_build_lobby()
	_build_results()
	_show_lobby()


func _build_hud() -> void:
	var root := Control.new()
	root.name = "GameHUD"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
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
	_status_label.size = Vector2(560, 92)
	_status_label.add_theme_font_size_override("font_size", 19)
	_status_label.add_theme_color_override("font_color", Color(1, 1, 1))
	root.add_child(_status_label)

	_message_label = Label.new()
	_message_label.position = Vector2(22, 116)
	_message_label.size = Vector2(560, 42)
	_message_label.add_theme_font_size_override("font_size", 17)
	_message_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.38))
	root.add_child(_message_label)

	_add_action_button(root, "AKSI", -166, -98, -22, -38, func() -> void: action_pressed.emit())
	_add_action_button(root, "SKILL", -310, -98, -174, -38, func() -> void: skill_pressed.emit())
	_add_action_button(root, "ULTI", -166, -170, -22, -110, func() -> void: ultimate_pressed.emit())
	_add_action_button(root, "REVIVE", -310, -170, -174, -110, func() -> void: revive_pressed.emit())
	_add_action_button(root, "ITEM", -238, -242, -94, -182, func() -> void: item_pressed.emit())
	_add_action_button(root, "KENDARAAN", -310, -242, -166, -182, func() -> void: vehicle_pressed.emit())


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


func _build_lobby() -> void:
	_lobby = Control.new()
	_lobby.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_lobby.z_index = 20
	add_child(_lobby)

	var shade := ColorRect.new()
	shade.color = Color(0.025, 0.055, 0.08, 0.88)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_lobby.add_child(shade)

	var panel := PanelContainer.new()
	panel.anchor_left = 0.5
	panel.anchor_top = 0.5
	panel.anchor_right = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -270
	panel.offset_top = -278
	panel.offset_right = 270
	panel.offset_bottom = 278
	_lobby.add_child(panel)

	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 12)
	panel.add_child(stack)

	var title := Label.new()
	title.text = "PERANG SARUNG"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 34)
	stack.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "BATTLE ISLAND • V1 OFFLINE"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 15)
	stack.add_child(subtitle)

	_profile_label = Label.new()
	_profile_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_profile_label.add_theme_font_size_override("font_size", 17)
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
	stack.add_child(_character_select)

	_bots_check = CheckButton.new()
	_bots_check.text = "Isi pertandingan dengan BOT (hingga 50 pemain)"
	_bots_check.button_pressed = true
	stack.add_child(_bots_check)

	var note := Label.new()
	note.text = "Tanpa BOT: latihan solo. Dengan BOT: simulasi pertandingan offline hingga 50 peserta."
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(note)

	var start := Button.new()
	start.text = "MULAI PERTANDINGAN"
	start.custom_minimum_size = Vector2(0, 58)
	start.add_theme_font_size_override("font_size", 21)
	start.pressed.connect(_on_start_pressed)
	stack.add_child(start)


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
	panel.offset_top = -150
	panel.offset_right = 250
	panel.offset_bottom = 150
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


func _on_start_pressed() -> void:
	var mode := _mode_select.selected
	var bots := _bots_check.button_pressed
	var character_index := _character_select.selected
	_last_match_settings = {"mode":mode, "bots":bots, "character":character_index}
	_lobby.visible = false
	_result_panel.visible = false
	_in_match = true
	start_match.emit(mode, bots, character_index)


func _show_lobby() -> void:
	_in_match = false
	if is_instance_valid(_lobby):
		_lobby.visible = true
	if is_instance_valid(_result_panel):
		_result_panel.visible = false


func update_profile(data: Dictionary) -> void:
	if is_instance_valid(_profile_label):
		_profile_label.text = "LEVEL %d  •  XP %d  •  KOIN %d  •  MENANG %d" % [
			int(data.get("level", 1)), int(data.get("xp", 0)),
			int(data.get("coins", 0)), int(data.get("wins", 0))
		]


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
