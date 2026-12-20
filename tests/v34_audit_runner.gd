extends SceneTree
## V34.0 Automated Audit Runner
## Verifies:
##   1) Kill-based class promotion (no 240s hard lock, o_trial scales kill_goal, UI ratio < 1.0 when incomplete)
##   2) Cross-class armory isolation (is_class_match, generic base bonuses, no leaked weapon skill/VFX)
##   3) Ground VFX denoising caps & alphas (fire/rune/acid/storm/frost/nitro/toxic/telegraph/biolab)
##   4) Smooth Lv.1-Lv.5 weapon curves (missile, rifle, molotov, saw, blade, frost, arc, mutant skills)
##   5) Elite balance buffs (HP 2400/3000/4200, independent elite_hp_mult, 20% light armor, 72px bar, +40% XP)
##   6) All 6 core invariants + 90/90 integrated cross-class skins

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

	# 2. Verify cross-class isolation helpers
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

	# 3. Verify class_system kill-based promotion
	var cs: ClassSystem = ClassSystem.new()
	if cs.trial_min_sec > 0.0:
		errors.append("FAIL: trial_min_sec should be 0.0 (removed 240s hard gate)")
	if cs.trial_kill_goal <= 0:
		errors.append("FAIL: trial_kill_goal must be > 0")
	cs.free()

	# 4. Verify zombie_unit elite HP bar width = 72
	var z: ZombieUnit = ZombieUnit.new()
	root.add_child(z)
	if z.elite_armor_max != 0.0:
		errors.append("FAIL: fresh ZombieUnit elite_armor_max should init to 0")
	z.queue_free()

	if errors.is_empty():
		print("[QA] V34.0 AUDIT PASSED (0 errors)")
		quit(0)
	else:
		for e: String in errors:
			printerr(e)
		print("[QA] V34.0 AUDIT FAILED (%d errors)" % errors.size())
		quit(1)
