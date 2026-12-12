class_name EnemyTitan
extends Node2D

enum EnemyState {
	APPROACHING,
	IN_RANGE_HOLD,
	GRAPPLED,
}

signal furnace_destroyed

var hull_half_width: float = 560.0
var hull_half_height: float = 280.0
var hull_thickness: float = 62.0
var deck_elevation_y: float = -48.0
var leg_spread_x: float = 115.0
var leg_drop_y: float = 135.0
var leg_width: float = 34.0

var max_hp: int = 1000
var current_hp: int = 1000
var legs_max_hp: int = 380
var legs_hp: int = 380
var boilers_max_hp: int = 340
var boilers_hp: int = 340
var visible_army_count: int = 0
var is_stealthed: bool = false
var archetype_id: String = "fast_hunter"
var archetype_name: String = "Fast Hunter"
var preferred_attacks: Array[String] = ["ram", "harpoon_lock", "ladders"]
var cloak_detect_range: float = 620.0
var ambush_damage_mult: float = 1.0
var carries_siege_towers: bool = false
var archetype_turret_count: int = 2
var _special_attack_timer: float = 5.0
var _stealth_announced: bool = false
var armor_reduction: float = 0.0
var expedition_day: int = 1
var doctrine_id: String = "dreadnought_vanguard"
var doctrine_name: String = "Dreadnought Vanguard"
var counterfire_range: float = 1750.0
var counterfire_cooldown: float = 3.2
var counterfire_damage: int = 22
var building_repair_sec: float = 12.0
var approach_speed: float = 150.0
var leg_cycle_speed: float = 4.0
var leg_stride_x: float = 32.0
var leg_lift_y: float = 20.0
var hull_bob_amplitude: float = 4.5
var standoff_gap: float = 420.0

var state: EnemyState = EnemyState.APPROACHING

var _target_titan: TitanChassis = null
var _walk_phase: float = 0.0
var _walk_blend: float = 0.0
var _move_dir: Vector2 = Vector2.LEFT
var _furnace_pulse: float = 0.0
var _hit_flash_timer: float = 0.0
var _counterfire_timer: float = 2.0
var _counterfire_flash: float = 0.0
var _knockback_vel: Vector2 = Vector2.ZERO
var _yank_stun_timer: float = 0.0
var shadows_enabled: bool = true

var _shadow_color: Color = Color("#0B0C0E", 0.5)
var _hull_top: Color = Color("#26181B")
var _hull_side_left: Color = Color("#1E1215")
var _hull_side_right: Color = Color("#160D10")
var _deck_grid_color: Color = Color("#7A343B", 0.35)
var _hull_outline: Color = Color("#C95A5A")
var _hull_accent: Color = Color("#C88A6B")
var _leg_fill: Color = Color("#291B1E")
var _leg_dark: Color = Color("#1B1214")
var _leg_joint: Color = Color("#C88A6B")
var _furnace_glow: Color = Color("#E05A3F")
var _furnace_core: Color = Color("#F4EFE6")
var _furnace_ring: Color = Color("#C88A6B")
var _hp_bg: Color = Color("#141518")
var _hp_fill: Color = Color("#C95A5A")
var _hp_outline: Color = Color("#F4EFE6")


