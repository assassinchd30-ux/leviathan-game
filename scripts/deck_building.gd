class_name DeckBuilding
extends Node2D

signal production_completed(building: DeckBuilding)

var building_id: String = "sawmill"
var display_name: String = "Sawmill"
var origin_tile: Vector2i = Vector2i.ZERO
var footprint: Vector2i = Vector2i(2, 2)
var floor_index: int = 0
var rotation_steps: int = 0
var shape_offsets: Array[Vector2i] = []
var sponson_id: String = ""
var sponson_side: String = ""
var sponson_only: bool = false
var perimeter_only: bool = false
var lumber_cost: int = 20
var planks_cost: int = 0
var ore_cost: int = 0
var steel_cost: int = 0
var weight_tons: float = 12.0

var input_lumber: int = 0
var input_eggs: int = 0
var input_forage: int = 0
var input_ore: int = 0
var input_coal: float = 0.0
var output_planks: int = 0
var output_eggs: int = 0
var output_rations: int = 0
var output_steel: int = 0
var cycle_duration_sec: float = 3.5

var is_producing: bool = false
var is_utility: bool = false
var is_wall: bool = false
var cover_defense_bonus: float = 0.0
var worker_cap_bonus: int = 0
var squad_cap_bonus: int = 0
var max_food_bonus: float = 0.0
var max_lumber_bonus: int = 0
var max_planks_bonus: int = 0
var max_ore_bonus: int = 0
var max_steel_bonus: int = 0
var unlocks_market: bool = false

var _granary_food_fill: float = 0.25
var _granary_wood_fill: float = 0.25
var _granary_metal_fill: float = 0.15

# Structural integrity & reactive raid damage/wrecked rubble state
var max_hp: int = 180
var current_hp: int = 180
var is_disabled: bool = false
var repair_duration_sec: float = 18.0
var _repair_timer: float = 0.0
var _hit_flash: float = 0.0
var _smoke_phase: float = 0.0

# Turret & Auto-Defense parameters (Section 8.1)
var is_turret: bool = false
var is_heavy_cannon: bool = false
var turret_range: float = 1450.0
var turret_damage: int = 14
var burst_shots: int = 3
var burst_shot_interval: float = 0.14
var fire_cooldown: float = 2.1
var ammo_coal_per_burst: float = 1.0
var ammo_steel_every_n_bursts: int = 3
var turn_speed_rad: float = 5.0
var target_priority: String = "nearest" # "nearest", "strongest", "weakest"
var upgrade_level: int = 1
var max_upgrade_level: int = 3
var crew_stationed: bool = false
var crew_bonus_mult: float = 1.25
var show_range_circle: bool = false
var no_ammo_flag: bool = false

var _turret_angle: float = 0.0
var _fire_cooldown_remaining: float = 0.0
var _burst_shots_left: int = 0
var _burst_timer: float = 0.0
var _burst_counter: int = 0
var _muzzle_flash: float = 0.0

var _tile_width: float = 128.0
var _tile_height: float = 64.0
var _cycle_elapsed: float = 0.0
var _anim_phase: float = 0.0

var _roof_color: Color = Color("#2A2E37")
var _wall_left: Color = Color("#1E2229")
var _wall_right: Color = Color("#171A20")
var _outline_color: Color = Color("#F4EFE6")
var _accent_color: Color = Color("#C88A6B")
var _saw_blade_color: Color = Color("#F4EFE6")
var _furnace_glow: Color = Color("#E07A48")
var _tracer_color: Color = Color("#F4EFE6")
var _progress_bg: Color = Color("#141518")
var _progress_fill: Color = Color("#C88A6B")


func setup(
	id: String,
	origin: Vector2i,
	cfg: Dictionary,
	tile_w: float,
	tile_h: float,
	p_floor_index: int = 0,
	p_rotation_steps: int = 0,
	p_shape_offsets: Array[Vector2i] = [],
	p_sponson_id: String = "",
	p_sponson_side: String = ""
) -> void:
	building_id = id
	origin_tile = origin
	_tile_width = tile_w
	_tile_height = tile_h
	floor_index = maxi(0, p_floor_index)
	rotation_steps = posmod(p_rotation_steps, 4)
	sponson_id = p_sponson_id
	sponson_side = p_sponson_side

	display_name = str(cfg.get("display_name", id.capitalize()))
	if not p_shape_offsets.is_empty():
		shape_offsets = p_shape_offsets.duplicate()
	else:
		var base_cells: Array[Vector2i] = IsoDeckGrid.parse_shape_cells(
			cfg.get("cells", []),
			int(cfg.get("footprint_x", 2)),
			int(cfg.get("footprint_y", 2))
		)
		shape_offsets = IsoDeckGrid.rotate_shape_cells(base_cells, rotation_steps)
	footprint = IsoDeckGrid.get_shape_extents(shape_offsets)

	sponson_only = bool(cfg.get("sponson_only", false))
	perimeter_only = bool(cfg.get("perimeter_only", false))
	lumber_cost = maxi(0, int(cfg.get("lumber_cost", 0)))
	planks_cost = maxi(0, int(cfg.get("planks_cost", 0)))
	ore_cost = maxi(0, int(cfg.get("ore_cost", 0)))
	steel_cost = maxi(0, int(cfg.get("steel_cost", 0)))
	weight_tons = maxf(0.0, float(cfg.get("weight_tons", 10.0)))

	input_lumber = maxi(0, int(cfg.get("input_lumber", 0)))
	input_eggs = maxi(0, int(cfg.get("input_eggs", 0)))
	input_forage = maxi(0, int(cfg.get("input_forage", 0)))
	input_ore = maxi(0, int(cfg.get("input_ore", 0)))
	input_coal = maxf(0.0, float(cfg.get("input_coal", 0.0)))
	output_planks = maxi(0, int(cfg.get("output_planks", 0)))
	output_eggs = maxi(0, int(cfg.get("output_eggs", 0)))
	output_rations = maxi(0, int(cfg.get("output_rations", 0)))
	output_steel = maxi(0, int(cfg.get("output_steel", 0)))
	cycle_duration_sec = maxf(0.4, float(cfg.get("cycle_duration_sec", 3.5)))

	is_utility = bool(cfg.get("is_utility", false))
	is_wall = bool(cfg.get("is_wall", id == "obsidian_wall"))
	cover_defense_bonus = clampf(float(cfg.get("cover_defense_bonus", 0.35 if is_wall else 0.0)), 0.0, 0.75)
	worker_cap_bonus = maxi(0, int(cfg.get("worker_cap_bonus", 0)))
	squad_cap_bonus = maxi(0, int(cfg.get("squad_cap_bonus", 0)))
	max_food_bonus = maxf(0.0, float(cfg.get("max_food_bonus", 0.0)))
	max_lumber_bonus = maxi(0, int(cfg.get("max_lumber_bonus", 0)))
	max_planks_bonus = maxi(0, int(cfg.get("max_planks_bonus", 0)))
	max_ore_bonus = maxi(0, int(cfg.get("max_ore_bonus", 0)))
	max_steel_bonus = maxi(0, int(cfg.get("max_steel_bonus", 0)))
	unlocks_market = bool(cfg.get("unlocks_market", false))

	is_turret = bool(cfg.get("is_turret", false))
	is_heavy_cannon = bool(cfg.get("is_heavy_cannon", false))
	var default_hp: int = 260 if is_wall else (170 if is_heavy_cannon else (140 if is_turret else (240 if (id == "heavy_armory" or id == "granary_stockpile") else 180)))
	max_hp = maxi(40, int(cfg.get("max_hp", default_hp)))
	current_hp = max_hp
	is_disabled = false
	_repair_timer = 0.0
	_hit_flash = 0.0
	_smoke_phase = randf_range(0.0, TAU)
	turret_range = maxf(240.0, float(cfg.get("range_px", turret_range)))
	turret_damage = maxi(1, int(cfg.get("damage_per_shot", turret_damage)))
	burst_shots = maxi(1, int(cfg.get("burst_shots", burst_shots)))
	burst_shot_interval = maxf(0.06, float(cfg.get("burst_shot_interval_sec", burst_shot_interval)))
	fire_cooldown = maxf(0.3, float(cfg.get("fire_cooldown_sec", fire_cooldown)))
	ammo_coal_per_burst = maxf(0.0, float(cfg.get("ammo_coal_per_burst", ammo_coal_per_burst)))
	ammo_steel_every_n_bursts = maxi(0, int(cfg.get("ammo_steel_every_n_bursts", ammo_steel_every_n_bursts)))

	if sponson_side == "port":
		_turret_angle = PI
	elif sponson_side == "starboard":
		_turret_angle = 0.0

	var colors_raw: Variant = cfg.get("colors", {})
	var colors: Dictionary = colors_raw if colors_raw is Dictionary else {}
	_roof_color = Color(str(colors.get("roof", "#2A2E37")))
	_wall_left = Color(str(colors.get("wall_left", "#1E2229")))
	_wall_right = Color(str(colors.get("wall_right", "#171A20")))
	_outline_color = Color(str(colors.get("outline", "#F4EFE6")))
	_accent_color = Color(str(colors.get("accent", "#C88A6B")))
	_saw_blade_color = Color(str(colors.get("saw_blade", "#F4EFE6")))
	_furnace_glow = Color(str(colors.get("furnace_glow", "#E07A48")))
	_tracer_color = Color(str(colors.get("tracer", "#F4EFE6")))
	_progress_bg = Color(str(colors.get("progress_bg", "#141518")))
	_progress_fill = Color(str(colors.get("progress_fill", "#C88A6B")))

	set_process(false)
	queue_redraw()


