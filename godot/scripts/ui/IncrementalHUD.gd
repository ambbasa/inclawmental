class_name IncrementalHUD
extends CanvasLayer

## Inclawmental Responsive Arcade HUD (Desktop Landscape + Mobile Portrait).
## Warm Dark-Walnut & Antique-Brass styling matching Clawmancer, zero broken emojis,
## built-in Touch Virtual D-Pad, Front/Side View toggle, and 21-Node Upgrade Workshop.

signal side_view_requested()

var _claw_stage: ClawStage
var _top_bar: PanelContainer
var _top_outer: VBoxContainer
var _top_row1: HBoxContainer
var _top_row2: HBoxContainer
var _lbl_coins: Label
var _lbl_scrap: Label
var _lbl_energy: Label
var _lbl_capacity: Label
var _lbl_trophies: Label
var _btn_auto: Button
var _tier_buttons: Dictionary = {}

var _bottom_root: Control
var _dpad_panel: Control
var _action_box: Control
var _virtual_move := Vector2.ZERO
var _dpad_flags := {"up": false, "down": false, "left": false, "right": false}

var _toast_panel: PanelContainer
var _toast_label: Label
var _toast_timer: float = 0.0

var _upgrade_modal: PanelContainer
var _upgrade_list_box: VBoxContainer
var _selected_cat: String = "torque"

var _shift_modal: PanelContainer
var _shift_summary_lbl: Label


func bind_stage(stage: ClawStage) -> void:
	_claw_stage = stage


func get_virtual_move() -> Vector2:
	return _virtual_move


func _ready() -> void:
	layer = 10
	_build_top_bar()
	_build_bottom_controls()
	_build_toast()
	_build_upgrade_modal()
	_build_shift_summary_modal()

	get_viewport().size_changed.connect(_apply_responsive_layout)
	EventBus.resources_changed.connect(_refresh_hud)
	EventBus.shift_state_changed.connect(_refresh_hud)
	EventBus.cabinet_tier_changed.connect(func(_t: int): _refresh_hud())
	EventBus.auto_claw_toggled.connect(func(_e: bool): _refresh_hud())
	EventBus.upgrade_purchased.connect(func(_id: String, _lv: int):
		_refresh_hud()
		if _upgrade_modal.visible:
			_rebuild_upgrade_list()
	)
	EventBus.toast_requested.connect(_show_toast)
	EventBus.shift_summary_requested.connect(_show_shift_summary)
	_apply_responsive_layout()
	_refresh_hud()


func _process(delta: float) -> void:
	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0:
			_toast_panel.visible = false


func _make_brass_panel(bg: Color = Color(0.08, 0.06, 0.05, 0.90), border: Color = Color("#c89d4c"), radius: int = 8) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_width_left = 2
	sb.border_width_right = 2
	sb.border_width_top = 2
	sb.border_width_bottom = 2
	sb.border_color = border
	sb.corner_radius_top_left = radius
	sb.corner_radius_top_right = radius
	sb.corner_radius_bottom_left = radius
	sb.corner_radius_bottom_right = radius
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	return sb


func _style_arcade_btn(btn: Button, bg: Color = Color("#241b14"), border: Color = Color("#c89d4c"), font_col: Color = Color("#fef3c7"), font_sz: int = 16) -> void:
	btn.add_theme_font_size_override("font_size", font_sz)
	btn.add_theme_color_override("font_color", font_col)
	btn.add_theme_color_override("font_hover_color", Color("#ffffff"))
	btn.add_theme_color_override("font_pressed_color", Color("#fde047"))
	var normal_sb := _make_brass_panel(bg, border, 8)
	var hover_sb := _make_brass_panel(bg.lightened(0.14), border.lightened(0.18), 8)
	var pressed_sb := _make_brass_panel(bg.darkened(0.16), Color("#fde047"), 8)
	btn.add_theme_stylebox_override("normal", normal_sb)
	btn.add_theme_stylebox_override("hover", hover_sb)
	btn.add_theme_stylebox_override("pressed", pressed_sb)
	btn.add_theme_stylebox_override("focus", hover_sb)


