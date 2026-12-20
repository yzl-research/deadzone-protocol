extends SceneTree
## V51.1 Automated Playtest & Real-Engine Screenshot Bot
## Run under xvfb:
##   xvfb-run -a -s "-screen 0 720x1280x24" env LIBGL_ALWAYS_SOFTWARE=1 godot --path . --rendering-driver opengl3 -s tests/auto_playtest_bot.gd

const OUT_DIR: String = "res://qa_output"
var _shots: Array[String] = []
var _states: Dictionary = {}
var _fatal_errors: Array[String] = []
var _t_start_msec: int = 0

func _init() -> void:
	_t_start_msec = Time.get_ticks_msec()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	call_deferred("_run_sequence")

func _wait_frames(n: int) -> void:
	for _i: int in range(n):
		await process_frame

func _capture(filename: String, state_key: String) -> void:
	await _wait_frames(6)
	var vp: Viewport = root
	if vp == null:
		_fatal_errors.append("NULL_VIEWPORT: " + filename)
		return
	var tex: Texture2D = vp.get_texture()
	if tex == null:
		_states[state_key] = "NO_TEXTURE"
		return
	var img: Image = tex.get_image()
	if img == null:
		_states[state_key] = "NULL_IMAGE"
		return
	var full_path: String = OUT_DIR + "/" + filename
	var err: int = img.save_png(ProjectSettings.globalize_path(full_path))
	if err == OK:
		_shots.append(filename)
		_states[state_key] = "OK (%dx%d)" % [img.get_width(), img.get_height()]
	else:
		_states[state_key] = "SAVE_ERR_%d" % err

func _run_sequence() -> void:
	var packed: PackedScene = load("res://scenes/main.tscn") as PackedScene
	if packed == null:
		_fatal_errors.append("CANNOT_LOAD_MAIN_SCENE")
		_write_metrics(0)
		quit(1)
		return

	var main_node: Node = packed.instantiate()
	if main_node == null:
		_fatal_errors.append("CANNOT_INSTANTIATE_MAIN")
		_write_metrics(0)
		quit(1)
		return

	root.add_child(main_node)
	current_scene = main_node
	await _wait_frames(18)

	# 1. Main menu
	await _capture("01_main_menu.png", "main_menu")

	# 2. Class contract modal
	if main_node.has_method("_on_start_run_pressed"):
		main_node.call("_on_start_run_pressed")
		await _wait_frames(12)
	if main_node.has_method("_open_class_trial_modal"):
		main_node.call("_open_class_trial_modal")
	await _capture("02_class_contract.png", "class_contract")

	# 3. Combat HUD early
	if main_node.has_method("_on_select_class_trial"):
		main_node.call("_on_select_class_trial", "bio")
	await _wait_frames(40)
	if main_node.has_method("_refresh_hud"):
		main_node.call("_refresh_hud")
	await _capture("03_combat_hud_early.png", "combat_hud_early")

	# 4. Combat high killstreak + soft-spark explosion
	var ks: Node = main_node.get("killstreak") as Node
	var pl: Node2D = main_node.get("player") as Node2D
	var vfx_n: Node = main_node.get("vfx") as Node
	if ks != null and ks.has_method("register_kill"):
		var origin: Vector2 = pl.global_position if pl != null else Vector2(360.0, 640.0)
		for _k: int in range(84):
			ks.call("register_kill", origin)
	if vfx_n != null and vfx_n.has_method("spawn_explosion"):
		var ep: Vector2 = (pl.global_position + Vector2(90.0, -50.0)) if pl != null else Vector2(450.0, 590.0)
		vfx_n.call("spawn_explosion", ep, 96.0)
		vfx_n.call("spawn_sparks", ep, Color("#e8a238"), 18)
	if main_node.has_method("_refresh_hud"):
		main_node.call("_refresh_hud")
	await _wait_frames(10)
	await _capture("04_combat_high_killstreak.png", "combat_high_killstreak")

	# 5. Pause modal
	if main_node.has_method("_open_pause_modal"):
		main_node.call("_open_pause_modal")
	await _capture("05_pause_modal.png", "pause_modal")
	if main_node.has_method("_close_pause_modal"):
		main_node.call("_close_pause_modal")
	await _wait_frames(4)

	# 6. Dev modal
	if main_node.has_method("_open_dev_modal"):
		main_node.call("_open_dev_modal")
	await _capture("06_dev_modal.png", "dev_modal")
	if main_node.has_method("_close_dev_modal"):
		main_node.call("_close_dev_modal", true)
	await _wait_frames(4)

	# 7. Codex blueprint modal
	if main_node.has_method("_open_codex_modal"):
		main_node.call("_open_codex_modal")
	await _capture("07_codex_blueprint.png", "codex_blueprint")
	if main_node.has_method("_close_codex_modal"):
		main_node.call("_close_codex_modal")
	await _wait_frames(4)

	# 8. Upgrade 3-pick modal
	if main_node.has_method("_open_upgrade_modal"):
		main_node.call("_open_upgrade_modal", "Lv.2 战术强化", false)
	await _capture("08_upgrade_modal.png", "upgrade_modal")
	var up_ov: CanvasItem = main_node.get("_upgrade_overlay") as CanvasItem
	if up_ov != null:
		up_ov.visible = false
	if main_node.has_method("_set_paused"):
		main_node.call("_set_paused", false)
	await _wait_frames(4)

	# 9. Boss HUD
	var sp: Node = main_node.get("spawner") as Node
	if sp != null and sp.has_method("spawn_final_boss_now"):
		sp.call("spawn_final_boss_now")
	await _wait_frames(18)
	if main_node.has_method("_refresh_hud"):
		main_node.call("_refresh_hud")
	await _capture("09_boss_hud.png", "boss_hud")

	var node_count: int = get_node_count()
	_write_metrics(node_count)
	print("AUTO_PLAYTEST_BOT_DONE shots=%d errors=%d" % [_shots.size(), _fatal_errors.size()])
	quit(0 if _fatal_errors.is_empty() else 1)

func _write_metrics(node_count: int) -> void:
	var elapsed_s: float = maxf(0.01, float(Time.get_ticks_msec() - _t_start_msec) / 1000.0)
	var metrics: Dictionary = {
		"version": "v51.1",
		"save_version": SaveManager.SAVE_VERSION,
		"shots_captured": _shots.size(),
		"shots": _shots,
		"states": _states,
		"node_count": node_count,
		"elapsed_sec": snappedf(elapsed_s, 0.01),
		"fps_estimate": snappedf(Engine.get_frames_per_second(), 0.1),
		"fatal_errors": _fatal_errors,
	}
	var out_path: String = ProjectSettings.globalize_path(OUT_DIR + "/qa_metrics.json")
	var f: FileAccess = FileAccess.open(out_path, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(metrics, "  "))
		f.close()
