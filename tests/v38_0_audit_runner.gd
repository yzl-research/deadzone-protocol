extends SceneTree

func _init() -> void:
	var errors: Array[String] = []
	var biomes: Array[Dictionary] = StageBiomeSystem.get_all_biomes()
	if biomes.size() != 6:
		errors.append("Expected 6 chapters, got %d" % biomes.size())
	if StageBiomeSystem.normalize_id("wasteland") != "highway":
		errors.append("Legacy wasteland must normalize to highway")
	var expected_ids: Array[String] = ["highway", "city_tide", "biolab", "reactor", "titan_wall", "zero_hive"]
	for i: int in range(expected_ids.size()):
		if str(biomes[i].get("id", "")) != expected_ids[i]:
			errors.append("Chapter %d expected %s" % [i + 1, expected_ids[i]])
	for cls_id: String in ["bio", "demo", "mech", "phantom", "infected"]:
		for node_key: String in ["ch1_open", "ch3_b3", "ch5_twist", "ch6_finale"]:
			var line: String = CampaignNarrative.get_dialogue_by_class(node_key, cls_id)
			if line.strip_edges() == "":
				errors.append("Missing dialogue %s/%s" % [node_key, cls_id])
	for ending_id: String in ["bio", "demo", "mech", "phantom", "infected_purify", "infected_throne"]:
		var ed: Dictionary = CampaignNarrative.get_ending_def(ending_id)
		if str(ed.get("title", "")) == "":
			errors.append("Missing ending %s" % ending_id)
	if TacticalEventSystem.EVENT_DEFS.size() < 4:
		errors.append("Expected >= 4 tactical events")
	if errors.is_empty():
		print("V38.0 AUDIT PASS: 6 chapters, 20 dialogues, 6 endings, 4 tactical events")
		quit(0)
	else:
		for e: String in errors:
			push_error("V38.0 AUDIT FAIL: " + e)
		quit(1)
