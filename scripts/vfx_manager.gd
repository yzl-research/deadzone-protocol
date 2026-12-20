class_name VfxManager
extends Node2D

const MAX_BLOOD_DECALS: int = 160
const MAX_PARTICLES: int = 280
const MAX_FLOAT_TEXTS: int = 48
const MAX_RINGS: int = 24
const MAX_ARCS: int = 36
const MAX_TRAILS: int = 48
const MAX_CRESCENTS: int = 20
const MAX_RUNES: int = 12
const MAX_SKY_STRIKES: int = 10
const MAX_DRAGON_BEAMS: int = 8

var _decals: Array[Dictionary] = []
var _particles: Array[Dictionary] = []
var _arcs: Array[Dictionary] = []
var _tex_exp_ring: Texture2D
var _tex_plasma_arc: Texture2D
var _tex_spark_soft: Texture2D
var _rings: Array[Dictionary] = []
var _trails: Array[Dictionary] = []
var _crescents: Array[Dictionary] = []
var _runes: Array[Dictionary] = []
var _sky_strikes: Array[Dictionary] = []
var _dragon_beams: Array[Dictionary] = []
var _float_pool: Array[Label] = []
var _float_active: Array[Dictionary] = []
var _flash_lights: Array[Dictionary] = []
var _glow_tex: Texture2D

var _trauma: float = 0.0
var _shake_time: float = 0.0
var _shake_phase_x: float = 0.0
var _shake_phase_y: float = 1.7
var _last_shake_ms: int = 0
var _hitstop_active: bool = false
var _camera: Camera2D = null
var _ground_layer: Node2D = null
var _ground_dirty: bool = false
var _fg_dirty: bool = false
var _biome_id: String = "wasteland"
var _ambient_motes: Array[Dictionary] = []
var _ambient_color: Color = Color(0.85, 0.72, 0.45, 0.30)
var _pulse_layer: CanvasLayer = null
var _pulse_rect: ColorRect = null
var _pulse_tween: Tween = null
var _last_pulse_ms: int = 0

func _ready() -> void:
	_tex_exp_ring = load("res://assets/vfx/vfx_explosion_ring.png") as Texture2D
	_tex_plasma_arc = load("res://assets/vfx/vfx_plasma_arc.png") as Texture2D
	_tex_spark_soft = load("res://assets/vfx/vfx_spark_soft.png") as Texture2D
	z_index = 18
	_ground_layer = Node2D.new()
	_ground_layer.z_as_relative = false
	_ground_layer.z_index = -5
	_ground_layer.draw.connect(_draw_ground)
	add_child(_ground_layer)
	_glow_tex = load("res://assets/lights/radial_glow.png") as Texture2D

	for i: int in range(MAX_FLOAT_TEXTS):
		var lbl: Label = Label.new()
		lbl.visible = false
		lbl.z_index = 40
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.add_theme_constant_override("outline_size", 4)
		lbl.add_theme_color_override("font_outline_color", Color(0.04, 0.05, 0.08, 0.95))
		add_child(lbl)
		_float_pool.append(lbl)

	_pulse_layer = CanvasLayer.new()
	_pulse_layer.layer = 8
	_pulse_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_pulse_layer)
	_pulse_rect = ColorRect.new()
	_pulse_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_pulse_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pulse_rect.color = Color(1.0, 1.0, 1.0, 0.0)
	_pulse_rect.visible = false
	_pulse_layer.add_child(_pulse_rect)

	for i: int in range(5):
		var pl: PointLight2D = PointLight2D.new()
		pl.texture = _glow_tex
		pl.energy = 0.0
		pl.visible = false
		add_child(pl)
		_flash_lights.append({"node": pl, "life": 0.0, "max_life": 0.15, "peak": 1.6})

func bind_camera(cam: Camera2D) -> void:
	_camera = cam

func add_trauma(amount: float, force: bool = false) -> void:
	if not SaveManager.shake_enabled:
		return
	var now: int = Time.get_ticks_msec()
	if not force and (now - _last_shake_ms) < 250:
		return
	_last_shake_ms = now
	_trauma = minf(0.85, maxf(_trauma, amount))
	_shake_phase_x = randf_range(0.0, TAU)
	_shake_phase_y = randf_range(0.0, TAU)

