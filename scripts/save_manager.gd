extends Node

const SAVE_PATH: String = "user://deadzone_save.json"
const SAVE_TMP_PATH: String = "user://deadzone_save.tmp"
const SAVE_BAK_PATH: String = "user://deadzone_save.bak"
const MID_RUN_PATH: String = "user://deadzone_midrun.json"
const MID_RUN_TMP_PATH: String = "user://deadzone_midrun.tmp"
const SAVE_VERSION: int = 9

# V43.0 运行时内存态开发者开关（绝不写入 save_data()）
var dev_mode_enabled: bool = false
var dev_unlock_all: bool = false
var dev_god_mode: bool = false
const MAX_TALENT_LV: int = 8
const FREE_CHIP_REROLLS: int = 3
var last_save_error: Error = OK

var scrap_coins: int = 0
var best_time_sec: int = 0
var best_kills: int = 0
var boss_kills: int = 0
var selected_difficulty: String = "easy"
var selected_biome: String = "highway"
var cleared_stages: Array[String] = []
var unlocked_endings: Array[String] = []
var collected_lore: Array[String] = []
var seen_chapter_intros: Array[String] = []
var best_endless_loop: int = 0
var bgm_enabled: bool = true
var sfx_enabled: bool = true
var shake_enabled: bool = true
var master_vol: float = 1.0
var bgm_vol: float = 0.85
var sfx_vol: float = 0.90
var flash_enabled: bool = true
var haptics_enabled: bool = true
var damage_numbers_mode: int = 0
var vfx_mode: int = 0
var target_fps: int = 60
var equipped_chip: String = ""
var owned_pets: Array[String] = []
var equipped_pet: String = ""
var owned_weapons: Array[String] = []
var equipped_weapon: String = ""
var weapon_levels: Dictionary = {}
var infected_unlocked: bool = false
var first_run_done: bool = false
var claimed_milestones: Array[String] = []
var fixed_joystick: bool = false
var active_affixes: Array[String] = []
var daily_bounty_state: Dictionary = {"date": "", "kills": 0, "boss_kills": 0, "best_run_sec": 0, "evolutions": 0, "synergies": 0, "affix_runs": 0, "claimed_ids": []}
var best_scores: Dictionary = {
	"easy": 0,
	"hard": 0,
	"hell": 0,
	"endless": 0
}

func _ready() -> void:
	load_data()
	Engine.max_fps = target_fps
	ensure_daily_bounties_current()

