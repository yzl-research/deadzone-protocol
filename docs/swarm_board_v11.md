# Swarm Board — Deadzone Protocol V11.0

## Milestone Goal
第二步改造（V11.0）：**五大职业深度机制分化 + 职业专属强化卡池 + 补齐生化羁绊 + 攻击形态与视听升级**

## File Ownership Map (Strict Exclusive Boundaries)
| Role | Owner | Exclusive Files / Directories | Forbidden |
| :--- | :--- | :--- | :--- |
| Visual Artist | 美术工蜂 | `assets/ui/icon_perk_*.png`, `assets/vfx/vfx_demo_rune.png` | `scripts/`, `tests/` |
| Perk & Context Designer | 强化卡架构师 | `scripts/weapons/perk_registry.gd`, `scripts/weapons/attack_context.gd` | `scripts/main.gd`, `scripts/class_system.gd`, `tests/` |
| Weapon & Synergy Engineer | 武器协同工蜂 | `scripts/weapon_system.gd` | `scripts/class_system.gd`, `scripts/main.gd`, `tests/` |
| Class Mechanics Engineer | 职业机制工蜂 | `scripts/class_system.gd` | `scripts/weapon_system.gd`, `scripts/main.gd`, `tests/` |
| Serializer Engineer | 存档工蜂 | `scripts/mid_run_serializer.gd` | `scripts/main.gd`, `tests/` |
| Integrator | 集成工蜂 | `scripts/main.gd` | `tests/` |
| QA Verifier | 独立 QA | `tests/v11_audit_runner.gd` (只测不改业务代码) | `scripts/*.gd`, `assets/` |

## Status
- [x] Role 1: Visual Artist
- [x] Role 2: Perk & Context Designer
- [x] Role 3: Weapon & Synergy Engineer
- [x] Role 4: Class Mechanics Engineer
- [x] Role 5: Serializer Engineer
- [x] Role 6: Integrator
- [x] Role 7: Independent QA
