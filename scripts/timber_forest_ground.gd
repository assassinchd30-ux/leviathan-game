class_name TimberForestGround
extends Node2D

const CONFIG_PATH: String = "res://data/world_config.json"
const HARVEST_CONFIG_PATH: String = "res://data/harvest_config.json"
const SECTORS_CONFIG_PATH: String = "res://data/expedition_sectors_config.json"
const DIPLOMACY_CONFIG_PATH: String = "res://data/diplomacy_upgrades_config.json"
const FORTRESSES_CONFIG_PATH: String = "res://data/fortresses_campaign_config.json"

var map_width: float = 8000.0
var map_height: float = 5400.0
var iso_grid_step: float = 256.0
var rng_seed: int = 4207
var clearing_radius_x: float = 1160.0
var clearing_radius_y: float = 640.0
var tree_cluster_count: int = 84
var trees_per_cluster_min: int = 2
var trees_per_cluster_max: int = 5
var landmark_count: int = 36
var scrap_count: int = 0
var coal_node_count: int = 7
var ore_node_count: int = 2

var lumber_per_tree: int = 20
var starting_ore: int = 0
var current_sector_index: int = 0
var sector_spawn_pos: Vector2 = Vector2(-420.0, 0.0)
var gateway_local_pos: Vector2 = Vector2(1360.0, 0.0)
var gateway_trigger_radius: float = 265.0
var gateway_clearing_radius: float = 340.0
var outpost_hail_radius: float = 560.0
var outpost_core_radius: float = 115.0
var outpost_clearing_radius: float = 250.0
var fortress_core_radius: float = 192.0
var fortress_clearing_radius: float = 310.0

var _sectors_root: Dictionary = {}
var _sectors: Array[Dictionary] = []
var _outposts_by_sector: Dictionary = {}
var _fortresses_by_sector: Dictionary = {}
var _siege_cfg: Dictionary = {}
var _chapters_cfg: Array[Dictionary] = []
var _node_types_cfg: Dictionary = {}
var _radar_cfg: Dictionary = {}
var _default_forest_colors: Dictionary = {}
var _forest_colors: Dictionary = {}
var _harvest_colors: Dictionary = {}

var _ground_base: Color = Color("#171C19")
var _ground_clearing: Color = Color("#1C211D")
var _ground_grid: Color = Color("#F4EFE6", 0.06)
var _landmark_fill: Color = Color("#222823")
var _landmark_outline: Color = Color("#C88A6B", 0.18)

var _landmarks: Array[Dictionary] = []
var _scrap_landmarks: Array[Dictionary] = []
var _tactical_terrains_cfg: Dictionary = {}
var _mud_zones: Array[Dictionary] = []
var _highland_zones: Array[Dictionary] = []
var _stone_road_segments: Array[Dictionary] = []
var _mud_tracks: Array[Dictionary] = []
var _tree_spawns: Array[Dictionary] = []
var _vein_spawns: Array[Dictionary] = []
var _tree_clusters: Array[ForestTreeCluster] = []
var _vein_nodes: Array[ResourceVeinNode] = []
var _active_outpost: CulturalOutpost = null
var _active_outpost_cfg: Dictionary = {}
var _active_outpost_local_pos: Vector2 = Vector2.ZERO
var _has_active_outpost_pos: bool = false
var _active_fortress: EnemyFortress = null
var _active_fortress_cfg: Dictionary = {}
var _active_fortress_local_pos: Vector2 = Vector2.ZERO
var _has_active_fortress_pos: bool = false
var _fortress_hp_mult: float = 1.0
var _fortress_dmg_mult: float = 1.0


func _ready() -> void:
	load_config()


