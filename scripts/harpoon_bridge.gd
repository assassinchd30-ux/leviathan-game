class_name HarpoonBridge
extends Node2D

enum GrappleState {
	IDLE,
	FIRING_HARPOONS,
	REELING_IN,
	EXTENDING_BRIDGE,
	LOCKED,
}

signal bridge_locked

var state: GrappleState = GrappleState.IDLE
var enemy_initiated: bool = false

var _player_titan: TitanChassis = null
var _enemy_titan: EnemyTitan = null

var _fire_duration: float = 0.42
var _reel_duration: float = 0.65
var _bridge_duration: float = 0.65
var _boarding_gap: float = 240.0
var _bridge_width: float = 94.0

var _cable_color: Color = Color("#F4EFE6")
var _barb_color: Color = Color("#C88A6B")
var _bridge_deck: Color = Color("#252932")
var _bridge_tread: Color = Color("#181B22")
var _bridge_rail: Color = Color("#C88A6B")
var _bridge_outline: Color = Color("#F4EFE6")

var _phase_elapsed: float = 0.0
var _harpoon_progress: float = 0.0
var _bridge_progress: float = 0.0
var _reel_start_pos: Vector2 = Vector2.ZERO
var _reel_target_pos: Vector2 = Vector2.ZERO

var _player_edge_world: Vector2 = Vector2.ZERO
var _enemy_edge_world: Vector2 = Vector2.ZERO
var _cable_dir: Vector2 = Vector2.RIGHT


func _ready() -> void:
	visible = false
	set_process(false)


func configure(cfg: Dictionary) -> void:
	_fire_duration = maxf(0.15, float(cfg.get("harpoon_fire_duration_sec", _fire_duration)))
	_reel_duration = maxf(0.15, float(cfg.get("reel_duration_sec", _reel_duration)))
	_bridge_duration = maxf(0.15, float(cfg.get("bridge_extend_duration_sec", _bridge_duration)))
	_boarding_gap = maxf(120.0, float(cfg.get("boarding_bridge_gap", _boarding_gap)))
	_bridge_width = maxf(40.0, float(cfg.get("bridge_width", _bridge_width)))

	var colors_raw: Variant = cfg.get("colors", {})
	var colors: Dictionary = colors_raw if colors_raw is Dictionary else {}
	_cable_color = Color(str(colors.get("harpoon_cable", "#F4EFE6")))
	_barb_color = Color(str(colors.get("harpoon_barb", "#C88A6B")))
	_bridge_deck = Color(str(colors.get("bridge_deck", "#252932")))
	_bridge_tread = Color(str(colors.get("bridge_tread", "#181B22")))
	_bridge_rail = Color(str(colors.get("bridge_rail", "#C88A6B")))
	_bridge_outline = Color(str(colors.get("bridge_outline", "#F4EFE6")))


func fire_harpoons(player_titan: TitanChassis, enemy_titan: EnemyTitan, is_enemy_initiated: bool = false) -> void:
	_player_titan = player_titan
	_enemy_titan = enemy_titan
	enemy_initiated = is_enemy_initiated

	var delta_vec: Vector2 = _enemy_titan.global_position - _player_titan.global_position
	var dist: float = delta_vec.length()
	var dir: Vector2 = (delta_vec / dist) if dist > 1.0 else Vector2.RIGHT
	_cable_dir = dir

	var p_ext: Vector2 = _player_titan.get_hull_half_extents()
	var e_ext: Vector2 = _enemy_titan.get_hull_half_extents()
	var p_edge: float = _diamond_edge_distance(dir, p_ext.x, p_ext.y)
	var e_edge: float = _diamond_edge_distance(dir, e_ext.x, e_ext.y)
	var target_center_dist: float = p_edge + e_edge + _boarding_gap

	_reel_start_pos = _enemy_titan.global_position
	_reel_target_pos = _player_titan.global_position + dir * target_center_dist

	state = GrappleState.FIRING_HARPOONS
	_phase_elapsed = 0.0
	_harpoon_progress = 0.0
	_bridge_progress = 0.0
	visible = true
	set_process(true)
	AudioManager.play_sfx("harpoon_launch")
	_sync_anchor_points()
	queue_redraw()


