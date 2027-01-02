extends Node

## Inclawmental Core Incremental Economy, Upgrade Tree, Prestige Meta-Loop, Shift Loop, and 3D Trophy Collection State.

var rng := RandomNumberGenerator.new()

# Currencies
var coins: float = 0.0
var scrap: int = 0
var lifetime_coins: float = 0.0
var run_coins: float = 0.0

# Prestige (Arcade Expansion) Meta-Progression
var golden_tokens: int = 0
var prestige_count: int = 0
var prestige_levels: Dictionary = {}

# Shift Energy Loop
var shift_number: int = 1
var energy_left: int = 10
var shift_coins_earned: float = 0.0
var shift_scrap_earned: int = 0
var shift_captures: int = 0
var shift_misses: int = 0
var consecutive_captures: int = 0
var is_shift_summary_open: bool = false
var is_upgrade_modal_open: bool = false

# Cabinet Tiers
var current_tier: int = 1
var unlocked_tiers: Array[int] = [1]

# Upgrades (upgrade_id -> int level)
var upgrade_levels: Dictionary = {}

# 3D Trophy Shelf Collection (prize_id -> {count:int, best_variant:String, discovered_shift:int})
var trophy_collection: Dictionary = {}
var displayed_trophies: Array[String] = []

# Automation state
var auto_claw_enabled: bool = false

# Avalanche cascade combo state
var avalanche_count: int = 0
var avalanche_timer: float = 0.0
var pity_counter: int = 0
const PITY_THRESHOLD: int = 15
const PRESTIGE_MIN_RUN_COINS: float = 35000.0
const CONSOLATION_COINS: float = 3.0

# Step 2 & 3: Perfect Grip Snap & 10s Overdrive Fever state
var perfect_clamp_active: bool = false
var fever_gauge: float = 0.0
var fever_active: bool = false
var fever_timer: float = 0.0
var fever_warning_emitted: bool = false
const FEVER_DURATION: float = 10.0
const FEVER_WARNING_SEC: float = 3.0

# Step 4: Shift-End Press Your Luck (Double or Nothing 1-shot bonus drop)
var double_or_nothing_active: bool = false
var double_or_nothing_used: bool = false
var double_or_nothing_stake: float = 0.0
var double_or_nothing_outcome: String = "" # "", "won", "lost"
var double_or_nothing_delta: float = 0.0

# Step 5: Shift-End Physics Synergy Modules (3-Pick-1 Roguelite Shift Buff)
var active_synergy_id: String = ""
var pending_synergy_choices: Array[String] = []
var selected_next_synergy_id: String = ""

# Step 6: Offline Passive Earnings (Anti-Slop #036: tuned for 1m min noise filter, 8h overnight cap)
const OFFLINE_MIN_SEC: int = 60
const OFFLINE_MAX_SEC: int = 28800 # 8 hours cap
const OFFLINE_EFFICIENCY: float = 0.65
const OFFLINE_AUTO_EFFICIENCY: float = 0.80
var pending_offline_report: Dictionary = {}

# Reward Overhaul: Use-Based Mastery (#18), Honest Near-Miss (#14), Endowed Progress (#13)
const ENDOWED_PITY_START: int = 2
const ENDOWED_FEVER_START: float = 25.0
const NEAR_MISS_MAX_CM: int = 45 # Only genuine chute-lip slips within 45cm trigger near-miss feedback
var mastery_perfects: int = 0
var mastery_avalanches: int = 0
var mastery_captures: int = 0
var best_near_miss_cm: int = 0
# Pillar 1 (#06 Weapon Evolution) & Pillar 2 (#07/#04 Heavy Vault Ability Gating)
var unlocked_evolutions: Array[String] = []
var unlocked_milestones: Array[String] = []
var vaults_cracked: int = 0
var vault_token_claimed_tiers: Array[int] = []

# Passive CPS accumulator
var _cps_emit_accum: float = 0.0


func _ready() -> void:
	rng.randomize()
	var saved: Dictionary = SaveManager.load_game_dict()
	if not saved.is_empty():
		from_dict(saved)
	else:
		reset_fresh(true)


func reset_fresh(apply_endowed: bool = false) -> void:
	coins = 0.0
	scrap = 0
	lifetime_coins = 0.0
	run_coins = 0.0
	golden_tokens = 0
	prestige_count = 0
	prestige_levels.clear()
	shift_number = 1
	upgrade_levels.clear()
	unlocked_evolutions.clear()
	trophy_collection.clear()
	displayed_trophies.clear()
	current_tier = 1
	unlocked_tiers = [1]
	auto_claw_enabled = false
	is_shift_summary_open = false
	is_upgrade_modal_open = false
	perfect_clamp_active = false
	fever_gauge = 0.0
	fever_active = false
	fever_timer = 0.0
	fever_warning_emitted = false
	double_or_nothing_active = false
	double_or_nothing_used = false
	double_or_nothing_stake = 0.0
	double_or_nothing_outcome = ""
	double_or_nothing_delta = 0.0
	active_synergy_id = ""
	pending_synergy_choices.clear()
	selected_next_synergy_id = ""
	pending_offline_report.clear()
	mastery_perfects = 0
	mastery_avalanches = 0
	mastery_captures = 0
	best_near_miss_cm = 0
	unlocked_evolutions.clear()
	unlocked_milestones.clear()
	vaults_cracked = 0
	vault_token_claimed_tiers.clear()
	pity_counter = ENDOWED_PITY_START if apply_endowed else 0
	start_new_shift(false)
	if apply_endowed:
		fever_gauge = ENDOWED_FEVER_START
		EventBus.fever_state_changed.emit(false, 0.0, fever_gauge)


func _process(delta: float) -> void:
	if avalanche_timer > 0.0:
		avalanche_timer -= delta
		if avalanche_timer <= 0.0:
			avalanche_count = 0
	tick_fever(delta)
	var cps: float = get_passive_cps()
	if cps > 0.0:
		var gain: float = cps * delta
		coins += gain
		lifetime_coins += gain
		run_coins += gain
		_cps_emit_accum += delta
		if _cps_emit_accum >= 0.25:
			_cps_emit_accum = 0.0
			EventBus.resources_changed.emit()


# --- Upgrade Queries & Compatibility Adapter for ClawPhysicsRig / ClawVisuals ---

func get_upgrade_level(upgrade_id: String) -> int:
	return int(upgrade_levels.get(upgrade_id, 0))


func get_prestige_level(upgrade_id: String) -> int:
	return int(prestige_levels.get(upgrade_id, 0))


func get_mod_level(mod_key: String) -> int:
	match mod_key:
		"power_grip":
			return get_upgrade_level("hydraulic_boost") + int(get_upgrade_level("motor_torque") / 2)
		"rubber_tip":
			return get_upgrade_level("rubber_grip")
		"chaos_shockwave":
			var ws: int = get_upgrade_level("wide_span")
			var ls: int = get_upgrade_level("landing_shockwave")
			if ws >= 2:
				return 3
			elif ws == 1:
				return 2
			return ls
		"l_hook":
			return get_upgrade_level("l_hook_tip")
		"magnet_coil":
			return get_upgrade_level("magnet_coil") + get_prestige_level("prestige_omni_magnet")
		"precision_laser":
			return get_upgrade_level("precision_laser")
		"swivel":
			return 1 if get_upgrade_level("gantry_speed") >= 2 else 0
		"fine_gear":
			return get_upgrade_level("gantry_speed")
		_:
			return get_upgrade_level(mod_key)


