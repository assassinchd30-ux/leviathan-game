class_name CombatUnit
extends Node2D

enum Team {
	PLAYER,
	ENEMY,
}

enum TargetMode {
	ATTACK_SQUAD,
	FOCUS_FURNACE,
}

signal died(unit: CombatUnit)

var unit_type: String = "vanguard"
var role: String = "melee"
var team: Team = Team.PLAYER
var max_hp: int = 165
var current_hp: int = 165
var attack_damage: int = 18
var furnace_damage_multiplier: float = 1.0
var attack_range: float = 54.0
var attack_cooldown_sec: float = 0.9
var move_speed: float = 175.0
var guard_radius: float = 135.0
var guard_absorb_ratio: float = 0.55
var pull_distance_px: float = 95.0
var stun_duration_sec: float = 1.35

var is_dead: bool = false
var is_sally_raider: bool = false
var cover_bonus: float = 0.0
var elevation_bonus: float = 0.0
var stun_timer: float = 0.0
var streak_damage_bonus: float = 0.0
var kill_count: int = 0
var is_hero: bool = false
var hero_name: String = ""
var hero_trait: String = ""
var hero_level: int = 1

var _step_phase: float = 0.0
var _attack_timer: float = 0.0
var _attack_anim_timer: float = 0.0
var _hit_flash_timer: float = 0.0
var _facing_dir: float = 1.0
var _is_moving: bool = false
var _mud_step_cooldown: float = 0.0
var _footstep_cooldown: float = 0.0

var _body_color: Color = Color("#252932")
var _trim_color: Color = Color("#F4EFE6")
var _accent_color: Color = Color("#C88A6B")
var _hp_bg: Color = Color("#141518")
var _hp_fill: Color = Color("#C88A6B")
var _slash_color: Color = Color("#F4EFE6")
var _tracer_color: Color = Color("#F4EFE6")
var _dmg_normal: Color = Color("#F4EFE6")
var _dmg_heavy: Color = Color("#C88A6B")


func setup(
	p_type: String,
	p_team: Team,
	unit_cfg: Dictionary,
	colors: Dictionary
) -> void:
	unit_type = p_type
	team = p_team
	role = str(unit_cfg.get("role", "melee"))
	max_hp = maxi(1, int(unit_cfg.get("max_hp", max_hp)))
	current_hp = max_hp
	attack_damage = maxi(1, int(unit_cfg.get("attack_damage", attack_damage)))
	furnace_damage_multiplier = maxf(0.5, float(unit_cfg.get("furnace_damage_multiplier", 1.0)))
	attack_range = maxf(24.0, float(unit_cfg.get("attack_range", attack_range)))
	attack_cooldown_sec = maxf(0.2, float(unit_cfg.get("attack_cooldown_sec", attack_cooldown_sec)))
	move_speed = maxf(30.0, float(unit_cfg.get("move_speed", move_speed)))
	guard_radius = maxf(60.0, float(unit_cfg.get("guard_radius", guard_radius)))
	guard_absorb_ratio = clampf(float(unit_cfg.get("guard_absorb_ratio", guard_absorb_ratio)), 0.0, 0.75)
	pull_distance_px = maxf(20.0, float(unit_cfg.get("pull_distance_px", pull_distance_px)))
	stun_duration_sec = maxf(0.3, float(unit_cfg.get("stun_duration_sec", stun_duration_sec)))

	_hp_bg = Color(str(colors.get("hp_bg", "#141518")))
	_dmg_normal = Color(str(colors.get("dmg_text_normal", "#F4EFE6")))
	_dmg_heavy = Color(str(colors.get("dmg_text_heavy", "#C88A6B")))

	if team == Team.PLAYER:
		_body_color = Color(str(colors.get("player_body", "#252932")))
		_trim_color = Color(str(colors.get("player_trim", "#F4EFE6")))
		_accent_color = Color(str(colors.get("player_accent", "#C88A6B")))
		_hp_fill = Color(str(colors.get("hp_player", "#C88A6B")))
		_slash_color = Color(str(colors.get("slash_player", "#F4EFE6")))
		_tracer_color = Color(str(colors.get("tracer_player", "#F4EFE6")))
	else:
		_body_color = Color(str(colors.get("enemy_body", "#361C20")))
		_trim_color = Color(str(colors.get("enemy_trim", "#E07A7A")))
		_accent_color = Color(str(colors.get("enemy_accent", "#E05A3F")))
		_hp_fill = Color(str(colors.get("hp_enemy", "#C95A5A")))
		_slash_color = Color(str(colors.get("slash_enemy", "#E05A3F")))
		_tracer_color = Color(str(colors.get("tracer_enemy", "#E05A3F")))

	queue_redraw()


