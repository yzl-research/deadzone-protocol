class_name BiomeHazardSystem
extends Node2D

signal hazard_banner(text: String, color: Color)
signal overcharge_changed(active: bool)

const MAX_HAZARDS: int = 3
const OVERCHARGE_DURATION: float = 4.0
const ZERO_HIVE_CYCLE_SEC: float = 90.0

const COLOR_HIGHWAY: Color = Color("#c99c30")
const COLOR_FUEL: Color = Color("#b8562b")
const COLOR_CITY_TIDE: Color = Color("#b8544a")
const COLOR_SEARCHLIGHT: Color = Color("#fff2b2")
const COLOR_BIOLAB: Color = Color("#4d8a64")
const COLOR_SERUM: Color = Color("#5d7f85")
const COLOR_REACTOR: Color = Color("#b87535")
const COLOR_TITAN_WALL: Color = Color("#c99c30")
const COLOR_ZERO_HIVE: Color = Color("#9e3530")

var _player: Node2D = null
var _spawner: Node = null
var _pickups: Node = null
var _vfx: Node = null

var _biome_id: String = "highway"
var _active: bool = false
var _spawn_timer: float = 12.0
var _hazards: Array[Dictionary] = []

var _overcharge_timer: float = 0.0
var _overcharged: bool = false
var _zero_hive_phase: int = 0   # 0=acid, 1=emp, 2=blood_moon
var _zero_hive_timer: float = 0.0
var _artillery_timer: float = 22.0
var _dirty: bool = false
var _anim_time: float = 0.0
var _tex_turret_base: Texture2D = null
var _tex_fuel_drum: Texture2D = null
var _tex_beacon_lamp: Texture2D = null
var _tex_emp_tower: Texture2D = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	z_index = -3
	if ResourceLoader.exists("res://assets/sprites/turret_base.png"):
		_tex_turret_base = load("res://assets/sprites/turret_base.png") as Texture2D
	if ResourceLoader.exists("res://assets/sprites/props/prop_fuel_drum.png"):
		_tex_fuel_drum = load("res://assets/sprites/props/prop_fuel_drum.png") as Texture2D
	if ResourceLoader.exists("res://assets/sprites/props/prop_beacon_lamp.png"):
		_tex_beacon_lamp = load("res://assets/sprites/props/prop_beacon_lamp.png") as Texture2D
	if ResourceLoader.exists("res://assets/sprites/props/prop_emp_tower.png"):
		_tex_emp_tower = load("res://assets/sprites/props/prop_emp_tower.png") as Texture2D


func setup(p_player: Node2D, p_spawner: Node, p_pickups: Node, p_vfx: Node) -> void:
	_player = p_player
	_spawner = p_spawner
	_pickups = p_pickups
	_vfx = p_vfx


func reset_for_biome(bid: String) -> void:
	var had_visuals: bool = not _hazards.is_empty() or _dirty
	_hazards.clear()
	_biome_id = _normalize_biome_id(bid)
	_spawn_timer = _get_first_spawn_delay(_biome_id)
	_anim_time = 0.0
	_zero_hive_phase = 0
	_zero_hive_timer = 0.0
	_artillery_timer = 22.0
	_reset_overcharge_state()
	_active = true
	if had_visuals:
		_dirty = false
		queue_redraw()


func stop_hazards() -> void:
	var had_visuals: bool = not _hazards.is_empty() or _dirty
	_hazards.clear()
	_active = false
	_reset_overcharge_state()
	if had_visuals:
		_dirty = false
		queue_redraw()


func get_active_hazard_count() -> int:
	return _hazards.size()


func is_overcharged() -> bool:
	return _overcharged


func get_zero_hive_phase() -> int:
	return _zero_hive_phase


func get_zero_hive_phase_name() -> String:
	match _zero_hive_phase:
		0:
			return "毒酸潮汐"
		1:
			return "EMP 过载"
		_:
			return "血月狂暴"


func force_spawn_hazard_for_test(offset: Vector2 = Vector2(200.0, 0.0)) -> Dictionary:
	var base_pos: Vector2 = _player.global_position if (_player != null and is_instance_valid(_player)) else Vector2.ZERO
	var spawn_pos: Vector2 = base_pos + offset
	if _hazards.size() >= MAX_HAZARDS:
		_hazards.pop_front()
	var hazard: Dictionary = _create_hazard(_biome_id, spawn_pos)
	_hazards.append(hazard)
	_dirty = true
	queue_redraw()
	return hazard