func load_config() -> void:
	var root: Dictionary = _read_json_dict(CONFIG_PATH)
	var forest_raw: Variant = root.get("forest", {})
	var forest: Dictionary = forest_raw if forest_raw is Dictionary else {}

	map_width = maxf(1600.0, float(forest.get("width", map_width)))
	map_height = maxf(1200.0, float(forest.get("height", map_height)))
	iso_grid_step = maxf(64.0, float(forest.get("iso_grid_step", iso_grid_step)))
	rng_seed = int(forest.get("seed", rng_seed))
	clearing_radius_x = maxf(400.0, float(forest.get("clearing_radius_x", clearing_radius_x)))
	clearing_radius_y = maxf(240.0, float(forest.get("clearing_radius_y", clearing_radius_y)))
	tree_cluster_count = maxi(0, int(forest.get("tree_cluster_count", tree_cluster_count)))
	trees_per_cluster_min = maxi(1, int(forest.get("trees_per_cluster_min", trees_per_cluster_min)))
	trees_per_cluster_max = maxi(trees_per_cluster_min, int(forest.get("trees_per_cluster_max", trees_per_cluster_max)))
	landmark_count = maxi(0, int(forest.get("landmark_count", landmark_count)))

	var colors_raw: Variant = forest.get("colors", {})
	_default_forest_colors = colors_raw if colors_raw is Dictionary else {}
	_apply_palette(_default_forest_colors)

	var harvest_cfg: Dictionary = _read_json_dict(HARVEST_CONFIG_PATH)
	lumber_per_tree = maxi(1, int(harvest_cfg.get("lumber_per_tree", lumber_per_tree)))
	var h_colors_raw: Variant = harvest_cfg.get("colors", {})
	_harvest_colors = h_colors_raw if h_colors_raw is Dictionary else {}

	_sectors_root = _read_json_dict(SECTORS_CONFIG_PATH)
	starting_ore = maxi(0, int(_sectors_root.get("starting_ore", starting_ore)))
	current_sector_index = maxi(0, int(_sectors_root.get("starting_sector_index", 0)))

	var sp_raw: Variant = _sectors_root.get("sector_spawn_pos", [-420.0, 0.0])
	if sp_raw is Array and (sp_raw as Array).size() >= 2:
		var sp_arr: Array = sp_raw as Array
		sector_spawn_pos = Vector2(float(sp_arr[0]), float(sp_arr[1]))

	var gw_raw: Variant = _sectors_root.get("gateway", {})
	if gw_raw is Dictionary:
		var gw: Dictionary = gw_raw as Dictionary
		var gw_pos_raw: Variant = gw.get("position", [1360.0, 0.0])
		if gw_pos_raw is Array and (gw_pos_raw as Array).size() >= 2:
			var gp_arr: Array = gw_pos_raw as Array
			gateway_local_pos = Vector2(float(gp_arr[0]), float(gp_arr[1]))
		gateway_trigger_radius = maxf(120.0, float(gw.get("trigger_radius", gateway_trigger_radius)))
		gateway_clearing_radius = maxf(gateway_trigger_radius + 40.0, float(gw.get("clearing_radius", gateway_clearing_radius)))

	var nt_raw: Variant = _sectors_root.get("node_types", {})
	_node_types_cfg = nt_raw if nt_raw is Dictionary else {}

	var tt_raw: Variant = _sectors_root.get("tactical_terrains", {})
	_tactical_terrains_cfg = tt_raw if tt_raw is Dictionary else {}

	var rad_raw: Variant = _sectors_root.get("radar", {})
	_radar_cfg = rad_raw if rad_raw is Dictionary else {}

	_sectors.clear()
	var sec_raw: Variant = _sectors_root.get("sectors", [])
	if sec_raw is Array:
		for item in sec_raw as Array:
			if item is Dictionary:
				_sectors.append(item as Dictionary)

	# Load Rival Culture Outposts per sector
	var dip_cfg: Dictionary = _read_json_dict(DIPLOMACY_CONFIG_PATH)
	outpost_hail_radius = maxf(240.0, float(dip_cfg.get("outpost_hail_radius_px", outpost_hail_radius)))
	outpost_core_radius = maxf(64.0, float(dip_cfg.get("outpost_core_radius_px", outpost_core_radius)))
	outpost_clearing_radius = maxf(outpost_core_radius + 120.0, 250.0)
	_outposts_by_sector.clear()
	var outposts_raw: Variant = dip_cfg.get("outposts", [])
	if outposts_raw is Array:
		for o_item in outposts_raw as Array:
			if o_item is Dictionary:
				var o_dict: Dictionary = o_item as Dictionary
				var s_idx: int = int(o_dict.get("sector_index", 0))
				_outposts_by_sector[s_idx] = o_dict.duplicate(true)

	# Load Stationary Enemy Castles / Citadels & Forward Campaign Chapters
	var fort_root: Dictionary = _read_json_dict(FORTRESSES_CONFIG_PATH)
	var s_raw: Variant = fort_root.get("siege", {})
	_siege_cfg = s_raw if s_raw is Dictionary else {}
	fortress_clearing_radius = maxf(240.0, float(_siege_cfg.get("fortress_clearing_radius_px", fortress_clearing_radius)))

	_fortresses_by_sector.clear()
	var f_arr_raw: Variant = fort_root.get("fortresses", [])
	if f_arr_raw is Array:
		for f_item in f_arr_raw as Array:
			if f_item is Dictionary:
				var f_dict: Dictionary = f_item as Dictionary
				var fs_idx: int = int(f_dict.get("sector_index", 0))
				_fortresses_by_sector[fs_idx] = f_dict.duplicate(true)

	_chapters_cfg.clear()
	var ch_raw: Variant = fort_root.get("chapters", [])
	if ch_raw is Array:
		for c_item in ch_raw as Array:
			if c_item is Dictionary:
				_chapters_cfg.append((c_item as Dictionary).duplicate(true))


func set_chapter_fortress_scaling(hp_mult: float, dmg_mult: float) -> void:
	_fortress_hp_mult = maxf(0.5, hp_mult)
	_fortress_dmg_mult = maxf(0.5, dmg_mult)


func load_sector(sector_index: int, ysort_parent: Node2D) -> Dictionary:
	# Remove existing Y-sorted trees, veins, outpost, and fortress cleanly
	for cluster in _tree_clusters:
		if is_instance_valid(cluster):
			cluster.queue_free()
	_tree_clusters.clear()

	for vein in _vein_nodes:
		if is_instance_valid(vein):
			vein.queue_free()
	_vein_nodes.clear()

	if _active_outpost != null and is_instance_valid(_active_outpost):
		_active_outpost.queue_free()
	_active_outpost = null
	_active_outpost_cfg = {}
	_has_active_outpost_pos = false

	if _active_fortress != null and is_instance_valid(_active_fortress):
		_active_fortress.queue_free()
	_active_fortress = null
	_active_fortress_cfg = {}
	_has_active_fortress_pos = false

	if _sectors.is_empty():
		current_sector_index = 0
		_prepare_active_outpost_cfg(0)
		_prepare_active_fortress_cfg(0)
		_apply_palette(_default_forest_colors)
		_generate_layout({})
	else:
		current_sector_index = clampi(sector_index, 0, _sectors.size() - 1)
		_prepare_active_outpost_cfg(current_sector_index)
		_prepare_active_fortress_cfg(current_sector_index)
		var sec_cfg: Dictionary = _sectors[current_sector_index]
		rng_seed = int(sec_cfg.get("seed", rng_seed))
		tree_cluster_count = maxi(0, int(sec_cfg.get("tree_cluster_count", tree_cluster_count)))
		trees_per_cluster_min = maxi(1, int(sec_cfg.get("trees_per_cluster_min", 2)))
		trees_per_cluster_max = maxi(trees_per_cluster_min, int(sec_cfg.get("trees_per_cluster_max", 4)))
		coal_node_count = maxi(0, int(sec_cfg.get("coal_node_count", 6)))
		ore_node_count = maxi(0, int(sec_cfg.get("ore_node_count", 4)))
		landmark_count = maxi(0, int(sec_cfg.get("landmark_count", 28)))
		scrap_count = maxi(0, int(sec_cfg.get("scrap_count", 0)))

		var sec_colors_raw: Variant = sec_cfg.get("colors", _default_forest_colors)
		var sec_colors: Dictionary = sec_colors_raw if sec_colors_raw is Dictionary else _default_forest_colors
		_apply_palette(sec_colors)
		_generate_layout(sec_cfg)

	_spawn_sector_nodes(ysort_parent)
	queue_redraw()
	return get_current_sector_config()


