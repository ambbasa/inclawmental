class_name ArcadeVirtualJoystick
extends Control

## 360-degree analog arcade virtual joystick for mobile touch & desktop mouse-drag.
## Emits smooth normalized/proportional Vector2 in [-1, 1] x [-1, 1] with radial deadzone.

signal move_changed(vec: Vector2)
signal stick_engaged()

const DEADZONE := 0.12

var _active_touch_idx: int = -1
var _mouse_dragging: bool = false
var _knob_offset: Vector2 = Vector2.ZERO
var _move_vec: Vector2 = Vector2.ZERO


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	resized.connect(queue_redraw)
	queue_redraw()


func get_move_vector() -> Vector2:
	return _move_vec


func is_engaged() -> bool:
	return _active_touch_idx != -1 or _mouse_dragging


func reset_stick() -> void:
	var changed: bool = (_move_vec != Vector2.ZERO) or (_knob_offset != Vector2.ZERO)
	_active_touch_idx = -1
	_mouse_dragging = false
	_knob_offset = Vector2.ZERO
	_move_vec = Vector2.ZERO
	if changed:
		move_changed.emit(Vector2.ZERO)
		queue_redraw()


func _get_base_radius() -> float:
	return maxf(24.0, minf(size.x, size.y) * 0.44)


func _get_max_travel() -> float:
	return maxf(18.0, _get_base_radius() * 0.64)


func _update_from_local_pos(local_pos: Vector2) -> void:
	var center: Vector2 = size * 0.5
	var delta: Vector2 = local_pos - center
	var max_r: float = _get_max_travel()
	var dist: float = delta.length()
	var clamped: Vector2 = delta if dist <= max_r else (delta / dist) * max_r
	_knob_offset = clamped
	var ratio: float = clampf(dist / max_r, 0.0, 1.0)
	if ratio < DEADZONE:
		_move_vec = Vector2.ZERO
	else:
		var scaled: float = (ratio - DEADZONE) / (1.0 - DEADZONE)
		_move_vec = (clamped / maxf(clamped.length(), 0.0001)) * scaled
	move_changed.emit(_move_vec)
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var st: InputEventScreenTouch = event as InputEventScreenTouch
		if st.pressed:
			if _active_touch_idx == -1:
				_active_touch_idx = st.index
				stick_engaged.emit()
				_update_from_local_pos(st.position)
				accept_event()
		elif st.index == _active_touch_idx:
			reset_stick()
			accept_event()
	elif event is InputEventScreenDrag:
		var sd: InputEventScreenDrag = event as InputEventScreenDrag
		if sd.index == _active_touch_idx:
			_update_from_local_pos(sd.position)
			accept_event()
	elif event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_mouse_dragging = true
				stick_engaged.emit()
				_update_from_local_pos(mb.position)
				accept_event()
			elif _mouse_dragging:
				reset_stick()
				accept_event()
	elif event is InputEventMouseMotion:
		if _mouse_dragging:
			var mm: InputEventMouseMotion = event as InputEventMouseMotion
			_update_from_local_pos(mm.position)
			accept_event()


func _draw() -> void:
	var center: Vector2 = size * 0.5
	var base_r: float = _get_base_radius()
	var engaged: bool = is_engaged()

	# Outer brass socket bezel
	draw_circle(center, base_r + 4.0, Color(0.72, 0.55, 0.27, 0.92 if engaged else 0.72))
	draw_circle(center, base_r, Color(0.08, 0.055, 0.038, 0.86))
	draw_arc(center, base_r - 3.0, 0.0, TAU, 48, Color(0.84, 0.65, 0.30, 0.55), 2.0, true)

	# Inner guide ring
	draw_arc(center, base_r * 0.52, 0.0, TAU, 36, Color(0.55, 0.43, 0.25, 0.32), 1.5, true)

	# 4-way directional ticks
	var tick_r: float = base_r * 0.78
	var dirs: Array[Vector2] = [Vector2(0, -1), Vector2(0, 1), Vector2(-1, 0), Vector2(1, 0)]
	for d in dirs:
		var tip: Vector2 = center + d * (tick_r + 5.0)
		var perp: Vector2 = Vector2(-d.y, d.x)
		var base_c: Vector2 = center + d * (tick_r - 2.0)
		var align_dot: float = _move_vec.dot(d)
		var tick_col: Color = Color(0.99, 0.84, 0.32, 0.95) if align_dot > 0.35 else Color(0.80, 0.68, 0.44, 0.45)
		draw_colored_polygon(PackedVector2Array([tip, base_c + perp * 4.5, base_c - perp * 4.5]), tick_col)

	# Center pivot socket
	draw_circle(center, base_r * 0.16, Color(0.18, 0.13, 0.09, 0.95))

	# Brass shaft connecting pivot to ball-top knob
	var knob_pos: Vector2 = center + _knob_offset
	if _knob_offset.length() > 2.0:
		draw_line(center, knob_pos, Color(0.76, 0.60, 0.34, 0.92), 7.0, true)
		draw_line(center, knob_pos, Color(0.96, 0.84, 0.56, 0.85), 3.0, true)

	# Arcade ball-top knob (crimson-gold)
	var knob_r: float = maxf(16.0, base_r * 0.36)
	draw_circle(knob_pos + Vector2(0.0, 3.0), knob_r, Color(0.03, 0.02, 0.01, 0.55))
	draw_circle(knob_pos, knob_r, Color("#b91c1c") if engaged else Color("#991b1b"))
	draw_arc(knob_pos, knob_r, 0.0, TAU, 32, Color("#fde047") if engaged else Color("#d4a44a"), 2.5, true)
	# Specular highlight on ball-top
	draw_circle(knob_pos + Vector2(-knob_r * 0.28, -knob_r * 0.28), knob_r * 0.28, Color(1.0, 0.88, 0.72, 0.48))