func trigger_haptic(duration_ms: int = 20) -> void:
	if SaveManager.haptics_enabled:
		Input.vibrate_handheld(duration_ms)

func spawn_hit_slash(pos: Vector2, dir: Vector2, col: Color = Color("#fff4c2")) -> void:
	var d: Vector2 = dir.normalized() if dir.length_squared() > 0.01 else Vector2.RIGHT
	var perp: Vector2 = Vector2(-d.y, d.x)
	var pts: PackedVector2Array = PackedVector2Array([pos - d * 14.0 + perp * 6.0, pos + d * 18.0 - perp * 6.0])
	if _arcs.size() >= MAX_ARCS:
		_arcs.remove_at(0)
	_arcs.append({"points": pts, "thick": true, "life": 0.11, "max_life": 0.11})
	spawn_sparks(pos, col, 6)

func trigger_hitstop(duration_sec: float = 0.042) -> void:
	if _hitstop_active or get_tree().paused:
		return
	_hitstop_active = true
	Engine.time_scale = 0.08
	var timer: SceneTreeTimer = get_tree().create_timer(duration_sec, true, false, true)
	timer.timeout.connect(_end_hitstop)

func _end_hitstop() -> void:
	Engine.time_scale = 1.0
	_hitstop_active = false

func trigger_boss_kill_slowmo(duration_sec: float = 0.18) -> void:
	if get_tree() == null or get_tree().paused:
		return
	_hitstop_active = true
	Engine.time_scale = 0.15
	var timer: SceneTreeTimer = get_tree().create_timer(duration_sec, true, false, true)
	timer.timeout.connect(_end_hitstop)

func spawn_boss_kill_fountain(pos: Vector2) -> void:
	spawn_ring(pos, 180.0, Color("#ffd43b"), 0.36)
	spawn_ring(pos, 290.0, Color("#ff3358"), 0.52)
	spawn_ring(pos, 400.0, Color("#ffffff"), 0.65)
	spawn_blood_burst(pos, Vector2.UP, 28, true)
	spawn_sparks(pos, Color("#ffd43b"), 18)

func _exit_tree() -> void:
	Engine.time_scale = 1.0
	_hitstop_active = false

func spawn_foot_dust(pos: Vector2, move_dir: Vector2) -> void:
	if _particles.size() >= MAX_PARTICLES:
		_particles.remove_at(0)
	var back: Vector2 = -move_dir * randf_range(18.0, 48.0) + Vector2(randf_range(-16.0, 16.0), randf_range(-10.0, 10.0))
	_particles.append({
		"pos": pos + Vector2(randf_range(-6.0, 6.0), 22.0),
		"vel": back,
		"size": randf_range(3.0, 5.5),
		"color": Color(0.62, 0.58, 0.52, 0.55),
		"life": 0.24,
		"max_life": 0.24,
		"drag": 6.0
	})

func spawn_blood_burst(pos: Vector2, hit_dir: Vector2, count: int = 8, is_kill: bool = false) -> void:
	var base_ang: float = hit_dir.angle()
	for i: int in range(count):
		if _particles.size() >= MAX_PARTICLES:
			_particles.remove_at(0)
		var spread: float = 1.6 if is_kill else 0.75
		var ang: float = base_ang + randf_range(-spread, spread)
		var spd: float = randf_range(90.0, 260.0 if is_kill else 190.0)
		var col: Color = Color("#c0292b") if randf() < 0.7 else Color("#6e1015")
		_particles.append({
			"pos": pos + Vector2(randf_range(-5.0, 5.0), randf_range(-5.0, 5.0)),
			"vel": Vector2.from_angle(ang) * spd,
			"size": randf_range(3.0, 6.5 if is_kill else 4.5),
			"color": col,
			"life": randf_range(0.18, 0.36),
			"max_life": 0.36,
			"drag": 6.5
		})
	if is_kill:
		if _decals.size() >= MAX_BLOOD_DECALS:
			_decals.remove_at(0)
		_decals.append({
			"pos": pos + Vector2(randf_range(-8.0, 8.0), randf_range(6.0, 16.0)),
			"rx": randf_range(12.0, 22.0),
			"ry": randf_range(6.0, 11.0),
			"life": 12.0,
			"max_life": 12.0
		})