func setup(cfg: Dictionary, target_titan: TitanChassis) -> void:
	_target_titan = target_titan

	hull_half_width = maxf(240.0, float(cfg.get("hull_half_width", hull_half_width)))
	hull_half_height = maxf(120.0, float(cfg.get("hull_half_height", hull_half_height)))
	hull_thickness = maxf(20.0, float(cfg.get("hull_thickness", hull_thickness)))
	deck_elevation_y = float(cfg.get("deck_elevation_y", deck_elevation_y))
	leg_spread_x = maxf(40.0, float(cfg.get("leg_spread_x", leg_spread_x)))
	leg_drop_y = maxf(40.0, float(cfg.get("leg_drop_y", leg_drop_y)))
	leg_width = maxf(12.0, float(cfg.get("leg_width", leg_width)))

	max_hp = maxi(1, int(cfg.get("max_hp", max_hp)))
	current_hp = max_hp
	approach_speed = maxf(20.0, float(cfg.get("approach_speed", approach_speed)))
	leg_cycle_speed = maxf(0.5, float(cfg.get("leg_cycle_speed", leg_cycle_speed)))
	leg_stride_x = maxf(4.0, float(cfg.get("leg_stride_x", leg_stride_x)))
	leg_lift_y = maxf(2.0, float(cfg.get("leg_lift_y", leg_lift_y)))
	hull_bob_amplitude = maxf(0.0, float(cfg.get("hull_bob_amplitude", hull_bob_amplitude)))
	standoff_gap = maxf(160.0, float(cfg.get("standoff_gap", standoff_gap)))

	var colors_raw: Variant = cfg.get("colors", {})
	var colors: Dictionary = colors_raw if colors_raw is Dictionary else {}
	var shadow_alpha: float = clampf(float(colors.get("shadow_alpha", 0.5)), 0.0, 1.0)
	_shadow_color = Color(str(colors.get("shadow", "#0B0C0E")), shadow_alpha)
	_hull_top = Color(str(colors.get("hull_top", "#26181B")))
	_hull_side_left = Color(str(colors.get("hull_side_left", "#1E1215")))
	_hull_side_right = Color(str(colors.get("hull_side_right", "#160D10")))
	var grid_alpha: float = clampf(float(colors.get("deck_grid_alpha", 0.35)), 0.0, 1.0)
	_deck_grid_color = Color(str(colors.get("deck_grid", "#7A343B")), grid_alpha)
	_hull_outline = Color(str(colors.get("hull_outline", "#C95A5A")))
	_hull_accent = Color(str(colors.get("hull_accent", "#C88A6B")))
	_leg_fill = Color(str(colors.get("leg_fill", "#291B1E")))
	_leg_dark = Color(str(colors.get("leg_dark", "#1B1214")))
	_leg_joint = Color(str(colors.get("leg_joint", "#C88A6B")))
	_furnace_glow = Color(str(colors.get("furnace_glow", "#E05A3F")))
	_furnace_core = Color(str(colors.get("furnace_core", "#F4EFE6")))
	_furnace_ring = Color(str(colors.get("furnace_ring", "#C88A6B")))
	_hp_bg = Color(str(colors.get("hp_bg", "#141518")))
	_hp_fill = Color(str(colors.get("hp_fill", "#C95A5A")))
	_hp_outline = Color(str(colors.get("hp_outline", "#F4EFE6")))

	state = EnemyState.APPROACHING
	_counterfire_timer = 1.6
	_knockback_vel = Vector2.ZERO
	_yank_stun_timer = 0.0
	queue_redraw()


func apply_director_profile(
	day_num: int,
	p_doctrine_id: String,
	p_doctrine_name: String,
	scaled_max_hp: int,
	p_armor_reduction: float,
	speed_mult: float,
	cf_range: float,
	cf_cooldown: float,
	cf_damage: int,
	repair_sec: float
) -> void:
	expedition_day = maxi(1, day_num)
	doctrine_id = p_doctrine_id
	doctrine_name = p_doctrine_name
	max_hp = maxi(100, scaled_max_hp)
	current_hp = max_hp
	armor_reduction = clampf(p_armor_reduction, 0.0, 0.55)
	approach_speed = maxf(40.0, approach_speed * maxf(0.5, speed_mult))
	counterfire_range = maxf(600.0, cf_range)
	counterfire_cooldown = maxf(1.2, cf_cooldown)
	counterfire_damage = maxi(6, cf_damage)
	building_repair_sec = maxf(4.0, repair_sec)
	_counterfire_timer = minf(2.0, counterfire_cooldown)
	queue_redraw()


func configure_archetype(p_arch_id: String, enemies_cfg: Dictionary) -> void:
	var types_raw: Variant = enemies_cfg.get("titan_types", {})
	var types_dict: Dictionary = types_raw if types_raw is Dictionary else {}
	var chosen: String = p_arch_id if types_dict.has(p_arch_id) else "fast_hunter"
	var cfg_raw: Variant = types_dict.get(chosen, {})
	var cfg: Dictionary = cfg_raw if cfg_raw is Dictionary else {}

	archetype_id = chosen
	archetype_name = str(cfg.get("name", chosen.capitalize()))
	max_hp = maxi(400, int(cfg.get("hp", max_hp)))
	current_hp = max_hp
	armor_reduction = clampf(float(cfg.get("armor_reduction", armor_reduction)), 0.0, 0.55)
	approach_speed = maxf(65.0, float(cfg.get("speed", approach_speed)))
	hull_half_width = maxf(360.0, float(cfg.get("hull_half_width", hull_half_width)))
	hull_half_height = maxf(180.0, float(cfg.get("hull_half_height", hull_half_height)))
	carries_siege_towers = bool(cfg.get("carries_siege_towers", false))
	archetype_turret_count = maxi(1, int(cfg.get("turret_count", 2)))
	cloak_detect_range = maxf(320.0, float(cfg.get("cloak_detect_range", 620.0)))
	ambush_damage_mult = maxf(1.0, float(cfg.get("ambush_damage_mult", 1.0)))

	preferred_attacks.clear()
	var pref_raw: Variant = cfg.get("preferred_attacks", [])
	if pref_raw is Array:
		for item in pref_raw as Array:
			preferred_attacks.append(str(item))
	if preferred_attacks.is_empty():
		preferred_attacks = ["ladders", "harpoon_lock"]

	# Distinct standoff, stealth cloak, and palette accent per archetype
	is_stealthed = (archetype_id == "stealth_ambusher")
	_stealth_announced = false
	modulate = Color(1.0, 1.0, 1.0, 0.24) if is_stealthed else Color(1.0, 1.0, 1.0, 1.0)
	if archetype_id == "long_range_artillery":
		standoff_gap = maxf(980.0, float(cfg.get("standoff_range", 1350.0)) - 220.0)
		counterfire_range = maxf(1850.0, float(cfg.get("standoff_range", 1350.0)) + 450.0)
		counterfire_damage = maxi(26, int(cfg.get("shell_damage", 34)))
		counterfire_cooldown = maxf(2.2, float(cfg.get("shell_cooldown_sec", 3.8)))
		_hull_outline = Color("#E87A3E")
	elif archetype_id == "armored_fortress":
		standoff_gap = 460.0
		_hull_outline = Color("#C88A6B")
	elif archetype_id == "stealth_ambusher":
		standoff_gap = 380.0
		_hull_outline = Color("#5CCCE8")
	else:
		standoff_gap = 340.0
		_hull_outline = Color("#D64B3A")
	_special_attack_timer = 4.5
	queue_redraw()


