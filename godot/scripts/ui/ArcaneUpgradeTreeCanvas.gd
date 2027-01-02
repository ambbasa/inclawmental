class_name ArcaneUpgradeTreeCanvas
extends Control

## Sleek Commercial-Grade Arcane Constellation Skill Tree Canvas for inCLAWmental.
## Renders 44 Core+Expansion upgrades + 3 Dual-Parent Evolution Keystones (47 tree nodes + 5 Prestige = 52 total)
## in a collision-free 6-axis radial star-chart with circular brass medallions, progressive fog-of-war,
## smooth drag panning, zoom controls, and golden energy-pulse purchase VFX.

signal node_selected(node_id: String, is_evolution: bool)
signal node_buy_requested(node_id: String)

const MEDALLION_R := 24.0
const KEYSTONE_R := 29.0
const CORE_R := 42.0

var selected_id: String = "motor_torque"
var selected_is_evo: bool = false
var fog_mode: bool = true # Progressive Fog-of-War: blooms outward as nodes are unlocked

var _pan: Vector2 = Vector2.ZERO
var _zoom: float = 0.85
var _dragging: bool = false
var _drag_moved: bool = false
var _drag_start_pos: Vector2 = Vector2.ZERO
var _drag_start_pan: Vector2 = Vector2.ZERO
var _last_click_id: String = ""
var _last_click_ms: int = 0

var _time: float = 0.0
var _pulse_edges: Array[Dictionary] = []
var _pop_nodes: Dictionary = {}

var _stars: Array[Dictionary] = []
var _node_pos: Dictionary = {}
var _node_visual_parent: Dictionary = {} # uid -> parent_uid or "" (core)
var _node_cat: Dictionary = {}
var _node_icon: Dictionary = {}
var _node_short: Dictionary = {}
var _evo_pos: Dictionary = {}
var _cat_label_pos: Dictionary = {}
var _cat_colors: Dictionary = {}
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
	rng.seed = 20270515
	for _i in range(130):
		_stars.append({
			"p": Vector2(rng.randf_range(-640.0, 640.0), rng.randf_range(-580.0, 580.0)),
			"r": rng.randf_range(0.8, 2.2),
			"ph": rng.randf_range(0.0, TAU),
			"sp": rng.randf_range(1.1, 2.8),
			"col": Color("#e0e7ff") if rng.randf() < 0.6 else (Color("#fde68a") if rng.randf() < 0.85 else Color("#c4b5fd")),
		})


func _get_icon_for_upgrade(uid: String, cat_id: String) -> Texture2D:
	match uid:
		"coin_multiplier", "chute_bouncer", "overclock_core", "relic_appraisal", "arcane_chute_portal":
			return _icons.get("coin", _icons.get("chute")) as Texture2D
		"energy_cells", "combo_refund", "mana_crystal_recycle", "mana_overcharge":
			return _icons.get("energy", _icons.get("mobility")) as Texture2D
		"nudge_sweeper", "quake_resonator":
			return _icons.get("tap", _icons.get("special")) as Texture2D
		"landing_shockwave", "dragon_flame_breath":
			return _icons.get("shake", _icons.get("special")) as Texture2D
		"trophy_shelf_slots", "codex_set_amp":
			return _icons.get("trophy", _icons.get("auto")) as Texture2D
		"double_up_shield":
			return _icons.get("double_up", _icons.get("chute")) as Texture2D
		"titan_anchor_winch", "dragon_claw_alloy", "synergy_reroll", "auto_shift_loop":
			return _icons.get("prestige", _icons.get(cat_id)) as Texture2D
		_:
			return _icons.get(cat_id, _core_icon) as Texture2D


