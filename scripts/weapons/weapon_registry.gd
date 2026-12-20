class_name WeaponRegistry
extends RefCounted

var _defs: Dictionary = {}

func _init() -> void:
	_register_defaults()

func get_weapon(wid: String) -> WeaponData:
	return _defs.get(wid, null) as WeaponData

func has_weapon(wid: String) -> bool:
	return _defs.has(wid)

func get_all_ids(include_mutant: bool = true) -> Array[String]:
	var out: Array[String] = []
	for k: Variant in _defs.keys():
		var wd: WeaponData = _defs[k] as WeaponData
		if wd != null and (include_mutant or not wd.is_mutant):
			out.append(wd.id)
	return out

func _add(
	wid: String, dname: String, heavy: String, syn: String, pair_p: String, mutant: bool,
	form: WeaponData.AttackForm, anim: WeaponData.AnimStyle, tags: Array[String],
	b_dmg: float, d_lv: float, s_dmg: float, b_cd: float, cd_lv: float, m_cd: float, s_cd: float,
	b_rng: float, b_cnt: int, s_cnt: int, b_pierce: int,
	held_tex: String, super_held: String, proj_tex: String, super_proj: String, col: Color
) -> void:
	var w: WeaponData = WeaponData.new()
	w.id = wid
	w.display_name = dname
	w.heavy_name = heavy
	w.synergy_name = syn
	w.pair_passive = pair_p
	w.is_mutant = mutant
	w.attack_form = form
	w.anim_style = anim
	w.category_tags = tags
	w.base_damage = b_dmg
	w.damage_per_lv = d_lv
	w.super_damage = s_dmg
	w.base_cd = b_cd
	w.cd_per_lv = cd_lv
	w.min_cd = m_cd
	w.super_cd = s_cd
	w.base_range = b_rng
	w.base_count = b_cnt
	w.super_count = s_cnt
	w.base_pierce = b_pierce
	w.held_texture_path = held_tex
	w.super_held_texture_path = super_held
	w.projectile_texture_path = proj_tex
	w.super_projectile_texture_path = super_proj
	w.accent_color = col
	_defs[wid] = w

