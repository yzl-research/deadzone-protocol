class_name ArmoryWeaponSystem
extends RefCounted

const MAX_WEAPON_LV: int = 5

static func get_rarity_color(rarity: String) -> Color:
	match rarity:
		"blue":
			return Color("#38bdf8")
		"pink":
			return Color("#ff6eb4")
		"gold":
			return Color("#ffd43b")
		_:
			return Color("#94a3b8")

static func get_rarity_name(rarity: String) -> String:
	match rarity:
		"blue":
			return "稀有"
		"pink":
			return "秘宝"
		"gold":
			return "神话"
		_:
			return "普通"

static func get_upgrade_cost(rarity: String, current_lv: int) -> int:
	if current_lv >= MAX_WEAPON_LV:
		return 0
	var base_c: int = 450
	match rarity:
		"pink":
			base_c = 950
		"gold":
			base_c = 1800
	return base_c * maxi(1, current_lv)

static func get_weapon_defs() -> Array[Dictionary]:
	return [
		# === 机械师 (mech) ===
		{
			"id": "wpn_mech_blue", "integrated_skin_id": "skin_mech_blue", "name": "制导微弹发射器", "rarity": "blue", "category": "class",
			"class_id": "mech", "class_name": "机械师", "cost": 1800, "base_weapon_id": "missile",
			"held_texture": "res://assets/sprites/weapons/held_missile.png",
			"accent_color": Color("#38bdf8"),
			"dmg_bonus": 0.12, "cd_bonus": 0.05, "crit_bonus": 0.0, "hp_bonus": 0.0, "spd_bonus": 0.0,
			"vfx_tag": "blue_missile",
			"desc": "【机械师】初始赋予[轨道导弹] · 全伤害+12% · 冷却-5% · 强化每级全属性提升"
		},
		{
			"id": "wpn_mech_pink", "integrated_skin_id": "skin_mech_pink", "name": "蜂群电弧发射舱", "rarity": "pink", "category": "class",
			"class_id": "mech", "class_name": "机械师", "cost": 5500, "base_weapon_id": "arc",
			"held_texture": "res://assets/sprites/weapons/held_armory_mech_pink.png",
			"accent_color": Color("#ff6eb4"),
			"dmg_bonus": 0.20, "cd_bonus": 0.08, "crit_bonus": 0.06, "hp_bonus": 0.0, "spd_bonus": 0.0,
			"vfx_tag": "pink_arc",
			"desc": "【机械师】初始赋予[特斯拉电弧] · 全伤害+20% · 冷却-8% · 暴击+6% · 专属粉色脉冲拖尾"
		},
		{
			"id": "wpn_mech_gold", "integrated_skin_id": "skin_mech_gold", "name": "天基离子主炮", "rarity": "gold", "category": "class",
			"class_id": "mech", "class_name": "机械师", "cost": 13500, "base_weapon_id": "arc",
			"held_texture": "res://assets/sprites/weapons/held_armory_mech_gold.png",
			"accent_color": Color("#ffd43b"),
			"dmg_bonus": 0.30, "cd_bonus": 0.12, "crit_bonus": 0.10, "hp_bonus": 0.08, "spd_bonus": 0.0,
			"vfx_tag": "gold_sky_strike",
			"desc": "【机械师】初始赋予[特斯拉电弧] · 全伤害+30% · 冷却-12% · 暴击+10% · 专属天基落雷光柱"
		},

		# === 生化战士 (bio) ===
		{
			"id": "wpn_bio_blue", "integrated_skin_id": "skin_bio_blue", "name": "锯齿血刃链锯", "rarity": "blue", "category": "class",
			"class_id": "bio", "class_name": "生化战士", "cost": 1800, "base_weapon_id": "saw",
			"held_texture": "res://assets/sprites/weapons/held_saw.png",
			"accent_color": Color("#38bdf8"),
			"dmg_bonus": 0.12, "cd_bonus": 0.0, "crit_bonus": 0.04, "hp_bonus": 0.10, "spd_bonus": 0.0,
			"vfx_tag": "blue_saw",
			"desc": "【生化战士】初始赋予[猩红链锯] · 全伤害+12% · 生命+10% · 暴击+4%"
		},
		{
			"id": "wpn_bio_pink", "integrated_skin_id": "skin_bio_pink", "name": "猩红回旋血刃", "rarity": "pink", "category": "class",
			"class_id": "bio", "class_name": "生化战士", "cost": 5500, "base_weapon_id": "blade",
			"held_texture": "res://assets/sprites/weapons/held_armory_bio_pink.png",
			"accent_color": Color("#ff6eb4"),
			"dmg_bonus": 0.20, "cd_bonus": 0.06, "crit_bonus": 0.06, "hp_bonus": 0.15, "spd_bonus": 0.0,
			"vfx_tag": "pink_crescent",
			"desc": "【生化战士】初始赋予[猩红回旋刃] · 全伤害+20% · 生命+15% · 专属猩红半月残影"
		},
		{
			"id": "wpn_bio_gold", "integrated_skin_id": "skin_bio_gold", "name": "血狱双镰·裁决", "rarity": "gold", "category": "class",
			"class_id": "bio", "class_name": "生化战士", "cost": 13500, "base_weapon_id": "blade",
			"held_texture": "res://assets/sprites/weapons/held_armory_bio_gold.png",
			"accent_color": Color("#ffd43b"),
			"dmg_bonus": 0.28, "cd_bonus": 0.10, "crit_bonus": 0.10, "hp_bonus": 0.20, "spd_bonus": 0.05,
			"vfx_tag": "gold_blood_crescent",
			"desc": "【生化战士】初始赋予[猩红回旋刃] · 全伤害+28% · 生命+20% · 专属双镰半月残影与血爆光环"
		},

		# === 爆破专家 (demo) ===
		{
			"id": "wpn_demo_blue", "integrated_skin_id": "skin_demo_blue", "name": "高爆铝热发射筒", "rarity": "blue", "category": "class",
			"class_id": "demo", "class_name": "爆破专家", "cost": 1800, "base_weapon_id": "molotov",
			"held_texture": "res://assets/sprites/weapons/held_molotov.png",
			"accent_color": Color("#38bdf8"),
			"dmg_bonus": 0.14, "cd_bonus": 0.04, "crit_bonus": 0.0, "hp_bonus": 0.0, "spd_bonus": 0.0,
			"vfx_tag": "blue_thermite",
			"desc": "【爆破专家】初始赋予[凝固汽油瓶] · 全伤害+14% · 冷却-4%"
		},
		{
			"id": "wpn_demo_pink", "integrated_skin_id": "skin_demo_pink", "name": "温压热核榴弹炮", "rarity": "pink", "category": "class",
			"class_id": "demo", "class_name": "爆破专家", "cost": 5500, "base_weapon_id": "missile",
			"held_texture": "res://assets/sprites/weapons/held_armory_demo_pink.png",
			"accent_color": Color("#ff6eb4"),
			"dmg_bonus": 0.22, "cd_bonus": 0.06, "crit_bonus": 0.06, "hp_bonus": 0.06, "spd_bonus": 0.0,
			"vfx_tag": "pink_rune_blast",
			"desc": "【爆破专家】初始赋予[轨道导弹] · 全伤害+22% · 暴击+6% · 专属热核符文爆裂"
		},
		{
			"id": "wpn_demo_gold", "integrated_skin_id": "skin_demo_gold", "name": "日珥聚变湮灭炮", "rarity": "gold", "category": "class",
			"class_id": "demo", "class_name": "爆破专家", "cost": 13500, "base_weapon_id": "molotov",
			"held_texture": "res://assets/sprites/weapons/held_armory_demo_gold.png",
			"accent_color": Color("#ffd43b"),
			"dmg_bonus": 0.32, "cd_bonus": 0.10, "crit_bonus": 0.10, "hp_bonus": 0.10, "spd_bonus": 0.0,
			"vfx_tag": "gold_fusion_rune",
			"desc": "【爆破专家】初始赋予[凝固汽油瓶] · 全伤害+32% · 冷却-10% · 专属聚变地面符文与炽焰光柱"
		},

		# === 幽灵枪手 (phantom) ===
		{
			"id": "wpn_phantom_blue", "integrated_skin_id": "skin_phantom_blue", "name": "高频脉冲卡宾枪", "rarity": "blue", "category": "class",
			"class_id": "phantom", "class_name": "幽灵枪手", "cost": 1800, "base_weapon_id": "rifle",
			"held_texture": "res://assets/sprites/weapons/held_rifle.png",
			"accent_color": Color("#38bdf8"),
			"dmg_bonus": 0.10, "cd_bonus": 0.08, "crit_bonus": 0.06, "hp_bonus": 0.0, "spd_bonus": 0.04,
			"vfx_tag": "blue_pulse",
			"desc": "【幽灵枪手】初始赋予[高斯步枪] · 冷却-8% · 暴击+6% · 全伤害+10%"
		},
		{
			"id": "wpn_phantom_pink", "integrated_skin_id": "skin_phantom_pink", "name": "零度寒霜狙击步枪", "rarity": "pink", "category": "class",
			"class_id": "phantom", "class_name": "幽灵枪手", "cost": 5500, "base_weapon_id": "frost",
			"held_texture": "res://assets/sprites/weapons/held_armory_phantom_pink.png",
			"accent_color": Color("#ff6eb4"),
			"dmg_bonus": 0.18, "cd_bonus": 0.08, "crit_bonus": 0.10, "hp_bonus": 0.0, "spd_bonus": 0.06,
			"vfx_tag": "pink_frost_trail",
			"desc": "【幽灵枪手】初始赋予[极寒冰环] · 暴击+10% · 移速+6% · 专属冰晶能量拖尾"
		},
		{
			"id": "wpn_phantom_gold", "integrated_skin_id": "skin_phantom_gold", "name": "天穹磁轨狙击炮", "rarity": "gold", "category": "class",
			"class_id": "phantom", "class_name": "幽灵枪手", "cost": 13500, "base_weapon_id": "rifle",
			"held_texture": "res://assets/sprites/weapons/held_armory_phantom_gold.png",
			"accent_color": Color("#ffd43b"),
			"dmg_bonus": 0.26, "cd_bonus": 0.12, "crit_bonus": 0.15, "hp_bonus": 0.0, "spd_bonus": 0.08,
			"vfx_tag": "gold_rail_strike",
			"desc": "【幽灵枪手】初始赋予[高斯步枪] · 暴击+15% · 全伤害+26% · 专属磁轨残影与暴击落雷"
		},

		# === 零号感染者 (infected) ===
		{
			"id": "wpn_infected_blue", "integrated_skin_id": "skin_infected_blue", "name": "裂骨荆棘触鞭", "rarity": "blue", "category": "class",
			"class_id": "infected", "class_name": "零号感染者", "cost": 1800, "base_weapon_id": "bone_whip",
			"held_texture": "res://assets/sprites/weapons/held_bone_whip.png",
			"accent_color": Color("#38bdf8"),
			"dmg_bonus": 0.14, "cd_bonus": 0.05, "crit_bonus": 0.0, "hp_bonus": 0.08, "spd_bonus": 0.0,
			"vfx_tag": "blue_whip",
			"desc": "【零号感染者】初始强化[骸骨触鞭] · 全伤害+14% · 生命+8%"
		},
		{
			"id": "wpn_infected_pink", "integrated_skin_id": "skin_infected_pink", "name": "腐化酸蚀母腺", "rarity": "pink", "category": "class",
			"class_id": "infected", "class_name": "零号感染者", "cost": 5500, "base_weapon_id": "acid_spit",
			"held_texture": "res://assets/sprites/weapons/held_armory_infected_pink.png",
			"accent_color": Color("#ff6eb4"),
			"dmg_bonus": 0.22, "cd_bonus": 0.07, "crit_bonus": 0.06, "hp_bonus": 0.12, "spd_bonus": 0.0,
			"vfx_tag": "pink_acid_rune",
			"desc": "【零号感染者】初始赋予[酸液喷吐] · 全伤害+22% · 专属毒雾符文光环"
		},
		{
			"id": "wpn_infected_gold", "integrated_skin_id": "skin_infected_gold", "name": "深渊寄生魔刃", "rarity": "gold", "category": "class",
			"class_id": "infected", "class_name": "零号感染者", "cost": 13500, "base_weapon_id": "bone_whip",
			"held_texture": "res://assets/sprites/weapons/held_armory_infected_gold.png",
			"accent_color": Color("#ffd43b"),
			"dmg_bonus": 0.30, "cd_bonus": 0.10, "crit_bonus": 0.10, "hp_bonus": 0.18, "spd_bonus": 0.05,
			"vfx_tag": "gold_abyss_slash",
			"desc": "【零号感染者】初始强化[骸骨触鞭] · 全伤害+30% · 生命+18% · 专属渊狱半月斩与寄生爆裂"
		},

		# === 通用神兵 (general) ===
		{
			"id": "wpn_gen_blue", "integrated_skin_id": "skin_universal_blue", "name": "战术穿甲突击步枪", "rarity": "blue", "category": "general",
			"class_id": "general", "class_name": "全职业通用", "cost": 1500, "base_weapon_id": "rifle",
			"held_texture": "res://assets/sprites/weapons/held_rifle.png",
			"accent_color": Color("#38bdf8"),
			"dmg_bonus": 0.10, "cd_bonus": 0.04, "crit_bonus": 0.04, "hp_bonus": 0.0, "spd_bonus": 0.06,
			"vfx_tag": "blue_gen_rifle",
			"desc": "【全职业通用】初始赋予[高斯步枪] · 全伤害+10% · 移速+6% · 暴击+4%"
		},
		{
			"id": "wpn_gen_pink", "integrated_skin_id": "skin_universal_pink", "name": "超导电磁锯轮", "rarity": "pink", "category": "general",
			"class_id": "general", "class_name": "全职业通用", "cost": 6000, "base_weapon_id": "saw",
			"held_texture": "res://assets/sprites/weapons/held_armory_gen_pink.png",
			"accent_color": Color("#ff6eb4"),
			"dmg_bonus": 0.18, "cd_bonus": 0.08, "crit_bonus": 0.10, "hp_bonus": 0.08, "spd_bonus": 0.04,
			"vfx_tag": "pink_energy_trail",
			"desc": "【全职业通用】初始赋予[猩红链锯] · 全伤害+18% · 暴击+10% · 专属超导能量拖尾"
		},
		{
			"id": "wpn_gen_gold", "integrated_skin_id": "skin_universal_gold", "name": "永恒星核光矛", "rarity": "gold", "category": "general",
			"class_id": "general", "class_name": "全职业通用", "cost": 14800, "base_weapon_id": "rifle",
			"held_texture": "res://assets/sprites/weapons/held_armory_gen_gold.png",
			"accent_color": Color("#ffd43b"),
			"dmg_bonus": 0.30, "cd_bonus": 0.12, "crit_bonus": 0.12, "hp_bonus": 0.12, "spd_bonus": 0.08,
			"vfx_tag": "gold_star_lance",
			"desc": "【全职业通用】初始赋予[高斯步枪] · 全伤害+30% · 冷却-12% · 暴击+12% · 专属星核落雷与符文光环"
		}
	]

