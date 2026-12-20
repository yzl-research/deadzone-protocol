class_name ZombieSpawner
extends Node2D

signal wave_changed(wave_num: int, banner_text: String)
signal zombie_died(pos: Vector2, xp_val: int, is_elite: bool, is_boss: bool, was_burning: bool, was_frozen: bool, was_crit: bool, monster_kind: String, is_mid_boss: bool)
signal boss_spawned(boss_unit: ZombieUnit)
signal mid_boss_defeated(pos: Vector2, tier: int)
signal endless_loop_cleared(new_loop: int, bonus_score: int)

const MAX_ZOMBIES: int = 280
const CELL_SIZE: float = 96.0

var player: SurvivorPlayer = null
var vfx: VfxManager = null
var active_zombies: Array[ZombieUnit] = []
var active_boss: ZombieUnit = null
var secondary_boss: ZombieUnit = null
var enemy_time_scale: float = 1.0
var _pool: Array[ZombieUnit] = []
var _grid: Dictionary = {}
var _grid_pool: Array[Array] = []
var _acid_shots: Array[Dictionary] = []
var _hazard_pools: Array[Dictionary] = []
var _tex_toxic_pool: Texture2D
var _ground_layer: Node2D
var _ground_dirty: bool = false
var _acid_dirty: bool = false

# Difficulty & 30-min / Endless state
var difficulty_id: String = "hard"
var is_endless: bool = false
var endless_loop: int = 1
var base_hp_mult: float = 1.15
var base_dmg_mult: float = 1.05
var base_spd_mult: float = 1.02
var active_biome_id: String = "highway"
var biome_hp_mult: float = 1.0
var biome_spd_mult: float = 1.0
var _boss_rush_stage: int = 0
var time_scale: float = 1.0
var elite_interval: float = 58.0
var allow_boss_enrage: bool = true
var score_mult: float = 1.5
var affix_hp_mult: float = 1.0
var affix_dmg_mult: float = 1.0
var affix_spd_mult: float = 1.0
var affix_spawn_mult: float = 1.0
var affix_elite_mult: float = 1.0
var affix_elite_cd_mult: float = 1.0
var affix_score_mult: float = 1.0
var player_advanced: bool = false
var adv_ramp_sec: float = 0.0
var infected_awakened: bool = false
var infected_ramp_sec: float = 0.0

var elapsed_sec: float = 0.0
var loop_elapsed_sec: float = 0.0
var wave_index: int = 1
var _telegraphs: Array[Dictionary] = []
var _telegraph_cd: float = 6.5
var _spawn_timer: float = 0.5
var _elite_timer: float = 270.0
var _surround_timer: float = 180.0
var _boss1_triggered: bool = false
var _boss2_triggered: bool = false
var _final_boss_triggered: bool = false
var _afk_anchor: Vector2 = Vector2.ZERO
var _afk_stay_sec: float = 0.0

var _sf: Dictionary = {}

static func get_difficulty_defs() -> Array[Dictionary]:
	return [
		{
			"id": "easy", "name": "简单", "color": Color("#2ef292"),
			"hp": 0.85, "dmg": 0.85, "spd": 0.96, "t_scale": 0.80, "elite_cd": 54.0,
			"enrage": false, "score_mult": 1.0, "xp_mult": 1.25, "endless": false,
			"desc": "约13分钟 · 经验+25% · 轻松爽刷职业与融合套路"
		},
		{
			"id": "hard", "name": "困难", "color": Color("#29e3ff"),
			"hp": 1.15, "dmg": 1.18, "spd": 1.05, "t_scale": 1.0, "elite_cd": 40.0,
			"enrage": true, "score_mult": 1.5, "xp_mult": 1.0, "endless": false,
			"desc": "约17-19分钟 · 标准高压构筑 · 推荐体验"
		},
		{
			"id": "hell", "name": "地狱", "color": Color("#ff4757"),
			"hp": 1.65, "dmg": 1.55, "spd": 1.15, "t_scale": 1.0, "elite_cd": 28.0,
			"enrage": true, "score_mult": 2.4, "xp_mult": 1.0, "endless": false,
			"desc": "约18-20分钟 · 极限高压禁站桩 · 必须转职成型方能通关"
		},
		{
			"id": "endless", "name": "无尽", "color": Color("#c56cf0"),
			"hp": 1.25, "dmg": 1.25, "spd": 1.08, "t_scale": 1.0, "elite_cd": 34.0,
			"enrage": true, "score_mult": 2.5, "xp_mult": 1.0, "endless": true,
			"desc": "16.5分钟周目循环 · 每周目怪强翻倍 · 冲击最高分榜"
		}
	]

static func get_diff_def(diff_id: String) -> Dictionary:
	for d: Dictionary in get_difficulty_defs():
		if str(d["id"]) == diff_id:
			return d
	return get_difficulty_defs()[1]

func configure_difficulty(diff_id: String) -> void:
	var d: Dictionary = get_diff_def(diff_id)
	difficulty_id = str(d["id"])
	is_endless = bool(d["endless"])
	endless_loop = 1
	base_hp_mult = float(d["hp"])
	base_dmg_mult = float(d["dmg"])
	base_spd_mult = float(d["spd"])
	time_scale = float(d["t_scale"])
	elite_interval = float(d["elite_cd"])
	allow_boss_enrage = bool(d["enrage"])
	score_mult = float(d["score_mult"])
	affix_hp_mult = 1.0
	affix_dmg_mult = 1.0
	affix_spd_mult = 1.0
	affix_spawn_mult = 1.0
	affix_elite_mult = 1.0
	affix_elite_cd_mult = 1.0
	affix_score_mult = 1.0
	elapsed_sec = 0.0
	loop_elapsed_sec = 0.0
	wave_index = 1
	_boss1_triggered = false
	_boss2_triggered = false
	_final_boss_triggered = false
	_boss_rush_stage = 0
	secondary_boss = null
	player_advanced = false
	adv_ramp_sec = 0.0
	infected_awakened = false
	infected_ramp_sec = 0.0
	_elite_timer = 120.0 * time_scale
	_surround_timer = 120.0 * time_scale
	_afk_anchor = Vector2.ZERO
	_afk_stay_sec = 0.0
	enemy_time_scale = 1.0
	active_boss = null
	_acid_shots.clear()
	_hazard_pools.clear()
	_telegraphs.clear()

