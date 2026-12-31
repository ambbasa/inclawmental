class_name IncrementalHUD
extends CanvasLayer

## Inclawmental Dark-Arcade HUD & 6-Axis Upgrade Workshop Modal.
## Displays Coins (+CPS), Scrap, Shift Energy, Lift Capacity, Tier Selector, Auto-Claw Toggle,
## Toast Feed, Shift Summary Modal, and 18-Node Mechanical Upgrade Tree.

var _claw_stage: ClawStage
var _lbl_coins: Label
var _lbl_scrap: Label
var _lbl_energy: Label
var _lbl_capacity: Label
var _lbl_trophies: Label
var _btn_auto: Button
var _tier_buttons: Dictionary = {}

var _toast_label: Label
var _toast_timer: float = 0.0

var _upgrade_modal: PanelContainer
var _upgrade_list_box: VBoxContainer
var _selected_cat: String = "torque"

var _shift_modal: PanelContainer
var _shift_summary_lbl: Label


func bind_stage(stage: ClawStage) -> void:
	_claw_stage = stage


func _ready() -> void:
	layer = 10
	_build_top_bar()
	_build_bottom_bar()
	_build_toast()
	_build_upgrade_modal()
	_build_shift_summary_modal()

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
	_refresh_hud()


func _process(delta: float) -> void:
	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0:
			_toast_label.visible = false


func _build_top_bar() -> void:
	var bar := PanelContainer.new()
	bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	bar.offset_bottom = 62.0
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.08, 0.11, 0.90)
	sb.border_width_bottom = 2
	sb.border_color = Color("#22d3ee")
	sb.content_margin_left = 16
	sb.content_margin_right = 16
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	bar.add_theme_stylebox_override("panel", sb)
	add_child(bar)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 18)
	bar.add_child(hbox)

	var title := Label.new()
	title.text = "inCLAWmental"
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color("#67e8f9"))
	hbox.add_child(title)

	_lbl_coins = Label.new()
	_lbl_coins.add_theme_font_size_override("font_size", 16)
	_lbl_coins.add_theme_color_override("font_color", Color("#fde047"))
	hbox.add_child(_lbl_coins)

	_lbl_scrap = Label.new()
	_lbl_scrap.add_theme_font_size_override("font_size", 15)
	_lbl_scrap.add_theme_color_override("font_color", Color("#f59e0b"))
	hbox.add_child(_lbl_scrap)

	_lbl_energy = Label.new()
	_lbl_energy.add_theme_font_size_override("font_size", 16)
	_lbl_energy.add_theme_color_override("font_color", Color("#4ade80"))
	hbox.add_child(_lbl_energy)

	_lbl_capacity = Label.new()
	_lbl_capacity.add_theme_font_size_override("font_size", 15)
	_lbl_capacity.add_theme_color_override("font_color", Color("#e2e8f0"))
	hbox.add_child(_lbl_capacity)

	_lbl_trophies = Label.new()
	_lbl_trophies.add_theme_font_size_override("font_size", 15)
	_lbl_trophies.add_theme_color_override("font_color", Color("#c084fc"))
	hbox.add_child(_lbl_trophies)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_child(spacer)

	# Cabinet Tier Switcher Buttons (T1 / T2 / T3)
	for tid in [1, 2, 3]:
		var btn := Button.new()
		btn.text = "T%d" % tid
		btn.pressed.connect(func():
			if IncrementalState.unlock_or_select_tier(tid):
				var tname: String = String(CabinetTierData.get_tier(tid)["name"])
				_show_toast("캐비닛 전환: %s" % tname, Color("#67e8f9"))
			else:
				var td: Dictionary = CabinetTierData.get_tier(tid)
				_show_toast("해금 필요: %d 코인, 고철 %d" % [int(td["unlock_coins"]), int(td["unlock_scrap"])], Color("#f87171"))
		)
		hbox.add_child(btn)
		_tier_buttons[tid] = btn

	_btn_auto = Button.new()
	_btn_auto.text = "오토 잠김"
	_btn_auto.pressed.connect(func():
		if IncrementalState.get_upgrade_level("auto_claw_ai") <= 0:
			_show_toast("개조 [6. 자동·진열장 → 오토 크레인 AI]를 먼저 해금하세요", Color("#f59e0b"))
			return
		IncrementalState.set_auto_claw_enabled(not IncrementalState.auto_claw_enabled)
	)
	hbox.add_child(_btn_auto)

	var btn_upg := Button.new()
	btn_upg.text = "개조 [U]"
	btn_upg.pressed.connect(toggle_upgrade_modal)
	hbox.add_child(btn_upg)


