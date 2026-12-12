class_name SiegeAssaultManager
extends Node2D

signal enemy_boarder_spawn_requested(unit_type: String, world_pos: Vector2, source_tag: String)
signal player_sky_drifter_landed(world_pos: Vector2, flare_blind: bool)
signal status_alert_requested(msg: String)

var _enemies_cfg: Dictionary = {}
var _units_cfg: Dictionary = {}

# Active Section 6.2 enemy siege engines & boarding threats
var ladders: Array[Dictionary] = []
var siege_towers: Array[Dictionary] = []
var battering_rams: Array[Dictionary] = []
var enemy_gliders: Array[Dictionary] = []
var ground_cannons: Array[Dictionary] = []
var active_harpoon_pull: Dictionary = {} # { active, timer, pull_force, source_pos }

# Active Section 9 player Sky-Drifter airborne gliders & Flare Blind zones
var player_gliders: Array[Dictionary] = []
var flare_blind_zones: Array[Dictionary] = []

var _anim_time: float = 0.0
var _flak_fire_accum: float = 0.0


func configure(enemies_cfg: Dictionary, units_cfg: Dictionary) -> void:
	_enemies_cfg = enemies_cfg
	_units_cfg = units_cfg


func clear_all() -> void:
	ladders.clear()
	siege_towers.clear()
	battering_rams.clear()
	enemy_gliders.clear()
	ground_cannons.clear()
	player_gliders.clear()
	flare_blind_zones.clear()
	active_harpoon_pull.clear()
	queue_redraw()


func _attack_cfg(key: String) -> Dictionary:
	var m_raw: Variant = _enemies_cfg.get("attack_methods", {})
	if m_raw is Dictionary:
		var e: Variant = (m_raw as Dictionary).get(key, {})
		if e is Dictionary:
			return e as Dictionary
	return {}


func spawn_scaling_ladder(titan: TitanChassis, side_angle: float = -999.0) -> void:
	if titan == null or not is_instance_valid(titan) or ladders.size() >= 6:
		return
	var cfg: Dictionary = _attack_cfg("ladders")
	var ang: float = side_angle if side_angle > -100.0 else randf_range(0.25, PI - 0.25)
	var ext: Vector2 = titan.get_hull_half_extents()
	var local_edge := Vector2(cos(ang) * ext.x * 0.85, titan.deck_elevation_y + sin(ang) * ext.y * 0.85)
	ladders.append({
		"local_offset": local_edge,
		"elapsed": 0.0,
		"climb_time": maxf(2.0, float(cfg.get("climb_time_sec", 4.0))),
		"hp": 100,
		"units_count": maxi(1, int(cfg.get("units_per_ladder", 2))),
	})
	status_alert_requested.emit("CLIMBERS! Scaling ladders on hull — tap ladder or use Stomp & Shake!")
	AudioManager.play_sfx("ramp_clank")
	queue_redraw()


func spawn_siege_tower(origin_world: Vector2) -> void:
	if siege_towers.size() >= 3:
		return
	var cfg: Dictionary = _attack_cfg("siege_towers")
	var max_hp: int = maxi(120, int(cfg.get("hp", 320)))
	siege_towers.append({
		"pos": origin_world,
		"hp": max_hp,
		"max_hp": max_hp,
		"speed": maxf(50.0, float(cfg.get("move_speed", 95.0))),
		"bridge_sec": maxf(1.0, float(cfg.get("bridge_deploy_sec", 2.2))),
		"bridge_progress": 0.0,
		"docked": false,
		"spawn_timer": 1.4,
		"boarders_left": 5,
		"flash": 0.0,
	})
	status_alert_requested.emit("SIEGE TOWER rolling toward your hull — focus cannon fire!")
	AudioManager.play_sfx("anchor_slam")
	queue_redraw()


func spawn_battering_ram(origin_world: Vector2) -> void:
	if battering_rams.size() >= 3:
		return
	var cfg: Dictionary = _attack_cfg("battering_rams")
	var max_hp: int = maxi(120, int(cfg.get("hp", 280)))
	battering_rams.append({
		"pos": origin_world,
		"hp": max_hp,
		"max_hp": max_hp,
		"speed": 118.0,
		"hit_damage": maxi(20, int(cfg.get("hit_damage", 65))),
		"cooldown": maxf(1.5, float(cfg.get("cooldown_sec", 3.2))),
		"timer": 0.8,
		"spike_mitigation": clampf(float(cfg.get("spike_mitigation", 0.40)), 0.1, 0.75),
		"flash": 0.0,
	})
	status_alert_requested.emit("BATTERING RAM charging your legs & hull!")
	queue_redraw()


