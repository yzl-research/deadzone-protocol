class_name OnboardingGuide
extends CanvasLayer

signal guide_finished
signal step_changed(step_index: int)

const STEP_TEXTS: Array[String] = [
	"滑动左下角移动 · 角色自动瞄准开火",
	"⬆ 拾取蓝色经验升级 · 优先集中升满本命武器",
	"留意青色血清清感染 · 右下角可释放职业技",
]

const STEP_TIMEOUTS: Array[float] = [6.0, 12.0, 12.0]
const MOVE_THRESHOLD_PX: float = 80.0

const COLOR_BG: Color = Color(0.09, 0.07, 0.06, 0.90) # #0c111a
const COLOR_CYAN: Color = Color("#29e3ff")
const COLOR_EMERALD: Color = Color("#2ef292")
const COLOR_TEXT: Color = Color("#eef7ff")
const COLOR_TRACK: Color = Color(0.21, 0.17, 0.14, 0.85)
const COLOR_SKIP_BG: Color = Color(0.14, 0.11, 0.09, 0.92)
const COLOR_SKIP_HOVER: Color = Color(0.21, 0.18, 0.15, 0.96)

var _root: Control
var _card: PanelContainer
var _card_style: StyleBoxFlat
var _step_badge: Label
var _prompt_label: Label
var _skip_btn: Button
var _progress_track: ColorRect
var _progress_fill: ColorRect

var _player: Node = null
var _last_player_pos: Vector2 = Vector2.ZERO
var _has_player_pos: bool = false
var _active: bool = false
var _finished_emitted: bool = false
var _step: int = -1
var _step_elapsed: float = 0.0
var _moved_distance: float = 0.0
var _external_move_reported: bool = false
var _highest_level: int = 1
var _fade_tween: Tween = null


func _ready() -> void:
	layer = 9
	process_mode = Node.PROCESS_MODE_PAUSABLE
	_build_ui()
	_root.visible = false
	_root.modulate.a = 0.0
	set_process(false)


func _build_ui() -> void:
	_root = Control.new()
	_root.name = "OnboardingRoot"
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	# Positioned in lower-middle safe zone (y = 844..952 on 720x1280 portrait):
	# well below top 5 HUD tiers (0..340) and player center (640),
	# and clear of bottom VirtualJoystick (~968..1116) and skill/ult buttons (1002..1236).
	_card = PanelContainer.new()
	_card.name = "GuideCard"
	_card.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_card.offset_left = 28.0
	_card.offset_right = -28.0
	_card.offset_top = -452.0
	_card.offset_bottom = -328.0
	_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card_style = UiThemeHelper.make_inner_slot_style(20.0, 14.0, UiThemeHelper.TEXT_ACCENT, Color(0.11, 0.09, 0.08, 0.95), 3.0)
	_card.add_theme_stylebox_override("panel", _card_style)
	_root.add_child(_card)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_theme_constant_override("separation", 8)
	_card.add_child(vbox)

	var header: HBoxContainer = HBoxContainer.new()
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_theme_constant_override("separation", 8)
	vbox.add_child(header)

	_step_badge = Label.new()
	_step_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_step_badge.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_step_badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_step_badge.add_theme_font_size_override("font_size", 16)
	_step_badge.add_theme_color_override("font_color", COLOR_CYAN)
	header.add_child(_step_badge)

	_skip_btn = Button.new()
	_skip_btn.name = "SkipGuideButton"
	_skip_btn.text = "跳过引导"
	_skip_btn.focus_mode = Control.FOCUS_NONE
	_skip_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	_skip_btn.custom_minimum_size = Vector2(96.0, 42.0)
	_skip_btn.add_theme_font_size_override("font_size", 15)
	_skip_btn.add_theme_color_override("font_color", Color("#b8d8ee"))
	_skip_btn.add_theme_color_override("font_hover_color", COLOR_TEXT)
	_skip_btn.add_theme_color_override("font_pressed_color", COLOR_CYAN)
	UiThemeHelper.apply_slot_button(_skip_btn, UiThemeHelper.TEXT_SECONDARY, UiThemeHelper.TEXT_PRIMARY, 10.0, 6.0, 2.0)
	_skip_btn.pressed.connect(stop_guide)
	header.add_child(_skip_btn)

	_prompt_label = Label.new()
	_prompt_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_prompt_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_prompt_label.add_theme_font_size_override("font_size", 19)
	_prompt_label.add_theme_color_override("font_color", COLOR_TEXT)
	_prompt_label.add_theme_constant_override("outline_size", 4)
	_prompt_label.add_theme_color_override("font_outline_color", Color(0.07, 0.06, 0.04, 0.95))
	vbox.add_child(_prompt_label)

	_progress_track = ColorRect.new()
	_progress_track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_progress_track.custom_minimum_size = Vector2(0.0, 4.0)
	_progress_track.color = COLOR_TRACK
	vbox.add_child(_progress_track)

	_progress_fill = ColorRect.new()
	_progress_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_progress_fill.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	_progress_fill.anchor_right = 1.0
	_progress_fill.offset_left = 0.0
	_progress_fill.offset_right = 0.0
	_progress_fill.offset_top = 0.0
	_progress_fill.offset_bottom = 0.0
	_progress_fill.color = COLOR_CYAN
	_progress_track.add_child(_progress_fill)


