class_name PerkRegistry
extends RefCounted

static var _cached: Array[Dictionary] = []

static func get_all_perks() -> Array[Dictionary]:
	if _cached.is_empty():
		_cached = [
			# bio (3 exclusive)
			{
				"id": "bio_crimson_cleave", "class_id": "bio", "name": "血月斩波",
				"desc": "近战/环绕范围 +22% · 近战命中释放半月血气斩波",
				"max_lv": 3, "icon": "res://assets/ui/icon_perk_bio_crimson_cleave.png", "color": Color("#ff3b5c")
			},
			{
				"id": "bio_blood_overflow", "class_id": "bio", "name": "血盾溢流",
				"desc": "过量治疗转化为血盾（+35%/级）· 满血近战伤害 +18%",
				"max_lv": 3, "icon": "res://assets/ui/icon_perk_bio_blood_overflow.png", "color": Color("#ff3b5c")
			},
			{
				"id": "bio_gore_nova", "class_id": "bio", "name": "贴身血爆",
				"desc": "受击或每 4 次近战命中触发 150px 猩红血爆击退",
				"max_lv": 3, "icon": "res://assets/ui/icon_perk_bio_gore_nova.png", "color": Color("#ff3b5c")
			},
			# demo (3 exclusive)
			{
				"id": "demo_thermo_stack", "class_id": "demo", "name": "热能叠层",
				"desc": "火/电/爆破命中叠热核印记 · 满 4 层触发范围殉爆",
				"max_lv": 3, "icon": "res://assets/ui/icon_perk_demo_thermo_stack.png", "color": Color("#ff7b24")
			},
			{
				"id": "demo_chain_detonate", "class_id": "demo", "name": "连锁殉爆",
				"desc": "灼烧/感电敌怪死亡时 45%/级 触发连锁爆破与传染",
				"max_lv": 3, "icon": "res://assets/ui/icon_perk_demo_chain_detonate.png", "color": Color("#ff7b24")
			},
			{
				"id": "demo_rune_matrix", "class_id": "demo", "name": "爆破符阵",
				"desc": "爆破范围 +18%/级 · 爆破点残留 3s 元素符文阵",
				"max_lv": 3, "icon": "res://assets/ui/icon_perk_demo_rune_matrix.png", "color": Color("#ff7b24")
			},
			# mech (3 exclusive)
			{
				"id": "mech_perma_turret", "class_id": "mech", "name": "常驻工程阵地",
				"desc": "部署常驻重型炮台（Lv.3 双座）与主动炮台协同射击",
				"max_lv": 3, "icon": "res://assets/ui/icon_perk_mech_perma_turret.png", "color": Color("#00d2ff")
			},
			{
				"id": "mech_arc_inherit", "class_id": "mech", "name": "电弧同步继承",
				"desc": "炮台与无人机继承主武器电弧链跳（+2跳/级）与暴击",
				"max_lv": 3, "icon": "res://assets/ui/icon_perk_mech_arc_inherit.png", "color": Color("#00d2ff")
			},
			{
				"id": "mech_field_overclock", "class_id": "mech", "name": "阵地超频矩阵",
				"desc": "炮台存在时全武器冷却 -8%/级 · 炮击触发电磁脉冲",
				"max_lv": 3, "icon": "res://assets/ui/icon_perk_mech_field_overclock.png", "color": Color("#00d2ff")
			},
			# phantom (3 exclusive)
			{
				"id": "phantom_far_snipe", "class_id": "phantom", "name": "超距狙杀",
				"desc": "距离越远/移速越快伤害与暴击越高（至多 +32%/级）",
				"max_lv": 3, "icon": "res://assets/ui/icon_perk_phantom_far_snipe.png", "color": Color("#c56cf0")
			},
			{
				"id": "phantom_crit_ricochet", "class_id": "phantom", "name": "暴击弹射",
				"desc": "暴击命中自动弹射至附近 +1/+2/+3 名敌人",
				"max_lv": 3, "icon": "res://assets/ui/icon_perk_phantom_crit_ricochet.png", "color": Color("#c56cf0")
			},
			{
				"id": "phantom_exec_mark", "class_id": "phantom", "name": "千刃死印",
				"desc": "暴击施加死印 · 叠满 3 层或半血以下触发处决真伤",
				"max_lv": 3, "icon": "res://assets/ui/icon_perk_phantom_exec_mark.png", "color": Color("#c56cf0")
			},
			# 3 Universal mechanic cards
			{
				"id": "uni_ricochet", "class_id": "", "name": "跳弹折射",
				"desc": "弹道类攻击额外弹射 +1 次/级",
				"max_lv": 3, "icon": "res://assets/ui/icon_perk_uni_ricochet.png", "color": Color("#2ef292")
			},
			{
				"id": "uni_split", "class_id": "", "name": "多重分裂",
				"desc": "弹道/飞刃/导弹齐射数 +1/级",
				"max_lv": 3, "icon": "res://assets/ui/icon_perk_uni_split.png", "color": Color("#2ef292")
			},
			{
				"id": "uni_momentum", "class_id": "", "name": "疾驰蓄能",
				"desc": "持续移动叠层：最高全伤 +24%/级 与移速 +12%",
				"max_lv": 3, "icon": "res://assets/ui/icon_perk_uni_momentum.png", "color": Color("#2ef292")
			}
		]
	return _cached

static func get_perk_def(pid: String) -> Dictionary:
	for d: Dictionary in get_all_perks():
		if str(d["id"]) == pid:
			return d
	return {}

static func get_available_perks(active_class: String, current_perks: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for d: Dictionary in get_all_perks():
		var cid: String = str(d["class_id"])
		if cid != "" and cid != active_class:
			continue
		var pid: String = str(d["id"])
		var lv: int = int(current_perks.get(pid, 0))
		if lv >= int(d["max_lv"]):
			continue
		out.append(d)
	return out
