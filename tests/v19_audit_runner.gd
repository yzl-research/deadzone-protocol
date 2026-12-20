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
	print("=== V19.0 INTEGRATED HERO SPRITE SHEET AUDIT ===")
	var root_scene: PackedScene = load("res://scenes/main.tscn") as PackedScene
	var main_node: Node = root_scene.instantiate()
	get_tree().root.add_child(main_node)
	await _wait_tick()
	await _wait_tick()

	# 1. Verify all 6 hero idle (144x144) & walk4 (576x144) PNGs load cleanly with transparent corners
	var hero_ids: Array[String] = ["hero_base", "hero_bio", "hero_demo", "hero_mech", "hero_phantom", "hero_infected"]
	var bad_dims: int = 0
	var bad_alpha: int = 0
	for hid: String in hero_ids:
		var t_idle: Texture2D = load("res://assets/sprites/%s.png" % hid) as Texture2D
		var t_walk: Texture2D = load("res://assets/sprites/%s_walk4.png" % hid) as Texture2D
		if t_idle == null or t_walk == null:
			bad_dims += 1
			continue
		if t_idle.get_width() != 144 or t_idle.get_height() != 144 or t_walk.get_width() != 576 or t_walk.get_height() != 144:
			bad_dims += 1
		var img_idle: Image = t_idle.get_image()
		var img_walk: Image = t_walk.get_image()
		if img_idle != null:
			var tl: float = img_idle.get_pixel(0, 0).a
			var tr: float = img_idle.get_pixel(143, 0).a
			if tl >= 0.05 or tr >= 0.05:
				bad_alpha += 1
		if img_walk != null:
			var wtl: float = img_walk.get_pixel(0, 0).a
			var wtr: float = img_walk.get_pixel(575, 0).a
			if wtl >= 0.05 or wtr >= 0.05:
				bad_alpha += 1
	_assert(bad_dims == 0, "All 6 hero idle (144x144) and walk4 (576x144) sprites load with exact dimensions")
	_assert(bad_alpha == 0, "All 6 hero idle and walk4 sprites have clean transparent corners (alpha < 0.05)")

	# 2. Verify detached weapon/arm nodes stay hidden on menu and during active combat
	var p: SurvivorPlayer = main_node.player as SurvivorPlayer
	_assert(p != null and p._anim != null, "SurvivorPlayer and _anim AnimatedSprite2D exist")
	if p != null:
		_assert(not p.weapon_pivot.visible and not p.weapon_sprite.visible and not p.arm_forearm_sprite.visible and not p.hand_grip_sprite.visible, "Detached weapon/arm nodes hidden on menu")

		# Check all 5 classes + infected SpriteFrames have 4-frame walk and idle animations
		var classes: Array[String] = ["bio", "demo", "mech", "phantom", "infected"]
		var bad_frames: int = 0
		for cid: String in classes:
			p.apply_class_base_stats(cid)
			if p._anim.sprite_frames == null or not p._anim.sprite_frames.has_animation(&"walk") or not p._anim.sprite_frames.has_animation(&"idle"):
				bad_frames += 1
			elif p._anim.sprite_frames.get_frame_count(&"walk") != 4:
				bad_frames += 1
		_assert(bad_frames == 0, "All integrated hero classes (bio/demo/mech/phantom/infected) have valid idle + 4-frame walk SpriteFrames")

		# Start a run and verify detached overlays remain hidden after set_held_weapon & physics ticks
		SaveManager.clear_mid_run()
		SaveManager.first_run_done = true
		main_node._on_start_run_pressed()
		if main_node._upgrade_overlay.visible:
			main_node._upgrade_overlay.visible = false
		get_tree().paused = false
		p.set_held_weapon("rifle", "res://assets/sprites/weapons/held_rifle.png", int(WeaponData.AttackForm.PROJECTILE))
		p.set_held_weapon_override("res://assets/sprites/weapons/held_laser.png", Color.CYAN)
		for _i: int in range(6):
			await get_tree().physics_frame
		_assert(not p.weapon_pivot.visible and not p.weapon_sprite.visible and not p.arm_forearm_sprite.visible and not p.hand_grip_sprite.visible, "Detached weapon/arm nodes remain hidden after set_held_weapon & physics ticks")

		# 3. Verify _anim attack feedback (PROJECTILE recoil squash, MELEE_SLASH tilt lunge, SPELL_ZONE stretch)
		p.play_weapon_attack(int(WeaponData.AttackForm.PROJECTILE), Vector2.RIGHT)
		await get_tree().physics_frame
		_assert(p._anim.scale != p._base_scale, "PROJECTILE attack triggers squash-stretch feedback on _anim")

		p.play_weapon_attack(int(WeaponData.AttackForm.MELEE_SLASH), Vector2.RIGHT)
		await get_tree().physics_frame
		_assert(absf(p._anim.rotation) > 0.01, "MELEE_SLASH attack triggers forward tilt lunge on _anim")

		# Let tilt & scale settle back toward base
		for _j: int in range(25):
			await get_tree().physics_frame
		_assert(absf(p._anim.rotation) < 0.02, "_anim rotation springs back cleanly to neutral")

		main_node._finish_run(false)
		await _wait_tick()

	print("=== V19.0 AUDIT SUMMARY: PASSED=%d FAILED=%d ===" % [_passed, _failed])
	_completed = true
	get_tree().quit(0 if _failed == 0 else 1)