func take_building_damage(amount: int, vfx_layer: CombatVfxLayer = null, repair_sec: float = 18.0) -> bool:
	if is_disabled or amount <= 0:
		return false
	current_hp = maxi(0, current_hp - amount)
	_hit_flash = 0.16
	if vfx_layer != null and is_instance_valid(vfx_layer):
		vfx_layer.spawn_damage_tick(global_position + Vector2(0.0, -32.0), amount, Color("#E07A48"), amount >= 24)
		if vfx_layer.has_method("spawn_sparks"):
			vfx_layer.spawn_sparks(global_position + Vector2(0.0, -24.0), 0.72)
	if current_hp <= 0:
		is_disabled = true
		is_producing = false
		_burst_shots_left = 0
		repair_duration_sec = maxf(6.0, repair_sec)
		_repair_timer = repair_duration_sec
		set_process(false)
		AudioManager.play_sfx("explosion_heavy", 0.95)
		queue_redraw()
		return true
	AudioManager.play_sfx("hull_impact", 0.75)
	queue_redraw()
	return false


func repair_now() -> void:
	is_disabled = false
	current_hp = max_hp
	_repair_timer = 0.0
	_hit_flash = 0.0
	queue_redraw()


func tick_repair(delta: float) -> bool:
	var needs_redraw: bool = false
	if _hit_flash > 0.0:
		_hit_flash = maxf(0.0, _hit_flash - delta)
		needs_redraw = true

	var recovered: bool = false
	if is_disabled:
		_smoke_phase = fmod(_smoke_phase + delta * 2.8, TAU)
		_repair_timer = maxf(0.0, _repair_timer - delta)
		needs_redraw = true
		if _repair_timer <= 0.0:
			is_disabled = false
			current_hp = max_hp
			recovered = true
	elif current_hp < max_hp:
		# Slow passive deck-crew patching outside wrecked state
		if randf() < delta * 0.35:
			current_hp = mini(max_hp, current_hp + 2)
			needs_redraw = true

	if needs_redraw:
		queue_redraw()
	return recovered


func set_granary_fill(food_ratio: float, wood_ratio: float, metal_ratio: float) -> void:
	var nf: float = clampf(food_ratio, 0.0, 1.0)
	var nw: float = clampf(wood_ratio, 0.0, 1.0)
	var nm: float = clampf(metal_ratio, 0.0, 1.0)
	if absf(nf - _granary_food_fill) >= 0.03 or absf(nw - _granary_wood_fill) >= 0.03 or absf(nm - _granary_metal_fill) >= 0.03:
		_granary_food_fill = nf
		_granary_wood_fill = nw
		_granary_metal_fill = nm
		queue_redraw()


func get_occupied_tiles() -> Array[Vector2i]:
	var tiles: Array[Vector2i] = []
	for off in shape_offsets:
		tiles.append(origin_tile + off)
	return tiles


func start_cycle() -> void:
	if is_producing or is_turret:
		return
	is_producing = true
	_cycle_elapsed = 0.0
	if building_id == "sawmill":
		AudioManager.play_sfx("sawmill_buzz")
	set_process(true)
	queue_redraw()


func cycle_target_priority() -> String:
	match target_priority:
		"nearest":
			target_priority = "strongest"
		"strongest":
			target_priority = "weakest"
		_:
			target_priority = "nearest"
	queue_redraw()
	return target_priority


func apply_upgrade(hp_scale: float = 0.28, dmg_scale: float = 0.22) -> bool:
	if upgrade_level >= max_upgrade_level:
		return false
	upgrade_level += 1
	var prev_max: int = max_hp
	max_hp = maxi(max_hp + 25, int(round(float(max_hp) * (1.0 + hp_scale))))
	current_hp = mini(max_hp, current_hp + (max_hp - prev_max))
	if is_turret:
		turret_damage = maxi(turret_damage + 3, int(round(float(turret_damage) * (1.0 + dmg_scale))))
	queue_redraw()
	return true


