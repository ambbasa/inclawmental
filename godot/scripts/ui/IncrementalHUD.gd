class_name IncrementalHUD
extends CanvasLayer

## Inclawmental Phase 3 Responsive Arcade HUD (Desktop Landscape + Mobile Portrait).
## Warm Dark-Walnut & Antique-Brass styling matching Clawmancer, zero broken emojis,
## Touch Virtual D-Pad, Floating Score/Avalanche Popups, Live Avalanche Meter,
## Node-Linked Upgrade Workshop, and Prestige (Arcade Expansion) Permanent Upgrades.

signal side_view_requested()
signal camera_preset_requested(preset: String)

var _claw_stage: ClawStage
var _top_bar: PanelContainer
var _top_outer: VBoxContainer
var _top_row1: HBoxContainer
var _top_row2: HBoxContainer
var _title_lbl: Label
var _lbl_coins: Label
var _lbl_scrap: Label
var _lbl_tokens: Label
var _lbl_energy: Label
var _lbl_capacity: Label
var _lbl_trophies: Label
var _lbl_synergy: Label
var _lbl_evolutions: Label
var _lbl_combo: Label
var _lbl_pity: Label
var _btn_synergy_skip: Button
var _btn_auto: Button
var _btn_prestige: Button
var _btn_view: Button
var _btn_cfg: Button
var _btn_upg: Button
var _btn_codex: Button
var _top_menu_box: HBoxContainer
var _menu_codex_col: VBoxContainer
var _menu_upg_col: VBoxContainer
var _menu_cfg_col: VBoxContainer
var _menu_codex_lbl: Label
var _menu_upg_lbl: Label
var _menu_cfg_lbl: Label
var _fever_row: HBoxContainer
var _success_badge_panel: PanelContainer
var _cam_angle_bar: HBoxContainer
var _cam_angle_btns: Dictionary = {}
var _active_cam_preset: String = "front"
var _prestige_icons: Dictionary = {}
var _evo_icons: Dictionary = {}
var _codex_icons: Dictionary = {}
var _success_pct_lbl: Label
var _success_sub_lbl: Label
var _familiar_rect: TextureRect
var _pc_left_plate: PanelContainer
var _pc_right_plate: PanelContainer
var _lbl_nudge_sub: Label
var _lbl_shake_sub: Label
var _icon_coin: Texture2D
var _icon_energy: Texture2D
var _icon_codex: Texture2D
var _icon_upgrade: Texture2D
var _icon_settings: Texture2D
var _icon_tap: Texture2D
var _icon_shake: Texture2D
var _icon_prestige: Texture2D
var _icon_double_up: Texture2D
var _icon_offline: Texture2D
var _icon_trophy: Texture2D
var _icon_sound: Texture2D
var _icon_buy_all: Texture2D
var _cat_icons: Dictionary = {}
var _tex_modal_frame: Texture2D
var _tex_console_deck: Texture2D
var _tex_success_ring: Texture2D
var _tex_drop_housing: Texture2D
var _tex_drop_ruby: Texture2D
var _tex_drop_sapphire: Texture2D
var _tex_drop_gold: Texture2D
var _tex_gold_medal: Texture2D
var _tex_resource_ribbon: Texture2D
var _tex_mana_frame: Texture2D
var _resource_ribbon_panel: PanelContainer
var _resource_ribbon_hbox: HBoxContainer
var _mana_frame_panel: PanelContainer
var _drop_housing_rect: TextureRect
var _mana_shader_rect: ColorRect
var _mana_shader_mat: ShaderMaterial
var _familiar_shadow_rect: ColorRect
var _pc_familiar_shelf: PanelContainer
var _familiar_bob_t: float = 0.0
var _familiar_base_top: float = -232.0
var _familiar_base_bottom: float = -114.0
var _modal_dimmer: ColorRect
var _btn_ti_close: Button
var _stat_coins_box: HBoxContainer
var _stat_energy_box: HBoxContainer
var _stat_trophies_box: HBoxContainer
var _icon_coins_rect: TextureRect
var _icon_energy_rect: TextureRect
var _icon_trophies_rect: TextureRect
var _top_p_stats: VBoxContainer
var _top_p_line1: HBoxContainer
var _top_p_line2: HBoxContainer
var _top_row1_spacer: Control
var _top_row2_spacer: Control
var _btn_upg_close: Button
var _btn_settings_close: Button
var _tier_buttons: Dictionary = {}

var _bottom_root: Control
var _console_apron: PanelContainer
var _dpad_panel: Control
var _joystick: ArcadeVirtualJoystick
var _action_box: Control
var _btn_drop: Button
var _btn_nudge: Button
var _btn_shake: Button
var _btn_reroll: Button
var _drop_btn_mode: String = ""
var _is_compact_controls: bool = false
var _virtual_move := Vector2.ZERO
var _dpad_flags := {"up": false, "down": false, "left": false, "right": false}

var _toast_panel: PanelContainer
var _toast_label: Label
var _toast_timer: float = 0.0
var _evo_banner_panel: PanelContainer
var _evo_banner_kicker: Label
var _evo_banner_title: Label
var _evo_banner_desc: Label
var _evo_banner_timer: float = 0.0
var _evo_banner_duration: float = 2.75
var _ms_toast_panel: PanelContainer
var _ms_toast_kicker: Label
var _ms_toast_title: Label
var _ms_toast_desc: Label
var _ms_toast_reward: Label
var _ms_toast_timer: float = 0.0
var _ms_toast_duration: float = 3.4
var _ms_queue: Array[Dictionary] = []
var _trophy_inspect_panel: PanelContainer
var _ti_title: Label
var _ti_badges: Label
var _ti_body: Label
var _ti_set_lbl: Label
var _trophy_tooltip_panel: PanelContainer
var _trophy_tooltip_lbl: Label
var _onboarding_panel: PanelContainer
var _onboarding_lbl: Label
var _onboarding_dismissed: bool = true
var _settings_modal: PanelContainer
var _btn_set_mute: Button
var _lbl_set_bgm: Label
var _lbl_set_sfx: Label
var _btn_set_flash: Button
var _btn_set_reset: Button
var _lbl_qa_stats: Label
var _le_save_code: LineEdit
var _lbl_set_stats: Label
var _reset_confirm_armed: bool = false

# Phase 3: Live Avalanche Combo Meter & Floating Popups
var _avalanche_panel: PanelContainer
var _avalanche_lbl: Label
var _avalanche_bar: ProgressBar
var _brake_gauge_panel: PanelContainer
var _brake_gauge_lbl: Label
var _brake_gauge_bar: ProgressBar
var _brake_gauge_fill_sb: StyleBoxFlat
var _fever_lbl: Label
var _fever_bar: ProgressBar
var _fever_fill_sb: StyleBoxFlat
var _popup_layer: Control
var _floating_popups: Array[Dictionary] = []

var _upgrade_modal: PanelContainer
var _upgrade_title_lbl: Label
var _upgrade_tabs_grid: GridContainer
var _upgrade_list_box: VBoxContainer
var _cat_buttons: Dictionary = {}
var _btn_prestige_tab: Button
var _btn_collection_tab: Button
var _btn_buy_all_upg: Button
var _cat_base_labels: Dictionary = {}
var _btn_tree_tab: Button
var _upgrade_res_lbl: Label
var _upgrade_scroll: ScrollContainer
var _tree_split: BoxContainer
var _tree_canvas: ArcaneUpgradeTreeCanvas
var _tree_inspector_panel: PanelContainer
var _insp_body_box: BoxContainer
var _insp_icon: TextureRect
var _insp_title_lbl: Label
var _insp_prereq_lbl: Label
var _insp_desc_lbl: Label
var _insp_cost_lbl: Label
var _insp_buy_btn: Button
var _btn_fog_toggle: Button
var _insp_summary_box: PanelContainer
var _insp_summary_lbl: Label
var _selected_cat: String = "tree"

var _shift_modal: PanelContainer
var _shift_title_lbl: Label
var _shift_summary_lbl: Label
var _btn_double_or_nothing: Button
var _btn_next_shift: Button
var _synergy_header_lbl: Label
var _synergy_card_row: GridContainer
var _synergy_card_buttons: Dictionary = {}
var _btn_open_upg_shift: Button
var _double_banner: PanelContainer
var _double_banner_lbl: Label
var _double_banner_sb: StyleBoxFlat
var _offline_modal: PanelContainer
var _offline_body_lbl: Label
var _offline_claim_btn: Button


func bind_stage(stage: ClawStage) -> void:
	_claw_stage = stage


func get_virtual_move() -> Vector2:
	return _virtual_move


func _is_portrait_ui() -> bool:
	var vp: Vector2 = get_viewport().get_visible_rect().size
	return vp.y > vp.x and vp.x > 0.0


func _ready() -> void:
	layer = 10
	_build_top_bar()
	_build_wizard_overlays()
	_build_avalanche_meter()
	_build_popup_layer()
	_build_bottom_controls()
	_build_toast()
	_build_modal_dimmer()
	_build_double_banner()
	_build_upgrade_modal()
	_build_shift_summary_modal()
	_build_offline_modal()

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
	EventBus.prestige_upgrade_purchased.connect(func(_id: String, _lv: int):
		_refresh_hud()
		if _upgrade_modal.visible:
			_rebuild_upgrade_list()
	)
	EventBus.prestige_completed.connect(func(p_count: int, tokens: int):
		_refresh_hud()
		if _upgrade_modal.visible:
			_rebuild_upgrade_list()
		_show_toast("★ 점포 확장 #%d 완료! 황금 토큰 +%d 획득!" % [p_count, tokens], Color("#fde047"))
		_spawn_floating_popup("★ 점포 확장 #%d! 토큰 +%d" % [p_count, tokens], Color("#fde047"), 26)
	)
	EventBus.claw_overload_triggered.connect(func(cm: float, cap: float, _pos: Vector3):
		_spawn_floating_popup("인양력 부족! %.2fkg > %.2fkg" % [cm, cap], Color("#fb923c"), 20)
	)
	EventBus.fever_state_changed.connect(func(active: bool, _t: float, _g: float):
		if active:
			_spawn_floating_popup("★ 마나 폭주! 10초 무제한 인양!", Color("#fcd34d"), 28)
	)
	EventBus.prize_captured.connect(_on_prize_captured)
	EventBus.toast_requested.connect(_show_toast)
	EventBus.evolution_unlocked.connect(_show_evolution_banner)
	EventBus.milestone_unlocked.connect(_on_milestone_unlocked)
	EventBus.trophy_inspected.connect(_show_trophy_inspect)
	EventBus.trophy_hovered.connect(_on_trophy_hovered)
	EventBus.shift_summary_requested.connect(_show_shift_summary)
	EventBus.offline_earnings_ready.connect(_show_offline_modal)
	_apply_responsive_layout()
	_refresh_hud()
	if not IncrementalState.pending_offline_report.is_empty():
		_show_offline_modal(IncrementalState.pending_offline_report)


func _process(delta: float) -> void:
	var real_dt: float = minf(delta / maxf(Engine.time_scale, 0.0001), 0.05)
	if _toast_timer > 0.0:
		_toast_timer -= real_dt
		if _toast_timer <= 0.0:
			_toast_panel.visible = false
	if _evo_banner_timer > 0.0 and _evo_banner_panel != null:
		_evo_banner_timer = maxf(0.0, _evo_banner_timer - real_dt)
		var elapsed: float = _evo_banner_duration - _evo_banner_timer
		var alpha: float = 1.0
		if elapsed < 0.18:
			alpha = clampf(elapsed / 0.18, 0.0, 1.0)
		elif _evo_banner_timer < 0.45:
			alpha = clampf(_evo_banner_timer / 0.45, 0.0, 1.0)
		_evo_banner_panel.modulate.a = alpha
		if _evo_banner_timer <= 0.0:
			_evo_banner_panel.visible = false

	_step_milestone_toast(real_dt)
	if _familiar_rect != null and _familiar_rect.visible:
		_familiar_bob_t += real_dt
		var dy: float = sin(_familiar_bob_t * 2.2) * 2.4
		_familiar_rect.offset_top = _familiar_base_top + dy
		_familiar_rect.offset_bottom = _familiar_base_bottom + dy
	_update_drop_button_state()
	_update_brake_timing_gauge()
	_update_onboarding_hint()

	# Update Mana Surge (마나 폭주) Gauge Bar — Luminous Energy Shader + Gold/Cyan accents
	if _fever_bar != null and _fever_lbl != null:
		if IncrementalState.fever_active:
			var rem: float = IncrementalState.fever_timer
			var ratio: float = clampf(rem / IncrementalState.FEVER_DURATION, 0.0, 1.0)
			_fever_bar.value = ratio * 100.0
			_fever_lbl.text = "마나 폭주 %.1f초" % rem
			_fever_lbl.add_theme_color_override("font_color", Color("#fef08a"))
			if _fever_fill_sb != null:
				_fever_fill_sb.bg_color = Color("#f59e0b")
			if _mana_shader_mat != null:
				_mana_shader_mat.set_shader_parameter("fill_ratio", ratio)
				_mana_shader_mat.set_shader_parameter("surge_active", 1.0)
		else:
			_fever_bar.value = IncrementalState.fever_gauge
			if _mana_shader_mat != null:
				_mana_shader_mat.set_shader_parameter("fill_ratio", clampf(IncrementalState.fever_gauge / 100.0, 0.0, 1.0))
				_mana_shader_mat.set_shader_parameter("surge_active", 0.0)
			_fever_lbl.text = "마나 폭주 %d%%" % int(IncrementalState.fever_gauge)
			_fever_lbl.add_theme_color_override("font_color", Color("#fcd34d") if IncrementalState.fever_gauge >= 70.0 else Color("#7dd3fc"))
			if _fever_fill_sb != null:
				_fever_fill_sb.bg_color = Color("#eab308") if IncrementalState.fever_gauge >= 50.0 else Color("#38bdf8")

	# Live Expected Success Badge (43% 성공)
	if _success_pct_lbl != null:
		var est_p: int = IncrementalState.get_double_or_nothing_est_success_pct()
		_success_pct_lbl.text = "%d%%" % est_p

	# Update Step 4 Double-or-Nothing Pulsing Banner
	if _double_banner != null and _double_banner_lbl != null:
		if IncrementalState.double_or_nothing_active:
			_double_banner.visible = true
			var pulse_don: bool = (int(Time.get_ticks_msec() / 220) % 2 == 0)
			var st: int = int(IncrementalState.double_or_nothing_stake)
			var ls: int = int(IncrementalState.get_double_or_nothing_loss_preview())
			_double_banner_lbl.text = "★ 더블 업 도전 — 마지막 1회! 성공 +%d / 실패 -%d 금화" % [st, ls]
			_double_banner_lbl.add_theme_color_override("font_color", Color("#fef08a") if pulse_don else Color("#fca5a5"))
			if _double_banner_sb != null:
				_double_banner_sb.border_color = Color("#fde047") if pulse_don else Color("#ef4444")
		else:
			_double_banner.visible = false

	# Update Live Avalanche Combo Meter
	if _avalanche_panel != null:
		if IncrementalState.avalanche_count >= 1 and IncrementalState.avalanche_timer > 0.0:
			_avalanche_panel.visible = true
			if IncrementalState.avalanche_count >= 2:
				var mult: float = IncrementalState.get_avalanche_mult(IncrementalState.avalanche_count)
				_avalanche_lbl.text = "★ 연쇄 낙하 x%.1f (%d연쇄!)" % [mult, IncrementalState.avalanche_count]
				_avalanche_lbl.add_theme_color_override("font_color", Color("#fbcfe8"))
			else:
				_avalanche_lbl.text = "연쇄 대기 (%.1fs) — 1개 더 낙하 시 x1.25!" % IncrementalState.avalanche_timer
				_avalanche_lbl.add_theme_color_override("font_color", Color("#fde68a"))
			var av_win: float = maxf(0.5, IncrementalState.get_avalanche_window())
			_avalanche_bar.value = clampf(IncrementalState.avalanche_timer / av_win, 0.0, 1.0) * 100.0
		else:
			_avalanche_panel.visible = false

	# Animate Floating Score Popups
	for i in range(_floating_popups.size() - 1, -1, -1):
		var item: Dictionary = _floating_popups[i]
		var lbl: Label = item["lbl"]
		if not is_instance_valid(lbl):
			_floating_popups.remove_at(i)
			continue
		var age: float = float(item["age"]) + delta
		var dur: float = float(item["dur"])
		item["age"] = age
		if age >= dur:
			lbl.queue_free()
			_floating_popups.remove_at(i)
			continue
		var t: float = age / dur
		lbl.position.y -= delta * (56.0 * (1.0 - t * 0.45))
		var alpha: float = 1.0 if t < 0.60 else clampf(1.0 - (t - 0.60) / 0.40, 0.0, 1.0)
		lbl.modulate.a = alpha


func _make_brass_panel(bg: Color = Color(0.08, 0.06, 0.045, 0.94), border: Color = Color("#d4a44a"), radius: int = 8) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_width_left = 2
	sb.border_width_right = 2
	sb.border_width_top = 2
	sb.border_width_bottom = 3
	sb.border_color = border
	sb.corner_radius_top_left = radius
	sb.corner_radius_top_right = radius
	sb.corner_radius_bottom_left = radius
	sb.corner_radius_bottom_right = radius
	sb.shadow_color = Color(0.02, 0.01, 0.005, 0.52)
	sb.shadow_size = 6
	sb.shadow_offset = Vector2(0, 3)
	sb.anti_aliasing = true
	sb.anti_aliasing_size = 1.0
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	return sb


func _style_arcade_btn(btn: Button, bg: Color = Color("#241b14"), border: Color = Color("#d4a44a"), font_col: Color = Color("#fef3c7"), font_sz: int = 16) -> void:
	btn.add_theme_font_size_override("font_size", font_sz)
	btn.add_theme_color_override("font_color", font_col)
	btn.add_theme_color_override("font_hover_color", Color("#ffffff"))
	btn.add_theme_color_override("font_pressed_color", Color("#fde047"))
	var normal_sb := _make_brass_panel(bg, border, 8)
	normal_sb.border_width_bottom = 4
	var hover_sb := _make_brass_panel(bg.lightened(0.14), border.lightened(0.20), 8)
	hover_sb.border_width_bottom = 4
	var pressed_sb := _make_brass_panel(bg.darkened(0.18), Color("#fde047"), 8)
	pressed_sb.border_width_top = 3
	pressed_sb.border_width_bottom = 2
	pressed_sb.shadow_size = 2
	pressed_sb.shadow_offset = Vector2(0, 1)
	var focus_sb := _make_brass_panel(bg.lightened(0.10), Color("#38bdf8"), 8)
	focus_sb.set_border_width_all(3)
	focus_sb.border_width_bottom = 4
	btn.add_theme_stylebox_override("normal", normal_sb)
	btn.add_theme_stylebox_override("hover", hover_sb)
	btn.add_theme_stylebox_override("pressed", pressed_sb)
	btn.add_theme_stylebox_override("focus", focus_sb)


func _style_circle_arcade_btn(btn: Button, bg: Color, border: Color, font_col: Color, font_sz: int, rim_w: int = 3, glow_col: Color = Color(0, 0, 0, 0)) -> void:
	btn.add_theme_font_size_override("font_size", font_sz)
	btn.add_theme_color_override("font_color", font_col)
	btn.add_theme_color_override("font_hover_color", Color("#ffffff"))
	btn.add_theme_color_override("font_pressed_color", Color("#fef08a"))
	btn.add_theme_color_override("font_outline_color", Color(0.05, 0.02, 0.01, 0.92))
	btn.add_theme_constant_override("outline_size", 3)
	var has_glow: bool = glow_col.a > 0.01
	var make_sb := func(fill: Color, bd: Color, b_bot: int, sh_sz: int, sh_y: float) -> StyleBoxFlat:
		var sb := StyleBoxFlat.new()
		sb.bg_color = fill
		sb.border_color = bd
		sb.border_width_left = rim_w
		sb.border_width_right = rim_w
		sb.border_width_top = rim_w
		sb.border_width_bottom = b_bot
		sb.set_corner_radius_all(999)
		if has_glow:
			sb.shadow_color = glow_col
			sb.shadow_size = 18
			sb.shadow_offset = Vector2(0, 0)
		else:
			sb.shadow_color = Color(0.01, 0.005, 0.0, 0.50)
			sb.shadow_size = sh_sz
			sb.shadow_offset = Vector2(0, sh_y)
		sb.anti_aliasing = true
		sb.anti_aliasing_size = 1.5
		sb.content_margin_left = 4
		sb.content_margin_right = 4
		sb.content_margin_top = 4
		sb.content_margin_bottom = 4
		return sb
	var normal_sb: StyleBoxFlat = make_sb.call(bg, border, rim_w + 2, 4, 2.0)
	var hover_sb: StyleBoxFlat = make_sb.call(bg.lightened(0.14), border.lightened(0.18), rim_w + 2, 5, 2.0)
	var pressed_sb: StyleBoxFlat = make_sb.call(bg.darkened(0.16), Color("#fcd34d"), rim_w, 2, 1.0)
	var focus_sb: StyleBoxFlat = make_sb.call(bg.lightened(0.10), Color("#38bdf8"), rim_w + 2, 6, 0.0)
	btn.add_theme_stylebox_override("normal", normal_sb)
	btn.add_theme_stylebox_override("hover", hover_sb)
	btn.add_theme_stylebox_override("pressed", pressed_sb)
	btn.add_theme_stylebox_override("focus", focus_sb)


func _style_pill_arcade_btn(btn: Button, bg: Color, border: Color, font_col: Color, font_sz: int) -> void:
	btn.add_theme_font_size_override("font_size", font_sz)
	btn.add_theme_color_override("font_color", font_col)
	btn.add_theme_color_override("font_hover_color", Color("#ffffff"))
	btn.add_theme_color_override("font_pressed_color", Color("#fde047"))
	var normal_sb := _make_brass_panel(bg, border, 24)
	normal_sb.border_width_bottom = 3
	normal_sb.content_margin_left = 10
	normal_sb.content_margin_right = 10
	normal_sb.content_margin_top = 4
	normal_sb.content_margin_bottom = 4
	var hover_sb := _make_brass_panel(bg.lightened(0.14), border.lightened(0.18), 24)
	hover_sb.border_width_bottom = 3
	hover_sb.content_margin_left = 10
	hover_sb.content_margin_right = 10
	var pressed_sb := _make_brass_panel(bg.darkened(0.16), Color("#fde047"), 24)
	pressed_sb.border_width_top = 3
	pressed_sb.border_width_bottom = 2
	var focus_sb := _make_brass_panel(bg.lightened(0.10), Color("#38bdf8"), 24)
	focus_sb.set_border_width_all(3)
	focus_sb.content_margin_left = 10
	focus_sb.content_margin_right = 10
	btn.add_theme_stylebox_override("normal", normal_sb)
	btn.add_theme_stylebox_override("hover", hover_sb)
	btn.add_theme_stylebox_override("pressed", pressed_sb)
	btn.add_theme_stylebox_override("focus", focus_sb)


func _load_fantasy_icons() -> void:
	_icon_coin = load("res://assets/ui/fantasy/icons/icon_coin.png") as Texture2D
	_icon_energy = load("res://assets/ui/fantasy/icons/icon_energy.png") as Texture2D
	_icon_codex = load("res://assets/ui/fantasy/icons/icon_codex.png") as Texture2D
	_icon_upgrade = load("res://assets/ui/fantasy/icons/icon_upgrade.png") as Texture2D
	_icon_settings = load("res://assets/ui/fantasy/icons/icon_settings.png") as Texture2D
	_icon_tap = load("res://assets/ui/fantasy/icons/icon_tap.png") as Texture2D
	_icon_shake = load("res://assets/ui/fantasy/icons/icon_shake.png") as Texture2D
	_icon_prestige = load("res://assets/ui/fantasy/icons/icon_prestige.png") as Texture2D
	_icon_double_up = load("res://assets/ui/fantasy/icons/icon_double_up.png") as Texture2D
	_icon_offline = load("res://assets/ui/fantasy/icons/icon_offline.png") as Texture2D
	_icon_trophy = load("res://assets/ui/fantasy/icons/icon_trophy.png") as Texture2D
	_icon_sound = load("res://assets/ui/fantasy/icons/icon_sound.png") as Texture2D
	_icon_buy_all = load("res://assets/ui/fantasy/icons/icon_buy_all.png") as Texture2D
	_cat_icons = {
		"torque": load("res://assets/ui/fantasy/icons/icon_cat_torque.png") as Texture2D,
		"prongs": load("res://assets/ui/fantasy/icons/icon_cat_prongs.png") as Texture2D,
		"special": load("res://assets/ui/fantasy/icons/icon_cat_special.png") as Texture2D,
		"mobility": load("res://assets/ui/fantasy/icons/icon_cat_mobility.png") as Texture2D,
		"chute": load("res://assets/ui/fantasy/icons/icon_cat_chute.png") as Texture2D,
		"auto": load("res://assets/ui/fantasy/icons/icon_cat_auto.png") as Texture2D,
	}
	_tex_modal_frame = load("res://assets/ui/fantasy/panels/panel_modal_frame.png") as Texture2D
	_tex_console_deck = load("res://assets/ui/fantasy/panels/console_deck_bar.png") as Texture2D
	_tex_success_ring = load("res://assets/ui/fantasy/panels/badge_success_ring.png") as Texture2D
	for pid_p in ["prestige_golden_payout", "prestige_titan_winch", "prestige_shockwave_nudge", "prestige_omni_magnet", "prestige_lucky_prism"]:
		var pp := "res://assets/ui/fantasy/icons/icon_%s.png" % pid_p
		if ResourceLoader.exists(pp):
			_prestige_icons[pid_p] = load(pp) as Texture2D
	var evo_map := {
		"tesla_arc_claw": "res://assets/ui/fantasy/icons/icon_evo_tesla.png",
		"seismic_crusher_claw": "res://assets/ui/fantasy/icons/icon_evo_seismic.png",
		"midas_alchemy_claw": "res://assets/ui/fantasy/icons/icon_evo_midas.png",
	}
	for ek in evo_map.keys():
		if ResourceLoader.exists(String(evo_map[ek])):
			_evo_icons[ek] = load(String(evo_map[ek])) as Texture2D
	for prize_id in PrizeCatalog.PRIZES.keys():
		var cp := "res://assets/ui/fantasy/codex/%s.png" % String(prize_id)
		if ResourceLoader.exists(cp):
			_codex_icons[String(prize_id)] = load(cp) as Texture2D
	_tex_drop_housing = load("res://assets/ui/fantasy/panels/btn_drop_housing.png") as Texture2D
	_tex_drop_ruby = load("res://assets/ui/fantasy/panels/btn_drop_ruby.png") as Texture2D
	_tex_drop_sapphire = load("res://assets/ui/fantasy/panels/btn_drop_sapphire.png") as Texture2D
	_tex_drop_gold = load("res://assets/ui/fantasy/panels/btn_drop_gold.png") as Texture2D
	_tex_gold_medal = load("res://assets/ui/fantasy/panels/btn_gold_medal.png") as Texture2D
	_tex_resource_ribbon = load("res://assets/ui/fantasy/panels/hud_resource_ribbon.png") as Texture2D
	_tex_mana_frame = load("res://assets/ui/fantasy/panels/hud_mana_frame.png") as Texture2D


