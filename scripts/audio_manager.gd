extends Node

signal mute_changed(is_muted: bool)
signal volumes_changed(master_val: float, sfx_val: float, music_amb_val: float)

const CONFIG_PATH: String = "res://data/audio_config.json"
const FORBIDDEN_MIN_SEC: float = 18.5
const FORBIDDEN_MAX_SEC: float = 21.5

var is_muted: bool = false
var master_volume: float = 0.85
var sfx_volume: float = 0.85
var music_ambient_volume: float = 0.75

var _sample_rate: int = 22050
var _sfx_pool_size: int = 18
var _sfx_settings: Dictionary = {}
var _streams: Dictionary = {}
var _last_played_ms: Dictionary = {}

var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_cursor: int = 0
var _wind_player: AudioStreamPlayer = null
var _boiler_player: AudioStreamPlayer = null
var _frontier_music_player: AudioStreamPlayer = null
var _tense_music_player: AudioStreamPlayer = null
var _siege_music_player: AudioStreamPlayer = null

var _master_base_db: float = -2.0
var _ambience_base_db: float = -10.0
var _music_base_db: float = -8.5
var _sfx_base_db: float = -3.0

var _wind_volume_db: float = -8.0
var _boiler_idle_volume_db: float = -13.0
var _boiler_march_volume_db: float = -5.5
var _boiler_idle_pitch: float = 0.92
var _boiler_march_pitch: float = 1.18
var _boiler_transition_speed: float = 3.5

var _frontier_music_db: float = -6.0
var _tense_music_db: float = -5.5
var _siege_music_db: float = -4.0
var _music_crossfade_speed: float = 2.2
var _combat_music_active: bool = false
var _music_combat_blend: float = 0.0

var _is_marching: bool = false
var _boiler_blend: float = 0.0
var _menu_mode: bool = true
var _rng := RandomNumberGenerator.new()

var _visual_audio_pack_cfg: Dictionary = {}
var _target_wind_pitch: float = 0.95
var _target_wind_db: float = -9.0
var _boiler_burn_intensity: float = 0.0
var _music_target_blend: float = 0.0
var _hull_tilt_ratio: float = 0.0
var _hull_groan_cooldown: float = 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rng.seed = 90125
	var cfg: Dictionary = _load_config()
	_sync_initial_volumes_from_save()
	_setup_buses(cfg)
	_build_all_streams()
	_setup_players()
	apply_bus_volumes()


func _sync_initial_volumes_from_save() -> void:
	if SaveManager != null and SaveManager.has_method("get_audio_settings"):
		var s: Dictionary = SaveManager.get_audio_settings()
		master_volume = clampf(float(s.get("master_volume", master_volume)), 0.0, 1.0)
		sfx_volume = clampf(float(s.get("sfx_volume", sfx_volume)), 0.0, 1.0)
		music_ambient_volume = clampf(float(s.get("music_ambient_volume", music_ambient_volume)), 0.0, 1.0)


func set_muted(muted: bool) -> void:
	is_muted = muted
	apply_bus_volumes()
	mute_changed.emit(is_muted)


func set_master_volume(val: float) -> void:
	master_volume = clampf(val, 0.0, 1.0)
	if master_volume > 0.01 and is_muted:
		is_muted = false
		mute_changed.emit(false)
	apply_bus_volumes()
	volumes_changed.emit(master_volume, sfx_volume, music_ambient_volume)


func set_sfx_volume(val: float) -> void:
	sfx_volume = clampf(val, 0.0, 1.0)
	apply_bus_volumes()
	volumes_changed.emit(master_volume, sfx_volume, music_ambient_volume)


func set_music_ambient_volume(val: float) -> void:
	music_ambient_volume = clampf(val, 0.0, 1.0)
	apply_bus_volumes()
	volumes_changed.emit(master_volume, sfx_volume, music_ambient_volume)


func apply_bus_volumes() -> void:
	var master_idx: int = AudioServer.get_bus_index("Master")
	if master_idx != -1:
		var eff_m: float = master_volume / 0.85
		AudioServer.set_bus_mute(master_idx, is_muted or master_volume <= 0.005)
		AudioServer.set_bus_volume_db(master_idx, _master_base_db + linear_to_db(maxf(0.0005, eff_m)))

	var sfx_idx: int = AudioServer.get_bus_index("SFX")
	if sfx_idx != -1:
		var eff_s: float = sfx_volume / 0.85
		AudioServer.set_bus_mute(sfx_idx, sfx_volume <= 0.005)
		AudioServer.set_bus_volume_db(sfx_idx, _sfx_base_db + linear_to_db(maxf(0.0005, eff_s)))

	var eff_ma: float = music_ambient_volume / 0.75
	var ma_mute: bool = music_ambient_volume <= 0.005
	var mus_idx: int = AudioServer.get_bus_index("Music")
	if mus_idx != -1:
		AudioServer.set_bus_mute(mus_idx, ma_mute)
		AudioServer.set_bus_volume_db(mus_idx, _music_base_db + linear_to_db(maxf(0.0005, eff_ma)))
	var amb_idx: int = AudioServer.get_bus_index("Ambience")
	if amb_idx != -1:
		AudioServer.set_bus_mute(amb_idx, ma_mute)
		AudioServer.set_bus_volume_db(amb_idx, _ambience_base_db + linear_to_db(maxf(0.0005, eff_ma)))


func set_menu_mode(in_menu: bool) -> void:
	_menu_mode = in_menu
	if in_menu:
		_is_marching = false
		_boiler_burn_intensity = 0.0
		_boiler_blend = 0.0
		_hull_tilt_ratio = 0.0
		_combat_music_active = false
		_music_target_blend = 0.0
		_music_combat_blend = 0.0
		if _wind_player != null and is_instance_valid(_wind_player) and _wind_player.playing:
			_wind_player.stop()
		if _boiler_player != null and is_instance_valid(_boiler_player) and _boiler_player.playing:
			_boiler_player.stop()
		if _tense_music_player != null and is_instance_valid(_tense_music_player) and _tense_music_player.playing:
			_tense_music_player.stop()
		if _siege_music_player != null and is_instance_valid(_siege_music_player) and _siege_music_player.playing:
			_siege_music_player.stop()
		_apply_music_crossfade()
		if _frontier_music_player != null and is_instance_valid(_frontier_music_player) and _frontier_music_player.stream != null and not _frontier_music_player.playing:
			_frontier_music_player.play()
	else:
		if _wind_player != null and is_instance_valid(_wind_player) and _wind_player.stream != null and not _wind_player.playing:
			_wind_player.play()
		if _boiler_player != null and is_instance_valid(_boiler_player) and _boiler_player.stream != null and not _boiler_player.playing:
			_boiler_player.play()
		if _frontier_music_player != null and is_instance_valid(_frontier_music_player) and _frontier_music_player.stream != null and not _frontier_music_player.playing:
			_frontier_music_player.play()
		_apply_music_crossfade()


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
			_music_target_blend = 0.48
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


func _is_forbidden_duration(stream: AudioStream) -> bool:
	if stream == null:
		return true
	var len_sec: float = stream.get_length()
	return len_sec >= FORBIDDEN_MIN_SEC and len_sec <= FORBIDDEN_MAX_SEC


func _register_stream(key: String, stream: AudioStream) -> void:
	if stream == null:
		return
	if _is_forbidden_duration(stream):
		push_warning("AudioManager: rejected %s due to forbidden 19s/20s duration (%.2fs)." % [key, stream.get_length()])
		return
	_streams[key] = stream


func play_sfx(sfx_name: String, intensity: float = 1.0, pitch_bias: float = 0.0) -> void:
	if is_muted or master_volume <= 0.005 or sfx_volume <= 0.005 or not _streams.has(sfx_name) or _sfx_players.is_empty():
		return
	var stream_val: Variant = _streams.get(sfx_name, null)
	if not (stream_val is AudioStream):
		return
	var stream: AudioStream = stream_val as AudioStream
	if _is_forbidden_duration(stream):
		return

	var cfg_raw: Variant = _sfx_settings.get(sfx_name, {})
	var cfg: Dictionary = cfg_raw if cfg_raw is Dictionary else {}

	var cooldown_sec: float = float(cfg.get("cooldown_sec", 0.05))
	var now_ms: int = Time.get_ticks_msec()
	var prev_ms: int = int(_last_played_ms.get(sfx_name, -999999))
	if float(now_ms - prev_ms) / 1000.0 < cooldown_sec:
		return
	_last_played_ms[sfx_name] = now_ms

	# Prefer free voice first to prevent unnecessary voice cutoffs
	var player: AudioStreamPlayer = null
	for cand in _sfx_players:
		if cand != null and is_instance_valid(cand) and not cand.playing:
			player = cand
			break
	if player == null:
		player = _sfx_players[_sfx_cursor]
		_sfx_cursor = (_sfx_cursor + 1) % _sfx_players.size()
	if player == null or not is_instance_valid(player):
		return

	var vol_db: float = float(cfg.get("volume_db", -5.0)) + linear_to_db(clampf(intensity, 0.35, 1.5))
	var pitch_min: float = float(cfg.get("pitch_min", 0.95))
	var pitch_max: float = float(cfg.get("pitch_max", 1.05))
	var p: float = clampf(_rng.randf_range(pitch_min, pitch_max) + clampf(pitch_bias, -0.25, 0.25), 0.55, 1.85)

	player.stream = stream
	player.volume_db = clampf(vol_db, -36.0, 3.0)
	player.pitch_scale = p
	player.play()