func tick_archetype_behavior(
	delta: float,
	player_titan: TitanChassis,
	siege_mgr: SiegeAssaultManager,
	vfx: CombatVfxLayer
) -> String:
	if player_titan == null or not is_instance_valid(player_titan) or siege_mgr == null:
		return ""
	var dist: float = global_position.distance_to(player_titan.global_position)

	# Stealth Ambusher reveal logic: Searchlight Tower, Radar Array, or close range breaks cloak!
	if is_stealthed:
		var detect_r: float = cloak_detect_range
		if player_titan.get_placed_building_count("searchlight") > 0:
			detect_r = maxf(detect_r, 1180.0)
		if player_titan.get_placed_building_count("radar_upgrade") > 0:
			detect_r += 340.0
		if dist <= detect_r:
			is_stealthed = false
			modulate = Color(1.0, 1.0, 1.0, 1.0)
			if vfx != null:
				vfx.spawn_banner_callout(global_position + Vector2(0.0, -90.0), "STEALTH REVEALED!", Color("#5CCCE8"))
			queue_redraw()
			return "LYRA WARNING: Stealth Ambusher spotted on your flank!"
		elif not _stealth_announced and dist <= detect_r + 380.0:
			_stealth_announced = true
			return "LYRA SENSOR: Faint engine distortion nearby — build Searchlight or Radar Array!"

	# Archetype-driven Section 6.2 special siege & boarding assaults
	if siege_mgr.is_world_pos_flare_blinded(global_position):
		return ""
	_special_attack_timer -= delta
	if _special_attack_timer > 0.0:
		return ""

	_special_attack_timer = 9.5 if archetype_id == "armored_fortress" else 8.0
	var chosen_atk: String = preferred_attacks[randi() % maxi(1, preferred_attacks.size())]
	var spawn_origin: Vector2 = global_position.lerp(player_titan.global_position, 0.25)

	if chosen_atk == "ladders" and dist <= 1150.0:
		siege_mgr.spawn_scaling_ladder(player_titan)
	elif chosen_atk == "siege_towers" and dist <= 1650.0:
		siege_mgr.spawn_siege_tower(spawn_origin)
	elif chosen_atk == "battering_rams" and dist <= 1550.0:
		siege_mgr.spawn_battering_ram(spawn_origin)
	elif chosen_atk == "gliders" and dist <= 1900.0:
		siege_mgr.spawn_enemy_glider(global_position, player_titan.global_position)
	elif chosen_atk == "ground_cannons" and dist <= 1750.0:
		siege_mgr.spawn_ground_cannon(spawn_origin + Vector2(randf_range(-120.0, 120.0), randf_range(-90.0, 90.0)))
	elif chosen_atk == "harpoon_lock" and dist <= 1100.0 and state != EnemyState.GRAPPLED:
		siege_mgr.trigger_enemy_harpoon_pull(global_position)
	elif chosen_atk == "ram" and dist <= 980.0 and state != EnemyState.GRAPPLED:
		# Fast Hunter aggressive leg-ram dash
		var dash_dir: Vector2 = (player_titan.global_position - global_position).normalized()
		apply_knockback(dash_dir * 340.0)
		player_titan.damage_titan_part("legs", 45)
		if vfx != null:
			vfx.spawn_banner_callout(global_position + Vector2(0.0, -70.0), "HUNTER RAM!", Color("#D64B3A"))
	return ""


func get_hull_half_extents() -> Vector2:
	return Vector2(hull_half_width, hull_half_height)