func _style_textured_circle_btn(btn: Button, tex: Texture2D, font_col: Color, font_sz: int, pad: int = 0, tint: Color = Color(1, 1, 1, 1)) -> void:
	if btn == null:
		return
	if tex == null:
		_style_circle_arcade_btn(btn, Color("#8a6424"), Color("#fcd34d"), font_col, font_sz, 3)
		return
	var make_sb := func(mod: Color, shift_y: float = 0.0) -> StyleBoxTexture:
		var sb := StyleBoxTexture.new()
		sb.texture = tex
		sb.modulate_color = mod
		sb.content_margin_left = pad
		sb.content_margin_right = pad
		sb.content_margin_top = pad + shift_y
		sb.content_margin_bottom = maxf(0.0, pad - shift_y)
		return sb
	btn.add_theme_stylebox_override("normal", make_sb.call(tint, 0.0))
	btn.add_theme_stylebox_override("hover", make_sb.call(tint.lightened(0.10), 0.0))
	btn.add_theme_stylebox_override("pressed", make_sb.call(tint.darkened(0.16), 2.0))
	btn.add_theme_stylebox_override("focus", make_sb.call(tint.lightened(0.08), 0.0))
	btn.add_theme_stylebox_override("disabled", make_sb.call(Color(tint.r * 0.55, tint.g * 0.55, tint.b * 0.55, 0.72), 0.0))
	btn.add_theme_color_override("font_color", font_col)
	btn.add_theme_color_override("font_hover_color", Color("#ffffff"))
	btn.add_theme_color_override("font_pressed_color", Color("#fef3c7"))
	btn.add_theme_color_override("font_focus_color", font_col)
	btn.add_theme_color_override("font_outline_color", Color(0.08, 0.03, 0.01, 0.94))
	btn.add_theme_constant_override("outline_size", 4)
	btn.add_theme_font_size_override("font_size", font_sz)


func _make_fantasy_modal_panel(pad_x: float = 48.0, pad_y: float = 44.0) -> StyleBox:
	if _tex_modal_frame != null:
		var sb := StyleBoxTexture.new()
		sb.texture = _tex_modal_frame
		sb.texture_margin_left = 72.0
		sb.texture_margin_right = 72.0
		sb.texture_margin_top = 72.0
		sb.texture_margin_bottom = 72.0
		sb.content_margin_left = pad_x
		sb.content_margin_right = pad_x
		sb.content_margin_top = pad_y
		sb.content_margin_bottom = pad_y
		sb.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
		sb.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
		return sb
	return _make_brass_panel(Color(0.08, 0.06, 0.05, 0.97), Color("#d4a84f"), 14)


func _make_console_deck_panel(pad_x: float = 0.0, pad_y: float = 0.0) -> StyleBox:
	if _tex_console_deck != null:
		var sb := StyleBoxTexture.new()
		sb.texture = _tex_console_deck
		sb.texture_margin_left = 44.0
		sb.texture_margin_right = 44.0
		sb.texture_margin_top = 44.0
		sb.texture_margin_bottom = 44.0
		sb.content_margin_left = pad_x
		sb.content_margin_right = pad_x
		sb.content_margin_top = pad_y
		sb.content_margin_bottom = pad_y
		sb.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
		sb.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
		return sb
	return _make_brass_panel(Color(0.065, 0.048, 0.036, 0.94), Color("#d4a23c"), 10)


func _make_icon_rect(tex: Texture2D, sz: int = 24) -> TextureRect:
	var tr := TextureRect.new()
	tr.texture = tex
	tr.custom_minimum_size = Vector2(sz, sz)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return tr


func _build_modal_dimmer() -> void:
	_modal_dimmer = ColorRect.new()
	_modal_dimmer.name = "ModalBackdropDimmer"
	_modal_dimmer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_modal_dimmer.color = Color(0.02, 0.015, 0.01, 0.68)
	_modal_dimmer.mouse_filter = Control.MOUSE_FILTER_STOP
	_modal_dimmer.z_index = 18
	_modal_dimmer.visible = false
	add_child(_modal_dimmer)


func _sync_modal_ux_state(focus_target: Control = null) -> void:
	var any_open: bool = (
		(_upgrade_modal != null and _upgrade_modal.visible)
		or (_shift_modal != null and _shift_modal.visible)
		or (_settings_modal != null and _settings_modal.visible)
		or (_offline_modal != null and _offline_modal.visible)
		or (_trophy_inspect_panel != null and _trophy_inspect_panel.visible)
	)
	if _modal_dimmer != null:
		_modal_dimmer.visible = any_open
	var f_mode: Control.FocusBehaviorRecursive = Control.FOCUS_BEHAVIOR_DISABLED if any_open else Control.FOCUS_BEHAVIOR_INHERITED
	var m_mode: Control.MouseBehaviorRecursive = Control.MOUSE_BEHAVIOR_DISABLED if any_open else Control.MOUSE_BEHAVIOR_INHERITED
	if _top_bar != null:
		_top_bar.focus_behavior_recursive = f_mode
		_top_bar.mouse_behavior_recursive = m_mode
	if _bottom_root != null:
		_bottom_root.focus_behavior_recursive = f_mode
		_bottom_root.mouse_behavior_recursive = m_mode
	if any_open and focus_target != null and focus_target.is_visible_in_tree():
		focus_target.grab_focus()


func _make_stat_icon_box(tex: Texture2D, lbl: Label) -> Array:
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 5)
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	var tr := TextureRect.new()
	tr.texture = tex
	tr.custom_minimum_size = Vector2(24, 24)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(tr)
	hb.add_child(lbl)
	return [hb, tr]


func _set_btn_png_icon(btn: Button, tex: Texture2D, max_w: int, pad: int = 8) -> void:
	if btn == null:
		return
	btn.icon = tex
	btn.expand_icon = true
	btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER if btn.text == "" else HORIZONTAL_ALIGNMENT_LEFT
	btn.add_theme_constant_override("icon_max_width", max_w)
	btn.add_theme_constant_override("h_separation", 6)
	if btn.text == "":
		for state_name in ["normal", "hover", "pressed", "focus"]:
			var sb := btn.get_theme_stylebox(state_name)
			if sb is StyleBoxFlat:
				var sbf := sb as StyleBoxFlat
				sbf.content_margin_left = pad
				sbf.content_margin_right = pad
				sbf.content_margin_top = pad
				sbf.content_margin_bottom = pad
			elif sb is StyleBoxTexture:
				var sbt := sb as StyleBoxTexture
				sbt.content_margin_left = pad
				sbt.content_margin_right = pad
				sbt.content_margin_top = pad
				sbt.content_margin_bottom = pad


func _build_top_bar() -> void:
	_load_fantasy_icons()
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
	_top_row1.add_theme_constant_override("separation", 12)
	_top_outer.add_child(_top_row1)

	_top_p_stats = VBoxContainer.new()
	_top_p_stats.add_theme_constant_override("separation", 2)
	_top_p_stats.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_top_p_stats.visible = false
	_top_row1.add_child(_top_p_stats)

	_top_p_line1 = HBoxContainer.new()
	_top_p_line1.add_theme_constant_override("separation", 10)
	_top_p_stats.add_child(_top_p_line1)

	_top_p_line2 = HBoxContainer.new()
	_top_p_line2.add_theme_constant_override("separation", 10)
	_top_p_stats.add_child(_top_p_line2)

	_title_lbl = Label.new()
	_title_lbl.text = "◆ inCLAWmental ◆"
	_title_lbl.add_theme_font_size_override("font_size", 18)
	_title_lbl.add_theme_color_override("font_color", Color("#fcd34d"))
	_top_row1.add_child(_title_lbl)

	_resource_ribbon_panel = PanelContainer.new()
	_resource_ribbon_panel.name = "ResourceRibbonPanel"
	_resource_ribbon_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if _tex_resource_ribbon != null:
		var r_sb := StyleBoxTexture.new()
		r_sb.texture = _tex_resource_ribbon
		r_sb.texture_margin_left = 48.0
		r_sb.texture_margin_right = 48.0
		r_sb.texture_margin_top = 14.0
		r_sb.texture_margin_bottom = 14.0
		r_sb.content_margin_left = 34.0
		r_sb.content_margin_right = 34.0
		r_sb.content_margin_top = 9.0
		r_sb.content_margin_bottom = 9.0
		_resource_ribbon_panel.add_theme_stylebox_override("panel", r_sb)
	else:
		_resource_ribbon_panel.add_theme_stylebox_override("panel", _make_brass_panel(Color(0.08, 0.06, 0.05, 0.92), Color("#d4a23c"), 10))
	_top_row1.add_child(_resource_ribbon_panel)

	_resource_ribbon_hbox = HBoxContainer.new()
	_resource_ribbon_hbox.add_theme_constant_override("separation", 10)
	_resource_ribbon_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	_resource_ribbon_panel.add_child(_resource_ribbon_hbox)

	_lbl_coins = Label.new()
	_lbl_coins.add_theme_font_size_override("font_size", 17)
	_lbl_coins.add_theme_color_override("font_color", Color("#fde047"))
	_lbl_coins.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.02, 0.92))
	_lbl_coins.add_theme_constant_override("outline_size", 3)
	var sc_coins: Array = _make_stat_icon_box(_icon_coin, _lbl_coins)
	_stat_coins_box = sc_coins[0]; _icon_coins_rect = sc_coins[1]
	_resource_ribbon_hbox.add_child(_stat_coins_box)

	_lbl_scrap = Label.new()
	_lbl_scrap.add_theme_font_size_override("font_size", 15)
	_lbl_scrap.add_theme_color_override("font_color", Color("#fb923c"))
	_top_row1.add_child(_lbl_scrap)

	_lbl_tokens = Label.new()
	_lbl_tokens.add_theme_font_size_override("font_size", 15)
	_lbl_tokens.add_theme_color_override("font_color", Color("#f472b6"))
	_lbl_tokens.visible = false
	_top_row1.add_child(_lbl_tokens)

	_lbl_energy = Label.new()
	_lbl_energy.add_theme_font_size_override("font_size", 16)
	_lbl_energy.add_theme_color_override("font_color", Color("#4ade80"))
	var sc_en: Array = _make_stat_icon_box(_icon_energy, _lbl_energy)
	_stat_energy_box = sc_en[0]; _icon_energy_rect = sc_en[1]
	_top_row1.add_child(_stat_energy_box)

	_lbl_capacity = Label.new()
	_lbl_capacity.add_theme_font_size_override("font_size", 14)
	_lbl_capacity.add_theme_color_override("font_color", Color("#e2e8f0"))
	_top_row1.add_child(_lbl_capacity)

	_lbl_trophies = Label.new()
	_lbl_trophies.add_theme_font_size_override("font_size", 14)
	_lbl_trophies.add_theme_color_override("font_color", Color("#d8b4fe"))
	var sc_tr: Array = _make_stat_icon_box(_icon_codex, _lbl_trophies)
	_stat_trophies_box = sc_tr[0]; _icon_trophies_rect = sc_tr[1]
	_top_row1.add_child(_stat_trophies_box)

	_top_row1_spacer = Control.new()
	_top_row1_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_top_row1_spacer.visible = false
	_top_row1.add_child(_top_row1_spacer)

	_top_row2 = HBoxContainer.new()
	_top_row2.add_theme_constant_override("separation", 6)
	_top_outer.add_child(_top_row2)

	for tid in [1, 2, 3]:
		var btn := Button.new()
		btn.text = "T%d" % tid
		_style_arcade_btn(btn, Color("#241b14"), Color("#b88e44"), Color("#fef3c7"), 14)
		btn.custom_minimum_size = Vector2(56, 34)
		btn.pressed.connect(func():
			if IncrementalState.unlock_or_select_tier(tid):
				var tname: String = String(CabinetTierData.get_tier(tid)["name"])
				_show_toast("캐비닛 전환: %s" % tname, Color("#fcd34d"))
			else:
				var td: Dictionary = CabinetTierData.get_tier(tid)
				_show_toast("해금 필요: %d 금화, 룬 조각 %d" % [int(td["unlock_coins"]), int(td["unlock_scrap"])], Color("#f87171"))
		)
		_top_row2.add_child(btn)
		_tier_buttons[tid] = btn

	_lbl_synergy = Label.new()
	_lbl_synergy.add_theme_font_size_override("font_size", 13)
	_lbl_synergy.add_theme_color_override("font_color", Color("#38bdf8"))
	_lbl_synergy.visible = false
	_top_row2.add_child(_lbl_synergy)

	_lbl_evolutions = Label.new()
	_lbl_evolutions.add_theme_font_size_override("font_size", 13)
	_lbl_evolutions.add_theme_color_override("font_color", Color("#fde047"))
	_lbl_evolutions.visible = false
	_top_row2.add_child(_lbl_evolutions)

	_lbl_combo = Label.new()
	_lbl_combo.add_theme_font_size_override("font_size", 13)
	_lbl_combo.add_theme_color_override("font_color", Color("#fde047"))
	_lbl_combo.visible = false
	_top_row2.add_child(_lbl_combo)

	_lbl_pity = Label.new()
	_lbl_pity.add_theme_font_size_override("font_size", 12)
	_lbl_pity.add_theme_color_override("font_color", Color("#bae6fd"))
	_top_row2.add_child(_lbl_pity)

	_top_row2_spacer = Control.new()
	_top_row2_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_top_row2.add_child(_top_row2_spacer)

	_btn_view = Button.new()
	_btn_view.text = "시점 [V]"
	_style_arcade_btn(_btn_view, Color("#1e293b"), Color("#64748b"), Color("#cbd5e1"), 12)
	_btn_view.custom_minimum_size = Vector2(70, 30)
	_btn_view.pressed.connect(func(): side_view_requested.emit())
	_top_row2.add_child(_btn_view)

	_btn_cfg = Button.new()
	_btn_cfg.text = "설정"
	_style_arcade_btn(_btn_cfg, Color("#1c1917"), Color("#78716c"), Color("#d6d3d1"), 12)
	_btn_cfg.custom_minimum_size = Vector2(48, 30)
	_btn_cfg.pressed.connect(toggle_settings_modal)
	_top_row2.add_child(_btn_cfg)

	_btn_auto = Button.new()
	_btn_auto.text = "오토 잠김"
	_style_arcade_btn(_btn_auto, Color("#241b14"), Color("#94a3b8"), Color("#cbd5e1"), 14)
	_btn_auto.custom_minimum_size = Vector2(88, 34)
	_btn_auto.pressed.connect(func():
		if IncrementalState.get_upgrade_level("auto_claw_ai") <= 0:
			_show_toast("개조 [6. 자동·진열장 -> 오토 크레인 AI]를 먼저 해금하세요", Color("#f59e0b"))
			return
		IncrementalState.set_auto_claw_enabled(not IncrementalState.auto_claw_enabled)
	)
	_top_row2.add_child(_btn_auto)

	_btn_prestige = Button.new()
	_btn_prestige.text = "확장 [P]"
	_style_arcade_btn(_btn_prestige, Color("#2e1065"), Color("#c084fc"), Color("#f5d0fe"), 14)
	_btn_prestige.custom_minimum_size = Vector2(88, 34)
	_btn_prestige.pressed.connect(open_prestige_tab)
	_top_row2.add_child(_btn_prestige)

	_btn_codex = Button.new()
	_btn_codex.name = "CodexModalButton"
	_btn_codex.text = "도감"
	_style_arcade_btn(_btn_codex, Color("#15110d"), Color("#d4a23c"), Color("#fef3c7"), 16)
	_btn_codex.custom_minimum_size = Vector2(76, 40)
	_btn_codex.pressed.connect(open_collection_tab)
	_top_row2.add_child(_btn_codex)

	_btn_upg = Button.new()
	_btn_upg.name = "UpgradeModalButton"
	_btn_upg.text = "개조"
	_style_arcade_btn(_btn_upg, Color("#15110d"), Color("#d4a23c"), Color("#fcd34d"), 16)
	_btn_upg.custom_minimum_size = Vector2(76, 40)
	_btn_upg.pressed.connect(toggle_upgrade_modal)
	_top_row2.add_child(_btn_upg)

	# Wizard Top-Right Icon+Label Menu Group (도감 · 개조 · 설정 for Portrait)
	_top_menu_box = HBoxContainer.new()
	_top_menu_box.add_theme_constant_override("separation", 6)
	_top_menu_box.alignment = BoxContainer.ALIGNMENT_END
	_top_row1.add_child(_top_menu_box)

	var make_menu_col := func(lbl_text: String) -> Array:
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 2)
		col.alignment = BoxContainer.ALIGNMENT_CENTER
		var lb := Label.new()
		lb.text = lbl_text
		lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lb.add_theme_font_size_override("font_size", 15)
		lb.add_theme_color_override("font_color", Color("#fcd34d"))
		lb.add_theme_color_override("font_outline_color", Color(0.04, 0.02, 0.01, 0.95))
		lb.add_theme_constant_override("outline_size", 3)
		col.add_child(lb)
		return [col, lb]

	var mc1: Array = make_menu_col.call("도감")
	_menu_codex_col = mc1[0]; _menu_codex_lbl = mc1[1]
	_top_menu_box.add_child(_menu_codex_col)

	var mc2: Array = make_menu_col.call("개조")
	_menu_upg_col = mc2[0]; _menu_upg_lbl = mc2[1]
	_top_menu_box.add_child(_menu_upg_col)

	var mc3: Array = make_menu_col.call("설정")
	_menu_cfg_col = mc3[0]; _menu_cfg_lbl = mc3[1]
	_top_menu_box.add_child(_menu_cfg_col)

	_fever_row = HBoxContainer.new()
	_fever_row.add_theme_constant_override("separation", 0)
	_fever_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_top_outer.add_child(_fever_row)

	_mana_frame_panel = PanelContainer.new()
	_mana_frame_panel.name = "ManaSurgeFrame"
	_mana_frame_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_mana_frame_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if _tex_mana_frame != null:
		var mf_sb := StyleBoxTexture.new()
		mf_sb.texture = _tex_mana_frame
		mf_sb.texture_margin_left = 44.0
		mf_sb.texture_margin_right = 44.0
		mf_sb.texture_margin_top = 10.0
		mf_sb.texture_margin_bottom = 10.0
		mf_sb.content_margin_left = 28.0
		mf_sb.content_margin_right = 28.0
		mf_sb.content_margin_top = 6.0
		mf_sb.content_margin_bottom = 6.0
		_mana_frame_panel.add_theme_stylebox_override("panel", mf_sb)
	else:
		_mana_frame_panel.add_theme_stylebox_override("panel", _make_brass_panel(Color(0.06, 0.05, 0.04, 0.92), Color("#c89d4c"), 8))
	_fever_row.add_child(_mana_frame_panel)

	var mana_stack := Control.new()
	mana_stack.custom_minimum_size = Vector2(220, 20)
	mana_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mana_stack.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_mana_frame_panel.add_child(mana_stack)

	_fever_bar = ProgressBar.new()
	_fever_bar.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fever_bar.min_value = 0.0
	_fever_bar.max_value = 100.0
	_fever_bar.show_percentage = false
	var bg_sb := StyleBoxFlat.new()
	bg_sb.bg_color = Color(0.05, 0.07, 0.12, 0.92)
	bg_sb.set_corner_radius_all(4)
	_fever_fill_sb = StyleBoxFlat.new()
	_fever_fill_sb.bg_color = Color("#38bdf8")
	_fever_fill_sb.border_color = Color("#bae6fd")
	_fever_fill_sb.border_width_top = 1
	_fever_fill_sb.set_corner_radius_all(4)
	_fever_bar.add_theme_stylebox_override("background", bg_sb)
	_fever_bar.add_theme_stylebox_override("fill", _fever_fill_sb)
	mana_stack.add_child(_fever_bar)

	if ResourceLoader.exists("res://scripts/shaders/mana_bar_glow.gdshader"):
		_fever_bar.modulate.a = 0.0
		_mana_shader_rect = ColorRect.new()
		_mana_shader_rect.name = "ManaGlowShaderBar"
		_mana_shader_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
		_mana_shader_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_mana_shader_mat = ShaderMaterial.new()
		_mana_shader_mat.shader = load("res://scripts/shaders/mana_bar_glow.gdshader")
		_mana_shader_mat.set_shader_parameter("fill_ratio", 0.25)
		_mana_shader_mat.set_shader_parameter("surge_active", 0.0)
		_mana_shader_rect.material = _mana_shader_mat
		mana_stack.add_child(_mana_shader_rect)

	_fever_lbl = Label.new()
	_fever_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fever_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_fever_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_fever_lbl.text = "마나 폭주 0%"
	_fever_lbl.add_theme_font_size_override("font_size", 14)
	_fever_lbl.add_theme_color_override("font_color", Color("#f8fafc"))
	_fever_lbl.add_theme_color_override("font_outline_color", Color(0.03, 0.05, 0.10, 0.96))
	_fever_lbl.add_theme_constant_override("outline_size", 3)
	mana_stack.add_child(_fever_lbl)


