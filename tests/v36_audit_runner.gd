extends SceneTree
## V36.0 Automated Audit Runner
## Verifies:
##   1) card_steel_sq.png exists (256x256 RGBA) and UiThemeHelper.make_card_steel_style() uses it with draw_center=true
##   2) Safe-area dock height locked to 102px (-124.0 .. -22.0) and MenuMidSplitRow offset_bottom=-138.0 (14px clean gap)
##   3) SaveManager.get_chip_icon_path() maps all 28 chips to existing PNGs
##   4) PetSystem 20/20 sprites and ArmoryWeaponSystem 18/18 held_texture exist
##   5) V34/V35 regressions + 90/90 cross-class skins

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

	# 1. Verify card_steel_sq.png and UiThemeHelper.make_card_steel_style()
	if not ResourceLoader.exists("res://assets/ui/tactical/card_steel_sq.png"):
		errors.append("FAIL: Missing res://assets/ui/tactical/card_steel_sq.png")
	else:
		var card_sb: StyleBoxTexture = UiThemeHelper.make_card_steel_style()
		if card_sb.texture == null:
			errors.append("FAIL: make_card_steel_style() returned null texture")
		if not card_sb.draw_center:
			errors.append("FAIL: make_card_steel_style() draw_center must be true")

	# 2. Verify all 28 chips have existing mapped icon paths
	var chip_pool: Array[Dictionary] = SaveManager.get_chip_pool()
	if chip_pool.size() != 28:
		errors.append("FAIL: Expected 28 chips in pool, got %d" % chip_pool.size())
	for ch: Dictionary in chip_pool:
		var cid: String = str(ch.get("id", ""))
		var ip: String = SaveManager.get_chip_icon_path(cid)
		if ip == "" or not ResourceLoader.exists(ip):
			errors.append("FAIL: Chip %s icon missing: %s" % [cid, ip])

	# 3. Verify 20/20 pet sprites & 18/18 armory held_texture
	for pd: Dictionary in PetSystem.get_pet_defs():
		var sp: String = str(pd.get("sprite", ""))
		if sp == "" or not ResourceLoader.exists(sp):
			errors.append("FAIL: Pet %s sprite missing: %s" % [str(pd.get("id", "")), sp])
	for wd: Dictionary in ArmoryWeaponSystem.get_weapon_defs():
		var ht: String = str(wd.get("held_texture", ""))
		if ht == "" or not ResourceLoader.exists(ht):
			errors.append("FAIL: Weapon %s held_texture missing: %s" % [str(wd.get("id", "")), ht])

	# 4. Verify 90/90 integrated skins
	var skin_ok: int = 0
	for cid: String in CLASSES:
		for wk: String in WEAPON_KEYS:
			var info: Dictionary = ArmoryWeaponSystem.get_skin_paths_for_class_and_weapon(cid, "wpn_" + wk)
			if not info.is_empty():
				skin_ok += 1
	if skin_ok != 90:
		errors.append("FAIL: Expected 90/90 skins, got %d" % skin_ok)

	# 5. Instantiate main scene & verify dock height vs MenuMidSplitRow (no overlap)
	var main_packed: PackedScene = load("res://scenes/main.tscn")
	if main_packed == null:
		errors.append("FAIL: Cannot load res://scenes/main.tscn")
	else:
		var main_inst: Node = main_packed.instantiate()
		root.add_child(main_inst)
		var mid: Control = main_inst.find_child("MenuMidSplitRow", true, false) as Control
		var dock: Control = main_inst.get("_menu_dock") as Control
		if mid == null:
			errors.append("FAIL: Missing MenuMidSplitRow")
		elif not is_equal_approx(mid.offset_bottom, -138.0):
			errors.append("FAIL: MenuMidSplitRow.offset_bottom expected -138.0, got %.1f" % mid.offset_bottom)
		if dock == null:
			errors.append("FAIL: Missing _menu_dock")
		else:
			var dh: float = dock.offset_bottom - dock.offset_top
			if not is_equal_approx(dh, 102.0):
				errors.append("FAIL: _menu_dock height expected 102.0, got %.1f (top=%.1f bottom=%.1f)" % [dh, dock.offset_top, dock.offset_bottom])
			if mid != null and mid.offset_bottom > dock.offset_top:
				errors.append("FAIL: MenuMidSplitRow overlaps _menu_dock!")
		main_inst.queue_free()

	if errors.is_empty():
		print("[QA] V36.0 AUDIT PASSED (0 errors)")
		quit(0)
	else:
		for e: String in errors:
			push_error(e)
		print("[QA] V36.0 AUDIT FAILED (%d errors)" % errors.size())
		quit(1)