func _prepare_active_outpost_cfg(sector_idx: int) -> void:
	if _outposts_by_sector.has(sector_idx):
		var o_cfg: Dictionary = _outposts_by_sector[sector_idx] as Dictionary
		_active_outpost_cfg = o_cfg.duplicate(true)
		var pos_raw: Variant = o_cfg.get("position", [560.0, -520.0])
		if pos_raw is Array and (pos_raw as Array).size() >= 2:
			var arr: Array = pos_raw as Array
			_active_outpost_local_pos = Vector2(float(arr[0]), float(arr[1]))
		else:
			_active_outpost_local_pos = Vector2(560.0, -520.0)
		_has_active_outpost_pos = true
	else:
		_active_outpost_cfg = {}
		_has_active_outpost_pos = false


func _prepare_active_fortress_cfg(sector_idx: int) -> void:
	if _fortresses_by_sector.has(sector_idx):
		var f_cfg: Dictionary = _fortresses_by_sector[sector_idx] as Dictionary
		_active_fortress_cfg = f_cfg.duplicate(true)
		var pos_raw: Variant = f_cfg.get("position", [780.0, 200.0])
		if pos_raw is Array and (pos_raw as Array).size() >= 2:
			var arr: Array = pos_raw as Array
			_active_fortress_local_pos = Vector2(float(arr[0]), float(arr[1]))
		else:
			_active_fortress_local_pos = Vector2(780.0, 200.0)
		_has_active_fortress_pos = true
	else:
		_active_fortress_cfg = {}
		_has_active_fortress_pos = false


func _spawn_sector_nodes(ysort_parent: Node2D) -> void:
	if ysort_parent == null:
		return

	for spawn_info in _tree_spawns:
		var cluster := ForestTreeCluster.new()
		cluster.position = spawn_info["position"]
		ysort_parent.add_child(cluster)
		cluster.setup(spawn_info["trees"], _forest_colors, lumber_per_tree, _harvest_colors)
		_tree_clusters.append(cluster)

	for v_info in _vein_spawns:
		var v_type: String = str(v_info["type"])
		var cfg_raw: Variant = _node_types_cfg.get(v_type, {})
		var cfg: Dictionary = cfg_raw if cfg_raw is Dictionary else {}
		var vein := ResourceVeinNode.new()
		vein.position = v_info["position"]
		ysort_parent.add_child(vein)
		vein.setup(v_type, cfg)
		_vein_nodes.append(vein)

	if _has_active_outpost_pos and not _active_outpost_cfg.is_empty():
		var outpost := CulturalOutpost.new()
		outpost.position = _active_outpost_local_pos
		ysort_parent.add_child(outpost)
		outpost.setup(_active_outpost_cfg, outpost_hail_radius, outpost_core_radius)
		_active_outpost = outpost

	if _has_active_fortress_pos and not _active_fortress_cfg.is_empty():
		var fortress := EnemyFortress.new()
		fortress.position = _active_fortress_local_pos
		ysort_parent.add_child(fortress)
		fortress.setup(_active_fortress_cfg, _siege_cfg, _fortress_hp_mult, _fortress_dmg_mult)
		_active_fortress = fortress


func get_active_outpost() -> CulturalOutpost:
	if _active_outpost != null and is_instance_valid(_active_outpost):
		return _active_outpost
	return null


func get_active_outpost_config() -> Dictionary:
	return _active_outpost_cfg


func get_active_fortress() -> EnemyFortress:
	if _active_fortress != null and is_instance_valid(_active_fortress):
		return _active_fortress
	return null


func get_siege_config() -> Dictionary:
	return _siege_cfg


func get_chapters_config() -> Array[Dictionary]:
	return _chapters_cfg


func get_sector_count() -> int:
	return maxi(1, _sectors.size())


func has_next_sector() -> bool:
	return current_sector_index + 1 < _sectors.size()


func get_current_sector_config() -> Dictionary:
	if current_sector_index >= 0 and current_sector_index < _sectors.size():
		return _sectors[current_sector_index]
	return {
		"id": "timber_forest",
		"name": "Sector 1 — Timber Forest",
		"short_name": "Timber Forest",
		"hazard_label": "Low Hazard",
		"coal_burn_multiplier": 1.0,
		"rival_auto_spawn_delay_sec": 18.0,
		"enemy_reinforce_multiplier": 1.0,
	}


func get_sector_config(index: int) -> Dictionary:
	if index >= 0 and index < _sectors.size():
		return _sectors[index]
	return get_current_sector_config()


func get_radar_config() -> Dictionary:
	return _radar_cfg


func get_gateway_world_pos() -> Vector2:
	return to_global(gateway_local_pos)


func is_at_gateway(world_pos: Vector2) -> bool:
	return world_pos.distance_to(get_gateway_world_pos()) <= gateway_trigger_radius


func get_cluster_index(cluster: ForestTreeCluster) -> int:
	return _tree_clusters.find(cluster)


func get_cluster_by_index(index: int) -> ForestTreeCluster:
	if index < 0 or index >= _tree_clusters.size():
		return null
	return _tree_clusters[index]


func get_vein_index(vein: ResourceVeinNode) -> int:
	return _vein_nodes.find(vein)


func get_vein_by_index(index: int) -> ResourceVeinNode:
	if index < 0 or index >= _vein_nodes.size():
		return null
	return _vein_nodes[index]


func get_radar_nodes() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for cluster in _tree_clusters:
		if is_instance_valid(cluster) and cluster.has_harvestable_trees():
			out.append({ "pos": cluster.global_position, "type": "tree" })
	for vein in _vein_nodes:
		if is_instance_valid(vein) and vein.is_harvestable():
			out.append({ "pos": vein.global_position, "type": vein.node_type })
	return out


func serialize_state() -> Dictionary:
	var clusters_data: Array = []
	for cluster in _tree_clusters:
		if is_instance_valid(cluster):
			clusters_data.append(cluster.serialize_lumber())
		else:
			clusters_data.append([])

	var veins_data: Array = []
	for vein in _vein_nodes:
		if is_instance_valid(vein):
			veins_data.append(vein.serialize_yield())
		else:
			veins_data.append(0)

	return {
		"sector_index": current_sector_index,
		"clusters": clusters_data,
		"veins": veins_data,
	}


