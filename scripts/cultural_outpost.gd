class_name CulturalOutpost
extends Node2D

var outpost_id: String = ""
var outpost_name: String = "Cultural Outpost"
var short_name: String = "Outpost"
var hail_radius_px: float = 560.0
var core_radius_px: float = 115.0
var accent_color: Color = Color("#C88A6B")

var rep_tier_name: String = "Neutral"
var rep_tier_color: Color = Color("#F4EFE6")
var is_raided: bool = false
var is_in_range: bool = false

var _pulse_phase: float = 0.0


func setup(cfg: Dictionary, hail_radius: float, core_radius: float) -> void:
	outpost_id = str(cfg.get("id", "outpost"))
	outpost_name = str(cfg.get("name", "Cultural Outpost"))
	short_name = str(cfg.get("short_name", outpost_name))
	hail_radius_px = maxf(240.0, hail_radius)
	core_radius_px = maxf(64.0, core_radius)
	accent_color = Color(str(cfg.get("accent_color", "#C88A6B")))
	queue_redraw()


func set_status(tier_name: String, tier_color: Color, raided: bool, in_range: bool) -> void:
	var changed: bool = (
		rep_tier_name != tier_name
		or rep_tier_color != tier_color
		or is_raided != raided
		or is_in_range != in_range
	)
	rep_tier_name = tier_name
	rep_tier_color = tier_color
	is_raided = raided
	is_in_range = in_range
	if changed:
		queue_redraw()


func is_world_pos_in_hail_range(world_pos: Vector2) -> bool:
	return global_position.distance_to(world_pos) <= hail_radius_px


func _process(delta: float) -> void:
	_pulse_phase = fmod(_pulse_phase + delta * 2.6, TAU)
	if is_in_range:
		queue_redraw()