func spawn_enemy_glider(origin_world: Vector2, target_world: Vector2) -> void:
	if enemy_gliders.size() >= 5:
		return
	var cfg: Dictionary = _attack_cfg("gliders")
	var max_hp: int = maxi(40, int(cfg.get("hp", 85)))
	enemy_gliders.append({
		"pos": origin_world,
		"start": origin_world,
		"target": target_world,
		"hp": max_hp,
		"max_hp": max_hp,
		"speed": maxf(140.0, float(cfg.get("flight_speed", 260.0))),
		"flak_mult": maxf(1.2, float(cfg.get("flak_bonus_mult", 2.2))),
		"altitude": 88.0,
		"flash": 0.0,
	})
	status_alert_requested.emit("AIR RAID! Enemy Sky-Drifter gliders inbound — Flak Batteries engaging!")
	AudioManager.play_sfx("harpoon_launch")
	queue_redraw()


func spawn_ground_cannon(origin_world: Vector2) -> void:
	if ground_cannons.size() >= 4:
		return
	var cfg: Dictionary = _attack_cfg("ground_cannons")
	var max_hp: int = maxi(60, int(cfg.get("hp", 140)))
	ground_cannons.append({
		"pos": origin_world,
		"hp": max_hp,
		"max_hp": max_hp,
		"range": maxf(500.0, float(cfg.get("range", 1100.0))),
		"damage": maxi(10, int(cfg.get("damage", 26))),
		"cooldown": maxf(2.0, float(cfg.get("cooldown_sec", 4.2))),
		"timer": 1.6,
		"flash": 0.0,
	})
	status_alert_requested.emit("GROUND CANNON crew deployed on terrain — shelling Titan legs!")
	queue_redraw()


func trigger_enemy_harpoon_pull(source_pos: Vector2) -> void:
	var cfg: Dictionary = _attack_cfg("harpoon_lock")
	active_harpoon_pull = {
		"active": true,
		"timer": maxf(2.0, float(cfg.get("lock_duration_sec", 6.0))),
		"pull_force": maxf(60.0, float(cfg.get("pull_force", 140.0))),
		"source_pos": source_pos,
	}
	status_alert_requested.emit("ENEMY HARPOON LOCK! Rival Titan is reeling your hull in!")
	AudioManager.play_sfx("harpoon_launch")
	queue_redraw()


func launch_player_sky_drifter(origin_world: Vector2, target_world: Vector2, use_flare: bool = true) -> void:
	var core_raw: Variant = _units_cfg.get("core_roster", {})
	var sd_cfg: Dictionary = (core_raw as Dictionary).get("sky_drifter", {}) if core_raw is Dictionary else {}
	var max_hp: int = maxi(60, int(sd_cfg.get("max_hp", 110)))
	player_gliders.append({
		"pos": origin_world,
		"start": origin_world,
		"target": target_world,
		"hp": max_hp,
		"max_hp": max_hp,
		"speed": maxf(180.0, float(sd_cfg.get("speed", 265.0))),
		"bomb_damage": maxi(24, int(sd_cfg.get("damage", 26)) * 2),
		"flak_vuln": maxf(1.2, float(sd_cfg.get("flak_vuln_mult", 2.0))),
		"use_flare": use_flare,
		"altitude": 96.0,
		"flash": 0.0,
	})
	AudioManager.play_sfx("harpoon_launch")
	queue_redraw()


func is_world_pos_flare_blinded(world_pos: Vector2) -> bool:
	for fz in flare_blind_zones:
		if world_pos.distance_to(fz["pos"] as Vector2) <= float(fz["radius"]):
			return true
	return false


func try_cut_ladder_near(world_pos: Vector2, titan: TitanChassis, vfx: CombatVfxLayer) -> bool:
	if titan == null or not is_instance_valid(titan):
		return false
	for i in range(ladders.size() - 1, -1, -1):
		var ld: Dictionary = ladders[i]
		var lw: Vector2 = titan.to_global(ld["local_offset"] as Vector2)
		if world_pos.distance_to(lw) <= 105.0:
			ladders.remove_at(i)
			if vfx != null:
				vfx.spawn_debris_burst(lw, 8, Color("#C88A6B"), Color("#F4EFE6"))
				vfx.spawn_banner_callout(lw, "LADDER CUT!", Color("#F4EFE6"))
			AudioManager.play_sfx("sword_slash")
			queue_redraw()
			return true
	return false


