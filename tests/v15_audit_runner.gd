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
	print("=== V15.0 HERO-WEAPON VISUAL FUSION AUDIT ===")
	var root_scene: PackedScene = load("res://scenes/main.tscn") as PackedScene
	var main_node: Node = root_scene.instantiate()
	get_tree().root.add_child(main_node)
	await _wait_tick()
	await _wait_tick()

	# 1. Verify all 12 hero idle + walk4 sprites load cleanly and preserve exact dimensions
	var hero_ids: Array[String] = ["hero_base", "hero_bio", "hero_demo", "hero_mech", "hero_phantom", "hero_infected"]
	var bad_heroes: int = 0
	for hid: String in hero_ids:
		var t_idle: Texture2D = load("res://assets/sprites/%s.png" % hid) as Texture2D
		var t_walk: Texture2D = load("res://assets/sprites/%s_walk4.png" % hid) as Texture2D
		if t_idle == null or t_walk == null:
			bad_heroes += 1
			continue
		if t_idle.get_width() != 144 or t_idle.get_height() != 144 or t_walk.get_width() != 576 or t_walk.get_height() != 144:
			bad_heroes += 1
	_assert(bad_heroes == 0, "All 12 hero idle/walk4 sprites load cleanly at 144x144 / 576x144")

	# 2. Verify weapon proportion calibration (<= 60% of hero height) & pivot retraction
	var p: SurvivorPlayer = main_node.player as SurvivorPlayer
	_assert(p != null and p.weapon_pivot != null and p.weapon_sprite != null and p.hand_grip_sprite != null, "Player WeaponPivot, WeaponSprite, and HandGripSprite exist")
	if p != null:
		var hero_h: float = 129.0 * 0.74
		p.set_held_weapon("rifle", "res://assets/sprites/weapons/held_rifle.png", 0)
		await _wait_tick()
		var wide_len: float = 256.0 * absf(p.weapon_sprite.scale.x)
		var wide_ratio: float = wide_len / hero_h
		_assert(wide_ratio >= 0.42 and wide_ratio <= 0.60, "Wide weapon length is %.1f%% of hero height (<=60%%)" % (wide_ratio * 100.0))

		p.set_held_weapon("blade", "res://assets/sprites/weapons/held_blade.png", 1)
		await _wait_tick()
		var sq_len: float = 256.0 * absf(p.weapon_sprite.scale.x)
		var sq_ratio: float = sq_len / hero_h
		_assert(sq_ratio <= 0.60, "Square weapon length is %.1f%% of hero height (<=60%%)" % (sq_ratio * 100.0))

		_assert(is_equal_approx(p.weapon_pivot.position.y, -10.0), "WeaponPivot retracted to chest center y=-10.0")
		_assert(p.weapon_sprite.position.x <= 14.0 and p.weapon_sprite.offset.x >= 30.0, "WeaponSprite retracted toward torso with forward grip offset")

		# 3. Verify HandGripSprite texture, class tinting, and aim flip alignment (V19 hides detached overlays)
		_assert(p.hand_grip_sprite.texture != null and not p.hand_grip_sprite.visible, "HandGripSprite has texture and is hidden under V19 integrated sprites")
		p.apply_class_base_stats("mech")
		var mech_col: Color = p.hand_grip_sprite.modulate
		p.apply_class_base_stats("bio")
		var bio_col: Color = p.hand_grip_sprite.modulate
		_assert(mech_col != bio_col, "HandGripSprite dynamically tints per class armor")

		# Start run briefly to verify _physics_process flip_v sync & hit_flash shader
		SaveManager.clear_mid_run()
		SaveManager.first_run_done = true
		main_node._on_start_run_pressed()
		if main_node._upgrade_overlay.visible:
			main_node._upgrade_overlay.visible = false
		get_tree().paused = false
		p.aim_dir = Vector2.LEFT
		for _i: int in range(12):
			await get_tree().physics_frame
		_assert(p.weapon_sprite.flip_v and p.hand_grip_sprite.flip_v and p.hand_grip_sprite.position.y < 0.0, "WeaponSprite and HandGripSprite flip_v & align when aiming left")

		p.aim_dir = Vector2.RIGHT
		for _j: int in range(12):
			await get_tree().physics_frame
		_assert((not p.weapon_sprite.flip_v) and (not p.hand_grip_sprite.flip_v) and p.hand_grip_sprite.position.y > 0.0, "WeaponSprite and HandGripSprite unflip cleanly when aiming right")

		# 4. Verify muted tone & hit_flash.gdshader material sync
		_assert(p.weapon_sprite.modulate.r <= 0.88 and p.weapon_sprite.modulate.g <= 0.88, "WeaponSprite uses muted dark-neutral modulate (<=0.88)")
		_assert(p.weapon_sprite.material == p._flash_mat and p.hand_grip_sprite.material == p._flash_mat, "WeaponSprite & HandGripSprite share player hit_flash ShaderMaterial")
		p.take_damage(10.0)
		await _wait_tick()
		var flash_val: float = float(p._flash_mat.get_shader_parameter("flash_amount"))
		_assert(flash_val > 0.0, "Damage triggers hit_flash flash_amount > 0 on shared ShaderMaterial (val=%.2f)" % flash_val)

		main_node._finish_run(false)
		await _wait_tick()

	print("=== V15.0 AUDIT SUMMARY: PASSED=%d FAILED=%d ===" % [_passed, _failed])
	_completed = true
	get_tree().quit(0 if _failed == 0 else 1)
