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
var _vein_obs: Array[int] = []
var _rock_nodes: Dictionary = {}
var _bushes: Array[Dictionary] = []
var _bush_props: Array[TerrainProp] = []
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
var active_biome_id: String = "timber_forest"
var _world_props: Array[Dictionary] = []
var _ground_decals: Array[Dictionary] = []


func set_biome(biome_id: String) -> void:
	var clean_id: String = biome_id.strip_edges().to_lower()
	if clean_id == "":
		return
	if active_biome_id != clean_id:
		active_biome_id = clean_id
		queue_redraw()


func _is_known_biome_id(candidate: String) -> bool:
	return candidate in [
		"timber_forest",
		"cinder_ridge",
		"iron_wastes",
		"silver_peaks",
		"ash_desert",
		"glacial_ridge",
	]


func _get_biome_tree_sprite_id() -> String:
	match active_biome_id:
		"cinder_ridge", "iron_wastes":
			return "tree_dead_charred"
		"silver_peaks", "glacial_ridge":
			return "tree_snow_pine"
		"ash_desert":
			return "cactus_cluster"
		_:
			return "pine_tree"


func _get_biome_ground_tile_id() -> String:
	match active_biome_id:
		"cinder_ridge", "iron_wastes":
			return "terrain_ash"
		"silver_peaks", "glacial_ridge":
			return "terrain_snow"
		"ash_desert":
			return "terrain_desert"
		_:
			return "terrain_grass"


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
	_vein_obs.clear()
	for rk in _rock_nodes.keys():
		var rinfo: Dictionary = _rock_nodes[rk] as Dictionary
		var rprop: Variant = rinfo.get("prop", null)
		if rprop is TerrainProp and is_instance_valid(rprop):
			(rprop as TerrainProp).queue_free()
	_rock_nodes.clear()
	for bp in _bush_props:
		if is_instance_valid(bp):
			bp.queue_free()
	_bush_props.clear()
	for wp in _world_props:
		var wp_node: Variant = wp.get("prop", null)
		if wp_node is TerrainProp and is_instance_valid(wp_node):
			(wp_node as TerrainProp).queue_free()
	_world_props.clear()
	_ground_decals.clear()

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
		var biome_hint: String = str(sec_cfg.get("biome_id", sec_cfg.get("id", ""))).to_lower()
		if _is_known_biome_id(biome_hint):
			active_biome_id = biome_hint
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

	TerrainPhysics.clear()
	TerrainPhysics.set_ground(self)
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

	var tree_sid: String = _get_biome_tree_sprite_id()
	for spawn_info in _tree_spawns:
		var cluster := ForestTreeCluster.new()
		cluster.position = spawn_info["position"]
		ysort_parent.add_child(cluster)
		cluster.setup(spawn_info["trees"], _forest_colors, lumber_per_tree, _harvest_colors, tree_sid)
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
		var vk: Dictionary = TerrainPhysics.get_kind_cfg("vein")
		var oid: int = TerrainPhysics.register("vein", vein.global_position, float(vk.get("rx", 44.0)), float(vk.get("ry", 24.0)))
		vein.obstacle_id = oid
		_vein_obs.append(oid)

	_spawn_rock_props(ysort_parent)
	_spawn_bush_props(ysort_parent)
	_spawn_world_props(ysort_parent)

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


