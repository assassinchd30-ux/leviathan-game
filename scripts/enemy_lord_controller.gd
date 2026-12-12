class_name EnemyLordController
extends Node2D

signal wave_ready(lord: EnemyLordController, wave_units: Array[String], rally_world: Vector2)
signal structure_built(lord: EnemyLordController, structure_name: String)
signal enemy_worker_killed(worker_world_pos: Vector2)

const LORDS_CONFIG_PATH: String = "res://data/enemy_lords.json"
const STRUCTURES_CONFIG_PATH: String = "res://data/structures.json"

var lord_id: String = "warden_thorn"
var lord_name: String = "Warden Thorn"
var faction_id: String = "timber_wardens"
var home_world_pos: Vector2 = Vector2(760.0, 210.0)
var is_defeated: bool = false

# Real Stronghold-style stockpile gathered by roaming EnemyWorkers
var stockpile: Dictionary = {
	"wood": 40.0,
	"stone": 25.0,
	"iron": 15.0,
	"coal": 50.0,
	"food": 40.0,
}
var gather_mult: float = 1.0
var attack_army_threshold: int = 6
var aggression: float = 0.55
var target_worker_count: int = 4
var build_order: Array[String] = ["barracks", "forge", "watchtower", "siege_yard"]
var army_mix: Array[String] = ["vanguard", "rifleman", "breacher", "vanguard"]

# Built lord camp structures around the keep/camp (destructible by player raids!)
# [{ "id": String, "offset": Vector2, "hp": int, "max_hp": int, "destroyed": bool }]
var camp_structures: Array[Dictionary] = []
var trained_army_queue: Array[String] = []
var workers: Array[EnemyWorker] = []

var _worker_hp: int = 65
var _worker_gather_sec: float = 3.2
var _train_timer: float = 4.0
var _worker_respawn_timer: float = 14.0
var _wave_cooldown: float = 0.0
var _lords_cfg: Dictionary = {}

const CAMP_OFFSETS: Array[Vector2] = [
	Vector2(-235.0, -70.0),
	Vector2(-245.0, 58.0),
	Vector2(230.0, -68.0),
	Vector2(235.0, 62.0),
]


func setup_for_sector(sector_index: int, fortress_world_pos: Vector2, worker_parent: Node2D, diff_mult: float = 1.0) -> void:
	_clear_workers()
	camp_structures.clear()
	trained_army_queue.clear()
	is_defeated = false
	home_world_pos = fortress_world_pos
	global_position = fortress_world_pos

	_lords_cfg = _read_json_dict(LORDS_CONFIG_PATH)
	var struct_cfg: Dictionary = _read_json_dict(STRUCTURES_CONFIG_PATH)
	var wc_raw: Variant = struct_cfg.get("worker_combat", {})
	var wc: Dictionary = wc_raw if wc_raw is Dictionary else {}
	_worker_hp = maxi(30, int(wc.get("enemy_worker_hp", 65)))
	_worker_gather_sec = maxf(1.4, float(wc.get("enemy_worker_gather_trip_sec", 3.2)))

	var def_raw: Variant = _lords_cfg.get("default_economy", {})
	var def_econ: Dictionary = def_raw if def_raw is Dictionary else {}
	var start_raw: Variant = def_econ.get("starting_stockpile", {})
	if start_raw is Dictionary:
		for k in (start_raw as Dictionary).keys():
			stockpile[str(k)] = float((start_raw as Dictionary)[k])
	target_worker_count = clampi(int(def_econ.get("worker_count", 4)), 2, 6)

	var sector_lord_ids: Array[String] = ["warden_thorn", "ash_magnate_kors", "iron_thane_vork", "storm_archon_vel"]
	lord_id = sector_lord_ids[clampi(sector_index, 0, sector_lord_ids.size() - 1)]

	var lords_raw: Variant = _lords_cfg.get("lords", {})
	var lords_dict: Dictionary = lords_raw if lords_raw is Dictionary else {}
	var cfg_raw: Variant = lords_dict.get(lord_id, {})
	var cfg: Dictionary = cfg_raw if cfg_raw is Dictionary else {}

	lord_name = str(cfg.get("name", "Warden Thorn"))
	faction_id = str(cfg.get("faction", "timber_wardens"))
	gather_mult = maxf(0.5, float(cfg.get("gather_mult", 1.0)) * maxf(0.7, diff_mult))
	attack_army_threshold = clampi(int(cfg.get("attack_army_threshold", 6)), 4, 12)
	aggression = clampf(float(cfg.get("aggression", 0.55)), 0.2, 1.0)

	build_order.clear()
	var bo_raw: Variant = cfg.get("build_order", ["barracks", "forge", "watchtower"])
	if bo_raw is Array:
		for b in bo_raw as Array:
			build_order.append(str(b))
	if build_order.is_empty():
		build_order = ["barracks", "forge", "watchtower"]

	army_mix.clear()
	var am_raw: Variant = cfg.get("army_mix", ["vanguard", "rifleman", "breacher"])
	if am_raw is Array:
		for a in am_raw as Array:
			army_mix.append(str(a))
	if army_mix.is_empty():
		army_mix = ["vanguard", "rifleman"]

	# Spawn initial roaming EnemyWorkers into Y-sorted layer
	if worker_parent != null and is_instance_valid(worker_parent):
		for _i in range(target_worker_count):
			_spawn_enemy_worker(worker_parent)

	_train_timer = 5.0
	_wave_cooldown = 10.0
	queue_redraw()


