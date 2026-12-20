# Deadzone Protocol V21.0 Swarm Board

## Milestone Goal
全量统一 Lv.2 强化卡 / 军械与伙伴商城卡片与按钮为暗钢切角九宫格风格（稀有度改用内嵌侧边微光灯条表达）+ 切片接入首批 6 套神兵一体式 4 帧行走精灵表 + 非神兵武器稀有度脚底光环区分。

## File Ownership Map
- **Role 1 (Mythic Skin Slicer)**: `artifacts/file_generation/ttl=63d/intermediate/slice_v21_skins.py`, `assets/sprites/skins/*.png`
- **Role 2 (Armory & Player Skin Engineer)**: `scripts/weapons/armory_weapon_system.gd`, `scripts/survivor_player.gd`
- **Role 3 (Shop & Upgrade Dark Steel UI Engineer)**: `scripts/main.gd`
- **Role 4 (QA Verifier)**: `tests/v21_audit_runner.gd`

## Status
- Role 1: DONE (6 套神兵一体式 `144×144` 待机与 `576×144` 4 帧行走透明精灵表全部切片去背、脚底基线对齐并完成 Godot `--import`)
- Role 2: DONE (`ArmoryWeaponSystem` 绑定 6 把神兵 `integrated_skin_id`，`SurvivorPlayer` 新增 `set_weapon_skin` / `clear_weapon_skin` 及非神兵稀有度脚底脉动光环，全程保持外挂武器层隐藏)
- Role 3: DONE (Lv.2 强化卡与军械/宠物商城全部卡片、页签、筛选与操作按钮统一接入暗钢切角 `StyleBoxTexture` + 内嵌 5px 稀有度侧边灯条，并标注 `【专属一体式造型】` / `【专属稀有度光环】`)
- Role 4: DONE (全部 16 套测试在 `720x1280` 与 `450x800` 双分辨率通过，单分辨率 399 项断言 0 失败、0 报错、0 警告)
