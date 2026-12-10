class_name DeckWorker
extends Node2D

signal ready_for_task(worker: DeckWorker)
signal lumber_deposited(worker: DeckWorker, amount: int)
signal returned_to_deck(worker: DeckWorker)

enum WorkerState {
	EXITING_RAMP,
	WALKING_TO_TREE,
	CHOPPING,
	HAULING_TO_DECK,
	RETURNING_TO_RAMP_IDLE,
	WAITING_AT_RAMP,
	RECALLING,
}

var walk_speed: float = 155.0
var chop_duration_sec: float = 2.0
var carry_capacity: int = 10
var lumber_payout_per_trip: int = 10
var chop_interact_distance: float = 40.0
var speed_multiplier: float = 1.0

var state: WorkerState = WorkerState.EXITING_RAMP
var carried_lumber: int = 0

var _waypoints: Array[Vector2] = []
var _step_phase: float = 0.0
var _chop_elapsed: float = 0.0
var _chop_swing_phase: float = 0.0
var _facing_dir: float = 1.0

var _target_cluster: ForestTreeCluster = null
var _target_tree_index: int = -1
var _target_tree_pos: Vector2 = Vector2.ZERO
var _is_actively_chopping_tree: bool = false

var _ramp_foot_world: Vector2 = Vector2.ZERO
var _ramp_top_world: Vector2 = Vector2.ZERO
var _deck_spawn_world: Vector2 = Vector2.ZERO

var _shadow_color: Color = Color("#0B0C0E", 0.55)
var _coat_color: Color = Color("#252932")
var _head_color: Color = Color("#F4EFE6")
var _accent_color: Color = Color("#C88A6B")
var _crate_fill: Color = Color("#C88A6B")
var _crate_strap: Color = Color("#141518")
var _crate_outline: Color = Color("#F4EFE6")
var _progress_bg: Color = Color("#141518")
var _progress_fill: Color = Color("#C88A6B")
var _progress_outline: Color = Color("#F4EFE6")


func setup(
	speed: float,
	colors: Dictionary,
	harvest_cfg: Dictionary,
	deck_spawn: Vector2,
	ramp_top: Vector2,
	ramp_foot: Vector2
) -> void:
	walk_speed = maxf(20.0, speed)
	_deck_spawn_world = deck_spawn
	_ramp_top_world = ramp_top
	_ramp_foot_world = ramp_foot

	chop_duration_sec = maxf(0.25, float(harvest_cfg.get("chop_duration_sec", chop_duration_sec)))
	carry_capacity = maxi(1, int(harvest_cfg.get("worker_carry_capacity", carry_capacity)))
	lumber_payout_per_trip = maxi(1, int(harvest_cfg.get("lumber_payout_per_trip", lumber_payout_per_trip)))
	chop_interact_distance = maxf(16.0, float(harvest_cfg.get("chop_interact_distance", chop_interact_distance)))

	_shadow_color = Color(str(colors.get("worker_shadow", "#0B0C0E")), 0.55)
	_coat_color = Color(str(colors.get("worker_coat", "#252932")))
	_head_color = Color(str(colors.get("worker_head", "#F4EFE6")))
	_accent_color = Color(str(colors.get("worker_accent", "#C88A6B")))

	var h_colors_raw: Variant = harvest_cfg.get("colors", {})
	var h_colors: Dictionary = h_colors_raw if h_colors_raw is Dictionary else {}
	_crate_fill = Color(str(h_colors.get("crate_fill", "#C88A6B")))
	_crate_strap = Color(str(h_colors.get("crate_strap", "#141518")))
	_crate_outline = Color(str(h_colors.get("crate_outline", "#F4EFE6")))
	_progress_bg = Color(str(h_colors.get("progress_bg", "#141518")))
	_progress_fill = Color(str(h_colors.get("progress_fill", "#C88A6B")))
	_progress_outline = Color(str(h_colors.get("progress_outline", "#F4EFE6")))
	queue_redraw()


func start_exit_ramp() -> void:
	_clear_tree_assignment()
	state = WorkerState.EXITING_RAMP
	_waypoints = [_ramp_top_world, _ramp_foot_world]
	set_process(true)
	queue_redraw()


