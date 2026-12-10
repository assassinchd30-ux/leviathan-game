class_name TitanChassis
extends Node2D

const CONFIG_PATH: String = "res://data/world_config.json"

var deck_elevation_y: float = -52.0
var hull_padding: float = 48.0
var hull_thickness: float = 68.0
var leg_spread_x: float = 140.0
var leg_drop_y: float = 155.0
var leg_width: float = 40.0

var _shadow_color: Color = Color("#0B0C0E", 0.5)
var _hull_top: Color = Color("#1F2228")
var _hull_side_left: Color = Color("#181A1F")
var _hull_side_right: Color = Color("#131519")
var _hull_outline: Color = Color("#F4EFE6", 0.85)
var _hull_accent: Color = Color("#C88A6B")
var _leg_fill: Color = Color("#23272F")
var _leg_dark: Color = Color("#171A20")
var _leg_joint: Color = Color("#C88A6B")

var _deck_half_w: float = 768.0
var _deck_half_h: float = 384.0


func _ready() -> void:
	load_config()


func load_config() -> void:
	var root: Dictionary = _read_json_dict(CONFIG_PATH)
	var titan_raw: Variant = root.get("titan", {})
	var titan: Dictionary = titan_raw if titan_raw is Dictionary else {}

	var pos_raw: Variant = titan.get("position", [0.0, 0.0])
	if pos_raw is Array and (pos_raw as Array).size() >= 2:
		var pos_arr: Array = pos_raw as Array
		position = Vector2(float(pos_arr[0]), float(pos_arr[1]))

	deck_elevation_y = float(titan.get("deck_elevation_y", deck_elevation_y))
	hull_padding = maxf(8.0, float(titan.get("hull_padding", hull_padding)))
	hull_thickness = maxf(16.0, float(titan.get("hull_thickness", hull_thickness)))
	leg_spread_x = maxf(40.0, float(titan.get("leg_spread_x", leg_spread_x)))
	leg_drop_y = maxf(40.0, float(titan.get("leg_drop_y", leg_drop_y)))
	leg_width = maxf(12.0, float(titan.get("leg_width", leg_width)))

	var colors_raw: Variant = titan.get("colors", {})
	var colors: Dictionary = colors_raw if colors_raw is Dictionary else {}

	var shadow_alpha: float = clampf(float(colors.get("shadow_alpha", 0.5)), 0.0, 1.0)
	_shadow_color = Color(str(colors.get("shadow", "#0B0C0E")), shadow_alpha)
	_hull_top = Color(str(colors.get("hull_top", "#1F2228")))
	_hull_side_left = Color(str(colors.get("hull_side_left", "#181A1F")))
	_hull_side_right = Color(str(colors.get("hull_side_right", "#131519")))

	var outline_alpha: float = clampf(float(colors.get("hull_outline_alpha", 0.85)), 0.0, 1.0)
	_hull_outline = Color(str(colors.get("hull_outline", "#F4EFE6")), outline_alpha)
	_hull_accent = Color(str(colors.get("hull_accent", "#C88A6B")))
	_leg_fill = Color(str(colors.get("leg_fill", "#23272F")))
	_leg_dark = Color(str(colors.get("leg_dark", "#171A20")))
	_leg_joint = Color(str(colors.get("leg_joint", "#C88A6B")))


func mount_deck(deck_grid: IsoDeckGrid) -> void:
	var half_extents: Vector2 = deck_grid.get_deck_half_extents()
	_deck_half_w = half_extents.x
	_deck_half_h = half_extents.y

	var deck_center_local: Vector2 = deck_grid.get_grid_center_local()
	deck_grid.position = Vector2(0.0, deck_elevation_y) - deck_center_local
	queue_redraw()


