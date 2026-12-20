class_name WeaponSystem
extends Node2D

signal evolved(weapon_name: String)
signal dual_synergy_unlocked(synergy_name: String)
signal combat_event(kind: String, amount: int)
signal weapon_attacked(weapon_id: String, attack_form: int, aim_dir: Vector2, is_super: bool)

var _registry: WeaponRegistry = WeaponRegistry.new()
var _ctx: AttackContext = AttackContext.new()
var _behavior: AttackBehavior = AttackBehavior.new()

var player: SurvivorPlayer = null
var spawner: ZombieSpawner = null
var vfx: VfxManager = null

var weapons: Dictionary = {
	"rifle": 0,
	"missile": 0,
	"saw": 0,
	"arc": 0,
	"molotov": 0,
	"frost": 0,
	"blade": 0
}
var passives: Dictionary = {
	"drum": 0,
	"bearing": 0,
	"capacitor": 0,
	"napalm": 0,
	"cryo": 0,
	"bloodcore": 0
}
var super_unlocked: Dictionary = {
	"rifle": false, "missile": false, "saw": false, "arc": false,
	"molotov": false, "frost": false, "blade": false
}
var dual_synergies: Dictionary = {
	"rifle": false, "missile": false, "saw": false, "arc": false,
	"molotov": false, "frost": false, "blade": false
}

var force_crit_timer: float = 0.0
var bonus_crit_dmg: float = 0.0
var saw_expand_timer: float = 0.0
var _shot_counter: int = 0
var _rail_counter: int = 0
var _arc_crit_stacks: int = 0
var _arc_stack_timer: float = 0.0
var _freeze_counter: int = 0
var _nitro_trails: Array[Dictionary] = []
var _storm_zones: Array[Dictionary] = []
var _bullets: Array[Dictionary] = []
var _missiles: Array[Dictionary] = []
var _railgun_beams: Array[Dictionary] = []
var _molotov_flights: Array[Dictionary] = []
var _frost_novas: Array[Dictionary] = []
var _boomerangs: Array[Dictionary] = []
var _fire_pools: Array[Dictionary] = []
var _saw_angle: float = 0.0
var _saw_hit_cd: Dictionary = {}
var _saw_fling_cd: float = 1.6
var _rifle_cd: float = 0.0
var _missile_cd: float = 0.8
var _missile_rain_cd: float = 4.5
var _arc_cd: float = 1.2
var _molotov_cd: float = 2.0
var _frost_cd: float = 2.0
var _blade_cd: float = 1.6
var _nitro_spawn_cd: float = 0.0
var _cap_orb_angle: float = 0.0
var _cap_zap_cd: float = 1.4

# === V4 零号感染者独立异变技能体系（彻底隔离人类武器） ===
var mutant_mode: bool = false
var weapon_dmg_stats: Dictionary = {}
var mutant_bonus_dmg: float = 0.0
var mutant_weapons: Dictionary = {
	"bone_whip": 0,
	"acid_spit": 0,
	"blood_leech": 0,
	"bone_spike": 0
}
var mutant_genes: Dictionary = {
	"gene_frenzy": 0,
	"gene_fury": 0,
	"gene_regen": 0,
	"gene_plague": 0
}
var _m_whip_cd: float = 0.4
var _m_acid_cd: float = 1.2
var _m_leech_cd: float = 1.8
var _m_spike_cd: float = 1.6
var _m_whip_arcs: Array[Dictionary] = []
var _m_acid_orbs: Array[Dictionary] = []
var _m_acid_pools: Array[Dictionary] = []
var _m_leeches: Array[Dictionary] = []
var _m_spikes: Array[Dictionary] = []

var _tex_saw: Texture2D
var _tex_saw_plasma: Texture2D
var _tex_blade: Texture2D
var _tex_scythe: Texture2D
var _tex_missile: Texture2D
var _tex_rocket: Texture2D
var _tex_molotov: Texture2D
var _tex_vfx_whip: Texture2D
var _tex_vfx_spear: Texture2D
var _tex_vfx_acid: Texture2D
var _tex_vfx_leech: Texture2D
var _tex_vfx_frost: Texture2D
var _tex_vfx_fire: Texture2D
var _tex_vfx_plasma: Texture2D
var _tex_vfx_plasma_orb: Texture2D
var _tex_vfx_exp_ring: Texture2D
var _tex_demo_rune: Texture2D
var perks: Dictionary = {}
var _demo_runes: Array[Dictionary] = []
var _bio_hit_counter: int = 0
var _demo_stack_map: Dictionary = {}
var _phantom_mark_map: Dictionary = {}
var _ground_layer: Node2D = null
var _ground_dirty: bool = false
var _m_heal_budget: float = 14.0
var armory_weapon_id: String = ""
var armory_rarity: String = ""
var armory_vfx_tag: String = ""
var armory_accent: Color = Color.WHITE
var _armory_vfx_cd: float = 0.0

func _ready() -> void:
	z_index = 14
	_ground_layer = Node2D.new()
	_ground_layer.z_as_relative = false
	_ground_layer.z_index = -5
	_ground_layer.draw.connect(_draw_ground_vfx)
	add_child(_ground_layer)
	_tex_saw = load("res://assets/sprites/saw_blade.png") as Texture2D
	_tex_saw_plasma = load("res://assets/sprites/saw_plasma.png") as Texture2D
	_tex_blade = load("res://assets/sprites/blade_crescent.png") as Texture2D
	_tex_scythe = load("res://assets/sprites/blade_scythe.png") as Texture2D
	_tex_missile = load("res://assets/sprites/missile.png") as Texture2D
	_tex_rocket = load("res://assets/sprites/rocket_thermo.png") as Texture2D
	_tex_molotov = load("res://assets/sprites/molotov_bottle.png") as Texture2D
	_tex_vfx_whip = load("res://assets/vfx/vfx_whip_slash.png") as Texture2D
	_tex_vfx_spear = load("res://assets/vfx/vfx_bone_spear.png") as Texture2D
	_tex_vfx_acid = load("res://assets/vfx/vfx_acid_pool.png") as Texture2D
	_tex_vfx_leech = load("res://assets/vfx/vfx_blood_leech.png") as Texture2D
	_tex_vfx_frost = load("res://assets/vfx/vfx_frost_nova.png") as Texture2D
	_tex_vfx_fire = load("res://assets/vfx/vfx_fire_pool.png") as Texture2D
	_tex_vfx_plasma = load("res://assets/vfx/vfx_plasma_arc.png") as Texture2D
	if ResourceLoader.exists("res://assets/vfx/vfx_plasma_orb.png"):
		_tex_vfx_plasma_orb = load("res://assets/vfx/vfx_plasma_orb.png") as Texture2D
	if ResourceLoader.exists("res://assets/vfx/vfx_explosion_ring.png"):
		_tex_vfx_exp_ring = load("res://assets/vfx/vfx_explosion_ring.png") as Texture2D
	if ResourceLoader.exists("res://assets/vfx/vfx_demo_rune.png"):
		_tex_demo_rune = load("res://assets/vfx/vfx_demo_rune.png") as Texture2D

func get_weapon_lv(id: String) -> int:
	if mutant_weapons.has(id):
		return int(mutant_weapons.get(id, 0))
	return int(weapons.get(id, 0))

func get_passive_lv(id: String) -> int:
	if mutant_genes.has(id):
		return int(mutant_genes.get(id, 0))
	return int(passives.get(id, 0))

func is_weapon_maxed(id: String) -> bool:
	return get_weapon_lv(id) >= 5

func is_super(id: String) -> bool:
	return bool(super_unlocked.get(id, false)) or get_weapon_lv(id) >= 5

func has_dual_synergy(w_id: String) -> bool:
	return bool(dual_synergies.get(w_id, false))

func get_pair_passive(w_id: String) -> String:
	var m: Dictionary = {
		"rifle": "drum", "missile": "bearing", "saw": "bearing", "arc": "capacitor",
		"molotov": "napalm", "frost": "cryo", "blade": "bloodcore"
	}
	return str(m.get(w_id, ""))

func get_pair_weapon(p_id: String) -> String:
	var m: Dictionary = {
		"drum": "rifle", "bearing": "missile", "capacitor": "arc",
		"napalm": "molotov", "cryo": "frost", "bloodcore": "blade"
	}
	return str(m.get(p_id, ""))

func get_heavy_name(w_id: String) -> String:
	var wd: WeaponData = _registry.get_weapon(w_id)
	if wd != null and wd.heavy_name != "":
		return wd.heavy_name
	return w_id

func get_weapon_data(w_id: String) -> WeaponData:
	return _registry.get_weapon(w_id)

func get_registry() -> WeaponRegistry:
	return _registry

func get_attack_context() -> AttackContext:
	return _ctx

func get_attack_behavior() -> AttackBehavior:
	return _behavior

func get_perk_lv(pid: String) -> int:
	return int(perks.get(pid, 0))

func upgrade_perk(pid: String) -> void:
	var d: Dictionary = PerkRegistry.get_perk_def(pid)
	var max_l: int = int(d.get("max_lv", 3))
	perks[pid] = mini(max_l, get_perk_lv(pid) + 1)
	rebuild_attack_context()

func has_bio_synergy() -> bool:
	return int(get_synergy_counts().get("生化", 0)) >= 2

func get_primary_weapon_id() -> String:
	var best_id: String = ""
	var best_lv: int = 0
	var pool: Dictionary = mutant_weapons if mutant_mode else weapons
	for k_var: Variant in pool.keys():
		var wid: String = str(k_var)
		var lv: int = int(pool[k_var])
		if lv > best_lv:
			best_lv = lv
			best_id = wid
	return best_id

func rebuild_attack_context() -> AttackContext:
	_ctx.reset()
	_ctx.dmg_mult = get_effective_damage_mult()
	_ctx.cd_mult = get_effective_cd_mult()
	_ctx.crit_chance = minf(1.0, get_raw_crit())
	_ctx.crit_dmg_mult = get_crit_damage_mult()
	_ctx.force_crit = force_crit_timer > 0.0
	_ctx.apply_chip(SaveManager.equipped_chip)
	if player != null:
		_ctx.class_id = player.active_class_id
	_ctx.bio_synergy_active = has_bio_synergy()
	if mutant_mode:
		var frenzy_lv: int = int(mutant_genes.get("gene_frenzy", 0))
		var plague_lv: int = int(mutant_genes.get("gene_plague", 0))
		_ctx.extra_projectiles += (1 if frenzy_lv >= 3 else 0) + (1 if frenzy_lv >= 5 else 0)
		_ctx.aoe_mult += float(plague_lv) * 0.18
	else:
		_ctx.pierce_bonus += get_passive_lv("drum")
		_ctx.aoe_mult += float(get_passive_lv("napalm")) * 0.10
	var cls_id: String = player.active_class_id if player != null else ""
	var move_s: float = player.continuous_move_sec if player != null else 0.0
	_ctx.apply_perks(perks, cls_id, move_s)
	return _ctx

