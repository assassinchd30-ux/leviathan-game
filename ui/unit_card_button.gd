class_name UnitCardButton
extends Button

var unit_id: String = "vanguard"
var display_title: String = "VANGUARD"
var cost_label: String = "10L"
var power_val: int = 18
var active_count: int = 0
var accent_col: Color = Color("#C88A6B")
var portrait_bg: Color = Color("#242730")


func configure_card(p_id: String, p_title: String, p_cost: String, p_power: int, p_accent: Color) -> void:
	unit_id = p_id
	display_title = p_title.to_upper()
	cost_label = p_cost
	power_val = p_power
	accent_col = p_accent
	text = ""
	custom_minimum_size = Vector2(98, 108)
	focus_mode = Control.FOCUS_NONE

	var norm := StyleBoxFlat.new()
	norm.bg_color = Color("#181A1F", 0.96)
	norm.border_color = Color("#C88A6B", 0.9)
	norm.set_border_width_all(2)
	norm.set_corner_radius_all(6)
	add_theme_stylebox_override("normal", norm)

	var hov := norm.duplicate() as StyleBoxFlat
	hov.bg_color = Color("#26221E", 0.98)
	hov.border_color = Color("#F4EFE6", 0.98)
	add_theme_stylebox_override("hover", hov)

	var prs := norm.duplicate() as StyleBoxFlat
	prs.bg_color = Color("#342820", 1.0)
	prs.border_color = Color("#F07A2A", 1.0)
	add_theme_stylebox_override("pressed", prs)
	queue_redraw()


func set_active_count(cnt: int) -> void:
	if active_count != cnt:
		active_count = cnt
		queue_redraw()


func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	if w < 20.0 or h < 20.0:
		return
	var font: Font = ThemeDB.fallback_font

	# Framed weathered portrait canvas
	var p_rect := Rect2(6.0, 6.0, w - 12.0, h - 34.0)
	draw_rect(p_rect, portrait_bg)
	draw_rect(p_rect, Color("#0B0C0F"), false, 2.0)

	# Check optional custom PNG portrait in res://assets/sprites/portrait_<id>.png
	var custom_tex: Texture2D = SpriteAtlasHelper.get_sprite_texture("portrait_" + unit_id)
	if custom_tex != null:
		draw_texture_rect(custom_tex, p_rect.grow(-1.0), false)
	else:
		var c: Vector2 = p_rect.get_center() + Vector2(0.0, 6.0)
		# Atmospheric vignette glow behind bust
		draw_circle(c + Vector2(0.0, -8.0), 22.0, Color(accent_col, 0.22))
		# Shoulders / armor trenchcoat bust
		var bust := PackedVector2Array([
			c + Vector2(-24.0, 22.0),
			c + Vector2(-18.0, 2.0),
			c + Vector2(18.0, 2.0),
			c + Vector2(24.0, 22.0),
		])
		draw_colored_polygon(bust, Color("#2E333D"))
		draw_polyline(PackedVector2Array([bust[0], bust[1], bust[2], bust[3], bust[0]]), Color("#0B0C0F"), 2.2, true)
		# Brass collar / chest plate
		draw_line(c + Vector2(-14.0, 8.0), c + Vector2(14.0, 8.0), accent_col, 3.0, true)

		# Distinct dieselpunk helmet & gear silhouette per class
		var hc: Vector2 = c + Vector2(0.0, -10.0)
		draw_circle(hc, 13.0, Color("#3B404C"))
		draw_arc(hc, 13.0, 0.0, TAU, 16, Color("#0B0C0F"), 2.4, true)
		if unit_id == "vanguard":
			# Brass riveted visor + crossed blade accent
			draw_rect(Rect2(hc + Vector2(-10.0, -4.0), Vector2(20.0, 7.0)), Color("#D8A068"))
			draw_line(hc + Vector2(-8.0, 0.0), hc + Vector2(8.0, 0.0), Color("#141518"), 2.0, true)
		elif unit_id == "bulwark":
			# Heavy iron juggernaut visor slit + tower shield rim
			draw_rect(Rect2(hc + Vector2(-13.0, -9.0), Vector2(26.0, 18.0)), Color("#4B515E"))
			draw_rect(Rect2(hc + Vector2(-13.0, -9.0), Vector2(26.0, 18.0)), Color("#0B0C0F"), false, 2.2)
			draw_line(hc + Vector2(-8.0, -1.0), hc + Vector2(8.0, -1.0), Color("#F07A2A"), 2.6, true)
		elif unit_id == "rifleman":
			# Hooded marksman cowl + glowing cyan optic lens
			var hood := PackedVector2Array([hc + Vector2(0.0, -17.0), hc + Vector2(15.0, 4.0), hc + Vector2(-15.0, 4.0)])
			draw_colored_polygon(hood, Color("#2A3A44"))
			draw_polyline(PackedVector2Array([hood[0], hood[1], hood[2], hood[0]]), Color("#0B0C0F"), 2.0, true)
			draw_circle(hc + Vector2(4.0, -2.0), 3.6, Color("#5CCCE8"))
		elif unit_id == "breacher":
			# Brass gas-mask dome + twin molten goggles
			draw_circle(hc + Vector2(-4.5, -2.0), 4.0, Color("#F07A2A"))
			draw_circle(hc + Vector2(4.5, -2.0), 4.0, Color("#F07A2A"))
			draw_rect(Rect2(hc + Vector2(-5.0, 4.0), Vector2(10.0, 7.0)), Color("#C88A6B"))
		elif unit_id == "sky_drifter":
			# Aviator leather helmet + cyan flight goggles + wing tips
			draw_line(c + Vector2(-26.0, 4.0), c + Vector2(-14.0, -10.0), Color("#5CCCE8"), 2.6, true)
			draw_line(c + Vector2(26.0, 4.0), c + Vector2(14.0, -10.0), Color("#5CCCE8"), 2.6, true)
			draw_circle(hc + Vector2(-4.5, -2.0), 4.0, Color("#5CCCE8"))
			draw_circle(hc + Vector2(4.5, -2.0), 4.0, Color("#5CCCE8"))
		else:
			# Siege Harpooner brass crest & hook silhouette
			draw_line(hc + Vector2(10.0, -14.0), hc + Vector2(18.0, 12.0), Color("#F4EFE6"), 2.4, true)
			draw_circle(hc + Vector2(-4.0, -2.0), 3.5, Color("#E87A3E"))
			draw_circle(hc + Vector2(4.0, -2.0), 3.5, Color("#E87A3E"))

	if font != null:
		# Top-left Power badge & Bottom-right Active Count badge
		draw_rect(Rect2(7.0, 7.0, 28.0, 14.0), Color("#141518", 0.90))
		draw_string(font, Vector2(9.0, 18.0), str(power_val), HORIZONTAL_ALIGNMENT_LEFT, 24.0, 10, Color("#F07A2A"))

		draw_rect(Rect2(w - 30.0, p_rect.end.y - 15.0, 23.0, 14.0), Color("#141518", 0.92))
		draw_string(font, Vector2(w - 29.0, p_rect.end.y - 4.0), str(active_count), HORIZONTAL_ALIGNMENT_CENTER, 21.0, 10, Color("#F4EFE6"))

		# Class name & Cost ribbon at bottom of card
		draw_string(font, Vector2(4.0, h - 15.0), display_title, HORIZONTAL_ALIGNMENT_CENTER, w - 8.0, 9, Color("#F4EFE6"))
		draw_string(font, Vector2(4.0, h - 4.0), cost_label, HORIZONTAL_ALIGNMENT_CENTER, w - 8.0, 9, Color("#C88A6B"))
