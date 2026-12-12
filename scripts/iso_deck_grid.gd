class_name IsoDeckGrid
extends Node2D

signal active_tile_changed(tile: Vector2i)

const CONFIG_PATH: String = "res://data/grid_config.json"
const EXPANSION_CONFIG_PATH: String = "res://data/deck_expansion_config.json"
const INVALID_TILE: Vector2i = Vector2i(-1, -1)

var grid_width: int = 12
var grid_height: int = 12
var tile_width: float = 128.0
var tile_height: float = 64.0
var outline_width: float = 2.0
var highlight_outline_width: float = 3.0
var safe_area_padding: int = 24

var background_color: Color = Color("#141518")
var tile_fill_color: Color = Color("#1A1C21")
var tile_outline_color: Color = Color("#F4EFE6", 0.55)
var highlight_fill_color: Color = Color("#C88A6B", 0.5)
var highlight_outline_color: Color = Color("#C88A6B")
var label_text_color: Color = Color("#F4EFE6")

var active_tile: Vector2i = INVALID_TILE
var unlocked_floors: int = 1
var active_floor: int = 0

var _half_w: float = 64.0
var _half_h: float = 32.0
var _floors_cfg: Array[Dictionary] = []
var _sponsons_cfg: Array[Dictionary] = []
var _sponsons_by_id: Dictionary = {}
var _occupied_by_floor: Dictionary = { 0: {}, 1: {}, 2: {} }
var _occupied_sponsons: Dictionary = {}

var _show_balance_spine: bool = false
var _highlight_sponsons: bool = false
var _preview_active: bool = false
var _preview_origin: Vector2i = INVALID_TILE
var _preview_cells: Array[Vector2i] = []
var _preview_valid: bool = false
var _preview_sponson_id: String = ""
var _preview_sponson_valid: bool = false


func _ready() -> void:
	load_config()
	queue_redraw()


func load_config() -> void:
	var config: Dictionary = _read_json_dict(CONFIG_PATH)

	grid_width = maxi(1, int(config.get("grid_width", grid_width)))
	grid_height = maxi(1, int(config.get("grid_height", grid_height)))
	tile_width = maxf(2.0, float(config.get("tile_width", tile_width)))
	tile_height = maxf(2.0, float(config.get("tile_height", tile_height)))
	outline_width = maxf(1.0, float(config.get("outline_width", outline_width)))
	highlight_outline_width = maxf(1.0, float(config.get("highlight_outline_width", highlight_outline_width)))
	safe_area_padding = maxi(0, int(config.get("safe_area_padding", safe_area_padding)))

	var colors_raw: Variant = config.get("colors", {})
	var colors: Dictionary = colors_raw if colors_raw is Dictionary else {}
	background_color = Color(str(colors.get("background", "#141518")))
	tile_fill_color = Color(str(colors.get("tile_fill", "#1A1C21")))

	var outline_alpha: float = clampf(float(colors.get("tile_outline_alpha", 0.55)), 0.0, 1.0)
	tile_outline_color = Color(str(colors.get("tile_outline", "#F4EFE6")), outline_alpha)

	var highlight_alpha: float = clampf(float(colors.get("highlight_fill_alpha", 0.5)), 0.0, 1.0)
	highlight_fill_color = Color(str(colors.get("highlight_fill", "#C88A6B")), highlight_alpha)
	highlight_outline_color = Color(str(colors.get("highlight_outline", "#C88A6B")))
	label_text_color = Color(str(colors.get("label_text", "#F4EFE6")))

	_half_w = tile_width * 0.5
	_half_h = tile_height * 0.5

	_load_expansion_config()


func _load_expansion_config() -> void:
	var exp_cfg: Dictionary = _read_json_dict(EXPANSION_CONFIG_PATH)
	_floors_cfg.clear()
	var floors_raw: Variant = exp_cfg.get("floors", [])
	if floors_raw is Array:
		for item in floors_raw as Array:
			if item is Dictionary:
				_floors_cfg.append((item as Dictionary).duplicate(true))
	if _floors_cfg.is_empty():
		_floors_cfg = [
			{ "index": 0, "short_label": "F1", "name": "Main Deck", "grid_min": [0, 0], "grid_max": [grid_width - 1, grid_height - 1], "elevation_offset_y": 0.0 },
			{ "index": 1, "short_label": "F2", "name": "Upper Bridge Deck", "grid_min": [2, 2], "grid_max": [9, 9], "elevation_offset_y": -84.0 },
			{ "index": 2, "short_label": "F3", "name": "Citadel Superstructure", "grid_min": [3, 3], "grid_max": [8, 8], "elevation_offset_y": -162.0 },
		]

	for i in range(_floors_cfg.size()):
		if not _occupied_by_floor.has(i):
			_occupied_by_floor[i] = {}

	_sponsons_cfg.clear()
	_sponsons_by_id.clear()
	var sp_raw: Variant = exp_cfg.get("sponsons", [])
	if sp_raw is Array:
		for item in sp_raw as Array:
			if item is Dictionary:
				var sp: Dictionary = (item as Dictionary).duplicate(true)
				var sp_id: String = str(sp.get("id", ""))
				if not sp_id.is_empty():
					_sponsons_cfg.append(sp)
					_sponsons_by_id[sp_id] = sp


