# Deadzone Protocol V17.0 Swarm Board

## Milestone Goal
金属浮雕字体质感（`metallic_text.gdshader`）+ 九宫格 `StyleBoxTexture` 边距与图标尺寸彻底修正 + `<` / `>` 战术箭头去畸变。

## File Ownership Map
- **Role 1 (Shader & 9-Slice Calibrator)**: `shaders/metallic_text.gdshader`, `assets/ui/tactical/btn_steel.png`, `assets/ui/tactical/btn_deploy_red.png`
- **Role 2 (UI Layout & Metallic Text Integrator)**: `scripts/main.gd`
- **Role 3 (QA Verifier)**: `tests/v17_audit_runner.gd` (read-only on production code)

## Status
- Role 1: DONE
- Role 2: DONE
- Role 3: DONE
