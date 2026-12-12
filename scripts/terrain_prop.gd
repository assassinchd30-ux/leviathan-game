class_name TerrainProp
extends Node2D
## A single Y-sorted terrain object (pine tree, boulder or cliff). Origin = ground footprint centre
## (trunk base for trees) so units sort correctly in front of / behind it in isometric space.
## PNG sprites from res://assets/sprites/ (see data/sprite_manifest.json) override the vector art.

var kind: String = "tree"  # tree | rock | cliff
var state: String = "alive"  # alive | stump | rubble
var obstacle_id: int = -1
var hp: float = 1.0
var max_hp: float = 1.0

var _scale_f: float = 1.0
var _variant_seed: int = 0
var _vis_rx: float = 60.0
var _vis_ry: float = 30.0
var _foot_rx: float = 50.0
var _top_h: float = 20.0
var _base_poly: PackedVector2Array = PackedVector2Array()
var _rubble_bits: Array[Dictionary] = []

var _fill: Color = Color("#222823")
var _outline: Color = Color("#1D1712")
var _shadow_color: Color = Color("#0E1012", 0.55)
var _trunk_color: Color = Color("#2B241E")
var _canopy_dark: Color = Color("#1D2A22")
var _canopy_mid: Color = Color("#25362B")
var _canopy_edge: Color = Color("#334739")
var _rim_color: Color = Color("#F4EFE6", 0.12)
var _stump_fill: Color = Color("#3A2F26")
var _stump_ring: Color = Color("#C88A6B")

var _chop_count: int = 0
var _shake_time: float = 0.0
var _flash: float = 0.0


func _ready() -> void:
	set_process(false)


var _tree_sprite_id: String = "pine_tree"
var _custom_sprite_id: String = ""
var _custom_kind: String = ""
var _custom_hp: float = 100.0
var _custom_max_hp: float = 100.0


func setup_custom_prop(sprite_id: String, scale_f: float, prop_kind: String, variant_seed: int, hp_val: float = 100.0) -> void:
	kind = "custom"
	state = "alive"
	_scale_f = scale_f
	_variant_seed = variant_seed
	_custom_sprite_id = sprite_id
	_custom_kind = prop_kind
	_custom_hp = hp_val
	_custom_max_hp = maxf(1.0, hp_val)
	queue_redraw()


func setup_tree(scale_f: float, colors: Dictionary, harvest_colors: Dictionary, variant_seed: int, tree_sprite_id: String = "pine_tree") -> void:
	kind = "tree"
	state = "alive"
	_scale_f = scale_f
	_variant_seed = variant_seed
	_tree_sprite_id = tree_sprite_id if tree_sprite_id != "" else "pine_tree"
	_shadow_color = Color(str(colors.get("tree_shadow", "#0E1012")), 0.55)
	_trunk_color = Color(str(colors.get("tree_trunk", "#2B241E")))
	_canopy_dark = Color(str(colors.get("tree_canopy_dark", "#1D2A22")))
	_canopy_mid = Color(str(colors.get("tree_canopy_mid", "#25362B")))
	_canopy_edge = Color(str(colors.get("tree_canopy_edge", "#334739")))
	var rim_alpha: float = clampf(float(colors.get("tree_rim_alpha", 0.12)), 0.0, 1.0)
	_rim_color = Color(str(colors.get("tree_rim", "#F4EFE6")), rim_alpha)
	_stump_fill = Color(str(harvest_colors.get("stump_fill", "#3A2F26")))
	_stump_ring = Color(str(harvest_colors.get("stump_ring", "#C88A6B")))
	queue_redraw()


func setup_bush(scale_f: float, colors: Dictionary, variant_seed: int) -> void:
	kind = "bush"
	state = "alive"
	_scale_f = scale_f
	_variant_seed = variant_seed
	_canopy_mid = Color(str(colors.get("tree_canopy_mid", "#25362B")))
	_canopy_edge = Color(str(colors.get("tree_canopy_edge", "#334739")))
	queue_redraw()


