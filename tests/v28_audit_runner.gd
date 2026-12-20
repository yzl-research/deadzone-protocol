extends Node

var _passed: int = 0
var _failed: int = 0

func _check(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		printerr("[V28 AUDIT FAIL] " + msg)

func _frame_atlas_path(anim: AnimatedSprite2D, anim_name: StringName) -> String:
	if anim == null or anim.sprite_frames == null or not anim.sprite_frames.has_animation(anim_name):
		return ""
	var tex: Texture2D = anim.sprite_frames.get_frame_texture(anim_name, 0)
	if tex is AtlasTexture:
		var atlas: Texture2D = (tex as AtlasTexture).atlas
		return atlas.resource_path if atlas != null else ""
	return tex.resource_path if tex != null else ""

func _color_delta(a: Color, b: Color) -> float:
	return absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b)

func _ready() -> void:
	call_deferred("_run_all")

func _run_all() -> void:
	var orig_weapons: Array = SaveManager.owned_weapons.duplicate()
	var orig_pets: Array = SaveManager.owned_pets.duplicate()
	var orig_eq_w: String = SaveManager.equipped_weapon
	var orig_eq_p: String = SaveManager.equipped_pet
	var orig_lv: Dictionary = SaveManager.weapon_levels.duplicate(true)
	var orig_first: bool = SaveManager.first_run_done

	SaveManager.first_run_done = true
	var main_sc: PackedScene = load("res://scenes/main.tscn") as PackedScene
	var main_n: Node = main_sc.instantiate()
	get_tree().root.add_child(main_n)
	await get_tree().process_frame
	await get_tree().process_frame

	var p: Node = main_n.player
	var anim: AnimatedSprite2D = p.get("_anim") as AnimatedSprite2D
	var halo: Sprite2D = p.get("_rarity_halo") as Sprite2D

	var cases: Array[Array] = [
		# [weapon_id, selected_class, expected_walk_path, expected_halo_color, label]
		["wpn_mech_blue", "bio", "res://assets/sprites/skins/skin_bio_mech_blue_walk4.png", Color("#38bdf8"), "cross-class exact bio + mech_blue"],
		["wpn_mech_blue", "mech", "res://assets/sprites/skins/skin_mech_blue_walk4.png", Color("#38bdf8"), "same-class mech + mech_blue"],
		["wpn_bio_pink", "demo", "res://assets/sprites/hero_demo_walk4.png", Color("#ff6eb4"), "cross-class demo + bio_pink"],
		["wpn_gen_gold", "phantom", "res://assets/sprites/skins/skin_universal_gold_walk4.png", Color("#ffd43b"), "universal phantom + gen_gold"],
	]

	for c: Array in cases:
		var wid: String = str(c[0])
		var cid: String = str(c[1])
		var expected_walk: String = str(c[2])
		var expected_col: Color = c[3] as Color
		var label: String = str(c[4])

		if not SaveManager.owned_weapons.has(wid):
			SaveManager.owned_weapons.append(wid)
		SaveManager.weapon_levels[wid] = 1
		SaveManager.equipped_weapon = wid

		# Order 1: start_run (sets weapon) -> then select class trial
		p.set("active_class_id", "")
		main_n._on_start_run_pressed()
		await get_tree().process_frame
		p.set_class_skin(cid)
		get_tree().paused = false
		for _i: int in range(6):
			await get_tree().physics_frame

		var got_walk: String = _frame_atlas_path(anim, &"walk")
		_check(got_walk == expected_walk, "%s (order1): walk == %s (got %s)" % [label, expected_walk, got_walk])
		_check(halo != null and halo.visible and _color_delta(halo.modulate, expected_col) < 0.08, "%s (order1): RarityHalo matches %s" % [label, str(expected_col)])
		_check(anim != null and ((anim.scale.x + anim.scale.y) * 0.5) >= 0.74, "%s: scale >= 0.75 (got %s)" % [label, str(anim.scale)])

		# Order 2: class already set -> then set weapon skin
		main_n._on_start_run_pressed()
		await get_tree().process_frame
		var got_walk2: String = _frame_atlas_path(anim, &"walk")
		_check(got_walk2 == expected_walk, "%s (order2): walk == %s (got %s)" % [label, expected_walk, got_walk2])

	# Persistence check across exit-to-menu & save/load
	var all_pets: Array = PetSystem.get_pet_defs()
	var test_pet: String = str(all_pets[0]["id"]) if not all_pets.is_empty() else "pet_drone"
	if not SaveManager.owned_pets.has(test_pet):
		SaveManager.owned_pets.append(test_pet)
	SaveManager.equipped_pet = test_pet
	SaveManager.equipped_weapon = "wpn_mech_blue"
	SaveManager.save_data()
	main_n._exit_anim_playing = false
	main_n._play_exit_to_menu_animation(false)
	await get_tree().process_frame
	get_tree().paused = false
	_check(SaveManager.equipped_pet == test_pet, "equipped_pet preserved on exit-to-menu")
	_check(SaveManager.equipped_weapon == "wpn_mech_blue", "equipped_weapon preserved on exit-to-menu")

	SaveManager.equipped_pet = ""
	SaveManager.equipped_weapon = ""
	SaveManager.load_data()
	_check(SaveManager.equipped_pet == test_pet, "equipped_pet restored on load_data")
	_check(SaveManager.equipped_weapon == "wpn_mech_blue", "equipped_weapon restored on load_data")

	# Restore original save state
	SaveManager.owned_weapons = orig_weapons
	SaveManager.owned_pets = orig_pets
	SaveManager.equipped_weapon = orig_eq_w
	SaveManager.equipped_pet = orig_eq_p
	SaveManager.weapon_levels = orig_lv
	SaveManager.first_run_done = orig_first
	SaveManager.save_data()

	print("[V28 AUDIT] PASSED=%d FAILED=%d" % [_passed, _failed])
	main_n.queue_free()
	await get_tree().process_frame
	get_tree().quit(0 if _failed == 0 else 1)
