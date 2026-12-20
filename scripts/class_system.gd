class_name ClassSystem
extends Node2D

signal trial_updated(text_str: String, ratio: float, accent: Color)
signal class_unlocked(class_id: String, class_name_str: String, accent: Color)
signal ultimate_unlocked(ult_name: String, accent: Color)
signal skill_banner(msg: String)

var player: SurvivorPlayer = null
var spawner: ZombieSpawner = null
var weapons: WeaponSystem = null
var vfx: VfxManager = null

var selected_trial: String = ""
var active_class: String = ""
var trial_progress: int = 0
var trial_goal: int = 480
var trial_lv_goal: int = 9
var trial_min_sec: float = 0.0
var trial_kill_count: int = 0
var trial_kill_goal: int = 1400
var ult_unlocked: bool = false

var skill_cd: float = 0.0
var skill_max_cd: float = 16.0
var ult_cd: float = 0.0
var ult_max_cd: float = 28.0

var _turrets: Array[Dictionary] = []
var _turret_shells: Array[Dictionary] = []
var _sniper_beams: Array[Dictionary] = []
var _allies: Array[Dictionary] = []
var _infected_kill_cnt: int = 0
var _hex_net_timer: float = 0.0
var _hex_net_tick: float = 0.0
var _bullet_time_timer: float = 0.0
var _crimson_aura_timer: float = 0.0
var _crimson_tick: float = 0.0
var _tex_turret_base: Texture2D
var _tex_turret_head: Texture2D
var _tex_turret_v4: Texture2D
var _tex_ally_minion: Texture2D
var _tex_hive_core: Texture2D
var _hive_ult_timer: float = 0.0
var _hive_whip_tick: float = 0.0
var _hive_hatch_tick: float = 0.0
var _hive_beams: Array[Dictionary] = []
var _ground_layer: Node2D = null
var _applied_pet_set_bonus_class: String = ""
var _applied_pet_set_bonus_val: float = 0.0

func _ready() -> void:
	z_index = 25
	_ground_layer = Node2D.new()
	_ground_layer.z_as_relative = false
	_ground_layer.z_index = -5
	_ground_layer.draw.connect(_draw_ground)
	add_child(_ground_layer)
	_tex_turret_base = load("res://assets/sprites/turret_base.png") as Texture2D
	_tex_turret_head = load("res://assets/sprites/turret_head.png") as Texture2D
	_tex_turret_v4 = load("res://assets/sprites/turret_v4.png") as Texture2D
	_tex_ally_minion = load("res://assets/sprites/ally_minion_walk4.png") as Texture2D
	_tex_hive_core = load("res://assets/sprites/hive_core.png") as Texture2D

static var _cached_class_defs: Array[Dictionary] = []

func get_class_defs() -> Array[Dictionary]:
	if _cached_class_defs.is_empty():
		_cached_class_defs = [
			{
				"id": "bio", "name": "生化战士", "icon": "res://assets/ui/icon_class_bio.png",
				"color": Color("#ff3b5c"), "weapons": ["saw", "blade"], "passives": ["bloodcore", "bearing"],
				"trial_desc": "击杀1400只 · 本命卡累计9级", "goal": 480, "kill_goal": 1400, "lv_goal": 9,
				"skill_name": "猩红狂怒", "skill_cd": 16.0,
				"ult_name": "永冻血狱", "ult_cd": 28.0,
				"stat_tag": "生命145 · 移速255 · 攻击104% · 减伤12% · 回血0.9/s"
			},
			{
				"id": "demo", "name": "爆破专家", "icon": "res://assets/ui/icon_class_demo.png",
				"color": Color("#ff7b24"), "weapons": ["molotov", "missile"], "passives": ["napalm", "drum"],
				"trial_desc": "击杀1500只 · 本命卡累计9级", "goal": 520, "kill_goal": 1500, "lv_goal": 9,
				"skill_name": "温压空袭", "skill_cd": 16.0,
				"ult_name": "焦土核爆", "ult_cd": 30.0,
				"stat_tag": "生命115 · 移速250 · 攻击110% · 减伤5%"
			},
			{
				"id": "mech", "name": "战术机械师", "icon": "res://assets/ui/icon_class_mech.png",
				"color": Color("#00d2ff"), "weapons": ["missile", "arc"], "passives": ["capacitor", "bearing"],
				"trial_desc": "击杀1600只 · 本命卡累计9级", "goal": 560, "kill_goal": 1600, "lv_goal": 9,
				"skill_name": "双联炮台", "skill_cd": 18.0,
				"ult_name": "磁暴天网", "ult_cd": 28.0,
				"stat_tag": "生命105 · 移速258 · 攻击98% · 减伤8% · 武器冷却-10%"
			},
			{
				"id": "phantom", "name": "幽灵枪手", "icon": "res://assets/ui/icon_class_phantom.png",
				"color": Color("#c56cf0"), "weapons": ["rifle", "frost"], "passives": ["drum", "cryo"],
				"trial_desc": "击杀1250只 · 本命卡累计9级", "goal": 420, "kill_goal": 1250, "lv_goal": 9,
				"skill_name": "子弹时间", "skill_cd": 15.0,
				"ult_name": "千刃处决", "ult_cd": 26.0,
				"stat_tag": "生命92 · 移速295 · 攻击118% · 暴击+12% · 闪避14%"
			},
			{
				"id": "infected", "name": "零号感染者", "icon": "res://assets/ui/icon_class_infected.png",
				"color": Color("#ff1e56"), "weapons": ["bone_whip", "acid_spit"], "passives": ["gene_frenzy", "gene_fury"],
				"trial_desc": "击杀1400只 · 本命卡累计9级 · 孵化友方变异尸潮", "goal": 480, "kill_goal": 1400, "lv_goal": 9,
				"skill_name": "尸潮统御", "skill_cd": 16.0,
				"ult_name": "血源母巢降临", "ult_cd": 30.0, "hidden": true,
				"stat_tag": "生命130 · 移速278 · 攻击115% · 免疫感染负效应"
			}
		]
	return _cached_class_defs

