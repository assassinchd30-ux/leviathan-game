class_name DeckBuilding
extends Node2D

signal production_completed(building: DeckBuilding)

var building_id: String = "sawmill"
var display_name: String = "Sawmill"
var origin_tile: Vector2i = Vector2i.ZERO
var footprint: Vector2i = Vector2i(2, 2)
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

# Autocannon turret parameters
var is_turret: bool = false
var turret_range: float = 1450.0
var turret_damage: int = 14
var burst_shots: int = 3
var burst_shot_interval: float = 0.14
var fire_cooldown: float = 2.1
var ammo_coal_per_burst: float = 1.0
var ammo_steel_every_n_bursts: int = 3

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
	tile_h: float
) -> void:
	building_id = id
	origin_tile = origin
	_tile_width = tile_w
	_tile_height = tile_h

	display_name = str(cfg.get("display_name", id.capitalize()))
	footprint = Vector2i(
		maxi(1, int(cfg.get("footprint_x", 2))),
		maxi(1, int(cfg.get("footprint_y", 2)))
	)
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

	is_turret = bool(cfg.get("is_turret", false))
	turret_range = maxf(240.0, float(cfg.get("range_px", turret_range)))
	turret_damage = maxi(1, int(cfg.get("damage_per_shot", turret_damage)))
	burst_shots = maxi(1, int(cfg.get("burst_shots", burst_shots)))
	burst_shot_interval = maxf(0.06, float(cfg.get("burst_shot_interval_sec", burst_shot_interval)))
	fire_cooldown = maxf(0.3, float(cfg.get("fire_cooldown_sec", fire_cooldown)))
	ammo_coal_per_burst = maxf(0.0, float(cfg.get("ammo_coal_per_burst", ammo_coal_per_burst)))
	ammo_steel_every_n_bursts = maxi(0, int(cfg.get("ammo_steel_every_n_bursts", ammo_steel_every_n_bursts)))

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


func get_occupied_tiles() -> Array[Vector2i]:
	var tiles: Array[Vector2i] = []
	for dy in range(footprint.y):
		for dx in range(footprint.x):
			tiles.append(origin_tile + Vector2i(dx, dy))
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


func tick_turret(
	delta: float,
	enemy_units: Array[CombatUnit],
	enemy_titan: EnemyTitan,
	vfx_layer: CombatVfxLayer,
	consume_ammo_cb: Callable
) -> void:
	if not is_turret:
		return

	var redraw_needed: bool = false
	if _muzzle_flash > 0.0:
		_muzzle_flash = maxf(0.0, _muzzle_flash - delta)
		redraw_needed = true

	if _fire_cooldown_remaining > 0.0:
		_fire_cooldown_remaining = maxf(0.0, _fire_cooldown_remaining - delta)

	var turret_origin: Vector2 = to_global(Vector2(0.0, -34.0))
	var target_unit: CombatUnit = null
	var target_world: Vector2 = Vector2.ZERO
	var has_target: bool = false

	# Priority 1: Enemy boarders within autocannon range
	var best_dist_sq: float = turret_range * turret_range
	for eu in enemy_units:
		if not is_instance_valid(eu) or eu.is_dead:
			continue
		var d_sq: float = turret_origin.distance_squared_to(eu.global_position)
		if d_sq <= best_dist_sq:
			best_dist_sq = d_sq
			target_unit = eu
			target_world = eu.global_position + Vector2(0.0, -18.0)
			has_target = true

	# Priority 2: Approaching or grappled Enemy Titan within range
	if not has_target and enemy_titan != null and is_instance_valid(enemy_titan) and enemy_titan.current_hp > 0:
		var furnace_pos: Vector2 = enemy_titan.get_furnace_world_pos()
		var titan_dist: float = turret_origin.distance_to(furnace_pos)
		if titan_dist <= turret_range + enemy_titan.hull_half_width * 0.65:
			target_world = furnace_pos + Vector2(randf_range(-40.0, 40.0), randf_range(-20.0, 20.0))
			has_target = true

	if has_target:
		var desired_angle: float = (target_world - turret_origin).angle()
		if not is_equal_approx(_turret_angle, desired_angle):
			_turret_angle = lerp_angle(_turret_angle, desired_angle, clampf(delta * 10.0, 0.0, 1.0))
			redraw_needed = true

	if _burst_shots_left > 0:
		_burst_timer -= delta
		if _burst_timer <= 0.0:
			if has_target:
				_fire_turret_round(turret_origin, target_world, target_unit, enemy_titan, vfx_layer)
				_burst_shots_left -= 1
				_burst_timer = burst_shot_interval
				redraw_needed = true
			else:
				_burst_shots_left = 0
	elif has_target and _fire_cooldown_remaining <= 0.0:
		var next_burst_num: int = _burst_counter + 1
		var steel_needed: int = 1 if (ammo_steel_every_n_bursts > 0 and (next_burst_num % ammo_steel_every_n_bursts) == 0) else 0
		if consume_ammo_cb.is_valid() and bool(consume_ammo_cb.call(ammo_coal_per_burst, steel_needed)):
			_burst_counter = next_burst_num
			_fire_turret_round(turret_origin, target_world, target_unit, enemy_titan, vfx_layer)
			_burst_shots_left = maxi(0, burst_shots - 1)
			_burst_timer = burst_shot_interval
			_fire_cooldown_remaining = fire_cooldown
			redraw_needed = true

	if redraw_needed:
		queue_redraw()


