class_name SurvivorPlayer
extends CharacterBody2D

signal stats_changed
signal leveled_up(new_level: int)
signal overdrive_started
signal overdrive_ended
signal frost_shield_shattered(pos: Vector2)
signal revived(remaining: int)
signal died
signal hidden_infected_ready
signal rampage_triggered(count: int)

@export var move_speed: float = 258.0

var hp: float = 100.0
var max_hp: float = 100.0
var blood_shield: float = 0.0
var has_frost_shield: bool = false
var frost_shield_cd: float = 0.0
var damage_reduction: float = 0.0

var kills: int = 0
var xp: int = 0
var xp_to_next: int = 95
var xp_gain_mult: float = 1.0
var level: int = 1
var aim_dir: Vector2 = Vector2.RIGHT
var alive: bool = true

var infection: float = 0.0
var post_rampage_weak_timer: float = 0.0
var antibody_surge_timer: float = 0.0
var dodge_chance: float = 0.0
var damage_mult: float = 1.0
var lifesteal_ratio: float = 0.0
var hp_regen_per_sec: float = 0.0
var base_crit_bonus: float = 0.0
var _base_class_cd_mult: float = 1.0
var class_cd_mult: float:
	get:
		return maxf(0.32, _base_class_cd_mult * (0.80 if biome_overcharge_active else 1.0))
	set(v):
		_base_class_cd_mult = v
var killstreak_dmg_mult: float = 1.0
var killstreak_spd_mult: float = 1.0
var biome_overcharge_active: bool = false
var active_class_id: String = ""
var active_biome_id: String = "highway"
var _applied_chip_id: String = ""
var continuous_move_sec: float = 0.0
var nitro_active: bool = false
var class_aura_color: Color = Color(0.42, 0.91, 1.0, 0.0)

var _anim: AnimatedSprite2D
var _move_phase: float = 0.0
var _idle_phase: float = 0.0
var _dust_cd: float = 0.0
var mutant_regen_lv: int = 0
var _shadow: Polygon2D
var _flashlight: PointLight2D
var _ambient_light: PointLight2D
var _muzzle_light: PointLight2D

var _base_scale: Vector2 = Vector2(0.76, 0.76)
var _rarity_halo: Sprite2D = null
var _facing_left: bool = false
var _dust_timer: float = 0.0
var _muzzle_timer: float = 0.0
var _invuln_timer: float = 0.0
var _hp_trail_ratio: float = 1.0
var _flash_mat: ShaderMaterial

var zombie_spawner: Node2D = null
var vfx: VfxManager = null
var weapons_ref: Node = null
var spawner_ref: Node = null
var revives_left: int = 0
var is_infected_class: bool = false
var rampage_count: int = 0
var high_inf_sec: float = 0.0
var _hidden_prompted: bool = false
var _tentacle_cd: float = 0.0
var _tentacle_angles: Array[float] = []
var drone_lv: int = 0
var _drone_angle: float = 0.0
var _drone_cd: float = 0.5
var _drone_beams: Array[Dictionary] = []
var _tex_drone_std: Texture2D
var _tex_drone_heavy: Texture2D
var weapon_pivot: Node2D = null
var weapon_sprite: Sprite2D = null
var hand_grip_sprite: Sprite2D = null
var arm_forearm_sprite: Sprite2D = null
var _held_base_pos: Vector2 = Vector2(12.0, -1.0)
var _held_weapon_id: String = ""
var _held_attack_form: int = 0
var _weapon_anim_timer: float = 0.0
var _weapon_anim_max: float = 0.16
var _weapon_anim_form: int = 0
var _weapon_swing_sign: float = 1.0
var _weapon_recoil: float = 0.0
var _weapon_lunge: Vector2 = Vector2.ZERO
var _cast_pulse_timer: float = 0.0
var _cast_pulse_color: Color = Color("#29e3ff")
var _held_override_tex: String = ""
var _held_override_accent: Color = Color.WHITE
var _active_weapon_skin_walk: String = ""
var _active_weapon_skin_idle: String = ""
var _active_weapon_skin_class_id: String = ""
var _weapon_rarity_color: Color = Color(0.0, 0.0, 0.0, 0.0)

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	name = "SurvivorPlayer"
	add_to_group(&"player")
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	collision_layer = 1
	collision_mask = 4

	max_hp = 100.0 + float(0) * 20.0
	hp = max_hp
	revives_left = SaveManager.get_revive_count()
	drone_lv = 0
	_tex_drone_std = load("res://assets/sprites/drone_v4.png") as Texture2D
	_tex_drone_heavy = load("res://assets/sprites/drone_v4.png") as Texture2D
	damage_mult = 1.0 + float(0) * 0.10
	move_speed = 258.0 + float(0) * 12.0

	var shape: CollisionShape2D = CollisionShape2D.new()
	var circle: CircleShape2D = CircleShape2D.new()
	circle.radius = 18.0
	shape.shape = circle
	add_child(shape)

	_shadow = Polygon2D.new()
	var spts: PackedVector2Array = PackedVector2Array()
	for i: int in range(16):
		var a: float = TAU * float(i) / 16.0
		spts.append(Vector2(cos(a) * 20.0, sin(a) * 8.0 + 30.0))
	_shadow.polygon = spts
	_shadow.color = Color(0.0, 0.0, 0.0, 0.48)
	add_child(_shadow)

	_anim = AnimatedSprite2D.new()
	_anim.sprite_frames = AnimHelper.get_character_frames(
		"res://assets/sprites/hero_base_walk4.png",
		"res://assets/sprites/hero_base.png",
		11.5
	)
	_anim.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_anim.scale = _base_scale
	_anim.position = Vector2(0.0, -20.0)
	_rarity_halo = Sprite2D.new()
	_rarity_halo.name = "RarityHalo"
	_rarity_halo.texture = _make_rarity_halo_texture()
	_rarity_halo.position = Vector2(0.0, 26.0)
	_rarity_halo.scale = Vector2(1.0, 0.56)
	_rarity_halo.modulate = Color(0.62, 0.69, 0.77, 0.30)
	_rarity_halo.z_index = -1
	add_child(_rarity_halo)

	_flash_mat = ShaderMaterial.new()
	_flash_mat.shader = load("res://shaders/hit_flash.gdshader") as Shader
	_flash_mat.set_shader_parameter("rim_strength", 0.52)
	_flash_mat.set_shader_parameter("rim_color", Color("#9fb0c4"))
	_flash_mat.set_shader_parameter("brightness_lift", 1.12)
	_anim.material = _flash_mat
	_anim.play(&"idle")
	add_child(_anim)

	_flashlight = PointLight2D.new()
	_flashlight.texture = load("res://assets/lights/flashlight_cone.png") as Texture2D
	_flashlight.texture_scale = 2.7
	_flashlight.offset = Vector2(115.0, 0.0)
	_flashlight.color = Color("#ffebb8")
	_flashlight.energy = 1.55
	add_child(_flashlight)

	_ambient_light = PointLight2D.new()
	_ambient_light.texture = load("res://assets/lights/radial_glow.png") as Texture2D
	_ambient_light.texture_scale = 2.6
	_ambient_light.color = Color("#6be8ff")
	_ambient_light.energy = 1.15
	add_child(_ambient_light)

	_muzzle_light = PointLight2D.new()
	_muzzle_light.texture = load("res://assets/lights/radial_glow.png") as Texture2D
	_muzzle_light.texture_scale = 1.8
	_muzzle_light.color = Color("#ffae34")
	_muzzle_light.energy = 0.0
	add_child(_muzzle_light)

	weapon_pivot = Node2D.new()
	weapon_pivot.name = "WeaponPivot"
	weapon_pivot.position = Vector2(3.0, -10.0)
	weapon_pivot.z_index = 2
	weapon_pivot.visible = false
	add_child(weapon_pivot)

	arm_forearm_sprite = Sprite2D.new()
	arm_forearm_sprite.name = "ArmForearmSprite"
	arm_forearm_sprite.texture = _make_arm_forearm_texture()
	arm_forearm_sprite.position = Vector2(1.0, 0.0)
	arm_forearm_sprite.offset = Vector2(7.0, 0.0)
	arm_forearm_sprite.scale = Vector2(1.0, 1.0)
	arm_forearm_sprite.z_index = 1
	arm_forearm_sprite.modulate = Color(0.28, 0.36, 0.46, 1.0)
	arm_forearm_sprite.material = _flash_mat
	arm_forearm_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	arm_forearm_sprite.visible = false
	weapon_pivot.add_child(arm_forearm_sprite)

	weapon_sprite = Sprite2D.new()
	weapon_sprite.name = "WeaponSprite"
	weapon_sprite.position = Vector2(12.0, -1.0)
	weapon_sprite.offset = Vector2(28.0, 0.0)
	weapon_sprite.scale = Vector2(0.18, 0.18)
	weapon_sprite.z_index = 2
	weapon_sprite.modulate = Color(0.84, 0.85, 0.88, 1.0)
	weapon_sprite.material = _flash_mat
	weapon_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	weapon_sprite.visible = false
	weapon_pivot.add_child(weapon_sprite)

	hand_grip_sprite = Sprite2D.new()
	hand_grip_sprite.name = "HandGripSprite"
	hand_grip_sprite.texture = _make_tactical_glove_texture()
	hand_grip_sprite.position = Vector2(13.0, 1.0)
	hand_grip_sprite.scale = Vector2(0.88, 0.88)
	hand_grip_sprite.z_index = 3
	hand_grip_sprite.modulate = Color(0.28, 0.34, 0.42, 1.0)
	hand_grip_sprite.material = _flash_mat
	hand_grip_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hand_grip_sprite.visible = false
	weapon_pivot.add_child(hand_grip_sprite)