func spawn_sparks(pos: Vector2, color: Color, count: int = 6) -> void:
	for i: int in range(count):
		if _particles.size() >= MAX_PARTICLES:
			_particles.remove_at(0)
		var ang: float = randf() * TAU
		var spd: float = randf_range(80.0, 220.0)
		_particles.append({
			"pos": pos,
			"vel": Vector2.from_angle(ang) * spd,
			"size": randf_range(2.5, 4.5),
			"color": color,
			"life": randf_range(0.12, 0.24),
			"max_life": 0.24,
			"drag": 8.0
		})

func spawn_ring(pos: Vector2, radius: float, color: Color, duration: float = 0.28, is_explosion: bool = false) -> void:
	if _rings.size() >= MAX_RINGS:
		_rings.remove_at(0)
	_rings.append({
		"pos": pos,
		"radius": 14.0,
		"target_radius": radius,
		"color": color,
		"life": duration,
		"max_life": duration,
		"is_explosion": is_explosion
	})

func spawn_explosion(pos: Vector2, radius: float) -> void:
	spawn_ring(pos, radius, Color("#ff7f2a"), 0.20, true)
	spawn_sparks(pos, Color("#ffcc4d"), 16)
	spawn_sparks(pos, Color("#ff5722"), 12)
	spawn_flash_light(pos, Color("#ff8a2b"), 2.4, 2.8, 0.24)

func spawn_energy_trail(pos: Vector2, vel: Vector2, color: Color, width: float = 5.0, life: float = 0.22) -> void:
	if _trails.size() >= MAX_TRAILS:
		_trails.remove_at(0)
	var dir: Vector2 = vel.normalized() if vel.length_squared() > 1.0 else Vector2.RIGHT
	_trails.append({
		"p0": pos - dir * 24.0,
		"p1": pos + dir * 8.0,
		"color": color,
		"width": width,
		"life": life,
		"max_life": life
	})

func spawn_crescent_afterimage(pos: Vector2, angle: float, radius: float, color: Color) -> void:
	if _crescents.size() >= MAX_CRESCENTS:
		_crescents.remove_at(0)
	_crescents.append({
		"pos": pos,
		"angle": angle,
		"radius": radius,
		"color": color,
		"life": 0.26,
		"max_life": 0.26
	})

func spawn_ground_rune(pos: Vector2, radius: float, color: Color, duration: float = 0.85) -> void:
	if _runes.size() >= MAX_RUNES:
		_runes.remove_at(0)
	_runes.append({
		"pos": pos,
		"radius": radius,
		"color": color,
		"rot": randf_range(0.0, TAU),
		"life": duration,
		"max_life": duration
	})

func spawn_sky_strike(pos: Vector2, color: Color, radius: float = 64.0) -> void:
	if _sky_strikes.size() >= MAX_SKY_STRIKES:
		_sky_strikes.remove_at(0)
	_sky_strikes.append({
		"pos": pos,
		"color": color,
		"radius": radius,
		"life": 0.30,
		"max_life": 0.30
	})
	spawn_ring(pos, radius, color, 0.28, false)
	spawn_sparks(pos, color, 12)
	spawn_flash_light(pos, color, 2.4, 2.6, 0.22)

func spawn_dragon_beam(start_pos: Vector2, angle: float, length: float, color: Color) -> void:
	if _dragon_beams.size() >= MAX_DRAGON_BEAMS:
		_dragon_beams.remove_at(0)
	_dragon_beams.append({
		"pos": start_pos,
		"angle": angle,
		"length": length,
		"color": color,
		"life": 0.34,
		"max_life": 0.34
	})
	var tip: Vector2 = start_pos + Vector2.from_angle(angle) * (length * 0.72)
	spawn_sparks(tip, color, 14)
	spawn_flash_light(start_pos + Vector2.from_angle(angle) * 60.0, color, 2.5, 2.8, 0.24)

func spawn_lightning_arc(points: PackedVector2Array, thick: bool = false) -> void:
	if points.size() < 2:
		return
	if _arcs.size() >= MAX_ARCS:
		_arcs.remove_at(0)
	_arcs.append({
		"points": points,
		"thick": thick,
		"life": 0.18,
		"max_life": 0.18
	})
	spawn_flash_light(points[points.size() - 1], Color("#70f0ff"), 2.2 if thick else 1.8, 2.4 if thick else 2.0, 0.15)