func _physics_process(delta: float) -> void:
	if get_tree().paused or not _active or _player == null:
		return
	if not is_instance_valid(_player):
		return

	_anim_time += delta

	# Zero Hive 90s environmental rotation
	if _biome_id == "zero_hive":
		_zero_hive_timer += delta
		if _zero_hive_timer >= ZERO_HIVE_CYCLE_SEC:
			_zero_hive_timer = 0.0
			_zero_hive_phase = (_zero_hive_phase + 1) % 3
			hazard_banner.emit("母巢环境切换：【%s】！"% get_zero_hive_phase_name(), COLOR_ZERO_HIVE)

	# Titan Wall timed ally artillery strike
	if _biome_id == "titan_wall":
		_artillery_timer -= delta
		if _artillery_timer <= 0.0:
			_artillery_timer = 24.0
			_trigger_ally_artillery()

	# Spawn cadence
	_spawn_timer -= delta
	if _spawn_timer <= 0.0:
		_spawn_timer = _get_spawn_interval(_biome_id)
		if _hazards.size() < MAX_HAZARDS:
			var pos: Vector2 = _pick_spawn_position(_player.global_position)
			_hazards.append(_create_hazard(_biome_id, pos))

	var refreshed_overcharge: bool = false
	var i: int = _hazards.size() - 1
	while i >= 0:
		var h: Dictionary = _hazards[i]
		var h_type: String = str(h.get("type", "highway"))
		var remove_hazard: bool = false

		match h_type:
			"highway", "wasteland":
				remove_hazard = _update_highway_hazard(h, delta)
			"fuel_barrel":
				remove_hazard = _update_fuel_barrel(h, delta)
			"city_tide":
				remove_hazard = _update_city_tide_hazard(h, delta)
			"biolab":
				remove_hazard = _update_biolab_hazard(h, delta)
			"reactor":
				var r_res: Dictionary = _update_reactor_hazard(h, delta)
				remove_hazard = bool(r_res.get("remove", false))
				if bool(r_res.get("overcharge", false)):
					refreshed_overcharge = true
			"titan_wall":
				remove_hazard = _update_titan_wall_turret(h, delta)
			"zero_hive":
				var z_res: Dictionary = _update_zero_hive_hazard(h, delta)
				remove_hazard = bool(z_res.get("remove", false))
				if bool(z_res.get("overcharge", false)):
					refreshed_overcharge = true
			_:
				remove_hazard = true

		if remove_hazard:
			_hazards.remove_at(i)
		i -= 1

	if refreshed_overcharge:
		_activate_overcharge()
	elif _overcharge_timer > 0.0:
		_overcharge_timer = maxf(0.0, _overcharge_timer - delta)
		if _overcharge_timer <= 0.0 and _overcharged:
			_overcharged = false
			overcharge_changed.emit(false)

	if not _hazards.is_empty():
		_dirty = true
		queue_redraw()
	elif _dirty:
		_dirty = false
		queue_redraw()


func _update_highway_hazard(h: Dictionary, delta: float) -> bool:
	var age: float = float(h.get("age", 0.0)) + delta
	h["age"] = age
	var lifetime: float = float(h.get("lifetime", 16.0))
	var pos: Vector2 = h.get("pos", Vector2.ZERO)
	var radius: float = float(h.get("radius", 86.0))
	var capture_req: float = float(h.get("capture_req", 1.8))
	var capture_prog: float = float(h.get("capture_prog", 0.0))

	var inside: bool = _player.global_position.distance_to(pos) <= radius
	h["player_inside"] = inside
	if inside:
		capture_prog += delta
		h["capture_prog"] = capture_prog
		if capture_prog >= capture_req:
			_trigger_highway_capture(pos)
			return true
	return age >= lifetime