func apply_class_base_stats(cid: String) -> void:
	active_class_id = cid
	base_crit_bonus = 0.0
	class_cd_mult = 1.0
	hp_regen_per_sec = 0.0
	damage_reduction = 0.0
	dodge_chance = 0.0
	match cid:
		"bio":
			max_hp = 145.0
			move_speed = 255.0
			damage_mult = 1.04
			damage_reduction = 0.12
			hp_regen_per_sec = 0.9
		"demo":
			max_hp = 115.0
			move_speed = 250.0
			damage_mult = 1.10
			damage_reduction = 0.05
		"mech":
			max_hp = 105.0
			move_speed = 258.0
			damage_mult = 0.98
			damage_reduction = 0.08
			class_cd_mult = 0.90
		"phantom":
			max_hp = 92.0
			move_speed = 295.0
			damage_mult = 1.18
			damage_reduction = 0.0
			base_crit_bonus = 0.12
			dodge_chance = 0.14
		"infected":
			max_hp = 130.0
			move_speed = 278.0
			damage_mult = 1.15
			damage_reduction = 0.0
			hp_regen_per_sec = 0.0
		_:
			max_hp = 100.0
			move_speed = 258.0
			damage_mult = 1.0
	_applied_chip_id = ""
	apply_chip_bonuses(SaveManager.equipped_chip)
	_apply_equipped_pet_stat_bonuses()
	hp = max_hp
	if _active_weapon_skin_walk != "" and _active_weapon_skin_idle != "" and ResourceLoader.exists(_active_weapon_skin_walk) and ResourceLoader.exists(_active_weapon_skin_idle) and _anim != null:
		_anim.sprite_frames = AnimHelper.get_character_frames(_active_weapon_skin_walk, _active_weapon_skin_idle, 11.5)
	_refresh_hand_grip_tint()
	stats_changed.emit()


func apply_level_up_growth(cid: String) -> String:
	var use_id: String = cid if cid != "" else active_class_id
	var summary: String = ""
	match use_id:
		"bio":
			max_hp += 7.0
			hp = minf(max_hp, hp + 7.0)
			damage_reduction = minf(0.45, damage_reduction + 0.008)
			hp_regen_per_sec += 0.12
			damage_mult += 0.012
			summary = "升级成长：生命+7 · 减伤+0.8% · 回血+0.12/s · 攻击+1.2%"
		"demo":
			max_hp += 4.0
			hp = minf(max_hp, hp + 4.0)
			damage_mult += 0.024
			move_speed = minf(360.0, move_speed + 1.5)
			summary = "升级成长：生命+4 · 攻击+2.4% · 移速+1.5"
		"mech":
			max_hp += 4.0
			hp = minf(max_hp, hp + 4.0)
			damage_mult += 0.016
			damage_reduction = minf(0.45, damage_reduction + 0.006)
			_base_class_cd_mult = maxf(0.68, _base_class_cd_mult - 0.012)
			summary = "升级成长：生命+4 · 攻击+1.6% · 减伤+0.6% · 武器冷却-1.2%"
		"phantom":
			max_hp += 2.5
			hp = minf(max_hp, hp + 2.5)
			damage_mult += 0.026
			move_speed = minf(390.0, move_speed + 2.2)
			base_crit_bonus += 0.008
			summary = "升级成长：生命+2.5 · 攻击+2.6% · 移速+2.2 · 暴击+0.8%"
		"infected":
			max_hp += 6.0
			hp = minf(max_hp, hp + 6.0)
			damage_mult += 0.032
			move_speed = minf(380.0, move_speed + 1.8)
			summary = "升级成长：生命+6 · 攻击+3.2% · 移速+1.8"
		_:
			max_hp += 4.0
			hp = minf(max_hp, hp + 4.0)
			damage_mult += 0.015
			summary = "升级成长：生命+4 · 攻击+1.5%"
	stats_changed.emit()
	return summary

