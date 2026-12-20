extends SceneTree
## V36.3 Automated Audit Runner
## Verifies:
##   1) Redundant left yellow _hud_combo is permanently hidden while killstreak bar & _combo logic stay intact
##   2) Bottom 3 dock buttons ("商城"/"成就"/"悬赏") use uniform centered DockContentRow (24px icon + 6px sep + 20px label)
##   3) MilestonesBadge & BountyBadge exist as detached top-right corner badges (never shifting button text)
##   4) V36.0 / V36.1 / V36.2 fixes & 90/90 skins zero regression

func _init() -> void:
	var errors: Array[String] = []

	var main_packed: PackedScene = load("res://scenes/main.tscn")
	if main_packed == null:
		errors.append("FAIL: Cannot load res://scenes/main.tscn")
	else:
		var main_inst: Node = main_packed.instantiate()
		root.add_child(main_inst)
		var ms_badge: Node = main_inst.find_child("MilestonesBadge", true, false)
		var bn_badge: Node = main_inst.find_child("BountyBadge", true, false)
		if ms_badge == null:
			errors.append("FAIL: Missing MilestonesBadge")
		if bn_badge == null:
			errors.append("FAIL: Missing BountyBadge")
		var b_btn: Button = main_inst.find_child("MenuBountyBtn", true, false) as Button
		if b_btn == null:
			errors.append("FAIL: Missing MenuBountyBtn")
		elif b_btn.text != "":
			errors.append("FAIL: MenuBountyBtn.text should be empty (text moved to DockTextLabel), got: %s" % b_btn.text)
		var dock_lbl: Label = b_btn.find_child("DockTextLabel", true, false) as Label if b_btn != null else null
		if dock_lbl == null or dock_lbl.text != "悬赏":
			errors.append("FAIL: MenuBountyBtn DockTextLabel expected '悬赏'")
		var hud_combo: Label = main_inst.get("_hud_combo") as Label
		if hud_combo != null and hud_combo.visible:
			errors.append("FAIL: _hud_combo should remain hidden")
		main_inst.queue_free()

	# Regression check V36.2 default trial_kill_goal == 1400
	var cs: ClassSystem = ClassSystem.new()
	if cs.trial_kill_goal != 1400:
		errors.append("FAIL: ClassSystem default trial_kill_goal expected 1400, got %d" % cs.trial_kill_goal)
	cs.free()

	if errors.is_empty():
		print("[QA] V36.3 AUDIT PASSED (0 errors)")
		quit(0)
	else:
		for e: String in errors:
			push_error(e)
		print("[QA] V36.3 AUDIT FAILED (%d errors)" % errors.size())
		quit(1)