func get_floor_count() -> int:
	return maxi(1, _floors_cfg.size())


func get_floor_config(floor_idx: int) -> Dictionary:
	if floor_idx >= 0 and floor_idx < _floors_cfg.size():
		return _floors_cfg[floor_idx]
	return _floors_cfg[0]


func get_floor_elevation_y(floor_idx: int) -> float:
	return float(get_floor_config(floor_idx).get("elevation_offset_y", 0.0))


func get_active_floor_elevation_y() -> float:
	return get_floor_elevation_y(active_floor)


func get_floor_bounds(floor_idx: int) -> Rect2i:
	var cfg: Dictionary = get_floor_config(floor_idx)
	var min_raw: Variant = cfg.get("grid_min", [0, 0])
	var max_raw: Variant = cfg.get("grid_max", [grid_width - 1, grid_height - 1])
	var min_x: int = int((min_raw as Array)[0]) if (min_raw is Array and (min_raw as Array).size() >= 2) else 0
	var min_y: int = int((min_raw as Array)[1]) if (min_raw is Array and (min_raw as Array).size() >= 2) else 0
	var max_x: int = int((max_raw as Array)[0]) if (max_raw is Array and (max_raw as Array).size() >= 2) else grid_width - 1
	var max_y: int = int((max_raw as Array)[1]) if (max_raw is Array and (max_raw as Array).size() >= 2) else grid_height - 1
	return Rect2i(min_x, min_y, maxi(1, max_x - min_x + 1), maxi(1, max_y - min_y + 1))


func set_unlocked_floors(count: int) -> void:
	unlocked_floors = clampi(count, 1, get_floor_count())
	if active_floor >= unlocked_floors:
		active_floor = unlocked_floors - 1
	queue_redraw()


func set_active_floor(floor_idx: int) -> void:
	var clamped: int = clampi(floor_idx, 0, maxi(0, unlocked_floors - 1))
	if active_floor != clamped:
		active_floor = clamped
		active_tile = INVALID_TILE
		active_tile_changed.emit(active_tile)
		clear_placement_preview()
		queue_redraw()


func grid_to_local(tile: Vector2i, floor_idx: int = 0) -> Vector2:
	var x: float = float(tile.x - tile.y) * _half_w
	var y: float = float(tile.x + tile.y) * _half_h + get_floor_elevation_y(floor_idx)
	return Vector2(x, y)


func local_to_grid(local_pos: Vector2, floor_idx: int = -1) -> Vector2i:
	var f_idx: int = active_floor if floor_idx < 0 else floor_idx
	var adj_y: float = local_pos.y - get_floor_elevation_y(f_idx)
	var norm_x: float = local_pos.x / _half_w
	var norm_y: float = adj_y / _half_h
	var gx: int = floori((norm_x + norm_y) * 0.5 + 0.5)
	var gy: int = floori((norm_y - norm_x) * 0.5 + 0.5)
	return Vector2i(gx, gy)


func screen_to_grid(screen_pos: Vector2, floor_idx: int = -1) -> Vector2i:
	var local_pos: Vector2 = get_global_transform_with_canvas().affine_inverse() * screen_pos
	return local_to_grid(local_pos, floor_idx)


func is_in_bounds(tile: Vector2i, floor_idx: int = -1) -> bool:
	var f_idx: int = active_floor if floor_idx < 0 else floor_idx
	var b: Rect2i = get_floor_bounds(f_idx)
	return tile.x >= b.position.x and tile.x < b.end.x and tile.y >= b.position.y and tile.y < b.end.y


static func parse_shape_cells(raw_cells: Variant, fallback_w: int = 2, fallback_h: int = 2) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	if raw_cells is Array and not (raw_cells as Array).is_empty():
		for item in raw_cells as Array:
			if item is Array and (item as Array).size() >= 2:
				var pair: Array = item as Array
				cells.append(Vector2i(int(pair[0]), int(pair[1])))
	if cells.is_empty():
		for dy in range(maxi(1, fallback_h)):
			for dx in range(maxi(1, fallback_w)):
				cells.append(Vector2i(dx, dy))
	return cells