func get_def(cid: String) -> Dictionary:
	for d: Dictionary in get_class_defs():
		if str(d["id"]) == cid:
			return d
	return {}

func apply_class_pet_set_bonus(cid: String) -> float:
	if player == null or cid == "":
		return 0.0
	if _applied_pet_set_bonus_class == cid:
		return 0.0
	var bonus: float = MetaMilestones.get_class_collection_dmg_bonus(cid, SaveManager.owned_pets)
	if bonus > 0.0:
		if _applied_pet_set_bonus_val > 0.0:
			player.damage_mult = maxf(0.5, player.damage_mult - _applied_pet_set_bonus_val)
		player.damage_mult += bonus
		_applied_pet_set_bonus_class = cid
		_applied_pet_set_bonus_val = bonus
	return bonus

func mark_pet_set_bonus_restored(cid: String) -> void:
	if cid == "":
		return
	var bonus: float = MetaMilestones.get_class_collection_dmg_bonus(cid, SaveManager.owned_pets)
	if bonus > 0.0:
		_applied_pet_set_bonus_class = cid
		_applied_pet_set_bonus_val = bonus

func is_favored_card(kind: String, card_id: String) -> bool:
	var cid: String = active_class if active_class != "" else selected_trial
	if cid == "":
		return false
	var d: Dictionary = get_def(cid)
	if d.is_empty():
		return false
	if kind == "weapon":
		var wl: Array = d["weapons"] as Array
		return wl.has(card_id)
	elif kind == "passive":
		var pl: Array = d["passives"] as Array
		return pl.has(card_id)
	return false

func get_favored_level_sum(cid: String = "") -> int:
	var use_id: String = cid if cid != "" else (active_class if active_class != "" else selected_trial)
	if use_id == "" or weapons == null:
		return 0
	var d: Dictionary = get_def(use_id)
	if d.is_empty():
		return 0
	var total: int = 0
	for w_var: Variant in (d["weapons"] as Array):
		total += weapons.get_weapon_lv(str(w_var))
	for p_var: Variant in (d["passives"] as Array):
		total += weapons.get_passive_lv(str(p_var))
	return total

func start_trial(cid: String) -> void:
	selected_trial = cid
	trial_progress = 0
	trial_kill_count = 0
	var d: Dictionary = get_def(cid)
	var raw_goal: int = int(d.get("goal", 480))
	var raw_kill_goal: int = int(d.get("kill_goal", 240))
	var chip_m: float = 0.75 if SaveManager.equipped_chip == "o_trial" else 1.0
	trial_goal = maxi(1, int(roundf(float(raw_goal) * chip_m)))
	trial_kill_goal = maxi(1, int(roundf(float(raw_kill_goal) * chip_m)))
	trial_lv_goal = int(d.get("lv_goal", 9))
	# 开局选定路线立刻免费赠送 1 级核心本命武器，避免走弯路！
	var wl: Array = d["weapons"] as Array
	if player != null:
		player.apply_class_base_stats(cid)
	if weapons != null and wl.size() > 0:
		var first_w: String = str(wl[0])
		if weapons.get_weapon_lv(first_w) == 0:
			weapons.upgrade_weapon(first_w)
	_emit_trial_ui()

func on_card_upgraded() -> void:
	if active_class == "" and selected_trial != "":
		_emit_trial_ui()
		_check_trial_complete()
	check_ultimate_unlock()

func grant_random_favored_upgrade() -> String:
	var cid: String = active_class if active_class != "" else selected_trial
	if cid == "" or weapons == null:
		return ""
	var d: Dictionary = get_def(cid)
	if d.is_empty():
		return ""
	for w_var: Variant in (d["weapons"] as Array):
		var wid: String = str(w_var)
		if weapons.get_weapon_lv(wid) < 5:
			if weapons.mutant_mode:
				weapons.upgrade_mutant_skill("m_weapon", wid)
			else:
				weapons.upgrade_weapon(wid)
			on_card_upgraded()
			return wid
	for p_var: Variant in (d["passives"] as Array):
		var pid: String = str(p_var)
		if weapons.get_passive_lv(pid) < 5:
			if weapons.mutant_mode:
				weapons.upgrade_mutant_skill("m_gene", pid)
			else:
				weapons.upgrade_passive(pid)
			on_card_upgraded()
			return pid
	return ""

func record_kill(_pos: Vector2, _was_crit: bool) -> void:
	if active_class != "" or selected_trial == "":
		return
	trial_kill_count = mini(trial_kill_goal, trial_kill_count + 1)
	_emit_trial_ui()
	_check_trial_complete()

func record_combat_event(_kind: String, _amount: int) -> void:
	# V36.1: 已移除冗余「实战」命中计数门槛，保留签名兼容外部调用
	return

func _add_trial_progress(delta_val: int) -> void:
	trial_progress = mini(trial_goal, trial_progress + delta_val)
	_emit_trial_ui()
	_check_trial_complete()

func get_min_adv_sec() -> float:
	# V34.0: 取消 240s 硬时间锁，保留 0s/可配置极低保底
	var ts: float = spawner.time_scale if spawner != null else 1.0
	return trial_min_sec * ts

func _check_trial_complete() -> void:
	if active_class != "" or selected_trial == "":
		return
	var cur_sec: float = spawner.loop_elapsed_sec if spawner != null else 999.0
	var cur_lv: int = get_favored_level_sum(selected_trial)
	if cur_sec >= get_min_adv_sec() and trial_kill_count >= trial_kill_goal and cur_lv >= trial_lv_goal:
		_complete_class_advancement()

