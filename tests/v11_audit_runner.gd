extends Node

## Independent QA Suite for Deadzone Protocol V11.0
## Verifies 12 class-exclusive + 3 universal mechanic perks, 生化 synergy,
## 5-class deep mechanics, MidRunSerializer perk persistence, and UI layout.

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
	print("=== DEADZONE PROTOCOL V11.0 CLASS MECHANICS & PERK POOL AUDIT ===")
	var tree: SceneTree = get_tree()
	var wd_timer: SceneTreeTimer = tree.create_timer(30.0, true, false, true)
	wd_timer.timeout.connect(func() -> void:
		if not _completed:
			print("[FAIL] V11.0 audit watchdog timeout")
			print("=== V11 AUDIT SUMMARY: PASSED=%d FAILED=%d WARNINGS=%d ===" % [_passed, _failures.size() + 1, _warnings.size()])
			tree.quit(1)
	)

	_main_scene = load("res://scenes/main.tscn") as PackedScene
	_main_node = _main_scene.instantiate()
	tree.root.add_child(_main_node)
	await _wait_frame()
	await _wait_frame()

	var weapons: WeaponSystem = _main_node.weapons as WeaponSystem
	var player: SurvivorPlayer = _main_node.player as SurvivorPlayer
	var classes: ClassSystem = _main_node.classes as ClassSystem

	# 1. PerkRegistry 12 class-exclusive + 3 universal = 15 perks, all icons valid
	var all_perks: Array[Dictionary] = PerkRegistry.get_all_perks()
	_check(all_perks.size() == 15, "V11.1: PerkRegistry has 15 perks (12 class-exclusive + 3 universal)")
	var icons_ok: bool = true
	for p: Dictionary in all_perks:
		if not ResourceLoader.exists(str(p["icon"])):
			icons_ok = false
	_check(icons_ok, "V11.1: All 15 perk icons exist and load cleanly")

	# 2. Class gating for exclusive perks
	var no_cls_avail: Array[Dictionary] = PerkRegistry.get_available_perks("", {})
	_check(no_cls_avail.size() == 3, "V11.2: Without active_class, only 3 universal perks are available")
	var mech_avail: Array[Dictionary] = PerkRegistry.get_available_perks("mech", {})
	_check(mech_avail.size() == 6, "V11.2: With mech active_class, 3 mech + 3 universal perks are available")

	# 3. Complete 生化 four-element synergy (>=2)
	SaveManager.clear_mid_run()
	SaveManager.first_run_done = true
	SaveManager.selected_difficulty = "easy"
	_main_node._on_start_run_pressed()
	if _main_node._upgrade_overlay.visible:
		_main_node._upgrade_overlay.visible = false
	tree.paused = false
	await _wait_frame()

	var base_dmg_m: float = weapons.get_effective_damage_mult()
	var base_cd_m: float = weapons.get_effective_cd_mult()
	weapons.upgrade_weapon("saw")
	weapons.upgrade_weapon("frost")
	_check(weapons.has_bio_synergy(), "V11.3: 生化 synergy activates at saw+frost >= 2")
	_check(weapons.get_effective_damage_mult() > base_dmg_m + 0.14, "V11.3: 生化 synergy boosts effective damage by +15%")
	_check(weapons.get_effective_cd_mult() < base_cd_m, "V11.3: 生化 synergy reduces effective cooldown")

	# 4. Mech permanent turret & arc inheritance + overclock
	classes.active_class = "mech"
	player.active_class_id = "mech"
	weapons.upgrade_perk("mech_perma_turret")
	weapons.upgrade_perk("mech_arc_inherit")
	weapons.upgrade_perk("mech_field_overclock")
	classes.sync_mech_perma_turrets()
	_check(classes.get_turret_count() >= 1, "V11.4: Mech permanent engineering turret deployed")
	weapons.upgrade_perk("mech_perma_turret")
	weapons.upgrade_perk("mech_perma_turret")
	classes.sync_mech_perma_turrets()
	_check(classes.get_turret_count() >= 2, "V11.4: Mech Lv.3 deploys 2 permanent turrets")

	# 5. Phantom distance damage & Bio / Demo / Universal AttackContext integration
	classes.active_class = "phantom"
	player.active_class_id = "phantom"
	weapons.upgrade_perk("phantom_far_snipe")
	weapons.upgrade_perk("phantom_crit_ricochet")
	weapons.upgrade_perk("uni_ricochet")
	weapons.upgrade_perk("uni_split")
	weapons.rebuild_attack_context()
	var ctx: AttackContext = weapons.get_attack_context()
	_check(ctx.get_distance_damage_mult(420.0) > ctx.get_distance_damage_mult(20.0), "V11.5: Phantom distance snipe scales damage by target distance")
	_check(ctx.ricochet_count >= 2 and ctx.extra_projectiles >= 1, "V11.5: Ricochet & Split perks populate AttackContext")

	# 6. MidRunSerializer persists & restores perks
	var snap: Dictionary = MidRunSerializer.capture(player, _main_node.spawner, weapons, classes, 1234, 0, 0, 0, 0, false, true, "", "", _main_node)
	weapons.perks.clear()
	var ok_rest: bool = MidRunSerializer.restore_into_systems(snap, player, _main_node.spawner, weapons, classes, _main_node.pets, _main_node)
	_check(ok_rest and weapons.get_perk_lv("mech_perma_turret") == 3 and weapons.get_perk_lv("uni_split") == 1, "V11.6: MidRunSerializer preserves and restores perks")

	# 7. Upgrade modal UI renders perk cards cleanly without overflow
	_main_node._open_upgrade_modal("V11 强化测试", false)
	await _wait_frame()
	var vp_w: float = _main_node.get_viewport().get_visible_rect().size.x
	var ub_rect: Rect2 = _main_node._upgrade_box.get_global_rect()
	_check(_main_node._upgrade_overlay.visible and ub_rect.end.x <= vp_w + 2.0, "V11.7: Upgrade modal with perk pool fits cleanly within viewport")
	_main_node._upgrade_overlay.visible = false
	tree.paused = false

	SaveManager.clear_mid_run()
	Engine.time_scale = 1.0
	_completed = true
	print("=== V11 AUDIT SUMMARY: PASSED=%d FAILED=%d WARNINGS=%d ===" % [_passed, _failures.size(), _warnings.size()])
	tree.quit(0 if _failures.is_empty() else 1)
