class_name PetSystem
extends Node2D

var player: SurvivorPlayer = null
var spawner: ZombieSpawner = null
var weapons: WeaponSystem = null
var pickups: PickupManager = null
var vfx: VfxManager = null

var active_pet_id: String = ""
var active_pet_def: Dictionary = {}
var _pet_tex: Texture2D = null
var _pet_pos: Vector2 = Vector2.ZERO
var _orbit_angle: float = 0.0
var _atk_cd: float = 0.8
var _shield_cd: float = 12.0
var _kill_counter: int = 0
var _facing_left: bool = false
var _atk_flash: float = 0.0

# 物理扑咬/突进状态 (猎犬/战熊/雷狼)
var _lunge_timer: float = 0.0
var _lunge_dur: float = 0.24
var _lunge_from: Vector2 = Vector2.ZERO
var _lunge_to: Vector2 = Vector2.ZERO

# 10种差异化独立弹道与特效池（无通用激光线条）
var _bullets: Array[Dictionary] = []       # 机械师：高能脉冲实弹 + 尾迹
var _slashes: Array[Dictionary] = []       # 生化：月牙撕裂爪痕弧
var _fireballs: Array[Dictionary] = []     # 爆破：抛物线熔岩火球
var _fire_pools: Array[Dictionary] = []    # 爆破：地面持续灼烧火海
var _pierce_shots: Array[Dictionary] = []  # 幽灵：超音速穿甲狙击弹丸
var _acid_globs: Array[Dictionary] = []    # 感染者：腐蚀酸液球
var _spores: Array[Dictionary] = []        # 感染者：活体自爆孢子虫
var _waves: Array[Dictionary] = []         # 铁蟹/龟盾：磁力波 / 震荡冲击波
var _coin_discs: Array[Dictionary] = []    # 招财猫：弹射旋转金币手里剑
var _breath_puffs: Array[Dictionary] = []  # 圣龙：扇形等离子龙息火焰

static func get_rarity_color(rarity: String) -> Color:
	match rarity:
		"white": return Color("#e2e8f0")
		"green": return Color("#2ef292")
		"blue": return Color("#38bdf8")
		"purple": return Color("#c084fc")
		"pink": return Color("#ff6eb4")
		"orange": return Color("#ff922b")
		"gold": return Color("#ffd43b")
		_: return Color("#e2e8f0")

static func get_rarity_name(rarity: String) -> String:
	match rarity:
		"white": return "普通"
		"green": return "精良"
		"blue": return "稀有"
		"purple": return "史诗"
		"pink": return "秘宝"
		"orange": return "传说"
		"gold": return "神话"
		_: return "普通"

static var _cached_pet_defs: Array[Dictionary] = []

