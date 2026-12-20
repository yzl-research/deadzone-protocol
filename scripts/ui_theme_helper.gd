class_name UiThemeHelper
extends RefCounted

# ============ V2.0 末日废土锈铁色板 (Wasteland V48.0) ============
const BG_SOOT: Color = Color("#151210")
const SLOT_IRON: Color = Color("#241f1b")
const EDGE_IRON: Color = Color("#524940")
const RUST_MID: Color = Color("#7d3e24")
const HAZARD_YELLOW: Color = Color("#c99c30")

const TEXT_TITLE: Color = Color("#f0c05a")
const TEXT_PRIMARY: Color = Color("#f0e8d8")
const TEXT_SECONDARY: Color = Color("#c2b6a0")
const TEXT_MUTED: Color = Color("#7a7064")
const TEXT_ACCENT: Color = Color("#4fd6dc")
const TEXT_POSITIVE: Color = Color("#52b87c")
const TEXT_DANGER: Color = Color("#d9534f")

const RARITY_COMMON: Color = Color("#9c9387")
const RARITY_RARE: Color = Color("#52b87c")
const RARITY_EPIC: Color = Color("#a87be0")
const RARITY_LEGEND: Color = Color("#e6b44c")

# Legacy compatibility aliases (mapped smoothly for non-migrated screens)
const UI_TEXT_STEEL: Color = Color("#f0e8d8")
const UI_TEXT_STEEL_DIM: Color = Color("#c2b6a0")
const UI_TEXT_GOLD: Color = Color("#f0c05a")
const UI_OUTLINE_COLOR: Color = Color(0.06, 0.04, 0.03, 0.98)
const UI_SHADOW_COLOR: Color = Color(0.0, 0.0, 0.0, 0.84)

# V2.0 Wasteland asset paths
const TEX_PANEL_WASTELAND: String = "res://assets/ui/wasteland/panel_wasteland.png"
const TEX_BTN_RUST_STEEL: String = "res://assets/ui/wasteland/btn_rust_steel.png"
const TEX_BTN_RUST_SQ: String = "res://assets/ui/wasteland/btn_rust_sq.png"
const TEX_BTN_RUST_RED: String = "res://assets/ui/wasteland/btn_rust_red.png"
const TEX_HEADER_PLAQUE: String = "res://assets/ui/wasteland/header_plaque_rust.png"
const TEX_GAUGE_BEZEL_RUST: String = "res://assets/ui/wasteland/gauge_bezel_rust.png"
const TEX_ICON_ARK_RADIO: String = "res://assets/ui/wasteland/icon_ark_radio.png"
const TEX_PANEL_HUD_NARROW: String = "res://assets/ui/wasteland/panel_hud_narrow.png"
const TEX_BTN_HUD_NARROW: String = "res://assets/ui/wasteland/btn_hud_narrow.png"
const TEX_BTN_HUD_SQ_NARROW: String = "res://assets/ui/wasteland/btn_hud_sq_narrow.png"
const TEX_DIAL_GLASS_OVERLAY: String = "res://assets/ui/wasteland/dial_glass_overlay.png"
const TEX_DIAL_GLYPH_HEART: String = "res://assets/ui/wasteland/dial_glyph_heart.png"
const TEX_DIAL_GLYPH_BIO: String = "res://assets/ui/wasteland/dial_glyph_bio.png"

# Legacy asset paths
const TEX_PANEL_STEEL: String = "res://assets/ui/wasteland/panel_wasteland.png"
const TEX_BTN_STEEL: String = "res://assets/ui/wasteland/btn_rust_steel.png"
const TEX_BTN_RED: String = "res://assets/ui/wasteland/btn_rust_red.png"
const TEX_BTN_ARROW_STEEL: String = "res://assets/ui/wasteland/btn_rust_sq.png"
const TEX_CARD_STEEL_SQ: String = "res://assets/ui/wasteland/panel_wasteland.png"
const SHADER_METALLIC: String = "res://shaders/metallic_text.gdshader"
const SHADER_RIM_OUTLINE: String = "res://shaders/rim_outline.gdshader"

