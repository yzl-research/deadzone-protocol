class_name AttackBehavior
extends RefCounted

var slash_arcs: Array[Dictionary] = []
var spell_pulses: Array[Dictionary] = []
var _tex_slash: Texture2D = null
var _tex_spell: Texture2D = null

func ensure_textures() -> void:
	if _tex_slash == null and ResourceLoader.exists("res://assets/vfx/vfx_melee_slash.png"):
		_tex_slash = load("res://assets/vfx/vfx_melee_slash.png") as Texture2D
	if _tex_spell == null and ResourceLoader.exists("res://assets/vfx/vfx_spell_pulse.png"):
		_tex_spell = load("res://assets/vfx/vfx_spell_pulse.png") as Texture2D

func spawn_slash_arc(origin: Vector2, dir: Vector2, radius: float, color: Color, is_super: bool) -> void:
	ensure_textures()
	if slash_arcs.size() >= 20:
		slash_arcs.remove_at(0)
	slash_arcs.append({
		"pos": origin,
		"angle": dir.angle(),
		"radius": radius,
		"color": color,
		"super": is_super,
		"life": 0.22 if is_super else 0.16,
		"max_life": 0.22 if is_super else 0.16
	})

func spawn_spell_pulse(origin: Vector2, radius: float, color: Color, is_super: bool) -> void:
	ensure_textures()
	if spell_pulses.size() >= 16:
		spell_pulses.remove_at(0)
	spell_pulses.append({
		"pos": origin,
		"radius": radius,
		"color": color,
		"super": is_super,
		"life": 0.34 if is_super else 0.26,
		"max_life": 0.34 if is_super else 0.26
	})

func step_vfx(delta: float) -> void:
	var i: int = slash_arcs.size() - 1
	while i >= 0:
		slash_arcs[i]["life"] = float(slash_arcs[i]["life"]) - delta
		if float(slash_arcs[i]["life"]) <= 0.0:
			slash_arcs.remove_at(i)
		i -= 1
	var j: int = spell_pulses.size() - 1
	while j >= 0:
		spell_pulses[j]["life"] = float(spell_pulses[j]["life"]) - delta
		if float(spell_pulses[j]["life"]) <= 0.0:
			spell_pulses.remove_at(j)
		j -= 1

func draw_vfx(canvas: CanvasItem) -> void:
	if canvas == null:
		return
	ensure_textures()
	for s: Dictionary in slash_arcs:
		var u: float = clampf(float(s["life"]) / float(s["max_life"]), 0.0, 1.0)
		var pos: Vector2 = s["pos"] as Vector2
		var ang: float = float(s["angle"])
		var rad: float = float(s["radius"]) * (1.05 - u * 0.15)
		var col: Color = s["color"] as Color
		col.a = u * (0.92 if bool(s["super"]) else 0.78)
		if _tex_slash != null:
			canvas.draw_set_transform(pos + Vector2.from_angle(ang) * (rad * 0.28), ang, Vector2.ONE)
			canvas.draw_texture_rect(_tex_slash, Rect2(Vector2(-rad * 0.65, -rad * 0.65), Vector2(rad * 1.3, rad * 1.3)), false, col)
			canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		else:
			canvas.draw_arc(pos, rad * 0.75, ang - 1.1, ang + 1.1, 16, col, 6.0 * u)

	for p: Dictionary in spell_pulses:
		var u2: float = clampf(float(p["life"]) / float(p["max_life"]), 0.0, 1.0)
		var pos2: Vector2 = p["pos"] as Vector2
		var rad2: float = float(p["radius"]) * (1.0 - u2 * 0.45)
		var col2: Color = p["color"] as Color
		col2.a = u2 * 0.72
		if _tex_spell != null:
			canvas.draw_set_transform(pos2, (1.0 - u2) * 1.2, Vector2.ONE)
			canvas.draw_texture_rect(_tex_spell, Rect2(Vector2(-rad2, -rad2), Vector2(rad2 * 2.0, rad2 * 2.0)), false, col2)
			canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		else:
			canvas.draw_arc(pos2, rad2, 0.0, TAU, 24, col2, 3.0)

func clear_vfx() -> void:
	slash_arcs.clear()
	spell_pulses.clear()
