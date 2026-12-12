class_name EnemyFortress
extends Node2D

signal fortress_destroyed(fortress: EnemyFortress)
signal tower_destroyed(fortress: EnemyFortress, tower_index: int)
signal siege_engine_launched(engine_type: String, origin_world: Vector2)

var fortress_id: String = "timber_keep"
var _siege_engine_timer: float = 9.0
var _siege_engine_cycle: int = 0
var display_name: String = "Timber Keep"
var subtitle: String = "Stone Gatehouse"
var sector_index: int = 0
var arch_style: String = "timber_palisade"
var tower_weapon: String = "archer_volley"
var gate_armor: float = 0.0

var max_keep_hp: int = 720
var current_keep_hp: int = 720
var is_destroyed: bool = false
var loot_claimed: bool = false

var tower_count: int = 2
var tower_max_hp: int = 180
var tower_range_px: float = 940.0
var tower_cooldown_sec: float = 3.6
var tower_damage: int = 20
var siege_range_px: float = 760.0
var sally_range_px: float = 980.0
var sally_count: int = 2
var sally_dispatched: bool = false
var tower_keep_mitigation: float = 0.25

var garrison_roster: Array[String] = ["vanguard", "rifleman", "vanguard"]
var reinforce_interval_sec: float = 11.5
var loot_cfg: Dictionary = {}

# Active siege ramp state
var siege_active: bool = false
var _ramp_progress: float = 0.0
var _ramp_start_world: Vector2 = Vector2.ZERO
var _titan_in_siege_range: bool = false
var _titan_in_artillery_range: bool = false

# Towers: [{ "offset": Vector2, "hp": int, "max_hp": int, "cooldown": float, "angle": float, "flash": float }]
var _towers: Array[Dictionary] = []
var _pending_mortars: Array[Dictionary] = []
var _pending_salvos: Array[Dictionary] = []
var _keep_hit_flash: float = 0.0
var _banner_phase: float = 0.0

# Visual colors (matte charcoal / warm ivory / muted rose-gold + stone & crimson)
var _wall_top: Color = Color("#333842")
var _wall_side: Color = Color("#232730")
var _courtyard_col: Color = Color("#1B1E24")
var _keep_roof: Color = Color("#3C282B")
var _banner_col: Color = Color("#C95A5A")
var _trim_col: Color = Color("#F4EFE6")
var _accent_col: Color = Color("#C88A6B")
var _siege_ring_col: Color = Color("#C88A6B")
var _artillery_ring_col: Color = Color("#C95A5A")
var _shell_col: Color = Color("#E06844")
var _ramp_deck_col: Color = Color("#2A2E37")

const TOWER_OFFSETS: Array[Vector2] = [
	Vector2(-156.0, -34.0),
	Vector2(156.0, -34.0),
	Vector2(-118.0, 54.0),
	Vector2(118.0, 54.0),
]


func setup(
	cfg: Dictionary,
	siege_cfg: Dictionary,
	hp_mult: float = 1.0,
	dmg_mult: float = 1.0
) -> void:
	fortress_id = str(cfg.get("id", fortress_id))
	display_name = str(cfg.get("name", display_name))
	subtitle = str(cfg.get("subtitle", subtitle))
	sector_index = int(cfg.get("sector_index", 0))
	arch_style = str(cfg.get("arch_style", "timber_palisade"))
	tower_weapon = str(cfg.get("tower_weapon", "archer_volley"))
	gate_armor = clampf(float(cfg.get("gate_armor", 0.0)), 0.0, 0.65)
	_pending_mortars.clear()
	_pending_salvos.clear()

	var pos_raw: Variant = cfg.get("position", [760.0, 210.0])
	if pos_raw is Array and (pos_raw as Array).size() >= 2:
		var arr: Array = pos_raw as Array
		position = Vector2(float(arr[0]), float(arr[1]))

	max_keep_hp = maxi(200, int(round(float(cfg.get("keep_hp", 720)) * maxf(0.5, hp_mult))))
	current_keep_hp = max_keep_hp
	is_destroyed = false
	loot_claimed = false

	tower_count = clampi(int(cfg.get("tower_count", 2)), 2, 4)
	tower_max_hp = maxi(80, int(round(float(cfg.get("tower_hp", 180)) * maxf(0.5, hp_mult))))
	tower_range_px = maxf(420.0, float(cfg.get("tower_range_px", 940.0)))
	tower_cooldown_sec = maxf(1.2, float(cfg.get("tower_cooldown_sec", 3.6)))
	tower_damage = maxi(6, int(round(float(cfg.get("tower_damage", 20)) * maxf(0.5, dmg_mult))))
	siege_range_px = maxf(420.0, float(cfg.get("siege_range_px", siege_cfg.get("siege_range_px", 760.0))))
	sally_range_px = maxf(siege_range_px + 80.0, float(cfg.get("sally_range_px", tower_range_px + 40.0)))
	sally_count = clampi(int(cfg.get("sally_count", 2)), 1, 5)
	sally_dispatched = false
	tower_keep_mitigation = clampf(float(siege_cfg.get("tower_standing_keep_mitigation", 0.25)), 0.0, 0.5)
	reinforce_interval_sec = maxf(4.0, float(cfg.get("reinforce_interval_sec", 11.0)))

	garrison_roster.clear()
	var ros_raw: Variant = cfg.get("garrison_roster", ["vanguard", "rifleman", "vanguard"])
	if ros_raw is Array:
		for item in ros_raw as Array:
			garrison_roster.append(str(item))
	if garrison_roster.is_empty():
		garrison_roster = ["vanguard", "rifleman"]

	var loot_raw: Variant = cfg.get("loot", {})
	loot_cfg = (loot_raw as Dictionary).duplicate(true) if loot_raw is Dictionary else {}

	var col_raw: Variant = cfg.get("colors", {})
	var cols: Dictionary = col_raw if col_raw is Dictionary else {}
	_wall_top = Color(str(cols.get("wall_top", "#333842")))
	_wall_side = Color(str(cols.get("wall_side", "#232730")))
	_courtyard_col = Color(str(cols.get("courtyard", "#1B1E24")))
	_keep_roof = Color(str(cols.get("keep_roof", "#3C282B")))
	_banner_col = Color(str(cols.get("banner", "#C95A5A")))
	_trim_col = Color(str(cols.get("trim", "#F4EFE6")))
	_accent_col = Color(str(cols.get("accent", "#C88A6B")))

	var scol_raw: Variant = siege_cfg.get("colors", {})
	var scols: Dictionary = scol_raw if scol_raw is Dictionary else {}
	_siege_ring_col = Color(str(scols.get("siege_ring", "#C88A6B")))
	_artillery_ring_col = Color(str(scols.get("artillery_ring", "#C95A5A")))
	_shell_col = Color(str(scols.get("shell_color", "#E06844")))
	_ramp_deck_col = Color(str(scols.get("ramp_deck", "#2A2E37")))

	_towers.clear()
	for i in range(tower_count):
		_towers.append({
			"offset": TOWER_OFFSETS[i],
			"hp": tower_max_hp,
			"max_hp": tower_max_hp,
			"cooldown": randf_range(0.8, tower_cooldown_sec),
			"angle": PI,
			"flash": 0.0,
		})

	siege_active = false
	_ramp_progress = 0.0
	queue_redraw()