static func rotate_shape_cells(base_cells: Array[Vector2i], rot_steps: int) -> Array[Vector2i]:
	if base_cells.is_empty():
		return [Vector2i.ZERO]
	var steps: int = posmod(rot_steps, 4)
	var rotated: Array[Vector2i] = []
	var min_x: int = 999999
	var min_y: int = 999999
	for c in base_cells:
		var p := c
		for _i in range(steps):
			p = Vector2i(-p.y, p.x)
		rotated.append(p)
		min_x = mini(min_x, p.x)
		min_y = mini(min_y, p.y)
	var normalized: Array[Vector2i] = []
	for p in rotated:
		normalized.append(Vector2i(p.x - min_x, p.y - min_y))
	return normalized


static func get_shape_extents(shape_cells: Array[Vector2i]) -> Vector2i:
	var max_x: int = 0
	var max_y: int = 0
	for c in shape_cells:
		max_x = maxi(max_x, c.x)
		max_y = maxi(max_y, c.y)
	return Vector2i(max_x + 1, max_y + 1)


func clamp_shape_origin(tile: Vector2i, shape_cells: Array[Vector2i], floor_idx: int = -1) -> Vector2i:
	var f_idx: int = active_floor if floor_idx < 0 else floor_idx
	var b: Rect2i = get_floor_bounds(f_idx)
	var ext: Vector2i = get_shape_extents(shape_cells)
	return Vector2i(
		clampi(tile.x, b.position.x, maxi(b.position.x, b.end.x - ext.x)),
		clampi(tile.y, b.position.y, maxi(b.position.y, b.end.y - ext.y))
	)


func clamp_footprint_origin(tile: Vector2i, footprint: Vector2i) -> Vector2i:
	var b: Rect2i = get_floor_bounds(active_floor)
	return Vector2i(
		clampi(tile.x, b.position.x, maxi(b.position.x, b.end.x - footprint.x)),
		clampi(tile.y, b.position.y, maxi(b.position.y, b.end.y - footprint.y))
	)


func can_place_shape(origin: Vector2i, shape_cells: Array[Vector2i], floor_idx: int = -1) -> bool:
	var f_idx: int = active_floor if floor_idx < 0 else floor_idx
	var occ: Dictionary = _occupied_by_floor.get(f_idx, {}) as Dictionary
	for off in shape_cells:
		var cell := origin + off
		if not is_in_bounds(cell, f_idx) or occ.has(cell):
			return false
	return true


func can_place_footprint(origin: Vector2i, footprint: Vector2i, floor_idx: int = -1) -> bool:
	var cells: Array[Vector2i] = parse_shape_cells([], footprint.x, footprint.y)
	return can_place_shape(origin, cells, floor_idx)


func is_perimeter_footprint(origin: Vector2i, footprint: Vector2i, floor_idx: int = -1) -> bool:
	var f_idx: int = active_floor if floor_idx < 0 else floor_idx
	var b: Rect2i = get_floor_bounds(f_idx)
	for dy in range(footprint.y):
		for dx in range(footprint.x):
			var cell := origin + Vector2i(dx, dy)
			if cell.x == b.position.x or cell.x == b.end.x - 1 or cell.y == b.position.y or cell.y == b.end.y - 1:
				return true
	return false


func get_sponson_config(sponson_id: String) -> Dictionary:
	var raw: Variant = _sponsons_by_id.get(sponson_id, {})
	return raw as Dictionary if raw is Dictionary else {}


func get_sponson_cells(sponson_id: String) -> Array[Vector2i]:
	var sp: Dictionary = get_sponson_config(sponson_id)
	if sp.is_empty():
		return []
	return parse_shape_cells(sp.get("cells", []), 1, 2)


func get_sponson_origin_and_offsets(sponson_id: String) -> Dictionary:
	var abs_cells: Array[Vector2i] = get_sponson_cells(sponson_id)
	if abs_cells.is_empty():
		return { "origin": Vector2i.ZERO, "offsets": [Vector2i.ZERO] }
	var min_x: int = 999999
	var min_y: int = 999999
	for c in abs_cells:
		min_x = mini(min_x, c.x)
		min_y = mini(min_y, c.y)
	var origin := Vector2i(min_x, min_y)
	var offsets: Array[Vector2i] = []
	for c in abs_cells:
		offsets.append(c - origin)
	return { "origin": origin, "offsets": offsets }


func can_place_sponson(sponson_id: String) -> bool:
	return _sponsons_by_id.has(sponson_id) and not _occupied_sponsons.has(sponson_id)


