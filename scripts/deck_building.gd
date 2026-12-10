class_name DeckBuilding
extends Node2D

signal production_completed(building: DeckBuilding)

var building_id: String = "sawmill"
var display_name: String = "Sawmill"
var origin_tile: Vector2i = Vector2i.ZERO
var footprint: Vector2i = Vector2i(2, 2)
var lumber_cost: int = 20
var planks_cost: int = 0
var weight_tons: float = 12.0
var input_lumber: int = 0
var input_eggs: int = 0
var input_forage: int = 0
var output_planks: int = 0
var output_eggs: int = 0
var output_rations: int = 0
var cycle_duration_sec: float = 3.5

var is_producing: bool = false

var _tile_width: float = 128.0
var _tile_height: float = 64.0
var _cycle_elapsed: float = 0.0
var _anim_phase: float = 0.0

var _roof_color: Color = Color("#2A2E37")
var _wall_left: Color = Color("#1E2229")
var _wall_right: Color = Color("#171A20")
var _outline_color: Color = Color("#F4EFE6")
var _accent_color: Color = Color("#C88A6B")
var _saw_blade_color: Color = Color("#F4EFE6")
var _progress_bg: Color = Color("#141518")
var _progress_fill: Color = Color("#C88A6B")


func setup(
	id: String,
	origin: Vector2i,
	cfg: Dictionary,
	tile_w: float,
	tile_h: float
) -> void:
	building_id = id
	origin_tile = origin
	_tile_width = tile_w
	_tile_height = tile_h

	display_name = str(cfg.get("display_name", id.capitalize()))
	footprint = Vector2i(
		maxi(1, int(cfg.get("footprint_x", 2))),
		maxi(1, int(cfg.get("footprint_y", 2)))
	)
	lumber_cost = maxi(0, int(cfg.get("lumber_cost", 15)))
	planks_cost = maxi(0, int(cfg.get("planks_cost", 0)))
	weight_tons = maxf(0.0, float(cfg.get("weight_tons", 10.0)))
	input_lumber = maxi(0, int(cfg.get("input_lumber", 0)))
	input_eggs = maxi(0, int(cfg.get("input_eggs", 0)))
	input_forage = maxi(0, int(cfg.get("input_forage", 0)))
	output_planks = maxi(0, int(cfg.get("output_planks", 0)))
	output_eggs = maxi(0, int(cfg.get("output_eggs", 0)))
	output_rations = maxi(0, int(cfg.get("output_rations", 0)))
	cycle_duration_sec = maxf(0.4, float(cfg.get("cycle_duration_sec", 3.5)))

	var colors_raw: Variant = cfg.get("colors", {})
	var colors: Dictionary = colors_raw if colors_raw is Dictionary else {}
	_roof_color = Color(str(colors.get("roof", "#2A2E37")))
	_wall_left = Color(str(colors.get("wall_left", "#1E2229")))
	_wall_right = Color(str(colors.get("wall_right", "#171A20")))
	_outline_color = Color(str(colors.get("outline", "#F4EFE6")))
	_accent_color = Color(str(colors.get("accent", "#C88A6B")))
	_saw_blade_color = Color(str(colors.get("saw_blade", "#F4EFE6")))
	_progress_bg = Color(str(colors.get("progress_bg", "#141518")))
	_progress_fill = Color(str(colors.get("progress_fill", "#C88A6B")))

	set_process(false)
	queue_redraw()


func get_occupied_tiles() -> Array[Vector2i]:
	var tiles: Array[Vector2i] = []
	for dy in range(footprint.y):
		for dx in range(footprint.x):
			tiles.append(origin_tile + Vector2i(dx, dy))
	return tiles


func start_cycle() -> void:
	if is_producing:
		return
	is_producing = true
	_cycle_elapsed = 0.0
	if building_id == "sawmill":
		AudioManager.play_sfx("sawmill_buzz")
	set_process(true)
	queue_redraw()


func serialize_state() -> Dictionary:
	return {
		"building_id": building_id,
		"origin": [origin_tile.x, origin_tile.y],
		"is_producing": is_producing,
		"cycle_elapsed": _cycle_elapsed,
	}


func restore_production_state(producing: bool, elapsed: float) -> void:
	is_producing = producing
	_cycle_elapsed = clampf(elapsed, 0.0, cycle_duration_sec) if is_producing else 0.0
	set_process(is_producing)
	queue_redraw()


func _process(delta: float) -> void:
	if not is_producing:
		set_process(false)
		return

	_cycle_elapsed += delta
	_anim_phase = fmod(_anim_phase + delta * 8.5, TAU)
	queue_redraw()

	if _cycle_elapsed >= cycle_duration_sec:
		is_producing = false
		_cycle_elapsed = 0.0
		set_process(false)
		queue_redraw()
		production_completed.emit(self)


