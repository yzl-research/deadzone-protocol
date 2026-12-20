class_name MidRunSerializer
extends RefCounted

const SNAPSHOT_VERSION: int = 1

static func capture(
	player: SurvivorPlayer,
	spawner: ZombieSpawner,
	weapons: WeaponSystem,
	classes: ClassSystem,
	run_score: int,
	free_rerolls: int,
	double_pick_lv_left: int,
	serums_picked_run: int,
	boss_kills_run: int,
	infected_prompted_run: bool,
	trial_prompted: bool,
	equipped_chip: String,
	equipped_pet: String,
	main: Node = null
) -> Dictionary:
	if player == null or spawner == null or weapons == null or classes == null:
		return {}
	var active_boss_data: Dictionary = {}
	if is_instance_valid(spawner.active_boss) and spawner.active_boss.active:
		active_boss_data = {
			"kind": spawner.active_boss.monster_kind,
			"is_mid_boss": spawner.active_boss.is_mid_boss,
			"boss_tier": spawner.active_boss.boss_tier,
			"hp": spawner.active_boss.hp,
			"max_hp": spawner.active_boss.max_hp,
			"pos_x": spawner.active_boss.global_position.x,
			"pos_y": spawner.active_boss.global_position.y
		}
	var snap_out: Dictionary = {
		"snapshot_version": SNAPSHOT_VERSION,
		"saved_at_unix": int(Time.get_unix_time_from_system()),
		"difficulty_id": spawner.difficulty_id,
		"selected_biome": String(SaveManager.selected_biome),
		"elapsed_sec": spawner.elapsed_sec,
		"loop_elapsed_sec": spawner.loop_elapsed_sec,
		"endless_loop": spawner.endless_loop,
		"wave_index": spawner.wave_index,
		"player_advanced": spawner.player_advanced,
		"adv_ramp_sec": spawner.adv_ramp_sec,
		"infected_awakened": spawner.infected_awakened,
		"infected_ramp_sec": spawner.infected_ramp_sec,
		"boss1_triggered": spawner._boss1_triggered,
		"boss2_triggered": spawner._boss2_triggered,
		"final_boss_triggered": spawner._final_boss_triggered,
		"active_boss": active_boss_data,
		"run_score": run_score,
		"free_rerolls": free_rerolls,
		"double_pick_lv_left": double_pick_lv_left,
		"serums_picked_run": serums_picked_run,
		"boss_kills_run": boss_kills_run,
		"infected_prompted_run": infected_prompted_run,
		"trial_prompted": trial_prompted,
		"equipped_chip": equipped_chip,
		"equipped_pet": equipped_pet,
		"equipped_weapon": SaveManager.equipped_weapon,
		"active_affixes": SaveManager.active_affixes.duplicate(),
		"player": {
			"pos_x": player.global_position.x,
			"pos_y": player.global_position.y,
			"hp": player.hp,
			"max_hp": player.max_hp,
			"move_speed": player.move_speed,
			"blood_shield": player.blood_shield,
			"damage_reduction": player.damage_reduction,
			"kills": player.kills,
			"xp": player.xp,
			"xp_to_next": player.xp_to_next,
			"level": player.level,
			"infection": player.infection,
			"dodge_chance": player.dodge_chance,
			"damage_mult": player.damage_mult,
			"lifesteal_ratio": player.lifesteal_ratio,
			"hp_regen_per_sec": player.hp_regen_per_sec,
			"base_crit_bonus": player.base_crit_bonus,
			"class_cd_mult": player.get_base_class_cd_mult(),
			"active_class_id": player.active_class_id,
			"revives_left": player.revives_left,
			"is_infected_class": player.is_infected_class,
			"rampage_count": player.rampage_count,
			"drone_lv": player.drone_lv,
			"mutant_regen_lv": player.mutant_regen_lv
		},
		"classes": {
			"selected_trial": classes.selected_trial,
			"active_class": classes.active_class,
			"trial_progress": classes.trial_progress,
			"trial_goal": classes.trial_goal,
			"trial_kill_count": classes.trial_kill_count,
			"trial_kill_goal": classes.trial_kill_goal,
			"trial_lv_goal": classes.trial_lv_goal,
			"trial_min_sec": classes.trial_min_sec,
			"ult_unlocked": classes.ult_unlocked,
			"skill_cd": classes.skill_cd,
			"skill_max_cd": classes.skill_max_cd,
			"ult_cd": classes.ult_cd,
			"ult_max_cd": classes.ult_max_cd
		},
		"weapons": {
			"weapons": weapons.weapons.duplicate(true),
			"passives": weapons.passives.duplicate(true),
			"super_unlocked": weapons.super_unlocked.duplicate(true),
			"dual_synergies": weapons.dual_synergies.duplicate(true),
			"mutant_mode": weapons.mutant_mode,
			"mutant_bonus_dmg": weapons.mutant_bonus_dmg,
			"mutant_weapons": weapons.mutant_weapons.duplicate(true),
			"mutant_genes": weapons.mutant_genes.duplicate(true),
			"weapon_dmg_stats": weapons.weapon_dmg_stats.duplicate(true),
			"perks": weapons.perks.duplicate(true)
		}
	}
	var ks_node: Variant = _resolve_killstreak_node(main, player)
	if ks_node != null and ks_node is Object and (ks_node as Object).has_method("export_state"):
		snap_out["killstreak"] = (ks_node as Object).call("export_state")
	return snap_out