func play_stockpile_sfx(resource_type: String, amount: int = 1) -> void:
	var inten: float = clampf(0.75 + log(float(maxi(1, amount)) + 1.0) * 0.14, 0.75, 1.25)
	match resource_type.to_lower():
		"coal", "fuel":
			play_sfx("stockpile_coal", inten)
		"ore", "steel", "iron":
			play_sfx("store_metal", inten)
		"lumber", "planks", "wood":
			play_sfx("store_timber", inten)
		"ammo", "shells":
			play_sfx("stockpile_ammo", inten)
		"repair", "kit":
			play_sfx("stockpile_repair", inten)
		"food", "rations", "eggs", "forage":
			play_sfx("store_grain", inten)
		"salvage", "relics", "cores", "scrap":
			play_sfx("salvage_collect", inten)
		"crate", "supply":
			play_sfx("crate_pickup", inten)
		_:
			play_sfx("deposit_chime", inten)


func play_storage_sfx(resource_type: String) -> void:
	play_stockpile_sfx(resource_type, 1)


func _process(delta: float) -> void:
	var unscaled_dt: float = clampf(delta / maxf(0.1, Engine.time_scale), 0.0, 0.1)

	if not _menu_mode:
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

	# 3-State Dynamic Music (calm = 0.0, tense = 0.48, battle = 1.0)
	if _frontier_music_player != null and is_instance_valid(_frontier_music_player):
		var m_target: float = 0.0 if _menu_mode else _music_target_blend
		if not is_equal_approx(_music_combat_blend, m_target):
			var mw: float = 1.0 - exp(-_music_crossfade_speed * unscaled_dt)
			_music_combat_blend = lerpf(_music_combat_blend, m_target, mw)
			if absf(_music_combat_blend - m_target) < 0.002:
				_music_combat_blend = m_target
			_apply_music_crossfade()


func _apply_music_crossfade() -> void:
	if _frontier_music_player == null or not is_instance_valid(_frontier_music_player):
		return
	var b: float = clampf(_music_combat_blend, 0.0, 1.0)
	var f_w: float = clampf(1.0 - (b / 0.55), 0.0, 1.0)
	var t_w: float = clampf(1.0 - absf(b - 0.48) / 0.48, 0.0, 1.0)
	var s_w: float = clampf((b - 0.42) / 0.58, 0.0, 1.0)

	_frontier_music_player.volume_db = _frontier_music_db + linear_to_db(maxf(0.0008, f_w))
	if _tense_music_player != null and is_instance_valid(_tense_music_player):
		_tense_music_player.volume_db = _tense_music_db + linear_to_db(maxf(0.0008, t_w))
		if t_w > 0.02 and not _menu_mode:
			if _tense_music_player.stream != null and not _tense_music_player.playing:
				_tense_music_player.play()
		elif _tense_music_player.playing:
			_tense_music_player.stop()

	if _siege_music_player != null and is_instance_valid(_siege_music_player):
		_siege_music_player.volume_db = _siege_music_db + linear_to_db(maxf(0.0008, s_w))
		if s_w > 0.02 and not _menu_mode:
			if _siege_music_player.stream != null and not _siege_music_player.playing:
				_siege_music_player.play()
		elif _siege_music_player.playing:
			_siege_music_player.stop()


func _load_config() -> Dictionary:
	var cfg: Dictionary = _read_json_dict(CONFIG_PATH)
	_sample_rate = clampi(int(cfg.get("sample_rate", _sample_rate)), 11025, 44100)
	_sfx_pool_size = clampi(int(cfg.get("sfx_pool_size", _sfx_pool_size)), 8, 24)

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
	_tense_music_db = float(mus.get("tense_volume_db", _tense_music_db))
	_siege_music_db = float(mus.get("siege_volume_db", _siege_music_db))
	_music_crossfade_speed = maxf(0.4, float(mus.get("crossfade_speed", _music_crossfade_speed)))

	var sfx_raw: Variant = cfg.get("sfx", {})
	_sfx_settings = sfx_raw if sfx_raw is Dictionary else {}
	return cfg


func _setup_buses(cfg: Dictionary) -> void:
	var buses_raw: Variant = cfg.get("buses", {})
	var buses: Dictionary = buses_raw if buses_raw is Dictionary else {}
	_master_base_db = float(buses.get("master_db", -2.0))
	_ambience_base_db = float(buses.get("ambience_db", -10.0))
	_music_base_db = float(buses.get("music_db", -8.5))
	_sfx_base_db = float(buses.get("sfx_db", -3.0))

	var master_idx: int = AudioServer.get_bus_index("Master")
	if master_idx != -1:
		var has_limiter: bool = false
		for e_i in range(AudioServer.get_bus_effect_count(master_idx)):
			if AudioServer.get_bus_effect(master_idx, e_i) is AudioEffectLimiter:
				has_limiter = true
				break
		if not has_limiter:
			var limiter := AudioEffectLimiter.new()
			limiter.ceiling_db = -1.0
			limiter.threshold_db = -4.0
			AudioServer.add_bus_effect(master_idx, limiter)

	_ensure_bus("Ambience", "Master", _ambience_base_db)
	_ensure_bus("Music", "Master", _music_base_db)
	_ensure_bus("SFX", "Master", _sfx_base_db)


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
		_wind_player.stream = _streams["wind"] as AudioStream
	_wind_player.volume_db = _wind_volume_db
	add_child(_wind_player)

	_boiler_player = AudioStreamPlayer.new()
	_boiler_player.bus = amb_bus
	if _streams.get("boiler") != null:
		_boiler_player.stream = _streams["boiler"] as AudioStream
	_boiler_player.volume_db = _boiler_idle_volume_db
	_boiler_player.pitch_scale = _boiler_idle_pitch
	add_child(_boiler_player)

	_frontier_music_player = AudioStreamPlayer.new()
	_frontier_music_player.bus = mus_bus
	add_child(_frontier_music_player)

	_tense_music_player = AudioStreamPlayer.new()
	_tense_music_player.bus = mus_bus
	add_child(_tense_music_player)

	_siege_music_player = AudioStreamPlayer.new()
	_siege_music_player.bus = mus_bus
	add_child(_siege_music_player)

	_sfx_players.clear()
	for _i in range(_sfx_pool_size):
		var p := AudioStreamPlayer.new()
		p.bus = sfx_bus
		add_child(p)
		_sfx_players.append(p)

	if not _menu_mode:
		if _wind_player.stream != null:
			_wind_player.play()
		if _boiler_player.stream != null:
			_boiler_player.play()

	call_deferred("_init_music_stage_1")


func _init_music_stage_1() -> void:
	if not is_inside_tree():
		return
	var frontier_wav: AudioStreamWAV = _synth_frontier_music_loop(6.4)
	if frontier_wav != null and not _is_forbidden_duration(frontier_wav):
		_register_stream("music_frontier", frontier_wav)
		if _frontier_music_player != null and is_instance_valid(_frontier_music_player):
			_frontier_music_player.stream = frontier_wav
			_apply_music_crossfade()
			_frontier_music_player.play()
	call_deferred("_init_music_stage_2")


func _init_music_stage_2() -> void:
	if not is_inside_tree():
		return
	var tense_wav: AudioStreamWAV = _synth_tense_music_loop(4.8)
	if tense_wav != null and not _is_forbidden_duration(tense_wav):
		_register_stream("music_tense", tense_wav)
		if _tense_music_player != null and is_instance_valid(_tense_music_player):
			_tense_music_player.stream = tense_wav
	call_deferred("_init_music_stage_3")


func _init_music_stage_3() -> void:
	if not is_inside_tree():
		return
	var siege_wav: AudioStreamWAV = _synth_siege_music_loop(3.2)
	if siege_wav != null and not _is_forbidden_duration(siege_wav):
		_register_stream("music_siege", siege_wav)
		if _siege_music_player != null and is_instance_valid(_siege_music_player):
			_siege_music_player.stream = siege_wav
			_apply_music_crossfade()


