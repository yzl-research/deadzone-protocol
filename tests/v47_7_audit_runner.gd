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

	_check(main_src.contains("Deadzone Protocol · v47.7"), "version label updated to v47.7")
	_check(sm_src.contains("SAVE_VERSION: int = 9"), "SAVE_VERSION = 9 intact")
	_check(main_src.count("get_tree().paused = true") == 0, "0 bare get_tree().paused = true")

	# Dev badge layer PROCESS_MODE_ALWAYS
	var bl_idx: int = main_src.find("_dev_badge_layer = CanvasLayer.new()")
	_check(bl_idx >= 0 and main_src.substr(bl_idx, 180).contains("PROCESS_MODE_ALWAYS"), "DevBadgeLayer has PROCESS_MODE_ALWAYS")

	# Dev modal layer = 100, PROCESS_MODE_ALWAYS
	var ml_idx: int = main_src.find("_dev_modal_layer = CanvasLayer.new()")
	_check(ml_idx >= 0 and main_src.substr(ml_idx, 200).contains("layer = 100"), "DevModalLayer layer = 100 (above DevBadgeLayer=95)")
	_check(ml_idx >= 0 and main_src.substr(ml_idx, 200).contains("PROCESS_MODE_ALWAYS"), "DevModalLayer has PROCESS_MODE_ALWAYS")
	_check(main_src.contains("_dev_overlay.process_mode = Node.PROCESS_MODE_ALWAYS"), "DevModalOverlay has PROCESS_MODE_ALWAYS")

	# Safe pause restoration on close
	_check(main_src.contains("func _close_dev_modal(force_resume: bool = false) -> void:"), "_close_dev_modal supports force_resume")
	_check(main_src.contains("came_from_pause and _pause_overlay != null and _run_started:"), "closing dev modal from pause restores _pause_overlay")
	_check(main_src.contains("_dev_from_pause = true"), "_pause_dev_btn sets _dev_from_pause = true")
	_check(main_src.contains("_dev_modal_layer.visible = false"), "closing dev modal hides DevModalLayer completely")
	_check(main_src.contains("get_tree().paused = prev_paused"), "closing dev modal restores prev_paused")

	# Combat modals PROCESS_MODE_ALWAYS protection
	_check(main_src.contains("_pause_overlay.process_mode = Node.PROCESS_MODE_ALWAYS"), "pause overlay PROCESS_MODE_ALWAYS")
	_check(main_src.contains("_story_overlay.process_mode = Node.PROCESS_MODE_ALWAYS"), "story overlay PROCESS_MODE_ALWAYS")
	_check(main_src.contains("_infected_modal.process_mode = Node.PROCESS_MODE_ALWAYS"), "infected modal PROCESS_MODE_ALWAYS")
	_check(main_src.contains("_callin_overlay.process_mode = Node.PROCESS_MODE_ALWAYS"), "callin overlay PROCESS_MODE_ALWAYS")

	print("V47.7 AUDIT: %d passed, %d failed" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
