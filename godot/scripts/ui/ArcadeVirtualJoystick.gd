class_name ArcadeVirtualJoystick
extends Control

## Wizard Tower Chunky Gold Cross D-Pad / 360-degree Analog Joystick.
## Supports multi-touch drag on mobile browsers and mouse drag on desktop.

signal move_changed(vec: Vector2)
signal stick_engaged()

const DEADZONE := 0.12

var _touch_index: int = -1
var _mouse_dragging: bool = false
var _move_vec := Vector2.ZERO
var _knob_norm := Vector2.ZERO
var _dpad_tex: Texture2D


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	custom_minimum_size = Vector2(96, 96)
	_dpad_tex = load("res://assets/ui/fantasy/panels/dpad_brass_medallion.png") as Texture2D


func get_move_vector() -> Vector2:
	return _move_vec


func is_engaged() -> bool:
	return _touch_index != -1 or _mouse_dragging


func reset_stick() -> void:
	_touch_index = -1
	_mouse_dragging = false
	if _move_vec != Vector2.ZERO or _knob_norm != Vector2.ZERO:
		_move_vec = Vector2.ZERO
		_knob_norm = Vector2.ZERO
		move_changed.emit(Vector2.ZERO)
		queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed:
			if _touch_index == -1:
				_touch_index = st.index
				stick_engaged.emit()
				_update_from_local_pos(st.position)
				accept_event()
		elif st.index == _touch_index:
			reset_stick()
			accept_event()
	elif event is InputEventScreenDrag:
		var sd := event as InputEventScreenDrag
		if sd.index == _touch_index:
			_update_from_local_pos(sd.position)
			accept_event()
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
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
			_update_from_local_pos((event as InputEventMouseMotion).position)
			accept_event()


func _update_from_local_pos(pos: Vector2) -> void:
	var center: Vector2 = size * 0.5
	var max_r: float = maxf(18.0, minf(size.x, size.y) * 0.36)
	var delta: Vector2 = pos - center
	var dist: float = delta.length()
	var clamped: Vector2 = delta if dist <= max_r else (delta / dist) * max_r
	_knob_norm = clamped / max_r
	var mag: float = _knob_norm.length()
	var next_move := Vector2.ZERO
	if mag >= DEADZONE:
		var scaled: float = clampf((mag - DEADZONE) / (1.0 - DEADZONE), 0.0, 1.0)
		next_move = _knob_norm.normalized() * scaled
	if next_move.distance_squared_to(_move_vec) > 0.0001:
		_move_vec = next_move
		move_changed.emit(_move_vec)
	queue_redraw()


