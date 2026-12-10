class_name ForestTreeCluster
extends Node2D

var _trees: Array[Dictionary] = []
var _shadow_color: Color = Color("#0E1012", 0.55)
var _trunk_color: Color = Color("#2B241E")
var _canopy_dark: Color = Color("#1D2A22")
var _canopy_mid: Color = Color("#25362B")
var _canopy_edge: Color = Color("#334739")
var _rim_color: Color = Color("#F4EFE6", 0.12)
var _stump_fill: Color = Color("#3A2F26")
var _stump_ring: Color = Color("#C88A6B")

var _active_chop_count: int = 0
var _shake_time: float = 0.0


func _ready() -> void:
	set_process(false)


func setup(
	trees: Array[Dictionary],
	colors: Dictionary,
	lumber_per_tree: int = 20,
	harvest_colors: Dictionary = {}
) -> void:
	_trees.clear()
	for entry in trees:
		var item: Dictionary = entry.duplicate()
		item["lumber_remaining"] = maxi(1, lumber_per_tree)
		item["max_lumber"] = maxi(1, lumber_per_tree)
		item["claimed_by"] = 0
		item["choppers"] = 0
		_trees.append(item)

	_shadow_color = Color(str(colors.get("tree_shadow", "#0E1012")), 0.55)
	_trunk_color = Color(str(colors.get("tree_trunk", "#2B241E")))
	_canopy_dark = Color(str(colors.get("tree_canopy_dark", "#1D2A22")))
	_canopy_mid = Color(str(colors.get("tree_canopy_mid", "#25362B")))
	_canopy_edge = Color(str(colors.get("tree_canopy_edge", "#334739")))
	var rim_alpha: float = clampf(float(colors.get("tree_rim_alpha", 0.12)), 0.0, 1.0)
	_rim_color = Color(str(colors.get("tree_rim", "#F4EFE6")), rim_alpha)

	_stump_fill = Color(str(harvest_colors.get("stump_fill", "#3A2F26")))
	_stump_ring = Color(str(harvest_colors.get("stump_ring", "#C88A6B")))
	queue_redraw()


func has_harvestable_trees() -> bool:
	for tree in _trees:
		if int(tree["lumber_remaining"]) > 0:
			return true
	return false


func is_tree_harvestable(tree_index: int) -> bool:
	if tree_index < 0 or tree_index >= _trees.size():
		return false
	return int(_trees[tree_index]["lumber_remaining"]) > 0


func get_tree_count() -> int:
	return _trees.size()


func get_tree_world_pos(tree_index: int) -> Vector2:
	if tree_index < 0 or tree_index >= _trees.size():
		return global_position
	return to_global(_trees[tree_index]["offset"] as Vector2)


func get_tree_scale(tree_index: int) -> float:
	if tree_index < 0 or tree_index >= _trees.size():
		return 1.0
	return float(_trees[tree_index]["scale"])


func get_tree_claimed_by(tree_index: int) -> int:
	if tree_index < 0 or tree_index >= _trees.size():
		return 0
	return int(_trees[tree_index]["claimed_by"])


func claim_tree(tree_index: int, worker_id: int) -> void:
	if tree_index < 0 or tree_index >= _trees.size():
		return
	if int(_trees[tree_index]["claimed_by"]) == 0:
		_trees[tree_index]["claimed_by"] = worker_id


func release_claim(tree_index: int, worker_id: int) -> void:
	if tree_index < 0 or tree_index >= _trees.size():
		return
	if int(_trees[tree_index]["claimed_by"]) == worker_id:
		_trees[tree_index]["claimed_by"] = 0


func set_tree_chopping(tree_index: int, active: bool) -> void:
	if tree_index < 0 or tree_index >= _trees.size():
		return
	var current: int = int(_trees[tree_index]["choppers"])
	var next: int = maxi(0, current + (1 if active else -1))
	_trees[tree_index]["choppers"] = next

	_active_chop_count = 0
	for tree in _trees:
		_active_chop_count += int(tree["choppers"])
	set_process(_active_chop_count > 0)
	queue_redraw()


func harvest_tree(tree_index: int, amount: int) -> int:
	if tree_index < 0 or tree_index >= _trees.size():
		return 0
	var remaining: int = int(_trees[tree_index]["lumber_remaining"])
	if remaining <= 0:
		return 0

	var taken: int = mini(remaining, maxi(0, amount))
	remaining -= taken
	_trees[tree_index]["lumber_remaining"] = remaining
	if remaining <= 0:
		_trees[tree_index]["claimed_by"] = 0
		_trees[tree_index]["choppers"] = 0
		_active_chop_count = 0
		for tree in _trees:
			_active_chop_count += int(tree["choppers"])
		set_process(_active_chop_count > 0)

	queue_redraw()
	return taken


func serialize_lumber() -> Array:
	var out: Array = []
	for tree in _trees:
		out.append(int(tree["lumber_remaining"]))
	return out