func reset_grapple() -> void:
	state = GrappleState.IDLE
	enemy_initiated = false
	_player_titan = null
	_enemy_titan = null
	_harpoon_progress = 0.0
	_bridge_progress = 0.0
	visible = false
	set_process(false)
	queue_redraw()


func is_bridge_ready() -> bool:
	return state == GrappleState.LOCKED


func get_player_bridge_entry_world() -> Vector2:
	return _player_edge_world - _cable_dir * 26.0


func get_enemy_bridge_entry_world() -> Vector2:
	return _enemy_edge_world + _cable_dir * 26.0


func serialize_state() -> Dictionary:
	return {
		"state": int(state),
		"enemy_initiated": enemy_initiated,
		"harpoon_progress": _harpoon_progress,
		"bridge_progress": _bridge_progress,
		"phase_elapsed": _phase_elapsed,
		"reel_start_pos": [_reel_start_pos.x, _reel_start_pos.y],
		"reel_target_pos": [_reel_target_pos.x, _reel_target_pos.y],
	}


func restore_state(data: Dictionary, player_titan: TitanChassis, enemy_titan: EnemyTitan) -> void:
	var saved_state: int = int(data.get("state", int(GrappleState.IDLE)))
	if saved_state == int(GrappleState.IDLE) or player_titan == null or enemy_titan == null:
		reset_grapple()
		return

	_player_titan = player_titan
	_enemy_titan = enemy_titan
	state = saved_state as GrappleState
	enemy_initiated = bool(data.get("enemy_initiated", false))
	_harpoon_progress = clampf(float(data.get("harpoon_progress", 0.0)), 0.0, 1.0)
	_bridge_progress = clampf(float(data.get("bridge_progress", 0.0)), 0.0, 1.0)
	_phase_elapsed = maxf(0.0, float(data.get("phase_elapsed", 0.0)))

	var rs_raw: Variant = data.get("reel_start_pos", [enemy_titan.global_position.x, enemy_titan.global_position.y])
	if rs_raw is Array and (rs_raw as Array).size() >= 2:
		var arr: Array = rs_raw as Array
		_reel_start_pos = Vector2(float(arr[0]), float(arr[1]))
	else:
		_reel_start_pos = enemy_titan.global_position

	var rt_raw: Variant = data.get("reel_target_pos", [enemy_titan.global_position.x, enemy_titan.global_position.y])
	if rt_raw is Array and (rt_raw as Array).size() >= 2:
		var arr2: Array = rt_raw as Array
		_reel_target_pos = Vector2(float(arr2[0]), float(arr2[1]))
	else:
		_reel_target_pos = enemy_titan.global_position

	visible = true
	set_process(true)
	_sync_anchor_points()
	queue_redraw()


func _process(delta: float) -> void:
	if _player_titan == null or not is_instance_valid(_player_titan) or _enemy_titan == null or not is_instance_valid(_enemy_titan):
		reset_grapple()
		return

	match state:
		GrappleState.FIRING_HARPOONS:
			_phase_elapsed += delta
			_harpoon_progress = clampf(_phase_elapsed / _fire_duration, 0.0, 1.0)
			if _harpoon_progress >= 1.0:
				state = GrappleState.REELING_IN
				_phase_elapsed = 0.0
				AudioManager.play_sfx("harpoon_lock")
		GrappleState.REELING_IN:
			_phase_elapsed += delta
			var t: float = clampf(_phase_elapsed / _reel_duration, 0.0, 1.0)
			var eased: float = 1.0 - pow(1.0 - t, 3.0)
			_enemy_titan.global_position = _reel_start_pos.lerp(_reel_target_pos, eased)
			if t >= 1.0:
				_enemy_titan.global_position = _reel_target_pos
				state = GrappleState.EXTENDING_BRIDGE
				_phase_elapsed = 0.0
		GrappleState.EXTENDING_BRIDGE:
			_phase_elapsed += delta
			_bridge_progress = clampf(_phase_elapsed / _bridge_duration, 0.0, 1.0)
			if _bridge_progress >= 1.0:
				state = GrappleState.LOCKED
				AudioManager.play_sfx("bridge_drop")
				bridge_locked.emit()
		GrappleState.LOCKED:
			pass

	_sync_anchor_points()
	queue_redraw()


