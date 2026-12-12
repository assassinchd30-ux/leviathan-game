class_name CombatVfxLayer
extends Node2D

var _slashes: Array[Dictionary] = []
var _tracers: Array[Dictionary] = []
var _shells: Array[Dictionary] = []
var _telegraphs: Array[Dictionary] = []
var _grapples: Array[Dictionary] = []
var _damage_ticks: Array[Dictionary] = []
var _dust_puffs: Array[Dictionary] = []
var _debris_pieces: Array[Dictionary] = []

var max_particles: int = 56
var max_debris: int = 28
var max_dust: int = 24
var max_damage_ticks: int = 32
var destruction_piece_mult: float = 0.75

var _rally_active: bool = false
var _rally_world_pos: Vector2 = Vector2.ZERO
var _focus_target: CombatUnit = null
var _tactical_phase: float = 0.0


func _ready() -> void:
	set_process(false)


func apply_quality_profile(profile: Dictionary) -> void:
	max_particles = maxi(12, int(profile.get("max_particles", 56)))
	max_debris = maxi(6, int(profile.get("max_debris", 28)))
	max_dust = maxi(6, int(profile.get("max_dust", 24)))
	max_damage_ticks = maxi(10, int(profile.get("max_damage_ticks", 32)))
	destruction_piece_mult = clampf(float(profile.get("destruction_piece_mult", 0.75)), 0.25, 1.5)
	_trim_pool(_dust_puffs, max_dust)
	_trim_pool(_debris_pieces, max_debris)
	_trim_pool(_damage_ticks, max_damage_ticks)


func _trim_pool(pool: Array[Dictionary], cap: int) -> void:
	while pool.size() > cap:
		pool.remove_at(0)


func set_rally_banner(active: bool, world_pos: Vector2 = Vector2.ZERO) -> void:
	_rally_active = active
	_rally_world_pos = world_pos
	if _rally_active or (_focus_target != null and is_instance_valid(_focus_target)):
		set_process(true)
	queue_redraw()


func set_focus_target(unit: CombatUnit) -> void:
	_focus_target = unit
	if _focus_target != null and is_instance_valid(_focus_target):
		set_process(true)
	queue_redraw()


func spawn_melee_slash(world_pos: Vector2, dir: Vector2, color: Color, radius: float = 28.0) -> void:
	var angle: float = dir.angle() if dir.length_squared() > 0.001 else 0.0
	_trim_pool(_slashes, maxi(6, int(float(max_particles) / 3.0)))
	_slashes.append({
		"pos": to_local(world_pos),
		"angle": angle,
		"color": color,
		"radius": radius,
		"elapsed": 0.0,
		"duration": 0.18,
	})
	set_process(true)
	queue_redraw()


func spawn_tracer(from_world: Vector2, to_world: Vector2, color: Color) -> void:
	_trim_pool(_tracers, maxi(8, int(float(max_particles) / 2.0)))
	_tracers.append({
		"from": to_local(from_world),
		"to": to_local(to_world),
		"color": color,
		"elapsed": 0.0,
		"duration": 0.14,
	})
	set_process(true)
	queue_redraw()


func spawn_artillery_shell(from_world: Vector2, to_world: Vector2, color: Color = Color("#E06844"), arc_height: float = 115.0, shell_kind: String = "canon_shell") -> void:
	_trim_pool(_shells, maxi(6, int(float(max_particles) / 3.0)))
	_shells.append({
		"from": to_local(from_world),
		"to": to_local(to_world),
		"color": color,
		"arc_height": maxf(40.0, arc_height),
		"shell_kind": shell_kind,
		"elapsed": 0.0,
		"duration": 0.42,
	})
	set_process(true)
	queue_redraw()


func spawn_mortar_telegraph(world_pos: Vector2, radius: float = 52.0, duration: float = 1.1) -> void:
	_telegraphs.append({
		"pos": to_local(world_pos),
		"radius": maxf(24.0, radius),
		"elapsed": 0.0,
		"duration": maxf(0.3, duration),
	})
	set_process(true)
	queue_redraw()