func _short_label(u: Dictionary) -> String:
	if u.has("short_name"):
		return String(u["short_name"])
	var uid: String = String(u["id"])
	var map := {
		"motor_torque": "고토크 윈치",
		"hydraulic_boost": "유압 클램프",
		"voltage_stabilizer": "정전압 솔레노이드",
		"rubber_grip": "실리콘 패드",
		"wide_span": "4발 집게",
		"l_hook_tip": "L자 후크",
		"magnet_coil": "전자석 코일",
		"landing_shockwave": "착지 충격파",
		"precision_laser": "조준 레이저",
		"nudge_sweeper": "스위퍼 바",
		"gantry_speed": "고속 서보",
		"energy_cells": "교대 배터리",
		"combo_refund": "에너지 환급",
		"coin_multiplier": "매입 배율",
		"chute_bouncer": "바운스 트레이",
		"scrap_extractor": "고철 분쇄기",
		"stack_density": "탑 적재량",
		"chute_lip_lower": "턱 낮추기",
		"overclock_core": "오버클럭",
		"trophy_shelf_slots": "진열장 확장",
		"auto_claw_ai": "오토 크레인",
		"mini_vacuum": "수거 드론",
	}
	return String(map.get(uid, String(u["name"]).left(6)))


func _polar(r: float, deg: float) -> Vector2:
	var a: float = deg_to_rad(deg)
	return Vector2(cos(a), sin(a)) * r


func _compute_layout() -> void:
	_node_pos.clear()
	_node_visual_parent.clear()
	_node_cat.clear()
	_node_icon.clear()
	_node_short.clear()
	_evo_pos.clear()
	_cat_label_pos.clear()
	_cat_colors.clear()

	for cat in UpgradeTreeData.CATEGORIES:
		_cat_colors[String(cat["id"])] = cat["accent"] as Color

	# Explicit collision-free polar coordinates (r, angle_deg, visual_parent)
	# Exactly 6 primary root nodes on Ring 1 (60 deg apart = wide, airy, zero overlap!)
	var spec := {
		# 1. Torque (-120 deg)
		"motor_torque":       [136.0, -120.0, ""],
		"hydraulic_boost":    [244.0, -135.0, "motor_torque"],
		"cable_damper":       [244.0, -105.0, "motor_torque"],
		"voltage_stabilizer": [354.0, -137.0, "hydraulic_boost"],
		"overload_clutch":    [354.0, -103.0, "cable_damper"],
		"titan_anchor_winch": [454.0, -120.0, "voltage_stabilizer"],

		# 2. Prongs (-60 deg)
		"rubber_grip":        [136.0, -60.0, ""],
		"wide_span":          [244.0, -75.0, "rubber_grip"],
		"l_hook_tip":         [244.0, -45.0, "rubber_grip"],
		"double_hook_claw":   [354.0, -77.0, "wide_span"],
		"precision_brake":    [354.0, -43.0, "l_hook_tip"],
		"dragon_claw_alloy":  [454.0, -60.0, "double_hook_claw"],

		# 3. Special (0 deg)
		"precision_laser":    [136.0, 0.0, ""],
		"magnet_coil":        [244.0, -18.0, "precision_laser"],
		"nudge_sweeper":      [244.0, 0.0, "precision_laser"],
		"landing_shockwave":  [244.0, 18.0, "precision_laser"],
		"magnetic_resonance": [356.0, -21.0, "magnet_coil"],
		"quake_resonator":    [356.0, 0.0, "nudge_sweeper"],
		"mana_overcharge":    [356.0, 21.0, "landing_shockwave"],
		"dragon_flame_breath":[458.0, 10.0, "mana_overcharge"],

		# 4. Mobility (60 deg)
		"gantry_speed":       [136.0, 60.0, ""],
		"empty_retract_boost":[244.0, 45.0, "gantry_speed"],
		"energy_cells":       [244.0, 75.0, "gantry_speed"],
		"astral_chronometer": [354.0, 43.0, "empty_retract_boost"],
		"combo_refund":       [354.0, 77.0, "energy_cells"],
		"synergy_reroll":     [454.0, 52.0, "mana_crystal_recycle"],
		"mana_crystal_recycle":[454.0, 74.0, "combo_refund"],

		# 5. Chute (120 deg)
		"coin_multiplier":    [136.0, 120.0, ""],
		"chute_bouncer":      [244.0, 102.0, "coin_multiplier"],
		"stack_density":      [244.0, 120.0, "coin_multiplier"],
		"scrap_extractor":    [244.0, 138.0, "coin_multiplier"],
		"relic_appraisal":    [358.0, 99.0, "chute_bouncer"],
		"chute_lip_lower":    [358.0, 114.0, "stack_density"],
		"avalanche_timer":    [358.0, 129.0, "stack_density"],
		"double_up_shield":   [358.0, 144.0, "scrap_extractor"],
		"overclock_core":     [460.0, 106.0, "chute_bouncer"],
		"arcane_chute_portal":[460.0, 132.0, "relic_appraisal"],

		# 6. Auto (180 deg)
		"trophy_shelf_slots": [136.0, 180.0, ""],
		"auto_claw_ai":       [244.0, 165.0, "trophy_shelf_slots"],
		"codex_set_amp":      [244.0, 195.0, "trophy_shelf_slots"],
		"mini_vacuum":        [354.0, 160.0, "auto_claw_ai"],
		"ai_target_filter":   [354.0, 177.0, "auto_claw_ai"],
		"offline_doubler":    [354.0, 196.0, "codex_set_amp"],
		"auto_shift_loop":    [454.0, 170.0, "mini_vacuum"],
	}

	for u in UpgradeTreeData.get_all_upgrades():
		var uid: String = String(u["id"])
		var cid: String = String(u["category"])
		_node_cat[uid] = cid
		_node_icon[uid] = _get_icon_for_upgrade(uid, cid)
		_node_short[uid] = _short_label(u)
		if spec.has(uid):
			var s: Array = spec[uid]
			_node_pos[uid] = _polar(float(s[0]), float(s[1]))
			_node_visual_parent[uid] = String(s[2])
		else:
			_node_pos[uid] = _polar(320.0, 0.0)
			_node_visual_parent[uid] = String(u.get("prereq", ""))

	# 6 outer sector header pills cleanly in open sky
	var cat_angles := {"torque": -120.0, "prongs": -60.0, "special": 0.0, "mobility": 60.0, "chute": 120.0, "auto": 180.0}
	for cid in cat_angles.keys():
		_cat_label_pos[cid] = _polar(310.0, float(cat_angles[cid]))

	# 3 Evolution Keystones in clean open valleys between adjacent sectors
	_evo_pos["tesla_arc_claw"] = _polar(310.0, -90.0)
	_evo_pos["seismic_crusher_claw"] = _polar(310.0, 30.0)
	_evo_pos["midas_alchemy_claw"] = _polar(310.0, 150.0)


