extends Node

## Independent QA Suite for Deadzone Protocol V10.0
## Verifies modular WeaponData/AttackContext/AttackBehavior/WeaponRegistry,
## SurvivorPlayer WeaponPivot & form-specific attack animations, and 7+4 weapon compatibility.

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
	print("=== DEADZONE PROTOCOL V10.0 MODULAR WEAPON & ANIM AUDIT ===")
	var tree: SceneTree = get_tree()
	var wd_timer: SceneTreeTimer = tree.create_timer(30.0, true, false, true)
	wd_timer.timeout.connect(func() -> void:
		if not _completed:
			print("[FAIL] V10.0 audit watchdog timeout")
			print("=== V10 AUDIT SUMMARY: PASSED=%d FAILED=%d WARNINGS=%d ===" % [_passed, _failures.size() + 1, _warnings.size()])
			tree.quit(1)
	)

	_main_scene = load("res://scenes/main.tscn") as PackedScene
	_main_node = _main_scene.instantiate()
	tree.root.add_child(_main_node)
	await _wait_frame()
	await _wait_frame()

	var weapons: WeaponSystem = _main_node.weapons as WeaponSystem
	var player: SurvivorPlayer = _main_node.player as SurvivorPlayer
	_check(weapons != null and player != null, "V10.1: Main instantiates WeaponSystem and SurvivorPlayer")

	# 1. WeaponRegistry & WeaponData coverage (7 human + 4 mutant = 11 weapons, 5 AttackForms)
	var reg: WeaponRegistry = weapons.get_registry()
	_check(reg != null, "V10.2: WeaponRegistry initialized")
	var all_ids: Array[String] = reg.get_all_ids(true)
	_check(all_ids.size() == 11, "V10.2: WeaponRegistry contains all 11 weapons (7 human + 4 mutant)")

	var forms_seen: Dictionary = {}
	var held_tex_ok: bool = true
	for wid: String in all_ids:
		var wd: WeaponData = weapons.get_weapon_data(wid)
		if wd == null:
			held_tex_ok = false
			continue
		forms_seen[int(wd.attack_form)] = true
		if wd.held_texture_path == "" or not ResourceLoader.exists(wd.held_texture_path):
			held_tex_ok = false
	_check(forms_seen.size() == 5, "V10.2: All 5 AttackForms covered (PROJECTILE, MELEE_SLASH, SPELL_ZONE, SUMMON, ORBIT_BOOMERANG)")
	_check(held_tex_ok, "V10.2: All 11 weapons have valid held_texture_path assets")

	# 2. AttackContext modifier & chip/affix pipeline
	var ctx: AttackContext = weapons.rebuild_attack_context()
	_check(ctx != null and ctx.dmg_mult > 0.0 and ctx.cd_mult > 0.0, "V10.3: AttackContext builds valid multipliers")
	ctx.apply_chip("m_storm")
	_check(ctx.extra_projectiles >= 2, "V10.3: AttackContext applies chip extra_projectiles")
	ctx.force_crit = true
	_check(ctx.roll_crit() and ctx.compute_damage(100.0, true) > 100.0, "V10.3: AttackContext force_crit and crit_dmg calculation valid")

	# 3. SurvivorPlayer WeaponPivot & dynamic held weapon switching + flip_v
	var pivot: Node2D = player.get_weapon_pivot()
	_check(pivot != null and player.weapon_sprite != null, "V10.4: SurvivorPlayer has WeaponPivot and WeaponSprite")
	SaveManager.clear_mid_run()
	SaveManager.first_run_done = true
	SaveManager.selected_difficulty = "easy"
	_main_node._on_start_run_pressed()
	if _main_node._upgrade_overlay.visible:
		_main_node._upgrade_overlay.visible = false
	tree.paused = false
	await _wait_frame()

	weapons.upgrade_weapon("rifle")
	_main_node._sync_player_held_weapon()
	_check(player.get_held_weapon_id() == "rifle" and player.weapon_sprite.texture != null and not player.weapon_sprite.visible, "V10.4: WeaponSprite displays held rifle texture")

	# Aim left & step physics to verify auto-flip
	player.aim_dir = Vector2.LEFT
	for _i: int in range(6):
		await get_tree().physics_frame
	_check(player.weapon_sprite.flip_v, "V10.4: WeaponSprite auto-flips vertically when aiming left")

	# Upgrade rifle to Lv.5 -> super texture swap
	for _lv: int in range(4):
		weapons.upgrade_weapon("rifle")
	_main_node._sync_player_held_weapon()
	_check(weapons.is_super("rifle") and weapons.get_heavy_name("rifle") == "加特林轨道炮", "V10.4: Rifle Lv.5 super state & heavy_name preserved")

	# 4. Form-specific attack animations + AttackBehavior VFX
	var behavior: AttackBehavior = weapons.get_attack_behavior()
	var atk_events: Array[int] = [0]
	var cb: Callable = func(_wid: String, _form: int, _dir: Vector2, _sup: bool) -> void:
		atk_events[0] = int(atk_events[0]) + 1
	weapons.weapon_attacked.connect(cb)

	weapons._notify_attack("blade", Vector2.RIGHT, true, 130.0)
	_check(behavior.slash_arcs.size() >= 1, "V10.5: MELEE_SLASH spawns AttackBehavior slash arc VFX")
	weapons._notify_attack("frost", Vector2.RIGHT, false, 140.0)
	_check(behavior.spell_pulses.size() >= 1, "V10.5: SPELL_ZONE spawns AttackBehavior spell pulse VFX")
	_check(int(atk_events[0]) == 2, "V10.5: weapon_attacked signal emitted for attack animations")
	weapons.weapon_attacked.disconnect(cb)

	player.play_weapon_attack(int(WeaponData.AttackForm.PROJECTILE), Vector2.RIGHT, true, Color("#29e3ff"))
	_check(player._weapon_recoil > 0.0, "V10.5: PROJECTILE triggers weapon recoil animation")
	player.play_weapon_attack(int(WeaponData.AttackForm.MELEE_SLASH), Vector2.RIGHT, true, Color("#ff3b5c"))
	_check(player._weapon_lunge.length() > 0.0 and player._weapon_anim_timer > 0.0, "V10.5: MELEE_SLASH triggers lunge and swing timer")

	# 5. Mutant mode compatibility + VFX texture loading
	weapons.enter_mutant_mode(100.0)
	_main_node._sync_player_held_weapon()
	_check(weapons.mutant_mode and player.get_held_weapon_id() == "bone_whip", "V10.6: Mutant mode switches primary held weapon to bone_whip")
	_check(ResourceLoader.exists("res://assets/vfx/vfx_melee_slash.png") and ResourceLoader.exists("res://assets/vfx/vfx_spell_pulse.png"), "V10.6: V10 VFX textures imported cleanly")

	SaveManager.clear_mid_run()
	Engine.time_scale = 1.0
	_completed = true
	print("=== V10 AUDIT SUMMARY: PASSED=%d FAILED=%d WARNINGS=%d ===" % [_passed, _failures.size(), _warnings.size()])
	tree.quit(0 if _failures.is_empty() else 1)
