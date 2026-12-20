extends SceneTree

var _passed: int = 0
var _failed: int = 0

func _check(cond: bool, label: String) -> void:
	if cond:
		_passed += 1
		print("[PASS] " + label)
	else:
		_failed += 1
		push_error("[FAIL] " + label)

func _read_text(path: String) -> String:
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var s: String = f.get_as_text()
	f.close()
	return s

func _initialize() -> void:
	var main_src: String = _read_text("res://scripts/main.gd")
	var theme_src: String = _read_text("res://scripts/ui_theme_helper.gd")
	var status_src: String = _read_text("res://scripts/status_badges.gd")
	var save_src: String = _read_text("res://scripts/save_manager.gd")

	_check(main_src.contains('"Deadzone Protocol · v48.3"'), "Version updated to v48.3")
	_check(save_src.contains("const SAVE_VERSION: int = 9"), "SAVE_VERSION == 9 preserved")
	_check(main_src.count("get_tree().paused = true") == 0, "0 bare get_tree().paused = true in main.gd")

	# 1. status_badges.gd fully warm charcoal / old iron
	_check(not status_src.contains("Color(0.92, 0.96, 1.0, 0.96)"), "status_badges zero cool tint on telemetry box")
	_check(not status_src.contains('Color("#15202b")'), "status_badges zero cold HP ring bg")
	_check(not status_src.contains("Color(0.06, 0.09, 0.14, 0.92)"), "status_badges zero cold Lv ring bg")
	_check(not status_src.contains("Color(0.18, 0.25, 0.35, 0.9)"), "status_badges zero cold Lv track")
	_check(not status_src.contains("Color(0.06, 0.08, 0.12, 0.90)"), "status_badges zero cold fallback bg")
	_check(status_src.contains('Color("#1c1714")'), "status_badges warm HP ring bg")
	_check(status_src.contains("draw_texture_rect(_tex_panel_steel, pill_rect, false, Color.WHITE)"), "status_badges neutral Color.WHITE telemetry draw")

	# 2. Unused decorative PNGs removed cleanly
	_check(not FileAccess.file_exists("res://assets/ui/wasteland/hazard_corner.png"), "Unused hazard_corner.png removed")
	_check(not FileAccess.file_exists("res://assets/ui/wasteland/grime_tile.png"), "Unused grime_tile.png removed")
	_check(not theme_src.contains("TEX_HAZARD_CORNER"), "Unused TEX_HAZARD_CORNER removed")
	_check(not theme_src.contains("TEX_GRIME_TILE"), "Unused TEX_GRIME_TILE removed")

	# 3. ZERO old sci-fi texture references
	for ot: String in ["panel_steel.png", "btn_steel.png", "btn_deploy_red.png", "btn_arrow_steel.png", "card_steel_sq.png"]:
		_check(not theme_src.contains(ot), "ui_theme_helper zero ref to " + ot)
		_check(not main_src.contains(ot), "main.gd zero ref to " + ot)

	print("V48.3 AUDIT SUMMARY: %d passed, %d failed" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
