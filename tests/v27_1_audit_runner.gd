extends Node

var _passed: int = 0
var _failed: int = 0

func _check(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		printerr("[V27.1 AUDIT FAIL] " + msg)

func _frame_atlas_path(anim: AnimatedSprite2D, anim_name: StringName) -> String:
	if anim == null or anim.sprite_frames == null:
		return ""
	if not anim.sprite_frames.has_animation(anim_name):
		return ""
	var tex: Texture2D = anim.sprite_frames.get_frame_texture(anim_name, 0)
	if tex is AtlasTexture:
		var atlas: Texture2D = (tex as AtlasTexture).atlas
		return atlas.resource_path if atlas != null else ""
	return tex.resource_path if tex != null else ""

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

	var cases: Array[Array] = [
		["wpn_mech_blue", "skin_mech_blue", "mech"],
		["wpn_mech_pink", "skin_mech_pink", "mech"],
		["wpn_mech_gold", "skin_mech_gold", "mech"],
		["wpn_bio_blue", "skin_bio_blue", "bio"],
		["wpn_demo_gold", "skin_demo_gold", "demo"],
		["wpn_gen_gold", "skin_universal_gold", "mech"],
	]

	for c: Array in cases:
		var wid: String = str(c[0])
		var sid: String = str(c[1])
		var cid: String = str(c[2])
		var expected_walk: String = "res://assets/sprites/skins/%s_walk4.png" % sid
		var expected_idle: String = "res://assets/sprites/skins/%s.png" % sid

		if not SaveManager.owned_weapons.has(wid):
			SaveManager.owned_weapons.append(wid)
		SaveManager.weapon_levels[wid] = 1
		SaveManager.equipped_weapon = wid

		main_n.player.set("active_class_id", cid)
		main_n._on_start_run_pressed()
		await get_tree().process_frame

		var p: Node = main_n.player
		var anim: AnimatedSprite2D = p.get("_anim") as AnimatedSprite2D
		_check(_frame_atlas_path(anim, &"walk") == expected_walk, "%s after _on_start_run_pressed walk == %s (got %s)" % [wid, expected_walk, _frame_atlas_path(anim, &"walk")])
		_check(_frame_atlas_path(anim, &"idle") == expected_idle, "%s after _on_start_run_pressed idle == %s (got %s)" % [wid, expected_idle, _frame_atlas_path(anim, &"idle")])

		# Simulate class trial selection calling player.set_class_skin(cid)
		p.set_class_skin(cid)
		get_tree().paused = false
		for _i: int in range(6):
			await get_tree().process_frame

		_check(_frame_atlas_path(anim, &"walk") == expected_walk, "%s after set_class_skin(%s) + 6 frames walk == %s (got %s)" % [wid, cid, expected_walk, _frame_atlas_path(anim, &"walk")])
		_check(_frame_atlas_path(anim, &"idle") == expected_idle, "%s after set_class_skin(%s) + 6 frames idle == %s (got %s)" % [wid, cid, expected_idle, _frame_atlas_path(anim, &"idle")])

		# Detached weapon sprites must remain hidden
		var ws: Sprite2D = p.get("weapon_sprite") as Sprite2D
		var af: Sprite2D = p.get("arm_forearm_sprite") as Sprite2D
		var hg: Sprite2D = p.get("hand_grip_sprite") as Sprite2D
		_check(ws == null or not ws.visible, "%s weapon_sprite stays hidden" % wid)
		_check(af == null or not af.visible, "%s arm_forearm_sprite stays hidden" % wid)
		_check(hg == null or not hg.visible, "%s hand_grip_sprite stays hidden" % wid)

	# Restore original save state
	SaveManager.owned_weapons = orig_weapons
	SaveManager.equipped_weapon = orig_eq_w
	SaveManager.weapon_levels = orig_lv
	SaveManager.first_run_done = orig_first
	SaveManager.save_data()

	print("[V27.1 AUDIT] PASSED=%d FAILED=%d" % [_passed, _failed])
	main_n.queue_free()
	await get_tree().process_frame
	get_tree().quit(0 if _failed == 0 else 1)