func configure_armory_weapon(w_def: Dictionary, is_class_match: bool = true) -> void:
	if w_def.is_empty():
		armory_weapon_id = ""
		armory_rarity = ""
		armory_vfx_tag = ""
		armory_accent = Color.WHITE
		return
	armory_weapon_id = str(w_def.get("id", ""))
	armory_rarity = str(w_def.get("rarity", ""))
	armory_accent = w_def.get("accent_color", Color("#ffd43b")) as Color
	# V34.0: 非本职装备清空专属 VFX，且不白送跨职专属武器技能
	if not is_class_match:
		armory_vfx_tag = ""
		return
	armory_vfx_tag = str(w_def.get("vfx_tag", ""))
	var base_wid: String = str(w_def.get("base_weapon_id", ""))
	if base_wid != "":
		if mutant_mode and mutant_weapons.has(base_wid):
			mutant_weapons[base_wid] = maxi(int(mutant_weapons.get(base_wid, 0)), 1)
		elif not mutant_mode and weapons.has(base_wid):
			weapons[base_wid] = maxi(int(weapons.get(base_wid, 0)), 1)

func _trigger_armory_vfx(origin: Vector2, dir: Vector2, radius: float) -> void:
	if vfx == null or armory_rarity == "" or armory_rarity == "blue":
		return
	var now_s: float = float(Time.get_ticks_msec()) * 0.001
	if now_s < _armory_vfx_cd:
		return
	_armory_vfx_cd = now_s + (0.36 if armory_rarity == "gold" else 0.48)
	var d: Vector2 = dir.normalized() if dir.length_squared() > 0.01 else Vector2.RIGHT
	var target_p: Vector2 = origin + d * clampf(radius * 0.85, 90.0, 220.0)
	match armory_vfx_tag:
		"gold_sky_strike", "gold_rail_strike", "gold_star_lance":
			vfx.spawn_sky_strike(target_p, armory_accent, 74.0)
			vfx.spawn_energy_trail(origin + d * 24.0, d * 800.0, armory_accent, 7.0, 0.24)
			if armory_vfx_tag == "gold_star_lance":
				vfx.spawn_ground_rune(target_p, 78.0, armory_accent, 0.75)
		"pink_crescent", "gold_blood_crescent", "gold_abyss_slash":
			vfx.spawn_crescent_afterimage(origin + d * 28.0, d.angle(), 118.0 if armory_rarity == "gold" else 92.0, armory_accent)
			if armory_rarity == "gold":
				vfx.spawn_ground_rune(origin + d * 64.0, 72.0, armory_accent, 0.70)
		"pink_rune_blast", "gold_fusion_rune", "pink_acid_rune":
			vfx.spawn_ground_rune(target_p, 88.0 if armory_rarity == "gold" else 68.0, armory_accent, 0.85)
			if armory_vfx_tag == "gold_fusion_rune":
				vfx.spawn_sky_strike(target_p, armory_accent, 68.0)
		_:
			vfx.spawn_energy_trail(origin + d * 24.0, d * 760.0, armory_accent, 6.0, 0.22)

func _notify_attack(wid: String, dir: Vector2, is_sup: bool, radius: float = 130.0) -> void:
	var wd: WeaponData = _registry.get_weapon(wid)
	var form: int = int(wd.attack_form) if wd != null else int(WeaponData.AttackForm.PROJECTILE)
	var col: Color = wd.accent_color if wd != null else Color("#29e3ff")
	var origin: Vector2 = player.global_position if player != null else Vector2.ZERO
	if form == int(WeaponData.AttackForm.MELEE_SLASH):
		_behavior.spawn_slash_arc(origin, dir, radius, col, is_sup)
	elif form == int(WeaponData.AttackForm.SPELL_ZONE):
		_behavior.spawn_spell_pulse(origin, clampf(radius * 0.65, 64.0, 160.0), col, is_sup)
	_trigger_armory_vfx(origin, dir, radius)
	weapon_attacked.emit(wid, form, dir, is_sup)

func get_synergy_counts() -> Dictionary:
	var ballistic: int = (1 if get_weapon_lv("rifle") > 0 else 0) + (1 if get_weapon_lv("blade") > 0 else 0) + (1 if get_passive_lv("drum") > 0 else 0)
	var tech: int = (1 if get_weapon_lv("missile") > 0 else 0) + (1 if get_weapon_lv("arc") > 0 else 0) + (1 if get_passive_lv("bearing") > 0 else 0) + (1 if get_passive_lv("capacitor") > 0 else 0)
	var thermal: int = (1 if get_weapon_lv("molotov") > 0 else 0) + (1 if get_weapon_lv("missile") > 0 else 0) + (1 if get_passive_lv("napalm") > 0 else 0)
	var bio: int = (1 if get_weapon_lv("saw") > 0 else 0) + (1 if get_weapon_lv("frost") > 0 else 0) + (1 if get_passive_lv("cryo") > 0 else 0) + (1 if get_passive_lv("bloodcore") > 0 else 0)
	return {"实弹": ballistic, "科技": tech, "热能": thermal, "生化": bio}

func get_effective_damage_mult() -> float:
	if mutant_mode:
		var gm: float = 1.18 + mutant_bonus_dmg + float(get_passive_lv("gene_fury")) * 0.22
		if player != null:
			gm *= player.get_infection_damage_mult() * player.damage_mult
		return gm
	var syn: Dictionary = get_synergy_counts()
	var m: float = 1.0 + float(get_passive_lv("napalm")) * 0.14
	if int(syn["实弹"]) >= 2:
		m += 0.18
	if int(syn["热能"]) >= 2:
		m += 0.22
	if int(syn["生化"]) >= 2:
		m += 0.15
	if _ctx.uni_momentum_lv > 0:
		m += _ctx.momentum_stacks * 0.24 * float(_ctx.uni_momentum_lv)
	if player != null:
		m *= player.damage_mult * player.get_infection_damage_mult()
	return m

func get_effective_cd_mult() -> float:
	var syn: Dictionary = get_synergy_counts()
	var m: float = maxf(0.42, 1.0 - float(get_passive_lv("drum")) * 0.08 - float(get_passive_lv("cryo")) * 0.07)
	if int(syn["科技"]) >= 2:
		m *= 0.86
	if int(syn["生化"]) >= 2:
		m *= 0.94
	if _ctx.mech_field_overclock_lv > 0:
		m *= maxf(0.70, 1.0 - 0.08 * float(_ctx.mech_field_overclock_lv))
	match SaveManager.equipped_chip:
		"g_cd": m *= 0.93
		"b_haste", "k_aoe": m *= 0.90
		"o_overdrive": m *= 0.88
		"m_storm": m *= 0.82
	if player != null:
		m = maxf(0.38, m * player.class_cd_mult)
		if player.post_rampage_weak_timer > 0.0 and not player.is_infected_class:
			m *= 1.65
		elif player.antibody_surge_timer > 0.0 and not player.is_infected_class:
			m *= 0.85
	return m

func get_raw_crit() -> float:
	var c: float = 0.20 + float(get_passive_lv("capacitor")) * 0.09 + float(_arc_crit_stacks) * 0.05
	if player != null:
		c += player.base_crit_bonus + player.get_infection_crit_bonus()
	match SaveManager.equipped_chip:
		"g_crit", "p_vamp": c += 0.08
		"b_boss": c += 0.06
		"p_arc_crit": c += 0.10
		"m_god": c += 0.15
	if force_crit_timer > 0.0:
		c += 1.0
	return maxf(0.0, c)

func get_crit_damage_mult() -> float:
	var raw_c: float = get_raw_crit()
	var bonus: float = float(SaveManager.get_equipped_pet_def().get("crit_dmg", 0.0))
	if SaveManager.equipped_chip == "b_cdmg":
		bonus += 0.28
	elif SaveManager.equipped_chip == "p_arc_crit":
		bonus += 0.35
	if get_passive_lv("capacitor") >= 5 and raw_c > 1.0:
		bonus += (raw_c - 1.0) * 2.0
	if force_crit_timer > 0.0:
		bonus += bonus_crit_dmg
	return 1.85 + bonus

func can_evolve_id(_w_id: String) -> bool:
	return false

func _check_dual_synergy(w_id: String) -> void:
	if w_id == "" or has_dual_synergy(w_id):
		return
	if get_weapon_lv(w_id) >= 5 and get_passive_lv(get_pair_passive(w_id)) >= 5:
		dual_synergies[w_id] = true
		var names: Dictionary = {
			"rifle": "饱和火力网", "missile": "饱和导弹雨", "saw": "烈焰切割轨",
			"arc": "超导雷暴核", "molotov": "全图引燃链", "frost": "极寒反制场", "blade": "血盾狂刃"
		}
		AudioHub.play_synergy_sfx(w_id)
		dual_synergy_unlocked.emit(str(names.get(w_id, w_id)))

func upgrade_weapon(w_id: String) -> void:
	var prev_lv: int = get_weapon_lv(w_id)
	weapons[w_id] = mini(5, prev_lv + 1)
	if prev_lv < 5 and get_weapon_lv(w_id) >= 5:
		super_unlocked[w_id] = true
		AudioHub.play_evolution_sfx(w_id)
		evolved.emit(get_heavy_name(w_id))
	_check_dual_synergy(w_id)

func upgrade_passive(p_id: String) -> void:
	passives[p_id] = mini(5, get_passive_lv(p_id) + 1)
	for w_var: Variant in weapons.keys():
		var wid: String = str(w_var)
		if get_pair_passive(wid) == p_id:
			_check_dual_synergy(wid)

func evolve_weapon(w_id: String) -> void:
	weapons[w_id] = 6
	super_unlocked[w_id] = true
	AudioHub.play_evolution_sfx(w_id)
	evolved.emit(get_heavy_name(w_id))
	_check_dual_synergy(w_id)

func on_zombie_killed(pos: Vector2, was_burning: bool, was_crit: bool) -> void:
	if mutant_mode and int(mutant_genes["gene_plague"]) > 0 and spawner != null:
		var plv: int = int(mutant_genes["gene_plague"])
		if randf() < (0.30 + float(plv) * 0.07):
			var prad: float = (92.0 + float(plv) * 14.0)
			spawner.hit_area(pos, prad, 58.0 * get_effective_damage_mult(), 180.0, Color("#c56cf0"), false, false, false, true)
			if vfx != null:
				vfx.spawn_sparks(pos, Color("#c56cf0"), 8)
				vfx.spawn_flash_light(pos, Color("#c56cf0"), 1.5, 1.8, 0.14)
	if spawner != null and SaveManager.equipped_chip == "k_corpse" and randf() < 0.28:
		spawner.hit_area(pos, 96.0, 56.0 * get_effective_damage_mult(), 190.0, Color("#ff6eb4"), false, false, false, false)
		if vfx != null:
			vfx.spawn_explosion(pos, 86.0)
	if was_crit and get_weapon_lv("rifle") >= 5 and spawner != null:
		spawner.hit_area(pos, 95.0, 34.0 * get_effective_damage_mult(), 220.0, Color("#ffd43b"), false, false, false, false)
		if vfx != null:
			vfx.spawn_sparks(pos, Color("#ffd43b"), 9)
			vfx.spawn_flash_light(pos, Color("#ffd43b"), 1.6, 1.7, 0.14)
		if has_dual_synergy("rifle"):
			_shot_counter += 1
	if (was_burning or _ctx.class_id == "demo") and _ctx.demo_chain_detonate_lv > 0 and spawner != null:
		if randf() < minf(0.95, 0.45 * float(_ctx.demo_chain_detonate_lv)):
			var chain_r: float = 110.0 * _ctx.aoe_mult
			spawner.hit_area(pos, chain_r, 52.0 * get_effective_damage_mult(), 200.0, Color("#ff7b24"), true, false, false, true)
			if vfx != null:
				vfx.spawn_explosion(pos, chain_r)
	if was_burning and (get_weapon_lv("molotov") >= 5 or get_passive_lv("napalm") >= 5 or has_dual_synergy("molotov")) and spawner != null:
		var rad: float = 92.0 if has_dual_synergy("molotov") else 74.0
		spawner.hit_area(pos, rad, 38.0 * get_effective_damage_mult(), 180.0, Color("#ff7f2a"), true)
		if vfx != null:
			vfx.spawn_explosion(pos, rad)
		if has_dual_synergy("molotov") and _fire_pools.size() < 12:
			_fire_pools.append({"pos": pos, "radius": 66.0, "life": 2.4, "tick": 0.35, "dmg": 16.0 * get_effective_damage_mult()})

