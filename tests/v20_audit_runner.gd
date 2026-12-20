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

func _has_emoji(txt: String) -> bool:
	for bad: String in ["⏸", "🎵", "🔊", "🔇", "📳", "🕹", "▶", "📖", "🚪", "⚠", "🛰", "📡"]:
		if bad in txt:
			return true
	return false

func _run_all() -> void:
	print("=== V20.0 UNIFIED DARK STEEL UI & TITANIUM SILVER FONT AUDIT ===")

	# 1. Verify UiThemeHelper constants & metallic_text.gdshader uniforms
	_assert(UiThemeHelper.UI_TEXT_STEEL.is_equal_approx(Color("#DCE4EE")), "UI_TEXT_STEEL constant is #DCE4EE")
	_assert(UiThemeHelper.UI_TEXT_STEEL_DIM.is_equal_approx(Color("#B0BCC9")), "UI_TEXT_STEEL_DIM constant is #B0BCC9")
	var sh_mat: ShaderMaterial = UiThemeHelper.make_metallic_text_material(false)
	_assert(sh_mat != null and sh_mat.shader != null, "metallic_text.gdshader compiles and loads into ShaderMaterial")
	_assert(sh_mat.get_shader_parameter("bevel_shadow") != null and sh_mat.get_shader_parameter("brush_strength") != null, "metallic_text.gdshader exposes bevel_shadow & brush_strength uniforms")

	var root_scene: PackedScene = load("res://scenes/main.tscn") as PackedScene
	var main_node: Node = root_scene.instantiate()
	get_tree().root.add_child(main_node)
	await _wait_tick()
	await _wait_tick()

	# 2. Main menu color convergence & StyleBoxTexture verification
	var diff_btn: Button = main_node._mode_diff_pill_btn as Button
	var biome_btn: Button = main_node._mode_biome_pill_btn as Button
	_assert(diff_btn != null and diff_btn.get_theme_stylebox("normal") is StyleBoxTexture, "Difficulty pill uses StyleBoxTexture")
	_assert(diff_btn != null and diff_btn.get_theme_color("font_color").is_equal_approx(UiThemeHelper.UI_TEXT_STEEL), "Difficulty pill font color converged to UI_TEXT_STEEL")
	_assert(biome_btn != null and biome_btn.get_theme_stylebox("normal") is StyleBoxTexture, "Biome pill uses StyleBoxTexture")
	_assert(biome_btn != null and biome_btn.get_theme_color("font_color").is_equal_approx(UiThemeHelper.UI_TEXT_STEEL), "Biome pill font color converged to UI_TEXT_STEEL")

	var codex_mbtn: Button = main_node._menu_codex_btn as Button
	var settings_mbtn: Button = main_node._menu_privacy_btn as Button
	var ms_mbtn: Button = main_node._menu_milestones_btn as Button
	var bounty_mbtn: Button = main_node._menu_bounty_btn as Button
	var all_steel_col: bool = true
	for b: Button in [codex_mbtn, settings_mbtn, ms_mbtn, bounty_mbtn]:
		if b == null or not (b.get_theme_stylebox("normal") is StyleBoxTexture) or not b.get_theme_color("font_color").is_equal_approx(UiThemeHelper.UI_TEXT_STEEL):
			all_steel_col = false
	_assert(all_steel_col, "Main menu top/bottom icon buttons use StyleBoxTexture & UI_TEXT_STEEL font")

	# 3. HUD dark steel unification & emoji cleanup
	var trial_p: PanelContainer = main_node._trial_panel as PanelContainer
	var hud_codex: Button = main_node._hud_codex_btn as Button
	var hud_pause: Button = main_node._hud_pause_btn as Button
	var callin_b: Button = main_node._callin_btn as Button
	_assert(trial_p != null and trial_p.get_theme_stylebox("panel") is StyleBoxTexture, "HUD trial panel uses dark steel StyleBoxTexture")
	_assert(hud_codex != null and hud_codex.get_theme_stylebox("normal") is StyleBoxTexture and not _has_emoji(hud_codex.text), "HUD codex button uses StyleBoxTexture without emoji")
	_assert(hud_pause != null and hud_pause.get_theme_stylebox("normal") is StyleBoxTexture and not _has_emoji(hud_pause.text), "HUD pause button uses StyleBoxTexture without emoji")
	_assert(callin_b != null and callin_b.get_theme_stylebox("normal") is StyleBoxTexture and not _has_emoji(callin_b.text), "HUD callin button uses StyleBoxTexture without emoji")

	# 4. Pause modal dark steel unification & emoji cleanup
	var pause_p: PanelContainer = main_node._pause_panel as PanelContainer
	_assert(pause_p != null and pause_p.get_theme_stylebox("panel") is StyleBoxTexture, "Pause modal panel uses dark steel StyleBoxTexture")
	var bad_pause_btns: int = 0
	var bad_pause_emojis: int = 0
	if pause_p != null:
		var stack: Array[Node] = [pause_p]
		while not stack.is_empty():
			var cur: Node = stack.pop_back()
			if cur is Button:
				var cb: Button = cur as Button
				if not (cb.get_theme_stylebox("normal") is StyleBoxTexture):
					bad_pause_btns += 1
				if _has_emoji(cb.text):
					bad_pause_emojis += 1
			elif cur is Label:
				var cl: Label = cur as Label
				if _has_emoji(cl.text):
					bad_pause_emojis += 1
			for ch: Node in cur.get_children():
				stack.append(ch)
	_assert(bad_pause_btns == 0, "All buttons inside Tactical Pause modal use StyleBoxTexture")
	_assert(bad_pause_emojis == 0, "Zero emojis remain in Tactical Pause modal labels/buttons")

	# 5. Open Pause modal in-game briefly to verify zero runtime error / overflow
	SaveManager.clear_mid_run()
	SaveManager.first_run_done = true
	main_node._on_start_run_pressed()
	if main_node._upgrade_overlay.visible:
		main_node._upgrade_overlay.visible = false
	main_node._open_pause_modal()
	await _wait_tick()
	var vp_w: float = get_viewport().get_visible_rect().size.x
	var fits_vp: bool = pause_p != null and pause_p.size.x <= vp_w + 4.0
	_assert(fits_vp, "Pause panel fits within viewport width (%.0f <= %.0f)" % [pause_p.size.x if pause_p != null else 0.0, vp_w])
	main_node._close_pause_modal()
	main_node._finish_run(false)
	await _wait_tick()

	print("=== V20.0 AUDIT SUMMARY: PASSED=%d FAILED=%d ===" % [_passed, _failed])
	_completed = true
	get_tree().quit(0 if _failed == 0 else 1)
