class_name UpgradeTreeData
extends RefCounted

## 6-Axis × 21 Core Mechanical Upgrades + 5 Permanent Prestige (Arcade Expansion) Upgrades.
## Zero dead-zone %-only fillers: every single node visibly modifies 3D physics, lift capacity,
## chute payout, prestige tokens, or automation behavior.

const CATEGORIES: Array[Dictionary] = [
	{"id": "torque", "label": "1. 토크", "accent": Color("#22d3ee")},
	{"id": "prongs", "label": "2. 발톱", "accent": Color("#f59e0b")},
	{"id": "special", "label": "3. 특수헤드", "accent": Color("#c084fc")},
	{"id": "mobility", "label": "4. 기동·에너지", "accent": Color("#4ade80")},
	{"id": "chute", "label": "5. 슈트·정산", "accent": Color("#fbbf24")},
	{"id": "auto", "label": "6. 자동·진열장", "accent": Color("#38bdf8")},
]

const UPGRADES: Array[Dictionary] = [
	# 1. Motor Torque
	{
		"id": "motor_torque",
		"category": "torque",
		"name": "고토크 윈치 모터",
		"desc": "인양 한계 질량 +0.55kg / Lv (무거운 T2·T3 크레이트·황금 주괴 인양 필수)",
		"max_level": 6,
		"base_coins": 18.0,
		"growth": 1.65,
		"scrap_base": 0,
		"scrap_step": 0,
		"prereq": "",
	},
	{
		"id": "hydraulic_boost",
		"category": "torque",
		"name": "유압 클램프 실린더",
		"desc": "발톱 폐쇄 악력 +18% / Lv (들어 올릴 때 미끄러짐 억제)",
		"max_level": 4,
		"base_coins": 45.0,
		"growth": 1.85,
		"scrap_base": 0,
		"scrap_step": 1,
		"prereq": "motor_torque",
	},
	{
		"id": "voltage_stabilizer",
		"category": "torque",
		"name": "정전압 솔레노이드",
		"desc": "저전압 약화 확률 -50% / Lv (Lv2 시 저전압 완전 제거)",
		"max_level": 2,
		"base_coins": 110.0,
		"growth": 2.4,
		"scrap_base": 2,
		"scrap_step": 3,
		"prereq": "hydraulic_boost",
	},

	# 2. Prong Geometry
	{
		"id": "rubber_grip",
		"category": "prongs",
		"name": "고마찰 실리콘 패드",
		"desc": "발톱 마찰계수 +0.20 / Lv (미끄러운 텀블러 캡슐 고정)",
		"max_level": 3,
		"base_coins": 25.0,
		"growth": 1.8,
		"scrap_base": 0,
		"scrap_step": 0,
		"prereq": "",
	},
	{
		"id": "wide_span",
		"category": "prongs",
		"name": "광폭 4발 집게 프레임",
		"desc": "Lv1 광폭 개방 · Lv2 4발 집게 교체 (동시 다중 파지)",
		"max_level": 2,
		"base_coins": 90.0,
		"growth": 2.6,
		"scrap_base": 2,
		"scrap_step": 4,
		"prereq": "rubber_grip",
	},
	{
		"id": "l_hook_tip",
		"category": "prongs",
		"name": "L자 황동 후크 팁",
		"desc": "황동 고리 캡슐 걸기 판정 및 정밀 브레이크 반응 강화",
		"max_level": 2,
		"base_coins": 65.0,
		"growth": 2.2,
		"scrap_base": 0,
		"scrap_step": 2,
		"prereq": "",
	},

	# 3. Special Heads (Active Verbs)
	{
		"id": "magnet_coil",
		"category": "special",
		"name": "전자석 코일 링",
		"desc": "주철·텀블러·황금 주괴 자성 경품을 집게 중심으로 끌어당김",
		"max_level": 3,
		"base_coins": 80.0,
		"growth": 2.1,
		"scrap_base": 1,
		"scrap_step": 2,
		"prereq": "",
	},
	{
		"id": "landing_shockwave",
		"category": "special",
		"name": "착지 충격파 펄스",
		"desc": "집게 하강 충돌 시 주변 경품을 슈트 방향으로 튕겨냄",
		"max_level": 3,
		"base_coins": 95.0,
		"growth": 2.15,
		"scrap_base": 1,
		"scrap_step": 2,
		"prereq": "",
	},
	{
		"id": "precision_laser",
		"category": "special",
		"name": "정밀 조준 레이저",
		"desc": "바닥 수직 낙하 레이저 표시 + 스윙 흔들림 감쇠",
		"max_level": 2,
		"base_coins": 35.0,
		"growth": 2.2,
		"scrap_base": 0,
		"scrap_step": 0,
		"prereq": "",
	},
	{
		"id": "nudge_sweeper",
		"category": "special",
		"name": "집게 툭 치기 · 스위퍼 바",
		"desc": "툭 치기[E] 및 하강 시 슈트 방향 밀어내기 충격 +40% / Lv (산사태 유발)",
		"max_level": 3,
		"base_coins": 45.0,
		"growth": 1.9,
		"scrap_base": 0,
		"scrap_step": 1,
		"prereq": "",
	},

	# 4. Mobility & Energy
	{
		"id": "gantry_speed",
		"category": "mobility",
		"name": "고속 갠트리 서보",
		"desc": "트롤리 이동 및 케이블 승하강 속도 +18% / Lv",
		"max_level": 4,
		"base_coins": 20.0,
		"growth": 1.7,
		"scrap_base": 0,
		"scrap_step": 0,
		"prereq": "",
	},
	{
		"id": "energy_cells",
		"category": "mobility",
		"name": "대용량 교대 배터리",
		"desc": "1교대당 뽑기 에너지 +2 / Lv (기본 10 -> 최대 20)",
		"max_level": 5,
		"base_coins": 30.0,
		"growth": 1.75,
		"scrap_base": 0,
		"scrap_step": 0,
		"prereq": "",
	},
	{
		"id": "combo_refund",
		"category": "mobility",
		"name": "연속 추출 에너지 환급",
		"desc": "연속 성공 시 에너지 +1 환급 (Lv1: 3연속, Lv2: 2연속)",
		"max_level": 2,
		"base_coins": 120.0,
		"growth": 2.5,
		"scrap_base": 2,
		"scrap_step": 3,
		"prereq": "energy_cells",
	},

	# 5. Chute & Payout
	{
		"id": "coin_multiplier",
		"category": "chute",
		"name": "감정가 매입 배율",
		"desc": "모든 경품 추출 코인 보상 +25% / Lv",
		"max_level": 5,
		"base_coins": 22.0,
		"growth": 1.75,
		"scrap_base": 0,
		"scrap_step": 0,
		"prereq": "",
	},
	{
		"id": "chute_bouncer",
		"category": "chute",
		"name": "슈트 배율 바운스 트레이",
		"desc": "슈트 낙하 정산 배율 ×1.15 / ×1.35 / ×1.60 추가 적용",
		"max_level": 3,
		"base_coins": 75.0,
		"growth": 2.1,
		"scrap_base": 1,
		"scrap_step": 2,
		"prereq": "coin_multiplier",
	},
	{
		"id": "scrap_extractor",
		"category": "chute",
		"name": "고철 분해 분쇄기",
		"desc": "중량 주철·자성 캡슐에서 고철 +1 / Lv 추가 추출",
		"max_level": 3,
		"base_coins": 100.0,
		"growth": 2.0,
		"scrap_base": 0,
		"scrap_step": 0,
		"prereq": "",
	},
	{
		"id": "stack_density",
		"category": "chute",
		"name": "경품 탑 쌓기 적재량",
		"desc": "슈트 옆에 적층 봉제 박스를 +4개/Lv 더 높게 피라미드로 쌓아 올림",
		"max_level": 3,
		"base_coins": 38.0,
		"growth": 1.85,
		"scrap_base": 0,
		"scrap_step": 1,
		"prereq": "",
	},
	{
		"id": "chute_lip_lower",
		"category": "chute",
		"name": "슈트 아크릴 턱 낮추기",
		"desc": "3D 아크릴 슈트 칸막이 높이를 -8.5cm/Lv 낮춰 툭 치기 낙하 확률 급상승",
		"max_level": 3,
		"base_coins": 55.0,
		"growth": 2.0,
		"scrap_base": 0,
		"scrap_step": 1,
		"prereq": "stack_density",
	},
	{
		"id": "overclock_core",
		"category": "chute",
		"name": "무한 오버클럭 코어",
		"desc": "후반 무한 투자 코어: 모든 코인 +12% & 인양력 +0.15kg / Lv (최대 Lv.99)",
		"max_level": 99,
		"base_coins": 2500.0,
		"growth": 1.85,
		"scrap_base": 6,
		"scrap_step": 4,
		"prereq": "chute_bouncer",
	},

	# 6. Automation & Trophy Shelf
	{
		"id": "trophy_shelf_slots",
		"category": "auto",
		"name": "3D 트로피 진열장 확장",
		"desc": "진열 슬롯 +2 & 진열장 패시브 CPS +30% / Lv",
		"max_level": 4,
		"base_coins": 40.0,
		"growth": 1.9,
		"scrap_base": 0,
		"scrap_step": 1,
		"prereq": "",
	},
	{
		"id": "auto_claw_ai",
		"category": "auto",
		"name": "오토 크레인 AI (수동↔방치)",
		"desc": "Lv1 오토 크레인 토글 해금 · Lv2~3 조준·하강 딜레이 단축",
		"max_level": 3,
		"base_coins": 60.0,
		"growth": 2.2,
		"scrap_base": 0,
		"scrap_step": 1,
		"prereq": "",
	},
	{
		"id": "mini_vacuum",
		"category": "auto",
		"name": "구티어 자동 수거 드론",
		"desc": "교대 종료 시 남은 가벼운 캡슐을 자동 정산 (Lv당 2개)",
		"max_level": 2,
		"base_coins": 140.0,
		"growth": 2.4,
		"scrap_base": 2,
		"scrap_step": 4,
		"prereq": "auto_claw_ai",
	},
]


