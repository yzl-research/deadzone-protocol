extends Node

## Independent QA Suite for Deadzone Protocol V8.0
## Tests Daily Bounties, Challenge Affixes, Persistence, Mid-Run Resume,
## AudioHub Priority Protection & Synth Streams, VfxManager Impacts,
## and BountyModalUI Responsive Layout + Android Back Routing.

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

func _rect_overflows_x(r: Rect2, vp_w: float) -> bool:
	return r.position.x < -1.0 or r.end.x > vp_w + 1.0

func _run_suite() -> void:
	print("=== DEADZONE PROTOCOL V8.0 QA AUDIT ===")
	var tree: SceneTree = get_tree()
	var wd_timer: SceneTreeTimer = tree.create_timer(30.0, true, false, true)
	wd_timer.timeout.connect(func() -> void:
		if not _completed:
			print("[FAIL] V8.0 audit watchdog timeout")
			print("=== V8 AUDIT SUMMARY: PASSED=%d FAILED=%d WARNINGS=%d ===" % [_passed, _failures.size() + 1, _warnings.size()])
			tree.quit(1)
	)

	_main_scene = load("res://scenes/main.tscn") as PackedScene
	_main_node = _main_scene.instantiate()
	tree.root.add_child(_main_node)
	await _wait_frame()
	await _wait_frame()

	var vp_rect: Rect2 = _main_node.get_viewport().get_visible_rect()

	# 1. Daily Bounties deterministic generation & date rollover
	var today_str: String = Time.get_date_string_from_system()
	var b_day1: Array[Dictionary] = BountyAffixSystem.get_daily_bounties(today_str)
	var b_day1_b: Array[Dictionary] = BountyAffixSystem.get_daily_bounties(today_str)
	var b_day2: Array[Dictionary] = BountyAffixSystem.get_daily_bounties("2099-01-01")
	_check(b_day1.size() == 3, "V8.1: Daily bounties generates exactly 3 missions")
	_check(str(b_day1[0]["id"]) == str(b_day1_b[0]["id"]) and str(b_day1[1]["id"]) == str(b_day1_b[1]["id"]), "V8.1: Daily bounties deterministic for same date")
	_check(b_day2.size() == 3, "V8.1: Next day generates 3 bounties")

	# 2. SaveManager daily bounty progress, rollover reset, claim & claim-all
	SaveManager.ensure_daily_bounties_current(today_str)
	SaveManager.daily_bounty_state = {
		"date": today_str, "kills": 0, "boss_kills": 0, "best_run_sec": 0,
		"evolutions": 0, "synergies": 0, "affix_runs": 0, "claimed_ids": []
	}
	SaveManager.record_bounty_progress({"kills": 650, "boss_kills": 2, "best_run_sec": 320, "evolutions": 3, "synergies": 2, "affix_runs": 1})
	var sum_before: Dictionary = SaveManager.get_bounty_summary()
	_check(int(sum_before["completed"]) == 3 and int(sum_before["claimable"]) == 3, "V8.2: All 3 daily bounties marked completed & claimable")
	var coins_before_claim: int = SaveManager.scrap_coins
	var single_id: String = str(b_day1[0]["id"])
	var single_reward: int = SaveManager.claim_bounty(single_id)
	_check(single_reward > 0 and SaveManager.scrap_coins == coins_before_claim + single_reward, "V8.2: claim_bounty awards exact scrap_coins")
	_check(SaveManager.claim_bounty(single_id) == 0, "V8.2: Double claiming same bounty returns 0")
	var all_res: Dictionary = SaveManager.claim_all_bounties()
	_check(int(all_res["count"]) == 2 and int(all_res["total_coins"]) > 0, "V8.2: claim_all_bounties claims remaining 2 bounties")
	_check(int(SaveManager.get_bounty_summary()["claimable"]) == 0, "V8.2: Zero claimable bounties after claim_all")

	# Date rollover reset (simulate advancing from yesterday to a new date)
	SaveManager.daily_bounty_state["date"] = "2020-01-01"
	SaveManager.ensure_daily_bounties_current("2020-01-02")
	_check(int(SaveManager.daily_bounty_state.get("kills", -1)) == 0 and (SaveManager.daily_bounty_state.get("claimed_ids", []) as Array).is_empty(), "V8.2: Date rollover resets daily bounty progress & claims")

	# Restore current date for UI tests
	SaveManager.ensure_daily_bounties_current()

	# 3. Challenge Affix stacking, combat modifiers & coin multiplier
	SaveManager.clear_affixes()
	_check(SaveManager.toggle_affix("blood_frenzy") == true, "V8.3: Toggle blood_frenzy ON")
	_check(SaveManager.toggle_affix("fragile_core") == true, "V8.3: Toggle fragile_core ON")
	var mods: Dictionary = SaveManager.get_active_affix_mods()
	_check(int(mods["count"]) == 2, "V8.3: Combined affix count == 2")
	_check(is_equal_approx(float(mods["spd_mult"]), 1.22), "V8.3: Combined spd_mult == 1.22")
	_check(is_equal_approx(float(mods["player_hp_mult"]), 0.75), "V8.3: Combined player_hp_mult == 0.75")
	_check(is_equal_approx(float(mods["player_dmg_mult"]), 1.20), "V8.3: Combined player_dmg_mult == 1.20")
	_check(is_equal_approx(float(mods["coin_mult"]), 1.50), "V8.3: Combined coin_mult == 1.50 (+25% + +25%)")
	_check(is_equal_approx(float(mods["score_mult"]), 1.40), "V8.3: Combined score_mult == 1.40 (+20% + +20%)")

	# Save & reload persistence check
	SaveManager.save_data()
	SaveManager.active_affixes.clear()
	SaveManager.load_data()
	_check(SaveManager.active_affixes.has("blood_frenzy") and SaveManager.active_affixes.has("fragile_core"), "V8.3: Active affixes persist across save/load")

	# 4. Main Menu Bounty Button & Modal UI Layout + Android Back
	var bounty_btn: Button = _main_node._menu_bounty_btn as Button
	_check(bounty_btn != null and bounty_btn.visible, "V8.4: Main menu Bounty button exists and is visible")
	if bounty_btn != null:
		var br: Rect2 = bounty_btn.get_global_rect()
		_check(not _rect_overflows_x(br, vp_rect.size.x), "V8.4: Main menu Bounty button has 0 horizontal overflow (rect=%s vp_w=%.1f)" % [str(br), vp_rect.size.x])
		_check(br.size.y >= 42.0, "V8.4: Main menu Bounty button touch height >= 42px")

	_main_node._open_bounty_modal()
	await _wait_frame()
	var modal: BountyModalUI = _main_node._bounty_modal as BountyModalUI
	_check(modal != null and modal.is_modal_open(), "V8.4: BountyModalUI opens cleanly")
	if modal != null:
		var close_btn: Button = modal.find_child("CloseBountyModalBtn", true, false) as Button
		_check(close_btn != null and close_btn.visible, "V8.4: CloseBountyModalBtn visible inside modal")
		if close_btn != null:
			_check(not _rect_overflows_x(close_btn.get_global_rect(), vp_rect.size.x), "V8.4: CloseBountyModalBtn has 0 horizontal overflow")
		var clr_btn: Button = modal.find_child("ClearAffixesBtn", true, false) as Button
		_check(clr_btn != null and clr_btn.visible, "V8.4: ClearAffixesBtn visible when affixes active")
		# Test Android Back closes modal without quitting
		_main_node._last_back_press_msec = 0
		_main_node._notification(NOTIFICATION_WM_GO_BACK_REQUEST)
		await _wait_frame()
		_check(not modal.is_modal_open(), "V8.4: Android Back closes BountyModalUI cleanly")

	# 5. Combat Affix Application + Mid-Run Serialization + AudioHub & VfxManager
	SaveManager.clear_mid_run()
	SaveManager.first_run_done = true
	SaveManager.selected_difficulty = "easy"
	_main_node._on_start_run_pressed()
	if _main_node._upgrade_overlay.visible:
		_main_node._upgrade_overlay.visible = false
	tree.paused = false
	await _wait_frame()

	_check(is_equal_approx(_main_node.spawner.affix_spd_mult, 1.22), "V8.5: Spawner applies affix_spd_mult=1.22 on run start")
	_check(is_equal_approx(_main_node.spawner.affix_score_mult, 1.40), "V8.5: Spawner applies affix_score_mult=1.40 on run start")
	_check(_main_node.player.damage_mult >= 1.19, "V8.5: Player receives fragile_core +20% damage_mult")

	# Mid-run save & restore preserves active_affixes
	_main_node._save_mid_run_snapshot()
	SaveManager.active_affixes.clear()
	var snap: Dictionary = SaveManager.load_mid_run()
	_check(snap.has("active_affixes") and (snap["active_affixes"] as Array).size() == 2, "V8.5: Mid-run snapshot captures active_affixes")
	_main_node._resume_saved_run()
	await _wait_frame()
	_check(SaveManager.active_affixes.size() == 2 and is_equal_approx(_main_node.spawner.affix_spd_mult, 1.22), "V8.5: Mid-run resume restores active_affixes and spawner multipliers")

	# AudioHub priority & synth streams + VfxManager evolution/synergy impacts
	_check(AudioHub.is_priority_sfx("evolve_heavy") and AudioHub.is_priority_sfx("synergy_unlock"), "V8.6: AudioHub marks evolve_heavy and synergy_unlock as priority SFX")
	_check(not AudioHub.is_priority_sfx("hit") and not AudioHub.is_priority_sfx("xp"), "V8.6: AudioHub keeps hit/xp as non-priority SFX")
	_check(AudioHub._streams.has("evolve_heavy") and AudioHub._streams.has("synergy_unlock"), "V8.6: AudioHub generated procedural evolve_heavy and synergy_unlock AudioStreamWAV")
	AudioHub.play_evolution_sfx("rifle")
	AudioHub.play_synergy_sfx("arc")
	_main_node._on_weapon_evolved("加特林重机枪")
	_main_node._on_dual_synergy_unlocked("饱和火力网")
	_check(_main_node._run_evolutions >= 1 and _main_node._run_synergies >= 1, "V8.6: Run evolution and synergy counters increment")
	await _wait_frame()
	Engine.time_scale = 1.0

	# Clean up
	_main_node._finish_run(false)
	SaveManager.clear_affixes()
	SaveManager.clear_mid_run()

	_completed = true
	print("=== V8 AUDIT SUMMARY: PASSED=%d FAILED=%d WARNINGS=%d ===" % [_passed, _failures.size(), _warnings.size()])
	tree.quit(0 if _failures.is_empty() else 1)
