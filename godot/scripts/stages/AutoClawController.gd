class_name AutoClawController
extends Node

## Seamless Manual <-> Auto-Claw Idle controller (Cast n Chill pattern).
## When enabled, selects the highest-value liftable capsule in the bin, steers trolley smoothly,
## and triggers drop automatically.

var _claw_stage: ClawStage
var _target_xz := Vector2.ZERO
var _has_target: bool = false
var _drop_wait: float = 0.0


func bind_stage(stage: ClawStage) -> void:
	_claw_stage = stage


func _physics_process(delta: float) -> void:
	if _claw_stage == null or not _claw_stage.stage_active:
		return
	if not IncrementalState.auto_claw_enabled:
		_has_target = false
		return
	if IncrementalState.is_shift_summary_open or IncrementalState.is_upgrade_modal_open:
		_claw_stage.input_move = Vector2.ZERO
		return
	if _claw_stage.state != ClawStage.ClawState.IDLE:
		_claw_stage.input_move = Vector2.ZERO
		_has_target = false
		return
	if IncrementalState.energy_left <= 0:
		_claw_stage.input_move = Vector2.ZERO
		return

	if not _has_target:
		_pick_best_target()
		var ai_lv: int = IncrementalState.get_upgrade_level("auto_claw_ai")
		_drop_wait = maxf(0.18, 0.72 - float(ai_lv) * 0.20)

	var cur_xz := Vector2(_claw_stage.trolley_pos.x, _claw_stage.trolley_pos.z)
	var diff: Vector2 = _target_xz - cur_xz
	if diff.length() > 0.08:
		_claw_stage.input_move = diff.normalized()
	else:
		_claw_stage.input_move = Vector2.ZERO
		_drop_wait -= delta
		if _drop_wait <= 0.0:
			_has_target = false
			_claw_stage.trigger_drop(false)


func _pick_best_target() -> void:
	if _claw_stage == null or _claw_stage.spawner == null:
		_target_xz = Vector2.ZERO
		_has_target = true
		return
	var caps: Array[Dictionary] = _claw_stage.spawner.get_capsules()
	var cap_kg: float = IncrementalState.get_lift_capacity_kg()
	var best_score: float = -1.0
	var best_xz := Vector2(0.0, 0.0)
	for entry in caps:
		var rb: RigidBody3D = entry.get("rb")
		if not is_instance_valid(rb):
			continue
		var mass: float = float(entry.get("mass", 0.5))
		var pdef: Dictionary = PrizeCatalog.PRIZES.get(String(entry.get("prize_id", "")), {})
		var skey: String = String(entry.get("shell_key", "capsule_standard"))
		var sdef: Dictionary = PrizeCatalog.CAPSULE_PHYSICS.get(skey, {})
		var val: float = float(pdef.get("base_coins", 10.0)) * float(sdef.get("value_mult", 1.0))
		var liftable_mult: float = 1.0 if mass <= cap_kg * 1.05 else 0.04
		var score: float = val * liftable_mult
		if score > best_score:
			best_score = score
			best_xz = Vector2(clampf(rb.position.x, -0.95, 0.95), clampf(rb.position.z, -0.82, 0.82))
	_target_xz = best_xz
	_has_target = true