static func get_pet_defs() -> Array[Dictionary]:
	if not _cached_pet_defs.is_empty():
		return _cached_pet_defs
	_cached_pet_defs = [
		# ============ 战术机械师 专宠（蓝/粉/金三阶 · 独立物种） ============
		{
			"id": "pet_mech_blue", "name": "微型侦察蜂", "category": "class", "class_id": "mech",
			"class_name": "战术机械师", "rarity": "blue", "cost": 1800, "ability": "drone", "tier": 1,
			"sprite": "res://assets/sprites/pet_mech_blue.png",
			"starter_weapon": "missile", "cd_bonus": 0.05, "dmg_mult": 0.05,
			"desc": "开局附带【微型导弹Lv.1】· 冷却-5% 伤害+5%\n高频点射动能脉冲弹协助补刀"
		},
		{
			"id": "pet_mech_pink", "name": "脉冲四翼无人机", "category": "class", "class_id": "mech",
			"class_name": "战术机械师", "rarity": "pink", "cost": 5500, "ability": "drone", "tier": 2,
			"sprite": "res://assets/sprites/pet_drone.png",
			"starter_weapon": "missile", "cd_bonus": 0.10, "dmg_mult": 0.14,
			"desc": "开局附带【微型导弹Lv.1】· 冷却-10% 伤害+14%\n双联高能等离子脉冲弹齐射压制"
		},
		{
			"id": "pet_mech_gold", "name": "天基浮游炮台·Ω", "category": "class", "class_id": "mech",
			"class_name": "战术机械师", "rarity": "gold", "cost": 13500, "ability": "drone", "tier": 3,
			"sprite": "res://assets/sprites/pet_mech_gold.png",
			"starter_weapon": "missile", "starter_weapon_2": "arc", "cd_bonus": 0.16, "dmg_mult": 0.24,
			"desc": "开局附带【导弹Lv.1+电弧Lv.1】· 冷却-16% 伤害+24%\n三联装重型暴击能量弹幕清场"
		},

		# ============ 生化战士 专宠（蓝/粉/金三阶 · 独立物种） ============
		{
			"id": "pet_bio_blue", "name": "废土机械鼠", "category": "class", "class_id": "bio",
			"class_name": "生化战士", "rarity": "blue", "cost": 1800, "ability": "hound", "tier": 1,
			"sprite": "res://assets/sprites/pet_bio_blue.png",
			"starter_weapon": "saw", "hp_mult": 0.14, "dmg_mult": 0.05,
			"desc": "开局附带【高频圆锯Lv.1】· 生命+14% 伤害+5%\n飞扑撕咬近身敌人并微幅吸血"
		},
		{
			"id": "pet_bio_pink", "name": "赤刃机械猎犬", "category": "class", "class_id": "bio",
			"class_name": "生化战士", "rarity": "pink", "cost": 5500, "ability": "hound", "tier": 2,
			"sprite": "res://assets/sprites/pet_hound.png",
			"starter_weapon": "saw", "hp_mult": 0.26, "dr_bonus": 0.06, "dmg_mult": 0.12,
			"desc": "开局附带【高频圆锯Lv.1】· 生命+26% 减伤+6% 伤害+12%\n突进挥斩赤刃爪弧，流血重创并回血"
		},
		{
			"id": "pet_bio_gold", "name": "狂暴锯齿战熊", "category": "class", "class_id": "bio",
			"class_name": "生化战士", "rarity": "gold", "cost": 13500, "ability": "hound", "tier": 3,
			"sprite": "res://assets/sprites/pet_bio_gold.png",
			"starter_weapon": "saw", "starter_weapon_2": "blade", "hp_mult": 0.40, "dr_bonus": 0.10, "dmg_mult": 0.22,
			"desc": "开局附带【圆锯Lv.1+血刃Lv.1】· 生命+40% 减伤+10% 伤害+22%\n猛扑震地横扫双巨爪，撕裂怪群强力吸血"
		},

		# ============ 爆破专家 专宠（蓝/粉/金三阶 · 独立物种） ============
		{
			"id": "pet_demo_blue", "name": "自走爆弹蜘蛛", "category": "class", "class_id": "demo",
			"class_name": "爆破专家", "rarity": "blue", "cost": 1800, "ability": "salamander", "tier": 1,
			"sprite": "res://assets/sprites/pet_demo_blue.png",
			"starter_weapon": "molotov", "dmg_mult": 0.08, "hp_mult": 0.08,
			"desc": "开局附带【燃烧瓶Lv.1】· 伤害+8% 生命+8%\n抛射爆裂榴弹在地面留下小型火海"
		},
		{
			"id": "pet_demo_pink", "name": "硫磺熔岩火蜥", "category": "class", "class_id": "demo",
			"class_name": "爆破专家", "rarity": "pink", "cost": 5500, "ability": "salamander", "tier": 2,
			"sprite": "res://assets/sprites/pet_salamander.png",
			"starter_weapon": "molotov", "dmg_mult": 0.18, "cd_bonus": 0.08,
			"desc": "开局附带【燃烧瓶Lv.1】· 伤害+18% 冷却-8%\n抛射高爆熔岩弹并持续灼烧地面怪群"
		},
		{
			"id": "pet_demo_gold", "name": "重装炼狱火龟", "category": "class", "class_id": "demo",
			"class_name": "爆破专家", "rarity": "gold", "cost": 13500, "ability": "salamander", "tier": 3,
			"sprite": "res://assets/sprites/pet_demo_gold.png",
			"starter_weapon": "molotov", "starter_weapon_2": "missile", "dmg_mult": 0.30, "cd_bonus": 0.12,
			"desc": "开局附带【燃烧瓶Lv.1+导弹Lv.1】· 伤害+30% 冷却-12%\n双联迫击炮抛射重型温压火球轰炸大片熔岩海"
		},

		# ============ 幽灵枪手 专宠（蓝/粉/金三阶 · 独立物种） ============
		{
			"id": "pet_phantom_blue", "name": "光学追踪飞蛾", "category": "class", "class_id": "phantom",
			"class_name": "幽灵枪手", "rarity": "blue", "cost": 1800, "ability": "owl", "tier": 1,
			"sprite": "res://assets/sprites/pet_phantom_blue.png",
			"starter_weapon": "frost", "crit_bonus": 0.06, "spd_mult": 0.06,
			"desc": "开局附带【霜冻新星Lv.1】· 暴击+6% 移速+6%\n发射高速穿甲刺针穿透直线敌人"
		},
		{
			"id": "pet_phantom_pink", "name": "相位狙击夜枭", "category": "class", "class_id": "phantom",
			"class_name": "幽灵枪手", "rarity": "pink", "cost": 5500, "ability": "owl", "tier": 2,
			"sprite": "res://assets/sprites/pet_owl.png",
			"starter_weapon": "frost", "crit_bonus": 0.12, "crit_dmg": 0.20, "spd_mult": 0.10,
			"desc": "开局附带【霜冻新星Lv.1】· 暴击+12% 暴伤+20% 移速+10%\n发射超音速电磁穿甲弹贯穿多名目标并流血"
		},
		{
			"id": "pet_phantom_gold", "name": "虚空幽影猎鹰", "category": "class", "class_id": "phantom",
			"class_name": "幽灵枪手", "rarity": "gold", "cost": 13500, "ability": "owl", "tier": 3,
			"sprite": "res://assets/sprites/pet_phantom_gold.png",
			"starter_weapon": "frost", "starter_weapon_2": "rifle", "crit_bonus": 0.18, "crit_dmg": 0.35, "spd_mult": 0.14,
			"desc": "开局附带【霜冻Lv.1+步枪Lv.1】· 暴击+18% 暴伤+35% 移速+14%\n双发虚空穿甲狙击弹丸暴击处决贯穿全屏"
		},

		# ============ 零号感染者 专宠（蓝/粉/金三阶 · 独立物种） ============
		{
			"id": "pet_infected_blue", "name": "腐化寄生虫", "category": "class", "class_id": "infected",
			"class_name": "零号感染者", "rarity": "blue", "cost": 1800, "ability": "broodling", "tier": 1,
			"sprite": "res://assets/sprites/pet_infected_blue.png",
			"starter_weapon": "acid_spit", "dmg_mult": 0.08, "hp_mult": 0.10,
			"desc": "开局附带【酸液腐囊Lv.1】· 伤害+8% 生命+10%\n喷吐腐蚀酸液球，每38杀孵化自爆孢子虫"
		},
		{
			"id": "pet_infected_pink", "name": "镰刀螳螂兽", "category": "class", "class_id": "infected",
			"class_name": "零号感染者", "rarity": "pink", "cost": 5500, "ability": "broodling", "tier": 2,
			"sprite": "res://assets/sprites/pet_infected_pink.png",
			"starter_weapon": "bone_spike", "dmg_mult": 0.18, "hp_mult": 0.20,
			"desc": "开局附带【骨刺齐射Lv.1】· 伤害+18% 生命+20%\n齐射双股剧毒酸液，每26杀孵化高速自爆孢子虫"
		},
		{
			"id": "pet_infected_gold", "name": "深渊血源母巢", "category": "class", "class_id": "infected",
			"class_name": "零号感染者", "rarity": "gold", "cost": 13500, "ability": "broodling", "tier": 3,
			"sprite": "res://assets/sprites/pet_broodling.png",
			"starter_weapon": "blood_leech", "starter_weapon_2": "acid_spit", "dmg_mult": 0.28, "hp_mult": 0.30,
			"desc": "开局附带【寄生血蛭Lv.1+酸液腐囊Lv.1】· 伤害+28% 生命+30%\n喷射高爆腐蚀毒囊，每18杀孵化巨型自爆孢子虫清场"
		},

		# ============ 通用强宠（绿/蓝/粉/橙/金五阶） ============
		{
			"id": "pet_crab", "name": "拾荒铁蟹", "category": "general", "class_id": "",
			"class_name": "全职业通用", "rarity": "green", "cost": 900, "ability": "crab", "tier": 1,
			"sprite": "res://assets/sprites/pet_crab.png",
			"hp_mult": 0.12, "spd_mult": 0.06, "pickup_mult": 0.35,
			"desc": "生命+12% · 移速+6% · 拾取范围+35%\n释放青色磁力脉冲波自动吸附经验晶核"
		},
		{
			"id": "pet_turtle", "name": "重装龟盾", "category": "general", "class_id": "",
			"class_name": "全职业通用", "rarity": "blue", "cost": 1800, "ability": "turtle", "tier": 1,
			"sprite": "res://assets/sprites/pet_turtle.png",
			"hp_mult": 0.28, "dr_bonus": 0.10,
			"desc": "生命+28% · 减伤+10%\n每18秒生成能量护盾并释放震荡波击退近身怪"
		},
		{
			"id": "pet_cat", "name": "黄金招财猫", "category": "general", "class_id": "",
			"class_name": "全职业通用", "rarity": "pink", "cost": 5000, "ability": "cat", "tier": 2,
			"sprite": "res://assets/sprites/pet_cat.png",
			"dmg_mult": 0.15, "crit_dmg": 0.20, "coin_mult": 0.30,
			"desc": "伤害+15% · 暴伤+20% · 废土币产出+30%\n投掷可弹射一次的高暴击旋转金币手里剑"
		},
		{
			"id": "pet_wolf", "name": "核能雷狼", "category": "general", "class_id": "",
			"class_name": "全职业通用", "rarity": "orange", "cost": 8800, "ability": "wolf", "tier": 2,
			"sprite": "res://assets/sprites/pet_wolf.png",
			"dmg_mult": 0.24, "crit_bonus": 0.12, "spd_mult": 0.12,
			"desc": "伤害+24% · 暴击+12% · 移速+12%\n雷光突进撕咬并触发3段连锁闪电减速怪群"
		},
		{
			"id": "pet_dragon", "name": "天穹圣龙", "category": "general", "class_id": "",
			"class_name": "全职业通用", "rarity": "gold", "cost": 14500, "ability": "dragon", "tier": 3,
			"sprite": "res://assets/sprites/pet_dragon.png",
			"dmg_mult": 0.35, "hp_mult": 0.40, "cd_bonus": 0.14, "spd_mult": 0.12,
			"desc": "伤害+35% · 生命+40% · 冷却-14% · 移速+12%\n终极通用金宠，喷吐大范围扇形等离子龙焰横扫战场"
		}
	]
	return _cached_pet_defs