func _build_all_streams() -> void:
	# Ambience loops (short procedural seamless loops; strictly outside 18.5-21.5s)
	_register_stream("wind", _synth_wind_loop(2.2))
	_register_stream("boiler", _synth_boiler_loop(1.4))

	# Units & characters
	_register_stream("unit_footstep", _synth_unit_footstep())
	_register_stream("unit_hit", _synth_unit_hit())
	_register_stream("unit_death", _synth_unit_death())
	_register_stream("radio_cue", _synth_radio_cue())
	_register_stream("sword_slash", _synth_sword_slash())
	_register_stream("rifle_shot", _synth_rifle_shot())
	_register_stream("breacher_blast", _synth_breacher_blast())
	_register_stream("axe_chop", _synth_axe_chop())
	_register_stream("worker_mine", _synth_worker_mine())
	_register_stream("civilian_hammer", _synth_civilian_hammer())

	# Titan & heavy mechanics
	_register_stream("leg_step", _synth_leg_step())
	_register_stream("terrain_crush", _synth_terrain_crush())
	_register_stream("hull_impact", _synth_hull_impact())
	_register_stream("hull_groan", _synth_hull_groan())
	_register_stream("cannon_fire", _synth_cannon_fire())
	_register_stream("flak_fire", _synth_flak_fire())
	_register_stream("harpoon_launch", _synth_harpoon_launch())
	_register_stream("harpoon_lock", _synth_harpoon_lock())
	_register_stream("bridge_drop", _synth_bridge_drop())
	_register_stream("rocket_launch", _synth_rocket_launch())
	_register_stream("heart_surge", _synth_heart_surge())
	_register_stream("anchor_slam", _synth_anchor_slam())
	_register_stream("ramp_clank", _synth_ramp_clank())
	_register_stream("furnace_pulse", _synth_furnace_pulse())
	_register_stream("sawmill_buzz", _synth_sawmill_buzz())

	# Objects, hazards & environment
	_register_stream("tree_fall", _synth_tree_fall())
	_register_stream("bush_rustle", _synth_bush_rustle())
	_register_stream("rock_hit", _synth_rock_hit())
	_register_stream("rock_shatter", _synth_rock_shatter())
	_register_stream("cliff_thud", _synth_cliff_thud())
	_register_stream("hazard_mine_blast", _synth_explosion_heavy(0.46))
	_register_stream("hazard_spike_hit", _synth_hazard_spike_hit())
	_register_stream("hazard_acid_sizzle", _synth_hazard_acid_sizzle())
	_register_stream("explosion_heavy", _synth_explosion_heavy(0.58))
	_register_stream("spark_crackle", _synth_spark_crackle())
	_register_stream("fire_crackle", _synth_fire_crackle())

	# Stockpiling, logistics & building
	_register_stream("crate_pickup", _synth_crate_pickup())
	_register_stream("stockpile_coal", _synth_stockpile_coal())
	_register_stream("store_timber", _synth_store_timber())
	_register_stream("store_metal", _synth_store_metal())
	_register_stream("stockpile_ammo", _synth_stockpile_ammo())
	_register_stream("stockpile_repair", _synth_stockpile_repair())
	_register_stream("store_grain", _synth_store_grain())
	_register_stream("salvage_collect", _synth_salvage_collect())
	_register_stream("deposit_chime", _synth_deposit_chime())
	_register_stream("build_place", _synth_build_place())
	_register_stream("build_upgrade", _synth_build_upgrade())
	_register_stream("build_demolish", _synth_build_demolish())

	# UI & mode events
	_register_stream("victory_fanfare", _synth_victory_fanfare())
	_register_stream("defeat_chord", _synth_defeat_chord())
	_register_stream("wave_horn", _synth_wave_horn())
	_register_stream("ui_click", _synth_ui_click())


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


func _soft_warm(x: float) -> float:
	return x / (1.0 + 0.35 * absf(x))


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

	var fade: int = mini(1100, int(floor(float(n) / 6.0)))
	var out := PackedFloat32Array(raw)
	for i in range(fade):
		var w: float = float(i) / float(maxi(1, fade))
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


func _synth_unit_footstep() -> AudioStreamWAV:
	var duration: float = 0.07
	var n: int = int(duration * float(_sample_rate))
	var samples := PackedFloat32Array()
	samples.resize(n)
	var lp: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(_sample_rate)
		var env: float = minf(1.0, t / 0.004) * exp(-t * 48.0)
		lp = lerpf(lp, _rng.randf_range(-1.0, 1.0), 0.35)
		samples[i] = (sin(TAU * 95.0 * t) * 0.45 + lp * 0.55) * env * 0.65
	return _make_wav(samples)


func _synth_unit_hit() -> AudioStreamWAV:
	var duration: float = 0.13
	var n: int = int(duration * float(_sample_rate))
	var samples := PackedFloat32Array()
	samples.resize(n)
	var inv_rate: float = 1.0 / float(_sample_rate)
	var phase: float = 0.0
	var lp1: float = 0.0
	var lp2: float = 0.0
	for i in range(n):
		var t: float = float(i) * inv_rate
		var env: float = minf(1.0, t / 0.0025) * exp(-t * 30.0)
		var thump_f: float = 62.0 + 50.0 * exp(-t * 36.0)
		phase += TAU * thump_f * inv_rate
		lp1 = lerpf(lp1, _rng.randf_range(-1.0, 1.0), 0.34)
		lp2 = lerpf(lp2, lp1, 0.28)
		var thump: float = sin(phase) * 0.62 * exp(-t * 34.0)
		var leather: float = lp2 * 0.68 * exp(-t * 28.0)
		var plate: float = (sin(TAU * 245.0 * t) * 0.22 + sin(TAU * 392.0 * t) * 0.12) * exp(-t * 42.0)
		samples[i] = _soft_warm((thump + leather + plate) * minf(1.0, t / 0.002) * 0.95) * env * 0.95
	return _make_wav(samples)


func _synth_unit_death() -> AudioStreamWAV:
	var duration: float = 0.34
	var n: int = int(duration * float(_sample_rate))
	var samples := PackedFloat32Array()
	samples.resize(n)
	var inv_rate: float = 1.0 / float(_sample_rate)
	var phase: float = 0.0
	var lp1: float = 0.0
	var lp2: float = 0.0
	var grit_lp: float = 0.0
	for i in range(n):
		var t: float = float(i) * inv_rate
		var f: float = 46.0 + 32.0 * exp(-t * 20.0)
		phase += TAU * f * inv_rate
		var w: float = _rng.randf_range(-1.0, 1.0)
		lp1 = lerpf(lp1, w, 0.26)
		lp2 = lerpf(lp2, lp1, 0.22)
		var body_env: float = minf(1.0, t / 0.006) * exp(-t * 14.0)
		var body: float = (sin(phase) * 0.68 + lp2 * 0.56) * body_env
		var gear: float = 0.0
		var t2: float = t - 0.11
		if t2 >= 0.0:
			grit_lp = lerpf(grit_lp, w, 0.38)
			var clatter: float = (
				sin(TAU * 290.0 * t2) * 0.28
				+ sin(TAU * 478.0 * t2) * 0.18
				+ sin(TAU * 740.0 * t2) * 0.10
			)
			gear = (clatter + grit_lp * 0.25) * minf(1.0, t2 / 0.003) * exp(-t2 * 20.0)
		samples[i] = _soft_warm((body + gear * 0.72) * 0.88)
	return _make_wav(samples)


func _synth_radio_cue() -> AudioStreamWAV:
	var duration: float = 0.20
	var n: int = int(duration * float(_sample_rate))
	var samples := PackedFloat32Array()
	samples.resize(n)
	var inv_rate: float = 1.0 / float(_sample_rate)
	var prev_w: float = 0.0
	var lp_s: float = 0.0
	var click_lp: float = 0.0
	for i in range(n):
		var t: float = float(i) * inv_rate
		var w: float = _rng.randf_range(-1.0, 1.0)
		var hp: float = w - prev_w * 0.82
		prev_w = w
		lp_s = lerpf(lp_s, hp, 0.28)
		click_lp = lerpf(click_lp, w, 0.45)

		var ptt_in: float = (sin(TAU * 340.0 * t) * 0.35 + click_lp * 0.5) * minf(1.0, t / 0.001) * exp(-t * 140.0)
		var tube_env: float = (minf(1.0, maxf(0.0, t - 0.008) / 0.015) if t >= 0.008 else 0.0) * (exp(-maxf(0.0, t - 0.13) * 32.0) if t > 0.13 else 1.0)
		var radio_body: float = (lp_s * 0.46 + sin(TAU * 115.0 * t) * 0.14 + sin(TAU * 230.0 * t) * 0.06) * tube_env
		var ptt_out: float = 0.0
		var tr: float = t - 0.16
		if tr >= 0.0:
			ptt_out = (sin(TAU * 285.0 * tr) * 0.28 + click_lp * 0.36) * exp(-tr * 160.0)
		samples[i] = _soft_warm((ptt_in + radio_body + ptt_out) * 0.82)
	return _make_wav(samples)


