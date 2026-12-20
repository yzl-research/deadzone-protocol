extends SceneTree

func _init() -> void:
	var errors: Array[String] = []
	var mg: String = FileAccess.get_file_as_string("res://scripts/main.gd")
	if not mg.contains("(ch as Button).disabled = false"):
		errors.append("main.gd _show_infected_ending_picker must reset disabled = false on reopen")
	if not mg.contains("_radio_toast_panel.offset_bottom = 248.0 + cur_h"):
		errors.append("main.gd _on_boss_spawned must shift visible radio toast and sync offset_bottom")
	if not mg.contains("_radio_toast_panel.offset_bottom = target_top + toast_h"):
		errors.append("main.gd _show_radio_toast must sync offset_bottom with target_top")
	if not mg.contains("_radio_toast_panel.offset_bottom = 224.0"):
		errors.append("main.gd _hide_radio_toast must reset offset_top/offset_bottom")
	if errors.is_empty():
		print("V39.3 AUDIT PASS: ending button reset + boss HUD radio offset sync")
		quit(0)
	else:
		for e: String in errors:
			push_error("V39.3 AUDIT FAIL: " + e)
		quit(1)
