class_name StageBiomeSystem
extends RefCounted

const CHAPTER_ORDER: Array[String] = [
	"highway",
	"city_tide",
	"biolab",
	"reactor",
	"titan_wall",
	"zero_hive",
]

static var _cached_biomes: Array[Dictionary] = []


static func normalize_id(bid: String) -> String:
	var clean: String = bid.strip_edges().to_lower()
	if clean == "" or clean == "wasteland":
		return "highway"
	for ch_id: String in CHAPTER_ORDER:
		if clean == ch_id:
			return ch_id
	return "highway"


static func get_all_biomes() -> Array[Dictionary]:
	if _cached_biomes.is_empty():
		_cached_biomes = [
			{
				"id": "highway",
				"chapter": 1,
				"chapter_tag": "第一章",
				"name": "断桥高速",
				"title": "断桥高速·撤离令",
				"subtitle": "均衡撤离区 · 爆燃油桶与信号信标",
				"lore_hook": "方舟疾控局发出零号隔离协议，断桥高速成为最后的撤离通道。",
				"accent": Color("#29e3ff"),
				"bg_tint": Color(1.0, 1.0, 1.0, 1.0),
				"ground_tex": "res://assets/env/ground_highway.png",
				"edge_mode": "bridge_chasm",
				"bound_half_w": 468.0,
				"spawn_mode": "vertical_corridor",
				"prop_style": "highway",
				"ambient_tint": Color(0.28, 0.34, 0.44, 1.0),
				"enemy_hp_mult": 1.00,
				"enemy_spd_mult": 1.00,
				"xp_mult": 1.00,
				"coin_mult": 1.00,
				"cd_mult": 1.00,
				"prev_stage": "",
				"boss_preview": "暴君 T-00",
				"boss_rush": ["tyrant_t1"],
				"hazard_summary": "战术信标 + 可引爆燃料桶",
				"first_clear_coins": 600,
				"first_clear_lore": "lore_ch1_evac",
				"unlock_hint": "默认开放",
			},
			{
				"id": "city_tide",
				"chapter": 2,
				"chapter_tag": "第二章",
				"name": "赤潮街区",
				"title": "封控城区·赤潮街区",
				"subtitle": "血雾暗角 + 移动探照灯 · 金币+20% 经验+15%",
				"lore_hook": "旧城区封控失败，血雾吞没街道，只有探照灯扫过处尚存一线生机。",
				"accent": Color("#ff6b6b"),
				"bg_tint": Color(1.0, 0.94, 0.94, 1.0),
				"ground_tex": "res://assets/env/ground_city_tide.png",
				"edge_mode": "street_corridor",
				"bound_half_w": 620.0,
				"spawn_mode": "vertical_corridor",
				"prop_style": "city_tide",
				"ambient_tint": Color(0.38, 0.20, 0.24, 1.0),
				"enemy_hp_mult": 1.12,
				"enemy_spd_mult": 1.08,
				"xp_mult": 1.15,
				"coin_mult": 1.20,
				"cd_mult": 1.00,
				"prev_stage": "highway",
				"boss_preview": "暴君·复仇改型",
				"boss_rush": ["tyrant_t2"],
				"hazard_summary": "血雾暗角 + 探照灯安全区 + 疾跑突袭",
				"first_clear_coins": 900,
				"first_clear_lore": "lore_ch2_redtide",
				"unlock_hint": "通关第一章「断桥高速」解锁",
			},
			{
				"id": "biolab",
				"chapter": 3,
				"chapter_tag": "第三章",
				"name": "血源实验室",
				"title": "地下 B3·血源实验室",
				"subtitle": "蓝血清/绿酸液双区 + 泄压阀 · 金币+35% 经验+25%",
				"lore_hook": "地下 B3 尘封着零号候补计划，林博士的加密日志揭开了血源起源。",
				"accent": Color("#2ef292"),
				"bg_tint": Color(0.94, 1.0, 0.96, 1.0),
				"ground_tex": "res://assets/env/ground_biolab.png",
				"edge_mode": "arena_rect",
				"bound_half_w": 760.0,
				"bound_half_h": 760.0,
				"spawn_mode": "perimeter_gates",
				"prop_style": "biolab",
				"ambient_tint": Color(0.18, 0.42, 0.30, 1.0),
				"enemy_hp_mult": 1.22,
				"enemy_spd_mult": 1.08,
				"xp_mult": 1.25,
				"coin_mult": 1.35,
				"cd_mult": 1.00,
				"prev_stage": "city_tide",
				"boss_preview": "实验体·母株裂隙",
				"boss_rush": ["tyrant_t2"],
				"hazard_summary": "血清增益/酸液腐蚀双区 + 可交互泄压阀",
				"first_clear_coins": 1200,
				"first_clear_lore": "lore_ch3_b3truth",
				"unlock_hint": "通关第二章「赤潮街区」解锁",
			},
			{
				"id": "reactor",
				"chapter": 4,
				"chapter_tag": "第四章",
				"name": "裂变电站",
				"title": "裂变电站·冷却核心",
				"subtitle": "链式EMP塔 + 冷却-10% · 金币+50% 经验+35%",
				"lore_hook": "过载的反应堆为隔离区提供最后的屏障，泰坦已在冷却核心苏醒。",
				"accent": Color("#ff9f43"),
				"bg_tint": Color(1.0, 0.96, 0.92, 1.0),
				"ground_tex": "res://assets/env/ground_reactor.png",
				"edge_mode": "arena_rect",
				"bound_half_w": 800.0,
				"bound_half_h": 800.0,
				"spawn_mode": "perimeter_gates",
				"prop_style": "reactor",
				"ambient_tint": Color(0.42, 0.26, 0.18, 1.0),
				"enemy_hp_mult": 1.32,
				"enemy_spd_mult": 1.10,
				"xp_mult": 1.35,
				"coin_mult": 1.50,
				"cd_mult": 0.90,
				"prev_stage": "biolab",
				"boss_preview": "裂变泰坦",
				"boss_rush": ["titan"],
				"hazard_summary": "可击破链式EMP塔 + 核心过载循环",
				"first_clear_coins": 1600,
				"first_clear_lore": "lore_ch4_core",
				"unlock_hint": "通关第三章「血源实验室」解锁",
			},
			{
				"id": "titan_wall",
				"chapter": 5,
				"chapter_tag": "第五章",
				"name": "泰坦封锁墙",
				"title": "泰坦封锁墙·绝望防线",
				"subtitle": "占领炮台 + 友军炮火 · 双首领压阵 · 金币+75%",
				"lore_hook": "渡鸦的真相浮出水面：封锁墙并非挡住尸潮，而是把零号候补关在里面。",
				"accent": Color("#feca57"),
				"bg_tint": Color(0.98, 0.97, 0.94, 1.0),
				"ground_tex": "res://assets/env/ground_titan_wall.png",
				"edge_mode": "wall_south",
				"bound_half_w": 820.0,
				"spawn_mode": "north_front",
				"prop_style": "titan_wall",
				"ambient_tint": Color(0.36, 0.32, 0.22, 1.0),
				"enemy_hp_mult": 1.45,
				"enemy_spd_mult": 1.12,
				"xp_mult": 1.48,
				"coin_mult": 1.75,
				"cd_mult": 0.92,
				"prev_stage": "reactor",
				"boss_preview": "双首领：装甲复仇暴君 + 重装泰坦",
				"boss_rush": ["tyrant_t2", "titan"],
				"hazard_summary": "占领自动防卫炮台 + 定时友军炮火支援",
				"first_clear_coins": 2200,
				"first_clear_lore": "lore_ch5_betrayal",
				"unlock_hint": "通关第四章「裂变电站」解锁",
			},
			{
				"id": "zero_hive",
				"chapter": 6,
				"chapter_tag": "终章",
				"name": "零号母巢",
				"title": "零号母巢·血源过载",
				"subtitle": "90秒环境轮换 + 全Boss连战 · 金币+100% 经验+60%",
				"lore_hook": "所有线索汇聚于母巢深处。净化过载核心，或登上血源王座。",
				"accent": Color("#ff2e63"),
				"bg_tint": Color(1.0, 0.93, 0.95, 1.0),
				"ground_tex": "res://assets/env/ground_zero_hive.png",
				"edge_mode": "arena_circle",
				"bound_radius": 820.0,
				"spawn_mode": "circle_edge",
				"prop_style": "zero_hive",
				"ambient_tint": Color(0.46, 0.14, 0.26, 1.0),
				"enemy_hp_mult": 1.58,
				"enemy_spd_mult": 1.15,
				"xp_mult": 1.60,
				"coin_mult": 2.00,
				"cd_mult": 0.88,
				"prev_stage": "titan_wall",
				"boss_preview": "全Boss连战 + 血源融合怪·过载母体",
				"boss_rush": ["tyrant_t1", "tyrant_t2", "titan", "amalgam_overload"],
				"hazard_summary": "90秒毒酸/EMP/血月环境轮换",
				"first_clear_coins": 3500,
				"first_clear_lore": "lore_ch6_finale",
				"unlock_hint": "通关第五章「泰坦封锁墙」解锁",
			},
		]
	return _cached_biomes


