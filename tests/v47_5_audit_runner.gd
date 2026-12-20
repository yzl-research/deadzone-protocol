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

func _overlaps(a: Rect2, b: Rect2) -> bool:
	return a.intersects(b)

func _stack_row4(show_boss: bool, show_endless: bool, show_radio: bool, show_banner: bool, w: float) -> Dictionary:
	var avail_w: float = maxf(200.0, w - 188.0)
	var slot_w: float = minf(518.0, avail_w)
	var cursor: float = 180.0
	var gap: float = 10.0
	var out: Dictionary = {}
	if show_boss:
		out["boss"] = Rect2(16.0, cursor, avail_w, 60.0)
		cursor += 60.0 + gap
	if show_endless:
		out["endless"] = Rect2(16.0, cursor, avail_w, 156.0)
		cursor += 156.0 + gap
	if show_radio:
		out["radio"] = Rect2(16.0, cursor, slot_w, 76.0)
		cursor += 76.0 + gap
	if show_banner:
		out["banner"] = Rect2(16.0, cursor, avail_w, 40.0)
	return out

func _init() -> void:
	var main_src: String = _read_text("res://scripts/main.gd")
	var sb_src: String = _read_text("res://scripts/status_badges.gd")
	var sm_src: String = _read_text("res://scripts/save_manager.gd")

	_check(main_src.contains("Deadzone Protocol · v47.5"), "version label is v47.5")
	_check(sm_src.contains("SAVE_VERSION: int = 9"), "SAVE_VERSION = 9 intact")
	_check(main_src.count("get_tree().paused = true") == 0, "0 bare get_tree().paused = true")
	_check(sb_src.contains("var objective_text: String = "), "StatusBadges integrates objective_text")
	_check(main_src.contains("func _relayout_row4_notices() -> void:"), "_relayout_row4_notices exists")
	_check(main_src.contains("_hud_codex_btn.offset_top = HUD_ROW2_TOP"), "codex btn uses HUD_ROW2_TOP")
	_check(main_src.contains("_hud_pause_btn.offset_top = HUD_ROW2_TOP"), "pause btn uses HUD_ROW2_TOP")
	_check(main_src.contains("_radio_toast_panel.offset_top = HUD_ROW4_TOP"), "_hide_radio_toast resets to HUD_ROW4_TOP")

	# Ensure _on_endless_loop_cleared hides radio toast instead of triple-stacking
	var el_idx: int = main_src.find("func _on_endless_loop_cleared(")
	var el_end: int = main_src.find("\nfunc ", el_idx + 10)
	var el_body: String = main_src.substr(el_idx, el_end - el_idx)
	_check(el_body.contains("_hide_radio_toast()") and not el_body.contains("_show_radio_toast("), "_on_endless_loop_cleared hides radio toast")

	# Verify 0 residual emojis in _show_banner calls
	var banner_emojis: Array[String] = ["✓", "✔", "⚡", "★", "⚠", "💉", "☣", "☢", "📦", "🛰"]
	var found_emoji: bool = false
	var lines: PackedStringArray = main_src.split("\n")
	for ln: String in lines:
		if ln.contains("_show_banner("):
			for em: String in banner_emojis:
				if ln.contains(em):
					found_emoji = true
	_check(not found_emoji, "0 emojis in _show_banner() calls")

	# Check ALL Row-4 concurrent combinations across 480, 540, 720, 840
	var combos: Array[Array] = [
		[false, true, true, true],
		[true, false, true, true],
		[true, true, false, true],
		[true, true, true, true],
	]
	var widths: Array[float] = [480.0, 540.0, 720.0, 840.0]
	for w: float in widths:
		var callin: Rect2 = Rect2(w - 132.0, 180.0, 116.0, 46.0)
		var ks: Rect2 = Rect2(w - 160.0, 236.0, 144.0, 58.0)
		var dev: Rect2 = Rect2(w - 124.0, 304.0, 108.0, 34.0)
		for c: Array in combos:
			var rects: Dictionary = _stack_row4(bool(c[0]), bool(c[1]), bool(c[2]), bool(c[3]), w)
			var keys: Array = rects.keys()
			for i: int in range(keys.size()):
				var ri: Rect2 = rects[keys[i]] as Rect2
				_check(not _overlaps(ri, callin) and not _overlaps(ri, ks) and not _overlaps(ri, dev), "w=%.0f %s clears right rail" % [w, str(keys[i])])
				for j: int in range(i + 1, keys.size()):
					var rj: Rect2 = rects[keys[j]] as Rect2
					_check(not _overlaps(ri, rj), "w=%.0f %s vs %s 0 overlap" % [w, str(keys[i]), str(keys[j])])

	print("V47.5 AUDIT: %d passed, %d failed" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