func apply_chip_bonuses(chip_id: String) -> void:
	if chip_id == "" or chip_id == _applied_chip_id:
		return
	_applied_chip_id = chip_id
	match chip_id:
		"w_atk": damage_mult += 0.08
		"w_hp":
			max_hp = roundf(max_hp * 1.15)
			hp = max_hp
		"w_spd": move_speed = minf(420.0, move_speed * 1.08)
		"g_med":
			max_hp = roundf(max_hp * 1.10)
			hp = max_hp
		"b_boss": damage_mult += 0.14
		"b_shield":
			max_hp = roundf(max_hp * 1.20)
			hp = max_hp
			blood_shield = maxf(blood_shield, max_hp * 0.35)
		"b_haste": move_speed = minf(420.0, move_speed * 1.10)
		"p_glass": damage_mult += 0.28
		"k_aoe": damage_mult += 0.16
		"k_regen":
			max_hp = roundf(max_hp * 1.22)
			hp = max_hp
			hp_regen_per_sec += 2.5
		"k_coin": damage_mult += 0.14
		"o_trial": damage_mult += 0.16
		"o_overdrive":
			damage_mult += 0.20
			move_speed = minf(420.0, move_speed * 1.10)
		"m_double": damage_mult += 0.15
		"m_god":
			damage_mult += 0.30
			max_hp = roundf(max_hp * 1.30)
			hp = max_hp
			move_speed = minf(420.0, move_speed * 1.12)
	stats_changed.emit()

func _apply_equipped_pet_stat_bonuses() -> void:
	var pet_def: Dictionary = SaveManager.get_equipped_pet_def()
	if pet_def.is_empty():
		return
	var hp_m: float = float(pet_def.get("hp_mult", 0.0))
	if hp_m > 0.0:
		max_hp = roundf(max_hp * (1.0 + hp_m))
	var dmg_m: float = float(pet_def.get("dmg_mult", 0.0))
	if dmg_m > 0.0:
		damage_mult += dmg_m
	var spd_m: float = float(pet_def.get("spd_mult", 0.0))
	if spd_m > 0.0:
		move_speed = minf(420.0, move_speed * (1.0 + spd_m))
	var cr_b: float = float(pet_def.get("crit_bonus", 0.0))
	if cr_b > 0.0:
		base_crit_bonus += cr_b
	var dr_b: float = float(pet_def.get("dr_bonus", 0.0))
	if dr_b > 0.0:
		damage_reduction = minf(0.60, damage_reduction + dr_b)
	var cd_b: float = float(pet_def.get("cd_bonus", 0.0))
	if cd_b > 0.0:
		_base_class_cd_mult = maxf(0.55, _base_class_cd_mult - cd_b)

func apply_class_theme(col: Color) -> void:
	class_aura_color = Color(col.r, col.g, col.b, 0.65)
	_ambient_light.color = col
	_ambient_light.energy = 1.05

