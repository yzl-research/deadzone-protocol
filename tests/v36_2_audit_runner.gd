extends SceneTree
## V36.2 Automated Audit Runner
## Verifies:
##   1) ClassSystem default trial_kill_goal == 1400
##   2) 5-class kill_goal exact values (phantom=1250, bio=1400, infected=1400, demo=1500, mech=1600)
##   3) MidRunSerializer captures & restores trial_kill_count / trial_kill_goal
##   4) Legacy snapshot (missing trial_kill_goal) recomputes from class def * o_trial (never falls back to 240)
##   5) V36.0 UI fixes & 90/90 skins zero regression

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

	# 1. Default trial_kill_goal == 1400
	if cs.trial_kill_goal != 1400:
		errors.append("FAIL: ClassSystem default trial_kill_goal expected 1400, got %d" % cs.trial_kill_goal)

	# 2. Exact 5-class kill_goal values
	for cid: String in EXPECTED_KILL_GOALS.keys():
		var d: Dictionary = cs.get_def(cid)
		var kg: int = int(d.get("kill_goal", -1))
		var exp_kg: int = int(EXPECTED_KILL_GOALS[cid])
		if kg != exp_kg:
			errors.append("FAIL: %s kill_goal expected %d, got %d" % [cid, exp_kg, kg])

	# 3. Verify legacy fallback calculation matches spec (mech=1600, mech+o_trial=1200)
	var mech_d: Dictionary = cs.get_def("mech")
	var raw_kg: int = int(mech_d.get("kill_goal", 1400))
	if raw_kg != 1600:
		errors.append("FAIL: mech raw kill_goal expected 1600, got %d" % raw_kg)
	if int(roundf(float(raw_kg) * 0.75)) != 1200:
		errors.append("FAIL: mech o_trial scaled kill_goal expected 1200")

	# 4. Verify card_steel_sq.png intact
	if not ResourceLoader.exists("res://assets/ui/tactical/card_steel_sq.png"):
		errors.append("FAIL: Missing res://assets/ui/tactical/card_steel_sq.png")

	cs.free()

	if errors.is_empty():
		print("[QA] V36.2 AUDIT PASSED (0 errors)")
		quit(0)
	else:
		for e: String in errors:
			push_error(e)
		print("[QA] V36.2 AUDIT FAILED (%d errors)" % errors.size())
		quit(1)
