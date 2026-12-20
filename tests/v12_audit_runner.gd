extends Node

## Independent QA Suite for Deadzone Protocol V12.0
## Verifies ArmoryWeaponSystem (18 weapons), HD 128px weapon textures + LINEAR filter,
## SaveManager v7 migration & equipped_pet/weapon persistence, unified shop UI at 720x1280 & 450x800,
## in-run weapon injection, and high-rarity weapon/pet VFX.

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
	print("=== DEADZONE PROTOCOL V12.0 ARMORY, HD ART & VFX AUDIT ===")
	var tree: SceneTree = get_tree()
	var wd_timer: SceneTreeTimer = tree.create_timer(30.0, true, false, true)
	wd_timer.timeout.connect(func() -> void:
		if not _completed:
			print("[FAIL] V12.0 audit watchdog timeout")
			print("=== V12 AUDIT SUMMARY: PASSED=%d FAILED=%d WARNINGS=%d ===" % [_passed, _failures.size() + 1, _warnings.size()])
			tree.quit(1)
	)

	# 1. ArmoryWeaponSystem catalog & HD textures
	var defs: Array[Dictionary] = ArmoryWeaponSystem.get_weapon_defs()
	_check(defs.size() == 18, "V12.1: ArmoryWeaponSystem has 18 weapons (5 classes x 3 + 3 general)")
	var tex_ok: bool = true
	var hd_ok: bool = true
	for wd: Dictionary in defs:
		var tpath: String = str(wd.get("held_texture", ""))
		if not ResourceLoader.exists(tpath):
			tex_ok = false
		else:
			var t: Texture2D = load(tpath) as Texture2D
			if t == null or t.get_width() < 128:
				hd_ok = false
	_check(tex_ok, "V12.1: All 18 armory weapon textures exist")
	_check(hd_ok, "V12.1: All armory weapon textures are HD (>= 128px width)")

	# 2. SaveManager v7 buy/upgrade/equip & equipped_pet persistence across load_data()
	SaveManager.scrap_coins = 50000
	SaveManager.owned_weapons.clear()
	SaveManager.weapon_levels.clear()
	SaveManager.equipped_weapon = ""
	if not SaveManager.owned_pets.has("pet_dragon"):
		SaveManager.owned_pets.append("pet_dragon")
	SaveManager.equipped_pet = "pet_dragon"

	var bought: bool = SaveManager.buy_or_equip_weapon("wpn_mech_gold", 13500)
	_check(bought and SaveManager.is_weapon_owned("wpn_mech_gold"), "V12.2: Purchase wpn_mech_gold succeeds")
	_check(SaveManager.equipped_weapon == "wpn_mech_gold", "V12.2: Purchased weapon auto-equips")
	_check(SaveManager.get_weapon_level("wpn_mech_gold") == 1, "V12.2: Newly purchased weapon starts at Lv.1")

	var up1: bool = SaveManager.upgrade_weapon("wpn_mech_gold")
	_check(up1 and SaveManager.get_weapon_level("wpn_mech_gold") == 2, "V12.2: Upgrade weapon increments level to Lv.2")
	SaveManager.save_data()
	SaveManager.equipped_weapon = ""
	SaveManager.equipped_pet = ""
	SaveManager.load_data()
	_check(SaveManager.equipped_weapon == "wpn_mech_gold" and SaveManager.get_weapon_level("wpn_mech_gold") == 2, "V12.2: Save/load preserves equipped_weapon & weapon_levels")
	_check(SaveManager.equipped_pet == "pet_dragon", "V12.2: Save/load preserves equipped_pet (restart clear fixed)")

	# 3. Instantiate main scene & verify UI, Player filter, and VFX
	_main_scene = load("res://scenes/main.tscn") as PackedScene
	_main_node = _main_scene.instantiate()
	tree.root.add_child(_main_node)
	await _wait_frame()
	await _wait_frame()

	var player: SurvivorPlayer = _main_node.player as SurvivorPlayer
	var weapons: WeaponSystem = _main_node.weapons as WeaponSystem
	var vfx: VfxManager = _main_node.vfx as VfxManager
	var pets: PetSystem = _main_node.pets as PetSystem

	_check(player != null and player.weapon_sprite != null and player.weapon_sprite.texture_filter == CanvasItem.TEXTURE_FILTER_LINEAR, "V12.3: WeaponSprite uses TEXTURE_FILTER_LINEAR")

	# Unified Shop UI check
	_main_node._open_armory_shop_modal("weapons")
	await _wait_frame()
	var vp_w: float = _main_node.get_viewport().get_visible_rect().size.x
	var ov_w: int = _count_overflow_x(_main_node._pet_shop_overlay, vp_w)
	_check(_main_node._pet_shop_overlay.visible and ov_w == 0, "V12.4: Armory Weapons tab opens with 0 horizontal overflow (w=%.0f)" % vp_w)
	_main_node._weapon_class_filter = "general"
	_main_node._rebuild_pet_shop_modal()
	await _wait_frame()
	_check(_count_overflow_x(_main_node._pet_shop_overlay, vp_w) == 0, "V12.4: Armory General filter has 0 horizontal overflow")
	_main_node._shop_main_tab = "pets"
	_main_node._rebuild_pet_shop_modal()
	await _wait_frame()
	_check(_count_overflow_x(_main_node._pet_shop_overlay, vp_w) == 0, "V12.4: Pet shop tab has 0 horizontal overflow")
	_main_node._pet_shop_overlay.visible = false

	# 4. In-run injection & high-rarity VFX
	SaveManager.clear_mid_run()
	SaveManager.first_run_done = true
	SaveManager.selected_difficulty = "easy"
	_main_node._on_start_run_pressed()
	if _main_node._upgrade_overlay.visible:
		_main_node._upgrade_overlay.visible = false
	tree.paused = false
	await _wait_frame()

	_check(weapons.armory_weapon_id == "wpn_mech_gold", "V12.5: Equipped armory weapon injected into WeaponSystem")
	_check(weapons.get_weapon_lv("arc") >= 1, "V12.5: Equipped armory weapon grants base weapon 'arc'")
	_check(not player.weapon_sprite.visible and player.weapon_sprite.texture != null, "V12.5: Player WeaponSprite renders equipped armory HD texture")

	# Exercise high-rarity VFX & Dragon/Wolf pet abilities
	vfx.spawn_energy_trail(player.global_position, Vector2(400, 0), Color("#ffd43b"), 7.0, 0.2)
	vfx.spawn_crescent_afterimage(player.global_position, 0.4, 96.0, Color("#ff6eb4"))
	vfx.spawn_ground_rune(player.global_position, 82.0, Color("#ff922b"), 0.8)
	vfx.spawn_sky_strike(player.global_position + Vector2(60, 0), Color("#70f0ff"), 72.0)
	vfx.spawn_dragon_beam(player.global_position, 0.0, 320.0, Color("#ffd43b"))
	weapons._trigger_armory_vfx(player.global_position, Vector2.RIGHT, 140.0)
	await _wait_frame()
	_check(vfx._dragon_beams.size() >= 1 and vfx._sky_strikes.size() >= 1 and vfx._runes.size() >= 1, "V12.6: VfxManager high-rarity beams/strikes/runes active")

	_main_node._finish_run(false)
	SaveManager.equipped_weapon = ""
	SaveManager.equipped_pet = ""
	SaveManager.save_data()
	_completed = true
	print("=== V12 AUDIT SUMMARY: PASSED=%d FAILED=%d WARNINGS=%d ===" % [_passed, _failures.size(), _warnings.size()])
	tree.quit(0 if _failures.is_empty() else 1)
