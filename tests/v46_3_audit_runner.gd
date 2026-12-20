extends SceneTree

func _init() -> void:
	var errors: Array[String] = []
	var mg: String = FileAccess.get_file_as_string("res://scripts/main.gd")
	var sm: String = FileAccess.get_file_as_string("res://scripts/save_manager.gd")

	# 1. Outer frame padding & industrial metal textures inside milestones modal
	if not mg.contains("UiThemeHelper.apply_steel_panel(ms_panel, 46.0, 42.0)"):
		errors.append("ms_panel missing 46/42 steel padding")
	var ms_start_idx: int = mg.find("func _rebuild_milestones_modal() -> void:")
	var ms_end_idx: int = mg.find("func _refresh_difficulty_bar() -> void:")
	var ms_body: String = mg.substr(ms_start_idx, ms_end_idx - ms_start_idx)
	if ms_body.contains("_make_milestone_flat_style"):
		errors.append("milestones modal should NOT use flat StyleBoxFlat helper")
	for req_ms: String in [
		"UiThemeHelper.make_nine_slice(UiThemeHelper.TEX_PANEL_STEEL, 28.0, 24.0, 32.0, 26.0, card_tint)",
		"UiThemeHelper.apply_steel_button(tb, 16.0, 12.0",
		"Vector2(164.0, 60.0)",
		"Vector2(0.0, 110.0)",
		"UiThemeHelper.apply_steel_button(act_btn, 20.0, 14.0",
	]:
		if not ms_body.contains(req_ms):
			errors.append("milestones modal missing: " + req_ms)

	# 2. Zero emojis & no rainbow accent title
	if ms_body.contains("name_l.modulate = accent"):
		errors.append("milestones modal still uses rainbow accent title")
	for bad_e: String in ["🏆", "✕", "📊", "✨", "🐾", "📦", "🎖", "🪙"]:
		if ms_body.contains(bad_e):
			errors.append("milestones modal contains emoji: " + bad_e)

	# 3. Regressions (V46.2 _set_paused, SAVE_VERSION = 9)
	if not mg.contains("func _set_paused(p: bool) -> void:"):
		errors.append("regression: _set_paused missing")
	if mg.contains("get_tree().paused = true"):
		errors.append("regression: bare get_tree().paused = true found")
	if not sm.contains("const SAVE_VERSION: int = 9"):
		errors.append("SAVE_VERSION != 9")

	if errors.is_empty():
		print("V46.3 AUDIT PASS")
		quit(0)
	else:
		for e: String in errors:
			printerr("FAIL: " + e)
		quit(1)
