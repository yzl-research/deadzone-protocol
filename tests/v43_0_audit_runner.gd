extends SceneTree

func _init() -> void:
	var errors: Array[String] = []
	var sm: String = FileAccess.get_file_as_string("res://scripts/save_manager.gd")
	var pl: String = FileAccess.get_file_as_string("res://scripts/survivor_player.gd")
	var mg: String = FileAccess.get_file_as_string("res://scripts/main.gd")
	if not sm.contains("const SAVE_VERSION: int = 9"):
		errors.append("SAVE_VERSION must remain 9")
	for fld: String in ["var dev_mode_enabled: bool = false", "var dev_unlock_all: bool = false", "var dev_god_mode: bool = false"]:
		if not sm.contains(fld):
			errors.append("save_manager.gd missing " + fld)
	for fn_name: String in ["func is_infected_accessible(", "func is_lore_accessible(", "func is_ending_accessible(", "func dev_reset_chapter_intros(", "func dev_add_scrap_coins("]:
		if not sm.contains(fn_name):
			errors.append("save_manager.gd missing " + fn_name)
	if not pl.contains("if SaveManager.dev_god_mode:"):
		errors.append("survivor_player.gd missing dev_god_mode guard in take_damage")
	for req: String in ["func _open_dev_modal(", "func _unhandled_key_input(", "KEY_F9", "SettingsVersionLabel", "_dev_ver_tap_count >= 5", "[DEV]", "func _dev_skip_to_boss(", "SaveManager.is_infected_accessible()", "SaveManager.is_lore_accessible(", "SaveManager.is_ending_accessible(", "dev_reset_chapter_intros()", "dev_add_scrap_coins(10000)"]:
		if not mg.contains(req):
			errors.append("main.gd missing " + req)
	if not mg.contains("cfg_panel.offset_right = 380.0") or not mg.contains("menu_story_btn.offset_left = -332.0"):
		errors.append("V41.1 regression: top bar layout mismatch")
	if not mg.contains('panel_steel.png", 46.0, 42.0, 42.0, 44.0'):
		errors.append("V42.1 regression: story modal margins mismatch")
	var ground_ids: Array[String] = ["highway", "city_tide", "biolab", "reactor", "titan_wall", "zero_hive"]
	for gid: String in ground_ids:
		if not FileAccess.file_exists("res://assets/env/ground_%s.png" % gid):
			errors.append("V42.1 regression: missing ground_" + gid + ".png")
	if mg.contains("_refresh_menu_coins"):
		errors.append("V43.1 regression: dead call _refresh_menu_coins must not exist")
	if not mg.contains("_refresh_talent_menu()"):
		errors.append("V43.1 regression: _refresh_talent_menu() missing")
	if errors.is_empty():
		print("V43.0 AUDIT PASS: Dev Mode non-destructive flags, god mode, boss skip, story/codex/infected hooks")
		quit(0)
	else:
		for e: String in errors:
			push_error("V43.0 AUDIT FAIL: " + e)
		quit(1)