func spawn_flash_light(pos: Vector2, color: Color, energy: float, scale_val: float, duration: float) -> void:
	for slot: Dictionary in _flash_lights:
		if float(slot["life"]) <= 0.0:
			var pl: PointLight2D = slot["node"] as PointLight2D
			pl.global_position = pos
			pl.color = color
			pl.texture_scale = scale_val
			pl.energy = energy
			pl.visible = true
			slot["life"] = duration
			slot["max_life"] = duration
			slot["peak"] = energy
			return

func spawn_damage_number(pos: Vector2, amount: int, is_crit: bool = false, custom_color: Color = Color.WHITE) -> void:
	if SaveManager.damage_numbers_mode == 2:
		return
	if SaveManager.damage_numbers_mode == 1 and (not is_crit) and amount < 150:
		return
	if _float_pool.is_empty():
		return
	var lbl: Label = _float_pool.pop_back() as Label
	lbl.text = "%d!" % amount if is_crit else str(amount)
	lbl.add_theme_font_size_override("font_size", 24 if is_crit else 16)
	var col: Color = Color("#ffd43b") if is_crit else custom_color
	lbl.modulate = col
	lbl.scale = Vector2(1.45, 1.45) if is_crit else Vector2(1.12, 1.12)
	lbl.global_position = pos + Vector2(randf_range(-14.0, 14.0), -28.0)
	lbl.visible = true
	_float_active.append({
		"label": lbl,
		"vel": Vector2(randf_range(-28.0, 28.0), -86.0 if is_crit else -62.0),
		"life": 0.62 if is_crit else 0.46,
		"max_life": 0.62 if is_crit else 0.46
	})

func spawn_floating_text(pos: Vector2, text_str: String, color: Color, is_big: bool = false) -> void:
	if _float_pool.is_empty():
		return
	var lbl: Label = _float_pool.pop_back() as Label
	lbl.text = text_str
	lbl.add_theme_font_size_override("font_size", 24 if is_big else 18)
	lbl.modulate = color
	lbl.scale = Vector2(1.4, 1.4) if is_big else Vector2(1.12, 1.12)
	lbl.global_position = pos + Vector2(randf_range(-14.0, 14.0), -34.0)
	lbl.visible = true
	_float_active.append({
		"label": lbl,
		"vel": Vector2(randf_range(-20.0, 20.0), -78.0 if is_big else -58.0),
		"life": 0.72 if is_big else 0.56,
		"max_life": 0.72 if is_big else 0.56
	})

