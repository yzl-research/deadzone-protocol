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
	var bounty_src: String = _read_text("res://scripts/bounty_modal_ui.gd")
	var guide_src: String = _read_text("res://scripts/onboarding_guide.gd")
	var save_src: String = _read_text("res://scripts/save_manager.gd")

	_check(main_src.contains('"Deadzone Protocol · v47.8"'), "Version updated to v47.8")
	_check(save_src.contains("const SAVE_VERSION: int = 9"), "SAVE_VERSION == 9 preserved")
	_check(main_src.count("get_tree().paused = true") == 0, "0 bare get_tree().paused = true in main.gd")

	# 1. Nine-slice margins locked to real PNG bevel brackets
	_check(theme_src.contains("make_nine_slice(TEX_BTN_STEEL, 52.0, 20.0"), "btn_steel.png 9-slice locked to 52/20")
	_check(theme_src.contains("make_nine_slice(TEX_BTN_RED, 54.0, 22.0"), "btn_deploy_red.png 9-slice locked to 54/22")
	_check(theme_src.contains("static func apply_slot_button("), "UiThemeHelper.apply_slot_button helper exists")
	_check(not main_src.contains('"res://assets/ui/tactical/btn_steel.png", 18.0, 14.0'), "No stale 18/14 btn_steel slices in main.gd")
	_check(not main_src.contains('"res://assets/ui/tactical/btn_deploy_red.png", 22.0, 16.0'), "No stale 22/16 btn_deploy_red slices in main.gd")

	# 2. Developer modal 7 wide buttons use apply_slot_button (zero stretched steel / rainbow washes)
	var dev_idx: int = main_src.find("func _open_dev_modal()")
	var dev_end: int = main_src.find("func _close_dev_modal", dev_idx)
	var dev_block: String = main_src.substr(dev_idx, dev_end - dev_idx) if (dev_idx >= 0 and dev_end > dev_idx) else ""
	_check(dev_block.count("UiThemeHelper.apply_slot_button(") >= 7, "Dev modal 7 wide buttons use apply_slot_button")
	_check(not dev_block.contains("Color(0.28, 0.72, 0.96"), "Dev modal free of harsh blue wash")
	_check(not dev_block.contains("Color(0.95, 0.72, 0.25"), "Dev modal free of harsh yellow wash")
	_check(not dev_block.contains("Color(0.24, 0.72, 0.48"), "Dev modal free of harsh green wash")
	_check(not dev_block.contains("Color(0.92, 0.28, 0.42"), "Dev modal free of harsh red wash")
	_check(not dev_block.contains("Color(0.95, 0.56, 0.22"), "Dev modal free of harsh orange wash")
	_check(not dev_block.contains('Color("#29e3ff")'), "Dev modal section headers no longer bright cyan")

	# 3. 19 compact buttons + 3 top-right menu buttons no longer overflow 9-slice margins (<104px steel / <108px red)
	var compact_targets: Array[String] = [
		"apply_slot_button(_hud_codex_btn",
		"apply_slot_button(_hud_pause_btn",
		"apply_slot_button(menu_codex_btn",
		"apply_slot_button(menu_settings_btn",
		"apply_slot_button(menu_story_btn",
		"apply_slot_button(st_close",
		"apply_slot_button(mb,",
		"apply_slot_button(mode_close",
		"apply_slot_button(cm_close",
		"apply_slot_button(ps_close",
		"apply_slot_button(wh_close",
		"apply_slot_button(disc_btn",
		"apply_slot_button(fb,",
		"apply_slot_button(bgm_btn",
		"apply_slot_button(sfx_btn",
		"apply_slot_button(shk_btn",
		"apply_slot_button(joy_btn",
		"apply_slot_button(skip_btn",
	]
	for tok: String in compact_targets:
		_check(main_src.contains(tok), "Compact button migrated to slot style: " + tok)
	_check(bounty_src.contains("apply_slot_button(close_btn"), "bounty_modal_ui close_btn migrated to slot style")
	_check(bounty_src.contains("apply_slot_button(clr_btn"), "bounty_modal_ui clr_btn migrated to slot style")
	_check(guide_src.contains("apply_slot_button(_skip_btn"), "onboarding_guide _skip_btn migrated to slot style")

	# 4. P3 modulate cleanups
	_check(not main_src.contains("btn.modulate = col if is_sel else Color(0.76, 0.82, 0.90)"), "Difficulty btn.modulate cleaned")
	_check(not main_src.contains("btn.modulate = accent"), "Biome btn.modulate accent cleaned")
	_check(not main_src.contains("btn.modulate = Color(0.78, 0.84, 0.92)"), "Biome btn.modulate unlocked cleaned")
	_check(not main_src.contains("btn.modulate = Color(0.55, 0.60, 0.68)"), "Biome btn.modulate locked cleaned")

	# 5. Other rainbow washes cleaned up
	_check(not main_src.contains("Color(0.95, 0.34, 0.34, 0.98)"), "Briefing confirm button no longer tinted btn_steel")
	_check(not main_src.contains("Color(0.32, 0.85, 1.0, 0.96)"), "Ending purify button no longer neon cyan")
	_check(not main_src.contains("Color(1.0, 0.24, 0.42, 0.96)"), "Ending throne button no longer neon pink-red")
	_check(not main_src.contains("Color(0.28, 0.72, 0.96, 0.98)"), "Story tab active button no longer neon blue")
	_check(not main_src.contains('accept_btn.modulate = Color("#ff3b5c")'), "Infected accept button uses slot style")

	print("V47.8 AUDIT SUMMARY: %d passed, %d failed" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
