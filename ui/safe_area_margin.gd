class_name SafeAreaMargin
extends MarginContainer

var base_padding: int = 24


func _ready() -> void:
	get_viewport().size_changed.connect(apply_safe_area)
	apply_safe_area()
	apply_safe_area.call_deferred()


func set_base_padding(padding: int) -> void:
	base_padding = maxi(0, padding)
	apply_safe_area()


func apply_safe_area() -> void:
	var inset_left: int = base_padding
	var inset_top: int = base_padding
	var inset_right: int = base_padding
	var inset_bottom: int = base_padding

	var safe_area: Rect2i = DisplayServer.get_display_safe_area()
	var win_pos: Vector2i = DisplayServer.window_get_position()
	var win_size: Vector2i = DisplayServer.window_get_size()
	var viewport_size: Vector2 = get_viewport().get_visible_rect().size

	if safe_area.size.x > 0 and safe_area.size.y > 0 and win_size.x > 0 and win_size.y > 0:
		var scale_x: float = viewport_size.x / float(win_size.x)
		var scale_y: float = viewport_size.y / float(win_size.y)

		var left_px: int = maxi(0, safe_area.position.x - win_pos.x)
		var top_px: int = maxi(0, safe_area.position.y - win_pos.y)
		var right_px: int = maxi(0, (win_pos.x + win_size.x) - (safe_area.position.x + safe_area.size.x))
		var bottom_px: int = maxi(0, (win_pos.y + win_size.y) - (safe_area.position.y + safe_area.size.y))

		inset_left += int(ceil(float(left_px) * scale_x))
		inset_top += int(ceil(float(top_px) * scale_y))
		inset_right += int(ceil(float(right_px) * scale_x))
		inset_bottom += int(ceil(float(bottom_px) * scale_y))

	add_theme_constant_override("margin_left", inset_left)
	add_theme_constant_override("margin_top", inset_top)
	add_theme_constant_override("margin_right", inset_right)
	add_theme_constant_override("margin_bottom", inset_bottom)