func _process(delta: float) -> void:
	if is_instance_valid(_camera):
		if _trauma > 0.0 and SaveManager.shake_enabled:
			_shake_time += delta
			var shake_mag: float = 10.0 * _trauma * _trauma
			_camera.offset = Vector2(
				sin(_shake_time * 38.0 + _shake_phase_x) * shake_mag,
				cos(_shake_time * 31.0 + _shake_phase_y) * shake_mag * 0.85
			)
			_trauma = maxf(0.0, _trauma - delta * 3.6)
		else:
			_trauma = 0.0
			_camera.offset = Vector2.ZERO

	var di: int = _decals.size() - 1
	while di >= 0:
		var d: Dictionary = _decals[di]
		var life: float = float(d["life"]) - delta
		d["life"] = life
		if life <= 0.0:
			_decals.remove_at(di)
		di -= 1

	_step_ambient_motes(delta)
	var pi: int = _particles.size() - 1
	while pi >= 0:
		var p: Dictionary = _particles[pi]
		var life: float = float(p["life"]) - delta
		p["life"] = life
		if life <= 0.0:
			_particles.remove_at(pi)
		else:
			var vel: Vector2 = p["vel"] as Vector2
			p["pos"] = (p["pos"] as Vector2) + vel * delta
			p["vel"] = vel.lerp(Vector2.ZERO, minf(1.0, delta * float(p["drag"])))
		pi -= 1

	var ri: int = _rings.size() - 1
	while ri >= 0:
		var r: Dictionary = _rings[ri]
		var life: float = float(r["life"]) - delta
		r["life"] = life
		if life <= 0.0:
			_rings.remove_at(ri)
		else:
			var t: float = 1.0 - (life / maxf(0.001, float(r["max_life"])))
			r["radius"] = lerpf(14.0, float(r["target_radius"]), t)
		ri -= 1

	var ai: int = _arcs.size() - 1
	while ai >= 0:
		var a: Dictionary = _arcs[ai]
		var life: float = float(a["life"]) - delta
		a["life"] = life
		if life <= 0.0:
			_arcs.remove_at(ai)
		ai -= 1

	for slot: Dictionary in _flash_lights:
		var life: float = float(slot["life"])
		if life > 0.0:
			life -= delta
			slot["life"] = life
			var pl: PointLight2D = slot["node"] as PointLight2D
			if life <= 0.0:
				pl.energy = 0.0
				pl.visible = false
			else:
				pl.energy = float(slot["peak"]) * (life / float(slot["max_life"]))

	var fi: int = _float_active.size() - 1
	while fi >= 0:
		var item: Dictionary = _float_active[fi]
		var lbl: Label = item["label"] as Label
		var life: float = float(item["life"]) - delta
		item["life"] = life
		if life <= 0.0:
			lbl.visible = false
			_float_pool.append(lbl)
			_float_active.remove_at(fi)
		else:
			var vel: Vector2 = item["vel"] as Vector2
			lbl.global_position += vel * delta
			item["vel"] = Vector2(vel.x * 0.94, vel.y + 120.0 * delta)
			lbl.scale = lbl.scale.lerp(Vector2.ONE, minf(1.0, delta * 12.0))
			var alpha: float = clampf(life / (float(item["max_life"]) * 0.45), 0.0, 1.0)
			lbl.modulate.a = alpha
		fi -= 1

	var ti: int = _trails.size() - 1
	while ti >= 0:
		var tr: Dictionary = _trails[ti]
		tr["life"] = float(tr["life"]) - delta
		if float(tr["life"]) <= 0.0:
			_trails.remove_at(ti)
		ti -= 1

	var ci: int = _crescents.size() - 1
	while ci >= 0:
		var cr: Dictionary = _crescents[ci]
		cr["life"] = float(cr["life"]) - delta
		if float(cr["life"]) <= 0.0:
			_crescents.remove_at(ci)
		ci -= 1

	var rni: int = _runes.size() - 1
	while rni >= 0:
		var rn: Dictionary = _runes[rni]
		rn["life"] = float(rn["life"]) - delta
		rn["rot"] = float(rn["rot"]) + delta * 1.8
		if float(rn["life"]) <= 0.0:
			_runes.remove_at(rni)
		rni -= 1

	var ski: int = _sky_strikes.size() - 1
	while ski >= 0:
		var sk: Dictionary = _sky_strikes[ski]
		sk["life"] = float(sk["life"]) - delta
		if float(sk["life"]) <= 0.0:
			_sky_strikes.remove_at(ski)
		ski -= 1

	var dbi: int = _dragon_beams.size() - 1
	while dbi >= 0:
		var db: Dictionary = _dragon_beams[dbi]
		db["life"] = float(db["life"]) - delta
		if float(db["life"]) <= 0.0:
			_dragon_beams.remove_at(dbi)
		dbi -= 1

	if _ground_layer != null:
		var has_ground: bool = not _decals.is_empty() or not _rings.is_empty() or not _runes.is_empty()
		if has_ground:
			_ground_layer.queue_redraw()
			_ground_dirty = true
		elif _ground_dirty:
			_ground_layer.queue_redraw()
			_ground_dirty = false
	var has_fg: bool = not _arcs.is_empty() or not _particles.is_empty() or not _trails.is_empty() or not _crescents.is_empty() or not _sky_strikes.is_empty() or not _dragon_beams.is_empty()
	if has_fg:
		queue_redraw()
		_fg_dirty = true
	elif _fg_dirty:
		queue_redraw()
		_fg_dirty = false