func _trigger_highway_capture(pos: Vector2) -> void:
	if _spawner != null and is_instance_valid(_spawner) and _spawner.has_method("hit_area"):
		_spawner.call("hit_area", pos, 180.0, 35.0, 480.0, COLOR_HIGHWAY)
	if _player != null and is_instance_valid(_player) and _player.has_method("heal"):
		_player.call("heal", _get_player_max_hp() * 0.12)
	if _pickups != null and is_instance_valid(_pickups) and _pickups.has_method("spawn_xp"):
		for k: int in range(3):
			var angle: float = (TAU / 3.0) * float(k) + 0.35
			_pickups.call("spawn_xp", pos + Vector2(cos(angle), sin(angle)) * 28.0, 22)
	if _vfx != null and is_instance_valid(_vfx):
		if _vfx.has_method("spawn_ring"):
			_vfx.call("spawn_ring", pos, 180.0, COLOR_HIGHWAY, 0.45, true)
		if _vfx.has_method("spawn_floating_text"):
			_vfx.call("spawn_floating_text", pos, "空投补给已捕获!", COLOR_HIGHWAY, true)
	hazard_banner.emit("空投信标已捕获：回复12%生命并震退尸潮", COLOR_HIGHWAY)


func _update_fuel_barrel(h: Dictionary, delta: float) -> bool:
	var age: float = float(h.get("age", 0.0)) + delta
	h["age"] = age
	var pos: Vector2 = h.get("pos", Vector2.ZERO)
	var trigger_r: float = float(h.get("radius", 62.0))
	var fuse: float = float(h.get("fuse", 0.0))
	var armed: bool = bool(h.get("armed", false))
	if not armed and _player.global_position.distance_to(pos) <= trigger_r:
		armed = true
		h["armed"] = true
		h["fuse"] = 1.15
		hazard_banner.emit("燃料桶已引信点燃！立即撤离爆点！", COLOR_FUEL)
	if armed:
		fuse -= delta
		h["fuse"] = fuse
		if fuse <= 0.0:
			if _spawner != null and is_instance_valid(_spawner) and _spawner.has_method("hit_area"):
				_spawner.call("hit_area", pos, 210.0, 140.0, 520.0, COLOR_FUEL)
			if _vfx != null and is_instance_valid(_vfx) and _vfx.has_method("spawn_explosion"):
				_vfx.call("spawn_explosion", pos, 210.0)
			return true
	return age >= float(h.get("lifetime", 22.0))


func _update_city_tide_hazard(h: Dictionary, delta: float) -> bool:
	var age: float = float(h.get("age", 0.0)) + delta
	h["age"] = age
	var lifetime: float = float(h.get("lifetime", 18.0))
	var center: Vector2 = h.get("pos", Vector2.ZERO)
	var drift: Vector2 = h.get("drift", Vector2(28.0, 14.0))
	center += drift * delta
	h["pos"] = center
	var radius: float = float(h.get("radius", 122.0))
	var inside: bool = _player.global_position.distance_to(center) <= radius
	h["player_inside"] = inside

	var tick_t: float = float(h.get("tick_timer", 0.0)) - delta
	if tick_t <= 0.0:
		tick_t = 0.85
		if inside:
			if _player.has_method("heal"):
				_player.call("heal", _get_player_max_hp() * 0.025)
			if _spawner != null and is_instance_valid(_spawner) and _spawner.has_method("hit_area"):
				_spawner.call("hit_area", center, radius, 18.0, 80.0, COLOR_SEARCHLIGHT)
	h["tick_timer"] = tick_t
	return age >= lifetime


func _update_biolab_hazard(h: Dictionary, delta: float) -> bool:
	var age: float = float(h.get("age", 0.0)) + delta
	h["age"] = age
	var telegraph: float = float(h.get("telegraph", 1.5))
	var active_dur: float = float(h.get("active_dur", 6.0))
	var pos: Vector2 = h.get("pos", Vector2.ZERO)
	var radius: float = float(h.get("radius", 108.0))
	var is_serum: bool = bool(h.get("is_serum", false))

	if age < telegraph:
		h["phase"] = "telegraph"
		return false

	if not bool(h.get("erupted", false)):
		h["erupted"] = true
		h["phase"] = "active"
		h["tick_timer"] = 0.0
		var col: Color = COLOR_SERUM if is_serum else COLOR_BIOLAB
		if _vfx != null and is_instance_valid(_vfx) and _vfx.has_method("spawn_ring"):
			_vfx.call("spawn_ring", pos, radius, col, 0.35, false)
		var msg: String = "蓝色血清区展开！进入可缓慢回血并净化"if is_serum else "毒雾泄压口喷发！引怪入内可造成高额腐蚀"
		hazard_banner.emit(msg, col)

	var tick_timer: float = float(h.get("tick_timer", 0.0)) - delta
	if tick_timer <= 0.0:
		tick_timer = float(h.get("tick_interval", 0.5))
		var inside: bool = _player.global_position.distance_to(pos) <= radius
		if is_serum:
			if inside and _player.has_method("heal"):
				_player.call("heal", _get_player_max_hp() * 0.03)
		else:
			if _spawner != null and is_instance_valid(_spawner) and _spawner.has_method("hit_area"):
				_spawner.call("hit_area", pos, radius, 26.0, 20.0, COLOR_BIOLAB)
			if inside and _player.has_method("take_damage"):
				_player.call("take_damage", maxf(4.0, _get_player_max_hp() * 0.035))
	h["tick_timer"] = tick_timer
	return age >= telegraph + active_dur


