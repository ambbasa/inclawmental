class_name PrizeMeshFactory
extends RefCounted

## Procedural 3D PBR Miniature Builder for inCLAWmental's 15 Clockwork Curios & Mascots.
## Replaces legacy combat unit GLBs with cohesive, crisp-silhouette collectibles shared by
## both ClawPrizeSpawner (inside capsules/boxes) and TrophyShelf3D (on the 3D display shelf).


static func build_prize_mesh(prize_id: String, variant: String = "normal") -> Node3D:
	var root := Node3D.new()
	root.name = "Prize_%s" % prize_id
	var pdef: Dictionary = PrizeCatalog.PRIZES.get(prize_id, PrizeCatalog.PRIZES.get("brass_gear", {}))
	var base_col: Color = pdef.get("color", Color("#f59e0b"))

	var main_mat: StandardMaterial3D = _make_mat(base_col, 0.30, 0.65, variant)
	var brass_mat: StandardMaterial3D = _make_mat(Color("#d4a84f"), 0.24, 0.88, variant)
	var dark_mat: StandardMaterial3D = _make_mat(Color("#1e293b"), 0.42, 0.35, variant)
	var glow_mat: StandardMaterial3D = _make_emissive_mat(base_col, variant)
	var cream_mat: StandardMaterial3D = _make_mat(Color("#f8f3e6"), 0.38, 0.10, variant)

	match prize_id:
		"brass_gear":
			_add_cyl(root, 0.34, 0.34, 0.14, 16, Vector3.ZERO, Vector3(90, 0, 0), brass_mat)
			_add_cyl(root, 0.12, 0.12, 0.19, 12, Vector3.ZERO, Vector3(90, 0, 0), dark_mat)
			for i in range(8):
				var ang: float = float(i) * TAU / 8.0
				var pos := Vector3(cos(ang) * 0.38, sin(ang) * 0.38, 0.0)
				_add_box(root, Vector3(0.11, 0.11, 0.14), pos, Vector3(0, 0, rad_to_deg(ang)), brass_mat)
		"vintage_dice":
			_add_box(root, Vector3(0.50, 0.50, 0.50), Vector3.ZERO, Vector3(12, 24, 8), cream_mat)
			for pip in [Vector3(-0.12, 0.12, 0.255), Vector3(0.12, -0.12, 0.255), Vector3(0.0, 0.0, 0.255), Vector3(-0.12, -0.12, 0.255), Vector3(0.12, 0.12, 0.255)]:
				_add_sphere(root, 0.045, pip, dark_mat)
		"velvet_duck":
			_add_sphere(root, 0.26, Vector3(0.0, -0.08, -0.04), main_mat)
			_add_sphere(root, 0.18, Vector3(0.0, 0.18, 0.12), main_mat)
			_add_box(root, Vector3(0.12, 0.06, 0.15), Vector3(0.0, 0.16, 0.30), Vector3.ZERO, _make_mat(Color("#f97316"), 0.35, 0.12, variant))
			_add_sphere(root, 0.032, Vector3(-0.08, 0.23, 0.25), dark_mat)
			_add_sphere(root, 0.032, Vector3(0.08, 0.23, 0.25), dark_mat)
		"pocket_compass":
			_add_cyl(root, 0.34, 0.34, 0.12, 20, Vector3.ZERO, Vector3(90, 0, 0), brass_mat)
			_add_cyl(root, 0.27, 0.27, 0.135, 20, Vector3.ZERO, Vector3(90, 0, 0), cream_mat)
			_add_box(root, Vector3(0.05, 0.36, 0.16), Vector3.ZERO, Vector3(0, 0, -28), _make_mat(Color("#ef4444"), 0.30, 0.25, variant))
			_add_torus(root, 0.07, 0.10, Vector3(0.0, 0.39, 0.0), Vector3(90, 0, 0), brass_mat)
		"clockwork_cat":
			_add_sphere(root, 0.24, Vector3(0.0, -0.10, 0.0), main_mat)
			_add_sphere(root, 0.19, Vector3(0.0, 0.18, 0.04), main_mat)
			_add_prism_ear(root, Vector3(-0.11, 0.36, 0.04), main_mat)
			_add_prism_ear(root, Vector3(0.11, 0.36, 0.04), main_mat)
			_add_cyl(root, 0.06, 0.06, 0.22, 10, Vector3(0.18, 0.08, 0.12), Vector3(-25, 0, -22), brass_mat)
			_add_sphere(root, 0.03, Vector3(-0.07, 0.21, 0.21), dark_mat)
			_add_sphere(root, 0.03, Vector3(0.07, 0.21, 0.21), dark_mat)
		"iron_bear":
			_add_sphere(root, 0.25, Vector3(0.0, -0.10, 0.0), main_mat)
			_add_sphere(root, 0.19, Vector3(0.0, 0.19, 0.02), main_mat)
			_add_sphere(root, 0.075, Vector3(-0.14, 0.34, 0.02), main_mat)
			_add_sphere(root, 0.075, Vector3(0.14, 0.34, 0.02), main_mat)
			_add_box(root, Vector3(0.08, 0.22, 0.08), Vector3(0.0, -0.05, -0.27), Vector3.ZERO, brass_mat)
			_add_torus(root, 0.06, 0.09, Vector3(0.0, -0.05, -0.34), Vector3(0, 90, 0), brass_mat)
		"brass_watch":
			_add_cyl(root, 0.36, 0.36, 0.13, 22, Vector3.ZERO, Vector3(90, 0, 0), brass_mat)
			_add_cyl(root, 0.29, 0.29, 0.145, 22, Vector3.ZERO, Vector3(90, 0, 0), cream_mat)
			_add_box(root, Vector3(0.04, 0.22, 0.165), Vector3(0.0, 0.08, 0.0), Vector3(0, 0, 15), dark_mat)
			_add_box(root, Vector3(0.18, 0.04, 0.165), Vector3(0.06, 0.0, 0.0), Vector3(0, 0, -10), dark_mat)
			_add_torus(root, 0.08, 0.11, Vector3(0.0, 0.43, 0.0), Vector3(90, 0, 0), brass_mat)
		"bolt_bot":
			_add_box(root, Vector3(0.36, 0.32, 0.28), Vector3(0.0, -0.10, 0.0), Vector3.ZERO, main_mat)
			_add_box(root, Vector3(0.30, 0.24, 0.24), Vector3(0.0, 0.22, 0.0), Vector3.ZERO, brass_mat)
			_add_box(root, Vector3(0.22, 0.07, 0.04), Vector3(0.0, 0.23, 0.125), Vector3.ZERO, glow_mat)
			_add_cyl(root, 0.025, 0.025, 0.16, 8, Vector3(0.0, 0.40, 0.0), Vector3.ZERO, brass_mat)
			_add_sphere(root, 0.05, Vector3(0.0, 0.48, 0.0), glow_mat)
		"glass_hourglass":
			_add_cyl(root, 0.26, 0.26, 0.05, 16, Vector3(0.0, -0.34, 0.0), Vector3.ZERO, brass_mat)
			_add_cyl(root, 0.26, 0.26, 0.05, 16, Vector3(0.0, 0.34, 0.0), Vector3.ZERO, brass_mat)
			_add_cyl(root, 0.20, 0.03, 0.30, 14, Vector3(0.0, 0.16, 0.0), Vector3.ZERO, glow_mat)
			_add_cyl(root, 0.03, 0.20, 0.30, 14, Vector3(0.0, -0.16, 0.0), Vector3.ZERO, glow_mat)
			for sx in [-0.20, 0.20]:
				_add_cyl(root, 0.022, 0.022, 0.66, 8, Vector3(sx, 0.0, 0.0), Vector3.ZERO, brass_mat)
		"cut_ruby":
			_add_cyl(root, 0.30, 0.16, 0.22, 6, Vector3(0.0, 0.11, 0.0), Vector3.ZERO, glow_mat)
			_add_cyl(root, 0.30, 0.02, 0.30, 6, Vector3(0.0, -0.15, 0.0), Vector3.ZERO, main_mat)
			_add_torus(root, 0.27, 0.31, Vector3(0.0, 0.0, 0.0), Vector3.ZERO, brass_mat)
		"golden_owl":
			_add_sphere(root, 0.25, Vector3(0.0, -0.06, 0.0), brass_mat)
			_add_sphere(root, 0.20, Vector3(0.0, 0.20, 0.03), brass_mat)
			_add_sphere(root, 0.065, Vector3(-0.08, 0.23, 0.18), glow_mat)
			_add_sphere(root, 0.065, Vector3(0.08, 0.23, 0.18), glow_mat)
			_add_box(root, Vector3(0.07, 0.08, 0.09), Vector3(0.0, 0.16, 0.22), Vector3(35, 0, 0), dark_mat)
			_add_box(root, Vector3(0.10, 0.30, 0.18), Vector3(-0.24, -0.04, 0.0), Vector3(0, 0, 14), main_mat)
			_add_box(root, Vector3(0.10, 0.30, 0.18), Vector3(0.24, -0.04, 0.0), Vector3(0, 0, -14), main_mat)
		"mini_astrolabe":
			_add_torus(root, 0.31, 0.36, Vector3.ZERO, Vector3(90, 0, 0), brass_mat)
			_add_torus(root, 0.25, 0.29, Vector3.ZERO, Vector3(45, 35, 0), brass_mat)
			_add_torus(root, 0.19, 0.23, Vector3.ZERO, Vector3(-40, 60, 20), main_mat)
			_add_sphere(root, 0.10, Vector3.ZERO, glow_mat)
		"star_prism":
			_add_box(root, Vector3(0.36, 0.36, 0.36), Vector3.ZERO, Vector3(45, 45, 0), glow_mat)
			_add_box(root, Vector3(0.36, 0.36, 0.36), Vector3.ZERO, Vector3(0, 45, 45), main_mat)
			_add_torus(root, 0.32, 0.36, Vector3.ZERO, Vector3(70, 20, 0), brass_mat)
		"royal_crown":
			_add_cyl(root, 0.32, 0.26, 0.20, 12, Vector3(0.0, -0.08, 0.0), Vector3.ZERO, brass_mat)
			for i in range(5):
				var ang: float = float(i) * TAU / 5.0
				var p := Vector3(cos(ang) * 0.27, 0.12, sin(ang) * 0.27)
				_add_cyl(root, 0.02, 0.07, 0.22, 6, p, Vector3.ZERO, brass_mat)
				_add_sphere(root, 0.045, p + Vector3(0.0, 0.12, 0.0), glow_mat)
			_add_sphere(root, 0.18, Vector3(0.0, 0.02, 0.0), _make_mat(Color("#dc2626"), 0.45, 0.12, variant))
		"astral_clock":
			_add_cyl(root, 0.38, 0.38, 0.14, 24, Vector3.ZERO, Vector3(90, 0, 0), brass_mat)
			_add_cyl(root, 0.30, 0.30, 0.155, 24, Vector3.ZERO, Vector3(90, 0, 0), dark_mat)
			_add_torus(root, 0.17, 0.21, Vector3(0.0, 0.0, 0.09), Vector3(90, 0, 0), glow_mat)
			_add_sphere(root, 0.09, Vector3(0.0, 0.0, 0.09), glow_mat)
			_add_torus(root, 0.39, 0.44, Vector3.ZERO, Vector3(90, 0, 0), brass_mat)
		_:
			_add_sphere(root, 0.28, Vector3.ZERO, main_mat)

	if variant == "gold":
		_add_gold_star_crest(root, glow_mat)
	elif variant == "holo":
		_add_holo_prism_frame(root, glow_mat)
	return root