func get_sponson_building(sponson_id: String) -> DeckBuilding:
	var found: Variant = _occupied_sponsons.get(sponson_id, null)
	if found is DeckBuilding and is_instance_valid(found):
		return found as DeckBuilding
	return null


func screen_to_sponson_id(screen_pos: Vector2) -> String:
	var local_pos: Vector2 = get_global_transform_with_canvas().affine_inverse() * screen_pos
	var tile_f0: Vector2i = local_to_grid(local_pos, 0)
	for sp in _sponsons_cfg:
		var sp_id: String = str(sp.get("id", ""))
		var cells: Array[Vector2i] = get_sponson_cells(sp_id)
		for c in cells:
			if c == tile_f0:
				return sp_id
	# Generous touch radius fallback around each sponson center
	var best_id: String = ""
	var best_dist: float = 96.0
	for sp in _sponsons_cfg:
		var sp_id: String = str(sp.get("id", ""))
		var center: Vector2 = get_sponson_center_local(sp_id)
		var d: float = local_pos.distance_to(center)
		if d < best_dist:
			best_dist = d
			best_id = sp_id
	return best_id


func get_sponson_center_local(sponson_id: String) -> Vector2:
	var cells: Array[Vector2i] = get_sponson_cells(sponson_id)
	if cells.is_empty():
		return Vector2.ZERO
	var accum := Vector2.ZERO
	for c in cells:
		accum += grid_to_local(c, 0)
	return accum / float(cells.size())


func register_building(building: DeckBuilding) -> void:
	if not building.sponson_id.is_empty():
		_occupied_sponsons[building.sponson_id] = building
		queue_redraw()
		return
	var f_idx: int = building.floor_index
	if not _occupied_by_floor.has(f_idx):
		_occupied_by_floor[f_idx] = {}
	var occ: Dictionary = _occupied_by_floor[f_idx] as Dictionary
	for cell in building.get_occupied_tiles():
		occ[cell] = building
	queue_redraw()


func unregister_building(building: DeckBuilding) -> void:
	if not building.sponson_id.is_empty():
		if _occupied_sponsons.get(building.sponson_id) == building:
			_occupied_sponsons.erase(building.sponson_id)
		queue_redraw()
		return
	var f_idx: int = building.floor_index
	if _occupied_by_floor.has(f_idx):
		var occ: Dictionary = _occupied_by_floor[f_idx] as Dictionary
		for cell in building.get_occupied_tiles():
			if occ.get(cell) == building:
				occ.erase(cell)
	queue_redraw()


func get_building_at(tile: Vector2i, floor_idx: int = -1) -> DeckBuilding:
	var f_idx: int = active_floor if floor_idx < 0 else floor_idx
	if not _occupied_by_floor.has(f_idx):
		return null
	var occ: Dictionary = _occupied_by_floor[f_idx] as Dictionary
	var found: Variant = occ.get(tile, null)
	if found is DeckBuilding and is_instance_valid(found):
		return found as DeckBuilding
	return null


func get_shape_center_local(origin: Vector2i, shape_cells: Array[Vector2i], floor_idx: int = 0) -> Vector2:
	if shape_cells.is_empty():
		return grid_to_local(origin, floor_idx)
	var accum := Vector2.ZERO
	for off in shape_cells:
		accum += grid_to_local(origin + off, floor_idx)
	return accum / float(shape_cells.size())


func get_footprint_center_local(origin: Vector2i, footprint: Vector2i, floor_idx: int = 0) -> Vector2:
	var first_center: Vector2 = grid_to_local(origin, floor_idx)
	var last_center: Vector2 = grid_to_local(origin + footprint - Vector2i.ONE, floor_idx)
	return (first_center + last_center) * 0.5


func set_show_balance_spine(enabled: bool) -> void:
	if _show_balance_spine != enabled:
		_show_balance_spine = enabled
		queue_redraw()


func set_highlight_sponsons(enabled: bool) -> void:
	if _highlight_sponsons != enabled:
		_highlight_sponsons = enabled
		queue_redraw()


func set_shape_placement_preview(enabled: bool, origin: Vector2i, shape_cells: Array[Vector2i], is_valid: bool) -> void:
	_preview_active = enabled
	_preview_origin = origin
	_preview_cells = shape_cells.duplicate()
	_preview_valid = is_valid
	_preview_sponson_id = ""
	queue_redraw()


func set_sponson_placement_preview(sponson_id: String, is_valid: bool) -> void:
	var changed: bool = (
		_preview_sponson_id != sponson_id
		or _preview_sponson_valid != is_valid
		or _preview_active
	)
	_preview_active = false
	_preview_sponson_id = sponson_id
	_preview_sponson_valid = is_valid
	if changed:
		queue_redraw()


