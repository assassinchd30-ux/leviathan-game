class_name SupplyPost
extends Node2D

signal destroyed(post: SupplyPost)

var max_hp: int = 180
var current_hp: int = 180
var is_destroyed: bool = false
var _hit_flash: float = 0.0
var _pulse: float = 0.0


func setup(world_pos: Vector2, hp: int = 180) -> void:
	global_position = world_pos
	max_hp = maxi(40, hp)
	current_hp = max_hp
	is_destroyed = false
	queue_redraw()


func take_damage(amount: int, vfx: CombatVfxLayer = null) -> void:
	if is_destroyed or amount <= 0:
		return
	current_hp = maxi(0, current_hp - amount)
	_hit_flash = 0.16
	if vfx != null and is_instance_valid(vfx):
		vfx.spawn_damage_tick(global_position + Vector2(0.0, -24.0), amount, Color("#E07A5F"), current_hp <= 0)
	queue_redraw()
	if current_hp <= 0:
		is_destroyed = true
		if vfx != null and is_instance_valid(vfx):
			vfx.spawn_debris_burst(global_position, 10, Color("#C88A6B"), Color("#F4EFE6"))
		destroyed.emit(self)


func repair_amount(hp_gain: int) -> void:
	if hp_gain <= 0:
		return
	is_destroyed = false
	current_hp = mini(max_hp, current_hp + hp_gain)
	queue_redraw()


func _process(delta: float) -> void:
	var dirty: bool = false
	_pulse = fmod(_pulse + delta * 3.0, TAU)
	if _hit_flash > 0.0:
		_hit_flash = maxf(0.0, _hit_flash - delta)
		dirty = true
	if is_destroyed or current_hp < max_hp:
		dirty = true
	if dirty:
		queue_redraw()


func serialize_state() -> Dictionary:
	return {
		"pos": [global_position.x, global_position.y],
		"hp": current_hp,
		"max_hp": max_hp,
		"destroyed": is_destroyed,
	}


func _draw() -> void:
	# Ground footprint diamond
	var base := PackedVector2Array([
		Vector2(0.0, -24.0),
		Vector2(44.0, 0.0),
		Vector2(0.0, 24.0),
		Vector2(-44.0, 0.0),
	])
	draw_colored_polygon(base, Color("#181B20", 0.92))
	draw_polyline(PackedVector2Array([base[0], base[1], base[2], base[3], base[0]]), Color("#C88A6B", 0.88), 2.0, true)

	if is_destroyed:
		# Smoldering timber rubble
		if not SpriteAtlasHelper.draw_sprite(self, "smoke_plume", Vector2(0.0, -18.0), 0.78, Color(1.0, 1.0, 1.0, 0.72)):
			draw_line(Vector2(-18.0, -6.0), Vector2(16.0, 8.0), Color("#3A3530"), 4.0)
			draw_line(Vector2(-12.0, 10.0), Vector2(18.0, -8.0), Color("#2A2622"), 3.5)
			var puff_y: float = -12.0 - absf(sin(_pulse)) * 10.0
			draw_circle(Vector2(0.0, puff_y), 9.0, Color("#242222", 0.55))
			draw_circle(Vector2(4.0, puff_y - 6.0), 5.0, Color("#E06A3B", 0.65))
		return

	var post_tint: Color = Color("#FFE6CC") if _hit_flash > 0.0 else Color.WHITE
	if not SpriteAtlasHelper.draw_sprite(self, "structure_tent", Vector2(0.0, -12.0), 0.78, post_tint):
		var col_body: Color = Color("#F4EFE6") if _hit_flash > 0.0 else Color("#282D36")
		# Armored supply depot shed + stacked crates
		draw_rect(Rect2(-24.0, -32.0, 48.0, 28.0), col_body)
		draw_rect(Rect2(-24.0, -32.0, 48.0, 28.0), Color("#F4EFE6", 0.85), false, 1.8)
		# Pitched rose-gold canvas roof
		var roof := PackedVector2Array([
			Vector2(-28.0, -32.0),
			Vector2(0.0, -48.0),
			Vector2(28.0, -32.0),
		])
		draw_colored_polygon(roof, Color("#C88A6B"))
		draw_polyline(PackedVector2Array([roof[0], roof[1], roof[2], roof[0]]), Color("#F4EFE6"), 1.6, true)

	# Visible supply crates flanking the post
	if not SpriteAtlasHelper.draw_sprite(self, "crate_lumber", Vector2(-28.0, -4.0), 0.48, post_tint):
		draw_rect(Rect2(-34.0, -10.0, 12.0, 10.0), Color("#9E6C48"))
	if not SpriteAtlasHelper.draw_sprite(self, "supply_crate", Vector2(28.0, -4.0), 0.48, post_tint):
		draw_rect(Rect2(22.0, -10.0, 12.0, 10.0), Color("#8D9AAC"))

	# Beacon flag
	draw_line(Vector2(18.0, -38.0), Vector2(18.0, -64.0), Color("#F4EFE6"), 2.0)
	draw_colored_polygon(PackedVector2Array([
		Vector2(18.0, -64.0),
		Vector2(36.0, -58.0),
		Vector2(18.0, -52.0),
	]), Color("#C88A6B"))

	var font: Font = ThemeDB.fallback_font
	if font != null:
		draw_string(font, Vector2(-46.0, -68.0), "SUPPLY POST", HORIZONTAL_ALIGNMENT_CENTER, 92.0, 11, Color("#F4EFE6", 0.9))

	if current_hp < max_hp:
		var bw: float = 54.0
		var bp := Vector2(-bw * 0.5, -56.0)
		draw_rect(Rect2(bp, Vector2(bw, 5.0)), Color("#141518", 0.92))
		var frac: float = clampf(float(current_hp) / float(maxi(1, max_hp)), 0.0, 1.0)
		draw_rect(Rect2(bp + Vector2(1.0, 1.0), Vector2((bw - 2.0) * frac, 3.0)), Color("#C88A6B"))
