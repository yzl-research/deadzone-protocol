class_name AttackContext
extends RefCounted

var dmg_mult: float = 1.0
var cd_mult: float = 1.0
var crit_chance: float = 0.20
var crit_dmg_mult: float = 1.85
var pierce_bonus: int = 0
var ricochet_count: int = 0
var split_count: int = 0
var aoe_mult: float = 1.0
var extra_projectiles: int = 0
var lifesteal_to_shield: float = 0.0
var chain_explode_chance: float = 0.0
var force_crit: bool = false
var chip_id: String = ""
var class_id: String = ""
var bio_synergy_active: bool = false

# Class & universal mechanic perk levels
var bio_melee_bonus: float = 0.0
var bio_overflow_shield: float = 0.0
var bio_gore_nova_lv: int = 0
var demo_stack_lv: int = 0
var demo_chain_detonate_lv: int = 0
var demo_rune_lv: int = 0
var mech_perma_turret_lv: int = 0
var mech_arc_inherit_lv: int = 0
var mech_field_overclock_lv: int = 0
var phantom_far_snipe_lv: int = 0
var phantom_crit_ricochet_lv: int = 0
var phantom_exec_mark_lv: int = 0
var uni_ricochet_lv: int = 0
var uni_split_lv: int = 0
var uni_momentum_lv: int = 0
var momentum_stacks: float = 0.0
var custom_flags: Dictionary = {}

func reset() -> void:
	dmg_mult = 1.0
	cd_mult = 1.0
	crit_chance = 0.20
	crit_dmg_mult = 1.85
	pierce_bonus = 0
	ricochet_count = 0
	split_count = 0
	aoe_mult = 1.0
	extra_projectiles = 0
	lifesteal_to_shield = 0.0
	chain_explode_chance = 0.0
	force_crit = false
	chip_id = ""
	class_id = ""
	bio_synergy_active = false
	bio_melee_bonus = 0.0
	bio_overflow_shield = 0.0
	bio_gore_nova_lv = 0
	demo_stack_lv = 0
	demo_chain_detonate_lv = 0
	demo_rune_lv = 0
	mech_perma_turret_lv = 0
	mech_arc_inherit_lv = 0
	mech_field_overclock_lv = 0
	phantom_far_snipe_lv = 0
	phantom_crit_ricochet_lv = 0
	phantom_exec_mark_lv = 0
	uni_ricochet_lv = 0
	uni_split_lv = 0
	uni_momentum_lv = 0
	momentum_stacks = 0.0
	custom_flags.clear()

func apply_chip(cid: String) -> void:
	chip_id = cid
	match cid:
		"m_storm":
			extra_projectiles += 2
		"o_split":
			extra_projectiles += 1
		"k_aoe":
			aoe_mult += 0.18
		"b_shield":
			lifesteal_to_shield += 0.15