func is_prereq_met(upgrade_id: String) -> bool:
	var u: Dictionary = UpgradeTreeData.get_upgrade_def(upgrade_id)
	if u.is_empty():
		return false
	var req: String = String(u.get("prereq", ""))
	if req.is_empty():
		return true
	return get_upgrade_level(req) >= 1


func can_buy_upgrade(upgrade_id: String) -> bool:
	var u: Dictionary = UpgradeTreeData.get_upgrade_def(upgrade_id)
	if u.is_empty():
		return false
	var lv: int = get_upgrade_level(upgrade_id)
	if lv >= int(u["max_level"]):
		return false
	if not is_prereq_met(upgrade_id):
		return false
	var cost: Dictionary = UpgradeTreeData.get_cost(upgrade_id, lv)
	return coins >= float(cost["coins"]) and scrap >= int(cost["scrap"])


func get_affordable_upgrade_count() -> int:
	var cnt: int = 0
	for u in UpgradeTreeData.get_all_upgrades():
		if can_buy_upgrade(String(u["id"])):
			cnt += 1
	return cnt


func get_affordable_upgrade_count_in_category(cat_id: String) -> int:
	var cnt: int = 0
	for u in UpgradeTreeData.get_upgrades_in_category(cat_id):
		if can_buy_upgrade(String(u["id"])):
			cnt += 1
	return cnt


func get_affordable_prestige_count() -> int:
	var cnt: int = 0
	for pu in UpgradeTreeData.PRESTIGE_UPGRADES:
		if can_buy_prestige_upgrade(String(pu["id"])):
			cnt += 1
	return cnt


func buy_all_affordable_upgrades(max_purchases: int = 32) -> int:
	var bought: int = 0
	while bought < max_purchases:
		var best_id: String = ""
		var best_score: float = INF
		for u in UpgradeTreeData.get_all_upgrades():
			var uid: String = String(u["id"])
			if not can_buy_upgrade(uid):
				continue
			var lv: int = get_upgrade_level(uid)
			var cost: Dictionary = UpgradeTreeData.get_cost(uid, lv)
			var score: float = float(cost["coins"]) + float(cost["scrap"]) * 40.0
			if score < best_score:
				best_score = score
				best_id = uid
		if best_id.is_empty():
			break
		if not buy_upgrade(best_id):
			break
		bought += 1
	return bought


func buy_upgrade(upgrade_id: String) -> bool:
	if not can_buy_upgrade(upgrade_id):
		return false
	var lv: int = get_upgrade_level(upgrade_id)
	var cost: Dictionary = UpgradeTreeData.get_cost(upgrade_id, lv)
	coins = maxf(0.0, coins - float(cost["coins"]))
	scrap = maxi(0, scrap - int(cost["scrap"]))
	var next_lv: int = lv + 1
	upgrade_levels[upgrade_id] = next_lv

	if upgrade_id == "energy_cells":
		energy_left += 2
	elif upgrade_id == "trophy_shelf_slots":
		_refresh_displayed_trophies()

	check_and_unlock_evolutions()
	EventBus.upgrade_purchased.emit(upgrade_id, next_lv)
	EventBus.mods_changed.emit()
	add_fever_charge(20.0 + float(maxi(0, avalanche_count - 1)) * 12.0)
	EventBus.resources_changed.emit()
	EventBus.shift_state_changed.emit()
	save_now()
	return true


# --- Prestige (Arcade Expansion) Loop ---

func get_pending_prestige_tokens() -> int:
	if run_coins < PRESTIGE_MIN_RUN_COINS:
		return 0
	var base_tokens: int = int(floor(pow(run_coins / PRESTIGE_MIN_RUN_COINS, 0.42)))
	var dex_bonus: int = int(trophy_collection.size() / 4)
	var royal_bonus: int = 2 if has_tier_set_bonus(3) else (1 if has_tier_half_set_bonus(3) else 0)
	return maxi(1, base_tokens + dex_bonus + royal_bonus)


func can_prestige() -> bool:
	return get_pending_prestige_tokens() > 0


func perform_prestige() -> int:
	var earned: int = get_pending_prestige_tokens()
	if earned <= 0:
		return 0
	golden_tokens += earned
	prestige_count += 1

	# Reset run progression while preserving trophies, golden_tokens, prestige_levels, and lifetime_coins
	var start_bonus: float = float(get_prestige_level("prestige_titan_winch")) * 40.0
	coins = start_bonus
	scrap = 0
	run_coins = 0.0
	shift_number = 1
	current_tier = 1
	unlocked_tiers = [1]
	upgrade_levels.clear()
	unlocked_evolutions.clear()
	vault_token_claimed_tiers.clear()
	auto_claw_enabled = false
	is_shift_summary_open = false
	_refresh_displayed_trophies()
	start_new_shift(false)

	unlock_milestone("first_prestige")
	EventBus.prestige_completed.emit(prestige_count, earned)
	EventBus.mods_changed.emit()
	EventBus.cabinet_tier_changed.emit(1)
	EventBus.resources_changed.emit()
	EventBus.shift_state_changed.emit()
	save_now()
	return earned


func can_buy_prestige_upgrade(upgrade_id: String) -> bool:
	var u: Dictionary = UpgradeTreeData.get_prestige_def(upgrade_id)
	if u.is_empty():
		return false
	var lv: int = get_prestige_level(upgrade_id)
	if lv >= int(u["max_level"]):
		return false
	var cost: int = UpgradeTreeData.get_prestige_cost(upgrade_id, lv)
	return golden_tokens >= cost


func buy_prestige_upgrade(upgrade_id: String) -> bool:
	if not can_buy_prestige_upgrade(upgrade_id):
		return false
	var lv: int = get_prestige_level(upgrade_id)
	var cost: int = UpgradeTreeData.get_prestige_cost(upgrade_id, lv)
	golden_tokens = maxi(0, golden_tokens - cost)
	var next_lv: int = lv + 1
	prestige_levels[upgrade_id] = next_lv

	EventBus.prestige_upgrade_purchased.emit(upgrade_id, next_lv)
	EventBus.mods_changed.emit()
	EventBus.resources_changed.emit()
	EventBus.shift_state_changed.emit()
	save_now()
	return true


# --- Physical & Economic Computed Stats ---

func get_max_energy() -> int:
	var base_e: int = 10 + get_upgrade_level("energy_cells") * 2
	if active_synergy_id == "overclock_servo":
		base_e += 3
	elif active_synergy_id == "vip_jackpot":
		base_e -= 1
	elif active_synergy_id == "overclock_turbine":
		base_e -= 2
	return maxi(1, base_e)


func get_prestige_payout_mult() -> float:
	return 1.0 + float(get_prestige_level("prestige_golden_payout")) * 0.50


func get_tier_discovery_count(tier_id: int) -> int:
	var count: int = 0
	for pid in PrizeCatalog.get_native_prizes_for_tier(tier_id):
		if trophy_collection.has(pid):
			count += 1
	return count


func has_tier_half_set_bonus(tier_id: int) -> bool:
	return get_tier_discovery_count(tier_id) >= 2


func has_tier_set_bonus(tier_id: int) -> bool:
	var native: Array[String] = PrizeCatalog.get_native_prizes_for_tier(tier_id)
	return native.size() > 0 and get_tier_discovery_count(tier_id) >= native.size()


# --- #05 Combo Multipliers (Tiered Streak + Fair 1-Tier Decay on Miss) ---

func get_combo_tier(streak: int = -1) -> int:
	var s: int = consecutive_captures if streak < 0 else streak
	if s >= 10:
		return 4
	elif s >= 7:
		return 3
	elif s >= 4:
		return 2
	elif s >= 2:
		return 1
	return 0