static func get_pet_def(pid: String) -> Dictionary:
	for d: Dictionary in get_pet_defs():
		if str(d["id"]) == pid:
			return d
	return {}

func _ready() -> void:
	z_index = 18

func setup_pet(pid: String) -> void:
	_pet_tex = null
	active_pet_id = pid
	active_pet_def = get_pet_def(pid)
	_bullets.clear()
	_slashes.clear()
	_fireballs.clear()
	_fire_pools.clear()
	_pierce_shots.clear()
	_acid_globs.clear()
	_spores.clear()
	_waves.clear()
	_coin_discs.clear()
	_breath_puffs.clear()
	_lunge_timer = 0.0
	_kill_counter = 0
	_atk_cd = 0.6
	_shield_cd = 10.0
	if active_pet_def.is_empty():
		_pet_tex = null
		queue_redraw()
		return
	var sp_path: String = str(active_pet_def.get("sprite", ""))
	if sp_path != "" and ResourceLoader.exists(sp_path):
		_pet_tex = load(sp_path) as Texture2D
	if player != null:
		_pet_pos = player.global_position + Vector2(56.0, -18.0)
	queue_redraw()

func apply_pet_bonuses_to_run() -> void:
	if active_pet_def.is_empty() or player == null:
		return
	var hp_m: float = float(active_pet_def.get("hp_mult", 0.0))
	if hp_m > 0.0:
		player.max_hp = roundf(player.max_hp * (1.0 + hp_m))
		player.hp = player.max_hp
	var dmg_m: float = float(active_pet_def.get("dmg_mult", 0.0))
	if dmg_m > 0.0:
		player.damage_mult += dmg_m
	var spd_m: float = float(active_pet_def.get("spd_mult", 0.0))
	if spd_m > 0.0:
		player.move_speed = minf(420.0, player.move_speed * (1.0 + spd_m))
	var cr_b: float = float(active_pet_def.get("crit_bonus", 0.0))
	if cr_b > 0.0:
		player.base_crit_bonus += cr_b
	var dr_b: float = float(active_pet_def.get("dr_bonus", 0.0))
	if dr_b > 0.0:
		player.damage_reduction = minf(0.60, player.damage_reduction + dr_b)
	var cd_b: float = float(active_pet_def.get("cd_bonus", 0.0))
	if cd_b > 0.0:
		player.class_cd_mult = maxf(0.55, player.class_cd_mult - cd_b)
	player.stats_changed.emit()

func apply_pet_class_weapons(selected_class_id: String) -> void:
	if active_pet_def.is_empty() or weapons == null:
		return
	if str(active_pet_def.get("category", "")) != "class":
		return
	if str(active_pet_def.get("class_id", "")) != selected_class_id:
		return
	for wk: String in ["starter_weapon", "starter_weapon_2"]:
		var sw: String = str(active_pet_def.get(wk, ""))
		if sw != "" and weapons.get_weapon_lv(sw) == 0:
			if weapons.mutant_mode:
				weapons.upgrade_mutant_skill("m_weapon", sw)
			else:
				weapons.upgrade_weapon(sw)

func on_enemy_killed(pos: Vector2) -> void:
	if str(active_pet_def.get("ability", "")) != "broodling" or spawner == null:
		return
	var tier: int = int(active_pet_def.get("tier", 1))
	var req_kills: int = 18 if tier >= 3 else (26 if tier == 2 else 38)
	_kill_counter += 1
	if _kill_counter >= req_kills:
		_kill_counter = 0
		if _spores.size() < 6:
			_spores.append({
				"pos": pos, "life": 6.5, "speed": 275.0 + float(tier) * 18.0,
				"dmg": 78.0 + float(tier) * 32.0, "phase": randf() * TAU, "tier": tier
			})