func is_within_siege_range(world_pos: Vector2) -> bool:
	if is_destroyed:
		return false
	return global_position.distance_to(world_pos) <= siege_range_px


func is_within_sally_range(world_pos: Vector2) -> bool:
	if is_destroyed:
		return false
	return global_position.distance_to(world_pos) <= sally_range_px


func set_siege_active(active: bool, titan_edge_world: Vector2 = Vector2.ZERO) -> void:
	siege_active = active and not is_destroyed
	if siege_active:
		_ramp_start_world = titan_edge_world
	else:
		_ramp_progress = 0.0
	queue_redraw()


func update_siege_ramp_anchor(titan_edge_world: Vector2) -> void:
	_ramp_start_world = titan_edge_world


func get_gate_world_pos() -> Vector2:
	return to_global(Vector2(-18.0, 74.0))


func get_courtyard_entry_world() -> Vector2:
	return to_global(Vector2(0.0, 26.0))


func get_keep_world_pos() -> Vector2:
	return to_global(Vector2(0.0, -26.0))


func get_garrison_spawn_world(idx: int) -> Vector2:
	var spread: Array[Vector2] = [
		Vector2(-64.0, 14.0),
		Vector2(64.0, 14.0),
		Vector2(0.0, -4.0),
		Vector2(-48.0, 46.0),
		Vector2(48.0, 46.0),
	]
	return to_global(spread[idx % spread.size()])


func get_alive_tower_count() -> int:
	var alive: int = 0
	for t in _towers:
		if int(t["hp"]) > 0:
			alive += 1
	return alive


func find_live_tower_target(from_world: Vector2) -> Dictionary:
	if is_destroyed:
		return {}
	var best_idx: int = -1
	var best_d2: float = INF
	var best_pos: Vector2 = Vector2.ZERO
	for i in range(_towers.size()):
		var t: Dictionary = _towers[i]
		if int(t["hp"]) <= 0:
			continue
		var w_pos: Vector2 = to_global((t["offset"] as Vector2) + Vector2(0.0, -42.0))
		var d2: float = from_world.distance_squared_to(w_pos)
		if d2 < best_d2:
			best_d2 = d2
			best_idx = i
			best_pos = w_pos
	if best_idx < 0:
		return {}
	return { "index": best_idx, "world_pos": best_pos }


func damage_tower(tower_idx: int, amount: int, vfx_layer: CombatVfxLayer = null) -> bool:
	if is_destroyed or tower_idx < 0 or tower_idx >= _towers.size() or amount <= 0:
		return false
	var t: Dictionary = _towers[tower_idx]
	if int(t["hp"]) <= 0:
		return false
	var new_hp: int = maxi(0, int(t["hp"]) - amount)
	t["hp"] = new_hp
	t["flash"] = 0.16
	var w_pos: Vector2 = to_global((t["offset"] as Vector2) + Vector2(0.0, -42.0))
	if vfx_layer != null:
		vfx_layer.spawn_damage_tick(w_pos, amount, _accent_col, new_hp == 0)
	queue_redraw()
	if new_hp <= 0:
		AudioManager.play_sfx("breacher_blast")
		tower_destroyed.emit(self, tower_idx)
		return true
	return false


