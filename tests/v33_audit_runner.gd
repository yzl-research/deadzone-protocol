extends Node

var _passed: int = 0
var _failed: int = 0

func _check(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		printerr("[V33 AUDIT FAIL] " + msg)

func _frame_atlas_path(anim: AnimatedSprite2D, anim_name: StringName) -> String:
	if anim == null or anim.sprite_frames == null or not anim.sprite_frames.has_animation(anim_name):
		return ""
	var tex: Texture2D = anim.sprite_frames.get_frame_texture(anim_name, 0)
	if tex is AtlasTexture:
		var atlas: Texture2D = (tex as AtlasTexture).atlas
		return atlas.resource_path if atlas != null else ""
	return tex.resource_path if tex != null else ""

func _ready() -> void:
	call_deferred("_run_all")

func _run_all() -> void:
	var orig_weapons: Array[String] = SaveManager.owned_weapons.duplicate()
	var orig_eq_w: String = SaveManager.equipped_weapon
	var orig_lv: Dictionary = SaveManager.weapon_levels.duplicate(true)
	var orig_first: bool = SaveManager.first_run_done

	var classes: Array[String] = ["bio", "mech", "demo", "phantom", "infected"]
	var all_defs: Array[Dictionary] = ArmoryWeaponSystem.get_weapon_defs()
	_check(all_defs.size() == 18, "Armory has 18 weapons")

	var all_ids: Array[String] = []
	var lvs: Dictionary = {}
	for wd: Dictionary in all_defs:
		var wid: String = str(wd["id"])
		all_ids.append(wid)
		lvs[wid] = 1
	SaveManager.owned_weapons = all_ids
	SaveManager.weapon_levels = lvs
	SaveManager.first_run_done = true

	var main_sc: PackedScene = load("res://scenes/main.tscn") as PackedScene
	var main_n: Node = main_sc.instantiate()
	get_tree().root.add_child(main_n)
	await get_tree().process_frame
	await get_tree().process_frame

	var p: Node = main_n.player
	var anim: AnimatedSprite2D = p.get("_anim") as AnimatedSprite2D
	var halo: Sprite2D = p.get("_rarity_halo") as Sprite2D

	# 1. Verify ALL 90/90 (5 classes x 18 weapons) exist with exact 576x144 walk4 and 144x144 idle and render verbatim
	for cid: String in classes:
		for wd: Dictionary in all_defs:
			var wid: String = str(wd["id"])
			var expected_sid: String = ""
			if wid.begins_with("wpn_%s_" % cid):
				expected_sid = "skin_" + wid.trim_prefix("wpn_")
			elif wid.begins_with("wpn_gen_"):
				if cid == "phantom":
					expected_sid = "skin_universal_%s" % str(wd["rarity"])
				else:
					expected_sid = "skin_%s_universal_%s" % [cid, str(wd["rarity"])]
			else:
				expected_sid = "skin_%s_%s" % [cid, wid.trim_prefix("wpn_")]

			var expected_walk: String = "res://assets/sprites/skins/%s_walk4.png" % expected_sid
			var expected_idle: String = "res://assets/sprites/skins/%s.png" % expected_sid
			var wt: Texture2D = load(expected_walk) as Texture2D
			var it: Texture2D = load(expected_idle) as Texture2D
			_check(wt != null and wt.get_width() == 576 and wt.get_height() == 144, "%s walk4 is 576x144" % expected_sid)
			_check(it != null and it.get_width() == 144 and it.get_height() == 144, "%s idle is 144x144" % expected_sid)

			var info: Dictionary = ArmoryWeaponSystem.get_skin_paths_for_class_and_weapon(cid, wid)
			_check(str(info.get("skin_id", "")) == expected_sid, "%s + %s resolves to %s (got %s)" % [cid, wid, expected_sid, str(info.get("skin_id", ""))])

			SaveManager.equipped_weapon = wid
			var run_w: Dictionary = main_n._apply_run_weapon_for_class(cid)
			p.set_class_skin(cid)
			await get_tree().process_frame
			_check(str(run_w.get("id", "")) == wid, "%s keeps equipped %s (no fallback)" % [cid, wid])
			_check(_frame_atlas_path(anim, &"walk") == expected_walk, "%s + %s renders %s (got %s)" % [cid, wid, expected_walk, _frame_atlas_path(anim, &"walk")])

	# 2. Verify V30.0+ invariants remain intact
	_check(anim != null and is_equal_approx(anim.position.y, -20.0), "Invariant _anim.position.y == -20.0")
	_check(p.get("_base_scale").is_equal_approx(Vector2(0.76, 0.76)), "Invariant _base_scale == Vector2(0.76, 0.76)")
	_check(halo != null and halo.visible, "Invariant RarityHalo visible")
	var banner: Label = main_n.get("_hud_banner") as Label
	var badge: Control = main_n.get("_killstreak_badge") as Control
	_check(banner != null and badge != null and banner.offset_right < badge.offset_left, "Invariant HUD banner clears Killstreak badge")

	# Restore save state
	SaveManager.owned_weapons = orig_weapons
	SaveManager.equipped_weapon = orig_eq_w
	SaveManager.weapon_levels = orig_lv
	SaveManager.first_run_done = orig_first
	SaveManager.save_data()

	print("[V33 AUDIT] PASSED=%d FAILED=%d" % [_passed, _failed])
	main_n.queue_free()
	await get_tree().process_frame
	get_tree().quit(0 if _failed == 0 else 1)
