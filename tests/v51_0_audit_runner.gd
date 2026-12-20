extends SceneTree
## V51.0 Narrow 9-Slice HUD / Glass Dials / Soft Particles / Zero-Emoji Audit Runner
## Run locally: godot4 --headless -s tests/v51_0_audit_runner.gd

func _init() -> void:
	var fails: Array[String] = []
	if SaveManager.SAVE_VERSION != 9:
		fails.append("SAVE_VERSION mismatch: %d" % SaveManager.SAVE_VERSION)

	var req_assets: Array[Dictionary] = [
		{"path": "res://assets/ui/wasteland/panel_hud_narrow.png", "w": 128, "h": 128},
		{"path": "res://assets/ui/wasteland/btn_hud_narrow.png", "w": 128, "h": 64},
		{"path": "res://assets/ui/wasteland/btn_hud_sq_narrow.png", "w": 64, "h": 64},
		{"path": "res://assets/ui/wasteland/dial_glass_overlay.png", "w": 128, "h": 128},
		{"path": "res://assets/ui/wasteland/dial_glyph_heart.png", "w": 64, "h": 64},
		{"path": "res://assets/ui/wasteland/dial_glyph_bio.png", "w": 64, "h": 64},
		{"path": "res://assets/vfx/vfx_spark_soft.png", "w": 64, "h": 64},
	]
	for a: Dictionary in req_assets:
		var p: String = str(a["path"])
		if not ResourceLoader.exists(p):
			fails.append("MISSING: " + p)
			continue
		var tex: Texture2D = load(p) as Texture2D
		if tex != null:
			var img: Image = tex.get_image()
			if img != null and (img.get_width() != int(a["w"]) or img.get_height() != int(a["h"])):
				fails.append("BAD_SIZE: " + p)

	var nsb: StyleBoxTexture = UiThemeHelper.make_hud_narrow_panel_style(0.0, 0.0)
	if nsb.texture_margin_left > 14.0 or nsb.texture_margin_top > 14.0:
		fails.append("NARROW_MARGIN_TOO_WIDE")

	var vx_src: String = FileAccess.get_file_as_string("res://scripts/vfx_manager.gd")
	if vx_src.contains("draw_rect("):
		fails.append("VFX_DRAW_RECT_FOUND")

	if fails.is_empty():
		print("V51_0_AUDIT_PASS")
		quit(0)
	else:
		for f: String in fails:
			push_error(f)
		quit(1)