static func make_nine_slice(tex_path: String, margin_h: float, margin_v: float, pad_h: float, pad_v: float, tint: Color = Color.WHITE) -> StyleBoxTexture:
	var sb: StyleBoxTexture = StyleBoxTexture.new()
	if ResourceLoader.exists(tex_path):
		sb.texture = load(tex_path) as Texture2D
	sb.texture_margin_left = margin_h
	sb.texture_margin_right = margin_h
	sb.texture_margin_top = margin_v
	sb.texture_margin_bottom = margin_v
	sb.content_margin_left = pad_h
	sb.content_margin_right = pad_h
	sb.content_margin_top = pad_v
	sb.content_margin_bottom = pad_v
	sb.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	sb.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	sb.modulate_color = tint
	return sb

# ============ V2.0 末日锈铁工厂方法 ============
static func make_wasteland_panel_style(pad_h: float = 34.0, pad_v: float = 30.0, tint: Color = Color.WHITE) -> StyleBoxTexture:
	return make_nine_slice(TEX_PANEL_WASTELAND, 52.0, 52.0, pad_h, pad_v, tint)

static func make_header_plaque_style(pad_h: float = 28.0, pad_v: float = 10.0, tint: Color = Color.WHITE) -> StyleBoxTexture:
	return make_nine_slice(TEX_HEADER_PLAQUE, 48.0, 18.0, pad_h, pad_v, tint)

static func make_rust_steel_btn_style(pad_h: float = 18.0, pad_v: float = 10.0, tint: Color = Color.WHITE) -> StyleBoxTexture:
	return make_nine_slice(TEX_BTN_RUST_STEEL, 48.0, 20.0, pad_h, pad_v, tint)

static func make_rust_sq_btn_style(pad_h: float = 8.0, pad_v: float = 8.0, tint: Color = Color.WHITE) -> StyleBoxTexture:
	return make_nine_slice(TEX_BTN_RUST_SQ, 20.0, 20.0, pad_h, pad_v, tint)

static func make_rust_red_btn_style(pad_h: float = 20.0, pad_v: float = 12.0, tint: Color = Color.WHITE) -> StyleBoxTexture:
	return make_nine_slice(TEX_BTN_RUST_RED, 48.0, 22.0, pad_h, pad_v, tint)

static func make_hud_narrow_panel_style(pad_h: float = 16.0, pad_v: float = 12.0, tint: Color = Color.WHITE) -> StyleBoxTexture:
	return make_nine_slice(TEX_PANEL_HUD_NARROW, 12.0, 12.0, pad_h, pad_v, tint)

static func make_hud_narrow_btn_style(pad_h: float = 12.0, pad_v: float = 6.0, tint: Color = Color.WHITE) -> StyleBoxTexture:
	return make_nine_slice(TEX_BTN_HUD_NARROW, 12.0, 10.0, pad_h, pad_v, tint)

static func make_hud_narrow_sq_btn_style(pad_h: float = 6.0, pad_v: float = 6.0, tint: Color = Color.WHITE) -> StyleBoxTexture:
	return make_nine_slice(TEX_BTN_HUD_SQ_NARROW, 10.0, 10.0, pad_h, pad_v, tint)

static func apply_hud_narrow_button(btn: Button, pad_h: float = 12.0, pad_v: float = 6.0, tint: Color = Color.WHITE, text_color: Color = TEXT_PRIMARY) -> void:
	btn.add_theme_stylebox_override("normal", make_hud_narrow_btn_style(pad_h, pad_v, tint))
	btn.add_theme_stylebox_override("hover", make_hud_narrow_btn_style(pad_h, pad_v, tint * Color(1.16, 1.13, 1.10, 1.0)))
	btn.add_theme_stylebox_override("pressed", make_hud_narrow_btn_style(pad_h, pad_v, tint * Color(0.78, 0.75, 0.72, 1.0)))
	btn.add_theme_stylebox_override("focus", make_hud_narrow_btn_style(pad_h, pad_v, tint * Color(1.12, 1.10, 1.08, 1.0)))
	btn.add_theme_color_override("font_color", text_color)
	btn.add_theme_color_override("font_hover_color", Color("#fff8ec"))
	btn.add_theme_color_override("font_pressed_color", TEXT_SECONDARY)
	btn.add_theme_constant_override("outline_size", 2)
	btn.add_theme_color_override("font_outline_color", UI_OUTLINE_COLOR)
	btn.modulate = Color.WHITE

