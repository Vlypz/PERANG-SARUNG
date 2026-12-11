extends CanvasLayer
class_name MobileHUD

const JOYSTICK_SCRIPT = preload("res://scripts/virtual_joystick.gd")

signal movement_changed(value: Vector2)
signal action_pressed
signal revive_pressed
signal item_pressed
signal mode_selected(mode: int)
signal bots_toggled(enabled: bool)

var _status_label: Label
var _message_label: Label
var _bots_enabled: bool = true
var _bot_button: Button


func _ready() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)

	var joystick = JOYSTICK_SCRIPT.new()
	joystick.name = "MovementJoystick"
	joystick.anchor_left = 0.0
	joystick.anchor_top = 1.0
	joystick.anchor_right = 0.0
	joystick.anchor_bottom = 1.0
	joystick.offset_left = 24.0
	joystick.offset_top = -190.0
	joystick.offset_right = 192.0
	joystick.offset_bottom = -22.0
	root.add_child(joystick)
	joystick.connect("vector_changed", func(value: Vector2) -> void: movement_changed.emit(value))

	_status_label = Label.new()
	_status_label.position = Vector2(22, 18)
	_status_label.size = Vector2(430, 76)
	_status_label.add_theme_font_size_override("font_size", 20)
	_status_label.add_theme_color_override("font_color", Color(1, 1, 1))
	_status_label.text = "PERANG SARUNG  |  Memuat..."
	root.add_child(_status_label)

	_message_label = Label.new()
	_message_label.position = Vector2(22, 105)
	_message_label.size = Vector2(520, 44)
	_message_label.add_theme_font_size_override("font_size", 17)
	_message_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.38))
	root.add_child(_message_label)

	var action_button := _make_button(root, "AKSI", -176.0, -116.0, -24.0, -48.0)
	action_button.pressed.connect(func() -> void: action_pressed.emit())

	var revive_button := _make_button(root, "REVIVE", -176.0, -190.0, -24.0, -122.0)
	revive_button.pressed.connect(func() -> void: revive_pressed.emit())

	var item_button := _make_button(root, "PAKAI ITEM", -176.0, -264.0, -24.0, -196.0)
	item_button.pressed.connect(func() -> void: item_pressed.emit())

	var mode_solo := _make_button(root, "SOLO", -326.0, 18.0, -244.0, 58.0)
	mode_solo.pressed.connect(func() -> void: mode_selected.emit(MatchRules.Mode.SOLO))
	var mode_duo := _make_button(root, "DUO", -238.0, 18.0, -156.0, 58.0)
	mode_duo.pressed.connect(func() -> void: mode_selected.emit(MatchRules.Mode.DUO))
	var mode_squad := _make_button(root, "SQUAD", -150.0, 18.0, -24.0, 58.0)
	mode_squad.pressed.connect(func() -> void: mode_selected.emit(MatchRules.Mode.SQUAD))

	_bot_button = _make_button(root, "BOT: ON", -150.0, 70.0, -24.0, 110.0)
	_bot_button.pressed.connect(_toggle_bots)


func _make_button(root: Control, label: String, left: float, top: float, right: float, bottom: float) -> Button:
	var button := Button.new()
	button.text = label
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 18)
	button.anchor_left = 1.0
	button.anchor_top = 1.0 if top < 0.0 else 0.0
	button.anchor_right = 1.0
	button.anchor_bottom = 1.0 if top < 0.0 else 0.0
	button.offset_left = left
	button.offset_top = top
	button.offset_right = right
	button.offset_bottom = bottom
	root.add_child(button)
	return button


func _toggle_bots() -> void:
	_bots_enabled = not _bots_enabled
	_bot_button.text = "BOT: ON" if _bots_enabled else "BOT: OFF"
	bots_toggled.emit(_bots_enabled)


func set_status(text_value: String) -> void:
	if is_instance_valid(_status_label):
		_status_label.text = text_value


func show_message(text_value: String) -> void:
	if is_instance_valid(_message_label):
		_message_label.text = text_value