func _process(delta: float) -> void:
	if active_pet_def.is_empty() or player == null or not player.alive:
		return
	_orbit_angle += delta * 2.15
	var prev_x: float = _pet_pos.x
	if _lunge_timer > 0.0:
		_lunge_timer = maxf(0.0, _lunge_timer - delta)
		var t: float = 1.0 - (_lunge_timer / maxf(0.01, _lunge_dur))
		var arc_t: float = sin(t * PI)
		_pet_pos = _lunge_from.lerp(_lunge_to, arc_t)
	else:
		var target_pos: Vector2 = player.global_position + Vector2.from_angle(_orbit_angle) * 68.0 + Vector2(0.0, -14.0)
		_pet_pos = _pet_pos.lerp(target_pos, 1.0 - exp(-9.0 * delta))
	if absf(_pet_pos.x - prev_x) > 0.4:
		_facing_left = (_pet_pos.x < prev_x)
	if _atk_flash > 0.0:
		_atk_flash = maxf(0.0, _atk_flash - delta * 4.0)

	var dmg_m: float = weapons.get_effective_damage_mult() if weapons != null else player.damage_mult
	_step_pet_ability(delta, dmg_m)
	_step_projectiles(delta, dmg_m)
	queue_redraw()

func _trigger_lunge(target_pos: Vector2, dur: float = 0.24) -> void:
	_lunge_from = _pet_pos
	_lunge_to = target_pos
	_lunge_dur = dur
	_lunge_timer = dur

