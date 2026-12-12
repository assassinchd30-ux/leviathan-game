class_name TitanChassis
extends Node2D

enum AnchorState {
	RAISED,
	DROPPING,
	ANCHORED,
	RECALLING,
	RAISING,
}

signal coal_changed(current_coal: float, max_coal: float)
signal lumber_changed(total_lumber: int)
signal planks_changed(total_planks: int)
signal ore_changed(total_ore: int)
signal steel_changed(total_steel: int)
signal relics_changed(total_relics: int)
signal furnace_upgraded(new_tier: int, tier_name: String)
signal deck_floors_changed(unlocked_count: int, active_idx: int)
signal logistics_changed
signal worker_promoted(slot_index: int, new_title: String)
signal crew_economy_changed(current_food: float, max_food_val: float, total_eggs: int, total_forage: int, current_morale: float, max_morale_val: float)
signal crew_speech_event(event_key: String)
signal balance_changed(port_tons: float, starboard_tons: float, normalized_balance: float, speed_penalty_ratio: float)
signal out_of_coal
signal destination_reached
signal movement_halted
signal walk_blocked_anchored
signal walk_blocked_grappled
signal player_furnace_destroyed
signal area_cleared
signal anchor_state_changed(new_state: AnchorState)
signal footstep_landed(left_foot_world: Vector2, right_foot_world: Vector2)
signal weapon_operator_changed(weapon_id: String, is_alive: bool)
signal titan_parts_changed
signal worker_killed_in_field(world_pos: Vector2)
signal terrain_impact(world_pos: Vector2, kind: String, intensity: float)
signal terrain_blocked(blocker_kind: String)

const WORLD_CONFIG_PATH: String = "res://data/world_config.json"
const TITAN_CONFIG_PATH: String = "res://data/titan_config.json"
const ANCHOR_CONFIG_PATH: String = "res://data/anchor_config.json"
const HARVEST_CONFIG_PATH: String = "res://data/harvest_config.json"
const BUILDINGS_CONFIG_PATH: String = "res://data/buildings_config.json"
const CREW_ECONOMY_CONFIG_PATH: String = "res://data/crew_economy_config.json"
const INDUSTRY_CREW_CONFIG_PATH: String = "res://data/industry_crew_config.json"
const DIPLOMACY_CONFIG_PATH: String = "res://data/diplomacy_upgrades_config.json"
const DECK_EXPANSION_CONFIG_PATH: String = "res://data/deck_expansion_config.json"
const LOGISTICS_HOUSING_CONFIG_PATH: String = "res://data/logistics_housing_config.json"
const WEAPONS_CONFIG_PATH: String = "res://data/weapons.json"
const STRUCTURES_CONFIG_PATH: String = "res://data/structures.json"

var deck_elevation_y: float = -52.0
var hull_padding: float = 48.0
var hull_thickness: float = 68.0
var leg_spread_x: float = 140.0
var leg_drop_y: float = 155.0
var leg_width: float = 40.0

var titan_tier: int = 1
var shadows_enabled: bool = true

# Step 2 (Section 10): Physical Titan Sub-Parts (legs slow movement, boilers cut fuel efficiency)
var _structures_master_cfg: Dictionary = {}
var legs_max_hp: int = 420
var legs_hp: int = 420
var boilers_max_hp: int = 380
var boilers_hp: int = 380
var hull_armor_max_hp: int = 500
var hull_armor_hp: int = 500
var damaged_legs_max_speed_penalty: float = 0.42
var damaged_boilers_max_fuel_penalty: float = 0.65
var roaming_workers_active: bool = false
var visible_squad_count: int = 0
var _worker_dropoff_provider: Callable = Callable()

# Step 3 (Section 8): Hull Defenses, Heart Surge Overdrive & Stomp-and-Shake
var has_spiked_armor: bool = false
var has_steam_vents: bool = false
var has_reinforced_legs: bool = false
var heart_surge_active: bool = false
var heart_surge_timer: float = 0.0
var heart_overheat_timer: float = 0.0
var heart_surge_cooldown: float = 0.0
var stomp_cooldown: float = 0.0
var _steam_vent_timer: float = 6.0
var _utility_pulse_timer: float = 1.0

# Step 1: Main Cannon & Twin Harpoons visible crew operators + Ram Charge
var _weapons_cfg: Dictionary = {}
var main_cannon_op_max_hp: int = 115
var main_cannon_op_hp: int = 115
var main_cannon_op_alive: bool = true
var main_cannon_op_replace_sec: float = 6.5
var main_cannon_op_replace_timer: float = 0.0
var main_cannon_aim_angle: float = 0.0
var main_cannon_recoil: float = 0.0
var main_cannon_cooldown: float = 0.0
var main_cannon_flash: float = 0.0
var main_cannon_is_hero: bool = false

var harpoon_op_max_hp: int = 105
var harpoon_op_hp: int = 105
var harpoon_op_alive: bool = true
var harpoon_op_replace_sec: float = 6.0
var harpoon_op_replace_timer: float = 0.0
var harpoon_aim_angle: float = 0.0
var harpoon_is_hero: bool = false

var is_ram_charging: bool = false
var _ram_timer: float = 0.0
var _ram_cooldown: float = 0.0
var _ram_dir: Vector2 = Vector2.RIGHT
var _ram_speed_mult: float = 2.65
var _ram_impact_cooldown: float = 0.0
var _ram_hit_enemy: bool = false
var _ram_hit_fortress: bool = false
var _terrain_crush_timer: float = 0.0
var _terrain_stall_timer: float = 0.0
var _terrain_blocked_alert_cd: float = 0.0
var _last_crush_world_pos: Vector2 = Vector2(INF, INF)

var coal: float = 100.0
var max_coal: float = 100.0
var lumber: int = 0
var planks: int = 0
var ore: int = 0
var steel: int = 0
var relics: int = 0
var base_max_lumber: int = 120
var base_max_planks: int = 60
var base_max_ore: int = 80
var base_max_steel: int = 40
var base_max_food: float = 100.0
var max_lumber: int = 120
var max_planks: int = 60
var max_ore: int = 80
var max_steel: int = 40
var base_worker_cap: int = 3
var max_workers: int = 3
var base_squad_cap: int = 4
var max_squad: int = 4
var worker_induct_lumber_cost: int = 12
var worker_induct_food_cost: float = 15.0
var has_marketplace: bool = false
var furnace_tier: int = 1
var furnace_coal_burn_multiplier: float = 1.0
var _furnace_tiers: Array[Dictionary] = []
var unlocked_floors: int = 1
var active_floor: int = 0
var _expansion_floors: Array[Dictionary] = []
var story_move_speed_multiplier: float = 1.0
var story_production_bonus: int = 0
var story_morale_floor: float = 0.0
var move_speed: float = 180.0
var coal_burn_per_sec: float = 5.0
var sector_coal_burn_multiplier: float = 1.0
var xp_per_harvest_trip: int = 14
var xp_per_sector_survived: int = 35
var _veteran_tiers: Array[Dictionary] = []
var _worker_roster: Array[Dictionary] = []
var arrival_threshold_px: float = 10.0
var leg_cycle_speed: float = 4.2
var leg_stride_x: float = 38.0
var leg_lift_y: float = 24.0
var hull_bob_amplitude: float = 5.0
var alert_duration_sec: float = 2.6
var tree_clearance_px: float = 68.0

var walk_bounds_left: float = -1550.0
var walk_bounds_top: float = -1000.0
var walk_bounds_right: float = 1550.0
var walk_bounds_bottom: float = 1000.0

# Anchor, ramp, and worker parameters loaded from /data/anchor_config.json
var worker_count: int = 3
var worker_walk_speed: float = 155.0
var worker_spawn_interval_sec: float = 0.22
var ramp_deploy_duration_sec: float = 0.65
var anchor_drop_duration_sec: float = 0.55
var ramp_length: float = 185.0
var ramp_width: float = 66.0
var anchor_drop_depth: float = 155.0
var worker_clearing_offsets: Array[Vector2] = [
	Vector2(-125.0, 48.0),
	Vector2(0.0, 72.0),
	Vector2(125.0, 48.0),
]

# Harvest parameters loaded from /data/harvest_config.json
var anchor_harvest_radius: float = 920.0
var _harvest_config: Dictionary = {}
var _range_ring_color: Color = Color("#C88A6B", 0.18)

# Building & Port/Starboard balance parameters loaded from /data/buildings_config.json & /data/crew_economy_config.json
var demolish_refund_ratio: float = 0.5
var _building_configs: Dictionary = {}
var max_imbalance_tons: float = 36.0
var tilt_threshold_tons: float = 6.0
var max_tilt_degrees: float = 4.8
var max_speed_penalty_ratio: float = 0.45
var tilt_smoothing: float = 6.5

# Crew food, pantry, and morale parameters loaded from /data/crew_economy_config.json
var food: float = 40.0
var max_food: float = 100.0
var eggs: int = 2
var forage: int = 4
var morale: float = 75.0
var max_morale: float = 100.0
var hunger_drain_per_sec: float = 0.65
var ration_food_value: float = 18.0
var ration_morale_bonus: float = 8.0
var hungry_morale_drain_per_sec: float = 1.8
var fed_morale_regen_per_sec: float = 0.25
var starving_worker_speed_multiplier: float = 0.55
var high_morale_threshold: float = 80.0
var high_morale_worker_bonus: float = 1.15
var forage_per_timber_trip: int = 2
var low_coal_threshold: float = 25.0

var port_weight_tons: float = 0.0
var starboard_weight_tons: float = 0.0
var speed_penalty_ratio: float = 0.0

var is_marching: bool = false
var target_position: Vector2 = Vector2.ZERO
var anchor_state: AnchorState = AnchorState.RAISED

var _shadow_color: Color = Color("#0B0C0E", 0.5)
var _hull_top: Color = Color("#1F2228")
var _hull_side_left: Color = Color("#181A1F")
var _hull_side_right: Color = Color("#131519")
var _hull_outline: Color = Color("#F4EFE6", 0.85)
var _hull_accent: Color = Color("#C88A6B")
var _leg_fill: Color = Color("#23272F")
var _leg_dark: Color = Color("#171A20")
var _leg_joint: Color = Color("#C88A6B")

var _anchor_colors: Dictionary = {}
var _anchor_iron: Color = Color("#2B2F38")
var _anchor_dark: Color = Color("#191C22")
var _anchor_outline: Color = Color("#F4EFE6")
var _anchor_accent: Color = Color("#C88A6B")
var _ramp_deck: Color = Color("#262A32")
var _ramp_tread: Color = Color("#1A1D24")
var _ramp_rail: Color = Color("#C88A6B")
var _ramp_outline: Color = Color("#F4EFE6")

var _deck_half_w: float = 768.0
var _deck_half_h: float = 384.0
var _mounted_deck: IsoDeckGrid = null
var _deck_base_local_pos: Vector2 = Vector2.ZERO
var _building_container: Node2D = null
var _worker_container: Node2D = null
var _forest_ground: TimberForestGround = null

var _walk_phase: float = 0.0
var _walk_blend: float = 0.0
var _move_dir: Vector2 = Vector2.RIGHT

var _anchor_progress: float = 0.0
var _ramp_progress: float = 0.0
var _active_workers: Array[DeckWorker] = []
var _deck_civilians: Array[DeckCivilian] = []
var civilian_count: int = 2
var max_civilians: int = 8
var _mud_trail_cooldown: float = 0.0
var current_terrain_type: String = "open"
var _placed_buildings: Array[DeckBuilding] = []
var _pending_worker_spawns: int = 0
var _spawn_index: int = 0
var _spawn_cooldown: float = 0.0
var _area_cleared_notified: bool = false
var _target_tilt_rad: float = 0.0
var is_grappled: bool = false
var furnace_max_hp: int = 600
var furnace_hp: int = 600
var _furnace_hit_flash: float = 0.0
var _show_harpoon_ring: bool = false
var _harpoon_ring_radius: float = 1600.0
var _harpoon_ring_color: Color = Color("#C88A6B", 0.28)
var _last_step_half: int = -1
var _anchor_slam_played: bool = false
var _last_emitted_food_int: int = -1
var _last_emitted_morale_int: int = -1
var _low_coal_notified: bool = false
var _hungry_notified: bool = false
var _heavy_tilt_notified: bool = false


func _ready() -> void:
	load_config()
	target_position = position


func load_config() -> void:
	var root: Dictionary = _read_json_dict(WORLD_CONFIG_PATH)
	var titan_raw: Variant = root.get("titan", {})
	var titan: Dictionary = titan_raw if titan_raw is Dictionary else {}

	var pos_raw: Variant = titan.get("position", [0.0, 0.0])
	if pos_raw is Array and (pos_raw as Array).size() >= 2:
		var pos_arr: Array = pos_raw as Array
		position = Vector2(float(pos_arr[0]), float(pos_arr[1]))

	deck_elevation_y = float(titan.get("deck_elevation_y", deck_elevation_y))
	hull_padding = maxf(8.0, float(titan.get("hull_padding", hull_padding)))
	hull_thickness = maxf(16.0, float(titan.get("hull_thickness", hull_thickness)))
	leg_spread_x = maxf(40.0, float(titan.get("leg_spread_x", leg_spread_x)))
	leg_drop_y = maxf(40.0, float(titan.get("leg_drop_y", leg_drop_y)))
	leg_width = maxf(12.0, float(titan.get("leg_width", leg_width)))

	var colors_raw: Variant = titan.get("colors", {})
	var colors: Dictionary = colors_raw if colors_raw is Dictionary else {}

	var shadow_alpha: float = clampf(float(colors.get("shadow_alpha", 0.5)), 0.0, 1.0)
	_shadow_color = Color(str(colors.get("shadow", "#0B0C0E")), shadow_alpha)
	_hull_top = Color(str(colors.get("hull_top", "#1F2228")))
	_hull_side_left = Color(str(colors.get("hull_side_left", "#181A1F")))
	_hull_side_right = Color(str(colors.get("hull_side_right", "#131519")))

	var outline_alpha: float = clampf(float(colors.get("hull_outline_alpha", 0.85)), 0.0, 1.0)
	_hull_outline = Color(str(colors.get("hull_outline", "#F4EFE6")), outline_alpha)
	_hull_accent = Color(str(colors.get("hull_accent", "#C88A6B")))
	_leg_fill = Color(str(colors.get("leg_fill", "#23272F")))
	_leg_dark = Color(str(colors.get("leg_dark", "#171A20")))
	_leg_joint = Color(str(colors.get("leg_joint", "#C88A6B")))

	# Movement & Coal fuel config
	var fuel_cfg: Dictionary = _read_json_dict(TITAN_CONFIG_PATH)
	max_coal = maxf(1.0, float(fuel_cfg.get("max_coal", max_coal)))
	coal = clampf(float(fuel_cfg.get("starting_coal", max_coal)), 0.0, max_coal)
	move_speed = maxf(10.0, float(fuel_cfg.get("move_speed", move_speed)))
	coal_burn_per_sec = maxf(0.0, float(fuel_cfg.get("coal_burn_per_sec", coal_burn_per_sec)))
	arrival_threshold_px = maxf(2.0, float(fuel_cfg.get("arrival_threshold_px", arrival_threshold_px)))
	leg_cycle_speed = maxf(0.5, float(fuel_cfg.get("leg_cycle_speed", leg_cycle_speed)))
	leg_stride_x = maxf(4.0, float(fuel_cfg.get("leg_stride_x", leg_stride_x)))
	leg_lift_y = maxf(2.0, float(fuel_cfg.get("leg_lift_y", leg_lift_y)))
	hull_bob_amplitude = maxf(0.0, float(fuel_cfg.get("hull_bob_amplitude", hull_bob_amplitude)))
	alert_duration_sec = maxf(0.5, float(fuel_cfg.get("alert_duration_sec", alert_duration_sec)))
	tree_clearance_px = maxf(16.0, float(fuel_cfg.get("tree_clearance_px", tree_clearance_px)))

	var bounds_raw: Variant = fuel_cfg.get("walk_bounds", {})
	var bounds: Dictionary = bounds_raw if bounds_raw is Dictionary else {}
	walk_bounds_left = float(bounds.get("left", walk_bounds_left))
	walk_bounds_top = float(bounds.get("top", walk_bounds_top))
	walk_bounds_right = float(bounds.get("right", walk_bounds_right))
	walk_bounds_bottom = float(bounds.get("bottom", walk_bounds_bottom))

	# Anchor, boarding ramp, and worker deployment config
	var anchor_cfg: Dictionary = _read_json_dict(ANCHOR_CONFIG_PATH)
	worker_count = maxi(1, int(anchor_cfg.get("worker_count", worker_count)))
	worker_walk_speed = maxf(20.0, float(anchor_cfg.get("worker_walk_speed", worker_walk_speed)))
	worker_spawn_interval_sec = maxf(0.05, float(anchor_cfg.get("worker_spawn_interval_sec", worker_spawn_interval_sec)))
	ramp_deploy_duration_sec = maxf(0.15, float(anchor_cfg.get("ramp_deploy_duration_sec", ramp_deploy_duration_sec)))
	anchor_drop_duration_sec = maxf(0.15, float(anchor_cfg.get("anchor_drop_duration_sec", anchor_drop_duration_sec)))
	ramp_length = maxf(60.0, float(anchor_cfg.get("ramp_length", ramp_length)))
	ramp_width = maxf(28.0, float(anchor_cfg.get("ramp_width", ramp_width)))
	anchor_drop_depth = maxf(60.0, float(anchor_cfg.get("anchor_drop_depth", anchor_drop_depth)))

	var offsets_raw: Variant = anchor_cfg.get("worker_clearing_offsets", [])
	if offsets_raw is Array and not (offsets_raw as Array).is_empty():
		var loaded_offsets: Array[Vector2] = []
		for entry in offsets_raw as Array:
			if entry is Array and (entry as Array).size() >= 2:
				var pair: Array = entry as Array
				loaded_offsets.append(Vector2(float(pair[0]), float(pair[1])))
		if not loaded_offsets.is_empty():
			worker_clearing_offsets = loaded_offsets

	var a_colors_raw: Variant = anchor_cfg.get("colors", {})
	_anchor_colors = a_colors_raw if a_colors_raw is Dictionary else {}
	_anchor_iron = Color(str(_anchor_colors.get("anchor_iron", "#2B2F38")))
	_anchor_dark = Color(str(_anchor_colors.get("anchor_dark", "#191C22")))
	_anchor_outline = Color(str(_anchor_colors.get("anchor_outline", "#F4EFE6")))
	_anchor_accent = Color(str(_anchor_colors.get("anchor_accent", "#C88A6B")))
	_ramp_deck = Color(str(_anchor_colors.get("ramp_deck", "#262A32")))
	_ramp_tread = Color(str(_anchor_colors.get("ramp_tread", "#1A1D24")))
	_ramp_rail = Color(str(_anchor_colors.get("ramp_rail", "#C88A6B")))
	_ramp_outline = Color(str(_anchor_colors.get("ramp_outline", "#F4EFE6")))

	# Lumber harvesting config
	_harvest_config = _read_json_dict(HARVEST_CONFIG_PATH)
	lumber = maxi(0, int(_harvest_config.get("starting_lumber", lumber)))
	anchor_harvest_radius = maxf(180.0, float(_harvest_config.get("anchor_harvest_radius", anchor_harvest_radius)))
	var h_colors_raw: Variant = _harvest_config.get("colors", {})
	var h_colors: Dictionary = h_colors_raw if h_colors_raw is Dictionary else {}
	var ring_alpha: float = clampf(float(h_colors.get("range_ring_alpha", 0.18)), 0.0, 1.0)
	_range_ring_color = Color(str(h_colors.get("range_ring", "#C88A6B")), ring_alpha)

	# Deck buildings & Port/Starboard balance config
	var bldg_root: Dictionary = _read_json_dict(BUILDINGS_CONFIG_PATH)
	planks = maxi(0, int(bldg_root.get("starting_planks", planks)))
	demolish_refund_ratio = clampf(float(bldg_root.get("demolish_refund_ratio", demolish_refund_ratio)), 0.0, 1.0)

	_building_configs.clear()
	var buildings_raw: Variant = bldg_root.get("buildings", {})
	if buildings_raw is Dictionary:
		for k in (buildings_raw as Dictionary).keys():
			var entry: Variant = (buildings_raw as Dictionary)[k]
			if entry is Dictionary:
				_building_configs[str(k)] = (entry as Dictionary).duplicate(true)

	var bal_raw: Variant = bldg_root.get("balance", {})
	var bal: Dictionary = bal_raw if bal_raw is Dictionary else {}
	max_imbalance_tons = maxf(1.0, float(bal.get("max_imbalance_tons", max_imbalance_tons)))
	tilt_threshold_tons = maxf(0.0, float(bal.get("tilt_threshold_tons", tilt_threshold_tons)))
	max_tilt_degrees = clampf(float(bal.get("max_tilt_degrees", max_tilt_degrees)), 0.0, 12.0)
	max_speed_penalty_ratio = clampf(float(bal.get("max_speed_penalty_ratio", max_speed_penalty_ratio)), 0.0, 0.85)
	tilt_smoothing = maxf(1.0, float(bal.get("tilt_smoothing", tilt_smoothing)))

	# Crew food, poultry/kitchen supply chain, and morale config
	var crew_cfg: Dictionary = _read_json_dict(CREW_ECONOMY_CONFIG_PATH)
	max_food = maxf(10.0, float(crew_cfg.get("max_food", max_food)))
	food = clampf(float(crew_cfg.get("starting_food", food)), 0.0, max_food)
	eggs = maxi(0, int(crew_cfg.get("starting_eggs", eggs)))
	forage = maxi(0, int(crew_cfg.get("starting_forage", forage)))
	max_morale = maxf(10.0, float(crew_cfg.get("max_morale", max_morale)))
	morale = clampf(float(crew_cfg.get("starting_morale", morale)), 0.0, max_morale)
	hunger_drain_per_sec = maxf(0.0, float(crew_cfg.get("hunger_drain_per_sec", hunger_drain_per_sec)))
	ration_food_value = maxf(1.0, float(crew_cfg.get("ration_food_value", ration_food_value)))
	ration_morale_bonus = maxf(0.0, float(crew_cfg.get("ration_morale_bonus", ration_morale_bonus)))
	hungry_morale_drain_per_sec = maxf(0.0, float(crew_cfg.get("hungry_morale_drain_per_sec", hungry_morale_drain_per_sec)))
	fed_morale_regen_per_sec = maxf(0.0, float(crew_cfg.get("fed_morale_regen_per_sec", fed_morale_regen_per_sec)))
	starving_worker_speed_multiplier = clampf(float(crew_cfg.get("starving_worker_speed_multiplier", starving_worker_speed_multiplier)), 0.25, 1.0)
	high_morale_threshold = clampf(float(crew_cfg.get("high_morale_threshold", high_morale_threshold)), 0.0, max_morale)
	high_morale_worker_bonus = clampf(float(crew_cfg.get("high_morale_worker_bonus", high_morale_worker_bonus)), 1.0, 1.8)
	forage_per_timber_trip = maxi(0, int(crew_cfg.get("forage_per_timber_trip", forage_per_timber_trip)))
	low_coal_threshold = maxf(0.0, float(crew_cfg.get("low_coal_threshold", low_coal_threshold)))

	var crew_bldgs_raw: Variant = crew_cfg.get("buildings", {})
	if crew_bldgs_raw is Dictionary:
		for k in (crew_bldgs_raw as Dictionary).keys():
			var entry: Variant = (crew_bldgs_raw as Dictionary)[k]
			if entry is Dictionary:
				_building_configs[str(k)] = (entry as Dictionary).duplicate(true)

	# Industry (Smeltery, Deck Autocannon) & Worker Veteran lifecycle config
	var ind_cfg: Dictionary = _read_json_dict(INDUSTRY_CREW_CONFIG_PATH)
	steel = maxi(0, int(ind_cfg.get("starting_steel", steel)))
	var ind_bldgs_raw: Variant = ind_cfg.get("buildings", {})
	if ind_bldgs_raw is Dictionary:
		for k in (ind_bldgs_raw as Dictionary).keys():
			var entry: Variant = (ind_bldgs_raw as Dictionary)[k]
			if entry is Dictionary:
				_building_configs[str(k)] = (entry as Dictionary).duplicate(true)

	var vet_raw: Variant = ind_cfg.get("worker_veteran_tiers", {})
	var vet_dict: Dictionary = vet_raw if vet_raw is Dictionary else {}
	xp_per_harvest_trip = maxi(1, int(vet_dict.get("xp_per_harvest_trip", xp_per_harvest_trip)))
	xp_per_sector_survived = maxi(1, int(vet_dict.get("xp_per_sector_survived", xp_per_sector_survived)))
	_veteran_tiers.clear()
	var tiers_raw: Variant = vet_dict.get("tiers", [])
	if tiers_raw is Array:
		for t_item in tiers_raw as Array:
			if t_item is Dictionary:
				_veteran_tiers.append((t_item as Dictionary).duplicate(true))
	if _veteran_tiers.is_empty():
		_veteran_tiers = [
			{ "rank": 0, "title": "Recruit", "min_xp": 0, "speed_multiplier": 1.0, "carry_bonus": 0 },
			{ "rank": 1, "title": "Veteran", "min_xp": 40, "speed_multiplier": 1.22, "carry_bonus": 4 },
			{ "rank": 2, "title": "Master Engineer", "min_xp": 110, "speed_multiplier": 1.45, "carry_bonus": 8 },
		]
	_ensure_worker_roster()

	# Diplomacy & Heart Furnace upgrade tiers config
	var dip_cfg: Dictionary = _read_json_dict(DIPLOMACY_CONFIG_PATH)
	relics = maxi(0, int(dip_cfg.get("starting_relics", relics)))
	_furnace_tiers.clear()
	var f_tiers_raw: Variant = dip_cfg.get("heart_furnace_upgrades", [])
	if f_tiers_raw is Array:
		for f_item in f_tiers_raw as Array:
			if f_item is Dictionary:
				_furnace_tiers.append((f_item as Dictionary).duplicate(true))
	if _furnace_tiers.is_empty():
		_furnace_tiers = [
			{ "tier": 1, "name": "Standard Iron Boiler", "description": "Baseline coal furnace.", "max_hp": 600, "coal_burn_multiplier": 1.0, "tilt_threshold_tons": 6.0, "max_imbalance_tons": 36.0, "cost_steel": 0, "cost_coal": 0, "cost_relics": 0 },
			{ "tier": 2, "name": "Pressurized Relic Core", "description": "+300 HP, -20% Coal burn, 2x tilt tolerance.", "max_hp": 900, "coal_burn_multiplier": 0.8, "tilt_threshold_tons": 12.0, "max_imbalance_tons": 48.0, "cost_steel": 4, "cost_coal": 30, "cost_relics": 1 },
			{ "tier": 3, "name": "Leviathan Super-Furnace", "description": "+700 HP, -40% Coal burn, massive deck stability.", "max_hp": 1300, "coal_burn_multiplier": 0.6, "tilt_threshold_tons": 20.0, "max_imbalance_tons": 64.0, "cost_steel": 10, "cost_coal": 50, "cost_relics": 2 },
		]
	# Multi-Floor Deck Expansion, Polyomino Shapes & Side Weapon Sponsons config
	var exp_cfg: Dictionary = _read_json_dict(DECK_EXPANSION_CONFIG_PATH)
	unlocked_floors = clampi(int(exp_cfg.get("starting_unlocked_floors", 1)), 1, 3)
	active_floor = 0
	_expansion_floors.clear()
	var exp_floors_raw: Variant = exp_cfg.get("floors", [])
	if exp_floors_raw is Array:
		for fl_item in exp_floors_raw as Array:
			if fl_item is Dictionary:
				_expansion_floors.append((fl_item as Dictionary).duplicate(true))
	if _expansion_floors.is_empty():
		_expansion_floors = [
			{ "index": 0, "short_label": "F1", "name": "Main Deck", "weight_capacity_bonus_tons": 0.0, "tilt_threshold_bonus_tons": 0.0 },
			{ "index": 1, "short_label": "F2", "name": "Upper Bridge Deck", "weight_capacity_bonus_tons": 18.0, "tilt_threshold_bonus_tons": 4.0, "expand_cost": { "planks": 8, "steel": 3, "relics": 0 } },
			{ "index": 2, "short_label": "F3", "name": "Citadel Superstructure", "weight_capacity_bonus_tons": 32.0, "tilt_threshold_bonus_tons": 8.0, "expand_cost": { "planks": 12, "steel": 6, "relics": 1 } },
		]

	var overrides_raw: Variant = exp_cfg.get("shape_overrides", {})
	if overrides_raw is Dictionary:
		for ov_key in (overrides_raw as Dictionary).keys():
			var b_key: String = str(ov_key)
			var ov_val: Variant = (overrides_raw as Dictionary)[ov_key]
			if _building_configs.has(b_key) and ov_val is Dictionary:
				var merged_b: Dictionary = (_building_configs[b_key] as Dictionary).duplicate(true)
				for field_k in (ov_val as Dictionary).keys():
					merged_b[field_k] = (ov_val as Dictionary)[field_k]
				_building_configs[b_key] = merged_b

	var exp_bldgs_raw: Variant = exp_cfg.get("buildings", {})
	if exp_bldgs_raw is Dictionary:
		for eb_key in (exp_bldgs_raw as Dictionary).keys():
			var eb_entry: Variant = (exp_bldgs_raw as Dictionary)[eb_key]
			if eb_entry is Dictionary:
				_building_configs[str(eb_key)] = (eb_entry as Dictionary).duplicate(true)

	# Crew Quarters, Granary Stockpiles & Deck Marketplace config
	var log_cfg: Dictionary = _read_json_dict(LOGISTICS_HOUSING_CONFIG_PATH)
	var housing_raw: Variant = log_cfg.get("housing", {})
	var housing: Dictionary = housing_raw if housing_raw is Dictionary else {}
	base_worker_cap = maxi(1, int(housing.get("base_worker_cap", base_worker_cap)))
	worker_count = clampi(int(housing.get("starting_workers", worker_count)), 1, base_worker_cap)
	base_squad_cap = maxi(1, int(housing.get("base_squad_cap", base_squad_cap)))
	worker_induct_lumber_cost = maxi(0, int(housing.get("worker_induct_lumber_cost", worker_induct_lumber_cost)))
	worker_induct_food_cost = maxf(0.0, float(housing.get("worker_induct_food_cost", worker_induct_food_cost)))

	var storage_raw: Variant = log_cfg.get("storage", {})
	var storage: Dictionary = storage_raw if storage_raw is Dictionary else {}
	base_max_lumber = maxi(20, int(storage.get("base_max_lumber", base_max_lumber)))
	base_max_planks = maxi(10, int(storage.get("base_max_planks", base_max_planks)))
	base_max_ore = maxi(20, int(storage.get("base_max_ore", base_max_ore)))
	base_max_steel = maxi(10, int(storage.get("base_max_steel", base_max_steel)))
	base_max_food = maxf(40.0, float(storage.get("base_max_food", max_food)))

	var log_bldgs_raw: Variant = log_cfg.get("buildings", {})
	if log_bldgs_raw is Dictionary:
		for lb_key in (log_bldgs_raw as Dictionary).keys():
			var lb_entry: Variant = (log_bldgs_raw as Dictionary)[lb_key]
			if lb_entry is Dictionary:
				_building_configs[str(lb_key)] = (lb_entry as Dictionary).duplicate(true)

	# Step 1: Weapons, Crew Operators, Collision & Ram Charge config
	_weapons_cfg = _read_json_dict(WEAPONS_CONFIG_PATH)
	var mc_raw: Variant = _weapons_cfg.get("main_cannon", {})
	var mc_cfg: Dictionary = mc_raw if mc_raw is Dictionary else {}
	main_cannon_op_max_hp = maxi(40, int(mc_cfg.get("operator_hp", 115)))
	main_cannon_op_hp = main_cannon_op_max_hp
	main_cannon_op_alive = true
	main_cannon_op_replace_sec = maxf(2.0, float(mc_cfg.get("operator_replace_sec", 6.5)))

	var th_raw: Variant = _weapons_cfg.get("twin_harpoons", {})
	var th_cfg: Dictionary = th_raw if th_raw is Dictionary else {}
	harpoon_op_max_hp = maxi(40, int(th_cfg.get("operator_hp", 105)))
	harpoon_op_hp = harpoon_op_max_hp
	harpoon_op_alive = true
	harpoon_op_replace_sec = maxf(2.0, float(th_cfg.get("operator_replace_sec", 6.0)))

	_recalculate_logistics_and_housing()
	_ensure_worker_roster()
	# Step 2: Load physical Titan sub-parts & auto-defense structure tuning from /data/structures.json
	_structures_master_cfg = _read_json_dict(STRUCTURES_CONFIG_PATH)
	var tp_raw: Variant = _structures_master_cfg.get("titan_parts", {})
	var tp: Dictionary = tp_raw if tp_raw is Dictionary else {}
	legs_max_hp = maxi(100, int(tp.get("legs_max_hp", 420)))
	legs_hp = legs_max_hp
	boilers_max_hp = maxi(100, int(tp.get("boilers_max_hp", 380)))
	boilers_hp = boilers_max_hp
	hull_armor_max_hp = maxi(100, int(tp.get("hull_armor_max_hp", 500)))
	hull_armor_hp = hull_armor_max_hp
	damaged_legs_max_speed_penalty = clampf(float(tp.get("damaged_legs_max_speed_penalty", 0.42)), 0.05, 0.75)
	damaged_boilers_max_fuel_penalty = clampf(float(tp.get("damaged_boilers_max_fuel_penalty", 0.65)), 0.05, 1.25)

	apply_furnace_tier(1, false)


