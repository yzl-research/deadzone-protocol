# Swarm Board — V27.0

- **Status**: DONE
- **Milestone**: V27.0 — 全部 18 把军械武器一体式外观补齐 + 重开/返菜单/重启自动保留宠物与武器方案
- **Roles & Exclusive Ownership**:
  - `art-pipeline`: `assets/sprites/skins/skin_*`（12 张新 4 帧行走精灵表去背/去绿幕、脚底对齐、`144×144` & `576×144`）
  - `gameplay-integrator`: `scripts/weapons/armory_weapon_system.gd`（补齐剩余 12 把 `integrated_skin_id`）、`scripts/main.gd`（移除 2 处清空 `SaveManager.equipped_pet` 的重置语句）
  - `qa-verifier`: `tests/v27_audit_runner.gd` + 全量 22 套 `720×1280` 与核心 `450×800` 双分辨率回归
