class_name BossHudWidget
extends PanelContainer

## Responsive portrait-safe Boss HUD widget.
## Displays boss name, phase/status pill, crimson HP bar with numeric overlay,
## and an optional cyan shield bar that auto-hides when depleted.

const CARD_BORDER_WIDTH: int = 2
const CARD_CORNER_RADIUS: int = 8
const HP_BAR_HEIGHT: float = 20.0
const SHIELD_BAR_HEIGHT: float = 6.0
const SHIELD_VISIBLE_EPSILON: float = 0.001

const COLOR_CARD_BG: Color = Color(0.12, 0.02, 0.05, 0.92)
const COLOR_CARD_BORDER: Color = Color("#ff3358")
const COLOR_NAME_TEXT: Color = Color("#D4DCE6")
const COLOR_HP_FILL: Color = Color("#ff3358")
const COLOR_HP_TRACK: Color = Color(0.20, 0.05, 0.09, 0.95)
const COLOR_HP_TEXT: Color = Color("#D4DCE6")
const COLOR_SHIELD_FILL: Color = Color("#29e3ff")
const COLOR_SHIELD_TRACK: Color = Color(0.16, 0.13, 0.10, 0.95)
const COLOR_OUTLINE: Color = Color(0.0, 0.0, 0.0, 0.82)

const COLOR_STATUS_P1: Color = Color("#ffd43b")
const COLOR_STATUS_P2: Color = Color("#ff6b35")
const COLOR_STATUS_STAGGER: Color = Color("#29e3ff")
const COLOR_STATUS_ENRAGE: Color = Color("#ff3358")

var _ui_built: bool = false
var _card_style: StyleBoxFlat
var _status_pill_style: StyleBoxFlat
var _hp_fill_style: StyleBoxFlat
var _shield_fill_style: StyleBoxFlat

var _name_lbl: Label
var _status_pill: Label
var _hp_bar: ProgressBar
var _hp_label: Label
var _shield_bar: ProgressBar
var _hp_ghost_bar: ProgressBar
var _ghost_delay: float = 0.0
var _ghost_val: float = 100.0
var _cast_bar: ProgressBar
var _cast_lbl: Label
var _sec_box: VBoxContainer
var _sec_name_lbl: Label
var _sec_hp_bar: ProgressBar
var _sec_shield_bar: ProgressBar

var _last_status_key: String = ""
var _charge_tween: Tween = null


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	set_anchors_preset(Control.PRESET_TOP_WIDE)
	grow_horizontal = Control.GROW_DIRECTION_BOTH
	grow_vertical = Control.GROW_DIRECTION_END
	size_flags_horizontal = Control.SIZE_EXPAND_FILL


func _ready() -> void:
	_ensure_ui()


func show_boss(boss_name: String, max_hp: float) -> void:
	_ensure_ui()
	var safe_max: float = maxf(1.0, max_hp)
	_name_lbl.text = "BOSS" if boss_name.is_empty() else boss_name
	_hp_bar.min_value = 0.0
	_hp_bar.max_value = safe_max
	_hp_bar.value = safe_max
	_ghost_val = safe_max
	_ghost_delay = 0.0
	if _hp_ghost_bar != null:
		_hp_ghost_bar.max_value = safe_max
		_hp_ghost_bar.value = safe_max
	if _cast_bar != null:
		_cast_bar.visible = false
	if _sec_box != null:
		_sec_box.visible = false
	var max_int: int = int(round(safe_max))
	_hp_label.text = "%d / %d" % [max_int, max_int]
	_shield_bar.value = 0.0
	_shield_bar.visible = false
	_apply_status(1, false, false)
	visible = true


func update_boss(
	hp: float,
	max_hp: float,
	phase: int,
	shield_ratio: float,
	staggered: bool,
	enraged: bool
) -> void:
	_ensure_ui()
	var safe_max: float = maxf(1.0, max_hp)
	var clamped_hp: float = clampf(hp, 0.0, safe_max)

	_hp_bar.max_value = safe_max
	_hp_bar.value = clamped_hp
	if _hp_ghost_bar != null:
		_hp_ghost_bar.max_value = safe_max
		if clamped_hp < _ghost_val - 1.0:
			_ghost_delay = 0.25
		elif clamped_hp > _ghost_val:
			_ghost_val = clamped_hp
		_hp_ghost_bar.value = _ghost_val
	_hp_label.text = "%d / %d" % [int(ceil(clamped_hp)), int(round(safe_max))]

	if shield_ratio > SHIELD_VISIBLE_EPSILON:
		_shield_bar.visible = true
		_shield_bar.value = clampf(shield_ratio, 0.0, 1.0)
	else:
		_shield_bar.value = 0.0
		_shield_bar.visible = false

	_apply_status(phase, staggered, enraged)


