extends Node

const CONFIG_PATH: String = "res://data/save_config.json"
const QUALITY_CONFIG_PATH: String = "res://data/quality.json"
const SETTINGS_PATH: String = "user://settings.json"
const CRASH_LOG_PATH: String = "user://last_crash.log"
const CARRYOVER_SLOT_ID: String = "campaign_carryover"

signal quality_changed(tier: String, profile: Dictionary)

var save_dir: String = "user://saves/"
var save_version: int = 1
var manual_slot_count: int = 3
var manual_slot_prefix: String = "slot_"
var quick_save_id: String = "quick_save"
var autosave_id: String = "autosave"
var default_biome: String = "Timber Forest"

var quality_tier: String = "medium"
var show_debug_fps: bool = true
var _quality_cfg: Dictionary = {}
var _crash_logger: Logger = null


class CrashFileLogger extends Logger:
	var _writing: bool = false

	func _log_error(
		function: String,
		file: String,
		line: int,
		code: String,
		rationale: String,
		_editor_notify: bool,
		error_type: int,
		script_backtraces: Array[ScriptBacktrace]
	) -> void:
		if _writing:
			return
		_writing = true
		var f := FileAccess.open(CRASH_LOG_PATH, FileAccess.WRITE)
		if f != null:
			var ts: String = Time.get_datetime_string_from_system(false, true)
			f.store_line("[%s] TYPE=%d %s:%d in %s()" % [ts, error_type, file, line, function])
			if not code.is_empty():
				f.store_line("CODE: %s" % code)
			if not rationale.is_empty():
				f.store_line("DETAIL: %s" % rationale)
			for bt in script_backtraces:
				if bt != null:
					f.store_line(bt.format())
			f.flush()
			f.close()
		_writing = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_install_crash_logger()
	_load_config()
	DirAccess.make_dir_recursive_absolute(save_dir)
	_load_quality_and_settings()


func _exit_tree() -> void:
	if _crash_logger != null:
		OS.remove_logger(_crash_logger)
		_crash_logger = null


func _notification(what: int) -> void:
	if what == NOTIFICATION_CRASH:
		log_error("SaveManager", "Engine NOTIFICATION_CRASH received")


func _install_crash_logger() -> void:
	if _crash_logger != null:
		return
	_crash_logger = CrashFileLogger.new()
	OS.add_logger(_crash_logger)


func log_error(context: String, detail: String) -> void:
	var f := FileAccess.open(CRASH_LOG_PATH, FileAccess.WRITE)
	if f == null:
		return
	var ts: String = Time.get_datetime_string_from_system(false, true)
	f.store_line("[%s] [%s] %s" % [ts, context, detail])
	f.flush()
	f.close()


