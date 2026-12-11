class_name CameraController
extends Camera2D

signal short_tap(screen_pos: Vector2)
signal pointer_hover(screen_pos: Vector2)
signal drag_paint(screen_pos: Vector2)

const CONFIG_PATH: String = "res://data/camera_config.json"

var min_zoom: float = 0.45
var max_zoom: float = 1.85
var default_zoom: float = 0.8
var zoom_step: float = 0.14
var pan_smoothing: float = 14.0
var zoom_smoothing: float = 14.0
var tap_max_distance_px: float = 18.0
var tap_max_duration_sec: float = 0.35

var bounds_left: float = -2300.0
var bounds_top: float = -1450.0
var bounds_right: float = 2300.0
var bounds_bottom: float = 1450.0

var drag_paint_enabled: bool = false

var _target_position: Vector2 = Vector2.ZERO
var _target_zoom: float = 0.8

var _touches: Dictionary = {}
var _tap_candidate: bool = false
var _tap_start_pos: Vector2 = Vector2.ZERO
var _tap_start_time_ms: int = 0
var _is_dragging: bool = false
var _is_painting_drag: bool = false
var _alt_mouse_panning: bool = false
var _ui_blockers: Array[Control] = []

var shake_multiplier: float = 1.0
var _shake_strength: float = 0.0
var _shake_decay: float = 28.0


func register_ui_blocker(control: Control) -> void:
	if control != null and not _ui_blockers.has(control):
		_ui_blockers.append(control)


func add_shake(intensity: float) -> void:
	var scaled: float = maxf(0.0, intensity) * clampf(shake_multiplier, 0.0, 1.5)
	_shake_strength = minf(34.0, maxf(_shake_strength, scaled))


func trigger_swoop(world_pos: Vector2) -> void:
	_target_position = _clamp_to_bounds(_target_position.lerp(world_pos, 0.45))


func _is_over_ui_blocker(screen_pos: Vector2) -> bool:
	for control in _ui_blockers:
		if is_instance_valid(control) and control.is_visible_in_tree():
			if control.get_global_rect().has_point(screen_pos):
				return true
	return false


func _ready() -> void:
	load_config()
	_target_zoom = clampf(default_zoom, min_zoom, max_zoom)
	zoom = Vector2(_target_zoom, _target_zoom)
	_target_position = _clamp_to_bounds(position)
	position = _target_position


func load_config() -> void:
	var config: Dictionary = _read_json_dict(CONFIG_PATH)

	min_zoom = maxf(0.1, float(config.get("min_zoom", min_zoom)))
	max_zoom = maxf(min_zoom, float(config.get("max_zoom", max_zoom)))
	default_zoom = clampf(float(config.get("default_zoom", default_zoom)), min_zoom, max_zoom)
	zoom_step = maxf(0.02, float(config.get("zoom_step", zoom_step)))
	pan_smoothing = maxf(1.0, float(config.get("pan_smoothing", pan_smoothing)))
	zoom_smoothing = maxf(1.0, float(config.get("zoom_smoothing", zoom_smoothing)))
	tap_max_distance_px = maxf(4.0, float(config.get("tap_max_distance_px", tap_max_distance_px)))
	tap_max_duration_sec = maxf(0.08, float(config.get("tap_max_duration_sec", tap_max_duration_sec)))

	var bounds_raw: Variant = config.get("bounds", {})
	var bounds: Dictionary = bounds_raw if bounds_raw is Dictionary else {}
	bounds_left = float(bounds.get("left", bounds_left))
	bounds_top = float(bounds.get("top", bounds_top))
	bounds_right = float(bounds.get("right", bounds_right))
	bounds_bottom = float(bounds.get("bottom", bounds_bottom))


func focus_world_position(world_pos: Vector2, snap: bool = true) -> void:
	_target_position = _clamp_to_bounds(world_pos)
	if snap:
		position = _target_position


func serialize_state() -> Dictionary:
	return {
		"position": [position.x, position.y],
		"zoom": zoom.x,
	}


