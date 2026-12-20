class_name KillstreakHudBadge
extends PanelContainer

const BADGE_MIN_WIDTH: float = 138.0
const CARD_CORNER_RADIUS: int = 8
const BAR_HEIGHT: float = 5.0
const PULSE_SCALE: Vector2 = Vector2(1.08, 1.08)
const PULSE_DURATION: float = 0.12

const COLOR_CARD_BG: Color = Color(0.10, 0.08, 0.06, 0.84)
const COLOR_DEFAULT_BORDER: Color = UiThemeHelper.EDGE_IRON
const COLOR_COUNT_TEXT: Color = UiThemeHelper.UI_TEXT_STEEL
const COLOR_TRACK_BG: Color = Color(0.19, 0.16, 0.13, 0.95)
const COLOR_OUTLINE: Color = Color(0.0, 0.0, 0.0, 0.72)

var _ui_built: bool = false
var _card_style: StyleBox
var _pill_style: StyleBoxFlat
var _bar_fill_style: StyleBoxFlat
var _count_label: Label
var _tier_pill: PanelContainer
var _tier_label: Label
var _decay_bar: ProgressBar

var _pulse_tween: Tween
var _last_tier: int = 0
var _last_milestone: int = 0
var _active_tier: int = -1
var _active_color: Color = Color.TRANSPARENT


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	custom_minimum_size = Vector2(BADGE_MIN_WIDTH, 0.0)


func _ready() -> void:
	_ensure_ui()
	visible = false
	scale = Vector2.ONE
	pivot_offset = size * 0.5
	if not resized.is_connected(_on_resized):
		resized.connect(_on_resized)


func update_streak(count: int, tier: int, title: String, color: Color, decay_ratio: float) -> void:
	_ensure_ui()

	if count < 10:
		_cancel_pulse()
		scale = Vector2.ONE
		visible = false
		_last_tier = 0
		_last_milestone = 0
		return

	visible = true
	_count_label.text = "%d 连杀" % count
	_tier_label.text = "连击" if title == "" else title
	_decay_bar.value = clampf(decay_ratio, 0.0, 1.0)

	if tier != _active_tier or color != _active_color:
		_apply_tier_tint(color)
		_active_tier = tier
		_active_color = color

	var milestone: int = int(count / 10)
	var tier_increased: bool = tier > _last_tier
	var milestone_reached: bool = milestone > _last_milestone

	_last_tier = tier
	_last_milestone = milestone

	if tier_increased or milestone_reached:
		_play_pop_pulse()


func reset_badge() -> void:
	_cancel_pulse()
	scale = Vector2.ONE
	visible = false
	_last_tier = 0
	_last_milestone = 0
	_active_tier = -1
	_active_color = Color.TRANSPARENT


func _ensure_ui() -> void:
	if _ui_built:
		return
	_ui_built = true

	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(BADGE_MIN_WIDTH, 0.0)

	_card_style = UiThemeHelper.make_hud_narrow_panel_style(18.0, 14.0)
	add_theme_stylebox_override("panel", _card_style)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 4)
	add_child(vbox)

	var top_row: HBoxContainer = HBoxContainer.new()
	top_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_row.alignment = BoxContainer.ALIGNMENT_CENTER
	top_row.add_theme_constant_override("separation", 4)
	vbox.add_child(top_row)

	_count_label = Label.new()
	_count_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_count_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_count_label.clip_text = true
	_count_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_count_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_count_label.add_theme_font_size_override("font_size", 15)
	_count_label.add_theme_color_override("font_color", COLOR_COUNT_TEXT)
	_count_label.add_theme_constant_override("outline_size", 2)
	_count_label.add_theme_color_override("font_outline_color", COLOR_OUTLINE)
	top_row.add_child(_count_label)

	_pill_style = StyleBoxFlat.new()
	_pill_style.bg_color = Color(COLOR_DEFAULT_BORDER.r, COLOR_DEFAULT_BORDER.g, COLOR_DEFAULT_BORDER.b, 0.22)
	_pill_style.border_color = Color(COLOR_DEFAULT_BORDER.r, COLOR_DEFAULT_BORDER.g, COLOR_DEFAULT_BORDER.b, 0.65)
	_pill_style.set_border_width_all(1)
	_pill_style.set_corner_radius_all(5)
	_pill_style.content_margin_left = 5.0
	_pill_style.content_margin_right = 5.0
	_pill_style.content_margin_top = 1.0
	_pill_style.content_margin_bottom = 1.0

	_tier_pill = PanelContainer.new()
	_tier_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tier_pill.size_flags_horizontal = Control.SIZE_SHRINK_END
	_tier_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_tier_pill.add_theme_stylebox_override("panel", _pill_style)
	top_row.add_child(_tier_pill)

	_tier_label = Label.new()
	_tier_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tier_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_tier_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_tier_label.add_theme_font_size_override("font_size", 13)
	_tier_label.add_theme_color_override("font_color", COLOR_COUNT_TEXT)
	_tier_pill.add_child(_tier_label)

	var bar_bg_style: StyleBoxFlat = StyleBoxFlat.new()
	bar_bg_style.bg_color = COLOR_TRACK_BG
	bar_bg_style.set_corner_radius_all(2)

	_bar_fill_style = StyleBoxFlat.new()
	_bar_fill_style.bg_color = COLOR_DEFAULT_BORDER
	_bar_fill_style.set_corner_radius_all(2)

	_decay_bar = ProgressBar.new()
	_decay_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_decay_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_decay_bar.custom_minimum_size = Vector2(0.0, BAR_HEIGHT)
	_decay_bar.show_percentage = false
	_decay_bar.min_value = 0.0
	_decay_bar.max_value = 1.0
	_decay_bar.value = 0.0
	_decay_bar.add_theme_stylebox_override("background", bar_bg_style)
	_decay_bar.add_theme_stylebox_override("fill", _bar_fill_style)
	vbox.add_child(_decay_bar)


func _apply_tier_tint(color: Color) -> void:
	# 统一收敛为暗橄榄/做旧琥珀金属条，禁止亮荧光绿
	var muted_accent: Color = Color("#7d6232").lerp(Color("#4d6e50"), 0.25 if color.g > color.r else 0.0)
	if _card_style is StyleBoxFlat:
		(_card_style as StyleBoxFlat).border_color = UiThemeHelper.EDGE_IRON
	_pill_style.bg_color = Color(muted_accent.r, muted_accent.g, muted_accent.b, 0.24)
	_pill_style.border_color = Color(UiThemeHelper.EDGE_IRON.r, UiThemeHelper.EDGE_IRON.g, UiThemeHelper.EDGE_IRON.b, 0.95)
	_tier_label.add_theme_color_override("font_color", Color("#e8decb"))
	_bar_fill_style.bg_color = Color("#b88e38")


func _play_pop_pulse() -> void:
	_cancel_pulse()
	pivot_offset = size * 0.5
	scale = PULSE_SCALE
	if not is_inside_tree():
		scale = Vector2.ONE
		return
	_pulse_tween = create_tween()
	_pulse_tween.set_trans(Tween.TRANS_QUAD)
	_pulse_tween.set_ease(Tween.EASE_OUT)
	_pulse_tween.tween_property(self, "scale", Vector2.ONE, PULSE_DURATION)


func _cancel_pulse() -> void:
	if _pulse_tween != null and _pulse_tween.is_valid():
		_pulse_tween.kill()
	_pulse_tween = null


func _on_resized() -> void:
	pivot_offset = size * 0.5