func _update_reactor_hazard(h: Dictionary, delta: float) -> Dictionary:
	var age: float = float(h.get("age", 0.0)) + delta
	h["age"] = age
	var telegraph: float = float(h.get("telegraph", 1.4))
	var active_dur: float = float(h.get("active_dur", 4.5))
	var pos: Vector2 = h.get("pos", Vector2.ZERO)
	var radius: float = float(h.get("radius", 118.0))

	if age < telegraph:
		h["phase"] = "telegraph"
		return {"remove": false, "overcharge": false}

	if not bool(h.get("erupted", false)):
		h["erupted"] = true
		h["phase"] = "active"
		h["tick_timer"] = 0.0
		if _vfx != null and is_instance_valid(_vfx) and _vfx.has_method("spawn_ring"):
			_vfx.call("spawn_ring", pos, radius, COLOR_REACTOR, 0.35, false)
		hazard_banner.emit("链式 EMP 导能塔激活！触碰力场触发4秒电磁过载", COLOR_REACTOR)

	var player_in_field: bool = _player.global_position.distance_to(pos) <= radius
	h["player_inside"] = player_in_field
	var tick_timer: float = float(h.get("tick_timer", 0.0)) - delta
	if tick_timer <= 0.0:
		tick_timer = float(h.get("tick_interval", 0.6))
		if _spawner != null and is_instance_valid(_spawner) and _spawner.has_method("hit_area"):
			_spawner.call("hit_area", pos, radius * 1.15, 34.0, 70.0, COLOR_REACTOR, false, true)
	h["tick_timer"] = tick_timer
	return {"remove": age >= telegraph + active_dur, "overcharge": player_in_field}


func _update_titan_wall_turret(h: Dictionary, delta: float) -> bool:
	var age: float = float(h.get("age", 0.0)) + delta
	h["age"] = age
	var pos: Vector2 = h.get("pos", Vector2.ZERO)
	var radius: float = float(h.get("radius", 92.0))
	var captured: bool = bool(h.get("captured", false))
	var inside: bool = _player.global_position.distance_to(pos) <= radius
	h["player_inside"] = inside
	if not captured and inside:
		var prog: float = float(h.get("capture_prog", 0.0)) + delta
		h["capture_prog"] = prog
		if prog >= 1.5:
			h["captured"] = true
			h["lifetime"] = age + 12.0
			hazard_banner.emit("自动防卫炮台已接管！12秒内持续压制尸潮", COLOR_TITAN_WALL)
	elif captured:
		var fire_cd: float = float(h.get("tick_timer", 0.0)) - delta
		if fire_cd <= 0.0:
			fire_cd = 0.75
			if _spawner != null and is_instance_valid(_spawner) and _spawner.has_method("hit_area"):
				_spawner.call("hit_area", pos, 230.0, 46.0, 140.0, COLOR_TITAN_WALL)
			if _vfx != null and is_instance_valid(_vfx) and _vfx.has_method("spawn_ring"):
				_vfx.call("spawn_ring", pos, 220.0, COLOR_TITAN_WALL, 0.25, false)
		h["tick_timer"] = fire_cd
	return age >= float(h.get("lifetime", 20.0))