func _build_top_bar() -> void:
	_top_bar = PanelContainer.new()
	_top_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	var sb := _make_brass_panel(Color(0.08, 0.06, 0.05, 0.92), Color("#c89d4c"), 0)
	sb.border_width_left = 0
	sb.border_width_right = 0
	sb.border_width_top = 0
	sb.border_width_bottom = 2
	_top_bar.add_theme_stylebox_override("panel", sb)
	add_child(_top_bar)

	_top_outer = VBoxContainer.new()
	_top_outer.add_theme_constant_override("separation", 6)
	_top_bar.add_child(_top_outer)

	_top_row1 = HBoxContainer.new()
	_top_row1.add_theme_constant_override("separation", 14)
	_top_outer.add_child(_top_row1)

	var title := Label.new()
	title.text = "inCLAWmental"
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color("#fcd34d"))
	_top_row1.add_child(title)

	_lbl_coins = Label.new()
	_lbl_coins.add_theme_font_size_override("font_size", 18)
	_lbl_coins.add_theme_color_override("font_color", Color("#fde047"))
	_top_row1.add_child(_lbl_coins)

	_lbl_scrap = Label.new()
	_lbl_scrap.add_theme_font_size_override("font_size", 16)
	_lbl_scrap.add_theme_color_override("font_color", Color("#fb923c"))
	_top_row1.add_child(_lbl_scrap)

	_lbl_energy = Label.new()
	_lbl_energy.add_theme_font_size_override("font_size", 17)
	_lbl_energy.add_theme_color_override("font_color", Color("#4ade80"))
	_top_row1.add_child(_lbl_energy)

	_lbl_capacity = Label.new()
	_lbl_capacity.add_theme_font_size_override("font_size", 15)
	_lbl_capacity.add_theme_color_override("font_color", Color("#e2e8f0"))
	_top_row1.add_child(_lbl_capacity)

	_lbl_trophies = Label.new()
	_lbl_trophies.add_theme_font_size_override("font_size", 15)
	_lbl_trophies.add_theme_color_override("font_color", Color("#d8b4fe"))
	_top_row1.add_child(_lbl_trophies)

	_top_row2 = HBoxContainer.new()
	_top_row2.add_theme_constant_override("separation", 8)
	_top_outer.add_child(_top_row2)

	for tid in [1, 2, 3]:
		var btn := Button.new()
		btn.text = "T%d" % tid
		_style_arcade_btn(btn, Color("#241b14"), Color("#b88e44"), Color("#fef3c7"), 15)
		btn.custom_minimum_size = Vector2(64, 36)
		btn.pressed.connect(func():
			if IncrementalState.unlock_or_select_tier(tid):
				var tname: String = String(CabinetTierData.get_tier(tid)["name"])
				_show_toast("캐비닛 전환: %s" % tname, Color("#fcd34d"))
			else:
				var td: Dictionary = CabinetTierData.get_tier(tid)
				_show_toast("해금 필요: %d 코인, 고철 %d" % [int(td["unlock_coins"]), int(td["unlock_scrap"])], Color("#f87171"))
		)
		_top_row2.add_child(btn)
		_tier_buttons[tid] = btn

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_top_row2.add_child(spacer)

	var btn_view := Button.new()
	btn_view.text = "시점 [V]"
	_style_arcade_btn(btn_view, Color("#1f2937"), Color("#94a3b8"), Color("#e2e8f0"), 15)
	btn_view.custom_minimum_size = Vector2(88, 36)
	btn_view.pressed.connect(func(): side_view_requested.emit())
	_top_row2.add_child(btn_view)

	_btn_auto = Button.new()
	_btn_auto.text = "오토 잠김"
	_style_arcade_btn(_btn_auto, Color("#241b14"), Color("#94a3b8"), Color("#cbd5e1"), 15)
	_btn_auto.custom_minimum_size = Vector2(96, 36)
	_btn_auto.pressed.connect(func():
		if IncrementalState.get_upgrade_level("auto_claw_ai") <= 0:
			_show_toast("개조 [6. 자동·진열장 -> 오토 크레인 AI]를 먼저 해금하세요", Color("#f59e0b"))
			return
		IncrementalState.set_auto_claw_enabled(not IncrementalState.auto_claw_enabled)
	)
	_top_row2.add_child(_btn_auto)

	var btn_upg := Button.new()
	btn_upg.text = "개조 공방 [U]"
	_style_arcade_btn(btn_upg, Color("#3a2614"), Color("#f59e0b"), Color("#fde047"), 16)
	btn_upg.custom_minimum_size = Vector2(124, 36)
	btn_upg.pressed.connect(toggle_upgrade_modal)
	_top_row2.add_child(btn_upg)


