extends SceneTree

func _init() -> void:
	var errors: Array[String] = []
	var mg: String = FileAccess.get_file_as_string("res://scripts/main.gd")
	var bh: String = FileAccess.get_file_as_string("res://scripts/boss_hud_widget.gd")
	var sb: String = FileAccess.get_file_as_string("res://scripts/status_badges.gd")
	var sm: String = FileAccess.get_file_as_string("res://scripts/save_manager.gd")

	# 1. Achievements modal 3-tab flat redesign, zero emojis, 156x58 btn
	for req_ms: String in [
		"_milestones_tab_id",
		"MilestoneTab_",
		"宠物图鉴",
		"收集里程碑",
		"生涯成就",
		"_make_milestone_flat_style",
		"Vector2(156.0, 58.0)",
		"Vector2(112.0, 48.0)",
	]:
		if not mg.contains(req_ms):
			errors.append("main.gd milestones missing: " + req_ms)
	if mg.contains("name_l.modulate = accent"):
		errors.append("main.gd milestones still contains rainbow name_l.modulate = accent")
	for bad_e: String in ["🏆 成就与图鉴里程碑", "🐾 职业宠物图鉴", "📦 宠物总收集里程碑", "🎖 生涯成就", "📊 图鉴收集：", "✨ 一键领取全部", "🪙 +%d币", "ms_close.text = \"✕ 关闭\""]:
		if mg.contains(bad_e):
			errors.append("main.gd milestones still contains emoji: " + bad_e)

	# 2. Endless loop upgrade alert card + L1/L2/L3+ colors
	for req_el: String in [
		"_show_endless_loop_card",
		"无尽第 %d 周目 · 过载升级",
		"Color(\"#ffa94d\")",
		"Color(\"#ff4f5e\")",
		"mode_tag_color",
	]:
		if not (mg.contains(req_el) or sb.contains(req_el)):
			errors.append("Endless loop alert missing: " + req_el)

	# 3. Boss cinematic intro + charge in + reset hooks
	for req_bi: String in [
		"_play_boss_intro_fx",
		"_reset_boss_intro_fx",
		"play_charge_in",
		"WARNING · 高危目标接近",
		"func _exit_tree() -> void:",
		"Deadzone Protocol · v46.0",
	]:
		if not (mg.contains(req_bi) or bh.contains(req_bi)):
			errors.append("Boss intro missing: " + req_bi)

	# 3b. V46.1 safety checks: layer 9, boss scale restore, paused fallback
	for req_s: String in [
		"_boss_intro_layer.layer = 9",
		"_boss_intro_unit = boss_unit",
		"_boss_intro_base_scale = boss_unit.scale",
		"_boss_intro_unit.scale = _boss_intro_base_scale",
		"func _set_paused(p: bool) -> void:",
		"if p and _boss_intro_layer != null and _boss_intro_layer.visible:\n\t\t_reset_boss_intro_fx()",
	]:
		if not mg.contains(req_s):
			errors.append("V46.1 safety missing: " + req_s)

	if mg.contains("get_tree().paused = true"):
		errors.append("V46.2 safety: found bare get_tree().paused = true outside _set_paused")

	# 4. Regressions
	if not sm.contains("const SAVE_VERSION: int = 9"):
		errors.append("SAVE_VERSION != 9")
	if mg.contains("_refresh_menu_coins"):
		errors.append("main.gd regression: _refresh_menu_coins")

	if errors.is_empty():
		print("V46.0 AUDIT PASS")
		quit(0)
	else:
		for e: String in errors:
			printerr("FAIL: " + e)
		quit(1)