func _spawn_world_props(ysort_parent: Node2D) -> void:
	if ysort_parent == null:
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = rng_seed + current_sector_index * 137 + active_biome_id.hash()

	# Helper closure-like local array to add prop entries
	var add_prop := func(local_pos: Vector2, sid: String, p_kind: String, scale_f: float, rad: float, dmg: float, cd: float, is_flat: bool, pad: float) -> void:
		var prop := TerrainProp.new()
		prop.position = local_pos
		ysort_parent.add_child(prop)
		prop.setup_custom_prop(sid, scale_f, p_kind, rng.randi() % 1000, 120.0)
		_world_props.append({
			"prop": prop,
			"sprite_id": sid,
			"kind": p_kind,
			"pos": prop.global_position,
			"radius": rad,
			"damage": dmg,
			"cooldown": cd,
			"timer": 0.0,
			"triggered": false,
			"is_flat": is_flat,
			"half_w_pad": pad,
		})

	# 1. Bridges & Signal Beacons on highway/gateway
	var bridge_sid: String = "bridge_stone_arch" if active_biome_id in ["timber_forest", "silver_peaks"] else "bridge_iron_plank"
	add_prop.call(Vector2(180.0, 0.0), bridge_sid, "decor", 0.92, 0.0, 0.0, 0.0, true, 120.0)
	add_prop.call(Vector2(760.0, 0.0), "bridge_iron_plank", "decor", 0.9, 0.0, 0.0, 0.0, true, 120.0)
	add_prop.call(gateway_local_pos + Vector2(-95.0, -145.0), "prop_signal_beacon", "decor", 0.92, 0.0, 0.0, 0.0, false, 60.0)
	add_prop.call(gateway_local_pos + Vector2(-95.0, 145.0), "prop_signal_beacon", "decor", 0.92, 0.0, 0.0, 0.0, false, 60.0)

	# 2. Biome-specific outcrops & environmental landmarks
	if active_biome_id in ["glacial_ridge", "silver_peaks"]:
		for _i in range(5):
			var p := Vector2(rng.randf_range(-1650.0, 1550.0), rng.randf_range(-1050.0, 1050.0))
			if not _is_inside_clearing(p):
				add_prop.call(p, "ice_crystal_outcrop", "decor", rng.randf_range(0.82, 1.15), 0.0, 0.0, 0.0, false, 90.0)
	elif active_biome_id == "ash_desert":
		for _i in range(6):
			var p := Vector2(rng.randf_range(-1650.0, 1550.0), rng.randf_range(-1050.0, 1050.0))
			if not _is_inside_clearing(p):
				add_prop.call(p, "cactus_cluster", "decor", rng.randf_range(0.85, 1.15), 0.0, 0.0, 0.0, false, 80.0)

	# 3. Battlefield wrecks, broken rails & fortification debris
	var decor_pool: Array[String] = [
		"wreck_supply_wagon",
		"track_broken_rail",
		"salvage_scrap_pile",
		"debris_sandbags",
		"debris_sandbag_wall",
		"debris_oil_drum",
		"debris_charred_log",
		"debris_barbed_wire",
	]
	var placed_decor: int = 0
	var attempts: int = 0
	while placed_decor < 12 and attempts < 80:
		attempts += 1
		var dp := Vector2(rng.randf_range(-1550.0, 1480.0), rng.randf_range(-980.0, 980.0))
		if _is_inside_clearing(dp) or dp.distance_to(gateway_local_pos) < gateway_clearing_radius or _is_in_outpost_clearing(dp):
			continue
		var d_sid: String = decor_pool[placed_decor % decor_pool.size()]
		var flat_flag: bool = d_sid in ["track_broken_rail", "debris_barbed_wire"]
		add_prop.call(dp, d_sid, "decor", rng.randf_range(0.82, 1.05), 0.0, 0.0, 0.0, flat_flag, 85.0)
		placed_decor += 1

	# 4. Interactive battlefield hazards (mines, spikes, barbed wire, acid pools)
	var haz_specs: Array[Dictionary] = [
		{ "sid": "hazard_mine_cluster", "kind": "mine", "rad": 38.0, "dmg": 48.0, "cd": 0.0, "flat": true, "count": 4 },
		{ "sid": "hazard_spikes", "kind": "spikes", "rad": 36.0, "dmg": 14.0, "cd": 1.0, "flat": true, "count": 4 },
		{ "sid": "hazard_barbed_fence", "kind": "barbed_fence", "rad": 40.0, "dmg": 10.0, "cd": 1.0, "flat": false, "count": 3 },
		{ "sid": "hazard_acid_pool", "kind": "acid_pool", "rad": 48.0, "dmg": 12.0, "cd": 0.85, "flat": true, "count": 5 if active_biome_id in ["cinder_ridge", "iron_wastes"] else 2 },
	]
	for spec in haz_specs:
		var count: int = int(spec["count"])
		var placed_h: int = 0
		var h_att: int = 0
		while placed_h < count and h_att < 48:
			h_att += 1
			var hp_pos := Vector2(rng.randf_range(-1480.0, 1420.0), rng.randf_range(-940.0, 940.0))
			if _is_inside_clearing(hp_pos) or hp_pos.distance_to(gateway_local_pos) < gateway_clearing_radius or _is_in_outpost_clearing(hp_pos):
				continue
			if hp_pos.distance_to(sector_spawn_pos) < 340.0:
				continue
			add_prop.call(
				hp_pos,
				str(spec["sid"]),
				str(spec["kind"]),
				rng.randf_range(0.85, 1.05),
				float(spec["rad"]),
				float(spec["dmg"]),
				float(spec["cd"]),
				bool(spec["flat"]),
				75.0
			)
			placed_h += 1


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
		"terrain": _serialize_terrain_damage(),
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

	var terrain_raw: Variant = data.get("terrain", {})
	_restore_terrain_damage(terrain_raw as Dictionary if terrain_raw is Dictionary else {})
	refresh_vein_solids()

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


func is_open_ground(
	world_pos: Vector2,
	tree_clearance: float = 68.0,
	leg_spread: float = 140.0,
	leg_drop: float = 155.0,
	foot_offsets: Array[Vector2] = []
) -> bool:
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

	var ti_cfg: Dictionary = TerrainPhysics.get_section("titan")
	var crush_on: bool = bool(ti_cfg.get("crush_enabled", true))

	# When Titan legs can crush groves, trees no longer reject tap targets (legacy clearance only if crush is off)
	if not crush_on:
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

	# Boulders, cliffs and ore/coal veins are solid under the Titan's four feet
	if bool(ti_cfg.get("tap_target_rejects_solids", true)):
		if is_blocked_by_terrain_solid(world_pos, leg_spread, leg_drop, foot_offsets):
			return false

	return true


