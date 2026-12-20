extends Node

var _passed: int = 0
var _failed: int = 0

func _check(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		printerr("[V26 AUDIT FAIL] " + msg)

func _find_by_name(root: Node, target_name: String) -> Node:
	if root.name == target_name:
		return root
	for c: Node in root.get_children():
		var found: Node = _find_by_name(c, target_name)
		if found != null:
			return found
	return null

func _find_label_containing(root: Node, needle: String) -> Label:
	if root is Label and (root as Label).text.find(needle) != -1:
		return root as Label
	for c: Node in root.get_children():
		var found: Label = _find_label_containing(c, needle)
		if found != null:
			return found
	return null

func _ready() -> void:
	call_deferred("_run_all")

func _run_all() -> void:
	var main_sc: PackedScene = load("res://scenes/main.tscn") as PackedScene
	var main_n: Node = main_sc.instantiate()
	get_tree().root.add_child(main_n)
	await get_tree().process_frame
	await get_tree().process_frame

	# 1. System Settings modal checks
	var st_panel: PanelContainer = _find_by_name(main_n, "SettingsPanel") as PanelContainer
	_check(st_panel != null, "SettingsPanel exists")
	if st_panel != null:
		var st_sb: StyleBox = st_panel.get_theme_stylebox("panel")
		_check(st_sb is StyleBoxTexture, "SettingsPanel uses StyleBoxTexture")
		if st_sb is StyleBoxTexture:
			_check(st_sb.content_margin_left >= 40.0, "SettingsPanel content_margin_left >= 40 (got %.1f)" % st_sb.content_margin_left)
			_check(st_sb.content_margin_top >= 30.0, "SettingsPanel content_margin_top >= 30 (got %.1f)" % st_sb.content_margin_top)
		var st_grid: GridContainer = _find_by_name(st_panel, "SettingsToggleGrid") as GridContainer
		_check(st_grid != null and st_grid.columns == 2, "SettingsToggleGrid is a 2-column GridContainer")
		if st_grid != null:
			_check(st_grid.get_child_count() == 4, "SettingsToggleGrid has 4 toggle buttons")
		var st_close: Button = _find_by_name(st_panel, "SettingsCloseBtn") as Button
		_check(st_close != null and st_close.get_theme_stylebox("normal") is StyleBoxTexture, "SettingsCloseBtn uses StyleBoxTexture")
		var st_priv: Button = _find_by_name(st_panel, "SettingsPrivacyBtn") as Button
		_check(st_priv != null and st_priv.get_theme_stylebox("normal") is StyleBoxTexture, "SettingsPrivacyBtn uses StyleBoxTexture")
		if st_priv != null:
			_check(st_priv.text.find("🔒") == -1, "SettingsPrivacyBtn strips lock emoji")
		var st_title: Label = _find_label_containing(st_panel, "系统设置")
		_check(st_title != null and st_title.text.find("⚙") == -1, "Settings title strips gear emoji")

	# 2. Tactical Chip 3-Pick modal checks
	if main_n.has_method("_open_chip_modal"):
		main_n._open_chip_modal()
		await get_tree().process_frame
	var chip_panel: PanelContainer = _find_by_name(main_n, "ChipModalPanel") as PanelContainer
	_check(chip_panel != null, "ChipModalPanel exists")
	if chip_panel != null:
		var cp_sb: StyleBox = chip_panel.get_theme_stylebox("panel")
		_check(cp_sb is StyleBoxTexture, "ChipModalPanel uses StyleBoxTexture")
		if cp_sb is StyleBoxTexture:
			_check(cp_sb.content_margin_left >= 40.0, "ChipModalPanel content_margin_left >= 40 (got %.1f)" % cp_sb.content_margin_left)
		var cp_close: Button = _find_by_name(chip_panel, "ChipModalCloseBtn") as Button
		_check(cp_close != null and cp_close.get_theme_stylebox("normal") is StyleBoxTexture, "ChipModalCloseBtn uses StyleBoxTexture")
		var cp_reroll: Button = _find_by_name(chip_panel, "ChipRerollBtn") as Button
		_check(cp_reroll != null and cp_reroll.get_theme_stylebox("normal") is StyleBoxTexture, "ChipRerollBtn uses StyleBoxTexture")
		if cp_reroll != null:
			_check(cp_reroll.text.find("🎲") == -1, "ChipRerollBtn strips dice emoji")
		var cp_title: Label = _find_label_containing(chip_panel, "战术芯片")
		_check(cp_title != null and cp_title.text.find("🧩") == -1, "ChipModal title strips puzzle emoji")
		var card_btns: Array = []
		for b: Node in chip_panel.find_children("*", "Button", true, false):
			if b != cp_close and b != cp_reroll:
				if (b as Button).get_theme_stylebox("normal") is StyleBoxTexture:
					var bars: Array = b.find_children("*", "ColorRect", true, false)
					if bars.size() > 0:
						card_btns.append(b)
		_check(card_btns.size() >= 3, "All 3 chip cards use StyleBoxTexture + rarity ColorRect bar (found %d)" % card_btns.size())

	# 3. Privacy Policy modal checks
	if main_n.has_method("_open_privacy_modal"):
		main_n._open_privacy_modal()
		await get_tree().process_frame
	var priv_panel: PanelContainer = _find_by_name(main_n, "PrivacyPanel") as PanelContainer
	_check(priv_panel != null, "PrivacyPanel exists")
	if priv_panel != null:
		var pr_sb: StyleBox = priv_panel.get_theme_stylebox("panel")
		_check(pr_sb is StyleBoxTexture, "PrivacyPanel uses StyleBoxTexture")
		if pr_sb is StyleBoxTexture:
			_check(pr_sb.content_margin_left >= 40.0, "PrivacyPanel content_margin_left >= 40 (got %.1f)" % pr_sb.content_margin_left)
		var pr_title: Label = _find_label_containing(priv_panel, "隐私")
		_check(pr_title != null and pr_title.text.find("🔒") == -1, "PrivacyPanel title strips lock emoji")

	# 4. BossHudWidget, ResultDpsPanel, OnboardingGuide, BountyModalUI StyleBoxTexture checks
	var boss_hud_sc: Script = load("res://scripts/boss_hud_widget.gd") as Script
	_check(boss_hud_sc != null, "boss_hud_widget.gd compiles cleanly")
	if boss_hud_sc != null:
		var bh: Node = boss_hud_sc.new()
		main_n.add_child(bh)
		await get_tree().process_frame
		var bh_sb: StyleBox = (bh as Control).get_theme_stylebox("panel")
		_check(bh_sb is StyleBoxTexture, "BossHudWidget uses StyleBoxTexture")
		if bh.has_method("update_boss"):
			bh.call("update_boss", 500.0, 1000.0, 2, 0.5, false, false)
			bh.call("update_boss", 150.0, 1000.0, 3, 0.0, false, true)
		bh.queue_free()

	var dps_sc: Script = load("res://scripts/result_dps_panel.gd") as Script
	_check(dps_sc != null, "result_dps_panel.gd compiles cleanly")
	if dps_sc != null:
		var dp: Node = dps_sc.new()
		main_n.add_child(dp)
		await get_tree().process_frame
		var dp_sb: Variant = dp.call("_make_card_style") if dp.has_method("_make_card_style") else (dp as Control).get_theme_stylebox("panel")
		_check(dp_sb is StyleBoxTexture, "ResultDpsPanel uses StyleBoxTexture")
		dp.queue_free()

	var ob_sc: Script = load("res://scripts/onboarding_guide.gd") as Script
	_check(ob_sc != null, "onboarding_guide.gd compiles cleanly")
	if ob_sc != null:
		var ob: Node = ob_sc.new()
		main_n.add_child(ob)
		await get_tree().process_frame
		if ob.has_method("_apply_step_visuals"):
			ob.call("_apply_step_visuals", 0)
			ob.call("_apply_step_visuals", 2)
		var ob_card: PanelContainer = ob.get("_card") as PanelContainer
		_check(ob_card != null and ob_card.get_theme_stylebox("panel") is StyleBoxTexture, "OnboardingGuide card uses StyleBoxTexture")
		ob.queue_free()

	var bty_sc: Script = load("res://scripts/bounty_modal_ui.gd") as Script
	_check(bty_sc != null, "bounty_modal_ui.gd compiles cleanly")

	# 5. Edge buttons converted to StyleBoxTexture
	if main_n._airdrop_edge_btn != null:
		_check(main_n._airdrop_edge_btn.get_theme_stylebox("normal") is StyleBoxTexture, "airdrop edge btn uses StyleBoxTexture")
	if main_n._serum_edge_btn != null:
		_check(main_n._serum_edge_btn.get_theme_stylebox("normal") is StyleBoxTexture, "serum edge btn uses StyleBoxTexture")

	print("[V26 AUDIT] PASSED=%d FAILED=%d" % [_passed, _failed])
	main_n.queue_free()
	await get_tree().process_frame
	get_tree().quit(0 if _failed == 0 else 1)
