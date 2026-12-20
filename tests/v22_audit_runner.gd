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
	print("=== V22.0 RECESSED AVATAR SLOT, RIM OUTLINE & COMIC ICONS AUDIT ===")

	# 1. Verify all 16 comic wasteland icons exist at 128x128 with transparent corners
	var icons: Array[String] = [
		"arc", "saw", "missile", "rifle", "molotov", "frost", "blade", "bone_spike",
		"capacitor", "drum", "bearing", "bloodcore", "napalm", "cryo", "crit_optic", "aegis_shield"
	]
	var bad_icons: int = 0
	var bad_alpha: int = 0
	for ic_name: String in icons:
		var path: String = "res://assets/ui/icons/icon_%s.png" % ic_name
		var tex: Texture2D = load(path) as Texture2D
		if tex == null or tex.get_width() != 128 or tex.get_height() != 128:
			bad_icons += 1
			continue
		var im: Image = tex.get_image()
		if im != null and (im.get_pixel(0, 0).a >= 0.05 or im.get_pixel(127, 0).a >= 0.05):
			bad_alpha += 1
	_assert(bad_icons == 0, "All 16 new comic wasteland icons load cleanly at 128x128")
	_assert(bad_alpha == 0, "All 16 new comic wasteland icons have transparent corners (alpha < 0.05)")

	# 2. Verify rim_outline.gdshader compiles and UiThemeHelper text colors brightened
	var rim_mat: ShaderMaterial = UiThemeHelper.make_rim_outline_material(Color("#38bdf8"), 1.6, 0.12)
	_assert(rim_mat != null and rim_mat.shader != null, "rim_outline.gdshader compiles and loads cleanly")
	_assert(UiThemeHelper.UI_TEXT_STEEL.is_equal_approx(Color("#DCE4EE")), "UI_TEXT_STEEL brightened to #DCE4EE")
	_assert(UiThemeHelper.UI_TEXT_STEEL_DIM.is_equal_approx(Color("#B0BCC9")), "UI_TEXT_STEEL_DIM brightened to #B0BCC9")

	var root_scene: PackedScene = load("res://scenes/main.tscn") as PackedScene
	var main_node: Node = root_scene.instantiate()
	get_tree().root.add_child(main_node)
	await _wait_tick()
	await _wait_tick()

	# 3. Verify tactical card has recessed avatar slot, no floating side bar, generous padding
	var card: Button = main_node._build_tactical_card(
		"res://assets/ui/icon_class_phantom.png",
		"幽灵枪手",
		"生命92 · 移速295 · 攻击118%\n4分钟后 · 本命卡累计9级 · 终极:千刃处决",
		"锁定试炼", Color("#c56cf0"), 0, 0, func() -> void: pass
	) as Button
	_assert(card.get_theme_stylebox("normal") is StyleBoxTexture, "Tactical card uses dark steel StyleBoxTexture")
	_assert(card.custom_minimum_size.y >= 128.0, "Tactical card minimum height >= 128px prevents text clipping")
	var margin_nodes: Array[Node] = card.find_children("*", "MarginContainer", true, false)
	var pad_ok: bool = not margin_nodes.is_empty() and (margin_nodes[0] as MarginContainer).get_theme_constant("margin_bottom") >= 22
	_assert(pad_ok, "Tactical card has generous bottom padding (>= 22px)")
	var has_floating_bar: bool = false
	for cr: Node in card.find_children("*", "ColorRect", true, false):
		if (cr as ColorRect).custom_minimum_size.x == 5.0:
			has_floating_bar = true
	_assert(not has_floating_bar, "No floating 5px vertical rarity bar poking over rivets")
	var tex_rects: Array[Node] = card.find_children("*", "TextureRect", true, false)
	_assert(not tex_rects.is_empty() and (tex_rects[0] as TextureRect).material is ShaderMaterial, "Dark class portrait avatar receives rim_outline ShaderMaterial")
	card.queue_free()

	# 4. Verify class trial mystery card uses dark steel StyleBoxTexture in disabled state
	main_node._open_class_trial_modal()
	await _wait_tick()
	var up_box: VBoxContainer = main_node._upgrade_box as VBoxContainer
	var mystery_steel: bool = false
	if up_box != null and up_box.get_child_count() > 0:
		var last_c: Node = up_box.get_child(up_box.get_child_count() - 1)
		if last_c is Button:
			mystery_steel = (last_c as Button).get_theme_stylebox("disabled") is StyleBoxTexture
	_assert(mystery_steel, "Mystery dossier card (???) uses dark steel StyleBoxTexture when disabled")
	main_node._upgrade_overlay.visible = false
	await _wait_tick()

	print("=== V22.0 AUDIT SUMMARY: PASSED=%d FAILED=%d ===" % [_passed, _failed])
	_completed = true
	get_tree().quit(0 if _failed == 0 else 1)
