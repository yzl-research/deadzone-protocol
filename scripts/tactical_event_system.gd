class_name TacticalEventSystem
extends Node2D

signal event_started(event_title: String, hint: String, accent: Color)
signal event_completed(event_id: String, reward_coins: int, lore_id: String, summary: String)
signal event_expired(event_title: String)

const EVENT_DEFS: Array[Dictionary] = [
	{
		"id": "black_box",
		"title": "黑匣子碎片",
		"hint": "回收散落的 3 枚数据芯片 (0/3)",
		"duration": 46.0,
		"capture_sec": 3.0,
		"reward_coins": 190,
		"lore_id": "lore_evt_blackbox",
		"color": Color("#7a9498"),
	},
	{
		"id": "signal_tower",
		"title": "信号塔充能",
		"hint": "圈内击杀加速充能（每杀 +18%）",
		"duration": 50.0,
		"capture_sec": 6.0,
		"reward_coins": 230,
		"lore_id": "lore_evt_signal",
		"color": Color("#c99c30"),
	},
	{
		"id": "fuel_tanker",
		"title": "油罐车爆破",
		"hint": "靠近油罐启动引信，引爆清场冲击波",
		"duration": 40.0,
		"capture_sec": 1.6,
		"reward_coins": 210,
		"lore_id": "lore_evt_tanker",
		"color": Color("#b8562b"),
	},
	{
		"id": "pressure_valve",
		"title": "双联泄压阀",
		"hint": "依次关闭 A/B 两处泄压阀释放蒸汽",
		"duration": 48.0,
		"capture_sec": 1.0,
		"reward_coins": 250,
		"lore_id": "lore_evt_valve",
		"color": Color("#4d8a64"),
	},
]

var _player: Node2D = null
var _spawner: Node = null
var _vfx: Node = null
var _biome_id: String = "highway"
var _active_event: Dictionary = {}
var _running: bool = false
var _next_event_timer: float = 32.0
var _events_completed: int = 0
var _dirty: bool = false
var _anim_t: float = 0.0
var _arrow_layer: CanvasLayer = null
var _arrow_lbl: Label = null
var _tex_car_wreck: Texture2D = null
var _tex_blackbox: Texture2D = null
var _tex_valve_plate: Texture2D = null
var _tex_beacon_lamp: Texture2D = null


static func get_chapter_events(biome_id: String) -> Array[String]:
	var bid: String = StageBiomeSystem.normalize_id(biome_id)
	if bid == "highway" or bid == "city_tide":
		return ["black_box", "fuel_tanker"]
	if bid == "biolab" or bid == "reactor":
		return ["signal_tower", "pressure_valve"]
	return ["signal_tower", "fuel_tanker", "pressure_valve"]


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	z_index = -2
	_arrow_layer = CanvasLayer.new()
	_arrow_layer.layer = 8
	add_child(_arrow_layer)
	_arrow_lbl = Label.new()
	_arrow_lbl.name = "TacticalEventIndicator"
	_arrow_lbl.visible = false
	_arrow_lbl.add_theme_font_size_override("font_size", 16)
	_arrow_lbl.add_theme_constant_override("outline_size", 3)
	_arrow_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
	_arrow_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_arrow_layer.add_child(_arrow_lbl)
	if ResourceLoader.exists("res://assets/sprites/car_wreck.png"):
		_tex_car_wreck = load("res://assets/sprites/car_wreck.png") as Texture2D
	if ResourceLoader.exists("res://assets/sprites/props/prop_blackbox.png"):
		_tex_blackbox = load("res://assets/sprites/props/prop_blackbox.png") as Texture2D
	if ResourceLoader.exists("res://assets/sprites/props/prop_valve_plate.png"):
		_tex_valve_plate = load("res://assets/sprites/props/prop_valve_plate.png") as Texture2D
	if ResourceLoader.exists("res://assets/sprites/props/prop_beacon_lamp.png"):
		_tex_beacon_lamp = load("res://assets/sprites/props/prop_beacon_lamp.png") as Texture2D


func setup(p_player: Node2D) -> void:
	_player = p_player


func set_world_refs(p_spawner: Node, p_vfx: Node) -> void:
	_spawner = p_spawner
	_vfx = p_vfx


func set_biome(biome_id: String) -> void:
	_biome_id = StageBiomeSystem.normalize_id(biome_id)