func _fire_turret_round(
	origin_world: Vector2,
	target_world: Vector2,
	target_unit: CombatUnit,
	enemy_titan: EnemyTitan,
	vfx_layer: CombatVfxLayer
) -> void:
	_muzzle_flash = 0.09
	var muzzle_world: Vector2 = origin_world + Vector2(cos(_turret_angle), sin(_turret_angle)) * 24.0
	AudioManager.play_sfx("rifle_shot")

	if vfx_layer != null:
		vfx_layer.spawn_tracer(muzzle_world, target_world, _tracer_color)
		vfx_layer.spawn_damage_tick(target_world, turret_damage, _accent_color, false)

	if target_unit != null and is_instance_valid(target_unit) and not target_unit.is_dead:
		target_unit.take_damage(turret_damage)
	elif enemy_titan != null and is_instance_valid(enemy_titan) and enemy_titan.current_hp > 0:
		enemy_titan.take_furnace_damage(turret_damage)


func serialize_state() -> Dictionary:
	return {
		"building_id": building_id,
		"origin": [origin_tile.x, origin_tile.y],
		"is_producing": is_producing,
		"cycle_elapsed": _cycle_elapsed,
		"burst_counter": _burst_counter,
		"fire_cooldown_remaining": _fire_cooldown_remaining,
	}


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


func _draw() -> void:
	if building_id == "autocannon":
		_draw_autocannon()
		return

	var span: float = float(footprint.x + footprint.y) * 0.25
	var base_hw: float = span * _tile_width - 18.0
	var base_hh: float = span * _tile_height - 9.0
	var wall_h: float = 42.0 if building_id == "poultry_coop" else (56.0 if building_id == "smeltery" else 50.0)

	var b_top := Vector2(0.0, -base_hh)
	var b_right := Vector2(base_hw, 0.0)
	var b_bottom := Vector2(0.0, base_hh)
	var b_left := Vector2(-base_hw, 0.0)
	var lift := Vector2(0.0, -wall_h)

	var r_top: Vector2 = b_top + lift
	var r_right: Vector2 = b_right + lift
	var r_bottom: Vector2 = b_bottom + lift
	var r_left: Vector2 = b_left + lift

	# Foundation shadow
	var pad := PackedVector2Array([
		Vector2(0.0, -base_hh - 4.0),
		Vector2(base_hw + 8.0, 0.0),
		Vector2(0.0, base_hh + 4.0),
		Vector2(-base_hw - 8.0, 0.0),
	])
	draw_colored_polygon(pad, Color("#0B0C0E", 0.5))

	# Base walls & roof
	draw_colored_polygon(PackedVector2Array([b_left, b_bottom, r_bottom, r_left]), _wall_left)
	draw_colored_polygon(PackedVector2Array([b_bottom, b_right, r_right, r_bottom]), _wall_right)
	draw_colored_polygon(PackedVector2Array([r_top, r_right, r_bottom, r_left]), _roof_color)

	var mid_lift := Vector2(0.0, -wall_h * 0.45)
	draw_line(b_left + mid_lift, b_bottom + mid_lift, Color(_accent_color, 0.5), 2.0, true)
	draw_line(b_bottom + mid_lift, b_right + mid_lift, Color(_accent_color, 0.5), 2.0, true)

	draw_polyline(PackedVector2Array([r_top, r_right, r_bottom, r_left, r_top]), _outline_color, 2.0, true)
	draw_polyline(PackedVector2Array([b_left, b_bottom, b_right]), Color(_outline_color, 0.85), 2.0, true)
	draw_line(b_left, r_left, Color(_outline_color, 0.85), 2.0, true)
	draw_line(b_bottom, r_bottom, Color(_outline_color, 0.85), 2.0, true)
	draw_line(b_right, r_right, Color(_outline_color, 0.85), 2.0, true)

	if building_id == "sawmill":
		_draw_sawmill_details(r_top, r_right, r_bottom, r_left, wall_h)
	elif building_id == "poultry_coop":
		_draw_coop_details(r_top, r_right, r_bottom, r_left, b_bottom, wall_h)
	elif building_id == "mess_kitchen":
		_draw_kitchen_details(r_top, r_right, r_bottom, r_left, b_bottom, b_right, wall_h)
	elif building_id == "smeltery":
		_draw_smeltery_details(r_top, r_right, r_bottom, r_left, b_left, b_bottom, wall_h)

	# Production cycle progress bar above building roof
	var bar_w: float = 76.0
	var bar_h: float = 9.0
	var bar_pos := Vector2(-bar_w * 0.5, -wall_h - base_hh - 16.0)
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


