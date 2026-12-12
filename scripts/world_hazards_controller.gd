class_name WorldHazardsController
extends Node2D

signal ruin_discovered(ruin_index: int)
signal convoy_reached_gateway
signal convoy_destroyed
signal superweapon_detonated
signal superweapon_destroyed
signal wild_beast_slain(world_pos: Vector2)
signal traitor_spawn_requested(world_pos: Vector2)
signal status_alert_requested(msg: String)

var _weather_cfg: Dictionary = {}
var current_weather: String = "clear"
var active_twist: String = "none"
var is_night: bool = false
var _cycle_timer: float = 0.0
var _day_duration: float = 75.0
var _night_duration: float = 45.0
var _lightning_timer: float = 18.0
var _lightning_flash: float = 0.0

# Set pieces & mission twist entities
var avalanches: Array[Dictionary] = []
var _avalanche_spawn_timer: float = 14.0
var wild_beast: Dictionary = {} # { active, pos, hp, max_hp, speed, damage, atk_timer, flash }
var superweapon: Dictionary = {} # { active, pos, hp, max_hp, countdown, max_countdown, flash }
var escort_convoy: Dictionary = {} # { active, pos, hp, max_hp, speed, target_pos }
var ruin_sites: Array[Dictionary] = [] # { pos, index, discovered }
var _traitor_timer: float = 22.0
var _anim_t: float = 0.0


func reset_all() -> void:
	active_twist = "none"
	current_weather = "clear"
	is_night = false
	_cycle_timer = 0.0
	_lightning_flash = 0.0
	avalanches.clear()
	wild_beast.clear()
	superweapon.clear()
	escort_convoy.clear()
	ruin_sites.clear()
	queue_redraw()


func configure(weather_cfg: Dictionary) -> void:
	_weather_cfg = weather_cfg
	var dn_raw: Variant = weather_cfg.get("day_night", {})
	var dn: Dictionary = dn_raw if dn_raw is Dictionary else {}
	_day_duration = maxf(20.0, float(dn.get("day_duration_sec", 75.0)))
	_night_duration = maxf(15.0, float(dn.get("night_duration_sec", 45.0)))


func setup_mission_environment(
	biome_id: String,
	template_id: String,
	twist_id: String,
	titan_pos: Vector2,
	gateway_pos: Vector2
) -> void:
	active_twist = twist_id
	avalanches.clear()
	wild_beast.clear()
	superweapon.clear()
	escort_convoy.clear()
	ruin_sites.clear()
	_cycle_timer = 0.0
	_avalanche_spawn_timer = 12.0
	_traitor_timer = 20.0
	_lightning_flash = 0.0

	# Weather & Night initialization from biome + twist
	if twist_id == "storm":
		current_weather = "storm"
	elif biome_id == "ash_desert":
		current_weather = "sandstorm"
	elif biome_id == "glacial_ridge":
		current_weather = "blizzard"
	elif biome_id == "silver_peaks":
		current_weather = "storm"
	else:
		current_weather = "clear"
	is_night = (twist_id == "night")

	var sp_raw: Variant = _weather_cfg.get("set_pieces", {})
	var sp: Dictionary = sp_raw if sp_raw is Dictionary else {}

	if twist_id == "wild_beast":
		var wb_raw: Variant = sp.get("wild_beast", {})
		var wb: Dictionary = wb_raw if wb_raw is Dictionary else {}
		var b_hp: int = maxi(500, int(wb.get("hp", 1100)))
		wild_beast = {
			"active": true,
			"pos": titan_pos + Vector2(1150.0, -320.0),
			"hp": b_hp,
			"max_hp": b_hp,
			"speed": maxf(100.0, float(wb.get("speed", 170.0))),
			"damage": maxi(25, int(wb.get("damage", 55))),
			"atk_timer": 1.6,
			"flash": 0.0,
		}
		status_alert_requested.emit("SET PIECE: A Giant Wild Beast stalks the sector — slay it for salvage!")

	if twist_id == "superweapon_countdown" or template_id == "race":
		var sw_raw: Variant = sp.get("superweapon_countdown", {})
		var sw: Dictionary = sw_raw if sw_raw is Dictionary else {}
		var cd: float = maxf(60.0, float(sw.get("countdown_sec", 180.0)))
		superweapon = {
			"active": true,
			"pos": titan_pos.lerp(gateway_pos, 0.72) + Vector2(0.0, -180.0),
			"hp": 900,
			"max_hp": 900,
			"countdown": cd,
			"max_countdown": cd,
			"blast_damage": maxi(200, int(sw.get("blast_damage", 600))),
			"flash": 0.0,
		}
		status_alert_requested.emit("DOOMSDAY COUNTDOWN: %.0fs! Destroy the Superweapon Obelisk or finish fast!" % cd)

	if template_id == "escort":
		escort_convoy = {
			"active": true,
			"pos": titan_pos + Vector2(160.0, 120.0),
			"hp": 520,
			"max_hp": 520,
			"speed": 62.0,
			"target_pos": gateway_pos,
		}
		status_alert_requested.emit("ESCORT MISSION: Protect the Allied Supply Convoy to the Sector Gateway!")

	if template_id == "mystery":
		for r_i in range(3):
			var frac: float = 0.25 + float(r_i) * 0.24
			var r_pos: Vector2 = titan_pos.lerp(gateway_pos, frac) + Vector2(0.0, -240.0 if r_i % 2 == 0 else 220.0)
			ruin_sites.append({ "pos": r_pos, "index": r_i, "discovered": false })
		status_alert_requested.emit("MYSTERY EXPEDITION: March near Ancient Ruins to uncover Ruin Logs & Memory Fragments!")

	queue_redraw()


