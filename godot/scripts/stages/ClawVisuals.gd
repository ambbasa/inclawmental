class_name ClawVisuals
extends RefCounted

## Manages ClawStage cabinet, dual-rail chrome gantry, continuous coiled power cord tube,
## volumetric downlight cones, 7-segment arcade LED, amber dome button, and glass shaders.

var _stage: StageBase
var _gantry_bar: MeshInstance3D
var _gantry_carriage: Node3D
var _claw_aim_halo: Node3D
var _aim_halo_t: float = 0.0
var _trolley_box: Node3D
var _power_cord_mesh: MeshInstance3D
var _power_cord_mat: ShaderMaterial
var _power_cord_last_b: Vector3 = Vector3(999.0, 999.0, 999.0)
var _aim_ray_query: PhysicsRayQueryParameters3D = null
var _last_ray_pos: Vector3 = Vector3(999.0, 999.0, 999.0)
var _last_ray_surface_y: float = 0.14
var _ray_tick: int = 0
var _interior_light: OmniLight3D
var _console_led_mesh: MeshInstance3D
var _console_led_mat: ShaderMaterial
var _console_led_val: int = -1
var _console_led_urgent: int = -1
var _push_flap_pivot: Node3D
var _push_flap_t: float = 0.0
var _cable_mesh: MeshInstance3D
var _laser_beam: MeshInstance3D
var _reticle_ring: MeshInstance3D
var _com_lock_ring: MeshInstance3D
var _com_lock_mat: StandardMaterial3D
var _drop_shadow_disc: MeshInstance3D
var _drop_shadow_mat: ShaderMaterial
var _clamp_ring: MeshInstance3D
var _clamp_ring_t: float = 0.0
var _nudge_ring: MeshInstance3D
var _nudge_ring_t: float = 0.0
var _nudge_ring_radius: float = 0.85
var _console_stick: Node3D
var _console_btn: MeshInstance3D
var _console_btn_mat: StandardMaterial3D
var _console_btn_shader: ShaderMaterial
var _chute_flash_t: float = 0.0
var _light_pool: ImpactLightPool = null
var _particle_pool: ImpactParticlePool = null
var _lift_spark_cd: float = 0.0
var _laser_pulse_t: float = 0.0
var _ambient_mote_cd: float = 0.0
var _glass_pane: MeshInstance3D
var _voltage_led_mesh: MeshInstance3D
var _voltage_led_mat: StandardMaterial3D
var _voltage_is_low: bool = false
var _voltage_ratio: float = 1.0
var _voltage_blink_t: float = 0.0
var _acrylic_body: StaticBody3D
var _cabinet_exterior_meshes: Array[MeshInstance3D] = []
var _backwall_mesh: MeshInstance3D = null
var _chute_portal_root: Node3D
var _chute_portal_outer: MeshInstance3D
var _chute_portal_inner: MeshInstance3D
var _chute_portal_light: OmniLight3D
var _portal_anim_t: float = 0.0
var _portal_mote_cd: float = 0.0


func _init(stage: StageBase) -> void:
	_stage = stage


func build_cabinet() -> void:
	# Warm travertine-cream Italian marble plinth (balanced albedo/roughness to prevent white blowout)
	var floor_mat := _make_mat(Color("#d8d0c4"), 0.28, 0.04)
	var marble_tex: Texture2D = load("res://assets/textures/floor_marble_veined.jpg") as Texture2D
	floor_mat.albedo_texture = marble_tex if marble_tex != null else _build_inlaid_marble_floor_tex()
	floor_mat.uv1_triplanar = true
	floor_mat.uv1_world_triplanar = true
	floor_mat.uv1_scale = Vector3(0.55, 0.55, 0.55)
	var allow_cc := ProfileManager != null and ProfileManager.profile != null and ProfileManager.profile.enable_clearcoat
	floor_mat.clearcoat_enabled = allow_cc
	floor_mat.clearcoat = 0.18 if allow_cc else 0.0
	floor_mat.clearcoat_roughness = 0.26

	_mount_stage_glb("res://assets/stage_modular/claw_cabinet_blueprint.glb", Vector3.ZERO, Vector3.ONE)

	var wall_body := StaticBody3D.new()
	wall_body.name = "CabinetWalls"
	wall_body.collision_layer = 1
	wall_body.collision_mask = 2 | 4
	var wall_pm := PhysicsMaterial.new()
	wall_pm.friction = 0.44
	wall_pm.bounce = 0.12
	wall_body.physics_material_override = wall_pm
	_stage.add_child(wall_body)

	_add_static_box(wall_body, Vector3(0.39, 0.06, 0.0), Vector3(1.68, 0.12, 2.20), floor_mat)
	_add_static_box(wall_body, Vector3(-0.84, 0.06, -0.38), Vector3(0.80, 0.12, 1.44), floor_mat)

	# 45-deg anti-corner-trap floor fillets
	_add_static_box(wall_body, Vector3(-2.45 * 0.5 + 0.05, 0.13, -0.38), Vector3(0.14, 0.14, 1.44), null, Vector3(0.0, 0.0, deg_to_rad(45.0)))
	_add_static_box(wall_body, Vector3(0.0, 0.13, -2.20 * 0.5 + 0.05), Vector3(2.45 - 0.10, 0.14, 0.14), null, Vector3(deg_to_rad(-45.0), 0.0, 0.0))
	_add_static_box(wall_body, Vector3(2.45 * 0.5 - 0.05, 0.13, 0.0), Vector3(0.14, 0.14, 2.20 - 0.10), null, Vector3(0.0, 0.0, deg_to_rad(-45.0)))
	_add_static_box(wall_body, Vector3(0.38, 0.13, 2.20 * 0.5 - 0.05), Vector3(1.64, 0.14, 0.14), null, Vector3(deg_to_rad(45.0), 0.0, 0.0))

	var acrylic_body := StaticBody3D.new()
	acrylic_body.name = "AcrylicDividers"
	acrylic_body.collision_layer = 1
	acrylic_body.collision_mask = 2 | 4
	var acrylic_pm := PhysicsMaterial.new()
	acrylic_pm.friction = 0.08
	acrylic_pm.bounce = 0.05
	acrylic_body.physics_material_override = acrylic_pm
	_stage.add_child(acrylic_body)
	_acrylic_body = acrylic_body
	_build_arcane_chute_portal()
	sync_chute_lip_height()

	# Crisp smoked bronze-green edge transparent acrylic chute partition (Concept Art Zone 5!)
	var acrylic_mat: Material
	if ResourceLoader.exists("res://scripts/shaders/arcade_glass_fresnel.gdshader"):
		var asm := ShaderMaterial.new()
		asm.shader = load("res://scripts/shaders/arcade_glass_fresnel.gdshader")
		asm.set_shader_parameter("tint_color", Color(0.18, 0.22, 0.18, 0.06))
		asm.set_shader_parameter("edge_glass_color", Color(0.16, 0.22, 0.15, 0.68))
		asm.set_shader_parameter("rim_color", Color(0.95, 0.88, 0.74, 0.26))
		asm.set_shader_parameter("glare_strength", 0.04)
		acrylic_mat = asm
	else:
		var fallback_am := StandardMaterial3D.new()
		fallback_am.albedo_color = Color(0.88, 0.90, 0.86, 0.16)
		fallback_am.roughness = 0.05
		fallback_am.metallic = 0.06
		fallback_am.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		acrylic_mat = fallback_am
	_add_static_box(acrylic_body, Vector3(-0.44, 0.34, 0.72), Vector3(0.018, 0.48, 0.76), acrylic_mat)
	_add_static_box(acrylic_body, Vector3(-0.44, 0.595, 0.72), Vector3(0.024, 0.024, 0.76), null, Vector3(0.0, 0.0, deg_to_rad(45.0)))
	_add_static_box(acrylic_body, Vector3(-0.84, 0.34, 0.34), Vector3(0.80, 0.48, 0.018), acrylic_mat)
	_add_static_box(acrylic_body, Vector3(-0.84, 0.595, 0.34), Vector3(0.80, 0.024, 0.024), null, Vector3(deg_to_rad(45.0), 0.0, 0.0))

	# Thick invisible containment walls
	_add_static_box(wall_body, Vector3(-2.45 * 0.5 - 0.18, 2.82 * 0.5, 0.0), Vector3(0.36, 2.82 + 0.6, 2.20 + 0.4), null)
	_add_static_box(wall_body, Vector3(2.45 * 0.5 + 0.18, 2.82 * 0.5, 0.0), Vector3(0.36, 2.82 + 0.6, 2.20 + 0.4), null)
	_add_static_box(wall_body, Vector3(0.0, 2.82 * 0.5, -2.20 * 0.5 - 0.18), Vector3(2.45 + 0.4, 2.82 + 0.6, 0.36), null)
	_add_static_box(wall_body, Vector3(0.0, 2.82 * 0.5, 2.20 * 0.5 + 0.18), Vector3(2.45 + 0.4, 2.82 + 0.6, 0.36), null)

	# Unified 1-draw 2-tier dark walnut chute surround & drop well (saves 2 draws vs separate boxes!)
	var chute_mi := MeshInstance3D.new()
	chute_mi.name = "WalnutChuteSurround"
	chute_mi.mesh = _build_walnut_chute_surround_mesh()
	var chute_vmat := StandardMaterial3D.new()
	chute_vmat.vertex_color_use_as_albedo = true
	chute_vmat.roughness = 0.52
	chute_vmat.metallic = 0.14
	chute_mi.material_override = chute_vmat
	chute_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_stage.add_child(chute_mi)

	# Unified 1-draw volumetric warm twin downlight haze cones under ceiling recessed lamps
	var cones_mi := MeshInstance3D.new()
	cones_mi.name = "DownlightCones"
	cones_mi.mesh = _build_downlight_cones_mesh()
	if ResourceLoader.exists("res://scripts/shaders/downlight_cone.gdshader"):
		var dsm := ShaderMaterial.new()
		dsm.shader = load("res://scripts/shaders/downlight_cone.gdshader")
		cones_mi.material_override = dsm
	cones_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cones_mi.visible = false
	_stage.add_child(cones_mi)

	# 1-draw subtle drifting golden dust motes illuminated inside the twin volumetric downlight cones
	var dust_mmi := MultiMeshInstance3D.new()
	dust_mmi.name = "DownlightDustMM"
	dust_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	dust_mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var dust_q := QuadMesh.new()
	dust_q.size = Vector2(0.042, 0.042)
	var dust_sh := Shader.new()
	dust_sh.code = """shader_type spatial;
render_mode blend_add, depth_draw_never, unshaded, cull_disabled;
varying float v_twinkle;
void vertex() {
	float seed = float(INSTANCE_ID) * 1.731;
	vec3 drift = vec3(sin(TIME * 0.45 + seed) * 0.09, mod(TIME * 0.055 + fract(seed * 0.37), 1.0) * 1.15 - 0.58, cos(TIME * 0.38 + seed * 1.3) * 0.07);
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3] + vec4(drift, 0.0));
	v_twinkle = 0.45 + 0.55 * sin(TIME * 1.9 + seed * 3.1);
}
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r2 = dot(p, p);
	float a = exp(-r2 * 4.0) * (1.0 - smoothstep(0.68, 1.0, r2)) * 0.72 * v_twinkle;
	ALBEDO = vec3(1.0, 0.88, 0.56) * a;
	ALPHA = a;
}
"""
	var dust_mat := ShaderMaterial.new()
	dust_mat.shader = dust_sh
	dust_q.material = dust_mat
	var dust_mm := MultiMesh.new()
	dust_mm.transform_format = MultiMesh.TRANSFORM_3D
	dust_mm.mesh = dust_q
	dust_mm.instance_count = 24
	for di in range(24):
		var side_x := -0.50 if (di % 2 == 0) else 0.50
		var ang := float(di) * 2.39996
		var rad := 0.08 + fmod(float(di) * 0.137, 0.42)
		var py := 1.48 + fmod(float(di) * 0.293, 1.05)
		dust_mm.set_instance_transform(di, Transform3D(Basis(), Vector3(side_x + cos(ang) * rad, py, -0.10 + sin(ang) * rad * 0.85)))
	dust_mmi.multimesh = dust_mm
	_stage.add_child(dust_mmi)

	# Unified 3-sided showcase glass (Front + Left + Right merged into 1 draw call!)
	_glass_pane = MeshInstance3D.new()
	_glass_pane.name = "ShowcaseGlass3Sides"
	_glass_pane.mesh = _build_showcase_glass_3sides_mesh()
	_glass_pane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_glass_pane.visible = false
	_stage.add_child(_glass_pane)


