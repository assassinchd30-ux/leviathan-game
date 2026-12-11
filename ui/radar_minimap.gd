class_name RadarMinimap
extends Control

var _world_bounds: Rect2 = Rect2(-1750.0, -1150.0, 3500.0, 2300.0)
var _refresh_interval: float = 0.1
var _elapsed: float = 0.0
var _pulse_phase: float = 0.0

var _titan_pos: Vector2 = Vector2.ZERO
var _titan_anchored: bool = false
var _gateway_pos: Vector2 = Vector2(1360.0, 0.0)
var _has_next_sector: bool = true
var _enemy_active: bool = false
var _enemy_pos: Vector2 = Vector2.ZERO
var _enemy_heading: Vector2 = Vector2.LEFT
var _outpost_active: bool = false
var _outpost_pos: Vector2 = Vector2.ZERO
var _outpost_color: Color = Color("#C88A6B")
var _outpost_raided: bool = false
var _fortress_active: bool = false
var _fortress_pos: Vector2 = Vector2.ZERO
var _fortress_destroyed: bool = false
var _fortress_siege_active: bool = false
var _scout_warning_active: bool = false
var _scout_spawn_dir: Vector2 = Vector2.RIGHT
var _rally_active: bool = false
var _rally_pos: Vector2 = Vector2.ZERO
var _player_unit_positions: Array[Vector2] = []
var _enemy_unit_positions: Array[Vector2] = []
var _supply_post_positions: Array[Vector2] = []
var _player_worker_positions: Array[Vector2] = []
var _enemy_worker_positions: Array[Vector2] = []
var _player_power: int = 0
var _player_army_count: int = 0
var _enemy_power: int = 0
var _enemy_army_count: int = 0
var _lord_name: String = ""
var _nodes: Array[Dictionary] = []

var _data_provider: Callable = Callable()


func _ready() -> void:
	set_process(false)


func configure(bounds_dict: Dictionary, refresh_sec: float, provider: Callable) -> void:
	var left: float = float(bounds_dict.get("left", -1750.0))
	var top: float = float(bounds_dict.get("top", -1150.0))
	var right: float = float(bounds_dict.get("right", 1750.0))
	var bottom: float = float(bounds_dict.get("bottom", 1150.0))
	_world_bounds = Rect2(left, top, maxf(100.0, right - left), maxf(100.0, bottom - top))
	_refresh_interval = maxf(0.05, refresh_sec)
	_data_provider = provider
	refresh_now()


func set_active(active: bool) -> void:
	set_process(active)
	if active:
		refresh_now()


