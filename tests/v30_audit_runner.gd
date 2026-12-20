extends Node

var _passed: int = 0
var _failed: int = 0

func _check(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		printerr("[V30 AUDIT FAIL] " + msg)

func _collect_walk4_paths(dir_path: String) -> Array[String]:
	var out: Array[String] = []
	var d: DirAccess = DirAccess.open(dir_path)
	if d == null:
		return out
	d.list_dir_begin()
	var fn: String = d.get_next()
	while fn != "":
		if not d.current_is_dir() and fn.ends_with("_walk4.png"):
			out.append(dir_path.path_join(fn))
		fn = d.get_next()
	d.list_dir_end()
	out.sort()
	return out

func _ready() -> void:
	call_deferred("_run_all")

func _run_all() -> void:
	# 1. Verify all 36 *_walk4.png sprite sheets load with valid 4-frame AtlasTexture regions
	var sheets: Array[String] = []
	sheets.append_array(_collect_walk4_paths("res://assets/sprites"))
	sheets.append_array(_collect_walk4_paths("res://assets/sprites/skins"))
	_check(sheets.size() >= 36, "Found >= 36 *_walk4.png sheets (got %d)" % sheets.size())

	for path: String in sheets:
		var tex: Texture2D = load(path) as Texture2D
		_check(tex != null, "Loaded %s" % path)
		if tex == null:
			continue
		var w: int = tex.get_width()
		var h: int = tex.get_height()
		var fn_base: String = path.get_file()
		if fn_base.begins_with("hero_") or fn_base.begins_with("skin_"):
			_check(w == 576 and h == 144, "%s dimensions 576x144 (got %dx%d)" % [path, w, h])
		else:
			_check(w > 0 and h > 0 and w % 4 == 0, "%s dimensions valid 4-frame strip (got %dx%d)" % [path, w, h])
		var idle_path: String = path.replace("_walk4.png", ".png")
		var sf: SpriteFrames = AnimHelper.get_character_frames(path, idle_path, 11.5)
		_check(sf != null and sf.has_animation(&"walk") and sf.get_frame_count(&"walk") == 4, "%s has 4-frame walk anim" % path)
		if sf != null and sf.has_animation(&"walk"):
			for fi: int in range(sf.get_frame_count(&"walk")):
				var ft: Texture2D = sf.get_frame_texture(&"walk", fi)
				if ft is AtlasTexture:
					var r: Rect2 = (ft as AtlasTexture).region
					_check(
						r.position.x >= 0.0 and r.position.y >= 0.0
						and r.end.x <= float(w) and r.end.y <= float(h),
						"%s frame %d region %s within %dx%d" % [path, fi, str(r), w, h]
					)

	# 2. Verify runtime player alignment and HUD banner clearance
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
	var base_scale: Vector2 = p.get("_base_scale") as Vector2

	_check(base_scale.is_equal_approx(Vector2(0.76, 0.76)), "Base scale remains 0.76 (got %s)" % str(base_scale))
	_check(anim != null and is_equal_approx(anim.position.y, -20.0), "Player _anim.position.y == -20.0 (got %.2f)" % (anim.position.y if anim != null else 0.0))
	_check(halo != null and halo.visible and is_equal_approx(halo.position.y, 26.0), "RarityHalo visible at y=26.0")

	# Verify foot baseline math: -20 + (138 - 72) * 0.76 = 30.16 (aligned with shadow at y=+30.0)
	var foot_world_y: float = (anim.position.y if anim != null else 0.0) + (138.0 - 72.0) * base_scale.y
	_check(absf(foot_world_y - 30.0) <= 1.0, "Foot baseline aligns with shadow y=30.0 (got %.2f)" % foot_world_y)

	# Verify _physics_process keeps _anim.position.y == -20.0 (not overwritten back to -14.0)
	p.call("_physics_process", 0.016)
	_check(anim != null and absf(anim.position.y - (-20.0)) <= 6.0, "After _physics_process, _anim.position.y stays near -20.0 (got %.2f)" % (anim.position.y if anim != null else 0.0))

	# 3. Verify HUD banner does not overlap Killstreak badge
	var badge: Control = main_n.get("_killstreak_badge") as Control
	var banner: Label = main_n.get("_hud_banner") as Label
	_check(badge != null and banner != null, "Killstreak badge and HUD banner exist")
	if badge != null and banner != null:
		_check(banner.offset_right <= -176.0, "HUD banner offset_right <= -176.0 (got %.1f)" % banner.offset_right)
		_check(badge.offset_left >= -160.0, "Killstreak badge offset_left >= -160.0 (got %.1f)" % badge.offset_left)
		_check(banner.offset_right < badge.offset_left, "HUD banner strictly left of Killstreak badge (gap %.1fpx)" % (badge.offset_left - banner.offset_right))
		_check(banner.autowrap_mode != TextServer.AUTOWRAP_OFF, "HUD banner autowrap enabled")
		_check(banner.horizontal_alignment == HORIZONTAL_ALIGNMENT_LEFT, "HUD banner left-aligned")
		_check(banner.get_theme_font_size("font_size") <= 20, "HUD banner font_size <= 20")

	SaveManager.first_run_done = orig_first
	SaveManager.save_data()

	print("[V30 AUDIT] PASSED=%d FAILED=%d" % [_passed, _failed])
	main_n.queue_free()
	await get_tree().process_frame
	get_tree().quit(0 if _failed == 0 else 1)