static func get_weapon_def(wid: String) -> Dictionary:
	for wd: Dictionary in get_weapon_defs():
		if str(wd["id"]) == wid:
			return wd
	return {}

static func is_class_match(w_def: Dictionary, current_class_id: String) -> bool:
	if w_def.is_empty():
		return false
	var w_cid: String = str(w_def.get("class_id", ""))
	if w_cid == "" or w_cid == "general" or str(w_def.get("category", "")) == "general":
		return true
	if current_class_id == "":
		return false
	return w_cid == current_class_id

static func get_base_generic_bonuses(w_def: Dictionary) -> Dictionary:
	# 非本职装备仅生效基础通用属性（取消专属 crit_bonus / cd_bonus 与额外职业强化倍率）
	return {
		"dmg_bonus": minf(0.10, float(w_def.get("dmg_bonus", 0.0)) * 0.5),
		"hp_bonus": minf(0.08, float(w_def.get("hp_bonus", 0.0)) * 0.5),
		"spd_bonus": minf(0.04, float(w_def.get("spd_bonus", 0.0)) * 0.5),
		"crit_bonus": 0.0,
		"cd_bonus": 0.0
	}

static func get_effective_bonuses(wid: String, lv: int) -> Dictionary:
	var wd: Dictionary = get_weapon_def(wid)
	if wd.is_empty():
		return {}
	var eff_lv: int = clampi(lv, 1, MAX_WEAPON_LV)
	var lv_mult: float = 1.0 + float(eff_lv - 1) * 0.20
	return {
		"dmg_bonus": float(wd.get("dmg_bonus", 0.0)) * lv_mult,
		"cd_bonus": minf(0.30, float(wd.get("cd_bonus", 0.0)) * lv_mult),
		"crit_bonus": float(wd.get("crit_bonus", 0.0)) * lv_mult,
		"hp_bonus": float(wd.get("hp_bonus", 0.0)) * lv_mult,
		"spd_bonus": float(wd.get("spd_bonus", 0.0)) * lv_mult,
		"level": eff_lv
	}

