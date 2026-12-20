extends SceneTree

func _init() -> void:
	var errors: Array[String] = []
	var sb: String = FileAccess.get_file_as_string("res://scripts/status_badges.gd")
	var og: String = FileAccess.get_file_as_string("res://scripts/onboarding_guide.gd")
	var mg: String = FileAccess.get_file_as_string("res://scripts/main.gd")
	if not sb.contains("custom_minimum_size = Vector2(0.0, 118.0)"):
		errors.append("status_badges.gd custom_minimum_size width must be 0.0")
	if not sb.contains("maxf(0.0, w - 218.0)"):
		errors.append("status_badges.gd pill_x must be clamped >= 0.0")
	if not og.contains("if not is_inside_tree():") or not og.contains("_kill_tween()"):
		errors.append("onboarding_guide.gd missing is_inside_tree() / _kill_tween() guard")
	if not mg.contains('panel.has_meta("_modal_tween")') or not mg.contains('panel.set_meta("_modal_tween", tw)'):
		errors.append("main.gd _animate_modal_in missing _modal_tween anti-race guard")
	if not mg.contains("_settings_overlay.visible = false") or not mg.contains("_codex_overlay.visible = false"):
		errors.append("main.gd _open_main_menu missing defensive modal hiding")
	if errors.is_empty():
		print("V40.0 AUDIT PASS: status_badges, onboarding tween, modal tween, defensive menu cleanup")
		quit(0)
	else:
		for e: String in errors:
			push_error("V40.0 AUDIT FAIL: " + e)
		quit(1)