func enter_mutant_mode(elapsed_sec: float = 0.0) -> int:
	var cleared_lv: int = 0
	for k_var: Variant in weapons.keys():
		var k: String = str(k_var)
		cleared_lv += int(weapons[k])
		weapons[k] = 0
		super_unlocked[k] = false
		dual_synergies[k] = false
	for pk_var: Variant in passives.keys():
		var pk: String = str(pk_var)
		cleared_lv += int(passives[pk])
		passives[pk] = 0
	_bullets.clear()
	_missiles.clear()
	_railgun_beams.clear()
	_molotov_flights.clear()
	_frost_novas.clear()
	_boomerangs.clear()
	_fire_pools.clear()
	_nitro_trails.clear()
	_storm_zones.clear()
	_saw_hit_cd.clear()
	_behavior.clear_vfx()

	mutant_mode = true
	var start_lv: int = clampi(1 + int(elapsed_sec / 210.0), 1, 3)
	mutant_weapons["bone_whip"] = start_lv
	mutant_weapons["acid_spit"] = maxi(0, start_lv - 1)
	mutant_weapons["blood_leech"] = 0
	mutant_weapons["bone_spike"] = 0
	mutant_genes["gene_frenzy"] = 0
	mutant_genes["gene_fury"] = 0
	mutant_genes["gene_regen"] = 0
	mutant_genes["gene_plague"] = 0

	var bonus_picks: int = clampi(int(cleared_lv / 2), 2, 6)
	var excess: int = maxi(0, cleared_lv - bonus_picks * 2)
	mutant_bonus_dmg += float(excess) * 0.05
	if player != null and excess > 0:
		player.max_hp += float(excess) * 12.0
		player.heal(float(excess) * 12.0)
	return bonus_picks

func upgrade_mutant_skill(kind: String, sid: String) -> void:
	if kind == "m_weapon" and mutant_weapons.has(sid):
		var prev_lv: int = int(mutant_weapons[sid])
		mutant_weapons[sid] = mini(5, prev_lv + 1)
		var lv: int = int(mutant_weapons[sid])
		if prev_lv < 5 and lv == 5:
			var evo_names: Dictionary = {
				"bone_whip": "深渊万触母鞭",
				"acid_spit": "黑死疫潮喷射",
				"blood_leech": "猩红血噬虫群",
				"bone_spike": "千骸骨狱风暴"
			}
			AudioHub.play_evolution_sfx(sid)
			evolved.emit(str(evo_names.get(sid, sid)))
	elif kind == "m_gene" and mutant_genes.has(sid):
		mutant_genes[sid] = mini(5, int(mutant_genes[sid]) + 1)
		if sid == "gene_regen" and player != null:
			player.max_hp += 35.0
			player.heal(35.0)
			player.mutant_regen_lv = int(mutant_genes[sid])

func _step_mutant_combat(delta: float) -> void:
	if player == null or spawner == null:
		return
	if force_crit_timer > 0.0:
		force_crit_timer = maxf(0.0, force_crit_timer - delta)
	_m_heal_budget = minf(14.0, _m_heal_budget + 14.0 * delta)
	var dmg_m: float = get_effective_damage_mult()
	var frenzy_lv: int = int(mutant_genes["gene_frenzy"])
	var fury_lv: int = int(mutant_genes["gene_fury"])
	var plague_lv: int = int(mutant_genes["gene_plague"])
	var cd_m: float = maxf(0.32, (1.0 - float(frenzy_lv) * 0.14) * player.class_cd_mult)
	var aoe_m: float = 1.0 + float(plague_lv) * 0.18
	var crit_p: float = minf(0.95, 0.24 + float(fury_lv) * 0.07 + player.base_crit_bonus + player.get_infection_crit_bonus() + (0.20 if force_crit_timer > 0.0 else 0.0))
	var crit_dmg: float = get_crit_damage_mult()
	var chip_proj: int = 2 if SaveManager.equipped_chip == "m_storm" else (1 if SaveManager.equipped_chip == "o_split" else 0)
	var extra_proj: int = (1 if frenzy_lv >= 3 else 0) + (1 if frenzy_lv >= 5 else 0) + chip_proj

	# 1. 猩红骨鞭 (Lv.5 深渊万触母鞭)
	var whip_lv: int = int(mutant_weapons["bone_whip"])
	if whip_lv > 0:
		_m_whip_cd -= delta
		if _m_whip_cd <= 0.0:
			var is_max: bool = whip_lv >= 5
			var is_syn: bool = is_max and plague_lv >= 5
			_m_whip_cd = maxf(0.76, 1.24 - float(whip_lv) * 0.095) * cd_m
			var cnt: int = (2 + whip_lv) + extra_proj
			var rad: float = (140.0 + float(whip_lv) * 18.0) * aoe_m
			var base_d: float = (28.0 + float(whip_lv) * 10.5) * dmg_m
			var is_c: bool = randf() < crit_p
			var hits: int = spawner.hit_area(player.global_position, rad, base_d * (crit_dmg if is_c else 1.0), 280.0 if is_max else 190.0, Color("#ff1e56"), false, false, false, is_c)
			if hits > 0:
				record_weapon_dmg("bone_whip", base_d * (crit_dmg if is_c else 1.0) * float(hits))
			if hits > 0:
				var h_amt: float = minf(_m_heal_budget, minf(6.5, float(hits) * (0.9 if is_max else 0.55)))
				_m_heal_budget -= h_amt
				if h_amt > 0.1:
					player.heal(h_amt)
				if vfx != null:
					vfx.trigger_haptic(14 if is_max else 8)
			if is_syn and vfx != null:
				spawner.hit_area(player.global_position, rad * 1.25, base_d * 0.75, 220.0, Color("#c56cf0"), true, false, false, true)
				vfx.spawn_ring(player.global_position, rad * 1.25, Color("#ff1e56"), 0.35)
			var base_ang: float = randf() * TAU
			for wi: int in range(cnt):
				_m_whip_arcs.append({
					"ang": base_ang + TAU * float(wi) / float(cnt),
					"rad": rad,
					"life": 0.24,
					"max_life": 0.24,
					"super": is_max
				})
			_notify_attack("bone_whip", Vector2.from_angle(base_ang), is_max, rad)
			AudioHub.play("mutant", -5.5, 0.12, 65, 1.05)

	# 2. 酸液腐囊 (Lv.5 黑死疫潮喷射)
	var acid_lv: int = int(mutant_weapons["acid_spit"])
	if acid_lv > 0:
		_m_acid_cd -= delta
		if _m_acid_cd <= 0.0:
			var is_max2: bool = acid_lv >= 5
			_m_acid_cd = maxf(1.22, 2.02 - float(acid_lv) * 0.155) * cd_m
			var tgt: Vector2 = spawner.find_nearest_pos(player.global_position, 520.0)
			var base_dir: Vector2 = (tgt - player.global_position).normalized() if tgt != Vector2.INF else Vector2.from_angle(randf() * TAU)
			var shots: int = mini(6, 1 + acid_lv) + extra_proj
			var acid_dmg: float = (25.0 + float(acid_lv) * 8.5) * dmg_m
			record_weapon_dmg("acid_spit", acid_dmg * float(shots))
			for si: int in range(shots):
				var spread: float = (float(si) - float(shots - 1) * 0.5) * 0.16
				var dvec: Vector2 = base_dir.rotated(spread)
				_m_acid_orbs.append({
					"pos": player.global_position,
					"vel": dvec * 460.0,
					"life": 0.85,
					"dmg": acid_dmg,
					"rad": (70.0 + float(acid_lv) * 9.5) * aoe_m,
					"super": is_max2
				})
			_notify_attack("acid_spit", base_dir, is_max2, 110.0)
			AudioHub.play("mutant", -6.0, 0.10, 75, 0.85)

	# 3. 寄生血蛭 (Lv.5 猩红血噬虫群)
	var leech_lv: int = int(mutant_weapons["blood_leech"])
	if leech_lv > 0:
		_m_leech_cd -= delta
		if _m_leech_cd <= 0.0 and _m_leeches.size() < 24:
			var is_max3: bool = leech_lv >= 5
			_m_leech_cd = maxf(1.40, 2.38 - float(leech_lv) * 0.18) * cd_m
			var lcnt: int = mini(4, 1 + int((leech_lv + 1) / 2)) + extra_proj
			var leech_dmg: float = (17.0 + float(leech_lv) * 5.8) * dmg_m
			record_weapon_dmg("blood_leech", leech_dmg * float(lcnt) * 3.0)
			for _li: int in range(lcnt):
				_m_leeches.append({
					"pos": player.global_position + Vector2.from_angle(randf() * TAU) * 26.0,
					"life": 4.8 + float(leech_lv) * 0.5,
					"tick": 0.1,
					"dmg": leech_dmg,
					"super": is_max3,
					"splits": 2 if is_max3 else 1
				})
			_notify_attack("blood_leech", Vector2.UP, is_max3, 90.0)

	# 4. 骨刺齐射 (Lv.5 千骸骨狱风暴)
	var spike_lv: int = int(mutant_weapons["bone_spike"])
	if spike_lv > 0:
		_m_spike_cd -= delta
		if _m_spike_cd <= 0.0:
			var is_max4: bool = spike_lv >= 5
			var is_syn4: bool = is_max4 and fury_lv >= 5
			_m_spike_cd = maxf(1.02, 1.92 - float(spike_lv) * 0.175) * cd_m
			var scnt: int = (6 + spike_lv * 2) + extra_proj * 2
			var spk_dmg: float = (26.0 + float(spike_lv) * 9.5) * dmg_m
			record_weapon_dmg("bone_spike", spk_dmg * float(scnt))
			var off: float = randf() * TAU
			for ki: int in range(scnt):
				var ang: float = off + TAU * float(ki) / float(scnt)
				var is_c4: bool = is_syn4 or (randf() < (crit_p + 0.18))
				_m_spikes.append({
					"pos": player.global_position,
					"vel": Vector2.from_angle(ang) * (520.0 + float(spike_lv) * 28.0),
					"dir": Vector2.from_angle(ang),
					"life": 0.95,
					"dmg": spk_dmg * (crit_dmg if is_c4 else 1.0),
					"crit": is_c4,
					"pierce": 1 + spike_lv,
					"hits": [] as Array[ZombieUnit],
					"super": is_max4
				})
			_notify_attack("bone_spike", Vector2.from_angle(off), is_max4, 100.0)
			AudioHub.play("mutant", -5.5, 0.08, 70, 1.25)

	# Step whip arcs
	var wi2: int = _m_whip_arcs.size() - 1
	while wi2 >= 0:
		_m_whip_arcs[wi2]["life"] = float(_m_whip_arcs[wi2]["life"]) - delta
		if float(_m_whip_arcs[wi2]["life"]) <= 0.0:
			_m_whip_arcs.remove_at(wi2)
		wi2 -= 1

	# Step acid orbs -> pools
	var oi: int = _m_acid_orbs.size() - 1
	while oi >= 0:
		var o: Dictionary = _m_acid_orbs[oi]
		o["life"] = float(o["life"]) - delta
		o["pos"] = (o["pos"] as Vector2) + (o["vel"] as Vector2) * delta
		var hit_z: ZombieUnit = spawner.hit_single_near(o["pos"] as Vector2, 26.0, float(o["dmg"]), (o["vel"] as Vector2).normalized(), bool(o["super"]), [] as Array[ZombieUnit], Color("#7dff4a"), false)
		if hit_z != null or float(o["life"]) <= 0.0:
			var ppos: Vector2 = o["pos"] as Vector2
			var prad: float = float(o["rad"])
			spawner.hit_area(ppos, prad, float(o["dmg"]) * 0.85, 110.0, Color("#7dff4a"), false, true, false, bool(o["super"]))
			if _m_acid_pools.size() >= 6:
				_m_acid_pools.remove_at(0)
			_m_acid_pools.append({"pos": ppos, "rad": prad, "life": 2.4, "tick": 0.25, "dmg": float(o["dmg"]) * 0.45})
			if vfx != null:
				vfx.spawn_ring(ppos, prad, Color("#7dff4a"), 0.3)
			_m_acid_orbs.remove_at(oi)
		oi -= 1

	# Step acid pools
	var pi: int = _m_acid_pools.size() - 1
	while pi >= 0:
		var ap: Dictionary = _m_acid_pools[pi]
		ap["life"] = float(ap["life"]) - delta
		ap["tick"] = float(ap["tick"]) - delta
		if float(ap["tick"]) <= 0.0:
			ap["tick"] = 0.42
			spawner.hit_area(ap["pos"] as Vector2, float(ap["rad"]), float(ap["dmg"]), 20.0, Color("#7dff4a"), false, true, false, false)
		if float(ap["life"]) <= 0.0:
			_m_acid_pools.remove_at(pi)
		pi -= 1

	# Step blood leeches
	var li: int = _m_leeches.size() - 1
	while li >= 0:
		var l: Dictionary = _m_leeches[li]
		l["life"] = float(l["life"]) - delta
		l["tick"] = float(l["tick"]) - delta
		var lp: Vector2 = l["pos"] as Vector2
		var ltgt: Vector2 = spawner.find_nearest_pos(lp, 520.0)
		if ltgt != Vector2.INF:
			lp += (ltgt - lp).normalized() * 340.0 * delta
			l["pos"] = lp
			if float(l["tick"]) <= 0.0 and lp.distance_squared_to(ltgt) <= 46.0 * 46.0:
				l["tick"] = 0.34
				var hit_l: int = spawner.hit_area(lp, 46.0, float(l["dmg"]), 40.0, Color("#ff1e56"), false, false, false, bool(l["super"]))
				if hit_l > 0:
					var lh: float = minf(_m_heal_budget, 2.2 if bool(l["super"]) else 1.2)
					_m_heal_budget -= lh
					if lh > 0.1:
						player.heal(lh)
					if bool(l["super"]):
						player.blood_shield = minf(player.max_hp, player.blood_shield + 2.5)
					if int(l["splits"]) > 0 and _m_leeches.size() < 24 and randf() < 0.25:
						l["splits"] = int(l["splits"]) - 1
						_m_leeches.append({"pos": lp + Vector2.from_angle(randf() * TAU) * 24.0, "life": 4.0, "tick": 0.2, "dmg": float(l["dmg"]), "super": bool(l["super"]), "splits": 0})
		if float(l["life"]) <= 0.0:
			_m_leeches.remove_at(li)
		li -= 1

	# Step bone spikes
	var si2: int = _m_spikes.size() - 1
	while si2 >= 0:
		var sk: Dictionary = _m_spikes[si2]
		sk["life"] = float(sk["life"]) - delta
		sk["pos"] = (sk["pos"] as Vector2) + (sk["vel"] as Vector2) * delta
		var hit_s: ZombieUnit = spawner.hit_single_near(sk["pos"] as Vector2, 24.0, float(sk["dmg"]), sk["dir"] as Vector2, bool(sk["crit"]), sk["hits"] as Array[ZombieUnit], Color("#ff5e78"), false)
		if hit_s != null:
			sk["pierce"] = int(sk["pierce"]) - 1
			if bool(sk["super"]) and bool(sk["crit"]):
				spawner.hit_area(sk["pos"] as Vector2, 72.0, float(sk["dmg"]) * 0.45, 120.0, Color("#ffccd5"), false, false, false, false)
			if int(sk["pierce"]) <= 0:
				sk["life"] = 0.0
		if float(sk["life"]) <= 0.0:
			_m_spikes.remove_at(si2)
		si2 -= 1