func get_current_score_mult() -> float:
	if is_endless:
		return score_mult * (1.0 + float(endless_loop - 1) * 0.65)
	return score_mult

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	y_sort_enabled = true
	_sf["walker"] = AnimHelper.get_character_frames("res://assets/sprites/z_walker_walk4.png", "res://assets/sprites/z_walker.png", 9.5)
	_sf["ghoul"] = AnimHelper.get_character_frames("res://assets/sprites/z_stalker_walk4.png", "res://assets/sprites/z_stalker.png", 14.0)
	_sf["spitter"] = AnimHelper.get_character_frames("res://assets/sprites/z_spitter_walk4.png", "res://assets/sprites/z_spitter.png", 8.5)
	_sf["bloater"] = AnimHelper.get_character_frames("res://assets/sprites/z_bloater_walk4.png", "res://assets/sprites/z_bloater.png", 7.5)
	_sf["licker"] = AnimHelper.get_character_frames("res://assets/sprites/z_stalker_walk4.png", "res://assets/sprites/z_stalker.png", 14.5)
	_sf["rad_brute"] = AnimHelper.get_character_frames("res://assets/sprites/z_brute_walk4.png", "res://assets/sprites/z_brute.png", 7.2)
	_sf["hunter"] = AnimHelper.get_character_frames("res://assets/sprites/z_runner_walk4.png", "res://assets/sprites/z_runner.png", 13.0)
	_sf["runner"] = AnimHelper.get_character_frames("res://assets/sprites/z_runner_walk4.png", "res://assets/sprites/z_runner.png", 13.5)
	_sf["brute"] = AnimHelper.get_character_frames("res://assets/sprites/z_brute_walk4.png", "res://assets/sprites/z_brute.png", 7.8)
	_sf["titan"] = AnimHelper.get_character_frames("res://assets/sprites/z_shield_walk4.png", "res://assets/sprites/z_shield.png", 7.5)
	_sf["tyrant"] = AnimHelper.get_character_frames("res://assets/sprites/z_boss_tyrant_walk4.png", "res://assets/sprites/z_boss_tyrant.png", 8.0)
	_sf["amalgam"] = AnimHelper.get_character_frames("res://assets/sprites/z_boss_hive_walk4.png", "res://assets/sprites/z_boss_hive.png", 8.5)
	_sf["amalgam_overload"] = _sf["amalgam"]
	_tex_toxic_pool = load("res://assets/vfx/vfx_toxic_pool.png") as Texture2D
	_ground_layer = Node2D.new()
	_ground_layer.z_as_relative = false
	_ground_layer.z_index = -5
	_ground_layer.draw.connect(_draw_ground)
	add_child(_ground_layer)

	for i: int in range(MAX_ZOMBIES):
		var z: ZombieUnit = ZombieUnit.new()
		z.killed.connect(_on_zombie_killed)
		z.acid_shot_fired.connect(_on_acid_shot_fired)
		z.summon_minions.connect(_on_summon_minions)
		z.hazard_pool_spawned.connect(_on_hazard_pool_spawned)
		z.explosion_triggered.connect(_on_explosion_triggered)
		add_child(z)
		_pool.append(z)

func _get_scaling() -> Dictionary:
	var mins: float = loop_elapsed_sec / 60.0
	var loop_exp: float = minf(float(endless_loop - 1), 8.0)
	var loop_hp: float = pow(2.15, loop_exp) if is_endless else 1.0
	var loop_dmg: float = pow(1.30, loop_exp) if is_endless else 1.0
	var loop_spd: float = (1.0 + 0.06 * float(endless_loop - 1)) if is_endless else 1.0
	# V6.1：分段阻尼曲线（7分钟后斜率折半，避免10-15分钟小怪血量/伤害指数爆炸秒杀）
	var eff_mins: float = mins if mins <= 7.0 else (7.0 + (mins - 7.0) * 0.52)
	var lin_g: float = 0.22 if difficulty_id == "easy" else (0.38 if difficulty_id == "hard" else 0.50)
	var quad_g: float = 0.028 if difficulty_id == "easy" else (0.048 if difficulty_id == "hard" else 0.068)
	var dmg_g: float = 0.09 if difficulty_id == "easy" else (0.14 if difficulty_id == "hard" else 0.18)
	var adv_t: float = clampf(adv_ramp_sec / 45.0, 0.0, 1.0) if player_advanced else 0.0
	var inf_t: float = clampf(infected_ramp_sec / 30.0, 0.0, 1.0) if infected_awakened else 0.0
	var adv_hp: float = lerpf(1.38, 1.75, inf_t) if infected_awakened else lerpf(1.0, 1.38, adv_t)
	var adv_dmg: float = lerpf(1.22, 1.45, inf_t) if infected_awakened else lerpf(1.0, 1.22, adv_t)
	if player_advanced and player != null:
		var lv_over: float = clampf(float(player.level - 4), 0.0, 20.0)
		adv_hp *= (1.0 + lv_over * 0.016)
		adv_dmg *= (1.0 + lv_over * 0.010)
	var adv_spd: float = lerpf(1.06, 1.12, inf_t) if infected_awakened else lerpf(1.0, 1.06, adv_t)
	var late_m: float = maxf(0.0, mins - 7.5 * time_scale)
	var late_hp: float = 1.0 + late_m * 0.12
	var late_dmg: float = 1.0 + late_m * 0.035
	var hp_m: float = base_hp_mult * (1.0 + lin_g * eff_mins + quad_g * eff_mins * eff_mins) * loop_hp * adv_hp * late_hp * biome_hp_mult
	var raw_dmg_m: float = base_dmg_mult * (1.0 + dmg_g * eff_mins) * loop_dmg * adv_dmg * late_dmg
	var dmg_cap: float = (3.8 if difficulty_id == "easy" else (5.8 if difficulty_id == "hard" else 8.2)) * loop_dmg
	var dmg_m: float = minf(dmg_cap, raw_dmg_m)
	var spd_m: float = minf(1.72, base_spd_mult * (1.0 + 0.020 * eff_mins) * loop_spd * adv_spd * biome_spd_mult)
	# V34.0: 精英怪独立时间成长（保留普通小怪 7 分钟阻尼）
	var elite_loop_m: float = pow(1.20, loop_exp) if is_endless else 1.0
	var elite_hp_mult: float = (1.0 + maxf(0.0, mins - 3.0) * 0.14) * elite_loop_m
	var tenacity_min: float = 4.0 if difficulty_id == "hell" else 7.5
	var tenacity: bool = (mins >= tenacity_min * time_scale) or (is_endless and endless_loop > 1)
	return {"hp": hp_m, "elite_hp": elite_hp_mult, "dmg": dmg_m, "spd": spd_m, "tenacity": tenacity, "mins": mins}