func _synth_worker_mine() -> AudioStreamWAV:
	var duration: float = 0.18
	var n: int = int(duration * float(_sample_rate))
	var samples := PackedFloat32Array()
	samples.resize(n)
	var inv_rate: float = 1.0 / float(_sample_rate)
	var lp: float = 0.0
	for i in range(n):
		var t: float = float(i) * inv_rate
		var w: float = _rng.randf_range(-1.0, 1.0)
		lp = lerpf(lp, w, 0.36)
		var crack: float = w * 0.55 * exp(-t * 90.0)
		var thud: float = sin(TAU * 125.0 * t) * 0.48 * exp(-t * 28.0)
		var pick_ring: float = (
			sin(TAU * 415.0 * t) * 0.32 * exp(-t * 26.0)
			+ sin(TAU * 695.0 * t) * 0.22 * exp(-t * 30.0)
			+ sin(TAU * 1130.0 * t) * 0.12 * exp(-t * 36.0)
		)
		var t2: float = t - 0.06
		var crumble: float = 0.0
		if t2 >= 0.0:
			crumble = lp * 0.38 * minf(1.0, t2 / 0.008) * exp(-t2 * 22.0)
		samples[i] = _soft_warm((crack + thud + pick_ring + crumble) * minf(1.0, t / 0.002) * 0.82)
	return _make_wav(samples)


func _synth_civilian_hammer() -> AudioStreamWAV:
	var duration: float = 0.14
	var n: int = int(duration * float(_sample_rate))
	var samples := PackedFloat32Array()
	samples.resize(n)
	var inv_rate: float = 1.0 / float(_sample_rate)
	var lp: float = 0.0
	for i in range(n):
		var t: float = float(i) * inv_rate
		lp = lerpf(lp, _rng.randf_range(-1.0, 1.0), 0.34)
		var impact: float = lp * 0.52 * exp(-t * 65.0)
		var body: float = sin(TAU * 185.0 * t) * 0.55 * exp(-t * 36.0)
		var tap: float = (sin(TAU * 468.0 * t) * 0.26 + sin(TAU * 782.0 * t) * 0.14) * exp(-t * 38.0)
		samples[i] = _soft_warm((impact + body + tap) * minf(1.0, t / 0.002) * 0.80)
	return _make_wav(samples)


func _synth_leg_step() -> AudioStreamWAV:
	var duration: float = 0.28
	var n: int = int(duration * float(_sample_rate))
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


func _synth_terrain_crush() -> AudioStreamWAV:
	var duration: float = 0.22
	var n: int = int(duration * float(_sample_rate))
	var samples := PackedFloat32Array()
	samples.resize(n)
	var lp: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(_sample_rate)
		lp = lerpf(lp, _rng.randf_range(-1.0, 1.0), 0.42)
		var thud: float = sin(TAU * (78.0 + 48.0 * exp(-t * 25.0)) * t) * exp(-t * 18.0) * 0.55
		var snap: float = lp * (exp(-t * 24.0) + 0.55 * exp(-maxf(0.0, t - 0.06) * 30.0)) * 0.6
		samples[i] = clampf((thud + snap) * minf(1.0, t / 0.003), -0.95, 0.95)
	return _make_wav(samples)


func _synth_hull_impact() -> AudioStreamWAV:
	var duration: float = 0.26
	var n: int = int(duration * float(_sample_rate))
	var samples := PackedFloat32Array()
	samples.resize(n)
	var phase: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(_sample_rate)
		phase += TAU * (48.0 + 95.0 * exp(-t * 22.0)) / float(_sample_rate)
		var metal: float = (sin(TAU * 235.0 * t) * 0.32 + sin(TAU * 412.0 * t) * 0.22) * exp(-t * 15.0)
		var punch: float = sin(phase) * exp(-t * 14.0) * 0.75
		samples[i] = (punch + metal) * minf(1.0, t / 0.003) * 0.85
	return _make_wav(samples)


func _synth_cannon_fire() -> AudioStreamWAV:
	var duration: float = 0.36
	var n: int = int(duration * float(_sample_rate))
	var samples := PackedFloat32Array()
	samples.resize(n)
	var phase: float = 0.0
	var lp: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(_sample_rate)
		phase += TAU * (34.0 + 135.0 * exp(-t * 18.0)) / float(_sample_rate)
		lp = lerpf(lp, _rng.randf_range(-1.0, 1.0), 0.34)
		var boom: float = sin(phase) * exp(-t * 8.5) * 0.82
		var blast: float = lp * exp(-t * 14.0) * 0.62
		samples[i] = clampf((boom + blast) * minf(1.0, t / 0.002), -0.95, 0.95)
	return _make_wav(samples)


func _synth_flak_fire() -> AudioStreamWAV:
	var duration: float = 0.16
	var n: int = int(duration * float(_sample_rate))
	var samples := PackedFloat32Array()
	samples.resize(n)
	var prev: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(_sample_rate)
		var w: float = _rng.randf_range(-1.0, 1.0)
		var punch: float = sin(TAU * (150.0 + 210.0 * exp(-t * 32.0)) * t) * exp(-t * 22.0) * 0.65
		var snap: float = (w - prev * 0.4) * exp(-t * 26.0) * 0.55
		prev = w
		samples[i] = clampf((punch + snap) * minf(1.0, t / 0.002), -0.95, 0.95)
	return _make_wav(samples)


func _synth_rocket_launch() -> AudioStreamWAV:
	var duration: float = 0.38
	var n: int = int(duration * float(_sample_rate))
	var samples := PackedFloat32Array()
	samples.resize(n)
	var inv_rate: float = 1.0 / float(_sample_rate)
	var phase: float = 0.0
	var lp1: float = 0.0
	var lp2: float = 0.0
	for i in range(n):
		var t: float = float(i) * inv_rate
		var pop_f: float = 52.0 + 43.0 * exp(-t * 38.0)
		phase += TAU * pop_f * inv_rate
		var ignite: float = sin(phase) * exp(-t * 28.0) * 0.58
		lp1 = lerpf(lp1, _rng.randf_range(-1.0, 1.0), 0.32)
		lp2 = lerpf(lp2, lp1, 0.28)
		var env: float = minf(1.0, t / 0.025) * exp(-maxf(0.0, t - 0.06) * 5.8)
		var flutter: float = 0.86 + 0.14 * sin(TAU * 42.0 * t)
		var roar: float = (lp2 * 0.82 + sin(TAU * 76.0 * t) * 0.18) * flutter * env
		samples[i] = _soft_warm((ignite + roar) * 0.92)
	return _make_wav(samples)


func _synth_heart_surge() -> AudioStreamWAV:
	var duration: float = 0.68
	var n: int = int(duration * float(_sample_rate))
	var samples := PackedFloat32Array()
	samples.resize(n)
	var phase: float = 0.0
	var lp: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(_sample_rate)
		var f: float = lerpf(55.0, 145.0, minf(1.0, t * 2.2))
		phase += TAU * f / float(_sample_rate)
		lp = lerpf(lp, _rng.randf_range(-1.0, 1.0), 0.25)
		var env: float = minf(1.0, t / 0.04) * exp(-t * 3.4)
		var roar: float = (sin(phase) * 0.58 + sin(phase * 1.5) * 0.24 + lp * 0.42) * env
		samples[i] = clampf(roar * 0.9, -0.95, 0.95)
	return _make_wav(samples)


func _synth_tree_fall() -> AudioStreamWAV:
	var duration: float = 0.34
	var n: int = int(duration * float(_sample_rate))
	var samples := PackedFloat32Array()
	samples.resize(n)
	var lp: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(_sample_rate)
		lp = lerpf(lp, _rng.randf_range(-1.0, 1.0), 0.3)
		var crack: float = _rng.randf_range(-0.6, 0.6) * exp(-t * 32.0)
		var thump_t: float = maxf(0.0, t - 0.14)
		var thud: float = (sin(TAU * 62.0 * thump_t) * 0.6 + lp * 0.35) * (exp(-thump_t * 16.0) if t >= 0.14 else 0.0)
		samples[i] = clampf((crack + thud) * 0.85, -0.95, 0.95)
	return _make_wav(samples)


func _synth_bush_rustle() -> AudioStreamWAV:
	var duration: float = 0.18
	var n: int = int(duration * float(_sample_rate))
	var samples := PackedFloat32Array()
	samples.resize(n)
	var prev: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(_sample_rate)
		var w: float = _rng.randf_range(-1.0, 1.0)
		var hp: float = (w - prev * 0.78) * 0.6
		prev = w
		var env: float = sin(PI * clampf(t / duration, 0.0, 1.0))
		samples[i] = hp * env * 0.55
	return _make_wav(samples)


func _synth_rock_hit() -> AudioStreamWAV:
	var duration: float = 0.20
	var n: int = int(duration * float(_sample_rate))
	var samples := PackedFloat32Array()
	samples.resize(n)
	for i in range(n):
		var t: float = float(i) / float(_sample_rate)
		var impact: float = (sin(TAU * 135.0 * t) * 0.6 + sin(TAU * 280.0 * t) * 0.25 + _rng.randf_range(-0.4, 0.4)) * exp(-t * 24.0)
		samples[i] = impact * minf(1.0, t / 0.002) * 0.8
	return _make_wav(samples)


