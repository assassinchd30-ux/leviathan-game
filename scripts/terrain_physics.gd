class_name TerrainPhysics
extends RefCounted
## Lightweight 2.5D isometric collision registry for trees, rocks, cliffs and ore/coal veins.
## All obstacles are 2:1 ground ellipses stored in world space; every tuning number lives in
## res://data/terrain_physics_config.json.

const CONFIG_PATH: String = "res://data/terrain_physics_config.json"

enum Mover { TITAN, SOLDIER, WORKER }

static var _cfg: Dictionary = {}
static var _cfg_loaded: bool = false
static var _obstacles: Array[Dictionary] = []
static var _cells: Dictionary = {}
static var _los_ids: Array[int] = []
static var _cell_px: float = 256.0
static var _max_rx: float = 40.0
static var _foot_pts: Array[Vector2] = []
static var _ground_ref: WeakRef = null


static func get_config() -> Dictionary:
	if _cfg_loaded:
		return _cfg
	_cfg_loaded = true
	_cfg = {}
	if FileAccess.file_exists(CONFIG_PATH):
		var f: FileAccess = FileAccess.open(CONFIG_PATH, FileAccess.READ)
		if f != null:
			var parsed: Variant = JSON.parse_string(f.get_as_text())
			f.close()
			if parsed is Dictionary:
				_cfg = parsed as Dictionary
	_cell_px = maxf(64.0, float(_cfg.get("spatial_cell_px", 256.0)))
	_foot_pts = []
	var ti: Dictionary = get_section("titan")
	var fp_raw: Variant = ti.get("foot_points", [[-0.8, 0.42], [0.8, 0.42]])
	if fp_raw is Array:
		for p in fp_raw as Array:
			if p is Array and (p as Array).size() >= 2:
				_foot_pts.append(Vector2(float((p as Array)[0]), float((p as Array)[1])))
	if _foot_pts.is_empty():
		_foot_pts = [Vector2(-0.8, 0.42), Vector2(0.8, 0.42)]
	return _cfg


static func get_section(section: String) -> Dictionary:
	var raw: Variant = get_config().get(section, {})
	return raw as Dictionary if raw is Dictionary else {}


static func get_kind_cfg(kind: String) -> Dictionary:
	var kinds_raw: Variant = get_config().get("obstacle_kinds", {})
	if kinds_raw is Dictionary:
		var k_raw: Variant = (kinds_raw as Dictionary).get(kind, {})
		if k_raw is Dictionary:
			return k_raw as Dictionary
	return {}


static func set_ground(ground: Object) -> void:
	_ground_ref = weakref(ground) if ground != null else null


static func get_height_tier_at(world_pos: Vector2) -> int:
	if _ground_ref == null:
		return 0
	var g: Variant = _ground_ref.get_ref()
	if not (g is Object) or not is_instance_valid(g):
		return 0
	var obj: Object = g as Object
	if not obj.has_method("get_height_tier_at"):
		return 0
	return int(obj.call("get_height_tier_at", world_pos))


static func get_terrain_speed_mult(world_pos: Vector2) -> float:
	if _ground_ref == null:
		return 1.0
	var g: Variant = _ground_ref.get_ref()
	if not (g is Object) or not is_instance_valid(g):
		return 1.0
	var obj: Object = g as Object
	if not obj.has_method("get_terrain_info_at"):
		return 1.0
	var raw: Variant = obj.call("get_terrain_info_at", world_pos)
	if raw is Dictionary:
		return float((raw as Dictionary).get("speed_mult", 1.0))
	return 1.0


static func record_mud_footprint(world_pos: Vector2) -> void:
	if _ground_ref == null:
		return
	var g: Variant = _ground_ref.get_ref()
	if not (g is Object) or not is_instance_valid(g):
		return
	var obj: Object = g as Object
	if obj.has_method("record_mud_footprint"):
		obj.call("record_mud_footprint", world_pos)


static func clear() -> void:
	get_config()
	_obstacles.clear()
	_cells.clear()
	_los_ids.clear()
	_max_rx = 40.0