func _emit_trial_ui() -> void:
	var d: Dictionary = get_def(selected_trial)
	if d.is_empty():
		return
	var cur_lv: int = mini(trial_lv_goal, get_favored_level_sum(selected_trial))
	var r_lv: float = clampf(float(cur_lv) / maxf(1.0, float(trial_lv_goal)), 0.0, 1.0)
	var r_kill: float = clampf(float(trial_kill_count) / maxf(1.0, float(trial_kill_goal)), 0.0, 1.0)
	var req_sec: float = get_min_adv_sec()
	var cur_sec: float = spawner.loop_elapsed_sec if spawner != null else 0.0
	var r_time: float = clampf(cur_sec / maxf(1.0, req_sec), 0.0, 1.0) if req_sec > 0.0 else 1.0
	var avg_ratio: float = (r_lv + r_kill) * 0.5 if req_sec <= 0.0 else (r_lv + r_kill + r_time) / 3.0
	if req_sec > 0.0 and cur_sec < req_sec:
		avg_ratio = minf(avg_ratio, 0.99)
	elif trial_kill_count < trial_kill_goal or cur_lv < trial_lv_goal:
		avg_ratio = minf(avg_ratio, 0.99)
	var time_suffix: String = ""
	if req_sec > 0.0 and cur_sec < req_sec:
		var rem: int = int(ceilf(req_sec - cur_sec))
		time_suffix = " · 倒计时%02d:%02d" % [int(rem / 60), rem % 60]
	trial_updated.emit(
		"试炼[%s] 击杀 %d/%d · 本命Lv %d/%d%s" % [str(d["name"]), trial_kill_count, trial_kill_goal, cur_lv, trial_lv_goal, time_suffix],
		avg_ratio,
		d["color"] as Color
	)

func _complete_class_advancement() -> void:
	active_class = selected_trial
	var d: Dictionary = get_def(active_class)
	var col: Color = d["color"] as Color
	var cd_m: float = SaveManager.get_skill_cd_mult()
	skill_max_cd = float(d["skill_cd"]) * cd_m
	var ult_chip_m: float = 0.55 if SaveManager.equipped_chip == "m_ult" else 1.0
	ult_max_cd = float(d["ult_cd"]) * cd_m * ult_chip_m
	skill_cd = 0.0
	ult_cd = 0.0

	if weapons != null:
		var wl_adv: Array = d["weapons"] as Array
		if wl_adv.size() > 0:
			weapons.upgrade_weapon(str(wl_adv[0]))
	if player != null:
		player.apply_class_theme(col)
		player.set_class_skin(active_class)
		player.is_infected_class = (active_class == "infected")
		if active_class == "mech":
			player.drone_lv = maxi(player.drone_lv, 3)
		apply_class_pet_set_bonus(active_class)
		player.heal(player.max_hp * 0.35)
	if vfx != null:
		vfx.spawn_ring(player.global_position, 300.0, col, 0.5)
		vfx.add_trauma(0.40)
	if spawner != null:
		spawner.on_player_class_advanced(false)
	AudioHub.play("evolve", -2.0, 0.03, 150)
	class_unlocked.emit(active_class, str(d["name"]), col)
	check_ultimate_unlock()

func check_ultimate_unlock() -> void:
	if active_class == "" or ult_unlocked or weapons == null:
		return
	var d: Dictionary = get_def(active_class)
	var wl: Array = d["weapons"] as Array
	if wl.size() < 2:
		return
	var w0: String = str(wl[0])
	var w1: String = str(wl[1])
	var has_syn: bool = weapons.has_dual_synergy(w0) or weapons.has_dual_synergy(w1)
	var lv_ok: bool = (player == null or player.level >= 16)
	if lv_ok and weapons.is_weapon_maxed(w0) and weapons.is_weapon_maxed(w1) and has_syn:
		ult_unlocked = true
		if active_class == "mech" and player != null:
			player.drone_lv = maxi(player.drone_lv, 5)
		ult_cd = 0.0
		AudioHub.play("ult_cast", -1.5, 0.02, 160)
		if vfx != null and player != null:
			vfx.spawn_ring(player.global_position, 340.0, d["color"] as Color, 0.6)
			vfx.add_trauma(0.52)
		ultimate_unlocked.emit(str(d["ult_name"]), d["color"] as Color)

