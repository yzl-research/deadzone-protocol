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

func _file_size(path: String) -> int:
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return 0
	var sz: int = int(f.get_length())
	f.close()
	return sz

func _initialize() -> void:
	var main_src: String = _read_text("res://scripts/main.gd")
	var theme_src: String = _read_text("res://scripts/ui_theme_helper.gd")
	var save_src: String = _read_text("res://scripts/save_manager.gd")

	_check(main_src.contains('"Deadzone Protocol · v48.1"'), "Version updated to v48.1")
	_check(save_src.contains("const SAVE_VERSION: int = 9"), "SAVE_VERSION == 9 preserved")
	_check(main_src.count("get_tree().paused = true") == 0, "0 bare get_tree().paused = true in main.gd")

	# 1. AAA high-frequency textures verified by minimum byte size (not flat placeholders)
	_check(_file_size("res://assets/ui/wasteland/panel_wasteland.png") > 80000, "panel_wasteland.png > 80KB (real AAA texture)")
	_check(_file_size("res://assets/ui/wasteland/btn_rust_sq.png") > 15000, "btn_rust_sq.png > 15KB (real AAA texture)")
	_check(_file_size("res://assets/ui/wasteland/btn_rust_red.png") > 30000, "btn_rust_red.png > 30KB (real AAA texture)")
	_check(_file_size("res://assets/ui/wasteland/btn_rust_steel.png") > 25000, "btn_rust_steel.png > 25KB (real AAA texture)")
	_check(_file_size("res://assets/ui/wasteland/header_plaque_rust.png") > 20000, "header_plaque_rust.png > 20KB (derived from real texture)")

	# 2. Updated 9-slice margins in UiThemeHelper
	_check(theme_src.contains("make_nine_slice(TEX_PANEL_WASTELAND, 52.0, 52.0"), "panel_wasteland 9-slice 52/52")
	_check(theme_src.contains("make_nine_slice(TEX_BTN_RUST_SQ, 20.0, 20.0"), "btn_rust_sq 9-slice 20/20")
	_check(theme_src.contains("make_nine_slice(TEX_BTN_RUST_RED, 48.0, 22.0"), "btn_rust_red 9-slice 48/22")
	_check(theme_src.contains("make_nine_slice(TEX_BTN_RUST_STEEL, 48.0, 20.0"), "btn_rust_steel 9-slice 48/20")

	# 3. Main Menu 100% migrated — zero leftover old blue-grey sci-fi boxes
	_check(not main_src.contains("UiThemeHelper.apply_arrow_button("), "0 leftover apply_arrow_button calls on main menu")
	_check(not main_src.contains("UiThemeHelper.make_card_steel_style("), "0 leftover make_card_steel_style on showcase cards")
	_check(not main_src.contains("UiThemeHelper.make_steel_btn_style(12.0, 8.0"), "0 leftover make_steel_btn_style overwrites in _refresh_talent_menu")
	_check(main_src.contains("UiThemeHelper.apply_rust_sq_button(d_prev"), "d_prev uses rust_sq")
	_check(main_src.contains("UiThemeHelper.apply_rust_sq_button(d_next"), "d_next uses rust_sq")
	_check(main_src.contains("UiThemeHelper.apply_rust_sq_button(b_prev"), "b_prev uses rust_sq")
	_check(main_src.contains("UiThemeHelper.apply_rust_sq_button(b_next"), "b_next uses rust_sq")
	_check(main_src.contains("UiThemeHelper.apply_rust_steel_button(_mode_diff_pill_btn"), "diff pill uses rust_steel")
	_check(main_src.contains("UiThemeHelper.apply_rust_steel_button(_mode_biome_pill_btn"), "biome pill uses rust_steel")
	_check(main_src.contains('UiThemeHelper.make_rust_sq_btn_style(10.0, 8.0, Color(1.12, 1.06, 0.94, 1.0) if claimable > 0 else Color.WHITE)'), "milestones dock btn refreshed with rust_sq")
	_check(main_src.contains("var sb: StyleBoxTexture = UiThemeHelper.make_wasteland_panel_style(14.0, 12.0, Color.WHITE)"), "right showcase cards use panel_wasteland")
	_check(main_src.contains('cfg_panel.add_theme_stylebox_override("panel", UiThemeHelper.make_rust_steel_btn_style('), "top-left resource bar uses btn_rust_steel")

	print("V48.1 AUDIT SUMMARY: %d passed, %d failed" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
