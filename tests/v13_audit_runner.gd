extends Node

## Independent QA Suite for Deadzone Protocol V13.0 (Launch Readiness)
## Verifies MidRunSerializer armory weapon restore, Android >=42dp touch targets,
## main menu equipped weapon bar, square/wide weapon scaling, VFX pool caps, and export_presets.cfg.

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

func _collect_buttons(node: Node, out: Array[Button]) -> void:
	if node is Button and (node as Button).visible:
		out.append(node as Button)
	for ch: Node in node.get_children():
		_collect_buttons(ch, out)

func _count_overflow_x(node: Node, max_w: float) -> int:
	var ov: int = 0
	if node is Control:
		var ctrl: Control = node as Control
		if ctrl.visible:
			var r: Rect2 = ctrl.get_global_rect()
			if r.size.x > 1.0 and (r.position.x < -2.0 or r.position.x + r.size.x > max_w + 2.0):
				ov += 1
	for ch: Node in node.get_children():
		ov += _count_overflow_x(ch, max_w)
	return ov

func _run_suite() -> void:
	print("=== DEADZONE PROTOCOL V13.0 LAUNCH READINESS AUDIT ===")
	var tree: SceneTree = get_tree()
	var wd_timer: SceneTreeTimer = tree.create_timer(30.0, true, false, true)
	wd_timer.timeout.connect(func() -> void:
		if not _completed:
			print("[FAIL] V13.0 audit watchdog timeout")
			print("=== V13 AUDIT SUMMARY: PASSED=%d FAILED=%d WARNINGS=%d ===" % [_passed, _failures.size() + 1, _warnings.size()])
			tree.quit(1)
	)

	# 1. export_presets.cfg version sync
	var cfg_txt: String = FileAccess.get_file_as_string("res://export_presets.cfg")
	_check(cfg_txt.contains('version/name="13.0.0"') and cfg_txt.contains("version/code=24"), "V13.1: export_presets.cfg synced to version/name=13.0.0, code=24")

	# 2. Setup owned weapon & pet, instantiate main
	SaveManager.scrap_coins = 50000
	SaveManager.buy_or_equip_weapon("wpn_demo_gold", 13500)
	_main_scene = load("res://scenes/main.tscn") as PackedScene
	_main_node = _main_scene.instantiate()
	tree.root.add_child(_main_node)
	await _wait_frame()
	await _wait_frame()

	var vp_w: float = _main_node.get_viewport().get_visible_rect().size.x
	var player: SurvivorPlayer = _main_node.player as SurvivorPlayer
	var weapons: WeaponSystem = _main_node.weapons as WeaponSystem
	var vfx: VfxManager = _main_node.vfx as VfxManager

	# 3. Main menu equipped weapon bar & 0 overflow
	_main_node._refresh_talent_menu()
	await _wait_frame()
	_check(_count_overflow_x(_main_node._menu_overlay, vp_w) == 0, "V13.2: Main menu with equipped weapon bar has 0 horizontal overflow (w=%.0f)" % vp_w)

	# 4. Shop touch targets >= 42px across weapons & pets
	_main_node._open_armory_shop_modal("weapons")
	await _wait_frame()
	var btns: Array[Button] = []
	_collect_buttons(_main_node._pet_shop_overlay, btns)
	var min_h: float = 999.0
	for b: Button in btns:
		if b.text.contains("关闭"):
			continue
		min_h = minf(min_h, b.get_global_rect().size.y)
	_check(btns.size() >= 8 and min_h >= 42.0, "V13.3: All shop buttons meet >=42px touch target (min_h=%.1f)" % min_h)
	_check(_count_overflow_x(_main_node._pet_shop_overlay, vp_w) == 0, "V13.3: Unified shop has 0 horizontal overflow")
	_main_node._pet_shop_overlay.visible = false

	# 5. Square 128x128 weapon scale calibration & MidRunSerializer restore
	SaveManager.clear_mid_run()
	SaveManager.first_run_done = true
	SaveManager.selected_difficulty = "easy"
	_main_node._on_start_run_pressed()
	if _main_node._upgrade_overlay.visible:
		_main_node._upgrade_overlay.visible = false
	tree.paused = false
	await _wait_frame()

	_check(is_equal_approx(absf(player.weapon_sprite.scale.x), 0.18), "V13.4: Wide 256x128 armory weapon auto-scales to 0.18")
	var snap: Dictionary = MidRunSerializer.capture(
		player, _main_node.spawner, weapons, _main_node.classes,
		_main_node._run_score, _main_node._free_rerolls, _main_node._double_pick_lv_left,
		_main_node._serums_picked_run, _main_node._boss_kills_run,
		_main_node._infected_prompted_run, _main_node._trial_prompted,
		SaveManager.equipped_chip, SaveManager.equipped_pet, _main_node
	)
	_check(str(snap.get("equipped_weapon", "")) == "wpn_demo_gold", "V13.5: MidRunSerializer captures equipped_weapon")
	weapons.configure_armory_weapon({})
	player.set_held_weapon_override("", Color.WHITE)
	var restored: bool = MidRunSerializer.restore_into_systems(snap, player, _main_node.spawner, weapons, _main_node.classes, _main_node.pets, _main_node)
	_check(restored and weapons.armory_weapon_id == "wpn_demo_gold", "V13.5: MidRunSerializer restores armory_weapon_id cleanly")

	# 6. VFX pool cap stress test (220+ bursts)
	for i: int in range(60):
		vfx.spawn_energy_trail(player.global_position, Vector2(300, 0), Color("#ffd43b"), 6.0, 0.25)
		vfx.spawn_crescent_afterimage(player.global_position, 0.2, 90.0, Color("#ff6eb4"))
		vfx.spawn_ground_rune(player.global_position, 80.0, Color("#ff922b"), 0.8)
		vfx.spawn_sky_strike(player.global_position, Color("#70f0ff"), 68.0)
		vfx.spawn_dragon_beam(player.global_position, 0.0, 320.0, Color("#ffd43b"))
	_check(
		vfx._trails.size() <= VfxManager.MAX_TRAILS
		and vfx._crescents.size() <= VfxManager.MAX_CRESCENTS
		and vfx._runes.size() <= VfxManager.MAX_RUNES
		and vfx._sky_strikes.size() <= VfxManager.MAX_SKY_STRIKES
		and vfx._dragon_beams.size() <= VfxManager.MAX_DRAGON_BEAMS,
		"V13.6: VfxManager enforces strict pool caps under heavy burst load"
	)

	_main_node._finish_run(false)
	SaveManager.equipped_weapon = ""
	SaveManager.equipped_pet = ""
	SaveManager.save_data()
	_completed = true
	print("=== V13 AUDIT SUMMARY: PASSED=%d FAILED=%d WARNINGS=%d ===" % [_passed, _failures.size(), _warnings.size()])
	tree.quit(0 if _failures.is_empty() else 1)
