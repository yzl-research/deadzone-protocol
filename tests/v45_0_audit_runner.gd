extends SceneTree

func _init() -> void:
	var errors: Array[String] = []

	# 1. StageBiomeSystem bounds & spawn modes
	var sbs: String = FileAccess.get_file_as_string("res://scripts/stage_biome_system.gd")
	for req: String in ["bound_half_w", "bound_half_h", "bound_radius", "spawn_mode", "clamp_to_bounds", "pick_spawn_position", "bridge_chasm", "street_corridor", "arena_rect", "wall_south", "arena_circle"]:
		if not sbs.contains(req):
			errors.append("stage_biome_system.gd missing: " + req)

	# 2. survivor_player.gd boundary clamp
	var sp: String = FileAccess.get_file_as_string("res://scripts/survivor_player.gd")
	if not sp.contains("StageBiomeSystem.clamp_to_bounds(active_biome_id"):
		errors.append("survivor_player.gd missing clamp_to_bounds")
	if not sp.contains("if SaveManager.dev_god_mode:"):
		errors.append("survivor_player.gd regression: dev_god_mode missing")

	# 3. zombie_spawner.gd biome spawn directions + V44.1 was_primary_boss regression
	var zs: String = FileAccess.get_file_as_string("res://scripts/zombie_spawner.gd")
	if not zs.contains("StageBiomeSystem.pick_spawn_position"):
		errors.append("zombie_spawner.gd missing pick_spawn_position")
	if not zs.contains("was_primary_boss"):
		errors.append("zombie_spawner.gd regression: was_primary_boss missing")

	# 4. tactical_event_system.gd 4 distinct mechanics + chapter filter + clamp
	var te: String = FileAccess.get_file_as_string("res://scripts/tactical_event_system.gd")
	for req_te: String in ["get_chapter_events", "set_biome", "notify_kill_in_zone", "StageBiomeSystem.clamp_to_bounds", "black_box", "signal_tower", "fuel_tanker", "pressure_valve"]:
		if not te.contains(req_te):
			errors.append("tactical_event_system.gd missing: " + req_te)

	# 5. main.gd 3-tab Blueprint modal, zero emojis in codex, visible edges, v45.0 version
	var mg: String = FileAccess.get_file_as_string("res://scripts/main.gd")
	for req_mg: String in [
		'Deadzone Protocol · v45.0',
		'_codex_tab_id',
		'_rebuild_codex_modal_content',
		'CodexTab_',
		'合成配方',
		'终极与羁绊',
		'档案与结局',
		'tactical_events.set_biome(_active_biome_id)',
		'tactical_events.notify_kill_in_zone(pos)',
		'e_mode == "street_corridor"',
		'e_mode == "arena_rect"',
		'e_mode == "arena_circle"',
		'_refresh_talent_menu()',
		'panel_steel.png", 46.0, 42.0, 42.0, 44.0',
	]:
		if not mg.contains(req_mg):
			errors.append("main.gd missing: " + req_mg)
	if mg.contains("_refresh_menu_coins"):
		errors.append("main.gd regression: _refresh_menu_coins should not exist")
	var sp_block: String = "\tif spawner != null:\n\t\tspawner.active_biome_id = _active_biome_id\n\t\tspawner.biome_hp_mult = float(b.get(\"enemy_hp_mult\", 1.0))\n\t\tspawner.biome_spd_mult = float(b.get(\"enemy_spd_mult\", 1.0))"
	if not mg.contains(sp_block):
		errors.append("main.gd: spawner.biome_hp_mult/spd_mult must be inside if spawner != null:")
	var te_bad_block: String = "\tif tactical_events != null:\n\t\ttactical_events.set_biome(_active_biome_id)\n\t\tspawner.biome_hp_mult"
	if mg.contains(te_bad_block):
		errors.append("main.gd: spawner.biome_hp_mult must NOT be inside if tactical_events != null:")
	for bad_emoji: String in ["📖 构筑合成蓝图", "📄 %s", "🔒 %s（未解锁"]:
		if mg.contains(bad_emoji):
			errors.append("main.gd codex still contains emoji: " + bad_emoji)

	# 6. Font floor checks
	var bh: String = FileAccess.get_file_as_string("res://scripts/boss_hud_widget.gd")
	if bh.contains('font_size", 9') or bh.contains('font_size", 11'):
		errors.append("boss_hud_widget.gd still has font_size 9 or 11")
	var ks: String = FileAccess.get_file_as_string("res://scripts/killstreak_hud_badge.gd")
	if ks.contains('font_size", 11'):
		errors.append("killstreak_hud_badge.gd still has font_size 11")

	# 7. SaveManager SAVE_VERSION = 9
	var sm: String = FileAccess.get_file_as_string("res://scripts/save_manager.gd")
	if not sm.contains("const SAVE_VERSION: int = 9"):
		errors.append("save_manager.gd SAVE_VERSION != 9")

	# 8. Ground textures (6x)
	for gname: String in ["ground_highway.png", "ground_city_tide.png", "ground_biolab.png", "ground_reactor.png", "ground_titan_wall.png", "ground_zero_hive.png"]:
		var gp: String = "res://assets/env/" + gname
		if not ResourceLoader.exists(gp):
			errors.append("Missing ground texture: " + gp)

	if errors.is_empty():
		print("V45.0 AUDIT PASS")
		quit(0)
	else:
		for e: String in errors:
			printerr("FAIL: " + e)
		quit(1)
