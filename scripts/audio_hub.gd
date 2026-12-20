extends Node

const POOL_SIZE: int = 16
const MAX_CONCURRENT_PER_SFX: int = 3
const BGM_COMBAT_DB: float = -7.5
const BGM_DUCKED_DB: float = -14.5
const BGM_SILENT_DB: float = -50.0

const DEFAULT_COOLDOWNS: Dictionary = {
	"shoot": 85,
	"missile": 110,
	"blade": 95,
	"fire": 115,
	"frost": 130,
	"mutant": 95,
	"hit": 70,
	"crit": 75,
	"player_hit": 160,
	"xp": 60,
	"zap": 110,
	"explosion": 125,
	"skill_cast": 180,
	"ult_cast": 240,
	"serum": 150,
	"weakness": 240,
	"levelup": 180,
	"overdrive": 180,
	"evolve": 220,
	"evolve_heavy": 260,
	"synergy_unlock": 280,
	"shield_hit": 90,
	"shield_break": 240
}

const PRIORITY_SFX: Dictionary = {
	"evolve": true,
	"evolve_heavy": true,
	"synergy_unlock": true,
	"ult_cast": true,
	"levelup": true,
	"shield_break": true
}

const XP_PENTATONIC: Array[float] = [1.0, 1.06, 1.122, 1.189, 1.26, 1.335, 1.414, 1.498]

var _players: Array[AudioStreamPlayer] = []
var _player_tags: Array[String] = []
var _cursor: int = 0
var _streams: Dictionary = {}
var _last_play_ms: Dictionary = {}
var _bgm_player: AudioStreamPlayer
var _bgm_boss_player: AudioStreamPlayer
var _bgm_target_db: float = BGM_DUCKED_DB
var _bgm_tween: Tween = null
var _boss_bgm_active: bool = false
var _bg_muted: bool = false
var _is_headless: bool = false
var _xp_streak: int = 0
var _last_xp_ms: int = 0

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_set_background_mute(true)
	elif what == NOTIFICATION_APPLICATION_RESUMED or what == NOTIFICATION_WM_WINDOW_FOCUS_IN:
		_set_background_mute(false)

func _set_background_mute(muted: bool) -> void:
	_bg_muted = muted
	var master_idx: int = AudioServer.get_bus_index(&"Master")
	if master_idx >= 0:
		AudioServer.set_bus_mute(master_idx, muted)

func is_background_muted() -> bool:
	return _bg_muted

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_is_headless = (DisplayServer.get_name() == "headless")
	# Ensure Master bus has a gentle limiter so mobile speakers never clip
	var master_idx: int = AudioServer.get_bus_index(&"Master")
	if master_idx >= 0 and AudioServer.get_bus_effect_count(master_idx) == 0:
		var lim: AudioEffectLimiter = AudioEffectLimiter.new()
		lim.ceiling_db = -0.8
		lim.threshold_db = -3.5
		AudioServer.add_bus_effect(master_idx, lim)

	var sfx_bus: StringName = &"SFX" if AudioServer.get_bus_index(&"SFX") >= 0 else &"Master"
	var bgm_bus: StringName = &"BGM" if AudioServer.get_bus_index(&"BGM") >= 0 else &"Master"

	for i: int in range(POOL_SIZE):
		var p: AudioStreamPlayer = AudioStreamPlayer.new()
		p.bus = sfx_bus
		p.volume_db = -6.0
		add_child(p)
		_players.append(p)
		_player_tags.append("")

	var names: Array[String] = [
		"shoot", "missile", "blade", "fire", "frost", "mutant",
		"hit", "crit", "player_hit", "xp", "zap", "explosion",
		"skill_cast", "ult_cast", "serum", "weakness", "levelup", "overdrive", "evolve"
	]
	for sname: String in names:
		var path: String = "res://assets/sfx/%s.wav" % sname
		if ResourceLoader.exists(path):
			_streams[sname] = load(path)

	_streams["evolve_heavy"] = _build_synth_fanfare(true)
	_streams["synergy_unlock"] = _build_synth_fanfare(false)

	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.bus = bgm_bus
	_bgm_player.volume_db = BGM_DUCKED_DB
	add_child(_bgm_player)
	var bgm_path: String = "res://assets/sfx/bgm_wasteland.ogg"
	if ResourceLoader.exists(bgm_path):
		var bgm_res: Resource = load(bgm_path)
		if bgm_res is AudioStreamOggVorbis:
			(bgm_res as AudioStreamOggVorbis).loop = true
		if bgm_res is AudioStream:
			_bgm_player.stream = bgm_res as AudioStream
			if not _is_headless:
				_bgm_player.play()

	_bgm_boss_player = AudioStreamPlayer.new()
	_bgm_boss_player.bus = bgm_bus
	_bgm_boss_player.volume_db = BGM_SILENT_DB
	add_child(_bgm_boss_player)
	var boss_path: String = "res://assets/sfx/bgm_boss.ogg"
	if ResourceLoader.exists(boss_path):
		var boss_res: Resource = load(boss_path)
		if boss_res is AudioStreamOggVorbis:
			(boss_res as AudioStreamOggVorbis).loop = true
		if boss_res is AudioStream:
			_bgm_boss_player.stream = boss_res as AudioStream

	apply_settings()