func setup_rock(
	rock_kind: String,
	foot_rx: float,
	vis_rx: float,
	vis_ry: float,
	fill: Color,
	outline: Color,
	top_h: float,
	hp_value: float,
	variant_seed: int
) -> void:
	kind = rock_kind
	state = "alive"
	_foot_rx = foot_rx
	_vis_rx = vis_rx
	_vis_ry = vis_ry
	_fill = fill
	_outline = outline
	_top_h = top_h
	max_hp = maxf(1.0, hp_value)
	hp = max_hp
	_variant_seed = variant_seed
	_base_poly = PackedVector2Array([
		Vector2(0.0, -vis_ry),
		Vector2(vis_rx * 0.72, -vis_ry * 0.42),
		Vector2(vis_rx, 0.0),
		Vector2(vis_rx * 0.65, vis_ry * 0.58),
		Vector2(0.0, vis_ry),
		Vector2(-vis_rx * 0.75, vis_ry * 0.46),
		Vector2(-vis_rx, 0.0),
		Vector2(-vis_rx * 0.64, -vis_ry * 0.5),
	])
	var rng := RandomNumberGenerator.new()
	rng.seed = variant_seed + 17
	_rubble_bits.clear()
	for _i in range(7):
		_rubble_bits.append({
			"pos": Vector2(rng.randf_range(-0.7, 0.7) * vis_rx, rng.randf_range(-0.5, 0.5) * vis_ry),
			"r": rng.randf_range(0.07, 0.17) * vis_rx,
		})
	queue_redraw()


func set_state(new_state: String) -> void:
	if state == new_state:
		return
	state = new_state
	_chop_count = 0
	set_process(_flash > 0.0)
	queue_redraw()


func set_hp(value: float) -> void:
	var prev_ratio: float = hp / max_hp
	hp = clampf(value, 0.0, max_hp)
	if absf(hp / max_hp - prev_ratio) > 0.001:
		queue_redraw()


func flash_hit() -> void:
	_flash = 0.18
	set_process(true)
	queue_redraw()


func set_chopping(active: bool) -> void:
	_chop_count = maxi(0, _chop_count + (1 if active else -1))
	set_process(_chop_count > 0 or _flash > 0.0)
	queue_redraw()


func _process(delta: float) -> void:
	if _chop_count > 0:
		_shake_time += delta * 26.0
	if _flash > 0.0:
		_flash = maxf(0.0, _flash - delta)
	if _chop_count <= 0 and _flash <= 0.0:
		set_process(false)
	queue_redraw()


func _draw() -> void:
	match kind:
		"tree":
			_draw_tree_prop()
		"bush":
			_draw_bush_prop()
		"custom":
			_draw_custom_prop()
		_:
			_draw_rock_prop()


func _draw_custom_prop() -> void:
	if _custom_sprite_id == "":
		return
	var s: float = _scale_f
	var tint: Color = Color.WHITE
	if state == "triggered" or state == "rubble" or state == "flat":
		tint = Color(0.58, 0.58, 0.58, 0.68)
	if _flash > 0.0:
		tint = Color("#FFE4C4")
	var shadow_rx: float = 24.0 * s
	var shadow_ry: float = 10.0 * s
	draw_colored_polygon(_ellipse_points(Vector2(2.0, 2.0) * s, shadow_rx, shadow_ry, 10), Color("#0D1014", 0.34))
	if not SpriteAtlasHelper.draw_sprite(self, _custom_sprite_id, Vector2.ZERO, s, tint, _variant_seed):
		draw_colored_polygon(_ellipse_points(Vector2.ZERO, 18.0 * s, 9.0 * s, 10), Color("#4E4235", 0.8))


# ---------------------------------------------------------------- bushes