func restore_lumber(values: Array) -> void:
	_active_chop_count = 0
	for i in range(_trees.size()):
		var max_l: int = int(_trees[i]["max_lumber"])
		var next_l: int = clampi(int(values[i]), 0, max_l) if i < values.size() else max_l
		_trees[i]["lumber_remaining"] = next_l
		_trees[i]["claimed_by"] = 0
		_trees[i]["choppers"] = 0
	set_process(false)
	queue_redraw()


func _process(delta: float) -> void:
	_shake_time += delta * 26.0
	queue_redraw()


func _draw() -> void:
	for tree in _trees:
		var offset: Vector2 = tree["offset"]
		var scale_f: float = float(tree["scale"])
		var remaining: int = int(tree["lumber_remaining"])
		var shadow_rx: float = (34.0 if remaining > 0 else 15.0) * scale_f
		var shadow_ry: float = (17.0 if remaining > 0 else 8.0) * scale_f
		var shadow_pts: PackedVector2Array = _ellipse_points(
			offset + Vector2(6.0 * scale_f, 4.0 * scale_f),
			shadow_rx,
			shadow_ry,
			12
		)
		draw_colored_polygon(shadow_pts, _shadow_color)

	for tree in _trees:
		var offset: Vector2 = tree["offset"]
		var scale_f: float = float(tree["scale"])
		var remaining: int = int(tree["lumber_remaining"])
		if remaining > 0:
			var sway: float = sin(_shake_time) * 3.0 if int(tree["choppers"]) > 0 else 0.0
			_draw_conifer(offset, scale_f, sway)
		else:
			_draw_stump(offset, scale_f)


func _draw_conifer(base: Vector2, s: float, sway_x: float) -> void:
	var trunk_w: float = 8.0 * s
	var trunk_h: float = 22.0 * s
	draw_rect(
		Rect2(base.x - trunk_w * 0.5, base.y - trunk_h, trunk_w, trunk_h),
		_trunk_color
	)

	var sway := Vector2(sway_x, 0.0)
	var tier1 := PackedVector2Array([
		base + Vector2(0.0, -72.0 * s) + sway * 0.5,
		base + Vector2(38.0 * s, -18.0 * s) + sway * 0.25,
		base + Vector2(0.0, -8.0 * s),
		base + Vector2(-38.0 * s, -18.0 * s) + sway * 0.25,
	])
	draw_colored_polygon(tier1, _canopy_dark)

	var tier2 := PackedVector2Array([
		base + Vector2(0.0, -104.0 * s) + sway * 0.8,
		base + Vector2(30.0 * s, -48.0 * s) + sway * 0.5,
		base + Vector2(0.0, -38.0 * s) + sway * 0.35,
		base + Vector2(-30.0 * s, -48.0 * s) + sway * 0.5,
	])
	draw_colored_polygon(tier2, _canopy_mid)

	var tier3 := PackedVector2Array([
		base + Vector2(0.0, -130.0 * s) + sway,
		base + Vector2(20.0 * s, -82.0 * s) + sway * 0.75,
		base + Vector2(0.0, -74.0 * s) + sway * 0.65,
		base + Vector2(-20.0 * s, -82.0 * s) + sway * 0.75,
	])
	draw_colored_polygon(tier3, _canopy_edge)

	var rim := PackedVector2Array([
		base + Vector2(-20.0 * s, -82.0 * s) + sway * 0.75,
		base + Vector2(0.0, -130.0 * s) + sway,
		base + Vector2(20.0 * s, -82.0 * s) + sway * 0.75,
	])
	draw_polyline(rim, _rim_color, 1.5, true)


func _draw_stump(base: Vector2, s: float) -> void:
	var rx: float = 11.0 * s
	var ry: float = 5.5 * s
	var h: float = 10.0 * s

	var bark := PackedVector2Array([
		base + Vector2(-rx, -h),
		base + Vector2(rx, -h),
		base + Vector2(rx * 1.15, 2.0),
		base + Vector2(-rx * 1.15, 2.0),
	])
	draw_colored_polygon(bark, _trunk_color)

	var top_pts: PackedVector2Array = _ellipse_points(base + Vector2(0.0, -h), rx, ry, 12)
	draw_colored_polygon(top_pts, _stump_fill)

	var top_ring := PackedVector2Array(top_pts)
	top_ring.append(top_pts[0])
	draw_polyline(top_ring, Color(_stump_ring, 0.75), 1.5, true)


func _ellipse_points(center: Vector2, rx: float, ry: float, segments: int) -> PackedVector2Array:
	var pts := PackedVector2Array()
	pts.resize(segments)
	for i in range(segments):
		var angle: float = TAU * float(i) / float(segments)
		pts[i] = center + Vector2(cos(angle) * rx, sin(angle) * ry)
	return pts
