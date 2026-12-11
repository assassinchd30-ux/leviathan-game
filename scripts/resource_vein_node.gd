class_name ResourceVeinNode
extends Node2D

var node_type: String = "coal"
var yield_remaining: int = 45
var max_yield: int = 45
var payout_per_trip: int = 15
var mine_duration_sec: float = 1.8

var _claimed_by: int = 0
var _active_miners: int = 0
var _shake_time: float = 0.0
var obstacle_id: int = -1

var _shadow_color: Color = Color("#0B0C0E", 0.55)
var _base_fill: Color = Color("#1B1E24")
var _rock_mid: Color = Color("#262A33")
var _vein_accent: Color = Color("#D97A4A")
var _outline_color: Color = Color("#F4EFE6")
var _depleted_fill: Color = Color("#14161A")


func _ready() -> void:
	set_process(false)


func setup(type_id: String, node_cfg: Dictionary) -> void:
	node_type = type_id
	max_yield = maxi(1, int(node_cfg.get("yield_per_node", 40)))
	yield_remaining = max_yield
	payout_per_trip = maxi(1, int(node_cfg.get("payout_per_trip", 10)))
	mine_duration_sec = maxf(0.4, float(node_cfg.get("mine_duration_sec", 2.0)))

	var colors_raw: Variant = node_cfg.get("colors", {})
	var colors: Dictionary = colors_raw if colors_raw is Dictionary else {}
	_base_fill = Color(str(colors.get("base_fill", "#1B1E24")))
	_rock_mid = Color(str(colors.get("rock_mid", "#262A33")))
	_vein_accent = Color(str(colors.get("vein_accent", "#D97A4A")))
	_outline_color = Color(str(colors.get("outline", "#F4EFE6")))
	_depleted_fill = Color(str(colors.get("depleted_fill", "#14161A")))

	_claimed_by = 0
	_active_miners = 0
	set_process(false)
	queue_redraw()


func is_harvestable() -> bool:
	return yield_remaining > 0


func get_claimed_by() -> int:
	return _claimed_by


func claim(worker_id: int) -> void:
	if _claimed_by == 0:
		_claimed_by = worker_id


func release_claim(worker_id: int) -> void:
	if _claimed_by == worker_id:
		_claimed_by = 0


func set_mining(active: bool) -> void:
	_active_miners = maxi(0, _active_miners + (1 if active else -1))
	set_process(_active_miners > 0)
	queue_redraw()


func harvest(amount: int) -> int:
	if yield_remaining <= 0:
		return 0
	var taken: int = mini(yield_remaining, maxi(0, amount))
	yield_remaining -= taken
	if yield_remaining <= 0:
		_claimed_by = 0
		_active_miners = 0
		set_process(false)
		if obstacle_id >= 0:
			TerrainPhysics.set_alive(obstacle_id, false)
	queue_redraw()
	return taken


func serialize_yield() -> int:
	return yield_remaining


func restore_yield(value: int) -> void:
	yield_remaining = clampi(value, 0, max_yield)
	_claimed_by = 0
	_active_miners = 0
	set_process(false)
	if obstacle_id >= 0:
		TerrainPhysics.set_alive(obstacle_id, yield_remaining > 0)
	queue_redraw()


func _process(delta: float) -> void:
	_shake_time += delta * 28.0
	queue_redraw()


func _draw() -> void:
	var shake: float = sin(_shake_time) * 2.2 if _active_miners > 0 else 0.0

	if yield_remaining <= 0:
		_draw_depleted_pit()
		return

	var sid: String = "coal_vein" if node_type == "coal" else "ore_vein"
	var has_png: bool = SpriteAtlasHelper.has_sprite(sid)

	# Ground shadow
	var shadow := PackedVector2Array([
		Vector2(0.0, -18.0 if has_png else -16.0),
		Vector2(50.0 if has_png else 44.0, 2.0),
		Vector2(0.0, 25.0 if has_png else 22.0),
		Vector2(-50.0 if has_png else -44.0, 2.0),
	])
	var shadow_col: Color = Color(_shadow_color.r, _shadow_color.g, _shadow_color.b, 0.24) if has_png else _shadow_color
	draw_colored_polygon(shadow, shadow_col)

	if not (has_png and SpriteAtlasHelper.draw_sprite(self, sid, Vector2(shake, 0.0), 1.0)):
		if node_type == "coal":
			_draw_coal_seam(shake)
		else:
			_draw_ore_vein(shake)

	# Subtle depletion progress pips beneath rim when partially mined
	if yield_remaining < max_yield:
		var frac: float = clampf(float(yield_remaining) / float(max_yield), 0.0, 1.0)
		var bar_w: float = 42.0
		var bar_pos := Vector2(-bar_w * 0.5, 16.0)
		draw_rect(Rect2(bar_pos, Vector2(bar_w, 5.0)), Color("#141518", 0.9))
		draw_rect(Rect2(bar_pos + Vector2(1.0, 1.0), Vector2((bar_w - 2.0) * frac, 3.0)), _vein_accent)