## True when the Titan's feet at `world_pos` would overlap a solid boulder, cliff or vein (used for UI feedback).
func is_blocked_by_terrain_solid(
	world_pos: Vector2,
	leg_spread: float = 140.0,
	leg_drop: float = 155.0,
	foot_offsets: Array[Vector2] = []
) -> bool:
	refresh_vein_solids()
	if not foot_offsets.is_empty():
		var ti_cfg: Dictionary = TerrainPhysics.get_section("titan")
		var foot_rx: float = float(ti_cfg.get("foot_collision_rx", 34.0))
		var foot_ry: float = float(ti_cfg.get("foot_collision_ry", 18.0))
		var feet: Array[Vector2] = []
		for off in foot_offsets:
			feet.append(world_pos + off)
		return TerrainPhysics.titan_blocker_at_feet(feet, foot_rx, foot_ry) >= 0
	return TerrainPhysics.is_titan_blocked(world_pos, leg_spread, leg_drop)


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
				"height_tier": 0,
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
				"height_tier": int(TerrainPhysics.get_section("elevation").get("highland_tier", 1)),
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
				"height_tier": 0,
			}

	return {
		"type": "normal",
		"label": "",
		"speed_mult": 1.0,
		"ranged_range_bonus": 0.0,
		"ranged_dmg_bonus": 0.0,
		"height_tier": 0,
	}


func record_mud_footprint(world_pos: Vector2) -> void:
	var local_pos: Vector2 = to_local(world_pos)
	_mud_tracks.append({ "pos": local_pos, "radius": randf_range(12.0, 20.0) })
	if _mud_tracks.size() > 48:
		_mud_tracks.remove_at(0)
	queue_redraw()


func record_ground_decal(world_pos: Vector2, kind: String, scale_f: float = 1.0, angle_rad: float = 0.0) -> void:
	var local_pos: Vector2 = to_local(world_pos)
	_ground_decals.append({
		"pos": local_pos,
		"kind": kind,
		"scale": scale_f,
		"angle": angle_rad,
	})
	if _ground_decals.size() > 64:
		_ground_decals.remove_at(0)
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
			"pos": pos,
			"rx": rx,
			"ry": ry,
			"seed": int(pos.x * 7.0 + pos.y * 13.0),
			"suppressed": false,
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

	_suppress_blocked_landmarks()
	_generate_bushes()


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

	# Staggered isometric diamond biome tiles over base terrain
	var ground_tile_id: String = _get_biome_ground_tile_id()
	var tile_tex: Texture2D = SpriteAtlasHelper.get_sprite_texture(ground_tile_id)
	if tile_tex != null:
		var tw: float = 480.0
		var th: float = 240.0
		var cols: int = int(ceil(map_width / tw)) + 2
		var rows: int = int(ceil(map_height / (th * 0.5))) + 2
		var start_x: float = -half_w - tw * 0.5
		var start_y: float = -half_h - th * 0.5
		for r in range(rows):
			var row_off: float = (tw * 0.5) if (r % 2 == 1) else 0.0
			var ty: float = start_y + float(r) * (th * 0.5)
			for c in range(cols):
				var tx: float = start_x + float(c) * tw + row_off
				draw_texture_rect(tile_tex, Rect2(tx, ty, tw, th), false, Color(1.0, 1.0, 1.0, 0.34))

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

	# Persistent craters, scorch marks & Titan tank-track impressions
	for dec in _ground_decals:
		var d_pos: Vector2 = dec["pos"] as Vector2
		var d_kind: String = str(dec["kind"])
		var d_scale: float = float(dec.get("scale", 1.0))
		var d_ang: float = float(dec.get("angle", 0.0))
		if not SpriteAtlasHelper.draw_sprite_rotated(self, d_kind, d_pos, d_ang, d_scale, Color(1.0, 1.0, 1.0, 0.78)):
			draw_circle(d_pos, 18.0 * d_scale, Color("#141518", 0.55))

	# Scrap piles for Cinder Ridge / Iron Wastes
	for s_idx in range(_scrap_landmarks.size()):
		var scrap: Dictionary = _scrap_landmarks[s_idx]
		var p: Vector2 = scrap["pos"] as Vector2
		if SpriteAtlasHelper.draw_sprite(self, "salvage_scrap_pile", p, 1.0, Color.WHITE, s_idx):
			continue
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
	var mud_tex: Texture2D = SpriteAtlasHelper.get_sprite_texture("terrain_mud")
	for mz in _mud_zones:
		var poly: PackedVector2Array = mz["poly"] as PackedVector2Array
		var c: Vector2 = mz["center"] as Vector2
		if mud_tex != null:
			var m_rx: float = maxf(1.0, float(mz.get("rx", 180.0)))
			var m_ry: float = maxf(1.0, float(mz.get("ry", 100.0)))
			draw_texture_rect(mud_tex, Rect2(c - Vector2(m_rx, m_ry), Vector2(m_rx * 2.0, m_ry * 2.0)), false)
		else:
			draw_colored_polygon(poly, Color("#4D3E2E", 0.88))
			draw_polyline(_close_polyline(poly), Color("#261D14", 0.72), 2.4, true)
			draw_arc(c + Vector2(-24.0, -8.0), 32.0, 0.2, 2.5, 12, Color("#3B2E22", 0.55), 2.0, true)
			draw_arc(c + Vector2(36.0, 14.0), 26.0, 3.2, 5.4, 12, Color("#3B2E22", 0.55), 2.0, true)
		SpriteAtlasHelper.draw_sprite(self, "water_puddle_muddy", c + Vector2(-34.0, 12.0), 0.82, Color(1.0, 1.0, 1.0, 0.85))
		SpriteAtlasHelper.draw_sprite(self, "water_puddle_muddy", c + Vector2(46.0, -14.0), 0.72, Color(1.0, 1.0, 1.0, 0.8))
		if font != null:
			draw_string(font, c + Vector2(-72.0, 6.0), "MUD BOG (-30% SPD)", HORIZONTAL_ALIGNMENT_CENTER, 144.0, 11, Color("#F4EFE6", 0.82))

	# 2. Muddy footstep / hydraulic leg trails left by marching Titan & troops
	for trk in _mud_tracks:
		var tp: Vector2 = trk["pos"] as Vector2
		var r: float = float(trk["radius"])
		draw_circle(tp, r, Color("#3B2D1F", 0.62))
		draw_arc(tp, r, 0.0, TAU, 10, Color("#241B12", 0.45), 1.5, true)

	# 3. Highland Ridge / Rocky Mesas (sunlit 2.5D sandstone plateaus with dark ink cliff rims)
	var high_tex: Texture2D = SpriteAtlasHelper.get_sprite_texture("terrain_highland")
	for hz in _highland_zones:
		var outer: PackedVector2Array = hz["outer"] as PackedVector2Array
		var inner: PackedVector2Array = hz["inner"] as PackedVector2Array
		var c: Vector2 = hz["center"] as Vector2
		if high_tex != null:
			var h_rx: float = maxf(1.0, float(hz.get("rx", 160.0)))
			var h_ry: float = maxf(1.0, float(hz.get("ry", 88.0)))
			draw_texture_rect(high_tex, Rect2(c - Vector2(h_rx, h_ry + 10.0), Vector2(h_rx * 2.0, h_ry * 2.0 + 10.0)), false)
		else:
			draw_colored_polygon(outer, Color("#574636", 0.96))
			draw_polyline(_close_polyline(outer), Color("#1C1610", 0.88), 2.8, true)
			draw_colored_polygon(inner, Color("#8E785F", 0.98))
			draw_polyline(_close_polyline(inner), Color("#241C14", 0.85), 2.2, true)
		if font != null:
			draw_string(font, c + Vector2(-84.0, -4.0), "HIGHLAND (+25% RNG)", HORIZONTAL_ALIGNMENT_CENTER, 168.0, 11, Color("#141518", 0.85))

	# 4. Stone Road (+15% Titan march speed cobbled highway)
	var road_tex: Texture2D = SpriteAtlasHelper.get_sprite_texture("terrain_stone_road")
	for seg in _stone_road_segments:
		var a: Vector2 = seg["a"] as Vector2
		var b: Vector2 = seg["b"] as Vector2
		var hw: float = float(seg["half_w"])
		var d_vec: Vector2 = b - a
		var d_len: float = d_vec.length()
		if d_len < 10.0:
			continue
		if road_tex != null:
			draw_set_transform(a, d_vec.angle(), Vector2.ONE)
			draw_texture_rect(road_tex, Rect2(0.0, -hw, d_len, hw * 2.0), true)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		else:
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