func _build_bottom_bar() -> void:
	var hbox := HBoxContainer.new()
	hbox.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	hbox.offset_top = -64.0
	hbox.offset_bottom = -14.0
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	hbox.add_theme_constant_override("separation", 14)
	add_child(hbox)

	var btn_drop := Button.new()
	btn_drop.text = "▼ 집게 내리기 [SPACE]"
	btn_drop.custom_minimum_size = Vector2(220, 44)
	btn_drop.pressed.connect(func():
		if _claw_stage != null:
			_claw_stage.trigger_drop(false)
	)
	hbox.add_child(btn_drop)

	var btn_nudge := Button.new()
	btn_nudge.text = "툭 치기 [E]"
	btn_nudge.custom_minimum_size = Vector2(130, 44)
	btn_nudge.pressed.connect(func():
		if _claw_stage != null:
			if IncrementalState.auto_claw_enabled:
				IncrementalState.set_auto_claw_enabled(false)
			_claw_stage.trigger_nudge_tap()
	)
	hbox.add_child(btn_nudge)

	var btn_shake := Button.new()
	btn_shake.text = "흔들기 [R]"
	btn_shake.custom_minimum_size = Vector2(120, 44)
	btn_shake.pressed.connect(func():
		if _claw_stage != null:
			_claw_stage.trigger_shake()
	)
	hbox.add_child(btn_shake)

	var btn_reroll := Button.new()
	btn_reroll.text = "통 재배치"
	btn_reroll.custom_minimum_size = Vector2(110, 44)
	btn_reroll.pressed.connect(func():
		EventBus.claw_reroll_requested.emit()
	)
	hbox.add_child(btn_reroll)


func _build_toast() -> void:
	_toast_label = Label.new()
	_toast_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_toast_label.offset_top = 74.0
	_toast_label.offset_left = -320.0
	_toast_label.offset_right = 320.0
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_label.add_theme_font_size_override("font_size", 17)
	_toast_label.visible = false
	add_child(_toast_label)


