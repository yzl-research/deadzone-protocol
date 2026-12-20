class_name ZombieUnit
extends Node2D

const HIT_FLASH_SHADER: Shader = preload("res://shaders/hit_flash.gdshader")

signal killed(unit: ZombieUnit, xp_val: int, is_elite: bool, is_boss: bool, was_burning: bool, was_frozen: bool, was_crit: bool)
signal acid_shot_fired(origin: Vector2, dir: Vector2, spd: float, dmg: float)
signal summon_minions(center: Vector2, monster_kind: String, count: int)
signal hazard_pool_spawned(pos: Vector2, radius: float, duration: float, color: Color, dmg_per_sec: float)
signal explosion_triggered(pos: Vector2, radius: float, player_dmg: float, friendly_dmg: float, color: Color)
signal boss_phase_shifted(unit: ZombieUnit, phase: int, title: String)
signal boss_shield_broken(unit: ZombieUnit)

var active: bool = false
var monster_kind: String = "walker"
var display_name: String = "感染步履尸"
var hp: float = 40.0
var max_hp: float = 40.0
var speed: float = 78.0
var xp_value: int = 10
var contact_damage: float = 9.0
var is_elite: bool = false
var is_boss: bool = false
var is_mid_boss: bool = false
var boss_tier: int = 0
var boss_phase: int = 1
var boss_shield_hp: float = 0.0
var boss_shield_max: float = 0.0
var _boss_shield_timer: float = 0.0
var _boss_stagger_timer: float = 0.0
var _phase_invuln_timer: float = 0.0
var _telegraph_label: String = ""
var elite_armor_hp: float = 0.0
var elite_armor_max: float = 0.0
var _elite_stagger_timer: float = 0.0
var damage_mult: float = 1.0
var high_tenacity: bool = false
var allow_enrage: bool = false
var _boss_alive_sec: float = 0.0
var _enraged: bool = false
var radius: float = 20.0
var knockback_resist: float = 1.0
var target: SurvivorPlayer = null

var _anim: AnimatedSprite2D
var _shadow: Polygon2D
var _hp_bg: ColorRect
var _hp_fill: ColorRect
var _flash_mat: ShaderMaterial
var _base_scale: Vector2 = Vector2(0.54, 0.54)
var _waddle_phase: float = 0.0
var _base_tint: Color = Color.WHITE
var _vel: Vector2 = Vector2.ZERO
var _facing_left: bool = false
var _flash_timer: float = 0.0
var _knockback: Vector2 = Vector2.ZERO
var _burn_timer: float = 0.0
var _burn_tick: float = 0.0
var _shock_timer: float = 0.0
var _chill_timer: float = 0.0
var _freeze_timer: float = 0.0
var _bleed_timer: float = 0.0

# Monster skill state machine
var _skill_cd: float = 2.6
var _telegraph_timer: float = 0.0
var _telegraph_max: float = 0.6
var _telegraph_type: String = ""   # "line", "cone", "circle", "bloater", "spit"
var _telegraph_dir: Vector2 = Vector2.RIGHT
var _telegraph_pos: Vector2 = Vector2.ZERO
var _telegraph_len: float = 240.0
var _dash_timer: float = 0.0
var _dash_dir: Vector2 = Vector2.RIGHT
var _dash_speed: float = 400.0
var _recover_timer: float = 0.0
var _combo_left: int = 0
var _boss_skill_idx: int = 0
var _weave_phase: float = 0.0
var _bloater_primed: bool = false

func _ready() -> void:
	_shadow = Polygon2D.new()
	var spts: PackedVector2Array = PackedVector2Array()
	for i: int in range(12):
		var a: float = TAU * float(i) / 12.0
		spts.append(Vector2(cos(a) * 16.0, sin(a) * 6.5 + 28.0))
	_shadow.polygon = spts
	_shadow.color = Color(0.0, 0.0, 0.0, 0.42)
	add_child(_shadow)

	_anim = AnimatedSprite2D.new()
	_anim.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_flash_mat = ShaderMaterial.new()
	_flash_mat.shader = HIT_FLASH_SHADER
	_anim.material = _flash_mat
	add_child(_anim)

	_hp_bg = ColorRect.new()
	_hp_bg.color = Color(0.06, 0.06, 0.09, 0.88)
	_hp_bg.position = Vector2(-36.0, -50.0)
	_hp_bg.size = Vector2(72.0, 8.0)
	_hp_bg.visible = false
	add_child(_hp_bg)

	_hp_fill = ColorRect.new()
	_hp_fill.color = Color("#ff4757")
	_hp_fill.position = Vector2(-36.0, -50.0)
	_hp_fill.size = Vector2(72.0, 8.0)
	_hp_fill.visible = false
	add_child(_hp_fill)

	visible = false
	set_process(false)

