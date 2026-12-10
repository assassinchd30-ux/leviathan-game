class_name PauseToggleButton
extends Button

var _ivory: Color = Color("#F4EFE6")
var _charcoal: Color = Color("#141518")


func _draw() -> void:
	var c: Vector2 = size * 0.5
	var fg: Color = _charcoal if button_pressed else _ivory
	draw_rect(Rect2(c.x - 9.0, c.y - 11.0, 6.0, 22.0), fg)
	draw_rect(Rect2(c.x + 3.0, c.y - 11.0, 6.0, 22.0), fg)