func _build_bottom_controls() -> void:
	_bottom_root = Control.new()
	_bottom_root.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_bottom_root.offset_top = -196.0
	_bottom_root.offset_bottom = -12.0
	_bottom_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bottom_root)

	# Bottom-Left: Touch Virtual D-Pad (works on phone touch & mouse click-hold)
	_dpad_panel = Control.new()
	_dpad_panel.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_dpad_panel.offset_left = 18.0
	_dpad_panel.offset_right = 210.0
	_dpad_panel.offset_top = -184.0
	_dpad_panel.offset_bottom = -4.0
	_dpad_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bottom_root.add_child(_dpad_panel)

	var pad_specs: Array[Dictionary] = [
		{"key": "up", "lbl": "▲", "pos": Vector2(64, 4)},
		{"key": "down", "lbl": "▼", "pos": Vector2(64, 120)},
		{"key": "left", "lbl": "◀", "pos": Vector2(4, 62)},
		{"key": "right", "lbl": "▶", "pos": Vector2(124, 62)},
	]
	for spec in pad_specs:
		var k: String = String(spec["key"])
		var b := Button.new()
		b.text = String(spec["lbl"])
		b.position = spec["pos"] as Vector2
		b.size = Vector2(58, 56)
		_style_arcade_btn(b, Color(0.11, 0.08, 0.06, 0.86), Color("#c89d4c"), Color("#fef3c7"), 22)
		b.button_down.connect(func():
			if IncrementalState.auto_claw_enabled:
				IncrementalState.set_auto_claw_enabled(false)
			_dpad_flags[k] = true
			_sync_dpad_vector()
		)
		b.button_up.connect(func():
			_dpad_flags[k] = false
			_sync_dpad_vector()
		)
		_dpad_panel.add_child(b)

	# Bottom-Right: Primary Action Cluster (Drop, Nudge [E], Shake [R], Reroll)
	var right_v := VBoxContainer.new()
	right_v.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	right_v.offset_left = -320.0
	right_v.offset_right = -18.0
	right_v.offset_top = -132.0
	right_v.offset_bottom = -8.0
	right_v.add_theme_constant_override("separation", 10)
	_bottom_root.add_child(right_v)
	_action_box = right_v

	var top_acts := HBoxContainer.new()
	top_acts.add_theme_constant_override("separation", 10)
	top_acts.alignment = BoxContainer.ALIGNMENT_END
	right_v.add_child(top_acts)

	var btn_drop := Button.new()
	btn_drop.text = "집게 내리기 [SPACE]"
	btn_drop.custom_minimum_size = Vector2(180, 56)
	_style_arcade_btn(btn_drop, Color("#7c2d12"), Color("#fbbf24"), Color("#fef3c7"), 18)
	btn_drop.pressed.connect(func():
		if _claw_stage != null:
			if IncrementalState.auto_claw_enabled:
				IncrementalState.set_auto_claw_enabled(false)
			_claw_stage.trigger_drop(false)
	)
	top_acts.add_child(btn_drop)

	var btn_nudge := Button.new()
	btn_nudge.text = "툭 치기 [E]"
	btn_nudge.custom_minimum_size = Vector2(120, 56)
	_style_arcade_btn(btn_nudge, Color("#164e63"), Color("#38bdf8"), Color("#e0f2fe"), 17)
	btn_nudge.pressed.connect(func():
		if _claw_stage != null:
			if IncrementalState.auto_claw_enabled:
				IncrementalState.set_auto_claw_enabled(false)
			_claw_stage.trigger_nudge_tap()
	)
	top_acts.add_child(btn_nudge)

	var sub_acts := HBoxContainer.new()
	sub_acts.add_theme_constant_override("separation", 10)
	sub_acts.alignment = BoxContainer.ALIGNMENT_END
	right_v.add_child(sub_acts)

	var btn_shake := Button.new()
	btn_shake.text = "흔들기 [R]"
	btn_shake.custom_minimum_size = Vector2(145, 44)
	_style_arcade_btn(btn_shake, Color("#241b14"), Color("#b88e44"), Color("#fde68a"), 15)
	btn_shake.pressed.connect(func():
		if _claw_stage != null:
			_claw_stage.trigger_shake()
	)
	sub_acts.add_child(btn_shake)

	var btn_reroll := Button.new()
	btn_reroll.text = "통 재배치"
	btn_reroll.custom_minimum_size = Vector2(145, 44)
	_style_arcade_btn(btn_reroll, Color("#241b14"), Color("#94a3b8"), Color("#e2e8f0"), 15)
	btn_reroll.pressed.connect(func():
		EventBus.claw_reroll_requested.emit()
	)
	sub_acts.add_child(btn_reroll)


