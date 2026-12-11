extends Node

signal mute_changed(is_muted: bool)

const CONFIG_PATH: String = "res://data/audio_config.json"

var is_muted: bool = false

var _sample_rate: int = 22050
var _sfx_pool_size: int = 14
var _sfx_settings: Dictionary = {}
var _streams: Dictionary = {}
var _last_played_ms: Dictionary = {}

var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_cursor: int = 0
var _wind_player: AudioStreamPlayer = null
var _boiler_player: AudioStreamPlayer = null
var _frontier_music_player: AudioStreamPlayer = null
var _siege_music_player: AudioStreamPlayer = null

var _wind_volume_db: float = -8.0
var _boiler_idle_volume_db: float = -13.0
var _boiler_march_volume_db: float = -5.5
var _boiler_idle_pitch: float = 0.92
var _boiler_march_pitch: float = 1.18
var _boiler_transition_speed: float = 3.5

var _frontier_music_db: float = -6.0
var _siege_music_db: float = -4.0
var _music_crossfade_speed: float = 2.2
var _combat_music_active: bool = false
var _music_combat_blend: float = 0.0

var _is_marching: bool = false
var _boiler_blend: float = 0.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rng.seed = 90125
	var cfg: Dictionary = _load_config()
	_setup_buses(cfg)
	_build_all_streams()
	_setup_players()


func set_muted(muted: bool) -> void:
	is_muted = muted
	var master_idx: int = AudioServer.get_bus_index("Master")
	if master_idx != -1:
		AudioServer.set_bus_mute(master_idx, is_muted)
	mute_changed.emit(is_muted)


var _visual_audio_pack_cfg: Dictionary = {}
var _target_wind_pitch: float = 0.95
var _target_wind_db: float = -9.0
var _boiler_burn_intensity: float = 0.0
var _music_target_blend: float = 0.0
var _hull_tilt_ratio: float = 0.0
var _hull_groan_cooldown: float = 0.0


func set_biome_ambience(biome_id: String) -> void:
	if _visual_audio_pack_cfg.is_empty():
		_visual_audio_pack_cfg = _read_json_dict("res://data/visuals_audio_pack.json")
	var ba_raw: Variant = _visual_audio_pack_cfg.get("biome_ambience", {})
	var ba: Dictionary = ba_raw if ba_raw is Dictionary else {}
	var b_raw: Variant = ba.get(biome_id, {})
	var b_cfg: Dictionary = b_raw if b_raw is Dictionary else {}
	_target_wind_pitch = clampf(float(b_cfg.get("wind_pitch", 0.95)), 0.65, 1.5)
	_target_wind_db = clampf(float(b_cfg.get("wind_db", _wind_volume_db)), -18.0, -2.0)


func set_boiler_fuel_burn(burn_intensity: float) -> void:
	_boiler_burn_intensity = clampf(burn_intensity, 0.0, 1.5)


func set_hull_tilt(tilt_ratio: float) -> void:
	_hull_tilt_ratio = clampf(absf(tilt_ratio), 0.0, 1.0)


func set_music_state(state_name: String) -> void:
	match state_name:
		"battle":
			_combat_music_active = true
			_music_target_blend = 1.0
		"tense":
			_combat_music_active = false
			_music_target_blend = 0.42
		_:
			_combat_music_active = false
			_music_target_blend = 0.0


func toggle_mute() -> bool:
	set_muted(not is_muted)
	return is_muted


func set_titan_marching(marching: bool) -> void:
	_is_marching = marching


func set_combat_music_intensity(active: bool) -> void:
	_combat_music_active = active
	_music_target_blend = 1.0 if active else 0.0


func play_sfx(sfx_name: String) -> void:
	if is_muted or not _streams.has(sfx_name) or _sfx_players.is_empty():
		return
	var stream_val: Variant = _streams.get(sfx_name, null)
	if not (stream_val is AudioStream):
		return

	var cfg_raw: Variant = _sfx_settings.get(sfx_name, {})
	var cfg: Dictionary = cfg_raw if cfg_raw is Dictionary else {}

	var cooldown_sec: float = float(cfg.get("cooldown_sec", 0.05))
	var now_ms: int = Time.get_ticks_msec()
	var prev_ms: int = int(_last_played_ms.get(sfx_name, -999999))
	if float(now_ms - prev_ms) / 1000.0 < cooldown_sec:
		return
	_last_played_ms[sfx_name] = now_ms

	var player: AudioStreamPlayer = _sfx_players[_sfx_cursor]
	_sfx_cursor = (_sfx_cursor + 1) % _sfx_players.size()
	if player == null or not is_instance_valid(player):
		return

	var vol_db: float = float(cfg.get("volume_db", -5.0))
	var pitch_min: float = float(cfg.get("pitch_min", 0.95))
	var pitch_max: float = float(cfg.get("pitch_max", 1.05))

	player.stream = stream_val as AudioStream
	player.volume_db = vol_db
	player.pitch_scale = _rng.randf_range(pitch_min, pitch_max)
	player.play()