func mount_deck(deck_grid: IsoDeckGrid, building_container: Node2D) -> void:
	_mounted_deck = deck_grid
	_building_container = building_container
	var half_extents: Vector2 = deck_grid.get_deck_half_extents()
	_deck_half_w = half_extents.x
	_deck_half_h = half_extents.y

	var deck_center_local: Vector2 = deck_grid.get_grid_center_local()
	_deck_base_local_pos = Vector2(0.0, deck_elevation_y) - deck_center_local
	deck_grid.position = _deck_base_local_pos
	deck_grid.set_unlocked_floors(unlocked_floors)
	deck_grid.set_active_floor(active_floor)
	_refresh_building_floor_visuals()
	_sync_deck_civilians()
	queue_redraw()


func _sync_deck_civilians() -> void:
	if _building_container == null or _mounted_deck == null:
		return
	var valid_civs: Array[DeckCivilian] = []
	for c in _deck_civilians:
		if is_instance_valid(c):
			valid_civs.append(c)
	_deck_civilians = valid_civs

	while _deck_civilians.size() > civilian_count:
		var removed: DeckCivilian = _deck_civilians.pop_back()
		if is_instance_valid(removed):
			removed.queue_free()

	var trades: Array[String] = ["blacksmith", "baker", "carrier"]
	var center_local: Vector2 = _mounted_deck.get_grid_center_local()
	while _deck_civilians.size() < civilian_count:
		var idx: int = _deck_civilians.size()
		var civ := DeckCivilian.new()
		_building_container.add_child(civ)
		var start_pos: Vector2 = center_local + Vector2(randf_range(-160.0, 160.0), randf_range(-70.0, 70.0))
		civ.z_index = 8
		civ.setup(trades[idx % trades.size()], start_pos, 94.0, 14.0)
		_deck_civilians.append(civ)


func recruit_deck_civilian(lumber_cost: int = 8) -> Dictionary:
	if civilian_count >= max_civilians:
		return { "ok": false, "reason": "Deck Artisan cap reached (%d/%d)!" % [civilian_count, max_civilians] }
	if lumber < lumber_cost:
		return { "ok": false, "reason": "Need %d Lumber to induct an Artisan" % lumber_cost }
	if lumber_cost > 0:
		lumber -= lumber_cost
		lumber_changed.emit(lumber)
	civilian_count += 1
	_sync_deck_civilians()
	_update_granary_visuals()
	AudioManager.play_storage_sfx("planks")
	var trades: Array[String] = ["Blacksmith", "Baker", "Carrier"]
	var trade_name: String = trades[(civilian_count - 1) % trades.size()]
	return { "ok": true, "trade": trade_name, "count": civilian_count, "cap": max_civilians }


func get_floor_info(floor_idx: int) -> Dictionary:
	if floor_idx >= 0 and floor_idx < _expansion_floors.size():
		return _expansion_floors[floor_idx]
	return {}


func get_floor_capacity_bonus_tons() -> float:
	var bonus: float = 0.0
	for i in range(mini(unlocked_floors, _expansion_floors.size())):
		bonus += float((_expansion_floors[i] as Dictionary).get("weight_capacity_bonus_tons", 0.0))
	return bonus


func get_floor_tilt_threshold_bonus_tons() -> float:
	var bonus: float = 0.0
	for i in range(mini(unlocked_floors, _expansion_floors.size())):
		bonus += float((_expansion_floors[i] as Dictionary).get("tilt_threshold_bonus_tons", 0.0))
	return bonus


func set_active_floor(floor_idx: int) -> void:
	var clamped: int = clampi(floor_idx, 0, maxi(0, unlocked_floors - 1))
	active_floor = clamped
	if _mounted_deck != null:
		_mounted_deck.set_active_floor(active_floor)
	_refresh_building_floor_visuals()
	deck_floors_changed.emit(unlocked_floors, active_floor)


func unlock_floors_up_to(count: int) -> void:
	var max_f: int = maxi(1, _expansion_floors.size())
	var next_count: int = clampi(maxi(unlocked_floors, count), 1, max_f)
	if next_count != unlocked_floors:
		unlocked_floors = next_count
		if _mounted_deck != null:
			_mounted_deck.set_unlocked_floors(unlocked_floors)
		_recalculate_balance()
		_refresh_building_floor_visuals()
		deck_floors_changed.emit(unlocked_floors, active_floor)


func try_unlock_floor(floor_idx: int) -> Dictionary:
	if floor_idx < unlocked_floors:
		set_active_floor(floor_idx)
		return { "ok": true, "already_unlocked": true }
	if floor_idx > unlocked_floors:
		return { "ok": false, "reason": "Unlock F%d first!" % unlocked_floors }

	var info: Dictionary = get_floor_info(floor_idx)
	var cost_raw: Variant = info.get("expand_cost", {})
	var cost: Dictionary = cost_raw if cost_raw is Dictionary else {}
	var p_cost: int = maxi(0, int(cost.get("planks", 8)))
	var s_cost: int = maxi(0, int(cost.get("steel", 3)))
	var r_cost: int = maxi(0, int(cost.get("relics", 0)))

	if planks < p_cost or steel < s_cost or relics < r_cost:
		var parts: Array[String] = []
		if p_cost > 0:
			parts.append("%dP" % p_cost)
		if s_cost > 0:
			parts.append("%dS" % s_cost)
		if r_cost > 0:
			parts.append("%d Relic%s" % [r_cost, "" if r_cost == 1 else "s"])
		return { "ok": false, "reason": "Expand F%d: Need %s (or Core T%d)" % [floor_idx + 1, " ".join(parts), floor_idx + 1] }

	if p_cost > 0:
		planks -= p_cost
		planks_changed.emit(planks)
	if s_cost > 0:
		steel -= s_cost
		steel_changed.emit(steel)
	if r_cost > 0:
		relics -= r_cost
		relics_changed.emit(relics)

	unlocked_floors = floor_idx + 1
	active_floor = floor_idx
	if _mounted_deck != null:
		_mounted_deck.set_unlocked_floors(unlocked_floors)
		_mounted_deck.set_active_floor(active_floor)
	_recalculate_balance()
	_refresh_building_floor_visuals()
	AudioManager.play_sfx("victory_fanfare")
	deck_floors_changed.emit(unlocked_floors, active_floor)
	return { "ok": true, "floor_name": str(info.get("name", "Floor %d" % (floor_idx + 1))) }


func _refresh_building_floor_visuals() -> void:
	for bldg in _placed_buildings:
		if not is_instance_valid(bldg):
			continue
		if not bldg.sponson_id.is_empty():
			bldg.visible = true
			bldg.z_index = 2
			bldg.modulate = Color(1.0, 1.0, 1.0, 1.0) if active_floor == 0 else Color(0.72, 0.72, 0.78, 0.48)
		elif bldg.floor_index < active_floor:
			bldg.visible = true
			bldg.z_index = bldg.floor_index * 10
			bldg.modulate = Color(0.62, 0.64, 0.7, 0.34)
		elif bldg.floor_index == active_floor:
			bldg.visible = true
			bldg.z_index = bldg.floor_index * 10 + 5
			bldg.modulate = Color(1.0, 1.0, 1.0, 1.0)
		else:
			bldg.visible = false


func set_worker_container(ysort_parent: Node2D) -> void:
	_worker_container = ysort_parent


func set_forest_ground(forest_ground: TimberForestGround) -> void:
	_forest_ground = forest_ground


func get_building_config(building_id: String) -> Dictionary:
	var cfg: Variant = _building_configs.get(building_id, {})
	return cfg as Dictionary if cfg is Dictionary else {}


func get_building_base_cells(building_id: String) -> Array[Vector2i]:
	var cfg: Dictionary = get_building_config(building_id)
	return IsoDeckGrid.parse_shape_cells(
		cfg.get("cells", []),
		int(cfg.get("footprint_x", 2)),
		int(cfg.get("footprint_y", 2))
	)


func get_building_rotated_cells(building_id: String, rot_steps: int) -> Array[Vector2i]:
	return IsoDeckGrid.rotate_shape_cells(get_building_base_cells(building_id), rot_steps)


func get_building_footprint(building_id: String, rot_steps: int = 0) -> Vector2i:
	return IsoDeckGrid.get_shape_extents(get_building_rotated_cells(building_id, rot_steps))


func is_building_rotatable(building_id: String) -> bool:
	return bool(get_building_config(building_id).get("rotatable", false))


func is_building_sponson_only(building_id: String) -> bool:
	return bool(get_building_config(building_id).get("sponson_only", false))


func is_building_perimeter_only(building_id: String) -> bool:
	return bool(get_building_config(building_id).get("perimeter_only", false))


func get_building_shape_label(building_id: String) -> String:
	return str(get_building_config(building_id).get("shape_label", ""))


func get_building_lumber_cost(building_id: String) -> int:
	return maxi(0, int(get_building_config(building_id).get("lumber_cost", 0)))


func get_building_planks_cost(building_id: String) -> int:
	return maxi(0, int(get_building_config(building_id).get("planks_cost", 0)))


func get_building_ore_cost(building_id: String) -> int:
	return maxi(0, int(get_building_config(building_id).get("ore_cost", 0)))


func get_building_steel_cost(building_id: String) -> int:
	return maxi(0, int(get_building_config(building_id).get("steel_cost", 0)))


func get_building_display_name(building_id: String) -> String:
	return str(get_building_config(building_id).get("display_name", building_id.capitalize()))


func can_afford_building(building_id: String) -> bool:
	return (
		lumber >= get_building_lumber_cost(building_id)
		and planks >= get_building_planks_cost(building_id)
		and ore >= get_building_ore_cost(building_id)
		and steel >= get_building_steel_cost(building_id)
	)


func can_place_building_at(building_id: String, origin: Vector2i, rot_steps: int = 0, floor_idx: int = -1) -> Dictionary:
	if _mounted_deck == null:
		return { "ok": false, "reason": "Deck not ready" }
	if is_building_sponson_only(building_id):
		return { "ok": false, "reason": "Mount on Port/Starboard Side Sponsons" }
	var f_idx: int = active_floor if floor_idx < 0 else floor_idx
	if f_idx >= unlocked_floors:
		return { "ok": false, "reason": "Floor F%d locked" % (f_idx + 1) }
	var shape_cells: Array[Vector2i] = get_building_rotated_cells(building_id, rot_steps)
	if not _mounted_deck.can_place_shape(origin, shape_cells, f_idx):
		return { "ok": false, "reason": "Space occupied or out of bounds" }
	return { "ok": true }


func can_place_sponson_weapon(building_id: String, sponson_id: String) -> Dictionary:
	if _mounted_deck == null:
		return { "ok": false, "reason": "Deck not ready" }
	if not is_building_sponson_only(building_id):
		return { "ok": false, "reason": "Place interior buildings on deck tiles" }
	if sponson_id.is_empty():
		return { "ok": false, "reason": "Tap a highlighted Port or Starboard Sponson" }
	if not _mounted_deck.can_place_sponson(sponson_id):
		return { "ok": false, "reason": "Sponson mount already occupied" }
	return { "ok": true }


func _spend_building_costs(building_id: String) -> Dictionary:
	var l_cost: int = get_building_lumber_cost(building_id)
	var p_cost: int = get_building_planks_cost(building_id)
	var o_cost: int = get_building_ore_cost(building_id)
	var s_cost: int = get_building_steel_cost(building_id)
	if not can_afford_building(building_id):
		var parts: Array[String] = []
		if l_cost > 0:
			parts.append("%dL" % l_cost)
		if p_cost > 0:
			parts.append("%dP" % p_cost)
		if o_cost > 0:
			parts.append("%d Ore" % o_cost)
		if s_cost > 0:
			parts.append("%d Steel" % s_cost)
		return { "ok": false, "reason": "Need %s" % ", ".join(parts) }

	if l_cost > 0:
		lumber -= l_cost
		lumber_changed.emit(lumber)
	if p_cost > 0:
		planks -= p_cost
		planks_changed.emit(planks)
	if o_cost > 0:
		ore -= o_cost
		ore_changed.emit(ore)
	if s_cost > 0:
		steel -= s_cost
		steel_changed.emit(steel)
	return { "ok": true }


func try_place_building(building_id: String, origin: Vector2i, rot_steps: int = 0, floor_idx: int = -1) -> Dictionary:
	if _mounted_deck == null or _building_container == null:
		return { "ok": false, "reason": "Deck not ready" }

	var cfg: Dictionary = get_building_config(building_id)
	if cfg.is_empty():
		return { "ok": false, "reason": "Unknown building" }

	var f_idx: int = active_floor if floor_idx < 0 else floor_idx
	var check: Dictionary = can_place_building_at(building_id, origin, rot_steps, f_idx)
	if not bool(check.get("ok", false)):
		return check

	var pay: Dictionary = _spend_building_costs(building_id)
	if not bool(pay.get("ok", false)):
		return pay

	var shape_cells: Array[Vector2i] = get_building_rotated_cells(building_id, rot_steps)
	var bldg := DeckBuilding.new()
	bldg.position = _mounted_deck.get_shape_center_local(origin, shape_cells, f_idx)
	_building_container.add_child(bldg)
	bldg.setup(building_id, origin, cfg, _mounted_deck.tile_width, _mounted_deck.tile_height, f_idx, rot_steps, shape_cells, "", "")
	bldg.production_completed.connect(_on_building_production_completed)

	_mounted_deck.register_building(bldg)
	_placed_buildings.append(bldg)
	_refresh_building_floor_visuals()
	_recalculate_balance()
	_recalculate_logistics_and_housing()
	_update_granary_visuals()
	_kick_idle_buildings()
	AudioManager.play_sfx("build_place")

	return { "ok": true, "building": bldg }


func try_place_sponson_weapon(building_id: String, sponson_id: String) -> Dictionary:
	if _mounted_deck == null or _building_container == null:
		return { "ok": false, "reason": "Deck not ready" }

	var cfg: Dictionary = get_building_config(building_id)
	if cfg.is_empty():
		return { "ok": false, "reason": "Unknown weapon" }

	var check: Dictionary = can_place_sponson_weapon(building_id, sponson_id)
	if not bool(check.get("ok", false)):
		return check

	var pay: Dictionary = _spend_building_costs(building_id)
	if not bool(pay.get("ok", false)):
		return pay

	var sp_cfg: Dictionary = _mounted_deck.get_sponson_config(sponson_id)
	var sp_side: String = str(sp_cfg.get("side", "port"))
	var geom: Dictionary = _mounted_deck.get_sponson_origin_and_offsets(sponson_id)
	var sp_origin: Vector2i = geom["origin"] as Vector2i
	var sp_offsets: Array[Vector2i] = geom["offsets"] as Array[Vector2i]

	var bldg := DeckBuilding.new()
	bldg.position = _mounted_deck.get_sponson_center_local(sponson_id)
	_building_container.add_child(bldg)
	bldg.setup(building_id, sp_origin, cfg, _mounted_deck.tile_width, _mounted_deck.tile_height, 0, 0, sp_offsets, sponson_id, sp_side)
	bldg.production_completed.connect(_on_building_production_completed)

	_mounted_deck.register_building(bldg)
	_placed_buildings.append(bldg)
	_refresh_building_floor_visuals()
	_recalculate_balance()
	AudioManager.play_sfx("build_place")

	return { "ok": true, "building": bldg, "sponson_label": str(sp_cfg.get("label", sponson_id)) }


func try_demolish_at(tile: Vector2i, floor_idx: int = -1) -> Dictionary:
	if _mounted_deck == null:
		return { "ok": false }
	var f_idx: int = active_floor if floor_idx < 0 else floor_idx
	var bldg: DeckBuilding = _mounted_deck.get_building_at(tile, f_idx)
	return _demolish_building_instance(bldg)


func try_demolish_sponson(sponson_id: String) -> Dictionary:
	if _mounted_deck == null or sponson_id.is_empty():
		return { "ok": false }
	var bldg: DeckBuilding = _mounted_deck.get_sponson_building(sponson_id)
	return _demolish_building_instance(bldg)


func _demolish_building_instance(bldg: DeckBuilding) -> Dictionary:
	if bldg == null or not is_instance_valid(bldg):
		return { "ok": false }

	var bldg_name: String = bldg.display_name
	var refund_lumber: int = int(round(float(bldg.lumber_cost) * demolish_refund_ratio))
	var refund_planks: int = int(round(float(bldg.planks_cost) * demolish_refund_ratio))
	var refund_ore: int = int(round(float(bldg.ore_cost) * demolish_refund_ratio))
	var refund_steel: int = int(round(float(bldg.steel_cost) * demolish_refund_ratio))
	_mounted_deck.unregister_building(bldg)
	_placed_buildings.erase(bldg)
	bldg.queue_free()
	AudioManager.play_sfx("build_demolish")

	_recalculate_logistics_and_housing()

	if refund_lumber > 0:
		lumber = mini(max_lumber, lumber + refund_lumber)
		lumber_changed.emit(lumber)
	if refund_planks > 0:
		planks = mini(max_planks, planks + refund_planks)
		planks_changed.emit(planks)
	if refund_ore > 0:
		ore = mini(max_ore, ore + refund_ore)
		ore_changed.emit(ore)
	if refund_steel > 0:
		steel = mini(max_steel, steel + refund_steel)
		steel_changed.emit(steel)
	if refund_lumber > 0 or refund_planks > 0 or refund_ore > 0 or refund_steel > 0:
		_kick_idle_buildings()

	_update_granary_visuals()
	_recalculate_balance()
	return {
		"ok": true,
		"display_name": bldg_name,
		"refund_lumber": refund_lumber,
		"refund_planks": refund_planks,
		"refund_ore": refund_ore,
		"refund_steel": refund_steel,
	}


