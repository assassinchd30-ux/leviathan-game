class_name BossWarlordTitan
extends Node2D

signal boss_defeated(boss_id: String, boss_name: String)
signal part_destroyed(part_key: String, boss_name: String)
signal phase_changed(new_phase: int, boss_name: String, callout: String)
signal signature_move_triggered(boss_name: String, move_name: String)

var boss_id: String = "warden_canopy"
var boss_name: String = "Warden of the Canopy"
var signature_move: String = "Fire-Arrow Barrage"
var counter_hint: String = ""
var accent_color: Color = Color("#C88A6B")
var difficulty_mult: float = 1.0

var base_speed: float = 112.0
var hull_half_width: float = 640.0
var hull_half_height: float = 320.0
var phase: int = 1
var is_dead: bool = false
var targeted_part: String = "armor_plates"

# Section 11: Real physical destructible Boss parts
var parts: Dictionary = {}
var _walk_phase: float = 0.0
var _attack_timer: float = 3.5
var _sig_timer: float = 9.0
var _hit_flash: float = 0.0

const PART_ORDER: Array[String] = ["legs", "boilers", "armor_plates", "weapon_mounts", "bridge", "heart_furnace"]
const PART_OFFSETS: Dictionary = {
	"legs": Vector2(-170.0, 96.0),
	"boilers": Vector2(-130.0, -28.0),
	"armor_plates": Vector2(120.0, 26.0),
	"weapon_mounts": Vector2(150.0, -54.0),
	"bridge": Vector2(0.0, -108.0),
	"heart_furnace": Vector2(0.0, -20.0),
}


func setup_boss(def_cfg: Dictionary, diff_mult: float = 1.0, spawn_pos: Vector2 = Vector2(1800.0, 0.0)) -> void:
	boss_id = str(def_cfg.get("id", "warden_canopy"))
	boss_name = str(def_cfg.get("name", "Warlord Boss Titan"))
	signature_move = str(def_cfg.get("signature_move", "Core Barrage"))
	counter_hint = str(def_cfg.get("counter_hint", "Break Legs, Boilers & Armor Plates!"))
	accent_color = Color(str(def_cfg.get("accent", "#C88A6B")))
	base_speed = maxf(60.0, float(def_cfg.get("base_speed", 112.0)))
	difficulty_mult = clampf(diff_mult, 0.5, 3.0)
	global_position = spawn_pos
	phase = 1
	is_dead = false
	targeted_part = "armor_plates"
	_attack_timer = 3.2
	_sig_timer = 8.5

	parts.clear()
	var p_raw: Variant = def_cfg.get("parts", {})
	var p_dict: Dictionary = p_raw if p_raw is Dictionary else {}
	for pk in PART_ORDER:
		var m_hp: int = maxi(200, int(round(float(p_dict.get(pk, 600)) * difficulty_mult)))
		parts[pk] = { "hp": m_hp, "max_hp": m_hp, "destroyed": false, "flash": 0.0 }
	queue_redraw()


func get_total_hp_ratio() -> float:
	var cur: int = 0
	var mx: int = 0
	for pk in PART_ORDER:
		if parts.has(pk):
			var p: Dictionary = parts[pk] as Dictionary
			cur += int(p["hp"])
			mx += int(p["max_hp"])
	return float(cur) / float(maxi(1, mx))


func is_part_destroyed(pk: String) -> bool:
	if not parts.has(pk):
		return false
	return bool((parts[pk] as Dictionary).get("destroyed", false))


func get_part_world_pos(pk: String) -> Vector2:
	var off: Vector2 = PART_OFFSETS.get(pk, Vector2.ZERO) as Vector2
	return to_global(off)


func try_select_part_at_world(world_pos: Vector2) -> String:
	if is_dead:
		return ""
	var best_pk: String = ""
	var best_d2: float = 115.0 * 115.0
	for pk in PART_ORDER:
		if is_part_destroyed(pk):
			continue
		var d2: float = world_pos.distance_squared_to(get_part_world_pos(pk))
		if d2 <= best_d2:
			best_d2 = d2
			best_pk = pk
	if not best_pk.is_empty():
		targeted_part = best_pk
		queue_redraw()
	return best_pk


