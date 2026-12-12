class_name OfficerPortrait
extends Control

var monogram: String = "BR"
var accent_color: Color = Color("#C88A6B")
var officer_role: String = ""
var portrait_sprite_id: String = ""


func set_officer(mono: String, accent: Color, role_str: String = "", p_sprite_id: String = "") -> void:
	monogram = mono.substr(0, 2).to_upper()
	accent_color = accent
	officer_role = role_str
	portrait_sprite_id = p_sprite_id
	queue_redraw()


func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	if w <= 8.0 or h <= 8.0:
		return
	var cx: float = w * 0.5
	var cy: float = h * 0.5
	var r: float = minf(w, h) * 0.46
	var cut: float = r * 0.36

	# Matte charcoal octagonal portrait frame
	var oct := PackedVector2Array([
		Vector2(cx - r + cut, cy - r),
		Vector2(cx + r - cut, cy - r),
		Vector2(cx + r, cy - r + cut),
		Vector2(cx + r, cy + r - cut),
		Vector2(cx + r - cut, cy + r),
		Vector2(cx - r + cut, cy + r),
		Vector2(cx - r, cy + r - cut),
		Vector2(cx - r, cy - r + cut),
	])
	var closed := PackedVector2Array(oct)
	closed.append(oct[0])

	draw_colored_polygon(oct, Color("#141518", 0.98))

	var tex: Texture2D = SpriteAtlasHelper.get_sprite_texture(portrait_sprite_id) if not portrait_sprite_id.is_empty() else null
	if tex != null:
		var box_r: float = r * 0.78
		var p_rect := Rect2(cx - box_r, cy - box_r, box_r * 2.0, box_r * 2.0)
		draw_texture_rect(tex, p_rect, false)
		draw_rect(p_rect, Color(accent_color, 0.85), false, 1.6)
		draw_polyline(closed, Color("#F4EFE6", 0.92), 2.2, true)
		draw_line(Vector2(cx - 10.0, cy - r + 5.0), Vector2(cx + 10.0, cy - r + 5.0), accent_color, 2.2, true)
		draw_line(Vector2(cx - 10.0, cy + r - 5.0), Vector2(cx + 10.0, cy + r - 5.0), accent_color, 2.2, true)
		return

	draw_circle(Vector2(cx, cy), r * 0.72, Color(accent_color, 0.16))
	draw_arc(Vector2(cx, cy), r * 0.72, 0.0, TAU, 24, Color(accent_color, 0.85), 2.0, true)
	draw_polyline(closed, Color("#F4EFE6", 0.9), 2.2, true)

	# Small top/bottom rose-gold corner ticks
	draw_line(Vector2(cx - 10.0, cy - r + 5.0), Vector2(cx + 10.0, cy - r + 5.0), accent_color, 2.2, true)
	draw_line(Vector2(cx - 10.0, cy + r - 5.0), Vector2(cx + 10.0, cy + r - 5.0), accent_color, 2.2, true)

	# Warm ivory officer monogram centered cleanly
	var font: Font = ThemeDB.fallback_font
	if font != null:
		var font_size: int = int(clampf(r * 0.82, 16.0, 28.0))
		var ts: Vector2 = font.get_string_size(monogram, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
		var ascent: float = font.get_ascent(font_size)
		var descent: float = font.get_descent(font_size)
		var text_pos := Vector2(cx - ts.x * 0.5, cy + (ascent - descent) * 0.5)
		draw_string(font, text_pos, monogram, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color("#F4EFE6"))