func _draw_autocannon() -> void:
	var hw: float = _tile_width * 0.42
	var hh: float = _tile_height * 0.42
	var wall_h: float = 24.0

	var b_top := Vector2(0.0, -hh)
	var b_right := Vector2(hw, 0.0)
	var b_bottom := Vector2(0.0, hh)
	var b_left := Vector2(-hw, 0.0)
	var lift := Vector2(0.0, -wall_h)

	var r_top: Vector2 = b_top + lift
	var r_right: Vector2 = b_right + lift
	var r_bottom: Vector2 = b_bottom + lift
	var r_left: Vector2 = b_left + lift

	# Pedestal shadow & armored 1x1 gun mount
	var shadow := PackedVector2Array([
		Vector2(0.0, -hh - 2.0),
		Vector2(hw + 6.0, 0.0),
		Vector2(0.0, hh + 3.0),
		Vector2(-hw - 6.0, 0.0),
	])
	draw_colored_polygon(shadow, Color("#0B0C0E", 0.5))
	draw_colored_polygon(PackedVector2Array([b_left, b_bottom, r_bottom, r_left]), _wall_left)
	draw_colored_polygon(PackedVector2Array([b_bottom, b_right, r_right, r_bottom]), _wall_right)
	draw_colored_polygon(PackedVector2Array([r_top, r_right, r_bottom, r_left]), _roof_color)
	draw_polyline(PackedVector2Array([r_top, r_right, r_bottom, r_left, r_top]), _outline_color, 1.8, true)
	draw_polyline(PackedVector2Array([b_left, b_bottom, b_right]), Color(_outline_color, 0.8), 1.6, true)

	# Rotating armored turret cupola & twin barrels
	var pivot := Vector2(0.0, -wall_h - 6.0)
	draw_circle(pivot, 16.0, _wall_left)
	draw_arc(pivot, 16.0, 0.0, TAU, 18, _accent_color, 2.2, true)

	var dir := Vector2(cos(_turret_angle), sin(_turret_angle))
	var perp := Vector2(-dir.y, dir.x)
	var b1_start: Vector2 = pivot + perp * 4.5 + dir * 4.0
	var b1_end: Vector2 = pivot + perp * 4.5 + dir * 28.0
	var b2_start: Vector2 = pivot - perp * 4.5 + dir * 4.0
	var b2_end: Vector2 = pivot - perp * 4.5 + dir * 28.0

	draw_line(b1_start, b1_end, _outline_color, 3.4, true)
	draw_line(b2_start, b2_end, _outline_color, 3.4, true)
	draw_line(pivot + dir * 16.0 - perp * 6.0, pivot + dir * 16.0 + perp * 6.0, _accent_color, 2.5, true)
	draw_circle(pivot, 7.0, _accent_color)
	draw_circle(pivot, 3.0, _outline_color)

	if _muzzle_flash > 0.0:
		var tip: Vector2 = pivot + dir * 31.0
		draw_circle(tip, 10.0, Color(_accent_color, 0.65))
		draw_circle(tip, 5.5, _outline_color)


