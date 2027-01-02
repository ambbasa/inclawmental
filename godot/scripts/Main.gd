extends Node

## Inclawmental Main Orchestrator — Clawmancer-parity 3D Rendering Pipeline.
## Uses SubViewport + WorldView + ProceduralSkyMaterial IBL + ACES Color Grading +
## 2-Point Key/Fill Lighting + Responsive Portrait/Landscape Camera + Front/Side Aim Toggle.

var sub_vp: SubViewport
var vp_view: WorldView
var _backdrop_rect: TextureRect
var _bg_portrait_tex: Texture2D
var _bg_landscape_tex: Texture2D
var _window_clip: Control
var _glass_glare_rect: TextureRect
var _frame_layer: CanvasLayer
var _frame_rect: TextureRect
var _frame_portrait_tex: Texture2D
var _frame_pc_tex: Texture2D
var _frame_layout: Dictionary = {}
var _window_screen_rect: Rect2 = Rect2()
var world_env: WorldEnvironment
var key_light: DirectionalLight3D
var fill_light: DirectionalLight3D
var camera: Camera3D
var claw_stage: ClawStage
var trophy_shelf: TrophyShelf3D
var auto_claw: AutoClawController
var hud: IncrementalHUD

var _side_view: bool = false
var _base_cam_pos := Vector3(0.45, 1.10, 5.25)
var _cam_target := Vector3(0.45, 0.96, 0.0)
var _cam_trauma: float = 0.0
var _cam_yaw_deg: float = 0.0
var _cam_pitch_deg: float = 0.0
var _cam_yaw_cur: float = 0.0
var _cam_pitch_cur: float = 0.0
var _cam_dragging: bool = false
var _cam_drag_last: Vector2 = Vector2.ZERO
var _last_angled_3d: bool = false
var _base_fov: float = 50.0
var _fov_punch: float = 0.0
var _evo_reveal_timer: float = 0.0
var _evo_reveal_duration: float = 1.65
var _evo_reveal_focus := Vector3(0.0, 1.65, 0.0)
var _last_hovered_trophy: String = ""

const PORTRAIT_REF_SIZE := Vector2i(430, 932)
const LANDSCAPE_REF_SIZE := Vector2i(1280, 720)


func _ready() -> void:
	_update_content_scale()
	_build_viewport_and_world()
	_build_camera()
	_build_stages()
	_build_ui()

	ProfileManager.apply_to_subviewport(sub_vp, get_viewport())
	_apply_world_profile(ProfileManager.profile)
	_update_responsive_camera()

	get_viewport().size_changed.connect(_on_viewport_resized)
	EventBus.profile_changed.connect(_apply_world_profile)
	EventBus.camera_shake_requested.connect(func(t: float):
		_cam_trauma = minf(1.0, _cam_trauma + t)
	)
	EventBus.camera_zoom_punch_requested.connect(func(delta_fov: float, _dur: float):
		_fov_punch = delta_fov
	)
	EventBus.evolution_unlocked.connect(_start_evolution_reveal)
	AudioManager.play_bgm("bgm_workshop")


func toggle_side_view() -> void:
	_side_view = not _side_view
	if not _side_view:
		_cam_yaw_deg = 0.0
		_cam_pitch_deg = 0.0
	_update_responsive_camera()
	EventBus.toast_requested.emit("측면 조준 시점" if _side_view else "정면 아케이드 시점", Color("#fcd34d"))


func _is_angled_3d_view() -> bool:
	return _side_view or absf(_cam_yaw_deg) > 0.5 or absf(_cam_pitch_deg) > 0.5 or absf(_cam_yaw_cur) > 0.5 or absf(_cam_pitch_cur) > 0.5


func set_camera_preset(preset: String) -> void:
	_side_view = false
	match preset:
		"left":
			_cam_yaw_deg = -36.0
			_cam_pitch_deg = 8.0
		"right":
			_cam_yaw_deg = 36.0
			_cam_pitch_deg = 8.0
		"top":
			_cam_yaw_deg = 0.0
			_cam_pitch_deg = 28.0
		_:
			_cam_yaw_deg = 0.0
			_cam_pitch_deg = 0.0
	_update_responsive_camera()