func _process(delta: float) -> void:
	if get_tree().paused: return
	if player == null:
		return
	elapsed_sec += delta
	loop_elapsed_sec += delta
	if player_advanced and adv_ramp_sec < 45.0:
		adv_ramp_sec += delta
	if infected_awakened and infected_ramp_sec < 30.0:
		infected_ramp_sec += delta
	# V6.8 真·反站桩机制（0:45起检测原地停顿>=2.5s即触发三连高伤酸液炮击+毒池）+ Boss红圈砸地
	var has_boss_alive: bool = false
	for bz: ZombieUnit in active_zombies:
		if is_instance_valid(bz) and bz.active and (bz.is_boss or bz.is_mid_boss):
			has_boss_alive = true
			break
	if _afk_anchor == Vector2.ZERO:
		_afk_anchor = player.global_position
	if player.global_position.distance_squared_to(_afk_anchor) <= 90.0 * 90.0:
		_afk_stay_sec += delta
	else:
		_afk_anchor = player.global_position
		_afk_stay_sec = 0.0
	if loop_elapsed_sec >= 45.0 * time_scale and _afk_stay_sec >= 2.5:
		_afk_stay_sec = 1.15
		var shell_cnt: int = 3 if difficulty_id == "hell" else (2 if difficulty_id != "easy" else 1)
		for si: int in range(shell_cnt):
			var off: Vector2 = Vector2.ZERO if si == 0 else Vector2.from_angle(randf() * TAU) * randf_range(42.0, 96.0)
			_telegraphs.append({"pos": player.global_position + off, "rad": 112.0, "timer": 0.92 + float(si) * 0.22, "max_t": 0.92 + float(si) * 0.22, "boss": false, "afk": true})
	if has_boss_alive or loop_elapsed_sec >= 120.0 * time_scale:
		_telegraph_cd -= delta
		if _telegraph_cd <= 0.0:
			_telegraph_cd = 4.6 if has_boss_alive else (6.2 if difficulty_id == "hell" else 7.8)
			_telegraphs.append({"pos": player.global_position, "rad": 135.0 if has_boss_alive else 108.0, "timer": 1.10, "max_t": 1.10, "boss": has_boss_alive, "afk": false})
	var tgi: int = _telegraphs.size() - 1
	while tgi >= 0:
		var tg: Dictionary = _telegraphs[tgi]
		tg["timer"] = float(tg["timer"]) - delta
		if float(tg["timer"]) <= 0.0:
			var tp: Vector2 = tg["pos"] as Vector2
			var tr: float = float(tg["rad"])
			var is_afk_tg: bool = bool(tg.get("afk", false))
			if player.global_position.distance_squared_to(tp) <= tr * tr:
				var afk_pct: float = 0.35 if difficulty_id == "hell" else (0.26 if difficulty_id != "easy" else 0.18)
				var burst: float = player.max_hp * (0.38 if bool(tg["boss"]) else (afk_pct if is_afk_tg else 0.24))
				player.take_damage(burst)
			if is_afk_tg:
				_on_hazard_pool_spawned(tp, tr * 0.72, 4.0, Color("#6bff4e"), 22.0 * base_dmg_mult)
			if vfx != null:
				vfx.spawn_explosion(tp, tr)
				vfx.add_trauma(0.45, true)
			_telegraphs.remove_at(tgi)
		tgi -= 1

	var new_wave: int = int(loop_elapsed_sec / (60.0 * time_scale)) + 1
	if new_wave != wave_index:
		wave_index = new_wave
		var prefix: String = ("[周目%d] " % endless_loop) if is_endless else ""
		wave_changed.emit(wave_index, "%s第 %d 波变异潮逼近！" % [prefix, wave_index])

	# Three Boss Checkpoints (5:30, 11:00, 16:30 on Hard/Hell/Endless; ~4:24, 8:48, 13:12 on Easy)
	if not _boss1_triggered and loop_elapsed_sec >= 330.0 * time_scale:
		_boss1_triggered = true
		spawn_mid_boss(1)
	if not _boss2_triggered and loop_elapsed_sec >= 660.0 * time_scale:
		_boss2_triggered = true
		spawn_mid_boss(2)
	if not _final_boss_triggered and loop_elapsed_sec >= 990.0 * time_scale:
		_final_boss_triggered = true
		spawn_final_boss_now()

	# 360-degree Blood Moon Surround Wave every 2 minutes
	_surround_timer -= delta
	if _surround_timer <= 0.0:
		_surround_timer = 120.0 * time_scale
		_spawn_surround_ring()

	var mins_now: float = loop_elapsed_sec / 60.0
	var adv_ramp: float = lerpf(1.0, 1.10, clampf(adv_ramp_sec / 45.0, 0.0, 1.0)) if player_advanced else 1.0
	var hell_ramp: float = ((1.0 + minf(0.35, mins_now * 0.032)) if (difficulty_id == "hell" or is_endless) else 1.0) * adv_ramp
	var raw_cap: float = 24.0 + mins_now * 16.0 if mins_now < 1.0 else (40.0 + (mins_now - 1.0) * 23.0 if mins_now < 4.0 else (109.0 + (mins_now - 4.0) * 17.0 if mins_now < 10.0 else 211.0 + (mins_now - 10.0) * 14.0))
	var target_cap: int = mini(MAX_ZOMBIES, int(roundf(raw_cap * hell_ramp)))
	var raw_batch: float = 2.0 + mins_now * 1.2 if mins_now < 1.0 else (3.0 + (mins_now - 1.0) * 0.9 if mins_now < 4.0 else 5.5 + (mins_now - 4.0) * 0.55)
	var batch_size: int = clampi(int(roundf(raw_batch * hell_ramp)), 1, 14)
	_spawn_timer -= delta
	if _spawn_timer <= 0.0 and active_zombies.size() < target_cap:
		var base_cd: float = 0.72 - mins_now * 0.16 if mins_now < 1.0 else (0.56 - (mins_now - 1.0) * 0.07 if mins_now < 4.0 else maxf(0.10, 0.34 - (mins_now - 4.0) * 0.02))
		_spawn_timer = maxf(0.10, base_cd / (hell_ramp * affix_spawn_mult))
		for b: int in range(batch_size):
			if active_zombies.size() >= target_cap:
				break
			_spawn_normal()

	_elite_timer -= delta
	if _elite_timer <= 0.0 and not _pool.is_empty():
		var cd_mult: float = maxf(0.65, 1.0 - float(endless_loop - 1) * 0.1)
		_elite_timer = elite_interval * cd_mult
		_spawn_elite()
		# Hell / Endless late game spawns paired elites!
		if (difficulty_id == "hell" or is_endless) and (mins_now >= 11.0 * time_scale or endless_loop > 1):
			_spawn_elite()

	_rebuild_grid()
	_step_all_zombies(delta)
	_step_acid_shots(delta)
	_step_hazard_pools(delta)
	if _ground_layer != null:
		var has_ground: bool = not _hazard_pools.is_empty() or not _telegraphs.is_empty()
		if has_ground:
			_ground_layer.queue_redraw()
			_ground_dirty = true
		elif _ground_dirty:
			_ground_layer.queue_redraw()
			_ground_dirty = false
	if not _acid_shots.is_empty():
		queue_redraw()
		_acid_dirty = true
	elif _acid_dirty:
		queue_redraw()
		_acid_dirty = false

func _spawn_surround_ring() -> void:
	if player == null:
		return
	var ring_cnt: int = 16 if difficulty_id == "easy" else 22
	var kind: String = "ghoul" if loop_elapsed_sec >= 90.0 * time_scale else "walker"
	var bid: String = StageBiomeSystem.normalize_id(active_biome_id)
	for i: int in range(ring_cnt):
		if _pool.is_empty():
			break
		var a: float = TAU * float(i) / float(ring_cnt)
		var raw_pos: Vector2 = player.global_position + Vector2.from_angle(a) * 430.0
		spawn_by_kind(kind, StageBiomeSystem.clamp_to_bounds(bid, raw_pos, 28.0))
	wave_changed.emit(wave_index, "血月围城！四面尸潮合围！")

