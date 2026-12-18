class_name TouchControls
extends Control
## Linke Bildschirmhälfte: schwebender Joystick. Rechte Hälfte: Kamera wischen.
## Funktioniert mit Multitouch; Maus wird über emulate_touch_from_mouse zu Touch.

const RADIUS := 110.0
const DEADZONE := 0.1

var move_vector := Vector2.ZERO
var _look_delta := Vector2.ZERO
var _move_idx := -1
var _look_idx := -1
var _origin := Vector2.ZERO
var _knob := Vector2.ZERO


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)


func _unhandled_input(event: InputEvent) -> void:
	# Die Grafikschalter erhalten die Eingabe vor dem Joystick.

	if event is InputEventScreenTouch:
		touch_event(event.index, event.position, event.pressed)
	elif event is InputEventScreenDrag:
		drag_event(event.index, event.position, event.relative)


func touch_event(index: int, pos: Vector2, pressed: bool) -> void:
	var half := get_viewport_rect().size.x * 0.5
	if pressed:
		if pos.x < half and _move_idx == -1:
			_move_idx = index
			_origin = pos
			_knob = pos
		elif pos.x >= half and _look_idx == -1:
			_look_idx = index
	else:
		if index == _move_idx:
			_move_idx = -1
			move_vector = Vector2.ZERO
		elif index == _look_idx:
			_look_idx = -1
	queue_redraw()


func drag_event(index: int, pos: Vector2, relative: Vector2) -> void:
	if index == _move_idx:
		var off := pos - _origin
		if off.length() > RADIUS:
			off = off.normalized() * RADIUS
		move_vector = off / RADIUS
		if move_vector.length() < DEADZONE:
			move_vector = Vector2.ZERO
		_knob = _origin + off
	elif index == _look_idx:
		_look_delta += relative
	queue_redraw()


func consume_look() -> Vector2:
	var d := _look_delta
	_look_delta = Vector2.ZERO
	return d


func _draw() -> void:
	if _move_idx == -1:
		return
	draw_arc(_origin, RADIUS, 0.0, TAU, 32, Color(1, 1, 1, 0.35), 3.0)
	draw_circle(_knob, 36.0, Color(1, 1, 1, 0.45))