static func apply_hud_narrow_sq_button(btn: Button, pad_h: float = 6.0, pad_v: float = 6.0, tint: Color = Color.WHITE, text_color: Color = TEXT_PRIMARY) -> void:
	btn.add_theme_stylebox_override("normal", make_hud_narrow_sq_btn_style(pad_h, pad_v, tint))
	btn.add_theme_stylebox_override("hover", make_hud_narrow_sq_btn_style(pad_h, pad_v, tint * Color(1.16, 1.13, 1.10, 1.0)))
	btn.add_theme_stylebox_override("pressed", make_hud_narrow_sq_btn_style(pad_h, pad_v, tint * Color(0.78, 0.75, 0.72, 1.0)))
	btn.add_theme_stylebox_override("focus", make_hud_narrow_sq_btn_style(pad_h, pad_v, tint * Color(1.12, 1.10, 1.08, 1.0)))
	btn.add_theme_color_override("font_color", text_color)
	btn.add_theme_color_override("font_hover_color", Color("#fff8ec"))
	btn.add_theme_color_override("font_pressed_color", TEXT_SECONDARY)
	btn.add_theme_constant_override("outline_size", 2)
	btn.add_theme_color_override("font_outline_color", UI_OUTLINE_COLOR)
	btn.modulate = Color.WHITE

static func make_wasteland_slot_style(pad_h: float = 18.0, pad_v: float = 12.0, accent_border: Color = EDGE_IRON, bg_color: Color = SLOT_IRON, left_accent: float = 3.0) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg_color
	sb.border_color = accent_border
	sb.border_width_left = int(maxf(1.0, left_accent))
	sb.border_width_right = 1
	sb.border_width_top = 1
	sb.border_width_bottom = 1
	sb.set_corner_radius_all(4)
	sb.content_margin_left = pad_h
	sb.content_margin_right = pad_h
	sb.content_margin_top = pad_v
	sb.content_margin_bottom = pad_v
	return sb

static func apply_rust_steel_button(btn: Button, pad_h: float = 18.0, pad_v: float = 10.0, tint: Color = Color.WHITE, text_color: Color = TEXT_PRIMARY) -> void:
	btn.add_theme_stylebox_override("normal", make_rust_steel_btn_style(pad_h, pad_v, tint))
	btn.add_theme_stylebox_override("hover", make_rust_steel_btn_style(pad_h, pad_v, tint * Color(1.16, 1.13, 1.10, 1.0)))
	btn.add_theme_stylebox_override("pressed", make_rust_steel_btn_style(pad_h, pad_v, tint * Color(0.78, 0.75, 0.72, 1.0)))
	btn.add_theme_stylebox_override("focus", make_rust_steel_btn_style(pad_h, pad_v, tint * Color(1.12, 1.10, 1.08, 1.0)))
	btn.add_theme_color_override("font_color", text_color)
	btn.add_theme_color_override("font_hover_color", Color("#fff8ec"))
	btn.add_theme_color_override("font_pressed_color", TEXT_SECONDARY)
	btn.add_theme_constant_override("outline_size", 2)
	btn.add_theme_color_override("font_outline_color", UI_OUTLINE_COLOR)
	btn.modulate = Color.WHITE

static func apply_rust_sq_button(btn: Button, pad_h: float = 8.0, pad_v: float = 8.0, tint: Color = Color.WHITE, text_color: Color = TEXT_PRIMARY) -> void:
	btn.add_theme_stylebox_override("normal", make_rust_sq_btn_style(pad_h, pad_v, tint))
	btn.add_theme_stylebox_override("hover", make_rust_sq_btn_style(pad_h, pad_v, tint * Color(1.16, 1.13, 1.10, 1.0)))
	btn.add_theme_stylebox_override("pressed", make_rust_sq_btn_style(pad_h, pad_v, tint * Color(0.78, 0.75, 0.72, 1.0)))
	btn.add_theme_stylebox_override("focus", make_rust_sq_btn_style(pad_h, pad_v, tint * Color(1.12, 1.10, 1.08, 1.0)))
	btn.add_theme_color_override("font_color", text_color)
	btn.add_theme_color_override("font_hover_color", Color("#fff8ec"))
	btn.add_theme_color_override("font_pressed_color", TEXT_SECONDARY)
	btn.add_theme_constant_override("outline_size", 2)
	btn.add_theme_color_override("font_outline_color", UI_OUTLINE_COLOR)
	btn.modulate = Color.WHITE