func _recalculate_logistics_and_housing() -> void:
	var w_bonus: int = 0
	var s_bonus: int = 0
	var f_bonus: float = 0.0
	var l_bonus: int = 0
	var p_bonus: int = 0
	var o_bonus: int = 0
	var st_bonus: int = 0
	var market_present: bool = false

	for bldg in _placed_buildings:
		if not is_instance_valid(bldg):
			continue
		w_bonus += bldg.worker_cap_bonus
		s_bonus += bldg.squad_cap_bonus
		f_bonus += bldg.max_food_bonus
		l_bonus += bldg.max_lumber_bonus
		p_bonus += bldg.max_planks_bonus
		o_bonus += bldg.max_ore_bonus
		st_bonus += bldg.max_steel_bonus
		if bldg.unlocks_market:
			market_present = true

	max_workers = maxi(1, base_worker_cap + w_bonus)
	max_squad = maxi(1, base_squad_cap + s_bonus)
	max_food = maxf(20.0, base_max_food + f_bonus)
	max_lumber = maxi(20, base_max_lumber + l_bonus)
	max_planks = maxi(10, base_max_planks + p_bonus)
	max_ore = maxi(20, base_max_ore + o_bonus)
	max_steel = maxi(10, base_max_steel + st_bonus)
	has_marketplace = market_present

	# Clamp current food to updated max_food cleanly without destroying existing overflow cargo harshly
	food = minf(food, max_food)
	lumber = mini(lumber, max_lumber)
	planks = mini(planks, max_planks)
	ore = mini(ore, max_ore)
	steel = mini(steel, max_steel)

	lumber_changed.emit(lumber)
	planks_changed.emit(planks)
	ore_changed.emit(ore)
	steel_changed.emit(steel)
	_emit_crew_economy()
	logistics_changed.emit()


func _update_granary_visuals() -> void:
	var food_ratio: float = clampf(food / maxf(1.0, max_food), 0.0, 1.0)
	var wood_ratio: float = clampf(
		float(lumber + planks * 2) / maxf(1.0, float(max_lumber + max_planks * 2)),
		0.0,
		1.0
	)
	var metal_ratio: float = clampf(
		float(ore + steel * 2) / maxf(1.0, float(max_ore + max_steel * 2)),
		0.0,
		1.0
	)
	for bldg in _placed_buildings:
		if is_instance_valid(bldg) and bldg.building_id == "granary_stockpile":
			bldg.set_granary_fill(food_ratio, wood_ratio, metal_ratio)


func try_induct_worker() -> Dictionary:
	if worker_count >= max_workers:
		return {
			"ok": false,
			"reason": "Worker cap full (%d/%d) — build Crew Quarters!" % [worker_count, max_workers],
		}
	if lumber < worker_induct_lumber_cost or food < worker_induct_food_cost:
		return {
			"ok": false,
			"reason": "Induct Worker needs %dL & %d Food" % [worker_induct_lumber_cost, int(round(worker_induct_food_cost))],
		}

	if worker_induct_lumber_cost > 0:
		lumber = maxi(0, lumber - worker_induct_lumber_cost)
		lumber_changed.emit(lumber)
	if worker_induct_food_cost > 0.0:
		food = maxf(0.0, food - worker_induct_food_cost)
		_emit_crew_economy()

	worker_count += 1
	_ensure_worker_roster()
	if anchor_state == AnchorState.ANCHORED:
		_pending_worker_spawns += 1
	_update_granary_visuals()
	logistics_changed.emit()
	return { "ok": true, "worker_count": worker_count, "max_workers": max_workers }


func tick_turrets(
	delta: float,
	enemy_units: Array[CombatUnit],
	enemy_titan: EnemyTitan,
	vfx_layer: CombatVfxLayer,
	enemy_fortress: EnemyFortress = null,
	sponson_tower_bonus_range: float = 280.0,
	dmg_multiplier: float = 1.0,
	player_units: Array = [],
	enemy_workers: Array = []
) -> void:
	for bldg in _placed_buildings:
		if is_instance_valid(bldg) and bldg.is_turret:
			bldg.tick_turret(
				delta,
				enemy_units,
				enemy_titan,
				vfx_layer,
				Callable(self, "_consume_turret_ammo"),
				enemy_fortress,
				sponson_tower_bonus_range,
				dmg_multiplier,
				player_units,
				enemy_workers
			)


func set_worker_dropoff_provider(cb: Callable) -> void:
	_worker_dropoff_provider = cb
	for worker in _active_workers:
		if is_instance_valid(worker):
			worker.set_dropoff_provider(cb)


func get_active_workers() -> Array[DeckWorker]:
	var out: Array[DeckWorker] = []
	for w in _active_workers:
		if is_instance_valid(w) and not w.is_dead:
			out.append(w)
	return out


func is_world_point_under_hull(world_pos: Vector2) -> bool:
	var ext: Vector2 = get_hull_half_extents()
	var local_p: Vector2 = to_local(world_pos)
	var dy: float = local_p.y - (deck_elevation_y + hull_thickness * 0.65)
	var rx: float = maxf(60.0, ext.x * 1.02)
	var ry: float = maxf(40.0, ext.y * 1.05 + 40.0)
	return (absf(local_p.x) / rx + absf(dy) / ry) <= 1.0


func get_strength_power(squad_count: int = -1) -> int:
	var sc: int = squad_count if squad_count >= 0 else visible_squad_count
	var turret_pwr: int = 0
	for bldg in _placed_buildings:
		if is_instance_valid(bldg) and bldg.is_turret and not bldg.is_disabled:
			turret_pwr += 16 + bldg.upgrade_level * 8
	var hull_ratio: float = float(furnace_hp + legs_hp + boilers_hp) / float(maxi(1, furnace_max_hp + legs_max_hp + boilers_max_hp))
	return int(round((70.0 + float(furnace_tier * 25 + unlocked_floors * 15)) * hull_ratio)) + sc * 22 + turret_pwr


func find_building_near_world(world_pos: Vector2, max_dist: float = 96.0) -> DeckBuilding:
	var best: DeckBuilding = null
	var best_d2: float = max_dist * max_dist
	for bldg in _placed_buildings:
		if not is_instance_valid(bldg):
			continue
		if bldg.sponson_id.is_empty() and bldg.floor_index != active_floor:
			continue
		var d2: float = bldg.global_position.distance_squared_to(world_pos)
		if d2 <= best_d2:
			best_d2 = d2
			best = bldg
	return best


func upgrade_deck_building(bldg: DeckBuilding) -> Dictionary:
	if bldg == null or not is_instance_valid(bldg):
		return { "ok": false, "reason": "No structure selected." }
	if bldg.upgrade_level >= 3:
		return { "ok": false, "reason": "%s is already max Lv 3!" % bldg.display_name }
	var up_raw: Variant = _structures_master_cfg.get("upgrade_scaling", {})
	var up_cfg: Dictionary = up_raw if up_raw is Dictionary else {}
	var next_lv: int = bldg.upgrade_level + 1
	var p_cost: int = maxi(2, int(up_cfg.get("upgrade_planks_cost", 4)) * (next_lv - 1))
	var s_cost: int = maxi(1, int(up_cfg.get("upgrade_steel_cost", 3)) * (next_lv - 1))
	if planks < p_cost or steel < s_cost:
		return { "ok": false, "reason": "Need %d Planks & %d Steel for Lv %d." % [p_cost, s_cost, next_lv] }
	planks -= p_cost
	steel -= s_cost
	planks_changed.emit(planks)
	steel_changed.emit(steel)
	bldg.apply_upgrade(next_lv)
	AudioManager.play_sfx("build_upgrade")
	AudioManager.play_stockpile_sfx("steel")
	_update_granary_visuals()
	return { "ok": true, "level": next_lv, "name": bldg.display_name }


func repair_deck_building(bldg: DeckBuilding, free_repair: bool = false) -> Dictionary:
	if bldg == null or not is_instance_valid(bldg):
		return { "ok": false, "reason": "No structure selected." }
	if bldg.current_hp >= bldg.max_hp and not bldg.is_disabled:
		return { "ok": false, "reason": "%s is already at full integrity." % bldg.display_name }
	var l_cost: int = 0 if free_repair else 4
	var s_cost: int = 0 if free_repair else 1
	if not free_repair and (lumber < l_cost or steel < s_cost):
		return { "ok": false, "reason": "Need %d Lumber & %d Steel to repair." % [l_cost, s_cost] }
	if l_cost > 0:
		lumber -= l_cost
		lumber_changed.emit(lumber)
	if s_cost > 0:
		steel -= s_cost
		steel_changed.emit(steel)
	bldg.current_hp = bldg.max_hp
	bldg.is_disabled = false
	bldg.repair_timer = 0.0
	bldg.queue_redraw()
	AudioManager.play_stockpile_sfx("repair")
	_kick_idle_buildings()
	return { "ok": true, "name": bldg.display_name }


func damage_titan_part(part_name: String, amount: int) -> void:
	var dmg: int = maxi(1, amount)
	if part_name == "legs":
		legs_hp = maxi(0, legs_hp - dmg)
	elif part_name == "boilers":
		boilers_hp = maxi(0, boilers_hp - dmg)
	else:
		hull_armor_hp = maxi(0, hull_armor_hp - dmg)
	AudioManager.play_sfx("hull_impact", 0.9)
	titan_parts_changed.emit()
	queue_redraw()


func has_damaged_parts_or_buildings() -> bool:
	if legs_hp < legs_max_hp or boilers_hp < boilers_max_hp or hull_armor_hp < hull_armor_max_hp:
		return true
	for bldg in _placed_buildings:
		if is_instance_valid(bldg) and (bldg.current_hp < bldg.max_hp or bldg.is_disabled):
			return true
	return false


func repair_titan_parts(free_repair: bool = false) -> Dictionary:
	if not has_damaged_parts_or_buildings():
		return { "ok": false, "reason": "All Titan legs, boilers & deck structures are intact." }
	var tp_raw: Variant = _structures_master_cfg.get("titan_parts", {})
	var tp: Dictionary = tp_raw if tp_raw is Dictionary else {}
	var l_cost: int = 0 if free_repair else maxi(0, int(tp.get("repair_pulse_lumber", 6)))
	var s_cost: int = 0 if free_repair else maxi(0, int(tp.get("repair_pulse_steel", 2)))
	var heal_hp: int = maxi(40, int(tp.get("repair_pulse_hp", 110)))
	if not free_repair and (lumber < l_cost or steel < s_cost):
		return { "ok": false, "reason": "Need %d Lumber & %d Steel for Hull Repair." % [l_cost, s_cost] }
	if l_cost > 0:
		lumber -= l_cost
		lumber_changed.emit(lumber)
	if s_cost > 0:
		steel -= s_cost
		steel_changed.emit(steel)
	legs_hp = mini(legs_max_hp, legs_hp + heal_hp)
	boilers_hp = mini(boilers_max_hp, boilers_hp + heal_hp)
	hull_armor_hp = mini(hull_armor_max_hp, hull_armor_hp + heal_hp)
	for bldg in _placed_buildings:
		if is_instance_valid(bldg) and (bldg.current_hp < bldg.max_hp or bldg.is_disabled):
			bldg.current_hp = mini(bldg.max_hp, bldg.current_hp + heal_hp)
			if bldg.current_hp >= bldg.max_hp:
				bldg.is_disabled = false
				bldg.repair_timer = 0.0
			bldg.queue_redraw()
	AudioManager.play_storage_sfx("steel")
	titan_parts_changed.emit()
	_kick_idle_buildings()
	_update_granary_visuals()
	queue_redraw()
	return { "ok": true, "free": free_repair, "lumber_cost": l_cost, "steel_cost": s_cost }


func toggle_roaming_workers() -> bool:
	if roaming_workers_active:
		recall_roaming_workers()
		return false
	dispatch_roaming_workers()
	return true


func dispatch_roaming_workers() -> void:
	roaming_workers_active = true
	_area_cleared_notified = false
	var alive_count: int = 0
	for w in _active_workers:
		if is_instance_valid(w) and not w.is_dead:
			w.is_roaming_free = true
			if _worker_dropoff_provider.is_valid():
				w.set_dropoff_provider(_worker_dropoff_provider)
			alive_count += 1
	var missing: int = maxi(0, worker_count - alive_count - _pending_worker_spawns)
	if missing > 0:
		_pending_worker_spawns += missing
		_spawn_index = alive_count
		_spawn_cooldown = 0.0
	AudioManager.play_sfx("ramp_clank")


func recall_roaming_workers() -> void:
	roaming_workers_active = false
	_pending_worker_spawns = 0
	for w in _active_workers:
		if is_instance_valid(w) and not w.is_dead:
			w.is_roaming_free = false
			if anchor_state != AnchorState.ANCHORED:
				w.cancel_and_recall()
	AudioManager.play_sfx("ramp_clank")


# ---- Step 3 (Section 8): Hull Upgrades, Heart Surge Overdrive, Stomp & Shake & Utilities ----

func install_hull_upgrade(upgrade_id: String) -> Dictionary:
	var p_cost: int = 8
	var s_cost: int = 6
	var label: String = "Hull Upgrade"
	if upgrade_id == "spiked_armor":
		if has_spiked_armor:
			return { "ok": false, "reason": "Spiked Armor Plating already installed!" }
		p_cost = 6
		s_cost = 5
		label = "Spiked Armor Plating"
	elif upgrade_id == "steam_vents":
		if has_steam_vents:
			return { "ok": false, "reason": "Steam Vents already installed!" }
		p_cost = 6
		s_cost = 4
		label = "Steam Vents"
	elif upgrade_id == "reinforced_legs":
		if has_reinforced_legs:
			return { "ok": false, "reason": "Reinforced Legs already installed!" }
		p_cost = 8
		s_cost = 6
		label = "Reinforced Legs"
	else:
		return { "ok": false, "reason": "Unknown hull upgrade." }

	if planks < p_cost or steel < s_cost:
		return { "ok": false, "reason": "Need %d Planks & %d Steel for %s." % [p_cost, s_cost, label] }
	planks -= p_cost
	steel -= s_cost
	planks_changed.emit(planks)
	steel_changed.emit(steel)

	if upgrade_id == "spiked_armor":
		has_spiked_armor = true
		hull_armor_max_hp += 160
		hull_armor_hp = mini(hull_armor_max_hp, hull_armor_hp + 160)
	elif upgrade_id == "steam_vents":
		has_steam_vents = true
	elif upgrade_id == "reinforced_legs":
		has_reinforced_legs = true
		var s_raw: Variant = _structures_master_cfg.get("structures", {})
		var rl_raw: Variant = (s_raw as Dictionary).get("reinforced_legs", {}) if s_raw is Dictionary else {}
		var bonus: int = int((rl_raw as Dictionary).get("leg_hp_bonus", 250)) if rl_raw is Dictionary else 250
		legs_max_hp += bonus
		legs_hp = mini(legs_max_hp, legs_hp + bonus)

	AudioManager.play_storage_sfx("steel")
	titan_parts_changed.emit()
	_update_granary_visuals()
	queue_redraw()
	return { "ok": true, "name": label }


func get_heart_surge_damage_mult() -> float:
	if heart_surge_active:
		var hs_raw: Variant = _weapons_cfg.get("heart_surge", {})
		var hs: Dictionary = hs_raw if hs_raw is Dictionary else {}
		return maxf(1.2, float(hs.get("cannon_damage_mult", 1.55)))
	return 1.0


func get_heart_surge_speed_mult() -> float:
	var hs_raw: Variant = _weapons_cfg.get("heart_surge", {})
	var hs: Dictionary = hs_raw if hs_raw is Dictionary else {}
	if heart_surge_active:
		return maxf(1.15, float(hs.get("leg_speed_mult", 1.45)))
	if heart_overheat_timer > 0.0:
		return clampf(float(hs.get("overheat_speed_mult", 0.65)), 0.4, 0.9)
	return 1.0


func can_trigger_heart_surge() -> bool:
	if heart_surge_active or heart_overheat_timer > 0.0 or heart_surge_cooldown > 0.0:
		return false
	var hs_raw: Variant = _weapons_cfg.get("heart_surge", {})
	var hs: Dictionary = hs_raw if hs_raw is Dictionary else {}
	var min_ratio: float = clampf(float(hs.get("min_coal_ratio", 0.80)), 0.3, 1.0)
	return (coal / maxf(1.0, max_coal)) >= min_ratio


func trigger_heart_surge() -> Dictionary:
	var hs_raw: Variant = _weapons_cfg.get("heart_surge", {})
	var hs: Dictionary = hs_raw if hs_raw is Dictionary else {}
	var min_ratio: float = clampf(float(hs.get("min_coal_ratio", 0.80)), 0.3, 1.0)
	if heart_surge_active:
		return { "ok": false, "reason": "Heart Surge is already active!" }
	if heart_overheat_timer > 0.0:
		return { "ok": false, "reason": "Furnace cooling down (%.0fs)..." % heart_overheat_timer }
	if heart_surge_cooldown > 0.0:
		return { "ok": false, "reason": "Heart Surge recharging (%.0fs)..." % heart_surge_cooldown }
	if (coal / maxf(1.0, max_coal)) < min_ratio:
		return { "ok": false, "reason": "Need >=%d%% Coal to ignite Heart Surge!" % int(round(min_ratio * 100.0)) }

	heart_surge_active = true
	heart_surge_timer = maxf(4.0, float(hs.get("duration_sec", 8.0)))
	heart_surge_cooldown = maxf(12.0, float(hs.get("cooldown_sec", 30.0)))
	AudioManager.play_sfx("heart_surge")
	AudioManager.play_sfx("anchor_slam")
	AudioManager.play_sfx("furnace_pulse")
	queue_redraw()
	return { "ok": true, "duration": heart_surge_timer }


func can_trigger_stomp() -> bool:
	if stomp_cooldown > 0.0:
		return false
	var st_raw: Variant = _weapons_cfg.get("stomp_and_shake", {})
	var st: Dictionary = st_raw if st_raw is Dictionary else {}
	return coal >= float(st.get("coal_cost", 8.0))


func trigger_stomp() -> Dictionary:
	var st_raw: Variant = _weapons_cfg.get("stomp_and_shake", {})
	var st: Dictionary = st_raw if st_raw is Dictionary else {}
	if stomp_cooldown > 0.0:
		return { "ok": false, "reason": "Stomp recharging (%.0fs)..." % stomp_cooldown }
	var cost: float = float(st.get("coal_cost", 8.0))
	if coal < cost:
		return { "ok": false, "reason": "Need %d Coal for Stomp & Shake!" % int(cost) }
	coal = maxf(0.0, coal - cost)
	coal_changed.emit(coal, max_coal)
	stomp_cooldown = maxf(6.0, float(st.get("cooldown_sec", 14.0)))
	AudioManager.play_sfx("anchor_slam")
	return {
		"ok": true,
		"damage": maxi(12, int(st.get("boarder_damage", 28))),
		"radius": maxf(240.0, float(st.get("boarder_radius_px", 540.0))),
		"shake": maxf(8.0, float(st.get("shake_intensity", 16.0))),
	}


func tick_step3_defenses_and_utilities(
	delta: float,
	player_units: Array,
	enemy_units: Array,
	siege_mgr: SiegeAssaultManager,
	vfx: CombatVfxLayer
) -> void:
	if stomp_cooldown > 0.0:
		stomp_cooldown = maxf(0.0, stomp_cooldown - delta)
	if heart_surge_cooldown > 0.0 and not heart_surge_active:
		heart_surge_cooldown = maxf(0.0, heart_surge_cooldown - delta)
	if heart_surge_active:
		heart_surge_timer -= delta
		queue_redraw()
		if heart_surge_timer <= 0.0:
			heart_surge_active = false
			var hs_raw: Variant = _weapons_cfg.get("heart_surge", {})
			var hs: Dictionary = hs_raw if hs_raw is Dictionary else {}
			heart_overheat_timer = maxf(2.0, float(hs.get("overheat_duration_sec", 5.0)))
			queue_redraw()
	elif heart_overheat_timer > 0.0:
		heart_overheat_timer = maxf(0.0, heart_overheat_timer - delta)
		if heart_overheat_timer <= 0.0:
			queue_redraw()

	# Steam Vents auto-blast hull climbers every 6s!
	if has_steam_vents and siege_mgr != null and not siege_mgr.ladders.is_empty():
		_steam_vent_timer -= delta
		if _steam_vent_timer <= 0.0:
			_steam_vent_timer = 6.0
			siege_mgr.clear_all_climbers(self, vfx, "STEAM VENTS BLASTED CLIMBERS!")
			AudioManager.play_sfx("ramp_clank")

	# 1.0s Utility pulses: Repair Drone Bay, Medic Station, Spike Traps & Foundry Mint
	_utility_pulse_timer -= delta
	if _utility_pulse_timer > 0.0:
		return
	_utility_pulse_timer = 1.0

	var drone_bays: int = get_placed_building_count("repair_drone_bay")
	if drone_bays > 0 and has_damaged_parts_or_buildings():
		var heal: int = drone_bays * 14
		legs_hp = mini(legs_max_hp, legs_hp + heal)
		boilers_hp = mini(boilers_max_hp, boilers_hp + heal)
		hull_armor_hp = mini(hull_armor_max_hp, hull_armor_hp + heal)
		for bldg in _placed_buildings:
			if is_instance_valid(bldg) and bldg.current_hp < bldg.max_hp:
				bldg.current_hp = mini(bldg.max_hp, bldg.current_hp + heal)
				if bldg.current_hp >= bldg.max_hp:
					bldg.is_disabled = false
				bldg.queue_redraw()
		queue_redraw()

	# Medic Station heals friendly soldiers near the deck
	var medics: int = get_placed_building_count("medic_station")
	if medics > 0:
		var heal_amt: int = medics * 8
		for pu in player_units:
			if is_instance_valid(pu) and not pu.is_dead and pu.current_hp < pu.max_hp:
				if pu.global_position.distance_to(global_position) <= 560.0:
					pu.current_hp = mini(pu.max_hp, pu.current_hp + heal_amt)
					pu.queue_redraw()

	# Spike Traps damage nearby enemy boarders on deck!
	for bldg in _placed_buildings:
		if not is_instance_valid(bldg) or bldg.is_disabled or bldg.building_id != "spike_trap":
			continue
		for eu in enemy_units:
			if is_instance_valid(eu) and not eu.is_dead and eu.global_position.distance_to(bldg.global_position) <= 95.0:
				eu.take_damage(24, vfx)
				if vfx != null:
					vfx.spawn_melee_slash(bldg.global_position, eu.global_position, Color("#C88A6B"))
				break


func get_siege_ramp_origin_world(target_world: Vector2) -> Vector2:
	var diff: Vector2 = target_world - global_position
	var dir: Vector2 = diff.normalized() if diff.length_squared() > 1.0 else Vector2.RIGHT
	var ext: Vector2 = get_hull_half_extents()
	var denom: float = absf(dir.x) / maxf(1.0, ext.x) + absf(dir.y) / maxf(1.0, ext.y)
	var edge_dist: float = (1.0 / denom) if denom > 0.0001 else ext.x * 0.5
	return global_position + dir * (edge_dist * 0.88)


func tick_building_repairs(delta: float) -> void:
	var any_recovered: bool = false
	for bldg in _placed_buildings:
		if is_instance_valid(bldg):
			if bldg.tick_repair(delta):
				any_recovered = true
	if any_recovered:
		_kick_idle_buildings()


func get_deck_tactical_profile() -> Dictionary:
	var port_sponsons: int = 0
	var stbd_sponsons: int = 0
	var heavy_armories: int = 0
	var economy_buildings: int = 0
	for bldg in _placed_buildings:
		if not is_instance_valid(bldg):
			continue
		if not bldg.sponson_id.is_empty():
			if bldg.sponson_side == "port":
				port_sponsons += 1
			else:
				stbd_sponsons += 1
		elif bldg.building_id == "heavy_armory":
			heavy_armories += 1
		elif bldg.building_id in ["sawmill", "granary_stockpile", "poultry_coop", "mess_kitchen", "smeltery"]:
			economy_buildings += 1
	return {
		"port_sponsons": port_sponsons,
		"stbd_sponsons": stbd_sponsons,
		"heavy_armories": heavy_armories,
		"economy_buildings": economy_buildings,
		"furnace_tier": furnace_tier,
		"anchored": anchor_state == AnchorState.ANCHORED,
		"low_coal": coal < max_coal * 0.35,
		"low_food": food < max_food * 0.30,
	}


func get_placed_building_count(building_id: String) -> int:
	var count: int = 0
	for bldg in _placed_buildings:
		if is_instance_valid(bldg) and bldg.building_id == building_id:
			count += 1
	return count


func get_mounted_sponson_count() -> int:
	var count: int = 0
	for bldg in _placed_buildings:
		if is_instance_valid(bldg) and not bldg.sponson_id.is_empty():
			count += 1
	return count