func hide_boss() -> void:
	visible = false
	_last_status_key = ""
	if _ui_built:
		_shield_bar.value = 0.0
		_shield_bar.visible = false
		if _cast_bar != null:
			_cast_bar.visible = false
		if _sec_box != null:
			_sec_box.visible = false


func _ensure_ui() -> void:
	if _ui_built:
		return
	_ui_built = true

	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size_flags_horizontal = Control.SIZE_EXPAND_FILL

	_card_style = UiThemeHelper.make_inner_slot_style(16.0, 10.0, UiThemeHelper.TEXT_DANGER, Color(0.11, 0.09, 0.08, 0.94), 3.0)
	add_theme_stylebox_override("panel", _card_style)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 4)
	add_child(vbox)

	var header: HBoxContainer = HBoxContainer.new()
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_theme_constant_override("separation", 6)
	vbox.add_child(header)

	_name_lbl = Label.new()
	_name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_name_lbl.clip_text = true
	_name_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_name_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_name_lbl.add_theme_font_size_override("font_size", 14)
	_name_lbl.add_theme_color_override("font_color", COLOR_NAME_TEXT)
	_name_lbl.add_theme_constant_override("outline_size", 2)
	_name_lbl.add_theme_color_override("font_outline_color", COLOR_OUTLINE)
	header.add_child(_name_lbl)

	_status_pill_style = StyleBoxFlat.new()
	_status_pill_style.bg_color = Color(COLOR_STATUS_P1.r, COLOR_STATUS_P1.g, COLOR_STATUS_P1.b, 0.18)
	_status_pill_style.border_color = UiThemeHelper.EDGE_IRON
	_status_pill_style.set_border_width_all(1)
	_status_pill_style.set_corner_radius_all(5)
	_status_pill_style.content_margin_left = 6.0
	_status_pill_style.content_margin_top = 1.0
	_status_pill_style.content_margin_right = 6.0
	_status_pill_style.content_margin_bottom = 1.0

	_status_pill = Label.new()
	_status_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_status_pill.size_flags_horizontal = Control.SIZE_SHRINK_END
	_status_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_status_pill.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_status_pill.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_status_pill.add_theme_font_size_override("font_size", 13)
	_status_pill.add_theme_color_override("font_color", COLOR_STATUS_P1)
	_status_pill.add_theme_constant_override("outline_size", 1)
	_status_pill.add_theme_color_override("font_outline_color", COLOR_OUTLINE)
	_status_pill.add_theme_stylebox_override("normal", _status_pill_style)
	header.add_child(_status_pill)

	var hp_track_style: StyleBoxFlat = StyleBoxFlat.new()
	hp_track_style.bg_color = COLOR_HP_TRACK
	hp_track_style.set_corner_radius_all(3)

	_hp_fill_style = StyleBoxFlat.new()
	_hp_fill_style.bg_color = COLOR_HP_FILL
	_hp_fill_style.set_corner_radius_all(3)

	_hp_bar = ProgressBar.new()
	_hp_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hp_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hp_bar.custom_minimum_size = Vector2(0.0, HP_BAR_HEIGHT)
	_hp_bar.show_percentage = false
	_hp_bar.min_value = 0.0
	_hp_bar.max_value = 100.0
	_hp_bar.value = 100.0
	_hp_bar.add_theme_stylebox_override("background", hp_track_style)
	_hp_bar.add_theme_stylebox_override("fill", _hp_fill_style)
	var hp_host: Control = Control.new()
	hp_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hp_host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hp_host.custom_minimum_size = Vector2(0.0, HP_BAR_HEIGHT)
	var ghost_fill: StyleBoxFlat = StyleBoxFlat.new()
	ghost_fill.bg_color = Color(1.0, 1.0, 1.0, 0.72)
	ghost_fill.set_corner_radius_all(3)
	_hp_ghost_bar = ProgressBar.new()
	_hp_ghost_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hp_ghost_bar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_hp_ghost_bar.show_percentage = false
	_hp_ghost_bar.min_value = 0.0
	_hp_ghost_bar.max_value = 100.0
	_hp_ghost_bar.value = 100.0
	_hp_ghost_bar.add_theme_stylebox_override("background", hp_track_style)
	_hp_ghost_bar.add_theme_stylebox_override("fill", ghost_fill)
	hp_host.add_child(_hp_ghost_bar)
	_hp_bar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var clear_bg: StyleBoxEmpty = StyleBoxEmpty.new()
	_hp_bar.add_theme_stylebox_override("background", clear_bg)
	hp_host.add_child(_hp_bar)
	for mark_r: float in [0.30, 0.65]:
		var tick: ColorRect = ColorRect.new()
		tick.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tick.color = Color(1.0, 0.96, 0.85, 0.65)
		tick.anchor_left = mark_r
		tick.anchor_right = mark_r
		tick.anchor_top = 0.0
		tick.anchor_bottom = 1.0
		tick.offset_left = -1.0
		tick.offset_right = 1.0
		hp_host.add_child(tick)
	vbox.add_child(hp_host)

	_hp_label = Label.new()
	_hp_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hp_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_hp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hp_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hp_label.add_theme_font_size_override("font_size", 14)
	_hp_label.add_theme_color_override("font_color", COLOR_HP_TEXT)
	_hp_label.add_theme_constant_override("outline_size", 2)
	_hp_label.add_theme_color_override("font_outline_color", COLOR_OUTLINE)
	_hp_bar.add_child(_hp_label)

	var shield_track_style: StyleBoxFlat = StyleBoxFlat.new()
	shield_track_style.bg_color = COLOR_SHIELD_TRACK
	shield_track_style.set_corner_radius_all(2)

	_shield_fill_style = StyleBoxFlat.new()
	_shield_fill_style.bg_color = COLOR_SHIELD_FILL
	_shield_fill_style.set_corner_radius_all(2)

	_shield_bar = ProgressBar.new()
	_shield_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shield_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_shield_bar.custom_minimum_size = Vector2(0.0, SHIELD_BAR_HEIGHT)
	_shield_bar.show_percentage = false
	_shield_bar.min_value = 0.0
	_shield_bar.max_value = 1.0
	_shield_bar.value = 0.0
	_shield_bar.visible = false
	_shield_bar.add_theme_stylebox_override("background", shield_track_style)
	_shield_bar.add_theme_stylebox_override("fill", _shield_fill_style)
	vbox.add_child(_shield_bar)

	var cast_bg: StyleBoxFlat = StyleBoxFlat.new()
	cast_bg.bg_color = Color(0.14, 0.08, 0.04, 0.88)
	cast_bg.set_corner_radius_all(2)
	var cast_fill: StyleBoxFlat = StyleBoxFlat.new()
	cast_fill.bg_color = Color("#ff9f43")
	cast_fill.set_corner_radius_all(2)
	_cast_bar = ProgressBar.new()
	_cast_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cast_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cast_bar.custom_minimum_size = Vector2(0.0, 18.0)
	_cast_bar.show_percentage = false
	_cast_bar.min_value = 0.0
	_cast_bar.max_value = 1.0
	_cast_bar.value = 0.0
	_cast_bar.visible = false
	_cast_bar.add_theme_stylebox_override("background", cast_bg)
	_cast_bar.add_theme_stylebox_override("fill", cast_fill)
	_cast_lbl = Label.new()
	_cast_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cast_lbl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_cast_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_cast_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_cast_lbl.add_theme_font_size_override("font_size", 13)
	_cast_lbl.add_theme_color_override("font_color", Color.WHITE)
	_cast_bar.add_child(_cast_lbl)
	vbox.add_child(_cast_bar)

	_sec_box = VBoxContainer.new()
	_sec_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sec_box.add_theme_constant_override("separation", 2)
	_sec_box.visible = false
	_sec_name_lbl = Label.new()
	_sec_name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sec_name_lbl.add_theme_font_size_override("font_size", 13)
	_sec_name_lbl.add_theme_color_override("font_color", Color("#feca57"))
	_sec_box.add_child(_sec_name_lbl)
	_sec_hp_bar = ProgressBar.new()
	_sec_hp_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sec_hp_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_sec_hp_bar.custom_minimum_size = Vector2(0.0, 8.0)
	_sec_hp_bar.show_percentage = false
	_sec_hp_bar.add_theme_stylebox_override("background", hp_track_style)
	_sec_hp_bar.add_theme_stylebox_override("fill", _hp_fill_style)
	_sec_box.add_child(_sec_hp_bar)
	_sec_shield_bar = ProgressBar.new()
	_sec_shield_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sec_shield_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_sec_shield_bar.custom_minimum_size = Vector2(0.0, 4.0)
	_sec_shield_bar.show_percentage = false
	_sec_shield_bar.min_value = 0.0
	_sec_shield_bar.max_value = 1.0
	_sec_shield_bar.visible = false
	_sec_shield_bar.add_theme_stylebox_override("background", shield_track_style)
	_sec_shield_bar.add_theme_stylebox_override("fill", _shield_fill_style)
	_sec_box.add_child(_sec_shield_bar)
	vbox.add_child(_sec_box)