func get_combo_mult(streak: int = -1) -> float:
	match get_combo_tier(streak):
		4: return 1.55
		3: return 1.38
		2: return 1.22
		1: return 1.10
		_: return 1.00


func _decay_combo_fairly() -> void:
	# Drop by 1 tier instead of erasing the streak completely (#05 rule 3)
	match get_combo_tier(consecutive_captures):
		4: consecutive_captures = 7
		3: consecutive_captures = 4
		2: consecutive_captures = 2
		_: consecutive_captures = 0


# --- #18 Use-Based Mastery ---

func get_mastery_level(key: String) -> int:
	match key:
		"perfect":
			return 2 if mastery_perfects >= 15 else (1 if mastery_perfects >= 5 else 0)
		"avalanche":
			return 2 if mastery_avalanches >= 15 else (1 if mastery_avalanches >= 5 else 0)
		"captures":
			return 2 if mastery_captures >= 60 else (1 if mastery_captures >= 20 else 0)
		_:
			return 0


func get_perfect_window_mult() -> float:
	return 1.15 if get_mastery_level("perfect") >= 1 else 1.0


func get_perfect_coin_mult() -> float:
	return 1.65 if get_mastery_level("perfect") >= 2 else 1.45


# --- #14 Honest Near-Miss Feedback ---

func record_near_miss(dist_cm: int) -> Dictionary:
	if dist_cm <= 0 or dist_cm > NEAR_MISS_MAX_CM:
		return {}
	var is_pb: bool = best_near_miss_cm <= 0 or dist_cm < best_near_miss_cm
	if is_pb:
		best_near_miss_cm = dist_cm
	var bonus_scrap: int = 2 if dist_cm <= 20 else 1
	scrap += bonus_scrap
	shift_scrap_earned += bonus_scrap
	var pb_txt: String = "신기록!" if is_pb else ("최고 근접: %dcm" % best_near_miss_cm)
	EventBus.toast_requested.emit("★ 아깝다! 투입구까지 단 %dcm (%s) · 근접 고철 +%d" % [dist_cm, pb_txt, bonus_scrap], Color("#fb923c"))
	EventBus.resources_changed.emit()
	return {"dist_cm": dist_cm, "best_cm": best_near_miss_cm, "is_pb": is_pb, "bonus_scrap": bonus_scrap}


# --- Pillar 1: Claw Evolution Recipes (#06 Weapon Evolution) ---

func has_evolution(evo_id: String) -> bool:
	return unlocked_evolutions.has(evo_id)


func check_and_unlock_evolutions() -> Array[String]:
	var newly_unlocked: Array[String] = []
	for evo_id in ClawEvolutionData.EVOLUTIONS.keys():
		var eid: String = String(evo_id)
		if unlocked_evolutions.has(eid):
			continue
		var edef: Dictionary = ClawEvolutionData.EVOLUTIONS[eid]
		var lv_a: int = get_upgrade_level(String(edef["req_a"]))
		var lv_b: int = get_upgrade_level(String(edef["req_b"]))
		if lv_a >= int(edef["req_a_lv"]) and lv_b >= int(edef["req_b_lv"]):
			unlocked_evolutions.append(eid)
			newly_unlocked.append(eid)
			FeedbackBus.trigger("large", Vector3.ZERO, {
				"sfx": "evolve_ascend",
				"pitch": 1.0,
				"vol_db": -1.0,
				"trauma_scale": 0.65,
				"hit_stop": 0.16,
				"slow_scale": 0.15,
				"flash": true,
				"flash_color": Color(String(edef["color"])),
				"ult_dim": 0.42,
				"speedlines": 0.68,
				"zoom_punch": 0.042,
			})
			EventBus.evolution_unlocked.emit(eid, edef)
			unlock_milestone("first_evolution")
			EventBus.toast_requested.emit("★ 크레인 진화 해금! [%s] — %s" % [String(edef["name"]), String(edef["desc"])], Color(String(edef["color"])))
	return newly_unlocked


# --- Pillar 2: Heavy Jackpot Vault Ability Gating (#07 / #04) ---

func get_vault_required_mass_kg(tier_id: int = -1) -> float:
	var t: int = current_tier if tier_id < 0 else tier_id
	match t:
		1: return 2.00
		2: return 3.10
		_: return 4.10


func is_vault_overloaded(vault_mass_kg: float) -> bool:
	# Strictly gated by actual lift capacity (true Ability Gating — requires upgrading Motor Torque)
	return vault_mass_kg > get_lift_capacity_kg()


func on_vault_extracted(tier_id: int = -1) -> Dictionary:
	var t: int = current_tier if tier_id < 0 else tier_id
	var first_for_tier: bool = not vault_token_claimed_tiers.has(t)
	var bonus_tokens: int = 1 if first_for_tier else 0
	if first_for_tier:
		vault_token_claimed_tiers.append(t)
	var repeat_mult: float = 1.0 if first_for_tier else 1.25
	var bonus_coins: float = roundf(150.0 * float(t) * get_coin_payout_mult() * repeat_mult)
	var bonus_scrap: int = (5 * t) + (0 if first_for_tier else 2)
	coins += bonus_coins
	lifetime_coins += bonus_coins
	run_coins += bonus_coins
	shift_coins_earned += bonus_coins
	scrap += bonus_scrap
	shift_scrap_earned += bonus_scrap
	golden_tokens += bonus_tokens
	vaults_cracked += 1
	shift_captures += 1
	AudioManager.play_sfx("jackpot", 1.05, 0.0)
	EventBus.camera_shake_requested.emit(0.38)
	EventBus.camera_zoom_punch_requested.emit(-3.6, 0.30)
	var tok_txt: String = " · 황금 토큰 +1!" if bonus_tokens > 0 else " (재개봉 보너스!)"
	EventBus.toast_requested.emit("★ 초중량 황금 금고 개봉! +%d 코인 · 고철 +%d%s" % [int(bonus_coins), bonus_scrap, tok_txt], Color("#fde047"))
	EventBus.resources_changed.emit()
	EventBus.shift_state_changed.emit()
	save_now()
	return {
		"prize_id": "vault_heavy",
		"prize_name": "초중량 황금 금고",
		"shell_key": "vault_heavy",
		"variant": "gold",
		"coins": bonus_coins,
		"scrap": bonus_scrap,
		"tokens": bonus_tokens,
		"is_vault": true,
		"avalanche_count": 1,
		"avalanche_mult": 1.0,
	}


func get_magnet_radius_mult() -> float:
	var syn: float = 1.55 if active_synergy_id == "magnet_vortex" else 1.0
	var evo: float = 1.65 if has_evolution("tesla_arc_claw") else 1.0
	return (1.0 + _get_trophy_buff_total("magnet_pct")) * syn * evo


func get_prong_friction_mult() -> float:
	var syn: float = 1.35 if active_synergy_id == "titan_hydraulic" else 1.0
	return (1.0 + _get_trophy_buff_total("friction_pct")) * syn


func get_avalanche_window() -> float:
	var syn: float = 1.2 if active_synergy_id == "seismic_nudge" else (1.5 if active_synergy_id == "avalanche_amp" else 0.0)
	var t2_win: float = 0.8 if has_tier_set_bonus(2) else (0.3 if has_tier_half_set_bonus(2) else 0.0)
	var exp_aval: float = float(get_upgrade_level("avalanche_timer")) * 0.60
	return 2.8 + t2_win + syn + exp_aval