func _sync_dpad_vector() -> void:
	var vx: float = (1.0 if bool(_dpad_flags["right"]) else 0.0) - (1.0 if bool(_dpad_flags["left"]) else 0.0)
	var vy: float = (1.0 if bool(_dpad_flags["down"]) else 0.0) - (1.0 if bool(_dpad_flags["up"]) else 0.0)
	_virtual_move = Vector2(vx, vy)


func _build_toast() -> void:
	_toast_panel = PanelContainer.new()
	_toast_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_toast_panel.offset_top = 104.0
	_toast_panel.offset_left = -280.0
	_toast_panel.offset_right = 280.0
	_toast_panel.visible = false
	_toast_panel.add_theme_stylebox_override("panel", _make_brass_panel(Color(0.08, 0.06, 0.05, 0.90), Color("#c89d4c"), 10))
	add_child(_toast_panel)

	_toast_label = Label.new()
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_toast_label.add_theme_font_size_override("font_size", 18)
	_toast_panel.add_child(_toast_label)


func _build_upgrade_modal() -> void:
	_upgrade_modal = PanelContainer.new()
	_upgrade_modal.set_anchors_preset(Control.PRESET_CENTER)
	_upgrade_modal.visible = false
	_upgrade_modal.add_theme_stylebox_override("panel", _make_brass_panel(Color(0.09, 0.07, 0.05, 0.96), Color("#d4a84f"), 12))
	add_child(_upgrade_modal)

	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 10)
	_upgrade_modal.add_child(root_v)

	var header := HBoxContainer.new()
	root_v.add_child(header)
	var h_lbl := Label.new()
	h_lbl.text = "기계 개조 공방 (6대 부위 · 21노드)"
	h_lbl.add_theme_font_size_override("font_size", 20)
	h_lbl.add_theme_color_override("font_color", Color("#fcd34d"))
	h_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(h_lbl)
	var close_btn := Button.new()
	close_btn.text = "닫기 [U]"
	_style_arcade_btn(close_btn, Color("#3a2614"), Color("#f59e0b"), Color("#fef3c7"), 16)
	close_btn.pressed.connect(toggle_upgrade_modal)
	header.add_child(close_btn)

	# 6 Category Tabs (GridContainer 3x2 so mobile portrait never squishes tabs)
	var tabs := GridContainer.new()
	tabs.columns = 3
	tabs.add_theme_constant_override("h_separation", 6)
	tabs.add_theme_constant_override("v_separation", 6)
	root_v.add_child(tabs)
	for cat in UpgradeTreeData.CATEGORIES:
		var cid: String = String(cat["id"])
		var tb := Button.new()
		tb.text = String(cat["label"])
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tb.custom_minimum_size = Vector2(0, 38)
		_style_arcade_btn(tb, Color("#241b14"), Color("#b88e44"), Color("#fef3c7"), 14)
		tb.pressed.connect(func():
			_selected_cat = cid
			_rebuild_upgrade_list()
		)
		tabs.add_child(tb)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_v.add_child(scroll)

	_upgrade_list_box = VBoxContainer.new()
	_upgrade_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_upgrade_list_box.add_theme_constant_override("separation", 10)
	scroll.add_child(_upgrade_list_box)