func tick_turret(
	delta: float,
	enemy_units: Array[CombatUnit],
	enemy_titan: EnemyTitan,
	vfx_layer: CombatVfxLayer,
	consume_ammo_cb: Callable,
	enemy_fortress: EnemyFortress = null,
	sponson_tower_bonus_range: float = 280.0,
	dmg_multiplier: float = 1.0,
	player_units: Array[CombatUnit] = [],
	enemy_workers: Array[EnemyWorker] = []
) -> void:
	if not is_turret or is_disabled:
		return

	var redraw_needed: bool = false
	if _muzzle_flash > 0.0:
		_muzzle_flash = maxf(0.0, _muzzle_flash - delta)
		redraw_needed = true

	if _fire_cooldown_remaining > 0.0:
		_fire_cooldown_remaining = maxf(0.0, _fire_cooldown_remaining - delta)

	var turret_origin: Vector2 = to_global(Vector2(0.0, -34.0))

	# Crew station bonus (Section 8.1): nearby friendly soldier/hero boosts damage & turn speed!
	var now_crewed: bool = false
	for pu in player_units:
		if is_instance_valid(pu) and not pu.is_dead and turret_origin.distance_to(pu.global_position) <= 155.0:
			now_crewed = true
			break
	if now_crewed != crew_stationed:
		crew_stationed = now_crewed
		redraw_needed = true

	var target_unit: CombatUnit = null
	var target_enemy_worker: EnemyWorker = null
	var target_world: Vector2 = Vector2.ZERO
	var target_fortress_tower_idx: int = -1
	var target_fortress_keep: bool = false
	var has_target: bool = false

	# Priority 1: Enemy boarders / castle garrison using Nearest, Strongest, or Weakest mode!
	var best_score: float = INF
	var max_r_sq: float = turret_range * turret_range
	for eu in enemy_units:
		if not is_instance_valid(eu) or eu.is_dead:
			continue
		var d_sq: float = turret_origin.distance_squared_to(eu.global_position)
		if d_sq > max_r_sq:
			continue
		var score: float = d_sq
		if target_priority == "strongest":
			score = -float(eu.current_hp) * 1000.0 + sqrt(d_sq)
		elif target_priority == "weakest":
			score = float(eu.current_hp) * 1000.0 + sqrt(d_sq)
		if score < best_score:
			best_score = score
			target_unit = eu
			target_world = eu.global_position + Vector2(0.0, -18.0)
			has_target = true

	# Priority 1b: Roaming Enemy Lord Workers within turret range (cripple enemy economy!)
	if not has_target and not enemy_workers.is_empty():
		var best_w_d2: float = max_r_sq
		for ew in enemy_workers:
			if not is_instance_valid(ew) or ew.is_dead:
				continue
			var wd2: float = turret_origin.distance_squared_to(ew.global_position)
			if wd2 <= best_w_d2:
				best_w_d2 = wd2
				target_enemy_worker = ew
				target_world = ew.global_position + Vector2(0.0, -14.0)
				has_target = true

	# Priority 2: Approaching or grappled Enemy Titan within range
	if not has_target and enemy_titan != null and is_instance_valid(enemy_titan) and enemy_titan.current_hp > 0:
		var furnace_pos: Vector2 = enemy_titan.get_furnace_world_pos()
		var titan_dist: float = turret_origin.distance_to(furnace_pos)
		if titan_dist <= turret_range + enemy_titan.hull_half_width * 0.65:
			target_world = furnace_pos + Vector2(randf_range(-40.0, 40.0), randf_range(-20.0, 20.0))
			has_target = true

	# Priority 3: Bombard active Enemy Castle defensive cannon towers (then Keep) during siege approach
	if not has_target and enemy_fortress != null and is_instance_valid(enemy_fortress) and not enemy_fortress.is_destroyed:
		var siege_weapon_range: float = turret_range + sponson_tower_bonus_range
		var tower_info: Dictionary = enemy_fortress.find_live_tower_target(turret_origin)
		if not tower_info.is_empty():
			var t_pos: Vector2 = tower_info["world_pos"] as Vector2
			if turret_origin.distance_to(t_pos) <= siege_weapon_range:
				target_fortress_tower_idx = int(tower_info["index"])
				target_world = t_pos
				has_target = true
		if not has_target:
			var keep_pos: Vector2 = enemy_fortress.get_keep_world_pos()
			if turret_origin.distance_to(keep_pos) <= siege_weapon_range:
				target_fortress_keep = true
				target_world = keep_pos
				has_target = true

	if has_target:
		var desired_angle: float = (target_world - turret_origin).angle()
		if not is_equal_approx(_turret_angle, desired_angle):
			var eff_turn: float = turn_speed_rad * (1.25 if crew_stationed else 1.0)
			_turret_angle = lerp_angle(_turret_angle, desired_angle, clampf(delta * eff_turn, 0.0, 1.0))
			redraw_needed = true

	var eff_dmg_mult: float = dmg_multiplier * (crew_bonus_mult if crew_stationed else 1.0)
	if _burst_shots_left > 0:
		_burst_timer -= delta
		if _burst_timer <= 0.0:
			if has_target:
				_fire_turret_round(turret_origin, target_world, target_unit, target_enemy_worker, enemy_titan, enemy_fortress, target_fortress_tower_idx, target_fortress_keep, eff_dmg_mult, vfx_layer)
				_burst_shots_left -= 1
				_burst_timer = burst_shot_interval
				redraw_needed = true
			else:
				_burst_shots_left = 0
	elif has_target and _fire_cooldown_remaining <= 0.0:
		var next_burst_num: int = _burst_counter + 1
		var steel_needed: int = 1 if (ammo_steel_every_n_bursts > 0 and (next_burst_num % ammo_steel_every_n_bursts) == 0) else 0
		if consume_ammo_cb.is_valid() and bool(consume_ammo_cb.call(ammo_coal_per_burst, steel_needed)):
			no_ammo_flag = false
			_burst_counter = next_burst_num
			_fire_turret_round(turret_origin, target_world, target_unit, target_enemy_worker, enemy_titan, enemy_fortress, target_fortress_tower_idx, target_fortress_keep, eff_dmg_mult, vfx_layer)
			_burst_shots_left = maxi(0, burst_shots - 1)
			_burst_timer = burst_shot_interval
			_fire_cooldown_remaining = fire_cooldown / (1.15 if crew_stationed else 1.0)
			redraw_needed = true
		else:
			if not no_ammo_flag:
				no_ammo_flag = true
				redraw_needed = true

	if redraw_needed:
		queue_redraw()


func _fire_turret_round(
	origin_world: Vector2,
	target_world: Vector2,
	target_unit: CombatUnit,
	target_enemy_worker: EnemyWorker,
	enemy_titan: EnemyTitan,
	enemy_fortress: EnemyFortress,
	fortress_tower_idx: int,
	fortress_keep: bool,
	dmg_multiplier: float,
	vfx_layer: CombatVfxLayer
) -> void:
	_muzzle_flash = 0.14 if is_heavy_cannon else 0.09
	var barrel_len: float = 34.0 if is_heavy_cannon else 24.0
	var muzzle_world: Vector2 = origin_world + Vector2(cos(_turret_angle), sin(_turret_angle)) * barrel_len
	var dmg: int = maxi(1, int(round(float(turret_damage) * maxf(0.5, dmg_multiplier))))
	if building_id == "flak_battery":
		AudioManager.play_sfx("flak_fire")
	elif building_id == "flamethrower" or building_id == "boiling_oil":
		AudioManager.play_sfx("fire_crackle")
	elif building_id == "ballistae":
		AudioManager.play_sfx("harpoon_launch")
	elif is_heavy_cannon:
		AudioManager.play_sfx("cannon_fire")
	else:
		AudioManager.play_sfx("rifle_shot")

	if vfx_layer != null and is_instance_valid(vfx_layer):
		if vfx_layer.has_method("spawn_muzzle_flash"):
			vfx_layer.spawn_muzzle_flash(muzzle_world, _turret_angle, 1.15 if is_heavy_cannon else 0.78)
		if is_heavy_cannon and (fortress_tower_idx >= 0 or fortress_keep):
			vfx_layer.spawn_artillery_shell(muzzle_world, target_world, _accent_color, 95.0)
		else:
			vfx_layer.spawn_tracer(muzzle_world, target_world, _tracer_color)

	if target_unit != null and is_instance_valid(target_unit) and not target_unit.is_dead:
		if vfx_layer != null and is_instance_valid(vfx_layer):
			vfx_layer.spawn_damage_tick(target_world, dmg, _accent_color, is_heavy_cannon)
		target_unit.take_damage(dmg)
	elif target_enemy_worker != null and is_instance_valid(target_enemy_worker) and not target_enemy_worker.is_dead:
		target_enemy_worker.take_damage(dmg, vfx_layer)
	elif fortress_tower_idx >= 0 and enemy_fortress != null and is_instance_valid(enemy_fortress):
		enemy_fortress.damage_tower(fortress_tower_idx, dmg, vfx_layer)
	elif fortress_keep and enemy_fortress != null and is_instance_valid(enemy_fortress):
		enemy_fortress.take_keep_damage(dmg, vfx_layer)
	elif enemy_titan != null and is_instance_valid(enemy_titan) and enemy_titan.current_hp > 0:
		if vfx_layer != null and is_instance_valid(vfx_layer):
			vfx_layer.spawn_damage_tick(target_world, dmg, _accent_color, is_heavy_cannon)
		enemy_titan.take_furnace_damage(dmg)