func _draw_ground() -> void:
	for d: Dictionary in _decals:
		var alpha: float = clampf(float(d["life"]) / 3.0, 0.0, 1.0) * 0.45
		var pos: Vector2 = d["pos"] as Vector2
		var rx: float = float(d["rx"])
		_ground_layer.draw_circle(pos, rx * 0.55, Color(0.32, 0.03, 0.05, alpha))
		_ground_layer.draw_circle(pos + Vector2(rx * 0.32, 2.0), rx * 0.35, Color(0.24, 0.02, 0.04, alpha * 0.9))

	for r: Dictionary in _rings:
		var alpha: float = clampf(float(r["life"]) / float(r["max_life"]), 0.0, 1.0)
		var rpos: Vector2 = r["pos"] as Vector2
		var rad: float = float(r["radius"])
		if bool(r.get("is_explosion", false)) and _tex_exp_ring != null:
			var esz: float = rad * 2.0
			_ground_layer.draw_texture_rect(_tex_exp_ring, Rect2(rpos - Vector2(esz * 0.5, esz * 0.5), Vector2(esz, esz)), false, Color(1.0, 0.92, 0.80, alpha * 0.62))
		else:
			var col: Color = r["color"] as Color
			if _tex_exp_ring != null:
				var rsz: float = rad * 2.08
				_ground_layer.draw_texture_rect(_tex_exp_ring, Rect2(rpos - Vector2(rsz * 0.5, rsz * 0.5), Vector2(rsz, rsz)), false, Color(col.r, col.g, col.b, alpha * 0.42))
			else:
				_ground_layer.draw_circle(rpos, rad, Color(col.r, col.g, col.b, alpha * 0.10))
				_ground_layer.draw_circle(rpos, rad * 0.65, Color(col.r, col.g, col.b, alpha * 0.06))

	for rn: Dictionary in _runes:
		var alpha: float = clampf(float(rn["life"]) / maxf(0.01, float(rn["max_life"])), 0.0, 1.0)
		var rpos: Vector2 = rn["pos"] as Vector2
		var rad: float = float(rn["radius"])
		var col: Color = rn["color"] as Color
		var rot: float = float(rn["rot"])
		_ground_layer.draw_circle(rpos, rad, Color(col.r, col.g, col.b, alpha * 0.10))
		_ground_layer.draw_arc(rpos, rad, 0.0, TAU, 36, Color(col.r, col.g, col.b, alpha * 0.65), 2.6)
		_ground_layer.draw_arc(rpos, rad * 0.68, rot, rot + TAU * 0.78, 24, Color(1.0, 1.0, 1.0, alpha * 0.45), 1.8)
		var tri_pts: PackedVector2Array = PackedVector2Array()
		for k: int in range(4):
			var ka: float = rot + float(k % 3) * (TAU / 3.0)
			tri_pts.append(rpos + Vector2.from_angle(ka) * (rad * 0.92))
		_ground_layer.draw_polyline(tri_pts, Color(col.r, col.g, col.b, alpha * 0.50), 2.0)