func _make_box_style(bg: Color, border: Color, border_w: int = 2, radius: int = 12, pad: int = 12) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	sb.set_content_margin_all(pad)
	return sb


func start_guide(player: Node, is_first_run: bool) -> void:
	_kill_tween()
	_player = player
	_has_player_pos = false
	_moved_distance = 0.0
	_external_move_reported = false
	_highest_level = 1
	_step_elapsed = 0.0
	_finished_emitted = false

	if not is_first_run:
		_active = false
		_step = -1
		if is_instance_valid(_root):
			_root.visible = false
			_root.modulate.a = 0.0
		set_process(false)
		return

	if is_instance_valid(_player) and _player is Node2D:
		_last_player_pos = (_player as Node2D).global_position
		_has_player_pos = true

	_active = true
	_step = 0
	_apply_step_visuals(0)
	set_process(true)

	if not is_inside_tree():
		return
	if is_instance_valid(_root):
		_kill_tween()
		_root.visible = true
		_root.modulate.a = 0.0
		_fade_tween = create_tween()
		_fade_tween.tween_property(_root, "modulate:a", 1.0, 0.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	step_changed.emit(0)


func notify_moved(dist: float) -> void:
	if not _active or _step != 0 or dist <= 0.0:
		return
	_external_move_reported = true
	_moved_distance += dist
	if _moved_distance > MOVE_THRESHOLD_PX:
		_advance_step()


func notify_level_up(new_lv: int) -> void:
	if new_lv > _highest_level:
		_highest_level = new_lv
	if not _active:
		return
	if _step == 1 and new_lv >= 2:
		_advance_step()


func notify_serum_or_skill() -> void:
	if not _active or _step != 2:
		return
	_advance_step()


func stop_guide() -> void:
	var was_active: bool = _active
	_active = false
	_step = -1
	set_process(false)
	_kill_tween()

	if is_instance_valid(_root) and _root.visible:
		if is_inside_tree() and not get_tree().paused:
			_fade_tween = create_tween()
			_fade_tween.tween_property(_root, "modulate:a", 0.0, 0.30).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
			_fade_tween.tween_callback(_on_fade_out_complete)
		else:
			_on_fade_out_complete()

	if was_active and not _finished_emitted:
		_finished_emitted = true
		guide_finished.emit()


func _process(delta: float) -> void:
	if not _active or _step < 0 or _step >= STEP_TEXTS.size():
		set_process(false)
		return

	_step_elapsed += delta

	# Fallback passive distance tracking if notify_moved() is not called externally
	if _step == 0 and not _external_move_reported and is_instance_valid(_player) and _player is Node2D:
		var cur_pos: Vector2 = (_player as Node2D).global_position
		if _has_player_pos:
			_moved_distance += cur_pos.distance_to(_last_player_pos)
		_last_player_pos = cur_pos
		_has_player_pos = true
		if _moved_distance > MOVE_THRESHOLD_PX:
			_advance_step()
			return

	var timeout: float = STEP_TIMEOUTS[_step]
	if is_instance_valid(_progress_fill) and timeout > 0.0:
		var ratio: float = clampf(1.0 - (_step_elapsed / timeout), 0.0, 1.0)
		_progress_fill.anchor_right = ratio

	if _step_elapsed >= timeout:
		_advance_step()


func _advance_step() -> void:
	if not _active:
		return
	var next_step: int = _step + 1
	if next_step == 1 and _highest_level >= 2:
		next_step = 2

	if next_step >= STEP_TEXTS.size():
		stop_guide()
		return

	_step = next_step
	_step_elapsed = 0.0
	_apply_step_visuals(_step)
	step_changed.emit(_step)

	if is_instance_valid(_card) and is_inside_tree():
		_kill_tween()
		_root.modulate.a = 1.0
		_card.modulate.a = 0.55
		_fade_tween = create_tween()
		_fade_tween.tween_property(_card, "modulate:a", 1.0, 0.20).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func _apply_step_visuals(step_idx: int) -> void:
	if step_idx < 0 or step_idx >= STEP_TEXTS.size():
		return
	var accent: Color = COLOR_EMERALD if step_idx == 2 else COLOR_CYAN
	var dots: String = ""
	for i: int in range(STEP_TEXTS.size()):
		dots += "●" if i == step_idx else "○"
		if i < STEP_TEXTS.size() - 1:
			dots += " "

	if is_instance_valid(_card_style):
		_card_style.border_color = accent.lerp(UiThemeHelper.EDGE_IRON, 0.58)
	if is_instance_valid(_step_badge):
		_step_badge.text = "新手引导 %d/%d  %s" % [step_idx + 1, STEP_TEXTS.size(), dots]
		_step_badge.add_theme_color_override("font_color", accent)
	if is_instance_valid(_prompt_label):
		_prompt_label.text = STEP_TEXTS[step_idx]
	if is_instance_valid(_progress_fill):
		_progress_fill.color = accent
		_progress_fill.anchor_right = 1.0


func _on_fade_out_complete() -> void:
	if is_instance_valid(_root):
		_root.visible = false
		_root.modulate.a = 0.0


func _kill_tween() -> void:
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	_fade_tween = null
