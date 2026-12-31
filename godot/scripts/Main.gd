extends Node

## Inclawmental Main Orchestrator.
## Mounts Lighting/Environment, Camera3D (with trauma shake), ClawStage, TrophyShelf3D,
## AutoClawController, and IncrementalHUD cleanly with zero Battle/Pusher dependencies.

var world_root: Node3D
var camera: Camera3D
var claw_stage: ClawStage
var trophy_shelf: TrophyShelf3D
var auto_claw: AutoClawController
var hud: IncrementalHUD

var _base_cam_pos := Vector3(0.55, 2.38, 4.35)
var _cam_target := Vector3(0.45, 1.32, 0.0)
var _cam_trauma: float = 0.0
var _base_fov: float = 44.0
var _fov_punch: float = 0.0


func _ready() -> void:
	world_root = Node3D.new()
	world_root.name = "WorldRoot"
	add_child(world_root)

	_build_environment_and_lights()
	_build_camera()

	claw_stage = ClawStage.new()
	claw_stage.name = "ClawStage"
	world_root.add_child(claw_stage)
	claw_stage.set_stage_active(true, false)

	trophy_shelf = TrophyShelf3D.new()
	trophy_shelf.name = "TrophyShelf3D"
	world_root.add_child(trophy_shelf)

	auto_claw = AutoClawController.new()
	auto_claw.name = "AutoClawController"
	auto_claw.bind_stage(claw_stage)
	add_child(auto_claw)

	hud = IncrementalHUD.new()
	hud.name = "IncrementalHUD"
	hud.bind_stage(claw_stage)
	add_child(hud)

	EventBus.camera_shake_requested.connect(func(t: float):
		_cam_trauma = minf(1.0, _cam_trauma + t)
	)
	EventBus.camera_zoom_punch_requested.connect(func(delta_fov: float, _dur: float):
		_fov_punch = delta_fov
	)


func _process(delta: float) -> void:
	if _cam_trauma > 0.0:
		_cam_trauma = maxf(0.0, _cam_trauma - delta * 2.4)
		var mag: float = _cam_trauma * _cam_trauma * 0.10
		camera.position = _base_cam_pos + Vector3(
			randf_range(-mag, mag),
			randf_range(-mag, mag),
			0.0
		)
	else:
		camera.position = _base_cam_pos

	if absf(_fov_punch) > 0.05:
		_fov_punch = lerpf(_fov_punch, 0.0, clampf(delta * 10.0, 0.0, 1.0))
		camera.fov = _base_fov + _fov_punch
	else:
		camera.fov = _base_fov


func _unhandled_input(event: InputEvent) -> void:
	if IncrementalState.is_shift_summary_open or IncrementalState.is_upgrade_modal_open:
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
		elif kev.keycode == KEY_U or kev.keycode == KEY_TAB:
			hud.toggle_upgrade_modal()


func _physics_process(_delta: float) -> void:
	if IncrementalState.auto_claw_enabled:
		return
	if IncrementalState.is_shift_summary_open or IncrementalState.is_upgrade_modal_open:
		claw_stage.input_move = Vector2.ZERO
		return
	var mv := Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		mv.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		mv.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		mv.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		mv.y += 1.0
	claw_stage.input_move = mv.normalized() if mv.length_squared() > 0.001 else Vector2.ZERO


func _build_environment_and_lights() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#0c1017")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#243044")
	env.ambient_light_energy = 0.65
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	var we := WorldEnvironment.new()
	we.environment = env
	world_root.add_child(we)

	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-48.0, 28.0, 0.0)
	key_light.light_color = Color("#fff5e6")
	key_light.light_energy = 1.35
	key_light.shadow_enabled = true
	world_root.add_child(key_light)

	var rim_light := OmniLight3D.new()
	rim_light.position = Vector3(2.15, 2.55, 1.1)
	rim_light.light_color = Color("#67e8f9")
	rim_light.light_energy = 1.4
	rim_light.omni_range = 6.5
	world_root.add_child(rim_light)


func _build_camera() -> void:
	camera = Camera3D.new()
	camera.name = "MainCamera"
	camera.fov = _base_fov
	camera.position = _base_cam_pos
	world_root.add_child(camera)
	camera.look_at(_cam_target, Vector3.UP)