func _physics_process(delta: float) -> void:
	if get_tree().paused: return
	if not alive:
		return

	var input_dir: Vector2 = Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	var has_bearing_max: bool = weapons_ref != null and int(weapons_ref.call("get_passive_lv", "bearing")) >= 5
	if input_dir.length() > 0.2:
		continuous_move_sec += delta
	else:
		continuous_move_sec = 0.0
	nitro_active = has_bearing_max and continuous_move_sec >= 2.6

	var inf_spd: float = (1.0 + floor(infection / 10.0) * 0.03) if is_infected_class else (0.62 if post_rampage_weak_timer > 0.0 else (0.88 if infection >= 80.0 else 1.0))
	var surge_spd: float = 1.22 if antibody_surge_timer > 0.0 else 1.0
	var overcharge_spd: float = 1.12 if biome_overcharge_active else 1.0
	var eff_speed: float = move_speed * inf_spd * (1.22 if nitro_active else 1.0) * surge_spd * maxf(0.1, killstreak_spd_mult) * overcharge_spd
	var target_vel: Vector2 = input_dir * eff_speed
	var rate: float = 2200.0 if input_dir.length_squared() > 0.01 else 1900.0
	velocity = velocity.move_toward(target_vel, rate * delta)
	move_and_slide()
	global_position = StageBiomeSystem.clamp_to_bounds(active_biome_id, global_position, 22.0)
	# Floating Armed Drone (Armory Perk)
	if drone_lv > 0:
		_drone_angle += delta * 2.2
		_drone_cd -= delta
		var d_local: Vector2 = Vector2.from_angle(_drone_angle) * 58.0 + Vector2(0.0, -14.0)
		var d_world: Vector2 = global_position + d_local
		if drone_lv >= 5 and spawner_ref != null:
			spawner_ref.call("destroy_acid_near", d_world, 85.0)
		if _drone_cd <= 0.0 and spawner_ref != null:
			_drone_cd = maxf(0.28, 0.72 - float(drone_lv) * 0.085)
			var shots: int = 2 if drone_lv >= 4 else 1
			var targets: Array = spawner_ref.call("find_nearest_units", d_world, 340.0, shots) as Array
			var d_dmg: float = (18.0 + float(drone_lv) * 9.0) * get_effective_dmg_mult()
			for t_var: Variant in targets:
				var z: ZombieUnit = t_var as ZombieUnit
				if z != null and z.active:
					z.apply_hit(d_dmg, (z.global_position - d_world).normalized() * 80.0, drone_lv >= 5, Color("#29e3ff"))
					_drone_beams.append({"from": d_local, "to": z.global_position - global_position, "life": 0.14})
			if not targets.is_empty():
				AudioHub.play("zap", -13.0, 0.12, 50)
		var bi: int = _drone_beams.size() - 1
		while bi >= 0:
			_drone_beams[bi]["life"] = float(_drone_beams[bi]["life"]) - delta
			if float(_drone_beams[bi]["life"]) <= 0.0:
				_drone_beams.remove_at(bi)
			bi -= 1

	# V5：真实 4 帧四肢迈步行走动画（彻底去除整图左右摇晃）
	var spd_now: float = velocity.length()
	if spd_now > 14.0:
		if _anim.animation != &"walk":
			_anim.play(&"walk")
		_anim.speed_scale = clampf(spd_now / 185.0, 0.78, 1.65)
		aim_dir = velocity.normalized()
		_dust_timer -= delta
		if _dust_timer <= 0.0 and vfx != null:
			_dust_timer = 0.09 if nitro_active else 0.16
			if nitro_active:
				vfx.spawn_sparks(global_position + Vector2(0.0, 22.0), Color("#29e3ff"), 3)
			else:
				vfx.spawn_foot_dust(global_position, velocity.normalized())
	else:
		if _anim.animation != &"idle":
			_anim.play(&"idle")
		_anim.speed_scale = 1.0
	_weapon_lunge = _weapon_lunge.lerp(Vector2.ZERO, 1.0 - exp(-18.0 * delta))
	_weapon_recoil = maxf(0.0, lerpf(_weapon_recoil, 0.0, 1.0 - exp(-22.0 * delta)))
	if _weapon_anim_timer > 0.0:
		_weapon_anim_timer = maxf(0.0, _weapon_anim_timer - delta)
	if _cast_pulse_timer > 0.0:
		_cast_pulse_timer = maxf(0.0, _cast_pulse_timer - delta)
	_anim.position = Vector2(0.0, -20.0) + _weapon_lunge
	_anim.scale = _anim.scale.lerp(_base_scale, 1.0 - exp(-16.0 * delta))
	if _shadow != null:
		_shadow.scale = Vector2.ONE
	if mutant_regen_lv > 0:
		hp = minf(max_hp, hp + float(mutant_regen_lv) * 2.2 * delta)

	var target_pos: Vector2 = Vector2.INF
	if zombie_spawner != null and zombie_spawner.has_method("find_nearest_pos"):
		target_pos = zombie_spawner.call("find_nearest_pos", global_position, 520.0) as Vector2
	if target_pos != Vector2.INF:
		aim_dir = (target_pos - global_position).normalized()

	var want_left: bool = _facing_left
	if velocity.length() > 30.0:
		if velocity.x < -15.0:
			want_left = true
		elif velocity.x > 15.0:
			want_left = false
	elif aim_dir.x < -0.15:
		want_left = true
	elif aim_dir.x > 0.15:
		want_left = false
	if want_left != _facing_left:
		_facing_left = want_left
		_anim.flip_h = _facing_left

	_flashlight.rotation = lerp_angle(_flashlight.rotation, aim_dir.angle(), 1.0 - exp(-14.0 * delta))
	if weapon_pivot != null:
		var base_ang: float = aim_dir.angle()
		var swing_off: float = 0.0
		var lift_y: float = 0.0
		if _weapon_anim_timer > 0.0 and _weapon_anim_max > 0.0:
			var u: float = _weapon_anim_timer / _weapon_anim_max
			if _weapon_anim_form == int(WeaponData.AttackForm.MELEE_SLASH):
				swing_off = _weapon_swing_sign * lerpf(-1.05, 1.05, 1.0 - u)
			elif _weapon_anim_form == int(WeaponData.AttackForm.SPELL_ZONE) or _weapon_anim_form == int(WeaponData.AttackForm.SUMMON):
				lift_y = -sin(u * PI) * 8.0
			elif _weapon_anim_form == int(WeaponData.AttackForm.ORBIT_BOOMERANG):
				swing_off = (1.0 - u) * TAU * 0.5
		weapon_pivot.rotation = lerp_angle(weapon_pivot.rotation, base_ang + swing_off, 1.0 - exp(-22.0 * delta))
		var shoulder_x: float = -3.0 if _facing_left else 3.0
		weapon_pivot.position = Vector2(shoulder_x, -10.0 + lift_y)
		var flipped: bool = cos(weapon_pivot.rotation) < 0.0
		weapon_pivot.visible = false
		if arm_forearm_sprite != null:
			arm_forearm_sprite.flip_v = flipped
			arm_forearm_sprite.position = Vector2(1.0 - _weapon_recoil * 0.55, 0.0)
			arm_forearm_sprite.visible = false
		if weapon_sprite != null:
			weapon_sprite.flip_v = flipped
			weapon_sprite.position = Vector2(_held_base_pos.x - _weapon_recoil, -_held_base_pos.y if flipped else _held_base_pos.y)
			weapon_sprite.visible = false
		if hand_grip_sprite != null:
			hand_grip_sprite.flip_v = flipped
			hand_grip_sprite.position = Vector2(_held_base_pos.x + 1.0 - _weapon_recoil * 0.75, -1.5 if flipped else 1.5)
			hand_grip_sprite.visible = false
	if _anim != null:
		_anim.rotation = lerpf(_anim.rotation, 0.0, minf(1.0, delta * 16.0))

	# 低温电池 Lv.5 质变：每 12 秒生成冰霜护盾
	var has_cryo_max: bool = weapons_ref != null and int(weapons_ref.call("get_passive_lv", "cryo")) >= 5
	if has_cryo_max and not has_frost_shield:
		frost_shield_cd -= delta
		if frost_shield_cd <= 0.0:
			has_frost_shield = true
			frost_shield_cd = 12.0

	if hp_regen_per_sec > 0.0 and hp < max_hp:
		heal(hp_regen_per_sec * delta)

	var cur_r: float = clampf(hp / maxf(1.0, max_hp), 0.0, 1.0)
	_hp_trail_ratio = lerpf(_hp_trail_ratio, cur_r, minf(1.0, delta * 4.5))

	if post_rampage_weak_timer > 0.0:
		post_rampage_weak_timer = maxf(0.0, post_rampage_weak_timer - delta)
		if not is_infected_class and alive:
			hp = maxf(1.0, hp - max_hp * 0.025 * delta)
	if antibody_surge_timer > 0.0:
		antibody_surge_timer = maxf(0.0, antibody_surge_timer - delta)
		_ambient_light.color = Color("#29e3ff")
		_ambient_light.energy = 1.25 + sin(Time.get_ticks_msec() * 0.014) * 0.18
		if antibody_surge_timer <= 0.0:
			_ambient_light.color = class_aura_color if class_aura_color.a > 0.1 else Color("#6be8ff")
			_ambient_light.energy = 0.95
	if not is_infected_class and alive:
		if infection >= 80.0:
			hp = maxf(1.0, hp - max_hp * 0.030 * delta)
		elif infection >= 50.0:
			hp = maxf(1.0, hp - max_hp * 0.015 * delta)

	if _muzzle_timer > 0.0:
		_muzzle_timer -= delta
		_muzzle_light.energy = maxf(0.0, (_muzzle_timer / 0.07) * 2.4)
	if _invuln_timer > 0.0:
		_invuln_timer -= delta
		_flash_mat.set_shader_parameter("flash_amount", clampf(_invuln_timer / 0.18, 0.0, 1.0))

	queue_redraw()

