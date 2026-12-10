class_name DestinationMarker
extends Node2D

var marker_color: Color = Color("#F4EFE6")
var accent_color: Color = Color("#C88A6B")
var base_radius_x: float = 42.0
var base_radius_y: float = 21.0

var _pulse_time: float = 0.0


func _ready() -> void:
	visible = false
	set_process(false)


func show_at(world_pos: Vector2) -> void:
	global_position = world_pos
	_pulse_time = 0.0
	visible = true
	set_process(true)
	queue_redraw()


func hide_marker() -> void:
	visible = false
	set_process(false)


func _process(delta: float) -> void:
	_pulse_time += delta * 2.4
	queue_redraw()


func _draw() -> void:
	var pulse: float = 0.5 + 0.5 * sin(_pulse_time)
	var outer_scale: float = 1.0 + pulse * 0.22
	var outer_alpha: float = lerpf(0.65, 0.22, pulse)

	# Outer pulsing 2:1 isometric diamond ring
	var outer := _diamond_outline(base_radius_x * outer_scale, base_radius_y * outer_scale)
	draw_polyline(outer, Color(marker_color, outer_alpha), 2.0, true)

	# Crisp inner 2:1 isometric diamond reticle
	var inner := _diamond_outline(base_radius_x * 0.58, base_radius_y * 0.58)
	draw_polyline(inner, Color(marker_color, 0.9), 2.0, true)

	# Subtle center point
	draw_circle(Vector2.ZERO, 4.0, Color(accent_color, 0.9))


func _diamond_outline(rx: float, ry: float) -> PackedVector2Array:
	return PackedVector2Array([
		Vector2(0.0, -ry),
		Vector2(rx, 0.0),
		Vector2(0.0, ry),
		Vector2(-rx, 0.0),
		Vector2(0.0, -ry),
	])
