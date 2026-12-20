extends SceneTree

func _init() -> void:
	var errs: Array[String] = []

	# 1. Version & Save Version checks
	var main_src: String = FileAccess.get_file_as_string("res://scripts/main.gd")
	if not main_src.contains("Deadzone Protocol · v49.1"):
		errs.append("Missing v49.1 version label in main.gd")
	var save_src: String = FileAccess.get_file_as_string("res://scripts/save_manager.gd")
	if not save_src.contains("const SAVE_VERSION: int = 9"):
		errs.append("SAVE_VERSION != 9")

	# 2. Deleted unused pixel icons must not exist
	for dead_p: String in ["res://assets/ui/icon_agility.png", "res://assets/ui/icon_drone.png"]:
		if FileAccess.file_exists(dead_p):
			errs.append("Unused pixel icon still exists: " + dead_p)

	# 3. 5 upgraded sprites exist and have expected sizes
	var sprite_expect: Dictionary = {
		"res://assets/sprites/turret_head.png": Vector2i(64, 48),
		"res://assets/sprites/saw_plasma.png": Vector2i(56, 56),
		"res://assets/sprites/blade_scythe.png": Vector2i(56, 56),
		"res://assets/sprites/missile.png": Vector2i(96, 48),
		"res://assets/sprites/rocket_thermo.png": Vector2i(56, 28),
	}
	for p: String in sprite_expect.keys():
		if not ResourceLoader.exists(p):
			errs.append("Missing sprite: " + p)
		else:
			var t: Texture2D = load(p) as Texture2D
			if t == null or t.get_size() != Vector2(sprite_expect[p]):
				errs.append("Unexpected sprite size: " + p)

	# 4. 9 upgraded UI icons are all 128x128
	for name: String in [
		"icon_magnet.png", "icon_greed.png", "icon_drop.png",
		"icon_vitality.png", "icon_mutation.png", "icon_reroll.png",
		"icon_revive.png", "icon_firepower.png", "icon_overclock.png",
	]:
		var ip: String = "res://assets/ui/" + name
		if not ResourceLoader.exists(ip):
			errs.append("Missing UI icon: " + ip)
		else:
			var ti: Texture2D = load(ip) as Texture2D
			if ti == null or ti.get_size() != Vector2(128.0, 128.0):
				errs.append("UI icon not 128x128: " + ip)

	# 5. status_badges.gd V49.0 P3 closures
	var sb_src: String = FileAccess.get_file_as_string("res://scripts/status_badges.gd")
	if not sb_src.contains("draw_style_box(_panel_style"):
		errs.append("status_badges.gd missing 9-slice draw_style_box")
	if not sb_src.contains("get_string_size(kills_str"):
		errs.append("status_badges.gd missing dynamic kill dot sizing")

	if errs.size() > 0:
		for e: String in errs:
			printerr("FAIL: " + e)
		quit(1)
	else:
		print("PASS: V49.1 audit checks succeeded")
		quit(0)
