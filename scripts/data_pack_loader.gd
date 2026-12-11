class_name DataPackLoader
extends RefCounted

const BUNDLED_PACKS_DIR: String = "res://data/packs"
const USER_PACKS_DIR: String = "user://data_packs"


static func ensure_user_pack_dir() -> void:
	DirAccess.make_dir_recursive_absolute(USER_PACKS_DIR)


static func load_and_merge_packs(missions_cfg: Dictionary, difficulty_cfg: Dictionary, regions_cfg: Dictionary) -> Array[Dictionary]:
	ensure_user_pack_dir()
	var loaded_summaries: Array[Dictionary] = []
	var pack_paths: Array[String] = []
	_collect_json_files(BUNDLED_PACKS_DIR, pack_paths)
	_collect_json_files(USER_PACKS_DIR, pack_paths)

	# Ensure bundled test pack is always discovered even on Android packed APK where DirAccess may skip res:// subdirs
	var default_pack: String = BUNDLED_PACKS_DIR + "/storm_glass_bonus_pack.json"
	if FileAccess.file_exists(default_pack) and not pack_paths.has(default_pack):
		pack_paths.append(default_pack)

	for path in pack_paths:
		var parsed: Dictionary = _read_json_dict(path)
		if parsed.is_empty():
			continue
		var pack_id: String = str(parsed.get("pack_id", path.get_file().get_basename()))
		var pack_name: String = str(parsed.get("pack_name", pack_id))
		var added_missions: int = 0
		var added_bosses: int = 0

		# Merge chapters & missions
		var p_chs: Variant = parsed.get("chapters", [])
		if p_chs is Array:
			if not missions_cfg.has("chapters") or not (missions_cfg["chapters"] is Array):
				missions_cfg["chapters"] = []
			var target_chs: Array = missions_cfg["chapters"] as Array
			for ch_item in p_chs as Array:
				if not (ch_item is Dictionary):
					continue
				var ch_dict: Dictionary = (ch_item as Dictionary).duplicate(true)
				var ch_title: String = str(ch_dict.get("title", ""))
				var dup_found: bool = false
				for existing in target_chs:
					if existing is Dictionary and str((existing as Dictionary).get("title", "")) == ch_title:
						dup_found = true
						break
				if not dup_found:
					target_chs.append(ch_dict)
					var ms: Variant = ch_dict.get("missions", [])
					if ms is Array:
						added_missions += (ms as Array).size()

		# Merge boss definitions
		var p_bosses: Variant = parsed.get("boss_definitions", {})
		if p_bosses is Dictionary:
			if not missions_cfg.has("boss_definitions") or not (missions_cfg["boss_definitions"] is Dictionary):
				missions_cfg["boss_definitions"] = {}
			var target_bosses: Dictionary = missions_cfg["boss_definitions"] as Dictionary
			for bk in (p_bosses as Dictionary).keys():
				target_bosses[str(bk)] = ((p_bosses as Dictionary)[bk] as Dictionary).duplicate(true)
				added_bosses += 1

		# Merge optional regions
		var p_regs: Variant = parsed.get("regions", [])
		if p_regs is Array and regions_cfg.has("regions") and regions_cfg["regions"] is Array:
			var target_regs: Array = regions_cfg["regions"] as Array
			for r_item in p_regs as Array:
				if r_item is Dictionary:
					target_regs.append((r_item as Dictionary).duplicate(true))

		# Merge optional difficulty stages
		var p_stages: Variant = parsed.get("difficulty_stages", [])
		if p_stages is Array and difficulty_cfg.has("stages") and difficulty_cfg["stages"] is Array:
			var target_stages: Array = difficulty_cfg["stages"] as Array
			for s_item in p_stages as Array:
				if s_item is Dictionary:
					var sid: String = str((s_item as Dictionary).get("id", ""))
					var exists: bool = false
					for ex in target_stages:
						if ex is Dictionary and str((ex as Dictionary).get("id", "")) == sid:
							exists = true
							break
					if not exists:
						target_stages.append((s_item as Dictionary).duplicate(true))

		loaded_summaries.append({
			"id": pack_id,
			"name": pack_name,
			"version": str(parsed.get("pack_version", "1.0")),
			"source": "user" if path.begins_with("user://") else "bundled",
			"missions": added_missions,
			"bosses": added_bosses,
		})

	return loaded_summaries


static func _collect_json_files(dir_path: String, out_paths: Array[String]) -> void:
	var d: DirAccess = DirAccess.open(dir_path)
	if d == null:
		return
	d.list_dir_begin()
	var fname: String = d.get_next()
	while not fname.is_empty():
		if not d.current_is_dir() and fname.ends_with(".json"):
			var full_p: String = dir_path.path_join(fname)
			if not out_paths.has(full_p):
				out_paths.append(full_p)
		fname = d.get_next()
	d.list_dir_end()


static func _read_json_dict(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var txt: String = FileAccess.get_file_as_string(path)
	var parsed: Variant = JSON.parse_string(txt)
	if parsed is Dictionary:
		return parsed as Dictionary
	return {}