func _draw() -> void:
	var span: float = float(footprint.x + footprint.y) * 0.25
	var base_hw: float = span * _tile_width - 18.0
	var base_hh: float = span * _tile_height - 9.0
	var wall_h: float = 42.0 if building_id == "poultry_coop" else 50.0

	var b_top := Vector2(0.0, -base_hh)
	var b_right := Vector2(base_hw, 0.0)
	var b_bottom := Vector2(0.0, base_hh)
	var b_left := Vector2(-base_hw, 0.0)
	var lift := Vector2(0.0, -wall_h)

	var r_top: Vector2 = b_top + lift
	var r_right: Vector2 = b_right + lift
	var r_bottom: Vector2 = b_bottom + lift
	var r_left: Vector2 = b_left + lift

	# Foundation shadow
	var pad := PackedVector2Array([
		Vector2(0.0, -base_hh - 4.0),
		Vector2(base_hw + 8.0, 0.0),
		Vector2(0.0, base_hh + 4.0),
		Vector2(-base_hw - 8.0, 0.0),
	])
	draw_colored_polygon(pad, Color("#0B0C0E", 0.5))

	# Base walls & roof
	draw_colored_polygon(PackedVector2Array([b_left, b_bottom, r_bottom, r_left]), _wall_left)
	draw_colored_polygon(PackedVector2Array([b_bottom, b_right, r_right, r_bottom]), _wall_right)
	draw_colored_polygon(PackedVector2Array([r_top, r_right, r_bottom, r_left]), _roof_color)

	var mid_lift := Vector2(0.0, -wall_h * 0.45)
	draw_line(b_left + mid_lift, b_bottom + mid_lift, Color(_accent_color, 0.5), 2.0, true)
	draw_line(b_bottom + mid_lift, b_right + mid_lift, Color(_accent_color, 0.5), 2.0, true)

	draw_polyline(PackedVector2Array([r_top, r_right, r_bottom, r_left, r_top]), _outline_color, 2.0, true)
	draw_polyline(PackedVector2Array([b_left, b_bottom, b_right]), Color(_outline_color, 0.85), 2.0, true)
	draw_line(b_left, r_left, Color(_outline_color, 0.85), 2.0, true)
	draw_line(b_bottom, r_bottom, Color(_outline_color, 0.85), 2.0, true)
	draw_line(b_right, r_right, Color(_outline_color, 0.85), 2.0, true)

	if building_id == "sawmill":
		_draw_sawmill_details(r_top, r_right, r_bottom, r_left, wall_h)
	elif building_id == "poultry_coop":
		_draw_coop_details(r_top, r_right, r_bottom, r_left, b_bottom, wall_h)
	elif building_id == "mess_kitchen":
		_draw_kitchen_details(r_top, r_right, r_bottom, r_left, b_bottom, b_right, wall_h)

	# Production cycle progress bar above building roof
	var bar_w: float = 76.0
	var bar_h: float = 9.0
	var bar_pos := Vector2(-bar_w * 0.5, -wall_h - base_hh - 16.0)
	draw_rect(Rect2(bar_pos, Vector2(bar_w, bar_h)), Color(_progress_bg, 0.92))
	if is_producing:
		var frac: float = clampf(_cycle_elapsed / cycle_duration_sec, 0.0, 1.0)
		if frac > 0.01:
			draw_rect(
				Rect2(bar_pos + Vector2(1.0, 1.0), Vector2((bar_w - 2.0) * frac, bar_h - 2.0)),
				_progress_fill
			)
	draw_rect(
		Rect2(bar_pos, Vector2(bar_w, bar_h)),
		Color(_outline_color, 0.85 if is_producing else 0.35),
		false,
		1.0
	)


func _draw_sawmill_details(r_top: Vector2, r_right: Vector2, r_bottom: Vector2, r_left: Vector2, wall_h: float) -> void:
	draw_line(r_top.lerp(r_left, 0.5), r_right.lerp(r_bottom, 0.5), _accent_color, 3.0, true)

	var stack_base: Vector2 = r_top.lerp(r_left, 0.35) + Vector2(12.0, 12.0)
	var stack_rect := Rect2(stack_base.x - 8.0, stack_base.y - 24.0, 16.0, 24.0)
	draw_rect(stack_rect, _wall_right)
	draw_rect(stack_rect, _outline_color, false, 1.5)
	draw_line(
		Vector2(stack_base.x - 9.0, stack_base.y - 20.0),
		Vector2(stack_base.x + 9.0, stack_base.y - 20.0),
		_accent_color,
		3.0,
		true
	)

	var saw_center := Vector2(8.0, -wall_h)
	var saw_r: float = 15.0
	draw_circle(saw_center, saw_r, Color("#141518", 0.85))
	draw_arc(saw_center, saw_r, 0.0, TAU, 20, _saw_blade_color if is_producing else Color(_saw_blade_color, 0.4), 2.0, true)
	for i in range(4):
		var a: float = _anim_phase + float(i) * (PI * 0.5)
		var spoke := Vector2(cos(a), sin(a)) * (saw_r - 2.0)
		draw_line(saw_center - spoke, saw_center + spoke, _accent_color if is_producing else Color(_accent_color, 0.45), 2.0, true)
	draw_circle(saw_center, 3.5, _accent_color)