func get_lift_capacity_kg() -> float:
	var base_kg: float = 0.85 + float(get_upgrade_level("motor_torque")) * 0.55 + float(get_upgrade_level("overclock_core")) * 0.15 + float(get_prestige_level("prestige_titan_winch")) * 0.45
	var set_bonus: float = 0.15 if has_tier_set_bonus(1) else (0.06 if has_tier_half_set_bonus(1) else 0.0)
	var trophy_bonus: float = 1.0 + _get_trophy_buff_total("torque_pct") + set_bonus
	var syn_mult: float = 1.45 if active_synergy_id == "titan_hydraulic" else (0.75 if active_synergy_id == "glass_claw" else 1.0)
	var exp_lift: float = float(get_upgrade_level("overload_clutch")) * 0.35 + float(get_upgrade_level("titan_anchor_winch")) * 1.20 + float(get_upgrade_level("dragon_claw_alloy")) * 0.90 + float(get_upgrade_level("magnetic_resonance")) * 0.40
	return base_kg * trophy_bonus * syn_mult + exp_lift


func register_clamp_timing(grade: String) -> void:
	if grade == "perfect":
		perfect_clamp_active = true
		var prev_mlv: int = get_mastery_level("perfect")
		mastery_perfects += 1
		var new_mlv: int = get_mastery_level("perfect")
		if new_mlv > prev_mlv:
			var m_txt: String = "퍼펙트 판정 창 +15%" if new_mlv == 1 else "퍼펙트 코인 보너스 1.65x"
			EventBus.toast_requested.emit("★ 정밀 조준 숙련 Lv.%d 달성! (%s)" % [new_mlv, m_txt], Color("#38bdf8"))
		unlock_milestone("first_perfect")
		add_fever_charge(35.0)
	elif grade == "good":
		perfect_clamp_active = false
		add_fever_charge(15.0)
	else:
		perfect_clamp_active = false


func add_fever_charge(amount: float, apply_synergy: bool = true) -> void:
	if fever_active or amount <= 0.0:
		return
	var syn_fev: float = 1.50 if (apply_synergy and (active_synergy_id == "fever_capacitor" or active_synergy_id == "overclock_turbine")) else 1.0
	var gain: float = amount * syn_fev
	fever_gauge = clampf(fever_gauge + gain, 0.0, 100.0)
	if fever_gauge >= 100.0:
		start_fever()
	else:
		EventBus.fever_state_changed.emit(false, 0.0, fever_gauge)


func start_fever() -> void:
	fever_active = true
	fever_timer = FEVER_DURATION
	fever_gauge = 100.0
	fever_warning_emitted = false
	AudioManager.play_sfx("fever_fanfare", 1.0, -1.0)
	EventBus.camera_shake_requested.emit(0.32)
	EventBus.camera_zoom_punch_requested.emit(-3.0, 0.25)
	EventBus.toast_requested.emit("★ OVERDRIVE FEVER! 10초간 무제한 인양 · 에너지 무료 · 코인 x1.5!", Color("#fde047"))
	EventBus.fever_state_changed.emit(true, fever_timer, 100.0)
	unlock_milestone("first_fever")


func tick_fever(delta: float) -> void:
	if not fever_active:
		return
	fever_timer = maxf(0.0, fever_timer - delta)
	if fever_timer <= FEVER_WARNING_SEC and not fever_warning_emitted and fever_timer > 0.0:
		fever_warning_emitted = true
		AudioManager.play_sfx("countdown_beep", 1.18, -2.0)
		EventBus.toast_requested.emit("★ OVERDRIVE 종료 3초 전!", Color("#f87171"))
	if fever_timer <= 0.0:
		fever_active = false
		fever_timer = 0.0
		fever_gauge = 0.0
		fever_warning_emitted = false
		EventBus.toast_requested.emit("오버드라이브 종료! 퍼펙트 스냅으로 다시 충전하세요.", Color("#cbd5e1"))
		EventBus.fever_state_changed.emit(false, 0.0, 0.0)


func get_gantry_speed_mult() -> float:
	var fever_m: float = 1.65 if fever_active else 1.0
	var syn_m: float = 1.40 if active_synergy_id == "overclock_servo" else (1.45 if active_synergy_id == "overclock_turbine" else 1.0)
	var mas_m: float = 1.08 if get_mastery_level("captures") >= 1 else 1.0
	var exp_gs_add: float = float(get_upgrade_level("empty_retract_boost")) * 0.08 + float(get_upgrade_level("titan_anchor_winch")) * 0.10 + float(get_upgrade_level("synergy_reroll")) * 0.08 + float(get_upgrade_level("auto_shift_loop")) * 0.10 + float(get_upgrade_level("astral_chronometer")) * 0.07
	var raw_gs: float = (1.0 + float(get_upgrade_level("gantry_speed")) * 0.18 + exp_gs_add) * (1.0 + _get_trophy_buff_total("speed_pct")) * fever_m * syn_m * mas_m
	return minf(raw_gs, 3.20)


func get_low_voltage_chance() -> float:
	var don_tension: float = 0.20 if double_or_nothing_active else 0.0
	if active_synergy_id == "magnet_vortex":
		return don_tension
	var tier_d: Dictionary = CabinetTierData.get_tier(current_tier)
	var base_c: float = float(tier_d.get("low_voltage_chance", 0.12))
	var stab_lv: int = get_upgrade_level("voltage_stabilizer")
	var effective: float = base_c
	if stab_lv >= 2:
		effective = 0.0
	elif stab_lv == 1:
		effective = base_c * 0.5
	return minf(0.45, effective + don_tension)


func get_chute_bouncer_mult() -> float:
	var lv: int = get_upgrade_level("chute_bouncer")
	match lv:
		1: return 1.15
		2: return 1.35
		3: return 1.60
		_: return 1.0


func get_coin_payout_mult() -> float:
	var upg: float = 1.0 + float(get_upgrade_level("coin_multiplier")) * 0.25 + float(get_upgrade_level("overclock_core")) * 0.12
	var trophy: float = 1.0 + _get_trophy_buff_total("coin_pct")
	var royal_mult: float = 1.35 if has_tier_set_bonus(3) else 1.0
	var fever_m: float = 1.5 if fever_active else 1.0
	var syn_m: float = 1.0
	if active_synergy_id == "golden_lens":
		syn_m = 1.30
	elif active_synergy_id == "scrap_furnace":
		syn_m = 1.25
	elif active_synergy_id == "vip_jackpot":
		syn_m = 1.35
	elif active_synergy_id == "glass_claw":
		syn_m = 1.55
	elif active_synergy_id == "gilded_magnet":
		syn_m = 1.35
	var exp_coin: float = 1.0 + float(get_upgrade_level("double_hook_claw")) * 0.10 + float(get_upgrade_level("mana_overcharge")) * 0.15 + float(get_upgrade_level("dragon_flame_breath")) * 0.35 + float(get_upgrade_level("mana_crystal_recycle")) * 0.12 + float(get_upgrade_level("synergy_reroll")) * 0.20 + float(get_upgrade_level("double_up_shield")) * 0.18 + float(get_upgrade_level("arcane_chute_portal")) * 0.45 + float(get_upgrade_level("ai_target_filter")) * 0.12 + float(get_upgrade_level("codex_set_amp")) * 0.16 + float(get_upgrade_level("auto_shift_loop")) * 0.25
	return upg * trophy * get_chute_bouncer_mult() * get_prestige_payout_mult() * royal_mult * fever_m * syn_m * exp_coin


func get_trophy_shelf_capacity() -> int:
	return 4 + get_upgrade_level("trophy_shelf_slots") * 2


