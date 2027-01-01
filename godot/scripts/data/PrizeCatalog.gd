class_name PrizeCatalog
extends RefCounted

## inCLAWmental v4.0 Collectible Catalog: 7 Physics Shells × 15 Clockwork Curios & Mascots.
## Every prize silhouette visually communicates its Trophy Shelf passive buff (all 7 buff types wired).
## Includes Tier 5/5 Set Bonuses and Legacy Save ID migration map.

const CAPSULE_PHYSICS: Dictionary = {
	"plush_box": {
		"label": "적층 아크릴 박스",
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
	"vault_heavy": {
		"label": "초중량 황금 금고",
		"mass": 2.20,
		"friction": 0.78,
		"bounce": 0.03,
		"radius": 0.22,
		"is_box": true,
		"box_size": Vector3(0.42, 0.34, 0.36),
		"magnetic": true,
		"ring_loop": false,
		"scrap_chance": 1.0,
		"value_mult": 5.0,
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
		"label": "연쇄 탄성 오브",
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
		"label": "표준 유리 캡슐",
		"mass": 0.45,
		"friction": 0.62,
		"bounce": 0.12,
		"radius": 0.19,
		"is_box": false,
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
		"is_box": false,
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
		"is_box": false,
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
		"is_box": false,
		"magnetic": true,
		"ring_loop": false,
		"scrap_chance": 1.0,
		"value_mult": 3.40,
	},
}

const PRIZES: Dictionary = {
	# T1 Workshop Curios (5)
	"brass_gear": {
		"name": "황동 태엽 톱니",
		"tier": 1,
		"rarity": "common",
		"base_coins": 12.0,
		"base_cps": 0.6,
		"buff_type": "torque_pct",
		"buff_val": 0.05,
		"buff_label": "모터 토크 +5%",
		"color": Color("#d4a84f"),
	},
	"vintage_dice": {
		"name": "빈티지 주사위",
		"tier": 1,
		"rarity": "common",
		"base_coins": 10.0,
		"base_cps": 0.5,
		"buff_type": "coin_pct",
		"buff_val": 0.04,
		"buff_label": "추출 코인 +4%",
		"color": Color("#e2e8f0"),
	},
	"velvet_duck": {
		"name": "벨벳 고무 오리",
		"tier": 1,
		"rarity": "common",
		"base_coins": 11.0,
		"base_cps": 0.5,
		"buff_type": "friction_pct",
		"buff_val": 0.05,
		"buff_label": "발톱 마찰 +5%",
		"color": Color("#facc15"),
	},
	"pocket_compass": {
		"name": "미니 황동 나침반",
		"tier": 1,
		"rarity": "common",
		"base_coins": 14.0,
		"base_cps": 0.7,
		"buff_type": "speed_pct",
		"buff_val": 0.05,
		"buff_label": "트롤리 속도 +5%",
		"color": Color("#38bdf8"),
	},
	"clockwork_cat": {
		"name": "태엽 복고양이",
		"tier": 1,
		"rarity": "rare",
		"base_coins": 24.0,
		"base_cps": 1.3,
		"buff_type": "magnet_pct",
		"buff_val": 0.08,
		"buff_label": "자석 반경 +8%",
		"color": Color("#f472b6"),
	},

	# T2 Clockmaker Relics (5)
	"iron_bear": {
		"name": "주철 태엽 곰인형",
		"tier": 2,
		"rarity": "common",
		"base_coins": 36.0,
		"base_cps": 2.2,
		"buff_type": "torque_pct",
		"buff_val": 0.08,
		"buff_label": "모터 토크 +8%",
		"color": Color("#92400e"),
	},
	"brass_watch": {
		"name": "황동 회중시계",
		"tier": 2,
		"rarity": "rare",
		"base_coins": 54.0,
		"base_cps": 3.5,
		"buff_type": "speed_pct",
		"buff_val": 0.08,
		"buff_label": "트롤리 속도 +8%",
		"color": Color("#f59e0b"),
	},
	"bolt_bot": {
		"name": "볼트 톱니 로봇",
		"tier": 2,
		"rarity": "common",
		"base_coins": 40.0,
		"base_cps": 2.4,
		"buff_type": "scrap_pct",
		"buff_val": 0.12,
		"buff_label": "고철 획득 +12%",
		"color": Color("#60a5fa"),
	},
	"glass_hourglass": {
		"name": "유리 모래시계",
		"tier": 2,
		"rarity": "rare",
		"base_coins": 62.0,
		"base_cps": 4.0,
		"buff_type": "cps_pct",
		"buff_val": 0.10,
		"buff_label": "진열장 수익 +10%",
		"color": Color("#22d3ee"),
	},
	"cut_ruby": {
		"name": "컷팅 루비 원석",
		"tier": 2,
		"rarity": "rare",
		"base_coins": 78.0,
		"base_cps": 4.8,
		"buff_type": "friction_pct",
		"buff_val": 0.08,
		"buff_label": "발톱 마찰 +8%",
		"color": Color("#f43f5e"),
	},

	# T3 Royal Astral Vault (5)
	"golden_owl": {
		"name": "황금 태엽 올빼미",
		"tier": 3,
		"rarity": "rare",
		"base_coins": 120.0,
		"base_cps": 8.5,
		"buff_type": "torque_pct",
		"buff_val": 0.12,
		"buff_label": "모터 토크 +12%",
		"color": Color("#fbbf24"),
	},
	"mini_astrolabe": {
		"name": "미니 아스트롤라베",
		"tier": 3,
		"rarity": "rare",
		"base_coins": 145.0,
		"base_cps": 10.0,
		"buff_type": "magnet_pct",
		"buff_val": 0.15,
		"buff_label": "자석 반경 +15%",
		"color": Color("#a855f7"),
	},
	"star_prism": {
		"name": "별자리 프리즘 구체",
		"tier": 3,
		"rarity": "epic",
		"base_coins": 210.0,
		"base_cps": 14.0,
		"buff_type": "scrap_pct",
		"buff_val": 0.20,
		"buff_label": "고철 획득 +20%",
		"color": Color("#38bdf8"),
	},
	"royal_crown": {
		"name": "황실 황금 왕관",
		"tier": 3,
		"rarity": "epic",
		"base_coins": 260.0,
		"base_cps": 18.0,
		"buff_type": "coin_pct",
		"buff_val": 0.15,
		"buff_label": "추출 코인 +15%",
		"color": Color("#ef4444"),
	},
	"astral_clock": {
		"name": "전설의 천문시계",
		"tier": 3,
		"rarity": "legendary",
		"base_coins": 340.0,
		"base_cps": 26.0,
		"buff_type": "cps_pct",
		"buff_val": 0.18,
		"buff_label": "진열장 수익 +18%",
		"color": Color("#fde047"),
	},
}

const TIER_SET_BONUSES: Dictionary = {
	1: {
		"name": "공방 입문 세트",
		"desc": "전체 인양력 +15% & 툭 치기 반경 +15%",
	},
	2: {
		"name": "시계장인 유물 세트",
		"desc": "고철 획득 +25% & 눈사태 연쇄 시간 +0.8초",
	},
	3: {
		"name": "황실 천문 컬렉션",
		"desc": "추출 코인 x1.35 & 환생 황금 토큰 +2 영구 가산",
	},
}

const LEGACY_ID_MAP: Dictionary = {
	"hero_warrior": "brass_gear",
	"hero_archer": "pocket_compass",
	"hero_mage": "clockwork_cat",
	"enemy_dust": "vintage_dice",
	"enemy_mold": "velvet_duck",
	"hero_spearman": "iron_bear",
	"hero_duelist": "brass_watch",
	"enemy_screw": "bolt_bot",
	"enemy_vac": "glass_hourglass",
	"hero_cavalry": "golden_owl",
	"enemy_collector": "mini_astrolabe",
	"boss_red_stamp": "royal_crown",
	"boss_shred_roller": "astral_clock",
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


static func migrate_prize_id(old_id: String) -> String:
	if PRIZES.has(old_id):
		return old_id
	if LEGACY_ID_MAP.has(old_id):
		return String(LEGACY_ID_MAP[old_id])
	return "brass_gear"
