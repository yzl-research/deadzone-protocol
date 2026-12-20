extends Node

var _passed: int = 0
var _failed: int = 0

func _check(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		printerr("[V27.2 AUDIT FAIL] " + msg)

func _ready() -> void:
	call_deferred("_run_all")

func _run_all() -> void:
	var orig_weapons: Array = SaveManager.owned_weapons.duplicate()
	var orig_eq_w: String = SaveManager.equipped_weapon
	var orig_lv: Dictionary = SaveManager.weapon_levels.duplicate(true)
	var orig_first: bool = SaveManager.first_run_done

	SaveManager.first_run_done = true
	var main_sc: PackedScene = load("res://scenes/main.tscn") as PackedScene
	var main_n: Node = main_sc.instantiate()
	get_tree().root.add_child(main_n)
	await get_tree().process_frame
	await get_tree().process_frame

	var p: Node = main_n.player
	_check(p != null, "Player node exists")
	if p != null:
		var bs: Vector2 = p.get("_base_scale") as Vector2
		_check(bs.is_equal_approx(Vector2(0.76, 0.76)), "Player _base_scale == (0.76, 0.76) (got %s)" % str(bs))

		var halo: Sprite2D = p.get("_rarity_halo") as Sprite2D
		_check(halo != null and halo.name == "RarityHalo", "RarityHalo node exists under player")

		var mat: ShaderMaterial = p.get("_flash_mat") as ShaderMaterial
		_check(mat != null, "Player _flash_mat ShaderMaterial exists")
		if mat != null:
			var rs: float = float(mat.get_shader_parameter("rim_strength"))
			var bl: float = float(mat.get_shader_parameter("brightness_lift"))
			_check(rs >= 0.40, "Rim light enabled (rim_strength=%.2f)" % rs)
			_check(bl >= 1.10, "Brightness lift enabled (brightness_lift=%.2f)" % bl)

		# Default (unequipped) -> cold silver halo
		SaveManager.equipped_weapon = ""
		main_n._on_start_run_pressed()
		get_tree().paused = false
		for _i: int in range(15):
			await get_tree().physics_frame
		var anim: AnimatedSprite2D = p.get("_anim") as AnimatedSprite2D
		_check(anim != null and anim.scale.x >= 0.75 and anim.scale.y >= 0.75, "Scale stays >= 0.75 after 15 physics frames (got %s)" % str(anim.scale))

		# Check rarity halo color shifts for blue / pink / gold weapons
		var test_cases: Array[Array] = [
			["wpn_mech_blue", Color("#38bdf8")],
			["wpn_mech_pink", Color("#ff6eb4")],
			["wpn_mech_gold", Color("#ffd43b")],
		]
		for tc: Array in test_cases:
			var wid: String = str(tc[0])
			var expected_c: Color = tc[1] as Color
			if not SaveManager.owned_weapons.has(wid):
				SaveManager.owned_weapons.append(wid)
			SaveManager.weapon_levels[wid] = 1
			SaveManager.equipped_weapon = wid
			main_n._on_start_run_pressed()
			get_tree().paused = false
			await get_tree().process_frame
			if halo != null:
				var d: float = absf(halo.modulate.r - expected_c.r) + absf(halo.modulate.g - expected_c.g) + absf(halo.modulate.b - expected_c.b)
				_check(d < 0.08, "RarityHalo matches %s accent color (delta=%.3f)" % [wid, d])

	# Verify new skin_mech_blue brightness & size
	var mb_tex: Texture2D = load("res://assets/sprites/skins/skin_mech_blue.png") as Texture2D
	_check(mb_tex != null and mb_tex.get_width() == 144 and mb_tex.get_height() == 144, "New skin_mech_blue.png is 144x144")
	var mb_w_tex: Texture2D = load("res://assets/sprites/skins/skin_mech_blue_walk4.png") as Texture2D
	_check(mb_w_tex != null and mb_w_tex.get_width() == 576 and mb_w_tex.get_height() == 144, "New skin_mech_blue_walk4.png is 576x144")

	# Restore original save state
	SaveManager.owned_weapons = orig_weapons
	SaveManager.equipped_weapon = orig_eq_w
	SaveManager.weapon_levels = orig_lv
	SaveManager.first_run_done = orig_first
	SaveManager.save_data()

	print("[V27.2 AUDIT] PASSED=%d FAILED=%d" % [_passed, _failed])
	main_n.queue_free()
	await get_tree().process_frame
	get_tree().quit(0 if _failed == 0 else 1)