func _register_defaults() -> void:
	_defs.clear()
	# 7 Human Weapons
	_add("rifle", "高斯步枪", "加特林轨道炮", "饱和火力网", "drum", false,
		WeaponData.AttackForm.PROJECTILE, WeaponData.AnimStyle.RECOIL_GUN, ["实弹"],
		16.0, 3.2, 28.0, 0.38, 0.032, 0.15, 0.24, 540.0, 1, 3, 1,
		"res://assets/sprites/weapons/held_rifle.png", "res://assets/sprites/weapons/held_rifle_super.png", "", "", Color("#29e3ff"))
	_add("missile", "轨道导弹", "蜂巢追踪导弹舱", "饱和导弹雨", "bearing", false,
		WeaponData.AttackForm.PROJECTILE, WeaponData.AnimStyle.RECOIL_GUN, ["科技", "热能"],
		32.0, 10.0, 88.0, 1.80, 0.12, 0.55, 0.90, 560.0, 1, 4, 1,
		"res://assets/sprites/weapons/held_missile.png", "", "res://assets/sprites/missile.png", "", Color("#ff9f43"))
	_add("saw", "猩红链锯", "赤红等离子锯轮", "烈焰切割轨", "bearing", false,
		WeaponData.AttackForm.ORBIT_BOOMERANG, WeaponData.AnimStyle.SPIN_ORBIT, ["生化"],
		18.0, 5.5, 42.0, 0.16, 0.0, 0.12, 0.12, 122.0, 2, 6, 99,
		"res://assets/sprites/weapons/held_saw.png", "", "res://assets/sprites/saw_blade.png", "res://assets/sprites/saw_plasma.png", Color("#ff4757"))
	_add("arc", "特斯拉电弧", "天基离子电磁炮", "超导雷暴核", "capacitor", false,
		WeaponData.AttackForm.SPELL_ZONE, WeaponData.AnimStyle.CAST_PULSE, ["科技"],
		28.0, 9.0, 74.0, 1.35, 0.10, 0.55, 0.72, 420.0, 3, 7, 1,
		"res://assets/sprites/weapons/held_arc.png", "", "", "", Color("#70f0ff"))
	_add("molotov", "凝固汽油瓶", "温压集束火箭炮", "全图引燃链", "napalm", false,
		WeaponData.AttackForm.SPELL_ZONE, WeaponData.AnimStyle.CAST_PULSE, ["热能"],
		24.0, 8.0, 76.0, 2.20, 0.16, 0.75, 1.15, 380.0, 1, 2, 1,
		"res://assets/sprites/weapons/held_molotov.png", "", "res://assets/sprites/molotov_bottle.png", "res://assets/sprites/rocket_thermo.png", Color("#ff7f2a"))
	_add("frost", "极寒冰环", "绝对零度冰晶阵", "极寒反制场", "cryo", false,
		WeaponData.AttackForm.SPELL_ZONE, WeaponData.AnimStyle.CAST_PULSE, ["生化"],
		32.0, 14.0, 105.0, 2.70, 0.22, 0.95, 1.50, 240.0, 1, 1, 99,
		"res://assets/sprites/weapons/held_frost.png", "", "res://assets/vfx/vfx_frost_nova.png", "", Color("#8ce8ff"))
	_add("blade", "猩红回旋刃", "猩红死神双镰", "血盾狂刃", "bloodcore", false,
		WeaponData.AttackForm.MELEE_SLASH, WeaponData.AnimStyle.SWING_BLADE, ["实弹"],
		24.0, 6.5, 52.0, 1.95, 0.15, 0.65, 1.15, 520.0, 1, 3, 99,
		"res://assets/sprites/weapons/held_blade.png", "", "res://assets/sprites/blade_crescent.png", "res://assets/sprites/blade_scythe.png", Color("#ff3b5c"))

	# 4 Mutant Weapons
	_add("bone_whip", "骸骨触鞭", "深渊万触母鞭", "渊狱鞭潮", "gene_plague", true,
		WeaponData.AttackForm.MELEE_SLASH, WeaponData.AnimStyle.SWING_BLADE, ["变异"],
		30.0, 11.0, 78.0, 1.25, 0.09, 0.72, 0.72, 235.0, 3, 8, 99,
		"res://assets/sprites/weapons/held_bone_whip.png", "", "res://assets/vfx/vfx_whip_slash.png", "", Color("#ff1e56"))
	_add("acid_spit", "酸液喷吐", "黑死疫潮喷射", "酸蚀疫海", "gene_plague", true,
		WeaponData.AttackForm.PROJECTILE, WeaponData.AnimStyle.CAST_PULSE, ["变异"],
		26.0, 9.0, 64.0, 2.05, 0.14, 1.15, 1.15, 520.0, 3, 7, 1,
		"res://assets/sprites/weapons/held_acid_spit.png", "", "res://assets/vfx/vfx_acid_pool.png", "", Color("#7dff4a"))
	_add("blood_leech", "血蛭虫群", "猩红血噬虫群", "母巢嗜血", "gene_regen", true,
		WeaponData.AttackForm.SUMMON, WeaponData.AnimStyle.SUMMON_TERMINAL, ["变异"],
		18.0, 6.0, 42.0, 2.40, 0.16, 1.35, 1.35, 520.0, 1, 4, 1,
		"res://assets/sprites/weapons/held_blood_leech.png", "", "res://assets/vfx/vfx_blood_leech.png", "", Color("#ff1e56"))
	_add("bone_spike", "骨刺风暴", "千骸骨狱风暴", "暴击骨爆", "gene_fury", true,
		WeaponData.AttackForm.PROJECTILE, WeaponData.AnimStyle.RECOIL_GUN, ["变异"],
		28.0, 10.0, 72.0, 1.95, 0.15, 0.95, 0.95, 540.0, 8, 16, 2,
		"res://assets/sprites/weapons/held_bone_spike.png", "", "res://assets/vfx/vfx_bone_spear.png", "", Color("#ff5e78"))
