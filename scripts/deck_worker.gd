class_name DeckWorker
extends Node2D

signal ready_for_task(worker: DeckWorker)
signal resource_deposited(worker: DeckWorker, resource_type: String, amount: int)
signal returned_to_deck(worker: DeckWorker)
signal died(worker: DeckWorker)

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
var veteran_rank: int = 0
var veteran_xp: int = 0
var veteran_speed_multiplier: float = 1.0
var carry_bonus: int = 0

var max_hp: int = 75
var current_hp: int = 75
var is_dead: bool = false
var is_roaming_free: bool = false
var is_under_titan_hull: bool = false
var _hit_flash: float = 0.0
var _dropoff_provider: Callable = Callable()

var state: WorkerState = WorkerState.EXITING_RAMP
var carried_amount: int = 0
var carried_resource_type: String = "lumber"

var _waypoints: Array[Vector2] = []
var _step_phase: float = 0.0
var _chop_elapsed: float = 0.0
var _chop_swing_phase: float = 0.0
var _facing_dir: float = 1.0
var _stuck_timer: float = 0.0

var _target_kind: String = "tree"
var _target_cluster: ForestTreeCluster = null
var _target_tree_index: int = -1
var _target_vein: ResourceVeinNode = null
var _target_pos: Vector2 = Vector2.ZERO
var _active_harvest_duration: float = 2.0
var _active_payout: int = 10
var _active_resource_type: String = "lumber"
var _is_actively_working_node: bool = false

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
	_active_harvest_duration = chop_duration_sec
	_active_payout = mini(carry_capacity, lumber_payout_per_trip)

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
	_clear_harvest_assignment()
	state = WorkerState.EXITING_RAMP
	_waypoints = [_ramp_top_world, _ramp_foot_world]
	set_process(true)
	queue_redraw()


func assign_tree_target(cluster: ForestTreeCluster, tree_index: int, tree_world_pos: Vector2) -> void:
	_clear_harvest_assignment()
	_target_kind = "tree"
	_target_cluster = cluster
	_target_tree_index = tree_index
	_target_pos = tree_world_pos
	_active_resource_type = "lumber"
	_active_harvest_duration = chop_duration_sec
	_active_payout = mini(carry_capacity, lumber_payout_per_trip)
	_target_cluster.claim_tree(tree_index, get_instance_id())

	_begin_approach_to(tree_world_pos)


func assign_vein_target(
	vein: ResourceVeinNode,
	resource_type: String,
	mine_duration: float,
	payout: int
) -> void:
	_clear_harvest_assignment()
	_target_kind = "vein"
	_target_vein = vein
	_target_pos = vein.global_position
	_active_resource_type = resource_type
	_active_harvest_duration = maxf(0.4, mine_duration)
	_active_payout = maxi(1, payout)
	_target_vein.claim(get_instance_id())

	_begin_approach_to(vein.global_position)


func _begin_approach_to(node_world_pos: Vector2) -> void:
	var approach_dir: Vector2 = (global_position - node_world_pos)
	if approach_dir.length_squared() < 1.0:
		approach_dir = Vector2(-1.0, 0.4)
	approach_dir = approach_dir.normalized()
	var work_spot: Vector2 = node_world_pos + Vector2(approach_dir.x * chop_interact_distance, approach_dir.y * chop_interact_distance * 0.65)
	_facing_dir = 1.0 if node_world_pos.x >= work_spot.x else -1.0

	state = WorkerState.WALKING_TO_TREE
	_waypoints = [work_spot]
	set_process(true)
	queue_redraw()