func _exit_tree() -> void:
	if _bgm_tween != null and _bgm_tween.is_valid():
		_bgm_tween.kill()
	_bgm_tween = null
	if _bgm_player != null:
		_bgm_player.stop()
		_bgm_player.stream = null
	if _bgm_boss_player != null:
		_bgm_boss_player.stop()
		_bgm_boss_player.stream = null
	for p: AudioStreamPlayer in _players:
		if is_instance_valid(p):
			p.stop()
			p.stream = null
	_players.clear()
	_player_tags.clear()
	_streams.clear()
	_last_play_ms.clear()

func apply_settings() -> void:
	var master_idx: int = AudioServer.get_bus_index(&"Master")
	if master_idx >= 0:
		AudioServer.set_bus_volume_db(master_idx, linear_to_db(maxf(SaveManager.master_vol, 0.0001)))
		AudioServer.set_bus_mute(master_idx, _bg_muted or SaveManager.master_vol <= 0.001)
	var bgm_idx: int = AudioServer.get_bus_index(&"BGM")
	if bgm_idx >= 0:
		AudioServer.set_bus_volume_db(bgm_idx, linear_to_db(maxf(SaveManager.bgm_vol, 0.0001)))
		AudioServer.set_bus_mute(bgm_idx, (not SaveManager.bgm_enabled) or SaveManager.bgm_vol <= 0.001)
	var sfx_idx: int = AudioServer.get_bus_index(&"SFX")
	if sfx_idx >= 0:
		AudioServer.set_bus_volume_db(sfx_idx, linear_to_db(maxf(SaveManager.sfx_vol, 0.0001)))
		AudioServer.set_bus_mute(sfx_idx, (not SaveManager.sfx_enabled) or SaveManager.sfx_vol <= 0.001)
	if SaveManager.bgm_enabled:
		if not _is_headless:
			if _boss_bgm_active and _bgm_boss_player != null and _bgm_boss_player.stream != null:
				_bgm_boss_player.volume_db = _bgm_target_db + 1.0
				if not _bgm_boss_player.playing:
					_bgm_boss_player.play()
			elif _bgm_player != null and _bgm_player.stream != null:
				_bgm_player.volume_db = _bgm_target_db
				if not _bgm_player.playing:
					_bgm_player.play()
	else:
		if _bgm_tween != null and _bgm_tween.is_valid():
			_bgm_tween.kill()
		_bgm_tween = null
		if _bgm_player != null and _bgm_player.playing:
			_bgm_player.stop()
		if _bgm_boss_player != null and _bgm_boss_player.playing:
			_bgm_boss_player.stop()

