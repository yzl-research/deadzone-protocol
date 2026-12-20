extends SceneTree

func _init() -> void:
	var errs: Array[String] = []

	# 1. Version & Save Version checks
	var main_src: String = FileAccess.get_file_as_string("res://scripts/main.gd")
	if not main_src.contains("Deadzone Protocol · v49.2"):
		errs.append("Missing v49.2 version label in main.gd")
	var save_src: String = FileAccess.get_file_as_string("res://scripts/save_manager.gd")
	if not save_src.contains("const SAVE_VERSION: int = 9"):
		errs.append("SAVE_VERSION != 9")

	# 2. All 8 new props exist in res://assets/sprites/props/
	for pname: String in [
		"prop_aura_serum.png", "prop_aura_medkit.png", "prop_aura_magnet.png",
		"prop_blackbox.png", "prop_valve_plate.png", "prop_fuel_drum.png",
		"prop_beacon_lamp.png", "prop_emp_tower.png",
	]:
		var pp: String = "res://assets/sprites/props/" + pname
		if not ResourceLoader.exists(pp):
			errs.append("Missing prop texture: " + pp)

	# 3. Verify script integrations
	var pm_src: String = FileAccess.get_file_as_string("res://scripts/pickup_manager.gd")
	if not pm_src.contains("prop_aura_serum.png") or not pm_src.contains("prop_aura_medkit.png") or not pm_src.contains("prop_aura_magnet.png"):
		errs.append("pickup_manager.gd missing prop_aura_* integration")

	var te_src: String = FileAccess.get_file_as_string("res://scripts/tactical_event_system.gd")
	if not te_src.contains("prop_blackbox.png") or not te_src.contains("prop_valve_plate.png") or not te_src.contains("prop_beacon_lamp.png"):
		errs.append("tactical_event_system.gd missing prop_* integration")

	var bh_src: String = FileAccess.get_file_as_string("res://scripts/biome_hazard_system.gd")
	if not bh_src.contains("prop_fuel_drum.png") or not bh_src.contains("prop_beacon_lamp.png") or not bh_src.contains("prop_emp_tower.png"):
		errs.append("biome_hazard_system.gd missing prop_* integration")

	if errs.size() > 0:
		for e: String in errs:
			printerr("FAIL: " + e)
		quit(1)
	else:
		print("PASS: V49.2 audit checks succeeded")
		quit(0)
