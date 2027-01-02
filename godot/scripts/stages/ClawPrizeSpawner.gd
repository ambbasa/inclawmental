class_name ClawPrizeSpawner
extends RefCounted

## Option A: Unified 4-Variant Transparent Capsule Ecosystem (2-Tier Stacking).
## Every prize shows its 3D hero figurine inside a clear capsule dome, with 4 distinct physics/visual shells:
## 1. capsule_standard (balanced friction, common/all heroes)
## 2. capsule_ring (top physical 'ㄷ' brass keyring loop -> l_hook snag specialty)
## 3. capsule_metal_hex (heavy angled metallic frame + magnetic -> magnet_coil / power_grip specialty)
## 4. capsule_tumbler (eccentric CoM + low-friction roll + magnetic -> rubber_tip specialty)

var _stage: StageBase
var _cap_container: Node3D
var _capsules: Array[Dictionary] = []
var _lod_cache: Dictionary = {}
var _fig_mat: Material = null
var _hero_fig_mats: Dictionary = {}
var _last_contact_sfx_ms: int = 0

# Shared Capsule MultiMeshes
var _cap_bottom_mm: MultiMeshInstance3D
var _cap_seam_mm: MultiMeshInstance3D
var _cap_top_mm: MultiMeshInstance3D
var _ring_loop_mm: MultiMeshInstance3D
var _metal_rib_mm: MultiMeshInstance3D
var _tumbler_weight_mm: MultiMeshInstance3D
var _cap_shadow_mm: MultiMeshInstance3D
var _build_target_ring_mm: MultiMeshInstance3D
var _ring_pulse_t: float = 0.0
var _active_build_rings: int = 0


func _init(stage: StageBase) -> void:
	_stage = stage


func get_capsules() -> Array[Dictionary]:
	return _capsules


func get_prize_counts() -> Dictionary:
	var counts := {
		"capsule_standard": 0,
		"capsule_ring": 0,
		"capsule_metal_hex": 0,
		"capsule_tumbler": 0,
		"plush_box": 0,
		"gold_bullion": 0,
		"bouncy_orb": 0,
	}
	for entry in _capsules:
		var pk := String(entry.get("phys_key", "capsule_standard"))
		counts[pk] = int(counts.get(pk, 0)) + 1
	return counts


func build_multimeshes() -> void:
	_cap_container = Node3D.new()
	_cap_container.name = "Capsules"
	_stage.add_child(_cap_container)

	var prof := ProfileManager.profile
	var rad_seg := prof.capsule_radial_segments if prof != null else 12
	var rings := prof.capsule_rings if prof != null else 6
	var max_n: int = maxi(72, (prof.max_capsules if prof != null else 38) + 28)

	var bot_mesh := _build_hollow_hemisphere_mesh(1.0, rad_seg, rings)
	var bot_mat := StandardMaterial3D.new()
	bot_mat.vertex_color_use_as_albedo = true; bot_mat.roughness = 0.08; bot_mat.metallic = 0.18
	bot_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bot_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	var allow_cc := prof != null and prof.enable_clearcoat
	bot_mat.clearcoat_enabled = allow_cc
	bot_mat.clearcoat = 0.85 if allow_cc else 0.0
	bot_mat.clearcoat_roughness = 0.06
	bot_mat.backlight_enabled = true; bot_mat.backlight = Color("#4a3e34")
	bot_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	bot_mesh.surface_set_material(0, bot_mat)
	_cap_bottom_mm = _make_mm("CapsuleBottomMM", bot_mesh, max_n, true)

	var seam_mesh := TorusMesh.new()
	seam_mesh.inner_radius = 0.972; seam_mesh.outer_radius = 1.016
	seam_mesh.rings = rad_seg; seam_mesh.ring_segments = 6
	var seam_mat := StandardMaterial3D.new()
	seam_mat.albedo_color = Color("#cfa24c"); seam_mat.metallic = 0.78; seam_mat.roughness = 0.24
	seam_mesh.material = seam_mat
	_cap_seam_mm = _make_mm("CapsuleSeamMM", seam_mesh, max_n, false)

	var top_mesh := _build_hollow_hemisphere_mesh(1.01, rad_seg, rings)
	if ResourceLoader.exists("res://scripts/shaders/capsule_glass_dome.gdshader"):
		var gsm := ShaderMaterial.new()
		gsm.shader = load("res://scripts/shaders/capsule_glass_dome.gdshader")
		top_mesh.surface_set_material(0, gsm)
	else:
		var top_mat := StandardMaterial3D.new()
		top_mat.albedo_color = Color(0.95, 0.98, 1.0, 0.24); top_mat.roughness = 0.05
		top_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		top_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		top_mesh.surface_set_material(0, top_mat)
	_cap_top_mm = _make_mm("CapsuleTopMM", top_mesh, max_n, false)

	# Variant 2 visual: Brass keyring loop on top of capsule_ring
	var loop_mesh := TorusMesh.new()
	loop_mesh.inner_radius = 0.026; loop_mesh.outer_radius = 0.040
	loop_mesh.rings = 10; loop_mesh.ring_segments = 5
	var brass_mat := StandardMaterial3D.new()
	brass_mat.albedo_color = Color("#c89d4c"); brass_mat.roughness = 0.24; brass_mat.metallic = 0.88
	loop_mesh.material = brass_mat
	_ring_loop_mm = _make_mm("CapsuleBrassRingMM", loop_mesh, 32, false)

	# Variant 3 visual: Hexagonal metallic equatorial band on capsule_metal_hex (keeps clear dome visible!)
	var rib_mesh := TorusMesh.new()
	rib_mesh.inner_radius = 0.188; rib_mesh.outer_radius = 0.208
	rib_mesh.rings = 6; rib_mesh.ring_segments = 4
	var metal_mat := StandardMaterial3D.new()
	metal_mat.albedo_color = Color("#b4bac6"); metal_mat.roughness = 0.22; metal_mat.metallic = 0.84
	rib_mesh.material = metal_mat
	_metal_rib_mm = _make_mm("CapsuleMetalHexMM", rib_mesh, 32, false)

	# Variant 4 visual: Weighted brass ballast base on capsule_tumbler
	var weight_mesh := CylinderMesh.new()
	weight_mesh.top_radius = 0.13; weight_mesh.bottom_radius = 0.08; weight_mesh.height = 0.055; weight_mesh.radial_segments = 10
	var weight_mat := StandardMaterial3D.new()
	weight_mat.albedo_color = Color("#b88a56"); weight_mat.roughness = 0.28; weight_mat.metallic = 0.72
	weight_mesh.material = weight_mat
	_tumbler_weight_mm = _make_mm("CapsuleTumblerWeightMM", weight_mesh, 32, false)

	# 1-draw soft radial contact shadow disc under resting capsules on the marble deck
	var sh_quad := QuadMesh.new()
	sh_quad.size = Vector2(2.35, 2.35)
	sh_quad.orientation = PlaneMesh.FACE_Y
	var sh_code := Shader.new()
	sh_code.code = """shader_type spatial;
render_mode blend_mix, depth_draw_never, unshaded, cull_back;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r2 = dot(p, p);
	float a = exp(-r2 * 3.1) * (1.0 - smoothstep(0.58, 1.0, r2)) * 0.44;
	ALBEDO = vec3(0.14, 0.09, 0.06);
	ALPHA = a * COLOR.a;
}
"""
	var sh_mat := ShaderMaterial.new()
	sh_mat.shader = sh_code
	sh_quad.material = sh_mat
	_cap_shadow_mm = _make_mm("CapsuleShadowMM", sh_quad, max_n, true)

	# Phase 1: 1-draw Build Target Ring under capsules matching owned hero (Gold) or 1-away synergy (Synergy color)
	var btr_quad := QuadMesh.new()
	btr_quad.size = Vector2(2.75, 2.75)
	btr_quad.orientation = PlaneMesh.FACE_Y
	var btr_code := Shader.new()
	btr_code.code = """shader_type spatial;
render_mode blend_mix, depth_draw_never, unshaded, cull_back;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float ring = smoothstep(0.60, 0.72, r) * (1.0 - smoothstep(0.84, 0.96, r));
	float inner_glow = (1.0 - smoothstep(0.42, 0.74, r)) * 0.16;
	ALBEDO = COLOR.rgb * 1.25;
	ALPHA = clamp((ring * 0.92 + inner_glow) * COLOR.a, 0.0, 1.0);
}
"""
	var btr_mat := ShaderMaterial.new()
	btr_mat.shader = btr_code
	btr_quad.material = btr_mat
	_build_target_ring_mm = _make_mm("CapsuleBuildTargetRingMM", btr_quad, max_n, true)


