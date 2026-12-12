class_name LyraPortrait
extends Control

var mood: String = "happy" # "happy", "neutral", "alert"
var show_badge: bool = false
var _anim_t: float = 0.0
var _blink_timer: float = 2.8
var _redraw_accum: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func set_mood(new_mood: String) -> void:
	if mood != new_mood:
		mood = new_mood
		queue_redraw()


func set_badge(active: bool) -> void:
	if show_badge != active:
		show_badge = active
		queue_redraw()


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	var ts: float = maxf(0.1, Engine.time_scale)
	var dt: float = clampf(delta / ts, 0.0, 0.1)
	_anim_t = fmod(_anim_t + dt * 2.4, TAU)
	var was_blinking: bool = _blink_timer < 0.0
	_blink_timer -= dt
	if _blink_timer <= -0.14:
		_blink_timer = randf_range(2.6, 4.8)
	var now_blinking: bool = _blink_timer < 0.0
	_redraw_accum += dt
	if _redraw_accum >= 0.08 or was_blinking != now_blinking:
		_redraw_accum = 0.0
		queue_redraw()


func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	if w <= 8.0 or h <= 8.0:
		return

	var cx: float = w * 0.5
	var cy: float = h * 0.5
	var sc: float = minf(w, h) / 68.0
	var breath: float = sin(_anim_t) * 0.9 * sc
	var is_blinking: bool = _blink_timer < 0.0

	var bg_col := Color("#141518")
	var halo_col := Color("#C88A6B", 0.22)
	var border_col := Color("#C88A6B", 0.95)
	if mood == "alert":
		halo_col = Color("#D96459", 0.26)
		border_col = Color("#E07A5F", 0.98)

	# Framed dark charcoal portrait backdrop with rose-gold filigree ring
	var rect := Rect2(Vector2.ZERO, size)
	draw_rect(rect, bg_col)
	draw_circle(Vector2(cx, cy + 2.0 * sc), 27.0 * sc, halo_col)

	var lyra_tex: Texture2D = SpriteAtlasHelper.get_sprite_texture("portrait_lyra")
	if lyra_tex != null:
		var p_tint: Color = Color("#FFD4C6") if mood == "alert" else Color.WHITE
		draw_texture_rect(lyra_tex, Rect2(Vector2(3.0, 3.0), size - Vector2(6.0, 6.0)), false, p_tint)
	else:
		draw_arc(Vector2(cx, cy), 30.0 * sc, 0.0, TAU, 28, Color("#F4EFE6", 0.12), 1.2 * sc, true)

		# Flowing dark hair back silhouette
		var hair_col := Color("#1E1D24")
		var hair_hi := Color("#4A4656")
		var hair_back := PackedVector2Array([
			Vector2(cx - 21.0 * sc, cy - 6.0 * sc + breath),
			Vector2(cx - 18.0 * sc, cy - 23.0 * sc + breath),
			Vector2(cx, cy - 27.0 * sc + breath),
			Vector2(cx + 18.0 * sc, cy - 23.0 * sc + breath),
			Vector2(cx + 21.0 * sc, cy - 6.0 * sc + breath),
			Vector2(cx + 19.0 * sc, cy + 19.0 * sc + breath),
			Vector2(cx - 19.0 * sc, cy + 19.0 * sc + breath),
		])
		draw_colored_polygon(hair_back, hair_col)

		# Coat shoulders & explorer rose-gold scarf
		var coat_col := Color("#232730")
		var scarf_col := Color("#C88A6B")
		var scarf_dark := Color("#9A654B")
		var shoulders := PackedVector2Array([
			Vector2(cx - 25.0 * sc, h),
			Vector2(cx - 19.0 * sc, cy + 17.0 * sc + breath),
			Vector2(cx + 19.0 * sc, cy + 17.0 * sc + breath),
			Vector2(cx + 25.0 * sc, h),
		])
		draw_colored_polygon(shoulders, coat_col)
		draw_line(shoulders[0], shoulders[1], Color("#F4EFE6", 0.45), 1.2 * sc, true)
		draw_line(shoulders[2], shoulders[3], Color("#F4EFE6", 0.45), 1.2 * sc, true)

		# Warm rose-gold wrapped scarf + trailing scarf tail
		var scarf := PackedVector2Array([
			Vector2(cx - 15.0 * sc, cy + 14.0 * sc + breath),
			Vector2(cx + 15.0 * sc, cy + 14.0 * sc + breath),
			Vector2(cx + 18.0 * sc, cy + 24.0 * sc + breath),
			Vector2(cx - 16.0 * sc, cy + 25.0 * sc + breath),
		])
		draw_colored_polygon(scarf, scarf_col)
		draw_line(Vector2(cx - 13.0 * sc, cy + 19.5 * sc + breath), Vector2(cx + 14.0 * sc, cy + 18.0 * sc + breath), scarf_dark, 1.8 * sc, true)
		# Brass scarf clasp
		draw_circle(Vector2(cx + 9.0 * sc, cy + 19.0 * sc + breath), 2.8 * sc, Color("#F4EFE6"))
		draw_circle(Vector2(cx + 9.0 * sc, cy + 19.0 * sc + breath), 1.6 * sc, scarf_dark)

		# Neck & warm-ivory face
		var skin := Color("#F4E6D6")
		var skin_shade := Color("#E2CBB5")
		draw_rect(Rect2(cx - 4.5 * sc, cy + 8.0 * sc + breath, 9.0 * sc, 9.0 * sc), skin_shade)
		draw_circle(Vector2(cx, cy - 1.5 * sc + breath), 14.2 * sc, skin)
		# Soft warm cheek blush
		draw_circle(Vector2(cx - 8.2 * sc, cy + 2.8 * sc + breath), 2.8 * sc, Color("#D88E7C", 0.35))
		draw_circle(Vector2(cx + 8.2 * sc, cy + 2.8 * sc + breath), 2.8 * sc, Color("#D88E7C", 0.35))

		# Expressive eyes (warm amber-gold iris + specular highlight)
		var eye_y: float = cy - 0.8 * sc + breath
		for side in [-1.0, 1.0]:
			var ex: float = cx + side * 5.6 * sc
			if is_blinking:
				draw_line(Vector2(ex - 2.8 * sc, eye_y), Vector2(ex + 2.8 * sc, eye_y), Color("#1A1920"), 1.8 * sc, true)
			else:
				draw_circle(Vector2(ex, eye_y), 2.8 * sc, Color("#1A1920"))
				draw_circle(Vector2(ex, eye_y + 0.3 * sc), 1.7 * sc, Color("#C88A6B"))
				draw_circle(Vector2(ex - 0.8 * sc, eye_y - 0.8 * sc), 0.9 * sc, Color("#F4EFE6"))
			# Eyebrow expression by mood
			var brow_y: float = eye_y - 4.6 * sc
			if mood == "alert":
				draw_line(Vector2(ex - 2.8 * sc, brow_y - side * 1.2 * sc), Vector2(ex + 2.8 * sc, brow_y + side * 1.2 * sc), hair_col, 1.5 * sc, true)
			else:
				draw_line(Vector2(ex - 2.8 * sc, brow_y), Vector2(ex + 2.8 * sc, brow_y - 0.5 * sc), hair_col, 1.4 * sc, true)

		# Expressive smile / focused mouth
		var mouth_y: float = cy + 6.5 * sc + breath
		if mood == "happy":
			draw_arc(Vector2(cx, mouth_y - 1.4 * sc), 3.6 * sc, 0.25, PI - 0.25, 10, Color("#8E5649"), 1.5 * sc, true)
		elif mood == "alert":
			draw_arc(Vector2(cx, mouth_y + 1.4 * sc), 2.6 * sc, PI + 0.4, TAU - 0.4, 8, Color("#8E5649"), 1.5 * sc, true)
		else:
			draw_line(Vector2(cx - 2.6 * sc, mouth_y), Vector2(cx + 2.6 * sc, mouth_y - 0.5 * sc), Color("#8E5649"), 1.5 * sc, true)

		# Side-swept bangs & locks framing face (convex polygons to avoid runtime earcut triangulation)
		var bangs_top := PackedVector2Array([
			Vector2(cx - 16.0 * sc, cy - 8.5 * sc + breath),
			Vector2(cx - 12.0 * sc, cy - 19.0 * sc + breath),
			Vector2(cx + 12.0 * sc, cy - 19.0 * sc + breath),
			Vector2(cx + 16.0 * sc, cy - 7.5 * sc + breath),
			Vector2(cx + 1.0 * sc, cy - 10.5 * sc + breath),
		])
		var bang_left := PackedVector2Array([
			Vector2(cx - 15.5 * sc, cy - 9.0 * sc + breath),
			Vector2(cx - 6.5 * sc, cy - 12.5 * sc + breath),
			Vector2(cx - 11.5 * sc, cy - 5.5 * sc + breath),
		])
		var bang_center := PackedVector2Array([
			Vector2(cx - 5.0 * sc, cy - 12.0 * sc + breath),
			Vector2(cx + 7.5 * sc, cy - 11.5 * sc + breath),
			Vector2(cx + 1.0 * sc, cy - 7.0 * sc + breath),
		])
		draw_colored_polygon(bangs_top, hair_col)
		draw_colored_polygon(bang_left, hair_col)
		draw_colored_polygon(bang_center, hair_col)
		draw_line(Vector2(cx - 9.0 * sc, cy - 15.0 * sc + breath), Vector2(cx - 2.0 * sc, cy - 13.0 * sc + breath), hair_hi, 1.4 * sc, true)

		# Signature Navigator Rose-Gold Brass Aviator Goggles perched on forehead
		var gog_y: float = cy - 14.5 * sc + breath
		draw_line(Vector2(cx - 16.5 * sc, gog_y), Vector2(cx + 16.5 * sc, gog_y), scarf_dark, 3.0 * sc, true)
		for side in [-1.0, 1.0]:
			var gx: float = cx + side * 6.8 * sc
			draw_circle(Vector2(gx, gog_y), 5.4 * sc, Color("#243038"))
			draw_circle(Vector2(gx - 1.4 * sc, gog_y - 1.4 * sc), 1.8 * sc, Color("#F4EFE6", 0.55))
			draw_arc(Vector2(gx, gog_y), 5.4 * sc, 0.0, TAU, 16, Color("#C88A6B"), 2.2 * sc, true)
		draw_line(Vector2(cx - 1.6 * sc, gog_y), Vector2(cx + 1.6 * sc, gog_y), Color("#F4EFE6"), 1.6 * sc, true)

	# Outer crisp rose-gold frame + ivory inner hairline
	draw_rect(rect, border_col, false, 2.2)
	draw_rect(Rect2(Vector2(2.5, 2.5), size - Vector2(5.0, 5.0)), Color("#F4EFE6", 0.25), false, 1.0)

	# Pulsing notification badge pip when new mission step is ready
	if show_badge:
		var pulse: float = 0.72 + 0.28 * sin(_anim_t * 2.5)
		var b_pos := Vector2(w - 11.0, 11.0)
		draw_circle(b_pos, 8.5 * pulse, Color("#C88A6B", 0.95))
		draw_arc(b_pos, 8.5 * pulse, 0.0, TAU, 14, Color("#F4EFE6"), 1.5, true)
		var font: Font = ThemeDB.fallback_font
		if font != null:
			draw_string(font, b_pos + Vector2(-4.0, 4.5), "!", HORIZONTAL_ALIGNMENT_CENTER, 8.0, 13, Color("#141518"))
