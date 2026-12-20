# Swarm Board — Deadzone Protocol V10.0

## Milestone Goal
第一步改造（V10.0）：**模块化武器系统重构 + 角色手持武器挂点与攻击动画框架**
- 模块化武器架构：`WeaponData` + `AttackBehavior` + `AttackContext` + `WeaponRegistry`
- 角色手持挂点：`WeaponPivot` + `WeaponSprite` + 分形态攻击动画与视觉反馈
- 独立手持武器贴图：`assets/sprites/weapons/*.png` + 近战刀光/法阵脉冲贴图
- 全量回归 + V10.0 专项 QA 验收（双分辨率 `720x1280` & `450x800`，0 失败、0 报错、0 警告）

## File Ownership Map (Strict Exclusive Boundaries)
| Role | Owner | Exclusive Files / Directories | Forbidden |
| :--- | :--- | :--- | :--- |
| Visual Artist | 美术工蜂 | `assets/sprites/weapons/*.png`, `assets/vfx/vfx_melee_slash.png`, `assets/vfx/vfx_spell_pulse.png` | `scripts/`, `tests/` |
| Weapon Architect | 武器架构师 | `scripts/weapons/weapon_data.gd`, `scripts/weapons/attack_context.gd`, `scripts/weapons/attack_behavior.gd`, `scripts/weapons/weapon_registry.gd`, `scripts/weapon_system.gd` | `scripts/survivor_player.gd`, `scripts/main.gd`, `tests/` |
| Player & Anim Engineer | 角色动画工蜂 | `scripts/survivor_player.gd` | `scripts/weapon_system.gd`, `scripts/main.gd`, `tests/` |
| Integrator | 集成工蜂 | `scripts/main.gd` | `tests/` |
| QA Verifier | 独立 QA | `tests/v10_audit_runner.gd` (只测不改业务代码) | `scripts/*.gd`, `assets/` |

## Frozen Interface Contracts
1. `WeaponData` (`scripts/weapons/weapon_data.gd`, `class_name WeaponData extends Resource`):
   - `enum AttackForm { PROJECTILE, MELEE_SLASH, SPELL_ZONE, SUMMON, ORBIT_BOOMERANG }`
   - `enum AnimStyle { RECOIL_GUN, SWING_BLADE, CAST_PULSE, SUMMON_TERMINAL, SPIN_ORBIT }`
   - Fields: `id`, `display_name`, `heavy_name`, `synergy_name`, `pair_passive`, `is_mutant`, `attack_form`, `anim_style`, `category_tags`, `base_damage`, `damage_per_lv`, `super_damage`, `base_cd`, `cd_per_lv`, `min_cd`, `super_cd`, `base_range`, `base_count`, `super_count`, `base_pierce`, `held_texture_path`, `super_held_texture_path`, `projectile_texture_path`, `super_projectile_texture_path`, `accent_color`
2. `AttackContext` (`scripts/weapons/attack_context.gd`, `class_name AttackContext extends RefCounted`):
   - Fields: `dmg_mult`, `cd_mult`, `crit_chance`, `crit_dmg_mult`, `pierce_bonus`, `ricochet_count`, `split_count`, `aoe_mult`, `extra_projectiles`, `lifesteal_to_shield`, `chain_explode_chance`, `force_crit`, `chip_id`, `class_id`, `custom_flags: Dictionary`
   - Methods: `compute_damage(base_dmg, is_crit)`, `roll_crit()`, `apply_chip(chip_id)`, `duplicate_ctx()`
3. `WeaponSystem` (`scripts/weapon_system.gd`):
   - Preserves 100% of existing public vars, signals (`evolved`, `dual_synergy_unlocked`, `combat_event`), and methods (`get_weapon_lv`, `get_passive_lv`, `is_super`, `has_dual_synergy`, `upgrade_weapon`, `upgrade_passive`, `enter_mutant_mode`, `upgrade_mutant_skill`, `get_effective_damage_mult`, `get_effective_cd_mult`, `get_synergy_counts`, `get_weapon_dmg_breakdown`, `get_top_weapon_dmg_summary`, `record_weapon_dmg`, `on_zombie_killed`, etc.).
   - Adds `signal weapon_attacked(weapon_id: String, attack_form: int, aim_dir: Vector2, is_super: bool)` and `get_weapon_data(wid: String) -> WeaponData`, `get_primary_weapon_id() -> String`, `get_attack_context() -> AttackContext`, `get_attack_behavior() -> AttackBehavior`.
4. `SurvivorPlayer` (`scripts/survivor_player.gd`):
   - Adds `weapon_pivot: Node2D`, `weapon_sprite: Sprite2D`.
   - Adds `set_held_weapon(weapon_id: String, tex_path: String, attack_form: int = 0) -> void`
   - Adds `play_weapon_attack(attack_form: int, dir: Vector2, is_super: bool = false, accent: Color = Color.WHITE) -> void`
   - Adds `get_weapon_pivot() -> Node2D`, `get_held_weapon_id() -> String`

## Status
- [x] Role 1: Visual Artist (`assets/sprites/weapons/*`, `assets/vfx/*`)
- [x] Role 2: Weapon Architect (`scripts/weapons/*`, `scripts/weapon_system.gd`)
- [x] Role 3: Player & Anim Engineer (`scripts/survivor_player.gd`)
- [x] Role 4: Integrator (`scripts/main.gd`)
- [x] Role 5: Independent QA (`tests/v10_audit_runner.gd` + full 242+ regression at 720x1280 & 450x800)