const EXPANSION_UPGRADES: Array[Dictionary] = [
	# 1. Torque Expansion (3)
	{
		"id": "cable_damper",
		"category": "torque",
		"name": "케이블 반동 댐퍼",
		"short_name": "반동 댐퍼",
		"desc": "상승 시작 시 집게 흔들림(스윙) -25% / Lv (안정 인양)",
		"max_level": 3,
		"base_coins": 65.0,
		"growth": 1.85,
		"scrap_base": 0,
		"scrap_step": 1,
		"prereq": "motor_torque",
	},
	{
		"id": "overload_clutch",
		"category": "torque",
		"name": "과부하 비상 클러치",
		"short_name": "비상 클러치",
		"desc": "한계 질량 +0.35kg / Lv 추가 보강 (초중량 유물 버팀)",
		"max_level": 2,
		"base_coins": 240.0,
		"growth": 2.3,
		"scrap_base": 3,
		"scrap_step": 3,
		"prereq": "cable_damper",
	},
	{
		"id": "titan_anchor_winch",
		"category": "torque",
		"name": "타이탄 앵커 윈치",
		"short_name": "타이탄 윈치",
		"desc": "★ 키스톤: 인양 한계 +1.2kg & 상승 속도 +18%",
		"max_level": 1,
		"base_coins": 880.0,
		"growth": 2.0,
		"scrap_base": 8,
		"scrap_step": 0,
		"prereq": "voltage_stabilizer",
		"is_keystone": true,
	},
	# 2. Prongs Expansion (3)
	{
		"id": "precision_brake",
		"category": "prongs",
		"name": "정밀 브레이크 타이밍",
		"short_name": "정밀 브레이크",
		"desc": "하강 정지 제어력 강화 & 인양 안정성 +12% / Lv",
		"max_level": 3,
		"base_coins": 85.0,
		"growth": 1.9,
		"scrap_base": 0,
		"scrap_step": 1,
		"prereq": "l_hook_tip",
	},
	{
		"id": "double_hook_claw",
		"category": "prongs",
		"name": "이중 갈고리 발톱",
		"short_name": "이중 갈고리",
		"desc": "파지 시 추가 보너스 코인 +10% / Lv & 마찰 보강",
		"max_level": 3,
		"base_coins": 260.0,
		"growth": 2.1,
		"scrap_base": 2,
		"scrap_step": 2,
		"prereq": "wide_span",
	},
	{
		"id": "dragon_claw_alloy",
		"category": "prongs",
		"name": "드래곤 클로 합금",
		"short_name": "드래곤 클로",
		"desc": "★ 키스톤: 인양력 +0.9kg & 희귀 변종 보너스 +4%",
		"max_level": 1,
		"base_coins": 960.0,
		"growth": 2.0,
		"scrap_base": 9,
		"scrap_step": 0,
		"prereq": "double_hook_claw",
		"is_keystone": true,
	},
	# 3. Special Heads Expansion (3)
	{
		"id": "quake_resonator",
		"category": "special",
		"name": "지진 흔들기 공명기",
		"short_name": "지진 공명기",
		"desc": "툭 치기·흔들기 충격 반경 +0.18m & 힘 +22% / Lv",
		"max_level": 3,
		"base_coins": 140.0,
		"growth": 2.0,
		"scrap_base": 1,
		"scrap_step": 2,
		"prereq": "nudge_sweeper",
	},
	{
		"id": "mana_overcharge",
		"category": "special",
		"name": "마나 폭주 과충전",
		"short_name": "마나 과충전",
		"desc": "마나 폭주(피버) 게이지 충전 효율 및 배율 +15% / Lv",
		"max_level": 3,
		"base_coins": 220.0,
		"growth": 2.15,
		"scrap_base": 2,
		"scrap_step": 2,
		"prereq": "landing_shockwave",
	},
	{
		"id": "dragon_flame_breath",
		"category": "special",
		"name": "아기 드래곤 화염 숨결",
		"short_name": "화염 숨결",
		"desc": "★ 키스톤: 모든 경품 코인 +35% & 산사태 충격 +35%",
		"max_level": 1,
		"base_coins": 1250.0,
		"growth": 2.0,
		"scrap_base": 10,
		"scrap_step": 0,
		"prereq": "mana_overcharge",
		"is_keystone": true,
	},
	# 4. Mobility & Energy Expansion (3)
	{
		"id": "empty_retract_boost",
		"category": "mobility",
		"name": "공뽑기 회수 가속",
		"short_name": "회수 가속",
		"desc": "갠트리·케이블 전체 기동 속도 +14% / Lv (고구마 구간 제거)",
		"max_level": 2,
		"base_coins": 70.0,
		"growth": 2.1,
		"scrap_base": 0,
		"scrap_step": 1,
		"prereq": "gantry_speed",
	},
	{
		"id": "mana_crystal_recycle",
		"category": "mobility",
		"name": "마나 결정 재활용",
		"short_name": "마나 재활용",
		"desc": "연쇄 추출 시 추가 코인 보너스 +12% / Lv",
		"max_level": 2,
		"base_coins": 280.0,
		"growth": 2.3,
		"scrap_base": 3,
		"scrap_step": 3,
		"prereq": "combo_refund",
	},
	{
		"id": "synergy_reroll",
		"category": "mobility",
		"name": "시너지 카드 리롤",
		"short_name": "시너지 리롤",
		"desc": "★ 키스톤: 교대 기동 속도 +20% & 코인 배율 +20%",
		"max_level": 2,
		"base_coins": 720.0,
		"growth": 2.4,
		"scrap_base": 6,
		"scrap_step": 4,
		"prereq": "mana_crystal_recycle",
		"is_keystone": true,
	},
	# 5. Chute & Payout Expansion (4)
	{
		"id": "avalanche_timer",
		"category": "chute",
		"name": "산사태 연쇄 타이머",
		"short_name": "산사태 타이머",
		"desc": "산사태 연쇄 유지 시간 +0.65초 & 연쇄 배율 +0.20x / Lv",
		"max_level": 3,
		"base_coins": 115.0,
		"growth": 1.95,
		"scrap_base": 1,
		"scrap_step": 1,
		"prereq": "stack_density",
	},
	{
		"id": "relic_appraisal",
		"category": "chute",
		"name": "황금·홀로 유물 감정",
		"short_name": "유물 감정",
		"desc": "GOLD / HOLO 희귀 변종 출현 확률 +3% / Lv",
		"max_level": 4,
		"base_coins": 190.0,
		"growth": 2.05,
		"scrap_base": 2,
		"scrap_step": 2,
		"prereq": "chute_bouncer",
	},
	{
		"id": "double_up_shield",
		"category": "chute",
		"name": "더블 업 안전장치",
		"short_name": "안전장치",
		"desc": "추출 코인 기본 배율 +18% / Lv (고위험 정산 보호)",
		"max_level": 2,
		"base_coins": 340.0,
		"growth": 2.25,
		"scrap_base": 3,
		"scrap_step": 3,
		"prereq": "scrap_extractor",
	},
	{
		"id": "arcane_chute_portal",
		"category": "chute",
		"name": "아케인 슈트 포탈",
		"short_name": "슈트 포탈",
		"desc": "★ 키스톤: 슈트 정산 코인 +45% & 희귀 변종 +5%",
		"max_level": 1,
		"base_coins": 1500.0,
		"growth": 2.0,
		"scrap_base": 12,
		"scrap_step": 0,
		"prereq": "relic_appraisal",
		"is_keystone": true,
	},
	# 6. Automation & Trophy Shelf Expansion (6 -> makes total 22 new!)
	{
		"id": "ai_target_filter",
		"category": "auto",
		"name": "AI 우선 타깃 필터",
		"short_name": "타깃 필터",
		"desc": "오토 크레인 정밀도 강화 & 코인 보너스 +12% / Lv",
		"max_level": 2,
		"base_coins": 160.0,
		"growth": 2.1,
		"scrap_base": 1,
		"scrap_step": 2,
		"prereq": "auto_claw_ai",
	},
	{
		"id": "codex_set_amp",
		"category": "auto",
		"name": "도감 세트 버프 증폭",
		"short_name": "세트 증폭",
		"desc": "진열장 패시브 및 추출 코인 보상 +16% / Lv",
		"max_level": 3,
		"base_coins": 135.0,
		"growth": 2.0,
		"scrap_base": 1,
		"scrap_step": 2,
		"prereq": "trophy_shelf_slots",
	},
	{
		"id": "offline_doubler",
		"category": "auto",
		"name": "오프라인 정산 증폭기",
		"short_name": "오프라인 2x",
		"desc": "방치·오프라인 수익 효율 +30% / Lv",
		"max_level": 2,
		"base_coins": 320.0,
		"growth": 2.2,
		"scrap_base": 3,
		"scrap_step": 3,
		"prereq": "codex_set_amp",
	},
	{
		"id": "auto_shift_loop",
		"category": "auto",
		"name": "자동 교대 루프 AI",
		"short_name": "자동 루프",
		"desc": "★ 키스톤: 갠트리 속도 +22% & 모든 수익 +25% (방치 완성)",
		"max_level": 1,
		"base_coins": 1100.0,
		"growth": 2.0,
		"scrap_base": 9,
		"scrap_step": 0,
		"prereq": "mini_vacuum",
		"is_keystone": true,
	},
	{
		"id": "magnetic_resonance",
		"category": "special",
		"name": "자성 공명 증폭 코일",
		"short_name": "자성 공명",
		"desc": "자성 유물 흡인 효율 강화 & 인양력 +0.40kg / Lv",
		"max_level": 2,
		"base_coins": 290.0,
		"growth": 2.2,
		"scrap_base": 3,
		"scrap_step": 3,
		"prereq": "magnet_coil",
	},
	{
		"id": "astral_chronometer",
		"category": "mobility",
		"name": "성좌 크로노미터",
		"short_name": "크로노미터",
		"desc": "산사태 유지 시간 +0.5초 & 갠트리 속도 +12% / Lv",
		"max_level": 2,
		"base_coins": 360.0,
		"growth": 2.2,
		"scrap_base": 3,
		"scrap_step": 3,
		"prereq": "empty_retract_boost",
	},
]