static func apply_rust_red_button(btn: Button, pad_h: float = 20.0, pad_v: float = 12.0, tint: Color = Color.WHITE, text_color: Color = TEXT_PRIMARY) -> void:
	btn.add_theme_stylebox_override("normal", make_rust_red_btn_style(pad_h, pad_v, tint))
	btn.add_theme_stylebox_override("hover", make_rust_red_btn_style(pad_h, pad_v, tint * Color(1.16, 1.10, 1.08, 1.0)))
	btn.add_theme_stylebox_override("pressed", make_rust_red_btn_style(pad_h, pad_v, tint * Color(0.78, 0.72, 0.70, 1.0)))
	btn.add_theme_stylebox_override("focus", make_rust_red_btn_style(pad_h, pad_v, tint * Color(1.12, 1.08, 1.06, 1.0)))
	btn.add_theme_color_override("font_color", text_color)
	btn.add_theme_color_override("font_hover_color", Color("#fff8ec"))
	btn.add_theme_color_override("font_pressed_color", TEXT_SECONDARY)
	btn.add_theme_constant_override("outline_size", 3)
	btn.add_theme_color_override("font_outline_color", UI_OUTLINE_COLOR)
	btn.modulate = Color.WHITE

static func apply_wasteland_slot_button(btn: Button, accent_color: Color = EDGE_IRON, text_color: Color = TEXT_PRIMARY, pad_h: float = 18.0, pad_v: float = 10.0, left_accent: float = 3.0) -> void:
	btn.add_theme_stylebox_override("normal", make_wasteland_slot_style(pad_h, pad_v, accent_color, SLOT_IRON, left_accent))
	btn.add_theme_stylebox_override("hover", make_wasteland_slot_style(pad_h, pad_v, accent_color, Color("#302923"), left_accent))
	btn.add_theme_stylebox_override("pressed", make_wasteland_slot_style(pad_h, pad_v, accent_color, Color("#1a1613"), left_accent))
	btn.add_theme_stylebox_override("focus", make_wasteland_slot_style(pad_h, pad_v, accent_color, Color("#302923"), left_accent))
	btn.add_theme_stylebox_override("disabled", make_wasteland_slot_style(pad_h, pad_v, TEXT_MUTED, Color("#191512"), left_accent))
	btn.add_theme_color_override("font_color", text_color)
	btn.add_theme_color_override("font_hover_color", Color("#fff8ec"))
	btn.add_theme_color_override("font_pressed_color", TEXT_SECONDARY)
	btn.add_theme_color_override("font_disabled_color", TEXT_MUTED)
	btn.add_theme_constant_override("outline_size", 1)
	btn.add_theme_color_override("font_outline_color", UI_OUTLINE_COLOR)
	btn.modulate = Color.WHITE

# ============ Legacy Compatibility Helpers ============
static func make_inner_slot_style(pad_h: float = 20.0, pad_v: float = 14.0, accent_border: Color = EDGE_IRON, bg_color: Color = SLOT_IRON, left_accent: float = 3.0) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg_color
	sb.border_color = accent_border
	sb.border_width_left = int(maxf(1.0, left_accent))
	sb.border_width_right = 1
	sb.border_width_top = 1
	sb.border_width_bottom = 1
	sb.set_corner_radius_all(4)
	sb.content_margin_left = pad_h
	sb.content_margin_right = pad_h
	sb.content_margin_top = pad_v
	sb.content_margin_bottom = pad_v
	return sb

static func make_card_steel_style(pad_h: float = 12.0, pad_v: float = 10.0, tint: Color = Color.WHITE, _margin_px: float = 52.0) -> StyleBoxTexture:
	return make_wasteland_panel_style(pad_h, pad_v, tint)

static func make_panel_style(pad_h: float = 22.0, pad_v: float = 18.0, tint: Color = Color.WHITE) -> StyleBoxTexture:
	return make_wasteland_panel_style(pad_h, pad_v, tint)

static func make_hud_panel_style(pad_h: float = 14.0, pad_v: float = 8.0, tint: Color = Color.WHITE) -> StyleBoxTexture:
	return make_wasteland_panel_style(pad_h, pad_v, tint)

static func make_steel_btn_style(pad_h: float = 18.0, pad_v: float = 10.0, tint: Color = Color.WHITE) -> StyleBoxTexture:
	return make_rust_steel_btn_style(pad_h, pad_v, tint)