func _get_node_visibility(uid: String) -> int:
	# Returns: 2 = full visible (root/owned/prereq met), 1 = ghosted silhouette (1 step ahead), 0 = deep fog star dot
	if not fog_mode:
		return 2
	var lv: int = IncrementalState.get_upgrade_level(uid)
	if lv > 0 or IncrementalState.can_buy_upgrade(uid):
		return 2
	var vp: String = String(_node_visual_parent.get(uid, ""))
	if vp.is_empty():
		return 2
	var u: Dictionary = UpgradeTreeData.get_upgrade_def(uid)
	var pre: String = String(u.get("prereq", ""))
	if not pre.is_empty() and IncrementalState.get_upgrade_level(pre) > 0:
		return 2
	if IncrementalState.get_upgrade_level(vp) > 0:
		return 2
	# 1 step beyond a visible node -> ghosted silhouette so player anticipates what opens next!
	var gp: String = String(_node_visual_parent.get(vp, ""))
	if gp.is_empty() or IncrementalState.get_upgrade_level(gp) > 0:
		return 1
	return 0


func toggle_fog_mode() -> bool:
	fog_mode = not fog_mode
	fit_to_view(size.x < size.y)
	queue_redraw()
	return fog_mode


func fit_to_view(is_portrait: bool) -> void:
	_pan = Vector2.ZERO
	var sz: Vector2 = size
	# Compute bounding radius of currently visible nodes so early game zooms in nicely & expands smoothly!
	var max_r: float = 285.0
	for uid in _node_pos.keys():
		if _get_node_visibility(uid) >= 1:
			max_r = maxf(max_r, (_node_pos[uid] as Vector2).length() + 68.0)
	if not fog_mode:
		max_r = 510.0
	var span: float = max_r * 2.0
	if sz.x < 10.0 or sz.y < 10.0:
		_zoom = 0.68 if is_portrait else 0.82
	else:
		_zoom = clampf(minf(sz.x / span, sz.y / span) * 0.96, 0.42, 1.15)
	queue_redraw()


func adjust_zoom(delta: float) -> void:
	_zoom = clampf(_zoom + delta, 0.38, 1.65)
	queue_redraw()


func reset_view(is_portrait: bool) -> void:
	fit_to_view(is_portrait)