# ---------------------------------------------------------------------------
# Interactive terrain: Y-sorted boulders/cliffs, walk-through bushes, crush & damage
# ---------------------------------------------------------------------------

func _point_in_ellipse(p: Vector2, c: Vector2, rx: float, ry: float) -> bool:
	var dx: float = (p.x - c.x) / maxf(1.0, rx)
	var dy: float = (p.y - c.y) / maxf(1.0, ry)
	return dx * dx + dy * dy < 1.0


## Hides landmarks that would sit on the Titan staging clearing, 4-foot stance, or smother trees/veins (keeps RNG deterministic).
func _suppress_blocked_landmarks() -> void:
	var cls: Dictionary = TerrainPhysics.get_section("landmark_classification")
	var fs: float = float(cls.get("footprint_scale", 0.86))
	var margin: float = float(cls.get("suppress_near_spawns_px", 70.0))
	var in_clearing: bool = bool(cls.get("suppress_in_titan_clearing", true))
	for lm in _landmarks:
		var c: Vector2 = lm["pos"] as Vector2
		var rx: float = float(lm["rx"]) * fs + margin
		var ry: float = float(lm["ry"]) * fs + margin * 0.5
		var hide_it: bool = false
		if in_clearing:
			var nx: float = c.x / (clearing_radius_x + rx * 0.6)
			var ny: float = c.y / (clearing_radius_y + ry * 0.6)
			if (nx * nx + ny * ny) < 1.0:
				hide_it = true
			elif (
				c.x >= sector_spawn_pos.x - 740.0 - rx
				and c.x <= sector_spawn_pos.x + 740.0 + rx
				and c.y >= sector_spawn_pos.y - 160.0 - ry
				and c.y <= sector_spawn_pos.y + 460.0 + ry
			):
				hide_it = true
		if not hide_it:
			for spawn in _tree_spawns:
				if _point_in_ellipse(spawn["position"] as Vector2, c, rx, ry):
					hide_it = true
					break
		if not hide_it:
			for v_spawn in _vein_spawns:
				if _point_in_ellipse(v_spawn["position"] as Vector2, c, rx, ry):
					hide_it = true
					break
		lm["suppressed"] = hide_it