func _try_parse_file(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return null
	var raw: String = f.get_as_text()
	f.close()
	if raw.strip_edges() == "":
		return null
	var parsed: Variant = JSON.parse_string(raw)
	if typeof(parsed) != TYPE_DICTIONARY:
		return null
	return parsed

func load_data() -> void:
	var parsed: Variant = _try_parse_file(SAVE_PATH)
	if parsed == null:
		parsed = _try_parse_file(SAVE_BAK_PATH)
		if parsed != null:
			push_warning("SaveManager: primary save corrupted/missing, recovered from backup.")
	if parsed == null:
		return
	var data: Dictionary = parsed as Dictionary
	var loaded_ver: int = int(data.get("schema_version", 1))
	if loaded_ver < SAVE_VERSION:
		data = _migrate_save_data(data, loaded_ver)
	scrap_coins = maxi(0, int(data.get("scrap_coins", scrap_coins)))
	best_time_sec = maxi(0, int(data.get("best_time_sec", 0)))
	best_kills = maxi(0, int(data.get("best_kills", 0)))
	boss_kills = maxi(0, int(data.get("boss_kills", 0)))
	var saved_diff: String = str(data.get("selected_difficulty", "easy"))
	selected_difficulty = saved_diff if best_scores.has(saved_diff) else "easy"
	best_endless_loop = maxi(0, int(data.get("best_endless_loop", 0)))
	bgm_enabled = bool(data.get("bgm_enabled", true))
	sfx_enabled = bool(data.get("sfx_enabled", true))
	shake_enabled = bool(data.get("shake_enabled", true))
	master_vol = clampf(float(data.get("master_vol", 1.0)), 0.0, 1.0)
	bgm_vol = clampf(float(data.get("bgm_vol", 0.85)), 0.0, 1.0)
	sfx_vol = clampf(float(data.get("sfx_vol", 0.90)), 0.0, 1.0)
	flash_enabled = bool(data.get("flash_enabled", true))
	haptics_enabled = bool(data.get("haptics_enabled", true))
	damage_numbers_mode = clampi(int(data.get("damage_numbers_mode", 0)), 0, 2)
	vfx_mode = clampi(int(data.get("vfx_mode", 0)), 0, 1)
	var raw_fps: int = int(data.get("target_fps", 60))
	target_fps = raw_fps if (raw_fps == 0 or raw_fps == 30 or raw_fps == 60) else 60
	infected_unlocked = bool(data.get("infected_v5_unlocked", false))
	first_run_done = bool(data.get("first_run_done", best_time_sec > 0 or best_kills > 0))
	cleared_stages.clear()
	if data.has("cleared_stages") and typeof(data["cleared_stages"]) == TYPE_ARRAY:
		for st_var: Variant in (data["cleared_stages"] as Array):
			var sid: String = StageBiomeSystem.normalize_id(str(st_var))
			if sid != "" and not cleared_stages.has(sid):
				cleared_stages.append(sid)
	unlocked_endings.clear()
	if data.has("unlocked_endings") and typeof(data["unlocked_endings"]) == TYPE_ARRAY:
		for ed_var: Variant in (data["unlocked_endings"] as Array):
			var eid: String = str(ed_var).strip_edges()
			if eid != "" and not unlocked_endings.has(eid):
				unlocked_endings.append(eid)
	collected_lore.clear()
	if data.has("collected_lore") and typeof(data["collected_lore"]) == TYPE_ARRAY:
		for lr_var: Variant in (data["collected_lore"] as Array):
			var lid: String = str(lr_var).strip_edges()
			if lid != "" and not collected_lore.has(lid):
				collected_lore.append(lid)
	seen_chapter_intros.clear()
	if data.has("seen_chapter_intros") and typeof(data["seen_chapter_intros"]) == TYPE_ARRAY:
		for si_var: Variant in (data["seen_chapter_intros"] as Array):
			var sid_i: String = StageBiomeSystem.normalize_id(str(si_var))
			if sid_i != "" and not seen_chapter_intros.has(sid_i):
				seen_chapter_intros.append(sid_i)
	var saved_biome: String = str(data.get("selected_biome", "highway"))
	var resolved_biome: String = StageBiomeSystem.normalize_id(saved_biome)
	selected_biome = resolved_biome if is_stage_unlocked(resolved_biome) else "highway"
	fixed_joystick = bool(data.get("fixed_joystick", false))
	claimed_milestones.clear()
	if data.has("claimed_milestones") and typeof(data["claimed_milestones"]) == TYPE_ARRAY:
		for m_var: Variant in (data["claimed_milestones"] as Array):
			var mid: String = str(m_var)
			if mid != "" and not claimed_milestones.has(mid):
				claimed_milestones.append(mid)
	owned_pets.clear()
	if data.has("owned_pets") and typeof(data["owned_pets"]) == TYPE_ARRAY:
		for p_var: Variant in (data["owned_pets"] as Array):
			var pid: String = str(p_var)
			if not owned_pets.has(pid):
				owned_pets.append(pid)
	var legacy_pet_map: Dictionary = {
		"pet_drone": "pet_mech_pink", "pet_drone_mk1": "pet_mech_blue", "pet_drone_mk2": "pet_mech_pink", "pet_drone_mk3": "pet_mech_gold",
		"pet_hound": "pet_bio_pink", "pet_hound_mk1": "pet_bio_blue", "pet_hound_mk2": "pet_bio_pink", "pet_hound_mk3": "pet_bio_gold",
		"pet_salamander": "pet_demo_pink", "pet_salamander_mk1": "pet_demo_blue", "pet_salamander_mk2": "pet_demo_pink", "pet_salamander_mk3": "pet_demo_gold",
		"pet_owl": "pet_phantom_pink", "pet_owl_mk1": "pet_phantom_blue", "pet_owl_mk2": "pet_phantom_pink", "pet_owl_mk3": "pet_phantom_gold",
		"pet_broodling": "pet_infected_gold", "pet_broodling_mk1": "pet_infected_blue", "pet_broodling_mk2": "pet_infected_pink", "pet_broodling_mk3": "pet_infected_gold"
	}
	for pi: int in range(owned_pets.size()):
		var old_id: String = owned_pets[pi]
		if legacy_pet_map.has(old_id):
			owned_pets[pi] = str(legacy_pet_map[old_id])
	active_affixes.clear()
	if data.has("active_affixes") and typeof(data["active_affixes"]) == TYPE_ARRAY:
		for a_var: Variant in (data["active_affixes"] as Array):
			var aid: String = str(a_var)
			if aid != "" and not BountyAffixSystem.get_affix_def(aid).is_empty() and not active_affixes.has(aid):
				active_affixes.append(aid)
	if data.has("daily_bounty_state") and typeof(data["daily_bounty_state"]) == TYPE_DICTIONARY:
		var dbs: Dictionary = data["daily_bounty_state"] as Dictionary
		var claimed_arr: Array = []
		if dbs.has("claimed_ids") and typeof(dbs["claimed_ids"]) == TYPE_ARRAY:
			for cid_v: Variant in (dbs["claimed_ids"] as Array):
				var cid: String = str(cid_v)
				if cid != "" and not claimed_arr.has(cid):
					claimed_arr.append(cid)
		daily_bounty_state = {
			"date": str(dbs.get("date", "")),
			"kills": maxi(0, int(dbs.get("kills", 0))),
			"boss_kills": maxi(0, int(dbs.get("boss_kills", 0))),
			"best_run_sec": maxi(0, int(dbs.get("best_run_sec", 0))),
			"evolutions": maxi(0, int(dbs.get("evolutions", 0))),
			"synergies": maxi(0, int(dbs.get("synergies", 0))),
			"affix_runs": maxi(0, int(dbs.get("affix_runs", 0))),
			"claimed_ids": claimed_arr
		}
	ensure_daily_bounties_current()
	var saved_pet: String = str(data.get("equipped_pet", ""))
	if legacy_pet_map.has(saved_pet):
		saved_pet = str(legacy_pet_map[saved_pet])
	equipped_pet = saved_pet if (saved_pet != "" and owned_pets.has(saved_pet)) else ""
	owned_weapons.clear()
	if data.has("owned_weapons") and typeof(data["owned_weapons"]) == TYPE_ARRAY:
		for w_var: Variant in (data["owned_weapons"] as Array):
			var wid: String = str(w_var)
			if wid != "" and not owned_weapons.has(wid) and not ArmoryWeaponSystem.get_weapon_def(wid).is_empty():
				owned_weapons.append(wid)
	weapon_levels.clear()
	if data.has("weapon_levels") and typeof(data["weapon_levels"]) == TYPE_DICTIONARY:
		var wl: Dictionary = data["weapon_levels"] as Dictionary
		for wk: Variant in wl.keys():
			var wks: String = str(wk)
			if owned_weapons.has(wks):
				weapon_levels[wks] = clampi(int(wl[wk]), 1, ArmoryWeaponSystem.MAX_WEAPON_LV)
	for ow: String in owned_weapons:
		if not weapon_levels.has(ow):
			weapon_levels[ow] = 1
	var saved_wpn: String = str(data.get("equipped_weapon", ""))
	equipped_weapon = saved_wpn if (saved_wpn != "" and owned_weapons.has(saved_wpn)) else ""
	if data.has("best_scores") and typeof(data["best_scores"]) == TYPE_DICTIONARY:
		var bs: Dictionary = data["best_scores"] as Dictionary
		for k_var: Variant in best_scores.keys():
			var k: String = str(k_var)
			best_scores[k] = maxi(0, int(bs.get(k, 0)))

func _migrate_save_data(raw: Dictionary, from_ver: int) -> Dictionary:
	var migrated: Dictionary = raw.duplicate(true)
	if from_ver < 2:
		if not migrated.has("first_run_done"):
			migrated["first_run_done"] = int(migrated.get("best_time_sec", 0)) > 0 or int(migrated.get("best_kills", 0)) > 0
	if from_ver < 4:
		var refund: int = 0
		if migrated.has("talents") and typeof(migrated["talents"]) == TYPE_DICTIONARY:
			var td: Dictionary = migrated["talents"] as Dictionary
			for tk: Variant in td.keys():
				var lv: int = clampi(int(td[tk]), 0, MAX_TALENT_LV)
				for i: int in range(lv):
					refund += 100 + i * 140 + i * i * 40
			migrated.erase("talents")
		if migrated.has("unlocked_chips") and typeof(migrated["unlocked_chips"]) == TYPE_ARRAY:
			var old_costs: Dictionary = {"magnet_xp": 260, "split": 320, "corpse_boom": 380, "drone_squad": 480, "vamp_core": 480}
			for c_var: Variant in (migrated["unlocked_chips"] as Array):
				refund += int(old_costs.get(str(c_var), 300))
			migrated.erase("unlocked_chips")
		migrated["equipped_chip"] = ""
		if not migrated.has("owned_pets"):
			migrated["owned_pets"] = []
		if not migrated.has("equipped_pet"):
			migrated["equipped_pet"] = ""
		if refund > 0:
			migrated["scrap_coins"] = int(migrated.get("scrap_coins", 0)) + refund
	if from_ver < 5:
		migrated["equipped_pet"] = ""
	if from_ver < 6:
		if not migrated.has("active_affixes"):
			migrated["active_affixes"] = []
		if not migrated.has("daily_bounty_state"):
			migrated["daily_bounty_state"] = {"date": "", "kills": 0, "boss_kills": 0, "best_run_sec": 0, "evolutions": 0, "synergies": 0, "affix_runs": 0, "claimed_ids": []}
	if from_ver < 7:
		if not migrated.has("owned_weapons"):
			migrated["owned_weapons"] = []
		if not migrated.has("equipped_weapon"):
			migrated["equipped_weapon"] = ""
		if not migrated.has("weapon_levels"):
			migrated["weapon_levels"] = {}
	if from_ver < 8:
		if not migrated.has("cleared_stages"):
			migrated["cleared_stages"] = []
		if not migrated.has("unlocked_endings"):
			migrated["unlocked_endings"] = []
		if not migrated.has("collected_lore"):
			migrated["collected_lore"] = []
		var old_b: String = str(migrated.get("selected_biome", "highway"))
		if old_b == "wasteland" or old_b == "":
			migrated["selected_biome"] = "highway"
	if from_ver < 9:
		if not migrated.has("seen_chapter_intros"):
			migrated["seen_chapter_intros"] = []
	migrated["schema_version"] = SAVE_VERSION
	return migrated

func save_data() -> void:
	var payload: Dictionary = {
		"schema_version": SAVE_VERSION,
		"scrap_coins": scrap_coins,
		"best_time_sec": best_time_sec,
		"best_kills": best_kills,
		"boss_kills": boss_kills,
		"selected_difficulty": selected_difficulty,
		"selected_biome": selected_biome,
		"cleared_stages": cleared_stages,
		"unlocked_endings": unlocked_endings,
		"collected_lore": collected_lore,
		"seen_chapter_intros": seen_chapter_intros,
		"best_endless_loop": best_endless_loop,
		"bgm_enabled": bgm_enabled,
		"sfx_enabled": sfx_enabled,
		"shake_enabled": shake_enabled,
		"master_vol": master_vol,
		"bgm_vol": bgm_vol,
		"sfx_vol": sfx_vol,
		"flash_enabled": flash_enabled,
		"haptics_enabled": haptics_enabled,
		"damage_numbers_mode": damage_numbers_mode,
		"vfx_mode": vfx_mode,
		"target_fps": target_fps,
		"owned_pets": owned_pets,
		"equipped_pet": equipped_pet,
		"owned_weapons": owned_weapons,
		"equipped_weapon": equipped_weapon,
		"weapon_levels": weapon_levels,
		"infected_v5_unlocked": infected_unlocked,
		"first_run_done": first_run_done,
		"claimed_milestones": claimed_milestones,
		"fixed_joystick": fixed_joystick,
		"active_affixes": active_affixes,
		"daily_bounty_state": daily_bounty_state,
		"best_scores": best_scores
	}
	var json_str: String = JSON.stringify(payload, "\t")
	var f: FileAccess = FileAccess.open(SAVE_TMP_PATH, FileAccess.WRITE)
	if f == null:
		last_save_error = FileAccess.get_open_error()
		push_error("SaveManager: failed to open temp save file, err=%d" % int(last_save_error))
		return
	f.store_string(json_str)
	var write_err: Error = f.get_error()
	f.flush()
	f.close()
	if write_err != OK:
		last_save_error = write_err
		push_error("SaveManager: write error=%d (disk full or I/O failure)" % int(write_err))
		return
	last_save_error = OK
	if FileAccess.file_exists(SAVE_PATH):
		var old_raw: String = FileAccess.get_file_as_string(SAVE_PATH)
		if old_raw.strip_edges() != "":
			var bf: FileAccess = FileAccess.open(SAVE_BAK_PATH, FileAccess.WRITE)
			if bf != null:
				bf.store_string(old_raw)
				bf.flush()
				bf.close()
	var err: Error = DirAccess.rename_absolute(
		ProjectSettings.globalize_path(SAVE_TMP_PATH),
		ProjectSettings.globalize_path(SAVE_PATH)
	)
	if err != OK:
		var fb: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
		if fb != null:
			fb.store_string(json_str)
			fb.flush()
			fb.close()

func set_difficulty(diff_id: String) -> void:
	if best_scores.has(diff_id):
		selected_difficulty = diff_id
		save_data()

func is_stage_unlocked(stage_id: String) -> bool:
	if dev_unlock_all:
		return true
	var resolved_id: String = StageBiomeSystem.normalize_id(stage_id)
	if resolved_id == "highway":
		return true
	var b: Dictionary = StageBiomeSystem.get_biome(resolved_id)
	var prev_id: String = str(b.get("prev_stage", ""))
	if prev_id == "":
		return true
	return cleared_stages.has(prev_id)

func mark_stage_cleared(stage_id: String) -> Dictionary:
	var resolved_id: String = StageBiomeSystem.normalize_id(stage_id)
	var b: Dictionary = StageBiomeSystem.get_biome(resolved_id)
	var is_first_clear: bool = not cleared_stages.has(resolved_id)
	var bonus_coins: int = 0
	var unlocked_next: String = ""
	var lore_id: String = ""
	if is_first_clear:
		cleared_stages.append(resolved_id)
		bonus_coins = int(b.get("first_clear_coins", 0))
		if bonus_coins > 0:
			scrap_coins += bonus_coins
		unlocked_next = StageBiomeSystem.get_next_chapter_id(resolved_id)
		lore_id = str(b.get("first_clear_lore", ""))
		if lore_id != "" and not collected_lore.has(lore_id):
			collected_lore.append(lore_id)
		save_data()
	return {
		"stage_id": resolved_id,
		"is_first_clear": is_first_clear,
		"bonus_coins": bonus_coins,
		"unlocked_next": unlocked_next,
		"lore_id": lore_id,
	}

func unlock_ending(ending_id: String) -> bool:
	var eid: String = ending_id.strip_edges()
	if eid == "" or unlocked_endings.has(eid):
		return false
	unlocked_endings.append(eid)
	save_data()
	return true

func has_seen_chapter_intro(stage_id: String) -> bool:
	var sid: String = StageBiomeSystem.normalize_id(stage_id)
	return seen_chapter_intros.has(sid)

func mark_chapter_intro_seen(stage_id: String) -> void:
	var sid: String = StageBiomeSystem.normalize_id(stage_id)
	if sid == "" or seen_chapter_intros.has(sid):
		return
	seen_chapter_intros.append(sid)
	save_data()

func collect_lore(lore_id: String) -> bool:
	var lid: String = lore_id.strip_edges()
	if lid == "" or collected_lore.has(lid):
		return false
	collected_lore.append(lid)
	save_data()
	return true

func set_selected_biome(bid: String) -> bool:
	var resolved_id: String = StageBiomeSystem.normalize_id(bid)
	if not is_stage_unlocked(resolved_id):
		return false
	selected_biome = resolved_id
	save_data()
	return true

func get_best_score(diff_id: String) -> int:
	return int(best_scores.get(diff_id, 0))

# Legacy stubs retained for safe cross-script compatibility (permanent talents removed in V7.0)
func get_talent_lv(_tid: String) -> int:
	return 0

func get_revive_count() -> int:
	return 0

func get_skill_cd_mult() -> float:
	return 1.0

func get_crit_dmg_bonus() -> float:
	return 0.0

func get_reroll_coin_cost() -> int:
	return 25

func spend_coins(amount: int) -> bool:
	if amount <= 0:
		return true
	if scrap_coins < amount:
		return false
	scrap_coins -= amount
	save_data()
	return true

func is_pet_owned(pid: String) -> bool:
	if dev_unlock_all:
		return true
	return owned_pets.has(pid)

func buy_or_equip_pet(pid: String, cost: int) -> bool:
	if owned_pets.has(pid):
		equipped_pet = "" if equipped_pet == pid else pid
		save_data()
		return true
	if scrap_coins < cost:
		return false
	scrap_coins -= cost
	owned_pets.append(pid)
	equipped_pet = pid
	save_data()
	return true

func get_equipped_pet_def() -> Dictionary:
	if equipped_pet == "":
		return {}
	return PetSystem.get_pet_def(equipped_pet)

func is_weapon_owned(wid: String) -> bool:
	if dev_unlock_all:
		return true
	return owned_weapons.has(wid)

func get_weapon_level(wid: String) -> int:
	if not owned_weapons.has(wid):
		return 0
	return clampi(int(weapon_levels.get(wid, 1)), 1, ArmoryWeaponSystem.MAX_WEAPON_LV)

func get_weapon_upgrade_cost(wid: String) -> int:
	var wd: Dictionary = ArmoryWeaponSystem.get_weapon_def(wid)
	if wd.is_empty() or not owned_weapons.has(wid):
		return 0
	return ArmoryWeaponSystem.get_upgrade_cost(str(wd.get("rarity", "blue")), get_weapon_level(wid))

func buy_or_equip_weapon(wid: String, cost: int) -> bool:
	var wd: Dictionary = ArmoryWeaponSystem.get_weapon_def(wid)
	if wd.is_empty():
		return false
	if owned_weapons.has(wid):
		equipped_weapon = "" if equipped_weapon == wid else wid
		save_data()
		return true
	if scrap_coins < cost:
		return false
	scrap_coins -= cost
	owned_weapons.append(wid)
	weapon_levels[wid] = 1
	equipped_weapon = wid
	save_data()
	return true

func upgrade_weapon(wid: String) -> bool:
	if not owned_weapons.has(wid):
		return false
	var lv: int = get_weapon_level(wid)
	if lv >= ArmoryWeaponSystem.MAX_WEAPON_LV:
		return false
	var cost: int = get_weapon_upgrade_cost(wid)
	if cost <= 0 or scrap_coins < cost:
		return false
	scrap_coins -= cost
	weapon_levels[wid] = lv + 1
	save_data()
	return true

func get_equipped_weapon_def() -> Dictionary:
	if equipped_weapon == "" or not owned_weapons.has(equipped_weapon):
		return {}
	var wd: Dictionary = ArmoryWeaponSystem.get_weapon_def(equipped_weapon).duplicate(true)
	if wd.is_empty():
		return {}
	var lv: int = get_weapon_level(equipped_weapon)
	var eff: Dictionary = ArmoryWeaponSystem.get_effective_bonuses(equipped_weapon, lv)
	for k: Variant in eff.keys():
		wd[k] = eff[k]
	return wd

func get_chip_reroll_cost(paid_rerolls: int) -> int:
	var table: Array[int] = [80, 200, 450, 900, 1800, 3200, 5000]
	var idx: int = clampi(paid_rerolls, 0, table.size() - 1)
	return table[idx]

static func get_chip_pool() -> Array[Dictionary]:
	return [
		# 白 · 普通 (34%)
		{"id": "w_atk", "name": "钨芯弹头", "rarity": "white", "desc": "全伤害 +8%"},
		{"id": "w_hp", "name": "凯夫拉衬板", "rarity": "white", "desc": "最大生命 +15%"},
		{"id": "w_mag", "name": "便携磁环", "rarity": "white", "desc": "拾取范围 +35%"},
		{"id": "w_spd", "name": "轻量外骨骼", "rarity": "white", "desc": "移动速度 +8%"},
		# 绿 · 精良 (26%)
		{"id": "g_xp", "name": "神经学习仪", "rarity": "green", "desc": "经验获取 +18%"},
		{"id": "g_cd", "name": "液冷导热管", "rarity": "green", "desc": "武器冷却 -7%"},
		{"id": "g_crit", "name": "激光校瞄镜", "rarity": "green", "desc": "暴击率 +8%"},
		{"id": "g_med", "name": "战地急救包", "rarity": "green", "desc": "血包掉率大幅提升 · 生命+10%"},
		# 蓝 · 稀有 (18%)
		{"id": "b_cdmg", "name": "弱点解构仪", "rarity": "blue", "desc": "暴击伤害 +28%"},
		{"id": "b_boss", "name": "重甲穿甲核", "rarity": "blue", "desc": "全伤害 +14% · 暴击 +6%"},
		{"id": "b_shield", "name": "应急血盾阀", "rarity": "blue", "desc": "生命+20% · 开局获35%护盾"},
		{"id": "b_haste", "name": "超导传动轴", "rarity": "blue", "desc": "冷却 -10% · 移速 +10%"},
		# 紫 · 史诗 (11%)
		{"id": "p_glass", "name": "狂战过载核", "rarity": "purple", "desc": "伤害 +28% · 受到伤害 +12%"},
		{"id": "p_arc_crit", "name": "暴击雷弧芯", "rarity": "purple", "desc": "暴击 +10% · 暴伤 +35%"},
		{"id": "p_stack", "name": "嗜战收割器", "rarity": "purple", "desc": "每击杀100怪永久 +2% 伤害"},
		{"id": "p_vamp", "name": "嗜血脉冲核", "rarity": "purple", "desc": "暴击 +8% · 击杀微幅回血"},
		# 粉 · 秘宝 (6%)
		{"id": "k_corpse", "name": "连锁尸爆芯", "rarity": "pink", "desc": "击杀 28% 触发高伤连锁火爆"},
		{"id": "k_aoe", "name": "震荡扩域核", "rarity": "pink", "desc": "全伤害 +16% · 冷却 -10%"},
		{"id": "k_regen", "name": "纳米再生腔", "rarity": "pink", "desc": "最大生命 +22% · 回血 +2.5/s"},
		{"id": "k_coin", "name": "黑市掘金仪", "rarity": "pink", "desc": "废土币产出 +35% · 伤害 +14%"},
		# 橙 · 传说 (3.5%)
		{"id": "o_split", "name": "全弹分裂芯片", "rarity": "orange", "desc": "步枪/导弹/血刃投射物 +1"},
		{"id": "o_trial", "name": "基因速成核", "rarity": "orange", "desc": "转职实战需求 -25% · 伤害 +16%"},
		{"id": "o_xp_mag", "name": "双倍磁暴芯片", "rarity": "orange", "desc": "经验 +35% · 拾取范围 +80%"},
		{"id": "o_overdrive", "name": "全频超频核", "rarity": "orange", "desc": "伤害+20% · 冷却-12% · 移速+10%"},
		# 金 · 神话 (1.5%)
		{"id": "m_storm", "name": "末日弹幕矩阵", "rarity": "gold", "desc": "投射物 +2 · 武器冷却 -18%"},
		{"id": "m_ult", "name": "奇点永动核", "rarity": "gold", "desc": "终极技冷却 -45% · 释放回40%血"},
		{"id": "m_double", "name": "量子双生协议", "rarity": "gold", "desc": "前3次升级双倍选卡 · 伤害+15%"},
		{"id": "m_god", "name": "零号协议·终极", "rarity": "gold", "desc": "伤害+30% 生命+30% 暴击+15% 移速+12%"}
	]


static func get_chip_icon_path(chip_id: String) -> String:
	match chip_id:
		"w_atk":
			return "res://assets/ui/icon_firepower.png"
		"w_hp":
			return "res://assets/ui/icons/icon_aegis_shield.png"
		"w_mag":
			return "res://assets/ui/icon_magnet.png"
		"w_spd":
			return "res://assets/ui/icons/icon_bearing.png"
		"g_xp":
			return "res://assets/ui/icon_overclock.png"
		"g_cd":
			return "res://assets/ui/icons/icon_capacitor.png"
		"g_crit":
			return "res://assets/ui/icons/icon_crit_optic.png"
		"g_med":
			return "res://assets/ui/icon_vitality.png"
		"b_cdmg":
			return "res://assets/ui/icons/icon_crit_optic.png"
		"b_boss":
			return "res://assets/ui/icons/icon_drum.png"
		"b_shield":
			return "res://assets/ui/icons/icon_aegis_shield.png"
		"b_haste":
			return "res://assets/ui/icons/icon_bearing.png"
		"p_glass":
			return "res://assets/ui/icon_mutation.png"
		"p_arc_crit":
			return "res://assets/ui/icons/icon_arc.png"
		"p_stack":
			return "res://assets/ui/icons/icon_blade.png"
		"p_vamp":
			return "res://assets/ui/icons/icon_bloodcore.png"
		"k_corpse":
			return "res://assets/ui/icons/icon_napalm.png"
		"k_aoe":
			return "res://assets/ui/icons/icon_molotov.png"
		"k_regen":
			return "res://assets/ui/icon_revive.png"
		"k_coin":
			return "res://assets/ui/icon_greed.png"
		"o_split":
			return "res://assets/ui/icons/icon_missile.png"
		"o_trial":
			return "res://assets/ui/icon_drop.png"
		"o_xp_mag":
			return "res://assets/ui/icon_magnet.png"
		"o_overdrive":
			return "res://assets/ui/icon_overclock.png"
		"m_storm":
			return "res://assets/ui/icons/icon_rifle.png"
		"m_ult":
			return "res://assets/ui/icons/icon_frost.png"
		"m_double":
			return "res://assets/ui/icon_reroll.png"
		"m_god":
			return "res://assets/ui/icons/icon_bloodcore.png"
		_:
			return "res://assets/ui/tactical/icon_codex.png"
static func get_chip_def(cid: String) -> Dictionary:
	for c: Dictionary in get_chip_pool():
		if str(c["id"]) == cid:
			return c
	return {}

func get_active_chip_def() -> Dictionary:
	if equipped_chip == "":
		return {}
	return get_chip_def(equipped_chip)

func get_equipped_chip_name() -> String:
	var d: Dictionary = get_active_chip_def()
	if d.is_empty():
		return "未选择"
	return "[%s]%s" % [PetSystem.get_rarity_name(str(d["rarity"])), str(d["name"])]

func _pick_rarity_weighted(min_purple: bool = false) -> String:
	if min_purple:
		var r2: float = randf() * 22.0
		if r2 < 11.0:
			return "purple"
		if r2 < 17.0:
			return "pink"
		if r2 < 20.5:
			return "orange"
		return "gold"
	var r: float = randf() * 100.0
	if r < 34.0:
		return "white"
	if r < 60.0:
		return "green"
	if r < 78.0:
		return "blue"
	if r < 89.0:
		return "purple"
	if r < 95.0:
		return "pink"
	if r < 98.5:
		return "orange"
	return "gold"

func roll_chip_choices(total_rolls_done: int = 0) -> Array[Dictionary]:
	var pool: Array[Dictionary] = get_chip_pool()
	var by_rarity: Dictionary = {}
	for ch: Dictionary in pool:
		var rar: String = str(ch["rarity"])
		if not by_rarity.has(rar):
			by_rarity[rar] = []
		(by_rarity[rar] as Array).append(ch)
	var out: Array[Dictionary] = []
	var used_ids: Dictionary = {}
	var force_pity: bool = (total_rolls_done > 0 and total_rolls_done % 6 == 0)
	for slot: int in range(3):
		var rar: String = _pick_rarity_weighted(force_pity and slot == 0)
		var bucket: Array = by_rarity.get(rar, []) as Array
		var cands: Array[Dictionary] = []
		for item_v: Variant in bucket:
			var item: Dictionary = item_v as Dictionary
			if not used_ids.has(str(item["id"])):
				cands.append(item)
		if cands.is_empty():
			for item2: Dictionary in pool:
				if not used_ids.has(str(item2["id"])):
					cands.append(item2)
		if not cands.is_empty():
			var picked: Dictionary = cands[randi() % cands.size()]
			used_ids[str(picked["id"])] = true
			out.append(picked)
	return out

func record_run(survived_sec: int, kills: int, defeated_boss: bool, diff_id: String = "easy", run_score: int = 0, endless_loop: int = 1) -> Dictionary:
	first_run_done = true
	var diff_bonus: float = 1.0
	if diff_id == "hard":
		diff_bonus = 1.30
	elif diff_id == "hell":
		diff_bonus = 1.65
	elif diff_id == "endless":
		diff_bonus = 1.70 + float(maxi(0, endless_loop - 1)) * 0.30
	# Calibrated so Easy clear ~2000, Hard clear ~3000, Hell clear ~4200
	var base_reward: int = int(kills * 0.62) + int(survived_sec * 0.42) + int(run_score / 950) + (420 if defeated_boss else 0)
	var pet_coin_mult: float = 1.0 + float(get_equipped_pet_def().get("coin_mult", 0.0))
	var chip_coin_mult: float = 1.35 if equipped_chip == "k_coin" else 1.0
	var biome_coin_mult: float = float(StageBiomeSystem.get_biome(selected_biome).get("coin_mult", 1.0))
	var affix_mods: Dictionary = get_active_affix_mods()
	var affix_coin_mult: float = float(affix_mods.get("coin_mult", 1.0))
	var earned: int = maxi(45, int(roundf(float(base_reward) * diff_bonus * pet_coin_mult * chip_coin_mult * biome_coin_mult * affix_coin_mult)))
	scrap_coins += earned
	if survived_sec > best_time_sec:
		best_time_sec = survived_sec
	if kills > best_kills:
		best_kills = kills
	if defeated_boss:
		boss_kills += 1
	var prev_best: int = get_best_score(diff_id)
	var is_new_rec: bool = run_score > prev_best
	if is_new_rec:
		best_scores[diff_id] = run_score
	if diff_id == "endless" and endless_loop > best_endless_loop:
		best_endless_loop = endless_loop
	save_data()
	return {
		"coins": earned,
		"is_new_record": is_new_rec,
		"best_score": get_best_score(diff_id)
	}

func toggle_bgm() -> bool:
	bgm_enabled = not bgm_enabled
	save_data()
	return bgm_enabled

func toggle_sfx() -> bool:
	sfx_enabled = not sfx_enabled
	save_data()
	return sfx_enabled

func toggle_shake() -> bool:
	shake_enabled = not shake_enabled
	save_data()
	return shake_enabled

func toggle_joystick_mode() -> bool:
	fixed_joystick = not fixed_joystick
	save_data()
	return fixed_joystick

func set_master_vol(v: float) -> void:
	master_vol = clampf(v, 0.0, 1.0)
	save_data()

func set_bgm_vol(v: float) -> void:
	bgm_vol = clampf(v, 0.0, 1.0)
	save_data()

func set_sfx_vol(v: float) -> void:
	sfx_vol = clampf(v, 0.0, 1.0)
	save_data()

func toggle_flash() -> bool:
	flash_enabled = not flash_enabled
	save_data()
	return flash_enabled

func toggle_haptics() -> bool:
	haptics_enabled = not haptics_enabled
	save_data()
	return haptics_enabled

func cycle_damage_numbers_mode() -> int:
	damage_numbers_mode = (damage_numbers_mode + 1) % 3
	save_data()
	return damage_numbers_mode

func toggle_vfx_mode() -> int:
	vfx_mode = 1 - vfx_mode
	save_data()
	return vfx_mode

func cycle_target_fps() -> int:
	if target_fps == 60:
		target_fps = 30
	elif target_fps == 30:
		target_fps = 0
	else:
		target_fps = 60
	Engine.max_fps = target_fps
	save_data()
	return target_fps

func get_vfx_alpha_mult() -> float:
	return 0.60 if vfx_mode == 1 else 1.0

func reset_settings_to_default() -> void:
	# 仅重置设置字段，绝不清空金币/武器/宠物/成就进度
	master_vol = 1.0
	bgm_vol = 0.85
	sfx_vol = 0.90
	bgm_enabled = true
	sfx_enabled = true
	shake_enabled = true
	flash_enabled = true
	haptics_enabled = true
	damage_numbers_mode = 0
	vfx_mode = 0
	target_fps = 60
	fixed_joystick = false
	Engine.max_fps = target_fps
	save_data()

func claim_milestone(mid: String) -> int:
	var def: Dictionary = MetaMilestones.get_def(mid)
	if def.is_empty():
		return 0
	var prog: Dictionary = MetaMilestones.evaluate_progress(def, self, claimed_milestones)
	if not bool(prog.get("claimable", false)):
		return 0
	var reward: int = int(def.get("reward_coins", 0))
	scrap_coins += reward
	if not claimed_milestones.has(mid):
		claimed_milestones.append(mid)
	save_data()
	return reward

func claim_all_milestones() -> Dictionary:
	var claimed_ids: Array[String] = []
	var total_coins: int = 0
	for def: Dictionary in MetaMilestones.get_all_defs():
		var mid: String = str(def.get("id", ""))
		if mid == "":
			continue
		var prog: Dictionary = MetaMilestones.evaluate_progress(def, self, claimed_milestones)
		if bool(prog.get("claimable", false)):
			if not claimed_milestones.has(mid):
				claimed_milestones.append(mid)
			var reward: int = int(def.get("reward_coins", 0))
			scrap_coins += reward
			total_coins += reward
			claimed_ids.append(mid)
	if claimed_ids.size() > 0:
		save_data()
	return {
		"count": claimed_ids.size(),
		"total_coins": total_coins,
		"claimed_ids": claimed_ids,
	}

func get_collection_summary() -> Dictionary:
	var owned_seen: Dictionary = {}
	for pid: String in owned_pets:
		if pid != "" and not owned_seen.has(pid):
			owned_seen[pid] = true
	var claimed_seen: Dictionary = {}
	for mid: String in claimed_milestones:
		if mid != "" and not claimed_seen.has(mid):
			claimed_seen[mid] = true
	return {
		"owned_pets": owned_seen.size(),
		"total_pets": PetSystem.get_pet_defs().size(),
		"claimed_milestones": claimed_seen.size(),
		"total_milestones": MetaMilestones.get_all_defs().size(),
		"claimable_milestones": MetaMilestones.count_claimable(self, claimed_milestones),
	}

func unlock_infected() -> void:
	if not infected_unlocked:
		infected_unlocked = true
		save_data()

func get_next_goal_text() -> String:
	var best_name: String = ""
	var best_cost: int = 999999
	for pd: Dictionary in PetSystem.get_pet_defs():
		var pid: String = str(pd["id"])
		if not is_pet_owned(pid):
			var c: int = int(pd["cost"])
			if c < best_cost:
				best_cost = c
				best_name = str(pd["name"])
	if best_name != "":
		if scrap_coins >= best_cost:
			return "商城可购新宠物：【%s】！"% best_name
		return "距商城宠物【%s】还差 %d 废土币"% [best_name, best_cost - scrap_coins]
	return "商城全宠物图鉴已集齐！"

func save_mid_run(snapshot: Dictionary) -> bool:
	if not MidRunSerializer.is_valid_snapshot(snapshot):
		return false
	var json_str: String = JSON.stringify(snapshot)
	var f: FileAccess = FileAccess.open(MID_RUN_TMP_PATH, FileAccess.WRITE)
	if f == null:
		last_save_error = FileAccess.get_open_error()
		push_error("SaveManager: failed to open temp mid-run save file, err=%d" % int(last_save_error))
		return false
	f.store_string(json_str)
	var write_err: Error = f.get_error()
	f.flush()
	f.close()
	if write_err != OK:
		last_save_error = write_err
		push_error("SaveManager: mid-run write error=%d (disk full or I/O failure)" % int(write_err))
		return false
	last_save_error = OK
	var err: Error = DirAccess.rename_absolute(
		ProjectSettings.globalize_path(MID_RUN_TMP_PATH),
		ProjectSettings.globalize_path(MID_RUN_PATH)
	)
	if err != OK:
		var fb: FileAccess = FileAccess.open(MID_RUN_PATH, FileAccess.WRITE)
		if fb == null:
			last_save_error = FileAccess.get_open_error()
			return false
		fb.store_string(json_str)
		var fb_err: Error = fb.get_error()
		fb.flush()
		fb.close()
		if fb_err != OK:
			last_save_error = fb_err
			return false
	return true

func load_mid_run() -> Dictionary:
	var parsed: Variant = _try_parse_file(MID_RUN_PATH)
	if parsed is Dictionary and MidRunSerializer.is_valid_snapshot(parsed as Dictionary):
		return parsed as Dictionary
	return {}

func has_mid_run() -> bool:
	return not load_mid_run().is_empty()

func clear_mid_run() -> void:
	if FileAccess.file_exists(MID_RUN_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(MID_RUN_PATH))
	if FileAccess.file_exists(MID_RUN_TMP_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(MID_RUN_TMP_PATH))

func ensure_daily_bounties_current(date_str: String = "") -> void:
	var cur_date: String = date_str if date_str != "" else Time.get_date_string_from_system()
	if str(daily_bounty_state.get("date", "")) != cur_date:
		daily_bounty_state = {
			"date": cur_date,
			"kills": 0,
			"boss_kills": 0,
			"best_run_sec": 0,
			"evolutions": 0,
			"synergies": 0,
			"affix_runs": 0,
			"claimed_ids": []
		}

func toggle_affix(aid: String) -> bool:
	if BountyAffixSystem.get_affix_def(aid).is_empty():
		return false
	if active_affixes.has(aid):
		active_affixes.erase(aid)
	else:
		active_affixes.append(aid)
	save_data()
	return active_affixes.has(aid)

func clear_affixes() -> void:
	active_affixes.clear()
	save_data()

func get_active_affix_mods() -> Dictionary:
	return BountyAffixSystem.get_combined_affix_mods(active_affixes)

func record_bounty_progress(delta: Dictionary) -> void:
	ensure_daily_bounties_current()
	if delta.has("kills"):
		daily_bounty_state["kills"] = maxi(0, int(daily_bounty_state.get("kills", 0)) + maxi(0, int(delta["kills"])))
	if delta.has("boss_kills"):
		daily_bounty_state["boss_kills"] = maxi(0, int(daily_bounty_state.get("boss_kills", 0)) + maxi(0, int(delta["boss_kills"])))
	if delta.has("best_run_sec"):
		daily_bounty_state["best_run_sec"] = maxi(int(daily_bounty_state.get("best_run_sec", 0)), maxi(0, int(delta["best_run_sec"])))
	if delta.has("evolutions"):
		daily_bounty_state["evolutions"] = maxi(0, int(daily_bounty_state.get("evolutions", 0)) + maxi(0, int(delta["evolutions"])))
	if delta.has("synergies"):
		daily_bounty_state["synergies"] = maxi(0, int(daily_bounty_state.get("synergies", 0)) + maxi(0, int(delta["synergies"])))
	if delta.has("affix_runs"):
		daily_bounty_state["affix_runs"] = maxi(0, int(daily_bounty_state.get("affix_runs", 0)) + maxi(0, int(delta["affix_runs"])))
	save_data()

func claim_bounty(bid: String) -> int:
	ensure_daily_bounties_current()
	var d_str: String = str(daily_bounty_state.get("date", ""))
	for b_def: Dictionary in BountyAffixSystem.get_daily_bounties(d_str):
		if str(b_def.get("id", "")) == bid:
			var prog: Dictionary = BountyAffixSystem.evaluate_bounty_progress(b_def, daily_bounty_state)
			if not bool(prog.get("claimable", false)):
				return 0
			var reward: int = int(b_def.get("reward_coins", 0))
			scrap_coins += reward
			var claimed_arr: Array = daily_bounty_state.get("claimed_ids", []) as Array
			if not claimed_arr.has(bid):
				claimed_arr.append(bid)
			daily_bounty_state["claimed_ids"] = claimed_arr
			save_data()
			return reward
	return 0

func claim_all_bounties() -> Dictionary:
	ensure_daily_bounties_current()
	var d_str: String = str(daily_bounty_state.get("date", ""))
	var claimed_out: Array[String] = []
	var total_coins: int = 0
	var claimed_arr: Array = daily_bounty_state.get("claimed_ids", []) as Array
	for b_def: Dictionary in BountyAffixSystem.get_daily_bounties(d_str):
		var bid: String = str(b_def.get("id", ""))
		var prog: Dictionary = BountyAffixSystem.evaluate_bounty_progress(b_def, daily_bounty_state)
		if bool(prog.get("claimable", false)):
			var reward: int = int(b_def.get("reward_coins", 0))
			scrap_coins += reward
			total_coins += reward
			if not claimed_arr.has(bid):
				claimed_arr.append(bid)
			claimed_out.append(bid)
	if claimed_out.size() > 0:
		daily_bounty_state["claimed_ids"] = claimed_arr
		save_data()
	return {"count": claimed_out.size(), "total_coins": total_coins, "claimed_ids": claimed_out}

func get_bounty_summary() -> Dictionary:
	ensure_daily_bounties_current()
	var d_str: String = str(daily_bounty_state.get("date", ""))
	var list: Array[Dictionary] = BountyAffixSystem.get_daily_bounties(d_str)
	var completed_cnt: int = 0
	var claimable_cnt: int = 0
	var claimable_coins: int = 0
	for b_def: Dictionary in list:
		var prog: Dictionary = BountyAffixSystem.evaluate_bounty_progress(b_def, daily_bounty_state)
		if bool(prog.get("completed", false)):
			completed_cnt += 1
		if bool(prog.get("claimable", false)):
			claimable_cnt += 1
			claimable_coins += int(b_def.get("reward_coins", 0))
	return {
		"date": d_str,
		"total": list.size(),
		"completed": completed_cnt,
		"claimable": claimable_cnt,
		"claimable_coins": claimable_coins,
		"active_affixes": active_affixes.size()
	}

# V43.0 开发者模式辅助查询与一次性测试工具
func is_infected_accessible() -> bool:
	if dev_unlock_all:
		return true
	return infected_unlocked

func is_lore_accessible(lore_id: String) -> bool:
	if dev_unlock_all:
		return true
	return collected_lore.has(lore_id)

func is_ending_accessible(ending_id: String) -> bool:
	if dev_unlock_all:
		return true
	return unlocked_endings.has(ending_id)

func dev_reset_chapter_intros() -> void:
	seen_chapter_intros.clear()
	save_data()

func dev_add_scrap_coins(amount: int = 10000) -> void:
	if amount <= 0:
		return
	scrap_coins += amount
	save_data()