func trigger_active_skill() -> bool:
	if active_class == "" or skill_cd > 0.0 or player == null or spawner == null:
		return false
	skill_cd = skill_max_cd
	var d: Dictionary = get_def(active_class)
	var col: Color = d["color"] as Color
	skill_banner.emit("主动技释放：【%s】！" % str(d["skill_name"]))
	AudioHub.play("skill_cast", -3.0, 0.04, 120)

	if active_class == "bio":
		_crimson_aura_timer = 6.0
		_crimson_tick = 0.0
		player.heal(player.max_hp * 0.25)
		if vfx != null:
			vfx.spawn_ring(player.global_position, 220.0, col, 0.4)
			vfx.add_trauma(0.40)
	elif active_class == "demo":
		var base_dmg: float = 140.0 * (weapons.get_effective_damage_mult() if weapons != null else 1.0)
		var lock_pos: Vector2 = spawner.find_nearest_pos(player.global_position, 420.0)
		for k: int in range(6):
			var pos: Vector2 = lock_pos if (k == 0 and lock_pos != Vector2.INF) else (player.global_position + Vector2.from_angle(TAU * float(k) / 6.0) * randf_range(135.0, 235.0))
			spawner.hit_area(pos, 128.0, base_dmg, 280.0, col, true, false, false, true)
			if vfx != null:
				vfx.spawn_explosion(pos, 128.0)
				vfx.spawn_ring(pos, 128.0, Color("#ffe066"), 0.42)
		if vfx != null:
			vfx.add_trauma(0.54, true)
			vfx.trigger_haptic(34)
		AudioHub.play("explosion", -2.5, 0.05, 80)
	elif active_class == "mech":
		_turrets.clear()
		for side: float in [-54.0, 54.0]:
			_turrets.append({
				"pos": player.global_position + Vector2(side, randf_range(-24.0, 24.0)),
				"life": 8.0,
				"cd": 0.08,
				"angle": 0.0,
				"recoil": 0.0,
				"flash": 0.0
			})
		if vfx != null:
			vfx.spawn_ring(player.global_position, 150.0, col, 0.32)
	elif active_class == "infected":
		# 重做主动技【尸潮统御】：420px 精神震荡波震慑 + 回血 15% + 召唤 6-10 只持续 12s 撕咬作战的真实变异奴仆
		spawner.hit_area(player.global_position, 420.0, 65.0 * (weapons.get_effective_damage_mult() if weapons != null else 1.0), 260.0, Color("#c56cf0"), false, false, true, true)
		player.heal(player.max_hp * 0.15)
		var targets: Array[ZombieUnit] = spawner.find_nearest_units(player.global_position, 420.0, 10)
		var spawned: int = 0
		for z: ZombieUnit in targets:
			if not is_instance_valid(z) or not z.active:
				continue
			if not z.is_boss:
				_spawn_ally(z.global_position)
				z.apply_hit(z.hp + 50.0, Vector2.ZERO, false, Color("#c56cf0"))
				spawned += 1
		if spawned < 6:
			for _k: int in range(6 - spawned):
				_spawn_ally(player.global_position + Vector2.from_angle(randf() * TAU) * randf_range(75.0, 120.0))
		if vfx != null:
			vfx.spawn_ring(player.global_position, 420.0, Color("#c56cf0"), 0.52)
			vfx.add_trauma(0.42, true)
			vfx.trigger_haptic(32)
		skill_banner.emit("尸潮统御！%d 只变异奴仆持续撕咬反噬敌群（12秒后血毒自爆）！"% maxi(6, spawned))
	elif active_class == "phantom":
		_bullet_time_timer = 4.0
		var p_mult: float = weapons.get_effective_damage_mult() if weapons != null else 1.0
		if weapons != null:
			weapons.force_crit_timer = 4.0
			weapons.bonus_crit_dmg = 0.45
		var snipe_tgts: Array[ZombieUnit] = spawner.find_nearest_units(player.global_position, 560.0, 8)
		for sz: ZombieUnit in snipe_tgts:
			if not is_instance_valid(sz) or not sz.active:
				continue
			var sdmg: float = (210.0 if sz.is_boss else 145.0) * p_mult
			sz.apply_hit(sdmg, (sz.global_position - player.global_position).normalized() * 160.0, true, col)
			_sniper_beams.append({"from": player.global_position, "to": sz.global_position, "life": 0.24})
		if vfx != null:
			vfx.spawn_ring(player.global_position, 260.0, col, 0.45)
			vfx.add_trauma(0.36)
	return true

func trigger_ultimate() -> bool:
	if not ult_unlocked or ult_cd > 0.0 or player == null or spawner == null:
		return false
	ult_cd = ult_max_cd
	if SaveManager.equipped_chip == "m_ult" and player != null:
		player.heal(player.max_hp * 0.40, true)
	var d: Dictionary = get_def(active_class)
	var col: Color = d["color"] as Color
	var mult: float = weapons.get_effective_damage_mult() if weapons != null else 1.0
	skill_banner.emit("终极清屏大招：【%s】！！" % str(d["ult_name"]))
	AudioHub.play("explosion", -1.5, 0.04, 120, 0.72)

	if active_class == "bio":
		var snap: Array[ZombieUnit] = spawner.active_zombies.duplicate()
		for z: ZombieUnit in snap:
			if z.active:
				z.apply_freeze(2.8)
				z.apply_bleed(5.0)
				z.apply_hit(360.0 * mult, (z.global_position - player.global_position).normalized() * 180.0, true, col)
		player.heal(player.max_hp * 0.55)
		if vfx != null:
			vfx.spawn_ring(player.global_position, 520.0, col, 0.65)
			vfx.add_trauma(0.70, true)
			vfx.trigger_hitstop(0.11)
	elif active_class == "demo":
		var snap2: Array[ZombieUnit] = spawner.active_zombies.duplicate()
		for z: ZombieUnit in snap2:
			if z.active:
				z.apply_burn(6.0)
				z.apply_hit(520.0 * mult, (z.global_position - player.global_position).normalized() * 340.0, true, col)
		if vfx != null:
			vfx.spawn_ring(player.global_position, 580.0, Color("#ffe066"), 0.7)
			vfx.spawn_ring(player.global_position, 440.0, col, 0.55)
			vfx.add_trauma(0.75, true)
			vfx.trigger_hitstop(0.12)
	elif active_class == "mech":
		_hex_net_timer = 5.0
		_hex_net_tick = 0.0
		if vfx != null:
			vfx.spawn_ring(player.global_position, 500.0, col, 0.6)
			vfx.add_trauma(0.68, true)
	elif active_class == "phantom":
		var snap4: Array[ZombieUnit] = spawner.active_zombies.duplicate()
		for z: ZombieUnit in snap4:
			if z.active:
				var dmg_exec: float = (9999.0 if (not z.is_boss and z.hp <= z.max_hp * 0.50) else 420.0 * mult)
				z.apply_hit(dmg_exec, Vector2.ZERO, true, col)
		if vfx != null:
			vfx.spawn_ring(player.global_position, 540.0, col, 0.55)
			vfx.add_trauma(0.70, true)
			vfx.trigger_hitstop(0.11)
	elif active_class == "infected":
		# 终极大招【血源母巢降临】：8秒悬浮母巢全屏触手绞杀 + 持续孵化狂暴奴仆 + 100%最大生命血盾
		_hive_ult_timer = 8.0
		_hive_whip_tick = 0.05
		_hive_hatch_tick = 0.25
		player.blood_shield = maxf(player.blood_shield, player.max_hp * 0.50)
		player.heal(player.max_hp * 0.25)
		spawner.hit_area(player.global_position, 580.0, 220.0 * mult, 320.0, Color("#ff1e56"), false, false, false, true)
		for _hi: int in range(4):
			_spawn_ally(player.global_position + Vector2.from_angle(randf() * TAU) * 105.0)
		if vfx != null:
			vfx.spawn_ring(player.global_position, 580.0, Color("#ff1e56"), 0.72)
			vfx.add_trauma(0.72, true)
			vfx.trigger_hitstop(0.10)
			vfx.trigger_haptic(55)
	return true