func _build_wizard_overlays() -> void:
	# Circular Expected Success Badge (upper-center inside cabinet glass, no outer glow)
	_success_badge_panel = PanelContainer.new()
	_success_badge_panel.name = "ExpectedSuccessBadge"
	_success_badge_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_success_badge_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _tex_success_ring != null:
		var ring_sb := StyleBoxTexture.new()
		ring_sb.texture = _tex_success_ring
		ring_sb.content_margin_left = 6
		ring_sb.content_margin_right = 6
		ring_sb.content_margin_top = 8
		ring_sb.content_margin_bottom = 8
		_success_badge_panel.add_theme_stylebox_override("panel", ring_sb)
	else:
		var badge_sb := StyleBoxFlat.new()
		badge_sb.bg_color = Color(0.06, 0.045, 0.035, 0.88)
		badge_sb.border_color = Color("#d4a23c")
		badge_sb.set_border_width_all(4)
		badge_sb.set_corner_radius_all(999)
		badge_sb.anti_aliasing = true
		badge_sb.anti_aliasing_size = 1.5
		badge_sb.content_margin_left = 6
		badge_sb.content_margin_right = 6
		badge_sb.content_margin_top = 8
		badge_sb.content_margin_bottom = 8
		_success_badge_panel.add_theme_stylebox_override("panel", badge_sb)
	_success_badge_panel.visible = false
	add_child(_success_badge_panel)

	# Compact On-Screen 3D Camera Angle Pills (◀ 좌 | 정면 | 우 ▶ | ▼ 탑)
	_cam_angle_bar = HBoxContainer.new()
	_cam_angle_bar.name = "CameraAngleBar"
	_cam_angle_bar.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_cam_angle_bar.add_theme_constant_override("separation", 4)
	_cam_angle_bar.z_index = 6
	add_child(_cam_angle_bar)
	for cspec in [["left", "◀ 좌"], ["front", "정면"], ["right", "우 ▶"], ["top", "▼ 탑"]]:
		var ck: String = String(cspec[0])
		var cb := Button.new()
		cb.text = String(cspec[1])
		cb.custom_minimum_size = Vector2(46, 26)
		cb.pressed.connect(func():
			_active_cam_preset = ck
			_refresh_cam_angle_pills()
			camera_preset_requested.emit(ck)
		)
		_cam_angle_bar.add_child(cb)
		_cam_angle_btns[ck] = cb
	_refresh_cam_angle_pills()

	var bv := VBoxContainer.new()
	bv.alignment = BoxContainer.ALIGNMENT_CENTER
	bv.add_theme_constant_override("separation", -2)
	bv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_success_badge_panel.add_child(bv)

	_success_pct_lbl = Label.new()
	_success_pct_lbl.text = "%d%%" % IncrementalState.get_double_or_nothing_est_success_pct()
	_success_pct_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_success_pct_lbl.add_theme_font_size_override("font_size", 28)
	_success_pct_lbl.add_theme_color_override("font_color", Color("#fcd34d"))
	_success_pct_lbl.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.01, 0.95))
	_success_pct_lbl.add_theme_constant_override("outline_size", 4)
	_success_pct_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bv.add_child(_success_pct_lbl)

	_success_sub_lbl = Label.new()
	_success_sub_lbl.text = "성공"
	_success_sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_success_sub_lbl.add_theme_font_size_override("font_size", 15)
	_success_sub_lbl.add_theme_color_override("font_color", Color("#fef3c7"))
	_success_sub_lbl.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.01, 0.95))
	_success_sub_lbl.add_theme_constant_override("outline_size", 3)
	_success_sub_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bv.add_child(_success_sub_lbl)

	# PC Wizard Study Wooden Shelf beneath Baby Fire Dragon
	_pc_familiar_shelf = PanelContainer.new()
	_pc_familiar_shelf.name = "FamiliarStudyShelf"
	_pc_familiar_shelf.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_pc_familiar_shelf.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pc_familiar_shelf.z_index = 2
	var shelf_sb := _make_brass_panel(Color(0.14, 0.09, 0.06, 0.96), Color("#8a6829"), 4)
	shelf_sb.border_width_top = 2
	shelf_sb.border_width_bottom = 3
	shelf_sb.shadow_size = 10
	shelf_sb.shadow_color = Color(0.0, 0.0, 0.0, 0.65)
	_pc_familiar_shelf.add_theme_stylebox_override("panel", shelf_sb)
	add_child(_pc_familiar_shelf)

	# Grounding radial contact shadow beneath Baby Fire Dragon
	_familiar_shadow_rect = ColorRect.new()
	_familiar_shadow_rect.name = "FamiliarContactShadow"
	_familiar_shadow_rect.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_familiar_shadow_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_familiar_shadow_rect.z_index = 3
	var fsh := Shader.new()
	fsh.code = """shader_type canvas_item;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r2 = dot(p, p);
	float a = exp(-r2 * 3.4) * (1.0 - smoothstep(0.62, 1.0, r2)) * 0.68;
	COLOR = vec4(0.02, 0.01, 0.0, a);
}
"""
	var fsh_mat := ShaderMaterial.new()
	fsh_mat.shader = fsh
	_familiar_shadow_rect.material = fsh_mat
	add_child(_familiar_shadow_rect)

	# Active Familiar: Baby Fire Dragon (dragon_fire.png)
	_familiar_rect = TextureRect.new()
	_familiar_rect.name = "ActiveFamiliarDragon"
	_familiar_rect.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_familiar_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_familiar_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_familiar_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_familiar_rect.z_index = 4
	var dtex: Texture2D = load("res://assets/textures/dragon_fire.png")
	if dtex != null:
		_familiar_rect.texture = dtex
	add_child(_familiar_rect)


func _build_avalanche_meter() -> void:
	_avalanche_panel = PanelContainer.new()
	_avalanche_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_avalanche_panel.offset_top = 152.0
	_avalanche_panel.offset_left = -165.0
	_avalanche_panel.offset_right = 165.0
	_avalanche_panel.visible = false
	_avalanche_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_avalanche_panel.add_theme_stylebox_override("panel", _make_brass_panel(Color(0.24, 0.04, 0.14, 0.90), Color("#f472b6"), 10))
	add_child(_avalanche_panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	_avalanche_panel.add_child(v)

	_avalanche_lbl = Label.new()
	_avalanche_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_avalanche_lbl.add_theme_font_size_override("font_size", 17)
	_avalanche_lbl.add_theme_color_override("font_color", Color("#fbcfe8"))
	v.add_child(_avalanche_lbl)

	_avalanche_bar = ProgressBar.new()
	_avalanche_bar.min_value = 0.0
	_avalanche_bar.max_value = 100.0
	_avalanche_bar.show_percentage = false
	_avalanche_bar.custom_minimum_size = Vector2(0, 8)
	v.add_child(_avalanche_bar)


	# Live Brake Timing Gauge (appears ONLY during DESCEND over a target)
	_brake_gauge_panel = PanelContainer.new()
	_brake_gauge_panel.name = "BrakeTimingGauge"
	_brake_gauge_panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_brake_gauge_panel.offset_left = -165.0
	_brake_gauge_panel.offset_right = 165.0
	_brake_gauge_panel.offset_top = -194.0
	_brake_gauge_panel.offset_bottom = -138.0
	_brake_gauge_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_brake_gauge_panel.visible = false
	_brake_gauge_panel.add_theme_stylebox_override("panel", _make_brass_panel(Color(0.07, 0.05, 0.04, 0.92), Color("#38bdf8"), 10))
	add_child(_brake_gauge_panel)

	var bg_v := VBoxContainer.new()
	bg_v.add_theme_constant_override("separation", 4)
	bg_v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_brake_gauge_panel.add_child(bg_v)

	_brake_gauge_lbl = Label.new()
	_brake_gauge_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_brake_gauge_lbl.text = "▼ 하강 중 — 타이밍 맞춰 브레이크!"
	_brake_gauge_lbl.add_theme_font_size_override("font_size", 14)
	_brake_gauge_lbl.add_theme_color_override("font_color", Color("#fef3c7"))
	_brake_gauge_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg_v.add_child(_brake_gauge_lbl)

	_brake_gauge_bar = ProgressBar.new()
	_brake_gauge_bar.min_value = 0.0
	_brake_gauge_bar.max_value = 100.0
	_brake_gauge_bar.show_percentage = false
	_brake_gauge_bar.custom_minimum_size = Vector2(0, 14)
	_brake_gauge_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg_track := StyleBoxFlat.new()
	bg_track.bg_color = Color(0.14, 0.11, 0.09, 0.95)
	bg_track.set_corner_radius_all(6)
	_brake_gauge_fill_sb = StyleBoxFlat.new()
	_brake_gauge_fill_sb.bg_color = Color("#f59e0b")
	_brake_gauge_fill_sb.set_corner_radius_all(6)
	_brake_gauge_bar.add_theme_stylebox_override("background", bg_track)
	_brake_gauge_bar.add_theme_stylebox_override("fill", _brake_gauge_fill_sb)
	bg_v.add_child(_brake_gauge_bar)


func _build_popup_layer() -> void:
	_popup_layer = Control.new()
	_popup_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_popup_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_popup_layer)


func _on_prize_captured(res: Dictionary) -> void:
	var c: int = int(res.get("coins", 0))
	var sc: int = int(res.get("scrap", 0))
	var av_c: int = int(res.get("avalanche_count", 1))
	var av_m: float = float(res.get("avalanche_mult", 1.0))
	var variant: String = String(res.get("variant", "normal"))
	var skey: String = String(res.get("shell_key", ""))

	var txt: String = "+%d 금화" % c
	if sc > 0:
		txt += "  +룬 조각 %d" % sc
	var col: Color = Color("#fcd34d")
	var fsz: int = 22
	if variant == "holo":
		txt = "◈ 비전! " + txt
		col = Color("#38bdf8")
		fsz = 28
	elif variant == "gold" or skey == "gold_bullion":
		txt = "★ 황금! " + txt
		col = Color("#fcd34d")
		fsz = 28
	if bool(res.get("perfect_bonus", false)):
		txt = "★ 완벽 x%.2f! " % IncrementalState.get_perfect_coin_mult() + txt
		col = Color("#fcd34d")
		fsz = 28
	if av_c >= 2:
		txt = "연쇄 x%.1f! " % av_m + txt
		col = Color("#38bdf8")
		fsz = 28
	var c_mult: float = float(res.get("combo_mult", 1.0))
	var c_streak: int = int(res.get("combo_streak", 0))
	if bool(res.get("is_vault", false)):
		txt = "★ 황금 금고 개봉! +%d 금화 · 토큰 +1!" % c
		col = Color("#fcd34d"); fsz = 28
	elif bool(res.get("recovery_bonus", false)):
		txt = "★ 회수 +30%! " + txt
		col = Color("#fcd34d"); fsz = 22
	if c_mult > 1.01:
		txt += "  [%d연속 x%.2f]" % [c_streak, c_mult]
	_spawn_floating_popup(txt, col, fsz)


func _spawn_floating_popup(text: String, col: Color, font_sz: int = 22) -> void:
	if _popup_layer == null:
		return
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var lbl := Label.new()
	lbl.text = text
	lbl.add_theme_font_size_override("font_size", font_sz)
	lbl.add_theme_color_override("font_color", col)
	lbl.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.02, 0.95))
	lbl.add_theme_constant_override("outline_size", 5)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sx: float = clampf(vp.x * 0.28 + randf_range(-40.0, 55.0), 24.0, maxf(24.0, vp.x - 240.0))
	var sy: float = clampf(vp.y * 0.62 + randf_range(-24.0, 24.0), 140.0, maxf(140.0, vp.y - 220.0))
	lbl.position = Vector2(sx, sy)
	_popup_layer.add_child(lbl)
	_floating_popups.append({"lbl": lbl, "age": 0.0, "dur": 1.35})


func _build_bottom_controls() -> void:
	_bottom_root = Control.new()
	_bottom_root.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_bottom_root.offset_top = -196.0
	_bottom_root.offset_bottom = 0.0
	_bottom_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bottom_root)

	# Portrait Walnut-Brass Arcade Console Apron (matches 9:16 mockup)
	_console_apron = PanelContainer.new()
	_console_apron.name = "BrassConsoleApron"
	_console_apron.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_console_apron.offset_top = -152.0
	_console_apron.offset_bottom = 0.0
	_console_apron.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_console_apron.add_theme_stylebox_override("panel", _make_console_deck_panel(0.0, 0.0))
	_console_apron.visible = false
	_bottom_root.add_child(_console_apron)

	# PC Landscape Dark-Gold Corner Plates (matches target_main_pc.jpg)
	_pc_left_plate = PanelContainer.new()
	_pc_left_plate.name = "PCLeftConsolePlate"
	_pc_left_plate.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_pc_left_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pc_left_plate.add_theme_stylebox_override("panel", _make_console_deck_panel(0.0, 0.0))
	_pc_left_plate.visible = false
	_bottom_root.add_child(_pc_left_plate)

	_pc_right_plate = PanelContainer.new()
	_pc_right_plate.name = "PCRightConsolePlate"
	_pc_right_plate.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_pc_right_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pc_right_plate.add_theme_stylebox_override("panel", _make_console_deck_panel(0.0, 0.0))
	_pc_right_plate.visible = false
	_bottom_root.add_child(_pc_right_plate)

	# Bottom-Left: Ornate Brass D-Pad / 360-degree Analog Joystick
	_dpad_panel = Control.new()
	_dpad_panel.name = "ArcadeVirtualJoystickDock"
	_dpad_panel.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_dpad_panel.offset_left = 18.0
	_dpad_panel.offset_right = 174.0
	_dpad_panel.offset_top = -172.0
	_dpad_panel.offset_bottom = -16.0
	_dpad_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bottom_root.add_child(_dpad_panel)

	_joystick = ArcadeVirtualJoystick.new()
	_joystick.name = "ArcadeVirtualJoystick"
	_joystick.set_anchors_preset(Control.PRESET_FULL_RECT)
	_joystick.stick_engaged.connect(func():
		if IncrementalState.auto_claw_enabled:
			IncrementalState.set_auto_claw_enabled(false)
	)
	_joystick.move_changed.connect(func(v: Vector2):
		_virtual_move = v
	)
	_dpad_panel.add_child(_joystick)

	# Bottom-Right: Tactile Circular Arcade Console (DROP, NUDGE, SHAKE + RESET pill)
	_action_box = Control.new()
	_action_box.name = "CircularArcadeConsole"
	_action_box.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_action_box.offset_left = -296.0
	_action_box.offset_right = -16.0
	_action_box.offset_top = -188.0
	_action_box.offset_bottom = -8.0
	_action_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bottom_root.add_child(_action_box)

	_btn_reroll = Button.new()
	_btn_reroll.name = "ResetBinButton"
	_btn_reroll.text = "통 재배치"
	_style_pill_arcade_btn(_btn_reroll, Color("#241b14"), Color("#b88e44"), Color("#fef3c7"), 14)
	_btn_reroll.pressed.connect(func():
		EventBus.claw_reroll_requested.emit()
	)
	_action_box.add_child(_btn_reroll)

	_btn_nudge = Button.new()
	_btn_nudge.name = "NudgeButton"
	_btn_nudge.text = "툭치기
[E]"
	_style_circle_arcade_btn(_btn_nudge, Color("#0e5a74"), Color("#7dd3fc"), Color("#f0f9ff"), 14, 3)
	_btn_nudge.pressed.connect(func():
		if _claw_stage != null:
			if IncrementalState.auto_claw_enabled:
				IncrementalState.set_auto_claw_enabled(false)
			_claw_stage.trigger_nudge_tap()
	)
	_action_box.add_child(_btn_nudge)

	_btn_shake = Button.new()
	_btn_shake.name = "ShakeButton"
	_btn_shake.text = "흔들기
[R]"
	_style_circle_arcade_btn(_btn_shake, Color("#784f18"), Color("#e7c46a"), Color("#fef3c7"), 14, 3)
	_btn_shake.pressed.connect(func():
		if _claw_stage != null:
			_claw_stage.trigger_shake()
	)
	_action_box.add_child(_btn_shake)

	_drop_housing_rect = TextureRect.new()
	_drop_housing_rect.name = "DropButtonHousing"
	_drop_housing_rect.texture = _tex_drop_housing
	_drop_housing_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_drop_housing_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_drop_housing_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_action_box.add_child(_drop_housing_rect)

	_btn_drop = Button.new()
	_btn_drop.name = "DropBrakeButton"
	_btn_drop.text = "내리기"
	_style_textured_circle_btn(_btn_drop, _tex_drop_ruby, Color("#ffffff"), 28, 0)
	_btn_drop.pressed.connect(func():
		if _claw_stage != null:
			if IncrementalState.auto_claw_enabled:
				IncrementalState.set_auto_claw_enabled(false)
			_claw_stage.trigger_drop(false)
	)
	_action_box.add_child(_btn_drop)

	_lbl_nudge_sub = Label.new()
	_lbl_nudge_sub.text = "툭치기"
	_lbl_nudge_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_nudge_sub.add_theme_font_size_override("font_size", 15)
	_lbl_nudge_sub.add_theme_color_override("font_color", Color("#fef3c7"))
	_lbl_nudge_sub.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.01, 0.96))
	_lbl_nudge_sub.add_theme_constant_override("outline_size", 3)
	_lbl_nudge_sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_action_box.add_child(_lbl_nudge_sub)

	_lbl_shake_sub = Label.new()
	_lbl_shake_sub.text = "흔들기"
	_lbl_shake_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_shake_sub.add_theme_font_size_override("font_size", 15)
	_lbl_shake_sub.add_theme_color_override("font_color", Color("#fef3c7"))
	_lbl_shake_sub.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.01, 0.96))
	_lbl_shake_sub.add_theme_constant_override("outline_size", 3)
	_lbl_shake_sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_action_box.add_child(_lbl_shake_sub)


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		var kc: int = (event as InputEventKey).keycode
		if kc in [KEY_W, KEY_A, KEY_S, KEY_D, KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT]:
			if _joystick != null and _joystick.is_engaged():
				_joystick.reset_stick()
			if _dpad_flags["up"] or _dpad_flags["down"] or _dpad_flags["left"] or _dpad_flags["right"]:
				_dpad_flags["up"] = false; _dpad_flags["down"] = false
				_dpad_flags["left"] = false; _dpad_flags["right"] = false
				_sync_dpad_vector()


func _update_brake_timing_gauge() -> void:
	if _brake_gauge_panel == null or _claw_stage == null:
		return
	var st: int = int(_claw_stage.get("state"))
	if st != 1 or IncrementalState.is_shift_summary_open or IncrementalState.is_upgrade_modal_open:
		_brake_gauge_panel.visible = false
		return
	var ts: Dictionary = _claw_stage.get_clamp_timing_state()
	if not bool(ts.get("valid", false)):
		_brake_gauge_panel.visible = false
		return
	_brake_gauge_panel.visible = true
	var prog: float = clampf(float(ts.get("progress", 0.0)) * 100.0, 0.0, 100.0)
	_brake_gauge_bar.value = prog
	if bool(ts.get("in_perfect", false)):
		_brake_gauge_lbl.text = "★ 완벽! 지금 멈춤!"
		_brake_gauge_lbl.add_theme_color_override("font_color", Color("#fcd34d"))
		_brake_gauge_fill_sb.bg_color = Color("#eab308")
	elif bool(ts.get("in_good", false)):
		_brake_gauge_lbl.text = "◆ 좋음 구간 — 곧 완벽!"
		_brake_gauge_lbl.add_theme_color_override("font_color", Color("#7dd3fc"))
		_brake_gauge_fill_sb.bg_color = Color("#38bdf8")
	else:
		_brake_gauge_lbl.text = "▼ 하강 중 — 타이밍 맞춰 브레이크!"
		_brake_gauge_lbl.add_theme_color_override("font_color", Color("#fef3c7"))
		_brake_gauge_fill_sb.bg_color = Color("#f59e0b")