func _synth_rock_shatter() -> AudioStreamWAV:
	var duration: float = 0.42
	var n: int = int(duration * float(_sample_rate))
	var samples := PackedFloat32Array()
	samples.resize(n)
	var lp: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(_sample_rate)
		lp = lerpf(lp, _rng.randf_range(-1.0, 1.0), 0.4)
		var main_c: float = (sin(TAU * 68.0 * t) * 0.55 + lp * 0.6) * exp(-t * 9.5)
		var crumble: float = _rng.randf_range(-0.35, 0.35) * (0.5 + 0.5 * sin(t * 95.0)) * exp(-maxf(0.0, t - 0.1) * 12.0)
		samples[i] = clampf((main_c + crumble) * 0.85, -0.95, 0.95)
	return _make_wav(samples)


func _synth_cliff_thud() -> AudioStreamWAV:
	var duration: float = 0.30
	var n: int = int(duration * float(_sample_rate))
	var samples := PackedFloat32Array()
	samples.resize(n)
	for i in range(n):
		var t: float = float(i) / float(_sample_rate)
		samples[i] = (sin(TAU * 42.0 * t) * 0.82 + sin(TAU * 84.0 * t) * 0.25) * minf(1.0, t / 0.004) * exp(-t * 10.5)
	return _make_wav(samples)


func _synth_hazard_spike_hit() -> AudioStreamWAV:
	var duration: float = 0.16
	var n: int = int(duration * float(_sample_rate))
	var samples := PackedFloat32Array()
	samples.resize(n)
	var inv_rate: float = 1.0 / float(_sample_rate)
	var prev_w: float = 0.0
	var bp: float = 0.0
	for i in range(n):
		var t: float = float(i) * inv_rate
		var w: float = _rng.randf_range(-1.0, 1.0)
		var hp: float = w - prev_w * 0.72
		prev_w = w
		bp = lerpf(bp, hp, 0.36)
		var snap: float = bp * 0.62 * exp(-t * 42.0)
		var twang: float = (sin(TAU * 318.0 * t) * 0.34 + sin(TAU * 545.0 * t) * 0.18) * exp(-t * 32.0)
		samples[i] = _soft_warm((snap + twang) * minf(1.0, t / 0.0015) * 0.85)
	return _make_wav(samples)


func _synth_hazard_acid_sizzle() -> AudioStreamWAV:
	var duration: float = 0.24
	var n: int = int(duration * float(_sample_rate))
	var samples := PackedFloat32Array()
	samples.resize(n)
	var prev: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(_sample_rate)
		var w: float = _rng.randf_range(-1.0, 1.0)
		var hiss: float = (w - prev * 0.85) * 0.55
		prev = w
		var env: float = minf(1.0, t / 0.02) * exp(-t * 9.5)
		samples[i] = hiss * env * 0.72
	return _make_wav(samples)


func _synth_explosion_heavy(duration: float = 0.55) -> AudioStreamWAV:
	var n: int = int(duration * float(_sample_rate))
	var samples := PackedFloat32Array()
	samples.resize(n)
	var phase: float = 0.0
	var lp: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(_sample_rate)
		phase += TAU * (26.0 + 98.0 * exp(-t * 14.0)) / float(_sample_rate)
		lp = lerpf(lp, _rng.randf_range(-1.0, 1.0), 0.36)
		var env: float = minf(1.0, t / 0.003) * exp(-t * 5.8)
		samples[i] = clampf((sin(phase) * 0.72 + lp * 0.65) * env, -0.95, 0.95)
	return _make_wav(samples)


func _synth_spark_crackle() -> AudioStreamWAV:
	var duration: float = 0.14
	var n: int = int(duration * float(_sample_rate))
	var samples := PackedFloat32Array()
	samples.resize(n)
	var prev: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(_sample_rate)
		var w: float = _rng.randf_range(-1.0, 1.0)
		var pop: float = (w - prev * 0.8) * (1.0 if absf(w) > 0.62 else 0.25)
		prev = w
		samples[i] = pop * exp(-t * 18.0) * 0.75
	return _make_wav(samples)


func _synth_fire_crackle() -> AudioStreamWAV:
	var duration: float = 0.22
	var n: int = int(duration * float(_sample_rate))
	var samples := PackedFloat32Array()
	samples.resize(n)
	var lp: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(_sample_rate)
		var w: float = _rng.randf_range(-1.0, 1.0)
		lp = lerpf(lp, w, 0.25)
		var snap: float = w * 0.45 if absf(w) > 0.82 else 0.0
		samples[i] = (lp * 0.55 + snap) * sin(PI * clampf(t / duration, 0.0, 1.0)) * 0.75
	return _make_wav(samples)


func _synth_crate_pickup() -> AudioStreamWAV:
	var duration: float = 0.17
	var n: int = int(duration * float(_sample_rate))
	var samples := PackedFloat32Array()
	samples.resize(n)
	var inv_rate: float = 1.0 / float(_sample_rate)
	var lp: float = 0.0
	for i in range(n):
		var t: float = float(i) * inv_rate
		lp = lerpf(lp, _rng.randf_range(-1.0, 1.0), 0.35)
		var thud: float = (sin(TAU * 118.0 * t) * 0.45 + sin(TAU * 215.0 * t) * 0.20) * exp(-t * 30.0)
		var scrape: float = lp * 0.36 * exp(-t * 24.0)
		var t2: float = t - 0.055
		var clack: float = 0.0
		if t2 >= 0.0:
			clack = (sin(TAU * 335.0 * t2) * 0.24 + sin(TAU * 560.0 * t2) * 0.12) * minf(1.0, t2 / 0.002) * exp(-t2 * 40.0)
		samples[i] = _soft_warm((thud + scrape + clack) * minf(1.0, t / 0.0025) * 0.85)
	return _make_wav(samples)


func _synth_stockpile_coal() -> AudioStreamWAV:
	var duration: float = 0.24
	var n: int = int(duration * float(_sample_rate))
	var samples := PackedFloat32Array()
	samples.resize(n)
	var lp: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(_sample_rate)
		lp = lerpf(lp, _rng.randf_range(-1.0, 1.0), 0.48)
		var burst: float = (sin(TAU * 165.0 * t) * 0.35 + lp * 0.65) * (exp(-t * 22.0) + 0.6 * exp(-maxf(0.0, t - 0.06) * 26.0))
		samples[i] = clampf(burst * minf(1.0, t / 0.003) * 0.78, -0.95, 0.95)
	return _make_wav(samples)


func _synth_stockpile_ammo() -> AudioStreamWAV:
	var duration: float = 0.24
	var n: int = int(duration * float(_sample_rate))
	var samples := PackedFloat32Array()
	samples.resize(n)
	var inv_rate: float = 1.0 / float(_sample_rate)
	var lp: float = 0.0
	for i in range(n):
		var t: float = float(i) * inv_rate
		lp = lerpf(lp, _rng.randf_range(-1.0, 1.0), 0.35)
		var box_thump: float = (sin(TAU * 110.0 * t) * 0.45 + lp * 0.32) * exp(-t * 32.0)
		var clinks: float = 0.0
		for j in range(3):
			var dt: float = t - float(j) * 0.055
			if dt >= 0.0:
				var s: float = 1.0 + float(j) * 0.09
				var gain: float = 0.44 - float(j) * 0.08
				clinks += (
					sin(TAU * 620.0 * s * dt) * 0.42
					+ sin(TAU * 1035.0 * s * dt) * 0.28
					+ sin(TAU * 1580.0 * s * dt) * 0.14
				) * minf(1.0, dt / 0.002) * exp(-dt * 34.0) * gain
		samples[i] = _soft_warm((box_thump + clinks) * minf(1.0, t / 0.002) * 0.88)
	return _make_wav(samples)


func _synth_stockpile_repair() -> AudioStreamWAV:
	var duration: float = 0.28
	var n: int = int(duration * float(_sample_rate))
	var samples := PackedFloat32Array()
	samples.resize(n)
	var inv_rate: float = 1.0 / float(_sample_rate)
	var prev_w: float = 0.0
	var bp: float = 0.0
	var lp: float = 0.0
	for i in range(n):
		var t: float = float(i) * inv_rate
		var w: float = _rng.randf_range(-1.0, 1.0)
		bp = lerpf(bp, w - prev_w * 0.72, 0.40)
		prev_w = w
		lp = lerpf(lp, w, 0.28)
		var ratchet: float = 0.0
		for j in range(3):
			var dt: float = t - float(j) * 0.055
			if dt >= 0.0:
				var tooth: float = (
					bp * 0.50 * exp(-dt * 85.0)
					+ (sin(TAU * 390.0 * dt) * 0.34 + sin(TAU * 655.0 * dt) * 0.20) * exp(-dt * 52.0)
				)
				ratchet += tooth * minf(1.0, dt / 0.0015) * 0.68
		var ts: float = t - 0.165
		var clasp: float = 0.0
		if ts >= 0.0:
			clasp = (
				sin(TAU * 105.0 * ts) * 0.52 * exp(-ts * 24.0)
				+ (sin(TAU * 285.0 * ts) * 0.26 + sin(TAU * 468.0 * ts) * 0.14 + lp * 0.28) * exp(-ts * 28.0)
			) * minf(1.0, ts / 0.002)
		samples[i] = _soft_warm((ratchet + clasp) * 0.86)
	return _make_wav(samples)