func refresh_now() -> void:
	if _data_provider.is_valid():
		var snap: Variant = _data_provider.call()
		if snap is Dictionary:
			var d: Dictionary = snap as Dictionary
			_titan_pos = d.get("titan_pos", Vector2.ZERO) as Vector2
			_titan_anchored = bool(d.get("titan_anchored", false))
			_gateway_pos = d.get("gateway_pos", Vector2(1360.0, 0.0)) as Vector2
			_has_next_sector = bool(d.get("has_next_sector", true))
			_enemy_active = bool(d.get("enemy_active", false))
			_enemy_pos = d.get("enemy_pos", Vector2.ZERO) as Vector2
			var e_hdg: Variant = d.get("enemy_heading", Vector2.LEFT)
			_enemy_heading = (e_hdg as Vector2).normalized() if (e_hdg is Vector2 and (e_hdg as Vector2).length_squared() > 0.01) else Vector2.ZERO
			_outpost_active = bool(d.get("outpost_active", false))
			_outpost_pos = d.get("outpost_pos", Vector2.ZERO) as Vector2
			var o_col: Variant = d.get("outpost_color", Color("#C88A6B"))
			_outpost_color = o_col as Color if o_col is Color else Color("#C88A6B")
			_outpost_raided = bool(d.get("outpost_raided", false))
			_fortress_active = bool(d.get("fortress_active", false))
			_fortress_pos = d.get("fortress_pos", Vector2.ZERO) as Vector2
			_fortress_destroyed = bool(d.get("fortress_destroyed", false))
			_fortress_siege_active = bool(d.get("fortress_siege_active", false))
			_scout_warning_active = bool(d.get("scout_warning_active", false))
			var s_dir: Variant = d.get("scout_spawn_dir", Vector2.RIGHT)
			_scout_spawn_dir = (s_dir as Vector2).normalized() if (s_dir is Vector2 and (s_dir as Vector2).length_squared() > 0.01) else Vector2.RIGHT
			_rally_active = bool(d.get("rally_active", false))
			_rally_pos = d.get("rally_pos", Vector2.ZERO) as Vector2

			_player_power = int(d.get("player_power", 0))
			_player_army_count = int(d.get("player_army_count", 0))
			_enemy_power = int(d.get("enemy_power", 0))
			_enemy_army_count = int(d.get("enemy_army_count", 0))
			_lord_name = str(d.get("lord_name", ""))

			_player_unit_positions.clear()
			var pu_raw: Variant = d.get("player_units", [])
			if pu_raw is Array:
				for p_item in pu_raw as Array:
					if p_item is Vector2:
						_player_unit_positions.append(p_item as Vector2)

			_enemy_unit_positions.clear()
			var eu_raw: Variant = d.get("enemy_units", [])
			if eu_raw is Array:
				for e_item in eu_raw as Array:
					if e_item is Vector2:
						_enemy_unit_positions.append(e_item as Vector2)

			_supply_post_positions.clear()
			var sp_raw: Variant = d.get("supply_posts", [])
			if sp_raw is Array:
				for sp_item in sp_raw as Array:
					if sp_item is Vector2:
						_supply_post_positions.append(sp_item as Vector2)

			_player_worker_positions.clear()
			var pw_raw: Variant = d.get("player_workers", [])
			if pw_raw is Array:
				for pw_item in pw_raw as Array:
					if pw_item is Vector2:
						_player_worker_positions.append(pw_item as Vector2)

			_enemy_worker_positions.clear()
			var ew_raw: Variant = d.get("enemy_workers", [])
			if ew_raw is Array:
				for ew_item in ew_raw as Array:
					if ew_item is Vector2:
						_enemy_worker_positions.append(ew_item as Vector2)

			var raw_nodes: Variant = d.get("nodes", [])
			_nodes.clear()
			if raw_nodes is Array:
				for item in raw_nodes as Array:
					if item is Dictionary:
						_nodes.append(item as Dictionary)
	queue_redraw()


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		set_process(false)
		return
	_pulse_phase = fmod(_pulse_phase + delta * 3.8, TAU)
	_elapsed += delta
	if _elapsed >= _refresh_interval:
		_elapsed = 0.0
		refresh_now()


func _world_to_map(world_pos: Vector2, map_rect: Rect2) -> Vector2:
	var nx: float = clampf((world_pos.x - _world_bounds.position.x) / _world_bounds.size.x, 0.02, 0.98)
	var ny: float = clampf((world_pos.y - _world_bounds.position.y) / _world_bounds.size.y, 0.04, 0.96)
	return Vector2(
		map_rect.position.x + nx * map_rect.size.x,
		map_rect.position.y + ny * map_rect.size.y
	)


