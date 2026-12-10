class_name SpeechBubbleLayer
extends Node2D

var _bubbles: Array[Dictionary] = []
var _last_event_ms: Dictionary = {}
var _bg_color: Color = Color("#141518", 0.92)
var _border_color: Color = Color("#C88A6B", 0.9)
var _text_color: Color = Color("#F4EFE6")


func _ready() -> void:
	set_process(false)


func show_bubble(
	text: String,
	anchor_node: Node2D,
	local_offset: Vector2,
	duration_sec: float = 3.0,
	event_key: String = "",
	cooldown_sec: float = 4.5
) -> void:
	if text.is_empty() or anchor_node == null or not is_instance_valid(anchor_node):
		return

	if not event_key.is_empty():
		var now_ms: int = Time.get_ticks_msec()
		var prev_ms: int = int(_last_event_ms.get(event_key, -999999))
		if float(now_ms - prev_ms) / 1000.0 < cooldown_sec:
			return
		_last_event_ms[event_key] = now_ms

	# Keep at most 2 concurrent bubbles so the deck stays uncluttered
	while _bubbles.size() >= 2:
		_bubbles.remove_at(0)

	_bubbles.append({
		"text": text,
		"anchor": anchor_node,
		"offset": local_offset,
		"elapsed": 0.0,
		"duration": maxf(1.2, duration_sec),
		"last_pos": to_local(anchor_node.to_global(local_offset)),
	})
	set_process(true)
	queue_redraw()


func clear_all() -> void:
	_bubbles.clear()
	set_process(false)
	queue_redraw()


func _process(delta: float) -> void:
	var i: int = _bubbles.size() - 1
	while i >= 0:
		var b: Dictionary = _bubbles[i]
		b["elapsed"] = float(b["elapsed"]) + delta
		var anchor: Variant = b["anchor"]
		if anchor is Node2D and is_instance_valid(anchor as Node2D):
			b["last_pos"] = to_local((anchor as Node2D).to_global(b["offset"] as Vector2))
		if float(b["elapsed"]) >= float(b["duration"]):
			_bubbles.remove_at(i)
		i -= 1

	if _bubbles.is_empty():
		set_process(false)
	queue_redraw()


func _draw() -> void:
	var font: Font = ThemeDB.fallback_font
	var font_size: int = 16
	var pad_x: float = 12.0
	var pad_y: float = 7.0

	for b in _bubbles:
		var elapsed: float = float(b["elapsed"])
		var duration: float = float(b["duration"])
		var alpha: float = 1.0
		if elapsed < 0.16:
			alpha = elapsed / 0.16
		elif elapsed > duration - 0.4:
			alpha = maxf(0.0, (duration - elapsed) / 0.4)

		var text: String = str(b["text"])
		var text_size: Vector2 = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
		var box_w: float = text_size.x + pad_x * 2.0
		var box_h: float = text_size.y + pad_y * 2.0

		var tip_pos: Vector2 = (b["last_pos"] as Vector2) + Vector2(0.0, -8.0 - elapsed * 4.0)
		var box_rect := Rect2(tip_pos.x - box_w * 0.5, tip_pos.y - box_h - 8.0, box_w, box_h)

		var bg := Color(_bg_color.r, _bg_color.g, _bg_color.b, _bg_color.a * alpha)
		var border := Color(_border_color.r, _border_color.g, _border_color.b, _border_color.a * alpha)
		var fg := Color(_text_color.r, _text_color.g, _text_color.b, alpha)

		draw_rect(box_rect, bg)
		draw_rect(box_rect, border, false, 1.5)

		# Small pointer triangle beneath bubble
		var tri := PackedVector2Array([
			Vector2(tip_pos.x - 6.0, box_rect.end.y),
			Vector2(tip_pos.x + 6.0, box_rect.end.y),
			tip_pos,
		])
		draw_colored_polygon(tri, bg)
		draw_line(tri[0], tri[2], border, 1.5, true)
		draw_line(tri[1], tri[2], border, 1.5, true)

		var text_pos := Vector2(box_rect.position.x + pad_x, box_rect.end.y - pad_y - 2.0)
		draw_string(font, text_pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, fg)