static func get_biome(bid: String) -> Dictionary:
	var resolved: String = normalize_id(bid)
	var biomes: Array[Dictionary] = get_all_biomes()
	for b: Dictionary in biomes:
		if str(b.get("id", "")) == resolved:
			return b
	return biomes[0]


static func get_chapter_index(bid: String) -> int:
	var resolved: String = normalize_id(bid)
	for i: int in range(CHAPTER_ORDER.size()):
		if CHAPTER_ORDER[i] == resolved:
			return i + 1
	return 1


static func get_next_chapter_id(bid: String) -> String:
	var resolved: String = normalize_id(bid)
	for i: int in range(CHAPTER_ORDER.size() - 1):
		if CHAPTER_ORDER[i] == resolved:
			return CHAPTER_ORDER[i + 1]
	return ""


static func is_unlocked(bid: String, save_mgr: Node) -> bool:
	var resolved_id: String = normalize_id(bid)
	if resolved_id == "highway":
		return true
	if save_mgr == null:
		return false
	if save_mgr.has_method("is_stage_unlocked"):
		return bool(save_mgr.call("is_stage_unlocked", resolved_id))
	var b: Dictionary = get_biome(resolved_id)
	var prev_id: String = str(b.get("prev_stage", ""))
	if prev_id == "":
		return true
	var cleared_raw: Variant = save_mgr.get("cleared_stages")
	if typeof(cleared_raw) == TYPE_ARRAY:
		var cleared: Array = cleared_raw as Array
		return cleared.has(prev_id)
	return false

