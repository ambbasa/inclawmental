class_name SynergyModuleData
extends RefCounted

## Shift-End Physics Synergy Modules (3-Pick-1 Roguelite Shift Buffs + Trade-Off Modules).
## Strictly Galmuri11-safe glyphs only (no unsupported emojis).

const MODULES: Dictionary = {
	"titan_hydraulic": {
		"id": "titan_hydraulic",
		"tag": "물리",
		"name": "타이탄 유압 부스트",
		"short_name": "타이탄 유압",
		"desc": "인양력 +45%\n집게 마찰 +35%",
		"color": "#f59e0b",
		"is_tradeoff": false,
	},
	"overclock_servo": {
		"id": "overclock_servo",
		"tag": "물리",
		"name": "오버클럭 서보",
		"short_name": "오버클럭 서보",
		"desc": "갠트리 속도 +40%\n교대 에너지 +3",
		"color": "#38bdf8",
		"is_tradeoff": false,
	},
	"magnet_vortex": {
		"id": "magnet_vortex",
		"tag": "물리",
		"name": "전자석 와류 코일",
		"short_name": "전자석 와류",
		"desc": "자력 반경 +55%\n저전압 슬립 차단",
		"color": "#818cf8",
		"is_tradeoff": false,
	},
	"seismic_nudge": {
		"id": "seismic_nudge",
		"tag": "연쇄",
		"name": "지진 충격파 넛지",
		"short_name": "지진 넛지",
		"desc": "넛지 충격 +70%\n눈사태 시간 +1.2s",
		"color": "#fb923c",
		"is_tradeoff": false,
	},
	"fever_capacitor": {
		"id": "fever_capacitor",
		"tag": "연쇄",
		"name": "피버 과충전 축전기",
		"short_name": "피버 축전기",
		"desc": "피버 충전 +50%\n시작 피버 +45%",
		"color": "#f43f5e",
		"is_tradeoff": false,
	},
	"avalanche_amp": {
		"id": "avalanche_amp",
		"tag": "연쇄",
		"name": "눈사태 연쇄 증폭기",
		"short_name": "눈사태 증폭",
		"desc": "2연쇄+ 배율 +0.7x\n유지 시간 +1.5s",
		"color": "#ec4899",
		"is_tradeoff": false,
	},
	"golden_lens": {
		"id": "golden_lens",
		"tag": "수익",
		"name": "황금 프리즘 렌즈",
		"short_name": "황금 렌즈",
		"desc": "골드/홀로 +12%\n추출 코인 +30%",
		"color": "#fde047",
		"is_tradeoff": false,
	},
	"scrap_furnace": {
		"id": "scrap_furnace",
		"tag": "수익",
		"name": "고철 정련 용광로",
		"short_name": "고철 용광로",
		"desc": "고철 획득 x2\n추출 코인 +25%",
		"color": "#a3e635",
		"is_tradeoff": false,
	},
	"vip_jackpot": {
		"id": "vip_jackpot",
		"tag": "수익",
		"name": "VIP 황금 배당 칩",
		"short_name": "VIP 배당 칩",
		"desc": "모든 코인 +35%\n(에너지 -1)",
		"color": "#facc15",
		"is_tradeoff": false,
	},
	# Trade-Off Modules (#16 Trade-Off Upgrades + Anti-Slop #004 Decision-Changing Rewards)
	"glass_claw": {
		"id": "glass_claw",
		"tag": "대가",
		"name": "유리 집게 모듈",
		"short_name": "[!] 유리 집게",
		"desc": "+ 모든 코인 x1.55\n- 인양력 -25%",
		"benefit": "+ 모든 코인 x1.55",
		"downside": "- 인양력 -25%",
		"color": "#fb7185",
		"is_tradeoff": true,
	},
	"overclock_turbine": {
		"id": "overclock_turbine",
		"tag": "대가",
		"name": "과충전 터빈 코어",
		"short_name": "[!] 과충전 터빈",
		"desc": "+ 속도 +45% · 피버 +50%\n- 교대 에너지 -2",
		"benefit": "+ 속도 +45% · 피버 +50%",
		"downside": "- 교대 에너지 -2",
		"color": "#f97316",
		"is_tradeoff": true,
	},
	"gilded_magnet": {
		"id": "gilded_magnet",
		"tag": "대가",
		"name": "황금 자석 도박 칩",
		"short_name": "[!] 황금 도박",
		"desc": "+ 골드/홀로 +14% · 코인 +35%\n- 고철 드롭 0",
		"benefit": "+ 골드/홀로 +14% · 코인 +35%",
		"downside": "- 고철 드롭 0",
		"color": "#eab308",
		"is_tradeoff": true,
	},
}

const TAG_POOLS: Dictionary = {
	"물리": ["titan_hydraulic", "overclock_servo", "magnet_vortex"],
	"연쇄": ["seismic_nudge", "fever_capacitor", "avalanche_amp"],
	"수익": ["golden_lens", "scrap_furnace", "vip_jackpot"],
	"대가": ["glass_claw", "overclock_turbine", "gilded_magnet"],
}


static func get_module(mod_id: String) -> Dictionary:
	return MODULES.get(mod_id, {})


static func is_tradeoff(mod_id: String) -> bool:
	var m: Dictionary = MODULES.get(mod_id, {})
	return bool(m.get("is_tradeoff", false))


static func roll_choices(rng: RandomNumberGenerator, count: int = 3) -> Array[String]:
	var result: Array[String] = []
	# Slot 1: 물리, Slot 2: 연쇄, Slot 3: 50% 대가(Trade-Off) / 50% 수익 for meaningful build tension
	var third_tag: String = "대가" if rng.randf() < 0.50 else "수익"
	var tags: Array[String] = ["물리", "연쇄", third_tag]
	for tag in tags:
		if result.size() >= count:
			break
		var pool: Array = TAG_POOLS[tag]
		if pool.size() > 0:
			var idx: int = rng.randi_range(0, pool.size() - 1)
			result.append(String(pool[idx]))
	return result