func apply_day_scaling(hp_mult: float, dmg_mult: float) -> void:
	max_hp = maxi(20, int(round(float(max_hp) * maxf(0.5, hp_mult))))
	current_hp = max_hp
	attack_damage = maxi(2, int(round(float(attack_damage) * maxf(0.5, dmg_mult))))
	queue_redraw()


func apply_stun(duration: float) -> void:
	if is_dead:
		return
	stun_timer = maxf(stun_timer, duration)
	_is_moving = false
	queue_redraw()


func take_damage(amount: int, vfx: CombatVfxLayer = null, allies: Array[CombatUnit] = []) -> void:
	if is_dead:
		return
	var mitigated: int = amount
	if team == Team.PLAYER and cover_bonus > 0.01:
		mitigated = maxi(1, int(round(float(amount) * (1.0 - clampf(cover_bonus, 0.0, 0.75)))))

	# Ironclad Bulwark heavy shield guard: absorbs incoming damage for nearby allies!
	if role != "tank" and not allies.is_empty():
		for ally in allies:
			if ally == self or not is_instance_valid(ally) or ally.is_dead or ally.role != "tank":
				continue
			if global_position.distance_to(ally.global_position) <= ally.guard_radius:
				var absorbed: int = maxi(1, int(round(float(mitigated) * ally.guard_absorb_ratio)))
				mitigated = maxi(1, mitigated - absorbed)
				ally.take_damage(absorbed, vfx)
				break

	current_hp = maxi(0, current_hp - mitigated)
	_hit_flash_timer = 0.12
	if vfx != null and is_instance_valid(vfx):
		vfx.spawn_damage_tick(global_position, mitigated, _dmg_normal, false)
	queue_redraw()

	if current_hp <= 0:
		AudioManager.play_sfx("unit_death", 0.9)
		is_dead = true
		died.emit(self)
	else:
		AudioManager.play_sfx("unit_hit", 0.72)