func _make_mm(node_name: String, mesh: Mesh, count: int, use_colors: bool) -> MultiMeshInstance3D:
	var mmi := MultiMeshInstance3D.new()
	mmi.name = node_name
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = use_colors
	mm.mesh = mesh
	mm.instance_count = count
	mmi.multimesh = mm
	_stage.add_child(mmi)
	return mmi


const TUTORIAL_TARGET_XZ := Vector2(0.35, -0.22)


func has_tutorial_target_capsule() -> bool:
	if _capsules.size() != 1:
		return false
	var e: Dictionary = _capsules[0]
	return bool(e.get("tutorial_target", false)) and is_instance_valid(e.get("rb"))


func respawn_bin_capsules() -> void:
	for entry in _capsules:
		var rb: RigidBody3D = entry["rb"]
		if is_instance_valid(rb):
			_stage.unregister_body(rb)
			rb.queue_free()
	_capsules.clear()

	var prof := ProfileManager.profile
	var total: int = maxi(38, prof.max_capsules if prof != null else 38)
	var tier_id: int = IncrementalState.current_tier
	var tdef: Dictionary = CabinetTierData.get_tier(tier_id)
	var mass_scale: float = float(tdef.get("mass_scale", 1.0))
	var pool: Array[String] = PrizeCatalog.get_prizes_for_tier(tier_id)
	var native_pool: Array[String] = PrizeCatalog.get_native_prizes_for_tier(tier_id)
	if pool.is_empty():
		pool = ["brass_gear"]

	var box_variants: Array[String] = []
	var cap_variants: Array[String] = []
	for _k in range(total):
		var sk: String = CabinetTierData.pick_shell_key(tier_id, IncrementalState.rng)
		if sk in ["plush_box", "gold_bullion"]:
			box_variants.append(sk)
		else:
			cap_variants.append(sk)
	# Guarantee a full 2-3 layer box stack beside the chute (min 12 boxes) + 2 full layers of capsules (min 28)
	var extra_boxes: int = IncrementalState.get_extra_stack_count()
	while box_variants.size() < 12:
		box_variants.append("plush_box")
	while cap_variants.size() < 28:
		var fallback_sk: String = CabinetTierData.pick_shell_key(tier_id, IncrementalState.rng)
		if fallback_sk in ["plush_box", "gold_bullion"]:
			fallback_sk = "capsule_standard"
		cap_variants.append(fallback_sk)
	for _e in range(extra_boxes):
		box_variants.append("plush_box")

	var prio_map: Dictionary = {"capsule_metal_hex": 0, "capsule_tumbler": 1, "bouncy_orb": 2, "capsule_ring": 3, "capsule_standard": 4}
	cap_variants.sort_custom(func(a: String, b: String) -> bool: return int(prio_map.get(a, 3)) < int(prio_map.get(b, 3)))

	# 1) Spawn round capsules in 2+ dense stacked layers across the main bin (avoiding chute & box pyramid)
	var cap_layer_slots: Array[Vector2] = [
		# Back row 1 (z = -0.76)
		Vector2(-0.80, -0.76), Vector2(-0.40, -0.76), Vector2(0.00, -0.76), Vector2(0.40, -0.76), Vector2(0.80, -0.76),
		# Back row 2 (z = -0.36)
		Vector2(-0.80, -0.36), Vector2(-0.40, -0.36), Vector2(0.00, -0.36), Vector2(0.40, -0.36), Vector2(0.80, -0.36),
		# Front-right deck (right of chute box pyramid)
		Vector2(0.48, 0.12), Vector2(0.84, 0.12),
		Vector2(0.48, 0.56), Vector2(0.84, 0.56),
	]
	var slots_per_layer: int = cap_layer_slots.size()
	for i in range(cap_variants.size()):
		var tier_layer: int = i / slots_per_layer
		var base_xz: Vector2 = cap_layer_slots[i % slots_per_layer]
		var stagger_x: float = 0.06 if (tier_layer % 2 == 1) else 0.0
		var stagger_z: float = 0.05 if (tier_layer % 2 == 1) else 0.0
		var sx: float = clampf(base_xz.x + stagger_x + randf_range(-0.03, 0.03), -0.88, 0.88)
		var sz: float = clampf(base_xz.y + stagger_z + randf_range(-0.03, 0.03), -0.82, 0.78)
		var pos := Vector3(sx, 0.22 + float(tier_layer) * 0.36 + randf_range(0.0, 0.03), sz)
		_spawn_single_prize(i, cap_variants[i], pos, mass_scale, pool, native_pool)

	# 2) Spawn stackable plush_box prizes in a 3-4 layer teetering pyramid right beside the chute lip!
	var stack_slots: Array[Vector3] = _build_chute_pyramid_slots(box_variants.size())
	for b_i in range(box_variants.size()):
		_spawn_single_prize(cap_variants.size() + b_i, box_variants[b_i], stack_slots[b_i], mass_scale, pool, native_pool)

	# Pillar 2 (#07 Reward Anticipation + #04 Ability Gating): 1 visible Heavy Jackpot Vault front-center
	_spawn_single_prize(cap_variants.size() + box_variants.size(), "vault_heavy", Vector3(0.06, 0.96, -0.05), 1.0, pool, native_pool)