func _draw_bush_prop() -> void:
	var s: float = _scale_f
	if state == "flat":
		if SpriteAtlasHelper.draw_sprite(self, "bush_flat", Vector2.ZERO, s, Color.WHITE, _variant_seed):
			return
		var flat_pts: PackedVector2Array = _ellipse_points(Vector2.ZERO, 21.0 * s, 7.0 * s, 10)
		draw_colored_polygon(flat_pts, _canopy_mid.darkened(0.4))
		draw_line(Vector2(-12.0, 0.0) * s, Vector2(10.0, -2.0) * s, _canopy_edge.darkened(0.3), 1.6, true)
		draw_line(Vector2(-4.0, 3.0) * s, Vector2(14.0, 2.0) * s, _canopy_edge.darkened(0.3), 1.4, true)
		return

	if SpriteAtlasHelper.draw_sprite(self, "bush", Vector2.ZERO, s, Color.WHITE, _variant_seed):
		return
	draw_colored_polygon(_ellipse_points(Vector2(4.0, 3.0) * s, 22.0 * s, 8.0 * s, 10), Color("#0E1012", 0.35))
	var ink := Color("#121512", 0.8)
	var blobs: Array[Vector3] = [Vector3(-9.0, -5.0, 11.0), Vector3(8.0, -6.0, 12.0), Vector3(0.0, -12.0, 11.0)]
	for bl in blobs:
		var bc := Vector2(bl.x, bl.y) * s
		var br: float = bl.z * s
		var pts: PackedVector2Array = _ellipse_points(bc, br, br * 0.8, 9)
		draw_colored_polygon(pts, _canopy_mid)
		draw_colored_polygon(_ellipse_points(bc + Vector2(-2.0, -2.0) * s, br * 0.6, br * 0.45, 8), _canopy_edge)
		var ring := PackedVector2Array(pts)
		ring.append(pts[0])
		draw_polyline(ring, ink, 1.4, true)


# ---------------------------------------------------------------- trees

func _draw_tree_prop() -> void:
	var s: float = _scale_f
	var alive: bool = state == "alive"
	var shadow_rx: float = (34.0 if alive else 15.0) * s
	var shadow_ry: float = (17.0 if alive else 8.0) * s
	draw_colored_polygon(_ellipse_points(Vector2(6.0 * s, 4.0 * s), shadow_rx, shadow_ry, 12), _shadow_color)
	if alive:
		var sway: float = sin(_shake_time) * 3.0 if _chop_count > 0 else 0.0
		var t_tint: Color = Color("#FFE9D0") if _flash > 0.0 else Color.WHITE
		if not SpriteAtlasHelper.draw_sprite(self, _tree_sprite_id, Vector2(sway * 0.4, 0.0), s, t_tint, _variant_seed):
			_draw_conifer(s, sway)
	else:
		if not SpriteAtlasHelper.draw_sprite(self, "tree_stump", Vector2.ZERO, s, Color.WHITE, _variant_seed):
			_draw_stump(s)


func _draw_conifer(s: float, sway_x: float) -> void:
	var base := Vector2.ZERO
	var ink := Color("#121512", 0.92)
	var trunk_w: float = 11.0 * s
	var trunk_h: float = 28.0 * s
	var trunk_rect := Rect2(base.x - trunk_w * 0.5, base.y - trunk_h, trunk_w, trunk_h)
	draw_rect(trunk_rect, _trunk_color)
	draw_rect(Rect2(trunk_rect.position, Vector2(trunk_w * 0.42, trunk_h)), Color("#6A4E38"))
	draw_rect(trunk_rect, ink, false, 1.8)

	var sway := Vector2(sway_x, 0.0)
	var tiers: Array[Dictionary] = [
		{ "top_y": -74.0, "bot_y": -14.0, "w": 42.0, "col": _canopy_dark, "lit": _canopy_mid, "sw": 0.4 },
		{ "top_y": -108.0, "bot_y": -44.0, "w": 33.0, "col": _canopy_mid, "lit": _canopy_edge, "sw": 0.7 },
		{ "top_y": -136.0, "bot_y": -76.0, "w": 22.0, "col": _canopy_edge, "lit": Color("#5D8056"), "sw": 1.0 },
	]
	for tr in tiers:
		var ty: float = float(tr["top_y"]) * s
		var by: float = float(tr["bot_y"]) * s
		var hw: float = float(tr["w"]) * s
		var swv: Vector2 = sway * float(tr["sw"])
		var apex: Vector2 = base + Vector2(0.0, ty) + swv
		var bough := PackedVector2Array([
			apex,
			base + Vector2(hw * 0.58, lerpf(ty, by, 0.58)) + swv * 0.6,
			base + Vector2(hw, by - 4.0 * s) + swv * 0.35,
			base + Vector2(hw * 0.45, by + 3.0 * s) + swv * 0.25,
			base + Vector2(0.0, by - 2.0 * s) + swv * 0.2,
			base + Vector2(-hw * 0.45, by + 3.0 * s) + swv * 0.25,
			base + Vector2(-hw, by - 4.0 * s) + swv * 0.35,
			base + Vector2(-hw * 0.58, lerpf(ty, by, 0.58)) + swv * 0.6,
		])
		draw_colored_polygon(bough, tr["col"] as Color)
		var lit_facet := PackedVector2Array([apex, base + Vector2(0.0, by - 2.0 * s) + swv * 0.2, base + Vector2(-hw * 0.45, by + 3.0 * s) + swv * 0.25, base + Vector2(-hw, by - 4.0 * s) + swv * 0.35])
		draw_colored_polygon(lit_facet, tr["lit"] as Color)
		var out_pts := PackedVector2Array(bough)
		out_pts.append(bough[0])
		draw_polyline(out_pts, ink, 2.0, true)
		draw_line(apex, base + Vector2(-hw * 0.85, by - 4.0 * s) + swv * 0.35, _rim_color, 1.5, true)
	if _flash > 0.0:
		draw_circle(Vector2(0.0, -60.0 * s), 30.0 * s, Color("#FFFFFF", _flash * 1.4))