func take_keep_damage(amount: int, vfx_layer: CombatVfxLayer = null) -> void:
	if is_destroyed or amount <= 0:
		return
	var mitigated: float = float(amount) * (1.0 - gate_armor)
	if get_alive_tower_count() > 0:
		mitigated *= (1.0 - tower_keep_mitigation)
	var final_dmg: int = maxi(1, int(round(mitigated)))
	current_keep_hp = maxi(0, current_keep_hp - final_dmg)
	_keep_hit_flash = 0.16
	if vfx_layer != null:
		vfx_layer.spawn_damage_tick(get_keep_world_pos() + Vector2(0.0, -34.0), final_dmg, _accent_col, final_dmg >= 30)
	AudioManager.play_sfx("furnace_pulse")
	queue_redraw()

	if current_keep_hp <= 0:
		is_destroyed = true
		siege_active = false
		_ramp_progress = 0.0
		_pending_mortars.clear()
		_pending_salvos.clear()
		for t in _towers:
			t["hp"] = 0
		if vfx_layer != null and is_instance_valid(vfx_layer):
			if vfx_layer.has_method("spawn_explosion"):
				vfx_layer.spawn_explosion(get_keep_world_pos(), 1.65)
			if vfx_layer.has_method("spawn_persistent_fire"):
				vfx_layer.spawn_persistent_fire(get_keep_world_pos(), 8.0, 1.35)
		AudioManager.play_sfx("explosion_heavy", 1.15)
		queue_redraw()
		fortress_destroyed.emit(self)


func tick_fortress(
	delta: float,
	player_titan: TitanChassis,
	vfx_layer: CombatVfxLayer,
	repair_sec: float = 12.0
) -> Dictionary:
	var result: Dictionary = {
		"fired": false,
		"disabled_building": null,
	}
	var needs_redraw: bool = false
	_banner_phase = fmod(_banner_phase + delta * 3.4, TAU)

	if _keep_hit_flash > 0.0:
		_keep_hit_flash = maxf(0.0, _keep_hit_flash - delta)
		needs_redraw = true

	if siege_active and _ramp_progress < 1.0:
		_ramp_progress = minf(1.0, _ramp_progress + delta * 2.2)
		needs_redraw = true
	elif not siege_active and _ramp_progress > 0.0:
		_ramp_progress = 0.0
		needs_redraw = true

	if is_destroyed or player_titan == null or not is_instance_valid(player_titan):
		_titan_in_siege_range = false
		_titan_in_artillery_range = false
		_pending_mortars.clear()
		_pending_salvos.clear()
		if needs_redraw:
			queue_redraw()
		return result

	# Resolve pending Obsidian Bastion telegraphed mortar strikes
	var remaining_mortars: Array[Dictionary] = []
	for m in _pending_mortars:
		var t_left: float = float(m["timer"]) - delta
		if t_left <= 0.0:
			var imp_pos: Vector2 = m["impact"] as Vector2
			var src_pos: Vector2 = m["source"] as Vector2
			var m_dmg: int = int(m["damage"])
			if vfx_layer != null:
				vfx_layer.spawn_artillery_shell(src_pos, imp_pos, _shell_col, 195.0)
			# Check if Titan is still within splash radius of the telegraphed ground impact
			if player_titan.global_position.distance_to(imp_pos) <= 270.0:
				var target_sp: DeckBuilding = player_titan.find_active_sponson_target(imp_pos)
				if target_sp != null and target_sp.global_position.distance_to(imp_pos) <= 180.0:
					if target_sp.take_building_damage(m_dmg, vfx_layer, repair_sec):
						result["disabled_building"] = target_sp
				else:
					var f_dmg: int = maxi(10, int(round(float(m_dmg) * 0.78)))
					player_titan.take_furnace_damage(f_dmg)
					if vfx_layer != null:
						vfx_layer.spawn_damage_tick(imp_pos, f_dmg, _shell_col, true)
			AudioManager.play_sfx("breacher_blast")
			result["fired"] = true
		else:
			m["timer"] = t_left
			remaining_mortars.append(m)
	_pending_mortars = remaining_mortars

	# Resolve staggered Iron Citadel triple-barrel siege cannon salvos
	var remaining_salvos: Array[Dictionary] = []
	for sv in _pending_salvos:
		var s_left: float = float(sv["timer"]) - delta
		if s_left <= 0.0:
			var sv_src: Vector2 = sv["source"] as Vector2
			var sv_dmg: int = int(sv["damage"])
			_apply_direct_tower_hit(sv_src, sv_dmg, player_titan, vfx_layer, repair_sec, result, true)
		else:
			sv["timer"] = s_left
			remaining_salvos.append(sv)
	_pending_salvos = remaining_salvos

	var titan_pos: Vector2 = player_titan.global_position
	var dist_to_titan: float = global_position.distance_to(titan_pos)
	var in_siege: bool = dist_to_titan <= siege_range_px
	var in_artillery: bool = dist_to_titan <= tower_range_px
	if in_siege != _titan_in_siege_range or in_artillery != _titan_in_artillery_range:
		_titan_in_siege_range = in_siege
		_titan_in_artillery_range = in_artillery
		needs_redraw = true

	# Always subtly animate banners & rings when player is nearby
	if dist_to_titan <= tower_range_px + 320.0:
		needs_redraw = true

	# Section 6.7: Reactive Castles & Cities dispatch their own ladders, siege towers, battering rams & ground cannons!
	if dist_to_titan <= 1380.0:
		_siege_engine_timer -= delta
		if _siege_engine_timer <= 0.0:
			_siege_engine_timer = 13.5 if sector_index == 0 else (11.5 if sector_index == 1 else 9.5)
			var cycle_pool: Array[String] = ["ladder", "battering_ram", "siege_tower", "ground_cannon"]
			var eng_type: String = cycle_pool[_siege_engine_cycle % cycle_pool.size()]
			_siege_engine_cycle += 1
			siege_engine_launched.emit(eng_type, get_gate_world_pos() + Vector2(-42.0, 32.0))

	# Tick each defensive tower according to the fortress's architectural weapon system
	for t in _towers:
		if float(t["flash"]) > 0.0:
			t["flash"] = maxf(0.0, float(t["flash"]) - delta)
			needs_redraw = true
		if int(t["hp"]) <= 0:
			continue

		var tower_world: Vector2 = to_global((t["offset"] as Vector2) + Vector2(0.0, -44.0))
		if in_artillery:
			var aim_dir: Vector2 = titan_pos - tower_world
			t["angle"] = lerp_angle(float(t["angle"]), aim_dir.angle(), clampf(delta * 5.0, 0.0, 1.0))

		var cd: float = float(t["cooldown"]) - delta
		if cd <= 0.0 and in_artillery:
			t["cooldown"] = tower_cooldown_sec * randf_range(0.9, 1.12)
			t["flash"] = 0.2
			result["fired"] = true

			if tower_weapon == "archer_volley":
				# Timber Keep: rapid-fire twin arrow volleys
				_apply_direct_tower_hit(tower_world, tower_damage, player_titan, vfx_layer, repair_sec, result, false)
				if vfx_layer != null:
					var arrow_end: Vector2 = player_titan.get_furnace_world_pos() + Vector2(randf_range(-42.0, 42.0), randf_range(-20.0, 20.0))
					vfx_layer.spawn_tracer(tower_world + Vector2(0.0, -4.0), arrow_end, _trim_col)
			elif tower_weapon == "telegraphed_mortar":
				# Obsidian Bastion: arcing volcanic mortar with 1.1s telegraphed ground impact ring
				var impact_target: Vector2 = player_titan.global_position + Vector2(randf_range(-95.0, 95.0), randf_range(-48.0, 48.0))
				if vfx_layer != null:
					vfx_layer.spawn_mortar_telegraph(impact_target, 62.0, 1.1)
				_pending_mortars.append({
					"source": tower_world,
					"impact": impact_target,
					"timer": 1.1,
					"damage": tower_damage,
				})
				AudioManager.play_sfx("harpoon_launch")
			elif tower_weapon == "triple_siege_cannon":
				# Iron Citadel: heavy triple-barrel staggered 3-round siege salvo
				_apply_direct_tower_hit(tower_world, tower_damage, player_titan, vfx_layer, repair_sec, result, true)
				_pending_salvos.append({ "source": tower_world, "timer": 0.22, "damage": tower_damage })
				_pending_salvos.append({ "source": tower_world, "timer": 0.44, "damage": tower_damage })
			else:
				_apply_direct_tower_hit(tower_world, tower_damage, player_titan, vfx_layer, repair_sec, result, true)

			needs_redraw = true
		else:
			t["cooldown"] = maxf(0.0, cd)

	if needs_redraw:
		queue_redraw()
	return result