func _resolve_active_target_part() -> String:
	if parts.has(targeted_part) and not is_part_destroyed(targeted_part):
		return targeted_part
	for pk in ["armor_plates", "boilers", "legs", "weapon_mounts", "bridge", "heart_furnace"]:
		if parts.has(pk) and not is_part_destroyed(pk):
			targeted_part = pk
			return pk
	return "heart_furnace"


func take_part_damage(amount: int, explicit_part: String = "", vfx: CombatVfxLayer = null) -> void:
	if is_dead or amount <= 0:
		return
	var pk: String = explicit_part if (not explicit_part.is_empty() and parts.has(explicit_part) and not is_part_destroyed(explicit_part)) else _resolve_active_target_part()
	var p: Dictionary = parts[pk] as Dictionary

	# Armor Plates protect the Heart Furnace by 50% until ripped open!
	var final_dmg: float = float(amount)
	if pk == "heart_furnace" and not is_part_destroyed("armor_plates"):
		final_dmg *= 0.50
	var dealt: int = maxi(1, int(round(final_dmg)))
	p["hp"] = maxi(0, int(p["hp"]) - dealt)
	p["flash"] = 0.18
	_hit_flash = 0.14
	var wp: Vector2 = get_part_world_pos(pk)
	if vfx != null:
		vfx.spawn_damage_tick(wp + Vector2(0.0, -24.0), dealt, accent_color, int(p["hp"]) <= 0 or dealt >= 45)
	if int(p["hp"]) > 0:
		AudioManager.play_sfx("hull_impact", 0.85)

	if int(p["hp"]) <= 0 and not bool(p["destroyed"]):
		p["destroyed"] = true
		if vfx != null:
			vfx.spawn_debris_burst(wp, 14, accent_color, Color("#F4EFE6"))
			if vfx.has_method("spawn_explosion"):
				vfx.spawn_explosion(wp, 1.35 if pk == "heart_furnace" else 1.0)
			vfx.spawn_banner_callout(wp, "%s SHATTERED!" % pk.replace("_", " ").to_upper(), Color("#F4EFE6"))
		AudioManager.play_sfx("explosion_heavy", 1.15)
		part_destroyed.emit(pk, boss_name)
		if pk == "heart_furnace":
			is_dead = true
			boss_defeated.emit(boss_id, boss_name)
			queue_redraw()
			return

	# Check 3 Tactical Phase transitions
	var ratio: float = get_total_hp_ratio()
	if phase == 1 and ratio <= 0.65:
		phase = 2
		AudioManager.play_sfx("explosion_heavy", 1.0)
		phase_changed.emit(2, boss_name, "%s sheds outer armor — PHASE II SURGE!" % boss_name)
		if vfx != null:
			vfx.spawn_banner_callout(global_position + Vector2(0.0, -130.0), "PHASE II: ARMOR SHED!", Color("#E87A3E"))
	elif phase == 2 and ratio <= 0.30:
		phase = 3
		AudioManager.play_sfx("explosion_heavy", 1.1)
		phase_changed.emit(3, boss_name, "%s ignites Molten Core — PHASE III RECKONING!" % boss_name)
		if vfx != null:
			vfx.spawn_banner_callout(global_position + Vector2(0.0, -130.0), "PHASE III: MOLTEN CORE!", Color("#D64B3A"))
	queue_redraw()


