extends Node2D

@onready var _background: ColorRect = $BackgroundLayer/Background
@onready var _forest_ground: TimberForestGround = $World/TimberForestGround
@onready var _ysort_layer: Node2D = $World/YSortLayer
@onready var _titan_chassis: TitanChassis = $World/YSortLayer/TitanChassis
@onready var _deck_grid: IsoDeckGrid = $World/YSortLayer/TitanChassis/IsoDeckGrid
@onready var _camera: CameraController = $Camera2D
@onready var _safe_area_margin: SafeAreaMargin = $HudLayer/SafeAreaMargin
@onready var _tile_coord_label: Label = $HudLayer/SafeAreaMargin/TileCoordPanel/TileCoordLabel


func _ready() -> void:
	_background.color = _deck_grid.background_color
	_tile_coord_label.add_theme_color_override("font_color", _deck_grid.label_text_color)
	_safe_area_margin.set_base_padding(_deck_grid.safe_area_padding)

	_forest_ground.spawn_tree_clusters(_ysort_layer)
	_titan_chassis.mount_deck(_deck_grid)

	_camera.focus_world_position(_deck_grid.get_grid_center_global(), true)
	_camera.short_tap.connect(_on_camera_short_tap)
	_camera.pointer_hover.connect(_on_camera_pointer_hover)

	_deck_grid.active_tile_changed.connect(_on_active_tile_changed)
	_on_active_tile_changed(_deck_grid.active_tile)


func _on_camera_short_tap(screen_pos: Vector2) -> void:
	_deck_grid.select_tile_at_screen_pos(screen_pos)


func _on_camera_pointer_hover(screen_pos: Vector2) -> void:
	_deck_grid.select_tile_at_screen_pos(screen_pos)


func _on_active_tile_changed(tile: Vector2i) -> void:
	if _deck_grid.is_in_bounds(tile):
		_tile_coord_label.text = "Tile: %d, %d" % [tile.x, tile.y]
	else:
		_tile_coord_label.text = "Tile: --"