static func get_integrated_skin_paths(wid: String) -> Dictionary:
	var wd: Dictionary = get_weapon_def(wid)
	var sid: String = str(wd.get("integrated_skin_id", ""))
	if sid == "":
		return {}
	var walk_p: String = "res://assets/sprites/skins/%s_walk4.png" % sid
	var idle_p: String = "res://assets/sprites/skins/%s.png" % sid
	if not ResourceLoader.exists(walk_p) or not ResourceLoader.exists(idle_p):
		return {}
	return {"skin_id": sid, "walk": walk_p, "idle": idle_p}

static func _rarity_rank(rarity: String) -> int:
	match rarity:
		"gold":
			return 3
		"pink":
			return 2
		"blue":
			return 1
		_:
			return 0

static func get_skin_paths_for_class_and_weapon(cid: String, wid: String) -> Dictionary:
	var wd: Dictionary = get_weapon_def(wid)
	if wd.is_empty():
		return {}
	# V31.0: Prioritize exact cross-class matrix sprite skin_<cid>_<weapon_key>
	if cid != "":
		var w_key: String = wid.trim_prefix("wpn_")
		var exact_sid: String = "skin_%s_%s" % [cid, w_key]
		var exact_w: String = "res://assets/sprites/skins/%s_walk4.png" % exact_sid
		var exact_i: String = "res://assets/sprites/skins/%s.png" % exact_sid
		if ResourceLoader.exists(exact_w) and ResourceLoader.exists(exact_i):
			return {"skin_id": exact_sid, "walk": exact_w, "idle": exact_i}
	var w_cid: String = str(wd.get("class_id", ""))
	var sid: String = ""
	if w_cid == "general" or str(wd.get("category", "")) == "general":
		var rar: String = str(wd.get("rarity", "blue"))
		if cid == "phantom" or cid == "":
			sid = "skin_universal_%s" % rar
		else:
			sid = "skin_%s_universal_%s" % [cid, rar]
		var wp_try: String = "res://assets/sprites/skins/%s_walk4.png" % sid
		var ip_try: String = "res://assets/sprites/skins/%s.png" % sid
		if not ResourceLoader.exists(wp_try) or not ResourceLoader.exists(ip_try):
			sid = str(wd.get("integrated_skin_id", ""))
	elif w_cid == cid or cid == "":
		sid = str(wd.get("integrated_skin_id", ""))
	else:
		return {}
	if sid == "":
		return {}
	var walk_p: String = "res://assets/sprites/skins/%s_walk4.png" % sid
	var idle_p: String = "res://assets/sprites/skins/%s.png" % sid
	if not ResourceLoader.exists(walk_p) or not ResourceLoader.exists(idle_p):
		return {}
	return {"skin_id": sid, "walk": walk_p, "idle": idle_p}

static func get_best_weapon_for_class(cid: String, owned_weapons: Array, weapon_levels: Dictionary) -> Dictionary:
	var best_class_wd: Dictionary = {}
	var best_class_score: int = -1
	var best_gen_wd: Dictionary = {}
	var best_gen_score: int = -1
	for wd: Dictionary in get_weapon_defs():
		var wid: String = str(wd.get("id", ""))
		if not owned_weapons.has(wid):
			continue
		var rar_r: int = _rarity_rank(str(wd.get("rarity", "blue")))
		var lv: int = clampi(int(weapon_levels.get(wid, 1)), 1, MAX_WEAPON_LV)
		var score: int = rar_r * 100 + lv
		var w_cid: String = str(wd.get("class_id", ""))
		if w_cid == cid and score > best_class_score:
			best_class_score = score
			best_class_wd = wd
		elif (w_cid == "general" or str(wd.get("category", "")) == "general") and score > best_gen_score:
			best_gen_score = score
			best_gen_wd = wd
	if not best_class_wd.is_empty():
		return best_class_wd.duplicate(true)
	if not best_gen_wd.is_empty():
		return best_gen_wd.duplicate(true)
	return {}