func restore_state(data: Dictionary, ysort_parent: Node2D) -> Dictionary:
	var saved_sector: int = int(data.get("sector_index", 0))
	var sec_cfg: Dictionary = load_sector(saved_sector, ysort_parent)

	var clusters_raw: Variant = data.get("clusters", [])
	var clusters_arr: Array = clusters_raw if clusters_raw is Array else []
	for i in range(_tree_clusters.size()):
		var cluster: ForestTreeCluster = _tree_clusters[i]
		if not is_instance_valid(cluster):
			continue
		if i < clusters_arr.size() and clusters_arr[i] is Array:
			cluster.restore_lumber(clusters_arr[i] as Array)
		else:
			var full: Array = []
			for _t in range(cluster.get_tree_count()):
				full.append(lumber_per_tree)
			cluster.restore_lumber(full)

	var veins_raw: Variant = data.get("veins", [])
	var veins_arr: Array = veins_raw if veins_raw is Array else []
	for j in range(_vein_nodes.size()):
		var vein: ResourceVeinNode = _vein_nodes[j]
		if not is_instance_valid(vein):
			continue
		if j < veins_arr.size():
			vein.restore_yield(int(veins_arr[j]))
		else:
			vein.restore_yield(vein.max_yield)

	return sec_cfg


func find_nearest_harvestable_target(
	origin_world: Vector2,
	max_radius: float,
	worker_world_pos: Vector2,
	worker_id: int,
	prefer_coal: bool = false
) -> Dictionary:
	var best_unclaimed: Dictionary = {}
	var best_unclaimed_score: float = INF

	var best_any: Dictionary = {}
	var best_any_score: float = INF

	var max_radius_sq: float = max_radius * max_radius

	# 1. Evaluate Timber trees
	for cluster in _tree_clusters:
		if not is_instance_valid(cluster) or not cluster.has_harvestable_trees():
			continue
		if cluster.global_position.distance_squared_to(origin_world) > (max_radius + 140.0) * (max_radius + 140.0):
			continue

		var count: int = cluster.get_tree_count()
		for idx in range(count):
			if not cluster.is_tree_harvestable(idx):
				continue
			var tree_pos: Vector2 = cluster.get_tree_world_pos(idx)
			if tree_pos.distance_squared_to(origin_world) > max_radius_sq:
				continue

			var score: float = tree_pos.distance_to(worker_world_pos)
			var claimer: int = cluster.get_tree_claimed_by(idx)
			var candidate := {
				"kind": "tree",
				"resource_type": "lumber",
				"cluster": cluster,
				"tree_index": idx,
				"world_pos": tree_pos,
			}
			if (claimer == 0 or claimer == worker_id) and score < best_unclaimed_score:
				best_unclaimed_score = score
				best_unclaimed = candidate
			if score < best_any_score:
				best_any_score = score
				best_any = candidate

	# 2. Evaluate Coal Seams & Iron Ore Veins
	for vein in _vein_nodes:
		if not is_instance_valid(vein) or not vein.is_harvestable():
			continue
		var v_pos: Vector2 = vein.global_position
		if v_pos.distance_squared_to(origin_world) > max_radius_sq:
			continue

		var score: float = v_pos.distance_to(worker_world_pos)
		if prefer_coal and vein.node_type == "coal":
			score *= 0.55
		var claimer: int = vein.get_claimed_by()
		var candidate := {
			"kind": "vein",
			"resource_type": vein.node_type,
			"vein": vein,
			"world_pos": v_pos,
			"mine_duration": vein.mine_duration_sec,
			"payout": vein.payout_per_trip,
		}
		if (claimer == 0 or claimer == worker_id) and score < best_unclaimed_score:
			best_unclaimed_score = score
			best_unclaimed = candidate
		if score < best_any_score:
			best_any_score = score
			best_any = candidate

	if not best_unclaimed.is_empty():
		return best_unclaimed
	return best_any


func has_harvestable_nodes_in_range(origin_world: Vector2, max_radius: float) -> bool:
	var max_radius_sq: float = max_radius * max_radius
	for cluster in _tree_clusters:
		if not is_instance_valid(cluster) or not cluster.has_harvestable_trees():
			continue
		if cluster.global_position.distance_squared_to(origin_world) > (max_radius + 140.0) * (max_radius + 140.0):
			continue
		for idx in range(cluster.get_tree_count()):
			if cluster.is_tree_harvestable(idx):
				if cluster.get_tree_world_pos(idx).distance_squared_to(origin_world) <= max_radius_sq:
					return true

	for vein in _vein_nodes:
		if is_instance_valid(vein) and vein.is_harvestable():
			if vein.global_position.distance_squared_to(origin_world) <= max_radius_sq:
				return true

	return false


func is_open_ground(world_pos: Vector2, tree_clearance: float = 68.0) -> bool:
	var local_pos: Vector2 = to_local(world_pos)
	var half_w: float = map_width * 0.5
	var half_h: float = map_height * 0.5
	if absf(local_pos.x) > half_w or absf(local_pos.y) > half_h:
		return false

	# Keep the Titan from stepping directly on top of the Outpost buildings while allowing approach inside hail range
	if _has_active_outpost_pos and local_pos.distance_to(_active_outpost_local_pos) < outpost_core_radius:
		return false

	# Keep the Titan outside the stone curtain walls of an active Enemy Castle (approachable up to the siege ring)
	if _has_active_fortress_pos and _active_fortress != null and is_instance_valid(_active_fortress) and not _active_fortress.is_destroyed:
		if local_pos.distance_to(_active_fortress_local_pos) < fortress_core_radius:
			return false

	# Always allow marching directly into the Sector Gateway threshold
	if local_pos.distance_to(gateway_local_pos) <= gateway_clearing_radius:
		return true

	for cluster in _tree_clusters:
		if not is_instance_valid(cluster) or not cluster.has_harvestable_trees():
			continue
		var cluster_local: Vector2 = to_local(cluster.global_position)
		if local_pos.distance_squared_to(cluster_local) > 220.0 * 220.0:
			continue
		for idx in range(cluster.get_tree_count()):
			if not cluster.is_tree_harvestable(idx):
				continue
			var tree_local: Vector2 = to_local(cluster.get_tree_world_pos(idx))
			var scale_f: float = cluster.get_tree_scale(idx)
			var hit_rx: float = tree_clearance * scale_f
			var hit_ry: float = hit_rx * 0.6
			var dx: float = (local_pos.x - tree_local.x) / hit_rx
			var dy: float = (local_pos.y - tree_local.y) / hit_ry
			if (dx * dx + dy * dy) <= 1.0:
				return false

	for vein in _vein_nodes:
		if not is_instance_valid(vein) or not vein.is_harvestable():
			continue
		var v_local: Vector2 = to_local(vein.global_position)
		var dx: float = (local_pos.x - v_local.x) / 56.0
		var dy: float = (local_pos.y - v_local.y) / 34.0
		if (dx * dx + dy * dy) <= 1.0:
			return false

	return true