func set_bgm_ducked(ducked: bool) -> void:
	_bgm_target_db = BGM_DUCKED_DB if ducked else BGM_COMBAT_DB
	var active_p: AudioStreamPlayer = _bgm_boss_player if (_boss_bgm_active and _bgm_boss_player != null and _bgm_boss_player.stream != null) else _bgm_player
	if active_p == null:
		return
	if (not _is_headless) and SaveManager.bgm_enabled and active_p.stream != null and not active_p.playing:
		active_p.play()
	if _bgm_tween != null and _bgm_tween.is_valid():
		_bgm_tween.kill()
	_bgm_tween = create_tween()
	_bgm_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	var dest_db: float = (_bgm_target_db + 1.0) if active_p == _bgm_boss_player else _bgm_target_db
	_bgm_tween.tween_property(active_p, "volume_db", dest_db, 0.35)

func set_boss_bgm(active: bool) -> void:
	if _boss_bgm_active == active:
		return
	_boss_bgm_active = active
	if _bgm_player == null or _bgm_boss_player == null or _bgm_boss_player.stream == null:
		return
	if _bgm_tween != null and _bgm_tween.is_valid():
		_bgm_tween.kill()
	_bgm_tween = create_tween().set_parallel(true)
	_bgm_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	if active:
		if (not _is_headless) and SaveManager.bgm_enabled and not _bgm_boss_player.playing:
			_bgm_boss_player.volume_db = BGM_SILENT_DB
			_bgm_boss_player.play()
		_bgm_tween.tween_property(_bgm_player, "volume_db", BGM_SILENT_DB, 0.75)
		_bgm_tween.tween_property(_bgm_boss_player, "volume_db", _bgm_target_db + 1.0, 0.75)
		_bgm_tween.chain().tween_callback(func() -> void:
			if _bgm_player != null and _boss_bgm_active:
				_bgm_player.stop()
		)
	else:
		if (not _is_headless) and SaveManager.bgm_enabled and not _bgm_player.playing:
			_bgm_player.volume_db = BGM_SILENT_DB
			_bgm_player.play()
		_bgm_tween.tween_property(_bgm_boss_player, "volume_db", BGM_SILENT_DB, 0.75)
		_bgm_tween.tween_property(_bgm_player, "volume_db", _bgm_target_db, 0.75)
		_bgm_tween.chain().tween_callback(func() -> void:
			if _bgm_boss_player != null and not _boss_bgm_active:
				_bgm_boss_player.stop()
		)

func play(sname: String, volume_db: float = -6.0, pitch_jitter: float = 0.05, min_interval_ms: int = 35, pitch_base: float = 1.0) -> void:
	if _is_headless or not SaveManager.sfx_enabled or not _streams.has(sname):
		return
	var now: int = Time.get_ticks_msec()
	var eff_cd: int = maxi(min_interval_ms, int(DEFAULT_COOLDOWNS.get(sname, min_interval_ms)))
	var prev: int = int(_last_play_ms.get(sname, 0))
	if now - prev < eff_cd:
		return

	var active_same: int = 0
	for i: int in range(POOL_SIZE):
		if _player_tags[i] == sname and _players[i].playing:
			active_same += 1
	if active_same >= MAX_CONCURRENT_PER_SFX:
		return

	_last_play_ms[sname] = now
	var slot: int = -1
	for i: int in range(POOL_SIZE):
		var idx: int = (_cursor + i) % POOL_SIZE
		if not _players[idx].playing:
			slot = idx
			break
	if slot == -1:
		var is_prio_req: bool = is_priority_sfx(sname)
		for i: int in range(POOL_SIZE):
			var idx: int = (_cursor + i) % POOL_SIZE
			if not is_priority_sfx(_player_tags[idx]):
				slot = idx
				break
		if slot == -1:
			if is_prio_req:
				slot = _cursor
			else:
				return
	var p: AudioStreamPlayer = _players[slot]
	_player_tags[slot] = sname
	_cursor = (slot + 1) % POOL_SIZE
	p.stream = _streams[sname] as AudioStream
	p.volume_db = clampf(volume_db + 2.5, -24.0, 0.0)

	if sname == "xp":
		if now - _last_xp_ms > 600:
			_xp_streak = 0
		else:
			_xp_streak = mini(_xp_streak + 1, XP_PENTATONIC.size() - 1)
		_last_xp_ms = now
		p.pitch_scale = XP_PENTATONIC[_xp_streak] + randf_range(-0.015, 0.015)
	else:
		p.pitch_scale = maxf(0.55, pitch_base + randf_range(-pitch_jitter, pitch_jitter))
	p.play()

