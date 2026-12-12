class_name EnemyWorker
extends Node2D

signal delivered_resource(worker: EnemyWorker, resource_type: String, amount: int)
signal died(worker: EnemyWorker)

enum State {
	SEEKING,
	WALKING_TO_NODE,
	GATHERING,
	RETURNING,
}

var max_hp: int = 65
var current_hp: int = 65
var is_dead: bool = false
var walk_speed: float = 128.0
var gather_duration_sec: float = 3.2
var is_under_titan_hull: bool = false

var home_world_pos: Vector2 = Vector2.ZERO
var resource_type: String = "wood"
var carry_amount: int = 8
var state: State = State.SEEKING

var _target_pos: Vector2 = Vector2.ZERO
var _gather_elapsed: float = 0.0
var _step_phase: float = 0.0
var _facing: float = -1.0
var _hit_flash: float = 0.0


func setup(p_home: Vector2, p_hp: int = 65, p_speed: float = 128.0, p_gather_sec: float = 3.2) -> void:
	home_world_pos = p_home
	global_position = p_home + Vector2(randf_range(-40.0, 40.0), randf_range(-20.0, 20.0))
	max_hp = maxi(20, p_hp)
	current_hp = max_hp
	walk_speed = maxf(60.0, p_speed)
	gather_duration_sec = maxf(1.2, p_gather_sec)
	is_dead = false
	state = State.SEEKING
	queue_redraw()


func assign_gather_target(world_pos: Vector2, res_type: String, amount: int = 8) -> void:
	_target_pos = world_pos
	resource_type = res_type
	carry_amount = maxi(2, amount)
	_gather_elapsed = 0.0
	state = State.WALKING_TO_NODE
	queue_redraw()


func take_damage(amount: int, vfx: CombatVfxLayer = null) -> void:
	if is_dead or amount <= 0:
		return
	current_hp = maxi(0, current_hp - amount)
	_hit_flash = 0.14
	if vfx != null and is_instance_valid(vfx):
		vfx.spawn_damage_tick(global_position, amount, Color("#F4EFE6"), current_hp <= 0)
	queue_redraw()
	if current_hp <= 0:
		AudioManager.play_sfx("unit_death", 0.78)
		is_dead = true
		died.emit(self)


func tick_worker(delta: float, under_hull: bool) -> void:
	if is_dead:
		return
	var dirty: bool = false
	if is_under_titan_hull != under_hull:
		is_under_titan_hull = under_hull
		dirty = true
	if _hit_flash > 0.0:
		_hit_flash = maxf(0.0, _hit_flash - delta)
		dirty = true

	var actors_cfg: Dictionary = TerrainPhysics.get_section("actors")
	var w_rad: float = float(actors_cfg.get("worker_radius", 9.0))
	var ew_floor: float = float(actors_cfg.get("worker_mud_speed_floor", 0.6))
	var use_t_spd: bool = bool(actors_cfg.get("workers_use_terrain_speed", true))

	match state:
		State.WALKING_TO_NODE:
			var to_t: Vector2 = _target_pos - global_position
			var dist: float = to_t.length()
			if dist <= 18.0:
				state = State.GATHERING
				_gather_elapsed = 0.0
			else:
				var t_mult: float = 1.0
				if not under_hull and use_t_spd:
					t_mult = maxf(ew_floor, TerrainPhysics.get_terrain_speed_mult(global_position))
				var next_pos: Vector2 = global_position + (to_t / dist) * minf(walk_speed * t_mult * delta, dist)
				if not under_hull:
					next_pos = TerrainPhysics.resolve_actor_move(global_position, next_pos, w_rad, TerrainPhysics.Mover.WORKER, _target_pos)
				global_position = next_pos
				if absf(to_t.x) > 1.0:
					_facing = 1.0 if to_t.x >= 0.0 else -1.0
				_step_phase = fmod(_step_phase + delta * 10.0 * t_mult, TAU)
			dirty = true
		State.GATHERING:
			_gather_elapsed += delta
			_step_phase = fmod(_step_phase + delta * 12.0, TAU)
			if _gather_elapsed >= gather_duration_sec:
				state = State.RETURNING
			dirty = true
		State.RETURNING:
			var to_h: Vector2 = home_world_pos - global_position
			var dist: float = to_h.length()
			if dist <= 28.0:
				state = State.SEEKING
				delivered_resource.emit(self, resource_type, carry_amount)
			else:
				var t_mult: float = 1.0
				if not under_hull and use_t_spd:
					t_mult = maxf(ew_floor, TerrainPhysics.get_terrain_speed_mult(global_position))
				var next_pos: Vector2 = global_position + (to_h / dist) * minf(walk_speed * t_mult * delta, dist)
				if not under_hull:
					next_pos = TerrainPhysics.resolve_actor_move(global_position, next_pos, w_rad, TerrainPhysics.Mover.WORKER, home_world_pos)
				global_position = next_pos
				if absf(to_h.x) > 1.0:
					_facing = 1.0 if to_h.x >= 0.0 else -1.0
				_step_phase = fmod(_step_phase + delta * 10.0 * t_mult, TAU)
			dirty = true

	if dirty:
		queue_redraw()