const PRESTIGE_UPGRADES: Array[Dictionary] = [
	{
		"id": "prestige_golden_payout",
		"name": "황금 감정 배율",
		"desc": "모든 경품 추출 코인 및 진열장 패시브 CPS 영구 +50% / Lv",
		"max_level": 5,
		"costs": [1, 2, 3, 4, 6],
	},
	{
		"id": "prestige_titan_winch",
		"name": "티탄 윈치 코어",
		"desc": "기본 인양 한계 +0.45kg / Lv & 환생 직후 시작 코인 +40 / Lv",
		"max_level": 4,
		"costs": [1, 2, 3, 5],
	},
	{
		"id": "prestige_shockwave_nudge",
		"name": "충격파 툭치기 코일",
		"desc": "툭 치기[E] 충격 반경 +0.25m & 밀어내기 힘 +35% / Lv (초대형 산사태)",
		"max_level": 3,
		"costs": [2, 3, 5],
	},
	{
		"id": "prestige_omni_magnet",
		"name": "전천후 자성 헤드",
		"desc": "영구 전자석 코일 +1 Lv 기본 장착 (환생 직후부터 황금 주괴·주철 흡인)",
		"max_level": 3,
		"costs": [2, 4, 6],
	},
	{
		"id": "prestige_lucky_prism",
		"name": "홀로그램 프리즘 조명",
		"desc": "GOLD/HOLO 희귀 변종 출현 확률 +4% / Lv (기본 10% -> 최대 22%)",
		"max_level": 3,
		"costs": [2, 4, 6],
	},
]