func trigger_purchase_vfx(uid: String) -> void:
	_pop_nodes[uid] = 1.0
	var vp: String = String(_node_visual_parent.get(uid, ""))
	var from_p: Vector2 = _node_pos.get(vp, Vector2.ZERO) if not vp.is_empty() else Vector2.ZERO
	var to_p: Vector2 = _node_pos.get(uid, Vector2.ZERO)
	var col: Color = _cat_colors.get(_node_cat.get(uid, "torque"), Color("#fde047"))
	_pulse_edges.append({"from": from_p, "to": to_p, "t": 0.0, "col": col})
	queue_redraw()


func _process(delta: float) -> void:
	if not visible:
		return
	_time += delta
	for i in range(_pulse_edges.size() - 1, -1, -1):
		_pulse_edges[i]["t"] = float(_pulse_edges[i]["t"]) + delta * 2.6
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
		_pan = (_drag_start_pan + diff).clamp(Vector2(-480.0, -440.0), Vector2(480.0, 440.0))
		queue_redraw()
		accept_event()


func _handle_tap(screen_pos: Vector2) -> void:
	var vp: Vector2 = _screen_to_virtual(screen_pos)
	var hit_r: float = maxf(MEDALLION_R * 1.25, 32.0 / maxf(_zoom, 0.45))

	for uid in _node_pos.keys():
		if _get_node_visibility(uid) == 0:
			continue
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

	for eid in _evo_pos.keys():
		var ep: Vector2 = _evo_pos[eid]
		if vp.distance_to(ep) <= hit_r:
			selected_id = eid
			selected_is_evo = true
			node_selected.emit(eid, true)
			queue_redraw()
			return