func activate(frames: SpriteFrames, scale_val: float, max_health: float, move_spd: float, xp_val: int, player_ref: SurvivorPlayer, elite_flag: bool = false, spawn_pos: Vector2 = Vector2.ZERO, boss_flag: bool = false, kind_str: String = "walker", name_str: String = "感染步履尸", mid_boss_flag: bool = false, dmg_m: float = 1.0, tenacity_flag: bool = false, enrage_flag: bool = false, b_tier: int = 0) -> void:
	active = true
	monster_kind = kind_str
	display_name = name_str
	hp = max_health
	max_hp = max_health
	speed = move_spd
	xp_value = xp_val
	is_elite = elite_flag
	is_boss = boss_flag
	is_mid_boss = mid_boss_flag
	boss_tier = b_tier
	boss_phase = 1
	boss_shield_hp = 0.0
	boss_shield_max = 0.0
	_boss_shield_timer = 0.0
	_boss_stagger_timer = 0.0
	elite_armor_max = maxf(0.0, max_health * 0.20) if (elite_flag and not boss_flag) else 0.0
	elite_armor_hp = elite_armor_max
	_elite_stagger_timer = 0.0
	damage_mult = dmg_m
	high_tenacity = tenacity_flag
	allow_enrage = enrage_flag
	_boss_alive_sec = 0.0
	_enraged = false
	contact_damage = (34.0 if boss_flag else (24.0 if elite_flag else 14.0)) * dmg_m
	radius = 44.0 if boss_flag else (30.0 if elite_flag else (22.0 * scale_val))
	knockback_resist = 0.06 if boss_flag else ((0.14 if tenacity_flag else 0.28) if elite_flag else 1.0)
	target = player_ref
	global_position = spawn_pos
	_vel = Vector2.ZERO
	_knockback = Vector2.ZERO
	_flash_timer = 0.0
	_burn_timer = 0.0
	_shock_timer = 0.0
	_chill_timer = 0.0
	_freeze_timer = 0.0
	_bleed_timer = 0.0

	_skill_cd = randf_range(1.6, 3.0)
	_telegraph_timer = 0.0
	_telegraph_type = ""
	_dash_timer = 0.0
	_recover_timer = 0.0
	_combo_left = 0
	_boss_skill_idx = 0
	_weave_phase = randf() * TAU
	_bloater_primed = false

	var k_sc: float = 0.56 if boss_flag else 0.54
	_base_scale = Vector2(k_sc * scale_val, k_sc * scale_val)
	_waddle_phase = randf() * TAU
	_base_tint = Color.WHITE
	_anim.sprite_frames = frames
	_anim.play(&"walk")
	_anim.frame = randi() % 4
	_anim.speed_scale = clampf(move_spd / 85.0, 0.75, 1.65)
	_anim.scale = _base_scale
	_anim.rotation = 0.0
	_anim.position = Vector2.ZERO
	_anim.modulate = _base_tint
	_shadow.scale = Vector2(scale_val, scale_val)
	_flash_mat.set_shader_parameter("flash_amount", 0.0)

	_hp_bg.visible = elite_flag and not boss_flag
	_hp_fill.visible = elite_flag and not boss_flag
	_hp_fill.size.x = 72.0
	_hp_fill.color = Color("#ff4757") if kind_str == "licker" else (Color("#7bed9f") if kind_str == "rad_brute" else Color("#ff9f43"))

	visible = true

func deactivate() -> void:
	active = false
	visible = false
	set_process(false)

func get_boss_phase() -> int:
	return boss_phase

func get_boss_shield_ratio() -> float:
	return clampf(boss_shield_hp / maxf(1.0, boss_shield_max), 0.0, 1.0) if boss_shield_hp > 0.0 else 0.0

func get_telegraph_ratio() -> float:
	if _telegraph_timer <= 0.0 or _telegraph_max <= 0.0:
		return 0.0
	return clampf(1.0 - _telegraph_timer / _telegraph_max, 0.0, 1.0)

func get_telegraph_label() -> String:
	return _telegraph_label if _telegraph_timer > 0.0 else ""

func trigger_vengeance_enrage() -> void:
	if not active or not is_boss or _enraged:
		return
	_enraged = true
	speed *= 1.20
	_skill_cd = minf(_skill_cd, 1.1)
	var shield_add: float = maxf(180.0, max_hp * 0.22)
	boss_shield_max = maxf(boss_shield_max, shield_add)
	boss_shield_hp = maxf(boss_shield_hp, shield_add)
	_boss_shield_timer = maxf(_boss_shield_timer, 7.0)
	_base_tint = Color("#ff4f5a")
	if _anim != null:
		_anim.modulate = _base_tint
	explosion_triggered.emit(global_position, 220.0, 0.0, 0.0, Color("#ff3358"))
	boss_phase_shifted.emit(self, maxi(2, boss_phase), "双首领复仇过载：存活首领进入狂暴")
	queue_redraw()

