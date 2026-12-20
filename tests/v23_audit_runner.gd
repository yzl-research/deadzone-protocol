extends Node

const GODOT_RES_PREFIX := "res://"
var _passed: int = 0
var _failed: int = 0

func _check(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		printerr("[V23 AUDIT FAIL] " + msg)

func _ready() -> void:
	# 1. Asset checks
	_check(ResourceLoader.exists("res://assets/ui/tactical/btn_arrow_steel.png"), "btn_arrow_steel.png exists")
	_check(ResourceLoader.exists("res://assets/vfx/vfx_plasma_orb.png"), "vfx_plasma_orb.png exists")
	var m_tex: Texture2D = load("res://assets/sprites/missile.png") as Texture2D
	_check(m_tex != null and m_tex.get_width() >= 96, "upgraded missile.png is >= 96px wide")

	# 2. UiThemeHelper arrow button helper
	var arr_sb: StyleBoxTexture = UiThemeHelper.make_arrow_btn_style()
	_check(arr_sb != null and arr_sb.texture != null, "make_arrow_btn_style returns valid StyleBoxTexture")
	_check(arr_sb.texture.resource_path.ends_with("btn_arrow_steel.png"), "arrow style uses btn_arrow_steel.png")

	# 3. Code checks for thin cyan circle removal & emoji cleanup
	var ws_txt: String = FileAccess.get_file_as_string("res://scripts/weapon_system.gd")
	_check(not ws_txt.contains("PI * 1.5, 20, Color(0.45, 0.96, 1.0"), "weapon_system removed bare 270deg cyan arc")
	_check(ws_txt.contains("_tex_vfx_plasma_orb"), "weapon_system uses vfx_plasma_orb.png")
	_check(ws_txt.contains("Vector2(0.50, 0.50)"), "weapon_system scales 2x HiDPI missile down to 0.50")

	var vfx_txt: String = FileAccess.get_file_as_string("res://scripts/vfx_manager.gd")
	_check(not vfx_txt.contains("draw_arc(rpos, rad, 0.0, TAU, 32, rim_c"), "vfx_manager softened bare non-explosion ring")

	var main_txt: String = FileAccess.get_file_as_string("res://scripts/main.gd")
	_check(main_txt.contains("UiThemeHelper.apply_arrow_button("), "main.gd uses chamfered steel arrow buttons")
	_check(not main_txt.contains("🛰 正在撤离隔离区"), "evacuation modal removed satellite emoji")
	_check(not main_txt.contains("⛺ 正在返回战术营地"), "evacuation modal removed tent emoji")
	_check(not main_txt.contains("🪙 +%d 废土币"), "evacuation modal removed coin emoji")

	# 4. KillstreakHudBadge uses StyleBoxTexture
	var ks: KillstreakHudBadge = KillstreakHudBadge.new()
	add_child(ks)
	await get_tree().process_frame
	var ks_sb: StyleBox = ks.get_theme_stylebox("panel")
	_check(ks_sb is StyleBoxTexture, "KillstreakHudBadge card uses StyleBoxTexture")
	ks.update_streak(25, 2, "暴走", Color("#ff4757"), 0.8)
	_check(ks.visible, "KillstreakHudBadge displays properly at 25 streak")
	ks.queue_free()

	# 5. StatusBadges loads dark steel texture
	var sb: StatusBadges = StatusBadges.new()
	add_child(sb)
	await get_tree().process_frame
	_check(sb._tex_panel_steel != null, "StatusBadges loaded panel_steel.png")
	sb.queue_free()

	print("[V23 AUDIT] passed=%d failed=%d" % [_passed, _failed])
	get_tree().quit(0 if _failed == 0 else 1)