func restore_state(data: Dictionary) -> void:
	var pos_raw: Variant = data.get("position", [position.x, position.y])
	if pos_raw is Array and (pos_raw as Array).size() >= 2:
		var arr: Array = pos_raw as Array
		_target_position = _clamp_to_bounds(Vector2(float(arr[0]), float(arr[1])))
		position = _target_position
	var z: float = clampf(float(data.get("zoom", default_zoom)), min_zoom, max_zoom)
	_target_zoom = z
	zoom = Vector2(z, z)
	_touches.clear()
	_tap_candidate = false
	_is_dragging = false
	_alt_mouse_panning = false
	_shake_strength = 0.0
	offset = Vector2.ZERO


func _process(delta: float) -> void:
	var unscaled_dt: float = clampf(delta / maxf(0.05, Engine.time_scale), 0.0, 0.1)
	var pan_weight: float = 1.0 - exp(-pan_smoothing * unscaled_dt)
	var zoom_weight: float = 1.0 - exp(-zoom_smoothing * unscaled_dt)

	position = position.lerp(_target_position, pan_weight)
	var next_zoom: float = lerpf(zoom.x, _target_zoom, zoom_weight)
	zoom = Vector2(next_zoom, next_zoom)

	if _shake_strength > 0.15:
		offset = Vector2(
			randf_range(-_shake_strength, _shake_strength),
			randf_range(-_shake_strength, _shake_strength)
		)
		_shake_strength = maxf(0.0, _shake_strength - _shake_decay * unscaled_dt)
	elif offset != Vector2.ZERO:
		_shake_strength = 0.0
		offset = Vector2.ZERO


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		_handle_screen_touch(event as InputEventScreenTouch)
	elif event is InputEventScreenDrag:
		_handle_screen_drag(event as InputEventScreenDrag)
	elif event is InputEventMagnifyGesture:
		var magnify := event as InputEventMagnifyGesture
		_zoom_around_screen_point(magnify.position, magnify.factor)
	elif event is InputEventMouseButton:
		_handle_mouse_button(event as InputEventMouseButton)
	elif event is InputEventMouseMotion:
		_handle_mouse_motion(event as InputEventMouseMotion)


func _handle_screen_touch(touch: InputEventScreenTouch) -> void:
	if touch.pressed:
		if _is_over_ui_blocker(touch.position):
			return
		_touches[touch.index] = touch.position
		if _touches.size() == 1:
			_tap_candidate = true
			_is_dragging = false
			_is_painting_drag = drag_paint_enabled
			_tap_start_pos = touch.position
			_tap_start_time_ms = Time.get_ticks_msec()
			if _is_painting_drag:
				drag_paint.emit(touch.position)
		else:
			_tap_candidate = false
			_is_painting_drag = false
			_is_dragging = true
	else:
		if not _touches.has(touch.index):
			return
		var was_tap_candidate: bool = _tap_candidate and _touches.size() == 1 and not _is_painting_drag
		var release_pos: Vector2 = touch.position
		_touches.erase(touch.index)

		if was_tap_candidate:
			var elapsed_sec: float = float(Time.get_ticks_msec() - _tap_start_time_ms) / 1000.0
			var moved_dist: float = release_pos.distance_to(_tap_start_pos)
			if moved_dist <= tap_max_distance_px and elapsed_sec <= tap_max_duration_sec:
				short_tap.emit(release_pos)

		_tap_candidate = false
		if _touches.is_empty():
			_is_dragging = false
			_is_painting_drag = false