func build_gantry_and_console() -> void:
	var rail_mat := _make_mat(Color("#c99d4c"), 0.24, 0.88)
	var allow_cc_g := ProfileManager != null and ProfileManager.profile != null and ProfileManager.profile.enable_clearcoat
	var chrome_shaft_mat := _make_mat(Color("#e6edf6"), 0.16, 0.76); chrome_shaft_mat.clearcoat_enabled = allow_cc_g; chrome_shaft_mat.clearcoat = 0.75 if allow_cc_g else 0.0
	var gold_mat := _make_mat(Color("#aa823c"), 0.28, 0.84)
	var red_mat := _make_mat(Color("#c41e26"), 0.06, 0.06)
	red_mat.clearcoat_enabled = allow_cc_g
	red_mat.clearcoat = 0.96 if allow_cc_g else 0.0
	red_mat.clearcoat_roughness = 0.04

	# Slim brushed-chrome side rails (1 draw)
	_add_batched_boxes(_stage, "GantrySideRails", [
		[Vector3(-(2.45 * 0.5 - 0.08), 2.68 + 0.10, 0.0), Vector3(0.030, 0.030, 2.20 - 0.12)],
		[Vector3(+(2.45 * 0.5 - 0.08), 2.68 + 0.10, 0.0), Vector3(0.030, 0.030, 2.20 - 0.12)],
	], rail_mat)

	# Dark wood gantry rail end brackets (4x) + plinth base shadow trim (blends into 2D frame edges)
	var dark_wood_trim := _make_mat(Color("#24180f"), 0.68, 0.12)
	_add_batched_boxes(_stage, "AntiqueBrassTrimMM", [
		[Vector3(-(2.45 * 0.5 - 0.07), 2.68 + 0.10, -1.03), Vector3(0.082, 0.076, 0.072)],
		[Vector3(+(2.45 * 0.5 - 0.07), 2.68 + 0.10, -1.03), Vector3(0.082, 0.076, 0.072)],
		[Vector3(-(2.45 * 0.5 - 0.07), 2.68 + 0.10, +1.03), Vector3(0.082, 0.076, 0.072)],
		[Vector3(+(2.45 * 0.5 - 0.07), 2.68 + 0.10, +1.03), Vector3(0.082, 0.076, 0.072)],
		[Vector3(0.39, 0.008, 1.096), Vector3(1.68, 0.014, 0.022)],
	], dark_wood_trim)

	# Dual parallel bright-chrome horizontal gantry bridge rails (1 draw, Concept Art Zone 3!)
	_gantry_bar = MeshInstance3D.new()
	_gantry_bar.name = "DualChromeGantryBar"
	_gantry_bar.mesh = _build_dual_gantry_rail_mesh(2.45 - 0.14)
	_gantry_bar.material_override = rail_mat
	_gantry_bar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_gantry_bar.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_stage.add_child(_gantry_bar)

	# Sculpted antique-brass gear carriage & twin cogwheels riding the gantry rail
	_gantry_carriage = Node3D.new()
	_gantry_carriage.name = "BrassGantryCarriage"
	var carr_mat := _make_mat(Color("#b68b3e"), 0.28, 0.88)
	var dark_brass := _make_mat(Color("#6b4e22"), 0.34, 0.84)
	var cbox := MeshInstance3D.new()
	var cbm := BoxMesh.new(); cbm.size = Vector3(0.30, 0.18, 0.24)
	cbox.mesh = cbm; cbox.material_override = carr_mat
	cbox.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_gantry_carriage.add_child(cbox)
	for gx in [-0.14, 0.14]:
		var gear := MeshInstance3D.new()
		var gm := CylinderMesh.new(); gm.top_radius = 0.075; gm.bottom_radius = 0.075; gm.height = 0.04; gm.radial_segments = 12
		gear.mesh = gm; gear.rotation_degrees = Vector3(90, 0, 0); gear.position = Vector3(gx, 0.08, 0.11)
		gear.material_override = dark_brass
		gear.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_gantry_carriage.add_child(gear)
		var ghub := MeshInstance3D.new()
		var ghm := TorusMesh.new(); ghm.inner_radius = 0.048; ghm.outer_radius = 0.078; ghm.rings = 12; ghm.ring_segments = 6
		ghub.mesh = ghm; ghub.rotation_degrees = Vector3(90, 0, 0); ghub.position = Vector3(gx, 0.08, 0.125)
		ghub.material_override = carr_mat
		ghub.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_gantry_carriage.add_child(ghub)
	_stage.add_child(_gantry_carriage)

	# Floating hair-thin tilted golden double-ring aiming reticle directly beneath claw prongs
	_claw_aim_halo = Node3D.new()
	_claw_aim_halo.name = "ClawGoldenAimHalo"
	_claw_aim_halo.rotation_degrees = Vector3(18.0, 0.0, 0.0)
	var halo_mat := StandardMaterial3D.new()
	halo_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	halo_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	halo_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	halo_mat.albedo_color = Color(1.0, 0.86, 0.42, 0.90)
	var halo_soft := StandardMaterial3D.new()
	halo_soft.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	halo_soft.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	halo_soft.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	halo_soft.albedo_color = Color(1.0, 0.92, 0.64, 0.52)
	var outer_r := MeshInstance3D.new()
	var orm := TorusMesh.new(); orm.inner_radius = 0.270; orm.outer_radius = 0.284; orm.rings = 32; orm.ring_segments = 6
	outer_r.mesh = orm; outer_r.material_override = halo_mat
	outer_r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_claw_aim_halo.add_child(outer_r)
	var inner_r := MeshInstance3D.new()
	var irm := TorusMesh.new(); irm.inner_radius = 0.196; irm.outer_radius = 0.205; irm.rings = 28; irm.ring_segments = 6
	inner_r.mesh = irm; inner_r.material_override = halo_soft
	inner_r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_claw_aim_halo.add_child(inner_r)
	var center_dot := MeshInstance3D.new()
	var cdm := SphereMesh.new(); cdm.radius = 0.022; cdm.height = 0.044; cdm.radial_segments = 8; cdm.rings = 4
	center_dot.mesh = cdm; center_dot.material_override = halo_mat
	center_dot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_claw_aim_halo.add_child(center_dot)
	for ang_deg in [0.0, 90.0, 180.0, 270.0]:
		var tick := MeshInstance3D.new()
		var tkm := BoxMesh.new(); tkm.size = Vector3(0.065, 0.006, 0.010)
		tick.mesh = tkm
		var rad := deg_to_rad(ang_deg)
		tick.position = Vector3(cos(rad) * 0.305, 0.0, sin(rad) * 0.305)
		tick.rotation_degrees = Vector3(0.0, -ang_deg, 0.0)
		tick.material_override = halo_mat
		tick.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_claw_aim_halo.add_child(tick)
	_stage.add_child(_claw_aim_halo)

	_trolley_box = Node3D.new()
	_trolley_box.name = "BrassTrolley"
	_trolley_box.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_stage.add_child(_trolley_box)
	var trolley_scn: PackedScene = load("res://assets/stage_modular/claw_trolley_brass.glb")
	if trolley_scn != null:
		var ti := trolley_scn.instantiate()
		for ch in ti.find_children("*", "GeometryInstance3D", true, false):
			ch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_trolley_box.add_child(ti)
	else:
		_add_visual_box(_trolley_box, Vector3.ZERO, Vector3(0.28, 0.18, 0.22), gold_mat)

	# Subtle corner solenoid voltage indicator jewel (keeps trolley faceplate clean antique brass!)
	_voltage_led_mesh = MeshInstance3D.new()
	_voltage_led_mesh.name = "VoltageStatusLED"
	var vlm := CylinderMesh.new()
	vlm.top_radius = 0.011
	vlm.bottom_radius = 0.011
	vlm.height = 0.010
	vlm.radial_segments = 8
	_voltage_led_mesh.mesh = vlm
	_voltage_led_mat = _make_emissive_mat(Color("#7bcfa6"), Color("#3fa87a"), 0.55)
	_voltage_led_mesh.material_override = _voltage_led_mat
	_voltage_led_mesh.position = Vector3(0.092, -0.052, 0.118)
	_voltage_led_mesh.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	_voltage_led_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_trolley_box.add_child(_voltage_led_mesh)
	apply_guild_skin_tint()

	# Continuous ribbed helical coiled rubber power cord tube (GPU catenary vertex shader, 0 VBO rebuilds!)
	_power_cord_mesh = MeshInstance3D.new()
	_power_cord_mesh.name = "PowerCordTube"
	_power_cord_mesh.mesh = _build_unit_power_cord_tube()
	_power_cord_mesh.extra_cull_margin = 2.0
	_power_cord_mesh.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_power_cord_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if ResourceLoader.exists("res://scripts/shaders/helical_cord_tube.gdshader"):
		_power_cord_mat = ShaderMaterial.new()
		_power_cord_mat.shader = load("res://scripts/shaders/helical_cord_tube.gdshader")
		_power_cord_mat.set_shader_parameter("u_dynamic", 1.0)
		_power_cord_mat.set_shader_parameter("u_radius", 0.025)
		_power_cord_mesh.material_override = _power_cord_mat
	else:
		_power_cord_mesh.material_override = _make_mat(Color("#1b1d24"), 0.52, 0.20)
	_stage.add_child(_power_cord_mesh)

	_interior_light = OmniLight3D.new()
	_interior_light.position = Vector3(0.0, 2.55, 0.12)
	_interior_light.light_color = Color("#ffebd0")
	_interior_light.light_energy = 1.05
	_interior_light.omni_range = 5.6
	_interior_light.shadow_enabled = false
	_stage.add_child(_interior_light)

	_cable_mesh = MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.010; cm.bottom_radius = 0.010; cm.height = 1.0; cm.radial_segments = 8
	_cable_mesh.mesh = cm
	_cable_mesh.material_override = _make_mat(Color("#545b68"), 0.28, 0.88)
	_cable_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_cable_mesh.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_stage.add_child(_cable_mesh)

	# Ceiling LED diffused floor shadow disc (anchored to floor & scales softly by height; laser stays exclusive to mod!)
	_drop_shadow_disc = MeshInstance3D.new()
	var sm_disc := QuadMesh.new()
	sm_disc.size = Vector2(0.56, 0.56)
	sm_disc.orientation = PlaneMesh.FACE_Y
	_drop_shadow_disc.mesh = sm_disc
	var shad_sh := Shader.new()
	shad_sh.code = """shader_type spatial;
render_mode blend_mix, depth_draw_never, unshaded, cull_back;
uniform float u_alpha = 0.24;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r2 = dot(p, p);
	float a = exp(-r2 * 2.6) * (1.0 - smoothstep(0.55, 1.0, r2)) * u_alpha;
	ALBEDO = vec3(0.05, 0.03, 0.015);
	ALPHA = a;
}
"""
	_drop_shadow_mat = ShaderMaterial.new()
	_drop_shadow_mat.shader = shad_sh
	_drop_shadow_mat.set_shader_parameter("u_alpha", 0.24)
	_drop_shadow_disc.material_override = _drop_shadow_mat
	_drop_shadow_disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_drop_shadow_disc.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_stage.add_child(_drop_shadow_disc)

	# Precision laser beam + spinning aiming reticle (HIDDEN in stock mode; enabled only with precision_laser mod!)
	var laser_mat := StandardMaterial3D.new()
	laser_mat.albedo_color = Color(0.28, 0.90, 1.0, 0.38)
	laser_mat.emission_enabled = true
	laser_mat.emission = Color("#38bdf8")
	laser_mat.emission_energy_multiplier = 1.8
	laser_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	laser_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	_laser_beam = MeshInstance3D.new()
	var bm := CylinderMesh.new()
	bm.top_radius = 0.009; bm.bottom_radius = 0.009; bm.height = 1.0; bm.radial_segments = 8
	_laser_beam.mesh = bm
	_laser_beam.material_override = laser_mat
	_laser_beam.visible = false
	_laser_beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_laser_beam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_stage.add_child(_laser_beam)

	_reticle_ring = MeshInstance3D.new()
	var rm := TorusMesh.new()
	rm.inner_radius = 0.15; rm.outer_radius = 0.195; rm.rings = 14; rm.ring_segments = 5
	_reticle_ring.mesh = rm
	_reticle_ring.material_override = laser_mat
	_reticle_ring.visible = false
	_reticle_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_reticle_ring.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_stage.add_child(_reticle_ring)

	# v5.2 CoM Precision Shadow Lock ring (always visible while aiming: amber -> crisp emerald lock-on)
	_com_lock_mat = StandardMaterial3D.new()
	_com_lock_mat.albedo_color = Color(0.96, 0.65, 0.14, 0.36)
	_com_lock_mat.emission_enabled = true
	_com_lock_mat.emission = Color("#f59e0b")
	_com_lock_mat.emission_energy_multiplier = 1.1
	_com_lock_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_com_lock_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_com_lock_ring = MeshInstance3D.new()
	var clm := TorusMesh.new()
	clm.inner_radius = 0.115; clm.outer_radius = 0.145; clm.rings = 16; clm.ring_segments = 6
	_com_lock_ring.mesh = clm
	_com_lock_ring.material_override = _com_lock_mat
	_com_lock_ring.visible = false
	_com_lock_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_com_lock_ring.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_stage.add_child(_com_lock_ring)

	_clamp_ring = MeshInstance3D.new()
	var crm := TorusMesh.new()
	crm.inner_radius = 0.14; crm.outer_radius = 0.19; crm.rings = 12; crm.ring_segments = 5
	_clamp_ring.mesh = crm
	_clamp_ring.material_override = _make_emissive_mat(Color("#fde047"), Color("#facc15"), 2.4)
	_clamp_ring.visible = false
	_clamp_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_clamp_ring.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_stage.add_child(_clamp_ring)

	_nudge_ring = MeshInstance3D.new()
	var nrm := TorusMesh.new()
	nrm.inner_radius = 0.86; nrm.outer_radius = 1.00; nrm.rings = 24; nrm.ring_segments = 6
	_nudge_ring.mesh = nrm
	_nudge_ring.material_override = _make_emissive_mat(Color("#38bdf8"), Color("#0ea5e9"), 2.6)
	_nudge_ring.visible = false
	_nudge_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_nudge_ring.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_stage.add_child(_nudge_ring)

	# Interactive front arcade joystick (mirror-chrome shaft + glossy crimson ball top)
	_console_stick = Node3D.new()
	_console_stick.position = Vector3(-0.425, -0.172, 1.582)
	_console_stick.visible = false
	_stage.add_child(_console_stick)
	var shaft := MeshInstance3D.new()
	var sm := CylinderMesh.new()
	sm.top_radius = 0.0145; sm.bottom_radius = 0.0145; sm.height = 0.22; sm.radial_segments = 10
	shaft.mesh = sm
	shaft.position.y = 0.11
	shaft.material_override = chrome_shaft_mat
	shaft.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_console_stick.add_child(shaft)
	var ball := MeshInstance3D.new()
	var sball := SphereMesh.new()
	sball.radius = 0.056; sball.height = 0.112; sball.radial_segments = 12; sball.rings = 6
	ball.mesh = sball
	ball.position.y = 0.218
	ball.material_override = red_mat
	ball.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_console_stick.add_child(ball)

	# Convex translucent internal-LED glowing honey-amber dome DROP button (Concept Art Zone 6!)
	_console_btn = MeshInstance3D.new()
	var bsm := SphereMesh.new()
	bsm.radius = 0.104; bsm.height = 0.132; bsm.radial_segments = 14; bsm.rings = 7
	_console_btn.mesh = bsm
	_console_btn.scale = Vector3(1.0, 0.72, 1.0)
	if ResourceLoader.exists("res://scripts/shaders/amber_dome_button.gdshader"):
		_console_btn_shader = ShaderMaterial.new()
		_console_btn_shader.shader = load("res://scripts/shaders/amber_dome_button.gdshader")
		_console_btn_shader.set_shader_parameter("glow_boost", 0.78)
		_console_btn.material_override = _console_btn_shader
	else:
		_console_btn_mat = _make_emissive_mat(Color("#f5a524"), Color("#f59e0b"), 0.75)
		_console_btn.material_override = _console_btn_mat
	_console_btn.position = Vector3(0.425, -0.148, 1.584)
	_console_btn.rotation.x = deg_to_rad(27.5)
	_console_btn.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_console_btn.visible = false
	_stage.add_child(_console_btn)

	# True razor-sharp procedural 7-segment red arcade LED inside 3D brass LED window frame!
	_console_led_mesh = MeshInstance3D.new()
	_console_led_mesh.name = "ConsoleSevenSegLED"
	var led_qm := QuadMesh.new()
	led_qm.size = Vector2(0.314, 0.202)
	_console_led_mesh.mesh = led_qm
	if ResourceLoader.exists("res://scripts/shaders/seven_seg_led.gdshader"):
		_console_led_mat = ShaderMaterial.new()
		_console_led_mat.shader = load("res://scripts/shaders/seven_seg_led.gdshader")
		_console_led_mat.set_shader_parameter("display_value", IncrementalState.get_max_energy())
		_console_led_mesh.material_override = _console_led_mat
	_console_led_mesh.position = Vector3(0.0, -0.151, 1.592)
	_console_led_mesh.rotation_degrees = Vector3(-62.53, 0.0, 0.0)
	_console_led_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_console_led_mesh.visible = false
	_stage.add_child(_console_led_mesh)

	# Hinged PUSH prize flap pivot (reparents real embossed PushPrizeFlap from cabinet GLB — zero hazy overlay!)
	_push_flap_pivot = Node3D.new()
	_push_flap_pivot.position = Vector3(-0.74, -0.925, 1.340)
	_push_flap_pivot.visible = false
	_stage.add_child(_push_flap_pivot)
	var real_push := _stage.find_child("PushPrizeFlap", true, false) as Node3D
	if real_push != null:
		real_push.reparent(_push_flap_pivot, true)