func play_storage_sfx(resource_type: String) -> void:
	match resource_type.to_lower():
		"ore", "steel":
			play_sfx("store_metal")
		"lumber", "planks":
			play_sfx("store_timber")
		"food", "rations", "eggs", "forage":
			play_sfx("store_grain")
		_:
			play_sfx("deposit_chime")


func _process(delta: float) -> void:
	var unscaled_dt: float = clampf(delta / maxf(0.1, Engine.time_scale), 0.0, 0.1)

	# 6-Biome crossfading wind/atmosphere ambience
	if _wind_player != null and is_instance_valid(_wind_player):
		var w_lerp: float = 1.0 - exp(-2.0 * unscaled_dt)
		_wind_player.pitch_scale = lerpf(_wind_player.pitch_scale, _target_wind_pitch, w_lerp)
		_wind_player.volume_db = lerpf(_wind_player.volume_db, _target_wind_db, w_lerp)

	# Continuous boiler hum scaling smoothly with Coal burn & Heart Surge
	if _boiler_player != null and is_instance_valid(_boiler_player):
		var target: float = maxf(1.0 if _is_marching else 0.0, _boiler_burn_intensity)
		var weight: float = 1.0 - exp(-_boiler_transition_speed * unscaled_dt)
		_boiler_blend = lerpf(_boiler_blend, target, weight)
		_boiler_player.volume_db = lerpf(_boiler_idle_volume_db, _boiler_march_volume_db + 2.0, clampf(_boiler_blend, 0.0, 1.35) / 1.35)
		_boiler_player.pitch_scale = lerpf(_boiler_idle_pitch, _boiler_march_pitch + 0.18, clampf(_boiler_blend, 0.0, 1.35) / 1.35)

	# Structural hull creaks & groans when Port/Starboard balance tilts heavily
	if _hull_groan_cooldown > 0.0:
		_hull_groan_cooldown = maxf(0.0, _hull_groan_cooldown - unscaled_dt)
	elif _hull_tilt_ratio >= 0.28:
		_hull_groan_cooldown = 5.5
		play_sfx("hull_groan")

	# 3-State Dynamic Music (calm = 0.0, tense = 0.42, battle = 1.0)
	if _frontier_music_player != null and is_instance_valid(_frontier_music_player) and _siege_music_player != null and is_instance_valid(_siege_music_player):
		var m_target: float = _music_target_blend
		if not is_equal_approx(_music_combat_blend, m_target):
			var mw: float = 1.0 - exp(-_music_crossfade_speed * unscaled_dt)
			_music_combat_blend = lerpf(_music_combat_blend, m_target, mw)
			if absf(_music_combat_blend - m_target) < 0.002:
				_music_combat_blend = m_target
			_apply_music_crossfade()


func _apply_music_crossfade() -> void:
	if _frontier_music_player == null or not is_instance_valid(_frontier_music_player):
		return
	if _siege_music_player == null or not is_instance_valid(_siege_music_player):
		return
	var f_lin: float = maxf(0.0008, cos(_music_combat_blend * PI * 0.5))
	var s_lin: float = maxf(0.0008, sin(_music_combat_blend * PI * 0.5))
	_frontier_music_player.volume_db = _frontier_music_db + linear_to_db(f_lin)
	_siege_music_player.volume_db = _siege_music_db + linear_to_db(s_lin)
	if _music_combat_blend > 0.01:
		if _siege_music_player.stream != null and not _siege_music_player.playing:
			_siege_music_player.play()
	else:
		if _siege_music_player.playing:
			_siege_music_player.stop()


func _load_config() -> Dictionary:
	var cfg: Dictionary = _read_json_dict(CONFIG_PATH)
	_sample_rate = clampi(int(cfg.get("sample_rate", _sample_rate)), 11025, 44100)
	_sfx_pool_size = clampi(int(cfg.get("sfx_pool_size", _sfx_pool_size)), 4, 24)

	var amb_raw: Variant = cfg.get("ambience", {})
	var amb: Dictionary = amb_raw if amb_raw is Dictionary else {}
	_wind_volume_db = float(amb.get("wind_volume_db", _wind_volume_db))
	_boiler_idle_volume_db = float(amb.get("boiler_idle_volume_db", _boiler_idle_volume_db))
	_boiler_march_volume_db = float(amb.get("boiler_march_volume_db", _boiler_march_volume_db))
	_boiler_idle_pitch = float(amb.get("boiler_idle_pitch", _boiler_idle_pitch))
	_boiler_march_pitch = float(amb.get("boiler_march_pitch", _boiler_march_pitch))
	_boiler_transition_speed = maxf(0.5, float(amb.get("boiler_transition_speed", _boiler_transition_speed)))

	var mus_raw: Variant = cfg.get("music", {})
	var mus: Dictionary = mus_raw if mus_raw is Dictionary else {}
	_frontier_music_db = float(mus.get("frontier_volume_db", _frontier_music_db))
	_siege_music_db = float(mus.get("siege_volume_db", _siege_music_db))
	_music_crossfade_speed = maxf(0.4, float(mus.get("crossfade_speed", _music_crossfade_speed)))

	var sfx_raw: Variant = cfg.get("sfx", {})
	_sfx_settings = sfx_raw if sfx_raw is Dictionary else {}
	return cfg