func apply_mission_start_state(start_cfg: Dictionary, spawn_pos: Vector2) -> void:
	if bool(start_cfg.get("clear_buildings", true)):
		for bldg in _placed_buildings:
			if is_instance_valid(bldg):
				if _mounted_deck != null:
					_mounted_deck.unregister_building(bldg)
				bldg.queue_free()
		_placed_buildings.clear()

	for worker in _active_workers:
		if is_instance_valid(worker):
			worker.queue_free()
	_active_workers.clear()
	_pending_worker_spawns = 0

	var target_floors: int = clampi(int(start_cfg.get("unlocked_floors", 1)), 1, maxi(1, _expansion_floors.size()))
	unlocked_floors = target_floors
	active_floor = 0
	var target_tier: int = clampi(int(start_cfg.get("furnace_tier", 1)), 1, get_max_furnace_tier())
	apply_furnace_tier(target_tier, false)
	unlocked_floors = clampi(maxi(target_floors, target_tier), 1, maxi(1, _expansion_floors.size()))
	if _mounted_deck != null:
		_mounted_deck.set_unlocked_floors(unlocked_floors)
		_mounted_deck.set_active_floor(active_floor)

	_recalculate_logistics_and_housing()
	worker_count = clampi(base_worker_cap, 1, max_workers)
	_ensure_worker_roster()

	max_coal = maxf(max_coal, float(start_cfg.get("coal", max_coal)))
	coal = clampf(float(start_cfg.get("coal", 100.0)), 0.0, max_coal)
	lumber = clampi(int(start_cfg.get("lumber", 12)), 0, max_lumber)
	planks = clampi(int(start_cfg.get("planks", 2)), 0, max_planks)
	ore = clampi(int(start_cfg.get("ore", 0)), 0, max_ore)
	steel = clampi(int(start_cfg.get("steel", 0)), 0, max_steel)
	relics = maxi(0, int(start_cfg.get("relics", 0)))
	food = clampf(float(start_cfg.get("food", 48.0)), 0.0, max_food)
	eggs = maxi(0, int(start_cfg.get("eggs", 3)))
	forage = maxi(0, int(start_cfg.get("forage", 5)))
	morale = clampf(float(start_cfg.get("morale", 70.0)), story_morale_floor, max_morale)
	_low_coal_notified = coal <= low_coal_threshold
	_hungry_notified = food <= 0.0

	is_marching = false
	is_grappled = false
	roaming_workers_active = false
	legs_hp = legs_max_hp
	boilers_hp = boilers_max_hp
	hull_armor_hp = hull_armor_max_hp
	anchor_state = AnchorState.RAISED
	_anchor_progress = 0.0
	_ramp_progress = 0.0
	_area_cleared_notified = false
	_anchor_slam_played = false
	_walk_blend = 0.0
	_show_harpoon_ring = false

	position = clamp_walk_target(spawn_pos)
	target_position = position
	if _mounted_deck != null:
		_mounted_deck.position = _deck_base_local_pos

	_refresh_building_floor_visuals()
	_sync_deck_civilians()
	_recalculate_balance()
	_update_granary_visuals()
	rotation = _target_tilt_rad

	AudioManager.set_titan_marching(false)
	coal_changed.emit(coal, max_coal)
	lumber_changed.emit(lumber)
	planks_changed.emit(planks)
	ore_changed.emit(ore)
	steel_changed.emit(steel)
	relics_changed.emit(relics)
	_emit_crew_economy()
	deck_floors_changed.emit(unlocked_floors, active_floor)
	anchor_state_changed.emit(anchor_state)
	movement_halted.emit()
	queue_redraw()


func apply_campaign_carryover(carry_titan: Dictionary, start_cfg: Dictionary, spawn_pos: Vector2) -> void:
	# Section 3 (leviathan2.md): Keep ALL placed buildings, weapons, floors, Furnace tier, Titan tier, veteran workers, and stockpiles!
	if not carry_titan.is_empty():
		var merged: Dictionary = carry_titan.duplicate(true)
		merged["position"] = [spawn_pos.x, spawn_pos.y]
		merged["target_position"] = [spawn_pos.x, spawn_pos.y]
		merged["is_marching"] = false
		merged["is_grappled"] = false
		merged["anchor_state"] = int(AnchorState.RAISED)
		merged["anchor_progress"] = 0.0
		merged["ramp_progress"] = 0.0
		merged["workers"] = []
		merged["roaming_workers_active"] = false
		restore_state(merged)

	# Ensure minimum starting mission supplies without ever reducing carried-over stockpiles
	var target_floors: int = clampi(int(start_cfg.get("unlocked_floors", 1)), 1, maxi(1, _expansion_floors.size()))
	if target_floors > unlocked_floors:
		unlocked_floors = target_floors
		if _mounted_deck != null:
			_mounted_deck.set_unlocked_floors(unlocked_floors)
	var target_tier: int = clampi(int(start_cfg.get("furnace_tier", 1)), 1, get_max_furnace_tier())
	if target_tier > furnace_tier:
		apply_furnace_tier(target_tier, false)

	max_coal = maxf(max_coal, float(start_cfg.get("coal", max_coal)))
	coal = maxf(coal, clampf(float(start_cfg.get("coal", 60.0)), 0.0, max_coal))
	lumber = maxi(lumber, clampi(int(start_cfg.get("lumber", 12)), 0, max_lumber))
	planks = maxi(planks, clampi(int(start_cfg.get("planks", 2)), 0, max_planks))
	ore = maxi(ore, clampi(int(start_cfg.get("ore", 0)), 0, max_ore))
	steel = maxi(steel, clampi(int(start_cfg.get("steel", 0)), 0, max_steel))
	relics = maxi(relics, maxi(0, int(start_cfg.get("relics", 0))))
	food = maxf(food, clampf(float(start_cfg.get("food", 40.0)), 0.0, max_food))
	morale = maxf(morale, clampf(float(start_cfg.get("morale", 70.0)), story_morale_floor, max_morale))
	furnace_hp = furnace_max_hp
	legs_hp = legs_max_hp
	boilers_hp = boilers_max_hp
	hull_armor_hp = hull_armor_max_hp
	roaming_workers_active = false

	# Refresh crew operators to full health between missions
	main_cannon_op_hp = main_cannon_op_max_hp
	main_cannon_op_alive = true
	main_cannon_op_replace_timer = 0.0
	harpoon_op_hp = harpoon_op_max_hp
	harpoon_op_alive = true
	harpoon_op_replace_timer = 0.0
	is_ram_charging = false
	_ram_timer = 0.0
	_ram_cooldown = 0.0

	position = clamp_walk_target(spawn_pos)
	target_position = position
	if _mounted_deck != null:
		_mounted_deck.position = _deck_base_local_pos

	_recalculate_logistics_and_housing()
	_recalculate_balance()
	_update_granary_visuals()
	AudioManager.set_titan_marching(false)
	coal_changed.emit(coal, max_coal)
	lumber_changed.emit(lumber)
	planks_changed.emit(planks)
	ore_changed.emit(ore)
	steel_changed.emit(steel)
	relics_changed.emit(relics)
	_emit_crew_economy()
	deck_floors_changed.emit(unlocked_floors, active_floor)
	anchor_state_changed.emit(anchor_state)
	movement_halted.emit()
	queue_redraw()


func find_exposed_deck_building(from_world_pos: Vector2) -> DeckBuilding:
	# 1. Blocking intact Obsidian Walls near the raider MUST be smashed through first
	var best_wall: DeckBuilding = null
	var best_wall_d2: float = 190.0 * 190.0
	# 2. High-value exposed deck economy structures (Sawmills, Coops, Granaries, Smelteries, Kitchens)
	var best_priority: DeckBuilding = null
	var best_priority_d2: float = INF
	var best_any: DeckBuilding = null
	var best_any_d2: float = INF
	for bldg in _placed_buildings:
		if not is_instance_valid(bldg) or bldg.is_disabled or bldg.is_turret:
			continue
		var d2: float = from_world_pos.distance_squared_to(bldg.global_position)
		if bldg.is_wall:
			if d2 < best_wall_d2:
				best_wall_d2 = d2
				best_wall = bldg
		if bldg.building_id in ["sawmill", "granary_stockpile", "poultry_coop", "mess_kitchen", "smeltery"]:
			if d2 < best_priority_d2:
				best_priority_d2 = d2
				best_priority = bldg
		if d2 < best_any_d2:
			best_any_d2 = d2
			best_any = bldg
	if best_wall != null:
		return best_wall
	return best_priority if best_priority != null else best_any


func get_cover_bonus_at(world_pos: Vector2) -> float:
	var best_bonus: float = 0.0
	var cover_radius_sq: float = 112.0 * 112.0
	for bldg in _placed_buildings:
		if not is_instance_valid(bldg) or bldg.is_disabled or not bldg.is_wall:
			continue
		if world_pos.distance_squared_to(bldg.global_position) <= cover_radius_sq:
			best_bonus = maxf(best_bonus, bldg.cover_defense_bonus)
	return best_bonus


func try_repair_building_at_tile(tile: Vector2i) -> Dictionary:
	if _mounted_deck == null:
		return { "ok": false }
	var bldg: DeckBuilding = _mounted_deck.get_building_at_tile(tile, active_floor)
	if bldg == null or not is_instance_valid(bldg):
		return { "ok": false }
	if not bldg.is_disabled and bldg.current_hp >= bldg.max_hp:
		return { "ok": false }
	var repair_lumber_cost: int = 4 if bldg.is_disabled else 2
	if lumber < repair_lumber_cost:
		return { "ok": false, "reason": "Need %d Lumber to repair %s" % [repair_lumber_cost, bldg.display_name] }
	lumber -= repair_lumber_cost
	lumber_changed.emit(lumber)
	bldg.repair_now()
	_kick_idle_buildings()
	_update_granary_visuals()
	AudioManager.play_storage_sfx("lumber")
	return { "ok": true, "name": bldg.display_name, "cost": repair_lumber_cost }


func find_active_sponson_target(from_world_pos: Vector2) -> DeckBuilding:
	var best: DeckBuilding = null
	var best_d2: float = INF
	for bldg in _placed_buildings:
		if not is_instance_valid(bldg) or bldg.is_disabled or not bldg.is_turret:
			continue
		var d2: float = from_world_pos.distance_squared_to(bldg.global_position)
		if d2 < best_d2:
			best_d2 = d2
			best = bldg
	return best


func _consume_turret_ammo(coal_cost: float, steel_cost: int) -> bool:
	if coal < coal_cost or steel < steel_cost:
		return false
	if coal_cost > 0.0:
		coal = maxf(0.0, coal - coal_cost)
		coal_changed.emit(coal, max_coal)
	if steel_cost > 0:
		steel -= steel_cost
		steel_changed.emit(steel)
	return true


func _ensure_worker_roster() -> void:
	while _worker_roster.size() < worker_count:
		_worker_roster.append({
			"slot_index": _worker_roster.size(),
			"xp": 0,
			"rank": 0,
		})


func _resolve_veteran_tier(xp: int) -> Dictionary:
	var best: Dictionary = _veteran_tiers[0]
	for tier in _veteran_tiers:
		if xp >= int(tier.get("min_xp", 0)):
			best = tier
	return best


func _apply_roster_to_worker(worker: DeckWorker, slot_idx: int) -> void:
	_ensure_worker_roster()
	var idx: int = clampi(slot_idx, 0, _worker_roster.size() - 1)
	var entry: Dictionary = _worker_roster[idx]
	var xp: int = maxi(0, int(entry.get("xp", 0)))
	var tier: Dictionary = _resolve_veteran_tier(xp)
	entry["rank"] = int(tier.get("rank", 0))
	worker.apply_veteran_stats(
		int(tier.get("rank", 0)),
		xp,
		float(tier.get("speed_multiplier", 1.0)),
		int(tier.get("carry_bonus", 0))
	)


func _award_worker_xp(slot_idx: int, xp_gain: int) -> void:
	if xp_gain <= 0:
		return
	_ensure_worker_roster()
	var idx: int = clampi(slot_idx, 0, _worker_roster.size() - 1)
	var entry: Dictionary = _worker_roster[idx]
	var prev_rank: int = int(entry.get("rank", 0))
	var new_xp: int = maxi(0, int(entry.get("xp", 0)) + xp_gain)
	var tier: Dictionary = _resolve_veteran_tier(new_xp)
	var new_rank: int = int(tier.get("rank", 0))
	entry["xp"] = new_xp
	entry["rank"] = new_rank

	for worker in _active_workers:
		if is_instance_valid(worker) and int(worker.get_meta("slot_index", -1)) == idx:
			worker.apply_veteran_stats(
				new_rank,
				new_xp,
				float(tier.get("speed_multiplier", 1.0)),
				int(tier.get("carry_bonus", 0))
			)

	if new_rank > prev_rank:
		AudioManager.play_sfx("deposit_chime")
		worker_promoted.emit(idx, str(tier.get("title", "Veteran")))


func award_sector_survival_xp() -> void:
	_ensure_worker_roster()
	for i in range(_worker_roster.size()):
		_award_worker_xp(i, xp_per_sector_survived)


func grant_lowest_worker_xp(xp_gain: int) -> int:
	_ensure_worker_roster()
	var best_idx: int = 0
	var lowest_xp: int = 9999999
	for i in range(_worker_roster.size()):
		var cur_xp: int = int((_worker_roster[i] as Dictionary).get("xp", 0))
		if cur_xp < lowest_xp:
			lowest_xp = cur_xp
			best_idx = i
	_award_worker_xp(best_idx, xp_gain)
	return best_idx


func get_max_furnace_tier() -> int:
	return maxi(1, _furnace_tiers.size())


func get_furnace_tier_info(tier_num: int) -> Dictionary:
	for t in _furnace_tiers:
		if int(t.get("tier", 1)) == tier_num:
			return t
	if not _furnace_tiers.is_empty():
		var idx: int = clampi(tier_num - 1, 0, _furnace_tiers.size() - 1)
		return _furnace_tiers[idx]
	return {}


func get_next_furnace_tier_info() -> Dictionary:
	if furnace_tier >= get_max_furnace_tier():
		return {}
	return get_furnace_tier_info(furnace_tier + 1)


func apply_furnace_tier(tier_num: int, keep_current_hp: bool = true) -> void:
	var clamped: int = clampi(tier_num, 1, get_max_furnace_tier())
	var info: Dictionary = get_furnace_tier_info(clamped)
	var prev_max_hp: int = furnace_max_hp
	furnace_tier = clamped
	if not info.is_empty():
		var new_max_hp: int = maxi(100, int(info.get("max_hp", furnace_max_hp)))
		furnace_max_hp = new_max_hp
		if keep_current_hp:
			var hp_gain: int = maxi(0, new_max_hp - prev_max_hp)
			furnace_hp = clampi(furnace_hp + hp_gain, 1, furnace_max_hp)
		else:
			furnace_hp = furnace_max_hp
		furnace_coal_burn_multiplier = clampf(float(info.get("coal_burn_multiplier", 1.0)), 0.25, 1.5)
		tilt_threshold_tons = maxf(2.0, float(info.get("tilt_threshold_tons", tilt_threshold_tons)))
		max_imbalance_tons = maxf(tilt_threshold_tons + 6.0, float(info.get("max_imbalance_tons", max_imbalance_tons)))
	if clamped > unlocked_floors:
		unlock_floors_up_to(clamped)
	_recalculate_balance()
	queue_redraw()


func can_upgrade_furnace() -> Dictionary:
	var next_info: Dictionary = get_next_furnace_tier_info()
	if next_info.is_empty():
		return { "ok": false, "reason": "Heart Furnace already at Max Tier" }
	var req_steel: int = maxi(0, int(next_info.get("cost_steel", 0)))
	var req_coal: float = maxf(0.0, float(next_info.get("cost_coal", 0)))
	var req_relics: int = maxi(0, int(next_info.get("cost_relics", 0)))
	if steel < req_steel or coal < req_coal or relics < req_relics:
		return {
			"ok": false,
			"reason": "Need %d Steel, %d Coal, %d Relic%s" % [req_steel, int(round(req_coal)), req_relics, "" if req_relics == 1 else "s"],
		}
	return { "ok": true, "next": next_info }


func try_upgrade_furnace() -> Dictionary:
	var check: Dictionary = can_upgrade_furnace()
	if not bool(check.get("ok", false)):
		return check
	var next_info: Dictionary = check["next"] as Dictionary
	var req_steel: int = maxi(0, int(next_info.get("cost_steel", 0)))
	var req_coal: float = maxf(0.0, float(next_info.get("cost_coal", 0)))
	var req_relics: int = maxi(0, int(next_info.get("cost_relics", 0)))

	if req_steel > 0:
		steel -= req_steel
		steel_changed.emit(steel)
	if req_coal > 0.0:
		coal = maxf(0.0, coal - req_coal)
		coal_changed.emit(coal, max_coal)
	if req_relics > 0:
		relics -= req_relics
		relics_changed.emit(relics)

	var next_tier: int = int(next_info.get("tier", furnace_tier + 1))
	var tier_name: String = str(next_info.get("name", "Tier %d" % next_tier))
	apply_furnace_tier(next_tier, true)
	AudioManager.play_sfx("victory_fanfare")
	furnace_upgraded.emit(furnace_tier, tier_name)
	return { "ok": true, "tier": furnace_tier, "name": tier_name }


func has_resource_amount(res_type: String, amount: float) -> bool:
	match res_type:
		"coal":
			return coal >= amount
		"lumber":
			return lumber >= int(round(amount))
		"planks":
			return planks >= int(round(amount))
		"ore":
			return ore >= int(round(amount))
		"steel":
			return steel >= int(round(amount))
		"relics":
			return relics >= int(round(amount))
		"food":
			return food >= amount
	return false


func spend_resource_amount(res_type: String, amount: float) -> bool:
	if not has_resource_amount(res_type, amount):
		return false
	match res_type:
		"coal":
			coal = maxf(0.0, coal - amount)
			coal_changed.emit(coal, max_coal)
		"lumber":
			lumber = maxi(0, lumber - int(round(amount)))
			lumber_changed.emit(lumber)
		"planks":
			planks = maxi(0, planks - int(round(amount)))
			planks_changed.emit(planks)
		"ore":
			ore = maxi(0, ore - int(round(amount)))
			ore_changed.emit(ore)
		"steel":
			steel = maxi(0, steel - int(round(amount)))
			steel_changed.emit(steel)
		"relics":
			relics = maxi(0, relics - int(round(amount)))
			relics_changed.emit(relics)
		"food":
			food = maxf(0.0, food - amount)
			_emit_crew_economy()
		_:
			return false
	_update_granary_visuals()
	return true


func add_resource_amount(res_type: String, amount: float, play_sfx: bool = true) -> void:
	if amount <= 0.0:
		return
	var amt_i: int = maxi(1, int(round(amount)))
	match res_type:
		"coal":
			coal = minf(max_coal, coal + amount)
			coal_changed.emit(coal, max_coal)
			if play_sfx:
				AudioManager.play_stockpile_sfx("coal", amt_i)
			_kick_idle_buildings()
		"lumber":
			lumber = mini(max_lumber, lumber + int(round(amount)))
			lumber_changed.emit(lumber)
			if play_sfx:
				AudioManager.play_stockpile_sfx("lumber", amt_i)
			_kick_idle_buildings()
		"planks":
			planks = mini(max_planks, planks + int(round(amount)))
			planks_changed.emit(planks)
			if play_sfx:
				AudioManager.play_stockpile_sfx("planks", amt_i)
		"ore":
			ore = mini(max_ore, ore + int(round(amount)))
			ore_changed.emit(ore)
			if play_sfx:
				AudioManager.play_stockpile_sfx("ore", amt_i)
			_kick_idle_buildings()
		"steel":
			steel = mini(max_steel, steel + int(round(amount)))
			steel_changed.emit(steel)
			if play_sfx:
				AudioManager.play_stockpile_sfx("steel", amt_i)
		"relics":
			relics += int(round(amount))
			relics_changed.emit(relics)
			if play_sfx:
				AudioManager.play_stockpile_sfx("relics", amt_i)
		"food":
			food = minf(max_food, food + amount)
			_hungry_notified = false
			_emit_crew_economy()
			if play_sfx:
				AudioManager.play_stockpile_sfx("food", amt_i)
	_update_granary_visuals()


func get_worker_speed_multiplier() -> float:
	if food <= 0.0:
		return starving_worker_speed_multiplier
	if morale >= high_morale_threshold:
		return high_morale_worker_bonus
	return 1.0


func get_speech_anchor() -> Dictionary:
	var valid_workers: Array[DeckWorker] = []
	for worker in _active_workers:
		if is_instance_valid(worker):
			valid_workers.append(worker)
	if not valid_workers.is_empty():
		var chosen: DeckWorker = valid_workers[randi() % valid_workers.size()]
		return { "node": chosen, "offset": Vector2(0.0, -44.0) }
	return {
		"node": self,
		"offset": Vector2(randf_range(-160.0, 160.0), deck_elevation_y - 36.0),
	}


func _emit_crew_economy() -> void:
	_last_emitted_food_int = ceili(food)
	_last_emitted_morale_int = int(round(morale))
	crew_economy_changed.emit(food, max_food, eggs, forage, morale, max_morale)


func _kick_idle_buildings() -> void:
	for bldg in _placed_buildings:
		if not is_instance_valid(bldg) or bldg.is_producing or bldg.is_turret or bldg.is_utility or bldg.is_disabled:
			continue

		if bldg.building_id == "sawmill":
			if lumber >= bldg.input_lumber and planks < max_planks:
				lumber -= bldg.input_lumber
				lumber_changed.emit(lumber)
				bldg.start_cycle()
		elif bldg.building_id == "poultry_coop":
			if bldg.input_lumber > 0 and lumber >= bldg.input_lumber:
				lumber -= bldg.input_lumber
				lumber_changed.emit(lumber)
				bldg.start_cycle()
			elif bldg.input_forage > 0 and forage >= bldg.input_forage:
				forage -= bldg.input_forage
				_emit_crew_economy()
				bldg.start_cycle()
		elif bldg.building_id == "mess_kitchen":
			if eggs >= bldg.input_eggs and forage >= bldg.input_forage:
				eggs -= bldg.input_eggs
				forage -= bldg.input_forage
				_emit_crew_economy()
				bldg.start_cycle()
		elif bldg.building_id == "smeltery":
			if ore >= bldg.input_ore and coal >= bldg.input_coal and steel < max_steel:
				ore -= bldg.input_ore
				coal = maxf(0.0, coal - bldg.input_coal)
				ore_changed.emit(ore)
				coal_changed.emit(coal, max_coal)
				bldg.start_cycle()
		elif bldg.building_id == "heavy_armory":
			if lumber >= bldg.input_lumber and ore >= bldg.input_ore and (steel < max_steel or planks < max_planks):
				lumber -= bldg.input_lumber
				ore -= bldg.input_ore
				lumber_changed.emit(lumber)
				ore_changed.emit(ore)
				bldg.start_cycle()


func adjust_morale(delta_morale: float) -> void:
	morale = clampf(morale + delta_morale, story_morale_floor, max_morale)
	_emit_crew_economy()


func set_story_bonuses(speed_mult: float, prod_bonus: int, morale_floor_val: float) -> void:
	story_move_speed_multiplier = clampf(speed_mult, 1.0, 2.0)
	story_production_bonus = maxi(0, prod_bonus)
	story_morale_floor = clampf(morale_floor_val, 0.0, max_morale)
	if morale < story_morale_floor:
		morale = story_morale_floor
		_emit_crew_economy()


func _on_building_production_completed(building: DeckBuilding) -> void:
	if not is_instance_valid(building):
		return

	if building.output_planks > 0:
		planks = mini(max_planks, planks + building.output_planks + story_production_bonus)
		planks_changed.emit(planks)
		AudioManager.play_storage_sfx("planks")

	if building.output_eggs > 0:
		eggs += building.output_eggs + story_production_bonus
		_emit_crew_economy()
		AudioManager.play_storage_sfx("eggs")

	if building.output_rations > 0:
		var ration_count: int = building.output_rations + story_production_bonus
		food = minf(max_food, food + ration_food_value * float(ration_count))
		morale = minf(max_morale, morale + ration_morale_bonus * float(ration_count))
		_hungry_notified = false
		_emit_crew_economy()
		AudioManager.play_storage_sfx("food")
		crew_speech_event.emit("rations_served")

	if building.output_steel > 0:
		steel = mini(max_steel, steel + building.output_steel + story_production_bonus)
		steel_changed.emit(steel)
		AudioManager.play_storage_sfx("steel")

	_update_granary_visuals()
	_kick_idle_buildings()


func _recalculate_balance() -> void:
	var port_t: float = 0.0
	var stbd_t: float = 0.0

	for bldg in _placed_buildings:
		if not is_instance_valid(bldg):
			continue
		if not bldg.sponson_id.is_empty():
			if bldg.sponson_side == "port":
				port_t += bldg.weight_tons
			else:
				stbd_t += bldg.weight_tons
			continue

		var tiles: Array[Vector2i] = bldg.get_occupied_tiles()
		if tiles.is_empty():
			continue
		var per_tile: float = bldg.weight_tons / float(tiles.size())
		for cell in tiles:
			# In 2:1 isometric view, x = (gx - gy) * half_w:
			# gx < gy sits on screen-left (Port), gx > gy sits on screen-right (Starboard).
			if cell.x < cell.y:
				port_t += per_tile
			elif cell.x > cell.y:
				stbd_t += per_tile
			else:
				port_t += per_tile * 0.5
				stbd_t += per_tile * 0.5

	port_weight_tons = port_t
	starboard_weight_tons = stbd_t

	var eff_max_imbalance: float = max_imbalance_tons + get_floor_capacity_bonus_tons()
	var eff_tilt_threshold: float = tilt_threshold_tons + get_floor_tilt_threshold_bonus_tons()
	var imbalance: float = starboard_weight_tons - port_weight_tons
	var abs_imb: float = absf(imbalance)
	var normalized: float = clampf(imbalance / maxf(1.0, eff_max_imbalance), -1.0, 1.0)

	if abs_imb < eff_tilt_threshold:
		_target_tilt_rad = 0.0
		speed_penalty_ratio = 0.0
		_heavy_tilt_notified = false
	else:
		var severity: float = clampf(abs_imb / maxf(1.0, eff_max_imbalance), 0.0, 1.0)
		_target_tilt_rad = deg_to_rad(signf(imbalance) * severity * max_tilt_degrees)
		speed_penalty_ratio = severity * max_speed_penalty_ratio
		if not _heavy_tilt_notified:
			_heavy_tilt_notified = true
			crew_speech_event.emit("heavy_tilt")

	balance_changed.emit(port_weight_tons, starboard_weight_tons, normalized, speed_penalty_ratio)