static func register(kind: String, pos: Vector2, rx: float, ry: float) -> int:
	var kc: Dictionary = get_kind_cfg(kind)
	var ob: Dictionary = {
		"kind": kind,
		"pos": pos,
		"rx": maxf(2.0, rx),
		"ry": maxf(1.0, ry),
		"alive": true,
		"titan": bool(kc.get("blocks_titan", false)),
		"soldier": bool(kc.get("blocks_soldiers", false)),
		"worker": bool(kc.get("blocks_workers", false)),
		"los": bool(kc.get("los_blocks", false)),
		"tier": int(kc.get("height_tier", 0)),
	}
	var id: int = _obstacles.size()
	_obstacles.append(ob)
	_max_rx = maxf(_max_rx, rx)
	var key: Vector2i = _cell_of(pos)
	if not _cells.has(key):
		_cells[key] = PackedInt32Array()
	var arr: PackedInt32Array = _cells[key] as PackedInt32Array
	arr.append(id)
	_cells[key] = arr
	if bool(ob["los"]):
		_los_ids.append(id)
	return id


static func set_alive(id: int, alive: bool) -> void:
	if id < 0 or id >= _obstacles.size():
		return
	_obstacles[id]["alive"] = alive


static func get_obstacle(id: int) -> Dictionary:
	if id < 0 or id >= _obstacles.size():
		return {}
	return _obstacles[id]


static func get_obstacle_count() -> int:
	return _obstacles.size()


static func _cell_of(pos: Vector2) -> Vector2i:
	return Vector2i(int(floor(pos.x / _cell_px)), int(floor(pos.y / _cell_px)))


static func _collect(pos: Vector2, reach: float) -> Array[int]:
	var out: Array[int] = []
	if _obstacles.is_empty():
		return out
	var r: float = reach + _max_rx + 8.0
	var c0: Vector2i = _cell_of(pos - Vector2(r, r))
	var c1: Vector2i = _cell_of(pos + Vector2(r, r))
	for cx in range(c0.x, c1.x + 1):
		for cy in range(c0.y, c1.y + 1):
			var key := Vector2i(cx, cy)
			if _cells.has(key):
				for id in (_cells[key] as PackedInt32Array):
					out.append(id)
	return out


static func _flag_ok(ob: Dictionary, mover: int) -> bool:
	if not bool(ob["alive"]):
		return false
	match mover:
		Mover.TITAN:
			return bool(ob["titan"])
		Mover.SOLDIER:
			return bool(ob["soldier"])
		_:
			return bool(ob["worker"])


## Returns the id of the first obstacle that blocks `mover` at `pos` (inflated by `radius`), or -1.
static func blocker_at(pos: Vector2, radius: float, mover: int) -> int:
	for id in _collect(pos, radius):
		var ob: Dictionary = _obstacles[id]
		if not _flag_ok(ob, mover):
			continue
		var op: Vector2 = ob["pos"] as Vector2
		var irx: float = float(ob["rx"]) + radius
		var iry: float = float(ob["ry"]) + radius * 0.5
		var nx: float = (pos.x - op.x) / irx
		var ny: float = (pos.y - op.y) / iry
		if nx * nx + ny * ny < 1.0:
			return id
	return -1


static func is_blocked_point(pos: Vector2, radius: float, mover: int) -> bool:
	return blocker_at(pos, radius, mover) >= 0