func _generate_bushes() -> void:
	_bushes.clear()
	var bc: Dictionary = TerrainPhysics.get_kind_cfg("bush")
	var count: int = maxi(0, int(bc.get("count_per_sector", 96)))
	var spacing: float = maxf(10.0, float(bc.get("min_spacing_px", 70.0)))
	var rng := RandomNumberGenerator.new()
	rng.seed = rng_seed + int(bc.get("seed_offset", 991))
	var half_w: float = map_width * 0.45
	var half_h: float = map_height * 0.44
	var attempts: int = 0
	while _bushes.size() < count and attempts < count * 6:
		attempts += 1
		var cand := Vector2(rng.randf_range(-half_w, half_w), rng.randf_range(-half_h, half_h))
		var sc: float = rng.randf_range(0.8, 1.3)
		var sd: int = rng.randi() % 1000
		if _is_inside_clearing(cand) or cand.distance_to(gateway_local_pos) < gateway_clearing_radius or _is_in_outpost_clearing(cand):
			continue
		var blocked: bool = false
		for lm in _landmarks:
			if bool(lm["suppressed"]):
				continue
			if _point_in_ellipse(cand, lm["pos"] as Vector2, float(lm["rx"]) + 20.0, float(lm["ry"]) + 14.0):
				blocked = true
				break
		if blocked:
			continue
		for other in _bushes:
			if cand.distance_squared_to(other["pos"] as Vector2) < spacing * spacing:
				blocked = true
				break
		if blocked:
			continue
		_bushes.append({ "pos": cand, "scale": sc, "crushed": false, "seed": sd })


func _spawn_rock_props(ysort_parent: Node2D) -> void:
	if ysort_parent == null:
		return
	var cls: Dictionary = TerrainPhysics.get_section("landmark_classification")
	var fs: float = float(cls.get("footprint_scale", 0.86))
	var cliff_min: float = float(cls.get("cliff_min_rx", 96.0))
	for i in range(_landmarks.size()):
		var lm: Dictionary = _landmarks[i]
		if bool(lm.get("suppressed", false)):
			continue
		var rx: float = float(lm["rx"])
		var ry: float = float(lm["ry"])
		var rock_kind: String = "cliff" if rx >= cliff_min else "rock"
		var kc: Dictionary = TerrainPhysics.get_kind_cfg(rock_kind)
		var hp_val: float = maxf(1.0, float(kc.get("hp_base", 60.0)) + rx * float(kc.get("hp_per_rx", 1.25)))
		var top_h: float = maxf(float(kc.get("top_height_min", 8.0)), ry * float(kc.get("top_height_per_ry", 0.55)))
		var fill: Color = _landmark_fill if rock_kind == "rock" else _landmark_fill.darkened(0.08)
		var prop := TerrainProp.new()
		prop.position = lm["pos"] as Vector2
		ysort_parent.add_child(prop)
		prop.setup_rock(rock_kind, rx * fs, rx, ry, fill, Color("#1D1712"), top_h, hp_val, int(lm.get("seed", i)))
		var oid: int = TerrainPhysics.register(rock_kind, prop.global_position, rx * fs, ry * fs)
		prop.obstacle_id = oid
		_rock_nodes[i] = {
			"prop": prop,
			"obs": oid,
			"kind": rock_kind,
			"hp": hp_val,
			"max_hp": hp_val,
			"rx": rx * fs,
			"ry": ry * fs,
			"pos": prop.global_position,
			"destroyed": false,
		}


func _spawn_bush_props(ysort_parent: Node2D) -> void:
	if ysort_parent == null:
		return
	for i in range(_bushes.size()):
		var b: Dictionary = _bushes[i]
		var prop := TerrainProp.new()
		prop.position = b["pos"] as Vector2
		ysort_parent.add_child(prop)
		prop.setup_bush(float(b["scale"]), _forest_colors, int(b["seed"]))
		if bool(b["crushed"]):
			prop.set_state("flat")
		_bush_props.append(prop)


func _compute_prop_z(
	prop_pos: Vector2,
	half_w_pad: float,
	player_split_y: float,
	behind_z: int,
	front_z: int,
	enemy_titan: EnemyTitan
) -> int:
	var z: int = front_z if prop_pos.y > player_split_y else behind_z
	if z == front_z and enemy_titan != null and is_instance_valid(enemy_titan):
		if absf(prop_pos.x - enemy_titan.global_position.x) < enemy_titan.hull_half_width + half_w_pad and prop_pos.y <= enemy_titan.get_ysort_line_y():
			z = behind_z
	return z