func _draw_mutant_vfx() -> void:
	var now_s: float = Time.get_ticks_msec() * 0.001
	for o: Dictionary in _m_acid_orbs:
		var op: Vector2 = o["pos"] as Vector2
		var osz: float = 42.0 if bool(o["super"]) else 30.0
		if _tex_vfx_acid != null:
			draw_texture_rect(_tex_vfx_acid, Rect2(op - Vector2(osz * 0.5, osz * 0.5), Vector2(osz, osz)), false)
	for w: Dictionary in _m_whip_arcs:
		if player == null:
			continue
		var t: float = clampf(float(w["life"]) / float(w["max_life"]), 0.0, 1.0)
		var ang: float = float(w["ang"]) + (1.0 - t) * 0.55
		var r: float = float(w["rad"]) * (0.72 + (1.0 - t) * 0.32)
		if _tex_vfx_whip != null:
			var wpos: Vector2 = player.global_position + Vector2.from_angle(ang) * (r * 0.48)
			var wsz: float = r * (1.05 if bool(w["super"]) else 0.88)
			draw_set_transform(wpos, ang, Vector2.ONE)
			draw_texture_rect(_tex_vfx_whip, Rect2(Vector2(-wsz * 0.5, -wsz * 0.5), Vector2(wsz, wsz)), false, Color(1.0, 1.0, 1.0, minf(0.55, t * 0.55)))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for l: Dictionary in _m_leeches:
		var lp: Vector2 = l["pos"] as Vector2
		var lsz: float = 44.0 if bool(l["super"]) else 34.0
		if _tex_vfx_leech != null:
			draw_set_transform(lp, now_s * 3.0, Vector2.ONE)
			draw_texture_rect(_tex_vfx_leech, Rect2(Vector2(-lsz * 0.5, -lsz * 0.5), Vector2(lsz, lsz)), false)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for sk: Dictionary in _m_spikes:
		var sp2: Vector2 = sk["pos"] as Vector2
		var sd: Vector2 = sk["dir"] as Vector2
		var ssz: float = 64.0 if bool(sk["super"]) else 48.0
		if _tex_vfx_spear != null:
			draw_set_transform(sp2, sd.angle(), Vector2.ONE)
			draw_texture_rect(_tex_vfx_spear, Rect2(Vector2(-ssz * 0.5, -ssz * 0.5), Vector2(ssz, ssz)), false)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _update_ground_redraw() -> void:
	if _ground_layer == null:
		return
	var has_ground: bool = not _fire_pools.is_empty() or not _demo_runes.is_empty() or not _storm_zones.is_empty() or not _nitro_trails.is_empty() or not _m_acid_pools.is_empty() or not _frost_novas.is_empty()
	if has_ground:
		_ground_layer.queue_redraw()
		_ground_dirty = true
	elif _ground_dirty:
		_ground_layer.queue_redraw()
		_ground_dirty = false

func _process(delta: float) -> void:
	_behavior.step_vfx(delta)
	rebuild_attack_context()
	if mutant_mode:
		_step_mutant_combat(delta)
		_update_ground_redraw()
		queue_redraw()
		return
	if player == null or spawner == null:
		return
	if force_crit_timer > 0.0:
		force_crit_timer -= delta
	if saw_expand_timer > 0.0:
		saw_expand_timer -= delta
	if _arc_stack_timer > 0.0:
		_arc_stack_timer -= delta
		if _arc_stack_timer <= 0.0:
			_arc_crit_stacks = 0

	var cd_mult: float = get_effective_cd_mult()
	var dmg_mult: float = get_effective_damage_mult()
	var crit_p: float = minf(1.0, get_raw_crit())
	var crit_dmg: float = get_crit_damage_mult()

	if get_weapon_lv("rifle") > 0:
		_step_rifle(delta, cd_mult, dmg_mult, crit_p, crit_dmg)
	if get_weapon_lv("missile") > 0:
		_step_missiles_fire(delta, cd_mult, dmg_mult, crit_p, crit_dmg)
	_step_bullets(delta)
	_step_missiles(delta)
	_step_railgun_beams(delta)
	_step_molotov_flights(delta)
	_step_frost_novas(delta)
	if get_weapon_lv("saw") > 0:
		_step_saws(delta, dmg_mult)
	if get_weapon_lv("arc") > 0:
		_step_arc(delta, cd_mult, dmg_mult, crit_p, crit_dmg)
	if get_weapon_lv("molotov") > 0:
		_step_molotov(delta, cd_mult, dmg_mult)
	if get_weapon_lv("frost") > 0:
		_step_frost(delta, cd_mult, dmg_mult)
	if get_weapon_lv("blade") > 0:
		_step_blades_fire(delta, cd_mult, dmg_mult, crit_p, crit_dmg)
	if not _boomerangs.is_empty():
		_step_boomerangs(delta)
	_step_fire_pools(delta)
	_step_demo_runes(delta)
	_step_storm_zones(delta)
	_step_nitro_trails(delta, dmg_mult)
	_step_capacitor_orbs(delta, dmg_mult)
	_update_ground_redraw()
	queue_redraw()

func _spawn_bullet(origin: Vector2, dir: Vector2, speed: float, dmg: float, is_crit: bool, sup: bool, pierce: int) -> void:
	var hits: Array[ZombieUnit] = []
	var rico: int = _ctx.uni_ricochet_lv + (_ctx.phantom_crit_ricochet_lv if is_crit else 0)
	_bullets.append({
		"pos": origin, "vel": dir * speed, "dir": dir, "dmg": dmg,
		"crit": is_crit, "super": sup, "pierce": pierce, "ricochet": rico, "hits": hits, "life": 0.90
	})