func _draw() -> void:
	for m: Dictionary in _ambient_motes:
		var mp: Vector2 = m["pos"] as Vector2
		var ma: float = float(m["alpha"])
		var mc: Color = _ambient_color
		mc.a *= ma
		draw_circle(mp, float(m["size"]), mc)

	for a: Dictionary in _arcs:
		var pts: PackedVector2Array = a["points"] as PackedVector2Array
		var alpha: float = clampf(float(a["life"]) / float(a["max_life"]), 0.0, 1.0)
		var thick_b: bool = bool(a["thick"])
		for idx: int in range(pts.size() - 1):
			var p0: Vector2 = pts[idx]
			var p1: Vector2 = pts[idx + 1]
			var diff: Vector2 = p1 - p0
			var seg_len: float = diff.length()
			if _tex_plasma_arc != null and seg_len > 8.0:
				var mid_p: Vector2 = (p0 + p1) * 0.5
				var band_h: float = 38.0 if thick_b else 24.0
				draw_set_transform(mid_p, diff.angle(), Vector2.ONE)
				draw_texture_rect(_tex_plasma_arc, Rect2(Vector2(-seg_len * 0.5, -band_h * 0.5), Vector2(seg_len, band_h)), false, Color(1.0, 1.0, 1.0, alpha))
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			else:
				var w_outer: float = 8.0 if thick_b else 5.0
				var mid: Vector2 = (p0 + p1) * 0.5 + Vector2(randf_range(-10.0, 10.0), randf_range(-10.0, 10.0))
				draw_line(p0, mid, Color(0.35, 0.95, 1.0, alpha), w_outer)
				draw_line(mid, p1, Color(0.35, 0.95, 1.0, alpha), w_outer)

	for p: Dictionary in _particles:
		var pos: Vector2 = p["pos"] as Vector2
		var life_r: float = clampf(float(p["life"]) / maxf(0.01, float(p["max_life"])), 0.0, 1.0)
		var sz: float = float(p["size"]) * (1.35 + life_r * 0.95)
		var base_c: Color = p["color"] as Color
		var ash_c: Color = Color(0.28, 0.24, 0.21, life_r * 0.72)
		var warm_c: Color = base_c.lerp(Color("#d99a3d"), 0.45)
		var col: Color = ash_c.lerp(warm_c, life_r)
		col.a = life_r * 0.90
		if _tex_spark_soft != null:
			draw_texture_rect(_tex_spark_soft, Rect2(pos - Vector2(sz * 0.5, sz * 0.5), Vector2(sz, sz)), false, col)
		else:
			draw_circle(pos, maxf(1.2, sz * 0.35), col)

	for tr: Dictionary in _trails:
		var alpha: float = clampf(float(tr["life"]) / maxf(0.01, float(tr["max_life"])), 0.0, 1.0)
		var tc: Color = tr["color"] as Color
		var w_tr: float = float(tr["width"]) * alpha
		draw_line(tr["p0"] as Vector2, tr["p1"] as Vector2, Color(tc.r, tc.g, tc.b, alpha * 0.55), w_tr * 1.8)
		draw_line(tr["p0"] as Vector2, tr["p1"] as Vector2, Color(1.0, 1.0, 1.0, alpha * 0.85), maxf(1.5, w_tr * 0.65))

	for cr: Dictionary in _crescents:
		var alpha: float = clampf(float(cr["life"]) / maxf(0.01, float(cr["max_life"])), 0.0, 1.0)
		var cpos: Vector2 = cr["pos"] as Vector2
		var ang: float = float(cr["angle"])
		var rad: float = float(cr["radius"]) * (1.0 + (1.0 - alpha) * 0.25)
		var cc: Color = cr["color"] as Color
		draw_arc(cpos, rad, ang - 0.95, ang + 0.95, 22, Color(cc.r, cc.g, cc.b, alpha * 0.80), 9.0 * alpha + 2.0)
		draw_arc(cpos, rad * 0.94, ang - 0.80, ang + 0.80, 18, Color(1.0, 1.0, 1.0, alpha * 0.85), 3.2 * alpha + 1.0)

	for sk: Dictionary in _sky_strikes:
		var alpha: float = clampf(float(sk["life"]) / maxf(0.01, float(sk["max_life"])), 0.0, 1.0)
		var spos: Vector2 = sk["pos"] as Vector2
		var sc: Color = sk["color"] as Color
		var w_beam: float = (float(sk["radius"]) * 0.42) * alpha + 4.0
		draw_line(spos + Vector2(0.0, -560.0), spos, Color(sc.r, sc.g, sc.b, alpha * 0.55), w_beam * 1.9)
		draw_line(spos + Vector2(0.0, -560.0), spos, Color(1.0, 1.0, 1.0, alpha * 0.78), w_beam * 0.48)
		draw_circle(spos, w_beam * 1.1, Color(sc.r, sc.g, sc.b, alpha * 0.45))

	for db: Dictionary in _dragon_beams:
		var alpha: float = clampf(float(db["life"]) / maxf(0.01, float(db["max_life"])), 0.0, 1.0)
		var bpos: Vector2 = db["pos"] as Vector2
		var bang: float = float(db["angle"])
		var blen: float = float(db["length"])
		var bc: Color = db["color"] as Color
		var bdir: Vector2 = Vector2.from_angle(bang)
		var perp: Vector2 = Vector2(-bdir.y, bdir.x)
		var tip_p: Vector2 = bpos + bdir * blen
		var cone: PackedVector2Array = PackedVector2Array([
			bpos - perp * 10.0,
			tip_p - perp * (44.0 * alpha + 12.0),
			tip_p + perp * (44.0 * alpha + 12.0),
			bpos + perp * 10.0
		])
		draw_colored_polygon(cone, Color(bc.r, bc.g, bc.b, alpha * 0.48))
		draw_line(bpos, tip_p, Color(1.0, 0.96, 0.78, alpha * 0.76), 12.0 * alpha + 3.0)

