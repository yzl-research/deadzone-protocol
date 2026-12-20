extends SceneTree

func _init() -> void:
	var errors: Array[String] = []
	if not FileAccess.file_exists("res://assets/ui/npc_dr_lin.png"):
		errors.append("Missing res://assets/ui/npc_dr_lin.png")
	var sm: String = FileAccess.get_file_as_string("res://scripts/save_manager.gd")
	var mg: String = FileAccess.get_file_as_string("res://scripts/main.gd")
	var cn: String = FileAccess.get_file_as_string("res://scripts/campaign_narrative.gd")
	if not sm.contains("const SAVE_VERSION: int = 9") or not sm.contains("var seen_chapter_intros: Array[String] = []"):
		errors.append("save_manager.gd missing SAVE_VERSION 9 / seen_chapter_intros")
	if not sm.contains("func has_seen_chapter_intro(") or not sm.contains("func mark_chapter_intro_seen("):
		errors.append("save_manager.gd missing intro helper methods")
	if CampaignNarrative.get_story_tabs_data().size() != 7:
		errors.append("Expected 7 story tabs (bg + 6 chapters)")
	var npc_dlg: Dictionary = CampaignNarrative.get_npc_intro_dialogue("highway", "bio")
	if str(npc_dlg.get("avatar", "")) != "res://assets/ui/npc_dr_lin.png":
		errors.append("NPC intro dialogue must use res://assets/ui/npc_dr_lin.png")
	if not mg.contains("menu_story_btn") or not mg.contains("func _open_story_modal("):
		errors.append("main.gd missing menu_story_btn / _open_story_modal")
	if not mg.contains("SaveManager.has_seen_chapter_intro(") or not mg.contains("SaveManager.mark_chapter_intro_seen("):
		errors.append("main.gd missing first-entry NPC dialogue gating")
	if mg.contains("tween_interval(3.2)"):
		errors.append("main.gd must NOT auto-dismiss briefing after 3.2s")
	if errors.is_empty():
		print("V41.0 AUDIT PASS: Dr. Lin NPC portrait, SaveManager V9, 7 story tabs, manual NPC briefing")
		quit(0)
	else:
		for e: String in errors:
			push_error("V41.0 AUDIT FAIL: " + e)
		quit(1)
