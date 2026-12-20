# 游戏开发蜂群协作看板 — V8.0 迭代打磨

## 1. 里程碑目标 (Milestone Goal)

- **当前阶段**：`M4 上线准入 / V8.0 迭代打磨`
- **目标引擎与平台**：`Godot 4.7.2 (GL Compatibility)，目标端：Android 竖屏 (720x1280 / 450x800)`
- **本阶段核心目标**：
  1. 新增**每日悬赏 / 挑战词缀系统**（局外长线目标、词缀叠加/结算奖励、存档持久化与 UI 展示/领奖闭环）。
  2. 强化**武器进化与羁绊触发专属音效及打击反馈**（视听冲击力、防抢声与性能保护）。
  3. 同步排查并优化残留的 Android 移动端触控、UI 自适应、性能或状态机细节问题。
- **明确不做清单 (Out of Scope)**：不新增主线关卡地图、不改动现有 37 项冒烟与 159 项压测基线的既有数值平衡。
- **门禁放行标准**：Godot 4.7.2 无头引擎下于 `720x1280` 与 `450x800` 双分辨率通过全量冒烟测试、历史回归套件及 V8.0 专项测试（0 失败、0 脚本报错、0 警告）。

## 2. 成员与文件所有权表 (Active Roster & File Ownership)

| 角色 / 代号 | 职责简述 | 独占拥有文件 / 目录 (Write) | 只读依赖范围 (Read-Only) | 当前状态 |
| :--- | :--- | :--- | :--- | :--- |
| `coordinator` | 维护看板、冻结契约、门禁签核 | `docs/swarm_board_v8.0.md` | 全部 | 进行中 |
| `content-dev` | 每日悬赏与词缀定义、存档持久化与迁移 | `scripts/bounty_affix_system.gd`, `scripts/save_manager.gd`, `scripts/mid_run_serializer.gd` | `scripts/meta_milestones.gd` | 待开工 |
| `art-audio-feel` | 进化/羁绊专属音效、防抢声优先保护、打击反馈 | `scripts/audio_hub.gd`, `scripts/vfx_manager.gd` | `scripts/weapon_system.gd` | 待开工 |
| `gameplay-dev` | 词缀战斗数值接入、武器进化/羁绊音效信号路由 | `scripts/zombie_spawner.gd`, `scripts/survivor_player.gd`, `scripts/weapon_system.gd` | 契约 `C-01`, `C-02` | 待开工 |
| `ui-ux-dev` | 每日悬赏与挑战词缀弹窗 UI（双分辨率零溢出） | `scripts/bounty_modal_ui.gd` | 契约 `C-01`, `C-03` | 待开工 |
| `integrator` | 单点接入 `main.gd`（菜单入口、Android返回键、安全区、结算闭环） | `scripts/main.gd` | 全部模块契约 | 等待前置模块 |
| `qa-verifier` | 独立双分辨率无头验收与 V8.0 专项回归 | `tests/**`, `qa/reports/v8.0_qa_report.md` | 全部生产源码（只读） | 待命 |

## 3. 接口契约登记 (Interface Contracts)

| 契约编号 | 提供方 | 消费方 | 契约摘要（信号 / 方法签名 / 数据结构） | 状态 |
| :--- | :--- | :--- | :--- | :--- |
| `C-01` | `content-dev` | `gameplay-dev`, `ui-ux-dev`, `integrator` | `BountyAffixSystem` 静态 API：`get_affix_defs() -> Array[Dictionary]`, `get_combined_affix_mods(affix_ids: Array[String]) -> Dictionary` (`hp_mult`, `dmg_mult`, `spd_mult`, `spawn_mult`, `elite_mult`, `player_hp_mult`, `player_dmg_mult`, `xp_mult`, `coin_mult`, `score_mult`), `get_daily_bounties(date_str: String) -> Array[Dictionary]`, `evaluate_bounty_progress(def: Dictionary, daily_state: Dictionary) -> Dictionary` (`progress`, `target`, `completed`, `claimed`, `claimable`)；`SaveManager` 字段与方法：`active_affixes: Array[String]`, `daily_bounty_state: Dictionary`, `toggle_affix(id: String) -> bool`, `record_bounty_progress(delta: Dictionary) -> void`, `claim_bounty(id: String) -> int`, `claim_all_bounties() -> Dictionary`, `get_bounty_summary() -> Dictionary`, `ensure_daily_bounties_current(date_str: String = "") -> void` | 已冻结 |
| `C-02` | `art-audio-feel` | `gameplay-dev`, `integrator` | `AudioHub.play_evolution_sfx(weapon_id: String = "") -> void`, `AudioHub.play_synergy_sfx(synergy_id: String = "") -> void`, `AudioHub.is_priority_sfx(sname: String) -> bool`；`VfxManager.trigger_evolution_impact(pos: Vector2) -> void`, `VfxManager.trigger_synergy_impact(pos: Vector2) -> void` | 已冻结 |
| `C-03` | `ui-ux-dev` | `integrator` | `BountyModalUI` (`class_name BountyModalUI extends Control`): `signal closed()`, `signal data_changed()`, `setup(owner_main: Node) -> void`, `open_modal() -> void`, `close_modal() -> void`, `is_modal_open() -> bool`, `rebuild() -> void` | 已冻结 |

## 4. 缺陷闭环日志 (Defect Loop Log)

| 缺陷编号 | 级别 | 发现者 | 责任人 | 问题描述与定位 | 状态 | 轮次 |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| 无 | - | - | - | - | - | - |

## 5. 门禁签核清单 (Gate Sign-off Checklist)

### M4 上线准入 (V8.0)

- [ ] 每日悬赏生成、跨日重置、局内/局外进度累计、领奖与一键领奖闭环通过验证
- [ ] 挑战词缀多选叠加、局内属性生效、MidRun 恢复与结算废土币/得分倍率通过验证
- [ ] 武器进化与羁绊触发具备专属多层次音效、防抢声优先保护与打击反馈（含性能上限保护）
- [ ] Android 返回键、虚拟摇杆安全区与双分辨率（`720x1280` & `450x800`）UI 零溢出/零重叠
- [ ] 全量冒烟测试 + 历史回归 + V8.0 专项测试在双分辨率下 0 失败、0 脚本报错、0 警告