func spawn_grapple_pull(from_world: Vector2, to_world: Vector2, color: Color = Color("#C88A6B")) -> void:
	_trim_pool(_grapples, maxi(6, int(float(max_particles) / 4.0)))
	_grapples.append({
		"from": to_local(from_world),
		"to": to_local(to_world),
		"color": color,
		"elapsed": 0.0,
		"duration": 0.34,
	})
	set_process(true)
	queue_redraw()


func spawn_footstep_dust(world_pos: Vector2, base_count: int = 4, tint: Color = Color("#9B8D7B")) -> void:
	var count: int = maxi(1, int(round(float(base_count) * destruction_piece_mult)))
	var local_origin: Vector2 = to_local(world_pos)
	for _i in range(count):
		_trim_pool(_dust_puffs, max_dust - 1)
		_dust_puffs.append({
			"pos": local_origin + Vector2(randf_range(-24.0, 24.0), randf_range(-10.0, 10.0)),
			"vel": Vector2(randf_range(-34.0, 34.0), randf_range(-22.0, -6.0)),
			"radius": randf_range(9.0, 18.0),
			"color": tint,
			"elapsed": 0.0,
			"duration": randf_range(0.45, 0.72),
		})
	set_process(true)
	queue_redraw()


func spawn_debris_burst(
	world_pos: Vector2,
	base_count: int = 10,
	primary_col: Color = Color("#C88A6B"),
	accent_col: Color = Color("#F4EFE6")
) -> void:
	var count: int = maxi(2, int(round(float(base_count) * destruction_piece_mult)))
	var local_origin: Vector2 = to_local(world_pos)
	for i in range(count):
		_trim_pool(_debris_pieces, max_debris - 1)
		var ang: float = randf_range(0.0, TAU)
		var spd: float = randf_range(75.0, 230.0)
		_debris_pieces.append({
			"pos": local_origin + Vector2(randf_range(-16.0, 16.0), randf_range(-12.0, 12.0)),
			"vel": Vector2(cos(ang) * spd, sin(ang) * spd * 0.65 - randf_range(40.0, 110.0)),
			"size": randf_range(3.0, 6.8),
			"color": primary_col if (i % 2 == 0) else accent_col,
			"elapsed": 0.0,
			"duration": randf_range(0.36, 0.68),
		})
	set_process(true)
	queue_redraw()


var _explosions: Array[Dictionary] = []
var _flak_bursts: Array[Dictionary] = []
var _muzzle_flashes: Array[Dictionary] = []
var _splatters: Array[Dictionary] = []
var _sparks: Array[Dictionary] = []
var _persistent_fires: Array[Dictionary] = []


func spawn_explosion(world_pos: Vector2, scale_f: float = 1.0) -> void:
	_trim_pool(_explosions, 18)
	_explosions.append({
		"pos": to_local(world_pos),
		"scale": maxf(0.35, scale_f),
		"elapsed": 0.0,
		"duration": 0.48,
	})
	set_process(true)
	queue_redraw()


func spawn_flak_burst(world_pos: Vector2, scale_f: float = 1.0) -> void:
	_trim_pool(_flak_bursts, 20)
	_flak_bursts.append({
		"pos": to_local(world_pos),
		"scale": maxf(0.35, scale_f),
		"elapsed": 0.0,
		"duration": 0.36,
	})
	set_process(true)
	queue_redraw()


func spawn_muzzle_flash(world_pos: Vector2, angle_rad: float, scale_f: float = 1.0) -> void:
	_trim_pool(_muzzle_flashes, 20)
	_muzzle_flashes.append({
		"pos": to_local(world_pos),
		"angle": angle_rad,
		"scale": maxf(0.35, scale_f),
		"elapsed": 0.0,
		"duration": 0.14,
	})
	set_process(true)
	queue_redraw()