func _step_rifle(delta: float, cd_mult: float, dmg_mult: float, crit_p: float, crit_dmg: float) -> void:
	_rifle_cd -= delta
	if _rifle_cd > 0.0:
		return
	var target_pos: Vector2 = spawner.find_nearest_pos(player.global_position, 540.0)
	if target_pos == Vector2.INF:
		return
	var lv: int = get_weapon_lv("rifle")
	var sup: bool = is_super("rifle")
	_rifle_cd = maxf(0.15, (0.24 if sup else (0.38 - float(lv) * 0.032)) * cd_mult)
	var base_dir: Vector2 = (target_pos - player.global_position).normalized()
	var chip_p_r: int = 2 if SaveManager.equipped_chip == "m_storm" else (1 if SaveManager.equipped_chip == "o_split" else 0)
	var r_counts: Array[int] = [1, 1, 2, 2, 3]
	var r_pierce: Array[int] = [1, 2, 2, 3, 4]
	var r_dmgs: Array[float] = [18.0, 22.0, 25.0, 29.0, 33.0]
	var r_idx: int = clampi(lv - 1, 0, 4)
	var count: int = r_counts[r_idx] + chip_p_r + _ctx.uni_split_lv
	var pierce: int = r_pierce[r_idx] + get_passive_lv("drum")
	var base_dmg: float = r_dmgs[r_idx] * dmg_mult
	record_weapon_dmg("rifle", base_dmg * float(count))

	for i: int in range(count):
		var spread: float = (float(i) - float(count - 1) * 0.5) * (0.09 if sup else 0.12)
		var d: Vector2 = base_dir.rotated(spread)
		var is_c: bool = randf() < crit_p
		_spawn_bullet(player.global_position + d * 20.0, d, 940.0 if sup else 780.0, base_dmg * (crit_dmg if is_c else 1.0), is_c, sup, pierce)

	# Lv.5 重火力质变【加特林轨道炮】：每 4 轮发射贯穿整排尸潮的粗壮高能轨道激光束！
	if sup:
		_rail_counter += 1
		if _rail_counter >= 4:
			_rail_counter = 0
			var p0: Vector2 = player.global_position + base_dir * 22.0
			var p1: Vector2 = p0 + base_dir * 580.0
			_railgun_beams.append({"p0": p0, "p1": p1, "life": 0.24, "max_life": 0.24})
			for step_i: int in range(1, 10):
				var pt: Vector2 = p0.lerp(p1, float(step_i) / 9.0)
				spawner.hit_area(pt, 46.0, base_dmg * 2.1, 160.0, Color("#29e3ff"), false, false, true, true)
			AudioHub.play("zap", -7.0, 0.05, 110, 0.78)
			combat_event.emit("crit", 2)

	# 穿甲弹鼓 Lv.5 质变：每 10 枪释放 8 向脉冲弹
	if get_passive_lv("drum") >= 5:
		_shot_counter += 1
		if _shot_counter >= 10:
			_shot_counter = 0
			var g_crit: bool = has_dual_synergy("rifle")
			for k: int in range(8):
				var pd: Vector2 = Vector2.from_angle(TAU * float(k) / 8.0)
				_spawn_bullet(player.global_position + pd * 20.0, pd, 880.0, base_dmg * (crit_dmg if g_crit else 1.25), g_crit, true, 4)
			if vfx != null:
				vfx.spawn_ring(player.global_position, 90.0, Color("#ffd43b"), 0.22)

	_notify_attack("rifle", base_dir, sup, 96.0)
	AudioHub.play("shoot", -12.0, 0.08, 90, 1.12 if sup else 1.0)

func _step_bullets(delta: float) -> void:
	var napalm_ignite: bool = get_passive_lv("napalm") >= 5
	var i: int = _bullets.size() - 1
	while i >= 0:
		var b: Dictionary = _bullets[i]
		b["life"] = float(b["life"]) - delta
		b["pos"] = (b["pos"] as Vector2) + (b["vel"] as Vector2) * delta
		var b_dmg: float = float(b["dmg"])
		if player != null and (_ctx.class_id == "phantom" or _ctx.phantom_far_snipe_lv > 0):
			b_dmg *= _ctx.get_distance_damage_mult((b["pos"] as Vector2).distance_to(player.global_position))
		var hit_z: ZombieUnit = spawner.hit_single_near(
			b["pos"] as Vector2, 24.0, b_dmg, b["dir"] as Vector2,
			bool(b["crit"]), b["hits"] as Array[ZombieUnit],
			Color("#ff5e3a") if bool(b["super"]) else Color("#ffcf4d"),
			napalm_ignite and randf() < 0.22
		)
		if hit_z != null:
			combat_event.emit("rifle_hit", 1)
			if bool(b["crit"]):
				combat_event.emit("crit", 1)
				if _ctx.phantom_exec_mark_lv > 0 and is_instance_valid(hit_z) and hit_z.active:
					var zid: int = hit_z.get_instance_id()
					var mk: int = int(_phantom_mark_map.get(zid, 0)) + 1
					_phantom_mark_map[zid] = mk
					if mk >= 3 or hit_z.hp <= hit_z.max_hp * 0.50:
						_phantom_mark_map.erase(zid)
						hit_z.apply_hit(b_dmg * (0.65 + float(_ctx.phantom_exec_mark_lv) * 0.35), Vector2.ZERO, true, Color("#c56cf0"))
				if get_passive_lv("drum") >= 5 and vfx != null:
					vfx.spawn_sparks(b["pos"] as Vector2, Color("#ffd43b"), 6)
			if int(b.get("ricochet", 0)) > 0:
				b["ricochet"] = int(b["ricochet"]) - 1
				var next_pos: Vector2 = spawner.find_nearest_pos(b["pos"] as Vector2, 300.0)
				if next_pos != Vector2.INF and next_pos.distance_squared_to(b["pos"] as Vector2) > 400.0:
					var nd: Vector2 = (next_pos - (b["pos"] as Vector2)).normalized()
					var spd: float = (b["vel"] as Vector2).length()
					b["dir"] = nd
					b["vel"] = nd * spd
			else:
				b["pierce"] = int(b["pierce"]) - 1
				if int(b["pierce"]) <= 0:
					b["life"] = 0.0
		if float(b["life"]) <= 0.0:
			_bullets.remove_at(i)
		i -= 1

func _step_railgun_beams(delta: float) -> void:
	var i: int = _railgun_beams.size() - 1
	while i >= 0:
		_railgun_beams[i]["life"] = float(_railgun_beams[i]["life"]) - delta
		if float(_railgun_beams[i]["life"]) <= 0.0:
			_railgun_beams.remove_at(i)
		i -= 1

func _launch_homing_missile(origin: Vector2, init_dir: Vector2, dmg: float, rad: float, sup: bool) -> void:
	_missiles.append({
		"pos": origin,
		"dir": init_dir.normalized(),
		"speed": 430.0 if sup else 370.0,
		"dmg": dmg,
		"radius": rad,
		"super": sup,
		"life": 2.4,
		"smoke_cd": 0.04
	})

func _step_missiles_fire(delta: float, cd_mult: float, dmg_mult: float, crit_p: float, crit_dmg: float) -> void:
	var lv: int = get_weapon_lv("missile")
	var sup: bool = is_super("missile")
	_missile_cd -= delta
	if _missile_cd <= 0.0:
		var m_idx: int = clampi(lv - 1, 0, 4)
		var m_salvos: Array[int] = [1, 2, 3, 4, 5]
		var m_cds: Array[float] = [2.30, 2.10, 1.92, 1.76, 1.60]
		var m_dmgs: Array[float] = [42.0, 48.0, 54.0, 62.0, 72.0]
		var m_rads: Array[float] = [72.0, 78.0, 84.0, 90.0, 98.0]
		var targets: Array[ZombieUnit] = spawner.find_nearest_units(player.global_position, 560.0, m_salvos[m_idx])
		if not targets.is_empty():
			_missile_cd = maxf(0.85, m_cds[m_idx] * cd_mult)
			var chip_p_m: int = 2 if SaveManager.equipped_chip == "m_storm" else (1 if SaveManager.equipped_chip == "o_split" else 0)
			var salvo: int = m_salvos[m_idx] + chip_p_m
			var base_dmg: float = m_dmgs[m_idx] * dmg_mult
			record_weapon_dmg("missile", base_dmg * float(salvo))
			var blast_r: float = m_rads[m_idx]
			for k: int in range(salvo):
				var z: ZombieUnit = targets[k % targets.size()]
				var d: Vector2 = (z.global_position - player.global_position).normalized().rotated(randf_range(-0.45, 0.45))
				var is_c: bool = randf() < crit_p
				_launch_homing_missile(player.global_position + d * 18.0, d, base_dmg * (crit_dmg if is_c else 1.0), blast_r, sup)
			var m_dir: Vector2 = (targets[0].global_position - player.global_position).normalized()
			_notify_attack("missile", m_dir, sup, 110.0)
			AudioHub.play("missile", -6.0, 0.06, 110, 1.0)

	# 饱和导弹雨双满级协同（微型导弹 Lv.5 + 超频轴承 Lv.5）：每 4.5s 自动齐射 8 枚全屏追踪导弹！
	if has_dual_synergy("missile"):
		_missile_rain_cd -= delta
		if _missile_rain_cd <= 0.0:
			_missile_rain_cd = 4.5
			for k: int in range(8):
				var d: Vector2 = Vector2.from_angle(TAU * float(k) / 8.0)
				_launch_homing_missile(player.global_position + d * 24.0, d, 72.0 * dmg_mult, 108.0, true)
			AudioHub.play("explosion", -9.0, 0.08, 150, 1.35)

func _step_missiles(delta: float) -> void:
	var i: int = _missiles.size() - 1
	while i >= 0:
		var m: Dictionary = _missiles[i]
		m["life"] = float(m["life"]) - delta
		var pos: Vector2 = m["pos"] as Vector2
		var dir: Vector2 = m["dir"] as Vector2
		var tgt: Vector2 = spawner.find_nearest_pos(pos, 420.0)
		if tgt != Vector2.INF:
			var want: Vector2 = (tgt - pos).normalized()
			dir = dir.lerp(want, minf(1.0, delta * 7.5)).normalized()
			m["dir"] = dir
		pos += dir * float(m["speed"]) * delta
		m["pos"] = pos
		m["smoke_cd"] = float(m["smoke_cd"]) - delta
		if float(m["smoke_cd"]) <= 0.0 and vfx != null:
			m["smoke_cd"] = 0.045
			vfx.spawn_foot_dust(pos - dir * 16.0, dir)

		var hit_now: bool = (tgt != Vector2.INF and pos.distance_squared_to(tgt) <= 28.0 * 28.0) or float(m["life"]) <= 0.0
		if hit_now:
			var rad: float = float(m["radius"])
			var cnt: int = spawner.hit_area(pos, rad, float(m["dmg"]), 240.0, Color("#ff8a2b"), true, false, false, true)
			if cnt > 0:
				combat_event.emit("tech", cnt)
				combat_event.emit("fire", cnt)
			if vfx != null:
				vfx.spawn_explosion(pos, rad)
			AudioHub.play("explosion", -10.0, 0.09, 130, 1.15 if bool(m["super"]) else 1.0)
			_missiles.remove_at(i)
		i -= 1