func _setup_buses(cfg: Dictionary) -> void:
	var buses_raw: Variant = cfg.get("buses", {})
	var buses: Dictionary = buses_raw if buses_raw is Dictionary else {}

	var master_idx: int = AudioServer.get_bus_index("Master")
	if master_idx != -1:
		AudioServer.set_bus_volume_db(master_idx, float(buses.get("master_db", -2.0)))

	_ensure_bus("Ambience", "Master", float(buses.get("ambience_db", -10.0)))
	_ensure_bus("Music", "Master", float(buses.get("music_db", -8.5)))
	_ensure_bus("SFX", "Master", float(buses.get("sfx_db", -3.0)))


func _ensure_bus(bus_name: String, send_to: String, volume_db: float) -> void:
	var idx: int = AudioServer.get_bus_index(bus_name)
	if idx == -1:
		AudioServer.add_bus()
		idx = AudioServer.bus_count - 1
		if idx >= 0:
			AudioServer.set_bus_name(idx, bus_name)
			AudioServer.set_bus_send(idx, send_to)
	if idx >= 0:
		AudioServer.set_bus_volume_db(idx, volume_db)


func _setup_players() -> void:
	var amb_bus: String = "Ambience" if AudioServer.get_bus_index("Ambience") != -1 else "Master"
	var mus_bus: String = "Music" if AudioServer.get_bus_index("Music") != -1 else "Master"
	var sfx_bus: String = "SFX" if AudioServer.get_bus_index("SFX") != -1 else "Master"

	_wind_player = AudioStreamPlayer.new()
	_wind_player.bus = amb_bus
	if _streams.get("wind") != null:
		_wind_player.stream = _streams["wind"]
	_wind_player.volume_db = _wind_volume_db
	add_child(_wind_player)
	if _wind_player.stream != null:
		_wind_player.play()

	_boiler_player = AudioStreamPlayer.new()
	_boiler_player.bus = amb_bus
	if _streams.get("boiler") != null:
		_boiler_player.stream = _streams["boiler"]
	_boiler_player.volume_db = _boiler_idle_volume_db
	_boiler_player.pitch_scale = _boiler_idle_pitch
	add_child(_boiler_player)
	if _boiler_player.stream != null:
		_boiler_player.play()

	_frontier_music_player = AudioStreamPlayer.new()
	_frontier_music_player.bus = mus_bus
	add_child(_frontier_music_player)

	_siege_music_player = AudioStreamPlayer.new()
	_siege_music_player.bus = mus_bus
	add_child(_siege_music_player)

	_sfx_players.clear()
	for _i in range(_sfx_pool_size):
		var p := AudioStreamPlayer.new()
		p.bus = sfx_bus
		add_child(p)
		_sfx_players.append(p)

	# Defer heavy procedural music loop synthesis so Android finishes its first frame without stalling
	call_deferred("_init_music_stage_1")


func _init_music_stage_1() -> void:
	if not is_inside_tree():
		return
	var frontier_wav: AudioStreamWAV = _synth_frontier_music_loop(4.8)
	if frontier_wav != null:
		_streams["music_frontier"] = frontier_wav
		if _frontier_music_player != null and is_instance_valid(_frontier_music_player):
			_frontier_music_player.stream = frontier_wav
			_apply_music_crossfade()
			_frontier_music_player.play()
	call_deferred("_init_music_stage_2")


func _init_music_stage_2() -> void:
	if not is_inside_tree():
		return
	var siege_wav: AudioStreamWAV = _synth_siege_music_loop(2.4)
	if siege_wav != null:
		_streams["music_siege"] = siege_wav
		if _siege_music_player != null and is_instance_valid(_siege_music_player):
			_siege_music_player.stream = siege_wav
			_apply_music_crossfade()


func _build_all_streams() -> void:
	_streams["wind"] = _synth_wind_loop(1.8)
	_streams["boiler"] = _synth_boiler_loop(1.2)
	_streams["leg_step"] = _synth_leg_step()
	_streams["anchor_slam"] = _synth_anchor_slam()
	_streams["ramp_clank"] = _synth_ramp_clank()
	_streams["axe_chop"] = _synth_axe_chop()
	_streams["sawmill_buzz"] = _synth_sawmill_buzz()
	_streams["deposit_chime"] = _synth_deposit_chime()
	_streams["harpoon_launch"] = _synth_harpoon_launch()
	_streams["harpoon_lock"] = _synth_harpoon_lock()
	_streams["bridge_drop"] = _synth_bridge_drop()
	_streams["sword_slash"] = _synth_sword_slash()
	_streams["rifle_shot"] = _synth_rifle_shot()
	_streams["breacher_blast"] = _synth_breacher_blast()
	_streams["furnace_pulse"] = _synth_furnace_pulse()
	_streams["victory_fanfare"] = _synth_victory_fanfare()
	_streams["defeat_chord"] = _synth_defeat_chord()
	_streams["ui_click"] = _synth_ui_click()
	_streams["store_metal"] = _synth_store_metal()
	_streams["store_timber"] = _synth_store_timber()
	_streams["store_grain"] = _synth_store_grain()
	_streams["hull_groan"] = _synth_hull_groan()


