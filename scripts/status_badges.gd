class_name StatusBadges
extends Control

var hp_ratio: float = 1.0
var hp_display: float = 1.0
var hp_text: String = "100"
var shield_ratio: float = 0.0
var frost_shield: bool = false
var infection_ratio: float = 0.0
var weak_active: bool = false
var xp_ratio: float = 0.0
var level_num: int = 1
var time_text: String = "00:00"
var kills_num: int = 0
var class_color: Color = Color("#c2b6a0")
var class_badge_text: String = ""
var score_text: String = "0"
var mode_tag_text: String = "困难"
var mode_tag_color: Color = UiThemeHelper.TEXT_TITLE
var objective_text: String = ""
var infection_stage_text: String = "清醒"
var syn_counts: Dictionary = {"实弹": 1, "科技": 1, "热能": 0, "生化": 0}

var _t: float = 0.0
var _panel_style: StyleBoxTexture = null
var _tex_gauge_bezel: Texture2D = null
var _tex_dial_glass: Texture2D = null
var _tex_glyph_heart: Texture2D = null
var _tex_glyph_bio: Texture2D = null

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(0.0, 124.0)
	if ResourceLoader.exists(UiThemeHelper.TEX_PANEL_HUD_NARROW):
		_panel_style = UiThemeHelper.make_hud_narrow_panel_style(0.0, 0.0)
	elif ResourceLoader.exists(UiThemeHelper.TEX_PANEL_WASTELAND):
		_panel_style = UiThemeHelper.make_wasteland_panel_style(0.0, 0.0)
	if ResourceLoader.exists(UiThemeHelper.TEX_GAUGE_BEZEL_RUST):
		_tex_gauge_bezel = load(UiThemeHelper.TEX_GAUGE_BEZEL_RUST) as Texture2D
	if ResourceLoader.exists(UiThemeHelper.TEX_DIAL_GLASS_OVERLAY):
		_tex_dial_glass = load(UiThemeHelper.TEX_DIAL_GLASS_OVERLAY) as Texture2D
	if ResourceLoader.exists(UiThemeHelper.TEX_DIAL_GLYPH_HEART):
		_tex_glyph_heart = load(UiThemeHelper.TEX_DIAL_GLYPH_HEART) as Texture2D
	if ResourceLoader.exists(UiThemeHelper.TEX_DIAL_GLYPH_BIO):
		_tex_glyph_bio = load(UiThemeHelper.TEX_DIAL_GLYPH_BIO) as Texture2D

func update_state(hp_r: float, hp_cur: int, sh_r: float, has_frost_sh: bool, inf_r: float, is_ov: bool, xp_r: float, lv: int, t_str: String, kills: int, syn: Dictionary, cls_col: Color, cls_txt: String, sc_txt: String = "0", m_tag: String = "困难", m_col: Color = Color("#c2b6a0")) -> void:
	hp_ratio = clampf(hp_r, 0.0, 1.0)
	hp_text = str(hp_cur)
	shield_ratio = clampf(sh_r, 0.0, 1.0)
	frost_shield = has_frost_sh
	infection_ratio = clampf(inf_r, 0.0, 1.0)
	weak_active = is_ov
	xp_ratio = clampf(xp_r, 0.0, 1.0)
	level_num = lv
	time_text = t_str
	kills_num = kills
	syn_counts = syn
	class_color = cls_col
	class_badge_text = cls_txt
	score_text = sc_txt
	mode_tag_text = m_tag
	mode_tag_color = m_col

func _process(delta: float) -> void:
	_t += delta
	hp_display = lerpf(hp_display, hp_ratio, minf(1.0, delta * 9.0))
	queue_redraw()

func _draw_shadow_text(f: Font, pos: Vector2, txt: String, align: HorizontalAlignment, width: float, sz: int, col: Color) -> void:
	draw_string(f, pos + Vector2(1.0, 1.0), txt, align, width, sz, Color(0.04, 0.03, 0.02, 0.90))
	draw_string(f, pos, txt, align, width, sz, col)