func clear_all_climbers(titan: TitanChassis, vfx: CombatVfxLayer, callout_text: String = "CLIMBERS THROWN OFF!") -> int:
	var cleared: int = ladders.size()
	if titan != null and is_instance_valid(titan) and vfx != null:
		for ld in ladders:
			var lw: Vector2 = titan.to_global(ld["local_offset"] as Vector2)
			vfx.spawn_debris_burst(lw, 7, Color("#E87A3E"), Color("#F4EFE6"))
		if cleared > 0:
			vfx.spawn_banner_callout(titan.global_position + Vector2(0.0, -90.0), callout_text, Color("#F4EFE6"))
	ladders.clear()
	queue_redraw()
	return cleared


func damage_siege_engine_near(world_pos: Vector2, max_range: float, dmg: int, vfx: CombatVfxLayer, is_flak: bool = false) -> bool:
	# 1. Flak prioritizes airborne Enemy Gliders with bonus multiplier
	if is_flak:
		for i in range(enemy_gliders.size() - 1, -1, -1):
			var g: Dictionary = enemy_gliders[i]
			var gp: Vector2 = g["pos"] as Vector2
			if gp.distance_to(world_pos) <= max_range:
				var dealt: int = maxi(1, int(round(float(dmg) * float(g.get("flak_mult", 2.2)))))
				g["hp"] = maxi(0, int(g["hp"]) - dealt)
				g["flash"] = 0.16
				if vfx != null:
					vfx.spawn_tracer(world_pos, gp + Vector2(0.0, -float(g["altitude"])), Color("#5CCCE8"))
					vfx.spawn_damage_tick(gp + Vector2(0.0, -float(g["altitude"])), dealt, Color("#5CCCE8"), int(g["hp"]) <= 0)
				if int(g["hp"]) <= 0:
					if vfx != null:
						vfx.spawn_debris_burst(gp + Vector2(0.0, -54.0), 8, Color("#C95A5A"), Color("#5CCCE8"))
						vfx.spawn_banner_callout(gp, "GLIDER SHOT DOWN!", Color("#5CCCE8"))
					enemy_gliders.remove_at(i)
				queue_redraw()
				return true

	# 2. Siege Towers
	for i in range(siege_towers.size() - 1, -1, -1):
		var st: Dictionary = siege_towers[i]
		var sp: Vector2 = st["pos"] as Vector2
		if sp.distance_to(world_pos) <= max_range:
			st["hp"] = maxi(0, int(st["hp"]) - dmg)
			st["flash"] = 0.16
			if vfx != null:
				vfx.spawn_tracer(world_pos, sp + Vector2(0.0, -32.0), Color("#F4EFE6"))
				vfx.spawn_damage_tick(sp + Vector2(0.0, -48.0), dmg, Color("#F4EFE6"), int(st["hp"]) <= 0)
			if int(st["hp"]) <= 0:
				if vfx != null:
					vfx.spawn_debris_burst(sp, 12, Color("#C88A6B"), Color("#C95A5A"))
					vfx.spawn_banner_callout(sp, "SIEGE TOWER WRECKED!", Color("#C88A6B"))
				siege_towers.remove_at(i)
			queue_redraw()
			return true

	# 3. Battering Rams
	for i in range(battering_rams.size() - 1, -1, -1):
		var br: Dictionary = battering_rams[i]
		var bp: Vector2 = br["pos"] as Vector2
		if bp.distance_to(world_pos) <= max_range:
			br["hp"] = maxi(0, int(br["hp"]) - dmg)
			br["flash"] = 0.16
			if vfx != null:
				vfx.spawn_tracer(world_pos, bp + Vector2(0.0, -14.0), Color("#F4EFE6"))
				vfx.spawn_damage_tick(bp + Vector2(0.0, -24.0), dmg, Color("#F4EFE6"), int(br["hp"]) <= 0)
			if int(br["hp"]) <= 0:
				if vfx != null:
					vfx.spawn_debris_burst(bp, 10, Color("#C88A6B"), Color("#F4EFE6"))
					vfx.spawn_banner_callout(bp, "RAM DESTROYED!", Color("#C88A6B"))
				battering_rams.remove_at(i)
			queue_redraw()
			return true

	# 4. Ground Cannons
	for i in range(ground_cannons.size() - 1, -1, -1):
		var gc: Dictionary = ground_cannons[i]
		var gp: Vector2 = gc["pos"] as Vector2
		if gp.distance_to(world_pos) <= max_range:
			gc["hp"] = maxi(0, int(gc["hp"]) - dmg)
			gc["flash"] = 0.16
			if vfx != null:
				vfx.spawn_tracer(world_pos, gp + Vector2(0.0, -12.0), Color("#F4EFE6"))
				vfx.spawn_damage_tick(gp + Vector2(0.0, -22.0), dmg, Color("#F4EFE6"), int(gc["hp"]) <= 0)
			if int(gc["hp"]) <= 0:
				if vfx != null:
					vfx.spawn_debris_burst(gp, 9, Color("#E87A3E"), Color("#F4EFE6"))
					vfx.spawn_banner_callout(gp, "CANNON SILENCED!", Color("#F4EFE6"))
				ground_cannons.remove_at(i)
			queue_redraw()
			return true

	# 5. Non-flak fallback vs Enemy Gliders
	for i in range(enemy_gliders.size() - 1, -1, -1):
		var g2: Dictionary = enemy_gliders[i]
		var g2p: Vector2 = g2["pos"] as Vector2
		if g2p.distance_to(world_pos) <= max_range:
			g2["hp"] = maxi(0, int(g2["hp"]) - dmg)
			g2["flash"] = 0.16
			if vfx != null:
				vfx.spawn_damage_tick(g2p + Vector2(0.0, -float(g2["altitude"])), dmg, Color("#F4EFE6"), int(g2["hp"]) <= 0)
			if int(g2["hp"]) <= 0:
				enemy_gliders.remove_at(i)
			queue_redraw()
			return true
	return false


