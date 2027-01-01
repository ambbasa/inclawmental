class_name TrophyShelf3D
extends Node3D

## Illuminated 3D Trophy Display Shelf standing beside the arcade claw cabinet.
## Populates real 3D figurine GLBs from PrizeCatalog as the player extracts them,
## applying Gold / Holo material finishes and gentle turntable rotation.

var _shelf_root: Node3D
var _slot_mounts: Array[Node3D] = []
var _figurine_nodes: Array[Node3D] = []
var _displayed_entries: Array[Dictionary] = []
var _hover_ring: MeshInstance3D
var _hovered_prize_id: String = ""
var _rot_t: float = 0.0


func _ready() -> void:
	position = Vector3(2.65, 0.0, -0.35)
	rotation_degrees.y = -22.0
	_build_shelf_frame()
	EventBus.trophy_discovered.connect(func(_pid: String, _v: String, _n: bool): rebuild_trophies())
	EventBus.upgrade_purchased.connect(func(uid: String, _lv: int):
		if uid == "trophy_shelf_slots":
			rebuild_trophies()
	)
	rebuild_trophies()


func _process(delta: float) -> void:
	_rot_t += delta
	for i in range(_figurine_nodes.size()):
		var n: Node3D = _figurine_nodes[i]
		if is_instance_valid(n):
			var is_hov: bool = (i < _displayed_entries.size() and String(_displayed_entries[i].get("prize_id", "")) == _hovered_prize_id and _hovered_prize_id != "")
			n.rotation.y = _rot_t * (1.85 if is_hov else 0.75) + float(i) * 0.6
			var target_s: float = 1.14 if is_hov else 1.0
			n.scale = n.scale.lerp(Vector3.ONE * target_s, clampf(delta * 14.0, 0.0, 1.0))
	if is_instance_valid(_hover_ring) and _hover_ring.visible:
		var pulse: float = 1.0 + sin(_rot_t * 7.0) * 0.06
		_hover_ring.scale = Vector3(pulse, 1.0, pulse)


func _build_shelf_frame() -> void:
	_shelf_root = Node3D.new()
	_shelf_root.name = "ShelfFrame"
	add_child(_shelf_root)

	var frame_mat := StandardMaterial3D.new()
	frame_mat.albedo_color = Color("#261911")
	frame_mat.metallic = 0.14
	frame_mat.roughness = 0.58

	var led_mat := StandardMaterial3D.new()
	led_mat.albedo_color = Color("#d4a84f")
	led_mat.emission_enabled = true
	led_mat.emission = Color("#f59e0b")
	led_mat.emission_energy_multiplier = 0.95

	# Backboard
	var back := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(1.55, 2.55, 0.08)
	back.mesh = bm
	back.material_override = frame_mat
	back.position = Vector3(0.0, 1.35, -0.22)
	_shelf_root.add_child(back)

	# 3 Horizontal Shelves (4 slots per shelf = up to 12 trophies)
	var shelf_ys: Array[float] = [0.65, 1.35, 2.05]
	var slot_xs: Array[float] = [-0.52, -0.17, 0.17, 0.52]
	for sy in shelf_ys:
		var plank := MeshInstance3D.new()
		var pm := BoxMesh.new()
		pm.size = Vector3(1.50, 0.05, 0.42)
		plank.mesh = pm
		plank.material_override = frame_mat
		plank.position = Vector3(0.0, sy, 0.0)
		_shelf_root.add_child(plank)

		var strip := MeshInstance3D.new()
		var sm := BoxMesh.new()
		sm.size = Vector3(1.44, 0.018, 0.02)
		strip.mesh = sm
		strip.material_override = led_mat
		strip.position = Vector3(0.0, sy + 0.03, 0.19)
		_shelf_root.add_child(strip)

		for sx in slot_xs:
			var mount := Node3D.new()
			mount.position = Vector3(sx, sy + 0.04, 0.0)
			_shelf_root.add_child(mount)
			_slot_mounts.append(mount)

	# Golden hover aura ring (zero shadow overhead)
	_hover_ring = MeshInstance3D.new()
	_hover_ring.name = "TrophyHoverAura"
	var htm := TorusMesh.new()
	htm.inner_radius = 0.128; htm.outer_radius = 0.162; htm.rings = 18; htm.ring_segments = 6
	_hover_ring.mesh = htm
	var hmat := StandardMaterial3D.new()
	hmat.albedo_color = Color("#fef9c3")
	hmat.emission_enabled = true
	hmat.emission = Color("#fde047")
	hmat.emission_energy_multiplier = 2.8
	_hover_ring.material_override = hmat
	_hover_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_hover_ring.visible = false
	add_child(_hover_ring)


