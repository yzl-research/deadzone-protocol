# Deadzone Protocol V22.0 Swarm Board

## Milestone Goal
16 枚暗黑废土漫画风强化图标切片替换 + 职业契约/强化/商城卡片重构为「内嵌凹陷装甲头像槽」（消除外侧悬空竖条与末行压边）+ `rim_outline.gdshader` 人物/头像边缘高亮 + 冷钛银文字微提亮。

## File Ownership Map
- **Role 1 (Icon Atlas Slicer)**: `artifacts/file_generation/ttl=63d/intermediate/slice_v22_icons.py`, `assets/ui/icons/*.png`
- **Role 2 (Shader & Contrast Engineer)**: `shaders/rim_outline.gdshader`, `scripts/ui_theme_helper.gd`
- **Role 3 (Card Layout & Avatar Slot Engineer)**: `scripts/main.gd`
- **Role 4 (QA Verifier)**: `tests/v22_audit_runner.gd`

## Status
- Role 1: DONE (两张 4×2 废土漫画图集共 16 枚 `128×128` 透明 PNG 图标已切片去背并导入 Godot)
- Role 2: DONE (新增 `rim_outline.gdshader` 边缘高亮着色器与 `make_avatar_slot_style`，冷钛银正文提亮至 `#DCE4EE` / 次级 `#B0BCC9`)
- Role 3: DONE (移除卡片外侧 5px 悬空竖条，改为内嵌凹陷装甲头像槽；加大卡片高度与下内边距消除末行压框；`??? · 禁忌档案 #00` 统一接入暗钢切角框；`_load_icon_tex` 自动映射全部 16 枚废土漫画图标)
- Role 4: DONE (全部 17 套测试在 `720x1280` 与 `450x800` 双分辨率通过，单分辨率 410 项断言 0 失败、0 报错、0 警告)