func _trigger_ally_artillery() -> void:
	if _player == null or not is_instance_valid(_player):
		return
	var strike_pos: Vector2 = StageBiomeSystem.clamp_to_bounds(_biome_id, _player.global_position + Vector2.from_angle(randf() * TAU) * randf_range(160.0, 260.0), 60.0)
	if _spawner != null and is_instance_valid(_spawner) and _spawner.has_method("hit_area"):
		_spawner.call("hit_area", strike_pos, 195.0, 160.0, 420.0, COLOR_TITAN_WALL)
	if _vfx != null and is_instance_valid(_vfx) and _vfx.has_method("spawn_explosion"):
		_vfx.call("spawn_explosion", strike_pos, 195.0)
	hazard_banner.emit("封锁墙友军炮火覆盖已抵达！", COLOR_TITAN_WALL)


func _update_zero_hive_hazard(h: Dictionary, delta: float) -> Dictionary:
	if _zero_hive_phase == 0:
		return {"remove": _update_biolab_hazard(h, delta), "overcharge": false}
	elif _zero_hive_phase == 1:
		return _update_reactor_hazard(h, delta)
	else:
		var rm: bool = _update_city_tide_hazard(h, delta)
		return {"remove": rm, "overcharge": false}


func _activate_overcharge() -> void:
	_overcharge_timer = OVERCHARGE_DURATION
	if not _overcharged:
		_overcharged = true
		overcharge_changed.emit(true)


func _reset_overcharge_state() -> void:
	_overcharge_timer = 0.0
	if _overcharged:
		_overcharged = false
		overcharge_changed.emit(false)


func _create_hazard(bid: String, pos: Vector2) -> Dictionary:
	match bid:
		"highway":
			if randf() < 0.45:
				return {
					"type": "fuel_barrel",
					"pos": pos,
					"radius": 62.0,
					"age": 0.0,
					"lifetime": 22.0,
					"armed": false,
					"fuse": 0.0,
					"color": COLOR_FUEL,
				}
			return {
				"type": "highway",
				"pos": pos,
				"radius": 86.0,
				"age": 0.0,
				"lifetime": 16.0,
				"capture_prog": 0.0,
				"capture_req": 1.8,
				"phase": "active",
				"player_inside": false,
				"color": COLOR_HIGHWAY,
			}
		"city_tide":
			var ang: float = randf() * TAU
			return {
				"type": "city_tide",
				"pos": pos,
				"radius": 122.0,
				"age": 0.0,
				"lifetime": 18.0,
				"drift": Vector2.from_angle(ang) * 32.0,
				"tick_timer": 0.2,
				"player_inside": false,
				"color": COLOR_SEARCHLIGHT,
			}
		"biolab":
			var is_serum: bool = randf() < 0.42
			return {
				"type": "biolab",
				"is_serum": is_serum,
				"pos": pos,
				"radius": 108.0,
				"age": 0.0,
				"telegraph": 1.5,
				"active_dur": 6.0,
				"tick_interval": 0.5,
				"tick_timer": 0.0,
				"phase": "telegraph",
				"erupted": false,
				"color": COLOR_SERUM if is_serum else COLOR_BIOLAB,
			}
		"reactor":
			return {
				"type": "reactor",
				"pos": pos,
				"radius": 118.0,
				"age": 0.0,
				"telegraph": 1.4,
				"active_dur": 4.5,
				"tick_interval": 0.6,
				"tick_timer": 0.0,
				"phase": "telegraph",
				"erupted": false,
				"player_inside": false,
				"color": COLOR_REACTOR,
			}
		"titan_wall":
			return {
				"type": "titan_wall",
				"pos": pos,
				"radius": 92.0,
				"age": 0.0,
				"lifetime": 20.0,
				"capture_prog": 0.0,
				"captured": false,
				"tick_timer": 0.0,
				"player_inside": false,
				"color": COLOR_TITAN_WALL,
			}
		"zero_hive":
			var z_col: Color = COLOR_BIOLAB if _zero_hive_phase == 0 else (COLOR_REACTOR if _zero_hive_phase == 1 else COLOR_ZERO_HIVE)
			return {
				"type": "zero_hive",
				"is_serum": false,
				"pos": pos,
				"radius": 116.0,
				"age": 0.0,
				"lifetime": 14.0,
				"telegraph": 1.4,
				"active_dur": 5.0,
				"drift": Vector2.from_angle(randf() * TAU) * 24.0,
				"tick_interval": 0.55,
				"tick_timer": 0.0,
				"phase": "telegraph",
				"erupted": false,
				"player_inside": false,
				"color": z_col,
			}
		_:
			return {
				"type": "highway",
				"pos": pos,
				"radius": 86.0,
				"age": 0.0,
				"lifetime": 16.0,
				"capture_prog": 0.0,
				"capture_req": 1.8,
				"phase": "active",
				"player_inside": false,
				"color": COLOR_HIGHWAY,
			}