func _build_arcane_chute_portal() -> void:
	if _stage == null:
		return
	_chute_portal_root = Node3D.new()
	_chute_portal_root.name = "ArcaneChutePortal3D"
	_chute_portal_root.position = Vector3(-0.84, 0.36, 0.72)

	_chute_portal_outer = MeshInstance3D.new()
	var om := TorusMesh.new()
	om.inner_radius = 0.30; om.outer_radius = 0.345; om.rings = 28; om.ring_segments = 10
	_chute_portal_outer.mesh = om
	var omat := StandardMaterial3D.new()
	omat.albedo_color = Color("#e9d5ff")
	omat.emission_enabled = true
	omat.emission = Color("#a855f7")
	omat.emission_energy_multiplier = 1.65
	omat.roughness = 0.2
	_chute_portal_outer.material_override = omat
	_chute_portal_outer.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_chute_portal_root.add_child(_chute_portal_outer)

	_chute_portal_inner = MeshInstance3D.new()
	var im := TorusMesh.new()
	im.inner_radius = 0.19; im.outer_radius = 0.22; im.rings = 6; im.ring_segments = 8
	_chute_portal_inner.mesh = im
	_chute_portal_inner.position = Vector3(0.0, 0.04, 0.0)
	var imat := StandardMaterial3D.new()
	imat.albedo_color = Color("#fef08a")
	imat.emission_enabled = true
	imat.emission = Color("#f59e0b")
	imat.emission_energy_multiplier = 1.75
	imat.roughness = 0.18
	_chute_portal_inner.material_override = imat
	_chute_portal_inner.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_chute_portal_root.add_child(_chute_portal_inner)

	_chute_portal_light = OmniLight3D.new()
	_chute_portal_light.position = Vector3(0.0, 0.18, 0.0)
	_chute_portal_light.light_color = Color("#c084fc")
	_chute_portal_light.light_energy = 0.85
	_chute_portal_light.omni_range = 2.0
	_chute_portal_light.shadow_enabled = false
	_chute_portal_root.add_child(_chute_portal_light)

	_chute_portal_root.visible = IncrementalState.get_upgrade_level("arcane_chute_portal") >= 1
	_stage.add_child(_chute_portal_root)