func _draw() -> void:
	var rect := Rect2(Vector2.ZERO, size)
	# 1) Deep midnight celestial star-chart background
	draw_rect(rect, Color("#0a0716"), true)
	var center: Vector2 = _virtual_to_screen(Vector2.ZERO)

	# Soft layered cosmic nebula bloom
	for k in range(6, 0, -1):
		var rad: float = (85.0 + float(k) * 86.0) * _zoom
		var alpha: float = 0.040 * (7.0 - float(k)) / 6.0
		draw_circle(center, rad, Color(0.36, 0.17, 0.68, alpha))
	draw_circle(center, 118.0 * _zoom, Color(0.95, 0.72, 0.24, 0.065))

	# Twinkling distant stars
	for st in _stars:
		var sp: Vector2 = _virtual_to_screen(st["p"] as Vector2)
		if not rect.has_point(sp):
			continue
		var tw: float = 0.42 + 0.58 * sin(_time * float(st["sp"]) + float(st["ph"]))
		var sc: Color = st["col"] as Color
		sc.a = tw * 0.72
		draw_circle(sp, float(st["r"]) * clampf(_zoom, 0.65, 1.25), sc)

	# Fine antique-brass astrolabe rings + 72 subtle degree ticks
	for ring_r in [136.0, 244.0, 354.0, 456.0]:
		draw_arc(center, ring_r * _zoom, 0.0, TAU, 84, Color(0.84, 0.68, 0.34, 0.11), 1.0, true)
	for ti in range(72):
		var a: float = deg_to_rad(float(ti) * 5.0)
		var r0: float = (238.0 if ti % 6 == 0 else 241.0) * _zoom
		var r1: float = 247.0 * _zoom
		draw_line(center + Vector2(cos(a), sin(a)) * r0, center + Vector2(cos(a), sin(a)) * r1, Color(0.86, 0.70, 0.36, 0.16 if ti % 6 == 0 else 0.08), 1.0, true)

	# 2) Constellation filaments (refined glowing star-lines + gliding energy motes)
	var all_u: Array[Dictionary] = UpgradeTreeData.get_all_upgrades()
	for u in all_u:
		var uid: String = String(u["id"])
		var vis: int = _get_node_visibility(uid)
		if vis == 0:
			continue
		var vp_id: String = String(_node_visual_parent.get(uid, ""))
		var p_from: Vector2 = _virtual_to_screen(_node_pos.get(vp_id, Vector2.ZERO) if not vp_id.is_empty() else Vector2.ZERO)
		var p_to: Vector2 = _virtual_to_screen(_node_pos.get(uid, Vector2.ZERO))
		var lv: int = IncrementalState.get_upgrade_level(uid)
		var max_lv: int = int(u["max_level"])
		var can_buy: bool = IncrementalState.can_buy_upgrade(uid)
		var accent: Color = _cat_colors.get(_node_cat.get(uid, "torque"), Color("#f59e0b"))

		if vis == 1:
			_draw_dashed_line(p_from, p_to, Color(accent.r, accent.g, accent.b, 0.22), 1.3 * _zoom, 7.0 * _zoom)
		elif lv >= max_lv:
			draw_line(p_from, p_to, Color(1.0, 0.86, 0.38, 0.28), 6.0 * _zoom, true)
			draw_line(p_from, p_to, Color("#fde68a"), 2.2 * _zoom, true)
		elif can_buy:
			var col_b: Color = accent.lerp(Color("#fde047"), 0.45)
			draw_line(p_from, p_to, Color(col_b.r, col_b.g, col_b.b, 0.24), 5.2 * _zoom, true)
			draw_line(p_from, p_to, col_b, 2.0 * _zoom, true)
			# Subtle gliding energy mote along affordable branch
			var mt: float = fmod(_time * 0.55 + float(uid.hash() % 100) * 0.01, 1.0)
			var mp: Vector2 = p_from.lerp(p_to, mt)
			draw_circle(mp, 3.2 * _zoom, Color(1.0, 0.94, 0.65, 0.82))
		elif lv > 0:
			draw_line(p_from, p_to, Color(accent.r, accent.g, accent.b, 0.20), 4.5 * _zoom, true)
			draw_line(p_from, p_to, Color(accent.r, accent.g, accent.b, 0.82), 1.9 * _zoom, true)
		else:
			draw_line(p_from, p_to, Color(accent.r, accent.g, accent.b, 0.32), 1.5 * _zoom, true)

	# Evolution keystone filaments
	for eid in _evo_pos.keys():
		var edef: Dictionary = ClawEvolutionData.get_evolution(eid)
		var ep: Vector2 = _virtual_to_screen(_evo_pos[eid] as Vector2)
		var unlocked_evo: bool = IncrementalState.has_evolution(eid)
		var ecol: Color = Color(String(edef.get("color", "#fde047")))
		for rk in ["req_a", "req_b"]:
			var rid: String = String(edef.get(rk, ""))
			if _get_node_visibility(rid) == 0:
				continue
			var pp: Vector2 = _virtual_to_screen(_node_pos.get(rid, Vector2.ZERO))
			if unlocked_evo:
				draw_line(pp, ep, Color(ecol.r, ecol.g, ecol.b, 0.28), 5.0 * _zoom, true)
				draw_line(pp, ep, ecol, 2.0 * _zoom, true)
			else:
				_draw_dashed_line(pp, ep, Color(ecol.r, ecol.g, ecol.b, 0.20), 1.2 * _zoom, 6.0 * _zoom)

	# Purchase pulse VFX
	for pe in _pulse_edges:
		var pf: Vector2 = _virtual_to_screen(pe["from"] as Vector2)
		var pt: Vector2 = _virtual_to_screen(pe["to"] as Vector2)
		var t: float = float(pe["t"])
		var cur_p: Vector2 = pf.lerp(pt, t)
		draw_circle(cur_p, 12.0 * _zoom, Color(1.0, 0.90, 0.42, (1.0 - t) * 0.50))
		draw_circle(cur_p, 4.8 * _zoom, Color(1.0, 0.98, 0.88, 1.0 - t))

	# 3) Central Arcane Claw Core Medallion
	_draw_core_medallion(center)

	# 4) Deep-fog distant star dots (hints of undiscovered outer constellation)
	for u in all_u:
		var uid: String = String(u["id"])
		if _get_node_visibility(uid) == 0:
			var sp: Vector2 = _virtual_to_screen(_node_pos.get(uid, Vector2.ZERO))
			var ac: Color = _cat_colors.get(_node_cat.get(uid, "torque"), Color("#94a3b8"))
			draw_circle(sp, 3.2 * _zoom, Color(ac.r, ac.g, ac.b, 0.22))

	# 5) Sleek Circular Upgrade Medallions
	var font: Font = ThemeDB.fallback_font
	for u in all_u:
		var uid: String = String(u["id"])
		var vis: int = _get_node_visibility(uid)
		if vis > 0:
			_draw_upgrade_medallion(u, vis, font)

	# 6) 3 Evolution Keystones (refined diamond crests)
	for eid in _evo_pos.keys():
		_draw_evolution_crest(eid, font)

	# 7) Floating Sector Title Badges (placed cleanly outside active radius)
	var badge_r: float = 310.0 if fog_mode else 506.0
	for cat in UpgradeTreeData.CATEGORIES:
		var cid: String = String(cat["id"])
		var ang_deg := {"torque": -120.0, "prongs": -60.0, "special": 0.0, "mobility": 60.0, "chute": 120.0, "auto": 180.0}
		var max_cat_r: float = 160.0
		for u in UpgradeTreeData.get_upgrades_in_category(cid):
			var uid: String = String(u["id"])
			if _get_node_visibility(uid) >= 1:
				max_cat_r = maxf(max_cat_r, (_node_pos[uid] as Vector2).length())
		var lp: Vector2 = _virtual_to_screen(_polar(max_cat_r + 88.0, float(ang_deg.get(cid, 0.0))))
		var lbl_txt: String = String(cat["label"])
		var accent: Color = _cat_colors.get(cid, Color("#fde047"))
		var fsz: int = clampi(int(roundf(12.5 * _zoom)), 10, 15)
		var tsz: Vector2 = font.get_string_size(lbl_txt, HORIZONTAL_ALIGNMENT_CENTER, -1, fsz)
		var pill := Rect2(lp - Vector2(tsz.x * 0.5 + 10.0, tsz.y * 0.5 + 4.0), Vector2(tsz.x + 20.0, tsz.y + 8.0))
		draw_rect(pill, Color(0.06, 0.05, 0.12, 0.86), true)
		draw_rect(pill, Color(accent.r, accent.g, accent.b, 0.65), false, 1.2)
		draw_string(font, Vector2(lp.x - tsz.x * 0.5, lp.y + fsz * 0.35), lbl_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, accent.lightened(0.35))

	# Clean antique-gold frame border
	draw_rect(rect.grow(-1.0), Color("#b88e44"), false, 1.8)


