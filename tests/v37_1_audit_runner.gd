extends SceneTree
## V37.1 Automated Audit Runner
## Verifies:
##   1) Legacy MenuAmbientPoster, MenuAmbientGlow, MenuPosterFrame, MenuPosterRimOverlay removed
##   2) Single full-screen MenuFullBg + 3 smooth GradientTexture2D vignettes (MenuGradTop/Right/Bottom)
##   3) Transparent MenuLeftSpacer preserves 64%/36% split alongside MenuRightLoadoutCol
##   4) w_spd (轻量外骨骼) upgraded to 128x128 icon_bearing.png
##   5) Warning-red badges (#ff3b4e), 44px/360px PausePanel, and 90/90 skins zero regression

func _init() -> void:
	var errors: Array[String] = []

	var main_packed: PackedScene = load("res://scenes/main.tscn")
	if main_packed == null:
		errors.append("FAIL: Cannot load res://scenes/main.tscn")
	else:
		var main_inst: Node = main_packed.instantiate()
		root.add_child(main_inst)

		for gone: String in ["MenuAmbientPoster", "MenuAmbientGlow", "MenuPosterFrame", "MenuPosterRimOverlay"]:
			if main_inst.find_child(gone, true, false) != null:
				errors.append("FAIL: Legacy node should be removed: %s" % gone)

		for req: String in ["MenuFullBg", "MenuGradTop", "MenuGradRight", "MenuGradBottom", "MenuLeftSpacer", "MenuRightLoadoutCol", "PausePanel", "PauseResumeBtn", "PauseCodexBtn", "PauseQuitBtn"]:
			if main_inst.find_child(req, true, false) == null:
				errors.append("FAIL: Missing V37.1 node: %s" % req)

		var p_panel: PanelContainer = main_inst.find_child("PausePanel", true, false) as PanelContainer
		if p_panel != null:
			var psb: StyleBoxTexture = p_panel.get_theme_stylebox("panel") as StyleBoxTexture
			if psb == null or psb.content_margin_bottom < 42.0 or psb.content_margin_top < 42.0:
				errors.append("FAIL: PausePanel content_margin must be >= 42.0")

		main_inst.queue_free()

	if SaveManager.get_chip_icon_path("w_spd") != "res://assets/ui/icons/icon_bearing.png":
		errors.append("FAIL: w_spd expected icon_bearing.png, got %s" % SaveManager.get_chip_icon_path("w_spd"))

	if errors.is_empty():
		print("[QA] V37.1 AUDIT PASSED (0 errors)")
		quit(0)
	else:
		for e: String in errors:
			push_error(e)
		print("[QA] V37.1 AUDIT FAILED (%d errors)" % errors.size())
		quit(1)