func set_weather_override(w_type: String, night_flag: bool) -> void:
	current_weather = w_type
	is_night = night_flag
	queue_redraw()


func get_weather_friction_mult() -> float:
	var wt_raw: Variant = _weather_cfg.get("weather_types", {})
	if wt_raw is Dictionary and (wt_raw as Dictionary).has(current_weather):
		var wd: Variant = (wt_raw as Dictionary)[current_weather]
		if wd is Dictionary:
			return clampf(float((wd as Dictionary).get("deck_friction_mult", 1.0)), 0.65, 1.0)
	return 1.0


func get_weather_status_text() -> String:
	var dn_tag: String = "NIGHT" if is_night else "DAY"
	var w_tag: String = current_weather.to_upper()
	if bool(superweapon.get("active", false)):
		return "%s • %s • DOOM %.0fs" % [dn_tag, w_tag, float(superweapon.get("countdown", 0.0))]
	return "%s • %s" % [dn_tag, w_tag]


func damage_hazard_near(world_pos: Vector2, max_range: float, dmg: int, vfx: CombatVfxLayer) -> bool:
	if bool(wild_beast.get("active", false)):
		var bp: Vector2 = wild_beast["pos"] as Vector2
		if bp.distance_to(world_pos) <= max_range:
			wild_beast["hp"] = maxi(0, int(wild_beast["hp"]) - dmg)
			wild_beast["flash"] = 0.16
			if vfx != null:
				vfx.spawn_damage_tick(bp + Vector2(0.0, -36.0), dmg, Color("#E87A3E"), int(wild_beast["hp"]) <= 0)
			if int(wild_beast["hp"]) <= 0:
				wild_beast["active"] = false
				if vfx != null:
					vfx.spawn_debris_burst(bp, 14, Color("#E87A3E"), Color("#F4EFE6"))
					vfx.spawn_banner_callout(bp, "BEAST SLAIN!", Color("#C88A6B"))
				wild_beast_slain.emit(bp)
			queue_redraw()
			return true

	if bool(superweapon.get("active", false)):
		var sp: Vector2 = superweapon["pos"] as Vector2
		if sp.distance_to(world_pos) <= max_range:
			superweapon["hp"] = maxi(0, int(superweapon["hp"]) - dmg)
			superweapon["flash"] = 0.16
			if vfx != null:
				vfx.spawn_damage_tick(sp + Vector2(0.0, -64.0), dmg, Color("#5CCCE8"), int(superweapon["hp"]) <= 0)
			if int(superweapon["hp"]) <= 0:
				superweapon["active"] = false
				if vfx != null:
					vfx.spawn_debris_burst(sp, 16, Color("#5CCCE8"), Color("#F4EFE6"))
					vfx.spawn_banner_callout(sp, "SUPERWEAPON DESTROYED!", Color("#5CCCE8"))
				superweapon_destroyed.emit()
			queue_redraw()
			return true
	return false


