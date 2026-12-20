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
	var dps_src: String = _read_text("res://scripts/result_dps_panel.gd")
	var boss_src: String = _read_text("res://scripts/boss_hud_widget.gd")
	var ks_src: String = _read_text("res://scripts/killstreak_hud_badge.gd")
	var guide_src: String = _read_text("res://scripts/onboarding_guide.gd")
	var save_src: String = _read_text("res://scripts/save_manager.gd")

	_check(main_src.contains('"Deadzone Protocol · v48.2"'), "Version updated to v48.2")
	_check(save_src.contains("const SAVE_VERSION: int = 9"), "SAVE_VERSION == 9 preserved")
	_check(main_src.count("get_tree().paused = true") == 0, "0 bare get_tree().paused = true in main.gd")

	# 1. ZERO old sci-fi textures in ui_theme_helper.gd & main.gd
	var old_tex: Array[String] = [
		"panel_steel.png",
		"btn_steel.png",
		"btn_deploy_red.png",
		"btn_arrow_steel.png",
		"card_steel_sq.png",
	]
	for ot: String in old_tex:
		_check(not theme_src.contains(ot), "ui_theme_helper.gd zero ref to " + ot)
		_check(not main_src.contains(ot), "main.gd zero ref to " + ot)

	# 2. All legacy theme constants redirected to wasteland PNGs
	_check(theme_src.contains('TEX_PANEL_STEEL: String = "res://assets/ui/wasteland/panel_wasteland.png"'), "TEX_PANEL_STEEL redirected")
	_check(theme_src.contains('TEX_BTN_STEEL: String = "res://assets/ui/wasteland/btn_rust_steel.png"'), "TEX_BTN_STEEL redirected")
	_check(theme_src.contains('TEX_BTN_RED: String = "res://assets/ui/wasteland/btn_rust_red.png"'), "TEX_BTN_RED redirected")
	_check(theme_src.contains('TEX_BTN_ARROW_STEEL: String = "res://assets/ui/wasteland/btn_rust_sq.png"'), "TEX_BTN_ARROW_STEEL redirected")
	_check(theme_src.contains('TEX_CARD_STEEL_SQ: String = "res://assets/ui/wasteland/panel_wasteland.png"'), "TEX_CARD_STEEL_SQ redirected")

	# 3. ZERO cold blue-black slot bg/border colors across UI scripts
	var cold_ui: Array[String] = ["#121c25", "#192836", "#0d151d", "#1a2835", "#0e1720", "#0f161d", "#34495e", "#eef3f9"]
	for ch: String in cold_ui:
		_check(not theme_src.contains(ch), "ui_theme_helper.gd zero " + ch)
		_check(not main_src.contains(ch), "main.gd zero " + ch)
		_check(not bounty_src.contains(ch), "bounty_modal_ui.gd zero " + ch)
		_check(not dps_src.contains(ch), "result_dps_panel.gd zero " + ch)

	# 4. Combat HUD cards warmed to smoked charcoal
	_check(boss_src.contains("Color(0.11, 0.09, 0.08, 0.94)"), "boss_hud_widget.gd warmed bg")
	_check(ks_src.contains("Color(0.11, 0.09, 0.08, 0.92)"), "killstreak_hud_badge.gd warmed bg")
	_check(guide_src.contains("Color(0.11, 0.09, 0.08, 0.95)"), "onboarding_guide.gd warmed bg")

	print("V48.2 AUDIT SUMMARY: %d passed, %d failed" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