func get_hull_half_extents() -> Vector2:
	return Vector2(_deck_half_w + hull_padding, _deck_half_h + hull_padding * 0.5)


func get_deck_center_world() -> Vector2:
	return to_global(Vector2(0.0, deck_elevation_y - _get_hull_bob()))


func get_furnace_world_pos() -> Vector2:
	var hull_hh: float = _deck_half_h + hull_padding * 0.5
	return to_global(Vector2(0.0, deck_elevation_y - hull_hh + 28.0 - _get_hull_bob()))


func set_furnace_max_hp(hp: int) -> void:
	furnace_max_hp = maxi(1, hp)
	furnace_hp = furnace_max_hp
	queue_redraw()


func restore_furnace_hp() -> void:
	furnace_hp = furnace_max_hp
	_furnace_hit_flash = 0.0
	queue_redraw()


func take_furnace_damage(amount: int) -> void:
	if furnace_hp <= 0:
		return
	var dmg: int = maxi(0, amount)
	furnace_hp = maxi(0, furnace_hp - dmg)
	if dmg > 0:
		hull_armor_hp = maxi(0, hull_armor_hp - maxi(1, int(round(float(dmg) * 0.45))))
		legs_hp = maxi(0, legs_hp - maxi(1, int(round(float(dmg) * 0.30))))
		boilers_hp = maxi(0, boilers_hp - maxi(1, int(round(float(dmg) * 0.25))))
		titan_parts_changed.emit()
	_furnace_hit_flash = 0.14
	AudioManager.play_sfx("furnace_pulse")
	queue_redraw()
	if furnace_hp <= 0:
		player_furnace_destroyed.emit()


func can_afford(lumber_cost: int, planks_cost: int) -> bool:
	return lumber >= lumber_cost and planks >= planks_cost


func spend_resources(lumber_cost: int, planks_cost: int) -> bool:
	if not can_afford(lumber_cost, planks_cost):
		return false
	if lumber_cost > 0:
		lumber -= lumber_cost
		lumber_changed.emit(lumber)
	if planks_cost > 0:
		planks -= planks_cost
		planks_changed.emit(planks)
	_update_granary_visuals()
	return true


func award_salvage(add_coal: float, add_lumber: int, add_planks: int) -> void:
	if add_coal > 0.0:
		coal = minf(max_coal, coal + add_coal)
		coal_changed.emit(coal, max_coal)
		AudioManager.play_stockpile_sfx("coal", maxi(1, int(round(add_coal))))
	if add_lumber > 0:
		lumber = mini(max_lumber, lumber + add_lumber)
		lumber_changed.emit(lumber)
		AudioManager.play_stockpile_sfx("lumber", add_lumber)
		_kick_idle_buildings()
	if add_planks > 0:
		planks = mini(max_planks, planks + add_planks)
		planks_changed.emit(planks)
		AudioManager.play_stockpile_sfx("planks", add_planks)
	_update_granary_visuals()


func award_fortress_loot(
	add_coal: float,
	add_lumber: int,
	add_planks: int,
	add_steel: int,
	add_relics: int
) -> void:
	award_salvage(add_coal, add_lumber, add_planks)
	if add_steel > 0:
		steel = mini(max_steel, steel + add_steel)
		steel_changed.emit(steel)
		AudioManager.play_stockpile_sfx("steel", add_steel)
	if add_relics > 0:
		relics += add_relics
		relics_changed.emit(relics)
		AudioManager.play_stockpile_sfx("relics", add_relics)
	_update_granary_visuals()


func award_terrain_drops(drops: Dictionary) -> void:
	var add_coal: float = float(drops.get("coal", 0.0))
	var add_lumber: int = int(drops.get("lumber", 0))
	var add_ore: int = int(drops.get("ore", 0))
	if add_coal > 0.0 or add_lumber > 0:
		award_salvage(add_coal, add_lumber, 0)
	if add_ore > 0:
		ore = mini(max_ore, ore + add_ore)
		ore_changed.emit(ore)
		AudioManager.play_stockpile_sfx("ore", add_ore)
		_kick_idle_buildings()


func get_ground_foot_local_offsets(include_stride: bool = true) -> Array[Vector2]:
	var hull_hw: float = _deck_half_w + hull_padding
	var hull_hh: float = _deck_half_h + hull_padding * 0.5
	var top_pt := Vector2(0.0, deck_elevation_y - hull_hh)
	var right_pt := Vector2(hull_hw, deck_elevation_y)
	var bottom_pt := Vector2(0.0, deck_elevation_y + hull_hh)
	var left_pt := Vector2(-hull_hw, deck_elevation_y)

	var nw_hip: Vector2 = top_pt.lerp(left_pt, 0.56) + Vector2(0.0, 24.0)
	var ne_hip: Vector2 = top_pt.lerp(right_pt, 0.56) + Vector2(0.0, 24.0)
	var sw_hip: Vector2 = left_pt.lerp(bottom_pt, 0.48) + Vector2(0.0, hull_thickness * 0.72)
	var se_hip: Vector2 = right_pt.lerp(bottom_pt, 0.48) + Vector2(0.0, hull_thickness * 0.72)

	var nw_base: Vector2 = nw_hip + Vector2(-leg_spread_x * 1.20, -14.0 + leg_drop_y * 0.78)
	var ne_base: Vector2 = ne_hip + Vector2(leg_spread_x * 1.20, -14.0 + leg_drop_y * 0.78)
	var sw_base: Vector2 = sw_hip + Vector2(-leg_spread_x * 1.20, 24.0 + leg_drop_y * 0.92)
	var se_base: Vector2 = se_hip + Vector2(leg_spread_x * 1.20, 24.0 + leg_drop_y * 0.92)

	if not include_stride or _walk_blend <= 0.001:
		return [nw_base, ne_base, sw_base, se_base]

	var stride_a: Vector2 = _move_dir * (sin(_walk_phase) * leg_stride_x * _walk_blend)
	var stride_b: Vector2 = _move_dir * (sin(_walk_phase + PI) * leg_stride_x * _walk_blend)
	return [nw_base + stride_a, ne_base + stride_b, sw_base + stride_b, se_base + stride_a]


func get_ground_foot_world_positions(origin: Vector2 = global_position, include_stride: bool = true) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for off in get_ground_foot_local_offsets(include_stride):
		out.append(origin + off)
	return out


func get_ysort_line_y() -> float:
	var hull_hh: float = _deck_half_h + hull_padding * 0.5
	var hull_bottom_local_y: float = deck_elevation_y + hull_hh + hull_thickness - 8.0
	var front_foot_local_y: float = deck_elevation_y + hull_hh * 0.48 + hull_thickness * 0.72 + 24.0 + leg_drop_y * 0.92 - 6.0
	return global_position.y + maxf(hull_bottom_local_y, front_foot_local_y)


func _physics_process(_delta: float) -> void:
	if _forest_ground == null:
		return
	if is_marching or is_ram_charging or not _last_crush_world_pos.is_finite() or global_position.distance_squared_to(_last_crush_world_pos) > 4.0:
		_perform_titan_terrain_crush()
		_last_crush_world_pos = global_position


func _perform_titan_terrain_crush() -> void:
	if _forest_ground == null:
		return
	var ti_cfg: Dictionary = TerrainPhysics.get_section("titan")
	if not bool(ti_cfg.get("crush_enabled", true)):
		return
	var foot_rx: float = float(ti_cfg.get("foot_crush_rx", ti_cfg.get("crush_radius", 62.0)))
	var foot_ry: float = float(ti_cfg.get("foot_crush_ry", 34.0))
	var feet: Array[Vector2] = get_ground_foot_world_positions(global_position, true)
	var hull_center := Vector2.ZERO
	var hull_rx: float = 0.0
	var hull_ry: float = 0.0
	if bool(ti_cfg.get("hull_crush_enabled", true)):
		hull_center = global_position + Vector2(0.0, float(ti_cfg.get("hull_crush_offset_y", 140.0)))
		hull_rx = (_deck_half_w + hull_padding) * float(ti_cfg.get("hull_crush_scale_x", 0.62))
		hull_ry = (_deck_half_h + hull_padding * 0.5) * float(ti_cfg.get("hull_crush_scale_y", 0.52))
	var res: Dictionary = _forest_ground.crush_terrain_under(feet, foot_rx, foot_ry, hull_center, hull_rx, hull_ry)
	var lum: int = int(res.get("lumber", 0))
	if lum > 0:
		award_terrain_drops({ "lumber": lum })
	var max_ev: int = maxi(1, int(ti_cfg.get("crush_max_events_per_tick", 3)))
	var emitted: int = 0
	var evs_raw: Variant = res.get("events", [])
	if evs_raw is Array:
		for ev in evs_raw as Array:
			if not (ev is Dictionary):
				continue
			var k: String = str((ev as Dictionary).get("kind", ""))
			if k != "tree" and k != "bush":
				continue
			terrain_impact.emit((ev as Dictionary).get("pos", global_position) as Vector2, k, 1.0)
			emitted += 1
			if emitted >= max_ev:
				break


func boost_furnace_max_hp(bonus_hp: int) -> void:
	if bonus_hp <= 0:
		return
	furnace_max_hp += bonus_hp
	furnace_hp = mini(furnace_max_hp, furnace_hp + bonus_hp)
	queue_redraw()


func restore_checkpoint_resources(cp_coal: float, cp_lumber: int, cp_planks: int) -> void:
	coal = clampf(cp_coal, 0.0, max_coal)
	lumber = clampi(cp_lumber, 0, max_lumber)
	planks = clampi(cp_planks, 0, max_planks)
	coal_changed.emit(coal, max_coal)
	lumber_changed.emit(lumber)
	planks_changed.emit(planks)
	_update_granary_visuals()
	_kick_idle_buildings()


func set_sector_modifiers(coal_burn_mult: float) -> void:
	sector_coal_burn_multiplier = maxf(0.25, coal_burn_mult)


func prepare_sector_transition(spawn_pos: Vector2) -> void:
	# Bank any in-flight worker cargo cleanly before relocating across sectors
	for worker in _active_workers:
		if is_instance_valid(worker):
			if worker.carried_amount > 0:
				_credit_harvested_resource(worker.carried_resource_type, worker.carried_amount)
			worker.queue_free()
	_active_workers.clear()
	_pending_worker_spawns = 0

	is_marching = false
	is_grappled = false
	anchor_state = AnchorState.RAISED
	_anchor_progress = 0.0
	_ramp_progress = 0.0
	_area_cleared_notified = false
	_anchor_slam_played = false
	_walk_blend = 0.0
	_show_harpoon_ring = false

	position = clamp_walk_target(spawn_pos)
	target_position = position
	if _mounted_deck != null:
		_mounted_deck.position = _deck_base_local_pos

	AudioManager.set_titan_marching(false)
	movement_halted.emit()
	anchor_state_changed.emit(anchor_state)
	queue_redraw()


func reset_transient_state() -> void:
	is_marching = false
	is_grappled = false
	is_ram_charging = false
	_ram_timer = 0.0
	_ram_cooldown = 0.0
	_ram_impact_cooldown = 0.0
	_ram_hit_enemy = false
	heart_surge_active = false
	heart_surge_timer = 0.0
	heart_surge_cooldown = 0.0
	heart_overheat_timer = 0.0
	stomp_cooldown = 0.0
	main_cannon_cooldown = 0.0
	main_cannon_flash = 0.0
	main_cannon_recoil = 0.0
	main_cannon_op_hp = main_cannon_op_max_hp
	main_cannon_op_alive = true
	main_cannon_op_replace_timer = 0.0
	harpoon_op_hp = harpoon_op_max_hp
	harpoon_op_alive = true
	harpoon_op_replace_timer = 0.0
	_ram_hit_fortress = false
	_terrain_stall_timer = 0.0
	_terrain_blocked_alert_cd = 0.0
	_mud_trail_cooldown = 0.0
	_walk_blend = 0.0
	_show_harpoon_ring = false
	target_position = position
	anchor_state = AnchorState.RAISED
	_anchor_progress = 0.0
	_ramp_progress = 0.0
	_anchor_slam_played = false
	roaming_workers_active = false
	for worker in _active_workers:
		if is_instance_valid(worker):
			worker.queue_free()
	_active_workers.clear()
	_pending_worker_spawns = 0
	AudioManager.set_titan_marching(false)
	movement_halted.emit()
	anchor_state_changed.emit(anchor_state)
	queue_redraw()


func serialize_state() -> Dictionary:
	_ensure_worker_roster()
	var buildings_arr: Array = []
	for bldg in _placed_buildings:
		if is_instance_valid(bldg):
			buildings_arr.append(bldg.serialize_state())

	var workers_arr: Array = []
	for worker in _active_workers:
		if is_instance_valid(worker):
			workers_arr.append(worker.serialize_state(_forest_ground))

	var roster_arr: Array = []
	for entry in _worker_roster:
		roster_arr.append({
			"slot_index": int(entry.get("slot_index", 0)),
			"xp": int(entry.get("xp", 0)),
			"rank": int(entry.get("rank", 0)),
		})

	return {
		"position": [position.x, position.y],
		"coal": coal,
		"max_coal": max_coal,
		"lumber": lumber,
		"planks": planks,
		"ore": ore,
		"steel": steel,
		"relics": relics,
		"furnace_tier": furnace_tier,
		"titan_tier": titan_tier,
		"unlocked_floors": unlocked_floors,
		"active_floor": active_floor,
		"worker_count": worker_count,
		"civilian_count": civilian_count,
		"weapon_operators": {
			"main_cannon_hp": main_cannon_op_hp,
			"main_cannon_alive": main_cannon_op_alive,
			"main_cannon_replace_timer": main_cannon_op_replace_timer,
			"main_cannon_is_hero": main_cannon_is_hero,
			"harpoon_hp": harpoon_op_hp,
			"harpoon_alive": harpoon_op_alive,
			"harpoon_replace_timer": harpoon_op_replace_timer,
			"harpoon_is_hero": harpoon_is_hero,
		},
		"storage_caps": {
			"lumber": max_lumber,
			"planks": max_planks,
			"ore": max_ore,
			"steel": max_steel,
			"food": max_food,
		},
		"sector_coal_burn_multiplier": sector_coal_burn_multiplier,
		"food": food,
		"max_food": max_food,
		"eggs": eggs,
		"forage": forage,
		"morale": morale,
		"max_morale": max_morale,
		"furnace_hp": furnace_hp,
		"furnace_max_hp": furnace_max_hp,
		"legs_hp": legs_hp,
		"boilers_hp": boilers_hp,
		"hull_armor_hp": hull_armor_hp,
		"roaming_workers_active": roaming_workers_active,
		"has_spiked_armor": has_spiked_armor,
		"has_steam_vents": has_steam_vents,
		"has_reinforced_legs": has_reinforced_legs,
		"is_marching": is_marching,
		"target_position": [target_position.x, target_position.y],
		"anchor_state": int(anchor_state),
		"anchor_progress": _anchor_progress,
		"ramp_progress": _ramp_progress,
		"area_cleared_notified": _area_cleared_notified,
		"is_grappled": is_grappled,
		"rotation": rotation,
		"buildings": buildings_arr,
		"workers": workers_arr,
		"worker_roster": roster_arr,
	}


func restore_state(data: Dictionary) -> void:
	# Clear existing placed buildings and workers safely
	for bldg in _placed_buildings:
		if is_instance_valid(bldg):
			if _mounted_deck != null:
				_mounted_deck.unregister_building(bldg)
			bldg.queue_free()
	_placed_buildings.clear()

	for worker in _active_workers:
		if is_instance_valid(worker):
			worker.queue_free()
	_active_workers.clear()
	_pending_worker_spawns = 0

	var pos_raw: Variant = data.get("position", [0.0, 0.0])
	if pos_raw is Array and (pos_raw as Array).size() >= 2:
		var arr: Array = pos_raw as Array
		position = clamp_walk_target(Vector2(float(arr[0]), float(arr[1])))

	max_coal = maxf(1.0, float(data.get("max_coal", max_coal)))
	coal = clampf(float(data.get("coal", max_coal)), 0.0, max_coal)
	lumber = maxi(0, int(data.get("lumber", 0)))
	planks = maxi(0, int(data.get("planks", 0)))
	ore = maxi(0, int(data.get("ore", 0)))
	steel = maxi(0, int(data.get("steel", 0)))
	relics = maxi(0, int(data.get("relics", 0)))
	worker_count = maxi(1, int(data.get("worker_count", base_worker_cap)))
	civilian_count = clampi(int(data.get("civilian_count", 2)), 0, max_civilians)
	_sync_deck_civilians()
	sector_coal_burn_multiplier = maxf(0.25, float(data.get("sector_coal_burn_multiplier", 1.0)))
	max_food = maxf(10.0, float(data.get("max_food", base_max_food)))
	food = clampf(float(data.get("food", 40.0)), 0.0, max_food)
	eggs = maxi(0, int(data.get("eggs", 2)))
	forage = maxi(0, int(data.get("forage", 4)))
	max_morale = maxf(10.0, float(data.get("max_morale", max_morale)))
	morale = clampf(float(data.get("morale", 75.0)), 0.0, max_morale)
	_low_coal_notified = coal <= low_coal_threshold
	_hungry_notified = food <= 0.0

	# Restore persistent Worker Veteran XP & tiers
	_worker_roster.clear()
	var roster_raw: Variant = data.get("worker_roster", [])
	if roster_raw is Array:
		for r_item in roster_raw as Array:
			if r_item is Dictionary:
				var r_dict: Dictionary = r_item as Dictionary
				var xp_val: int = maxi(0, int(r_dict.get("xp", 0)))
				var tier: Dictionary = _resolve_veteran_tier(xp_val)
				_worker_roster.append({
					"slot_index": int(r_dict.get("slot_index", _worker_roster.size())),
					"xp": xp_val,
					"rank": int(tier.get("rank", 0)),
				})
	_ensure_worker_roster()

	var max_f: int = maxi(1, _expansion_floors.size())
	unlocked_floors = clampi(int(data.get("unlocked_floors", 1)), 1, max_f)
	titan_tier = clampi(int(data.get("titan_tier", unlocked_floors)), 1, 5)
	var saved_tier: int = clampi(int(data.get("furnace_tier", 1)), 1, get_max_furnace_tier())
	apply_furnace_tier(saved_tier, false)
	unlocked_floors = clampi(maxi(unlocked_floors, saved_tier), 1, max_f)
	active_floor = clampi(int(data.get("active_floor", 0)), 0, unlocked_floors - 1)
	if _mounted_deck != null:
		_mounted_deck.set_unlocked_floors(unlocked_floors)
		_mounted_deck.set_active_floor(active_floor)
	furnace_max_hp = maxi(1, int(data.get("furnace_max_hp", furnace_max_hp)))
	furnace_hp = clampi(int(data.get("furnace_hp", furnace_max_hp)), 0, furnace_max_hp)
	legs_hp = clampi(int(data.get("legs_hp", legs_max_hp)), 0, legs_max_hp)
	boilers_hp = clampi(int(data.get("boilers_hp", boilers_max_hp)), 0, boilers_max_hp)
	hull_armor_hp = clampi(int(data.get("hull_armor_hp", hull_armor_max_hp)), 0, hull_armor_max_hp)
	roaming_workers_active = bool(data.get("roaming_workers_active", false))
	has_spiked_armor = bool(data.get("has_spiked_armor", false))
	has_steam_vents = bool(data.get("has_steam_vents", false))
	has_reinforced_legs = bool(data.get("has_reinforced_legs", false))
	heart_surge_active = false
	heart_surge_timer = 0.0
	heart_overheat_timer = 0.0
	_furnace_hit_flash = 0.0

	var ops_raw: Variant = data.get("weapon_operators", {})
	var ops: Dictionary = ops_raw if ops_raw is Dictionary else {}
	main_cannon_op_hp = clampi(int(ops.get("main_cannon_hp", main_cannon_op_max_hp)), 0, main_cannon_op_max_hp)
	main_cannon_op_alive = bool(ops.get("main_cannon_alive", main_cannon_op_hp > 0))
	main_cannon_op_replace_timer = maxf(0.0, float(ops.get("main_cannon_replace_timer", 0.0)))
	main_cannon_is_hero = bool(ops.get("main_cannon_is_hero", false))
	harpoon_op_hp = clampi(int(ops.get("harpoon_hp", harpoon_op_max_hp)), 0, harpoon_op_max_hp)
	harpoon_op_alive = bool(ops.get("harpoon_alive", harpoon_op_hp > 0))
	harpoon_op_replace_timer = maxf(0.0, float(ops.get("harpoon_replace_timer", 0.0)))
	harpoon_is_hero = bool(ops.get("harpoon_is_hero", false))
	is_ram_charging = false
	_ram_timer = 0.0

	is_marching = bool(data.get("is_marching", false))
	var tgt_raw: Variant = data.get("target_position", [position.x, position.y])
	if tgt_raw is Array and (tgt_raw as Array).size() >= 2:
		var t_arr: Array = tgt_raw as Array
		target_position = clamp_walk_target(Vector2(float(t_arr[0]), float(t_arr[1])))
	else:
		target_position = position

	anchor_state = int(data.get("anchor_state", int(AnchorState.RAISED))) as AnchorState
	_anchor_progress = clampf(float(data.get("anchor_progress", 0.0)), 0.0, 1.0)
	_ramp_progress = clampf(float(data.get("ramp_progress", 0.0)), 0.0, 1.0)
	_area_cleared_notified = bool(data.get("area_cleared_notified", false))
	_anchor_slam_played = _anchor_progress >= 0.9
	is_grappled = bool(data.get("is_grappled", false))
	_walk_blend = 0.0
	_show_harpoon_ring = false

	# Restore placed deck buildings across all floors & Port/Starboard Side Weapon Sponsons
	var bldgs_raw: Variant = data.get("buildings", [])
	if bldgs_raw is Array and _mounted_deck != null and _building_container != null:
		for item in bldgs_raw as Array:
			if not (item is Dictionary):
				continue
			var b_dict: Dictionary = item as Dictionary
			var b_id: String = str(b_dict.get("building_id", "sawmill"))
			var cfg: Dictionary = get_building_config(b_id)
			if cfg.is_empty():
				b_id = "sawmill"
				cfg = get_building_config("sawmill")
			var sp_id: String = str(b_dict.get("sponson_id", ""))
			if not sp_id.is_empty():
				if not _mounted_deck.can_place_sponson(sp_id):
					continue
				var sp_cfg: Dictionary = _mounted_deck.get_sponson_config(sp_id)
				var sp_side: String = str(sp_cfg.get("side", "port"))
				var geom: Dictionary = _mounted_deck.get_sponson_origin_and_offsets(sp_id)
				var sp_origin: Vector2i = geom["origin"] as Vector2i
				var sp_offsets: Array[Vector2i] = geom["offsets"] as Array[Vector2i]
				var sp_bldg := DeckBuilding.new()
				sp_bldg.position = _mounted_deck.get_sponson_center_local(sp_id)
				_building_container.add_child(sp_bldg)
				sp_bldg.setup(b_id, sp_origin, cfg, _mounted_deck.tile_width, _mounted_deck.tile_height, 0, 0, sp_offsets, sp_id, sp_side)
				sp_bldg.production_completed.connect(_on_building_production_completed)
				sp_bldg.restore_production_state(
					bool(b_dict.get("is_producing", false)),
					float(b_dict.get("cycle_elapsed", 0.0)),
					int(b_dict.get("burst_counter", 0)),
					float(b_dict.get("fire_cooldown_remaining", 0.0))
				)
				sp_bldg.restore_structural_state(
					int(b_dict.get("current_hp", sp_bldg.max_hp)),
					bool(b_dict.get("is_disabled", false)),
					float(b_dict.get("repair_timer", 0.0)),
					str(b_dict.get("target_priority", "nearest")),
					int(b_dict.get("upgrade_level", 1))
				)
				_mounted_deck.register_building(sp_bldg)
				_placed_buildings.append(sp_bldg)
				continue

			var f_idx: int = clampi(int(b_dict.get("floor_index", 0)), 0, unlocked_floors - 1)
			var rot_steps: int = posmod(int(b_dict.get("rotation_steps", 0)), 4)
			var shape_cells: Array[Vector2i] = get_building_rotated_cells(b_id, rot_steps)
			var org_raw: Variant = b_dict.get("origin", [0, 0])
			if not (org_raw is Array) or (org_raw as Array).size() < 2:
				continue
			var o_arr: Array = org_raw as Array
			var origin := Vector2i(int(o_arr[0]), int(o_arr[1]))
			if not _mounted_deck.can_place_shape(origin, shape_cells, f_idx):
				continue

			var bldg := DeckBuilding.new()
			bldg.position = _mounted_deck.get_shape_center_local(origin, shape_cells, f_idx)
			_building_container.add_child(bldg)
			bldg.setup(
				b_id,
				origin,
				cfg,
				_mounted_deck.tile_width,
				_mounted_deck.tile_height,
				f_idx,
				rot_steps,
				shape_cells,
				"",
				""
			)
			bldg.production_completed.connect(_on_building_production_completed)
			bldg.restore_production_state(
				bool(b_dict.get("is_producing", false)),
				float(b_dict.get("cycle_elapsed", 0.0)),
				int(b_dict.get("burst_counter", 0)),
				float(b_dict.get("fire_cooldown_remaining", 0.0))
			)
			bldg.restore_structural_state(
				int(b_dict.get("current_hp", bldg.max_hp)),
				bool(b_dict.get("is_disabled", false)),
				float(b_dict.get("repair_timer", 0.0)),
				str(b_dict.get("target_priority", "nearest")),
				int(b_dict.get("upgrade_level", 1))
			)
			_mounted_deck.register_building(bldg)
			_placed_buildings.append(bldg)

	_refresh_building_floor_visuals()
	deck_floors_changed.emit(unlocked_floors, active_floor)
	_heavy_tilt_notified = true
	_recalculate_balance()
	_recalculate_logistics_and_housing()
	worker_count = clampi(worker_count, 1, max_workers)
	_ensure_worker_roster()
	_update_granary_visuals()
	rotation = float(data.get("rotation", _target_tilt_rad))

	# Restore active Workers
	var w_mult: float = get_worker_speed_multiplier()
	var workers_raw: Variant = data.get("workers", [])
	if workers_raw is Array and _worker_container != null:
		var deck_spawn_world: Vector2 = to_global(_get_worker_deck_spawn_local())
		var ramp_top_world: Vector2 = to_global(_get_ramp_top_local())
		var ramp_foot_world: Vector2 = to_global(_get_ramp_foot_local())

		for w_item in workers_raw as Array:
			if not (w_item is Dictionary):
				continue
			var w_dict: Dictionary = w_item as Dictionary
			var slot_idx: int = int(w_dict.get("slot_index", _active_workers.size()))
			var worker := DeckWorker.new()
			worker.global_position = deck_spawn_world
			_worker_container.add_child(worker)
			worker.setup(
				worker_walk_speed,
				_anchor_colors,
				_harvest_config,
				deck_spawn_world,
				ramp_top_world,
				ramp_foot_world
			)
			worker.is_roaming_free = roaming_workers_active
			if _worker_dropoff_provider.is_valid():
				worker.set_dropoff_provider(_worker_dropoff_provider)
			worker.set_speed_multiplier(w_mult)
			worker.set_meta("slot_index", slot_idx)
			_apply_roster_to_worker(worker, slot_idx)
			worker.ready_for_task.connect(_on_worker_ready_for_task)
			worker.resource_deposited.connect(_on_worker_resource_deposited)
			worker.returned_to_deck.connect(_on_worker_returned_to_deck)
			worker.died.connect(_on_worker_died)
			_active_workers.append(worker)
			worker.restore_state(w_dict, _forest_ground, _get_worker_clearing_offset(slot_idx))

	if _mounted_deck != null:
		_mounted_deck.position = _deck_base_local_pos

	AudioManager.set_titan_marching(is_marching)
	coal_changed.emit(coal, max_coal)
	lumber_changed.emit(lumber)
	planks_changed.emit(planks)
	ore_changed.emit(ore)
	steel_changed.emit(steel)
	relics_changed.emit(relics)
	_emit_crew_economy()
	anchor_state_changed.emit(anchor_state)
	_kick_idle_buildings()
	queue_redraw()


