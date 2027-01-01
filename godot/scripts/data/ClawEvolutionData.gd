class_name ClawEvolutionData
extends RefCounted

## Pillar 1 (#06 Weapon Evolution): 3 Claw Evolution Recipes.
## Combining two complementary upgrades at threshold levels unlocks a visible behavioral transformation.
## Strictly Galmuri11-safe glyphs only.

const EVOLUTIONS: Dictionary = {
	"tesla_arc_claw": {
		"id": "tesla_arc_claw",
		"name": "테슬라 아크 집게",
		"short_name": "테슬라 아크",
		"req_a": "magnet_coil",
		"req_a_lv": 2,
		"req_b": "hydraulic_boost",
		"req_b_lv": 2,
		"desc": "자력 반경 +65% · 주변 비자성 캡슐까지 동시 전기 흡착 (멀티 그래플)",
		"color": "#38bdf8",
	},
	"seismic_crusher_claw": {
		"id": "seismic_crusher_claw",
		"name": "지진 분쇄 집게",
		"short_name": "지진 분쇄",
		"req_a": "landing_shockwave",
		"req_a_lv": 2,
		"req_b": "nudge_sweeper",
		"req_b_lv": 2,
		"desc": "착지 시 자동 지진 충격파로 주변 캡슐을 슈트 방향으로 강하게 밀어냄 (넛지 +40%)",
		"color": "#fb923c",
	},
	"midas_alchemy_claw": {
		"id": "midas_alchemy_claw",
		"name": "황금 연금술 집게",
		"short_name": "황금 연금술",
		"req_a": "coin_multiplier",
		"req_a_lv": 3,
		"req_b": "scrap_extractor",
		"req_b_lv": 2,
		"desc": "일반 캡슐 추출 시 35% 확률로 골드 변이 승격 · 골드/홀로 코인 +25%",
		"color": "#fde047",
	},
}


static func get_evolution(evo_id: String) -> Dictionary:
	return EVOLUTIONS.get(evo_id, {})


static func get_all_ids() -> Array[String]:
	var out: Array[String] = []
	for k in EVOLUTIONS.keys():
		out.append(String(k))
	return out


static func get_recipes_for_upgrade(upgrade_id: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for evo_id in EVOLUTIONS.keys():
		var e: Dictionary = EVOLUTIONS[evo_id]
		if String(e["req_a"]) == upgrade_id or String(e["req_b"]) == upgrade_id:
			out.append(e)
	return out
