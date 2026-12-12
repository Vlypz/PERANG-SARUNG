extends Control
class_name PerangTouchJoystick

signal vector_changed(value: Vector2)

var value: Vector2 = Vector2.ZERO
var _finger_id: int = -1
var _radius: float = 66.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	custom_minimum_size = Vector2(168, 168)
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and _finger_id == -1:
			_finger_id = event.index
			_update_from_position(_screen_to_local(event.position))
		elif not event.pressed and event.index == _finger_id:
			_finger_id = -1
			_set_value(Vector2.ZERO)
	elif event is InputEventScreenDrag and event.index == _finger_id:
		_update_from_position(_screen_to_local(event.position))
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_finger_id = -2
			_update_from_position(event.position)
		elif _finger_id == -2:
			_finger_id = -1
			_set_value(Vector2.ZERO)
	elif event is InputEventMouseMotion and _finger_id == -2:
		_update_from_position(event.position)


func _screen_to_local(screen_position: Vector2) -> Vector2:
	# Screen touch/drag events report viewport coordinates. Convert them to this
	# Control's local coordinates before comparing with the joystick center.
	return get_global_transform_with_canvas().affine_inverse() * screen_position


func _update_from_position(pointer: Vector2) -> void:
	var center := size * 0.5
	var offset := pointer - center
	_set_value((offset / _radius).limit_length(1.0))


func _set_value(next_value: Vector2) -> void:
	value = next_value
	vector_changed.emit(value)
	queue_redraw()


func _draw() -> void:
	var center := size * 0.5
	draw_circle(center, _radius + 12.0, Color(0.03, 0.07, 0.1, 0.44))
	draw_arc(center, _radius + 12.0, 0.0, TAU, 48, Color(0.8, 0.9, 1.0, 0.4), 3.0)
	draw_circle(center + value * _radius, 30.0, Color(0.42, 0.78, 0.94, 0.72))
	draw_arc(center + value * _radius, 30.0, 0.0, TAU, 32, Color(1.0, 1.0, 1.0, 0.75), 2.0)
