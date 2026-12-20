extends SceneTree

func _init() -> void:
	var errs: Array[String] = []

	# 1. Version & Save Version checks
	var main_src: String = FileAccess.get_file_as_string("res://scripts/main.gd")
	if not main_src.contains("Deadzone Protocol · v49.0"):
		errs.append("Missing v49.0 version label in main.gd")
	if main_src.contains("survivor_idle.png") and main_src.contains("func _resolve_radio_meta"):
		var idx: int = main_src.find("func _resolve_radio_meta")
		var seg: String = main_src.substr(idx, 900)
		if seg.contains("survivor_idle.png"):
			errs.append("_resolve_radio_meta still references multi-frame survivor_idle.png")

	var save_src: String = FileAccess.get_file_as_string("res://scripts/save_manager.gd")
	if not save_src.contains("const SAVE_VERSION: int = 9"):
		errs.append("SAVE_VERSION != 9")

	# 2. Wasteland textures exist
	for tex_p: String in [
		"res://assets/ui/wasteland/panel_wasteland.png",
		"res://assets/ui/wasteland/btn_rust_steel.png",
		"res://assets/ui/wasteland/btn_rust_sq.png",
		"res://assets/ui/wasteland/btn_rust_red.png",
		"res://assets/ui/wasteland/header_plaque_rust.png",
		"res://assets/ui/wasteland/gauge_bezel_rust.png",
		"res://assets/ui/wasteland/icon_ark_radio.png",
	]:
		if not ResourceLoader.exists(tex_p):
			errs.append("Missing texture: " + tex_p)

	# 3. HUD combat scripts smoke check
	var sb_src: String = FileAccess.get_file_as_string("res://scripts/status_badges.gd")
	if not sb_src.contains("TEX_GAUGE_BEZEL_RUST"):
		errs.append("status_badges.gd missing TEX_GAUGE_BEZEL_RUST")
	if sb_src.contains("#2ef292") or sb_src.contains("#29e3ff"):
		errs.append("status_badges.gd still contains neon mint/cyan hex")

	var ks_src: String = FileAccess.get_file_as_string("res://scripts/killstreak_hud_badge.gd")
	if ks_src.contains("UiThemeHelper.TEXT_ACCENT"):
		errs.append("killstreak_hud_badge.gd still uses TEXT_ACCENT border")

	if errs.size() > 0:
		for e: String in errs:
			printerr("FAIL: " + e)
		quit(1)
	else:
		print("PASS: V49.0 audit checks succeeded")
		quit(0)
