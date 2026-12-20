# Deadzone Protocol — V23.0 Swarm Board

## 目标
全量残余旧样式清零（主界面 `◀`/`▶` 箭头按钮、撤离弹窗、右上角遥测框、连杀徽章）+ 精准定位并升级“细青色大圆圈 + 中心黄点”（`weapon_system.gd` 中高压电弧 Lv.5 `_storm_zones` 等离子风暴环）+ `vfx_manager.gd` 非爆炸扩散环柔化 + 低清贴图排查。

## 角色与文件独占边界

| 角色 | 独占文件 | 状态 |
| :--- | :--- | :--- |
| Coordinator | `docs/swarm_board_v23.md` | DONE |
| Art/VFX Engineer | `scripts/weapon_system.gd`, `scripts/vfx_manager.gd`, `assets/ui/tactical/btn_arrow_steel.png`, `assets/vfx/vfx_plasma_orb.png`, `assets/sprites/missile.png` | DONE |
| UI Engineer | `scripts/ui_theme_helper.gd`, `scripts/main.gd`, `scripts/killstreak_hud_badge.gd`, `scripts/status_badges.gd` | DONE |
| Independent QA | `tests/v23_audit_runner.gd`, `tests/v17_audit_runner.gd` (18 suites verified) | DONE |

## 验收结果
- `smoke_test_runner`: `720x1280` & `450x800` → PASSED=37 FAILED=0
- `v23_audit_runner`: `720x1280` & `450x800` → PASSED=16 FAILED=0
- `v22_audit_runner`..`v8_audit_runner` & `stress_audit_runner`: 全部 0 失败、0 脚本错误、0 警告（含 `v17_audit_runner` 双分辨率 PASSED=9 FAILED=0）。