func _is_in_outpost_clearing(pos: Vector2) -> bool:
	var in_outpost: bool = _has_active_outpost_pos and pos.distance_to(_active_outpost_local_pos) < outpost_clearing_radius
	var in_fortress: bool = _has_active_fortress_pos and pos.distance_to(_active_fortress_local_pos) < fortress_clearing_radius
	return in_outpost or in_fortress


func _apply_palette(colors: Dictionary) -> void:
	_forest_colors = colors
	_ground_base = Color(str(colors.get("ground_base", "#171C19")))
	_ground_clearing = Color(str(colors.get("ground_clearing", "#1C211D")))

	var grid_alpha: float = clampf(float(colors.get("ground_grid_alpha", 0.06)), 0.0, 1.0)
	_ground_grid = Color(str(colors.get("ground_grid", "#F4EFE6")), grid_alpha)
	_landmark_fill = Color(str(colors.get("landmark_fill", "#222823")))

	var lm_alpha: float = clampf(float(colors.get("landmark_outline_alpha", 0.18)), 0.0, 1.0)
	_landmark_outline = Color(str(colors.get("landmark_outline", "#C88A6B")), lm_alpha)


func get_terrain_info_at(world_pos: Vector2) -> Dictionary:
	var local_pos: Vector2 = to_local(world_pos)

	# Priority 1: Stone Road (+15% Titan march speed)
	for seg in _stone_road_segments:
		if not (seg is Dictionary):
			continue
		var a_raw: Variant = seg.get("a", Vector2.ZERO)
		var b_raw: Variant = seg.get("b", Vector2.ZERO)
		if not (a_raw is Vector2) or not (b_raw is Vector2):
			continue
		var half_w: float = maxf(1.0, float(seg.get("half_w", 60.0)))
		if _dist_point_to_segment(local_pos, a_raw as Vector2, b_raw as Vector2) <= half_w:
			var sr_raw: Variant = _tactical_terrains_cfg.get("stone_road", {})
			var sr_cfg: Dictionary = sr_raw if sr_raw is Dictionary else {}
			return {
				"type": "stone_road",
				"label": str(sr_cfg.get("label", "Stone Road (+15% Speed)")),
				"speed_mult": float(sr_cfg.get("speed_multiplier", 1.15)),
				"ranged_range_bonus": float(sr_cfg.get("ranged_range_bonus", 0.0)),
				"ranged_dmg_bonus": float(sr_cfg.get("ranged_dmg_bonus", 0.0)),
			}

	# Priority 2: Highland Ridge / Rocky Mesa (+25% ranged range & damage elevation bonus)
	for hz in _highland_zones:
		if not (hz is Dictionary):
			continue
		var c_raw: Variant = hz.get("center", Vector2.ZERO)
		if not (c_raw is Vector2):
			continue
		var c: Vector2 = c_raw as Vector2
		var rx: float = maxf(1.0, float(hz.get("rx", 1.0)))
		var ry: float = maxf(1.0, float(hz.get("ry", 1.0)))
		var dx: float = (local_pos.x - c.x) / rx
		var dy: float = (local_pos.y - c.y) / ry
		if (dx * dx + dy * dy) <= 1.0:
			var hr_raw: Variant = _tactical_terrains_cfg.get("highland_ridge", {})
			var hr_cfg: Dictionary = hr_raw if hr_raw is Dictionary else {}
			return {
				"type": "highland_ridge",
				"label": str(hr_cfg.get("label", "Highland Ridge (+25% Ranged)")),
				"speed_mult": float(hr_cfg.get("speed_multiplier", 0.92)),
				"ranged_range_bonus": float(hr_cfg.get("ranged_range_bonus", 0.25)),
				"ranged_dmg_bonus": float(hr_cfg.get("ranged_dmg_bonus", 0.25)),
			}

	# Priority 3: Mud / Boglands (-30% Titan & troop speed + muddy trails)
	for mz in _mud_zones:
		if not (mz is Dictionary):
			continue
		var c_raw: Variant = mz.get("center", Vector2.ZERO)
		if not (c_raw is Vector2):
			continue
		var c: Vector2 = c_raw as Vector2
		var rx: float = maxf(1.0, float(mz.get("rx", 1.0)))
		var ry: float = maxf(1.0, float(mz.get("ry", 1.0)))
		var dx: float = (local_pos.x - c.x) / rx
		var dy: float = (local_pos.y - c.y) / ry
		if (dx * dx + dy * dy) <= 1.0:
			var mb_raw: Variant = _tactical_terrains_cfg.get("mud_bog", {})
			var mb_cfg: Dictionary = mb_raw if mb_raw is Dictionary else {}
			return {
				"type": "mud_bog",
				"label": str(mb_cfg.get("label", "Mud Boglands (-30% Speed)")),
				"speed_mult": float(mb_cfg.get("speed_multiplier", 0.70)),
				"ranged_range_bonus": float(mb_cfg.get("ranged_range_bonus", 0.0)),
				"ranged_dmg_bonus": float(mb_cfg.get("ranged_dmg_bonus", 0.0)),
			}

	return {
		"type": "normal",
		"label": "",
		"speed_mult": 1.0,
		"ranged_range_bonus": 0.0,
		"ranged_dmg_bonus": 0.0,
	}


func record_mud_footprint(world_pos: Vector2) -> void:
	var local_pos: Vector2 = to_local(world_pos)
	_mud_tracks.append({ "pos": local_pos, "radius": randf_range(12.0, 20.0) })
	if _mud_tracks.size() > 48:
		_mud_tracks.remove_at(0)
	queue_redraw()


