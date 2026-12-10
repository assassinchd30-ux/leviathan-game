class_name DeckWorker
extends Node2D

signal returned_to_deck(worker: DeckWorker)

enum WorkerState {
	DEPLOYING,
	IDLE_ON_GROUND,
	RECALLING,
}

var walk_speed: float = 155.0
var state: WorkerState = WorkerState.DEPLOYING

var _waypoints: Array[Vector2] = []
var _step_phase: float = 0.0
var _is_moving: bool = false

var _shadow_color: Color = Color("#0B0C0E", 0.55)
var _coat_color: Color = Color("#252932")
var _head_color: Color = Color("#F4EFE6")
var _accent_color: Color = Color("#C88A6B")


func setup(speed: float, colors: Dictionary) -> void:
	walk_speed = maxf(20.0, speed)
	_shadow_color = Color(str(colors.get("worker_shadow", "#0B0C0E")), 0.55)
	_coat_color = Color(str(colors.get("worker_coat", "#252932")))
	_head_color = Color(str(colors.get("worker_head", "#F4EFE6")))
	_accent_color = Color(str(colors.get("worker_accent", "#C88A6B")))
	queue_redraw()


func start_deploy(path: Array[Vector2]) -> void:
	state = WorkerState.DEPLOYING
	_waypoints = path.duplicate()
	_is_moving = not _waypoints.is_empty()
	set_process(_is_moving)
	queue_redraw()


func start_recall(ramp_foot: Vector2, ramp_top: Vector2, deck_spawn: Vector2) -> void:
	state = WorkerState.RECALLING
	_waypoints.clear()

	# Route smoothly back up the ramp from wherever the worker currently is
	if global_position.y > ramp_foot.y + 8.0:
		_waypoints.append(ramp_foot)
		_waypoints.append(ramp_top)
		_waypoints.append(deck_spawn)
	elif global_position.y > ramp_top.y + 8.0:
		_waypoints.append(ramp_top)
		_waypoints.append(deck_spawn)
	else:
		_waypoints.append(deck_spawn)

	_is_moving = true
	set_process(true)
	queue_redraw()


func _process(delta: float) -> void:
	if _waypoints.is_empty():
		_finish_current_path()
		return

	var target: Vector2 = _waypoints[0]
	var to_target: Vector2 = target - global_position
	var dist: float = to_target.length()
	var step: float = walk_speed * delta

	if step >= dist:
		global_position = target
		_waypoints.remove_at(0)
		if _waypoints.is_empty():
			_finish_current_path()
			return
	else:
		global_position += (to_target / dist) * step

	_step_phase = fmod(_step_phase + delta * 11.0, TAU)
	queue_redraw()


func _finish_current_path() -> void:
	_is_moving = false
	set_process(false)
	_step_phase = 0.0
	queue_redraw()

	if state == WorkerState.DEPLOYING:
		state = WorkerState.IDLE_ON_GROUND
	elif state == WorkerState.RECALLING:
		returned_to_deck.emit(self)


func _draw() -> void:
	var bob: float = absf(sin(_step_phase)) * 4.0 if _is_moving else 0.0
	var stride: float = sin(_step_phase) * 3.5 if _is_moving else 0.0

	# Ground shadow
	var shadow := PackedVector2Array([
		Vector2(0.0, -5.0),
		Vector2(13.0, 1.0),
		Vector2(0.0, 7.0),
		Vector2(-13.0, 1.0),
	])
	draw_colored_polygon(shadow, _shadow_color)

	# Placeholder stepping feet
	draw_circle(Vector2(-4.0 + stride, -2.0), 2.8, _coat_color)
	draw_circle(Vector2(4.0 - stride, -2.0), 2.8, _coat_color)

	# Worker coat / body
	var body := PackedVector2Array([
		Vector2(-8.0, -6.0 - bob),
		Vector2(8.0, -6.0 - bob),
		Vector2(6.5, -22.0 - bob),
		Vector2(-6.5, -22.0 - bob),
	])
	draw_colored_polygon(body, _coat_color)
	draw_polyline(PackedVector2Array([body[0], body[1], body[2], body[3], body[0]]), Color(_head_color, 0.85), 1.5, true)

	# Muted rose-gold utility harness / pack band
	draw_line(
		Vector2(-6.0, -14.0 - bob),
		Vector2(6.0, -14.0 - bob),
		_accent_color,
		3.0,
		true
	)

	# Warm ivory helmet/head
	draw_circle(Vector2(0.0, -27.5 - bob), 6.2, _head_color)
	draw_arc(Vector2(0.0, -27.5 - bob), 6.2, 0.0, TAU, 16, _accent_color, 1.5, true)
