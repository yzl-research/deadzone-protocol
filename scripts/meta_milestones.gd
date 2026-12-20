class_name MetaMilestones
extends RefCounted

const CLASS_SET_DMG_BONUS: float = 0.05
const CLASS_SET_REWARD_COINS: int = 1200

const CLASS_PET_SETS: Dictionary = {
	"mech": ["pet_mech_blue", "pet_mech_pink", "pet_mech_gold"],
	"bio": ["pet_bio_blue", "pet_bio_pink", "pet_bio_gold"],
	"demo": ["pet_demo_blue", "pet_demo_pink", "pet_demo_gold"],
	"phantom": ["pet_phantom_blue", "pet_phantom_pink", "pet_phantom_gold"],
	"infected": ["pet_infected_blue", "pet_infected_pink", "pet_infected_gold"],
}


static func get_all_defs() -> Array[Dictionary]:
	return [
		# ============ 职业专宠图鉴套装（5项：集齐3只永久+5%职业伤害 + 1200废土币） ============
		{
			"id": "set_mech",
			"category": "pet_set",
			"name": "战术机械师·全宠图鉴",
			"desc": "集齐战术机械师全部3只专宠（永久机械师伤害 +5%）",
			"metric": "pet_set",
			"class_id": "mech",
			"pet_ids": ["pet_mech_blue", "pet_mech_pink", "pet_mech_gold"],
			"target": 3,
			"reward_coins": CLASS_SET_REWARD_COINS,
			"dmg_bonus": CLASS_SET_DMG_BONUS,
			"accent": Color("#00d2ff"),
		},
		{
			"id": "set_bio",
			"category": "pet_set",
			"name": "生化战士·全宠图鉴",
			"desc": "集齐生化战士全部3只专宠（永久生化战士伤害 +5%）",
			"metric": "pet_set",
			"class_id": "bio",
			"pet_ids": ["pet_bio_blue", "pet_bio_pink", "pet_bio_gold"],
			"target": 3,
			"reward_coins": CLASS_SET_REWARD_COINS,
			"dmg_bonus": CLASS_SET_DMG_BONUS,
			"accent": Color("#ff3b5c"),
		},
		{
			"id": "set_demo",
			"category": "pet_set",
			"name": "爆破专家·全宠图鉴",
			"desc": "集齐爆破专家全部3只专宠（永久爆破专家伤害 +5%）",
			"metric": "pet_set",
			"class_id": "demo",
			"pet_ids": ["pet_demo_blue", "pet_demo_pink", "pet_demo_gold"],
			"target": 3,
			"reward_coins": CLASS_SET_REWARD_COINS,
			"dmg_bonus": CLASS_SET_DMG_BONUS,
			"accent": Color("#ff7b24"),
		},
		{
			"id": "set_phantom",
			"category": "pet_set",
			"name": "幽灵枪手·全宠图鉴",
			"desc": "集齐幽灵枪手全部3只专宠（永久幽灵枪手伤害 +5%）",
			"metric": "pet_set",
			"class_id": "phantom",
			"pet_ids": ["pet_phantom_blue", "pet_phantom_pink", "pet_phantom_gold"],
			"target": 3,
			"reward_coins": CLASS_SET_REWARD_COINS,
			"dmg_bonus": CLASS_SET_DMG_BONUS,
			"accent": Color("#c56cf0"),
		},
		{
			"id": "set_infected",
			"category": "pet_set",
			"name": "零号感染者·全宠图鉴",
			"desc": "集齐零号感染者全部3只专宠（永久零号感染者伤害 +5%）",
			"metric": "pet_set",
			"class_id": "infected",
			"pet_ids": ["pet_infected_blue", "pet_infected_pink", "pet_infected_gold"],
			"target": 3,
			"reward_coins": CLASS_SET_REWARD_COINS,
			"dmg_bonus": CLASS_SET_DMG_BONUS,
			"accent": Color("#ff1e56"),
		},

		# ============ 宠物总收藏里程碑（4项：3 / 8 / 14 / 20只） ============
		{
			"id": "col_pets_3",
			"category": "pet_total",
			"name": "废土驯兽入门",
			"desc": "累计拥有 3 只宠物",
			"metric": "pet_total",
			"class_id": "",
			"pet_ids": [],
			"target": 3,
			"reward_coins": 600,
			"dmg_bonus": 0.0,
			"accent": Color("#38bdf8"),
		},
		{
			"id": "col_pets_8",
			"category": "pet_total",
			"name": "战术编队成型",
			"desc": "累计拥有 8 只宠物",
			"metric": "pet_total",
			"class_id": "",
			"pet_ids": [],
			"target": 8,
			"reward_coins": 1500,
			"dmg_bonus": 0.0,
			"accent": Color("#c084fc"),
		},
		{
			"id": "col_pets_14",
			"category": "pet_total",
			"name": "精英宠群指挥官",
			"desc": "累计拥有 14 只宠物",
			"metric": "pet_total",
			"class_id": "",
			"pet_ids": [],
			"target": 14,
			"reward_coins": 3000,
			"dmg_bonus": 0.0,
			"accent": Color("#ff922b"),
		},
		{
			"id": "col_pets_20",
			"category": "pet_total",
			"name": "废土全图鉴霸主",
			"desc": "集齐商城全部 20 只宠物",
			"metric": "pet_total",
			"class_id": "",
			"pet_ids": [],
			"target": 20,
			"reward_coins": 6000,
			"dmg_bonus": 0.0,
			"accent": Color("#ffd43b"),
		},

		# ============ 生涯成就里程碑（8项：基于 SaveManager 既有统计字段） ============
		{
			"id": "ach_boss_1",
			"category": "career",
			"name": "首杀母体",
			"desc": "累计击杀 1 次终局 Boss",
			"metric": "boss_kills",
			"class_id": "",
			"pet_ids": [],
			"target": 1,
			"reward_coins": 500,
			"dmg_bonus": 0.0,
			"accent": Color("#2ef292"),
		},
		{
			"id": "ach_boss_5",
			"category": "career",
			"name": "尸王猎手",
			"desc": "累计击杀 5 次终局 Boss",
			"metric": "boss_kills",
			"class_id": "",
			"pet_ids": [],
			"target": 5,
			"reward_coins": 1200,
			"dmg_bonus": 0.0,
			"accent": Color("#ff6eb4"),
		},
		{
			"id": "ach_kills_1000",
			"category": "career",
			"name": "千人斩幸存者",
			"desc": "单局最高击杀数达到 1,000",
			"metric": "best_kills",
			"class_id": "",
			"pet_ids": [],
			"target": 1000,
			"reward_coins": 600,
			"dmg_bonus": 0.0,
			"accent": Color("#38bdf8"),
		},
		{
			"id": "ach_kills_10000",
			"category": "career",
			"name": "万尸终结者",
			"desc": "单局最高击杀数达到 10,000",
			"metric": "best_kills",
			"class_id": "",
			"pet_ids": [],
			"target": 10000,
			"reward_coins": 2000,
			"dmg_bonus": 0.0,
			"accent": Color("#ffd43b"),
		},
		{
			"id": "ach_hard_15k",
			"category": "career",
			"name": "困难战区先锋",
			"desc": "困难模式最高得分达到 15,000",
			"metric": "best_score_hard",
			"class_id": "",
			"pet_ids": [],
			"target": 15000,
			"reward_coins": 1000,
			"dmg_bonus": 0.0,
			"accent": Color("#ff922b"),
		},
		{
			"id": "ach_hell_25k",
			"category": "career",
			"name": "地狱协议破局者",
			"desc": "地狱模式最高得分达到 25,000",
			"metric": "best_score_hell",
			"class_id": "",
			"pet_ids": [],
			"target": 25000,
			"reward_coins": 1800,
			"dmg_bonus": 0.0,
			"accent": Color("#ff3b5c"),
		},
		{
			"id": "ach_endless_2",
			"category": "career",
			"name": "无尽轮回行者",
			"desc": "无尽模式最高抵达第 2 轮回",
			"metric": "best_endless_loop",
			"class_id": "",
			"pet_ids": [],
			"target": 2,
			"reward_coins": 1500,
			"dmg_bonus": 0.0,
			"accent": Color("#c56cf0"),
		},
		{
			"id": "ach_infected_unlock",
			"category": "career",
			"name": "零号觉醒",
			"desc": "解锁隐藏职业【零号感染者】",
			"metric": "infected_unlocked",
			"class_id": "",
			"pet_ids": [],
			"target": 1,
			"reward_coins": 1200,
			"dmg_bonus": 0.0,
			"accent": Color("#ff1e56"),
		},
	]