func tick_boss(
	delta: float,
	player_titan: TitanChassis,
	siege_mgr: SiegeAssaultManager,
	vfx: CombatVfxLayer
) -> void:
	if is_dead or player_titan == null or not is_instance_valid(player_titan):
		return
	if _hit_flash > 0.0:
		_hit_flash = maxf(0.0, _hit_flash - delta)
	for pk in PART_ORDER:
		if parts.has(pk):
			var p: Dictionary = parts[pk] as Dictionary
			if float(p["flash"]) > 0.0:
				p["flash"] = maxf(0.0, float(p["flash"]) - delta)

	# Movement slowed 55% if Boss Legs are destroyed, sped up in Phase 2/3!
	var leg_mult: float = 0.45 if is_part_destroyed("legs") else 1.0
	var phase_speed_mult: float = 1.0 + float(phase - 1) * 0.16
	var eff_speed: float = base_speed * leg_mult * phase_speed_mult
	var to_player: Vector2 = player_titan.global_position - global_position
	var dist: float = to_player.length()
	var hold_dist: float = 760.0 if phase < 3 else 560.0
	if dist > hold_dist:
		global_position += (to_player / dist) * eff_speed * delta
		_walk_phase = fmod(_walk_phase + delta * 3.2 * leg_mult, TAU)

	# Weapon Mounts bombardment (silenced if Weapon Mounts destroyed; weakened 45% if Boilers destroyed)
	var boiler_mult: float = 0.55 if is_part_destroyed("boilers") else 1.0
	var bridge_cd_mult: float = 1.35 if is_part_destroyed("bridge") else 1.0
	var blinded: bool = siege_mgr != null and siege_mgr.is_world_pos_flare_blinded(global_position)

	if not blinded and not is_part_destroyed("weapon_mounts") and dist <= 1650.0:
		_attack_timer -= delta
		if _attack_timer <= 0.0:
			_attack_timer = (3.4 / (1.0 + float(phase - 1) * 0.18)) * bridge_cd_mult
			var dmg: int = maxi(14, int(round(36.0 * difficulty_mult * boiler_mult)))
			player_titan.take_furnace_damage(dmg)
			player_titan.damage_titan_part("legs", int(round(float(dmg) * 0.45)))
			if vfx != null:
				vfx.spawn_artillery_shell(get_part_world_pos("weapon_mounts"), player_titan.global_position + Vector2(0.0, -34.0), accent_color, 130.0)
				vfx.spawn_damage_tick(player_titan.global_position + Vector2(0.0, -48.0), dmg, accent_color, true)
			AudioManager.play_sfx("cannon_fire")

	# Signature Move per Boss & Phase
	if not blinded and dist <= 1750.0:
		_sig_timer -= delta
		if _sig_timer <= 0.0:
			_sig_timer = (11.5 - float(phase - 1) * 1.8) * bridge_cd_mult
			signature_move_triggered.emit(boss_name, signature_move)
			var sig_dmg: int = maxi(20, int(round(58.0 * difficulty_mult * boiler_mult)))
			if player_titan.has_spiked_armor and boss_id == "iron_colossus":
				sig_dmg = int(round(float(sig_dmg) * 0.55))
			player_titan.take_furnace_damage(sig_dmg)
			player_titan.damage_titan_part("boilers", int(round(float(sig_dmg) * 0.5)))
			if vfx != null:
				vfx.spawn_banner_callout(global_position + Vector2(0.0, -148.0), signature_move.to_upper() + "!", accent_color)
				vfx.spawn_debris_burst(player_titan.global_position, 10, accent_color, Color("#F4EFE6"))
			if siege_mgr != null:
				if phase >= 2:
					siege_mgr.spawn_scaling_ladder(player_titan)
				if phase >= 3:
					siege_mgr.spawn_enemy_glider(global_position, player_titan.global_position)
			AudioManager.play_sfx("anchor_slam")

	queue_redraw()