func _pick_spawn_position(origin: Vector2) -> Vector2:
	var best_pos: Vector2 = StageBiomeSystem.clamp_to_bounds(_biome_id, origin + Vector2(260.0, 0.0), 64.0)
	for _attempt: int in range(8):
		var angle: float = randf() * TAU
		var dist: float = randf_range(210.0, 390.0)
		var candidate: Vector2 = StageBiomeSystem.clamp_to_bounds(_biome_id, origin + Vector2(cos(angle), sin(angle)) * dist, 64.0)
		var clear: bool = true
		for existing: Dictionary in _hazards:
			var existing_pos: Vector2 = existing.get("pos", Vector2.ZERO)
			if candidate.distance_to(existing_pos) < 210.0:
				clear = false
				break
		if clear:
			return candidate
		best_pos = candidate
	return StageBiomeSystem.clamp_to_bounds(_biome_id, best_pos, 64.0)


func _normalize_biome_id(bid: String) -> String:
	return StageBiomeSystem.normalize_id(bid)


func _get_first_spawn_delay(bid: String) -> float:
	match bid:
		"city_tide":
			return 9.0
		"biolab":
			return 10.0
		"reactor":
			return 11.0
		"titan_wall":
			return 10.0
		"zero_hive":
			return 8.5
		_:
			return 12.0


func _get_spawn_interval(bid: String) -> float:
	match bid:
		"city_tide":
			return 17.0
		"biolab":
			return 18.0
		"reactor":
			return 19.0
		"titan_wall":
			return 20.0
		"zero_hive":
			return 16.0
		_:
			return 22.0


func _get_player_max_hp() -> float:
	if _player == null or not is_instance_valid(_player):
		return 100.0
	var raw: Variant = _player.get("max_hp")
	if raw == null:
		return 100.0
	return maxf(1.0, float(raw))


func _draw() -> void:
	if _hazards.is_empty():
		return
	var pulse: float = 0.5 + 0.5 * sin(_anim_time * 5.0)
	for h: Dictionary in _hazards:
		var h_type: String = str(h.get("type", "highway"))
		var local_pos: Vector2 = to_local(h.get("pos", Vector2.ZERO))
		var radius: float = float(h.get("radius", 86.0))
		var col: Color = h.get("color", COLOR_HIGHWAY)
		var h_label: String = ""
		match h_type:
			"highway", "wasteland":
				_draw_beacon(h, local_pos, radius, col, pulse)
				h_label = "空投信标"
			"fuel_barrel":
				_draw_fuel_barrel(h, local_pos, radius, col, pulse)
				h_label = "燃料桶"
			"city_tide":
				_draw_searchlight(local_pos, radius, col, pulse)
				h_label = "探照灯安全区"
			"biolab":
				_draw_zone(h, local_pos, radius, col, pulse)
				h_label = "净血清区" if bool(h.get("is_serum", false)) else "酸雾泄压口"
			"reactor":
				_draw_pylon(h, local_pos, radius, col, pulse)
				h_label = "EMP导能塔"
			"titan_wall":
				_draw_turret_zone(h, local_pos, radius, col, pulse)
				h_label = "防卫炮台(已接管)" if bool(h.get("captured", false)) else "占领防卫炮台"
			"zero_hive":
				_draw_zone(h, local_pos, radius, col, pulse)
				h_label = get_zero_hive_phase_name()
		var h_font: Font = ThemeDB.fallback_font
		if h_font != null and h_label != "":
			draw_string(h_font, local_pos + Vector2(-56.0, -radius - 6.0), h_label, HORIZONTAL_ALIGNMENT_CENTER, 112.0, 13, Color(col.r, col.g, col.b, 0.85))


