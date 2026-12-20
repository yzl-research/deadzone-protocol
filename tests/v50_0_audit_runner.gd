extends SceneTree
## V50.0 Wasteland Unification & Slimming Audit Runner
## Run locally: godot4 --headless -s tests/v50_0_audit_runner.gd

func _init() -> void:
	var fails: Array[String] = []
	var perk_icons: Array[String] = [
		"res://assets/ui/icon_perk_bio_blood_overflow.png",
		"res://assets/ui/icon_perk_bio_crimson_cleave.png",
		"res://assets/ui/icon_perk_bio_gore_nova.png",
		"res://assets/ui/icon_perk_demo_chain_detonate.png",
		"res://assets/ui/icon_perk_demo_rune_matrix.png",
		"res://assets/ui/icon_perk_demo_thermo_stack.png",
		"res://assets/ui/icon_perk_mech_arc_inherit.png",
		"res://assets/ui/icon_perk_mech_field_overclock.png",
		"res://assets/ui/icon_perk_mech_perma_turret.png",
		"res://assets/ui/icon_perk_phantom_crit_ricochet.png",
		"res://assets/ui/icon_perk_phantom_exec_mark.png",
		"res://assets/ui/icon_perk_phantom_far_snipe.png",
		"res://assets/ui/icon_perk_uni_momentum.png",
		"res://assets/ui/icon_perk_uni_ricochet.png",
		"res://assets/ui/icon_perk_uni_split.png",
	]
	for p: String in perk_icons:
		if not ResourceLoader.exists(p):
			fails.append("MISSING_PERK: " + p)

	var vfx_paths: Array[String] = [
		"res://assets/vfx/vfx_frost_nova.png",
		"res://assets/vfx/vfx_plasma_orb.png",
		"res://assets/vfx/vfx_demo_rune.png",
		"res://assets/vfx/vfx_melee_slash.png",
		"res://assets/vfx/vfx_spell_pulse.png",
	]
	for p: String in vfx_paths:
		if not ResourceLoader.exists(p):
			fails.append("MISSING_VFX: " + p)

	var hd_chars: Array[String] = [
		"res://assets/sprites/hero_base.png",
		"res://assets/sprites/hero_base_walk4.png",
		"res://assets/sprites/hero_infected.png",
		"res://assets/sprites/z_walker.png",
		"res://assets/sprites/z_walker_walk4.png",
		"res://assets/sprites/z_stalker.png",
		"res://assets/sprites/z_spitter.png",
		"res://assets/sprites/z_bloater.png",
		"res://assets/sprites/z_runner.png",
		"res://assets/sprites/z_brute.png",
		"res://assets/sprites/z_shield.png",
		"res://assets/sprites/z_boss_tyrant.png",
		"res://assets/sprites/z_boss_hive.png",
	]
	for p: String in hd_chars:
		if not ResourceLoader.exists(p):
			fails.append("MISSING_HD_CHAR: " + p)

	var removed: Array[String] = [
		"res://assets/ui/icon_arc.png",
		"res://assets/ui/icon_saw.png",
		"res://assets/ui/tactical/btn_steel.png",
		"res://assets/ui/tactical/panel_steel.png",
		"res://assets/sprites/boss_amalgam_idle.png",
		"res://assets/sprites/boss_tyrant_idle.png",
		"res://assets/sprites/boss_titan_idle.png",
		"res://assets/sprites/zombie_walker_walk.png",
		"res://assets/sprites/monster_ghoul_idle.png",
		"res://assets/sprites/survivor_idle.png",
	]
	for p: String in removed:
		if FileAccess.file_exists(p):
			fails.append("STILL_EXISTS: " + p)

	if fails.is_empty():
		print("V50_0_AUDIT_PASS")
		quit(0)
	else:
		for f: String in fails:
			push_error(f)
		quit(1)