func set_placement_preview(enabled: bool, origin: Vector2i, footprint: Vector2i, is_valid: bool) -> void:
	set_shape_placement_preview(enabled, origin, parse_shape_cells([], footprint.x, footprint.y), is_valid)


func clear_placement_preview() -> void:
	if _preview_active or not _preview_sponson_id.is_empty():
		_preview_active = false
		_preview_origin = INVALID_TILE
		_preview_cells.clear()
		_preview_sponson_id = ""
		queue_redraw()


func get_grid_center_local() -> Vector2:
	return Vector2(
		float(grid_width - grid_height) * 0.5 * _half_w,
		float(grid_width + grid_height - 2) * 0.5 * _half_h
	)


func get_grid_center_global() -> Vector2:
	return to_global(get_grid_center_local())


func get_deck_half_extents() -> Vector2:
	var span: float = float(grid_width + grid_height) * 0.5
	return Vector2(span * _half_w, span * _half_h)


func select_tile_at_screen_pos(screen_pos: Vector2) -> Vector2i:
	var candidate: Vector2i = screen_to_grid(screen_pos, active_floor)
	var next_tile: Vector2i = candidate if is_in_bounds(candidate, active_floor) else INVALID_TILE
	if next_tile != active_tile:
		active_tile = next_tile
		active_tile_changed.emit(active_tile)
		queue_redraw()
	return active_tile


func _draw() -> void:
	# 1. Draw Main Deck (F1) and all 6 armored Port/Starboard Side Weapon Sponson outriggers
	_draw_sponson_outriggers(0.42 if active_floor > 0 else 1.0)
	_draw_floor_grid(0, 0.35 if active_floor > 0 else 1.0, active_floor == 0)

	# 2. Draw unlocked upper decks up to the currently selected active_floor (dimming lower floors cleanly)
	for f_idx in range(1, active_floor + 1):
		if f_idx >= unlocked_floors:
			break
		var is_active: bool = (f_idx == active_floor)
		_draw_upper_floor_platform(f_idx, 1.0 if is_active else 0.42)
		_draw_floor_grid(f_idx, 1.0 if is_active else 0.36, is_active)


func _draw_sponson_outriggers(alpha_mult: float) -> void:
	for sp in _sponsons_cfg:
		var sp_id: String = str(sp.get("id", ""))
		var cells: Array[Vector2i] = get_sponson_cells(sp_id)
		if cells.is_empty():
			continue
		var occupied: bool = _occupied_sponsons.has(sp_id)
		var is_previewed: bool = (_preview_sponson_id == sp_id)
		var base_fill := Color("#161920", 0.92 * alpha_mult)
		var border_col := Color("#C88A6B", (0.85 if _highlight_sponsons and not occupied else 0.48) * alpha_mult)

		if is_previewed:
			base_fill = Color("#C88A6B", 0.5) if _preview_sponson_valid else Color("#A84646", 0.5)
			border_col = Color("#F4EFE6", 0.98) if _preview_sponson_valid else Color("#D46A6A", 0.98)
		elif _highlight_sponsons and not occupied:
			base_fill = Color("#C88A6B", 0.24 * alpha_mult)

		for c in cells:
			var poly: PackedVector2Array = _get_tile_polygon(c, 0)
			# Extruded steel outrigger bracket underneath each sponson cell
			var drop := Vector2(0.0, 14.0)
			draw_colored_polygon(PackedVector2Array([poly[3], poly[2], poly[2] + drop, poly[3] + drop]), Color("#121419", 0.92 * alpha_mult))
			draw_colored_polygon(PackedVector2Array([poly[2], poly[1], poly[1] + drop, poly[2] + drop]), Color("#0E1014", 0.92 * alpha_mult))
			draw_colored_polygon(poly, base_fill)
			draw_polyline(_get_tile_outline(c, 0), border_col, 2.6 if (is_previewed or (_highlight_sponsons and not occupied)) else 1.8, true)

		# Small stencil cross/mount pip on empty sponsons
		if not occupied:
			var ctr: Vector2 = get_sponson_center_local(sp_id)
			draw_circle(ctr, 5.0, Color("#C88A6B", (0.85 if _highlight_sponsons else 0.45) * alpha_mult))
			draw_arc(ctr, 10.0, 0.0, TAU, 14, Color("#F4EFE6", (0.75 if _highlight_sponsons else 0.25) * alpha_mult), 1.4, true)