func _process(delta: float) -> void:
	if active_class == "" and selected_trial != "" and trial_kill_count >= trial_kill_goal and get_favored_level_sum(selected_trial) >= trial_lv_goal:
		_emit_trial_ui()
		_check_trial_complete()
	if not _allies.is_empty() and spawner != null:
		var dmg_m_ally: float = weapons.get_effective_damage_mult() if weapons != null else 1.0
		var ai: int = _allies.size() - 1
		while ai >= 0:
			var a: Dictionary = _allies[ai]
			a["life"] = float(a["life"]) - delta
			a["bite_cd"] = float(a.get("bite_cd", 0.0)) - delta
			a["phase"] = float(a.get("phase", 0.0)) + delta * 12.0
			var apos: Vector2 = a["pos"] as Vector2
			var tgt: Vector2 = spawner.find_nearest_pos(apos, 620.0)
			if tgt != Vector2.INF:
				var dvec: Vector2 = tgt - apos
				a["flip"] = dvec.x < 0.0
				if dvec.length_squared() > 36.0 * 36.0:
					apos += dvec.normalized() * 275.0 * delta
					a["pos"] = apos
				if float(a["bite_cd"]) <= 0.0 and dvec.length_squared() <= 68.0 * 68.0:
					a["bite_cd"] = 0.45
					spawner.hit_area(apos, 72.0, 88.0 * dmg_m_ally, 165.0, Color("#c56cf0"), false, false, false, true)
					if vfx != null:
						vfx.spawn_hit_slash(tgt, dvec.normalized(), Color("#d980fa"))
					AudioHub.play("hit", -11.0, 0.14, 65)
			elif player != null and apos.distance_squared_to(player.global_position) > 130.0 * 130.0:
				var to_p: Vector2 = (player.global_position - apos).normalized()
				a["flip"] = to_p.x < 0.0
				apos += to_p * 240.0 * delta
				a["pos"] = apos
			if float(a["life"]) <= 0.0:
				# 12秒到期时触发临终血毒自爆清场！
				spawner.hit_area(apos, 130.0, 145.0 * dmg_m_ally, 260.0, Color("#ff1e56"), true, false, false, true)
				if vfx != null:
					vfx.spawn_explosion(apos, 130.0)
					vfx.spawn_ring(apos, 130.0, Color("#c56cf0"), 0.35)
				_allies.remove_at(ai)
			ai -= 1

	if _hive_ult_timer > 0.0 and player != null and spawner != null:
		_hive_ult_timer -= delta
		_hive_whip_tick -= delta
		_hive_hatch_tick -= delta
		var hpos: Vector2 = player.global_position + Vector2(0.0, -92.0)
		var mult_h: float = weapons.get_effective_damage_mult() if weapons != null else 1.0
		if _hive_whip_tick <= 0.0:
			_hive_whip_tick = 0.80
			var h_tgts: Array[ZombieUnit] = spawner.find_nearest_units(player.global_position, 560.0, 5)
			for hz: ZombieUnit in h_tgts:
				if not is_instance_valid(hz) or not hz.active:
					continue
				hz.apply_hit(135.0 * mult_h, (hz.global_position - player.global_position).normalized() * 190.0, true, Color("#ff1e56"))
				_hive_beams.append({"from": hpos, "to": hz.global_position, "life": 0.25})
			if not h_tgts.is_empty():
				AudioHub.play("crit", -7.0, 0.1, 60)
		if _hive_hatch_tick <= 0.0:
			_hive_hatch_tick = 1.00
			_spawn_ally(player.global_position + Vector2.from_angle(randf() * TAU) * randf_range(75.0, 125.0))
	var hbi: int = _hive_beams.size() - 1
	while hbi >= 0:
		_hive_beams[hbi]["life"] = float(_hive_beams[hbi]["life"]) - delta
		if float(_hive_beams[hbi]["life"]) <= 0.0:
			_hive_beams.remove_at(hbi)
		hbi -= 1
	if skill_cd > 0.0:
		skill_cd = maxf(0.0, skill_cd - delta)
	if ult_cd > 0.0:
		ult_cd = maxf(0.0, ult_cd - delta)

	if _bullet_time_timer > 0.0:
		_bullet_time_timer -= delta
		if spawner != null:
			spawner.enemy_time_scale = 0.25 if _bullet_time_timer > 0.0 else 1.0

	if _crimson_aura_timer > 0.0 and player != null and spawner != null:
		_crimson_aura_timer -= delta
		_crimson_tick -= delta
		if _crimson_tick <= 0.0:
			_crimson_tick = 0.30
			var bio_m: float = weapons.get_effective_damage_mult() if weapons != null else 1.0
			var hits: int = spawner.hit_area(player.global_position, 210.0, 58.0 * bio_m, 165.0, Color("#ff3b5c"), false, false, false, true)
			for bz: ZombieUnit in spawner.find_nearest_units(player.global_position, 210.0, 12):
				if not is_instance_valid(bz) or not bz.active:
					continue
				bz.apply_bleed(3.5)
			if hits > 0:
				player.heal(minf(player.max_hp * 0.06, float(hits) * player.max_hp * 0.015))

	if _hex_net_timer > 0.0 and player != null and spawner != null:
		_hex_net_timer -= delta
		_hex_net_tick -= delta
		if _hex_net_tick <= 0.0:
			_hex_net_tick = 0.45
			spawner.hit_area(player.global_position, 500.0, 92.0 * (weapons.get_effective_damage_mult() if weapons != null else 1.0), 115.0, Color("#00d2ff"), false, true, false, true)
			AudioHub.play("zap", -8.0, 0.08, 60)

	sync_mech_perma_turrets()
	var ctx_t: AttackContext = weapons.get_attack_context() if weapons != null else null
	var ti: int = _turrets.size() - 1
	while ti >= 0:
		var t: Dictionary = _turrets[ti]
		var is_perma: bool = bool(t.get("perma", false))
		if not is_perma:
			t["life"] = float(t["life"]) - delta
		elif player != null and (t["pos"] as Vector2).distance_squared_to(player.global_position) > 540.0 * 540.0:
			var slot_ang: float = float(t.get("slot_ang", 0.0))
			t["pos"] = player.global_position + Vector2.from_angle(slot_ang) * 96.0
		t["cd"] = float(t["cd"]) - delta
		t["recoil"] = maxf(0.0, float(t.get("recoil", 0.0)) - delta * 24.0)
		t["flash"] = maxf(0.0, float(t.get("flash", 0.0)) - delta)
		if float(t["cd"]) <= 0.0 and spawner != null:
			var tpos: Vector2 = t["pos"] as Vector2
			var tgt_pos: Vector2 = spawner.find_nearest_pos(tpos, 500.0)
			if tgt_pos != Vector2.INF:
				var perma_lv: int = ctx_t.mech_perma_turret_lv if ctx_t != null else 0
				t["cd"] = maxf(0.24, 0.42 - float(perma_lv) * 0.04)
				var aim_dir: Vector2 = (tgt_pos - tpos).normalized()
				t["angle"] = aim_dir.angle()
				t["recoil"] = 7.0
				t["flash"] = 0.12
				var dmg_t: float = 46.0 * (weapons.get_effective_damage_mult() if weapons != null else 1.0)
				var is_c_t: bool = ctx_t != null and ctx_t.mech_arc_inherit_lv > 0 and ctx_t.roll_crit()
				if is_c_t:
					dmg_t *= ctx_t.crit_dmg_mult
				_turret_shells.append({
					"pos": tpos + aim_dir * 22.0,
					"dir": aim_dir,
					"spd": 640.0,
					"dmg": dmg_t,
					"crit": is_c_t,
					"arc_jumps": (ctx_t.mech_arc_inherit_lv * 2) if ctx_t != null else 0,
					"emp_lv": ctx_t.mech_field_overclock_lv if ctx_t != null else 0,
					"life": 1.15
				})
				AudioHub.play("missile", -7.0, 0.08, 95, 1.25)
		if not is_perma and float(t["life"]) <= 0.0:
			_turrets.remove_at(ti)
		ti -= 1

	var si: int = _turret_shells.size() - 1
	while si >= 0:
		var sh: Dictionary = _turret_shells[si]
		sh["life"] = float(sh["life"]) - delta
		var spos: Vector2 = (sh["pos"] as Vector2) + (sh["dir"] as Vector2) * float(sh["spd"]) * delta
		sh["pos"] = spos
		var hit_now: bool = false
		if spawner != null:
			var near_z: ZombieUnit = spawner.hit_single_near(spos, 26.0, float(sh["dmg"]), sh["dir"] as Vector2, false, [], Color("#00d2ff"), false)
			if near_z != null:
				hit_now = true
				near_z.apply_shock(0.7)
				var emp_r: float = 75.0 + float(int(sh.get("emp_lv", 0))) * 20.0
				spawner.hit_area(spos, emp_r, float(sh["dmg"]) * 0.72, 140.0, Color("#00d2ff"), false, false, false, bool(sh.get("crit", false)))
				var jumps: int = int(sh.get("arc_jumps", 0))
				if jumps > 0:
					var chain_pts: PackedVector2Array = PackedVector2Array([spos])
					for cz: ZombieUnit in spawner.find_nearest_units(spos, 260.0, jumps):
						if is_instance_valid(cz) and cz.active:
							cz.apply_hit(float(sh["dmg"]) * 0.55, Vector2.ZERO, bool(sh.get("crit", false)), Color("#70f0ff"))
							chain_pts.append(cz.global_position)
					if vfx != null and chain_pts.size() > 1:
						vfx.spawn_lightning_arc(chain_pts, false)
				if vfx != null:
					vfx.spawn_explosion(spos, 75.0)
					vfx.spawn_sparks(spos, Color("#00d2ff"), 8)
					vfx.spawn_flash_light(spos, Color("#00d2ff"), 1.6, 1.5, 0.14)
				AudioHub.play("zap", -10.0, 0.12, 65)
		if hit_now or float(sh["life"]) <= 0.0:
			_turret_shells.remove_at(si)
		si -= 1

	var sbi: int = _sniper_beams.size() - 1
	while sbi >= 0:
		_sniper_beams[sbi]["life"] = float(_sniper_beams[sbi]["life"]) - delta
		if float(_sniper_beams[sbi]["life"]) <= 0.0:
			_sniper_beams.remove_at(sbi)
		sbi -= 1

	if _ground_layer != null:
		_ground_layer.queue_redraw()
	queue_redraw()

