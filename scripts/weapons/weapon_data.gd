class_name WeaponData
extends Resource

enum AttackForm {
	PROJECTILE,
	MELEE_SLASH,
	SPELL_ZONE,
	SUMMON,
	ORBIT_BOOMERANG
}

enum AnimStyle {
	RECOIL_GUN,
	SWING_BLADE,
	CAST_PULSE,
	SUMMON_TERMINAL,
	SPIN_ORBIT
}

@export var id: String = ""
@export var display_name: String = ""
@export var heavy_name: String = ""
@export var synergy_name: String = ""
@export var pair_passive: String = ""
@export var is_mutant: bool = false
@export var attack_form: AttackForm = AttackForm.PROJECTILE
@export var anim_style: AnimStyle = AnimStyle.RECOIL_GUN
@export var category_tags: Array[String] = []

@export var base_damage: float = 20.0
@export var damage_per_lv: float = 4.0
@export var super_damage: float = 40.0
@export var base_cd: float = 1.0
@export var cd_per_lv: float = 0.08
@export var min_cd: float = 0.2
@export var super_cd: float = 0.5
@export var base_range: float = 480.0
@export var base_count: int = 1
@export var super_count: int = 3
@export var base_pierce: int = 1

@export var held_texture_path: String = ""
@export var super_held_texture_path: String = ""
@export var projectile_texture_path: String = ""
@export var super_projectile_texture_path: String = ""
@export var accent_color: Color = Color("#29e3ff")

func get_effective_held_texture(is_super_state: bool) -> String:
	if is_super_state and super_held_texture_path != "":
		return super_held_texture_path
	return held_texture_path

func get_level_damage(lv: int, is_super_state: bool) -> float:
	if is_super_state:
		return super_damage
	return base_damage + float(maxi(0, lv)) * damage_per_lv

func get_level_cd(lv: int, is_super_state: bool) -> float:
	if is_super_state:
		return maxf(min_cd, super_cd)
	return maxf(min_cd, base_cd - float(maxi(0, lv)) * cd_per_lv)