func _update_content_scale() -> void:
	var win := get_window()
	if win == null:
		return
	var win_sz: Vector2i = win.size
	if win_sz.x <= 0 or win_sz.y <= 0:
		return
	var target: Vector2i = PORTRAIT_REF_SIZE if (win_sz.y > win_sz.x) else LANDSCAPE_REF_SIZE
	if win.content_scale_size != target:
		win.content_scale_size = target


func _on_viewport_resized() -> void:
	_update_content_scale()
	ProfileManager.apply_to_subviewport(sub_vp, get_viewport())
	_update_responsive_camera()


func _update_responsive_camera() -> void:
	if camera == null:
		return
	var win := get_window()
	var phys_sz := Vector2(win.size) if (win != null and win.size.x > 0 and win.size.y > 0) else get_viewport().get_visible_rect().size
	var is_portrait: bool = phys_sz.y > phys_sz.x and phys_sz.x > 0.0
	if trophy_shelf != null:
		trophy_shelf.visible = false
	if _backdrop_rect != null:
		var target_bg: Texture2D = _bg_portrait_tex if is_portrait else _bg_landscape_tex
		if target_bg != null and _backdrop_rect.texture != target_bg:
			_backdrop_rect.texture = target_bg
	_update_frame_overlay(is_portrait)
	var angled_3d: bool = _is_angled_3d_view()
	if claw_stage != null and claw_stage.visuals != null:
		claw_stage.visuals.set_exterior_3d_visible(angled_3d)
	if _side_view:
		camera.keep_aspect = Camera3D.KEEP_WIDTH if is_portrait else Camera3D.KEEP_HEIGHT
		_base_fov = 46.0 if is_portrait else 48.0
		_base_cam_pos = Vector3(3.15, 1.32, 0.08) if is_portrait else Vector3(3.45, 1.24, 0.08)
		_cam_target = Vector3(0.0, 0.90, 0.08) if is_portrait else Vector3(0.0, 0.82, 0.08)
	elif angled_3d:
		camera.keep_aspect = Camera3D.KEEP_WIDTH if is_portrait else Camera3D.KEEP_HEIGHT
		_base_fov = 44.0 if is_portrait else 45.0
		_base_cam_pos = Vector3(0.0, 1.36, 6.35) if is_portrait else Vector3(0.0, 1.32, 7.45)
		_cam_target = Vector3(0.0, 1.22, 0.0) if is_portrait else Vector3(0.0, 1.16, 0.0)
	else:
		# Mathematically align 3D interior to the exact 2D frame transparent window across all aspect ratios
		var vp: Vector2 = get_viewport().get_visible_rect().size
		camera.keep_aspect = Camera3D.KEEP_HEIGHT
		_base_fov = 46.0
		var tan_half: float = tan(deg_to_rad(_base_fov * 0.5))
		var wr: Rect2 = _window_screen_rect
		if vp.y > 0.0 and wr.size.x > 10.0 and wr.size.y > 10.0:
			var target_w: float = 2.18 if is_portrait else 2.38
			var target_h: float = 2.66 if is_portrait else 2.52
			var h_vp_h: float = target_h / (wr.size.y / vp.y)
			var h_vp_w: float = target_w / (wr.size.x / vp.y)
			var h_vp: float = minf(h_vp_h, h_vp_w)
			var cam_z: float = clampf(h_vp / (2.0 * tan_half), 3.8, 12.0)
			var win_center: Vector2 = wr.position + wr.size * 0.5
			var dx_frac: float = (win_center.x - vp.x * 0.5) / vp.y
			var dy_frac: float = (win_center.y - vp.y * 0.5) / vp.y
			var interior_y: float = 1.34 if is_portrait else 1.36
			var look_x: float = -dx_frac * h_vp
			var look_y: float = interior_y + dy_frac * h_vp
			_base_cam_pos = Vector3(look_x, look_y + 0.08, cam_z)
			_cam_target = Vector3(look_x, look_y, 0.0)
		elif is_portrait:
			_base_cam_pos = Vector3(0.0, 1.36, 7.60)
			_cam_target = Vector3(0.0, 1.24, 0.0)
		else:
			_base_cam_pos = Vector3(0.0, 1.46, 8.40)
			_cam_target = Vector3(0.0, 1.36, 0.0)
	camera.fov = _base_fov
	camera.position = _base_cam_pos
	camera.look_at(_cam_target, Vector3.UP)


