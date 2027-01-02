class_name ArcaneUpgradeTreeCanvas
extends Control

## Data-driven Arcane Constellation Skill Tree Canvas for inCLAWmental.
## Supports 6-axis radial layout (22+ core nodes), 3 dual-parent Claw Evolution keystones,
## progressive fog-of-war states, smooth drag panning, zoom controls, and purchase pulse VFX.

signal node_selected(node_id: String, is_evolution: bool)
signal node_buy_requested(node_id: String)

const NODE_SIZE := 58.0
const EVO_SIZE := 52.0
const CORE_RADIUS := 42.0

var selected_id: String = "motor_torque"
var selected_is_evo: bool = false

var _pan: Vector2 = Vector2.ZERO
var _zoom: float = 1.0
var _dragging: bool = false
var _drag_moved: bool = false
var _drag_start_pos: Vector2 = Vector2.ZERO
var _drag_start_pan: Vector2 = Vector2.ZERO
var _last_click_id: String = ""
var _last_click_ms: int = 0

var _time: float = 0.0
var _pulse_edges: Array[Dictionary] = [] # {from: Vector2, to: Vector2, t: float, col: Color}
var _pop_nodes: Dictionary = {} # node_id -> float (0..1)

var _stars: Array[Dictionary] = []
var _node_pos: Dictionary = {} # id -> Vector2 (virtual space)
var _node_cat: Dictionary = {} # id -> String
var _node_icon: Dictionary = {} # id -> Texture2D
var _evo_pos: Dictionary = {} # evo_id -> Vector2
var _cat_label_pos: Dictionary = {} # cat_id -> Vector2
var _cat_colors: Dictionary = {} # cat_id -> Color
var _core_icon: Texture2D
var _icons: Dictionary = {}


func _ready() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	_load_icons()
	_init_stars()
	_compute_layout()


func _load_icons() -> void:
	var paths := {
		"torque": "res://assets/ui/fantasy/icons/icon_cat_torque.png",
		"prongs": "res://assets/ui/fantasy/icons/icon_cat_prongs.png",
		"special": "res://assets/ui/fantasy/icons/icon_cat_special.png",
		"mobility": "res://assets/ui/fantasy/icons/icon_cat_mobility.png",
		"chute": "res://assets/ui/fantasy/icons/icon_cat_chute.png",
		"auto": "res://assets/ui/fantasy/icons/icon_cat_auto.png",
		"coin": "res://assets/ui/fantasy/icons/icon_coin.png",
		"energy": "res://assets/ui/fantasy/icons/icon_energy.png",
		"tap": "res://assets/ui/fantasy/icons/icon_tap.png",
		"shake": "res://assets/ui/fantasy/icons/icon_shake.png",
		"trophy": "res://assets/ui/fantasy/icons/icon_trophy.png",
		"prestige": "res://assets/ui/fantasy/icons/icon_prestige.png",
		"upgrade": "res://assets/ui/fantasy/icons/icon_upgrade.png",
		"double_up": "res://assets/ui/fantasy/icons/icon_double_up.png",
	}
	for k in paths.keys():
		var p: String = String(paths[k])
		if ResourceLoader.exists(p):
			_icons[k] = load(p) as Texture2D
	_core_icon = _icons.get("upgrade", null) as Texture2D


func _init_stars() -> void:
	_stars.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = 20270102
	for _i in range(95):
		_stars.append({
			"p": Vector2(rng.randf_range(-560.0, 560.0), rng.randf_range(-460.0, 460.0)),
			"r": rng.randf_range(0.9, 2.3),
			"ph": rng.randf_range(0.0, TAU),
			"sp": rng.randf_range(1.2, 3.2),
			"col": Color("#e0e7ff") if rng.randf() < 0.65 else (Color("#fde68a") if rng.randf() < 0.85 else Color("#c4b5fd")),
		})


