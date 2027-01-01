class_name AutoClawController
extends Node

## Seamless Manual <-> Auto-Claw Idle controller (Cast n Chill pattern).
## Prioritizes liftable Golden Vaults & undiscovered trophies, steers trolley smoothly,
## triggers drop automatically, and executes smart mid-air brakes at AI Lv.2+ (GOOD) / Lv.3+ (PERFECT).

var _claw_stage: ClawStage
var _target_xz := Vector2.ZERO
var _has_target: bool = false
var _drop_wait: float = 0.0
var _auto_braked_this_drop: bool = false
var _last_target_id: int = 0
var _avoid_ids: Array[int] = []


func bind_stage(stage: ClawStage) -> void:
	_claw_stage = stage


func _physics_process(delta: float) -> void:
	if _claw_stage == null or not _claw_stage.stage_active:
		return
	if not IncrementalState.auto_claw_enabled:
		_has_target = false
		_auto_braked_this_drop = false
		return
	if IncrementalState.is_shift_summary_open or IncrementalState.is_upgrade_modal_open:
		_claw_stage.input_move = Vector2.ZERO
		return

	# Smart mid-air brake during DESCEND for auto_claw_ai Lv.2+
	if _claw_stage.state == ClawStage.ClawState.DESCEND:
		_claw_stage.input_move = Vector2.ZERO
		if not _auto_braked_this_drop:
			var ai_lv: int = IncrementalState.get_upgrade_level("auto_claw_ai")
			if ai_lv >= 2:
				var ts: Dictionary = _claw_stage.get_clamp_timing_state()
				if bool(ts.get("valid", false)):
					var dy: float = float(ts.get("dy", 9.0))
					var should_brake: bool = false
					if ai_lv >= 3:
						var hub_vy: float = _claw_stage.physics_rig.claw_hub.linear_velocity.y if (_claw_stage.physics_rig != null and _claw_stage.physics_rig.claw_hub != null) else -1.0
						var stalled_in_good: bool = _claw_stage.state_timer >= 0.35 and hub_vy > -0.25 and bool(ts.get("in_good", false)) and dy <= 0.10
						if bool(ts.get("in_perfect", false)) or stalled_in_good:
							should_brake = true
					elif ai_lv == 2 and bool(ts.get("in_good", false)) and dy <= 0.13:
						should_brake = true
					if should_brake:
						_auto_braked_this_drop = true
						_claw_stage.trigger_drop(false)
		return

	if _claw_stage.state != ClawStage.ClawState.IDLE:
		_claw_stage.input_move = Vector2.ZERO
		_has_target = false
		return
	_auto_braked_this_drop = false
	if IncrementalState.energy_left <= 0:
		_claw_stage.input_move = Vector2.ZERO
		return

	if not _has_target:
		_pick_best_target()
		var ai_lv: int = IncrementalState.get_upgrade_level("auto_claw_ai")
		_drop_wait = maxf(0.18, 0.72 - float(ai_lv) * 0.20)

	var cur_xz := Vector2(_claw_stage.trolley_pos.x, _claw_stage.trolley_pos.z)
	var diff: Vector2 = _target_xz - cur_xz
	if diff.length() > 0.04:
		_claw_stage.input_move = diff.normalized()
	else:
		_claw_stage.input_move = Vector2.ZERO
		_drop_wait -= delta
		if _drop_wait <= 0.0:
			_has_target = false
			_claw_stage.trigger_drop(false)


func score_capsule_entry(entry: Dictionary, cap_kg: float) -> float:
	var mass: float = float(entry.get("mass", 0.5))
	var pid: String = String(entry.get("prize_id", entry.get("unit_id", "")))
	var pdef: Dictionary = PrizeCatalog.PRIZES.get(pid, {})
	var skey: String = String(entry.get("shell_key", "capsule_standard"))
	var sdef: Dictionary = PrizeCatalog.CAPSULE_PHYSICS.get(skey, {})
	var val: float = float(pdef.get("base_coins", 10.0)) * float(sdef.get("value_mult", 1.0))
	var is_v: bool = bool(entry.get("is_vault", false))
	var liftable: bool = (not IncrementalState.is_vault_overloaded(mass)) if is_v else (mass <= cap_kg * 1.05)
	var liftable_mult: float = 1.0 if liftable else 0.04
	var vault_bonus: float = 3.5 if (is_v and liftable) else 1.0
	var dex_bonus: float = 1.5 if (pid != "" and not IncrementalState.trophy_collection.has(pid)) else 1.0
	var rb_node = entry.get("rb")
	var height_mult: float = 1.0
	if rb_node != null and is_instance_valid(rb_node):
		height_mult = clampf(0.15 + maxf(0.0, rb_node.position.y - 0.15) * 3.5, 0.15, 3.0)
	return val * liftable_mult * vault_bonus * dex_bonus * height_mult


func _pick_best_target() -> void:
	if _claw_stage == null or _claw_stage.spawner == null:
		_target_xz = Vector2.ZERO
		_has_target = true
		return
	var caps: Array[Dictionary] = _claw_stage.spawner.get_capsules()
	var cap_kg: float = IncrementalState.get_lift_capacity_kg()
	var best_score: float = -1.0
	var best_xz := Vector2(0.0, 0.0)
	var best_id: int = 0
	for entry in caps:
		var rb: RigidBody3D = entry.get("rb")
		if not is_instance_valid(rb):
			continue
		if absf(rb.position.x) > 0.90 or absf(rb.position.z) > 0.78:
			continue
		var score: float = score_capsule_entry(entry, cap_kg)
		var rid: int = rb.get_instance_id()
		if _avoid_ids.has(rid):
			score *= 0.15
		if score > best_score:
			best_score = score
			best_xz = Vector2(clampf(rb.position.x, -0.95, 0.95), clampf(rb.position.z, -0.82, 0.82))
			best_id = rid
	if best_id != 0:
		if best_id == _last_target_id:
			if not _avoid_ids.has(best_id):
				_avoid_ids.append(best_id)
				if _avoid_ids.size() > 4:
					_avoid_ids.pop_front()
		_last_target_id = best_id
	_target_xz = best_xz
	_has_target = true