func _draw() -> void:
	var bob: float = absf(sin(_step_phase)) * 2.5 if state != State.SEEKING else 0.0
	draw_circle(Vector2(0.0, 2.0), 8.0, Color("#0B0C0E", 0.45))

	# Under-hull visibility tint + bright cyan-ivory rim outline (Section 7)
	var body_col: Color = Color("#F4EFE6") if _hit_flash > 0.0 else (Color("#4D5B78") if is_under_titan_hull else Color("#4A2024"))
	var rim_col: Color = Color("#D8F4FF") if is_under_titan_hull else Color("#E07A7A")
	var rim_w: float = 2.4 if is_under_titan_hull else 1.4

	if is_under_titan_hull:
		draw_circle(Vector2(0.0, -12.0 - bob), 14.0, Color("#8AD8FF", 0.22))

	var ew_tint: Color = Color("#B8EAFF") if is_under_titan_hull else (Color("#FFE6CC") if _hit_flash > 0.0 else Color.WHITE)
	if state == State.RETURNING and carry_amount > 0:
		var crate_id: String = "crate_coal" if resource_type == "coal" else ("crate_steel" if resource_type == "ore" else "crate_lumber")
		SpriteAtlasHelper.draw_sprite(self, crate_id, Vector2(0.0, -26.0 - bob), 0.44)
	if not SpriteAtlasHelper.draw_sprite(self, "enemy_worker", Vector2(0.0, -bob), 1.0, ew_tint):
		draw_rect(Rect2(-5.5, -17.0 - bob, 11.0, 14.0), body_col)
		draw_rect(Rect2(-5.5, -17.0 - bob, 11.0, 14.0), rim_col, false, rim_w)
		draw_circle(Vector2(0.0, -22.0 - bob), 4.6, Color("#E6C8C4") if not is_under_titan_hull else Color("#D8F4FF"))
		draw_arc(Vector2(0.0, -22.0 - bob), 4.6, 0.0, TAU, 10, rim_col, 1.5, true)

	# Carried resource crate when hauling back to the Enemy Lord camp
	if state == State.RETURNING:
		var crate_col: Color = Color("#8D6B4A") if resource_type == "wood" else (Color("#E07A48") if resource_type == "coal" else Color("#9AA8BA"))
		var cp := Vector2(_facing * 8.0, -14.0 - bob)
		draw_rect(Rect2(cp.x - 4.5, cp.y - 4.0, 9.0, 8.0), crate_col)
		draw_rect(Rect2(cp.x - 4.5, cp.y - 4.0, 9.0, 8.0), Color("#141518"), false, 1.0)
	elif state == State.GATHERING:
		var pct: float = clampf(_gather_elapsed / maxf(0.1, gather_duration_sec), 0.0, 1.0)
		draw_rect(Rect2(-12.0, -32.0, 24.0, 4.0), Color("#141518", 0.9))
		draw_rect(Rect2(-11.0, -31.0, 22.0 * pct, 2.0), Color("#E05A3F"))

	if current_hp < max_hp:
		var bw: float = 24.0
		var bp := Vector2(-bw * 0.5, -36.0)
		draw_rect(Rect2(bp, Vector2(bw, 4.0)), Color("#141518", 0.92))
		var frac: float = clampf(float(current_hp) / float(maxi(1, max_hp)), 0.0, 1.0)
		draw_rect(Rect2(bp + Vector2(1.0, 1.0), Vector2((bw - 2.0) * frac, 2.0)), Color("#D64545"))