func _step_saws(delta: float, dmg_mult: float) -> void:
	var lv: int = get_weapon_lv("saw")
	var sup: bool = is_super("saw")
	var expand_mult: float = 1.45 if (saw_expand_timer > 0.0 or (has_dual_synergy("saw") and player.nitro_active)) else 1.0
	var blade_count: int = clampi(1 + lv, 2, 6)
	var orbit_r: float = (84.0 + float(lv) * 7.6) * (1.0 + float(get_passive_lv("bearing")) * 0.08) * expand_mult
	_saw_angle += delta * (4.4 + float(lv) * 0.45)

	# Lv.3+ 渐进解锁【赤红等离子锯轮】甩出飞锯（无/无/2.4s/1.9s/1.5s）
	if lv >= 3:
		var fling_cds: Array[float] = [0.0, 0.0, 2.4, 1.9, 1.5]
		_saw_fling_cd -= delta
		if _saw_fling_cd <= 0.0:
			_saw_fling_cd = fling_cds[clampi(lv - 1, 0, 4)]
			var tpos: Vector2 = spawner.find_nearest_pos(player.global_position, 480.0)
			if tpos != Vector2.INF:
				spawn_mini_blade(player.global_position, tpos, 46.0 * dmg_mult, true, true)
				_notify_attack("saw", (tpos - player.global_position).normalized(), true, 120.0)

	for idx: int in range(blade_count):
		var cd_left: float = float(_saw_hit_cd.get(idx, 0.0)) - delta
		if cd_left > 0.0:
			_saw_hit_cd[idx] = cd_left
			continue
		var ang: float = _saw_angle + TAU * float(idx) / float(blade_count)
		var bpos: Vector2 = player.global_position + Vector2.from_angle(ang) * orbit_r
		var saw_d: float = (58.0 if sup else (24.0 + float(lv) * 7.5)) * dmg_mult
		var hit_cnt: int = spawner.hit_area(bpos, 34.0 if sup else 26.0, saw_d, 190.0, Color("#ff4757") if sup else Color("#ffd43b"), has_dual_synergy("saw"), false, false, false)
		if hit_cnt > 0:
			_saw_hit_cd[idx] = 0.16
			record_weapon_dmg("saw", saw_d * float(hit_cnt))
			combat_event.emit("bio_hit", hit_cnt)
			_on_bio_melee_hit(bpos, hit_cnt)
			AudioHub.play("blade", -8.0, 0.09, 90, 1.15)
		else:
			_saw_hit_cd[idx] = 0.0

func _step_arc(delta: float, cd_mult: float, dmg_mult: float, crit_p: float, crit_dmg: float) -> void:
	_arc_cd -= delta
	if _arc_cd > 0.0:
		return
	var lv: int = get_weapon_lv("arc")
	var sup: bool = is_super("arc")
	var chains: int = 7 if sup else (2 + lv)
	var units: Array[ZombieUnit] = spawner.find_nearest_units(player.global_position, 520.0, chains)
	if units.is_empty():
		return
	_arc_cd = maxf(0.38, (1.52 - float(lv) * 0.16) * cd_mult)
	var pts: PackedVector2Array = PackedVector2Array([player.global_position])
	var focus_mult: float = 1.45 if units.size() <= 2 else 1.0
	var base_dmg: float = (34.0 + float(lv) * 12.4) * dmg_mult * focus_mult
	record_weapon_dmg("arc", base_dmg * float(maxi(1, units.size())))
	var last_pos: Vector2 = player.global_position
	for z: ZombieUnit in units:
		if not is_instance_valid(z) or not z.active:
			continue
		var is_c: bool = randf() < crit_p
		z.apply_hit(base_dmg * (crit_dmg if is_c else 1.0), Vector2.ZERO, is_c, Color("#70f0ff"))
		pts.append(z.global_position)
		last_pos = z.global_position
		if is_c:
			_arc_crit_stacks = mini(6, _arc_crit_stacks + 1)
			_arc_stack_timer = 4.0
			combat_event.emit("crit", 1)
	combat_event.emit("tech", units.size())
	# Lv.5 重火力质变【天基离子电磁炮】：末端必生成旋转可见电浆雷暴球持续电击！
	if sup:
		if _storm_zones.size() >= 5:
			_storm_zones.remove_at(0)
		_storm_zones.append({"pos": last_pos, "radius": 92.0, "life": 2.6, "tick": 0.30, "dmg": base_dmg * 0.62})
		if vfx != null:
			vfx.spawn_sparks(last_pos, Color("#70f0ff"), 8)
	if vfx != null:
		vfx.spawn_lightning_arc(pts, sup)
	var arc_dir: Vector2 = (last_pos - player.global_position).normalized() if last_pos != player.global_position else Vector2.RIGHT
	_notify_attack("arc", arc_dir, sup, 140.0)
	AudioHub.play("zap", -9.0, 0.08, 120, 0.88 if sup else 1.0)

func _step_storm_zones(delta: float) -> void:
	var i: int = _storm_zones.size() - 1
	while i >= 0:
		var sz: Dictionary = _storm_zones[i]
		sz["life"] = float(sz["life"]) - delta
		sz["tick"] = float(sz["tick"]) - delta
		if float(sz["tick"]) <= 0.0:
			sz["tick"] = 0.32
			spawner.hit_area(sz["pos"] as Vector2, float(sz["radius"]), float(sz["dmg"]), 40.0, Color("#29e3ff"), false, false, false, false)
		if float(sz["life"]) <= 0.0:
			_storm_zones.remove_at(i)
		i -= 1

func _step_molotov(delta: float, cd_mult: float, dmg_mult: float) -> void:
	_molotov_cd -= delta
	if _molotov_cd > 0.0:
		return
	var lv: int = get_weapon_lv("molotov")
	var sup: bool = is_super("molotov")
	var tgt: Vector2 = spawner.find_nearest_pos(player.global_position, 480.0)
	if tgt == Vector2.INF:
		return
	var mol_idx: int = clampi(lv - 1, 0, 4)
	var mol_counts: Array[int] = [1, 1, 1, 2, 2]
	var mol_subs: Array[int] = [0, 1, 2, 1, 2]
	_molotov_cd = maxf(0.85, (2.46 - float(lv) * 0.18) * cd_mult)
	var count: int = mol_counts[mol_idx]
	var sub_cnt: int = mol_subs[mol_idx]
	var rad: float = (80.0 + float(lv) * 9.5) * (1.0 + float(get_passive_lv("napalm")) * 0.10)
	var dmg: float = (32.0 + float(lv) * 8.5) * dmg_mult
	record_weapon_dmg("molotov", dmg * float(count))
	for k: int in range(count):
		var dst: Vector2 = tgt + Vector2(randf_range(-55.0, 55.0), randf_range(-55.0, 55.0)) * float(k)
		_molotov_flights.append({
			"start": player.global_position, "pos": player.global_position, "dst": dst,
			"t": 0.0, "dur": 0.36 if sup else 0.44, "radius": rad, "dmg": dmg, "super": sup, "cluster": false, "sub_count": sub_cnt
		})
	_notify_attack("molotov", (tgt - player.global_position).normalized(), sup, rad)
	AudioHub.play("fire", -6.5, 0.06, 110, 0.95 if sup else 1.05)

func _step_molotov_flights(delta: float) -> void:
	var i: int = _molotov_flights.size() - 1
	while i >= 0:
		var mf: Dictionary = _molotov_flights[i]
		mf["t"] = float(mf["t"]) + delta
		var u: float = clampf(float(mf["t"]) / float(mf["dur"]), 0.0, 1.0)
		var arc_h: float = sin(u * PI) * (32.0 if bool(mf["super"]) else 56.0)
		mf["pos"] = (mf["start"] as Vector2).lerp(mf["dst"] as Vector2, u) + Vector2(0.0, -arc_h)
		if u >= 1.0:
			var dst: Vector2 = mf["dst"] as Vector2
			var rad: float = float(mf["radius"])
			var dmg: float = float(mf["dmg"])
			var cnt: int = spawner.hit_area(dst, rad, dmg, 160.0, Color("#ff7f2a"), true, false, false, true)
			if cnt > 0:
				combat_event.emit("fire", cnt)
			if vfx != null:
				vfx.spawn_explosion(dst, rad)
			AudioHub.play("fire", -5.5, 0.07, 130, 0.85)
			if _fire_pools.size() >= 8:
				_fire_pools.remove_at(0)
			_fire_pools.append({"pos": dst, "radius": rad * 0.92, "life": 3.6 if bool(mf["super"]) else 2.9, "tick": 0.25, "dmg": dmg * 0.32})
			if _ctx.demo_rune_lv > 0 or _ctx.demo_stack_lv > 0:
				if _demo_runes.size() >= 4:
					_demo_runes.remove_at(0)
				_demo_runes.append({"pos": dst, "radius": rad * (0.95 + 0.18 * float(_ctx.demo_rune_lv)), "life": 2.6, "tick": 0.45, "dmg": dmg * (0.28 + 0.12 * float(_ctx.demo_rune_lv))})
			# V34.0: 渐进子雷分裂（1+0/1+1/1+2/2+1/2+2，总量上限 6 爆控屏防闪）
			var sub_n: int = int(mf.get("sub_count", 0))
			if sub_n > 0 and not bool(mf["cluster"]):
				for c_i: int in range(sub_n):
					var ang: float = TAU * float(c_i) / float(maxi(1, sub_n)) + randf_range(-0.3, 0.3)
					var sub_dst: Vector2 = dst + Vector2.from_angle(ang) * 90.0
					_molotov_flights.append({
						"start": dst, "pos": dst, "dst": sub_dst,
						"t": 0.0, "dur": 0.26, "radius": rad * 0.62, "dmg": dmg * 0.55, "super": bool(mf["super"]), "cluster": true, "sub_count": 0
					})
			_molotov_flights.remove_at(i)
		i -= 1

func _step_fire_pools(delta: float) -> void:
	var i: int = _fire_pools.size() - 1
	while i >= 0:
		var fp: Dictionary = _fire_pools[i]
		fp["life"] = float(fp["life"]) - delta
		fp["tick"] = float(fp["tick"]) - delta
		if float(fp["tick"]) <= 0.0:
			fp["tick"] = 0.35
			var cnt: int = spawner.hit_area(fp["pos"] as Vector2, float(fp["radius"]), float(fp["dmg"]), 20.0, Color("#ff7f2a"), true, false, false, false)
			if cnt > 0:
				combat_event.emit("fire", cnt)
		if float(fp["life"]) <= 0.0:
			_fire_pools.remove_at(i)
		i -= 1

