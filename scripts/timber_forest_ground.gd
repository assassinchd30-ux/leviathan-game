class_name TimberForestGround
extends Node2D

const CONFIG_PATH: String = "res://data/world_config.json"

var map_width: float = 5400.0
var map_height: float = 3600.0
var iso_grid_step: float = 256.0
var rng_seed: int = 4207
var clearing_radius_x: float = 1160.0
var clearing_radius_y: float = 640.0
var tree_cluster_count: int = 64
var trees_per_cluster_min: int = 2
var trees_per_cluster_max: int = 5
var landmark_count: int = 28

var _forest_colors: Dictionary = {}
var _ground_base: Color = Color("#171C19")
var _ground_clearing: Color = Color("#1C211D")
var _ground_grid: Color = Color("#F4EFE6", 0.06)
var _landmark_fill: Color = Color("#222823")
var _landmark_outline: Color = Color("#C88A6B", 0.18)

var _landmarks: Array[Dictionary] = []
var _tree_spawns: Array[Dictionary] = []


func _ready() -> void:
	load_config()
	_generate_layout()
	queue_redraw()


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
	_forest_colors = colors_raw if colors_raw is Dictionary else {}
	_ground_base = Color(str(_forest_colors.get("ground_base", "#171C19")))
	_ground_clearing = Color(str(_forest_colors.get("ground_clearing", "#1C211D")))

	var grid_alpha: float = clampf(float(_forest_colors.get("ground_grid_alpha", 0.06)), 0.0, 1.0)
	_ground_grid = Color(str(_forest_colors.get("ground_grid", "#F4EFE6")), grid_alpha)
	_landmark_fill = Color(str(_forest_colors.get("landmark_fill", "#222823")))

	var lm_alpha: float = clampf(float(_forest_colors.get("landmark_outline_alpha", 0.18)), 0.0, 1.0)
	_landmark_outline = Color(str(_forest_colors.get("landmark_outline", "#C88A6B")), lm_alpha)


func spawn_tree_clusters(ysort_parent: Node2D) -> void:
	for spawn_info in _tree_spawns:
		var cluster := ForestTreeCluster.new()
		cluster.position = spawn_info["position"]
		ysort_parent.add_child(cluster)
		cluster.setup(spawn_info["trees"], _forest_colors)


func is_open_ground(world_pos: Vector2, tree_clearance: float = 68.0) -> bool:
	var local_pos: Vector2 = to_local(world_pos)
	var half_w: float = map_width * 0.5
	var half_h: float = map_height * 0.5
	if absf(local_pos.x) > half_w or absf(local_pos.y) > half_h:
		return false

	for spawn_info in _tree_spawns:
		var cluster_pos: Vector2 = spawn_info["position"]
		if local_pos.distance_squared_to(cluster_pos) > 220.0 * 220.0:
			continue
		var trees: Array = spawn_info["trees"]
		for tree in trees:
			var tree_pos: Vector2 = cluster_pos + (tree["offset"] as Vector2)
			var scale_f: float = float(tree["scale"])
			var hit_rx: float = tree_clearance * scale_f
			var hit_ry: float = hit_rx * 0.6
			var dx: float = (local_pos.x - tree_pos.x) / hit_rx
			var dy: float = (local_pos.y - tree_pos.y) / hit_ry
			if (dx * dx + dy * dy) <= 1.0:
				return false
	return true


func _generate_layout() -> void:
	_landmarks.clear()
	_tree_spawns.clear()

	var rng := RandomNumberGenerator.new()
	rng.seed = rng_seed

	var half_w: float = map_width * 0.46
	var half_h: float = map_height * 0.45

	# Deterministic ground landmarks (rocky outcrops & mossy ridges)
	for _i in range(landmark_count):
		var pos := Vector2(rng.randf_range(-half_w, half_w), rng.randf_range(-half_h, half_h))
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

	# Deterministic Y-sorted tree clusters framing the Titan clearing
	var placed: int = 0
	var attempts: int = 0
	var max_attempts: int = tree_cluster_count * 12
	while placed < tree_cluster_count and attempts < max_attempts:
		attempts += 1
		var candidate := Vector2(rng.randf_range(-half_w, half_w), rng.randf_range(-half_h, half_h))
		if _is_inside_clearing(candidate):
			continue

		var too_close: bool = false
		for existing in _tree_spawns:
			var prev_pos: Vector2 = existing["position"]
			if candidate.distance_to(prev_pos) < 170.0:
				too_close = true
				break
		if too_close:
			continue

		var count: int = rng.randi_range(trees_per_cluster_min, trees_per_cluster_max)
		var trees: Array[Dictionary] = []
		for _t in range(count):
			trees.append({
				"offset": Vector2(rng.randf_range(-58.0, 58.0), rng.randf_range(-28.0, 28.0)),
				"scale": rng.randf_range(0.78, 1.24),
			})
		trees.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return float((a["offset"] as Vector2).y) < float((b["offset"] as Vector2).y)
		)

		_tree_spawns.append({
			"position": candidate,
			"trees": trees,
		})
		placed += 1


func _is_inside_clearing(pos: Vector2) -> bool:
	var nx: float = pos.x / clearing_radius_x
	var ny: float = pos.y / clearing_radius_y
	return (nx * nx + ny * ny) < 1.0


func _draw() -> void:
	var half_w: float = map_width * 0.5
	var half_h: float = map_height * 0.5

	# Dark Timber Forest terrain base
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

	# Earthy clearing diamond beneath the Titan
	var clearing_poly := PackedVector2Array([
		Vector2(0.0, -clearing_radius_y * 0.92),
		Vector2(clearing_radius_x * 0.92, 0.0),
		Vector2(0.0, clearing_radius_y * 0.92),
		Vector2(-clearing_radius_x * 0.92, 0.0),
	])
	draw_colored_polygon(clearing_poly, _ground_clearing)
	draw_polyline(_close_polyline(clearing_poly), _landmark_outline, 1.5, true)

	# Ground landmarks (rocky outcrops & mossy contours)
	for lm in _landmarks:
		draw_colored_polygon(lm["polygon"], _landmark_fill)
		draw_polyline(lm["outline"], _landmark_outline, 1.5, true)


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