func _update_drop_button_state() -> void:
	if _btn_drop == null or _claw_stage == null:
		return
	var st: int = int(_claw_stage.get("state"))
	var next_mode: String = "idle"
	if st == 1: # DESCEND
		var ts: Dictionary = _claw_stage.get_clamp_timing_state()
		next_mode = "perfect" if bool(ts.get("in_perfect", false)) else "descend"
	elif st != 0:
		next_mode = "busy"
	var full_key: String = next_mode + ("_c" if _is_compact_controls else "_w")
	if full_key == _drop_btn_mode:
		return
	_drop_btn_mode = full_key
	match next_mode:
		"perfect":
			_btn_drop.text = "완벽!"
			_style_textured_circle_btn(_btn_drop, _tex_drop_gold, Color("#ffffff"), 26, 0)
		"descend":
			_btn_drop.text = "멈춤"
			_style_textured_circle_btn(_btn_drop, _tex_drop_sapphire, Color("#ffffff"), 28, 0)
		"busy":
			_btn_drop.text = "인양 중"
			_style_textured_circle_btn(_btn_drop, _tex_drop_ruby, Color("#d6d3d1"), 20, 0, Color(0.55, 0.50, 0.50, 0.88))
		_:
			_btn_drop.text = "내리기"
			_style_textured_circle_btn(_btn_drop, _tex_drop_ruby, Color("#fffdf5"), 27, 0, Color(1.08, 0.86, 0.86, 1.0))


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
	_toast_label.add_theme_font_size_override("font_size", 17)
	_toast_panel.add_child(_toast_label)

	# Milestone Achievement Toast Banner (queued, non-blocking)
	_ms_toast_panel = PanelContainer.new()
	_ms_toast_panel.name = "MilestoneToast"
	_ms_toast_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_ms_toast_panel.offset_top = 104.0
	_ms_toast_panel.offset_left = -356.0
	_ms_toast_panel.offset_right = -16.0
	_ms_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ms_toast_panel.visible = false
	_ms_toast_panel.add_theme_stylebox_override("panel", _make_brass_panel(Color(0.09, 0.065, 0.04, 0.96), Color("#fde047"), 12))
	add_child(_ms_toast_panel)

	var ms_v := VBoxContainer.new()
	ms_v.add_theme_constant_override("separation", 3)
	ms_v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ms_toast_panel.add_child(ms_v)

	_ms_toast_kicker = Label.new()
	_ms_toast_kicker.text = "★ 도전과제 달성!"
	_ms_toast_kicker.add_theme_font_size_override("font_size", 12)
	_ms_toast_kicker.add_theme_color_override("font_color", Color("#fde047"))
	_ms_toast_kicker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ms_v.add_child(_ms_toast_kicker)

	_ms_toast_title = Label.new()
	_ms_toast_title.add_theme_font_size_override("font_size", 17)
	_ms_toast_title.add_theme_color_override("font_color", Color("#ffffff"))
	_ms_toast_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ms_v.add_child(_ms_toast_title)

	_ms_toast_desc = Label.new()
	_ms_toast_desc.add_theme_font_size_override("font_size", 12)
	_ms_toast_desc.add_theme_color_override("font_color", Color("#e7e5e4"))
	_ms_toast_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_ms_toast_desc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ms_v.add_child(_ms_toast_desc)

	_ms_toast_reward = Label.new()
	_ms_toast_reward.add_theme_font_size_override("font_size", 13)
	_ms_toast_reward.add_theme_color_override("font_color", Color("#86efac"))
	_ms_toast_reward.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ms_v.add_child(_ms_toast_reward)

	# Cinematic Evolution Reveal Banner (non-blocking)
	_evo_banner_panel = PanelContainer.new()
	_evo_banner_panel.name = "EvolutionRevealBanner"
	_evo_banner_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_evo_banner_panel.offset_top = 152.0
	_evo_banner_panel.offset_left = -290.0
	_evo_banner_panel.offset_right = 290.0
	_evo_banner_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_evo_banner_panel.visible = false
	_evo_banner_panel.add_theme_stylebox_override("panel", _make_brass_panel(Color(0.07, 0.05, 0.04, 0.94), Color("#fde047"), 12))
	add_child(_evo_banner_panel)

	var eb_vb := VBoxContainer.new()
	eb_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	eb_vb.add_theme_constant_override("separation", 4)
	_evo_banner_panel.add_child(eb_vb)

	_evo_banner_kicker = Label.new()
	_evo_banner_kicker.text = "★ 마법 집게 진화 해금 ★"
	_evo_banner_kicker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_evo_banner_kicker.add_theme_font_size_override("font_size", 12)
	_evo_banner_kicker.add_theme_color_override("font_color", Color("#fcd34d"))
	_evo_banner_kicker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	eb_vb.add_child(_evo_banner_kicker)

	_evo_banner_title = Label.new()
	_evo_banner_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_evo_banner_title.add_theme_font_size_override("font_size", 24)
	_evo_banner_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	eb_vb.add_child(_evo_banner_title)

	_evo_banner_desc = Label.new()
	_evo_banner_desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_evo_banner_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_evo_banner_desc.add_theme_font_size_override("font_size", 13)
	_evo_banner_desc.add_theme_color_override("font_color", Color("#f8fafc"))
	_evo_banner_desc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	eb_vb.add_child(_evo_banner_desc)

	# Interactive 3D Trophy Shelf & Collection Inspection Popup
	_trophy_inspect_panel = PanelContainer.new()
	_trophy_inspect_panel.name = "TrophyInspectPopup"
	_trophy_inspect_panel.set_anchors_preset(Control.PRESET_CENTER)
	_trophy_inspect_panel.offset_left = -220.0
	_trophy_inspect_panel.offset_right = 220.0
	_trophy_inspect_panel.offset_top = -155.0
	_trophy_inspect_panel.offset_bottom = 155.0
	_trophy_inspect_panel.visible = false
	_trophy_inspect_panel.z_index = 25
	_trophy_inspect_panel.add_theme_stylebox_override("panel", _make_fantasy_modal_panel(46.0, 42.0))
	add_child(_trophy_inspect_panel)

	var ti_vb := VBoxContainer.new()
	ti_vb.add_theme_constant_override("separation", 8)
	_trophy_inspect_panel.add_child(ti_vb)

	var ti_head := HBoxContainer.new()
	ti_head.add_theme_constant_override("separation", 8)
	ti_vb.add_child(ti_head)
	if _icon_trophy != null:
		ti_head.add_child(_make_icon_rect(_icon_trophy, 22))
	var ti_kicker := Label.new()
	ti_kicker.text = "트로피 상세 정보"
	ti_kicker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ti_kicker.add_theme_font_size_override("font_size", 14)
	ti_kicker.add_theme_color_override("font_color", Color("#fcd34d"))
	ti_head.add_child(ti_kicker)
	var ti_close := Button.new()
	_btn_ti_close = ti_close
	ti_close.text = "닫기 [X]"
	_style_arcade_btn(ti_close, Color("#292524"), Color("#b88e44"), Color("#fef3c7"), 12)
	ti_close.custom_minimum_size = Vector2(72, 30)
	ti_close.pressed.connect(close_trophy_inspect)
	ti_head.add_child(ti_close)

	_ti_title = Label.new()
	_ti_title.add_theme_font_size_override("font_size", 21)
	_ti_title.add_theme_color_override("font_color", Color("#fde047"))
	ti_vb.add_child(_ti_title)

	_ti_badges = Label.new()
	_ti_badges.add_theme_font_size_override("font_size", 13)
	_ti_badges.add_theme_color_override("font_color", Color("#bae6fd"))
	_ti_badges.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ti_vb.add_child(_ti_badges)

	_ti_body = Label.new()
	_ti_body.add_theme_font_size_override("font_size", 14)
	_ti_body.add_theme_color_override("font_color", Color("#f5f5f4"))
	_ti_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ti_vb.add_child(_ti_body)

	_ti_set_lbl = Label.new()
	_ti_set_lbl.add_theme_font_size_override("font_size", 12)
	_ti_set_lbl.add_theme_color_override("font_color", Color("#86efac"))
	_ti_set_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ti_vb.add_child(_ti_set_lbl)

	# Cursor Hover Tooltip for 3D Trophy Shelf (non-blocking)
	_trophy_tooltip_panel = PanelContainer.new()
	_trophy_tooltip_panel.name = "TrophyHoverTooltip"
	_trophy_tooltip_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_trophy_tooltip_panel.visible = false
	_trophy_tooltip_panel.z_index = 26
	_trophy_tooltip_panel.add_theme_stylebox_override("panel", _make_brass_panel(Color(0.07, 0.05, 0.04, 0.94), Color("#fde047"), 8))
	add_child(_trophy_tooltip_panel)

	_trophy_tooltip_lbl = Label.new()
	_trophy_tooltip_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_trophy_tooltip_lbl.add_theme_font_size_override("font_size", 12)
	_trophy_tooltip_lbl.add_theme_color_override("font_color", Color("#fef3c7"))
	_trophy_tooltip_panel.add_child(_trophy_tooltip_lbl)

	# First-3-Drops Non-Blocking Onboarding Hint Strip
	_onboarding_panel = PanelContainer.new()
	_onboarding_panel.name = "OnboardingHintStrip"
	_onboarding_panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_onboarding_panel.offset_left = -310.0
	_onboarding_panel.offset_right = 310.0
	_onboarding_panel.offset_top = -188.0
	_onboarding_panel.offset_bottom = -142.0
	_onboarding_panel.visible = false
	_onboarding_panel.z_index = 12
	_onboarding_panel.add_theme_stylebox_override("panel", _make_brass_panel(Color(0.08, 0.11, 0.16, 0.92), Color("#38bdf8"), 10))
	add_child(_onboarding_panel)

	var ob_hb := HBoxContainer.new()
	ob_hb.add_theme_constant_override("separation", 8)
	_onboarding_panel.add_child(ob_hb)

	_onboarding_lbl = Label.new()
	_onboarding_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_onboarding_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_onboarding_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_onboarding_lbl.add_theme_font_size_override("font_size", 13)
	_onboarding_lbl.add_theme_color_override("font_color", Color("#e0f2fe"))
	ob_hb.add_child(_onboarding_lbl)

	var ob_skip := Button.new()
	ob_skip.text = "X"
	_style_arcade_btn(ob_skip, Color("#1e293b"), Color("#64748b"), Color("#cbd5e1"), 11)
	ob_skip.custom_minimum_size = Vector2(26, 26)
	ob_skip.pressed.connect(func():
		_onboarding_dismissed = true
		if _onboarding_panel != null:
			_onboarding_panel.visible = false
	)
	ob_hb.add_child(ob_skip)

	# Arcade Settings & Accessibility Modal
	_settings_modal = PanelContainer.new()
	_settings_modal.name = "SettingsModal"
	_settings_modal.set_anchors_preset(Control.PRESET_CENTER)
	_settings_modal.offset_left = -245.0
	_settings_modal.offset_right = 245.0
	_settings_modal.offset_top = -255.0
	_settings_modal.offset_bottom = 255.0
	_settings_modal.visible = false
	_settings_modal.z_index = 28
	_settings_modal.add_theme_stylebox_override("panel", _make_fantasy_modal_panel(46.0, 42.0))
	add_child(_settings_modal)

	var s_scroll := ScrollContainer.new()
	s_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	s_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_settings_modal.add_child(s_scroll)

	var svb := VBoxContainer.new()
	svb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	svb.add_theme_constant_override("separation", 10)
	s_scroll.add_child(svb)

	var s_head := HBoxContainer.new()
	s_head.add_theme_constant_override("separation", 8)
	svb.add_child(s_head)
	if _icon_settings != null:
		s_head.add_child(_make_icon_rect(_icon_settings, 24))
	var s_title := Label.new()
	s_title.text = "서재 설정 & 접근성"
	s_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s_title.add_theme_font_size_override("font_size", 18)
	s_title.add_theme_color_override("font_color", Color("#fde047"))
	s_head.add_child(s_title)
	var s_close := Button.new()
	_btn_settings_close = s_close
	s_close.text = "닫기 [ESC]"
	_style_arcade_btn(s_close, Color("#292524"), Color("#b88e44"), Color("#fef3c7"), 12)
	s_close.custom_minimum_size = Vector2(82, 30)
	s_close.pressed.connect(close_settings_modal)
	s_head.add_child(s_close)

	# Mute row
	var r_mute := HBoxContainer.new()
	r_mute.add_theme_constant_override("separation", 6)
	svb.add_child(r_mute)
	if _icon_sound != null:
		r_mute.add_child(_make_icon_rect(_icon_sound, 18))
	var l_mute := Label.new()
	l_mute.text = "전체 사운드 [M]"
	l_mute.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l_mute.add_theme_font_size_override("font_size", 14)
	l_mute.add_theme_color_override("font_color", Color("#fef3c7"))
	r_mute.add_child(l_mute)
	_btn_set_mute = Button.new()
	_btn_set_mute.custom_minimum_size = Vector2(116, 32)
	_btn_set_mute.pressed.connect(func():
		AudioManager.toggle_mute()
		_refresh_settings_modal()
	)
	r_mute.add_child(_btn_set_mute)

	# BGM Volume row
	var r_bgm := HBoxContainer.new()
	r_bgm.add_theme_constant_override("separation", 6)
	svb.add_child(r_bgm)
	var l_bgm_k := Label.new()
	l_bgm_k.text = "배경음악 (BGM)"
	l_bgm_k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l_bgm_k.add_theme_font_size_override("font_size", 14)
	l_bgm_k.add_theme_color_override("font_color", Color("#fef3c7"))
	r_bgm.add_child(l_bgm_k)
	var b_bgm_m := Button.new()
	b_bgm_m.text = "-"
	_style_arcade_btn(b_bgm_m, Color("#241b14"), Color("#b88e44"), Color("#fef3c7"), 14)
	b_bgm_m.custom_minimum_size = Vector2(34, 30)
	b_bgm_m.pressed.connect(func():
		SaveManager.set_bgm_volume(AudioManager.bgm_volume_scale - 0.1)
		_refresh_settings_modal()
	)
	r_bgm.add_child(b_bgm_m)
	_lbl_set_bgm = Label.new()
	_lbl_set_bgm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_set_bgm.custom_minimum_size = Vector2(52, 0)
	_lbl_set_bgm.add_theme_font_size_override("font_size", 14)
	_lbl_set_bgm.add_theme_color_override("font_color", Color("#fde047"))
	r_bgm.add_child(_lbl_set_bgm)
	var b_bgm_p := Button.new()
	b_bgm_p.text = "+"
	_style_arcade_btn(b_bgm_p, Color("#241b14"), Color("#b88e44"), Color("#fef3c7"), 14)
	b_bgm_p.custom_minimum_size = Vector2(34, 30)
	b_bgm_p.pressed.connect(func():
		SaveManager.set_bgm_volume(AudioManager.bgm_volume_scale + 0.1)
		_refresh_settings_modal()
	)
	r_bgm.add_child(b_bgm_p)

	# SFX Volume row
	var r_sfx := HBoxContainer.new()
	r_sfx.add_theme_constant_override("separation", 6)
	svb.add_child(r_sfx)
	var l_sfx_k := Label.new()
	l_sfx_k.text = "효과음 (SFX)"
	l_sfx_k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l_sfx_k.add_theme_font_size_override("font_size", 14)
	l_sfx_k.add_theme_color_override("font_color", Color("#fef3c7"))
	r_sfx.add_child(l_sfx_k)
	var b_sfx_m := Button.new()
	b_sfx_m.text = "-"
	_style_arcade_btn(b_sfx_m, Color("#241b14"), Color("#b88e44"), Color("#fef3c7"), 14)
	b_sfx_m.custom_minimum_size = Vector2(34, 30)
	b_sfx_m.pressed.connect(func():
		SaveManager.set_sfx_volume(AudioManager.sfx_volume_scale - 0.1)
		AudioManager.play_sfx("coin_clink", 1.0, -4.0)
		_refresh_settings_modal()
	)
	r_sfx.add_child(b_sfx_m)
	_lbl_set_sfx = Label.new()
	_lbl_set_sfx.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_set_sfx.custom_minimum_size = Vector2(52, 0)
	_lbl_set_sfx.add_theme_font_size_override("font_size", 14)
	_lbl_set_sfx.add_theme_color_override("font_color", Color("#fde047"))
	r_sfx.add_child(_lbl_set_sfx)
	var b_sfx_p := Button.new()
	b_sfx_p.text = "+"
	_style_arcade_btn(b_sfx_p, Color("#241b14"), Color("#b88e44"), Color("#fef3c7"), 14)
	b_sfx_p.custom_minimum_size = Vector2(34, 30)
	b_sfx_p.pressed.connect(func():
		SaveManager.set_sfx_volume(AudioManager.sfx_volume_scale + 0.1)
		AudioManager.play_sfx("coin_clink", 1.0, -4.0)
		_refresh_settings_modal()
	)
	r_sfx.add_child(b_sfx_p)

	# Reduce Flashing / Screen Shake Accessibility row
	var r_fl := HBoxContainer.new()
	svb.add_child(r_fl)
	var l_fl := Label.new()
	l_fl.text = "번쩍임·흔들림 완화"
	l_fl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l_fl.add_theme_font_size_override("font_size", 14)
	l_fl.add_theme_color_override("font_color", Color("#fef3c7"))
	r_fl.add_child(l_fl)
	_btn_set_flash = Button.new()
	_btn_set_flash.custom_minimum_size = Vector2(116, 32)
	_btn_set_flash.pressed.connect(func():
		SaveManager.set_reduce_flashing(not SaveManager.get_reduce_flashing())
		_refresh_settings_modal()
	)
	r_fl.add_child(_btn_set_flash)

	# Career Stats Summary box
	var stats_box := PanelContainer.new()
	stats_box.add_theme_stylebox_override("panel", _make_brass_panel(Color(0.11, 0.085, 0.06, 0.92), Color("#854d0e"), 8))
	svb.add_child(stats_box)
	_lbl_set_stats = Label.new()
	_lbl_set_stats.add_theme_font_size_override("font_size", 12)
	_lbl_set_stats.add_theme_color_override("font_color", Color("#fef3c7"))
	_lbl_set_stats.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stats_box.add_child(_lbl_set_stats)

	# Save Code Export / Import (PC <-> Mobile transfer & backup)
	var sc_lbl := Label.new()
	sc_lbl.text = "◆ 세이브 코드 백업 / 복원 (PC · 모바일 이동)"
	sc_lbl.add_theme_font_size_override("font_size", 13)
	sc_lbl.add_theme_color_override("font_color", Color("#fcd34d"))
	svb.add_child(sc_lbl)

	_le_save_code = LineEdit.new()
	_le_save_code.name = "SaveCodeInput"
	_le_save_code.placeholder_text = "INCLAW1:... 세이브 코드 붙여넣기"
	_le_save_code.custom_minimum_size = Vector2(0, 32)
	_le_save_code.add_theme_font_size_override("font_size", 12)
	_le_save_code.add_theme_color_override("font_color", Color("#fef3c7"))
	_le_save_code.add_theme_stylebox_override("normal", _make_brass_panel(Color(0.05, 0.04, 0.03, 0.95), Color("#a16207"), 6))
	svb.add_child(_le_save_code)

	var sc_row := HBoxContainer.new()
	sc_row.add_theme_constant_override("separation", 8)
	svb.add_child(sc_row)

	var btn_exp := Button.new()
	btn_exp.text = "코드 복사 (백업)"
	btn_exp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_exp.custom_minimum_size = Vector2(0, 32)
	_style_arcade_btn(btn_exp, Color("#1e3a5f"), Color("#38bdf8"), Color("#e0f2fe"), 13)
	btn_exp.pressed.connect(_on_export_save_code_pressed)
	sc_row.add_child(btn_exp)

	var btn_imp := Button.new()
	btn_imp.text = "코드 불러오기"
	btn_imp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_imp.custom_minimum_size = Vector2(0, 32)
	_style_arcade_btn(btn_imp, Color("#14532d"), Color("#4ade80"), Color("#dcfce7"), 13)
	btn_imp.pressed.connect(_on_import_save_code_pressed)
	sc_row.add_child(btn_imp)

	# Hotkey Quick Guide
	var hk_lbl := Label.new()
	hk_lbl.text = "단축키: [WASD/방향키] 이동 · [SPACE] 내리기/브레이크 · [E] 툭 치기 · [R] 흔들기\n[V] 시점 · [U] 개조 · [P] 확장 · [M] 음소거 · [ESC] 닫기"
	hk_lbl.add_theme_font_size_override("font_size", 11)
	hk_lbl.add_theme_color_override("font_color", Color("#a8a29e"))
	hk_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	svb.add_child(hk_lbl)

	# Playtest Ring-by-Ring QA Balance Stepper (keeps normal HUD 100% uncluttered)
	var qa_card := PanelContainer.new()
	qa_card.add_theme_stylebox_override("panel", _make_brass_panel(Color(0.07, 0.06, 0.14, 0.94), Color("#c084fc"), 8))
	svb.add_child(qa_card)

	var qav := VBoxContainer.new()
	qav.add_theme_constant_override("separation", 6)
	qa_card.add_child(qav)

	var qa_hdr := Label.new()
	qa_hdr.text = "✦ 밸런스 단계별 테스트 (Ring 순차 해금 QA)"
	qa_hdr.add_theme_font_size_override("font_size", 13)
	qa_hdr.add_theme_color_override("font_color", Color("#e9d5ff"))
	qav.add_child(qa_hdr)

	_lbl_qa_stats = Label.new()
	_lbl_qa_stats.add_theme_font_size_override("font_size", 11)
	_lbl_qa_stats.add_theme_color_override("font_color", Color("#cbd5e1"))
	_lbl_qa_stats.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	qav.add_child(_lbl_qa_stats)

	var qa_res_row := HBoxContainer.new()
	qa_res_row.add_theme_constant_override("separation", 6)
	qav.add_child(qa_res_row)

	var btn_qa_coins := Button.new()
	btn_qa_coins.text = "+2,000 코인 · +30 고철"
	btn_qa_coins.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_qa_coins.custom_minimum_size = Vector2(0, 30)
	_style_arcade_btn(btn_qa_coins, Color(0.18, 0.13, 0.05, 0.95), Color("#d4a23c"), Color("#fef08a"), 11)
	btn_qa_coins.pressed.connect(func():
		IncrementalState.coins += 2000
		IncrementalState.scrap += 30
		IncrementalState.run_coins += 2000
		_refresh_settings_modal()
		_rebuild_upgrade_list()
		_show_toast("QA: +2,000 코인 · +30 고철 지급!", Color("#fde047"))
	)
	qa_res_row.add_child(btn_qa_coins)

	var btn_qa_clr := Button.new()
	btn_qa_clr.text = "개조 0 초기화"
	btn_qa_clr.custom_minimum_size = Vector2(104, 30)
	_style_arcade_btn(btn_qa_clr, Color("#291518"), Color("#f87171"), Color("#fecaca"), 11)
	btn_qa_clr.pressed.connect(func():
		IncrementalState.upgrade_levels.clear()
		IncrementalState.unlocked_evolutions.clear()
		EventBus.upgrade_purchased.emit("qa_reset", 0)
		_refresh_settings_modal()
		_rebuild_upgrade_list()
		_show_toast("QA: 모든 개조 노드를 Lv.0으로 초기화했습니다.", Color("#fca5a5"))
	)
	qa_res_row.add_child(btn_qa_clr)

	var qa_ring_row := HBoxContainer.new()
	qa_ring_row.add_theme_constant_override("separation", 5)
	qav.add_child(qa_ring_row)
	for r_idx in [1, 2, 3, 4]:
		var rb := Button.new()
		rb.text = "Ring %d" % r_idx if r_idx < 4 else "Ring 4 ★"
		rb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rb.custom_minimum_size = Vector2(0, 30)
		_style_arcade_btn(rb, Color(0.14, 0.09, 0.24, 0.95), Color("#a855f7") if r_idx < 4 else Color("#fde047"), Color("#f5d0fe") if r_idx < 4 else Color("#fef08a"), 11)
		var target_ring: int = r_idx
		rb.pressed.connect(func():
			_qa_unlock_up_to_ring(target_ring)
		)
		qa_ring_row.add_child(rb)

	# 2-Step Safe Save Reset button
	_btn_set_reset = Button.new()
	_btn_set_reset.custom_minimum_size = Vector2(0, 36)
	_btn_set_reset.pressed.connect(_on_settings_reset_pressed)
	svb.add_child(_btn_set_reset)


func _build_upgrade_modal() -> void:
	_upgrade_modal = PanelContainer.new()
	_upgrade_modal.set_anchors_preset(Control.PRESET_CENTER)
	_upgrade_modal.visible = false
	_upgrade_modal.z_index = 22
	_upgrade_modal.add_theme_stylebox_override("panel", _make_fantasy_modal_panel(36.0, 34.0))
	add_child(_upgrade_modal)

	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 8)
	_upgrade_modal.add_child(root_v)

	# Row 1: Header (Icon + Title + Resources + Buy All + Close)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 8)
	root_v.add_child(header)
	if _icon_upgrade != null:
		header.add_child(_make_icon_rect(_icon_upgrade, 24))
	_upgrade_title_lbl = Label.new()
	_upgrade_title_lbl.text = "마법 집게 개조 트리"
	_upgrade_title_lbl.add_theme_font_size_override("font_size", 19)
	_upgrade_title_lbl.add_theme_color_override("font_color", Color("#fcd34d"))
	_upgrade_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(_upgrade_title_lbl)

	_upgrade_res_lbl = Label.new()
	_upgrade_res_lbl.text = "0 코인 · 0 고철"
	_upgrade_res_lbl.add_theme_font_size_override("font_size", 13)
	_upgrade_res_lbl.add_theme_color_override("font_color", Color("#fde68a"))
	header.add_child(_upgrade_res_lbl)

	_btn_buy_all_upg = Button.new()
	_btn_buy_all_upg.name = "BuyAllAffordableButton"
	_btn_buy_all_upg.text = "★ 일괄 개조"
	_style_arcade_btn(_btn_buy_all_upg, Color("#14532d"), Color("#4ade80"), Color("#dcfce7"), 13)
	if _icon_buy_all != null:
		_set_btn_png_icon(_btn_buy_all_upg, _icon_buy_all, 16)
	_btn_buy_all_upg.pressed.connect(func():
		var n: int = IncrementalState.buy_all_affordable_upgrades()
		if n > 0:
			AudioManager.play_sfx("jackpot", 1.12, -3.0)
			_show_toast("★ 일괄 개조 완료! %d개 업그레이드 적용!" % n, Color("#4ade80"))
			_rebuild_upgrade_list()
	)
	header.add_child(_btn_buy_all_upg)

	var close_btn := Button.new()
	_btn_upg_close = close_btn
	close_btn.text = "닫기 [ESC]"
	_style_arcade_btn(close_btn, Color("#3a2614"), Color("#f59e0b"), Color("#fef3c7"), 14)
	close_btn.pressed.connect(toggle_upgrade_modal)
	header.add_child(close_btn)

	# Row 2: Clean 3-Mode Tabs (✦ 별자리 트리 | ★ 점포 확장 | ◆ 도감)
	var mode_tabs := HBoxContainer.new()
	mode_tabs.add_theme_constant_override("separation", 6)
	root_v.add_child(mode_tabs)

	_btn_tree_tab = Button.new()
	_btn_tree_tab.text = "✦ 별자리 트리"
	_btn_tree_tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_tree_tab.custom_minimum_size = Vector2(0, 34)
	_btn_tree_tab.clip_text = true
	_style_arcade_btn(_btn_tree_tab, Color("#451a03"), Color("#fde047"), Color("#fef08a"), 14)
	if _icon_upgrade != null:
		_set_btn_png_icon(_btn_tree_tab, _icon_upgrade, 18)
	_btn_tree_tab.pressed.connect(func():
		_selected_cat = "tree"
		_rebuild_upgrade_list()
	)
	mode_tabs.add_child(_btn_tree_tab)

	_btn_prestige_tab = Button.new()
	_btn_prestige_tab.text = "★ 점포 확장"
	_btn_prestige_tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_prestige_tab.custom_minimum_size = Vector2(0, 34)
	_btn_prestige_tab.clip_text = true
	_style_arcade_btn(_btn_prestige_tab, Color("#2e1065"), Color("#c084fc"), Color("#f5d0fe"), 14)
	if _icon_prestige != null:
		_set_btn_png_icon(_btn_prestige_tab, _icon_prestige, 18)
	_btn_prestige_tab.pressed.connect(func():
		_selected_cat = "prestige"
		_rebuild_upgrade_list()
	)
	mode_tabs.add_child(_btn_prestige_tab)

	_btn_collection_tab = Button.new()
	_btn_collection_tab.text = "◆ 도감"
	_btn_collection_tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_collection_tab.custom_minimum_size = Vector2(0, 34)
	_btn_collection_tab.clip_text = true
	_style_arcade_btn(_btn_collection_tab, Color("#1e293b"), Color("#38bdf8"), Color("#e0f2fe"), 14)
	if _icon_trophy != null:
		_set_btn_png_icon(_btn_collection_tab, _icon_trophy, 18)
	_btn_collection_tab.pressed.connect(func():
		_selected_cat = "collection"
		_rebuild_upgrade_list()
	)
	mode_tabs.add_child(_btn_collection_tab)

	# Keep hidden legacy category grid reference null-safe
	_upgrade_tabs_grid = null

	# Row 3A: Arcane Constellation Node-Tree Split (Canvas + Inspector)
	_tree_split = BoxContainer.new()
	_tree_split.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tree_split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_tree_split.add_theme_constant_override("separation", 8)
	root_v.add_child(_tree_split)

	var canvas_holder := Control.new()
	canvas_holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	canvas_holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	canvas_holder.size_flags_stretch_ratio = 2.45
	_tree_split.add_child(canvas_holder)

	_tree_canvas = ArcaneUpgradeTreeCanvas.new()
	_tree_canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tree_canvas.node_selected.connect(func(_nid: String, _is_evo: bool):
		_refresh_tree_inspector()
	)
	_tree_canvas.node_buy_requested.connect(func(nid: String):
		_buy_selected_tree_node(nid)
	)
	canvas_holder.add_child(_tree_canvas)

	# Floating compact controls ([안개/전체] | - | ◎ | +) at top-right of constellation canvas
	var zoom_row := HBoxContainer.new()
	zoom_row.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	zoom_row.offset_left = -182.0
	zoom_row.offset_right = -8.0
	zoom_row.offset_top = 8.0
	zoom_row.offset_bottom = 36.0
	zoom_row.add_theme_constant_override("separation", 4)
	canvas_holder.add_child(zoom_row)

	_btn_fog_toggle = Button.new()
	_btn_fog_toggle.text = "안개 ON"
	_btn_fog_toggle.custom_minimum_size = Vector2(64, 28)
	_style_arcade_btn(_btn_fog_toggle, Color(0.14, 0.10, 0.24, 0.90), Color("#c084fc"), Color("#e9d5ff"), 11)
	_btn_fog_toggle.pressed.connect(func():
		var is_fog: bool = _tree_canvas.toggle_fog_mode()
		_btn_fog_toggle.text = "안개 ON" if is_fog else "전체 보기"
		if is_fog:
			_style_arcade_btn(_btn_fog_toggle, Color(0.14, 0.10, 0.24, 0.90), Color("#c084fc"), Color("#e9d5ff"), 11)
		else:
			_style_arcade_btn(_btn_fog_toggle, Color(0.18, 0.13, 0.06, 0.90), Color("#d4a23c"), Color("#fef08a"), 11)
	)
	zoom_row.add_child(_btn_fog_toggle)
	for zspec in [["-", -0.14], ["◎", 0.0], ["+", 0.14]]:
		var zb := Button.new()
		zb.text = String(zspec[0])
		zb.custom_minimum_size = Vector2(30, 28)
		_style_arcade_btn(zb, Color(0.10, 0.07, 0.16, 0.88), Color("#b88e44"), Color("#fef08a"), 13)
		var dv: float = float(zspec[1])
		zb.pressed.connect(func():
			if absf(dv) < 0.01:
				_tree_canvas.reset_view(_is_portrait_ui())
			else:
				_tree_canvas.adjust_zoom(dv)
		)
		zoom_row.add_child(zb)

	# Inspector Panel (Pinned Bottom on Mobile, Pinned Right on PC)
	_tree_inspector_panel = PanelContainer.new()
	_tree_inspector_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tree_inspector_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_tree_inspector_panel.size_flags_stretch_ratio = 1.0
	_tree_inspector_panel.add_theme_stylebox_override("panel", _make_brass_panel(Color(0.11, 0.08, 0.05, 0.96), Color("#d4a23c"), 10))
	_tree_split.add_child(_tree_inspector_panel)

	_insp_body_box = BoxContainer.new()
	_insp_body_box.add_theme_constant_override("separation", 8)
	_tree_inspector_panel.add_child(_insp_body_box)

	var icon_frame := PanelContainer.new()
	icon_frame.custom_minimum_size = Vector2(58, 58)
	icon_frame.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	icon_frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icon_frame.add_theme_stylebox_override("panel", _make_brass_panel(Color("#1e150b"), Color("#fde047"), 8))
	_insp_body_box.add_child(icon_frame)

	_insp_icon = TextureRect.new()
	_insp_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_insp_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_insp_icon.custom_minimum_size = Vector2(44, 44)
	icon_frame.add_child(_insp_icon)

	var text_col := VBoxContainer.new()
	text_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	text_col.add_theme_constant_override("separation", 4)
	_insp_body_box.add_child(text_col)

	_insp_title_lbl = Label.new()
	_insp_title_lbl.add_theme_font_size_override("font_size", 15)
	_insp_title_lbl.add_theme_color_override("font_color", Color("#fde047"))
	_insp_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_col.add_child(_insp_title_lbl)

	_insp_prereq_lbl = Label.new()
	_insp_prereq_lbl.add_theme_font_size_override("font_size", 11)
	_insp_prereq_lbl.add_theme_color_override("font_color", Color("#86efac"))
	_insp_prereq_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_col.add_child(_insp_prereq_lbl)

	_insp_desc_lbl = Label.new()
	_insp_desc_lbl.add_theme_font_size_override("font_size", 12)
	_insp_desc_lbl.add_theme_color_override("font_color", Color("#e7e5e4"))
	_insp_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_insp_desc_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	text_col.add_child(_insp_desc_lbl)

	_insp_cost_lbl = Label.new()
	_insp_cost_lbl.add_theme_font_size_override("font_size", 12)
	_insp_cost_lbl.add_theme_color_override("font_color", Color("#fcd34d"))
	text_col.add_child(_insp_cost_lbl)

	_insp_buy_btn = Button.new()
	_insp_buy_btn.text = "개조하기"
	_insp_buy_btn.custom_minimum_size = Vector2(118, 48)
	_insp_buy_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_style_arcade_btn(_insp_buy_btn, Color("#7f1d1d"), Color("#fde047"), Color("#fef9c3"), 15)
	_insp_buy_btn.pressed.connect(func():
		if _tree_canvas != null and not _tree_canvas.selected_is_evo:
			_buy_selected_tree_node(_tree_canvas.selected_id)
	)
	_insp_body_box.add_child(_insp_buy_btn)

	_insp_summary_box = PanelContainer.new()
	_insp_summary_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_insp_summary_box.add_theme_stylebox_override("panel", _make_brass_panel(Color(0.07, 0.05, 0.11, 0.88), Color(0.55, 0.43, 0.22, 0.72), 8))
	_insp_body_box.add_child(_insp_summary_box)

	_insp_summary_lbl = Label.new()
	_insp_summary_lbl.add_theme_font_size_override("font_size", 11)
	_insp_summary_lbl.add_theme_color_override("font_color", Color("#cbd5e1"))
	_insp_summary_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_insp_summary_box.add_child(_insp_summary_lbl)

	# Row 3B: Scroll List for Prestige & Collection tabs
	_upgrade_scroll = ScrollContainer.new()
	_upgrade_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_upgrade_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_upgrade_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_upgrade_scroll.visible = false
	root_v.add_child(_upgrade_scroll)

	_upgrade_list_box = VBoxContainer.new()
	_upgrade_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_upgrade_list_box.add_theme_constant_override("separation", 10)
	_upgrade_scroll.add_child(_upgrade_list_box)


