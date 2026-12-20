class_name ResultDpsPanel
extends VBoxContainer

const MAX_ROWS: int = 4

const COLOR_HEADER: Color = Color("#9BA7B4")
const COLOR_NAME_DEFAULT: Color = Color("#D4DCE6")
const COLOR_CARD_BG: Color = Color(0.10, 0.08, 0.06, 0.84)
const COLOR_CARD_BORDER: Color = Color(0.24, 0.32, 0.46, 0.55)
const COLOR_DIVIDER: Color = Color(0.24, 0.32, 0.46, 0.35)
const COLOR_TRACK_BG: Color = Color(0.19, 0.16, 0.13, 0.95)

const RANK_COLORS: Array[Color] = [
	Color("#ffd43b"), # Rank 0 (MVP): gold
	Color("#29e3ff"), # Rank 1: cyan
	Color("#2ef292"), # Rank 2: emerald
	Color("#c56cf0"), # Rank 3: violet
]


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 6)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size_flags_horizontal = Control.SIZE_EXPAND_FILL


func populate(breakdown: Array[Dictionary]) -> void:
	_clear_children()

	if breakdown.is_empty():
		visible = false
		return

	visible = true

	var row_count: int = mini(breakdown.size(), MAX_ROWS)
	var max_dmg: float = 0.0
	for i: int in range(row_count):
		var dmg_val: float = maxf(float(breakdown[i].get("dmg", 0.0)), 0.0)
		if dmg_val > max_dmg:
			max_dmg = dmg_val

	var card: PanelContainer = PanelContainer.new()
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", _make_card_style())
	add_child(card)

	var content: VBoxContainer = VBoxContainer.new()
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 7)
	card.add_child(content)

	var header: Label = Label.new()
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.text = "本局输出占比 TOP"
	header.add_theme_font_size_override("font_size", 15)
	header.add_theme_color_override("font_color", COLOR_HEADER)
	content.add_child(header)

	var divider: ColorRect = ColorRect.new()
	divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	divider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	divider.custom_minimum_size = Vector2(0.0, 1.0)
	divider.color = COLOR_DIVIDER
	content.add_child(divider)

	for i: int in range(row_count):
		var entry: Dictionary = breakdown[i]
		var weapon_name: String = str(entry.get("name", entry.get("id", "Unknown")))
		var dmg: float = maxf(float(entry.get("dmg", 0.0)), 0.0)
		var pct: int = clampi(int(entry.get("pct", 0)), 0, 100)
		var accent: Color = RANK_COLORS[mini(i, RANK_COLORS.size() - 1)]

		var bar_ratio: float
		if max_dmg > 0.0:
			bar_ratio = clampf(dmg / max_dmg, 0.06, 1.0)
		else:
			bar_ratio = clampf(float(pct) / 100.0, 0.04, 1.0)

		content.add_child(_build_row(i, weapon_name, dmg, pct, bar_ratio, accent))


func _build_row(
	rank: int,
	weapon_name: String,
	dmg: float,
	pct: int,
	bar_ratio: float,
	accent: Color
) -> VBoxContainer:
	var row: VBoxContainer = VBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 3)

	var info_line: HBoxContainer = HBoxContainer.new()
	info_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info_line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_line.add_theme_constant_override("separation", 8)
	row.add_child(info_line)

	var name_lbl: Label = Label.new()
	name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_lbl.clip_text = true
	name_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	name_lbl.text = (""+ weapon_name) if rank == 0 else weapon_name
	name_lbl.add_theme_font_size_override("font_size", 16 if rank == 0 else 15)
	name_lbl.add_theme_color_override("font_color", accent if rank == 0 else COLOR_NAME_DEFAULT)
	info_line.add_child(name_lbl)

	var stat_lbl: Label = Label.new()
	stat_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stat_lbl.size_flags_horizontal = Control.SIZE_SHRINK_END
	stat_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	stat_lbl.text = "%s  %d%%" % [_format_damage(dmg), pct]
	stat_lbl.add_theme_font_size_override("font_size", 15)
	stat_lbl.add_theme_color_override("font_color", accent)
	info_line.add_child(stat_lbl)

	var bar: ProgressBar = ProgressBar.new()
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.custom_minimum_size = Vector2(0.0, 8.0 if rank == 0 else 6.0)
	bar.show_percentage = false
	bar.min_value = 0.0
	bar.max_value = 1.0
	bar.value = bar_ratio
	bar.add_theme_stylebox_override("background", _make_bar_style(COLOR_TRACK_BG, 4))
	bar.add_theme_stylebox_override("fill", _make_bar_style(accent, 4))
	row.add_child(bar)

	return row


func _clear_children() -> void:
	for child: Node in get_children():
		remove_child(child)
		child.queue_free()


func _format_damage(dmg: float) -> String:
	if dmg >= 1000000.0:
		return "%.1fM" % (dmg / 1000000.0)
	if dmg >= 1000.0:
		return "%.1fk" % (dmg / 1000.0)
	return "%d" % int(round(dmg))


func _make_card_style() -> StyleBox:
	return UiThemeHelper.make_inner_slot_style(20.0, 14.0, UiThemeHelper.TEXT_ACCENT, UiThemeHelper.SLOT_IRON, 3.0)


func _make_bar_style(fill_color: Color, radius: int) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = fill_color
	sb.set_corner_radius_all(radius)
	return sb