func _draw() -> void:
	for a: Dictionary in _allies:
		var ap: Vector2 = a["pos"] as Vector2
		var f_idx: int = int(float(a.get("phase", 0.0)) * 0.75) % 4
		draw_circle(ap + Vector2(0.0, 14.0), 18.0, Color(0.78, 0.14, 0.65, 0.34))
		draw_arc(ap + Vector2(0.0, 14.0), 22.0, 0.0, TAU, 20, Color("#d980fa"), 2.2)
		if _tex_ally_minion != null:
			var fw_a: float = float(_tex_ally_minion.get_width()) / 4.0
			var fh_a: float = float(_tex_ally_minion.get_height())
			var flip_x: float = -1.0 if bool(a.get("flip", false)) else 1.0
			draw_set_transform(ap + Vector2(0.0, -10.0), 0.0, Vector2(flip_x, 1.0))
			draw_texture_rect_region(_tex_ally_minion, Rect2(Vector2(-34.0, -34.0), Vector2(68.0, 68.0)), Rect2(float(f_idx) * fw_a, 0.0, fw_a, fh_a))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		# 头顶紫色统御印记，一眼区分友军
		var crown_y: float = ap.y - 44.0
		draw_colored_polygon(PackedVector2Array([Vector2(ap.x - 7.0, crown_y), Vector2(ap.x, crown_y - 8.0), Vector2(ap.x + 7.0, crown_y), Vector2(ap.x, crown_y + 4.0)]), Color("#e056fd"))
	if _hive_ult_timer > 0.0 and player != null:
		var hp_pos: Vector2 = player.global_position + Vector2(0.0, -92.0 + sin(Time.get_ticks_msec() * 0.008) * 7.0)
		var pulse: float = 1.0 + sin(Time.get_ticks_msec() * 0.015) * 0.08
		draw_circle(hp_pos, 64.0 * pulse, Color(1.0, 0.12, 0.30, 0.24))
		draw_arc(hp_pos, 68.0 * pulse, 0.0, TAU, 28, Color("#ff1e56"), 3.0)
		if _tex_hive_core != null:
			var hs: float = 108.0 * pulse
			draw_texture_rect(_tex_hive_core, Rect2(hp_pos - Vector2(hs * 0.5, hs * 0.5), Vector2(hs, hs)), false)
	for hb: Dictionary in _hive_beams:
		var ht: float = clampf(float(hb["life"]) / 0.25, 0.0, 1.0)
		draw_line(hb["from"] as Vector2, hb["to"] as Vector2, Color(1.0, 0.12, 0.34, ht), 8.0)
		draw_line(hb["from"] as Vector2, hb["to"] as Vector2, Color(1.0, 0.80, 0.85, ht), 2.5)

	for sb: Dictionary in _sniper_beams:
		var st: float = clampf(float(sb["life"]) / 0.24, 0.0, 1.0)
		draw_line(sb["from"] as Vector2, sb["to"] as Vector2, Color(0.78, 0.42, 0.96, st), 6.0 * st)
		draw_line(sb["from"] as Vector2, sb["to"] as Vector2, Color(1.0, 0.95, 1.0, st), 2.0)
	for sh: Dictionary in _turret_shells:
		var sp: Vector2 = sh["pos"] as Vector2
		var sd: Vector2 = sh["dir"] as Vector2
		draw_line(sp - sd * 24.0, sp, Color(0.0, 0.85, 1.0, 0.85), 6.0)
		draw_circle(sp, 6.5, Color("#00d2ff"))
		draw_circle(sp, 3.2, Color.WHITE)
	for t: Dictionary in _turrets:
		var tp: Vector2 = t["pos"] as Vector2
		var ang: float = float(t.get("angle", 0.0))
		var rec: float = float(t.get("recoil", 0.0))
		draw_circle(tp + Vector2(0.0, 8.0), 19.0, Color(0.0, 0.0, 0.0, 0.35))
		if _tex_turret_v4 != null:
			var hpos: Vector2 = tp - Vector2.from_angle(ang) * rec
			var flip_t: float = -1.0 if cos(ang) < 0.0 else 1.0
			draw_set_transform(hpos, 0.0, Vector2(flip_t, 1.0))
			draw_texture_rect(_tex_turret_v4, Rect2(Vector2(-38.0, -38.0), Vector2(76.0, 76.0)), false)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		if float(t.get("flash", 0.0)) > 0.0:
			var mf: Vector2 = tp + Vector2.from_angle(ang) * 24.0
			draw_circle(mf, 7.0, Color(0.45, 0.96, 1.0, 0.85))
			draw_circle(mf, 3.5, Color.WHITE)