func serialize_state() -> Dictionary:
	return {
		"building_id": building_id,
		"origin": [origin_tile.x, origin_tile.y],
		"floor_index": floor_index,
		"rotation_steps": rotation_steps,
		"sponson_id": sponson_id,
		"is_producing": is_producing,
		"cycle_elapsed": _cycle_elapsed,
		"burst_counter": _burst_counter,
		"fire_cooldown_remaining": _fire_cooldown_remaining,
		"current_hp": current_hp,
		"is_disabled": is_disabled,
		"repair_timer": _repair_timer,
		"target_priority": target_priority,
		"upgrade_level": upgrade_level,
	}


func restore_structural_state(saved_hp: int, saved_disabled: bool, saved_repair_timer: float, saved_priority: String = "nearest", saved_level: int = 1) -> void:
	if saved_priority in ["nearest", "strongest", "weakest"]:
		target_priority = saved_priority
	var target_lvl: int = clampi(saved_level, 1, max_upgrade_level)
	while upgrade_level < target_lvl:
		apply_upgrade()
	is_disabled = saved_disabled
	if is_disabled:
		current_hp = 0
		is_producing = false
		_burst_shots_left = 0
		_repair_timer = clampf(saved_repair_timer, 1.0, maxf(repair_duration_sec, saved_repair_timer))
		set_process(false)
	else:
		current_hp = clampi(saved_hp, 1, max_hp)
		_repair_timer = 0.0
	queue_redraw()


func restore_production_state(
	producing: bool,
	elapsed: float,
	burst_counter: int = 0,
	cooldown_rem: float = 0.0
) -> void:
	_burst_counter = maxi(0, burst_counter)
	_fire_cooldown_remaining = clampf(cooldown_rem, 0.0, fire_cooldown)
	_burst_shots_left = 0
	if is_turret:
		is_producing = false
		_cycle_elapsed = 0.0
		set_process(false)
	else:
		is_producing = producing
		_cycle_elapsed = clampf(elapsed, 0.0, cycle_duration_sec) if is_producing else 0.0
		set_process(is_producing)
	queue_redraw()


func _process(delta: float) -> void:
	if not is_producing:
		set_process(false)
		return

	_cycle_elapsed += delta
	_anim_phase = fmod(_anim_phase + delta * 8.5, TAU)
	queue_redraw()

	if _cycle_elapsed >= cycle_duration_sec:
		is_producing = false
		_cycle_elapsed = 0.0
		set_process(false)
		queue_redraw()
		production_completed.emit(self)


func _offset_to_iso(off: Vector2i) -> Vector2:
	return Vector2(
		float(off.x - off.y) * (_tile_width * 0.5),
		float(off.x + off.y) * (_tile_height * 0.5)
	)


func _get_sorted_cell_locals() -> Array[Vector2]:
	if shape_offsets.is_empty():
		return [Vector2.ZERO]
	var sorted_offs: Array[Vector2i] = shape_offsets.duplicate()
	sorted_offs.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		var sa: int = a.x + a.y
		var sb: int = b.x + b.y
		if sa != sb:
			return sa < sb
		return a.x < b.x
	)
	var centroid := Vector2.ZERO
	for off in sorted_offs:
		centroid += _offset_to_iso(off)
	centroid /= float(sorted_offs.size())

	var locals: Array[Vector2] = []
	for off in sorted_offs:
		locals.append(_offset_to_iso(off) - centroid)
	return locals


func _get_building_sprite_id() -> String:
	match building_id:
		"sawmill":
			return "salvage_crane"
		"smeltery", "steam_vents", "repair_drone_bay":
			return "structure_generator"
		"mint", "granary_stockpile":
			return "structure_silo"
		"crew_quarters", "heavy_armory":
			return "deck_barracks"
		"mess_kitchen", "poultry_coop", "deck_marketplace":
			return "deck_workshop"
		"medic_station", "boiling_oil":
			return "structure_water_pump"
		"obsidian_wall":
			return "structure_barricade"
		"armored_gate", "spiked_armor", "reinforced_legs":
			return "deck_bunker"
		"autocannon", "deck_autocannon", "broadside_cannon", "chain_cannons":
			return "deck_cannon"
		"flak_battery":
			return "deck_flak"
		"ballistae", "flamethrower":
			return "deck_harpoon"
		"spike_trap":
			return "spike_trap"
		"radar_upgrade":
			return "radar_tower"
		"searchlight":
			return "searchlight_tower"
		_:
			return "deck_workshop"


