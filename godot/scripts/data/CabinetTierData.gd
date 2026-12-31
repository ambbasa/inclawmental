class_name CabinetTierData
extends RefCounted

## T1 ~ T3 Cabinet Tier Definitions for Inclawmental Phase 1 Vertical Slice.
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
			"plush_box": 0.38,
			"capsule_standard": 0.40,
			"capsule_ring": 0.22,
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
		"subtitle": "무거운 주철 캡슐 · 고철 추출 & 과부하 스파크",
		"unlock_coins": 150.0,
		"unlock_scrap": 0,
		"mass_scale": 1.25,
		"value_scale": 2.2,
		"accent": Color("#f59e0b"),
		"low_voltage_chance": 0.18,
		"shell_weights": {
			"plush_box": 0.28,
			"capsule_standard": 0.12,
			"capsule_ring": 0.15,
			"capsule_metal_hex": 0.32,
			"capsule_tumbler": 0.13,
		},
		"scrap_yield": 2,
		"coil_yield": 0,
		"recommended_capacity_kg": 2.0,
	},
	3: {
		"id": 3,
		"name": "T3 자성 금고",
		"short_name": "T3 자성 금고",
		"subtitle": "초중량 자성 코어 · 전자석·트윈 클로 특화",
		"unlock_coins": 1200.0,
		"unlock_scrap": 15,
		"mass_scale": 1.65,
		"value_scale": 5.0,
		"accent": Color("#c084fc"),
		"low_voltage_chance": 0.24,
		"shell_weights": {
			"plush_box": 0.20,
			"capsule_standard": 0.05,
			"capsule_ring": 0.10,
			"capsule_metal_hex": 0.38,
			"capsule_tumbler": 0.27,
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
	for k in ["plush_box", "capsule_standard", "capsule_ring", "capsule_metal_hex", "capsule_tumbler"]:
		acc += float(weights.get(k, 0.0))
		if roll <= acc:
			return k
	return "capsule_standard"