func tick_siege_engines(
	delta: float,
	titan: TitanChassis,
	enemy_titan: EnemyTitan,
	active_fort: EnemyFortress,
	player_units: Array,
	vfx: CombatVfxLayer
) -> void:
	_anim_time += delta
	if titan == null or not is_instance_valid(titan):
		return

	# 0. Decay Flare Blind zones
	for i in range(flare_blind_zones.size() - 1, -1, -1):
		var fz: Dictionary = flare_blind_zones[i]
		fz["timer"] = float(fz["timer"]) - delta
		if float(fz["timer"]) <= 0.0:
			flare_blind_zones.remove_at(i)

	# 1. Enemy Titan Harpoon Lock pull
	if bool(active_harpoon_pull.get("active", false)):
		active_harpoon_pull["timer"] = float(active_harpoon_pull.get("timer", 0.0)) - delta
		if enemy_titan != null and is_instance_valid(enemy_titan):
			active_harpoon_pull["source_pos"] = enemy_titan.global_position
			var to_src: Vector2 = enemy_titan.global_position - titan.global_position
			if to_src.length() > 420.0:
				var pull_step: Vector2 = to_src.normalized() * float(active_harpoon_pull.get("pull_force", 140.0)) * delta
				titan.global_position = titan.clamp_walk_target(titan.global_position + pull_step)
		if float(active_harpoon_pull.get("timer", 0.0)) <= 0.0 or enemy_titan == null or not is_instance_valid(enemy_titan):
			active_harpoon_pull["active"] = false

	# 2. Scaling Ladders climbing the player Titan hull
	var has_flame_or_oil: bool = titan.get_placed_building_count("flamethrower") > 0 or titan.get_placed_building_count("boiling_oil") > 0
	for i in range(ladders.size() - 1, -1, -1):
		var ld: Dictionary = ladders[i]
		if has_flame_or_oil:
			ld["hp"] = int(ld["hp"]) - int(round(delta * 42.0))
			if int(ld["hp"]) <= 0:
				var lw_burn: Vector2 = titan.to_global(ld["local_offset"] as Vector2)
				if vfx != null:
					vfx.spawn_debris_burst(lw_burn, 7, Color("#E87A3E"), Color("#F2A65A"))
					vfx.spawn_banner_callout(lw_burn, "CLIMBERS BURNED!", Color("#E87A3E"))
				ladders.remove_at(i)
				continue
		ld["elapsed"] = float(ld["elapsed"]) + delta
		if float(ld["elapsed"]) >= float(ld["climb_time"]):
			var land_pos: Vector2 = titan.to_global((ld["local_offset"] as Vector2) * 0.65)
			var cnt: int = int(ld.get("units_count", 2))
			for _u in range(cnt):
				enemy_boarder_spawn_requested.emit("vanguard", land_pos + Vector2(randf_range(-24.0, 24.0), randf_range(-16.0, 16.0)), "ladder")
			ladders.remove_at(i)

	# 3. Rolling Siege Towers advancing and deploying bridges
	var titan_ext: Vector2 = titan.get_hull_half_extents()
	for i in range(siege_towers.size() - 1, -1, -1):
		var st: Dictionary = siege_towers[i]
		st["flash"] = maxf(0.0, float(st["flash"]) - delta)
		var pos: Vector2 = st["pos"] as Vector2
		var to_titan: Vector2 = titan.global_position - pos
		var dist: float = to_titan.length()
		var dock_dist: float = titan_ext.x * 0.72 + 54.0
		if dist > dock_dist:
			st["docked"] = false
			st["pos"] = pos + to_titan.normalized() * float(st["speed"]) * delta
		else:
			st["docked"] = true
			st["bridge_progress"] = minf(1.0, float(st["bridge_progress"]) + delta / float(st["bridge_sec"]))
			if float(st["bridge_progress"]) >= 1.0 and int(st["boarders_left"]) > 0:
				st["spawn_timer"] = float(st["spawn_timer"]) - delta
				if float(st["spawn_timer"]) <= 0.0:
					st["spawn_timer"] = 2.6
					st["boarders_left"] = int(st["boarders_left"]) - 1
					var deck_drop: Vector2 = titan.global_position.lerp(pos, 0.35)
					enemy_boarder_spawn_requested.emit("breacher" if int(st["boarders_left"]) % 2 == 0 else "vanguard", deck_drop, "siege_tower")

	# 4. Battering Rams slamming hull/legs (mitigated & reflected by Spiked Armor Plating!)
	for i in range(battering_rams.size() - 1, -1, -1):
		var br: Dictionary = battering_rams[i]
		br["flash"] = maxf(0.0, float(br["flash"]) - delta)
		var pos: Vector2 = br["pos"] as Vector2
		var to_titan: Vector2 = titan.global_position - pos
		var dist: float = to_titan.length()
		var ram_dist: float = titan_ext.x * 0.65 + 42.0
		if dist > ram_dist:
			br["pos"] = pos + to_titan.normalized() * float(br["speed"]) * delta
		else:
			br["timer"] = float(br["timer"]) - delta
			if float(br["timer"]) <= 0.0:
				br["timer"] = float(br["cooldown"])
				var raw_dmg: float = float(br["hit_damage"])
				if titan.has_spiked_armor:
					var mit: float = float(br.get("spike_mitigation", 0.40))
					raw_dmg *= (1.0 - mit)
					var ref_dmg: int = maxi(15, int(round(float(br["hit_damage"]) * mit)))
					br["hp"] = maxi(0, int(br["hp"]) - ref_dmg)
					br["flash"] = 0.2
					if vfx != null:
						vfx.spawn_damage_tick(pos + Vector2(0.0, -24.0), ref_dmg, Color("#C88A6B"), int(br["hp"]) <= 0)
						vfx.spawn_banner_callout(pos, "SPIKED ARMOR!", Color("#C88A6B"))
				var final_dmg: int = maxi(8, int(round(raw_dmg)))
				titan.damage_titan_part("legs", final_dmg)
				titan.damage_titan_part("hull", int(round(float(final_dmg) * 0.5)))
				if vfx != null:
					vfx.spawn_damage_tick(pos + Vector2(0.0, -40.0), final_dmg, Color("#D64B3A"), true)
					vfx.spawn_debris_burst(pos, 6, Color("#E87A3E"), Color("#F4EFE6"))
				AudioManager.play_sfx("anchor_slam")
				if int(br["hp"]) <= 0:
					battering_rams.remove_at(i)

	# 5. Airborne Enemy Gliders flying over defenses to drop boarders inside deck
	for i in range(enemy_gliders.size() - 1, -1, -1):
		var g: Dictionary = enemy_gliders[i]
		g["flash"] = maxf(0.0, float(g["flash"]) - delta)
		var gp: Vector2 = g["pos"] as Vector2
		var tgt: Vector2 = titan.global_position + Vector2(randf_range(-18.0, 18.0), randf_range(-10.0, 10.0))
		var diff: Vector2 = tgt - gp
		var d: float = diff.length()
		if d <= 52.0:
			if vfx != null:
				vfx.spawn_debris_burst(gp, 6, Color("#C95A5A"), Color("#F4EFE6"))
			enemy_boarder_spawn_requested.emit("rifleman", gp, "glider")
			enemy_boarder_spawn_requested.emit("vanguard", gp + Vector2(22.0, 8.0), "glider")
			enemy_gliders.remove_at(i)
		else:
			g["pos"] = gp + (diff / d) * float(g["speed"]) * delta
			g["altitude"] = lerpf(16.0, 92.0, clampf(d / 650.0, 0.0, 1.0))

	# 6. Ground Cannon Crews shelling legs, hull, and deck buildings
	for i in range(ground_cannons.size() - 1, -1, -1):
		var gc: Dictionary = ground_cannons[i]
		gc["flash"] = maxf(0.0, float(gc["flash"]) - delta)
		var gcp: Vector2 = gc["pos"] as Vector2
		if is_world_pos_flare_blinded(gcp):
			continue
		if gcp.distance_to(titan.global_position) <= float(gc["range"]):
			gc["timer"] = float(gc["timer"]) - delta
			if float(gc["timer"]) <= 0.0:
				gc["timer"] = float(gc["cooldown"])
				var dmg: int = int(gc["damage"])
				titan.damage_titan_part("legs", int(round(float(dmg) * 0.6)))
				titan.take_furnace_damage(int(round(float(dmg) * 0.55)))
				if vfx != null:
					vfx.spawn_tracer(gcp + Vector2(0.0, -18.0), titan.global_position + Vector2(0.0, -24.0), Color("#E06844"))
					vfx.spawn_damage_tick(titan.global_position + Vector2(randf_range(-80.0, 80.0), -20.0), dmg, Color("#E06844"), false)
				AudioManager.play_sfx("breacher_blast")

	# 7. Player Sky-Drifter Gliders (Dive Ambush + Flare Blind + vulnerable to enemy castle/flak in air!)
	for i in range(player_gliders.size() - 1, -1, -1):
		var pg: Dictionary = player_gliders[i]
		pg["flash"] = maxf(0.0, float(pg["flash"]) - delta)
		var pp: Vector2 = pg["pos"] as Vector2
		var tgt: Vector2 = pg["target"] as Vector2
		# Vulnerable to live Enemy Fortress towers while airborne
		if active_fort != null and not active_fort.is_destroyed and active_fort.get_alive_tower_count() > 0:
			if pp.distance_to(active_fort.global_position) <= active_fort.tower_range_px and not is_world_pos_flare_blinded(active_fort.global_position):
				if randf() < delta * 1.15:
					var aa_dmg: int = int(round(16.0 * float(pg.get("flak_vuln", 2.0))))
					pg["hp"] = maxi(0, int(pg["hp"]) - aa_dmg)
					pg["flash"] = 0.16
					if vfx != null:
						vfx.spawn_tracer(active_fort.global_position + Vector2(0.0, -54.0), pp + Vector2(0.0, -float(pg["altitude"])), Color("#D64B3A"))
						vfx.spawn_damage_tick(pp + Vector2(0.0, -float(pg["altitude"])), aa_dmg, Color("#D64B3A"), int(pg["hp"]) <= 0)
					if int(pg["hp"]) <= 0:
						player_gliders.remove_at(i)
						continue
		var diff: Vector2 = tgt - pp
		var d: float = diff.length()
		if d <= 48.0:
			# Dive Ambush bomb impact + Flare Blind burst!
			var bomb_dmg: int = int(pg.get("bomb_damage", 52))
			if vfx != null:
				vfx.spawn_debris_burst(tgt, 10, Color("#5CCCE8"), Color("#F4EFE6"))
				vfx.spawn_banner_callout(tgt, "DIVE AMBUSH!", Color("#5CCCE8"))
			if enemy_titan != null and is_instance_valid(enemy_titan) and tgt.distance_to(enemy_titan.global_position) <= 460.0:
				enemy_titan.take_furnace_damage(bomb_dmg)
				if vfx != null:
					vfx.spawn_damage_tick(enemy_titan.get_furnace_world_pos(), bomb_dmg, Color("#5CCCE8"), true)
			elif active_fort != null and not active_fort.is_destroyed and tgt.distance_to(active_fort.global_position) <= 420.0:
				active_fort.take_keep_damage(bomb_dmg, vfx)
			else:
				damage_siege_engine_near(tgt, 260.0, bomb_dmg, vfx, false)
			if bool(pg.get("use_flare", true)):
				flare_blind_zones.append({ "pos": tgt, "radius": 320.0, "timer": 4.5 })
			AudioManager.play_sfx("breacher_blast")
			player_sky_drifter_landed.emit(tgt, bool(pg.get("use_flare", true)))
			player_gliders.remove_at(i)
		else:
			pg["pos"] = pp + (diff / d) * float(pg["speed"]) * delta
			pg["altitude"] = lerpf(18.0, 98.0, clampf(d / 600.0, 0.0, 1.0))

	# 8. Player Flak / Deck Turrets & Land Squads automatically intercept siege engines & gliders
	_flak_fire_accum -= delta
	if _flak_fire_accum <= 0.0:
		_flak_fire_accum = 0.75
		var surge_mult: float = titan.get_heart_surge_damage_mult()
		for bldg in titan._placed_buildings:
			if not is_instance_valid(bldg) or not bldg.is_turret or bldg.is_disabled:
				continue
			var is_flak: bool = bldg.building_id == "flak_battery"
			var dmg: int = int(round(float(bldg.turret_damage) * surge_mult))
			if is_flak or not enemy_gliders.is_empty() or not siege_towers.is_empty() or not battering_rams.is_empty() or not ground_cannons.is_empty():
				damage_siege_engine_near(bldg.global_position, bldg.turret_range_px, dmg, vfx, is_flak)
		for pu in player_units:
			if is_instance_valid(pu) and not pu.is_dead:
				damage_siege_engine_near(pu.global_position, maxf(pu.attack_range, 96.0), maxi(14, pu.attack_damage), vfx, pu.role == "ranged")

	if not ladders.is_empty() or not siege_towers.is_empty() or not battering_rams.is_empty() or not enemy_gliders.is_empty() or not ground_cannons.is_empty() or not player_gliders.is_empty() or not flare_blind_zones.is_empty() or bool(active_harpoon_pull.get("active", false)):
		queue_redraw()