func spawn_by_kind(kind: String, pos: Vector2, mid_boss_tier: int = 0) -> ZombieUnit:
	if _pool.is_empty() or player == null:
		return null
	var z: ZombieUnit = _pool.pop_back() as ZombieUnit
	var sc: Dictionary = _get_scaling()
	var hp_m: float = float(sc["hp"])
	var elite_hp_m: float = float(sc.get("elite_hp", 1.0))
	var dmg_m: float = float(sc["dmg"])
	var spd_m: float = float(sc["spd"])
	var tenacity: bool = bool(sc["tenacity"])
	var sf: SpriteFrames = _sf.get(kind, _sf["walker"]) as SpriteFrames

	match kind:
		"runner":
			z.activate(sf, 0.96, 46.0 * hp_m, 142.0 * spd_m, 12, player, false, pos, false, "runner", "赤潮疾跑尸", false, dmg_m, tenacity, false)
		"brute":
			z.activate(sf, 1.32, 165.0 * hp_m, 72.0 * spd_m, 22, player, false, pos, false, "brute", "重甲腐尸", false, dmg_m * 1.15, true, false)
		"ghoul":
			z.activate(sf, 0.94, 38.0 * hp_m, 126.0 * spd_m, 10, player, false, pos, false, "ghoul", "辐射狂尸鬼", false, dmg_m, tenacity, false)
		"spitter":
			z.activate(sf, 1.02, 68.0 * hp_m, 80.0 * spd_m, 13, player, false, pos, false, "spitter", "吐酸畸变体", false, dmg_m, tenacity, false)
		"bloater":
			z.activate(sf, 1.18, 85.0 * hp_m, 76.0 * spd_m, 16, player, false, pos, false, "bloater", "自爆膨化尸", false, dmg_m, tenacity, false)
		"licker":
			z.activate(sf, 1.24, 2400.0 * hp_m * elite_hp_m, 124.0 * spd_m, 101, player, true, pos, false, "licker", "舔食者", false, dmg_m, tenacity, false)
		"rad_brute":
			z.activate(sf, 1.52, 4200.0 * hp_m * elite_hp_m, 78.0 * spd_m, 137, player, true, pos, false, "rad_brute", "辐射重装者", false, dmg_m, tenacity, false)
		"hunter":
			z.activate(sf, 1.32, 3000.0 * hp_m * elite_hp_m, 120.0 * spd_m, 129, player, true, pos, false, "hunter", "猎杀者", false, dmg_m, tenacity, false)
		"tyrant":
			var is_t2: bool = mid_boss_tier >= 2
			var loop_hp: float = pow(1.85, minf(float(endless_loop - 1), 8.0)) if is_endless else 1.0
			var adv_b: float = 1.50 if infected_awakened else (1.30 if player_advanced else 1.0)
			var base_b_hp: float = (125000.0 if is_t2 else 48000.0) * base_hp_mult * loop_hp * adv_b * affix_elite_mult
			var b_name: String = "暴君·复仇改型" if is_t2 else "暴君 T-00"
			z.activate(sf, 2.05 if is_t2 else 1.88, base_b_hp, (98.0 if is_t2 else 90.0) * base_spd_mult, 550 if is_t2 else 340, player, true, pos, true, "tyrant", b_name, true, dmg_m, true, allow_boss_enrage, mid_boss_tier)
			active_boss = z
		"titan":
			var loop_hp_ti: float = pow(1.85, minf(float(endless_loop - 1), 8.0)) if is_endless else 1.0
			var adv_ti: float = 1.50 if infected_awakened else (1.30 if player_advanced else 1.0)
			var ti_hp: float = 185000.0 * base_hp_mult * loop_hp_ti * adv_ti * affix_elite_mult * biome_hp_mult
			z.activate(sf, 2.22, ti_hp, 82.0 * base_spd_mult * biome_spd_mult, 820, player, true, pos, true, "titan", "裂变泰坦", true, dmg_m * 1.12, true, allow_boss_enrage, 2)
			active_boss = z
		"amalgam_overload":
			var loop_hp_ov: float = pow(1.85, minf(float(endless_loop - 1), 8.0)) if is_endless else 1.0
			var adv_ov: float = 1.55 if infected_awakened else (1.32 if player_advanced else 1.0)
			var ov_hp: float = 340000.0 * base_hp_mult * loop_hp_ov * adv_ov * affix_elite_mult * biome_hp_mult
			z.activate(sf, 2.48, ov_hp, 94.0 * base_spd_mult * biome_spd_mult, 1800, player, true, pos, true, "amalgam_overload", "血源融合怪·过载母体", false, dmg_m * 1.18, true, allow_boss_enrage, 4)
			active_boss = z
		"amalgam":
			var loop_hp2: float = pow(1.85, minf(float(endless_loop - 1), 8.0)) if is_endless else 1.0
			var adv_f: float = 1.50 if infected_awakened else (1.30 if player_advanced else 1.0)
			var final_hp: float = 260000.0 * base_hp_mult * loop_hp2 * adv_f * affix_elite_mult
			var f_name: String = ("血源融合怪 · 周目%d" % endless_loop) if is_endless else "血源融合怪"
			z.activate(sf, 2.30, final_hp, 90.0 * base_spd_mult, 1200, player, true, pos, true, "amalgam", f_name, false, dmg_m, true, allow_boss_enrage, 3)
			active_boss = z
		_:
			z.activate(sf, 1.0, 52.0 * hp_m, 80.0 * spd_m, 8, player, false, pos, false, "walker", "感染步履尸", false, dmg_m, tenacity, false)
	active_zombies.append(z)
	return z