func _get_icon_for_upgrade(uid: String, cat_id: String) -> Texture2D:
	match uid:
		"coin_multiplier", "chute_bouncer", "overclock_core":
			return _icons.get("coin", _icons.get("chute")) as Texture2D
		"energy_cells", "combo_refund":
			return _icons.get("energy", _icons.get("mobility")) as Texture2D
		"nudge_sweeper":
			return _icons.get("tap", _icons.get("special")) as Texture2D
		"landing_shockwave":
			return _icons.get("shake", _icons.get("special")) as Texture2D
		"trophy_shelf_slots":
			return _icons.get("trophy", _icons.get("auto")) as Texture2D
		"voltage_stabilizer", "magnet_coil":
			return _icons.get("special", _icons.get(cat_id)) as Texture2D
		_:
			return _icons.get(cat_id, _core_icon) as Texture2D


func _compute_layout() -> void:
	_node_pos.clear()
	_node_cat.clear()
	_node_icon.clear()
	_evo_pos.clear()
	_cat_label_pos.clear()
	_cat_colors.clear()

	# 6 radial sector angles (degrees): 11h, 1h, 3h, 5h, 7h, 9h
	var sector_deg := {
		"torque": -120.0,
		"prongs": -60.0,
		"special": 0.0,
		"mobility": 60.0,
		"chute": 120.0,
		"auto": 180.0,
	}
	for cat in UpgradeTreeData.CATEGORIES:
		var cid: String = String(cat["id"])
		_cat_colors[cid] = cat["accent"] as Color
		var base_rad: float = deg_to_rad(float(sector_deg.get(cid, 0.0)))
		var items: Array[Dictionary] = UpgradeTreeData.get_upgrades_in_category(cid)

		# Group by prereq depth (0 = Ring 1, 1 = Ring 2, 2+ = Ring 3)
		var rings: Dictionary = {0: [], 1: [], 2: []}
		for u in items:
			var uid: String = String(u["id"])
			_node_cat[uid] = cid
			_node_icon[uid] = _get_icon_for_upgrade(uid, cid)
			var d: int = _get_prereq_depth(uid)
			var rk: int = mini(d, 2)
			(rings[rk] as Array).append(u)

		var ring_radii := [162.0, 272.0, 372.0]
		var max_r_used: float = 162.0
		for rk in [0, 1, 2]:
			var arr: Array = rings[rk]
			var cnt: int = arr.size()
			if cnt == 0:
				continue
			var r: float = ring_radii[rk]
			max_r_used = maxf(max_r_used, r)
			# Keep each sector strictly inside its 52-degree wedge so neighbors never collide
			var spread_deg: float = minf(24.0, 48.0 / float(maxi(cnt, 1))) if rk == 0 else minf(20.0, 42.0 / float(maxi(cnt, 1)))
			for i in range(cnt):
				var u: Dictionary = arr[i]
				var uid: String = String(u["id"])
				var offset_deg: float = 0.0
				if cnt > 1:
					offset_deg = (float(i) - float(cnt - 1) * 0.5) * spread_deg
				var ang: float = base_rad + deg_to_rad(offset_deg)
				var r_adj: float = r + (24.0 if (cnt >= 4 and (i == 0 or i == cnt - 1)) else 0.0)
				_node_pos[uid] = Vector2(cos(ang), sin(ang)) * r_adj
				max_r_used = maxf(max_r_used, r_adj)

		var lbl_r: float = max_r_used + 66.0
		_cat_label_pos[cid] = Vector2(cos(base_rad), sin(base_rad)) * lbl_r

	# Place the 3 Dual-Parent Claw Evolution Keystones between their parents
	for eid in ClawEvolutionData.get_all_ids():
		var edef: Dictionary = ClawEvolutionData.get_evolution(eid)
		var pa: Vector2 = _node_pos.get(String(edef.get("req_a", "")), Vector2.ZERO)
		var pb: Vector2 = _node_pos.get(String(edef.get("req_b", "")), Vector2.ZERO)
		var mid: Vector2 = (pa + pb) * 0.5
		if mid.length() < 60.0:
			mid = Vector2(0.0, -310.0)
		else:
			mid = mid.normalized() * (maxf(pa.length(), pb.length()) + 74.0)
		_evo_pos[eid] = mid


func _get_prereq_depth(uid: String) -> int:
	var d: int = 0
	var cur: String = uid
	for _guard in range(8):
		var u: Dictionary = UpgradeTreeData.get_upgrade_def(cur)
		var pre: String = String(u.get("prereq", ""))
		if pre.is_empty():
			break
		d += 1
		cur = pre
	return d


