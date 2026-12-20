extends SceneTree
## V50.1 Full Wasteland Color-Grading Audit Runner
## Run locally: godot4 --headless -s tests/v50_1_audit_runner.gd

func _init() -> void:
	var fails: Array[String] = []
	if SaveManager.SAVE_VERSION != 9:
		fails.append("SAVE_VERSION mismatch: %d" % SaveManager.SAVE_VERSION)

	var key_checks: Array[Dictionary] = [
		{"path": "res://assets/ui/wasteland/gauge_bezel_rust.png", "w": 128, "h": 128, "alpha_corners": true},
		{"path": "res://assets/ui/wasteland/icon_ark_radio.png", "w": 96, "h": 96, "alpha_corners": true},
		{"path": "res://assets/ui/icon_perk_bio_blood_overflow.png", "w": 128, "h": 128, "alpha_corners": true},
		{"path": "res://assets/sprites/hero_base.png", "w": 144, "h": 144, "alpha_corners": true},
		{"path": "res://assets/sprites/z_boss_hive.png", "w": 224, "h": 224, "alpha_corners": true},
		{"path": "res://assets/sprites/props/prop_fuel_drum.png", "w": 128, "h": 128, "alpha_corners": true},
		{"path": "res://assets/sprites/pickup_xp_blue.png", "w": 64, "h": 64, "alpha_corners": true},
		{"path": "res://assets/sprites/pickup_xp_gold.png", "w": 80, "h": 80, "alpha_corners": true},
		{"path": "res://assets/sprites/pickup_xp_purple.png", "w": 72, "h": 72, "alpha_corners": true},
	]
	for chk: Dictionary in key_checks:
		var p: String = str(chk["path"])
		if not ResourceLoader.exists(p):
			fails.append("MISSING_ASSET: " + p)
			continue
		var tex: Texture2D = load(p) as Texture2D
		if tex == null:
			fails.append("LOAD_FAIL: " + p)
			continue
		var img: Image = tex.get_image()
		if img == null:
			continue
		if img.get_width() != int(chk["w"]) or img.get_height() != int(chk["h"]):
			fails.append("SIZE_MISMATCH %s: got %dx%d" % [p, img.get_width(), img.get_height()])
		if bool(chk["alpha_corners"]):
			var w: int = img.get_width() - 1
			var h: int = img.get_height() - 1
			var ca: float = img.get_pixel(0, 0).a + img.get_pixel(w, 0).a + img.get_pixel(0, h).a + img.get_pixel(w, h).a
			if ca > 0.01:
				fails.append("CORNER_NOT_TRANSPARENT: " + p)

	if not FileAccess.file_exists("res://tests/v50_1_manifest.json"):
		fails.append("MISSING_MANIFEST: res://tests/v50_1_manifest.json")

	if fails.is_empty():
		print("V50_1_AUDIT_PASS")
		quit(0)
	else:
		for f: String in fails:
			push_error(f)
		quit(1)