func get_collision_radii(hull_scale: float = 0.86, leg_margin: float = 48.0) -> Vector2:
	return Vector2(
		hull_half_width * hull_scale + leg_margin,
		hull_half_height * hull_scale + leg_margin * 0.55
	)


func apply_knockback(impulse_vec: Vector2) -> void:
	_knockback_vel += impulse_vec
	_hit_flash_timer = 0.22
	queue_redraw()


func apply_yank_jolt(pull_vec: Vector2, stun_sec: float) -> void:
	global_position += pull_vec
	_yank_stun_timer = maxf(_yank_stun_timer, stun_sec)
	_hit_flash_timer = 0.25
	queue_redraw()


func get_deck_center_world() -> Vector2:
	return to_global(Vector2(0.0, deck_elevation_y - _get_hull_bob()))


func get_furnace_world_pos() -> Vector2:
	return get_deck_center_world()


func set_furnace_max_hp(hp: int) -> void:
	max_hp = maxi(1, hp)
	current_hp = max_hp
	queue_redraw()


func is_world_point_under_hull(world_pos: Vector2) -> bool:
	var lp: Vector2 = to_local(world_pos)
	var dy: float = lp.y - deck_elevation_y
	return (absf(lp.x) / maxf(1.0, hull_half_width) + absf(dy) / maxf(1.0, hull_half_height)) <= 1.04


func get_ysort_line_y() -> float:
	return global_position.y + deck_elevation_y + hull_half_height + hull_thickness - 8.0


func get_strength_power() -> int:
	var hull_pwr: int = int(round(float(current_hp) * 0.35))
	var army_pwr: int = visible_army_count * 45
	return maxi(0, hull_pwr + army_pwr)


func get_effective_approach_speed() -> float:
	var leg_damage_ratio: float = 1.0 - clampf(float(legs_hp) / float(maxi(1, legs_max_hp)), 0.0, 1.0)
	return approach_speed * (1.0 - leg_damage_ratio * 0.45)


func take_furnace_damage(amount: int) -> void:
	if current_hp <= 0 or amount <= 0:
		return
	var mitigated: int = maxi(1, int(round(float(amount) * (1.0 - armor_reduction))))
	current_hp = maxi(0, current_hp - mitigated)
	# Heavy impacts also physically chip Enemy Titan legs and boilers!
	if mitigated >= 20:
		if randf() < 0.5:
			legs_hp = maxi(0, legs_hp - int(round(float(mitigated) * 0.65)))
		else:
			boilers_hp = maxi(0, boilers_hp - int(round(float(mitigated) * 0.65)))
	_hit_flash_timer = 0.14
	queue_redraw()
	if current_hp <= 0:
		AudioManager.play_sfx("explosion_heavy", 1.2)
		furnace_destroyed.emit()
	else:
		AudioManager.play_sfx("hull_impact", 0.9)


func tick_counterfire(delta: float, target_titan: TitanChassis, vfx: CombatVfxLayer) -> DeckBuilding:
	if current_hp <= 0 or _yank_stun_timer > 0.0 or target_titan == null or not is_instance_valid(target_titan):
		return null
	if _counterfire_flash > 0.0:
		_counterfire_flash = maxf(0.0, _counterfire_flash - delta)
	_counterfire_timer -= delta
	if _counterfire_timer > 0.0:
		return null

	var origin_world: Vector2 = get_deck_center_world() + Vector2(0.0, -24.0)
	var sponson: DeckBuilding = target_titan.find_active_sponson_target(origin_world)
	if sponson != null and origin_world.distance_to(sponson.global_position) <= counterfire_range + hull_half_width:
		_counterfire_timer = counterfire_cooldown
		_counterfire_flash = 0.16
		AudioManager.play_sfx("cannon_fire")
		if vfx != null and is_instance_valid(vfx):
			vfx.spawn_tracer(origin_world, sponson.global_position + Vector2(0.0, -22.0), Color("#E05A3F"))
		if sponson.take_building_damage(counterfire_damage, vfx, building_repair_sec):
			return sponson
		return null

	# Suppress deck weapon operators (Main Cannon / Twin Harpoons) when in firing range!
	var op_target: Dictionary = target_titan.find_exposed_weapon_operator(origin_world)
	if not op_target.is_empty() and randf() < 0.42:
		var op_pos: Vector2 = op_target["world_pos"] as Vector2
		if origin_world.distance_to(op_pos) <= counterfire_range + hull_half_width:
			_counterfire_timer = counterfire_cooldown
			_counterfire_flash = 0.16
			AudioManager.play_sfx("rifle_shot")
			if vfx != null and is_instance_valid(vfx):
				vfx.spawn_tracer(origin_world, op_pos, Color("#E05A3F"))
			target_titan.damage_weapon_operator(str(op_target["weapon_id"]), maxi(14, int(round(float(counterfire_damage) * 1.15))), vfx)
			return null

	# If grappled and no active sponsons remain, shell the player Heart Furnace lightly
	if state == EnemyState.GRAPPLED:
		var furnace_pos: Vector2 = target_titan.get_furnace_world_pos()
		if origin_world.distance_to(furnace_pos) <= counterfire_range + hull_half_width:
			_counterfire_timer = counterfire_cooldown * 1.25
			_counterfire_flash = 0.16
			AudioManager.play_sfx("rifle_shot")
			var chip_dmg: int = maxi(4, int(round(float(counterfire_damage) * 0.45)))
			if vfx != null and is_instance_valid(vfx):
				vfx.spawn_tracer(origin_world, furnace_pos, Color("#E05A3F"))
				vfx.spawn_damage_tick(furnace_pos + Vector2(0.0, -26.0), chip_dmg, Color("#E07A48"), false)
			target_titan.take_furnace_damage(chip_dmg)
	return null