static func get_all_upgrades() -> Array[Dictionary]:
	var all_u: Array[Dictionary] = []
	all_u.append_array(UPGRADES)
	all_u.append_array(EXPANSION_UPGRADES)
	return all_u


static func get_upgrade_def(upgrade_id: String) -> Dictionary:
	for u in UPGRADES:
		if String(u["id"]) == upgrade_id:
			return u
	for u in EXPANSION_UPGRADES:
		if String(u["id"]) == upgrade_id:
			return u
	return {}


static func get_upgrades_in_category(cat_id: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for u in UPGRADES:
		if String(u["category"]) == cat_id:
			out.append(u)
	for u in EXPANSION_UPGRADES:
		if String(u["category"]) == cat_id:
			out.append(u)
	return out


static func get_cost(upgrade_id: String, current_level: int) -> Dictionary:
	var u: Dictionary = get_upgrade_def(upgrade_id)
	if u.is_empty():
		return {"coins": 999999.0, "scrap": 0}
	var base_c: float = float(u["base_coins"])
	var growth: float = float(u["growth"])
	var coins_cost: float = roundf(base_c * pow(growth, float(current_level)))
	var scrap_base: int = int(u.get("scrap_base", 0))
	var scrap_step: int = int(u.get("scrap_step", 0))
	var scrap_cost: int = 0
	if scrap_base > 0 or (scrap_step > 0 and current_level > 0):
		scrap_cost = scrap_base + scrap_step * current_level
	return {"coins": coins_cost, "scrap": scrap_cost}


static func get_prestige_def(upgrade_id: String) -> Dictionary:
	for u in PRESTIGE_UPGRADES:
		if String(u["id"]) == upgrade_id:
			return u
	return {}


static func get_prestige_cost(upgrade_id: String, current_level: int) -> int:
	var u: Dictionary = get_prestige_def(upgrade_id)
	if u.is_empty():
		return 9999
	var costs: Array = u.get("costs", [1])
	if current_level < 0 or current_level >= costs.size():
		return 9999
	return int(costs[current_level])