func _draw() -> void:
	var font: Font = ThemeDB.fallback_font

	# Flare Blind glowing zones
	for fz in flare_blind_zones:
		var fp: Vector2 = to_local(fz["pos"] as Vector2)
		var r: float = float(fz["radius"]) * 0.45
		draw_circle(fp, r, Color("#5CCCE8", 0.14))
		draw_arc(fp, r, 0.0, TAU, 24, Color("#F4EFE6", 0.65), 2.0, true)

	# Enemy Titan Harpoon Pull crimson cables
	if bool(active_harpoon_pull.get("active", false)):
		var src: Vector2 = to_local(active_harpoon_pull.get("source_pos", Vector2.ZERO) as Vector2)
		var parent_node: Node = get_parent()
		if parent_node != null:
			var titan_node: Node = parent_node.get_node_or_null("TitanChassis")
			if titan_node is Node2D:
				var dst: Vector2 = to_local((titan_node as Node2D).global_position + Vector2(0.0, -34.0))
				draw_line(src, dst + Vector2(-18.0, 0.0), Color("#D64B3A", 0.92), 3.0, true)
				draw_line(src, dst + Vector2(18.0, 0.0), Color("#D64B3A", 0.92), 3.0, true)

	# Scaling Ladders on player hull
	var titan_ref: Node = get_parent().get_node_or_null("TitanChassis") if get_parent() != null else null
	if titan_ref is TitanChassis:
		var tc: TitanChassis = titan_ref as TitanChassis
		for ld in ladders:
			var top_w: Vector2 = tc.to_global(ld["local_offset"] as Vector2)
			var top_l: Vector2 = to_local(top_w)
			var bot_l: Vector2 = top_l + Vector2(0.0, 74.0)
			draw_line(top_l + Vector2(-8.0, 0.0), bot_l + Vector2(-8.0, 0.0), Color("#C88A6B"), 3.0, true)
			draw_line(top_l + Vector2(8.0, 0.0), bot_l + Vector2(8.0, 0.0), Color("#C88A6B"), 3.0, true)
			for r_i in range(5):
				var frac: float = float(r_i) / 4.0
				var ry: float = lerpf(top_l.y + 8.0, bot_l.y - 6.0, frac)
				draw_line(Vector2(top_l.x - 8.0, ry), Vector2(top_l.x + 8.0, ry), Color("#F4EFE6", 0.85), 2.0, true)
			var climb_t: float = clampf(float(ld["elapsed"]) / maxf(0.1, float(ld["climb_time"])), 0.0, 1.0)
			var climber_p: Vector2 = bot_l.lerp(top_l, climb_t)
			draw_circle(climber_p, 7.0, Color("#D64B3A"))
			draw_arc(climber_p, 7.5, 0.0, TAU, 10, Color("#F4EFE6"), 1.5, true)
			if font != null:
				draw_string(font, top_l + Vector2(-34.0, -10.0), "TAP CUT!", HORIZONTAL_ALIGNMENT_CENTER, 68.0, 10, Color("#F4EFE6"))

	# Rolling Siege Towers
	for st in siege_towers:
		var p: Vector2 = to_local(st["pos"] as Vector2)
		var fill: Color = Color("#F4EFE6") if float(st["flash"]) > 0.0 else Color("#3A2525")
		draw_rect(Rect2(p + Vector2(-24.0, -76.0), Vector2(48.0, 76.0)), fill)
		draw_rect(Rect2(p + Vector2(-24.0, -76.0), Vector2(48.0, 76.0)), Color("#C95A5A"), false, 2.0)
		draw_circle(p + Vector2(-16.0, 2.0), 8.0, Color("#141518"))
		draw_circle(p + Vector2(16.0, 2.0), 8.0, Color("#141518"))
		if bool(st["docked"]) and float(st["bridge_progress"]) > 0.05:
			var blen: float = 78.0 * float(st["bridge_progress"])
			draw_line(p + Vector2(0.0, -58.0), p + Vector2(-blen, -48.0), Color("#C88A6B"), 8.0, true)
		_draw_mini_hp(p + Vector2(0.0, -86.0), int(st["hp"]), int(st["max_hp"]), Color("#D64B3A"))

	# Battering Rams
	for br in battering_rams:
		var p: Vector2 = to_local(br["pos"] as Vector2)
		var fill: Color = Color("#F4EFE6") if float(br["flash"]) > 0.0 else Color("#2C2220")
		draw_rect(Rect2(p + Vector2(-28.0, -24.0), Vector2(56.0, 24.0)), fill)
		draw_rect(Rect2(p + Vector2(-28.0, -24.0), Vector2(56.0, 24.0)), Color("#E87A3E"), false, 2.0)
		draw_line(p + Vector2(-36.0, -12.0), p + Vector2(36.0, -12.0), Color("#C88A6B"), 6.0, true)
		_draw_mini_hp(p + Vector2(0.0, -34.0), int(br["hp"]), int(br["max_hp"]), Color("#E87A3E"))

	# Ground Cannon Crews
	for gc in ground_cannons:
		var p: Vector2 = to_local(gc["pos"] as Vector2)
		var fill: Color = Color("#F4EFE6") if float(gc["flash"]) > 0.0 else Color("#2B1F22")
		draw_circle(p + Vector2(0.0, -10.0), 14.0, fill)
		draw_arc(p + Vector2(0.0, -10.0), 14.0, 0.0, TAU, 14, Color("#E06844"), 2.0, true)
		draw_line(p + Vector2(0.0, -14.0), p + Vector2(-24.0, -22.0), Color("#C88A6B"), 5.0, true)
		_draw_mini_hp(p + Vector2(0.0, -32.0), int(gc["hp"]), int(gc["max_hp"]), Color("#E06844"))

	# Airborne Enemy Gliders
	for g in enemy_gliders:
		var p: Vector2 = to_local(g["pos"] as Vector2)
		var alt: float = float(g["altitude"])
		draw_circle(p, 11.0, Color("#0B0C0E", 0.35))
		var air: Vector2 = p + Vector2(0.0, -alt)
		var wing := PackedVector2Array([air + Vector2(0.0, -12.0), air + Vector2(26.0, 8.0), air + Vector2(0.0, 2.0), air + Vector2(-26.0, 8.0)])
		draw_colored_polygon(wing, Color("#F4EFE6") if float(g["flash"]) > 0.0 else Color("#C95A5A"))
		draw_polyline(PackedVector2Array([wing[0], wing[1], wing[2], wing[3], wing[0]]), Color("#F4EFE6"), 1.6, true)

	# Airborne Player Sky-Drifter Gliders
	for pg in player_gliders:
		var p: Vector2 = to_local(pg["pos"] as Vector2)
		var alt: float = float(pg["altitude"])
		draw_circle(p, 12.0, Color("#0B0C0E", 0.35))
		var air: Vector2 = p + Vector2(0.0, -alt)
		var wing := PackedVector2Array([air + Vector2(0.0, -14.0), air + Vector2(28.0, 9.0), air + Vector2(0.0, 2.0), air + Vector2(-28.0, 9.0)])
		draw_colored_polygon(wing, Color("#F4EFE6") if float(pg["flash"]) > 0.0 else Color("#5CCCE8"))
		draw_polyline(PackedVector2Array([wing[0], wing[1], wing[2], wing[3], wing[0]]), Color("#F4EFE6"), 1.8, true)


func _draw_mini_hp(pos: Vector2, hp: int, max_hp: int, col: Color) -> void:
	var frac: float = clampf(float(hp) / float(maxi(1, max_hp)), 0.0, 1.0)
	draw_rect(Rect2(pos + Vector2(-24.0, -4.0), Vector2(48.0, 6.0)), Color("#141518", 0.9))
	if frac > 0.0:
		draw_rect(Rect2(pos + Vector2(-23.0, -3.0), Vector2(46.0 * frac, 4.0)), col)