func fit_to_view(is_portrait: bool) -> void:
	_pan = Vector2.ZERO
	var sz: Vector2 = size
	if sz.x < 10.0 or sz.y < 10.0:
		_zoom = 0.62 if is_portrait else 0.78
	else:
		var zx: float = sz.x / 980.0
		var zy: float = sz.y / 920.0
		_zoom = clampf(minf(zx, zy) * (1.02 if is_portrait else 0.98), 0.36, 1.05)
	queue_redraw()


func adjust_zoom(delta: float) -> void:
	_zoom = clampf(_zoom + delta, 0.45, 1.55)
	queue_redraw()


func reset_view(is_portrait: bool) -> void:
	fit_to_view(is_portrait)


func trigger_purchase_vfx(uid: String) -> void:
	_pop_nodes[uid] = 1.0
	var u: Dictionary = UpgradeTreeData.get_upgrade_def(uid)
	var pre: String = String(u.get("prereq", ""))
	var from_p: Vector2 = _node_pos.get(pre, Vector2.ZERO) if not pre.is_empty() else Vector2.ZERO
	var to_p: Vector2 = _node_pos.get(uid, Vector2.ZERO)
	var col: Color = _cat_colors.get(_node_cat.get(uid, "torque"), Color("#fde047"))
	_pulse_edges.append({"from": from_p, "to": to_p, "t": 0.0, "col": col})
	queue_redraw()


func _process(delta: float) -> void:
	if not visible:
		return
	_time += delta
	for i in range(_pulse_edges.size() - 1, -1, -1):
		_pulse_edges[i]["t"] = float(_pulse_edges[i]["t"]) + delta * 2.8
		if float(_pulse_edges[i]["t"]) >= 1.0:
			_pulse_edges.remove_at(i)
	for k in _pop_nodes.keys():
		var nv: float = float(_pop_nodes[k]) - delta * 3.2
		if nv <= 0.0:
			_pop_nodes.erase(k)
		else:
			_pop_nodes[k] = nv
	queue_redraw()


func _virtual_to_screen(vp: Vector2) -> Vector2:
	return size * 0.5 + _pan + vp * _zoom


func _screen_to_virtual(sp: Vector2) -> Vector2:
	return (sp - size * 0.5 - _pan) / maxf(_zoom, 0.1)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			adjust_zoom(0.10)
			accept_event()
			return
		if mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			adjust_zoom(-0.10)
			accept_event()
			return
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_dragging = true
				_drag_moved = false
				_drag_start_pos = mb.position
				_drag_start_pan = _pan
			else:
				_dragging = false
				if not _drag_moved:
					_handle_tap(mb.position)
			accept_event()
	elif event is InputEventMouseMotion and _dragging:
		var mm := event as InputEventMouseMotion
		var diff: Vector2 = mm.position - _drag_start_pos
		if diff.length() > 7.0:
			_drag_moved = true
		_pan = (_drag_start_pan + diff).clamp(Vector2(-380.0, -340.0), Vector2(380.0, 340.0))
		queue_redraw()
		accept_event()


func _handle_tap(screen_pos: Vector2) -> void:
	var vp: Vector2 = _screen_to_virtual(screen_pos)
	var hit_r: float = maxf(NODE_SIZE * 0.62, 34.0 / maxf(_zoom, 0.45))

	# Check core upgrades first
	for uid in _node_pos.keys():
		var p: Vector2 = _node_pos[uid]
		if vp.distance_to(p) <= hit_r:
			var now_ms: int = Time.get_ticks_msec()
			var is_double: bool = (uid == _last_click_id and (now_ms - _last_click_ms) < 380)
			_last_click_id = uid
			_last_click_ms = now_ms
			selected_id = uid
			selected_is_evo = false
			node_selected.emit(uid, false)
			if is_double and IncrementalState.can_buy_upgrade(uid):
				node_buy_requested.emit(uid)
			queue_redraw()
			return

	# Check evolution keystones
	for eid in _evo_pos.keys():
		var ep: Vector2 = _evo_pos[eid]
		if vp.distance_to(ep) <= hit_r * 0.92:
			selected_id = eid
			selected_is_evo = true
			node_selected.emit(eid, true)
			queue_redraw()
			return