static func get_def(milestone_id: String) -> Dictionary:
	for def: Dictionary in get_all_defs():
		if str(def.get("id", "")) == milestone_id:
			return def
	return {}


static func get_defs_by_category(category: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for def: Dictionary in get_all_defs():
		if str(def.get("category", "")) == category:
			out.append(def)
	return out


static func get_class_set_pet_ids(class_id: String) -> Array[String]:
	var out: Array[String] = []
	if not CLASS_PET_SETS.has(class_id):
		return out
	var raw: Array = CLASS_PET_SETS[class_id] as Array
	for item: Variant in raw:
		out.append(str(item))
	return out


static func get_class_collection_dmg_bonus(class_id: String, owned_pets: Array[String]) -> float:
	if not CLASS_PET_SETS.has(class_id) or owned_pets.is_empty():
		return 0.0
	var req_pets: Array = CLASS_PET_SETS[class_id] as Array
	if req_pets.is_empty():
		return 0.0
	for pid_var: Variant in req_pets:
		if not owned_pets.has(str(pid_var)):
			return 0.0
	return CLASS_SET_DMG_BONUS


static func evaluate_progress(def: Dictionary, save_mgr: Node, claimed_ids: Array[String] = []) -> Dictionary:
	var effective_claimed: Array[String] = claimed_ids
	if effective_claimed.is_empty() and save_mgr != null:
		effective_claimed = _extract_string_array(save_mgr.get("claimed_milestones"))
	return _evaluate_with_claimed(def, save_mgr, effective_claimed)


static func count_claimable(save_mgr: Node, claimed_ids: Array[String]) -> int:
	var total: int = 0
	for def: Dictionary in get_all_defs():
		var progress: Dictionary = _evaluate_with_claimed(def, save_mgr, claimed_ids)
		if bool(progress.get("claimable", false)):
			total += 1
	return total


static func _evaluate_with_claimed(def: Dictionary, save_mgr: Node, claimed_ids: Array[String]) -> Dictionary:
	var mid: String = str(def.get("id", ""))
	var target: int = maxi(1, int(def.get("target", 1)))
	var current: int = _read_metric_value(def, save_mgr)
	var completed: bool = current >= target
	var claimed: bool = mid != "" and claimed_ids.has(mid)
	var claimable: bool = completed and not claimed
	return {
		"current": current,
		"target": target,
		"completed": completed,
		"claimed": claimed,
		"claimable": claimable,
	}


static func _read_metric_value(def: Dictionary, save_mgr: Node) -> int:
	if save_mgr == null:
		return 0
	var metric: String = str(def.get("metric", ""))
	match metric:
		"pet_set":
			var owned: Array[String] = _extract_string_array(save_mgr.get("owned_pets"))
			var class_id: String = str(def.get("class_id", ""))
			var req_pets: Array[String] = get_class_set_pet_ids(class_id)
			var count: int = 0
			for pid: String in req_pets:
				if owned.has(pid):
					count += 1
			return count
		"pet_total":
			var owned_all: Array[String] = _extract_string_array(save_mgr.get("owned_pets"))
			return _count_unique_nonempty(owned_all)
		"boss_kills":
			return _read_int(save_mgr, "boss_kills")
		"best_kills":
			return _read_int(save_mgr, "best_kills")
		"best_score_hard":
			return _read_best_score(save_mgr, "hard")
		"best_score_hell":
			return _read_best_score(save_mgr, "hell")
		"best_endless_loop":
			return _read_int(save_mgr, "best_endless_loop")
		"infected_unlocked":
			return 1 if _read_bool(save_mgr, "infected_unlocked") else 0
		_:
			return 0


static func _read_int(save_mgr: Node, prop_name: String) -> int:
	var raw: Variant = save_mgr.get(prop_name)
	if raw == null:
		return 0
	return maxi(0, int(raw))


static func _read_bool(save_mgr: Node, prop_name: String) -> bool:
	var raw: Variant = save_mgr.get(prop_name)
	if raw == null:
		return false
	return bool(raw)


static func _read_best_score(save_mgr: Node, diff_id: String) -> int:
	var raw_scores: Variant = save_mgr.get("best_scores")
	if typeof(raw_scores) == TYPE_DICTIONARY:
		var scores: Dictionary = raw_scores as Dictionary
		var val: Variant = scores.get(diff_id, 0)
		return maxi(0, int(val)) if val != null else 0
	return 0


static func _extract_string_array(raw: Variant) -> Array[String]:
	var out: Array[String] = []
	if typeof(raw) != TYPE_ARRAY:
		return out
	for item: Variant in (raw as Array):
		out.append(str(item))
	return out


static func _count_unique_nonempty(items: Array[String]) -> int:
	var seen: Dictionary = {}
	for s: String in items:
		if s != "" and not seen.has(s):
			seen[s] = true
	return seen.size()