static func _add_gold_star_crest(parent: Node3D, mat: Material) -> void:
	var y_pos := Vector3(0.0, 0.34, 0.0)
	_add_box(parent, Vector3(0.22, 0.045, 0.045), y_pos, Vector3(0, 0, 0), mat)
	_add_box(parent, Vector3(0.045, 0.22, 0.045), y_pos, Vector3(0, 0, 0), mat)
	_add_box(parent, Vector3(0.15, 0.04, 0.04), y_pos, Vector3(0, 0, 45), mat)
	_add_box(parent, Vector3(0.15, 0.04, 0.04), y_pos, Vector3(0, 0, -45), mat)


static func _add_holo_prism_frame(parent: Node3D, mat: Material) -> void:
	_add_torus(parent, 0.36, 0.39, Vector3(0.0, 0.0, 0.0), Vector3(68, 0, 22), mat)
	_add_torus(parent, 0.36, 0.39, Vector3(0.0, 0.0, 0.0), Vector3(-68, 0, -22), mat)
	for ang in [0.0, 90.0, 180.0, 270.0]:
		var rad := deg_to_rad(ang)
		_add_box(parent, Vector3(0.075, 0.075, 0.075), Vector3(cos(rad) * 0.38, 0.02, sin(rad) * 0.38), Vector3(45, ang, 45), mat)