func _spawn_ally(pos: Vector2) -> void:
	var max_allies: int = 12
	if weapons != null and weapons.mutant_mode:
		max_allies += weapons.get_passive_lv("gene_plague") * 2
	if _allies.size() >= max_allies:
		_allies.remove_at(0)
	_allies.append({"pos": pos, "life": 12.0, "bite_cd": 0.15, "phase": randf() * TAU, "flip": false})

func on_infected_kill(pos: Vector2) -> void:
	if active_class != "infected" or player == null:
		return
	if player.infection >= 95.0:
		_infected_kill_cnt += 1
		if _infected_kill_cnt >= 8:
			_infected_kill_cnt = 0
			_spawn_ally(pos)

func transform_to_infected() -> int:
	var bonus_picks: int = 3
	var elapsed_s: float = spawner.elapsed_sec if spawner != null else 0.0
	_bullet_time_timer = 0.0
	_crimson_aura_timer = 0.0
	_hex_net_timer = 0.0
	_turrets.clear()
	if spawner != null:
		spawner.enemy_time_scale = 1.0
	SaveManager.unlock_infected()
	selected_trial = "infected"
	active_class = "infected"
	ult_unlocked = true
	var d: Dictionary = get_def("infected")
	var col: Color = d["color"] as Color
	var cd_m: float = SaveManager.get_skill_cd_mult()
	skill_max_cd = float(d["skill_cd"]) * cd_m
	var ult_chip_m: float = 0.55 if SaveManager.equipped_chip == "m_ult" else 1.0
	ult_max_cd = float(d["ult_cd"]) * cd_m * ult_chip_m
	skill_cd = 0.0
	ult_cd = 0.0
	if player != null:
		_applied_pet_set_bonus_class = ""
		_applied_pet_set_bonus_val = 0.0
		player.apply_class_base_stats("infected")
		apply_class_pet_set_bonus("infected")
		player.is_infected_class = true
		player.infection = 100.0
		player.post_rampage_weak_timer = 0.0
		player.grant_invuln(3.0)
		player.level = 1
		player.xp = 0
		player.xp_to_next = 45
	if weapons != null:
		bonus_picks = weapons.enter_mutant_mode(elapsed_s)
	if player != null:
		player.blood_shield = maxf(player.blood_shield, player.max_hp * 0.60)
		player.apply_class_theme(col)
		player.set_class_skin("infected")
		player.heal(player.max_hp, true)
		player.stats_changed.emit()
	if vfx != null:
		vfx.spawn_ring(player.global_position, 420.0, col, 0.65)
		vfx.add_trauma(0.65, true)
		vfx.trigger_haptic(50)
	if spawner != null:
		if player != null:
			spawner.hit_area(player.global_position, 440.0, 260.0, 520.0, col, false, false, false, false)
		spawner.on_player_class_advanced(true)
	AudioHub.play("evolve", -2.0, 0.02, 150)
	class_unlocked.emit("infected", "零号感染者", col)
	ultimate_unlocked.emit("血源母巢降临", col)
	return bonus_picks

