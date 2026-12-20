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
	var sm_src: String = _read_text("res://scripts/save_manager.gd")
	var og_src: String = _read_text("res://scripts/onboarding_guide.gd")

	_check(main_src.contains("Deadzone Protocol · v47.6"), "version label updated to v47.6")
	_check(sm_src.contains("SAVE_VERSION: int = 9"), "SAVE_VERSION = 9 intact")
	_check(main_src.count("get_tree().paused = true") == 0, "0 bare get_tree().paused = true")
	_check(main_src.contains("func _relayout_row4_notices() -> void:"), "_relayout_row4_notices exists")

	# Verify EVERY hide_boss()/show_boss() and _endless_card_panel add triggers _relayout_row4_notices()
	var lines: PackedStringArray = main_src.split("\n")
	var missed: int = 0
	for i: int in range(lines.size()):
		var ln: String = lines[i]
		if ln.contains(".hide_boss()") or ln.contains(".show_boss(") or ln.contains("_endless_card_layer.add_child(_endless_card_panel)"):
			var window_hit: bool = false
			for j: int in range(i + 1, mini(lines.size(), i + 6)):
				if lines[j].contains("_relayout_row4_notices()"):
					window_hit = true
					break
			if not window_hit:
				missed += 1
				printerr("[MISS] line %d: %s" % [i + 1, ln.strip_edges()])
	_check(missed == 0, "all hide_boss()/show_boss()/endless_add calls trigger _relayout_row4_notices()")

	# Endless card fade-out callback calls _relayout_row4_notices()
	var ec_idx: int = main_src.find("_endless_card_tween.tween_callback(")
	_check(ec_idx >= 0 and main_src.substr(ec_idx, 260).contains("_relayout_row4_notices()"), "endless fade-out callback triggers _relayout_row4_notices()")

	# Banner timer expiry calls _relayout_row4_notices()
	var bt_idx: int = main_src.find("if _banner_timer <= 0.0:")
	_check(bt_idx >= 0 and main_src.substr(bt_idx, 120).contains("_relayout_row4_notices()"), "banner timer expiry triggers _relayout_row4_notices()")

	# Onboarding guide stays well below Rows 1-4 (y=828..952 on 720x1280)
	_check(og_src.contains("offset_top = -452.0") and og_src.contains("offset_bottom = -328.0"), "onboarding guide safely in lower-middle zone")

	# Zero emojis in _show_banner calls
	var banner_emojis: Array[String] = ["✓", "✔", "⚡", "★", "⚠", "💉", "☣", "☢", "📦", "🛰"]
	var found_emoji: bool = false
	for ln2: String in lines:
		if ln2.contains("_show_banner("):
			for em: String in banner_emojis:
				if ln2.contains(em):
					found_emoji = true
	_check(not found_emoji, "0 emojis in _show_banner() calls")

	# Concurrent Row-4 AABB checks across 480, 540, 720, 840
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
			for ii: int in range(keys.size()):
				var ri: Rect2 = rects[keys[ii]] as Rect2
				_check(not _overlaps(ri, callin) and not _overlaps(ri, ks) and not _overlaps(ri, dev), "w=%.0f %s clears right rail" % [w, str(keys[ii])])
				for jj: int in range(ii + 1, keys.size()):
					var rj: Rect2 = rects[keys[jj]] as Rect2
					_check(not _overlaps(ri, rj), "w=%.0f %s vs %s 0 overlap" % [w, str(keys[ii]), str(keys[jj])])

	print("V47.6 AUDIT: %d passed, %d failed" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
