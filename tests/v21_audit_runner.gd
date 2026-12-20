extends Node

var _passed: int = 0
var _failed: int = 0
var _completed: bool = false

func _ready() -> void:
	call_deferred("_run_all")

func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
		print("[PASS] %s" % msg)
	else:
		_failed += 1
		push_error("[FAIL] %s" % msg)
		print("[FAIL] %s" % msg)

func _wait_tick() -> void:
	await get_tree().process_frame
	await get_tree().process_frame

func _run_all() -> void:
	print("=== V21.0 MYTHIC INTEGRATED SKINS & DARK STEEL CARDS AUDIT ===")

	# 1. Verify all 6 mythic integrated skins load at 144x144 / 576x144 with transparent corners
	var skin_weapons: Array[String] = [
		"wpn_gen_gold", "wpn_gen_pink", "wpn_demo_gold",
		"wpn_mech_gold", "wpn_bio_gold", "wpn_phantom_gold"
	]
	var bad_skins: int = 0
	var bad_alpha: int = 0
	for wid: String in skin_weapons:
		var info: Dictionary = ArmoryWeaponSystem.get_integrated_skin_paths(wid)
		if info.is_empty():
			bad_skins += 1
			continue
		var t_idle: Texture2D = load(str(info["idle"])) as Texture2D
		var t_walk: Texture2D = load(str(info["walk"])) as Texture2D
		if t_idle == null or t_walk == null:
			bad_skins += 1
			continue
		if t_idle.get_width() != 144 or t_idle.get_height() != 144 or t_walk.get_width() != 576 or t_walk.get_height() != 144:
			bad_skins += 1
		var img_w: Image = t_walk.get_image()
		if img_w != null and (img_w.get_pixel(0, 0).a >= 0.05 or img_w.get_pixel(575, 0).a >= 0.05):
			bad_alpha += 1
	_assert(bad_skins == 0, "All 6 mythic weapon integrated skins mapped & load at 144x144 / 576x144")
	_assert(bad_alpha == 0, "All 6 mythic integrated skin walk4 sheets have transparent corners (alpha < 0.05)")

	var root_scene: PackedScene = load("res://scenes/main.tscn") as PackedScene
	var main_node: Node = root_scene.instantiate()
	get_tree().root.add_child(main_node)
	await _wait_tick()
	await _wait_tick()

	# 2. Verify SurvivorPlayer.set_weapon_skin switches SpriteFrames & keeps detached sprites hidden
	var p: SurvivorPlayer = main_node.player as SurvivorPlayer
	_assert(p != null, "SurvivorPlayer exists")
	if p != null:
		var mech_info: Dictionary = ArmoryWeaponSystem.get_integrated_skin_paths("wpn_mech_gold")
		p.set_weapon_skin(str(mech_info["walk"]), str(mech_info["idle"]), Color("#ffd43b"))
		_assert(p._anim.sprite_frames != null and p._anim.sprite_frames.get_frame_count(&"walk") == 4, "set_weapon_skin loads 4-frame walk animation")
		_assert(not p.weapon_pivot.visible and not p.weapon_sprite.visible and not p.arm_forearm_sprite.visible and not p.hand_grip_sprite.visible, "Detached weapon/arm nodes remain hidden with mythic skin active")
		_assert(p._weapon_rarity_color.is_equal_approx(Color("#ffd43b")), "Mythic skin sets weapon rarity aura color")

		# Preserve skin across apply_class_base_stats
		p.apply_class_base_stats("mech")
		_assert(p._active_weapon_skin_walk == str(mech_info["walk"]), "Mythic skin preserved across apply_class_base_stats")

		# Non-skin weapon aura fallback
		p.set_weapon_skin("", "", Color("#38bdf8"))
		_assert(p._weapon_rarity_color.is_equal_approx(Color("#38bdf8")), "Non-skin armory weapon activates rarity foot-ring glow")
		p.clear_weapon_skin()

	# 3. Verify Armory & Pet Shop cards/tabs/buttons use dark steel StyleBoxTexture
	main_node._open_armory_shop_modal("weapons")
	await _wait_tick()
	var bad_shop_panels: int = 0
	var shop_box: VBoxContainer = main_node._pet_shop_box as VBoxContainer
	if shop_box != null:
		var stk: Array[Node] = [shop_box]
		while not stk.is_empty():
			var cur: Node = stk.pop_back()
			if cur is PanelContainer and (cur as PanelContainer).custom_minimum_size.x != 80.0:
				if not ((cur as PanelContainer).get_theme_stylebox("panel") is StyleBoxTexture):
					bad_shop_panels += 1
			for ch: Node in cur.get_children():
				stk.append(ch)
	_assert(bad_shop_panels == 0, "All Armory weapon shop cards & icon boxes use dark steel StyleBoxTexture")

	# 4. Verify Tactical Upgrade Card uses dark steel StyleBoxTexture
	var test_card: Control = main_node._build_tactical_card("res://assets/sprites/weapons/held_rifle.png", "脉冲步枪", "测试描述", "Lv.2", Color("#38bdf8"), 1, 5, func() -> void: pass)
	_assert(test_card is Button and (test_card as Button).get_theme_stylebox("normal") is StyleBoxTexture, "Tactical upgrade card uses dark steel StyleBoxTexture")
	test_card.queue_free()

	main_node._pet_shop_overlay.visible = false
	await _wait_tick()

	print("=== V21.0 AUDIT SUMMARY: PASSED=%d FAILED=%d ===" % [_passed, _failed])
	_completed = true
	get_tree().quit(0 if _failed == 0 else 1)