func _draw() -> void:
	var cell_locals: Array[Vector2] = _get_sorted_cell_locals()
	if is_turret:
		_draw_sponson_weapon(cell_locals)
		return

	var wall_h: float = 12.0 if is_disabled else (36.0 if is_wall else (42.0 if building_id == "poultry_coop" else (58.0 if building_id == "smeltery" else (54.0 if building_id == "heavy_armory" else 48.0))))
	var hw: float = _tile_width * 0.48
	var hh: float = _tile_height * 0.48
	var lift := Vector2(0.0, -wall_h)
	var mid_lift := Vector2(0.0, -wall_h * 0.45)

	# 1. Ground shadow pads beneath each occupied polyomino cell
	for c in cell_locals:
		var pad := PackedVector2Array([
			c + Vector2(0.0, -hh - 2.0),
			c + Vector2(hw + 5.0, 0.0),
			c + Vector2(0.0, hh + 4.0),
			c + Vector2(-hw - 5.0, 0.0),
		])
		draw_colored_polygon(pad, Color("#0B0C0E", 0.45))

	# 2. Draw extruded 2.5D isometric blocks per polyomino cell back-to-front (or charred rubble when wrecked)
	var top_y_min: float = 99999.0
	var wl_col: Color = Color("#181619") if is_disabled else _wall_left
	var wr_col: Color = Color("#111013") if is_disabled else _wall_right
	var rf_col: Color = Color("#211D20") if is_disabled else (_outline_color if _hit_flash > 0.0 else _roof_color)
	for c in cell_locals:
		var b_top: Vector2 = c + Vector2(0.0, -hh)
		var b_right: Vector2 = c + Vector2(hw, 0.0)
		var b_bottom: Vector2 = c + Vector2(0.0, hh)
		var b_left: Vector2 = c + Vector2(-hw, 0.0)

		var r_top: Vector2 = b_top + lift
		var r_right: Vector2 = b_right + lift
		var r_bottom: Vector2 = b_bottom + lift
		var r_left: Vector2 = b_left + lift
		top_y_min = minf(top_y_min, r_top.y)

		draw_colored_polygon(PackedVector2Array([b_left, b_bottom, r_bottom, r_left]), wl_col)
		draw_colored_polygon(PackedVector2Array([b_bottom, b_right, r_right, r_bottom]), wr_col)
		draw_colored_polygon(PackedVector2Array([r_top, r_right, r_bottom, r_left]), rf_col)

		if not is_disabled:
			draw_line(b_left + mid_lift, b_bottom + mid_lift, Color(_accent_color, 0.45), 1.8, true)
			draw_line(b_bottom + mid_lift, b_right + mid_lift, Color(_accent_color, 0.45), 1.8, true)
			draw_polyline(PackedVector2Array([r_top, r_right, r_bottom, r_left, r_top]), Color(_outline_color, 0.78), 1.8, true)
			draw_polyline(PackedVector2Array([b_left, b_bottom, b_right]), Color(_outline_color, 0.72), 1.5, true)
			draw_line(b_left, r_left, Color(_outline_color, 0.65), 1.5, true)
			draw_line(b_bottom, r_bottom, Color(_outline_color, 0.65), 1.5, true)
			draw_line(b_right, r_right, Color(_outline_color, 0.65), 1.5, true)
		else:
			# Charred rubble fracture lines + glowing embers + rising smoke puffs
			draw_polyline(PackedVector2Array([r_top, r_right, r_bottom, r_left, r_top]), Color("#C95A5A", 0.55), 1.4, true)
			draw_line(c + Vector2(-18.0, -8.0), c + Vector2(14.0, -14.0), Color("#E06844", 0.75), 2.0, true)
			draw_line(c + Vector2(-6.0, -16.0), c + Vector2(10.0, -6.0), Color("#3A353A", 0.9), 2.5, true)
			for puff_i in range(3):
				var p_t: float = fmod(_smoke_phase / TAU + float(puff_i) * 0.33, 1.0)
				var puff_pos: Vector2 = c + Vector2(sin(_smoke_phase + float(puff_i) * 2.1) * 10.0, -16.0 - p_t * 36.0)
				var puff_r: float = lerpf(5.0, 13.0, p_t)
				draw_circle(puff_pos, puff_r, Color("#242226", (1.0 - p_t) * 0.65))
				if p_t < 0.35:
					draw_circle(c + Vector2(float(puff_i - 1) * 8.0, -12.0), 3.0, Color("#E06844", 0.75))

	# 3. Bespoke architectural roof details + PNG sprite artwork keyed to building_id
	var anchor_c: Vector2 = cell_locals[0]
	var front_c: Vector2 = cell_locals[cell_locals.size() - 1]
	var center_c: Vector2 = (anchor_c + front_c) * 0.5
	if is_disabled:
		SpriteAtlasHelper.draw_sprite(self, "vfx_fire_persistent", center_c + Vector2(0.0, -14.0), 0.72, Color(1.0, 1.0, 1.0, 0.85))
		SpriteAtlasHelper.draw_sprite(self, "smoke_plume", center_c + Vector2(0.0, -32.0), 0.85, Color(1.0, 1.0, 1.0, 0.75))
	else:
		var b_sid: String = _get_building_sprite_id()
		var b_tint: Color = Color("#FFE6CC") if _hit_flash > 0.0 else Color.WHITE
		var b_scale: float = 0.72 if is_wall else (0.94 if cell_locals.size() >= 4 else 0.84)
		SpriteAtlasHelper.draw_sprite(self, b_sid, center_c + Vector2(0.0, -wall_h * 0.42), b_scale, b_tint)
		if building_id == "heavy_armory":
			SpriteAtlasHelper.draw_sprite(self, "crate_ammo_stack", front_c + Vector2(18.0, -12.0), 0.52)
			SpriteAtlasHelper.draw_sprite(self, "supply_ammo_crate", anchor_c + Vector2(-18.0, -12.0), 0.46)
		elif building_id == "repair_drone_bay":
			SpriteAtlasHelper.draw_sprite(self, "supply_repair_kit", front_c + Vector2(16.0, -12.0), 0.5)
		if building_id == "obsidian_wall":
			_draw_obsidian_wall_details(anchor_c, wall_h)
		elif building_id == "sawmill":
			_draw_sawmill_details(anchor_c, front_c, wall_h)
		elif building_id == "poultry_coop":
			_draw_coop_details(front_c, wall_h)
		elif building_id == "mess_kitchen":
			_draw_kitchen_details(anchor_c, front_c, wall_h)
		elif building_id == "smeltery":
			_draw_smeltery_details(anchor_c, front_c, wall_h)
		elif building_id == "heavy_armory":
			_draw_armory_details(anchor_c, front_c, wall_h)
		elif building_id == "crew_quarters":
			_draw_quarters_details(anchor_c, front_c, wall_h)
		elif building_id == "granary_stockpile":
			_draw_granary_details(cell_locals, wall_h)
		elif building_id == "deck_marketplace":
			_draw_marketplace_details(anchor_c, front_c, wall_h)
		elif building_id in ["flak_battery", "searchlight", "radar_upgrade"]:
			# Storm-Glass cyan coil & brass bezel
			var top_sc: Vector2 = anchor_c + Vector2(0.0, -wall_h - 6.0)
			draw_circle(top_sc, 10.0, Color("#5CCCE8", 0.25))
			draw_circle(top_sc, 5.0, Color("#5CCCE8", 0.92))
			draw_arc(top_sc, 9.5, 0.0, TAU, 14, Color("#090A0D", 0.9), 2.0, true)
		elif building_id in ["flamethrower", "boiling_oil", "mint"]:
			# Molten orange furnace slit & brass collar
			var top_m: Vector2 = anchor_c + Vector2(0.0, -wall_h - 4.0)
			draw_circle(top_m, 9.0, Color("#F07A2A", 0.30))
			draw_circle(top_m, 4.8, Color("#FFF0C4", 0.92))
			draw_arc(top_m, 8.5, 0.0, TAU, 12, Color("#C88A6B", 0.9), 1.8, true)

		# Rising dieselpunk steam plume on active industrial buildings
		if building_id in ["sawmill", "smeltery", "mint", "mess_kitchen", "boiling_oil"]:
			var puff_y: float = fmod(float(Time.get_ticks_msec()) * 0.015 + absf(position.x) * 0.05, 20.0)
			var steam_p: Vector2 = anchor_c + Vector2(10.0, -wall_h - 16.0 - puff_y)
			draw_circle(steam_p, 7.0, Color("#F4EFE6", 0.20 * (1.0 - puff_y / 20.0)))
			draw_circle(steam_p + Vector2(-5.0, -7.0), 5.0, Color("#F4EFE6", 0.14 * (1.0 - puff_y / 20.0)))

	# 4. Production cycle progress bar cleanly centered above roof apex (production buildings only)
	if not is_utility and not is_disabled:
		var bar_w: float = 78.0
		var bar_h: float = 9.0
		var bar_pos := Vector2(-bar_w * 0.5, top_y_min - 18.0)
		draw_rect(Rect2(bar_pos, Vector2(bar_w, bar_h)), Color(_progress_bg, 0.92))
		if is_producing:
			var frac: float = clampf(_cycle_elapsed / cycle_duration_sec, 0.0, 1.0)
			if frac > 0.01:
				draw_rect(
					Rect2(bar_pos + Vector2(1.0, 1.0), Vector2((bar_w - 2.0) * frac, bar_h - 2.0)),
					_progress_fill
				)
		draw_rect(
			Rect2(bar_pos, Vector2(bar_w, bar_h)),
			Color(_outline_color, 0.85 if is_producing else 0.35),
			false,
			1.0
		)

	# 5. Structural HP / Rubble Repair bar when damaged or wrecked
	if is_disabled or current_hp < max_hp or _hit_flash > 0.0:
		_draw_structural_status_bar(top_y_min - 31.0)


