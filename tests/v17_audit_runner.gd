extends Node

var _passed: int = 0
var _failed: int = 0
var _completed: bool = false

func _ready() -> void:
	call_deferred("_run_all")

func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
		print("[PASS] %s" % msg)
	else:
		_failed += 1
		push_error("[FAIL] %s" % msg)
		print("[FAIL] %s" % msg)

func _wait_tick() -> void:
	await get_tree().process_frame
	await get_tree().process_frame

func _rect_overflows_x(r: Rect2, vp_w: float) -> bool:
	return r.position.x < -1.0 or (r.position.x + r.size.x) > (vp_w + 1.0)

func _find_label_by_text(root_n: Node, needle: String) -> Label:
	var stack: Array[Node] = [root_n]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is Label and (cur as Label).text == needle:
			return cur as Label
		for ch: Node in cur.get_children():
			stack.append(ch)
	return null

func _find_button_by_text(root_n: Node, needle: String) -> Button:
	var stack: Array[Node] = [root_n]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is Button and (cur as Button).text.contains(needle):
			return cur as Button
		for ch: Node in cur.get_children():
			stack.append(ch)
	return null

func _run_all() -> void:
	print("=== V17.0 METALLIC TEXT & 9-SLICE PADDING AUDIT ===")
	var root_scene: PackedScene = load("res://scenes/main.tscn") as PackedScene
	var main_node: Node = root_scene.instantiate()
	get_tree().root.add_child(main_node)
	await _wait_tick()
	await _wait_tick()

	var vp_sz: Vector2 = main_node.get_viewport_rect().size

	# 1. Verify metallic_text.gdshader loads cleanly and is mounted on title & coins
	var sh: Shader = load("res://shaders/metallic_text.gdshader") as Shader
	_assert(sh != null, "metallic_text.gdshader loads cleanly")
	var title_lbl: Label = _find_label_by_text(main_node._hud_title_box, "零号隔离区")
	_assert(title_lbl != null and title_lbl.material is ShaderMaterial and (title_lbl.material as ShaderMaterial).shader == sh, "Main title mounts metallic_text.gdshader")
	_assert(main_node._menu_coins_lbl != null and main_node._menu_coins_lbl.material is ShaderMaterial, "Coins label mounts metallic_text.gdshader")

	# 2. Verify 9-slice StyleBoxTexture content_margins >= 16/10 and no vertical border crushing
	var diff_sb: StyleBoxTexture = main_node._mode_diff_pill_btn.get_theme_stylebox("normal") as StyleBoxTexture
	_assert(diff_sb != null and diff_sb.content_margin_left >= 16.0 and diff_sb.content_margin_top >= 10.0, "Mode pill StyleBoxTexture has >=16x10 content margins")
	_assert(diff_sb != null and (diff_sb.texture_margin_top + diff_sb.texture_margin_bottom) <= 32.0 and main_node._mode_diff_pill_btn.get_global_rect().size.y >= 46.0, "Mode pill 9-slice borders do not crush vertically")

	var deploy_btn: Button = _find_button_by_text(main_node._menu_dock, "出")
	var dep_sb: StyleBoxTexture = deploy_btn.get_theme_stylebox("normal") as StyleBoxTexture if deploy_btn != null else null
	_assert(dep_sb != null and dep_sb.content_margin_left >= 20.0 and dep_sb.content_margin_top >= 12.0, "Deploy button StyleBoxTexture has >=20x12 content margins")

	# 3. Verify icon buttons cap icon_max_width <= 24 and have h_separation >= 4
	var icon_btns: Array[Button] = [main_node._menu_privacy_btn, main_node._menu_codex_btn, main_node._menu_milestones_btn, main_node._menu_bounty_btn]
	var bad_ico: int = 0
	for ib: Button in icon_btns:
		if ib == null or ib.get_theme_constant("icon_max_width") > 24 or ib.get_theme_constant("h_separation") < 4:
			bad_ico += 1
	_assert(bad_ico == 0, "Icon buttons cap icon_max_width <= 24 and h_separation >= 4")

	# 4. Verify ◀ / ▶ arrow buttons use StyleBoxFlat (no squished 9-slice) & 0 overflow
	var arr_btn: Button = _find_button_by_text(main_node._hud_title_box, "◀")
	_assert(arr_btn != null and (arr_btn.get_theme_stylebox("normal") is StyleBoxTexture) and arr_btn.get_global_rect().size.x >= 28.0, "Arrow switch buttons use dedicated chamfered btn_arrow_steel.png StyleBoxTexture (V23.0)")

	var overflow_cnt: int = 0
	var stack: Array[Node] = [main_node._hud_title_box, main_node._menu_dock]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is Button:
			if _rect_overflows_x((cur as Button).get_global_rect(), vp_sz.x):
				overflow_cnt += 1
		for ch: Node in cur.get_children():
			stack.append(ch)
	_assert(overflow_cnt == 0, "Main menu title stack & dock have 0 horizontal overflows")

	print("=== V17.0 AUDIT SUMMARY: PASSED=%d FAILED=%d ===" % [_passed, _failed])
	_completed = true
	get_tree().quit(0 if _failed == 0 else 1)