func apply_perks(perks: Dictionary, active_cls: String, continuous_move_sec: float = 0.0) -> void:
	class_id = active_cls
	var cleave_lv: int = int(perks.get("bio_crimson_cleave", 0))
	var over_lv: int = int(perks.get("bio_blood_overflow", 0))
	bio_gore_nova_lv = int(perks.get("bio_gore_nova", 0))
	if active_cls == "bio":
		aoe_mult += 0.15 + float(cleave_lv) * 0.22
		bio_melee_bonus = 0.18 + float(cleave_lv) * 0.14
		lifesteal_to_shield += 0.25 + float(over_lv) * 0.35
		bio_overflow_shield = lifesteal_to_shield

	demo_stack_lv = int(perks.get("demo_thermo_stack", 0))
	demo_chain_detonate_lv = int(perks.get("demo_chain_detonate", 0))
	demo_rune_lv = int(perks.get("demo_rune_matrix", 0))
	if active_cls == "demo":
		aoe_mult += 0.12 + float(demo_rune_lv) * 0.18
		chain_explode_chance += 0.20 + float(demo_chain_detonate_lv) * 0.45

	mech_perma_turret_lv = int(perks.get("mech_perma_turret", 0))
	mech_arc_inherit_lv = int(perks.get("mech_arc_inherit", 0))
	mech_field_overclock_lv = int(perks.get("mech_field_overclock", 0))

	phantom_far_snipe_lv = int(perks.get("phantom_far_snipe", 0))
	phantom_crit_ricochet_lv = int(perks.get("phantom_crit_ricochet", 0))
	phantom_exec_mark_lv = int(perks.get("phantom_exec_mark", 0))

	uni_ricochet_lv = int(perks.get("uni_ricochet", 0))
	uni_split_lv = int(perks.get("uni_split", 0))
	uni_momentum_lv = int(perks.get("uni_momentum", 0))

	ricochet_count += uni_ricochet_lv + phantom_crit_ricochet_lv
	split_count += uni_split_lv
	extra_projectiles += uni_split_lv
	if uni_momentum_lv > 0:
		momentum_stacks = clampf(continuous_move_sec / 3.0, 0.0, 1.0)
		dmg_mult += momentum_stacks * 0.24 * float(uni_momentum_lv)

func get_distance_damage_mult(dist: float) -> float:
	if class_id != "phantom" and phantom_far_snipe_lv <= 0:
		return 1.0
	var ratio: float = clampf(dist / 420.0, 0.0, 1.0)
	var bonus: float = (0.15 if class_id == "phantom" else 0.0) + float(phantom_far_snipe_lv) * 0.32
	return 1.0 + ratio * bonus

func roll_crit(bonus_crit: float = 0.0) -> bool:
	if force_crit:
		return true
	return randf() < clampf(crit_chance + bonus_crit, 0.0, 1.0)

func compute_damage(base_dmg: float, is_crit: bool) -> float:
	var out: float = base_dmg * dmg_mult
	if is_crit:
		out *= crit_dmg_mult
	return out

func duplicate_ctx() -> AttackContext:
	var copy: AttackContext = AttackContext.new()
	copy.dmg_mult = dmg_mult
	copy.cd_mult = cd_mult
	copy.crit_chance = crit_chance
	copy.crit_dmg_mult = crit_dmg_mult
	copy.pierce_bonus = pierce_bonus
	copy.ricochet_count = ricochet_count
	copy.split_count = split_count
	copy.aoe_mult = aoe_mult
	copy.extra_projectiles = extra_projectiles
	copy.lifesteal_to_shield = lifesteal_to_shield
	copy.chain_explode_chance = chain_explode_chance
	copy.force_crit = force_crit
	copy.chip_id = chip_id
	copy.class_id = class_id
	copy.bio_synergy_active = bio_synergy_active
	copy.bio_melee_bonus = bio_melee_bonus
	copy.bio_overflow_shield = bio_overflow_shield
	copy.bio_gore_nova_lv = bio_gore_nova_lv
	copy.demo_stack_lv = demo_stack_lv
	copy.demo_chain_detonate_lv = demo_chain_detonate_lv
	copy.demo_rune_lv = demo_rune_lv
	copy.mech_perma_turret_lv = mech_perma_turret_lv
	copy.mech_arc_inherit_lv = mech_arc_inherit_lv
	copy.mech_field_overclock_lv = mech_field_overclock_lv
	copy.phantom_far_snipe_lv = phantom_far_snipe_lv
	copy.phantom_crit_ricochet_lv = phantom_crit_ricochet_lv
	copy.phantom_exec_mark_lv = phantom_exec_mark_lv
	copy.uni_ricochet_lv = uni_ricochet_lv
	copy.uni_split_lv = uni_split_lv
	copy.uni_momentum_lv = uni_momentum_lv
	copy.momentum_stacks = momentum_stacks
	copy.custom_flags = custom_flags.duplicate(true)
	return copy