func _draw_sawmill_details(r_top: Vector2, r_right: Vector2, r_bottom: Vector2, r_left: Vector2, wall_h: float) -> void:
	draw_line(r_top.lerp(r_left, 0.5), r_right.lerp(r_bottom, 0.5), _accent_color, 3.0, true)

	var stack_base: Vector2 = r_top.lerp(r_left, 0.35) + Vector2(12.0, 12.0)
	var stack_rect := Rect2(stack_base.x - 8.0, stack_base.y - 24.0, 16.0, 24.0)
	draw_rect(stack_rect, _wall_right)
	draw_rect(stack_rect, _outline_color, false, 1.5)
	draw_line(
		Vector2(stack_base.x - 9.0, stack_base.y - 20.0),
		Vector2(stack_base.x + 9.0, stack_base.y - 20.0),
		_accent_color,
		3.0,
		true
	)

	var saw_center := Vector2(8.0, -wall_h)
	var saw_r: float = 15.0
	draw_circle(saw_center, saw_r, Color("#141518", 0.85))
	draw_arc(saw_center, saw_r, 0.0, TAU, 20, _saw_blade_color if is_producing else Color(_saw_blade_color, 0.4), 2.0, true)
	for i in range(4):
		var a: float = _anim_phase + float(i) * (PI * 0.5)
		var spoke := Vector2(cos(a), sin(a)) * (saw_r - 2.0)
		draw_line(saw_center - spoke, saw_center + spoke, _accent_color if is_producing else Color(_accent_color, 0.45), 2.0, true)
	draw_circle(saw_center, 3.5, _accent_color)


func _draw_coop_details(r_top: Vector2, r_right: Vector2, r_bottom: Vector2, r_left: Vector2, b_bottom: Vector2, wall_h: float) -> void:
	for frac in [0.25, 0.5, 0.75]:
		draw_line(r_top.lerp(r_right, frac), r_left.lerp(r_bottom, frac), Color(_accent_color, 0.45), 2.0, true)

	var nest_c := Vector2(0.0, -wall_h)
	draw_circle(nest_c, 13.0, Color("#141518", 0.85))
	draw_arc(nest_c, 13.0, 0.0, TAU, 18, _accent_color, 2.0, true)
	draw_circle(nest_c + Vector2(-4.0, 1.0), 4.0, _outline_color)
	draw_circle(nest_c + Vector2(4.0, 2.0), 4.0, _outline_color)
	draw_circle(nest_c + Vector2(0.0, -4.0), 3.8, _outline_color)

	var peck1: float = absf(sin(_anim_phase)) * 3.0 if is_producing else 0.0
	var peck2: float = absf(cos(_anim_phase * 0.8)) * 3.0 if is_producing else 0.0
	var hen1: Vector2 = b_bottom + Vector2(-24.0, -14.0)
	var hen2: Vector2 = b_bottom + Vector2(22.0, -16.0)
	draw_circle(hen1 + Vector2(0.0, peck1), 4.8, _outline_color)
	draw_circle(hen1 + Vector2(4.5, -2.0 + peck1), 2.4, _accent_color)
	draw_circle(hen2 + Vector2(0.0, peck2), 4.8, _outline_color)
	draw_circle(hen2 + Vector2(-4.5, -2.0 + peck2), 2.4, _accent_color)