func trigger_evolution_impact(pos: Vector2) -> void:
	trigger_hitstop(0.055)
	add_trauma(0.45, true)
	trigger_haptic(35)
	spawn_ring(pos, 260.0, Color("#ffd43b"), 0.45)
	spawn_ring(pos, 165.0, Color("#ffffff"), 0.28)
	spawn_sparks(pos, Color("#ffd43b"), 14)
	spawn_flash_light(pos, Color("#ffd43b"), 2.4, 2.5, 0.24)

func trigger_synergy_impact(pos: Vector2) -> void:
	trigger_hitstop(0.065)
	add_trauma(0.52, true)
	trigger_haptic(45)
	spawn_ring(pos, 310.0, Color("#29e3ff"), 0.52)
	spawn_ring(pos, 210.0, Color("#ffd43b"), 0.36)
	spawn_sparks(pos, Color("#29e3ff"), 18)
	spawn_flash_light(pos, Color("#29e3ff"), 2.8, 2.8, 0.28)

func set_biome_atmosphere(biome_id: String) -> void:
	_biome_id = biome_id
	match biome_id:
		"toxic":
			_ambient_color = Color(0.32, 0.96, 0.48, 0.34)
		"ice_lab":
			_ambient_color = Color(0.45, 0.88, 1.0, 0.36)
		"crimson_core":
			_ambient_color = Color(1.0, 0.32, 0.42, 0.36)
		_:
			_ambient_color = Color(0.92, 0.78, 0.48, 0.28)
	_ambient_motes.clear()
	var center: Vector2 = _camera.global_position if is_instance_valid(_camera) else Vector2.ZERO
	for i: int in range(18):
		_ambient_motes.append({
			"pos": center + Vector2(randf_range(-420.0, 420.0), randf_range(-680.0, 680.0)),
			"vel": Vector2(randf_range(-18.0, 18.0), randf_range(-26.0, -8.0)),
			"size": randf_range(2.2, 4.4),
			"alpha": randf_range(0.45, 1.0)
		})

func _step_ambient_motes(delta: float) -> void:
	if _ambient_motes.is_empty():
		return
	var center: Vector2 = _camera.global_position if is_instance_valid(_camera) else Vector2.ZERO
	for m: Dictionary in _ambient_motes:
		var p: Vector2 = (m["pos"] as Vector2) + (m["vel"] as Vector2) * delta
		if p.x < center.x - 460.0:
			p.x = center.x + 460.0
		elif p.x > center.x + 460.0:
			p.x = center.x - 460.0
		if p.y < center.y - 720.0:
			p.y = center.y + 720.0
		elif p.y > center.y + 720.0:
			p.y = center.y - 720.0
		m["pos"] = p
	_fg_dirty = true

func trigger_screen_pulse(col: Color, peak_alpha: float = 0.20, dur: float = 0.35) -> void:
	if _pulse_rect == null or not SaveManager.flash_enabled:
		return
	var now: int = Time.get_ticks_msec()
	if now - _last_pulse_ms < 350:
		return
	_last_pulse_ms = now
	if _pulse_tween != null and _pulse_tween.is_valid():
		_pulse_tween.kill()
	_pulse_rect.color = Color(col.r, col.g, col.b, clampf(peak_alpha, 0.05, 0.32))
	_pulse_rect.visible = true
	_pulse_tween = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_pulse_tween.tween_property(_pulse_rect, "color:a", 0.0, maxf(0.15, dur)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_pulse_tween.tween_callback(func() -> void:
		if is_instance_valid(_pulse_rect):
			_pulse_rect.visible = false
	)

func trigger_stagger_break(pos: Vector2) -> void:
	trigger_hitstop(0.05)
	add_trauma(0.44, true)
	trigger_haptic(38)
	spawn_ring(pos, 260.0, Color("#29e3ff"), 0.42)
	spawn_sparks(pos, Color("#ffd43b"), 16)
	trigger_screen_pulse(Color("#29e3ff"), 0.18, 0.32)