func _make_wav(samples: PackedFloat32Array, loop: bool = false, rate_override: int = -1) -> AudioStreamWAV:
	var count: int = samples.size()
	if count <= 1:
		return null
	var use_rate: int = clampi(rate_override if rate_override > 0 else _sample_rate, 8000, 44100)
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	for i in range(count):
		var s: float = clampf(samples[i], -0.98, 0.98)
		bytes.encode_s16(i * 2, int(round(s * 32767.0)))

	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = use_rate
	wav.stereo = false
	wav.data = bytes
	if loop:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = maxi(1, count - 1)
	return wav


func _synth_wind_loop(duration: float) -> AudioStreamWAV:
	var rate: int = 11025
	var n: int = maxi(64, int(duration * float(rate)))
	var raw := PackedFloat32Array()
	raw.resize(n)
	var lp1: float = 0.0
	var lp2: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(rate)
		var white: float = _rng.randf_range(-1.0, 1.0)
		lp1 = lerpf(lp1, white, 0.08)
		lp2 = lerpf(lp2, lp1, 0.1)
		var gust: float = 0.65 + 0.35 * sin(TAU * t / duration)
		raw[i] = lp2 * gust * 1.45

	# Seamless wrap crossfade at loop seam
	var fade: int = mini(1100, n / 6)
	var out := PackedFloat32Array(raw)
	for i in range(fade):
		var w: float = float(i) / float(fade)
		out[i] = lerpf(raw[n - fade + i], raw[i], w)
	return _make_wav(out, true, rate)


func _synth_boiler_loop(duration: float) -> AudioStreamWAV:
	var rate: int = 11025
	var n: int = maxi(64, int(duration * float(rate)))
	var samples := PackedFloat32Array()
	samples.resize(n)
	var hiss: float = 0.0
	var f0: float = round(56.0 * duration) / duration
	var chug_f: float = round(4.0 * duration) / duration
	var inv_rate: float = 1.0 / float(rate)
	for i in range(n):
		var t: float = float(i) * inv_rate
		hiss = lerpf(hiss, _rng.randf_range(-1.0, 1.0), 0.16)
		var pulse: float = 0.85 + 0.15 * sin(TAU * chug_f * t)
		var drone: float = (
			0.55 * sin(TAU * f0 * t)
			+ 0.25 * sin(TAU * f0 * 2.0 * t)
			+ 0.12 * sin(TAU * f0 * 3.0 * t)
		) * pulse
		samples[i] = (drone * 0.48 + hiss * 0.14)
	return _make_wav(samples, true, rate)


func _synth_leg_step() -> AudioStreamWAV:
	var duration: float = 0.28
	var n: int = int(duration * _sample_rate)
	var samples := PackedFloat32Array()
	samples.resize(n)
	var phase: float = 0.0
	var lp: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(_sample_rate)
		var env: float = minf(1.0, t / 0.008) * exp(-t * 13.5)
		var freq: float = 34.0 + 62.0 * exp(-t * 22.0)
		phase += TAU * freq / float(_sample_rate)
		lp = lerpf(lp, _rng.randf_range(-1.0, 1.0), 0.18)
		var steam: float = lp * exp(-t * 18.0) * 0.35
		samples[i] = (sin(phase) * 0.85 + steam) * env
	return _make_wav(samples)


func _synth_anchor_slam() -> AudioStreamWAV:
	var duration: float = 0.42
	var n: int = int(duration * _sample_rate)
	var samples := PackedFloat32Array()
	samples.resize(n)
	var phase: float = 0.0
	var lp: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(_sample_rate)
		var env: float = minf(1.0, t / 0.004) * exp(-t * 8.5)
		var freq: float = 36.0 + 105.0 * exp(-t * 24.0)
		phase += TAU * freq / float(_sample_rate)
		var clang: float = (
			sin(TAU * 295.0 * t) * 0.32
			+ sin(TAU * 518.0 * t) * 0.2
			+ sin(TAU * 812.0 * t) * 0.12
		) * exp(-t * 14.0)
		lp = lerpf(lp, _rng.randf_range(-1.0, 1.0), 0.3)
		samples[i] = (sin(phase) * 0.72 + clang + lp * exp(-t * 22.0) * 0.35) * env
	return _make_wav(samples)