func is_boss_staggered() -> bool:
	return _boss_stagger_timer > 0.0

func is_frozen() -> bool:
	return _freeze_timer > 0.0

func is_burning() -> bool:
	return _burn_timer > 0.0

func is_bleeding() -> bool:
	return _bleed_timer > 0.0

func step_ai(delta: float, separation: Vector2, global_time_mult: float = 1.0) -> void:
	if not active or not is_instance_valid(target):
		return
	var eff_delta: float = delta * global_time_mult
	var to_p: Vector2 = target.global_position - global_position
	var dist_sq: float = to_p.length_squared()
	if not is_boss and dist_sq > 1000.0 * 1000.0:
		var ang: float = randf() * TAU
		global_position = target.global_position + Vector2.from_angle(ang) * randf_range(440.0, 560.0)
		_vel = Vector2.ZERO
		return

	var dist: float = sqrt(maxf(dist_sq, 0.001))
	var dir: Vector2 = to_p / dist
	if is_boss and allow_enrage:
		_boss_alive_sec += eff_delta
		if not _enraged and _boss_alive_sec >= 120.0:
			_enraged = true
			_base_tint = Color("#ff6b6b")
	var spd_mult: float = 1.25 if _enraged else 1.0
	if is_boss and boss_phase == 2 and _boss_stagger_timer <= 0.0:
		spd_mult *= 1.12
	elif is_boss and boss_phase >= 3 and _boss_stagger_timer <= 0.0:
		spd_mult *= 1.24
	if is_boss and _boss_stagger_timer > 0.0:
		spd_mult = 0.0
	elif _freeze_timer > 0.0:
		spd_mult = 0.05 if is_boss else 0.0
	else:
		if _shock_timer > 0.0:
			spd_mult *= 0.28
		if _chill_timer > 0.0:
			spd_mult *= 0.50

	var desired_vel: Vector2 = dir * (speed * spd_mult) + separation
	if is_boss and _boss_stagger_timer > 0.0:
		desired_vel = Vector2.ZERO
	elif _freeze_timer <= 0.0:
		desired_vel = _step_archetype_behavior(eff_delta, dir, dist, spd_mult, separation)

	_vel = _vel.lerp(desired_vel, 1.0 - exp(-9.5 * eff_delta))
	global_position += (_vel + _knockback) * eff_delta
	_knockback = _knockback.lerp(Vector2.ZERO, 1.0 - exp(-11.0 * delta))

	var spd_now: float = _vel.length() * global_time_mult
	if _freeze_timer > 0.0 or (is_boss and _boss_stagger_timer > 0.0):
		_anim.speed_scale = 0.0
	elif spd_now > 8.0:
		if _anim.animation != &"walk":
			_anim.play(&"walk")
		_anim.speed_scale = clampf(spd_now / 88.0, 0.55, 1.85)
	else:
		if _anim.animation != &"idle":
			_anim.play(&"idle")
		_anim.speed_scale = 1.0
	_anim.position = Vector2(0.0, -10.0)
	_anim.rotation = 0.0
	_anim.scale = _anim.scale.lerp(_base_scale, 1.0 - exp(-14.0 * delta))

	if _vel.x < -10.0:
		_facing_left = true
	elif _vel.x > 10.0:
		_facing_left = false
	_anim.flip_h = _facing_left

	if _flash_timer > 0.0:
		_flash_timer -= delta
		_flash_mat.set_shader_parameter("flash_amount", clampf(_flash_timer / 0.10, 0.0, 1.0))
	if _shock_timer > 0.0:
		_shock_timer -= delta
	if _chill_timer > 0.0:
		_chill_timer -= delta
	if _freeze_timer > 0.0:
		_freeze_timer -= delta
	if _bleed_timer > 0.0:
		_bleed_timer -= delta
	if is_boss:
		if _phase_invuln_timer > 0.0:
			_phase_invuln_timer = maxf(0.0, _phase_invuln_timer - delta)
		if _boss_stagger_timer > 0.0:
			_boss_stagger_timer = maxf(0.0, _boss_stagger_timer - eff_delta)
		if boss_shield_hp > 0.0:
			_boss_shield_timer -= eff_delta
			if _boss_shield_timer <= 0.0:
				boss_shield_hp = 0.0
				_boss_shield_timer = 0.0

	if _freeze_timer > 0.0:
		_anim.modulate = Color("#5ce1ff")
	elif is_boss and _boss_stagger_timer > 0.0:
		var stag_p: float = 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.025)
		_anim.modulate = Color(1.0, 0.78 + 0.22 * stag_p, 0.32 + 0.30 * stag_p)
	elif _bloater_primed:
		var pulse_c: float = 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.03)
		_anim.modulate = Color(1.0, 0.4 + 0.5 * pulse_c, 0.25)
	elif _chill_timer > 0.0:
		_anim.modulate = Color("#9beeff")
	elif _bleed_timer > 0.0:
		_anim.modulate = Color("#ff8899")
	else:
		_anim.modulate = _base_tint

	if _burn_timer > 0.0:
		_burn_timer -= delta
		_burn_tick -= delta
		if _burn_tick <= 0.0:
			_burn_tick = 0.45
			apply_hit(11.0, Vector2.ZERO, false, Color("#ff7f2a"))

	if dist < radius + 12.0 and _freeze_timer <= 0.0 and not (is_boss and _boss_stagger_timer > 0.0):
		target.take_damage(contact_damage)
	if _telegraph_timer > 0.0 or _bloater_primed or is_boss:
		queue_redraw()