func _clear_workers() -> void:
	for w in workers:
		if is_instance_valid(w):
			w.queue_free()
	workers.clear()


func _spawn_enemy_worker(parent_node: Node2D) -> void:
	var w := EnemyWorker.new()
	parent_node.add_child(w)
	w.setup(home_world_pos, _worker_hp, 124.0 * clampf(gather_mult, 0.8, 1.4), _worker_gather_sec / clampf(gather_mult, 0.8, 1.5))
	w.delivered_resource.connect(_on_worker_delivered)
	w.died.connect(_on_worker_died)
	workers.append(w)


func _on_worker_delivered(_w: EnemyWorker, res_type: String, amount: int) -> void:
	var scaled: float = float(amount) * gather_mult
	if res_type == "wood":
		stockpile["wood"] = float(stockpile.get("wood", 0.0)) + scaled
		stockpile["food"] = float(stockpile.get("food", 0.0)) + scaled * 0.45
	elif res_type == "coal":
		stockpile["coal"] = float(stockpile.get("coal", 0.0)) + scaled
	elif res_type == "iron":
		stockpile["iron"] = float(stockpile.get("iron", 0.0)) + scaled
		stockpile["stone"] = float(stockpile.get("stone", 0.0)) + scaled * 0.5
	queue_redraw()


func _on_worker_died(w: EnemyWorker) -> void:
	var pos: Vector2 = w.global_position if is_instance_valid(w) else home_world_pos
	workers.erase(w)
	if is_instance_valid(w):
		w.queue_free()
	enemy_worker_killed.emit(pos)
	queue_redraw()


func get_living_structure_count(struct_id: String = "") -> int:
	var c: int = 0
	for s in camp_structures:
		if bool(s.get("destroyed", false)):
			continue
		if struct_id.is_empty() or str(s.get("id", "")) == struct_id:
			c += 1
	return c


func get_active_enemy_workers() -> Array:
	var out: Array = []
	for w in workers:
		if is_instance_valid(w) and not w.is_dead:
			out.append(w)
	return out


func get_strength_power(active_enemy_units: int = 0, fortress_hp: int = 0) -> int:
	var structs_pwr: int = get_living_structure_count() * 65
	var troops_pwr: int = (trained_army_queue.size() + active_enemy_units) * 45
	var econ_pwr: int = workers.size() * 20
	return maxi(0, structs_pwr + troops_pwr + econ_pwr + int(float(fortress_hp) * 0.25))


func get_visible_army_count(active_enemy_units: int = 0) -> int:
	return trained_army_queue.size() + active_enemy_units


