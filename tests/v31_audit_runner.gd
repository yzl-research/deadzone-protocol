extends Node

var _passed: int = 0
var _failed: int = 0

func _check(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		printerr("[V31 AUDIT FAIL] " + msg)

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

	# 1. Verify all 15 new V31.0 skins exist with exact 576x144 walk4 and 144x144 idle
	var v31_skins: Array[String] = [
		"skin_bio_mech_blue", "skin_bio_mech_pink", "skin_bio_mech_gold",
		"skin_bio_demo_blue", "skin_bio_demo_pink", "skin_bio_demo_gold",
		"skin_bio_phantom_blue", "skin_bio_phantom_pink", "skin_bio_phantom_gold",
		"skin_bio_infected_blue", "skin_bio_infected_pink", "skin_bio_infected_gold",
		"skin_mech_bio_blue", "skin_mech_bio_pink", "skin_mech_bio_gold",
		"skin_mech_demo_blue", "skin_mech_demo_pink", "skin_mech_demo_gold",
	]
	for sid: String in v31_skins:
		var wp: String = "res://assets/sprites/skins/%s_walk4.png" % sid
		var ip: String = "res://assets/sprites/skins/%s.png" % sid
		var wt: Texture2D = load(wp) as Texture2D
		var it: Texture2D = load(ip) as Texture2D
		_check(wt != null and wt.get_width() == 576 and wt.get_height() == 144, "%s walk4 is 576x144" % sid)
		_check(it != null and it.get_width() == 144 and it.get_height() == 144, "%s idle is 144x144" % sid)

	# 2. Verify bio resolves ALL 18/18 weapons to integrated skin_bio_* sprites at runtime
	SaveManager.first_run_done = true
	var main_sc: PackedScene = load("res://scenes/main.tscn") as PackedScene
	var main_n: Node = main_sc.instantiate()
	get_tree().root.add_child(main_n)
	await get_tree().process_frame
	await get_tree().process_frame

	var p: Node = main_n.player
	var anim: AnimatedSprite2D = p.get("_anim") as AnimatedSprite2D
	var halo: Sprite2D = p.get("_rarity_halo") as Sprite2D

	var all_defs: Array[Dictionary] = ArmoryWeaponSystem.get_weapon_defs()
	_check(all_defs.size() == 18, "Armory has 18 weapons")

	var all_ids: Array[String] = []
	for wd: Dictionary in all_defs:
		all_ids.append(str(wd["id"]))
	SaveManager.owned_weapons = all_ids
	var lvs: Dictionary = {}
	for wid: String in all_ids:
		lvs[wid] = 1
	SaveManager.weapon_levels = lvs

	for wd: Dictionary in all_defs:
		var wid: String = str(wd["id"])
		var expected_sid: String = ""
		if wid.begins_with("wpn_bio_"):
			expected_sid = "skin_" + wid.trim_prefix("wpn_")
		elif wid.begins_with("wpn_gen_"):
			expected_sid = "skin_bio_universal_%s" % str(wd["rarity"])
		else:
			expected_sid = "skin_bio_" + wid.trim_prefix("wpn_")
		var expected_walk: String = "res://assets/sprites/skins/%s_walk4.png" % expected_sid

		var info: Dictionary = ArmoryWeaponSystem.get_skin_paths_for_class_and_weapon("bio", wid)
		_check(str(info.get("skin_id", "")) == expected_sid, "bio + %s resolves to %s (got %s)" % [wid, expected_sid, str(info.get("skin_id", ""))])

		SaveManager.equipped_weapon = wid
		var run_w: Dictionary = main_n._apply_run_weapon_for_class("bio")
		p.set_class_skin("bio")
		await get_tree().process_frame
		_check(str(run_w.get("id", "")) == wid, "bio keeps equipped %s (no fallback)" % wid)
		_check(_frame_atlas_path(anim, &"walk") == expected_walk, "bio + %s renders %s (got %s)" % [wid, expected_walk, _frame_atlas_path(anim, &"walk")])

	# 3. Verify mech + bio (3/3) and mech + demo (3/3) render skin_mech_*_walk4.png
	for grp: String in ["bio", "demo"]:
		for rar: String in ["blue", "pink", "gold"]:
			var wid: String = "wpn_%s_%s" % [grp, rar]
			var expected_walk: String = "res://assets/sprites/skins/skin_mech_%s_%s_walk4.png" % [grp, rar]
			SaveManager.equipped_weapon = wid
			var run_w: Dictionary = main_n._apply_run_weapon_for_class("mech")
			p.set_class_skin("mech")
			await get_tree().process_frame
			_check(str(run_w.get("id", "")) == wid, "mech keeps equipped %s" % wid)
			_check(_frame_atlas_path(anim, &"walk") == expected_walk, "mech + %s renders %s (got %s)" % [wid, expected_walk, _frame_atlas_path(anim, &"walk")])

	# 4. Verify non-destructive fallback still works for unbuilt combinations (demo + wpn_mech_blue)
	SaveManager.owned_weapons = ["wpn_mech_blue", "wpn_demo_pink"]
	SaveManager.weapon_levels = {"wpn_mech_blue": 1, "wpn_demo_pink": 1}
	SaveManager.equipped_weapon = "wpn_mech_blue"
	main_n._apply_run_weapon_for_class("demo")
	p.set_class_skin("demo")
	await get_tree().process_frame
	_check(SaveManager.equipped_weapon == "wpn_mech_blue", "Fallback preserves SaveManager.equipped_weapon")
	_check(_frame_atlas_path(anim, &"walk") == "res://assets/sprites/skins/skin_demo_pink_walk4.png", "Unbuilt demo + wpn_mech_blue adapts to skin_demo_pink_walk4.png")

	# 5. Verify V30.0 invariants remain intact
	_check(anim != null and is_equal_approx(anim.position.y, -20.0), "V30 invariant _anim.position.y == -20.0")
	_check(p.get("_base_scale").is_equal_approx(Vector2(0.76, 0.76)), "V30 invariant _base_scale == 0.76")
	_check(halo != null and halo.visible, "V30 invariant RarityHalo visible")
	var banner: Label = main_n.get("_hud_banner") as Label
	var badge: Control = main_n.get("_killstreak_badge") as Control
	_check(banner != null and badge != null and banner.offset_right < badge.offset_left, "V30 invariant HUD banner clears Killstreak badge")

	# Restore save state
	SaveManager.owned_weapons = orig_weapons
	SaveManager.equipped_weapon = orig_eq_w
	SaveManager.weapon_levels = orig_lv
	SaveManager.first_run_done = orig_first
	SaveManager.save_data()

	print("[V31 AUDIT] PASSED=%d FAILED=%d" % [_passed, _failed])
	main_n.queue_free()
	await get_tree().process_frame
	get_tree().quit(0 if _failed == 0 else 1)