func spawn_impact_splatter(world_pos: Vector2, scale_f: float = 1.0) -> void:
	_trim_pool(_splatters, 24)
	_splatters.append({
		"pos": to_local(world_pos),
		"scale": maxf(0.35, scale_f),
		"angle": randf_range(0.0, TAU),
		"elapsed": 0.0,
		"duration": 0.34,
	})
	set_process(true)
	queue_redraw()


func spawn_sparks(world_pos: Vector2, scale_f: float = 1.0) -> void:
	_trim_pool(_sparks, 24)
	_sparks.append({
		"pos": to_local(world_pos),
		"scale": maxf(0.35, scale_f),
		"angle": randf_range(0.0, TAU),
		"elapsed": 0.0,
		"duration": 0.28,
	})
	set_process(true)
	queue_redraw()


func spawn_persistent_fire(world_pos: Vector2, duration: float = 4.5, scale_f: float = 1.0) -> void:
	_trim_pool(_persistent_fires, 16)
	_persistent_fires.append({
		"pos": to_local(world_pos),
		"scale": maxf(0.4, scale_f),
		"elapsed": 0.0,
		"duration": maxf(0.8, duration),
	})
	set_process(true)
	queue_redraw()


func spawn_damage_tick(world_pos: Vector2, amount: int, color: Color, heavy: bool = false) -> void:
	_trim_pool(_damage_ticks, max_damage_ticks - 1)
	var jitter_x: float = randf_range(-14.0, 14.0)
	_damage_ticks.append({
		"pos": to_local(world_pos) + Vector2(jitter_x, -34.0),
		"text": "-%d%s" % [amount, "!" if heavy else ""],
		"color": color,
		"size": 22 if heavy else 17,
		"elapsed": 0.0,
		"duration": 0.75,
	})
	set_process(true)
	queue_redraw()


func spawn_banner_callout(world_pos: Vector2, text: String, color: Color = Color("#F4EFE6")) -> void:
	_trim_pool(_damage_ticks, max_damage_ticks - 1)
	_damage_ticks.append({
		"pos": to_local(world_pos) + Vector2(0.0, -56.0),
		"text": text,
		"color": color,
		"size": 24,
		"elapsed": 0.0,
		"duration": 1.15,
	})
	set_process(true)
	queue_redraw()


func reset_all() -> void:
	clear_all()


func clear_all() -> void:
	_slashes.clear()
	_tracers.clear()
	_shells.clear()
	_telegraphs.clear()
	_grapples.clear()
	_damage_ticks.clear()
	_dust_puffs.clear()
	_debris_pieces.clear()
	_explosions.clear()
	_flak_bursts.clear()
	_muzzle_flashes.clear()
	_splatters.clear()
	_sparks.clear()
	_persistent_fires.clear()
	_rally_active = false
	_focus_target = null
	set_process(false)
	queue_redraw()


