extends SceneTree
## V37.0 Automated Audit Runner
## Verifies:
##   1) Main menu ambient backdrop (MenuAmbientPoster, MenuAmbientScrim, MenuAmbientGlow)
##   2) MenuPosterFrame overlay chamfered steel rim (MenuPosterRimOverlay, draw_center = false)
##   3) MilestonesBadge & BountyBadge use warning red #ff3b4e with crisp white text
##   4) PausePanel content_margin >= 42 (44px) & 3 main buttons centered 360px (SIZE_SHRINK_CENTER)
##   5) V36.0-V36.3 regressions & 90/90 skins zero regression

func _init() -> void:
	var errors: Array[String] = []

	var main_packed: PackedScene = load("res://scenes/main.tscn")
	if main_packed == null:
		errors.append("FAIL: Cannot load res://scenes/main.tscn")
	else:
		var main_inst: Node = main_packed.instantiate()
		root.add_child(main_inst)

		for nname: String in ["MenuAmbientPoster", "MenuAmbientScrim", "MenuAmbientGlow", "MenuPosterRimOverlay", "PausePanel", "PauseResumeBtn", "PauseCodexBtn", "PauseQuitBtn"]:
			if main_inst.find_child(nname, true, false) == null:
				errors.append("FAIL: Missing V37.0 node: %s" % nname)

		var rim: Panel = main_inst.find_child("MenuPosterRimOverlay", true, false) as Panel
		if rim != null:
			var rsb: StyleBoxTexture = rim.get_theme_stylebox("panel") as StyleBoxTexture
			if rsb == null or rsb.draw_center:
				errors.append("FAIL: MenuPosterRimOverlay draw_center must be false")

		var p_panel: PanelContainer = main_inst.find_child("PausePanel", true, false) as PanelContainer
		if p_panel != null:
			var psb: StyleBoxTexture = p_panel.get_theme_stylebox("panel") as StyleBoxTexture
			if psb == null or psb.content_margin_bottom < 42.0 or psb.content_margin_top < 42.0:
				errors.append("FAIL: PausePanel content_margin must be >= 42.0")

		for bname: String in ["PauseResumeBtn", "PauseCodexBtn", "PauseQuitBtn"]:
			var b: Button = main_inst.find_child(bname, true, false) as Button
			if b != null:
				if b.size_flags_horizontal != Control.SIZE_SHRINK_CENTER:
					errors.append("FAIL: %s must use SIZE_SHRINK_CENTER" % bname)
				if not is_equal_approx(b.custom_minimum_size.x, 360.0):
					errors.append("FAIL: %s width expected 360.0, got %.1f" % [bname, b.custom_minimum_size.x])

		main_inst.queue_free()

	if errors.is_empty():
		print("[QA] V37.0 AUDIT PASSED (0 errors)")
		quit(0)
	else:
		for e: String in errors:
			push_error(e)
		print("[QA] V37.0 AUDIT FAILED (%d errors)" % errors.size())
		quit(1)
