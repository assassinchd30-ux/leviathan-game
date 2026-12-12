class_name DeckCivilian
extends Node2D

var profession: String = "carrier" # "blacksmith", "baker", "carrier"
var move_speed: float = 92.0
var repair_hp_per_sec: float = 12.0

var _target_local: Vector2 = Vector2.ZERO
var _repair_target: DeckBuilding = null
var _walk_phase: float = 0.0
var _work_timer: float = 0.0
var _facing: float = 1.0
var _is_working: bool = false
var _is_carrying: bool = false
var _spark_phase: float = 0.0


func setup(prof: String, start_local: Vector2, speed: float = 92.0, repair_rate: float = 12.0) -> void:
	profession = prof
	position = start_local
	_target_local = start_local
	move_speed = maxf(40.0, speed)
	repair_hp_per_sec = maxf(4.0, repair_rate)
	_walk_phase = randf_range(0.0, TAU)
	queue_redraw()


func tick_civilian(delta: float, buildings: Array[DeckBuilding], deck_center_local: Vector2) -> void:
	_spark_phase = fmod(_spark_phase + delta * 9.0, TAU)

	# 1. Priority: hammer repairs on any damaged or smoking-rubble deck building!
	if _repair_target == null or not is_instance_valid(_repair_target) or (not _repair_target.is_disabled and _repair_target.current_hp >= _repair_target.max_hp):
		_repair_target = _find_damaged_building(buildings)
		if _repair_target != null and is_instance_valid(_repair_target):
			_target_local = _repair_target.position + Vector2(randf_range(-28.0, 28.0), randf_range(12.0, 28.0))
			_is_working = false
			_is_carrying = false

	var to_goal: Vector2 = _target_local - position
	var dist: float = to_goal.length()

	if dist > 8.0:
		_is_working = false
		var step: Vector2 = (to_goal / dist) * minf(move_speed * delta, dist)
		position += step
		if absf(to_goal.x) > 0.5:
			_facing = 1.0 if to_goal.x >= 0.0 else -1.0
		_walk_phase = fmod(_walk_phase + delta * 10.5, TAU)
		queue_redraw()
		return

	# Arrived at destination
	if _repair_target != null and is_instance_valid(_repair_target):
		_is_working = true
		if _repair_target.is_disabled:
			# Accelerate rubble rebuild timer visibly with hammer sparks
			_repair_target._repair_timer = maxf(0.0, _repair_target._repair_timer - delta * 2.2)
			if randf() < delta * 2.2:
				AudioManager.play_sfx("civilian_hammer", 0.58)
			if _repair_target._repair_timer <= 0.0:
				_repair_target.repair_now()
				_repair_target = null
				_is_working = false
		elif _repair_target.current_hp < _repair_target.max_hp:
			_work_timer += delta * repair_hp_per_sec
			if randf() < delta * 1.8:
				AudioManager.play_sfx("civilian_hammer", 0.52)
			if _work_timer >= 2.0:
				var heal: int = int(_work_timer)
				_work_timer -= float(heal)
				_repair_target.current_hp = mini(_repair_target.max_hp, _repair_target.current_hp + heal)
				_repair_target.queue_redraw()
			if is_instance_valid(_repair_target) and _repair_target.current_hp >= _repair_target.max_hp:
				_repair_target = null
				_is_working = false
		queue_redraw()
		return

	# Normal civilian logistics patrol between Granaries, Kitchens, Smelteries & Quarters
	_work_timer -= delta
	if _work_timer <= 0.0:
		_work_timer = randf_range(1.4, 2.8)
		_is_carrying = not _is_carrying
		var dest_bldg: DeckBuilding = _pick_patrol_building(buildings)
		if dest_bldg != null and is_instance_valid(dest_bldg):
			_target_local = dest_bldg.position + Vector2(randf_range(-34.0, 34.0), randf_range(10.0, 26.0))
		else:
			_target_local = deck_center_local + Vector2(randf_range(-190.0, 190.0), randf_range(-90.0, 90.0))
	queue_redraw()


func _find_damaged_building(buildings: Array[DeckBuilding]) -> DeckBuilding:
	var best: DeckBuilding = null
	var best_d2: float = INF
	for b in buildings:
		if not is_instance_valid(b):
			continue
		if b.is_disabled or b.current_hp < b.max_hp:
			var d2: float = position.distance_squared_to(b.position)
			if d2 < best_d2:
				best_d2 = d2
				best = b
	return best


func _pick_patrol_building(buildings: Array[DeckBuilding]) -> DeckBuilding:
	var preferred: Array[DeckBuilding] = []
	var all_valid: Array[DeckBuilding] = []
	for b in buildings:
		if not is_instance_valid(b) or b.is_disabled or b.is_wall or b.is_turret:
			continue
		all_valid.append(b)
		if profession == "blacksmith" and b.building_id in ["smeltery", "heavy_armory", "sawmill"]:
			preferred.append(b)
		elif profession == "baker" and b.building_id in ["mess_kitchen", "poultry_coop", "granary_stockpile"]:
			preferred.append(b)
		elif profession == "carrier" and b.building_id in ["granary_stockpile", "crew_quarters", "deck_marketplace", "sawmill"]:
			preferred.append(b)
	var pool: Array[DeckBuilding] = preferred if not preferred.is_empty() else all_valid
	if pool.is_empty():
		return null
	return pool[randi() % pool.size()]