static func make_arrow_btn_style(pad_h: float = 4.0, pad_v: float = 4.0, tint: Color = Color.WHITE) -> StyleBoxTexture:
	return make_rust_sq_btn_style(pad_h, pad_v, tint)

static func apply_arrow_button(btn: Button, pad_h: float = 4.0, pad_v: float = 4.0, tint: Color = Color.WHITE) -> void:
	btn.add_theme_stylebox_override("normal", make_arrow_btn_style(pad_h, pad_v, tint))
	btn.add_theme_stylebox_override("hover", make_arrow_btn_style(pad_h, pad_v, tint * Color(1.18, 1.18, 1.22, 1.0)))
	btn.add_theme_stylebox_override("pressed", make_arrow_btn_style(pad_h, pad_v, tint * Color(0.76, 0.78, 0.82, 1.0)))
	btn.add_theme_stylebox_override("focus", make_arrow_btn_style(pad_h, pad_v, tint * Color(1.12, 1.14, 1.18, 1.0)))
	btn.add_theme_color_override("font_color", UI_TEXT_STEEL)
	btn.add_theme_color_override("font_hover_color", Color("#fff8ec"))
	btn.add_theme_color_override("font_pressed_color", UI_TEXT_STEEL_DIM)
	btn.add_theme_constant_override("outline_size", 2)
	btn.add_theme_color_override("font_outline_color", UI_OUTLINE_COLOR)
	btn.modulate = Color.WHITE

static func make_red_btn_style(pad_h: float = 20.0, pad_v: float = 12.0, tint: Color = Color.WHITE) -> StyleBoxTexture:
	return make_rust_red_btn_style(pad_h, pad_v, tint)

static func apply_steel_panel(panel: PanelContainer, pad_h: float = 22.0, pad_v: float = 18.0, tint: Color = Color.WHITE) -> void:
	panel.add_theme_stylebox_override("panel", make_panel_style(pad_h, pad_v, tint))

static func apply_slot_button(btn: Button, accent_color: Color = TEXT_SECONDARY, text_color: Color = TEXT_PRIMARY, pad_h: float = 18.0, pad_v: float = 10.0, left_accent: float = 3.0) -> void:
	btn.add_theme_stylebox_override("normal", make_wasteland_slot_style(pad_h, pad_v, accent_color, SLOT_IRON, left_accent))
	btn.add_theme_stylebox_override("hover", make_wasteland_slot_style(pad_h, pad_v, accent_color, Color("#302923"), left_accent))
	btn.add_theme_stylebox_override("pressed", make_wasteland_slot_style(pad_h, pad_v, accent_color, Color("#1a1613"), left_accent))
	btn.add_theme_stylebox_override("focus", make_wasteland_slot_style(pad_h, pad_v, accent_color, Color("#302923"), left_accent))
	btn.add_theme_stylebox_override("disabled", make_wasteland_slot_style(pad_h, pad_v, TEXT_MUTED, Color("#191512"), left_accent))
	btn.add_theme_color_override("font_color", text_color)
	btn.add_theme_color_override("font_hover_color", TEXT_PRIMARY)
	btn.add_theme_color_override("font_pressed_color", TEXT_SECONDARY)
	btn.add_theme_color_override("font_disabled_color", TEXT_MUTED)
	btn.add_theme_constant_override("outline_size", 1)
	btn.add_theme_color_override("font_outline_color", UI_OUTLINE_COLOR)
	btn.modulate = Color.WHITE

static func apply_steel_button(btn: Button, pad_h: float = 18.0, pad_v: float = 10.0, tint: Color = Color.WHITE, text_color: Color = UI_TEXT_STEEL) -> void:
	btn.add_theme_stylebox_override("normal", make_steel_btn_style(pad_h, pad_v, tint))
	btn.add_theme_stylebox_override("hover", make_steel_btn_style(pad_h, pad_v, tint * Color(1.16, 1.16, 1.20, 1.0)))
	btn.add_theme_stylebox_override("pressed", make_steel_btn_style(pad_h, pad_v, tint * Color(0.78, 0.80, 0.84, 1.0)))
	btn.add_theme_stylebox_override("focus", make_steel_btn_style(pad_h, pad_v, tint * Color(1.12, 1.14, 1.18, 1.0)))
	btn.add_theme_color_override("font_color", text_color)
	btn.add_theme_color_override("font_hover_color", Color("#fff8ec"))
	btn.add_theme_color_override("font_pressed_color", UI_TEXT_STEEL_DIM)
	btn.add_theme_constant_override("outline_size", 3)
	btn.add_theme_color_override("font_outline_color", UI_OUTLINE_COLOR)
	btn.modulate = Color.WHITE