func find_nearest_enemy_worker(world_pos: Vector2, max_range: float = INF) -> EnemyWorker:
	var best: EnemyWorker = null
	var best_d2: float = max_range * max_range if max_range < INF else INF
	for w in workers:
		if not is_instance_valid(w) or w.is_dead:
			continue
		var d2: float = world_pos.distance_squared_to(w.global_position)
		if d2 < best_d2:
			best_d2 = d2
			best = w
	return best


func damage_nearest_camp_structure(world_pos: Vector2, max_range: float, dmg: int, vfx: CombatVfxLayer = null) -> String:
	var best_idx: int = -1
	var best_d2: float = max_range * max_range
	for i in range(camp_structures.size()):
		var s: Dictionary = camp_structures[i]
		if bool(s.get("destroyed", false)):
			continue
		var s_world: Vector2 = to_global(s["offset"] as Vector2)
		var d2: float = world_pos.distance_squared_to(s_world)
		if d2 < best_d2:
			best_d2 = d2
			best_idx = i
	if best_idx < 0:
		return ""
	var st: Dictionary = camp_structures[best_idx]
	var new_hp: int = maxi(0, int(st["hp"]) - dmg)
	st["hp"] = new_hp
	var sw: Vector2 = to_global(st["offset"] as Vector2)
	if vfx != null and is_instance_valid(vfx):
		vfx.spawn_damage_tick(sw + Vector2(0.0, -22.0), dmg, Color("#F4EFE6"), new_hp <= 0)
	if new_hp <= 0:
		st["destroyed"] = true
		# Raiding a lord structure burns part of their stockpile!
		stockpile["wood"] = maxf(0.0, float(stockpile.get("wood", 0.0)) - 15.0)
		stockpile["iron"] = maxf(0.0, float(stockpile.get("iron", 0.0)) - 8.0)
		if vfx != null and is_instance_valid(vfx):
			vfx.spawn_debris_burst(sw, 10, Color("#C95A5A"), Color("#C88A6B"))
		queue_redraw()
		return str(st.get("id", "structure"))
	queue_redraw()
	return ""