func _start_evolution_reveal(_evo_id: String, _evo_def: Dictionary) -> void:
	if hud != null:
		hud.close_upgrade_modal_for_reveal()
	if claw_stage != null and is_instance_valid(claw_stage.claw_hub):
		_evo_reveal_focus = claw_stage.claw_hub.global_position
	else:
		_evo_reveal_focus = Vector3(0.0, 1.65, 0.0)
	_evo_reveal_timer = _evo_reveal_duration


func _process(delta: float) -> void:
	if camera == null:
		return
	var real_dt: float = minf(delta / maxf(Engine.time_scale, 0.0001), 0.05)
	_cam_yaw_cur = lerpf(_cam_yaw_cur, _cam_yaw_deg, clampf(real_dt * 10.0, 0.0, 1.0))
	_cam_pitch_cur = lerpf(_cam_pitch_cur, _cam_pitch_deg, clampf(real_dt * 10.0, 0.0, 1.0))
	var now_angled: bool = _is_angled_3d_view()
	if now_angled != _last_angled_3d:
		_last_angled_3d = now_angled
		_update_responsive_camera()
	var cam_base := _base_cam_pos
	var cam_look := _cam_target
	var cam_fov := _base_fov
	if not _side_view and (absf(_cam_yaw_cur) > 0.05 or absf(_cam_pitch_cur) > 0.05):
		var offset: Vector3 = _base_cam_pos - _cam_target
		var pitch_rad: float = deg_to_rad(-_cam_pitch_cur)
		var yaw_rad: float = deg_to_rad(_cam_yaw_cur)
		offset = offset.rotated(Vector3.RIGHT, pitch_rad)
		offset = offset.rotated(Vector3.UP, yaw_rad)
		cam_base = _cam_target + offset

	if _evo_reveal_timer > 0.0:
		_evo_reveal_timer = maxf(0.0, _evo_reveal_timer - real_dt)
		if claw_stage != null and is_instance_valid(claw_stage.claw_hub):
			_evo_reveal_focus = _evo_reveal_focus.lerp(claw_stage.claw_hub.global_position, clampf(real_dt * 12.0, 0.0, 1.0))
		var elapsed: float = _evo_reveal_duration - _evo_reveal_timer
		var w: float = 1.0
		if elapsed < 0.25:
			w = smoothstep(0.0, 0.25, elapsed)
		elif _evo_reveal_timer < 0.55:
			w = smoothstep(0.0, 0.55, _evo_reveal_timer)
		var zoom_pos := _evo_reveal_focus + Vector3(0.0, -0.08, 2.05)
		cam_base = _base_cam_pos.lerp(zoom_pos, w)
		cam_look = _cam_target.lerp(_evo_reveal_focus, w)
		cam_fov = lerpf(_base_fov, _base_fov - 12.0, w)

	if _cam_trauma > 0.0:
		_cam_trauma = maxf(0.0, _cam_trauma - real_dt * 2.4)
		var mag: float = _cam_trauma * _cam_trauma * 0.09
		camera.position = cam_base + Vector3(
			randf_range(-mag, mag),
			randf_range(-mag, mag),
			0.0
		)
	else:
		camera.position = cam_base
	camera.look_at(cam_look, Vector3.UP)

	if absf(_fov_punch) > 0.05:
		_fov_punch = lerpf(_fov_punch, 0.0, clampf(real_dt * 10.0, 0.0, 1.0))
		camera.fov = cam_fov + _fov_punch
	else:
		camera.fov = cam_fov


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var kev_esc: InputEventKey = event as InputEventKey
		if kev_esc.keycode == KEY_ESCAPE and hud != null:
			if hud.is_settings_open():
				hud.close_settings_modal()
				return
			if hud.is_trophy_inspect_open():
				hud.close_trophy_inspect()
				return
			if IncrementalState.is_upgrade_modal_open:
				hud.toggle_upgrade_modal()
				return
	if IncrementalState.is_shift_summary_open or IncrementalState.is_upgrade_modal_open:
		if _last_hovered_trophy != "":
			_last_hovered_trophy = ""
			if trophy_shelf != null:
				trophy_shelf.set_hovered_trophy("")
			EventBus.trophy_hovered.emit("", Vector2.ZERO)
		return
	if event is InputEventScreenTouch:
		var st_ev := event as InputEventScreenTouch
		if st_ev.pressed and (_is_angled_3d_view() or _window_screen_rect.has_point(st_ev.position)):
			_cam_dragging = true
			_cam_drag_last = st_ev.position
		elif not st_ev.pressed:
			_cam_dragging = false
	if event is InputEventScreenDrag and _cam_dragging:
		var sd_ev := event as InputEventScreenDrag
		_side_view = false
		_cam_yaw_deg = clampf(_cam_yaw_deg - sd_ev.relative.x * 0.28, -45.0, 45.0)
		_cam_pitch_deg = clampf(_cam_pitch_deg + sd_ev.relative.y * 0.18, -4.0, 26.0)
		return
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var mb_orb := event as InputEventMouseButton
		if mb_orb.pressed and (_is_angled_3d_view() or _window_screen_rect.has_point(mb_orb.position)):
			_cam_dragging = true
			_cam_drag_last = mb_orb.position
		elif not mb_orb.pressed:
			_cam_dragging = false
	if event is InputEventMouseMotion:
		var mm_orb := event as InputEventMouseMotion
		if _cam_dragging and (mm_orb.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
			_side_view = false
			_cam_yaw_deg = clampf(_cam_yaw_deg - mm_orb.relative.x * 0.28, -45.0, 45.0)
			_cam_pitch_deg = clampf(_cam_pitch_deg + mm_orb.relative.y * 0.18, -4.0, 26.0)
			return
		if camera != null and trophy_shelf != null and vp_view != null:
			var mm: InputEventMouseMotion = event as InputEventMouseMotion
			var vp_pos_m: Vector2 = vp_view.view_transform().affine_inverse() * mm.position
			var h_pid: String = trophy_shelf.pick_trophy_from_ray(camera.project_ray_origin(vp_pos_m), camera.project_ray_normal(vp_pos_m))
			if h_pid != _last_hovered_trophy:
				_last_hovered_trophy = h_pid
				trophy_shelf.set_hovered_trophy(h_pid)
				if h_pid != "":
					AudioManager.play_sfx("ui_brass_hover", 1.18, -10.0)
				EventBus.trophy_hovered.emit(h_pid, mm.position)
			elif h_pid != "":
				EventBus.trophy_hovered.emit(h_pid, mm.position)
		return
	if event is InputEventMouseButton and event.pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		if camera != null and trophy_shelf != null and vp_view != null:
			var mb: InputEventMouseButton = event as InputEventMouseButton
			var vp_pos: Vector2 = vp_view.view_transform().affine_inverse() * mb.position
			var ray_origin: Vector3 = camera.project_ray_origin(vp_pos)
			var ray_dir: Vector3 = camera.project_ray_normal(vp_pos)
			var hit_pid: String = trophy_shelf.pick_trophy_from_ray(ray_origin, ray_dir)
			if hit_pid != "":
				AudioManager.play_sfx("ui_brass_hover", 1.05, -2.0)
				EventBus.trophy_inspected.emit(hit_pid)
				return
	if event is InputEventKey and event.pressed and not event.echo:
		var kev: InputEventKey = event as InputEventKey
		if kev.keycode == KEY_SPACE:
			if IncrementalState.auto_claw_enabled:
				IncrementalState.set_auto_claw_enabled(false)
			claw_stage.trigger_drop(false)
		elif kev.keycode == KEY_E:
			if IncrementalState.auto_claw_enabled:
				IncrementalState.set_auto_claw_enabled(false)
			claw_stage.trigger_nudge_tap()
		elif kev.keycode == KEY_R:
			claw_stage.trigger_shake()
		elif kev.keycode == KEY_V:
			toggle_side_view()
		elif kev.keycode == KEY_M:
			var is_m: bool = AudioManager.toggle_mute()
			EventBus.toast_requested.emit("사운드 음소거 ON [M]" if is_m else "사운드 음소거 OFF [M]", Color("#fcd34d"))
		elif kev.keycode == KEY_U or kev.keycode == KEY_TAB:
			hud.toggle_upgrade_modal()
		elif kev.keycode == KEY_P:
			hud.open_prestige_tab()


func _physics_process(_delta: float) -> void:
	if IncrementalState.auto_claw_enabled:
		return
	if IncrementalState.is_shift_summary_open or IncrementalState.is_upgrade_modal_open:
		claw_stage.input_move = Vector2.ZERO
		return
	# Merge virtual D-Pad (touch) + keyboard WASD/Arrows seamlessly
	var mv: Vector2 = hud.get_virtual_move() if hud != null else Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		mv.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		mv.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		mv.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		mv.y += 1.0
	claw_stage.input_move = mv.normalized() if mv.length_squared() > 0.001 else Vector2.ZERO


func _build_viewport_and_world() -> void:
	var world_layer := CanvasLayer.new()
	world_layer.name = "WorldLayer"
	world_layer.layer = 0
	add_child(world_layer)

	_bg_portrait_tex = load("res://assets/textures/bg_library_portrait.jpg") as Texture2D
	_bg_landscape_tex = load("res://assets/textures/bg_library_landscape.jpg") as Texture2D

	_backdrop_rect = TextureRect.new()
	_backdrop_rect.name = "ArcadeBackdrop"
	_backdrop_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_backdrop_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_backdrop_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_backdrop_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_backdrop_rect.modulate = Color(0.76, 0.74, 0.78, 1.0)
	_backdrop_rect.texture = _bg_landscape_tex
	world_layer.add_child(_backdrop_rect)

	sub_vp = SubViewport.new()
	sub_vp.name = "WorldSubViewport"
	sub_vp.own_world_3d = true
	sub_vp.transparent_bg = true
	sub_vp.handle_input_locally = false
	sub_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	world_layer.add_child(sub_vp)

	_window_clip = Control.new()
	_window_clip.name = "WindowClipMask"
	_window_clip.clip_contents = true
	_window_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_window_clip.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	world_layer.add_child(_window_clip)

	vp_view = WorldView.new()
	vp_view.name = "WorldTextureRect"
	vp_view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	vp_view.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	vp_view.texture = sub_vp.get_texture()
	vp_view.world = sub_vp
	_window_clip.add_child(vp_view)

	_glass_glare_rect = TextureRect.new()
	_glass_glare_rect.name = "CabinetGlassGlare"
	_glass_glare_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_glass_glare_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_glass_glare_rect.stretch_mode = TextureRect.STRETCH_SCALE
	_glass_glare_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_glass_glare_rect.texture = load("res://assets/ui/fantasy/panels/cabinet_glass_glare.png") as Texture2D
	_window_clip.add_child(_glass_glare_rect)

	# Exact Clawmancer Warm D1 Guild Environment (ProceduralSky IBL + ACES + Color Grading)
	world_env = WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.0, 0.0, 0.0, 0.0)
	env.background_energy_multiplier = 0.68
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color("#5d546a")
	sky_mat.sky_horizon_color = Color("#ffe8c2")
	sky_mat.ground_bottom_color = Color("#4a372a")
	sky_mat.ground_horizon_color = Color("#d2a874")
	env.sky = Sky.new()
	env.sky.sky_material = sky_mat
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.20
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 0.78
	env.adjustment_enabled = true
	env.adjustment_brightness = 0.94
	env.adjustment_contrast = 1.16
	env.adjustment_saturation = 1.08
	env.glow_enabled = true
	env.glow_intensity = 0.44
	env.glow_strength = 0.88
	env.glow_bloom = 0.08
	env.glow_hdr_threshold = 1.15
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT
	world_env.environment = env
	sub_vp.add_child(world_env)

	# Exact Clawmancer 2-Point Lighting (Warm Amber Key + Cool Blue Fill)
	key_light = DirectionalLight3D.new()
	key_light.name = "KeyLight"
	key_light.rotation_degrees = Vector3(-48.0, -32.0, 0.0)
	key_light.light_color = Color("#ffd494")
	key_light.light_energy = 0.78
	key_light.shadow_bias = 0.04
	sub_vp.add_child(key_light)

	fill_light = DirectionalLight3D.new()
	fill_light.name = "FillLight"
	fill_light.rotation_degrees = Vector3(-24.0, 148.0, 0.0)
	fill_light.light_color = Color("#6ba4f5")
	fill_light.light_energy = 0.56
	fill_light.shadow_enabled = false
	sub_vp.add_child(fill_light)