func sync_prop_depth_bands(player_split_y: float, behind_z: int, front_z: int, enemy_titan: EnemyTitan = null) -> void:
	for cluster in _tree_clusters:
		if is_instance_valid(cluster):
			cluster.sync_depth_bands(player_split_y, behind_z, front_z, enemy_titan)
	for prop in _bush_props:
		if is_instance_valid(prop):
			var bz: int = _compute_prop_z(prop.global_position, 120.0, player_split_y, behind_z, front_z, enemy_titan)
			if prop.z_index != bz:
				prop.z_index = bz
	for key in _rock_nodes.keys():
		var rinfo: Dictionary = _rock_nodes[key] as Dictionary
		var rprop_raw: Variant = rinfo.get("prop", null)
		if rprop_raw is TerrainProp and is_instance_valid(rprop_raw):
			var rprop: TerrainProp = rprop_raw as TerrainProp
			var rz: int = _compute_prop_z(rprop.global_position, 180.0, player_split_y, behind_z, front_z, enemy_titan)
			if rprop.z_index != rz:
				rprop.z_index = rz
	for vein in _vein_nodes:
		if is_instance_valid(vein):
			var vz: int = _compute_prop_z(vein.global_position, 140.0, player_split_y, behind_z, front_z, enemy_titan)
			if vein.z_index != vz:
				vein.z_index = vz
	for wp in _world_props:
		var wp_raw: Variant = wp.get("prop", null)
		if wp_raw is TerrainProp and is_instance_valid(wp_raw):
			var wprop: TerrainProp = wp_raw as TerrainProp
			var wz: int = (behind_z - 1) if bool(wp.get("is_flat", false)) else _compute_prop_z(wprop.global_position, float(wp.get("half_w_pad", 85.0)), player_split_y, behind_z, front_z, enemy_titan)
			if wprop.z_index != wz:
				wprop.z_index = wz
	if _active_outpost != null and is_instance_valid(_active_outpost):
		var oz: int = _compute_prop_z(_active_outpost.global_position, 220.0, player_split_y, behind_z, front_z, enemy_titan)
		if _active_outpost.z_index != oz:
			_active_outpost.z_index = oz
	if _active_fortress != null and is_instance_valid(_active_fortress):
		var fz: int = _compute_prop_z(_active_fortress.global_position, 260.0, player_split_y, behind_z, front_z, enemy_titan)
		if _active_fortress.z_index != fz:
			_active_fortress.z_index = fz


func tick_world_hazards(delta: float, units: Array, vfx: CombatVfxLayer) -> void:
	for wp in _world_props:
		var kind: String = str(wp.get("kind", "decor"))
		if kind == "decor":
			continue
		if bool(wp.get("triggered", false)):
			continue
		var t_rem: float = maxf(0.0, float(wp.get("timer", 0.0)) - delta)
		wp["timer"] = t_rem
		if t_rem > 0.0:
			continue
		var h_pos: Vector2 = wp["pos"] as Vector2
		var h_rad: float = maxf(16.0, float(wp.get("radius", 36.0)))
		var h_rad_sq: float = h_rad * h_rad
		var dmg: int = maxi(1, int(round(float(wp.get("damage", 12.0)))))
		var cd: float = maxf(0.25, float(wp.get("cooldown", 1.0)))
		var hit_any: bool = false
		for u in units:
			if u == null or not is_instance_valid(u):
				continue
			if bool(u.get("is_dead")):
				continue
			if u.has_method("is_airborne") and bool(u.is_airborne()):
				continue
			var u_pos: Vector2 = (u as Node2D).global_position
			if u_pos.distance_squared_to(h_pos) > h_rad_sq:
				continue
			if u.has_method("take_damage"):
				u.take_damage(dmg, vfx)
			hit_any = true
			if kind != "mine":
				break
		if not hit_any:
			continue
		var wp_raw: Variant = wp.get("prop", null)
		if kind == "mine":
			wp["triggered"] = true
			if wp_raw is TerrainProp and is_instance_valid(wp_raw):
				(wp_raw as TerrainProp).set_state("triggered")
				(wp_raw as TerrainProp).flash_hit()
			if vfx != null and is_instance_valid(vfx):
				if vfx.has_method("spawn_explosion"):
					vfx.spawn_explosion(h_pos, 0.95)
				vfx.spawn_debris_burst(h_pos, 10, Color("#C88A6B"), Color("#F4EFE6"))
			record_ground_decal(h_pos, "ground_blast_crater", 0.9)
			AudioManager.play_sfx("hazard_mine_blast", 1.0)
		elif kind == "acid_pool":
			wp["timer"] = cd
			if vfx != null and is_instance_valid(vfx):
				if vfx.has_method("spawn_impact_splatter"):
					vfx.spawn_impact_splatter(h_pos + Vector2(0.0, -8.0), 0.72)
			AudioManager.play_sfx("hazard_acid_sizzle", 0.85)
		else:
			wp["timer"] = cd
			if wp_raw is TerrainProp and is_instance_valid(wp_raw):
				(wp_raw as TerrainProp).flash_hit()
			AudioManager.play_sfx("hazard_spike_hit", 0.85)


func refresh_vein_solids() -> void:
	for i in range(mini(_vein_nodes.size(), _vein_obs.size())):
		var v: ResourceVeinNode = _vein_nodes[i]
		TerrainPhysics.set_alive(_vein_obs[i], is_instance_valid(v) and v.is_harvestable())


func get_height_tier_at(world_pos: Vector2) -> int:
	return int(get_terrain_info_at(world_pos).get("height_tier", 0))