func _buy_selected_tree_node(uid: String) -> void:
	if IncrementalState.buy_upgrade(uid):
		AudioManager.play_sfx("upgrade", 1.08, -4.0)
		if _tree_canvas != null:
			_tree_canvas.trigger_purchase_vfx(uid)
		var udef: Dictionary = UpgradeTreeData.get_upgrade_def(uid)
		_show_toast("★ %s Lv.%d 개조 완료!" % [String(udef.get("name", uid)), IncrementalState.get_upgrade_level(uid)], Color("#fde047"))
		_rebuild_upgrade_list()


func _refresh_tree_inspector() -> void:
	if _tree_canvas == null or _insp_title_lbl == null:
		return
	var sid: String = _tree_canvas.selected_id
	if _tree_canvas.selected_is_evo:
		var edef: Dictionary = ClawEvolutionData.get_evolution(sid)
		var unlocked: bool = IncrementalState.has_evolution(sid)
		_insp_icon.texture = _icon_prestige if _icon_prestige != null else _icon_upgrade
		_insp_title_lbl.text = "★ 진화: %s" % String(edef.get("name", sid))
		var ra: String = String(edef.get("req_a", ""))
		var rb: String = String(edef.get("req_b", ""))
		var na: String = String(UpgradeTreeData.get_upgrade_def(ra).get("name", ra))
		var nb: String = String(UpgradeTreeData.get_upgrade_def(rb).get("name", rb))
		_insp_prereq_lbl.text = "✓ 진화 각성 완료!" if unlocked else "필요: %s Lv.%d + %s Lv.%d" % [na, int(edef.get("req_a_lv", 2)), nb, int(edef.get("req_b_lv", 2))]
		_insp_prereq_lbl.add_theme_color_override("font_color", Color("#4ade80") if unlocked else Color("#fbbf24"))
		_insp_desc_lbl.text = String(edef.get("desc", ""))
		_insp_cost_lbl.text = "두 선행 개조 달성 시 자동 각성"
		_insp_buy_btn.text = "각성 완료" if unlocked else "조건 미달"
		_insp_buy_btn.disabled = true
		_style_arcade_btn(_insp_buy_btn, Color("#14532d") if unlocked else Color("#1c1917"), Color("#4ade80") if unlocked else Color("#57534e"), Color("#dcfce7") if unlocked else Color("#a8a29e"), 14)
		_refresh_tree_summary()
		return

	var u: Dictionary = UpgradeTreeData.get_upgrade_def(sid)
	if u.is_empty():
		u = UpgradeTreeData.UPGRADES[0]
		sid = String(u["id"])
		_tree_canvas.selected_id = sid
	var lv: int = IncrementalState.get_upgrade_level(sid)
	var max_lv: int = int(u["max_level"])
	var cost: Dictionary = UpgradeTreeData.get_cost(sid, lv)
	var prereq_id: String = String(u.get("prereq", ""))
	var prereq_ok: bool = IncrementalState.is_prereq_met(sid)
	var can_buy: bool = IncrementalState.can_buy_upgrade(sid)
	var cid: String = String(u.get("category", "torque"))

	_insp_icon.texture = _cat_icons.get(cid, _icon_upgrade) as Texture2D
	_insp_title_lbl.text = "%s (Lv.%d/%d)" % [String(u["name"]), lv, max_lv]
	if prereq_id.is_empty():
		_insp_prereq_lbl.text = "✦ 기본 코어 연결 노드"
		_insp_prereq_lbl.add_theme_color_override("font_color", Color("#93c5fd"))
	else:
		var req_name: String = String(UpgradeTreeData.get_upgrade_def(prereq_id).get("name", prereq_id))
		if prereq_ok:
			_insp_prereq_lbl.text = "✓ 선행 [%s] 달성" % req_name
			_insp_prereq_lbl.add_theme_color_override("font_color", Color("#4ade80"))
		else:
			_insp_prereq_lbl.text = "잠김 · 선행 [%s Lv.1] 필요" % req_name
			_insp_prereq_lbl.add_theme_color_override("font_color", Color("#f87171"))

	var desc_txt: String = String(u["desc"])
	var evos: Array[Dictionary] = ClawEvolutionData.get_recipes_for_upgrade(sid)
	if not evos.is_empty():
		desc_txt += "
◆ 진화 연계: %s" % String(evos[0]["name"])
	_insp_desc_lbl.text = desc_txt

	if lv >= max_lv:
		_insp_cost_lbl.text = "최대 레벨 달성 (MAX)"
		_insp_buy_btn.text = "MAX"
		_insp_buy_btn.disabled = true
		_style_arcade_btn(_insp_buy_btn, Color("#713f12"), Color("#fde047"), Color("#fef08a"), 15)
	else:
		var c_str: String = "%d 코인" % int(cost["coins"])
		if int(cost["scrap"]) > 0:
			c_str += " · %d 고철" % int(cost["scrap"])
		_insp_cost_lbl.text = "개조 비용: %s" % c_str
		_insp_buy_btn.text = "개조하기" if can_buy else ("잠김" if not prereq_ok else "재화 부족")
		_insp_buy_btn.disabled = not can_buy
		if can_buy:
			_style_arcade_btn(_insp_buy_btn, Color("#991b1b"), Color("#fde047"), Color("#fef9c3"), 15)
		else:
			_style_arcade_btn(_insp_buy_btn, Color("#1c1917"), Color("#57534e"), Color("#a8a29e"), 14)
	_refresh_tree_summary()


func _refresh_tree_summary() -> void:
	if _insp_summary_lbl == null:
		return
	var all_u: Array[Dictionary] = UpgradeTreeData.get_all_upgrades()
	var unlocked_nodes: int = 0
	var total_lv: int = 0
	var cat_unlocked: Dictionary = {}
	var cat_totals: Dictionary = {}
	for u in all_u:
		var cid: String = String(u.get("category", "torque"))
		cat_totals[cid] = int(cat_totals.get(cid, 0)) + 1
		var ulv: int = IncrementalState.get_upgrade_level(String(u["id"]))
		if ulv > 0:
			unlocked_nodes += 1
			total_lv += ulv
			cat_unlocked[cid] = int(cat_unlocked.get(cid, 0)) + 1
	var evo_cnt: int = IncrementalState.unlocked_evolutions.size()
	var lines: PackedStringArray = PackedStringArray()
	lines.append("✦ 성좌 개조 현황  %d/%d 노드  ·  진화 %d/3" % [unlocked_nodes, all_u.size(), evo_cnt])
	var pairs := [
		["torque", "토크"], ["prongs", "갈퀴"], ["special", "특수"],
		["mobility", "기동"], ["chute", "배출"], ["auto", "자동"],
	]
	lines.append("  %s %d/%d   %s %d/%d   %s %d/%d" % [
		pairs[0][1], int(cat_unlocked.get("torque", 0)), int(cat_totals.get("torque", 0)),
		pairs[1][1], int(cat_unlocked.get("prongs", 0)), int(cat_totals.get("prongs", 0)),
		pairs[2][1], int(cat_unlocked.get("special", 0)), int(cat_totals.get("special", 0)),
	])
	lines.append("  %s %d/%d   %s %d/%d   %s %d/%d" % [
		pairs[3][1], int(cat_unlocked.get("mobility", 0)), int(cat_totals.get("mobility", 0)),
		pairs[4][1], int(cat_unlocked.get("chute", 0)), int(cat_totals.get("chute", 0)),
		pairs[5][1], int(cat_unlocked.get("auto", 0)), int(cat_totals.get("auto", 0)),
	])
	_insp_summary_lbl.text = "\n".join(lines)

func _build_double_banner() -> void:
	_double_banner = PanelContainer.new()
	_double_banner.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_double_banner.offset_left = -270.0
	_double_banner.offset_right = 270.0
	_double_banner.offset_top = 86.0
	_double_banner.offset_bottom = 122.0
	_double_banner.visible = false
	_double_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_double_banner_sb = _make_brass_panel(Color(0.32, 0.06, 0.08, 0.94), Color("#fde047"), 10)
	_double_banner.add_theme_stylebox_override("panel", _double_banner_sb)
	add_child(_double_banner)

	_double_banner_lbl = Label.new()
	_double_banner_lbl.text = "★ 더블 업 도전 — 마지막 1회!"
	_double_banner_lbl.add_theme_font_size_override("font_size", 14)
	_double_banner_lbl.add_theme_color_override("font_color", Color("#fef08a"))
	_double_banner_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_double_banner_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_double_banner_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_double_banner.add_child(_double_banner_lbl)


func _build_shift_summary_modal() -> void:
	_shift_modal = PanelContainer.new()
	_shift_modal.set_anchors_preset(Control.PRESET_CENTER)
	_shift_modal.offset_left = -315.0
	_shift_modal.offset_right = 315.0
	_shift_modal.offset_top = -270.0
	_shift_modal.offset_bottom = 270.0
	_shift_modal.visible = false
	_shift_modal.z_index = 24
	_shift_modal.add_theme_stylebox_override("panel", _make_fantasy_modal_panel(46.0, 42.0))
	add_child(_shift_modal)

	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_shift_modal.add_child(scroll)

	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 10)
	scroll.add_child(v)

	var sh_head := HBoxContainer.new()
	sh_head.alignment = BoxContainer.ALIGNMENT_CENTER
	sh_head.add_theme_constant_override("separation", 8)
	v.add_child(sh_head)
	if _icon_double_up != null:
		sh_head.add_child(_make_icon_rect(_icon_double_up, 26))
	_shift_title_lbl = Label.new()
	_shift_title_lbl.text = "교대 정산 완료"
	_shift_title_lbl.add_theme_font_size_override("font_size", 21)
	_shift_title_lbl.add_theme_color_override("font_color", Color("#fcd34d"))
	_shift_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_shift_title_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
	sh_head.add_child(_shift_title_lbl)

	_shift_summary_lbl = Label.new()
	_shift_summary_lbl.add_theme_font_size_override("font_size", 15)
	_shift_summary_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(_shift_summary_lbl)

	_synergy_header_lbl = Label.new()
	_synergy_header_lbl.text = "◆ 다음 교대 물리 시너지 모듈 선택 (3택 1)"
	_synergy_header_lbl.add_theme_font_size_override("font_size", 14)
	_synergy_header_lbl.add_theme_color_override("font_color", Color("#38bdf8"))
	_synergy_header_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_synergy_header_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(_synergy_header_lbl)

	_synergy_card_row = GridContainer.new()
	_synergy_card_row.columns = 3
	_synergy_card_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_synergy_card_row.add_theme_constant_override("h_separation", 8)
	_synergy_card_row.add_theme_constant_override("v_separation", 8)
	v.add_child(_synergy_card_row)

	_btn_synergy_skip = Button.new()
	_btn_synergy_skip.text = "시너지 모듈 미장착 (스킵)"
	_btn_synergy_skip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_synergy_skip.custom_minimum_size = Vector2(0, 36)
	_style_arcade_btn(_btn_synergy_skip, Color("#1c1917"), Color("#78716c"), Color("#d6d3d1"), 13)
	_btn_synergy_skip.pressed.connect(func():
		if IncrementalState.select_next_synergy(""):
			_update_synergy_card_styles("")
	)
	v.add_child(_btn_synergy_skip)

	_btn_double_or_nothing = Button.new()
	_btn_double_or_nothing.text = "★ 1회 더블 업 도박! (성공 +100% / 실패 -75%)"
	_btn_double_or_nothing.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_double_or_nothing.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_btn_double_or_nothing.custom_minimum_size = Vector2(0, 54)
	_style_arcade_btn(_btn_double_or_nothing, Color("#7f1d1d"), Color("#fde047"), Color("#fef08a"), 15)
	if _icon_double_up != null:
		_set_btn_png_icon(_btn_double_or_nothing, _icon_double_up, 24)
	_btn_double_or_nothing.pressed.connect(func():
		if IncrementalState.start_double_or_nothing():
			_shift_modal.visible = false
			_sync_modal_ux_state()
			_spawn_floating_popup("★ 더블 업 도전! 마지막 1회!", Color("#fde047"), 26)
	)
	v.add_child(_btn_double_or_nothing)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 10)
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(btn_row)

	_btn_open_upg_shift = Button.new()
	_btn_open_upg_shift.text = "기계 개조하기"
	_btn_open_upg_shift.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_open_upg_shift.custom_minimum_size = Vector2(150, 48)
	_style_arcade_btn(_btn_open_upg_shift, Color("#3a2614"), Color("#f59e0b"), Color("#fde047"), 15)
	if _icon_upgrade != null:
		_set_btn_png_icon(_btn_open_upg_shift, _icon_upgrade, 20)
	_btn_open_upg_shift.pressed.connect(func():
		_shift_modal.visible = false
		IncrementalState.is_shift_summary_open = false
		toggle_upgrade_modal()
	)
	btn_row.add_child(_btn_open_upg_shift)

	_btn_next_shift = Button.new()
	_btn_next_shift.text = "다음 교대 시작"
	_btn_next_shift.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_next_shift.custom_minimum_size = Vector2(160, 48)
	_style_arcade_btn(_btn_next_shift, Color("#14532d"), Color("#4ade80"), Color("#dcfce7"), 15)
	_btn_next_shift.pressed.connect(func():
		_shift_modal.visible = false
		_sync_modal_ux_state()
		IncrementalState.start_new_shift(true)
	)
	btn_row.add_child(_btn_next_shift)



func _build_offline_modal() -> void:
	_offline_modal = PanelContainer.new()
	_offline_modal.set_anchors_preset(Control.PRESET_CENTER)
	_offline_modal.offset_left = -245.0
	_offline_modal.offset_right = 245.0
	_offline_modal.offset_top = -145.0
	_offline_modal.offset_bottom = 145.0
	_offline_modal.visible = false
	_offline_modal.z_index = 26
	_offline_modal.add_theme_stylebox_override("panel", _make_fantasy_modal_panel(46.0, 42.0))
	add_child(_offline_modal)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	_offline_modal.add_child(v)

	var off_head := HBoxContainer.new()
	off_head.alignment = BoxContainer.ALIGNMENT_CENTER
	off_head.add_theme_constant_override("separation", 8)
	v.add_child(off_head)
	if _icon_offline != null:
		off_head.add_child(_make_icon_rect(_icon_offline, 28))
	var title := Label.new()
	title.text = "오프라인 진열장 수익 정산"
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color("#fde047"))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	off_head.add_child(title)

	_offline_body_lbl = Label.new()
	_offline_body_lbl.add_theme_font_size_override("font_size", 15)
	_offline_body_lbl.add_theme_color_override("font_color", Color("#fef3c7"))
	_offline_body_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_offline_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(_offline_body_lbl)

	_offline_claim_btn = Button.new()
	_offline_claim_btn.text = "금화 수령하기"
	_offline_claim_btn.custom_minimum_size = Vector2(260, 48)
	_style_arcade_btn(_offline_claim_btn, Color("#14532d"), Color("#fde047"), Color("#fef08a"), 16)
	if _icon_coin != null:
		_set_btn_png_icon(_offline_claim_btn, _icon_coin, 22)
	_offline_claim_btn.pressed.connect(func():
		var gained: float = IncrementalState.claim_offline_earnings()
		_offline_modal.visible = false
		_sync_modal_ux_state()
		if gained > 0.0:
			_spawn_floating_popup("★ 오프라인 수익 +%d 금화!" % int(gained), Color("#fde047"), 26)
	)
	v.add_child(_offline_claim_btn)


func _show_offline_modal(report: Dictionary) -> void:
	if _offline_modal == null or report.is_empty():
		return
	var sec: int = int(report.get("elapsed_sec", 0))
	var hrs: int = int(sec / 3600)
	var mins: int = int((sec % 3600) / 60)
	var dur_str: String = ("%d시간 %d분" % [hrs, mins]) if hrs > 0 else ("%d분" % maxi(1, mins))
	var cap_note: String = " (최대 8시간 상한)" if bool(report.get("capped", false)) else ""
	var eff_pct: int = int(roundf(float(report.get("efficiency", 0.65)) * 100.0))
	var auto_note: String = " [오토 AI 보너스!]" if bool(report.get("has_auto_bonus", false)) else ""
	var earned: int = int(report.get("coins_earned", 0.0))
	_offline_body_lbl.text = "자리를 비운 시간: %s%s\n진열장 패시브: +%.1f 금화/초 · 오프라인 효율 %d%%%s\n\n누적 정산 금화: +%d 금화" % [
		dur_str,
		cap_note,
		float(report.get("cps", 0.0)),
		eff_pct,
		auto_note,
		earned,
	]
	_offline_claim_btn.text = "+%d 금화 수령하기" % earned
	_offline_modal.visible = true
	_sync_modal_ux_state(_offline_claim_btn)

func _move_node_to_parent(node: Control, target_parent: Node) -> void:
	if node == null or target_parent == null or node.get_parent() == target_parent:
		return
	var cur_p: Node = node.get_parent()
	if cur_p != null:
		cur_p.remove_child(node)
	target_parent.add_child(node)