func _step_pet_ability(delta: float, dmg_m: float) -> void:
	var ab: String = str(active_pet_def.get("ability", ""))
	var tier: int = int(active_pet_def.get("tier", 1))
	if ab == "turtle":
		_shield_cd -= delta
		if _shield_cd <= 0.0:
			_shield_cd = 18.0
			player.blood_shield = minf(player.max_hp * 0.65, player.blood_shield + player.max_hp * 0.24)
			player.stats_changed.emit()
			_waves.append({"pos": player.global_position, "r": 24.0, "max_r": 210.0, "life": 0.34, "max_life": 0.34, "col": Color("#38bdf8")})
			if spawner != null:
				spawner.hit_area(player.global_position, 200.0, 42.0 * dmg_m, 260.0, Color("#38bdf8"), false, true, false, false)
			if vfx != null:
				vfx.spawn_sparks(_pet_pos, Color("#38bdf8"), 10)
			_atk_flash = 1.0
		return

	if ab == "crab":
		_atk_cd -= delta
		if _atk_cd <= 0.0 and pickups != null:
			_atk_cd = 1.75
			pickups.pull_nearby_xp(_pet_pos, 290.0)
			_waves.append({"pos": _pet_pos, "r": 18.0, "max_r": 240.0, "life": 0.38, "max_life": 0.38, "col": Color("#2ef292")})
			_atk_flash = 0.8
		return

	if spawner == null:
		return
	_atk_cd -= delta
	if _atk_cd > 0.0:
		return

	match ab:
		"drone":
			var cnt: int = 3 if tier >= 3 else (2 if tier == 2 else 1)
			var tgts: Array[ZombieUnit] = spawner.find_nearest_units(_pet_pos, 460.0, cnt)
			if not tgts.is_empty():
				_atk_cd = 0.44 if tier >= 3 else (0.56 if tier == 2 else 0.70)
				var d_dmg: float = (22.0 + float(tier) * 11.0) * dmg_m
				var b_col: Color = Color("#ffd43b") if tier >= 3 else (Color("#ff6eb4") if tier == 2 else Color("#29e3ff"))
				for z: ZombieUnit in tgts:
					if not is_instance_valid(z) or not z.active:
						continue
					var dir: Vector2 = (z.global_position - _pet_pos).normalized()
					_bullets.append({
						"pos": _pet_pos, "prev": _pet_pos, "vel": dir * (740.0 + float(tier) * 60.0),
						"life": 0.72, "dmg": d_dmg, "crit": tier >= 3, "col": b_col, "rad": 4.2 + float(tier) * 0.8
					})
				if vfx != null:
					vfx.spawn_sparks(_pet_pos, b_col, 4)
					if tier >= 3 and not tgts.is_empty() and is_instance_valid(tgts[0]) and tgts[0].active:
						vfx.spawn_sky_strike(tgts[0].global_position, Color("#70f0ff"), 68.0)
						vfx.spawn_energy_trail(_pet_pos, tgts[0].global_position - _pet_pos, Color("#ffd43b"), 6.0, 0.22)
				_atk_flash = 1.0
			else:
				_atk_cd = 0.15
		"hound":
			var cnt: int = 2 if tier >= 3 else 1
			var tgts: Array[ZombieUnit] = spawner.find_nearest_units(_pet_pos, 260.0, cnt)
			if not tgts.is_empty():
				_atk_cd = 0.85 if tier >= 3 else (1.05 if tier == 2 else 1.28)
				var h_dmg: float = (34.0 + float(tier) * 19.0) * dmg_m
				var main_t: ZombieUnit = tgts[0]
				if is_instance_valid(main_t) and main_t.active:
					_trigger_lunge(main_t.global_position, 0.22)
				for z: ZombieUnit in tgts:
					if not is_instance_valid(z) or not z.active:
						continue
					var s_dir: Vector2 = (z.global_position - _pet_pos).normalized()
					z.apply_hit(h_dmg, s_dir * 125.0, tier >= 2, Color("#ff3b5c"))
					z.apply_bleed(3.2)
					player.heal(1.2 + float(tier) * 0.6)
					_slashes.append({
						"pos": z.global_position, "ang": s_dir.angle(),
						"rad": 30.0 + float(tier) * 8.0, "life": 0.22, "max_life": 0.22,
						"col": Color("#ffd43b") if tier >= 3 else Color("#ff3b5c"), "dbl": tier >= 3
					})
					if vfx != null:
						vfx.spawn_blood_burst(z.global_position, s_dir, 5, false)
						if tier >= 3:
							vfx.spawn_crescent_afterimage(_pet_pos, s_dir.angle(), 108.0, Color("#ff3b5c"))
							vfx.spawn_ground_rune(z.global_position, 64.0, Color("#ff3b5c"), 0.65)
				_atk_flash = 1.0
			else:
				_atk_cd = 0.15
		"salamander":
			var cnt: int = 2 if tier >= 3 else 1
			var tgts: Array[ZombieUnit] = spawner.find_nearest_units(_pet_pos, 410.0, cnt)
			if not tgts.is_empty():
				_atk_cd = 1.45 if tier >= 3 else (1.75 if tier == 2 else 2.10)
				var f_dmg: float = (38.0 + float(tier) * 20.0) * dmg_m
				for z: ZombieUnit in tgts:
					if not is_instance_valid(z) or not z.active:
						continue
					var travel_t: float = clampf(_pet_pos.distance_to(z.global_position) / 380.0, 0.28, 0.68)
					_fireballs.append({
						"start": _pet_pos, "target": z.global_position, "pos": _pet_pos,
						"t": 0.0, "dur": travel_t, "dmg": f_dmg,
						"rad": 78.0 + float(tier) * 14.0, "tier": tier
					})
				_atk_flash = 1.0
			else:
				_atk_cd = 0.15
		"owl":
			var cnt: int = 2 if tier >= 3 else 1
			var tgts: Array[ZombieUnit] = spawner.find_nearest_units(_pet_pos, 560.0, cnt)
			if not tgts.is_empty():
				_atk_cd = 1.50 if tier >= 3 else (1.80 if tier == 2 else 2.15)
				var o_dmg: float = (54.0 + float(tier) * 26.0) * dmg_m
				var p_col: Color = Color("#ffd43b") if tier >= 3 else (Color("#ff6eb4") if tier == 2 else Color("#38bdf8"))
				for z: ZombieUnit in tgts:
					if not is_instance_valid(z) or not z.active:
						continue
					var dir: Vector2 = (z.global_position - _pet_pos).normalized()
					_pierce_shots.append({
						"pos": _pet_pos, "prev": _pet_pos, "vel": dir * 1250.0,
						"life": 0.52, "dmg": o_dmg, "hit_ids": [], "col": p_col, "tier": tier
					})
				if vfx != null:
					vfx.spawn_sparks(_pet_pos, p_col, 6)
					if tier >= 3 and not tgts.is_empty() and is_instance_valid(tgts[0]) and tgts[0].active:
						var pdir: Vector2 = (tgts[0].global_position - _pet_pos).normalized()
						vfx.spawn_energy_trail(_pet_pos, pdir * 900.0, Color("#ffd43b"), 7.0, 0.26)
						vfx.spawn_crescent_afterimage(tgts[0].global_position, pdir.angle(), 72.0, Color("#ffd43b"))
				_atk_flash = 1.0
			else:
				_atk_cd = 0.15
		"broodling":
			var cnt: int = 2 if tier >= 2 else 1
			var tgts: Array[ZombieUnit] = spawner.find_nearest_units(_pet_pos, 390.0, cnt)
			if not tgts.is_empty():
				_atk_cd = 1.10 if tier >= 3 else (1.30 if tier == 2 else 1.55)
				var b_dmg: float = (30.0 + float(tier) * 16.0) * dmg_m
				for z: ZombieUnit in tgts:
					if not is_instance_valid(z) or not z.active:
						continue
					var dir: Vector2 = (z.global_position - _pet_pos).normalized()
					_acid_globs.append({
						"pos": _pet_pos, "vel": dir * 480.0, "life": 0.85,
						"dmg": b_dmg, "rad": 52.0 + float(tier) * 10.0, "tier": tier
					})
				if tier >= 3 and vfx != null and not tgts.is_empty() and is_instance_valid(tgts[0]) and tgts[0].active:
					vfx.spawn_ground_rune(tgts[0].global_position, 78.0, Color("#ff1e56"), 0.85)
					vfx.spawn_crescent_afterimage(_pet_pos, (tgts[0].global_position - _pet_pos).angle(), 86.0, Color("#ff1e56"))
				_atk_flash = 1.0
			else:
				_atk_cd = 0.15
		"cat":
			var tgts: Array[ZombieUnit] = spawner.find_nearest_units(_pet_pos, 410.0, 2)
			if not tgts.is_empty():
				_atk_cd = 1.05
				for z: ZombieUnit in tgts:
					if not is_instance_valid(z) or not z.active:
						continue
					var dir: Vector2 = (z.global_position - _pet_pos).normalized()
					_coin_discs.append({
						"pos": _pet_pos, "vel": dir * 600.0, "life": 0.95,
						"dmg": 40.0 * dmg_m, "bounces": 1, "rot": 0.0, "hit_ids": []
					})
				_atk_flash = 1.0
			else:
				_atk_cd = 0.15
		"wolf":
			var tgts: Array[ZombieUnit] = spawner.find_nearest_units(_pet_pos, 340.0, 3)
			if not tgts.is_empty():
				_atk_cd = 2.4
				var first_pos: Vector2 = _pet_pos
				if is_instance_valid(tgts[0]) and tgts[0].active:
					first_pos = tgts[0].global_position
					_trigger_lunge(first_pos, 0.25)
				var pts: PackedVector2Array = PackedVector2Array([_pet_pos])
				for z: ZombieUnit in tgts:
					if not is_instance_valid(z) or not z.active:
						continue
					var prev_p: Vector2 = pts[pts.size() - 1]
					var mid_p: Vector2 = prev_p.lerp(z.global_position, 0.5) + Vector2(randf_range(-20.0, 20.0), randf_range(-20.0, 20.0))
					pts.append(mid_p)
					pts.append(z.global_position)
					z.apply_hit(64.0 * dmg_m, (z.global_position - _pet_pos).normalized() * 140.0, true, Color("#38bdf8"))
					z.apply_chill(2.5)
				if vfx != null:
					vfx.spawn_lightning_arc(pts, true)
					vfx.spawn_sky_strike(first_pos, Color("#38bdf8"), 72.0)
					vfx.spawn_energy_trail(_pet_pos, first_pos - _pet_pos, Color("#38bdf8"), 8.0, 0.28)
					vfx.spawn_sparks(first_pos, Color("#38bdf8"), 12)
					vfx.spawn_flash_light(_pet_pos, Color("#38bdf8"), 2.0, 2.4, 0.20)
				_atk_flash = 1.0
			else:
				_atk_cd = 0.15
		"dragon":
			var tgts: Array[ZombieUnit] = spawner.find_nearest_units(_pet_pos, 420.0, 1)
			if not tgts.is_empty() and is_instance_valid(tgts[0]) and tgts[0].active:
				_atk_cd = 2.1
				var base_ang: float = (tgts[0].global_position - _pet_pos).angle()
				for i: int in range(9):
					var ang: float = base_ang + randf_range(-0.42, 0.42)
					var spd: float = randf_range(340.0, 520.0)
					_breath_puffs.append({
						"pos": _pet_pos, "vel": Vector2.from_angle(ang) * spd,
						"life": 0.48, "max_life": 0.48, "dmg": 46.0 * dmg_m,
						"hit_ids": [], "rad": 26.0
					})
				if spawner != null:
					var beam_mid: Vector2 = _pet_pos + Vector2.from_angle(base_ang) * 180.0
					spawner.hit_area(beam_mid, 110.0, 72.0 * dmg_m, 140.0, Color("#ffd43b"), true, false, false, false)
				if vfx != null:
					vfx.spawn_dragon_beam(_pet_pos, base_ang, 360.0, Color("#ffd43b"))
					vfx.spawn_ground_rune(tgts[0].global_position, 96.0, Color("#ff922b"), 0.90)
					vfx.spawn_flash_light(_pet_pos, Color("#ffd43b"), 2.5, 2.8, 0.24)
				_atk_flash = 1.0
			else:
				_atk_cd = 0.15