static func is_valid_snapshot(snap: Dictionary) -> bool:
	if snap.is_empty():
		return false
	if int(snap.get("snapshot_version", 0)) != SNAPSHOT_VERSION:
		return false
	if not (snap.get("player") is Dictionary and snap.get("classes") is Dictionary and snap.get("weapons") is Dictionary):
		return false
	var p: Dictionary = snap["player"]
	return float(p.get("hp", 0.0)) > 0.0 and int(p.get("level", 0)) >= 1

static func format_summary(snap: Dictionary) -> String:
	if not is_valid_snapshot(snap):
		return ""
	var diff_id: String = str(snap.get("difficulty_id", "easy"))
	var d_name: String = str(ZombieSpawner.get_diff_def(diff_id).get("name", diff_id))
	var secs: int = maxi(0, int(snap.get("elapsed_sec", 0.0)))
	var p: Dictionary = snap["player"]
	var lv: int = int(p.get("level", 1))
	var kills: int = int(p.get("kills", 0))
	return "%s · %02d:%02d · Lv.%d · %d击杀" % [d_name, int(secs / 60), secs % 60, lv, kills]

static func restore_into_systems(
	snap: Dictionary,
	player: SurvivorPlayer,
	spawner: ZombieSpawner,
	weapons: WeaponSystem,
	classes: ClassSystem,
	pets: PetSystem,
	main: Node = null
) -> bool:
	if not is_valid_snapshot(snap):
		return false

	var diff_id: String = str(snap.get("difficulty_id", "easy"))
	SaveManager.selected_difficulty = diff_id
	var saved_biome: String = str(snap.get("selected_biome", "wasteland"))
	SaveManager.selected_biome = str(StageBiomeSystem.get_biome(saved_biome).get("id", "wasteland"))
	SaveManager.equipped_chip = str(snap.get("equipped_chip", ""))
	SaveManager.equipped_pet = str(snap.get("equipped_pet", ""))
	var saved_arm_w: String = str(snap.get("equipped_weapon", ""))
	SaveManager.equipped_weapon = saved_arm_w if (saved_arm_w != "" and SaveManager.is_weapon_owned(saved_arm_w)) else ""
	SaveManager.active_affixes.clear()
	if snap.has("active_affixes") and typeof(snap["active_affixes"]) == TYPE_ARRAY:
		for a_var: Variant in (snap["active_affixes"] as Array):
			var aid: String = str(a_var)
			if aid != "" and not BountyAffixSystem.get_affix_def(aid).is_empty() and not SaveManager.active_affixes.has(aid):
				SaveManager.active_affixes.append(aid)

	var d_def: Dictionary = ZombieSpawner.get_diff_def(diff_id)
	spawner.configure_difficulty(diff_id)
	spawner.elapsed_sec = maxf(0.0, float(snap.get("elapsed_sec", 0.0)))
	spawner.loop_elapsed_sec = maxf(0.0, float(snap.get("loop_elapsed_sec", spawner.elapsed_sec)))
	spawner.endless_loop = maxi(1, int(snap.get("endless_loop", 1)))
	spawner.wave_index = maxi(1, int(snap.get("wave_index", 1)))
	spawner.player_advanced = bool(snap.get("player_advanced", false))
	spawner.adv_ramp_sec = maxf(0.0, float(snap.get("adv_ramp_sec", 0.0)))
	spawner.infected_awakened = bool(snap.get("infected_awakened", false))
	spawner.infected_ramp_sec = maxf(0.0, float(snap.get("infected_ramp_sec", 0.0)))
	spawner._boss1_triggered = bool(snap.get("boss1_triggered", false))
	spawner._boss2_triggered = bool(snap.get("boss2_triggered", false))
	spawner._final_boss_triggered = bool(snap.get("final_boss_triggered", false))

	# Restore chip and pet base hooks first, then overwrite exact runtime player stats
	player.apply_chip_bonuses(SaveManager.equipped_chip)
	if pets != null:
		pets.setup_pet(SaveManager.equipped_pet)
	player.xp_gain_mult = float(d_def["xp_mult"])

	var p: Dictionary = snap["player"]
	player.global_position = Vector2(float(p.get("pos_x", 0.0)), float(p.get("pos_y", 0.0)))
	player.max_hp = maxf(50.0, float(p.get("max_hp", 100.0)))
	player.hp = clampf(float(p.get("hp", player.max_hp)), 1.0, player.max_hp)
	player.move_speed = clampf(float(p.get("move_speed", player.move_speed)), 100.0, 420.0)
	player.blood_shield = maxf(0.0, float(p.get("blood_shield", 0.0)))
	player.damage_reduction = clampf(float(p.get("damage_reduction", 0.0)), 0.0, 0.75)
	player.kills = maxi(0, int(p.get("kills", 0)))
	player.xp = maxi(0, int(p.get("xp", 0)))
	player.xp_to_next = maxi(50, int(p.get("xp_to_next", 95)))
	player.level = maxi(1, int(p.get("level", 1)))
	player.infection = clampf(float(p.get("infection", 0.0)), 0.0, 100.0)
	player.dodge_chance = clampf(float(p.get("dodge_chance", 0.0)), 0.0, 0.60)
	player.damage_mult = maxf(0.5, float(p.get("damage_mult", 1.0)))
	player.lifesteal_ratio = clampf(float(p.get("lifesteal_ratio", 0.0)), 0.0, 0.50)
	player.hp_regen_per_sec = maxf(0.0, float(p.get("hp_regen_per_sec", 0.0)))
	player.base_crit_bonus = maxf(0.0, float(p.get("base_crit_bonus", 0.0)))
	player.class_cd_mult = clampf(float(p.get("class_cd_mult", 1.0)), 0.4, 1.5)
	player.active_class_id = str(p.get("active_class_id", ""))
	player.revives_left = maxi(0, int(p.get("revives_left", 0)))
	player.is_infected_class = bool(p.get("is_infected_class", false))
	player.rampage_count = maxi(0, int(p.get("rampage_count", 0)))
	player.drone_lv = maxi(0, int(p.get("drone_lv", 0)))
	player.mutant_regen_lv = maxi(0, int(p.get("mutant_regen_lv", 0)))
	player.alive = true
	if player.active_class_id != "":
		player.set_class_skin(player.active_class_id)
	player.stats_changed.emit()

	var w: Dictionary = snap["weapons"]
	if w.get("weapons") is Dictionary:
		for k_var: Variant in (w["weapons"] as Dictionary).keys():
			var ks: String = str(k_var)
			if weapons.weapons.has(ks):
				weapons.weapons[ks] = int((w["weapons"] as Dictionary)[k_var])
	if w.get("passives") is Dictionary:
		for k_var: Variant in (w["passives"] as Dictionary).keys():
			var ks: String = str(k_var)
			if weapons.passives.has(ks):
				weapons.passives[ks] = int((w["passives"] as Dictionary)[k_var])
	if w.get("super_unlocked") is Dictionary:
		for k_var: Variant in (w["super_unlocked"] as Dictionary).keys():
			var ks: String = str(k_var)
			if weapons.super_unlocked.has(ks):
				weapons.super_unlocked[ks] = bool((w["super_unlocked"] as Dictionary)[k_var])
	if w.get("dual_synergies") is Dictionary:
		for k_var: Variant in (w["dual_synergies"] as Dictionary).keys():
			var ks: String = str(k_var)
			if weapons.dual_synergies.has(ks):
				weapons.dual_synergies[ks] = bool((w["dual_synergies"] as Dictionary)[k_var])
	weapons.mutant_mode = bool(w.get("mutant_mode", false))
	weapons.mutant_bonus_dmg = maxf(0.0, float(w.get("mutant_bonus_dmg", 0.0)))
	if w.get("mutant_weapons") is Dictionary:
		for k_var: Variant in (w["mutant_weapons"] as Dictionary).keys():
			var ks: String = str(k_var)
			if weapons.mutant_weapons.has(ks):
				weapons.mutant_weapons[ks] = int((w["mutant_weapons"] as Dictionary)[k_var])
	if w.get("mutant_genes") is Dictionary:
		for k_var: Variant in (w["mutant_genes"] as Dictionary).keys():
			var ks: String = str(k_var)
			if weapons.mutant_genes.has(ks):
				weapons.mutant_genes[ks] = int((w["mutant_genes"] as Dictionary)[k_var])
	weapons.weapon_dmg_stats.clear()
	if w.get("weapon_dmg_stats") is Dictionary:
		for k_var: Variant in (w["weapon_dmg_stats"] as Dictionary).keys():
			weapons.weapon_dmg_stats[str(k_var)] = float((w["weapon_dmg_stats"] as Dictionary)[k_var])
	weapons.perks.clear()
	if w.get("perks") is Dictionary:
		for k_var: Variant in (w["perks"] as Dictionary).keys():
			weapons.perks[str(k_var)] = int((w["perks"] as Dictionary)[k_var])
	var arm_w: Dictionary = SaveManager.get_equipped_weapon_def()
	if not arm_w.is_empty():
		var ser_cid: String = str(snap.get("classes", {}).get("active_class", ""))
		if ser_cid == "":
			ser_cid = str(snap.get("classes", {}).get("selected_trial", ""))
		var ser_match: bool = ArmoryWeaponSystem.is_class_match(arm_w, ser_cid)
		weapons.configure_armory_weapon(arm_w, ser_match)
		player.set_held_weapon_override(str(arm_w.get("held_texture", "")), arm_w.get("accent_color", Color.WHITE) as Color)
	else:
		weapons.configure_armory_weapon({})
		player.set_held_weapon_override("", Color.WHITE)
	weapons.rebuild_attack_context()

	var c: Dictionary = snap["classes"]
	classes.selected_trial = str(c.get("selected_trial", ""))
	classes.active_class = str(c.get("active_class", ""))
	classes.trial_progress = maxi(0, int(c.get("trial_progress", 0)))
	classes.trial_goal = maxi(1, int(c.get("trial_goal", 480)))
	classes.trial_lv_goal = maxi(1, int(c.get("trial_lv_goal", 9)))
	if c.has("trial_kill_goal"):
		classes.trial_kill_goal = maxi(1, int(c.get("trial_kill_goal", 1400)))
	else:
		var legacy_def: Dictionary = classes.get_def(classes.selected_trial) if classes.selected_trial != "" else {}
		var legacy_raw_kg: int = int(legacy_def.get("kill_goal", 1400))
		var legacy_chip_m: float = 0.75 if SaveManager.equipped_chip == "o_trial" else 1.0
		classes.trial_kill_goal = maxi(1, int(roundf(float(legacy_raw_kg) * legacy_chip_m)))
	classes.trial_kill_count = clampi(int(c.get("trial_kill_count", 0)), 0, classes.trial_kill_goal)
	classes.trial_min_sec = maxf(0.0, float(c.get("trial_min_sec", 240.0)))
	classes.ult_unlocked = bool(c.get("ult_unlocked", false))
	classes.skill_cd = maxf(0.0, float(c.get("skill_cd", 0.0)))
	classes.skill_max_cd = maxf(1.0, float(c.get("skill_max_cd", classes.skill_max_cd)))
	classes.ult_cd = maxf(0.0, float(c.get("ult_cd", 0.0)))
	classes.ult_max_cd = maxf(1.0, float(c.get("ult_max_cd", classes.ult_max_cd)))
	if classes.selected_trial != "" and classes.active_class == "" and classes.has_method("_emit_trial_ui"):
		classes._emit_trial_ui()

	var boss_snap_var: Variant = snap.get("active_boss", {})
	if boss_snap_var is Dictionary and not (boss_snap_var as Dictionary).is_empty():
		var boss_snap: Dictionary = boss_snap_var as Dictionary
		if spawner.has_method("respawn_boss_from_snapshot"):
			spawner.call("respawn_boss_from_snapshot", boss_snap)
		else:
			if bool(boss_snap.get("is_mid_boss", false)):
				var b_tier: int = int(boss_snap.get("boss_tier", 1))
				if b_tier <= 1:
					spawner._boss1_triggered = false
				else:
					spawner._boss2_triggered = false
			else:
				spawner._final_boss_triggered = false

	var ks_node: Variant = _resolve_killstreak_node(main, player)
	if ks_node != null and ks_node is Object and (ks_node as Object).has_method("import_state"):
		if snap.has("killstreak") and snap["killstreak"] is Dictionary:
			(ks_node as Object).call("import_state", snap["killstreak"] as Dictionary)
		elif (ks_node as Object).has_method("reset_run"):
			(ks_node as Object).call("reset_run")

	return true

static func _resolve_killstreak_node(main: Node, player: SurvivorPlayer) -> Variant:
	if main != null:
		var ks: Variant = main.get("killstreak")
		if ks != null:
			return ks
	if player != null and player.get_parent() != null and player.get_parent().get_parent() != null:
		var ks2: Variant = player.get_parent().get_parent().get("killstreak")
		if ks2 != null:
			return ks2
	if player != null and player.is_inside_tree() and player.get_tree().current_scene != null:
		return player.get_tree().current_scene.get("killstreak")
	return null