func _draw() -> void:
	if drone_lv > 0:
		var hover: float = sin(float(Time.get_ticks_msec()) * 0.008) * 3.5
		var d_local: Vector2 = Vector2.from_angle(_drone_angle) * 62.0 + Vector2(0.0, -16.0 + hover)
		for b: Dictionary in _drone_beams:
			draw_line(b["from"] as Vector2, b["to"] as Vector2, Color("#ffd43b") if drone_lv >= 5 else Color("#29e3ff"), 3.2)
			draw_line(b["from"] as Vector2, b["to"] as Vector2, Color.WHITE, 1.2)
		draw_circle(d_local + Vector2(0.0, 22.0), 11.0, Color(0.0, 0.0, 0.0, 0.28))
		var dtex: Texture2D = _tex_drone_heavy if drone_lv >= 5 else _tex_drone_std
		var d_cnt: int = 2 if drone_lv >= 5 else 1
		for di: int in range(d_cnt):
			var dl: Vector2 = Vector2.from_angle(_drone_angle + PI * float(di)) * 62.0 + Vector2(0.0, -16.0 + hover)
			if dtex != null:
				draw_set_transform(dl, sin(float(Time.get_ticks_msec()) * 0.006 + float(di)) * 0.12, Vector2.ONE)
				draw_texture(dtex, -dtex.get_size() * 0.5)
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if _cast_pulse_timer > 0.0:
		var cu: float = clampf(_cast_pulse_timer / 0.28, 0.0, 1.0)
		var pc: Color = _cast_pulse_color
		pc.a = cu * 0.72
		draw_arc(Vector2(0.0, -6.0), 22.0 + (1.0 - cu) * 34.0, 0.0, TAU, 24, pc, 2.8)
	if _weapon_rarity_color.a > 0.05:
		var pulse: float = 0.72 + 0.28 * sin(float(Time.get_ticks_msec()) * 0.006)
		var rc: Color = _weapon_rarity_color
		rc.a = 0.42 * pulse
		draw_arc(Vector2(0.0, 26.0), 26.0, 0.0, TAU, 32, rc, 2.4)
		var rc_in: Color = _weapon_rarity_color
		rc_in.a = 0.16 * pulse
		draw_circle(Vector2(0.0, 26.0), 24.0, rc_in)
	if class_aura_color.a > 0.05:
		draw_arc(Vector2(0.0, 26.0), 25.0, 0.0, TAU, 24, class_aura_color, 2.2)
	if antibody_surge_timer > 0.0:
		var pulse_r: float = 31.0 + sin(Time.get_ticks_msec() * 0.016) * 3.5
		draw_arc(Vector2(0.0, 26.0), pulse_r, 0.0, TAU, 28, Color(0.16, 0.92, 1.0, 0.85), 3.2)
	if has_frost_shield:
		var hpts: PackedVector2Array = PackedVector2Array()
		var frot: float = float(Time.get_ticks_msec()) * 0.0022
		for hi: int in range(7):
			var ha: float = frot + TAU * float(hi) / 6.0
			hpts.append(Vector2(0.0, 2.0) + Vector2.from_angle(ha) * 36.0)
		draw_polyline(hpts, Color(0.55, 0.96, 1.0, 0.85), 3.0)

	# 精装双层血条 + 猩红护盾覆盖条
	var bar_w: float = 54.0
	var bar_h: float = 8.0
	var bx: float = -bar_w * 0.5
	var by: float = 38.0
	var ratio: float = clampf(hp / maxf(1.0, max_hp), 0.0, 1.0)
	var fill_col: Color = Color("#2ef292") if ratio > 0.55 else (Color("#ffb82e") if ratio > 0.28 else Color("#ff3358"))

	draw_rect(Rect2(bx - 1.5, by - 1.5, bar_w + 3.0, bar_h + 3.0), Color(0.04, 0.05, 0.08, 0.92), true)
	if _hp_trail_ratio > ratio:
		draw_rect(Rect2(bx, by, bar_w * _hp_trail_ratio, bar_h), Color(1.0, 0.92, 0.92, 0.85), true)
	draw_rect(Rect2(bx, by, bar_w * ratio, bar_h), fill_col, true)
	if blood_shield > 0.5:
		var sh_r: float = clampf(blood_shield / maxf(1.0, max_hp * 0.6), 0.0, 1.0)
		draw_rect(Rect2(bx, by - 3.5, bar_w * sh_r, 3.0), Color("#ff3358"), true)
	draw_rect(Rect2(bx, by, bar_w * ratio, 2.0), Color(1.0, 1.0, 1.0, 0.35), true)
	for seg: int in range(1, 4):
		var sx: float = bx + bar_w * (float(seg) / 4.0)
		draw_line(Vector2(sx, by), Vector2(sx, by + bar_h), Color(0.05, 0.07, 0.10, 0.7), 1.0)
	draw_rect(Rect2(bx - 1.5, by - 1.5, bar_w + 3.0, bar_h + 3.0), Color(0.68, 0.76, 0.86, 0.75), false, 1.2)

func add_infection(amount: float) -> void:
	if post_rampage_weak_timer > 0.0 and not is_infected_class:
		return
	infection = minf(100.0, infection + amount)
	if infection >= 100.0:
		if is_infected_class:
			infection = 100.0
			stats_changed.emit()
			return
		infection = 0.0
		post_rampage_weak_timer = 10.0
		rampage_count += 1
		rampage_triggered.emit(rampage_count)
		AudioHub.play("weakness", -2.0, 0.03, 200)
		overdrive_ended.emit()
		stats_changed.emit()

func trigger_muzzle_flash(dir: Vector2) -> void:
	_muzzle_light.position = dir * 28.0
	_muzzle_timer = 0.07

func take_damage(amount: float) -> void:
	if SaveManager.dev_god_mode:
		return
	if get_tree().paused: return
	if not alive or _invuln_timer > 0.0:
		return
	if dodge_chance > 0.0 and randf() < dodge_chance:
		_invuln_timer = 0.25
		if vfx != null:
			vfx.spawn_floating_text(global_position + Vector2(0.0, -28.0), "闪避!", Color("#c56cf0"), false)
		return
	if has_frost_shield:
		has_frost_shield = false
		frost_shield_cd = 12.0
		_invuln_timer = 0.45
		frost_shield_shattered.emit(global_position)
		AudioHub.play("frost", -4.0, 0.05, 100, 1.25)
		return
	var chip_taken: float = 1.12 if SaveManager.equipped_chip == "p_glass" else 1.0
	var dmg: float = amount * (1.0 - clampf(damage_reduction, 0.0, 0.75)) * get_infection_damage_taken_mult() * chip_taken
	if blood_shield > 0.0:
		var absorb: float = minf(blood_shield, dmg)
		blood_shield -= absorb
		dmg -= absorb
	hp = maxf(0.0, hp - dmg)
	_invuln_timer = 0.40
	add_infection(12.0)
	AudioHub.play("player_hit", -3.0, 0.08, 120)
	stats_changed.emit()
	if hp <= 0.0:
		if revives_left > 0:
			revives_left -= 1
			var rev_lv: int = SaveManager.get_talent_lv("revive")
			var heal_pct: float = 0.45 + float(rev_lv) * 0.065
			hp = max_hp * minf(0.95, heal_pct)
			_invuln_timer = 2.6 + float(rev_lv) * 0.25
			AudioHub.play("evolve", -2.0, 0.03, 150)
			revived.emit(revives_left)
		else:
			hp = 0.0
			alive = false
			died.emit()