func sync_chute_lip_height() -> void:
	if _acrylic_body != null and is_instance_valid(_acrylic_body):
		_acrylic_body.position.y = -IncrementalState.get_chute_lip_drop_m()
	if _chute_portal_root != null and is_instance_valid(_chute_portal_root):
		_chute_portal_root.visible = IncrementalState.get_upgrade_level("arcane_chute_portal") >= 1


func apply_profile(profile: RenderProfile) -> void:
	if profile == null or _glass_pane == null:
		return
	if ResourceLoader.exists("res://scripts/shaders/arcade_glass_fresnel.gdshader"):
		var sm := ShaderMaterial.new()
		sm.shader = load("res://scripts/shaders/arcade_glass_fresnel.gdshader")
		sm.set_shader_parameter("tint_color", Color(0.94, 0.98, 1.0, 0.012))
		sm.set_shader_parameter("rim_color", Color(1.0, 0.97, 0.90, 0.26))
		sm.set_shader_parameter("glare_strength", 0.07 if profile.enable_custom_glass_shader else 0.05)
		_glass_pane.material_override = sm
	else:
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.92, 0.96, 1.0, 0.08)
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		_glass_pane.material_override = m


func _ensure_fx_pools() -> void:
	if _stage == null:
		return
	if _light_pool == null or not is_instance_valid(_light_pool):
		_light_pool = ImpactLightPool.new()
		_stage.add_child(_light_pool)
	if _particle_pool == null or not is_instance_valid(_particle_pool):
		_particle_pool = ImpactParticlePool.new()
		_stage.add_child(_particle_pool)


func trigger_descend_fx(hub_pos: Vector3) -> void:
	_ensure_fx_pools()
	var steam_p := hub_pos + Vector3(0.0, 0.10, 0.0)
	if _light_pool != null:
		_light_pool.pulse(steam_p, Color("#fef3c7"), 1.9, 2.2, 0.18, 1)
	if _particle_pool != null:
		_particle_pool.burst_embers(steam_p, Color("#f5f5f4"), 10, 1.45, 0.34)


func trigger_clamp_fx(hub_pos: Vector3) -> void:
	_clamp_ring_t = 0.38
	_clamp_ring.position = hub_pos + Vector3(0.0, -0.44, 0.0)
	_clamp_ring.visible = true
	_ensure_fx_pools()
	var fx_p := hub_pos + Vector3(0.0, -0.38, 0.0)
	if _light_pool != null:
		_light_pool.pulse(fx_p, Color("#ffd86b"), 4.6, 3.8, 0.30, 2)
	if _particle_pool != null:
		_particle_pool.burst_sparks(fx_p, Vector3.UP, Color("#ffe29a"), 24, 4.4, 0.36)
	if IncrementalState.get_upgrade_level("dragon_flame_breath") >= 1:
		trigger_dragon_flame_burst(fx_p)


func trigger_perfect_snap_fx(hub_pos: Vector3) -> void:
	_clamp_ring_t = 0.52
	_clamp_ring.position = hub_pos + Vector3(0.0, -0.44, 0.0)
	_clamp_ring.visible = true
	_ensure_fx_pools()
	var fx_p := hub_pos + Vector3(0.0, -0.36, 0.0)
	if _light_pool != null:
		_light_pool.pulse(fx_p, Color("#fde047"), 8.5, 5.2, 0.42, 3)
	if _particle_pool != null:
		_particle_pool.burst_sparks(fx_p, Vector3.UP, Color("#fde047"), 48, 6.2, 0.48)
	if IncrementalState.get_upgrade_level("dragon_flame_breath") >= 1:
		trigger_dragon_flame_burst(fx_p)


func trigger_dragon_flame_burst(fx_p: Vector3) -> void:
	_ensure_fx_pools()
	if _light_pool != null:
		_light_pool.pulse(fx_p, Color("#ea580c"), 2.4, 3.6, 0.42, 3)
	if _particle_pool != null:
		_particle_pool.burst_ring_sparks(fx_p, Color("#ff6b2b"), 28, 5.2, 0.44)
		_particle_pool.burst_embers(fx_p, Color("#f97316"), 22, 3.2, 0.55)


