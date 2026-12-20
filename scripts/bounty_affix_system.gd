class_name BountyAffixSystem
extends RefCounted

const DAILY_BOUNTY_COUNT: int = 3

static func get_affix_defs() -> Array[Dictionary]:
	return [
		{
			"id": "blood_frenzy",
			"name": "狂暴血潮",
			"desc": "丧尸移速 +22% · 刷怪频率 +18%",
			"reward_desc": "废土币 +25% · 得分 +20%",
			"hp_mult": 1.0,
			"dmg_mult": 1.0,
			"spd_mult": 1.22,
			"spawn_mult": 1.18,
			"elite_mult": 1.0,
			"player_hp_mult": 1.0,
			"player_dmg_mult": 1.0,
			"xp_mult": 1.0,
			"coin_bonus": 0.25,
			"score_bonus": 0.20,
			"accent": Color("#ff5c72")
		},
		{
			"id": "iron_horde",
			"name": "钢铁尸壳",
			"desc": "丧尸生命 +35%",
			"reward_desc": "废土币 +30% · 得分 +25%",
			"hp_mult": 1.35,
			"dmg_mult": 1.0,
			"spd_mult": 1.0,
			"spawn_mult": 1.0,
			"elite_mult": 1.0,
			"player_hp_mult": 1.0,
			"player_dmg_mult": 1.0,
			"xp_mult": 1.0,
			"coin_bonus": 0.30,
			"score_bonus": 0.25,
			"accent": Color("#94a3b8")
		},
		{
			"id": "fragile_core",
			"name": "玻璃大炮",
			"desc": "玩家最大生命 -25%",
			"reward_desc": "全伤害 +20% · 废土币 +25% · 得分 +20%",
			"hp_mult": 1.0,
			"dmg_mult": 1.0,
			"spd_mult": 1.0,
			"spawn_mult": 1.0,
			"elite_mult": 1.0,
			"player_hp_mult": 0.75,
			"player_dmg_mult": 1.20,
			"xp_mult": 1.0,
			"coin_bonus": 0.25,
			"score_bonus": 0.20,
			"accent": Color("#ffd43b")
		},
		{
			"id": "acid_rain",
			"name": "高危腐潮",
			"desc": "丧尸伤害 +30%",
			"reward_desc": "经验获取 +15% · 废土币 +25% · 得分 +20%",
			"hp_mult": 1.0,
			"dmg_mult": 1.30,
			"spd_mult": 1.0,
			"spawn_mult": 1.0,
			"elite_mult": 1.0,
			"player_hp_mult": 1.0,
			"player_dmg_mult": 1.0,
			"xp_mult": 1.15,
			"coin_bonus": 0.25,
			"score_bonus": 0.20,
			"accent": Color("#2ef292")
		},
		{
			"id": "elite_surge",
			"name": "精英围猎",
			"desc": "精英/Boss 生命 +30% · 精英间隔 -20%",
			"reward_desc": "废土币 +35% · 得分 +30%",
			"hp_mult": 1.0,
			"dmg_mult": 1.0,
			"spd_mult": 1.0,
			"spawn_mult": 1.0,
			"elite_mult": 1.30,
			"elite_cd_mult": 0.80,
			"player_hp_mult": 1.0,
			"player_dmg_mult": 1.0,
			"xp_mult": 1.0,
			"coin_bonus": 0.35,
			"score_bonus": 0.30,
			"accent": Color("#c56cf0")
		}
	]

static func get_affix_def(aid: String) -> Dictionary:
	for a: Dictionary in get_affix_defs():
		if str(a["id"]) == aid:
			return a
	return {}