func _apply_responsive_layout(override_vp: Vector2 = Vector2.ZERO) -> void:
	var vp: Vector2 = override_vp if (override_vp.x > 0.0 and override_vp.y > 0.0) else get_viewport().get_visible_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		return
	var is_portrait: bool = vp.y > vp.x
	var is_narrow: bool = vp.x < 780.0
	var compact_ctrl: bool = is_portrait or vp.x < 720.0 or DisplayServer.is_touchscreen_available()
	_is_compact_controls = compact_ctrl

	# --- Top Bar: Wizard Tower Study (Portrait 430x932 <=25% UI vs PC 1280x720) ---
	if _top_bar != null:
		if is_portrait:
			var top_empty := StyleBoxEmpty.new()
			top_empty.content_margin_left = 6
			top_empty.content_margin_right = 8
			top_empty.content_margin_top = 6
			top_empty.content_margin_bottom = 2
			_top_bar.add_theme_stylebox_override("panel", top_empty)
		else:
			var top_sb := _make_brass_panel(Color(0.06, 0.045, 0.034, 0.92), Color("#d4a23c"), 0)
			top_sb.border_width_left = 0; top_sb.border_width_right = 0; top_sb.border_width_top = 0; top_sb.border_width_bottom = 2
			top_sb.shadow_size = 0
			top_sb.content_margin_left = 14
			top_sb.content_margin_right = 14
			top_sb.content_margin_top = 6
			top_sb.content_margin_bottom = 6
			_top_bar.add_theme_stylebox_override("panel", top_sb)
	if _top_outer != null:
		_top_outer.add_theme_constant_override("separation", 4 if is_portrait else 0)
	if _title_lbl != null:
		_title_lbl.visible = false
	if _top_p_stats != null:
		_top_p_stats.visible = false
	if _top_row2 != null:
		_top_row2.visible = false
	if _lbl_scrap != null:
		_lbl_scrap.visible = false
	if _lbl_tokens != null:
		_lbl_tokens.visible = false
	if _lbl_capacity != null:
		_lbl_capacity.visible = false
	if _lbl_pity != null:
		_lbl_pity.visible = false
	if _btn_view != null:
		_btn_view.visible = false
	if _btn_auto != null:
		_btn_auto.visible = false
	for tid in _tier_buttons.keys():
		(_tier_buttons[tid] as Button).visible = false

	# Strict 3-tier typography ratio: 28 / 22 / 16 (compact 18px on narrow 390px ribbon)
	var stat_fs: int = 18 if (is_portrait and vp.x < 420.0) else 20
	if _lbl_coins != null:
		_lbl_coins.add_theme_font_size_override("font_size", stat_fs)
		_lbl_coins.add_theme_color_override("font_color", Color("#fcd34d"))
		_lbl_energy.add_theme_font_size_override("font_size", stat_fs)
		_lbl_energy.add_theme_color_override("font_color", Color("#7dd3fc"))
		_lbl_energy.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.02, 0.92))
		_lbl_energy.add_theme_constant_override("outline_size", 3)
		_lbl_trophies.add_theme_font_size_override("font_size", stat_fs)
		_lbl_trophies.add_theme_color_override("font_color", Color("#fef3c7"))
		_lbl_trophies.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.02, 0.92))
		_lbl_trophies.add_theme_constant_override("outline_size", 3)
	if _fever_lbl != null:
		_fever_lbl.add_theme_font_size_override("font_size", 14)

	var stat_icon_sz := Vector2(20, 20) if (is_portrait and vp.x < 420.0) else (Vector2(24, 24) if is_portrait else Vector2(26, 26))
	if _icon_coins_rect != null:
		_icon_coins_rect.custom_minimum_size = stat_icon_sz
	if _icon_energy_rect != null:
		_icon_energy_rect.custom_minimum_size = stat_icon_sz
	if _icon_trophies_rect != null:
		_icon_trophies_rect.custom_minimum_size = stat_icon_sz

	if is_portrait:
		# Portrait Row 1: Beveled Resource Ribbon (left) + 3 circular icon-label buttons 도감·개조·설정 (right)
		# Portrait Row 2: Centered framed 마나 폭주 bar
		_top_row1.add_theme_constant_override("separation", 4)
		if _resource_ribbon_panel != null and _resource_ribbon_hbox != null:
			_resource_ribbon_panel.custom_minimum_size = Vector2(0, 42 if vp.x < 420.0 else 44)
			var rsb := _resource_ribbon_panel.get_theme_stylebox("panel")
			if rsb is StyleBoxTexture:
				var rsbt := rsb as StyleBoxTexture
				rsbt.content_margin_left = 22.0 if vp.x < 420.0 else 32.0
				rsbt.content_margin_right = 22.0 if vp.x < 420.0 else 32.0
			_move_node_to_parent(_resource_ribbon_panel, _top_row1)
			_resource_ribbon_hbox.add_theme_constant_override("separation", 5 if vp.x < 420.0 else 10)
			_move_node_to_parent(_stat_coins_box, _resource_ribbon_hbox)
			_move_node_to_parent(_stat_energy_box, _resource_ribbon_hbox)
			_move_node_to_parent(_stat_trophies_box, _resource_ribbon_hbox)
		if _top_row1_spacer != null:
			_top_row1_spacer.visible = true
			_move_node_to_parent(_top_row1_spacer, _top_row1)
		if _top_menu_box != null:
			_top_menu_box.visible = true
			_top_menu_box.add_theme_constant_override("separation", 3 if vp.x < 420.0 else 6)
			_move_node_to_parent(_top_menu_box, _top_row1)
		if _menu_codex_col != null:
			_menu_codex_col.visible = true
			_menu_codex_lbl.visible = true
			_move_node_to_parent(_btn_codex, _menu_codex_col)
			_menu_codex_col.move_child(_btn_codex, 0)
			_btn_codex.text = ""
			_btn_codex.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			var m_sz: float = 40.0 if vp.x < 420.0 else 44.0
			_btn_codex.custom_minimum_size = Vector2(m_sz, m_sz)
			_style_circle_arcade_btn(_btn_codex, Color("#1a130d"), Color("#d4a23c"), Color("#fcd34d"), 16, 2)
			_set_btn_png_icon(_btn_codex, _icon_codex, 26 if vp.x < 420.0 else 28, 6)
		if _menu_upg_col != null:
			_menu_upg_col.visible = true
			_menu_upg_lbl.visible = true
			_move_node_to_parent(_btn_upg, _menu_upg_col)
			_menu_upg_col.move_child(_btn_upg, 0)
			_btn_upg.text = ""
			_btn_upg.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			var m_sz2: float = 40.0 if vp.x < 420.0 else 44.0
			_btn_upg.custom_minimum_size = Vector2(m_sz2, m_sz2)
			_style_circle_arcade_btn(_btn_upg, Color("#1a130d"), Color("#d4a23c"), Color("#fcd34d"), 16, 2)
			_set_btn_png_icon(_btn_upg, _icon_upgrade, 26 if vp.x < 420.0 else 28, 6)
		if _menu_cfg_col != null:
			_menu_cfg_col.visible = true
			_menu_cfg_lbl.visible = true
			_move_node_to_parent(_btn_cfg, _menu_cfg_col)
			_menu_cfg_col.move_child(_btn_cfg, 0)
			_btn_cfg.text = ""
			_btn_cfg.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			var m_sz3: float = 40.0 if vp.x < 420.0 else 44.0
			_btn_cfg.custom_minimum_size = Vector2(m_sz3, m_sz3)
			_style_circle_arcade_btn(_btn_cfg, Color("#1a130d"), Color("#d4a23c"), Color("#fcd34d"), 16, 2)
			_set_btn_png_icon(_btn_cfg, _icon_settings, 28, 7)
		if _btn_prestige != null:
			_btn_prestige.visible = false
		if _fever_row != null:
			_move_node_to_parent(_fever_row, _top_outer)
			if _mana_frame_panel != null:
				_mana_frame_panel.custom_minimum_size = Vector2(minf(vp.x - 48.0, 310.0), 28.0)
	else:
		# PC 1280x720 Single Row: Resource Ribbon | 개조 · 도감 · 확장 · 설정 | Framed 마나 폭주
		_top_row1.add_theme_constant_override("separation", 12)
		if _resource_ribbon_panel != null and _resource_ribbon_hbox != null:
			_resource_ribbon_panel.custom_minimum_size = Vector2(0, 46)
			_move_node_to_parent(_resource_ribbon_panel, _top_row1)
			_resource_ribbon_hbox.add_theme_constant_override("separation", 12)
			_move_node_to_parent(_stat_coins_box, _resource_ribbon_hbox)
			_move_node_to_parent(_stat_energy_box, _resource_ribbon_hbox)
			_move_node_to_parent(_stat_trophies_box, _resource_ribbon_hbox)
		if _top_row1_spacer != null:
			_top_row1_spacer.visible = true
			_move_node_to_parent(_top_row1_spacer, _top_row1)
		if _top_menu_box != null:
			_top_menu_box.visible = false
		_move_node_to_parent(_btn_upg, _top_row1)
		_btn_upg.visible = true
		_btn_upg.text = "개조"
		_btn_upg.custom_minimum_size = Vector2(104, 42)
		_style_arcade_btn(_btn_upg, Color("#14100c"), Color("#d4a23c"), Color("#fcd34d"), 20)
		_set_btn_png_icon(_btn_upg, _icon_upgrade, 22)
		_move_node_to_parent(_btn_codex, _top_row1)
		_btn_codex.visible = true
		_btn_codex.text = "도감"
		_btn_codex.custom_minimum_size = Vector2(104, 42)
		_style_arcade_btn(_btn_codex, Color("#14100c"), Color("#d4a23c"), Color("#fef3c7"), 20)
		_set_btn_png_icon(_btn_codex, _icon_codex, 22)
		_move_node_to_parent(_btn_prestige, _top_row1)
		_btn_prestige.visible = true
		_btn_prestige.custom_minimum_size = Vector2(104, 42)
		_style_arcade_btn(_btn_prestige, Color("#14100c"), Color("#d4a23c"), Color("#fef3c7"), 20)
		if _icon_prestige != null:
			_set_btn_png_icon(_btn_prestige, _icon_prestige, 22)
		_move_node_to_parent(_btn_cfg, _top_row1)
		_btn_cfg.visible = true
		_btn_cfg.text = "설정"
		_btn_cfg.custom_minimum_size = Vector2(104, 42)
		_style_arcade_btn(_btn_cfg, Color("#14100c"), Color("#d4a23c"), Color("#fef3c7"), 20)
		_set_btn_png_icon(_btn_cfg, _icon_settings, 22)
		if _fever_row != null:
			_move_node_to_parent(_fever_row, _top_row1)
			if _mana_frame_panel != null:
				_mana_frame_panel.custom_minimum_size = Vector2(214.0, 30.0)

	# --- Wizard Overlays: Circular 43% 성공 Badge (offset clear of claw) + Grounded Baby Fire Dragon ---
	if _success_badge_panel != null:
		_success_badge_panel.visible = false
	if _cam_angle_bar != null:
		var bar_w: float = 198.0
		var bar_top: float = 224.0 if is_portrait else 166.0
		_cam_angle_bar.offset_left = -bar_w * 0.5
		_cam_angle_bar.offset_right = bar_w * 0.5
		_cam_angle_bar.offset_top = bar_top
		_cam_angle_bar.offset_bottom = bar_top + 28.0
	if _familiar_rect != null:
		if is_portrait:
			_familiar_rect.offset_left = 4.0
			_familiar_rect.offset_right = 118.0
			_familiar_base_top = -230.0
			_familiar_base_bottom = -116.0
			_familiar_rect.offset_top = _familiar_base_top
			_familiar_rect.offset_bottom = _familiar_base_bottom
			if _familiar_shadow_rect != null:
				_familiar_shadow_rect.visible = true
				_familiar_shadow_rect.offset_left = 18.0
				_familiar_shadow_rect.offset_right = 104.0
				_familiar_shadow_rect.offset_top = -134.0
				_familiar_shadow_rect.offset_bottom = -110.0
			if _pc_familiar_shelf != null:
				_pc_familiar_shelf.visible = false
		else:
			_familiar_rect.offset_left = 226.0
			_familiar_rect.offset_right = 358.0
			_familiar_base_top = -346.0
			_familiar_base_bottom = -214.0
			_familiar_rect.offset_top = _familiar_base_top
			_familiar_rect.offset_bottom = _familiar_base_bottom
			if _familiar_shadow_rect != null:
				_familiar_shadow_rect.visible = true
				_familiar_shadow_rect.offset_left = 242.0
				_familiar_shadow_rect.offset_right = 342.0
				_familiar_shadow_rect.offset_top = -232.0
				_familiar_shadow_rect.offset_bottom = -208.0
			if _pc_familiar_shelf != null:
				_pc_familiar_shelf.visible = true
				_pc_familiar_shelf.offset_left = 136.0
				_pc_familiar_shelf.offset_right = 376.0
				_pc_familiar_shelf.offset_top = -224.0
				_pc_familiar_shelf.offset_bottom = -202.0

	if _btn_upg_close != null:
		_btn_upg_close.text = "닫기" if compact_ctrl else "닫기 [ESC]"
		_btn_upg_close.custom_minimum_size = Vector2(68, 49) if is_portrait else Vector2(92, 34)
		_style_arcade_btn(_btn_upg_close, Color("#241b14"), Color("#d4a23c"), Color("#fef3c7"), 16)
	if _btn_settings_close != null:
		_btn_settings_close.text = "닫기" if compact_ctrl else "닫기 [ESC]"
		_btn_settings_close.custom_minimum_size = Vector2(68, 49) if is_portrait else Vector2(82, 30)

	# --- Modals (Upgrade / Collection / Shift Double-or-Nothing / Settings) ---
	var m_px: float = 42.0 if is_portrait else 56.0
	var m_py: float = 56.0 if is_portrait else 58.0
	for m_panel in [_upgrade_modal, _shift_modal, _settings_modal, _offline_modal, _trophy_inspect_panel]:
		if m_panel != null:
			var px_use: float = (20.0 if is_portrait else 40.0) if m_panel == _upgrade_modal else m_px
			var py_use: float = (28.0 if is_portrait else 38.0) if m_panel == _upgrade_modal else m_py
			m_panel.add_theme_stylebox_override("panel", _make_fantasy_modal_panel(px_use, py_use))
	if _upgrade_modal != null:
		_upgrade_modal.clip_contents = true
	var mod_w: float = (vp.x - 8.0) if is_portrait else minf(vp.x - 24.0, 1100.0)
	var mod_h: float = minf(vp.y - 24.0, 820.0) if is_portrait else minf(vp.y - 36.0, 668.0)
	_upgrade_modal.offset_left = -mod_w * 0.5
	_upgrade_modal.offset_right = mod_w * 0.5
	_upgrade_modal.offset_top = -mod_h * 0.5
	_upgrade_modal.offset_bottom = mod_h * 0.5
	if _upgrade_title_lbl != null:
		_upgrade_title_lbl.text = "개조 트리" if is_portrait else "마법 집게 개조 트리"
		_upgrade_title_lbl.add_theme_font_size_override("font_size", 16 if is_portrait else 20)
	if _upgrade_res_lbl != null:
		_upgrade_res_lbl.visible = not is_portrait
	if _btn_upg_close != null:
		_btn_upg_close.text = "X" if is_portrait else "닫기 [ESC]"
		_btn_upg_close.custom_minimum_size = Vector2(36, 34) if is_portrait else Vector2(88, 34)
	if _tree_split != null:
		_tree_split.vertical = is_portrait
	if _insp_body_box != null:
		_insp_body_box.vertical = not is_portrait
	if _tree_inspector_panel != null:
		_tree_inspector_panel.custom_minimum_size = Vector2(0, 122) if is_portrait else Vector2(280, 0)
	if _insp_buy_btn != null:
		_insp_buy_btn.custom_minimum_size = Vector2(82, 46) if is_portrait else Vector2(0, 50)
		_insp_buy_btn.size_flags_horizontal = Control.SIZE_SHRINK_END if is_portrait else Control.SIZE_EXPAND_FILL
	if _insp_summary_box != null:
		_insp_summary_box.visible = not is_portrait
	if _tree_canvas != null and _upgrade_modal.visible:
		_tree_canvas.call_deferred("fit_to_view", is_portrait)
	if _upgrade_tabs_grid != null:
		_upgrade_tabs_grid.columns = 2 if is_portrait else 3
		for cid in _cat_buttons.keys():
			var cb: Button = _cat_buttons[cid]
			cb.custom_minimum_size = Vector2(0, 49) if is_portrait else Vector2(0, 36)
	if _btn_prestige_tab != null:
		_btn_prestige_tab.custom_minimum_size = Vector2(0, 49) if is_portrait else Vector2(0, 38)
	if _btn_collection_tab != null:
		_btn_collection_tab.custom_minimum_size = Vector2(0, 49) if is_portrait else Vector2(0, 38)

	if _shift_modal != null:
		var sm_w: float = (vp.x - 20.0) if is_portrait else minf(vp.x - 32.0, 640.0)
		var sm_h: float = minf(vp.y - 96.0, 790.0) if is_portrait else minf(vp.y - 100.0, 550.0)
		_shift_modal.offset_left = -sm_w * 0.5
		_shift_modal.offset_right = sm_w * 0.5
		_shift_modal.offset_top = -sm_h * 0.5
		_shift_modal.offset_bottom = sm_h * 0.5
		if _shift_title_lbl != null:
			_shift_title_lbl.add_theme_font_size_override("font_size", 19 if is_portrait else 22)
		if _shift_summary_lbl != null:
			_shift_summary_lbl.add_theme_font_size_override("font_size", 16)
		if _synergy_header_lbl != null:
			_synergy_header_lbl.add_theme_font_size_override("font_size", 16)
		if _synergy_card_row != null:
			_synergy_card_row.columns = 1 if is_portrait else 3
		if _btn_synergy_skip != null:
			_btn_synergy_skip.custom_minimum_size = Vector2(0, 49) if is_portrait else Vector2(220, 34)
		if _btn_double_or_nothing != null:
			_btn_double_or_nothing.custom_minimum_size = Vector2(0, 66) if is_portrait else Vector2(360, 52)
			_style_arcade_btn(_btn_double_or_nothing, Color("#7f1d1d"), Color("#d4a23c"), Color("#fef3c7"), 16)
		if _btn_open_upg_shift != null:
			_btn_open_upg_shift.custom_minimum_size = Vector2(0, 52) if is_portrait else Vector2(165, 46)
			_style_arcade_btn(_btn_open_upg_shift, Color("#241b14"), Color("#d4a23c"), Color("#fcd34d"), 16)
		if _btn_next_shift != null:
			_btn_next_shift.custom_minimum_size = Vector2(0, 52) if is_portrait else Vector2(185, 46)
			_style_arcade_btn(_btn_next_shift, Color("#0c4a6e"), Color("#38bdf8"), Color("#e0f2fe"), 16)

	# --- Toasts & Onboarding Hint ---
	var toast_w: float = minf(vp.x - 24.0, 560.0)
	_toast_panel.offset_left = -toast_w * 0.5
	_toast_panel.offset_right = toast_w * 0.5
	_toast_panel.offset_top = 104.0 if is_portrait else 76.0
	if _toast_label != null:
		_toast_label.add_theme_font_size_override("font_size", 16)
	if _onboarding_panel != null:
		var ob_w: float = (vp.x - 20.0) if is_portrait else minf(vp.x - 32.0, 640.0)
		_onboarding_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
		_onboarding_panel.offset_left = -ob_w * 0.5
		_onboarding_panel.offset_right = ob_w * 0.5
		_onboarding_panel.offset_top = 104.0 if is_portrait else 76.0
		_onboarding_panel.offset_bottom = _onboarding_panel.offset_top + 42.0
		if _onboarding_lbl != null:
			_onboarding_lbl.add_theme_font_size_override("font_size", 16)
	if _brake_gauge_panel != null:
		var bg_w: float = minf(vp.x - 32.0, 340.0)
		_brake_gauge_panel.offset_left = -bg_w * 0.5
		_brake_gauge_panel.offset_right = bg_w * 0.5
		_brake_gauge_panel.offset_bottom = -142.0 if is_portrait else -204.0
		_brake_gauge_panel.offset_top = _brake_gauge_panel.offset_bottom - 58.0

	# --- Bottom Console: Gold Cross D-Pad + Glowing Crimson 내리기 + Gold 툭치기/흔들기 ---
	if _console_apron != null:
		_console_apron.visible = is_portrait
		_console_apron.offset_top = -132.0
		_console_apron.offset_bottom = 0.0
	if _pc_left_plate != null:
		_pc_left_plate.visible = not is_portrait
		_pc_left_plate.offset_left = 18.0
		_pc_left_plate.offset_right = 316.0
		_pc_left_plate.offset_top = -190.0
		_pc_left_plate.offset_bottom = -14.0
	if _pc_right_plate != null:
		_pc_right_plate.visible = not is_portrait
		_pc_right_plate.offset_left = -410.0
		_pc_right_plate.offset_right = -18.0
		_pc_right_plate.offset_top = -190.0
		_pc_right_plate.offset_bottom = -14.0
	if _btn_reroll != null:
		_btn_reroll.visible = false

	if is_portrait:
		# Portrait 430px wide, 132px tall apron (Top ~98px + Bottom 132px = 230/932 = 24.7% <= 25%)
		if _dpad_panel != null:
			_dpad_panel.offset_left = 12.0
			_dpad_panel.offset_right = 120.0
			_dpad_panel.offset_top = -120.0
			_dpad_panel.offset_bottom = -12.0
		if _action_box != null:
			_action_box.offset_left = -302.0
			_action_box.offset_right = -8.0
			_action_box.offset_top = -130.0
			_action_box.offset_bottom = -4.0
			if _drop_housing_rect != null:
				_drop_housing_rect.position = Vector2(-14, -18)
				_drop_housing_rect.size = Vector2(150, 150)
			if _btn_drop != null:
				_btn_drop.position = Vector2(5, 1)
				_btn_drop.size = Vector2(112, 112)
			if _btn_nudge != null:
				_btn_nudge.position = Vector2(142, 14)
				_btn_nudge.size = Vector2(66, 66)
				_btn_nudge.text = ""
				_style_textured_circle_btn(_btn_nudge, _tex_gold_medal, Color("#fef3c7"), 16, 9)
				_set_btn_png_icon(_btn_nudge, _icon_tap, 42, 10)
			if _lbl_nudge_sub != null:
				_lbl_nudge_sub.position = Vector2(135, 84)
				_lbl_nudge_sub.size = Vector2(80, 24)
			if _btn_shake != null:
				_btn_shake.position = Vector2(216, 14)
				_btn_shake.size = Vector2(66, 66)
				_btn_shake.text = ""
				_style_textured_circle_btn(_btn_shake, _tex_gold_medal, Color("#fef3c7"), 16, 9)
				_set_btn_png_icon(_btn_shake, _icon_shake, 42, 10)
			if _lbl_shake_sub != null:
				_lbl_shake_sub.position = Vector2(209, 84)
				_lbl_shake_sub.size = Vector2(80, 24)
	else:
		# PC 1280x720: Left Gold D-Pad in plate, Right Crimson 내리기 + Gold 툭치기/흔들기 in plate
		if _dpad_panel != null:
			_dpad_panel.offset_left = 98.0
			_dpad_panel.offset_right = 236.0
			_dpad_panel.offset_top = -171.0
			_dpad_panel.offset_bottom = -33.0
		if _action_box != null:
			_action_box.offset_left = -396.0
			_action_box.offset_right = -24.0
			_action_box.offset_top = -182.0
			_action_box.offset_bottom = -20.0
			if _drop_housing_rect != null:
				_drop_housing_rect.position = Vector2(-4, 0)
				_drop_housing_rect.size = Vector2(154, 154)
			if _btn_drop != null:
				_btn_drop.position = Vector2(13, 17)
				_btn_drop.size = Vector2(120, 120)
			if _btn_nudge != null:
				_btn_nudge.position = Vector2(168, 24)
				_btn_nudge.size = Vector2(78, 78)
				_btn_nudge.text = ""
				_style_textured_circle_btn(_btn_nudge, _tex_gold_medal, Color("#fef3c7"), 16, 11)
				_set_btn_png_icon(_btn_nudge, _icon_tap, 48, 12)
			if _lbl_nudge_sub != null:
				_lbl_nudge_sub.position = Vector2(163, 108)
				_lbl_nudge_sub.size = Vector2(88, 26)
			if _btn_shake != null:
				_btn_shake.position = Vector2(264, 24)
				_btn_shake.size = Vector2(78, 78)
				_btn_shake.text = ""
				_style_textured_circle_btn(_btn_shake, _tex_gold_medal, Color("#fef3c7"), 16, 11)
				_set_btn_png_icon(_btn_shake, _icon_shake, 48, 12)
			if _lbl_shake_sub != null:
				_lbl_shake_sub.position = Vector2(259, 108)
				_lbl_shake_sub.size = Vector2(88, 26)
	if _btn_drop != null:
		_drop_btn_mode = ""
		_update_drop_button_state()

	if _settings_modal != null:
		var sw: float = (vp.x - 16.0) if is_portrait else minf(vp.x - 24.0, 540.0)
		var sh: float = minf(vp.y - 88.0, 640.0) if is_portrait else minf(vp.y - 80.0, 560.0)
		_settings_modal.offset_left = -sw * 0.5
		_settings_modal.offset_right = sw * 0.5
		_settings_modal.offset_top = -sh * 0.5
		_settings_modal.offset_bottom = sh * 0.5

	if _ms_toast_panel != null:
		if is_portrait:
			var mw: float = minf(vp.x - 24.0, 380.0)
			_ms_toast_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
			_ms_toast_panel.offset_left = -mw * 0.5
			_ms_toast_panel.offset_right = mw * 0.5
			_ms_toast_panel.offset_top = 152.0
		else:
			_ms_toast_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
			_ms_toast_panel.offset_left = -356.0
			_ms_toast_panel.offset_right = -16.0
			_ms_toast_panel.offset_top = 104.0

	# Mobile safe-area inset (notch / home indicator; 0 on desktop/headless)
	if OS.has_feature("mobile"):
		var safe: Rect2i = DisplayServer.get_display_safe_area()
		var win_sz: Vector2i = DisplayServer.window_get_size()
		if win_sz.y > 0 and safe.size.y > 0:
			var sy: float = vp.y / float(win_sz.y)
			var top_in: float = maxf(0.0, float(safe.position.y) * sy)
			var bot_in: float = maxf(0.0, float(win_sz.y - safe.end.y) * sy)
			if _top_bar != null:
				_top_bar.offset_top = top_in
			if _bottom_root != null:
				_bottom_root.offset_bottom = -bot_in

	_refresh_hud()


func is_settings_open() -> bool:
	return _settings_modal != null and _settings_modal.visible


func toggle_settings_modal() -> void:
	if _settings_modal == null:
		return
	if _settings_modal.visible:
		close_settings_modal()
	else:
		_reset_confirm_armed = false
		_refresh_settings_modal()
		_settings_modal.visible = true
		_sync_modal_ux_state(_btn_settings_close)


func close_settings_modal() -> void:
	_reset_confirm_armed = false
	if _settings_modal != null:
		_settings_modal.visible = false
	_sync_modal_ux_state()


func _qa_unlock_up_to_ring(max_ring: int) -> void:
	var all_u: Array[Dictionary] = UpgradeTreeData.get_all_upgrades()
	var by_id: Dictionary = {}
	for u in all_u:
		by_id[String(u["id"])] = u
	var unlocked_now: int = 0
	for depth_target in range(max_ring):
		for u in all_u:
			var uid: String = String(u["id"])
			var cur: String = uid
			var d: int = 0
			while true:
				var pre: String = String(by_id[cur].get("prereq", ""))
				if pre.is_empty() or not by_id.has(pre):
					break
				cur = pre
				d += 1
			if d == depth_target and IncrementalState.get_upgrade_level(uid) == 0:
				var c: Dictionary = UpgradeTreeData.get_cost(uid, 0)
				IncrementalState.coins += int(c["coins"])
				IncrementalState.scrap += int(c["scrap"])
				if IncrementalState.buy_upgrade(uid):
					unlocked_now += 1
	_refresh_settings_modal()
	_rebuild_upgrade_list()
	_show_toast("★ QA: Ring 1~%d 순차 해금 완료 (+%d 노드)" % [max_ring, unlocked_now], Color("#e9d5ff"))


func _refresh_settings_modal() -> void:
	if _lbl_qa_stats != null:
		var all_u: Array[Dictionary] = UpgradeTreeData.get_all_upgrades()
		var cnt: int = 0
		for u in all_u:
			if IncrementalState.get_upgrade_level(String(u["id"])) > 0:
				cnt += 1
		_lbl_qa_stats.text = "현재: %d/%d 노드 · 인양력 %.2fkg · 배율 x%.2f · 갠트리 x%.2f · 눈사태 %.1fs" % [
			cnt, all_u.size(),
			IncrementalState.get_lift_capacity_kg(),
			IncrementalState.get_coin_payout_mult(),
			IncrementalState.get_gantry_speed_mult(),
			IncrementalState.get_avalanche_window(),
		]
	if _btn_set_mute != null:
		var m: bool = AudioManager.muted
		_btn_set_mute.text = "음소거 중" if m else "사운드 ON"
		_style_arcade_btn(_btn_set_mute, Color("#7f1d1d") if m else Color("#14532d"), Color("#f87171") if m else Color("#4ade80"), Color("#fef2f2") if m else Color("#dcfce7"), 13)
	if _lbl_set_bgm != null:
		_lbl_set_bgm.text = "%d%%" % int(roundf(AudioManager.bgm_volume_scale * 100.0))
	if _lbl_set_sfx != null:
		_lbl_set_sfx.text = "%d%%" % int(roundf(AudioManager.sfx_volume_scale * 100.0))
	if _btn_set_flash != null:
		var rf: bool = SaveManager.get_reduce_flashing()
		_btn_set_flash.text = "완화 ON" if rf else "기본 (강함)"
		_style_arcade_btn(_btn_set_flash, Color("#0c4a6e") if rf else Color("#241b14"), Color("#38bdf8") if rf else Color("#b88e44"), Color("#e0f2fe") if rf else Color("#fef3c7"), 13)
	if _lbl_set_stats != null:
		var total_caps: int = int(SaveManager.meta.get("total_captures", IncrementalState.mastery_captures))
		_lbl_set_stats.text = "◆ 플레이 기록: 누적 %d 금화 · 총 인양 %d회 · 환생 %d회\n도감 %d/%d · 도전과제 %d/%d · 진화 %d/3" % [
			int(IncrementalState.lifetime_coins),
			total_caps,
			IncrementalState.prestige_count,
			IncrementalState.trophy_collection.size(),
			PrizeCatalog.PRIZES.size(),
			IncrementalState.unlocked_milestones.size(),
			MilestoneData.ORDER.size(),
			IncrementalState.unlocked_evolutions.size(),
		]
	if _btn_set_reset != null:
		if _reset_confirm_armed:
			_btn_set_reset.text = "★ 정말 모든 세이브를 삭제할까요? [한 번 더 클릭]"
			_style_arcade_btn(_btn_set_reset, Color("#991b1b"), Color("#fde047"), Color("#fef08a"), 13)
		else:
			_btn_set_reset.text = "세이브 초기화 (새 게임)"
			_style_arcade_btn(_btn_set_reset, Color("#3f1212"), Color("#f87171"), Color("#fecaca"), 13)