func _apply_status(phase: int, staggered: bool, enraged: bool) -> void:
	var status_key: String
	var status_text: String
	var tint: Color
	var border_tint: Color = COLOR_CARD_BORDER

	if staggered:
		status_key = "stagger"
		status_text = "破防硬直!"
		tint = COLOR_STATUS_STAGGER
		border_tint = COLOR_STATUS_STAGGER
	elif enraged:
		status_key = "enrage"
		status_text = "限时狂暴"
		tint = COLOR_STATUS_ENRAGE
		border_tint = COLOR_STATUS_ENRAGE
	elif phase >= 2:
		status_key = "p%d" % phase
		status_text = "P2 狂暴"if phase == 2 else "P%d 狂暴"% phase
		tint = COLOR_STATUS_P2
		border_tint = COLOR_CARD_BORDER
	else:
		status_key = "p1"
		status_text = "P1"
		tint = COLOR_STATUS_P1
		border_tint = COLOR_CARD_BORDER

	if status_key == _last_status_key:
		return
	_last_status_key = status_key

	_status_pill.text = status_text
	_status_pill.add_theme_color_override("font_color", tint)
	_status_pill_style.bg_color = Color(tint.r, tint.g, tint.b, 0.20)
	_status_pill_style.border_color = tint.lerp(UiThemeHelper.EDGE_IRON, 0.55)
	_card_style.border_color = border_tint.lerp(UiThemeHelper.EDGE_IRON, 0.55)