func _draw() -> void:
	var f: Font = ThemeDB.fallback_font
	var w: float = size.x

	# 1. 生命液表盘（凹陷炭黑槽 + 分层暗橄榄/锈红液面 + 浮雕心形 + 玻璃反光层 + 锈铁刻度表圈）
	var hp_c: Vector2 = Vector2(56.0, 58.0)
	var hp_pulse: float = 1.0 + (sin(_t * 10.0) * 0.04 if hp_ratio < 0.35 else 0.0)
	var hp_col: Color = Color("#447457") if hp_ratio > 0.55 else (Color("#a3752d") if hp_ratio > 0.28 else Color("#9c3c32"))
	_draw_liquid_badge(hp_c, 27.5 * hp_pulse, hp_display, hp_col, Color("#15110f"), hp_ratio < 0.35)
	if shield_ratio > 0.02:
		draw_arc(hp_c, 40.0, -PI * 0.5, -PI * 0.5 + TAU * shield_ratio, 28, Color("#9c3c32"), 2.8)
	if frost_shield:
		draw_arc(hp_c, 43.0, 0.0, TAU, 32, Color("#627c84"), 2.0)
	_draw_glyph_tex(hp_c - Vector2(0.0, 7.0), 11.5 * hp_pulse, _tex_glyph_heart, Color("#ebe2d0"))
	_draw_shadow_text(f, hp_c + Vector2(-22.0, 19.0), hp_text, HORIZONTAL_ALIGNMENT_CENTER, 44.0, 13, Color("#efe6d4"))

	# 2. 生化感染 / 虚弱表盘（暗琥珀浊液 + 浮雕生化徽记 + 玻璃反光层）
	var inf_c: Vector2 = Vector2(142.0, 58.0)
	var ov_pulse: float = 1.0 + (sin(_t * 14.0) * 0.05 if weak_active else 0.0)
	var inf_col: Color = Color("#9c3c32") if weak_active else Color("#4d3a2c").lerp(Color("#a8622a"), infection_ratio)
	_draw_liquid_badge(inf_c, 27.5 * ov_pulse, maxf(infection_ratio, 0.14 if weak_active else 0.0), inf_col, Color("#15110f"), weak_active)
	if weak_active:
		draw_arc(inf_c, 40.0, _t * 4.0, _t * 4.0 + PI * 1.4, 24, Color("#a8522a"), 3.0)
	elif infection_ratio > 0.01:
		draw_arc(inf_c, 40.0, -PI * 0.5, -PI * 0.5 + TAU * infection_ratio, 28, Color("#a8622a"), 2.6)
	var inf_tint: Color = Color("#e8be62") if weak_active else Color("#e6dcc8")
	_draw_glyph_tex(inf_c - Vector2(0.0, 7.0), 11.5, _tex_glyph_bio, inf_tint)
	var inf_lbl: String = "虚弱!" if weak_active else ("%d%%" % int(infection_ratio * 100.0))
	_draw_shadow_text(f, inf_c + Vector2(-24.0, 19.0), inf_lbl, HORIZONTAL_ALIGNMENT_CENTER, 48.0, 12, inf_tint)

	# 3. 等级 & 黄铜经验表盘（凹陷刻度底 + 暗槽影 + 加粗黄铜弧 + 玻璃反光层）
	var lv_c: Vector2 = Vector2(228.0, 58.0)
	draw_circle(lv_c, 28.0, Color(0.08, 0.07, 0.06, 0.96))
	draw_arc(lv_c, 24.0, 0.0, TAU, 36, Color(0.05, 0.04, 0.03, 0.92), 6.2)
	draw_arc(lv_c, 24.0, 0.0, TAU, 36, Color(0.28, 0.24, 0.20, 0.72), 4.0)
	if xp_ratio > 0.01:
		draw_arc(lv_c, 24.0, -PI * 0.5, -PI * 0.5 + TAU * xp_ratio, 36, Color("#c99c30"), 5.0)
		draw_arc(lv_c, 24.0, -PI * 0.5, -PI * 0.5 + TAU * xp_ratio, 36, Color("#f0cf78"), 1.6)
	_draw_dial_glass_and_bezel(lv_c, 38.0)
	_draw_shadow_text(f, lv_c + Vector2(-24.0, 6.0), "Lv.%d" % level_num, HORIZONTAL_ALIGNMENT_CENTER, 48.0, 14, Color("#f0e8d8"))
	if class_badge_text != "":
		_draw_shadow_text(f, lv_c + Vector2(-36.0, 49.0), class_badge_text, HORIZONTAL_ALIGNMENT_CENTER, 72.0, 12, Color("#c2b6a0"))

	# 4. 右上角窄边废土遥测框（252x106，panel_hud_narrow 边宽12px，左右内边距22px，上下>=18px）
	var pill_w: float = 252.0
	var pill_h: float = 106.0
	var pill_x: float = maxf(0.0, w - pill_w - 16.0)
	var pill_y: float = 10.0
	var pill_rect: Rect2 = Rect2(pill_x, pill_y, pill_w, pill_h)
	if _panel_style != null:
		draw_style_box(_panel_style, pill_rect)
	else:
		draw_rect(pill_rect, Color(0.11, 0.09, 0.08, 0.94), true)
		draw_rect(pill_rect, UiThemeHelper.EDGE_IRON, false, 2.0)

	var inner_l: float = pill_x + 22.0
	var inner_r: float = pill_x + pill_w - 22.0
	var kills_str: String = str(kills_num)
	var kills_w: float = f.get_string_size(kills_str, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
	# 第一行（y+30，距顶边 >= 18px）
	_draw_shadow_text(f, Vector2(inner_l, pill_y + 34.0), time_text, HORIZONTAL_ALIGNMENT_LEFT, 90.0, 17, Color("#f0e8d8"))
	draw_circle(Vector2(inner_r - kills_w - 11.0, pill_y + 28.0), 4.5, Color("#b84339"))
	_draw_shadow_text(f, Vector2(inner_r - 82.0, pill_y + 34.0), kills_str, HORIZONTAL_ALIGNMENT_RIGHT, 82.0, 17, Color("#f0e8d8"))

	# 第二行（y+60）
	var warm_mode_col: Color = Color("#c2b6a0") if mode_tag_color.b > mode_tag_color.r + 0.15 else mode_tag_color
	_draw_shadow_text(f, Vector2(inner_l, pill_y + 60.0), mode_tag_text, HORIZONTAL_ALIGNMENT_LEFT, 92.0, 13, warm_mode_col)
	_draw_shadow_text(f, Vector2(inner_r - 96.0, pill_y + 60.0), score_text, HORIZONTAL_ALIGNMENT_RIGHT, 96.0, 13, Color("#e6b44c"))

	# 第三行（y+84，距底边 >= 20px）
	if objective_text != "":
		_draw_shadow_text(f, Vector2(inner_l, pill_y + 84.0), objective_text, HORIZONTAL_ALIGNMENT_LEFT, inner_r - inner_l, 12, Color("#e8be62"))

func _draw_glyph_tex(center: Vector2, half_sz: float, tex: Texture2D, tint: Color) -> void:
	if tex != null:
		draw_texture_rect(tex, Rect2(center.x - half_sz, center.y - half_sz, half_sz * 2.0, half_sz * 2.0), false, tint)

func _draw_dial_glass_and_bezel(center: Vector2, half_sz: float) -> void:
	if _tex_dial_glass != null:
		var grect: Rect2 = Rect2(center.x - half_sz, center.y - half_sz, half_sz * 2.0, half_sz * 2.0)
		draw_texture_rect(_tex_dial_glass, grect, false, Color(1.0, 1.0, 1.0, 0.92))
	if _tex_gauge_bezel != null:
		var rect: Rect2 = Rect2(center.x - half_sz, center.y - half_sz, half_sz * 2.0, half_sz * 2.0)
		draw_texture_rect(_tex_gauge_bezel, rect, false, Color.WHITE)
	else:
		draw_arc(center, half_sz * 0.78, 0.0, TAU, 36, UiThemeHelper.EDGE_IRON, 3.0)

func _draw_liquid_badge(center: Vector2, rad: float, fill_ratio: float, liquid_col: Color, bg_col: Color, danger_glow: bool) -> void:
	if danger_glow:
		draw_circle(center, rad + 11.0, Color(liquid_col.r, liquid_col.g, liquid_col.b, 0.18))
	# 凹陷炭黑底槽阴影
	draw_circle(center, rad, bg_col)
	draw_circle(center, rad - 1.0, bg_col.darkened(0.28))

	var clamped: float = clampf(fill_ratio, 0.0, 1.0)
	var inner_r: float = rad - 1.8
	if clamped > 0.03:
		var surface_y: float = center.y + inner_r - (2.0 * inner_r * clamped)
		var y_start: float = maxf(center.y - inner_r + 1.0, surface_y)
		var y_end: float = center.y + inner_r - 1.0
		var y: float = y_start
		while y <= y_end:
			var dy: float = y - center.y
			var hw: float = sqrt(maxf(0.0, inner_r * inner_r - dy * dy))
			if hw > 1.0:
				var frac: float = (y - y_start) / maxf(1.0, y_end - y_start)
				var wave_shift: float = sin(_t * 4.5 + (y - y_start) * 0.35) * 1.1 if (y - y_start) < 4.0 and clamped < 0.96 else 0.0
				# 分层液面明暗渐变（顶亮底沉）
				var row_col: Color = liquid_col.lightened(0.16) if (y - y_start) < 2.8 else liquid_col.lerp(liquid_col.darkened(0.45), frac * 0.85)
				draw_line(Vector2(center.x - hw + wave_shift, y), Vector2(center.x + hw + wave_shift, y), row_col, 2.2)
			y += 2.0

	# 叠加凹陷玻璃反光层 + 废土锈铁刻度表盘
	_draw_dial_glass_and_bezel(center, 38.0)
