class_name PrizeCatalog
extends RefCounted

## Inclawmental 3D Figurine & Capsule Shell Catalog.
## Reuses all 13 verified 3D GLB models from res://assets/capsule_lod/ across 3 playable tiers.
## Phase 3 adds 2 specialty physics shells: gold_bullion (heavy high-payout ingot box) & bouncy_orb (chain ricochet).

const CAPSULE_PHYSICS: Dictionary = {
	"plush_box": {
		"label": "적층 봉제 박스",
		"mass": 0.52,
		"friction": 0.86,
		"bounce": 0.05,
		"radius": 0.19,
		"is_box": true,
		"box_size": Vector3(0.34, 0.28, 0.34),
		"magnetic": false,
		"ring_loop": false,
		"scrap_chance": 0.10,
		"value_mult": 1.50,
	},
	"gold_bullion": {
		"label": "황금 주괴 블록",
		"mass": 1.85,
		"friction": 0.72,
		"bounce": 0.04,
		"radius": 0.19,
		"is_box": true,
		"box_size": Vector3(0.32, 0.22, 0.32),
		"magnetic": true,
		"ring_loop": false,
		"scrap_chance": 0.65,
		"value_mult": 4.20,
	},
	"bouncy_orb": {
		"label": "연쇄 탄성 구체",
		"mass": 0.40,
		"friction": 0.38,
		"bounce": 0.62,
		"radius": 0.185,
		"is_box": false,
		"magnetic": false,
		"ring_loop": false,
		"scrap_chance": 0.15,
		"value_mult": 1.75,
	},
	"capsule_standard": {
		"label": "표준 봉제 캡슐",
		"mass": 0.45,
		"friction": 0.62,
		"bounce": 0.12,
		"radius": 0.19,
		"magnetic": false,
		"ring_loop": false,
		"scrap_chance": 0.0,
		"value_mult": 1.0,
	},
	"capsule_ring": {
		"label": "황동 고리 캡슐",
		"mass": 0.65,
		"friction": 0.56,
		"bounce": 0.14,
		"radius": 0.19,
		"magnetic": false,
		"ring_loop": true,
		"scrap_chance": 0.15,
		"value_mult": 1.35,
	},
	"capsule_metal_hex": {
		"label": "주철 육각 크레이트",
		"mass": 1.55,
		"friction": 0.48,
		"bounce": 0.08,
		"radius": 0.21,
		"magnetic": true,
		"ring_loop": false,
		"scrap_chance": 0.85,
		"value_mult": 2.40,
	},
	"capsule_tumbler": {
		"label": "편심 자성 텀블러",
		"mass": 2.25,
		"friction": 0.26,
		"bounce": 0.22,
		"radius": 0.20,
		"magnetic": true,
		"ring_loop": false,
		"scrap_chance": 1.0,
		"value_mult": 3.40,
	},
}