func _draw_kitchen_details(
	r_top: Vector2,
	r_right: Vector2,
	r_bottom: Vector2,
	r_left: Vector2,
	b_bottom: Vector2,
	b_right: Vector2,
	wall_h: float
) -> void:
	draw_line(r_top.lerp(r_right, 0.5), r_left.lerp(r_bottom, 0.5), _accent_color, 3.0, true)

	var chim_base: Vector2 = r_top.lerp(r_right, 0.35) + Vector2(-8.0, 10.0)
	var chim_rect := Rect2(chim_base.x - 10.0, chim_base.y - 30.0, 20.0, 30.0)
	draw_rect(chim_rect, _wall_right)
	draw_rect(chim_rect, _outline_color, false, 1.8)
	draw_line(Vector2(chim_base.x - 12.0, chim_base.y - 26.0), Vector2(chim_base.x + 12.0, chim_base.y - 26.0), _accent_color, 3.5, true)

	if is_producing:
		for i in range(3):
			var phase: float = fmod(_anim_phase / TAU + float(i) * 0.33, 1.0)
			var puff_pos: Vector2 = chim_base + Vector2(sin(phase * TAU) * 6.0, -34.0 - phase * 26.0)
			var puff_r: float = lerpf(4.0, 9.0, phase)
			draw_circle(puff_pos, puff_r, Color(_outline_color, (1.0 - phase) * 0.55))

	var hearth_pos: Vector2 = b_bottom.lerp(b_right, 0.5) + Vector2(0.0, -18.0)
	var glow_col: Color = _accent_color if is_producing else Color(_accent_color, 0.35)
	draw_circle(hearth_pos, 11.0, Color(glow_col, 0.45))
	draw_rect(Rect2(hearth_pos.x - 8.0, hearth_pos.y - 8.0, 16.0, 14.0), glow_col)
	draw_rect(Rect2(hearth_pos.x - 8.0, hearth_pos.y - 8.0, 16.0, 14.0), _outline_color, false, 1.5)

	var pot_c := Vector2(-10.0, -wall_h + 2.0)
	draw_circle(pot_c, 12.0, Color("#141518", 0.85))
	draw_arc(pot_c, 12.0, 0.0, TAU, 18, _accent_color, 2.2, true)
	draw_circle(pot_c, 5.0, glow_col)


func _draw_smeltery_details(
	r_top: Vector2,
	r_right: Vector2,
	r_bottom: Vector2,
	r_left: Vector2,
	b_left: Vector2,
	b_bottom: Vector2,
	wall_h: float
) -> void:
	# Twin heavy foundry smokestacks
	for offset_x in [-22.0, 16.0]:
		var s_base: Vector2 = r_top + Vector2(offset_x, 20.0)
		var stack := Rect2(s_base.x - 9.0, s_base.y - 34.0, 18.0, 34.0)
		draw_rect(stack, _wall_right)
		draw_rect(stack, _outline_color, false, 1.8)
		draw_line(Vector2(s_base.x - 10.0, s_base.y - 30.0), Vector2(s_base.x + 10.0, s_base.y - 30.0), _accent_color, 3.5, true)
		if is_producing:
			var ember_phase: float = fmod(_anim_phase / TAU + (0.0 if offset_x < 0.0 else 0.5), 1.0)
			var spark_pos: Vector2 = s_base + Vector2(sin(ember_phase * TAU) * 5.0, -38.0 - ember_phase * 22.0)
			draw_circle(spark_pos, lerpf(4.5, 2.0, ember_phase), Color(_furnace_glow, (1.0 - ember_phase) * 0.9))

	# Molten steel crucible emblem on roof center
	var cruc := Vector2(0.0, -wall_h + 4.0)
	var glow: Color = _furnace_glow if is_producing else Color(_furnace_glow, 0.35)
	draw_circle(cruc, 15.0, Color("#141518", 0.9))
	draw_arc(cruc, 15.0, 0.0, TAU, 20, _accent_color, 2.4, true)
	draw_rect(Rect2(cruc.x - 8.0, cruc.y - 4.0, 16.0, 8.0), glow)
	draw_rect(Rect2(cruc.x - 8.0, cruc.y - 4.0, 16.0, 8.0), _outline_color, false, 1.2)

	# Glowing blast furnace grille on front-left flank
	var grate: Vector2 = b_left.lerp(b_bottom, 0.52) + Vector2(0.0, -20.0)
	draw_circle(grate, 14.0, Color(glow, 0.38))
	draw_rect(Rect2(grate.x - 11.0, grate.y - 8.0, 22.0, 14.0), glow)
	draw_rect(Rect2(grate.x - 11.0, grate.y - 8.0, 22.0, 14.0), _outline_color, false, 1.5)
	draw_line(Vector2(grate.x - 4.0, grate.y - 8.0), Vector2(grate.x - 4.0, grate.y + 6.0), Color("#141518"), 2.0)
	draw_line(Vector2(grate.x + 4.0, grate.y - 8.0), Vector2(grate.x + 4.0, grate.y + 6.0), Color("#141518"), 2.0)
	draw_line(r_left.lerp(r_bottom, 0.5), r_right.lerp(r_top, 0.5), Color(_accent_color, 0.45), 2.0, true)
