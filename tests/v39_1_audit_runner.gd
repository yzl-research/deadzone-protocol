extends SceneTree

func _init() -> void:
	var errors: Array[String] = []
	var te: String = FileAccess.get_file_as_string("res://scripts/tactical_event_system.gd")
	var mg: String = FileAccess.get_file_as_string("res://scripts/main.gd")
	if te.count("_hide_offscreen_arrow()") < 5:
		errors.append("tactical_event_system.gd must call _hide_offscreen_arrow() in all cleanup/empty paths")
	if not mg.contains("var any_modal_open: bool ="):
		errors.append("main.gd _dismiss_chapter_briefing missing modal/menu pause guard")
	if not mg.contains("var toast_w: float = minf(530.0, maxf(280.0, get_viewport_rect().size.x - 24.0))"):
		errors.append("main.gd missing dynamic radio toast width clamp")
	if errors.is_empty():
		print("V39.1 AUDIT PASS: arrow cleanup, briefing pause guard, dynamic radio width")
		quit(0)
	else:
		for e: String in errors:
			push_error("V39.1 AUDIT FAIL: " + e)
		quit(1)