func _draw() -> void:
	var rect := Rect2(Vector2.ZERO, size)
	var map_rect := rect.grow(-4.0)

	# Matte charcoal circular dieselpunk radar scope with brass bezel & rotating Storm-Glass sweep
	var alert_pulse: float = 0.55 + 0.45 * sin(_pulse_phase * 2.1)
	var center: Vector2 = map_rect.get_center()
	var dial_r: float = minf(map_rect.size.x, map_rect.size.y) * 0.48
	draw_rect(rect, Color("#101215", 0.92))
	draw_circle(center, dial_r + 3.0, Color("#090A0D", 0.95))
	draw_circle(center, dial_r, Color("#14171D", 0.98))
	draw_arc(center, dial_r, 0.0, TAU, 40, Color("#D64545", 0.95 * alert_pulse) if _scout_warning_active else Color("#C88A6B", 0.88), 2.4, true)
	draw_arc(center, dial_r * 0.66, 0.0, TAU, 32, Color("#C88A6B", 0.22), 1.0, true)
	draw_arc(center, dial_r * 0.33, 0.0, TAU, 24, Color("#5CCCE8", 0.22), 1.0, true)
	draw_line(center + Vector2(-dial_r, 0.0), center + Vector2(dial_r, 0.0), Color("#F4EFE6", 0.09), 1.0)
	draw_line(center + Vector2(0.0, -dial_r), center + Vector2(0.0, dial_r), Color("#F4EFE6", 0.09), 1.0)
	var sweep_dir := Vector2(cos(_pulse_phase * 0.55), sin(_pulse_phase * 0.55))
	draw_line(center, center + sweep_dir * dial_r, Color("#5CCCE8", 0.48), 1.8, true)

	# Resource nodes (Timber = muted green, Coal = ember orange, Iron Ore = steel blue-ivory)
	var tree_col := Color("#3D6B4B", 0.8)
	var coal_col := Color("#D97A4A", 0.95)
	var ore_col := Color("#9AA8BA", 0.98)
	for entry in _nodes:
		var pos: Vector2 = _world_to_map(entry["pos"] as Vector2, map_rect)
		var kind: String = str(entry["type"])
		if kind == "tree":
			draw_circle(pos, 2.0, tree_col)
		elif kind == "coal":
			var d := PackedVector2Array([
				pos + Vector2(0.0, -3.5),
				pos + Vector2(3.5, 0.0),
				pos + Vector2(0.0, 3.5),
				pos + Vector2(-3.5, 0.0),
			])
			draw_colored_polygon(d, coal_col)
		else:
			draw_rect(Rect2(pos - Vector2(2.8, 2.8), Vector2(5.6, 5.6)), ore_col)

	# Sector Gateway directional guide & chevron beacon
	var titan_pt: Vector2 = _world_to_map(_titan_pos, map_rect)
	var gate_pt: Vector2 = _world_to_map(_gateway_pos, map_rect)
	var gate_pulse: float = 0.65 + 0.35 * sin(_pulse_phase)
	if _has_next_sector:
		draw_line(titan_pt, gate_pt, Color("#C88A6B", 0.25), 1.0, true)
	draw_circle(gate_pt, 6.5, Color("#C88A6B", 0.28 * gate_pulse))
	var chev := PackedVector2Array([
		gate_pt + Vector2(-4.0, -5.0),
		gate_pt + Vector2(4.0, 0.0),
		gate_pt + Vector2(-4.0, 5.0),
	])
	draw_polyline(chev, Color("#F4EFE6") if _has_next_sector else Color("#C88A6B", 0.65), 2.2, true)

	# Rival Culture Outpost distinct cultural star/bastion icon
	if _outpost_active:
		var out_pt: Vector2 = _world_to_map(_outpost_pos, map_rect)
		var col: Color = Color("#C95A5A", 0.7) if _outpost_raided else _outpost_color
		draw_arc(out_pt, 8.2, 0.0, TAU, 16, Color(col, 0.32 * gate_pulse), 1.3, true)
		var star := PackedVector2Array([
			out_pt + Vector2(0.0, -6.5),
			out_pt + Vector2(2.2, -2.2),
			out_pt + Vector2(6.5, 0.0),
			out_pt + Vector2(2.2, 2.2),
			out_pt + Vector2(0.0, 6.5),
			out_pt + Vector2(-2.2, 2.2),
			out_pt + Vector2(-6.5, 0.0),
			out_pt + Vector2(-2.2, -2.2),
		])
		draw_colored_polygon(star, col)
		draw_polyline(
			PackedVector2Array([star[0], star[1], star[2], star[3], star[4], star[5], star[6], star[7], star[0]]),
			Color("#F4EFE6", 0.92),
			1.1,
			true
		)
		draw_circle(out_pt, 1.8, Color("#141518") if _outpost_raided else Color("#F4EFE6"))

	# Stationary Enemy Castle / Citadel distinct crenellated fortress tower icon
	if _fortress_active:
		var fort_pt: Vector2 = _world_to_map(_fortress_pos, map_rect)
		if not _fortress_destroyed:
			draw_arc(fort_pt, 10.5, 0.0, TAU, 18, Color("#C88A6B" if _fortress_siege_active else "#C95A5A", (0.72 if _fortress_siege_active else 0.38) * gate_pulse), 1.6, true)
		var tower_fill: Color = Color("#3A3E48", 0.75) if _fortress_destroyed else Color("#B84545")
		var tower_trim: Color = Color("#C88A6B", 0.75) if _fortress_destroyed else Color("#F4EFE6", 0.96)
		var base_r := Rect2(fort_pt + Vector2(-5.5, -3.5), Vector2(11.0, 9.0))
		draw_rect(base_r, tower_fill)
		draw_rect(Rect2(fort_pt + Vector2(-5.5, -6.5), Vector2(2.8, 3.0)), tower_fill)
		draw_rect(Rect2(fort_pt + Vector2(-1.4, -6.5), Vector2(2.8, 3.0)), tower_fill)
		draw_rect(Rect2(fort_pt + Vector2(2.7, -6.5), Vector2(2.8, 3.0)), tower_fill)
		draw_rect(base_r, tower_trim, false, 1.1)
		draw_rect(Rect2(fort_pt + Vector2(-1.8, 1.2), Vector2(3.6, 4.2)), Color("#141518"))

	# Urgent Early-Warning Scout Alert incoming map-edge raid pulse & bearing arrow
	if _scout_warning_active:
		var edge_world: Vector2 = _compute_border_world_point(_scout_spawn_dir)
		var edge_pt: Vector2 = _world_to_map(edge_world, map_rect)
		var sweep_r: float = lerpf(8.0, 26.0, fmod(_pulse_phase / TAU, 1.0))
		draw_arc(edge_pt, sweep_r, 0.0, TAU, 24, Color("#E05A3F", (1.0 - fmod(_pulse_phase / TAU, 1.0)) * 0.85), 2.0, true)
		draw_line(edge_pt, titan_pt, Color("#E05A3F", 0.55 * alert_pulse), 1.6, true)
		draw_circle(edge_pt, 5.2, Color("#D64545", alert_pulse))
		draw_arc(edge_pt, 5.2, 0.0, TAU, 12, Color("#F4EFE6", 0.95), 1.3, true)

	# Active Rally Banner location marker
	if _rally_active:
		var r_pt: Vector2 = _world_to_map(_rally_pos, map_rect)
		draw_arc(r_pt, 4.5, 0.0, TAU, 12, Color("#C88A6B", 0.95), 1.4, true)

	# Live sallying ground warbands & active enemy combat units (crimson dots)
	for e_u_pos in _enemy_unit_positions:
		var ep: Vector2 = _world_to_map(e_u_pos, map_rect)
		draw_circle(ep, 2.4, Color("#E05A3F", 0.95))

	# Live deployed player squad positions (crisp warm-ivory/rose-gold dots)
	for p_u_pos in _player_unit_positions:
		var pp: Vector2 = _world_to_map(p_u_pos, map_rect)
		draw_circle(pp, 2.3, Color("#F4EFE6", 0.95))
		draw_arc(pp, 2.5, 0.0, TAU, 8, Color("#C88A6B", 0.85), 0.9, true)

	# Approaching Enemy Titan crimson blip + live march heading vector
	if _enemy_active:
		var enemy_pt: Vector2 = _world_to_map(_enemy_pos, map_rect)
		if _enemy_heading.length_squared() > 0.01:
			var h_end: Vector2 = enemy_pt + _enemy_heading * 14.0
			draw_line(enemy_pt, h_end, Color("#E05A3F", 0.92), 1.8, true)
			var perp := Vector2(-_enemy_heading.y, _enemy_heading.x)
			draw_line(h_end, h_end - _enemy_heading * 4.5 + perp * 3.0, Color("#F4EFE6", 0.9), 1.2, true)
			draw_line(h_end, h_end - _enemy_heading * 4.5 - perp * 3.0, Color("#F4EFE6", 0.9), 1.2, true)
		draw_circle(enemy_pt, 7.0, Color("#C95A5A", 0.35 * gate_pulse))
		draw_circle(enemy_pt, 4.0, Color("#D64545"))
		draw_arc(enemy_pt, 4.0, 0.0, TAU, 12, Color("#F4EFE6", 0.9), 1.2, true)

	# Buildable Supply Posts (rose-gold diamond depots)
	for sp_pos in _supply_post_positions:
		var spt: Vector2 = _world_to_map(sp_pos, map_rect)
		draw_rect(Rect2(spt - Vector2(3.5, 3.5), Vector2(7.0, 7.0)), Color("#C88A6B"))
		draw_rect(Rect2(spt - Vector2(3.5, 3.5), Vector2(7.0, 7.0)), Color("#F4EFE6", 0.9), false, 1.0)

	# Roaming Player Workers (soft cyan dots) & Enemy Lord Workers (amber-crimson dots)
	for pw_pos in _player_worker_positions:
		draw_circle(_world_to_map(pw_pos, map_rect), 1.8, Color("#7AD7F0", 0.9))
	for ew_pos in _enemy_worker_positions:
		draw_circle(_world_to_map(ew_pos, map_rect), 1.8, Color("#E89B4A", 0.9))

	# Player Titan marker
	if _titan_anchored:
		draw_arc(titan_pt, 8.5, 0.0, TAU, 16, Color("#C88A6B", 0.8), 1.5, true)
	var t_diamond := PackedVector2Array([
		titan_pt + Vector2(0.0, -5.5),
		titan_pt + Vector2(5.5, 0.0),
		titan_pt + Vector2(0.0, 5.5),
		titan_pt + Vector2(-5.5, 0.0),
	])
	draw_colored_polygon(t_diamond, Color("#F4EFE6"))
	draw_polyline(PackedVector2Array([t_diamond[0], t_diamond[1], t_diamond[2], t_diamond[3], t_diamond[0]]), Color("#C88A6B"), 1.5, true)

	# Section 6.4: Readable Visible Strength Power comparison strip at bottom of Radar
	var font: Font = ThemeDB.fallback_font
	if font != null and (_player_power > 0 or _enemy_power > 0):
		var strip := Rect2(Vector2(4.0, size.y - 20.0), Vector2(size.x - 8.0, 16.0))
		draw_rect(strip, Color("#141518", 0.92))
		draw_line(Vector2(strip.position.x, strip.position.y), Vector2(strip.end.x, strip.position.y), Color("#C88A6B", 0.55), 1.0)
		var pwr_txt: String = "YOU %d (%d)  |  FOE %d (%d)" % [_player_power, _player_army_count, _enemy_power, _enemy_army_count]
		draw_string(font, Vector2(strip.position.x + 2.0, strip.end.y - 4.0), pwr_txt, HORIZONTAL_ALIGNMENT_CENTER, strip.size.x - 4.0, 10, Color("#F4EFE6", 0.92))


func _compute_border_world_point(dir: Vector2) -> Vector2:
	var c: Vector2 = _world_bounds.get_center()
	var hw: float = _world_bounds.size.x * 0.48
	var hh: float = _world_bounds.size.y * 0.48
	var tx: float = (hw / absf(dir.x)) if absf(dir.x) > 0.001 else INF
	var ty: float = (hh / absf(dir.y)) if absf(dir.y) > 0.001 else INF
	var t: float = minf(tx, ty)
	return c + dir * t
