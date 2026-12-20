extends Node

var _failures: Array[String] = []
var _passed: int = 0
var _completed: bool = false

func _enter_tree() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
		print("[PASS] " + msg)
	else:
		_failures.append(msg)
		push_error("[FAIL] " + msg)
		print("[FAIL] " + msg)

func _wait_tick() -> void:
	await get_tree().create_timer(0.05, true, false, true).timeout

func _start_watchdog(timeout_sec: float = 15.0) -> void:
	await get_tree().create_timer(timeout_sec, true, false, true).timeout
	if not _completed:
		var msg: String = "Smoke test watchdog timeout after %.1fs" % timeout_sec
		_failures.append(msg)
		push_error("[FAIL] " + msg)
		print("[FAIL] " + msg)
		print("=== QA SUMMARY: PASSED=%d FAILED=%d ===" % [_passed, _failures.size()])
		get_tree().quit(1)

func _rect_overflows_x(r: Rect2, vp_w: float) -> bool:
	return r.position.x < -1.0 or r.end.x > vp_w + 1.0

func run_all(main_node: Node) -> void:
	print("=== DEADZONE PROTOCOL AUTOMATED QA SMOKE SUITE ===")
	_start_watchdog(15.0)
	await _wait_tick()
	await _wait_tick()

	var vp_rect: Rect2 = main_node.get_viewport().get_visible_rect()

	# 1. InputMap verification (keyboard + gamepad + pause)
	_assert(InputMap.has_action(&"class_skill"), "InputMap has class_skill")
	_assert(InputMap.has_action(&"class_ultimate"), "InputMap has class_ultimate")
	_assert(InputMap.has_action(&"pause_game"), "InputMap has pause_game")
	var has_joy_skill: bool = false
	for ev: InputEvent in InputMap.action_get_events(&"class_skill"):
		if ev is InputEventJoypadButton:
			has_joy_skill = true
	_assert(has_joy_skill, "class_skill has gamepad button binding")

	# 2. Boot state: default unequipped pet + clean main menu + top bar layout check
	_assert(SaveManager.equipped_pet == "", "Default equipped_pet is empty on boot")
	_assert(main_node._menu_overlay.visible, "Main menu is visible on boot")

	var cfg_row: Control = main_node._menu_cfg_row as Control
	var priv_btn: Control = main_node._menu_privacy_btn as Control
	var codex_btn: Control = main_node._menu_codex_btn as Control
	_assert(cfg_row != null and priv_btn != null and codex_btn != null, "Main menu top bar controls exist")
	if cfg_row != null and priv_btn != null and codex_btn != null:
		var r_cfg: Rect2 = cfg_row.get_global_rect()
		var r_priv: Rect2 = priv_btn.get_global_rect()
		var r_codex: Rect2 = codex_btn.get_global_rect()
		var top_overflows: int = 0
		if _rect_overflows_x(r_cfg, vp_rect.size.x):
			top_overflows += 1
		if _rect_overflows_x(r_priv, vp_rect.size.x):
			top_overflows += 1
		if _rect_overflows_x(r_codex, vp_rect.size.x):
			top_overflows += 1
		for child: Node in cfg_row.get_children():
			if child is Control and (child as Control).visible:
				var cr: Rect2 = (child as Control).get_global_rect()
				if _rect_overflows_x(cr, vp_rect.size.x):
					top_overflows += 1
		var top_overlaps: int = 0
		if r_cfg.intersects(r_priv):
			top_overlaps += 1
		if r_cfg.intersects(r_codex):
			top_overlaps += 1
		if r_priv.intersects(r_codex):
			top_overlaps += 1
		for child: Node in cfg_row.get_children():
			if child is Control and (child as Control).visible:
				var cr: Rect2 = (child as Control).get_global_rect()
				if cr.intersects(r_priv) or cr.intersects(r_codex):
					top_overlaps += 1
		if top_overflows > 0 or top_overlaps > 0:
			print("[DIAG] vp=%s cfg=%s priv=%s codex=%s" % [str(vp_rect.size), str(r_cfg), str(r_priv), str(r_codex)])
		_assert(top_overflows == 0, "Main menu top bar has 0 horizontal overflows")
		_assert(top_overlaps == 0, "Main menu top bar has 0 overlaps")

	# 2b. Fixed/Dynamic VirtualJoystick toggle via settings toggle button + SaveManager
	var joy_btn: Button = null
	var search_roots: Array[Node] = []
	if cfg_row != null:
		search_roots.append(cfg_row)
	if main_node._settings_overlay != null:
		search_roots.append(main_node._settings_overlay)
	var stack: Array[Node] = search_roots.duplicate()
	while not stack.is_empty():
		var cur_n: Node = stack.pop_back()
		if cur_n is Button and (cur_n as Button).text.begins_with("摇杆:"):
			joy_btn = cur_n as Button
			break
		for ch: Node in cur_n.get_children():
			stack.append(ch)
	_assert(joy_btn != null and main_node._virtual_joystick != null, "Joystick mode toggle button and VirtualJoystick exist")
	if joy_btn != null and main_node._virtual_joystick != null:
		var orig_fixed: bool = SaveManager.fixed_joystick
		var orig_mode: int = main_node._virtual_joystick.joystick_mode
		joy_btn.pressed.emit()
		await _wait_tick()
		var expected_mode_1: int = VirtualJoystick.JOYSTICK_FIXED if SaveManager.fixed_joystick else VirtualJoystick.JOYSTICK_DYNAMIC
		_assert(SaveManager.fixed_joystick == (not orig_fixed) and main_node._virtual_joystick.joystick_mode == expected_mode_1 and main_node._virtual_joystick.joystick_mode != orig_mode, "Joystick toggle switches SaveManager and VirtualJoystick mode")
		joy_btn.pressed.emit()
		await _wait_tick()
		_assert(SaveManager.fixed_joystick == orig_fixed and main_node._virtual_joystick.joystick_mode == orig_mode, "Joystick toggle restores original mode cleanly")

	# 3. Pet Shop filter check (no '全部' tab, 5 class tabs, 0 overflow) + Android Back key interception
	main_node._open_pet_shop_modal()
	await _wait_tick()
	_assert(main_node._pet_shop_overlay.visible, "Pet shop modal opens")
	var filter_labels: Array[String] = []
	for c: Node in main_node._pet_shop_box.get_children():
		if c is HFlowContainer:
			for b: Node in c.get_children():
				if b is Button:
					filter_labels.append((b as Button).text)
	_assert(not filter_labels.has("全部"), "Pet shop has no '全部' tab")
	_assert(filter_labels.size() == 5, "Pet shop has exactly 5 class tabs")
	# Simulate Android Back button while Pet Shop is open: must close Pet Shop, NOT show exit toast
	main_node._last_back_press_msec = 0
	main_node._notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	await _wait_tick()
	_assert(not main_node._pet_shop_overlay.visible, "Android Back closes Pet Shop modal")
	_assert(main_node._last_back_press_msec == 0, "Android Back in Pet Shop does not leak to exit prompt")

	# 3b. Milestones modal check (opens, 17 milestones, 0 horizontal overflows, Android Back closes cleanly)
	main_node._open_milestones_modal()
	await _wait_tick()
	_assert(main_node._milestones_overlay != null and main_node._milestones_overlay.visible, "Milestones modal opens")
	var milestone_cards: int = 0
	var milestone_overflows: int = 0
	if main_node._milestones_box != null:
		for c: Node in main_node._milestones_box.get_children():
			if c is PanelContainer:
				milestone_cards += 1
			if c is Control and (c as Control).visible:
				var mr: Rect2 = (c as Control).get_global_rect()
				if _rect_overflows_x(mr, vp_rect.size.x):
					milestone_overflows += 1
	_assert(milestone_cards == 17, "Milestones modal displays all 17 milestones")
	_assert(milestone_overflows == 0, "Milestones modal has 0 horizontal overflows")
	main_node._last_back_press_msec = 0
	main_node._notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	await _wait_tick()
	_assert(not main_node._milestones_overlay.visible, "Android Back closes Milestones modal")
	_assert(main_node._last_back_press_msec == 0, "Android Back in Milestones does not leak to exit prompt")

	# 4. Start run + OnboardingGuide start + simulate mid-run progress + atomic snapshot save & restore
	SaveManager.clear_mid_run()
	SaveManager.first_run_done = false
	SaveManager.selected_difficulty = "hard"
	main_node._on_start_run_pressed()
	await _wait_tick()
	_assert(main_node._run_started, "Run started successfully")
	_assert(not SaveManager.has_mid_run(), "Starting new run clears old mid-run snapshot")
	_assert(main_node._onboarding_guide != null and main_node._onboarding_guide._active and main_node._onboarding_guide._root.visible, "OnboardingGuide starts on first run")

	# Mutate run state to simulate 6 minutes of combat
	main_node.spawner.elapsed_sec = 365.0
	main_node.spawner.loop_elapsed_sec = 365.0
	main_node.spawner.wave_index = 4
	main_node.player.level = 9
	main_node.player.kills = 412
	main_node.player.hp = 88.0
	main_node.player.max_hp = 135.0
	main_node.weapons.weapons["rifle"] = 4
	main_node.weapons.passives["drum"] = 3
	main_node._run_score = 9876
	# Simulate app going to background -> must save mid-run snapshot and open pause modal
	main_node._notification(NOTIFICATION_APPLICATION_PAUSED)
	await _wait_tick()
	_assert(SaveManager.has_mid_run(), "App pause persists mid-run snapshot")
	_assert(main_node._pause_overlay.visible, "App pause opens pause modal during run")

	# Simulate cold restart back to main menu & verify Resume button appears without overflow
	main_node._pause_overlay.visible = false
	main_node._open_main_menu()
	await _wait_tick()
	_assert(SaveManager.has_mid_run(), "Mid-run snapshot survives returning to main menu")
	var found_resume_btn: bool = false
	var menu_overflows: int = 0
	for c: Node in main_node._talent_grid.get_children():
		if c is HBoxContainer:
			for b: Node in c.get_children():
				if b is Button and (b as Button).text.begins_with("▶ 继续上次行动"):
					found_resume_btn = true
		if c is Control:
			var r: Rect2 = (c as Control).get_global_rect()
			if _rect_overflows_x(r, vp_rect.size.x):
				menu_overflows += 1
	_assert(found_resume_btn, "Main menu displays Resume Saved Run button")
	_assert(menu_overflows == 0, "Main menu with Resume button has 0 horizontal overflows")

	# Reset runtime state to defaults, then restore via _resume_saved_run()
	main_node.spawner.elapsed_sec = 0.0
	main_node.player.level = 1
	main_node.player.kills = 0
	main_node.weapons.weapons["rifle"] = 1
	main_node._run_score = 0
	main_node._resume_saved_run()
	await _wait_tick()
	_assert(main_node._run_started and not main_node._menu_overlay.visible, "Resume saved run enters combat")
	_assert(main_node.player.level == 9 and main_node.player.kills == 412, "Resume restores exact player level and kills")
	_assert(int(main_node.spawner.elapsed_sec) == 365, "Resume restores exact elapsed time")
	_assert(int(main_node.weapons.weapons["rifle"]) == 4, "Resume restores exact weapon levels")
	_assert(main_node._run_score == 9876, "Resume restores exact run score")

	# 5. Finish run must clear mid-run snapshot and stop OnboardingGuide
	main_node._finish_run(false)
	await _wait_tick()
	_assert(not SaveManager.has_mid_run(), "Finish run clears mid-run snapshot")
	_assert(main_node._onboarding_guide != null and not main_node._onboarding_guide._active, "OnboardingGuide stops cleanly on _finish_run()")

	_completed = true
	print("=== QA SUMMARY: PASSED=%d FAILED=%d ===" % [_passed, _failures.size()])
	get_tree().quit(0 if _failures.is_empty() else 1)