## Titan legs & hull sweep through the forest: fells trees (returns a share of their lumber) and flattens bushes.
## Returns { lumber:int, trees:int, bushes:int, events:Array[{kind,pos}] }.
func crush_terrain_under(
	world_points: Array[Vector2],
	radius: float,
	foot_ry: float = -1.0,
	hull_center: Vector2 = Vector2.ZERO,
	hull_rx: float = 0.0,
	hull_ry: float = 0.0
) -> Dictionary:
	var ti_cfg: Dictionary = TerrainPhysics.get_section("titan")
	var ratio: float = clampf(float(ti_cfg.get("crush_lumber_ratio", 0.35)), 0.0, 1.0)
	var f_rx: float = maxf(10.0, radius)
	var f_ry: float = foot_ry if foot_ry > 0.0 else (radius * 0.5)
	var has_hull: bool = hull_rx > 0.0 and hull_ry > 0.0
	var lumber_total: int = 0
	var trees_crushed: int = 0
	var bushes_crushed: int = 0
	var events: Array = []
	var near_r: float = maxf(f_rx, hull_rx) + 160.0
	var near_sq: float = near_r * near_r

	for cluster in _tree_clusters:
		if not is_instance_valid(cluster) or not cluster.has_harvestable_trees():
			continue
		var cpos: Vector2 = cluster.global_position
		var near: bool = has_hull and hull_center.distance_squared_to(cpos) <= near_sq
		if not near:
			for pt in world_points:
				if pt.distance_squared_to(cpos) <= near_sq:
					near = true
					break
		if not near:
			continue
		for idx in range(cluster.get_tree_count()):
			if not cluster.is_tree_harvestable(idx):
				continue
			var tp: Vector2 = cluster.get_tree_world_pos(idx)
			var tfp: Vector2 = cluster.get_tree_footprint(idx)
			var hit: bool = false
			for pt in world_points:
				var dx: float = (tp.x - pt.x) / (f_rx + tfp.x)
				var dy: float = (tp.y - pt.y) / (f_ry + tfp.y)
				if dx * dx + dy * dy <= 1.0:
					hit = true
					break
			if not hit and has_hull:
				var hdx: float = (tp.x - hull_center.x) / (hull_rx + tfp.x)
				var hdy: float = (tp.y - hull_center.y) / (hull_ry + tfp.y)
				hit = (hdx * hdx + hdy * hdy) <= 1.0
			if hit:
				var taken: int = cluster.fell_tree(idx)
				lumber_total += int(round(float(taken) * ratio))
				trees_crushed += 1
				events.append({ "kind": "tree", "pos": tp })

	var bc: Dictionary = TerrainPhysics.get_kind_cfg("bush")
	var b_base_rx: float = float(bc.get("rx", 20.0))
	var b_base_ry: float = float(bc.get("ry", 10.0))
	var crush_scale: float = float(bc.get("crush_radius_scale", 1.0))
	for i in range(_bushes.size()):
		var b: Dictionary = _bushes[i]
		if bool(b["crushed"]):
			continue
		var bp: Vector2 = to_global(b["pos"] as Vector2)
		var bs: float = float(b["scale"])
		var b_rx: float = b_base_rx * bs * crush_scale
		var b_ry: float = b_base_ry * bs * crush_scale
		var b_hit: bool = false
		for pt in world_points:
			var bdx: float = (bp.x - pt.x) / (f_rx + b_rx)
			var bdy: float = (bp.y - pt.y) / (f_ry + b_ry)
			if bdx * bdx + bdy * bdy <= 1.0:
				b_hit = true
				break
		if not b_hit and has_hull:
			var bhdx: float = (bp.x - hull_center.x) / (hull_rx + b_rx)
			var bhdy: float = (bp.y - hull_center.y) / (hull_ry + b_ry)
			b_hit = (bhdx * bhdx + bhdy * bhdy) <= 1.0
		if b_hit:
			b["crushed"] = true
			bushes_crushed += 1
			if i < _bush_props.size() and is_instance_valid(_bush_props[i]):
				_bush_props[i].set_state("flat")
			events.append({ "kind": "bush", "pos": bp })

	if trees_crushed > 0:
		AudioManager.play_sfx("tree_fall", 0.9)
		AudioManager.play_sfx("terrain_crush", 0.78)
	elif bushes_crushed > 0:
		AudioManager.play_sfx("bush_rustle", 0.75)

	refresh_vein_solids()
	return { "lumber": lumber_total, "trees": trees_crushed, "bushes": bushes_crushed, "events": events }


