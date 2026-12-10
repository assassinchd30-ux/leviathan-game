class_name ForestTreeCluster
extends Node2D

var _trees: Array[Dictionary] = []
var _shadow_color: Color = Color("#0E1012", 0.55)
var _trunk_color: Color = Color("#2B241E")
var _canopy_dark: Color = Color("#1D2A22")
var _canopy_mid: Color = Color("#25362B")
var _canopy_edge: Color = Color("#334739")
var _rim_color: Color = Color("#F4EFE6", 0.12)


func setup(trees: Array[Dictionary], colors: Dictionary) -> void:
	_trees = trees
	_shadow_color = Color(str(colors.get("tree_shadow", "#0E1012")), 0.55)
	_trunk_color = Color(str(colors.get("tree_trunk", "#2B241E")))
	_canopy_dark = Color(str(colors.get("tree_canopy_dark", "#1D2A22")))
	_canopy_mid = Color(str(colors.get("tree_canopy_mid", "#25362B")))
	_canopy_edge = Color(str(colors.get("tree_canopy_edge", "#334739")))
	var rim_alpha: float = clampf(float(colors.get("tree_rim_alpha", 0.12)), 0.0, 1.0)
	_rim_color = Color(str(colors.get("tree_rim", "#F4EFE6")), rim_alpha)
	queue_redraw()


func _draw() -> void:
	for tree in _trees:
		var offset: Vector2 = tree["offset"]
		var scale_f: float = float(tree["scale"])
		var shadow_pts: PackedVector2Array = _ellipse_points(
			offset + Vector2(6.0 * scale_f, 4.0 * scale_f),
			34.0 * scale_f,
			17.0 * scale_f,
			12
		)
		draw_colored_polygon(shadow_pts, _shadow_color)

	for tree in _trees:
		var offset: Vector2 = tree["offset"]
		var scale_f: float = float(tree["scale"])
		_draw_conifer(offset, scale_f)


func _draw_conifer(base: Vector2, s: float) -> void:
	var trunk_w: float = 8.0 * s
	var trunk_h: float = 22.0 * s
	draw_rect(
		Rect2(base.x - trunk_w * 0.5, base.y - trunk_h, trunk_w, trunk_h),
		_trunk_color
	)

	var tier1 := PackedVector2Array([
		base + Vector2(0.0, -72.0 * s),
		base + Vector2(38.0 * s, -18.0 * s),
		base + Vector2(0.0, -8.0 * s),
		base + Vector2(-38.0 * s, -18.0 * s),
	])
	draw_colored_polygon(tier1, _canopy_dark)

	var tier2 := PackedVector2Array([
		base + Vector2(0.0, -104.0 * s),
		base + Vector2(30.0 * s, -48.0 * s),
		base + Vector2(0.0, -38.0 * s),
		base + Vector2(-30.0 * s, -48.0 * s),
	])
	draw_colored_polygon(tier2, _canopy_mid)

	var tier3 := PackedVector2Array([
		base + Vector2(0.0, -130.0 * s),
		base + Vector2(20.0 * s, -82.0 * s),
		base + Vector2(0.0, -74.0 * s),
		base + Vector2(-20.0 * s, -82.0 * s),
	])
	draw_colored_polygon(tier3, _canopy_edge)

	var rim := PackedVector2Array([
		base + Vector2(-20.0 * s, -82.0 * s),
		base + Vector2(0.0, -130.0 * s),
		base + Vector2(20.0 * s, -82.0 * s),
	])
	draw_polyline(rim, _rim_color, 1.5, true)


func _ellipse_points(center: Vector2, rx: float, ry: float, segments: int) -> PackedVector2Array:
	var pts := PackedVector2Array()
	pts.resize(segments)
	for i in range(segments):
		var angle: float = TAU * float(i) / float(segments)
		pts[i] = center + Vector2(cos(angle) * rx, sin(angle) * ry)
	return pts
