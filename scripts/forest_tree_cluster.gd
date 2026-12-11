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
	var custom_tex: Texture2D = SpriteAtlasHelper.get_sprite_texture("pine_tree")
	if custom_tex != null:
		var tw: float = 96.0 * s
		var th: float = 138.0 * s
		draw_texture_rect(custom_tex, Rect2(base.x - tw * 0.5 + sway_x * 0.4, base.y - th + 8.0, tw, th), false)
		return

	var ink := Color("#121512", 0.92)
	var trunk_w: float = 11.0 * s
	var trunk_h: float = 28.0 * s
	var trunk_rect := Rect2(base.x - trunk_w * 0.5, base.y - trunk_h, trunk_w, trunk_h)
	draw_rect(trunk_rect, _trunk_color)
	draw_rect(Rect2(trunk_rect.position, Vector2(trunk_w * 0.42, trunk_h)), Color("#6A4E38"))
	draw_rect(trunk_rect, ink, false, 1.8)

	var sway := Vector2(sway_x, 0.0)
	var tiers: Array[Dictionary] = [
		{ "top_y": -74.0, "bot_y": -14.0, "w": 42.0, "col": _canopy_dark, "lit": _canopy_mid, "sw": 0.4 },
		{ "top_y": -108.0, "bot_y": -44.0, "w": 33.0, "col": _canopy_mid, "lit": _canopy_edge, "sw": 0.7 },
		{ "top_y": -136.0, "bot_y": -76.0, "w": 22.0, "col": _canopy_edge, "lit": Color("#5D8056"), "sw": 1.0 },
	]
	for tr in tiers:
		var ty: float = float(tr["top_y"]) * s
		var by: float = float(tr["bot_y"]) * s
		var hw: float = float(tr["w"]) * s
		var swv: Vector2 = sway * float(tr["sw"])
		var apex: Vector2 = base + Vector2(0.0, ty) + swv
		var bough := PackedVector2Array([
			apex,
			base + Vector2(hw * 0.58, lerpf(ty, by, 0.58)) + swv * 0.6,
			base + Vector2(hw, by - 4.0 * s) + swv * 0.35,
			base + Vector2(hw * 0.45, by + 3.0 * s) + swv * 0.25,
			base + Vector2(0.0, by - 2.0 * s) + swv * 0.2,
			base + Vector2(-hw * 0.45, by + 3.0 * s) + swv * 0.25,
			base + Vector2(-hw, by - 4.0 * s) + swv * 0.35,
			base + Vector2(-hw * 0.58, lerpf(ty, by, 0.58)) + swv * 0.6,
		])
		draw_colored_polygon(bough, tr["col"] as Color)
		# Sunlit left-facing foliage highlight facet
		var lit_facet := PackedVector2Array([apex, base + Vector2(0.0, by - 2.0 * s) + swv * 0.2, base + Vector2(-hw * 0.45, by + 3.0 * s) + swv * 0.25, base + Vector2(-hw, by - 4.0 * s) + swv * 0.35])
		draw_colored_polygon(lit_facet, tr["lit"] as Color)
		var out_pts := PackedVector2Array(bough)
		out_pts.append(bough[0])
		draw_polyline(out_pts, ink, 2.0, true)
		draw_line(apex, base + Vector2(-hw * 0.85, by - 4.0 * s) + swv * 0.35, _rim_color, 1.5, true)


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