func return_idle_to_ramp(idle_offset: Vector2) -> void:
	_clear_harvest_assignment()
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
	_clear_harvest_assignment()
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
	if _target_kind == "tree" and _target_cluster != null and is_instance_valid(_target_cluster) and forest_ground != null:
		cluster_idx = forest_ground.get_cluster_index(_target_cluster)
	var vein_idx: int = -1
	if _target_kind == "vein" and _target_vein != null and is_instance_valid(_target_vein) and forest_ground != null:
		vein_idx = forest_ground.get_vein_index(_target_vein)
	return {
		"position": [global_position.x, global_position.y],
		"slot_index": int(get_meta("slot_index", 0)),
		"state": int(state),
		"carried_amount": carried_amount,
		"carried_lumber": carried_amount if carried_resource_type == "lumber" else 0,
		"carried_resource_type": carried_resource_type,
		"chop_elapsed": _chop_elapsed,
		"target_kind": _target_kind,
		"target_cluster_index": cluster_idx,
		"target_tree_index": _target_tree_index,
		"target_vein_index": vein_idx,
	}


func restore_state(
	data: Dictionary,
	forest_ground: TimberForestGround,
	idle_offset: Vector2
) -> void:
	_clear_harvest_assignment()
	var pos_raw: Variant = data.get("position", [global_position.x, global_position.y])
	if pos_raw is Array and (pos_raw as Array).size() >= 2:
		var arr: Array = pos_raw as Array
		global_position = Vector2(float(arr[0]), float(arr[1]))

	carried_resource_type = str(data.get("carried_resource_type", "lumber"))
	if data.has("carried_amount"):
		carried_amount = maxi(0, int(data.get("carried_amount", 0)))
	else:
		carried_amount = maxi(0, int(data.get("carried_lumber", 0)))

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
			var kind: String = str(data.get("target_kind", "tree"))
			if kind == "vein":
				var v_idx: int = int(data.get("target_vein_index", -1))
				var vein: ResourceVeinNode = forest_ground.get_vein_by_index(v_idx) if forest_ground != null else null
				if vein != null and vein.is_harvestable():
					if saved_state == WorkerState.CHOPPING:
						_target_kind = "vein"
						_target_vein = vein
						_target_pos = vein.global_position
						_active_resource_type = vein.node_type
						_active_harvest_duration = vein.mine_duration_sec
						_active_payout = vein.payout_per_trip
						_target_vein.claim(get_instance_id())
						_target_vein.set_mining(true)
						_is_actively_working_node = true
						state = WorkerState.CHOPPING
						_chop_elapsed = clampf(float(data.get("chop_elapsed", 0.0)), 0.0, _active_harvest_duration)
						_facing_dir = 1.0 if _target_pos.x >= global_position.x else -1.0
						set_process(true)
						queue_redraw()
					else:
						assign_vein_target(vein, vein.node_type, vein.mine_duration_sec, vein.payout_per_trip)
				else:
					ready_for_task.emit(self)
			else:
				var c_idx: int = int(data.get("target_cluster_index", -1))
				var t_idx: int = int(data.get("target_tree_index", -1))
				var cluster: ForestTreeCluster = forest_ground.get_cluster_by_index(c_idx) if forest_ground != null else null
				if cluster != null and cluster.is_tree_harvestable(t_idx):
					if saved_state == WorkerState.CHOPPING:
						_target_kind = "tree"
						_target_cluster = cluster
						_target_tree_index = t_idx
						_target_pos = cluster.get_tree_world_pos(t_idx)
						_active_resource_type = "lumber"
						_active_harvest_duration = chop_duration_sec
						_active_payout = mini(carry_capacity, lumber_payout_per_trip)
						_target_cluster.claim_tree(t_idx, get_instance_id())
						_target_cluster.set_tree_chopping(t_idx, true)
						_is_actively_working_node = true
						state = WorkerState.CHOPPING
						_chop_elapsed = clampf(float(data.get("chop_elapsed", 0.0)), 0.0, _active_harvest_duration)
						_facing_dir = 1.0 if _target_pos.x >= global_position.x else -1.0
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
	_clear_harvest_assignment()


