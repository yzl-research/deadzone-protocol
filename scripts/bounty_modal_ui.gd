class_name BountyModalUI
extends Control

signal closed()
signal data_changed()

var _coins_lbl: Label = null
var _content_box: VBoxContainer = null
var _panel: PanelContainer = null

func _init() -> void:
	name = "BountyModalUI"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS

func setup(_owner_main: Node = null) -> void:
	if _content_box != null:
		return
	var bg: ColorRect = ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.05, 0.04, 0.03, 0.92)
	add_child(bg)

	var margin: MarginContainer = MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_top", 28)
	margin.add_theme_constant_override("margin_bottom", 28)
	add_child(margin)

	_panel = PanelContainer.new()
	_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	UiThemeHelper.apply_steel_panel(_panel, 46.0, 42.0)
	margin.add_child(_panel)

	var root_vbox: VBoxContainer = VBoxContainer.new()
	root_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_theme_constant_override("separation", 12)
	_panel.add_child(root_vbox)

	var hdr: HBoxContainer = HBoxContainer.new()
	hdr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_theme_constant_override("separation", 10)
	root_vbox.add_child(hdr)

	var title_lbl: Label = Label.new()
	title_lbl.text = "每日悬赏 · 挑战词缀"
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_lbl.clip_text = true
	title_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	title_lbl.add_theme_font_size_override("font_size", 22)
	title_lbl.modulate = UiThemeHelper.TEXT_TITLE
	hdr.add_child(title_lbl)

	_coins_lbl = Label.new()
	_coins_lbl.text = "0 废土币"
	_coins_lbl.add_theme_font_size_override("font_size", 16)
	_coins_lbl.modulate = UiThemeHelper.TEXT_TITLE
	hdr.add_child(_coins_lbl)

	var close_btn: Button = Button.new()
	close_btn.name = "CloseBountyModalBtn"
	close_btn.focus_mode = Control.FOCUS_NONE
	close_btn.text = "关闭"
	close_btn.custom_minimum_size = Vector2(104.0, 46.0)
	close_btn.add_theme_font_size_override("font_size", 16)
	UiThemeHelper.apply_slot_button(close_btn, UiThemeHelper.TEXT_DANGER, UiThemeHelper.TEXT_PRIMARY, 14.0, 8.0, 2.0)
	close_btn.pressed.connect(close_modal)
	hdr.add_child(close_btn)

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root_vbox.add_child(scroll)

	_content_box = VBoxContainer.new()
	_content_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content_box.add_theme_constant_override("separation", 12)
	scroll.add_child(_content_box)

func open_modal() -> void:
	setup()
	rebuild()
	visible = true
	AudioHub.play("xp", -8.0, 0.04, 40)

func close_modal() -> void:
	if not visible:
		return
	visible = false
	AudioHub.play("xp", -9.0, 0.04, 40)
	closed.emit()

func is_modal_open() -> bool:
	return visible

