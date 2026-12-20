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

	_check(main_src.contains("Deadzone Protocol · v47.4"), "version label updated to v47.4")
	_check(sm_src.contains("SAVE_VERSION: int = 9"), "SAVE_VERSION = 9 intact")
	_check(main_src.count("get_tree().paused = true") == 0, "0 bare get_tree().paused = true")

	# Radio toast empty guard & no clip/visible_ratio=0 trap
	_check(main_src.contains("if clean_msg.is_empty():"), "_show_radio_toast has empty-text guard")
	_check(main_src.contains("if msg.strip_edges().is_empty():"), "_show_banner has empty-text guard")
	_check(main_src.contains("_radio_toast_lbl.clip_text = false"), "_radio_toast_lbl disables clip_text")
	_check(main_src.contains("_radio_toast_lbl.visible_ratio = 1.0"), "_radio_toast_lbl shows full text immediately")
	_check(main_src.contains("_radio_toast_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)"), "radio toast tween runs cleanly across pause")

	# Centered safe geometry & high opacity background
	_check(main_src.contains("minf(448.0, maxf(296.0, vp_w - 272.0))"), "radio toast centered width avoids right callin btn")
	_check(main_src.contains("252.0 if (_boss_hud != null and _boss_hud.visible) else 182.0"), "radio toast vertical gap clears trial panel & boss HUD")
	_check(main_src.contains("Color(0.05, 0.08, 0.12, 0.96)"), "radio toast high-opacity background")

	# Zero residual emojis on radio toast sender & callers
	_check(not main_src.contains('"📡 " + str(meta.get("sender"'), "removed 📡 emoji from radio toast sender")
	_check(not main_src.contains('"📡 【战术事件】'), "removed 📡 emoji from tactical event radio toast")
	_check(not main_src.contains('"✔ " + summary'), "removed ✔ emoji from tactical event complete toast")
	_check(not main_src.contains('"⏱ 战术事件已超时'), "removed ⏱ emoji from tactical event timeout toast")
	_check(not main_src.contains('"⚔ 【宿怨】"'), "removed ⚔ emoji from nemesis radio toast")

	# Endless loop card pushed below trial panel
	_check(main_src.contains("_endless_card_panel.offset_top = 180.0"), "endless loop card clears trial panel")

	print("V47.4 AUDIT: %d passed, %d failed" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