func tick_combat(
	delta: float,
	enemies: Array[CombatUnit],
	target_mode: TargetMode,
	bridge_ready: bool,
	player_entry: Vector2,
	enemy_entry: Vector2,
	target_furnace_pos: Vector2,
	furnace_callback: Callable,
	vfx: CombatVfxLayer,
	exposed_building_provider: Callable = Callable(),
	defender_leash_px: float = 270.0,
	building_repair_sec: float = 18.0,
	focus_enemy: CombatUnit = null,
	has_rally_point: bool = false,
	rally_world_pos: Vector2 = Vector2.ZERO,
	cover_provider: Callable = Callable(),
	terrain_provider: Callable = Callable(),
	allies: Array[CombatUnit] = []
) -> void:
	if is_dead:
		return

	var needs_redraw: bool = false
	if _attack_timer > 0.0:
		_attack_timer = maxf(0.0, _attack_timer - delta)
	if _attack_anim_timer > 0.0:
		_attack_anim_timer = maxf(0.0, _attack_anim_timer - delta)
		needs_redraw = true
	if _hit_flash_timer > 0.0:
		_hit_flash_timer = maxf(0.0, _hit_flash_timer - delta)
		needs_redraw = true

	if stun_timer > 0.0:
		stun_timer = maxf(0.0, stun_timer - delta)
		_is_moving = false
		queue_redraw()
		return

	# Tactical terrain modifiers (Mud Boglands -30% speed, Highland Ridge +25% ranged range/dmg, cliff height tiers)
	var terrain_speed_mult: float = 1.0
	var new_elev_bonus: float = 0.0
	var terrain_type: String = "normal"
	var my_height_tier: int = 0
	if terrain_provider.is_valid():
		var t_raw: Variant = terrain_provider.call(global_position)
		if t_raw is Dictionary:
			var t_info: Dictionary = t_raw as Dictionary
			terrain_type = str(t_info.get("type", "normal"))
			my_height_tier = int(t_info.get("height_tier", 0))
			terrain_speed_mult = maxf(0.4, float(t_info.get("speed_mult", 1.0)))
			if role == "ranged" or role == "harpooner":
				new_elev_bonus = maxf(0.0, float(t_info.get("ranged_range_bonus", 0.0)))
	if bridge_ready or is_under_titan_hull:
		my_height_tier = maxi(my_height_tier, 1)
	if not is_equal_approx(new_elev_bonus, elevation_bonus):
		elevation_bonus = new_elev_bonus
		needs_redraw = true

	# Update Obsidian Wall cover defense bonus for player soldiers
	if team == Team.PLAYER and cover_provider.is_valid():
		var new_cov: float = float(cover_provider.call(global_position))
		if not is_equal_approx(new_cov, cover_bonus):
			cover_bonus = new_cov
			needs_redraw = true
	elif cover_bonus != 0.0:
		cover_bonus = 0.0
		needs_redraw = true

	# Allow player units to rally on deck or shoot sallying ground raiders even before a bridge is locked!
	var can_act_without_bridge: bool = false
	if team == Team.PLAYER:
		can_act_without_bridge = has_rally_point or (not enemies.is_empty())
	elif is_sally_raider:
		can_act_without_bridge = true

	if not bridge_ready and not can_act_without_bridge:
		if _is_moving:
			_is_moving = false
			needs_redraw = true
		if needs_redraw:
			queue_redraw()
		return

	# Choose target: player Focus Target / Rally defense vs enemy squad vs Obsidian Wall/economy building vs Heart Furnace
	var target_unit: CombatUnit = null
	var target_building: DeckBuilding = null
	var move_to_rally_only: bool = false
	var focus_furnace: bool = (team == Team.PLAYER and target_mode == TargetMode.FOCUS_FURNACE and bridge_ready)

	if team == Team.PLAYER and focus_enemy != null and is_instance_valid(focus_enemy) and not focus_enemy.is_dead:
		target_unit = focus_enemy
	elif not focus_furnace:
		target_unit = _find_nearest_enemy(enemies)

	var eff_attack_range: float = attack_range * (1.0 + elevation_bonus)

	# If player planted a Rally Banner, maneuver there and hold/fire unless an enemy is already in engagement range!
	if team == Team.PLAYER and has_rally_point and (focus_enemy == null or not is_instance_valid(focus_enemy) or focus_enemy.is_dead):
		var dist_to_rally: float = global_position.distance_to(rally_world_pos)
		var rally_los_ok: bool = true
		if target_unit != null and (role == "ranged" or role == "harpooner") and not bridge_ready and not is_under_titan_hull:
			var tu_tier: int = 1 if target_unit.is_under_titan_hull else TerrainPhysics.get_height_tier_at(target_unit.global_position)
			rally_los_ok = not TerrainPhysics.is_los_blocked(global_position, target_unit.global_position, my_height_tier, tu_tier)
		var enemy_in_fire_range: bool = (
			target_unit != null
			and rally_los_ok
			and global_position.distance_to(target_unit.global_position) <= eff_attack_range + (35.0 if (role == "ranged" or role == "harpooner") else 65.0)
		)
		if not enemy_in_fire_range and (dist_to_rally > 42.0 or not bridge_ready):
			move_to_rally_only = true
			target_unit = null

	# Relentless destructive enemy AI: smash through blocking Obsidian Walls & exposed deck buildings
	if team == Team.ENEMY and exposed_building_provider.is_valid():
		var defender_far: bool = (
			target_unit == null
			or global_position.distance_to(target_unit.global_position) > defender_leash_px
		)
		if defender_far or role == "demolisher":
			var cand: Variant = exposed_building_provider.call(global_position)
			if cand is DeckBuilding and is_instance_valid(cand) and not (cand as DeckBuilding).is_disabled:
				var c_bldg: DeckBuilding = cand as DeckBuilding
				if c_bldg.is_wall or defender_far:
					target_building = c_bldg
					target_unit = null

	var goal_pos: Vector2 = target_furnace_pos
	var attacking_furnace: bool = bridge_ready or is_sally_raider
	var engage_range: float = eff_attack_range + 46.0

	if move_to_rally_only:
		goal_pos = rally_world_pos
		attacking_furnace = false
		engage_range = 34.0
	elif target_unit != null:
		goal_pos = target_unit.global_position
		attacking_furnace = false
		engage_range = eff_attack_range
	elif target_building != null:
		goal_pos = target_building.global_position
		attacking_furnace = false
		engage_range = eff_attack_range + 44.0
	elif not attacking_furnace:
		if _is_moving:
			_is_moving = false
			needs_redraw = true
		if needs_redraw:
			queue_redraw()
		return

	var target_height_tier: int = 0
	if target_unit != null:
		target_height_tier = 1 if target_unit.is_under_titan_hull else TerrainPhysics.get_height_tier_at(target_unit.global_position)
	elif attacking_furnace or target_building != null:
		target_height_tier = 1

	if (role == "ranged" or role == "harpooner") and not is_under_titan_hull and not bridge_ready:
		var tier_diff: int = maxi(0, my_height_tier - target_height_tier)
		var per_tier: float = float(TerrainPhysics.get_section("elevation").get("range_bonus_per_tier", 0.25))
		var tier_elev: float = maxf(new_elev_bonus, float(tier_diff) * per_tier)
		if not is_equal_approx(tier_elev, elevation_bonus):
			elevation_bonus = tier_elev
			needs_redraw = true
		eff_attack_range = attack_range * (1.0 + elevation_bonus)
		if target_unit != null and not move_to_rally_only:
			engage_range = eff_attack_range

	var to_goal: Vector2 = goal_pos - global_position
	var dist_to_goal: float = to_goal.length()
	var los_blocked: bool = false
	if not move_to_rally_only and (role == "ranged" or role == "harpooner") and not bridge_ready:
		los_blocked = TerrainPhysics.is_los_blocked(global_position, goal_pos, my_height_tier, target_height_tier)

	if dist_to_goal <= engage_range and not los_blocked:
		_is_moving = false
		if absf(to_goal.x) > 1.0:
			_facing_dir = 1.0 if to_goal.x >= 0.0 else -1.0

		if not move_to_rally_only and _attack_timer <= 0.0:
			_perform_attack(target_unit, target_building, attacking_furnace, goal_pos, furnace_callback, vfx, building_repair_sec, enemies)
			needs_redraw = true
	else:
		# Navigate via Boarding Bridge / Siege Ramp waypoints whenever crossing between hulls
		var move_target: Vector2 = _resolve_bridge_waypoint(goal_pos, player_entry, enemy_entry) if bridge_ready else goal_pos
		var to_wp: Vector2 = move_target - global_position
		var wp_dist: float = to_wp.length()
		if wp_dist > 2.0:
			var eff_speed: float = move_speed * terrain_speed_mult
			var step_vec: Vector2 = (to_wp / wp_dist) * minf(eff_speed * delta, wp_dist)
			var next_pos: Vector2 = global_position + step_vec
			if not bridge_ready and not is_under_titan_hull:
				var s_rad: float = float(TerrainPhysics.get_section("actors").get("soldier_radius", 11.0))
				next_pos = TerrainPhysics.resolve_actor_move(global_position, next_pos, s_rad, TerrainPhysics.Mover.SOLDIER, move_target)
			global_position = next_pos
			if terrain_type == "mud_bog" and not is_under_titan_hull:
				_mud_step_cooldown -= delta
				if _mud_step_cooldown <= 0.0:
					_mud_step_cooldown = float(TerrainPhysics.get_section("actors").get("mud_footprint_interval_sec", 0.55))
					TerrainPhysics.record_mud_footprint(global_position)
			if absf(to_wp.x) > 1.0:
				_facing_dir = 1.0 if to_wp.x >= 0.0 else -1.0
			_step_phase = fmod(_step_phase + delta * 12.0 * terrain_speed_mult, TAU)
			_is_moving = true
			_footstep_cooldown -= delta
			if _footstep_cooldown <= 0.0:
				_footstep_cooldown = randf_range(0.38, 0.56)
				AudioManager.play_sfx("unit_footstep", 0.55)
			needs_redraw = true
		else:
			_is_moving = false

	if needs_redraw:
		queue_redraw()