func get_passive_cps() -> float:
	var raw_cps: float = 0.0
	for pid in displayed_trophies:
		var pdef: Dictionary = PrizeCatalog.PRIZES.get(pid, {})
		var rec: Dictionary = trophy_collection.get(pid, {})
		if pdef.is_empty() or rec.is_empty():
			continue
		var vkey: String = String(rec.get("best_variant", "normal"))
		var vmult: float = float(PrizeCatalog.VARIANT_MULTS.get(vkey, 1.0))
		raw_cps += float(pdef.get("base_cps", 0.5)) * vmult
	var shelf_boost: float = 1.0 + float(get_upgrade_level("trophy_shelf_slots")) * 0.30
	var trophy_cps_boost: float = 1.0 + _get_trophy_buff_total("cps_pct")
	return raw_cps * shelf_boost * trophy_cps_boost * get_prestige_payout_mult()


func _get_trophy_buff_total(buff_type: String) -> float:
	var total: float = 0.0
	for pid in displayed_trophies:
		var pdef: Dictionary = PrizeCatalog.PRIZES.get(pid, {})
		if String(pdef.get("buff_type", "")) == buff_type:
			total += float(pdef.get("buff_val", 0.0))
	return total


func get_chute_lip_drop_m() -> float:
	return float(get_upgrade_level("chute_lip_lower")) * 0.085


func get_extra_stack_count() -> int:
	return get_upgrade_level("stack_density") * 4


func get_nudge_impulse_strength() -> float:
	var base_n: float = 1.35 + float(get_upgrade_level("nudge_sweeper")) * 0.55
	var p_mult: float = 1.0 + float(get_prestige_level("prestige_shockwave_nudge")) * 0.35
	var syn_m: float = 1.70 if active_synergy_id == "seismic_nudge" else 1.0
	var evo_m: float = 1.40 if has_evolution("seismic_crusher_claw") else 1.0
	return base_n * p_mult * syn_m * evo_m


func get_nudge_radius() -> float:
	var base_r: float = 0.88 + float(get_prestige_level("prestige_shockwave_nudge")) * 0.25
	var syn_m: float = 1.35 if active_synergy_id == "seismic_nudge" else 1.0
	return base_r * (1.15 if has_tier_set_bonus(1) else 1.0) * syn_m


func get_rare_variant_bonus() -> float:
	var syn_b: float = 0.12 if active_synergy_id == "golden_lens" else (0.14 if active_synergy_id == "gilded_magnet" else 0.0)
	var exp_rare: float = float(get_upgrade_level("relic_appraisal")) * 0.03 + float(get_upgrade_level("dragon_claw_alloy")) * 0.04 + float(get_upgrade_level("arcane_chute_portal")) * 0.05
	return float(get_prestige_level("prestige_lucky_prism")) * 0.04 + syn_b + exp_rare


func get_avalanche_mult(count: int) -> float:
	var mas_add: float = 0.15 if (count >= 2 and get_mastery_level("avalanche") >= 1) else 0.0
	var syn_add: float = (0.7 if (count >= 2 and active_synergy_id == "avalanche_amp") else 0.0) + mas_add
	if count >= 4:
		return 2.20 + syn_add
	elif count == 3:
		return 1.60 + syn_add
	elif count == 2:
		return 1.25 + syn_add
	return 1.0


func is_capsule_overloaded(capsule_mass_kg: float) -> bool:
	if fever_active or perfect_clamp_active:
		return false
	return capsule_mass_kg > get_lift_capacity_kg()


# --- Shift Lifecycle & Capture Extraction ---

func consume_energy_for_drop() -> bool:
	if fever_active:
		SaveManager.meta["total_grabs"] = int(SaveManager.meta.get("total_grabs", 0)) + 1
		EventBus.shift_state_changed.emit()
		return true
	if energy_left <= 0:
		return false
	energy_left -= 1
	SaveManager.meta["total_grabs"] = int(SaveManager.meta.get("total_grabs", 0)) + 1
	EventBus.shift_state_changed.emit()
	return true


func on_capsule_extracted(prize_id: String, shell_key: String, capsule_mass: float, recovery_bonus: bool = false) -> Dictionary:
	prize_id = PrizeCatalog.migrate_prize_id(prize_id)
	var pdef: Dictionary = PrizeCatalog.PRIZES.get(prize_id, PrizeCatalog.PRIZES["brass_gear"])
	var sdef: Dictionary = PrizeCatalog.CAPSULE_PHYSICS.get(shell_key, PrizeCatalog.CAPSULE_PHYSICS["capsule_standard"])
	var tdef: Dictionary = CabinetTierData.get_tier(current_tier)

	# Roll color variant (normal / gold / holo + 30-pull guaranteed gold+ Pity)
	var bonus_p: float = get_rare_variant_bonus()
	var holo_cut: float = 0.02 + bonus_p * 0.35
	var gold_cut: float = 0.10 + bonus_p
	var vroll: float = rng.randf()
	var variant: String = "normal"
	var pity_triggered: bool = false
	if pity_counter >= PITY_THRESHOLD - 1:
		variant = "holo" if vroll < 0.25 else "gold"
		pity_triggered = true
	elif vroll < holo_cut:
		variant = "holo"
	elif vroll < gold_cut:
		variant = "gold"
	var midas_promoted: bool = false
	if variant == "normal" and has_evolution("midas_alchemy_claw") and rng.randf() < 0.35:
		variant = "gold"
		midas_promoted = true
	if variant == "normal":
		pity_counter += 1
	else:
		pity_counter = 0

	var vmult: float = float(PrizeCatalog.VARIANT_MULTS.get(variant, 1.0))
	var base_c: float = float(pdef.get("base_coins", 12.0))
	var shell_m: float = float(sdef.get("value_mult", 1.0))
	var tier_m: float = float(tdef.get("value_scale", 1.0))
	avalanche_count += 1
	avalanche_timer = get_avalanche_window()
	var av_mult: float = get_avalanche_mult(avalanche_count)
	var perfect_bonus: bool = perfect_clamp_active
	var perfect_m: float = get_perfect_coin_mult() if perfect_bonus else 1.0
	var next_streak: int = consecutive_captures + 1
	var combo_m: float = get_combo_mult(next_streak)
	var midas_m: float = 1.25 if (has_evolution("midas_alchemy_claw") and variant != "normal") else 1.0
	var rec_m: float = 1.30 if recovery_bonus else 1.0
	var earned_coins: float = roundf(base_c * shell_m * tier_m * vmult * get_coin_payout_mult() * av_mult * perfect_m * combo_m * midas_m * rec_m)

	var earned_scrap: int = 0
	var scrap_ch: float = float(sdef.get("scrap_chance", 0.0))
	var tier_scrap: int = int(tdef.get("scrap_yield", 0))
	if active_synergy_id != "gilded_magnet" and (tier_scrap > 0 or shell_key == "gold_bullion") and rng.randf() <= maxf(scrap_ch, 0.35):
		var bonus_s: int = get_upgrade_level("scrap_extractor")
		var t2_set: float = 0.25 if has_tier_set_bonus(2) else (0.10 if has_tier_half_set_bonus(2) else 0.0)
		var trophy_s_mult: float = 1.0 + _get_trophy_buff_total("scrap_pct") + t2_set
		var base_s: int = maxi(1, tier_scrap) if shell_key == "gold_bullion" else tier_scrap
		earned_scrap = maxi(1, int(roundf(float(base_s + bonus_s) * trophy_s_mult)))
		if active_synergy_id == "scrap_furnace":
			earned_scrap *= 2


	coins += earned_coins
	lifetime_coins += earned_coins
	run_coins += earned_coins
	scrap += earned_scrap
	shift_coins_earned += earned_coins
	shift_scrap_earned += earned_scrap
	shift_captures += 1
	var prev_combo_tier: int = get_combo_tier(consecutive_captures)
	consecutive_captures += 1
	var new_combo_tier: int = get_combo_tier(consecutive_captures)
	if new_combo_tier > prev_combo_tier:
		AudioManager.play_sfx("cascade_chime", 1.0 + float(new_combo_tier) * 0.08, -2.0)
	var prev_cap_mlv: int = get_mastery_level("captures")
	mastery_captures += 1
	var new_cap_mlv: int = get_mastery_level("captures")
	if new_cap_mlv > prev_cap_mlv:
		var cm_txt: String = "갠트리 이동속도 +8%" if new_cap_mlv == 1 else "오프라인 수익 효율 +5%"
		EventBus.toast_requested.emit("★ 베테랑 크레인 숙련 Lv.%d 달성! (%s)" % [new_cap_mlv, cm_txt], Color("#38bdf8"))
	if avalanche_count == 2:
		var prev_av_mlv: int = get_mastery_level("avalanche")
		mastery_avalanches += 1
		var new_av_mlv: int = get_mastery_level("avalanche")
		if new_av_mlv > prev_av_mlv:
			var am_txt: String = "눈사태 배율 +0.15x" if new_av_mlv == 1 else "눈사태 시 피버 +10% 추가 충전"
			EventBus.toast_requested.emit("★ 눈사태 연쇄 숙련 Lv.%d 달성! (%s)" % [new_av_mlv, am_txt], Color("#fb923c"))
	if avalanche_count >= 2 and get_mastery_level("avalanche") >= 2:
		add_fever_charge(10.0)
	SaveManager.meta["total_captures"] = int(SaveManager.meta.get("total_captures", 0)) + 1
	SaveManager.meta["lifetime_coins"] = lifetime_coins

	# Combo Energy Refund
	var refund_lv: int = get_upgrade_level("combo_refund")
	var refunded: bool = false
	if refund_lv > 0:
		var req_streak: int = 2 if refund_lv >= 2 else 3
		if consecutive_captures > 0 and (consecutive_captures % req_streak) == 0:
			energy_left = mini(get_max_energy(), energy_left + 1)
			refunded = true

	# Register in 3D Trophy Collection
	var is_new_trophy: bool = false
	var upgraded_variant: bool = false
	if not trophy_collection.has(prize_id):
		trophy_collection[prize_id] = {
			"count": 1,
			"best_variant": variant,
			"discovered_shift": shift_number,
		}
		is_new_trophy = true
	else:
		var rec: Dictionary = trophy_collection[prize_id]
		rec["count"] = int(rec.get("count", 0)) + 1
		var cur_rank: int = _variant_rank(String(rec.get("best_variant", "normal")))
		var new_rank: int = _variant_rank(variant)
		if new_rank > cur_rank:
			rec["best_variant"] = variant
			upgraded_variant = true
		trophy_collection[prize_id] = rec

	if is_new_trophy or upgraded_variant:
		_refresh_displayed_trophies()
		EventBus.trophy_discovered.emit(prize_id, variant, is_new_trophy)

	_check_capture_milestones(variant)
	EventBus.resources_changed.emit()
	EventBus.shift_state_changed.emit()

	return {
		"prize_id": prize_id,
		"prize_name": String(pdef.get("name", prize_id)),
		"shell_key": shell_key,
		"variant": variant,
		"coins": earned_coins,
		"scrap": earned_scrap,
		"mass": capsule_mass,
		"is_new_trophy": is_new_trophy,
		"upgraded_variant": upgraded_variant,
		"energy_refunded": refunded,
		"avalanche_count": avalanche_count,
		"avalanche_mult": av_mult,
		"perfect_bonus": perfect_bonus,
		"fever_active": fever_active,
		"combo_streak": consecutive_captures,
		"combo_mult": combo_m,
		"midas_promoted": midas_promoted,
		"recovery_bonus": recovery_bonus,
	}


