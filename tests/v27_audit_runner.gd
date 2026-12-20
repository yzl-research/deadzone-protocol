extends Node

var _passed: int = 0
var _failed: int = 0

func _check(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		printerr("[V27 AUDIT FAIL] " + msg)

func _ready() -> void:
	call_deferred("_run_all")

func _run_all() -> void:
	var orig_weapons: Array = SaveManager.owned_weapons.duplicate()
	var orig_pets: Array = SaveManager.owned_pets.duplicate()
	var orig_eq_w: String = SaveManager.equipped_weapon
	var orig_eq_p: String = SaveManager.equipped_pet
	var orig_coins: int = SaveManager.scrap_coins
	var orig_lv: Dictionary = SaveManager.weapon_levels.duplicate(true)

	# 1. All 18 armory weapons have valid integrated skins (idle 144x144 + walk4 576x144)
	var defs: Array[Dictionary] = ArmoryWeaponSystem.get_weapon_defs()
	_check(defs.size() == 18, "Armory has 18 weapon defs (got %d)" % defs.size())
	var seen_skins: Dictionary = {}
	for wd: Dictionary in defs:
		var wid: String = str(wd.get("id", ""))
		var sid: String = str(wd.get("integrated_skin_id", ""))
		_check(sid != "", "Weapon %s has integrated_skin_id" % wid)
		_check(not seen_skins.has(sid), "Unique integrated_skin_id %s for %s" % [sid, wid])
		seen_skins[sid] = true
		var paths: Dictionary = ArmoryWeaponSystem.get_integrated_skin_paths(wid)
		_check(not paths.is_empty(), "Weapon %s resolves valid skin paths" % wid)
		if not paths.is_empty():
			var walk_tex: Texture2D = load(str(paths["walk"])) as Texture2D
			var idle_tex: Texture2D = load(str(paths["idle"])) as Texture2D
			_check(walk_tex != null and walk_tex.get_width() == 576 and walk_tex.get_height() == 144, "%s walk4 is 576x144" % sid)
			_check(idle_tex != null and idle_tex.get_width() == 144 and idle_tex.get_height() == 144, "%s idle is 144x144" % sid)

	# 2. Verify all 12 new V27.0 skins are explicitly present
	var new_12: Array[String] = [
		"skin_mech_blue", "skin_mech_pink",
		"skin_bio_blue", "skin_bio_pink",
		"skin_demo_blue", "skin_demo_pink",
		"skin_phantom_blue", "skin_phantom_pink",
		"skin_infected_blue", "skin_infected_pink", "skin_infected_gold",
		"skin_universal_blue"
	]
	for sid: String in new_12:
		_check(seen_skins.has(sid), "New V27.0 skin bound: %s" % sid)

	# 3. Verify static code: no SaveManager.equipped_pet = "" reset left in main.gd
	var main_src: String = FileAccess.get_file_as_string("res://scripts/main.gd")
	_check(main_src.find("SaveManager.equipped_pet = \"\"") == -1, "main.gd does not clear SaveManager.equipped_pet")
	_check(main_src.find("SaveManager.equipped_weapon = \"\"") == -1, "main.gd does not clear SaveManager.equipped_weapon")

	# 4. Runtime persistence across menu, exit animation, save/reload, and start_run
	var all_pets: Array = PetSystem.get_pet_defs()
	var test_pet: String = str(all_pets[0]["id"]) if not all_pets.is_empty() else "pet_drone"
	var test_wpn: String = "wpn_phantom_blue"
	if not SaveManager.owned_pets.has(test_pet):
		SaveManager.owned_pets.append(test_pet)
	if not SaveManager.owned_weapons.has(test_wpn):
		SaveManager.owned_weapons.append(test_wpn)
	SaveManager.weapon_levels[test_wpn] = 2
	SaveManager.equipped_pet = test_pet
	SaveManager.equipped_weapon = test_wpn
	SaveManager.save_data()

	# Simulate app restart via load_data()
	SaveManager.equipped_pet = ""
	SaveManager.equipped_weapon = ""
	SaveManager.load_data()
	_check(SaveManager.equipped_pet == test_pet, "equipped_pet persists across save/load restart")
	_check(SaveManager.equipped_weapon == test_wpn, "equipped_weapon persists across save/load restart")

	var main_sc: PackedScene = load("res://scenes/main.tscn") as PackedScene
	var main_n: Node = main_sc.instantiate()
	get_tree().root.add_child(main_n)
	await get_tree().process_frame
	await get_tree().process_frame

	_check(SaveManager.equipped_pet == test_pet, "equipped_pet kept on entering main menu")
	_check(SaveManager.equipped_weapon == test_wpn, "equipped_weapon kept on entering main menu")

	# Start run and verify pet + skin take effect
	if main_n.has_method("_on_start_run_pressed"):
		main_n._on_start_run_pressed()
		await get_tree().process_frame
		await get_tree().process_frame
	_check(SaveManager.equipped_pet == test_pet, "equipped_pet kept after _on_start_run_pressed")
	_check(SaveManager.equipped_weapon == test_wpn, "equipped_weapon kept after _on_start_run_pressed")
	if main_n.has_node("PetFollower") or (main_n.get("pets") != null):
		var pets_node: Node = main_n.get("pets") as Node
		if pets_node != null:
			_check(str(pets_node.get("active_pet_id")) == test_pet or pets_node.visible, "Pet system active during run")

	# Trigger exit to menu animation and ensure loadout is NOT cleared
	if main_n.has_method("_play_exit_to_menu_animation"):
		main_n._exit_anim_playing = false
		main_n._play_exit_to_menu_animation(false)
		await get_tree().process_frame
	_check(SaveManager.equipped_pet == test_pet, "equipped_pet preserved on exit-to-menu")
	_check(SaveManager.equipped_weapon == test_wpn, "equipped_weapon preserved on exit-to-menu")
	get_tree().paused = false

	# Restore original save state
	SaveManager.owned_weapons = orig_weapons
	SaveManager.owned_pets = orig_pets
	SaveManager.equipped_weapon = orig_eq_w
	SaveManager.equipped_pet = orig_eq_p
	SaveManager.scrap_coins = orig_coins
	SaveManager.weapon_levels = orig_lv
	SaveManager.save_data()

	print("[V27 AUDIT] PASSED=%d FAILED=%d" % [_passed, _failed])
	main_n.queue_free()
	await get_tree().process_frame
	get_tree().quit(0 if _failed == 0 else 1)