func _draw_stump(s: float) -> void:
	var rx: float = 11.0 * s
	var ry: float = 5.5 * s
	var h: float = 10.0 * s
	var bark := PackedVector2Array([
		Vector2(-rx, -h), Vector2(rx, -h), Vector2(rx * 1.15, 2.0), Vector2(-rx * 1.15, 2.0),
	])
	draw_colored_polygon(bark, _trunk_color)
	var top_pts: PackedVector2Array = _ellipse_points(Vector2(0.0, -h), rx, ry, 12)
	draw_colored_polygon(top_pts, _stump_fill)
	var top_ring := PackedVector2Array(top_pts)
	top_ring.append(top_pts[0])
	draw_polyline(top_ring, Color(_stump_ring, 0.75), 1.5, true)


# ---------------------------------------------------------------- rocks & cliffs

func _draw_rock_prop() -> void:
	if state == "rubble":
		_draw_rubble()
		return
	var sprite_id: String = "cliff" if kind == "cliff" else ("rock_large" if _foot_rx >= 60.0 else "rock_small")
	if sprite_id == "rock_large" and not SpriteAtlasHelper.has_sprite("rock_large", _variant_seed):
		sprite_id = "rock_small"
	var def: Dictionary = SpriteAtlasHelper.get_sprite_def(sprite_id)
	if not def.is_empty() and SpriteAtlasHelper.has_sprite(sprite_id, _variant_seed):
		var fp: Vector2 = def["footprint"] as Vector2
		var sc: float = _foot_rx / maxf(1.0, fp.x)
		draw_colored_polygon(_ellipse_points(Vector2(5.0, 4.0), _foot_rx * 1.12, _vis_ry * 0.92, 16), Color("#141210", 0.30))
		var tint: Color = Color("#FFFFFF", 1.0) if _flash <= 0.0 else Color("#FFE9D0")
		SpriteAtlasHelper.draw_sprite(self, sprite_id, Vector2.ZERO, sc, tint, _variant_seed)
		if kind == "rock" and hp < max_hp - 0.5:
			_draw_cracks(_top_h * 0.55)
		return

	var n: int = _base_poly.size()
	if n < 3:
		return
	var h: float = _top_h
	draw_colored_polygon(_shift_poly(_base_poly, Vector2(8.0, 6.0), 1.10), Color("#241C14", 0.36))

	var wall_col: Color = _fill.darkened(0.34)
	for i in range(n):
		var a: Vector2 = _base_poly[i]
		var b: Vector2 = _base_poly[(i + 1) % n]
		var dx: float = b.x - a.x
		if dx >= 0.0:
			continue  # not south-facing
		var normal_x: float = (b.y - a.y)
		var col: Color = wall_col.lightened(0.10) if normal_x < 0.0 else wall_col.darkened(0.12)
		var quad := PackedVector2Array([
			a + Vector2(0.0, -h), b + Vector2(0.0, -h), b, a,
		])
		draw_colored_polygon(quad, col)
		draw_line(a, b, Color(_outline, 0.9), 2.0, true)
		draw_line(a + Vector2(0.0, -h), a, Color(_outline, 0.55), 1.4, true)
		if kind == "cliff":
			var mid_a: Vector2 = a + Vector2(0.0, -h * 0.5)
			var mid_b: Vector2 = b + Vector2(0.0, -h * 0.5)
			draw_line(mid_a, mid_b, Color(_outline, 0.35), 1.4, true)

	var top: PackedVector2Array = _shift_poly(_base_poly, Vector2(0.0, -h), 1.0)
	var top_col: Color = _fill.lightened(0.14 if kind == "rock" else 0.20)
	draw_colored_polygon(top, top_col)
	var inner: PackedVector2Array = _shift_poly(_base_poly, Vector2(-_vis_rx * 0.06, -h - _vis_ry * 0.10), 0.62)
	draw_colored_polygon(inner, top_col.lightened(0.10))
	var ring := PackedVector2Array(top)
	ring.append(top[0])
	draw_polyline(ring, Color(_outline, 0.9), 2.2, true)
	# sunlit NW rim
	draw_polyline(PackedVector2Array([top[6], top[7], top[0], top[1]]), Color("#F4EFE6", 0.16), 1.6, true)
	if kind == "cliff":
		draw_line(top[7] + Vector2(6.0, 8.0), top[2] + Vector2(-8.0, 6.0), Color(_outline, 0.35), 1.6, true)
	_draw_cracks(h)
	if _flash > 0.0:
		draw_colored_polygon(top, Color("#FFFFFF", _flash * 1.6))