func _step_archetype_behavior(eff_delta: float, dir: Vector2, dist: float, spd_mult: float, separation: Vector2) -> Vector2:
	# Active dash or recovery takes priority
	if _dash_timer > 0.0:
		_dash_timer -= eff_delta
		if _dash_timer <= 0.0:
			if monster_kind == "hunter":
				explosion_triggered.emit(global_position, 76.0, 16.0 * damage_mult, 0.0, Color("#ff4757"))
				if _combo_left > 0:
					_combo_left -= 1
					_start_telegraph("circle", 0.42, dir, target.global_position, 76.0)
				else:
					_recover_timer = 0.65
			elif monster_kind == "licker":
				_recover_timer = 0.70
		return _dash_dir * _dash_speed

	if _recover_timer > 0.0:
		_recover_timer -= eff_delta
		return separation * 0.3

	# Active telegraph countdown
	if _telegraph_timer > 0.0:
		_telegraph_timer -= eff_delta
		if _telegraph_timer <= 0.0:
			_execute_telegraphed_skill(dir)
		return Vector2.ZERO

	# Per-monster unique AI
	match monster_kind:
		"ghoul":
			_weave_phase += eff_delta * 5.2
			var perp: Vector2 = Vector2(-dir.y, dir.x) * sin(_weave_phase) * 0.55
			return (dir + perp).normalized() * (speed * spd_mult) + separation

		"spitter":
			_skill_cd -= eff_delta
			if dist < 350.0 and _skill_cd <= 0.0:
				_skill_cd = 3.2
				_start_telegraph("spit", 0.62, dir, global_position, 28.0)
				return Vector2.ZERO
			if dist < 210.0:
				return -dir * (speed * 0.55 * spd_mult) + separation
			elif dist < 310.0:
				return Vector2(-dir.y, dir.x) * (speed * 0.45 * spd_mult) + separation
			return dir * (speed * spd_mult) + separation

		"bloater":
			if not _bloater_primed and dist < 115.0:
				_bloater_primed = true
				_start_telegraph("bloater", 0.90, dir, global_position, 128.0)
				return Vector2.ZERO
			return dir * (speed * spd_mult) + separation

		"licker":
			_skill_cd -= eff_delta
			if dist < 290.0 and _skill_cd <= 0.0:
				_skill_cd = 3.4
				_start_telegraph("line", 0.55, dir, global_position, 280.0)
				return Vector2.ZERO
			var flank: Vector2 = Vector2(-dir.y, dir.x) * 0.42
			return (dir + flank).normalized() * (speed * spd_mult) + separation

		"rad_brute":
			_skill_cd -= eff_delta
			if dist < 220.0 and _skill_cd <= 0.0:
				_skill_cd = 4.0
				_start_telegraph("cone", 0.78, dir, global_position, 215.0)
				return Vector2.ZERO
			return dir * (speed * spd_mult) + separation

		"hunter":
			_skill_cd -= eff_delta
			if dist < 260.0 and _skill_cd <= 0.0:
				_skill_cd = 4.2
				_combo_left = 1
				_start_telegraph("circle", 0.50, dir, target.global_position, 76.0)
				return Vector2.ZERO
			return dir * (speed * spd_mult) + separation

		"tyrant":
			_skill_cd -= eff_delta
			if _skill_cd <= 0.0:
				_skill_cd = 3.6 * (0.70 if _enraged else 1.0)
				_boss_skill_idx = (_boss_skill_idx + 1) % 2
				if _boss_skill_idx == 0:
					_start_telegraph("line", 0.78, dir, global_position, 360.0)
				else:
					_start_telegraph("cone", 0.72, dir, global_position, 240.0)
				return Vector2.ZERO
			return dir * (speed * spd_mult) + separation

		"amalgam":
			_skill_cd -= eff_delta
			if _skill_cd <= 0.0:
				var p2: bool = hp <= max_hp * 0.50
				_skill_cd = maxf(2.4, (2.8 if p2 else 3.8) * (0.78 if _enraged else 1.0))
				_boss_skill_idx = (_boss_skill_idx + 1) % 3
				if _boss_skill_idx == 0:
					_start_telegraph("cone", 0.72, dir, global_position, 250.0)
				elif _boss_skill_idx == 1:
					# Spiral acid barrage with clear dodge lanes
					var offset_a: float = randf() * TAU
					for k: int in range(10):
						var a: float = offset_a + TAU * float(k) / 10.0
						acid_shot_fired.emit(global_position, Vector2.from_angle(a), 300.0, 22.0 * damage_mult)
					AudioHub.play("zap", -6.0, 0.05, 100, 0.65)
				else:
					summon_minions.emit(global_position, "licker", 2)
					summon_minions.emit(global_position, "bloater", 2)
					AudioHub.play("overdrive", -7.0, 0.05, 120, 0.75)
				return Vector2.ZERO
			return dir * (speed * spd_mult) + separation

		"titan":
			_skill_cd -= eff_delta
			if _skill_cd <= 0.0:
				var ti_cd_m: float = 0.75 if (_enraged or boss_shield_hp > 0.0) else 1.0
				_skill_cd = 3.4 * ti_cd_m
				_boss_skill_idx = (_boss_skill_idx + 1) % 3
				if _boss_skill_idx == 0:
					_start_telegraph("line", 0.80, dir, global_position, 380.0)
				elif _boss_skill_idx == 1:
					_start_telegraph("circle", 0.75, dir, target.global_position, 152.0)
				else:
					summon_minions.emit(global_position, "bloater", 2)
					if boss_shield_hp <= 0.0:
						boss_shield_max = maxf(140.0, max_hp * 0.12)
						boss_shield_hp = boss_shield_max
						_boss_shield_timer = 5.5
					AudioHub.play("overdrive", -7.0, 0.05, 120, 0.72)
				return Vector2.ZERO
			return dir * (speed * spd_mult) + separation

		"amalgam_overload":
			_skill_cd -= eff_delta
			if _skill_cd <= 0.0:
				var is_p3: bool = boss_phase >= 3 or hp <= max_hp * 0.30
				var is_p2: bool = (not is_p3) and (boss_phase >= 2 or hp <= max_hp * 0.65)
				if is_p3:
					_skill_cd = 2.1
					_boss_skill_idx = (_boss_skill_idx + 1) % 3
					if _boss_skill_idx == 0:
						_start_telegraph("circle", 0.60, dir, target.global_position, 165.0)
					elif _boss_skill_idx == 1:
						_start_telegraph("line", 0.58, dir, global_position, 410.0)
					else:
						var oa3: float = randf() * TAU
						for k3: int in range(16):
							var a3: float = oa3 + TAU * float(k3) / 16.0
							acid_shot_fired.emit(global_position, Vector2.from_angle(a3), 330.0, 24.0 * damage_mult)
						AudioHub.play("zap", -5.0, 0.05, 90, 0.58)
				elif is_p2:
					_skill_cd = 2.8
					_boss_skill_idx = (_boss_skill_idx + 1) % 3
					if _boss_skill_idx == 0:
						_start_telegraph("line", 0.68, dir, global_position, 390.0)
						var perp_a: Vector2 = Vector2(-dir.y, dir.x).normalized()
						acid_shot_fired.emit(global_position, perp_a, 300.0, 22.0 * damage_mult)
						acid_shot_fired.emit(global_position, -perp_a, 300.0, 22.0 * damage_mult)
					elif _boss_skill_idx == 1:
						var oa2: float = randf() * TAU
						for k2: int in range(12):
							var a2: float = oa2 + TAU * float(k2) / 12.0
							acid_shot_fired.emit(global_position, Vector2.from_angle(a2), 305.0, 22.0 * damage_mult)
						AudioHub.play("zap", -6.0, 0.05, 100, 0.65)
					else:
						summon_minions.emit(global_position, "licker", 1)
						summon_minions.emit(global_position, "hunter", 1)
						AudioHub.play("overdrive", -7.0, 0.05, 120, 0.75)
				else:
					_skill_cd = 3.5
					_boss_skill_idx = (_boss_skill_idx + 1) % 2
					if _boss_skill_idx == 0:
						_start_telegraph("cone", 0.72, dir, global_position, 265.0)
					else:
						var oa1: float = randf() * TAU
						for k1: int in range(10):
							var a1: float = oa1 + TAU * float(k1) / 10.0
							acid_shot_fired.emit(global_position, Vector2.from_angle(a1), 295.0, 20.0 * damage_mult)
						AudioHub.play("zap", -6.0, 0.05, 100, 0.68)
				return Vector2.ZERO
			return dir * (speed * spd_mult) + separation

		_:
			return dir * (speed * spd_mult) + separation

