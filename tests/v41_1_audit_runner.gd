extends SceneTree

func _init() -> void:
	var errors: Array[String] = []
	var mg: String = FileAccess.get_file_as_string("res://scripts/main.gd")
	if not mg.contains("cfg_panel.offset_right = 380.0"):
		errors.append("cfg_panel.offset_right must be 380.0")
	if not mg.contains("menu_codex_btn.offset_left = -116.0") or not mg.contains("menu_codex_btn.offset_right = -16.0"):
		errors.append("menu_codex_btn offsets must be -116..-16")
	if not mg.contains("menu_settings_btn.offset_left = -224.0") or not mg.contains("menu_settings_btn.offset_right = -124.0"):
		errors.append("menu_settings_btn offsets must be -224..-124")
	if not mg.contains("menu_story_btn.offset_left = -332.0") or not mg.contains("menu_story_btn.offset_right = -232.0"):
		errors.append("menu_story_btn offsets must be -332..-232")
	if not mg.contains("if _briefing_overlay == null:") or not mg.contains("skip_btn.disabled = true") or not mg.contains("confirm_btn.disabled = true"):
		errors.append("finish_intro missing double-click reentry guard")
	if not FileAccess.file_exists("res://assets/ui/npc_dr_lin.png"):
		errors.append("Missing res://assets/ui/npc_dr_lin.png")
	if mg.contains("tween_interval(3.2)"):
		errors.append("main.gd must NOT auto-dismiss briefing after 3.2s")
	if errors.is_empty():
		print("V41.1 AUDIT PASS: top bar layout (8px gap, zero overlap) + finish_intro double-click guard")
		quit(0)
	else:
		for e: String in errors:
			push_error("V41.1 AUDIT FAIL: " + e)
		quit(1)