func _step_frost(delta: float, cd_mult: float, dmg_mult: float) -> void:
	_frost_cd -= delta
	if _frost_cd > 0.0:
		return
	var lv: int = get_weapon_lv("frost")
	var sup: bool = is_super("frost")
	_frost_cd = maxf(0.95, (1.50 if sup else (2.7 - float(lv) * 0.22)) * cd_mult)
	var f_idx: int = clampi(lv - 1, 0, 4)
	var f_rads: Array[float] = [155.0, 172.0, 190.0, 210.0, 232.0]
	var f_dmgs: Array[float] = [45.0, 58.0, 72.0, 88.0, 106.0]
	var f_shatters: Array[float] = [0.0, 0.15, 0.30, 0.45, 0.60]
	var rad: float = f_rads[f_idx]
	var dmg: float = f_dmgs[f_idx] * dmg_mult
	var shatter_dmg: float = dmg * f_shatters[f_idx]
	record_weapon_dmg("frost", dmg + shatter_dmg)
	var cnt: int = spawner.hit_area(player.global_position, rad, dmg + shatter_dmg, 140.0, Color("#8ce8ff"), false, true, false, sup)
	if cnt > 0:
		combat_event.emit("frost_hit", cnt)
		combat_event.emit("bio_hit", cnt)
	_frost_novas.append({"pos": player.global_position, "radius": rad, "life": 0.55 if sup else 0.35, "max_life": 0.55 if sup else 0.35, "super": sup})
	if get_passive_lv("cryo") >= 5:
		_freeze_counter += 1
		if _freeze_counter >= 3:
			_freeze_counter = 0
			if not player.has_frost_shield:
				player.has_frost_shield = true
			else:
				spawner.hit_area(player.global_position, 440.0, 110.0 * dmg_mult, 240.0, Color("#70f0ff"), false, true, true, true)
	if vfx != null:
		vfx.spawn_ring(player.global_position, rad, Color("#8ce8ff"), 0.36)
		vfx.spawn_flash_light(player.global_position, Color("#70f0ff"), 1.6, 2.6, 0.22)
	_notify_attack("frost", Vector2.RIGHT, sup, rad)
	AudioHub.play("frost", -5.5, 0.06, 120, 1.0)

func _step_frost_novas(delta: float) -> void:
	var i: int = _frost_novas.size() - 1
	while i >= 0:
		_frost_novas[i]["life"] = float(_frost_novas[i]["life"]) - delta
		if float(_frost_novas[i]["life"]) <= 0.0:
			_frost_novas.remove_at(i)
		i -= 1

func spawn_mini_blade(origin: Vector2, target_pos: Vector2, dmg: float, is_crit: bool, sup: bool) -> void:
	var d: Vector2 = (target_pos - origin).normalized()
	var hits: Array[ZombieUnit] = []
	_boomerangs.append({
		"pos": origin, "vel": d * 680.0, "age": 0.0, "returning": false,
		"dmg": dmg, "crit": is_crit, "super": sup, "mini": true, "hits": hits
	})

func _step_blades_fire(delta: float, cd_mult: float, dmg_mult: float, crit_p: float, crit_dmg: float) -> void:
	_blade_cd -= delta
	if _blade_cd <= 0.0:
		var lv: int = get_weapon_lv("blade")
		var sup: bool = is_super("blade")
		var tgt: Vector2 = spawner.find_nearest_pos(player.global_position, 520.0)
		if tgt != Vector2.INF:
			_blade_cd = maxf(0.65, (1.15 if sup else (1.95 - float(lv) * 0.15)) * cd_mult)
			var chip_p_b: int = 2 if SaveManager.equipped_chip == "m_storm" else (1 if SaveManager.equipped_chip == "o_split" else 0)
			var cnt: int = (3 if sup else (2 if lv >= 3 else 1)) + chip_p_b
			var base_dir: Vector2 = (tgt - player.global_position).normalized()
			var base_dmg: float = (52.0 if sup else (24.0 + float(lv) * 6.5)) * dmg_mult
			record_weapon_dmg("blade", base_dmg)
			for k: int in range(cnt):
				var d: Vector2 = base_dir.rotated((float(k) - float(cnt - 1) * 0.5) * 0.24)
				var is_c: bool = randf() < crit_p
				var hits: Array[ZombieUnit] = []
				_boomerangs.append({
					"pos": player.global_position + d * 18.0, "vel": d * (680.0 if sup else 560.0),
					"age": 0.0, "returning": false, "dmg": base_dmg * (crit_dmg if is_c else 1.0),
					"crit": is_c, "super": sup, "mini": false, "hits": hits
				})
			_notify_attack("blade", base_dir, sup, 145.0 if sup else 115.0)
			AudioHub.play("blade", -7.0, 0.08, 95, 1.05)

func _step_boomerangs(delta: float) -> void:
	var i: int = _boomerangs.size() - 1
	while i >= 0:
		var bm: Dictionary = _boomerangs[i]
		bm["age"] = float(bm["age"]) + delta
		if not bool(bm["returning"]) and float(bm["age"]) >= (0.52 if bool(bm["mini"]) else 0.44):
			bm["returning"] = true
			(bm["hits"] as Array[ZombieUnit]).clear()
		if bool(bm["returning"]):
			var to_p: Vector2 = (player.global_position - (bm["pos"] as Vector2)).normalized()
			bm["vel"] = (bm["vel"] as Vector2).lerp(to_p * 780.0, minf(1.0, delta * 9.0))
		bm["pos"] = (bm["pos"] as Vector2) + (bm["vel"] as Vector2) * delta
		var hit_z: ZombieUnit = spawner.hit_single_near(
			bm["pos"] as Vector2, 34.0 if bool(bm["super"]) else 24.0, float(bm["dmg"]),
			(bm["vel"] as Vector2).normalized(), bool(bm["crit"]), bm["hits"] as Array[ZombieUnit],
			Color("#ff3b5c"), false
		)
		if hit_z != null:
			combat_event.emit("blade_hit", 1)
			combat_event.emit("bio_hit", 1)
			if bool(bm["crit"]):
				combat_event.emit("crit", 1)
			if player != null:
				var b_heals: Array[float] = [0.0, 0.4, 0.8, 1.2, 1.8]
				var bh: float = b_heals[clampi(get_weapon_lv("blade") - 1, 0, 4)]
				if bh > 0.0:
					player.heal(bh)
		if (bool(bm["returning"]) and (bm["pos"] as Vector2).distance_squared_to(player.global_position) < 28.0 * 28.0) or float(bm["age"]) > 2.2:
			_boomerangs.remove_at(i)
		i -= 1

func _step_nitro_trails(delta: float, dmg_mult: float) -> void:
	if get_passive_lv("bearing") >= 5 and player.nitro_active:
		_nitro_spawn_cd -= delta
		if _nitro_spawn_cd <= 0.0:
			_nitro_spawn_cd = 0.14
			_nitro_trails.append({"pos": player.global_position + Vector2(0.0, 12.0), "life": 0.9, "tick": 0.2, "dmg": 18.0 * dmg_mult})
	var i: int = _nitro_trails.size() - 1
	while i >= 0:
		var tr: Dictionary = _nitro_trails[i]
		tr["life"] = float(tr["life"]) - delta
		tr["tick"] = float(tr["tick"]) - delta
		if float(tr["tick"]) <= 0.0:
			tr["tick"] = 0.25
			spawner.hit_area(tr["pos"] as Vector2, 36.0, float(tr["dmg"]), 40.0, Color("#29e3ff"), has_dual_synergy("saw"), false, false, false)
		if float(tr["life"]) <= 0.0:
			_nitro_trails.remove_at(i)
		i -= 1

func _step_capacitor_orbs(delta: float, dmg_mult: float) -> void:
	if get_passive_lv("capacitor") < 5:
		return
	_cap_orb_angle += delta * 2.8
	_cap_zap_cd -= delta
	if _cap_zap_cd <= 0.0:
		_cap_zap_cd = 1.35
		var tgt: Vector2 = spawner.find_nearest_pos(player.global_position, 260.0)
		if tgt != Vector2.INF:
			spawner.hit_area(tgt, 52.0, 28.0 * dmg_mult, 60.0, Color("#70f0ff"), false, false, true, false)
			if vfx != null:
				vfx.spawn_lightning_arc(PackedVector2Array([player.global_position, tgt]), false)

func _draw() -> void:
	if mutant_mode:
		_draw_mutant_vfx()
		_behavior.draw_vfx(self)
		return
	var now_s: float = float(Time.get_ticks_msec()) * 0.001

	# 2. Spinning Plasma Storm Orbs (Arc Lv.5) - V23.0 textured radial plasma vortex
	for sz: Dictionary in _storm_zones:
		var pos: Vector2 = sz["pos"] as Vector2
		var rad: float = float(sz["radius"])
		var alpha: float = clampf(float(sz["life"]) / 0.6, 0.0, 1.0)
		if _tex_vfx_exp_ring != null:
			var rsz: float = rad * 2.05
			draw_set_transform(pos, now_s * 2.2, Vector2.ONE)
			draw_texture_rect(_tex_vfx_exp_ring, Rect2(Vector2(-rsz * 0.5, -rsz * 0.5), Vector2(rsz, rsz)), false, Color(0.26, 0.72, 0.91, 0.20 * alpha))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		if _tex_vfx_plasma_orb != null:
			var osz: float = 48.0 + sin(now_s * 12.0) * 4.0
			draw_texture_rect(_tex_vfx_plasma_orb, Rect2(pos - Vector2(osz * 0.5, osz * 0.5), Vector2(osz, osz)), false, Color(0.26, 0.72, 0.91, 0.48 * alpha))
		else:
			draw_circle(pos, 16.0, Color(0.38, 0.88, 1.0, 0.28 * alpha))
			draw_circle(pos, 7.0, Color(0.88, 0.98, 1.0, 0.72 * alpha))

	# 5. Orbiting Capacitor Orbs (Capacitor Lv.5 visible passive!)
	if get_passive_lv("capacitor") >= 5 and player != null:
		for c_i: int in range(3):
			var a: float = _cap_orb_angle + TAU * float(c_i) / 3.0
			var op: Vector2 = player.global_position + Vector2.from_angle(a) * 46.0
			draw_circle(op, 6.5, Color(0.16, 0.88, 1.0, 0.42))
			draw_circle(op, 3.8, Color("#ffd43b"))

	# 6. Pixel-Art Rotating Saws (saw_blade.png / Lv.5 saw_plasma.png)
	if get_weapon_lv("saw") > 0 and player != null:
		var lv: int = get_weapon_lv("saw")
		var sup: bool = is_super("saw")
		var expand_mult: float = 1.45 if (saw_expand_timer > 0.0 or (has_dual_synergy("saw") and player.nitro_active)) else 1.0
		var blade_count: int = clampi(1 + lv, 2, 6)
		var orbit_r: float = (122.0 if sup else 84.0 + float(lv) * 7.0) * (1.0 + float(get_passive_lv("bearing")) * 0.08) * expand_mult
		var tex: Texture2D = _tex_saw_plasma if sup else _tex_saw
		for idx: int in range(blade_count):
			var ang: float = _saw_angle + TAU * float(idx) / float(blade_count)
			var bpos: Vector2 = player.global_position + Vector2.from_angle(ang) * orbit_r
			if tex != null:
				var saw_sc: float = 1.0 if sup else 0.52
				draw_set_transform(bpos, now_s * (16.0 if sup else 11.0), Vector2(saw_sc, saw_sc))
				draw_texture(tex, -tex.get_size() * 0.5)
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 7. Pixel-Art Spinning Blades / Reaper Scythes (blade_crescent.png / Lv.5 blade_scythe.png)
	for bm: Dictionary in _boomerangs:
		var p: Vector2 = bm["pos"] as Vector2
		var sup: bool = bool(bm["super"])
		var tex: Texture2D = _tex_scythe if sup else _tex_blade
		var base_sc: float = 1.0 if sup else 0.52
		var sc: float = base_sc * (0.72 if bool(bm["mini"]) else 1.0)
		if tex != null:
			draw_set_transform(p, float(bm["age"]) * 18.0, Vector2(sc, sc))
			draw_texture(tex, -tex.get_size() * 0.5)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 8. Pixel-Art Homing Missiles (missile.png)
	for m: Dictionary in _missiles:
		var p: Vector2 = m["pos"] as Vector2
		var d: Vector2 = m["dir"] as Vector2
		if _tex_missile != null:
			draw_set_transform(p, d.angle(), Vector2(0.60, 0.60) if bool(m["super"]) else Vector2(0.50, 0.50))
			draw_texture(_tex_missile, -_tex_missile.get_size() * 0.5)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 9. Pixel-Art Flying Molotovs & Lv.5 Thermobaric Cluster Rockets
	for mf: Dictionary in _molotov_flights:
		var p: Vector2 = mf["pos"] as Vector2
		var d: Vector2 = ((mf["dst"] as Vector2) - (mf["start"] as Vector2)).normalized()
		var tex: Texture2D = _tex_rocket if bool(mf["super"]) else _tex_molotov
		var rot: float = d.angle() if bool(mf["super"]) else (float(mf["t"]) * 14.0)
		if tex != null:
			var m_base: float = 1.0 if bool(mf["super"]) else 0.36
			var m_sc: float = m_base * (0.85 if bool(mf["cluster"]) else 1.0)
			draw_set_transform(p, rot, Vector2(m_sc, m_sc))
			draw_texture(tex, -tex.get_size() * 0.5)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 10. Railgun Beams (Rifle Lv.5 Heavy-Ordnance!)
	for rb: Dictionary in _railgun_beams:
		var u: float = clampf(float(rb["life"]) / float(rb["max_life"]), 0.0, 1.0)
		draw_line(rb["p0"] as Vector2, rb["p1"] as Vector2, Color(0.16, 0.88, 1.0, 0.55 * u), 18.0 * u)
		draw_line(rb["p0"] as Vector2, rb["p1"] as Vector2, Color(1.0, 0.96, 0.72, 0.95 * u), 6.0 * u)

	_behavior.draw_vfx(self)

	# 11. Rifle High-Velocity Tracers
	for b: Dictionary in _bullets:
		var p: Vector2 = b["pos"] as Vector2
		var sup: bool = bool(b["super"])
		var tail: Vector2 = p - (b["dir"] as Vector2) * (34.0 if sup else (24.0 if bool(b["crit"]) else 18.0))
		var col: Color = Color("#ff3b5c") if sup else (Color("#ff5e3a") if bool(b["crit"]) else Color("#ffbe3b"))
		draw_line(tail, p, col, 5.5 if (sup or bool(b["crit"])) else 3.5)
		draw_circle(p, 3.0, Color.WHITE)