func _build_camera() -> void:
	camera = Camera3D.new()
	camera.name = "MainCamera"
	camera.fov = _base_fov
	camera.near = 0.1
	camera.far = 90.0
	camera.current = true
	sub_vp.add_child(camera)


func _build_stages() -> void:
	claw_stage = ClawStage.new()
	claw_stage.name = "ClawStage"
	sub_vp.add_child(claw_stage)
	claw_stage.set_stage_active(true, false)

	trophy_shelf = TrophyShelf3D.new()
	trophy_shelf.name = "TrophyShelf3D"
	sub_vp.add_child(trophy_shelf)

	auto_claw = AutoClawController.new()
	auto_claw.name = "AutoClawController"
	auto_claw.bind_stage(claw_stage)
	add_child(auto_claw)


func _load_frame_layout() -> void:
	_frame_layout = {
		"portrait": {"canvas": [1080.0, 1920.0], "window_rect": {"x": 266.0, "y": 523.0, "w": 583.0, "h": 753.0}},
		"pc": {"canvas": [1920.0, 1080.0], "window_rect": {"x": 773.0, "y": 337.0, "w": 389.0, "h": 399.0}},
	}
	if FileAccess.file_exists("res://assets/ui/fantasy/frame_layout.json"):
		var txt: String = FileAccess.get_file_as_string("res://assets/ui/fantasy/frame_layout.json")
		var parsed = JSON.parse_string(txt)
		if typeof(parsed) == TYPE_DICTIONARY:
			_frame_layout = parsed