func _synth_salvage_collect() -> AudioStreamWAV:
	var duration: float = 0.32
	var n: int = int(duration * float(_sample_rate))
	var samples := PackedFloat32Array()
	samples.resize(n)
	var inv_rate: float = 1.0 / float(_sample_rate)
	var lp: float = 0.0
	for i in range(n):
		var t: float = float(i) * inv_rate
		lp = lerpf(lp, _rng.randf_range(-1.0, 1.0), 0.34)
		var bin_thud: float = (sin(TAU * 82.0 * t) * 0.56 + lp * 0.34) * minf(1.0, t / 0.003) * exp(-t * 19.0)
		var scrap: float = 0.0
		var hits: Array[float] = [0.02, 0.085, 0.155]
		for k in range(3):
			var dt: float = t - hits[k]
			if dt >= 0.0:
				var m: float = 1.0 + float(k) * 0.13
				var g: float = 0.52 - float(k) * 0.10
				scrap += (
					sin(TAU * 275.0 * m * dt) * 0.40
					+ sin(TAU * 462.0 * m * dt) * 0.26
					+ sin(TAU * 765.0 * m * dt) * 0.14
				) * minf(1.0, dt / 0.002) * exp(-dt * 26.0) * g
		var grit: float = lp * 0.22 * exp(-maxf(0.0, t - 0.12) * 14.0) if t > 0.12 else 0.0
		samples[i] = _soft_warm((bin_thud + scrap + grit) * 0.88)
	return _make_wav(samples)


func _synth_build_place() -> AudioStreamWAV:
	var duration: float = 0.26
	var n: int = int(duration * float(_sample_rate))
	var samples := PackedFloat32Array()
	samples.resize(n)
	var inv_rate: float = 1.0 / float(_sample_rate)
	var phase: float = 0.0
	var lp: float = 0.0
	for i in range(n):
		var t: float = float(i) * inv_rate
		var f: float = 46.0 + 20.0 * exp(-t * 24.0)
		phase += TAU * f * inv_rate
		lp = lerpf(lp, _rng.randf_range(-1.0, 1.0), 0.30)
		var thump: float = (sin(phase) * 0.68 + lp * 0.42) * minf(1.0, t / 0.003) * exp(-t * 17.0)
		var bolt: float = 0.0
		var t2: float = t - 0.065
		if t2 >= 0.0:
			bolt = (
				sin(TAU * 255.0 * t2) * 0.34
				+ sin(TAU * 428.0 * t2) * 0.22
				+ sin(TAU * 695.0 * t2) * 0.12
				+ lp * 0.22
			) * minf(1.0, t2 / 0.002) * exp(-t2 * 24.0)
		samples[i] = _soft_warm((thump + bolt * 0.78) * 0.88)
	return _make_wav(samples)


func _synth_build_upgrade() -> AudioStreamWAV:
	var duration: float = 0.38
	var n: int = int(duration * float(_sample_rate))
	var samples := PackedFloat32Array()
	samples.resize(n)
	var inv_rate: float = 1.0 / float(_sample_rate)
	var lp1: float = 0.0
	var lp2: float = 0.0
	for i in range(n):
		var t: float = float(i) * inv_rate
		var w: float = _rng.randf_range(-1.0, 1.0)
		lp1 = lerpf(lp1, w, 0.32)
		lp2 = lerpf(lp2, lp1, 0.26)
		var rivet: float = 0.0
		for j in range(2):
			var dt: float = t - float(j) * 0.105
			if dt >= 0.0:
				var m: float = 1.0 + float(j) * 0.08
				rivet += (
					sin(TAU * 92.0 * dt) * 0.52 * exp(-dt * 26.0)
					+ (sin(TAU * 295.0 * m * dt) * 0.34 + sin(TAU * 492.0 * m * dt) * 0.22 + sin(TAU * 810.0 * m * dt) * 0.12) * exp(-dt * 24.0)
					+ lp1 * 0.26 * exp(-dt * 42.0)
				) * minf(1.0, dt / 0.002) * 0.72
		var steam: float = 0.0
		var ts: float = t - 0.19
		if ts >= 0.0:
			steam = lp2 * 0.56 * minf(1.0, ts / 0.025) * exp(-ts * 10.5)
		samples[i] = _soft_warm((rivet + steam) * 0.90)
	return _make_wav(samples)


func _synth_build_demolish() -> AudioStreamWAV:
	var duration: float = 0.28
	var n: int = int(duration * float(_sample_rate))
	var samples := PackedFloat32Array()
	samples.resize(n)
	var lp: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(_sample_rate)
		lp = lerpf(lp, _rng.randf_range(-1.0, 1.0), 0.36)
		samples[i] = (sin(TAU * 70.0 * t) * 0.55 + lp * 0.55) * minf(1.0, t / 0.003) * exp(-t * 12.0)
	return _make_wav(samples)


func _synth_wave_horn() -> AudioStreamWAV:
	var duration: float = 0.78
	var n: int = int(duration * float(_sample_rate))
	var samples := PackedFloat32Array()
	samples.resize(n)
	var inv_rate: float = 1.0 / float(_sample_rate)
	var p1: float = 0.0
	var p2: float = 0.0
	var lp1: float = 0.0
	var lp2: float = 0.0
	for i in range(n):
		var t: float = float(i) * inv_rate
		var env: float = minf(1.0, t / 0.12) * exp(-maxf(0.0, t - 0.36) * 4.2)
		var f1: float = lerpf(78.0, 82.41, minf(1.0, t / 0.18))
		var f2: float = f1 * 1.498
		p1 += TAU * f1 * inv_rate
		p2 += TAU * f2 * inv_rate
		lp1 = lerpf(lp1, _rng.randf_range(-1.0, 1.0), 0.24)
		lp2 = lerpf(lp2, lp1, 0.20)
		var brass: float = (
			sin(p1) * 0.56
			+ sin(p1 * 2.0) * 0.16
			+ sin(p2) * 0.34
			+ sin(p2 * 2.0) * 0.08
		)
		var breath: float = lp2 * 0.28
		samples[i] = _soft_warm((brass + breath) * env * 0.78)
	return _make_wav(samples)


func _synth_anchor_slam() -> AudioStreamWAV:
	var duration: float = 0.42
	var n: int = int(duration * float(_sample_rate))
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
	var n: int = int(duration * float(_sample_rate))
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
	var n: int = int(duration * float(_sample_rate))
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
	var duration: float = 0.34
	var n: int = int(duration * float(_sample_rate))
	var samples := PackedFloat32Array()
	samples.resize(n)
	var inv_rate: float = 1.0 / float(_sample_rate)
	var prev_w: float = 0.0
	var wood_bp: float = 0.0
	var drive_lp: float = 0.0
	var phase: float = 0.0
	for i in range(n):
		var t: float = float(i) * inv_rate
		var attack: float = minf(1.0, t / 0.045)
		var release: float = minf(1.0, maxf(0.0, (duration - t) / 0.11))
		var w: float = _rng.randf_range(-1.0, 1.0)
		var hp: float = w - prev_w * 0.72
		prev_w = w
		wood_bp = lerpf(wood_bp, hp, 0.28)
		drive_lp = lerpf(drive_lp, w, 0.14)
		var f: float = 72.0 + 10.0 * sin(TAU * t / duration)
		phase += TAU * f * inv_rate
		var teeth: float = 0.65 + 0.35 * sin(TAU * 38.0 * t + 0.4 * sin(TAU * 11.0 * t))
		var flywheel: float = (sin(phase) * 0.32 + drive_lp * 0.28)
		var cut_rasp: float = (wood_bp * 0.56 + sin(TAU * 228.0 * t) * 0.12) * teeth
		samples[i] = _soft_warm((flywheel + cut_rasp) * attack * release * 0.85)
	return _make_wav(samples)


func _synth_deposit_chime() -> AudioStreamWAV:
	var duration: float = 0.22
	var n: int = int(duration * float(_sample_rate))
	var samples := PackedFloat32Array()
	samples.resize(n)
	var inv_rate: float = 1.0 / float(_sample_rate)
	var lp: float = 0.0
	for i in range(n):
		var t: float = float(i) * inv_rate
		lp = lerpf(lp, _rng.randf_range(-1.0, 1.0), 0.32)
		var crate_settle: float = (
			sin(TAU * 128.0 * t) * 0.46
			+ sin(TAU * 232.0 * t) * 0.20
			+ lp * 0.30
		) * minf(1.0, t / 0.003) * exp(-t * 28.0)
		var latch: float = 0.0
		var t2: float = t - 0.065
		if t2 >= 0.0:
			latch = (
				sin(TAU * 355.0 * t2) * 0.32
				+ sin(TAU * 588.0 * t2) * 0.20
				+ sin(TAU * 940.0 * t2) * 0.10
			) * minf(1.0, t2 / 0.002) * exp(-t2 * 26.0)
		samples[i] = _soft_warm((crate_settle + latch * 0.78) * 0.85)
	return _make_wav(samples)