func rebuild() -> void:
	if _content_box == null:
		return
	SaveManager.ensure_daily_bounties_current()
	if _coins_lbl != null:
		_coins_lbl.text = "%d 废土币" % SaveManager.scrap_coins
	for c: Node in _content_box.get_children():
		c.queue_free()

	var summary: Dictionary = SaveManager.get_bounty_summary()
	var d_str: String = str(summary.get("date", ""))

	# Section 1: Daily Bounties
	var sec1_lbl: Label = Label.new()
	sec1_lbl.text = "今日悬赏 (%s) · 完成 %d/%d" % [d_str, int(summary.get("completed", 0)), int(summary.get("total", 3))]
	sec1_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sec1_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sec1_lbl.add_theme_font_size_override("font_size", 17)
	sec1_lbl.modulate = UiThemeHelper.TEXT_ACCENT
	_content_box.add_child(sec1_lbl)

	var claimable_cnt: int = int(summary.get("claimable", 0))
	if claimable_cnt > 0:
		var claim_all_btn: Button = Button.new()
		claim_all_btn.name = "ClaimAllBountiesBtn"
		claim_all_btn.focus_mode = Control.FOCUS_NONE
		claim_all_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		claim_all_btn.custom_minimum_size = Vector2(0.0, 50.0)
		claim_all_btn.text = "一键领取全部悬赏 (%d项 · +%d 废土币)" % [claimable_cnt, int(summary.get("claimable_coins", 0))]
		claim_all_btn.add_theme_font_size_override("font_size", 16)
		UiThemeHelper.apply_steel_button(claim_all_btn, 18.0, 10.0, Color(1.16, 1.06, 0.80, 1.0), UiThemeHelper.TEXT_TITLE)
		claim_all_btn.pressed.connect(func() -> void:
			var res: Dictionary = SaveManager.claim_all_bounties()
			if int(res.get("count", 0)) > 0:
				AudioHub.play("evolve", -4.0, 0.04, 120)
				rebuild()
				data_changed.emit()
		)
		_content_box.add_child(claim_all_btn)

	for b_def: Dictionary in BountyAffixSystem.get_daily_bounties(d_str):
		var bid: String = str(b_def.get("id", ""))
		var prog: Dictionary = BountyAffixSystem.evaluate_bounty_progress(b_def, SaveManager.daily_bounty_state)
		var is_claimed: bool = bool(prog.get("claimed", false))
		var is_claimable: bool = bool(prog.get("claimable", false))

		var card: PanelContainer = PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var slot_border: Color = UiThemeHelper.TEXT_POSITIVE if is_claimable else (UiThemeHelper.TEXT_MUTED if is_claimed else UiThemeHelper.TEXT_ACCENT)
		card.add_theme_stylebox_override("panel", UiThemeHelper.make_inner_slot_style(20.0, 14.0, slot_border, UiThemeHelper.SLOT_IRON, 3.0))
		_content_box.add_child(card)

		var row: HBoxContainer = HBoxContainer.new()
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 12)
		card.add_child(row)

		var info: VBoxContainer = VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_theme_constant_override("separation", 4)
		row.add_child(info)

		var name_lbl: Label = Label.new()
		name_lbl.text = "%s  (%d/%d)" % [str(b_def.get("name", "")), int(prog.get("progress", 0)), int(prog.get("target", 1))]
		name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		name_lbl.add_theme_font_size_override("font_size", 17)
		name_lbl.modulate = UiThemeHelper.TEXT_MUTED if is_claimed else UiThemeHelper.TEXT_PRIMARY
		info.add_child(name_lbl)

		var desc_lbl: Label = Label.new()
		desc_lbl.text = str(b_def.get("desc", ""))
		desc_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_lbl.add_theme_font_size_override("font_size", 15)
		desc_lbl.modulate = UiThemeHelper.TEXT_SECONDARY
		info.add_child(desc_lbl)

		var rew_lbl: Label = Label.new()
		rew_lbl.text = "奖励 +%d 废土币" % int(b_def.get("reward_coins", 0))
		rew_lbl.add_theme_font_size_override("font_size", 14)
		rew_lbl.modulate = UiThemeHelper.TEXT_MUTED if is_claimed else UiThemeHelper.TEXT_POSITIVE
		info.add_child(rew_lbl)

		var btn: Button = Button.new()
		btn.name = "ClaimBounty_" + bid
		btn.focus_mode = Control.FOCUS_NONE
		btn.custom_minimum_size = Vector2(112.0, 48.0)
		btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		btn.add_theme_font_size_override("font_size", 15)
		if is_claimed:
			btn.text = "已领取"
			btn.disabled = true
			UiThemeHelper.apply_steel_button(btn, 14.0, 8.0, Color(0.76, 0.90, 0.85, 0.92), UiThemeHelper.TEXT_POSITIVE)
			btn.add_theme_color_override("font_disabled_color", UiThemeHelper.TEXT_POSITIVE)
			btn.add_theme_stylebox_override("disabled", UiThemeHelper.make_steel_btn_style(14.0, 8.0, Color(0.76, 0.90, 0.85, 0.92)))
		elif is_claimable:
			btn.text = "领取"
			UiThemeHelper.apply_steel_button(btn, 14.0, 8.0, Color(1.18, 1.06, 0.78, 1.0), UiThemeHelper.TEXT_TITLE)
			btn.pressed.connect(func() -> void:
				if SaveManager.claim_bounty(bid) > 0:
					AudioHub.play("evolve", -4.0, 0.04, 120)
					rebuild()
					data_changed.emit()
			)
		else:
			btn.text = "进行中"
			btn.disabled = true
			UiThemeHelper.apply_steel_button(btn, 14.0, 8.0, Color(0.80, 0.86, 0.94, 0.90), UiThemeHelper.TEXT_SECONDARY)
			btn.add_theme_color_override("font_disabled_color", UiThemeHelper.TEXT_SECONDARY)
			btn.add_theme_stylebox_override("disabled", UiThemeHelper.make_steel_btn_style(14.0, 8.0, Color(0.80, 0.86, 0.94, 0.90)))
		row.add_child(btn)

	# Section 2: Challenge Affixes
	var mods: Dictionary = SaveManager.get_active_affix_mods()
	var sec2_row: HBoxContainer = HBoxContainer.new()
	sec2_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sec2_row.add_theme_constant_override("separation", 8)
	_content_box.add_child(sec2_row)

	var sec2_lbl: Label = Label.new()
	sec2_lbl.text = "挑战词缀（已激活 %d · 废土币 ×%.2f · 得分 ×%.2f）" % [
		int(mods.get("count", 0)),
		float(mods.get("coin_mult", 1.0)),
		float(mods.get("score_mult", 1.0))
	]
	sec2_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sec2_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sec2_lbl.add_theme_font_size_override("font_size", 16)
	sec2_lbl.modulate = UiThemeHelper.TEXT_TITLE
	sec2_row.add_child(sec2_lbl)

	if SaveManager.active_affixes.size() > 0:
		var clr_btn: Button = Button.new()
		clr_btn.name = "ClearAffixesBtn"
		clr_btn.focus_mode = Control.FOCUS_NONE
		clr_btn.text = "清空"
		clr_btn.custom_minimum_size = Vector2(76.0, 42.0)
		clr_btn.add_theme_font_size_override("font_size", 15)
		UiThemeHelper.apply_slot_button(clr_btn, UiThemeHelper.TEXT_DANGER, UiThemeHelper.TEXT_DANGER, 10.0, 6.0, 2.0)
		clr_btn.pressed.connect(func() -> void:
			SaveManager.clear_affixes()
			AudioHub.play("xp", -8.0, 0.04, 40)
			rebuild()
			data_changed.emit()
		)
		sec2_row.add_child(clr_btn)

	for a_def: Dictionary in BountyAffixSystem.get_affix_defs():
		var aid: String = str(a_def.get("id", ""))
		var is_on: bool = SaveManager.active_affixes.has(aid)

		var acard: PanelContainer = PanelContainer.new()
		acard.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var a_border: Color = UiThemeHelper.TEXT_TITLE if is_on else UiThemeHelper.EDGE_IRON
		acard.add_theme_stylebox_override("panel", UiThemeHelper.make_inner_slot_style(20.0, 14.0, a_border, UiThemeHelper.SLOT_IRON, 3.0))
		_content_box.add_child(acard)

		var arow: HBoxContainer = HBoxContainer.new()
		arow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		arow.alignment = BoxContainer.ALIGNMENT_CENTER
		arow.add_theme_constant_override("separation", 12)
		acard.add_child(arow)

		var ainfo: VBoxContainer = VBoxContainer.new()
		ainfo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ainfo.add_theme_constant_override("separation", 4)
		arow.add_child(ainfo)

		var aname: Label = Label.new()
		aname.text = ("已启用 · " if is_on else "") + str(a_def.get("name", ""))
		aname.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		aname.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		aname.add_theme_font_size_override("font_size", 17)
		aname.modulate = UiThemeHelper.TEXT_TITLE if is_on else UiThemeHelper.TEXT_PRIMARY
		ainfo.add_child(aname)

		var adesc_cost: Label = Label.new()
		adesc_cost.text = "代价：" + str(a_def.get("desc", ""))
		adesc_cost.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		adesc_cost.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		adesc_cost.add_theme_font_size_override("font_size", 15)
		adesc_cost.modulate = UiThemeHelper.TEXT_DANGER
		ainfo.add_child(adesc_cost)

		var adesc_rew: Label = Label.new()
		adesc_rew.text = "收益：" + str(a_def.get("reward_desc", ""))
		adesc_rew.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		adesc_rew.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		adesc_rew.add_theme_font_size_override("font_size", 14)
		adesc_rew.modulate = UiThemeHelper.TEXT_POSITIVE
		ainfo.add_child(adesc_rew)

		var abtn: Button = Button.new()
		abtn.name = "ToggleAffix_" + aid
		abtn.focus_mode = Control.FOCUS_NONE
		abtn.custom_minimum_size = Vector2(112.0, 48.0)
		abtn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		abtn.add_theme_font_size_override("font_size", 15)
		abtn.text = "已启用" if is_on else "启用"
		UiThemeHelper.apply_steel_button(abtn, 14.0, 8.0, Color(1.14, 1.06, 0.84, 1.0) if is_on else Color(0.84, 0.88, 0.94, 0.92), UiThemeHelper.TEXT_TITLE if is_on else UiThemeHelper.TEXT_PRIMARY)
		abtn.pressed.connect(func() -> void:
			SaveManager.toggle_affix(aid)
			AudioHub.play("xp", -7.0, 0.04, 40)
			rebuild()
			data_changed.emit()
		)
		arow.add_child(abtn)
