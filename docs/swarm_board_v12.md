# Swarm Board — Deadzone Protocol V12.0

## Milestone Goal
V12.0 全面改造：**局外武器商城系统（军械与伙伴商城） + 高清武器贴图重绘（128×64/128×128） + 高稀有度武器/宠物专属震撼特效 + 存档升级与重启装备保留**

## File Ownership Map (Strict Exclusive Boundaries)
| Role | Owner | Exclusive Files / Directories | Forbidden |
| :--- | :--- | :--- | :--- |
| Weapon Visual Artist | 武器美术工蜂 | `assets/sprites/weapons/*.png` (高清重绘与高阶专属贴图) | `scripts/`, `tests/` |
| Armory & Save Engineer | 军械与存档工蜂 | `scripts/weapons/armory_weapon_system.gd`, `scripts/save_manager.gd` | `scripts/main.gd`, `scripts/vfx_manager.gd`, `tests/` |
| VFX Engineer | 特效工蜂 | `scripts/vfx_manager.gd` | `scripts/main.gd`, `scripts/pet_system.gd`, `tests/` |
| Pet VFX & Combat Engineer | 宠物特效工蜂 | `scripts/pet_system.gd` | `scripts/main.gd`, `scripts/vfx_manager.gd`, `tests/` |
| Weapon & Player Engineer | 武器与挂点工蜂 | `scripts/weapons/weapon_registry.gd`, `scripts/weapon_system.gd`, `scripts/survivor_player.gd` | `scripts/main.gd`, `scripts/save_manager.gd`, `tests/` |
| Integrator | 集成工蜂 | `scripts/main.gd` (统一综合商城 UI、开局武器/外观注入、存档联动) | `tests/` |
| QA Verifier | 独立 QA | `tests/v12_audit_runner.gd` (只测不改业务代码) | `scripts/*.gd`, `assets/` |

## Frozen Interface Contracts
1. `ArmoryWeaponSystem` (`scripts/weapons/armory_weapon_system.gd`):
   - `static func get_weapon_defs() -> Array[Dictionary]`
   - `static func get_weapon_def(wid: String) -> Dictionary`
   - `static func get_rarity_color(rarity: String) -> Color`
   - `static func get_rarity_name(rarity: String) -> String`
   - `static func get_upgrade_cost(rarity: String, current_lv: int) -> int`
   - `const MAX_WEAPON_LV: int = 5`
   - Each weapon dict has: `id`, `name`, `rarity` (`"blue"|"pink"|"gold"`), `category` (`"class"|"general"`), `class_id`, `class_name`, `cost`, `base_weapon_id`, `held_texture`, `accent_color`, `desc`, `dmg_bonus`, `cd_bonus`, `crit_bonus`, `hp_bonus`, `spd_bonus`, `vfx_tag`.
2. `SaveManager` (`SAVE_VERSION = 7`):
   - `owned_weapons: Array[String]`, `equipped_weapon: String`, `weapon_levels: Dictionary`
   - `is_weapon_owned(wid: String) -> bool`
   - `get_weapon_level(wid: String) -> int`
   - `get_weapon_upgrade_cost(wid: String) -> int`
   - `buy_or_equip_weapon(wid: String, cost: int) -> bool`
   - `upgrade_weapon(wid: String) -> bool`
   - `get_equipped_weapon_def() -> Dictionary`
   - `load_data()` restores `equipped_pet` (if owned) and `equipped_weapon` (if owned) instead of clearing `equipped_pet`.
3. `VfxManager`:
   - `spawn_energy_trail(pos: Vector2, vel: Vector2, color: Color, width: float = 5.0, life: float = 0.22) -> void`
   - `spawn_crescent_afterimage(pos: Vector2, angle: float, radius: float, color: Color) -> void`
   - `spawn_ground_rune(pos: Vector2, radius: float, color: Color, duration: float = 0.85) -> void`
   - `spawn_sky_strike(pos: Vector2, color: Color, radius: float = 64.0) -> void`
   - `spawn_dragon_beam(start_pos: Vector2, angle: float, length: float, color: Color) -> void`
4. `SurvivorPlayer`:
   - `set_held_weapon_override(tex_path: String, accent_col: Color) -> void`
   - `WeaponSprite` uses `TEXTURE_FILTER_LINEAR` and calibrated scale for `128x64` / `128x128` textures.

## Status
- [x] Role 1: Weapon Visual Artist
- [x] Role 2: Armory & Save Engineer
- [x] Role 3: VFX Engineer
- [x] Role 4: Pet VFX & Combat Engineer
- [x] Role 5: Weapon & Player Engineer
- [x] Role 6: Integrator
- [x] Role 7: Independent QA