func _build_shift_summary_modal() -> void:
	_shift_modal = PanelContainer.new()
	_shift_modal.set_anchors_preset(Control.PRESET_CENTER)
	_shift_modal.offset_left = -240.0
	_shift_modal.offset_right = 240.0
	_shift_modal.offset_top = -175.0
	_shift_modal.offset_bottom = 175.0
	_shift_modal.visible = false
	_shift_modal.add_theme_stylebox_override("panel", _make_brass_panel(Color(0.09, 0.07, 0.05, 0.97), Color("#f59e0b"), 12))
	add_child(_shift_modal)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	_shift_modal.add_child(v)

	var t := Label.new()
	t.text = "교대 정산 완료"
	t.add_theme_font_size_override("font_size", 22)
	t.add_theme_color_override("font_color", Color("#fcd34d"))
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)

	_shift_summary_lbl = Label.new()
	_shift_summary_lbl.add_theme_font_size_override("font_size", 16)
	_shift_summary_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(_shift_summary_lbl)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 12)
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(btn_row)

	var btn_open_upg := Button.new()
	btn_open_upg.text = "기계 개조하기"
	btn_open_upg.custom_minimum_size = Vector2(150, 46)
	_style_arcade_btn(btn_open_upg, Color("#3a2614"), Color("#f59e0b"), Color("#fde047"), 16)
	btn_open_upg.pressed.connect(func():
		_shift_modal.visible = false
		IncrementalState.is_shift_summary_open = false
		toggle_upgrade_modal()
	)
	btn_row.add_child(btn_open_upg)

	var btn_next := Button.new()
	btn_next.text = "다음 교대 시작"
	btn_next.custom_minimum_size = Vector2(150, 46)
	_style_arcade_btn(btn_next, Color("#14532d"), Color("#4ade80"), Color("#dcfce7"), 16)
	btn_next.pressed.connect(func():
		_shift_modal.visible = false
		IncrementalState.start_new_shift(true)
	)
	btn_row.add_child(btn_next)


func _apply_responsive_layout() -> void:
	var vp: Vector2 = get_viewport().get_visible_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		return
	var is_portrait: bool = vp.y > vp.x
	var mod_w: float = minf(vp.x - 24.0, 780.0)
	var mod_h: float = minf(vp.y - 140.0, 560.0)
	_upgrade_modal.offset_left = -mod_w * 0.5
	_upgrade_modal.offset_right = mod_w * 0.5
	_upgrade_modal.offset_top = -mod_h * 0.5
	_upgrade_modal.offset_bottom = mod_h * 0.5

	var toast_w: float = minf(vp.x - 32.0, 560.0)
	_toast_panel.offset_left = -toast_w * 0.5
	_toast_panel.offset_right = toast_w * 0.5
	_toast_panel.offset_top = 112.0 if is_portrait else 102.0


func toggle_upgrade_modal() -> void:
	_upgrade_modal.visible = not _upgrade_modal.visible
	IncrementalState.is_upgrade_modal_open = _upgrade_modal.visible
	if _upgrade_modal.visible:
		_apply_responsive_layout()
		_rebuild_upgrade_list()


