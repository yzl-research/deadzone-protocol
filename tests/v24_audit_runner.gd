extends Node

var _passed: int = 0
var _failed: int = 0

func _check(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		printerr("[V24 AUDIT FAIL] " + msg)

func _ready() -> void:
	var specs: Array = [
		["res://assets/sprites/blade_crescent.png", 96],
		["res://assets/sprites/drone_std.png", 96],
		["res://assets/sprites/saw_blade.png", 96],
		["res://assets/sprites/turret_base.png", 128],
		["res://assets/sprites/molotov_bottle.png", 96],
		["res://assets/sprites/pickup_xp_blue.png", 64],
		["res://assets/sprites/pickup_xp_purple.png", 72],
		["res://assets/sprites/pickup_xp_gold.png", 80],
	]

	for entry: Variant in specs:
		var pair: Array = entry as Array
		var path: String = str(pair[0])
		var min_sz: int = int(pair[1])
		_check(ResourceLoader.exists(path), "exists: " + path)
		var tex: Texture2D = load(path) as Texture2D
		_check(tex != null, "loaded Texture2D: " + path)
		if tex != null:
			_check(tex.get_width() >= min_sz and tex.get_height() >= min_sz, "%s size >= %d (got %dx%d)" % [path, min_sz, tex.get_width(), tex.get_height()])
			var img: Image = tex.get_image()
			_check(img != null and not img.is_empty(), "image readable: " + path)
			if img != null and not img.is_empty():
				var w: int = img.get_width()
				var h: int = img.get_height()
				var corners_ok: bool = (
					img.get_pixel(0, 0).a < 0.05
					and img.get_pixel(w - 1, 0).a < 0.05
					and img.get_pixel(0, h - 1).a < 0.05
					and img.get_pixel(w - 1, h - 1).a < 0.05
				)
				_check(corners_ok, "transparent corners (no white box): " + path)

	# Verify scale calibration present in weapon_system.gd & pickup_manager.gd
	var ws_txt: String = FileAccess.get_file_as_string("res://scripts/weapon_system.gd")
	_check(ws_txt.contains("var saw_sc: float = 1.0 if sup else 0.52"), "weapon_system calibrates saw_blade scale")
	_check(ws_txt.contains("var base_sc: float = 1.0 if sup else 0.52"), "weapon_system calibrates blade_crescent scale")
	_check(ws_txt.contains("var m_base: float = 1.0 if bool(mf[\"super\"]) else 0.36"), "weapon_system calibrates molotov_bottle scale")

	var pm_txt: String = FileAccess.get_file_as_string("res://scripts/pickup_manager.gd")
	_check(pm_txt.contains("draw_texture_rect(tex, Rect2(pos - Vector2(xp_sz * 0.5, xp_sz * 0.5), Vector2(xp_sz, xp_sz)), false)"), "pickup_manager calibrates XP crystal draw size")

	print("[V24 AUDIT] passed=%d failed=%d" % [_passed, _failed])
	get_tree().quit(0 if _failed == 0 else 1)
