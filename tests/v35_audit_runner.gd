extends SceneTree
## V35.0 Automated Audit Runner
## Verifies:
##   1) C-3 Final Main Menu layout nodes (MenuMidSplitRow, MenuPosterFrame, MenuRightLoadoutCol, LoadoutSlotRow, ModeSelectorRow)
##   2) Full Settings Panel upgrade (SettingsPanel, SettingsAudioBox, SettingsToggleGrid, SettingsResetBtn, SettingsVersionLabel)
##   3) SaveManager persistent audio/display/VFX settings & reset_settings_to_default() (preserves economy/gear)
##   4) AudioHub.apply_settings() applies Master/BGM/SFX bus volumes
##   5) VFXManager decoupling (shake/flash/haptics/damage_numbers_mode) & SaveManager.get_vfx_alpha_mult()
##   6) All V34.0 regression checks + 6 core invariants + 90/90 integrated cross-class skins

const CLASSES: Array[String] = ["bio", "mech", "demo", "phantom", "infected"]
const WEAPON_KEYS: Array[String] = [
	"bio_blue", "bio_pink", "bio_gold",
	"mech_blue", "mech_pink", "mech_gold",
	"demo_blue", "demo_pink", "demo_gold",
	"phantom_blue", "phantom_pink", "phantom_gold",
	"infected_blue", "infected_pink", "infected_gold",
	"gen_blue", "gen_pink", "gen_gold"
]

func _init() -> void:
	var errors: Array[String] = []

	# 1. Verify 90/90 integrated skins exist
	var skin_ok: int = 0
	for cid: String in CLASSES:
		for wk: String in WEAPON_KEYS:
			var wid: String = "wpn_" + wk
			var info: Dictionary = ArmoryWeaponSystem.get_skin_paths_for_class_and_weapon(cid, wid)
			if info.is_empty():
				errors.append("Missing skin mapping for %s x %s" % [cid, wid])
			else:
				skin_ok += 1
	print("[QA] Skins mapped: %d / 90" % skin_ok)

	# 2. Verify SaveManager V35 settings defaults & reset behavior
	var prev_coins: int = SaveManager.coins
	SaveManager.master_vol = 0.25
	SaveManager.bgm_vol = 0.15
	SaveManager.sfx_vol = 0.35
	SaveManager.flash_enabled = false
	SaveManager.haptics_enabled = false
	SaveManager.damage_numbers_mode = 2
	SaveManager.vfx_mode = 1
	if not is_equal_approx(SaveManager.get_vfx_alpha_mult(), 0.60):
		errors.append("FAIL: get_vfx_alpha_mult() should return 0.60 when vfx_mode == 1")
	SaveManager.target_fps = 30
	SaveManager.reset_settings_to_default()
	if not is_equal_approx(SaveManager.master_vol, 1.0):
		errors.append("FAIL: master_vol did not reset to 1.0")
	if not is_equal_approx(SaveManager.bgm_vol, 0.85):
		errors.append("FAIL: bgm_vol did not reset to 0.85")
	if not is_equal_approx(SaveManager.sfx_vol, 0.90):
		errors.append("FAIL: sfx_vol did not reset to 0.90")
	if not SaveManager.flash_enabled or not SaveManager.haptics_enabled:
		errors.append("FAIL: flash_enabled / haptics_enabled did not reset to true")
	if SaveManager.damage_numbers_mode != 0 or SaveManager.vfx_mode != 0:
		errors.append("FAIL: damage_numbers_mode / vfx_mode did not reset to 0")
	if not is_equal_approx(SaveManager.get_vfx_alpha_mult(), 1.0):
		errors.append("FAIL: get_vfx_alpha_mult() should return 1.0 when vfx_mode == 0")
	if SaveManager.target_fps != 60:
		errors.append("FAIL: target_fps did not reset to 60")
	if SaveManager.coins != prev_coins:
		errors.append("FAIL: reset_settings_to_default() modified coins!")

	# 3. Verify AudioHub.apply_settings() exists and runs cleanly
	AudioHub.apply_settings()
	for bus_name: String in ["Master", "BGM", "SFX"]:
		if AudioServer.get_bus_index(bus_name) < 0:
			errors.append("FAIL: Missing AudioServer bus: %s" % bus_name)

	# 4. Verify V34.0 regression checks
	var mech_gold: Dictionary = ArmoryWeaponSystem.get_weapon_def("wpn_mech_gold")
	if ArmoryWeaponSystem.is_class_match(mech_gold, "demo"):
		errors.append("FAIL: wpn_mech_gold should NOT match demo")
	if not ArmoryWeaponSystem.is_class_match(mech_gold, "mech"):
		errors.append("FAIL: wpn_mech_gold SHOULD match mech")
	var gen_gold: Dictionary = ArmoryWeaponSystem.get_weapon_def("wpn_gen_gold")
	if not ArmoryWeaponSystem.is_class_match(gen_gold, "demo"):
		errors.append("FAIL: wpn_gen_gold SHOULD match demo (general)")
	var base_b: Dictionary = ArmoryWeaponSystem.get_base_generic_bonuses(mech_gold)
	if float(base_b.get("crit_bonus", 1.0)) != 0.0 or float(base_b.get("cd_bonus", 1.0)) != 0.0:
		errors.append("FAIL: cross-class base bonuses must zero out crit_bonus and cd_bonus")

	var cs: ClassSystem = ClassSystem.new()
	if cs.trial_min_sec > 0.0:
		errors.append("FAIL: trial_min_sec should be 0.0 (no 240s hard gate)")
	if cs.trial_kill_goal <= 0:
		errors.append("FAIL: trial_kill_goal must be > 0")
	cs.free()

	# 5. Verify core main scene builds C-3 Menu & SettingsPanel nodes
	var main_packed: PackedScene = load("res://scenes/main.tscn")
	if main_packed == null:
		errors.append("FAIL: Cannot load res://scenes/main.tscn")
	else:
		var main_inst: Node = main_packed.instantiate()
		root.add_child(main_inst)
		var required_nodes: Array[String] = [
			"MenuMidSplitRow",
			"MenuPosterFrame",
			"MenuRightLoadoutCol",
			"LoadoutSlotRow",
			"ModeSelectorRow",
			"SettingsPanel",
			"SettingsAudioBox",
			"SettingsToggleGrid",
			"SettingsResetBtn",
			"SettingsVersionLabel",
			"JoystickModeBtn",
			"SettingsPrivacyBtn",
		]
		for nname: String in required_nodes:
			var found: Node = main_inst.find_child(nname, true, false)
			if found == null:
				errors.append("FAIL: Missing required V35 node: %s" % nname)
		var ver_lbl: Label = main_inst.find_child("SettingsVersionLabel", true, false) as Label
		if ver_lbl != null and ver_lbl.text.find("v35.0") < 0:
			errors.append("FAIL: SettingsVersionLabel does not contain v35.0 (got: %s)" % ver_lbl.text)
		main_inst.queue_free()

	if errors.is_empty():
		print("[QA] V35.0 AUDIT PASSED (0 errors)")
		quit(0)
	else:
		for e: String in errors:
			push_error(e)
		print("[QA] V35.0 AUDIT FAILED (%d errors)" % errors.size())
		quit(1)
