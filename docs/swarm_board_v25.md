# Deadzone Protocol — V25.0 Swarm Board

## 目标
底部左侧 `军械` 按钮重命名为 `商城`；重构上方 3 个装备槽交互职责：`武器` 槽打开「我的武器仓库」(`_open_warehouse_modal("weapons")`)，`宠物` 槽打开「我的宠物仓库」(`_open_warehouse_modal("pets")`)，均仅展示已拥有物品、支持出战/卸下（武器含强化升级 Lv.1–5）、空状态提示与 `前往商城` 跳转按钮；`芯片` 槽保持随机刷新三选一。

## 角色与文件独占边界

| 角色 | 独占文件 | 状态 |
| :--- | :--- | :--- |
| Coordinator | `docs/swarm_board_v25.md` | DONE |
| UI Engineer | `scripts/main.gd` | DONE |
| Independent QA | `tests/v25_audit_runner.gd` + 全部 19 套历史套件（双分辨率 `720x1280` & `450x800`） | DONE |

## 验收结果
- 全部 20 套测试套件 0 失败、0 脚本错误、0 警告。
- `smoke_test_runner`: `720x1280` & `450x800` → PASSED=37 FAILED=0
- `v25_audit_runner`: `720x1280` & `450x800` → PASSED=25 FAILED=0
- `v24_audit_runner`: `720x1280` & `450x800` → PASSED=44 FAILED=0
- `v23_audit_runner`: `720x1280` & `450x800` → PASSED=16 FAILED=0
- `v22_audit_runner`: `720x1280` & `450x800` → PASSED=11 FAILED=0
- `v17_audit_runner`: `720x1280` & `450x800` → PASSED=9 FAILED=0