func _on_export_save_code_pressed() -> void:
	var code: String = SaveManager.export_save_code(IncrementalState.to_dict())
	if _le_save_code != null:
		_le_save_code.text = code
		_le_save_code.select_all()
	DisplayServer.clipboard_set(code)
	AudioManager.play_sfx("ui_brass_click", 1.15, -4.0)
	_show_toast("★ 세이브 코드가 클립보드에 복사되었습니다!", Color("#38bdf8"))


func _on_import_save_code_pressed() -> void:
	if _le_save_code == null:
		return
	var res: Dictionary = SaveManager.import_save_code(_le_save_code.text)
	if not bool(res.get("ok", false)):
		AudioManager.play_sfx("tilt_alarm", 0.95, -5.0)
		_show_toast("복원 실패: " + String(res.get("error", "잘못된 코드")), Color("#f87171"))
		return
	IncrementalState.from_dict(res["state"] as Dictionary)
	AudioManager.apply_volume_settings()
	EventBus.mods_changed.emit()
	EventBus.cabinet_tier_changed.emit(IncrementalState.current_tier)
	EventBus.resources_changed.emit()
	EventBus.shift_state_changed.emit()
	_refresh_settings_modal()
	_refresh_hud()
	AudioManager.play_sfx("jackpot", 1.08, -2.0)
	_show_toast("★ 세이브 코드 복원 완료!", Color("#4ade80"))


func _on_settings_reset_pressed() -> void:
	if not _reset_confirm_armed:
		_reset_confirm_armed = true
		_refresh_settings_modal()
		return
	_reset_confirm_armed = false
	SaveManager.clear_save()
	IncrementalState.reset_fresh()
	_onboarding_dismissed = false
	EventBus.mods_changed.emit()
	EventBus.cabinet_tier_changed.emit(1)
	EventBus.resources_changed.emit()
	EventBus.shift_state_changed.emit()
	close_settings_modal()
	_show_toast("세이브가 초기화되었습니다 — 새 게임 시작!", Color("#fde047"))


func is_trophy_inspect_open() -> bool:
	return _trophy_inspect_panel != null and _trophy_inspect_panel.visible


func _update_onboarding_hint() -> void:
	if _onboarding_panel == null or _onboarding_lbl == null:
		return
	if _onboarding_dismissed or IncrementalState.shift_number > 1 or IncrementalState.prestige_count > 0:
		_onboarding_panel.visible = false
		return
	if IncrementalState.is_shift_summary_open or IncrementalState.is_upgrade_modal_open or is_trophy_inspect_open() or is_settings_open():
		_onboarding_panel.visible = false
		return
	var drops_done: int = maxi(0, IncrementalState.get_max_energy() - IncrementalState.energy_left)
	if drops_done >= 3:
		_onboarding_panel.visible = false
		return
	_onboarding_panel.visible = true
	var is_desc: bool = (_claw_stage != null and _claw_stage.state == ClawStage.ClawState.DESCEND)
	if is_desc:
		var act_hint: String = "하단 버튼" if _is_compact_controls else "[SPACE]"
		_onboarding_lbl.text = "★ 지금! 집게가 캡슐에 닿을 때 %s 한 번 더 → PERFECT 악력 x1.65 + 금화 x%.2f!" % [act_hint, IncrementalState.get_perfect_coin_mult()]
		_onboarding_lbl.add_theme_color_override("font_color", Color("#fde047"))
		_onboarding_panel.add_theme_stylebox_override("panel", _make_brass_panel(Color(0.16, 0.11, 0.04, 0.94), Color("#fde047"), 10))
	elif drops_done == 0:
		_onboarding_lbl.text = "★ [1/3] 십자패드로 캡슐 위 조준 → DROP 버튼!" if _is_compact_controls else "★ 가이드 [1/3] 조준 & 하강: 방향키(WASD/패드)로 캡슐 위 조준 → [SPACE / DROP]!"
		_onboarding_lbl.add_theme_color_override("font_color", Color("#e0f2fe"))
		_onboarding_panel.add_theme_stylebox_override("panel", _make_brass_panel(Color(0.08, 0.11, 0.16, 0.92), Color("#38bdf8"), 10))
	elif drops_done == 1:
		_onboarding_lbl.text = "★ 가이드 [2/3] 정밀 멈춤: 하강 중 캡슐 높이에서 한 번 더 눌러 브레이크!" if _is_compact_controls else "★ 가이드 [2/3] 정밀 멈춤: 하강 중 캡슐 높이에서 [SPACE] 한 번 더! ([V]로 측면 시점 확인)"
		_onboarding_lbl.add_theme_color_override("font_color", Color("#bae6fd"))
		_onboarding_panel.add_theme_stylebox_override("panel", _make_brass_panel(Color(0.08, 0.11, 0.16, 0.92), Color("#38bdf8"), 10))
	else:
		_onboarding_lbl.text = "★ 가이드 [3/3] 공방 개조: 모은 금화으로 [공방 U]에서 '고토크 모터'를 강화해 보세요!"
		_onboarding_lbl.add_theme_color_override("font_color", Color("#86efac"))
		_onboarding_panel.add_theme_stylebox_override("panel", _make_brass_panel(Color(0.07, 0.14, 0.10, 0.92), Color("#4ade80"), 10))


func close_trophy_inspect() -> void:
	if _trophy_inspect_panel != null:
		_trophy_inspect_panel.visible = false
	_sync_modal_ux_state()


func _on_trophy_hovered(prize_id: String, screen_pos: Vector2) -> void:
	if _trophy_tooltip_panel == null or _trophy_tooltip_lbl == null:
		return
	if prize_id == "" or is_trophy_inspect_open():
		_trophy_tooltip_panel.visible = false
		return
	var pdef: Dictionary = PrizeCatalog.PRIZES.get(prize_id, {})
	if pdef.is_empty():
		_trophy_tooltip_panel.visible = false
		return
	var rec: Dictionary = IncrementalState.trophy_collection.get(prize_id, {})
	var best_v: String = String(rec.get("best_variant", "normal"))
	var v_tag: String = "◈ 홀로 x6" if best_v == "holo" else ("★ 골드 x3" if best_v == "gold" else "일반 x1")
	var v_mult: float = float(PrizeCatalog.VARIANT_MULTS.get(best_v, 1.0))
	var cps_v: float = float(pdef.get("base_cps", 0.5)) * v_mult
	_trophy_tooltip_lbl.text = "★ %s [%s]\n+%.1f/s · %s  (클릭하여 상세 보기)" % [
		String(pdef.get("name", prize_id)),
		v_tag,
		cps_v,
		String(pdef.get("buff_label", "-")),
	]
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var tip_w: float = 250.0
	var tip_h: float = 52.0
	var px: float = clampf(screen_pos.x - tip_w - 14.0, 12.0, maxf(12.0, vp.x - tip_w - 12.0))
	var py: float = clampf(screen_pos.y - tip_h - 10.0, 68.0, maxf(68.0, vp.y - tip_h - 12.0))
	_trophy_tooltip_panel.position = Vector2(px, py)
	_trophy_tooltip_panel.visible = true


func _show_trophy_inspect(prize_id: String) -> void:
	if _trophy_tooltip_panel != null:
		_trophy_tooltip_panel.visible = false
	if _trophy_inspect_panel == null:
		return
	var pdef: Dictionary = PrizeCatalog.PRIZES.get(prize_id, {})
	if pdef.is_empty():
		return
	var rec: Dictionary = IncrementalState.trophy_collection.get(prize_id, {})
	var tier_id: int = int(pdef.get("tier", 1))
	var rarity: String = String(pdef.get("rarity", "common"))
	var rarity_kor: String = "전설" if rarity == "legendary" else ("레어" if rarity == "rare" else "일반")
	var best_v: String = String(rec.get("best_variant", "normal"))
	var v_kor: String = "◈ 홀로 (x6.0)" if best_v == "holo" else ("★ 골드 (x3.0)" if best_v == "gold" else "일반 (x1.0)")
	var v_mult: float = float(PrizeCatalog.VARIANT_MULTS.get(best_v, 1.0))
	var accent: Color = Color("#c084fc") if best_v == "holo" else (Color("#fde047") if best_v == "gold" else Color("#fef3c7"))
	var is_displayed: bool = IncrementalState.displayed_trophies.has(prize_id)
	var count: int = int(rec.get("count", 0))
	var first_shift: int = int(rec.get("discovered_shift", 1))
	var eff_cps: float = float(pdef.get("base_cps", 0.5)) * v_mult
	var base_coins: int = int(roundf(float(pdef.get("base_coins", 10.0))))

	_trophy_inspect_panel.add_theme_stylebox_override("panel", _make_fantasy_modal_panel(46.0, 42.0))
	_ti_title.text = String(pdef.get("name", prize_id))
	_ti_title.add_theme_color_override("font_color", accent)
	_ti_badges.text = "[T%d 캐비닛]  ·  [%s 등급]  ·  최고 변이: %s" % [tier_id, rarity_kor, v_kor]
	var shelf_state: String = "★ 3D 선반 진열 중 (패시브 활성)" if is_displayed else "보관 중 (진열 슬롯 확장 시 자동 배치)"
	_ti_body.text = (
		"상태: %s\n" % shelf_state
		+ "패시브 버프: %s\n" % String(pdef.get("buff_label", "-"))
		+ "진열 수익(CPS): +%.1f 금화/초 (기본 %.1f × %.1f)\n" % [eff_cps, float(pdef.get("base_cps", 0.5)), v_mult]
		+ "기본 추출 가치: %d 금화  |  누적 수집: %d회 (교대 #%d 최초 발견)" % [base_coins, count, first_shift]
	)
	var set_cnt: int = IncrementalState.get_tier_discovery_count(tier_id)
	var sdef: Dictionary = PrizeCatalog.TIER_SET_BONUSES.get(tier_id, {})
	var set_status: String = "★ 5/5 풀세트 달성!" if IncrementalState.has_tier_set_bonus(tier_id) else ("◆ 2/5 중간 보너스 활성" if IncrementalState.has_tier_half_set_bonus(tier_id) else "미달성")
	_ti_set_lbl.text = "T%d %s 세트 (%d/5 · %s) — %s" % [tier_id, String(sdef.get("name", "")), set_cnt, set_status, String(sdef.get("desc", ""))]
	_trophy_inspect_panel.visible = true
	_sync_modal_ux_state(_btn_ti_close)


func close_upgrade_modal_for_reveal() -> void:
	if _upgrade_modal != null and _upgrade_modal.visible:
		_upgrade_modal.visible = false
	IncrementalState.is_upgrade_modal_open = false
	_sync_modal_ux_state()


func _show_evolution_banner(_evo_id: String, evo_def: Dictionary) -> void:
	if _evo_banner_panel == null:
		return
	var col := Color(String(evo_def.get("color", "#fde047")))
	_evo_banner_panel.add_theme_stylebox_override("panel", _make_brass_panel(Color(0.07, 0.05, 0.04, 0.94), col, 12))
	_evo_banner_title.text = "[%s]" % String(evo_def.get("name", "집게 진화"))
	_evo_banner_title.add_theme_color_override("font_color", col)
	_evo_banner_desc.text = String(evo_def.get("desc", ""))
	_evo_banner_panel.modulate.a = 0.0
	_evo_banner_panel.visible = true
	_evo_banner_timer = _evo_banner_duration


func toggle_upgrade_modal() -> void:
	_upgrade_modal.visible = not _upgrade_modal.visible
	IncrementalState.is_upgrade_modal_open = _upgrade_modal.visible
	if _upgrade_modal.visible:
		if _selected_cat != "prestige" and _selected_cat != "collection":
			_selected_cat = "tree"
		_apply_responsive_layout()
		_rebuild_upgrade_list()
		if _tree_canvas != null:
			_tree_canvas.call_deferred("fit_to_view", _is_portrait_ui())
		_sync_modal_ux_state(_btn_tree_tab if _btn_tree_tab != null else _btn_upg_close)
	else:
		_sync_modal_ux_state()


func open_prestige_tab() -> void:
	_selected_cat = "prestige"
	_upgrade_modal.visible = true
	IncrementalState.is_upgrade_modal_open = true
	_apply_responsive_layout()
	_rebuild_upgrade_list()
	_sync_modal_ux_state(_btn_prestige_tab)


func open_collection_tab() -> void:
	_selected_cat = "collection"
	_upgrade_modal.visible = true
	IncrementalState.is_upgrade_modal_open = true
	_apply_responsive_layout()
	_rebuild_upgrade_list()
	_sync_modal_ux_state(_btn_collection_tab)


func _format_level_pips(lv: int, max_lv: int) -> String:
	var s: String = "["
	for i in range(max_lv):
		s += "★" if i < lv else "-"
	s += "]"
	return s


func _rebuild_upgrade_list() -> void:
	for ch in _upgrade_list_box.get_children():
		ch.queue_free()

	# Update one-click Buy All Affordable header button
	if _btn_buy_all_upg != null:
		var total_aff: int = IncrementalState.get_affordable_upgrade_count()
		_btn_buy_all_upg.visible = total_aff > 0
		_btn_buy_all_upg.text = ("★일괄(%d)" % total_aff) if _is_portrait_ui() else ("★ 일괄 개조 (%d)" % total_aff)

	# Highlight active tab & show per-category affordable count badges
	for cid in _cat_buttons.keys():
		var cid_s: String = String(cid)
		var b: Button = _cat_buttons[cid]
		var active: bool = (_selected_cat == cid_s)
		var c_aff: int = IncrementalState.get_affordable_upgrade_count_in_category(cid_s)
		var base_l: String = String(_cat_base_labels.get(cid_s, cid_s))
		b.text = "%s (%d)" % [base_l, c_aff] if c_aff > 0 else base_l
		var bg_c: Color = Color("#451a03") if active else (Color("#2c1d0e") if c_aff > 0 else Color("#241b14"))
		var bd_c: Color = Color("#fde047") if active else (Color("#f59e0b") if c_aff > 0 else Color("#78716c"))
		var tx_c: Color = Color("#fef08a") if (active or c_aff > 0) else Color("#d6d3d1")
		_style_arcade_btn(b, bg_c, bd_c, tx_c, 14)
	var is_p_tab: bool = _is_portrait_ui()
	var p_active: bool = (_selected_cat == "prestige")
	var p_aff: int = IncrementalState.get_affordable_prestige_count()
	var pend_tok: int = IncrementalState.get_pending_prestige_tokens()
	if pend_tok > 0:
		_btn_prestige_tab.text = ("★ 확장 (+%d)" % pend_tok) if is_p_tab else ("★ 점포 확장 (+%d 토큰 준비!)" % pend_tok)
	elif p_aff > 0:
		_btn_prestige_tab.text = ("★ 확장 (%d)" % p_aff) if is_p_tab else ("★ 점포 확장 (영구 개조 %d)" % p_aff)
	else:
		_btn_prestige_tab.text = "★ 확장" if is_p_tab else "★ 점포 확장 (환생 · 영구 개조)"
	_style_arcade_btn(_btn_prestige_tab, Color("#581c87") if p_active else Color("#2e1065"), Color("#fde047") if (pend_tok > 0 or p_aff > 0) else (Color("#f472b6") if p_active else Color("#c084fc")), Color("#fdf4ff"), 14)
	var c_active: bool = (_selected_cat == "collection")
	if _btn_collection_tab != null:
		_btn_collection_tab.text = ("◆ 도감(%d)" % IncrementalState.trophy_collection.size()) if is_p_tab else ("◆ 도감·진열장 (%d/%d · 세트 버프)" % [IncrementalState.trophy_collection.size(), PrizeCatalog.PRIZES.size()])
		_style_arcade_btn(_btn_collection_tab, Color("#0c4a6e") if c_active else Color("#1e293b"), Color("#fde047") if c_active else Color("#38bdf8"), Color("#f0f9ff"), 14)

	if _upgrade_res_lbl != null:
		_upgrade_res_lbl.text = "%d 코인 · %d 고철" % [int(IncrementalState.coins), int(IncrementalState.scrap)]
	var t_active: bool = (_selected_cat != "prestige" and _selected_cat != "collection")
	if _btn_tree_tab != null:
		var tot_a: int = IncrementalState.get_affordable_upgrade_count()
		_btn_tree_tab.text = (("✦ 트리(%d)" % tot_a) if tot_a > 0 else "✦ 트리") if is_p_tab else (("✦ 별자리 트리 (%d)" % tot_a) if tot_a > 0 else "✦ 별자리 트리")
		_style_arcade_btn(_btn_tree_tab, Color("#451a03") if t_active else Color("#241b14"), Color("#fde047") if t_active else Color("#b88e44"), Color("#fef08a") if t_active else Color("#d6d3d1"), 14)
	if _tree_split != null:
		_tree_split.visible = t_active
	if _upgrade_scroll != null:
		_upgrade_scroll.visible = not t_active

	if _selected_cat == "prestige":
		_build_prestige_panel_contents()
		return
	if _selected_cat == "collection":
		_build_collection_panel_contents()
		return
	if t_active:
		_refresh_tree_inspector()
		if _tree_canvas != null:
			_tree_canvas.queue_redraw()
		return

	var items: Array[Dictionary] = UpgradeTreeData.get_upgrades_in_category(_selected_cat)
	for u in items:
		var uid: String = String(u["id"])
		var lv: int = IncrementalState.get_upgrade_level(uid)
		var max_lv: int = int(u["max_level"])
		var cost: Dictionary = UpgradeTreeData.get_cost(uid, lv)
		var prereq_id: String = String(u.get("prereq", ""))
		var prereq_ok: bool = IncrementalState.is_prereq_met(uid)
		var can_buy: bool = IncrementalState.can_buy_upgrade(uid)

		# Node-linked visual card container
		var card := PanelContainer.new()
		var card_bg: Color = Color(0.14, 0.10, 0.06, 0.94) if can_buy else Color(0.08, 0.06, 0.05, 0.88)
		var card_border: Color = Color("#f59e0b") if can_buy else (Color("#6ee7b7") if lv >= max_lv else Color("#57534e"))
		card.add_theme_stylebox_override("panel", _make_brass_panel(card_bg, card_border, 8))
		_upgrade_list_box.add_child(card)

		var row: BoxContainer = VBoxContainer.new() if is_p_tab else HBoxContainer.new()
		row.add_theme_constant_override("separation", 8 if is_p_tab else 10)
		card.add_child(row)

		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(info)

		var prefix: String = ""
		if not prereq_id.is_empty():
			var req_def: Dictionary = UpgradeTreeData.get_upgrade_def(prereq_id)
			prefix = "└─ [%s 연계] " % String(req_def.get("name", prereq_id))

		var name_lbl := Label.new()
		name_lbl.text = "%s%s  %s (%d/%d)" % [prefix, String(u["name"]), _format_level_pips(lv, max_lv), lv, max_lv]
		name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		name_lbl.add_theme_font_size_override("font_size", 15)
		name_lbl.add_theme_color_override("font_color", Color("#fde047") if can_buy else (Color("#6ee7b7") if lv >= max_lv else (Color("#fef3c7") if prereq_ok else Color("#78716c"))))
		info.add_child(name_lbl)

		var desc_lbl := Label.new()
		desc_lbl.text = String(u["desc"])
		desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_lbl.add_theme_font_size_override("font_size", 13)
		desc_lbl.add_theme_color_override("font_color", Color("#d6d3d1"))
		info.add_child(desc_lbl)

		var evo_recipes: Array[Dictionary] = ClawEvolutionData.get_recipes_for_upgrade(uid)
		for er in evo_recipes:
			var eid: String = String(er["id"])
			var unlocked_evo: bool = IncrementalState.has_evolution(eid)
			var partner_id: String = String(er["req_b"]) if String(er["req_a"]) == uid else String(er["req_a"])
			var partner_req: int = int(er["req_b_lv"]) if String(er["req_a"]) == uid else int(er["req_a_lv"])
			var self_req: int = int(er["req_a_lv"]) if String(er["req_a"]) == uid else int(er["req_b_lv"])
			var partner_name: String = String(UpgradeTreeData.get_upgrade_def(partner_id).get("name", partner_id))
			var evo_lbl := Label.new()
			if unlocked_evo:
				evo_lbl.text = "★ 진화 활성: [%s]" % String(er["name"])
				evo_lbl.add_theme_color_override("font_color", Color("#4ade80"))
			else:
				evo_lbl.text = "◆ 진화 레시피: [%s] (현재 Lv.%d/%d + %s Lv.%d/%d)" % [
					String(er["name"]), lv, self_req, partner_name, IncrementalState.get_upgrade_level(partner_id), partner_req
				]
				evo_lbl.add_theme_color_override("font_color", Color(String(er["color"])))
			evo_lbl.add_theme_font_size_override("font_size", 11)
			evo_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			info.add_child(evo_lbl)

		var buy_btn := Button.new()
		buy_btn.custom_minimum_size = Vector2(0, 44) if is_p_tab else Vector2(146, 44)
		if is_p_tab:
			buy_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if lv >= max_lv:
			buy_btn.text = "MAX 완료"
			buy_btn.disabled = true
			_style_arcade_btn(buy_btn, Color("#713f12"), Color("#fde047"), Color("#fef08a"), 14)
		elif not prereq_ok:
			var req_name: String = String(UpgradeTreeData.get_upgrade_def(prereq_id).get("name", prereq_id))
			buy_btn.text = "필요: %s" % req_name
			buy_btn.disabled = true
			_style_arcade_btn(buy_btn, Color("#1c1917"), Color("#57534e"), Color("#a8a29e"), 12)
		else:
			var c_need: int = int(cost["coins"])
			var s_need: int = int(cost["scrap"])
			var c_txt: String = "%d 금화" % c_need
			if s_need > 0:
				c_txt += "\n+ 룬 조각 %d" % s_need
			if not can_buy:
				var miss_parts: Array[String] = []
				if IncrementalState.coins < float(c_need):
					miss_parts.append("금화 %d 부족" % int(ceil(float(c_need) - IncrementalState.coins)))
				if IncrementalState.scrap < s_need:
					miss_parts.append("룬 조각 %d 부족" % (s_need - IncrementalState.scrap))
				if not miss_parts.is_empty():
					c_txt += "\n(%s)" % ", ".join(miss_parts)
			buy_btn.text = c_txt
			buy_btn.disabled = not can_buy
			_style_arcade_btn(buy_btn, Color("#3a2614") if can_buy else Color("#1c1917"), Color("#f59e0b") if can_buy else Color("#57534e"), Color("#fde047") if can_buy else Color("#78716c"), 14)
			buy_btn.pressed.connect(func():
				if IncrementalState.buy_upgrade(uid):
					AudioManager.play_sfx("anvil_strike", -5.0, 1.05)
			)
		row.add_child(buy_btn)


func _refresh_cam_angle_pills() -> void:
	for ck in _cam_angle_btns.keys():
		var cb: Button = _cam_angle_btns[ck]
		var active: bool = (String(ck) == _active_cam_preset)
		if active:
			_style_arcade_btn(cb, Color(0.20, 0.14, 0.05, 0.90), Color("#fde047"), Color("#fef9c3"), 11)
		else:
			_style_arcade_btn(cb, Color(0.07, 0.06, 0.14, 0.78), Color(0.65, 0.52, 0.28, 0.72), Color("#e2e8f0"), 11)