func _build_chute_pyramid_slots(count: int) -> Array[Vector3]:
	var slots: Array[Vector3] = []
	# Base layer (y=0.26): 6 boxes forming a tight deck right beside acrylic chute wall (x=-0.44)
	var base_coords: Array[Vector2] = [
		Vector2(-0.22, 0.24), Vector2(0.14, 0.24),
		Vector2(-0.22, 0.58), Vector2(0.14, 0.58),
		Vector2(-0.22, 0.90), Vector2(0.14, 0.90),
	]
	# Layer 1 (y=0.55): 4 boxes straddling base, peaking at the chute lip height
	var mid_coords: Array[Vector2] = [
		Vector2(-0.20, 0.40), Vector2(0.12, 0.40),
		Vector2(-0.20, 0.74), Vector2(0.12, 0.74),
	]
	# Layer 2 (y=0.84): 2 boxes teetering above the chute lip (prime nudge targets!)
	var top_coords: Array[Vector2] = [
		Vector2(-0.20, 0.56), Vector2(0.10, 0.56),
	]
	for c in base_coords:
		slots.append(Vector3(c.x + randf_range(-0.015, 0.015), 0.26, c.y + randf_range(-0.015, 0.015)))
	for c in mid_coords:
		slots.append(Vector3(c.x + randf_range(-0.015, 0.015), 0.55, c.y + randf_range(-0.015, 0.015)))
	for c in top_coords:
		slots.append(Vector3(c.x + randf_range(-0.015, 0.015), 0.84, c.y + randf_range(-0.015, 0.015)))
	while slots.size() < count:
		var extra_i: int = slots.size() - 12
		var layer: int = 3 + (extra_i / 4)
		var sub: int = extra_i % 4
		var ex: float = (-0.20 if (sub % 2 == 0) else 0.10) + randf_range(-0.02, 0.02)
		var ez: float = (0.42 if (sub < 2) else 0.72) + randf_range(-0.02, 0.02)
		slots.append(Vector3(ex, 0.26 + float(layer) * 0.29, ez))
	return slots


func spawn_extra_stack_boxes(count: int) -> void:
	var tier_id: int = IncrementalState.current_tier
	var tdef: Dictionary = CabinetTierData.get_tier(tier_id)
	var mass_scale: float = float(tdef.get("mass_scale", 1.0))
	var pool: Array[String] = PrizeCatalog.get_prizes_for_tier(tier_id)
	var native_pool: Array[String] = PrizeCatalog.get_native_prizes_for_tier(tier_id)
	if pool.is_empty():
		pool = ["brass_gear"]
	for i in range(count):
		var sx: float = (-0.20 if (i % 2 == 0) else 0.12) + randf_range(-0.03, 0.03)
		var sz: float = (0.42 if (i < 2) else 0.74) + randf_range(-0.03, 0.03)
		var sy: float = 1.25 + float(i) * 0.30
		_spawn_single_prize(_capsules.size() + i, "plush_box", Vector3(sx, sy, sz), mass_scale, pool, native_pool)