func _build_upgrade_modal() -> void:
	_upgrade_modal = PanelContainer.new()
	_upgrade_modal.set_anchors_preset(Control.PRESET_CENTER)
	_upgrade_modal.offset_left = -410.0
	_upgrade_modal.offset_right = 410.0
	_upgrade_modal.offset_top = -255.0
	_upgrade_modal.offset_bottom = 255.0
	_upgrade_modal.visible = false
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.08, 0.11, 0.96)
	sb.border_width_left = 2
	sb.border_width_right = 2
	sb.border_width_top = 2
	sb.border_width_bottom = 2
	sb.border_color = Color("#22d3ee")
	sb.content_margin_left = 20
	sb.content_margin_right = 20
	sb.content_margin_top = 16
	sb.content_margin_bottom = 16
	_upgrade_modal.add_theme_stylebox_override("panel", sb)
	add_child(_upgrade_modal)

	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 12)
	_upgrade_modal.add_child(root_v)

	var header := HBoxContainer.new()
	root_v.add_child(header)
	var h_lbl := Label.new()
	h_lbl.text = "기계 개조 공방 (6대 부위 · 21노드)"
	h_lbl.add_theme_font_size_override("font_size", 20)
	h_lbl.add_theme_color_override("font_color", Color("#67e8f9"))
	h_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(h_lbl)
	var close_btn := Button.new()
	close_btn.text = "닫기 [U]"
	close_btn.pressed.connect(toggle_upgrade_modal)
	header.add_child(close_btn)

	# 6 Category Tabs
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 6)
	root_v.add_child(tabs)
	for cat in UpgradeTreeData.CATEGORIES:
		var cid: String = String(cat["id"])
		var tb := Button.new()
		tb.text = String(cat["label"])
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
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
	_shift_modal.offset_left = -260.0
	_shift_modal.offset_right = 260.0
	_shift_modal.offset_top = -170.0
	_shift_modal.offset_bottom = 170.0
	_shift_modal.visible = false
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.07, 0.09, 0.13, 0.97)
	sb.border_width_left = 2
	sb.border_width_right = 2
	sb.border_width_top = 2
	sb.border_width_bottom = 2
	sb.border_color = Color("#f59e0b")
	sb.content_margin_left = 24
	sb.content_margin_right = 24
	sb.content_margin_top = 20
	sb.content_margin_bottom = 20
	_shift_modal.add_theme_stylebox_override("panel", sb)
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
	_shift_summary_lbl.add_theme_font_size_override("font_size", 15)
	_shift_summary_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(_shift_summary_lbl)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 12)
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(btn_row)

	var btn_open_upg := Button.new()
	btn_open_upg.text = "기계 개조하기"
	btn_open_upg.custom_minimum_size = Vector2(150, 42)
	btn_open_upg.pressed.connect(func():
		_shift_modal.visible = false
		IncrementalState.is_shift_summary_open = false
		toggle_upgrade_modal()
	)
	btn_row.add_child(btn_open_upg)

	var btn_next := Button.new()
	btn_next.text = "다음 교대 시작 ▶"
	btn_next.custom_minimum_size = Vector2(160, 42)
	btn_next.pressed.connect(func():
		_shift_modal.visible = false
		IncrementalState.start_new_shift(true)
	)
	btn_row.add_child(btn_next)


func toggle_upgrade_modal() -> void:
	_upgrade_modal.visible = not _upgrade_modal.visible
	IncrementalState.is_upgrade_modal_open = _upgrade_modal.visible
	if _upgrade_modal.visible:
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
		row.add_theme_constant_override("separation", 12)
		_upgrade_list_box.add_child(row)

		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(info)

		var name_lbl := Label.new()
		name_lbl.text = "%s  [Lv %d / %d]" % [String(u["name"]), lv, max_lv]
		name_lbl.add_theme_font_size_override("font_size", 16)
		name_lbl.add_theme_color_override("font_color", Color("#f4f6f9") if prereq_ok else Color("#64748b"))
		info.add_child(name_lbl)

		var desc_lbl := Label.new()
		desc_lbl.text = String(u["desc"])
		desc_lbl.add_theme_font_size_override("font_size", 13)
		desc_lbl.add_theme_color_override("font_color", Color("#9ba5b4"))
		info.add_child(desc_lbl)

		var buy_btn := Button.new()
		buy_btn.custom_minimum_size = Vector2(180, 44)
		if lv >= max_lv:
			buy_btn.text = "MAX 완료"
			buy_btn.disabled = true
		elif not prereq_ok:
			var req_def: Dictionary = UpgradeTreeData.get_upgrade_def(String(u["prereq"]))
			buy_btn.text = "선행: %s" % String(req_def.get("name", ""))
			buy_btn.disabled = true
		else:
			var c_txt: String = "%d 코인" % int(cost["coins"])
			if int(cost["scrap"]) > 0:
				c_txt += " + 고철 %d" % int(cost["scrap"])
			buy_btn.text = c_txt
			buy_btn.disabled = not can_buy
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
	_toast_label.visible = true
	_toast_timer = 2.6


func _refresh_hud() -> void:
	if _lbl_coins == null:
		return
	_lbl_coins.text = "코인 %d (+%.1f/s)" % [int(IncrementalState.coins), IncrementalState.get_passive_cps()]
	_lbl_scrap.text = "고철 %d" % IncrementalState.scrap
	_lbl_energy.text = "⚡ %d/%d (교대 #%d)" % [IncrementalState.energy_left, IncrementalState.get_max_energy(), IncrementalState.shift_number]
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
			b.text = "🔒T%d" % int(tid)
