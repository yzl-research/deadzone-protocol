extends SceneTree

func _init() -> void:
	var errors: Array[String] = []
	var ut: String = FileAccess.get_file_as_string("res://scripts/ui_theme_helper.gd")
	var bm: String = FileAccess.get_file_as_string("res://scripts/bounty_modal_ui.gd")
	var mg: String = FileAccess.get_file_as_string("res://scripts/main.gd")
	var sm: String = FileAccess.get_file_as_string("res://scripts/save_manager.gd")

	# 1. UiThemeHelper semantic tokens + make_inner_slot_style
	for req_ut: String in [
		"const TEXT_TITLE: Color",
		"const TEXT_PRIMARY: Color",
		"const TEXT_SECONDARY: Color",
		"const TEXT_ACCENT: Color",
		"const TEXT_POSITIVE: Color",
		"const TEXT_DANGER: Color",
		"const TEXT_MUTED: Color",
		"static func make_inner_slot_style(",
	]:
		if not ut.contains(req_ut):
			errors.append("ui_theme_helper.gd missing: " + req_ut)

	# 2. Blueprint & lore modal uses make_inner_slot_style and UiThemeHelper.TEXT_*
	var cs: int = mg.find("func _rebuild_codex_modal_content() -> void:")
	var ce: int = mg.find("const _V22_ICON_OVERRIDES: Dictionary = {")
	var cb: String = mg.substr(cs, ce - cs)
	if not cb.contains("UiThemeHelper.make_inner_slot_style"):
		errors.append("codex modal missing make_inner_slot_style")
	if cb.contains("make_hud_panel_style"):
		errors.append("codex modal should not use heavy rivet make_hud_panel_style for inner cards")
	if not mg.contains("UiThemeHelper.apply_steel_panel(codex_panel, 46.0, 42.0)"):
		errors.append("codex_panel missing 46/42 steel padding")

	# 3. Bounty modal zero emojis, inner slots, 46/42 outer, visible disabled text
	for bad_e: String in ["📋", "🎯", "✨", "⚡", "✕"]:
		if bm.contains(bad_e):
			errors.append("bounty_modal_ui.gd contains emoji: " + bad_e)
	for req_bm: String in [
		"UiThemeHelper.apply_steel_panel(_panel, 46.0, 42.0)",
		"UiThemeHelper.make_inner_slot_style",
		"UiThemeHelper.TEXT_DANGER",
		"UiThemeHelper.TEXT_POSITIVE",
		"font_disabled_color",
	]:
		if not bm.contains(req_bm):
			errors.append("bounty_modal_ui.gd missing: " + req_bm)

	# 4. Achievements modal uses UiThemeHelper.TEXT_* tokens
	var ms_s: int = mg.find("func _rebuild_milestones_modal() -> void:")
	var ms_e: int = mg.find("func _refresh_difficulty_bar() -> void:")
	var ms_b: String = mg.substr(ms_s, ms_e - ms_s)
	if not ms_b.contains("UiThemeHelper.TEXT_PRIMARY"):
		errors.append("milestones modal missing UiThemeHelper.TEXT_PRIMARY")

	# 5. Version & regressions
	if not mg.contains("Deadzone Protocol · v47.0"):
		errors.append("version label not bumped to v47.0")
	if not mg.contains("func _set_paused(p: bool) -> void:"):
		errors.append("regression: _set_paused missing")
	if mg.contains("get_tree().paused = true"):
		errors.append("regression: bare get_tree().paused = true found")
	if not sm.contains("const SAVE_VERSION: int = 9"):
		errors.append("SAVE_VERSION != 9")

	if errors.is_empty():
		print("V47.0 AUDIT PASS")
		quit(0)
	else:
		for e: String in errors:
			printerr("FAIL: " + e)
		quit(1)