func _build_frame_overlay() -> void:
	_load_frame_layout()
	_frame_portrait_tex = load("res://assets/ui/fantasy/frame_portrait.png") as Texture2D
	_frame_pc_tex = load("res://assets/ui/fantasy/frame_pc.png") as Texture2D

	_frame_layer = CanvasLayer.new()
	_frame_layer.name = "CabinetFrameLayer"
	_frame_layer.layer = 5
	add_child(_frame_layer)

	_frame_rect = TextureRect.new()
	_frame_rect.name = "IllustratedCabinetFrame"
	_frame_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_frame_rect.stretch_mode = TextureRect.STRETCH_SCALE
	_frame_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame_rect.texture = _frame_pc_tex
	_frame_layer.add_child(_frame_rect)


func _update_frame_overlay(is_portrait: bool) -> void:
	if _frame_rect == null:
		return
	var target_tex: Texture2D = _frame_portrait_tex if is_portrait else _frame_pc_tex
	if target_tex != null and _frame_rect.texture != target_tex:
		_frame_rect.texture = target_tex
	var vp: Vector2 = get_viewport().get_visible_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		return
	var key: String = "portrait" if is_portrait else "pc"
	var cfg: Dictionary = _frame_layout.get(key, {})
	var canvas_arr: Array = cfg.get("canvas", [1080.0, 1920.0] if is_portrait else [1920.0, 1080.0])
	var img_sz := Vector2(float(canvas_arr[0]), float(canvas_arr[1]))
	var wr: Dictionary = cfg.get("window_rect", {})
	var wx: float = float(wr.get("x", 266.0 if is_portrait else 773.0))
	var wy: float = float(wr.get("y", 523.0 if is_portrait else 337.0))
	var ww: float = float(wr.get("w", 583.0 if is_portrait else 389.0))
	var wh: float = float(wr.get("h", 753.0 if is_portrait else 399.0))
	var win_cx: float = wx + ww * 0.5
	var win_cy: float = wy + wh * 0.5

	var scale_f: float
	var scaled_sz: Vector2
	var pos_x: float
	var pos_y: float
	if is_portrait:
		# Heroic portrait framing: fills cleanly from below Mana bar to behind console deck while keeping candlelit bookshelves visible on both sides
		var hud_top: float = 96.0
		var hud_bot: float = 114.0
		var cab_h_px: float = 1420.0
		var avail_h: float = maxf(200.0, vp.y - hud_top - hud_bot)
		scale_f = minf((vp.x * 1.13) / img_sz.x, avail_h / cab_h_px)
		scaled_sz = img_sz * scale_f
		pos_x = (vp.x - scaled_sz.x) * 0.5
		var cab_mid_y: float = ((258.0 + 1678.0) * 0.5 / img_sz.y) * scaled_sz.y
		var target_mid_y: float = hud_top + avail_h * 0.5
		pos_y = target_mid_y - cab_mid_y
	else:
		# PC (1280x720, 1920x1080): fit entire cabinet (alpha y=51..1080) cleanly below top HUD bar with zero pedestal cutoff
		var art_top: float = 51.0
		var art_h: float = img_sz.y - art_top
		var top_pad: float = vp.y * 0.0805
		var bot_pad: float = vp.y * 0.011
		var avail_h: float = maxf(100.0, vp.y - top_pad - bot_pad)
		scale_f = minf(avail_h / art_h, vp.x / img_sz.x)
		scaled_sz = img_sz * scale_f
		pos_x = (vp.x - scaled_sz.x) * 0.5
		pos_y = top_pad - art_top * scale_f

	_frame_rect.position = Vector2(pos_x, pos_y)
	_frame_rect.size = scaled_sz

	# Compute exact screen-space transparent window rect and clip 3D viewport strictly inside it
	_window_screen_rect = Rect2(
		Vector2(pos_x + wx * scale_f, pos_y + wy * scale_f),
		Vector2(ww * scale_f, wh * scale_f)
	)
	var angled_3d: bool = _is_angled_3d_view()
	_frame_rect.visible = not angled_3d
	if _window_clip != null and vp_view != null:
		if angled_3d:
			_window_clip.position = Vector2.ZERO
			_window_clip.size = vp
			vp_view.position = Vector2.ZERO
			vp_view.size = vp
		else:
			var clip_r: Rect2 = _window_screen_rect.grow(6.0).intersection(Rect2(Vector2.ZERO, vp))
			_window_clip.position = clip_r.position
			_window_clip.size = clip_r.size
			vp_view.position = -clip_r.position
			vp_view.size = vp


func _build_ui() -> void:
	_build_frame_overlay()
	hud = IncrementalHUD.new()
	hud.name = "IncrementalHUD"
	hud.bind_stage(claw_stage)
	hud.side_view_requested.connect(toggle_side_view)
	hud.camera_preset_requested.connect(set_camera_preset)
	add_child(hud)


func _apply_world_profile(profile: RenderProfile) -> void:
	if profile == null:
		return
	ProfileManager.apply_to_subviewport(sub_vp, get_viewport())
	key_light.shadow_enabled = profile.enable_shadows
	var env := world_env.environment
	env.ssao_enabled = profile.enable_postfx
	env.ssil_enabled = false
	env.glow_enabled = profile.enable_postfx
	if profile.enable_postfx and ResourceLoader.exists("res://scripts/shaders/tilt_shift.gdshader"):
		var sm := ShaderMaterial.new()
		sm.shader = load("res://scripts/shaders/tilt_shift.gdshader")
		vp_view.material = sm
	else:
		vp_view.material = null