func _resolve_bridge_waypoint(goal_pos: Vector2, player_entry: Vector2, enemy_entry: Vector2) -> Vector2:
	var bridge_vec: Vector2 = enemy_entry - player_entry
	var bridge_len: float = bridge_vec.length()
	if bridge_len < 10.0:
		return goal_pos

	var dir: Vector2 = bridge_vec / bridge_len
	var mid: Vector2 = (player_entry + enemy_entry) * 0.5
	var my_proj: float = (global_position - mid).dot(dir)
	var goal_proj: float = (goal_pos - mid).dot(dir)
	var half_span: float = bridge_len * 0.5

	# Crossing from Player side -> Enemy side
	if my_proj < half_span - 18.0 and goal_proj > half_span - 10.0:
		if my_proj < -half_span + 18.0 and global_position.distance_to(player_entry) > 36.0:
			return player_entry
		return enemy_entry

	# Crossing from Enemy side -> Player side
	if my_proj > -half_span + 18.0 and goal_proj < -half_span + 10.0:
		if my_proj > half_span - 18.0 and global_position.distance_to(enemy_entry) > 36.0:
			return enemy_entry
		return player_entry

	return goal_pos


func _find_nearest_enemy(enemies: Array[CombatUnit]) -> CombatUnit:
	var best: CombatUnit = null
	var best_dist_sq: float = INF
	for candidate in enemies:
		if candidate == null or not is_instance_valid(candidate) or candidate.is_dead:
			continue
		var d_sq: float = global_position.distance_squared_to(candidate.global_position)
		if d_sq < best_dist_sq:
			best_dist_sq = d_sq
			best = candidate
	return best