func reset_for_run() -> void:
	_active_event.clear()
	_hide_offscreen_arrow()
	_next_event_timer = 32.0
	_events_completed = 0
	_running = true
	_dirty = false
	queue_redraw()


func stop_events() -> void:
	_active_event.clear()
	_hide_offscreen_arrow()
	_running = false
	_dirty = false
	queue_redraw()


func get_completed_count() -> int:
	return _events_completed


func notify_kill_in_zone(kill_pos: Vector2) -> void:
	if _active_event.is_empty():
		return
	var eid: String = str(_active_event.get("id", ""))
	if eid != "signal_tower":
		return
	var pos: Vector2 = _active_event.get("pos", Vector2.ZERO) as Vector2
	var radius: float = float(_active_event.get("radius", 108.0))
	if kill_pos.distance_to(pos) <= radius + 40.0:
		var req: float = maxf(0.1, float(_active_event.get("capture_sec", 6.0)))
		var prog: float = float(_active_event.get("prog", 0.0)) + req * 0.18
		_active_event["prog"] = minf(req, prog)
		if _vfx != null and _vfx.has_method("spawn_ring"):
			_vfx.call("spawn_ring", pos, 68.0, Color("#c99c30"), 0.22)
		if prog >= req:
			_complete_active_event()


func _physics_process(delta: float) -> void:
	if get_tree().paused or not _running or _player == null or not is_instance_valid(_player):
		return
	_anim_t += delta

	if _active_event.is_empty():
		_hide_offscreen_arrow()
		_next_event_timer -= delta
		if _next_event_timer <= 0.0:
			_spawn_random_event()
		if _dirty:
			_dirty = false
			queue_redraw()
		return

	var age: float = float(_active_event.get("age", 0.0)) + delta
	_active_event["age"] = age
	var eid: String = str(_active_event.get("id", ""))
	var pos: Vector2 = _active_event.get("pos", Vector2.ZERO) as Vector2
	var p_pos: Vector2 = _player.global_position

	if eid == "black_box":
		var chips: Array = _active_event.get("chips", []) as Array
		var collected: int = 0
		for i: int in range(chips.size()):
			var chip: Dictionary = chips[i] as Dictionary
			if bool(chip.get("done", false)):
				collected += 1
				continue
			var cpos: Vector2 = chip.get("pos", pos) as Vector2
			if p_pos.distance_to(cpos) <= 46.0:
				chip["done"] = true
				collected += 1
				if _vfx != null and _vfx.has_method("spawn_ring"):
					_vfx.call("spawn_ring", cpos, 52.0, Color("#7a9498"), 0.28)
		_active_event["chips"] = chips
		_active_event["prog"] = float(collected)
		if collected >= maxi(1, chips.size()):
			_complete_active_event()
			return
	elif eid == "pressure_valve":
		var valves: Array = _active_event.get("valves", []) as Array
		var closed_cnt: int = 0
		var active_inside: bool = false
		for i: int in range(valves.size()):
			var v: Dictionary = valves[i] as Dictionary
			if bool(v.get("done", false)):
				closed_cnt += 1
				continue
			var vpos: Vector2 = v.get("pos", pos) as Vector2
			if p_pos.distance_to(vpos) <= 68.0:
				active_inside = true
				var vp: float = float(v.get("prog", 0.0)) + delta
				v["prog"] = vp
				if vp >= 1.0:
					v["done"] = true
					closed_cnt += 1
					if _vfx != null and _vfx.has_method("spawn_ring"):
						_vfx.call("spawn_ring", vpos, 96.0, Color("#4d8a64"), 0.34)
			valves[i] = v
		_active_event["valves"] = valves
		_active_event["inside"] = active_inside
		_active_event["prog"] = float(closed_cnt)
		if closed_cnt >= maxi(1, valves.size()):
			_trigger_aoe_blast(pos, 280.0, 260.0, Color("#4d8a64"))
			_complete_active_event()
			return
	elif eid == "fuel_tanker":
		var radius_t: float = float(_active_event.get("radius", 92.0))
		var inside_t: bool = p_pos.distance_to(pos) <= radius_t
		_active_event["inside"] = inside_t
		var armed: bool = bool(_active_event.get("armed", false))
		if inside_t:
			armed = true
			_active_event["armed"] = true
		if armed:
			var prog_t: float = float(_active_event.get("prog", 0.0)) + delta
			_active_event["prog"] = prog_t
			var req_t: float = float(_active_event.get("capture_sec", 1.6))
			if prog_t >= req_t:
				_trigger_aoe_blast(pos, 320.0, 420.0, Color("#b8562b"))
				_complete_active_event()
				return
	else:
		# signal_tower: slow passive charge + fast kill acceleration
		var radius_s: float = float(_active_event.get("radius", 108.0))
		var inside_s: bool = p_pos.distance_to(pos) <= radius_s
		_active_event["inside"] = inside_s
		if inside_s:
			var prog_s: float = float(_active_event.get("prog", 0.0)) + delta * 0.65
			_active_event["prog"] = prog_s
			var req_s: float = float(_active_event.get("capture_sec", 6.0))
			if prog_s >= req_s:
				_complete_active_event()
				return

	if age >= float(_active_event.get("duration", 42.0)):
		var expired_title: String = str(_active_event.get("title", "战术事件"))
		_active_event.clear()
		_hide_offscreen_arrow()
		_next_event_timer = randf_range(36.0, 50.0)
		event_expired.emit(expired_title)

	_update_offscreen_arrow()
	_dirty = true
	queue_redraw()