func _synth_ramp_clank() -> AudioStreamWAV:
	var duration: float = 0.32
	var n: int = int(duration * _sample_rate)
	var samples := PackedFloat32Array()
	samples.resize(n)
	for i in range(n):
		var t: float = float(i) / float(_sample_rate)
		var burst1: float = exp(-t * 24.0)
		var burst2: float = exp(-maxf(0.0, t - 0.12) * 20.0) if t >= 0.12 else 0.0
		var env: float = minf(1.0, t / 0.004) * (burst1 * 0.7 + burst2 * 0.9)
		var metal: float = (
			sin(TAU * 225.0 * t) * 0.45
			+ sin(TAU * 388.0 * t) * 0.35
			+ sin(TAU * 640.0 * t) * 0.2
		)
		samples[i] = metal * env * 0.8
	return _make_wav(samples)


func _synth_axe_chop() -> AudioStreamWAV:
	var duration: float = 0.14
	var n: int = int(duration * _sample_rate)
	var samples := PackedFloat32Array()
	samples.resize(n)
	var phase: float = 0.0
	var lp: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(_sample_rate)
		var env: float = minf(1.0, t / 0.003) * exp(-t * 32.0)
		var freq: float = 110.0 + 115.0 * exp(-t * 45.0)
		phase += TAU * freq / float(_sample_rate)
		lp = lerpf(lp, _rng.randf_range(-1.0, 1.0), 0.45)
		samples[i] = (sin(phase) * 0.65 + lp * 0.45) * env
	return _make_wav(samples)


func _synth_sawmill_buzz() -> AudioStreamWAV:
	var duration: float = 0.36
	var n: int = int(duration * _sample_rate)
	var samples := PackedFloat32Array()
	samples.resize(n)
	var phase: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(_sample_rate)
		var attack: float = minf(1.0, t / 0.04)
		var release: float = minf(1.0, maxf(0.0, (duration - t) / 0.12))
		var freq: float = 155.0 + 35.0 * sin(TAU * t / duration)
		phase += TAU * freq / float(_sample_rate)
		var saw: float = (
			0.55 * sin(phase)
			+ 0.28 * sin(phase * 2.0)
			+ 0.16 * sin(phase * 3.0)
			+ 0.1 * sin(phase * 4.0)
		)
		var grit: float = _rng.randf_range(-0.12, 0.12)
		samples[i] = (saw + grit) * attack * release * 0.6
	return _make_wav(samples)


func _synth_deposit_chime() -> AudioStreamWAV:
	var duration: float = 0.26
	var n: int = int(duration * _sample_rate)
	var samples := PackedFloat32Array()
	samples.resize(n)
	for i in range(n):
		var t: float = float(i) / float(_sample_rate)
		var note1: float = (sin(TAU * 523.25 * t) * 0.6 + sin(TAU * 1046.5 * t) * 0.2) * minf(1.0, t / 0.006) * exp(-t * 16.0)
		var t2: float = t - 0.08
		var note2: float = 0.0
		if t2 >= 0.0:
			note2 = (sin(TAU * 659.25 * t2) * 0.65 + sin(TAU * 1318.5 * t2) * 0.22) * minf(1.0, t2 / 0.006) * exp(-t2 * 14.0)
		samples[i] = (note1 + note2) * 0.65
	return _make_wav(samples)


func _synth_harpoon_launch() -> AudioStreamWAV:
	var duration: float = 0.34
	var n: int = int(duration * _sample_rate)
	var samples := PackedFloat32Array()
	samples.resize(n)
	var phase: float = 0.0
	var lp: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(_sample_rate)
		var env: float = minf(1.0, t / 0.006) * exp(-t * 9.5)
		var freq: float = 130.0 + 460.0 * exp(-t * 12.0)
		phase += TAU * freq / float(_sample_rate)
		lp = lerpf(lp, _rng.randf_range(-1.0, 1.0), 0.35)
		samples[i] = (sin(phase) * 0.55 + lp * 0.55) * env
	return _make_wav(samples)


func _synth_harpoon_lock() -> AudioStreamWAV:
	var duration: float = 0.36
	var n: int = int(duration * _sample_rate)
	var samples := PackedFloat32Array()
	samples.resize(n)
	for i in range(n):
		var t: float = float(i) / float(_sample_rate)
		var env: float = minf(1.0, t / 0.003) * exp(-t * 10.5)
		var clang: float = (
			sin(TAU * 280.0 * t) * 0.45
			+ sin(TAU * 468.0 * t) * 0.35
			+ sin(TAU * 782.0 * t) * 0.25
			+ sin(TAU * 1190.0 * t) * 0.15
		)
		var punch: float = sin(TAU * 90.0 * t) * exp(-t * 28.0) * 0.5
		samples[i] = (clang * 0.72 + punch) * env
	return _make_wav(samples)