func _draw() -> void:
	if is_dead:
		SpriteAtlasHelper.draw_sprite(self, "vfx_scorch_mark", Vector2.ZERO, 1.4, Color(1.0, 1.0, 1.0, 0.75))
		SpriteAtlasHelper.draw_sprite(self, "smoke_plume", Vector2(0.0, -32.0), 1.15, Color(1.0, 1.0, 1.0, 0.8))
		return
	var bob: float = -absf(sin(_walk_phase)) * 6.0
	SpriteAtlasHelper.draw_sprite(self, "enemy_titan_tier2", Vector2(0.0, -44.0 + bob), 1.32, Color("#FFE4C4") if _hit_flash > 0.0 else Color.WHITE)
	var hw: float = hull_half_width * 0.72
	var hh: float = hull_half_height * 0.72
	var top_p := Vector2(0.0, -hh + bob)
	var right_p := Vector2(hw, bob)
	var bot_p := Vector2(0.0, hh + bob)
	var left_p := Vector2(-hw, bob)
	var drop := Vector2(0.0, 74.0)

	# Colossal Weathered Dieselpunk Warlord Boss Hull with heavy ink outlines & brass trim
	draw_colored_polygon(PackedVector2Array([left_p, bot_p, bot_p + drop, left_p + drop]), Color("#1A1316"))
	draw_colored_polygon(PackedVector2Array([bot_p, right_p, right_p + drop, bot_p + drop]), Color("#130E11"))
	draw_colored_polygon(PackedVector2Array([top_p, right_p, bot_p, left_p]), Color("#26191D"))
	draw_polyline(PackedVector2Array([top_p, right_p, bot_p, left_p, top_p]), Color("#090A0D"), 7.0, true)
	draw_polyline(PackedVector2Array([top_p, right_p, bot_p, left_p, top_p]), accent_color, 3.2, true)
	draw_polyline(PackedVector2Array([left_p, left_p + drop, bot_p + drop, right_p + drop, right_p]), Color("#090A0D"), 5.5, true)
	draw_polyline(PackedVector2Array([left_p, left_p + drop, bot_p + drop, right_p + drop, right_p]), Color("#C88A6B", 0.78), 2.0, true)

	# Rising molten steam plumes & Phase II/III Storm-Glass crackle ring
	var bt_sec: float = float(Time.get_ticks_msec()) * 0.001
	for s_side in [-1.0, 1.0]:
		var st_f: float = fmod(bt_sec * 0.6 + (0.0 if s_side < 0.0 else 0.5), 1.0)
		var sp_pt := Vector2(s_side * hw * 0.45, -hh * 0.3 + bob - st_f * 52.0)
		draw_circle(sp_pt, lerpf(8.0, 20.0, st_f), Color("#F4EFE6", 0.22 * (1.0 - st_f)))
	if phase >= 2:
		draw_arc(Vector2(0.0, -20.0 + bob), 72.0 + sin(bt_sec * 6.0) * 6.0, 0.0, TAU, 32, Color("#5CCCE8", 0.52), 2.4, true)

	# Draw each of the 6 physical parts with live integrity + target reticle
	var font: Font = ThemeDB.fallback_font
	for pk in PART_ORDER:
		if not parts.has(pk):
			continue
		var p: Dictionary = parts[pk] as Dictionary
		var pos: Vector2 = (PART_OFFSETS.get(pk, Vector2.ZERO) as Vector2) + Vector2(0.0, bob)
		var dead_p: bool = bool(p["destroyed"])
		var fill_c: Color = Color("#181517") if dead_p else (Color("#F4EFE6") if float(p["flash"]) > 0.0 else (accent_color if pk == "heart_furnace" else Color("#342428")))
		var r: float = 28.0 if pk == "heart_furnace" else 20.0
		draw_circle(pos, r, fill_c)
		draw_arc(pos, r, 0.0, TAU, 18, Color("#F4EFE6", 0.9) if not dead_p else Color("#555054", 0.6), 2.2, true)
		if dead_p:
			# Smoking ruin ember
			draw_circle(pos + Vector2(0.0, -10.0), 10.0, Color("#241F1F", 0.55))
			draw_circle(pos + Vector2(2.0, -4.0), 5.0, Color("#E87A3E", 0.7))
		else:
			var frac: float = clampf(float(p["hp"]) / float(maxi(1, int(p["max_hp"]))), 0.0, 1.0)
			draw_rect(Rect2(pos + Vector2(-24.0, -r - 12.0), Vector2(48.0, 5.0)), Color("#141518", 0.92))
			draw_rect(Rect2(pos + Vector2(-23.0, -r - 11.0), Vector2(46.0 * frac, 3.0)), accent_color)
			if pk == targeted_part:
				draw_arc(pos, r + 8.0, 0.0, TAU, 20, Color("#5CCCE8", 0.95), 2.5, true)
		if font != null:
			var short_lbl: String = pk.replace("_", " ").to_upper()
			draw_string(font, pos + Vector2(-42.0, r + 12.0), short_lbl, HORIZONTAL_ALIGNMENT_CENTER, 84.0, 9, Color("#F4EFE6", 0.9 if not dead_p else 0.45))

	# Boss Banner (Name + Phase + Tap-Part Hint)
	if font != null:
		var b_rect := Rect2(-165.0, -hh - 68.0 + bob, 330.0, 34.0)
		draw_rect(b_rect, Color("#141518", 0.92))
		draw_rect(b_rect, accent_color, false, 2.0)
		draw_string(font, b_rect.position + Vector2(6.0, 14.0), "BOSS: %s • PHASE %d" % [boss_name.to_upper(), phase], HORIZONTAL_ALIGNMENT_CENTER, b_rect.size.x - 12.0, 11, Color("#F4EFE6"))
		draw_string(font, b_rect.position + Vector2(6.0, 28.0), "Tap any Boss Part to Focus (%s)" % targeted_part.replace("_", " ").to_upper(), HORIZONTAL_ALIGNMENT_CENTER, b_rect.size.x - 12.0, 9, accent_color)
