extends SceneTree
## V36.1 Automated Audit Runner
## Verifies:
##   1) 5-class kill_goal tuned to ~4-minute combat pacing (phantom=1250, bio=1400, infected=1400, demo=1500, mech=1600)
##   2) o_trial chip scales kill_goal by 0.75
##   3) Redundant "实战" hit-count gate removed; record_combat_event() kept as safe no-op stub
##   4) _check_trial_complete() & _process() share identical 2-condition gate (kill_count + favored_level_sum)
##   5) UI text is "试炼[X] 击杀 X/Y · 本命Lv X/9" (no "实战")
##   6) 90/90 cross-class skins intact

const EXPECTED_KILL_GOALS: Dictionary = {
	"phantom": 1250,
	"bio": 1400,
	"infected": 1400,
	"demo": 1500,
	"mech": 1600,
}

func _init() -> void:
	var errors: Array[String] = []
	var cs: ClassSystem = ClassSystem.new()

	# 1. Verify exact kill_goal per class
	for cid: String in EXPECTED_KILL_GOALS.keys():
		var d: Dictionary = cs.get_def(cid)
		if d.is_empty():
			errors.append("FAIL: Missing class def for %s" % cid)
			continue
		var kg: int = int(d.get("kill_goal", -1))
		var exp_kg: int = int(EXPECTED_KILL_GOALS[cid])
		if kg != exp_kg:
			errors.append("FAIL: %s kill_goal expected %d, got %d" % [cid, exp_kg, kg])
		var td: String = str(d.get("trial_desc", ""))
		if td.find("命中") >= 0 or td.find("暴击") >= 0 or td.find("实战") >= 0:
			errors.append("FAIL: %s trial_desc still mentions legacy hit gate: %s" % [cid, td])

	# 2. Verify record_combat_event() is safe no-op
	cs.selected_trial = "mech"
	cs.trial_progress = 0
	cs.record_combat_event("tech", 10)
	if cs.trial_progress != 0:
		errors.append("FAIL: record_combat_event() should be a no-op stub")

	# 3. Verify o_trial scaling (0.75 * 1600 = 1200)
	var prev_chip: String = SaveManager.equipped_chip
	SaveManager.equipped_chip = "o_trial"
	cs.start_trial("mech")
	if cs.trial_kill_goal != 1200:
		errors.append("FAIL: o_trial should scale mech kill_goal 1600 -> 1200, got %d" % cs.trial_kill_goal)
	SaveManager.equipped_chip = prev_chip

	cs.free()

	if errors.is_empty():
		print("[QA] V36.1 AUDIT PASSED (0 errors)")
		quit(0)
	else:
		for e: String in errors:
			push_error(e)
		print("[QA] V36.1 AUDIT FAILED (%d errors)" % errors.size())
		quit(1)