func _start_telegraph(t_type: String, dur: float, dir: Vector2, pos: Vector2, length_val: float) -> void:
	_telegraph_type = t_type
	_telegraph_timer = dur
	_telegraph_max = dur
	_telegraph_dir = dir.normalized()
	_telegraph_pos = pos
	_telegraph_len = length_val
	if t_type == "line":
		_telegraph_label = "蓄力冲锋"
	elif t_type == "cone":
		_telegraph_label = "扇形重击"
	elif t_type == "circle":
		_telegraph_label = "震地冲击"
	elif t_type == "bloater":
		_telegraph_label = "即将自爆"
	else:
		_telegraph_label = "酸液喷吐"
	if is_boss or is_elite:
		AudioHub.play("zap", -9.0, 0.06, 120, 0.80 if is_boss else 1.15)
	queue_redraw()

func _execute_telegraphed_skill(dir_now: Vector2) -> void:
	var t: String = _telegraph_type
	_telegraph_type = ""
	if t == "spit":
		acid_shot_fired.emit(global_position, _telegraph_dir, 285.0, 18.0 * damage_mult)
		AudioHub.play("shoot", -9.0, 0.08, 60, 0.65)
	elif t == "bloater":
		explosion_triggered.emit(global_position, 128.0, 22.0 * damage_mult, 58.0, Color("#ff6b35"))
		AudioHub.play("explosion", -5.0, 0.06, 80, 0.85)
		var xp_out: int = xp_value
		deactivate()
		killed.emit(self, xp_out, false, false, true, false, false)
	elif t == "line":
		_dash_dir = _telegraph_dir
		_dash_speed = 490.0 if monster_kind == "licker" else 440.0
		_dash_timer = 0.45 if monster_kind == "licker" else 0.72
		AudioHub.play("explosion", -7.0, 0.05, 90, 0.8)
	elif t == "cone":
		# Cone shockwave check against player
		if is_instance_valid(target):
			var to_t: Vector2 = target.global_position - global_position
			var d: float = to_t.length()
			if d <= _telegraph_len and d > 0.1:
				var dot_v: float = to_t.normalized().dot(_telegraph_dir)
				if dot_v >= 0.72:
					target.take_damage((30.0 if is_boss else 24.0) * damage_mult)
		explosion_triggered.emit(global_position + _telegraph_dir * (_telegraph_len * 0.5), _telegraph_len * 0.45, 0.0, 0.0, Color("#7bed9f") if monster_kind == "rad_brute" else Color("#ff4757"))
		AudioHub.play("explosion", -6.0, 0.05, 90, 0.72)
	elif t == "circle":
		if is_boss:
			explosion_triggered.emit(_telegraph_pos, _telegraph_len, 28.0 * damage_mult, 0.0, Color("#ff3358") if monster_kind == "amalgam_overload" else Color("#ff9f43"))
			AudioHub.play("explosion", -5.0, 0.05, 80, 0.72)
		else:
			var jump_vec: Vector2 = _telegraph_pos - global_position
			_dash_dir = jump_vec.normalized() if jump_vec.length_squared() > 4.0 else dir_now
			_dash_speed = clampf(jump_vec.length() / 0.28, 260.0, 520.0)
			_dash_timer = 0.28
			AudioHub.play("crit", -7.0, 0.08, 60, 0.85)
	queue_redraw()