func tick_hazards(
	delta: float,
	titan: TitanChassis,
	player_units: Array,
	enemy_units: Array,
	vfx: CombatVfxLayer
) -> void:
	_anim_t += delta
	if _lightning_flash > 0.0:
		_lightning_flash = maxf(0.0, _lightning_flash - delta * 2.5)
	if titan == null or not is_instance_valid(titan):
		return

	# 1. Day/Night Cycle
	_cycle_timer += delta
	var cur_len: float = _night_duration if is_night else _day_duration
	if _cycle_timer >= cur_len and active_twist != "night":
		_cycle_timer = 0.0
		is_night = not is_night
		status_alert_requested.emit("NIGHTFALL — stealth threats harder to spot!" if is_night else "DAWN BREAKS — visibility restored!")

	# 2. Storm Lightning Strikes
	if current_weather == "storm":
		_lightning_timer -= delta
		if _lightning_timer <= 0.0:
			_lightning_timer = 18.0
			_lightning_flash = 0.85
			AudioManager.play_sfx("breacher_blast")
			var strike_p: Vector2 = titan.global_position + Vector2(randf_range(-420.0, 420.0), randf_range(-240.0, 240.0))
			if vfx != null:
				vfx.spawn_debris_burst(strike_p, 8, Color("#5CCCE8"), Color("#F4EFE6"))
				vfx.spawn_banner_callout(strike_p, "LIGHTNING!", Color("#5CCCE8"))

	# 3. Avalanche / Earthquake Set Piece
	if active_twist == "avalanche":
		_avalanche_spawn_timer -= delta
		if _avalanche_spawn_timer <= 0.0:
			_avalanche_spawn_timer = 16.0
			var av_raw: Variant = (_weather_cfg.get("set_pieces", {}) as Dictionary).get("avalanche", {}) if _weather_cfg.get("set_pieces", {}) is Dictionary else {}
			var av_cfg: Dictionary = av_raw if av_raw is Dictionary else {}
			avalanches.append({
				"pos": titan.global_position + Vector2(randf_range(-160.0, 160.0), randf_range(-90.0, 90.0)),
				"timer": maxf(3.0, float(av_cfg.get("warning_sec", 5.0))),
				"radius": maxf(160.0, float(av_cfg.get("radius_px", 260.0))),
				"damage": maxi(50, int(av_cfg.get("damage", 120))),
			})
			status_alert_requested.emit("AVALANCHE WARNING! Move your Titan out of the red impact zone!")

	for i in range(avalanches.size() - 1, -1, -1):
		var av: Dictionary = avalanches[i]
		av["timer"] = float(av["timer"]) - delta
		if float(av["timer"]) <= 0.0:
			var ap: Vector2 = av["pos"] as Vector2
			if titan.global_position.distance_to(ap) <= float(av["radius"]):
				var dmg: int = int(av["damage"])
				titan.damage_titan_part("legs", dmg)
				titan.take_furnace_damage(int(round(float(dmg) * 0.5)))
				if vfx != null:
					vfx.spawn_damage_tick(ap, dmg, Color("#D64B3A"), true)
			if vfx != null:
				vfx.spawn_debris_burst(ap, 14, Color("#C88A6B"), Color("#F4EFE6"))
				if vfx.has_method("spawn_explosion"):
					vfx.spawn_explosion(ap, 1.1)
			AudioManager.play_sfx("explosion_heavy", 1.0)
			avalanches.remove_at(i)

	# 4. Traitor on Deck Twist
	if active_twist == "traitor_on_deck":
		_traitor_timer -= delta
		if _traitor_timer <= 0.0:
			_traitor_timer = 26.0
			traitor_spawn_requested.emit(titan.global_position + Vector2(randf_range(-90.0, 90.0), -24.0))
			status_alert_requested.emit("TRAITOR ON DECK! A saboteur revealed themselves near your Furnace!")

	# 5. Giant Wild Beast Set Piece
	if bool(wild_beast.get("active", false)):
		wild_beast["flash"] = maxf(0.0, float(wild_beast["flash"]) - delta)
		var bp: Vector2 = wild_beast["pos"] as Vector2
		var to_t: Vector2 = titan.global_position - bp
		var d: float = to_t.length()
		if d > 280.0:
			wild_beast["pos"] = bp + (to_t / d) * float(wild_beast["speed"]) * delta
		else:
			wild_beast["atk_timer"] = float(wild_beast["atk_timer"]) - delta
			if float(wild_beast["atk_timer"]) <= 0.0:
				wild_beast["atk_timer"] = 2.4
				var bdmg: int = int(wild_beast["damage"])
				titan.damage_titan_part("legs", bdmg)
				titan.take_furnace_damage(int(round(float(bdmg) * 0.6)))
				if vfx != null:
					vfx.spawn_damage_tick(bp + Vector2(0.0, -30.0), bdmg, Color("#D64B3A"), true)
				AudioManager.play_sfx("anchor_slam")
		# Player units & turrets can damage the Wild Beast
		for pu in player_units:
			if is_instance_valid(pu) and not pu.is_dead and pu.global_position.distance_to(bp) <= maxf(pu.attack_range, 110.0):
				if randf() < delta * 1.4:
					damage_hazard_near(pu.global_position, maxf(pu.attack_range, 120.0), maxi(14, pu.attack_damage), vfx)

	# 6. Superweapon Countdown Set Piece
	if bool(superweapon.get("active", false)):
		superweapon["flash"] = maxf(0.0, float(superweapon["flash"]) - delta)
		superweapon["countdown"] = maxf(0.0, float(superweapon["countdown"]) - delta)
		var swp: Vector2 = superweapon["pos"] as Vector2
		for pu in player_units:
			if is_instance_valid(pu) and not pu.is_dead and pu.global_position.distance_to(swp) <= maxf(pu.attack_range, 120.0):
				if randf() < delta * 1.3:
					damage_hazard_near(pu.global_position, maxf(pu.attack_range, 130.0), maxi(16, pu.attack_damage), vfx)
		if float(superweapon["countdown"]) <= 0.0:
			superweapon["active"] = false
			titan.take_furnace_damage(int(superweapon["blast_damage"]))
			if vfx != null and vfx.has_method("spawn_explosion"):
				vfx.spawn_explosion(swp, 1.8)
			AudioManager.play_sfx("explosion_heavy", 1.25)
			superweapon_detonated.emit()

	# 7. Allied Supply Convoy (Escort Template)
	if bool(escort_convoy.get("active", false)):
		var cp: Vector2 = escort_convoy["pos"] as Vector2
		var tgt: Vector2 = escort_convoy["target_pos"] as Vector2
		var diff: Vector2 = tgt - cp
		var d: float = diff.length()
		if d <= 120.0:
			escort_convoy["active"] = false
			AudioManager.play_sfx("salvage_collect")
			convoy_reached_gateway.emit()
		else:
			escort_convoy["pos"] = cp + (diff / d) * float(escort_convoy["speed"]) * delta
		for eu in enemy_units:
			if is_instance_valid(eu) and not eu.is_dead and eu.global_position.distance_to(cp) <= 130.0:
				if randf() < delta * 1.2:
					escort_convoy["hp"] = maxi(0, int(escort_convoy["hp"]) - maxi(10, eu.attack_damage))
					if int(escort_convoy["hp"]) <= 0:
						escort_convoy["active"] = false
						AudioManager.play_sfx("explosion_heavy", 1.0)
						convoy_destroyed.emit()
						break

	# 8. Ancient Ruin Sites (Mystery Template)
	for rs in ruin_sites:
		if bool(rs["discovered"]):
			continue
		if titan.global_position.distance_to(rs["pos"] as Vector2) <= 380.0:
			rs["discovered"] = true
			AudioManager.play_sfx("salvage_collect")
			ruin_discovered.emit(int(rs["index"]))

	queue_redraw()


