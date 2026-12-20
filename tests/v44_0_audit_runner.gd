extends SceneTree

func _init() -> void:
	var errors: Array[String] = []
	var zu: String = FileAccess.get_file_as_string("res://scripts/zombie_unit.gd")
	var zs: String = FileAccess.get_file_as_string("res://scripts/zombie_spawner.gd")
	var bh: String = FileAccess.get_file_as_string("res://scripts/boss_hud_widget.gd")
	var vx: String = FileAccess.get_file_as_string("res://scripts/vfx_manager.gd")
	var mg: String = FileAccess.get_file_as_string("res://scripts/main.gd")
	var sm: String = FileAccess.get_file_as_string("res://scripts/save_manager.gd")
	for req_zu: String in ['"titan":', '"amalgam_overload":', "func trigger_vengeance_enrage(", "func get_telegraph_ratio(", "func get_telegraph_label(", "_phase_invuln_timer = 0.80", "star_pts"]:
		if not zu.contains(req_zu):
			errors.append("zombie_unit.gd missing " + req_zu)
	if not zs.contains("var secondary_boss: ZombieUnit = null") or not zs.contains("trigger_vengeance_enrage()"):
		errors.append("zombie_spawner.gd missing dual boss secondary_boss / vengeance enrage")
	for req_bh: String in ["_hp_ghost_bar", "mark_r", "func update_boss_telegraph(", "func update_secondary_boss("]:
		if not bh.contains(req_bh):
			errors.append("boss_hud_widget.gd missing " + req_bh)
	if not vx.contains("func trigger_boss_kill_slowmo(") or not vx.contains("func spawn_boss_kill_fountain("):
		errors.append("vfx_manager.gd missing kill slowmo / fountain")
	for req_mg: String in ["_trigger_boss_screen_flash", "trigger_boss_kill_slowmo(0.18)", "spawn_boss_kill_fountain(", "update_boss_telegraph(", "update_secondary_boss(", "Deadzone Protocol · v44.0"]:
		if not mg.contains(req_mg):
			errors.append("main.gd missing " + req_mg)
	# Regressions
	if not sm.contains("const SAVE_VERSION: int = 9"):
		errors.append("V43.1 regression: SAVE_VERSION must remain 9")
	if mg.contains("_refresh_menu_coins"):
		errors.append("V43.1 regression: dead call _refresh_menu_coins found")
	if not mg.contains("_refresh_talent_menu()"):
		errors.append("V43.1 regression: _refresh_talent_menu() missing")
	if not mg.contains("cfg_panel.offset_right = 380.0") or not mg.contains("menu_story_btn.offset_left = -332.0"):
		errors.append("V41.1 regression: top bar layout mismatch")
	for gid: String in ["highway", "city_tide", "biolab", "reactor", "titan_wall", "zero_hive"]:
		if not FileAccess.file_exists("res://assets/env/ground_%s.png" % gid):
			errors.append("V42.1 regression: missing ground_" + gid + ".png")
	var wp_idx: int = zs.find("var was_primary_boss: bool = (unit == active_boss)")
	var rs_idx: int = zs.find("active_boss = null", wp_idx if wp_idx >= 0 else 0)
	if wp_idx < 0 or rs_idx < wp_idx or not zs.contains("elif was_primary_boss:"):
		errors.append("V44.1 regression: was_primary_boss missing or placed after active_boss reassignment")
	if errors.is_empty():
		print("V44.0 AUDIT PASS: titan/overload AI, dual boss vengeance, ghost HP bar, phase ticks, kill slowmo")
		quit(0)
	else:
		for e: String in errors:
			push_error("V44.0 AUDIT FAIL: " + e)
		quit(1)