## Moves an actor from `from` toward `to`, pushing it out of solid ellipses and sliding along their rim.
static func resolve_actor_move(from: Vector2, to: Vector2, radius: float, mover: int, goal: Vector2) -> Vector2:
	if _obstacles.is_empty():
		return to
	var step: Vector2 = to - from
	var out: Vector2 = to
	var pushed: bool = false
	var last_normal: Vector2 = Vector2.ZERO
	for _iter in range(3):
		var changed: bool = false
		for id in _collect(out, radius):
			var ob: Dictionary = _obstacles[id]
			if not _flag_ok(ob, mover):
				continue
			var op: Vector2 = ob["pos"] as Vector2
			var irx: float = float(ob["rx"]) + radius
			var iry: float = float(ob["ry"]) + radius * 0.5
			var nx: float = (out.x - op.x) / irx
			var ny: float = (out.y - op.y) / iry
			var q: float = nx * nx + ny * ny
			if q >= 1.0:
				continue
			var len_u: float = sqrt(q)
			if len_u < 0.001:
				nx = 1.0
				ny = 0.0
				len_u = 1.0
			var inv: float = 1.0 / len_u
			out = op + Vector2(nx * inv * irx, ny * inv * iry) + Vector2(nx * inv, ny * inv) * 0.5
			last_normal = Vector2(nx / irx, ny / iry).normalized()
			pushed = true
			changed = true
		if not changed:
			break
	if not pushed:
		return out
	var step_len: float = step.length()
	if step_len > 0.001 and (out - from).length() < step_len * 0.5 and last_normal != Vector2.ZERO:
		var tangent := Vector2(-last_normal.y, last_normal.x)
		var want: Vector2 = goal - from
		var side: float = tangent.dot(want) if want.length_squared() > 1.0 else tangent.dot(step)
		if side < 0.0:
			tangent = -tangent
		var strength: float = float(get_section("actors").get("slide_strength", 0.9))
		var slid: Vector2 = out + tangent * step_len * strength
		for id2 in _collect(slid, radius):
			var ob2: Dictionary = _obstacles[id2]
			if not _flag_ok(ob2, mover):
				continue
			var op2: Vector2 = ob2["pos"] as Vector2
			var irx2: float = float(ob2["rx"]) + radius
			var iry2: float = float(ob2["ry"]) + radius * 0.5
			var mx: float = (slid.x - op2.x) / irx2
			var my: float = (slid.y - op2.y) / iry2
			var mq: float = mx * mx + my * my
			if mq < 1.0:
				var ml: float = maxf(0.001, sqrt(mq))
				slid = op2 + Vector2(mx / ml * irx2, my / ml * iry2)
		out = slid
	return out


# ----- Titan -----

static func titan_feet(origin: Vector2, leg_spread_x: float, leg_drop_y: float) -> Array[Vector2]:
	get_config()
	var feet: Array[Vector2] = []
	for fp in _foot_pts:
		feet.append(origin + Vector2(fp.x * leg_spread_x, fp.y * leg_drop_y))
	return feet


static func titan_blocker(origin: Vector2, leg_spread_x: float, leg_drop_y: float) -> int:
	var foot_r: float = float(get_section("titan").get("foot_radius", 22.0))
	for foot in titan_feet(origin, leg_spread_x, leg_drop_y):
		var id: int = blocker_at(foot, foot_r, Mover.TITAN)
		if id >= 0:
			return id
	return -1


static func is_titan_blocked(origin: Vector2, leg_spread_x: float, leg_drop_y: float) -> bool:
	return titan_blocker(origin, leg_spread_x, leg_drop_y) >= 0


## Attempts to move the Titan by `step`. Returns {pos, blocked, slid, blocker_id}.
static func titan_step(origin: Vector2, step: Vector2, leg_spread_x: float, leg_drop_y: float) -> Dictionary:
	if _obstacles.is_empty() or step.length_squared() < 0.0001:
		return { "pos": origin + step, "blocked": false, "slid": false, "blocker_id": -1 }
	# Already overlapping something (spawn / save-load): let the Titan walk free to escape.
	if is_titan_blocked(origin, leg_spread_x, leg_drop_y):
		return { "pos": origin + step, "blocked": false, "slid": false, "blocker_id": -1 }
	var cand: Vector2 = origin + step
	var hit_id: int = titan_blocker(cand, leg_spread_x, leg_drop_y)
	if hit_id < 0:
		return { "pos": cand, "blocked": false, "slid": false, "blocker_id": -1 }
	var angles_raw: Variant = get_section("titan").get("slide_angles_deg", [38.0, 75.0])
	var angles: Array = angles_raw as Array if angles_raw is Array else [38.0, 75.0]
	for a_raw in angles:
		var ang: float = deg_to_rad(float(a_raw))
		for sign_f in [1.0, -1.0]:
			var alt: Vector2 = origin + step.rotated(ang * float(sign_f)) * 0.85
			if titan_blocker(alt, leg_spread_x, leg_drop_y) < 0:
				return { "pos": alt, "blocked": false, "slid": true, "blocker_id": hit_id }
	return { "pos": origin, "blocked": true, "slid": false, "blocker_id": hit_id }


## Returns the id of the first obstacle blocking `mover` at `pos` inflated by (rad_x, rad_y), or -1.
static func blocker_at_ellipse(pos: Vector2, rad_x: float, rad_y: float, mover: int) -> int:
	for id in _collect(pos, maxf(rad_x, rad_y)):
		var ob: Dictionary = _obstacles[id]
		if not _flag_ok(ob, mover):
			continue
		var op: Vector2 = ob["pos"] as Vector2
		var irx: float = float(ob["rx"]) + rad_x
		var iry: float = float(ob["ry"]) + rad_y
		var nx: float = (pos.x - op.x) / irx
		var ny: float = (pos.y - op.y) / iry
		if nx * nx + ny * ny < 1.0:
			return id
	return -1