static func get_combined_affix_mods(affix_ids: Array[String]) -> Dictionary:
	var out: Dictionary = {
		"hp_mult": 1.0,
		"dmg_mult": 1.0,
		"spd_mult": 1.0,
		"spawn_mult": 1.0,
		"elite_mult": 1.0,
		"elite_cd_mult": 1.0,
		"player_hp_mult": 1.0,
		"player_dmg_mult": 1.0,
		"xp_mult": 1.0,
		"coin_mult": 1.0,
		"score_mult": 1.0,
		"count": 0
	}
	var seen: Dictionary = {}
	var coin_bonus_sum: float = 0.0
	var score_bonus_sum: float = 0.0
	for aid: String in affix_ids:
		if seen.has(aid):
			continue
		var def: Dictionary = get_affix_def(aid)
		if def.is_empty():
			continue
		seen[aid] = true
		out["count"] = int(out["count"]) + 1
		out["hp_mult"] = float(out["hp_mult"]) * float(def.get("hp_mult", 1.0))
		out["dmg_mult"] = float(out["dmg_mult"]) * float(def.get("dmg_mult", 1.0))
		out["spd_mult"] = float(out["spd_mult"]) * float(def.get("spd_mult", 1.0))
		out["spawn_mult"] = float(out["spawn_mult"]) * float(def.get("spawn_mult", 1.0))
		out["elite_mult"] = float(out["elite_mult"]) * float(def.get("elite_mult", 1.0))
		out["elite_cd_mult"] = float(out["elite_cd_mult"]) * float(def.get("elite_cd_mult", 1.0))
		out["player_hp_mult"] = float(out["player_hp_mult"]) * float(def.get("player_hp_mult", 1.0))
		out["player_dmg_mult"] = float(out["player_dmg_mult"]) * float(def.get("player_dmg_mult", 1.0))
		out["xp_mult"] = float(out["xp_mult"]) * float(def.get("xp_mult", 1.0))
		coin_bonus_sum += float(def.get("coin_bonus", 0.0))
		score_bonus_sum += float(def.get("score_bonus", 0.0))
	out["coin_mult"] = 1.0 + coin_bonus_sum
	out["score_mult"] = 1.0 + score_bonus_sum
	return out

static func get_bounty_pool() -> Array[Dictionary]:
	return [
		{
			"id": "bounty_kills_600",
			"name": "清理隔离区",
			"desc": "今日累计击杀 600 名丧尸",
			"metric": "kills",
			"target": 600,
			"reward_coins": 450,
			"accent": Color("#ff5c72")
		},
		{
			"id": "bounty_boss_1",
			"name": "斩首行动",
			"desc": "今日累计击杀 1 名 Boss",
			"metric": "boss_kills",
			"target": 1,
			"reward_coins": 550,
			"accent": Color("#ffd43b")
		},
		{
			"id": "bounty_survive_300",
			"name": "防线坚守",
			"desc": "单局存活达到 300 秒 (5分钟)",
			"metric": "best_run_sec",
			"target": 300,
			"reward_coins": 500,
			"accent": Color("#29e3ff")
		},
		{
			"id": "bounty_evo_2",
			"name": "重火力整备",
			"desc": "今日累计触发 2 次武器重火力质变",
			"metric": "evolutions",
			"target": 2,
			"reward_coins": 600,
			"accent": Color("#ff9f43")
		},
		{
			"id": "bounty_synergy_1",
			"name": "双核协同",
			"desc": "今日激活 1 次双满级自动协同",
			"metric": "synergies",
			"target": 1,
			"reward_coins": 650,
			"accent": Color("#c56cf0")
		},
		{
			"id": "bounty_affix_run",
			"name": "高危特遣",
			"desc": "携带 ≥2 个挑战词缀完成 1 局且存活 ≥120 秒",
			"metric": "affix_runs",
			"target": 1,
			"reward_coins": 750,
			"accent": Color("#2ef292")
		}
	]

static func _hash_date_seed(date_str: String) -> int:
	var h: int = 2166136261
	for i: int in range(date_str.length()):
		h = int((h ^ date_str.unicode_at(i)) * 16777619) & 0x7FFFFFFF
	return h

static func get_daily_bounties(date_str: String = "") -> Array[Dictionary]:
	var d_str: String = date_str if date_str != "" else Time.get_date_string_from_system()
	var pool: Array[Dictionary] = get_bounty_pool()
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = _hash_date_seed(d_str)
	var indices: Array[int] = []
	for i: int in range(pool.size()):
		indices.append(i)
	for i: int in range(indices.size() - 1, 0, -1):
		var j: int = rng.randi_range(0, i)
		var tmp: int = indices[i]
		indices[i] = indices[j]
		indices[j] = tmp
	var out: Array[Dictionary] = []
	for k: int in range(mini(DAILY_BOUNTY_COUNT, indices.size())):
		out.append(pool[indices[k]])
	return out

static func evaluate_bounty_progress(def: Dictionary, daily_state: Dictionary) -> Dictionary:
	var bid: String = str(def.get("id", ""))
	var metric: String = str(def.get("metric", ""))
	var target: int = maxi(1, int(def.get("target", 1)))
	var progress: int = maxi(0, int(daily_state.get(metric, 0)))
	var claimed_list: Array = daily_state.get("claimed_ids", []) as Array
	var is_claimed: bool = claimed_list.has(bid)
	var completed: bool = progress >= target
	return {
		"progress": mini(progress, target),
		"target": target,
		"completed": completed,
		"claimed": is_claimed,
		"claimable": completed and not is_claimed
	}