func _draw_obsidian_wall_details(c: Vector2, wall_h: float) -> void:
	# Weathered dieselpunk dark obsidian battlements with heavy ink borders & rose-gold iron rivets
	var top_c: Vector2 = c + Vector2(0.0, -wall_h)
	for ox in [-18.0, 0.0, 18.0]:
		var merlon := Rect2(top_c.x + ox - 6.0, top_c.y - 11.0, 12.0, 12.0)
		draw_rect(merlon, Color("#242731"))
		draw_rect(merlon, Color("#090A0D"), false, 2.2)
		draw_rect(merlon.grow(-1.0), _accent_color, false, 1.2)
	draw_line(top_c + Vector2(-24.0, 2.0), top_c + Vector2(24.0, 2.0), Color("#090A0D"), 3.2, true)
	draw_line(top_c + Vector2(-24.0, 2.0), top_c + Vector2(24.0, 2.0), _outline_color, 1.4, true)
	draw_circle(top_c + Vector2(0.0, 10.0), 4.0, _accent_color)


func _draw_structural_status_bar(y_pos: float) -> void:
	var w: float = 76.0
	var h: float = 7.0
	var pos := Vector2(-w * 0.5, y_pos)
	draw_rect(Rect2(pos, Vector2(w, h)), Color("#141518", 0.94))
	if is_disabled:
		var rep_frac: float = clampf(1.0 - (_repair_timer / maxf(1.0, repair_duration_sec)), 0.0, 1.0)
		if rep_frac > 0.01:
			draw_rect(Rect2(pos + Vector2(1.0, 1.0), Vector2((w - 2.0) * rep_frac, h - 2.0)), Color("#D99B66"))
		draw_rect(Rect2(pos, Vector2(w, h)), Color("#C95A5A", 0.95), false, 1.4)
	else:
		var hp_frac: float = clampf(float(current_hp) / float(maxi(1, max_hp)), 0.0, 1.0)
		if hp_frac > 0.01:
			var col: Color = Color("#F4EFE6") if _hit_flash > 0.0 else (Color("#C88A6B") if hp_frac > 0.45 else Color("#C95A5A"))
			draw_rect(Rect2(pos + Vector2(1.0, 1.0), Vector2((w - 2.0) * hp_frac, h - 2.0)), col)
		draw_rect(Rect2(pos, Vector2(w, h)), Color("#F4EFE6", 0.85), false, 1.1)


func _draw_sponson_weapon(cell_locals: Array[Vector2]) -> void:
	var hw: float = _tile_width * 0.45
	var hh: float = _tile_height * 0.45
	var wall_h: float = 28.0 if is_heavy_cannon else 22.0
	var lift := Vector2(0.0, -wall_h)

	# Armored 1x2 sponson gun deck
	for c in cell_locals:
		var b_top: Vector2 = c + Vector2(0.0, -hh)
		var b_right: Vector2 = c + Vector2(hw, 0.0)
		var b_bottom: Vector2 = c + Vector2(0.0, hh)
		var b_left: Vector2 = c + Vector2(-hw, 0.0)
		var r_top: Vector2 = b_top + lift
		var r_right: Vector2 = b_right + lift
		var r_bottom: Vector2 = b_bottom + lift
		var r_left: Vector2 = b_left + lift

		draw_colored_polygon(PackedVector2Array([b_left, b_bottom, r_bottom, r_left]), _wall_left)
		draw_colored_polygon(PackedVector2Array([b_bottom, b_right, r_right, r_bottom]), _wall_right)
		draw_colored_polygon(PackedVector2Array([r_top, r_right, r_bottom, r_left]), Color("#C95A5A", 0.45) if _hit_flash > 0.0 else _roof_color)
		draw_polyline(PackedVector2Array([r_top, r_right, r_bottom, r_left, r_top]), _outline_color, 1.8, true)
		draw_polyline(PackedVector2Array([b_left, b_bottom, b_right]), Color(_outline_color, 0.78), 1.6, true)

	# Turret cupola & barrels centered across the 1x2 sponson deck
	var pivot := Vector2(0.0, -wall_h - 6.0)
	var turret_sid: String = _get_building_sprite_id()
	var turret_tint: Color = Color("#FFE6CC") if _hit_flash > 0.0 else (Color(0.55, 0.55, 0.55, 0.85) if is_disabled else Color.WHITE)
	SpriteAtlasHelper.draw_sprite(self, turret_sid, pivot + Vector2(0.0, -2.0), 0.78, turret_tint)
	var cupola_r: float = 21.0 if is_heavy_cannon else 16.0
	draw_circle(pivot, cupola_r, _wall_left)
	draw_arc(pivot, cupola_r, 0.0, TAU, 20, Color("#C95A5A") if is_disabled else _accent_color, 2.6 if is_heavy_cannon else 2.2, true)

	var dir := Vector2(cos(_turret_angle), sin(_turret_angle))
	var perp := Vector2(-dir.y, dir.x)
	var spread: float = 7.0 if is_heavy_cannon else 4.5
	var barrel_len: float = 38.0 if is_heavy_cannon else 28.0
	var barrel_w: float = 5.4 if is_heavy_cannon else 3.4

	draw_line(pivot + perp * spread + dir * 4.0, pivot + perp * spread + dir * barrel_len, Color(_outline_color, 0.45 if is_disabled else 1.0), barrel_w, true)
	draw_line(pivot - perp * spread + dir * 4.0, pivot - perp * spread + dir * barrel_len, Color(_outline_color, 0.45 if is_disabled else 1.0), barrel_w, true)
	draw_line(pivot + dir * (barrel_len * 0.56) - perp * (spread + 3.0), pivot + dir * (barrel_len * 0.56) + perp * (spread + 3.0), _accent_color, 3.2 if is_heavy_cannon else 2.4, true)
	if is_heavy_cannon:
		# Heavy muzzle brake collars
		draw_circle(pivot + perp * spread + dir * barrel_len, 3.8, _accent_color)
		draw_circle(pivot - perp * spread + dir * barrel_len, 3.8, _accent_color)

	draw_circle(pivot, 9.0 if is_heavy_cannon else 7.0, Color("#C95A5A") if is_disabled else _accent_color)
	draw_circle(pivot, 3.5, _outline_color)

	if _muzzle_flash > 0.0 and not is_disabled:
		var tip: Vector2 = pivot + dir * (barrel_len + 4.0)
		if not SpriteAtlasHelper.draw_sprite_rotated(self, "muzzle_flash", tip, _turret_angle, 0.85 if is_heavy_cannon else 0.6):
			draw_circle(tip, 15.0 if is_heavy_cannon else 10.0, Color(_accent_color, 0.72))
			draw_circle(tip, 8.0 if is_heavy_cannon else 5.5, _outline_color)

	# Visible range circle when inspected / selected (Section 8.1)
	if show_range_circle and not is_disabled:
		draw_arc(pivot, minf(turret_range * 0.45, 420.0), 0.0, TAU, 48, Color("#C88A6B", 0.34), 2.0, true)

	# Upgrade level stars + Crew Stationed bonus badge + NO AMMO indicator
	var font: Font = ThemeDB.fallback_font
	if not is_disabled:
		for lv in range(upgrade_level):
			draw_circle(pivot + Vector2(-10.0 + float(lv) * 10.0, -cupola_r - 8.0), 3.0, Color("#F4EFE6") if lv == 0 else Color("#C88A6B"))
		if crew_stationed and font != null:
			draw_string(font, pivot + Vector2(-38.0, -cupola_r - 14.0), "CREW +25%", HORIZONTAL_ALIGNMENT_CENTER, 76.0, 10, Color("#5CCCE8"))
		if no_ammo_flag and font != null:
			draw_string(font, pivot + Vector2(-38.0, -cupola_r - 26.0), "NO AMMO", HORIZONTAL_ALIGNMENT_CENTER, 76.0, 10, Color("#E05A3F"))

	# Physical fire & smoke embers when damaged or destroyed (Section 10)
	if is_disabled or current_hp < int(float(max_hp) * 0.65):
		var rise: float = fmod(_smoke_phase * 14.0, 26.0)
		draw_circle(pivot + Vector2(-5.0, -8.0 - rise), 9.0, Color("#181618", 0.55))
		draw_circle(pivot + Vector2(6.0, -4.0 - rise * 0.65), 6.0, Color("#E06A3B", 0.78))

	if is_disabled or current_hp < max_hp or _hit_flash > 0.0:
		_draw_structural_status_bar(-wall_h - 38.0)