func trigger_nudge_fx(origin: Vector3, radius: float) -> void:
	_nudge_ring_t = 0.36
	_nudge_ring_radius = maxf(0.55, radius)
	if _nudge_ring != null:
		_nudge_ring.position = _stage.to_local(origin) + Vector3(0.0, 0.05, 0.0)
		_nudge_ring.scale = Vector3(0.25, 1.0, 0.25)
		_nudge_ring.visible = true
	_ensure_fx_pools()
	var local_p := _stage.to_local(origin)
	if _light_pool != null:
		_light_pool.pulse(local_p, Color("#38bdf8"), 4.2, radius * 2.4, 0.28, 2)
	if _particle_pool != null:
		_particle_pool.burst_sparks(local_p, Vector3.UP, Color("#7dd3fc"), 22, 4.8, 0.34)


func trigger_capture_fx() -> void:
	_chute_flash_t = 1.6
	_push_flap_t = 1.1
	_ensure_fx_pools()
	var chute_p := Vector3(-0.84, 0.35, 0.72)
	if _light_pool != null:
		_light_pool.pulse(chute_p, Color("#ffe28a"), 7.2, 5.8, 0.78, 4)
	if _particle_pool != null:
		_particle_pool.burst_confetti(chute_p, 44, 1.25, 1.05)
		_particle_pool.burst_ring_sparks(chute_p, Color("#ffd86b"), 24, 4.2, 0.48)
		if IncrementalState.get_upgrade_level("arcane_chute_portal") >= 1:
			_particle_pool.burst_ring_sparks(chute_p + Vector3(0.0, 0.08, 0.0), Color("#c084fc"), 26, 4.8, 0.52)
			_particle_pool.burst_embers(chute_p + Vector3(0.0, 0.06, 0.0), Color("#fde047"), 18, 2.8, 0.60)
	if FeedbackBus != null and _stage != null:
		FeedbackBus.trigger("large", _stage.to_global(chute_p), {"hit_stop": 0.13, "slow_scale": 0.28, "ult_dim": 0.24, "flash_color": Color("#fde047"), "trauma_scale": 0.50, "skip_duck": true})


func is_laser_visible() -> bool:
	return _laser_beam != null and _laser_beam.visible


func is_reticle_visible() -> bool:
	return _reticle_ring != null and _reticle_ring.visible


func set_voltage_state(is_low: bool, voltage_ratio: float) -> void:
	_voltage_is_low = is_low
	_voltage_ratio = voltage_ratio
	if _voltage_led_mat != null:
		if is_low:
			_voltage_led_mat.albedo_color = Color("#ef4444")
			_voltage_led_mat.emission = Color("#ef4444")
			_voltage_led_mat.emission_energy_multiplier = 2.8
		else:
			_voltage_led_mat.albedo_color = Color("#7bcfa6")
			_voltage_led_mat.emission = Color("#3fa87a")
			_voltage_led_mat.emission_energy_multiplier = 0.55


func update_console_controls(delta: float, move: Vector2, state: int) -> void:
	if _console_stick != null:
		_console_stick.rotation.z = lerpf(_console_stick.rotation.z, -move.x * 0.38, clampf(14.0 * delta, 0.0, 1.0))
		_console_stick.rotation.x = lerpf(_console_stick.rotation.x, move.y * 0.38, clampf(14.0 * delta, 0.0, 1.0))
	if _console_btn != null:
		var pressed := (state == 1 or state == 2)
		_console_btn.position.y = lerpf(_console_btn.position.y, -0.168 if pressed else -0.148, clampf(16.0 * delta, 0.0, 1.0))
		if _console_btn_shader != null:
			_console_btn_shader.set_shader_parameter("glow_boost", 1.22 if state == 1 else (0.78 if state == 0 else 0.50))
		elif _console_btn_mat != null:
			_console_btn_mat.emission_energy_multiplier = 1.15 if state == 1 else (0.70 if state == 0 else 0.32)


func _sync_interior_atmosphere(delta: float, carrying_prize: bool) -> void:
	if _interior_light == null:
		return
	var target_col := Color("#fff0d4")
	var target_energy := 2.35
	if IncrementalState.fever_active:
		target_col = Color("#ffd86b")
		if SaveManager.get_reduce_flashing():
			target_energy = 3.00
		else:
			var pulse: float = 0.5 + 0.5 * sin(float(Time.get_ticks_msec()) * 0.012)
			target_energy = lerpf(2.85, 3.35, pulse)
	else:
		match IncrementalState.current_tier:
			2:
				target_col = Color("#e0f4ff")
				target_energy = 2.45
			3:
				target_col = Color("#ffe4a8")
				target_energy = 2.58
			_:
				target_col = Color("#fff0d4")
				target_energy = 2.35
	if carrying_prize:
		target_energy += 0.20
	var spd: float = clampf(delta * 8.0, 0.0, 1.0)
	_interior_light.light_color = _interior_light.light_color.lerp(target_col, spd)
	_interior_light.light_energy = lerpf(_interior_light.light_energy, target_energy, spd)