func _synth_bridge_drop() -> AudioStreamWAV:
	var duration: float = 0.46
	var n: int = int(duration * _sample_rate)
	var samples := PackedFloat32Array()
	samples.resize(n)
	var phase: float = 0.0
	var lp: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(_sample_rate)
		var env: float = minf(1.0, t / 0.005) * exp(-t * 7.5)
		var freq: float = 30.0 + 78.0 * exp(-t * 18.0)
		phase += TAU * freq / float(_sample_rate)
		var rattle: float = (sin(TAU * 210.0 * t) * 0.3 + sin(TAU * 365.0 * t) * 0.2) * exp(-t * 13.0)
		lp = lerpf(lp, _rng.randf_range(-1.0, 1.0), 0.25)
		samples[i] = (sin(phase) * 0.8 + rattle + lp * exp(-t * 16.0) * 0.3) * env
	return _make_wav(samples)


func _synth_sword_slash() -> AudioStreamWAV:
	var duration: float = 0.16
	var n: int = int(duration * _sample_rate)
	var samples := PackedFloat32Array()
	samples.resize(n)
	var phase: float = 0.0
	var prev_noise: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(_sample_rate)
		var env: float = minf(1.0, t / 0.012) * exp(-t * 24.0)
		var noise: float = _rng.randf_range(-1.0, 1.0)
		var hp: float = (noise - prev_noise) * 0.5
		prev_noise = noise
		var freq: float = 540.0 + 720.0 * exp(-t * 22.0)
		phase += TAU * freq / float(_sample_rate)
		samples[i] = (hp * 0.65 + sin(phase) * 0.35) * env
	return _make_wav(samples)


func _synth_rifle_shot() -> AudioStreamWAV:
	var duration: float = 0.18
	var n: int = int(duration * _sample_rate)
	var samples := PackedFloat32Array()
	samples.resize(n)
	var phase: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(_sample_rate)
		var crack: float = _rng.randf_range(-1.0, 1.0) * exp(-t * 36.0)
		var freq: float = 70.0 + 230.0 * exp(-t * 40.0)
		phase += TAU * freq / float(_sample_rate)
		var body: float = sin(phase) * exp(-t * 22.0) * 0.65
		samples[i] = (crack * 0.75 + body) * minf(1.0, t / 0.002)
	return _make_wav(samples)


func _synth_breacher_blast() -> AudioStreamWAV:
	var duration: float = 0.34
	var n: int = int(duration * _sample_rate)
	var samples := PackedFloat32Array()
	samples.resize(n)
	var phase: float = 0.0
	var lp: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(_sample_rate)
		var env: float = minf(1.0, t / 0.004) * exp(-t * 9.5)
		var freq: float = 28.0 + 96.0 * exp(-t * 20.0)
		phase += TAU * freq / float(_sample_rate)
		lp = lerpf(lp, _rng.randf_range(-1.0, 1.0), 0.32)
		samples[i] = (sin(phase) * 0.8 + lp * 0.55) * env
	return _make_wav(samples)


func _synth_furnace_pulse() -> AudioStreamWAV:
	var duration: float = 0.26
	var n: int = int(duration * _sample_rate)
	var samples := PackedFloat32Array()
	samples.resize(n)
	var phase: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(_sample_rate)
		var env: float = minf(1.0, t / 0.01) * exp(-t * 11.0)
		var freq: float = 82.0 + 68.0 * exp(-t * 16.0)
		phase += TAU * freq / float(_sample_rate)
		samples[i] = (sin(phase) * 0.65 + sin(phase * 2.0) * 0.25 + sin(phase * 1.5) * 0.15) * env
	return _make_wav(samples)


func _synth_victory_fanfare() -> AudioStreamWAV:
	var duration: float = 0.95
	var n: int = int(duration * _sample_rate)
	var samples := PackedFloat32Array()
	samples.resize(n)
	var notes: Array[Dictionary] = [
		{ "freq": 261.63, "start": 0.0, "len": 0.6 },
		{ "freq": 329.63, "start": 0.11, "len": 0.6 },
		{ "freq": 392.00, "start": 0.22, "len": 0.65 },
		{ "freq": 523.25, "start": 0.34, "len": 0.6 },
	]
	for i in range(n):
		var t: float = float(i) / float(_sample_rate)
		var sum: float = 0.0
		for note in notes:
			var dt: float = t - float(note["start"])
			if dt >= 0.0:
				var f: float = float(note["freq"])
				var env: float = minf(1.0, dt / 0.018) * exp(-dt * 4.2)
				sum += (sin(TAU * f * dt) * 0.65 + sin(TAU * f * 2.0 * dt) * 0.22 + sin(TAU * f * 3.0 * dt) * 0.08) * env
		samples[i] = sum * 0.42
	return _make_wav(samples)


func _synth_defeat_chord() -> AudioStreamWAV:
	var duration: float = 1.05
	var n: int = int(duration * _sample_rate)
	var samples := PackedFloat32Array()
	samples.resize(n)
	var freqs: Array[float] = [146.83, 174.61, 220.00]
	for i in range(n):
		var t: float = float(i) / float(_sample_rate)
		var env: float = minf(1.0, t / 0.04) * exp(-t * 2.6)
		var drift: float = 1.0 - t * 0.045
		var sum: float = 0.0
		for f in freqs:
			var df: float = f * drift
			sum += sin(TAU * df * t) * 0.55 + sin(TAU * df * 2.0 * t) * 0.18
		samples[i] = sum * env * 0.38
	return _make_wav(samples)


