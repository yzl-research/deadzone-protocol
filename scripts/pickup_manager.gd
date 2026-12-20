class_name PickupManager
extends Node2D

signal xp_collected(amount: int)
signal heal_collected(amount: float)
signal magnet_collected
signal serum_collected

const MAX_GEMS: int = 160

var player: SurvivorPlayer = null
var active_biome_id: String = "highway"
var pickup_radius: float = 132.0
var _items: Array[Dictionary] = []
var _tex_xp_b: Texture2D
var _tex_xp_p: Texture2D
var _tex_xp_g: Texture2D
var _tex_med: Texture2D
var _tex_mag: Texture2D
var _tex_serum: Texture2D
var _tex_aura_serum: Texture2D
var _tex_aura_medkit: Texture2D
var _tex_aura_magnet: Texture2D
var _xp_pitch_streak: float = 0.0
var _streak_decay_timer: float = 0.0

func _ready() -> void:
	_tex_xp_b = load("res://assets/sprites/pickup_xp_blue.png") as Texture2D
	_tex_xp_p = load("res://assets/sprites/pickup_xp_purple.png") as Texture2D
	_tex_xp_g = load("res://assets/sprites/pickup_xp_gold.png") as Texture2D
	_tex_med = load("res://assets/sprites/pickup_medkit.png") as Texture2D
	_tex_mag = load("res://assets/sprites/pickup_magnet.png") as Texture2D
	_tex_serum = load("res://assets/sprites/pickup_serum.png") as Texture2D
	_tex_aura_serum = load("res://assets/sprites/props/prop_aura_serum.png") as Texture2D
	_tex_aura_medkit = load("res://assets/sprites/props/prop_aura_medkit.png") as Texture2D
	_tex_aura_magnet = load("res://assets/sprites/props/prop_aura_magnet.png") as Texture2D
	z_index = 6

func spawn_xp(pos: Vector2, value: int) -> void:
	if _items.size() >= MAX_GEMS:
		for i: int in range(_items.size() - 1, -1, -1):
			var it: Dictionary = _items[i]
			if str(it["kind"]) == "xp":
				it["value"] = int(it["value"]) + value
				return
	var xp_pos: Vector2 = StageBiomeSystem.clamp_to_bounds(active_biome_id, pos + Vector2(randf_range(-10.0, 10.0), randf_range(-10.0, 10.0)), 48.0)
	_items.append({
		"kind": "xp",
		"pos": xp_pos,
		"value": value,
		"magnetized": false,
		"speed": 0.0,
		"bob": randf() * TAU
	})

func spawn_serum(pos: Vector2) -> void:
	spawn_supply(pos, "serum")

func spawn_supply(pos: Vector2, kind: String) -> void:
	var clamped_pos: Vector2 = StageBiomeSystem.clamp_to_bounds(active_biome_id, pos, 56.0)
	_items.append({
		"kind": kind,
		"pos": clamped_pos,
		"value": 32 if kind == "heal" else 1,
		"magnetized": false,
		"speed": 0.0,
		"bob": randf() * TAU
	})

func clamp_all_active() -> void:
	for item: Dictionary in _items:
		if not bool(item.get("magnetized", false)):
			var m: float = 48.0 if str(item.get("kind", "")) == "xp" else 56.0
			item["pos"] = StageBiomeSystem.clamp_to_bounds(active_biome_id, item["pos"] as Vector2, m)

func count_kind(target_kind: String) -> int:
	var c: int = 0
	for item: Dictionary in _items:
		if str(item["kind"]) == target_kind:
			c += 1
	return c

func find_nearest_kind_pos(origin: Vector2, target_kind: String) -> Vector2:
	var best_pos: Vector2 = Vector2.INF
	var best_d2: float = 1e18
	for item: Dictionary in _items:
		if str(item["kind"]) != target_kind:
			continue
		var ip: Vector2 = item["pos"] as Vector2
		var d2: float = origin.distance_squared_to(ip)
		if d2 < best_d2:
			best_d2 = d2
			best_pos = ip
	return best_pos

func trigger_global_magnet() -> void:
	for item: Dictionary in _items:
		if str(item["kind"]) == "xp":
			item["magnetized"] = true
			item["speed"] = maxf(float(item["speed"]), 240.0)

func pull_nearby_xp(center: Vector2, rad: float) -> void:
	var r_sq: float = rad * rad
	for item: Dictionary in _items:
		if str(item["kind"]) == "xp":
			var ip: Vector2 = item["pos"] as Vector2
			if ip.distance_squared_to(center) <= r_sq:
				item["magnetized"] = true
				item["speed"] = maxf(float(item["speed"]), 260.0)