func spawn_mid_boss(tier: int) -> void:
	if player == null:
		return
	var bid: String = StageBiomeSystem.normalize_id(active_biome_id)
	if bid == "zero_hive":
		if active_boss != null and is_instance_valid(active_boss) and active_boss.active:
			return
		if _boss_rush_stage == 0:
			var z1: ZombieUnit = spawn_by_kind("tyrant", player.global_position + Vector2(0.0, -450.0), 1)
			if z1 != null:
				z1.is_mid_boss = true
				wave_changed.emit(wave_index, "终章连战 1/4：【暴君 T-00】破墙降临！")
				boss_spawned.emit(z1)
		elif _boss_rush_stage == 1:
			var z2: ZombieUnit = spawn_by_kind("tyrant", player.global_position + Vector2(0.0, -450.0), 2)
			if z2 != null:
				z2.is_mid_boss = true
				wave_changed.emit(wave_index, "终章连战 2/4：【暴君·复仇改型】破墙降临！")
				boss_spawned.emit(z2)
		elif _boss_rush_stage == 2:
			var zt: ZombieUnit = spawn_by_kind("titan", player.global_position + Vector2(0.0, -460.0), 2)
			if zt != null:
				zt.is_mid_boss = true
				wave_changed.emit(wave_index, "终章连战 3/4：【裂变泰坦】重踏降临！")
				boss_spawned.emit(zt)
		return
	if bid == "titan_wall" and tier >= 2:
		var z_a: ZombieUnit = spawn_by_kind("tyrant", player.global_position + Vector2(-210.0, -450.0), 2)
		var z_b: ZombieUnit = spawn_by_kind("titan", player.global_position + Vector2(210.0, -450.0), 2)
		if z_b != null and z_a != null:
			active_boss = z_b
			secondary_boss = z_a
		wave_changed.emit(wave_index, "双首领警报：【装甲复仇暴君】+【重装泰坦】降临封锁墙")
		if z_b != null:
			boss_spawned.emit(z_b)
		elif z_a != null:
			boss_spawned.emit(z_a)
		return
	if bid == "reactor" and tier >= 2:
		var z_r: ZombieUnit = spawn_by_kind("titan", player.global_position + Vector2(0.0, -460.0), 2)
		if z_r != null:
			wave_changed.emit(wave_index, "电站首领：【裂变泰坦】冲破冷却核心！")
			boss_spawned.emit(z_r)
		return
	var z: ZombieUnit = spawn_by_kind("tyrant", player.global_position + Vector2(0.0, -450.0), tier)
	if z != null:
		if tier >= 2:
			spawn_by_kind("licker", player.global_position + Vector2(-240.0, -400.0))
			spawn_by_kind("licker", player.global_position + Vector2(240.0, -400.0))
			wave_changed.emit(wave_index, "二阶 Boss【暴君·复仇改型】携双舔食者降临！")
		else:
			wave_changed.emit(wave_index, "一阶 Boss【暴君 T-00】破墙降临！击败必掉本命升级！")
		boss_spawned.emit(z)

func spawn_final_boss_now() -> void:
	if player == null:
		return
	var bid: String = StageBiomeSystem.normalize_id(active_biome_id)
	if bid == "zero_hive":
		if _boss_rush_stage < 3:
			if active_boss == null:
				spawn_mid_boss(1 if _boss_rush_stage == 0 else 2)
			return
		_final_boss_triggered = true
		var z_ov: ZombieUnit = spawn_by_kind("amalgam_overload", player.global_position + Vector2(0.0, -500.0), 4)
		if z_ov != null:
			z_ov.is_mid_boss = false
			wave_changed.emit(wave_index, "终章连战 4/4：终极 Boss【血源融合怪·过载母体】三阶段觉醒！")
			boss_spawned.emit(z_ov)
		return
	var z: ZombieUnit = spawn_by_kind("amalgam", player.global_position + Vector2(0.0, -480.0), 3)
	if z != null:
		var msg: String = ("无尽第 %d 周目关底【血源融合怪】觉醒！" % endless_loop) if is_endless else "终极警报：关底 Boss【血源融合怪】觉醒！"
		wave_changed.emit(wave_index, msg)
		boss_spawned.emit(z)

func respawn_boss_from_snapshot(boss_data: Dictionary) -> void:
	if boss_data.is_empty() or player == null:
		return
	var kind: String = str(boss_data.get("kind", "tyrant"))
	var is_mid: bool = bool(boss_data.get("is_mid_boss", kind == "tyrant"))
	var tier: int = int(boss_data.get("boss_tier", 1 if is_mid else 3))
	var saved_hp: float = float(boss_data.get("hp", 0.0))
	var saved_max_hp: float = float(boss_data.get("max_hp", 0.0))
	var pos: Vector2 = Vector2(float(boss_data.get("pos_x", player.global_position.x)), float(boss_data.get("pos_y", player.global_position.y - 450.0)))
	var z: ZombieUnit = spawn_by_kind(kind, pos, tier)
	if z == null:
		return
	z.is_mid_boss = is_mid
	z.boss_tier = tier
	if saved_max_hp > 0.0:
		z.max_hp = saved_max_hp
	if saved_hp > 0.0:
		z.hp = minf(saved_hp, z.max_hp)
	active_boss = z
	boss_spawned.emit(z)

func _spawn_normal() -> void:
	var bid: String = StageBiomeSystem.normalize_id(active_biome_id)
	var pos: Vector2 = StageBiomeSystem.pick_spawn_position(bid, player.global_position, 430.0, 560.0)
	var r: float = randf()
	var t: float = loop_elapsed_sec / maxf(0.2, time_scale)
	if bid == "city_tide" and r < 0.28:
		spawn_by_kind("runner", pos)
		return
	elif (bid == "titan_wall" or bid == "reactor") and t >= 90.0 and r < 0.18:
		spawn_by_kind("brute", pos)
		return
	elif bid == "zero_hive" and r < 0.22:
		spawn_by_kind("runner" if randf() < 0.55 else "brute", pos)
		return
	if t >= 220.0 and r < 0.20:
		spawn_by_kind("bloater", pos)
	elif t >= 110.0 and r < 0.38:
		spawn_by_kind("spitter", pos)
	elif t >= 55.0 and r < 0.66:
		spawn_by_kind("ghoul", pos)
	else:
		spawn_by_kind("walker", pos)

func on_player_class_advanced(is_infected: bool) -> void:
	player_advanced = true
	if is_infected:
		infected_awakened = true
		wave_changed.emit(wave_index, "零号母体觉醒！3秒无敌清场，尸潮将在30秒内逐步狂暴！")
	else:
		wave_changed.emit(wave_index, "职业觉醒警报！尸潮将在45秒内逐步进化（血量+38% / 伤害+22%）！")
	if player != null and not _pool.is_empty():
		var pos_e: Vector2 = player.global_position + Vector2.from_angle(randf() * TAU) * 460.0
		spawn_by_kind("hunter" if is_infected else "licker", pos_e)

func _spawn_elite() -> void:
	var bid_e: String = StageBiomeSystem.normalize_id(active_biome_id)
	var pos: Vector2 = StageBiomeSystem.pick_spawn_position(bid_e, player.global_position, 450.0, 540.0)
	var t: float = loop_elapsed_sec / maxf(0.2, time_scale)
	var kind: String = "licker"
	var msg: String = "精英警报：【舔食者】潜伏逼近！"
	if t >= 420.0 or (is_endless and endless_loop > 1):
		var pick: int = randi() % 3
		if pick == 0:
			kind = "hunter"
			msg = "精英警报：【猎杀者】跃击袭来！"
		elif pick == 1:
			kind = "rad_brute"
			msg = "精英警报：【辐射重装者】重踏登场！"
	elif t >= 260.0:
		kind = "rad_brute" if randf() < 0.6 else "licker"
		msg = "精英警报：【辐射重装者】重踏登场！" if kind == "rad_brute" else msg
	spawn_by_kind(kind, pos)
	wave_changed.emit(wave_index, msg)

func destroy_acid_near(center: Vector2, rad: float) -> void:
	var r_sq: float = rad * rad
	var i: int = _acid_shots.size() - 1
	while i >= 0:
		var s: Dictionary = _acid_shots[i]
		if center.distance_squared_to(s["pos"] as Vector2) <= r_sq:
			_acid_shots.remove_at(i)
		i -= 1