func _step_projectiles(delta: float, dmg_m: float) -> void:
	# 1. 机械脉冲实弹
	var bi: int = _bullets.size() - 1
	while bi >= 0:
		var b: Dictionary = _bullets[bi]
		b["life"] = float(b["life"]) - delta
		b["prev"] = b["pos"]
		var p: Vector2 = (b["pos"] as Vector2) + (b["vel"] as Vector2) * delta
		b["pos"] = p
		var hit_done: bool = false
		if spawner != null:
			var near: Array[ZombieUnit] = spawner.find_nearest_units(p, 26.0, 1)
			if not near.is_empty():
				var z: ZombieUnit = near[0]
				if is_instance_valid(z) and z.active:
					z.apply_hit(float(b["dmg"]), (b["vel"] as Vector2).normalized() * 65.0, bool(b["crit"]), b["col"] as Color)
					if vfx != null:
						vfx.spawn_sparks(p, b["col"] as Color, 5)
					hit_done = true
		if hit_done or float(b["life"]) <= 0.0:
			_bullets.remove_at(bi)
		bi -= 1

	# 2. 生化月牙爪痕
	var sli: int = _slashes.size() - 1
	while sli >= 0:
		_slashes[sli]["life"] = float(_slashes[sli]["life"]) - delta
		if float(_slashes[sli]["life"]) <= 0.0:
			_slashes.remove_at(sli)
		sli -= 1

	# 3. 爆破抛物线火球 -> 落地爆炸并生成火海
	var fi: int = _fireballs.size() - 1
	while fi >= 0:
		var fb: Dictionary = _fireballs[fi]
		var t: float = float(fb["t"]) + delta
		fb["t"] = t
		var dur: float = float(fb["dur"])
		var u: float = clampf(t / maxf(0.01, dur), 0.0, 1.0)
		var ground_p: Vector2 = (fb["start"] as Vector2).lerp(fb["target"] as Vector2, u)
		fb["pos"] = ground_p
		if u >= 1.0:
			var rad: float = float(fb["rad"])
			if spawner != null:
				spawner.hit_area(ground_p, rad, float(fb["dmg"]), 130.0, Color("#ff7b24"), true, false, false, false)
			if vfx != null:
				vfx.spawn_explosion(ground_p, rad * 0.85)
				if int(fb.get("tier", 1)) >= 3:
					vfx.spawn_ground_rune(ground_p, rad * 0.95, Color("#ff7f2a"), 0.95)
					vfx.spawn_sky_strike(ground_p, Color("#ff922b"), 74.0)
			if _fire_pools.size() >= 10:
				_fire_pools.remove_at(0)
			_fire_pools.append({
				"pos": ground_p, "rad": rad * 0.65, "life": 2.4, "max_life": 2.4,
				"tick": 0.4, "dmg": float(fb["dmg"]) * 0.28
			})
			_fireballs.remove_at(fi)
		fi -= 1

	# 4. 地面灼烧火海
	var fpi: int = _fire_pools.size() - 1
	while fpi >= 0:
		var fp: Dictionary = _fire_pools[fpi]
		fp["life"] = float(fp["life"]) - delta
		fp["tick"] = float(fp["tick"]) - delta
		if float(fp["tick"]) <= 0.0:
			fp["tick"] = 0.45
			if spawner != null:
				spawner.hit_area(fp["pos"] as Vector2, float(fp["rad"]), float(fp["dmg"]), 0.0, Color("#ff922b"), true, false, false, false)
		if float(fp["life"]) <= 0.0:
			_fire_pools.remove_at(fpi)
		fpi -= 1

	# 5. 幽灵超音速穿甲弹丸
	var pi: int = _pierce_shots.size() - 1
	while pi >= 0:
		var ps: Dictionary = _pierce_shots[pi]
		ps["life"] = float(ps["life"]) - delta
		ps["prev"] = ps["pos"]
		var p: Vector2 = (ps["pos"] as Vector2) + (ps["vel"] as Vector2) * delta
		ps["pos"] = p
		if spawner != null:
			var hit_ids: Array = ps["hit_ids"] as Array
			var near: Array[ZombieUnit] = spawner.find_nearest_units(p, 34.0, 4)
			for z: ZombieUnit in near:
				if not is_instance_valid(z) or not z.active:
					continue
				var zid: int = z.get_instance_id()
				if not hit_ids.has(zid):
					hit_ids.append(zid)
					z.apply_hit(float(ps["dmg"]), (ps["vel"] as Vector2).normalized() * 80.0, true, ps["col"] as Color)
					z.apply_bleed(4.0)
					if vfx != null:
						vfx.spawn_sparks(z.global_position, ps["col"] as Color, 6)
		if float(ps["life"]) <= 0.0:
			_pierce_shots.remove_at(pi)
		pi -= 1

	# 6. 感染者酸液球
	var ai: int = _acid_globs.size() - 1
	while ai >= 0:
		var ag: Dictionary = _acid_globs[ai]
		ag["life"] = float(ag["life"]) - delta
		var p: Vector2 = (ag["pos"] as Vector2) + (ag["vel"] as Vector2) * delta
		ag["pos"] = p
		var splash: bool = float(ag["life"]) <= 0.0
		if spawner != null:
			var near: Array[ZombieUnit] = spawner.find_nearest_units(p, 28.0, 1)
			if not near.is_empty():
				splash = true
		if splash:
			if spawner != null:
				spawner.hit_area(p, float(ag["rad"]), float(ag["dmg"]), 40.0, Color("#2ef292"), false, true, false, false)
			if vfx != null:
				vfx.spawn_sparks(p, Color("#2ef292"), 8)
			_acid_globs.remove_at(ai)
		ai -= 1

	# 7. 活体自爆孢子虫
	var si: int = _spores.size() - 1
	while si >= 0:
		var sp: Dictionary = _spores[si]
		sp["life"] = float(sp["life"]) - delta
		sp["phase"] = float(sp["phase"]) + delta * 14.0
		var p: Vector2 = sp["pos"] as Vector2
		var explode: bool = float(sp["life"]) <= 0.0
		if spawner != null:
			var near: Array[ZombieUnit] = spawner.find_nearest_units(p, 480.0, 1)
			if not near.is_empty() and is_instance_valid(near[0]) and near[0].active:
				var d: Vector2 = near[0].global_position - p
				if d.length_squared() <= 34.0 * 34.0:
					explode = true
				else:
					p += d.normalized() * float(sp["speed"]) * delta
					sp["pos"] = p
		if explode:
			if spawner != null:
				spawner.hit_area(p, 120.0, float(sp.get("dmg", 110.0)) * dmg_m, 160.0, Color("#2ef292"), false, false, true, true)
			if vfx != null:
				vfx.spawn_sparks(p, Color("#2ef292"), 12)
				vfx.spawn_flash_light(p, Color("#ff3358"), 2.0, 2.2, 0.2)
			_spores.remove_at(si)
		si -= 1

	# 8. 磁力波与震荡波环
	var wi: int = _waves.size() - 1
	while wi >= 0:
		var w: Dictionary = _waves[wi]
		w["life"] = float(w["life"]) - delta
		var ratio: float = 1.0 - (float(w["life"]) / maxf(0.01, float(w["max_life"])))
		w["r"] = lerpf(18.0, float(w["max_r"]), ratio)
		if float(w["life"]) <= 0.0:
			_waves.remove_at(wi)
		wi -= 1

	# 9. 招财猫弹射旋转金币
	var ci: int = _coin_discs.size() - 1
	while ci >= 0:
		var cd: Dictionary = _coin_discs[ci]
		cd["life"] = float(cd["life"]) - delta
		cd["rot"] = float(cd["rot"]) + delta * 18.0
		var p: Vector2 = (cd["pos"] as Vector2) + (cd["vel"] as Vector2) * delta
		cd["pos"] = p
		var remove_coin: bool = float(cd["life"]) <= 0.0
		if spawner != null and not remove_coin:
			var hit_ids: Array = cd["hit_ids"] as Array
			var near: Array[ZombieUnit] = spawner.find_nearest_units(p, 30.0, 2)
			for z: ZombieUnit in near:
				if not is_instance_valid(z) or not z.active:
					continue
				var zid: int = z.get_instance_id()
				if not hit_ids.has(zid):
					hit_ids.append(zid)
					z.apply_hit(float(cd["dmg"]), (cd["vel"] as Vector2).normalized() * 75.0, true, Color("#ffd43b"))
					if vfx != null:
						vfx.spawn_sparks(z.global_position, Color("#ffd43b"), 7)
					var bounces: int = int(cd["bounces"])
					if bounces > 0:
						cd["bounces"] = bounces - 1
						var next_tgts: Array[ZombieUnit] = spawner.find_nearest_units(z.global_position, 260.0, 3)
						var bounced: bool = false
						for nz: ZombieUnit in next_tgts:
							if not is_instance_valid(nz) or not nz.active:
								continue
							if not hit_ids.has(nz.get_instance_id()):
								cd["vel"] = (nz.global_position - p).normalized() * 620.0
								bounced = true
								break
						if not bounced:
							remove_coin = true
					else:
						remove_coin = true
					break
		if remove_coin:
			_coin_discs.remove_at(ci)
		ci -= 1

	# 10. 圣龙扇形等离子龙息
	var bri: int = _breath_puffs.size() - 1
	while bri >= 0:
		var br: Dictionary = _breath_puffs[bri]
		br["life"] = float(br["life"]) - delta
		var p: Vector2 = (br["pos"] as Vector2) + (br["vel"] as Vector2) * delta
		br["pos"] = p
		br["rad"] = float(br["rad"]) + delta * 56.0
		if spawner != null:
			var hit_ids: Array = br["hit_ids"] as Array
			var near: Array[ZombieUnit] = spawner.find_nearest_units(p, float(br["rad"]), 4)
			for z: ZombieUnit in near:
				if not is_instance_valid(z) or not z.active:
					continue
				var zid: int = z.get_instance_id()
				if not hit_ids.has(zid):
					hit_ids.append(zid)
					z.apply_burn(2.8)
					z.apply_chill(2.0)
					z.apply_hit(float(br["dmg"]), (br["vel"] as Vector2).normalized() * 90.0, true, Color("#ffd43b"))
		if float(br["life"]) <= 0.0:
			_breath_puffs.remove_at(bri)
		bri -= 1