func _dist_point_to_segment(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab: Vector2 = b - a
	var len_sq: float = ab.length_squared()
	if len_sq < 0.001:
		return p.distance_to(a)
	var t: float = clampf((p - a).dot(ab) / len_sq, 0.0, 1.0)
	return p.distance_to(a + ab * t)


func _generate_tactical_terrains() -> void:
	_mud_zones.clear()
	_highland_zones.clear()
	_stone_road_segments.clear()
	_mud_tracks.clear()

	# 1. Stone Road highway from western staging clearing east toward Gateway + Castle spur
	_stone_road_segments.append({ "a": Vector2(-560.0, 0.0), "b": Vector2(1320.0, 0.0), "half_w": 74.0 })
	if _has_active_fortress_pos:
		_stone_road_segments.append({ "a": Vector2(460.0, 0.0), "b": _active_fortress_local_pos + Vector2(-150.0, 30.0), "half_w": 58.0 })

	# 2. Mud / Boglands zones flanking north & south corridors
	var mud_specs: Array[Array] = [
		[Vector2(-40.0, 330.0), 230.0, 128.0],
		[Vector2(440.0, -340.0), 220.0, 122.0],
		[Vector2(-560.0, -310.0), 200.0, 118.0],
		[Vector2(540.0, 440.0), 210.0, 120.0],
	]
	for spec in mud_specs:
		var c: Vector2 = spec[0] as Vector2
		var rx: float = float(spec[1])
		var ry: float = float(spec[2])
		_mud_zones.append({
			"center": c,
			"rx": rx,
			"ry": ry,
			"poly": _make_iso_blob(c, rx, ry, 10),
		})

	# 3. Highland Ridge / Rocky Mesas overlooking key combat lanes
	var ridge_specs: Array[Array] = [
		[Vector2(290.0, -185.0), 185.0, 96.0],
		[Vector2(340.0, 275.0), 180.0, 94.0],
		[Vector2(-250.0, 250.0), 165.0, 88.0],
	]
	for spec in ridge_specs:
		var c: Vector2 = spec[0] as Vector2
		var rx: float = float(spec[1])
		var ry: float = float(spec[2])
		_highland_zones.append({
			"center": c,
			"rx": rx,
			"ry": ry,
			"outer": _make_iso_blob(c, rx, ry, 8),
			"inner": _make_iso_blob(c + Vector2(0.0, -10.0), rx * 0.72, ry * 0.70, 8),
		})


func _make_iso_blob(center: Vector2, rx: float, ry: float, sides: int) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(sides):
		var a: float = (TAU * float(i)) / float(sides)
		var wobble: float = 0.92 + 0.12 * sin(float(i) * 2.3 + center.x * 0.01)
		pts.append(center + Vector2(cos(a) * rx * wobble, sin(a) * ry * wobble))
	return pts


func _generate_layout(sec_cfg: Dictionary) -> void:
	_landmarks.clear()
	_scrap_landmarks.clear()
	_tree_spawns.clear()
	_vein_spawns.clear()
	_generate_tactical_terrains()

	var rng := RandomNumberGenerator.new()
	rng.seed = rng_seed

	var half_w: float = map_width * 0.45
	var half_h: float = map_height * 0.44

	# Deterministic ground landmarks (rocky outcrops / basalt ridges)
	for _i in range(landmark_count):
		var pos := Vector2(rng.randf_range(-half_w, half_w), rng.randf_range(-half_h, half_h))
		if pos.distance_to(gateway_local_pos) < gateway_clearing_radius or _is_in_outpost_clearing(pos):
			continue
		var rx: float = rng.randf_range(52.0, 130.0)
		var ry: float = rx * rng.randf_range(0.42, 0.56)
		var pts := PackedVector2Array([
			pos + Vector2(0.0, -ry),
			pos + Vector2(rx * 0.72, -ry * 0.42),
			pos + Vector2(rx, 0.0),
			pos + Vector2(rx * 0.65, ry * 0.58),
			pos + Vector2(0.0, ry),
			pos + Vector2(-rx * 0.75, ry * 0.46),
			pos + Vector2(-rx, 0.0),
			pos + Vector2(-rx * 0.64, -ry * 0.5),
		])
		_landmarks.append({
			"polygon": pts,
			"outline": _close_polyline(pts),
		})

	# Scrap metal debris piles for Cinder Ridge & Iron Wastes
	for _s in range(scrap_count):
		var spos := Vector2(rng.randf_range(-1650.0, 1650.0), rng.randf_range(-1050.0, 1050.0))
		if _is_inside_clearing(spos) or spos.distance_to(gateway_local_pos) < gateway_clearing_radius or _is_in_outpost_clearing(spos):
			continue
		_scrap_landmarks.append({
			"pos": spos,
			"w": rng.randf_range(38.0, 74.0),
			"h": rng.randf_range(16.0, 32.0),
			"angle": rng.randf_range(-0.5, 0.5),
		})

	# Guaranteed starter nodes near the south ramp clearing
	var occupied_positions: Array[Vector2] = []
	for pt in _parse_vec2_array(sec_cfg.get("starter_trees", [])):
		_tree_spawns.append({
			"position": pt,
			"trees": _build_cluster_trees(rng, 2, 3),
		})
		occupied_positions.append(pt)

	for pt in _parse_vec2_array(sec_cfg.get("starter_coal", [])):
		_vein_spawns.append({ "position": pt, "type": "coal" })
		occupied_positions.append(pt)

	for pt in _parse_vec2_array(sec_cfg.get("starter_ore", [])):
		_vein_spawns.append({ "position": pt, "type": "ore" })
		occupied_positions.append(pt)

	# Place Coal Seams & Iron Ore Veins within walkable/radar zone so players can easily reach them
	var coal_placed: int = 0
	for v in _vein_spawns:
		if str(v["type"]) == "coal":
			coal_placed += 1
	var ore_placed: int = _vein_spawns.size() - coal_placed

	_scatter_veins(rng, "coal", coal_node_count - coal_placed, occupied_positions)
	_scatter_veins(rng, "ore", ore_node_count - ore_placed, occupied_positions)

	# Deterministic Y-sorted tree clusters framing the clearing & sector edges
	var placed: int = _tree_spawns.size()
	var attempts: int = 0
	var max_attempts: int = maxi(40, tree_cluster_count * 14)
	while placed < tree_cluster_count and attempts < max_attempts:
		attempts += 1
		var candidate := Vector2(rng.randf_range(-half_w, half_w), rng.randf_range(-half_h, half_h))
		if _is_inside_clearing(candidate) or candidate.distance_to(gateway_local_pos) < gateway_clearing_radius or _is_in_outpost_clearing(candidate):
			continue
		if _is_too_close(candidate, occupied_positions, 165.0):
			continue

		_tree_spawns.append({
			"position": candidate,
			"trees": _build_cluster_trees(rng, trees_per_cluster_min, trees_per_cluster_max),
		})
		occupied_positions.append(candidate)
		placed += 1


func _scatter_veins(
	rng: RandomNumberGenerator,
	v_type: String,
	needed: int,
	occupied: Array[Vector2]
) -> void:
	if needed <= 0:
		return
	var placed: int = 0
	var attempts: int = 0
	var max_attempts: int = needed * 24
	while placed < needed and attempts < max_attempts:
		attempts += 1
		var candidate := Vector2(rng.randf_range(-1620.0, 1520.0), rng.randf_range(-1040.0, 1040.0))
		if _is_inside_clearing(candidate) or candidate.distance_to(gateway_local_pos) < gateway_clearing_radius or _is_in_outpost_clearing(candidate):
			continue
		if _is_too_close(candidate, occupied, 155.0):
			continue
		_vein_spawns.append({ "position": candidate, "type": v_type })
		occupied.append(candidate)
		placed += 1


func _is_too_close(candidate: Vector2, existing: Array[Vector2], min_dist: float) -> bool:
	var min_sq: float = min_dist * min_dist
	for prev in existing:
		if candidate.distance_squared_to(prev) < min_sq:
			return true
	return false


func _parse_vec2_array(raw: Variant) -> Array[Vector2]:
	var out: Array[Vector2] = []
	if raw is Array:
		for item in raw as Array:
			if item is Array and (item as Array).size() >= 2:
				var pair: Array = item as Array
				out.append(Vector2(float(pair[0]), float(pair[1])))
	return out


func _build_cluster_trees(rng: RandomNumberGenerator, min_count: int, max_count: int) -> Array[Dictionary]:
	var count: int = rng.randi_range(min_count, max_count)
	var trees: Array[Dictionary] = []
	for _t in range(count):
		trees.append({
			"offset": Vector2(rng.randf_range(-58.0, 58.0), rng.randf_range(-28.0, 28.0)),
			"scale": rng.randf_range(0.78, 1.24),
		})
	trees.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return float((a["offset"] as Vector2).y) < float((b["offset"] as Vector2).y)
	)
	return trees