func can_start_double_or_nothing() -> bool:
	return (not double_or_nothing_used) and (not double_or_nothing_active) and shift_coins_earned >= 10.0


func get_double_or_nothing_loss_preview() -> float:
	var stake: float = double_or_nothing_stake if double_or_nothing_active else roundf(shift_coins_earned)
	return minf(coins, roundf(stake * 0.75))


func get_double_or_nothing_est_success_pct() -> int:
	var base_r: float = 0.43
	if auto_claw_enabled:
		var ai_lv: int = get_upgrade_level("auto_claw_ai")
		base_r = 0.53 if ai_lv >= 3 else (0.24 if ai_lv == 2 else 0.15)
	var upg_bonus: float = float(get_upgrade_level("hydraulic_boost")) * 0.03 + float(get_upgrade_level("motor_torque")) * 0.015 + float(get_upgrade_level("rubber_grip")) * 0.06
	var stab_lv: int = get_upgrade_level("voltage_stabilizer")
	var don_low_v_pen: float = 0.0 if (stab_lv >= 2 or active_synergy_id == "magnet_vortex") else (0.04 if stab_lv == 1 else 0.08)
	var tier_pen: float = float(current_tier - 1) * 0.04
	var est: float = clampf(base_r + upg_bonus - don_low_v_pen - tier_pen, 0.10, 0.85)
	var total_g: int = int(SaveManager.meta.get("total_grabs", 0))
	var total_c: int = int(SaveManager.meta.get("total_captures", 0))
	if total_g >= 10:
		var obs: float = clampf(float(total_c) / float(total_g) - don_low_v_pen, 0.10, 0.85)
		est = lerpf(est, obs, 0.40)
	return int(roundf(clampf(est * 100.0, 10.0, 85.0)))


func start_double_or_nothing() -> bool:
	if not can_start_double_or_nothing():
		return false
	double_or_nothing_active = true
	double_or_nothing_used = true
	double_or_nothing_stake = roundf(shift_coins_earned)
	double_or_nothing_outcome = ""
	double_or_nothing_delta = 0.0
	is_shift_summary_open = false
	energy_left = 1
	AudioManager.play_sfx("anvil_strike", 1.15, -2.0)
	EventBus.camera_zoom_punch_requested.emit(-2.0, 0.22)
	EventBus.toast_requested.emit("★ DOUBLE OR NOTHING! 마지막 1회 뽑기 — 성공 시 +%d 코인!" % int(double_or_nothing_stake), Color("#fde047"))
	EventBus.shift_state_changed.emit()
	return true


func on_drop_turn_finished(captured: bool) -> void:
	perfect_clamp_active = false
	if not captured:
		shift_misses += 1
		_decay_combo_fairly()

	if double_or_nothing_active:
		double_or_nothing_active = false
		energy_left = 0
		if captured:
			var win_bonus: float = double_or_nothing_stake
			coins += win_bonus
			lifetime_coins += win_bonus
			run_coins += win_bonus
			shift_coins_earned += win_bonus
			double_or_nothing_outcome = "won"
			double_or_nothing_delta = win_bonus
			AudioManager.play_sfx("jackpot", 1.12, 0.0)
			EventBus.camera_shake_requested.emit(0.28)
			EventBus.toast_requested.emit("★ DOUBLE OR NOTHING 성공! 교대 수익 x2 (+%d 코인)!" % int(win_bonus), Color("#fde047"))
		else:
			var loss: float = minf(coins, roundf(double_or_nothing_stake * 0.75))
			coins = maxf(0.0, coins - loss)
			shift_coins_earned = maxf(0.0, shift_coins_earned - loss)
			double_or_nothing_outcome = "lost"
			double_or_nothing_delta = -loss
			AudioManager.play_sfx("tilt_alarm", 1.0, -1.0)
			EventBus.toast_requested.emit("더블 업 실패... 교대 수익 75%% (-%d 코인) 반납!" % int(loss), Color("#f87171"))
		EventBus.resources_changed.emit()
		EventBus.shift_state_changed.emit()
		if not fever_active:
			_finish_current_shift()
		return

	EventBus.shift_state_changed.emit()

	if energy_left <= 0 and not fever_active:
		_finish_current_shift()