func _draw() -> void:
	var bob: float = absf(sin(_walk_phase)) * 2.4 if not _is_working else 0.0
	var stride: float = sin(_walk_phase) * 3.0 if not _is_working else 0.0
	var swing: float = sin(_spark_phase) * 6.0 if _is_working else 0.0
	var ink := Color("#111317")

	# Optional external PNG sprite override
	var custom_tex: Texture2D = SpriteAtlasHelper.get_sprite_texture("civilian_" + profession)
	if custom_tex == null:
		custom_tex = SpriteAtlasHelper.get_sprite_texture(SpriteAtlasHelper.resolve_variant_id("civilian", int(absf(position.x + position.y)) + profession.hash()))
	if custom_tex != null:
		draw_circle(Vector2(0.0, 2.0), 8.5, Color("#0B0C0E", 0.45))
		draw_texture_rect(custom_tex, Rect2(-15.0, -32.0 - bob, 30.0, 34.0), false)
		return

	# Ground shadow
	draw_circle(Vector2(0.0, 2.0), 8.5, Color("#0B0C0E", 0.45))

	# Distinct weathered dieselpunk coat & apron colors per trade
	var coat := Color("#393F48")
	var apron := Color("#6E4A36")
	var accent := Color("#C88A6B")
	if profession == "blacksmith":
		coat = Color("#342A27")
		apron = Color("#5A3628")
		accent = Color("#E87A35")
	elif profession == "baker":
		coat = Color("#4B443B")
		apron = Color("#C4B79F")
		accent = Color("#C88A6B")
	else:
		coat = Color("#313B38")
		apron = Color("#5A4A3A")
		accent = Color("#C88A6B")

	# Heavy work boots
	draw_circle(Vector2(-3.5 + stride, -2.0), 2.8, Color("#201D1A"))
	draw_circle(Vector2(3.5 - stride, -2.0), 2.8, Color("#201D1A"))

	# Tapered trenchcoat body with ink outline
	var torso := PackedVector2Array([
		Vector2(-6.5, -4.0 - bob),
		Vector2(6.5, -4.0 - bob),
		Vector2(5.2, -18.5 - bob),
		Vector2(-5.2, -18.5 - bob),
	])
	draw_colored_polygon(torso, coat)
	draw_polyline(PackedVector2Array([torso[0], torso[1], torso[2], torso[3], torso[0]]), ink, 1.8, true)

	# Trade apron & brass belt
	draw_rect(Rect2(-3.8, -14.5 - bob, 7.6, 10.0), apron)
	draw_line(Vector2(-5.5, -10.0 - bob), Vector2(5.5, -10.0 - bob), accent, 1.8)

	# Shoulder pack
	draw_rect(Rect2(-_facing * 7.0 - 2.5, -17.5 - bob, 5.0, 9.0), Color("#4A392B"))
	draw_rect(Rect2(-_facing * 7.0 - 2.5, -17.5 - bob, 5.0, 9.0), ink, false, 1.2)

	# Head + brass cap/goggles (no plain white circle!)
	var head_pos := Vector2(0.0, -23.0 - bob)
	draw_circle(head_pos, 4.6, Color("#D8B899"))
	draw_arc(head_pos, 4.6, 0.0, TAU, 12, ink, 1.5, true)
	if profession == "baker":
		draw_rect(Rect2(-5.2, -28.0 - bob, 10.4, 4.2), Color("#CFC4AE"))
		draw_rect(Rect2(-5.2, -28.0 - bob, 10.4, 4.2), ink, false, 1.3)
	elif profession == "blacksmith":
		draw_rect(Rect2(-5.4, -27.5 - bob, 10.8, 3.8), Color("#2B2F36"))
		draw_rect(Rect2(-5.4, -27.5 - bob, 10.8, 3.8), ink, false, 1.3)
		draw_rect(Rect2(_facing * 1.0 - 2.2, -24.0 - bob, 4.4, 2.2), Color("#FF9E44"))
	else:
		draw_rect(Rect2(-5.4, -27.2 - bob, 10.8, 3.2), accent)
		draw_rect(Rect2(-5.4, -27.2 - bob, 10.8, 3.2), ink, false, 1.2)
		draw_circle(Vector2(_facing * 2.2, -23.2 - bob), 1.6, Color("#60D8FF"))

	# Hammering repair sparks when fixing damaged/wrecked buildings
	if _is_working:
		var tool_tip := Vector2(_facing * 12.0, -14.0 + swing)
		draw_line(Vector2(_facing * 4.0, -14.0), tool_tip, Color("#B8ACA0"), 2.2)
		draw_rect(Rect2(tool_tip.x - 3.5, tool_tip.y - 3.0, 7.0, 4.5), accent)
		draw_rect(Rect2(tool_tip.x - 3.5, tool_tip.y - 3.0, 7.0, 4.5), ink, false, 1.1)
		if sin(_spark_phase * 2.0) > 0.25:
			if not SpriteAtlasHelper.draw_sprite(self, "vfx_sparks", tool_tip + Vector2(_facing * 4.0, -3.0), 0.48):
				draw_circle(tool_tip + Vector2(_facing * 3.0, -2.0), 3.0, Color("#FFE29A"))
				draw_circle(tool_tip + Vector2(_facing * 6.0, -5.0), 2.0, Color("#FF7A28"))
	elif _is_carrying:
		var cargo_pos := Vector2(_facing * 8.0, -14.0 - bob)
		if not SpriteAtlasHelper.draw_sprite(self, "supply_crate", cargo_pos, 0.36):
			var cargo_col: Color = Color("#7C8A9C") if profession == "blacksmith" else (Color("#CFA86E") if profession == "baker" else Color("#B37652"))
			draw_rect(Rect2(cargo_pos.x - 4.5, cargo_pos.y - 4.0, 9.0, 7.5), cargo_col)
			draw_rect(Rect2(cargo_pos.x - 4.5, cargo_pos.y - 4.0, 9.0, 7.5), ink, false, 1.3)