func _draw() -> void:
	var rect := Rect2(Vector2.ZERO, size)
	# 1) Deep cosmic parchment-framed starfield background
	draw_rect(rect, Color("#0d091a"), true)
	var center: Vector2 = _virtual_to_screen(Vector2.ZERO)

	# Soft radial arcane nebula glow behind core
	for k in range(5, 0, -1):
		var rad: float = (80.0 + float(k) * 76.0) * _zoom
		var alpha: float = 0.045 * (6.0 - float(k)) / 5.0
		draw_circle(center, rad, Color(0.42, 0.20, 0.72, alpha))
	draw_circle(center, 110.0 * _zoom, Color(0.95, 0.70, 0.22, 0.07))

	# Twinkling stars
	for st in _stars:
		var sp: Vector2 = _virtual_to_screen(st["p"] as Vector2)
		if not rect.has_point(sp):
			continue
		var tw: float = 0.45 + 0.55 * sin(_time * float(st["sp"]) + float(st["ph"]))
		var sc: Color = st["col"] as Color
		sc.a = tw * 0.78
		draw_circle(sp, float(st["r"]) * clampf(_zoom, 0.7, 1.3), sc)

	# Concentric astrolabe brass rings + 6 subtle sector guide rays
	for ring_r in [162.0, 272.0, 372.0]:
		draw_arc(center, ring_r * _zoom, 0.0, TAU, 72, Color(0.82, 0.65, 0.30, 0.14), 1.2, true)
	for i in range(6):
		var a: float = deg_to_rad(float(i) * 60.0 - 120.0)
		var p_end: Vector2 = _virtual_to_screen(Vector2(cos(a), sin(a)) * 410.0)
		draw_line(center, p_end, Color(0.75, 0.60, 0.32, 0.08), 1.0, true)

	# 2) Draw connection edges (Core -> Ring 1 -> Ring 2 -> Ring 3)
	for u in UpgradeTreeData.UPGRADES:
		var uid: String = String(u["id"])
		var pre: String = String(u.get("prereq", ""))
		var p_from: Vector2 = _virtual_to_screen(_node_pos.get(pre, Vector2.ZERO) if not pre.is_empty() else Vector2.ZERO)
		var p_to: Vector2 = _virtual_to_screen(_node_pos.get(uid, Vector2.ZERO))
		var lv: int = IncrementalState.get_upgrade_level(uid)
		var max_lv: int = int(u["max_level"])
		var can_buy: bool = IncrementalState.can_buy_upgrade(uid)
		var prereq_ok: bool = IncrementalState.is_prereq_met(uid)
		var accent: Color = _cat_colors.get(_node_cat.get(uid, "torque"), Color("#f59e0b"))

		if lv >= max_lv:
			draw_line(p_from, p_to, Color(1.0, 0.85, 0.35, 0.34), 7.0 * _zoom, true)
			draw_line(p_from, p_to, Color("#fde047"), 2.8 * _zoom, true)
		elif can_buy:
			var pulse: float = 0.55 + 0.45 * sin(_time * 4.5)
			var glow_c: Color = accent.lerp(Color("#fde047"), 0.55)
			draw_line(p_from, p_to, Color(glow_c.r, glow_c.g, glow_c.b, 0.25 + 0.22 * pulse), 6.5 * _zoom, true)
			draw_line(p_from, p_to, glow_c, 2.5 * _zoom, true)
		elif lv > 0 or prereq_ok:
			draw_line(p_from, p_to, Color(accent.r, accent.g, accent.b, 0.22), 5.0 * _zoom, true)
			draw_line(p_from, p_to, Color(accent.r, accent.g, accent.b, 0.72), 2.1 * _zoom, true)
		else:
			_draw_dashed_line(p_from, p_to, Color(0.55, 0.58, 0.68, 0.32), 1.6 * _zoom, 8.0 * _zoom)

	# Evolution bridge lines (dual-parent -> diamond keystone)
	for eid in _evo_pos.keys():
		var edef: Dictionary = ClawEvolutionData.get_evolution(eid)
		var ep: Vector2 = _virtual_to_screen(_evo_pos[eid] as Vector2)
		var unlocked_evo: bool = IncrementalState.has_evolution(eid)
		var ecol: Color = Color(String(edef.get("color", "#fde047")))
		for rk in ["req_a", "req_b"]:
			var pp: Vector2 = _virtual_to_screen(_node_pos.get(String(edef.get(rk, "")), Vector2.ZERO))
			if unlocked_evo:
				draw_line(pp, ep, Color(ecol.r, ecol.g, ecol.b, 0.32), 6.0 * _zoom, true)
				draw_line(pp, ep, ecol, 2.4 * _zoom, true)
			else:
				_draw_dashed_line(pp, ep, Color(ecol.r, ecol.g, ecol.b, 0.28), 1.4 * _zoom, 7.0 * _zoom)

	# Active purchase pulse sparks traveling along edges
	for pe in _pulse_edges:
		var pf: Vector2 = _virtual_to_screen(pe["from"] as Vector2)
		var pt: Vector2 = _virtual_to_screen(pe["to"] as Vector2)
		var t: float = float(pe["t"])
		var cur_p: Vector2 = pf.lerp(pt, t)
		draw_circle(cur_p, 11.0 * _zoom, Color(1.0, 0.90, 0.40, (1.0 - t) * 0.55))
		draw_circle(cur_p, 5.0 * _zoom, Color(1.0, 0.98, 0.85, 1.0 - t))

	# 3) Draw Central Arcane Claw Core
	_draw_core_medallion(center)

	# 4) Draw 6 Category Sector Header Pills
	var font: Font = ThemeDB.fallback_font
	for cat in UpgradeTreeData.CATEGORIES:
		var cid: String = String(cat["id"])
		var lp: Vector2 = _virtual_to_screen(_cat_label_pos.get(cid, Vector2.ZERO))
		var lbl_txt: String = String(cat["label"])
		var aff_c: int = IncrementalState.get_affordable_upgrade_count_in_category(cid)
		if aff_c > 0:
			lbl_txt += " (+%d)" % aff_c
		var accent: Color = _cat_colors.get(cid, Color("#fde047"))
		var fsz: int = clampi(int(roundf(13.0 * _zoom)), 10, 16)
		var tsz: Vector2 = font.get_string_size(lbl_txt, HORIZONTAL_ALIGNMENT_CENTER, -1, fsz)
		var pill := Rect2(lp - Vector2(tsz.x * 0.5 + 10.0, tsz.y * 0.5 + 4.0), Vector2(tsz.x + 20.0, tsz.y + 8.0))
		draw_rect(pill, Color(0.08, 0.06, 0.14, 0.88), true)
		draw_rect(pill, Color(accent.r, accent.g, accent.b, 0.85), false, 1.5)
		draw_string(font, Vector2(lp.x - tsz.x * 0.5, lp.y + fsz * 0.36), lbl_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, accent.lightened(0.32))

	# 5) Draw Core Upgrade Nodes (22 nodes)
	for u in UpgradeTreeData.UPGRADES:
		_draw_upgrade_node(u, font)

	# 6) Draw Dual-Parent Evolution Keystones (3 diamond nodes)
	for eid in _evo_pos.keys():
		_draw_evolution_node(eid, font)

	# Subtle ornate inner border
	draw_rect(rect.grow(-1.0), Color("#b88e44"), false, 2.0)


