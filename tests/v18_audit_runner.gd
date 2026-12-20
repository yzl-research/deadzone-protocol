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
	print("=== V18.0 PAPER-DOLL ARM & WEAPON ANCHOR AUDIT ===")
	var root_scene: PackedScene = load("res://scenes/main.tscn") as PackedScene
	var main_node: Node = root_scene.instantiate()
	get_tree().root.add_child(main_node)
	await _wait_tick()
	await _wait_tick()

	var p: SurvivorPlayer = main_node.player as SurvivorPlayer
	_assert(p != null and p.arm_forearm_sprite != null and p.weapon_pivot != null and p.hand_grip_sprite != null, "Paper-doll ArmForearmSprite, WeaponPivot, and HandGripSprite exist")
	if p != null:
		# 1. Forearm texture, shader, & class tinting
		_assert(p.arm_forearm_sprite.texture != null and p.arm_forearm_sprite.material == p._flash_mat, "ArmForearmSprite has texture and shares hit_flash ShaderMaterial")
		p.apply_class_base_stats("mech")
		var c_mech: Color = p.arm_forearm_sprite.modulate
		p.apply_class_base_stats("phantom")
		var c_phan: Color = p.arm_forearm_sprite.modulate
		_assert(c_mech != c_phan, "ArmForearmSprite dynamically tints per class armor")

		# 2. Per-weapon-form grip anchors
		p.set_held_weapon("rifle", "res://assets/sprites/weapons/held_rifle.png", int(WeaponData.AttackForm.PROJECTILE))
		_assert(is_equal_approx(p.weapon_sprite.offset.x, 28.0), "PROJECTILE grip anchor calibrated (offset.x=28.0)")
		p.set_held_weapon("blade", "res://assets/sprites/weapons/held_blade.png", int(WeaponData.AttackForm.MELEE_SLASH))
		_assert(is_equal_approx(p.weapon_sprite.offset.x, 42.0), "MELEE_SLASH pommel anchor calibrated (offset.x=42.0)")
		p.set_held_weapon("spore", "res://assets/sprites/weapons/held_acid_spit.png", int(WeaponData.AttackForm.SPELL_ZONE))
		_assert(is_equal_approx(p.weapon_sprite.offset.x, 22.0), "SPELL_ZONE wrist anchor calibrated (offset.x=22.0)")

		# 3. Shoulder coaxial rotation, flip sync & recoil
		SaveManager.clear_mid_run()
		SaveManager.first_run_done = true
		main_node._on_start_run_pressed()
		if main_node._upgrade_overlay.visible:
			main_node._upgrade_overlay.visible = false
		get_tree().paused = false
		p.set_held_weapon("rifle", "res://assets/sprites/weapons/held_rifle.png", int(WeaponData.AttackForm.PROJECTILE))
		p.aim_dir = Vector2.LEFT
		for _i: int in range(12):
			await get_tree().physics_frame
		_assert(is_equal_approx(p.weapon_pivot.position.y, -10.0) and p.weapon_pivot.position.x < 0.0, "WeaponPivot anchored at left shoulder when facing left")
		_assert(p.arm_forearm_sprite.flip_v and p.weapon_sprite.flip_v and p.hand_grip_sprite.flip_v, "ArmForearmSprite, WeaponSprite, and HandGripSprite flip_v in unison")

		p.aim_dir = Vector2.RIGHT
		for _j: int in range(12):
			await get_tree().physics_frame
		_assert(p.weapon_pivot.position.x > 0.0 and not p.arm_forearm_sprite.flip_v, "WeaponPivot & ArmForearmSprite unflip cleanly when facing right")

		var pre_arm_x: float = p.arm_forearm_sprite.position.x
		p.play_weapon_attack(int(WeaponData.AttackForm.PROJECTILE), Vector2.RIGHT)
		await get_tree().physics_frame
		_assert(p.arm_forearm_sprite.position.x < pre_arm_x, "ArmForearmSprite recoils coaxially with WeaponSprite")

		main_node._finish_run(false)
		await _wait_tick()

	print("=== V18.0 AUDIT SUMMARY: PASSED=%d FAILED=%d ===" % [_passed, _failed])
	_completed = true
	get_tree().quit(0 if _failed == 0 else 1)