func _perform_attack(
	target_unit: CombatUnit,
	target_building: DeckBuilding,
	attacking_furnace: bool,
	goal_pos: Vector2,
	furnace_callback: Callable,
	vfx: CombatVfxLayer,
	building_repair_sec: float = 12.0,
	target_allies: Array[CombatUnit] = []
) -> void:
	_attack_timer = attack_cooldown_sec
	_attack_anim_timer = 0.2

	var dir: Vector2 = (goal_pos - global_position).normalized()
	var dmg: int = attack_damage
	var heavy: bool = false

	if attacking_furnace or target_building != null:
		dmg = int(round(float(attack_damage) * furnace_damage_multiplier))
		heavy = furnace_damage_multiplier > 1.25

	if (role == "ranged" or role == "harpooner") and elevation_bonus > 0.01:
		dmg = int(round(float(dmg) * (1.0 + elevation_bonus)))

	# Last-stand rage for wounded units (<=30% HP) + active Kill-Streak bonus
	var hp_ratio: float = float(current_hp) / float(maxi(1, max_hp))
	var bonus_mult: float = 1.0 + maxf(0.0, streak_damage_bonus)
	if hp_ratio <= 0.30:
		bonus_mult += 0.25
		heavy = true
	if is_hero:
		bonus_mult += 0.10 * float(maxi(0, hero_level - 1))
	if bonus_mult > 1.001:
		dmg = maxi(1, int(round(float(dmg) * bonus_mult)))

	if role == "ranged":
		AudioManager.play_sfx("rifle_shot")
	elif role == "harpooner":
		AudioManager.play_sfx("harpoon_launch")
	elif role == "demolisher":
		AudioManager.play_sfx("breacher_blast")
	else:
		AudioManager.play_sfx("sword_slash")

	var vfx_ok: bool = (vfx != null and is_instance_valid(vfx))
	if vfx_ok:
		if role == "ranged":
			var muzzle: Vector2 = global_position + Vector2(_facing_dir * 16.0, -18.0)
			vfx.spawn_tracer(muzzle, goal_pos + Vector2(0.0, -18.0), _tracer_color)
		elif role == "harpooner":
			var muzzle: Vector2 = global_position + Vector2(_facing_dir * 16.0, -18.0)
			vfx.spawn_grapple_pull(muzzle, goal_pos + Vector2(0.0, -18.0), _accent_color)
		else:
			var slash_pos: Vector2 = global_position + dir * 24.0 + Vector2(0.0, -16.0)
			var slash_r: float = 34.0 if role == "demolisher" else 26.0
			vfx.spawn_melee_slash(slash_pos, dir, _slash_color, slash_r)

	if attacking_furnace:
		if furnace_callback.is_valid():
			furnace_callback.call(dmg)
		if vfx_ok:
			vfx.spawn_damage_tick(goal_pos + Vector2(0.0, -24.0), dmg, _dmg_heavy if heavy else _dmg_normal, heavy)
	elif target_building != null and is_instance_valid(target_building):
		target_building.take_building_damage(dmg, vfx if vfx_ok else null, building_repair_sec)
	elif target_unit != null and is_instance_valid(target_unit):
		if role == "harpooner":
			var pull_vec: Vector2 = global_position - target_unit.global_position
			var pull_dist: float = pull_vec.length()
			if pull_dist > 56.0 and pull_distance_px > 0.0:
				var yank: float = minf(pull_distance_px, pull_dist - 48.0)
				var pulled_pos: Vector2 = target_unit.global_position + (pull_vec / pull_dist) * yank
				if not target_unit.is_under_titan_hull:
					var s_rad: float = float(TerrainPhysics.get_section("actors").get("soldier_radius", 11.0))
					pulled_pos = TerrainPhysics.resolve_actor_move(target_unit.global_position, pulled_pos, s_rad, TerrainPhysics.Mover.SOLDIER, global_position)
				target_unit.global_position = pulled_pos
			if stun_duration_sec > 0.0:
				target_unit.apply_stun(stun_duration_sec)
		var was_alive: bool = not target_unit.is_dead
		target_unit.take_damage(dmg, vfx if vfx_ok else null, target_allies)
		if was_alive and target_unit.is_dead:
			kill_count += 1