func _draw_sawmill_details(anchor_c: Vector2, front_c: Vector2, wall_h: float) -> void:
	var stack_base: Vector2 = anchor_c + Vector2(0.0, -wall_h + 2.0)
	var stack_rect := Rect2(stack_base.x - 9.0, stack_base.y - 26.0, 18.0, 26.0)
	draw_rect(stack_rect, _wall_right)
	draw_rect(stack_rect, _outline_color, false, 1.5)
	draw_line(Vector2(stack_base.x - 10.0, stack_base.y - 22.0), Vector2(stack_base.x + 10.0, stack_base.y - 22.0), _accent_color, 3.0, true)

	# Timber log rack & spinning rotary saw blade on roof
	var saw_center: Vector2 = Vector2(0.0, -wall_h - 2.0)
	var saw_r: float = 16.0
	draw_circle(saw_center, saw_r, Color("#141518", 0.88))
	draw_arc(saw_center, saw_r, 0.0, TAU, 20, _saw_blade_color if is_producing else Color(_saw_blade_color, 0.45), 2.0, true)
	for i in range(4):
		var a: float = _anim_phase + float(i) * (PI * 0.5)
		var spoke := Vector2(cos(a), sin(a)) * (saw_r - 2.0)
		draw_line(saw_center - spoke, saw_center + spoke, _accent_color if is_producing else Color(_accent_color, 0.45), 2.0, true)
	draw_circle(saw_center, 3.5, _accent_color)

	# Stacked plank bundle on front wing
	var bundle: Vector2 = front_c + Vector2(0.0, -wall_h + 4.0)
	draw_rect(Rect2(bundle.x - 16.0, bundle.y - 5.0, 32.0, 10.0), _accent_color)
	draw_rect(Rect2(bundle.x - 16.0, bundle.y - 5.0, 32.0, 10.0), _outline_color, false, 1.2)


func _draw_coop_details(front_c: Vector2, wall_h: float) -> void:
	var nest_c := Vector2(0.0, -wall_h)
	draw_circle(nest_c, 13.0, Color("#141518", 0.88))
	draw_arc(nest_c, 13.0, 0.0, TAU, 18, _accent_color, 2.0, true)
	draw_circle(nest_c + Vector2(-4.0, 1.0), 4.0, _outline_color)
	draw_circle(nest_c + Vector2(4.0, 2.0), 4.0, _outline_color)
	draw_circle(nest_c + Vector2(0.0, -4.0), 3.8, _outline_color)

	var peck1: float = absf(sin(_anim_phase)) * 3.0 if is_producing else 0.0
	var peck2: float = absf(cos(_anim_phase * 0.8)) * 3.0 if is_producing else 0.0
	var hen1: Vector2 = front_c + Vector2(-18.0, 8.0)
	var hen2: Vector2 = front_c + Vector2(18.0, 6.0)
	draw_circle(hen1 + Vector2(0.0, peck1), 4.8, _outline_color)
	draw_circle(hen1 + Vector2(4.5, -2.0 + peck1), 2.4, _accent_color)
	draw_circle(hen2 + Vector2(0.0, peck2), 4.8, _outline_color)
	draw_circle(hen2 + Vector2(-4.5, -2.0 + peck2), 2.4, _accent_color)


func _draw_kitchen_details(anchor_c: Vector2, front_c: Vector2, wall_h: float) -> void:
	var chim_base: Vector2 = anchor_c + Vector2(0.0, -wall_h + 2.0)
	var chim_rect := Rect2(chim_base.x - 10.0, chim_base.y - 30.0, 20.0, 30.0)
	draw_rect(chim_rect, _wall_right)
	draw_rect(chim_rect, _outline_color, false, 1.8)
	draw_line(Vector2(chim_base.x - 12.0, chim_base.y - 26.0), Vector2(chim_base.x + 12.0, chim_base.y - 26.0), _accent_color, 3.5, true)

	if is_producing:
		for i in range(3):
			var phase: float = fmod(_anim_phase / TAU + float(i) * 0.33, 1.0)
			var puff_pos: Vector2 = chim_base + Vector2(sin(phase * TAU) * 6.0, -34.0 - phase * 26.0)
			draw_circle(puff_pos, lerpf(4.0, 9.0, phase), Color(_outline_color, (1.0 - phase) * 0.55))

	var glow_col: Color = _accent_color if is_producing else Color(_accent_color, 0.35)
	var pot_c: Vector2 = front_c + Vector2(0.0, -wall_h + 2.0)
	draw_circle(pot_c, 12.0, Color("#141518", 0.88))
	draw_arc(pot_c, 12.0, 0.0, TAU, 18, _accent_color, 2.2, true)
	draw_circle(pot_c, 5.0, glow_col)


func _draw_smeltery_details(anchor_c: Vector2, front_c: Vector2, wall_h: float) -> void:
	for sx in [-18.0, 18.0]:
		var s_base: Vector2 = anchor_c + Vector2(sx, -wall_h + 4.0)
		var stack := Rect2(s_base.x - 9.0, s_base.y - 34.0, 18.0, 34.0)
		draw_rect(stack, _wall_right)
		draw_rect(stack, _outline_color, false, 1.8)
		draw_line(Vector2(s_base.x - 10.0, s_base.y - 30.0), Vector2(s_base.x + 10.0, s_base.y - 30.0), _accent_color, 3.5, true)
		if is_producing:
			var ember_phase: float = fmod(_anim_phase / TAU + (0.0 if sx < 0.0 else 0.5), 1.0)
			var spark_pos: Vector2 = s_base + Vector2(sin(ember_phase * TAU) * 5.0, -38.0 - ember_phase * 22.0)
			draw_circle(spark_pos, lerpf(4.5, 2.0, ember_phase), Color(_furnace_glow, (1.0 - ember_phase) * 0.9))

	var cruc := Vector2(0.0, -wall_h + 2.0)
	var glow: Color = _furnace_glow if is_producing else Color(_furnace_glow, 0.35)
	draw_circle(cruc, 15.0, Color("#141518", 0.9))
	draw_arc(cruc, 15.0, 0.0, TAU, 20, _accent_color, 2.4, true)
	draw_rect(Rect2(cruc.x - 8.0, cruc.y - 4.0, 16.0, 8.0), glow)
	draw_rect(Rect2(cruc.x - 8.0, cruc.y - 4.0, 16.0, 8.0), _outline_color, false, 1.2)

	var grate: Vector2 = front_c + Vector2(0.0, -14.0)
	draw_circle(grate, 13.0, Color(glow, 0.38))
	draw_rect(Rect2(grate.x - 10.0, grate.y - 6.0, 20.0, 12.0), glow)
	draw_rect(Rect2(grate.x - 10.0, grate.y - 6.0, 20.0, 12.0), _outline_color, false, 1.4)