func set_grappled(locked: bool) -> void:
	is_grappled = locked
	if is_grappled:
		is_marching = false
		movement_halted.emit()
		set_harpoon_range_indicator(false, _harpoon_ring_radius, _harpoon_ring_color)
	queue_redraw()


func set_harpoon_range_indicator(enabled: bool, radius: float, ring_color: Color) -> void:
	var changed: bool = (
		_show_harpoon_ring != enabled
		or not is_equal_approx(_harpoon_ring_radius, radius)
		or _harpoon_ring_color != ring_color
	)
	_show_harpoon_ring = enabled
	_harpoon_ring_radius = radius
	_harpoon_ring_color = ring_color
	if changed:
		queue_redraw()


func is_movement_allowed() -> bool:
	return anchor_state == AnchorState.RAISED and not is_grappled


func get_effective_move_speed() -> float:
	var terrain_mult: float = 1.0
	if _forest_ground != null:
		var t_info: Dictionary = _forest_ground.get_terrain_info_at(global_position)
		terrain_mult = clampf(float(t_info.get("speed_mult", 1.0)), 0.4, 1.5)
	var leg_dmg_ratio: float = 1.0 - (float(legs_hp) / float(maxi(1, legs_max_hp)))
	var leg_mult: float = clampf(1.0 - leg_dmg_ratio * damaged_legs_max_speed_penalty, 0.35, 1.0)
	return move_speed * story_move_speed_multiplier * terrain_mult * leg_mult * get_heart_surge_speed_mult() * (1.0 - speed_penalty_ratio)


func clamp_walk_target(world_pos: Vector2) -> Vector2:
	return Vector2(
		clampf(world_pos.x, walk_bounds_left, walk_bounds_right),
		clampf(world_pos.y, walk_bounds_top, walk_bounds_bottom)
	)


func command_walk_to(world_pos: Vector2) -> bool:
	if is_grappled:
		walk_blocked_grappled.emit()
		return false

	if anchor_state != AnchorState.RAISED:
		walk_blocked_anchored.emit()
		return false

	if coal <= 0.0:
		is_marching = false
		out_of_coal.emit()
		return false

	var clamped: Vector2 = clamp_walk_target(world_pos)
	if clamped.distance_to(position) <= arrival_threshold_px:
		return false

	var was_marching: bool = is_marching
	target_position = clamped
	is_marching = true
	_terrain_stall_timer = 0.0
	if not was_marching:
		crew_speech_event.emit("marching")
	return true


func drop_anchor() -> void:
	if anchor_state != AnchorState.RAISED:
		return

	is_marching = false
	movement_halted.emit()
	_area_cleared_notified = false
	_anchor_slam_played = false

	anchor_state = AnchorState.DROPPING
	anchor_state_changed.emit(anchor_state)
	AudioManager.play_sfx("ramp_clank")
	crew_speech_event.emit("drop_anchor")
	queue_redraw()


func raise_anchor() -> void:
	if anchor_state != AnchorState.ANCHORED:
		return

	_pending_worker_spawns = 0

	var valid_workers: Array[DeckWorker] = []
	for worker in _active_workers:
		if is_instance_valid(worker):
			valid_workers.append(worker)
	_active_workers = valid_workers

	if _active_workers.is_empty():
		anchor_state = AnchorState.RAISING
		anchor_state_changed.emit(anchor_state)
		AudioManager.play_sfx("ramp_clank")
		return

	anchor_state = AnchorState.RECALLING
	anchor_state_changed.emit(anchor_state)

	for worker in _active_workers:
		worker.cancel_and_recall()


func get_collision_radii(hull_scale: float = 0.86, leg_margin: float = 48.0) -> Vector2:
	var ext: Vector2 = get_hull_half_extents()
	return Vector2(
		ext.x * hull_scale + leg_margin,
		ext.y * hull_scale + leg_margin * 0.55
	)


func get_main_cannon_local_pos() -> Vector2:
	var ext: Vector2 = get_hull_half_extents()
	return Vector2(ext.x * 0.42, deck_elevation_y - _get_hull_bob() - ext.y * 0.40)


func get_harpoon_mount_local_pos() -> Vector2:
	var ext: Vector2 = get_hull_half_extents()
	return Vector2(ext.x * 0.48, deck_elevation_y - _get_hull_bob() + ext.y * 0.36)


func get_main_cannon_world_pos() -> Vector2:
	return to_global(get_main_cannon_local_pos())


func get_harpoon_mount_world_pos() -> Vector2:
	return to_global(get_harpoon_mount_local_pos())


func is_main_cannon_manned() -> bool:
	return main_cannon_op_alive


func is_harpoon_manned() -> bool:
	return harpoon_op_alive


func get_ram_cooldown() -> float:
	return _ram_cooldown


func can_start_ram_charge() -> bool:
	if is_ram_charging or _ram_cooldown > 0.0 or anchor_state != AnchorState.RAISED or is_grappled:
		return false
	var ram_raw: Variant = _weapons_cfg.get("ram_charge", {})
	var ram_cfg: Dictionary = ram_raw if ram_raw is Dictionary else {}
	var cost: float = float(ram_cfg.get("coal_cost", 12.0))
	return coal >= cost


func start_ram_charge(dir: Vector2) -> bool:
	if not can_start_ram_charge():
		return false
	var ram_raw: Variant = _weapons_cfg.get("ram_charge", {})
	var ram_cfg: Dictionary = ram_raw if ram_raw is Dictionary else {}
	var cost: float = float(ram_cfg.get("coal_cost", 12.0))
	coal = maxf(0.0, coal - cost)
	coal_changed.emit(coal, max_coal)

	_ram_dir = dir.normalized() if dir.length_squared() > 0.001 else Vector2.RIGHT
	_move_dir = _ram_dir
	is_ram_charging = true
	is_marching = false
	_ram_timer = maxf(0.4, float(ram_cfg.get("duration_sec", 1.25)))
	_ram_cooldown = maxf(3.0, float(ram_cfg.get("cooldown_sec", 11.0)))
	_ram_speed_mult = maxf(1.5, float(ram_cfg.get("speed_multiplier", 2.65)))
	_ram_hit_enemy = false
	_ram_hit_fortress = false
	AudioManager.play_sfx("anchor_slam")
	queue_redraw()
	return true


func resolve_titan_collision(other_titan: EnemyTitan) -> Dictionary:
	var res: Dictionary = {
		"collided": false,
		"impact_pos": Vector2.ZERO,
		"ram_hit": false,
		"sep_normal": Vector2.RIGHT,
	}
	if other_titan == null or not is_instance_valid(other_titan):
		return res

	var col_raw: Variant = _weapons_cfg.get("titan_collision", {})
	var col_cfg: Dictionary = col_raw if col_raw is Dictionary else {}
	var hull_scale: float = clampf(float(col_cfg.get("hull_scale", 0.86)), 0.5, 1.1)
	var leg_margin: float = maxf(10.0, float(col_cfg.get("leg_margin_px", 48.0)))
	var min_gap: float = maxf(0.0, float(col_cfg.get("min_contact_gap_px", 22.0)))

	var r_a: Vector2 = get_collision_radii(hull_scale, leg_margin)
	var r_b: Vector2 = other_titan.get_collision_radii(hull_scale, leg_margin)
	var sum_rx: float = maxf(60.0, r_a.x + r_b.x + min_gap)
	var sum_ry: float = maxf(40.0, r_a.y + r_b.y + min_gap * 0.55)

	var delta_pos: Vector2 = other_titan.global_position - global_position
	var nx: float = delta_pos.x / sum_rx
	var ny: float = delta_pos.y / sum_ry
	var norm_dist: float = sqrt(nx * nx + ny * ny)

	if norm_dist >= 1.0:
		return res

	# Solid hull & leg collision: push apart smoothly, slide tangentially, and never overlap!
	var dir_norm: Vector2 = delta_pos.normalized() if delta_pos.length_squared() > 1.0 else Vector2.RIGHT
	var safe_norm: float = maxf(0.001, norm_dist)
	var target_delta := Vector2((delta_pos.x / safe_norm), (delta_pos.y / safe_norm))
	var push_vec: Vector2 = target_delta - delta_pos

	var player_weight: float = 0.0 if (anchor_state != AnchorState.RAISED) else (0.28 if is_ram_charging else 0.45)
	var enemy_weight: float = 1.0 - player_weight

	global_position = clamp_walk_target(global_position - push_vec * player_weight)
	other_titan.global_position += push_vec * enemy_weight

	# Stop head-on player march into the rival hull while allowing clean tangential sliding
	if is_marching:
		var to_tgt: Vector2 = target_position - position
		if to_tgt.dot(dir_norm) > 0.0:
			var slide_fric: float = clampf(float(col_cfg.get("slide_friction", 0.55)), 0.1, 0.95)
			var tangent := Vector2(-dir_norm.y, dir_norm.x)
			var tang_comp: float = to_tgt.dot(tangent) * slide_fric
			if absf(tang_comp) < 42.0:
				is_marching = false
				target_position = position
				movement_halted.emit()
			else:
				target_position = clamp_walk_target(position + tangent * tang_comp)

	var impact_world: Vector2 = global_position.lerp(other_titan.global_position, 0.52)
	res["collided"] = true
	res["impact_pos"] = impact_world
	res["sep_normal"] = dir_norm

	if is_ram_charging and not _ram_hit_enemy and _ram_impact_cooldown <= 0.0:
		_ram_hit_enemy = true
		_ram_impact_cooldown = maxf(0.3, float(col_cfg.get("ram_impact_cooldown_sec", 0.85)))
		is_ram_charging = false
		_ram_timer = 0.0
		res["ram_hit"] = true

	queue_redraw()
	return res


func find_exposed_weapon_operator(from_world: Vector2) -> Dictionary:
	var candidates: Array[Dictionary] = []
	if main_cannon_op_alive:
		candidates.append({ "weapon_id": "main_cannon", "world_pos": get_main_cannon_world_pos() })
	if harpoon_op_alive:
		candidates.append({ "weapon_id": "twin_harpoons", "world_pos": get_harpoon_mount_world_pos() })
	if candidates.is_empty():
		return {}
	var best: Dictionary = candidates[0]
	var best_d2: float = from_world.distance_squared_to(best["world_pos"] as Vector2)
	for i in range(1, candidates.size()):
		var d2: float = from_world.distance_squared_to(candidates[i]["world_pos"] as Vector2)
		if d2 < best_d2:
			best_d2 = d2
			best = candidates[i]
	return best


func damage_weapon_operator(weapon_id: String, dmg: int, vfx: CombatVfxLayer = null) -> bool:
	if dmg <= 0:
		return false
	if weapon_id == "main_cannon" and main_cannon_op_alive:
		main_cannon_op_hp = maxi(0, main_cannon_op_hp - dmg)
		if vfx != null and is_instance_valid(vfx):
			vfx.spawn_damage_tick(get_main_cannon_world_pos(), dmg, Color("#E07A5F"), main_cannon_op_hp <= 0)
		if main_cannon_op_hp <= 0:
			main_cannon_op_alive = false
			main_cannon_op_replace_timer = main_cannon_op_replace_sec
			weapon_operator_changed.emit("main_cannon", false)
			queue_redraw()
			return true
		queue_redraw()
	elif weapon_id == "twin_harpoons" and harpoon_op_alive:
		harpoon_op_hp = maxi(0, harpoon_op_hp - dmg)
		if vfx != null and is_instance_valid(vfx):
			vfx.spawn_damage_tick(get_harpoon_mount_world_pos(), dmg, Color("#E07A5F"), harpoon_op_hp <= 0)
		if harpoon_op_hp <= 0:
			harpoon_op_alive = false
			harpoon_op_replace_timer = harpoon_op_replace_sec
			weapon_operator_changed.emit("twin_harpoons", false)
			queue_redraw()
			return true
		queue_redraw()
	return false


func tick_main_cannon(
	delta: float,
	enemy_titan: EnemyTitan,
	enemy_fortress: EnemyFortress,
	vfx: CombatVfxLayer,
	damage_mult: float = 1.0
) -> Dictionary:
	var result: Dictionary = { "fired": false, "target_pos": Vector2.ZERO, "damage": 0, "shake": 0.0, "hit_stop": 0.0 }

	# Aim twin harpoons visually toward any approaching enemy Titan
	if harpoon_op_alive and enemy_titan != null and is_instance_valid(enemy_titan):
		var h_dir: Vector2 = enemy_titan.get_deck_center_world() - get_harpoon_mount_world_pos()
		harpoon_aim_angle = lerp_angle(harpoon_aim_angle, h_dir.angle(), clampf(delta * 6.0, 0.0, 1.0))

	if not main_cannon_op_alive:
		return result

	if main_cannon_cooldown > 0.0:
		main_cannon_cooldown = maxf(0.0, main_cannon_cooldown - delta)

	var mc_raw: Variant = _weapons_cfg.get("main_cannon", {})
	var mc_cfg: Dictionary = mc_raw if mc_raw is Dictionary else {}
	var cannon_range: float = maxf(400.0, float(mc_cfg.get("range_px", 1420.0)))
	var cannon_world: Vector2 = get_main_cannon_world_pos()

	var target_kind: String = ""
	var target_pos: Vector2 = Vector2.ZERO
	var tower_idx: int = -1

	if enemy_titan != null and is_instance_valid(enemy_titan) and enemy_titan.current_hp > 0:
		var e_pos: Vector2 = enemy_titan.get_furnace_world_pos()
		if cannon_world.distance_to(e_pos) <= cannon_range + enemy_titan.hull_half_width:
			target_kind = "titan"
			target_pos = e_pos

	if target_kind.is_empty() and enemy_fortress != null and is_instance_valid(enemy_fortress) and not enemy_fortress.is_destroyed:
		var live_tower: Dictionary = enemy_fortress.find_live_tower_target(cannon_world)
		if not live_tower.is_empty():
			var t_pos: Vector2 = live_tower["world_pos"] as Vector2
			if cannon_world.distance_to(t_pos) <= cannon_range:
				target_kind = "fortress_tower"
				target_pos = t_pos
				tower_idx = int(live_tower["index"])
		if target_kind.is_empty():
			var k_pos: Vector2 = enemy_fortress.get_keep_world_pos()
			if cannon_world.distance_to(k_pos) <= cannon_range:
				target_kind = "fortress_keep"
				target_pos = k_pos

	if target_kind.is_empty():
		return result

	var aim_vec: Vector2 = target_pos - cannon_world
	main_cannon_aim_angle = lerp_angle(main_cannon_aim_angle, aim_vec.angle(), clampf(delta * 6.0, 0.0, 1.0))

	var coal_cost: float = maxf(0.0, float(mc_cfg.get("coal_cost", 2.0)))
	if main_cannon_cooldown > 0.0 or coal < coal_cost:
		return result

	coal = maxf(0.0, coal - coal_cost)
	coal_changed.emit(coal, max_coal)
	main_cannon_cooldown = maxf(1.0, float(mc_cfg.get("cooldown_sec", 3.1)))
	main_cannon_recoil = float(mc_cfg.get("recoil_px", 15.0))
	main_cannon_flash = 0.22

	var base_dmg: float = float(mc_cfg.get("damage", 56))
	if main_cannon_is_hero:
		base_dmg *= float(mc_cfg.get("hero_damage_mult", 1.35))
	base_dmg *= maxf(0.5, damage_mult)
	if target_kind != "titan":
		base_dmg *= float(mc_cfg.get("castle_damage_mult", 1.25))
	var final_dmg: int = maxi(10, int(round(base_dmg)))

	if target_kind == "titan":
		enemy_titan.take_furnace_damage(final_dmg)
	elif target_kind == "fortress_tower":
		enemy_fortress.damage_tower(tower_idx, final_dmg, vfx)
	elif target_kind == "fortress_keep":
		enemy_fortress.take_keep_damage(final_dmg, vfx)

	if vfx != null and is_instance_valid(vfx):
		if vfx.has_method("spawn_muzzle_flash"):
			vfx.spawn_muzzle_flash(cannon_world, main_cannon_aim_angle, 1.35)
		vfx.spawn_artillery_shell(cannon_world, target_pos, Color("#E8864A"), float(mc_cfg.get("arc_height_px", 105.0)))
		if target_kind == "titan":
			vfx.spawn_damage_tick(target_pos + Vector2(0.0, -34.0), final_dmg, Color("#F4EFE6"), true)
			if vfx.has_method("spawn_explosion"):
				vfx.spawn_explosion(target_pos, 0.9)
		vfx.spawn_debris_burst(target_pos, 6, Color("#E8864A"), Color("#F4EFE6"))

	AudioManager.play_sfx("cannon_fire")
	queue_redraw()
	result["fired"] = true
	result["target_pos"] = target_pos
	result["damage"] = final_dmg
	result["shake"] = float(mc_cfg.get("shake_intensity", 8.0))
	result["hit_stop"] = float(mc_cfg.get("hit_stop_sec", 0.04))
	return result