func _draw_coop_details(r_top: Vector2, r_right: Vector2, r_bottom: Vector2, r_left: Vector2, b_bottom: Vector2, wall_h: float) -> void:
	# Slatted coop roof ribs & warm lantern badge
	for frac in [0.25, 0.5, 0.75]:
		draw_line(r_top.lerp(r_right, frac), r_left.lerp(r_bottom, frac), Color(_accent_color, 0.45), 2.0, true)

	# Egg nest emblem on roof center
	var nest_c := Vector2(0.0, -wall_h)
	draw_circle(nest_c, 13.0, Color("#141518", 0.85))
	draw_arc(nest_c, 13.0, 0.0, TAU, 18, _accent_color, 2.0, true)
	draw_circle(nest_c + Vector2(-4.0, 1.0), 4.0, _outline_color)
	draw_circle(nest_c + Vector2(4.0, 2.0), 4.0, _outline_color)
	draw_circle(nest_c + Vector2(0.0, -4.0), 3.8, _outline_color)

	# Two tiny pecking placeholder hens in front of coop door
	var peck1: float = absf(sin(_anim_phase)) * 3.0 if is_producing else 0.0
	var peck2: float = absf(cos(_anim_phase * 0.8)) * 3.0 if is_producing else 0.0
	var hen1: Vector2 = b_bottom + Vector2(-24.0, -14.0)
	var hen2: Vector2 = b_bottom + Vector2(22.0, -16.0)
	draw_circle(hen1 + Vector2(0.0, peck1), 4.8, _outline_color)
	draw_circle(hen1 + Vector2(4.5, -2.0 + peck1), 2.4, _accent_color)
	draw_circle(hen2 + Vector2(0.0, peck2), 4.8, _outline_color)
	draw_circle(hen2 + Vector2(-4.5, -2.0 + peck2), 2.4, _accent_color)


func _draw_kitchen_details(
	r_top: Vector2,
	r_right: Vector2,
	r_bottom: Vector2,
	r_left: Vector2,
	b_bottom: Vector2,
	b_right: Vector2,
	wall_h: float
) -> void:
	# Kitchen roof trim & copper stove chimney
	draw_line(r_top.lerp(r_right, 0.5), r_left.lerp(r_bottom, 0.5), _accent_color, 3.0, true)

	var chim_base: Vector2 = r_top.lerp(r_right, 0.35) + Vector2(-8.0, 10.0)
	var chim_rect := Rect2(chim_base.x - 10.0, chim_base.y - 30.0, 20.0, 30.0)
	draw_rect(chim_rect, _wall_right)
	draw_rect(chim_rect, _outline_color, false, 1.8)
	draw_line(Vector2(chim_base.x - 12.0, chim_base.y - 26.0), Vector2(chim_base.x + 12.0, chim_base.y - 26.0), _accent_color, 3.5, true)

	# Rising warm ivory steam wisps when cooking hot Rations
	if is_producing:
		for i in range(3):
			var phase: float = fmod(_anim_phase / TAU + float(i) * 0.33, 1.0)
			var puff_pos: Vector2 = chim_base + Vector2(sin(phase * TAU) * 6.0, -34.0 - phase * 26.0)
			var puff_r: float = lerpf(4.0, 9.0, phase)
			draw_circle(puff_pos, puff_r, Color(_outline_color, (1.0 - phase) * 0.55))

	# Glowing hearth stove arch on the front-right wall
	var hearth_pos: Vector2 = b_bottom.lerp(b_right, 0.5) + Vector2(0.0, -18.0)
	var glow_col: Color = _accent_color if is_producing else Color(_accent_color, 0.35)
	draw_circle(hearth_pos, 11.0, Color(glow_col, 0.45))
	draw_rect(Rect2(hearth_pos.x - 8.0, hearth_pos.y - 8.0, 16.0, 14.0), glow_col)
	draw_rect(Rect2(hearth_pos.x - 8.0, hearth_pos.y - 8.0, 16.0, 14.0), _outline_color, false, 1.5)

	# Hot cauldron emblem on roof center
	var pot_c := Vector2(-10.0, -wall_h + 2.0)
	draw_circle(pot_c, 12.0, Color("#141518", 0.85))
	draw_arc(pot_c, 12.0, 0.0, TAU, 18, _accent_color, 2.2, true)
	draw_circle(pot_c, 5.0, glow_col)