func _spawn_single_prize(idx: int, pkey: String, pos: Vector3, mass_scale: float, pool: Array[String], native_pool: Array[String]) -> void:
	var prof := ProfileManager.profile
	var cap_palette: Array[Color] = [
		Color(0.14, 0.45, 0.62, 0.74), Color(0.18, 0.50, 0.40, 0.74), Color(0.62, 0.22, 0.26, 0.74),
		Color(0.76, 0.54, 0.18, 0.74), Color(0.44, 0.26, 0.62, 0.74), Color(0.20, 0.44, 0.52, 0.74),
	]
	var pdef: Dictionary = PrizeCatalog.CAPSULE_PHYSICS[pkey]
	var hid: String
	if not native_pool.is_empty() and IncrementalState.rng.randf() < 0.70:
		hid = native_pool[IncrementalState.rng.randi() % native_pool.size()]
	else:
		hid = pool[IncrementalState.rng.randi() % pool.size()]
	var udef: Dictionary = PrizeCatalog.PRIZES[hid]
	var cap_r: float = float(pdef["radius"])
	var is_box: bool = bool(pdef.get("is_box", false))
	var scaled_mass: float = IncrementalState.get_vault_required_mass_kg(IncrementalState.current_tier) if pkey == "vault_heavy" else (roundf(float(pdef["mass"]) * mass_scale * 100.0) / 100.0)

	var rb := RigidBody3D.new()
	rb.name = "Cap_%d_%s" % [idx, pkey]
	rb.collision_layer = 2
	rb.collision_mask = 1 | 2 | 4
	rb.mass = scaled_mass
	rb.linear_damp = 0.30 if is_box else 0.24
	rb.angular_damp = 0.68 if is_box else 0.50
	rb.continuous_cd = true
	if prof != null and prof.enable_capsule_contact_sfx:
		rb.contact_monitor = true
		rb.max_contacts_reported = 2
		rb.body_entered.connect(_on_capsule_contact.bind(rb, pkey))
	rb.center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
	if is_box:
		rb.center_of_mass = Vector3(0.0, -0.04, 0.0)
	else:
		var com_off := Vector3(0.0, -cap_r * 0.25, 0.0) if pkey == "capsule_tumbler" else Vector3.ZERO
		rb.center_of_mass = Vector3(0.0, -cap_r * 0.20, 0.0) + com_off

	var pm := PhysicsMaterial.new()
	pm.friction = float(pdef["friction"])
	pm.bounce = float(pdef["bounce"])
	rb.physics_material_override = pm

	if is_box:
		var bsize: Vector3 = pdef.get("box_size", Vector3(0.34, 0.28, 0.34))
		var bcs := CollisionShape3D.new()
		var bsh := BoxShape3D.new()
		bsh.size = bsize
		bcs.shape = bsh
		rb.add_child(bcs)

		var is_vault: bool = (pkey == "vault_heavy")
		var is_bullion: bool = (pkey == "gold_bullion")
		if is_vault:
			# Pillar 2: Armored Obsidian & Brass Jackpot Vault + Tall Golden Light Beam
			var v_body_mat := StandardMaterial3D.new()
			v_body_mat.albedo_color = Color("#1e293b")
			v_body_mat.metallic = 0.88; v_body_mat.roughness = 0.26
			var v_trim_mat := StandardMaterial3D.new()
			v_trim_mat.albedo_color = Color("#fbbf24")
			v_trim_mat.metallic = 0.96; v_trim_mat.roughness = 0.16
			v_trim_mat.emission_enabled = true; v_trim_mat.emission = Color("#f59e0b"); v_trim_mat.emission_energy_multiplier = 0.65
			var v_body := MeshInstance3D.new()
			var vbm := BoxMesh.new(); vbm.size = bsize * Vector3(0.96, 0.94, 0.96)
			v_body.mesh = vbm; v_body.material_override = v_body_mat
			v_body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			rb.add_child(v_body)
			var v_band := MeshInstance3D.new()
			var vtm := BoxMesh.new(); vtm.size = bsize * Vector3(1.01, 0.26, 1.01)
			v_band.mesh = vtm; v_band.material_override = v_trim_mat
			v_band.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			rb.add_child(v_band)
			var v_lock := MeshInstance3D.new()
			var vlm := CylinderMesh.new(); vlm.top_radius = 0.08; vlm.bottom_radius = 0.08; vlm.height = 0.05; vlm.radial_segments = 12
			v_lock.mesh = vlm; v_lock.position = Vector3(0.0, bsize.y * 0.49, 0.0); v_lock.material_override = v_trim_mat
			v_lock.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			rb.add_child(v_lock)
			_attach_rarity_beam(rb, Color("#fde047"), 1.05, 0.14)
		elif is_bullion:
			# Gleaming stepped solid 24K gold bullion ingot (instantly distinct from acrylic boxes)
			var gold_mat := StandardMaterial3D.new()
			gold_mat.albedo_color = Color("#f5b82e")
			gold_mat.roughness = 0.18
			gold_mat.metallic = 0.95
			gold_mat.emission_enabled = true
			gold_mat.emission = Color("#b45309")
			gold_mat.emission_energy_multiplier = 0.35

			var lower_ingot := MeshInstance3D.new()
			var lm := BoxMesh.new()
			lm.size = Vector3(bsize.x * 0.98, bsize.y * 0.54, bsize.z * 0.98)
			lower_ingot.mesh = lm
			lower_ingot.position = Vector3(0.0, -bsize.y * 0.23, 0.0)
			lower_ingot.material_override = gold_mat
			lower_ingot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			rb.add_child(lower_ingot)

			var upper_ingot := MeshInstance3D.new()
			var um := BoxMesh.new()
			um.size = Vector3(bsize.x * 0.82, bsize.y * 0.44, bsize.z * 0.78)
			upper_ingot.mesh = um
			upper_ingot.position = Vector3(0.0, bsize.y * 0.24, 0.0)
			upper_ingot.material_override = gold_mat
			upper_ingot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			rb.add_child(upper_ingot)

			var stamp_mi := MeshInstance3D.new()
			var sm_b := BoxMesh.new()
			sm_b.size = Vector3(bsize.x * 0.56, 0.014, bsize.z * 0.44)
			stamp_mi.mesh = sm_b
			stamp_mi.position = Vector3(0.0, bsize.y * 0.47, 0.0)
			var stamp_mat := StandardMaterial3D.new()
			stamp_mat.albedo_color = Color("#fef08a")
			stamp_mat.roughness = 0.14
			stamp_mat.metallic = 0.98
			_attach_rarity_beam(rb, Color("#fbbf24"), 0.58, 0.095)
			stamp_mat.emission_enabled = true
			stamp_mat.emission = Color("#fde047")
			stamp_mat.emission_energy_multiplier = 0.55
			stamp_mi.material_override = stamp_mat
			stamp_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			rb.add_child(stamp_mi)
		else:
			# Collector-grade clear acrylic showcase box with open-top brass frame so figurine shines through
			var box_col: Color = cap_palette[idx % cap_palette.size()]
			var base_mi := MeshInstance3D.new()
			var base_mesh := BoxMesh.new()
			base_mesh.size = Vector3(bsize.x * 0.97, 0.036, bsize.z * 0.97)
			base_mi.mesh = base_mesh
			base_mi.position = Vector3(0.0, -bsize.y * 0.5 + 0.018, 0.0)
			var base_mat := StandardMaterial3D.new()
			base_mat.albedo_color = Color("#241b16")
			base_mat.roughness = 0.32
			base_mat.metallic = 0.68
			base_mi.material_override = base_mat
			base_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			rb.add_child(base_mi)

			var box_mi := MeshInstance3D.new()
			var box_mesh := BoxMesh.new()
			box_mesh.size = Vector3(bsize.x * 0.94, bsize.y * 0.88, bsize.z * 0.94)
			box_mi.mesh = box_mesh
			box_mi.position = Vector3(0.0, 0.014, 0.0)
			var box_mat := StandardMaterial3D.new()
			box_mat.albedo_color = Color(0.55, 0.68, 0.92, 0.08)
			box_mat.roughness = 0.06
			box_mat.metallic = 0.12
			box_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			box_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
			box_mi.material_override = box_mat
			box_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			rb.add_child(box_mi)

			# Slim antique-bronze relic vitrine frame (minimal occlusion so 3D relic shines)
			var frame_mat := StandardMaterial3D.new()
			frame_mat.albedo_color = Color("#967236")
			frame_mat.roughness = 0.28
			frame_mat.metallic = 0.88
			var bar_t: float = 0.011
			var top_y: float = bsize.y * 0.5 - bar_t * 0.5
			for sz in [-1.0, 1.0]:
				var rail_x := MeshInstance3D.new()
				var rxm := BoxMesh.new()
				rxm.size = Vector3(bsize.x * 0.98, bar_t, bar_t)
				rail_x.mesh = rxm
				rail_x.position = Vector3(0.0, top_y, sz * (bsize.z * 0.49 - bar_t * 0.5))
				rail_x.material_override = frame_mat
				rail_x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				rb.add_child(rail_x)
			for sx in [-1.0, 1.0]:
				var rail_z := MeshInstance3D.new()
				var rzm := BoxMesh.new()
				rzm.size = Vector3(bar_t, bar_t, bsize.z * 0.94)
				rail_z.mesh = rzm
				rail_z.position = Vector3(sx * (bsize.x * 0.49 - bar_t * 0.5), top_y, 0.0)
				rail_z.material_override = frame_mat
				rail_z.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				rb.add_child(rail_z)
			for sx in [-1.0, 1.0]:
				for sz in [-1.0, 1.0]:
					var strut := MeshInstance3D.new()
					var stm := BoxMesh.new()
					stm.size = Vector3(bar_t * 0.85, bsize.y * 0.92, bar_t * 0.85)
					strut.mesh = stm
					strut.position = Vector3(sx * (bsize.x * 0.48 - bar_t * 0.5), 0.0, sz * (bsize.z * 0.48 - bar_t * 0.5))
					strut.material_override = frame_mat
					strut.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					rb.add_child(strut)
	else:
		var cs := CollisionShape3D.new()
		var ss := SphereShape3D.new()
		ss.radius = cap_r
		cs.shape = ss
		rb.add_child(cs)
		if pkey == "capsule_metal_hex":
			var rib_col := CollisionShape3D.new()
			rib_col.shape = _make_hex_capsule_shape(cap_r)
			rb.add_child(rib_col)
		if pkey == "capsule_ring":
			for tx in [-0.038, 0.038]:
				var post := CollisionShape3D.new()
				var psh := BoxShape3D.new()
				psh.size = Vector3(0.014, 0.055, 0.014)
				post.shape = psh
				post.position = Vector3(tx, cap_r + 0.025, 0.0)
				rb.add_child(post)
			var bar := CollisionShape3D.new()
			var bsh := BoxShape3D.new()
			bsh.size = Vector3(0.090, 0.014, 0.014)
			bar.shape = bsh
			bar.position = Vector3(0.0, cap_r + 0.052, 0.0)
			rb.add_child(bar)

	rb.position = pos
	if is_box:
		rb.rotation = Vector3(0.0, randf_range(-0.14, 0.14), 0.0)
	else:
		rb.rotation = Vector3(randf_range(-0.08, 0.08), randf_range(-0.66, 0.66), randf_range(-0.08, 0.08))
	_cap_container.add_child(rb)
	_stage.register_body(rb)

	if pkey != "gold_bullion":
		var lod_node := PrizeMeshFactory.build_prize_mesh(hid, "normal")
		if lod_node != null:
			var fig_scale: float = 0.36 if is_box else cap_r * 1.68
			lod_node.scale = Vector3.ONE * fig_scale
			lod_node.position = Vector3(0.0, -0.02, 0.0) if is_box else Vector3(0.0, 0.0, 0.0)
			rb.add_child(lod_node)

	if pkey == "bouncy_orb":
		var belt := MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.inner_radius = cap_r * 0.90
		tm.outer_radius = cap_r * 1.08
		tm.rings = 18
		tm.ring_segments = 8
		belt.mesh = tm
		var bmat := StandardMaterial3D.new()
		bmat.albedo_color = Color("#22d3ee")
		bmat.roughness = 0.24
		bmat.metallic = 0.15
		bmat.emission_enabled = true
		bmat.emission = Color("#06b6d4")
		bmat.emission_energy_multiplier = 0.85
		belt.material_override = bmat
		belt.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		rb.add_child(belt)

	var variant_pastel := {
		"capsule_ring": [Color(0.46, 0.32, 0.14, 0.34), Color(0.36, 0.18, 0.46, 0.34)],
		"capsule_metal_hex": [Color(0.24, 0.16, 0.48, 0.36), Color(0.12, 0.26, 0.52, 0.36)],
		"capsule_tumbler": [Color(0.10, 0.38, 0.30, 0.34), Color(0.12, 0.34, 0.46, 0.34)],
		"bouncy_orb": [Color(0.10, 0.48, 0.68, 0.40), Color(0.48, 0.18, 0.58, 0.40)],
	}
	var cup_col: Color = (variant_pastel[pkey] as Array)[idx % 2] if variant_pastel.has(pkey) else cap_palette[idx % cap_palette.size()]
	_capsules.append({
		"rb": rb,
		"unit_id": hid,
		"prize_id": hid,
		"mass": scaled_mass,
		"phys_key": pkey,
		"is_box": is_box,
		"radius": cap_r,
		"color": cup_col,
		"magnetic": bool(pdef["magnetic"]),
		"coins": int(pdef.get("coins", 0)),
	})


