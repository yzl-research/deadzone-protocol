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
	var boss_src: String = _read_text("res://scripts/boss_hud_widget.gd")
	var ks_src: String = _read_text("res://scripts/killstreak_hud_badge.gd")
	var og_src: String = _read_text("res://scripts/onboarding_guide.gd")
	var sm_src: String = _read_text("res://scripts/save_manager.gd")

	_check(main_src.contains("Deadzone Protocol · v47.2"), "version label updated to v47.2")
	_check(sm_src.contains("SAVE_VERSION: int = 9"), "SAVE_VERSION = 9 intact")
	_check(main_src.count("get_tree().paused = true") == 0, "0 bare get_tree().paused = true")

	# Clickable DEV badge & pause modal button
	_check(main_src.contains("var _dev_badge_btn: Button = null"), "_dev_badge_btn is Button")
	_check(not main_src.contains("var _dev_badge_lbl: Label"), "removed non-clickable _dev_badge_lbl")
	_check(main_src.contains("Vector2(116.0, 38.0)"), "_dev_badge_btn touch target >= 116x38")
	_check(main_src.contains("_pause_dev_btn.name = \"PauseDevBtn\""), "pause modal includes PauseDevBtn")
	_check(main_src.contains("OS.is_debug_build()"), "pause modal dev btn respects OS.is_debug_build()")

	# Trial panel & edge/toast/widget margin fixes
	_check(not main_src.contains("make_hud_panel_style(12.0, 6.0)"), "_trial_panel no longer uses squeezed make_hud_panel_style")
	_check(main_src.contains("make_inner_slot_style(14.0, 8.0, UiThemeHelper.TEXT_ACCENT, Color(0.06, 0.09, 0.13, 0.88), 3.0)"), "_trial_panel uses make_inner_slot_style")
	_check(not main_src.contains("make_hud_panel_style(14.0, 8.0"), "airdrop edge btn fixed")
	_check(not main_src.contains("make_hud_panel_style(14.0, 6.0"), "serum edge btn fixed")
	_check(not main_src.contains("make_nine_slice(\"res://assets/ui/tactical/panel_steel.png\", 24.0, 24.0, 14.0, 10.0"), "radio toast fixed")
	_check(main_src.contains("make_nine_slice(\"res://assets/ui/tactical/panel_steel.png\", 32.0, 32.0, 36.0, 34.0"), "raven briefing padding >= texture_margin")

	_check(boss_src.contains("make_inner_slot_style(") and not boss_src.contains("make_hud_panel_style"), "boss_hud_widget uses make_inner_slot_style")
	_check(ks_src.contains("make_inner_slot_style(") and not ks_src.contains("make_hud_panel_style"), "killstreak_hud_badge uses make_inner_slot_style")
	_check(og_src.contains("make_inner_slot_style(") and not og_src.contains("make_hud_panel_style"), "onboarding_guide uses make_inner_slot_style")

	print("V47.2 AUDIT: %d passed, %d failed" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