static func _make_mat(col: Color, rough: float, metal: float, variant: String) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	if variant == "gold":
		m.albedo_color = Color("#fcd34d")
		m.roughness = 0.16
		m.metallic = 0.96
		m.emission_enabled = true
		m.emission = Color("#b45309")
		m.emission_energy_multiplier = 0.25
	elif variant == "holo":
		m.albedo_color = Color("#67e8f9")
		m.roughness = 0.12
		m.metallic = 0.88
		m.emission_enabled = true
		m.emission = Color("#c084fc")
		m.emission_energy_multiplier = 0.85
	else:
		m.albedo_color = col
		m.roughness = rough
		m.metallic = metal
	return m


static func _make_emissive_mat(col: Color, variant: String) -> StandardMaterial3D:
	var m := _make_mat(col, 0.18, 0.45, variant)
	m.emission_enabled = true
	if variant == "normal":
		m.emission = col
		m.emission_energy_multiplier = 0.75
	return m


static func _add_box(parent: Node3D, sz: Vector3, pos: Vector3, rot_deg: Vector3, mat: Material) -> void:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)


static func _add_sphere(parent: Node3D, r: float, pos: Vector3, mat: Material) -> void:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = r
	sm.height = r * 2.0
	sm.radial_segments = 14
	sm.rings = 8
	mi.mesh = sm
	mi.position = pos
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)


static func _add_cyl(parent: Node3D, top_r: float, bot_r: float, h: float, segs: int, pos: Vector3, rot_deg: Vector3, mat: Material) -> void:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = top_r
	cm.bottom_radius = bot_r
	cm.height = h
	cm.radial_segments = segs
	mi.mesh = cm
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)


static func _add_torus(parent: Node3D, inner_r: float, outer_r: float, pos: Vector3, rot_deg: Vector3, mat: Material) -> void:
	var mi := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = inner_r
	tm.outer_radius = outer_r
	tm.rings = 16
	tm.ring_segments = 8
	mi.mesh = tm
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)


static func _add_prism_ear(parent: Node3D, pos: Vector3, mat: Material) -> void:
	_add_cyl(parent, 0.01, 0.075, 0.13, 4, pos, Vector3.ZERO, mat)
