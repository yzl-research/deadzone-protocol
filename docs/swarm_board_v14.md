# Swarm Board — Deadzone Protocol V14.0

## Milestone Goal
V14.0：**暗黑废土漫画风高清武器图集切片与全量替换 + 主界面极简化重构（释放主角插画、收纳设置弹窗、三格出战槽+芯片弹窗）**

## File Ownership Map (Strict Exclusive Boundaries)
| Role | Owner | Exclusive Files / Directories | Forbidden |
| :--- | :--- | :--- | :--- |
| Weapon Art Slicer | 武器美术切片工蜂 | `assets/sprites/weapons/*.png` | `scripts/`, `tests/` |
| Player Scale Engineer | 挂点校准工蜂 | `scripts/survivor_player.gd` | `scripts/main.gd`, `tests/` |
| Minimalist UI Engineer | 主界面重构工蜂 | `scripts/main.gd` | `scripts/survivor_player.gd`, `tests/` |
| QA Verifier | 独立 QA | `tests/v14_audit_runner.gd` (及UI结构适配校验) | `scripts/*.gd`, `assets/` |

## Status
- [ ] Role 1: Weapon Art Slicer
- [ ] Role 2: Player Scale Engineer
- [ ] Role 3: Minimalist UI Engineer
- [ ] Role 4: Independent QA
