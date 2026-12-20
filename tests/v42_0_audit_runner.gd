extends SceneTree

func _init() -> void:
	var errors: Array[String] = []
	var ground_ids: Array[String] = ["highway", "city_tide", "biolab", "reactor", "titan_wall", "zero_hive"]
	for gid: String in ground_ids:
		var g_path: String = "res://assets/env/ground_%s.png" % gid
		if not FileAccess.file_exists(g_path):
			errors.append("Missing ground texture: " + g_path)
	var sb: String = FileAccess.get_file_as_string("res://scripts/stage_biome_system.gd")
	var cn: String = FileAccess.get_file_as_string("res://scripts/campaign_narrative.gd")
	var mg: String = FileAccess.get_file_as_string("res://scripts/main.gd")
	for gid: String in ground_ids:
		if not sb.contains("res://assets/env/ground_%s.png" % gid):
			errors.append("stage_biome_system.gd missing ground_tex for " + gid)
	if not cn.contains("protocol_brief"):
		errors.append("campaign_narrative.gd missing protocol_brief for 2-step NPC intro")
	if not mg.contains("func _rebuild_biome_scenery(") or not mg.contains("var briefing_shown: bool = false"):
		errors.append("main.gd missing _rebuild_biome_scenery or briefing_shown same-frame guard")
	if not mg.contains("close_btn.custom_minimum_size = Vector2(220.0, 56.0)") or not mg.contains("close_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER"):
		errors.append("main.gd story modal close_btn not fixed (220x56 SHRINK_CENTER)")
	if not mg.contains('panel_steel.png", 46.0, 42.0, 42.0, 44.0'):
		errors.append("main.gd story modal panel_steel margins must be 46/42/42/44")
	var s_idx: int = mg.find("func _open_story_modal()")
	var e_idx: int = mg.find("func _close_story_modal()")
	if s_idx >= 0 and e_idx > s_idx:
		var story_sec: String = mg.substr(s_idx, e_idx - s_idx)
		for bad_emoji: String in ["📖", "🔒", "📄"]:
			if story_sec.contains(bad_emoji):
				errors.append("story modal still contains system emoji: " + bad_emoji)
	else:
		errors.append("Could not locate _open_story_modal.._close_story_modal bounds")
	if mg.contains("tween_interval(3.2)"):
		errors.append("main.gd must NOT auto-dismiss briefing after 3.2s")
	if not mg.contains("if _briefing_overlay == null:") or not mg.contains("skip_btn.disabled = true"):
		errors.append("V41.1 regression: finish_intro double-click guard missing")
	if not mg.contains("cfg_panel.offset_right = 380.0") or not mg.contains("menu_story_btn.offset_left = -332.0"):
		errors.append("V41.1 regression: main menu top bar layout mismatch")
	if not mg.contains("res://assets/ui/npc_dr_lin.png"):
		errors.append("V41.0 regression: missing Dr. Lin NPC portrait reference")
	if errors.is_empty():
		print("V42.0 AUDIT PASS: 6 chapter grounds + scenery rebuild + story modal fixed + 2-step NPC intro")
		quit(0)
	else:
		for e: String in errors:
			push_error("V42.0 AUDIT FAIL: " + e)
		quit(1)
