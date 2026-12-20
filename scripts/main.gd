extends Node2D

var player: SurvivorPlayer
var spawner: ZombieSpawner
var weapons: WeaponSystem
var classes: ClassSystem
var pets: PetSystem
var vfx: VfxManager
var pickups: PickupManager
var biome_hazards: BiomeHazardSystem
var tactical_events: TacticalEventSystem
const HUD_ROW2_TOP: float = 126.0
const HUD_ROW2_BOT: float = 174.0
const HUD_RAIL_RESERVE: float = 172.0
const HUD_ROW3_CALLIN_TOP: float = 186.0
const HUD_ROW3_KILLSTREAK_TOP: float = 242.0
const HUD_ROW3_DEV_TOP: float = 310.0
const HUD_ROW4_TOP: float = 186.0
const HUD_ROW4_BOSS_CLEAR_TOP: float = 258.0
const HUD_ROW4_MAX_W: float = 518.0
const HUD_SLOT_MIN_LEFT: float = 16.0

var _radio_toast_panel: PanelContainer = null
var _radio_toast_avatar: TextureRect = null
var _radio_toast_sender: Label = null
var _radio_toast_lbl: Label = null
var _radio_toast_tween: Tween = null
var _briefing_overlay: CanvasLayer = null
var _briefing_tween: Tween = null
var _hud_objective_lbl: Label = null
var _ending_choice_row: HBoxContainer = null
var killstreak: KillstreakSystem
var camera: Camera2D
var _road_bg: Sprite2D
var _env_mod: CanvasModulate = null
var _world_sort: Node2D = null
var _biome_props_root: Node2D = null
var _biome_edges_root: Node2D = null
var _biome_ground_tile_sz: float = 512.0

var _badges: StatusBadges
var _trial_panel: PanelContainer
var _trial_label: Label
var _trial_bar: ColorRect
var _skill_btn: Button
var _ult_btn: Button

var _hud_combo: Label
var _killstreak_badge: KillstreakHudBadge = null
var _hud_banner: Label
var _hud_airdrop: Label
var _overdrive_tint: ColorRect
var _boss_hud: BossHudWidget = null

var _menu_overlay: Control
var _menu_codex_btn: Button = null
var _menu_story_btn: Button = null
var _story_overlay: Control = null
var _story_panel: PanelContainer = null
var _story_body_lbl: Label = null
var _story_title_lbl: Label = null
var _story_sub_lbl: Label = null
var _story_boss_lbl: Label = null
var _story_lore_box: VBoxContainer = null
var _story_tab_row: HBoxContainer = null
var _story_tab_id: String = "bg"
var _dev_overlay: Control = null
var _dev_panel: PanelContainer = null
var _dev_badge_layer: CanvasLayer = null
var _dev_modal_layer: CanvasLayer = null
var _dev_from_pause: bool = false
var _dev_prev_paused: bool = false
var _dev_badge_btn: Button = null
var _pause_dev_btn: Button = null
var _dev_unlock_btn: Button = null
var _dev_god_btn: Button = null
var _dev_in_run_btns: Array[Button] = []
var _dev_ver_tap_count: int = 0
var _dev_ver_tap_last_ms: int = 0
var _dev_entry_btn: Button = null
var _boss_flash_rect: ColorRect = null
var _menu_privacy_btn: Button = null
var _menu_cfg_row: Control = null
var _menu_dock: Control = null
var _menu_coins_lbl: Label
var _menu_stats_lbl: Label
var _diff_btn_row: HBoxContainer
var _diff_desc_lbl: Label
var _biome_btns: Dictionary = {}
var _biome_sub_lbl: Label = null
var _settings_overlay: ColorRect = null
var _mode_select_overlay: ColorRect = null
var _chip_modal_overlay: ColorRect = null
var _chip_modal_box: VBoxContainer = null
var _mode_diff_pill_btn: Button = null
var _mode_biome_pill_btn: Button = null
var _mode_summary_lbl: Label = null
var _biome_hint_override: String = ""
var _active_biome_id: String = "wasteland"
var _run_score: int = 0
var _score_sec_accum: float = 0.0
var _free_rerolls: int = 0
var _extra_picks_left: int = 0
var _double_pick_bought: bool = false
var _last_offer_keys: Array[String] = []
var _cur_upgrade_header: String = ""
var _codex_overlay: ColorRect
var _codex_tab_id: String = "recipes"
var _milestones_tab_id: String = "pet_set"
var _endless_card_layer: CanvasLayer = null
var _endless_card_panel: PanelContainer = null
var _endless_card_tween: Tween = null
var _boss_intro_layer: CanvasLayer = null
var _boss_intro_top_bar: ColorRect = null
var _boss_intro_bot_bar: ColorRect = null
var _boss_intro_strip: PanelContainer = null
var _boss_intro_title: Label = null
var _boss_intro_sub: Label = null
var _boss_intro_tween: Tween = null
var _boss_intro_cam_tween: Tween = null
var _boss_intro_unit: ZombieUnit = null
var _boss_intro_base_scale: Vector2 = Vector2.ONE
var _privacy_overlay: ColorRect
var _pet_shop_overlay: ColorRect
var _pet_shop_box: VBoxContainer
var _pet_shop_coins_lbl: Label
var _menu_milestones_btn: Button = null
var _menu_bounty_btn: Button = null
var _menu_milestones_badge: PanelContainer = null
var _menu_milestones_badge_lbl: Label = null
var _menu_bounty_badge: PanelContainer = null
var _menu_bounty_badge_lbl: Label = null
var _bounty_modal: BountyModalUI = null
var _run_evolutions: int = 0
var _run_synergies: int = 0
var _milestones_overlay: ColorRect = null
var _milestones_box: VBoxContainer = null
var _milestones_coins_lbl: Label = null
var _warehouse_overlay: ColorRect = null
var _warehouse_title_lbl: Label = null
var _warehouse_coins_lbl: Label = null
var _warehouse_box: VBoxContainer = null
var _warehouse_tab: String = "weapons"
var _virtual_joystick: VirtualJoystick = null
var _onboarding_guide: OnboardingGuide = null
var _pet_shop_tab: String = "class"
var _pet_class_filter: String = "mech"
var _chip_choices: Array[Dictionary] = []
var _chip_free_rerolls: int = 3
var _chip_paid_rerolls: int = 0
var _chip_total_rolls: int = 0
var _double_pick_lv_left: int = 0
var _codex_box: VBoxContainer
var _hud_codex_btn: Button
var _hud_pause_btn: Button
var _codex_prev_paused: bool = false
var _codex_from_pause: bool = false
var _pause_overlay: ColorRect
var _pause_panel: PanelContainer
var _pause_stats_lbl: Label
var _pause_main_box: VBoxContainer
var _pause_confirm_box: VBoxContainer
var _exit_anim_overlay: ColorRect
var _exit_anim_playing: bool = false
var _talent_grid: VBoxContainer
var _upgrade_overlay: ColorRect
var _upgrade_box: VBoxContainer
var _result_overlay: ColorRect
var _result_panel: PanelContainer
var _result_title: Label
var _result_summary: Label
var _result_dps_panel: ResultDpsPanel = null
var _menu_input_router: Node = null

var _combo: int = 0
var _combo_timer: float = 0.0
const _FALLBACK_ICONS: Dictionary = {
	"res://assets/ui/icons/icon_blade.png": "res://assets/vfx/vfx_whip_slash.png",
	"res://assets/ui/icon_mutation.png": "res://assets/vfx/vfx_acid_pool.png",
	"res://assets/ui/icons/icon_bloodcore.png": "res://assets/vfx/vfx_blood_leech.png",
	"res://assets/ui/icons/icon_saw.png": "res://assets/vfx/vfx_bone_spear.png",
	"res://assets/ui/icon_bone_whip.png": "res://assets/vfx/vfx_whip_slash.png",
	"res://assets/ui/icon_acid_spit.png": "res://assets/vfx/vfx_acid_pool.png",
	"res://assets/ui/icon_blood_leech.png": "res://assets/vfx/vfx_blood_leech.png",
	"res://assets/ui/icon_bone_spike.png": "res://assets/vfx/vfx_bone_spear.png"
}
var _banner_timer: float = 0.0
var _banner_tween: Tween = null
var _hint_inf50_shown: bool = false
var _hint_serum_shown: bool = false
var _last_back_press_msec: int = 0
var _hud_title_box: VBoxContainer = null
var _shop_tab: String = "chips"
var _shop_main_tab: String = "weapons"
var _weapon_class_filter: String = "mech"
var _pending_upgrade_queue: Array[int] = []
var _run_started: bool = false
var _trial_prompted: bool = false
var _class_theme_color: Color = Color("#cfd8e3")
var _class_badge_name: String = ""

var _airdrop_active: bool = false
var _airdrop_pos: Vector2 = Vector2.ZERO
var _airdrop_progress: float = 0.0
var _airdrop_cd: float = 42.0
var _airdrop_light: PointLight2D
var _tex_airdrop: Texture2D
var _airdrop_edge_btn: Button
var _serum_edge_btn: Button
var _last_level_growth_text: String = ""
var _callin_btn: Button
var _callin_overlay: ColorRect
var _infected_modal: ColorRect
var _serums_picked_run: int = 0
var _boss_kills_run: int = 0
var _infected_prompted_run: bool = false
var _serum_cd: float = 18.0
var _mid_run_save_timer: float = 0.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	get_tree().quit_on_go_back = false
	Engine.max_fps = 60
	var router: ModalInputRouter = ModalInputRouter.new()
	router.main_ref = self
	_menu_input_router = router
	add_child(router)
	_tex_airdrop = load("res://assets/sprites/airdrop_crate.png") as Texture2D
	_build_wasteland_background()
	_build_world_entities()
	_build_lighting()
	_build_ui_and_joystick()
	_onboarding_guide = OnboardingGuide.new()
	add_child(_onboarding_guide)
	_open_main_menu()
	if OS.get_environment("DZ_RUN_SMOKE_TESTS") == "1":
		var runner_script: Script = load("res://tests/smoke_test_runner.gd") as Script
		if runner_script != null:
			var runner: Node = runner_script.new() as Node
			add_child(runner)
			runner.call_deferred("run_all", self)

func _build_wasteland_background() -> void:
	_road_bg = Sprite2D.new()
	_road_bg.texture = load("res://assets/env/ground_asphalt.png") as Texture2D
	_road_bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_road_bg.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	_road_bg.region_enabled = true
	_road_bg.region_rect = Rect2(-1280.0, -1792.0, 2560.0, 3584.0)
	_road_bg.centered = true
	_road_bg.z_index = -20
	add_child(_road_bg)

func _build_world_entities() -> void:
	vfx = VfxManager.new()
	vfx.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(vfx)

	pickups = PickupManager.new()
	pickups.process_mode = Node.PROCESS_MODE_PAUSABLE
	pickups.pickup_radius = 132.0
	add_child(pickups)

	var world_sort: Node2D = Node2D.new()
	world_sort.y_sort_enabled = true
	_world_sort = world_sort
	add_child(world_sort)

	_biome_edges_root = Node2D.new()
	_biome_edges_root.name = "BiomeEdgesRoot"
	_biome_edges_root.z_index = -12
	add_child(_biome_edges_root)

	_biome_props_root = Node2D.new()
	_biome_props_root.name = "BiomePropsRoot"
	_biome_props_root.y_sort_enabled = true
	world_sort.add_child(_biome_props_root)
	_rebuild_biome_scenery(SaveManager.selected_biome)

	spawner = ZombieSpawner.new()
	spawner.process_mode = Node.PROCESS_MODE_PAUSABLE
	spawner.vfx = vfx
	spawner.wave_changed.connect(_on_wave_changed)
	spawner.zombie_died.connect(_on_zombie_died)
	spawner.boss_spawned.connect(_on_boss_spawned)
	spawner.mid_boss_defeated.connect(_on_mid_boss_defeated)
	spawner.endless_loop_cleared.connect(_on_endless_loop_cleared)
	world_sort.add_child(spawner)

	player = SurvivorPlayer.new()
	player.process_mode = Node.PROCESS_MODE_PAUSABLE
	player.position = Vector2.ZERO
	player.zombie_spawner = spawner
	player.vfx = vfx
	player.stats_changed.connect(_refresh_hud)
	player.leveled_up.connect(_on_player_leveled_up)
	player.overdrive_ended.connect(_on_overdrive_ended)
	player.frost_shield_shattered.connect(_on_frost_shield_shattered)
	player.spawner_ref = spawner
	player.revived.connect(_on_player_revived)
	player.died.connect(_on_player_died)
	player.hidden_infected_ready.connect(_on_hidden_infected_ready)
	player.rampage_triggered.connect(func(_c: int) -> void: _check_hidden_infected_unlock())
	world_sort.add_child(player)

	spawner.player = player
	pickups.player = player
	pickups.xp_collected.connect(_on_xp_collected)
	pickups.heal_collected.connect(_on_heal_collected)
	pickups.magnet_collected.connect(_on_magnet_collected)
	pickups.serum_collected.connect(_on_serum_collected)

	weapons = WeaponSystem.new()
	weapons.process_mode = Node.PROCESS_MODE_PAUSABLE
	weapons.player = player
	weapons.spawner = spawner
	weapons.vfx = vfx
	weapons.evolved.connect(_on_weapon_evolved)
	weapons.dual_synergy_unlocked.connect(_on_dual_synergy_unlocked)
	weapons.combat_event.connect(_on_combat_event)
	weapons.weapon_attacked.connect(_on_weapon_attacked)
	add_child(weapons)
	player.weapons_ref = weapons

	classes = ClassSystem.new()
	classes.process_mode = Node.PROCESS_MODE_PAUSABLE
	classes.player = player
	classes.spawner = spawner
	classes.weapons = weapons
	classes.vfx = vfx
	classes.trial_updated.connect(_on_trial_updated)
	classes.class_unlocked.connect(_on_class_unlocked)
	classes.ultimate_unlocked.connect(_on_ultimate_unlocked)
	classes.skill_banner.connect(_show_banner)
	add_child(classes)

	pets = PetSystem.new()
	pets.process_mode = Node.PROCESS_MODE_PAUSABLE
	pets.player = player
	pets.spawner = spawner
	pets.weapons = weapons
	pets.pickups = pickups
	pets.vfx = vfx
	add_child(pets)

	biome_hazards = BiomeHazardSystem.new()
	biome_hazards.process_mode = Node.PROCESS_MODE_PAUSABLE
	biome_hazards.setup(player, spawner, pickups, vfx)
	biome_hazards.hazard_banner.connect(_show_banner)
	biome_hazards.overcharge_changed.connect(_on_biome_overcharge_changed)
	add_child(biome_hazards)
	tactical_events = TacticalEventSystem.new()
	tactical_events.process_mode = Node.PROCESS_MODE_PAUSABLE
	tactical_events.setup(player)
	tactical_events.set_world_refs(spawner, vfx)
	tactical_events.event_started.connect(func(title: String, hint: String, col: Color) -> void:
		_show_radio_toast("【战术事件】%s：%s" % [title, hint], col)
	)
	tactical_events.event_completed.connect(func(_eid: String, coins: int, lore_id: String, summary: String) -> void:
		SaveManager.scrap_coins += coins
		if lore_id != "":
			SaveManager.collect_lore(lore_id)
		SaveManager.save_data()
		_show_radio_toast(summary, UiThemeHelper.TEXT_POSITIVE)
	)
	tactical_events.event_expired.connect(func(title: String) -> void:
		_show_radio_toast("战术事件已超时：%s" % title, UiThemeHelper.TEXT_SECONDARY)
	)
	add_child(tactical_events)

	killstreak = KillstreakSystem.new()
	killstreak.process_mode = Node.PROCESS_MODE_PAUSABLE
	killstreak.tier_changed.connect(_on_killstreak_tier_changed)
	killstreak.streak_updated.connect(_on_killstreak_updated)
	add_child(killstreak)

	_airdrop_light = PointLight2D.new()
	_airdrop_light.texture = load("res://assets/lights/radial_glow.png") as Texture2D
	_airdrop_light.texture_scale = 2.6
	_airdrop_light.color = Color("#2ef292")
	_airdrop_light.energy = 1.65
	_airdrop_light.visible = false
	add_child(_airdrop_light)

	camera = Camera2D.new()
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 7.5
	player.add_child(camera)
	vfx.bind_camera(camera)

func _build_lighting() -> void:
	_env_mod = CanvasModulate.new()
	_env_mod.color = Color("#667696")
	add_child(_env_mod)

func _make_nine_slice_style(tex_path: String, margin_h: float, margin_v: float, pad_h: float, pad_v: float, tint: Color = Color.WHITE) -> StyleBoxTexture:
	return UiThemeHelper.make_nine_slice(tex_path, margin_h, margin_v, pad_h, pad_v, tint)

func _make_metallic_text_material(is_gold: bool = false) -> ShaderMaterial:
	return UiThemeHelper.make_metallic_text_material(is_gold)

func _build_military_theme() -> Theme:
	var th: Theme = Theme.new()
	th.set_color("font_color", "Label", UiThemeHelper.UI_TEXT_STEEL)
	th.set_constant("outline_size", "Label", 3)
	th.set_color("font_outline_color", "Label", UiThemeHelper.UI_OUTLINE_COLOR)
	th.set_constant("shadow_offset_x", "Label", 0)
	th.set_constant("shadow_offset_y", "Label", 1)
	th.set_color("font_shadow_color", "Label", UiThemeHelper.UI_SHADOW_COLOR)
	th.set_color("font_color", "Button", UiThemeHelper.UI_TEXT_STEEL)
	th.set_color("font_hover_color", "Button", Color("#eef4fa"))
	th.set_color("font_pressed_color", "Button", UiThemeHelper.UI_TEXT_STEEL_DIM)
	th.set_constant("outline_size", "Button", 3)
	th.set_color("font_outline_color", "Button", UiThemeHelper.UI_OUTLINE_COLOR)
	return th

func _cycle_difficulty(step: int) -> void:
	var defs: Array[Dictionary] = ZombieSpawner.get_difficulty_defs()
	if defs.is_empty():
		return
	var idx: int = 0
	for i: int in range(defs.size()):
		if str(defs[i].get("id", "")) == SaveManager.selected_difficulty:
			idx = i
			break
	var next_i: int = (idx + step + defs.size()) % defs.size()
	_on_select_difficulty(str(defs[next_i].get("id", "easy")))

func _cycle_biome(step: int) -> void:
	var unlocked_ids: Array[String] = []
	for b_def: Dictionary in StageBiomeSystem.get_all_biomes():
		var bid: String = str(b_def.get("id", "wasteland"))
		if StageBiomeSystem.is_unlocked(bid, SaveManager):
			unlocked_ids.append(bid)
	if unlocked_ids.is_empty():
		return
	var idx: int = unlocked_ids.find(SaveManager.selected_biome)
	if idx < 0:
		idx = 0
	var next_i: int = (idx + step + unlocked_ids.size()) % unlocked_ids.size()
	_on_select_biome(unlocked_ids[next_i])
	_refresh_talent_menu()

func _make_box_style(bg: Color, border: Color, border_w: int = 2, radius: int = 12, pad: int = 12) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	sb.set_content_margin_all(pad)
	return sb

func _build_ui_and_joystick() -> void:
	var ui_layer: CanvasLayer = CanvasLayer.new()
	ui_layer.layer = 10
	ui_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(ui_layer)

	var root: Control = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = _build_military_theme()
	ui_layer.add_child(root)

	var edge_frame: Panel = Panel.new()
	edge_frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	edge_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ef_sb: StyleBoxFlat = StyleBoxFlat.new()
	ef_sb.bg_color = Color(0.0, 0.0, 0.0, 0.0)
	ef_sb.border_width_left = 6
	ef_sb.border_width_top = 6
	ef_sb.border_width_right = 6
	ef_sb.border_width_bottom = 6
	ef_sb.border_color = Color("#9c3c32")
	edge_frame.add_theme_stylebox_override("panel", ef_sb)
	edge_frame.modulate = Color(1.0, 1.0, 1.0, 0.0)
	_overdrive_tint = ColorRect.new()
	_overdrive_tint.visible = false
	_overdrive_tint.set_meta("edge_frame", edge_frame)
	root.add_child(edge_frame)
	root.add_child(_overdrive_tint)

	_badges = StatusBadges.new()
	_badges.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_badges.offset_bottom = 120.0
	root.add_child(_badges)

	# 职业试炼迷你进度胶囊
	_trial_panel = PanelContainer.new()
	_trial_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_trial_panel.offset_top = HUD_ROW2_TOP
	_trial_panel.offset_bottom = HUD_ROW2_BOT
	_trial_panel.offset_left = HUD_SLOT_MIN_LEFT
	_trial_panel.offset_right = -186.0
	_trial_panel.clip_contents = true
	_trial_panel.visible = false
	_trial_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_trial_panel.add_theme_stylebox_override("panel", UiThemeHelper.make_inner_slot_style(14.0, 8.0, UiThemeHelper.EDGE_IRON, Color(0.14, 0.12, 0.11, 0.94), 3.0))
	root.add_child(_trial_panel)

	var tv: VBoxContainer = VBoxContainer.new()
	tv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_trial_panel.add_child(tv)

	_trial_label = Label.new()
	_trial_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_trial_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_trial_label.clip_text = true
	_trial_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_trial_label.add_theme_font_size_override("font_size", 13)
	_trial_label.modulate = UiThemeHelper.UI_TEXT_STEEL
	tv.add_child(_trial_label)

	var ttrack: ColorRect = ColorRect.new()
	ttrack.custom_minimum_size = Vector2(0.0, 6.0)
	ttrack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ttrack.clip_contents = true
	ttrack.color = Color(0.22, 0.18, 0.15, 0.9)
	tv.add_child(ttrack)

	_trial_bar = ColorRect.new()
	_trial_bar.position = Vector2.ZERO
	_trial_bar.size = Vector2(0.0, 6.0)
	_trial_bar.color = UiThemeHelper.HAZARD_YELLOW
	ttrack.add_child(_trial_bar)

	# 响应式 Boss 血条与护盾/阶段状态组件
	_boss_hud = BossHudWidget.new()
	_boss_hud.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_boss_hud.offset_top = HUD_ROW4_TOP
	_boss_hud.offset_left = HUD_SLOT_MIN_LEFT
	_boss_hud.offset_right = -HUD_RAIL_RESERVE
	_boss_hud.visible = false
	root.add_child(_boss_hud)

	_hud_airdrop = Label.new()
	_hud_airdrop.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_hud_airdrop.offset_left = 230.0
	_hud_airdrop.offset_right = -144.0
	_hud_airdrop.offset_top = 244.0
	_hud_airdrop.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hud_airdrop.add_theme_font_size_override("font_size", 26)
	_hud_airdrop.add_theme_constant_override("outline_size", 5)
	_hud_airdrop.add_theme_color_override("font_outline_color", Color(0.08, 0.06, 0.05, 0.95))
	_hud_airdrop.modulate = Color("#2ef292")
	_hud_airdrop.visible = false
	_hud_airdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_hud_airdrop)

	# 空投屏幕边缘醒目追踪箭头（箱子在视野外时实时指向方向与距离）
	_airdrop_edge_btn = Button.new()
	_airdrop_edge_btn.focus_mode = Control.FOCUS_NONE
	_airdrop_edge_btn.text = "空投"
	_airdrop_edge_btn.visible = false
	_airdrop_edge_btn.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_airdrop_edge_btn.add_theme_font_size_override("font_size", 18)
	var aeb_sb: StyleBoxFlat = UiThemeHelper.make_inner_slot_style(12.0, 6.0, UiThemeHelper.TEXT_POSITIVE, Color(0.13, 0.10, 0.08, 0.90), 3.0)
	_airdrop_edge_btn.add_theme_stylebox_override("normal", aeb_sb)
	_airdrop_edge_btn.modulate = Color("#2ef292")
	root.add_child(_airdrop_edge_btn)

	_serum_edge_btn = Button.new()
	_serum_edge_btn.focus_mode = Control.FOCUS_NONE
	_serum_edge_btn.text = "血清"
	_serum_edge_btn.visible = false
	_serum_edge_btn.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_serum_edge_btn.add_theme_font_size_override("font_size", 18)
	var seb_sb: StyleBoxFlat = UiThemeHelper.make_inner_slot_style(12.0, 6.0, UiThemeHelper.TEXT_ACCENT, Color(0.11, 0.09, 0.08, 0.90), 3.0)
	_serum_edge_btn.add_theme_stylebox_override("normal", seb_sb)
	_serum_edge_btn.modulate = Color("#5ceeff")
	root.add_child(_serum_edge_btn)

	# 局内右侧「📡 呼叫」按钮（战斗中花废土币呼叫核弹/空投/急救）
	_callin_btn = Button.new()
	_callin_btn.focus_mode = Control.FOCUS_NONE
	_callin_btn.text = "呼叫"
	_callin_btn.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_callin_btn.offset_left = -132.0
	_callin_btn.offset_top = HUD_ROW3_CALLIN_TOP
	_callin_btn.offset_right = -16.0
	_callin_btn.offset_bottom = HUD_ROW3_CALLIN_TOP + 48.0
	_callin_btn.add_theme_font_size_override("font_size", 15)
	UiThemeHelper.apply_hud_narrow_button(_callin_btn, 14.0, 8.0)
	_callin_btn.visible = false
	_callin_btn.pressed.connect(_open_callin_modal)
	root.add_child(_callin_btn)

	_killstreak_badge = KillstreakHudBadge.new()
	_killstreak_badge.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_killstreak_badge.offset_left = -160.0
	_killstreak_badge.offset_right = -16.0
	_killstreak_badge.offset_top = 294.0
	root.add_child(_killstreak_badge)

	_hud_combo = Label.new()
	_hud_combo.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	_hud_combo.offset_top = HUD_ROW3_CALLIN_TOP
	_hud_combo.offset_left = 18.0
	_hud_combo.offset_right = 220.0
	_hud_combo.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_hud_combo.add_theme_font_size_override("font_size", 28)
	_hud_combo.add_theme_constant_override("outline_size", 6)
	_hud_combo.add_theme_color_override("font_outline_color", Color(0.08, 0.02, 0.04, 0.95))
	_hud_combo.modulate = Color("#ffd43b")
	_hud_combo.visible = false
	_hud_combo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_hud_combo)

	_hud_banner = Label.new()
	_hud_banner.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_hud_banner.offset_top = 296.0
	_hud_banner.offset_left = HUD_SLOT_MIN_LEFT
	_hud_banner.offset_right = -HUD_RAIL_RESERVE
	_hud_banner.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hud_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_hud_banner.add_theme_font_size_override("font_size", 20)
	_hud_banner.add_theme_constant_override("outline_size", 6)
	_hud_banner.add_theme_color_override("font_outline_color", Color(0.06, 0.02, 0.04, 0.95))
	_hud_banner.modulate = Color("#ffd43b")
	_hud_banner.visible = false
	_hud_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_hud_banner)

	# 左侧动态虚拟摇杆（限制在左侧 72% 区域，把右下角留给主动技与终极大招按钮）
	var vj: VirtualJoystick = VirtualJoystick.new()
	_virtual_joystick = vj
	vj.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vj.offset_top = 200.0
	vj.offset_right = -160.0
	vj.joystick_mode = VirtualJoystick.JOYSTICK_FIXED if SaveManager.fixed_joystick else VirtualJoystick.JOYSTICK_DYNAMIC
	vj.visibility_mode = VirtualJoystick.VISIBILITY_ALWAYS
	vj.joystick_size = 148.0
	vj.tip_size = 62.0
	vj.deadzone_ratio = 0.12
	vj.initial_offset_ratio = Vector2(0.42, 0.78)
	vj.action_left = &"move_left"
	vj.action_right = &"move_right"
	vj.action_up = &"move_up"
	vj.action_down = &"move_down"
	root.add_child(vj)

	# 右下角：职业主动技按钮 (Space) + 独立清屏终极大招按钮 (E)
	_skill_btn = Button.new()
	_skill_btn.focus_mode = Control.FOCUS_NONE
	_skill_btn.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	_skill_btn.offset_left = -132.0
	_skill_btn.offset_top = -152.0
	_skill_btn.offset_right = -24.0
	_skill_btn.offset_bottom = -44.0
	_skill_btn.add_theme_font_size_override("font_size", 16)
	_skill_btn.visible = false
	_skill_btn.pressed.connect(func() -> void:
		if classes.trigger_active_skill() and _onboarding_guide != null:
			_onboarding_guide.notify_serum_or_skill()
	)
	root.add_child(_skill_btn)

	_ult_btn = Button.new()
	_ult_btn.focus_mode = Control.FOCUS_NONE
	_ult_btn.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	_ult_btn.offset_left = -132.0
	_ult_btn.offset_top = -278.0
	_ult_btn.offset_right = -24.0
	_ult_btn.offset_bottom = -170.0
	_ult_btn.add_theme_font_size_override("font_size", 16)
	_ult_btn.visible = false
	_ult_btn.pressed.connect(_on_ult_btn_pressed)
	root.add_child(_ult_btn)

	_hud_codex_btn = Button.new()
	_hud_codex_btn.focus_mode = Control.FOCUS_NONE
	_hud_codex_btn.text = "蓝图"
	_hud_codex_btn.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_hud_codex_btn.offset_left = -176.0
	_hud_codex_btn.offset_top = HUD_ROW2_TOP
	_hud_codex_btn.offset_right = -74.0
	_hud_codex_btn.offset_bottom = HUD_ROW2_BOT
	_hud_codex_btn.add_theme_font_size_override("font_size", 14)
	UiThemeHelper.apply_hud_narrow_button(_hud_codex_btn, 12.0, 6.0, Color.WHITE, UiThemeHelper.TEXT_PRIMARY)
	_hud_codex_btn.visible = false
	_hud_codex_btn.pressed.connect(_open_codex_modal)
	root.add_child(_hud_codex_btn)

	_hud_pause_btn = Button.new()
	_hud_pause_btn.focus_mode = Control.FOCUS_NONE
	_hud_pause_btn.text = "||"
	_hud_pause_btn.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_hud_pause_btn.offset_left = -64.0
	_hud_pause_btn.offset_top = HUD_ROW2_TOP
	_hud_pause_btn.offset_right = -16.0
	_hud_pause_btn.offset_bottom = HUD_ROW2_BOT
	_hud_pause_btn.add_theme_font_size_override("font_size", 16)
	UiThemeHelper.apply_hud_narrow_sq_button(_hud_pause_btn, 6.0, 6.0, Color.WHITE, UiThemeHelper.TEXT_PRIMARY)
	_hud_pause_btn.visible = false
	_hud_pause_btn.pressed.connect(_open_pause_modal)
	root.add_child(_hud_pause_btn)

	# ============ C-3 终版暗钢三段式主界面 (V35.0) ============
	_menu_overlay = Control.new()
	_menu_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(_menu_overlay)

	var menu_bg: ColorRect = ColorRect.new()
	menu_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu_bg.color = Color(0.07, 0.06, 0.04, 1.0)
	_menu_overlay.add_child(menu_bg)

	# V37.1: 唯一一张全屏无缝主视觉背景（偏左构图，确保血月与士兵避开右侧装备卡）
	var menu_full_bg: TextureRect = TextureRect.new()
	menu_full_bg.name = "MenuFullBg"
	menu_full_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu_full_bg.offset_left = -76.0
	menu_full_bg.offset_right = 24.0
	menu_full_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu_full_bg.texture = load("res://assets/ui/title_poster.jpg") as Texture2D
	menu_full_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	menu_full_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_menu_overlay.add_child(menu_full_bg)

	# 顶部平滑暗渐变（保证标题与顶部按钮锐利可读）
	var grad_top: Gradient = Gradient.new()
	grad_top.offsets = PackedFloat32Array([0.0, 0.18, 0.34, 1.0])
	grad_top.colors = PackedColorArray([Color(0.05, 0.04, 0.03, 0.86), Color(0.05, 0.04, 0.03, 0.46), Color(0.05, 0.04, 0.03, 0.0), Color(0.05, 0.04, 0.03, 0.0)])
	var tex_top: GradientTexture2D = GradientTexture2D.new()
	tex_top.gradient = grad_top
	tex_top.fill_from = Vector2(0.5, 0.0)
	tex_top.fill_to = Vector2(0.5, 1.0)
	var scrim_top: TextureRect = TextureRect.new()
	scrim_top.name = "MenuGradTop"
	scrim_top.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scrim_top.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	scrim_top.texture = tex_top
	_menu_overlay.add_child(scrim_top)

	# 右侧平滑暗渐变（x = 0.50 -> 1.0 柔和加深，衬托三张装备卡）
	var grad_right: Gradient = Gradient.new()
	grad_right.offsets = PackedFloat32Array([0.0, 0.48, 0.72, 1.0])
	grad_right.colors = PackedColorArray([Color(0.05, 0.04, 0.03, 0.0), Color(0.05, 0.04, 0.03, 0.0), Color(0.05, 0.04, 0.03, 0.38), Color(0.05, 0.04, 0.03, 0.58)])
	var tex_right: GradientTexture2D = GradientTexture2D.new()
	tex_right.gradient = grad_right
	tex_right.fill_from = Vector2(0.0, 0.5)
	tex_right.fill_to = Vector2(1.0, 0.5)
	var scrim_right: TextureRect = TextureRect.new()
	scrim_right.name = "MenuGradRight"
	scrim_right.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim_right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scrim_right.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	scrim_right.texture = tex_right
	_menu_overlay.add_child(scrim_right)

	# 底部平滑暗渐变（稳固底部四按钮栏可读性）
	var grad_bot: Gradient = Gradient.new()
	grad_bot.offsets = PackedFloat32Array([0.0, 0.72, 0.88, 1.0])
	grad_bot.colors = PackedColorArray([Color(0.05, 0.04, 0.03, 0.0), Color(0.05, 0.04, 0.03, 0.0), Color(0.05, 0.04, 0.03, 0.48), Color(0.05, 0.04, 0.03, 0.82)])
	var tex_bot: GradientTexture2D = GradientTexture2D.new()
	tex_bot.gradient = grad_bot
	tex_bot.fill_from = Vector2(0.5, 0.0)
	tex_bot.fill_to = Vector2(0.5, 1.0)
	var scrim_bot: TextureRect = TextureRect.new()
	scrim_bot.name = "MenuGradBottom"
	scrim_bot.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim_bot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scrim_bot.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	scrim_bot.texture = tex_bot
	_menu_overlay.add_child(scrim_bot)

	# 顶部栏：状态 + 设置/图鉴（常规按钮统一 20px）
	var cfg_panel: PanelContainer = PanelContainer.new()
	_menu_cfg_row = cfg_panel
	cfg_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	cfg_panel.offset_left = 18.0
	cfg_panel.offset_top = 22.0
	cfg_panel.offset_right = 380.0
	cfg_panel.offset_bottom = 74.0
	cfg_panel.add_theme_stylebox_override("panel", UiThemeHelper.make_rust_steel_btn_style(22.0, 8.0, Color.WHITE))
	_menu_overlay.add_child(cfg_panel)

	var rec_row: HBoxContainer = HBoxContainer.new()
	rec_row.alignment = BoxContainer.ALIGNMENT_BEGIN
	rec_row.add_theme_constant_override("separation", 12)
	cfg_panel.add_child(rec_row)

	_menu_coins_lbl = Label.new()
	_menu_coins_lbl.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_menu_coins_lbl.add_theme_font_size_override("font_size", 18)
	_menu_coins_lbl.add_theme_color_override("font_color", UiThemeHelper.TEXT_TITLE)
	_menu_coins_lbl.add_theme_constant_override("outline_size", 2)
	_menu_coins_lbl.add_theme_color_override("font_outline_color", UiThemeHelper.UI_OUTLINE_COLOR)
	_menu_coins_lbl.modulate = Color.WHITE
	_menu_coins_lbl.material = null
	rec_row.add_child(_menu_coins_lbl)

	_menu_stats_lbl = Label.new()
	_menu_stats_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_menu_stats_lbl.clip_text = true
	_menu_stats_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_menu_stats_lbl.add_theme_font_size_override("font_size", 17)
	_menu_stats_lbl.modulate = UiThemeHelper.TEXT_SECONDARY
	rec_row.add_child(_menu_stats_lbl)

	var rust_sq_n: StyleBoxTexture = UiThemeHelper.make_rust_sq_btn_style(10.0, 8.0, Color.WHITE)
	var rust_sq_h: StyleBoxTexture = UiThemeHelper.make_rust_sq_btn_style(10.0, 8.0, Color(1.16, 1.13, 1.10, 1.0))
	var rust_sq_p: StyleBoxTexture = UiThemeHelper.make_rust_sq_btn_style(10.0, 8.0, Color(0.78, 0.75, 0.72, 1.0))

	var menu_codex_btn: Button = Button.new()
	_menu_codex_btn = menu_codex_btn
	menu_codex_btn.text = ""
	menu_codex_btn.icon = null
	menu_codex_btn.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	menu_codex_btn.offset_left = -116.0
	menu_codex_btn.offset_top = 22.0
	menu_codex_btn.offset_right = -16.0
	menu_codex_btn.offset_bottom = 74.0
	UiThemeHelper.apply_rust_sq_button(menu_codex_btn, 8.0, 6.0, Color.WHITE, UiThemeHelper.TEXT_PRIMARY)
	_attach_centered_top_btn_content(menu_codex_btn, "res://assets/ui/tactical/icon_codex.png", "图鉴")
	menu_codex_btn.pressed.connect(_open_codex_modal)
	_menu_overlay.add_child(menu_codex_btn)

	var menu_settings_btn: Button = Button.new()
	_menu_privacy_btn = menu_settings_btn
	menu_settings_btn.text = ""
	menu_settings_btn.icon = null
	menu_settings_btn.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	menu_settings_btn.offset_left = -224.0
	menu_settings_btn.offset_top = 22.0
	menu_settings_btn.offset_right = -124.0
	menu_settings_btn.offset_bottom = 74.0
	UiThemeHelper.apply_rust_sq_button(menu_settings_btn, 8.0, 6.0, Color.WHITE, UiThemeHelper.TEXT_PRIMARY)
	_attach_centered_top_btn_content(menu_settings_btn, "res://assets/ui/tactical/icon_settings.png", "设置")
	menu_settings_btn.pressed.connect(_open_settings_modal)
	_menu_overlay.add_child(menu_settings_btn)

	var menu_story_btn: Button = Button.new()
	_menu_story_btn = menu_story_btn
	menu_story_btn.text = ""
	menu_story_btn.icon = null
	menu_story_btn.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	menu_story_btn.offset_left = -332.0
	menu_story_btn.offset_top = 22.0
	menu_story_btn.offset_right = -232.0
	menu_story_btn.offset_bottom = 74.0
	UiThemeHelper.apply_rust_sq_button(menu_story_btn, 8.0, 6.0, Color.WHITE, UiThemeHelper.TEXT_PRIMARY)
	_attach_centered_top_btn_content(menu_story_btn, "res://assets/ui/tactical/icon_codex.png", "剧情")
	menu_story_btn.pressed.connect(_open_story_modal)
	_menu_overlay.add_child(menu_story_btn)

	# 顶部标题 + 放大难度/战区选择器 (每侧仅保留一组干净左右箭头)
	var top_stack: VBoxContainer = VBoxContainer.new()
	_hud_title_box = top_stack
	top_stack.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top_stack.offset_top = 86.0
	top_stack.offset_left = 16.0
	top_stack.offset_right = -16.0
	top_stack.add_theme_constant_override("separation", 8)
	_menu_overlay.add_child(top_stack)

	var title_box: VBoxContainer = VBoxContainer.new()
	title_box.add_theme_constant_override("separation", 2)
	top_stack.add_child(title_box)

	var m_title: Label = Label.new()
	m_title.text = "零号隔离区"
	m_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	m_title.add_theme_font_size_override("font_size", 52)
	m_title.add_theme_constant_override("outline_size", 10)
	m_title.add_theme_color_override("font_color", UiThemeHelper.TEXT_TITLE)
	m_title.add_theme_color_override("font_outline_color", UiThemeHelper.UI_OUTLINE_COLOR)
	m_title.modulate = Color.WHITE
	m_title.material = _make_metallic_text_material(true)
	title_box.add_child(m_title)

	var m_sub: Label = Label.new()
	m_sub.text = "BLOOD OVERDRIVE · 血源过载"
	m_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	m_sub.add_theme_font_size_override("font_size", 16)
	m_sub.add_theme_constant_override("outline_size", 5)
	m_sub.add_theme_color_override("font_outline_color", Color(0.04, 0.01, 0.02, 0.98))
	m_sub.modulate = UiThemeHelper.TEXT_SECONDARY
	title_box.add_child(m_sub)

	var mode_row: HBoxContainer = HBoxContainer.new()
	mode_row.name = "ModeSelectorRow"
	mode_row.alignment = BoxContainer.ALIGNMENT_CENTER
	mode_row.add_theme_constant_override("separation", 10)
	top_stack.add_child(mode_row)

	var diff_grp: HBoxContainer = HBoxContainer.new()
	diff_grp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	diff_grp.add_theme_constant_override("separation", 4)
	mode_row.add_child(diff_grp)

	var d_prev: Button = Button.new()
	d_prev.focus_mode = Control.FOCUS_NONE
	d_prev.text = "◀"
	d_prev.custom_minimum_size = Vector2(48.0, 58.0)
	d_prev.add_theme_font_size_override("font_size", 18)
	UiThemeHelper.apply_rust_sq_button(d_prev, 4.0, 4.0, Color.WHITE, UiThemeHelper.TEXT_PRIMARY)
	d_prev.pressed.connect(_cycle_difficulty.bind(-1))
	diff_grp.add_child(d_prev)

	_mode_diff_pill_btn = Button.new()
	_mode_diff_pill_btn.focus_mode = Control.FOCUS_NONE
	_mode_diff_pill_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_mode_diff_pill_btn.custom_minimum_size = Vector2(0.0, 58.0)
	_mode_diff_pill_btn.clip_text = true
	_mode_diff_pill_btn.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_mode_diff_pill_btn.add_theme_font_size_override("font_size", 20)
	_mode_diff_pill_btn.pressed.connect(_open_mode_select_modal)
	diff_grp.add_child(_mode_diff_pill_btn)

	var d_next: Button = Button.new()
	d_next.focus_mode = Control.FOCUS_NONE
	d_next.text = "▶"
	d_next.custom_minimum_size = Vector2(48.0, 58.0)
	d_next.add_theme_font_size_override("font_size", 18)
	UiThemeHelper.apply_rust_sq_button(d_next, 4.0, 4.0, Color.WHITE, UiThemeHelper.TEXT_PRIMARY)
	d_next.pressed.connect(_cycle_difficulty.bind(1))
	diff_grp.add_child(d_next)

	var biome_grp: HBoxContainer = HBoxContainer.new()
	biome_grp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	biome_grp.add_theme_constant_override("separation", 4)
	mode_row.add_child(biome_grp)

	var b_prev: Button = Button.new()
	b_prev.focus_mode = Control.FOCUS_NONE
	b_prev.text = "◀"
	b_prev.custom_minimum_size = Vector2(48.0, 58.0)
	b_prev.add_theme_font_size_override("font_size", 18)
	UiThemeHelper.apply_rust_sq_button(b_prev, 4.0, 4.0, Color.WHITE, UiThemeHelper.TEXT_PRIMARY)
	b_prev.pressed.connect(_cycle_biome.bind(-1))
	biome_grp.add_child(b_prev)

	_mode_biome_pill_btn = Button.new()
	_mode_biome_pill_btn.focus_mode = Control.FOCUS_NONE
	_mode_biome_pill_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_mode_biome_pill_btn.custom_minimum_size = Vector2(0.0, 58.0)
	_mode_biome_pill_btn.clip_text = true
	_mode_biome_pill_btn.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_mode_biome_pill_btn.add_theme_font_size_override("font_size", 20)
	_mode_biome_pill_btn.pressed.connect(_open_mode_select_modal)
	biome_grp.add_child(_mode_biome_pill_btn)

	var b_next: Button = Button.new()
	b_next.focus_mode = Control.FOCUS_NONE
	b_next.text = "▶"
	b_next.custom_minimum_size = Vector2(48.0, 58.0)
	b_next.add_theme_font_size_override("font_size", 18)
	UiThemeHelper.apply_rust_sq_button(b_next, 4.0, 4.0, Color.WHITE, UiThemeHelper.TEXT_PRIMARY)
	b_next.pressed.connect(_cycle_biome.bind(1))
	biome_grp.add_child(b_next)

	_mode_summary_lbl = Label.new()
	_mode_summary_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_mode_summary_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_mode_summary_lbl.clip_text = true
	_mode_summary_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_mode_summary_lbl.add_theme_font_size_override("font_size", 15)
	_mode_summary_lbl.modulate = UiThemeHelper.TEXT_SECONDARY
	top_stack.add_child(_mode_summary_lbl)

	# 中区左右分栏（C-3 比例：左 64% 主视觉视窗 / 右 36% 三槽竖栏）
	var mid_row: HBoxContainer = HBoxContainer.new()
	mid_row.name = "MenuMidSplitRow"
	mid_row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mid_row.offset_left = 16.0
	mid_row.offset_right = -16.0
	mid_row.offset_top = 300.0
	mid_row.offset_bottom = -138.0
	mid_row.add_theme_constant_override("separation", 10)
	_menu_overlay.add_child(mid_row)

	# V37.1: 左侧改为纯透明占位 Control，保留 64% / 36% 分栏结构且无任何边框遮挡主视觉
	var poster_spacer: Control = Control.new()
	poster_spacer.name = "MenuLeftSpacer"
	poster_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	poster_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	poster_spacer.size_flags_stretch_ratio = 0.64
	poster_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mid_row.add_child(poster_spacer)

	_talent_grid = VBoxContainer.new()
	_talent_grid.name = "MenuRightLoadoutCol"
	_talent_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_talent_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_talent_grid.size_flags_stretch_ratio = 0.36
	_talent_grid.alignment = BoxContainer.ALIGNMENT_CENTER
	_talent_grid.add_theme_constant_override("separation", 10)
	mid_row.add_child(_talent_grid)

	# 底部重型四按钮栏 (98-104px 高，常规统一 20px，出击 40px)
	var dock: VBoxContainer = VBoxContainer.new()
	dock.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_menu_dock = dock
	dock.offset_top = -124.0
	dock.offset_bottom = -22.0
	dock.offset_left = 16.0
	dock.offset_right = -16.0
	dock.add_theme_constant_override("separation", 8)
	_menu_overlay.add_child(dock)

	var action_row: HBoxContainer = HBoxContainer.new()
	action_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	action_row.add_theme_constant_override("separation", 8)
	dock.add_child(action_row)

	var shop_btn: Button = _make_uniform_dock_btn("商城", "res://assets/ui/tactical/icon_armory.png", rust_sq_n, rust_sq_h, rust_sq_p, _open_armory_shop_modal.bind("weapons"))
	action_row.add_child(shop_btn)

	_menu_milestones_btn = _make_uniform_dock_btn("成就", "res://assets/ui/tactical/icon_achievements.png", rust_sq_n, rust_sq_h, rust_sq_p, _open_milestones_modal)
	var ms_badge_pair: Dictionary = _attach_dock_corner_badge(_menu_milestones_btn, "MilestonesBadge", Color("#ff3b4e"))
	_menu_milestones_badge = ms_badge_pair["panel"] as PanelContainer
	_menu_milestones_badge_lbl = ms_badge_pair["label"] as Label
	action_row.add_child(_menu_milestones_btn)

	_menu_bounty_btn = _make_uniform_dock_btn("悬赏", "res://assets/ui/tactical/icon_bounty.png", rust_sq_n, rust_sq_h, rust_sq_p, _open_bounty_modal)
	_menu_bounty_btn.name = "MenuBountyBtn"
	var bn_badge_pair: Dictionary = _attach_dock_corner_badge(_menu_bounty_btn, "BountyBadge", Color("#ff3b4e"))
	_menu_bounty_badge = bn_badge_pair["panel"] as PanelContainer
	_menu_bounty_badge_lbl = bn_badge_pair["label"] as Label
	action_row.add_child(_menu_bounty_btn)

	var start_btn: Button = Button.new()
	start_btn.text = "出  击"
	start_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	start_btn.custom_minimum_size = Vector2(120.0, 102.0)
	start_btn.add_theme_font_size_override("font_size", 40)
	UiThemeHelper.apply_rust_red_button(start_btn, 20.0, 12.0, Color.WHITE, UiThemeHelper.TEXT_PRIMARY)
	start_btn.pressed.connect(_on_start_run_pressed)
	action_row.add_child(start_btn)

	# ============ 废土宠物商城弹窗 ============
	_pet_shop_overlay = ColorRect.new()
	_pet_shop_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_pet_shop_overlay.color = Color(0.05, 0.04, 0.03, 0.92)
	_pet_shop_overlay.visible = false
	root.add_child(_pet_shop_overlay)

	# ============ 系统设置弹窗 ============
	_settings_overlay = ColorRect.new()
	_settings_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_settings_overlay.color = Color(0.05, 0.04, 0.03, 0.88)
	_settings_overlay.visible = false
	root.add_child(_settings_overlay)

	var st_center: CenterContainer = CenterContainer.new()
	st_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_settings_overlay.add_child(st_center)

	var st_panel: PanelContainer = PanelContainer.new()
	st_panel.name = "SettingsPanel"
	st_panel.custom_minimum_size = Vector2(580.0, 0.0)
	st_panel.add_theme_stylebox_override("panel", UiThemeHelper.make_wasteland_panel_style(44.0, 38.0))
	st_center.add_child(st_panel)

	var st_vbox: VBoxContainer = VBoxContainer.new()
	st_vbox.add_theme_constant_override("separation", 12)
	st_panel.add_child(st_vbox)

	var st_hdr: HBoxContainer = HBoxContainer.new()
	st_hdr.add_theme_constant_override("separation", 12)
	st_vbox.add_child(st_hdr)
	var st_title: Label = Label.new()
	st_title.text = "系统设置"
	st_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	st_title.add_theme_font_size_override("font_size", 24)
	UiThemeHelper.apply_etched_label(st_title, false, 3)
	st_hdr.add_child(st_title)
	var st_close: Button = Button.new()
	st_close.name = "SettingsCloseBtn"
	st_close.focus_mode = Control.FOCUS_NONE
	st_close.text = "关闭"
	st_close.custom_minimum_size = Vector2(96.0, 48.0)
	st_close.add_theme_font_size_override("font_size", 18)
	UiThemeHelper.apply_slot_button(st_close, UiThemeHelper.TEXT_DANGER, UiThemeHelper.TEXT_PRIMARY, 12.0, 8.0, 2.0)
	st_close.pressed.connect(func() -> void: _settings_overlay.visible = false)
	st_hdr.add_child(st_close)

	# 顶部音频区：主音量 / BGM / 音效 三条滑条 + 实时百分比 + 静音按钮
	var st_audio_box: VBoxContainer = VBoxContainer.new()
	st_audio_box.name = "SettingsAudioBox"
	st_audio_box.add_theme_constant_override("separation", 8)
	st_vbox.add_child(st_audio_box)
	var st_refresh_cbs: Array[Callable] = []

	var add_vol_row: Callable = func(lbl_txt: String, node_name: String, get_val: Callable, set_val: Callable, get_on: Callable, toggle_on: Callable, preview_sfx: bool) -> void:
		var r: HBoxContainer = HBoxContainer.new()
		r.add_theme_constant_override("separation", 10)
		var lb: Label = Label.new()
		lb.text = lbl_txt
		lb.custom_minimum_size = Vector2(78.0, 0.0)
		lb.add_theme_font_size_override("font_size", 18)
		lb.modulate = UiThemeHelper.UI_TEXT_STEEL
		r.add_child(lb)
		var sl: HSlider = HSlider.new()
		sl.name = node_name
		sl.min_value = 0.0
		sl.max_value = 100.0
		sl.step = 1.0
		sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sl.custom_minimum_size = Vector2(180.0, 32.0)
		r.add_child(sl)
		var pct: Label = Label.new()
		pct.custom_minimum_size = Vector2(54.0, 0.0)
		pct.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		pct.add_theme_font_size_override("font_size", 17)
		pct.modulate = UiThemeHelper.UI_TEXT_STEEL_DIM
		r.add_child(pct)
		var mb: Button = Button.new()
		mb.focus_mode = Control.FOCUS_NONE
		mb.custom_minimum_size = Vector2(82.0, 40.0)
		mb.add_theme_font_size_override("font_size", 17)
		var rf: Callable = func() -> void:
			var v: float = float(get_val.call())
			var on_b: bool = bool(get_on.call())
			sl.set_value_no_signal(roundf(v * 100.0))
			pct.text = "%d%%" % int(roundf(v * 100.0))
			mb.text = "开启" if on_b else "静音"
			UiThemeHelper.apply_slot_button(mb, UiThemeHelper.TEXT_ACCENT if on_b else UiThemeHelper.TEXT_MUTED, UiThemeHelper.TEXT_PRIMARY if on_b else UiThemeHelper.TEXT_SECONDARY, 8.0, 4.0, 2.0)
		rf.call()
		sl.value_changed.connect(func(nv: float) -> void:
			set_val.call(nv / 100.0)
			AudioHub.apply_settings()
			pct.text = "%d%%" % int(roundf(nv))
		)
		if preview_sfx:
			sl.drag_ended.connect(func(_changed: bool) -> void:
				if SaveManager.sfx_enabled and SaveManager.sfx_vol > 0.01:
					AudioHub.play("xp", -6.0, 0.02, 50)
			)
		mb.pressed.connect(func() -> void:
			toggle_on.call()
			AudioHub.apply_settings()
			rf.call()
		)
		r.add_child(mb)
		st_audio_box.add_child(r)
		st_refresh_cbs.append(rf)

	add_vol_row.call("主音量", "MasterVolSlider",
		func() -> float: return SaveManager.master_vol,
		func(v: float) -> void: SaveManager.set_master_vol(v),
		func() -> bool: return SaveManager.master_vol > 0.001,
		func() -> void: SaveManager.set_master_vol(0.0 if SaveManager.master_vol > 0.001 else 1.0),
		false
	)
	add_vol_row.call("BGM", "BgmVolSlider",
		func() -> float: return SaveManager.bgm_vol,
		func(v: float) -> void: SaveManager.set_bgm_vol(v),
		func() -> bool: return SaveManager.bgm_enabled,
		func() -> void: SaveManager.toggle_bgm(),
		false
	)
	add_vol_row.call("音效", "SfxVolSlider",
		func() -> float: return SaveManager.sfx_vol,
		func(v: float) -> void: SaveManager.set_sfx_vol(v),
		func() -> bool: return SaveManager.sfx_enabled,
		func() -> void: SaveManager.toggle_sfx(),
		true
	)

	# 中部 2x3 开关网格：震屏 / 闪屏 / 震动 / 伤害数字 / 特效模式 / 帧率上限
	var st_grid: GridContainer = GridContainer.new()
	st_grid.name = "SettingsToggleGrid"
	st_grid.columns = 2
	st_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	st_grid.add_theme_constant_override("h_separation", 10)
	st_grid.add_theme_constant_override("v_separation", 10)
	st_vbox.add_child(st_grid)

	var add_grid_btn: Callable = func(node_name: String, get_label: Callable, get_hi: Callable, on_tap: Callable) -> void:
		var b: Button = Button.new()
		b.name = node_name
		b.focus_mode = Control.FOCUS_NONE
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(210.0, 52.0)
		b.add_theme_font_size_override("font_size", 18)
		var rf: Callable = func() -> void:
			b.text = str(get_label.call())
			var hi: bool = bool(get_hi.call())
			UiThemeHelper.apply_steel_button(b, 10.0, 6.0, Color.WHITE if hi else Color(0.68, 0.72, 0.78, 1.0), UiThemeHelper.UI_TEXT_STEEL if hi else UiThemeHelper.UI_TEXT_STEEL_DIM)
		rf.call()
		b.pressed.connect(func() -> void:
			on_tap.call()
			rf.call()
		)
		st_grid.add_child(b)
		st_refresh_cbs.append(rf)

	add_grid_btn.call("ShakeToggleBtn",
		func() -> String: return "震屏：开" if SaveManager.shake_enabled else "震屏：关",
		func() -> bool: return SaveManager.shake_enabled,
		func() -> void: SaveManager.toggle_shake()
	)
	add_grid_btn.call("FlashToggleBtn",
		func() -> String: return "闪屏：开" if SaveManager.flash_enabled else "闪屏：关",
		func() -> bool: return SaveManager.flash_enabled,
		func() -> void: SaveManager.toggle_flash()
	)
	add_grid_btn.call("HapticsToggleBtn",
		func() -> String: return "震动：开" if SaveManager.haptics_enabled else "震动：关",
		func() -> bool: return SaveManager.haptics_enabled,
		func() -> void: SaveManager.toggle_haptics()
	)
	add_grid_btn.call("DmgNumModeBtn",
		func() -> String:
			var ns: Array[String] = ["开", "精简", "关"]
			return "伤害数字：%s" % ns[clampi(SaveManager.damage_numbers_mode, 0, 2)],
		func() -> bool: return SaveManager.damage_numbers_mode != 2,
		func() -> void: SaveManager.cycle_damage_numbers_mode()
	)
	add_grid_btn.call("VfxModeBtn",
		func() -> String: return "特效：清爽" if SaveManager.vfx_mode == 1 else "特效：标准",
		func() -> bool: return true,
		func() -> void: SaveManager.toggle_vfx_mode()
	)
	add_grid_btn.call("FpsLimitBtn",
		func() -> String: return "帧率：不限" if SaveManager.target_fps == 0 else ("帧率：%d" % SaveManager.target_fps),
		func() -> bool: return true,
		func() -> void: SaveManager.cycle_target_fps()
	)

	# 底部区：摇杆 + 隐私说明 + 恢复默认 + 版本号 v35.0
	var st_bot_row: HBoxContainer = HBoxContainer.new()
	st_bot_row.add_theme_constant_override("separation", 10)
	st_vbox.add_child(st_bot_row)

	var st_joy_btn: Button = Button.new()
	st_joy_btn.name = "JoystickModeBtn"
	st_joy_btn.focus_mode = Control.FOCUS_NONE
	st_joy_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	st_joy_btn.custom_minimum_size = Vector2(0.0, 50.0)
	st_joy_btn.add_theme_font_size_override("font_size", 18)
	var rf_joy: Callable = func() -> void:
		st_joy_btn.text = "摇杆：固定" if SaveManager.fixed_joystick else "摇杆：动态"
		UiThemeHelper.apply_steel_button(st_joy_btn, 10.0, 6.0, Color.WHITE, UiThemeHelper.UI_TEXT_STEEL)
	rf_joy.call()
	st_joy_btn.pressed.connect(func() -> void:
		SaveManager.toggle_joystick_mode()
		if _virtual_joystick != null:
			_virtual_joystick.joystick_mode = VirtualJoystick.JOYSTICK_FIXED if SaveManager.fixed_joystick else VirtualJoystick.JOYSTICK_DYNAMIC
		rf_joy.call()
	)
	st_bot_row.add_child(st_joy_btn)
	st_refresh_cbs.append(rf_joy)

	var st_priv: Button = Button.new()
	st_priv.name = "SettingsPrivacyBtn"
	st_priv.focus_mode = Control.FOCUS_NONE
	st_priv.text = "隐私说明"
	st_priv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	st_priv.custom_minimum_size = Vector2(0.0, 50.0)
	st_priv.add_theme_font_size_override("font_size", 18)
	UiThemeHelper.apply_steel_button(st_priv, 10.0, 6.0, Color.WHITE, UiThemeHelper.UI_TEXT_STEEL)
	st_priv.pressed.connect(func() -> void:
		_settings_overlay.visible = false
		_open_privacy_modal()
	)
	st_bot_row.add_child(st_priv)

	var st_reset: Button = Button.new()
	st_reset.name = "SettingsResetBtn"
	st_reset.focus_mode = Control.FOCUS_NONE
	st_reset.text = "恢复默认设置"
	st_reset.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	st_reset.custom_minimum_size = Vector2(0.0, 50.0)
	st_reset.add_theme_font_size_override("font_size", 17)
	UiThemeHelper.apply_steel_button(st_reset, 10.0, 6.0, Color(1.06, 0.94, 0.90, 1.0), UiThemeHelper.UI_TEXT_STEEL)
	st_reset.pressed.connect(func() -> void:
		SaveManager.reset_settings_to_default()
		AudioHub.apply_settings()
		if _virtual_joystick != null:
			_virtual_joystick.joystick_mode = VirtualJoystick.JOYSTICK_DYNAMIC
		for cb: Callable in st_refresh_cbs:
			cb.call()
		_show_banner("已恢复默认设置（不影响游戏进度）")
	)
	st_bot_row.add_child(st_reset)

	var st_dev_btn: Button = Button.new()
	st_dev_btn.name = "SettingsDevModeBtn"
	st_dev_btn.focus_mode = Control.FOCUS_NONE
	st_dev_btn.text = "开发者模式 [DEV]"
	st_dev_btn.custom_minimum_size = Vector2(220.0, 44.0)
	st_dev_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	st_dev_btn.add_theme_font_size_override("font_size", 16)
	UiThemeHelper.apply_slot_button(st_dev_btn, UiThemeHelper.TEXT_ACCENT, UiThemeHelper.TEXT_PRIMARY, 16.0, 8.0)
	st_dev_btn.visible = OS.is_debug_build() or OS.get_environment("DZ_DEV_MODE") == "1" or SaveManager.dev_mode_enabled
	st_dev_btn.pressed.connect(func() -> void:
		if _settings_overlay != null:
			_settings_overlay.visible = false
		SaveManager.dev_mode_enabled = true
		_refresh_dev_badge()
		_open_dev_modal()
	)
	_dev_entry_btn = st_dev_btn
	st_vbox.add_child(st_dev_btn)

	var st_ver: Label = Label.new()
	st_ver.name = "SettingsVersionLabel"
	st_ver.text = "Deadzone Protocol · v51.1"
	st_ver.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	st_ver.mouse_filter = Control.MOUSE_FILTER_STOP
	st_ver.add_theme_font_size_override("font_size", 14)
	st_ver.modulate = UiThemeHelper.UI_TEXT_STEEL_DIM
	st_ver.gui_input.connect(func(ev: InputEvent) -> void:
		var pressed_ok: bool = false
		if ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			pressed_ok = true
		elif ev is InputEventScreenTouch and (ev as InputEventScreenTouch).pressed:
			pressed_ok = true
		if not pressed_ok:
			return
		var now_ms: int = Time.get_ticks_msec()
		if now_ms - _dev_ver_tap_last_ms > 2500:
			_dev_ver_tap_count = 0
		_dev_ver_tap_last_ms = now_ms
		_dev_ver_tap_count += 1
		if _dev_ver_tap_count >= 5:
			_dev_ver_tap_count = 0
			SaveManager.dev_mode_enabled = true
			_refresh_dev_badge()
			if _dev_entry_btn != null:
				_dev_entry_btn.visible = true
			if _settings_overlay != null:
				_settings_overlay.visible = false
			_open_dev_modal()
	)

	# ============ 难度与战区选择弹窗 ============
	_mode_select_overlay = ColorRect.new()
	_mode_select_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_mode_select_overlay.color = Color(0.05, 0.04, 0.03, 0.88)
	_mode_select_overlay.visible = false
	root.add_child(_mode_select_overlay)

	var mode_margin: MarginContainer = MarginContainer.new()
	mode_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mode_margin.add_theme_constant_override("margin_left", 20)
	mode_margin.add_theme_constant_override("margin_right", 20)
	mode_margin.add_theme_constant_override("margin_top", 80)
	mode_margin.add_theme_constant_override("margin_bottom", 80)
	_mode_select_overlay.add_child(mode_margin)

	var mode_center: CenterContainer = CenterContainer.new()
	mode_margin.add_child(mode_center)

	var mode_panel: PanelContainer = PanelContainer.new()
	mode_panel.custom_minimum_size = Vector2(400.0, 320.0)
	mode_panel.add_theme_stylebox_override("panel", UiThemeHelper.make_wasteland_panel_style(46.0, 40.0))
	mode_center.add_child(mode_panel)

	var mode_vbox: VBoxContainer = VBoxContainer.new()
	mode_vbox.add_theme_constant_override("separation", 12)
	mode_panel.add_child(mode_vbox)

	var mode_hdr: HBoxContainer = HBoxContainer.new()
	mode_vbox.add_child(mode_hdr)
	var mode_title: Label = Label.new()
	mode_title.text = "难度与战区选择"
	mode_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mode_title.add_theme_font_size_override("font_size", 22)
	UiThemeHelper.apply_etched_label(mode_title, false, 3)
	mode_hdr.add_child(mode_title)
	var mode_close: Button = Button.new()
	mode_close.text = "确定"
	mode_close.custom_minimum_size = Vector2(88.0, 44.0)
	mode_close.add_theme_font_size_override("font_size", 14)
	UiThemeHelper.apply_slot_button(mode_close, UiThemeHelper.TEXT_POSITIVE, UiThemeHelper.TEXT_PRIMARY, 10.0, 6.0, 2.0)
	mode_close.pressed.connect(func() -> void: _mode_select_overlay.visible = false)
	mode_hdr.add_child(mode_close)

	var diff_lbl_h: Label = Label.new()
	diff_lbl_h.text = "选择作战难度"
	diff_lbl_h.add_theme_font_size_override("font_size", 14)
	diff_lbl_h.modulate = Color("#94a3b8")
	mode_vbox.add_child(diff_lbl_h)

	_diff_btn_row = HBoxContainer.new()
	_diff_btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_diff_btn_row.add_theme_constant_override("separation", 8)
	mode_vbox.add_child(_diff_btn_row)

	_diff_desc_lbl = Label.new()
	_diff_desc_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_diff_desc_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_diff_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_diff_desc_lbl.add_theme_font_size_override("font_size", 13)
	_diff_desc_lbl.modulate = Color("#cfd8e3")
	mode_vbox.add_child(_diff_desc_lbl)

	var biome_lbl_h: Label = Label.new()
	biome_lbl_h.text = "选择出击战区"
	biome_lbl_h.add_theme_font_size_override("font_size", 14)
	biome_lbl_h.modulate = Color("#94a3b8")
	mode_vbox.add_child(biome_lbl_h)

	var biome_btn_row: HBoxContainer = HBoxContainer.new()
	biome_btn_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	biome_btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	biome_btn_row.add_theme_constant_override("separation", 8)
	mode_vbox.add_child(biome_btn_row)

	_biome_btns.clear()
	for b_def: Dictionary in StageBiomeSystem.get_all_biomes():
		var bid: String = str(b_def.get("id", "wasteland"))
		var bbtn: Button = Button.new()
		bbtn.focus_mode = Control.FOCUS_NONE
		bbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bbtn.custom_minimum_size = Vector2(0.0, 44.0)
		bbtn.clip_text = true
		bbtn.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		bbtn.add_theme_font_size_override("font_size", 14)
		bbtn.text = str(b_def.get("name", bid))
		bbtn.pressed.connect(_on_select_biome.bind(bid))
		biome_btn_row.add_child(bbtn)
		_biome_btns[bid] = bbtn

	_biome_sub_lbl = Label.new()
	_biome_sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_biome_sub_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_biome_sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_biome_sub_lbl.add_theme_font_size_override("font_size", 13)
	_biome_sub_lbl.modulate = Color("#cfd8e3")
	mode_vbox.add_child(_biome_sub_lbl)

	# ============ 战术芯片三选一弹窗 ============
	_chip_modal_overlay = ColorRect.new()
	_chip_modal_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_chip_modal_overlay.color = Color(0.05, 0.04, 0.03, 0.90)
	_chip_modal_overlay.visible = false
	root.add_child(_chip_modal_overlay)

	var cm_margin: MarginContainer = MarginContainer.new()
	cm_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cm_margin.add_theme_constant_override("margin_left", 18)
	cm_margin.add_theme_constant_override("margin_right", 18)
	cm_margin.add_theme_constant_override("margin_top", 80)
	cm_margin.add_theme_constant_override("margin_bottom", 80)
	_chip_modal_overlay.add_child(cm_margin)

	var cm_center: CenterContainer = CenterContainer.new()
	cm_margin.add_child(cm_center)

	var cm_panel: PanelContainer = PanelContainer.new()
	cm_panel.name = "ChipModalPanel"
	cm_panel.custom_minimum_size = Vector2(400.0, 310.0)
	cm_panel.add_theme_stylebox_override("panel", UiThemeHelper.make_wasteland_panel_style(48.0, 44.0))
	cm_center.add_child(cm_panel)

	var cm_vbox: VBoxContainer = VBoxContainer.new()
	cm_vbox.add_theme_constant_override("separation", 12)
	cm_panel.add_child(cm_vbox)

	var cm_hdr: HBoxContainer = HBoxContainer.new()
	cm_hdr.add_theme_constant_override("separation", 12)
	cm_vbox.add_child(cm_hdr)
	var cm_title: Label = Label.new()
	cm_title.text = "战术芯片三选一"
	cm_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cm_title.add_theme_font_size_override("font_size", 22)
	cm_title.add_theme_color_override("font_color", UiThemeHelper.TEXT_TITLE)
	cm_title.add_theme_constant_override("outline_size", 4)
	cm_title.add_theme_color_override("font_outline_color", UiThemeHelper.UI_OUTLINE_COLOR)
	cm_title.material = null
	cm_hdr.add_child(cm_title)
	var cm_close: Button = Button.new()
	cm_close.name = "ChipModalCloseBtn"
	cm_close.focus_mode = Control.FOCUS_NONE
	cm_close.text = "关闭"
	cm_close.custom_minimum_size = Vector2(96.0, 44.0)
	cm_close.add_theme_font_size_override("font_size", 15)
	UiThemeHelper.apply_rust_steel_button(cm_close, 14.0, 8.0, Color.WHITE, UiThemeHelper.TEXT_PRIMARY)
	cm_close.pressed.connect(func() -> void: _chip_modal_overlay.visible = false)
	cm_hdr.add_child(cm_close)

	_chip_modal_box = VBoxContainer.new()
	_chip_modal_box.add_theme_constant_override("separation", 10)
	cm_vbox.add_child(_chip_modal_box)

	_bounty_modal = BountyModalUI.new()
	root.add_child(_bounty_modal)
	_bounty_modal.setup(self)
	_bounty_modal.closed.connect(_refresh_talent_menu)
	_bounty_modal.data_changed.connect(_refresh_talent_menu)

	var ps_margin: MarginContainer = MarginContainer.new()
	ps_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ps_margin.add_theme_constant_override("margin_left", 18)
	ps_margin.add_theme_constant_override("margin_right", 18)
	ps_margin.add_theme_constant_override("margin_top", 26)
	ps_margin.add_theme_constant_override("margin_bottom", 26)
	_pet_shop_overlay.add_child(ps_margin)

	var ps_panel: PanelContainer = PanelContainer.new()
	UiThemeHelper.apply_steel_panel(ps_panel, 38.0, 34.0)
	ps_margin.add_child(ps_panel)

	var ps_root: VBoxContainer = VBoxContainer.new()
	ps_root.add_theme_constant_override("separation", 10)
	ps_panel.add_child(ps_root)

	var ps_hdr: HBoxContainer = HBoxContainer.new()
	ps_hdr.add_theme_constant_override("separation", 10)
	ps_root.add_child(ps_hdr)

	var ps_title: Label = Label.new()
	ps_title.text = "军械与伙伴商城"
	ps_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ps_title.add_theme_font_size_override("font_size", 24)
	ps_title.modulate = Color("#ffd43b")
	ps_hdr.add_child(ps_title)

	_pet_shop_coins_lbl = Label.new()
	_pet_shop_coins_lbl.add_theme_font_size_override("font_size", 18)
	_pet_shop_coins_lbl.modulate = Color("#ffd43b")
	ps_hdr.add_child(_pet_shop_coins_lbl)

	var ps_close: Button = Button.new()
	ps_close.text = "关闭"
	ps_close.custom_minimum_size = Vector2(92.0, 38.0)
	ps_close.add_theme_font_size_override("font_size", 15)
	ps_close.custom_minimum_size = Vector2(92.0, 44.0)
	UiThemeHelper.apply_slot_button(ps_close, UiThemeHelper.TEXT_DANGER, UiThemeHelper.TEXT_PRIMARY, 10.0, 6.0, 2.0)
	ps_close.pressed.connect(func() -> void:
		_pet_shop_overlay.visible = false
		_refresh_talent_menu()
	)
	ps_hdr.add_child(ps_close)

	var ps_scroll: ScrollContainer = ScrollContainer.new()
	ps_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ps_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	ps_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	ps_root.add_child(ps_scroll)

	_pet_shop_box = VBoxContainer.new()
	_pet_shop_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pet_shop_box.add_theme_constant_override("separation", 10)
	ps_scroll.add_child(_pet_shop_box)

	# ============ 我的武器/宠物仓库弹窗 (V25.0) ============
	_warehouse_overlay = ColorRect.new()
	_warehouse_overlay.name = "WarehouseOverlay"
	_warehouse_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_warehouse_overlay.color = Color(0.05, 0.04, 0.03, 0.92)
	_warehouse_overlay.visible = false
	root.add_child(_warehouse_overlay)

	var wh_margin: MarginContainer = MarginContainer.new()
	wh_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	wh_margin.add_theme_constant_override("margin_left", 18)
	wh_margin.add_theme_constant_override("margin_right", 18)
	wh_margin.add_theme_constant_override("margin_top", 26)
	wh_margin.add_theme_constant_override("margin_bottom", 26)
	_warehouse_overlay.add_child(wh_margin)

	var wh_panel: PanelContainer = PanelContainer.new()
	UiThemeHelper.apply_steel_panel(wh_panel, 38.0, 34.0)
	wh_margin.add_child(wh_panel)

	var wh_root: VBoxContainer = VBoxContainer.new()
	wh_root.add_theme_constant_override("separation", 10)
	wh_panel.add_child(wh_root)

	var wh_hdr: HBoxContainer = HBoxContainer.new()
	wh_hdr.add_theme_constant_override("separation", 10)
	wh_root.add_child(wh_hdr)

	_warehouse_title_lbl = Label.new()
	_warehouse_title_lbl.name = "WarehouseTitle"
	_warehouse_title_lbl.text = "我的武器仓库"
	_warehouse_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_warehouse_title_lbl.add_theme_font_size_override("font_size", 22)
	UiThemeHelper.apply_etched_label(_warehouse_title_lbl, false, 3)
	wh_hdr.add_child(_warehouse_title_lbl)

	_warehouse_coins_lbl = Label.new()
	_warehouse_coins_lbl.add_theme_font_size_override("font_size", 16)
	_warehouse_coins_lbl.modulate = UiThemeHelper.UI_TEXT_STEEL
	wh_hdr.add_child(_warehouse_coins_lbl)

	var wh_close: Button = Button.new()
	wh_close.text = "关闭"
	wh_close.focus_mode = Control.FOCUS_NONE
	wh_close.custom_minimum_size = Vector2(92.0, 44.0)
	wh_close.add_theme_font_size_override("font_size", 14)
	UiThemeHelper.apply_slot_button(wh_close, UiThemeHelper.TEXT_DANGER, UiThemeHelper.TEXT_PRIMARY, 10.0, 6.0, 2.0)
	wh_close.pressed.connect(func() -> void:
		_warehouse_overlay.visible = false
		_refresh_talent_menu()
	)
	wh_hdr.add_child(wh_close)

	var wh_scroll: ScrollContainer = ScrollContainer.new()
	wh_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wh_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	wh_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	wh_root.add_child(wh_scroll)

	_warehouse_box = VBoxContainer.new()
	_warehouse_box.name = "WarehouseBox"
	_warehouse_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_warehouse_box.add_theme_constant_override("separation", 10)
	wh_scroll.add_child(_warehouse_box)

	# ============ 成就与图鉴里程碑弹窗 ============
	_milestones_overlay = ColorRect.new()
	_milestones_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_milestones_overlay.color = Color(0.05, 0.04, 0.03, 0.92)
	_milestones_overlay.visible = false
	root.add_child(_milestones_overlay)

	var ms_margin: MarginContainer = MarginContainer.new()
	ms_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ms_margin.add_theme_constant_override("margin_left", 18)
	ms_margin.add_theme_constant_override("margin_right", 18)
	ms_margin.add_theme_constant_override("margin_top", 26)
	ms_margin.add_theme_constant_override("margin_bottom", 26)
	_milestones_overlay.add_child(ms_margin)

	var ms_panel: PanelContainer = PanelContainer.new()
	UiThemeHelper.apply_steel_panel(ms_panel, 46.0, 42.0)
	ms_margin.add_child(ms_panel)

	var ms_root: VBoxContainer = VBoxContainer.new()
	ms_root.add_theme_constant_override("separation", 10)
	ms_panel.add_child(ms_root)

	var ms_hdr: HBoxContainer = HBoxContainer.new()
	ms_hdr.add_theme_constant_override("separation", 10)
	ms_root.add_child(ms_hdr)

	var ms_title: Label = Label.new()
	ms_title.text = "成就与图鉴里程碑"
	ms_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ms_title.add_theme_font_size_override("font_size", 24)
	ms_title.modulate = Color("#ffd43b")
	ms_hdr.add_child(ms_title)

	_milestones_coins_lbl = Label.new()
	_milestones_coins_lbl.add_theme_font_size_override("font_size", 18)
	_milestones_coins_lbl.modulate = Color("#ffd43b")
	ms_hdr.add_child(_milestones_coins_lbl)

	var ms_close: Button = Button.new()
	ms_close.text = "关闭"
	ms_close.custom_minimum_size = Vector2(112.0, 48.0)
	ms_close.add_theme_font_size_override("font_size", 17)
	UiThemeHelper.apply_red_button(ms_close, 12.0, 8.0, Color.WHITE, UiThemeHelper.UI_TEXT_STEEL)
	ms_close.pressed.connect(func() -> void:
		_milestones_overlay.visible = false
		_refresh_talent_menu()
	)
	ms_hdr.add_child(ms_close)

	var ms_scroll: ScrollContainer = ScrollContainer.new()
	ms_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ms_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	ms_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	ms_root.add_child(ms_scroll)

	_milestones_box = VBoxContainer.new()
	_milestones_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_milestones_box.add_theme_constant_override("separation", 10)
	ms_scroll.add_child(_milestones_box)

	# ============ 强化卡 / 转职抉择弹窗 ============
	_upgrade_overlay = ColorRect.new()
	_upgrade_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_upgrade_overlay.color = Color(0.06, 0.05, 0.04, 0.86)
	_upgrade_overlay.visible = false
	root.add_child(_upgrade_overlay)

	var up_center: CenterContainer = CenterContainer.new()
	up_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_upgrade_overlay.add_child(up_center)

	var up_frame: PanelContainer = PanelContainer.new()
	up_frame.custom_minimum_size = Vector2(660.0, 0.0)
	up_frame.add_theme_stylebox_override("panel", UiThemeHelper.make_wasteland_panel_style(34.0, 30.0))
	up_center.add_child(up_frame)

	_upgrade_box = VBoxContainer.new()
	_upgrade_box.custom_minimum_size = Vector2(592.0, 0.0)
	_upgrade_box.add_theme_constant_override("separation", 12)
	up_frame.add_child(_upgrade_box)

	# ============ 结算界面 ============
	_result_overlay = ColorRect.new()
	_result_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_result_overlay.color = Color(0.05, 0.02, 0.04, 0.88)
	_result_overlay.visible = false
	root.add_child(_result_overlay)

	var r_center: CenterContainer = CenterContainer.new()
	r_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	r_center.offset_left = 18.0
	r_center.offset_right = -18.0
	_result_overlay.add_child(r_center)

	var r_panel: PanelContainer = PanelContainer.new()
	_result_panel = r_panel
	r_panel.custom_minimum_size = Vector2(620.0, 0.0)
	UiThemeHelper.apply_steel_panel(r_panel, 38.0, 34.0)
	r_center.add_child(r_panel)

	var r_box: VBoxContainer = VBoxContainer.new()
	r_box.add_theme_constant_override("separation", 12)
	r_panel.add_child(r_box)

	_result_title = Label.new()
	_result_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_result_title.add_theme_font_size_override("font_size", 34)
	r_box.add_child(_result_title)

	_result_summary = Label.new()
	_result_summary.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_result_summary.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_result_summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_result_summary.add_theme_font_size_override("font_size", 16)
	r_box.add_child(_result_summary)

	_result_dps_panel = ResultDpsPanel.new()
	_result_dps_panel.visible = false
	r_box.add_child(_result_dps_panel)

	var back_btn: Button = Button.new()
	back_btn.text = "返回营地"
	back_btn.custom_minimum_size = Vector2(0.0, 56.0)
	back_btn.add_theme_font_size_override("font_size", 24)
	UiThemeHelper.apply_steel_button(back_btn, 20.0, 10.0)
	back_btn.pressed.connect(_on_retry_pressed)
	r_box.add_child(back_btn)


	# ============ 局内暂停菜单 ============
	_pause_overlay = ColorRect.new()
	_pause_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_pause_overlay.color = Color(0.05, 0.04, 0.03, 0.84)
	_pause_overlay.visible = false
	_pause_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	root.add_child(_pause_overlay)

	var p_center: CenterContainer = CenterContainer.new()
	p_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_pause_overlay.add_child(p_center)

	_pause_panel = PanelContainer.new()
	_pause_panel.name = "PausePanel"
	_pause_panel.custom_minimum_size = Vector2(520.0, 0.0)
	UiThemeHelper.apply_steel_panel(_pause_panel, 44.0, 44.0)
	p_center.add_child(_pause_panel)

	var p_wrap: VBoxContainer = VBoxContainer.new()
	p_wrap.add_theme_constant_override("separation", 16)
	_pause_panel.add_child(p_wrap)

	_pause_main_box = VBoxContainer.new()
	_pause_main_box.add_theme_constant_override("separation", 16)
	p_wrap.add_child(_pause_main_box)

	var p_title: Label = Label.new()
	p_title.text = "战术暂停"
	p_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p_title.add_theme_font_size_override("font_size", 30)
	UiThemeHelper.apply_etched_label(p_title, false, 4)
	_pause_main_box.add_child(p_title)

	_pause_stats_lbl = Label.new()
	_pause_stats_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_pause_stats_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pause_stats_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_pause_stats_lbl.add_theme_font_size_override("font_size", 15)
	_pause_stats_lbl.modulate = UiThemeHelper.UI_TEXT_STEEL_DIM
	_pause_main_box.add_child(_pause_stats_lbl)

	var p_cfg: HBoxContainer = _make_settings_toggle_row()
	p_cfg.alignment = BoxContainer.ALIGNMENT_CENTER
	_pause_main_box.add_child(p_cfg)

	var p_resume: Button = Button.new()
	p_resume.name = "PauseResumeBtn"
	p_resume.text = "继续战斗"
	p_resume.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	p_resume.custom_minimum_size = Vector2(360.0, 58.0)
	p_resume.add_theme_font_size_override("font_size", 20)
	UiThemeHelper.apply_steel_button(p_resume, 20.0, 12.0, Color(0.96, 1.04, 0.98, 1.0))
	p_resume.pressed.connect(_close_pause_modal)
	_pause_main_box.add_child(p_resume)

	var p_codex: Button = Button.new()
	p_codex.name = "PauseCodexBtn"
	p_codex.text = "查看构筑蓝图"
	p_codex.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	p_codex.custom_minimum_size = Vector2(360.0, 56.0)
	p_codex.add_theme_font_size_override("font_size", 18)
	UiThemeHelper.apply_steel_button(p_codex, 20.0, 10.0)
	p_codex.pressed.connect(func() -> void:
		_codex_from_pause = true
		_pause_overlay.visible = false
		_open_codex_modal()
	)
	_pause_main_box.add_child(p_codex)

	_pause_dev_btn = Button.new()
	_pause_dev_btn.name = "PauseDevBtn"
	_pause_dev_btn.text = "开发者模式"
	_pause_dev_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_pause_dev_btn.custom_minimum_size = Vector2(360.0, 52.0)
	_pause_dev_btn.add_theme_font_size_override("font_size", 18)
	UiThemeHelper.apply_steel_button(_pause_dev_btn, 20.0, 10.0, Color(1.16, 1.08, 0.86, 1.0), UiThemeHelper.TEXT_TITLE)
	_pause_dev_btn.visible = false
	_pause_dev_btn.pressed.connect(func() -> void:
		_dev_from_pause = true
		_dev_prev_paused = true
		if _pause_overlay != null:
			_pause_overlay.visible = false
		_open_dev_modal()
	)
	_pause_main_box.add_child(_pause_dev_btn)

	var p_quit: Button = Button.new()
	p_quit.name = "PauseQuitBtn"
	p_quit.text = "结束本局游戏"
	p_quit.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	p_quit.custom_minimum_size = Vector2(360.0, 56.0)
	p_quit.add_theme_font_size_override("font_size", 18)
	UiThemeHelper.apply_red_button(p_quit, 20.0, 10.0)
	p_quit.pressed.connect(func() -> void:
		_pause_main_box.visible = false
		_pause_confirm_box.visible = true
	)
	_pause_main_box.add_child(p_quit)

	_pause_confirm_box = VBoxContainer.new()
	_pause_confirm_box.visible = false
	_pause_confirm_box.add_theme_constant_override("separation", 16)
	p_wrap.add_child(_pause_confirm_box)

	var pc_title: Label = Label.new()
	pc_title.text = "确认结束本局？"
	pc_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pc_title.add_theme_font_size_override("font_size", 26)
	UiThemeHelper.apply_etched_label(pc_title, false, 3)
	_pause_confirm_box.add_child(pc_title)

	var pc_desc: Label = Label.new()
	pc_desc.text = "将立即终止当前隔离区行动并返回主界面。
本局已累计的击杀与存活进度将按比例结算废土币。"
	pc_desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pc_desc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pc_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pc_desc.add_theme_font_size_override("font_size", 16)
	pc_desc.modulate = Color("#e2e8f0")
	_pause_confirm_box.add_child(pc_desc)

	var pc_yes: Button = Button.new()
	pc_yes.text = "确认撤离并返回主界面"
	pc_yes.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	pc_yes.custom_minimum_size = Vector2(360.0, 56.0)
	pc_yes.add_theme_font_size_override("font_size", 19)
	UiThemeHelper.apply_red_button(pc_yes, 20.0, 10.0)
	pc_yes.pressed.connect(func() -> void:
		_pause_overlay.visible = false
		_play_exit_to_menu_animation(true)
	)
	_pause_confirm_box.add_child(pc_yes)

	var pc_no: Button = Button.new()
	pc_no.text = "取消，返回暂停菜单"
	pc_no.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	pc_no.custom_minimum_size = Vector2(360.0, 54.0)
	pc_no.add_theme_font_size_override("font_size", 17)
	UiThemeHelper.apply_steel_button(pc_no, 18.0, 10.0)
	pc_no.pressed.connect(func() -> void:
		_pause_confirm_box.visible = false
		_pause_main_box.visible = true
	)
	_pause_confirm_box.add_child(pc_no)

	# ============ 战术撤离/结束过渡动画层 ============
	_exit_anim_overlay = ColorRect.new()
	_exit_anim_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_exit_anim_overlay.color = Color(0.05, 0.04, 0.03, 0.0)
	_exit_anim_overlay.visible = false
	_exit_anim_overlay.z_index = 200
	_exit_anim_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	root.add_child(_exit_anim_overlay)

	_codex_overlay = ColorRect.new()
	_codex_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_codex_overlay.color = Color(0.05, 0.04, 0.03, 0.88)
	_codex_overlay.visible = false
	_codex_overlay.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	root.add_child(_codex_overlay)

	var codex_panel: PanelContainer = PanelContainer.new()
	codex_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	codex_panel.offset_left = 20.0
	codex_panel.offset_right = -20.0
	codex_panel.offset_top = 48.0
	codex_panel.offset_bottom = -48.0
	UiThemeHelper.apply_steel_panel(codex_panel, 46.0, 42.0)
	_codex_overlay.add_child(codex_panel)

	var codex_scroll: ScrollContainer = ScrollContainer.new()
	codex_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	codex_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	codex_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	codex_panel.add_child(codex_scroll)

	_codex_box = VBoxContainer.new()
	_codex_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_codex_box.add_theme_constant_override("separation", 8)
	codex_scroll.add_child(_codex_box)
	_hud_banner.z_index = 100
	root.move_child(_hud_banner, -1)
	get_viewport().size_changed.connect(_apply_safe_area)
	call_deferred("_apply_safe_area")

func _open_main_menu() -> void:
	_reset_boss_intro_fx()
	_dismiss_chapter_briefing(false)
	_hide_radio_toast()
	AudioHub.set_bgm_ducked(true)
	if _callin_btn != null:
		_callin_btn.visible = false
	if _airdrop_edge_btn != null:
		_airdrop_edge_btn.visible = false
	if _serum_edge_btn != null:
		_serum_edge_btn.visible = false
	if biome_hazards != null:
		biome_hazards.stop_hazards()
	if tactical_events != null:
		tactical_events.stop_events()
	if _killstreak_badge != null:
		_killstreak_badge.reset_badge()
	if _boss_hud != null:
		_boss_hud.hide_boss()
		_relayout_row4_notices()
	if player != null:
		player.reset_transient_buffs()
	_run_started = false
	_set_paused(true)
	if _bounty_modal != null:
		_bounty_modal.close_modal()
	if _pause_overlay != null:
		_pause_overlay.visible = false
	if _upgrade_overlay != null:
		_upgrade_overlay.visible = false
	if _result_overlay != null:
		_result_overlay.visible = false
	if _settings_overlay != null:
		_settings_overlay.visible = false
	if _codex_overlay != null:
		_codex_overlay.visible = false
	if _story_overlay != null:
		_story_overlay.visible = false
	if _dev_overlay != null:
		_dev_overlay.visible = false
	if _infected_modal != null:
		_infected_modal.visible = false
	if _callin_overlay != null:
		_callin_overlay.visible = false
	_menu_overlay.visible = true
	_badges.visible = false
	if _hud_codex_btn != null:
		_hud_codex_btn.visible = false
	if _hud_pause_btn != null:
		_hud_pause_btn.visible = false
	randomize()
	_chip_choices.clear()
	_chip_free_rerolls = SaveManager.FREE_CHIP_REROLLS
	_chip_paid_rerolls = 0
	_chip_total_rolls = 0
	SaveManager.equipped_chip = ""
	_biome_hint_override = ""
	_active_biome_id = SaveManager.selected_biome
	_ensure_chip_choices()
	_refresh_talent_menu()

func _refresh_talent_menu() -> void:
	var did: String = SaveManager.selected_difficulty
	var d_def: Dictionary = ZombieSpawner.get_diff_def(did)
	var d_col: Color = d_def.get("color", Color("#ffd43b")) as Color
	var hs: int = SaveManager.get_best_score(did)
	if _menu_coins_lbl != null:
		_menu_coins_lbl.text = "废土币 %d" % SaveManager.scrap_coins
	if _menu_stats_lbl != null:
		var inf_s: String = "· "if SaveManager.infected_unlocked else ""
		_menu_stats_lbl.text = "击杀 %d%s" % [SaveManager.best_kills, inf_s]
	if _mode_diff_pill_btn != null:
		_mode_diff_pill_btn.text = "难度: %s" % str(d_def["name"])
		UiThemeHelper.apply_rust_steel_button(_mode_diff_pill_btn, 14.0, 8.0, Color.WHITE, UiThemeHelper.TEXT_PRIMARY)
	if _mode_biome_pill_btn != null:
		var bid: String = StageBiomeSystem.normalize_id(SaveManager.selected_biome)
		if not StageBiomeSystem.is_unlocked(bid, SaveManager):
			bid = "highway"
		var b_def: Dictionary = StageBiomeSystem.get_biome(bid)
		var ch_tag: String = str(b_def.get("chapter_tag", "第一章"))
		var clr_mark: String = ""if SaveManager.cleared_stages.has(bid) else ""
		_mode_biome_pill_btn.text = "%s·%s%s" % [ch_tag, str(b_def.get("name", bid)), clr_mark]
		UiThemeHelper.apply_rust_steel_button(_mode_biome_pill_btn, 14.0, 8.0, Color.WHITE, UiThemeHelper.TEXT_PRIMARY)
	if _mode_summary_lbl != null:
		var sum_b_def: Dictionary = StageBiomeSystem.get_biome(SaveManager.selected_biome)
		_mode_summary_lbl.text = "%s最高分: %d | 首领: %s | 结局 %d/6\n%s" % [str(d_def["name"]), hs, str(sum_b_def.get("boss_preview", "暴君 T-00")), SaveManager.unlocked_endings.size(), str(sum_b_def.get("lore_hook", ""))]
	if _menu_milestones_btn != null:
		var claimable: int = MetaMilestones.count_claimable(SaveManager, SaveManager.claimed_milestones)
		_menu_milestones_btn.text = ""
		_menu_milestones_btn.add_theme_stylebox_override("normal", UiThemeHelper.make_rust_sq_btn_style(10.0, 8.0, Color(1.12, 1.06, 0.94, 1.0) if claimable > 0 else Color.WHITE))
		if _menu_milestones_badge != null and _menu_milestones_badge_lbl != null:
			_menu_milestones_badge.visible = claimable > 0
			_menu_milestones_badge_lbl.text = str(claimable)
	if _menu_bounty_btn != null:
		var b_sum: Dictionary = SaveManager.get_bounty_summary()
		var b_claim: int = int(b_sum.get("claimable", 0))
		var b_aff: int = int(b_sum.get("active_affixes", 0))
		_menu_bounty_btn.text = ""
		if b_claim > 0:
			_menu_bounty_btn.add_theme_stylebox_override("normal", UiThemeHelper.make_rust_sq_btn_style(10.0, 8.0, Color(1.12, 1.06, 0.94, 1.0)))
			if _menu_bounty_badge != null and _menu_bounty_badge_lbl != null:
				_menu_bounty_badge.visible = true
				_menu_bounty_badge_lbl.text = str(b_claim)
		elif b_aff > 0:
			_menu_bounty_btn.add_theme_stylebox_override("normal", UiThemeHelper.make_rust_sq_btn_style(10.0, 8.0, Color(1.10, 1.04, 0.92, 1.0)))
			if _menu_bounty_badge != null and _menu_bounty_badge_lbl != null:
				_menu_bounty_badge.visible = true
				_menu_bounty_badge_lbl.text = "!"
		else:
			_menu_bounty_btn.add_theme_stylebox_override("normal", UiThemeHelper.make_rust_sq_btn_style(10.0, 8.0, Color.WHITE))
			if _menu_bounty_badge != null:
				_menu_bounty_badge.visible = false
	_refresh_difficulty_bar()
	_refresh_biome_selector()
	_rebuild_talent_shop()

func _ensure_chip_choices() -> void:
	if _chip_choices.is_empty():
		_chip_choices = SaveManager.roll_chip_choices(0)
		if not _chip_choices.is_empty():
			SaveManager.equipped_chip = str(_chip_choices[0]["id"])

func _on_reroll_chips_pressed() -> void:
	if _chip_free_rerolls > 0:
		_chip_free_rerolls -= 1
	else:
		var cost: int = SaveManager.get_chip_reroll_cost(_chip_paid_rerolls)
		if not SaveManager.spend_coins(cost):
			AudioHub.play("weakness", -8.0, 0.05, 100)
			return
		_chip_paid_rerolls += 1
	_chip_total_rolls += 1
	_chip_choices = SaveManager.roll_chip_choices(_chip_total_rolls)
	var has_high: bool = false
	if not _chip_choices.is_empty():
		SaveManager.equipped_chip = str(_chip_choices[0]["id"])
		for c_d: Dictionary in _chip_choices:
			var rr: String = str(c_d.get("rarity", "white"))
			if rr == "pink" or rr == "orange" or rr == "gold":
				has_high = true
	AudioHub.play("evolve" if has_high else "xp", -5.0 if has_high else -8.0, 0.04, 80)
	_refresh_talent_menu()
	if _chip_modal_overlay != null and _chip_modal_overlay.visible:
		_rebuild_chip_modal()

func _open_settings_modal() -> void:
	if _settings_overlay != null:
		if _dev_entry_btn != null:
			_dev_entry_btn.visible = OS.is_debug_build() or OS.get_environment("DZ_DEV_MODE") == "1" or SaveManager.dev_mode_enabled
		_settings_overlay.visible = true

func _open_mode_select_modal() -> void:
	if _mode_select_overlay != null:
		_refresh_difficulty_bar()
		_refresh_biome_selector()
		_mode_select_overlay.visible = true

func _open_chip_modal() -> void:
	if _chip_modal_overlay != null:
		_rebuild_chip_modal()
		_chip_modal_overlay.visible = true

func _attach_centered_top_btn_content(btn: Button, icon_path: String, label_txt: String) -> void:
	var row: HBoxContainer = HBoxContainer.new()
	row.name = "TopBtnContentRow"
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 4)
	var ico: TextureRect = TextureRect.new()
	ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ico.texture = load(icon_path) as Texture2D
	ico.custom_minimum_size = Vector2(20.0, 20.0)
	ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	row.add_child(ico)
	var lbl: Label = Label.new()
	lbl.name = "TopBtnTextLabel"
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.text = label_txt
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 17)
	lbl.add_theme_color_override("font_color", UiThemeHelper.UI_TEXT_STEEL)
	lbl.add_theme_constant_override("outline_size", 3)
	lbl.add_theme_color_override("font_outline_color", UiThemeHelper.UI_OUTLINE_COLOR)
	row.add_child(lbl)
	btn.add_child(row)

func _make_uniform_dock_btn(label_txt: String, icon_path: String, st_n: StyleBoxTexture, st_h: StyleBoxTexture, st_p: StyleBoxTexture, on_press: Callable) -> Button:
	var btn: Button = Button.new()
	btn.focus_mode = Control.FOCUS_NONE
	btn.text = ""
	btn.custom_minimum_size = Vector2(122.0, 102.0)
	btn.add_theme_stylebox_override("normal", st_n)
	btn.add_theme_stylebox_override("hover", st_h)
	btn.add_theme_stylebox_override("pressed", st_p)
	btn.pressed.connect(on_press)
	var row: HBoxContainer = HBoxContainer.new()
	row.name = "DockContentRow"
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 6)
	var ico: TextureRect = TextureRect.new()
	ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ico.texture = load(icon_path) as Texture2D
	ico.custom_minimum_size = Vector2(24.0, 24.0)
	ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	row.add_child(ico)
	var lbl: Label = Label.new()
	lbl.name = "DockTextLabel"
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.text = label_txt
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 20)
	lbl.add_theme_color_override("font_color", UiThemeHelper.UI_TEXT_STEEL)
	lbl.add_theme_constant_override("outline_size", 3)
	lbl.add_theme_color_override("font_outline_color", UiThemeHelper.UI_OUTLINE_COLOR)
	row.add_child(lbl)
	btn.add_child(row)
	return btn

func _attach_dock_corner_badge(btn: Button, badge_name: String, bg_col: Color) -> Dictionary:
	var pc: PanelContainer = PanelContainer.new()
	pc.name = badge_name
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc.visible = false
	pc.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	pc.offset_right = -6.0
	pc.offset_left = -32.0
	pc.offset_top = 6.0
	pc.offset_bottom = 28.0
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg_col
	sb.set_corner_radius_all(10)
	sb.border_color = Color(0.11, 0.09, 0.07, 0.95)
	sb.set_border_width_all(2)
	sb.content_margin_left = 5.0
	sb.content_margin_right = 5.0
	sb.content_margin_top = 0.0
	sb.content_margin_bottom = 0.0
	pc.add_theme_stylebox_override("panel", sb)
	var lbl: Label = Label.new()
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 13)
	lbl.add_theme_color_override("font_color", Color("#ffffff"))
	lbl.add_theme_color_override("font_outline_color", Color(0.08, 0.02, 0.04, 0.95))
	lbl.add_theme_constant_override("outline_size", 2)
	pc.add_child(lbl)
	btn.add_child(pc)
	return {"panel": pc, "label": lbl}

func _make_compact_loadout_slot(title_txt: String, sub_txt: String, accent: Color, icon_path: String, on_press: Callable, icon_size: Vector2 = Vector2(72.0, 72.0), use_rarity_frame: bool = false) -> Button:
	var btn: Button = Button.new()
	btn.focus_mode = Control.FOCUS_NONE
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.size_flags_vertical = Control.SIZE_EXPAND_FILL
	btn.custom_minimum_size = Vector2(0.0, 120.0)
	btn.clip_contents = true
	var sb: StyleBoxTexture = UiThemeHelper.make_wasteland_panel_style(14.0, 12.0, Color.WHITE)
	var sb_h: StyleBoxTexture = UiThemeHelper.make_wasteland_panel_style(14.0, 12.0, Color(1.14, 1.10, 1.06, 1.0))
	btn.add_theme_stylebox_override("normal", sb)
	btn.add_theme_stylebox_override("hover", sb_h)
	btn.add_theme_stylebox_override("pressed", sb)
	btn.pressed.connect(on_press)
	var cm: MarginContainer = MarginContainer.new()
	cm.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cm.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cm.add_theme_constant_override("margin_left", 14)
	cm.add_theme_constant_override("margin_right", 14)
	cm.add_theme_constant_override("margin_top", 14)
	cm.add_theme_constant_override("margin_bottom", 14)
	btn.add_child(cm)
	var cv: VBoxContainer = VBoxContainer.new()
	cv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cv.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cv.alignment = BoxContainer.ALIGNMENT_CENTER
	cv.add_theme_constant_override("separation", 6)
	cm.add_child(cv)
	if icon_path != "" and ResourceLoader.exists(icon_path):
		var ico: TextureRect = TextureRect.new()
		ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ico.texture = load(icon_path) as Texture2D
		ico.custom_minimum_size = icon_size
		ico.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		if use_rarity_frame:
			var frame_pc: PanelContainer = PanelContainer.new()
			frame_pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
			frame_pc.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			frame_pc.add_theme_stylebox_override("panel", UiThemeHelper.make_avatar_slot_style(accent))
			frame_pc.add_child(ico)
			cv.add_child(frame_pc)
		else:
			cv.add_child(ico)
	var l1: Label = Label.new()
	l1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l1.clip_text = true
	l1.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	l1.text = title_txt
	l1.add_theme_font_size_override("font_size", 17)
	l1.modulate = UiThemeHelper.UI_TEXT_STEEL
	cv.add_child(l1)
	var l2: Label = Label.new()
	l2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l2.text = sub_txt
	l2.add_theme_font_size_override("font_size", 17)
	l2.modulate = UiThemeHelper.UI_TEXT_STEEL_DIM if sub_txt.begins_with("+") else accent
	l2.material = _make_metallic_text_material(false)
	cv.add_child(l2)
	return btn

func _rebuild_talent_shop() -> void:
	if _talent_grid == null:
		return
	_ensure_chip_choices()
	for c: Node in _talent_grid.get_children():
		c.queue_free()

	# 若存在未完成的断点续玩存档，优先显示恢复入口
	var saved_snap: Dictionary = SaveManager.load_mid_run()
	if not saved_snap.is_empty():
		var res_row: HBoxContainer = HBoxContainer.new()
		res_row.add_theme_constant_override("separation", 8)
		var res_btn: Button = Button.new()
		res_btn.focus_mode = Control.FOCUS_NONE
		res_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		res_btn.custom_minimum_size = Vector2(0.0, 42.0)
		res_btn.add_theme_font_size_override("font_size", 14)
		res_btn.text = "▶ 继续上次行动 (%s)" % MidRunSerializer.format_summary(saved_snap)
		res_btn.clip_text = true
		res_btn.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		UiThemeHelper.apply_steel_button(res_btn, 12.0, 6.0, Color(0.92, 1.08, 0.98, 1.0), UiThemeHelper.UI_TEXT_STEEL)
		res_btn.pressed.connect(_resume_saved_run)
		res_row.add_child(res_btn)
		var disc_btn: Button = Button.new()
		disc_btn.focus_mode = Control.FOCUS_NONE
		disc_btn.custom_minimum_size = Vector2(64.0, 42.0)
		disc_btn.add_theme_font_size_override("font_size", 12)
		disc_btn.text = "放弃"
		UiThemeHelper.apply_slot_button(disc_btn, UiThemeHelper.TEXT_DANGER, UiThemeHelper.TEXT_DANGER, 8.0, 6.0, 2.0)
		disc_btn.pressed.connect(func() -> void:
			SaveManager.clear_mid_run()
			AudioHub.play("weakness", -9.0, 0.04, 60)
			_refresh_talent_menu()
		)
		res_row.add_child(disc_btn)
		_talent_grid.add_child(res_row)

	# C-3 右侧竖排 3 格等高出战槽（宠物槽 / 武器槽 / 芯片槽）
	var slot_row: VBoxContainer = VBoxContainer.new()
	slot_row.name = "LoadoutSlotRow"
	slot_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slot_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	slot_row.alignment = BoxContainer.ALIGNMENT_CENTER
	slot_row.add_theme_constant_override("separation", 10)

	var pet_d: Dictionary = SaveManager.get_equipped_pet_def()
	var pet_col: Color = Color("#29e3ff") if pet_d.is_empty() else PetSystem.get_rarity_color(str(pet_d["rarity"]))
	var pet_sub: String = "+ 选择宠物" if pet_d.is_empty() else str(pet_d["name"])
	var pet_tex_path: String = "res://assets/ui/tactical/icon_pet.png"
	var pet_has_real: bool = false
	if not pet_d.is_empty():
		var cand_pet: String = str(pet_d.get("sprite", ""))
		if cand_pet != "" and ResourceLoader.exists(cand_pet):
			pet_tex_path = cand_pet
			pet_has_real = true
	slot_row.add_child(_make_compact_loadout_slot("宠物", pet_sub, pet_col, pet_tex_path, func() -> void: _open_warehouse_modal("pets"), Vector2(72.0, 72.0) if pet_has_real else Vector2(54.0, 54.0), pet_has_real))

	var wpn_d: Dictionary = SaveManager.get_equipped_weapon_def()
	var wpn_col: Color = Color("#ff6eb4") if wpn_d.is_empty() else ArmoryWeaponSystem.get_rarity_color(str(wpn_d.get("rarity", "blue")))
	var wpn_sub: String = "+ 选择武器" if wpn_d.is_empty() else ("%s Lv.%d" % [str(wpn_d.get("name", "")), int(wpn_d.get("level", 1))])
	var wpn_tex_path: String = "res://assets/ui/tactical/icon_armory.png"
	var wpn_has_real: bool = false
	if not wpn_d.is_empty():
		var cand_wpn: String = str(wpn_d.get("held_texture", ""))
		if cand_wpn != "" and ResourceLoader.exists(cand_wpn):
			wpn_tex_path = cand_wpn
			wpn_has_real = true
	slot_row.add_child(_make_compact_loadout_slot("武器", wpn_sub, wpn_col, wpn_tex_path, func() -> void: _open_warehouse_modal("weapons"), Vector2(116.0, 64.0) if wpn_has_real else Vector2(54.0, 54.0), wpn_has_real))

	var eq_chip_name: String = SaveManager.get_equipped_chip_name()
	var eq_chip_col: Color = Color("#2ef292")
	for ch_i: Dictionary in _chip_choices:
		if str(ch_i.get("id", "")) == SaveManager.equipped_chip:
			eq_chip_col = PetSystem.get_rarity_color(str(ch_i.get("rarity", "white")))
			break
	var chip_sub: String = eq_chip_name if eq_chip_name != "" else "+ 三选一"
	var chip_tex_path: String = "res://assets/ui/tactical/icon_codex.png"
	var chip_has_real: bool = false
	if SaveManager.equipped_chip != "":
		var cand_chip: String = SaveManager.get_chip_icon_path(SaveManager.equipped_chip)
		if cand_chip != "" and ResourceLoader.exists(cand_chip):
			chip_tex_path = cand_chip
			chip_has_real = true
	slot_row.add_child(_make_compact_loadout_slot("芯片", chip_sub, eq_chip_col, chip_tex_path, _open_chip_modal, Vector2(58.0, 58.0) if chip_has_real else Vector2(54.0, 54.0), chip_has_real))

	_talent_grid.add_child(slot_row)

func _rebuild_chip_modal() -> void:
	if _chip_modal_box == null:
		return
	_ensure_chip_choices()
	for c: Node in _chip_modal_box.get_children():
		c.queue_free()

	var reroll_btn: Button = Button.new()
	reroll_btn.focus_mode = Control.FOCUS_NONE
	reroll_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	reroll_btn.custom_minimum_size = Vector2(0.0, 44.0)
	reroll_btn.add_theme_font_size_override("font_size", 15)
	reroll_btn.name = "ChipRerollBtn"
	if _chip_free_rerolls > 0:
		reroll_btn.text = "刷新战术芯片 (免费 %d/3)" % _chip_free_rerolls
		UiThemeHelper.apply_wasteland_slot_button(reroll_btn, UiThemeHelper.TEXT_POSITIVE, UiThemeHelper.TEXT_PRIMARY, 18.0, 10.0, 3.0)
	else:
		var rcost: int = SaveManager.get_chip_reroll_cost(_chip_paid_rerolls)
		var can_r: bool = SaveManager.scrap_coins >= rcost
		reroll_btn.text = "刷新战术芯片 (%d 废土币)" % rcost
		UiThemeHelper.apply_wasteland_slot_button(reroll_btn, UiThemeHelper.HAZARD_YELLOW if can_r else UiThemeHelper.TEXT_MUTED, UiThemeHelper.TEXT_TITLE if can_r else UiThemeHelper.TEXT_MUTED, 18.0, 10.0, 3.0)
	reroll_btn.pressed.connect(_on_reroll_chips_pressed)
	_chip_modal_box.add_child(reroll_btn)

	for ch: Dictionary in _chip_choices:
		var cid: String = str(ch["id"])
		var rar: String = str(ch["rarity"])
		var rcol: Color = UiThemeHelper.RARITY_COMMON
		if rar == "rare":
			rcol = UiThemeHelper.RARITY_RARE
		elif rar == "epic":
			rcol = UiThemeHelper.RARITY_EPIC
		elif rar == "legend" or rar == "legendary":
			rcol = UiThemeHelper.RARITY_LEGEND
		var rname: String = PetSystem.get_rarity_name(rar)
		var equipped: bool = (SaveManager.equipped_chip == cid)
		var btn: Button = Button.new()
		btn.focus_mode = Control.FOCUS_NONE
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.custom_minimum_size = Vector2(0.0, 90.0)
		UiThemeHelper.apply_wasteland_slot_button(btn, rcol, UiThemeHelper.TEXT_PRIMARY, 16.0, 10.0, 4.0)
		btn.pressed.connect(func() -> void:
			SaveManager.equipped_chip = cid
			AudioHub.play("xp", -8.0, 0.04, 60)
			_refresh_talent_menu()
			_rebuild_chip_modal()
		)
		var cm: MarginContainer = MarginContainer.new()
		cm.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		cm.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cm.add_theme_constant_override("margin_left", 18)
		cm.add_theme_constant_override("margin_right", 18)
		cm.add_theme_constant_override("margin_top", 12)
		cm.add_theme_constant_override("margin_bottom", 12)
		btn.add_child(cm)
		var row_h: HBoxContainer = HBoxContainer.new()
		row_h.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row_h.add_theme_constant_override("separation", 10)
		cm.add_child(row_h)
		# V48.0: left accent handled natively by L2 wasteland slot border
		var cv: VBoxContainer = VBoxContainer.new()
		cv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cv.alignment = BoxContainer.ALIGNMENT_CENTER
		cv.add_theme_constant_override("separation", 4)
		row_h.add_child(cv)
		var l_tit: Label = Label.new()
		l_tit.mouse_filter = Control.MOUSE_FILTER_IGNORE
		l_tit.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l_tit.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var tit_row: HBoxContainer = HBoxContainer.new()
		tit_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tit_row.alignment = BoxContainer.ALIGNMENT_CENTER
		tit_row.add_theme_constant_override("separation", 8)
		l_tit.text = "【%s】%s" % [rname, str(ch["name"])]
		l_tit.add_theme_font_size_override("font_size", 15)
		l_tit.modulate = rcol
		tit_row.add_child(l_tit)
		if equipped:
			var eq_pill: PanelContainer = PanelContainer.new()
			eq_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
			eq_pill.add_theme_stylebox_override("panel", UiThemeHelper.make_wasteland_slot_style(8.0, 2.0, UiThemeHelper.TEXT_ACCENT, Color(0.18, 0.15, 0.12, 0.90), 1.0))
			var eq_lbl: Label = Label.new()
			eq_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			eq_lbl.text = "已选定"
			eq_lbl.add_theme_font_size_override("font_size", 12)
			eq_lbl.modulate = UiThemeHelper.TEXT_ACCENT
			eq_pill.add_child(eq_lbl)
			tit_row.add_child(eq_pill)
		cv.add_child(tit_row)
		var l_desc: Label = Label.new()
		l_desc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		l_desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l_desc.text = str(ch["desc"])
		l_desc.add_theme_font_size_override("font_size", 13)
		l_desc.modulate = UiThemeHelper.TEXT_PRIMARY
		cv.add_child(l_desc)
		_chip_modal_box.add_child(btn)

func _open_warehouse_modal(tab: String = "weapons") -> void:
	if _warehouse_overlay == null:
		return
	_warehouse_tab = "pets" if tab == "pets" else "weapons"
	_rebuild_warehouse_modal()
	_warehouse_overlay.visible = true

func _rebuild_warehouse_modal() -> void:
	if _warehouse_box == null:
		return
	if _warehouse_title_lbl != null:
		_warehouse_title_lbl.text = "我的武器仓库" if _warehouse_tab == "weapons" else "我的宠物仓库"
	if _warehouse_coins_lbl != null:
		_warehouse_coins_lbl.text = "废土币 %d" % SaveManager.scrap_coins
	for c: Node in _warehouse_box.get_children():
		c.queue_free()

	# 顶部显眼「前往商城」跳转按钮
	var go_shop_btn: Button = Button.new()
	go_shop_btn.name = "WarehouseGoShopBtn"
	go_shop_btn.focus_mode = Control.FOCUS_NONE
	go_shop_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	go_shop_btn.custom_minimum_size = Vector2(0.0, 48.0)
	go_shop_btn.add_theme_font_size_override("font_size", 16)
	go_shop_btn.text = "前往商城 · 武器军械库" if _warehouse_tab == "weapons" else "前往商城 · 宠物商店"
	UiThemeHelper.apply_red_button(go_shop_btn, 18.0, 10.0, Color.WHITE, UiThemeHelper.UI_TEXT_STEEL)
	go_shop_btn.pressed.connect(func() -> void:
		_warehouse_overlay.visible = false
		_open_armory_shop_modal(_warehouse_tab)
	)
	_warehouse_box.add_child(go_shop_btn)

	if _warehouse_tab == "weapons":
		var owned_wpns: Array[Dictionary] = []
		for wd: Dictionary in ArmoryWeaponSystem.get_weapon_defs():
			if SaveManager.is_weapon_owned(str(wd["id"])):
				owned_wpns.append(wd)
		if owned_wpns.is_empty():
			var empty_card: PanelContainer = PanelContainer.new()
			empty_card.name = "WarehouseEmptyState"
			empty_card.add_theme_stylebox_override("panel", UiThemeHelper.make_inner_slot_style(20.0, 20.0, UiThemeHelper.TEXT_MUTED, UiThemeHelper.SLOT_IRON, 3.0))
			var ev: VBoxContainer = VBoxContainer.new()
			ev.alignment = BoxContainer.ALIGNMENT_CENTER
			ev.add_theme_constant_override("separation", 8)
			empty_card.add_child(ev)
			var el1: Label = Label.new()
			el1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			el1.add_theme_font_size_override("font_size", 18)
			el1.modulate = UiThemeHelper.UI_TEXT_STEEL
			el1.text = "仓库暂无已购武器"
			ev.add_child(el1)
			var el2: Label = Label.new()
			el2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			el2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			el2.add_theme_font_size_override("font_size", 13)
			el2.modulate = UiThemeHelper.UI_TEXT_STEEL_DIM
			el2.text = "点击上方「前往商城」购买武器后，可在此直接出战与强化升级"
			ev.add_child(el2)
			_warehouse_box.add_child(empty_card)
			return

		for wd: Dictionary in owned_wpns:
			var wid: String = str(wd["id"])
			var rar: String = str(wd["rarity"])
			var rcol: Color = ArmoryWeaponSystem.get_rarity_color(rar)
			var rname: String = ArmoryWeaponSystem.get_rarity_name(rar)
			var cost: int = int(wd["cost"])
			var eq: bool = (SaveManager.equipped_weapon == wid)
			var lv: int = SaveManager.get_weapon_level(wid)
			var up_cost: int = SaveManager.get_weapon_upgrade_cost(wid)
			var can_up: bool = lv < ArmoryWeaponSystem.MAX_WEAPON_LV and SaveManager.scrap_coins >= up_cost

			var card: PanelContainer = PanelContainer.new()
			card.add_theme_stylebox_override("panel", UiThemeHelper.make_inner_slot_style(20.0, 14.0, UiThemeHelper.TEXT_POSITIVE if eq else UiThemeHelper.TEXT_ACCENT, UiThemeHelper.SLOT_IRON, 3.0))
			_warehouse_box.add_child(card)

			var row: HBoxContainer = HBoxContainer.new()
			row.add_theme_constant_override("separation", 10)
			card.add_child(row)

			var icon_bg: PanelContainer = PanelContainer.new()
			icon_bg.custom_minimum_size = Vector2(72.0, 72.0)
			icon_bg.add_theme_stylebox_override("panel", UiThemeHelper.make_avatar_slot_style(rcol))
			row.add_child(icon_bg)
			var tr: TextureRect = TextureRect.new()
			tr.texture = load(str(wd["held_texture"])) as Texture2D
			tr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			tr.custom_minimum_size = Vector2(64.0, 64.0)
			icon_bg.add_child(tr)

			var info_v: VBoxContainer = VBoxContainer.new()
			info_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			info_v.add_theme_constant_override("separation", 4)
			row.add_child(info_v)

			var focus_cid: String = _get_focus_class_id()
			var w_cid: String = str(wd.get("class_id", "general"))
			var is_gen_w: bool = (w_cid == "general" or str(wd.get("category", "")) == "general")
			var is_match_w: bool = is_gen_w or focus_cid == "" or w_cid == focus_cid
			var owner_tag: String = "[通用]" if is_gen_w else ("[本职业]" if (focus_cid == "" or w_cid == focus_cid) else ("[仅限%s]" % str(wd.get("class_name", w_cid))))

			var name_l: Label = Label.new()
			name_l.text = "%s 【%s】%s [Lv.%d/%d]" % [owner_tag, rname, str(wd["name"]), lv, ArmoryWeaponSystem.MAX_WEAPON_LV]
			name_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			name_l.add_theme_font_size_override("font_size", 15)
			name_l.modulate = rcol
			info_v.add_child(name_l)

			var desc_l: Label = Label.new()
			desc_l.text = str(wd["desc"])
			desc_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			desc_l.add_theme_font_size_override("font_size", 12)
			desc_l.modulate = UiThemeHelper.UI_TEXT_STEEL_DIM
			info_v.add_child(desc_l)

			var btn_col: VBoxContainer = VBoxContainer.new()
			btn_col.add_theme_constant_override("separation", 6)
			row.add_child(btn_col)

			var act_btn: Button = Button.new()
			act_btn.focus_mode = Control.FOCUS_NONE
			act_btn.custom_minimum_size = Vector2(108.0, 44.0)
			act_btn.add_theme_font_size_override("font_size", 13)
			var locked_other: bool = (not is_match_w) and (not eq)
			act_btn.disabled = locked_other
			act_btn.text = "出战中(卸下)" if eq else ("非本职业" if locked_other else "点击出战")
			UiThemeHelper.apply_steel_button(act_btn, 8.0, 6.0, Color(0.92, 1.10, 0.98, 1.0) if eq else (Color(0.55, 0.58, 0.64, 0.78) if locked_other else Color.WHITE), UiThemeHelper.UI_TEXT_STEEL_DIM if locked_other else UiThemeHelper.UI_TEXT_STEEL)
			if locked_other:
				card.modulate = Color(0.72, 0.75, 0.80, 0.88)
			act_btn.pressed.connect(func() -> void:
				if SaveManager.buy_or_equip_weapon(wid, cost):
					AudioHub.play("levelup", -6.0, 0.04, 100)
					_rebuild_warehouse_modal()
					_refresh_talent_menu()
			)
			btn_col.add_child(act_btn)

			var up_btn: Button = Button.new()
			up_btn.focus_mode = Control.FOCUS_NONE
			up_btn.custom_minimum_size = Vector2(108.0, 42.0)
			up_btn.add_theme_font_size_override("font_size", 12)
			if lv >= ArmoryWeaponSystem.MAX_WEAPON_LV:
				up_btn.text = "已满级"
				up_btn.disabled = true
			else:
				up_btn.text = "强化 %d币" % up_cost
			UiThemeHelper.apply_steel_button(up_btn, 8.0, 6.0, Color(1.06, 1.04, 0.96, 1.0) if (lv >= ArmoryWeaponSystem.MAX_WEAPON_LV or can_up) else Color(0.62, 0.66, 0.72, 1.0), UiThemeHelper.UI_TEXT_STEEL if (lv >= ArmoryWeaponSystem.MAX_WEAPON_LV or can_up) else UiThemeHelper.UI_TEXT_STEEL_DIM)
			up_btn.pressed.connect(func() -> void:
				if SaveManager.upgrade_weapon(wid):
					AudioHub.play("evolve", -6.0, 0.05, 80)
					_rebuild_warehouse_modal()
					_refresh_talent_menu()
				else:
					AudioHub.play("weakness", -8.0, 0.05, 100)
			)
			btn_col.add_child(up_btn)
	else:
		var owned_pets: Array[Dictionary] = []
		for pd: Dictionary in PetSystem.get_pet_defs():
			if SaveManager.is_pet_owned(str(pd["id"])):
				owned_pets.append(pd)
		if owned_pets.is_empty():
			var empty_card: PanelContainer = PanelContainer.new()
			empty_card.name = "WarehouseEmptyState"
			empty_card.add_theme_stylebox_override("panel", UiThemeHelper.make_inner_slot_style(20.0, 20.0, UiThemeHelper.TEXT_MUTED, UiThemeHelper.SLOT_IRON, 3.0))
			var ev: VBoxContainer = VBoxContainer.new()
			ev.alignment = BoxContainer.ALIGNMENT_CENTER
			ev.add_theme_constant_override("separation", 8)
			empty_card.add_child(ev)
			var el1: Label = Label.new()
			el1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			el1.add_theme_font_size_override("font_size", 18)
			el1.modulate = UiThemeHelper.UI_TEXT_STEEL
			el1.text = "仓库暂无已购宠物"
			ev.add_child(el1)
			var el2: Label = Label.new()
			el2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			el2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			el2.add_theme_font_size_override("font_size", 13)
			el2.modulate = UiThemeHelper.UI_TEXT_STEEL_DIM
			el2.text = "点击上方「前往商城」购买伙伴后，可在此直接切换出战"
			ev.add_child(el2)
			_warehouse_box.add_child(empty_card)
			return

		for pd: Dictionary in owned_pets:
			var pid: String = str(pd["id"])
			var rar: String = str(pd["rarity"])
			var rcol: Color = PetSystem.get_rarity_color(rar)
			var rname: String = PetSystem.get_rarity_name(rar)
			var cost: int = int(pd["cost"])
			var eq: bool = (SaveManager.equipped_pet == pid)

			var card: PanelContainer = PanelContainer.new()
			card.add_theme_stylebox_override("panel", UiThemeHelper.make_inner_slot_style(20.0, 14.0, UiThemeHelper.TEXT_POSITIVE if eq else UiThemeHelper.TEXT_ACCENT, UiThemeHelper.SLOT_IRON, 3.0))
			_warehouse_box.add_child(card)

			var row: HBoxContainer = HBoxContainer.new()
			row.add_theme_constant_override("separation", 10)
			card.add_child(row)

			var icon_bg: PanelContainer = PanelContainer.new()
			icon_bg.custom_minimum_size = Vector2(72.0, 72.0)
			icon_bg.add_theme_stylebox_override("panel", UiThemeHelper.make_avatar_slot_style(rcol))
			row.add_child(icon_bg)
			var tr: TextureRect = TextureRect.new()
			tr.texture = load(str(pd["sprite"])) as Texture2D
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			tr.custom_minimum_size = Vector2(64.0, 64.0)
			icon_bg.add_child(tr)

			var info_v: VBoxContainer = VBoxContainer.new()
			info_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			info_v.add_theme_constant_override("separation", 4)
			row.add_child(info_v)

			var name_l: Label = Label.new()
			name_l.text = "【%s】%s · %s" % [rname, str(pd["name"]), str(pd["class_name"])]
			name_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			name_l.add_theme_font_size_override("font_size", 15)
			name_l.modulate = rcol
			info_v.add_child(name_l)

			var desc_l: Label = Label.new()
			desc_l.text = str(pd["desc"])
			desc_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			desc_l.add_theme_font_size_override("font_size", 12)
			desc_l.modulate = UiThemeHelper.UI_TEXT_STEEL_DIM
			info_v.add_child(desc_l)

			var act_btn: Button = Button.new()
			act_btn.focus_mode = Control.FOCUS_NONE
			act_btn.custom_minimum_size = Vector2(108.0, 48.0)
			act_btn.add_theme_font_size_override("font_size", 13)
			act_btn.text = "出战中(卸下)" if eq else "点击出战"
			UiThemeHelper.apply_steel_button(act_btn, 8.0, 6.0, Color(0.92, 1.10, 0.98, 1.0) if eq else Color.WHITE, UiThemeHelper.UI_TEXT_STEEL)
			act_btn.pressed.connect(func() -> void:
				if SaveManager.buy_or_equip_pet(pid, cost):
					AudioHub.play("levelup", -6.0, 0.04, 100)
					_rebuild_warehouse_modal()
					_refresh_talent_menu()
			)
			row.add_child(act_btn)

func _open_armory_shop_modal(default_tab: String = "weapons") -> void:
	if _pet_shop_overlay == null:
		return
	_shop_main_tab = default_tab
	_rebuild_pet_shop_modal()
	_pet_shop_overlay.visible = true

func _open_pet_shop_modal() -> void:
	if _pet_shop_overlay == null:
		return
	_shop_main_tab = "pets"
	_rebuild_pet_shop_modal()
	_pet_shop_overlay.visible = true

func _rebuild_pet_shop_modal() -> void:
	if _pet_shop_box == null:
		return
	if _pet_shop_coins_lbl != null:
		_pet_shop_coins_lbl.text = "%d 废土币"% SaveManager.scrap_coins
	for c: Node in _pet_shop_box.get_children():
		c.queue_free()

	var main_tab_row: HBoxContainer = HBoxContainer.new()
	main_tab_row.alignment = BoxContainer.ALIGNMENT_CENTER
	main_tab_row.add_theme_constant_override("separation", 12)
	for mtd: Dictionary in [{"id": "weapons", "label": "武器军械库 (18)"}, {"id": "pets", "label": "宠物商店 (20)"}]:
		var mtid: String = str(mtd["id"])
		var mt_sel: bool = (_shop_main_tab == mtid)
		var mtb: Button = Button.new()
		mtb.custom_minimum_size = Vector2(230.0, 46.0)
		mtb.add_theme_font_size_override("font_size", 16)
		mtb.text = str(mtd["label"])
		UiThemeHelper.apply_steel_button(mtb, 16.0, 8.0, Color(1.08, 1.12, 1.18, 1.0) if mt_sel else Color(0.76, 0.80, 0.86, 1.0), UiThemeHelper.UI_TEXT_STEEL if mt_sel else UiThemeHelper.UI_TEXT_STEEL_DIM)
		mtb.pressed.connect(func() -> void:
			_shop_main_tab = mtid
			AudioHub.play("xp", -9.0, 0.04, 40)
			_rebuild_pet_shop_modal()
		)
		main_tab_row.add_child(mtb)
	_pet_shop_box.add_child(main_tab_row)

	if _shop_main_tab == "weapons":
		_build_weapon_armory_tab()
		return

	var tab_row: HBoxContainer = HBoxContainer.new()
	tab_row.alignment = BoxContainer.ALIGNMENT_CENTER
	tab_row.add_theme_constant_override("separation", 14)
	for td: Dictionary in [{"id": "class", "label": "职业专宠 (15)"}, {"id": "general", "label": "通用强宠 (5)"}]:
		var tid_s: String = str(td["id"])
		var is_s: bool = (_pet_shop_tab == tid_s)
		var tb: Button = Button.new()
		tb.custom_minimum_size = Vector2(240.0, 40.0)
		tb.add_theme_font_size_override("font_size", 16)
		tb.text = str(td["label"])
		UiThemeHelper.apply_steel_button(tb, 14.0, 8.0, Color(1.06, 1.10, 1.16, 1.0) if is_s else Color(0.76, 0.80, 0.86, 1.0), UiThemeHelper.UI_TEXT_STEEL if is_s else UiThemeHelper.UI_TEXT_STEEL_DIM)
		tb.pressed.connect(func() -> void:
			_pet_shop_tab = tid_s
			AudioHub.play("xp", -9.0, 0.04, 40)
			_rebuild_pet_shop_modal()
		)
		tab_row.add_child(tb)
	_pet_shop_box.add_child(tab_row)

	if _pet_shop_tab == "class":
		if not (["mech", "bio", "demo", "phantom", "infected"].has(_pet_class_filter)):
			_pet_class_filter = "mech"
		var flt_row: HFlowContainer = HFlowContainer.new()
		flt_row.alignment = FlowContainer.ALIGNMENT_CENTER
		flt_row.add_theme_constant_override("h_separation", 6)
		flt_row.add_theme_constant_override("v_separation", 6)
		for fc: Dictionary in [
			{"id": "mech", "label": "机械师"},
			{"id": "bio", "label": "生化"}, {"id": "demo", "label": "爆破"},
			{"id": "phantom", "label": "幽灵"}, {"id": "infected", "label": "感染者"}
		]:
			var fid: String = str(fc["id"])
			var f_sel: bool = (_pet_class_filter == fid)
			var fb: Button = Button.new()
			fb.custom_minimum_size = Vector2(96.0, 44.0)
			fb.add_theme_font_size_override("font_size", 13)
			fb.text = str(fc["label"])
			UiThemeHelper.apply_slot_button(fb, UiThemeHelper.TEXT_ACCENT if f_sel else UiThemeHelper.TEXT_MUTED, UiThemeHelper.TEXT_PRIMARY if f_sel else UiThemeHelper.TEXT_SECONDARY, 10.0, 6.0, 2.0)
			fb.pressed.connect(func() -> void:
				_pet_class_filter = fid
				AudioHub.play("xp", -9.0, 0.04, 40)
				_rebuild_pet_shop_modal()
			)
			flt_row.add_child(fb)
		_pet_shop_box.add_child(flt_row)

	for pd: Dictionary in PetSystem.get_pet_defs():
		if str(pd["category"]) != _pet_shop_tab:
			continue
		if _pet_shop_tab == "class" and str(pd.get("class_id", "")) != _pet_class_filter:
			continue
		var pid: String = str(pd["id"])
		var rar: String = str(pd["rarity"])
		var rcol: Color = PetSystem.get_rarity_color(rar)
		var rname: String = PetSystem.get_rarity_name(rar)
		var cost: int = int(pd["cost"])
		var owned: bool = SaveManager.is_pet_owned(pid)
		var eq: bool = (SaveManager.equipped_pet == pid)
		var can_buy: bool = SaveManager.scrap_coins >= cost

		var card: PanelContainer = PanelContainer.new()
		card.add_theme_stylebox_override("panel", UiThemeHelper.make_inner_slot_style(20.0, 14.0, UiThemeHelper.TEXT_POSITIVE if eq else (UiThemeHelper.TEXT_ACCENT if owned else UiThemeHelper.TEXT_MUTED), UiThemeHelper.SLOT_IRON, 3.0))
		_pet_shop_box.add_child(card)

		var row: HBoxContainer = HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		card.add_child(row)

		var icon_bg: PanelContainer = PanelContainer.new()
		icon_bg.custom_minimum_size = Vector2(80.0, 80.0)
		icon_bg.add_theme_stylebox_override("panel", UiThemeHelper.make_avatar_slot_style(rcol))
		row.add_child(icon_bg)
		var tr: TextureRect = TextureRect.new()
		tr.texture = load(str(pd["sprite"])) as Texture2D
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.custom_minimum_size = Vector2(72.0, 72.0)
		icon_bg.add_child(tr)

		var info_v: VBoxContainer = VBoxContainer.new()
		info_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_v.add_theme_constant_override("separation", 4)
		row.add_child(info_v)

		var name_l: Label = Label.new()
		name_l.text = "【%s】%s  ·  %s" % [rname, str(pd["name"]), str(pd["class_name"])]
		name_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_l.add_theme_font_size_override("font_size", 16)
		name_l.modulate = rcol
		info_v.add_child(name_l)

		var desc_l: Label = Label.new()
		desc_l.text = str(pd["desc"])
		desc_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_l.add_theme_font_size_override("font_size", 13)
		desc_l.modulate = Color("#d8e6f5")
		info_v.add_child(desc_l)

		var act_btn: Button = Button.new()
		act_btn.custom_minimum_size = Vector2(126.0, 56.0)
		act_btn.add_theme_font_size_override("font_size", 15)
		if eq:
			act_btn.text = "出战中\n(点击卸下)"
		elif owned:
			act_btn.text = "点击出战"
		else:
			act_btn.text = "%d\n立即购买"% cost
		if eq:
			UiThemeHelper.apply_steel_button(act_btn, 10.0, 8.0, Color(0.92, 1.08, 0.98, 1.0), UiThemeHelper.UI_TEXT_STEEL)
		elif owned:
			UiThemeHelper.apply_steel_button(act_btn, 10.0, 8.0, Color.WHITE, UiThemeHelper.UI_TEXT_STEEL)
		else:
			UiThemeHelper.apply_steel_button(act_btn, 10.0, 8.0, Color(1.06, 1.04, 0.96, 1.0) if can_buy else Color(0.62, 0.66, 0.72, 1.0), UiThemeHelper.UI_TEXT_STEEL if can_buy else UiThemeHelper.UI_TEXT_STEEL_DIM)
		act_btn.pressed.connect(func() -> void:
			if SaveManager.buy_or_equip_pet(pid, cost):
				AudioHub.play("evolve" if not owned else "levelup", -6.0, 0.04, 100)
				_rebuild_pet_shop_modal()
			else:
				AudioHub.play("weakness", -8.0, 0.05, 100)
		)
		row.add_child(act_btn)

func _build_weapon_armory_tab() -> void:
	if not (["mech", "bio", "demo", "phantom", "infected", "general"].has(_weapon_class_filter)):
		_weapon_class_filter = "mech"
	var flt_row: HFlowContainer = HFlowContainer.new()
	flt_row.alignment = FlowContainer.ALIGNMENT_CENTER
	flt_row.add_theme_constant_override("h_separation", 6)
	flt_row.add_theme_constant_override("v_separation", 6)
	for fc: Dictionary in [
		{"id": "mech", "label": "机械师"},
		{"id": "bio", "label": "生化"}, {"id": "demo", "label": "爆破"},
		{"id": "phantom", "label": "幽灵"}, {"id": "infected", "label": "感染者"},
		{"id": "general", "label": "通用神兵"}
	]:
		var fid: String = str(fc["id"])
		var f_sel: bool = (_weapon_class_filter == fid)
		var fb: Button = Button.new()
		fb.custom_minimum_size = Vector2(92.0, 44.0)
		fb.add_theme_font_size_override("font_size", 13)
		fb.text = str(fc["label"])
		UiThemeHelper.apply_slot_button(fb, UiThemeHelper.TEXT_ACCENT if f_sel else UiThemeHelper.TEXT_MUTED, UiThemeHelper.TEXT_PRIMARY if f_sel else UiThemeHelper.TEXT_SECONDARY, 10.0, 6.0, 2.0)
		fb.pressed.connect(func() -> void:
			_weapon_class_filter = fid
			AudioHub.play("xp", -9.0, 0.04, 40)
			_rebuild_pet_shop_modal()
		)
		flt_row.add_child(fb)
	_pet_shop_box.add_child(flt_row)

	for wd: Dictionary in ArmoryWeaponSystem.get_weapon_defs():
		if str(wd.get("class_id", "")) != _weapon_class_filter:
			continue
		var wid: String = str(wd["id"])
		var rar: String = str(wd["rarity"])
		var rcol: Color = ArmoryWeaponSystem.get_rarity_color(rar)
		var rname: String = ArmoryWeaponSystem.get_rarity_name(rar)
		var cost: int = int(wd["cost"])
		var owned: bool = SaveManager.is_weapon_owned(wid)
		var eq: bool = (SaveManager.equipped_weapon == wid)
		var lv: int = SaveManager.get_weapon_level(wid)
		var up_cost: int = SaveManager.get_weapon_upgrade_cost(wid)
		var can_buy: bool = SaveManager.scrap_coins >= cost
		var can_up: bool = owned and lv < ArmoryWeaponSystem.MAX_WEAPON_LV and SaveManager.scrap_coins >= up_cost

		var card: PanelContainer = PanelContainer.new()
		card.add_theme_stylebox_override("panel", UiThemeHelper.make_inner_slot_style(20.0, 14.0, UiThemeHelper.TEXT_POSITIVE if eq else (UiThemeHelper.TEXT_ACCENT if owned else UiThemeHelper.TEXT_MUTED), UiThemeHelper.SLOT_IRON, 3.0))
		_pet_shop_box.add_child(card)

		var row: HBoxContainer = HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		card.add_child(row)

		var icon_bg: PanelContainer = PanelContainer.new()
		icon_bg.custom_minimum_size = Vector2(80.0, 80.0)
		icon_bg.add_theme_stylebox_override("panel", UiThemeHelper.make_avatar_slot_style(rcol))
		row.add_child(icon_bg)
		var tr: TextureRect = TextureRect.new()
		tr.texture = load(str(wd["held_texture"])) as Texture2D
		tr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.custom_minimum_size = Vector2(72.0, 72.0)
		icon_bg.add_child(tr)

		var info_v: VBoxContainer = VBoxContainer.new()
		info_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_v.add_theme_constant_override("separation", 4)
		row.add_child(info_v)

		var name_l: Label = Label.new()
		var lv_tag: String = " [Lv.%d/%d]" % [lv, ArmoryWeaponSystem.MAX_WEAPON_LV] if owned else ""
		name_l.text = "【%s】%s%s · %s" % [rname, str(wd["name"]), lv_tag, str(wd["class_name"])]
		name_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_l.add_theme_font_size_override("font_size", 16)
		name_l.modulate = rcol
		info_v.add_child(name_l)

		var desc_l: Label = Label.new()
		var has_skin: bool = str(wd.get("integrated_skin_id", "")) != ""
		var ui_cid: String = _get_focus_class_id()
		var match_tag: String = ""
		if not ArmoryWeaponSystem.is_class_match(wd, ui_cid):
			match_tag = " · 【仅限%s职业激活专属强化】" % str(wd["class_name"])
		desc_l.text = str(wd["desc"]) + (" · 【专属一体式造型】" if has_skin else " · 【专属稀有度光环】") + match_tag
		desc_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_l.add_theme_font_size_override("font_size", 13)
		desc_l.modulate = Color("#d8e6f5")
		info_v.add_child(desc_l)

		var btn_col: VBoxContainer = VBoxContainer.new()
		btn_col.add_theme_constant_override("separation", 6)
		row.add_child(btn_col)

		var act_btn: Button = Button.new()
		act_btn.custom_minimum_size = Vector2(126.0, 46.0 if owned else 56.0)
		act_btn.add_theme_font_size_override("font_size", 14)
		if eq:
			act_btn.text = "出战中 (卸下)"
		elif owned:
			act_btn.text = "点击出战"
		else:
			act_btn.text = "%d
立即购买" % cost
		if eq:
			UiThemeHelper.apply_steel_button(act_btn, 10.0, 8.0, Color(0.92, 1.08, 0.98, 1.0), UiThemeHelper.UI_TEXT_STEEL)
		elif owned:
			UiThemeHelper.apply_steel_button(act_btn, 10.0, 8.0, Color.WHITE, UiThemeHelper.UI_TEXT_STEEL)
		else:
			UiThemeHelper.apply_steel_button(act_btn, 10.0, 8.0, Color(1.06, 1.04, 0.96, 1.0) if can_buy else Color(0.62, 0.66, 0.72, 1.0), UiThemeHelper.UI_TEXT_STEEL if can_buy else UiThemeHelper.UI_TEXT_STEEL_DIM)
		act_btn.pressed.connect(func() -> void:
			if SaveManager.buy_or_equip_weapon(wid, cost):
				AudioHub.play("evolve" if not owned else "levelup", -6.0, 0.04, 100)
				_rebuild_pet_shop_modal()
			else:
				AudioHub.play("weakness", -8.0, 0.05, 100)
		)
		btn_col.add_child(act_btn)

		if owned:
			var up_btn: Button = Button.new()
			up_btn.custom_minimum_size = Vector2(126.0, 44.0)
			up_btn.add_theme_font_size_override("font_size", 12)
			if lv >= ArmoryWeaponSystem.MAX_WEAPON_LV:
				up_btn.text = "已满级"
				up_btn.disabled = true
			else:
				up_btn.text = "⬆ 强化 %d"% up_cost
			UiThemeHelper.apply_steel_button(up_btn, 8.0, 6.0, Color(1.06, 1.04, 0.96, 1.0) if (lv >= ArmoryWeaponSystem.MAX_WEAPON_LV or can_up) else Color(0.62, 0.66, 0.72, 1.0), UiThemeHelper.UI_TEXT_STEEL if (lv >= ArmoryWeaponSystem.MAX_WEAPON_LV or can_up) else UiThemeHelper.UI_TEXT_STEEL_DIM)
			up_btn.pressed.connect(func() -> void:
				if SaveManager.upgrade_weapon(wid):
					AudioHub.play("evolve", -6.0, 0.05, 80)
					_rebuild_pet_shop_modal()
				else:
					AudioHub.play("weakness", -8.0, 0.05, 100)
			)
			btn_col.add_child(up_btn)

func _open_bounty_modal() -> void:
	if _bounty_modal != null:
		_bounty_modal.open_modal()

func _open_milestones_modal() -> void:
	if _milestones_overlay == null:
		return
	_rebuild_milestones_modal()
	_milestones_overlay.visible = true

func _make_milestone_flat_style(bg: Color, border: Color, bw: int = 1, radius: int = 10, pad_h: float = 18.0, pad_v: float = 14.0) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = pad_h
	sb.content_margin_right = pad_h
	sb.content_margin_top = pad_v
	sb.content_margin_bottom = pad_v
	return sb

func _rebuild_milestones_modal() -> void:
	if _milestones_box == null:
		return
	if _milestones_coins_lbl != null:
		_milestones_coins_lbl.text = "%d 废土币" % SaveManager.scrap_coins
	for c: Node in _milestones_box.get_children():
		c.queue_free()

	var summary: Dictionary = SaveManager.get_collection_summary()
	var summary_lbl: Label = Label.new()
	summary_lbl.text = "图鉴收集：宠物 %d/%d  ·  成就 %d/%d" % [
		int(summary.get("owned_pets", 0)),
		int(summary.get("total_pets", 0)),
		int(summary.get("claimed_milestones", 0)),
		int(summary.get("total_milestones", 0))
	]
	summary_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	summary_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	summary_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	summary_lbl.add_theme_font_size_override("font_size", 16)
	summary_lbl.modulate = UiThemeHelper.TEXT_SECONDARY
	_milestones_box.add_child(summary_lbl)

	var all_defs: Array[Dictionary] = MetaMilestones.get_all_defs()
	var claimable_cnt: int = int(summary.get("claimable_milestones", 0))
	if claimable_cnt > 0:
		var claimable_coins: int = 0
		for def_c: Dictionary in all_defs:
			var prog_c: Dictionary = MetaMilestones.evaluate_progress(def_c, SaveManager, SaveManager.claimed_milestones)
			if bool(prog_c.get("claimable", false)):
				claimable_coins += int(def_c.get("reward_coins", 0))
		var claim_all_btn: Button = Button.new()
		claim_all_btn.name = "ClaimAllMilestonesBtn"
		claim_all_btn.focus_mode = Control.FOCUS_NONE
		claim_all_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		claim_all_btn.custom_minimum_size = Vector2(0.0, 52.0)
		claim_all_btn.text = "一键领取全部 (%d项 · +%d 废土币)" % [claimable_cnt, claimable_coins]
		claim_all_btn.add_theme_font_size_override("font_size", 16)
		UiThemeHelper.apply_steel_button(claim_all_btn, 20.0, 14.0, Color(1.16, 1.06, 0.80, 1.0), UiThemeHelper.TEXT_TITLE)
		claim_all_btn.pressed.connect(func() -> void:
			var res: Dictionary = SaveManager.claim_all_milestones()
			if int(res.get("count", 0)) > 0:
				AudioHub.play("evolve", -4.0, 0.04, 120)
				_rebuild_milestones_modal()
				_refresh_talent_menu()
		)
		_milestones_box.add_child(claim_all_btn)

	var categories: Array[Dictionary] = [
		{"id": "pet_set", "title": "宠物图鉴"},
		{"id": "pet_total", "title": "收集里程碑"},
		{"id": "career", "title": "生涯成就"},
	]
	var tab_row: HBoxContainer = HBoxContainer.new()
	tab_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tab_row.add_theme_constant_override("separation", 10)
	for cat_t: Dictionary in categories:
		var tid: String = str(cat_t["id"])
		var tlabel: String = str(cat_t["title"])
		var is_sel: bool = (_milestones_tab_id == tid)
		var tb: Button = Button.new()
		tb.name = "MilestoneTab_" + tid
		tb.text = tlabel
		tb.focus_mode = Control.FOCUS_NONE
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tb.custom_minimum_size = Vector2(0.0, 50.0)
		tb.add_theme_font_size_override("font_size", 17)
		var tab_tint: Color = Color(1.16, 1.08, 0.86, 1.0) if is_sel else Color(0.84, 0.88, 0.94, 0.92)
		var tab_txt_col: Color = UiThemeHelper.TEXT_TITLE if is_sel else UiThemeHelper.TEXT_SECONDARY
		UiThemeHelper.apply_steel_button(tb, 16.0, 12.0, tab_tint, tab_txt_col)
		tb.pressed.connect(func() -> void:
			_milestones_tab_id = tid
			AudioHub.play("xp", -8.0, 0.04, 40)
			_rebuild_milestones_modal()
		)
		tab_row.add_child(tb)
	_milestones_box.add_child(tab_row)

	for def: Dictionary in all_defs:
		if str(def.get("category", "")) != _milestones_tab_id:
			continue
		var mid: String = str(def["id"])
		var prog: Dictionary = MetaMilestones.evaluate_progress(def, SaveManager, SaveManager.claimed_milestones)
		var cur_val: int = int(prog["current"])
		var tgt_val: int = int(prog["target"])
		var completed: bool = bool(prog["completed"])
		var claimed: bool = bool(prog["claimed"])
		var claimable: bool = bool(prog["claimable"])
		var reward_coins: int = int(def.get("reward_coins", 0))
		var dmg_bonus: float = float(def.get("dmg_bonus", 0.0))

		var status_col: Color = UiThemeHelper.TEXT_TITLE if claimable else (UiThemeHelper.TEXT_POSITIVE if claimed else UiThemeHelper.TEXT_MUTED)

		var card: PanelContainer = PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.custom_minimum_size = Vector2(0.0, 96.0)
		card.add_theme_stylebox_override("panel", UiThemeHelper.make_inner_slot_style(20.0, 14.0, status_col, UiThemeHelper.SLOT_IRON, 3.0))
		_milestones_box.add_child(card)

		var row: HBoxContainer = HBoxContainer.new()
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 14)
		card.add_child(row)

		var info_v: VBoxContainer = VBoxContainer.new()
		info_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_v.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		info_v.add_theme_constant_override("separation", 6)
		row.add_child(info_v)

		var head_h: HBoxContainer = HBoxContainer.new()
		head_h.add_theme_constant_override("separation", 10)
		info_v.add_child(head_h)

		var name_l: Label = Label.new()
		name_l.text = str(def["name"])
		name_l.add_theme_font_size_override("font_size", 18)
		name_l.modulate = UiThemeHelper.TEXT_PRIMARY
		head_h.add_child(name_l)

		if dmg_bonus > 0.0:
			var bonus_l: Label = Label.new()
			var pct: int = int(roundf(dmg_bonus * 100.0))
			bonus_l.text = ("永久+%d%%伤害(已生效)" % pct) if completed else ("永久+%d%%伤害" % pct)
			bonus_l.add_theme_font_size_override("font_size", 14)
			bonus_l.modulate = UiThemeHelper.TEXT_POSITIVE if completed else UiThemeHelper.TEXT_TITLE
			head_h.add_child(bonus_l)

		var desc_l: Label = Label.new()
		desc_l.text = str(def["desc"])
		desc_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		desc_l.add_theme_font_size_override("font_size", 14)
		desc_l.modulate = UiThemeHelper.TEXT_SECONDARY
		info_v.add_child(desc_l)

		var act_btn: Button = Button.new()
		act_btn.focus_mode = Control.FOCUS_NONE
		act_btn.custom_minimum_size = Vector2(164.0, 60.0)
		act_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		act_btn.add_theme_font_size_override("font_size", 15)
		if claimable:
			act_btn.text = "可领取 +%d 币" % reward_coins
			UiThemeHelper.apply_steel_button(act_btn, 20.0, 14.0, Color(1.22, 1.08, 0.72, 1.0), UiThemeHelper.TEXT_TITLE)
			act_btn.pressed.connect(func() -> void:
				var gained: int = SaveManager.claim_milestone(mid)
				if gained > 0:
					AudioHub.play("evolve", -5.0, 0.04, 100)
					_rebuild_milestones_modal()
					_refresh_talent_menu()
			)
		elif claimed:
			act_btn.text = "已领取"
			act_btn.disabled = true
			UiThemeHelper.apply_steel_button(act_btn, 20.0, 14.0, Color(0.76, 0.92, 0.86, 0.92), UiThemeHelper.TEXT_POSITIVE)
			act_btn.add_theme_color_override("font_disabled_color", UiThemeHelper.TEXT_POSITIVE)
			act_btn.add_theme_stylebox_override("disabled", UiThemeHelper.make_steel_btn_style(20.0, 14.0, Color(0.76, 0.92, 0.86, 0.92)))
		else:
			act_btn.text = "+%d 币  %d/%d" % [reward_coins, mini(cur_val, tgt_val), tgt_val]
			act_btn.disabled = true
			UiThemeHelper.apply_steel_button(act_btn, 20.0, 14.0, Color(0.78, 0.84, 0.92, 0.90), UiThemeHelper.TEXT_SECONDARY)
			act_btn.add_theme_color_override("font_disabled_color", UiThemeHelper.TEXT_SECONDARY)
			act_btn.add_theme_stylebox_override("disabled", UiThemeHelper.make_steel_btn_style(20.0, 14.0, Color(0.78, 0.84, 0.92, 0.90)))
		row.add_child(act_btn)

func _refresh_difficulty_bar() -> void:
	if _diff_btn_row == null:
		return
	for c: Node in _diff_btn_row.get_children():
		c.queue_free()
	var cur_id: String = SaveManager.selected_difficulty
	for d: Dictionary in ZombieSpawner.get_difficulty_defs():
		var did: String = str(d["id"])
		var col: Color = d["color"] as Color
		var is_sel: bool = (did == cur_id)
		var btn: Button = Button.new()
		btn.text = str(d["name"])
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.clip_text = true
		btn.custom_minimum_size = Vector2(0.0, 42.0)
		btn.add_theme_font_size_override("font_size", 18)
		var diff_tint: Color = Color(0.95, 0.97, 1.0, 0.98).lerp(col, 0.30) if is_sel else Color(0.76, 0.80, 0.86, 0.92)
		UiThemeHelper.apply_steel_button(btn, 10.0, 6.0, diff_tint, col if is_sel else UiThemeHelper.UI_TEXT_STEEL_DIM)
		btn.pressed.connect(_on_select_difficulty.bind(did))
		_diff_btn_row.add_child(btn)
	var sel_def: Dictionary = ZombieSpawner.get_diff_def(cur_id)
	var extra: String = ("  |  最高周目: L%d" % SaveManager.best_endless_loop) if cur_id == "endless" and SaveManager.best_endless_loop > 0 else ""
	_diff_desc_lbl.text = "%s%s" % [str(sel_def["desc"]), extra]
	_diff_desc_lbl.modulate = sel_def["color"] as Color

func _on_select_difficulty(diff_id: String) -> void:
	SaveManager.set_difficulty(diff_id)
	AudioHub.play("xp", -8.0, 0.05, 40)
	_refresh_talent_menu()

func _refresh_biome_selector() -> void:
	if _biome_btns.is_empty() or _biome_sub_lbl == null:
		return
	var active_id: String = SaveManager.selected_biome
	if not StageBiomeSystem.is_unlocked(active_id, SaveManager):
		active_id = "wasteland"
		SaveManager.selected_biome = active_id
	for b_def: Dictionary in StageBiomeSystem.get_all_biomes():
		var bid: String = str(b_def.get("id", "wasteland"))
		if not _biome_btns.has(bid):
			continue
		var btn: Button = _biome_btns[bid] as Button
		if btn == null:
			continue
		var unlocked: bool = StageBiomeSystem.is_unlocked(bid, SaveManager)
		var is_sel: bool = unlocked and (bid == active_id)
		var accent: Color = b_def.get("accent", Color("#29e3ff")) as Color
		var bname: String = str(b_def.get("name", bid))
		btn.text = bname if unlocked else (""+ bname)
		var border: Color
		if is_sel:
			border = accent
		elif unlocked:
			border = Color(0.28, 0.34, 0.44, 0.85)
		else:
			border = Color(0.32, 0.27, 0.22, 0.65)
		var bio_tint: Color = Color(0.95, 0.97, 1.0, 0.98).lerp(border, 0.30) if is_sel else (Color(0.78, 0.82, 0.88, 0.92) if unlocked else Color(0.56, 0.60, 0.66, 0.82))
		UiThemeHelper.apply_steel_button(btn, 10.0, 6.0, bio_tint, border if is_sel else (UiThemeHelper.UI_TEXT_STEEL if unlocked else Color(0.55, 0.60, 0.68)))
	if _biome_hint_override != "":
		_biome_sub_lbl.text = _biome_hint_override
		_biome_sub_lbl.modulate = Color("#ff9f43")
	else:
		var cur_b: Dictionary = StageBiomeSystem.get_biome(active_id)
		_biome_sub_lbl.text = "战区：%s · %s" % [str(cur_b.get("name", "")), str(cur_b.get("subtitle", ""))]
		_biome_sub_lbl.modulate = cur_b.get("accent", Color("#29e3ff")) as Color

func _on_select_biome(bid: String) -> void:
	if SaveManager.set_selected_biome(bid):
		_biome_hint_override = ""
		AudioHub.play("xp", -8.0, 0.05, 40)
	else:
		var b_def: Dictionary = StageBiomeSystem.get_biome(bid)
		_biome_hint_override = "%s：%s"% [str(b_def.get("name", bid)), str(b_def.get("unlock_hint", "未解锁"))]
		AudioHub.play("weakness", -8.0, 0.05, 80)
	_refresh_biome_selector()

func _apply_active_biome(bid: String, is_resume: bool = false) -> void:
	var b: Dictionary = StageBiomeSystem.get_biome(bid)
	_active_biome_id = str(b.get("id", "wasteland"))
	if vfx != null:
		vfx.set_biome_atmosphere(_active_biome_id)
	if spawner != null:
		spawner.active_biome_id = _active_biome_id
		spawner.biome_hp_mult = float(b.get("enemy_hp_mult", 1.0))
		spawner.biome_spd_mult = float(b.get("enemy_spd_mult", 1.0))
	if player != null:
		player.active_biome_id = _active_biome_id
	if pickups != null:
		pickups.active_biome_id = _active_biome_id
		pickups.clamp_all_active()
	if _airdrop_active:
		_airdrop_pos = StageBiomeSystem.clamp_to_bounds(_active_biome_id, _airdrop_pos, 60.0)
		if _airdrop_light != null:
			_airdrop_light.global_position = _airdrop_pos
	if tactical_events != null:
		tactical_events.set_biome(_active_biome_id)
	if _road_bg != null:
		var g_path: String = str(b.get("ground_tex", "res://assets/env/ground_asphalt.png"))
		if not ResourceLoader.exists(g_path):
			g_path = "res://assets/env/ground_asphalt.png"
		var g_tex: Texture2D = load(g_path) as Texture2D
		if g_tex != null:
			_road_bg.texture = g_tex
			_biome_ground_tile_sz = maxf(64.0, float(g_tex.get_width()))
		_road_bg.modulate = b.get("bg_tint", Color.WHITE) as Color
	_rebuild_biome_scenery(_active_biome_id)
	if _env_mod != null:
		var amb: Color = b.get("ambient_tint", Color("#667696")) as Color
		_env_mod.color = amb.lerp(Color("#667696"), 0.25)
	if player != null:
		var xp_m: float = float(b.get("xp_mult", 1.0))
		player.xp_gain_mult *= xp_m
		if not is_resume:
			var cd_m: float = float(b.get("cd_mult", 1.0))
			if cd_m != 1.0:
				player.class_cd_mult = clampf(player.get_base_class_cd_mult() * cd_m, 0.4, 1.5)

func _add_solid_rect_prop(parent: Node2D, pos: Vector2, col_sz: Vector2, col_offset: Vector2, draw_sz: Vector2, fill_col: Color, border_col: Color, accent_col: Color, label_mode: String = "") -> void:
	var body: StaticBody2D = StaticBody2D.new()
	body.position = pos
	body.collision_layer = 4
	body.collision_mask = 0
	if col_sz.x > 0.0 and col_sz.y > 0.0:
		var cs: CollisionShape2D = CollisionShape2D.new()
		var rs: RectangleShape2D = RectangleShape2D.new()
		rs.size = col_sz
		cs.shape = rs
		cs.position = col_offset
		body.add_child(cs)
	var outer: ColorRect = ColorRect.new()
	outer.color = border_col
	outer.position = -draw_sz * 0.5
	outer.size = draw_sz
	outer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(outer)
	var inner: ColorRect = ColorRect.new()
	inner.color = fill_col
	inner.position = -draw_sz * 0.5 + Vector2(4.0, 4.0)
	inner.size = draw_sz - Vector2(8.0, 8.0)
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(inner)
	var stripe: ColorRect = ColorRect.new()
	stripe.color = accent_col
	if label_mode == "pillar":
		stripe.position = Vector2(-draw_sz.x * 0.28, -draw_sz.y * 0.28)
		stripe.size = Vector2(draw_sz.x * 0.56, draw_sz.y * 0.56)
	elif label_mode == "crater":
		body.z_index = -10
		stripe.position = Vector2(-draw_sz.x * 0.22, -draw_sz.y * 0.22)
		stripe.size = Vector2(draw_sz.x * 0.44, draw_sz.y * 0.44)
	else:
		stripe.position = Vector2(-draw_sz.x * 0.44, -6.0)
		stripe.size = Vector2(draw_sz.x * 0.88, 12.0)
	stripe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(stripe)
	parent.add_child(body)

func _rebuild_biome_scenery(bid: String) -> void:
	var norm_id: String = StageBiomeSystem.normalize_id(bid)
	if _biome_props_root != null:
		for ch: Node in _biome_props_root.get_children():
			ch.queue_free()
	if _biome_edges_root != null:
		for ch: Node in _biome_edges_root.get_children():
			ch.queue_free()
	if _biome_props_root == null:
		return
	var prop_spots: Array[Vector2] = [
		Vector2(-240.0, -260.0), Vector2(260.0, 180.0),
		Vector2(-280.0, 420.0), Vector2(290.0, -480.0),
		Vector2(-190.0, -760.0), Vector2(230.0, 680.0)
	]
	if norm_id == "highway":
		# 断桥高速：废弃车辆 + 混凝土防撞护栏 + 两侧高架深渊河谷与断桥钢筋缺口
		var car_tex: Texture2D = load("res://assets/sprites/car_wreck.png") as Texture2D
		for i: int in range(prop_spots.size()):
			var spot: Vector2 = prop_spots[i]
			var car_body: StaticBody2D = StaticBody2D.new()
			car_body.position = spot
			car_body.collision_layer = 4
			car_body.collision_mask = 0
			var car_col: CollisionShape2D = CollisionShape2D.new()
			var rect_shape: RectangleShape2D = RectangleShape2D.new()
			rect_shape.size = Vector2(118.0, 58.0)
			car_col.shape = rect_shape
			car_col.position = Vector2(0.0, 14.0)
			car_body.add_child(car_col)
			var car_sp: Sprite2D = Sprite2D.new()
			car_sp.texture = car_tex
			car_sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			car_sp.scale = Vector2(0.75, 0.75)
			car_body.add_child(car_sp)
			_biome_props_root.add_child(car_body)
		_add_solid_rect_prop(_biome_props_root, Vector2(-380.0, -40.0), Vector2(84.0, 26.0), Vector2.ZERO, Vector2(92.0, 30.0), Color("#4f5863"), Color("#262b33"), Color("#e0a82e"))
		_add_solid_rect_prop(_biome_props_root, Vector2(360.0, -140.0), Vector2(84.0, 26.0), Vector2.ZERO, Vector2(92.0, 30.0), Color("#4f5863"), Color("#262b33"), Color("#e0a82e"))
		if _biome_edges_root != null:
			# 高架桥两侧纵向混凝土护栏与深渊河谷暗带
			var bridge_half_w: float = 520.0
			for side: float in [-1.0, 1.0]:
				var chasm: ColorRect = ColorRect.new()
				chasm.color = Color(0.08, 0.07, 0.05, 0.92)
				chasm.position = Vector2(bridge_half_w if side > 0.0 else -1420.0, -2048.0)
				chasm.size = Vector2(900.0, 4096.0)
				chasm.mouse_filter = Control.MOUSE_FILTER_IGNORE
				_biome_edges_root.add_child(chasm)
				var river_sheen: ColorRect = ColorRect.new()
				river_sheen.color = Color(0.24, 0.20, 0.17, 0.26)
				river_sheen.position = Vector2(bridge_half_w + 120.0 if side > 0.0 else -960.0, -2048.0)
				river_sheen.size = Vector2(280.0, 4096.0)
				river_sheen.mouse_filter = Control.MOUSE_FILTER_IGNORE
				_biome_edges_root.add_child(river_sheen)
				var rail_base: ColorRect = ColorRect.new()
				rail_base.color = Color("#5d6673")
				rail_base.position = Vector2((bridge_half_w - 28.0) if side > 0.0 else (-bridge_half_w - 8.0), -2048.0)
				rail_base.size = Vector2(36.0, 4096.0)
				rail_base.mouse_filter = Control.MOUSE_FILTER_IGNORE
				_biome_edges_root.add_child(rail_base)
				var rail_warn: ColorRect = ColorRect.new()
				rail_warn.color = Color("#d9a441")
				rail_warn.position = Vector2((bridge_half_w - 26.0) if side > 0.0 else (-bridge_half_w + 20.0), -2048.0)
				rail_warn.size = Vector2(6.0, 4096.0)
				rail_warn.mouse_filter = Control.MOUSE_FILTER_IGNORE
				_biome_edges_root.add_child(rail_warn)
			# 断桥缺口与外露钢筋贴花
			for gy: float in [-1024.0, 0.0, 1024.0]:
				var gap: ColorRect = ColorRect.new()
				gap.color = Color(0.09, 0.08, 0.06, 0.88)
				gap.position = Vector2(bridge_half_w - 82.0, gy - 68.0)
				gap.size = Vector2(96.0, 136.0)
				gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
				_biome_edges_root.add_child(gap)
				for r_idx: int in range(5):
					var rebar: ColorRect = ColorRect.new()
					rebar.color = Color("#8c5843")
					rebar.position = Vector2(bridge_half_w - 94.0, gy - 50.0 + float(r_idx) * 24.0)
					rebar.size = Vector2(64.0, 5.0)
					rebar.rotation = -0.10 + float(r_idx) * 0.05
					rebar.mouse_filter = Control.MOUSE_FILTER_IGNORE
					_biome_edges_root.add_child(rebar)
	elif norm_id == "city_tide":
		# 赤潮街区：街区路障 + 警戒墩 + 翻倒废车残骸
		var city_car: Texture2D = load("res://assets/sprites/car_wreck.png") as Texture2D
		for i: int in range(3):
			var cb: StaticBody2D = StaticBody2D.new()
			cb.position = prop_spots[i]
			cb.collision_layer = 4
			cb.collision_mask = 0
			var cc: CollisionShape2D = CollisionShape2D.new()
			var rs: RectangleShape2D = RectangleShape2D.new()
			rs.size = Vector2(118.0, 58.0)
			cc.shape = rs
			cc.position = Vector2(0.0, 14.0)
			cb.add_child(cc)
			var sp: Sprite2D = Sprite2D.new()
			sp.texture = city_car
			sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			sp.scale = Vector2(0.75, 0.75)
			sp.modulate = Color(1.0, 0.84, 0.84, 1.0)
			cb.add_child(sp)
			_biome_props_root.add_child(cb)
		for j: int in range(3, prop_spots.size()):
			_add_solid_rect_prop(_biome_props_root, prop_spots[j], Vector2(96.0, 32.0), Vector2.ZERO, Vector2(102.0, 36.0), Color("#47393b"), Color("#241b1d"), Color("#ff6b6b"))
	elif norm_id == "biolab":
		# 血源实验室（无汽车）：培养舱基座、泄压管道节点、金属隔离桩
		for i: int in range(prop_spots.size()):
			if i % 2 == 0:
				_add_solid_rect_prop(_biome_props_root, prop_spots[i], Vector2(68.0, 68.0), Vector2.ZERO, Vector2(76.0, 76.0), Color("#1d353a"), Color("#0f1c20"), Color("#2ef292"), "pillar")
			else:
				_add_solid_rect_prop(_biome_props_root, prop_spots[i], Vector2(104.0, 36.0), Vector2.ZERO, Vector2(110.0, 40.0), Color("#36454b"), Color("#192327"), Color("#29e3ff"))
	elif norm_id == "reactor":
		# 裂变电站（无汽车）：高压线圈基座、电缆护栏、警示柱
		for i: int in range(prop_spots.size()):
			if i % 2 == 0:
				_add_solid_rect_prop(_biome_props_root, prop_spots[i], Vector2(72.0, 72.0), Vector2.ZERO, Vector2(80.0, 80.0), Color("#343942"), Color("#171a1f"), Color("#ff9f43"), "pillar")
			else:
				_add_solid_rect_prop(_biome_props_root, prop_spots[i], Vector2(108.0, 34.0), Vector2.ZERO, Vector2(114.0, 38.0), Color("#2c3138"), Color("#14171c"), Color("#ffd43b"))
	elif norm_id == "titan_wall":
		# 泰坦封锁墙（无汽车）：军用沙袋掩体、防爆钢墙、弹坑贴花
		for i: int in range(prop_spots.size()):
			if i % 3 == 0:
				_add_solid_rect_prop(_biome_props_root, prop_spots[i], Vector2(116.0, 42.0), Vector2.ZERO, Vector2(124.0, 46.0), Color("#585a54"), Color("#272824"), Color("#feca57"))
			elif i % 3 == 1:
				_add_solid_rect_prop(_biome_props_root, prop_spots[i], Vector2(96.0, 38.0), Vector2.ZERO, Vector2(102.0, 42.0), Color("#7a6f58"), Color("#3e372a"), Color("#a89b7e"))
			else:
				_add_solid_rect_prop(_biome_props_root, prop_spots[i], Vector2.ZERO, Vector2.ZERO, Vector2(96.0, 96.0), Color(0.12, 0.11, 0.10, 0.65), Color(0.26, 0.24, 0.22, 0.55), Color(0.05, 0.04, 0.04, 0.72), "crater")
	elif norm_id == "zero_hive":
		# 零号母巢（无汽车）：暗红骨刺柱、母巢菌囊基座、血脉裂隙贴花
		for i: int in range(prop_spots.size()):
			if i % 3 == 0:
				_add_solid_rect_prop(_biome_props_root, prop_spots[i], Vector2(68.0, 68.0), Vector2.ZERO, Vector2(78.0, 78.0), Color("#4a1826"), Color("#210910"), Color("#ff2e63"), "pillar")
			elif i % 3 == 1:
				_add_solid_rect_prop(_biome_props_root, prop_spots[i], Vector2(76.0, 56.0), Vector2.ZERO, Vector2(84.0, 64.0), Color("#5c1f30"), Color("#290c14"), Color("#d6b29c"), "pillar")
			else:
				_add_solid_rect_prop(_biome_props_root, prop_spots[i], Vector2.ZERO, Vector2.ZERO, Vector2(118.0, 62.0), Color(0.32, 0.05, 0.12, 0.66), Color(0.14, 0.02, 0.05, 0.58), Color("#ff2e63"), "crater")

	if _biome_edges_root != null:
		var b_edge: Dictionary = StageBiomeSystem.get_biome(norm_id)
		var e_mode: String = str(b_edge.get("edge_mode", "none"))
		var e_col: Color = b_edge.get("accent", Color("#29e3ff")) as Color
		if e_mode == "street_corridor" or e_mode == "wall_south":
			var corridor_hw: float = float(b_edge.get("bound_half_w", 620.0))
			for side_c: float in [-1.0, 1.0]:
				var wall_c: ColorRect = ColorRect.new()
				wall_c.color = Color(0.12, 0.10, 0.08, 0.90)
				wall_c.position = Vector2(corridor_hw if side_c > 0.0 else (-corridor_hw - 68.0), -2048.0)
				wall_c.size = Vector2(68.0, 4096.0)
				wall_c.mouse_filter = Control.MOUSE_FILTER_IGNORE
				_biome_edges_root.add_child(wall_c)
				var strip_c: ColorRect = ColorRect.new()
				strip_c.color = Color(e_col.r, e_col.g, e_col.b, 0.72)
				strip_c.position = Vector2((corridor_hw - 6.0) if side_c > 0.0 else -corridor_hw, -2048.0)
				strip_c.size = Vector2(6.0, 4096.0)
				strip_c.mouse_filter = Control.MOUSE_FILTER_IGNORE
				_biome_edges_root.add_child(strip_c)
		elif e_mode == "arena_rect":
			var r_hw: float = float(b_edge.get("bound_half_w", 760.0))
			var r_hh: float = float(b_edge.get("bound_half_h", 760.0))
			var rect_line: Line2D = Line2D.new()
			rect_line.width = 10.0
			rect_line.default_color = Color(e_col.r, e_col.g, e_col.b, 0.78)
			rect_line.closed = true
			rect_line.points = PackedVector2Array([
				Vector2(-r_hw, -r_hh),
				Vector2(r_hw, -r_hh),
				Vector2(r_hw, r_hh),
				Vector2(-r_hw, r_hh),
			])
			_biome_edges_root.add_child(rect_line)
			for wall_i: int in range(4):
				var frame_bar: ColorRect = ColorRect.new()
				frame_bar.color = Color(0.11, 0.09, 0.07, 0.86)
				frame_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
				if wall_i == 0:
					frame_bar.position = Vector2(-r_hw - 64.0, -r_hh - 64.0)
					frame_bar.size = Vector2((r_hw + 64.0) * 2.0, 64.0)
				elif wall_i == 1:
					frame_bar.position = Vector2(-r_hw - 64.0, r_hh)
					frame_bar.size = Vector2((r_hw + 64.0) * 2.0, 64.0)
				elif wall_i == 2:
					frame_bar.position = Vector2(-r_hw - 64.0, -r_hh)
					frame_bar.size = Vector2(64.0, r_hh * 2.0)
				else:
					frame_bar.position = Vector2(r_hw, -r_hh)
					frame_bar.size = Vector2(64.0, r_hh * 2.0)
				_biome_edges_root.add_child(frame_bar)
		elif e_mode == "arena_circle":
			var c_rad: float = float(b_edge.get("bound_radius", 820.0))
			var ring: Line2D = Line2D.new()
			ring.width = 14.0
			ring.default_color = Color(e_col.r, e_col.g, e_col.b, 0.80)
			ring.closed = true
			var pts: PackedVector2Array = PackedVector2Array()
			for si: int in range(64):
				var ang_s: float = TAU * float(si) / 64.0
				pts.append(Vector2.from_angle(ang_s) * c_rad)
			ring.points = pts
			_biome_edges_root.add_child(ring)
			var outer_ring: Line2D = Line2D.new()
			outer_ring.width = 58.0
			outer_ring.default_color = Color(0.10, 0.02, 0.05, 0.84)
			outer_ring.closed = true
			var opts: PackedVector2Array = PackedVector2Array()
			for si2: int in range(64):
				var ang_o: float = TAU * float(si2) / 64.0
				opts.append(Vector2.from_angle(ang_o) * (c_rad + 34.0))
			outer_ring.points = opts
			_biome_edges_root.add_child(outer_ring)

func _on_start_run_pressed() -> void:
	_run_started = true
	_run_score = 0
	_serums_picked_run = 0
	_boss_kills_run = 0
	_infected_prompted_run = false
	_score_sec_accum = 0.0
	_free_rerolls = 1
	player.drone_lv = 0
	player.revives_left = 0
	_double_pick_lv_left = 3 if SaveManager.equipped_chip == "m_double" else 0
	player.apply_chip_bonuses(SaveManager.equipped_chip)
	if pets != null:
		pets.setup_pet(SaveManager.equipped_pet)
		pets.apply_pet_bonuses_to_run()
	_run_evolutions = 0
	_run_synergies = 0
	if _bounty_modal != null:
		_bounty_modal.close_modal()
	var d_def: Dictionary = ZombieSpawner.get_diff_def(SaveManager.selected_difficulty)
	spawner.configure_difficulty(SaveManager.selected_difficulty)
	player.xp_gain_mult = float(d_def["xp_mult"])
	var affix_mods: Dictionary = SaveManager.get_active_affix_mods()
	spawner.apply_affix_modifiers(affix_mods)
	player.apply_affix_bonuses(affix_mods)
	_apply_active_biome(SaveManager.selected_biome, false)
	if player != null:
		player.reset_transient_buffs()
	if killstreak != null:
		killstreak.reset_run()
	if _killstreak_badge != null:
		_killstreak_badge.reset_badge()
	if _boss_hud != null:
		_boss_hud.hide_boss()
		_relayout_row4_notices()
	if biome_hazards != null:
		biome_hazards.reset_for_biome(SaveManager.selected_biome)
	if tactical_events != null:
		tactical_events.reset_for_run()
	var open_cls: String = _get_focus_class_id()
	if open_cls == "":
		open_cls = "bio"
	var open_line: String = ""
	if _active_biome_id == "highway":
		open_line = CampaignNarrative.get_dialogue_by_class("ch1_open", open_cls)
	elif _active_biome_id == "biolab":
		open_line = CampaignNarrative.get_dialogue_by_class("ch3_b3", open_cls)
	elif _active_biome_id == "titan_wall":
		open_line = CampaignNarrative.get_dialogue_by_class("ch5_twist", open_cls)
	elif _active_biome_id == "zero_hive":
		open_line = CampaignNarrative.get_dialogue_by_class("ch6_finale", open_cls)
	else:
		open_line = CampaignNarrative.get_chapter_generic_line(_active_biome_id)
	_menu_overlay.visible = false
	_update_hud_objective("目标：" + str(StageBiomeSystem.get_biome(_active_biome_id).get("boss_preview", "暴君 T-00")))
	var briefing_shown: bool = false
	if not SaveManager.has_seen_chapter_intro(_active_biome_id):
		briefing_shown = true
		_show_chapter_briefing(_active_biome_id, open_cls, open_line)
	else:
		_show_radio_toast(open_line, UiThemeHelper.TEXT_TITLE)
	_badges.visible = true
	if _hud_codex_btn != null:
		_hud_codex_btn.visible = true
	if _hud_pause_btn != null:
		_hud_pause_btn.visible = true
	if _callin_btn != null:
		_callin_btn.visible = true
	_refresh_hud()
	AudioHub.set_boss_bgm(false)
	_pending_upgrade_queue.clear()
	_hint_inf50_shown = false
	_hint_serum_shown = false
	weapons.weapon_dmg_stats.clear()
	weapons.perks.clear()
	weapons._demo_runes.clear()
	var arm_w: Dictionary = SaveManager.get_equipped_weapon_def()
	if not arm_w.is_empty():
		var start_cid: String = _get_focus_class_id()
		var is_match: bool = ArmoryWeaponSystem.is_class_match(arm_w, start_cid)
		player.apply_armory_weapon_bonuses(arm_w, is_match)
		weapons.configure_armory_weapon(arm_w, is_match)
		var arm_accent: Color = arm_w.get("accent_color", Color.WHITE) as Color
		player.set_held_weapon_override(str(arm_w.get("held_texture", "")), arm_accent)
		var skin_info: Dictionary = ArmoryWeaponSystem.get_skin_paths_for_class_and_weapon(start_cid, str(arm_w.get("id", "")))
		if not skin_info.is_empty():
			var skin_owner_cid: String = start_cid if start_cid != "" else str(arm_w.get("class_id", ""))
			player.set_weapon_skin(str(skin_info["walk"]), str(skin_info["idle"]), arm_accent, skin_owner_cid)
		else:
			player.set_weapon_skin("", "", arm_accent, str(arm_w.get("class_id", "")))
	else:
		weapons.configure_armory_weapon({})
		player.set_held_weapon_override("", Color.WHITE)
		player.clear_weapon_skin()
	_sync_player_held_weapon()
	if _onboarding_guide != null:
		_onboarding_guide.start_guide(player, not SaveManager.first_run_done)
	if briefing_shown:
		_set_paused(true)
	elif not _trial_prompted and SaveManager.first_run_done:
		_open_class_trial_modal()
	else:
		AudioHub.set_bgm_ducked(false)
		get_tree().paused = false
		if not SaveManager.first_run_done:
			_show_banner("滑动左侧移动并自动开火 · 留意青色血清清除感染！")

func _wire_boss_signals(b: ZombieUnit) -> void:
	if b == null or not is_instance_valid(b):
		return
	if not b.boss_phase_shifted.is_connected(_on_boss_phase_shifted):
		b.boss_phase_shifted.connect(_on_boss_phase_shifted)
	if not b.boss_shield_broken.is_connected(_on_boss_shield_broken):
		b.boss_shield_broken.connect(_on_boss_shield_broken)

func _on_boss_phase_shifted(unit: ZombieUnit, _phase: int, title: String) -> void:
	_show_banner(title, Color("#ff3358"))
	if vfx != null:
		vfx.add_trauma(0.55, true)
		if unit != null and is_instance_valid(unit):
			vfx.spawn_ring(unit.global_position, 260.0, Color("#ff3358"), 0.5)

func _on_boss_shield_broken(unit: ZombieUnit) -> void:
	_show_banner("护盾击破！Boss 进入 2.6 秒破防硬直（+35% 易伤）", Color("#29e3ff"))
	if vfx != null:
		if unit != null and is_instance_valid(unit):
			vfx.trigger_stagger_break(unit.global_position)
			vfx.spawn_floating_text(unit.global_position + Vector2(0.0, -48.0), "破防硬直!", Color("#29e3ff"), true)

func _on_boss_spawned(boss_unit: ZombieUnit) -> void:
	AudioHub.set_boss_bgm(true)
	var tag: String = "中期 Boss · " if boss_unit.is_mid_boss else "关底 Boss · "
	if _active_biome_id == "zero_hive" and spawner != null:
		tag = "终章 %d/4 · " % (mini(3, spawner._boss_rush_stage) + 1)
	if _boss_hud != null:
		_boss_hud.show_boss(tag + boss_unit.display_name, boss_unit.max_hp)
		_boss_hud.update_boss(boss_unit.hp, boss_unit.max_hp, boss_unit.get_boss_phase(), boss_unit.get_boss_shield_ratio(), boss_unit.is_boss_staggered(), boss_unit._enraged)
	_wire_boss_signals(boss_unit)
	_update_hud_objective(tag + boss_unit.display_name)
	_relayout_row4_notices()
	var cls_now: String = classes.active_class if (classes != null and classes.active_class != "") else _get_focus_class_id()
	if cls_now == "":
		cls_now = "bio"
	if _active_biome_id == "zero_hive" and boss_unit.monster_kind == "amalgam_overload":
		_show_radio_toast(CampaignNarrative.get_dialogue_by_class("ch6_finale", cls_now), UiThemeHelper.TEXT_DANGER)
	else:
		var b_key: String = boss_unit.monster_kind
		if b_key == "tyrant":
			b_key = "tyrant_t2" if boss_unit.boss_tier >= 2 else "tyrant_t1"
		var nem_line: String = CampaignNarrative.get_nemesis_hook(cls_now, b_key)
		if nem_line != "":
			_show_radio_toast("【宿怨】" + nem_line, UiThemeHelper.HAZARD_YELLOW)
	vfx.add_trauma(0.55, true)
	var is_full_intro: bool = (not boss_unit.is_mid_boss) or boss_unit.monster_kind == "amalgam_overload" or (_active_biome_id == "titan_wall" and boss_unit.boss_tier >= 2)
	_play_boss_intro_fx(boss_unit, is_full_intro)
	# 登场决斗场冲击波：推开 Boss 周围小怪留出对决空间
	if spawner != null and boss_unit != null and is_instance_valid(boss_unit):
		vfx.spawn_ring(boss_unit.global_position, 320.0, Color("#ff3358"), 0.50)
		for z_nd: ZombieUnit in spawner.active_zombies:
			if z_nd != null and is_instance_valid(z_nd) and z_nd.active and not z_nd.is_boss:
				var diff: Vector2 = z_nd.global_position - boss_unit.global_position
				var d_len: float = diff.length()
				if d_len > 1.0 and d_len < 340.0:
					z_nd.global_position += diff.normalized() * (340.0 - d_len) * 0.65

func _trigger_boss_screen_flash(col: Color = Color(1.0, 1.0, 1.0, 0.38), dur: float = 0.28) -> void:
	if _boss_flash_rect == null:
		var fl: CanvasLayer = CanvasLayer.new()
		fl.layer = 88
		fl.name = "BossFlashLayer"
		_boss_flash_rect = ColorRect.new()
		_boss_flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_boss_flash_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
		_boss_flash_rect.color = Color(1.0, 1.0, 1.0, 0.0)
		fl.add_child(_boss_flash_rect)
		add_child(fl)
	_boss_flash_rect.color = col
	var ftw: Tween = create_tween()
	ftw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	ftw.tween_property(_boss_flash_rect, "color:a", 0.0, dur)

func _on_mid_boss_defeated(_pos: Vector2, tier: int) -> void:
	if vfx != null:
		vfx.trigger_boss_kill_slowmo(0.18)
		vfx.spawn_boss_kill_fountain(_pos)
	_trigger_boss_screen_flash(Color(1.0, 0.96, 0.85, 0.42), 0.34)
	if spawner != null and spawner.active_boss != null and is_instance_valid(spawner.active_boss) and spawner.active_boss.active:
		var next_b: ZombieUnit = spawner.active_boss
		var n_tag: String = "中期 Boss · " if next_b.is_mid_boss else "关底 Boss · "
		if _active_biome_id == "zero_hive":
			n_tag = "终章 %d/4 · " % (mini(3, spawner._boss_rush_stage) + 1)
		if _boss_hud != null:
			_boss_hud.show_boss(n_tag + next_b.display_name, next_b.max_hp)
			_boss_hud.update_boss(next_b.hp, next_b.max_hp, next_b.get_boss_phase(), next_b.get_boss_shield_ratio(), next_b.is_boss_staggered(), next_b._enraged)
			_relayout_row4_notices()
	else:
		if _boss_hud != null:
			_boss_hud.hide_boss()
			_relayout_row4_notices()
		AudioHub.set_boss_bgm(false)
		_update_hud_objective("目标：" + str(StageBiomeSystem.get_biome(_active_biome_id).get("boss_preview", "关底首领")))
	var grant_cnt: int = 2 if tier >= 2 else 1
	var got_any: bool = false
	for _g: int in range(grant_cnt):
		if classes.grant_random_favored_upgrade() != "":
			got_any = true
	if got_any:
		_show_banner("击杀阶段 Boss！空投奖励：本命卡免费 +%d 级！" % grant_cnt)
	else:
		_show_banner("击杀阶段 Boss！全队战力激增！")

func _on_endless_loop_cleared(new_loop: int, bonus_score: int) -> void:
	if _boss_hud != null:
		_boss_hud.hide_boss()
		_relayout_row4_notices()
	_run_score += bonus_score
	player.heal(player.max_hp)
	classes.grant_random_favored_upgrade()
	AudioHub.play("evolve", -2.0, 0.03, 150)
	vfx.spawn_ring(player.global_position, 420.0, Color("#c56cf0"), 0.7)
	_trigger_boss_screen_flash(Color(0.82, 0.20, 0.56, 0.30), 0.38)
	_hide_radio_toast()
	_show_endless_loop_card(new_loop, bonus_score)
	_show_banner("血源融合怪伏诛！进入无尽第 %d 周目！+%d 分" % [new_loop, bonus_score])

func _on_frost_shield_shattered(pos: Vector2) -> void:
	spawner.hit_area(pos, 220.0, 65.0 * weapons.get_effective_damage_mult(), 240.0, Color("#70f0ff"), false, true, true)
	vfx.spawn_ring(pos, 220.0, Color("#70f0ff"), 0.35)
	_show_banner("霜冻护盾破碎！冻结周围尸潮")

func _on_combat_event(kind: String, amount: int) -> void:
	classes.record_combat_event(kind, amount)

func _on_trial_updated(text_str: String, ratio: float, accent: Color) -> void:
	_trial_panel.visible = true
	_trial_label.text = text_str
	_trial_label.modulate = accent
	_trial_bar.color = accent
	var track_ctrl: Control = _trial_bar.get_parent() as Control
	var track_w: float = track_ctrl.size.x if (track_ctrl != null and track_ctrl.size.x > 0.0) else maxf(80.0, _trial_panel.size.x - 16.0)
	_trial_bar.size.x = track_w * clampf(ratio, 0.0, 1.0)

func _on_class_unlocked(cid: String, cname: String, accent: Color) -> void:
	if classes != null:
		classes.apply_class_pet_set_bonus(cid)
	var biome_cd: float = float(StageBiomeSystem.get_biome(_active_biome_id).get("cd_mult", 1.0))
	if biome_cd != 1.0 and player != null:
		player.class_cd_mult = clampf(player.get_base_class_cd_mult() * biome_cd, 0.4, 1.5)
	_class_theme_color = accent
	_class_badge_name = cname
	_skill_btn.visible = true
	_ult_btn.visible = true
	_ult_btn.add_theme_stylebox_override("normal", _make_box_style(Color(0.16, 0.13, 0.10, 0.88), Color(0.55, 0.58, 0.68, 0.85), 2, 54, 4))
	_ult_btn.add_theme_stylebox_override("hover", _make_box_style(Color(0.23, 0.19, 0.16, 0.94), Color("#ffd43b"), 2, 54, 4))
	_skill_btn.add_theme_stylebox_override("normal", _make_box_style(Color(accent.r * 0.35, accent.g * 0.35, accent.b * 0.35, 0.94), accent, 3, 54, 4))
	_skill_btn.add_theme_stylebox_override("hover", _make_box_style(Color(accent.r * 0.55, accent.g * 0.55, accent.b * 0.55, 0.98), Color.WHITE, 3, 54, 4))
	_show_banner("转职成功：%s！解锁主动技" % cname)

func _on_ultimate_unlocked(ult_name: String, accent: Color) -> void:
	_trial_panel.visible = false
	_ult_btn.visible = true
	_ult_btn.add_theme_stylebox_override("normal", _make_box_style(Color(0.55, 0.08, 0.14, 0.95), Color("#ffd43b"), 3, 54, 4))
	_ult_btn.add_theme_stylebox_override("hover", _make_box_style(Color(0.75, 0.14, 0.22, 0.98), Color.WHITE, 3, 54, 4))
	_show_banner("终极大招解锁：【%s】(按 E / 点击)" % ult_name)
	vfx.spawn_ring(player.global_position, 320.0, accent, 0.5)

func _on_zombie_died(pos: Vector2, xp_val: int, is_elite: bool, is_boss: bool, was_burning: bool, _was_frozen: bool, was_crit: bool, _monster_kind: String, is_mid_boss: bool) -> void:
	var base_pts: int = 10000 if is_boss else (2500 if is_mid_boss else (250 if is_elite else 15))
	var combo_m: float = minf(2.0, 1.0 + float(_combo) * 0.015)
	_run_score += int(roundf(float(base_pts) * combo_m * spawner.get_current_score_mult()))
	player.kills += 1
	player.on_enemy_killed()
	if is_boss or is_mid_boss:
		_boss_kills_run += 1
	if player != null:
		var kill_dist_sq: float = pos.distance_squared_to(player.global_position)
		if is_boss:
			player.add_infection(15.0)
		elif kill_dist_sq <= 110.0 * 110.0:
			player.add_infection(6.0 if is_elite else 1.8)
	weapons.on_zombie_killed(pos, was_burning, was_crit)
	if pets != null:
		pets.on_enemy_killed(pos)
	classes.on_infected_kill(pos)
	classes.record_kill(pos, was_crit)
	if killstreak != null:
		killstreak.register_kill(pos)
	if tactical_events != null:
		tactical_events.notify_kill_in_zone(pos)
	_combo += 1
	_combo_timer = 2.6
	# V36.3: 已移除左上角冗余黄色连杀数字（保留右侧连杀/血涌条与底层 _combo）
	_hud_combo.visible = false
	pickups.spawn_xp(pos, xp_val)
	if is_boss:
		if _boss_hud != null:
			_boss_hud.hide_boss()
			_relayout_row4_notices()
		_finish_run(true)
		return
	_check_hidden_infected_unlock()
	if is_elite:
		pickups.spawn_supply(StageBiomeSystem.clamp_to_bounds(_active_biome_id, pos + Vector2(22.0, 0.0), 56.0), "magnet")
		if pickups.count_kind("heal") < 2:
			pickups.spawn_supply(StageBiomeSystem.clamp_to_bounds(_active_biome_id, pos + Vector2(-22.0, 0.0), 56.0), "heal")
		if not player.is_infected_class and pickups.count_kind("serum") < 3 and randf() < 0.45:
			pickups.spawn_serum(StageBiomeSystem.clamp_to_bounds(_active_biome_id, pos + Vector2(0.0, -26.0), 56.0))
			_show_banner("精英击破！掉落补给与【抗毒血清】")
		else:
			_show_banner("精英击破！掉落补给")
	elif pickups.count_kind("heal") < 2 and randf() < (0.0080 if SaveManager.equipped_chip == "g_med" else 0.0035):
		pickups.spawn_supply(pos, "heal")
	elif pickups.count_kind("magnet") < 2 and randf() < 0.008:
		pickups.spawn_supply(pos, "magnet")
	_refresh_hud()

func _on_xp_collected(amount: int) -> void:
	var mult: float = 1.35 if SaveManager.equipped_chip == "o_xp_mag" else (1.18 if SaveManager.equipped_chip == "g_xp" else 1.0)
	player.add_xp(int(round(float(amount) * mult)))

func _on_heal_collected(amount: float) -> void:
	player.heal(amount)
	vfx.spawn_damage_number(player.global_position, int(amount), false, Color("#2ef292"))

func _on_magnet_collected() -> void:
	_show_banner("全屏磁吸！")

func _on_wave_changed(_wave_num: int, banner_text: String) -> void:
	_show_banner(banner_text)

func _sync_player_held_weapon() -> void:
	if player == null or weapons == null:
		return
	var wid: String = weapons.get_primary_weapon_id()
	if wid == "":
		player.set_held_weapon("", "", 0)
		return
	var wd: WeaponData = weapons.get_weapon_data(wid)
	if wd != null:
		var sup: bool = weapons.is_super(wid)
		player.set_held_weapon(wid, wd.get_effective_held_texture(sup), int(wd.attack_form))
	else:
		player.set_held_weapon(wid, "", 0)

func _on_weapon_attacked(wid: String, form: int, dir: Vector2, is_sup: bool) -> void:
	if player == null or weapons == null:
		return
	var wd: WeaponData = weapons.get_weapon_data(wid)
	var col: Color = wd.accent_color if wd != null else Color("#29e3ff")
	player.play_weapon_attack(form, dir, is_sup, col)
	if player.get_held_weapon_id() == "":
		_sync_player_held_weapon()

func _on_weapon_evolved(weapon_name: String) -> void:
	_run_evolutions += 1
	if vfx != null and player != null:
		vfx.trigger_evolution_impact(player.global_position)
		vfx.trigger_screen_pulse(Color("#ffd43b"), 0.18, 0.35)
	_show_banner("重火力质变：%s" % weapon_name)

func _on_dual_synergy_unlocked(syn_name: String) -> void:
	_run_synergies += 1
	if vfx != null and player != null:
		vfx.trigger_synergy_impact(player.global_position)
		vfx.trigger_screen_pulse(Color("#29e3ff"), 0.22, 0.40)
	_show_banner("双满级自动协同激活：【%s】" % syn_name)

func _on_overdrive_ended() -> void:
	spawner.hit_area(player.global_position, 200.0, 50.0 * weapons.get_effective_damage_mult(), 240.0, Color("#ff3358"))
	vfx.spawn_ring(player.global_position, 200.0, Color("#ff3358"), 0.35)
	if not player.is_infected_class and pickups.count_kind("serum") < 3:
		var spos_w: Vector2 = StageBiomeSystem.clamp_to_bounds(_active_biome_id, player.global_position + Vector2.from_angle(randf() * TAU) * randf_range(160.0, 230.0), 56.0)
		pickups.spawn_serum(spos_w)
	_show_banner("感染崩坏！进入10秒致命虚弱（伤-50%/速-38%/受伤+45%/失血）！快寻【抗毒血清】")
	if not _trial_prompted and classes.selected_trial == "" and classes.active_class == "":
		_open_class_trial_modal()

func _on_biome_overcharge_changed(active: bool) -> void:
	if player != null:
		player.biome_overcharge_active = active
	if active and vfx != null and player != null:
		vfx.spawn_floating_text(player.global_position + Vector2(0.0, -36.0), "电磁过载!", Color("#ff9f43"), true)

func _on_killstreak_tier_changed(tier: int, title: String, col: Color) -> void:
	if player != null and killstreak != null:
		player.killstreak_dmg_mult = killstreak.get_dmg_mult() if tier > 0 else 1.0
		player.killstreak_spd_mult = killstreak.get_spd_mult() if tier > 0 else 1.0
	if tier > 0 and vfx != null and player != null and killstreak != null:
		vfx.spawn_floating_text(player.global_position + Vector2(0.0, -48.0), "%s (%d连杀)!"% [title, killstreak.get_streak()], col, true)

func _on_killstreak_updated(count: int, tier: int, title: String, col: Color, decay_ratio: float) -> void:
	if _killstreak_badge != null:
		_killstreak_badge.update_streak(count, tier, title, col, decay_ratio)

func _show_banner(msg: String, col: Color = Color("#ffd43b")) -> void:
	if msg.strip_edges().is_empty():
		return
	_hud_banner.text = msg
	_hud_banner.modulate = col
	_hud_banner.visible = true
	_relayout_row4_notices()
	_banner_timer = 2.8
	if _banner_tween != null and _banner_tween.is_valid():
		_banner_tween.kill()
	_banner_tween = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_banner_tween.tween_interval(2.8)
	_banner_tween.tween_callback(func() -> void:
		if _hud_banner != null:
			_hud_banner.visible = false
		_banner_timer = 0.0
		_relayout_row4_notices()
	)

func _build_tactical_card(icon_path: String, title_str: String, sub_str: String, badge_tag: String, accent: Color, cur_lv: int, max_lv: int, on_click: Callable) -> Control:
	var btn: Button = Button.new()
	btn.custom_minimum_size = Vector2(600.0, 128.0)
	var muted_accent: Color = accent.lerp(UiThemeHelper.EDGE_IRON, 0.42)
	btn.add_theme_stylebox_override("normal", UiThemeHelper.make_hud_narrow_panel_style(14.0, 12.0, Color.WHITE))
	btn.add_theme_stylebox_override("hover", UiThemeHelper.make_hud_narrow_panel_style(14.0, 12.0, Color(1.12, 1.09, 1.05, 1.0)))
	btn.add_theme_stylebox_override("pressed", UiThemeHelper.make_hud_narrow_panel_style(14.0, 12.0, Color(0.84, 0.80, 0.76, 1.0)))
	var left_bar: ColorRect = ColorRect.new()
	left_bar.color = muted_accent
	left_bar.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	left_bar.offset_left = 10.0
	left_bar.offset_right = 13.0
	left_bar.offset_top = 12.0
	left_bar.offset_bottom = -12.0
	left_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(left_bar)
	btn.pressed.connect(on_click)

	var margin: MarginContainer = MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 26)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 24)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(margin)

	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(row)

	var icon_box: PanelContainer = PanelContainer.new()
	icon_box.custom_minimum_size = Vector2(76.0, 76.0)
	icon_box.add_theme_stylebox_override("panel", UiThemeHelper.make_avatar_slot_style(accent))
	icon_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(icon_box)

	icon_box.clip_contents = true
	var ic: TextureRect = TextureRect.new()
	ic.texture = _load_icon_tex(icon_path)
	ic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.custom_minimum_size = Vector2(64.0, 64.0)
	if "icon_class_" in icon_path or "hero_" in icon_path:
		ic.material = UiThemeHelper.make_rim_outline_material(accent, 1.6, 0.12)
	ic.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ic.size_flags_vertical = Control.SIZE_EXPAND_FILL
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon_box.add_child(ic)

	var col_v: VBoxContainer = VBoxContainer.new()
	col_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col_v.alignment = BoxContainer.ALIGNMENT_CENTER
	col_v.add_theme_constant_override("separation", 5)
	col_v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(col_v)

	var head_row: HBoxContainer = HBoxContainer.new()
	head_row.add_theme_constant_override("separation", 10)
	head_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col_v.add_child(head_row)

	var t_lbl: Label = Label.new()
	t_lbl.text = title_str
	t_lbl.add_theme_font_size_override("font_size", 22)
	t_lbl.modulate = Color.WHITE
	t_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head_row.add_child(t_lbl)

	var tag_lbl: Label = Label.new()
	tag_lbl.text = badge_tag
	tag_lbl.add_theme_font_size_override("font_size", 14)
	tag_lbl.modulate = accent
	tag_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head_row.add_child(tag_lbl)

	if max_lv > 0:
		var pips: HBoxContainer = HBoxContainer.new()
		pips.add_theme_constant_override("separation", 6)
		pips.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col_v.add_child(pips)
		for p: int in range(max_lv):
			var pip: ColorRect = ColorRect.new()
			pip.custom_minimum_size = Vector2(28.0, 6.0)
			pip.color = accent if p < cur_lv else (Color("#ffd43b") if p == cur_lv else Color(0.29, 0.24, 0.20, 0.9))
			pip.mouse_filter = Control.MOUSE_FILTER_IGNORE
			pips.add_child(pip)

	var desc_lbl: Label = Label.new()
	desc_lbl.text = sub_str
	desc_lbl.add_theme_font_size_override("font_size", 14)
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	desc_lbl.modulate = Color("#e8decb")
	desc_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col_v.add_child(desc_lbl)

	btn.offset_transform_pivot_ratio = Vector2(0.5, 0.5)
	btn.offset_transform_scale = Vector2(0.86, 0.86)
	var tw: Tween = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(btn, "offset_transform_scale", Vector2.ONE, 0.22)
	return btn

func _open_class_trial_modal() -> void:
	_trial_prompted = true
	_set_paused(true)
	for child: Node in _upgrade_box.get_children():
		child.queue_free()

	var hdr_plaque: PanelContainer = PanelContainer.new()
	hdr_plaque.custom_minimum_size = Vector2(0.0, 56.0)
	hdr_plaque.add_theme_stylebox_override("panel", UiThemeHelper.make_header_plaque_style(28.0, 10.0))
	_upgrade_box.add_child(hdr_plaque)
	var title: Label = Label.new()
	title.text = "开局职业契约 · 先选路线再升级"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 24)
	title.modulate = UiThemeHelper.TEXT_TITLE
	hdr_plaque.add_child(title)

	for d: Dictionary in classes.get_class_defs():
		var cid: String = str(d["id"])
		if cid == "infected":
			continue # V5: 隐藏职业永久不出现在开局选择栏，仅限局内达成4重高难试炼触发异变
		var col: Color = d["color"] as Color
		var stat_tag: String = str(d.get("stat_tag", ""))
		var sub: String = "%s\n%s | 主动:%s | 终极:%s" % [stat_tag, str(d["trial_desc"]), str(d["skill_name"]), str(d["ult_name"])]
		var badge_txt: String = "隐藏职业"if cid == "infected"else "锁定试炼"
		var card: Button = _build_tactical_card(
			"res://assets/ui/icon_class_%s.png" % cid,
			str(d["name"]), sub, badge_txt, col, 0, 0,
			func() -> void: _on_select_class_trial(cid)
		) as Button
		card.custom_minimum_size = Vector2(600.0, 134.0)
		_upgrade_box.add_child(card)

	# 最底部展示隐藏职业神秘线索卡（开发者全解锁或已达成时可直接点击异变）
	var inf_open: bool = SaveManager.is_infected_accessible()
	var mystery_card: Button = _build_tactical_card(
		"res://assets/ui/icon_class_infected.png",
		"零号感染者 · 禁忌档案 #00" if inf_open else "??? · 禁忌档案 #00",
		"已解除深渊封印：点击立即异变为隐藏职业【零号感染者】。" if inf_open else "于绝境之中拒绝救赎，任由理智在血潮里数度崩坏、踏碎巨兽骸骨者——母巢将呼唤你的真名。",
		"隐藏职业" if inf_open else "深渊封印", Color("#ff2e63") if inf_open else Color("#7c8794"), 0, 0,
		func() -> void:
			if SaveManager.is_infected_accessible():
				_on_select_class_trial("infected")
	) as Button
	mystery_card.custom_minimum_size = Vector2(600.0, 134.0)
	mystery_card.disabled = not inf_open
	if not inf_open:
		mystery_card.add_theme_stylebox_override("disabled", UiThemeHelper.make_hud_narrow_panel_style(14.0, 12.0, Color(0.75, 0.70, 0.68, 1.0)))
	mystery_card.modulate = Color.WHITE
	if not inf_open:
		for icon_nd: Node in mystery_card.find_children("*", "TextureRect", true, false):
			(icon_nd as TextureRect).modulate = Color(0.65, 0.68, 0.74, 0.92)
	_upgrade_box.add_child(mystery_card)

	_upgrade_overlay.visible = true

func _on_select_class_trial(cid: String) -> void:
	if cid == "infected":
		var bp: int = classes.transform_to_infected()
		if pets != null:
			pets.apply_pet_bonuses_to_run()
			pets.apply_pet_class_weapons(cid)
		_apply_run_weapon_for_class(cid)
		_upgrade_overlay.visible = false
		_extra_picks_left = maxi(0, bp - 1)
		_open_upgrade_modal("零号感染者 · 异变基因进化", true)
		return
	classes.start_trial(cid)
	if pets != null:
		pets.apply_pet_bonuses_to_run()
		pets.apply_pet_class_weapons(cid)
	_apply_run_weapon_for_class(cid)
	player.set_class_skin(cid)
	player.is_infected_class = false
	if SaveManager.get_talent_lv("drop") >= 1 and not _airdrop_active:
		_airdrop_active = true
		_airdrop_pos = StageBiomeSystem.clamp_to_bounds(_active_biome_id, player.global_position + Vector2(130.0, -40.0), 60.0)
		_airdrop_progress = 0.0
		_airdrop_light.global_position = _airdrop_pos
		_airdrop_light.visible = true
		_hud_airdrop.visible = true
		_show_banner("开局战术空投箱已落地！踩入白嫖升级+磁铁！")
	_refresh_hud()
	if not _pending_upgrade_queue.is_empty():
		var pend_lv: int = int(_pending_upgrade_queue.pop_front())
		_open_upgrade_modal("Lv.%d 战术强化" % pend_lv)
		return
	_upgrade_overlay.visible = false
	AudioHub.set_bgm_ducked(false)
	get_tree().paused = false

func _on_player_leveled_up(new_level: int) -> void:
	if _onboarding_guide != null:
		_onboarding_guide.notify_level_up(new_level)
	var cur_cid: String = classes.active_class if classes.active_class != "" else classes.selected_trial
	_last_level_growth_text = player.apply_level_up_growth(cur_cid)
	classes.check_ultimate_unlock()
	if _upgrade_overlay != null and _upgrade_overlay.visible:
		_pending_upgrade_queue.append(new_level)
		return
	var trial_lv_req: int = 2 if not SaveManager.first_run_done else 4
	if new_level >= trial_lv_req and not _trial_prompted and classes.selected_trial == "" and classes.active_class == "":
		_pending_upgrade_queue.append(new_level)
		_open_class_trial_modal()
		return
	_open_upgrade_modal("Lv.%d 战术强化" % new_level)

func _open_upgrade_modal(header_text: String, keep_pick_state: bool = false) -> void:
	_set_paused(true)
	_cur_upgrade_header = header_text
	if not keep_pick_state:
		if _double_pick_lv_left > 0:
			_double_pick_lv_left -= 1
			_extra_picks_left = 1
		else:
			_extra_picks_left = 0
		_double_pick_bought = false
	for child: Node in _upgrade_box.get_children():
		child.queue_free()

	var title: Label = Label.new()
	title.text = header_text
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 30)
	title.modulate = Color("#ffd43b")
	_upgrade_box.add_child(title)
	if _last_level_growth_text != "" and not keep_pick_state:
		var g_lbl: Label = Label.new()
		g_lbl.text = ""+ _last_level_growth_text
		g_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		g_lbl.add_theme_font_size_override("font_size", 16)
		g_lbl.modulate = Color("#2ef292")
		_upgrade_box.add_child(g_lbl)
		_last_level_growth_text = ""

	var choices: Array[Dictionary] = []
	if weapons.mutant_mode:
		title.text = ""+ header_text.replace("战术强化", "异变基因进化")
		title.modulate = Color("#ff3b5c")
		var m_pool: Array[Dictionary] = [
			{"kind": "m_weapon", "id": "bone_whip", "name": "猩红骨鞭", "desc": "全向骨鞭高频抽击吸血+强击退", "lv5": "满级质变【深渊万触母鞭】：8条猩红巨鞭横扫+回血"},
			{"kind": "m_weapon", "id": "acid_spit", "name": "酸液腐囊", "desc": "连喷穿透强酸弹+腐蚀减速熔池", "lv5": "满级质变【黑死疫潮喷射】：7发扇形剧毒熔池"},
			{"kind": "m_weapon", "id": "blood_leech", "name": "寄生血蛭", "desc": "自动追踪钻体吸血+死亡分裂增殖", "lv5": "满级质变【猩红血噬虫群】：无限分裂+溢出转血盾"},
			{"kind": "m_weapon", "id": "bone_spike", "name": "骨刺齐射", "desc": "360°环形高速穿透骨矛高暴击", "lv5": "满级质变【千骸骨狱风暴】：16发螺旋骨矛+暴击碎骨溅射"},
			{"kind": "m_gene", "id": "gene_frenzy", "name": "异变增生", "desc": "全异变攻速+14% · Lv.3/5 弹道与触手+1", "lv5": "满级质变：攻速+70% · 全异变弹道+2"},
			{"kind": "m_gene", "id": "gene_fury", "name": "血源狂怒", "desc": "全伤害+22% · 暴击+7% · 爆伤+25%", "lv5": "满级质变：与满级骨刺融合【末日骸骨王座】全暴击"},
			{"kind": "m_gene", "id": "gene_regen", "name": "不死再生", "desc": "最大生命+35 · 每秒回血+4", "lv5": "满级质变：每秒再生+20血 · 极高生存"},
			{"kind": "m_gene", "id": "gene_plague", "name": "瘟疫扩散", "desc": "全技能范围+18% · 击杀触发血毒连锁尸爆", "lv5": "满级质变：与满级骨鞭融合【血海炼狱】持续震荡"}
		]
		var m_avail: Array[Dictionary] = []
		for opt_m: Dictionary in m_pool:
			if weapons.get_weapon_lv(str(opt_m["id"])) >= 5 or weapons.get_passive_lv(str(opt_m["id"])) >= 5:
				continue
			m_avail.append(opt_m)
		var m_cands: Array[Dictionary] = m_avail
		if keep_pick_state and m_avail.size() > 3 and not _last_offer_keys.is_empty():
			var filtered_m: Array[Dictionary] = []
			for om: Dictionary in m_avail:
				var km: String = "%s_%s" % [str(om["kind"]), str(om["id"])]
				if not _last_offer_keys.has(km):
					filtered_m.append(om)
			if filtered_m.size() >= 2:
				m_cands = filtered_m
		choices = _weighted_pick_cards(m_cands, 3, true)
		_last_offer_keys.clear()
		for cm: Dictionary in choices:
			_last_offer_keys.append("%s_%s" % [str(cm["kind"]), str(cm["id"])])
		if choices.is_empty():
			choices.append({"kind": "overcharge", "id": "mutation", "name": "血源极限进化", "desc": "全异变伤害永久 +12% · 满血+血盾 · +8000 得分", "lv5": "全异变伤害永久 +12% · 满血+血盾 · +8000 得分"})
		for ch_m: Dictionary in choices:
			var mk: String = str(ch_m["kind"])
			var mid: String = str(ch_m["id"])
			var cur_lv: int = weapons.get_weapon_lv(mid) if mk == "m_weapon" else (weapons.get_passive_lv(mid) if mk == "m_gene" else 0)
			var next_lv: int = cur_lv + 1
			var tag_s: String = "异变质变"if next_lv == 5 else ("异变武器"if mk == "m_weapon"else "异变基因")
			var sub_s: String = str(ch_m["lv5"]) if next_lv == 5 else str(ch_m["desc"])
			var mcol: Color = Color("#ff1e56") if mk == "m_weapon" else Color("#c56cf0")
			var mcard: Control = _build_tactical_card(
				"res://assets/ui/icon_class_infected.png",
				str(ch_m["name"]), sub_s, tag_s, mcol, cur_lv, 0 if mk == "overcharge" else 5,
				func() -> void: _apply_upgrade(mk, mid)
			)
			_upgrade_box.add_child(mcard)
		_upgrade_overlay.visible = true
		return
	var evo_info: Dictionary = {
		"rifle": ["加特林轨道炮", "双联穿甲+穿透轨道激光"],
		"missile": ["蜂巢追踪导弹舱", "6枚追踪火箭弹齐射爆破"],
		"saw": ["赤红等离子锯轮", "6枚等离子巨锯+甩出飞刃"],
		"arc": ["天基离子电磁炮", "7连锁电浆+旋转雷暴球"],
		"molotov": ["温压集束火箭炮", "重型火箭+分裂子母火海"],
		"frost": ["绝对零度冰晶阵", "六芒星冰晶法阵+碎冰连锁"],
		"blade": ["猩红死神双镰", "巨型双镰回旋+穿透吸血"]
	}
	for w_id_var: Variant in evo_info.keys():
		var w_id: String = str(w_id_var)
		if weapons.can_evolve_id(w_id):
			var arr: Array = evo_info[w_id] as Array
			choices.append({"kind": "evolve", "id": w_id, "name": str(arr[0]), "desc": str(arr[1]), "tag": "超武进化"})

	var pool: Array[Dictionary] = [
		{"kind": "weapon", "id": "rifle", "name": "脉冲步枪", "desc": "高射速穿透曳光弹", "lv5": "满级质变【加特林轨道炮】：穿透轨道激光+爆头殉爆"},
		{"kind": "weapon", "id": "missile", "name": "微型导弹", "desc": "自动追踪火箭弹范围爆破", "lv5": "满级质变【蜂巢追踪导弹舱】：6枚追踪导弹齐射"},
		{"kind": "weapon", "id": "saw", "name": "环绕锯片", "desc": "近身高速切割击退", "lv5": "满级质变【赤红等离子锯轮】：巨型等离子锯+甩出飞刃"},
		{"kind": "weapon", "id": "arc", "name": "高压电弧", "desc": "连锁闪电跳跃麻痹", "lv5": "满级质变【天基离子电磁炮】：粗电浆束+旋转雷暴球"},
		{"kind": "weapon", "id": "molotov", "name": "铝热燃烧弹", "desc": "范围轰炸地面火海", "lv5": "满级质变【温压集束火箭炮】：火箭轰炸+3枚子母分裂弹"},
		{"kind": "weapon", "id": "frost", "name": "液氮寒霜环", "desc": "周身冰环强力减速", "lv5": "满级质变【绝对零度冰晶阵】：六芒星冰阵+尖刺冰爆"},
		{"kind": "weapon", "id": "blade", "name": "纳米血刃", "desc": "穿透往返高速回旋", "lv5": "满级质变【猩红死神双镰】：巨型双头死神镰刃回旋"},
		{"kind": "passive", "id": "drum", "name": "穿甲弹鼓", "desc": "攻速+8% · 穿透+1", "lv5": "满级质变：每10枪释放8向脉冲弹"},
		{"kind": "passive", "id": "bearing", "name": "超频轴承", "desc": "移速+18 · 范围+8%", "lv5": "满级质变：连跑触发氮气电火滑步"},
		{"kind": "passive", "id": "capacitor", "name": "超导电容", "desc": "全局暴击率 +9%", "lv5": "满级质变：溢出暴击1:2转爆伤"},
		{"kind": "passive", "id": "napalm", "name": "凝固汽油", "desc": "全伤害+14% · 火海扩大", "lv5": "满级质变：全武器20%概率点燃"},
		{"kind": "passive", "id": "cryo", "name": "低温电池", "desc": "冷却-7% · 磁吸+35", "lv5": "满级质变：每12s生成冰霜护盾"},
		{"kind": "passive", "id": "bloodcore", "name": "血源增幅", "desc": "生命+25 · 吸血+1.5%", "lv5": "满级质变：过量吸血转猩红护盾"}
	]
	# 动态加权抽样（已持有优先升星 + 协同凑对 + 分阶段本命权重 + 至多2本命 + 刷新避重）
	var avail: Array[Dictionary] = []
	for opt: Dictionary in pool:
		var k: String = str(opt["kind"])
		var oid: String = str(opt["id"])
		if k == "weapon" and weapons.get_weapon_lv(oid) >= 5:
			continue
		if k == "passive" and weapons.get_passive_lv(oid) >= 5:
			continue
		avail.append(opt)
	for pd: Dictionary in PerkRegistry.get_available_perks(classes.active_class, weapons.perks):
		avail.append({
			"kind": "perk",
			"id": str(pd["id"]),
			"name": str(pd["name"]),
			"desc": str(pd["desc"]),
			"lv5": str(pd["desc"]),
			"max_lv": int(pd["max_lv"]),
			"icon": str(pd["icon"]),
			"color": pd["color"],
			"class_id": str(pd["class_id"])
		})
	var cands: Array[Dictionary] = avail
	if keep_pick_state and avail.size() > 3 and not _last_offer_keys.is_empty():
		var filtered: Array[Dictionary] = []
		for opt_f: Dictionary in avail:
			var kf: String = "%s_%s" % [str(opt_f["kind"]), str(opt_f["id"])]
			if not _last_offer_keys.has(kf):
				filtered.append(opt_f)
		if filtered.size() >= 2:
			cands = filtered
	var picked_list: Array[Dictionary] = _weighted_pick_cards(cands, 3 - choices.size(), false)
	for pk: Dictionary in picked_list:
		choices.append(pk)
	_last_offer_keys.clear()
	for cp: Dictionary in choices:
		_last_offer_keys.append("%s_%s" % [str(cp["kind"]), str(cp["id"])])

	if choices.is_empty():
		choices.append({"kind": "overcharge", "id": "mutation", "name": "战地应急补给", "desc": "全伤害永久 +8% · 立即满血 · +5000 得分", "lv5": "全伤害永久 +8% · 立即满血 · +5000 得分"})
	for opt: Dictionary in choices:
		var k: String = str(opt["kind"])
		var oid: String = str(opt["id"])
		var cur_lv: int = 0 if k == "overcharge" else (5 if k == "evolve" else (weapons.get_perk_lv(oid) if k == "perk" else (weapons.get_weapon_lv(oid) if k == "weapon" else weapons.get_passive_lv(oid))))
		var max_lv: int = int(opt.get("max_lv", 3)) if k == "perk" else (6 if k == "evolve" else 5)
		var is_hitting_lv5: bool = (k == "weapon" or k == "passive") and cur_lv == 4
		var pair_maxed: bool = false
		if is_hitting_lv5:
			if k == "weapon":
				pair_maxed = weapons.get_passive_lv(weapons.get_pair_passive(oid)) >= 5
			else:
				pair_maxed = weapons.get_weapon_lv(weapons.get_pair_weapon(oid)) >= 5

		var is_cls_perk: bool = k == "perk" and str(opt.get("class_id", "")) != ""
		var accent: Color = (opt.get("color", Color("#2ef292")) as Color) if k == "perk" else (Color("#ffd43b") if (k == "evolve" or pair_maxed) else (Color("#ff9f43") if is_hitting_lv5 else (Color("#29e3ff") if k == "weapon" else Color("#2ef292"))))
		var tag_str: String = ("职业专属"if is_cls_perk else "机制质变") if k == "perk"else ("超武进化"if k == "evolve"else ("激活双满级自动协同!"if pair_maxed else ("满级质变"if is_hitting_lv5 else ("试炼需求"if (classes.is_favored_card(k, oid) and classes.active_class == "") else ("本命"if classes.is_favored_card(k, oid) else ("武器"if k == "weapon"else "被动"))))))
		var desc_str: String = str(opt["lv5"]) if is_hitting_lv5 else str(opt["desc"])
		if k == "weapon":
			var pid_pair: String = weapons.get_pair_passive(oid)
			var plv_pair: int = weapons.get_passive_lv(pid_pair)
			var mark: String = ""if plv_pair > 0 else ""
			desc_str += " | %s配对:%s(%d/5)%s"% [mark, str(_PASSIVE_CN.get(pid_pair, pid_pair)), plv_pair, str(_SYNERGY_CN.get(oid, ""))]
		elif k == "passive":
			var wid_pair: String = weapons.get_pair_weapon(oid)
			var wlv_pair: int = weapons.get_weapon_lv(wid_pair)
			var mark2: String = ""if wlv_pair > 0 else ""
			desc_str += " | %s配对:%s(%d/5)%s"% [mark2, str(_WEAPON_CN.get(wid_pair, wid_pair)), wlv_pair, str(_SYNERGY_CN.get(wid_pair, ""))]

		var icon_p: String = str(opt.get("icon", "")) if k == "perk" else ("res://assets/ui/icon_%s.png" % oid)
		var card: Control = _build_tactical_card(
			icon_p,
			str(opt["name"]), desc_str, tag_str, accent, cur_lv, max_lv,
			func() -> void: _apply_upgrade(k, oid)
		)
		_upgrade_box.add_child(card)

	# 局内黑市消费栏：废料刷新 & 贪婪双拿
	var bm_row: HBoxContainer = HBoxContainer.new()
	bm_row.alignment = BoxContainer.ALIGNMENT_CENTER
	bm_row.add_theme_constant_override("separation", 14)
	_upgrade_box.add_child(bm_row)

	var reroll_cost: int = SaveManager.get_reroll_coin_cost()
	var rr_btn: Button = Button.new()
	rr_btn.custom_minimum_size = Vector2(260.0, 46.0)
	rr_btn.add_theme_font_size_override("font_size", 16)
	if _free_rerolls > 0:
		rr_btn.text = "刷新卡池 (免费剩 %d)"% _free_rerolls
	else:
		rr_btn.text = "刷新卡池 (%d 废土币)"% reroll_cost
	var can_rr: bool = _free_rerolls > 0 or SaveManager.scrap_coins >= reroll_cost
	UiThemeHelper.apply_steel_button(rr_btn, 14.0, 8.0, Color(1.02, 0.96, 1.10, 1.0) if can_rr else Color(0.62, 0.66, 0.72, 1.0), UiThemeHelper.UI_TEXT_STEEL if can_rr else UiThemeHelper.UI_TEXT_STEEL_DIM)
	rr_btn.disabled = not can_rr
	rr_btn.pressed.connect(_on_reroll_cards_pressed)
	bm_row.add_child(rr_btn)

	var dp_btn: Button = Button.new()
	dp_btn.custom_minimum_size = Vector2(260.0, 46.0)
	dp_btn.add_theme_font_size_override("font_size", 16)
	dp_btn.text = "已激活双拿 (可再选)"if _double_pick_bought else "贪婪双拿 (80 废土币)"
	var can_dp: bool = (not _double_pick_bought) and SaveManager.scrap_coins >= 80
	UiThemeHelper.apply_steel_button(dp_btn, 14.0, 8.0, Color(1.08, 1.04, 0.92, 1.0) if (can_dp or _double_pick_bought) else Color(0.62, 0.66, 0.72, 1.0), UiThemeHelper.UI_TEXT_STEEL if (can_dp or _double_pick_bought) else UiThemeHelper.UI_TEXT_STEEL_DIM)
	dp_btn.disabled = not can_dp
	dp_btn.pressed.connect(_on_double_pick_pressed)
	bm_row.add_child(dp_btn)

	_upgrade_overlay.visible = true

func _on_reroll_cards_pressed() -> void:
	if _free_rerolls > 0:
		_free_rerolls -= 1
		AudioHub.play("xp", -6.0, 0.05, 50)
		_open_upgrade_modal(_cur_upgrade_header, true)
	else:
		var cost: int = SaveManager.get_reroll_coin_cost()
		if SaveManager.spend_coins(cost):
			AudioHub.play("xp", -6.0, 0.05, 50)
			_open_upgrade_modal(_cur_upgrade_header, true)

func _on_double_pick_pressed() -> void:
	if _double_pick_bought:
		return
	if SaveManager.spend_coins(80):
		_double_pick_bought = true
		_extra_picks_left += 1
		AudioHub.play("evolve", -5.0, 0.04, 80)
		_open_upgrade_modal(_cur_upgrade_header + " · 双拿激活!", true)

func _apply_upgrade(kind: String, opt_id: String) -> void:
	if kind == "overcharge":
		player.damage_mult += 0.08
		player.heal(player.max_hp)
		_run_score += 5000
	elif kind == "m_weapon" or kind == "m_gene":
		weapons.upgrade_mutant_skill(kind, opt_id)
	elif kind == "evolve":
		weapons.evolve_weapon(opt_id)
	elif kind == "perk":
		weapons.upgrade_perk(opt_id)
		if opt_id == "mech_perma_turret":
			classes.sync_mech_perma_turrets()
		elif opt_id == "uni_momentum":
			player.move_speed = minf(420.0, player.move_speed + 14.0)
	elif kind == "weapon":
		weapons.upgrade_weapon(opt_id)
	elif kind == "passive":
		weapons.upgrade_passive(opt_id)
		if opt_id == "bearing":
			player.move_speed += 18.0
		elif opt_id == "cryo":
			pickups.pickup_radius += 35.0
		elif opt_id == "bloodcore":
			player.max_hp += 25.0
			player.heal(25.0)
			player.lifesteal_ratio += 0.015
	classes.on_card_upgraded()
	_sync_player_held_weapon()
	AudioHub.play("xp", -6.0, 0.05, 60)
	_refresh_hud()
	if _extra_picks_left > 0:
		_extra_picks_left -= 1
		_open_upgrade_modal("贪婪双拿 · 再选 1 张", true)
	elif not _pending_upgrade_queue.is_empty():
		var next_lv: int = int(_pending_upgrade_queue.pop_front())
		_open_upgrade_modal("Lv.%d 战术强化" % next_lv)
	else:
		_upgrade_overlay.visible = false
		get_tree().paused = false
		_save_mid_run_snapshot()

func _step_airdrop(delta: float) -> void:
	if not _airdrop_active:
		_airdrop_cd -= delta
		if _airdrop_cd <= 0.0:
			_airdrop_active = true
			_airdrop_progress = 0.0
			var ang: float = randf() * TAU
			_airdrop_pos = StageBiomeSystem.clamp_to_bounds(_active_biome_id, player.global_position + Vector2.from_angle(ang) * randf_range(380.0, 520.0), 60.0)
			_airdrop_light.global_position = _airdrop_pos
			_airdrop_light.visible = true
			_show_banner("空投降落！追踪绿色信标")
	else:
		_airdrop_pos = StageBiomeSystem.clamp_to_bounds(_active_biome_id, _airdrop_pos, 60.0)
		if _airdrop_light != null:
			_airdrop_light.global_position = _airdrop_pos
		var dist: float = player.global_position.distance_to(_airdrop_pos)
		var dir: Vector2 = (_airdrop_pos - player.global_position).normalized()
		var arrow: String = "→"
		if absf(dir.x) > absf(dir.y):
			arrow = "→" if dir.x > 0.0 else "←"
		else:
			arrow = "↓" if dir.y > 0.0 else "↑"
		_hud_airdrop.text = "空投 %s %dm" % [arrow, int(dist / 10.0)]
		_hud_airdrop.visible = true
		if dist < 82.0:
			_airdrop_progress += delta
			if _airdrop_progress >= 1.8:
				_airdrop_active = false
				_airdrop_cd = maxf(18.0, 58.0 - float(SaveManager.get_talent_lv("drop")) * 5.0)
				_airdrop_light.visible = false
				_hud_airdrop.visible = false
				if _airdrop_edge_btn != null:
					_airdrop_edge_btn.visible = false
				AudioHub.play("evolve", -5.0, 0.02, 120)
				player.heal(player.max_hp)
				pickups.trigger_global_magnet()
				vfx.spawn_ring(_airdrop_pos, 220.0, Color("#2ef292"), 0.45)
				_open_upgrade_modal("空投补给 · 免费升阶")

func _on_player_revived(remaining: int) -> void:
	spawner.hit_area(player.global_position, 320.0, 120.0, 420.0, Color("#2ef292"), false, false, true, true)
	vfx.spawn_ring(player.global_position, 320.0, Color("#2ef292"), 0.55)
	vfx.add_trauma(0.58, true)
	_show_banner("急救除颤触发！原地复活！(剩余 %d 次)" % remaining)

func _on_player_died() -> void:
	if not _run_started:
		return
	_finish_run(false)

func _finish_run(victory: bool) -> void:
	if not _run_started:
		return
	_run_started = false
	_dismiss_chapter_briefing(false)
	_hide_radio_toast()
	SaveManager.clear_mid_run()
	if _onboarding_guide != null:
		_onboarding_guide.stop_guide()
	if biome_hazards != null:
		biome_hazards.stop_hazards()
	if tactical_events != null:
		tactical_events.stop_events()
	if _killstreak_badge != null:
		_killstreak_badge.reset_badge()
	if _boss_hud != null:
		_boss_hud.hide_boss()
		_relayout_row4_notices()
	if player != null:
		player.biome_overcharge_active = false
	AudioHub.set_boss_bgm(false)
	AudioHub.set_bgm_ducked(true)
	if _callin_btn != null:
		_callin_btn.visible = false
	_set_paused(true)
	var secs_total: int = int(spawner.elapsed_sec)
	var diff_id: String = spawner.difficulty_id
	var d_def: Dictionary = ZombieSpawner.get_diff_def(diff_id)
	SaveManager.record_bounty_progress({
		"kills": player.kills,
		"boss_kills": _boss_kills_run,
		"best_run_sec": secs_total,
		"evolutions": _run_evolutions,
		"synergies": _run_synergies,
		"affix_runs": 1 if (SaveManager.active_affixes.size() >= 2 and secs_total >= 120) else 0
	})
	var rec: Dictionary = SaveManager.record_run(secs_total, player.kills, victory, diff_id, _run_score, spawner.endless_loop)
	var earned: int = int(rec["coins"])
	var is_new: bool = bool(rec["is_new_record"])
	var best_sc: int = int(rec["best_score"])
	var mins: int = int(secs_total / 60)
	var secs: int = secs_total % 60
	_result_title.text = "隔离区肃清！" if victory else ("无尽征程定格！" if spawner.is_endless else "隔离区失守")
	_result_title.modulate = Color("#2ef292") if victory else (Color("#c56cf0") if spawner.is_endless else Color("#ff3358"))
	var cls_txt: String = _class_badge_name if _class_badge_name != "" else "幸存者"
	var mode_lbl: String = str(d_def["name"]) + (("·周目%d" % spawner.endless_loop) if spawner.is_endless else "")
	var rec_tag: String = " 新纪录!"if is_new else (" (最高 %d)"% best_sc)
	var goal_line: String = SaveManager.get_next_goal_text()
	var coach_line: String = ""
	if not victory and not spawner.is_endless:
		var gap_txt: String = ""
		if spawner.active_boss != null and spawner.active_boss.active:
			var hp_pct: int = maxi(1, int(ceilf(spawner.active_boss.hp / maxf(1.0, spawner.active_boss.max_hp) * 100.0)))
			gap_txt = "差一点！%s 仅剩 %d%% 血量" % [spawner.active_boss.display_name, hp_pct]
		else:
			var final_t: int = int(990.0 * spawner.time_scale)
			var rem_s: int = maxi(0, final_t - secs_total)
			gap_txt = "距最终Boss登场还差 %02d:%02d（当前 Lv.%d）" % [int(rem_s / 60), rem_s % 60, player.level]
		var tip_txt: String = ""
		if classes.active_class == "":
			tip_txt = "建议：优先集中升满本命卡，在 6 分钟前后完成转职形成体系"
		elif not classes.ult_unlocked:
			tip_txt = "建议：升至 Lv.16 并将双本命武器满级配对联动，解锁终极清屏技"
		else:
			tip_txt = "建议：持续走位规避酸液炮击，留大招应对 Boss 狂暴与精英双刷"
		coach_line = "\n "+ gap_txt + "\n "+ tip_txt
	var extra_lines: String = coach_line
	if goal_line != "":
		extra_lines += "\n" + goal_line
	var streak_tag: String = ("| 最高连杀: %d"% killstreak.max_streak_run) if (killstreak != null and killstreak.max_streak_run >= 10) else ""
	var aff_mods_fin: Dictionary = SaveManager.get_active_affix_mods()
	var aff_cnt_fin: int = int(aff_mods_fin.get("count", 0))
	var affix_tag: String = ("| 词缀×%.2f"% float(aff_mods_fin.get("coin_mult", 1.0))) if aff_cnt_fin > 0 else ""
	var b_claim_fin: int = int(SaveManager.get_bounty_summary().get("claimable", 0))
	if b_claim_fin > 0:
		extra_lines += "\n 今日悬赏有 %d 项可领奖！返回主界面领取废土币"% b_claim_fin
	if victory:
		var st_res: Dictionary = SaveManager.mark_stage_cleared(_active_biome_id)
		if bool(st_res.get("is_first_clear", false)):
			var fc_coins: int = int(st_res.get("bonus_coins", 0))
			extra_lines += "\n 首通章节奖励：+%d 废土币！"% fc_coins
			var next_ch: String = str(st_res.get("unlocked_next", ""))
			if next_ch != "":
				var next_b: Dictionary = StageBiomeSystem.get_biome(next_ch)
				extra_lines += "\n 已解锁新章节：%s·%s"% [str(next_b.get("chapter_tag", "")), str(next_b.get("name", next_ch))]
		if _active_biome_id == "zero_hive":
			var fin_cls: String = classes.active_class if classes.active_class != "" else "bio"
			if fin_cls == "infected":
				extra_lines += "\n 零号母体双真结局已开启：请在下方选择你的最终归宿！"
				_show_infected_ending_picker()
			else:
				var end_id: String = CampaignNarrative.resolve_ending_id_for_class(fin_cls)
				var end_def: Dictionary = CampaignNarrative.get_ending_def(end_id)
				SaveManager.unlock_ending(end_id)
				extra_lines += "\n 结局【%s】：%s"% [str(end_def.get("title", "")), str(end_def.get("epilogue", ""))]
				_hide_infected_ending_picker()
		else:
			_hide_infected_ending_picker()
	else:
		_hide_infected_ending_picker()
	_result_summary.text = "[%s] %s | ⏱ %02d:%02d %d%s%s\n 本局得分: %d%s | +%d 废土币%s"% [mode_lbl, cls_txt, mins, secs, player.kills, streak_tag, affix_tag, _run_score, rec_tag, earned, extra_lines]
	if _result_dps_panel != null and weapons != null:
		_result_dps_panel.populate(weapons.get_weapon_dmg_breakdown(4))
	if _result_panel != null:
		var vp_w: float = get_viewport_rect().size.x
		if vp_w > 0.0:
			_result_panel.custom_minimum_size.x = minf(620.0, maxf(280.0, vp_w - 36.0))
	_result_overlay.visible = true

func _on_retry_pressed() -> void:
	_play_exit_to_menu_animation(false)

func _animate_modal_in(panel: Control) -> void:
	if panel == null:
		return
	if panel.has_meta("_modal_tween"):
		var old_tw: Tween = panel.get_meta("_modal_tween") as Tween
		if old_tw != null and old_tw.is_valid():
			old_tw.kill()
	panel.modulate.a = 0.0
	panel.pivot_offset = panel.size * 0.5
	panel.scale = Vector2(0.92, 0.92)
	var tw: Tween = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).set_parallel(true)
	panel.set_meta("_modal_tween", tw)
	tw.tween_property(panel, "modulate:a", 1.0, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(panel, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _open_pause_modal() -> void:
	if _pause_overlay == null or _exit_anim_playing or not _run_started:
		return
	if (_result_overlay != null and _result_overlay.visible) or (_upgrade_overlay != null and _upgrade_overlay.visible) or (_infected_modal != null and _infected_modal.visible):
		return
	AudioHub.set_bgm_ducked(true)
	AudioHub.play("xp", -8.0, 0.04, 60)
	_set_paused(true)
	var secs: int = int(spawner.elapsed_sec) if spawner != null else 0
	var d_name: String = str(ZombieSpawner.get_diff_def(SaveManager.selected_difficulty)["name"])
	var kl: int = player.kills if player != null else 0
	var lv: int = player.level if player != null else 1
	_pause_stats_lbl.text = "%s | ⏱ %02d:%02d | Lv.%d | %d"% [d_name, int(secs / 60), secs % 60, lv, kl]
	if _pause_dev_btn != null:
		_pause_dev_btn.visible = SaveManager.dev_mode_enabled or SaveManager.dev_unlock_all or SaveManager.dev_god_mode or OS.is_debug_build() or OS.get_environment("DZ_DEV_MODE") == "1"
	_pause_main_box.visible = true
	_pause_confirm_box.visible = false
	_pause_overlay.visible = true
	_animate_modal_in(_pause_panel)

func _close_pause_modal() -> void:
	if _pause_overlay == null:
		return
	_pause_overlay.visible = false
	AudioHub.set_bgm_ducked(false)
	AudioHub.play("xp", -9.0, 0.04, 60)
	get_tree().paused = false

func _play_exit_to_menu_animation(settle_progress: bool = false) -> void:
	if _exit_anim_playing:
		return
	_exit_anim_playing = true
	var earned_coins: int = 0
	if settle_progress and _run_started and player != null and spawner != null:
		var secs_total: int = int(spawner.elapsed_sec)
		var rec: Dictionary = SaveManager.record_run(secs_total, player.kills, false, spawner.difficulty_id, _run_score, spawner.endless_loop)
		earned_coins = int(rec.get("coins", 0))
	SaveManager.clear_mid_run()
	if _onboarding_guide != null:
		_onboarding_guide.stop_guide()
	SaveManager.equipped_chip = ""
	AudioHub.set_boss_bgm(false)
	AudioHub.set_bgm_ducked(true)
	AudioHub.play("weakness", -6.0, 0.04, 120)
	if _result_overlay != null:
		_result_overlay.visible = false
	if _pause_overlay != null:
		_pause_overlay.visible = false
	if _hud_pause_btn != null:
		_hud_pause_btn.visible = false
	if _hud_codex_btn != null:
		_hud_codex_btn.visible = false
	if _callin_btn != null:
		_callin_btn.visible = false
	_set_paused(true)
	Engine.time_scale = 1.0

	for c: Node in _exit_anim_overlay.get_children():
		c.queue_free()
	_exit_anim_overlay.color = Color(0.05, 0.04, 0.03, 0.0)
	_exit_anim_overlay.visible = true

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_exit_anim_overlay.add_child(center)

	var card: PanelContainer = PanelContainer.new()
	card.custom_minimum_size = Vector2(480.0, 0.0)
	UiThemeHelper.apply_steel_panel(card, 32.0, 26.0, Color(0.92, 0.96, 1.0, 0.98))
	card.modulate.a = 0.0
	card.scale = Vector2(0.88, 0.88)
	center.add_child(card)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	card.add_child(vb)

	var t_lbl: Label = Label.new()
	t_lbl.text = "正在撤离隔离区..." if settle_progress else "正在返回战术营地..."
	t_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t_lbl.add_theme_font_size_override("font_size", 24)
	UiThemeHelper.apply_etched_label(t_lbl, false, 3)
	vb.add_child(t_lbl)

	var s_lbl: Label = Label.new()
	s_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	s_lbl.add_theme_font_size_override("font_size", 15)
	s_lbl.modulate = UiThemeHelper.UI_TEXT_STEEL if earned_coins > 0 else UiThemeHelper.UI_TEXT_STEEL_DIM
	s_lbl.text = ("本次撤离带回 +%d 废土币" % earned_coins) if earned_coins > 0 else "正在同步档案并重整装备..."
	vb.add_child(s_lbl)

	var bar_bg: ColorRect = ColorRect.new()
	bar_bg.custom_minimum_size = Vector2(416.0, 10.0)
	bar_bg.color = Color(0.11, 0.09, 0.07, 0.96)
	vb.add_child(bar_bg)

	var bar_fill: ColorRect = ColorRect.new()
	bar_fill.color = Color("#8fb2cc")
	bar_fill.position = Vector2.ZERO
	bar_fill.size = Vector2(0.0, 10.0)
	bar_bg.add_child(bar_fill)

	var tw: Tween = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(_exit_anim_overlay, "color:a", 0.94, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(card, "modulate:a", 1.0, 0.26)
	tw.parallel().tween_property(card, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(bar_fill, "size:x", 416.0, 0.56).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(card, "modulate:a", 0.0, 0.18)
	tw.parallel().tween_property(_exit_anim_overlay, "color:a", 1.0, 0.18)
	tw.tween_callback(func() -> void:
		get_tree().paused = false
		Engine.time_scale = 1.0
		get_tree().reload_current_scene()
	)

func _refresh_hud() -> void:
	if player == null or spawner == null or _badges == null:
		return
	var mins: int = int(spawner.elapsed_sec / 60.0)
	var secs: int = int(spawner.elapsed_sec) % 60
	var hp_r: float = clampf(player.hp / maxf(1.0, player.max_hp), 0.0, 1.0)
	var sh_r: float = clampf(player.blood_shield / maxf(1.0, player.max_hp * 0.40), 0.0, 1.0)
	var xp_r: float = clampf(float(player.xp) / maxf(1.0, float(player.xp_to_next)), 0.0, 1.0)
	_badges.update_state(
		hp_r, int(player.hp), sh_r, player.has_frost_shield, player.infection / 100.0, (player.post_rampage_weak_timer > 0.0 and not player.is_infected_class),
		xp_r, player.level, "%02d:%02d" % [mins, secs], player.kills, weapons.get_synergy_counts(),
		_class_theme_color, _class_badge_name,
		str(_run_score), ("无尽 L%d" % spawner.endless_loop) if spawner.is_endless else str(ZombieSpawner.get_diff_def(spawner.difficulty_id)["name"]), (Color("#29e3ff") if spawner.endless_loop <= 1 else (Color("#ffa94d") if spawner.endless_loop == 2 else Color("#ff4f5e"))) if spawner.is_endless else UiThemeHelper.UI_TEXT_STEEL_DIM
	)

	if classes.active_class != "":
		var d: Dictionary = classes.get_def(classes.active_class)
		if classes.skill_cd > 0.0:
			_skill_btn.text = "%s\n%.1fs" % [str(d["skill_name"]), classes.skill_cd]
			_skill_btn.modulate = Color(0.55, 0.58, 0.65, 0.85)
		else:
			var is_mob: bool = OS.has_feature("mobile") or OS.has_feature("android") or OS.has_feature("ios")
			_skill_btn.text = "%s\n%s" % [str(d["skill_name"]), "就绪" if is_mob else "[Space]"]
			_skill_btn.modulate = Color.WHITE
		if classes.ult_unlocked:
			if classes.ult_cd > 0.0:
				_ult_btn.text = "%s\n%.1fs" % [str(d["ult_name"]), classes.ult_cd]
				_ult_btn.modulate = Color(0.55, 0.58, 0.65, 0.85)
			else:
				var is_mob2: bool = OS.has_feature("mobile") or OS.has_feature("android") or OS.has_feature("ios")
				_ult_btn.text = "%s\n%s"% [str(d["ult_name"]), "释放"if is_mob2 else "[E]"]
				_ult_btn.modulate = Color("#ffd43b")
		else:
			var wl: Array = d["weapons"] as Array
			var w1_id: String = str(wl[0])
			var w2_id: String = str(wl[1])
			var lv1: int = weapons.get_weapon_lv(w1_id)
			var lv2: int = weapons.get_weapon_lv(w2_id)
			_ult_btn.visible = true
			_ult_btn.text = "%s\n%s%d %s%d"% [str(d["ult_name"]), str(_WEAPON_SHORT.get(w1_id, w1_id)), lv1, str(_WEAPON_SHORT.get(w2_id, w2_id)), lv2]
			_ult_btn.modulate = Color(0.68, 0.72, 0.80, 0.88)
			_trial_panel.visible = true
			_trial_label.text = "终极[%s]：Lv.%d/16 · %s %d/5 · %s %d/5" % [str(d["ult_name"]), player.level, str(_WEAPON_CN.get(w1_id, w1_id)), lv1, str(_WEAPON_CN.get(w2_id, w2_id)), lv2]
			_trial_label.modulate = Color("#ffd43b")
			_trial_bar.color = Color("#ffd43b")
			var track_ctrl2: Control = _trial_bar.get_parent() as Control
			var track_w2: float = track_ctrl2.size.x if (track_ctrl2 != null and track_ctrl2.size.x > 0.0) else maxf(80.0, _trial_panel.size.x - 16.0)
			_trial_bar.size.x = track_w2 * clampf(float(lv1 + lv2) / 10.0, 0.0, 1.0)

	if _boss_hud != null:
		if spawner.active_boss != null and is_instance_valid(spawner.active_boss) and spawner.active_boss.active and spawner.active_boss.hp > 0.0:
			var b: ZombieUnit = spawner.active_boss
			if not _boss_hud.visible:
				var btag: String = "中期 Boss · " if b.is_mid_boss else "关底 Boss · "
				_boss_hud.show_boss(btag + b.display_name, b.max_hp)
				_wire_boss_signals(b)
				_relayout_row4_notices()
			_boss_hud.update_boss(b.hp, b.max_hp, b.get_boss_phase(), b.get_boss_shield_ratio(), b.is_boss_staggered(), b._enraged)
			_boss_hud.update_boss_telegraph(b.get_telegraph_ratio(), b.get_telegraph_label())
			var sb_unit: ZombieUnit = spawner.secondary_boss
			if sb_unit != null and is_instance_valid(sb_unit) and sb_unit.active:
				_boss_hud.update_secondary_boss(true, sb_unit.display_name, sb_unit.hp, sb_unit.max_hp, sb_unit.get_boss_shield_ratio())
			else:
				_boss_hud.update_secondary_boss(false, "", 0.0, 1.0, 0.0)
		else:
			if _boss_hud.visible:
				_boss_hud.hide_boss()
				_relayout_row4_notices()

func _process(delta: float) -> void:
	if get_tree().paused:
		return
	if not _run_started:
		return
	if camera != null and _road_bg != null:
		var cam_pos: Vector2 = camera.get_screen_center_position()
		var step: float = maxf(64.0, _biome_ground_tile_sz)
		_road_bg.global_position = Vector2(
			floorf(cam_pos.x / step) * step,
			floorf(cam_pos.y / step) * step
		)
		if _biome_edges_root != null:
			if _active_biome_id == "highway" or _active_biome_id == "city_tide" or _active_biome_id == "titan_wall":
				_biome_edges_root.global_position = Vector2(0.0, floorf(cam_pos.y / 1024.0) * 1024.0)
			else:
				_biome_edges_root.global_position = Vector2.ZERO

	var ef: Control = _overdrive_tint.get_meta("edge_frame", null) as Control if _overdrive_tint != null else null
	if ef != null:
		if player != null and player.antibody_surge_timer > 0.0:
			var pulse: float = 0.35 + absf(sin(Time.get_ticks_msec() * 0.010)) * 0.22
			ef.modulate = Color(0.16, 0.92, 1.0, pulse)
		elif player != null and not player.is_infected_class and player.post_rampage_weak_timer > 0.0:
			ef.modulate = Color(0.55, 0.45, 0.85, 0.48)
		elif player != null and not player.is_infected_class and player.infection >= 80.0:
			ef.modulate = Color(0.75, 0.22, 0.72, 0.45)
		elif player != null and not player.is_infected_class and player.infection >= 50.0:
			ef.modulate = Color(0.62, 0.24, 0.68, 0.24)
		else:
			ef.modulate.a = lerpf(ef.modulate.a, 0.0, minf(1.0, delta * 6.0))

	if _run_started and player != null and not player.is_infected_class:
		if not _hint_inf50_shown and player.infection >= 50.0:
			_hint_inf50_shown = true
			_show_banner("感染过半！满100%将陷入虚弱，顺着青色箭头去捡【血清】")
		elif not _hint_serum_shown and pickups != null and pickups.count_kind("serum") > 0:
			_hint_serum_shown = true
			_show_banner("抗毒血清已投放！高感染时拾取可触发【抗体亢奋】爆发")
	if _combo_timer > 0.0:
		_combo_timer -= delta
		if _combo_timer <= 0.0:
			_combo = 0
			_hud_combo.visible = false
	if _banner_timer > 0.0:
		_banner_timer -= delta
		if _banner_timer <= 0.0:
			_hud_banner.visible = false
			_relayout_row4_notices()

	_score_sec_accum += delta
	if _score_sec_accum >= 1.0:
		_score_sec_accum -= 1.0
		_run_score += int(roundf(5.0 * spawner.get_current_score_mult()))
	_mid_run_save_timer += delta
	if _mid_run_save_timer >= 25.0:
		_mid_run_save_timer = 0.0
		_save_mid_run_snapshot()
	_step_airdrop(delta)
	if not player.is_infected_class and (player.infection >= 35.0 or player.post_rampage_weak_timer > 0.0):
		_serum_cd -= delta
		if _serum_cd <= 0.0:
			_serum_cd = 8.0 if (player.post_rampage_weak_timer > 0.0 or player.infection >= 80.0) else 12.0
			if pickups.count_kind("serum") < 3:
				var spos: Vector2 = StageBiomeSystem.clamp_to_bounds(_active_biome_id, player.global_position + Vector2.from_angle(randf() * TAU) * randf_range(170.0, 270.0), 56.0)
				pickups.spawn_serum(spos)
				_show_banner("附近掉落【抗毒血清】！拾取可降 40% 感染并清除虚弱")
	_update_serum_edge_indicator()
	_refresh_hud()
	queue_redraw()

func _draw() -> void:

	if _airdrop_active:
		_update_airdrop_edge_indicator()
		var ratio: float = clampf(_airdrop_progress / 1.8, 0.0, 1.0)
		draw_circle(_airdrop_pos, 64.0, Color(0.18, 0.95, 0.57, 0.16))
		draw_arc(_airdrop_pos, 64.0, -PI * 0.5, -PI * 0.5 + TAU * maxf(0.08, ratio), 28, Color("#2ef292"), 5.0)
		# 贯穿屏幕的绿色信标光柱，远距离也能一眼发现
		draw_rect(Rect2(_airdrop_pos.x - 14.0, _airdrop_pos.y - 900.0, 28.0, 900.0), Color(0.18, 0.95, 0.57, 0.16), true)
		draw_rect(Rect2(_airdrop_pos.x - 4.0, _airdrop_pos.y - 900.0, 8.0, 900.0), Color(0.45, 1.0, 0.72, 0.42), true)
		if _tex_airdrop != null:
			draw_texture_rect(_tex_airdrop, Rect2(_airdrop_pos - Vector2(38.0, 38.0), Vector2(76.0, 76.0)), false)


const _WEAPON_CN: Dictionary = {
	"rifle": "脉冲步枪", "missile": "微型导弹", "saw": "高频圆锯", "arc": "链式电弧",
	"molotov": "燃烧弹", "frost": "霜冻新星", "blade": "血刃回旋镖", "bone_whip": "猩红骨鞭", "acid_spit": "酸液喷射", "blood_leech": "血噬虫群", "bone_spike": "骨刺齐射"
}
const _WEAPON_SHORT: Dictionary = {
	"rifle": "步枪", "missile": "导弹", "saw": "圆锯", "arc": "电弧",
	"molotov": "燃烧", "frost": "霜冻", "blade": "血刃", "bone_whip": "骨鞭", "acid_spit": "酸液", "blood_leech": "血虫", "bone_spike": "骨刺"
}
const _PASSIVE_CN: Dictionary = {
	"drum": "穿甲弹鼓", "bearing": "超频轴承", "capacitor": "超导电容",
	"napalm": "凝固汽油", "cryo": "低温电池", "bloodcore": "血源增幅"
}
const _SYNERGY_CN: Dictionary = {
	"rifle": "饱和火力网", "missile": "饱和导弹雨", "saw": "烈焰切割轨", "arc": "超导雷暴核",
	"molotov": "全图引燃链", "frost": "极寒反制场", "blade": "血盾狂刃"
}

func handle_global_unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause_game", false):
		if _exit_anim_playing:
			return
		if _privacy_overlay != null and _privacy_overlay.visible:
			_close_privacy_modal()
		elif _settings_overlay != null and _settings_overlay.visible:
			_settings_overlay.visible = false
		elif _mode_select_overlay != null and _mode_select_overlay.visible:
			_mode_select_overlay.visible = false
		elif _chip_modal_overlay != null and _chip_modal_overlay.visible:
			_chip_modal_overlay.visible = false
		elif _bounty_modal != null and _bounty_modal.is_modal_open():
			_bounty_modal.close_modal()
		elif _milestones_overlay != null and _milestones_overlay.visible:
			_milestones_overlay.visible = false
			_refresh_talent_menu()
		elif _pet_shop_overlay != null and _pet_shop_overlay.visible:
			_pet_shop_overlay.visible = false
			_refresh_talent_menu()
		elif _infected_modal != null and _infected_modal.visible:
			pass
		elif _callin_overlay != null and _callin_overlay.visible:
			_callin_overlay.queue_free()
			_callin_overlay = null
			AudioHub.set_bgm_ducked(false)
			get_tree().paused = false
		elif _pause_overlay != null and _pause_overlay.visible:
			if _pause_confirm_box.visible:
				_pause_confirm_box.visible = false
				_pause_main_box.visible = true
			else:
				_close_pause_modal()
		elif _codex_overlay != null and _codex_overlay.visible:
			_close_codex_modal()
		elif _run_started and not _upgrade_overlay.visible and not _result_overlay.visible:
			_open_pause_modal()
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey:
		var kev: InputEventKey = event as InputEventKey
		if kev.pressed and not kev.echo:
			if kev.keycode == KEY_TAB:
				if _codex_overlay != null and _codex_overlay.visible:
					_close_codex_modal()
				elif not _upgrade_overlay.visible and not _result_overlay.visible:
					_open_codex_modal()
				return
	if _run_started and not get_tree().paused and not _upgrade_overlay.visible and not _result_overlay.visible:
		if _codex_overlay != null and _codex_overlay.visible:
			return
		if _callin_overlay != null and _callin_overlay.visible:
			return
		if event.is_action_pressed(&"class_skill", false):
			if classes.trigger_active_skill() and _onboarding_guide != null:
				_onboarding_guide.notify_serum_or_skill()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed(&"class_ultimate", false):
			_on_ult_btn_pressed()
			get_viewport().set_input_as_handled()

func _on_ult_btn_pressed() -> void:
	if classes.ult_unlocked:
		classes.trigger_ultimate()
	elif classes.active_class != "":
		var d: Dictionary = classes.get_def(classes.active_class)
		var wl: Array = d["weapons"] as Array
		var w1: String = str(_WEAPON_CN.get(str(wl[0]), str(wl[0])))
		var w2: String = str(_WEAPON_CN.get(str(wl[1]), str(wl[1])))
		_show_banner("需【%s】与【%s】均达 Lv.5 且激活至少 1 项双满协同解锁终极大招！" % [w1, w2])

func _open_codex_modal() -> void:
	if _codex_overlay == null:
		return
	if _codex_overlay.visible or _exit_anim_playing or (_upgrade_overlay != null and _upgrade_overlay.visible) or (_infected_modal != null and _infected_modal.visible):
		return
	if (_result_overlay != null and _result_overlay.visible) or (_callin_overlay != null and _callin_overlay.visible):
		return
	AudioHub.set_bgm_ducked(true)
	_codex_prev_paused = get_tree().paused
	_set_paused(true)
	_rebuild_codex_modal_content()
	_codex_overlay.visible = true

func _rebuild_codex_modal_content() -> void:
	if _codex_box == null:
		return
	for child: Node in _codex_box.get_children():
		child.queue_free()

	var hdr: Label = Label.new()
	hdr.text = "构筑合成蓝图"
	hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hdr.add_theme_font_size_override("font_size", 26)
	hdr.modulate = UiThemeHelper.TEXT_TITLE
	_codex_box.add_child(hdr)

	var tab_row: HBoxContainer = HBoxContainer.new()
	tab_row.alignment = BoxContainer.ALIGNMENT_CENTER
	tab_row.add_theme_constant_override("separation", 10)
	var tabs: Array[Array] = [
		["recipes", "合成配方"],
		["synergy", "终极与羁绊"],
		["lore", "档案与结局"],
	]
	for td: Array in tabs:
		var tid: String = str(td[0])
		var tname: String = str(td[1])
		var is_sel: bool = (_codex_tab_id == tid)
		var tb: Button = Button.new()
		tb.name = "CodexTab_" + tid
		tb.text = tname
		tb.focus_mode = Control.FOCUS_NONE
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tb.custom_minimum_size = Vector2(0.0, 50.0)
		tb.add_theme_font_size_override("font_size", 17)
		UiThemeHelper.apply_steel_button(
			tb,
			14.0,
			10.0,
			Color(1.16, 1.08, 0.86, 1.0) if is_sel else Color(0.84, 0.88, 0.94, 0.92),
			UiThemeHelper.TEXT_TITLE if is_sel else UiThemeHelper.TEXT_SECONDARY
		)
		tb.pressed.connect(func() -> void:
			_codex_tab_id = tid
			AudioHub.play("xp", -8.0, 0.04, 40)
			_rebuild_codex_modal_content()
		)
		tab_row.add_child(tb)
	_codex_box.add_child(tab_row)

	var cfg_row: HBoxContainer = _make_settings_toggle_row()
	cfg_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_codex_box.add_child(cfg_row)

	var syn: Dictionary = weapons.get_synergy_counts()
	if _codex_tab_id == "synergy":
		var syn_lbl: Label = Label.new()
		syn_lbl.text = "当前流派羁绊：实弹(%d/2 +18%%伤) · 科技(%d/2 -14%%CD) · 热能(%d/2 +22%%伤) · 生化(%d/2 +15%%伤/吸血)" % [int(syn["实弹"]), int(syn["科技"]), int(syn["热能"]), int(syn["生化"])]
		syn_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		syn_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		syn_lbl.add_theme_font_size_override("font_size", 16)
		syn_lbl.modulate = UiThemeHelper.TEXT_SECONDARY
		_codex_box.add_child(syn_lbl)

		var s1: Label = Label.new()
		var is_mob_c: bool = OS.has_feature("mobile") or OS.has_feature("android") or OS.has_feature("ios")
		s1.text = "本命双武器 Lv.5 -> 解锁清屏主动终极大招" if is_mob_c else "本命双武器 Lv.5 -> 解锁清屏主动终极大招 [E]"
		s1.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		s1.add_theme_font_size_override("font_size", 18)
		s1.modulate = UiThemeHelper.TEXT_ACCENT
		_codex_box.add_child(s1)

		var cur_cid: String = classes.active_class if classes.active_class != "" else classes.selected_trial
		for cd: Dictionary in classes.get_class_defs():
			var cid: String = str(cd["id"])
			if cid == "infected" and not SaveManager.is_infected_accessible():
				var lock_p: PanelContainer = PanelContainer.new()
				lock_p.add_theme_stylebox_override("panel", UiThemeHelper.make_inner_slot_style(20.0, 14.0, UiThemeHelper.TEXT_DANGER, Color("#181218"), 3.0))
				_codex_box.add_child(lock_p)
				var lock_l: Label = Label.new()
				var d_m: String = "◆" if SaveManager.selected_difficulty != "easy" else "◇"
				var s_m: String = "◆" if _serums_picked_run == 0 else "◇"
				var r_m: String = "◆" if player.rampage_count >= 4 else "◇"
				var b_m: String = "◆" if (_boss_kills_run >= 1 and player.kills >= 500) else "◇"
				lock_l.text = "[已锁] ??? · 禁忌档案 #00（深渊封印）\n于绝境之中拒绝救赎，踏碎巨兽骸骨者，母巢将呼唤你的真名。\n印记共鸣：[%s 绝境]  [%s 弃药]  [%s 狂澜]  [%s 弑巨]" % [d_m, s_m, r_m, b_m]
				lock_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				lock_l.add_theme_font_size_override("font_size", 15)
				lock_l.modulate = UiThemeHelper.TEXT_DANGER
				lock_p.add_child(lock_l)
				continue
			var col: Color = cd["color"] as Color
			var is_mine: bool = (cid == cur_cid)
			var wl: Array = cd["weapons"] as Array
			var w1_id: String = str(wl[0])
			var lv1: int = weapons.get_weapon_lv(w1_id)
			var w2_id: String = str(wl[1])
			var lv2: int = weapons.get_weapon_lv(w2_id)
			var ready: bool = (lv1 >= 5 and lv2 >= 5)
			var row_p: PanelContainer = PanelContainer.new()
			var slot_b: Color = UiThemeHelper.TEXT_POSITIVE if ready else (UiThemeHelper.TEXT_ACCENT if is_mine else UiThemeHelper.EDGE_IRON)
			row_p.add_theme_stylebox_override("panel", UiThemeHelper.make_inner_slot_style(20.0, 14.0, slot_b, UiThemeHelper.SLOT_IRON, 3.0))
			_codex_box.add_child(row_p)

			var cv: VBoxContainer = VBoxContainer.new()
			cv.add_theme_constant_override("separation", 6)
			row_p.add_child(cv)

			var h: HBoxContainer = HBoxContainer.new()
			h.add_theme_constant_override("separation", 10)
			cv.add_child(h)
			h.add_child(_make_codex_icon(str(cd["icon"]), 34.0, col))
			var cname_l: Label = Label.new()
			cname_l.text = str(cd["name"])
			cname_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			cname_l.add_theme_font_size_override("font_size", 18)
			cname_l.modulate = UiThemeHelper.TEXT_PRIMARY
			h.add_child(cname_l)
			var arr_l: Label = Label.new()
			arr_l.text = "【%s】" % str(cd["ult_name"])
			arr_l.add_theme_font_size_override("font_size", 17)
			arr_l.modulate = UiThemeHelper.TEXT_POSITIVE if ready else UiThemeHelper.TEXT_TITLE
			h.add_child(arr_l)

			var req_l: Label = Label.new()
			req_l.text = "%s (%d/5)  +  %s (%d/5)" % [str(_WEAPON_CN.get(w1_id, w1_id)), lv1, str(_WEAPON_CN.get(w2_id, w2_id)), lv2]
			req_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			req_l.add_theme_font_size_override("font_size", 15)
			req_l.modulate = UiThemeHelper.TEXT_SECONDARY
			cv.add_child(req_l)
	elif _codex_tab_id == "lore":
		var lore_hdr: Label = Label.new()
		lore_hdr.text = "剧情档案（已收集 %d/%d）" % [SaveManager.collected_lore.size(), CampaignNarrative.get_lore_catalog().size()]
		lore_hdr.add_theme_font_size_override("font_size", 18)
		lore_hdr.modulate = UiThemeHelper.TEXT_ACCENT
		_codex_box.add_child(lore_hdr)
		for lr_def: Dictionary in CampaignNarrative.get_lore_catalog():
			var lid: String = str(lr_def.get("id", ""))
			var has_lr: bool = SaveManager.is_lore_accessible(lid)
			var lp: PanelContainer = PanelContainer.new()
			lp.add_theme_stylebox_override("panel", UiThemeHelper.make_inner_slot_style(20.0, 14.0, UiThemeHelper.TEXT_TITLE if has_lr else UiThemeHelper.TEXT_MUTED, UiThemeHelper.SLOT_IRON, 3.0))
			var lv_box: VBoxContainer = VBoxContainer.new()
			lv_box.add_theme_constant_override("separation", 4)
			lp.add_child(lv_box)
			var lt: Label = Label.new()
			lt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			lt.add_theme_font_size_override("font_size", 16)
			if has_lr:
				lt.text = "[情报] %s" % str(lr_def.get("title", ""))
				lt.modulate = UiThemeHelper.TEXT_TITLE
				lv_box.add_child(lt)
				var lb: Label = Label.new()
				lb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				lb.add_theme_font_size_override("font_size", 15)
				lb.text = str(lr_def.get("text", ""))
				lb.modulate = UiThemeHelper.TEXT_SECONDARY
				lv_box.add_child(lb)
			else:
				lt.text = "[已锁] %s" % str(lr_def.get("title", ""))
				lt.modulate = UiThemeHelper.TEXT_MUTED
				lv_box.add_child(lt)
				var ls: Label = Label.new()
				ls.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				ls.add_theme_font_size_override("font_size", 14)
				ls.text = "解锁来源：%s" % str(lr_def.get("source", ""))
				ls.modulate = UiThemeHelper.TEXT_MUTED
				lv_box.add_child(ls)
			_codex_box.add_child(lp)

		var spacer: Control = Control.new()
		spacer.custom_minimum_size = Vector2(0.0, 12.0)
		_codex_box.add_child(spacer)

		var end_hdr: Label = Label.new()
		end_hdr.text = "结局墙（已达成 %d/6）" % SaveManager.unlocked_endings.size()
		end_hdr.add_theme_font_size_override("font_size", 18)
		end_hdr.modulate = UiThemeHelper.TEXT_TITLE
		_codex_box.add_child(end_hdr)
		for eid: String in CampaignNarrative.get_all_ending_ids():
			var has_e: bool = SaveManager.is_ending_accessible(eid)
			var ed: Dictionary = CampaignNarrative.get_ending_def(eid)
			var ep: PanelContainer = PanelContainer.new()
			ep.add_theme_stylebox_override("panel", UiThemeHelper.make_inner_slot_style(20.0, 14.0, UiThemeHelper.TEXT_POSITIVE if has_e else UiThemeHelper.TEXT_MUTED, UiThemeHelper.SLOT_IRON, 3.0))
			var ev_box: VBoxContainer = VBoxContainer.new()
			ev_box.add_theme_constant_override("separation", 4)
			ep.add_child(ev_box)
			var et: Label = Label.new()
			et.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			et.add_theme_font_size_override("font_size", 16)
			if has_e:
				et.text = "[结局] %s" % str(ed.get("title", ""))
				et.modulate = UiThemeHelper.TEXT_POSITIVE
				ev_box.add_child(et)
				var eb: Label = Label.new()
				eb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				eb.add_theme_font_size_override("font_size", 15)
				eb.text = str(ed.get("epilogue", ""))
				eb.modulate = UiThemeHelper.TEXT_PRIMARY
				ev_box.add_child(eb)
			else:
				et.text = "[已锁] ???（通关第 6 章『零号母巢』解锁对应结局）"
				et.modulate = UiThemeHelper.TEXT_MUTED
				ev_box.add_child(et)
			_codex_box.add_child(ep)
	else:
		var s2: Label = Label.new()
		s2.text = "武器 Lv.5 + 配对战术 Lv.5 -> 自动激活融合大招"
		s2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		s2.add_theme_font_size_override("font_size", 17)
		s2.modulate = UiThemeHelper.TEXT_ACCENT
		_codex_box.add_child(s2)

		var pairs: Array[Array] = [
			["rifle", "drum"], ["saw", "bearing"], ["arc", "capacitor"],
			["molotov", "napalm"], ["frost", "cryo"], ["blade", "bloodcore"]
		]
		for pair_arr: Array in pairs:
			var wid: String = str(pair_arr[0])
			var pid: String = str(pair_arr[1])
			var wlv: int = weapons.get_weapon_lv(wid)
			var plv: int = weapons.get_passive_lv(pid)
			var active_syn: bool = weapons.has_dual_synergy(wid)
			var has_any: bool = (wlv > 0 or plv > 0)

			var rp: PanelContainer = PanelContainer.new()
			var r_border: Color = UiThemeHelper.TEXT_TITLE if active_syn else (UiThemeHelper.TEXT_ACCENT if has_any else UiThemeHelper.EDGE_IRON)
			rp.add_theme_stylebox_override("panel", UiThemeHelper.make_inner_slot_style(20.0, 14.0, r_border, UiThemeHelper.SLOT_IRON, 3.0))
			_codex_box.add_child(rp)

			var rv: VBoxContainer = VBoxContainer.new()
			rv.add_theme_constant_override("separation", 6)
			rp.add_child(rv)

			var hb: HBoxContainer = HBoxContainer.new()
			hb.add_theme_constant_override("separation", 8)
			rv.add_child(hb)
			hb.add_child(_make_codex_icon("res://assets/ui/icon_%s.png" % wid, 32.0, UiThemeHelper.TEXT_TITLE if wlv >= 5 else (UiThemeHelper.TEXT_PRIMARY if wlv > 0 else UiThemeHelper.TEXT_MUTED)))
			var wl_lbl: Label = Label.new()
			wl_lbl.text = "%s (%d/5)" % [str(_WEAPON_CN.get(wid, wid)), wlv]
			wl_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			wl_lbl.add_theme_font_size_override("font_size", 17)
			wl_lbl.modulate = UiThemeHelper.TEXT_TITLE if wlv >= 5 else (UiThemeHelper.TEXT_PRIMARY if wlv > 0 else UiThemeHelper.TEXT_MUTED)
			hb.add_child(wl_lbl)

			var pl_sign: Label = Label.new()
			pl_sign.text = "+"
			pl_sign.add_theme_font_size_override("font_size", 17)
			pl_sign.modulate = UiThemeHelper.TEXT_SECONDARY
			hb.add_child(pl_sign)

			hb.add_child(_make_codex_icon("res://assets/ui/icon_%s.png" % pid, 32.0, UiThemeHelper.TEXT_TITLE if plv >= 5 else (UiThemeHelper.TEXT_PRIMARY if plv > 0 else UiThemeHelper.TEXT_MUTED)))
			var pl_lbl: Label = Label.new()
			pl_lbl.text = "%s (%d/5)" % [str(_PASSIVE_CN.get(pid, pid)), plv]
			pl_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			pl_lbl.add_theme_font_size_override("font_size", 17)
			pl_lbl.modulate = UiThemeHelper.TEXT_TITLE if plv >= 5 else (UiThemeHelper.TEXT_PRIMARY if plv > 0 else UiThemeHelper.TEXT_MUTED)
			hb.add_child(pl_lbl)

			var res_lbl: Label = Label.new()
			res_lbl.text = ("已激活：" if active_syn else "融合产物：") + str(_SYNERGY_CN.get(wid, ""))
			res_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			res_lbl.add_theme_font_size_override("font_size", 16)
			res_lbl.modulate = UiThemeHelper.TEXT_TITLE if active_syn else UiThemeHelper.TEXT_POSITIVE
			rv.add_child(res_lbl)

	var btn_row: HBoxContainer = HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 14)

	var close_btn: Button = Button.new()
	var is_mob_btn: bool = OS.has_feature("mobile") or OS.has_feature("android") or OS.has_feature("ios")
	close_btn.text = ("继续战斗" if _run_started else "关闭蓝图") if is_mob_btn else ("继续战斗 (Tab)" if _run_started else "关闭蓝图 (Tab)")
	close_btn.focus_mode = Control.FOCUS_NONE
	close_btn.custom_minimum_size = Vector2(200.0, 48.0)
	close_btn.add_theme_font_size_override("font_size", 17)
	UiThemeHelper.apply_steel_button(close_btn, 16.0, 8.0, Color.WHITE, UiThemeHelper.TEXT_PRIMARY)
	close_btn.pressed.connect(_close_codex_modal)
	btn_row.add_child(close_btn)

	if _run_started:
		var retreat_btn: Button = Button.new()
		retreat_btn.text = "撤离并结算"
		retreat_btn.focus_mode = Control.FOCUS_NONE
		retreat_btn.custom_minimum_size = Vector2(160.0, 48.0)
		retreat_btn.add_theme_font_size_override("font_size", 16)
		UiThemeHelper.apply_red_button(retreat_btn, 14.0, 8.0, Color.WHITE, UiThemeHelper.TEXT_PRIMARY)
		retreat_btn.pressed.connect(func() -> void:
			_codex_from_pause = false
			_codex_overlay.visible = false
			_finish_run(false)
		)
		btn_row.add_child(retreat_btn)

	_codex_box.add_child(btn_row)

const _V22_ICON_OVERRIDES: Dictionary = {
	"res://assets/ui/icon_bone_spike.png": "res://assets/ui/icons/icon_bone_spike.png",
	"res://assets/ui/icon_mutation.png": "res://assets/ui/icons/icon_bone_spike.png",
	"res://assets/ui/icon_acid_spit.png": "res://assets/ui/icons/icon_bone_spike.png",
	"res://assets/ui/icon_bone_whip.png": "res://assets/ui/icons/icon_blade.png",
	"res://assets/ui/icon_blood_leech.png": "res://assets/ui/icons/icon_bloodcore.png",
	"res://assets/ui/icon_crit.png": "res://assets/ui/icons/icon_crit_optic.png",
	"res://assets/ui/icon_shield.png": "res://assets/ui/icons/icon_aegis_shield.png",
}

func _load_icon_tex(path: String) -> Texture2D:
	var use_path: String = str(_V22_ICON_OVERRIDES.get(path, _FALLBACK_ICONS.get(path, path)))
	if use_path.begins_with("res://assets/ui/icon_") and not use_path.contains("/icon_perk_") and not use_path.contains("/icon_class_"):
		var cand: String = use_path.replace("res://assets/ui/", "res://assets/ui/icons/")
		if ResourceLoader.exists(cand):
			use_path = cand
	if not ResourceLoader.exists(use_path):
		use_path = "res://assets/ui/icons/icon_bone_spike.png"
	return load(use_path) as Texture2D

func _make_codex_icon(path: String, sz: float, tint: Color) -> TextureRect:
	var tr: TextureRect = TextureRect.new()
	tr.texture = _load_icon_tex(path)
	tr.custom_minimum_size = Vector2(sz, sz)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tr.modulate = tint
	return tr

func _close_codex_modal() -> void:
	if _codex_overlay != null:
		_codex_overlay.visible = false
	if _codex_from_pause:
		_codex_from_pause = false
		_set_paused(true)
		if _pause_overlay != null:
			_pause_overlay.visible = true
		return
	if _run_started and not _codex_prev_paused:
		AudioHub.set_bgm_ducked(false)
	get_tree().paused = _codex_prev_paused

func _open_privacy_modal() -> void:
	if _privacy_overlay == null:
		_privacy_overlay = ColorRect.new()
		_privacy_overlay.color = Color(0.06, 0.05, 0.03, 0.86)
		_privacy_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_privacy_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
		var ui_host: Node = _menu_overlay.get_parent() if _menu_overlay != null and _menu_overlay.get_parent() != null else self
		ui_host.add_child(_privacy_overlay)

		var center: CenterContainer = CenterContainer.new()
		center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_privacy_overlay.add_child(center)

		var panel: PanelContainer = PanelContainer.new()
		panel.name = "PrivacyPanel"
		panel.custom_minimum_size = Vector2(400, 0)
		panel.add_theme_stylebox_override("panel", UiThemeHelper.make_wasteland_panel_style(46.0, 40.0))
		center.add_child(panel)

		var vbox: VBoxContainer = VBoxContainer.new()
		vbox.add_theme_constant_override("separation", 14)
		panel.add_child(vbox)

		var title: Label = Label.new()
		title.text = "隐私声明与权限说明"
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title.add_theme_font_size_override("font_size", 22)
		UiThemeHelper.apply_etched_label(title, false, 3)
		vbox.add_child(title)

		var body: Label = Label.new()
		body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		body.add_theme_font_size_override("font_size", 14)
		body.modulate = UiThemeHelper.UI_TEXT_STEEL
		body.text = "1. 纯离线单机：本游戏无需联网、无需注册账号，不接入任何第三方广告或数据分析 SDK。\n2. 零数据收集：不收集、不存储、不上传任何个人身份信息、通讯录、设备标识或地理位置。\n3. 本地存档：战绩、天赋与设置仅保存在本机应用私有目录，卸载后自动清除。\n4. 权限用途：仅申请 VIBRATE（震动）权限，用于战斗受击与技能释放的触觉反馈。"
		vbox.add_child(body)

		var close_btn: Button = Button.new()
		close_btn.text = "我已知晓"
		close_btn.custom_minimum_size = Vector2(200, 46)
		close_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		close_btn.add_theme_font_size_override("font_size", 17)
		UiThemeHelper.apply_steel_button(close_btn, 18.0, 10.0, Color.WHITE, UiThemeHelper.UI_TEXT_STEEL)
		close_btn.pressed.connect(_close_privacy_modal)
		vbox.add_child(close_btn)
	_privacy_overlay.visible = true

func _close_privacy_modal() -> void:
	if _privacy_overlay != null:
		_privacy_overlay.visible = false

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED:
		SaveManager.save_data()
		if _run_started and player != null and player.alive and not (_result_overlay != null and _result_overlay.visible):
			_save_mid_run_snapshot()
		if _run_started and not get_tree().paused:
			_open_pause_modal()
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if _exit_anim_playing:
			return
		elif _privacy_overlay != null and _privacy_overlay.visible:
			_close_privacy_modal()
		elif _settings_overlay != null and _settings_overlay.visible:
			_settings_overlay.visible = false
		elif _mode_select_overlay != null and _mode_select_overlay.visible:
			_mode_select_overlay.visible = false
		elif _chip_modal_overlay != null and _chip_modal_overlay.visible:
			_chip_modal_overlay.visible = false
		elif _bounty_modal != null and _bounty_modal.is_modal_open():
			_bounty_modal.close_modal()
		elif _milestones_overlay != null and _milestones_overlay.visible:
			_milestones_overlay.visible = false
			AudioHub.play("xp", -9.0, 0.04, 40)
			_refresh_talent_menu()
		elif _pet_shop_overlay != null and _pet_shop_overlay.visible:
			_pet_shop_overlay.visible = false
			AudioHub.play("xp", -9.0, 0.04, 40)
			_refresh_talent_menu()
		elif _infected_modal != null and _infected_modal.visible:
			return
		elif _pause_overlay != null and _pause_overlay.visible:
			if _pause_confirm_box.visible:
				_pause_confirm_box.visible = false
				_pause_main_box.visible = true
			else:
				_close_pause_modal()
		elif _callin_overlay != null and _callin_overlay.visible:
			_callin_overlay.queue_free()
			_callin_overlay = null
			AudioHub.set_bgm_ducked(false)
			get_tree().paused = false
		elif _codex_overlay != null and _codex_overlay.visible:
			_close_codex_modal()
		elif _run_started and not get_tree().paused:
			_open_pause_modal()
		elif not _run_started and (_menu_overlay != null and _menu_overlay.visible):
			var now_ms: int = Time.get_ticks_msec()
			if now_ms - _last_back_press_msec <= 2000:
				get_tree().quit()
			else:
				_last_back_press_msec = now_ms
				_show_banner("再按一次返回键退出游戏")

func _make_settings_toggle_row() -> HBoxContainer:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)

	var bgm_btn: Button = Button.new()
	bgm_btn.focus_mode = Control.FOCUS_NONE
	bgm_btn.custom_minimum_size = Vector2(92, 42)
	bgm_btn.add_theme_font_size_override("font_size", 13)
	var refresh_bgm: Callable = func() -> void:
		bgm_btn.text = "音乐:开" if SaveManager.bgm_enabled else "音乐:关"
		UiThemeHelper.apply_slot_button(bgm_btn, UiThemeHelper.TEXT_ACCENT if SaveManager.bgm_enabled else UiThemeHelper.TEXT_MUTED, UiThemeHelper.TEXT_PRIMARY if SaveManager.bgm_enabled else UiThemeHelper.TEXT_SECONDARY, 8.0, 6.0, 2.0)
	refresh_bgm.call()
	bgm_btn.pressed.connect(func() -> void:
		SaveManager.toggle_bgm()
		AudioHub.apply_settings()
		refresh_bgm.call()
	)
	row.add_child(bgm_btn)

	var sfx_btn: Button = Button.new()
	sfx_btn.focus_mode = Control.FOCUS_NONE
	sfx_btn.custom_minimum_size = Vector2(92, 42)
	sfx_btn.add_theme_font_size_override("font_size", 13)
	var refresh_sfx: Callable = func() -> void:
		sfx_btn.text = "音效:开" if SaveManager.sfx_enabled else "音效:关"
		UiThemeHelper.apply_slot_button(sfx_btn, UiThemeHelper.TEXT_ACCENT if SaveManager.sfx_enabled else UiThemeHelper.TEXT_MUTED, UiThemeHelper.TEXT_PRIMARY if SaveManager.sfx_enabled else UiThemeHelper.TEXT_SECONDARY, 8.0, 6.0, 2.0)
	refresh_sfx.call()
	sfx_btn.pressed.connect(func() -> void:
		SaveManager.toggle_sfx()
		AudioHub.apply_settings()
		refresh_sfx.call()
	)
	row.add_child(sfx_btn)

	var shk_btn: Button = Button.new()
	shk_btn.focus_mode = Control.FOCUS_NONE
	shk_btn.custom_minimum_size = Vector2(92, 42)
	shk_btn.add_theme_font_size_override("font_size", 13)
	var refresh_shk: Callable = func() -> void:
		shk_btn.text = "震屏:开" if SaveManager.shake_enabled else "震屏:关"
		UiThemeHelper.apply_slot_button(shk_btn, UiThemeHelper.TEXT_ACCENT if SaveManager.shake_enabled else UiThemeHelper.TEXT_MUTED, UiThemeHelper.TEXT_PRIMARY if SaveManager.shake_enabled else UiThemeHelper.TEXT_SECONDARY, 8.0, 6.0, 2.0)
	refresh_shk.call()
	shk_btn.pressed.connect(func() -> void:
		SaveManager.toggle_shake()
		refresh_shk.call()
	)
	row.add_child(shk_btn)

	var joy_btn: Button = Button.new()
	joy_btn.focus_mode = Control.FOCUS_NONE
	joy_btn.custom_minimum_size = Vector2(88, 42)
	joy_btn.add_theme_font_size_override("font_size", 13)
	var refresh_joy: Callable = func() -> void:
		joy_btn.text = "摇杆:固定" if SaveManager.fixed_joystick else "摇杆:动态"
		UiThemeHelper.apply_slot_button(joy_btn, UiThemeHelper.TEXT_ACCENT if SaveManager.fixed_joystick else UiThemeHelper.TEXT_SECONDARY, UiThemeHelper.TEXT_PRIMARY, 8.0, 6.0, 2.0)
	refresh_joy.call()
	joy_btn.pressed.connect(func() -> void:
		SaveManager.toggle_joystick_mode()
		if _virtual_joystick != null:
			_virtual_joystick.joystick_mode = VirtualJoystick.JOYSTICK_FIXED if SaveManager.fixed_joystick else VirtualJoystick.JOYSTICK_DYNAMIC
		refresh_joy.call()
	)
	row.add_child(joy_btn)
	return row

func _update_airdrop_edge_indicator() -> void:
	if _airdrop_edge_btn == null or player == null:
		return
	var vp: Vector2 = get_viewport_rect().size
	var delta_w: Vector2 = _airdrop_pos - player.global_position
	var dist_m: int = int(round(delta_w.length() / 2.2))
	var screen_pos: Vector2 = vp * 0.5 + delta_w
	var margin: float = 56.0
	var on_screen: bool = screen_pos.x > margin and screen_pos.x < vp.x - margin and screen_pos.y > 110.0 and screen_pos.y < vp.y - margin
	if on_screen or delta_w.length() < 88.0:
		_airdrop_edge_btn.visible = false
		return
	_airdrop_edge_btn.visible = true
	var dir: Vector2 = delta_w.normalized()
	var arrow: String = ""
	var ang_deg: float = rad_to_deg(dir.angle())
	if ang_deg >= -45.0 and ang_deg < 45.0:
		arrow = ""
	elif ang_deg >= 45.0 and ang_deg < 135.0:
		arrow = "⬇"
	elif ang_deg >= -135.0 and ang_deg < -45.0:
		arrow = "⬆"
	else:
		arrow = "⬅"
	_airdrop_edge_btn.text = "空投 %dm %s"% [dist_m, arrow]
	var half: Vector2 = vp * 0.5 - Vector2(88.0, 125.0)
	var t_x: float = absf(half.x / dir.x) if absf(dir.x) > 0.001 else 99999.0
	var t_y: float = absf(half.y / dir.y) if absf(dir.y) > 0.001 else 99999.0
	var edge_p: Vector2 = vp * 0.5 + dir * minf(t_x, t_y)
	_airdrop_edge_btn.position = edge_p - Vector2(72.0, 22.0)

func _update_serum_edge_indicator() -> void:
	if _serum_edge_btn == null or player == null or pickups == null:
		return
	if player.is_infected_class or (player.infection < 50.0 and player.post_rampage_weak_timer <= 0.0):
		_serum_edge_btn.visible = false
		return
	var spos: Vector2 = pickups.find_nearest_kind_pos(player.global_position, "serum")
	if spos == Vector2.INF:
		_serum_edge_btn.visible = false
		return
	var vp: Vector2 = get_viewport_rect().size
	var delta_w: Vector2 = spos - player.global_position
	var dist_m: int = int(round(delta_w.length() / 2.2))
	var screen_pos: Vector2 = vp * 0.5 + delta_w
	var margin: float = 56.0
	var on_screen: bool = screen_pos.x > margin and screen_pos.x < vp.x - margin and screen_pos.y > 110.0 and screen_pos.y < vp.y - margin
	if on_screen:
		_serum_edge_btn.visible = false
		return
	_serum_edge_btn.visible = true
	var dir: Vector2 = delta_w.normalized()
	var arrow: String = ""
	var ang_deg: float = rad_to_deg(dir.angle())
	if ang_deg >= -45.0 and ang_deg < 45.0:
		arrow = ""
	elif ang_deg >= 45.0 and ang_deg < 135.0:
		arrow = "⬇"
	elif ang_deg >= -135.0 and ang_deg < -45.0:
		arrow = "⬆"
	else:
		arrow = "⬅"
	_serum_edge_btn.text = "血清 %dm %s"% [dist_m, arrow]
	var half: Vector2 = vp * 0.5 - Vector2(88.0, 125.0)
	var t_x: float = absf(half.x / dir.x) if absf(dir.x) > 0.001 else 99999.0
	var t_y: float = absf(half.y / dir.y) if absf(dir.y) > 0.001 else 99999.0
	var edge_p: Vector2 = vp * 0.5 + dir * minf(t_x, t_y)
	_serum_edge_btn.position = edge_p - Vector2(72.0, 22.0)

func _on_serum_collected() -> void:
	_serums_picked_run += 1
	if _onboarding_guide != null:
		_onboarding_guide.notify_serum_or_skill()
	AudioHub.play("serum", -3.0, 0.03, 120)
	var is_clutch: bool = player.apply_serum()
	if is_clutch:
		spawner.hit_area(player.global_position, 220.0, 65.0 * weapons.get_effective_damage_mult(), 340.0, Color("#29e3ff"), false, false, false, false)
		vfx.spawn_ring(player.global_position, 220.0, Color("#29e3ff"), 0.45)
		vfx.add_trauma(0.28)
		_show_banner("极限清毒·抗体亢奋(4s)：伤害+22% / 移速+22% / 射速+15%！")
	else:
		vfx.spawn_ring(player.global_position, 140.0, Color("#29e3ff"), 0.35)
		_show_banner("注射抗毒血清！感染 -45% · 生命恢复")

func _check_hidden_infected_unlock() -> void:
	if not _run_started or _infected_prompted_run or classes.active_class == "infected":
		return
	if SaveManager.selected_difficulty == "easy":
		return
	if _serums_picked_run > 0:
		return
	if player.rampage_count >= 4 and player.kills >= 500 and _boss_kills_run >= 1:
		_infected_prompted_run = true
		_on_hidden_infected_ready()

func _on_hidden_infected_ready() -> void:
	if not _run_started or classes.active_class == "infected":
		return
	_set_paused(true)
	AudioHub.set_bgm_ducked(true)
	if _infected_modal != null:
		_infected_modal.queue_free()
	_infected_modal = ColorRect.new()
	_infected_modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_infected_modal.color = Color(0.16, 0.02, 0.05, 0.88)
	_infected_modal.process_mode = Node.PROCESS_MODE_ALWAYS
	var ui_layer: CanvasLayer = _codex_overlay.get_parent().get_parent() as CanvasLayer
	ui_layer.add_child(_infected_modal)

	var box: VBoxContainer = VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	box.offset_left = -280.0
	box.offset_right = 280.0
	box.offset_top = -170.0
	box.offset_bottom = 170.0
	box.add_theme_constant_override("separation", 14)
	_infected_modal.add_child(box)

	var t: Label = Label.new()
	t.text = "母巢低语 · 【零号感染者】觉醒"
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_font_size_override("font_size", 25)
	t.modulate = Color("#ff3b5c")
	box.add_child(t)

	var desc: Label = Label.new()
	desc.text = "你的血管里已不再流淌人类的血。接受洗礼，过往一切都将化为灰烬；拒绝它，继续以人类之躯战至终局。"
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD
	desc.add_theme_font_size_override("font_size", 16)
	box.add_child(desc)

	var accept_btn: Button = Button.new()
	accept_btn.text = "接受洗礼 · 遗忘过往，从零觉醒"
	accept_btn.custom_minimum_size = Vector2(360, 56)
	accept_btn.add_theme_font_size_override("font_size", 18)
	UiThemeHelper.apply_slot_button(accept_btn, UiThemeHelper.TEXT_DANGER, UiThemeHelper.TEXT_PRIMARY, 18.0, 10.0)
	accept_btn.pressed.connect(func() -> void:
		_infected_modal.queue_free()
		_infected_modal = null
		var bp: int = classes.transform_to_infected()
		AudioHub.set_bgm_ducked(false)
		_show_banner("彻底抛弃人类装备！进入独立异变进化（连续 %d 次 3 选 1）！" % bp)
		_extra_picks_left = maxi(0, bp - 1)
		_open_upgrade_modal("异变基因进化 · 3选1", true)
	)
	box.add_child(accept_btn)

	var reject_btn: Button = Button.new()
	reject_btn.text = "保持人类形态（仍永久解锁该职业）"
	reject_btn.custom_minimum_size = Vector2(360, 44)
	reject_btn.add_theme_font_size_override("font_size", 15)
	reject_btn.pressed.connect(func() -> void:
		SaveManager.unlock_infected()
		_infected_modal.queue_free()
		_infected_modal = null
		get_tree().paused = false
		AudioHub.set_bgm_ducked(false)
	)
	box.add_child(reject_btn)

func _open_callin_modal() -> void:
	if not _run_started or get_tree().paused:
		return
	_set_paused(true)
	AudioHub.set_bgm_ducked(true)
	if _callin_overlay != null:
		_callin_overlay.queue_free()
	_callin_overlay = ColorRect.new()
	_callin_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_callin_overlay.color = Color(0.08, 0.07, 0.05, 0.86)
	_callin_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	var ui_layer: CanvasLayer = _codex_overlay.get_parent().get_parent() as CanvasLayer
	ui_layer.add_child(_callin_overlay)

	var box: VBoxContainer = VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	box.offset_left = -250.0
	box.offset_right = 250.0
	box.offset_top = -180.0
	box.offset_bottom = 180.0
	box.add_theme_constant_override("separation", 12)
	_callin_overlay.add_child(box)

	var hdr: Label = Label.new()
	hdr.text = "废土战术呼叫（当前废土币：%d）"% SaveManager.scrap_coins
	hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hdr.add_theme_font_size_override("font_size", 22)
	hdr.modulate = UiThemeHelper.TEXT_TITLE
	box.add_child(hdr)

	var close_fn: Callable = func() -> void:
		if _callin_overlay != null:
			_callin_overlay.queue_free()
			_callin_overlay = null
		get_tree().paused = false
		AudioHub.set_bgm_ducked(false)

	var opts: Array[Dictionary] = [
		{"id": "nuke", "title": "轨道核弹洗地（60 废土币）", "desc": "全屏巨型核爆清场 + 重创精英/Boss", "cost": 60, "col": Color("#ff3b5c")},
		{"id": "crate", "title": "紧急空投补给箱（45 废土币）", "desc": "立即在身边空投 1 个补给箱", "cost": 45, "col": Color("#2ef292")},
		{"id": "heal", "title": "纳米全额急救（30 废土币）", "desc": "生命回满 + 降感染 + 震退四周尸群", "cost": 30, "col": Color("#29e3ff")}
	]
	for op: Dictionary in opts:
		var b: Button = Button.new()
		b.custom_minimum_size = Vector2(420, 62)
		b.text = "%s\n%s" % [str(op["title"]), str(op["desc"])]
		b.add_theme_font_size_override("font_size", 15)
		b.modulate = op["col"] as Color
		b.disabled = SaveManager.scrap_coins < int(op["cost"])
		var oid: String = str(op["id"])
		var ocost: int = int(op["cost"])
		b.pressed.connect(func() -> void:
			if not SaveManager.spend_coins(ocost):
				return
			close_fn.call()
			if oid == "nuke":
				spawner.hit_area(player.global_position, 900.0, 520.0 * weapons.get_effective_damage_mult(), 380.0, Color("#ff7b24"), true, false, true, true)
				vfx.spawn_explosion(player.global_position, 420.0)
				vfx.add_trauma(0.75, true)
				vfx.trigger_haptic(55)
				AudioHub.play("explosion", -3.0, 0.04, 100, 0.65)
				_show_banner("轨道核弹命中！全屏清空！")
			elif oid == "crate":
				_airdrop_active = true
				_airdrop_pos = StageBiomeSystem.clamp_to_bounds(_active_biome_id, player.global_position + Vector2.from_angle(randf() * TAU) * 140.0, 60.0)
				if _airdrop_light != null:
					_airdrop_light.global_position = _airdrop_pos
					_airdrop_light.visible = true
				_airdrop_progress = 0.0
				_hud_airdrop.visible = true
				_show_banner("紧急空投已落点！跟随绿色光柱领取")
			elif oid == "heal":
				player.heal(player.max_hp)
				player.infection = maxf(0.0, player.infection - 50.0)
				spawner.hit_area(player.global_position, 260.0, 60.0, 420.0, Color("#29e3ff"), false, false, false, false)
				vfx.spawn_ring(player.global_position, 260.0, Color("#29e3ff"), 0.4)
				AudioHub.play("levelup", -6.0, 0.03, 120)
				_show_banner("纳米急救生效！生命全满！")
		)
		box.add_child(b)

	var cancel_b: Button = Button.new()
	cancel_b.text = "返回战斗"
	cancel_b.custom_minimum_size = Vector2(200, 44)
	cancel_b.pressed.connect(close_fn)
	box.add_child(cancel_b)

func _weighted_pick_cards(cands: Array[Dictionary], need: int, is_mutant: bool) -> Array[Dictionary]:
	var pool_c: Array[Dictionary] = cands.duplicate()
	var out: Array[Dictionary] = []
	var favored_cnt: int = 0
	# V6.5: 1st slot guarantees a synergy-building card (owned pair or high-level owned card) so First Dual Synergy lands around Lv.11-13
	if not is_mutant and need > 0 and not pool_c.is_empty() and randf() < 0.50:
		var focus_indices: Array[int] = []
		var best_score: float = -1.0
		for idx0: int in range(pool_c.size()):
			var c0: Dictionary = pool_c[idx0]
			var k0: String = str(c0["kind"])
			var oid0: String = str(c0["id"])
			var cur_lv0: int = weapons.get_weapon_lv(oid0) if k0 == "weapon" else weapons.get_passive_lv(oid0)
			var pair_lv0: int = weapons.get_passive_lv(weapons.get_pair_passive(oid0)) if k0 == "weapon" else weapons.get_weapon_lv(weapons.get_pair_weapon(oid0))
			var sc: float = 0.0
			if cur_lv0 >= 1 and cur_lv0 < 5 and pair_lv0 >= 1:
				sc = 100.0 + float(cur_lv0 + pair_lv0) * 10.0
			elif cur_lv0 == 0 and pair_lv0 >= 2:
				sc = 80.0 + float(pair_lv0) * 10.0
			elif cur_lv0 >= 1 and cur_lv0 < 5:
				sc = 40.0 + float(cur_lv0) * 10.0
			if sc > 0.0:
				if sc > best_score:
					best_score = sc
					focus_indices = [idx0]
				elif absf(sc - best_score) < 0.01:
					focus_indices.append(idx0)
		if not focus_indices.is_empty():
			var f_idx: int = focus_indices[randi() % focus_indices.size()]
			var f_pick: Dictionary = pool_c[f_idx]
			if classes.is_favored_card(str(f_pick["kind"]), str(f_pick["id"])):
				favored_cnt += 1
			out.append(f_pick)
			pool_c.remove_at(f_idx)
	while out.size() < need and not pool_c.is_empty():
		var weights: Array[float] = []
		var total_w: float = 0.0
		var has_non_fav: bool = false
		for c0: Dictionary in pool_c:
			if not classes.is_favored_card(str(c0["kind"]), str(c0["id"])):
				has_non_fav = true
				break
		for c: Dictionary in pool_c:
			var k: String = str(c["kind"])
			var oid: String = str(c["id"])
			var is_fav: bool = (not is_mutant) and classes.is_favored_card(k, oid)
			if is_fav and favored_cnt >= 2 and has_non_fav:
				weights.append(0.0)
				continue
			var cur_lv: int = weapons.get_perk_lv(oid) if k == "perk" else (weapons.get_weapon_lv(oid) if (k == "weapon" or k == "m_weapon") else weapons.get_passive_lv(oid))
			var w: float = 10.0
			if k == "perk":
				w += 18.0 if str(c.get("class_id", "")) != "" else 8.0
			if cur_lv >= 1 and cur_lv < 5:
				w += (10.0 if is_mutant else (18.0 + float(cur_lv) * 7.0))
			if is_fav:
				w += 6.0 if classes.active_class == "" else 3.0
			if not is_mutant and k != "perk":
				var pair_lv: int = weapons.get_passive_lv(weapons.get_pair_passive(oid)) if k == "weapon" else weapons.get_weapon_lv(weapons.get_pair_weapon(oid))
				if cur_lv >= 1 and cur_lv < 5 and pair_lv >= 1:
					w += 35.0 if pair_lv >= 3 else 22.0
				elif cur_lv == 0 and pair_lv >= 1:
					w += 24.0 + float(pair_lv) * 8.0
			weights.append(w)
			total_w += w
		if total_w <= 0.0:
			break
		var roll: float = randf() * total_w
		var acc: float = 0.0
		var chosen_idx: int = pool_c.size() - 1
		for i: int in range(pool_c.size()):
			acc += weights[i]
			if roll <= acc and weights[i] > 0.0:
				chosen_idx = i
				break
		var picked: Dictionary = pool_c[chosen_idx]
		if (not is_mutant) and classes.is_favored_card(str(picked["kind"]), str(picked["id"])):
			favored_cnt += 1
		out.append(picked)
		pool_c.remove_at(chosen_idx)
	return out

func _apply_safe_area() -> void:
	var win_sz: Vector2i = DisplayServer.window_get_size()
	if win_sz.x <= 0 or win_sz.y <= 0:
		return
	var safe: Rect2i = DisplayServer.get_display_safe_area()
	if safe.size.x <= 0 or safe.size.y <= 0:
		return
	var vp_sz: Vector2 = get_viewport_rect().size
	if vp_sz.x <= 0.0 or vp_sz.y <= 0.0:
		return
	var sx: float = vp_sz.x / float(win_sz.x)
	var sy: float = vp_sz.y / float(win_sz.y)
	var top_pad: float = maxf(0.0, float(safe.position.y) * sy)
	var left_pad: float = maxf(0.0, float(safe.position.x) * sx)
	var bot_pad: float = maxf(0.0, float(win_sz.y - (safe.position.y + safe.size.y)) * sy)
	var right_pad: float = maxf(0.0, float(win_sz.x - (safe.position.x + safe.size.x)) * sx)
	if _badges != null:
		_badges.offset_top = top_pad
		_badges.offset_bottom = 114.0 + top_pad
	if _trial_panel != null:
		_trial_panel.offset_top = HUD_ROW2_TOP + top_pad
		_trial_panel.offset_bottom = HUD_ROW2_BOT + top_pad
		_trial_panel.offset_left = HUD_SLOT_MIN_LEFT + left_pad
		_trial_panel.offset_right = -186.0 - right_pad
	if _hud_codex_btn != null:
		_hud_codex_btn.offset_top = HUD_ROW2_TOP + top_pad
		_hud_codex_btn.offset_bottom = HUD_ROW2_BOT + top_pad
		_hud_codex_btn.offset_right = -74.0 - right_pad
		_hud_codex_btn.offset_left = -172.0 - right_pad
	if _hud_pause_btn != null:
		_hud_pause_btn.offset_top = HUD_ROW2_TOP + top_pad
		_hud_pause_btn.offset_bottom = HUD_ROW2_BOT + top_pad
		_hud_pause_btn.offset_right = -16.0 - right_pad
		_hud_pause_btn.offset_left = -64.0 - right_pad
	if _boss_hud != null:
		_boss_hud.offset_top = HUD_ROW4_TOP + top_pad
		_boss_hud.offset_left = HUD_SLOT_MIN_LEFT + left_pad
		_boss_hud.offset_right = -HUD_RAIL_RESERVE - right_pad
	if _hud_combo != null:
		_hud_combo.offset_top = HUD_ROW3_CALLIN_TOP + top_pad
		_hud_combo.offset_left = 18.0 + left_pad
		_hud_combo.offset_right = 220.0 + left_pad
	if _hud_airdrop != null:
		_hud_airdrop.offset_top = HUD_ROW3_CALLIN_TOP + top_pad
		_hud_airdrop.offset_left = 230.0 + left_pad
		_hud_airdrop.offset_right = -HUD_RAIL_RESERVE - right_pad
	if _callin_btn != null:
		_callin_btn.offset_top = HUD_ROW3_CALLIN_TOP + top_pad
		_callin_btn.offset_bottom = HUD_ROW3_CALLIN_TOP + 46.0 + top_pad
		_callin_btn.offset_right = -16.0 - right_pad
		_callin_btn.offset_left = -132.0 - right_pad
	if _killstreak_badge != null:
		_killstreak_badge.offset_top = HUD_ROW3_KILLSTREAK_TOP + top_pad
		_killstreak_badge.offset_right = -16.0 - right_pad
		_killstreak_badge.offset_left = -160.0 - right_pad
	if _dev_badge_btn != null:
		_dev_badge_btn.offset_top = HUD_ROW3_DEV_TOP + top_pad
		_dev_badge_btn.offset_bottom = HUD_ROW3_DEV_TOP + 34.0 + top_pad
		_dev_badge_btn.offset_right = -16.0 - right_pad
		_dev_badge_btn.offset_left = -124.0 - right_pad
	if _hud_banner != null:
		_hud_banner.offset_left = HUD_SLOT_MIN_LEFT + left_pad
		_hud_banner.offset_right = -HUD_RAIL_RESERVE - right_pad
	_relayout_row4_notices()
	if _skill_btn != null:
		_skill_btn.offset_bottom = -44.0 - bot_pad
		_skill_btn.offset_top = -152.0 - bot_pad
		_skill_btn.offset_right = -24.0 - right_pad
		_skill_btn.offset_left = -132.0 - right_pad
	if _ult_btn != null:
		_ult_btn.offset_bottom = -170.0 - bot_pad
		_ult_btn.offset_top = -278.0 - bot_pad
		_ult_btn.offset_right = -24.0 - right_pad
		_ult_btn.offset_left = -132.0 - right_pad
	if _hud_title_box != null:
		_hud_title_box.offset_top = 82.0 + top_pad
	if _menu_codex_btn != null:
		_menu_codex_btn.offset_top = 24.0 + top_pad
		_menu_codex_btn.offset_bottom = 72.0 + top_pad
		_menu_codex_btn.offset_right = -14.0 - right_pad
		_menu_codex_btn.offset_left = -114.0 - right_pad
	if _menu_privacy_btn != null:
		_menu_privacy_btn.offset_top = 24.0 + top_pad
		_menu_privacy_btn.offset_bottom = 72.0 + top_pad
		_menu_privacy_btn.offset_right = -122.0 - right_pad
		_menu_privacy_btn.offset_left = -222.0 - right_pad
	if _menu_cfg_row != null:
		_menu_cfg_row.offset_top = 24.0 + top_pad
		_menu_cfg_row.offset_bottom = 72.0 + top_pad
		_menu_cfg_row.offset_left = 16.0 + left_pad
		_menu_cfg_row.offset_right = maxf(180.0 + left_pad, vp_sz.x - 234.0 - right_pad)
	if _virtual_joystick != null:
		_virtual_joystick.offset_top = 200.0 + top_pad
		_virtual_joystick.offset_left = left_pad
		_virtual_joystick.offset_right = -160.0 - right_pad
		_virtual_joystick.offset_bottom = -bot_pad
	if _menu_dock != null:
		_menu_dock.offset_bottom = -22.0 - bot_pad
		_menu_dock.offset_top = -124.0 - bot_pad
	if _result_panel != null:
		_result_panel.custom_minimum_size.x = minf(620.0, maxf(280.0, vp_sz.x - left_pad - right_pad - 36.0))

func _save_mid_run_snapshot() -> void:
	if not _run_started or _exit_anim_playing or player == null or not player.alive:
		return
	if _result_overlay != null and _result_overlay.visible:
		return
	var snap: Dictionary = MidRunSerializer.capture(
		player, spawner, weapons, classes,
		_run_score, _free_rerolls, _double_pick_lv_left,
		_serums_picked_run, _boss_kills_run, _infected_prompted_run,
		_trial_prompted, SaveManager.equipped_chip, SaveManager.equipped_pet, self
	)
	SaveManager.save_mid_run(snap)

func _resume_saved_run() -> void:
	var snap: Dictionary = SaveManager.load_mid_run()
	if snap.is_empty():
		_refresh_talent_menu()
		return
	if not MidRunSerializer.restore_into_systems(snap, player, spawner, weapons, classes, pets, self):
		SaveManager.clear_mid_run()
		_refresh_talent_menu()
		return
	_apply_active_biome(SaveManager.selected_biome, true)
	_sync_player_held_weapon()
	spawner.apply_affix_modifiers(SaveManager.get_active_affix_mods())
	if player != null:
		player.biome_overcharge_active = false
		if killstreak != null:
			player.killstreak_dmg_mult = killstreak.get_dmg_mult()
			player.killstreak_spd_mult = killstreak.get_spd_mult()
		else:
			player.killstreak_dmg_mult = 1.0
			player.killstreak_spd_mult = 1.0
	if _killstreak_badge != null:
		if killstreak != null and killstreak.get_streak() >= 10:
			_killstreak_badge.update_streak(killstreak.get_streak(), killstreak.get_tier(), killstreak.get_tier_title(), killstreak.get_tier_color(), killstreak.get_decay_ratio())
		else:
			_killstreak_badge.reset_badge()
	if biome_hazards != null:
		biome_hazards.reset_for_biome(SaveManager.selected_biome)
	_run_started = true
	_mid_run_save_timer = 0.0
	_run_score = maxi(0, int(snap.get("run_score", 0)))
	_free_rerolls = maxi(0, int(snap.get("free_rerolls", 1)))
	_double_pick_lv_left = maxi(0, int(snap.get("double_pick_lv_left", 0)))
	_serums_picked_run = maxi(0, int(snap.get("serums_picked_run", 0)))
	_boss_kills_run = maxi(0, int(snap.get("boss_kills_run", 0)))
	_infected_prompted_run = bool(snap.get("infected_prompted_run", false))
	_trial_prompted = bool(snap.get("trial_prompted", false))
	_pending_upgrade_queue.clear()
	if classes.active_class != "":
		classes.mark_pet_set_bonus_restored(classes.active_class)
		var cd: Dictionary = classes.get_def(classes.active_class)
		_class_badge_name = str(cd.get("name", ""))
		if cd.has("color"):
			_class_theme_color = cd["color"] as Color
		player.apply_class_theme(_class_theme_color)
		if _skill_btn != null:
			_skill_btn.visible = true
			_skill_btn.add_theme_stylebox_override("normal", _make_box_style(Color(_class_theme_color.r * 0.35, _class_theme_color.g * 0.35, _class_theme_color.b * 0.35, 0.94), _class_theme_color, 3, 54, 4))
			_skill_btn.add_theme_stylebox_override("hover", _make_box_style(Color(_class_theme_color.r * 0.55, _class_theme_color.g * 0.55, _class_theme_color.b * 0.55, 0.98), Color.WHITE, 3, 54, 4))
		if _ult_btn != null:
			_ult_btn.visible = true
			if classes.ult_unlocked:
				_ult_btn.add_theme_stylebox_override("normal", _make_box_style(Color(0.55, 0.08, 0.14, 0.95), Color("#ffd43b"), 3, 54, 4))
				_ult_btn.add_theme_stylebox_override("hover", _make_box_style(Color(0.75, 0.14, 0.22, 0.98), Color.WHITE, 3, 54, 4))
			else:
				_ult_btn.add_theme_stylebox_override("normal", _make_box_style(Color(0.16, 0.13, 0.10, 0.88), Color(0.55, 0.58, 0.68, 0.85), 2, 54, 4))
				_ult_btn.add_theme_stylebox_override("hover", _make_box_style(Color(0.23, 0.19, 0.16, 0.94), Color("#ffd43b"), 2, 54, 4))
	_menu_overlay.visible = false
	_badges.visible = true
	if _hud_codex_btn != null:
		_hud_codex_btn.visible = true
	if _hud_pause_btn != null:
		_hud_pause_btn.visible = true
	if _callin_btn != null:
		_callin_btn.visible = true
	if spawner.active_boss != null and is_instance_valid(spawner.active_boss) and spawner.active_boss.active:
		_on_boss_spawned(spawner.active_boss)
	else:
		AudioHub.set_boss_bgm(false)
	AudioHub.set_bgm_ducked(false)
	if camera != null:
		camera.reset_smoothing()
	_refresh_hud()
	get_tree().paused = false
	_show_banner("已恢复上次撤离行动：%s" % MidRunSerializer.format_summary(snap))

func _get_focus_class_id() -> String:
	if classes != null:
		if classes.active_class != "":
			return classes.active_class
		if classes.selected_trial != "":
			return classes.selected_trial
	return ""

func _apply_run_weapon_for_class(cid: String) -> Dictionary:
	var eq_def: Dictionary = SaveManager.get_equipped_weapon_def()
	var run_w: Dictionary = {}
	if not eq_def.is_empty():
		var eq_id: String = str(eq_def.get("id", ""))
		var eq_cid: String = str(eq_def.get("class_id", ""))
		var eq_exact: Dictionary = ArmoryWeaponSystem.get_skin_paths_for_class_and_weapon(cid, eq_id)
		if not eq_exact.is_empty() or eq_cid == cid or eq_cid == "general" or str(eq_def.get("category", "")) == "general":
			run_w = eq_def
		else:
			# Non-destructive auto-adaptation: keep SaveManager.equipped_weapon intact!
			run_w = ArmoryWeaponSystem.get_best_weapon_for_class(cid, SaveManager.owned_weapons, SaveManager.weapon_levels)
	if not run_w.is_empty():
		var wid: String = str(run_w.get("id", ""))
		var w_cid: String = str(run_w.get("class_id", ""))
		var accent: Color = run_w.get("accent_color", Color.WHITE) as Color
		var sinfo: Dictionary = ArmoryWeaponSystem.get_skin_paths_for_class_and_weapon(cid, wid)
		if not sinfo.is_empty():
			player.set_weapon_skin(str(sinfo["walk"]), str(sinfo["idle"]), accent, cid)
		else:
			player.set_weapon_skin("", "", accent, w_cid)
	else:
		player.clear_weapon_skin()
	return run_w


func _resolve_radio_meta(msg: String) -> Dictionary:
	var sender: String = "方舟战术频道"
	var tex_path: String = UiThemeHelper.TEX_ICON_ARK_RADIO
	if msg.contains("渡鸦") or msg.contains("林博士"):
		sender = "林博士·渡鸦"
		tex_path = "res://assets/ui/npc_dr_lin.png"
	elif msg.contains("过载母体"):
		sender = "母巢过载警报"
		tex_path = "res://assets/sprites/z_boss_hive.png"
	elif msg.contains("暴君"):
		sender = "暴君宿怨预警"
		tex_path = "res://assets/sprites/z_boss_tyrant.png"
	elif msg.contains("泰坦"):
		sender = "泰坦宿怨预警"
		tex_path = "res://assets/sprites/z_shield.png"
	elif msg.contains("感染者") or msg.contains("零号候补"):
		sender = "零号感染者"
		tex_path = "res://assets/sprites/hero_infected.png"
	return {"sender": sender, "tex": tex_path}

func _relayout_row4_notices() -> void:
	var vp_sz: Vector2 = get_viewport_rect().size
	var win_sz: Vector2i = DisplayServer.window_get_size()
	var top_pad: float = 0.0
	if win_sz.y > 0 and vp_sz.y > 0.0:
		var safe: Rect2i = DisplayServer.get_display_safe_area()
		top_pad = maxf(0.0, float(safe.position.y) * (vp_sz.y / float(win_sz.y)))
	var cursor: float = HUD_ROW4_TOP + top_pad
	var gap: float = 10.0
	if _boss_hud != null and _boss_hud.visible:
		var bh: float = maxf(60.0, _boss_hud.get_combined_minimum_size().y)
		_boss_hud.offset_top = cursor
		cursor += bh + gap
	if _endless_card_panel != null and is_instance_valid(_endless_card_panel) and _endless_card_panel.visible:
		var eh: float = 156.0
		_endless_card_panel.offset_top = cursor
		_endless_card_panel.offset_bottom = cursor + eh
		cursor += eh + gap
	if _radio_toast_panel != null and _radio_toast_panel.visible:
		var rh: float = maxf(76.0, _radio_toast_panel.get_combined_minimum_size().y)
		_radio_toast_panel.offset_top = cursor
		_radio_toast_panel.offset_bottom = cursor + rh
		cursor += rh + gap
	if _hud_banner != null and _hud_banner.visible:
		_hud_banner.offset_top = cursor

func _show_radio_toast(msg: String, col: Color = UiThemeHelper.TEXT_TITLE) -> void:
	var clean_msg: String = msg.strip_edges()
	if clean_msg.is_empty():
		return
	if _radio_toast_panel == null and _badges != null:
		_radio_toast_panel = PanelContainer.new()
		_radio_toast_panel.name = "RadioToastPanel"
		_radio_toast_panel.anchor_left = 0.5
		_radio_toast_panel.anchor_right = 0.5
		_radio_toast_panel.anchor_top = 0.0
		_radio_toast_panel.offset_left = -224.0
		_radio_toast_panel.offset_right = 224.0
		_radio_toast_panel.offset_top = 182.0
		_radio_toast_panel.offset_bottom = 266.0
		_radio_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var st: StyleBoxFlat = UiThemeHelper.make_inner_slot_style(14.0, 10.0, UiThemeHelper.EDGE_IRON, Color(0.14, 0.12, 0.11, 0.96), 3.0)
		_radio_toast_panel.add_theme_stylebox_override("panel", st)
		var hbox: HBoxContainer = HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 10)
		hbox.alignment = BoxContainer.ALIGNMENT_CENTER
		hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_radio_toast_avatar = TextureRect.new()
		_radio_toast_avatar.custom_minimum_size = Vector2(44.0, 44.0)
		_radio_toast_avatar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		_radio_toast_avatar.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_radio_toast_avatar.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_radio_toast_avatar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hbox.add_child(_radio_toast_avatar)
		var vbox: VBoxContainer = VBoxContainer.new()
		vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vbox.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		vbox.add_theme_constant_override("separation", 4)
		vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_radio_toast_sender = Label.new()
		_radio_toast_sender.add_theme_font_size_override("font_size", 14)
		_radio_toast_sender.add_theme_constant_override("outline_size", 2)
		_radio_toast_sender.add_theme_color_override("font_outline_color", Color.BLACK)
		_radio_toast_sender.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vbox.add_child(_radio_toast_sender)
		_radio_toast_lbl = Label.new()
		_radio_toast_lbl.name = "RadioToastLabel"
		_radio_toast_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_radio_toast_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_radio_toast_lbl.max_lines_visible = 3
		_radio_toast_lbl.clip_text = false
		_radio_toast_lbl.add_theme_font_size_override("font_size", 15)
		_radio_toast_lbl.add_theme_color_override("font_color", UiThemeHelper.TEXT_PRIMARY)
		_radio_toast_lbl.add_theme_constant_override("outline_size", 2)
		_radio_toast_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
		_radio_toast_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vbox.add_child(_radio_toast_lbl)
		hbox.add_child(vbox)
		_radio_toast_panel.add_child(hbox)
		_badges.add_child(_radio_toast_panel)
	if _radio_toast_panel == null or _radio_toast_lbl == null:
		return
	if _radio_toast_tween != null and _radio_toast_tween.is_valid():
		_radio_toast_tween.kill()
	var vp_w: float = get_viewport_rect().size.x
	var avail_w: float = maxf(200.0, vp_w - HUD_SLOT_MIN_LEFT - HUD_RAIL_RESERVE)
	var toast_w: float = minf(HUD_ROW4_MAX_W, avail_w)
	_radio_toast_panel.anchor_left = 0.0
	_radio_toast_panel.anchor_right = 0.0
	_radio_toast_panel.custom_minimum_size = Vector2(toast_w, 76.0)
	_radio_toast_panel.offset_left = HUD_SLOT_MIN_LEFT
	_radio_toast_panel.offset_right = HUD_SLOT_MIN_LEFT + toast_w
	var target_top: float = HUD_ROW4_BOSS_CLEAR_TOP if (_boss_hud != null and _boss_hud.visible) else HUD_ROW4_TOP
	var meta: Dictionary = _resolve_radio_meta(clean_msg)
	var tex_path: String = str(meta.get("tex", UiThemeHelper.TEX_ICON_ARK_RADIO))
	if ResourceLoader.exists(tex_path):
		_radio_toast_avatar.texture = load(tex_path) as Texture2D
	_radio_toast_sender.text = str(meta.get("sender", "方舟战术频道"))
	_radio_toast_sender.add_theme_color_override("font_color", col)
	_radio_toast_lbl.text = clean_msg
	_radio_toast_lbl.visible_ratio = 1.0
	_radio_toast_panel.reset_size()
	var toast_h: float = maxf(76.0, _radio_toast_panel.get_combined_minimum_size().y)
	_radio_toast_panel.offset_top = target_top
	_radio_toast_panel.offset_bottom = target_top + toast_h
	_radio_toast_panel.modulate.a = 0.0
	_radio_toast_panel.visible = true
	_relayout_row4_notices()
	AudioHub.play("xp", -14.0, 0.04, 300)
	_radio_toast_tween = create_tween()
	_radio_toast_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_radio_toast_tween.tween_property(_radio_toast_panel, "modulate:a", 1.0, 0.22)
	_radio_toast_tween.tween_interval(4.8)
	_radio_toast_tween.tween_property(_radio_toast_panel, "modulate:a", 0.0, 0.45)
	_radio_toast_tween.tween_callback(func() -> void:
		if _radio_toast_panel != null:
			_radio_toast_panel.visible = false
			_radio_toast_panel.modulate.a = 1.0
		_relayout_row4_notices()
	)

func _hide_radio_toast() -> void:
	if _radio_toast_tween != null and _radio_toast_tween.is_valid():
		_radio_toast_tween.kill()
	_radio_toast_tween = null
	if _radio_toast_panel != null:
		_radio_toast_panel.visible = false
		_radio_toast_panel.modulate.a = 1.0
		_radio_toast_panel.offset_top = HUD_ROW4_TOP
		_radio_toast_panel.offset_bottom = HUD_ROW4_TOP + 76.0
	if _radio_toast_lbl != null:
		_radio_toast_lbl.visible_ratio = 1.0
	_relayout_row4_notices()

func _update_hud_objective(text: String) -> void:
	if _badges != null:
		_badges.objective_text = text
		_badges.queue_redraw()
	if _hud_objective_lbl != null:
		_hud_objective_lbl.visible = false

func _show_chapter_briefing(stage_id: String, cls_id: String, open_line: String) -> void:
	_dismiss_chapter_briefing(false)
	var dlg: Dictionary = CampaignNarrative.get_npc_intro_dialogue(stage_id, cls_id)
	var dossier: Dictionary = CampaignNarrative.get_class_dossier(cls_id)
	var cl: CanvasLayer = CanvasLayer.new()
	cl.layer = 40
	cl.process_mode = Node.PROCESS_MODE_ALWAYS
	cl.name = "ChapterBriefingOverlay"
	var bg: ColorRect = ColorRect.new()
	bg.color = Color(0.02, 0.03, 0.05, 0.56)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	cl.add_child(bg)
	var card: PanelContainer = PanelContainer.new()
	var vp_w: float = get_viewport_rect().size.x
	var box_w: float = minf(680.0, maxf(320.0, vp_w - 28.0))
	card.anchor_left = 0.5
	card.anchor_right = 0.5
	card.anchor_top = 1.0
	card.anchor_bottom = 1.0
	card.offset_left = -box_w * 0.5
	card.offset_right = box_w * 0.5
	card.offset_top = -318.0
	card.offset_bottom = -28.0
	card.add_theme_stylebox_override("panel", UiThemeHelper.make_wasteland_panel_style(44.0, 36.0))
	var hbox: HBoxContainer = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 16)
	var av_col: VBoxContainer = VBoxContainer.new()
	av_col.alignment = BoxContainer.ALIGNMENT_CENTER
	av_col.add_theme_constant_override("separation", 6)
	var av: TextureRect = TextureRect.new()
	av.custom_minimum_size = Vector2(128.0, 128.0)
	av.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	av.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var av_path: String = str(dlg.get("avatar", "res://assets/ui/npc_dr_lin.png"))
	if ResourceLoader.exists(av_path):
		av.texture = load(av_path) as Texture2D
	av_col.add_child(av)
	var sp_lbl: Label = Label.new()
	sp_lbl.text = str(dlg.get("speaker", "林博士（代号“渡鸦”）"))
	sp_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sp_lbl.add_theme_font_size_override("font_size", 13)
	sp_lbl.modulate = Color("#29e3ff")
	av_col.add_child(sp_lbl)
	hbox.add_child(av_col)
	var text_col: VBoxContainer = VBoxContainer.new()
	text_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_col.add_theme_constant_override("separation", 8)
	var title_l: Label = Label.new()
	title_l.text = "%s  |  当前职业：%s" % [str(dlg.get("title", "")), str(dossier.get("name", "幸存者"))]
	title_l.add_theme_font_size_override("font_size", 18)
	title_l.modulate = Color("#ffd43b")
	text_col.add_child(title_l)
	var body_l: Label = Label.new()
	body_l.text = str(dlg.get("text", ""))
	body_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body_l.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_l.add_theme_font_size_override("font_size", 16)
	body_l.visible_ratio = 0.0
	text_col.add_child(body_l)
	var boss_l: Label = Label.new()
	boss_l.text = str(dlg.get("boss_hint", ""))
	boss_l.add_theme_font_size_override("font_size", 14)
	boss_l.modulate = Color("#ff7675")
	text_col.add_child(boss_l)
	var btn_row: HBoxContainer = HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_END
	btn_row.add_theme_constant_override("separation", 12)
	var need_class_chain: bool = (stage_id == "highway") or (not _trial_prompted and SaveManager.first_run_done)
	var step_state: Array[int] = [0]
	var skip_btn: Button = Button.new()
	skip_btn.text = "跳过"
	skip_btn.custom_minimum_size = Vector2(96.0, 44.0)
	UiThemeHelper.apply_slot_button(skip_btn, UiThemeHelper.TEXT_SECONDARY, UiThemeHelper.TEXT_PRIMARY, 14.0, 8.0, 2.0)
	var confirm_btn: Button = Button.new()
	confirm_btn.text = "下一步" if need_class_chain else "确认出击"
	confirm_btn.custom_minimum_size = Vector2(138.0, 44.0)
	UiThemeHelper.apply_red_button(confirm_btn, 22.0, 8.0, Color.WHITE, UiThemeHelper.TEXT_PRIMARY)
	var finish_intro: Callable = func() -> void:
		if _briefing_overlay == null:
			return
		skip_btn.disabled = true
		confirm_btn.disabled = true
		SaveManager.mark_chapter_intro_seen(stage_id)
		if not _trial_prompted and SaveManager.first_run_done:
			_dismiss_chapter_briefing(false)
			_open_class_trial_modal()
		elif _dismiss_chapter_briefing(true):
			_show_radio_toast(open_line, UiThemeHelper.TEXT_TITLE)
	var advance_intro: Callable = func() -> void:
		if _briefing_overlay == null:
			return
		if need_class_chain and step_state[0] == 0:
			step_state[0] = 1
			if _briefing_tween != null and _briefing_tween.is_valid():
				_briefing_tween.kill()
			body_l.text = str(dlg.get("protocol_brief", ""))
			body_l.visible_ratio = 0.0
			boss_l.text = "提示：选定职业路线即可开始试炼转职"
			confirm_btn.text = "选择职业" if (not _trial_prompted and SaveManager.first_run_done) else "确认出击"
			_briefing_tween = create_tween()
			_briefing_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
			_briefing_tween.tween_property(body_l, "visible_ratio", 1.0, 0.85)
			return
		finish_intro.call()
	skip_btn.pressed.connect(finish_intro)
	confirm_btn.pressed.connect(advance_intro)
	btn_row.add_child(skip_btn)
	btn_row.add_child(confirm_btn)
	text_col.add_child(btn_row)
	hbox.add_child(text_col)
	card.add_child(hbox)
	cl.add_child(card)
	add_child(cl)
	_briefing_overlay = cl
	_set_paused(true)
	_briefing_tween = create_tween()
	_briefing_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_briefing_tween.tween_property(body_l, "visible_ratio", 1.0, 1.15)

func _dismiss_chapter_briefing(resume_tree: bool = true) -> bool:
	var did_resume: bool = false
	if _briefing_tween != null and _briefing_tween.is_valid():
		_briefing_tween.kill()
	_briefing_tween = null
	if _briefing_overlay != null and is_instance_valid(_briefing_overlay):
		_briefing_overlay.queue_free()
	_briefing_overlay = null
	if resume_tree and get_tree() != null and _run_started:
		var any_modal_open: bool = (
			(_menu_overlay != null and _menu_overlay.visible)
			or (_pause_overlay != null and _pause_overlay.visible)
			or (_codex_overlay != null and _codex_overlay.visible)
			or (_upgrade_overlay != null and _upgrade_overlay.visible)
			or (_result_overlay != null and _result_overlay.visible)
		)
		if not any_modal_open:
			get_tree().paused = false
			did_resume = true
	return did_resume

func _show_infected_ending_picker() -> void:
	if _result_panel == null:
		return
	if _ending_choice_row == null:
		_ending_choice_row = HBoxContainer.new()
		_ending_choice_row.name = "InfectedEndingPicker"
		_ending_choice_row.alignment = BoxContainer.ALIGNMENT_CENTER
		_ending_choice_row.add_theme_constant_override("separation", 12)
		var btn_purify: Button = Button.new()
		var btn_throne: Button = Button.new()
		btn_purify.text = "选择真结局：过载净化"
		btn_purify.pressed.connect(func() -> void:
			if btn_purify.disabled:
				return
			btn_purify.disabled = true
			btn_throne.disabled = true
			SaveManager.unlock_ending("infected_purify")
			var ed: Dictionary = CampaignNarrative.get_ending_def("infected_purify")
			_result_summary.text += "\n 已铭刻【%s】：%s"% [str(ed["title"]), str(ed["epilogue"])]
			_hide_infected_ending_picker()
		)
		btn_throne.text = "选择真结局：血源王座"
		btn_throne.pressed.connect(func() -> void:
			if btn_throne.disabled:
				return
			btn_purify.disabled = true
			btn_throne.disabled = true
			SaveManager.unlock_ending("infected_throne")
			var ed: Dictionary = CampaignNarrative.get_ending_def("infected_throne")
			_result_summary.text += "\n 已铭刻【%s】：%s"% [str(ed["title"]), str(ed["epilogue"])]
			_hide_infected_ending_picker()
		)
		UiThemeHelper.apply_slot_button(btn_purify, UiThemeHelper.TEXT_ACCENT, UiThemeHelper.TEXT_PRIMARY, 14.0, 8.0)
		UiThemeHelper.apply_slot_button(btn_throne, UiThemeHelper.TEXT_TITLE, UiThemeHelper.TEXT_PRIMARY, 14.0, 8.0)
		_ending_choice_row.add_child(btn_purify)
		_ending_choice_row.add_child(btn_throne)
		var parent_box: Node = _result_summary.get_parent()
		if parent_box != null:
			parent_box.add_child(_ending_choice_row)
	for ch: Node in _ending_choice_row.get_children():
		if ch is Button:
			(ch as Button).disabled = false
	_ending_choice_row.visible = true

func _hide_infected_ending_picker() -> void:
	if _ending_choice_row != null:
		_ending_choice_row.visible = false


func _open_story_modal() -> void:
	if _story_overlay == null:
		_story_overlay = Control.new()
		_story_overlay.name = "StoryModalOverlay"
		_story_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
		_story_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
		var dim: ColorRect = ColorRect.new()
		dim.color = Color(0.02, 0.03, 0.05, 0.78)
		dim.set_anchors_preset(Control.PRESET_FULL_RECT)
		_story_overlay.add_child(dim)
		var center: CenterContainer = CenterContainer.new()
		center.set_anchors_preset(Control.PRESET_FULL_RECT)
		_story_overlay.add_child(center)
		_story_panel = PanelContainer.new()
		var mw: float = minf(660.0, maxf(320.0, get_viewport_rect().size.x - 32.0))
		_story_panel.custom_minimum_size = Vector2(mw, 560.0)
		_story_panel.add_theme_stylebox_override("panel", UiThemeHelper.make_wasteland_panel_style(48.0, 46.0))
		var vb: VBoxContainer = VBoxContainer.new()
		vb.add_theme_constant_override("separation", 12)
		var hdr: Label = Label.new()
		hdr.text = "剧情档案 · 零号隔离区"
		hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		hdr.add_theme_font_size_override("font_size", 26)
		hdr.modulate = UiThemeHelper.TEXT_TITLE
		vb.add_child(hdr)
		var tab_scroll: ScrollContainer = ScrollContainer.new()
		tab_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		tab_scroll.custom_minimum_size = Vector2(0.0, 54.0)
		_story_tab_row = HBoxContainer.new()
		_story_tab_row.add_theme_constant_override("separation", 8)
		tab_scroll.add_child(_story_tab_row)
		vb.add_child(tab_scroll)
		var content_scroll: ScrollContainer = ScrollContainer.new()
		content_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
		var cvb: VBoxContainer = VBoxContainer.new()
		cvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cvb.add_theme_constant_override("separation", 10)
		_story_title_lbl = Label.new()
		_story_title_lbl.add_theme_font_size_override("font_size", 22)
		_story_title_lbl.modulate = Color("#29e3ff")
		cvb.add_child(_story_title_lbl)
		_story_sub_lbl = Label.new()
		_story_sub_lbl.add_theme_font_size_override("font_size", 16)
		_story_sub_lbl.modulate = Color("#b2bec3")
		cvb.add_child(_story_sub_lbl)
		_story_boss_lbl = Label.new()
		_story_boss_lbl.add_theme_font_size_override("font_size", 16)
		_story_boss_lbl.modulate = Color("#ff7675")
		cvb.add_child(_story_boss_lbl)
		_story_body_lbl = Label.new()
		_story_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_story_body_lbl.add_theme_font_size_override("font_size", 19)
		cvb.add_child(_story_body_lbl)
		_story_lore_box = VBoxContainer.new()
		_story_lore_box.add_theme_constant_override("separation", 8)
		cvb.add_child(_story_lore_box)
		content_scroll.add_child(cvb)
		vb.add_child(content_scroll)
		var close_btn: Button = Button.new()
		close_btn.text = "关闭"
		close_btn.custom_minimum_size = Vector2(220.0, 56.0)
		close_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		close_btn.add_theme_font_size_override("font_size", 20)
		UiThemeHelper.apply_rust_steel_button(close_btn, 24.0, 12.0, Color.WHITE, UiThemeHelper.TEXT_PRIMARY)
		close_btn.pressed.connect(_close_story_modal)
		vb.add_child(close_btn)
		_story_panel.add_child(vb)
		center.add_child(_story_panel)
		if _menu_overlay != null and _menu_overlay.get_parent() != null:
			_menu_overlay.get_parent().add_child(_story_overlay)
		else:
			add_child(_story_overlay)
	_select_story_tab(_story_tab_id)
	_story_overlay.visible = true
	_animate_modal_in(_story_panel)

func _select_story_tab(tab_id: String) -> void:
	_story_tab_id = tab_id
	if _story_tab_row == null:
		return
	for ch: Node in _story_tab_row.get_children():
		ch.queue_free()
	for lc: Node in _story_lore_box.get_children():
		lc.queue_free()
	var tabs: Array[Dictionary] = CampaignNarrative.get_story_tabs_data()
	var selected: Dictionary = tabs[0]
	for td: Dictionary in tabs:
		var tid: String = str(td.get("id", "bg"))
		var st_id: String = str(td.get("stage_id", ""))
		var unlocked: bool = (tid == "bg") or SaveManager.dev_unlock_all or SaveManager.cleared_stages.has(st_id)
		var tbtn: Button = Button.new()
		tbtn.text = str(td.get("title", "")) if unlocked else ("[已锁] " + str(td.get("title", "")))
		tbtn.custom_minimum_size = Vector2(0.0, 44.0)
		tbtn.add_theme_font_size_override("font_size", 17)
		var is_cur: bool = (tid == tab_id)
		UiThemeHelper.apply_steel_button(tbtn, 14.0, 8.0, Color(1.08, 1.12, 1.18, 1.0) if is_cur else (Color.WHITE if unlocked else Color(0.55, 0.58, 0.65, 0.85)), UiThemeHelper.TEXT_TITLE if is_cur else (UiThemeHelper.TEXT_PRIMARY if unlocked else UiThemeHelper.TEXT_MUTED))
		tbtn.pressed.connect(func() -> void:
			_select_story_tab(tid)
		)
		_story_tab_row.add_child(tbtn)
		if is_cur:
			selected = td
	var sel_id: String = str(selected.get("id", "bg"))
	var sel_stage: String = str(selected.get("stage_id", ""))
	var sel_unlocked: bool = (sel_id == "bg") or SaveManager.dev_unlock_all or SaveManager.cleared_stages.has(sel_stage)
	_story_title_lbl.text = str(selected.get("title", ""))
	_story_sub_lbl.text = str(selected.get("subtitle", ""))
	var b_txt: String = str(selected.get("boss", ""))
	_story_boss_lbl.text = ("关底首领：" + b_txt) if (sel_unlocked and b_txt != "") else ""
	if sel_unlocked:
		_story_body_lbl.text = str(selected.get("body", ""))
		_story_body_lbl.modulate = Color("#eef6ff")
		var lore_ids: Array = selected.get("lore_ids", []) as Array
		if not lore_ids.is_empty():
			for lr_def: Dictionary in CampaignNarrative.get_lore_catalog():
				var lid: String = str(lr_def.get("id", ""))
				if lore_ids.has(lid) and SaveManager.is_lore_accessible(lid):
					var l_lbl: Label = Label.new()
					l_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
					l_lbl.text = "[情报] %s\n%s" % [str(lr_def.get("title", "")), str(lr_def.get("text", ""))]
					l_lbl.modulate = Color("#70f0ff")
					l_lbl.add_theme_font_size_override("font_size", 16)
					_story_lore_box.add_child(l_lbl)
	else:
		_story_body_lbl.text = "[已锁] 通关【%s】后解锁本章节完整剧情档案。" % str(selected.get("subtitle", selected.get("title", "")))
		_story_body_lbl.modulate = Color("#8f9aa6")

func _close_story_modal() -> void:
	if _story_overlay != null:
		_story_overlay.visible = false


# ============ V43.0 开发者模式 (Dev Mode) ============
func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var kev: InputEventKey = event as InputEventKey
		if kev.pressed and not kev.echo and kev.keycode == KEY_F9:
			if SaveManager.dev_mode_enabled or OS.is_debug_build() or OS.get_environment("DZ_DEV_MODE") == "1":
				SaveManager.dev_mode_enabled = true
				_refresh_dev_badge()
				if _dev_overlay != null and _dev_overlay.visible:
					_close_dev_modal()
				else:
					_open_dev_modal()

func _refresh_dev_badge() -> void:
	var active: bool = SaveManager.dev_mode_enabled or SaveManager.dev_unlock_all or SaveManager.dev_god_mode
	if active and _dev_badge_layer == null:
		_dev_badge_layer = CanvasLayer.new()
		_dev_badge_layer.layer = 95
		_dev_badge_layer.process_mode = Node.PROCESS_MODE_ALWAYS
		_dev_badge_layer.name = "DevBadgeLayer"
		_dev_badge_btn = Button.new()
		_dev_badge_btn.name = "DevBadgeButton"
		_dev_badge_btn.text = "[DEV]"
		_dev_badge_btn.focus_mode = Control.FOCUS_NONE
		_dev_badge_btn.custom_minimum_size = Vector2(108.0, 34.0)
		_dev_badge_btn.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
		_dev_badge_btn.offset_left = -124.0
		_dev_badge_btn.offset_right = -16.0
		_dev_badge_btn.offset_top = HUD_ROW3_DEV_TOP
		_dev_badge_btn.offset_bottom = HUD_ROW3_DEV_TOP + 34.0
		_dev_badge_btn.add_theme_font_size_override("font_size", 14)
		_dev_badge_btn.add_theme_color_override("font_color", UiThemeHelper.TEXT_TITLE)
		_dev_badge_btn.add_theme_color_override("font_hover_color", UiThemeHelper.TEXT_PRIMARY)
		_dev_badge_btn.add_theme_color_override("font_pressed_color", UiThemeHelper.TEXT_TITLE)
		_dev_badge_btn.add_theme_stylebox_override("normal", UiThemeHelper.make_inner_slot_style(10.0, 6.0, UiThemeHelper.TEXT_TITLE, Color(0.12, 0.09, 0.07, 0.88), 3.0))
		_dev_badge_btn.add_theme_stylebox_override("hover", UiThemeHelper.make_inner_slot_style(10.0, 6.0, UiThemeHelper.TEXT_TITLE, Color(0.19, 0.16, 0.13, 0.94), 3.0))
		_dev_badge_btn.add_theme_stylebox_override("pressed", UiThemeHelper.make_inner_slot_style(10.0, 6.0, UiThemeHelper.TEXT_TITLE, Color(0.08, 0.07, 0.05, 0.96), 3.0))
		_dev_badge_btn.pressed.connect(func() -> void:
			if _dev_modal_layer != null and _dev_modal_layer.visible:
				_close_dev_modal()
			else:
				_open_dev_modal()
		)
		_dev_badge_layer.add_child(_dev_badge_btn)
		add_child(_dev_badge_layer)
	if _dev_badge_btn != null:
		_dev_badge_btn.visible = active
		if SaveManager.dev_god_mode:
			_dev_badge_btn.text = "[DEV · GOD]"
		elif SaveManager.dev_unlock_all:
			_dev_badge_btn.text = "[DEV · ALL]"
		else:
			_dev_badge_btn.text = "[DEV]"

func _refresh_dev_modal_state() -> void:
	if _dev_unlock_btn != null:
		var u_on: bool = SaveManager.dev_unlock_all
		_dev_unlock_btn.text = "全解锁预览：已开启（点击关闭）" if u_on else "全解锁预览：已关闭（点击开启）"
		UiThemeHelper.apply_wasteland_slot_button(_dev_unlock_btn, UiThemeHelper.TEXT_ACCENT if u_on else UiThemeHelper.TEXT_MUTED, UiThemeHelper.TEXT_ACCENT if u_on else UiThemeHelper.TEXT_PRIMARY, 18.0, 10.0)
	if _dev_god_btn != null:
		var g_on: bool = SaveManager.dev_god_mode
		_dev_god_btn.text = "局内无敌：已开启" if g_on else "局内无敌：已关闭"
		UiThemeHelper.apply_wasteland_slot_button(_dev_god_btn, UiThemeHelper.TEXT_ACCENT if g_on else UiThemeHelper.TEXT_MUTED, UiThemeHelper.TEXT_POSITIVE if g_on else UiThemeHelper.TEXT_PRIMARY, 18.0, 10.0)
	for b: Button in _dev_in_run_btns:
		if b != null:
			b.disabled = not _run_started

func _dev_skip_to_boss() -> void:
	if not _run_started or spawner == null:
		_show_banner("[DEV] 需进入战斗后使用一键跳 Boss")
		return
	var bid: String = StageBiomeSystem.normalize_id(_active_biome_id)
	if spawner.active_boss != null and is_instance_valid(spawner.active_boss) and spawner.active_boss.active:
		_show_banner("[DEV] 当前已有存活 Boss，请先击败后推进下一阶段")
		return
	if bid == "zero_hive":
		if spawner._boss_rush_stage < 3:
			spawner.spawn_mid_boss(1 if spawner._boss_rush_stage == 0 else 2)
			_show_banner("[DEV] 已触发零号母巢阶段 %d Boss" % (spawner._boss_rush_stage + 1))
		else:
			spawner.spawn_final_boss_now()
			_show_banner("[DEV] 已触发终极 Boss 过载母体")
	else:
		spawner.spawn_final_boss_now()
		_show_banner("[DEV] 已触发当前章节 Boss")

func _open_dev_modal() -> void:
	if _dev_overlay == null:
		_dev_overlay = Control.new()
		_dev_overlay.name = "DevModalOverlay"
		_dev_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
		_dev_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
		var dim: ColorRect = ColorRect.new()
		dim.color = Color(0.02, 0.03, 0.05, 0.80)
		dim.set_anchors_preset(Control.PRESET_FULL_RECT)
		_dev_overlay.add_child(dim)
		var center: CenterContainer = CenterContainer.new()
		center.set_anchors_preset(Control.PRESET_FULL_RECT)
		_dev_overlay.add_child(center)
		_dev_panel = PanelContainer.new()
		var mw: float = minf(620.0, maxf(320.0, get_viewport_rect().size.x - 36.0))
		_dev_panel.custom_minimum_size = Vector2(mw, 560.0)
		_dev_panel.add_theme_stylebox_override("panel", UiThemeHelper.make_wasteland_panel_style(48.0, 46.0))
		var vb: VBoxContainer = VBoxContainer.new()
		vb.add_theme_constant_override("separation", 10)
		var hdr_plaque: PanelContainer = PanelContainer.new()
		hdr_plaque.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		hdr_plaque.add_theme_stylebox_override("panel", UiThemeHelper.make_header_plaque_style(28.0, 8.0))
		var hdr: Label = Label.new()
		hdr.text = "开发者模式 [DEV]"
		hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		hdr.add_theme_font_size_override("font_size", 22)
		hdr.add_theme_color_override("font_color", UiThemeHelper.TEXT_TITLE)
		hdr.add_theme_constant_override("outline_size", 3)
		hdr.add_theme_color_override("font_outline_color", UiThemeHelper.UI_OUTLINE_COLOR)
		hdr_plaque.add_child(hdr)
		vb.add_child(hdr_plaque)

		var ga_lbl: Label = Label.new()
		ga_lbl.text = "> A. 全解锁预览（内存态，不改正式档）"
		ga_lbl.add_theme_font_size_override("font_size", 16)
		ga_lbl.modulate = UiThemeHelper.TEXT_SECONDARY
		vb.add_child(ga_lbl)
		_dev_unlock_btn = Button.new()
		_dev_unlock_btn.custom_minimum_size = Vector2(0.0, 48.0)
		_dev_unlock_btn.add_theme_font_size_override("font_size", 17)
		UiThemeHelper.apply_wasteland_slot_button(_dev_unlock_btn, UiThemeHelper.TEXT_ACCENT if SaveManager.dev_unlock_all else UiThemeHelper.TEXT_MUTED, UiThemeHelper.TEXT_ACCENT if SaveManager.dev_unlock_all else UiThemeHelper.TEXT_PRIMARY, 18.0, 10.0)
		_dev_unlock_btn.pressed.connect(func() -> void:
			SaveManager.dev_unlock_all = not SaveManager.dev_unlock_all
			_refresh_dev_badge()
			_refresh_dev_modal_state()
			_refresh_biome_selector()
			if _story_overlay != null and _story_overlay.visible:
				_select_story_tab(_story_tab_id)
			_show_banner("[DEV] 全解锁预览已" + ("开启" if SaveManager.dev_unlock_all else "关闭"))
		)
		vb.add_child(_dev_unlock_btn)

		var gb_lbl: Label = Label.new()
		gb_lbl.text = "> B. 一次性测试工具（主动点击写入存档）"
		gb_lbl.add_theme_font_size_override("font_size", 16)
		gb_lbl.modulate = UiThemeHelper.TEXT_SECONDARY
		vb.add_child(gb_lbl)
		var reset_intro_btn: Button = Button.new()
		reset_intro_btn.text = "重置首进引导（渡鸦两步对话）"
		reset_intro_btn.custom_minimum_size = Vector2(0.0, 46.0)
		reset_intro_btn.add_theme_font_size_override("font_size", 16)
		UiThemeHelper.apply_wasteland_slot_button(reset_intro_btn, UiThemeHelper.TEXT_MUTED, UiThemeHelper.TEXT_PRIMARY, 18.0, 10.0)
		reset_intro_btn.pressed.connect(func() -> void:
			SaveManager.dev_reset_chapter_intros()
			_trial_prompted = false
			_show_banner("[DEV] 已重置全部章节首进引导")
		)
		vb.add_child(reset_intro_btn)

		var add_coin_btn: Button = Button.new()
		add_coin_btn.text = "+10000 废土币"
		add_coin_btn.custom_minimum_size = Vector2(0.0, 46.0)
		add_coin_btn.add_theme_font_size_override("font_size", 16)
		UiThemeHelper.apply_wasteland_slot_button(add_coin_btn, UiThemeHelper.RARITY_LEGEND, UiThemeHelper.TEXT_TITLE, 18.0, 10.0)
		add_coin_btn.pressed.connect(func() -> void:
			SaveManager.dev_add_scrap_coins(10000)
			_refresh_talent_menu()
			_show_banner("[DEV] 已发放 +10000 废土币")
		)
		vb.add_child(add_coin_btn)

		var gc_lbl: Label = Label.new()
		gc_lbl.text = "> C. 局内快捷调试（仅战斗中可用）"
		gc_lbl.add_theme_font_size_override("font_size", 16)
		gc_lbl.modulate = UiThemeHelper.TEXT_SECONDARY
		vb.add_child(gc_lbl)
		_dev_in_run_btns.clear()

		_dev_god_btn = Button.new()
		_dev_god_btn.custom_minimum_size = Vector2(0.0, 46.0)
		_dev_god_btn.add_theme_font_size_override("font_size", 16)
		UiThemeHelper.apply_wasteland_slot_button(_dev_god_btn, UiThemeHelper.TEXT_ACCENT if SaveManager.dev_god_mode else UiThemeHelper.TEXT_MUTED, UiThemeHelper.TEXT_POSITIVE if SaveManager.dev_god_mode else UiThemeHelper.TEXT_PRIMARY, 18.0, 10.0)
		_dev_god_btn.pressed.connect(func() -> void:
			SaveManager.dev_god_mode = not SaveManager.dev_god_mode
			_refresh_dev_badge()
			_refresh_dev_modal_state()
			_show_banner("[DEV] 局内无敌已" + ("开启" if SaveManager.dev_god_mode else "关闭"))
		)
		vb.add_child(_dev_god_btn)
		_dev_in_run_btns.append(_dev_god_btn)

		var trial_btn: Button = Button.new()
		trial_btn.text = "一键拉满一转门槛"
		trial_btn.custom_minimum_size = Vector2(0.0, 46.0)
		trial_btn.add_theme_font_size_override("font_size", 16)
		UiThemeHelper.apply_wasteland_slot_button(trial_btn, UiThemeHelper.TEXT_MUTED, UiThemeHelper.TEXT_PRIMARY, 18.0, 10.0)
		trial_btn.pressed.connect(func() -> void:
			if classes != null:
				classes.trial_kill_count = maxi(classes.trial_kill_count, classes.trial_kill_goal)
			if player != null and classes != null:
				player.level = maxi(player.level, classes.trial_lv_goal)
			_show_banner("[DEV] 已拉满一转击杀与等级门槛")
		)
		vb.add_child(trial_btn)
		_dev_in_run_btns.append(trial_btn)

		var inf_btn: Button = Button.new()
		inf_btn.text = "一键异变零号感染者"
		inf_btn.custom_minimum_size = Vector2(0.0, 46.0)
		inf_btn.add_theme_font_size_override("font_size", 16)
		UiThemeHelper.apply_wasteland_slot_button(inf_btn, UiThemeHelper.RARITY_LEGEND, UiThemeHelper.TEXT_PRIMARY, 18.0, 10.0)
		inf_btn.pressed.connect(func() -> void:
			if _run_started and classes != null:
				_close_dev_modal(true)
				_on_select_class_trial("infected")
		)
		vb.add_child(inf_btn)
		_dev_in_run_btns.append(inf_btn)

		var boss_btn: Button = Button.new()
		boss_btn.text = "一键跳到 Boss / 下一阶段"
		boss_btn.custom_minimum_size = Vector2(0.0, 46.0)
		boss_btn.add_theme_font_size_override("font_size", 16)
		UiThemeHelper.apply_wasteland_slot_button(boss_btn, UiThemeHelper.RARITY_LEGEND, UiThemeHelper.TEXT_PRIMARY, 18.0, 10.0)
		boss_btn.pressed.connect(func() -> void:
			_close_dev_modal(true)
			_dev_skip_to_boss()
		)
		vb.add_child(boss_btn)
		_dev_in_run_btns.append(boss_btn)

		var close_btn: Button = Button.new()
		close_btn.text = "关闭"
		close_btn.custom_minimum_size = Vector2(220.0, 56.0)
		close_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		close_btn.add_theme_font_size_override("font_size", 20)
		UiThemeHelper.apply_rust_steel_button(close_btn, 24.0, 12.0, Color.WHITE, UiThemeHelper.TEXT_PRIMARY)
		close_btn.pressed.connect(_close_dev_modal)
		vb.add_child(close_btn)

		_dev_panel.add_child(vb)
		center.add_child(_dev_panel)
		if _dev_modal_layer == null:
			_dev_modal_layer = CanvasLayer.new()
			_dev_modal_layer.name = "DevModalLayer"
			_dev_modal_layer.layer = 100
			_dev_modal_layer.process_mode = Node.PROCESS_MODE_ALWAYS
			add_child(_dev_modal_layer)
		_dev_modal_layer.add_child(_dev_overlay)
	if not _dev_from_pause:
		_dev_prev_paused = get_tree().paused
		if _run_started:
			_set_paused(true)
	_refresh_dev_modal_state()
	_refresh_dev_badge()
	if _dev_modal_layer != null:
		_dev_modal_layer.visible = true
	_dev_overlay.visible = true
	_animate_modal_in(_dev_panel)

func _close_dev_modal(force_resume: bool = false) -> void:
	if _dev_panel != null and _dev_panel.has_meta("_modal_tween"):
		var old_tw: Tween = _dev_panel.get_meta("_modal_tween") as Tween
		if old_tw != null and old_tw.is_valid():
			old_tw.kill()
		_dev_panel.modulate.a = 1.0
		_dev_panel.scale = Vector2.ONE
	if _dev_overlay != null:
		_dev_overlay.visible = false
	if _dev_modal_layer != null:
		_dev_modal_layer.visible = false
	var came_from_pause: bool = _dev_from_pause
	var prev_paused: bool = _dev_prev_paused
	_dev_from_pause = false
	_dev_prev_paused = false
	if force_resume:
		if _pause_overlay != null:
			_pause_overlay.visible = false
		get_tree().paused = false
	elif came_from_pause and _pause_overlay != null and _run_started:
		_pause_overlay.visible = true
		_set_paused(true)
	else:
		get_tree().paused = prev_paused

func _show_endless_loop_card(new_loop: int, bonus_score: int) -> void:
	if _endless_card_layer == null:
		_endless_card_layer = CanvasLayer.new()
		_endless_card_layer.layer = 15
		_endless_card_layer.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(_endless_card_layer)
	if _endless_card_panel != null and is_instance_valid(_endless_card_panel):
		_endless_card_panel.queue_free()
	if _endless_card_tween != null and _endless_card_tween.is_valid():
		_endless_card_tween.kill()

	var loop_exp: float = minf(float(maxi(0, new_loop - 1)), 8.0)
	var hp_m: float = pow(2.15, loop_exp)
	var dmg_m: float = pow(1.30, loop_exp)
	var spd_pct: int = int(roundf(0.06 * float(maxi(0, new_loop - 1)) * 100.0))
	var fast_pct: int = int(roundf((1.0 - maxf(0.65, 1.0 - float(maxi(0, new_loop - 1)) * 0.1)) * 100.0))
	var elite_hp_m: float = hp_m * pow(1.20, loop_exp)
	var boss_hp_m: float = pow(1.85, loop_exp)
	var score_m: float = 1.0 + float(maxi(0, new_loop - 1)) * 0.65
	var coin_m: float = 1.70 + float(maxi(0, new_loop - 1)) * 0.30
	var accent: Color = Color("#ffa94d") if new_loop == 2 else Color("#ff4f5e")

	_endless_card_panel = PanelContainer.new()
	var ec_top: float = HUD_ROW4_BOSS_CLEAR_TOP if (_boss_hud != null and _boss_hud.visible) else HUD_ROW4_TOP
	_endless_card_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_endless_card_panel.offset_left = HUD_SLOT_MIN_LEFT
	_endless_card_panel.offset_right = -HUD_RAIL_RESERVE
	_endless_card_panel.offset_top = ec_top
	_endless_card_panel.offset_bottom = ec_top + 156.0
	_endless_card_panel.add_theme_stylebox_override("panel", _make_milestone_flat_style(Color(0.08, 0.05, 0.10, 0.90), accent, 2, 12, 20.0, 14.0))
	_endless_card_panel.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed:
			if _endless_card_tween != null and _endless_card_tween.is_valid():
				_endless_card_tween.kill()
			if _endless_card_panel != null:
				_endless_card_panel.visible = false
			_relayout_row4_notices()
	)
	var vb: VBoxContainer = VBoxContainer.new()
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_theme_constant_override("separation", 6)
	_endless_card_panel.add_child(vb)

	var t_lbl: Label = Label.new()
	t_lbl.text = "无尽第 %d 周目 · 过载升级" % new_loop
	t_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t_lbl.add_theme_font_size_override("font_size", 22)
	t_lbl.modulate = accent
	vb.add_child(t_lbl)

	var l1: Label = Label.new()
	l1.text = "敌军血量 ×%.2f · 伤害 ×%.2f · 移速 +%d%% · 刷怪快 %d%%" % [hp_m, dmg_m, spd_pct, fast_pct]
	l1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l1.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l1.add_theme_font_size_override("font_size", 15)
	l1.modulate = Color("#eef4f8")
	vb.add_child(l1)

	var l2: Label = Label.new()
	l2.text = "全精英池解锁 / 韧性霸体（血量 ×%.2f）· Boss ×%.2f" % [elite_hp_m, boss_hp_m]
	l2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l2.add_theme_font_size_override("font_size", 15)
	l2.modulate = Color("#ffd43b")
	vb.add_child(l2)

	var l3: Label = Label.new()
	l3.text = "得分 ×%.2f · 结算废土币倍率 %.1f× · 额外 +%d 分" % [score_m, coin_m, bonus_score]
	l3.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l3.add_theme_font_size_override("font_size", 14)
	l3.modulate = Color("#38d9a9")
	vb.add_child(l3)

	_endless_card_layer.add_child(_endless_card_panel)
	_relayout_row4_notices()
	_endless_card_panel.modulate.a = 0.0
	_endless_card_tween = create_tween()
	_endless_card_tween.tween_property(_endless_card_panel, "modulate:a", 1.0, 0.25)
	_endless_card_tween.tween_interval(3.55)
	_endless_card_tween.tween_property(_endless_card_panel, "modulate:a", 0.0, 0.40)
	_endless_card_tween.tween_callback(func() -> void:
		if _endless_card_panel != null and is_instance_valid(_endless_card_panel):
			_endless_card_panel.visible = false
		_relayout_row4_notices()
	)

func _ensure_boss_intro_layer() -> void:
	if _boss_intro_layer != null:
		return
	_boss_intro_layer = CanvasLayer.new()
	_boss_intro_layer.layer = 9
	_boss_intro_layer.visible = false
	_boss_intro_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_boss_intro_layer)

	var click_catch: Control = Control.new()
	click_catch.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	click_catch.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed:
			_reset_boss_intro_fx()
	)
	_boss_intro_layer.add_child(click_catch)

	_boss_intro_top_bar = ColorRect.new()
	_boss_intro_top_bar.color = Color(0.02, 0.02, 0.04, 0.96)
	_boss_intro_top_bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_boss_intro_top_bar.offset_top = -140.0
	_boss_intro_top_bar.offset_bottom = 0.0
	_boss_intro_top_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boss_intro_layer.add_child(_boss_intro_top_bar)

	_boss_intro_bot_bar = ColorRect.new()
	_boss_intro_bot_bar.color = Color(0.02, 0.02, 0.04, 0.96)
	_boss_intro_bot_bar.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_boss_intro_bot_bar.offset_top = 0.0
	_boss_intro_bot_bar.offset_bottom = 140.0
	_boss_intro_bot_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boss_intro_layer.add_child(_boss_intro_bot_bar)

	_boss_intro_strip = PanelContainer.new()
	_boss_intro_strip.set_anchors_and_offsets_preset(Control.PRESET_HCENTER_WIDE)
	_boss_intro_strip.anchor_top = 0.42
	_boss_intro_strip.anchor_bottom = 0.56
	_boss_intro_strip.offset_left = 0.0
	_boss_intro_strip.offset_right = 0.0
	_boss_intro_strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boss_intro_strip.add_theme_stylebox_override("panel", _make_milestone_flat_style(Color(0.24, 0.03, 0.07, 0.92), Color("#ff3358"), 2, 0, 24.0, 12.0))
	_boss_intro_layer.add_child(_boss_intro_strip)

	var sb_v: VBoxContainer = VBoxContainer.new()
	sb_v.alignment = BoxContainer.ALIGNMENT_CENTER
	sb_v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boss_intro_strip.add_child(sb_v)

	_boss_intro_title = Label.new()
	_boss_intro_title.text = "WARNING · 高危目标接近"
	_boss_intro_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_boss_intro_title.add_theme_font_size_override("font_size", 24)
	_boss_intro_title.modulate = Color("#ffd43b")
	sb_v.add_child(_boss_intro_title)

	_boss_intro_sub = Label.new()
	_boss_intro_sub.text = ""
	_boss_intro_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_boss_intro_sub.add_theme_font_size_override("font_size", 20)
	_boss_intro_sub.modulate = Color.WHITE
	sb_v.add_child(_boss_intro_sub)

func _play_boss_intro_fx(boss_unit: ZombieUnit, full_cinematic: bool) -> void:
	_ensure_boss_intro_layer()
	_reset_boss_intro_fx()
	_trigger_boss_screen_flash(Color(1.0, 0.22, 0.32, 0.32), 0.35)
	_boss_intro_layer.visible = true
	_boss_intro_title.text = "WARNING · 高危目标接近" if full_cinematic else "ALERT · 首领接近"
	_boss_intro_sub.text = boss_unit.display_name if boss_unit != null else "未知目标"
	_boss_intro_strip.modulate.a = 0.0

	var vp_h: float = maxf(640.0, get_viewport_rect().size.y)
	var bar_h: float = vp_h * 0.10

	_boss_intro_tween = create_tween()
	if full_cinematic:
		_boss_intro_top_bar.visible = true
		_boss_intro_bot_bar.visible = true
		_boss_intro_top_bar.offset_top = -bar_h
		_boss_intro_top_bar.offset_bottom = 0.0
		_boss_intro_bot_bar.offset_top = 0.0
		_boss_intro_bot_bar.offset_bottom = bar_h
		_boss_intro_tween.tween_property(_boss_intro_top_bar, "offset_bottom", bar_h, 0.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		_boss_intro_tween.parallel().tween_property(_boss_intro_top_bar, "offset_top", 0.0, 0.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		_boss_intro_tween.parallel().tween_property(_boss_intro_bot_bar, "offset_top", -bar_h, 0.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		_boss_intro_tween.parallel().tween_property(_boss_intro_bot_bar, "offset_bottom", 0.0, 0.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		_boss_intro_tween.parallel().tween_property(_boss_intro_strip, "modulate:a", 1.0, 0.28)
		if boss_unit != null and is_instance_valid(boss_unit):
			_boss_intro_unit = boss_unit
			_boss_intro_base_scale = boss_unit.scale
			var base_sc: Vector2 = _boss_intro_base_scale
			boss_unit.scale = base_sc * 1.55
			_boss_intro_tween.tween_property(boss_unit, "scale", base_sc * 0.92, 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			_boss_intro_tween.tween_property(boss_unit, "scale", base_sc, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_boss_intro_tween.tween_interval(0.32)
		_boss_intro_tween.tween_property(_boss_intro_strip, "modulate:a", 0.0, 0.28)
		_boss_intro_tween.parallel().tween_property(_boss_intro_top_bar, "offset_bottom", 0.0, 0.32)
		_boss_intro_tween.parallel().tween_property(_boss_intro_top_bar, "offset_top", -bar_h, 0.32)
		_boss_intro_tween.parallel().tween_property(_boss_intro_bot_bar, "offset_top", 0.0, 0.32)
		_boss_intro_tween.parallel().tween_property(_boss_intro_bot_bar, "offset_bottom", bar_h, 0.32)
		_boss_intro_tween.tween_callback(func() -> void:
			_reset_boss_intro_fx()
			if _boss_hud != null:
				_boss_hud.play_charge_in(0.35)
		)
		if camera != null:
			_boss_intro_cam_tween = create_tween()
			_boss_intro_cam_tween.tween_property(camera, "zoom", Vector2(0.90, 0.90), 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			_boss_intro_cam_tween.tween_interval(0.32)
			_boss_intro_cam_tween.tween_property(camera, "zoom", Vector2.ONE, 0.40).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	else:
		_boss_intro_top_bar.visible = false
		_boss_intro_bot_bar.visible = false
		_boss_intro_tween.tween_property(_boss_intro_strip, "modulate:a", 1.0, 0.16)
		_boss_intro_tween.tween_interval(0.28)
		_boss_intro_tween.tween_property(_boss_intro_strip, "modulate:a", 0.0, 0.18)
		_boss_intro_tween.tween_callback(_reset_boss_intro_fx)
		if camera != null:
			_boss_intro_cam_tween = create_tween()
			_boss_intro_cam_tween.tween_property(camera, "zoom", Vector2(0.95, 0.95), 0.16)
			_boss_intro_cam_tween.tween_property(camera, "zoom", Vector2.ONE, 0.30)

func _reset_boss_intro_fx() -> void:
	if _boss_intro_tween != null and _boss_intro_tween.is_valid():
		_boss_intro_tween.kill()
	_boss_intro_tween = null
	if _boss_intro_cam_tween != null and _boss_intro_cam_tween.is_valid():
		_boss_intro_cam_tween.kill()
	_boss_intro_cam_tween = null
	if _boss_intro_unit != null and is_instance_valid(_boss_intro_unit):
		_boss_intro_unit.scale = _boss_intro_base_scale
	_boss_intro_unit = null
	if _boss_intro_layer != null:
		_boss_intro_layer.visible = false
	if camera != null:
		camera.zoom = Vector2.ONE
		camera.offset = Vector2.ZERO

func _set_paused(p: bool) -> void:
	if p and _boss_intro_layer != null and _boss_intro_layer.visible:
		_reset_boss_intro_fx()
	get_tree().paused = p

func _exit_tree() -> void:
	_reset_boss_intro_fx()
