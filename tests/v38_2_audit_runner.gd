extends SceneTree

func _init() -> void:
	var src: String = FileAccess.get_file_as_string("res://scripts/zombie_spawner.gd")
	var errors: Array[String] = []
	if not src.contains("if active_boss != null and is_instance_valid(active_boss) and active_boss.active:"):
		errors.append("Missing zero_hive spawn_mid_boss reentry guard")
	if not src.contains("and _boss_rush_stage < 3 and active_boss == null:"):
		errors.append("Missing _on_zombie_killed active_boss == null guard")
	if StageBiomeSystem.get_all_biomes().size() != 6:
		errors.append("Expected 6 chapters")
	if StageBiomeSystem.normalize_id("wasteland") != "highway":
		errors.append("Legacy wasteland must normalize to highway")
	if errors.is_empty():
		print("V38.2 AUDIT PASS: zero_hive reentry guard + 6 chapters")
		quit(0)
	else:
		for e: String in errors:
			push_error("V38.2 AUDIT FAIL: " + e)
		quit(1)