func _rebuild_upgrade_list() -> void:
	for ch in _upgrade_list_box.get_children():
		ch.queue_free()
	var items: Array[Dictionary] = UpgradeTreeData.get_upgrades_in_category(_selected_cat)
	for u in items:
		var uid: String = String(u["id"])
		var lv: int = IncrementalState.get_upgrade_level(uid)
		var max_lv: int = int(u["max_level"])
		var cost: Dictionary = UpgradeTreeData.get_cost(uid, lv)
		var prereq_ok: bool = IncrementalState.is_prereq_met(uid)
		var can_buy: bool = IncrementalState.can_buy_upgrade(uid)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		_upgrade_list_box.add_child(row)

		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(info)

		var name_lbl := Label.new()
		name_lbl.text = "%s [Lv %d/%d]" % [String(u["name"]), lv, max_lv]
		name_lbl.add_theme_font_size_override("font_size", 16)
		name_lbl.add_theme_color_override("font_color", Color("#fef3c7") if prereq_ok else Color("#78716c"))
		info.add_child(name_lbl)

		var desc_lbl := Label.new()
		desc_lbl.text = String(u["desc"])
		desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_lbl.add_theme_font_size_override("font_size", 13)
		desc_lbl.add_theme_color_override("font_color", Color("#d6d3d1"))
		info.add_child(desc_lbl)

		var buy_btn := Button.new()
		buy_btn.custom_minimum_size = Vector2(150, 44)
		if lv >= max_lv:
			buy_btn.text = "MAX 완료"
			buy_btn.disabled = true
			_style_arcade_btn(buy_btn, Color("#1c1917"), Color("#57534e"), Color("#a8a29e"), 14)
		elif not prereq_ok:
			var req_def: Dictionary = UpgradeTreeData.get_upgrade_def(String(u["prereq"]))
			buy_btn.text = "선행: %s" % String(req_def.get("name", ""))
			buy_btn.disabled = true
			_style_arcade_btn(buy_btn, Color("#1c1917"), Color("#57534e"), Color("#a8a29e"), 13)
		else:
			var c_txt: String = "%d 코인" % int(cost["coins"])
			if int(cost["scrap"]) > 0:
				c_txt += " + 고철 %d" % int(cost["scrap"])
			buy_btn.text = c_txt
			buy_btn.disabled = not can_buy
			_style_arcade_btn(buy_btn, Color("#3a2614") if can_buy else Color("#1c1917"), Color("#f59e0b") if can_buy else Color("#57534e"), Color("#fde047") if can_buy else Color("#78716c"), 14)
			buy_btn.pressed.connect(func():
				if IncrementalState.buy_upgrade(uid):
					AudioManager.play_sfx("anvil_strike", -5.0, 1.05)
			)
		row.add_child(buy_btn)


func _show_shift_summary(summary: Dictionary) -> void:
	var txt: String = "교대 #%d 결과\n추출 성공: %d회 / 실패: %d회\n획득 코인: +%d (고철 +%d)\n진열장 패시브: +%.1f 코인/초" % [
		int(summary.get("shift_number", 1)),
		int(summary.get("captures", 0)),
		int(summary.get("misses", 0)),
		int(summary.get("coins_earned", 0)),
		int(summary.get("scrap_earned", 0)),
		float(summary.get("passive_cps", 0.0)),
	]
	if float(summary.get("vacuum_coins", 0.0)) > 0.0:
		txt += "\n구티어 자동 수거 드론: +%d 코인" % int(summary["vacuum_coins"])
	_shift_summary_lbl.text = txt
	_shift_modal.visible = true


func _show_toast(msg: String, accent: Color) -> void:
	_toast_label.text = msg
	_toast_label.add_theme_color_override("font_color", accent)
	_toast_panel.visible = true
	_toast_timer = 2.6


func _refresh_hud() -> void:
	if _lbl_coins == null:
		return
	_lbl_coins.text = "코인 %d (+%.1f/s)" % [int(IncrementalState.coins), IncrementalState.get_passive_cps()]
	_lbl_scrap.text = "고철 %d" % IncrementalState.scrap
	_lbl_energy.text = "EN %d/%d (교대#%d)" % [IncrementalState.energy_left, IncrementalState.get_max_energy(), IncrementalState.shift_number]
	_lbl_capacity.text = "인양 %.2fkg" % IncrementalState.get_lift_capacity_kg()
	_lbl_trophies.text = "도감 %d/%d" % [IncrementalState.trophy_collection.size(), PrizeCatalog.PRIZES.size()]

	if IncrementalState.get_upgrade_level("auto_claw_ai") <= 0:
		_btn_auto.text = "오토 잠김"
	elif IncrementalState.auto_claw_enabled:
		_btn_auto.text = "오토 ON"
	else:
		_btn_auto.text = "수동 모드"

	for tid in _tier_buttons.keys():
		var b: Button = _tier_buttons[tid]
		var unlocked: bool = IncrementalState.is_tier_unlocked(int(tid))
		var active: bool = IncrementalState.current_tier == int(tid)
		if active:
			b.text = "[T%d]" % int(tid)
		elif unlocked:
			b.text = "T%d" % int(tid)
		else:
			b.text = "T%d*" % int(tid)
