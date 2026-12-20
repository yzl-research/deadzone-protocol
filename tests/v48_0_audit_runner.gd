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
	var save_src: String = _read_text("res://scripts/save_manager.gd")

	_check(main_src.contains('"Deadzone Protocol · v48.0"'), "Version updated to v48.0")
	_check(save_src.contains("const SAVE_VERSION: int = 9"), "SAVE_VERSION == 9 preserved")
	_check(main_src.count("get_tree().paused = true") == 0, "0 bare get_tree().paused = true in main.gd")

	# 1. All 7 wasteland PNG assets exist
	var assets: Array[String] = [
		"res://assets/ui/wasteland/panel_wasteland.png",
		"res://assets/ui/wasteland/btn_rust_steel.png",
		"res://assets/ui/wasteland/btn_rust_sq.png",
		"res://assets/ui/wasteland/btn_rust_red.png",
		"res://assets/ui/wasteland/hazard_corner.png",
		"res://assets/ui/wasteland/grime_tile.png",
		"res://assets/ui/wasteland/header_plaque_rust.png",
	]
	for ap: String in assets:
		_check(FileAccess.file_exists(ap), "Wasteland asset exists: " + ap)

	# 2. V2.0 theme constants & factories
	var theme_tokens: Array[String] = [
		'const BG_SOOT: Color = Color("#151210")',
		'const SLOT_IRON: Color = Color("#241f1b")',
		'const EDGE_IRON: Color = Color("#524940")',
		'const RUST_MID: Color = Color("#7d3e24")',
		'const HAZARD_YELLOW: Color = Color("#c99c30")',
		'const TEXT_TITLE: Color = Color("#f0c05a")',
		'const TEXT_PRIMARY: Color = Color("#f0e8d8")',
		'const TEXT_SECONDARY: Color = Color("#c2b6a0")',
		'const TEXT_MUTED: Color = Color("#7a7064")',
		'const TEXT_ACCENT: Color = Color("#4fd6dc")',
		'const TEXT_POSITIVE: Color = Color("#52b87c")',
		'const TEXT_DANGER: Color = Color("#d9534f")',
		'const RARITY_COMMON: Color = Color("#9c9387")',
		'const RARITY_RARE: Color = Color("#52b87c")',
		'const RARITY_EPIC: Color = Color("#a87be0")',
		'const RARITY_LEGEND: Color = Color("#e6b44c")',
		"static func make_wasteland_panel_style(",
		"static func make_header_plaque_style(",
		"static func apply_rust_steel_button(",
		"static func apply_rust_sq_button(",
		"static func apply_rust_red_button(",
		"static func apply_wasteland_slot_button(",
	]
	for tok: String in theme_tokens:
		_check(theme_src.contains(tok), "UiThemeHelper has: " + tok)

	# 3. Main Menu migrated & unused steel_n/h/p removed
	_check(not main_src.contains("var steel_n:"), "Unused steel_n removed")
	_check(not main_src.contains("var steel_h:"), "Unused steel_h removed")
	_check(not main_src.contains("var steel_p:"), "Unused steel_p removed")
	_check(main_src.contains("UiThemeHelper.apply_rust_sq_button(menu_codex_btn"), "Main menu codex uses rust_sq")
	_check(main_src.contains("UiThemeHelper.apply_rust_sq_button(menu_settings_btn"), "Main menu settings uses rust_sq")
	_check(main_src.contains("UiThemeHelper.apply_rust_sq_button(menu_story_btn"), "Main menu story uses rust_sq")
	_check(main_src.contains("UiThemeHelper.apply_rust_red_button(start_btn"), "Main menu deploy uses rust_red")
	_check(main_src.contains("UiThemeHelper.apply_wasteland_slot_button(_mode_diff_pill_btn"), "Mode diff pill uses wasteland slot")
	_check(main_src.contains("UiThemeHelper.apply_wasteland_slot_button(_mode_biome_pill_btn"), "Mode biome pill uses wasteland slot")

	# 4. Chip Select Modal migrated
	_check(main_src.contains('cm_panel.add_theme_stylebox_override("panel", UiThemeHelper.make_wasteland_panel_style('), "Chip modal shell uses panel_wasteland")
	_check(main_src.contains("UiThemeHelper.apply_rust_steel_button(cm_close"), "Chip modal close uses rust_steel")
	_check(main_src.contains("UiThemeHelper.apply_wasteland_slot_button(reroll_btn"), "Chip reroll bar uses wasteland slot")
	_check(main_src.contains('eq_lbl.text = "已选定"'), "Chip card has compact 已选定 capsule pill")

	# 5. Developer Mode Modal migrated
	var dev_idx: int = main_src.find("func _open_dev_modal()")
	var dev_end: int = main_src.find("func _close_dev_modal", dev_idx)
	var dev_block: String = main_src.substr(dev_idx, dev_end - dev_idx) if (dev_idx >= 0 and dev_end > dev_idx) else ""
	_check(dev_block.contains("UiThemeHelper.make_wasteland_panel_style("), "Dev modal shell uses panel_wasteland")
	_check(dev_block.contains("UiThemeHelper.make_header_plaque_style("), "Dev modal header uses header_plaque_rust")
	_check(dev_block.count("UiThemeHelper.apply_wasteland_slot_button(") >= 7, "Dev modal 7 wide buttons use wasteland slot")
	_check(dev_block.contains("UiThemeHelper.apply_rust_steel_button(close_btn"), "Dev modal close uses rust_steel")
	_check(dev_block.contains('"> A. 全解锁预览'), "Dev modal A header uses > prefix")
	_check(dev_block.contains('"> B. 一次性测试工具'), "Dev modal B header uses > prefix")
	_check(dev_block.contains('"> C. 局内快捷调试'), "Dev modal C header uses > prefix")

	print("V48.0 AUDIT SUMMARY: %d passed, %d failed" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