func assign_tree_target(cluster: ForestTreeCluster, tree_index: int, tree_world_pos: Vector2) -> void:
	_clear_tree_assignment()
	_target_cluster = cluster
	_target_tree_index = tree_index
	_target_tree_pos = tree_world_pos
	_target_cluster.claim_tree(tree_index, get_instance_id())

	var approach_dir: Vector2 = (global_position - tree_world_pos)
	if approach_dir.length_squared() < 1.0:
		approach_dir = Vector2(-1.0, 0.4)
	approach_dir = approach_dir.normalized()
	var chop_spot: Vector2 = tree_world_pos + Vector2(approach_dir.x * chop_interact_distance, approach_dir.y * chop_interact_distance * 0.65)
	_facing_dir = 1.0 if tree_world_pos.x >= chop_spot.x else -1.0

	state = WorkerState.WALKING_TO_TREE
	_waypoints = [chop_spot]
	set_process(true)
	queue_redraw()


func return_idle_to_ramp(idle_offset: Vector2) -> void:
	_clear_tree_assignment()
	state = WorkerState.RETURNING_TO_RAMP_IDLE
	var staging_spot: Vector2 = _ramp_foot_world + idle_offset
	if global_position.distance_to(staging_spot) <= 8.0:
		state = WorkerState.WAITING_AT_RAMP
		_waypoints.clear()
		set_process(false)
		queue_redraw()
		return

	_waypoints.clear()
	if global_position.y < _ramp_top_world.y - 4.0:
		_waypoints.append(_ramp_top_world)
		_waypoints.append(_ramp_foot_world)
	_waypoints.append(staging_spot)
	set_process(true)
	queue_redraw()


func cancel_and_recall() -> void:
	_clear_tree_assignment()
	state = WorkerState.RECALLING
	_waypoints.clear()

	if global_position.y > _ramp_foot_world.y + 8.0:
		_waypoints.append(_ramp_foot_world)
		_waypoints.append(_ramp_top_world)
		_waypoints.append(_deck_spawn_world)
	elif global_position.y > _ramp_top_world.y + 8.0:
		_waypoints.append(_ramp_top_world)
		_waypoints.append(_deck_spawn_world)
	else:
		_waypoints.append(_deck_spawn_world)

	set_process(true)
	queue_redraw()


func serialize_state(forest_ground: TimberForestGround) -> Dictionary:
	var cluster_idx: int = -1
	if _target_cluster != null and is_instance_valid(_target_cluster) and forest_ground != null:
		cluster_idx = forest_ground.get_cluster_index(_target_cluster)
	return {
		"position": [global_position.x, global_position.y],
		"slot_index": int(get_meta("slot_index", 0)),
		"state": int(state),
		"carried_lumber": carried_lumber,
		"chop_elapsed": _chop_elapsed,
		"target_cluster_index": cluster_idx,
		"target_tree_index": _target_tree_index,
	}


func restore_state(
	data: Dictionary,
	forest_ground: TimberForestGround,
	idle_offset: Vector2
) -> void:
	_clear_tree_assignment()
	var pos_raw: Variant = data.get("position", [global_position.x, global_position.y])
	if pos_raw is Array and (pos_raw as Array).size() >= 2:
		var arr: Array = pos_raw as Array
		global_position = Vector2(float(arr[0]), float(arr[1]))

	carried_lumber = maxi(0, int(data.get("carried_lumber", 0)))
	var saved_state: int = int(data.get("state", int(WorkerState.EXITING_RAMP)))

	match saved_state:
		WorkerState.RECALLING:
			cancel_and_recall()
		WorkerState.HAULING_TO_DECK:
			state = WorkerState.HAULING_TO_DECK
			_waypoints.clear()
			if global_position.y > _ramp_foot_world.y + 8.0:
				_waypoints.append(_ramp_foot_world)
				_waypoints.append(_ramp_top_world)
				_waypoints.append(_deck_spawn_world)
			elif global_position.y > _ramp_top_world.y + 8.0:
				_waypoints.append(_ramp_top_world)
				_waypoints.append(_deck_spawn_world)
			else:
				_waypoints.append(_deck_spawn_world)
			set_process(true)
			queue_redraw()
		WorkerState.CHOPPING, WorkerState.WALKING_TO_TREE:
			var c_idx: int = int(data.get("target_cluster_index", -1))
			var t_idx: int = int(data.get("target_tree_index", -1))
			var cluster: ForestTreeCluster = forest_ground.get_cluster_by_index(c_idx) if forest_ground != null else null
			if cluster != null and cluster.is_tree_harvestable(t_idx):
				if saved_state == WorkerState.CHOPPING:
					_target_cluster = cluster
					_target_tree_index = t_idx
					_target_tree_pos = cluster.get_tree_world_pos(t_idx)
					_target_cluster.claim_tree(t_idx, get_instance_id())
					_target_cluster.set_tree_chopping(t_idx, true)
					_is_actively_chopping_tree = true
					state = WorkerState.CHOPPING
					_chop_elapsed = clampf(float(data.get("chop_elapsed", 0.0)), 0.0, chop_duration_sec)
					_facing_dir = 1.0 if _target_tree_pos.x >= global_position.x else -1.0
					set_process(true)
					queue_redraw()
				else:
					assign_tree_target(cluster, t_idx, cluster.get_tree_world_pos(t_idx))
			else:
				ready_for_task.emit(self)
		WorkerState.WAITING_AT_RAMP, WorkerState.RETURNING_TO_RAMP_IDLE:
			return_idle_to_ramp(idle_offset)
		_:
			start_exit_ramp()


