extends SceneTree

func _init() -> void:
	var errors: Array[String] = []
	var te: String = FileAccess.get_file_as_string("res://scripts/tactical_event_system.gd")
	var mg: String = FileAccess.get_file_as_string("res://scripts/main.gd")
	if not te.contains("_arrow_layer.layer = 8"):
		errors.append("tactical_event_system.gd _arrow_layer.layer must be 8")
	if not mg.contains("offset_top = 248.0") or not mg.contains("max_lines_visible = 3"):
		errors.append("main.gd radio toast missing boss-bar clearance or max_lines_visible")
	if not mg.contains("func _hide_radio_toast()"):
		errors.append("main.gd missing _hide_radio_toast()")
	if mg.count("_hide_radio_toast()") < 3:
		errors.append("main.gd must call _hide_radio_toast() in _open_main_menu and _finish_run")
	if not mg.contains("func _dismiss_chapter_briefing(resume_tree: bool = true) -> bool:"):
		errors.append("main.gd _dismiss_chapter_briefing must return bool")
	if not mg.contains("btn_purify.disabled = true") or not mg.contains("btn_throne.disabled = true"):
		errors.append("main.gd infected ending picker missing double-click disable guard")
	if errors.is_empty():
		print("V39.2 AUDIT PASS: layer 8, toast clearance, lifecycle hide, briefing bool guard, double-click lock")
		quit(0)
	else:
		for e: String in errors:
			push_error("V39.2 AUDIT FAIL: " + e)
		quit(1)
