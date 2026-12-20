extends Node

var _passed: int = 0
var _failed: int = 0

func _check(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		printerr("[V29 AUDIT FAIL] " + msg)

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
	var orig_weapons: Array = SaveManager.owned_weapons.duplicate()
	var orig_eq_w: String = SaveManager.equipped_weapon
	var orig_lv: Dictionary = SaveManager.weapon_levels.duplicate(true)
	var orig_first: bool = SaveManager.first_run_done

	# 1. Verify all 15/15 universal weapon x class combinations
	var classes_list: Array[String] = ["bio", "mech", "demo", "infected", "phantom"]
	var gen_list: Array[Array] = [
		["wpn_gen_blue", "blue"],
		["wpn_gen_pink", "pink"],
		["wpn_gen_gold", "gold"],
	]
	for cid: String in classes_list:
		for g: Array in gen_list:
			var wid: String = str(g[0])
			var rar: String = str(g[1])
			var expected_sid: String = ("skin_universal_%s" % rar) if cid == "phantom" else ("skin_%s_universal_%s" % [cid, rar])
			var info: Dictionary = ArmoryWeaponSystem.get_skin_paths_for_class_and_weapon(cid, wid)
			_check(not info.is_empty(), "15-matrix resolved %s + %s" % [cid, wid])
			if not info.is_empty():
				_check(str(info["skin_id"]) == expected_sid, "%s + %s -> %s (got %s)" % [cid, wid, expected_sid, str(info["skin_id"])])
				var wt: Texture2D = load(str(info["walk"])) as Texture2D
				var it: Texture2D = load(str(info["idle"])) as Texture2D
				_check(wt != null and wt.get_width() == 576 and wt.get_height() == 144, "%s walk4 is 576x144" % expected_sid)
				_check(it != null and it.get_width() == 144 and it.get_height() == 144, "%s idle is 144x144" % expected_sid)

	# 2. Verify all 18 weapon defs still valid
	_check(ArmoryWeaponSystem.get_weapon_defs().size() == 18, "Armory has 18 weapon defs")

	# 3. Runtime auto-adaptation (non-destructive)
	SaveManager.first_run_done = true
	var main_sc: PackedScene = load("res://scenes/main.tscn") as PackedScene
	var main_n: Node = main_sc.instantiate()
	get_tree().root.add_child(main_n)
	await get_tree().process_frame
	await get_tree().process_frame

	var p: Node = main_n.player
	var anim: AnimatedSprite2D = p.get("_anim") as AnimatedSprite2D
	var halo: Sprite2D = p.get("_rarity_halo") as Sprite2D

	# Case A: demo owns wpn_mech_blue (equipped) + wpn_demo_pink -> auto-adapts to wpn_demo_pink
	SaveManager.owned_weapons = ["wpn_mech_blue", "wpn_demo_pink"]
	SaveManager.weapon_levels = {"wpn_mech_blue": 1, "wpn_demo_pink": 2}
	SaveManager.equipped_weapon = "wpn_mech_blue"
	main_n._apply_run_weapon_for_class("demo")
	p.set_class_skin("demo")
	await get_tree().process_frame
	_check(SaveManager.equipped_weapon == "wpn_mech_blue", "Auto-adapt preserves SaveManager.equipped_weapon (Case A)")
	_check(_frame_atlas_path(anim, &"walk") == "res://assets/sprites/skins/skin_demo_pink_walk4.png", "Case A adapts to skin_demo_pink_walk4.png (got %s)" % _frame_atlas_path(anim, &"walk"))

	# Case B: demo owns wpn_mech_blue (equipped) + wpn_gen_gold -> auto-adapts to skin_demo_universal_gold
	SaveManager.owned_weapons = ["wpn_mech_blue", "wpn_gen_gold"]
	SaveManager.weapon_levels = {"wpn_mech_blue": 1, "wpn_gen_gold": 1}
	SaveManager.equipped_weapon = "wpn_mech_blue"
	main_n._apply_run_weapon_for_class("demo")
	p.set_class_skin("demo")
	await get_tree().process_frame
	_check(SaveManager.equipped_weapon == "wpn_mech_blue", "Auto-adapt preserves SaveManager.equipped_weapon (Case B)")
	_check(_frame_atlas_path(anim, &"walk") == "res://assets/sprites/skins/skin_demo_universal_gold_walk4.png", "Case B adapts to skin_demo_universal_gold_walk4.png (got %s)" % _frame_atlas_path(anim, &"walk"))

	# Case C: demo owns ONLY wpn_mech_blue (equipped) -> falls back to hero_demo_walk4.png
	SaveManager.owned_weapons = ["wpn_mech_blue"]
	SaveManager.weapon_levels = {"wpn_mech_blue": 1}
	SaveManager.equipped_weapon = "wpn_mech_blue"
	main_n._apply_run_weapon_for_class("demo")
	p.set_class_skin("demo")
	await get_tree().process_frame
	_check(SaveManager.equipped_weapon == "wpn_mech_blue", "Auto-adapt preserves SaveManager.equipped_weapon (Case C)")
	_check(_frame_atlas_path(anim, &"walk") == "res://assets/sprites/hero_demo_walk4.png", "Case C falls back to hero_demo_walk4.png (got %s)" % _frame_atlas_path(anim, &"walk"))

	# 4. Warehouse ownership tags when focus class is "bio"
	SaveManager.owned_weapons = ["wpn_bio_blue", "wpn_gen_blue", "wpn_mech_blue"]
	SaveManager.weapon_levels = {"wpn_bio_blue": 1, "wpn_gen_blue": 1, "wpn_mech_blue": 1}
	SaveManager.equipped_weapon = ""
	main_n.classes.active_class = "bio"
	main_n._open_warehouse_modal("weapons")
	await get_tree().process_frame
	var wh_text: String = ""
	for lbl: Node in main_n._warehouse_box.find_children("*", "Label", true, false):
		wh_text += (lbl as Label).text + "\n"
	_check(wh_text.find("[本职业]") != -1, "Warehouse shows [本职业] tag")
	_check(wh_text.find("[通用]") != -1, "Warehouse shows [通用] tag")
	_check(wh_text.find("[仅限机械师]") != -1, "Warehouse shows [仅限机械师] tag")
	_check(halo != null and halo.visible, "RarityHalo remains visible")
	_check(p.get("_base_scale").is_equal_approx(Vector2(0.76, 0.76)), "Base scale remains 0.76")

	# Restore original save state
	SaveManager.owned_weapons = orig_weapons
	SaveManager.equipped_weapon = orig_eq_w
	SaveManager.weapon_levels = orig_lv
	SaveManager.first_run_done = orig_first
	SaveManager.save_data()

	print("[V29 AUDIT] PASSED=%d FAILED=%d" % [_passed, _failed])
	main_n.queue_free()
	await get_tree().process_frame
	get_tree().quit(0 if _failed == 0 else 1)