func _draw() -> void:
	if is_elite and not is_boss:
		var e_pulse: float = 0.55 + 0.35 * sin(Time.get_ticks_msec() * 0.008)
		draw_arc(Vector2(0.0, 4.0), radius * 0.95, 0.0, TAU, 24, Color(0.96, 0.56, 0.18, 0.55), 2.5)
		draw_arc(Vector2(0.0, 4.0), radius * 1.18, 0.0, TAU, 24, Color(1.0, 0.82, 0.32, 0.32 * e_pulse), 1.8)
		var star_y: float = -radius * 1.55 - 12.0
		var star_pts: PackedVector2Array = PackedVector2Array([
			Vector2(0.0, star_y - 7.0),
			Vector2(6.0, star_y),
			Vector2(0.0, star_y + 7.0),
			Vector2(-6.0, star_y),
		])
		draw_colored_polygon(star_pts, Color(1.0, 0.78, 0.22, 0.92))
	if is_boss:
		if boss_shield_hp > 0.0:
			var s_ratio: float = get_boss_shield_ratio()
			draw_arc(Vector2(0.0, -8.0), radius + 12.0, 0.0, TAU, 36, Color(0.18, 0.75, 1.0, 0.25), 6.0)
			draw_arc(Vector2(0.0, -8.0), radius + 12.0, -PI * 0.5, -PI * 0.5 + TAU * s_ratio, 36, Color(0.32, 0.92, 1.0, 0.92), 4.5)
		elif _boss_stagger_timer > 0.0:
			var pulse_s: float = 0.55 + 0.35 * sin(Time.get_ticks_msec() * 0.02)
			draw_arc(Vector2(0.0, -8.0), radius + 10.0, 0.0, TAU, 28, Color(1.0, 0.82, 0.28, pulse_s), 3.5)
	if _telegraph_timer <= 0.0:
		return
	var prog: float = clampf(1.0 - _telegraph_timer / maxf(0.05, _telegraph_max), 0.0, 1.0)
	var blink_a: float = 0.60 + 0.40 * sin(Time.get_ticks_msec() * 0.028)
	if _telegraph_type == "line":
		var end_pt: Vector2 = _telegraph_dir * _telegraph_len
		var w: float = 28.0 if is_boss else 16.0
		draw_line(Vector2.ZERO, end_pt, Color(1.0, 0.16, 0.24, 0.35 + 0.45 * prog), w)
		draw_line(Vector2.ZERO, end_pt, Color(1.0, 0.88, 0.4, 0.92), 3.0)
	elif _telegraph_type == "cone":
		var base_a: float = _telegraph_dir.angle()
		var pts: PackedVector2Array = PackedVector2Array([Vector2.ZERO])
		for i: int in range(9):
			var a: float = base_a - 0.65 + (1.30 * float(i) / 8.0)
			pts.append(Vector2.from_angle(a) * _telegraph_len)
		var col: Color = Color(0.45, 1.0, 0.55, 0.22 + 0.38 * prog) if monster_kind == "rad_brute" else Color(1.0, 0.22, 0.32, 0.22 + 0.38 * prog)
		draw_colored_polygon(pts, col)
	elif _telegraph_type == "bloater":
		draw_circle(Vector2.ZERO, _telegraph_len * prog, Color(1.0, 0.32, 0.15, 0.32))
		draw_arc(Vector2.ZERO, _telegraph_len, 0.0, TAU, 32, Color(1.0, 0.62, 0.22, 0.92), 3.0)
	elif _telegraph_type == "circle":
		var loc: Vector2 = _telegraph_pos - global_position
		draw_circle(loc, _telegraph_len * prog, Color(1.0, 0.18, 0.28, 0.32))
		draw_arc(loc, _telegraph_len, 0.0, TAU, 28, Color(1.0, 0.45, 0.48, 0.65 + 0.35 * blink_a), 3.2)
	elif _telegraph_type == "spit":
		draw_circle(Vector2(0.0, -8.0), 10.0 + 12.0 * prog, Color(0.32, 1.0, 0.48, 0.55))