func tick_lord(
	delta: float,
	forest_ground: TimberForestGround,
	worker_parent: Node2D,
	under_hull_checker: Callable
) -> void:
	if is_defeated:
		return

	# Clean dead worker refs and slowly replace lost workers if food/wood stockpile permits
	var alive_workers: Array[EnemyWorker] = []
	for w in workers:
		if is_instance_valid(w) and not w.is_dead:
			alive_workers.append(w)
	workers = alive_workers

	if workers.size() < target_worker_count and worker_parent != null and is_instance_valid(worker_parent):
		_worker_respawn_timer -= delta
		if _worker_respawn_timer <= 0.0 and float(stockpile.get("food", 0.0)) >= 14.0:
			stockpile["food"] = maxf(0.0, float(stockpile.get("food", 0.0)) - 14.0)
			_worker_respawn_timer = 16.0 / clampf(gather_mult, 0.8, 1.5)
			_spawn_enemy_worker(worker_parent)

	# Tick each roaming EnemyWorker (gathering from real map nodes anywhere on the map!)
	for w in workers:
		if w.state == EnemyWorker.State.SEEKING and forest_ground != null:
			var target_node: Dictionary = _pick_map_resource_node(forest_ground)
			if not target_node.is_empty():
				w.assign_gather_target(target_node["pos"] as Vector2, str(target_node["type"]), 9)
		var is_under: bool = false
		if under_hull_checker.is_valid():
			is_under = bool(under_hull_checker.call(w.global_position))
		w.tick_worker(delta, is_under)

	# 1. Build next structure from build_order when stockpile allows
	if camp_structures.size() < mini(build_order.size(), CAMP_OFFSETS.size()):
		var next_id: String = build_order[camp_structures.size()]
		var w_cost: float = 24.0 + float(camp_structures.size()) * 10.0
		var i_cost: float = 10.0 + float(camp_structures.size()) * 6.0
		if float(stockpile.get("wood", 0.0)) >= w_cost and float(stockpile.get("iron", 0.0)) >= i_cost:
			stockpile["wood"] = float(stockpile.get("wood", 0.0)) - w_cost
			stockpile["iron"] = float(stockpile.get("iron", 0.0)) - i_cost
			var idx: int = camp_structures.size()
			camp_structures.append({
				"id": next_id,
				"offset": CAMP_OFFSETS[idx],
				"hp": 180,
				"max_hp": 180,
				"destroyed": false,
			})
			structure_built.emit(self, next_id.replace("_", " ").capitalize())
			queue_redraw()

	# 2. Train organized army units from real stockpile (faster with Barracks & Forge!)
	var has_barracks: bool = get_living_structure_count("barracks") > 0
	var has_forge: bool = get_living_structure_count("forge") > 0
	var train_rate: float = (1.35 if has_barracks else 0.72) * (1.2 if has_forge else 1.0) * gather_mult
	_train_timer -= delta * train_rate
	if _train_timer <= 0.0:
		_train_timer = 5.5
		if float(stockpile.get("wood", 0.0)) >= 10.0 and float(stockpile.get("food", 0.0)) >= 8.0 and trained_army_queue.size() < attack_army_threshold + 2:
			stockpile["wood"] = float(stockpile.get("wood", 0.0)) - 10.0
			stockpile["food"] = float(stockpile.get("food", 0.0)) - 8.0
			var next_u: String = army_mix[trained_army_queue.size() % army_mix.size()]
			trained_army_queue.append(next_u)
			queue_redraw()

	# 3. Launch organized attack wave (Infantry -> Siege -> Support) when army reaches threshold!
	if _wave_cooldown > 0.0:
		_wave_cooldown = maxf(0.0, _wave_cooldown - delta)
	elif trained_army_queue.size() >= attack_army_threshold:
		var ordered_wave: Array[String] = _order_organized_wave(trained_army_queue)
		trained_army_queue.clear()
		_wave_cooldown = maxf(18.0, 34.0 - aggression * 14.0)
		wave_ready.emit(self, ordered_wave, home_world_pos + Vector2(-120.0, 75.0))
		queue_redraw()


func _order_organized_wave(raw_units: Array[String]) -> Array[String]:
	var infantry: Array[String] = []
	var siege: Array[String] = []
	var support: Array[String] = []
	for u in raw_units:
		if u in ["vanguard", "bulwark"]:
			infantry.append(u)
		elif u in ["breacher"]:
			siege.append(u)
		else:
			support.append(u)
	var ordered: Array[String] = []
	ordered.append_array(infantry)
	ordered.append_array(siege)
	ordered.append_array(support)
	return ordered


func _pick_map_resource_node(forest_ground: TimberForestGround) -> Dictionary:
	var nodes: Array[Dictionary] = forest_ground.get_radar_resource_nodes()
	if nodes.is_empty():
		return {
			"pos": home_world_pos + Vector2(randf_range(-420.0, -160.0), randf_range(-260.0, 260.0)),
			"type": "wood",
		}
	# Prefer closer nodes near the Lord's territory, with slight variety across wood/coal/iron
	var best: Dictionary = {}
	var best_score: float = INF
	var desired: String = "wood" if float(stockpile.get("wood", 0.0)) < float(stockpile.get("iron", 0.0)) * 2.0 else "iron"
	for n in nodes:
		var n_pos: Vector2 = n["pos"] as Vector2
		var raw_t: String = str(n.get("type", "tree"))
		var mapped: String = "wood" if raw_t == "tree" else ("coal" if raw_t == "coal" else "iron")
		var d: float = home_world_pos.distance_to(n_pos)
		var score: float = d * (0.65 if mapped == desired else 1.0) + randf_range(0.0, 240.0)
		if score < best_score:
			best_score = score
			best = { "pos": n_pos, "type": mapped }
	return best


func serialize_state() -> Dictionary:
	return {
		"lord_id": lord_id,
		"is_defeated": is_defeated,
		"stockpile": stockpile.duplicate(true),
		"camp_structures": camp_structures.duplicate(true),
		"trained_army_queue": trained_army_queue.duplicate(),
	}