func _handle_screen_drag(drag: InputEventScreenDrag) -> void:
	if not _touches.has(drag.index):
		return

	if _touches.size() == 1:
		var prev_pos: Vector2 = _touches[drag.index]
		_touches[drag.index] = drag.position

		if _is_painting_drag:
			_tap_candidate = false
			drag_paint.emit(drag.position)
			return

		if _tap_candidate:
			if drag.position.distance_to(_tap_start_pos) >= tap_max_distance_px:
				_tap_candidate = false
				_is_dragging = true
				var total_delta: Vector2 = drag.position - _tap_start_pos
				_target_position = _clamp_to_bounds(_target_position - total_delta / _target_zoom)
		elif _is_dragging:
			var step_delta: Vector2 = drag.position - prev_pos
			_target_position = _clamp_to_bounds(_target_position - step_delta / _target_zoom)
	elif _touches.size() >= 2:
		_tap_candidate = false
		_is_dragging = true

		var keys: Array = _touches.keys()
		var idx_a: int = int(keys[0])
		var idx_b: int = int(keys[1])

		var prev_a: Vector2 = _touches[idx_a]
		var prev_b: Vector2 = _touches[idx_b]
		_touches[drag.index] = drag.position

		if drag.index != idx_a and drag.index != idx_b:
			return

		var curr_a: Vector2 = _touches[idx_a]
		var curr_b: Vector2 = _touches[idx_b]

		var prev_mid: Vector2 = (prev_a + prev_b) * 0.5
		var curr_mid: Vector2 = (curr_a + curr_b) * 0.5
		var prev_dist: float = prev_a.distance_to(prev_b)
		var curr_dist: float = curr_a.distance_to(curr_b)

		var old_zoom: float = _target_zoom
		var new_zoom: float = old_zoom
		if prev_dist > 10.0 and curr_dist > 10.0:
			new_zoom = clampf(old_zoom * (curr_dist / prev_dist), min_zoom, max_zoom)

		var viewport_center: Vector2 = get_viewport().get_visible_rect().size * 0.5
		var world_anchor: Vector2 = _target_position + (prev_mid - viewport_center) / old_zoom
		_target_zoom = new_zoom
		_target_position = _clamp_to_bounds(world_anchor - (curr_mid - viewport_center) / new_zoom)


func _handle_mouse_button(button: InputEventMouseButton) -> void:
	if button.device == InputEvent.DEVICE_ID_EMULATION:
		return

	if button.button_index == MOUSE_BUTTON_WHEEL_UP and button.pressed:
		_zoom_around_screen_point(button.position, 1.0 + zoom_step)
	elif button.button_index == MOUSE_BUTTON_WHEEL_DOWN and button.pressed:
		_zoom_around_screen_point(button.position, 1.0 / (1.0 + zoom_step))
	elif button.button_index == MOUSE_BUTTON_MIDDLE or button.button_index == MOUSE_BUTTON_RIGHT:
		_alt_mouse_panning = button.pressed


func _handle_mouse_motion(motion: InputEventMouseMotion) -> void:
	if motion.device == InputEvent.DEVICE_ID_EMULATION:
		return

	if _alt_mouse_panning:
		_target_position = _clamp_to_bounds(_target_position - motion.relative / _target_zoom)
	elif _touches.is_empty():
		pointer_hover.emit(motion.position)


func _zoom_around_screen_point(screen_pos: Vector2, factor: float) -> void:
	var old_zoom: float = _target_zoom
	var new_zoom: float = clampf(old_zoom * factor, min_zoom, max_zoom)
	if is_equal_approx(old_zoom, new_zoom):
		return

	var viewport_center: Vector2 = get_viewport().get_visible_rect().size * 0.5
	var world_anchor: Vector2 = _target_position + (screen_pos - viewport_center) / old_zoom
	_target_zoom = new_zoom
	_target_position = _clamp_to_bounds(world_anchor - (screen_pos - viewport_center) / new_zoom)


func _clamp_to_bounds(pos: Vector2) -> Vector2:
	return Vector2(
		clampf(pos.x, bounds_left, bounds_right),
		clampf(pos.y, bounds_top, bounds_bottom)
	)


func _read_json_dict(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		push_warning("CameraController: missing config at %s, using defaults." % path)
		return {}

	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_warning("CameraController: unable to open %s, using defaults." % path)
		return {}

	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		return parsed as Dictionary

	push_warning("CameraController: invalid JSON in %s, using defaults." % path)
	return {}
