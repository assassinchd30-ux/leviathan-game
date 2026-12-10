extends Node2D

@onready var _background: ColorRect = $BackgroundLayer/Background
@onready var _deck_grid: IsoDeckGrid = $World/IsoDeckGrid
@onready var _camera: Camera2D = $Camera2D
@onready var _safe_area_margin: SafeAreaMargin = $HudLayer/SafeAreaMargin
@onready var _tile_coord_label: Label = $HudLayer/SafeAreaMargin/TileCoordPanel/TileCoordLabel


func _ready() -> void:
	_background.color = _deck_grid.background_color
	_tile_coord_label.add_theme_color_override("font_color", _deck_grid.label_text_color)
	_safe_area_margin.set_base_padding(_deck_grid.safe_area_padding)

	_camera.position = _deck_grid.get_grid_center_global()
	_deck_grid.active_tile_changed.connect(_on_active_tile_changed)
	_on_active_tile_changed(_deck_grid.active_tile)


func _on_active_tile_changed(tile: Vector2i) -> void:
	if _deck_grid.is_in_bounds(tile):
		_tile_coord_label.text = "Tile: %d, %d" % [tile.x, tile.y]
	else:
		_tile_coord_label.text = "Tile: --"