static func titan_blocker_at_feet(feet: Array[Vector2], foot_rx: float, foot_ry: float) -> int:
	for foot in feet:
		var id: int = blocker_at_ellipse(foot, foot_rx, foot_ry, Mover.TITAN)
		if id >= 0:
			return id
	return -1


static func _feet_at_origin(origin: Vector2, foot_offsets: Array[Vector2]) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for off in foot_offsets:
		out.append(origin + off)
	return out


## Attempts to move the Titan by `step` using its actual ground foot offsets. Returns {pos, blocked, slid, blocker_id}.
static func titan_step_feet(origin: Vector2, step: Vector2, foot_offsets: Array[Vector2], foot_rx: float, foot_ry: float) -> Dictionary:
	if _obstacles.is_empty() or step.length_squared() < 0.0001 or foot_offsets.is_empty():
		return { "pos": origin + step, "blocked": false, "slid": false, "blocker_id": -1 }
	if titan_blocker_at_feet(_feet_at_origin(origin, foot_offsets), foot_rx, foot_ry) >= 0:
		return { "pos": origin + step, "blocked": false, "slid": false, "blocker_id": -1 }
	var cand: Vector2 = origin + step
	var hit_id: int = titan_blocker_at_feet(_feet_at_origin(cand, foot_offsets), foot_rx, foot_ry)
	if hit_id < 0:
		return { "pos": cand, "blocked": false, "slid": false, "blocker_id": -1 }
	var angles_raw: Variant = get_section("titan").get("slide_angles_deg", [38.0, 75.0])
	var angles: Array = angles_raw as Array if angles_raw is Array else [38.0, 75.0]
	for a_raw in angles:
		var ang: float = deg_to_rad(float(a_raw))
		for sign_f in [1.0, -1.0]:
			var alt: Vector2 = origin + step.rotated(ang * float(sign_f)) * 0.85
			if titan_blocker_at_feet(_feet_at_origin(alt, foot_offsets), foot_rx, foot_ry) < 0:
				return { "pos": alt, "blocked": false, "slid": true, "blocker_id": hit_id }
	return { "pos": origin, "blocked": true, "slid": false, "blocker_id": hit_id }


# ----- Line of sight / elevation -----

static func is_los_blocked(a: Vector2, b: Vector2, tier_a: int, tier_b: int) -> bool:
	if _los_ids.is_empty():
		return false
	var el: Dictionary = get_section("elevation")
	var margin: float = float(el.get("los_endpoint_margin_px", 30.0))
	var shrink: float = clampf(float(el.get("los_ellipse_shrink", 0.9)), 0.3, 1.2)
	var lo := Vector2(minf(a.x, b.x), minf(a.y, b.y))
	var hi := Vector2(maxf(a.x, b.x), maxf(a.y, b.y))
	for id in _los_ids:
		var ob: Dictionary = _obstacles[id]
		if not bool(ob["alive"]):
			continue
		var otier: int = int(ob["tier"])
		if tier_a >= otier or tier_b >= otier:
			continue
		var op: Vector2 = ob["pos"] as Vector2
		var rx: float = float(ob["rx"]) * shrink
		var ry: float = float(ob["ry"]) * shrink
		if hi.x < op.x - rx or lo.x > op.x + rx or hi.y < op.y - ry or lo.y > op.y + ry:
			continue
		var ia := Vector2((a.x - op.x) / (rx + margin), (a.y - op.y) / (ry + margin * 0.5))
		var ib := Vector2((b.x - op.x) / (rx + margin), (b.y - op.y) / (ry + margin * 0.5))
		if ia.length_squared() < 1.0 or ib.length_squared() < 1.0:
			continue
		var pa := Vector2((a.x - op.x) / rx, (a.y - op.y) / ry)
		var pb := Vector2((b.x - op.x) / rx, (b.y - op.y) / ry)
		var d: Vector2 = pb - pa
		var dl: float = d.length_squared()
		var t: float = 0.0 if dl < 0.0001 else clampf(-pa.dot(d) / dl, 0.0, 1.0)
		if (pa + d * t).length_squared() < 1.0:
			return true
	return false