func _draw_coal_seam(shake: float) -> void:
	var s := Vector2(shake, 0.0)
	var mound := PackedVector2Array([
		Vector2(-34.0, 6.0),
		Vector2(-24.0, -24.0) + s * 0.6,
		Vector2(-4.0, -36.0) + s,
		Vector2(20.0, -26.0) + s * 0.7,
		Vector2(36.0, 4.0),
		Vector2(10.0, 14.0),
		Vector2(-18.0, 13.0),
	])
	draw_colored_polygon(mound, _base_fill)

	var facet := PackedVector2Array([
		Vector2(-18.0, 8.0),
		Vector2(-10.0, -22.0) + s * 0.8,
		Vector2(12.0, -18.0) + s * 0.6,
		Vector2(24.0, 4.0),
	])
	draw_colored_polygon(facet, _rock_mid)
	draw_polyline(_close_poly(mound), Color(_outline_color, 0.72), 1.8, true)

	# Glowing ember-coal seam fissures
	draw_line(Vector2(-16.0, -6.0) + s * 0.5, Vector2(0.0, -26.0) + s, _vein_accent, 3.0, true)
	draw_line(Vector2(0.0, -26.0) + s, Vector2(16.0, -10.0) + s * 0.6, _vein_accent, 2.5, true)
	draw_line(Vector2(-6.0, 4.0) + s * 0.3, Vector2(12.0, -4.0) + s * 0.4, Color(_vein_accent, 0.85), 2.5, true)
	draw_circle(Vector2(-4.0, -16.0) + s * 0.7, 3.8, _vein_accent)


func _draw_ore_vein(shake: float) -> void:
	var s := Vector2(shake, 0.0)
	var base := PackedVector2Array([
		Vector2(-36.0, 6.0),
		Vector2(-26.0, -18.0) + s * 0.5,
		Vector2(26.0, -16.0) + s * 0.5,
		Vector2(36.0, 6.0),
		Vector2(0.0, 16.0),
	])
	draw_colored_polygon(base, _base_fill)

	# Angular metallic iron spires
	var spire_l := PackedVector2Array([
		Vector2(-26.0, 2.0),
		Vector2(-18.0, -44.0) + s,
		Vector2(-2.0, -20.0) + s * 0.6,
		Vector2(-4.0, 8.0),
	])
	var spire_r := PackedVector2Array([
		Vector2(-2.0, 8.0),
		Vector2(8.0, -52.0) + s,
		Vector2(26.0, -24.0) + s * 0.7,
		Vector2(22.0, 6.0),
	])
	draw_colored_polygon(spire_l, _rock_mid)
	draw_colored_polygon(spire_r, _vein_accent)

	draw_polyline(_close_poly(spire_l), Color(_outline_color, 0.85), 1.8, true)
	draw_polyline(_close_poly(spire_r), _outline_color, 2.0, true)
	# Muted rose-gold mineral bands across iron spires
	draw_line(Vector2(-18.0, -22.0) + s * 0.7, Vector2(-4.0, -14.0) + s * 0.5, Color("#C88A6B"), 3.0, true)
	draw_line(Vector2(2.0, -26.0) + s * 0.7, Vector2(20.0, -18.0) + s * 0.6, Color("#C88A6B"), 3.0, true)


func _draw_depleted_pit() -> void:
	var pit := PackedVector2Array([
		Vector2(0.0, -10.0),
		Vector2(24.0, 0.0),
		Vector2(0.0, 10.0),
		Vector2(-24.0, 0.0),
	])
	draw_colored_polygon(pit, _depleted_fill)
	draw_polyline(_close_poly(pit), Color(_outline_color, 0.22), 1.2, true)


func _close_poly(pts: PackedVector2Array) -> PackedVector2Array:
	var closed := PackedVector2Array(pts)
	if not pts.is_empty():
		closed.append(pts[0])
	return closed