func sync_gantry_and_aim(delta: float, state: int, trolley_pos: Vector3, claw_hub: RigidBody3D, carrying_prize: bool, turn_time_left: float, turn_timer_active: bool, com_locked: bool = false, timing_progress: float = -1.0, timing_perfect: bool = false) -> void:
	_gantry_bar.position = Vector3(0.0, 2.52, trolley_pos.z)
	if _gantry_carriage != null:
		_gantry_carriage.position = Vector3(trolley_pos.x, 2.48, trolley_pos.z)
	if _claw_aim_halo != null and claw_hub != null:
		_aim_halo_t += delta
		_claw_aim_halo.visible = (state == 0)
		_claw_aim_halo.position = Vector3(claw_hub.position.x, claw_hub.position.y - 0.62, claw_hub.position.z)
		_claw_aim_halo.rotation.y = _aim_halo_t * 0.45
		var pulse: float = 0.96 + 0.05 * sin(_aim_halo_t * 3.0)
		_claw_aim_halo.scale = Vector3(pulse, 1.0, pulse)
	_trolley_box.position = trolley_pos + Vector3(0.0, 0.04, 0.0)
	if _power_cord_mesh != null:
		var cord_a := Vector3(-2.45 * 0.5 + 0.08, 2.68 + 0.07, -0.14)
		var cord_b := Vector3(trolley_pos.x - 0.13, 2.68 + 0.02, trolley_pos.z)
		if cord_b.distance_squared_to(_power_cord_last_b) > 0.000004:
			_power_cord_last_b = cord_b
			if _power_cord_mat != null:
				var sag := clampf(0.72 - cord_a.distance_to(cord_b) * 0.14, 0.26, 0.64)
				_power_cord_mat.set_shader_parameter("u_cord_a", cord_a)
				_power_cord_mat.set_shader_parameter("u_cord_b", cord_b)
				_power_cord_mat.set_shader_parameter("u_sag", sag)

	if claw_hub != null:
		var a := trolley_pos
		var b := claw_hub.position + Vector3(0.0, 0.14, 0.0)
		var diff := b - a
		var length := maxf(0.05, diff.length())
		_cable_mesh.position = (a + b) * 0.5
		if length > 0.01:
			var up_dir := diff.normalized()
			var axis := Vector3.UP.cross(up_dir)
			if axis.length_squared() > 0.0001:
				_cable_mesh.basis = Basis(axis.normalized(), Vector3.UP.angle_to(up_dir))
			else:
				_cable_mesh.basis = Basis()
		_cable_mesh.scale = Vector3(1.0, length, 1.0)

		# Throttled Jolt Raycast downward from claw_hub (reuses query object, 0 allocs)
		_ray_tick += 1
		if claw_hub.position.distance_squared_to(_last_ray_pos) > 0.000064 or _ray_tick >= 4:
			_ray_tick = 0
			_last_ray_pos = claw_hub.position
			var space := _stage.get_world_3d().direct_space_state
			if space != null:
				if _aim_ray_query == null:
					_aim_ray_query = PhysicsRayQueryParameters3D.new()
					_aim_ray_query.collision_mask = 1 | 2
				var ray_from := claw_hub.global_position + Vector3(0.0, -0.45, 0.0)
				_aim_ray_query.from = ray_from
				_aim_ray_query.to = ray_from + Vector3(0.0, -3.2, 0.0)
				var hit := space.intersect_ray(_aim_ray_query)
				_last_ray_surface_y = (_stage.to_local(hit["position"]).y + 0.015) if not hit.is_empty() else 0.14
		var surface_y := _last_ray_surface_y

		var aiming := (state == 0 or state == 1)
		var has_laser := IncrementalState.get_mod_level("precision_laser") >= 1
		var beam_h := maxf(0.08, claw_hub.position.y - 0.12 - surface_y)

		var h_above := clampf((claw_hub.position.y - 0.55) / 2.0, 0.0, 1.0)
		var sh_s := lerpf(0.88, 1.48, h_above)
		_drop_shadow_disc.position = Vector3(claw_hub.position.x, 0.136, claw_hub.position.z)
		_drop_shadow_disc.scale = Vector3(sh_s, 1.0, sh_s)
		if _drop_shadow_mat != null:
			_drop_shadow_mat.set_shader_parameter("u_alpha", lerpf(0.44, 0.24, h_above))
		_drop_shadow_disc.visible = aiming
		_laser_beam.position = Vector3(claw_hub.position.x, surface_y + beam_h * 0.5, claw_hub.position.z)
		_laser_beam.scale = Vector3(1.0, beam_h, 1.0)
		_laser_beam.visible = aiming and has_laser
		if _laser_beam.visible:
			_laser_pulse_t += delta
			var lp := 1.0 + 0.22 * sin(_laser_pulse_t * (14.0 if com_locked else 7.5))
			_laser_beam.scale = Vector3(lp, beam_h, lp)
		if carrying_prize and (state == 3 or state == 4):
			_lift_spark_cd -= delta
			if _lift_spark_cd <= 0.0:
				_lift_spark_cd = 0.24
				_ensure_fx_pools()
				var wire_p := (a + b) * 0.5
				if _particle_pool != null:
					_particle_pool.burst_sparks(wire_p, Vector3.UP, Color("#7dd3fc"), 5, 2.2, 0.22)
				if _light_pool != null:
					_light_pool.pulse(wire_p, Color("#38bdf8"), 2.0, 2.2, 0.16, 1)

		# Crisp raycast-projected 3D spatial aiming ring on deck/stack height (amber -> emerald on CoM lock)
		_reticle_ring.visible = false
		if _com_lock_ring != null:
			_com_lock_ring.visible = aiming
			if aiming:
				_com_lock_ring.position = Vector3(claw_hub.position.x, surface_y + 0.015, claw_hub.position.z)
				var pulse: float = 1.0 + 0.07 * sin(Time.get_ticks_msec() * 0.008)
				_com_lock_ring.scale = Vector3(pulse, 1.0, pulse)
				if _com_lock_mat != null:
					if com_locked:
						_com_lock_mat.albedo_color = Color(0.20, 0.90, 0.55, 0.62)
						_com_lock_mat.emission = Color("#34d399")
						_com_lock_mat.emission_energy_multiplier = 1.7
					else:
						_com_lock_mat.albedo_color = Color(0.98, 0.84, 0.42, 0.62)
						_com_lock_mat.emission = Color("#fcd34d")
						_com_lock_mat.emission_energy_multiplier = 1.45

	if _clamp_ring_t > 0.0:
		_clamp_ring_t = maxf(0.0, _clamp_ring_t - delta)
		var p := 1.0 - (_clamp_ring_t / 0.38)
		_clamp_ring.scale = Vector3.ONE * lerpf(0.85, 2.35, p)
		_clamp_ring.visible = (_clamp_ring_t > 0.0)

	if _nudge_ring_t > 0.0 and _nudge_ring != null:
		_nudge_ring_t = maxf(0.0, _nudge_ring_t - delta)
		var np := 1.0 - (_nudge_ring_t / 0.36)
		var nr := lerpf(0.22, _nudge_ring_radius, np)
		_nudge_ring.scale = Vector3(nr, 1.0, nr)
		_nudge_ring.visible = (_nudge_ring_t > 0.0)

	if _console_led_mat != null:
		var show_timer := turn_timer_active and state == 0 and IncrementalState.energy_left > 0
		var next_val := int(ceilf(turn_time_left)) if show_timer else maxi(0, IncrementalState.energy_left)
		var urgent_mode := 2 if (show_timer and turn_time_left <= 5.0) else (1 if show_timer else 0)
		if next_val != _console_led_val:
			_console_led_val = next_val
			_console_led_mat.set_shader_parameter("display_value", clampi(next_val, 0, 99))
		if urgent_mode != _console_led_urgent:
			_console_led_urgent = urgent_mode
			if urgent_mode == 2:
				_console_led_mat.set_shader_parameter("on_color", Color("#ff1410"))
				_console_led_mat.set_shader_parameter("led_energy", 1.45)
			elif urgent_mode == 1:
				_console_led_mat.set_shader_parameter("on_color", Color("#ff2418"))
				_console_led_mat.set_shader_parameter("led_energy", 1.48)
			else:
				_console_led_mat.set_shader_parameter("on_color", Color("#ff4c1e"))
				_console_led_mat.set_shader_parameter("led_energy", 1.38)

	if _push_flap_pivot != null:
		if _push_flap_t > 0.0:
			_push_flap_t = maxf(0.0, _push_flap_t - delta)
			var swing := sin(_push_flap_t * 14.0) * _push_flap_t * 0.65
			_push_flap_pivot.rotation.x = -absf(swing)
		else:
			_push_flap_pivot.rotation.x = lerpf(_push_flap_pivot.rotation.x, 0.0, clampf(10.0 * delta, 0.0, 1.0))

	if _voltage_led_mat != null:
		_voltage_blink_t += delta
		if _voltage_is_low:
			var blink_on := sin(_voltage_blink_t * TAU * 3.2) >= 0.0
			var col := Color("#ef4444") if blink_on else Color("#f97316")
			_voltage_led_mat.albedo_color = col
			_voltage_led_mat.emission = col
			_voltage_led_mat.emission_energy_multiplier = 2.4 if blink_on else 0.7
		else:
			_voltage_led_mat.albedo_color = Color("#7bcfa6")
			_voltage_led_mat.emission = Color("#3fa87a")
			_voltage_led_mat.emission_energy_multiplier = 0.55 + 0.12 * sin(_voltage_blink_t * 2.5)

	if _light_pool != null and is_instance_valid(_light_pool):
		_light_pool.update_lights(delta)
	# Ambient golden dust motes are rendered softly by DownlightDustMM radial shader (no hard diamond shards).
	if _chute_portal_root != null and is_instance_valid(_chute_portal_root) and _chute_portal_root.visible:
		_portal_anim_t += delta
		if is_instance_valid(_chute_portal_outer):
			_chute_portal_outer.rotation.y = _portal_anim_t * 0.95
		if is_instance_valid(_chute_portal_inner):
			_chute_portal_inner.rotation.y = -_portal_anim_t * 1.65
			_chute_portal_inner.position.y = 0.04 + 0.025 * sin(_portal_anim_t * 3.0)
		if is_instance_valid(_chute_portal_light):
			_chute_portal_light.light_energy = 0.80 + 0.25 * sin(_portal_anim_t * 3.6)
		_portal_mote_cd -= delta
		if _portal_mote_cd <= 0.0:
			_portal_mote_cd = 0.35
			_ensure_fx_pools()
			if _particle_pool != null:
				_particle_pool.burst_embers(_chute_portal_root.position + Vector3(0.0, 0.05, 0.0), Color("#c084fc"), 4, 1.15, 0.55)
	if _particle_pool != null and is_instance_valid(_particle_pool):
		_particle_pool.update_particles(delta)
	if _chute_flash_t > 0.0:
		_chute_flash_t = maxf(0.0, _chute_flash_t - delta)
		if _interior_light != null:
			_interior_light.light_energy = 3.00 if int(_chute_flash_t * 12.0) % 2 == 0 else 2.40
			_interior_light.light_color = Color("#fff3cc")
	elif _interior_light != null:
		_sync_interior_atmosphere(delta, carrying_prize)


func _mount_stage_glb(path: String, pos: Vector3, scl: Vector3) -> void:
	if not ResourceLoader.exists(path):
		return
	var ps := load(path) as PackedScene
	if ps == null:
		return
	var inst := ps.instantiate() as Node3D
	if inst == null:
		return
	inst.position = pos
	inst.scale = scl
	_strip_glb_shadows(inst)
	_apply_inclawmental_marquee(inst)
	_stage.add_child(inst)


func _apply_inclawmental_marquee(node: Node) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.name == "BackwallStripes":
			var g_tex: Texture2D = load("res://assets/textures/galaxy_backpanel.jpg") as Texture2D
			if g_tex != null:
				if ResourceLoader.exists("res://scripts/shaders/galaxy_backpanel.gdshader"):
					var gs := ShaderMaterial.new()
					gs.shader = load("res://scripts/shaders/galaxy_backpanel.gdshader")
					gs.set_shader_parameter("galaxy_tex", g_tex)
					gs.set_shader_parameter("brightness", 0.78)
					gs.set_shader_parameter("vignette_strength", 0.74)
					mi.material_override = gs
				else:
					var g_mat := StandardMaterial3D.new()
					g_mat.albedo_texture = g_tex
					g_mat.albedo_color = Color(0.46, 0.42, 0.66, 1.0)
					g_mat.roughness = 0.45
					g_mat.emission_enabled = true
					g_mat.emission_texture = g_tex
					g_mat.emission = Color(0.58, 0.52, 0.85)
					g_mat.emission_energy_multiplier = 0.20
					mi.material_override = g_mat
			_backwall_mesh = mi
			# Slightly oversize visual backpanel in front 2D-frame mode so galaxy fills edge-to-edge
			mi.scale = Vector3(1.18, 1.18, 1.0)
			mi.visible = true
		else:
			# Keep exterior 3D cabinet meshes hidden in front 2D-frame mode, show when orbiting in 3D!
			_cabinet_exterior_meshes.append(mi)
			mi.visible = false
	for c in node.get_children():
		_apply_inclawmental_marquee(c)