func _draw() -> void:
	if active_pet_def.is_empty() or player == null:
		return

	# 地面火海
	for fp: Dictionary in _fire_pools:
		var p: Vector2 = fp["pos"] as Vector2
		var r: float = float(fp["rad"])
		var a: float = clampf(float(fp["life"]) / float(fp["max_life"]), 0.0, 1.0)
		draw_circle(p, r, Color(1.0, 0.36, 0.10, 0.24 * a))
		draw_circle(p, r * 0.62, Color(1.0, 0.72, 0.22, 0.26 * a))

	# 磁力/震荡波环
	for w: Dictionary in _waves:
		var wc: Color = w["col"] as Color
		var a: float = clampf(float(w["life"]) / maxf(0.01, float(w["max_life"])), 0.0, 1.0)
		draw_arc(w["pos"] as Vector2, float(w["r"]), 0.0, TAU, 36, Color(wc.r, wc.g, wc.b, 0.68 * a), 3.0)

	# 机械脉冲实弹
	for b: Dictionary in _bullets:
		var p: Vector2 = b["pos"] as Vector2
		var prev: Vector2 = b["prev"] as Vector2
		var vel: Vector2 = b["vel"] as Vector2
		var col: Color = b["col"] as Color
		var tail: Vector2 = p - vel.normalized() * 20.0
		draw_line(tail, p, Color(col.r, col.g, col.b, 0.45), 3.6)
		draw_circle(p, float(b["rad"]), col)
		draw_circle(p, float(b["rad"]) * 0.5, Color.WHITE)
		if prev.distance_squared_to(p) > 4.0:
			draw_line(prev, p, Color(1.0, 1.0, 1.0, 0.65), 1.6)

	# 生化月牙爪痕弧
	for sl: Dictionary in _slashes:
		var a: float = clampf(float(sl["life"]) / maxf(0.01, float(sl["max_life"])), 0.0, 1.0)
		var col: Color = sl["col"] as Color
		var ang: float = float(sl["ang"])
		var r: float = float(sl["rad"])
		var p: Vector2 = sl["pos"] as Vector2
		draw_arc(p, r, ang - 0.95, ang + 0.95, 16, Color(col.r, col.g, col.b, a), 5.5)
		draw_arc(p, r * 0.78, ang - 0.85, ang + 0.85, 14, Color(1.0, 1.0, 1.0, 0.85 * a), 2.4)
		if bool(sl["dbl"]):
			draw_arc(p, r * 1.18, ang - 0.75, ang + 0.75, 14, Color(col.r, col.g, col.b, 0.75 * a), 3.5)

	# 爆破抛物线火球
	for fb: Dictionary in _fireballs:
		var gp: Vector2 = fb["pos"] as Vector2
		var u: float = clampf(float(fb["t"]) / maxf(0.01, float(fb["dur"])), 0.0, 1.0)
		var z_h: float = sin(u * PI) * 58.0
		var air_p: Vector2 = gp + Vector2(0.0, -z_h)
		draw_circle(gp, 9.0, Color(0.0, 0.0, 0.0, 0.35))
		draw_circle(air_p, 12.0, Color("#ff5722"))
		draw_circle(air_p, 6.5, Color("#ffd43b"))

	# 幽灵穿甲弹丸
	for ps: Dictionary in _pierce_shots:
		var p: Vector2 = ps["pos"] as Vector2
		var dir: Vector2 = (ps["vel"] as Vector2).normalized()
		var col: Color = ps["col"] as Color
		draw_line(p - dir * 48.0, p, Color(col.r, col.g, col.b, 0.65), 4.2)
		draw_line(p - dir * 28.0, p + dir * 6.0, Color.WHITE, 2.0)
		draw_circle(p, 4.5, Color.WHITE)

	# 感染者酸液球
	for ag: Dictionary in _acid_globs:
		var p: Vector2 = ag["pos"] as Vector2
		draw_circle(p, 9.5, Color("#2ef292"))
		draw_circle(p + Vector2(-2.0, -2.0), 4.5, Color("#d9ff70"))

	# 活体自爆孢子虫（带爬行足和脉动腹囊）
	for sp: Dictionary in _spores:
		var p: Vector2 = sp["pos"] as Vector2
		var ph: float = float(sp["phase"])
		var pulse: float = 1.0 + sin(ph) * 0.16
		for leg: int in range(-1, 2):
			var lx: float = float(leg) * 5.0
			var w: float = sin(ph + float(leg) * 1.6) * 3.5
			draw_line(p + Vector2(lx, 0.0), p + Vector2(lx - 7.0, 8.0 + w), Color("#2ef292"), 2.0)
			draw_line(p + Vector2(lx, 0.0), p + Vector2(lx + 7.0, 8.0 - w), Color("#2ef292"), 2.0)
		draw_circle(p, 9.5 * pulse, Color("#1c7c54"))
		draw_circle(p, 5.5 * pulse, Color("#b8ff57"))

	# 招财猫旋转金币手里剑
	for cd: Dictionary in _coin_discs:
		var p: Vector2 = cd["pos"] as Vector2
		var rot: float = float(cd["rot"])
		draw_circle(p, 10.5, Color("#ffb703"))
		draw_circle(p, 7.2, Color("#ffd43b"))
		var glint: Vector2 = Vector2.from_angle(rot) * 6.5
		draw_line(p - glint, p + glint, Color("#fff8d6"), 2.6)

	# 圣龙等离子龙息
	for br: Dictionary in _breath_puffs:
		var p: Vector2 = br["pos"] as Vector2
		var a: float = clampf(float(br["life"]) / maxf(0.01, float(br["max_life"])), 0.0, 1.0)
		var r: float = float(br["rad"])
		draw_circle(p, r, Color(1.0, 0.55, 0.15, 0.34 * a))
		draw_circle(p, r * 0.58, Color(1.0, 0.90, 0.38, 0.48 * a))

	# 宠物本体渲染
	var hover_y: float = sin(_orbit_angle * 2.4) * 5.0
	var draw_p: Vector2 = _pet_pos + Vector2(0.0, hover_y)
	var r_col: Color = get_rarity_color(str(active_pet_def.get("rarity", "white")))
	draw_circle(_pet_pos + Vector2(0.0, 22.0), 14.0, Color(0.0, 0.0, 0.0, 0.32))
	draw_circle(draw_p, 24.0 + _atk_flash * 6.0, Color(r_col.r, r_col.g, r_col.b, 0.14 + _atk_flash * 0.16))
	if _pet_tex != null:
		var sz: float = 60.0 if str(active_pet_def.get("rarity", "")) == "gold" else 52.0
		if _facing_left:
			draw_set_transform(draw_p, 0.0, Vector2(-1.0, 1.0))
			draw_texture_rect(_pet_tex, Rect2(Vector2(-sz * 0.5, -sz * 0.5), Vector2(sz, sz)), false)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		else:
			draw_texture_rect(_pet_tex, Rect2(draw_p - Vector2(sz * 0.5, sz * 0.5), Vector2(sz, sz)), false)
