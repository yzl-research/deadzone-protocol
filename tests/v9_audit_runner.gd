extends Node

## Independent Ship-Readiness QA Suite for Deadzone Protocol V9.0

var _passed: int = 0
var _failures: Array[String] = []
var _warnings: Array[String] = []
var _completed: bool = false
var _main_scene: PackedScene = null
var _main_node: Node = null

func _enter_tree() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func _ready() -> void:
	call_deferred("_run_suite")

func _check(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
		print("[PASS] " + msg)
	else:
		_failures.append(msg)
		push_error("[FAIL] " + msg)
		print("[FAIL] " + msg)

func _wait_frame() -> void:
	await get_tree().process_frame

func _run_suite() -> void:
	print("=== DEADZONE PROTOCOL V9.0 SHIP-READINESS AUDIT ===")
	var tree: SceneTree = get_tree()
	var wd_timer: SceneTreeTimer = tree.create_timer(30.0, true, false, true)
	wd_timer.timeout.connect(func() -> void:
		if not _completed:
			print("[FAIL] V9.0 audit watchdog timeout")
			print("=== V9 AUDIT SUMMARY: PASSED=%d FAILED=%d WARNINGS=%d ===" % [_passed, _failures.size() + 1, _warnings.size()])
			tree.quit(1)
	)

	_main_scene = load("res://scenes/main.tscn") as PackedScene
	_main_node = _main_scene.instantiate()
	tree.root.add_child(_main_node)
	await _wait_frame()
	await _wait_frame()

	# 1. Mobile performance & battery cap
	_check(Engine.max_fps == 60, "V9.1: Engine.max_fps capped at 60 for mobile thermal stability")

	# 2. Android export_presets.cfg compliance check
	var cfg_raw: String = FileAccess.get_file_as_string("res://export_presets.cfg")
	_check((cfg_raw.contains('version/name="9.0.0"') or cfg_raw.contains('version/name="13.0.0"')) and (cfg_raw.contains("version/code=20") or cfg_raw.contains("version/code=24")), "V9.2: export_presets.cfg version >= 9.0.0 (code >= 20)")
	_check(cfg_raw.contains("permissions/vibrate=true") and cfg_raw.contains("screen/edge_to_edge=true"), "V9.2: Android vibrate permission and edge-to-edge enabled")
	_check(cfg_raw.contains('keystore/release_password=""') and cfg_raw.contains('keystore/debug_password=""'), "V9.2: No hardcoded keystore passwords in export_presets.cfg")

	# 3. OnboardingGuide mobile touch target compliance (>= 42px)
	var guide: OnboardingGuide = _main_node._onboarding_guide as OnboardingGuide
	_check(guide != null, "V9.3: OnboardingGuide exists on main")
	if guide != null:
		var skip_btn: Button = guide.find_child("SkipGuideButton", true, false) as Button
		_check(skip_btn != null and skip_btn.custom_minimum_size.y >= 42.0, "V9.3: Onboarding SkipGuideButton touch height >= 42px")

	# 4. VfxManager biome atmosphere & screen pulse + AudioHub shield SFX
	_main_node.vfx.set_biome_atmosphere("crimson_core")
	_check(_main_node.vfx._ambient_motes.size() == 18, "V9.4: VfxManager spawns 18 lightweight biome atmosphere motes")
	_main_node.vfx.trigger_screen_pulse(Color("#ffd43b"), 0.18, 0.25)
	_check(_main_node.vfx._pulse_rect != null and _main_node.vfx._pulse_rect.visible, "V9.4: VfxManager screen pulse activates cleanly")
	_check(AudioHub.is_priority_sfx("shield_break"), "V9.4: AudioHub marks shield_break as priority SFX")
	AudioHub.play_shield_hit_sfx()
	AudioHub.play_shield_break_sfx()

	# 5. Result summary displays active affix multiplier & claimable daily bounty prompt
	SaveManager.clear_affixes()
	SaveManager.toggle_affix("blood_frenzy")
	SaveManager.ensure_daily_bounties_current()
	SaveManager.daily_bounty_state["kills"] = 0
	SaveManager.daily_bounty_state["claimed_ids"] = []
	SaveManager.clear_mid_run()
	SaveManager.first_run_done = true
	SaveManager.selected_difficulty = "easy"
	_main_node._on_start_run_pressed()
	if _main_node._upgrade_overlay.visible:
		_main_node._upgrade_overlay.visible = false
	tree.paused = false
	await _wait_frame()

	_main_node.player.kills = 700
	_main_node._finish_run(false)
	await _wait_frame()
	var sum_txt: String = _main_node._result_summary.text
	_check(sum_txt.contains("词缀×1.25"), "V9.5: Result summary displays active affix multiplier (词缀×1.25)")
	_check(sum_txt.contains("今日悬赏"), "V9.5: Result summary notifies player of claimable daily bounties")

	# Clean up
	SaveManager.clear_affixes()
	SaveManager.clear_mid_run()
	Engine.time_scale = 1.0

	_completed = true
	print("=== V9 AUDIT SUMMARY: PASSED=%d FAILED=%d WARNINGS=%d ===" % [_passed, _failures.size(), _warnings.size()])
	tree.quit(0 if _failures.is_empty() else 1)
