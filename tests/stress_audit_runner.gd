extends Node

## Standalone QA Stress & Edge-Case Audit Runner for Deadzone Protocol v7.9.
## Run with autoloads intact via a minimal launcher scene:
##   Godot --headless --resolution 720x1280 --path . --scene /tmp/stress_launch.tscn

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
		print("[FAIL] " + msg)

func _warn(msg: String) -> void:
	_warnings.append(msg)
	print("[WARN] " + msg)

func _wait_frame() -> void:
	await get_tree().process_frame

func _clear_zombies(spawner: ZombieSpawner) -> void:
	for z: ZombieUnit in spawner.active_zombies:
		if is_instance_valid(z):
			z.active = false
			z.visible = false
	spawner.active_zombies.clear()
	spawner.active_boss = null
	spawner._acid_shots.clear()
	spawner._hazard_pools.clear()

func _fresh_main(start_run: bool = true, diff: String = "endless", equip_pet_id: String = "") -> Node:
	var tree: SceneTree = get_tree()
	tree.paused = false
	if is_instance_valid(_main_node):
		_main_node.queue_free()
		await _wait_frame()
	_main_node = _main_scene.instantiate()
	tree.root.add_child(_main_node)
	await _wait_frame()
	await _wait_frame()
	if start_run:
		SaveManager.clear_mid_run()
		SaveManager.first_run_done = true
		SaveManager.selected_difficulty = diff
		if equip_pet_id != "":
			SaveManager.equipped_pet = equip_pet_id
		_main_node._on_start_run_pressed()
		if _main_node._upgrade_overlay.visible:
			_main_node._upgrade_overlay.visible = false
		tree.paused = false
		await _wait_frame()
	return _main_node