static func apply_red_button(btn: Button, pad_h: float = 20.0, pad_v: float = 12.0, tint: Color = Color.WHITE, text_color: Color = UI_TEXT_STEEL) -> void:
	btn.add_theme_stylebox_override("normal", make_red_btn_style(pad_h, pad_v, tint))
	btn.add_theme_stylebox_override("hover", make_red_btn_style(pad_h, pad_v, tint * Color(1.16, 1.12, 1.12, 1.0)))
	btn.add_theme_stylebox_override("pressed", make_red_btn_style(pad_h, pad_v, tint * Color(0.78, 0.75, 0.75, 1.0)))
	btn.add_theme_stylebox_override("focus", make_red_btn_style(pad_h, pad_v, tint * Color(1.12, 1.10, 1.10, 1.0)))
	btn.add_theme_color_override("font_color", text_color)
	btn.add_theme_color_override("font_hover_color", Color("#ffffff"))
	btn.add_theme_color_override("font_pressed_color", UI_TEXT_STEEL_DIM)
	btn.add_theme_constant_override("outline_size", 3)
	btn.add_theme_color_override("font_outline_color", UI_OUTLINE_COLOR)
	btn.modulate = Color.WHITE

static func make_metallic_text_material(is_gold: bool = false) -> ShaderMaterial:
	var mat: ShaderMaterial = ShaderMaterial.new()
	if ResourceLoader.exists(SHADER_METALLIC):
		mat.shader = load(SHADER_METALLIC) as Shader
	if is_gold:
		mat.set_shader_parameter("top_color", Color("#fff0cc"))
		mat.set_shader_parameter("mid_color", Color("#f0c05a"))
		mat.set_shader_parameter("bot_color", Color("#8a5d22"))
		mat.set_shader_parameter("brush_strength", 0.08)
		mat.set_shader_parameter("rim_strength", 0.30)
		mat.set_shader_parameter("bevel_shadow", 0.16)
	else:
		mat.set_shader_parameter("top_color", Color("#f8f1e4"))
		mat.set_shader_parameter("mid_color", Color("#d8cbb8"))
		mat.set_shader_parameter("bot_color", Color("#8a7e6e"))
		mat.set_shader_parameter("brush_strength", 0.07)
		mat.set_shader_parameter("rim_strength", 0.24)
		mat.set_shader_parameter("bevel_shadow", 0.14)
	return mat

static func apply_etched_label(lbl: Label, is_gold: bool = false, outline_sz: int = 3) -> void:
	lbl.add_theme_color_override("font_color", TEXT_TITLE if is_gold else TEXT_PRIMARY)
	lbl.add_theme_constant_override("outline_size", outline_sz)
	lbl.add_theme_color_override("font_outline_color", UI_OUTLINE_COLOR)
	lbl.add_theme_constant_override("shadow_offset_x", 0)
	lbl.add_theme_constant_override("shadow_offset_y", 1)
	lbl.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.78))
	lbl.modulate = Color.WHITE
	lbl.material = make_metallic_text_material(is_gold)

static func make_rim_outline_material(rim_col: Color = Color("#f0e8d8"), width_px: float = 1.6, boost: float = 0.08) -> ShaderMaterial:
	var mat: ShaderMaterial = ShaderMaterial.new()
	if ResourceLoader.exists(SHADER_RIM_OUTLINE):
		mat.shader = load(SHADER_RIM_OUTLINE) as Shader
	mat.set_shader_parameter("rim_color", Color(rim_col.r, rim_col.g, rim_col.b, 0.90))
	mat.set_shader_parameter("rim_width", width_px)
	mat.set_shader_parameter("brightness_boost", boost)
	return mat

static func make_avatar_slot_style(accent: Color = EDGE_IRON) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = BG_SOOT
	sb.border_color = Color(accent.r, accent.g, accent.b, 0.85)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(4)
	return sb