func lock_for_grapple() -> void:
	state = EnemyState.GRAPPLED


func serialize_state() -> Dictionary:
	return {
		"position": [global_position.x, global_position.y],
		"current_hp": current_hp,
		"max_hp": max_hp,
		"armor_reduction": armor_reduction,
		"expedition_day": expedition_day,
		"doctrine_id": doctrine_id,
		"doctrine_name": doctrine_name,
		"counterfire_damage": counterfire_damage,
		"counterfire_cooldown": counterfire_cooldown,
		"archetype_id": archetype_id,
		"archetype_name": archetype_name,
		"is_stealthed": is_stealthed,
		"state": int(state),
	}


func restore_state(data: Dictionary) -> void:
	var pos_raw: Variant = data.get("position", [global_position.x, global_position.y])
	if pos_raw is Array and (pos_raw as Array).size() >= 2:
		var arr: Array = pos_raw as Array
		global_position = Vector2(float(arr[0]), float(arr[1]))
	max_hp = maxi(1, int(data.get("max_hp", max_hp)))
	current_hp = clampi(int(data.get("current_hp", max_hp)), 0, max_hp)
	armor_reduction = clampf(float(data.get("armor_reduction", 0.0)), 0.0, 0.55)
	expedition_day = maxi(1, int(data.get("expedition_day", 1)))
	doctrine_id = str(data.get("doctrine_id", doctrine_id))
	doctrine_name = str(data.get("doctrine_name", doctrine_name))
	counterfire_damage = maxi(6, int(data.get("counterfire_damage", counterfire_damage)))
	counterfire_cooldown = maxf(1.2, float(data.get("counterfire_cooldown", counterfire_cooldown)))
	archetype_id = str(data.get("archetype_id", archetype_id))
	archetype_name = str(data.get("archetype_name", archetype_name))
	is_stealthed = bool(data.get("is_stealthed", false))
	modulate = Color(1.0, 1.0, 1.0, 0.24) if is_stealthed else Color(1.0, 1.0, 1.0, 1.0)
	state = int(data.get("state", int(EnemyState.APPROACHING))) as EnemyState
	_walk_blend = 0.0
	_knockback_vel = Vector2.ZERO
	_yank_stun_timer = 0.0
	queue_redraw()


func _process(delta: float) -> void:
	_furnace_pulse = fmod(_furnace_pulse + delta * 3.0, TAU)
	if _hit_flash_timer > 0.0:
		_hit_flash_timer = maxf(0.0, _hit_flash_timer - delta)
	if _yank_stun_timer > 0.0:
		_yank_stun_timer = maxf(0.0, _yank_stun_timer - delta)

	if _knockback_vel.length_squared() > 4.0:
		global_position += _knockback_vel * delta
		_knockback_vel = _knockback_vel.lerp(Vector2.ZERO, clampf(delta * 6.5, 0.0, 1.0))
	else:
		_knockback_vel = Vector2.ZERO

	var is_walking: bool = false

	if state != EnemyState.GRAPPLED and _yank_stun_timer <= 0.0 and _target_titan != null and is_instance_valid(_target_titan):
		var to_player: Vector2 = _target_titan.global_position - global_position
		var center_dist: float = to_player.length()

		if center_dist > 1.0:
			var dir_to_player: Vector2 = to_player / center_dist
			var player_ext: Vector2 = _target_titan.get_hull_half_extents()
			var enemy_edge: float = _diamond_edge_distance(dir_to_player, hull_half_width, hull_half_height)
			var player_edge: float = _diamond_edge_distance(dir_to_player, player_ext.x, player_ext.y)
			var desired_center_dist: float = enemy_edge + player_edge + standoff_gap

			if center_dist > desired_center_dist + 12.0:
				state = EnemyState.APPROACHING
				_move_dir = dir_to_player
				var step: float = minf(get_effective_approach_speed() * delta, center_dist - desired_center_dist)
				var desired_step: Vector2 = _move_dir * step
				var step_res: Dictionary = TerrainPhysics.titan_step(global_position, desired_step, hull_half_width * 0.65, hull_half_height * 0.75)
				if not bool(step_res["blocked"]):
					global_position = step_res["pos"] as Vector2
				else:
					global_position += Vector2(-_move_dir.y, _move_dir.x) * step * 0.65
				_walk_phase = fmod(_walk_phase + leg_cycle_speed * delta, TAU)
				_walk_blend = minf(1.0, _walk_blend + delta * 6.0)
				is_walking = true
			else:
				state = EnemyState.IN_RANGE_HOLD

	if not is_walking and _walk_blend > 0.0:
		_walk_blend = maxf(0.0, _walk_blend - delta * 6.0)

	queue_redraw()