func _synth_ui_click() -> AudioStreamWAV:
	var duration: float = 0.055
	var n: int = int(duration * _sample_rate)
	var samples := PackedFloat32Array()
	samples.resize(n)
	var phase: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(_sample_rate)
		var env: float = minf(1.0, t / 0.002) * exp(-t * 68.0)
		var freq: float = 420.0 + 240.0 * exp(-t * 55.0)
		phase += TAU * freq / float(_sample_rate)
		samples[i] = sin(phase) * env * 0.65
	return _make_wav(samples)


func _synth_store_metal() -> AudioStreamWAV:
	# Heavy resonant iron/steel ingot clang with inharmonic metallic partials
	var duration: float = 0.36
	var n: int = int(duration * _sample_rate)
	var samples := PackedFloat32Array()
	samples.resize(n)
	for i in range(n):
		var t: float = float(i) / float(_sample_rate)
		var attack: float = minf(1.0, t / 0.0025)
		var ring_main: float = (
			sin(TAU * 312.0 * t) * 0.42 * exp(-t * 9.5)
			+ sin(TAU * 548.0 * t) * 0.34 * exp(-t * 11.5)
			+ sin(TAU * 886.0 * t) * 0.24 * exp(-t * 14.0)
			+ sin(TAU * 1365.0 * t) * 0.16 * exp(-t * 19.0)
			+ sin(TAU * 1980.0 * t) * 0.10 * exp(-t * 25.0)
		)
		var impact: float = (sin(TAU * 118.0 * t) * 0.55 + _rng.randf_range(-0.35, 0.35)) * exp(-t * 48.0)
		var t2: float = t - 0.055
		var clink2: float = 0.0
		if t2 >= 0.0:
			clink2 = (
				sin(TAU * 424.0 * t2) * 0.22 * exp(-t2 * 13.0)
				+ sin(TAU * 736.0 * t2) * 0.16 * exp(-t2 * 16.0)
			) * minf(1.0, t2 / 0.002)
		samples[i] = (ring_main + impact + clink2) * attack * 0.78
	return _make_wav(samples)


func _synth_store_timber() -> AudioStreamWAV:
	# Hollow dry wood knock / stacked plank double-thud
	var duration: float = 0.25
	var n: int = int(duration * _sample_rate)
	var samples := PackedFloat32Array()
	samples.resize(n)
	var lp: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(_sample_rate)
		lp = lerpf(lp, _rng.randf_range(-1.0, 1.0), 0.38)
		var env1: float = minf(1.0, t / 0.003) * exp(-t * 28.0)
		var wood1: float = (
			sin(TAU * 148.0 * t) * 0.55
			+ sin(TAU * 296.0 * t) * 0.32
			+ sin(TAU * 472.0 * t) * 0.16
			+ lp * 0.28 * exp(-t * 40.0)
		) * env1
		var t2: float = t - 0.068
		var wood2: float = 0.0
		if t2 >= 0.0:
			var env2: float = minf(1.0, t2 / 0.003) * exp(-t2 * 32.0)
			wood2 = (
				sin(TAU * 172.0 * t2) * 0.45
				+ sin(TAU * 344.0 * t2) * 0.26
				+ sin(TAU * 535.0 * t2) * 0.14
			) * env2
		samples[i] = (wood1 + wood2 * 0.75) * 0.85
	return _make_wav(samples)


func _synth_store_grain() -> AudioStreamWAV:
	# Crisp burlap sack settle & dry grain rustle
	var duration: float = 0.28
	var n: int = int(duration * _sample_rate)
	var samples := PackedFloat32Array()
	samples.resize(n)
	var prev: float = 0.0
	var bp: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(_sample_rate)
		var white: float = _rng.randf_range(-1.0, 1.0)
		# Simple high-pass then low-pass for crisp dry burlap/grain band
		var hp: float = white - prev * 0.72
		prev = white
		bp = lerpf(bp, hp, 0.42)
		var env1: float = minf(1.0, t / 0.015) * exp(-t * 16.0)
		var t2: float = t - 0.085
		var env2: float = 0.0
		if t2 >= 0.0:
			env2 = minf(1.0, t2 / 0.012) * exp(-t2 * 18.0) * 0.72
		var grain_mod: float = 0.72 + 0.28 * sin(TAU * 58.0 * t)
		var sack_thump: float = sin(TAU * 96.0 * t) * exp(-t * 36.0) * 0.22
		samples[i] = (bp * (env1 + env2) * grain_mod * 0.88 + sack_thump) * 0.9
	return _make_wav(samples)