func _draw_core_medallion(center: Vector2) -> void:
	var r: float = CORE_R * _zoom
	draw_circle(center, r * 1.32, Color(0.98, 0.78, 0.25, 0.12 + 0.05 * sin(_time * 2.2)))
	draw_arc(center, r * 1.18, _time * 0.35, _time * 0.35 + TAU * 0.84, 40, Color("#fde047"), 1.8 * _zoom, true)
	draw_circle(center, r, Color("#1d130a"))
	draw_arc(center, r, 0.0, TAU, 40, Color("#e2a83c"), 2.8 * _zoom, true)
	draw_arc(center, r * 0.86, 0.0, TAU, 36, Color(1.0, 0.90, 0.55, 0.55), 1.0 * _zoom, true)
	if _core_icon != null:
		var isz: float = r * 1.22
		draw_texture_rect(_core_icon, Rect2(center - Vector2(isz * 0.5, isz * 0.5), Vector2(isz, isz)), false)
	var font: Font = ThemeDB.fallback_font
	var fsz: int = clampi(int(roundf(11.0 * _zoom)), 9, 13)
	var txt := "마법 집게 코어"
	var tw: float = font.get_string_size(txt, HORIZONTAL_ALIGNMENT_CENTER, -1, fsz).x
	var by: float = center.y + r + 4.0 * _zoom
	draw_rect(Rect2(center.x - tw * 0.5 - 6.0, by, tw + 12.0, float(fsz) + 5.0), Color(0.08, 0.05, 0.04, 0.90), true)
	draw_rect(Rect2(center.x - tw * 0.5 - 6.0, by, tw + 12.0, float(fsz) + 5.0), Color("#cfa042"), false, 1.0)
	draw_string(font, Vector2(center.x - tw * 0.5, by + float(fsz) + 0.5), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, Color("#fef08a"))