static func _diamond_edge_distance(dir: Vector2, hw: float, hh: float) -> float:
	var denom: float = absf(dir.x) / maxf(1.0, hw) + absf(dir.y) / maxf(1.0, hh)
	if denom <= 0.0001:
		return hw
	return 1.0 / denom


func _get_hull_bob() -> float:
	return absf(sin(_walk_phase)) * hull_bob_amplitude * _walk_blend


func _draw() -> void:
	var hull_hw: float = hull_half_width
	var hull_hh: float = hull_half_height
	var bob_y: float = -_get_hull_bob()
	var hull_y: float = deck_elevation_y + bob_y

	var top_pt := Vector2(0.0, hull_y - hull_hh)
	var right_pt := Vector2(hull_hw, hull_y)
	var bottom_pt := Vector2(0.0, hull_y + hull_hh)
	var left_pt := Vector2(-hull_hw, hull_y)
	var drop := Vector2(0.0, hull_thickness)

	# Ground shadow beneath enemy hull (toggled by Low quality tier)
	if shadows_enabled:
		var shadow_offset := Vector2(0.0, hull_thickness + 48.0)
		var base_top := Vector2(0.0, deck_elevation_y - hull_hh)
		var base_right := Vector2(hull_hw, deck_elevation_y)
		var base_bottom := Vector2(0.0, deck_elevation_y + hull_hh)
		var base_left := Vector2(-hull_hw, deck_elevation_y)
		var shadow_poly := PackedVector2Array([
			base_top + shadow_offset * 0.65,
			base_right + Vector2(30.0, shadow_offset.y * 0.85),
			base_bottom + shadow_offset,
			base_left + Vector2(-30.0, shadow_offset.y * 0.85),
		])
		draw_colored_polygon(shadow_poly, _shadow_color)

	# 2 Rear legs (NW & NE) behind armored hull
	var sprite_tier_id: String = "enemy_titan_tier2" if archetype_id in ["armored_fortress", "long_range_artillery"] else "enemy_titan_tier1"
	var et_tint: Color = Color("#FFE4C4") if _hit_flash_timer > 0.0 else Color.WHITE
	SpriteAtlasHelper.draw_sprite(self, sprite_tier_id, Vector2(0.0, hull_y + 8.0), 1.0, et_tint)
	var nw_hip: Vector2 = top_pt.lerp(left_pt, 0.56) + Vector2(0.0, 20.0)
	var ne_hip: Vector2 = top_pt.lerp(right_pt, 0.56) + Vector2(0.0, 20.0)
	_draw_leg(nw_hip, -1.0, false, _walk_phase)
	_draw_leg(ne_hip, 1.0, false, _walk_phase + PI)

	# Dark crimson/charcoal armored flanks & deck
	var left_flank := PackedVector2Array([left_pt, bottom_pt, bottom_pt + drop, left_pt + drop])
	var right_flank := PackedVector2Array([bottom_pt, right_pt, right_pt + drop, bottom_pt + drop])
	var top_deck := PackedVector2Array([top_pt, right_pt, bottom_pt, left_pt])

	draw_colored_polygon(left_flank, _hull_side_left)
	draw_colored_polygon(right_flank, _hull_side_right)
	draw_colored_polygon(top_deck, _hull_top)

	# Subtle isometric enemy deck plating lines (6x6 visual segments)
	var grid_divs: int = 6
	for i in range(1, grid_divs):
		var frac: float = float(i) / float(grid_divs)
		draw_line(top_pt.lerp(left_pt, frac), right_pt.lerp(bottom_pt, frac), _deck_grid_color, 1.5, true)
		draw_line(top_pt.lerp(right_pt, frac), left_pt.lerp(bottom_pt, frac), _deck_grid_color, 1.5, true)

	# Flank armor seam & crisp dark crimson outline
	var mid_drop := Vector2(0.0, hull_thickness * 0.5)
	draw_line(left_pt + mid_drop, bottom_pt + mid_drop, Color(_hull_accent, 0.45), 2.0, true)
	draw_line(bottom_pt + mid_drop, right_pt + mid_drop, Color(_hull_accent, 0.45), 2.0, true)

	draw_polyline(PackedVector2Array([top_pt, right_pt, bottom_pt, left_pt, top_pt]), _hull_outline, 3.0, true)
	draw_polyline(PackedVector2Array([left_pt, left_pt + drop, bottom_pt + drop, right_pt + drop, right_pt]), _hull_outline, 2.5, true)
	draw_line(bottom_pt, bottom_pt + drop, _hull_outline, 2.5, true)

	_draw_corner_accent(top_pt, right_pt, left_pt)
	_draw_corner_accent(bottom_pt, right_pt, left_pt)
	_draw_corner_accent(left_pt, top_pt, bottom_pt)
	_draw_corner_accent(right_pt, top_pt, bottom_pt)

	# 2 Front legs (SW & SE) anchored under lower flanks
	var sw_hip: Vector2 = left_pt.lerp(bottom_pt, 0.48) + Vector2(0.0, hull_thickness * 0.72)
	var se_hip: Vector2 = right_pt.lerp(bottom_pt, 0.48) + Vector2(0.0, hull_thickness * 0.72)
	_draw_leg(sw_hip, -1.0, true, _walk_phase + PI)
	_draw_leg(se_hip, 1.0, true, _walk_phase)

	# Enemy Heart Furnace Core centered on the enemy deck
	_draw_heart_furnace(Vector2(0.0, hull_y))