func _sync_anchor_points() -> void:
	if _player_titan == null or _enemy_titan == null:
		return

	var p_deck: Vector2 = _player_titan.get_deck_center_world()
	var e_deck: Vector2 = _enemy_titan.get_deck_center_world()
	var diff: Vector2 = e_deck - p_deck
	var dist: float = diff.length()
	_cable_dir = (diff / dist) if dist > 1.0 else Vector2.RIGHT

	var p_ext: Vector2 = _player_titan.get_hull_half_extents()
	var e_ext: Vector2 = _enemy_titan.get_hull_half_extents()
	var p_edge: float = _diamond_edge_distance(_cable_dir, p_ext.x, p_ext.y)
	var e_edge: float = _diamond_edge_distance(_cable_dir, e_ext.x, e_ext.y)

	_player_edge_world = p_deck + _cable_dir * maxf(10.0, p_edge - 18.0)
	_enemy_edge_world = e_deck - _cable_dir * maxf(10.0, e_edge - 18.0)

	# Keep Y-sort origin just in front of both Titans so cables & bridge sit cleanly over both hull rims
	var mid_x: float = (_player_edge_world.x + _enemy_edge_world.x) * 0.5
	var front_y: float = maxf(_player_titan.global_position.y, _enemy_titan.global_position.y) + 12.0
	global_position = Vector2(mid_x, front_y)


static func _diamond_edge_distance(dir: Vector2, hw: float, hh: float) -> float:
	var denom: float = absf(dir.x) / maxf(1.0, hw) + absf(dir.y) / maxf(1.0, hh)
	if denom <= 0.0001:
		return hw
	return 1.0 / denom


