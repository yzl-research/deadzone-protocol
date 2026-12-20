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

func _run_all() -> void:
	print("=== V16.0 TACTICAL ARMOR UI & UX AUDIT ===")
	var root_scene: PackedScene = load("res://scenes/main.tscn") as PackedScene
	var main_node: Node = root_scene.instantiate()
	get_tree().root.add_child(main_node)
	await _wait_tick()
	await _wait_tick()

	var vp_sz: Vector2 = main_node.get_viewport_rect().size

	# 1. Verify all 9 tactical UI PNGs exist, load, and have transparent corners
	var ui_files: Array[String] = [
		"panel_steel.png", "btn_deploy_red.png", "btn_steel.png",
		"icon_settings.png", "icon_codex.png", "icon_armory.png",
		"icon_pet.png", "icon_achievements.png", "icon_bounty.png"
	]
	var bad_ui: int = 0
	for uf: String in ui_files:
		var tx: Texture2D = load("res://assets/ui/tactical/" + uf) as Texture2D
		if tx == null:
			bad_ui += 1
			continue
		var im: Image = tx.get_image()
		if im == null or im.get_pixel(0, 0).a > 0.05 or im.get_pixel(im.get_width() - 1, 0).a > 0.05:
			bad_ui += 1
	_assert(bad_ui == 0, "All 9 tactical UI 9-slice & icon PNGs load with transparent corners")

	# 2. Verify military theme outline_size >= 3
	var root_ctrl: Control = main_node._menu_overlay.get_parent() as Control
	_assert(root_ctrl != null and root_ctrl.theme != null and root_ctrl.theme.get_constant("outline_size", "Label") >= 3 and root_ctrl.theme.get_constant("outline_size", "Button") >= 3, "Military Theme applies outline_size >= 3 to Labels and Buttons")

	# 3. Verify top bar borderless status & no duplicate high score
	var cfg_sb: StyleBox = (main_node._menu_cfg_row as PanelContainer).get_theme_stylebox("panel")
	_assert(cfg_sb is StyleBoxEmpty, "Top status bar uses borderless StyleBoxEmpty")
	_assert(main_node._menu_privacy_btn.icon != null and main_node._menu_codex_btn.icon != null, "Top Settings & Codex buttons have tactical icons")
	_assert(main_node._menu_privacy_btn.get_theme_stylebox("normal") is StyleBoxTexture, "Top Settings button uses 9-slice StyleBoxTexture")
	_assert((not main_node._menu_stats_lbl.text.contains("最高分")) and main_node._mode_summary_lbl.text.contains("最高分"), "High score shown once in summary without top-bar duplication")

	# 4. Verify no invisible ▾ dropdowns & direct < > difficulty switching works
	_assert((not main_node._mode_diff_pill_btn.text.contains("▾")) and (not main_node._mode_biome_pill_btn.text.contains("▾")), "Mode/Biome controls have no invisible ▾ dropdown arrows")
	var orig_diff: String = SaveManager.selected_difficulty
	main_node._cycle_difficulty(1)
	await _wait_tick()
	var next_diff: String = SaveManager.selected_difficulty
	_assert(next_diff != orig_diff, "Direct < / > difficulty cycling switches difficulty (%s -> %s)" % [orig_diff, next_diff])
	SaveManager.set_difficulty(orig_diff)
	main_node._refresh_talent_menu()
	await _wait_tick()

	# 5. Verify 3-slot loadout uses StyleBoxTexture + icons + '+ 选择', and Deploy button uses btn_deploy_red
	var slot_row: HBoxContainer = main_node._talent_grid.get_node_or_null("LoadoutSlotRow") as HBoxContainer
	_assert(slot_row != null and slot_row.get_child_count() == 3, "LoadoutSlotRow has 3 armored slots")
	var slot_ok: bool = true
	if slot_row != null:
		for ch: Node in slot_row.get_children():
			if ch is Button:
				var b: Button = ch as Button
				if not (b.get_theme_stylebox("normal") is StyleBoxTexture) or _rect_overflows_x(b.get_global_rect(), vp_sz.x):
					slot_ok = false
	_assert(slot_ok, "All 3 loadout slots use 9-slice StyleBoxTexture with 0 horizontal overflow")

	var action_row: HBoxContainer = main_node._menu_dock.get_child(1) as HBoxContainer
	var action_overflow: int = 0
	var deploy_has_tex: bool = false
	if action_row != null:
		for ch: Node in action_row.get_children():
			if ch is Button:
				var ab: Button = ch as Button
				if _rect_overflows_x(ab.get_global_rect(), vp_sz.x):
					action_overflow += 1
				if ab.text.contains("出") and ab.get_theme_stylebox("normal") is StyleBoxTexture:
					deploy_has_tex = true
	_assert(deploy_has_tex and action_overflow == 0, "Deploy button uses 9-slice StyleBoxTexture and bottom action row has 0 horizontal overflow")

	print("=== V16.0 AUDIT SUMMARY: PASSED=%d FAILED=%d ===" % [_passed, _failed])
	_completed = true
	get_tree().quit(0 if _failed == 0 else 1)