func _draw_heart_furnace(center: Vector2) -> void:
	var pulse: float = 0.5 + 0.5 * sin(_furnace_pulse)

	# Outer armored furnace base (2:1 isometric octagon)
	var base_rx: float = 78.0
	var base_ry: float = 39.0
	var base_pts := PackedVector2Array([
		center + Vector2(0.0, -base_ry),
		center + Vector2(base_rx * 0.72, -base_ry * 0.72),
		center + Vector2(base_rx, 0.0),
		center + Vector2(base_rx * 0.72, base_ry * 0.72),
		center + Vector2(0.0, base_ry),
		center + Vector2(-base_rx * 0.72, base_ry * 0.72),
		center + Vector2(-base_rx, 0.0),
		center + Vector2(-base_rx * 0.72, -base_ry * 0.72),
	])
	draw_colored_polygon(base_pts, _hull_side_right)
	var base_outline := PackedVector2Array(base_pts)
	base_outline.append(base_pts[0])
	draw_polyline(base_outline, _furnace_ring, 2.5, true)

	# Raised furnace core housing
	var core_center: Vector2 = center + Vector2(0.0, -34.0)
	var wall_rect := Rect2(center.x - 42.0, core_center.y, 84.0, 34.0)
	draw_rect(wall_rect, _hull_side_left)
	draw_rect(wall_rect, _hull_outline, false, 2.0)

	# Pulsing glowing Heart Furnace ember core
	var glow_r: float = lerpf(36.0, 44.0, pulse)
	var core_glow: Color = _furnace_core if _hit_flash_timer > 0.0 else _furnace_glow
	draw_circle(core_center, glow_r, Color(core_glow, lerpf(0.24, 0.45, pulse)))
	draw_circle(core_center, 24.0, core_glow)
	draw_circle(core_center, lerpf(11.0, 14.0, pulse), _furnace_core)
	draw_arc(core_center, 26.0, 0.0, TAU, 24, _furnace_ring, 3.0, true)

	# Physical damage fire & smoke embers on legs / boilers when damaged
	if legs_hp < legs_max_hp or boilers_hp < boilers_max_hp:
		var smoke_lift: float = fmod(_furnace_pulse * 12.0, 26.0)
		var dmg_pt_l: Vector2 = center + Vector2(-94.0, 32.0 - smoke_lift)
		var dmg_pt_r: Vector2 = center + Vector2(88.0, 18.0 - smoke_lift * 0.85)
		draw_circle(dmg_pt_l, 12.0, Color("#241F1F", 0.52))
		draw_circle(dmg_pt_l + Vector2(3.0, 10.0), 6.0, Color("#E56B38", 0.72))
		draw_circle(dmg_pt_r, 10.0, Color("#241F1F", 0.46))
		draw_circle(dmg_pt_r + Vector2(-2.0, 8.0), 5.0, Color("#F2A65A", 0.65))

	# Compact HP bar hovering above the Heart Furnace
	var bar_w: float = 128.0
	var bar_h: float = 10.0
	var bar_pos: Vector2 = core_center + Vector2(-bar_w * 0.5, -52.0)
	var hp_frac: float = clampf(float(current_hp) / float(maxi(1, max_hp)), 0.0, 1.0)
	draw_rect(Rect2(bar_pos, Vector2(bar_w, bar_h)), Color(_hp_bg, 0.92))
	if hp_frac > 0.0:
		draw_rect(Rect2(bar_pos + Vector2(1.0, 1.0), Vector2((bar_w - 2.0) * hp_frac, bar_h - 2.0)), _hp_fill)
	draw_rect(Rect2(bar_pos, Vector2(bar_w, bar_h)), Color(_hp_outline, 0.8), false, 1.5)

	# Section 6.4: Visible Enemy Strength Banner (hidden if stealthed)
	if not is_stealthed:
		var font: Font = ThemeDB.fallback_font
		if font != null:
			var pwr: int = get_strength_power()
			var banner_txt: String = "%s • PWR %d • %d" % [archetype_name.to_upper(), pwr, visible_army_count]
			var leg_pct: int = int(round((float(legs_hp) / float(maxi(1, legs_max_hp))) * 100.0))
			if leg_pct < 90:
				banner_txt += " • L:%d%%" % leg_pct
			var b_rect := Rect2(core_center.x - 122.0, bar_pos.y - 28.0, 244.0, 22.0)
			draw_rect(b_rect, Color("#141518", 0.90))
			draw_rect(b_rect, _hull_outline, false, 1.6)
			draw_string(font, b_rect.position + Vector2(6.0, 15.0), banner_txt, HORIZONTAL_ALIGNMENT_CENTER, b_rect.size.x - 12.0, 10, Color("#F4EFE6"))