func heal(amount: float, bypass_infection_debuff: bool = false) -> void:
	var eff_amt: float = amount
	if not bypass_infection_debuff and not is_infected_class:
		if post_rampage_weak_timer > 0.0:
			eff_amt *= 0.25
		elif infection >= 80.0:
			eff_amt *= 0.50
		elif infection >= 50.0:
			eff_amt *= 0.75
	var overflow: float = maxf(0.0, (hp + eff_amt) - max_hp)
	hp = minf(max_hp, hp + eff_amt)
	var has_blood_max: bool = weapons_ref != null and int(weapons_ref.call("get_passive_lv", "bloodcore")) >= 5
	if overflow > 0.0 and has_blood_max:
		blood_shield = minf(max_hp * 1.0, blood_shield + overflow)

func add_xp(amount: int) -> void:
	xp += maxi(1, int(roundf(float(amount) * xp_gain_mult)))
	while xp >= xp_to_next:
		xp -= xp_to_next
		level += 1
		xp_to_next = int(roundf(85.0 + float(level) * 58.0 + float(level * level) * 12.5 + maxf(0.0, float(level - 12)) * 85.0))
		AudioHub.play("levelup", -6.0, 0.03, 100)
		leveled_up.emit(level)
	stats_changed.emit()

func reset_transient_buffs() -> void:
	killstreak_dmg_mult = 1.0
	killstreak_spd_mult = 1.0
	biome_overcharge_active = false

func get_base_class_cd_mult() -> float:
	return _base_class_cd_mult

func get_effective_cd_mult() -> float:
	return maxf(0.32, _base_class_cd_mult * (0.80 if biome_overcharge_active else 1.0))

func get_effective_dmg_mult() -> float:
	return damage_mult * get_infection_damage_mult()

func get_infection_damage_mult() -> float:
	var base_m: float = 1.0
	if is_infected_class:
		base_m = 1.0 + floor(infection / 10.0) * 0.06
	elif post_rampage_weak_timer > 0.0:
		base_m = 0.50
	elif antibody_surge_timer > 0.0:
		base_m = 1.22
	return base_m * maxf(0.1, killstreak_dmg_mult)

func get_infection_damage_taken_mult() -> float:
	if is_infected_class:
		return 1.0
	if post_rampage_weak_timer > 0.0:
		return 1.45
	if infection >= 80.0:
		return 1.40
	if infection >= 50.0:
		return 1.20
	return 1.0

func get_infection_crit_bonus() -> float:
	if is_infected_class:
		return floor(infection / 10.0) * 0.025
	if post_rampage_weak_timer > 0.0:
		return -0.30
	return 0.0

func get_infection_stage_label() -> String:
	if is_infected_class:
		return "零号异变"
	if post_rampage_weak_timer > 0.0:
		return "致命虚弱!"
	if infection >= 80.0:
		return "重度感染!!"
	if infection >= 50.0:
		return "浅层侵蚀!"
	return "清醒期"

func apply_serum() -> bool:
	var was_clutch: bool = (not is_infected_class) and (infection >= 75.0 or post_rampage_weak_timer > 0.0)
	post_rampage_weak_timer = 0.0
	if is_infected_class:
		heal(max_hp * 0.35, true)
	else:
		infection = maxf(0.0, infection - 45.0)
		heal(max_hp * (0.32 if was_clutch else 0.25), true)
		if was_clutch:
			antibody_surge_timer = 4.0
	stats_changed.emit()
	return was_clutch

func grant_invuln(sec: float) -> void:
	_invuln_timer = maxf(_invuln_timer, sec)

func on_enemy_killed() -> void:
	if active_class_id == "phantom" and alive:
		blood_shield = minf(max_hp * 0.40, blood_shield + 2.5)
	if SaveManager.equipped_chip == "p_vamp" and alive:
		heal(0.8)
	if SaveManager.equipped_chip == "p_stack" and kills > 0 and kills % 100 == 0:
		damage_mult += 0.02
		stats_changed.emit()

func should_use_weapon_skin_for_class(cid: String) -> bool:
	if _active_weapon_skin_walk == "" or _active_weapon_skin_idle == "":
		return false
	if not ResourceLoader.exists(_active_weapon_skin_walk) or not ResourceLoader.exists(_active_weapon_skin_idle):
		return false
	var wcid: String = _active_weapon_skin_class_id
	# Universal / general weapons use their integrated skin across all classes
	if wcid == "" or wcid == "general" or wcid == "universal":
		return true
	# Class-owned weapons only replace the hero body when matching the selected class
	return wcid == cid

func set_class_skin(cid: String) -> void:
	if cid != "":
		active_class_id = cid
	# V31.0: If equipped weapon has an exact cross-class sprite for cid, upgrade seamlessly
	if cid != "" and _anim != null and not should_use_weapon_skin_for_class(cid):
		var eq_w: Dictionary = SaveManager.get_equipped_weapon_def()
		if not eq_w.is_empty():
			var exact_s: Dictionary = ArmoryWeaponSystem.get_skin_paths_for_class_and_weapon(cid, str(eq_w.get("id", "")))
			if not exact_s.is_empty():
				_active_weapon_skin_walk = str(exact_s["walk"])
				_active_weapon_skin_idle = str(exact_s["idle"])
				_active_weapon_skin_class_id = cid
				_weapon_rarity_color = eq_w.get("accent_color", Color.WHITE) as Color
	if should_use_weapon_skin_for_class(cid) and _anim != null:
		var wframes: SpriteFrames = AnimHelper.get_character_frames(_active_weapon_skin_walk, _active_weapon_skin_idle, 11.5)
		if wframes != null:
			_anim.sprite_frames = wframes
			_anim.play(&"walk")
		_apply_rim_and_halo(_weapon_rarity_color)
		return
	var w_path: String = "res://assets/sprites/hero_%s_walk4.png" % cid
	var i_path: String = "res://assets/sprites/hero_%s.png" % cid
	if ResourceLoader.exists(w_path) and ResourceLoader.exists(i_path) and _anim != null:
		_anim.sprite_frames = AnimHelper.get_character_frames(w_path, i_path, 12.0)
		_anim.play(&"walk")
	# Always preserve rarity halo + rim light for cross-class equipped weapons
	_apply_rim_and_halo(_weapon_rarity_color)

