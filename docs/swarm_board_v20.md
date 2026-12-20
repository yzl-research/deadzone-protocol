# Deadzone Protocol V20.0 Swarm Board

## Milestone Goal
全游戏暗钢切角金属 UI 统一 + 全局冷钛银字体配色收敛（仅保留稀有度等级色）+ 升级 `metallic_text.gdshader` 金属蚀刻冲压字体 + 主界面按钮间距/内边距精修。

## File Ownership Map
- **Role 1 (UI Theme & Shader Engineer)**: `scripts/ui_theme_helper.gd`, `shaders/metallic_text.gdshader`
- **Role 2 (Main UI & Modals Engineer)**: `scripts/main.gd`
- **Role 3 (Sub-Widget UI Engineer)**: `scripts/bounty_modal_ui.gd`, `scripts/result_dps_panel.gd`, `scripts/boss_hud_widget.gd`, `scripts/killstreak_hud_badge.gd`, `scripts/status_badges.gd`
- **Role 4 (QA Verifier)**: `tests/v20_audit_runner.gd`

## Status
- Role 1: DONE (`UiThemeHelper` 统一样式工厂 + `metallic_text.gdshader` 拉丝冷钢顶缘高光/阴刻凹槽升级)
- Role 2: DONE (主界面、HUD、战术暂停与其余弹窗全量接入暗钢切角 `StyleBoxTexture`、清理暂停弹窗 Emoji、收敛全局文字为冷钛银并优化主界面按钮间距与内边距)
- Role 3: DONE (子组件右上角战绩框切角钢板化，悬赏/结算/Boss/连杀字色统一收敛为冷钛银)
- Role 4: DONE (全部 15 套测试在 `720x1280` 与 `450x800` 双分辨率通过，单分辨率 389 项断言 0 失败、0 报错、0 警告)
