extends SceneTree

func _init() -> void:
	var errors: Array[String] = []
	var mg: String = FileAccess.get_file_as_string("res://scripts/main.gd")
	var te: String = FileAccess.get_file_as_string("res://scripts/tactical_event_system.gd")
	var bh: String = FileAccess.get_file_as_string("res://scripts/biome_hazard_system.gd")
	if not mg.contains("CampaignNarrative.get_class_dossier("):
		errors.append("main.gd must call CampaignNarrative.get_class_dossier()")
	if not mg.contains("SaveManager.collected_lore"):
		errors.append("main.gd must read SaveManager.collected_lore")
	if not mg.contains("SaveManager.unlocked_endings"):
		errors.append("main.gd must read SaveManager.unlocked_endings")
	if not mg.contains("RadioToastPanel") or not mg.contains("visible_ratio"):
		errors.append("main.gd missing steel panel radio toast / typewriter")
	if not mg.contains("ChapterBriefingOverlay") or not mg.contains("_dismiss_chapter_briefing"):
		errors.append("main.gd missing chapter briefing overlay / safe cleanup")
	if not te.contains("TacticalEventIndicator") or not te.contains("_update_offscreen_arrow"):
		errors.append("tactical_event_system.gd missing offscreen direction arrow")
	if not bh.contains("空投信标") or not bh.contains("EMP导能塔"):
		errors.append("biome_hazard_system.gd missing world nameplates")
	if CampaignNarrative.get_lore_catalog().size() != 10:
		errors.append("Expected 10 lore catalog entries")
	if CampaignNarrative.get_all_ending_ids().size() != 6:
		errors.append("Expected 6 endings")
	if errors.is_empty():
		print("V39.0 AUDIT PASS: briefing, tactical radio, offscreen arrows, lore & ending wall")
		quit(0)
	else:
		for e: String in errors:
			push_error("V39.0 AUDIT FAIL: " + e)
		quit(1)
