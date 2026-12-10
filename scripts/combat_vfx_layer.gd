class_name CombatVfxLayer
extends Node2D

var _slashes: Array[Dictionary] = []
var _tracers: Array[Dictionary] = []
var _damage_ticks: Array[Dictionary] = []


func _ready() -> void:
	set_process(false)


func spawn_melee_slash(world_pos: Vector2, dir: Vector2, color: Color, radius: float = 28.0) -> void:
	var angle: float = dir.angle() if dir.length_squared() > 0.001 else 0.0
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
	_tracers.append({
		"from": to_local(from_world),
		"to": to_local(to_world),
		"color": color,
		"elapsed": 0.0,
		"duration": 0.14,
	})
	set_process(true)
	queue_redraw()


func spawn_damage_tick(world_pos: Vector2, amount: int, color: Color, heavy: bool = false) -> void:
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


func clear_all() -> void:
	_slashes.clear()
	_tracers.clear()
	_damage_ticks.clear()
	set_process(false)
	queue_redraw()


func _process(delta: float) -> void:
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

	i = _damage_ticks.size() - 1
	while i >= 0:
		_damage_ticks[i]["elapsed"] = float(_damage_ticks[i]["elapsed"]) + delta
		if float(_damage_ticks[i]["elapsed"]) >= float(_damage_ticks[i]["duration"]):
			_damage_ticks.remove_at(i)
		i -= 1

	if _slashes.is_empty() and _tracers.is_empty() and _damage_ticks.is_empty():
		set_process(false)
	queue_redraw()


func _draw() -> void:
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

	var font: Font = ThemeDB.fallback_font
	for tick in _damage_ticks:
		var t: float = clampf(float(tick["elapsed"]) / float(tick["duration"]), 0.0, 1.0)
		var col: Color = tick["color"]
		var alpha: float = 1.0 - pow(t, 1.8)
		var pos: Vector2 = (tick["pos"] as Vector2) + Vector2(0.0, -34.0 * t)
		var font_size: int = int(tick["size"])
		var text: String = str(tick["text"])
		draw_string(font, pos + Vector2(1.5, 1.5), text, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size, Color(0.05, 0.05, 0.06, alpha * 0.85))
		draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size, Color(col.r, col.g, col.b, alpha))