static func clamp_to_bounds(bid: String, pos: Vector2, margin: float = 0.0) -> Vector2:
	var b: Dictionary = get_biome(bid)
	var mode: String = str(b.get("edge_mode", "none"))
	var safe_m: float = maxf(0.0, margin)
	if mode == "bridge_chasm" or mode == "street_corridor" or mode == "wall_south":
		var hw: float = maxf(120.0, float(b.get("bound_half_w", 620.0)) - safe_m)
		return Vector2(clampf(pos.x, -hw, hw), pos.y)
	if mode == "arena_rect":
		var rhw: float = maxf(160.0, float(b.get("bound_half_w", 760.0)) - safe_m)
		var rhh: float = maxf(160.0, float(b.get("bound_half_h", 760.0)) - safe_m)
		return Vector2(clampf(pos.x, -rhw, rhw), clampf(pos.y, -rhh, rhh))
	if mode == "arena_circle":
		var rad: float = maxf(180.0, float(b.get("bound_radius", 820.0)) - safe_m)
		if pos.length() > rad:
			return pos.normalized() * rad
	return pos


static func pick_spawn_position(bid: String, center: Vector2, min_r: float, max_r: float) -> Vector2:
	var b: Dictionary = get_biome(bid)
	var spawn_mode: String = str(b.get("spawn_mode", "circle_edge"))
	var dist: float = randf_range(min_r, max_r)
	var candidate: Vector2 = center
	if spawn_mode == "vertical_corridor":
		var hw: float = maxf(180.0, float(b.get("bound_half_w", 520.0)) - 38.0)
		var dir_y: float = -1.0 if randf() < 0.58 else 1.0
		candidate = Vector2(randf_range(-hw, hw), center.y + dir_y * dist)
	elif spawn_mode == "perimeter_gates":
		var rhw: float = maxf(240.0, float(b.get("bound_half_w", 760.0)) - 34.0)
		var rhh: float = maxf(240.0, float(b.get("bound_half_h", 760.0)) - 34.0)
		var side: int = randi() % 4
		if side == 0:
			candidate = Vector2(randf_range(-rhw * 0.45, rhw * 0.45), -rhh)
		elif side == 1:
			candidate = Vector2(randf_range(-rhw * 0.45, rhw * 0.45), rhh)
		elif side == 2:
			candidate = Vector2(-rhw, randf_range(-rhh * 0.45, rhh * 0.45))
		else:
			candidate = Vector2(rhw, randf_range(-rhh * 0.45, rhh * 0.45))
	elif spawn_mode == "north_front":
		var n_hw: float = maxf(240.0, float(b.get("bound_half_w", 820.0)) - 42.0)
		if randf() < 0.78:
			candidate = Vector2(randf_range(-n_hw, n_hw), center.y - dist)
		else:
			var side_x: float = -n_hw if randf() < 0.5 else n_hw
			candidate = Vector2(side_x, center.y + randf_range(-dist * 0.45, dist * 0.35))
	else:
		var ang: float = randf() * TAU
		candidate = center + Vector2.from_angle(ang) * dist
	return clamp_to_bounds(bid, candidate, 26.0)