func set_exterior_3d_visible(show: bool) -> void:
	for mi in _cabinet_exterior_meshes:
		if is_instance_valid(mi):
			mi.visible = show
	if is_instance_valid(_glass_pane):
		_glass_pane.visible = show
	if is_instance_valid(_backwall_mesh):
		_backwall_mesh.scale = Vector3.ONE if show else Vector3(1.18, 1.18, 1.0)


func _strip_glb_shadows(node: Node) -> void:
	if node is MeshInstance3D:
		(node as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for c in node.get_children():
		_strip_glb_shadows(c)


func _make_mat(col: Color, rough: float, metal: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	return m


func _make_emissive_mat(albedo: Color, emit: Color, energy: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = albedo
	m.emission_enabled = true
	m.emission = emit
	m.emission_energy_multiplier = energy
	m.roughness = 0.2
	return m


func _add_static_box(parent: StaticBody3D, pos: Vector3, sz: Vector3, mat: Material, rot: Vector3 = Vector3.ZERO) -> void:
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = sz
	cs.shape = bs
	cs.position = pos
	cs.rotation = rot
	parent.add_child(cs)
	if mat != null:
		_add_visual_box(parent, pos, sz, mat, rot)


func _add_visual_box(parent: Node3D, pos: Vector3, sz: Vector3, mat: Material, rot: Vector3 = Vector3.ZERO) -> void:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)


func _add_batched_boxes(parent: Node3D, node_name: String, specs: Array, mat: Material) -> void:
	var mmi := MultiMeshInstance3D.new()
	mmi.name = node_name
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var bm := BoxMesh.new()
	bm.size = Vector3.ONE
	bm.material = mat
	mm.mesh = bm
	mm.instance_count = specs.size()
	for i in range(specs.size()):
		var pos: Vector3 = specs[i][0]
		var sz: Vector3 = specs[i][1]
		mm.set_instance_transform(i, Transform3D(Basis().scaled(sz), pos))
	mmi.multimesh = mm
	parent.add_child(mmi)


func apply_guild_skin_tint() -> void:
	if _trolley_box == null or not is_instance_valid(_trolley_box):
		return
	var unlocked := IncrementalState.is_tier_unlocked(3)
	var gold_mat: StandardMaterial3D = null
	if unlocked:
		gold_mat = _make_mat(Color("#ffd54a"), 0.16, 0.88)
		gold_mat.emission_enabled = true
		gold_mat.emission = Color("#f59e0b")
		gold_mat.emission_energy_multiplier = 0.28
	for child in _trolley_box.get_children():
		if child == _voltage_led_mesh:
			continue
		if child is MeshInstance3D:
			(child as MeshInstance3D).material_override = gold_mat
		else:
			for sub in child.find_children("*", "MeshInstance3D", true, false):
				(sub as MeshInstance3D).material_override = gold_mat


func _build_inlaid_marble_floor_tex() -> ImageTexture:
	# Smooth cream-ivory Italian marble with clear organic light-brown veins (top + vertical front edge!)
	var s := 256
	var img := Image.create(s, s, false, Image.FORMAT_RGBA8)
	var base := Color("#efe5d4")
	var warm := Color("#dfd0b6")
	var vein := Color("#ae916b")
	var vein_soft := Color("#c9b392")
	for y in range(s):
		for x in range(s):
			var u := float(x) / float(s)
			var v := float(y) / float(s)
			var w1 := sin((u * 1.0 + v * 1.0) * TAU + sin((u * 2.0 - v * 2.0) * TAU) * 0.70)
			var w2 := sin((u * 2.0 - v * 1.0) * TAU + cos((u * 3.0 + v * 2.0) * TAU) * 0.55)
			var w3 := sin((u * 1.0 - v * 3.0) * TAU + sin((u * 2.0 + v * 2.0) * TAU) * 0.45)
			var cloud := clampf(0.5 + 0.5 * w1, 0.0, 1.0) * 0.30
			var main_vein := pow(maxf(0.0, 1.0 - absf(w2) * 3.6), 2.2) * 0.65
			var sub_vein := pow(maxf(0.0, 1.0 - absf(w3) * 4.4), 2.5) * 0.36
			var col := base.lerp(warm, cloud).lerp(vein_soft, sub_vein).lerp(vein, main_vein)
			img.set_pixel(x, y, col)
	return ImageTexture.create_from_image(img)


func _build_dual_gantry_rail_mesh(length: float) -> ArrayMesh:
	# Dual parallel horizontal satin-chrome cylinders (z = -0.058 and +0.058) merged in 1 draw
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segs := 8
	var r := 0.017
	var hx := length * 0.5
	for z_off in [-0.058, 0.058]:
		for i in range(segs):
			var a0 := (float(i) / float(segs)) * TAU
			var a1 := (float(i + 1) / float(segs)) * TAU
			var n0 := Vector3(0.0, cos(a0), sin(a0))
			var n1 := Vector3(0.0, cos(a1), sin(a1))
			var p00 := Vector3(-hx, r * cos(a0), z_off + r * sin(a0))
			var p01 := Vector3( hx, r * cos(a0), z_off + r * sin(a0))
			var p10 := Vector3(-hx, r * cos(a1), z_off + r * sin(a1))
			var p11 := Vector3( hx, r * cos(a1), z_off + r * sin(a1))
			st.set_normal(n0); st.add_vertex(p00)
			st.set_normal(n0); st.add_vertex(p01)
			st.set_normal(n1); st.add_vertex(p11)
			st.set_normal(n0); st.add_vertex(p00)
			st.set_normal(n1); st.add_vertex(p11)
			st.set_normal(n1); st.add_vertex(p10)
	return st.commit()


func _build_unit_power_cord_tube() -> ArrayMesh:
	# Static unit tube deformed dynamically by helical_cord_tube.gdshader vertex() — built ONCE at boot.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n_rings := 22
	var n_sides := 7
	var rad := 0.025
	for i in range(n_rings):
		var v0 := float(i) / float(n_rings)
		var v1 := float(i + 1) / float(n_rings)
		for j in range(n_sides):
			var u0 := float(j) / float(n_sides)
			var u1 := float(j + 1) / float(n_sides)
			var a0 := u0 * TAU
			var a1 := u1 * TAU
			var p00 := Vector3(v0, cos(a0) * rad, sin(a0) * rad)
			var p01 := Vector3(v0, cos(a1) * rad, sin(a1) * rad)
			var p10 := Vector3(v1, cos(a0) * rad, sin(a0) * rad)
			var p11 := Vector3(v1, cos(a1) * rad, sin(a1) * rad)
			var n0 := Vector3(0.0, cos(a0), sin(a0))
			var n1 := Vector3(0.0, cos(a1), sin(a1))
			st.set_normal(n0); st.set_uv(Vector2(u0, v0)); st.add_vertex(p00)
			st.set_normal(n0); st.set_uv(Vector2(u0, v1)); st.add_vertex(p10)
			st.set_normal(n1); st.set_uv(Vector2(u1, v1)); st.add_vertex(p11)
			st.set_normal(n0); st.set_uv(Vector2(u0, v0)); st.add_vertex(p00)
			st.set_normal(n1); st.set_uv(Vector2(u1, v1)); st.add_vertex(p11)
			st.set_normal(n1); st.set_uv(Vector2(u1, v0)); st.add_vertex(p01)
	return st.commit()


func _build_downlight_cones_mesh() -> ArrayMesh:
	# Twin soft tapered light cones under recessed ceiling downlights at x = ±0.56, z = 0.10
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segs := 10
	var y_top := 2.80
	var y_bot := 1.10
	var r_top := 0.155
	var r_bot := 0.78
	for dlx in [-0.56, 0.56]:
		for i in range(segs):
			var a0 := (float(i) / float(segs)) * TAU
			var a1 := (float(i + 1) / float(segs)) * TAU
			var n0 := Vector3(cos(a0), 0.36, sin(a0)).normalized()
			var n1 := Vector3(cos(a1), 0.36, sin(a1)).normalized()
			var t0 := Vector3(dlx + r_top * cos(a0), y_top, 0.10 + r_top * sin(a0))
			var t1 := Vector3(dlx + r_top * cos(a1), y_top, 0.10 + r_top * sin(a1))
			var b0 := Vector3(dlx + r_bot * cos(a0), y_bot, 0.10 + r_bot * sin(a0))
			var b1 := Vector3(dlx + r_bot * cos(a1), y_bot, 0.10 + r_bot * sin(a1))
			var u0 := float(i) / float(segs)
			var u1 := float(i + 1) / float(segs)
			st.set_normal(n0); st.set_uv(Vector2(u0, 0.0)); st.add_vertex(t0)
			st.set_normal(n0); st.set_uv(Vector2(u0, 1.0)); st.add_vertex(b0)
			st.set_normal(n1); st.set_uv(Vector2(u1, 1.0)); st.add_vertex(b1)
			st.set_normal(n0); st.set_uv(Vector2(u0, 0.0)); st.add_vertex(t0)
			st.set_normal(n1); st.set_uv(Vector2(u1, 1.0)); st.add_vertex(b1)
			st.set_normal(n1); st.set_uv(Vector2(u1, 0.0)); st.add_vertex(t1)
	return st.commit()


func _build_walnut_chute_surround_mesh() -> ArrayMesh:
	# 1-draw vertex-colored 2-tier warm dark walnut prize chute box + obsidian drop well
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var add_box := func(center: Vector3, sz: Vector3, col: Color):
		var hx := sz.x * 0.5; var hy := sz.y * 0.5; var hz := sz.z * 0.5
		var c := center
		var faces := [
			[Vector3(0,0,1), [Vector3(-hx,-hy,hz), Vector3(hx,-hy,hz), Vector3(hx,hy,hz), Vector3(-hx,hy,hz)]],
			[Vector3(0,0,-1), [Vector3(hx,-hy,-hz), Vector3(-hx,-hy,-hz), Vector3(-hx,hy,-hz), Vector3(hx,hy,-hz)]],
			[Vector3(0,1,0), [Vector3(-hx,hy,hz), Vector3(hx,hy,hz), Vector3(hx,hy,-hz), Vector3(-hx,hy,-hz)]],
			[Vector3(1,0,0), [Vector3(hx,-hy,hz), Vector3(hx,-hy,-hz), Vector3(hx,hy,-hz), Vector3(hx,hy,hz)]],
			[Vector3(-1,0,0), [Vector3(-hx,-hy,-hz), Vector3(-hx,-hy,hz), Vector3(-hx,hy,hz), Vector3(-hx,hy,-hz)]],
		]
		for f in faces:
			var n: Vector3 = f[0]
			var v: Array = f[1]
			st.set_color(col); st.set_normal(n); st.add_vertex(c + v[0])
			st.set_color(col); st.set_normal(n); st.add_vertex(c + v[1])
			st.set_color(col); st.set_normal(n); st.add_vertex(c + v[2])
			st.set_color(col); st.set_normal(n); st.add_vertex(c + v[0])
			st.set_color(col); st.set_normal(n); st.add_vertex(c + v[2])
			st.set_color(col); st.set_normal(n); st.add_vertex(c + v[3])
	# Deep drop well base
	add_box.call(Vector3(-0.84, 0.005, 0.72), Vector3(0.78, 0.020, 0.74), Color("#140d09"))
	# 2-tier warm walnut front + left surround matching concept art stepped left chute plinth
	add_box.call(Vector3(-0.84, 0.055, 1.072), Vector3(0.80, 0.110, 0.052), Color("#3c2716"))
	add_box.call(Vector3(-0.84, 0.120, 1.060), Vector3(0.78, 0.030, 0.072), Color("#5c3f26"))
	add_box.call(Vector3(-1.212, 0.065, 0.72), Vector3(0.056, 0.130, 0.74), Color("#472f1c"))
	return st.commit()


func _build_showcase_glass_3sides_mesh() -> ArrayMesh:
	# Single draw call 3-sided showcase glass (Front + Left + Right) with per-pane 0..1 UVs for cut-glass edge tint
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var add_quad := func(p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, nrm: Vector3):
		st.set_normal(nrm); st.set_uv(Vector2(0.0, 1.0)); st.add_vertex(p0)
		st.set_normal(nrm); st.set_uv(Vector2(1.0, 1.0)); st.add_vertex(p1)
		st.set_normal(nrm); st.set_uv(Vector2(1.0, 0.0)); st.add_vertex(p2)
		st.set_normal(nrm); st.set_uv(Vector2(0.0, 1.0)); st.add_vertex(p0)
		st.set_normal(nrm); st.set_uv(Vector2(1.0, 0.0)); st.add_vertex(p2)
		st.set_normal(nrm); st.set_uv(Vector2(0.0, 0.0)); st.add_vertex(p3)
	var y0 := -0.02
	var y1 := 2.82
	var xw := 1.402
	var zf := 1.335
	var zb := -1.115
	# Front pane (+Z)
	add_quad.call(Vector3(-xw, y0, zf), Vector3(xw, y0, zf), Vector3(xw, y1, zf), Vector3(-xw, y1, zf), Vector3(0.0, 0.0, 1.0))
	# Left pane (-X outward + visible from oblique front-left)
	add_quad.call(Vector3(-xw, y0, zb), Vector3(-xw, y0, zf), Vector3(-xw, y1, zf), Vector3(-xw, y1, zb), Vector3(-1.0, 0.0, 0.0))
	# Right pane (+X outward + visible from oblique front-right)
	add_quad.call(Vector3(xw, y0, zf), Vector3(xw, y0, zb), Vector3(xw, y1, zb), Vector3(xw, y1, zf), Vector3(1.0, 0.0, 0.0))
	return st.commit()


func _apply_wizard_cabinet_skin(root: Node) -> void:
	var wood_mat := StandardMaterial3D.new()
	wood_mat.albedo_color = Color("#180f09")
	wood_mat.roughness = 0.64
	wood_mat.metallic = 0.06

	var gold_mat := StandardMaterial3D.new()
	gold_mat.albedo_color = Color("#d4a23c")
	gold_mat.roughness = 0.28
	gold_mat.metallic = 0.88

	var bronze_mat := StandardMaterial3D.new()
	bronze_mat.albedo_color = Color("#241b13")
	bronze_mat.roughness = 0.44
	bronze_mat.metallic = 0.72

	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for ch in n.get_children():
			stack.append(ch)
		if not (n is MeshInstance3D):
			continue
		var mi := n as MeshInstance3D
		var nm: String = mi.name
		if nm == "MarqueeFrontFace" or nm == "BackwallStripes":
			continue
		if nm.contains("Crimson") or nm.contains("Walnut") or nm.contains("Wood") or nm.contains("Base"):
			mi.material_override = wood_mat
		elif nm.contains("Brass") or nm.contains("Gold") or nm.contains("Filigree") or nm.contains("Trim"):
			mi.material_override = gold_mat
		elif nm.contains("Metal") or nm.contains("Chute") or nm.contains("Frame") or nm.contains("Coin"):
			mi.material_override = bronze_mat


func _attach_wizard_rune_ornaments(root: Node) -> void:
	if root.get_node_or_null("WizardRuneOrnaments") != null:
		return
	var holder := Node3D.new()
	holder.name = "WizardRuneOrnaments"
	root.add_child(holder)

	var rune_mat := StandardMaterial3D.new()
	rune_mat.albedo_color = Color("#0b3d91")
	rune_mat.roughness = 0.14
	rune_mat.metallic = 0.15
	rune_mat.emission_enabled = true
	rune_mat.emission = Color("#1e88ff")
	rune_mat.emission_energy_multiplier = 1.35

	var gold_mat := StandardMaterial3D.new()
	gold_mat.albedo_color = Color("#d4a23c")
	gold_mat.roughness = 0.24
	gold_mat.metallic = 0.90

	var add_gem := func(pos: Vector3, sx: float, sy: float, sz: float) -> void:
		var bezel := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(sx * 1.34, sy * 1.34, sz * 0.72)
		bezel.mesh = bm
		bezel.material_override = gold_mat
		bezel.position = pos + Vector3(0.0, 0.0, -sz * 0.18)
		bezel.rotation_degrees = Vector3(0.0, 0.0, 45.0)
		holder.add_child(bezel)

		var gem := MeshInstance3D.new()
		var gm := BoxMesh.new()
		gm.size = Vector3(sx, sy, sz)
		gem.mesh = gm
		gem.material_override = rune_mat
		gem.position = pos
		gem.rotation_degrees = Vector3(0.0, 0.0, 45.0)
		holder.add_child(gem)

	# Top apex blue rune crystal crest above MarqueeFrontFace (y in [2.835, 3.345])
	var crown_bar := MeshInstance3D.new()
	var cbm := BoxMesh.new()
	cbm.size = Vector3(1.18, 0.14, 0.20)
	crown_bar.mesh = cbm
	crown_bar.material_override = gold_mat
	crown_bar.position = Vector3(0.0, 3.53, 1.33)
	holder.add_child(crown_bar)
	add_gem.call(Vector3(0.0, 3.74, 1.38), 0.26, 0.26, 0.14)

	# Twin gold top corner finials
	for sx_sign in [-1.0, 1.0]:
		var fin := MeshInstance3D.new()
		var fm := BoxMesh.new()
		fm.size = Vector3(0.14, 0.24, 0.14)
		fin.mesh = fm
		fin.material_override = gold_mat
		fin.position = Vector3(sx_sign * 1.34, 3.60, 1.34)
		fin.rotation_degrees = Vector3(0.0, 0.0, 45.0)
		holder.add_child(fin)

	# 6 Pillar sapphire rune gems (top, mid, bottom on left & right front pillars)
	for sx_sign in [-1.0, 1.0]:
		add_gem.call(Vector3(sx_sign * 1.36, 3.08, 1.40), 0.13, 0.13, 0.09)
		add_gem.call(Vector3(sx_sign * 1.36, 1.45, 1.42), 0.15, 0.15, 0.09)
		add_gem.call(Vector3(sx_sign * 1.36, -1.05, 1.44), 0.14, 0.14, 0.09)

	# Front lower cabinet center rune crest
	add_gem.call(Vector3(0.0, -0.96, 1.48), 0.17, 0.17, 0.09)