func _complete_active_event() -> void:
	var eid: String = str(_active_event.get("id", ""))
	var coins: int = int(_active_event.get("reward_coins", 190))
	var lore_id: String = str(_active_event.get("lore_id", ""))
	var title: String = str(_active_event.get("title", "战术事件"))
	_events_completed += 1
	_active_event.clear()
	_hide_offscreen_arrow()
	_next_event_timer = randf_range(40.0, 56.0)
	event_completed.emit(eid, coins, lore_id, "完成【%s】！+%d 废土币 · 获得档案碎片" % [title, coins])
	queue_redraw()


func _trigger_aoe_blast(center: Vector2, rad: float, dmg: float, col: Color) -> void:
	if _vfx != null and _vfx.has_method("spawn_ring"):
		_vfx.call("spawn_ring", center, rad, col, 0.42)
	if _spawner != null and _spawner.has_method("find_nearest_units"):
		var units: Array = _spawner.call("find_nearest_units", center, rad, 48) as Array
		for u_var: Variant in units:
			var z: ZombieUnit = u_var as ZombieUnit
			if z != null and z.active:
				var push: Vector2 = (z.global_position - center).normalized() * 320.0
				z.apply_hit(dmg, push, true, col)


func _get_def_by_id(eid: String) -> Dictionary:
	for d: Dictionary in EVENT_DEFS:
		if str(d.get("id", "")) == eid:
			return d
	return EVENT_DEFS[0]


func _spawn_random_event() -> void:
	if _player == null or not is_instance_valid(_player):
		return
	var pool_ids: Array[String] = get_chapter_events(_biome_id)
	var chosen_id: String = pool_ids[randi() % pool_ids.size()]
	var def: Dictionary = _get_def_by_id(chosen_id)
	var raw_pos: Vector2 = _player.global_position + Vector2.from_angle(randf() * TAU) * randf_range(220.0, 340.0)
	var pos: Vector2 = StageBiomeSystem.clamp_to_bounds(_biome_id, raw_pos, 70.0)
	_active_event = def.duplicate(true)
	_active_event["pos"] = pos
	_active_event["radius"] = 108.0 if chosen_id == "signal_tower" else 92.0
	_active_event["age"] = 0.0
	_active_event["prog"] = 0.0
	_active_event["inside"] = false
	_active_event["armed"] = false

	if chosen_id == "black_box":
		var chips: Array[Dictionary] = []
		for i: int in range(3):
			var ang: float = TAU * float(i) / 3.0 + 0.35
			var c_raw: Vector2 = pos + Vector2.from_angle(ang) * 96.0
			var c_pos: Vector2 = StageBiomeSystem.clamp_to_bounds(_biome_id, c_raw, 60.0)
			chips.append({"pos": c_pos, "done": false})
		_active_event["chips"] = chips
		_active_event["capture_sec"] = 3.0
	elif chosen_id == "pressure_valve":
		var va_raw: Vector2 = pos + Vector2(-98.0, 0.0)
		var vb_raw: Vector2 = pos + Vector2(98.0, 0.0)
		var va_pos: Vector2 = StageBiomeSystem.clamp_to_bounds(_biome_id, va_raw, 60.0)
		var vb_pos: Vector2 = StageBiomeSystem.clamp_to_bounds(_biome_id, vb_raw, 60.0)
		_active_event["valves"] = [
			{"label": "A", "pos": va_pos, "prog": 0.0, "done": false},
			{"label": "B", "pos": vb_pos, "prog": 0.0, "done": false},
		]
		_active_event["capture_sec"] = 2.0

	event_started.emit(str(def["title"]), str(def["hint"]), def["color"] as Color)


