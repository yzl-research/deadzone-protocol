# GitHub Actions 自动试玩与真机截图指南（5 步上手）

1. **新建私有仓库**：在 GitHub 点击 `New repository`，选择 **Private**，创建空仓库。
2. **解压并推送代码**：将 `deadzone_protocol_v51.1_godot_project.zip` 解压到仓库目录（确保包含 `.github/workflows/godot_auto_qa.yml` 和 `.gitignore` 两个隐藏文件），执行 `git add . && git commit -m "v51.1" && git push`。
3. **打开 Actions 面板**：在仓库顶部点击 **Actions** → 选中 **Godot Auto QA & Playtest Screenshots** → 可直接等待自动触发，或点 **Run workflow** 手动运行。
4. **等待 2~3 分钟**：云端会自动安装中文字体与虚拟显示器、下载 Godot、运行审计与自动试玩脚本并截取 9 张真机画面。
5. **下载验收包**：运行完成后在页面底部 **Artifacts** 下载 `qa-report`（保留 7 天，避免占满免费额度），把里面的 **`qa_contact_sheet.jpg`** 和 **`godot_run.log`** 发给 AI 复核即可。

> 如需切换 Godot 版本，只需修改 `.github/workflows/godot_auto_qa.yml` 中 `GODOT_VERSION` 一行。
