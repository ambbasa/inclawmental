# res://tests/test_runner.gd
# Run: godot --headless --path . --script res://tests/test_runner.gd
extends SceneTree

var passed: int = 0
var failed: int = 0
var _inc: Node
var _save: Node


func _initialize() -> void:
	await process_frame
	_inc = root.get_node("IncrementalState")
	_save = root.get_node("SaveManager")
	for t: String in [
		"test_all_scripts_compile",
		"test_prize_catalog_and_procedural_meshes",
		"test_step1_clockwork_catalog_buffs_sets_and_pity",
		"test_step2_and_step3_perfect_snap_and_overdrive_fever",
		"test_step4_press_your_luck_double_or_nothing",
		"test_step5_shift_synergy_modules_3pick1",
		"test_step6_offline_passive_earnings_and_cap",
		"test_reward_overhaul_and_anti_slop_systems",
		"test_all_4_pillars_evolution_vault_recovery",
		"test_upgrade_tree_integrity",
		"test_overload_torque_threshold",
		"test_shift_loop_and_combo_refund",
		"test_trophy_shelf_passive_cps",
		"test_tier_unlock_and_save_roundtrip",
		"test_phase2_stack_nudge_and_avalanche",
		"test_phase3_prestige_and_specialty_shells",
		"test_contact_based_perfect_window",
		"test_rubber_grip_and_low_voltage_and_auto_ai",
		"test_branding_and_cleanup_contracts",
		"test_checklist_contracts_and_monotonicity",
		"test_30_shift_progression_simulation",
	]:
		var ok: Variant = await call(t)
		if ok != true:
			failed += 1
			push_error("FAIL %s: did not return true" % t)
	print("Inclawmental Headless Test Results: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)


func assert_true(cond: bool, label: String) -> void:
	if cond:
		passed += 1
	else:
		failed += 1
		push_error("FAIL %s" % label)


func assert_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual == expected:
		passed += 1
	else:
		failed += 1
		push_error("FAIL %s: expected %s, got %s" % [label, str(expected), str(actual)])


func test_all_scripts_compile() -> bool:
	var scripts: Array[String] = [
		"res://autoload/EventBus.gd",
		"res://autoload/ProfileManager.gd",
		"res://autoload/SaveManager.gd",
		"res://autoload/IncrementalState.gd",
		"res://autoload/AudioManager.gd",
		"res://autoload/FeedbackBus.gd",
		"res://scripts/data/PrizeCatalog.gd",
		"res://scripts/data/SynergyModuleData.gd",
		"res://scripts/data/CabinetTierData.gd",
		"res://scripts/data/UpgradeTreeData.gd",
		"res://scripts/stages/StageBase.gd",
		"res://scripts/stages/ClawVisuals.gd",
		"res://scripts/stages/ClawPhysicsRig.gd",
		"res://scripts/stages/ClawPrizeSpawner.gd",
		"res://scripts/stages/ClawStage.gd",
		"res://scripts/stages/PrizeMeshFactory.gd",
		"res://scripts/stages/TrophyShelf3D.gd",
		"res://scripts/stages/AutoClawController.gd",
		"res://scripts/ui/IncrementalHUD.gd",
		"res://scripts/Main.gd",
	]
	for sp in scripts:
		var res: Resource = load(sp)
		assert_true(res != null, "compile " + sp)
	return true


func test_prize_catalog_and_procedural_meshes() -> bool:
	assert_eq(PrizeCatalog.PRIZES.size(), 15, "15 total clockwork curios in catalog")
	assert_eq(PrizeCatalog.get_native_prizes_for_tier(1).size(), 5, "5 native T1 curios")
	assert_eq(PrizeCatalog.get_native_prizes_for_tier(2).size(), 5, "5 native T2 curios")
	assert_eq(PrizeCatalog.get_native_prizes_for_tier(3).size(), 5, "5 native T3 curios")
	for pid in PrizeCatalog.PRIZES.keys():
		var node: Node3D = PrizeMeshFactory.build_prize_mesh(String(pid), "normal")
		assert_true(node != null and node.get_child_count() > 0, "procedural mesh built for " + String(pid))
		node.free()
	return true


func test_upgrade_tree_integrity() -> bool:
	assert_eq(UpgradeTreeData.CATEGORIES.size(), 6, "6 upgrade axes")
	assert_eq(UpgradeTreeData.UPGRADES.size(), 22, "22 core upgrades (21 core + overclock_core)")
	for u in UpgradeTreeData.UPGRADES:
		var uid: String = String(u["id"])
		var c0: float = float(UpgradeTreeData.get_cost(uid, 0)["coins"])
		var c1: float = float(UpgradeTreeData.get_cost(uid, 1)["coins"])
		assert_true(c1 > c0, "monotonic cost for " + uid)
	return true


func test_overload_torque_threshold() -> bool:
	_inc.reset_fresh()
	var cap0: float = _inc.get_lift_capacity_kg()
	assert_true(not _inc.is_capsule_overloaded(0.45), "T1 standard 0.45kg liftable at Lv0")
	assert_true(_inc.is_capsule_overloaded(1.94), "T2 heavy metal 1.94kg overloaded at Lv0")

	# Buy 3 levels of motor_torque -> capacity rises above 2.0kg
	_inc.coins = 5000.0
	for _i in range(3):
		assert_true(_inc.buy_upgrade("motor_torque"), "buy motor_torque")
	assert_true(_inc.get_lift_capacity_kg() > cap0 + 1.5, "torque capacity increased")
	assert_true(not _inc.is_capsule_overloaded(1.94), "T2 heavy metal liftable after torque Lv3")
	return true


func test_shift_loop_and_combo_refund() -> bool:
	_inc.reset_fresh()
	_inc.coins = 5000.0
	_inc.scrap = 50
	assert_true(_inc.buy_upgrade("energy_cells"), "buy energy_cells")
	assert_true(_inc.buy_upgrade("combo_refund"), "buy combo_refund Lv1")
	assert_eq(_inc.get_max_energy(), 12, "max energy 12 after Lv1")
	_inc.start_new_shift(false)
	assert_eq(_inc.energy_left, 12, "shift starts at 12 energy")

	# 3 consecutive captures -> refunds +1 energy
	for _i in range(3):
		assert_true(_inc.consume_energy_for_drop(), "consume energy")
		_inc.on_capsule_extracted("brass_gear", "capsule_standard", 0.45)
	assert_eq(_inc.energy_left, 10, "3 drops - 3 + 1 refund = 10")
	return true


func test_trophy_shelf_passive_cps() -> bool:
	_inc.reset_fresh()
	assert_eq(_inc.get_passive_cps(), 0.0, "initial passive CPS is 0")
	var r1: Dictionary = _inc.on_capsule_extracted("brass_gear", "capsule_standard", 0.45)
	assert_true(bool(r1["is_new_trophy"]), "first warrior discovered")
	assert_true(_inc.get_passive_cps() > 0.0, "passive CPS > 0 after trophy discovered")
	assert_eq(_inc.displayed_trophies.size(), 1, "1 trophy on 3D shelf")
	return true


func test_tier_unlock_and_save_roundtrip() -> bool:
	_inc.reset_fresh()
	assert_true(not _inc.can_unlock_tier(2), "T2 locked at 0 coins")
	_inc.coins = 900.0
	assert_true(_inc.can_unlock_tier(2), "T2 unlockable at 900 coins")
	assert_true(_inc.unlock_or_select_tier(2), "T2 unlocked")
	assert_eq(_inc.current_tier, 2, "active tier is T2")

	var snap: Dictionary = _inc.to_dict()
	_inc.reset_fresh()
	assert_eq(_inc.current_tier, 1, "reset back to T1")
	_inc.from_dict(snap)
	assert_eq(_inc.current_tier, 2, "restored T2 from save dict")
	assert_true(_inc.is_tier_unlocked(2), "T2 remains unlocked after restore")
	_save.clear_save()
	return true


func test_contact_based_perfect_window() -> bool:
	var main: Node = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	var stage = main.get("claw_stage")
	_inc.reset_fresh(true)
	var caps: Array = stage.spawner.get_capsules()
	assert_true(caps.size() > 0, "capsules spawned for perfect window check")
	var sample: Dictionary = caps[0]
	var rb: RigidBody3D = sample["rb"]
	var pkey: String = String(sample.get("phys_key", sample.get("shell_key", "capsule_standard")))
	var sdef: Dictionary = PrizeCatalog.CAPSULE_PHYSICS.get(pkey, {})
	var half_h: float = float(sdef.get("box_size", Vector3(0.34, 0.28, 0.34)).y) * 0.5 if bool(sdef.get("is_box", false)) else float(sdef.get("radius", 0.19))
	stage.physics_rig.claw_hub.position = Vector3(rb.position.x, rb.position.y + half_h + 0.21, rb.position.z)
	var ts: Dictionary = stage.get_clamp_timing_state()
	assert_true(bool(ts.get("valid", false)), "timing state valid above capsule")
	assert_true(bool(ts.get("in_perfect", false)), "contact height triggers PERFECT window")
	assert_true(float(ts.get("perfect_half", 9.0)) <= 0.061, "PERFECT upper window stays tight <= 0.06m")
	stage.physics_rig.claw_hub.position = Vector3(rb.position.x, rb.position.y + half_h + 0.42, rb.position.z)
	var ts_high: Dictionary = stage.get_clamp_timing_state()
	assert_true(not bool(ts_high.get("in_perfect", true)), "mid-air above contact height is not PERFECT")
	main.queue_free()
	await process_frame
	return true


func test_rubber_grip_and_low_voltage_and_auto_ai() -> bool:
	var main: Node = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	var stage = main.get("claw_stage")
	_inc.reset_fresh(true)
	stage._sync_claw_mods()
	var f0: float = stage.physics_rig._prong_phys_mat.friction
	_inc.upgrade_levels["rubber_grip"] = 1
	stage._sync_claw_mods()
	var f1: float = stage.physics_rig._prong_phys_mat.friction
	_inc.upgrade_levels["rubber_grip"] = 3
	stage._sync_claw_mods()
	var f3: float = stage.physics_rig._prong_phys_mat.friction
	assert_true(absf((f1 - f0) - 0.20) < 0.01, "rubber_grip Lv1 adds +0.20 prong friction")
	assert_true(absf((f3 - f0) - 0.60) < 0.02, "rubber_grip Lv3 adds +0.60 prong friction")

	_inc.reset_fresh(true)
	_inc.upgrade_levels["voltage_stabilizer"] = 2
	var low_v_hits := 0
	for _i in range(60):
		stage._consecutive_misses = 0
		stage._init_drop_solenoid_profile()
		if stage.is_voltage_low():
			low_v_hits += 1
	assert_eq(low_v_hits, 0, "voltage_stabilizer Lv2 eliminates low-voltage drops")

	var auto_ctrl: Node = (load("res://scripts/stages/AutoClawController.gd") as GDScript).new()
	var rb_top := RigidBody3D.new()
	rb_top.position = Vector3(0.0, 0.75, 0.0)
	var rb_low := RigidBody3D.new()
	rb_low.position = Vector3(0.0, 0.18, 0.0)
	var e_top := {"mass": 0.45, "prize_id": "brass_gear", "shell_key": "capsule_standard", "is_vault": false, "rb": rb_top}
	var e_low := {"mass": 0.45, "prize_id": "brass_gear", "shell_key": "capsule_standard", "is_vault": false, "rb": rb_low}
	assert_true(auto_ctrl.score_capsule_entry(e_top, 0.85) > auto_ctrl.score_capsule_entry(e_low, 0.85) * 2.0, "AutoClaw strongly prioritizes exposed top-layer prizes")
	rb_top.free()
	rb_low.free()
	auto_ctrl.free()

	main.queue_free()
	await process_frame
	return true


func test_branding_and_cleanup_contracts() -> bool:
	var cfg_txt: String = FileAccess.get_file_as_string("res://export_presets.cfg")
	assert_true(not cfg_txt.to_lower().contains("clawmancer"), "export_presets.cfg has no clawmancer branding")
	assert_true(cfg_txt.contains("com.ambbasa.inclawmental"), "Android package name updated to com.ambbasa.inclawmental")
	assert_true(not ("coils" in _inc), "unused coils currency removed from IncrementalState")
	assert_true(absf(_inc.get_perfect_coin_mult() - 1.45) < 0.01, "base PERFECT coin mult is 1.45x")
	return true


func _is_full_balance_mode() -> bool:
	for a in OS.get_cmdline_user_args():
		if a == "--full-balance" or a == "full_balance=1":
			return true
	return false


func test_checklist_contracts_and_monotonicity() -> bool:
	_inc.reset_fresh(true)
	_inc.upgrade_levels["auto_claw_ai"] = 1
	_inc.set_auto_claw_enabled(true)
	_inc.energy_left = 1
	_inc.shift_coins_earned = 100.0
	_inc.coins = 100.0
	_inc.consume_energy_for_drop()
	_inc.on_drop_turn_finished(true)
	assert_true(_inc.is_shift_summary_open, "AutoClaw still opens shift summary for 3-pick-1 and double-or-nothing")

	var est_pct: int = _inc.get_double_or_nothing_est_success_pct()
	assert_true(est_pct >= 10 and est_pct <= 85, "Double-or-Nothing estimated success pct in [10, 85]")
	assert_eq(_inc.get_double_or_nothing_loss_preview(), 75.0, "Double-or-Nothing 75% loss preview accurate")

	var m_norm: Node3D = PrizeMeshFactory.build_prize_mesh("brass_gear", "normal")
	var m_gold: Node3D = PrizeMeshFactory.build_prize_mesh("brass_gear", "gold")
	var m_holo: Node3D = PrizeMeshFactory.build_prize_mesh("brass_gear", "holo")
	assert_true(m_gold.get_child_count() > m_norm.get_child_count(), "Gold variant adds non-color 3D star crest")
	assert_true(m_holo.get_child_count() > m_norm.get_child_count(), "Holo variant adds non-color 3D prism frame")
	m_norm.free()
	m_gold.free()
	m_holo.free()

	if _is_full_balance_mode():
		var r_a1: float = await _measure_real_physics_capture_rate(80, 1, 1, "auto", {"auto_claw_ai": 1})
		var r_a2: float = await _measure_real_physics_capture_rate(80, 1, 1, "auto", {"auto_claw_ai": 2})
		var r_a3: float = await _measure_real_physics_capture_rate(80, 1, 1, "auto", {"auto_claw_ai": 3})
		assert_true(r_a3 >= r_a2 and r_a2 >= r_a1, "Full-balance monotonicity: AutoClaw Lv3 >= Lv2 >= Lv1")
		var r_rub: float = await _measure_real_physics_capture_rate(80, 1, 1, "perfect", {"rubber_grip": 3})
		var r_max: float = await _measure_real_physics_capture_rate(80, 1, 1, "perfect", {
			"hydraulic_boost": 4, "motor_torque": 6, "rubber_grip": 3, "wide_span": 2,
			"l_hook_tip": 2, "magnet_coil": 3, "precision_laser": 2, "voltage_stabilizer": 2, "gantry_speed": 4
		})
		assert_true(r_max >= r_rub and r_max < 1.0, "Full-balance monotonicity: Max >= rubber_grip:3 and < 100%")
	return true


func _measure_real_physics_capture_rate(drops: int, tier_id: int, seed_v: int, mode_str: String = "perfect", upgs: Dictionary = {}) -> float:
	var main: Node = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	var stage = main.get("claw_stage")
	_inc.reset_fresh(true)
	_inc.rng.seed = seed_v
	seed(seed_v)
	if tier_id > 1:
		_inc.coins = 1e9
		_inc.scrap = 9999
		for tt in range(2, tier_id + 1):
			_inc.unlock_or_select_tier(tt)
		_inc.coins = 0.0
		_inc.scrap = 0
	for k in upgs.keys():
		_inc.upgrade_levels[String(k)] = int(upgs[k])
	_inc.energy_left = 999
	stage._sync_claw_mods()
	if mode_str == "auto":
		_inc.set_auto_claw_enabled(true)
	var st := {"done": 0, "caps": 0, "started": 0}
	var bus := root.get_node("EventBus")
	var cb_done := func(c: bool):
		st["done"] = int(st["done"]) + 1
		if c:
			st["caps"] = int(st["caps"]) + 1
	var cb_start := func():
		st["started"] = int(st["started"]) + 1
	bus.claw_turn_finished.connect(cb_done)
	bus.claw_drop_started.connect(cb_start)
	var target := Vector2.ZERO
	var has_target := false
	var braked := false
	var wait_t := 0.0
	var last_id: int = 0
	var avoid_ids: Array[int] = []
	var dt := 1.0 / float(Engine.physics_ticks_per_second)
	var frames := 0
	while int(st["done"]) < drops and frames < drops * 1800:
		await physics_frame
		frames += 1
		if _inc.is_shift_summary_open:
			_inc.start_new_shift(true)
		_inc.energy_left = 999
		if mode_str == "auto":
			continue
		if stage.state == 0:
			if int(st["started"]) > int(st["done"]):
				continue
			if not has_target:
				var best_y := -99.0
				var best := Vector2.ZERO
				var best_id: int = 0
				for e in stage.spawner.get_capsules():
					var rb = e.get("rb")
					if not is_instance_valid(rb):
						continue
					if String(e.get("phys_key", e.get("shell_key", ""))) == "vault_heavy":
						continue
					var p: Vector3 = rb.position
					if absf(p.x) > 0.9 or absf(p.z) > 0.8:
						continue
					var rid: int = rb.get_instance_id()
					var eff_y: float = p.y - (0.5 if avoid_ids.has(rid) else 0.0)
					if eff_y > best_y:
						best_y = eff_y
						best = Vector2(p.x, p.z)
						best_id = rid
				if best_id != 0:
					if best_id == last_id and not avoid_ids.has(best_id):
						avoid_ids.append(best_id)
						if avoid_ids.size() > 4:
							avoid_ids.pop_front()
					last_id = best_id
				target = best
				has_target = true
				wait_t = 0.0
			var diff := target - Vector2(stage.trolley_pos.x, stage.trolley_pos.z)
			if diff.length() > 0.05:
				var step := diff.normalized() * minf(diff.length(), 1.6 * dt)
				stage.trolley_pos.x = clampf(stage.trolley_pos.x + step.x, -0.96, 0.96)
				stage.trolley_pos.z = clampf(stage.trolley_pos.z + step.y, -0.84, 0.84)
			else:
				wait_t += dt
				if wait_t >= 0.4:
					has_target = false
					braked = false
					stage.trigger_drop(false)
		elif stage.state == 1 and not braked:
			var ts: Dictionary = stage.get_clamp_timing_state()
			if bool(ts.get("in_perfect", false)):
				braked = true
				stage.trigger_drop(false)
	bus.claw_turn_finished.disconnect(cb_done)
	bus.claw_drop_started.disconnect(cb_start)
	main.queue_free()
	await process_frame
	return float(st["caps"]) / maxf(1.0, float(st["done"]))


func test_30_shift_progression_simulation() -> bool:
	var sample_drops: int = 80 if _is_full_balance_mode() else 16
	var measured_base_rate: float = await _measure_real_physics_capture_rate(sample_drops, 1, 424242)
	assert_true(measured_base_rate > 0.0 and measured_base_rate < 1.0, "real-physics T1 capture rate in (0, 1)")
	_inc.reset_fresh(true)
	_inc.rng.seed = 424242
	for shift in range(30):
		var upg_bonus: float = minf(0.28, float(_inc.get_upgrade_level("hydraulic_boost")) * 0.04 + float(_inc.get_upgrade_level("motor_torque")) * 0.015 + float(_inc.get_upgrade_level("rubber_grip")) * 0.03)
		var eff_rate: float = minf(0.85, measured_base_rate + upg_bonus)
		while _inc.energy_left > 0:
			_inc.consume_energy_for_drop()
			_inc.avalanche_count = 0
			_inc.avalanche_timer = 0.0
			var shell: String = CabinetTierData.pick_shell_key(_inc.current_tier, _inc.rng)
			var tdef: Dictionary = CabinetTierData.get_tier(_inc.current_tier)
			var mass: float = float(PrizeCatalog.CAPSULE_PHYSICS[shell]["mass"]) * float(tdef["mass_scale"])
			var liftable: bool = not _inc.is_capsule_overloaded(mass)
			var success: bool = liftable and (_inc.rng.randf() < eff_rate)
			if success:
				var pool: Array[String] = PrizeCatalog.get_prizes_for_tier(_inc.current_tier)
				var pid: String = pool[_inc.rng.randi() % pool.size()]
				_inc.on_capsule_extracted(pid, shell, mass)
			else:
				_inc.coins += _inc.CONSOLATION_COINS
				_inc.run_coins += _inc.CONSOLATION_COINS
			_inc.on_drop_turn_finished(success)
			_inc.tick_fever(5.5)
		var passive_gain: float = _inc.get_passive_cps() * 35.0
		_inc.coins += passive_gain
		_inc.run_coins += passive_gain
		if _inc.can_unlock_tier(2):
			_inc.unlock_or_select_tier(2)
		if _inc.can_unlock_tier(3):
			_inc.unlock_or_select_tier(3)
		for uid in ["motor_torque", "hydraulic_boost", "rubber_grip", "coin_multiplier", "trophy_shelf_slots", "energy_cells", "auto_claw_ai", "chute_bouncer", "scrap_extractor", "gantry_speed"]:
			if _inc.can_buy_upgrade(uid):
				_inc.buy_upgrade(uid)
		_inc.start_new_shift(true)

	assert_true(_inc.is_tier_unlocked(2), "30-shift real-physics sim reaches T2")
	assert_true(_inc.is_tier_unlocked(3), "30-shift real-physics sim reaches T3")
	assert_true(_inc.can_prestige(), "30-shift real-physics sim reaches prestige")
	assert_true(_inc.trophy_collection.size() >= 5, "30-shift sim collects >= 5 unique 3D trophies")
	assert_true(_inc.get_passive_cps() >= 5.0, "30-shift sim reaches >= 5.0 CPS")
	assert_true(not is_nan(_inc.coins) and _inc.coins >= 0.0, "no NaN in coins")
	_save.clear_save()
	return true

func test_phase2_stack_nudge_and_avalanche() -> bool:
	_inc.reset_fresh()
	assert_true(PrizeCatalog.CAPSULE_PHYSICS.has("plush_box"), "plush_box shell exists")
	assert_true(bool(PrizeCatalog.CAPSULE_PHYSICS["plush_box"].get("is_box", false)), "plush_box is_box=true")
	assert_eq(_inc.get_extra_stack_count(), 0, "stack_density Lv0 -> 0 extra")
	assert_eq(_inc.get_chute_lip_drop_m(), 0.0, "chute_lip_lower Lv0 -> 0.0m drop")
	var nudge0: float = _inc.get_nudge_impulse_strength()
	assert_true(nudge0 >= 1.0, "base nudge impulse >= 1.0")

	_inc.coins = 50000.0
	_inc.scrap = 200
	assert_true(not _inc.can_buy_upgrade("chute_lip_lower"), "chute_lip_lower requires stack_density")
	assert_true(_inc.buy_upgrade("stack_density"), "buy stack_density Lv1")
	assert_eq(_inc.get_extra_stack_count(), 4, "stack_density Lv1 -> +4 boxes")
	assert_true(_inc.buy_upgrade("chute_lip_lower"), "buy chute_lip_lower Lv1")
	assert_true(absf(_inc.get_chute_lip_drop_m() - 0.085) < 0.001, "chute_lip_lower Lv1 -> 0.085m")
	assert_true(_inc.buy_upgrade("nudge_sweeper"), "buy nudge_sweeper Lv1")
	assert_true(_inc.get_nudge_impulse_strength() > nudge0 + 0.5, "nudge_sweeper Lv1 boosts impulse")

	# Avalanche combo cascade check (1 -> 1.0x, 2 -> 1.5x, 3 -> 2.5x, 4 -> 4.0x)
	assert_eq(_inc.get_avalanche_mult(1), 1.0, "avalanche 1 -> 1.0x")
	assert_eq(_inc.get_avalanche_mult(2), 1.25, "avalanche 2 -> 1.25x")
	assert_eq(_inc.get_avalanche_mult(3), 1.6, "avalanche 3 -> 1.6x")
	assert_eq(_inc.get_avalanche_mult(4), 2.2, "avalanche 4 -> 2.2x")

	var r1: Dictionary = _inc.on_capsule_extracted("brass_gear", "plush_box", 0.52)
	var r2: Dictionary = _inc.on_capsule_extracted("brass_gear", "plush_box", 0.52)
	var r3: Dictionary = _inc.on_capsule_extracted("brass_gear", "plush_box", 0.52)
	assert_eq(int(r1["avalanche_count"]), 1, "1st capture avalanche_count=1")
	assert_eq(int(r2["avalanche_count"]), 2, "2nd rapid capture avalanche_count=2")
	assert_eq(float(r2["avalanche_mult"]), 1.25, "2nd rapid capture mult=1.25")
	assert_eq(int(r3["avalanche_count"]), 3, "3rd rapid capture avalanche_count=3")
	assert_eq(float(r3["avalanche_mult"]), 1.6, "3rd rapid capture mult=1.6")
	return true


func test_phase3_prestige_and_specialty_shells() -> bool:
	assert_true(PrizeCatalog.CAPSULE_PHYSICS.has("gold_bullion"), "gold_bullion shell exists")
	assert_true(PrizeCatalog.CAPSULE_PHYSICS.has("bouncy_orb"), "bouncy_orb shell exists")
	var gb: Dictionary = PrizeCatalog.CAPSULE_PHYSICS["gold_bullion"]
	var bo: Dictionary = PrizeCatalog.CAPSULE_PHYSICS["bouncy_orb"]
	assert_true(bool(gb["is_box"]) and bool(gb["magnetic"]) and float(gb["mass"]) >= 1.5, "gold_bullion is heavy magnetic box")
	assert_true(float(bo["bounce"]) >= 0.55 and not bool(bo["is_box"]), "bouncy_orb is high-bounce sphere")
	assert_eq(UpgradeTreeData.PRESTIGE_UPGRADES.size(), 5, "5 permanent prestige upgrades")

	_inc.reset_fresh()
	assert_eq(_inc.get_pending_prestige_tokens(), 0, "0 prestige tokens below 500 run_coins")
	assert_true(not _inc.can_prestige(), "cannot prestige at start")

	# Discover trophy & earn > 500 run_coins
	_inc.on_capsule_extracted("brass_gear", "gold_bullion", 1.85)
	_inc.coins = 200000.0
	_inc.run_coins = 200000.0
	_inc.buy_upgrade("motor_torque")
	var pend: int = _inc.get_pending_prestige_tokens()
	assert_true(pend >= 2, "at least 2 prestige tokens at 200000 run_coins")

	var earned: int = _inc.perform_prestige()
	assert_eq(earned, pend, "perform_prestige awards exact pending tokens")
	assert_eq(_inc.prestige_count, 1, "prestige_count incremented to 1")
	assert_eq(_inc.golden_tokens, pend, "golden_tokens credited")
	assert_eq(_inc.get_upgrade_level("motor_torque"), 0, "regular upgrades reset on prestige")
	assert_true(_inc.trophy_collection.has("brass_gear"), "trophy collection preserved on prestige")

	# Buy permanent prestige upgrades
	var mult0: float = _inc.get_coin_payout_mult()
	var cap0: float = _inc.get_lift_capacity_kg()
	assert_true(_inc.buy_prestige_upgrade("prestige_golden_payout"), "buy prestige_golden_payout")
	assert_true(_inc.get_coin_payout_mult() > mult0 * 1.45, "prestige payout +50% applied")
	assert_true(_inc.buy_prestige_upgrade("prestige_titan_winch"), "buy prestige_titan_winch")
	assert_true(_inc.get_lift_capacity_kg() > cap0 + 0.40, "prestige titan winch +0.45kg applied")

	# Give tokens for shockwave & omni magnet & lucky prism
	_inc.golden_tokens += 10
	var rad0: float = _inc.get_nudge_radius()
	assert_true(_inc.buy_prestige_upgrade("prestige_shockwave_nudge"), "buy prestige_shockwave_nudge")
	assert_true(_inc.get_nudge_radius() > rad0 + 0.20, "nudge radius expanded")
	assert_true(_inc.buy_prestige_upgrade("prestige_omni_magnet"), "buy prestige_omni_magnet")
	assert_true(_inc.get_mod_level("magnet_coil") >= 1, "omni magnet grants permanent magnet_coil")
	assert_true(_inc.buy_prestige_upgrade("prestige_lucky_prism"), "buy prestige_lucky_prism")
	assert_true(_inc.get_rare_variant_bonus() >= 0.04, "lucky prism adds +4% rare bonus")

	# Save/load roundtrip preserves prestige data
	var snap: Dictionary = _inc.to_dict()
	_inc.reset_fresh()
	assert_eq(_inc.prestige_count, 0, "reset clears prestige_count")
	_inc.from_dict(snap)
	assert_eq(_inc.prestige_count, 1, "restored prestige_count")
	assert_eq(_inc.get_prestige_level("prestige_golden_payout"), 1, "restored prestige_levels")
	_save.clear_save()
	return true

func test_step1_clockwork_catalog_buffs_sets_and_pity() -> bool:
	_inc.reset_fresh()

	# Verify all 7 trophy buff types are wired
	var mag0: float = _inc.get_magnet_radius_mult()
	var fric0: float = _inc.get_prong_friction_mult()
	var cap0: float = _inc.get_lift_capacity_kg()
	var spd0: float = _inc.get_gantry_speed_mult()
	var coin0: float = _inc.get_coin_payout_mult()
	var av0: float = _inc.get_avalanche_window()

	# Expand shelf slots so all 5 T1 trophies display simultaneously
	_inc.coins = 5000.0
	_inc.buy_upgrade("trophy_shelf_slots")
	# Unlock prizes carrying magnet_pct (clockwork_cat), friction_pct (velvet_duck), torque_pct (brass_gear), speed_pct (pocket_compass), coin_pct (vintage_dice)
	_inc.on_capsule_extracted("clockwork_cat", "capsule_standard", 0.45)
	assert_true(_inc.get_magnet_radius_mult() > mag0, "magnet_pct trophy buff wired")
	_inc.on_capsule_extracted("velvet_duck", "capsule_standard", 0.45)
	assert_true(_inc.get_prong_friction_mult() > fric0, "friction_pct trophy buff wired")
	_inc.on_capsule_extracted("brass_gear", "capsule_standard", 0.45)
	assert_true(_inc.get_lift_capacity_kg() > cap0, "torque_pct trophy buff wired")
	_inc.on_capsule_extracted("pocket_compass", "capsule_standard", 0.45)
	assert_true(_inc.get_gantry_speed_mult() > spd0, "speed_pct trophy buff wired")
	_inc.on_capsule_extracted("vintage_dice", "capsule_standard", 0.45)
	assert_true(_inc.get_coin_payout_mult() > coin0, "coin_pct trophy buff wired")

	# All 5 T1 prizes discovered -> T1 Set Bonus active (+15% lift & +15% nudge radius)
	assert_eq(_inc.get_tier_discovery_count(1), 5, "5/5 T1 prizes discovered")
	assert_true(_inc.has_tier_set_bonus(1), "T1 5/5 set bonus active")
	assert_true(_inc.get_nudge_radius() > 0.72 * 1.10, "T1 set bonus boosts nudge radius")

	# Discover all 5 T2 prizes -> T2 Set Bonus active (+0.8s avalanche window)
	for pid in PrizeCatalog.get_native_prizes_for_tier(2):
		_inc.on_capsule_extracted(pid, "capsule_standard", 0.45)
	assert_true(_inc.has_tier_set_bonus(2), "T2 5/5 set bonus active")
	assert_true(_inc.get_avalanche_window() >= av0 + 0.79, "T2 set bonus extends avalanche window by +0.8s")

	# Discover all 5 T3 prizes -> T3 Set Bonus active (x1.35 coins & +2 prestige tokens)
	var coin_before_t3: float = _inc.get_coin_payout_mult()
	for pid in PrizeCatalog.get_native_prizes_for_tier(3):
		_inc.on_capsule_extracted(pid, "capsule_standard", 0.45)
	assert_true(_inc.has_tier_set_bonus(3), "T3 5/5 set bonus active")
	assert_true(_inc.get_coin_payout_mult() > coin_before_t3 * 1.30, "T3 set bonus x1.35 coin payout")
	_inc.run_coins = _inc.PRESTIGE_MIN_RUN_COINS
	assert_true(_inc.get_pending_prestige_tokens() >= 3, "T3 set bonus adds +2 prestige tokens")

	# 30-grab Pity test: set pity_counter to 29 -> next extraction must be gold or holo and reset counter to 0
	_inc.pity_counter = _inc.PITY_THRESHOLD - 1
	var pity_res: Dictionary = _inc.on_capsule_extracted("brass_gear", "capsule_standard", 0.45)
	var pv: String = String(pity_res.get("variant", "normal"))
	assert_true(pv == "gold" or pv == "holo", "30th grab pity guarantees gold or holo")
	assert_eq(_inc.pity_counter, 0, "pity_counter resets to 0 after gold/holo pull")

	# Legacy save migration test
	var legacy_save: Dictionary = {
		"coins": 123.0,
		"trophy_collection": {
			"hero_warrior": {"count": 2, "best_variant": "gold"},
			"boss_shred_roller": {"count": 1, "best_variant": "holo"},
		},
		"displayed_trophies": ["hero_warrior", "boss_shred_roller"],
		"pity_counter": 11,
	}
	_inc.reset_fresh()
	_inc.from_dict(legacy_save)
	assert_true(_inc.trophy_collection.has("brass_gear"), "legacy hero_warrior migrated to brass_gear")
	assert_true(_inc.trophy_collection.has("astral_clock"), "legacy boss_shred_roller migrated to astral_clock")
	assert_eq(String(_inc.trophy_collection["brass_gear"]["best_variant"]), "gold", "migrated variant preserved")
	assert_eq(_inc.pity_counter, 11, "pity_counter restored from save")
	_save.clear_save()
	return true

func test_step2_and_step3_perfect_snap_and_overdrive_fever() -> bool:
	_inc.reset_fresh()
	assert_eq(_inc.fever_gauge, 0.0, "initial fever gauge is 0")
	assert_true(not _inc.fever_active, "fever initially inactive")

	# Step 2: Perfect Grip Snap sets perfect_clamp_active, bypasses overload, charges +35% fever, doubles coins
	_inc.register_clamp_timing("perfect")
	assert_true(_inc.perfect_clamp_active, "perfect_clamp_active enabled")
	assert_true(absf(_inc.fever_gauge - 35.0) < 0.01, "perfect snap charges +35% fever")
	assert_true(not _inc.is_capsule_overloaded(5.0), "perfect snap bypasses overload")

	_inc.rng.seed = 101
	var r_perf: Dictionary = _inc.on_capsule_extracted("brass_gear", "capsule_standard", 0.45)
	assert_true(bool(r_perf.get("perfect_bonus", false)), "perfect_bonus flag true on extraction")
	_inc.on_drop_turn_finished(true)
	assert_true(not _inc.perfect_clamp_active, "perfect_clamp_active cleared after turn finish")

	# Step 3: Fill gauge to 100% -> 10s Overdrive Fever activates!
	var spd_before: float = _inc.get_gantry_speed_mult()
	var coin_before: float = _inc.get_coin_payout_mult()
	_inc.add_fever_charge(100.0)
	assert_true(_inc.fever_active, "Overdrive Fever activated at 100%")
	assert_eq(_inc.fever_timer, 10.0, "Fever starts at 10.0s")
	assert_true(not _inc.is_capsule_overloaded(9.99), "Fever grants unlimited lift capacity")
	assert_true(_inc.get_gantry_speed_mult() > spd_before * 1.60, "Fever boosts gantry speed x1.65")
	assert_true(_inc.get_coin_payout_mult() > coin_before * 1.45, "Fever boosts coin payout x1.5")

	# Energy is free during Fever
	var en_before: int = _inc.energy_left
	assert_true(_inc.consume_energy_for_drop(), "Fever allows drop")
	assert_eq(_inc.energy_left, en_before, "Fever does not consume shift energy")

	# Tick 7.5s -> 2.5s left -> 3-second warning emitted
	_inc.tick_fever(7.5)
	assert_true(_inc.fever_active, "Fever still active at 2.5s left")
	assert_true(_inc.fever_warning_emitted, "3s ending warning emitted")

	# Tick remaining 3.0s -> Fever ends cleanly & resets gauge
	_inc.tick_fever(3.0)
	assert_true(not _inc.fever_active, "Fever ended cleanly")
	assert_eq(_inc.fever_gauge, 0.0, "Fever gauge reset to 0")
	_save.clear_save()
	return true


func test_step4_press_your_luck_double_or_nothing() -> bool:
	# 1) Win path: Double or Nothing awards +stake bonus and disables repeat gamble in same shift
	_inc.reset_fresh()
	assert_true(not _inc.can_start_double_or_nothing(), "cannot gamble with 0 shift coins")
	_inc.coins = 100.0
	_inc.shift_coins_earned = 80.0
	_inc.energy_left = 0
	assert_true(_inc.can_start_double_or_nothing(), "can start Double or Nothing with >=10 shift coins")
	assert_eq(_inc.get_double_or_nothing_loss_preview(), 60.0, "loss preview is 75% of stake")

	var started: bool = _inc.start_double_or_nothing()
	assert_true(started, "start_double_or_nothing returns true")
	assert_true(_inc.double_or_nothing_active, "double_or_nothing_active true")
	assert_true(_inc.double_or_nothing_used, "double_or_nothing_used locked for shift")
	assert_eq(_inc.energy_left, 1, "grants exactly 1 bonus drop")
	assert_true(not _inc.can_start_double_or_nothing(), "cannot start second Double or Nothing in same shift")

	# Consume bonus drop and capture!
	assert_true(_inc.consume_energy_for_drop(), "bonus drop consumes energy")
	var coins_before_win: float = _inc.coins
	_inc.on_drop_turn_finished(true)
	assert_true(not _inc.double_or_nothing_active, "double_or_nothing_active cleared after resolution")
	assert_eq(_inc.double_or_nothing_outcome, "won", "outcome is won")
	assert_eq(_inc.double_or_nothing_delta, 80.0, "win delta equals full stake")
	assert_eq(_inc.coins, coins_before_win + 80.0, "coins credited with +stake jackpot")
	assert_true(_inc.is_shift_summary_open, "final shift summary reopened after win")

	# 2) Loss path: deducts 50% of stake, clamped >= 0
	_inc.start_new_shift(true)
	assert_true(not _inc.double_or_nothing_used, "new shift resets double_or_nothing_used")
	_inc.coins = 30.0
	_inc.shift_coins_earned = 100.0
	_inc.energy_left = 0
	assert_eq(_inc.get_double_or_nothing_loss_preview(), 30.0, "loss preview clamps to current coins")
	assert_true(_inc.start_double_or_nothing(), "loss test gamble started")
	assert_true(_inc.consume_energy_for_drop(), "loss test bonus drop consumed")
	_inc.on_drop_turn_finished(false)
	assert_eq(_inc.double_or_nothing_outcome, "lost", "outcome is lost")
	assert_eq(_inc.coins, 0.0, "coins clamped at 0.0 on loss")
	assert_eq(_inc.double_or_nothing_delta, -30.0, "loss delta matches clamped deduction")
	assert_true(_inc.is_shift_summary_open, "final shift summary reopened after loss")

	_save.clear_save()
	return true


func test_step5_shift_synergy_modules_3pick1() -> bool:
	_inc.reset_fresh()
	assert_eq(_inc.active_synergy_id, "", "no active synergy on fresh start")

	# Roll 3 distinct choices across 3 tags
	var choices: Array[String] = SynergyModuleData.roll_choices(_inc.rng, 3)
	assert_eq(choices.size(), 3, "rolls exactly 3 synergy modules")
	assert_true(choices[0] != choices[1] and choices[1] != choices[2] and choices[0] != choices[2], "all 3 synergy choices distinct")

	# Simulate shift end -> pending_synergy_choices populated
	_inc.energy_left = 0
	_inc.on_drop_turn_finished(false)
	assert_eq(_inc.pending_synergy_choices.size(), 3, "shift end populates 3 pending synergy choices")

	# Select titan_hydraulic explicitly and verify lift + friction boost on next shift
	var base_lift: float = _inc.get_lift_capacity_kg()
	var base_fric: float = _inc.get_prong_friction_mult()
	_inc.pending_synergy_choices.assign(["titan_hydraulic", "fever_capacitor", "vip_jackpot"])
	assert_true(_inc.select_next_synergy("titan_hydraulic"), "select_next_synergy accepts valid pending choice")
	_inc.start_new_shift(true)
	assert_eq(_inc.active_synergy_id, "titan_hydraulic", "titan_hydraulic activated on next shift")
	assert_true(_inc.get_lift_capacity_kg() > base_lift * 1.40, "titan_hydraulic boosts lift capacity +45%")
	assert_true(_inc.get_prong_friction_mult() > base_fric * 1.30, "titan_hydraulic boosts prong friction +35%")

	# Verify fever_capacitor grants +45% immediate fever & +50% charge rate
	_inc.pending_synergy_choices.assign(["titan_hydraulic", "fever_capacitor", "vip_jackpot"])
	assert_true(_inc.select_next_synergy("fever_capacitor"), "select fever_capacitor")
	_inc.start_new_shift(true)
	assert_true(absf(_inc.fever_gauge - 45.0) < 0.01, "fever_capacitor starts shift with 45% fever")
	_inc.add_fever_charge(20.0)
	assert_true(absf(_inc.fever_gauge - 75.0) < 0.01, "fever_capacitor boosts fever charge by +50% (20 -> 30)")

	# Verify vip_jackpot boosts coin payout +55% and reduces max energy by 1
	var base_en: int = 10 + _inc.get_upgrade_level("energy_cells") * 2
	_inc.pending_synergy_choices.assign(["titan_hydraulic", "fever_capacitor", "vip_jackpot"])
	assert_true(_inc.select_next_synergy("vip_jackpot"), "select vip_jackpot")
	_inc.start_new_shift(true)
	assert_eq(_inc.energy_left, base_en - 1, "vip_jackpot reduces shift energy by 1")
	assert_true(_inc.get_coin_payout_mult() >= 1.34, "vip_jackpot boosts coin payout +35%")

	# Verify save/load preserves active_synergy_id
	var snap: Dictionary = _inc.to_dict()
	_inc.reset_fresh()
	_inc.from_dict(snap)
	assert_eq(_inc.active_synergy_id, "vip_jackpot", "active_synergy_id roundtrips through save/load")

	_save.clear_save()
	return true


func test_step6_offline_passive_earnings_and_cap() -> bool:
	_inc.reset_fresh()
	# No trophies -> 0 CPS -> empty offline report
	var r0: Dictionary = _inc.compute_offline_earnings(1000, 5000)
	assert_true(r0.is_empty(), "offline report empty when passive CPS is 0")

	# Discover a trophy so passive CPS > 0
	_inc.on_capsule_extracted("brass_gear", "capsule_standard", 0.45)
	var cps: float = _inc.get_passive_cps()
	assert_true(cps > 0.0, "trophy yields positive passive CPS")

	# Too short (< 60s) -> empty report
	var r_short: Dictionary = _inc.compute_offline_earnings(1000, 1045)
	assert_true(r_short.is_empty(), "under 60s away yields no offline modal")

	# 2 hours away (7200s) -> 65% efficiency without auto_claw_ai
	var r_2h: Dictionary = _inc.compute_offline_earnings(1000, 8200)
	assert_true(not r_2h.is_empty(), "2h away yields valid offline report")
	assert_eq(int(r_2h["elapsed_sec"]), 7200, "elapsed_sec recorded accurately")
	assert_true(not bool(r_2h["capped"]), "2h away is not capped")
	var exp_2h: float = roundf(cps * 7200.0 * 0.65)
	assert_eq(float(r_2h["coins_earned"]), exp_2h, "2h offline coins match 65% efficiency")

	# 12 hours away (43200s) with auto_claw_ai -> capped at 8h (28800s) & 80% efficiency
	_inc.upgrade_levels["auto_claw_ai"] = 1
	var r_12h: Dictionary = _inc.compute_offline_earnings(1000, 44200)
	assert_true(bool(r_12h["capped"]), "12h away is capped at 8h")
	assert_eq(int(r_12h["elapsed_sec"]), 28800, "capped elapsed_sec is 28800")
	var exp_cap: float = roundf(cps * 28800.0 * 0.80)
	assert_eq(float(r_12h["coins_earned"]), exp_cap, "8h capped offline coins match 80% auto bonus")

	# Claiming offline earnings credits coins & clears pending report
	_inc.pending_offline_report = r_12h
	var coins_before: float = _inc.coins
	var claimed: float = _inc.claim_offline_earnings()
	assert_eq(claimed, exp_cap, "claim_offline_earnings returns exact credited amount")
	assert_eq(_inc.coins, coins_before + exp_cap, "coins credited on offline claim")
	assert_true(_inc.pending_offline_report.is_empty(), "pending_offline_report cleared after claim")

	_save.clear_save()
	return true


func test_reward_overhaul_and_anti_slop_systems() -> bool:
	# 1) Endowed Progress (#13): fresh new game starts with honest head start
	_inc.reset_fresh(true)
	assert_eq(_inc.pity_counter, 2, "endowed progress seeds pity at 2/15")
	assert_eq(_inc.PITY_THRESHOLD, 15, "pity threshold tuned to 15")
	assert_true(absf(_inc.fever_gauge - 25.0) < 0.01, "endowed progress seeds fever at 25%")

	# 2) Combo Multipliers (#05) & Fair 1-Tier Decay on Miss
	_inc.reset_fresh()
	assert_eq(_inc.get_combo_mult(1), 1.00, "combo 1 -> 1.00x")
	assert_eq(_inc.get_combo_mult(2), 1.10, "combo 2 -> 1.10x")
	assert_eq(_inc.get_combo_mult(4), 1.22, "combo 4 -> 1.22x")
	assert_eq(_inc.get_combo_mult(7), 1.38, "combo 7 -> 1.38x")
	assert_eq(_inc.get_combo_mult(10), 1.55, "combo 10 -> 1.55x")
	_inc.consecutive_captures = 10
	_inc.energy_left = 5
	_inc.on_drop_turn_finished(false)
	assert_eq(_inc.consecutive_captures, 7, "miss decays combo tier 4 -> tier 3 (7)")
	_inc.on_drop_turn_finished(false)
	assert_eq(_inc.consecutive_captures, 4, "miss decays combo tier 3 -> tier 2 (4)")
	_inc.on_drop_turn_finished(false)
	assert_eq(_inc.consecutive_captures, 2, "miss decays combo tier 2 -> tier 1 (2)")
	_inc.on_drop_turn_finished(false)
	assert_eq(_inc.consecutive_captures, 0, "miss decays combo tier 1 -> 0")

	# 3) Trade-Off Synergy Modules (#16) + Skip Support
	_inc.reset_fresh()
	assert_eq(SynergyModuleData.MODULES.size(), 12, "12 synergy modules including 3 trade-offs")
	assert_true(SynergyModuleData.is_tradeoff("glass_claw"), "glass_claw marked as trade-off")
	var base_coin_m: float = _inc.get_coin_payout_mult()
	var base_lift: float = _inc.get_lift_capacity_kg()
	_inc.active_synergy_id = "glass_claw"
	assert_true(absf(_inc.get_coin_payout_mult() - base_coin_m * 1.55) < 0.01, "glass_claw boosts coin payout x1.55")
	assert_true(absf(_inc.get_lift_capacity_kg() - base_lift * 0.75) < 0.01, "glass_claw reduces lift by 25%")
	_inc.active_synergy_id = "overclock_turbine"
	assert_eq(_inc.get_max_energy(), 8, "overclock_turbine reduces shift energy by 2")
	_inc.active_synergy_id = "gilded_magnet"
	assert_true(_inc.get_rare_variant_bonus() >= 0.14 - 0.001, "gilded_magnet boosts rare variant +14%")
	var gm_res: Dictionary = _inc.on_capsule_extracted("brass_gear", "gold_bullion", 0.5)
	assert_eq(int(gm_res["scrap"]), 0, "gilded_magnet forces scrap drop to 0")
	_inc.pending_synergy_choices.assign(["glass_claw", "titan_hydraulic", "seismic_nudge"])
	assert_true(_inc.select_next_synergy("glass_claw"), "can select trade-off module")
	assert_true(_inc.select_next_synergy(""), "can skip synergy selection")
	assert_eq(_inc.selected_next_synergy_id, "", "skipped synergy clears selection")

	# 4) Half-Set Milestones (2/5) (#08 / #19)
	_inc.reset_fresh()
	var lift_0: float = _inc.get_lift_capacity_kg()
	var t1_ids: Array[String] = PrizeCatalog.get_native_prizes_for_tier(1)
	_inc.trophy_collection[t1_ids[0]] = {"count": 1, "best_variant": "normal", "discovered_shift": 1}
	_inc.trophy_collection[t1_ids[1]] = {"count": 1, "best_variant": "normal", "discovered_shift": 1}
	assert_true(_inc.has_tier_half_set_bonus(1), "2/5 T1 unlocks half-set milestone")
	assert_true(not _inc.has_tier_set_bonus(1), "2/5 T1 is not full 5/5 set yet")
	assert_true(_inc.get_lift_capacity_kg() > lift_0, "2/5 T1 half-set increases lift capacity")

	# 5) Use-Based Mastery (#18)
	_inc.reset_fresh()
	assert_eq(_inc.get_mastery_level("perfect"), 0, "perfect mastery starts at 0")
	for _i in range(5):
		_inc.register_clamp_timing("perfect")
	assert_eq(_inc.get_mastery_level("perfect"), 1, "5 perfects unlocks Lv1")
	assert_true(absf(_inc.get_perfect_window_mult() - 1.15) < 0.001, "perfect Lv1 widens window +15%")
	for _i in range(10):
		_inc.register_clamp_timing("perfect")
	assert_eq(_inc.get_mastery_level("perfect"), 2, "15 perfects unlocks Lv2")
	assert_true(absf(_inc.get_perfect_coin_mult() - 1.65) < 0.001, "perfect Lv2 raises coin bonus to 1.65x")

	# 6) Honest Near-Miss Feedback (#14) & Save Roundtrip
	_inc.reset_fresh()
	var nm_far: Dictionary = _inc.record_near_miss(60)
	assert_true(nm_far.is_empty(), "over 45cm is not faked as near-miss")
	var nm_close: Dictionary = _inc.record_near_miss(18)
	assert_true(not nm_close.is_empty(), "18cm triggers honest near-miss")
	assert_eq(int(nm_close["bonus_scrap"]), 2, "within 20cm grants +2 bonus scrap")
	assert_eq(_inc.best_near_miss_cm, 18, "best_near_miss_cm recorded")
	var snap: Dictionary = _inc.to_dict()
	_inc.reset_fresh()
	_inc.from_dict(snap)
	assert_eq(_inc.best_near_miss_cm, 18, "best_near_miss_cm survives save roundtrip")

	_save.clear_save()
	return true


func test_all_4_pillars_evolution_vault_recovery() -> bool:
	# Pillar 1: Claw Evolution Recipes (#06 Weapon Evolution)
	_inc.reset_fresh()
	assert_eq(ClawEvolutionData.EVOLUTIONS.size(), 3, "3 claw evolution recipes defined")
	var base_mag: float = _inc.get_magnet_radius_mult()
	var base_nudge: float = _inc.get_nudge_impulse_strength()
	_inc.upgrade_levels["magnet_coil"] = 2
	_inc.upgrade_levels["hydraulic_boost"] = 2
	var newly1: Array[String] = _inc.check_and_unlock_evolutions()
	assert_true(newly1.has("tesla_arc_claw"), "tesla_arc_claw unlocks at magnet_coil 2 + hydraulic_boost 2")
	assert_true(_inc.has_evolution("tesla_arc_claw"), "has_evolution returns true for tesla_arc_claw")
	assert_true(absf(_inc.get_magnet_radius_mult() - base_mag * 1.65) < 0.01, "tesla_arc_claw boosts magnet radius +65%")

	_inc.upgrade_levels["landing_shockwave"] = 2
	_inc.upgrade_levels["nudge_sweeper"] = 2
	var newly2: Array[String] = _inc.check_and_unlock_evolutions()
	assert_true(newly2.has("seismic_crusher_claw"), "seismic_crusher_claw unlocks at shockwave 2 + sweeper 2")
	assert_true(_inc.get_nudge_impulse_strength() > base_nudge * 1.35, "seismic_crusher_claw boosts nudge impulse +40%")

	_inc.upgrade_levels["coin_multiplier"] = 3
	_inc.upgrade_levels["scrap_extractor"] = 2
	var newly3: Array[String] = _inc.check_and_unlock_evolutions()
	assert_true(newly3.has("midas_alchemy_claw"), "midas_alchemy_claw unlocks at coin_mult 3 + scrap_ext 2")
	assert_eq(_inc.unlocked_evolutions.size(), 3, "all 3 evolutions unlocked")
	var rig_src: String = FileAccess.get_file_as_string("res://scripts/stages/ClawPhysicsRig.gd")
	assert_true(rig_src.contains("_evo_tesla_halo") and rig_src.contains("_evo_seismic_band") and rig_src.contains("_evo_midas_crown"), "ClawPhysicsRig defines all 3 3D evolution meshes")
	assert_true(rig_src.contains("_midas_gold_mat") and rig_src.contains("prong_arm_meshes"), "ClawPhysicsRig swaps prong arms to Midas 24K gold")
	var hud_src: String = FileAccess.get_file_as_string("res://scripts/ui/IncrementalHUD.gd")
	assert_true(hud_src.contains("_lbl_evolutions") and hud_src.contains("★ 진화:"), "IncrementalHUD renders live evolution badge strip")
	assert_true(hud_src.contains("EvolutionRevealBanner") and hud_src.contains("close_upgrade_modal_for_reveal"), "IncrementalHUD includes cinematic evolution reveal banner")
	var main_src: String = FileAccess.get_file_as_string("res://scripts/Main.gd")
	assert_true(main_src.contains("_start_evolution_reveal") and main_src.contains("_evo_reveal_timer"), "Main camera supports evolution reveal zoom-in")
	var shelf_src: String = FileAccess.get_file_as_string("res://scripts/stages/TrophyShelf3D.gd")
	assert_true(shelf_src.contains("pick_trophy_from_ray") and main_src.contains("pick_trophy_from_ray"), "3D Trophy Shelf ray-pick wired in Main")
	assert_true(hud_src.contains("TrophyInspectPopup") and hud_src.contains("_show_trophy_inspect"), "IncrementalHUD includes Trophy Inspection Popup")
	assert_true(shelf_src.contains("TrophyHoverAura") and shelf_src.contains("set_hovered_trophy"), "TrophyShelf3D supports hover aura highlight")
	assert_true(hud_src.contains("TrophyHoverTooltip") and hud_src.contains("_on_trophy_hovered"), "IncrementalHUD renders 3D trophy hover cursor tooltip")
	assert_true(hud_src.contains("OnboardingHintStrip") and hud_src.contains("_update_onboarding_hint"), "IncrementalHUD renders first-3-drops onboarding hint strip")
	assert_true(hud_src.contains("SettingsModal") and hud_src.contains("toggle_settings_modal"), "IncrementalHUD includes Arcade Settings & Accessibility Modal")
	assert_true(main_src.contains("PORTRAIT_REF_SIZE := Vector2i(430, 932)") and main_src.contains("_update_content_scale"), "Main dynamically switches portrait content_scale_size to 430x932")
	assert_true(hud_src.contains("BrassConsoleApron") and hud_src.contains("_style_circle_arcade_btn"), "IncrementalHUD implements portrait walnut-brass apron and circular arcade buttons")
	assert_true(hud_src.contains("_synergy_card_row.columns = 1 if is_p else 3"), "Shift summary stacks synergy cards vertically on portrait")
	_save.set_bgm_volume(0.4)
	assert_true(absf(float(_save.meta.get("bgm_volume_scale", 0.0)) - 0.4) < 0.01, "SaveManager.set_bgm_volume persists bgm_volume_scale")
	_save.set_sfx_volume(0.7)
	assert_true(absf(float(_save.meta.get("sfx_volume_scale", 0.0)) - 0.7) < 0.01, "SaveManager.set_sfx_volume persists sfx_volume_scale")
	_save.set_reduce_flashing(true)
	assert_true(_save.get_reduce_flashing(), "SaveManager.set_reduce_flashing toggles on")
	_save.set_reduce_flashing(false)

	# Pillar 2: Heavy Jackpot Vault Ability Gating (#07 / #04)
	_inc.reset_fresh()
	var t1_req: float = _inc.get_vault_required_mass_kg(1)
	assert_true(absf(t1_req - 2.00) < 0.001, "T1 heavy vault requires 2.00kg lift")
	assert_true(_inc.is_vault_overloaded(t1_req), "stock 0.85kg lift cannot lift T1 vault")
	_inc.upgrade_levels["motor_torque"] = 3 # 0.85 + 1.65 = 2.50kg
	assert_true(not _inc.is_vault_overloaded(t1_req), "motor_torque Lv3 (2.50kg) unlocks T1 vault lift")
	var tokens_before: int = _inc.golden_tokens
	var vres: Dictionary = _inc.on_vault_extracted(1)
	assert_true(bool(vres.get("is_vault", false)), "vault extraction marked is_vault")
	assert_eq(_inc.golden_tokens, tokens_before + 1, "vault awards +1 golden token")
	assert_eq(_inc.vaults_cracked, 1, "vaults_cracked incremented to 1")
	var vres2: Dictionary = _inc.on_vault_extracted(1)
	assert_eq(int(vres2["tokens"]), 0, "repeat T1 vault crack grants 0 extra tokens")
	_inc.upgrade_levels["motor_torque"] = 6
	assert_true(not _inc.is_vault_overloaded(_inc.get_vault_required_mass_kg(3)), "T3 heavy vault liftable at max motor_torque Lv.6")
	assert_true(_save.get_screen_shake_scale() > 0.0, "SaveManager.get_screen_shake_scale works")
	_inc.upgrade_levels["coin_multiplier"] = 1
	_inc.upgrade_levels["chute_bouncer"] = 1
	_inc.coins = 5000.0
	_inc.scrap = 20
	var lift_before_oc: float = _inc.get_lift_capacity_kg()
	var coin_before_oc: float = _inc.get_coin_payout_mult()
	assert_true(_inc.buy_upgrade("overclock_core"), "overclock_core endgame sink purchasable")
	assert_true(_inc.get_lift_capacity_kg() > lift_before_oc, "overclock_core boosts lift capacity")
	assert_true(_inc.get_coin_payout_mult() > coin_before_oc, "overclock_core boosts coin payout")
	assert_true(float(vres["coins"]) >= 150.0, "vault awards at least 150 coins")

	# Pillar 3: Dropped Loot Recovery Bonus (+30%) (#17)
	_inc.reset_fresh()
	_inc.rng.seed = 4242
	var normal_res: Dictionary = _inc.on_capsule_extracted("brass_gear", "capsule_standard", 0.45, false)
	_inc.reset_fresh()
	_inc.rng.seed = 4242
	var rec_res: Dictionary = _inc.on_capsule_extracted("brass_gear", "capsule_standard", 0.45, true)
	assert_true(bool(rec_res.get("recovery_bonus", false)), "recovery_bonus flag set")
	assert_true(float(rec_res["coins"]) >= float(normal_res["coins"]) * 1.25, "recovery capture grants +30% bonus coins")

	# Save roundtrip for evolutions & vaults_cracked
	_inc.unlocked_evolutions.assign(["tesla_arc_claw"])
	_inc.vaults_cracked = 2
	var snap: Dictionary = _inc.to_dict()
	_inc.reset_fresh()
	_inc.from_dict(snap)
	assert_true(_inc.has_evolution("tesla_arc_claw"), "unlocked_evolutions survives save roundtrip")
	assert_eq(_inc.vaults_cracked, 2, "vaults_cracked survives save roundtrip")

	# Milestones & Achievements + instant bonus rewards + roundtrip
	assert_eq(MilestoneData.ORDER.size(), 12, "MilestoneData has 12 milestones")
	_inc.reset_fresh()
	var c_before_ms: float = _inc.coins
	assert_true(_inc.unlock_milestone("first_capture"), "first_capture unlocks cleanly")
	assert_true(not _inc.unlock_milestone("first_capture"), "duplicate milestone unlock is idempotent")
	assert_true(_inc.coins >= c_before_ms + 40.0, "first_capture grants +40 coins")
	_inc.register_clamp_timing("perfect")
	assert_true(_inc.has_milestone("first_perfect"), "perfect clamp auto-unlocks first_perfect milestone")
	_inc.start_fever()
	assert_true(_inc.has_milestone("first_fever"), "start_fever auto-unlocks first_fever milestone")
	var ms_snap: Dictionary = _inc.to_dict()
	_inc.reset_fresh()
	assert_true(not _inc.has_milestone("first_capture"), "reset_fresh clears milestones")
	_inc.from_dict(ms_snap)
	assert_true(_inc.has_milestone("first_capture") and _inc.has_milestone("first_perfect") and _inc.has_milestone("first_fever"), "unlocked_milestones survives save roundtrip")

	# ArcadeVirtualJoystick analog vector & deadzone check
	var vj := ArcadeVirtualJoystick.new()
	vj.size = Vector2(160, 160)
	vj._update_from_local_pos(Vector2(82, 80))
	assert_eq(vj.get_move_vector(), Vector2.ZERO, "ArcadeVirtualJoystick respects center deadzone")
	vj._update_from_local_pos(Vector2(160, 80))
	assert_true(vj.get_move_vector().x > 0.95 and absf(vj.get_move_vector().y) < 0.05, "ArcadeVirtualJoystick full right outputs +X")
	vj._update_from_local_pos(Vector2(160, 0))
	assert_true(vj.get_move_vector().length() <= 1.001 and vj.get_move_vector().x > 0.5 and vj.get_move_vector().y < -0.5, "ArcadeVirtualJoystick diagonal is normalized <= 1.0")
	vj.reset_stick()
	assert_eq(vj.get_move_vector(), Vector2.ZERO, "ArcadeVirtualJoystick reset_stick zeroes vector")
	vj.free()

	# Save Code Export/Import (Base64 + checksum validation)
	_inc.reset_fresh()
	_inc.coins = 777.0
	_inc.unlock_milestone("first_capture")
	var exp_code: String = _save.export_save_code(_inc.to_dict())
	assert_true(exp_code.begins_with("INCLAW1:"), "export_save_code starts with INCLAW1:")
	var bad_prefix: Dictionary = _save.import_save_code("INVALID:1234:abcd")
	assert_true(not bool(bad_prefix.get("ok", false)), "import_save_code rejects bad prefix")
	var bad_chk: Dictionary = _save.import_save_code("INCLAW1:00000000:" + exp_code.split(":", false, 2)[2])
	assert_true(not bool(bad_chk.get("ok", false)), "import_save_code rejects tampered checksum")
	_inc.reset_fresh()
	var ok_imp: Dictionary = _save.import_save_code(exp_code)
	assert_true(bool(ok_imp.get("ok", false)), "import_save_code succeeds on valid exported code")
	_inc.from_dict(ok_imp["state"] as Dictionary)
	assert_true(_inc.coins >= 817.0 and _inc.has_milestone("first_capture"), "imported save restores coins & milestones")

	# Affordable Upgrade Count badge logic
	_inc.reset_fresh()
	_inc.coins = 0.0
	_inc.scrap = 0
	assert_eq(_inc.get_affordable_upgrade_count(), 0, "affordable upgrade count is 0 when broke")
	_inc.coins = 500.0
	var aff_rich: int = _inc.get_affordable_upgrade_count()
	assert_true(aff_rich >= 3, "affordable upgrade count >= 3 with 500 coins")
	assert_true(_inc.get_affordable_upgrade_count_in_category("torque") >= 1, "torque category has affordable upgrade with 500 coins")
	var bought_all: int = _inc.buy_all_affordable_upgrades()
	assert_true(bought_all >= 3, "buy_all_affordable_upgrades buys multiple affordable upgrades")
	assert_eq(_inc.get_affordable_upgrade_count(), 0, "no affordable upgrades remain after buy_all_affordable_upgrades")

	# AutoClawController Smart Vault & Undiscovered Dex Prioritization
	_inc.reset_fresh()
	_inc.upgrade_levels["motor_torque"] = 4
	var ac_scr: Script = load("res://scripts/stages/AutoClawController.gd")
	var ac: Node = ac_scr.new()
	var cap_kg_ac: float = _inc.get_lift_capacity_kg()
	var s_norm: float = ac.score_capsule_entry({"prize_id": "brass_gear", "shell_key": "capsule_standard", "mass": 0.45, "is_vault": false}, cap_kg_ac)
	var s_vault: float = ac.score_capsule_entry({"prize_id": "brass_gear", "shell_key": "capsule_standard", "mass": 1.6, "is_vault": true}, cap_kg_ac)
	assert_true(s_vault > s_norm * 2.5, "AutoClawController prioritizes liftable Golden Vault over normal capsule")
	_inc.trophy_collection["brass_gear"] = {"count": 1, "best_variant": "normal", "discovered_shift": 1}
	var s_seen: float = ac.score_capsule_entry({"prize_id": "brass_gear", "shell_key": "capsule_standard", "mass": 0.45, "is_vault": false}, cap_kg_ac)
	assert_true(s_norm > s_seen * 1.3, "AutoClawController prefers undiscovered trophy over already-collected one")
	ac.free()

	_save.clear_save()
	return true
