# Swarm Board — Deadzone Protocol V13.0 (Launch Readiness)

## Milestone Goal
V13.0 上线终验闭环：**断点续玩武器恢复 + Android >=42dp 触控热区与主界面出战武器展示 + 方形/横版贴图比例自适应 + 特效层次优化 + 导出版本号同步**

## File Ownership Map (Strict Exclusive Boundaries)
| Role | Owner | Exclusive Files / Directories | Forbidden |
| :--- | :--- | :--- | :--- |
| Serializer Engineer | 存档工蜂 | `scripts/mid_run_serializer.gd` | `scripts/main.gd`, `tests/` |
| Player Visual Engineer | 挂点工蜂 | `scripts/survivor_player.gd` | `scripts/main.gd`, `tests/` |
| VFX Engineer | 特效工蜂 | `scripts/vfx_manager.gd` | `scripts/main.gd`, `tests/` |
| UI/UX Integrator | 集成工蜂 | `scripts/main.gd` | `tests/` |
| Release Engineer | 发布工蜂 | `export_presets.cfg` | `scripts/`, `tests/` |
| QA Verifier | 独立 QA | `tests/v13_audit_runner.gd` (只测不改业务代码) | `scripts/*.gd`, `export_presets.cfg` |

## Status
- [x] Role 1: Serializer Engineer
- [x] Role 2: Player Visual Engineer
- [x] Role 3: VFX Engineer
- [x] Role 4: UI/UX Integrator
- [x] Role 5: Release Engineer
- [x] Role 6: Independent QA
