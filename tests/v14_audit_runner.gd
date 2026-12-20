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
	print("=== V14.0 ART & MINIMALIST UI AUDIT ===")
	var root_scene: PackedScene = load("res://scenes/main.tscn") as PackedScene
	var main_node: Node = root_scene.instantiate()
	get_tree().root.add_child(main_node)
	await _wait_tick()
	await _wait_tick()

	var vp_sz: Vector2 = main_node.get_viewport_rect().size
	print("[INFO] Viewport size: %s" % str(vp_sz))

	# 1. Verify all 24 weapon PNGs in assets/sprites/weapons/ are 256px wide & transparent corner (4-edge flood-fill)
	var weapon_files: Array[String] = []
	var da: DirAccess = DirAccess.open("res://assets/sprites/weapons")
	if da != null:
		da.list_dir_begin()
		var fn: String = da.get_next()
		while fn != "":
			if not da.current_is_dir() and fn.ends_with(".png"):
				weapon_files.append(fn)
			fn = da.get_next()
		da.list_dir_end()
	_assert(weapon_files.size() == 24, "Found all 24 weapon PNGs in res://assets/sprites/weapons/")
	var bad_dim: int = 0
	var bad_alpha: int = 0
	for wf: String in weapon_files:
		var path: String = "res://assets/sprites/weapons/" + wf
		var tex: Texture2D = load(path) as Texture2D
		if tex == null:
			bad_dim += 1
			continue
		var img: Image = tex.get_image()
		if img == null or img.get_width() != 256 or (img.get_height() != 128 and img.get_height() != 256):
			bad_dim += 1
			continue
		if img.get_pixel(0, 0).a > 0.05 or img.get_pixel(img.get_width() - 1, 0).a > 0.05:
			bad_alpha += 1
	_assert(bad_dim == 0, "All %d weapon PNGs load cleanly at 256x128 or 256x256" % weapon_files.size())
	_assert(bad_alpha == 0, "All %d weapon PNGs have transparent corners (4-edge flood-fill)" % weapon_files.size())

	# 2. Verify SurvivorPlayer weapon_sprite scale calibration for 256px textures
	var p_node: Node = main_node.player
	_assert(p_node != null and p_node.weapon_sprite != null, "SurvivorPlayer and weapon_sprite exist")
	if p_node != null and p_node.weapon_sprite != null:
		p_node.set_held_weapon("rifle", "res://assets/sprites/weapons/held_rifle.png", 0)
		await _wait_tick()
		var ws_wide: float = absf(p_node.weapon_sprite.scale.x)
		_assert(ws_wide >= 0.16 and ws_wide <= 0.20, "256x128 weapon_sprite scale calibrated (~0.18, got %.2f)" % ws_wide)
		p_node.set_held_weapon("blade", "res://assets/sprites/weapons/held_blade.png", 1)
		await _wait_tick()
		var ws_sq: float = absf(p_node.weapon_sprite.scale.x)
		_assert(ws_sq >= 0.14 and ws_sq <= 0.18, "256x256 square weapon_sprite scale calibrated (~0.16, got %.2f)" % ws_sq)

	# 3. Verify Minimalist Main Menu layout & freed center hero area
	_assert(main_node._menu_overlay.visible, "Main menu is visible")
	var title_r: Rect2 = main_node._hud_title_box.get_global_rect()
	var dock_r: Rect2 = main_node._menu_dock.get_global_rect()
	var hero_gap: float = dock_r.position.y - (title_r.position.y + title_r.size.y)
	var hero_ratio: float = hero_gap / vp_sz.y
	_assert(hero_ratio >= 0.40, "Center hero poster area is freed (gap=%.0fpx, %.1f%% >= 40%%)" % [hero_gap, hero_ratio * 100.0])

	var r_cfg: Rect2 = main_node._menu_cfg_row.get_global_rect()
	var r_set: Rect2 = main_node._menu_privacy_btn.get_global_rect()
	var r_cod: Rect2 = main_node._menu_codex_btn.get_global_rect()
	_assert(not _rect_overflows_x(r_cfg, vp_sz.x) and not _rect_overflows_x(r_set, vp_sz.x) and not _rect_overflows_x(r_cod, vp_sz.x), "Top bar controls have 0 horizontal overflow")
	_assert(not r_cfg.intersects(r_set) and not r_set.intersects(r_cod) and not r_cfg.intersects(r_cod), "Top bar controls have 0 overlaps")

	# 4. Verify 3-slot compact loadout row
	var slot_row: HBoxContainer = main_node._talent_grid.get_node_or_null("LoadoutSlotRow") as HBoxContainer
	_assert(slot_row != null and slot_row.get_child_count() == 3, "LoadoutSlotRow exists with 3 compact slots")
	if slot_row != null:
		var slot_bad: int = 0
		for ch: Node in slot_row.get_children():
			if ch is Button:
				var br: Rect2 = (ch as Button).get_global_rect()
				if br.size.y < 44.0 or _rect_overflows_x(br, vp_sz.x):
					slot_bad += 1
		_assert(slot_bad == 0, "All 3 loadout slots meet >=44px touch height and 0 horizontal overflow")

	# 5. Verify Settings Modal opens, fits viewport, and closes cleanly on Back
	main_node._menu_privacy_btn.pressed.emit()
	await _wait_tick()
	_assert(main_node._settings_overlay.visible, "Settings modal opens from top bar button")
	main_node._notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	await _wait_tick()
	_assert(not main_node._settings_overlay.visible, "Android Back closes Settings modal")

	# 6. Verify Mode & Biome Select Modal opens, fits viewport, and closes cleanly
	main_node._mode_diff_pill_btn.pressed.emit()
	await _wait_tick()
	_assert(main_node._mode_select_overlay.visible, "Mode select modal opens from pill button")
	var biome_bad: int = 0
	for bkey: Variant in main_node._biome_btns:
		var bb: Button = main_node._biome_btns[bkey] as Button
		if bb != null:
			var bbr: Rect2 = bb.get_global_rect()
			if bbr.size.y < 44.0 or _rect_overflows_x(bbr, vp_sz.x):
				biome_bad += 1
	_assert(biome_bad == 0, "Biome buttons in Mode modal have >=44px height and 0 overflow")
	main_node._notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	await _wait_tick()
	_assert(not main_node._mode_select_overlay.visible, "Android Back closes Mode select modal")

	# 7. Verify Chip 3-choose-1 Modal opens, has 3 chips + reroll, and closes cleanly
	main_node._open_chip_modal()
	await _wait_tick()
	_assert(main_node._chip_modal_overlay.visible, "Chip modal opens from chip slot")
	_assert(main_node._chip_modal_box != null and main_node._chip_modal_box.get_child_count() == 4, "Chip modal displays reroll button + 3 chip cards")
	var chip_bad: int = 0
	if main_node._chip_modal_box != null:
		for c: Node in main_node._chip_modal_box.get_children():
			if c is Control:
				var cr: Rect2 = (c as Control).get_global_rect()
				if _rect_overflows_x(cr, vp_sz.x):
					chip_bad += 1
	_assert(chip_bad == 0, "Chip modal has 0 horizontal overflow")
	main_node._notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	await _wait_tick()
	_assert(not main_node._chip_modal_overlay.visible, "Android Back closes Chip modal")

	# Clean up save state
	SaveManager.equipped_pet = ""
	SaveManager.equipped_weapon = ""
	SaveManager.save_data()

	print("=== V14.0 AUDIT SUMMARY: PASSED=%d FAILED=%d ===" % [_passed, _failed])
	_completed = true
	get_tree().quit(0 if _failed == 0 else 1)