## Physical damage in a ground ellipse (Titan ram / Stomp). Boulders and trees break and drop resources;
## cliffs are indestructible. Returns { drops:{ore,coal,lumber}, events:Array[{kind,pos}], broken:int }.
func damage_terrain_at(world_pos: Vector2, radius: float, dmg: float, _source: String = "") -> Dictionary:
	var drops: Dictionary = { "ore": 0, "coal": 0, "lumber": 0 }
	var events: Array = []
	var broken: int = 0
	var played_cliff: bool = false
	var played_rock_hit: bool = false
	var played_tree_fall: bool = false
	for key in _rock_nodes.keys():
		var info: Dictionary = _rock_nodes[key] as Dictionary
		if bool(info["destroyed"]):
			continue
		var c: Vector2 = info["pos"] as Vector2
		var irx: float = float(info["rx"]) + radius
		var iry: float = float(info["ry"]) + radius * 0.5
		var nx: float = (world_pos.x - c.x) / irx
		var ny: float = (world_pos.y - c.y) / iry
		if nx * nx + ny * ny >= 1.0:
			continue
		if str(info["kind"]) == "cliff":
			events.append({ "kind": "cliff_hit", "pos": c })
			if not played_cliff:
				AudioManager.play_sfx("cliff_thud", 0.85)
				played_cliff = true
			continue
		info["hp"] = float(info["hp"]) - dmg
		var prop_raw: Variant = info.get("prop", null)
		if prop_raw is TerrainProp and is_instance_valid(prop_raw):
			(prop_raw as TerrainProp).set_hp(float(info["hp"]))
			(prop_raw as TerrainProp).flash_hit()
		if float(info["hp"]) <= 0.0:
			_break_rock(int(key), drops, events)
			broken += 1
		else:
			events.append({ "kind": "rock_hit", "pos": c })
			if not played_rock_hit:
				AudioManager.play_sfx("rock_hit", 0.8)
				played_rock_hit = true

	var ratio: float = clampf(float(TerrainPhysics.get_section("titan").get("crush_lumber_ratio", 0.35)), 0.0, 1.0)
	var near_sq: float = (radius + 150.0) * (radius + 150.0)
	for cluster in _tree_clusters:
		if not is_instance_valid(cluster) or not cluster.has_harvestable_trees():
			continue
		if world_pos.distance_squared_to(cluster.global_position) > near_sq:
			continue
		for idx in range(cluster.get_tree_count()):
			if not cluster.is_tree_harvestable(idx):
				continue
			var tp: Vector2 = cluster.get_tree_world_pos(idx)
			var dx: float = (tp.x - world_pos.x) / (radius + 10.0)
			var dy: float = (tp.y - world_pos.y) / ((radius + 10.0) * 0.5)
			if dx * dx + dy * dy <= 1.0:
				var got: int = cluster.damage_tree(idx, dmg)
				if got > 0:
					drops["lumber"] = int(drops["lumber"]) + int(round(float(got) * ratio))
					events.append({ "kind": "tree", "pos": tp })
					if not played_tree_fall:
						AudioManager.play_sfx("tree_fall", 0.85)
						played_tree_fall = true
	return { "drops": drops, "events": events, "broken": broken }


func _break_rock(key: int, drops: Dictionary, events: Array) -> void:
	if not _rock_nodes.has(key):
		return
	var info: Dictionary = _rock_nodes[key] as Dictionary
	info["destroyed"] = true
	info["hp"] = 0.0
	var prop_raw: Variant = info.get("prop", null)
	if prop_raw is TerrainProp and is_instance_valid(prop_raw):
		(prop_raw as TerrainProp).set_hp(0.0)
		(prop_raw as TerrainProp).set_state("rubble")
	TerrainPhysics.set_alive(int(info["obs"]), false)
	var rc: Dictionary = TerrainPhysics.get_kind_cfg("rock")
	var ore_amt: int = maxi(int(rc.get("ore_min", 2)), int(round(float(info["rx"]) * float(rc.get("ore_per_rx", 0.07)))))
	drops["ore"] = int(drops["ore"]) + ore_amt
	if randf() < float(rc.get("coal_drop_chance", 0.35)):
		drops["coal"] = int(drops["coal"]) + maxi(1, int(rc.get("coal_drop_amount", 4)))
	events.append({ "kind": "rock_break", "pos": info["pos"] as Vector2 })
	AudioManager.play_sfx("rock_shatter", 0.95)


func _serialize_terrain_damage() -> Dictionary:
	var rocks: Dictionary = {}
	for key in _rock_nodes.keys():
		var info: Dictionary = _rock_nodes[key] as Dictionary
		if bool(info["destroyed"]):
			rocks[str(key)] = 0
		elif float(info["hp"]) < float(info["max_hp"]) - 0.5:
			rocks[str(key)] = int(ceil(float(info["hp"])))
	var crushed: Array = []
	for i in range(_bushes.size()):
		if bool(_bushes[i]["crushed"]):
			crushed.append(i)
	return { "rocks": rocks, "bushes": crushed }


func _restore_terrain_damage(data: Dictionary) -> void:
	var rocks_raw: Variant = data.get("rocks", {})
	if rocks_raw is Dictionary:
		for k in (rocks_raw as Dictionary).keys():
			var idx: int = int(str(k))
			if not _rock_nodes.has(idx):
				continue
			var info: Dictionary = _rock_nodes[idx] as Dictionary
			var hp_left: float = float((rocks_raw as Dictionary)[k])
			var prop_raw: Variant = info.get("prop", null)
			var prop: TerrainProp = prop_raw as TerrainProp if prop_raw is TerrainProp and is_instance_valid(prop_raw) else null
			if hp_left <= 0.0 and str(info["kind"]) != "cliff":
				info["destroyed"] = true
				info["hp"] = 0.0
				TerrainPhysics.set_alive(int(info["obs"]), false)
				if prop != null:
					prop.set_hp(0.0)
					prop.set_state("rubble")
			else:
				info["hp"] = clampf(hp_left, 1.0, float(info["max_hp"]))
				if prop != null:
					prop.set_hp(float(info["hp"]))
	var bushes_raw: Variant = data.get("bushes", [])
	if bushes_raw is Array:
		for v in bushes_raw as Array:
			var bi: int = int(v)
			if bi >= 0 and bi < _bushes.size():
				_bushes[bi]["crushed"] = true
				if bi < _bush_props.size() and is_instance_valid(_bush_props[bi]):
					_bush_props[bi].set_state("flat")
	queue_redraw()