var is_under_titan_hull: bool = false


func set_under_titan_hull(under: bool) -> void:
	if is_under_titan_hull != under:
		is_under_titan_hull = under
		queue_redraw()


func _draw() -> void:
	var bob: float = absf(sin(_step_phase)) * 3.5 if _is_moving else 0.0
	var stride: float = sin(_step_phase) * 3.5 if _is_moving else 0.0
	var lunge: float = (_facing_dir * 5.0) if _attack_anim_timer > 0.0 else 0.0
	var scale_f: float = 1.24 if (role == "demolisher" or role == "tank") else (0.95 if role == "ranged" else 1.05)

	var body_col: Color = _trim_color if _hit_flash_timer > 0.0 else (Color("#4D6782") if is_under_titan_hull else _body_color)
	var trim_col: Color = Color("#D8F4FF") if is_under_titan_hull else _trim_color

	# Under-hull visibility halo so troops walking beneath a Titan are always unmistakable (Section 7)
	if is_under_titan_hull:
		draw_circle(Vector2(lunge * 0.5, -14.0 - bob), 17.0 * scale_f, Color("#8AD8FF", 0.22))

	# Ironclad Bulwark subtle defensive guard aura ring
	if role == "tank" and guard_radius > 10.0:
		draw_arc(Vector2(0.0, 2.0), guard_radius * 0.42, 0.0, TAU, 28, Color(_accent_color, 0.22), 1.6, true)

	# Ground shadow
	var shadow := PackedVector2Array([
		Vector2(0.0, -5.0 * scale_f),
		Vector2(14.0 * scale_f, 1.0),
		Vector2(0.0, 7.0 * scale_f),
		Vector2(-14.0 * scale_f, 1.0),
	])
	draw_colored_polygon(shadow, Color("#0B0C0E", 0.55))

	var w_bot: float = 9.0 * scale_f
	var w_top: float = 8.0 * scale_f
	var h_top: float = 24.0 * scale_f
	var ink := Color("#111317")

	# Optional PNG sprite override: enemy units use enemy_soldier_tier1/2, player uses unit_<unit_type>
	var tint: Color = Color("#B8EAFF") if is_under_titan_hull else (Color("#FFE6CC") if _hit_flash_timer > 0.0 else Color.WHITE)
	var sprite_id: String = "unit_" + unit_type
	if team == Team.ENEMY:
		var enemy_tier_id: String = "enemy_soldier_tier2" if (unit_type in ["breacher", "bulwark", "sky_drifter"] or max_hp >= 160) else "enemy_soldier_tier1"
		if SpriteAtlasHelper.has_sprite(enemy_tier_id):
			sprite_id = enemy_tier_id
	var drew_png: bool = SpriteAtlasHelper.draw_sprite(self, sprite_id, Vector2(lunge * 0.4, -bob), scale_f, tint)
	if not drew_png:
		# Boots with ink rim
		draw_circle(Vector2(-4.5 + stride, -2.0), 3.1 * scale_f, Color("#1D2026"))
		draw_circle(Vector2(4.5 - stride, -2.0), 3.1 * scale_f, Color("#1D2026"))

		# Armored dieselpunk torso with crisp dark ink outline + brass trim
		var torso := PackedVector2Array([
			Vector2(-w_bot + lunge * 0.4, -5.0 - bob),
			Vector2(w_bot + lunge * 0.4, -5.0 - bob),
			Vector2(w_top + lunge, -h_top - bob),
			Vector2(-w_top + lunge, -h_top - bob),
		])
		draw_colored_polygon(torso, body_col)
		draw_polyline(PackedVector2Array([torso[0], torso[1], torso[2], torso[3], torso[0]]), ink, 2.2, true)
		draw_line(Vector2(-w_bot * 0.8 + lunge * 0.5, -12.0 - bob), Vector2(w_bot * 0.8 + lunge * 0.5, -12.0 - bob), _accent_color, 1.8)
		if is_under_titan_hull:
			draw_polyline(PackedVector2Array([torso[0], torso[1], torso[2], torso[3], torso[0]]), trim_col, 2.4, true)

		# Role-specific gear silhouette
		if role == "melee":
			# Deckhand Vanguard buckler + boarding sabre
			var sx: float = _facing_dir * (w_bot + 3.0) + lunge
			var shield := Rect2(sx - 3.0, -23.0 - bob, 6.0, 17.0)
			draw_rect(shield, _accent_color)
			draw_rect(shield, _trim_color, false, 1.5)
		elif role == "tank":
			# Ironclad Bulwark massive tower shield with cross-bracing
			var sx: float = _facing_dir * (w_bot + 4.5) + lunge
			var t_shield := Rect2(sx - 5.5, -30.0 - bob, 11.0, 27.0)
			draw_rect(t_shield, _body_color.lightened(0.14))
			draw_rect(t_shield, _accent_color, false, 2.2)
			draw_line(Vector2(sx, -28.0 - bob), Vector2(sx, -5.0 - bob), _trim_color, 1.8)
			draw_line(Vector2(sx - 4.5, -17.0 - bob), Vector2(sx + 4.5, -17.0 - bob), _trim_color, 1.8)
		elif role == "ranged":
			# Grapple Ranger long precision rifle barrel
			var gun_start := Vector2(lunge, -16.0 - bob)
			var gun_end := gun_start + Vector2(_facing_dir * 20.0, -2.0)
			draw_line(gun_start, gun_end, _trim_color, 3.0, true)
			draw_circle(gun_end, 2.2, _accent_color)
		elif role == "harpooner":
			# Siege Harpooner barbed grappling cannon + rope coil on back
			var coil_pos := Vector2(-_facing_dir * 8.0 + lunge, -15.0 - bob)
			draw_arc(coil_pos, 4.5, 0.0, TAU, 10, _accent_color, 1.8, true)
			var gun_start := Vector2(lunge, -17.0 - bob)
			var gun_end := gun_start + Vector2(_facing_dir * 21.0, -3.0)
			draw_line(gun_start, gun_end, _trim_color, 3.6, true)
			# Barbed harpoon tip
			var tip := gun_end + Vector2(_facing_dir * 5.0, -0.5)
			draw_line(gun_end, tip, _accent_color, 2.2, true)
			draw_line(tip, gun_end + Vector2(-_facing_dir * 2.0, -4.0), _accent_color, 1.6, true)
			draw_line(tip, gun_end + Vector2(-_facing_dir * 2.0, 3.5), _accent_color, 1.6, true)
		elif role == "demolisher":
			# Boiler Breacher heavy shoulder pauldrons + furnace-breaker maul
			draw_circle(Vector2(-w_top - 2.0 + lunge, -h_top + 4.0 - bob), 5.5, _accent_color)
			draw_circle(Vector2(w_top + 2.0 + lunge, -h_top + 4.0 - bob), 5.5, _accent_color)
			var maul_start := Vector2(_facing_dir * 6.0 + lunge, -16.0 - bob)
			var maul_end := maul_start + Vector2(_facing_dir * 16.0, -9.0)
			draw_line(maul_start, maul_end, _trim_color, 3.0, true)
			draw_rect(Rect2(maul_end.x - 5.0, maul_end.y - 5.0, 10.0, 10.0), _accent_color)

	# Helmet / head
	var head_pos := Vector2(lunge, -h_top - 6.0 - bob)
	if not drew_png:
		draw_circle(head_pos, 6.2 * scale_f, _trim_color)
		draw_arc(head_pos, 6.2 * scale_f, 0.0, TAU, 14, _accent_color, 1.8, true)

	# Stunned spinning ring above helmet when harpooned
	if stun_timer > 0.0:
		var stun_c := head_pos + Vector2(0.0, -10.0)
		draw_arc(stun_c, 7.5, 0.0, TAU, 12, Color("#E7C68E", 0.92), 1.8, true)
		var orb_ang: float = stun_timer * 9.0
		draw_circle(stun_c + Vector2(cos(orb_ang) * 7.5, sin(orb_ang) * 3.5), 2.2, Color("#F4EFE6"))

	# Compact HP bar above unit
	var bar_w: float = 30.0 * scale_f
	var bar_h: float = 5.0
	var bar_pos := Vector2(-bar_w * 0.5, -h_top - 20.0 - bob)
	var hp_frac: float = clampf(float(current_hp) / float(maxi(1, max_hp)), 0.0, 1.0)
	draw_rect(Rect2(bar_pos, Vector2(bar_w, bar_h)), Color(_hp_bg, 0.9))
	if hp_frac > 0.0:
		draw_rect(Rect2(bar_pos + Vector2(1.0, 1.0), Vector2((bar_w - 2.0) * hp_frac, bar_h - 2.0)), _hp_fill)
	draw_rect(Rect2(bar_pos, Vector2(bar_w, bar_h)), Color(_trim_color, 0.7), false, 1.0)

	# Warm-ivory shield pip when taking cover behind an Obsidian Wall
	var pip_offset_x: float = 0.0
	if team == Team.PLAYER and cover_bonus > 0.01:
		var sh_c := Vector2(pip_offset_x, bar_pos.y - 8.0)
		var sh_poly := PackedVector2Array([
			sh_c + Vector2(-5.0, -5.0),
			sh_c + Vector2(5.0, -5.0),
			sh_c + Vector2(5.0, 1.0),
			sh_c + Vector2(0.0, 6.0),
			sh_c + Vector2(-5.0, 1.0),
		])
		draw_colored_polygon(sh_poly, Color("#C88A6B"))
		draw_polyline(PackedVector2Array([sh_poly[0], sh_poly[1], sh_poly[2], sh_poly[3], sh_poly[4], sh_poly[0]]), Color("#F4EFE6"), 1.2, true)
		pip_offset_x += 12.0

	# Highland Ridge elevation bonus chevron (^) when ranged unit holds high ground
	if elevation_bonus > 0.01:
		var el_c := Vector2(pip_offset_x, bar_pos.y - 8.0)
		draw_polyline(PackedVector2Array([
			el_c + Vector2(-5.0, 3.0),
			el_c + Vector2(0.0, -4.0),
			el_c + Vector2(5.0, 3.0),
		]), Color("#F4EFE6"), 2.0, true)
		draw_polyline(PackedVector2Array([
			el_c + Vector2(-4.0, 6.0),
			el_c + Vector2(0.0, 0.0),
			el_c + Vector2(4.0, 6.0),
		]), Color("#C88A6B"), 1.6, true)

