class_name MilestoneData
extends RefCounted

## Achievement & Milestone definitions with instant bonus rewards.
## All strings strictly Galmuri11.ttf safe (Korean, ASCII, ★ ◆ ◈).

const ORDER: Array[String] = [
	"first_capture",
	"first_perfect",
	"first_gold",
	"first_holo",
	"combo_3",
	"combo_5",
	"first_avalanche",
	"first_fever",
	"first_evolution",
	"collection_5",
	"collection_10",
	"first_prestige",
]

const MILESTONES: Dictionary = {
	"first_capture": {
		"title": "첫 인양 성공",
		"desc": "첫 번째 인형을 성공적으로 뽑아 올렸습니다.",
		"icon": "★",
		"accent": "#fde047",
		"reward_coins": 40,
		"reward_scrap": 0,
		"reward_tokens": 0,
	},
	"first_perfect": {
		"title": "칼같은 브레이크",
		"desc": "첫 PERFECT 브레이크 판정을 달성했습니다.",
		"icon": "◈",
		"accent": "#38bdf8",
		"reward_coins": 60,
		"reward_scrap": 0,
		"reward_tokens": 0,
	},
	"first_gold": {
		"title": "황금의 손길",
		"desc": "첫 GOLD 등급 이상 인형을 획득했습니다.",
		"icon": "★",
		"accent": "#fbbf24",
		"reward_coins": 120,
		"reward_scrap": 2,
		"reward_tokens": 0,
	},
	"first_holo": {
		"title": "홀로그램 발굴",
		"desc": "희귀 HOLO 등급 인형을 획득했습니다.",
		"icon": "◈",
		"accent": "#67e8f9",
		"reward_coins": 300,
		"reward_scrap": 5,
		"reward_tokens": 0,
	},
	"combo_3": {
		"title": "트리플 스트릭",
		"desc": "3연속 인양 콤보를 달성했습니다.",
		"icon": "◆",
		"accent": "#fb923c",
		"reward_coins": 100,
		"reward_scrap": 0,
		"reward_tokens": 0,
	},
	"combo_5": {
		"title": "아케이드 마스터",
		"desc": "5연속 인양 콤보를 달성했습니다.",
		"icon": "★",
		"accent": "#f472b6",
		"reward_coins": 250,
		"reward_scrap": 4,
		"reward_tokens": 0,
	},
	"first_avalanche": {
		"title": "눈사태의 시작",
		"desc": "한 번의 투하로 2개 이상 동시 낙하(AVALANCHE)를 달성했습니다.",
		"icon": "◆",
		"accent": "#f472b6",
		"reward_coins": 150,
		"reward_scrap": 3,
		"reward_tokens": 0,
	},
	"first_fever": {
		"title": "오버드라이브 점화",
		"desc": "OVERDRIVE 피버 모드를 처음 발동했습니다.",
		"icon": "★",
		"accent": "#fde047",
		"reward_coins": 180,
		"reward_scrap": 0,
		"reward_tokens": 0,
	},
	"first_evolution": {
		"title": "기계식 진화",
		"desc": "첫 번째 집게 진화를 해금했습니다.",
		"icon": "◈",
		"accent": "#c084fc",
		"reward_coins": 400,
		"reward_scrap": 6,
		"reward_tokens": 0,
	},
	"collection_5": {
		"title": "수집가의 진열장",
		"desc": "서로 다른 인형 5종을 도감에 등록했습니다.",
		"icon": "◆",
		"accent": "#34d399",
		"reward_coins": 220,
		"reward_scrap": 4,
		"reward_tokens": 0,
	},
	"collection_10": {
		"title": "황동 박물관장",
		"desc": "서로 다른 인형 10종을 도감에 등록했습니다.",
		"icon": "★",
		"accent": "#fde047",
		"reward_coins": 600,
		"reward_scrap": 0,
		"reward_tokens": 1,
	},
	"first_prestige": {
		"title": "점포 확장 개업",
		"desc": "첫 번째 점포 확장(환생)을 완료했습니다.",
		"icon": "★",
		"accent": "#c084fc",
		"reward_coins": 500,
		"reward_scrap": 10,
		"reward_tokens": 0,
	},
}


static func get_all_ids() -> Array[String]:
	return ORDER


static func get_milestone(mid: String) -> Dictionary:
	return MILESTONES.get(mid, {})


static func format_reward_text(mdef: Dictionary) -> String:
	var parts: Array[String] = []
	var rc: int = int(mdef.get("reward_coins", 0))
	var rs: int = int(mdef.get("reward_scrap", 0))
	var rt: int = int(mdef.get("reward_tokens", 0))
	if rc > 0:
		parts.append("+%d 코인" % rc)
	if rs > 0:
		parts.append("+%d 고철" % rs)
	if rt > 0:
		parts.append("+%d 황금 토큰" % rt)
	return " · ".join(parts)
