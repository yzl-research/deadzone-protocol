# 游戏开发蜂群协作看板 — V9.0 上线级打磨 (Ship-Ready)

## 1. 里程碑目标 (Milestone Goal)

- **当前阶段**：`M4 上线准入 / V9.0 Ship-Ready`
- **目标引擎与平台**：`Godot 4.7.2 (GL Compatibility)，Android 竖屏 (720x1280 / 450x800)`
- **本阶段核心目标**：
  1. 全面提升画面层次与战斗爽感（战区环境微粒氛围、Boss/精英轮廓光环、护盾受击/破盾视听反馈、进化/协同全屏边缘脉冲）。
  2. 落实移动端性能、续航与触控合规（`Engine.max_fps = 60` 防降频、新手引导跳过按钮与设置按钮触控热区 >= 42dp、`export_presets.cfg` 版本号升级至 `9.0.0`）。
  3. 完善局外结算闭环（结算页展示词缀倍率与每日悬赏可领奖提示）。
- **门禁放行标准**：`720x1280` 与 `450x800` 双分辨率下全量冒烟测试、历史回归套件、V8.0 及 V9.0 专项测试 100% 通过（0 失败、0 脚本报错、0 警告）。

## 2. 成员与文件所有权表 (Active Roster & File Ownership)

| 角色 / 代号 | 职责简述 | 独占拥有文件 / 目录 (Write) | 状态 |
| :--- | :--- | :--- | :--- |
| `coordinator` | 看板、契约与门禁签核 | `docs/swarm_board_v9.0.md` | 进行中 |
| `release-ops` | Android 导出配置版本号与合规核验 | `export_presets.cfg` | 待开工 |
| `art-audio-feel` | 环境氛围微粒、全屏脉冲、护盾音效与特效 | `scripts/vfx_manager.gd`, `scripts/audio_hub.gd` | 待开工 |
| `gameplay-dev` | Boss/精英光环轮廓与护盾受击/破盾音效联动 | `scripts/zombie_unit.gd` | 待开工 |
| `ui-ux-dev` | 新手引导触控热区 >=42dp 升级 | `scripts/onboarding_guide.gd` | 待开工 |
| `integrator` | `main.gd` 单点集成（60FPS上限、战区氛围、结算词缀/悬赏提示、设置按钮热区） | `scripts/main.gd` | 等待前置模块 |
| `qa-verifier` | 独立双分辨率无头验收与 V9.0 专项测试 | `tests/v9_audit_runner.gd` | 待命 |

## 3. 接口契约登记 (Interface Contracts)

| 契约编号 | 提供方 | 消费方 | 契约摘要 | 状态 |
| :--- | :--- | :--- | :--- | :--- |
| `C-04` | `art-audio-feel` | `gameplay-dev`, `integrator` | `VfxManager.set_biome_atmosphere(biome_id: String) -> void`, `VfxManager.trigger_screen_pulse(col: Color, peak_alpha: float = 0.20, dur: float = 0.35) -> void`, `VfxManager.trigger_stagger_break(pos: Vector2) -> void`; `AudioHub.play_shield_hit_sfx() -> void`, `AudioHub.play_shield_break_sfx() -> void` | 已冻结 |