func _draw_upper_floor_platform(floor_idx: int, alpha_mult: float) -> void:
	var b: Rect2i = get_floor_bounds(floor_idx)
	var top_pt: Vector2 = grid_to_local(Vector2i(b.position.x, b.position.y), floor_idx) + Vector2(0.0, -_half_h - 6.0)
	var right_pt: Vector2 = grid_to_local(Vector2i(b.end.x - 1, b.position.y), floor_idx) + Vector2(_half_w + 10.0, 0.0)
	var bot_pt: Vector2 = grid_to_local(Vector2i(b.end.x - 1, b.end.y - 1), floor_idx) + Vector2(0.0, _half_h + 6.0)
	var left_pt: Vector2 = grid_to_local(Vector2i(b.position.x, b.end.y - 1), floor_idx) + Vector2(-_half_w - 10.0, 0.0)
	var slab_drop := Vector2(0.0, 26.0)

	# Structural support stanchions connecting down to the deck below
	var prev_elev: float = get_floor_elevation_y(floor_idx - 1)
	var cur_elev: float = get_floor_elevation_y(floor_idx)
	var pillar_drop := Vector2(0.0, maxf(24.0, prev_elev - cur_elev))
	for corner in [left_pt + Vector2(18.0, 4.0), bot_pt + Vector2(0.0, -4.0), right_pt + Vector2(-18.0, 4.0)]:
		draw_line(corner + slab_drop * 0.5, corner + pillar_drop, Color("#121418", 0.85 * alpha_mult), 10.0, true)
		draw_line(corner + slab_drop * 0.5, corner + pillar_drop, Color("#C88A6B", 0.45 * alpha_mult), 2.0, true)

	# Extruded armored upper deck slab
	draw_colored_polygon(PackedVector2Array([left_pt, bot_pt, bot_pt + slab_drop, left_pt + slab_drop]), Color("#171A21", 0.96 * alpha_mult))
	draw_colored_polygon(PackedVector2Array([bot_pt, right_pt, right_pt + slab_drop, bot_pt + slab_drop]), Color("#12151B", 0.96 * alpha_mult))
	draw_colored_polygon(PackedVector2Array([top_pt, right_pt, bot_pt, left_pt]), Color("#1A1D24", 0.96 * alpha_mult))
	draw_polyline(PackedVector2Array([top_pt, right_pt, bot_pt, left_pt, top_pt]), Color("#C88A6B", 0.9 * alpha_mult), 2.6, true)
	draw_polyline(PackedVector2Array([left_pt, left_pt + slab_drop, bot_pt + slab_drop, right_pt + slab_drop, right_pt]), Color("#F4EFE6", 0.72 * alpha_mult), 2.0, true)