func _on_acid_shot_fired(origin: Vector2, dir: Vector2, spd: float, dmg: float) -> void:
	_acid_shots.append({"pos": origin, "vel": dir * spd, "life": 3.2, "dmg": dmg})

func _on_summon_minions(center: Vector2, kind: String, count: int) -> void:
	if kind == "licker" or kind == "rad_brute" or kind == "hunter":
		var elite_cnt: int = 0
		for z: ZombieUnit in active_zombies:
			if is_instance_valid(z) and z.active and z.is_elite and not z.is_boss:
				elite_cnt += 1
		if elite_cnt >= 6:
			return
	for i: int in range(count):
		var pos: Vector2 = center + Vector2.from_angle(randf() * TAU) * randf_range(90.0, 150.0)
		spawn_by_kind(kind, pos)

func _on_hazard_pool_spawned(pos: Vector2, rad: float, dur: float, col: Color, dps: float) -> void:
	if _hazard_pools.size() >= 6:
		_hazard_pools.remove_at(0)
	_hazard_pools.append({"pos": pos, "rad": rad, "life": dur, "max_life": dur, "col": col, "dps": dps, "tick": 0.25, "rot": randf() * TAU})

func _on_explosion_triggered(pos: Vector2, rad: float, p_dmg: float, friendly_dmg: float, col: Color) -> void:
	if vfx != null:
		vfx.spawn_explosion(pos, rad)
		vfx.add_trauma(0.36)
	if p_dmg > 0.0 and player != null and pos.distance_squared_to(player.global_position) <= rad * rad:
		player.take_damage(p_dmg)
	if friendly_dmg > 0.0:
		hit_area(pos, rad, friendly_dmg, 240.0, col, true, false, false, false)

func _step_acid_shots(delta: float) -> void:
	var eff_d: float = delta * enemy_time_scale
	var i: int = _acid_shots.size() - 1
	while i >= 0:
		var s: Dictionary = _acid_shots[i]
		var pos: Vector2 = (s["pos"] as Vector2) + (s["vel"] as Vector2) * eff_d
		s["pos"] = pos
		s["life"] = float(s["life"]) - eff_d
		var hit_p: bool = player != null and pos.distance_squared_to(player.global_position) <= 24.0 * 24.0
		if hit_p:
			player.take_damage(float(s["dmg"]))
			_acid_shots.remove_at(i)
		elif float(s["life"]) <= 0.0:
			_acid_shots.remove_at(i)
		i -= 1

func _step_hazard_pools(delta: float) -> void:
	var i: int = _hazard_pools.size() - 1
	while i >= 0:
		var hp_d: Dictionary = _hazard_pools[i]
		hp_d["life"] = float(hp_d["life"]) - delta
		var p: Vector2 = hp_d["pos"] as Vector2
		var rad: float = float(hp_d["rad"])
		var in_pool: bool = player != null and p.distance_squared_to(player.global_position) <= rad * rad
		if in_pool and not player.is_infected_class:
			player.add_infection(6.0 * delta)
		hp_d["tick"] = float(hp_d["tick"]) - delta
		if float(hp_d["tick"]) <= 0.0:
			hp_d["tick"] = 0.45
			if in_pool:
				player.take_damage(float(hp_d["dps"]) * 0.45)
		if float(hp_d["life"]) <= 0.0:
			_hazard_pools.remove_at(i)
		i -= 1

func _draw_ground() -> void:
	if _ground_layer == null:
		return
	var now_s: float = float(Time.get_ticks_msec()) * 0.001
	var vfx_a: float = SaveManager.get_vfx_alpha_mult()
	for hp_d: Dictionary in _hazard_pools:
		var p: Vector2 = hp_d["pos"] as Vector2
		var r: float = float(hp_d["rad"])
		var a: float = clampf(float(hp_d["life"]) / maxf(0.1, float(hp_d["max_life"])), 0.0, 1.0)
		var fade: float = minf(1.0, a * 2.4)
		var pulse: float = 1.0 + sin(now_s * 5.0 + float(hp_d.get("rot", 0.0))) * 0.05
		var draw_r: float = r * 1.12 * pulse
		if _tex_toxic_pool != null:
			_ground_layer.draw_set_transform(p, float(hp_d.get("rot", 0.0)) + now_s * 0.35, Vector2.ONE)
			_ground_layer.draw_texture_rect(_tex_toxic_pool, Rect2(Vector2(-draw_r, -draw_r), Vector2(draw_r * 2.0, draw_r * 2.0)), false, Color(0.92, 0.95, 0.62, 0.46 * fade * vfx_a))
			_ground_layer.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			_ground_layer.draw_arc(p, r * 0.96, 0.0, TAU, 28, Color(0.82, 0.36, 0.92, 0.42 * fade), 2.0)
		else:
			var c: Color = hp_d["col"] as Color
			_ground_layer.draw_circle(p, r, Color(c.r, c.g, c.b, 0.20 * fade))
		# 冒泡酸液气泡粒子（弱化至酸黄低噪声）
		for bi: int in range(2):
			var ba: float = float(hp_d.get("rot", 0.0)) + float(bi) * 3.1 + now_s * 1.4
			var br: float = r * (0.30 + 0.34 * fmod(now_s * 0.8 + float(bi) * 0.37, 1.0))
			var bp: Vector2 = p + Vector2.from_angle(ba) * br
			_ground_layer.draw_circle(bp, 3.0, Color(0.88, 0.92, 0.35, 0.42 * fade))
	for tg: Dictionary in _telegraphs:
		var tp: Vector2 = tg["pos"] as Vector2
		var tr: float = float(tg["rad"])
		var prog: float = 1.0 - clampf(float(tg["timer"]) / float(tg["max_t"]), 0.0, 1.0)
		_ground_layer.draw_circle(tp, tr, Color(0.95, 0.06, 0.16, 0.08 + 0.05 * prog))
		_ground_layer.draw_circle(tp, tr * prog, Color(1.0, 0.14, 0.24, 0.14))
		_ground_layer.draw_arc(tp, tr, 0.0, TAU, 36, Color("#ff1e56"), 3.0)
		# 旋转警示锯齿环 + 战术靶心十字
		for seg: int in range(8):
			var sa: float = now_s * 2.4 + TAU * float(seg) / 8.0
			_ground_layer.draw_arc(tp, tr + 6.0, sa, sa + 0.38, 6, Color(1.0, 0.42, 0.32, 0.85), 3.0)
		var cr: float = tr * 0.32
		_ground_layer.draw_line(tp + Vector2(-cr, 0.0), tp + Vector2(cr, 0.0), Color(1.0, 0.82, 0.85, 0.75), 2.0)
		_ground_layer.draw_line(tp + Vector2(0.0, -cr), tp + Vector2(0.0, cr), Color(1.0, 0.82, 0.85, 0.75), 2.0)
		_ground_layer.draw_arc(tp, tr * 0.48, 0.0, TAU, 24, Color(1.0, 0.52, 0.55, 0.55), 1.6)

