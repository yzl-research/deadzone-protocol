# Deadzone Protocol V19.0 Swarm Board

## Milestone Goal
彻底取消外挂分离武器，全面切换为 6 套一体式双手持械 4 帧行走动画精灵表，保留本体攻击反馈与打击感。

## File Ownership Map
- **Role 1 (Integrated Hero Sheet Slicer)**: `assets/sprites/hero_*.png`, `assets/sprites/hero_*_walk4.png`, `artifacts/file_generation/ttl=63d/intermediate/slice_v19_heroes.py`
- **Role 2 (Player Animation & Feel Engineer)**: `scripts/survivor_player.gd`
- **Role 3 (QA Verifier)**: `tests/v19_audit_runner.gd` (read-only on production code)

## Status
- Role 1: DONE (6 套一体式待机 `144×144` 与 4 帧行走 `576×144` 透明精灵表已切片、脚底基线对齐并完成 Godot `--import`)
- Role 2: DONE (隐藏外挂 `weapon_pivot`/`weapon_sprite`/`arm_forearm_sprite`/`hand_grip_sprite`，保留兼容属性并强化 `_anim` 攻击挤压拉伸、前倾突刺回弹与枪口闪光)
- Role 3: DONE (14 套测试全量双分辨率 `720x1280` & `450x800` 顺序回归全部通过：0 失败、0 脚本报错、0 警告)