func _clear_harvest_assignment() -> void:
	if _target_kind == "tree" and _target_cluster != null and is_instance_valid(_target_cluster) and _target_tree_index >= 0:
		if _is_actively_working_node:
			_target_cluster.set_tree_chopping(_target_tree_index, false)
		_target_cluster.release_claim(_target_tree_index, get_instance_id())
	elif _target_kind == "vein" and _target_vein != null and is_instance_valid(_target_vein):
		if _is_actively_working_node:
			_target_vein.set_mining(false)
		_target_vein.release_claim(get_instance_id())

	_is_actively_working_node = false
	_target_cluster = null
	_target_tree_index = -1
	_target_vein = null
	_chop_elapsed = 0.0
	_chop_swing_phase = 0.0


func set_speed_multiplier(mult: float) -> void:
	speed_multiplier = clampf(mult, 0.25, 2.0)


func apply_veteran_stats(rank: int, xp: int, vet_speed_mult: float, extra_carry: int) -> void:
	veteran_rank = maxi(0, rank)
	veteran_xp = maxi(0, xp)
	veteran_speed_multiplier = clampf(vet_speed_mult, 1.0, 2.5)
	carry_bonus = maxi(0, extra_carry)
	queue_redraw()


func _is_current_target_valid() -> bool:
	if _target_kind == "vein":
		return _target_vein != null and is_instance_valid(_target_vein) and _target_vein.is_harvestable()
	return _target_cluster != null and is_instance_valid(_target_cluster) and _target_cluster.is_tree_harvestable(_target_tree_index)


func _process(delta: float) -> void:
	if state == WorkerState.CHOPPING:
		_process_harvesting(delta)
		return

	if _waypoints.is_empty():
		_on_path_finished()
		return

	var total_mult: float = speed_multiplier * veteran_speed_multiplier
	var target: Vector2 = _waypoints[0]
	var to_target: Vector2 = target - global_position
	var dist: float = to_target.length()
	var on_ground: bool = (state == WorkerState.WALKING_TO_TREE or state == WorkerState.HAULING_TO_DECK or state == WorkerState.RETURNING_TO_RAMP_IDLE) and not is_under_titan_hull
	var actors_cfg: Dictionary = TerrainPhysics.get_section("actors")
	var terrain_mult: float = 1.0
	if on_ground and bool(actors_cfg.get("workers_use_terrain_speed", true)):
		var floor_spd: float = float(actors_cfg.get("worker_mud_speed_floor", 0.6))
		terrain_mult = maxf(floor_spd, TerrainPhysics.get_terrain_speed_mult(global_position))
	var step: float = walk_speed * total_mult * terrain_mult * delta

	if absf(to_target.x) > 1.0:
		_facing_dir = 1.0 if to_target.x >= 0.0 else -1.0

	if on_ground:
		var desired: Vector2 = target if step >= dist else (global_position + (to_target / maxf(0.001, dist)) * step)
		if _stuck_timer < 1.2:
			var w_rad: float = float(actors_cfg.get("worker_radius", 9.0))
			var prev_pos: Vector2 = global_position
			global_position = TerrainPhysics.resolve_actor_move(prev_pos, desired, w_rad, TerrainPhysics.Mover.WORKER, target)
			if global_position.distance_to(prev_pos) < step * 0.15 and step > 0.2:
				_stuck_timer += delta
			else:
				_stuck_timer = 0.0
		else:
			global_position = desired
			if global_position.distance_to(target) <= 12.0:
				_stuck_timer = 0.0
		if global_position.distance_to(target) <= maxf(8.0, step * 0.65):
			_waypoints.remove_at(0)
			_stuck_timer = 0.0
			if _waypoints.is_empty():
				_on_path_finished()
				return
	else:
		_stuck_timer = 0.0
		if step >= dist:
			global_position = target
			_waypoints.remove_at(0)
			if _waypoints.is_empty():
				_on_path_finished()
				return
		else:
			global_position += (to_target / maxf(0.001, dist)) * step

	_step_phase = fmod(_step_phase + delta * 11.0 * total_mult * terrain_mult, TAU)
	queue_redraw()


func set_dropoff_provider(provider: Callable) -> void:
	_dropoff_provider = provider


