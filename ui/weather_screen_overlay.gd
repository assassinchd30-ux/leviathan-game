class_name WeatherScreenOverlay
extends Control

var weather_type: String = "clear"
var is_night: bool = false
var lightning_flash: float = 0.0
var _t: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)


func sync_weather(w_type: String, night_flag: bool, flash_val: float, delta: float) -> void:
	weather_type = w_type
	is_night = night_flag
	lightning_flash = flash_val
	_t += delta
	if is_night or weather_type != "clear" or lightning_flash > 0.01:
		visible = true
		queue_redraw()
	else:
		visible = false


func _draw() -> void:
	var sz: Vector2 = size
	if sz.x <= 1.0 or sz.y <= 1.0:
		return

	# Subtle Night tint (keeps matte charcoal/ivory HUD fully crisp)
	if is_night:
		draw_rect(Rect2(Vector2.ZERO, sz), Color("#0A101E", 0.30))

	var max_streaks: int = clampi(SaveManager.get_particle_cap() / 2, 10, 48)
	if weather_type == "storm":
		draw_rect(Rect2(Vector2.ZERO, sz), Color("#101924", 0.14))
		for i in range(max_streaks):
			var seed_x: float = fmod(float(i * 137) + _t * 420.0, sz.x + 120.0) - 60.0
			var seed_y: float = fmod(float(i * 89) + _t * 780.0, sz.y + 80.0) - 40.0
			draw_line(Vector2(seed_x, seed_y), Vector2(seed_x - 12.0, seed_y + 28.0), Color("#A8D4EC", 0.34), 1.4, true)
	elif weather_type == "sandstorm":
		draw_rect(Rect2(Vector2.ZERO, sz), Color("#8C6239", 0.19))
		for i in range(max_streaks):
			var sx: float = fmod(float(i * 151) + _t * 620.0, sz.x + 140.0) - 70.0
			var sy: float = fmod(float(i * 73) + _t * 140.0, sz.y)
			draw_line(Vector2(sx, sy), Vector2(sx + 46.0, sy + 6.0), Color("#E2B986", 0.28), 2.0, true)
	elif weather_type == "blizzard":
		draw_rect(Rect2(Vector2.ZERO, sz), Color("#9BD5F0", 0.16))
		for i in range(max_streaks):
			var bx: float = fmod(float(i * 163) + _t * 360.0, sz.x + 100.0) - 50.0
			var by: float = fmod(float(i * 97) + _t * 290.0, sz.y + 60.0) - 30.0
			draw_circle(Vector2(bx, by), 2.6, Color("#F4EFE6", 0.45))

	if lightning_flash > 0.01:
		draw_rect(Rect2(Vector2.ZERO, sz), Color("#D8F4FF", lightning_flash * 0.42))