func _synth_harpoon_launch() -> AudioStreamWAV:
	var duration: float = 0.36
	var n: int = int(duration * float(_sample_rate))
	var samples := PackedFloat32Array()
	samples.resize(n)
	var inv_rate: float = 1.0 / float(_sample_rate)
	var phase: float = 0.0
	var lp1: float = 0.0
	var lp2: float = 0.0
	var prev_w: float = 0.0
	var chain_bp: float = 0.0
	for i in range(n):
		var t: float = float(i) * inv_rate
		var w: float = _rng.randf_range(-1.0, 1.0)
		lp1 = lerpf(lp1, w, 0.28)
		lp2 = lerpf(lp2, lp1, 0.24)
		chain_bp = lerpf(chain_bp, w - prev_w * 0.76, 0.36)
		prev_w = w
		var recoil_f: float = 42.0 + 26.0 * exp(-t * 28.0)
		phase += TAU * recoil_f * inv_rate
		var blast: float = (sin(phase) * 0.62 + lp2 * 0.72) * minf(1.0, t / 0.004) * exp(-t * 14.0)
		var latch: float = (sin(TAU * 265.0 * t) * 0.32 + sin(TAU * 442.0 * t) * 0.18) * minf(1.0, t / 0.002) * exp(-t * 30.0)
		var chain: float = 0.0
		var tc: float = t - 0.05
		if tc >= 0.0:
			var clink_pulse: float = pow(0.5 + 0.5 * sin(TAU * 22.0 * tc), 2.0)
			var clink_modes: float = sin(TAU * 520.0 * tc) * 0.14 + sin(TAU * 870.0 * tc) * 0.08
			chain = (chain_bp * 0.48 + clink_modes) * clink_pulse * minf(1.0, tc / 0.01) * exp(-tc * 7.5)
		samples[i] = _soft_warm((blast + latch + chain) * 0.90)
	return _make_wav(samples)


func _synth_harpoon_lock() -> AudioStreamWAV:
	var duration: float = 0.36
	var n: int = int(duration * float(_sample_rate))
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
	var n: int = int(duration * float(_sample_rate))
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
	var duration: float = 0.17
	var n: int = int(duration * float(_sample_rate))
	var samples := PackedFloat32Array()
	samples.resize(n)
	var inv_rate: float = 1.0 / float(_sample_rate)
	var prev_noise: float = 0.0
	var lp: float = 0.0
	for i in range(n):
		var t: float = float(i) * inv_rate
		var prog: float = clampf(t / duration, 0.0, 1.0)
		var env: float = sin(PI * prog) * exp(-t * 8.5)
		var noise: float = _rng.randf_range(-1.0, 1.0)
		var hp: float = noise - prev_noise * 0.72
		prev_noise = noise
		var alpha: float = lerpf(0.18, 0.48, sin(PI * prog))
		lp = lerpf(lp, hp, alpha)
		var glint: float = (sin(TAU * 1120.0 * t) * 0.14 + sin(TAU * 1790.0 * t) * 0.08) * exp(-t * 48.0)
		samples[i] = _soft_warm((lp * 0.78 + glint) * env * 1.15)
	return _make_wav(samples)


func _synth_rifle_shot() -> AudioStreamWAV:
	var duration: float = 0.18
	var n: int = int(duration * float(_sample_rate))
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
	var n: int = int(duration * float(_sample_rate))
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
	var duration: float = 0.30
	var n: int = int(duration * float(_sample_rate))
	var samples := PackedFloat32Array()
	samples.resize(n)
	var inv_rate: float = 1.0 / float(_sample_rate)
	var lp1: float = 0.0
	var lp2: float = 0.0
	for i in range(n):
		var t: float = float(i) * inv_rate
		var bloom: float = sin(PI * clampf(t / duration, 0.0, 1.0)) * exp(-t * 2.2)
		lp1 = lerpf(lp1, _rng.randf_range(-1.0, 1.0), 0.28)
		lp2 = lerpf(lp2, lp1, 0.24)
		var chest: float = (sin(TAU * 54.0 * t) * 0.52 + sin(TAU * 81.0 * t) * 0.18) * bloom
		var whoosh: float = lp2 * 0.72 * bloom
		var grate: float = (sin(TAU * 198.0 * t) * 0.18 + sin(TAU * 320.0 * t) * 0.10) * minf(1.0, t / 0.004) * exp(-t * 28.0)
		samples[i] = _soft_warm((chest + whoosh + grate) * 0.92)
	return _make_wav(samples)


func _synth_victory_fanfare() -> AudioStreamWAV:
	var duration: float = 1.05
	var n: int = int(duration * float(_sample_rate))
	var samples := PackedFloat32Array()
	samples.resize(n)
	var inv_rate: float = 1.0 / float(_sample_rate)
	var d_phase: float = 0.0
	var lp1: float = 0.0
	var lp2: float = 0.0
	for i in range(n):
		var t: float = float(i) * inv_rate
		var drum_f: float = 38.0 + 20.0 * exp(-t * 16.0)
		d_phase += TAU * drum_f * inv_rate
		lp1 = lerpf(lp1, _rng.randf_range(-1.0, 1.0), 0.22)
		lp2 = lerpf(lp2, lp1, 0.20)
		var drum: float = (sin(d_phase) * 0.72 + lp2 * 0.40) * minf(1.0, t / 0.006) * exp(-t * 6.5)

		var swell_env: float = minf(1.0, maxf(0.0, t - 0.04) / 0.22) * exp(-maxf(0.0, t - 0.45) * 2.8)
		var horn: float = (
			sin(TAU * 73.42 * t) * 0.36
			+ sin(TAU * 110.0 * t) * 0.34
			+ sin(TAU * 146.83 * t) * 0.22
			+ sin(TAU * 147.90 * t) * 0.14
			+ sin(TAU * 220.0 * t) * 0.07
			+ lp2 * 0.16
		) * swell_env

		var anvil: float = 0.0
		var ta: float = t - 0.26
		if ta >= 0.0:
			anvil = (
				sin(TAU * 392.0 * ta) * 0.24 * exp(-ta * 7.5)
				+ sin(TAU * 645.0 * ta) * 0.14 * exp(-ta * 10.5)
				+ sin(TAU * 980.0 * ta) * 0.08 * exp(-ta * 14.0)
			) * minf(1.0, ta / 0.003)

		samples[i] = _soft_warm((drum + horn + anvil) * 0.78)
	return _make_wav(samples)


func _synth_defeat_chord() -> AudioStreamWAV:
	var duration: float = 1.15
	var n: int = int(duration * float(_sample_rate))
	var samples := PackedFloat32Array()
	samples.resize(n)
	var inv_rate: float = 1.0 / float(_sample_rate)
	var c_phase: float = 0.0
	var t_phase: float = 0.0
	var lp1: float = 0.0
	var lp2: float = 0.0
	for i in range(n):
		var t: float = float(i) * inv_rate
		var collapse_f: float = 32.0 + 16.0 * exp(-t * 14.0)
		c_phase += TAU * collapse_f * inv_rate
		var collapse: float = sin(c_phase) * 0.65 * minf(1.0, t / 0.008) * exp(-t * 4.8)

		var turb_f: float = lerpf(84.0, 36.0, clampf(t / duration, 0.0, 1.0))
		t_phase += TAU * turb_f * inv_rate
		var turb_env: float = minf(1.0, t / 0.04) * exp(-t * 2.2)
		var turbine: float = (sin(t_phase) * 0.44 + sin(t_phase * 1.5) * 0.20 + sin(t_phase * 2.0) * 0.10) * turb_env

		lp1 = lerpf(lp1, _rng.randf_range(-1.0, 1.0), 0.20)
		lp2 = lerpf(lp2, lp1, 0.22)
		var steam: float = lp2 * 0.42 * minf(1.0, t / 0.06) * exp(-t * 2.5)
		samples[i] = _soft_warm((collapse + turbine + steam) * 0.76)
	return _make_wav(samples)


func _synth_ui_click() -> AudioStreamWAV:
	var duration: float = 0.048
	var n: int = int(duration * float(_sample_rate))
	var samples := PackedFloat32Array()
	samples.resize(n)
	var inv_rate: float = 1.0 / float(_sample_rate)
	var prev_w: float = 0.0
	var bp: float = 0.0
	for i in range(n):
		var t: float = float(i) * inv_rate
		var w: float = _rng.randf_range(-1.0, 1.0)
		bp = lerpf(bp, w - prev_w * 0.78, 0.45)
		prev_w = w
		var snap: float = bp * 0.56 * exp(-t * 140.0)
		var detent: float = sin(TAU * 175.0 * t) * 0.44 * exp(-t * 85.0)
		var housing: float = (sin(TAU * 640.0 * t) * 0.18 + sin(TAU * 1055.0 * t) * 0.10) * exp(-t * 95.0)
		samples[i] = _soft_warm((snap + detent + housing) * minf(1.0, t / 0.001) * 0.90)
	return _make_wav(samples)


