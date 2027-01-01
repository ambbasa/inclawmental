class_name CabinetTierData
extends RefCounted

## T1 ~ T3 Cabinet Tier Definitions for Inclawmental.
## Each tier changes physical mass ranges, capsule shell distributions, lighting tint, and resource yields.

const TIERS: Dictionary = {
	1: {
		"id": 1,
		"name": "T1 봉제 인형 통",
		"short_name": "T1 봉제 통",
		"subtitle": "가벼운 캡슐 · 기본 토크 학습",
		"unlock_coins": 0.0,
		"unlock_scrap": 0,
		"mass_scale": 1.0,
		"value_scale": 1.0,
		"accent": Color("#22d3ee"),
		"low_voltage_chance": 0.12,
		"shell_weights": {
			"plush_box": 0.34,
			"gold_bullion": 0.06,
			"bouncy_orb": 0.08,
			"capsule_standard": 0.34,
			"capsule_ring": 0.18,
			"capsule_metal_hex": 0.0,
			"capsule_tumbler": 0.0,
		},
		"scrap_yield": 0,
		"coil_yield": 0,
		"recommended_capacity_kg": 0.8,
	},
	2: {
		"id": 2,
		"name": "T2 주철 크레이트 통",
		"short_name": "T2 주철 통",
		"subtitle": "무거운 주철·황금 주괴 · 고철 추출 & 과부하 스파크",
		"unlock_coins": 650.0,
		"unlock_scrap": 0,
		"mass_scale": 1.25,
		"value_scale": 1.35,
		"accent": Color("#f59e0b"),
		"low_voltage_chance": 0.18,
		"shell_weights": {
			"plush_box": 0.22,
			"gold_bullion": 0.10,
			"bouncy_orb": 0.08,
			"capsule_standard": 0.10,
			"capsule_ring": 0.13,
			"capsule_metal_hex": 0.26,
			"capsule_tumbler": 0.11,
		},
		"scrap_yield": 2,
		"coil_yield": 0,
		"recommended_capacity_kg": 2.0,
	},
	3: {
		"id": 3,
		"name": "T3 자성 금고",
		"short_name": "T3 자성 금고",
		"subtitle": "초중량 자성 코어 · 황금 주괴 & 전자석 특화",
		"unlock_coins": 6500.0,
		"unlock_scrap": 30,
		"mass_scale": 1.65,
		"value_scale": 1.80,
		"accent": Color("#c084fc"),
		"low_voltage_chance": 0.24,
		"shell_weights": {
			"plush_box": 0.14,
			"gold_bullion": 0.14,
			"bouncy_orb": 0.08,
			"capsule_standard": 0.04,
			"capsule_ring": 0.08,
			"capsule_metal_hex": 0.30,
			"capsule_tumbler": 0.22,
		},
		"scrap_yield": 5,
		"coil_yield": 2,
		"recommended_capacity_kg": 3.8,
	},
}


static func get_tier(tier_id: int) -> Dictionary:
	if TIERS.has(tier_id):
		return TIERS[tier_id]
	return TIERS[1]


static func pick_shell_key(tier_id: int, rng: RandomNumberGenerator) -> String:
	var t: Dictionary = get_tier(tier_id)
	var weights: Dictionary = t.get("shell_weights", {})
	var roll: float = rng.randf()
	var acc: float = 0.0
	for k in ["plush_box", "gold_bullion", "bouncy_orb", "capsule_standard", "capsule_ring", "capsule_metal_hex", "capsule_tumbler"]:
		acc += float(weights.get(k, 0.0))
		if roll <= acc:
			return k
	return "capsule_standard"