func _draw_upgrade_medallion(u: Dictionary, vis: int, font: Font) -> void:
	var uid: String = String(u["id"])
	var p: Vector2 = _virtual_to_screen(_node_pos.get(uid, Vector2.ZERO))
	var lv: int = IncrementalState.get_upgrade_level(uid)
	var max_lv: int = int(u["max_level"])
	var can_buy: bool = IncrementalState.can_buy_upgrade(uid)
	var prereq_ok: bool = IncrementalState.is_prereq_met(uid)
	var is_sel: bool = (not selected_is_evo and selected_id == uid)
	var is_key: bool = bool(u.get("is_keystone", false))
	var accent: Color = _cat_colors.get(_node_cat.get(uid, "torque"), Color("#f59e0b"))

	var pop_scale: float = 1.0 + 0.22 * sin(float(_pop_nodes.get(uid, 0.0)) * PI)
	var r: float = (KEYSTONE_R if is_key else MEDALLION_R) * _zoom * pop_scale

	# Ghosted 1-step-ahead Fog-of-War node
	if vis == 1:
		draw_circle(p, r, Color(0.08, 0.08, 0.15, 0.72))
		draw_arc(p, r, 0.0, TAU, 28, Color(accent.r, accent.g, accent.b, 0.34), 1.4, true)
		if is_sel:
			draw_arc(p, r + 4.5 * _zoom, 0.0, TAU, 28, Color("#fde047"), 1.8, true)
		var q_fsz: int = clampi(int(roundf(15.0 * _zoom)), 10, 18)
		draw_string(font, p + Vector2(-4.5 * _zoom, 5.5 * _zoom), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, q_fsz, Color(0.62, 0.68, 0.80, 0.75))
		return

	# Soft refined radial glow for affordable / MAX nodes (NO neon green square!)
	if lv >= max_lv:
		draw_circle(p, r * 1.38, Color(1.0, 0.82, 0.28, 0.22))
	elif can_buy:
		var pulse: float = 0.5 + 0.5 * sin(_time * 3.8)
		var glow_c: Color = accent.lerp(Color("#fde047"), 0.52)
		draw_circle(p, r * (1.28 + 0.16 * pulse), Color(glow_c.r, glow_c.g, glow_c.b, 0.18 + 0.14 * pulse))

	# Rotating golden selection halo
	if is_sel:
		draw_arc(p, r + 5.5 * _zoom, _time * 1.5, _time * 1.5 + TAU * 0.82, 32, Color("#fde047"), 2.2 * _zoom, true)
		draw_arc(p, r + 2.5 * _zoom, 0.0, TAU, 32, Color("#fef9c3"), 1.2 * _zoom, true)

	# Circular medallion body + beveled brass/accent rim
	var fill_col: Color = Color("#2c1d09") if lv >= max_lv else (Color("#161124") if (lv > 0 or can_buy) else Color("#11111c"))
	var rim_col: Color = Color("#fde047") if lv >= max_lv else (accent.lerp(Color("#fde68a"), 0.42) if can_buy else (accent if (lv > 0 or prereq_ok) else Color("#475569")))
	draw_circle(p, r, fill_col)
	draw_arc(p, r, 0.0, TAU, 32, rim_col, (2.6 if (lv >= max_lv or can_buy or is_sel or is_key) else 1.7), true)
	draw_arc(p, r * 0.84, 0.0, TAU, 28, Color(rim_col.r, rim_col.g, rim_col.b, 0.35), 1.0, true)

	# Crisp centered icon
	var icon_tex: Texture2D = _node_icon.get(uid, _core_icon) as Texture2D
	if icon_tex != null:
		var isz: float = r * 1.22
		var tint: Color = Color.WHITE if (lv > 0 or can_buy or prereq_ok) else Color(0.45, 0.48, 0.56, 0.55)
		draw_texture_rect(icon_tex, Rect2(p - Vector2(isz * 0.5, isz * 0.5), Vector2(isz, isz)), false, tint)

	# Subtle golden up-chevron pip at top-right if affordable
	if can_buy:
		var pip_p: Vector2 = p + Vector2(r * 0.72, -r * 0.72)
		draw_circle(pip_p, 6.5 * _zoom, Color("#713f12"))
		draw_arc(pip_p, 6.5 * _zoom, 0.0, TAU, 16, Color("#fde047"), 1.3, true)
		var pfsz: int = clampi(int(roundf(9.0 * _zoom)), 7, 11)
		draw_string(font, pip_p + Vector2(-3.2 * _zoom, 3.2 * _zoom), "+", HORIZONTAL_ALIGNMENT_LEFT, -1, pfsz, Color("#fef08a"))

	# Sleek level pill at bottom rim ("2/6" or "MAX")
	var badge_txt: String = "MAX" if lv >= max_lv else ("%d/%d" % [lv, max_lv])
	var bfsz: int = clampi(int(roundf(9.5 * _zoom)), 8, 12)
	var btw: float = font.get_string_size(badge_txt, HORIZONTAL_ALIGNMENT_CENTER, -1, bfsz).x
	var brect := Rect2(p.x - btw * 0.5 - 4.5, p.y + r - 5.5 * _zoom, btw + 9.0, float(bfsz) + 3.5)
	var bbg: Color = Color("#713f12") if lv >= max_lv else Color(0.06, 0.06, 0.11, 0.94)
	var btx: Color = Color("#fef08a") if lv >= max_lv else (Color("#fde68a") if can_buy else Color("#cbd5e1"))
	draw_rect(brect, bbg, true)
	draw_rect(brect, Color(rim_col.r, rim_col.g, rim_col.b, 0.80), false, 1.0)
	draw_string(font, Vector2(p.x - btw * 0.5, brect.position.y + float(bfsz)), badge_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, bfsz, btx)

	# Short Korean title underneath medallion when zoom is comfortable
	if _zoom >= 0.56:
		var sname: String = String(_node_short.get(uid, ""))
		var nfsz: int = clampi(int(roundf(10.0 * _zoom)), 8, 12)
		var ntw: float = font.get_string_size(sname, HORIZONTAL_ALIGNMENT_CENTER, -1, nfsz).x
		var ny: float = brect.end.y + float(nfsz) + 2.0
		var lrect := Rect2(p.x - ntw * 0.5 - 4.0, brect.end.y + 1.0, ntw + 8.0, float(nfsz) + 3.5)
		draw_rect(lrect, Color(0.05, 0.04, 0.11, 0.80), true)
		draw_string(font, Vector2(p.x - ntw * 0.5, ny), sname, HORIZONTAL_ALIGNMENT_LEFT, -1, nfsz, Color("#f8fafc") if (lv > 0 or can_buy or is_sel) else Color("#94a3b8"))