func _draw_leg(hip: Vector2, side_dir: float, is_front: bool, phase: float) -> void:
	var stride_offset: Vector2 = _move_dir * (sin(phase) * leg_stride_x * _walk_blend)
	var lift_y: float = maxf(0.0, cos(phase)) * leg_lift_y * _walk_blend

	var base_knee: Vector2 = hip + Vector2(side_dir * leg_spread_x * 0.78, -12.0 if not is_front else 20.0)
	var base_foot: Vector2 = base_knee + Vector2(side_dir * leg_spread_x * 0.42, leg_drop_y * (0.78 if not is_front else 0.92))

	var ground_foot: Vector2 = base_foot + stride_offset
	var foot: Vector2 = ground_foot + Vector2(0.0, -lift_y)
	var knee: Vector2 = base_knee + stride_offset * 0.55 + Vector2(0.0, -lift_y * 0.55)

	var shadow_scale: float = lerpf(1.0, 0.78, lift_y / maxf(1.0, leg_lift_y))
	var foot_shadow := PackedVector2Array([
		ground_foot + Vector2(0.0, -12.0 * shadow_scale),
		ground_foot + Vector2(46.0 * shadow_scale, 10.0 * shadow_scale),
		ground_foot + Vector2(0.0, 26.0 * shadow_scale),
		ground_foot + Vector2(-46.0 * shadow_scale, 10.0 * shadow_scale),
	])
	draw_colored_polygon(foot_shadow, _shadow_color)

	var fill: Color = _leg_fill if is_front else _leg_dark
	_draw_thick_strut(hip, knee, leg_width * 0.9, fill)
	_draw_thick_strut(knee, foot, leg_width * 0.72, fill)

	var pad := PackedVector2Array([
		foot + Vector2(0.0, -14.0),
		foot + Vector2(38.0, 4.0),
		foot + Vector2(0.0, 18.0),
		foot + Vector2(-38.0, 4.0),
	])
	draw_colored_polygon(pad, fill)
	draw_polyline(PackedVector2Array([pad[0], pad[1], pad[2], pad[3], pad[0]]), _hull_outline, 2.0, true)

	draw_circle(hip, 9.5, _leg_joint)
	draw_circle(knee, 11.0, _leg_joint)
	draw_arc(knee, 11.0, 0.0, TAU, 16, _hull_outline, 1.5, true)


func _draw_thick_strut(a: Vector2, b: Vector2, width: float, fill: Color) -> void:
	var dir: Vector2 = (b - a).normalized()
	var perp: Vector2 = Vector2(-dir.y, dir.x) * (width * 0.5)
	var quad := PackedVector2Array([a + perp, b + perp, b - perp, a - perp])
	draw_colored_polygon(quad, fill)
	draw_polyline(PackedVector2Array([quad[0], quad[1], quad[2], quad[3], quad[0]]), _hull_outline, 2.0, true)


func _draw_corner_accent(corner: Vector2, adj_a: Vector2, adj_b: Vector2) -> void:
	var arm_a: Vector2 = corner.lerp(adj_a, 0.07)
	var arm_b: Vector2 = corner.lerp(adj_b, 0.07)
	draw_polyline(PackedVector2Array([arm_a, corner, arm_b]), _hull_accent, 3.5, true)