func _draw() -> void:
	if _active_event.is_empty():
		return
	var eid: String = str(_active_event.get("id", ""))
	var local_pos: Vector2 = to_local(_active_event.get("pos", Vector2.ZERO) as Vector2)
	var radius: float = float(_active_event.get("radius", 92.0))
	var col: Color = _active_event.get("color", Color("#7a9498")) as Color
	var pulse: float = 0.5 + 0.5 * sin(_anim_t * 6.0)
	var font: Font = ThemeDB.fallback_font
	var rem: int = maxi(0, int(ceilf(float(_active_event.get("duration", 42.0)) - float(_active_event.get("age", 0.0)))))

	if eid == "black_box":
		var chips: Array = _active_event.get("chips", []) as Array
		var done_cnt: int = 0
		for chip_var: Variant in chips:
			var chip: Dictionary = chip_var as Dictionary
			var done: bool = bool(chip.get("done", false))
			if done:
				done_cnt += 1
				continue
			var cpos: Vector2 = to_local(chip.get("pos", Vector2.ZERO) as Vector2)
			# V49.2: 真实透明底军工黑匣子贴图 prop_blackbox.png + 低饱和脉动环
			draw_arc(cpos, 25.0 + pulse * 3.0, 0.0, TAU, 24, Color(col.r, col.g, col.b, 0.42), 1.5, true)
			if _tex_blackbox != null:
				draw_texture_rect(_tex_blackbox, Rect2(cpos - Vector2(24.0, 24.0), Vector2(48.0, 48.0)), false, Color.WHITE)
			else:
				draw_rect(Rect2(cpos + Vector2(-13.0, -9.0), Vector2(26.0, 18.0)), Color("#241f1b"), true)
		if font != null:
			var txt_b: String = "黑匣子芯片 %d/3 (%ds)" % [done_cnt, rem]
			draw_string(font, local_pos + Vector2(-98.0, -124.0), txt_b, HORIZONTAL_ALIGNMENT_CENTER, 196.0, 16, Color(1, 1, 1, 0.96))
	elif eid == "pressure_valve":
		var valves: Array = _active_event.get("valves", []) as Array
		var closed_cnt: int = 0
		for v_var: Variant in valves:
			var v: Dictionary = v_var as Dictionary
			var vpos: Vector2 = to_local(v.get("pos", Vector2.ZERO) as Vector2)
			var vdone: bool = bool(v.get("done", false))
			if vdone:
				closed_cnt += 1
			var vcol: Color = Color("#64748b") if vdone else col
			# V49.2: 真实透明底双联锈蚀泄压阀贴图 prop_valve_plate.png
			draw_arc(vpos, 60.0, 0.0, TAU, 36, Color(vcol.r, vcol.g, vcol.b, 0.55), 1.8, true)
			if _tex_valve_plate != null:
				draw_texture_rect(_tex_valve_plate, Rect2(vpos - Vector2(34.0, 34.0), Vector2(68.0, 68.0)), false, Color(0.75, 0.72, 0.68, 0.78) if vdone else Color.WHITE)
			if not vdone:
				var vr: float = clampf(float(v.get("prog", 0.0)), 0.0, 1.0)
				if vr > 0.0:
					draw_arc(vpos, 53.0, -PI * 0.5, -PI * 0.5 + TAU * vr, 32, Color.WHITE, 4.5, true)
			if font != null:
				var vl: String = "阀%s %s" % [str(v.get("label", "A")), "已闭" if vdone else "关闭中"]
				draw_string(font, vpos + Vector2(-46.0, -68.0), vl, HORIZONTAL_ALIGNMENT_CENTER, 92.0, 16, Color.WHITE)
		if font != null:
			draw_string(font, local_pos + Vector2(-96.0, -104.0), "泄压阀 %d/2 (%ds)" % [closed_cnt, rem], HORIZONTAL_ALIGNMENT_CENTER, 192.0, 16, Color(1, 1, 1, 0.96))
	else:
		draw_circle(local_pos, radius, Color(col.r, col.g, col.b, 0.07 + pulse * 0.03))
		for seg: int in range(16):
			var a0: float = float(seg) * (TAU / 16.0)
			draw_arc(local_pos, radius, a0, a0 + (TAU / 24.0), 4, Color(col.r, col.g, col.b, 0.72), 2.2, true)
		if eid == "fuel_tanker":
			# V49.2: 油罐车复用高清 car_wreck.png，信号塔使用真实 prop_beacon_lamp.png
			if _tex_car_wreck != null:
				draw_texture_rect(_tex_car_wreck, Rect2(local_pos + Vector2(-34.0, -34.0), Vector2(68.0, 68.0)), false, Color(1.0, 0.86, 0.74, 0.98))
			else:
				draw_rect(Rect2(local_pos + Vector2(-24.0, -14.0), Vector2(48.0, 28.0)), Color("#7d3e24"))
				draw_rect(Rect2(local_pos + Vector2(-24.0, -14.0), Vector2(48.0, 28.0)), Color("#c99c30"), false, 2.0)
			if bool(_active_event.get("armed", false)):
				var blast_r: float = 320.0
				draw_arc(local_pos, blast_r, 0.0, TAU, 56, Color(1.0, 0.35, 0.25, 0.45 + 0.3 * pulse), 2.2, true)
		elif _tex_beacon_lamp != null:
			draw_texture_rect(_tex_beacon_lamp, Rect2(local_pos - Vector2(30.0, 30.0), Vector2(60.0, 60.0)), false, Color(1.0, 0.96, 0.88, 0.92 + 0.08 * pulse))
		var prog: float = float(_active_event.get("prog", 0.0))
		var req: float = maxf(0.01, float(_active_event.get("capture_sec", 2.5)))
		if prog > 0.0:
			var ratio: float = clampf(prog / req, 0.0, 1.0)
			draw_arc(local_pos, radius - 6.0, -PI * 0.5, -PI * 0.5 + TAU * ratio, 44, Color(1, 1, 1, 0.96), 5.0, true)
		if font != null:
			var suffix: String = "引信中" if (eid == "fuel_tanker" and bool(_active_event.get("armed", false))) else "充能 %d%%" % int(roundf(clampf(prog / req, 0.0, 1.0) * 100.0))
			var title_txt: String = "%s · %s (%ds)" % [str(_active_event.get("title", "战术事件")), suffix, rem]
			draw_string(font, local_pos + Vector2(-120.0, -radius - 12.0), title_txt, HORIZONTAL_ALIGNMENT_CENTER, 240.0, 16, Color(1, 1, 1, 0.96))