func _is_inside_clearing(pos: Vector2) -> bool:
	var nx: float = pos.x / clearing_radius_x
	var ny: float = pos.y / clearing_radius_y
	return (nx * nx + ny * ny) < 1.0


func _draw() -> void:
	var half_w: float = map_width * 0.5
	var half_h: float = map_height * 0.5

	# Sector terrain base
	draw_rect(Rect2(-half_w, -half_h, map_width, map_height), _ground_base)

	# Subtle 2:1 isometric ground guide lines across the map
	var step_x: float = iso_grid_step
	var span: float = maxf(half_w, half_h * 2.0) + step_x * 2.0
	var count: int = int(ceil(span / step_x))
	for i in range(-count, count + 1):
		var ox: float = float(i) * step_x
		draw_line(
			Vector2(ox - span, -span * 0.5),
			Vector2(ox + span, span * 0.5),
			_ground_grid,
			1.0,
			true
		)
		draw_line(
			Vector2(ox - span, span * 0.5),
			Vector2(ox + span, -span * 0.5),
			_ground_grid,
			1.0,
			true
		)

	# Earthy clearing diamond beneath the Titan staging zone
	var clearing_poly := PackedVector2Array([
		Vector2(0.0, -clearing_radius_y * 0.92),
		Vector2(clearing_radius_x * 0.92, 0.0),
		Vector2(0.0, clearing_radius_y * 0.92),
		Vector2(-clearing_radius_x * 0.92, 0.0),
	])
	draw_colored_polygon(clearing_poly, _ground_clearing)
	draw_polyline(_close_polyline(clearing_poly), _landmark_outline, 1.5, true)

	# Tactical Terrain Zones: Stone Roads, Mud Boglands + Trails, and Highland Ridges
	_draw_tactical_terrains()

	# 2.5D Terraced Rocky Canyon Outcrops & Cliff Landmarks with cast shadow + sunlit top ledge
	for lm in _landmarks:
		var l_poly: PackedVector2Array = lm["polygon"] as PackedVector2Array
		var drop_poly := PackedVector2Array()
		for p in l_poly:
			drop_poly.append(p + Vector2(6.0, 18.0))
		draw_colored_polygon(drop_poly, Color("#241C14", 0.36))
		var cliff_poly := PackedVector2Array()
		for p in l_poly:
			cliff_poly.append(p + Vector2(0.0, 12.0))
		draw_colored_polygon(cliff_poly, _landmark_fill.darkened(0.28))
		draw_colored_polygon(l_poly, _landmark_fill.lightened(0.10))
		draw_polyline(lm["outline"], Color("#1D1712", 0.82), 2.2, true)

	# Scrap piles for Cinder Ridge / Iron Wastes
	for scrap in _scrap_landmarks:
		var p: Vector2 = scrap["pos"] as Vector2
		var w: float = float(scrap["w"])
		var h: float = float(scrap["h"])
		var plate := Rect2(p.x - w * 0.5, p.y - h * 0.5, w, h)
		draw_rect(plate, Color("#3E424A"))
		draw_rect(plate, Color("#141518"), false, 2.0)
		draw_line(p + Vector2(-w * 0.45, -h * 0.3), p + Vector2(w * 0.45, h * 0.3), Color("#C88A6B", 0.65), 2.0, true)

	# Eastern Sector Gateway threshold & beacon pylons
	_draw_sector_gateway()