func _draw() -> void:
	SpriteAtlasHelper.draw_sprite(self, "structure_tent", Vector2(-30.0, -14.0), 0.78)
	SpriteAtlasHelper.draw_sprite(self, "structure_guard_tower", Vector2(44.0, -24.0), 0.74)
	SpriteAtlasHelper.draw_sprite(self, "structure_silo", Vector2(-46.0, -24.0), 0.7)
	var base_charcoal := Color("#16181D")
	var wall_left := Color("#232730")
	var wall_right := Color("#1B1E25")
	var ivory := Color("#F4EFE6")
	var rose := Color("#C88A6B")

	# Subtle hail perimeter ring (brightens softly when Titan is in hail range)
	var ring_alpha: float = 0.34 + 0.14 * sin(_pulse_phase) if is_in_range else 0.14
	var ring_col: Color = Color(accent_color, ring_alpha) if not is_raided else Color("#C95A5A", ring_alpha * 0.65)
	draw_arc(Vector2.ZERO, hail_radius_px, 0.0, TAU, 64, ring_col, 2.2 if is_in_range else 1.5, true)

	# Ground shadow beneath fortified outpost platform
	var shadow_poly := PackedVector2Array([
		Vector2(0.0, -54.0),
		Vector2(138.0, 12.0),
		Vector2(0.0, 74.0),
		Vector2(-138.0, 12.0),
	])
	draw_colored_polygon(shadow_poly, Color("#0A0B0E", 0.52))

	# Isometric fortified stone/iron deck platform
	var plat_top := PackedVector2Array([
		Vector2(0.0, -64.0),
		Vector2(124.0, 0.0),
		Vector2(0.0, 62.0),
		Vector2(-124.0, 0.0),
	])
	var drop := Vector2(0.0, 18.0)
	var left_flank := PackedVector2Array([plat_top[3], plat_top[2], plat_top[2] + drop, plat_top[3] + drop])
	var right_flank := PackedVector2Array([plat_top[2], plat_top[1], plat_top[1] + drop, plat_top[2] + drop])

	draw_colored_polygon(left_flank, wall_left)
	draw_colored_polygon(right_flank, wall_right)
	draw_colored_polygon(plat_top, base_charcoal)
	draw_polyline(PackedVector2Array([plat_top[0], plat_top[1], plat_top[2], plat_top[3], plat_top[0]]), Color(ivory, 0.8), 2.2, true)
	draw_polyline(PackedVector2Array([plat_top[3], plat_top[3] + drop, plat_top[2] + drop, plat_top[1] + drop, plat_top[1]]), Color(ivory, 0.65), 1.8, true)

	# Cultural accent inlay diamond
	var inlay := PackedVector2Array([
		Vector2(0.0, -40.0),
		Vector2(76.0, 0.0),
		Vector2(0.0, 38.0),
		Vector2(-76.0, 0.0),
	])
	draw_polyline(
		PackedVector2Array([inlay[0], inlay[1], inlay[2], inlay[3], inlay[0]]),
		Color(accent_color, 0.45 if is_raided else 0.85),
		2.0,
		true
	)

	# Side supply depot & watchtower
	_draw_iso_block(Vector2(-52.0, -6.0), 34.0, 17.0, 26.0, wall_left, wall_right, Color("#2A2F3A"), ivory)
	_draw_iso_block(Vector2(54.0, -4.0), 30.0, 15.0, 32.0, wall_left, wall_right, Color("#2A2F3A"), ivory)

	# Central Cultural Citadel / Trading Pavilion
	var citadel_h: float = 40.0 if is_raided else 54.0
	_draw_iso_block(Vector2(0.0, -14.0), 46.0, 23.0, citadel_h, Color("#252932"), Color("#1C1F27"), Color("#2E3340"), ivory)

	# Cultural Beacon & Banner Mast
	var mast_base := Vector2(0.0, -14.0 - citadel_h)
	var mast_top := mast_base + Vector2(0.0, -46.0)
	draw_line(mast_base, mast_top, ivory, 2.5, true)

	if not is_raided:
		# Glowing cultural beacon lantern
		draw_circle(mast_top, 11.0, Color(accent_color, 0.28))
		draw_circle(mast_top, 5.5, accent_color)
		draw_circle(mast_top, 2.5, ivory)
		# Cultural pennant flag
		var flag_pts := PackedVector2Array([
			mast_top + Vector2(2.0, 4.0),
			mast_top + Vector2(34.0, 12.0),
			mast_top + Vector2(2.0, 22.0),
		])
		draw_colored_polygon(flag_pts, accent_color)
		draw_polyline(PackedVector2Array([flag_pts[0], flag_pts[1], flag_pts[2], flag_pts[0]]), ivory, 1.4, true)
	else:
		# Charred smoke wisps over raided outpost
		draw_circle(mast_base + Vector2(-12.0, -14.0), 14.0, Color("#2A2A2E", 0.55))
		draw_circle(mast_base + Vector2(8.0, -28.0), 18.0, Color("#1E1E22", 0.45))

	# Nameplate & reputation tag below platform
	var font: Font = ThemeDB.fallback_font
	var status_str: String = "RAIDED" if is_raided else rep_tier_name.to_upper()
	var caption: String = "%s  •  %s" % [short_name.to_upper(), status_str]
	var text_size: Vector2 = font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 16)
	var pill_w: float = text_size.x + 24.0
	var pill_h: float = 28.0
	var pill_rect := Rect2(-pill_w * 0.5, 84.0, pill_w, pill_h)
	draw_rect(pill_rect, Color("#141518", 0.92))
	draw_rect(pill_rect, Color("#C95A5A") if is_raided else Color(rose, 0.85), false, 1.5)
	draw_string(
		font,
		Vector2(-text_size.x * 0.5, 84.0 + 20.0),
		caption,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		16,
		Color("#C95A5A") if is_raided else rep_tier_color
	)


func _draw_iso_block(
	base_pos: Vector2,
	hw: float,
	hh: float,
	height: float,
	col_left: Color,
	col_right: Color,
	col_roof: Color,
	outline: Color
) -> void:
	var b_top := base_pos + Vector2(0.0, -hh)
	var b_right := base_pos + Vector2(hw, 0.0)
	var b_bot := base_pos + Vector2(0.0, hh)
	var b_left := base_pos + Vector2(-hw, 0.0)
	var rise := Vector2(0.0, -height)

	var t_top := b_top + rise
	var t_right := b_right + rise
	var t_bot := b_bot + rise
	var t_left := b_left + rise

	draw_colored_polygon(PackedVector2Array([t_left, t_bot, b_bot, b_left]), col_left)
	draw_colored_polygon(PackedVector2Array([t_bot, t_right, b_right, b_bot]), col_right)
	draw_colored_polygon(PackedVector2Array([t_top, t_right, t_bot, t_left]), col_roof)

	draw_polyline(PackedVector2Array([t_top, t_right, t_bot, t_left, t_top]), Color(outline, 0.8), 1.6, true)
	draw_line(t_left, b_left, Color(outline, 0.65), 1.4, true)
	draw_line(t_bot, b_bot, Color(outline, 0.65), 1.4, true)
	draw_line(t_right, b_right, Color(outline, 0.65), 1.4, true)
