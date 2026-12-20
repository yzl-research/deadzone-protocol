class_name KillstreakSystem
extends Node

signal tier_changed(tier: int, title: String, color: Color)
signal streak_updated(count: int, tier: int, title: String, color: Color, decay_ratio: float)

const COMBO_WINDOW: float = 3.2
const UI_EMIT_INTERVAL: float = 0.066

const TIER_THRESHOLDS: Array[int] = [0, 25, 60, 120, 250]
const TIER_TITLES: Array[String] = ["", "血涌", "狂潮", "湮灭", "血源神威"]
const TIER_COLORS: Array[Color] = [
	Color("#94a3b8"),
	Color("#29e3ff"),
	Color("#2ef292"),
	Color("#ff9f43"),
	Color("#ff3358"),
]
const TIER_DMG_MULTS: Array[float] = [1.0, 1.05, 1.10, 1.16, 1.24]
const TIER_SPD_MULTS: Array[float] = [1.0, 1.04, 1.08, 1.12, 1.15]

var max_streak_run: int = 0

var _streak: int = 0
var _tier: int = 0
var _timer: float = 0.0
var _ui_emit_accum: float = 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE


func _physics_process(delta: float) -> void:
	if get_tree().paused:
		return
	if _streak <= 0:
		return

	_timer -= delta
	if _timer <= 0.0:
		var prev_tier: int = _tier
		_timer = 0.0
		_streak = 0
		_tier = 0
		_ui_emit_accum = 0.0
		if prev_tier > 0:
			tier_changed.emit(0, get_tier_title(), get_tier_color())
		streak_updated.emit(0, 0, get_tier_title(), get_tier_color(), 0.0)
		return

	_ui_emit_accum += delta
	if _ui_emit_accum >= UI_EMIT_INTERVAL:
		_ui_emit_accum = 0.0
		streak_updated.emit(_streak, _tier, get_tier_title(), get_tier_color(), get_decay_ratio())


func reset_run() -> void:
	var prev_tier: int = _tier
	_streak = 0
	max_streak_run = 0
	_tier = 0
	_timer = 0.0
	_ui_emit_accum = 0.0
	if prev_tier > 0:
		tier_changed.emit(0, get_tier_title(), get_tier_color())
	streak_updated.emit(0, 0, get_tier_title(), get_tier_color(), 0.0)


@warning_ignore("unused_parameter")
func register_kill(pos: Vector2 = Vector2.ZERO) -> void:
	_streak += 1
	if _streak > max_streak_run:
		max_streak_run = _streak
	_timer = COMBO_WINDOW
	_ui_emit_accum = 0.0

	var new_tier: int = _compute_tier(_streak)
	if new_tier > _tier:
		_tier = new_tier
		tier_changed.emit(_tier, get_tier_title(), get_tier_color())
	else:
		_tier = new_tier

	streak_updated.emit(_streak, _tier, get_tier_title(), get_tier_color(), get_decay_ratio())


func get_dmg_mult() -> float:
	return TIER_DMG_MULTS[_tier]


func get_spd_mult() -> float:
	return TIER_SPD_MULTS[_tier]


func get_streak() -> int:
	return _streak


func get_tier() -> int:
	return _tier


func get_tier_title() -> String:
	return TIER_TITLES[_tier]


func get_tier_color() -> Color:
	return TIER_COLORS[_tier]


func get_decay_ratio() -> float:
	if _streak <= 0:
		return 0.0
	return clampf(_timer / COMBO_WINDOW, 0.0, 1.0)


func export_state() -> Dictionary:
	return {
		"streak": _streak,
		"max_streak_run": max_streak_run,
		"timer": _timer,
	}


func import_state(data: Dictionary) -> void:
	var prev_tier: int = _tier
	_streak = maxi(0, int(data.get("streak", 0)))
	max_streak_run = maxi(_streak, int(data.get("max_streak_run", 0)))
	_timer = clampf(float(data.get("timer", 0.0)), 0.0, COMBO_WINDOW)
	if _streak <= 0 or _timer <= 0.0:
		_streak = 0
		_timer = 0.0
	_tier = _compute_tier(_streak)
	_ui_emit_accum = 0.0

	if _tier != prev_tier:
		tier_changed.emit(_tier, get_tier_title(), get_tier_color())
	streak_updated.emit(_streak, _tier, get_tier_title(), get_tier_color(), get_decay_ratio())


func _compute_tier(count: int) -> int:
	for idx: int in range(TIER_THRESHOLDS.size() - 1, -1, -1):
		if count >= TIER_THRESHOLDS[idx]:
			return idx
	return 0