func _draw_armory_details(anchor_c: Vector2, front_c: Vector2, wall_h: float) -> void:
	# Reinforced munitions vault hatch & crossed ordnance chevrons
	var dome: Vector2 = anchor_c + Vector2(0.0, -wall_h - 2.0)
	draw_circle(dome, 16.0, Color("#141518", 0.92))
	draw_arc(dome, 16.0, 0.0, TAU, 18, _accent_color, 2.5, true)
	draw_line(dome + Vector2(-8.0, -6.0), dome + Vector2(8.0, 6.0), _outline_color, 2.4, true)
	draw_line(dome + Vector2(8.0, -6.0), dome + Vector2(-8.0, 6.0), _outline_color, 2.4, true)
	draw_circle(dome, 4.0, _accent_color if is_producing else Color(_accent_color, 0.5))

	# Armored shell rack on the front L-wing
	var rack: Vector2 = front_c + Vector2(0.0, -wall_h + 2.0)
	for ox in [-10.0, 0.0, 10.0]:
		draw_rect(Rect2(rack.x + ox - 3.0, rack.y - 10.0, 6.0, 14.0), _accent_color)
		draw_rect(Rect2(rack.x + ox - 3.0, rack.y - 10.0, 6.0, 14.0), _outline_color, false, 1.1)


func _draw_quarters_details(anchor_c: Vector2, front_c: Vector2, wall_h: float) -> void:
	# Raised bunkhouse gable ridge & warm lit porthole windows
	var ridge_a: Vector2 = anchor_c + Vector2(0.0, -wall_h - 10.0)
	var ridge_b: Vector2 = front_c + Vector2(0.0, -wall_h - 10.0)
	draw_line(ridge_a, ridge_b, _accent_color, 4.0, true)
	draw_circle(ridge_a, 4.0, _outline_color)
	draw_circle(ridge_b, 4.0, _outline_color)

	# Warm crew dorm windows on front-left & front-right faces
	for sx in [-22.0, 22.0]:
		var win_c: Vector2 = front_c + Vector2(sx, -wall_h * 0.42 + 4.0)
		draw_circle(win_c, 6.5, Color(_furnace_glow, 0.28))
		draw_rect(Rect2(win_c.x - 5.0, win_c.y - 4.0, 10.0, 8.0), _furnace_glow)
		draw_rect(Rect2(win_c.x - 5.0, win_c.y - 4.0, 10.0, 8.0), _outline_color, false, 1.3)

	# Roof lantern cupola in center
	var lant := Vector2(0.0, -wall_h - 12.0)
	draw_rect(Rect2(lant.x - 10.0, lant.y - 8.0, 20.0, 12.0), _wall_left)
	draw_rect(Rect2(lant.x - 10.0, lant.y - 8.0, 20.0, 12.0), _outline_color, false, 1.4)
	draw_circle(lant + Vector2(0.0, -2.0), 4.2, _furnace_glow)


func _draw_granary_details(cell_locals: Array[Vector2], wall_h: float) -> void:
	# Divide the 3x2 roof bays into visible physical cargo stacks that grow with stockpile levels
	var count: int = cell_locals.size()
	var grain_pos: Vector2 = cell_locals[0] + Vector2(0.0, -wall_h + 2.0)
	var wood_pos: Vector2 = cell_locals[int(count >> 1)] + Vector2(0.0, -wall_h + 2.0)
	var metal_pos: Vector2 = cell_locals[count - 1] + Vector2(0.0, -wall_h + 2.0)

	SpriteAtlasHelper.draw_sprite(self, "crate_lumber", wood_pos + Vector2(-14.0, 4.0), 0.55)
	SpriteAtlasHelper.draw_sprite(self, "crate_steel", metal_pos + Vector2(14.0, 4.0), 0.55)
	SpriteAtlasHelper.draw_sprite(self, "crate_coal", grain_pos + Vector2(-14.0, 4.0), 0.55)

	# 1. Grain & Ration Burlap Sacks (1..4 layers based on food fill)
	var grain_layers: int = clampi(int(ceil(_granary_food_fill * 4.0)), 0, 4)
	for g_i in range(grain_layers):
		var gy: float = grain_pos.y - float(g_i) * 5.5
		var gx_off: float = -7.0 if (g_i % 2 == 0) else 7.0
		draw_circle(Vector2(grain_pos.x + gx_off, gy), 7.5, Color("#E7DEC8"))
		draw_arc(Vector2(grain_pos.x + gx_off, gy), 7.5, 0.0, TAU, 14, _accent_color, 1.5, true)
		draw_circle(Vector2(grain_pos.x - gx_off * 0.5, gy - 2.0), 6.5, Color("#F4EFE6"))
		draw_arc(Vector2(grain_pos.x - gx_off * 0.5, gy - 2.0), 6.5, 0.0, TAU, 14, _accent_color, 1.3, true)

	# 2. Timber & Plank Bundles (1..4 layers based on lumber/planks fill)
	var wood_layers: int = clampi(int(ceil(_granary_wood_fill * 4.0)), 0, 4)
	for w_i in range(wood_layers):
		var wy: float = wood_pos.y - 4.0 - float(w_i) * 5.0
		var r := Rect2(wood_pos.x - 18.0, wy, 36.0, 5.0)
		draw_rect(r, Color("#B97A57") if (w_i % 2 == 0) else _accent_color)
		draw_rect(r, _outline_color, false, 1.1)
	if wood_layers > 0:
		draw_line(Vector2(wood_pos.x - 10.0, wood_pos.y + 1.0), Vector2(wood_pos.x - 10.0, wood_pos.y - 4.0 - float(wood_layers) * 5.0), _outline_color, 1.5, true)
		draw_line(Vector2(wood_pos.x + 10.0, wood_pos.y + 1.0), Vector2(wood_pos.x + 10.0, wood_pos.y - 4.0 - float(wood_layers) * 5.0), _outline_color, 1.5, true)

	# 3. Iron Ore & Steel Ingot Bars (1..4 layers based on ore/steel fill)
	var metal_layers: int = clampi(int(ceil(_granary_metal_fill * 4.0)), 0, 4)
	for m_i in range(metal_layers):
		var my: float = metal_pos.y - 4.0 - float(m_i) * 5.2
		var bar_w: float = 28.0 - float(m_i) * 3.0
		var mr := Rect2(metal_pos.x - bar_w * 0.5, my, bar_w, 5.2)
		draw_rect(mr, Color("#8D97A6") if (m_i % 2 == 0) else Color("#B5C0CE"))
		draw_rect(mr, _outline_color, false, 1.2)


func _draw_marketplace_details(anchor_c: Vector2, front_c: Vector2, wall_h: float) -> void:
	# Striped rose-gold & warm-ivory merchant bazaar awning on the main roof wing
	var awning_c: Vector2 = anchor_c.lerp(front_c, 0.35) + Vector2(0.0, -wall_h - 4.0)
	for i in range(5):
		var x0: float = awning_c.x - 25.0 + float(i) * 10.0
		var stripe_col: Color = _accent_color if (i % 2 == 0) else _outline_color
		draw_rect(Rect2(x0, awning_c.y - 8.0, 10.0, 16.0), stripe_col)
	draw_rect(Rect2(awning_c.x - 25.0, awning_c.y - 8.0, 50.0, 16.0), Color("#141518", 0.9), false, 1.6)

	# Brass merchant balance scale & trade crate on front L-wing
	var post: Vector2 = front_c + Vector2(0.0, -wall_h + 2.0)
	draw_line(post, post + Vector2(0.0, -24.0), _outline_color, 2.2, true)
	draw_line(post + Vector2(-14.0, -22.0), post + Vector2(14.0, -22.0), _accent_color, 2.6, true)
	draw_circle(post + Vector2(-14.0, -16.0), 4.0, _accent_color)
	draw_circle(post + Vector2(14.0, -16.0), 4.0, _accent_color)
	draw_circle(post + Vector2(0.0, -24.0), 3.0, _outline_color)