func _process(delta: float) -> void:
	if not visible or _hp_ghost_bar == null or _hp_bar == null:
		return
	if _ghost_delay > 0.0:
		_ghost_delay = maxf(0.0, _ghost_delay - delta)
		return
	var target_v: float = _hp_bar.value
	if _ghost_val > target_v:
		_ghost_val = maxf(target_v, _ghost_val - maxf(1.0, _hp_bar.max_value * 0.45) * delta)
		_hp_ghost_bar.value = _ghost_val

func update_boss_telegraph(ratio: float, label_txt: String) -> void:
	if _cast_bar == null:
		return
	if ratio > 0.001 and label_txt != "":
		_cast_bar.visible = true
		_cast_bar.value = clampf(ratio, 0.0, 1.0)
		_cast_lbl.text = label_txt
	else:
		_cast_bar.visible = false

func update_secondary_boss(active: bool, b_name: String, hp: float, max_hp: float, shield_ratio: float) -> void:
	if _sec_box == null:
		return
	_sec_box.visible = active
	if not active:
		return
	var s_max: float = maxf(1.0, max_hp)
	_sec_name_lbl.text = "副首领 · " + b_name
	_sec_hp_bar.max_value = s_max
	_sec_hp_bar.value = clampf(hp, 0.0, s_max)
	if shield_ratio > SHIELD_VISIBLE_EPSILON:
		_sec_shield_bar.visible = true
		_sec_shield_bar.value = clampf(shield_ratio, 0.0, 1.0)
	else:
		_sec_shield_bar.visible = false

func play_charge_in(duration: float = 0.35) -> void:
	if _hp_bar == null:
		return
	if _charge_tween != null and _charge_tween.is_valid():
		_charge_tween.kill()
	var target_hp: float = _hp_bar.value
	_hp_bar.value = 0.0
	if _hp_ghost_bar != null:
		_hp_ghost_bar.value = 0.0
	_ghost_val = 0.0
	_charge_tween = create_tween()
	_charge_tween.tween_property(_hp_bar, "value", target_hp, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if _hp_ghost_bar != null:
		_charge_tween.parallel().tween_property(_hp_ghost_bar, "value", target_hp, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_charge_tween.tween_callback(func() -> void:
		_ghost_val = target_hp
	)