func trim_to_profile(profile: RenderProfile) -> void:
	if profile == null:
		return
	var max_allowed: int = profile.max_capsules + IncrementalState.get_extra_stack_count() + 4
	while _capsules.size() > max_allowed:
		var entry: Dictionary = _capsules.pop_back()
		var rb: RigidBody3D = entry["rb"]
		if is_instance_valid(rb):
			_stage.unregister_body(rb)
			rb.queue_free()


## Phase 2: Directional Nudge Sweeper impulse — shoves stacked boxes & capsules toward the chute lip!
func apply_nudge_impulse(origin: Vector3, strength: float, radius: float = 0.85) -> int:
	var chute_target: Vector3 = _stage.to_global(Vector3(-0.86, 0.28, 0.72))
	var hit_count: int = 0
	for entry in _capsules:
		var rb: RigidBody3D = entry["rb"]
		if not is_instance_valid(rb):
			continue
		var d: float = rb.global_position.distance_to(origin)
		if d <= radius:
			rb.sleeping = false
			var falloff: float = clampf(1.0 - (d / radius) * 0.55, 0.35, 1.0)
			var to_chute: Vector3 = chute_target - rb.global_position
			to_chute.y = 0.0
			var dir: Vector3 = to_chute.normalized() if to_chute.length_squared() > 0.001 else Vector3(-1.0, 0.0, 0.6).normalized()
			var imp: Vector3 = (dir * 1.15 + Vector3(0.0, 0.42, 0.0)) * strength * falloff * clampf(rb.mass, 0.45, 1.25)
			rb.apply_central_impulse(imp)
			var tumble_axis: Vector3 = Vector3.UP.cross(dir).normalized()
			rb.apply_torque_impulse(tumble_axis * (0.28 * strength * falloff))
			hit_count += 1
	return hit_count