func _draw_evolution_crest(eid: String, font: Font) -> void:
	var edef: Dictionary = ClawEvolutionData.get_evolution(eid)
	var p: Vector2 = _virtual_to_screen(_evo_pos[eid] as Vector2)
	var unlocked: bool = IncrementalState.has_evolution(eid)
	var is_sel: bool = (selected_is_evo and selected_id == eid)
	var ecol: Color = Color(String(edef.get("color", "#fde047")))
	var r: float = 22.0 * _zoom

	var pts := PackedVector2Array([
		p + Vector2(0.0, -r), p + Vector2(r, 0.0), p + Vector2(0.0, r), p + Vector2(-r, 0.0)
	])
	if unlocked:
		draw_circle(p, r * 1.35, Color(ecol.r, ecol.g, ecol.b, 0.22 + 0.10 * sin(_time * 3.5)))
	if is_sel:
		draw_arc(p, r * 1.38, 0.0, TAU, 24, Color("#fde047"), 2.0 * _zoom, true)
	draw_colored_polygon(pts, Color("#1f160a") if unlocked else Color(0.08, 0.08, 0.14, 0.85))
	pts.append(pts[0])
	draw_polyline(pts, ecol if unlocked else Color(ecol.r, ecol.g, ecol.b, 0.45), 2.2 if unlocked else 1.4, true)
	var s_fsz: int = clampi(int(roundf(13.0 * _zoom)), 10, 17)
	draw_string(font, p + Vector2(-5.5 * _zoom, 4.5 * _zoom), "★", HORIZONTAL_ALIGNMENT_LEFT, -1, s_fsz, ecol if unlocked else Color("#64748b"))
	if _zoom >= 0.56:
		var sname: String = String(edef.get("short_name", eid))
		var fsz: int = clampi(int(roundf(9.5 * _zoom)), 8, 11)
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
		var seg_end: float = minf(cur + step * 0.52, dist)
		draw_line(from_p + dir * cur, from_p + dir * seg_end, col, width, true)
		cur += step