func _draw_core_medallion(center: Vector2) -> void:
	var r: float = CORE_RADIUS * _zoom
	# Rotating outer arcane halo
	draw_circle(center, r * 1.24, Color(0.98, 0.78, 0.25, 0.14 + 0.06 * sin(_time * 2.4)))
	draw_arc(center, r * 1.15, _time * 0.4, _time * 0.4 + TAU * 0.82, 36, Color("#fde047"), 2.0 * _zoom, true)
	draw_circle(center, r, Color("#24170c"))
	draw_arc(center, r, 0.0, TAU, 36, Color("#f59e0b"), 3.0 * _zoom, true)
	draw_arc(center, r * 0.86, 0.0, TAU, 32, Color("#fde047"), 1.2 * _zoom, true)
	if _core_icon != null:
		var isz: float = r * 1.25
		draw_texture_rect(_core_icon, Rect2(center - Vector2(isz * 0.5, isz * 0.5), Vector2(isz, isz)), false)
	var font: Font = ThemeDB.fallback_font
	var fsz: int = clampi(int(roundf(11.0 * _zoom)), 9, 14)
	var txt := "마법 집게 코어"
	var tw: float = font.get_string_size(txt, HORIZONTAL_ALIGNMENT_CENTER, -1, fsz).x
	var by: float = center.y + r + 4.0 * _zoom
	draw_rect(Rect2(center.x - tw * 0.5 - 6.0, by, tw + 12.0, float(fsz) + 6.0), Color(0.08, 0.05, 0.03, 0.90), true)
	draw_rect(Rect2(center.x - tw * 0.5 - 6.0, by, tw + 12.0, float(fsz) + 6.0), Color("#d4a23c"), false, 1.2)
	draw_string(font, Vector2(center.x - tw * 0.5, by + float(fsz) + 1.0), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, Color("#fef08a"))