func _draw_tactical_terrains() -> void:
	var font: Font = ThemeDB.fallback_font

	# 1. Mud / Boglands (slick earthy mire with murky sheen + muddy leg footprints)
	for mz in _mud_zones:
		var poly: PackedVector2Array = mz["poly"] as PackedVector2Array
		var c: Vector2 = mz["center"] as Vector2
		draw_colored_polygon(poly, Color("#4D3E2E", 0.88))
		draw_polyline(_close_polyline(poly), Color("#261D14", 0.72), 2.4, true)
		draw_arc(c + Vector2(-24.0, -8.0), 32.0, 0.2, 2.5, 12, Color("#3B2E22", 0.55), 2.0, true)
		draw_arc(c + Vector2(36.0, 14.0), 26.0, 3.2, 5.4, 12, Color("#3B2E22", 0.55), 2.0, true)
		if font != null:
			draw_string(font, c + Vector2(-72.0, 6.0), "MUD BOG (-30% SPD)", HORIZONTAL_ALIGNMENT_CENTER, 144.0, 11, Color("#F4EFE6", 0.82))

	# 2. Muddy footstep / hydraulic leg trails left by marching Titan & troops
	for trk in _mud_tracks:
		var tp: Vector2 = trk["pos"] as Vector2
		var r: float = float(trk["radius"])
		draw_circle(tp, r, Color("#3B2D1F", 0.62))
		draw_arc(tp, r, 0.0, TAU, 10, Color("#241B12", 0.45), 1.5, true)

	# 3. Highland Ridge / Rocky Mesas (sunlit 2.5D sandstone plateaus with dark ink cliff rims)
	for hz in _highland_zones:
		var outer: PackedVector2Array = hz["outer"] as PackedVector2Array
		var inner: PackedVector2Array = hz["inner"] as PackedVector2Array
		var c: Vector2 = hz["center"] as Vector2
		draw_colored_polygon(outer, Color("#574636", 0.96))
		draw_polyline(_close_polyline(outer), Color("#1C1610", 0.88), 2.8, true)
		draw_colored_polygon(inner, Color("#8E785F", 0.98))
		draw_polyline(_close_polyline(inner), Color("#241C14", 0.85), 2.2, true)
		if font != null:
			draw_string(font, c + Vector2(-84.0, -4.0), "HIGHLAND (+25% RNG)", HORIZONTAL_ALIGNMENT_CENTER, 168.0, 11, Color("#141518", 0.85))

	# 4. Stone Road (+15% Titan march speed cobbled highway)
	for seg in _stone_road_segments:
		var a: Vector2 = seg["a"] as Vector2
		var b: Vector2 = seg["b"] as Vector2
		var hw: float = float(seg["half_w"])
		var d_vec: Vector2 = b - a
		var d_len: float = d_vec.length()
		if d_len < 10.0:
			continue
		var dir: Vector2 = d_vec / d_len
		var perp := Vector2(-dir.y, dir.x) * hw
		var road_poly := PackedVector2Array([a + perp, b + perp, b - perp, a - perp])
		draw_colored_polygon(road_poly, Color("#252830", 0.78))
		draw_line(a + perp, b + perp, Color("#C88A6B", 0.36), 2.4, true)
		draw_line(a - perp, b - perp, Color("#C88A6B", 0.36), 2.4, true)
		var step: float = 68.0
		var dist_cur: float = 34.0
		while dist_cur < d_len - 24.0:
			var pt: Vector2 = a + dir * dist_cur
			draw_line(pt + perp * 0.78, pt - perp * 0.78, Color("#F4EFE6", 0.14), 1.5, true)
			dist_cur += step
		var mid: Vector2 = (a + b) * 0.5
		if hw >= 70.0 and font != null:
			draw_string(font, mid + Vector2(-88.0, 4.0), "STONE ROAD (+15% SPD)", HORIZONTAL_ALIGNMENT_CENTER, 176.0, 11, Color("#F4EFE6", 0.55))


func _draw_sector_gateway() -> void:
	var g: Vector2 = gateway_local_pos
	var r: float = gateway_trigger_radius

	# Approach pad diamond
	var pad := PackedVector2Array([
		g + Vector2(0.0, -r * 0.62),
		g + Vector2(r * 0.86, 0.0),
		g + Vector2(0.0, r * 0.62),
		g + Vector2(-r * 0.86, 0.0),
	])
	draw_colored_polygon(pad, Color("#141518", 0.78))
	draw_polyline(_close_polyline(pad), Color("#C88A6B", 0.85), 3.0, true)
	draw_arc(g, r * 0.72, 0.0, TAU, 48, Color("#C88A6B", 0.28), 2.0, true)

	# Directional chevrons pointing east
	for idx in range(3):
		var cx: float = g.x - 56.0 + float(idx) * 44.0
		var chev := PackedVector2Array([
			Vector2(cx - 18.0, g.y - 34.0),
			Vector2(cx + 16.0, g.y),
			Vector2(cx - 18.0, g.y + 34.0),
		])
		draw_polyline(chev, Color("#F4EFE6", 0.78) if has_next_sector() else Color("#C88A6B", 0.55), 3.5, true)

	# North & South gateway beacon pylons
	for side_y in [-r * 0.56, r * 0.56]:
		var pylon_base := Vector2(g.x + 28.0, g.y + side_y)
		var pylon := Rect2(pylon_base.x - 16.0, pylon_base.y - 44.0, 32.0, 44.0)
		draw_rect(pylon, Color("#1F232A"))
		draw_rect(pylon, Color("#F4EFE6", 0.85), false, 2.0)
		draw_circle(pylon_base + Vector2(0.0, -48.0), 10.0, Color("#C88A6B"))
		draw_circle(pylon_base + Vector2(0.0, -48.0), 5.0, Color("#F4EFE6"))

	# Stencil label beneath gateway pad
	var font: Font = ThemeDB.fallback_font
	if font != null:
		var caption: String = "SECTOR GATEWAY  >>>" if has_next_sector() else "IRON WASTES FRONTIER"
		var text_size: Vector2 = font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 22)
		draw_string(
			font,
			Vector2(g.x - text_size.x * 0.5, g.y + r * 0.62 + 34.0),
			caption,
			HORIZONTAL_ALIGNMENT_LEFT,
			-1,
			22,
			Color("#F4EFE6", 0.92)
		)


func _close_polyline(pts: PackedVector2Array) -> PackedVector2Array:
	var closed := PackedVector2Array(pts)
	if not pts.is_empty():
		closed.append(pts[0])
	return closed


func _read_json_dict(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		push_warning("TimberForestGround: missing config at %s, using defaults." % path)
		return {}

	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_warning("TimberForestGround: unable to open %s, using defaults." % path)
		return {}

	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		return parsed as Dictionary

	push_warning("TimberForestGround: invalid JSON in %s, using defaults." % path)
	return {}
