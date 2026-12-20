# Deadzone Protocol — V24.0 Swarm Board

## 目标
使用 `watermarked_img_4985104395602627991.jpg`（4×2 废土漫画风高清图集）精确切片、四边漫水去背并替换最后 8 张 `<=48px` 低清贴图，同时等比校准所有绘制缩放确保局内视觉大小与碰撞范围一致，通过双分辨率 QA 验收并交付 `deadzone_protocol_v24.0_godot_project.zip`。

## 角色与文件独占边界

| 角色 | 独占文件 | 状态 |
| :--- | :--- | :--- |
| Coordinator | `docs/swarm_board_v24.md` | DONE |
| Art Pipeline | `assets/sprites/{blade_crescent,drone_std,saw_blade,turret_base,molotov_bottle,pickup_xp_blue,pickup_xp_purple,pickup_xp_gold}.png` | DONE |
| Gameplay/VFX | `scripts/weapon_system.gd`, `scripts/pickup_manager.gd` | DONE |
| Independent QA | `tests/v24_audit_runner.gd` + 全部 19 套测试套件 | DONE |

## 验收结果
- 全部 19 套套件 0 失败、0 脚本错误、0 警告（含 `smoke_test_runner` 37/37、`v24_audit_runner` 44/44、`v23_audit_runner` 16/16、`v22_audit_runner` 11/11、`v17_audit_runner` 9/9 在 `720x1280` 与 `450x800` 双分辨率通过）。
- 已通过暗色底图复查确认 `saw_blade.png` 中央轴孔与 `molotov_bottle.png` 瓶口火焰间封闭白块均已清空，无白底残留、无白边。