func _draw_beacon(h: Dictionary, center: Vector2, radius: float, col: Color, pulse: float) -> void:
	var age: float = float(h.get("age", 0.0))
	var lifetime: float = maxf(0.1, float(h.get("lifetime", 16.0)))
	var inside: bool = bool(h.get("player_inside", false))
	var fade: float = clampf((lifetime - age) / 2.5, 0.35, 1.0)
	draw_arc(center, radius, 0.0, TAU, 44, Color(col.r, col.g, col.b, 0.52 * fade), 1.8, true)
	if _tex_beacon_lamp != null:
		draw_texture_rect(_tex_beacon_lamp, Rect2(center - Vector2(28.0, 28.0), Vector2(56.0, 56.0)), false, Color(1.0, 1.0, 1.0, fade * (0.90 + 0.10 * pulse)))
	var prog: float = float(h.get("capture_prog", 0.0))
	if prog > 0.0:
		var ratio: float = clampf(prog / maxf(0.01, float(h.get("capture_req", 1.8))), 0.0, 1.0)
		draw_arc(center, radius - 6.0, -PI * 0.5, -PI * 0.5 + TAU * ratio, 40, Color(1, 1, 1, 0.95), 4.5, true)


func _draw_fuel_barrel(h: Dictionary, center: Vector2, radius: float, col: Color, pulse: float) -> void:
	var armed: bool = bool(h.get("armed", false))
	# V49.2: 真实透明底暗锈红油桶贴图 prop_fuel_drum.png
	draw_arc(center, radius, 0.0, TAU, 36, Color(col.r, col.g, col.b, 0.32 + (0.32 * pulse if armed else 0.0)), 1.8 if armed else 1.2, true)
	if _tex_fuel_drum != null:
		draw_texture_rect(_tex_fuel_drum, Rect2(center - Vector2(28.0, 28.0), Vector2(56.0, 56.0)), false, Color(1.0, 0.90, 0.80, 1.0) if armed else Color.WHITE)
	else:
		draw_circle(center, 16.0, Color("#6e2c22"))


func _draw_searchlight(center: Vector2, radius: float, col: Color, pulse: float) -> void:
	draw_circle(center, radius, Color(col.r, col.g, col.b, 0.14 + pulse * 0.04))
	draw_arc(center, radius, 0.0, TAU, 48, Color(col.r, col.g, col.b, 0.72), 2.5, true)


func _draw_zone(h: Dictionary, center: Vector2, radius: float, col: Color, pulse: float) -> void:
	var age: float = float(h.get("age", 0.0))
	var telegraph: float = maxf(0.01, float(h.get("telegraph", 1.5)))
	var phase: String = str(h.get("phase", "telegraph"))
	if phase == "telegraph":
		var prog: float = clampf(age / telegraph, 0.0, 1.0)
		draw_circle(center, radius * prog, Color(col.r, col.g, col.b, 0.16))
		draw_arc(center, radius, 0.0, TAU, 44, Color(col.r, col.g, col.b, 0.75), 2.5, true)
		return
	draw_circle(center, radius, Color(col.r, col.g, col.b, 0.11 + pulse * 0.04))
	draw_arc(center, radius, 0.0, TAU, 48, Color(col.r, col.g, col.b, 0.65), 2.2, true)


func _draw_pylon(h: Dictionary, center: Vector2, radius: float, col: Color, pulse: float) -> void:
	_draw_zone(h, center, radius, col, pulse)
	if _tex_emp_tower != null:
		draw_texture_rect(_tex_emp_tower, Rect2(center - Vector2(30.0, 30.0), Vector2(60.0, 60.0)), false, Color(1.0, 0.96, 0.90, 0.92 + 0.08 * pulse))
	else:
		draw_circle(center, 14.0 + pulse * 3.0, Color(col.r, col.g, col.b, 0.72))


func _draw_turret_zone(h: Dictionary, center: Vector2, radius: float, col: Color, pulse: float) -> void:
	var captured: bool = bool(h.get("captured", false))
	draw_circle(center, radius, Color(col.r, col.g, col.b, (0.10 if captured else 0.06) + pulse * 0.025))
	draw_arc(center, radius, 0.0, TAU, 44, Color(col.r, col.g, col.b, 0.72 if captured else 0.50), 2.4 if captured else 1.8, true)
	if _tex_turret_base != null:
		draw_texture_rect(_tex_turret_base, Rect2(center - Vector2(28.0, 28.0), Vector2(56.0, 56.0)), false, Color.WHITE if captured else Color(0.82, 0.78, 0.72, 0.92))
	else:
		draw_circle(center, 12.0, Color("#f0e8d8") if captured else col)