const PRIZES: Dictionary = {
	# T1 Plush Bin Figurines (Light, Friendly, Starter Collection)
	"hero_warrior": {
		"name": "철갑 기사 피규어",
		"tier": 1,
		"rarity": "common",
		"base_coins": 12.0,
		"base_cps": 0.6,
		"buff_type": "torque_pct",
		"buff_val": 0.05,
		"buff_label": "모터 토크 +5%",
		"color": Color("#38bdf8"),
		"glb": "res://assets/capsule_lod/hero_warrior.glb",
	},
	"hero_archer": {
		"name": "숲의 궁수 피규어",
		"tier": 1,
		"rarity": "common",
		"base_coins": 14.0,
		"base_cps": 0.7,
		"buff_type": "speed_pct",
		"buff_val": 0.05,
		"buff_label": "트롤리 속도 +5%",
		"color": Color("#4ade80"),
		"glb": "res://assets/capsule_lod/hero_archer.glb",
	},
	"hero_mage": {
		"name": "아케인 마법사 피규어",
		"tier": 1,
		"rarity": "rare",
		"base_coins": 24.0,
		"base_cps": 1.3,
		"buff_type": "magnet_pct",
		"buff_val": 0.08,
		"buff_label": "자석 반경 +8%",
		"color": Color("#c084fc"),
		"glb": "res://assets/capsule_lod/hero_mage.glb",
	},
	"enemy_dust": {
		"name": "먼지 뭉치 인형",
		"tier": 1,
		"rarity": "common",
		"base_coins": 10.0,
		"base_cps": 0.45,
		"buff_type": "coin_pct",
		"buff_val": 0.04,
		"buff_label": "추출 코인 +4%",
		"color": Color("#94a3b8"),
		"glb": "res://assets/capsule_lod/enemy_dust.glb",
	},
	"enemy_mold": {
		"name": "이끼 슬라임 인형",
		"tier": 1,
		"rarity": "common",
		"base_coins": 11.0,
		"base_cps": 0.5,
		"buff_type": "friction_pct",
		"buff_val": 0.05,
		"buff_label": "발톱 마찰 +5%",
		"color": Color("#86efac"),
		"glb": "res://assets/capsule_lod/enemy_mold.glb",
	},

	# T2 Weighted Crates Figurines (Medium-Heavy, Scrap & High Value)
	"hero_spearman": {
		"name": "강철 창병 피규어",
		"tier": 2,
		"rarity": "common",
		"base_coins": 36.0,
		"base_cps": 2.2,
		"buff_type": "torque_pct",
		"buff_val": 0.08,
		"buff_label": "모터 토크 +8%",
		"color": Color("#60a5fa"),
		"glb": "res://assets/capsule_lod/hero_spearman.glb",
	},
	"hero_duelist": {
		"name": "쌍검 결투사 피규어",
		"tier": 2,
		"rarity": "rare",
		"base_coins": 54.0,
		"base_cps": 3.5,
		"buff_type": "speed_pct",
		"buff_val": 0.08,
		"buff_label": "트롤리 속도 +8%",
		"color": Color("#fb7185"),
		"glb": "res://assets/capsule_lod/hero_duelist.glb",
	},
	"enemy_screw": {
		"name": "주철 볼트 골렘",
		"tier": 2,
		"rarity": "common",
		"base_coins": 40.0,
		"base_cps": 2.4,
		"buff_type": "scrap_pct",
		"buff_val": 0.12,
		"buff_label": "고철 획득 +12%",
		"color": Color("#f59e0b"),
		"glb": "res://assets/capsule_lod/enemy_screw.glb",
	},
	"enemy_vac": {
		"name": "미니 진공 봇",
		"tier": 2,
		"rarity": "rare",
		"base_coins": 62.0,
		"base_cps": 4.0,
		"buff_type": "cps_pct",
		"buff_val": 0.10,
		"buff_label": "진열장 수익 +10%",
		"color": Color("#22d3ee"),
		"glb": "res://assets/capsule_lod/enemy_vac.glb",
	},

	# T3 Magnetic Vault Figurines (Heavy, Magnetic, Jackpot Tier)
	"hero_cavalry": {
		"name": "중장 기병 피규어",
		"tier": 3,
		"rarity": "rare",
		"base_coins": 120.0,
		"base_cps": 8.5,
		"buff_type": "torque_pct",
		"buff_val": 0.12,
		"buff_label": "모터 토크 +12%",
		"color": Color("#fbbf24"),
		"glb": "res://assets/capsule_lod/hero_cavalry.glb",
	},
	"enemy_collector": {
		"name": "자성 수집가 드론",
		"tier": 3,
		"rarity": "rare",
		"base_coins": 145.0,
		"base_cps": 10.0,
		"buff_type": "magnet_pct",
		"buff_val": 0.15,
		"buff_label": "자석 반경 +15%",
		"color": Color("#a855f7"),
		"glb": "res://assets/capsule_lod/enemy_collector.glb",
	},
	"boss_red_stamp": {
		"name": "크림슨 스탬프 코어",
		"tier": 3,
		"rarity": "epic",
		"base_coins": 260.0,
		"base_cps": 18.0,
		"buff_type": "coin_pct",
		"buff_val": 0.15,
		"buff_label": "추출 코인 +15%",
		"color": Color("#ef4444"),
		"glb": "res://assets/capsule_lod/boss_red_stamp.glb",
	},
	"boss_shred_roller": {
		"name": "슈레드 롤러 타이탄",
		"tier": 3,
		"rarity": "epic",
		"base_coins": 320.0,
		"base_cps": 24.0,
		"buff_type": "cps_pct",
		"buff_val": 0.18,
		"buff_label": "진열장 수익 +18%",
		"color": Color("#f97316"),
		"glb": "res://assets/capsule_lod/boss_shred_roller.glb",
	},
}

const VARIANT_MULTS: Dictionary = {
	"normal": 1.0,
	"gold": 3.0,
	"holo": 6.0,
}


static func get_prizes_for_tier(tier_id: int) -> Array[String]:
	var out: Array[String] = []
	for pid in PRIZES.keys():
		var p: Dictionary = PRIZES[pid]
		if int(p.get("tier", 1)) <= tier_id:
			out.append(String(pid))
	return out


static func get_native_prizes_for_tier(tier_id: int) -> Array[String]:
	var out: Array[String] = []
	for pid in PRIZES.keys():
		var p: Dictionary = PRIZES[pid]
		if int(p.get("tier", 1)) == tier_id:
			out.append(String(pid))
	return out