func _process(delta: float) -> void:
	_tactical_phase = fmod(_tactical_phase + delta * 4.2, TAU)

	if _focus_target != null and (not is_instance_valid(_focus_target) or _focus_target.is_dead):
		_focus_target = null

	var i: int = _slashes.size() - 1
	while i >= 0:
		_slashes[i]["elapsed"] = float(_slashes[i]["elapsed"]) + delta
		if float(_slashes[i]["elapsed"]) >= float(_slashes[i]["duration"]):
			_slashes.remove_at(i)
		i -= 1

	i = _tracers.size() - 1
	while i >= 0:
		_tracers[i]["elapsed"] = float(_tracers[i]["elapsed"]) + delta
		if float(_tracers[i]["elapsed"]) >= float(_tracers[i]["duration"]):
			_tracers.remove_at(i)
		i -= 1

	i = _shells.size() - 1
	while i >= 0:
		_shells[i]["elapsed"] = float(_shells[i]["elapsed"]) + delta
		if float(_shells[i]["elapsed"]) >= float(_shells[i]["duration"]):
			_shells.remove_at(i)
		i -= 1

	i = _telegraphs.size() - 1
	while i >= 0:
		_telegraphs[i]["elapsed"] = float(_telegraphs[i]["elapsed"]) + delta
		if float(_telegraphs[i]["elapsed"]) >= float(_telegraphs[i]["duration"]):
			_telegraphs.remove_at(i)
		i -= 1

	i = _grapples.size() - 1
	while i >= 0:
		_grapples[i]["elapsed"] = float(_grapples[i]["elapsed"]) + delta
		if float(_grapples[i]["elapsed"]) >= float(_grapples[i]["duration"]):
			_grapples.remove_at(i)
		i -= 1

	i = _dust_puffs.size() - 1
	while i >= 0:
		_dust_puffs[i]["elapsed"] = float(_dust_puffs[i]["elapsed"]) + delta
		_dust_puffs[i]["pos"] = (_dust_puffs[i]["pos"] as Vector2) + (_dust_puffs[i]["vel"] as Vector2) * delta
		if float(_dust_puffs[i]["elapsed"]) >= float(_dust_puffs[i]["duration"]):
			_dust_puffs.remove_at(i)
		i -= 1

	i = _debris_pieces.size() - 1
	while i >= 0:
		_debris_pieces[i]["elapsed"] = float(_debris_pieces[i]["elapsed"]) + delta
		var vel: Vector2 = _debris_pieces[i]["vel"] as Vector2
		vel.y += 280.0 * delta
		_debris_pieces[i]["vel"] = vel
		_debris_pieces[i]["pos"] = (_debris_pieces[i]["pos"] as Vector2) + vel * delta
		if float(_debris_pieces[i]["elapsed"]) >= float(_debris_pieces[i]["duration"]):
			_debris_pieces.remove_at(i)
		i -= 1

	i = _damage_ticks.size() - 1
	while i >= 0:
		_damage_ticks[i]["elapsed"] = float(_damage_ticks[i]["elapsed"]) + delta
		if float(_damage_ticks[i]["elapsed"]) >= float(_damage_ticks[i]["duration"]):
			_damage_ticks.remove_at(i)
		i -= 1

	for pool in [_explosions, _flak_bursts, _muzzle_flashes, _splatters, _sparks, _persistent_fires]:
		var p_idx: int = (pool as Array).size() - 1
		while p_idx >= 0:
			var item: Dictionary = (pool as Array)[p_idx] as Dictionary
			item["elapsed"] = float(item["elapsed"]) + delta
			if float(item["elapsed"]) >= float(item["duration"]):
				(pool as Array).remove_at(p_idx)
			p_idx -= 1

	var has_tactical: bool = _rally_active or (_focus_target != null and is_instance_valid(_focus_target))
	if _slashes.is_empty() and _tracers.is_empty() and _shells.is_empty() and _telegraphs.is_empty() and _grapples.is_empty() and _damage_ticks.is_empty() and _dust_puffs.is_empty() and _debris_pieces.is_empty() and _explosions.is_empty() and _flak_bursts.is_empty() and _muzzle_flashes.is_empty() and _splatters.is_empty() and _sparks.is_empty() and _persistent_fires.is_empty() and not has_tactical:
		set_process(false)
	queue_redraw()