func _draw() -> void:
	var center: Vector2 = size * 0.5
	var r: float = minf(size.x, size.y) * 0.47
	if r < 10.0:
		return
	if _dpad_tex != null:
		var side: float = minf(size.x, size.y)
		var rect := Rect2(center - Vector2(side * 0.5, side * 0.5), Vector2(side, side))
		draw_circle(center + Vector2(0.0, 3.0), side * 0.48, Color(0.01, 0.005, 0.002, 0.65))
		draw_texture_rect(_dpad_tex, rect, false)
		var dirs_tex: Array[Vector2] = [Vector2(0, -1), Vector2(0, 1), Vector2(-1, 0), Vector2(1, 0)]
		for d in dirs_tex:
			if _move_vec.dot(d) > 0.28:
				var glow_p: Vector2 = center + d * (side * 0.31)
				draw_circle(glow_p, side * 0.14, Color(0.22, 0.74, 0.97, 0.32))
				draw_circle(glow_p, side * 0.075, Color(0.98, 0.88, 0.52, 0.42))
		if is_engaged():
			draw_circle(center + _knob_norm * (side * 0.08), side * 0.11, Color(1.0, 0.96, 0.82, 0.28))
		return

	# 1. Outer recessed dark circular well + thick antique-gold bezel
	draw_circle(center + Vector2(0, 2.0), r + 1.0, Color(0.02, 0.012, 0.008, 0.85))
	draw_circle(center, r, Color("#24170e"))
	draw_arc(center, r, 0.0, TAU, 48, Color("#c89d4c"), maxf(3.0, r * 0.095), true)
	draw_arc(center, r * 0.88, 0.0, TAU, 48, Color("#573d1a"), maxf(1.5, r * 0.035), true)
	draw_circle(center, r * 0.85, Color(0.09, 0.06, 0.04, 0.96))

	# 2. Chunky gold '+' cross arms (matching Wizard Tower console)
	var arm_len: float = r * 0.72
	var arm_half_w: float = r * 0.24
	var active_col := Color("#f5cb66")
	var gold_base := Color("#c69238")
	var gold_rim := Color("#f3cf74")
	var gold_dark := Color("#5c3e14")

	# Drop shadow under cross
	var h_shadow := Rect2(center.x - arm_len, center.y - arm_half_w + 2.5, arm_len * 2.0, arm_half_w * 2.0)
	var v_shadow := Rect2(center.x - arm_half_w, center.y - arm_len + 2.5, arm_half_w * 2.0, arm_len * 2.0)
	draw_rect(h_shadow, Color(0.02, 0.01, 0.005, 0.82), true)
	draw_rect(v_shadow, Color(0.02, 0.01, 0.005, 0.82), true)

	# Horizontal & vertical solid gold cross bars
	var h_rect := Rect2(center.x - arm_len, center.y - arm_half_w, arm_len * 2.0, arm_half_w * 2.0)
	var v_rect := Rect2(center.x - arm_half_w, center.y - arm_len, arm_half_w * 2.0, arm_len * 2.0)
	draw_rect(h_rect, gold_base, true)
	draw_rect(v_rect, gold_base, true)
	draw_rect(h_rect, gold_rim, false, maxf(1.8, r * 0.04))
	draw_rect(v_rect, gold_rim, false, maxf(1.8, r * 0.04))
	# Cover inner seam of cross cleanly
	var mid_box := Rect2(center.x - arm_half_w + 1.0, center.y - arm_half_w + 1.0, (arm_half_w - 1.0) * 2.0, (arm_half_w - 1.0) * 2.0)
	draw_rect(mid_box, gold_base, true)

	# Directional active highlights & engraved dark triangles
	var dirs: Array[Vector2] = [Vector2(0, -1), Vector2(0, 1), Vector2(-1, 0), Vector2(1, 0)]
	var tri_r: float = r * 0.115
	for d in dirs:
		var dot_v: float = _move_vec.dot(d)
		var lit: bool = dot_v > 0.30
		if lit:
			var hi_c: Vector2 = center + d * (arm_len * 0.62)
			var hi_sz: Vector2 = Vector2(arm_half_w * 1.65, arm_len * 0.62) if absf(d.y) > 0.5 else Vector2(arm_len * 0.62, arm_half_w * 1.65)
			draw_rect(Rect2(hi_c - hi_sz * 0.5, hi_sz), active_col, true)
		var perp := Vector2(-d.y, d.x)
		var tip: Vector2 = center + d * (arm_len * 0.84)
		var base_c: Vector2 = center + d * (arm_len * 0.56)
		var tri := PackedVector2Array([
			tip,
			base_c + perp * tri_r,
			base_c - perp * tri_r,
		])
		draw_colored_polygon(tri, Color("#1c1108") if not lit else Color("#38bdf8"))

	# 3. Domed central thumb-nub (shifts subtly toward drag direction)
	var nub_pos: Vector2 = center + _knob_norm * (r * 0.14)
	var nub_r: float = r * 0.21
	draw_circle(nub_pos + Vector2(0, 2.0), nub_r, Color(0.03, 0.02, 0.01, 0.65))
	draw_circle(nub_pos, nub_r, gold_dark)
	draw_circle(nub_pos, nub_r * 0.86, Color("#dfa945") if is_engaged() else Color("#c9963a"))
	draw_arc(nub_pos, nub_r, 0.0, TAU, 28, gold_rim, maxf(1.5, r * 0.035), true)
	draw_circle(nub_pos + Vector2(-nub_r * 0.26, -nub_r * 0.26), nub_r * 0.24, Color(1.0, 0.96, 0.80, 0.50))
