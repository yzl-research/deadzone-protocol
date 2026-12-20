# Deadzone Protocol — V26.0 Swarm Board

## 目标
全工程残余旧圆角 `StyleBoxFlat` 彻底清零 + 弹窗安全内边距修复（重点：`系统设置`、`战术芯片三选一`、`隐私政策`、通用 `× 关闭` 按钮、成就/悬赏/图鉴/结算/Boss血条/新手引导/模式选择/Lv.2 刷新与双拿按钮）。

## 角色与文件独占边界

| 角色 | 独占文件 | 状态 |
| :--- | :--- | :--- |
| Coordinator | `docs/swarm_board_v26.md` | DONE |
| UI Engineer | `scripts/main.gd`, `scripts/bounty_modal_ui.gd`, `scripts/result_dps_panel.gd`, `scripts/boss_hud_widget.gd`, `scripts/onboarding_guide.gd` | DONE |
| Independent QA | `tests/v26_audit_runner.gd` + 全部 20 套历史套件（双分辨率 `720x1280` & `450x800`） | PENDING |