func apply_affix_bonuses(mods: Dictionary) -> void:
	var p_hp_m: float = clampf(float(mods.get("player_hp_mult", 1.0)), 0.4, 2.0)
	if not is_equal_approx(p_hp_m, 1.0):
		max_hp = maxf(50.0, roundf(max_hp * p_hp_m))
		hp = minf(hp, max_hp)
	var p_dmg_m: float = clampf(float(mods.get("player_dmg_mult", 1.0)), 0.5, 3.0)
	if not is_equal_approx(p_dmg_m, 1.0):
		damage_mult *= p_dmg_m
	var xp_m: float = clampf(float(mods.get("xp_mult", 1.0)), 0.5, 3.0)
	if not is_equal_approx(xp_m, 1.0):
		xp_gain_mult *= xp_m
	stats_changed.emit()

func get_weapon_pivot() -> Node2D:
	return weapon_pivot

func get_held_weapon_id() -> String:
	return _held_weapon_id

func _make_arm_forearm_texture() -> ImageTexture:
	var img: Image = Image.create(20, 10, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y: int in range(1, 9):
		for x: int in range(0, 19):
			var is_pad: bool = (x <= 5 and y >= 1 and y <= 8)
			var is_arm: bool = (x > 5 and x <= 17 and y >= 2 and y <= 7)
			if not (is_pad or is_arm):
				continue
			var edge: bool = (x == 0 or x == 17 or (is_pad and (y == 1 or y == 8)) or (is_arm and (y == 2 or y == 7)))
			if edge:
				img.set_pixel(x, y, Color(0.06, 0.08, 0.11, 0.98))
			elif x >= 11 and x <= 15:
				img.set_pixel(x, y, Color(0.84, 0.89, 0.95, 1.0))
			elif y <= 3:
				img.set_pixel(x, y, Color(0.74, 0.80, 0.88, 1.0))
			else:
				img.set_pixel(x, y, Color(0.54, 0.60, 0.68, 1.0))
	return ImageTexture.create_from_image(img)

func _apply_weapon_form_anchor(attack_form: int) -> void:
	if weapon_sprite == null:
		return
	if attack_form == int(WeaponData.AttackForm.MELEE_SLASH):
		_held_base_pos = Vector2(11.0, 0.0)
		weapon_sprite.offset = Vector2(42.0, 0.0)
	elif attack_form == int(WeaponData.AttackForm.SPELL_ZONE) or attack_form == int(WeaponData.AttackForm.SUMMON) or attack_form == int(WeaponData.AttackForm.ORBIT_BOOMERANG):
		_held_base_pos = Vector2(10.0, -1.0)
		weapon_sprite.offset = Vector2(22.0, 0.0)
	else:
		_held_base_pos = Vector2(12.0, -1.0)
		weapon_sprite.offset = Vector2(28.0, 0.0)

func _make_tactical_glove_texture() -> ImageTexture:
	var img: Image = Image.create(14, 10, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y: int in range(1, 9):
		for x: int in range(1, 13):
			var edge: bool = (x == 1 or x == 12 or y == 1 or y == 8)
			if edge:
				img.set_pixel(x, y, Color(0.08, 0.10, 0.14, 0.96))
			elif y <= 3:
				img.set_pixel(x, y, Color(0.78, 0.84, 0.92, 1.0))
			elif x >= 8:
				img.set_pixel(x, y, Color(0.55, 0.62, 0.72, 1.0))
			else:
				img.set_pixel(x, y, Color(0.66, 0.72, 0.80, 1.0))
	return ImageTexture.create_from_image(img)

func _refresh_hand_grip_tint() -> void:
	if hand_grip_sprite == null:
		return
	var col: Color = Color(0.28, 0.36, 0.46, 1.0)
	match active_class_id:
		"bio":
			col = Color(0.42, 0.20, 0.24, 1.0)
		"demo":
			col = Color(0.46, 0.28, 0.16, 1.0)
		"mech":
			col = Color(0.20, 0.38, 0.48, 1.0)
		"phantom":
			col = Color(0.32, 0.24, 0.46, 1.0)
		"infected":
			col = Color(0.22, 0.40, 0.24, 1.0)
	hand_grip_sprite.modulate = col
	if arm_forearm_sprite != null:
		arm_forearm_sprite.modulate = col

func _apply_weapon_tex_scale(tx: Texture2D) -> void:
	if weapon_sprite == null or tx == null:
		return
	var is_sq: bool = tx.get_height() >= int(float(tx.get_width()) * 0.85)
	weapon_sprite.scale = Vector2(0.16, 0.16) if is_sq else Vector2(0.18, 0.18)
	weapon_sprite.modulate = Color(0.84, 0.85, 0.88, 1.0)
	if arm_forearm_sprite != null:
		arm_forearm_sprite.visible = false
	if hand_grip_sprite != null:
		hand_grip_sprite.visible = false
		_refresh_hand_grip_tint()

func set_held_weapon_override(tex_path: String, accent_col: Color = Color.WHITE) -> void:
	_held_override_tex = tex_path
	_held_override_accent = accent_col
	if weapon_sprite != null and tex_path != "" and ResourceLoader.exists(tex_path):
		var tx: Texture2D = load(tex_path) as Texture2D
		weapon_sprite.texture = tx
		weapon_sprite.visible = false
		if tx != null:
			_apply_weapon_tex_scale(tx)
		elif hand_grip_sprite != null:
			hand_grip_sprite.visible = false

func apply_armory_weapon_bonuses(w_def: Dictionary, is_class_match: bool = true) -> void:
	if w_def.is_empty():
		return
	var use_b: Dictionary = w_def if is_class_match else ArmoryWeaponSystem.get_base_generic_bonuses(w_def)
	var hp_b: float = float(use_b.get("hp_bonus", 0.0))
	if hp_b > 0.0:
		max_hp = roundf(max_hp * (1.0 + hp_b))
		hp = max_hp
	var spd_b: float = float(use_b.get("spd_bonus", 0.0))
	if spd_b > 0.0:
		move_speed *= (1.0 + spd_b)
	var dmg_b: float = float(use_b.get("dmg_bonus", 0.0))
	if dmg_b > 0.0:
		damage_mult += dmg_b
	if is_class_match:
		var crit_b: float = float(use_b.get("crit_bonus", 0.0))
		if crit_b > 0.0:
			base_crit_bonus += crit_b
		var cd_b: float = float(use_b.get("cd_bonus", 0.0))
		if cd_b > 0.0:
			_base_class_cd_mult = maxf(0.45, _base_class_cd_mult * (1.0 - cd_b))
	stats_changed.emit()

func set_held_weapon(weapon_id: String, tex_path: String, attack_form: int = 0) -> void:
	_held_weapon_id = weapon_id
	_held_attack_form = attack_form
	if weapon_sprite == null:
		return
	var use_path: String = _held_override_tex if (_held_override_tex != "" and ResourceLoader.exists(_held_override_tex)) else tex_path
	if use_path != "" and ResourceLoader.exists(use_path):
		var tx: Texture2D = load(use_path) as Texture2D
		weapon_sprite.texture = tx
		weapon_sprite.visible = false
		if tx != null:
			_apply_weapon_form_anchor(attack_form)
			_apply_weapon_tex_scale(tx)
		elif hand_grip_sprite != null:
			hand_grip_sprite.visible = false
	else:
		weapon_sprite.visible = false
		if hand_grip_sprite != null:
			hand_grip_sprite.visible = false

func play_weapon_attack(attack_form: int, dir: Vector2, is_super: bool = false, accent: Color = Color("#29e3ff")) -> void:
	var d: Vector2 = dir.normalized() if dir.length_squared() > 0.001 else aim_dir
	_weapon_anim_form = attack_form
	if attack_form == int(WeaponData.AttackForm.MELEE_SLASH):
		_weapon_anim_max = 0.18
		_weapon_anim_timer = 0.18
		_weapon_swing_sign = -_weapon_swing_sign
		_weapon_lunge = d * (9.0 if is_super else 6.0)
		if _anim != null:
			_anim.scale = Vector2(0.86, 0.66)
			_anim.rotation = (-0.14 if _facing_left else 0.14)
	elif attack_form == int(WeaponData.AttackForm.PROJECTILE):
		_weapon_anim_max = 0.12
		_weapon_anim_timer = 0.12
		_weapon_recoil = 7.5 if is_super else 5.0
		_weapon_lunge = -d * (3.8 if is_super else 2.2)
		trigger_muzzle_flash(d)
		if _anim != null:
			_anim.scale = Vector2(0.82, 0.68)
	elif attack_form == int(WeaponData.AttackForm.SPELL_ZONE):
		_weapon_anim_max = 0.24
		_weapon_anim_timer = 0.24
		_cast_pulse_timer = 0.28
		_cast_pulse_color = accent
		if _anim != null:
			_anim.scale = Vector2(0.66, 0.84)
	elif attack_form == int(WeaponData.AttackForm.SUMMON):
		_weapon_anim_max = 0.26
		_weapon_anim_timer = 0.26
		_cast_pulse_timer = 0.28
		_cast_pulse_color = accent
	elif attack_form == int(WeaponData.AttackForm.ORBIT_BOOMERANG):
		_weapon_anim_max = 0.22
		_weapon_anim_timer = 0.22
		_weapon_lunge = d * 3.5

func set_weapon_skin(skin_path_walk: String, skin_path_idle: String, accent_col: Color = Color(0.0, 0.0, 0.0, 0.0), weapon_class_id: String = "") -> void:
	_active_weapon_skin_walk = skin_path_walk
	_active_weapon_skin_idle = skin_path_idle
	_active_weapon_skin_class_id = weapon_class_id
	_weapon_rarity_color = accent_col
	_apply_rim_and_halo(accent_col)
	if active_class_id != "" and not should_use_weapon_skin_for_class(active_class_id):
		# V31.0: Upgrade seamlessly if an exact cross-class sprite exists for active_class_id
		var eq_w: Dictionary = SaveManager.get_equipped_weapon_def()
		if not eq_w.is_empty() and str(eq_w.get("class_id", "")) == weapon_class_id:
			var exact_s: Dictionary = ArmoryWeaponSystem.get_skin_paths_for_class_and_weapon(active_class_id, str(eq_w.get("id", "")))
			if not exact_s.is_empty():
				skin_path_walk = str(exact_s["walk"])
				skin_path_idle = str(exact_s["idle"])
				_active_weapon_skin_walk = skin_path_walk
				_active_weapon_skin_idle = skin_path_idle
				_active_weapon_skin_class_id = active_class_id
	if active_class_id != "" and not should_use_weapon_skin_for_class(active_class_id):
		# Cross-class weapon: keep current class default sprite while retaining halo + rim
		var cw_path: String = "res://assets/sprites/hero_%s_walk4.png" % active_class_id
		var ci_path: String = "res://assets/sprites/hero_%s.png" % active_class_id
		if _anim != null and ResourceLoader.exists(cw_path) and ResourceLoader.exists(ci_path):
			_anim.sprite_frames = AnimHelper.get_character_frames(cw_path, ci_path, 12.0)
			_anim.play(&"idle")
	elif _anim != null and skin_path_walk != "" and skin_path_idle != "" and ResourceLoader.exists(skin_path_walk) and ResourceLoader.exists(skin_path_idle):
		var frames: SpriteFrames = AnimHelper.get_character_frames(skin_path_walk, skin_path_idle, 11.5)
		if frames != null:
			_anim.sprite_frames = frames
			_anim.play(&"idle")
	if weapon_pivot != null:
		weapon_pivot.visible = false
	if weapon_sprite != null:
		weapon_sprite.visible = false
	if arm_forearm_sprite != null:
		arm_forearm_sprite.visible = false
	if hand_grip_sprite != null:
		hand_grip_sprite.visible = false

func clear_weapon_skin() -> void:
	_active_weapon_skin_walk = ""
	_active_weapon_skin_idle = ""
	_active_weapon_skin_class_id = ""
	_weapon_rarity_color = Color(0.0, 0.0, 0.0, 0.0)
	_apply_rim_and_halo(Color(0.0, 0.0, 0.0, 0.0))
	if active_class_id != "":
		apply_class_base_stats(active_class_id)

func _make_rarity_halo_texture() -> ImageTexture:
	var sz: int = 128
	var img: Image = Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var c: float = float(sz - 1) * 0.5
	for y: int in range(sz):
		for x: int in range(sz):
			var dx: float = (float(x) - c) / c
			var dy: float = (float(y) - c) / c
			var r: float = sqrt(dx * dx + dy * dy)
			var ring: float = exp(-pow((r - 0.72) / 0.14, 2.0)) * 0.85
			var core: float = maxf(0.0, (0.72 - r) / 0.72) * 0.16
			var a: float = clampf(ring + core, 0.0, 1.0)
			if r > 0.98:
				a = 0.0
			img.set_pixel(x, y, Color(1.0, 1.0, 1.0, a))
	return ImageTexture.create_from_image(img)

func _apply_rim_and_halo(accent_col: Color) -> void:
	var has_accent: bool = accent_col.a > 0.05
	var halo_col: Color = accent_col if has_accent else Color("#9fb0c4")
	var halo_alpha: float = 0.44 if has_accent else 0.28
	if _rarity_halo != null:
		_rarity_halo.modulate = Color(halo_col.r, halo_col.g, halo_col.b, halo_alpha)
	if _flash_mat != null:
		_flash_mat.set_shader_parameter("rim_strength", 0.60 if has_accent else 0.48)
		_flash_mat.set_shader_parameter("rim_color", halo_col)
		_flash_mat.set_shader_parameter("brightness_lift", 1.14 if has_accent else 1.12)