## Phase 5-4: Physical cabinet shake nudge applied to all bin capsules.
func apply_cabinet_shake(strength: float = 1.0) -> void:
	for entry in _capsules:
		var rb: RigidBody3D = entry["rb"]
		if not is_instance_valid(rb):
			continue
		rb.sleeping = false
		var imp := Vector3(randf_range(-1.1, 1.1), randf_range(0.55, 1.15), randf_range(-1.1, 1.1)) * strength * clampf(rb.mass, 0.6, 1.35)
		rb.apply_central_impulse(imp)


var last_capture_batch: Array[Dictionary] = []


func check_chute_captures() -> bool:
	var any_captured: bool = false
	last_capture_batch.clear()
	for i in range(_capsules.size() - 1, -1, -1):
		var entry: Dictionary = _capsules[i]
		var rb: RigidBody3D = entry["rb"]
		if not is_instance_valid(rb):
			_capsules.remove_at(i)
			continue
		if rb.position.y < -0.05 and rb.position.x <= -0.44 + 0.06 and rb.position.z >= 0.34 - 0.06:
			any_captured = true
			var prize_id: String = String(entry.get("prize_id", entry.get("unit_id", "brass_gear")))
			var pkey: String = String(entry.get("phys_key", "capsule_standard"))
			var cap_mass: float = float(entry.get("mass", rb.mass))
			_stage.unregister_body(rb)
			rb.queue_free()
			_capsules.remove_at(i)

			var is_rec: bool = bool(entry.get("recovery_marked", false))
			var res: Dictionary = IncrementalState.on_vault_extracted(IncrementalState.current_tier) if pkey == "vault_heavy" else IncrementalState.on_capsule_extracted(prize_id, pkey, cap_mass, is_rec)
			var av_c: int = int(res.get("avalanche_count", 1))
			var is_special: bool = bool(res.get("is_new_trophy", false)) or String(res.get("variant", "normal")) != "normal" or pkey == "gold_bullion" or av_c >= 2
			var use_hit_stop: bool = (av_c >= 2) or String(res.get("variant", "normal")) != "normal" or pkey == "gold_bullion"
			var stop_dur: float = 0.075 if (av_c >= 3 or String(res.get("variant", "normal")) == "holo") else 0.048
			var pitch_val: float = 1.0 + 0.11 * float(mini(av_c - 1, 5)) + (0.08 if is_special else 0.0)
			FeedbackBus.trigger("large" if is_special else "medium", Vector3.ZERO, {
				"sfx": "jackpot" if is_special else "chute_win",
				"pitch": pitch_val,
				"trauma_scale": 0.95 if (av_c >= 2 or pkey == "gold_bullion") else (0.72 if is_special else 0.65),
				"skip_hit_stop": not use_hit_stop,
				"hit_stop": stop_dur if use_hit_stop else 0.0,
				"slow_scale": 0.18,
			})
			var zoom_d: float = -3.4 if av_c >= 3 else (-2.2 if is_special else -1.1)
			EventBus.camera_zoom_punch_requested.emit(zoom_d, 0.22)
			last_capture_batch.append(res)
			EventBus.prize_captured.emit(res)

			var av_count: int = int(res.get("avalanche_count", 1))
			var av_mult: float = float(res.get("avalanche_mult", 1.0))
			var msg: String = "+%d 코인 · %s" % [int(res["coins"]), String(res["prize_name"])]
			if int(res["scrap"]) > 0:
				msg += " (+고철 %d)" % int(res["scrap"])
			if av_count >= 2:
				msg = "★ AVALANCHE ×%.1f (%d연쇄!) " % [av_mult, av_count] + msg
			if String(res["variant"]) == "holo":
				msg = "★ HOLO 변종! " + msg
			elif String(res["variant"]) == "gold":
				msg = "★ GOLD 변종! " + msg
			if bool(res["is_new_trophy"]):
				msg += " [진열장 등록!]"
			if bool(res.get("midas_promoted", false)):
				msg = "★ 연금술 골드 승격! " + msg
			if bool(res.get("recovery_bonus", false)):
				msg = "★ 회수 성공 +30%! " + msg
			if bool(res.get("energy_refunded", false)):
				msg += " [EN+1 환급]"
			if not bool(res.get("is_vault", false)):
				var toast_col: Color = Color("#f472b6") if av_count >= 2 else (Color("#67e8f9") if is_special else Color("#fde047"))
				EventBus.toast_requested.emit(msg, toast_col)
	return any_captured


func get_active_build_ring_count() -> int:
	return _active_build_rings