func restore_state(data: Dictionary) -> void:
	if data.is_empty():
		return
	is_defeated = bool(data.get("is_defeated", false))
	var sp_raw: Variant = data.get("stockpile", {})
	if sp_raw is Dictionary:
		for k in (sp_raw as Dictionary).keys():
			stockpile[str(k)] = float((sp_raw as Dictionary)[k])
	var cs_raw: Variant = data.get("camp_structures", [])
	if cs_raw is Array:
		camp_structures.clear()
		for item in cs_raw as Array:
			if item is Dictionary:
				camp_structures.append((item as Dictionary).duplicate(true))
	var aq_raw: Variant = data.get("trained_army_queue", [])
	if aq_raw is Array:
		trained_army_queue.clear()
		for u in aq_raw as Array:
			trained_army_queue.append(str(u))
	queue_redraw()


func _draw() -> void:
	if is_defeated:
		return
	var font: Font = ThemeDB.fallback_font

	# Draw the Lord's built military/economy structures around the Castle perimeter
	for s in camp_structures:
		var off: Vector2 = s["offset"] as Vector2
		var destroyed: bool = bool(s.get("destroyed", false))
		var sid: String = str(s.get("id", "barracks"))
		var hp: int = int(s.get("hp", 180))
		var mhp: int = maxi(1, int(s.get("max_hp", 180)))

		var pad := Rect2(off + Vector2(-28.0, -18.0), Vector2(56.0, 34.0))
		if destroyed:
			draw_rect(pad, Color("#1C1717", 0.8))
			draw_line(off + Vector2(-20.0, -10.0), off + Vector2(20.0, 10.0), Color("#E05A3F", 0.65), 2.5)
			continue

		var s_sid: String = "structure_tent" if sid == "barracks" else ("structure_generator" if sid == "forge" else "structure_guard_tower")
		if not SpriteAtlasHelper.draw_sprite(self, s_sid, off, 0.72, Color.WHITE):
			var fill_col: Color = Color("#342124") if sid == "barracks" else (Color("#3A2A20") if sid == "forge" else Color("#282B34"))
			draw_rect(pad, fill_col)
			draw_rect(pad, Color("#C95A5A", 0.9), false, 2.0)
			draw_rect(Rect2(off + Vector2(-22.0, -28.0), Vector2(44.0, 12.0)), Color("#23191B"))
		if font != null:
			draw_string(font, off + Vector2(-40.0, -32.0), sid.to_upper(), HORIZONTAL_ALIGNMENT_CENTER, 80.0, 10, Color("#F4EFE6", 0.85))
		if hp < mhp:
			var frac: float = clampf(float(hp) / float(mhp), 0.0, 1.0)
			draw_rect(Rect2(off + Vector2(-24.0, -44.0), Vector2(48.0, 4.0)), Color("#141518", 0.9))
			draw_rect(Rect2(off + Vector2(-23.0, -43.0), Vector2(46.0 * frac, 2.0)), Color("#D64545"))

	# Visible staged army silhouettes marshaling at the Lord's rally yard (Section 6.4)
	for i in range(trained_army_queue.size()):
		var mp := Vector2(-148.0 + float(i % 4) * 18.0, 92.0 + float(int(i >> 2)) * 16.0)
		draw_circle(mp, 5.5, Color("#C95A5A"))
		draw_arc(mp, 5.5, 0.0, TAU, 10, Color("#F4EFE6", 0.85), 1.2, true)


func reset_lord() -> void:
	_clear_workers()
	is_defeated = false
	stockpile = { "wood": 40, "ore": 15, "coal": 30, "food": 50, "stone": 20 }
	camp_structures.clear()
	trained_army_queue.clear()
	_train_timer = 4.0
	_worker_respawn_timer = 14.0
	_wave_cooldown = 0.0
	queue_redraw()


func _read_json_dict(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {}
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	return parsed as Dictionary if parsed is Dictionary else {}