func apply_shock(duration: float) -> void:
	_shock_timer = maxf(_shock_timer, duration)

func apply_chill(duration: float) -> void:
	var mult_c: float = 0.40 if is_boss else (0.50 if high_tenacity else 1.0)
	_chill_timer = maxf(_chill_timer, duration * mult_c)

func apply_freeze(duration: float) -> void:
	var mult_f: float = 0.30 if is_boss else (0.50 if high_tenacity else 1.0)
	_freeze_timer = maxf(_freeze_timer, duration * mult_f)

func apply_bleed(duration: float) -> void:
	_bleed_timer = maxf(_bleed_timer, duration)

func apply_burn(duration: float) -> void:
	_burn_timer = maxf(_burn_timer, duration)
	if _burn_tick <= 0.0:
		_burn_tick = 0.25

func apply_hit(dmg: float, push: Vector2, is_crit: bool = false, _tint: Color = Color.WHITE) -> bool:
	if not active:
		return false
	if is_boss and _phase_invuln_timer > 0.0:
		return false
	var final_dmg: float = dmg * (1.25 if _bleed_timer > 0.0 else 1.0)
	if _elite_stagger_timer > 0.0:
		_elite_stagger_timer = maxf(0.0, _elite_stagger_timer - 0.016)
	if is_elite and not is_boss:
		if elite_armor_hp > 0.0:
			# V34.0: 精英轻护甲阶段减伤 18%，击破后触发 0.8s 硬直 + 易伤 1.25x
			final_dmg *= 0.82
			if final_dmg >= elite_armor_hp:
				elite_armor_hp = 0.0
				_elite_stagger_timer = 0.8
				_telegraph_timer = 0.0
				_telegraph_type = ""
				_dash_timer = 0.0
				AudioHub.play_shield_break_sfx()
			else:
				elite_armor_hp -= final_dmg
		elif _elite_stagger_timer > 0.0:
			final_dmg *= 1.25
	if is_boss and boss_shield_hp > 0.0:
		var shield_dmg: float = final_dmg * 1.35
		if shield_dmg >= boss_shield_hp:
			var overflow_dmg: float = maxf(0.0, shield_dmg - boss_shield_hp)
			boss_shield_hp = 0.0
			_boss_shield_timer = 0.0
			_boss_stagger_timer = 2.6
			_telegraph_timer = 0.0
			_telegraph_type = ""
			_dash_timer = 0.0
			AudioHub.play_shield_break_sfx()
			boss_shield_broken.emit(self)
			final_dmg = overflow_dmg
		else:
			boss_shield_hp -= shield_dmg
			AudioHub.play_shield_hit_sfx()
			final_dmg = 0.0
	elif is_boss and _boss_stagger_timer > 0.0:
		final_dmg *= 1.35

	hp -= final_dmg
	if is_boss and hp > 0.0 and boss_phase == 1 and hp <= max_hp * 0.65:
		boss_phase = 2
		boss_shield_max = maxf(120.0, max_hp * (0.16 if monster_kind == "amalgam_overload" else 0.14))
		boss_shield_hp = boss_shield_max
		_boss_shield_timer = 6.5
		if monster_kind == "amalgam_overload":
			_phase_invuln_timer = 0.80
			_telegraph_timer = 0.0
			_telegraph_type = ""
			_dash_timer = 0.0
			summon_minions.emit(global_position, "licker", 1)
			summon_minions.emit(global_position, "hunter", 1)
			explosion_triggered.emit(global_position, 260.0, 22.0 * damage_mult, 0.0, Color("#ff2e63"))
			boss_phase_shifted.emit(self, 2, "二阶段：过载震波 · 双精英降临，击破护盾")
		else:
			boss_phase_shifted.emit(self, 2, "二阶段：血源狂暴 · 击破护盾打断蓄力!")
		queue_redraw()
	elif is_boss and monster_kind == "amalgam_overload" and hp > 0.0 and boss_phase == 2 and hp <= max_hp * 0.30:
		boss_phase = 3
		_base_tint = Color("#ff4f7a")
		_anim.modulate = _base_tint
		boss_shield_max = maxf(160.0, max_hp * 0.12)
		boss_shield_hp = boss_shield_max
		_boss_shield_timer = 5.5
		_enraged = true
		_phase_invuln_timer = 0.80
		_telegraph_timer = 0.0
		_telegraph_type = ""
		_dash_timer = 0.0
		explosion_triggered.emit(global_position, 320.0, 26.0 * damage_mult, 0.0, Color("#ff1e56"))
		boss_phase_shifted.emit(self, 3, "三阶段：血源狂暴坍缩 · 终极死战")
		queue_redraw()

	_flash_timer = 0.10
	_flash_mat.set_shader_parameter("flash_amount", 1.0)
	var sa_resist: float = 0.08 if is_boss else (0.22 if (is_elite or monster_kind == "rad_brute" or monster_kind == "hunter") else 0.95)
	_knockback += push * knockback_resist * sa_resist
	var squash_x: float = 1.30 if is_crit else 1.18
	var squash_y: float = 0.72 if is_crit else 0.84
	_anim.scale = Vector2(_base_scale.x * squash_x, _base_scale.y * squash_y)

	if is_elite and not is_boss:
		_hp_fill.size.x = 72.0 * clampf(hp / max_hp, 0.0, 1.0)

	if hp <= 0.0:
		var was_elite: bool = is_elite
		var was_boss: bool = is_boss
		var was_burn: bool = _burn_timer > 0.0
		var was_frz: bool = _freeze_timer > 0.0
		var xp_out: int = xp_value
		var death_pos: Vector2 = global_position
		var kind_now: String = monster_kind
		deactivate()
		# Special death effects
		if kind_now == "spitter" or (was_elite and not was_boss):
			hazard_pool_spawned.emit(death_pos, 64.0, 2.4, Color("#6bff4e"), 14.0 * damage_mult)
		elif kind_now == "bloater":
			explosion_triggered.emit(death_pos, 120.0, 16.0 * damage_mult, 58.0, Color("#ff6b35"))
		killed.emit(self, xp_out, was_elite, was_boss, was_burn, was_frz, is_crit)
		return true
	return false