func _apply_direct_tower_hit(
	tower_world: Vector2,
	dmg: int,
	player_titan: TitanChassis,
	vfx_layer: CombatVfxLayer,
	repair_sec: float,
	result: Dictionary,
	is_shell: bool
) -> void:
	if player_titan == null or not is_instance_valid(player_titan):
		return
	var target_sponson: DeckBuilding = player_titan.find_active_sponson_target(tower_world)
	var impact_world: Vector2 = player_titan.get_furnace_world_pos() + Vector2(randf_range(-55.0, 55.0), randf_range(-28.0, 28.0))
	if target_sponson != null and is_instance_valid(target_sponson) and randf() < 0.62:
		impact_world = target_sponson.global_position + Vector2(0.0, -24.0)
		if target_sponson.take_building_damage(dmg, vfx_layer, repair_sec):
			result["disabled_building"] = target_sponson
	else:
		var f_dmg: int = maxi(6, int(round(float(dmg) * 0.72)))
		player_titan.take_furnace_damage(f_dmg)
		if vfx_layer != null and is_instance_valid(vfx_layer):
			vfx_layer.spawn_damage_tick(impact_world, f_dmg, _shell_col if is_shell else _trim_col, is_shell)

	if vfx_layer != null and is_instance_valid(vfx_layer):
		if is_shell:
			if vfx_layer.has_method("spawn_muzzle_flash"):
				vfx_layer.spawn_muzzle_flash(tower_world, (impact_world - tower_world).angle(), 0.95)
			vfx_layer.spawn_artillery_shell(tower_world, impact_world, _shell_col, 130.0)
		else:
			vfx_layer.spawn_tracer(tower_world, impact_world, _accent_col)
	AudioManager.play_sfx("cannon_fire" if is_shell else "rifle_shot")