func _draw() -> void:
	for s: Dictionary in _acid_shots:
		var p: Vector2 = s["pos"] as Vector2
		var vel: Vector2 = s["vel"] as Vector2
		var dir: Vector2 = vel.normalized() if vel.length_squared() > 1.0 else Vector2.RIGHT
		draw_line(p - dir * 24.0, p, Color(0.28, 0.96, 0.35, 0.55), 10.0)
		draw_circle(p - dir * 14.0, 5.5, Color(0.45, 1.0, 0.35, 0.62))
		draw_circle(p, 11.5, Color(0.18, 0.85, 0.30, 0.88))
		draw_circle(p, 6.2, Color("#d4ff7a"))
		draw_circle(p, 2.8, Color.WHITE)

func _cell_key(pos: Vector2) -> Vector2i:
	return Vector2i(int(floorf(pos.x / CELL_SIZE)), int(floorf(pos.y / CELL_SIZE)))

func _rebuild_grid() -> void:
	for bucket_var: Variant in _grid.values():
		var old_bucket: Array = bucket_var as Array
		old_bucket.clear()
		_grid_pool.append(old_bucket)
	_grid.clear()
	for z: ZombieUnit in active_zombies:
		if not is_instance_valid(z) or not z.active:
			continue
		var key: Vector2i = _cell_key(z.global_position)
		var bucket: Array
		if _grid.has(key):
			bucket = _grid[key] as Array
		else:
			bucket = _grid_pool.pop_back() if not _grid_pool.is_empty() else []
			_grid[key] = bucket
		bucket.append(z)

func _step_all_zombies(delta: float) -> void:
	for z: ZombieUnit in active_zombies:
		if not is_instance_valid(z) or not z.active:
			continue
		var sep: Vector2 = Vector2.ZERO
		var key: Vector2i = _cell_key(z.global_position)
		if _grid.has(key):
			var bucket: Array = _grid[key] as Array
			var checks: int = 0
			for other_var: Variant in bucket:
				var other: ZombieUnit = other_var as ZombieUnit
				if other == z or not is_instance_valid(other) or not other.active:
					continue
				var diff: Vector2 = z.global_position - other.global_position
				var d_sq: float = diff.length_squared()
				if d_sq > 0.01 and d_sq < 1024.0:
					var dist: float = sqrt(d_sq)
					var push_w: float = (32.0 - dist) / 32.0
					sep += (diff / dist) * (push_w * 72.0)
				checks += 1
				if checks >= 6:
					break
		z.step_ai(delta, sep, enemy_time_scale)

func _on_zombie_killed(unit: ZombieUnit, xp_val: int, was_elite: bool, was_boss: bool, was_burn: bool, was_frz: bool, was_crit: bool) -> void:
	var idx: int = active_zombies.find(unit)
	if idx >= 0:
		active_zombies[idx] = active_zombies[active_zombies.size() - 1]
		active_zombies.pop_back()
	var was_mid: bool = unit.is_mid_boss
	var tier: int = unit.boss_tier
	var m_kind: String = unit.monster_kind
	var was_primary_boss: bool = (unit == active_boss)
	if was_primary_boss:
		active_boss = null
		for z: ZombieUnit in active_zombies:
			if is_instance_valid(z) and z.active and z.is_boss:
				active_boss = z
				break
	_pool.append(unit)
	if vfx != null:
		vfx.spawn_blood_burst(unit.global_position, Vector2.RIGHT, 24 if was_boss else (14 if was_elite else 9), true)
		if was_boss or was_elite:
			if was_boss:
				vfx.add_trauma(0.65, true)
				vfx.trigger_haptic(45)
			vfx.trigger_hitstop(0.09 if was_boss else 0.065)

	if was_boss and secondary_boss != null:
		if unit == secondary_boss:
			secondary_boss = null
			if active_boss != null and is_instance_valid(active_boss) and active_boss.active:
				active_boss.trigger_vengeance_enrage()
				wave_changed.emit(wave_index, "双首领复仇过载：存活首领进入狂暴")
		elif was_primary_boss:
			if is_instance_valid(secondary_boss) and secondary_boss.active:
				active_boss = secondary_boss
				secondary_boss = null
				active_boss.trigger_vengeance_enrage()
				wave_changed.emit(wave_index, "双首领复仇过载：存活首领进入狂暴")
			else:
				secondary_boss = null
	if was_mid:
		if StageBiomeSystem.normalize_id(active_biome_id) == "zero_hive" and _boss_rush_stage < 3 and active_boss == null:
			_boss_rush_stage += 1
			if _boss_rush_stage < 3:
				call_deferred("spawn_mid_boss", 2)
			else:
				call_deferred("spawn_final_boss_now")
		mid_boss_defeated.emit(unit.global_position, tier)

	var triggers_victory: bool = was_boss and not was_mid and not is_endless
	zombie_died.emit(unit.global_position, xp_val, was_elite, triggers_victory, was_burn, was_frz, was_crit, m_kind, was_mid)

	# Endless mode: killing Final Boss starts next Hell Loop instead of ending!
	if was_boss and not was_mid and is_endless:
		var bonus: int = 25000 * endless_loop
		endless_loop += 1
		loop_elapsed_sec = 0.0
		wave_index = 1
		_boss1_triggered = false
		_boss2_triggered = false
		_final_boss_triggered = false
		_elite_timer = elite_interval
		_surround_timer = 150.0
		endless_loop_cleared.emit(endless_loop, bonus)

func find_nearest_pos(origin: Vector2, max_range: float) -> Vector2:
	var best: Vector2 = Vector2.INF
	var best_sq: float = max_range * max_range
	if max_range <= 520.0 and not _grid.is_empty():
		var query_r: float = max_range + 24.0
		var min_cx: int = int(floorf((origin.x - query_r) / CELL_SIZE))
		var max_cx: int = int(floorf((origin.x + query_r) / CELL_SIZE))
		var min_cy: int = int(floorf((origin.y - query_r) / CELL_SIZE))
		var max_cy: int = int(floorf((origin.y + query_r) / CELL_SIZE))
		for cx: int in range(min_cx, max_cx + 1):
			for cy: int in range(min_cy, max_cy + 1):
				var k: Vector2i = Vector2i(cx, cy)
				if not _grid.has(k):
					continue
				var bucket: Array = _grid[k] as Array
				for other_var: Variant in bucket:
					var z: ZombieUnit = other_var as ZombieUnit
					if not is_instance_valid(z) or not z.active:
						continue
					var d_sq: float = origin.distance_squared_to(z.global_position)
					if d_sq < best_sq:
						best_sq = d_sq
						best = z.global_position
		return best
	for z: ZombieUnit in active_zombies:
		if not is_instance_valid(z) or not z.active:
			continue
		var d_sq: float = origin.distance_squared_to(z.global_position)
		if d_sq < best_sq:
			best_sq = d_sq
			best = z.global_position
	return best