func rebuild_trophies() -> void:
	for n in _figurine_nodes:
		if is_instance_valid(n):
			n.queue_free()
	_figurine_nodes.clear()
	_displayed_entries.clear()

	var displayed: Array[String] = IncrementalState.displayed_trophies
	for i in range(mini(displayed.size(), _slot_mounts.size())):
		var pid: String = displayed[i]
		var pdef: Dictionary = PrizeCatalog.PRIZES.get(pid, {})
		var rec: Dictionary = IncrementalState.trophy_collection.get(pid, {})
		var variant: String = String(rec.get("best_variant", "normal"))
		var mount: Node3D = _slot_mounts[i]

		var holder := Node3D.new()
		mount.add_child(holder)

		# Pedestal disk
		var ped := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.12
		cyl.bottom_radius = 0.13
		cyl.height = 0.03
		ped.mesh = cyl
		var pmat := StandardMaterial3D.new()
		if variant == "holo":
			pmat.albedo_color = Color("#c084fc")
			pmat.emission_enabled = true
			pmat.emission = Color("#a855f7")
			pmat.emission_energy_multiplier = 1.6
		elif variant == "gold":
			pmat.albedo_color = Color("#fbbf24")
			pmat.metallic = 0.92
			pmat.roughness = 0.18
		else:
			pmat.albedo_color = Color("#334155")
			pmat.metallic = 0.45
		ped.material_override = pmat
		holder.add_child(ped)

		# Build procedural Clockwork Curio / Mascot miniature
		var inst: Node3D = PrizeMeshFactory.build_prize_mesh(pid, variant)
		if inst != null:
			inst.position = Vector3(0.0, 0.14, 0.0)
			inst.scale = Vector3.ONE * 0.30
			holder.add_child(inst)
		_figurine_nodes.append(holder)
		_displayed_entries.append({
			"prize_id": pid,
			"holder": holder,
			"radius": 0.22,
		})


func _apply_variant_tint(node: Node, variant: String) -> void:
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		var mat := StandardMaterial3D.new()
		if variant == "gold":
			mat.albedo_color = Color("#fcd34d")
			mat.metallic = 0.95
			mat.roughness = 0.16
		elif variant == "holo":
			mat.albedo_color = Color("#67e8f9")
			mat.metallic = 0.85
			mat.roughness = 0.12
			mat.emission_enabled = true
			mat.emission = Color("#c084fc")
			mat.emission_energy_multiplier = 0.9
		mi.material_override = mat
	for ch in node.get_children():
		_apply_variant_tint(ch, variant)


func pick_trophy_from_ray(ray_origin: Vector3, ray_dir: Vector3) -> String:
	var dir := ray_dir.normalized()
	if dir.length_squared() < 0.001:
		return ""
	var best_pid: String = ""
	var best_t: float = 1e9
	for entry in _displayed_entries:
		var holder: Node3D = entry.get("holder")
		if not is_instance_valid(holder):
			continue
		var center: Vector3 = holder.global_position + Vector3(0.0, 0.16, 0.0)
		var r: float = float(entry.get("radius", 0.22))
		var oc: Vector3 = center - ray_origin
		var t: float = oc.dot(dir)
		if t <= 0.0 or t >= best_t:
			continue
		var perp_sq: float = oc.length_squared() - t * t
		if perp_sq <= r * r:
			best_t = t
			best_pid = String(entry.get("prize_id", ""))
	return best_pid


func set_hovered_trophy(prize_id: String) -> void:
	_hovered_prize_id = prize_id
	if not is_instance_valid(_hover_ring):
		return
	if prize_id == "":
		_hover_ring.visible = false
		return
	for entry in _displayed_entries:
		if String(entry.get("prize_id", "")) == prize_id:
			var holder: Node3D = entry.get("holder")
			if is_instance_valid(holder):
				_hover_ring.global_position = holder.global_position + Vector3(0.0, 0.025, 0.0)
				_hover_ring.visible = true
				return
	_hover_ring.visible = false