func _draw_upgrade_node(u: Dictionary, font: Font) -> void:
	var uid: String = String(u["id"])
	var p: Vector2 = _virtual_to_screen(_node_pos.get(uid, Vector2.ZERO))
	var lv: int = IncrementalState.get_upgrade_level(uid)
	var max_lv: int = int(u["max_level"])
	var can_buy: bool = IncrementalState.can_buy_upgrade(uid)
	var prereq_ok: bool = IncrementalState.is_prereq_met(uid)
	var is_sel: bool = (not selected_is_evo and selected_id == uid)
	var accent: Color = _cat_colors.get(_node_cat.get(uid, "torque"), Color("#f59e0b"))

	var pop_scale: float = 1.0 + 0.22 * sin(float(_pop_nodes.get(uid, 0.0)) * PI)
	var sz: float = NODE_SIZE * _zoom * pop_scale
	var half: Vector2 = Vector2(sz * 0.5, sz * 0.5)
	var nrect := Rect2(p - half, Vector2(sz, sz))

	# Affordable pulsing aura
	if can_buy:
		var pulse: float = 0.5 + 0.5 * sin(_time * 4.8)
		var aura_c: Color = accent.lerp(Color("#fde047"), 0.5)
		draw_rect(nrect.grow((5.0 + 4.0 * pulse) * _zoom), Color(aura_c.r, aura_c.g, aura_c.b, 0.22 + 0.18 * pulse), true)

	# Selected golden rune ring
	if is_sel:
		var r_sel: float = sz * 0.72
		draw_arc(p, r_sel, _time * 1.4, _time * 1.4 + TAU * 0.85, 28, Color("#fde047"), 2.4 * _zoom, true)
		draw_rect(nrect.grow(4.0 * _zoom), Color("#fef08a"), false, 2.2)

	# Socket fill & border
	var bg_col: Color = Color("#1e150b") if (lv > 0 or can_buy) else (Color("#161324") if prereq_ok else Color("#12131d"))
	var bd_col: Color = Color("#fde047") if lv >= max_lv else (Color("#4ade80").lerp(Color("#fde047"), 0.5) if can_buy else (accent if (lv > 0 or prereq_ok) else Color("#475569")))
	draw_rect(nrect, bg_col, true)
	draw_rect(nrect, bd_col, false, (2.8 if (lv >= max_lv or can_buy or is_sel) else 1.8))

	# Icon inside socket (dimmed if locked)
	var icon_tex: Texture2D = _node_icon.get(uid, _core_icon) as Texture2D
	if icon_tex != null:
		var pad: float = sz * 0.15
		var tint: Color = Color.WHITE if (lv > 0 or can_buy or prereq_ok) else Color(0.42, 0.46, 0.55, 0.55)
		draw_texture_rect(icon_tex, Rect2(nrect.position + Vector2(pad, pad), Vector2(sz - pad * 2.0, sz - pad * 2.0)), false, tint)

	# Padlock badge if prereq not met
	if not prereq_ok and lv == 0:
		var l_fsz: int = clampi(int(roundf(14.0 * _zoom)), 10, 18)
		draw_string(font, p + Vector2(-5.0 * _zoom, 5.0 * _zoom), "X", HORIZONTAL_ALIGNMENT_LEFT, -1, l_fsz, Color("#94a3b8"))

	# Level badge pill below node ("2/6", "MAX", or "잠김")
	var badge_txt: String = "MAX" if lv >= max_lv else ("%d/%d" % [lv, max_lv] if (prereq_ok or lv > 0) else "잠김")
	var bfsz: int = clampi(int(roundf(10.5 * _zoom)), 9, 13)
	var btw: float = font.get_string_size(badge_txt, HORIZONTAL_ALIGNMENT_CENTER, -1, bfsz).x
	var brect := Rect2(p.x - btw * 0.5 - 5.0, nrect.end.y - 3.0 * _zoom, btw + 10.0, float(bfsz) + 4.0)
	var bbg: Color = Color("#713f12") if lv >= max_lv else (Color("#14532d") if can_buy else Color("#0f172a"))
	var btx: Color = Color("#fef08a") if lv >= max_lv else (Color("#86efac") if can_buy else (Color("#e2e8f0") if prereq_ok else Color("#64748b")))
	draw_rect(brect, bbg, true)
	draw_rect(brect, bd_col, false, 1.0)
	draw_string(font, Vector2(p.x - btw * 0.5, brect.position.y + float(bfsz) + 0.5), badge_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, bfsz, btx)


