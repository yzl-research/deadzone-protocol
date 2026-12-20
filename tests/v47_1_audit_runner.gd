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
	var dps_src: String = _read_text("res://scripts/result_dps_panel.gd")
	var affix_src: String = _read_text("res://scripts/bounty_affix_system.gd")
	var bounty_ui_src: String = _read_text("res://scripts/bounty_modal_ui.gd")
	var theme_src: String = _read_text("res://scripts/ui_theme_helper.gd")

	_check(main_src.contains("Deadzone Protocol · v47.1"), "version label updated to v47.1")
	_check(main_src.contains("SAVE_VERSION: int = 9") or _read_text("res://scripts/save_manager.gd").contains("SAVE_VERSION: int = 9"), "SAVE_VERSION = 9 intact")

	var ms_idx: int = main_src.find("func _rebuild_milestones_modal()")
	_check(ms_idx >= 0, "found _rebuild_milestones_modal()")
	var ms_end: int = main_src.find("\nfunc ", ms_idx + 10)
	var ms_body: String = main_src.substr(ms_idx, (ms_end if ms_end > ms_idx else main_src.length()) - ms_idx)
	_check(not ms_body.contains("TEX_PANEL_STEEL"), "_rebuild_milestones_modal() no longer uses TEX_PANEL_STEEL")
	_check(ms_body.contains("UiThemeHelper.make_inner_slot_style(20.0, 14.0, status_col"), "_rebuild_milestones_modal() uses make_inner_slot_style")
	_check(ms_body.contains("Vector2(0.0, 96.0)"), "_rebuild_milestones_modal() card min height 96.0")

	_check(dps_src.contains("UiThemeHelper.make_inner_slot_style("), "result_dps_panel uses make_inner_slot_style")
	_check(not dps_src.contains("make_hud_panel_style"), "result_dps_panel removed make_hud_panel_style")

	_check(main_src.contains("func _build_tactical_card("), "found _build_tactical_card()")
	var tc_idx: int = main_src.find("func _build_tactical_card(")
	var tc_end: int = main_src.find("\nfunc ", tc_idx + 10)
	var tc_body: String = main_src.substr(tc_idx, (tc_end if tc_end > tc_idx else main_src.length()) - tc_idx)
	_check(not tc_body.contains("make_hud_panel_style"), "_build_tactical_card() uses make_inner_slot_style")

	_check(bounty_ui_src.contains("UiThemeHelper.make_inner_slot_style("), "bounty_modal_ui uses make_inner_slot_style")
	_check(affix_src.contains('"desc": "玩家最大生命 -25%"'), "玻璃大炮 cost excludes 全伤害 +20%")
	_check(affix_src.contains('"reward_desc": "全伤害 +20% · 废土币 +25% · 得分 +20%"'), "玻璃大炮 reward includes 全伤害 +20%")
	_check(affix_src.contains('"desc": "丧尸伤害 +30%"'), "高危腐潮 cost excludes 经验获取 +15%")
	_check(affix_src.contains('"reward_desc": "经验获取 +15% · 废土币 +25% · 得分 +20%"'), "高危腐潮 reward includes 经验获取 +15%")

	_check(theme_src.contains("static func make_inner_slot_style("), "ui_theme_helper defines make_inner_slot_style")
	_check(theme_src.contains("const TEXT_TITLE: Color"), "ui_theme_helper defines TEXT_TITLE")

	var raw_pause_count: int = main_src.count("get_tree().paused = true")
	_check(raw_pause_count == 0, "0 bare get_tree().paused = true in main.gd")

	print("V47.1 AUDIT: %d passed, %d failed" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