func _draw() -> void:
	var font: Font = ThemeDB.fallback_font

	# Avalanche warning circles
	for av in avalanches:
		var p: Vector2 = to_local(av["pos"] as Vector2)
		var r: float = float(av["radius"])
		draw_circle(p, r, Color("#D64B3A", 0.16))
		draw_arc(p, r, 0.0, TAU, 32, Color("#F4EFE6", 0.9), 2.5, true)
		SpriteAtlasHelper.draw_sprite(self, "smoke_plume", p + Vector2(0.0, -14.0), 0.72, Color(1.0, 1.0, 1.0, 0.5))
		if font != null:
			draw_string(font, p + Vector2(-70.0, 4.0), "AVALANCHE %.1fs!" % float(av["timer"]), HORIZONTAL_ALIGNMENT_CENTER, 140.0, 12, Color("#F4EFE6"))

	# Ancient Ruin Sites
	for rs in ruin_sites:
		var p: Vector2 = to_local(rs["pos"] as Vector2)
		var done: bool = bool(rs["discovered"])
		var col: Color = Color("#5CCCE8", 0.45 if done else 0.92)
		draw_circle(p, 38.0, Color("#141518", 0.78))
		draw_arc(p, 38.0, 0.0, TAU, 20, col, 2.5, true)
		if not SpriteAtlasHelper.draw_sprite(self, "salvage_scrap_pile", p + Vector2(0.0, -6.0), 0.78, Color(1.0, 1.0, 1.0, 0.6 if done else 1.0)):
			draw_rect(Rect2(p + Vector2(-12.0, -28.0), Vector2(24.0, 34.0)), Color("#2A3038"))
			draw_rect(Rect2(p + Vector2(-12.0, -28.0), Vector2(24.0, 34.0)), col, false, 1.8)
		if font != null:
			draw_string(font, p + Vector2(-56.0, -36.0), "RUIN EXPLORED" if done else "ANCIENT RUIN", HORIZONTAL_ALIGNMENT_CENTER, 112.0, 10, Color("#F4EFE6"))

	# Allied Escort Convoy
	if bool(escort_convoy.get("active", false)):
		var cp: Vector2 = to_local(escort_convoy["pos"] as Vector2)
		if not SpriteAtlasHelper.draw_sprite(self, "supply_crate", cp + Vector2(-16.0, -8.0), 0.72):
			draw_rect(Rect2(cp + Vector2(-28.0, -24.0), Vector2(56.0, 26.0)), Color("#2A322D"))
			draw_rect(Rect2(cp + Vector2(-28.0, -24.0), Vector2(56.0, 26.0)), Color("#7CC49E"), false, 2.2)
		SpriteAtlasHelper.draw_sprite(self, "supply_repair_kit", cp + Vector2(18.0, -6.0), 0.58)
		SpriteAtlasHelper.draw_sprite(self, "supply_ammo_crate", cp + Vector2(0.0, 4.0), 0.56)
		var c_frac: float = float(escort_convoy["hp"]) / float(maxi(1, int(escort_convoy["max_hp"])))
		draw_rect(Rect2(cp + Vector2(-26.0, -34.0), Vector2(52.0, 6.0)), Color("#141518", 0.9))
		draw_rect(Rect2(cp + Vector2(-25.0, -33.0), Vector2(50.0 * c_frac, 4.0)), Color("#7CC49E"))
		if font != null:
			draw_string(font, cp + Vector2(-46.0, -40.0), "ALLY CONVOY", HORIZONTAL_ALIGNMENT_CENTER, 92.0, 10, Color("#F4EFE6"))

	# Giant Wild Beast
	if bool(wild_beast.get("active", false)):
		var bp: Vector2 = to_local(wild_beast["pos"] as Vector2)
		var fill: Color = Color("#F4EFE6") if float(wild_beast["flash"]) > 0.0 else Color("#4E2C22")
		draw_circle(bp + Vector2(0.0, -24.0), 42.0, fill)
		draw_arc(bp + Vector2(0.0, -24.0), 42.0, 0.0, TAU, 22, Color("#E87A3E"), 3.0, true)
		var b_frac: float = float(wild_beast["hp"]) / float(maxi(1, int(wild_beast["max_hp"])))
		draw_rect(Rect2(bp + Vector2(-38.0, -78.0), Vector2(76.0, 7.0)), Color("#141518", 0.9))
		draw_rect(Rect2(bp + Vector2(-37.0, -77.0), Vector2(74.0 * b_frac, 5.0)), Color("#E87A3E"))
		if font != null:
			draw_string(font, bp + Vector2(-60.0, -86.0), "WILD BEAST", HORIZONTAL_ALIGNMENT_CENTER, 120.0, 11, Color("#F4EFE6"))

	# Superweapon Obelisk
	if bool(superweapon.get("active", false)):
		var sp: Vector2 = to_local(superweapon["pos"] as Vector2)
		var fill: Color = Color("#F4EFE6") if float(superweapon["flash"]) > 0.0 else Color("#1D2430")
		var ob := PackedVector2Array([sp + Vector2(0.0, -110.0), sp + Vector2(26.0, 0.0), sp + Vector2(-26.0, 0.0)])
		draw_colored_polygon(ob, fill)
		draw_polyline(PackedVector2Array([ob[0], ob[1], ob[2], ob[0]]), Color("#5CCCE8"), 2.5, true)
		draw_circle(sp + Vector2(0.0, -88.0), 14.0 + sin(_anim_t * 6.0) * 4.0, Color("#5CCCE8", 0.7))
		SpriteAtlasHelper.draw_sprite(self, "vfx_fire_persistent", sp + Vector2(0.0, -14.0), 0.72, Color(1.0, 1.0, 1.0, 0.75))
		if font != null:
			draw_string(font, sp + Vector2(-78.0, -124.0), "DOOM OBELISK %.0fs" % float(superweapon["countdown"]), HORIZONTAL_ALIGNMENT_CENTER, 156.0, 11, Color("#F4EFE6"))
