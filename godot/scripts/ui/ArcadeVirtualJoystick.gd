class_name ArcadeVirtualJoystick
extends Control

## Ornate brass D-pad + 360-degree analog thumb-disc arcade controller.
## Works seamlessly with mobile multi-touch drag, directional tap, and desktop mouse drag.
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
	return maxf(24.0, minf(size.x, size.y) * 0.45)


func _get_max_travel() -> float:
	return maxf(18.0, _get_base_radius() * 0.56)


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

	# Soft drop shadow under brass D-pad plate
	draw_circle(center + Vector2(0.0, 4.0), base_r * 0.94, Color(0.02, 0.01, 0.005, 0.62))

	# Outer recessed dark bronze ring
	draw_circle(center, base_r * 0.92, Color("#2a1d11"))
	draw_arc(center, base_r * 0.92, 0.0, TAU, 48, Color("#c89d4c") if engaged else Color("#9a7636"), 2.5, true)
	draw_circle(center, base_r * 0.84, Color(0.11, 0.08, 0.05, 0.94))

	# 4 Ornate Brass Directional Petals (Up, Down, Left, Right)
	var dirs: Array[Vector2] = [Vector2(0, -1), Vector2(0, 1), Vector2(-1, 0), Vector2(1, 0)]
	for d in dirs:
		var perp: Vector2 = Vector2(-d.y, d.x)
		var align_dot: float = _move_vec.dot(d)
		var lit: bool = align_dot > 0.30
		var p_fill: Color = Color("#d9a94e") if lit else Color("#8f6c35")
		var p_rim: Color = Color("#fef08a") if lit else Color("#d4a84f")
		var p_inner: Vector2 = center + d * (base_r * 0.34)
		var p_mid: Vector2 = center + d * (base_r * 0.84)
		var p_tip: Vector2 = center + d * (base_r * 1.04)
		var w_in: float = base_r * 0.22
		var w_out: float = base_r * 0.30
		var poly := PackedVector2Array([
			p_inner - perp * w_in,
			p_mid - perp * w_out,
			p_tip,
			p_mid + perp * w_out,
			p_inner + perp * w_in,
		])
		draw_colored_polygon(poly, p_fill)
		draw_polyline(PackedVector2Array([poly[0], poly[1], poly[2], poly[3], poly[4], poly[0]]), p_rim, 2.0, true)

		# Engraved directional chevron inside each petal
		var a_tip: Vector2 = center + d * (base_r * 0.84)
		var a_base: Vector2 = center + d * (base_r * 0.62)
		var a_col: Color = Color("#3b2308") if lit else Color("#2a190a")
		draw_colored_polygon(PackedVector2Array([a_tip, a_base + perp * (base_r * 0.13), a_base - perp * (base_r * 0.13)]), a_col)

	# Center brass socket & movable domed thumb-disc
	draw_circle(center, base_r * 0.36, Color("#1f150c"))
	draw_arc(center, base_r * 0.36, 0.0, TAU, 32, Color("#b88e44"), 2.0, true)

	var knob_pos: Vector2 = center + _knob_offset * 0.62
	var knob_r: float = maxf(14.0, base_r * 0.30)
	draw_circle(knob_pos + Vector2(0.0, 2.5), knob_r, Color(0.02, 0.01, 0.0, 0.55))
	draw_circle(knob_pos, knob_r, Color("#b68b42") if engaged else Color("#8a662e"))
	draw_arc(knob_pos, knob_r, 0.0, TAU, 32, Color("#fde047") if engaged else Color("#d4a84f"), 2.2, true)
	draw_circle(knob_pos + Vector2(-knob_r * 0.26, -knob_r * 0.26), knob_r * 0.28, Color(1.0, 0.94, 0.78, 0.45))