func _process(delta: float) -> void:
	var needs_redraw: bool = false

	if _furnace_hit_flash > 0.0:
		_furnace_hit_flash = maxf(0.0, _furnace_hit_flash - delta)
		needs_redraw = true
	if _ram_cooldown > 0.0:
		_ram_cooldown = maxf(0.0, _ram_cooldown - delta)
	if _ram_impact_cooldown > 0.0:
		_ram_impact_cooldown = maxf(0.0, _ram_impact_cooldown - delta)
	if main_cannon_recoil > 0.1:
		main_cannon_recoil = maxf(0.0, main_cannon_recoil - delta * 42.0)
		needs_redraw = true
	if main_cannon_flash > 0.0:
		main_cannon_flash = maxf(0.0, main_cannon_flash - delta)
		needs_redraw = true

	# Crew replacement timers when Main Cannon or Twin Harpoons operator is killed
	if not main_cannon_op_alive:
		main_cannon_op_replace_timer = maxf(0.0, main_cannon_op_replace_timer - delta)
		needs_redraw = true
		if main_cannon_op_replace_timer <= 0.0:
			main_cannon_op_alive = true
			main_cannon_op_hp = main_cannon_op_max_hp
			weapon_operator_changed.emit("main_cannon", true)
	if not harpoon_op_alive:
		harpoon_op_replace_timer = maxf(0.0, harpoon_op_replace_timer - delta)
		needs_redraw = true
		if harpoon_op_replace_timer <= 0.0:
			harpoon_op_alive = true
			harpoon_op_hp = harpoon_op_max_hp
			weapon_operator_changed.emit("twin_harpoons", true)

	# Crew Food hunger drain, Morale update, and Worker speed modifier
	if hunger_drain_per_sec > 0.0:
		food = maxf(0.0, food - hunger_drain_per_sec * delta)
	if food <= 0.0:
		morale = maxf(story_morale_floor, morale - hungry_morale_drain_per_sec * delta)
		if not _hungry_notified:
			_hungry_notified = true
			crew_speech_event.emit("hungry")
	else:
		_hungry_notified = false
		morale = minf(max_morale, morale + fed_morale_regen_per_sec * delta)
	if morale < story_morale_floor:
		morale = story_morale_floor

	var w_mult: float = get_worker_speed_multiplier()
	for worker in _active_workers:
		if is_instance_valid(worker):
			worker.set_speed_multiplier(w_mult)

	# Tick visible Deck Civilians / Artisans (Blacksmiths, Bakers, Carriers) patrolling & repairing deck buildings
	if _mounted_deck != null and not _deck_civilians.is_empty():
		var deck_center_loc: Vector2 = _mounted_deck.get_grid_center_local()
		for civ in _deck_civilians:
			if is_instance_valid(civ):
				civ.visible = (active_floor == 0)
				civ.tick_civilian(delta, _placed_buildings, deck_center_loc)

	if ceili(food) != _last_emitted_food_int or int(round(morale)) != _last_emitted_morale_int:
		_emit_crew_economy()

	# Smooth Port / Starboard chassis tilt
	if not is_equal_approx(rotation, _target_tilt_rad):
		var tilt_weight: float = 1.0 - exp(-tilt_smoothing * delta)
		rotation = lerpf(rotation, _target_tilt_rad, tilt_weight)
		if absf(rotation - _target_tilt_rad) < 0.0005:
			rotation = _target_tilt_rad

	# Query tactical terrain under Titan chassis
	if _forest_ground != null:
		var t_info: Dictionary = _forest_ground.get_terrain_info_at(global_position)
		current_terrain_type = str(t_info.get("type", "open"))

	_terrain_blocked_alert_cd = maxf(0.0, _terrain_blocked_alert_cd - delta)

	# Titan Ram Charge surge or normal marching & Coal fuel burn
	if is_ram_charging:
		_ram_timer -= delta
		var ram_speed: float = maxf(120.0, get_effective_move_speed()) * _ram_speed_mult
		var next_raw: Vector2 = clamp_walk_target(position + _ram_dir * ram_speed * delta)
		var foot_offs: Array[Vector2] = get_ground_foot_local_offsets(false)
		var ti_cfg: Dictionary = TerrainPhysics.get_section("titan")
		var foot_col_rx: float = float(ti_cfg.get("foot_collision_rx", 34.0))
		var foot_col_ry: float = float(ti_cfg.get("foot_collision_ry", 18.0))
		if _forest_ground != null:
			var prow_pt: Vector2 = global_position + _ram_dir * float(ti_cfg.get("ram_prow_reach_px", 560.0))
			var prow_r: float = float(ti_cfg.get("ram_prow_radius_px", 145.0))
			var prow_bid: int = TerrainPhysics.blocker_at_ellipse(prow_pt, prow_r, prow_r * 0.5, TerrainPhysics.Mover.TITAN)
			if prow_bid >= 0:
				var prow_ob: Dictionary = TerrainPhysics.get_obstacle(prow_bid)
				if str(prow_ob.get("kind", "")) == "rock":
					var prow_dmg_res: Dictionary = _forest_ground.damage_terrain_at(
						prow_ob["pos"] as Vector2,
						float(prow_ob.get("rx", 40.0)) * 0.5 + 48.0,
						float(ti_cfg.get("ram_rock_damage", 140.0)),
						"ram"
					)
					award_terrain_drops(prow_dmg_res["drops"] as Dictionary)
					var prow_evs: Variant = prow_dmg_res.get("events", [])
					if prow_evs is Array:
						for ev in prow_evs as Array:
							if ev is Dictionary:
								terrain_impact.emit((ev as Dictionary).get("pos", global_position) as Vector2, str((ev as Dictionary).get("kind", "rock_hit")), float(ti_cfg.get("ram_impact_shake", 6.0)))
		var step_res: Dictionary = TerrainPhysics.titan_step_feet(position, next_raw - position, foot_offs, foot_col_rx, foot_col_ry)
		if bool(step_res["blocked"]) or int(step_res["blocker_id"]) >= 0:
			var bid: int = int(step_res["blocker_id"])
			var hit_ob: Dictionary = TerrainPhysics.get_obstacle(bid)
			var hit_kind: String = str(hit_ob.get("kind", ""))
			if hit_kind == "rock" and _forest_ground != null:
				var dmg_res: Dictionary = _forest_ground.damage_terrain_at(
					hit_ob["pos"] as Vector2,
					float(hit_ob.get("rx", 40.0)) * 0.5 + 36.0,
					float(ti_cfg.get("ram_rock_damage", 140.0)),
					"ram"
				)
				award_terrain_drops(dmg_res["drops"] as Dictionary)
				var ram_evs: Variant = dmg_res.get("events", [])
				if ram_evs is Array:
					for ev in ram_evs as Array:
						if ev is Dictionary:
							terrain_impact.emit((ev as Dictionary).get("pos", global_position) as Vector2, str((ev as Dictionary).get("kind", "rock_hit")), float(ti_cfg.get("ram_impact_shake", 6.0)))
				step_res = TerrainPhysics.titan_step_feet(position, next_raw - position, foot_offs, foot_col_rx, foot_col_ry)
				if bool(step_res["blocked"]):
					is_ram_charging = false
			elif hit_kind == "cliff" and bool(step_res["blocked"]) and bool(ti_cfg.get("ram_stops_on_cliff", true)):
				is_ram_charging = false
				terrain_impact.emit(hit_ob.get("pos", global_position) as Vector2, "cliff_hit", float(ti_cfg.get("ram_impact_shake", 6.0)))
				if _terrain_blocked_alert_cd <= 0.0:
					_terrain_blocked_alert_cd = float(ti_cfg.get("blocked_alert_cooldown_sec", 3.5))
					terrain_blocked.emit("cliff")
		position = clamp_walk_target(step_res["pos"] as Vector2)
		target_position = position
		_walk_phase = fmod(_walk_phase + leg_cycle_speed * 2.1 * delta, TAU)
		var step_half_ram: int = int(floor(_walk_phase / PI))
		if step_half_ram != _last_step_half:
			_last_step_half = step_half_ram
			AudioManager.play_sfx("leg_step")
			var ram_feet: Array[Vector2] = get_ground_foot_world_positions(global_position, true)
			footstep_landed.emit(ram_feet[2], ram_feet[3])
			if _forest_ground != null:
				_forest_ground.record_ground_decal(ram_feet[2], "foot_crater", 0.72)
				_forest_ground.record_ground_decal(ram_feet[3], "vfx_tank_tracks", 0.76, _ram_dir.angle())
		_walk_blend = 1.0
		needs_redraw = true
		if _ram_timer <= 0.0:
			is_ram_charging = false
	elif is_marching:
		var to_target: Vector2 = target_position - position
		var dist: float = to_target.length()
		var current_speed: float = maxf(20.0, get_effective_move_speed())

		if dist <= arrival_threshold_px:
			position = target_position
			is_marching = false
			_terrain_stall_timer = 0.0
			destination_reached.emit()
			needs_redraw = true
		elif coal <= 0.0:
			coal = 0.0
			is_marching = false
			_terrain_stall_timer = 0.0
			coal_changed.emit(coal, max_coal)
			out_of_coal.emit()
			needs_redraw = true
		else:
			_move_dir = to_target / dist
			var step_dist: float = current_speed * delta
			var actual_dt: float = delta
			var arrived_if_clear: bool = step_dist >= dist
			var desired_step: Vector2 = to_target if arrived_if_clear else (_move_dir * step_dist)
			var foot_offs: Array[Vector2] = get_ground_foot_local_offsets(false)
			var ti_cfg: Dictionary = TerrainPhysics.get_section("titan")
			var foot_col_rx: float = float(ti_cfg.get("foot_collision_rx", 34.0))
			var foot_col_ry: float = float(ti_cfg.get("foot_collision_ry", 18.0))
			var step_res: Dictionary = TerrainPhysics.titan_step_feet(position, desired_step, foot_offs, foot_col_rx, foot_col_ry)
			var new_pos: Vector2 = clamp_walk_target(step_res["pos"] as Vector2)
			var no_progress: bool = bool(step_res["blocked"]) or (bool(step_res["slid"]) and new_pos.distance_to(target_position) >= dist - 0.5)
			if no_progress:
				actual_dt = 0.0
				_terrain_stall_timer += delta
				if _terrain_stall_timer >= float(ti_cfg.get("stall_halt_sec", 0.55)):
					is_marching = false
					target_position = position
					_terrain_stall_timer = 0.0
					movement_halted.emit()
					var hit_ob: Dictionary = TerrainPhysics.get_obstacle(int(step_res["blocker_id"]))
					if _terrain_blocked_alert_cd <= 0.0:
						_terrain_blocked_alert_cd = float(ti_cfg.get("blocked_alert_cooldown_sec", 3.5))
						terrain_blocked.emit(str(hit_ob.get("kind", "obstacle")))
			else:
				_terrain_stall_timer = 0.0
				position = new_pos
				if arrived_if_clear and not bool(step_res["slid"]):
					actual_dt = dist / current_speed
					is_marching = false
					destination_reached.emit()

			var cur_feet: Array[Vector2] = get_ground_foot_world_positions(global_position, true)

			# Leave muddy leg/track trails when marching through Mud Boglands
			if current_terrain_type == "mud_bog" and _forest_ground != null:
				_mud_trail_cooldown -= delta
				if _mud_trail_cooldown <= 0.0:
					_mud_trail_cooldown = 0.34
					_forest_ground.record_mud_footprint(cur_feet[2])
					_forest_ground.record_mud_footprint(cur_feet[3])

			var boiler_dmg_ratio: float = 1.0 - (float(boilers_hp) / float(maxi(1, boilers_max_hp)))
			var boiler_burn_mult: float = 1.0 + boiler_dmg_ratio * damaged_boilers_max_fuel_penalty
			var burned: float = coal_burn_per_sec * sector_coal_burn_multiplier * furnace_coal_burn_multiplier * boiler_burn_mult * actual_dt
			if burned > 0.0:
				coal = maxf(0.0, coal - burned)
				coal_changed.emit(coal, max_coal)
				if coal <= low_coal_threshold and coal > 0.0 and not _low_coal_notified:
					_low_coal_notified = true
					crew_speech_event.emit("low_coal")
				if coal <= 0.0:
					is_marching = false
					out_of_coal.emit()

			var cycle_rate: float = leg_cycle_speed * (current_speed / maxf(1.0, move_speed))
			_walk_phase = fmod(_walk_phase + cycle_rate * delta, TAU)
			var step_half: int = int(floor(_walk_phase / PI))
			if step_half != _last_step_half:
				_last_step_half = step_half
				AudioManager.play_sfx("leg_step")
				footstep_landed.emit(cur_feet[2], cur_feet[3])
				if _forest_ground != null:
					var active_foot: Vector2 = cur_feet[2] if (step_half % 2 == 0) else cur_feet[3]
					_forest_ground.record_ground_decal(active_foot, "foot_crater", 0.65)
					if current_terrain_type != "stone_road":
						_forest_ground.record_ground_decal(global_position + Vector2(0.0, 26.0), "vfx_tank_tracks", 0.68, _move_dir.angle())
			_walk_blend = minf(1.0, _walk_blend + delta * 6.0)
			needs_redraw = true
	elif _walk_blend > 0.0:
		_walk_blend = maxf(0.0, _walk_blend - delta * 6.0)
		needs_redraw = true

	if coal > low_coal_threshold + 5.0:
		_low_coal_notified = false

	AudioManager.set_titan_marching(is_marching or is_ram_charging)

	# Keep roaming workers synced with moving Titan anchor coordinates
	if roaming_workers_active and not _active_workers.is_empty():
		var deck_w: Vector2 = to_global(_get_worker_deck_spawn_local())
		var rtop_w: Vector2 = to_global(_get_ramp_top_local())
		var rfoot_w: Vector2 = to_global(_get_ramp_foot_local())
		for w in _active_workers:
			if is_instance_valid(w) and not w.is_dead:
				w._deck_spawn_world = deck_w
				w._ramp_top_world = rtop_w
				w._ramp_foot_world = rfoot_w

	# Terrain Anchor & Boarding Ramp deploy/retract state machine
	if anchor_state == AnchorState.DROPPING:
		_anchor_progress = minf(1.0, _anchor_progress + delta / anchor_drop_duration_sec)
		_ramp_progress = minf(1.0, _ramp_progress + delta / ramp_deploy_duration_sec)
		if not _anchor_slam_played and _anchor_progress >= 0.9:
			_anchor_slam_played = true
			AudioManager.play_sfx("anchor_slam")
		needs_redraw = true

		if _anchor_progress >= 1.0 and _ramp_progress >= 1.0:
			anchor_state = AnchorState.ANCHORED
			anchor_state_changed.emit(anchor_state)
			var existing_alive: int = get_active_workers().size()
			_pending_worker_spawns = maxi(0, worker_count - existing_alive)
			_spawn_index = existing_alive
			_spawn_cooldown = 0.0
	elif (anchor_state == AnchorState.ANCHORED or roaming_workers_active) and _pending_worker_spawns > 0:
		_spawn_cooldown -= delta
		if _spawn_cooldown <= 0.0:
			_spawn_next_worker()
			_pending_worker_spawns -= 1
			_spawn_cooldown = worker_spawn_interval_sec
	elif anchor_state == AnchorState.RAISING:
		_ramp_progress = maxf(0.0, _ramp_progress - delta / ramp_deploy_duration_sec)
		_anchor_progress = maxf(0.0, _anchor_progress - delta / anchor_drop_duration_sec)
		needs_redraw = true

		if _ramp_progress <= 0.0 and _anchor_progress <= 0.0:
			anchor_state = AnchorState.RAISED
			anchor_state_changed.emit(anchor_state)

	if needs_redraw:
		if _mounted_deck != null:
			_mounted_deck.position = _deck_base_local_pos + Vector2(0.0, -_get_hull_bob())
		queue_redraw()


func _spawn_next_worker() -> void:
	if _worker_container == null:
		return

	var deck_spawn_world: Vector2 = to_global(_get_worker_deck_spawn_local())
	var ramp_top_world: Vector2 = to_global(_get_ramp_top_local())
	var ramp_foot_world: Vector2 = to_global(_get_ramp_foot_local())

	var worker := DeckWorker.new()
	worker.global_position = deck_spawn_world
	_worker_container.add_child(worker)
	worker.setup(
		worker_walk_speed,
		_anchor_colors,
		_harvest_config,
		deck_spawn_world,
		ramp_top_world,
		ramp_foot_world
	)
	var wc_raw: Variant = _structures_master_cfg.get("worker_combat", {})
	var wc: Dictionary = wc_raw if wc_raw is Dictionary else {}
	worker.max_hp = maxi(30, int(wc.get("player_worker_hp", 75)))
	worker.current_hp = worker.max_hp
	worker.is_roaming_free = roaming_workers_active
	if _worker_dropoff_provider.is_valid():
		worker.set_dropoff_provider(_worker_dropoff_provider)
	worker.set_speed_multiplier(get_worker_speed_multiplier())
	var assigned_slot: int = _spawn_index
	worker.set_meta("slot_index", assigned_slot)
	_apply_roster_to_worker(worker, assigned_slot)
	_spawn_index += 1

	worker.ready_for_task.connect(_on_worker_ready_for_task)
	worker.resource_deposited.connect(_on_worker_resource_deposited)
	worker.returned_to_deck.connect(_on_worker_returned_to_deck)
	worker.died.connect(_on_worker_died)
	_active_workers.append(worker)

	worker.start_exit_ramp()


func _on_worker_ready_for_task(worker: DeckWorker) -> void:
	if not is_instance_valid(worker) or worker.is_dead:
		return
	if anchor_state != AnchorState.ANCHORED and not roaming_workers_active:
		return

	var ramp_foot_world: Vector2 = to_global(_get_ramp_foot_local())
	var search_radius: float = 99999.0 if roaming_workers_active else anchor_harvest_radius
	var target: Dictionary = {}
	if _forest_ground != null:
		target = _forest_ground.find_nearest_harvestable_target(
			ramp_foot_world,
			search_radius,
			worker.global_position,
			worker.get_instance_id(),
			coal < max_coal * 0.65
		)

	if not target.is_empty():
		if str(target.get("kind", "tree")) == "vein":
			worker.assign_vein_target(
				target["vein"] as ResourceVeinNode,
				str(target.get("resource_type", "coal")),
				float(target.get("mine_duration", 2.0)),
				int(target.get("payout", 10))
			)
		else:
			worker.assign_tree_target(
				target["cluster"] as ForestTreeCluster,
				int(target["tree_index"]),
				target["world_pos"] as Vector2
			)
	else:
		var slot_idx: int = int(worker.get_meta("slot_index", 0))
		worker.return_idle_to_ramp(_get_worker_clearing_offset(slot_idx))
		if not _area_cleared_notified:
			_area_cleared_notified = true
			area_cleared.emit()


func _credit_harvested_resource(resource_type: String, amount: int) -> void:
	if amount <= 0:
		return
	if resource_type == "coal":
		coal = minf(max_coal, coal + float(amount))
		coal_changed.emit(coal, max_coal)
		AudioManager.play_storage_sfx("coal")
		_kick_idle_buildings()
	elif resource_type == "ore":
		ore = mini(max_ore, ore + amount)
		ore_changed.emit(ore)
		AudioManager.play_storage_sfx("ore")
		_kick_idle_buildings()
	else:
		lumber = mini(max_lumber, lumber + amount)
		lumber_changed.emit(lumber)
		if forage_per_timber_trip > 0:
			forage += forage_per_timber_trip
			_emit_crew_economy()
		AudioManager.play_storage_sfx("lumber")
		_kick_idle_buildings()
	_update_granary_visuals()


func _on_worker_resource_deposited(worker: DeckWorker, resource_type: String, amount: int) -> void:
	_credit_harvested_resource(resource_type, amount)
	if is_instance_valid(worker) and amount > 0:
		_award_worker_xp(int(worker.get_meta("slot_index", 0)), xp_per_harvest_trip)

	if not is_instance_valid(worker) or worker.is_dead:
		return
	if anchor_state != AnchorState.ANCHORED and not roaming_workers_active:
		return

	var ramp_foot_world: Vector2 = to_global(_get_ramp_foot_local())
	var search_radius: float = 99999.0 if roaming_workers_active else anchor_harvest_radius
	if _forest_ground != null and _forest_ground.has_harvestable_nodes_in_range(ramp_foot_world, search_radius):
		if roaming_workers_active:
			_on_worker_ready_for_task(worker)
		else:
			worker.start_exit_ramp()
	else:
		var slot_idx: int = int(worker.get_meta("slot_index", 0))
		worker.return_idle_to_ramp(_get_worker_clearing_offset(slot_idx))
		if not _area_cleared_notified:
			_area_cleared_notified = true
			area_cleared.emit()


func _on_worker_died(worker: DeckWorker, world_pos: Vector2) -> void:
	_active_workers.erase(worker)
	worker_killed_in_field.emit(world_pos)
	if anchor_state == AnchorState.RECALLING and _active_workers.is_empty():
		anchor_state = AnchorState.RAISING
		anchor_state_changed.emit(anchor_state)
		AudioManager.play_sfx("ramp_clank")


func _on_worker_returned_to_deck(worker: DeckWorker) -> void:
	_active_workers.erase(worker)
	if is_instance_valid(worker):
		worker.queue_free()

	if anchor_state == AnchorState.RECALLING and _active_workers.is_empty():
		anchor_state = AnchorState.RAISING
		anchor_state_changed.emit(anchor_state)
		AudioManager.play_sfx("ramp_clank")


func _get_worker_clearing_offset(index: int) -> Vector2:
	if index < worker_clearing_offsets.size():
		return worker_clearing_offsets[index]
	var spread_index: float = float(index) - float(worker_count - 1) * 0.5
	return Vector2(spread_index * 95.0, 58.0 + absf(spread_index) * 14.0)


func _get_hull_bob() -> float:
	return absf(sin(_walk_phase)) * hull_bob_amplitude * _walk_blend


func _get_ramp_top_local() -> Vector2:
	var hull_hh: float = _deck_half_h + hull_padding * 0.5
	return Vector2(0.0, deck_elevation_y + hull_hh - 6.0)


func _get_ramp_foot_local() -> Vector2:
	return _get_ramp_top_local() + Vector2(0.0, ramp_length)


func _get_worker_deck_spawn_local() -> Vector2:
	return _get_ramp_top_local() + Vector2(0.0, -76.0)


func _draw() -> void:
	var hull_hw: float = _deck_half_w + hull_padding
	var hull_hh: float = _deck_half_h + hull_padding * 0.5
	var bob_y: float = -_get_hull_bob()
	var hull_y: float = deck_elevation_y + bob_y

	var top_pt := Vector2(0.0, hull_y - hull_hh)
	var right_pt := Vector2(hull_hw, hull_y)
	var bottom_pt := Vector2(0.0, hull_y + hull_hh)
	var left_pt := Vector2(-hull_hw, hull_y)
	var drop := Vector2(0.0, hull_thickness)

	# Subtle harpoon range ring when an Enemy Titan is within grapple range
	if _show_harpoon_ring:
		draw_arc(Vector2(0.0, deck_elevation_y), _harpoon_ring_radius, 0.0, TAU, 96, _harpoon_ring_color, 2.5, true)

	# Subtle anchor harvest range ring on the forest floor while anchored
	if _ramp_progress > 0.01:
		var ring_col := Color(_range_ring_color.r, _range_ring_color.g, _range_ring_color.b, _range_ring_color.a * _ramp_progress)
		draw_arc(_get_ramp_foot_local(), anchor_harvest_radius, 0.0, TAU, 72, ring_col, 2.0, true)

	# Ground shadow beneath hull (anchored to ground, unaffected by hull bob)
	var shadow_offset := Vector2(0.0, hull_thickness + 56.0)
	var base_top := Vector2(0.0, deck_elevation_y - hull_hh)
	var base_right := Vector2(hull_hw, deck_elevation_y)
	var base_bottom := Vector2(0.0, deck_elevation_y + hull_hh)
	var base_left := Vector2(-hull_hw, deck_elevation_y)
	var shadow_poly := PackedVector2Array([
		base_top + shadow_offset * 0.65,
		base_right + Vector2(36.0, shadow_offset.y * 0.85),
		base_bottom + shadow_offset,
		base_left + Vector2(-36.0, shadow_offset.y * 0.85),
	])
	draw_colored_polygon(shadow_poly, _shadow_color)

	# 2 Rear placeholder legs (NW & NE) drawn behind the armored hull
	var nw_hip: Vector2 = top_pt.lerp(left_pt, 0.56) + Vector2(0.0, 24.0)
	var ne_hip: Vector2 = top_pt.lerp(right_pt, 0.56) + Vector2(0.0, 24.0)
	_draw_leg(nw_hip, -1.0, false, _walk_phase)
	_draw_leg(ne_hip, 1.0, false, _walk_phase + PI)
	SpriteAtlasHelper.draw_sprite(self, "titan_hull", Vector2(0.0, hull_y + 18.0), 1.0, Color(1.0, 1.0, 1.0, 0.9))

	# Armored hull left & right extruded flanks
	var left_flank := PackedVector2Array([
		left_pt,
		bottom_pt,
		bottom_pt + drop,
		left_pt + drop,
	])
	var right_flank := PackedVector2Array([
		bottom_pt,
		right_pt,
		right_pt + drop,
		bottom_pt + drop,
	])
	var top_deck := PackedVector2Array([top_pt, right_pt, bottom_pt, left_pt])

	draw_colored_polygon(left_flank, _hull_side_left)
	draw_colored_polygon(right_flank, _hull_side_right)
	draw_colored_polygon(top_deck, _hull_top)

	# Weathered dieselpunk vertical armor ribs, rust streaks & heavy riveted seams along hull flanks
	for r_i in range(1, 7):
		var rf: float = float(r_i) / 7.0
		var lp: Vector2 = left_pt.lerp(bottom_pt, rf)
		var rp: Vector2 = bottom_pt.lerp(right_pt, rf)
		draw_line(lp, lp + drop, Color("#141518", 0.85), 4.0, true)
		draw_line(lp + Vector2(3.0, 4.0), lp + drop + Vector2(3.0, -4.0), Color("#7A5238", 0.45), 3.0, true)
		draw_line(rp, rp + drop, Color("#141518", 0.85), 4.0, true)
		draw_line(rp + Vector2(-3.0, 4.0), rp + drop + Vector2(-3.0, -4.0), Color("#6B4630", 0.40), 3.0, true)

	# Recessed armored boarding hatch doorway on the right flank (matches concept art!)
	var hatch_c: Vector2 = bottom_pt.lerp(right_pt, 0.36) + Vector2(0.0, hull_thickness * 0.56)
	var hatch_rect := Rect2(hatch_c + Vector2(-34.0, -34.0), Vector2(68.0, 58.0))
	draw_rect(hatch_rect, Color("#1A1C21"))
	draw_rect(hatch_rect, Color("#141518"), false, 4.0)
	draw_rect(hatch_rect.grow(-4.0), Color("#C88A6B", 0.72), false, 2.0)

	# Twin weathered iron exhaust stacks at NW stern puffing billowing warm steam
	var t_sm: float = float(Time.get_ticks_msec()) * 0.001
	for ex_off in [Vector2(-120.0, -14.0), Vector2(-60.0, -42.0)]:
		var sp_base: Vector2 = top_pt + ex_off
		draw_rect(Rect2(sp_base + Vector2(-11.0, -56.0), Vector2(22.0, 56.0)), Color("#3B3E46"))
		draw_rect(Rect2(sp_base + Vector2(-11.0, -56.0), Vector2(22.0, 56.0)), Color("#141518"), false, 2.5)
		draw_rect(Rect2(sp_base + Vector2(-14.0, -60.0), Vector2(28.0, 9.0)), Color("#C88A6B"))
		var pf: float = fmod(t_sm * 0.45 + absf(ex_off.x) * 0.004, 1.0)
		var puff_p: Vector2 = sp_base + Vector2(-pf * 65.0, -64.0 - pf * 75.0)
		draw_circle(puff_p, lerpf(12.0, 34.0, pf), Color("#ECE3D4", 0.32 * (1.0 - pf)))

	# Structural belt & heavy comic-ink armored hull outlines
	var mid_drop := Vector2(0.0, hull_thickness * 0.52)
	draw_line(left_pt + mid_drop, bottom_pt + mid_drop, Color(_hull_accent, 0.65), 3.0, true)
	draw_line(bottom_pt + mid_drop, right_pt + mid_drop, Color(_hull_accent, 0.65), 3.0, true)

	draw_polyline(PackedVector2Array([top_pt, right_pt, bottom_pt, left_pt, top_pt]), Color("#141518"), 5.5, true)
	draw_polyline(PackedVector2Array([left_pt, left_pt + drop, bottom_pt + drop, right_pt + drop, right_pt]), Color("#141518"), 5.0, true)
	draw_line(bottom_pt, bottom_pt + drop, Color("#141518"), 5.0, true)

	# Muted rose-gold corner armor brackets
	_draw_corner_accent(top_pt, right_pt, left_pt)
	_draw_corner_accent(bottom_pt, right_pt, left_pt)
	_draw_corner_accent(left_pt, top_pt, bottom_pt)
	_draw_corner_accent(right_pt, top_pt, bottom_pt)

	# 2 Front hydraulic legs (SW & SE) anchored under the lower hull flanks
	var sw_hip: Vector2 = left_pt.lerp(bottom_pt, 0.48) + Vector2(0.0, hull_thickness * 0.72)
	var se_hip: Vector2 = right_pt.lerp(bottom_pt, 0.48) + Vector2(0.0, hull_thickness * 0.72)
	_draw_leg(sw_hip, -1.0, true, _walk_phase + PI)
	_draw_leg(se_hip, 1.0, true, _walk_phase)

	# 2 Heavy iron Terrain Anchors flanking the outer hull sides
	var left_anchor_mount: Vector2 = left_pt.lerp(bottom_pt, 0.18) + Vector2(-22.0, hull_thickness * 0.25)
	var right_anchor_mount: Vector2 = right_pt.lerp(bottom_pt, 0.18) + Vector2(22.0, hull_thickness * 0.25)
	_draw_terrain_anchor(left_anchor_mount)
	_draw_terrain_anchor(right_anchor_mount)

	# Extending Boarding Ramp at the South prow
	_draw_boarding_ramp(bottom_pt)

	# Player Heart Furnace bastion & Strength Banner mounted at the North stern rim
	_draw_player_heart_furnace(top_pt)

	# Visible Main Cannon & Twin Harpoons with live crew operators + Ram Prow glow
	_draw_main_cannon_mount(get_main_cannon_local_pos())
	_draw_twin_harpoon_mount(get_harpoon_mount_local_pos())
	if is_ram_charging:
		_draw_ram_prow_glow(right_pt, bottom_pt, top_pt)


func _draw_ram_prow_glow(right_pt: Vector2, bottom_pt: Vector2, top_pt: Vector2) -> void:
	var prow_col := Color("#E87A3E", 0.92)
	var prow_hot := Color("#F4EFE6", 0.95)
	var tip: Vector2 = right_pt + _ram_dir * 42.0
	var side_a: Vector2 = right_pt.lerp(top_pt, 0.24)
	var side_b: Vector2 = right_pt.lerp(bottom_pt, 0.24)
	var wedge := PackedVector2Array([side_a, tip, side_b])
	draw_colored_polygon(wedge, Color(prow_col.r, prow_col.g, prow_col.b, 0.36))
	draw_polyline(PackedVector2Array([side_a, tip, side_b]), prow_col, 4.5, true)
	draw_line(right_pt, tip, prow_hot, 3.0, true)


