extends Node

## Loads and caches data/*.json with safe defaults for all 3D offline modes.

var _cache: Dictionary = {}

const CORE_FILES: Array[String] = [
	"game_modes",
	"titan_config",
	"structures",
	"weapons",
	"units",
	"campaign_missions_config",
	"campaign_story_config",
	"enemy_lords",
	"audio_config",
	"sprite_manifest",
	"world_config",
]


func _ready() -> void:
	for key in CORE_FILES:
		get_json(key)


func get_json(key: String) -> Dictionary:
	if _cache.has(key):
		return _cache[key] as Dictionary
	var path: String = Constants3D.DATA_DIR + key + ".json"
	var data: Dictionary = _read_json_dict(path)
	_cache[key] = data
	return data


func get_game_mode(mode_id: String) -> Dictionary:
	var modes: Dictionary = get_all_game_modes()
	var raw: Variant = modes.get(mode_id, {})
	return raw as Dictionary if raw is Dictionary else {}


func get_all_game_modes() -> Dictionary:
	var raw: Dictionary = get_json("game_modes").duplicate(true)
	if not raw.has(Constants3D.MODE_CAMPAIGN):
		raw[Constants3D.MODE_CAMPAIGN] = {
			"display_name": "CAMPAIGN",
			"subtitle": "Carry-Over Iron Crusade",
			"description": "March across 6 biomes, command Navigator Lyra and named heroes, and evolve your War Walker.",
			"carryover_enabled": true,
			"enemy_castle_enabled": true,
		}
	if not raw.has(Constants3D.MODE_NORMAL):
		raw[Constants3D.MODE_NORMAL] = {
			"display_name": "NORMAL SKIRMISH",
			"subtitle": "Balanced Fortress & Titan Assault",
			"description": "Balanced economy and standard AI pacing. Crush the Sector Castle and Rival War Titan.",
			"carryover_enabled": false,
			"enemy_castle_enabled": true,
		}
	if not raw.has(Constants3D.MODE_SURVIVAL):
		raw[Constants3D.MODE_SURVIVAL] = {
			"display_name": "SURVIVAL",
			"subtitle": "Escalating Endurance Siege",
			"description": "Hold the Fortress Walker against endless escalating waves and Boss Warlords.",
			"carryover_enabled": false,
			"enemy_castle_enabled": false,
		}
	if not raw.has(Constants3D.MODE_RIVAL_DUEL):
		raw[Constants3D.MODE_RIVAL_DUEL] = {
			"display_name": "TITAN VS. AI RIVAL TITAN",
			"subtitle": "1v1 Armored Walker Duel",
			"description": "Face an aggressive AI Warlord Titan head-to-head in an open dieselpunk arena.",
			"carryover_enabled": false,
			"enemy_castle_enabled": false,
			"rival_titan_enabled": true,
			"biomes": Constants3D.BIOMES,
		}
	return raw


func get_titan_config() -> Dictionary:
	return get_json("titan_config")


func get_unit_def(unit_id: String) -> Dictionary:
	var units_doc: Dictionary = get_json("units")
	for section in ["core_roster", "regional_units"]:
		var group: Variant = units_doc.get(section, {})
		if group is Dictionary and (group as Dictionary).has(unit_id):
			var def: Variant = (group as Dictionary).get(unit_id, {})
			if def is Dictionary:
				return def as Dictionary
	return {}


func get_structure_def(structure_id: String) -> Dictionary:
	var doc: Dictionary = get_json("structures")
	var all_structs: Variant = doc.get("structures", {})
	if all_structs is Dictionary and (all_structs as Dictionary).has(structure_id):
		var def: Variant = (all_structs as Dictionary).get(structure_id, {})
		if def is Dictionary:
			return def as Dictionary
	return {}


func get_weapon_def(weapon_id: String) -> Dictionary:
	var doc: Dictionary = get_json("weapons")
	var def: Variant = doc.get(weapon_id, {})
	return def as Dictionary if def is Dictionary else {}


func _read_json_dict(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var text: String = file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(text)
	return parsed as Dictionary if parsed is Dictionary else {}