func _draw() -> void:
	var hull_hw: float = _deck_half_w + hull_padding
	var hull_hh: float = _deck_half_h + hull_padding * 0.5

	var top_pt := Vector2(0.0, deck_elevation_y - hull_hh)
	var right_pt := Vector2(hull_hw, deck_elevation_y)
	var bottom_pt := Vector2(0.0, deck_elevation_y + hull_hh)
	var left_pt := Vector2(-hull_hw, deck_elevation_y)
	var drop := Vector2(0.0, hull_thickness)

	# Ground shadow beneath hull
	var shadow_offset := Vector2(0.0, hull_thickness + 56.0)
	var shadow_poly := PackedVector2Array([
		top_pt + shadow_offset * 0.65,
		right_pt + Vector2(36.0, shadow_offset.y * 0.85),
		bottom_pt + shadow_offset,
		left_pt + Vector2(-36.0, shadow_offset.y * 0.85),
	])
	draw_colored_polygon(shadow_poly, _shadow_color)

	# 2 Rear placeholder legs (NW & NE) drawn behind the armored hull
	var nw_hip: Vector2 = top_pt.lerp(left_pt, 0.56) + Vector2(0.0, 24.0)
	var ne_hip: Vector2 = top_pt.lerp(right_pt, 0.56) + Vector2(0.0, 24.0)
	_draw_leg(nw_hip, -1.0, false)
	_draw_leg(ne_hip, 1.0, false)

	# Armored hull left & right extruded flanks
	var left_flank := PackedVector2Array([
		left_pt,
		bottom_pt,
		bottom_pt + drop,
		left_pt + drop,
	])
	var right_flank := PackedVector2Array([
		bottom_pt,
		right_pt,
		right_pt + drop,
		bottom_pt + drop,
	])
	var top_deck := PackedVector2Array([top_pt, right_pt, bottom_pt, left_pt])

	draw_colored_polygon(left_flank, _hull_side_left)
	draw_colored_polygon(right_flank, _hull_side_right)
	draw_colored_polygon(top_deck, _hull_top)

	# Subtle muted rose-gold structural seam along flanks
	var mid_drop := Vector2(0.0, hull_thickness * 0.52)
	draw_line(left_pt + mid_drop, bottom_pt + mid_drop, Color(_hull_accent, 0.45), 2.0, true)
	draw_line(bottom_pt + mid_drop, right_pt + mid_drop, Color(_hull_accent, 0.45), 2.0, true)

	# Crisp warm ivory armored hull outlines
	draw_polyline(PackedVector2Array([top_pt, right_pt, bottom_pt, left_pt, top_pt]), _hull_outline, 3.0, true)
	draw_polyline(PackedVector2Array([left_pt, left_pt + drop, bottom_pt + drop, right_pt + drop, right_pt]), _hull_outline, 2.5, true)
	draw_line(bottom_pt, bottom_pt + drop, _hull_outline, 2.5, true)

	# Muted rose-gold corner armor brackets
	_draw_corner_accent(top_pt, right_pt, left_pt)
	_draw_corner_accent(bottom_pt, right_pt, left_pt)
	_draw_corner_accent(left_pt, top_pt, bottom_pt)
	_draw_corner_accent(right_pt, top_pt, bottom_pt)

	# 2 Front placeholder legs (SW & SE) anchored under the lower hull flanks
	var sw_hip: Vector2 = left_pt.lerp(bottom_pt, 0.48) + Vector2(0.0, hull_thickness * 0.72)
	var se_hip: Vector2 = right_pt.lerp(bottom_pt, 0.48) + Vector2(0.0, hull_thickness * 0.72)
	_draw_leg(sw_hip, -1.0, true)
	_draw_leg(se_hip, 1.0, true)


func _draw_leg(hip: Vector2, side_dir: float, is_front: bool) -> void:
	var knee: Vector2 = hip + Vector2(side_dir * leg_spread_x * 0.78, -14.0 if not is_front else 24.0)
	var foot: Vector2 = knee + Vector2(side_dir * leg_spread_x * 0.42, leg_drop_y * (0.78 if not is_front else 0.92))

	# Foot shadow
	var foot_shadow := PackedVector2Array([
		foot + Vector2(0.0, -14.0),
		foot + Vector2(54.0, 12.0),
		foot + Vector2(0.0, 32.0),
		foot + Vector2(-54.0, 12.0),
	])
	draw_colored_polygon(foot_shadow, _shadow_color)

	# Upper femur & lower shin struts
	var fill: Color = _leg_fill if is_front else _leg_dark
	_draw_thick_strut(hip, knee, leg_width * 0.9, fill)
	_draw_thick_strut(knee, foot, leg_width * 0.72, fill)

	# Grounded armored footpad
	var pad := PackedVector2Array([
		foot + Vector2(0.0, -16.0),
		foot + Vector2(46.0, 4.0),
		foot + Vector2(0.0, 22.0),
		foot + Vector2(-46.0, 4.0),
	])
	draw_colored_polygon(pad, fill)
	draw_polyline(PackedVector2Array([pad[0], pad[1], pad[2], pad[3], pad[0]]), _hull_outline, 2.0, true)

	# Rose-gold mechanical hip & knee joint pins
	draw_circle(hip, 11.0, _leg_joint)
	draw_circle(knee, 13.0, _leg_joint)
	draw_arc(knee, 13.0, 0.0, TAU, 16, _hull_outline, 1.5, true)


func _draw_thick_strut(a: Vector2, b: Vector2, width: float, fill: Color) -> void:
	var dir: Vector2 = (b - a).normalized()
	var perp: Vector2 = Vector2(-dir.y, dir.x) * (width * 0.5)
	var quad := PackedVector2Array([a + perp, b + perp, b - perp, a - perp])
	draw_colored_polygon(quad, fill)
	draw_polyline(PackedVector2Array([quad[0], quad[1], quad[2], quad[3], quad[0]]), _hull_outline, 2.0, true)


func _draw_corner_accent(corner: Vector2, adj_a: Vector2, adj_b: Vector2) -> void:
	var arm_a: Vector2 = corner.lerp(adj_a, 0.06)
	var arm_b: Vector2 = corner.lerp(adj_b, 0.06)
	draw_polyline(PackedVector2Array([arm_a, corner, arm_b]), _hull_accent, 4.0, true)


func _read_json_dict(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		push_warning("TitanChassis: missing config at %s, using defaults." % path)
		return {}

	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_warning("TitanChassis: unable to open %s, using defaults." % path)
		return {}

	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		return parsed as Dictionary

	push_warning("TitanChassis: invalid JSON in %s, using defaults." % path)
	return {}
