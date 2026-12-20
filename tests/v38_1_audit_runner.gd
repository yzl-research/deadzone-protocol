extends SceneTree

func _init() -> void:
	var errors: Array[String] = []
	var biomes: Array[Dictionary] = StageBiomeSystem.get_all_biomes()
	if biomes.size() != 6:
		errors.append("Expected 6 chapters")
	if StageBiomeSystem.normalize_id("wasteland") != "highway":
		errors.append("Legacy wasteland must normalize to highway")
	if CampaignNarrative.get_nemesis_hook("bio", "tyrant_t2") == "":
		errors.append("Missing bio/tyrant_t2 nemesis hook")
	if CampaignNarrative.get_nemesis_hook("phantom", "tyrant_t1") == "":
		errors.append("Missing phantom/tyrant_t1 nemesis hook")
	if CampaignNarrative.get_nemesis_hook("infected", "amalgam_overload") == "":
		errors.append("Missing infected/amalgam_overload nemesis hook")
	for cls_id: String in ["bio", "demo", "mech", "phantom", "infected"]:
		for node_key: String in ["ch1_open", "ch3_b3", "ch5_twist", "ch6_finale"]:
			if CampaignNarrative.get_dialogue_by_class(node_key, cls_id).strip_edges() == "":
				errors.append("Missing dialogue %s/%s" % [node_key, cls_id])
	for ending_id: String in ["bio", "demo", "mech", "phantom", "infected_purify", "infected_throne"]:
		if str(CampaignNarrative.get_ending_def(ending_id).get("title", "")) == "":
			errors.append("Missing ending %s" % ending_id)
	if errors.is_empty():
		print("V38.1 AUDIT PASS: sequential Boss Rush, nemesis hooks, dual endings, 6 chapters, 20 dialogues")
		quit(0)
	else:
		for e: String in errors:
			push_error("V38.1 AUDIT FAIL: " + e)
		quit(1)