func set_under_titan_hull(under: bool) -> void:
	if is_under_titan_hull != under:
		is_under_titan_hull = under
		queue_redraw()


func take_damage(amount: int, vfx: CombatVfxLayer = null) -> void:
	if is_dead or amount <= 0:
		return
	current_hp = maxi(0, current_hp - amount)
	_hit_flash = 0.14
	if vfx != null and is_instance_valid(vfx):
		vfx.spawn_damage_tick(global_position, amount, Color("#E07A5F"), current_hp <= 0)
	queue_redraw()
	if current_hp <= 0:
		is_dead = true
		_clear_harvest_assignment()
		died.emit(self)


func _process_harvesting(delta: float) -> void:
	if is_dead:
		return
	if _hit_flash > 0.0:
		_hit_flash = maxf(0.0, _hit_flash - delta)
	if not _is_current_target_valid():
		_clear_harvest_assignment()
		ready_for_task.emit(self)
		return

	var total_mult: float = speed_multiplier * veteran_speed_multiplier
	_chop_elapsed += delta * total_mult
	var prev_phase: float = _chop_swing_phase
	_chop_swing_phase = fmod(_chop_swing_phase + delta * 10.5 * total_mult, TAU)
	if _chop_swing_phase < prev_phase:
		AudioManager.play_sfx("worker_mine" if _target_kind == "vein" else "axe_chop")
	queue_redraw()

	if _chop_elapsed >= _active_harvest_duration:
		var res_type: String = _active_resource_type
		var trip_payout: int = _active_payout + carry_bonus
		var harvested: int = 0
		if _target_kind == "vein" and _target_vein != null and is_instance_valid(_target_vein):
			harvested = _target_vein.harvest(trip_payout)
		elif _target_cluster != null and is_instance_valid(_target_cluster):
			harvested = _target_cluster.harvest_tree(_target_tree_index, trip_payout)
		_clear_harvest_assignment()

		if harvested > 0:
			carried_amount = harvested
			carried_resource_type = res_type
			state = WorkerState.HAULING_TO_DECK
			AudioManager.play_sfx("crate_pickup", 0.85)
			if _dropoff_provider.is_valid():
				var drop_raw: Variant = _dropoff_provider.call(global_position)
				if drop_raw is Dictionary and bool((drop_raw as Dictionary).get("use_post", false)):
					_waypoints = [(drop_raw as Dictionary)["pos"] as Vector2]
				elif drop_raw is Dictionary and is_roaming_free:
					_waypoints = [(drop_raw as Dictionary)["pos"] as Vector2]
				else:
					_waypoints = [_ramp_foot_world, _ramp_top_world, _deck_spawn_world]
			else:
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
			if _is_current_target_valid():
				state = WorkerState.CHOPPING
				_chop_elapsed = 0.0
				_chop_swing_phase = 0.0
				_facing_dir = 1.0 if _target_pos.x >= global_position.x else -1.0
				if _target_kind == "vein" and _target_vein != null and is_instance_valid(_target_vein):
					_target_vein.set_mining(true)
				elif _target_cluster != null and is_instance_valid(_target_cluster):
					_target_cluster.set_tree_chopping(_target_tree_index, true)
				_is_actively_working_node = true
				set_process(true)
				queue_redraw()
			else:
				_clear_harvest_assignment()
				ready_for_task.emit(self)
		WorkerState.HAULING_TO_DECK:
			var deposited: int = carried_amount
			var dep_type: String = carried_resource_type
			carried_amount = 0
			set_process(false)
			queue_redraw()
			if deposited > 0:
				resource_deposited.emit(self, dep_type, deposited)
			elif is_roaming_free:
				ready_for_task.emit(self)
			else:
				start_exit_ramp()
		WorkerState.RETURNING_TO_RAMP_IDLE:
			state = WorkerState.WAITING_AT_RAMP
			set_process(false)
			queue_redraw()
		WorkerState.RECALLING:
			var recalled_amt: int = carried_amount
			var recalled_type: String = carried_resource_type
			carried_amount = 0
			set_process(false)
			queue_redraw()
			if recalled_amt > 0:
				resource_deposited.emit(self, recalled_type, recalled_amt)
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

	var coat_col: Color = Color("#F4EFE6") if _hit_flash > 0.0 else (Color("#4D6B8A") if is_under_titan_hull else _coat_color)
	var rim_col: Color = Color("#D8F4FF") if is_under_titan_hull else Color(_head_color, 0.85)
	var rim_w: float = 2.4 if is_under_titan_hull else 1.5

	if is_under_titan_hull:
		draw_circle(Vector2(lean_x * 0.5, -14.0 - bob), 15.0, Color("#8AD8FF", 0.24))

	# Ground shadow
	var shadow := PackedVector2Array([
		Vector2(0.0, -5.0),
		Vector2(14.0, 1.0),
		Vector2(0.0, 7.0),
		Vector2(-14.0, 1.0),
	])
	draw_colored_polygon(shadow, _shadow_color)

	var w_tint: Color = Color("#B8EAFF") if is_under_titan_hull else (Color("#FFE6CC") if _hit_flash > 0.0 else Color.WHITE)
	if carried_amount > 0 and state in [WorkerState.HAULING_TO_DECK, WorkerState.RECALLING]:
		var crate_sid: String = "supply_crate"
		if carried_resource_type == "coal":
			crate_sid = "crate_coal"
		elif carried_resource_type == "lumber" or carried_resource_type == "planks":
			crate_sid = "crate_lumber"
		elif carried_resource_type == "ore" or carried_resource_type == "steel":
			crate_sid = "crate_steel"
		SpriteAtlasHelper.draw_sprite(self, crate_sid, Vector2(-4.0 * _facing_dir, -28.0 - bob), 0.46)
	if not SpriteAtlasHelper.draw_sprite(self, "worker", Vector2(lean_x * 0.3, -bob), 1.0, w_tint):
		var ink := Color("#111317", 0.95)
		# Heavy iron-toed boots
		draw_circle(Vector2(-4.5 + stride, -2.0), 3.4, ink)
		draw_circle(Vector2(4.5 - stride, -2.0), 3.4, ink)

		# Weathered dieselpunk backpack
		var pack_r := Rect2(-10.0 * _facing_dir - 3.0, -21.0 - bob, 6.0, 12.0)
		draw_rect(pack_r, Color("#63462E"))
		draw_rect(pack_r, ink, false, 1.6)

		# Armored trenchcoat torso with broad shoulders
		var body := PackedVector2Array([
			Vector2(-9.0, -5.0 - bob),
			Vector2(9.0, -5.0 - bob),
			Vector2(8.0 + lean_x, -23.0 - bob),
			Vector2(-8.0 + lean_x, -23.0 - bob),
		])
		draw_colored_polygon(body, coat_col)
		draw_polyline(PackedVector2Array([body[0], body[1], body[2], body[3], body[0]]), rim_col if is_under_titan_hull else ink, rim_w + 0.6, true)

		# Brass shoulder pauldrons & harness strap
		draw_line(Vector2(-7.5 + lean_x, -21.5 - bob), Vector2(7.5 + lean_x, -21.5 - bob), _accent_color, 3.2, true)
		draw_line(Vector2(-6.5 + lean_x * 0.5, -14.0 - bob), Vector2(6.5 + lean_x * 0.5, -14.0 - bob), _accent_color, 2.6, true)

		# Brass-rimmed dieselpunk hard-hat & glowing amber goggles
		var head_pos := Vector2(lean_x, -28.0 - bob)
		draw_circle(head_pos, 6.8, Color("#D8F4FF") if is_under_titan_hull else Color("#4C515C"))
		draw_arc(head_pos, 6.8, 0.0, TAU, 16, rim_col if is_under_titan_hull else ink, 2.0, true)
		draw_line(head_pos + Vector2(-8.0, -1.5), head_pos + Vector2(8.0, -1.5), _accent_color, 2.4, true)
		draw_circle(head_pos + Vector2(2.4 * _facing_dir, 0.5), 2.1, Color("#F07A2A"))

	# Compact HP bar when worker is wounded by enemy raiders
	if current_hp < max_hp:
		var hbw: float = 26.0
		var hbp := Vector2(-hbw * 0.5, -39.0 - bob)
		draw_rect(Rect2(hbp, Vector2(hbw, 4.0)), Color("#141518", 0.92))
		var hfrac: float = clampf(float(current_hp) / float(maxi(1, max_hp)), 0.0, 1.0)
		draw_rect(Rect2(hbp + Vector2(1.0, 1.0), Vector2((hbw - 2.0) * hfrac, 2.0)), Color("#C88A6B"))

	# Chopping / Mining tool swing & progress bar
	if state == WorkerState.CHOPPING:
		var swing: float = sin(_chop_swing_phase)
		var hand_pos := Vector2(lean_x + _facing_dir * 6.0, -16.0)
		var tool_tip := hand_pos + Vector2(_facing_dir * (12.0 + swing * 5.0), -10.0 + swing * 11.0)
		draw_line(hand_pos, tool_tip, _head_color, 2.5, true)
		var tip_col: Color = _accent_color
		if _target_kind == "vein":
			tip_col = Color("#D97A4A") if _active_resource_type == "coal" else Color("#9AA8BA")
		draw_circle(tool_tip, 3.2, tip_col)

		var progress: float = clampf(_chop_elapsed / maxf(0.1, _active_harvest_duration), 0.0, 1.0)
		var bar_w: float = 34.0
		var bar_h: float = 6.0
		var bar_pos := Vector2(-bar_w * 0.5, -45.0)
		draw_rect(Rect2(bar_pos, Vector2(bar_w, bar_h)), _progress_bg)
		if progress > 0.01:
			draw_rect(Rect2(bar_pos + Vector2(1.0, 1.0), Vector2((bar_w - 2.0) * progress, bar_h - 2.0)), tip_col)
		draw_rect(Rect2(bar_pos, Vector2(bar_w, bar_h)), Color(_progress_outline, 0.8), false, 1.0)

	# Visible carried resource crate (Lumber, Coal, or Iron Ore)
	if carried_amount > 0:
		var fill_c: Color = _crate_fill
		var strap_c: Color = _crate_strap
		if carried_resource_type == "coal":
			fill_c = Color("#242830")
			strap_c = Color("#D97A4A")
		elif carried_resource_type == "ore":
			fill_c = Color("#7C8A9C")
			strap_c = Color("#C88A6B")

		var crate_rect := Rect2(-9.5, -43.0 - bob, 19.0, 12.0)
		draw_rect(crate_rect, fill_c)
		draw_line(
			Vector2(crate_rect.position.x + 1.0, crate_rect.position.y + 6.0),
			Vector2(crate_rect.end.x - 1.0, crate_rect.position.y + 6.0),
			strap_c,
			2.0,
			true
		)
		draw_line(
			Vector2(0.0, crate_rect.position.y + 1.0),
			Vector2(0.0, crate_rect.end.y - 1.0),
			strap_c,
			2.0,
			true
		)
		draw_rect(crate_rect, _crate_outline, false, 1.5)

	# Subtle Veteran / Master Engineer rose-gold & warm-ivory rank chevron(s) above sprite
	if veteran_rank > 0:
		var chev_y: float = (-52.0 - bob) if (carried_amount > 0 or state == WorkerState.CHOPPING) else (-39.0 - bob)
		var count: int = mini(2, veteran_rank)
		for idx in range(count):
			var cy: float = chev_y - float(idx) * 5.5
			var chev := PackedVector2Array([
				Vector2(lean_x - 6.0, cy + 3.0),
				Vector2(lean_x, cy - 2.0),
				Vector2(lean_x + 6.0, cy + 3.0),
			])
			var col: Color = _accent_color if idx == 0 else _head_color
			draw_polyline(chev, col, 2.2, true)
