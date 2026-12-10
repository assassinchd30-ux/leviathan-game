class_name HighlightPulseLayer
extends Control

var _target_control: Control = null
var _callout_text: String = ""
var _pulse_phase: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func set_target_control(ctrl: Control, callout_text: String = "NEXT STEP") -> void:
	_target_control = ctrl
	_callout_text = callout_text
	visible = (_target_control != null and is_instance_valid(_target_control))
	queue_redraw()


func clear_target() -> void:
	_target_control = null
	_callout_text = ""
	visible = false
	queue_redraw()


func _process(delta: float) -> void:
	if not visible:
		return
	if _target_control == null or not is_instance_valid(_target_control) or not _target_control.is_visible_in_tree():
		visible = false
		queue_redraw()
		return
	var ts: float = maxf(0.1, Engine.time_scale)
	var dt: float = clampf(delta / ts, 0.0, 0.1)
	_pulse_phase = fmod(_pulse_phase + dt * 5.0, TAU)
	queue_redraw()


func _draw() -> void:
	if _target_control == null or not is_instance_valid(_target_control) or not _target_control.is_visible_in_tree():
		return

	var r: Rect2 = _target_control.get_global_rect()
	if r.size.x <= 2.0 or r.size.y <= 2.0:
		return

	var wave: float = 0.5 + 0.5 * sin(_pulse_phase)
	var expand: float = 4.0 + wave * 8.0
	var outer := r.grow(expand)
	var inner := r.grow(2.5)

	# Glowing rose-gold outer pulse halo + warm-ivory crisp inner frame
	draw_rect(outer, Color("#C88A6B", 0.25 + 0.45 * (1.0 - wave)), false, 4.0)
	draw_rect(inner, Color("#F4EFE6", 0.92), false, 2.4)

	# Animated corner targeting brackets
	var b_len: float = minf(16.0, minf(r.size.x, r.size.y) * 0.35)
	var bc := Color("#C88A6B", 0.98)
	var c0 := outer.position
	var c1 := Vector2(outer.end.x, outer.position.y)
	var c2 := outer.end
	var c3 := Vector2(outer.position.x, outer.end.y)
	draw_line(c0, c0 + Vector2(b_len, 0.0), bc, 3.2)
	draw_line(c0, c0 + Vector2(0.0, b_len), bc, 3.2)
	draw_line(c1, c1 + Vector2(-b_len, 0.0), bc, 3.2)
	draw_line(c1, c1 + Vector2(0.0, b_len), bc, 3.2)
	draw_line(c2, c2 + Vector2(-b_len, 0.0), bc, 3.2)
	draw_line(c2, c2 + Vector2(0.0, -b_len), bc, 3.2)
	draw_line(c3, c3 + Vector2(b_len, 0.0), bc, 3.2)
	draw_line(c3, c3 + Vector2(0.0, -b_len), bc, 3.2)

	# Compact callout pill above or below the target control
	if not _callout_text.is_empty():
		var font: Font = ThemeDB.fallback_font
		var pill_w: float = clampf(float(_callout_text.length()) * 9.5 + 24.0, 120.0, 260.0)
		var pill_h: float = 28.0
		var place_above: bool = r.position.y > 96.0
		var px: float = clampf(r.get_center().x - pill_w * 0.5, 16.0, maxf(16.0, size.x - pill_w - 16.0))
		var py: float = (outer.position.y - pill_h - 10.0) if place_above else (outer.end.y + 10.0)
		var pill := Rect2(Vector2(px, py), Vector2(pill_w, pill_h))
		draw_rect(pill, Color("#141518", 0.95))
		draw_rect(pill, Color("#C88A6B", 0.98), false, 2.0)
		if font != null:
			draw_string(font, Vector2(px, py + 19.0), _callout_text, HORIZONTAL_ALIGNMENT_CENTER, pill_w, 14, Color("#F4EFE6"))