func _synth_frontier_music_loop(duration: float) -> AudioStreamWAV:
	# Calm atmospheric D-Dorian frontier motif at 11025Hz (fast mobile synthesis, zero heap churn)
	var rate: int = 11025
	var n: int = maxi(64, int(float(rate) * duration))
	var samples := PackedFloat32Array()
	samples.resize(n)
	var notes: PackedFloat32Array = PackedFloat32Array([293.66, 349.23, 440.0, 523.25, 392.0, 440.0, 349.23, 329.63])
	var note_count: int = notes.size()
	var step_len: float = duration / float(note_count)
	var inv_rate: float = 1.0 / float(rate)
	for i in range(n):
		var t: float = float(i) * inv_rate
		var swell: float = 0.72 + 0.28 * sin(TAU * (t / duration))
		var drone: float = (
			sin(TAU * 73.42 * t) * 0.24
			+ sin(TAU * 110.0 * t) * 0.16
			+ sin(TAU * 146.83 * t) * 0.10
		) * swell

		var step_idx: int = mini(note_count - 1, int(t / step_len))
		var local_t: float = t - float(step_idx) * step_len
		var freq: float = notes[step_idx]
		var pluck_env: float = minf(1.0, local_t / 0.018) * exp(-local_t * 3.8)
		var pluck: float = (sin(TAU * freq * local_t) * 0.22 + sin(TAU * freq * 2.0 * local_t) * 0.07) * pluck_env

		var edge: float = 1.0
		if t < 0.04:
			edge = t / 0.04
		elif duration - t < 0.04:
			edge = (duration - t) / 0.04
		samples[i] = clampf((drone + pluck) * edge * 0.78, -0.95, 0.95)
	return _make_wav(samples, true, rate)


func _synth_siege_music_loop(duration: float) -> AudioStreamWAV:
	# Driving rhythmic war drums + brass fifth siege chords at 11025Hz (ZERO per-sample heap allocations)
	var rate: int = 11025
	var n: int = maxi(64, int(float(rate) * duration))
	var samples := PackedFloat32Array()
	samples.resize(n)
	var beat_len: float = duration / 8.0
	var chord_roots: PackedFloat32Array = PackedFloat32Array([146.83, 146.83, 130.81, 130.81, 116.54, 116.54, 110.0, 110.0])
	var inv_rate: float = 1.0 / float(rate)
	for i in range(n):
		var t: float = float(i) * inv_rate
		var beat_idx: int = mini(7, int(t / beat_len))
		var bt: float = t - float(beat_idx) * beat_len

		var drum: float = 0.0
		if beat_idx == 0 or beat_idx == 2 or beat_idx == 3 or beat_idx == 4 or beat_idx == 6:
			var k_freq: float = lerpf(118.0, 44.0, minf(1.0, bt * 9.0))
			drum += sin(TAU * k_freq * bt) * exp(-bt * 12.0) * 0.52

		if beat_idx == 1 or beat_idx == 5 or beat_idx == 7:
			var anv_env: float = exp(-bt * 24.0)
			var clang: float = (sin(TAU * 420.0 * bt) + sin(TAU * 685.0 * bt) * 0.65) * 0.16
			var noise_hit: float = _rng.randf_range(-1.0, 1.0) * 0.16
			drum += (clang + noise_hit) * anv_env

		var root: float = chord_roots[beat_idx]
		var fifth: float = root * 1.498
		var brass_env: float = minf(1.0, bt / 0.025) * (0.65 + 0.35 * exp(-bt * 4.0))
		var brass: float = (
			sin(TAU * root * t) * 0.20
			+ sin(TAU * root * 2.0 * t) * 0.11
			+ sin(TAU * fifth * t) * 0.16
		) * brass_env

		var edge: float = 1.0
		if t < 0.02:
			edge = t / 0.02
		elif duration - t < 0.02:
			edge = (duration - t) / 0.02
		samples[i] = clampf((drum + brass) * edge * 0.82, -0.95, 0.95)
	return _make_wav(samples, true, rate)


func _synth_hull_groan() -> AudioStreamWAV:
	var duration: float = 0.65
	var n: int = int(duration * float(_sample_rate))
	var samples := PackedFloat32Array()
	samples.resize(n)
	for i in range(n):
		var t: float = float(i) / float(_sample_rate)
		var env: float = sin(PI * clampf(t / duration, 0.0, 1.0)) * exp(-t * 1.4)
		var freq: float = lerpf(82.0, 56.0, t / duration) + sin(t * 28.0) * 6.0
		var creak: float = sin(TAU * freq * t) * 0.45 + sin(TAU * (freq * 2.38) * t) * 0.22 + sin(TAU * 310.0 * t) * 0.08
		samples[i] = clampf(creak * env * 0.68, -0.95, 0.95)
	return _make_wav(samples)


func _read_json_dict(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		push_warning("AudioManager: missing config at %s, using defaults." % path)
		return {}

	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_warning("AudioManager: unable to open %s, using defaults." % path)
		return {}

	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		return parsed as Dictionary

	push_warning("AudioManager: invalid JSON in %s, using defaults." % path)
	return {}
