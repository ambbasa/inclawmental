class_name SynergyModuleData
extends RefCounted

## Step 5: Shift-End Physics Synergy Modules (3-Pick-1 Roguelite Shift Buffs).
## Strictly Galmuri11-safe glyphs only (no unsupported emojis).

const MODULES: Dictionary = {
	"titan_hydraulic": {
		"id": "titan_hydraulic",
		"tag": "물리",
		"name": "타이탄 유압 부스트",
		"short_name": "타이탄 유압",
		"desc": "인양력 +45%\n집게 마찰 +35%",
		"color": "#f59e0b",
	},
	"overclock_servo": {
		"id": "overclock_servo",
		"tag": "물리",
		"name": "오버클럭 서보",
		"short_name": "오버클럭 서보",
		"desc": "갠트리 속도 +40%\n교대 에너지 +3",
		"color": "#38bdf8",
	},
	"magnet_vortex": {
		"id": "magnet_vortex",
		"tag": "물리",
		"name": "전자석 와류 코일",
		"short_name": "전자석 와류",
		"desc": "자력 반경 +55%\n저전압 슬립 차단",
		"color": "#818cf8",
	},
	"seismic_nudge": {
		"id": "seismic_nudge",
		"tag": "연쇄",
		"name": "지진 충격파 넛지",
		"short_name": "지진 넛지",
		"desc": "넛지 충격 +70%\n눈사태 시간 +1.2s",
		"color": "#fb923c",
	},
	"fever_capacitor": {
		"id": "fever_capacitor",
		"tag": "연쇄",
		"name": "피버 과충전 축전기",
		"short_name": "피버 축전기",
		"desc": "피버 충전 +50%\n시작 피버 +45%",
		"color": "#f43f5e",
	},
	"avalanche_amp": {
		"id": "avalanche_amp",
		"tag": "연쇄",
		"name": "눈사태 연쇄 증폭기",
		"short_name": "눈사태 증폭",
		"desc": "2연쇄+ 배율 +0.7x\n유지 시간 +1.5s",
		"color": "#ec4899",
	},
	"golden_lens": {
		"id": "golden_lens",
		"tag": "수익",
		"name": "황금 프리즘 렌즈",
		"short_name": "황금 렌즈",
		"desc": "골드/홀로 +12%\n추출 코인 +30%",
		"color": "#fde047",
	},
	"scrap_furnace": {
		"id": "scrap_furnace",
		"tag": "수익",
		"name": "고철 정련 용광로",
		"short_name": "고철 용광로",
		"desc": "고철 획득 x2\n추출 코인 +25%",
		"color": "#a3e635",
	},
	"vip_jackpot": {
		"id": "vip_jackpot",
		"tag": "수익",
		"name": "VIP 황금 배당 칩",
		"short_name": "VIP 배당 칩",
		"desc": "모든 코인 +55%\n(에너지 -1)",
		"color": "#facc15",
	},
}

const TAG_POOLS: Dictionary = {
	"물리": ["titan_hydraulic", "overclock_servo", "magnet_vortex"],
	"연쇄": ["seismic_nudge", "fever_capacitor", "avalanche_amp"],
	"수익": ["golden_lens", "scrap_furnace", "vip_jackpot"],
}


static func get_module(mod_id: String) -> Dictionary:
	return MODULES.get(mod_id, {})


static func roll_choices(rng: RandomNumberGenerator, count: int = 3) -> Array[String]:
	var result: Array[String] = []
	var tags: Array[String] = ["물리", "연쇄", "수익"]
	# Pick 1 random module from each playstyle tag for balanced 3-pick-1 variety
	for tag in tags:
		if result.size() >= count:
			break
		var pool: Array = TAG_POOLS[tag]
		if pool.size() > 0:
			var idx: int = rng.randi_range(0, pool.size() - 1)
			result.append(String(pool[idx]))
	return result