func _draw_evolution_node(eid: String, font: Font) -> void:
	var edef: Dictionary = ClawEvolutionData.get_evolution(eid)
	var p: Vector2 = _virtual_to_screen(_evo_pos[eid] as Vector2)
	var unlocked: bool = IncrementalState.has_evolution(eid)
	var is_sel: bool = (selected_is_evo and selected_id == eid)
	var ecol: Color = Color(String(edef.get("color", "#fde047")))
	var r: float = EVO_SIZE * 0.55 * _zoom

	var pts := PackedVector2Array([
		p + Vector2(0.0, -r), p + Vector2(r, 0.0), p + Vector2(0.0, r), p + Vector2(-r, 0.0)
	])
	if unlocked:
		draw_circle(p, r * 1.25, Color(ecol.r, ecol.g, ecol.b, 0.22 + 0.12 * sin(_time * 3.8)))
	if is_sel:
		draw_arc(p, r * 1.32, 0.0, TAU, 24, Color("#fde047"), 2.2 * _zoom, true)
	draw_colored_polygon(pts, Color("#1f160a") if unlocked else Color("#11131e"))
	pts.append(pts[0])
	draw_polyline(pts, ecol if unlocked else Color(ecol.r, ecol.g, ecol.b, 0.45), 2.4 if unlocked else 1.5, true)

	var star_fsz: int = clampi(int(roundf(15.0 * _zoom)), 11, 20)
	draw_string(font, p + Vector2(-6.0 * _zoom, 5.5 * _zoom), "★", HORIZONTAL_ALIGNMENT_LEFT, -1, star_fsz, ecol if unlocked else Color("#64748b"))

	var sname: String = String(edef.get("short_name", eid))
	var fsz: int = clampi(int(roundf(10.0 * _zoom)), 8, 12)
	var tw: float = font.get_string_size(sname, HORIZONTAL_ALIGNMENT_CENTER, -1, fsz).x
	draw_string(font, Vector2(p.x - tw * 0.5, p.y + r + float(fsz) + 2.0), sname, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, ecol if unlocked else Color("#94a3b8"))


func _draw_dashed_line(from_p: Vector2, to_p: Vector2, col: Color, width: float, dash_len: float) -> void:
	var dist: float = from_p.distance_to(to_p)
	if dist < 2.0:
		return
	var dir: Vector2 = (to_p - from_p) / dist
	var cur: float = 0.0
	var step: float = maxf(dash_len, 4.0)
	while cur < dist:
		var seg_end: float = minf(cur + step * 0.55, dist)
		draw_line(from_p + dir * cur, from_p + dir * seg_end, col, width, true)
		cur += step