func _hide_offscreen_arrow() -> void:
	if _arrow_lbl != null:
		_arrow_lbl.visible = false


func _update_offscreen_arrow() -> void:
	if _arrow_lbl == null or _active_event.is_empty() or _player == null or not is_instance_valid(_player):
		_hide_offscreen_arrow()
		return
	var vp_rect: Rect2 = get_viewport_rect()
	var vp_size: Vector2 = vp_rect.size
	if vp_size.x <= 10.0 or vp_size.y <= 10.0:
		return
	var ev_pos: Vector2 = _active_event.get("pos", Vector2.ZERO) as Vector2
	var screen_pos: Vector2 = get_canvas_transform() * ev_pos
	var margin: float = 48.0
	var on_screen: bool = screen_pos.x >= margin and screen_pos.x <= vp_size.x - margin and screen_pos.y >= margin and screen_pos.y <= vp_size.y - margin
	if on_screen:
		_arrow_lbl.visible = false
		return
	var center: Vector2 = vp_size * 0.5
	var dir: Vector2 = (ev_pos - _player.global_position).normalized()
	var dist_m: int = maxi(1, int(roundf(_player.global_position.distance_to(ev_pos) / 36.0)))
	var arrow: String = "▸"
	if absf(dir.x) > absf(dir.y):
		arrow = "▸" if dir.x >= 0.0 else "◂"
	else:
		arrow = "▾" if dir.y >= 0.0 else "▴"
	var clamped_x: float = clampf(center.x + dir.x * (vp_size.x * 0.42), 20.0, vp_size.x - 180.0)
	var clamped_y: float = clampf(center.y + dir.y * (vp_size.y * 0.36), 140.0, vp_size.y - 160.0)
	_arrow_lbl.text = "%s %s %dm" % [arrow, str(_active_event.get("title", "事件")), dist_m]
	_arrow_lbl.modulate = _active_event.get("color", Color("#7a9498")) as Color
	_arrow_lbl.position = Vector2(clamped_x, clamped_y)
	_arrow_lbl.visible = true