func _exit_tree() -> void:
	_clear_tree_assignment()


func _clear_tree_assignment() -> void:
	if _target_cluster != null and is_instance_valid(_target_cluster) and _target_tree_index >= 0:
		if _is_actively_chopping_tree:
			_target_cluster.set_tree_chopping(_target_tree_index, false)
		_target_cluster.release_claim(_target_tree_index, get_instance_id())
	_is_actively_chopping_tree = false
	_target_cluster = null
	_target_tree_index = -1
	_chop_elapsed = 0.0
	_chop_swing_phase = 0.0


func set_speed_multiplier(mult: float) -> void:
	speed_multiplier = clampf(mult, 0.25, 2.0)


func _process(delta: float) -> void:
	if state == WorkerState.CHOPPING:
		_process_chopping(delta)
		return

	if _waypoints.is_empty():
		_on_path_finished()
		return

	var target: Vector2 = _waypoints[0]
	var to_target: Vector2 = target - global_position
	var dist: float = to_target.length()
	var step: float = walk_speed * speed_multiplier * delta

	if absf(to_target.x) > 1.0:
		_facing_dir = 1.0 if to_target.x >= 0.0 else -1.0

	if step >= dist:
		global_position = target
		_waypoints.remove_at(0)
		if _waypoints.is_empty():
			_on_path_finished()
			return
	else:
		global_position += (to_target / dist) * step

	_step_phase = fmod(_step_phase + delta * 11.0 * speed_multiplier, TAU)
	queue_redraw()


func _process_chopping(delta: float) -> void:
	if _target_cluster == null or not is_instance_valid(_target_cluster) or not _target_cluster.is_tree_harvestable(_target_tree_index):
		_clear_tree_assignment()
		ready_for_task.emit(self)
		return

	_chop_elapsed += delta * speed_multiplier
	var prev_phase: float = _chop_swing_phase
	_chop_swing_phase = fmod(_chop_swing_phase + delta * 10.5 * speed_multiplier, TAU)
	if _chop_swing_phase < prev_phase:
		AudioManager.play_sfx("axe_chop")
	queue_redraw()

	if _chop_elapsed >= chop_duration_sec:
		var trip_amount: int = mini(carry_capacity, lumber_payout_per_trip)
		var harvested: int = _target_cluster.harvest_tree(_target_tree_index, trip_amount)
		_clear_tree_assignment()

		if harvested > 0:
			carried_lumber = harvested
			state = WorkerState.HAULING_TO_DECK
			_waypoints = [_ramp_foot_world, _ramp_top_world, _deck_spawn_world]
			set_process(true)
			queue_redraw()
		else:
			ready_for_task.emit(self)


func _on_path_finished() -> void:
	_step_phase = 0.0
	match state:
		WorkerState.EXITING_RAMP:
			set_process(false)
			queue_redraw()
			ready_for_task.emit(self)
		WorkerState.WALKING_TO_TREE:
			if _target_cluster != null and is_instance_valid(_target_cluster) and _target_cluster.is_tree_harvestable(_target_tree_index):
				state = WorkerState.CHOPPING
				_chop_elapsed = 0.0
				_chop_swing_phase = 0.0
				_facing_dir = 1.0 if _target_tree_pos.x >= global_position.x else -1.0
				_target_cluster.set_tree_chopping(_target_tree_index, true)
				_is_actively_chopping_tree = true
				set_process(true)
				queue_redraw()
			else:
				_clear_tree_assignment()
				ready_for_task.emit(self)
		WorkerState.HAULING_TO_DECK:
			var deposited: int = carried_lumber
			carried_lumber = 0
			set_process(false)
			queue_redraw()
			if deposited > 0:
				lumber_deposited.emit(self, deposited)
			else:
				start_exit_ramp()
		WorkerState.RETURNING_TO_RAMP_IDLE:
			state = WorkerState.WAITING_AT_RAMP
			set_process(false)
			queue_redraw()
		WorkerState.RECALLING:
			var recalled_lumber: int = carried_lumber
			carried_lumber = 0
			set_process(false)
			queue_redraw()
			if recalled_lumber > 0:
				lumber_deposited.emit(self, recalled_lumber)
			returned_to_deck.emit(self)
		_:
			set_process(false)
			queue_redraw()


