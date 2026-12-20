# Deadzone Protocol V15.0 Swarm Board

## Milestone Goal
彻底解决局内人物与武器视觉脱节问题：去枪空手化主角精灵图 + 武器比例校准（45%~55% 身高）+ 挂点回缩 + 战术手套握持遮罩层 + 受击 Shader 与暗调融合。

## File Ownership Map
- **Role 1 (Hero Sprite Cleaner)**: `assets/sprites/hero_*.png`, `assets/sprites/hero_*_walk4.png`, `artifacts/file_generation/ttl=63d/intermediate/clean_hero_guns.py`
- **Role 2 (Player Visual Fusion Engineer)**: `scripts/survivor_player.gd`
- **Role 3 (QA Verifier)**: `tests/v15_audit_runner.gd`, `tests/v13_audit_runner.gd`, `tests/v14_audit_runner.gd` (read-only on production code)

## Status
- Role 1: DONE
- Role 2: DONE
- Role 3: DONE