func find_nearest_units(origin: Vector2, max_range: float, max_count: int) -> Array[ZombieUnit]:
	var max_sq: float = max_range * max_range
	var cands: Array[Dictionary] = []
	if max_range <= 520.0 and not _grid.is_empty():
		var query_r: float = max_range + 24.0
		var min_cx: int = int(floorf((origin.x - query_r) / CELL_SIZE))
		var max_cx: int = int(floorf((origin.x + query_r) / CELL_SIZE))
		var min_cy: int = int(floorf((origin.y - query_r) / CELL_SIZE))
		var max_cy: int = int(floorf((origin.y + query_r) / CELL_SIZE))
		for cx: int in range(min_cx, max_cx + 1):
			for cy: int in range(min_cy, max_cy + 1):
				var k: Vector2i = Vector2i(cx, cy)
				if not _grid.has(k):
					continue
				var bucket: Array = _grid[k] as Array
				for other_var: Variant in bucket:
					var z: ZombieUnit = other_var as ZombieUnit
					if not is_instance_valid(z) or not z.active:
						continue
					var d_sq: float = origin.distance_squared_to(z.global_position)
					if d_sq <= max_sq:
						cands.append({"u": z, "d": d_sq})
	else:
		for z: ZombieUnit in active_zombies:
			if not is_instance_valid(z) or not z.active:
				continue
			var d_sq: float = origin.distance_squared_to(z.global_position)
			if d_sq <= max_sq:
				cands.append({"u": z, "d": d_sq})
	if cands.size() > 1:
		cands.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["d"]) < float(b["d"]))
	var hits: Array[ZombieUnit] = []
	var limit: int = mini(max_count, cands.size())
	for i: int in range(limit):
		hits.append(cands[i]["u"] as ZombieUnit)
	return hits

func hit_single_near(pos: Vector2, hit_radius: float, dmg: float, dir: Vector2, is_crit: bool, exclude: Array[ZombieUnit], tint: Color = Color.WHITE, apply_fire: bool = false) -> ZombieUnit:
	var cell: Vector2i = _cell_key(pos)
	for dx: int in range(-1, 2):
		for dy: int in range(-1, 2):
			var k: Vector2i = Vector2i(cell.x + dx, cell.y + dy)
			if not _grid.has(k):
				continue
			var bucket: Array = _grid[k] as Array
			for other_var: Variant in bucket:
				var z: ZombieUnit = other_var as ZombieUnit
				if not is_instance_valid(z) or not z.active or exclude.has(z):
					continue
				var rad: float = hit_radius + z.radius
				if pos.distance_squared_to(z.global_position) <= rad * rad:
					var eff_crit: bool = is_crit or (z.is_frozen() and randf() < 0.6)
					var eff_dmg: float = dmg * (1.45 if (eff_crit and not is_crit) else 1.0)
					if apply_fire:
						z.apply_burn(2.6)
					z.apply_hit(eff_dmg, dir * (240.0 if eff_crit else 155.0), eff_crit, tint)
					if player != null and player.lifesteal_ratio > 0.0:
						player.heal(eff_dmg * player.lifesteal_ratio)
					if vfx != null:
						vfx.spawn_blood_burst(z.global_position, dir, 6 if eff_crit else 4, false)
						vfx.spawn_damage_number(z.global_position, int(eff_dmg), eff_crit, tint)
						if eff_crit:
							vfx.spawn_hit_slash(z.global_position, dir, Color("#ffd43b"))
							vfx.trigger_hitstop(0.024)
							vfx.trigger_haptic(16)
							AudioHub.play("crit", -7.0, 0.08, 45)
						else:
							AudioHub.play("hit", -11.0, 0.12, 35)
					exclude.append(z)
					return z
	return null

func hit_area(center: Vector2, area_radius: float, dmg: float, push_strength: float, tint: Color, apply_fire: bool = false, apply_chill: bool = false, apply_freeze: bool = false, is_crit: bool = false) -> int:
	var count: int = 0
	var r_sq: float = area_radius * area_radius
	var targets: Array[ZombieUnit] = []
	if area_radius <= 420.0 and not _grid.is_empty():
		var query_r: float = area_radius + 48.0
		var min_cx: int = int(floorf((center.x - query_r) / CELL_SIZE))
		var max_cx: int = int(floorf((center.x + query_r) / CELL_SIZE))
		var min_cy: int = int(floorf((center.y - query_r) / CELL_SIZE))
		var max_cy: int = int(floorf((center.y + query_r) / CELL_SIZE))
		for cx: int in range(min_cx, max_cx + 1):
			for cy: int in range(min_cy, max_cy + 1):
				var k: Vector2i = Vector2i(cx, cy)
				if not _grid.has(k):
					continue
				var bucket: Array = _grid[k] as Array
				for other_var: Variant in bucket:
					var z: ZombieUnit = other_var as ZombieUnit
					if not is_instance_valid(z) or not z.active:
						continue
					if (z.global_position - center).length_squared() <= r_sq:
						targets.append(z)
	else:
		var snapshot: Array[ZombieUnit] = active_zombies.duplicate()
		for z: ZombieUnit in snapshot:
			if not is_instance_valid(z) or not z.active:
				continue
			if (z.global_position - center).length_squared() <= r_sq:
				targets.append(z)
	for z: ZombieUnit in targets:
		if not is_instance_valid(z) or not z.active:
			continue
		var diff: Vector2 = z.global_position - center
		var push: Vector2 = diff.normalized() * push_strength if diff.length_squared() > 1.0 else Vector2.RIGHT * push_strength
		if apply_fire:
			z.apply_burn(2.8)
		if apply_chill:
			z.apply_chill(2.4)
		if apply_freeze:
			z.apply_freeze(1.4)
		z.apply_hit(dmg, push, is_crit, tint)
		if vfx != null:
			vfx.spawn_damage_number(z.global_position, int(dmg), is_crit, tint)
		count += 1
	return count

func apply_affix_modifiers(mods: Dictionary) -> void:
	var d: Dictionary = get_diff_def(difficulty_id)
	affix_hp_mult = maxf(0.5, float(mods.get("hp_mult", 1.0)))
	affix_dmg_mult = maxf(0.5, float(mods.get("dmg_mult", 1.0)))
	affix_spd_mult = maxf(0.5, float(mods.get("spd_mult", 1.0)))
	affix_spawn_mult = maxf(0.5, float(mods.get("spawn_mult", 1.0)))
	affix_elite_mult = maxf(0.5, float(mods.get("elite_mult", 1.0)))
	affix_elite_cd_mult = clampf(float(mods.get("elite_cd_mult", 1.0)), 0.4, 2.0)
	affix_score_mult = maxf(0.5, float(mods.get("score_mult", 1.0)))
	base_hp_mult = float(d["hp"]) * affix_hp_mult
	base_dmg_mult = float(d["dmg"]) * affix_dmg_mult
	base_spd_mult = float(d["spd"]) * affix_spd_mult
	elite_interval = float(d["elite_cd"]) * affix_elite_cd_mult
	score_mult = float(d["score_mult"]) * affix_score_mult