func _finish_current_shift() -> void:
	# Mini Vacuum Drone: auto-sweeps leftover light capsules at shift end (only once per shift)
	var vac_lv: int = get_upgrade_level("mini_vacuum")
	var vac_coins: float = 0.0
	if vac_lv > 0 and not double_or_nothing_used:
		var swept: int = vac_lv * 2
		var tdef: Dictionary = CabinetTierData.get_tier(current_tier)
		vac_coins = roundf(float(swept) * 12.0 * float(tdef.get("value_scale", 1.0)) * get_coin_payout_mult())
		coins += vac_coins
		lifetime_coins += vac_coins
		run_coins += vac_coins
		shift_coins_earned += vac_coins

	# Step 5: Roll 3 Physics Synergy Modules once per shift end (preserved across Double-or-Nothing)
	if pending_synergy_choices.is_empty():
		pending_synergy_choices = SynergyModuleData.roll_choices(rng, 3)

	var summary: Dictionary = {
		"shift_number": shift_number,
		"captures": shift_captures,
		"misses": shift_misses,
		"coins_earned": shift_coins_earned,
		"scrap_earned": shift_scrap_earned,
		"vacuum_coins": vac_coins,
		"passive_cps": get_passive_cps(),
		"pending_tokens": get_pending_prestige_tokens(),
		"can_double_or_nothing": can_start_double_or_nothing(),
		"double_stake": roundf(shift_coins_earned),
		"double_loss": get_double_or_nothing_loss_preview(),
		"double_est_success_pct": get_double_or_nothing_est_success_pct(),
		"double_outcome": double_or_nothing_outcome,
		"double_delta": double_or_nothing_delta,
		"synergy_choices": pending_synergy_choices.duplicate(),
		"selected_synergy": selected_next_synergy_id,
	}
	save_now()
	is_shift_summary_open = true
	EventBus.shift_summary_requested.emit(summary)


func select_next_synergy(mod_id: String) -> bool:
	if mod_id == "":
		selected_next_synergy_id = ""
		AudioManager.play_sfx("joystick_click", 0.92, -4.0)
		return true
	if not pending_synergy_choices.has(mod_id):
		return false
	selected_next_synergy_id = mod_id
	AudioManager.play_sfx("joystick_click", 1.12, -3.0)
	return true


func start_new_shift(increment_num: bool = true) -> void:
	if increment_num:
		shift_number += 1
	active_synergy_id = selected_next_synergy_id
	selected_next_synergy_id = ""
	pending_synergy_choices.clear()
	energy_left = get_max_energy()
	shift_coins_earned = 0.0
	shift_scrap_earned = 0
	shift_captures = 0
	shift_misses = 0
	consecutive_captures = 0
	avalanche_count = 0
	avalanche_timer = 0.0
	double_or_nothing_active = false
	double_or_nothing_used = false
	double_or_nothing_stake = 0.0
	double_or_nothing_outcome = ""
	double_or_nothing_delta = 0.0
	is_shift_summary_open = false
	if active_synergy_id == "fever_capacitor" and not fever_active:
		add_fever_charge(45.0, false)
	if active_synergy_id != "":
		var mdef: Dictionary = SynergyModuleData.get_module(active_synergy_id)
		if not mdef.is_empty():
			EventBus.toast_requested.emit("★ 시너지 모듈 장착: %s" % String(mdef["name"]), Color(String(mdef["color"])))
	EventBus.mods_changed.emit()
	EventBus.shift_state_changed.emit()
	EventBus.resources_changed.emit()


# --- Cabinet Tier Unlocking & Switching ---

func is_tier_unlocked(tier_id: int) -> bool:
	return unlocked_tiers.has(tier_id)


func can_unlock_tier(tier_id: int) -> bool:
	if is_tier_unlocked(tier_id):
		return false
	var tdef: Dictionary = CabinetTierData.get_tier(tier_id)
	return coins >= float(tdef.get("unlock_coins", 0.0)) and scrap >= int(tdef.get("unlock_scrap", 0))


func unlock_or_select_tier(tier_id: int) -> bool:
	if is_tier_unlocked(tier_id):
		if current_tier != tier_id:
			current_tier = tier_id
			EventBus.cabinet_tier_changed.emit(tier_id)
			save_now()
		return true
	if not can_unlock_tier(tier_id):
		return false
	var tdef: Dictionary = CabinetTierData.get_tier(tier_id)
	coins = maxf(0.0, coins - float(tdef.get("unlock_coins", 0.0)))
	scrap = maxi(0, scrap - int(tdef.get("unlock_scrap", 0)))
	unlocked_tiers.append(tier_id)
	current_tier = tier_id
	EventBus.resources_changed.emit()
	EventBus.cabinet_tier_changed.emit(tier_id)
	save_now()
	return true


func set_auto_claw_enabled(enabled: bool) -> void:
	if enabled and get_upgrade_level("auto_claw_ai") <= 0:
		return
	if auto_claw_enabled == enabled:
		return
	auto_claw_enabled = enabled
	EventBus.auto_claw_toggled.emit(auto_claw_enabled)


# --- Trophy Shelf Sorting (Auto-equip highest CPS trophies up to shelf capacity) ---

func _refresh_displayed_trophies() -> void:
	var candidates: Array[Dictionary] = []
	for pid in trophy_collection.keys():
		var pdef: Dictionary = PrizeCatalog.PRIZES.get(pid, {})
		var rec: Dictionary = trophy_collection[pid]
		var vmult: float = float(PrizeCatalog.VARIANT_MULTS.get(String(rec.get("best_variant", "normal")), 1.0))
		var score: float = float(pdef.get("base_cps", 0.5)) * vmult
		candidates.append({"id": String(pid), "score": score})
	candidates.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return float(a["score"]) > float(b["score"])
	)
	displayed_trophies.clear()
	var cap: int = get_trophy_shelf_capacity()
	for i in range(mini(cap, candidates.size())):
		displayed_trophies.append(String(candidates[i]["id"]))


func _variant_rank(v: String) -> int:
	match v:
		"holo": return 2
		"gold": return 1
		_: return 0


# --- Step 6: Offline Passive Earnings ---

func compute_offline_earnings(last_unix: int, now_unix: int) -> Dictionary:
	if last_unix <= 0 or now_unix <= last_unix:
		return {}
	var raw_elapsed: int = now_unix - last_unix
	if raw_elapsed < OFFLINE_MIN_SEC:
		return {}
	var capped: bool = raw_elapsed > OFFLINE_MAX_SEC
	var elapsed: int = mini(raw_elapsed, OFFLINE_MAX_SEC)
	var cps: float = get_passive_cps()
	if cps <= 0.0:
		return {}
	var has_auto: bool = get_upgrade_level("auto_claw_ai") >= 1
	var eff: float = (OFFLINE_AUTO_EFFICIENCY if has_auto else OFFLINE_EFFICIENCY) + (0.05 if get_mastery_level("captures") >= 2 else 0.0)
	var earned: float = roundf(cps * float(elapsed) * eff)
	if earned < 1.0:
		return {}
	return {
		"elapsed_sec": elapsed,
		"cps": cps,
		"efficiency": eff,
		"has_auto_bonus": has_auto,
		"coins_earned": earned,
		"capped": capped,
	}