func is_priority_sfx(sname: String) -> bool:
	return PRIORITY_SFX.has(sname)

func play_evolution_sfx(weapon_id: String = "") -> void:
	var pitch_map: Dictionary = {
		"rifle": 1.0,
		"missile": 0.92,
		"saw": 0.96,
		"arc": 1.08,
		"molotov": 0.94,
		"frost": 1.12,
		"blade": 1.04
	}
	var p_base: float = float(pitch_map.get(weapon_id, 1.0))
	play("evolve_heavy", -2.5, 0.015, 240, p_base)

func play_synergy_sfx(synergy_id: String = "") -> void:
	var pitch_map: Dictionary = {
		"rifle": 1.04,
		"missile": 0.96,
		"saw": 1.0,
		"arc": 1.12,
		"molotov": 0.98,
		"frost": 1.10,
		"blade": 1.06
	}
	var p_base: float = float(pitch_map.get(synergy_id, 1.0))
	play("synergy_unlock", -2.0, 0.015, 260, p_base)

func _build_synth_fanfare(is_evolution: bool) -> AudioStreamWAV:
	var rate: int = 22050
	var dur: float = 0.42 if is_evolution else 0.50
	var total: int = int(float(rate) * dur)
	var pcm: PackedByteArray = PackedByteArray()
	pcm.resize(total * 2)
	for i: int in range(total):
		var t: float = float(i) / float(rate)
		var env: float = clampf(t / 0.015, 0.0, 1.0) * pow(maxf(0.0, 1.0 - t / dur), 1.35)
		var sample: float = 0.0
		if is_evolution:
			# Heavy metallic lock-in + ascending triad (C5 -> E5 -> G5 -> C6)
			var step: int = int(t / 0.085)
			var freqs: Array[float] = [523.25, 659.25, 783.99, 1046.50]
			var f_main: float = freqs[clampi(step, 0, freqs.size() - 1)]
			var sub: float = sin(TAU * 130.81 * t) * exp(-t * 14.0) * 0.45
			var tone: float = (sin(TAU * f_main * t) * 0.55 + sin(TAU * f_main * 2.0 * t) * 0.22)
			sample = (sub + tone * env) * 0.55
		else:
			# Dual-resonance electric chord (G4 + D5 + B5) + shimmer
			var f1: float = 392.00 + 80.0 * exp(-t * 18.0)
			var f2: float = 587.33
			var f3: float = 987.77
			var chord: float = sin(TAU * f1 * t) * 0.38 + sin(TAU * f2 * t) * 0.34 + sin(TAU * f3 * t) * 0.28
			var pulse: float = 0.85 + 0.15 * sin(TAU * 28.0 * t)
			sample = chord * env * pulse * 0.58
		var val: int = clampi(int(roundf(sample * 32767.0)), -32767, 32767)
		pcm[i * 2] = val & 0xFF
		pcm[i * 2 + 1] = (val >> 8) & 0xFF
	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.stereo = false
	wav.data = pcm
	return wav

func play_shield_hit_sfx() -> void:
	play("zap", -7.5, 0.08, 90, 1.38)

func play_shield_break_sfx() -> void:
	play("explosion", -3.0, 0.03, 240, 1.25)