func _load_config() -> void:
	if not FileAccess.file_exists(CONFIG_PATH):
		return
	var file := FileAccess.open(CONFIG_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not (parsed is Dictionary):
		return
	var cfg: Dictionary = parsed as Dictionary
	save_dir = str(cfg.get("save_dir", save_dir))
	if not save_dir.ends_with("/"):
		save_dir += "/"
	save_version = maxi(1, int(cfg.get("save_version", save_version)))
	manual_slot_count = maxi(1, int(cfg.get("manual_slot_count", manual_slot_count)))
	manual_slot_prefix = str(cfg.get("manual_slot_prefix", manual_slot_prefix))
	quick_save_id = str(cfg.get("quick_save_id", quick_save_id))
	autosave_id = str(cfg.get("autosave_id", autosave_id))
	default_biome = str(cfg.get("default_biome", default_biome))


func get_manual_slot_ids() -> Array[String]:
	var ids: Array[String] = []
	for i in range(1, manual_slot_count + 1):
		ids.append("%s%d" % [manual_slot_prefix, i])
	return ids


func get_slot_display_name(slot_id: String) -> String:
	if slot_id == quick_save_id:
		return "Quick Save"
	if slot_id == autosave_id:
		return "Autosave"
	if slot_id.begins_with(manual_slot_prefix):
		return "Slot %s" % slot_id.substr(manual_slot_prefix.length())
	return slot_id


func get_slot_path(slot_id: String) -> String:
	return save_dir + slot_id + ".json"


func get_default_state() -> Dictionary:
	return {
		"save_version": save_version,
		"slot_id": "",
		"saved_at": "",
		"biome": default_biome,
		"sector_index": 0,
		"ui": {
			"radar_open": false,
			"sim_speed": 1,
		},
		"camera": {
			"position": [0.0, -52.0],
			"zoom": 0.8,
		},
		"titan": {
			"position": [0.0, 0.0],
			"coal": 100.0,
			"max_coal": 100.0,
			"lumber": 0,
			"planks": 0,
			"ore": 0,
			"steel": 0,
			"relics": 0,
			"furnace_tier": 1,
			"unlocked_floors": 1,
			"active_floor": 0,
			"worker_count": 3,
			"civilian_count": 2,
			"storage_caps": {
				"lumber": 120,
				"planks": 60,
				"ore": 80,
				"steel": 40,
				"food": 100.0,
			},
			"sector_coal_burn_multiplier": 1.0,
			"food": 40.0,
			"max_food": 100.0,
			"eggs": 2,
			"forage": 4,
			"morale": 75.0,
			"max_morale": 100.0,
			"furnace_hp": 600,
			"furnace_max_hp": 600,
			"is_marching": false,
			"target_position": [0.0, 0.0],
			"anchor_state": 0,
			"anchor_progress": 0.0,
			"ramp_progress": 0.0,
			"area_cleared_notified": false,
			"is_grappled": false,
			"rotation": 0.0,
			"buildings": [],
			"workers": [],
			"worker_roster": [],
		},
		"market": {
			"rates": {},
			"refresh_timer": 35.0,
		},
		"director": {
			"expedition_day": 1,
			"day_elapsed_sec": 0.0,
			"active_doctrine_id": "",
			"active_doctrine_name": "",
			"scout_warning_active": false,
			"scout_warning_timer": 0.0,
			"scout_direction_label": "East",
			"scout_spawn_dir": [1.0, -0.22],
			"pending_doctrine_id": "",
		},
		"campaign": {
			"chapter_index": 0,
			"chapter_code": "CH I",
			"chapter_name": "Chapter I: The Frontier",
			"next_chapter_unlocked": false,
			"conquered_fortresses": [],
			"claimed_fortress_loot": [],
			"unlocked_blueprints": [],
			"active_fortress_state": {},
		},
		"missions": {
			"active_mission_id": "mission_1",
			"active_mission_code": "M1",
			"completed_missions": [],
			"reward_claimed_missions": [],
			"guide_step_index": 0,
			"lyra_expanded": true,
			"highlight_active": false,
			"mission_enemies_defeated": 0,
		},
		"diplomacy": {
			"reputations": {},
			"raided_outposts": [],
			"escort_claimed_outposts": [],
		},
		"story": {
			"triggered_events": [],
			"resolved_events": [],
			"pending_event_ids": [],
			"chosen_flags": [],
			"unlocked_ending": "",
			"expedition_loop": 1,
			"radio_log": [],
		},
		"forest": {
			"sector_index": 0,
			"clusters": [],
			"veins": [],
		},
		"combat": {
			"rival_spawned": false,
			"auto_spawn_timer": 12.0,
			"battle_active": false,
			"enemy_reinforce_timer": 10.0,
			"target_mode": 0,
			"enemy_titan": {},
			"harpoon_bridge": {
				"state": 0,
				"harpoon_progress": 0.0,
				"bridge_progress": 0.0,
				"phase_elapsed": 0.0,
				"reel_start_pos": [0.0, 0.0],
				"reel_target_pos": [0.0, 0.0],
			},
			"player_units": [],
			"enemy_units": [],
			"checkpoint": {
				"coal": 100.0,
				"lumber": 0,
				"planks": 0,
				"ore": 0,
				"titan_pos": [0.0, 0.0],
			},
		},
	}


func save_slot(slot_id: String, state_data: Dictionary) -> bool:
	if slot_id.is_empty():
		return false

	var dir_err: Error = DirAccess.make_dir_recursive_absolute(save_dir)
	if dir_err != OK:
		push_warning("SaveManager: failed to ensure directory %s (err %d)" % [save_dir, dir_err])
		return false

	var merged: Dictionary = _merge_defaults(get_default_state(), state_data)
	merged["save_version"] = save_version
	merged["slot_id"] = slot_id
	merged["saved_at"] = Time.get_datetime_string_from_system(false, true)
	if str(merged.get("biome", "")).is_empty():
		merged["biome"] = default_biome

	var json_text: String = JSON.stringify(merged, "\t")
	var final_path: String = get_slot_path(slot_id)
	var tmp_path: String = final_path + ".tmp"
	var bak_path: String = final_path + ".bak"

	# 1. Write & flush to temporary file first
	var tmp_file := FileAccess.open(tmp_path, FileAccess.WRITE)
	if tmp_file == null:
		push_warning("SaveManager: cannot open temp save file %s" % tmp_path)
		return false
	tmp_file.store_string(json_text)
	tmp_file.flush()
	tmp_file.close()

	# 2. Verify written temp file parses cleanly before swapping
	if not _verify_json_file(tmp_path):
		push_warning("SaveManager: temp save verification failed for %s" % tmp_path)
		DirAccess.remove_absolute(tmp_path)
		return false

	# 3. Rotate existing save to .bak and atomically rename .tmp -> .json
	var had_previous: bool = FileAccess.file_exists(final_path)
	if had_previous:
		if FileAccess.file_exists(bak_path):
			DirAccess.remove_absolute(bak_path)
		var bak_err: Error = DirAccess.rename_absolute(final_path, bak_path)
		if bak_err != OK:
			push_warning("SaveManager: backup rotate failed for %s (err %d)" % [final_path, bak_err])
			DirAccess.remove_absolute(tmp_path)
			return false

	var swap_err: Error = DirAccess.rename_absolute(tmp_path, final_path)
	if swap_err != OK:
		push_warning("SaveManager: atomic rename failed for %s (err %d)" % [final_path, swap_err])
		# Restore backup if atomic swap failed
		if had_previous and FileAccess.file_exists(bak_path):
			DirAccess.rename_absolute(bak_path, final_path)
		DirAccess.remove_absolute(tmp_path)
		return false

	return true


func load_slot(slot_id: String) -> Dictionary:
	var final_path: String = get_slot_path(slot_id)
	var bak_path: String = final_path + ".bak"

	var parsed: Dictionary = _read_json_dict(final_path)
	if parsed.is_empty() and FileAccess.file_exists(bak_path):
		push_warning("SaveManager: primary save unreadable for %s, falling back to .bak" % slot_id)
		parsed = _read_json_dict(bak_path)

	if parsed.is_empty():
		return {}

	return _merge_defaults(get_default_state(), parsed)


func slot_exists(slot_id: String) -> bool:
	var final_path: String = get_slot_path(slot_id)
	return FileAccess.file_exists(final_path) or FileAccess.file_exists(final_path + ".bak")


func get_slot_summary(slot_id: String) -> Dictionary:
	if not slot_exists(slot_id):
		return {
			"exists": false,
			"slot_id": slot_id,
			"display_name": get_slot_display_name(slot_id),
		}

	var data: Dictionary = load_slot(slot_id)
	if data.is_empty():
		return {
			"exists": false,
			"slot_id": slot_id,
			"display_name": get_slot_display_name(slot_id),
		}

	var titan_raw: Variant = data.get("titan", {})
	var titan: Dictionary = titan_raw as Dictionary if titan_raw is Dictionary else {}
	var story_raw: Variant = data.get("story", {})
	var story: Dictionary = story_raw as Dictionary if story_raw is Dictionary else {}
	var director_raw: Variant = data.get("director", {})
	var director: Dictionary = director_raw as Dictionary if director_raw is Dictionary else {}
	var campaign_raw: Variant = data.get("campaign", {})
	var campaign: Dictionary = campaign_raw as Dictionary if campaign_raw is Dictionary else {}
	var missions_raw: Variant = data.get("missions", {})
	var missions: Dictionary = missions_raw as Dictionary if missions_raw is Dictionary else {}
	return {
		"exists": true,
		"slot_id": slot_id,
		"display_name": get_slot_display_name(slot_id),
		"save_version": int(data.get("save_version", 1)),
		"saved_at": str(data.get("saved_at", "Unknown")),
		"biome": str(data.get("biome", default_biome)),
		"sector_index": int(data.get("sector_index", 0)),
		"expedition_day": maxi(1, int(director.get("expedition_day", 1))),
		"chapter_index": maxi(0, int(campaign.get("chapter_index", 0))),
		"chapter_code": str(campaign.get("chapter_code", "CH I")),
		"mission_code": str(missions.get("active_mission_code", "M1")),
		"coal": ceili(float(titan.get("coal", 0.0))),
		"lumber": int(titan.get("lumber", 0)),
		"planks": int(titan.get("planks", 0)),
		"ore": int(titan.get("ore", 0)),
		"steel": int(titan.get("steel", 0)),
		"relics": int(titan.get("relics", 0)),
		"furnace_tier": clampi(int(titan.get("furnace_tier", 1)), 1, 3),
		"unlocked_floors": clampi(int(titan.get("unlocked_floors", 1)), 1, 3),
		"worker_count": maxi(1, int(titan.get("worker_count", 3))),
		"food": ceili(float(titan.get("food", 40.0))),
		"morale": int(round(float(titan.get("morale", 75.0)))),
		"unlocked_ending": str(story.get("unlocked_ending", "")),
		"expedition_loop": maxi(1, int(story.get("expedition_loop", 1))),
	}


const MODE_RECORDS_PATH: String = "user://mode_records.json"
const SETTINGS_JSON_PATH: String = "user://settings.json"


func get_audio_settings() -> Dictionary:
	var s: Dictionary = _read_json_dict(SETTINGS_JSON_PATH)
	return {
		"master_volume": clampf(float(s.get("master_volume", 0.85)), 0.0, 1.0),
		"sfx_volume": clampf(float(s.get("sfx_volume", 0.85)), 0.0, 1.0),
		"music_ambient_volume": clampf(float(s.get("music_ambient_volume", 0.75)), 0.0, 1.0),
	}


func set_audio_settings(master_v: float, sfx_v: float, music_v: float) -> void:
	var s: Dictionary = _read_json_dict(SETTINGS_JSON_PATH)
	s["master_volume"] = clampf(master_v, 0.0, 1.0)
	s["sfx_volume"] = clampf(sfx_v, 0.0, 1.0)
	s["music_ambient_volume"] = clampf(music_v, 0.0, 1.0)
	_write_json_dict(SETTINGS_JSON_PATH, s)


func get_mode_records() -> Dictionary:
	var raw: Dictionary = _read_json_dict(MODE_RECORDS_PATH)
	return {
		"normal_wins": maxi(0, int(raw.get("normal_wins", 0))),
		"normal_games": maxi(0, int(raw.get("normal_games", 0))),
		"survival_best_wave": maxi(0, int(raw.get("survival_best_wave", 0))),
		"survival_high_score": maxi(0, int(raw.get("survival_high_score", 0))),
		"survival_runs": maxi(0, int(raw.get("survival_runs", 0))),
	}


func record_survival_run(wave_reached: int, score: int) -> Dictionary:
	var rec: Dictionary = get_mode_records()
	var w_val: int = maxi(0, wave_reached)
	var s_val: int = maxi(0, score)
	var is_new_record: bool = s_val > int(rec["survival_high_score"]) or w_val > int(rec["survival_best_wave"])
	rec["survival_best_wave"] = maxi(int(rec["survival_best_wave"]), w_val)
	rec["survival_high_score"] = maxi(int(rec["survival_high_score"]), s_val)
	rec["survival_runs"] = int(rec["survival_runs"]) + 1
	_write_json_dict(MODE_RECORDS_PATH, rec)
	rec["is_new_record"] = is_new_record
	return rec


func record_normal_result(won: bool) -> Dictionary:
	var rec: Dictionary = get_mode_records()
	rec["normal_games"] = int(rec["normal_games"]) + 1
	if won:
		rec["normal_wins"] = int(rec["normal_wins"]) + 1
	_write_json_dict(MODE_RECORDS_PATH, rec)
	return rec


func _write_json_dict(path: String, data: Dictionary) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(data, "\t"))
		f.flush()
		f.close()