func claim_offline_earnings() -> float:
	if pending_offline_report.is_empty():
		return 0.0
	var earned: float = float(pending_offline_report.get("coins_earned", 0.0))
	pending_offline_report.clear()
	if earned <= 0.0:
		return 0.0
	coins += earned
	lifetime_coins += earned
	run_coins += earned
	SaveManager.meta["lifetime_coins"] = lifetime_coins
	AudioManager.play_sfx("jackpot", 1.08, -1.0)
	EventBus.resources_changed.emit()
	EventBus.toast_requested.emit("★ 오프라인 진열장 수익 +%d 코인 수령 완료!" % int(earned), Color("#fde047"))
	save_now()
	return earned


# --- Achievements & Milestones ---

func has_milestone(mid: String) -> bool:
	return unlocked_milestones.has(mid)


func unlock_milestone(mid: String) -> bool:
	if unlocked_milestones.has(mid):
		return false
	var mdef: Dictionary = MilestoneData.get_milestone(mid)
	if mdef.is_empty():
		return false
	unlocked_milestones.append(mid)
	var rc: float = float(mdef.get("reward_coins", 0))
	var rs: int = int(mdef.get("reward_scrap", 0))
	var rt: int = int(mdef.get("reward_tokens", 0))
	if rc > 0.0:
		coins += rc
		lifetime_coins += rc
		run_coins += rc
		SaveManager.meta["lifetime_coins"] = lifetime_coins
	if rs > 0:
		scrap += rs
	if rt > 0:
		golden_tokens += rt
	AudioManager.play_sfx("cascade_chime", 1.16, -2.0)
	EventBus.milestone_unlocked.emit(mid, mdef)
	EventBus.resources_changed.emit()
	return true


func _check_capture_milestones(variant: String) -> void:
	unlock_milestone("first_capture")
	if variant == "gold" or variant == "holo":
		unlock_milestone("first_gold")
	if variant == "holo":
		unlock_milestone("first_holo")
	if consecutive_captures >= 3:
		unlock_milestone("combo_3")
	if consecutive_captures >= 5:
		unlock_milestone("combo_5")
	if avalanche_count >= 2:
		unlock_milestone("first_avalanche")
	if trophy_collection.size() >= 5:
		unlock_milestone("collection_5")
	if trophy_collection.size() >= 10:
		unlock_milestone("collection_10")


# --- Serialization ---

func to_dict() -> Dictionary:
	return {
		"coins": coins,
		"scrap": scrap,
		"lifetime_coins": lifetime_coins,
		"run_coins": run_coins,
		"golden_tokens": golden_tokens,
		"prestige_count": prestige_count,
		"prestige_levels": prestige_levels.duplicate(true),
		"shift_number": shift_number,
		"energy_left": energy_left,
		"current_tier": current_tier,
		"unlocked_tiers": unlocked_tiers.duplicate(),
		"upgrade_levels": upgrade_levels.duplicate(true),
		"trophy_collection": trophy_collection.duplicate(true),
		"auto_claw_enabled": auto_claw_enabled,
		"pity_counter": pity_counter,
		"active_synergy_id": active_synergy_id,
		"mastery_perfects": mastery_perfects,
		"mastery_avalanches": mastery_avalanches,
		"mastery_captures": mastery_captures,
		"best_near_miss_cm": best_near_miss_cm,
		"unlocked_evolutions": unlocked_evolutions.duplicate(),
		"unlocked_milestones": unlocked_milestones.duplicate(),
		"vaults_cracked": vaults_cracked,
		"vault_token_claimed_tiers": vault_token_claimed_tiers.duplicate(),
		"last_saved_unix": int(Time.get_unix_time_from_system()),
	}


func from_dict(d: Dictionary) -> void:
	coins = float(d.get("coins", 0.0))
	scrap = int(d.get("scrap", 0))
	lifetime_coins = float(d.get("lifetime_coins", 0.0))
	run_coins = float(d.get("run_coins", lifetime_coins))
	golden_tokens = int(d.get("golden_tokens", 0))
	prestige_count = int(d.get("prestige_count", 0))
	prestige_levels = (d.get("prestige_levels", {}) as Dictionary).duplicate(true)
	shift_number = maxi(1, int(d.get("shift_number", 1)))
	upgrade_levels = (d.get("upgrade_levels", {}) as Dictionary).duplicate(true)
	trophy_collection.clear()
	var raw_tc: Dictionary = d.get("trophy_collection", {}) as Dictionary
	for old_pid in raw_tc.keys():
		var new_pid: String = PrizeCatalog.migrate_prize_id(String(old_pid))
		var rec: Dictionary = (raw_tc[old_pid] as Dictionary).duplicate(true)
		if trophy_collection.has(new_pid):
			var ex: Dictionary = trophy_collection[new_pid]
			ex["count"] = int(ex.get("count", 0)) + int(rec.get("count", 0))
			if _variant_rank(String(rec.get("best_variant", "normal"))) > _variant_rank(String(ex.get("best_variant", "normal"))):
				ex["best_variant"] = rec.get("best_variant", "normal")
			trophy_collection[new_pid] = ex
		else:
			trophy_collection[new_pid] = rec
	mastery_perfects = maxi(0, int(d.get("mastery_perfects", 0)))
	mastery_avalanches = maxi(0, int(d.get("mastery_avalanches", 0)))
	mastery_captures = maxi(0, int(d.get("mastery_captures", 0)))
	best_near_miss_cm = maxi(0, int(d.get("best_near_miss_cm", 0)))
	vaults_cracked = maxi(0, int(d.get("vaults_cracked", 0)))
	vault_token_claimed_tiers.clear()
	var raw_vt: Array = d.get("vault_token_claimed_tiers", [])
	for vt in raw_vt:
		var ti: int = int(vt)
		if not vault_token_claimed_tiers.has(ti):
			vault_token_claimed_tiers.append(ti)
	unlocked_evolutions.clear()
	var raw_evos: Array = d.get("unlocked_evolutions", [])
	for ev in raw_evos:
		var ev_s: String = String(ev)
		if ClawEvolutionData.EVOLUTIONS.has(ev_s) and not unlocked_evolutions.has(ev_s):
			unlocked_evolutions.append(ev_s)
	unlocked_milestones.clear()
	var raw_ms: Array = d.get("unlocked_milestones", [])
	for ms in raw_ms:
		var ms_s: String = String(ms)
		if MilestoneData.MILESTONES.has(ms_s) and not unlocked_milestones.has(ms_s):
			unlocked_milestones.append(ms_s)
	pity_counter = clampi(int(d.get("pity_counter", 0)), 0, PITY_THRESHOLD - 1)
	var raw_syn: String = String(d.get("active_synergy_id", ""))
	active_synergy_id = raw_syn if SynergyModuleData.MODULES.has(raw_syn) else ""
	current_tier = int(d.get("current_tier", 1))
	unlocked_tiers.clear()
	var raw_tiers: Array = d.get("unlocked_tiers", [1])
	for t in raw_tiers:
		unlocked_tiers.append(int(t))
	if not unlocked_tiers.has(1):
		unlocked_tiers.append(1)
	energy_left = clampi(int(d.get("energy_left", get_max_energy())), 0, get_max_energy())
	if energy_left <= 0:
		energy_left = get_max_energy()
	auto_claw_enabled = bool(d.get("auto_claw_enabled", false)) and get_upgrade_level("auto_claw_ai") >= 1
	_refresh_displayed_trophies()
	var last_unix: int = int(d.get("last_saved_unix", 0))
	pending_offline_report = compute_offline_earnings(last_unix, int(Time.get_unix_time_from_system()))
	if not pending_offline_report.is_empty():
		EventBus.offline_earnings_ready.emit(pending_offline_report)


func save_now() -> void:
	SaveManager.save_game(to_dict())
