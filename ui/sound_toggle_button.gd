class_name SoundToggleButton
extends Button

var muted: bool = false

var _ivory: Color = Color("#F4EFE6")
var _rose: Color = Color("#C88A6B")
var _charcoal: Color = Color("#141518")


func set_muted_visual(is_muted_state: bool) -> void:
	muted = is_muted_state
	queue_redraw()


func _draw() -> void:
	var c: Vector2 = size * 0.5
	var fg: Color = _charcoal if button_pressed else _ivory
	var accent: Color = _charcoal if button_pressed else _rose

	# Speaker cone body
	var cone := PackedVector2Array([
		c + Vector2(-13.0, -5.0),
		c + Vector2(-6.0, -5.0),
		c + Vector2(2.0, -12.0),
		c + Vector2(2.0, 12.0),
		c + Vector2(-6.0, 5.0),
		c + Vector2(-13.0, 5.0),
	])
	draw_colored_polygon(cone, fg)

	if muted:
		# Crisp muted X slash in rose-gold
		draw_line(c + Vector2(6.0, -7.0), c + Vector2(15.0, 7.0), accent, 2.5, true)
		draw_line(c + Vector2(15.0, -7.0), c + Vector2(6.0, 7.0), accent, 2.5, true)
	else:
		# Crisp dual sound wave arcs in rose-gold
		draw_arc(c + Vector2(2.0, 0.0), 7.5, -0.75, 0.75, 10, accent, 2.2, true)
		draw_arc(c + Vector2(2.0, 0.0), 12.5, -0.82, 0.82, 12, accent, 2.2, true)