func sync_multimeshes(_delta: float = 0.016) -> void:
	if _cap_bottom_mm == null or _cap_seam_mm == null or _cap_top_mm == null:
		return
	_ring_pulse_t += _delta
	_active_build_rings = 0
	var mm_bot := _cap_bottom_mm.multimesh
	var mm_seam := _cap_seam_mm.multimesh
	var mm_top := _cap_top_mm.multimesh
	var cap_count := mini(_capsules.size(), mm_bot.instance_count)
	var flip_bot := Basis(Vector3.RIGHT, PI)
	var hide_xf := Transform3D(Basis().scaled(Vector3.ZERO), Vector3(0.0, -50.0, 0.0))

	var ring_i := 0
	var metal_i := 0
	var tumbler_i := 0
	var inv_stage := _stage.global_transform.affine_inverse() if _stage.is_inside_tree() else Transform3D.IDENTITY

	for i in range(mm_bot.instance_count):
		if i < cap_count:
			var entry := _capsules[i]
			var rb: RigidBody3D = entry["rb"]
			if is_instance_valid(rb):
				var rb_xf := (inv_stage * rb.get_global_transform_interpolated()) if rb.is_inside_tree() else rb.transform
				var r: float = float(entry["radius"])
				var scaled_basis := rb_xf.basis.scaled(Vector3.ONE * r)
				var xf := Transform3D(scaled_basis, rb_xf.origin)
				if bool(entry.get("is_box", false)):
					mm_top.set_instance_transform(i, hide_xf)
					mm_seam.set_instance_transform(i, hide_xf)
					mm_bot.set_instance_transform(i, hide_xf)
				else:
					mm_top.set_instance_transform(i, xf)
					mm_seam.set_instance_transform(i, xf)
					mm_bot.set_instance_transform(i, Transform3D(scaled_basis * flip_bot, rb_xf.origin))
					var col: Color = entry["color"]
					mm_bot.set_instance_color(i, col)
				if _cap_shadow_mm != null:
					var bp := rb_xf.origin
					var in_chute_hole := (bp.x < -0.34 and bp.z > 0.22)
					var lift_h := maxf(0.0, bp.y - r)
					if in_chute_hole or lift_h > 0.65:
						_cap_shadow_mm.multimesh.set_instance_transform(i, hide_xf)
					else:
						var fade := clampf(1.0 - lift_h / 0.65, 0.0, 1.0)
						var srad := r * (0.96 + lift_h * 0.45)
						_cap_shadow_mm.multimesh.set_instance_transform(i, Transform3D(Basis().scaled(Vector3(srad, 1.0, srad)), Vector3(bp.x, 0.016, bp.z)))
						_cap_shadow_mm.multimesh.set_instance_color(i, Color(1.0, 1.0, 1.0, fade))
				if _build_target_ring_mm != null:
					var bp2 := rb_xf.origin
					var in_chute2 := (bp2.x < -0.34 and bp2.z > 0.22)
					var lift_h2 := maxf(0.0, bp2.y - r)
					var uid_cap := String(entry.get("unit_id", ""))
					var ring_col := Color(0, 0, 0, 0)
					var ring_scale := 1.0
					if not in_chute2 and lift_h2 <= 0.55 and uid_cap != "":
						var cap_m: float = float(entry.get("mass", 0.5))
						if IncrementalState.is_capsule_overloaded(cap_m):
							var pulse_r: float = 0.65 + 0.30 * sin(_ring_pulse_t * 5.0 + float(i))
							ring_col = Color(0.98, 0.25, 0.28, pulse_r)
							ring_scale = 1.08
						elif not IncrementalState.trophy_collection.has(uid_cap):
							var pulse_n: float = 0.72 + 0.25 * sin(_ring_pulse_t * 3.8 + float(i))
							ring_col = Color(0.22, 0.85, 0.96, pulse_n)
							ring_scale = 1.05
					if ring_col.a > 0.05:
						var fade2 := clampf(1.0 - lift_h2 / 0.55, 0.0, 1.0)
						var brad := r * ring_scale
						_build_target_ring_mm.multimesh.set_instance_transform(i, Transform3D(Basis().scaled(Vector3(brad, 1.0, brad)), Vector3(bp2.x, 0.022, bp2.z)))
						_build_target_ring_mm.multimesh.set_instance_color(i, Color(ring_col.r, ring_col.g, ring_col.b, ring_col.a * fade2))
						_active_build_rings += 1
					else:
						_build_target_ring_mm.multimesh.set_instance_transform(i, hide_xf)

				var pkey := String(entry["phys_key"])
				if pkey == "capsule_ring" and ring_i < _ring_loop_mm.multimesh.instance_count:
					_ring_loop_mm.multimesh.set_instance_transform(ring_i, Transform3D(rb_xf.basis.rotated(rb_xf.basis.x, PI * 0.5), rb_xf * Vector3(0.0, r + 0.032, 0.0)))
					ring_i += 1
				elif pkey == "capsule_metal_hex" and metal_i < _metal_rib_mm.multimesh.instance_count:
					_metal_rib_mm.multimesh.set_instance_transform(metal_i, rb_xf)
					metal_i += 1
				elif pkey == "capsule_tumbler" and tumbler_i < _tumbler_weight_mm.multimesh.instance_count:
					_tumbler_weight_mm.multimesh.set_instance_transform(tumbler_i, Transform3D(rb_xf.basis, rb_xf * Vector3(0.0, -r * 0.72, 0.0)))
					tumbler_i += 1
				continue
		mm_top.set_instance_transform(i, hide_xf)
		mm_seam.set_instance_transform(i, hide_xf)
		mm_bot.set_instance_transform(i, hide_xf)
		if _cap_shadow_mm != null:
			_cap_shadow_mm.multimesh.set_instance_transform(i, hide_xf)
		if _build_target_ring_mm != null:
			_build_target_ring_mm.multimesh.set_instance_transform(i, hide_xf)

	for i in range(ring_i, _ring_loop_mm.multimesh.instance_count):
		_ring_loop_mm.multimesh.set_instance_transform(i, hide_xf)
	for i in range(metal_i, _metal_rib_mm.multimesh.instance_count):
		_metal_rib_mm.multimesh.set_instance_transform(i, hide_xf)
	for i in range(tumbler_i, _tumbler_weight_mm.multimesh.instance_count):
		_tumbler_weight_mm.multimesh.set_instance_transform(i, hide_xf)


func _spawn_lod_figurine(path: String, hero_id: String = "", udef: Dictionary = {}) -> Node3D:
	if not _lod_cache.has(path):
		_lod_cache[path] = load(path) if ResourceLoader.exists(path) else null
	var ps: PackedScene = _lod_cache[path]
	if ps == null:
		return null
	var inst := ps.instantiate() as Node3D
	if inst != null:
		var mat := _get_figurine_mat_for_hero(hero_id, udef)
		_disable_shadows_and_apply_vcol(inst, mat)
	return inst


func _get_figurine_mat_for_hero(hero_id: String, udef: Dictionary) -> Material:
	var key := hero_id if hero_id != "" else "_default"
	if _hero_fig_mats.has(key):
		return _hero_fig_mats[key] as Material
	if ResourceLoader.exists("res://scripts/shaders/capsule_figurine.gdshader"):
		var sm := ShaderMaterial.new()
		sm.shader = load("res://scripts/shaders/capsule_figurine.gdshader")
		var base_col: Color = udef.get("color", Color("#d8b06a"))

		var rarity := String(udef.get("rarity", "common"))
		var rim_col := Color("#f5d482") if rarity == "common" else (Color("#7dd3fc") if rarity == "rare" else Color("#e879f9"))
		var rim_str := 0.22 if rarity == "common" else (0.36 if rarity == "rare" else 0.52)
		sm.set_shader_parameter("hero_tint", Vector3(base_col.r, base_col.g, base_col.b))
		var acc := base_col.darkened(0.58)
		sm.set_shader_parameter("hero_accent", Vector3(acc.r, acc.g, acc.b))
		sm.set_shader_parameter("rim_color", Vector3(rim_col.r, rim_col.g, rim_col.b))
		sm.set_shader_parameter("rim_strength", rim_str)
		sm.set_shader_parameter("metallic_val", 0.34 if ("warrior" in hero_id or "spear" in hero_id or "cavalry" in hero_id) else 0.18)
		_hero_fig_mats[key] = sm
		return sm
	return _get_figurine_mat()