func serialize_state() -> Dictionary:
	var t_hps: Array = []
	for t in _towers:
		t_hps.append(int(t["hp"]))
	return {
		"fortress_id": fortress_id,
		"is_destroyed": is_destroyed,
		"loot_claimed": loot_claimed,
		"current_keep_hp": current_keep_hp,
		"max_keep_hp": max_keep_hp,
		"tower_hps": t_hps,
		"siege_active": siege_active,
		"sally_dispatched": sally_dispatched,
	}


func restore_state(data: Dictionary) -> void:
	if data.is_empty():
		return
	is_destroyed = bool(data.get("is_destroyed", is_destroyed))
	loot_claimed = bool(data.get("loot_claimed", loot_claimed))
	sally_dispatched = bool(data.get("sally_dispatched", false)) and not is_destroyed
	max_keep_hp = maxi(100, int(data.get("max_keep_hp", max_keep_hp)))
	current_keep_hp = clampi(int(data.get("current_keep_hp", current_keep_hp)), 0, max_keep_hp)
	if is_destroyed:
		current_keep_hp = 0
	var t_raw: Variant = data.get("tower_hps", [])
	if t_raw is Array:
		var arr: Array = t_raw as Array
		for i in range(mini(arr.size(), _towers.size())):
			_towers[i]["hp"] = 0 if is_destroyed else clampi(int(arr[i]), 0, int(_towers[i]["max_hp"]))
	siege_active = bool(data.get("siege_active", false)) and not is_destroyed
	_ramp_progress = 1.0 if siege_active else 0.0
	_pending_mortars.clear()
	_pending_salvos.clear()
	queue_redraw()


