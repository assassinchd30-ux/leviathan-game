class_name BalanceMeterBar
extends Control

var normalized_balance: float = 0.0

var _bg_color: Color = Color("#0E0F12")
var _fill_color: Color = Color("#C88A6B")
var _outline_color: Color = Color("#F4EFE6", 0.3)
var _center_tick_color: Color = Color("#F4EFE6", 0.7)
var _needle_color: Color = Color("#F4EFE6")


func set_balance(value: float) -> void:
	var clamped: float = clampf(value, -1.0, 1.0)
	if not is_equal_approx(clamped, normalized_balance):
		normalized_balance = clamped
		queue_redraw()


func _draw() -> void:
	var rect := Rect2(Vector2.ZERO, size)
	if rect.size.x <= 4.0 or rect.size.y <= 2.0:
		return

	draw_rect(rect, _bg_color)

	var mid_x: float = rect.size.x * 0.5
	var inner_half: float = mid_x - 3.0
	var fill_len: float = absf(normalized_balance) * inner_half

	if fill_len > 1.0:
		if normalized_balance < 0.0:
			draw_rect(Rect2(mid_x - fill_len, 2.0, fill_len, rect.size.y - 4.0), _fill_color)
		else:
			draw_rect(Rect2(mid_x, 2.0, fill_len, rect.size.y - 4.0), _fill_color)

	# Border and center balance tick
	draw_rect(rect, _outline_color, false, 1.0)
	draw_line(Vector2(mid_x, 0.0), Vector2(mid_x, rect.size.y), _center_tick_color, 2.0)

	# Indicator needle at current balance position
	var needle_x: float = mid_x + normalized_balance * inner_half
	draw_rect(Rect2(needle_x - 2.0, 0.0, 4.0, rect.size.y), _needle_color)