func _draw_floor_grid(floor_idx: int, alpha_mult: float, is_active: bool) -> void:
	var b: Rect2i = get_floor_bounds(floor_idx)
	var steel_a := Color("#4B4F57", 0.98 * alpha_mult)
	var steel_b := Color("#42464D", 0.98 * alpha_mult)
	var rust_plate := Color("#5A4A3E", 0.98 * alpha_mult)
	var seam_dark := Color("#1B1D22", 0.42 * alpha_mult)
	var rivet_brass := Color("#C88A6B", 0.46 * alpha_mult)

	# 1. Weathered riveted steel deck plates (NO bright white wireframe grid!)
	for gy in range(b.position.y, b.end.y):
		for gx in range(b.position.x, b.end.x):
			var tile := Vector2i(gx, gy)
			var h_val: int = (gx * 11 + gy * 17) % 11
			var plate_col: Color = steel_a if ((gx + gy) % 2 == 0) else steel_b
			if h_val == 0 or h_val == 5:
				plate_col = rust_plate
			draw_colored_polygon(_get_tile_polygon(tile, floor_idx), plate_col)
			var poly_seam: PackedVector2Array = _get_tile_outline(tile, floor_idx)
			draw_polyline(poly_seam, seam_dark, 1.1, true)
			if is_active and ((gx + gy) % 2 == 0):
				var tc: Vector2 = grid_to_local(tile, floor_idx)
				draw_circle(tc + Vector2(0.0, -_half_h * 0.62), 1.7, rivet_brass)
				draw_circle(tc + Vector2(0.0, _half_h * 0.62), 1.7, rivet_brass)

	# 2. Subtle dark weathered iron deck perimeter curb & crenellated catwalk trim
	var nw_c: Vector2 = grid_to_local(Vector2i(b.position.x, b.position.y), floor_idx) + Vector2(0.0, -_half_h)
	var ne_c: Vector2 = grid_to_local(Vector2i(b.end.x - 1, b.position.y), floor_idx) + Vector2(_half_w, 0.0)
	var se_c: Vector2 = grid_to_local(Vector2i(b.end.x - 1, b.end.y - 1), floor_idx) + Vector2(0.0, _half_h)
	var sw_c: Vector2 = grid_to_local(Vector2i(b.position.x, b.end.y - 1), floor_idx) + Vector2(-_half_w, 0.0)
	var rim_pts := PackedVector2Array([nw_c, ne_c, se_c, sw_c, nw_c])
	draw_polyline(rim_pts, Color("#141518", 0.95 * alpha_mult), 5.0, true)
	draw_polyline(rim_pts, Color("#7A7F88", 0.65 * alpha_mult), 1.8, true)

	# Elevated perimeter battlement merlons along the NW & NE upper deck walls (concept art silhouette!)
	if floor_idx == 0:
		for m_i in range(1, 9):
			var frac: float = float(m_i) / 9.0
			for edge_pair in [[nw_c, ne_c], [nw_c, sw_c]]:
				var mp: Vector2 = (edge_pair[0] as Vector2).lerp(edge_pair[1] as Vector2, frac)
				var merl := Rect2(mp.x - 11.0, mp.y - 22.0, 22.0, 20.0)
				draw_rect(merl, Color("#565B63", alpha_mult))
				draw_rect(Rect2(merl.position, Vector2(merl.size.x, 6.0)), Color("#6E737C", alpha_mult))
				draw_rect(merl, Color("#141518", 0.95 * alpha_mult), false, 2.2)

	# 3. Central Recessed Circular Brick-and-Iron Molten Heart Furnace Pit (drawn right in the deck center!)
	if floor_idx == 0:
		_draw_central_molten_furnace_pit(get_grid_center_local(), alpha_mult)

	# 4. Crisp Green/Red Tile Highlights ONLY while placing or previewing a building/wall!
	if is_active and _preview_active:
		var preview_fill := Color("#5ED684", 0.42) if _preview_valid else Color("#E04F4F", 0.46)
		var preview_outline := Color("#A8F5BE", 0.98) if _preview_valid else Color("#FF9494", 0.98)
		for gy in range(b.position.y, b.end.y):
			for gx in range(b.position.x, b.end.x):
				draw_polyline(_get_tile_outline(Vector2i(gx, gy), floor_idx), Color("#F4EFE6", 0.16), 1.0, true)
		for off in _preview_cells:
			var cell := _preview_origin + off
			if is_in_bounds(cell, floor_idx):
				draw_colored_polygon(_get_tile_polygon(cell, floor_idx), preview_fill)
				draw_polyline(_get_tile_outline(cell, floor_idx), preview_outline, 2.8, true)
		if _show_balance_spine:
			draw_line(nw_c, se_c, Color("#C88A6B", 0.85), 3.0, true)
	elif is_active and _preview_sponson_id.is_empty() and is_in_bounds(active_tile, floor_idx):
		# Subtle rose-gold selection bracket only on the tapped tile (no full white grid)
		draw_colored_polygon(_get_tile_polygon(active_tile, floor_idx), Color("#C88A6B", 0.22))
		draw_polyline(_get_tile_outline(active_tile, floor_idx), Color("#C88A6B", 0.85), 2.2, true)