func _draw_ground_vfx() -> void:
	if _ground_layer == null:
		return
	var now_s: float = float(Time.get_ticks_msec()) * 0.001
	var vfx_a: float = SaveManager.get_vfx_alpha_mult()
	if mutant_mode:
		for ap: Dictionary in _m_acid_pools:
			var p: Vector2 = ap["pos"] as Vector2
			var r: float = float(ap["rad"])
			var fade: float = clampf(float(ap["life"]) / 0.8, 0.0, 1.0)
			if _tex_vfx_acid != null:
				_ground_layer.draw_set_transform(p, now_s * 0.35, Vector2.ONE)
				_ground_layer.draw_texture_rect(_tex_vfx_acid, Rect2(Vector2(-r, -r), Vector2(r * 2.0, r * 2.0)), false, Color(0.29, 0.48, 0.22, 0.26 * fade * vfx_a))
				_ground_layer.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	for fp: Dictionary in _fire_pools:
		var pos: Vector2 = fp["pos"] as Vector2
		var rad: float = float(fp["radius"])
		var alpha: float = clampf(float(fp["life"]) / 0.8, 0.0, 1.0)
		if _tex_vfx_fire != null:
			var pulse_f: float = 1.0 + sin(now_s * 9.0 + pos.x * 0.05) * 0.05
			var fsz: float = rad * 2.0 * pulse_f
			_ground_layer.draw_set_transform(pos, now_s * 0.45, Vector2.ONE)
			_ground_layer.draw_texture_rect(_tex_vfx_fire, Rect2(Vector2(-fsz * 0.5, -fsz * 0.5), Vector2(fsz, fsz)), false, Color(0.72, 0.27, 0.09, 0.28 * alpha * vfx_a))
			_ground_layer.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for fn: Dictionary in _frost_novas:
		var pos: Vector2 = fn["pos"] as Vector2
		var u: float = clampf(float(fn["life"]) / float(fn["max_life"]), 0.0, 1.0)
		var rad: float = float(fn["radius"]) * (1.05 - u * 0.28)
		if _tex_vfx_frost != null:
			var nsz: float = rad * 2.05
			_ground_layer.draw_set_transform(pos, now_s * 1.6, Vector2.ONE)
			_ground_layer.draw_texture_rect(_tex_vfx_frost, Rect2(Vector2(-nsz * 0.5, -nsz * 0.5), Vector2(nsz, nsz)), false, Color(0.72, 0.90, 1.0, u * 0.30 * vfx_a))
			_ground_layer.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for dr: Dictionary in _demo_runes:
		var dpos: Vector2 = dr["pos"] as Vector2
		var drad: float = float(dr["radius"])
		var da: float = clampf(float(dr["life"]) / 0.8, 0.0, 1.0)
		if _tex_demo_rune != null:
			var dsz: float = drad * 2.0
			_ground_layer.draw_set_transform(dpos, now_s * 0.8, Vector2.ONE)
			_ground_layer.draw_texture_rect(_tex_demo_rune, Rect2(Vector2(-dsz * 0.5, -dsz * 0.5), Vector2(dsz, dsz)), false, Color(0.85, 0.42, 0.16, 0.28 * da * vfx_a))
			_ground_layer.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		else:
			_ground_layer.draw_arc(dpos, drad, 0.0, TAU, 24, Color(1.0, 0.48, 0.14, 0.6 * da), 2.5)
	for tr: Dictionary in _nitro_trails:
		var p: Vector2 = tr["pos"] as Vector2
		var a: float = clampf(float(tr["life"]) / 0.9, 0.0, 1.0)
		var col: Color = Color(0.90, 0.52, 0.16, 0.20 * a) if has_dual_synergy("saw") else Color(0.26, 0.72, 0.91, 0.18 * a)
		_ground_layer.draw_circle(p, 15.0 * a + 5.0, col)
		_ground_layer.draw_circle(p, 6.0 * a + 2.0, Color(0.88, 0.94, 0.98, 0.22 * a))

func record_weapon_dmg(wid: String, amt: float) -> void:
	if amt <= 0.0:
		return
	weapon_dmg_stats[wid] = float(weapon_dmg_stats.get(wid, 0.0)) + amt

const WEAPON_CN_MAP: Dictionary = {
	"rifle": "高斯步枪", "missile": "轨道导弹", "saw": "猩红链锯", "arc": "特斯拉电弧",
	"molotov": "凝固汽油瓶", "frost": "极寒冰环", "blade": "猩红回旋刃",
	"bone_whip": "骸骨触鞭", "acid_spit": "酸液喷吐", "blood_leech": "血蛭虫群", "bone_spike": "骨刺风暴"
}

func get_weapon_dmg_breakdown(top_n: int = 4) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if weapon_dmg_stats.is_empty() or top_n <= 0:
		return result
	var total: float = 0.0
	var pairs: Array[Dictionary] = []
	for k_var: Variant in weapon_dmg_stats.keys():
		var v: float = float(weapon_dmg_stats[k_var])
		total += v
		pairs.append({"id": str(k_var), "dmg": v})
	if total <= 0.0:
		return result
	pairs.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["dmg"]) > float(b["dmg"]))
	var limit: int = mini(top_n, pairs.size())
	for i: int in range(limit):
		var wid: String = str(pairs[i]["id"])
		var dmg_val: float = float(pairs[i]["dmg"])
		var pct: int = int(roundf(dmg_val / total * 100.0))
		result.append({
			"id": wid,
			"name": str(WEAPON_CN_MAP.get(wid, wid)),
			"dmg": dmg_val,
			"pct": pct
		})
	return result

func get_top_weapon_dmg_summary() -> String:
	if weapon_dmg_stats.is_empty():
		return ""
	var total: float = 0.0
	for k_var: Variant in weapon_dmg_stats.keys():
		total += float(weapon_dmg_stats[k_var])
	if total <= 1.0:
		return ""
	var rows: Array[Dictionary] = get_weapon_dmg_breakdown(3)
	if rows.is_empty():
		return ""
	var parts: Array[String] = []
	for row: Dictionary in rows:
		parts.append("%s %d%%" % [str(row["name"]), int(row["pct"])])
	return "伤害占比: "+ "· ".join(parts)

func _on_bio_melee_hit(hit_pos: Vector2, hit_cnt: int) -> void:
	if player == null or spawner == null:
		return
	if _ctx.bio_synergy_active or _ctx.lifesteal_to_shield > 0.0:
		var heal_amt: float = minf(3.0, float(hit_cnt) * 0.65)
		var overflow: float = maxf(0.0, (player.hp + heal_amt) - player.max_hp)
		player.heal(heal_amt)
		if overflow > 0.0 and _ctx.lifesteal_to_shield > 0.0:
			player.blood_shield = minf(player.max_hp, player.blood_shield + overflow * _ctx.lifesteal_to_shield)
	if _ctx.bio_gore_nova_lv > 0:
		_bio_hit_counter += 1
		if _bio_hit_counter >= 4:
			_bio_hit_counter = 0
			var n_rad: float = 150.0 * _ctx.aoe_mult
			var n_dmg: float = (42.0 + float(_ctx.bio_gore_nova_lv) * 26.0) * _ctx.dmg_mult
			spawner.hit_area(player.global_position, n_rad, n_dmg, 230.0, Color("#ff3b5c"), false, false, false, true)
			_behavior.spawn_slash_arc(player.global_position, (hit_pos - player.global_position).normalized(), n_rad, Color("#ff3b5c"), true)
			if vfx != null:
				vfx.spawn_ring(player.global_position, n_rad, Color("#ff3b5c"), 0.28)

func _step_demo_runes(delta: float) -> void:
	var i: int = _demo_runes.size() - 1
	while i >= 0:
		var dr: Dictionary = _demo_runes[i]
		dr["life"] = float(dr["life"]) - delta
		dr["tick"] = float(dr["tick"]) - delta
		if float(dr["tick"]) <= 0.0:
			dr["tick"] = 0.45
			spawner.hit_area(dr["pos"] as Vector2, float(dr["radius"]), float(dr["dmg"]), 40.0, Color("#ff7b24"), true, false, false, false)
		if float(dr["life"]) <= 0.0:
			_demo_runes.remove_at(i)
		i -= 1