func _run_suite() -> void:
	print("=== DEADZONE PROTOCOL V7.9 STRESS & EDGE-CASE AUDIT ===")
	var tree: SceneTree = get_tree()

	var wd_timer: SceneTreeTimer = tree.create_timer(42.0, true, false, true)
	wd_timer.timeout.connect(func() -> void:
		if not _completed:
			print("[FAIL] Stress audit watchdog timeout after 42s")
			print("=== AUDIT SUMMARY: PASSED=%d FAILED=%d WARNINGS=%d ===" % [_passed, _failures.size() + 1, _warnings.size()])
			tree.quit(1)
	)

	_main_scene = load("res://scenes/main.tscn") as PackedScene
	_check(_main_scene != null, "Loaded res://scenes/main.tscn")
	if _main_scene == null:
		tree.quit(1)
		return

	# Snapshot original save state
	var orig_equipped_pet: String = SaveManager.equipped_pet
	var orig_equipped_chip: String = SaveManager.equipped_chip
	var orig_diff: String = SaveManager.selected_difficulty
	var orig_infected_unlocked: bool = SaveManager.infected_unlocked
	var orig_owned_pets: Array = SaveManager.owned_pets.duplicate()
	var orig_first_run_done: bool = SaveManager.first_run_done
	var orig_best_kills: int = SaveManager.best_kills
	var orig_boss_kills: int = SaveManager.boss_kills
	var orig_selected_biome: String = SaveManager.selected_biome
	var orig_scrap_coins: int = SaveManager.scrap_coins
	var orig_best_time_sec: int = SaveManager.best_time_sec
	var orig_best_scores: Dictionary = SaveManager.best_scores.duplicate()
	var orig_best_endless_loop: int = SaveManager.best_endless_loop
	var orig_claimed_milestones: Array[String] = SaveManager.claimed_milestones.duplicate()

	var main_node: Node = await _fresh_main(true, "endless")

	# =========================================================================
	# SUITE A: ALL 20 PET DEFINITIONS & RUNTIME ABILITY STRESS
	# =========================================================================
	print("\n--- SUITE A: 20 PET DEFINITIONS & ABILITY STRESS ---")
	var pet_defs: Array[Dictionary] = PetSystem.get_pet_defs()
	_check(pet_defs.size() == 20, "PetSystem.get_pet_defs() has exactly 20 pets (got %d)" % pet_defs.size())
	var valid_abilities: Array[String] = ["drone", "hound", "salamander", "owl", "broodling", "crab", "turtle", "cat", "wolf", "dragon"]
	var pets_node: PetSystem = main_node.pets as PetSystem
	var spawner: ZombieSpawner = main_node.spawner as ZombieSpawner
	var player: SurvivorPlayer = main_node.player as SurvivorPlayer
	var pickups: PickupManager = main_node.pickups as PickupManager

	var missing_pet_sprites: Array[String] = []
	var unhandled_pet_abilities: Array[String] = []
	var pet_attack_failures: Array[String] = []

	for pd: Dictionary in pet_defs:
		var pid: String = str(pd.get("id", ""))
		var sp_path: String = str(pd.get("sprite", ""))
		var ab: String = str(pd.get("ability", ""))
		if sp_path == "" or not ResourceLoader.exists(sp_path) or not (load(sp_path) is Texture2D):
			missing_pet_sprites.append("%s -> %s" % [pid, sp_path])
		if not valid_abilities.has(ab):
			unhandled_pet_abilities.append("%s -> %s" % [pid, ab])

		_clear_zombies(spawner)
		player.alive = true
		player.hp = player.max_hp
		player.global_position = Vector2.ZERO
		for zi: int in range(6):
			var zpos: Vector2 = Vector2.from_angle(TAU * float(zi) / 6.0) * 140.0
			spawner.spawn_by_kind("walker", zpos)
		if ab == "crab":
			pickups.spawn_xp(Vector2(180.0, 0.0), 15)

		pets_node.setup_pet(pid)
		if pets_node._pet_tex == null:
			missing_pet_sprites.append("%s (_pet_tex null after setup_pet)" % pid)

		pets_node._atk_cd = 0.0
		pets_node._shield_cd = 0.0
		pets_node._atk_flash = 0.0
		var flashed: bool = false
		for _t: int in range(15):
			pets_node._process(0.05)
			if pets_node._atk_flash > 0.0:
				flashed = true
		if ab == "broodling":
			for _k: int in range(40):
				pets_node.on_enemy_killed(Vector2(90.0, 0.0))
			for _t2: int in range(10):
				pets_node._process(0.05)
		if not flashed:
			pet_attack_failures.append("%s (ability=%s did not trigger attack/flash)" % [pid, ab])
		if is_nan(pets_node._pet_pos.x) or is_nan(pets_node._pet_pos.y):
			pet_attack_failures.append("%s (_pet_pos NaN)" % pid)

	_check(missing_pet_sprites.is_empty(), "All 20 pet sprite paths exist and load as Texture2D" + ("" if missing_pet_sprites.is_empty() else " | missing: " + str(missing_pet_sprites)))
	_check(unhandled_pet_abilities.is_empty(), "All 20 pet abilities are handled in pet_system.gd" + ("" if unhandled_pet_abilities.is_empty() else " | unhandled: " + str(unhandled_pet_abilities)))
	_check(pet_attack_failures.is_empty(), "All 20 pets execute _process and attack cleanly" + ("" if pet_attack_failures.is_empty() else " | failures: " + str(pet_attack_failures)))

	# =========================================================================
	# SUITE B: ALL 5 CLASSES (TRIAL, ADVANCEMENT, SKILL, ULTIMATE, ICONS, DODGE)
	# =========================================================================
	print("\n--- SUITE B: 5 CLASSES FULL LIFECYCLE & ASSETS ---")
	var expected_classes: Array[String] = ["mech", "bio", "demo", "phantom", "infected"]
	var classes_check: ClassSystem = main_node.classes as ClassSystem
	var found_classes: Array[String] = []
	for cd: Dictionary in classes_check.get_class_defs():
		found_classes.append(str(cd.get("id", "")))
	for cid: String in expected_classes:
		_check(found_classes.has(cid), "ClassSystem defines class '%s'" % cid)

	for cid: String in expected_classes:
		main_node = await _fresh_main(true, "endless")
		spawner = main_node.spawner as ZombieSpawner
		player = main_node.player as SurvivorPlayer
		var weapons: WeaponSystem = main_node.weapons as WeaponSystem
		var classes: ClassSystem = main_node.classes as ClassSystem
		var cd: Dictionary = classes.get_def(cid)
		var icon_path: String = str(cd.get("icon", ""))
		_check(ResourceLoader.exists(icon_path) and (load(icon_path) is Texture2D), "Class '%s' icon exists: %s" % [cid, icon_path])
		var walk_skin: String = "res://assets/sprites/survivor_%s_walk.png" % cid
		var idle_skin: String = "res://assets/sprites/survivor_%s_idle.png" % cid
		_check(ResourceLoader.exists(walk_skin) and ResourceLoader.exists(idle_skin), "Class '%s' walk/idle sprites exist" % cid)

		player.alive = true
		player.global_position = Vector2.ZERO
		for zi: int in range(10):
			spawner.spawn_by_kind("walker", Vector2.from_angle(TAU * float(zi) / 10.0) * 160.0)

		if cid == "infected":
			var bp: int = classes.transform_to_infected()
			_check(classes.active_class == "infected" and classes.ult_unlocked and weapons.mutant_mode and bp >= 1, "Class 'infected' transform_to_infected() succeeds")
		else:
			classes.start_trial(cid)
			_check(classes.selected_trial == cid, "Class '%s' trial starts cleanly" % cid)
			spawner.loop_elapsed_sec = 400.0
			var wl: Array = cd["weapons"] as Array
			var pl: Array = cd["passives"] as Array
			for _u: int in range(5):
				weapons.upgrade_weapon(str(wl[0]))
				weapons.upgrade_weapon(str(wl[1]))
				weapons.upgrade_passive(str(pl[0]))
			classes.trial_progress = classes.trial_goal
			classes._check_trial_complete()
			_check(classes.active_class == cid, "Class '%s' advances via _check_trial_complete()" % cid)
			player.level = 16
			classes.check_ultimate_unlock()
			_check(classes.ult_unlocked, "Class '%s' unlocks ultimate at Lv.16 + dual synergy" % cid)

		classes.skill_cd = 0.0
		var sk_ok: bool = classes.trigger_active_skill()
		_check(sk_ok and classes.skill_cd > 0.0, "Class '%s' active skill triggers and sets cooldown" % cid)
		for _t: int in range(10):
			classes._process(0.05)

		for zi2: int in range(10):
			spawner.spawn_by_kind("walker", Vector2.from_angle(TAU * float(zi2) / 10.0) * 180.0)
		classes.ult_cd = 0.0
		var ult_ok: bool = classes.trigger_ultimate()
		_check(ult_ok and classes.ult_cd > 0.0, "Class '%s' ultimate triggers and sets cooldown" % cid)
		for _t2: int in range(10):
			classes._process(0.05)
		_check(not is_nan(player.hp) and not is_nan(player.global_position.x), "Class '%s' leaves valid player HP/pos" % cid)

	# Verify Phantom dodge -> take_damage -> VfxManager.spawn_floating_text with 0 errors
	_check(main_node.vfx.has_method("spawn_floating_text"), "VfxManager implements spawn_floating_text() called by SurvivorPlayer.take_damage() on dodge")
	var pre_dodge_hp: float = player.hp
	player._invuln_timer = 0.0
	player.dodge_chance = 1.0
	player.take_damage(25.0)
	_check(absf(player.hp - pre_dodge_hp) < 0.001 and player._invuln_timer > 0.0, "Phantom dodge take_damage() -> spawn_floating_text() executes cleanly without HP loss")
	main_node.vfx._process(0.05)

	# =========================================================================
	# SUITE C: ALL WEAPON/PASSIVE/EVOLUTION/SYNERGY ICONS IN main.gd
	# =========================================================================
	print("\n--- SUITE C: ICON & TEXTURE AUDIT IN main.gd ---")
	for fk_var: Variant in main_node._FALLBACK_ICONS.keys():
		var fk: String = str(fk_var)
		var fv: String = str(main_node._FALLBACK_ICONS[fk_var])
		_check(ResourceLoader.exists(fv) and (load(fv) is Texture2D), "_FALLBACK_ICONS target exists: %s -> %s" % [fk, fv])

	var missing_weapon_icons: Array[String] = []
	for wid_var: Variant in main_node._WEAPON_CN.keys():
		var wid: String = str(wid_var)
		var p: String = "res://assets/ui/icon_%s.png" % wid
		var has_direct: bool = ResourceLoader.exists(p)
		var has_fallback: bool = main_node._FALLBACK_ICONS.has(p)
		if not has_direct and not has_fallback:
			missing_weapon_icons.append("%s (%s)" % [wid, p])
		var tex: Texture2D = main_node._load_icon_tex(p)
		if tex == null:
			missing_weapon_icons.append("%s (_load_icon_tex returned null)" % wid)
	_check(missing_weapon_icons.is_empty(), "All _WEAPON_CN icons exist on disk or in _FALLBACK_ICONS" + ("" if missing_weapon_icons.is_empty() else " | missing: " + str(missing_weapon_icons)))

	var missing_passive_icons: Array[String] = []
	for pid_var: Variant in main_node._PASSIVE_CN.keys():
		var pid: String = str(pid_var)
		var p: String = "res://assets/ui/icon_%s.png" % pid
		var has_direct: bool = ResourceLoader.exists(p)
		var has_fallback: bool = main_node._FALLBACK_ICONS.has(p)
		if not has_direct and not has_fallback:
			missing_passive_icons.append("%s (%s)" % [pid, p])
		var tex: Texture2D = main_node._load_icon_tex(p)
		if tex == null:
			missing_passive_icons.append("%s (_load_icon_tex returned null)" % pid)
	_check(missing_passive_icons.is_empty(), "All _PASSIVE_CN icons exist on disk or in _FALLBACK_ICONS" + ("" if missing_passive_icons.is_empty() else " | missing: " + str(missing_passive_icons)))

	var missing_synergy_icons: Array[String] = []
	for sid_var: Variant in main_node._SYNERGY_CN.keys():
		var sid: String = str(sid_var)
		var p: String = "res://assets/ui/icon_%s.png" % sid
		if not ResourceLoader.exists(p) and not main_node._FALLBACK_ICONS.has(p):
			missing_synergy_icons.append("%s (%s)" % [sid, p])
	_check(missing_synergy_icons.is_empty(), "All _SYNERGY_CN icons exist on disk or in _FALLBACK_ICONS" + ("" if missing_synergy_icons.is_empty() else " | missing: " + str(missing_synergy_icons)))

	# Check Codex modal with infected unlocked
	SaveManager.infected_unlocked = true
	main_node._open_codex_modal()
	await _wait_frame()
	var codex_null_tex: int = 0
	for nd: Node in main_node._codex_box.find_children("*", "TextureRect", true, false):
		if (nd as TextureRect).texture == null:
			codex_null_tex += 1
	_check(codex_null_tex == 0, "Codex modal renders 0 null TextureRects (infected unlocked)")
	main_node._close_codex_modal()
	tree.paused = false

	# =========================================================================
	# SUITE D: HIGH-LOAD COMBAT SIMULATION (120+ ZOMBIES + BOSSES + ENDLESS LOOP)
	# =========================================================================
	print("\n--- SUITE D: HIGH-LOAD COMBAT (120+ ZOMBIES + BOSSES + ENDLESS LOOP) ---")
	main_node = await _fresh_main(true, "endless")
	spawner = main_node.spawner as ZombieSpawner
	player = main_node.player as SurvivorPlayer
	var weapons_d: WeaponSystem = main_node.weapons as WeaponSystem
	var classes_d: ClassSystem = main_node.classes as ClassSystem
	var pets_d: PetSystem = main_node.pets as PetSystem
	var pickups_d: PickupManager = main_node.pickups as PickupManager
	var vfx_d: VfxManager = main_node.vfx as VfxManager

	player.alive = true
	player.max_hp = 5000.0
	player.hp = 5000.0
	player.global_position = Vector2.ZERO

	for wid_var: Variant in ["rifle", "missile", "saw", "arc", "molotov", "frost", "blade"]:
		for _lv: int in range(5):
			weapons_d.upgrade_weapon(str(wid_var))
		weapons_d.evolve_weapon(str(wid_var))
	for pid_var: Variant in ["drum", "bearing", "capacitor", "napalm", "cryo", "bloodcore"]:
		for _lv2: int in range(5):
			weapons_d.upgrade_passive(str(pid_var))
	pets_d.setup_pet("pet_dragon")

	var kinds: Array[String] = ["walker", "ghoul", "spitter", "bloater", "licker", "rad_brute", "hunter"]
	for i: int in range(126):
		var k: String = kinds[i % kinds.size()]
		var ang: float = TAU * float(i) / 126.0
		var dist: float = 180.0 + float(i % 6) * 55.0
		spawner.spawn_by_kind(k, Vector2.from_angle(ang) * dist)
	var tyrant_boss: ZombieUnit = spawner.spawn_by_kind("tyrant", Vector2(260.0, 0.0), 1)
	var amalgam_boss: ZombieUnit = spawner.spawn_by_kind("amalgam", Vector2(-260.0, 0.0), 3)
	_check(spawner.active_zombies.size() >= 120, "Spawned 120+ zombies + bosses (active=%d)" % spawner.active_zombies.size())
	_check(tyrant_boss != null and amalgam_boss != null, "Spawned tyrant and amalgam bosses cleanly")

	var nan_detected: bool = false
	for _tick: int in range(40):
		player.hp = player.max_hp
		weapons_d._process(0.05)
		spawner._process(0.05)
		pets_d._process(0.05)
		classes_d._process(0.05)
		pickups_d._process(0.05)
		vfx_d._process(0.05)
		if is_nan(player.hp) or is_nan(player.global_position.x) or is_nan(player.global_position.y):
			nan_detected = true
		for z: ZombieUnit in spawner.active_zombies:
			if not is_instance_valid(z):
				continue
			if is_nan(z.hp) or is_nan(z.global_position.x) or is_nan(z.global_position.y):
				nan_detected = true
	_check(not nan_detected, "40 high-load combat ticks produced 0 NaN HP/positions")

	if is_instance_valid(tyrant_boss) and tyrant_boss.active:
		tyrant_boss.apply_hit(tyrant_boss.hp + 99999.0, Vector2.ZERO, true, Color.WHITE)
	_check(not tyrant_boss.active, "Tyrant mid-boss dies cleanly")

	var loop_before: int = spawner.endless_loop
	spawner._boss1_triggered = true
	spawner._boss2_triggered = true
	spawner._final_boss_triggered = true
	spawner.loop_elapsed_sec = 995.0
	if not is_instance_valid(amalgam_boss) or not amalgam_boss.active:
		amalgam_boss = spawner.spawn_by_kind("amalgam", Vector2(-240.0, 0.0), 3)
	amalgam_boss.apply_hit(amalgam_boss.hp + 99999.0, Vector2.ZERO, true, Color.WHITE)
	_check(spawner.endless_loop == loop_before + 1, "Killing Amalgam in Endless increments endless_loop (%d -> %d)" % [loop_before, spawner.endless_loop])
	_check(spawner.loop_elapsed_sec == 0.0 and not spawner._boss1_triggered and not spawner._boss2_triggered and not spawner._final_boss_triggered, "Endless Loop resets loop_elapsed_sec and all 3 boss trigger flags")
	_check(spawner.active_boss == null, "Endless Loop clears active_boss cleanly")

	# =========================================================================
	# SUITE E: MID-RUN SNAPSHOT & RESTORE EDGE CASES (TRUE COLD RESTART)
	# =========================================================================
	print("\n--- SUITE E: MID-RUN SNAPSHOT & RESTORE EDGE CASES ---")

	# --- Edge Case 1: Infected class mid-run resume ---
	SaveManager.equipped_chip = ""
	main_node = await _fresh_main(true, "hard", "")
	player = main_node.player as SurvivorPlayer
	var weapons_e1: WeaponSystem = main_node.weapons as WeaponSystem
	var classes_e1: ClassSystem = main_node.classes as ClassSystem
	classes_e1.transform_to_infected()
	weapons_e1.upgrade_mutant_skill("m_weapon", "bone_whip")
	weapons_e1.upgrade_mutant_skill("m_weapon", "acid_spit")
	weapons_e1.upgrade_mutant_skill("m_gene", "gene_frenzy")
	player.level = 7
	player.kills = 250
	var pre_inf_speed: float = player.move_speed
	var pre_inf_ult_max_cd: float = classes_e1.ult_max_cd
	var pre_inf_skin_tex: Texture2D = player._anim.sprite_frames.get_frame_texture(&"idle", 0)
	main_node._save_mid_run_snapshot()
	_check(SaveManager.has_mid_run(), "EC1: Infected mid-run snapshot saved")

	# True cold restart: destroy and instantiate fresh Main, then resume
	main_node = await _fresh_main(false, "hard")
	var default_skin_tex: Texture2D = main_node.player._anim.sprite_frames.get_frame_texture(&"idle", 0)
	main_node._resume_saved_run()
	await _wait_frame()
	player = main_node.player as SurvivorPlayer
	weapons_e1 = main_node.weapons as WeaponSystem
	classes_e1 = main_node.classes as ClassSystem
	var post_inf_skin_tex: Texture2D = player._anim.sprite_frames.get_frame_texture(&"idle", 0)
	_check(player.is_infected_class and weapons_e1.mutant_mode and classes_e1.active_class == "infected", "EC1: Infected class & mutant_mode restored")
	_check(weapons_e1.get_weapon_lv("bone_whip") >= 2 and weapons_e1.get_weapon_lv("acid_spit") >= 1 and weapons_e1.get_passive_lv("gene_frenzy") >= 1, "EC1: Mutant weapons & genes restored")
	_check(post_inf_skin_tex == pre_inf_skin_tex and post_inf_skin_tex != default_skin_tex, "EC1: Infected player class skin restored (set_class_skin)")
	_check(absf(player.move_speed - pre_inf_speed) < 0.5, "EC1: Infected player.move_speed preserved (pre=%.1f post=%.1f)" % [pre_inf_speed, player.move_speed])
	_check(absf(classes_e1.ult_max_cd - pre_inf_ult_max_cd) < 0.1, "EC1: Infected classes.ult_max_cd preserved (pre=%.1f post=%.1f)" % [pre_inf_ult_max_cd, classes_e1.ult_max_cd])

	# --- Edge Case 2: Active Boss mid-run resume ---
	main_node = await _fresh_main(true, "endless")
	spawner = main_node.spawner as ZombieSpawner
	spawner.elapsed_sec = 995.0
	spawner.loop_elapsed_sec = 995.0
	spawner._boss1_triggered = true
	spawner._boss2_triggered = true
	spawner._final_boss_triggered = true
	spawner.spawn_final_boss_now()
	_check(spawner.active_boss != null, "EC2: Final boss Amalgam is active before save")
	main_node._save_mid_run_snapshot()

	# True cold restart
	main_node = await _fresh_main(false, "endless")
	main_node._resume_saved_run()
	await _wait_frame()
	spawner = main_node.spawner as ZombieSpawner
	for _bt: int in range(5):
		spawner._process(0.1)
	var boss_softlocked: bool = spawner._final_boss_triggered and spawner.active_boss == null
	_check(not boss_softlocked, "EC2: Active Final Boss survives mid-run resume without soft-lock (_final_boss_triggered=%s active_boss=%s)" % [str(spawner._final_boss_triggered), str(spawner.active_boss)])

	# --- Edge Case 3: Class Pet mid-run resume ---
	for pp: String in ["pet_phantom_blue", "pet_phantom_pink", "pet_phantom_gold"]:
		if not SaveManager.owned_pets.has(pp):
			SaveManager.owned_pets.append(pp)
	main_node = await _fresh_main(true, "normal", "pet_phantom_gold")
	main_node._on_select_class_trial("phantom")
	player = main_node.player as SurvivorPlayer
	var weapons_e3: WeaponSystem = main_node.weapons as WeaponSystem
	var pre_pet_speed: float = player.move_speed
	var pre_pet_crit: float = player.base_crit_bonus
	var pre_frost_lv: int = weapons_e3.get_weapon_lv("frost")
	var pre_rifle_lv: int = weapons_e3.get_weapon_lv("rifle")
	main_node._save_mid_run_snapshot()

	# True cold restart
	main_node = await _fresh_main(false, "normal")
	main_node._resume_saved_run()
	await _wait_frame()
	player = main_node.player as SurvivorPlayer
	weapons_e3 = main_node.weapons as WeaponSystem
	var pets_e3: PetSystem = main_node.pets as PetSystem
	_check(pets_e3.active_pet_id == "pet_phantom_gold" and pets_e3._pet_tex != null, "EC3: Class pet re-equipped with valid texture on resume")
	_check(weapons_e3.get_weapon_lv("frost") == pre_frost_lv and weapons_e3.get_weapon_lv("rifle") == pre_rifle_lv, "EC3: Class pet starter weapons preserved on resume")
	_check(absf(player.base_crit_bonus - pre_pet_crit) < 0.001, "EC3: Class pet crit bonus preserved on resume")
	_check(absf(player.move_speed - pre_pet_speed) < 0.5, "EC3: Class + Pet move_speed preserved on resume (pre=%.1f post=%.1f)" % [pre_pet_speed, player.move_speed])

	# =========================================================================
	# SUITE F: REAL-TIME PAUSE, MAIN-MENU ISOLATION & WAVE 3 REGRESSIONS
	# =========================================================================
	print("\n--- SUITE F: REAL-TIME PAUSE, MAIN-MENU ISOLATION & REGRESSIONS ---")

	# F1: Main Menu 1.2s real-time idle test
	main_node = await _fresh_main(false, "normal")
	spawner = main_node.spawner as ZombieSpawner
	player = main_node.player as SurvivorPlayer
	_check(main_node._menu_overlay.visible and tree.paused, "F1: Boot lands on Main Menu with tree.paused == true")
	_check(main_node.process_mode == Node.PROCESS_MODE_PAUSABLE and spawner.process_mode == Node.PROCESS_MODE_PAUSABLE, "F1: Main and ZombieSpawner use PROCESS_MODE_PAUSABLE")
	await tree.create_timer(1.2, true, false, true).timeout
	_check(spawner.elapsed_sec == 0.0, "F1: spawner.elapsed_sec remains 0.0 after 1.2s on Main Menu (got %.3f)" % spawner.elapsed_sec)
	_check(spawner.active_zombies.is_empty(), "F1: spawner.active_zombies remains empty after 1.2s on Main Menu (got %d)" % spawner.active_zombies.size())
	_check(absf(player.hp - player.max_hp) < 0.001, "F1: player.hp == player.max_hp after 1.2s on Main Menu (%.1f / %.1f)" % [player.hp, player.max_hp])
	_check(not main_node._result_overlay.visible and not main_node._run_started, "F1: _result_overlay hidden and _run_started == false after 1.2s on Main Menu")

	# F2: In-Game Pause 1.0s freeze + ModalInputRouter pause_game test
	main_node = await _fresh_main(true, "normal")
	spawner = main_node.spawner as ZombieSpawner
	player = main_node.player as SurvivorPlayer
	player.global_position = Vector2.ZERO
	player._invuln_timer = 0.0
	spawner.spawn_by_kind("walker", Vector2(8.0, 0.0))
	main_node._open_pause_modal()
	await _wait_frame()
	var t0: float = spawner.elapsed_sec
	var hp0: float = player.hp
	await tree.create_timer(1.0, true, false, true).timeout
	_check(spawner.elapsed_sec == t0, "F2: spawner.elapsed_sec frozen during 1.0s pause (t0=%.3f now=%.3f)" % [t0, spawner.elapsed_sec])
	_check(absf(player.hp - hp0) < 0.001, "F2: player.hp unchanged during 1.0s pause with adjacent zombie (hp0=%.1f now=%.1f)" % [hp0, player.hp])
	var router: Node = main_node._menu_input_router
	_check(router != null and router.process_mode == Node.PROCESS_MODE_ALWAYS, "F2: _menu_input_router exists with PROCESS_MODE_ALWAYS")
	var ev_pause: InputEventAction = InputEventAction.new()
	ev_pause.action = &"pause_game"
	ev_pause.pressed = true
	router._unhandled_input(ev_pause)
	await _wait_frame()
	_check(not main_node._pause_overlay.visible and not tree.paused, "F2: ModalInputRouter pause_game action closes pause overlay and unpauses tree")

	# F3: _result_panel width fits viewport
	main_node._finish_run(false)
	await _wait_frame()
	await _wait_frame()
	var vp_w: float = main_node.get_viewport().get_visible_rect().size.x
	var rp: Control = main_node._result_panel as Control
	var rp_rect: Rect2 = rp.get_global_rect()
	var rp_fits: bool = rp_rect.position.x >= -1.0 and rp_rect.end.x <= vp_w + 1.0
	_check(rp != null and main_node._result_overlay.visible and rp_fits, "F3: _result_panel fits viewport width (rect=%s vp_w=%.1f)" % [str(rp_rect), vp_w])

	# Wave 3 regressions: _callin_btn, OnboardingGuide layer, serum_collected, Pause->Codex->Pause
	main_node = await _fresh_main(true, "normal")
	player = main_node.player as SurvivorPlayer
	var pickups_f: PickupManager = main_node.pickups as PickupManager
	_check(main_node._callin_btn != null and main_node._callin_btn.visible, "W3: _callin_btn.visible == true during active run")
	_check(main_node._onboarding_guide != null and main_node._onboarding_guide.layer < 10, "W3: OnboardingGuide.layer < 10 (layer=%d)" % (main_node._onboarding_guide.layer if main_node._onboarding_guide != null else -1))

	var serum_fired: Array[bool] = [false]
	pickups_f.serum_collected.connect(func() -> void:
		serum_fired[0] = true
	)
	player.global_position = Vector2(300.0, 300.0)
	pickups_f.spawn_serum(player.global_position)
	for _st: int in range(5):
		pickups_f._process(0.05)
	_check(serum_fired[0], "W3: PickupManager 'serum' pickup emits serum_collected")

	main_node._open_pause_modal()
	await _wait_frame()
	_check(main_node._pause_overlay.visible and tree.paused, "W3: _open_pause_modal() shows pause overlay and pauses tree")
	var pause_codex_btn: Button = null
	for nd_btn: Node in main_node._pause_overlay.find_children("*", "Button", true, false):
		var b: Button = nd_btn as Button
		if b != null and b.text.find("蓝图") != -1:
			pause_codex_btn = b
			break
	_check(pause_codex_btn != null, "W3: Found Codex button inside _pause_overlay")
	if pause_codex_btn != null:
		pause_codex_btn.pressed.emit()
		await _wait_frame()
		_check(main_node._codex_overlay.visible and not main_node._pause_overlay.visible, "W3: Opening Codex from Pause hides pause overlay and shows Codex")
		main_node._close_codex_modal()
		await _wait_frame()
		_check(main_node._pause_overlay.visible and not main_node._codex_overlay.visible and tree.paused, "W3: Closing Codex from Pause restores _pause_overlay.visible == true")
		main_node._close_pause_modal()
		await _wait_frame()
		_check(not main_node._pause_overlay.visible and not tree.paused, "W3: Closing Pause modal resumes game cleanly")

	# =========================================================================
	# SUITE G: V7.7 BIOME SYSTEM, RESULT DPS PANEL, TOUCH TARGETS & 200-ZOMBIE GRID
	# =========================================================================
	print("\n--- SUITE G: V7.7 BIOMES, DPS PANEL, TOUCH TARGETS & 200-ZOMBIE STRESS ---")

	# G1: Biome Unlock & Selection
	var all_biomes: Array[Dictionary] = StageBiomeSystem.get_all_biomes()
	var biome_ids: Array[String] = []
	for bd: Dictionary in all_biomes:
		biome_ids.append(str(bd.get("id", "")))
	_check(all_biomes.size() == 3 and biome_ids.has("wasteland") and biome_ids.has("biolab") and biome_ids.has("reactor"), "G1: StageBiomeSystem.get_all_biomes() returns 3 biomes (wasteland, biolab, reactor)")

	# Fresh save state
	SaveManager.first_run_done = false
	SaveManager.best_kills = 0
	SaveManager.boss_kills = 0
	SaveManager.selected_biome = "wasteland"
	_check(StageBiomeSystem.is_unlocked("wasteland", SaveManager), "G1: wasteland unlocked on fresh save")
	_check(not StageBiomeSystem.is_unlocked("biolab", SaveManager) and not StageBiomeSystem.is_unlocked("reactor", SaveManager), "G1: biolab & reactor locked on fresh save")
	_check(not SaveManager.set_selected_biome("biolab") and SaveManager.selected_biome == "wasteland", "G1: set_selected_biome() rejects locked biolab")
	_check(not SaveManager.set_selected_biome("reactor") and SaveManager.selected_biome == "wasteland", "G1: set_selected_biome() rejects locked reactor")

	# Biolab unlock via first_run_done OR best_kills >= 300
	SaveManager.first_run_done = true
	_check(StageBiomeSystem.is_unlocked("biolab", SaveManager), "G1: biolab unlocks when first_run_done == true")
	SaveManager.first_run_done = false
	SaveManager.best_kills = 300
	_check(StageBiomeSystem.is_unlocked("biolab", SaveManager), "G1: biolab unlocks when best_kills >= 300")
	_check(SaveManager.set_selected_biome("biolab") and SaveManager.selected_biome == "biolab", "G1: set_selected_biome() persists unlocked biolab")

	# Reactor unlock via boss_kills >= 1 OR best_kills >= 1500
	SaveManager.best_kills = 0
	SaveManager.boss_kills = 1
	_check(StageBiomeSystem.is_unlocked("reactor", SaveManager), "G1: reactor unlocks when boss_kills >= 1")
	SaveManager.boss_kills = 0
	SaveManager.best_kills = 1500
	_check(StageBiomeSystem.is_unlocked("reactor", SaveManager), "G1: reactor unlocks when best_kills >= 1500")
	_check(SaveManager.set_selected_biome("reactor") and SaveManager.selected_biome == "reactor", "G1: set_selected_biome() persists unlocked reactor")

	# G2: Biome Combat Multipliers & Mid-Run Resume No-Double-Stack
	SaveManager.equipped_chip = ""
	SaveManager.equipped_pet = ""
	SaveManager.selected_biome = "reactor"
	main_node = await _fresh_main(true, "easy", "")
	spawner = main_node.spawner as ZombieSpawner
	player = main_node.player as SurvivorPlayer
	var easy_def: Dictionary = ZombieSpawner.get_diff_def("easy")
	var expected_reactor_xp: float = float(easy_def["xp_mult"]) * 1.10
	_check(absf(spawner.biome_hp_mult - 1.15) < 0.001 and absf(spawner.biome_spd_mult - 1.05) < 0.001, "G2: reactor sets spawner.biome_hp_mult=1.15 & biome_spd_mult=1.05 (got %.2f, %.2f)" % [spawner.biome_hp_mult, spawner.biome_spd_mult])
	_check(absf(player.xp_gain_mult - expected_reactor_xp) < 0.001, "G2: reactor applies +10%% player.xp_gain_mult (expected=%.3f got=%.3f)" % [expected_reactor_xp, player.xp_gain_mult])
	_check(absf(player.class_cd_mult - 0.90) < 0.001, "G2: reactor applies 0.90 player.class_cd_mult (got=%.3f)" % player.class_cd_mult)

	# Verify record_run() applies coin_mult == 1.25 for reactor vs wasteland
	SaveManager.selected_biome = "wasteland"
	var res_waste: Dictionary = SaveManager.record_run(300, 500, false, "easy", 95000, 1)
	SaveManager.selected_biome = "reactor"
	var res_react: Dictionary = SaveManager.record_run(300, 500, false, "easy", 95000, 1)
	var coins_w: int = int(res_waste.get("coins", 0))
	var coins_r: int = int(res_react.get("coins", 0))
	var expected_r_coins: int = int(roundf(float(coins_w) * 1.25))
	_check(abs(coins_r - expected_r_coins) <= 1 and coins_r > coins_w, "G2: SaveManager.record_run() applies reactor coin_mult=1.25 (wasteland=%d reactor=%d)" % [coins_w, coins_r])

	# Save mid-run with reactor, cold restart, resume & verify no double-stacking
	var pre_res_xp: float = player.xp_gain_mult
	var pre_res_cd: float = player.class_cd_mult
	main_node._save_mid_run_snapshot()
	SaveManager.selected_biome = "wasteland"
	main_node = await _fresh_main(false, "easy")
	main_node._resume_saved_run()
	await _wait_frame()
	spawner = main_node.spawner as ZombieSpawner
	player = main_node.player as SurvivorPlayer
	_check(SaveManager.selected_biome == "reactor", "G2: Mid-run resume restores SaveManager.selected_biome == 'reactor'")
	_check(absf(spawner.biome_hp_mult - 1.15) < 0.001 and absf(spawner.biome_spd_mult - 1.05) < 0.001, "G2: Mid-run resume preserves reactor spawner multipliers without drift")
	_check(absf(player.xp_gain_mult - pre_res_xp) < 0.001 and absf(player.class_cd_mult - pre_res_cd) < 0.001, "G2: Mid-run resume preserves exact player xp_gain_mult & class_cd_mult with NO double-stack (xp=%.3f cd=%.3f)" % [player.xp_gain_mult, player.class_cd_mult])

	# G3: ResultDpsPanel Rendering & Zero Overflow
	main_node = await _fresh_main(true, "normal")
	var weapons_g3: WeaponSystem = main_node.weapons as WeaponSystem
	weapons_g3.weapon_dmg_stats.clear()
	weapons_g3.record_weapon_dmg("rifle", 12500.0)
	weapons_g3.record_weapon_dmg("missile", 48200.0)
	weapons_g3.record_weapon_dmg("saw", 6400.0)
	weapons_g3.record_weapon_dmg("arc", 31900.0)
	weapons_g3.record_weapon_dmg("molotov", 22100.0)
	var bd4: Array[Dictionary] = weapons_g3.get_weapon_dmg_breakdown(4)
	var sorted_ok: bool = bd4.size() == 4 \
		and str(bd4[0].get("id", "")) == "missile" \
		and str(bd4[1].get("id", "")) == "arc" \
		and str(bd4[2].get("id", "")) == "molotov" \
		and str(bd4[3].get("id", "")) == "rifle"
	_check(sorted_ok, "G3: get_weapon_dmg_breakdown(4) returns top 4 weapons sorted descending")

	main_node._finish_run(false)
	await _wait_frame()
	await _wait_frame()
	var dps_panel: ResultDpsPanel = main_node._result_dps_panel as ResultDpsPanel
	var res_panel: Control = main_node._result_panel as Control
	var vp_rect_g3: Rect2 = main_node.get_viewport().get_visible_rect()
	var dps_bars: Array[Node] = dps_panel.find_children("*", "ProgressBar", true, false)
	_check(dps_panel != null and dps_panel.visible, "G3: _result_dps_panel.visible == true after _finish_run()")
	_check(dps_bars.size() == 4, "G3: _result_dps_panel renders exactly 4 DPS rows (got %d)" % dps_bars.size())
	var rp_r: Rect2 = res_panel.get_global_rect()
	var dp_r: Rect2 = dps_panel.get_global_rect()
	var rp_in_vp: bool = rp_r.position.x >= -1.0 and rp_r.end.x <= vp_rect_g3.size.x + 1.0 and rp_r.position.y >= -1.0 and rp_r.end.y <= vp_rect_g3.size.y + 1.0
	var dp_in_vp: bool = dp_r.position.x >= -1.0 and dp_r.end.x <= vp_rect_g3.size.x + 1.0 and dp_r.position.y >= -1.0 and dp_r.end.y <= vp_rect_g3.size.y + 1.0
	_check(rp_in_vp, "G3: _result_panel completely inside viewport bounds (rect=%s vp=%s)" % [str(rp_r), str(vp_rect_g3.size)])
	_check(dp_in_vp, "G3: _result_dps_panel completely inside viewport bounds (rect=%s vp=%s)" % [str(dp_r), str(vp_rect_g3.size)])

	# G4: Main Menu Biome Selector & Touch Targets
	main_node = await _fresh_main(false, "normal")
	await _wait_frame()
	var vp_rect_g4: Rect2 = main_node.get_viewport().get_visible_rect()
	_check(main_node._biome_btns.size() == 3, "G4: All 3 _biome_btns exist on Main Menu (got %d)" % main_node._biome_btns.size())
	var biome_touch_ok: bool = true
	var biome_overflow_ok: bool = true
	for bk_var: Variant in main_node._biome_btns.keys():
		var bbtn: Button = main_node._biome_btns[bk_var] as Button
		var br: Rect2 = bbtn.get_global_rect()
		if br.size.y < 38.0 - 0.5:
			biome_touch_ok = false
		if br.position.x < -1.0 or br.end.x > vp_rect_g4.size.x + 1.0:
			biome_overflow_ok = false
	_check(biome_touch_ok, "G4: All 3 _biome_btns have touch height >= 38px")
	_check(biome_overflow_ok, "G4: All 3 _biome_btns have zero horizontal overflow")
	var top_stack_ctrl: Control = main_node._hud_title_box as Control
	var dock_ctrl: Control = main_node._menu_dock as Control
	var ts_rect: Rect2 = top_stack_ctrl.get_global_rect()
	var dk_rect: Rect2 = dock_ctrl.get_global_rect()
	_check(ts_rect.end.y <= dk_rect.position.y + 1.0, "G4: Main Menu top_stack has zero vertical overlap with _menu_dock (top_end=%.1f dock_top=%.1f)" % [ts_rect.end.y, dk_rect.position.y])

	# G5: 200-Zombie Spatial-Grid Combat Benchmark
	main_node = await _fresh_main(true, "endless")
	spawner = main_node.spawner as ZombieSpawner
	player = main_node.player as SurvivorPlayer
	player.alive = true
	player.max_hp = 9999.0
	player.hp = 9999.0
	player.global_position = Vector2.ZERO
	_clear_zombies(spawner)

	for zi200: int in range(200):
		var ang200: float = TAU * float(zi200) / 200.0
		var dist200: float = 100.0 + float(zi200 % 8) * 38.0
		spawner.spawn_by_kind(kinds[zi200 % kinds.size()], Vector2.from_angle(ang200) * dist200)
	_check(spawner.active_zombies.size() == 200, "G5: Spawned exactly 200 zombies for spatial-grid benchmark (active=%d)" % spawner.active_zombies.size())

	var grid_ok: bool = true
	var kills_from_area: int = 0
	for _gt: int in range(8):
		spawner._process(0.05)
		var near_p: Vector2 = spawner.find_nearest_pos(Vector2.ZERO, 600.0)
		var near_u: Array[ZombieUnit] = spawner.find_nearest_units(Vector2.ZERO, 600.0, 12)
		if near_p == Vector2.INF and not spawner.active_zombies.is_empty():
			grid_ok = false
		if near_u.is_empty() and not spawner.active_zombies.is_empty():
			grid_ok = false
		# Deal lethal AoE damage in a 170px radius to trigger O(1) swap-remove kills
		var hit_n: int = spawner.hit_area(Vector2.ZERO, 170.0, 99999.0, 20.0, Color.WHITE)
		kills_from_area += hit_n
	var all_valid_after_swap: bool = true
	for zr: ZombieUnit in spawner.active_zombies:
		if not is_instance_valid(zr) or not zr.active:
			all_valid_after_swap = false
			break
	_check(grid_ok and kills_from_area > 0, "G5: 200-zombie spatial-grid queries & hit_area kills executed cleanly (hits=%d)" % kills_from_area)
	_check(all_valid_after_swap and spawner.active_zombies.size() < 200, "G5: O(1) swap-remove left %d valid active zombies with 0 stale references" % spawner.active_zombies.size())

	# =========================================================================
	# SUITE H: V7.8 BIOME HAZARDS, KILLSTREAK MOMENTUM & HUD BADGE
	# =========================================================================
	print("\n--- SUITE H: V7.8 BIOME HAZARDS, KILLSTREAK MOMENTUM & HUD BADGE ---")

	# H1: Pause Architecture Invariants
	SaveManager.selected_biome = "wasteland"
	main_node = await _fresh_main(true, "normal", "")
	spawner = main_node.spawner as ZombieSpawner
	player = main_node.player as SurvivorPlayer
	var hazards: BiomeHazardSystem = main_node.biome_hazards as BiomeHazardSystem
	var ks: KillstreakSystem = main_node.killstreak as KillstreakSystem
	_check(hazards != null and ks != null, "H1: main.biome_hazards and main.killstreak exist")
	_check(hazards.process_mode == Node.PROCESS_MODE_PAUSABLE and ks.process_mode == Node.PROCESS_MODE_PAUSABLE, "H1: biome_hazards and killstreak both use PROCESS_MODE_PAUSABLE")

	# H2: Wasteland Supply Beacon Capture
	_clear_zombies(spawner)
	player.alive = true
	player.global_position = Vector2.ZERO
	player.hp = player.max_hp * 0.5
	var hp_half: float = player.hp
	hazards.reset_for_biome("wasteland")
	hazards.force_spawn_hazard_for_test(Vector2.ZERO)
	for _h2: int in range(22):
		hazards._physics_process(0.1)
	_check(hazards.get_active_hazard_count() == 0, "H2: Wasteland supply beacon completed capture (active=%d)" % hazards.get_active_hazard_count())
	_check(player.hp > hp_half, "H2: Wasteland supply beacon healed player (pre=%.1f post=%.1f)" % [hp_half, player.hp])

	# H3: Biolab Corrosive Bio-Vent
	_clear_zombies(spawner)
	player.global_position = Vector2.ZERO
	hazards.reset_for_biome("biolab")
	var z_vent: ZombieUnit = spawner.spawn_by_kind("walker", player.global_position + Vector2(180.0, 0.0))
	var z_hp0: float = z_vent.hp
	hazards.force_spawn_hazard_for_test(Vector2(180.0, 0.0))
	for _h3: int in range(24):
		hazards._physics_process(0.1)
	var z_damaged: bool = (not is_instance_valid(z_vent)) or (not z_vent.active) or (z_vent.hp < z_hp0)
	_check(z_damaged, "H3: Biolab corrosive bio-vent damaged or killed zombie (hp0=%.1f post=%.1f active=%s)" % [z_hp0, z_vent.hp if is_instance_valid(z_vent) else 0.0, str(z_vent.active if is_instance_valid(z_vent) else false)])

	# H4: Reactor EMP Overcharge Conduit
	_clear_zombies(spawner)
	player.global_position = Vector2.ZERO
	player.reset_transient_buffs()
	hazards.reset_for_biome("reactor")
	var base_cd_h4: float = player.get_base_class_cd_mult()
	hazards.force_spawn_hazard_for_test(Vector2.ZERO)
	for _h4: int in range(24):
		hazards._physics_process(0.1)
	_check(hazards.is_overcharged() and player.biome_overcharge_active, "H4: Reactor EMP conduit activates overcharge (hazard=%s player=%s)" % [str(hazards.is_overcharged()), str(player.biome_overcharge_active)])
	_check(is_equal_approx(player.get_base_class_cd_mult(), base_cd_h4), "H4: Reactor overcharge preserves base class_cd_mult (base=%.3f now=%.3f)" % [base_cd_h4, player.get_base_class_cd_mult()])
	_check(is_equal_approx(player.class_cd_mult, base_cd_h4 * 0.80), "H4: Reactor overcharge sets effective class_cd_mult = base * 0.80 (expected=%.3f got=%.3f)" % [base_cd_h4 * 0.80, player.class_cd_mult])

	# H5: Killstreak Momentum, Mid-Run Resume & HUD Badge Zero Overflow
	ks.reset_run()
	for _k65: int in range(65):
		ks.register_kill(Vector2.ZERO)
	await _wait_frame()
	_check(ks.get_tier() == 2 and ks.get_tier_title() == "狂潮", "H5: 65 kills reaches tier 2 '狂潮' (tier=%d title='%s')" % [ks.get_tier(), ks.get_tier_title()])
	_check(is_equal_approx(player.killstreak_dmg_mult, 1.10) and is_equal_approx(player.killstreak_spd_mult, 1.08), "H5: Killstreak tier 2 sets dmg_mult=1.10 & spd_mult=1.08 (got %.2f, %.2f)" % [player.killstreak_dmg_mult, player.killstreak_spd_mult])
	var ks_badge: Control = main_node._killstreak_badge as Control
	var callin_ctrl: Control = main_node._callin_btn as Control
	var vp_rect_h5: Rect2 = main_node.get_viewport().get_visible_rect()
	var kb_rect: Rect2 = ks_badge.get_global_rect()
	var cb_rect: Rect2 = callin_ctrl.get_global_rect()
	var kb_in_vp: bool = kb_rect.position.x >= -1.0 and kb_rect.end.x <= vp_rect_h5.size.x + 1.0 and kb_rect.position.y >= -1.0 and kb_rect.end.y <= vp_rect_h5.size.y + 1.0
	var kb_no_overlap: bool = not kb_rect.intersects(cb_rect)
	_check(ks_badge != null and ks_badge.visible, "H5: _killstreak_badge.visible == true at 65 kills")
	_check(kb_in_vp, "H5: _killstreak_badge strictly inside viewport bounds (rect=%s vp=%s)" % [str(kb_rect), str(vp_rect_h5.size)])
	_check(kb_no_overlap, "H5: _killstreak_badge has zero overlap with _callin_btn (badge=%s callin=%s)" % [str(kb_rect), str(cb_rect)])

	# Capture & restore mid-run snapshot -> verify max_streak_run == 65 persists
	main_node._save_mid_run_snapshot()
	main_node = await _fresh_main(false, "normal")
	main_node._resume_saved_run()
	await _wait_frame()
	ks = main_node.killstreak as KillstreakSystem
	_check(ks.max_streak_run == 65, "H5: Mid-run resume persists killstreak.max_streak_run == 65 (got %d)" % ks.max_streak_run)

	# Finish run -> verify "最高连杀" in _result_summary.text and _result_panel fits viewport
	main_node._finish_run(false)
	await _wait_frame()
	await _wait_frame()
	var res_sum_lbl: Label = main_node._result_summary as Label
	var rp_h5: Control = main_node._result_panel as Control
	var vp_rect_h5_res: Rect2 = main_node.get_viewport().get_visible_rect()
	var rp_h5_rect: Rect2 = rp_h5.get_global_rect()
	var rp_h5_in_vp: bool = rp_h5_rect.position.x >= -1.0 and rp_h5_rect.end.x <= vp_rect_h5_res.size.x + 1.0 and rp_h5_rect.position.y >= -1.0 and rp_h5_rect.end.y <= vp_rect_h5_res.size.y + 1.0
	_check(res_sum_lbl != null and res_sum_lbl.text.find("最高连杀") != -1, "H5: _result_summary.text includes '最高连杀'")
	_check(rp_h5_in_vp, "H5: _result_panel fits viewport bounds with zero overflow (rect=%s vp=%s)" % [str(rp_h5_rect), str(vp_rect_h5_res.size)])

	# =========================================================================
	# SUITE I: V7.9 BOSS PHASE-2 SHIFT, SHIELD-BREAK STAGGER & CLAIM-ALL MILESTONES
	# =========================================================================
	print("\n--- SUITE I: V7.9 BOSS PHASE-2, STAGGER & CLAIM-ALL MILESTONES ---")

	# I1: Boss Phase-2 Shift & Overdrive Shield
	SaveManager.selected_biome = "wasteland"
	main_node = await _fresh_main(true, "normal", "")
	spawner = main_node.spawner as ZombieSpawner
	player = main_node.player as SurvivorPlayer
	_clear_zombies(spawner)
	spawner.spawn_mid_boss(1)
	await _wait_frame()
	var boss_i: ZombieUnit = spawner.active_boss
	_check(boss_i != null and is_instance_valid(boss_i), "I1: spawner.active_boss spawned cleanly")
	_check(main_node._boss_hud != null and main_node._boss_hud.visible, "I1: main._boss_hud.visible == true when boss is active")
	_check(boss_i.get_boss_phase() == 1 and is_equal_approx(boss_i.get_boss_shield_ratio(), 0.0), "I1: Boss starts in phase 1 with shield_ratio == 0.0 (phase=%d shield=%.3f)" % [boss_i.get_boss_phase(), boss_i.get_boss_shield_ratio()])

	# Drop boss HP to ~45% of max_hp to trigger Phase-2 shift & Overdrive Shield
	var dmg_to_45: float = boss_i.hp - (boss_i.max_hp * 0.45)
	boss_i.apply_hit(dmg_to_45, Vector2.ZERO, false, Color.WHITE)
	_check(boss_i.get_boss_phase() == 2, "I1: Boss shifts to phase 2 at ~45%% HP (phase=%d hp=%.1f/%.1f)" % [boss_i.get_boss_phase(), boss_i.hp, boss_i.max_hp])
	_check(boss_i.boss_shield_hp > 0.0 and boss_i.get_boss_shield_ratio() > 0.99, "I1: Phase-2 grants full Overdrive Shield (shield_hp=%.1f ratio=%.3f)" % [boss_i.boss_shield_hp, boss_i.get_boss_shield_ratio()])

	main_node._boss_hud.update_boss(boss_i.hp, boss_i.max_hp, boss_i.get_boss_phase(), boss_i.get_boss_shield_ratio(), boss_i.is_boss_staggered(), boss_i._enraged)
	await _wait_frame()
	var vp_rect_i1: Rect2 = main_node.get_viewport().get_visible_rect()
	var bh_rect: Rect2 = (main_node._boss_hud as Control).get_global_rect()
	var bh_in_vp_x: bool = bh_rect.position.x >= -1.0 and bh_rect.end.x <= vp_rect_i1.size.x + 1.0
	_check(bh_in_vp_x, "I1: main._boss_hud fits strictly inside viewport width (rect=%s vp_w=%.1f)" % [str(bh_rect), vp_rect_i1.size.x])

	# I2: Shield-Break Stagger & 1.35x Vulnerability
	var shield_to_break: float = boss_i.boss_shield_hp + 1.0
	boss_i.apply_hit(shield_to_break, Vector2.ZERO, false, Color.WHITE)
	_check(is_equal_approx(boss_i.boss_shield_hp, 0.0) and boss_i.is_boss_staggered(), "I2: Breaking boss shield sets boss_shield_hp == 0.0 and triggers stagger (shield=%.1f staggered=%s)" % [boss_i.boss_shield_hp, str(boss_i.is_boss_staggered())])
	var hp_before_stag: float = boss_i.hp
	boss_i.apply_hit(100.0, Vector2.ZERO, false, Color.WHITE)
	var actual_stag_dmg: float = hp_before_stag - boss_i.hp
	_check(absf(actual_stag_dmg - 135.0) <= 1.0, "I2: Staggered boss takes 1.35x damage on 100.0 non-crit hit (delta=%.2f expected=135.0)" % actual_stag_dmg)

	# I3: BossHudWidget Cleanup on Return to Main Menu
	main_node._open_main_menu()
	await _wait_frame()
	_check(not main_node._boss_hud.visible, "I3: main._boss_hud.visible == false after _open_main_menu()")

	# I4: Collection Summary & One-Click Claim-All Milestones
	SaveManager.first_run_done = true
	SaveManager.best_kills = 500
	SaveManager.claimed_milestones.clear()
	var coins_before_i4: int = SaveManager.scrap_coins
	var col_summary_before: Dictionary = SaveManager.get_collection_summary()
	var claimable_before: int = int(col_summary_before.get("claimable_milestones", 0))
	_check(claimable_before >= 2, "I4: get_collection_summary()['claimable_milestones'] >= 2 (got %d)" % claimable_before)

	main_node._open_milestones_modal()
	await _wait_frame()
	await _wait_frame()
	var claim_btn: Button = main_node.find_child("ClaimAllMilestonesBtn", true, false) as Button
	_check(claim_btn != null and claim_btn.visible, "I4: ClaimAllMilestonesBtn exists and is visible in milestones modal")
	if claim_btn != null:
		var vp_rect_i4: Rect2 = main_node.get_viewport().get_visible_rect()
		var cb_r: Rect2 = claim_btn.get_global_rect()
		var cb_h_ok: bool = cb_r.size.y >= 42.0 - 0.5
		var cb_x_ok: bool = cb_r.position.x >= -1.0 and cb_r.end.x <= vp_rect_i4.size.x + 1.0
		_check(cb_h_ok and cb_x_ok, "I4: ClaimAllMilestonesBtn has size.y >= 42.0 and zero horizontal overflow (rect=%s vp_w=%.1f)" % [str(cb_r), vp_rect_i4.size.x])
		claim_btn.pressed.emit()
		await _wait_frame()
	var col_summary_after: Dictionary = SaveManager.get_collection_summary()
	var claimable_after: int = int(col_summary_after.get("claimable_milestones", -1))
	_check(SaveManager.scrap_coins > coins_before_i4 and claimable_after == 0, "I4: ClaimAllMilestonesBtn awards scrap_coins (%d -> %d) and clears claimable_milestones (%d)" % [coins_before_i4, SaveManager.scrap_coins, claimable_after])

	# Cleanup user save state
	SaveManager.clear_mid_run()
	SaveManager.equipped_pet = orig_equipped_pet
	SaveManager.equipped_chip = orig_equipped_chip
	SaveManager.selected_difficulty = orig_diff
	SaveManager.infected_unlocked = orig_infected_unlocked
	SaveManager.owned_pets = orig_owned_pets
	SaveManager.first_run_done = orig_first_run_done
	SaveManager.best_kills = orig_best_kills
	SaveManager.boss_kills = orig_boss_kills
	SaveManager.selected_biome = orig_selected_biome
	SaveManager.scrap_coins = orig_scrap_coins
	SaveManager.best_time_sec = orig_best_time_sec
	SaveManager.best_scores = orig_best_scores
	SaveManager.best_endless_loop = orig_best_endless_loop
	SaveManager.claimed_milestones = orig_claimed_milestones
	SaveManager.save_data()

	_completed = true
	print("\n=== AUDIT SUMMARY: PASSED=%d FAILED=%d WARNINGS=%d ===" % [_passed, _failures.size(), _warnings.size()])
	if not _failures.is_empty():
		print("FAILED CHECKS:")
		for f: String in _failures:
			print("  - " + f)
	tree.quit(0 if _failures.is_empty() else 1)