func _draw_cracks(h: float) -> void:
	var ratio: float = hp / maxf(1.0, max_hp)
	if kind == "cliff" or ratio >= 0.72:
		return
	var ink := Color("#120E0A", 0.85)
	var o := Vector2(0.0, -h)
	draw_polyline(PackedVector2Array([
		o + Vector2(-_vis_rx * 0.15, -_vis_ry * 0.55),
		o + Vector2(-_vis_rx * 0.02, -_vis_ry * 0.2),
		o + Vector2(_vis_rx * 0.12, -_vis_ry * 0.05),
		o + Vector2(_vis_rx * 0.05, _vis_ry * 0.35),
	]), ink, 1.8, true)
	if ratio < 0.38:
		draw_polyline(PackedVector2Array([
			o + Vector2(_vis_rx * 0.5, -_vis_ry * 0.2),
			o + Vector2(_vis_rx * 0.28, _vis_ry * 0.05),
			o + Vector2(_vis_rx * 0.34, _vis_ry * 0.38),
		]), ink, 1.8, true)
		draw_polyline(PackedVector2Array([
			o + Vector2(-_vis_rx * 0.55, 0.0),
			o + Vector2(-_vis_rx * 0.3, _vis_ry * 0.18),
			o + Vector2(-_vis_rx * 0.2, _vis_ry * 0.5),
		]), ink, 1.8, true)


func _draw_rubble() -> void:
	if SpriteAtlasHelper.draw_sprite(self, "rock_rubble", Vector2.ZERO, _foot_rx / 40.0, Color.WHITE, _variant_seed):
		return
	draw_colored_polygon(_ellipse_points(Vector2(2.0, 3.0), _vis_rx * 0.8, _vis_ry * 0.7, 14), Color("#241C14", 0.26))
	for bit in _rubble_bits:
		var p: Vector2 = bit["pos"] as Vector2
		var r: float = float(bit["r"])
		var pts: PackedVector2Array = _ellipse_points(p + Vector2(0.0, -r * 0.4), r, r * 0.62, 7)
		draw_colored_polygon(pts, _fill.lightened(0.06))
		var ring := PackedVector2Array(pts)
		ring.append(pts[0])
		draw_polyline(ring, Color(_outline, 0.8), 1.4, true)


# ---------------------------------------------------------------- helpers

func _shift_poly(poly: PackedVector2Array, offset: Vector2, scale_mul: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in poly:
		out.append(p * scale_mul + offset)
	return out


func _ellipse_points(center: Vector2, rx: float, ry: float, segments: int) -> PackedVector2Array:
	var pts := PackedVector2Array()
	pts.resize(segments)
	for i in range(segments):
		var angle: float = TAU * float(i) / float(segments)
		pts[i] = center + Vector2(cos(angle) * rx, sin(angle) * ry)
	return pts
