extends SceneTree

func _init() -> void:
	var errors: Array[String] = []

	# 1. PickupManager clamps xp, supply, runtime, and biome sync
	var pm: String = FileAccess.get_file_as_string("res://scripts/pickup_manager.gd")
	for req: String in ["active_biome_id", "clamp_all_active", "StageBiomeSystem.clamp_to_bounds(active_biome_id, pos", "StageBiomeSystem.clamp_to_bounds(active_biome_id, pos + Vector2"]:
		if not pm.contains(req):
			errors.append("pickup_manager.gd missing: " + req)

	# 2. BiomeHazardSystem clamps beacon/hazard spawns and artillery strikes
	var bh: String = FileAccess.get_file_as_string("res://scripts/biome_hazard_system.gd")
	if bh.count("StageBiomeSystem.clamp_to_bounds(_biome_id") < 4:
		errors.append("biome_hazard_system.gd expected >= 4 clamp_to_bounds calls")

	# 3. TacticalEventSystem main + black_box chips + pressure_valve A/B all >= 60.0
	var te: String = FileAccess.get_file_as_string("res://scripts/tactical_event_system.gd")
	if not te.contains("clamp_to_bounds(_biome_id, c_raw, 60.0)"):
		errors.append("tactical_event_system.gd chips margin != 60.0")
	if not te.contains("clamp_to_bounds(_biome_id, va_raw, 60.0)"):
		errors.append("tactical_event_system.gd valve A margin != 60.0")
	if not te.contains("clamp_to_bounds(_biome_id, vb_raw, 60.0)"):
		errors.append("tactical_event_system.gd valve B margin != 60.0")

	# 4. main.gd all 3 airdrop spawns + active clamp + pickup radius 82 + edge hide + serums + elite drops
	var mg: String = FileAccess.get_file_as_string("res://scripts/main.gd")
	for req_m: String in [
		"pickups.active_biome_id = _active_biome_id",
		"pickups.clamp_all_active()",
		"StageBiomeSystem.clamp_to_bounds(_active_biome_id, player.global_position + Vector2(130.0, -40.0), 60.0)",
		"StageBiomeSystem.clamp_to_bounds(_active_biome_id, player.global_position + Vector2.from_angle(ang) * randf_range(380.0, 520.0), 60.0)",
		"StageBiomeSystem.clamp_to_bounds(_active_biome_id, player.global_position + Vector2.from_angle(randf() * TAU) * 140.0, 60.0)",
		"if dist < 82.0:",
		"if on_screen or delta_w.length() < 88.0:",
	]:
		if not mg.contains(req_m):
			errors.append("main.gd missing: " + req_m)

	# 5. V45.1 regressions
	var sp_block: String = "\tif spawner != null:\n\t\tspawner.active_biome_id = _active_biome_id\n\t\tspawner.biome_hp_mult = float(b.get(\"enemy_hp_mult\", 1.0))\n\t\tspawner.biome_spd_mult = float(b.get(\"enemy_spd_mult\", 1.0))"
	if not mg.contains(sp_block):
		errors.append("main.gd regression: V45.1 spawner block broken")
	var sm: String = FileAccess.get_file_as_string("res://scripts/save_manager.gd")
	if not sm.contains("const SAVE_VERSION: int = 9"):
		errors.append("save_manager.gd SAVE_VERSION != 9")

	if errors.is_empty():
		print("V45.2 AUDIT PASS")
		quit(0)
	else:
		for e: String in errors:
			printerr("FAIL: " + e)
		quit(1)
