extends SceneTree

func _init() -> void:
	var errs: Array[String] = []

	var main_src: String = FileAccess.get_file_as_string("res://scripts/main.gd")
	if not main_src.contains("Deadzone Protocol · v49.3"):
		errs.append("Missing v49.3 version label in main.gd")
	var save_src: String = FileAccess.get_file_as_string("res://scripts/save_manager.gd")
	if not save_src.contains("const SAVE_VERSION: int = 9"):
		errs.append("SAVE_VERSION != 9")

	var expect: Dictionary = {
		"res://assets/sprites/pickup_xp_blue.png": Vector2i(64, 64),
		"res://assets/sprites/pickup_xp_purple.png": Vector2i(72, 72),
		"res://assets/sprites/pickup_xp_gold.png": Vector2i(80, 80),
		"res://assets/sprites/props/prop_fuel_drum.png": Vector2i(128, 128),
	}
	for p: String in expect.keys():
		if not ResourceLoader.exists(p):
			errs.append("Missing texture: " + p)
		else:
			var t: Texture2D = load(p) as Texture2D
			if t == null or t.get_size() != Vector2(expect[p]):
				errs.append("Size mismatch: " + p)

	if errs.size() > 0:
		for e: String in errs:
			printerr("FAIL: " + e)
		quit(1)
	else:
		print("PASS: V49.3 audit checks succeeded")
		quit(0)