func _draw() -> void:
	if state == GrappleState.IDLE:
		return

	var p_local: Vector2 = to_local(_player_edge_world)
	var e_local: Vector2 = to_local(_enemy_edge_world)
	var span_vec: Vector2 = e_local - p_local
	var span_len: float = span_vec.length()
	if span_len < 4.0:
		return

	var dir: Vector2 = span_vec / span_len
	var perp := Vector2(-dir.y, dir.x)

	# 2 Steel (or Crimson Raider) Harpoon Cables flanking the Boarding Bridge
	var cable_offset: float = _bridge_width * 0.5 + 34.0
	var eased_harpoon: float = 1.0 - pow(1.0 - _harpoon_progress, 2.0)
	var active_cable_col: Color = Color("#E05A3F") if enemy_initiated else _cable_color
	var active_barb_col: Color = Color("#D64545") if enemy_initiated else _barb_color
	var active_rail_col: Color = Color("#C95A5A") if enemy_initiated else _bridge_rail
	var launch_dir: Vector2 = -dir if enemy_initiated else dir

	for side in [-1.0, 1.0]:
		var start_pt: Vector2 = (e_local if enemy_initiated else p_local) + perp * (side * cable_offset)
		var end_target: Vector2 = (p_local if enemy_initiated else e_local) + perp * (side * cable_offset)
		var tip_pt: Vector2 = start_pt.lerp(end_target, eased_harpoon)

		# Subtle ground shadow under taut steel cable
		draw_line(
			start_pt + Vector2(0.0, 52.0),
			tip_pt + Vector2(0.0, 52.0),
			Color("#0B0C0E", 0.32),
			4.0,
			true
		)
		# Dark cable backing + crisp core line
		draw_line(start_pt, tip_pt, Color("#141518", 0.9), 6.5, true)
		draw_line(start_pt, tip_pt, active_cable_col, 3.0, true)

		# Winch bolt on launching hull
		draw_circle(start_pt, 8.0, active_barb_col)
		draw_arc(start_pt, 8.0, 0.0, TAU, 14, active_cable_col, 1.5, true)

		# Barbed harpoon spearhead (sprite with vector fallback)
		var spear_ang: float = launch_dir.angle()
		if not SpriteAtlasHelper.draw_sprite_rotated(self, "harpoon_spear", tip_pt, spear_ang, 0.85, Color.WHITE):
			var barb_back: Vector2 = tip_pt - launch_dir * 24.0
			var barb := PackedVector2Array([
				tip_pt + launch_dir * 6.0,
				barb_back + perp * 12.0,
				barb_back + launch_dir * 5.0,
				barb_back - perp * 12.0,
			])
			draw_colored_polygon(barb, active_barb_col)
			draw_polyline(
				PackedVector2Array([barb[0], barb[1], barb[2], barb[3], barb[0]]),
				active_cable_col,
				1.5,
				true
			)

	# Heavy Steel Boarding Bridge extending between the locked decks
	if _bridge_progress > 0.01:
		var eased_bridge: float = 1.0 - pow(1.0 - _bridge_progress, 3.0)
		var origin_edge: Vector2 = e_local if enemy_initiated else p_local
		var target_edge: Vector2 = p_local if enemy_initiated else e_local
		var bridge_end: Vector2 = origin_edge.lerp(target_edge, eased_bridge)
		var half_w: float = _bridge_width * 0.5

		var b_p0: Vector2 = origin_edge - perp * half_w
		var b_p1: Vector2 = bridge_end - perp * half_w
		var b_p2: Vector2 = bridge_end + perp * half_w
		var b_p3: Vector2 = origin_edge + perp * half_w

		# Ground shadow beneath bridge
		var shadow_drop := Vector2(0.0, 62.0)
		draw_colored_polygon(
			PackedVector2Array([b_p0 + shadow_drop, b_p1 + shadow_drop, b_p2 + shadow_drop, b_p3 + shadow_drop]),
			Color("#0B0C0E", 0.42)
		)

		var bridge_tex: Texture2D = SpriteAtlasHelper.get_sprite_texture("bridge_iron_plank")
		var cur_len: float = origin_edge.distance_to(bridge_end)
		if bridge_tex != null and cur_len > 12.0:
			draw_set_transform(origin_edge, launch_dir.angle(), Vector2.ONE)
			draw_texture_rect(bridge_tex, Rect2(0.0, -half_w, cur_len, _bridge_width), true)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		else:
			# Heavy bridge steel deck surface
			var deck_poly := PackedVector2Array([b_p0, b_p1, b_p2, b_p3])
			draw_colored_polygon(deck_poly, _bridge_deck)

			# Transverse armored deck treads
			var tread_spacing: float = 24.0
			var d: float = tread_spacing
			while d < cur_len - 10.0:
				var center_pt: Vector2 = origin_edge + launch_dir * d
				draw_line(
					center_pt - perp * (half_w - 8.0),
					center_pt + perp * (half_w - 8.0),
					_bridge_tread,
					4.5,
					true
				)
				d += tread_spacing

		# Warm ivory deck outline & guide rails (crimson when enemy-initiated)
		draw_polyline(
			PackedVector2Array([b_p0, b_p1, b_p2, b_p3, b_p0]),
			_bridge_outline,
			2.0,
			true
		)
		draw_line(b_p0, b_p1, active_rail_col, 5.0, true)
		draw_line(b_p3, b_p2, active_rail_col, 5.0, true)

		# Locking deck clamps at bridge ends
		draw_line(b_p0, b_p3, active_rail_col, 4.0, true)
		if eased_bridge > 0.92:
			draw_line(b_p1, b_p2, active_rail_col, 4.0, true)