func _draw() -> void:
	var pulse: float = 0.65 + 0.35 * sin(_banner_phase)

	# 1. Artillery & Siege interaction rings on the terrain
	if not is_destroyed:
		if _titan_in_artillery_range:
			draw_arc(Vector2.ZERO, tower_range_px, 0.0, TAU, 64, Color(_artillery_ring_col, 0.16 * pulse), 2.0, true)
		var ring_alpha: float = (0.55 if _titan_in_siege_range else 0.22) * pulse
		draw_arc(Vector2.ZERO, siege_range_px, 0.0, TAU, 56, Color(_siege_ring_col, ring_alpha), 2.4 if _titan_in_siege_range else 1.5, true)

	# 2. Ground shadow beneath perimeter walls
	var shadow := PackedVector2Array([
		Vector2(-190.0, 8.0),
		Vector2(0.0, -96.0),
		Vector2(190.0, 8.0),
		Vector2(0.0, 112.0),
	])
	draw_colored_polygon(shadow, Color(0.04, 0.04, 0.05, 0.56))

	# 3. Architectural curtain walls (Timber Palisade vs Volcanic Obsidian vs Riveted Iron Citadel)
	var outer := PackedVector2Array([
		Vector2(-176.0, 0.0),
		Vector2(0.0, -88.0),
		Vector2(176.0, 0.0),
		Vector2(0.0, 88.0),
	])
	var wall_drop: float = 16.0 if is_destroyed else (28.0 if arch_style == "timber_palisade" else (38.0 if arch_style == "obsidian_volcanic" else 42.0))
	var left_wall := PackedVector2Array([
		outer[0],
		outer[3],
		outer[3] + Vector2(0.0, wall_drop),
		outer[0] + Vector2(0.0, wall_drop),
	])
	var right_wall := PackedVector2Array([
		outer[3],
		outer[2],
		outer[2] + Vector2(0.0, wall_drop),
		outer[3] + Vector2(0.0, wall_drop),
	])
	draw_colored_polygon(left_wall, _wall_side.darkened(0.25 if is_destroyed else 0.0))
	draw_colored_polygon(right_wall, _wall_side.darkened(0.38 if is_destroyed else 0.16))
	draw_colored_polygon(outer, _wall_top.darkened(0.35 if is_destroyed else 0.0))

	# Inner sunken courtyard
	var inner := PackedVector2Array([
		Vector2(-128.0, 0.0),
		Vector2(0.0, -64.0),
		Vector2(128.0, 0.0),
		Vector2(0.0, 64.0),
	])
	draw_colored_polygon(inner, _courtyard_col)
	draw_polyline(PackedVector2Array([outer[0], outer[1], outer[2], outer[3], outer[0]]), Color(_trim_col, 0.45 if is_destroyed else 0.85), 2.2, true)
	draw_polyline(PackedVector2Array([inner[0], inner[1], inner[2], inner[3], inner[0]]), Color(_accent_col, 0.3 if is_destroyed else 0.65), 1.5, true)

	# Distinct architectural perimeter detailing
	if not is_destroyed:
		if arch_style == "timber_palisade":
			# Pointed wooden palisade stakes ringing the outer perimeter
			for edge_pair in [[outer[0], outer[3]], [outer[3], outer[2]], [outer[0], outer[1]], [outer[1], outer[2]]]:
				var a: Vector2 = edge_pair[0]
				var b: Vector2 = edge_pair[1]
				for k in range(1, 9):
					var p: Vector2 = a.lerp(b, float(k) / 9.0)
					draw_line(p, p + Vector2(0.0, -14.0), _wall_top.lightened(0.18), 4.0)
					draw_circle(p + Vector2(0.0, -15.0), 2.2, _accent_col)
		elif arch_style == "obsidian_volcanic":
			# Glowing volcanic magma cracks & jagged obsidian teeth along the curtain walls
			for k in range(1, 6):
				var pl: Vector2 = outer[0].lerp(outer[3], float(k) / 6.0)
				var pr: Vector2 = outer[3].lerp(outer[2], float(k) / 6.0)
				draw_line(pl + Vector2(0.0, 5.0), pl + Vector2(5.0, wall_drop - 6.0), Color("#E05A3F", 0.55 * pulse), 2.0)
				draw_line(pr + Vector2(0.0, 5.0), pr + Vector2(-5.0, wall_drop - 6.0), Color("#E05A3F", 0.5 * pulse), 2.0)
				# Jagged volcanic wall spikes
				var spike := PackedVector2Array([pl + Vector2(-6.0, 0.0), pl + Vector2(0.0, -13.0), pl + Vector2(6.0, 0.0)])
				draw_colored_polygon(spike, _wall_top.lightened(0.1))
		elif arch_style == "iron_citadel":
			# Riveted steel armor plates & crimson warning stripes along outer bastions
			for k in range(1, 7):
				var pl: Vector2 = outer[0].lerp(outer[3], float(k) / 7.0)
				var pr: Vector2 = outer[3].lerp(outer[2], float(k) / 7.0)
				draw_line(pl, pl + Vector2(0.0, wall_drop), Color("#111318", 0.8), 1.8)
				draw_line(pr, pr + Vector2(0.0, wall_drop), Color("#111318", 0.8), 1.8)
				draw_circle(pl + Vector2(5.0, 10.0), 1.8, _trim_col)
				draw_circle(pr + Vector2(-5.0, 10.0), 1.8, _trim_col)

	# 4. Fortified Castle Gate (south-west face) tailored per architecture
	var gate_center := Vector2(-18.0, 74.0)
	draw_rect(Rect2(gate_center + Vector2(-24.0, -18.0), Vector2(48.0, 28.0)), Color("#141518"))
	if not is_destroyed:
		if arch_style == "timber_palisade":
			# Timber log gatehouse with cross-beams
			draw_rect(Rect2(gate_center + Vector2(-22.0, -16.0), Vector2(44.0, 24.0)), Color("#3B2B1E"))
			draw_line(gate_center + Vector2(-22.0, -16.0), gate_center + Vector2(22.0, 8.0), _accent_col, 2.2)
			draw_line(gate_center + Vector2(22.0, -16.0), gate_center + Vector2(-22.0, 8.0), _accent_col, 2.2)
		elif arch_style == "obsidian_volcanic":
			# Thick basalt armored blast gate with glowing rune seam
			draw_rect(Rect2(gate_center + Vector2(-24.0, -18.0), Vector2(48.0, 28.0)), Color("#1C161B"))
			draw_line(gate_center + Vector2(0.0, -16.0), gate_center + Vector2(0.0, 8.0), Color("#E05A3F", 0.85 * pulse), 2.8)
			draw_rect(Rect2(gate_center + Vector2(-24.0, -18.0), Vector2(48.0, 28.0)), _accent_col, false, 2.0)
		else:
			# Reinforced Iron Citadel portcullis grid
			for gx in [-16.0, -8.0, 0.0, 8.0, 16.0]:
				draw_line(gate_center + Vector2(gx, -17.0), gate_center + Vector2(gx, 9.0), _trim_col, 2.2)
			for gy in [-10.0, -2.0, 5.0]:
				draw_line(gate_center + Vector2(-22.0, gy), gate_center + Vector2(22.0, gy), _accent_col, 1.8)
		draw_rect(Rect2(gate_center + Vector2(-26.0, -21.0), Vector2(52.0, 32.0)), _trim_col, false, 1.8)
	else:
		draw_line(gate_center + Vector2(-22.0, -4.0), gate_center + Vector2(20.0, 6.0), Color(_accent_col, 0.5), 2.0)

	# 5. Central Fortified Keep / Citadel Spire
	var keep_h: float = 24.0 if is_destroyed else (68.0 if arch_style == "timber_palisade" else (82.0 if arch_style == "obsidian_volcanic" else 94.0))
	var keep_base := PackedVector2Array([
		Vector2(-58.0, -12.0),
		Vector2(0.0, -42.0),
		Vector2(58.0, -12.0),
		Vector2(0.0, 18.0),
	])
	var keep_top := PackedVector2Array([
		keep_base[0] + Vector2(0.0, -keep_h),
		keep_base[1] + Vector2(0.0, -keep_h),
		keep_base[2] + Vector2(0.0, -keep_h),
		keep_base[3] + Vector2(0.0, -keep_h),
	])
	var k_roof: Color = _trim_col if _keep_hit_flash > 0.0 else (_keep_roof.darkened(0.45) if is_destroyed else _keep_roof)
	draw_colored_polygon(PackedVector2Array([keep_top[0], keep_top[3], keep_base[3], keep_base[0]]), _wall_side.darkened(0.08))
	draw_colored_polygon(PackedVector2Array([keep_top[3], keep_top[2], keep_base[2], keep_base[3]]), _wall_side.darkened(0.24))
	draw_colored_polygon(keep_top, k_roof)
	draw_polyline(PackedVector2Array([keep_top[0], keep_top[1], keep_top[2], keep_top[3], keep_top[0]]), Color(_accent_col if not is_destroyed else _trim_col, 0.85), 2.0, true)

	var castle_sid: String = "enemy_castle_tier1" if arch_style == "timber_palisade" else ("enemy_castle_tier2" if arch_style == "obsidian_volcanic" else "enemy_castle_tier3")
	if is_destroyed:
		SpriteAtlasHelper.draw_sprite(self, "vfx_scorch_mark", Vector2(0.0, -12.0), 1.35, Color(1.0, 1.0, 1.0, 0.78))
		SpriteAtlasHelper.draw_sprite(self, "smoke_plume", Vector2(0.0, -48.0), 1.15, Color(1.0, 1.0, 1.0, 0.82))
	else:
		var k_tint: Color = Color("#FFE6CC") if _keep_hit_flash > 0.0 else Color.WHITE
		SpriteAtlasHelper.draw_sprite(self, castle_sid, Vector2(0.0, -32.0), 1.12, k_tint)
		if current_keep_hp < int(float(max_keep_hp) * 0.6):
			SpriteAtlasHelper.draw_sprite(self, "vfx_fire_persistent", Vector2(-18.0, -42.0), 0.78, Color(1.0, 1.0, 1.0, 0.85))
			SpriteAtlasHelper.draw_sprite(self, "smoke_plume", Vector2(18.0, -64.0), 0.82, Color(1.0, 1.0, 1.0, 0.72))

	# Keep crown architectural accent
	if not is_destroyed:
		if arch_style == "timber_palisade":
			# Pitched timber gable ridge
			draw_line(keep_top[0], keep_top[2], _accent_col, 2.5)
		elif arch_style == "obsidian_volcanic":
			# Glowing volcanic furnace core eye on keep top
			draw_circle(Vector2(0.0, -12.0 - keep_h), 12.0, Color("#E05A3F", 0.72 * pulse))
			draw_circle(Vector2(0.0, -12.0 - keep_h), 6.0, Color("#F4EFE6", 0.9))
		elif arch_style == "iron_citadel":
			# Iron Citadel armored smokestacks & crown rim
			draw_rect(Rect2(-32.0, -keep_h - 32.0, 12.0, 26.0), _wall_top.lightened(0.1))
			draw_rect(Rect2(20.0, -keep_h - 32.0, 12.0, 26.0), _wall_top.lightened(0.1))
			draw_rect(Rect2(-32.0, -keep_h - 32.0, 12.0, 26.0), _trim_col, false, 1.3)
			draw_rect(Rect2(20.0, -keep_h - 32.0, 12.0, 26.0), _trim_col, false, 1.3)

	# War Banner flying atop the Keep when active
	if not is_destroyed:
		var pole_base: Vector2 = Vector2(0.0, -12.0 - keep_h)
		var pole_top: Vector2 = pole_base + Vector2(0.0, -42.0)
		var wave: float = sin(_banner_phase * 1.4) * 5.0
		draw_line(pole_base, pole_top, _trim_col, 2.2)
		var flag := PackedVector2Array([
			pole_top,
			pole_top + Vector2(30.0, 5.0 + wave),
			pole_top + Vector2(22.0, 15.0 + wave * 0.6),
			pole_top + Vector2(0.0, 19.0),
		])
		draw_colored_polygon(flag, _banner_col)
		draw_polyline(PackedVector2Array([flag[0], flag[1], flag[2], flag[3]]), _trim_col, 1.2, true)

	# 6. Defensive Corner Towers tailored per architectural weapon
	for t in _towers:
		var off: Vector2 = t["offset"] as Vector2
		var t_hp: int = int(t["hp"])
		var t_max: int = maxi(1, int(t["max_hp"]))
		var alive: bool = t_hp > 0 and not is_destroyed
		var th: float = (42.0 if arch_style == "timber_palisade" else (50.0 if arch_style == "obsidian_volcanic" else 52.0)) if alive else 14.0
		var body_col: Color = _trim_col if float(t["flash"]) > 0.0 else (_wall_top if alive else _wall_side.darkened(0.45))

		var tw_drawn: bool = false
		if alive:
			tw_drawn = SpriteAtlasHelper.draw_sprite(self, "structure_guard_tower", off + Vector2(0.0, -12.0), 0.72, Color("#FFE6CC") if float(t["flash"]) > 0.0 else Color.WHITE)
		if not tw_drawn:
			draw_rect(Rect2(off + Vector2(-18.0, -th), Vector2(36.0, th + 8.0)), body_col)
			draw_rect(Rect2(off + Vector2(-18.0, -th), Vector2(36.0, th + 8.0)), Color(_trim_col, 0.85 if alive else 0.3), false, 1.6)
		if alive:
			var muzzle_origin: Vector2 = off + Vector2(0.0, -th - 4.0)
			var ang: float = float(t["angle"])
			var fwd := Vector2(cos(ang), sin(ang))
			var perp := Vector2(-fwd.y, fwd.x)

			if arch_style == "timber_palisade":
				var roof := PackedVector2Array([
					off + Vector2(-22.0, -th),
					off + Vector2(0.0, -th - 18.0),
					off + Vector2(22.0, -th),
				])
				draw_colored_polygon(roof, _keep_roof)
				draw_polyline(PackedVector2Array([roof[0], roof[1], roof[2], roof[0]]), _accent_col, 1.5, true)
				draw_line(muzzle_origin, muzzle_origin + fwd * 18.0, _trim_col, 2.2, true)
			elif arch_style == "obsidian_volcanic":
				draw_circle(off + Vector2(0.0, -th), 16.0, _wall_side)
				draw_arc(off + Vector2(0.0, -th), 16.0, 0.0, TAU, 16, _accent_col, 1.8, true)
				var mortar_tip: Vector2 = muzzle_origin + Vector2(fwd.x * 14.0, -14.0)
				draw_line(muzzle_origin, mortar_tip, Color("#141518"), 10.0, true)
				draw_line(muzzle_origin, mortar_tip, _banner_col, 4.0, true)
			else:
				for cx in [-16.0, -4.0, 8.0]:
					draw_rect(Rect2(off + Vector2(cx, -th - 7.0), Vector2(8.0, 7.0)), _accent_col)
				for b_off in [-4.5, 0.0, 4.5]:
					var b_start: Vector2 = muzzle_origin + perp * b_off
					var b_end: Vector2 = b_start + fwd * 25.0
					draw_line(b_start, b_end, Color("#141518"), 4.2, true)
					draw_line(b_start, b_end, _trim_col, 1.8, true)

			if float(t["flash"]) > 0.0:
				draw_circle(muzzle_origin + fwd * 22.0, 9.0, _shell_col)
			if t_hp < t_max:
				var tb := Rect2(off + Vector2(-20.0, -th - 24.0), Vector2(40.0, 5.0))
				draw_rect(tb, Color("#141518", 0.92))
				draw_rect(Rect2(tb.position + Vector2(1.0, 1.0), Vector2((tb.size.x - 2.0) * (float(t_hp) / float(t_max)), 3.0)), _banner_col)

	# 7. Deployed Heavy Siege Ramp connecting Titan edge to Castle Gate
	if siege_active and _ramp_progress > 0.02:
		var start_local: Vector2 = to_local(_ramp_start_world)
		var end_local: Vector2 = gate_center
		var tip_local: Vector2 = start_local.lerp(end_local, _ramp_progress)
		var ramp_vec: Vector2 = tip_local - start_local
		var ramp_len: float = ramp_vec.length()
		if ramp_len > 6.0:
			var r_dir: Vector2 = ramp_vec / ramp_len
			var perp: Vector2 = Vector2(-r_dir.y, r_dir.x) * 24.0
			var plank_tex: Texture2D = SpriteAtlasHelper.get_sprite_texture("bridge_iron_plank")
			if plank_tex != null:
				draw_set_transform(start_local, r_dir.angle(), Vector2.ONE)
				draw_texture_rect(plank_tex, Rect2(0.0, -24.0, ramp_len, 48.0), true)
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			else:
				var deck_poly := PackedVector2Array([
					start_local + perp,
					tip_local + perp,
					tip_local - perp,
					start_local - perp,
				])
				draw_colored_polygon(deck_poly, _ramp_deck_col)
				for step in range(1, 7):
					var frac: float = float(step) / 7.0
					var c: Vector2 = start_local.lerp(tip_local, frac)
					draw_line(c + perp * 0.85, c - perp * 0.85, Color(_trim_col, 0.35), 1.8)
			draw_line(start_local + perp, tip_local + perp, _accent_col, 3.2, true)
			draw_line(start_local - perp, tip_local - perp, _accent_col, 3.2, true)

	# 8. Overhead Castle Nameplate & Keep HP Bar
	var font: Font = ThemeDB.fallback_font
	var label_y: float = -keep_h - 66.0
	var title_txt: String = ("%s — CONQUERED" % display_name.to_upper()) if is_destroyed else display_name.to_upper()
	var title_col: Color = Color(_accent_col, 0.85) if is_destroyed else _trim_col
	if font != null:
		draw_string(font, Vector2(-115.0, label_y), title_txt, HORIZONTAL_ALIGNMENT_CENTER, 230.0, 15, title_col)

	if not is_destroyed:
		var bar_rect := Rect2(Vector2(-74.0, label_y + 8.0), Vector2(148.0, 10.0))
		draw_rect(bar_rect, Color("#141518", 0.94))
		var hp_ratio: float = clampf(float(current_keep_hp) / float(maxi(1, max_keep_hp)), 0.0, 1.0)
		draw_rect(Rect2(bar_rect.position + Vector2(1.5, 1.5), Vector2((bar_rect.size.x - 3.0) * hp_ratio, 7.0)), _banner_col)
		draw_rect(bar_rect, _accent_col, false, 1.3)
		var armor_tag: String = ("  |  Armor %d%%" % int(round(gate_armor * 100.0))) if gate_armor > 0.01 else ""
		var sub_txt: String = "Keep %d/%d  |  Towers %d/%d%s" % [current_keep_hp, max_keep_hp, get_alive_tower_count(), _towers.size(), armor_tag]
		if font != null:
			draw_string(font, Vector2(-145.0, label_y + 32.0), sub_txt, HORIZONTAL_ALIGNMENT_CENTER, 290.0, 12, Color(_trim_col, 0.86))

