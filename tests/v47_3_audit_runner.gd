extends SceneTree

var _passed: int = 0
var _failed: int = 0

func _check(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
		print("[PASS] " + msg)
	else:
		_failed += 1
		printerr("[FAIL] " + msg)

func _read_text(path: String) -> String:
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var s: String = f.get_as_text()
	f.close()
	return s

func _init() -> void:
	var main_src: String = _read_text("res://scripts/main.gd")
	var sm_src: String = _read_text("res://scripts/save_manager.gd")

	_check(main_src.contains("Deadzone Protocol · v47.3"), "version label updated to v47.3")
	_check(sm_src.contains("SAVE_VERSION: int = 9"), "SAVE_VERSION = 9 intact")
	_check(main_src.count("get_tree().paused = true") == 0, "0 bare get_tree().paused = true")

	_check(main_src.contains("func _attach_centered_top_btn_content("), "helper _attach_centered_top_btn_content exists")
	_check(main_src.contains('row.name = "TopBtnContentRow"'), "TopBtnContentRow configured")
	_check(main_src.contains("Vector2(20.0, 20.0)"), "top btn icon 20x20")
	_check(main_src.contains('lbl.add_theme_font_size_override("font_size", 17)'), "top btn label 17px")
	_check(main_src.contains('add_theme_constant_override("separation", 4)'), "top btn separation 4px")
	_check(main_src.count("_attach_centered_top_btn_content(") == 4, "all 3 top buttons call helper (1 def + 3 calls)")
	_check(main_src.contains("menu_codex_btn.offset_left = -116.0") and main_src.contains("menu_settings_btn.offset_left = -224.0") and main_src.contains("menu_story_btn.offset_left = -332.0"), "top btn positions preserved zero overlap")

	# V47.2 regressions
	_check(main_src.contains("var _dev_badge_btn: Button = null"), "V47.2 _dev_badge_btn intact")
	_check(main_src.contains("var _pause_dev_btn: Button = null"), "V47.2 _pause_dev_btn intact")

	print("V47.3 AUDIT: %d passed, %d failed" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