func _synth_store_metal() -> AudioStreamWAV:
	var duration: float = 0.36
	var n: int = int(duration * float(_sample_rate))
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
	var duration: float = 0.25
	var n: int = int(duration * float(_sample_rate))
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
	var duration: float = 0.28
	var n: int = int(duration * float(_sample_rate))
	var samples := PackedFloat32Array()
	samples.resize(n)
	var prev: float = 0.0
	var bp: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(_sample_rate)
		var white: float = _rng.randf_range(-1.0, 1.0)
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
	var rate: int = 11025
	var n: int = maxi(64, int(float(rate) * duration))
	var raw := PackedFloat32Array()
	raw.resize(n)
	var inv_rate: float = 1.0 / float(rate)
	var f_d2: float = round(73.42 * duration) / duration
	var f_a2: float = round(110.0 * duration) / duration
	var f_d3: float = round(146.83 * duration) / duration
	var f_d2b: float = round(73.80 * duration) / duration
	var wind_lp1: float = 0.0
	var wind_lp2: float = 0.0
	var half_dur: float = duration * 0.5
	for i in range(n):
		var t: float = float(i) * inv_rate
		var swell: float = 0.68 + 0.32 * sin(TAU * (t / duration) - PI * 0.25)
		var cello: float = (
			sin(TAU * f_d2 * t) * 0.30
			+ sin(TAU * f_d2b * t) * 0.22
			+ sin(TAU * f_a2 * t) * 0.20
			+ sin(TAU * f_d3 * t) * 0.09
		) * swell
		wind_lp1 = lerpf(wind_lp1, _rng.randf_range(-1.0, 1.0), 0.06)
		wind_lp2 = lerpf(wind_lp2, wind_lp1, 0.08)
		var steel_wind: float = wind_lp2 * (0.20 + 0.12 * sin(TAU * 2.0 * t / duration))
		var pulse_t: float = t if t < half_dur else (t - half_dur)
		var pulse_drum: float = (
			sin(TAU * 48.0 * pulse_t) * 0.24
			+ sin(TAU * 72.0 * pulse_t) * 0.10
		) * minf(1.0, pulse_t / 0.014) * exp(-pulse_t * 7.5)
		raw[i] = _soft_warm((cello + steel_wind + pulse_drum) * 0.85)

	var fade: int = mini(1400, int(floor(float(n) / 8.0)))
	var out := PackedFloat32Array(raw)
	for i in range(fade):
		var w: float = float(i) / float(maxi(1, fade))
		out[i] = lerpf(raw[n - fade + i], raw[i], w)
	return _make_wav(out, true, rate)


func _synth_tense_music_loop(duration: float) -> AudioStreamWAV:
	var rate: int = 11025
	var n: int = maxi(64, int(float(rate) * duration))
	var raw := PackedFloat32Array()
	raw.resize(n)
	var beat_len: float = duration / 8.0
	var inv_rate: float = 1.0 / float(rate)
	var f_d2: float = round(73.42 * duration) / duration
	var f_f2: float = round(87.31 * duration) / duration
	var f_a2: float = round(110.0 * duration) / duration
	var lp1: float = 0.0
	var lp2: float = 0.0
	var prev_w: float = 0.0
	var bp: float = 0.0
	for i in range(n):
		var t: float = float(i) * inv_rate
		var b_idx: int = mini(7, int(t / beat_len))
		var bt: float = t - float(b_idx) * beat_len
		var w: float = _rng.randf_range(-1.0, 1.0)
		lp1 = lerpf(lp1, w, 0.16)
		lp2 = lerpf(lp2, lp1, 0.18)
		bp = lerpf(bp, w - prev_w * 0.72, 0.30)
		prev_w = w

		var pedal_swell: float = 0.75 + 0.25 * sin(TAU * t / duration)
		var pedal: float = (
			sin(TAU * f_d2 * t) * 0.28
			+ sin(TAU * f_f2 * t) * 0.12 * (0.5 + 0.5 * sin(TAU * t / duration))
			+ sin(TAU * f_a2 * t) * 0.16
		) * pedal_swell

		var piston_drum: float = 0.0
		if b_idx == 0 or b_idx == 3 or b_idx == 4 or b_idx == 6:
			var accent: float = 1.0 if (b_idx == 0 or b_idx == 4) else 0.72
			piston_drum = (
				sin(TAU * 46.0 * bt) * 0.42
				+ sin(TAU * 69.0 * bt) * 0.16
				+ lp2 * 0.28
			) * minf(1.0, bt / 0.008) * exp(-bt * 9.5) * accent

		var chain_clink: float = 0.0
		if b_idx == 2 or b_idx == 5:
			chain_clink = (
				sin(TAU * 290.0 * bt) * 0.11
				+ sin(TAU * 475.0 * bt) * 0.07
				+ bp * 0.14
			) * minf(1.0, bt / 0.004) * exp(-bt * 24.0)

		raw[i] = _soft_warm((pedal + piston_drum + chain_clink) * 0.86)

	var fade: int = mini(1200, int(floor(float(n) / 8.0)))
	var out := PackedFloat32Array(raw)
	for i in range(fade):
		var w: float = float(i) / float(maxi(1, fade))
		out[i] = lerpf(raw[n - fade + i], raw[i], w)
	return _make_wav(out, true, rate)


func _synth_siege_music_loop(duration: float) -> AudioStreamWAV:
	var rate: int = 11025
	var n: int = maxi(64, int(float(rate) * duration))
	var raw := PackedFloat32Array()
	raw.resize(n)
	var beat_len: float = duration / 8.0
	var inv_rate: float = 1.0 / float(rate)
	var f_d2: float = round(73.42 * duration) / duration
	var f_a2: float = round(110.0 * duration) / duration
	var f_d3: float = round(146.83 * duration) / duration
	var lp1: float = 0.0
	var lp2: float = 0.0
	for i in range(n):
		var t: float = float(i) * inv_rate
		var beat_idx: int = mini(7, int(t / beat_len))
		var bt: float = t - float(beat_idx) * beat_len
		var w: float = _rng.randf_range(-1.0, 1.0)
		lp1 = lerpf(lp1, w, 0.22)
		lp2 = lerpf(lp2, lp1, 0.20)

		var war_drum: float = 0.0
		if beat_idx == 0 or beat_idx == 2 or beat_idx == 3 or beat_idx == 4 or beat_idx == 6:
			var heavy: float = 1.0 if (beat_idx == 0 or beat_idx == 4) else 0.78
			war_drum = (
				sin(TAU * 44.0 * bt) * 0.56
				+ sin(TAU * 72.0 * bt) * 0.24
				+ lp2 * 0.34
			) * minf(1.0, bt / 0.006) * exp(-bt * 8.5) * heavy

		var anvil: float = 0.0
		if beat_idx == 1 or beat_idx == 5 or beat_idx == 7:
			anvil = (
				sin(TAU * 285.0 * bt) * 0.20
				+ sin(TAU * 468.0 * bt) * 0.14
				+ sin(TAU * 740.0 * bt) * 0.08
				+ lp2 * 0.22
			) * minf(1.0, bt / 0.004) * exp(-bt * 19.0)

		var horn_swell: float = 0.72 + 0.28 * sin(TAU * 2.0 * t / duration)
		var horn_bed: float = (
			sin(TAU * f_d2 * t) * 0.26
			+ sin(TAU * f_a2 * t) * 0.22
			+ sin(TAU * f_d3 * t) * 0.10
			+ lp2 * 0.08
		) * horn_swell

		raw[i] = _soft_warm((war_drum + anvil + horn_bed) * 0.86)

	var fade: int = mini(1000, int(floor(float(n) / 8.0)))
	var out := PackedFloat32Array(raw)
	for i in range(fade):
		var w: float = float(i) / float(maxi(1, fade))
		out[i] = lerpf(raw[n - fade + i], raw[i], w)
	return _make_wav(out, true, rate)


func _synth_hull_groan() -> AudioStreamWAV:
	var duration: float = 0.68
	var n: int = int(duration * float(_sample_rate))
	var samples := PackedFloat32Array()
	samples.resize(n)
	var inv_rate: float = 1.0 / float(_sample_rate)
	var p1: float = 0.0
	var p2: float = 0.0
	var lp1: float = 0.0
	var lp2: float = 0.0
	for i in range(n):
		var t: float = float(i) * inv_rate
		var prog: float = clampf(t / duration, 0.0, 1.0)
		var env: float = sin(PI * prog) * exp(-t * 1.1)
		var f: float = lerpf(68.0, 50.0, prog)
		p1 += TAU * f * inv_rate
		p2 += TAU * (f * 2.32) * inv_rate
		lp1 = lerpf(lp1, _rng.randf_range(-1.0, 1.0), 0.16)
		lp2 = lerpf(lp2, lp1, 0.18)
		var stick_slip: float = 0.55 + 0.45 * sin(TAU * 13.0 * t + 0.6 * sin(TAU * 3.0 * t))
		var flex: float = sin(p1) * 0.52 + sin(p2) * 0.18 + sin(TAU * 158.0 * t) * 0.08
		var friction: float = lp2 * 0.34 * stick_slip
		samples[i] = _soft_warm((flex + friction) * env * 0.85)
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
