class_name IsoDeckGrid
extends Node2D

signal active_tile_changed(tile: Vector2i)

const CONFIG_PATH: String = "res://data/grid_config.json"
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

var _half_w: float = 64.0
var _half_h: float = 32.0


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


func grid_to_local(tile: Vector2i) -> Vector2:
	var x: float = float(tile.x - tile.y) * _half_w
	var y: float = float(tile.x + tile.y) * _half_h
	return Vector2(x, y)


func local_to_grid(local_pos: Vector2) -> Vector2i:
	var norm_x: float = local_pos.x / _half_w
	var norm_y: float = local_pos.y / _half_h
	var gx: int = floori((norm_x + norm_y) * 0.5 + 0.5)
	var gy: int = floori((norm_y - norm_x) * 0.5 + 0.5)
	return Vector2i(gx, gy)


func screen_to_grid(screen_pos: Vector2) -> Vector2i:
	var local_pos: Vector2 = get_global_transform_with_canvas().affine_inverse() * screen_pos
	return local_to_grid(local_pos)


func is_in_bounds(tile: Vector2i) -> bool:
	return tile.x >= 0 and tile.x < grid_width and tile.y >= 0 and tile.y < grid_height


func get_grid_center_global() -> Vector2:
	var center_local := Vector2(
		float(grid_width - grid_height) * 0.5 * _half_w,
		float(grid_width + grid_height - 2) * 0.5 * _half_h
	)
	return to_global(center_local)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed:
			_update_active_tile_from_screen(touch.position)
	elif event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		_update_active_tile_from_screen(drag.position)
	elif event is InputEventMouseButton:
		var button := event as InputEventMouseButton
		if button.pressed and button.button_index == MOUSE_BUTTON_LEFT:
			_update_active_tile_from_screen(button.position)
	elif event is InputEventMouseMotion:
		var motion := event as InputEventMouseMotion
		_update_active_tile_from_screen(motion.position)


func _update_active_tile_from_screen(screen_pos: Vector2) -> void:
	var candidate: Vector2i = screen_to_grid(screen_pos)
	var next_tile: Vector2i = candidate if is_in_bounds(candidate) else INVALID_TILE
	if next_tile != active_tile:
		active_tile = next_tile
		active_tile_changed.emit(active_tile)
		queue_redraw()


func _draw() -> void:
	for gy in range(grid_height):
		for gx in range(grid_width):
			var tile := Vector2i(gx, gy)
			var diamond: PackedVector2Array = _get_tile_polygon(tile)
			draw_colored_polygon(diamond, tile_fill_color)

	if is_in_bounds(active_tile):
		draw_colored_polygon(_get_tile_polygon(active_tile), highlight_fill_color)

	for gy in range(grid_height):
		for gx in range(grid_width):
			var outline: PackedVector2Array = _get_tile_outline(Vector2i(gx, gy))
			draw_polyline(outline, tile_outline_color, outline_width, true)

	if is_in_bounds(active_tile):
		draw_polyline(
			_get_tile_outline(active_tile),
			highlight_outline_color,
			highlight_outline_width,
			true
		)


func _get_tile_polygon(tile: Vector2i) -> PackedVector2Array:
	var c: Vector2 = grid_to_local(tile)
	return PackedVector2Array([
		Vector2(c.x, c.y - _half_h),
		Vector2(c.x + _half_w, c.y),
		Vector2(c.x, c.y + _half_h),
		Vector2(c.x - _half_w, c.y),
	])


func _get_tile_outline(tile: Vector2i) -> PackedVector2Array:
	var c: Vector2 = grid_to_local(tile)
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