func _draw() -> void:
	var is_walking: bool = state in [
		WorkerState.EXITING_RAMP,
		WorkerState.WALKING_TO_TREE,
		WorkerState.HAULING_TO_DECK,
		WorkerState.RETURNING_TO_RAMP_IDLE,
		WorkerState.RECALLING,
	]
	var bob: float = absf(sin(_step_phase)) * 4.0 if is_walking else 0.0
	var stride: float = sin(_step_phase) * 3.5 if is_walking else 0.0
	var lean_x: float = 0.0
	if state == WorkerState.CHOPPING:
		lean_x = sin(_chop_swing_phase) * 3.5 * _facing_dir

	# Ground shadow
	var shadow := PackedVector2Array([
		Vector2(0.0, -5.0),
		Vector2(13.0, 1.0),
		Vector2(0.0, 7.0),
		Vector2(-13.0, 1.0),
	])
	draw_colored_polygon(shadow, _shadow_color)

	# Placeholder stepping feet
	draw_circle(Vector2(-4.0 + stride, -2.0), 2.8, _coat_color)
	draw_circle(Vector2(4.0 - stride, -2.0), 2.8, _coat_color)

	# Worker coat / body
	var body := PackedVector2Array([
		Vector2(-8.0, -6.0 - bob),
		Vector2(8.0, -6.0 - bob),
		Vector2(6.5 + lean_x, -22.0 - bob),
		Vector2(-6.5 + lean_x, -22.0 - bob),
	])
	draw_colored_polygon(body, _coat_color)
	draw_polyline(PackedVector2Array([body[0], body[1], body[2], body[3], body[0]]), Color(_head_color, 0.85), 1.5, true)

	# Muted rose-gold utility harness band
	draw_line(
		Vector2(-6.0 + lean_x * 0.5, -14.0 - bob),
		Vector2(6.0 + lean_x * 0.5, -14.0 - bob),
		_accent_color,
		3.0,
		true
	)

	# Warm ivory helmet/head
	var head_pos := Vector2(lean_x, -27.5 - bob)
	draw_circle(head_pos, 6.2, _head_color)
	draw_arc(head_pos, 6.2, 0.0, TAU, 16, _accent_color, 1.5, true)

	# Chopping tool swing & progress bar
	if state == WorkerState.CHOPPING:
		var swing: float = sin(_chop_swing_phase)
		var hand_pos := Vector2(lean_x + _facing_dir * 6.0, -16.0)
		var axe_tip := hand_pos + Vector2(_facing_dir * (12.0 + swing * 5.0), -10.0 + swing * 11.0)
		draw_line(hand_pos, axe_tip, _head_color, 2.5, true)
		draw_circle(axe_tip, 3.2, _accent_color)

		# Compact progress indicator bar above worker
		var progress: float = clampf(_chop_elapsed / chop_duration_sec, 0.0, 1.0)
		var bar_w: float = 34.0
		var bar_h: float = 6.0
		var bar_pos := Vector2(-bar_w * 0.5, -45.0)
		draw_rect(Rect2(bar_pos, Vector2(bar_w, bar_h)), _progress_bg)
		if progress > 0.01:
			draw_rect(Rect2(bar_pos + Vector2(1.0, 1.0), Vector2((bar_w - 2.0) * progress, bar_h - 2.0)), _progress_fill)
		draw_rect(Rect2(bar_pos, Vector2(bar_w, bar_h)), Color(_progress_outline, 0.8), false, 1.0)

	# Visible carried Lumber crate when hauling back to the Titan deck
	if carried_lumber > 0:
		var crate_rect := Rect2(-9.5, -43.0 - bob, 19.0, 12.0)
		draw_rect(crate_rect, _crate_fill)
		draw_line(
			Vector2(crate_rect.position.x + 1.0, crate_rect.position.y + 6.0),
			Vector2(crate_rect.end.x - 1.0, crate_rect.position.y + 6.0),
			_crate_strap,
			2.0,
			true
		)
		draw_line(
			Vector2(0.0, crate_rect.position.y + 1.0),
			Vector2(0.0, crate_rect.end.y - 1.0),
			_crate_strap,
			2.0,
			true
		)
		draw_rect(crate_rect, _crate_outline, false, 1.5)