func _verify_json_file(path: String) -> bool:
	return not _read_json_dict(path).is_empty()


func _read_json_dict(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		return parsed as Dictionary
	return {}


func _merge_defaults(defaults: Dictionary, loaded: Dictionary) -> Dictionary:
	var result: Dictionary = defaults.duplicate(true)
	for key in loaded.keys():
		var loaded_val: Variant = loaded[key]
		if result.has(key):
			var def_val: Variant = result[key]
			if def_val is Dictionary and loaded_val is Dictionary:
				result[key] = _merge_defaults(def_val as Dictionary, loaded_val as Dictionary)
			elif def_val is Array and loaded_val is Array:
				result[key] = (loaded_val as Array).duplicate(true)
			elif typeof(def_val) == typeof(loaded_val) or (def_val is float and loaded_val is int) or (def_val is int and loaded_val is float):
				result[key] = loaded_val
		else:
			result[key] = loaded_val
	return result


func _load_quality_and_settings() -> void:
	_quality_cfg = _read_json_dict(QUALITY_CONFIG_PATH)
	show_debug_fps = bool(_quality_cfg.get("default_show_debug_fps", true))
	var detected: String = _detect_device_quality_tier()
	var saved: Dictionary = _read_json_dict(SETTINGS_PATH)
	if not saved.is_empty():
		var saved_tier: String = str(saved.get("quality_tier", detected)).to_lower()
		quality_tier = saved_tier if saved_tier in ["low", "medium", "high"] else detected
		show_debug_fps = bool(saved.get("show_debug_fps", show_debug_fps))
	else:
		quality_tier = detected
		_save_settings_file()
	_apply_quality_engine_caps()


func _detect_device_quality_tier() -> String:
	var auto_raw: Variant = _quality_cfg.get("auto_detect", {})
	var auto_cfg: Dictionary = auto_raw if auto_raw is Dictionary else {}
	var high_cores: int = maxi(4, int(auto_cfg.get("high_min_cpu_cores", 8)))
	var med_cores: int = maxi(2, int(auto_cfg.get("medium_min_cpu_cores", 6)))

	var gpu: String = RenderingServer.get_video_adapter_name().to_lower()
	var cores: int = OS.get_processor_count()

	var low_kw_raw: Variant = auto_cfg.get("low_gpu_keywords", [])
	if low_kw_raw is Array:
		for kw in low_kw_raw as Array:
			var s: String = str(kw).to_lower()
			if not s.is_empty() and gpu.find(s) >= 0:
				return "low"

	var high_kw_raw: Variant = auto_cfg.get("high_gpu_keywords", [])
	if high_kw_raw is Array:
		for kw in high_kw_raw as Array:
			var s: String = str(kw).to_lower()
			if not s.is_empty() and gpu.find(s) >= 0 and cores >= med_cores:
				return "high"

	if cores >= high_cores:
		return "high"
	if cores >= med_cores:
		return "medium"
	return "low"


func get_quality_profile(tier_override: String = "") -> Dictionary:
	var t: String = (tier_override if not tier_override.is_empty() else quality_tier).to_lower()
	var tiers_raw: Variant = _quality_cfg.get("tiers", {})
	var tiers: Dictionary = tiers_raw if tiers_raw is Dictionary else {}
	var prof_raw: Variant = tiers.get(t, tiers.get("medium", {}))
	if prof_raw is Dictionary and not (prof_raw as Dictionary).is_empty():
		return (prof_raw as Dictionary).duplicate(true)
	return {
		"label": t.capitalize(),
		"target_fps": 30 if t == "low" else 60,
		"max_particles": 24 if t == "low" else (110 if t == "high" else 56),
		"max_debris": 12 if t == "low" else (56 if t == "high" else 28),
		"max_dust": 10 if t == "low" else (48 if t == "high" else 24),
		"max_damage_ticks": 16 if t == "low" else (52 if t == "high" else 32),
		"destruction_piece_mult": 0.45 if t == "low" else (1.0 if t == "high" else 0.75),
		"shadows_enabled": t != "low",
		"weather_density": 0.35 if t == "low" else (1.0 if t == "high" else 0.70),
		"camera_shake_mult": 0.75 if t == "low" else (1.15 if t == "high" else 1.0),
	}


func set_quality_tier(new_tier: String) -> Dictionary:
	var norm: String = new_tier.to_lower()
	if not (norm in ["low", "medium", "high"]):
		norm = "medium"
	quality_tier = norm
	_apply_quality_engine_caps()
	_save_settings_file()
	var prof: Dictionary = get_quality_profile()
	quality_changed.emit(quality_tier, prof)
	return prof


func set_show_debug_fps(enabled: bool) -> void:
	show_debug_fps = enabled
	_save_settings_file()


func _apply_quality_engine_caps() -> void:
	var prof: Dictionary = get_quality_profile()
	var target_fps: int = clampi(int(prof.get("target_fps", 60)), 30, 120)
	Engine.max_fps = target_fps


func _save_settings_file() -> void:
	var payload: Dictionary = {
		"quality_tier": quality_tier,
		"show_debug_fps": show_debug_fps,
	}
	var f := FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(payload, "\t"))
		f.flush()
		f.close()


func save_campaign_carryover(carryover_data: Dictionary) -> bool:
	return save_slot(CARRYOVER_SLOT_ID, carryover_data)


func load_campaign_carryover() -> Dictionary:
	return load_slot(CARRYOVER_SLOT_ID)


func has_campaign_carryover() -> bool:
	return slot_exists(CARRYOVER_SLOT_ID)