func _draw_central_molten_furnace_pit(center: Vector2, alpha_mult: float) -> void:
	var t_sec: float = float(Time.get_ticks_msec()) * 0.001
	var pulse: float = 0.5 + 0.5 * sin(t_sec * 4.0)
	var rx: float = 112.0
	var ry: float = 56.0
	var hf_drawn: bool = SpriteAtlasHelper.draw_sprite(self, "heart_furnace", center + Vector2(0.0, -4.0), 1.0, Color(1.0, 1.0, 1.0, alpha_mult))
	if not hf_drawn:
		var outer_pts := PackedVector2Array()
		var inner_pts := PackedVector2Array()
		for i in range(20):
			var a: float = TAU * float(i) / 20.0
			outer_pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
			inner_pts.append(center + Vector2(cos(a) * (rx * 0.72), sin(a) * (ry * 0.72)))

		# Raised stone-and-iron furnace ring wall
		var wall_drop := Vector2(0.0, 18.0)
		var lower_pts := PackedVector2Array()
		for pt in outer_pts:
			lower_pts.append(pt + wall_drop)
		draw_colored_polygon(lower_pts, Color("#2E2A28", alpha_mult))
		draw_colored_polygon(outer_pts, Color("#595658", alpha_mult))
		var out_ring := PackedVector2Array(outer_pts)
		out_ring.append(outer_pts[0])
		draw_polyline(out_ring, Color("#141518", alpha_mult), 3.2, true)

		# Heavy bolted brass brackets around pit rim
		for b_i in range(8):
			var ba: float = TAU * float(b_i) / 8.0
			var bp: Vector2 = center + Vector2(cos(ba) * (rx * 0.88), sin(ba) * (ry * 0.88))
			draw_circle(bp, 5.5, Color("#141518", alpha_mult))
			draw_circle(bp, 3.6, Color("#C88A6B", alpha_mult))

		# Recessed molten coal pit glow
		draw_colored_polygon(inner_pts, Color("#B83E14", alpha_mult))
		var coal_pts := PackedVector2Array()
		for i in range(16):
			var a2: float = TAU * float(i) / 16.0
			coal_pts.append(center + Vector2(cos(a2) * (rx * 0.52), sin(a2) * (ry * 0.52)))
		draw_colored_polygon(coal_pts, Color("#F07A2A", alpha_mult))
	draw_circle(center + Vector2(0.0, -2.0), lerpf(22.0, 28.0, pulse), Color("#FFAE36", (0.42 if hf_drawn else 0.78) * alpha_mult))
	draw_circle(center + Vector2(0.0, -4.0), lerpf(12.0, 16.0, pulse), Color("#FFF2B8", (0.55 if hf_drawn else 0.92) * alpha_mult))

	# Rising molten embers & warm furnace smoke plumes
	for s_i in range(5):
		var sf: float = fmod(t_sec * 0.55 + float(s_i) * 0.2, 1.0)
		var sx: float = sin(t_sec * 2.2 + float(s_i) * 1.9) * 34.0
		var sy: float = -sf * 76.0
		draw_circle(center + Vector2(sx, sy), lerpf(8.0, 20.0, sf), Color("#E6DCCB", 0.16 * (1.0 - sf) * alpha_mult))
		draw_circle(center + Vector2(-sx * 0.8, sy * 1.1), 2.5, Color("#FFF2B8", 0.9 * (1.0 - sf) * alpha_mult))

	# Stacked weathered deck supply crates & pressurized fuel tank beside the pit
	var crate_p: Vector2 = center + Vector2(138.0, -32.0)
	if not SpriteAtlasHelper.draw_sprite(self, "crate_coal", crate_p + Vector2(18.0, 14.0), 0.72, Color(1.0, 1.0, 1.0, alpha_mult)):
		draw_rect(Rect2(crate_p, Vector2(36.0, 28.0)), Color("#6E4E34", alpha_mult))
		draw_rect(Rect2(crate_p, Vector2(36.0, 28.0)), Color("#141518", alpha_mult), false, 2.0)
		draw_line(crate_p, crate_p + Vector2(36.0, 28.0), Color("#3D2A1B", alpha_mult), 1.6)
	SpriteAtlasHelper.draw_sprite(self, "fuel_tank", center + Vector2(-132.0, -6.0), 0.72, Color(1.0, 1.0, 1.0, alpha_mult))
	SpriteAtlasHelper.draw_sprite(self, "pipe_pressure_valve", center + Vector2(-100.0, -34.0), 0.65, Color(1.0, 1.0, 1.0, alpha_mult))
	var boil_p: Vector2 = center + Vector2(-156.0, -18.0)
	draw_rect(Rect2(boil_p, Vector2(32.0, 44.0)), Color("#94603E", alpha_mult))
	draw_rect(Rect2(boil_p, Vector2(32.0, 44.0)), Color("#141518", alpha_mult), false, 2.2)
	draw_circle(boil_p + Vector2(16.0, 14.0), 6.0, Color("#F07A2A", 0.85 * alpha_mult))


func _get_tile_polygon(tile: Vector2i, floor_idx: int = 0) -> PackedVector2Array:
	var c: Vector2 = grid_to_local(tile, floor_idx)
	return PackedVector2Array([
		Vector2(c.x, c.y - _half_h),
		Vector2(c.x + _half_w, c.y),
		Vector2(c.x, c.y + _half_h),
		Vector2(c.x - _half_w, c.y),
	])


func _get_tile_outline(tile: Vector2i, floor_idx: int = 0) -> PackedVector2Array:
	var c: Vector2 = grid_to_local(tile, floor_idx)
	return PackedVector2Array([
		Vector2(c.x, c.y - _half_h),
		Vector2(c.x + _half_w, c.y),
		Vector2(c.x, c.y + _half_h),
		Vector2(c.x - _half_w, c.y),
		Vector2(c.x, c.y - _half_h),
	])


func _read_json_dict(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		push_warning("IsoDeckGrid: missing config at %s, using defaults." % path)
		return {}

	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_warning("IsoDeckGrid: unable to open %s, using defaults." % path)
		return {}

	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		return parsed as Dictionary

	push_warning("IsoDeckGrid: invalid JSON in %s, using defaults." % path)
	return {}