func _draw_crew_operator(op_pos: Vector2, alive: bool, hp: int, max_hp_val: int, replace_timer: float, replace_sec: float, is_hero_op: bool, accent_col: Color) -> void:
	var font: Font = ThemeDB.fallback_font
	if alive:
		# Articulated armored crew gunner/operator figure
		draw_circle(op_pos + Vector2(0.0, 4.0), 8.0, Color("#0B0C0E", 0.45))
		draw_rect(Rect2(op_pos + Vector2(-6.0, -14.0), Vector2(12.0, 14.0)), Color("#242A34"))
		draw_rect(Rect2(op_pos + Vector2(-6.0, -14.0), Vector2(12.0, 14.0)), accent_col if is_hero_op else Color("#F4EFE6"), false, 1.5)
		draw_circle(op_pos + Vector2(0.0, -19.0), 5.2, Color("#F4EFE6"))
		draw_arc(op_pos + Vector2(0.0, -19.0), 5.2, 0.0, TAU, 12, Color("#C88A6B"), 1.6, true)
		# Compact operator HP bar when damaged
		if hp < max_hp_val:
			var bw: float = 34.0
			var bp: Vector2 = op_pos + Vector2(-bw * 0.5, -31.0)
			draw_rect(Rect2(bp, Vector2(bw, 5.0)), Color("#141518", 0.92))
			var frac: float = clampf(float(hp) / float(maxi(1, max_hp_val)), 0.0, 1.0)
			draw_rect(Rect2(bp + Vector2(1.0, 1.0), Vector2((bw - 2.0) * frac, 3.0)), Color("#C88A6B"))
	else:
		# Weapon paused while replacement crew member runs over!
		var pct: float = 1.0 - clampf(replace_timer / maxf(0.1, replace_sec), 0.0, 1.0)
		var bw: float = 54.0
		var bp: Vector2 = op_pos + Vector2(-bw * 0.5, -24.0)
		draw_rect(Rect2(bp, Vector2(bw, 7.0)), Color("#141518", 0.94))
		draw_rect(Rect2(bp + Vector2(1.0, 1.0), Vector2((bw - 2.0) * pct, 5.0)), Color("#E07A5F"))
		draw_rect(Rect2(bp, Vector2(bw, 7.0)), Color("#F4EFE6", 0.8), false, 1.0)
		if font != null:
			draw_string(font, op_pos + Vector2(-42.0, -28.0), "NO CREW", HORIZONTAL_ALIGNMENT_CENTER, 84.0, 11, Color("#E07A5F"))


func _draw_main_cannon_mount(mount_pos: Vector2) -> void:
	var fwd := Vector2(cos(main_cannon_aim_angle), sin(main_cannon_aim_angle))
	var perp := Vector2(-fwd.y, fwd.x)
	var recoil_vec: Vector2 = -fwd * main_cannon_recoil

	# Armored swivel barbette ring
	draw_circle(mount_pos, 26.0, Color("#1F232B"))
	draw_arc(mount_pos, 26.0, 0.0, TAU, 20, Color("#C88A6B"), 2.4, true)
	draw_arc(mount_pos, 18.0, 0.0, TAU, 16, Color("#F4EFE6", 0.65), 1.4, true)

	# Heavy long-barrel Main Cannon with recoil kick
	var breech: Vector2 = mount_pos - fwd * 8.0 + recoil_vec
	var muzzle: Vector2 = mount_pos + fwd * 44.0 + recoil_vec
	draw_line(breech, muzzle, Color("#141518"), 13.0, true)
	draw_line(breech, muzzle, Color("#353C4A"), 9.0, true)
	draw_line(breech + perp * 2.5, muzzle + perp * 2.5, Color("#F4EFE6", 0.72), 1.6, true)
	draw_circle(muzzle, 5.2, Color("#C88A6B"))

	if main_cannon_flash > 0.0:
		draw_circle(muzzle + fwd * 10.0, 14.0, Color("#E8864A", 0.85))
		draw_circle(muzzle + fwd * 10.0, 7.0, Color("#F4EFE6", 0.95))

	# Visible Gunner stationed right beside the cannon breech
	var gunner_pos: Vector2 = mount_pos - fwd * 16.0 - perp * 14.0
	_draw_crew_operator(
		gunner_pos,
		main_cannon_op_alive,
		main_cannon_op_hp,
		main_cannon_op_max_hp,
		main_cannon_op_replace_timer,
		main_cannon_op_replace_sec,
		main_cannon_is_hero,
		Color("#E8864A")
	)


func _draw_twin_harpoon_mount(mount_pos: Vector2) -> void:
	var fwd := Vector2(cos(harpoon_aim_angle), sin(harpoon_aim_angle))
	var perp := Vector2(-fwd.y, fwd.x)

	# Twin Harpoon swivel winches & steel frame
	draw_circle(mount_pos, 22.0, Color("#1D2129"))
	draw_arc(mount_pos, 22.0, 0.0, TAU, 18, Color("#C88A6B"), 2.0, true)
	for rail_side in [-7.5, 7.5]:
		var r_start: Vector2 = mount_pos + perp * rail_side - fwd * 6.0
		var r_end: Vector2 = mount_pos + perp * rail_side + fwd * 32.0
		draw_line(r_start, r_end, Color("#141518"), 6.0, true)
		draw_line(r_start, r_end, Color("#C88A6B"), 2.4, true)
		# Barbed steel harpoon spear tip
		var tip: Vector2 = r_end + fwd * 8.0
		draw_line(r_end, tip, Color("#F4EFE6"), 2.2, true)
		draw_line(tip, r_end + perp * 4.0, Color("#F4EFE6"), 1.5, true)
		draw_line(tip, r_end - perp * 4.0, Color("#F4EFE6"), 1.5, true)

	# Visible Harpoon Operator standing at the winch controls
	var op_pos: Vector2 = mount_pos - fwd * 16.0 + perp * 12.0
	_draw_crew_operator(
		op_pos,
		harpoon_op_alive,
		harpoon_op_hp,
		harpoon_op_max_hp,
		harpoon_op_replace_timer,
		harpoon_op_replace_sec,
		harpoon_is_hero,
		Color("#5CCCE8")
	)


func _draw_player_heart_furnace(top_pt: Vector2) -> void:
	var base: Vector2 = top_pt + Vector2(0.0, 14.0)
	var core_pos: Vector2 = base + Vector2(0.0, -24.0)

	var housing_w: float = 76.0 + float(furnace_tier - 1) * 14.0
	var housing := Rect2(base.x - housing_w * 0.5, core_pos.y, housing_w, 26.0)
	draw_rect(housing, _hull_side_left)
	draw_rect(housing, _hull_outline, false, 2.0)

	# Tier 2+ pressurized heat-exchanger side coils
	if furnace_tier >= 2:
		for sx in [-1.0, 1.0]:
			var coil_x: float = base.x + sx * (housing_w * 0.5 + 8.0)
			var coil := Rect2(coil_x - 7.0, core_pos.y - 4.0, 14.0, 24.0)
			draw_rect(coil, _hull_side_right)
			draw_rect(coil, _hull_accent, false, 1.8)

	var t_sec: float = float(Time.get_ticks_msec()) * 0.001
	var molten_pulse: float = 0.5 + 0.5 * sin(t_sec * 4.2)
	var core_col: Color = Color("#FFF0C4") if _furnace_hit_flash > 0.0 else Color("#F07A2A")
	var glow_r: float = 30.0 + float(furnace_tier - 1) * 7.0 + molten_pulse * 4.0

	# Subtle rising heat-distortion rings above molten furnace
	for hi in range(2):
		var h_frac: float = fmod(t_sec * 0.65 + float(hi) * 0.5, 1.0)
		draw_arc(core_pos + Vector2(0.0, -h_frac * 36.0), lerpf(16.0, 34.0, h_frac), 0.0, TAU, 20, Color("#F07A2A", 0.24 * (1.0 - h_frac)), 1.4, true)

	draw_circle(core_pos, glow_r, Color("#F07A2A", 0.28 + float(furnace_tier - 1) * 0.06))
	draw_circle(core_pos, 18.0 + float(furnace_tier - 1) * 2.0, core_col)
	draw_circle(core_pos, 9.5 + float(furnace_tier - 1) * 1.5, Color("#FFF0C4"))
	draw_arc(core_pos, 20.0 + float(furnace_tier - 1) * 2.0, 0.0, TAU, 22, Color("#090A0D"), 3.2, true)
	draw_arc(core_pos, 20.0 + float(furnace_tier - 1) * 2.0, 0.0, TAU, 22, _hull_accent, 1.6, true)

	# Crackling Storm-Glass cyan energy arcs & drifting molten sparks
	var spark_ang: float = fmod(t_sec * 3.2, TAU)
	var arc_a: Vector2 = core_pos + Vector2(cos(spark_ang), sin(spark_ang) * 0.6) * 22.0
	var arc_mid: Vector2 = core_pos + Vector2(cos(spark_ang + 0.4), sin(spark_ang + 0.4) * 0.6) * 32.0
	var arc_b: Vector2 = core_pos + Vector2(cos(spark_ang + 0.85), sin(spark_ang + 0.85) * 0.6) * 22.0
	draw_polyline(PackedVector2Array([arc_a, arc_mid, arc_b]), Color("#5CCCE8", 0.82), 1.8, true)

	for si in range(4):
		var s_t: float = fmod(t_sec * 0.9 + float(si) * 0.25, 1.0)
		var sx: float = sin(float(si) * 2.1 + t_sec * 2.5) * 24.0
		var sy: float = -s_t * 48.0
		draw_circle(core_pos + Vector2(sx, sy), 2.2 * (1.0 - s_t * 0.5), Color("#FFF0C4", 0.9 * (1.0 - s_t)))

	# Exhaust steam plumes from twin side stacks
	for st_side in [-1.0, 1.0]:
		var st_t: float = fmod(t_sec * 0.55 + (0.0 if st_side < 0.0 else 0.45), 1.0)
		var st_p: Vector2 = base + Vector2(st_side * (housing_w * 0.52), -14.0 - st_t * 42.0)
		draw_circle(st_p, lerpf(6.0, 15.0, st_t), Color("#F4EFE6", 0.22 * (1.0 - st_t)))

	if furnace_tier >= 2:
		draw_arc(core_pos, 26.0, 0.0, TAU, 24, Color("#C88A6B", 0.9), 1.8, true)
	if furnace_tier >= 3:
		draw_arc(core_pos, 33.0, 0.0, TAU, 28, Color("#5CCCE8", 0.85), 2.0, true)

	# Step 3: Heart Surge glowing molten runes & Overheat vent steam
	if heart_surge_active:
		var pulse_r: float = 48.0 + sin(float(Time.get_ticks_msec()) * 0.015) * 10.0
		draw_circle(core_pos, pulse_r, Color("#E87A3E", 0.28))
		draw_arc(core_pos, pulse_r, 0.0, TAU, 32, Color("#F2A65A", 0.92), 3.0, true)
		for ri in range(6):
			var a: float = float(ri) * (TAU / 6.0) + float(Time.get_ticks_msec()) * 0.002
			var p1: Vector2 = core_pos + Vector2(cos(a), sin(a) * 0.65) * 34.0
			var p2: Vector2 = core_pos + Vector2(cos(a), sin(a) * 0.65) * 58.0
			draw_line(p1, p2, Color("#F4EFE6", 0.9), 2.4, true)
	elif heart_overheat_timer > 0.0:
		var steam_lift: float = fmod(float(Time.get_ticks_msec()) * 0.025, 28.0)
		draw_circle(core_pos + Vector2(-18.0, -16.0 - steam_lift), 14.0, Color("#F4EFE6", 0.32))
		draw_circle(core_pos + Vector2(20.0, -24.0 - steam_lift * 0.8), 11.0, Color("#F4EFE6", 0.26))

	# Spiked Armor Plating visual hull spikes along lower rim
	if has_spiked_armor:
		var ext: Vector2 = get_hull_half_extents()
		for sx in [-0.72, -0.45, -0.18, 0.18, 0.45, 0.72]:
			var sp_base := Vector2(sx * ext.x, deck_elevation_y + ext.y * (1.0 - absf(sx)) + hull_thickness * 0.55)
			var spike := PackedVector2Array([sp_base + Vector2(-8.0, 0.0), sp_base + Vector2(0.0, 22.0), sp_base + Vector2(8.0, 0.0)])
			draw_colored_polygon(spike, Color("#C88A6B"))
			draw_polyline(PackedVector2Array([spike[0], spike[1], spike[2], spike[0]]), Color("#F4EFE6", 0.8), 1.4, true)

	# Searchlight Tower sweeping cyan beam when installed
	if get_placed_building_count("searchlight") > 0:
		var sweep_ang: float = sin(float(Time.get_ticks_msec()) * 0.0012) * 1.15
		var beam_dir := Vector2(cos(sweep_ang), sin(sweep_ang) * 0.55)
		var beam_perp := Vector2(-beam_dir.y, beam_dir.x)
		var cone := PackedVector2Array([
			core_pos,
			core_pos + beam_dir * 420.0 + beam_perp * 90.0,
			core_pos + beam_dir * 420.0 - beam_perp * 90.0,
		])
		draw_colored_polygon(cone, Color("#5CCCE8", 0.11))

	# Physical damage fire & smoke embers when legs or boilers are damaged
	if legs_hp < legs_max_hp or boilers_hp < boilers_max_hp:
		var smoke_y: float = fmod(float(Time.get_ticks_msec()) * 0.018, 22.0)
		var l_pt: Vector2 = base + Vector2(-90.0, 26.0 - smoke_y)
		var r_pt: Vector2 = base + Vector2(92.0, 18.0 - smoke_y * 0.85)
		draw_circle(l_pt, 11.0, Color("#241F1F", 0.5))
		draw_circle(l_pt + Vector2(2.0, 9.0), 5.5, Color("#E56B38", 0.72))
		draw_circle(r_pt, 10.0, Color("#241F1F", 0.45))
		draw_circle(r_pt + Vector2(-2.0, 8.0), 5.0, Color("#F2A65A", 0.65))

	# Compact HP bar when grappled or damaged
	var banner_y: float = core_pos.y - 46.0
	if is_grappled or furnace_hp < furnace_max_hp:
		var bar_w: float = 116.0
		var bar_h: float = 9.0
		var bar_pos: Vector2 = core_pos + Vector2(-bar_w * 0.5, -42.0)
		banner_y = bar_pos.y - 26.0
		var frac: float = clampf(float(furnace_hp) / float(maxi(1, furnace_max_hp)), 0.0, 1.0)
		draw_rect(Rect2(bar_pos, Vector2(bar_w, bar_h)), Color("#141518", 0.92))
		if frac > 0.0:
			draw_rect(Rect2(bar_pos + Vector2(1.0, 1.0), Vector2((bar_w - 2.0) * frac, bar_h - 2.0)), _hull_accent)
		draw_rect(Rect2(bar_pos, Vector2(bar_w, bar_h)), Color("#F4EFE6", 0.85), false, 1.5)

	# Section 6.4: Visible Player Titan Strength Banner
	var font: Font = ThemeDB.fallback_font
	if font != null:
		var pwr: int = get_strength_power()
		var txt: String = "PWR %d • %d SQUAD" % [pwr, visible_squad_count]
		var leg_pct: int = int(round((float(legs_hp) / float(maxi(1, legs_max_hp))) * 100.0))
		var boil_pct: int = int(round((float(boilers_hp) / float(maxi(1, boilers_max_hp))) * 100.0))
		if leg_pct < 95 or boil_pct < 95:
			txt += " • L:%d%% B:%d%%" % [leg_pct, boil_pct]
		var bw: float = 210.0 if (leg_pct < 95 or boil_pct < 95) else 156.0
		var b_rect := Rect2(core_pos.x - bw * 0.5, banner_y, bw, 20.0)
		draw_rect(b_rect, Color("#141518", 0.86))
		draw_rect(b_rect, Color("#C88A6B", 0.9), false, 1.4)
		draw_string(font, b_rect.position + Vector2(4.0, 14.0), txt, HORIZONTAL_ALIGNMENT_CENTER, bw - 8.0, 10, Color("#F4EFE6"))


func _draw_terrain_anchor(mount: Vector2) -> void:
	var t: float = 1.0 - pow(1.0 - _anchor_progress, 3.0)
	var shaft_len: float = t * anchor_drop_depth

	var housing := Rect2(mount.x - 18.0, mount.y - 14.0, 36.0, 34.0)
	draw_rect(housing, _anchor_dark)
	draw_rect(housing, Color(_anchor_outline, 0.75), false, 2.0)
	draw_line(
		Vector2(mount.x - 14.0, mount.y + 2.0),
		Vector2(mount.x + 14.0, mount.y + 2.0),
		_anchor_accent,
		3.0,
		true
	)

	if _anchor_progress <= 0.005:
		return

	var tip_y: float = mount.y + 20.0 + shaft_len
	var tip := Vector2(mount.x, tip_y)

	if t > 0.35:
		var impact_t: float = clampf((t - 0.35) / 0.65, 0.0, 1.0)
		var rx: float = 34.0 * impact_t
		var ry: float = 15.0 * impact_t
		var impact_shadow := PackedVector2Array([
			tip + Vector2(0.0, -ry * 0.4),
			tip + Vector2(rx, ry * 0.3),
			tip + Vector2(0.0, ry),
			tip + Vector2(-rx, ry * 0.3),
		])
		draw_colored_polygon(impact_shadow, _shadow_color)
		if t > 0.85:
			var ring := PackedVector2Array([
				tip + Vector2(0.0, -ry * 0.35),
				tip + Vector2(rx * 0.92, ry * 0.3),
				tip + Vector2(0.0, ry * 0.92),
				tip + Vector2(-rx * 0.92, ry * 0.3),
				tip + Vector2(0.0, -ry * 0.35),
			])
			draw_polyline(ring, Color(_anchor_accent, 0.75), 2.0, true)

	var shaft := Rect2(mount.x - 10.0, mount.y + 18.0, 20.0, maxf(2.0, shaft_len - 18.0))
	draw_rect(shaft, _anchor_iron)
	draw_rect(shaft, Color(_anchor_outline, 0.8), false, 2.0)

	var fluke := PackedVector2Array([
		Vector2(mount.x - 22.0, tip_y - 24.0),
		Vector2(mount.x + 22.0, tip_y - 24.0),
		Vector2(mount.x + 14.0, tip_y - 8.0),
		tip,
		Vector2(mount.x - 14.0, tip_y - 8.0),
	])
	draw_colored_polygon(fluke, _anchor_dark)
	draw_polyline(
		PackedVector2Array([fluke[0], fluke[1], fluke[2], fluke[3], fluke[4], fluke[0]]),
		_anchor_outline,
		2.0,
		true
	)

	draw_line(
		Vector2(mount.x - 18.0, tip_y - 24.0),
		Vector2(mount.x + 18.0, tip_y - 24.0),
		_anchor_accent,
		3.5,
		true
	)


func _draw_boarding_ramp(bottom_pt: Vector2) -> void:
	var half_w: float = ramp_width * 0.5
	var top_y: float = bottom_pt.y - 6.0

	var sill := Rect2(-half_w - 4.0, top_y - 6.0, ramp_width + 8.0, 12.0)
	draw_rect(sill, _anchor_dark)
	draw_rect(sill, _ramp_rail, false, 2.0)

	if _ramp_progress <= 0.005:
		return

	var t: float = 1.0 - pow(1.0 - _ramp_progress, 3.0)
	var current_len: float = t * ramp_length
	var bot_y: float = top_y + current_len
	var flared_hw: float = half_w + 10.0 * t

	var shadow := PackedVector2Array([
		Vector2(-half_w, top_y + 12.0),
		Vector2(half_w, top_y + 12.0),
		Vector2(flared_hw + 14.0, bot_y + 14.0),
		Vector2(-flared_hw - 14.0, bot_y + 14.0),
	])
	draw_colored_polygon(shadow, _shadow_color)

	var ramp_poly := PackedVector2Array([
		Vector2(-half_w, top_y),
		Vector2(half_w, top_y),
		Vector2(flared_hw, bot_y),
		Vector2(-flared_hw, bot_y),
	])
	draw_colored_polygon(ramp_poly, _ramp_deck)

	var tread_step: float = 22.0
	var y_pos: float = top_y + tread_step
	while y_pos < bot_y - 10.0:
		var frac: float = (y_pos - top_y) / maxf(1.0, current_len)
		var row_hw: float = lerpf(half_w, flared_hw, frac) - 6.0
		draw_line(
			Vector2(-row_hw, y_pos),
			Vector2(row_hw, y_pos),
			_ramp_tread,
			4.0,
			true
		)
		y_pos += tread_step

	draw_polyline(
		PackedVector2Array([ramp_poly[0], ramp_poly[1], ramp_poly[2], ramp_poly[3], ramp_poly[0]]),
		Color(_ramp_outline, 0.85),
		2.0,
		true
	)
	draw_line(Vector2(-half_w, top_y), Vector2(-flared_hw, bot_y), _ramp_rail, 4.0, true)
	draw_line(Vector2(half_w, top_y), Vector2(flared_hw, bot_y), _ramp_rail, 4.0, true)
	draw_line(Vector2(-flared_hw, bot_y), Vector2(flared_hw, bot_y), _ramp_rail, 3.0, true)


func _draw_leg(hip: Vector2, side_dir: float, is_front: bool, phase: float) -> void:
	var stride_offset: Vector2 = _move_dir * (sin(phase) * leg_stride_x * _walk_blend)
	var lift_y: float = maxf(0.0, cos(phase)) * leg_lift_y * _walk_blend

	var base_knee: Vector2 = hip + Vector2(side_dir * leg_spread_x * 0.78, -14.0 if not is_front else 24.0)
	var base_foot: Vector2 = base_knee + Vector2(side_dir * leg_spread_x * 0.42, leg_drop_y * (0.78 if not is_front else 0.92))

	var ground_foot: Vector2 = base_foot + stride_offset
	var foot: Vector2 = ground_foot + Vector2(0.0, -lift_y)
	var knee: Vector2 = base_knee + stride_offset * 0.55 + Vector2(0.0, -lift_y * 0.55)

	var shadow_scale: float = lerpf(1.0, 0.78, lift_y / maxf(1.0, leg_lift_y))
	var foot_shadow := PackedVector2Array([
		ground_foot + Vector2(0.0, -14.0 * shadow_scale),
		ground_foot + Vector2(54.0 * shadow_scale, 12.0 * shadow_scale),
		ground_foot + Vector2(0.0, 32.0 * shadow_scale),
		ground_foot + Vector2(-54.0 * shadow_scale, 12.0 * shadow_scale),
	])
	draw_colored_polygon(foot_shadow, _shadow_color)

	var fill: Color = _leg_fill if is_front else _leg_dark
	_draw_thick_strut(hip, knee, leg_width * 0.9, fill)
	_draw_thick_strut(knee, foot, leg_width * 0.72, fill)

	var pad := PackedVector2Array([
		foot + Vector2(0.0, -16.0),
		foot + Vector2(46.0, 4.0),
		foot + Vector2(0.0, 22.0),
		foot + Vector2(-46.0, 4.0),
	])
	draw_colored_polygon(pad, fill)
	draw_polyline(PackedVector2Array([pad[0], pad[1], pad[2], pad[3], pad[0]]), Color("#090A0D"), 3.6, true)
	draw_polyline(PackedVector2Array([pad[0], pad[1], pad[2], pad[3], pad[0]]), _hull_outline, 1.6, true)
	draw_circle(foot + Vector2(-20.0, 4.0), 2.5, _hull_accent)
	draw_circle(foot + Vector2(20.0, 4.0), 2.5, _hull_accent)
	SpriteAtlasHelper.draw_sprite(self, "titan_leg", foot + Vector2(0.0, -22.0), 0.68, Color(1.0, 1.0, 1.0, 0.92))

	# Articulated hydraulic brass piston rod bridging hip to shin
	var piston_a: Vector2 = hip.lerp(knee, 0.25) + Vector2(side_dir * 12.0, -4.0)
	var piston_b: Vector2 = knee.lerp(foot, 0.35) + Vector2(side_dir * 10.0, 0.0)
	draw_line(piston_a, piston_b, Color("#090A0D"), 7.0, true)
	draw_line(piston_a, piston_b, Color("#C88A6B"), 3.8, true)
	draw_line(piston_a.lerp(piston_b, 0.45), piston_b, Color("#F4EFE6", 0.85), 1.8, true)

	draw_circle(hip, 12.0, Color("#090A0D"))
	draw_circle(hip, 9.5, _leg_joint)
	draw_circle(knee, 15.0, Color("#090A0D"))
	draw_circle(knee, 12.5, _leg_joint)
	draw_arc(knee, 12.5, 0.0, TAU, 16, _hull_outline, 1.5, true)


func _draw_thick_strut(a: Vector2, b: Vector2, width: float, fill: Color) -> void:
	var dir: Vector2 = (b - a).normalized()
	var perp: Vector2 = Vector2(-dir.y, dir.x) * (width * 0.5)
	var quad := PackedVector2Array([a + perp, b + perp, b - perp, a - perp])
	draw_colored_polygon(quad, fill)
	draw_polyline(PackedVector2Array([quad[0], quad[1], quad[2], quad[3], quad[0]]), Color("#090A0D"), 3.6, true)
	draw_polyline(PackedVector2Array([quad[0], quad[1], quad[2], quad[3], quad[0]]), _hull_outline, 1.5, true)
	draw_line(a.lerp(b, 0.18), a.lerp(b, 0.82), Color("#C88A6B", 0.5), 2.0, true)


func _draw_corner_accent(corner: Vector2, adj_a: Vector2, adj_b: Vector2) -> void:
	var arm_a: Vector2 = corner.lerp(adj_a, 0.06)
	var arm_b: Vector2 = corner.lerp(adj_b, 0.06)
	draw_polyline(PackedVector2Array([arm_a, corner, arm_b]), _hull_accent, 4.0, true)


func _read_json_dict(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		push_warning("TitanChassis: missing config at %s, using defaults." % path)
		return {}

	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_warning("TitanChassis: unable to open %s, using defaults." % path)
		return {}

	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		return parsed as Dictionary

	push_warning("TitanChassis: invalid JSON in %s, using defaults." % path)
	return {}