func _process(delta: float) -> void:
	if player == null:
		return
	if _streak_decay_timer > 0.0:
		_streak_decay_timer -= delta
	else:
		_xp_pitch_streak = maxf(0.0, _xp_pitch_streak - delta * 0.8)

	var ppos: Vector2 = player.global_position
	var eff_r: float = pickup_radius
	var c_id: String = SaveManager.equipped_chip
	if c_id == "w_mag":
		eff_r *= 1.35
	elif c_id == "o_xp_mag":
		eff_r *= 1.80
	var p_mult: float = float(SaveManager.get_equipped_pet_def().get("pickup_mult", 0.0))
	if p_mult > 0.0:
		eff_r *= (1.0 + p_mult)
	var pull_sq: float = eff_r * eff_r
	var i: int = _items.size() - 1
	while i >= 0:
		var item: Dictionary = _items[i]
		var pos: Vector2 = item["pos"] as Vector2
		item["bob"] = float(item["bob"]) + delta * 5.0
		var to_p: Vector2 = ppos - pos
		var dist_sq: float = to_p.length_squared()
		var mag: bool = bool(item["magnetized"])
		if not mag:
			var safe_m: float = 48.0 if str(item["kind"]) == "xp" else 56.0
			var safe_p: Vector2 = StageBiomeSystem.clamp_to_bounds(active_biome_id, pos, safe_m)
			if safe_p != pos:
				pos = safe_p
				item["pos"] = pos
				to_p = ppos - pos
				dist_sq = to_p.length_squared()
		if not mag and dist_sq <= pull_sq:
			mag = true
			item["magnetized"] = true
			item["speed"] = 190.0
		if mag:
			var spd: float = minf(720.0, float(item["speed"]) + delta * 1020.0)
			item["speed"] = spd
			var dist: float = sqrt(maxf(dist_sq, 0.001))
			pos += (to_p / dist) * spd * delta
			item["pos"] = pos
			if dist < 24.0:
				var kind: String = str(item["kind"])
				if kind == "xp":
					_xp_pitch_streak = minf(0.55, _xp_pitch_streak + 0.03)
					_streak_decay_timer = 0.45
					AudioHub.play("xp", -11.0, 0.03, 30, 0.95 + _xp_pitch_streak)
					xp_collected.emit(int(item["value"]))
				elif kind == "heal":
					AudioHub.play("levelup", -9.0, 0.05, 80, 1.15)
					heal_collected.emit(float(item["value"]))
				elif kind == "magnet":
					AudioHub.play("zap", -7.0, 0.06, 80, 1.25)
					trigger_global_magnet()
					magnet_collected.emit()
				elif kind == "serum":
					AudioHub.play("levelup", -7.0, 0.04, 80, 1.25)
					serum_collected.emit()
				_items.remove_at(i)
		i -= 1
	queue_redraw()

func _draw() -> void:
	var now_s: float = float(Time.get_ticks_msec()) * 0.001
	for item: Dictionary in _items:
		var base_pos: Vector2 = item["pos"] as Vector2
		var bob_v: float = float(item["bob"])
		var pos: Vector2 = base_pos + Vector2(0.0, sin(bob_v) * 3.0)
		var kind: String = str(item["kind"])
		if kind == "xp":
			var val: int = int(item["value"])
			var tex: Texture2D = _tex_xp_g if val >= 40 else (_tex_xp_p if val >= 20 else _tex_xp_b)
			var xp_sz: float = 32.0 if val >= 40 else (28.0 if val >= 20 else 24.0)
			if tex != null:
				draw_circle(base_pos + Vector2(0.0, 8.0), 8.0, Color(0.0, 0.0, 0.0, 0.28))
				draw_texture_rect(tex, Rect2(pos - Vector2(xp_sz * 0.5, xp_sz * 0.5), Vector2(xp_sz, xp_sz)), false)
		elif kind == "serum":
			var pulse: float = 1.0 + sin(now_s * 4.2 + bob_v) * 0.06
			var a_sz: float = 62.0 * pulse
			if _tex_aura_serum != null:
				draw_texture_rect(_tex_aura_serum, Rect2(base_pos + Vector2(-a_sz * 0.5, 6.0 - a_sz * 0.5), Vector2(a_sz, a_sz)), false, Color(1.0, 1.0, 1.0, 0.78))
			draw_rect(Rect2(base_pos.x - 2.0, base_pos.y - 96.0, 4.0, 96.0), Color(0.56, 0.72, 0.72, 0.12), true)
			if _tex_serum != null:
				draw_texture_rect(_tex_serum, Rect2(pos - Vector2(21.0, 21.0), Vector2(42.0, 42.0)), false)
		elif kind == "heal":
			var p_h: float = 1.0 + sin(now_s * 4.0 + bob_v) * 0.05
			var h_sz: float = 54.0 * p_h
			if _tex_aura_medkit != null:
				draw_texture_rect(_tex_aura_medkit, Rect2(base_pos + Vector2(-h_sz * 0.5, 6.0 - h_sz * 0.5), Vector2(h_sz, h_sz)), false, Color(1.0, 1.0, 1.0, 0.76))
			if _tex_med != null:
				draw_texture_rect(_tex_med, Rect2(pos - Vector2(19.0, 19.0), Vector2(38.0, 38.0)), false)
		elif kind == "magnet":
			var p_m: float = 1.0 + sin(now_s * 4.4 + bob_v) * 0.05
			var m_sz: float = 54.0 * p_m
			if _tex_aura_magnet != null:
				draw_texture_rect(_tex_aura_magnet, Rect2(base_pos + Vector2(-m_sz * 0.5, 6.0 - m_sz * 0.5), Vector2(m_sz, m_sz)), false, Color(1.0, 1.0, 1.0, 0.78))
			if _tex_mag != null:
				draw_texture_rect(_tex_mag, Rect2(pos - Vector2(19.0, 19.0), Vector2(38.0, 38.0)), false)