func _draw_ground() -> void:
	if _ground_layer == null:
		return
	var now_s: float = float(Time.get_ticks_msec()) * 0.001
	var vfx_a: float = SaveManager.get_vfx_alpha_mult()
	if _crimson_aura_timer > 0.0 and player != null:
		var cp: Vector2 = player.global_position
		var pulse: float = 1.0 + sin(now_s * 8.0) * 0.04
		_ground_layer.draw_circle(cp, 195.0 * pulse, Color(0.95, 0.12, 0.28, 0.06))
		_ground_layer.draw_arc(cp, 195.0 * pulse, 0.0, TAU, 40, Color(1.0, 0.28, 0.45, 0.34 * vfx_a), 1.9)
		_ground_layer.draw_arc(cp, 145.0, 0.0, TAU, 32, Color(1.0, 0.45, 0.55, 0.22), 1.5)
		for k: int in range(8):
			var ka: float = now_s * 2.2 + TAU * float(k) / 8.0
			_ground_layer.draw_line(cp + Vector2.from_angle(ka) * 165.0, cp + Vector2.from_angle(ka) * 195.0 * pulse, Color(1.0, 0.38, 0.52, 0.36), 1.8)
	if _hex_net_timer > 0.0 and player != null:
		var p: Vector2 = player.global_position
		var pts: PackedVector2Array = PackedVector2Array()
		var inner_pts: PackedVector2Array = PackedVector2Array()
		for i: int in range(7):
			var a: float = TAU * float(i) / 6.0 + now_s * 1.4
			var a2: float = TAU * float(i) / 6.0 - now_s * 1.8
			var vp: Vector2 = p + Vector2.from_angle(a) * 320.0
			pts.append(vp)
			inner_pts.append(p + Vector2.from_angle(a2) * 190.0)
			if i < 6:
				_ground_layer.draw_line(p + Vector2.from_angle(a) * 80.0, vp, Color(0.26, 0.72, 0.91, 0.14), 1.5)
				_ground_layer.draw_circle(vp, 5.0, Color(0.42, 0.82, 0.96, 0.38))
		_ground_layer.draw_circle(p, 320.0, Color(0.26, 0.72, 0.91, 0.04))
		_ground_layer.draw_polyline(pts, Color(0.26, 0.72, 0.91, 0.34 * vfx_a), 2.0)
		_ground_layer.draw_polyline(inner_pts, Color(0.42, 0.82, 0.96, 0.26), 1.6)

func sync_mech_perma_turrets() -> void:
	if active_class != "mech" or player == null or weapons == null:
		return
	var perma_lv: int = weapons.get_perk_lv("mech_perma_turret")
	var want_perma: int = 2 if perma_lv >= 3 else (1 if perma_lv >= 1 else 0)
	if want_perma <= 0:
		return
	var cur_perma: int = 0
	for t: Dictionary in _turrets:
		if bool(t.get("perma", false)):
			cur_perma += 1
	while cur_perma < want_perma:
		var ang: float = TAU * float(cur_perma) / float(maxi(1, want_perma))
		_turrets.append({
			"pos": player.global_position + Vector2.from_angle(ang) * 96.0,
			"life": 9999.0, "cd": 0.25, "angle": ang, "recoil": 0.0, "flash": 0.0,
			"perma": true, "slot_ang": ang
		})
		cur_perma += 1

func get_turret_count() -> int:
	return _turrets.size()