func _build_prestige_panel_contents() -> void:
	var pending: int = IncrementalState.get_pending_prestige_tokens()
	var can_p: bool = IncrementalState.can_prestige()

	var banner := PanelContainer.new()
	banner.add_theme_stylebox_override("panel", _make_brass_panel(Color(0.09, 0.06, 0.19, 0.96), Color("#c084fc"), 10))
	_upgrade_list_box.add_child(banner)

	var bv := VBoxContainer.new()
	bv.add_theme_constant_override("separation", 8)
	banner.add_child(bv)

	var info_lbl := Label.new()
	info_lbl.text = "점포 확장 #%d  |  보유 황금 토큰: %d  |  이번 런 누적 금화: %d / %d+\n[유지] 도감 · 진열장 · 숙련도 · 황금 토큰   |   [초기화] 금화 · 룬 조각 · 일반 개조 · 교대" % [
		IncrementalState.prestige_count,
		IncrementalState.golden_tokens,
		int(IncrementalState.run_coins),
		int(IncrementalState.PRESTIGE_MIN_RUN_COINS),
	]
	info_lbl.add_theme_font_size_override("font_size", 15)
	info_lbl.add_theme_color_override("font_color", Color("#f5d0fe"))
	info_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bv.add_child(info_lbl)

	var note_lbl := Label.new()
	note_lbl.text = "※ 확장 시 금화·룬 조각·일반 개조가 초기화되지만 [3D 트로피 도감 · 황금 토큰 · 영구 개조]는 영구 유지됩니다!"
	note_lbl.add_theme_font_size_override("font_size", 13)
	note_lbl.add_theme_color_override("font_color", Color("#d8b4fe"))
	note_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bv.add_child(note_lbl)

	var reset_btn := Button.new()
	reset_btn.custom_minimum_size = Vector2(0, 44)
	if can_p:
		reset_btn.text = "★ 지금 점포 확장 실행 -> 황금 토큰 +%d 획득!" % pending
		_style_arcade_btn(reset_btn, Color("#701a75"), Color("#f472b6"), Color("#fde047"), 16)
	else:
		reset_btn.text = "점포 확장 잠김 (이번 런 누적 금화 %d 이상 필요)" % int(IncrementalState.PRESTIGE_MIN_RUN_COINS)
		reset_btn.disabled = true
		_style_arcade_btn(reset_btn, Color("#1c1917"), Color("#57534e"), Color("#a8a29e"), 14)
	reset_btn.pressed.connect(func():
		var gained: int = IncrementalState.perform_prestige()
		if gained > 0:
			AudioManager.play_sfx("jackpot", 1.15)
	)
	bv.add_child(reset_btn)

	for u in UpgradeTreeData.PRESTIGE_UPGRADES:
		var uid: String = String(u["id"])
		var lv: int = IncrementalState.get_prestige_level(uid)
		var max_lv: int = int(u["max_level"])
		var cost: int = UpgradeTreeData.get_prestige_cost(uid, lv)
		var can_buy: bool = IncrementalState.can_buy_prestige_upgrade(uid)

		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", _make_brass_panel(Color(0.11, 0.08, 0.22, 0.94) if can_buy else Color(0.07, 0.06, 0.12, 0.90), Color("#d4a23c") if can_buy else Color("#475569"), 8))
		_upgrade_list_box.add_child(card)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		card.add_child(row)

		var icon_box := PanelContainer.new()
		icon_box.custom_minimum_size = Vector2(62, 62)
		icon_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		icon_box.add_theme_stylebox_override("panel", _make_brass_panel(Color(0.06, 0.05, 0.12, 0.96), Color("#fde047") if (lv >= max_lv or can_buy) else Color("#64748b"), 8))
		row.add_child(icon_box)
		var p_tex: Texture2D = _prestige_icons.get(uid, _icon_prestige) as Texture2D
		if p_tex != null:
			var p_tr := TextureRect.new()
			p_tr.texture = p_tex
			p_tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			p_tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			p_tr.custom_minimum_size = Vector2(54, 54)
			p_tr.modulate = Color.WHITE if (lv > 0 or can_buy) else Color(0.68, 0.70, 0.78, 0.92)
			icon_box.add_child(p_tr)

		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(info)

		var name_lbl := Label.new()
		name_lbl.text = "★ %s  %s (%d/%d)" % [String(u["name"]), _format_level_pips(lv, max_lv), lv, max_lv]
		name_lbl.add_theme_font_size_override("font_size", 15)
		name_lbl.add_theme_color_override("font_color", Color("#fde047") if can_buy else Color("#f5d0fe"))
		info.add_child(name_lbl)

		var desc_lbl := Label.new()
		desc_lbl.text = String(u["desc"])
		desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_lbl.add_theme_font_size_override("font_size", 13)
		desc_lbl.add_theme_color_override("font_color", Color("#d6d3d1"))
		info.add_child(desc_lbl)

		var buy_btn := Button.new()
		buy_btn.custom_minimum_size = Vector2(140, 44)
		if lv >= max_lv:
			buy_btn.text = "MAX 완료"
			buy_btn.disabled = true
			_style_arcade_btn(buy_btn, Color("#713f12"), Color("#fde047"), Color("#fef08a"), 14)
		else:
			buy_btn.text = "토큰 %d" % cost
			buy_btn.disabled = not can_buy
			_style_arcade_btn(buy_btn, Color("#581c87") if can_buy else Color("#1c1917"), Color("#f472b6") if can_buy else Color("#57534e"), Color("#fde047") if can_buy else Color("#78716c"), 15)
			buy_btn.pressed.connect(func():
				if IncrementalState.buy_prestige_upgrade(uid):
					AudioManager.play_sfx("anvil_strike", -4.0, 1.22)
			)
		row.add_child(buy_btn)



func _build_collection_panel_contents() -> void:
	var is_p: bool = _is_portrait_ui()
	var f_head: int = 14 if is_p else 13
	var f_sub: int = 11 if is_p else 11

	# 1) Compact Arcane Codex Summary Strip
	var pity_banner := PanelContainer.new()
	pity_banner.add_theme_stylebox_override("panel", _make_brass_panel(Color(0.06, 0.08, 0.17, 0.96), Color("#38bdf8"), 10))
	_upgrade_list_box.add_child(pity_banner)

	var pv := VBoxContainer.new()
	pv.add_theme_constant_override("separation", 4)
	pity_banner.add_child(pv)

	var remain: int = maxi(0, IncrementalState.PITY_THRESHOLD - IncrementalState.pity_counter)
	var pity_lbl := Label.new()
	pity_lbl.text = "◆ 유물 도감 %d / %d종  ·  진열장 +%.1f/s  ·  황금 천장 %d/%d (%d회 남음)" % [
		IncrementalState.trophy_collection.size(),
		PrizeCatalog.PRIZES.size(),
		IncrementalState.get_passive_cps(),
		IncrementalState.pity_counter,
		IncrementalState.PITY_THRESHOLD,
		remain,
	]
	pity_lbl.add_theme_font_size_override("font_size", f_head)
	pity_lbl.add_theme_color_override("font_color", Color("#fde047"))
	pity_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pv.add_child(pity_lbl)

	var buff_summary := Label.new()
	buff_summary.text = "활성 스탯: 인양력 %.2fkg · 자력 x%.2f · 마찰 x%.2f · 눈사태 %.1fs · 도전과제 %d/%d" % [
		IncrementalState.get_lift_capacity_kg(),
		IncrementalState.get_magnet_radius_mult(),
		IncrementalState.get_prong_friction_mult(),
		IncrementalState.get_avalanche_window(),
		IncrementalState.unlocked_milestones.size(),
		MilestoneData.ORDER.size(),
	]
	buff_summary.add_theme_font_size_override("font_size", f_sub)
	buff_summary.add_theme_color_override("font_color", Color("#bae6fd"))
	buff_summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pv.add_child(buff_summary)

	# 2) 3 Claw Evolution Visual Emblem Cards (Custom 256px Arcane Icons)
	var evo_row := HBoxContainer.new()
	evo_row.add_theme_constant_override("separation", 8)
	_upgrade_list_box.add_child(evo_row)
	for eid in ClawEvolutionData.get_all_ids():
		var ed: Dictionary = ClawEvolutionData.get_evolution(eid)
		var ok: bool = IncrementalState.has_evolution(eid)
		var ecol := Color(String(ed.get("color", "#fde047")))
		var ecard := PanelContainer.new()
		ecard.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ecard.add_theme_stylebox_override("panel", _make_brass_panel(
			Color(0.11, 0.08, 0.20, 0.95) if ok else Color(0.06, 0.06, 0.12, 0.90),
			ecol if ok else Color("#475569"),
			8
		))
		evo_row.add_child(ecard)
		var evb := VBoxContainer.new()
		evb.alignment = BoxContainer.ALIGNMENT_CENTER
		evb.add_theme_constant_override("separation", 4)
		ecard.add_child(evb)
		var e_tr := TextureRect.new()
		e_tr.texture = _evo_icons.get(eid, _icon_prestige) as Texture2D
		e_tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		e_tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		e_tr.custom_minimum_size = Vector2(54, 54) if is_p else Vector2(64, 64)
		e_tr.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		e_tr.modulate = Color.WHITE if ok else Color(0.35, 0.38, 0.48, 0.72)
		evb.add_child(e_tr)
		var e_name := Label.new()
		e_name.text = String(ed["name"])
		e_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		e_name.add_theme_font_size_override("font_size", 11 if is_p else 12)
		e_name.add_theme_color_override("font_color", ecol if ok else Color("#94a3b8"))
		evb.add_child(e_name)
		var e_st := Label.new()
		e_st.text = "★ 각성 완료" if ok else "잠김"
		e_st.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		e_st.add_theme_font_size_override("font_size", 10)
		e_st.add_theme_color_override("font_color", Color("#fde047") if ok else Color("#64748b"))
		evb.add_child(e_st)

	# 3) Visual 3D Relic Icon Grid grouped by Tier 1 / Tier 2 / Tier 3
	for tier_id in [1, 2, 3]:
		var sdef: Dictionary = PrizeCatalog.TIER_SET_BONUSES[tier_id]
		var count: int = IncrementalState.get_tier_discovery_count(tier_id)
		var achieved: bool = IncrementalState.has_tier_set_bonus(tier_id)

		var tier_card := PanelContainer.new()
		tier_card.add_theme_stylebox_override("panel", _make_brass_panel(
			Color(0.14, 0.11, 0.05, 0.95) if achieved else Color(0.07, 0.06, 0.13, 0.94),
			Color("#fde047") if achieved else Color("#b88e44"),
			8
		))
		_upgrade_list_box.add_child(tier_card)

		var tv := VBoxContainer.new()
		tv.add_theme_constant_override("separation", 8)
		tier_card.add_child(tv)

		var thdr := Label.new()
		thdr.text = "T%d %s (%d/5) — %s" % [tier_id, String(sdef["name"]), count, String(sdef["desc"])]
		thdr.add_theme_font_size_override("font_size", f_head)
		thdr.add_theme_color_override("font_color", Color("#fde047") if achieved else Color("#fcd34d"))
		thdr.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tv.add_child(thdr)

		var grid := GridContainer.new()
		grid.columns = 3 if is_p else 5
		grid.add_theme_constant_override("h_separation", 8)
		grid.add_theme_constant_override("v_separation", 8)
		tv.add_child(grid)

		var tier_prizes: Array[String] = PrizeCatalog.get_native_prizes_for_tier(tier_id)
		for pid in tier_prizes:
			var pdef: Dictionary = PrizeCatalog.PRIZES[pid]
			var discovered: bool = IncrementalState.trophy_collection.has(pid)
			var best_v: String = String(IncrementalState.trophy_collection[pid].get("best_variant", "normal")) if discovered else "none"
			var rim_c: Color = Color("#c084fc") if best_v == "holo" else (Color("#fde047") if best_v == "gold" else (Color("#d4a23c") if discovered else Color("#334155")))
			var bg_c: Color = Color(0.14, 0.09, 0.24, 0.95) if best_v == "holo" else (Color(0.18, 0.13, 0.05, 0.95) if best_v == "gold" else (Color(0.09, 0.08, 0.16, 0.94) if discovered else Color(0.05, 0.05, 0.09, 0.90)))

			var tile := PanelContainer.new()
			tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			tile.add_theme_stylebox_override("panel", _make_brass_panel(bg_c, rim_c, 8))
			grid.add_child(tile)

			var vb := VBoxContainer.new()
			vb.alignment = BoxContainer.ALIGNMENT_CENTER
			vb.add_theme_constant_override("separation", 3)
			tile.add_child(vb)

			var icon_tex: Texture2D = _codex_icons.get(pid, _icon_trophy) as Texture2D
			var tr := TextureRect.new()
			tr.texture = icon_tex
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			tr.custom_minimum_size = Vector2(68, 68) if is_p else Vector2(82, 82)
			tr.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			tr.modulate = Color.WHITE if discovered else Color(0.24, 0.26, 0.34, 0.72)
			vb.add_child(tr)

			var n_lbl := Label.new()
			n_lbl.text = String(pdef["name"]) if discovered else "??? (T%d)" % tier_id
			n_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			n_lbl.add_theme_font_size_override("font_size", 11)
			n_lbl.add_theme_color_override("font_color", Color("#fef08a") if best_v == "gold" else (Color("#e9d5ff") if best_v == "holo" else (Color("#f1f5f9") if discovered else Color("#64748b"))))
			n_lbl.clip_text = true
			vb.add_child(n_lbl)

			var sub_lbl := Label.new()
			if discovered:
				var mult: float = float(PrizeCatalog.VARIANT_MULTS.get(best_v, 1.0))
				var cps_val: float = float(pdef["base_cps"]) * mult
				var tag_v: String = "◈홀로" if best_v == "holo" else ("★골드" if best_v == "gold" else "일반")
				sub_lbl.text = "%s · +%.1f/s" % [tag_v, cps_val]
				sub_lbl.add_theme_color_override("font_color", rim_c)
			else:
				sub_lbl.text = "미발견"
				sub_lbl.add_theme_color_override("font_color", Color("#475569"))
			sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			sub_lbl.add_theme_font_size_override("font_size", 10)
			vb.add_child(sub_lbl)

			if discovered:
				var inspect_btn := Button.new()
				inspect_btn.text = "3D 보기"
				inspect_btn.custom_minimum_size = Vector2(0, 22)
				_style_arcade_btn(inspect_btn, Color(0.12, 0.09, 0.20, 0.90), rim_c, Color("#fef9c3"), 10)
				var pid_cap: String = pid
				inspect_btn.pressed.connect(func():
					EventBus.trophy_inspected.emit(pid_cap)
				)
				vb.add_child(inspect_btn)

func _show_shift_summary(summary: Dictionary) -> void:
	var can_double: bool = bool(summary.get("can_double_or_nothing", false))
	var outcome: String = String(summary.get("double_outcome", ""))
	var delta_c: float = float(summary.get("double_delta", 0.0))

	if _shift_title_lbl != null:
		if outcome == "won":
			_shift_title_lbl.text = "★ 더블 업 대박 정산!"
			_shift_title_lbl.add_theme_color_override("font_color", Color("#fde047"))
		elif outcome == "lost":
			_shift_title_lbl.text = "교대 정산 완료 (더블 업 실패)"
			_shift_title_lbl.add_theme_color_override("font_color", Color("#fca5a5"))
		elif can_double:
			_shift_title_lbl.text = "교대 정산 — 더블 업"
			_shift_title_lbl.add_theme_color_override("font_color", Color("#fcd34d"))
		else:
			_shift_title_lbl.text = "교대 정산 완료"
			_shift_title_lbl.add_theme_color_override("font_color", Color("#fcd34d"))

	var txt: String = "교대 #%d 결과\n추출 성공: %d회 / 실패: %d회\n획득 금화: +%d (룬 조각 +%d)\n진열장 패시브: +%.1f 금화/초" % [
		int(summary.get("shift_number", 1)),
		int(summary.get("captures", 0)),
		int(summary.get("misses", 0)),
		int(summary.get("coins_earned", 0)),
		int(summary.get("scrap_earned", 0)),
		float(summary.get("passive_cps", 0.0)),
	]
	if float(summary.get("vacuum_coins", 0.0)) > 0.0:
		txt += "\n구티어 자동 수거 드론: +%d 금화" % int(summary["vacuum_coins"])
	if outcome == "won":
		txt += "\n★ 더블 업 대성공! 보너스 +%d 금화 추가 획득!" % int(delta_c)
	elif outcome == "lost":
		txt += "\n◆ 더블 업 실패: %d 금화 반납 (나머지 수익 안전 보존)" % int(delta_c)
	var pend: int = int(summary.get("pending_tokens", 0))
	if pend > 0:
		txt += "\n★ 점포 확장 가능! 지금 환생 시 황금 토큰 +%d" % pend
	_shift_summary_lbl.text = txt

	if _btn_double_or_nothing != null:
		_btn_double_or_nothing.visible = can_double
		if can_double:
			var st: int = int(summary.get("double_stake", 0.0))
			var ls: int = int(summary.get("double_loss", 0.0))
			var est_pct: int = int(summary.get("double_est_success_pct", IncrementalState.get_double_or_nothing_est_success_pct()))
			if _is_portrait_ui():
				_btn_double_or_nothing.text = "★ 1회 더블 업 도박!\n성공 +%d / 실패 -%d (75%%) · 예상 %d%%" % [st, ls, est_pct]
			else:
				_btn_double_or_nothing.text = "★ 1회 더블 업 도박! (성공 +%d / 실패 -%d [75%%] · 예상 성공률 %d%%)" % [st, ls, est_pct]
	if _btn_next_shift != null:
		_btn_next_shift.text = "안전 정산 · 다음 교대" if can_double else "다음 교대 시작"

	_rebuild_synergy_cards(summary.get("synergy_choices", []), String(summary.get("selected_synergy", "")))
	_shift_modal.visible = true
	_sync_modal_ux_state(_btn_double_or_nothing if can_double else _btn_next_shift)


func _rebuild_synergy_cards(choices: Array, selected_id: String) -> void:
	if _synergy_card_row == null:
		return
	for child in _synergy_card_row.get_children():
		child.queue_free()
	_synergy_card_buttons.clear()
	var has_choices: bool = choices.size() > 0
	if _synergy_header_lbl != null:
		_synergy_header_lbl.visible = has_choices
	_synergy_card_row.visible = has_choices
	if _btn_synergy_skip != null:
		_btn_synergy_skip.visible = has_choices
	if not has_choices:
		return
	var is_p: bool = _is_portrait_ui()
	_synergy_card_row.columns = 1 if is_p else 3
	for raw_id in choices:
		var mid: String = String(raw_id)
		var mdef: Dictionary = SynergyModuleData.get_module(mid)
		if mdef.is_empty():
			continue
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(0, 68) if is_p else Vector2(186, 92)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		btn.pressed.connect(func():
			if IncrementalState.select_next_synergy(mid):
				_update_synergy_card_styles(mid)
		)
		_synergy_card_row.add_child(btn)
		_synergy_card_buttons[mid] = btn
	_update_synergy_card_styles(selected_id)


func _update_synergy_card_styles(selected_id: String) -> void:
	for mid in _synergy_card_buttons.keys():
		var btn: Button = _synergy_card_buttons[mid]
		var mdef: Dictionary = SynergyModuleData.get_module(String(mid))
		var is_sel: bool = (String(mid) == selected_id)
		var is_to: bool = bool(mdef.get("is_tradeoff", false))
		var tag_str: String = "[★ 선택됨]" if is_sel else (("[! 대가]") if is_to else ("[%s]" % String(mdef.get("tag", ""))))
		btn.text = "%s %s\n%s" % [tag_str, String(mdef.get("short_name", mid)), String(mdef.get("desc", ""))]
		var accent := Color(String(mdef.get("color", "#38bdf8")))
		var f_syn: int = 15 if _is_portrait_ui() else 13
		if is_sel:
			_style_arcade_btn(btn, Color(0.18, 0.24, 0.12, 0.98), Color("#fde047"), Color("#fef08a"), f_syn)
		elif is_to:
			_style_arcade_btn(btn, Color(0.20, 0.08, 0.08, 0.96), Color("#fb7185"), Color("#fecdd3"), f_syn)
		else:
			_style_arcade_btn(btn, Color(0.11, 0.10, 0.09, 0.95), accent, Color("#f5f5f4"), f_syn)
	if _btn_synergy_skip != null:
		var f_sk: int = 14 if _is_portrait_ui() else 12
		if selected_id == "":
			_btn_synergy_skip.text = "★ 시너지 미장착 (스킵 선택됨)"
			_style_arcade_btn(_btn_synergy_skip, Color("#292524"), Color("#fde047"), Color("#fef08a"), f_sk)
		else:
			_btn_synergy_skip.text = "시너지 모듈 미장착 (스킵)"
			_style_arcade_btn(_btn_synergy_skip, Color("#1c1917"), Color("#78716c"), Color("#d6d3d1"), f_sk)


func _show_toast(msg: String, accent: Color) -> void:
	_toast_label.text = msg
	_toast_label.add_theme_color_override("font_color", accent)
	_toast_panel.visible = true
	_toast_timer = 2.6


func _on_milestone_unlocked(_mid: String, mdef: Dictionary) -> void:
	_ms_queue.append(mdef)
	if _ms_toast_timer <= 0.0:
		_pop_next_milestone_toast()
	if _upgrade_modal != null and _upgrade_modal.visible and _selected_cat == "collection":
		_rebuild_upgrade_list()


func _pop_next_milestone_toast() -> void:
	if _ms_toast_panel == null or _ms_queue.is_empty():
		return
	var mdef: Dictionary = _ms_queue.pop_front()
	var accent_col := Color(String(mdef.get("accent", "#fde047")))
	var icon_s: String = String(mdef.get("icon", "★"))
	_ms_toast_kicker.text = "%s 도전과제 달성! (%d/%d)" % [icon_s, IncrementalState.unlocked_milestones.size(), MilestoneData.ORDER.size()]
	_ms_toast_kicker.add_theme_color_override("font_color", accent_col)
	_ms_toast_title.text = String(mdef.get("title", ""))
	_ms_toast_desc.text = String(mdef.get("desc", ""))
	var r_txt: String = MilestoneData.format_reward_text(mdef)
	_ms_toast_reward.text = "보상 지급: " + r_txt if r_txt != "" else ""
	_ms_toast_panel.add_theme_stylebox_override("panel", _make_brass_panel(Color(0.09, 0.065, 0.04, 0.96), accent_col, 12))
	_ms_toast_panel.visible = true
	_ms_toast_panel.modulate.a = 0.0
	_ms_toast_timer = _ms_toast_duration


func _step_milestone_toast(real_dt: float) -> void:
	if _ms_toast_panel == null:
		return
	if _ms_toast_timer > 0.0:
		_ms_toast_timer = maxf(0.0, _ms_toast_timer - real_dt)
		var elapsed: float = _ms_toast_duration - _ms_toast_timer
		var alpha: float = 1.0
		if elapsed < 0.20:
			alpha = clampf(elapsed / 0.20, 0.0, 1.0)
		elif _ms_toast_timer < 0.45:
			alpha = clampf(_ms_toast_timer / 0.45, 0.0, 1.0)
		_ms_toast_panel.modulate.a = alpha
		if _ms_toast_timer <= 0.0:
			_ms_toast_panel.visible = false
			if not _ms_queue.is_empty():
				_pop_next_milestone_toast()


func _refresh_hud() -> void:
	if _lbl_coins == null:
		return
	var is_p_hud: bool = _is_portrait_ui()
	_lbl_coins.text = "%d" % int(IncrementalState.coins)
	_lbl_scrap.text = "룬 조각 %d" % IncrementalState.scrap
	_lbl_tokens.text = "토큰 %d" % IncrementalState.golden_tokens
	if IncrementalState.double_or_nothing_active:
		_lbl_energy.text = "1회"
		_lbl_energy.add_theme_color_override("font_color", Color("#fcd34d"))
	else:
		_lbl_energy.text = "%d/%d" % [IncrementalState.energy_left, IncrementalState.get_max_energy()]
		_lbl_energy.add_theme_color_override("font_color", Color("#7dd3fc"))
	_lbl_capacity.text = "인양 %.2fkg" % IncrementalState.get_lift_capacity_kg()
	_lbl_trophies.text = "%d/%d" % [IncrementalState.trophy_collection.size(), PrizeCatalog.PRIZES.size()]
	if _success_pct_lbl != null:
		_success_pct_lbl.text = "%d%%" % IncrementalState.get_double_or_nothing_est_success_pct()
	if _lbl_synergy != null:
		if IncrementalState.active_synergy_id != "":
			var mdef: Dictionary = SynergyModuleData.get_module(IncrementalState.active_synergy_id)
			_lbl_synergy.visible = false
			if not mdef.is_empty():
				_lbl_synergy.text = "★ 모듈: %s" % String(mdef["short_name"])
		else:
			_lbl_synergy.visible = false
	if _lbl_evolutions != null:
		var evo_tags: PackedStringArray = []
		for eid in ClawEvolutionData.get_all_ids():
			if IncrementalState.has_evolution(eid):
				var edef: Dictionary = ClawEvolutionData.get_evolution(eid)
				evo_tags.append("[%s]" % String(edef.get("short_name", eid)))
		if evo_tags.size() > 0:
			_lbl_evolutions.text = "★ 진화: %s" % " ".join(evo_tags)
		_lbl_evolutions.visible = false
	if _lbl_combo != null:
		_lbl_combo.visible = false
	if _lbl_pity != null:
		_lbl_pity.text = "천장 %d/%d" % [IncrementalState.pity_counter, IncrementalState.PITY_THRESHOLD]

	if not is_p_hud:
		if _btn_prestige != null:
			var pend: int = IncrementalState.get_pending_prestige_tokens()
			_btn_prestige.text = ("확장 +%d" % pend) if pend > 0 else "확장"
			_style_arcade_btn(_btn_prestige, Color("#14100c"), Color("#fcd34d") if pend > 0 else Color("#d4a23c"), Color("#fcd34d") if pend > 0 else Color("#fef3c7"), 20)
		if _btn_upg != null:
			var aff: int = IncrementalState.get_affordable_upgrade_count()
			_btn_upg.text = ("개조(%d)" % aff) if aff > 0 else "개조"
			_btn_upg.custom_minimum_size = Vector2(138, 42) if aff > 0 else Vector2(104, 42)
			_style_arcade_btn(_btn_upg, Color("#24180d") if aff > 0 else Color("#14100c"), Color("#fcd34d") if aff > 0 else Color("#d4a23c"), Color("#fcd34d"), 20)
			_set_btn_png_icon(_btn_upg, _icon_upgrade, 22)
	else:
		if _menu_upg_lbl != null:
			var aff_p: int = IncrementalState.get_affordable_upgrade_count()
			_menu_upg_lbl.text = "개조"
			_menu_upg_lbl.add_theme_color_override("font_color", Color("#fef08a") if aff_p > 0 else Color("#fcd34d"))