func _draw() -> void:
	var pulse: float = 0.65 + 0.35 * sin(_tactical_phase)

	# Telegraphed Obsidian Bastion mortar ground impact circles
	for tg in _telegraphs:
		var t: float = clampf(float(tg["elapsed"]) / float(tg["duration"]), 0.0, 1.0)
		var pos: Vector2 = tg["pos"] as Vector2
		var r: float = float(tg["radius"])
		draw_circle(pos, r * t, Color("#D64545", 0.24 + 0.2 * t))
		draw_arc(pos, r, 0.0, TAU, 24, Color("#E05A3F", 0.88), 2.4, true)
		draw_arc(pos, r * maxf(0.1, 1.0 - t), 0.0, TAU, 16, Color("#F4EFE6", 0.72), 1.6, true)

	# 0. Interactive Squad Rally Banner (warm-ivory & rose-gold pennant + ground ring)
	if _rally_active:
		var rp: Vector2 = to_local(_rally_world_pos)
		draw_arc(rp, 28.0 + 4.0 * sin(_tactical_phase), 0.0, TAU, 24, Color("#C88A6B", 0.72 * pulse), 2.2, true)
		draw_arc(rp, 14.0, 0.0, TAU, 16, Color("#F4EFE6", 0.5), 1.4, true)
		draw_line(rp, rp + Vector2(0.0, -44.0), Color("#F4EFE6"), 2.4, true)
		var wave: float = sin(_tactical_phase * 1.4) * 3.5
		var pennant := PackedVector2Array([
			rp + Vector2(0.0, -44.0),
			rp + Vector2(24.0, -39.0 + wave),
			rp + Vector2(18.0, -30.0 + wave * 0.6),
			rp + Vector2(0.0, -26.0),
		])
		draw_colored_polygon(pennant, Color("#C88A6B"))
		draw_polyline(PackedVector2Array([pennant[0], pennant[1], pennant[2], pennant[3], pennant[0]]), Color("#F4EFE6"), 1.3, true)

	# 0b. Focus-Target Crimson Reticle on selected enemy threat
	if _focus_target != null and is_instance_valid(_focus_target) and not _focus_target.is_dead:
		var fp: Vector2 = to_local(_focus_target.global_position)
		var r: float = 22.0 + 3.5 * sin(_tactical_phase * 1.6)
		draw_arc(fp + Vector2(0.0, -8.0), r, 0.0, TAU, 20, Color("#D64545", 0.9 * pulse), 2.4, true)
		for ang in [0.0, PI * 0.5, PI, PI * 1.5]:
			var v := Vector2(cos(ang), sin(ang))
			draw_line(fp + Vector2(0.0, -8.0) + v * (r - 5.0), fp + Vector2(0.0, -8.0) + v * (r + 5.0), Color("#F4EFE6", 0.92), 2.0, true)

	# Siege Harpooner barbed grapple-pull lines
	for gr in _grapples:
		var t: float = clampf(float(gr["elapsed"]) / float(gr["duration"]), 0.0, 1.0)
		var col: Color = gr["color"]
		var p0: Vector2 = gr["from"]
		var p1: Vector2 = gr["to"]
		var tip: Vector2 = p0.lerp(p1, 1.0 - maxf(0.0, (t - 0.5) * 1.6))
		var alpha: float = 1.0 - t * 0.6
		draw_line(p0, tip, Color("#141518", alpha * 0.8), 4.5, true)
		draw_line(p0, tip, Color(col.r, col.g, col.b, alpha), 2.2, true)
		if not SpriteAtlasHelper.draw_sprite_rotated(self, "harpoon_spear", tip, (p1 - p0).angle(), 0.72, Color(1.0, 1.0, 1.0, alpha)):
			draw_circle(tip, 4.5, Color("#F4EFE6", alpha))

	for s in _slashes:
		var t: float = clampf(float(s["elapsed"]) / float(s["duration"]), 0.0, 1.0)
		var col: Color = s["color"]
		var alpha: float = (1.0 - t) * 0.95
		var a: float = float(s["angle"])
		var r: float = float(s["radius"]) * lerpf(0.8, 1.15, t)
		draw_arc(s["pos"] as Vector2, r, a - 0.95, a + 0.95, 14, Color(col.r, col.g, col.b, alpha), 4.0 * (1.0 - t * 0.5), true)

	for tr in _tracers:
		var t: float = clampf(float(tr["elapsed"]) / float(tr["duration"]), 0.0, 1.0)
		var col: Color = tr["color"]
		var p0: Vector2 = tr["from"]
		var p1: Vector2 = tr["to"]
		var tail: Vector2 = p0.lerp(p1, maxf(0.0, t - 0.45))
		var head: Vector2 = p0.lerp(p1, minf(1.0, t * 1.35))
		var alpha: float = 1.0 - t * 0.7
		draw_line(tail, head, Color(col.r, col.g, col.b, alpha), 3.0, true)
		if t < 0.4:
			draw_circle(p0, 6.0 * (1.0 - t * 2.5), Color("#C88A6B", 0.9))

	for sh in _shells:
		var t: float = clampf(float(sh["elapsed"]) / float(sh["duration"]), 0.0, 1.0)
		var col: Color = sh["color"]
		var p0: Vector2 = sh["from"]
		var p1: Vector2 = sh["to"]
		var arc_h: float = float(sh["arc_height"])
		var sh_kind: String = str(sh.get("shell_kind", "canon_shell"))
		if t < 0.72:
			var ft: float = t / 0.72
			var prev_ft: float = maxf(0.0, ft - 0.16)
			var cur_pt: Vector2 = p0.lerp(p1, ft) + Vector2(0.0, -sin(ft * PI) * arc_h)
			var prev_pt: Vector2 = p0.lerp(p1, prev_ft) + Vector2(0.0, -sin(prev_ft * PI) * arc_h)
			draw_line(prev_pt, cur_pt, Color(col.r, col.g, col.b, 0.85), 4.0, true)
			if not SpriteAtlasHelper.draw_sprite_rotated(self, sh_kind, cur_pt, (cur_pt - prev_pt).angle(), 0.72, Color.WHITE):
				draw_circle(cur_pt, 5.5, Color("#F4EFE6", 0.95))
				draw_circle(cur_pt, 8.5, Color(col.r, col.g, col.b, 0.45))
		else:
			var bt: float = (t - 0.72) / 0.28
			var frame_idx: int = clampi(int(floor(bt * 6.0)), 0, 5)
			if not SpriteAtlasHelper.draw_sprite_frame(self, "explosion_sheet", frame_idx, 6, 1, p1, Vector2(96.0, 96.0), Color(1.0, 1.0, 1.0, 1.0 - bt * 0.4)):
				var blast_r: float = lerpf(10.0, 46.0, bt)
				var alpha: float = (1.0 - bt) * 0.9
				draw_circle(p1, blast_r * 0.55, Color(col.r, col.g, col.b, alpha * 0.45))
				draw_arc(p1, blast_r, 0.0, TAU, 20, Color("#F4EFE6", alpha), 3.0 * (1.0 - bt * 0.5), true)

	# Persistent fire pools
	for pf in _persistent_fires:
		var pt: float = clampf(float(pf["elapsed"]) / maxf(0.1, float(pf["duration"])), 0.0, 1.0)
		var f_alpha: float = 1.0 - clampf((pt - 0.75) / 0.25, 0.0, 1.0)
		if not SpriteAtlasHelper.draw_sprite(self, "vfx_fire_persistent", pf["pos"] as Vector2, float(pf["scale"]), Color(1.0, 1.0, 1.0, f_alpha)):
			draw_circle(pf["pos"] as Vector2, 18.0 * float(pf["scale"]), Color("#E86A2C", 0.65 * f_alpha))

	# Impact splatters & sparks
	for sp in _splatters:
		var st: float = clampf(float(sp["elapsed"]) / maxf(0.05, float(sp["duration"])), 0.0, 1.0)
		SpriteAtlasHelper.draw_sprite_rotated(self, "impact_splatter", sp["pos"] as Vector2, float(sp["angle"]), float(sp["scale"]), Color(1.0, 1.0, 1.0, 1.0 - st))

	for sk in _sparks:
		var kt: float = clampf(float(sk["elapsed"]) / maxf(0.05, float(sk["duration"])), 0.0, 1.0)
		SpriteAtlasHelper.draw_sprite_rotated(self, "vfx_sparks", sk["pos"] as Vector2, float(sk["angle"]), float(sk["scale"]), Color(1.0, 1.0, 1.0, 1.0 - kt))

	# Muzzle flashes
	for mf in _muzzle_flashes:
		var mt: float = clampf(float(mf["elapsed"]) / maxf(0.05, float(mf["duration"])), 0.0, 1.0)
		SpriteAtlasHelper.draw_sprite_rotated(self, "muzzle_flash", mf["pos"] as Vector2, float(mf["angle"]), float(mf["scale"]), Color(1.0, 1.0, 1.0, 1.0 - mt))

	# Animated explosions (6-frame sheet) & Flak airbursts
	for ex in _explosions:
		var et: float = clampf(float(ex["elapsed"]) / maxf(0.05, float(ex["duration"])), 0.0, 1.0)
		var ex_sc: float = float(ex["scale"])
		var f_idx: int = clampi(int(floor(et * 6.0)), 0, 5)
		if not SpriteAtlasHelper.draw_sprite_frame(self, "explosion_sheet", f_idx, 6, 1, ex["pos"] as Vector2, Vector2(132.0, 132.0) * ex_sc, Color(1.0, 1.0, 1.0, 1.0 - et * 0.35)):
			draw_circle(ex["pos"] as Vector2, lerpf(16.0, 54.0, et) * ex_sc, Color("#E86A2C", 0.85 * (1.0 - et)))

	for fb in _flak_bursts:
		var ft2: float = clampf(float(fb["elapsed"]) / maxf(0.05, float(fb["duration"])), 0.0, 1.0)
		if not SpriteAtlasHelper.draw_sprite(self, "flak_burst", fb["pos"] as Vector2, float(fb["scale"]) * lerpf(0.75, 1.25, ft2), Color(1.0, 1.0, 1.0, 1.0 - ft2)):
			draw_arc(fb["pos"] as Vector2, 26.0 * float(fb["scale"]), 0.0, TAU, 16, Color("#F4EFE6", 1.0 - ft2), 2.5, true)

	# Footstep dust puffs (quality-tier capped)
	for puff in _dust_puffs:
		var t: float = clampf(float(puff["elapsed"]) / maxf(0.05, float(puff["duration"])), 0.0, 1.0)
		var col: Color = puff["color"]
		var r: float = float(puff["radius"]) * lerpf(0.75, 1.65, t)
		var alpha: float = (1.0 - t) * 0.42
		if not SpriteAtlasHelper.draw_sprite(self, "smoke_plume", puff["pos"] as Vector2, lerpf(0.45, 0.95, t), Color(col.r, col.g, col.b, alpha * 1.4)):
			draw_circle(puff["pos"] as Vector2, r, Color(col.r, col.g, col.b, alpha))

	# Impact debris chunks & sparks (quality-tier capped)
	for deb in _debris_pieces:
		var t: float = clampf(float(deb["elapsed"]) / maxf(0.05, float(deb["duration"])), 0.0, 1.0)
		var col: Color = deb["color"]
		var sz: float = float(deb["size"]) * (1.0 - t * 0.45)
		var pos: Vector2 = deb["pos"] as Vector2
		var alpha: float = 1.0 - pow(t, 1.6)
		draw_rect(Rect2(pos - Vector2(sz, sz) * 0.5, Vector2(sz, sz)), Color(col.r, col.g, col.b, alpha))

	var font: Font = ThemeDB.fallback_font
	if font != null:
		for tick in _damage_ticks:
			var t: float = clampf(float(tick["elapsed"]) / maxf(0.05, float(tick["duration"])), 0.0, 1.0)
			var col: Color = tick["color"]
			var alpha: float = 1.0 - pow(t, 1.8)
			var pos: Vector2 = (tick["pos"] as Vector2) + Vector2(0.0, -34.0 * t)
			var font_size: int = int(tick["size"])
			var text: String = str(tick["text"])
			draw_string(font, pos + Vector2(1.5, 1.5), text, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size, Color(0.05, 0.05, 0.06, alpha * 0.85))
			draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size, Color(col.r, col.g, col.b, alpha))