func _get_figurine_mat() -> Material:
	if _fig_mat != null:
		return _fig_mat
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.roughness = 0.36
	m.metallic = 0.14
	_fig_mat = m
	return _fig_mat


func _disable_shadows_and_apply_vcol(node: Node, mat: Material = null) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var has_tex := false
		if mi.mesh != null and mi.mesh.get_surface_count() > 0:
			var orig := mi.get_active_material(0)
			if orig is StandardMaterial3D and (orig as StandardMaterial3D).albedo_texture != null:
				has_tex = true
		if not has_tex:
			mi.material_override = mat if mat != null else _get_figurine_mat()
	for c in node.get_children():
		_disable_shadows_and_apply_vcol(c, mat)

func _on_capsule_contact(_other: Node, rb: RigidBody3D, pkey: String) -> void:
	if not is_instance_valid(rb):
		return
	var prof := ProfileManager.profile
	if prof == null or not prof.enable_capsule_contact_sfx:
		return
	var spd := rb.linear_velocity.length()
	if spd < 0.72:
		return
	var now_ms := Time.get_ticks_msec()
	if now_ms - _last_contact_sfx_ms < 85:
		return
	_last_contact_sfx_ms = now_ms
	var sfx_key := "capsule_metal" if pkey in ["capsule_metal_hex", "capsule_ring"] else "capsule_plastic"
	var vol_db := clampf((spd - 1.5) * 2.5, -10.0, -2.0)
	AudioManager.play_sfx(sfx_key, randf_range(0.92, 1.10), vol_db)


func ensure_min_capsules(min_count: int = 8) -> void:
	if _capsules.size() < min_count:
		respawn_bin_capsules()


func _make_hex_capsule_shape(cap_r: float) -> ConvexPolygonShape3D:
	var pts := PackedVector3Array()
	var r_eq := cap_r * 1.03
	var y_eq := cap_r * 0.20
	for i in range(6):
		var a := float(i) * TAU / 6.0
		var c := cos(a)
		var sv := sin(a)
		pts.append(Vector3(c * r_eq, y_eq, sv * r_eq))
		pts.append(Vector3(c * r_eq, -y_eq, sv * r_eq))
	var sh := ConvexPolygonShape3D.new()
	sh.points = pts
	return sh

func _build_hollow_hemisphere_mesh(radius: float, radial_segments: int, rings: int) -> ArrayMesh:
	# Open-bottom hollow hemisphere shell (no flat equatorial cap) so figurines sit inside a true bowl
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var r_steps := maxi(3, rings)
	var s_steps := maxi(8, radial_segments)
	for ri in range(r_steps):
		var t0 := (float(ri) / float(r_steps)) * (PI * 0.5)
		var t1 := (float(ri + 1) / float(r_steps)) * (PI * 0.5)
		var y0 := cos(t0) * radius
		var y1 := cos(t1) * radius
		var rr0 := sin(t0) * radius
		var rr1 := sin(t1) * radius
		for si in range(s_steps):
			var a0 := (float(si) / float(s_steps)) * TAU
			var a1 := (float(si + 1) / float(s_steps)) * TAU
			var p00 := Vector3(rr0 * cos(a0), y0, rr0 * sin(a0))
			var p10 := Vector3(rr1 * cos(a0), y1, rr1 * sin(a0))
			var p11 := Vector3(rr1 * cos(a1), y1, rr1 * sin(a1))
			var p01 := Vector3(rr0 * cos(a1), y0, rr0 * sin(a1))
			if ri > 0:
				st.set_color(Color.WHITE); st.set_normal(p00.normalized()); st.add_vertex(p00)
				st.set_color(Color.WHITE); st.set_normal(p10.normalized()); st.add_vertex(p10)
				st.set_color(Color.WHITE); st.set_normal(p11.normalized()); st.add_vertex(p11)
				st.set_color(Color.WHITE); st.set_normal(p00.normalized()); st.add_vertex(p00)
				st.set_color(Color.WHITE); st.set_normal(p11.normalized()); st.add_vertex(p11)
				st.set_color(Color.WHITE); st.set_normal(p01.normalized()); st.add_vertex(p01)
			else:
				st.set_color(Color.WHITE); st.set_normal(Vector3.UP); st.add_vertex(p00)
				st.set_color(Color.WHITE); st.set_normal(p10.normalized()); st.add_vertex(p10)
				st.set_color(Color.WHITE); st.set_normal(p11.normalized()); st.add_vertex(p11)
	return st.commit()


func _attach_rarity_beam(rb: RigidBody3D, col: Color, _height: float, rad: float) -> void:
	var halo_root := Node3D.new()
	halo_root.name = "RarityBeam"
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	mat.albedo_color = Color(col.r, col.g, col.b, 0.48)
	var ring_r: float = maxf(rad * 1.9, 0.20)
	for rot in [Vector3(0.42, 0.25, 0.18), Vector3(-0.38, -0.35, -0.22)]:
		var ring := MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.inner_radius = ring_r * 0.92
		tm.outer_radius = ring_r
		tm.rings = 20
		tm.ring_segments = 6
		ring.mesh = tm
		ring.rotation = rot
		ring.material_override = mat
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		halo_root.add_child(ring)
	rb.add_child(halo_root)


func clear_recovery_markers() -> void:
	for entry in _capsules:
		if bool(entry.get("recovery_marked", false)):
			entry["recovery_marked"] = false
			var rb: RigidBody3D = entry.get("rb")
			if is_instance_valid(rb):
				var ring := rb.get_node_or_null("RecoveryRing")
				if ring != null:
					ring.queue_free()


func mark_recovery_prize(target_entry: Dictionary) -> bool:
	clear_recovery_markers()
	if target_entry.is_empty():
		return false
	var target_rb: RigidBody3D = target_entry.get("rb")
	if not is_instance_valid(target_rb):
		return false
	for entry in _capsules:
		if entry.get("rb") == target_rb:
			entry["recovery_marked"] = true
			var ring := MeshInstance3D.new()
			ring.name = "RecoveryRing"
			var tm := TorusMesh.new()
			tm.inner_radius = 0.22; tm.outer_radius = 0.265; tm.rings = 16; tm.ring_segments = 6
			ring.mesh = tm
			var rmat := StandardMaterial3D.new()
			rmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			rmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			rmat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
			rmat.albedo_color = Color("#fb923c", 0.85)
			ring.material_override = rmat
			ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			target_rb.add_child(ring)
			return true
	return false
