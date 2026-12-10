extends Node2D

const ENEMY_CONFIG_PATH: String = "res://data/enemy_titan_config.json"
const COMBAT_CONFIG_PATH: String = "res://data/combat_config.json"
const CREW_ECONOMY_CONFIG_PATH: String = "res://data/crew_economy_config.json"

@onready var _background: ColorRect = $BackgroundLayer/Background
@onready var _forest_ground: TimberForestGround = $World/TimberForestGround
@onready var _destination_marker: DestinationMarker = $World/DestinationMarker
@onready var _ysort_layer: Node2D = $World/YSortLayer
@onready var _titan_chassis: TitanChassis = $World/YSortLayer/TitanChassis
@onready var _deck_grid: IsoDeckGrid = $World/YSortLayer/TitanChassis/IsoDeckGrid
@onready var _deck_buildings: Node2D = $World/YSortLayer/TitanChassis/IsoDeckGrid/DeckBuildings
@onready var _harpoon_bridge: HarpoonBridge = $World/YSortLayer/HarpoonBridge
@onready var _combat_layer: Node2D = $World/CombatLayer
@onready var _combat_vfx: CombatVfxLayer = $World/CombatVfxLayer
@onready var _speech_bubbles: SpeechBubbleLayer = $World/SpeechBubbleLayer
@onready var _camera: CameraController = $Camera2D
@onready var _safe_area_margin: SafeAreaMargin = $HudLayer/SafeAreaMargin
@onready var _coal_value_label: Label = $HudLayer/SafeAreaMargin/TopLeftHud/TopRow1/CoalPanel/CoalVBox/CoalHeader/CoalValueLabel
@onready var _coal_bar: ProgressBar = $HudLayer/SafeAreaMargin/TopLeftHud/TopRow1/CoalPanel/CoalVBox/CoalBar
@onready var _lumber_value_label: Label = $HudLayer/SafeAreaMargin/TopLeftHud/TopRow1/LumberPanel/LumberVBox/LumberValueLabel
@onready var _planks_value_label: Label = $HudLayer/SafeAreaMargin/TopLeftHud/TopRow1/PlanksPanel/PlanksVBox/PlanksValueLabel
@onready var _ore_value_label: Label = $HudLayer/SafeAreaMargin/TopLeftHud/TopRow1/OrePanel/OreVBox/OreValueLabel
@onready var _steel_value_label: Label = $HudLayer/SafeAreaMargin/TopLeftHud/TopRow1/SteelPanel/SteelVBox/SteelValueLabel
@onready var _food_value_label: Label = $HudLayer/SafeAreaMargin/TopLeftHud/TopRow2/FoodPanel/FoodVBox/FoodHeader/FoodValueLabel
@onready var _pantry_value_label: Label = $HudLayer/SafeAreaMargin/TopLeftHud/TopRow2/FoodPanel/FoodVBox/PantryValueLabel
@onready var _morale_value_label: Label = $HudLayer/SafeAreaMargin/TopLeftHud/TopRow2/MoralePanel/MoraleVBox/MoraleValueLabel
@onready var _tile_coord_label: Label = $HudLayer/SafeAreaMargin/TopLeftHud/TopRow2/TileCoordPanel/TileCoordLabel
@onready var _status_alert_panel: PanelContainer = $HudLayer/SafeAreaMargin/TopLeftHud/StatusAlertPanel
@onready var _status_alert_label: Label = $HudLayer/SafeAreaMargin/TopLeftHud/StatusAlertPanel/StatusAlertLabel
@onready var _port_weight_label: Label = $HudLayer/SafeAreaMargin/TopCenterHud/BalancePanel/BalanceVBox/BalanceHeader/PortWeightLabel
@onready var _balance_status_label: Label = $HudLayer/SafeAreaMargin/TopCenterHud/BalancePanel/BalanceVBox/BalanceHeader/BalanceStatusLabel
@onready var _starboard_weight_label: Label = $HudLayer/SafeAreaMargin/TopCenterHud/BalancePanel/BalanceVBox/BalanceHeader/StarboardWeightLabel
@onready var _balance_meter_bar: BalanceMeterBar = $HudLayer/SafeAreaMargin/TopCenterHud/BalancePanel/BalanceVBox/BalanceMeterBar
@onready var _sector_banner_label: Label = $HudLayer/SafeAreaMargin/TopCenterHud/SectorBannerPanel/SectorBannerLabel
@onready var _radar_toggle_button: Button = $HudLayer/SafeAreaMargin/TopRightHud/TopRightRow/RadarToggleButton
@onready var _summon_rival_button: Button = $HudLayer/SafeAreaMargin/TopRightHud/TopRightRow/SummonRivalButton
@onready var _mute_button: SoundToggleButton = $HudLayer/SafeAreaMargin/TopRightHud/TopRightRow/MuteButton
@onready var _pause_button: PauseToggleButton = $HudLayer/SafeAreaMargin/TopRightHud/TopRightRow/PauseButton
@onready var _radar_drawer_panel: PanelContainer = $HudLayer/SafeAreaMargin/TopRightHud/RadarDrawerPanel
@onready var _radar_minimap: RadarMinimap = $HudLayer/SafeAreaMargin/TopRightHud/RadarDrawerPanel/RadarVBox/RadarMinimap
@onready var _build_drawer_panel: PanelContainer = $HudLayer/SafeAreaMargin/BottomLeftHud/BuildDrawerPanel
@onready var _build_sawmill_button: Button = $HudLayer/SafeAreaMargin/BottomLeftHud/BuildDrawerPanel/BuildDrawerVBox/BuildSawmillButton
@onready var _build_coop_button: Button = $HudLayer/SafeAreaMargin/BottomLeftHud/BuildDrawerPanel/BuildDrawerVBox/BuildCoopButton
@onready var _build_kitchen_button: Button = $HudLayer/SafeAreaMargin/BottomLeftHud/BuildDrawerPanel/BuildDrawerVBox/BuildKitchenButton
@onready var _build_smeltery_button: Button = $HudLayer/SafeAreaMargin/BottomLeftHud/BuildDrawerPanel/BuildDrawerVBox/BuildSmelteryButton
@onready var _build_autocannon_button: Button = $HudLayer/SafeAreaMargin/BottomLeftHud/BuildDrawerPanel/BuildDrawerVBox/BuildAutocannonButton
@onready var _demolish_button: Button = $HudLayer/SafeAreaMargin/BottomLeftHud/BuildDrawerPanel/BuildDrawerVBox/DemolishButton
@onready var _build_drawer_toggle_button: Button = $HudLayer/SafeAreaMargin/BottomLeftHud/BuildDrawerToggleButton
@onready var _squad_dock_panel: PanelContainer = $HudLayer/SafeAreaMargin/SquadDockPanel
@onready var _target_mode_button: Button = $HudLayer/SafeAreaMargin/SquadDockPanel/SquadVBox/SquadHeader/TargetModeButton
@onready var _vanguard_button: Button = $HudLayer/SafeAreaMargin/SquadDockPanel/SquadVBox/SquadButtons/VanguardButton
@onready var _rifleman_button: Button = $HudLayer/SafeAreaMargin/SquadDockPanel/SquadVBox/SquadButtons/RiflemanButton
@onready var _breacher_button: Button = $HudLayer/SafeAreaMargin/SquadDockPanel/SquadVBox/SquadButtons/BreacherButton
@onready var _fire_harpoons_button: Button = $HudLayer/SafeAreaMargin/BottomRightHud/FireHarpoonsButton
@onready var _anchor_button: Button = $HudLayer/SafeAreaMargin/BottomRightHud/AnchorButton
@onready var _battle_result_overlay: ColorRect = $HudLayer/BattleResultOverlay
@onready var _result_title_label: Label = $HudLayer/BattleResultOverlay/ResultCenter/ResultCard/ResultVBox/ResultTitleLabel
@onready var _result_body_label: Label = $HudLayer/BattleResultOverlay/ResultCenter/ResultCard/ResultVBox/ResultBodyLabel
@onready var _result_action_button: Button = $HudLayer/BattleResultOverlay/ResultCenter/ResultCard/ResultVBox/ResultActionButton
@onready var _sector_gateway_overlay: ColorRect = $HudLayer/SectorGatewayOverlay
@onready var _gateway_title_label: Label = $HudLayer/SectorGatewayOverlay/GatewayCenter/GatewayCard/GatewayVBox/GatewayTitleLabel
@onready var _gateway_body_label: Label = $HudLayer/SectorGatewayOverlay/GatewayCenter/GatewayCard/GatewayVBox/GatewayBodyLabel
@onready var _stay_sector_button: Button = $HudLayer/SectorGatewayOverlay/GatewayCenter/GatewayCard/GatewayVBox/GatewayActions/StaySectorButton
@onready var _advance_sector_button: Button = $HudLayer/SectorGatewayOverlay/GatewayCenter/GatewayCard/GatewayVBox/GatewayActions/AdvanceSectorButton
@onready var _pause_overlay: ColorRect = $HudLayer/PauseMenuOverlay
@onready var _resume_button: Button = $HudLayer/PauseMenuOverlay/PauseCenter/PauseCard/PauseVBox/PauseTopActions/ResumeButton
@onready var _quick_save_button: Button = $HudLayer/PauseMenuOverlay/PauseCenter/PauseCard/PauseVBox/PauseTopActions/QuickSaveButton
@onready var _save_tab_button: Button = $HudLayer/PauseMenuOverlay/PauseCenter/PauseCard/PauseVBox/PauseTabs/SaveTabButton
@onready var _load_tab_button: Button = $HudLayer/PauseMenuOverlay/PauseCenter/PauseCard/PauseVBox/PauseTabs/LoadTabButton
@onready var _pause_slots_vbox: VBoxContainer = $HudLayer/PauseMenuOverlay/PauseCenter/PauseCard/PauseVBox/PauseSlotsVBox
@onready var _pause_feedback_label: Label = $HudLayer/PauseMenuOverlay/PauseCenter/PauseCard/PauseVBox/PauseFeedbackLabel

var _alert_tween: Tween = null
var _selected_build_id: String = ""
var _demolish_mode: bool = false
var _pause_tab_mode: String = "save"
var _gateway_prompt_dismissed: bool = false
var _sector_reinforce_mult: float = 1.0

var _speech_lines: Dictionary = {}
var _speech_duration_sec: float = 3.0
var _speech_cooldown_sec: float = 5.0

var _enemy_config: Dictionary = {}
var _enemy_titan: EnemyTitan = null
var _patrol_spawn_distance: float = 2150.0
var _auto_spawn_timer: float = 12.0
var _rival_spawned: bool = false
var _harpoon_range_gap: float = 620.0
var _harpoon_ring_color: Color = Color("#C88A6B", 0.28)

var _combat_config: Dictionary = {}
var _combat_units_cfg: Dictionary = {}
var _combat_colors: Dictionary = {}
var _player_furnace_max_hp: int = 600
var _enemy_furnace_max_hp: int = 600
var _max_active_enemies: int = 5
var _enemy_reinforce_interval_sec: float = 10.0
var _initial_enemy_squad: Array[String] = ["vanguard", "vanguard", "rifleman"]
var _salvage_coal: float = 50.0
var _salvage_lumber: int = 40
var _salvage_planks: int = 12

var _player_units: Array[CombatUnit] = []
var _enemy_units: Array[CombatUnit] = []
var _target_mode: CombatUnit.TargetMode = CombatUnit.TargetMode.ATTACK_SQUAD
var _battle_active: bool = false
var _enemy_reinforce_timer: float = 10.0
var _last_result_was_victory: bool = true
var _last_titan_pos: Vector2 = Vector2.ZERO

var _checkpoint_coal: float = 100.0
var _checkpoint_lumber: int = 0
var _checkpoint_planks: int = 0
var _checkpoint_titan_pos: Vector2 = Vector2.ZERO


func _ready() -> void:
	_load_enemy_config()
	_load_combat_config()
	_load_crew_economy_config()

	_background.color = _deck_grid.background_color
	_tile_coord_label.add_theme_color_override("font_color", _deck_grid.label_text_color)
	_safe_area_margin.set_base_padding(_deck_grid.safe_area_padding)

	var sec_cfg: Dictionary = _forest_ground.load_sector(_forest_ground.current_sector_index, _ysort_layer)
	_titan_chassis.mount_deck(_deck_grid, _deck_buildings)
	_titan_chassis.set_worker_container(_ysort_layer)
	_titan_chassis.set_forest_ground(_forest_ground)
	_titan_chassis.set_furnace_max_hp(_player_furnace_max_hp)
	_titan_chassis.ore = _forest_ground.starting_ore
	_apply_sector_config(sec_cfg, true)
	_harpoon_bridge.configure(_enemy_config)
	_last_titan_pos = _titan_chassis.global_position
	_save_checkpoint()

	var rad_cfg: Dictionary = _forest_ground.get_radar_config()
	var rad_bounds_raw: Variant = rad_cfg.get("world_bounds", {})
	var rad_bounds: Dictionary = rad_bounds_raw if rad_bounds_raw is Dictionary else {}
	var rad_refresh: float = float(rad_cfg.get("refresh_interval_sec", 0.1))
	_radar_minimap.configure(rad_bounds, rad_refresh, Callable(self, "_build_radar_snapshot"))

	_camera.focus_world_position(_deck_grid.get_grid_center_global(), true)
	_camera.register_ui_blocker(_anchor_button)
	_camera.register_ui_blocker(_fire_harpoons_button)
	_camera.register_ui_blocker(_radar_toggle_button)
	_camera.register_ui_blocker(_radar_drawer_panel)
	_camera.register_ui_blocker(_summon_rival_button)
	_camera.register_ui_blocker(_mute_button)
	_camera.register_ui_blocker(_pause_button)
	_camera.register_ui_blocker(_build_drawer_toggle_button)
	_camera.register_ui_blocker(_build_drawer_panel)
	_camera.register_ui_blocker(_squad_dock_panel)
	_camera.register_ui_blocker(_battle_result_overlay)
	_camera.register_ui_blocker(_sector_gateway_overlay)
	_camera.register_ui_blocker(_pause_overlay)
	_camera.short_tap.connect(_on_camera_short_tap)
	_camera.pointer_hover.connect(_on_camera_pointer_hover)

	_deck_grid.active_tile_changed.connect(_on_active_tile_changed)
	_titan_chassis.coal_changed.connect(_on_coal_changed)
	_titan_chassis.lumber_changed.connect(_on_lumber_changed)
	_titan_chassis.planks_changed.connect(_on_planks_changed)
	_titan_chassis.ore_changed.connect(_on_ore_changed)
	_titan_chassis.steel_changed.connect(_on_steel_changed)
	_titan_chassis.worker_promoted.connect(_on_worker_promoted)
	_titan_chassis.crew_economy_changed.connect(_on_crew_economy_changed)
	_titan_chassis.crew_speech_event.connect(_on_crew_speech_event)
	_titan_chassis.balance_changed.connect(_on_balance_changed)
	_titan_chassis.out_of_coal.connect(_on_out_of_coal)
	_titan_chassis.destination_reached.connect(_on_destination_reached)
	_titan_chassis.movement_halted.connect(_on_movement_halted)
	_titan_chassis.walk_blocked_anchored.connect(_on_walk_blocked_anchored)
	_titan_chassis.walk_blocked_grappled.connect(_on_walk_blocked_grappled)
	_titan_chassis.player_furnace_destroyed.connect(_on_player_furnace_destroyed)
	_titan_chassis.area_cleared.connect(_on_area_cleared)
	_titan_chassis.anchor_state_changed.connect(_on_anchor_state_changed)
	_harpoon_bridge.bridge_locked.connect(_on_bridge_locked)

	_anchor_button.pressed.connect(_on_anchor_button_pressed)
	_fire_harpoons_button.pressed.connect(_on_fire_harpoons_pressed)
	_radar_toggle_button.toggled.connect(_on_radar_toggled)
	_summon_rival_button.pressed.connect(_on_summon_rival_pressed)
	_mute_button.pressed.connect(_on_mute_button_pressed)
	_pause_button.pressed.connect(_on_pause_button_pressed)
	_resume_button.pressed.connect(_on_resume_pressed)
	_quick_save_button.pressed.connect(_on_quick_save_pressed)
	_save_tab_button.pressed.connect(func() -> void: _set_pause_tab("save"))
	_load_tab_button.pressed.connect(func() -> void: _set_pause_tab("load"))
	_build_drawer_toggle_button.toggled.connect(_on_build_drawer_toggled)
	_build_sawmill_button.toggled.connect(func(on: bool) -> void: _on_build_option_toggled("sawmill", on))
	_build_coop_button.toggled.connect(func(on: bool) -> void: _on_build_option_toggled("poultry_coop", on))
	_build_kitchen_button.toggled.connect(func(on: bool) -> void: _on_build_option_toggled("mess_kitchen", on))
	_build_smeltery_button.toggled.connect(func(on: bool) -> void: _on_build_option_toggled("smeltery", on))
	_build_autocannon_button.toggled.connect(func(on: bool) -> void: _on_build_option_toggled("autocannon", on))
	_demolish_button.toggled.connect(_on_demolish_toggled)
	_target_mode_button.toggled.connect(_on_target_mode_toggled)
	_vanguard_button.pressed.connect(func() -> void: _on_recruit_pressed("vanguard"))
	_rifleman_button.pressed.connect(func() -> void: _on_recruit_pressed("rifleman"))
	_breacher_button.pressed.connect(func() -> void: _on_recruit_pressed("breacher"))
	_result_action_button.pressed.connect(_on_result_action_pressed)
	_stay_sector_button.pressed.connect(_on_stay_sector_pressed)
	_advance_sector_button.pressed.connect(_on_advance_sector_pressed)

	_mute_button.set_muted_visual(AudioManager.is_muted)
	_status_alert_panel.visible = false
	_fire_harpoons_button.visible = false
	_build_drawer_panel.visible = false
	_radar_drawer_panel.visible = false
	_battle_result_overlay.visible = false
	_sector_gateway_overlay.visible = false
	_pause_overlay.visible = false
	_pause_feedback_label.text = ""
	_update_build_button_labels()
	_update_squad_dock_labels()
	_on_active_tile_changed(_deck_grid.active_tile)
	_on_coal_changed(_titan_chassis.coal, _titan_chassis.max_coal)
	_on_lumber_changed(_titan_chassis.lumber)
	_on_planks_changed(_titan_chassis.planks)
	_on_ore_changed(_titan_chassis.ore)
	_on_steel_changed(_titan_chassis.steel)
	_on_crew_economy_changed(
		_titan_chassis.food,
		_titan_chassis.max_food,
		_titan_chassis.eggs,
		_titan_chassis.forage,
		_titan_chassis.morale,
		_titan_chassis.max_morale
	)
	_on_balance_changed(0.0, 0.0, 0.0, 0.0)
	_on_anchor_state_changed(_titan_chassis.anchor_state)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		if _titan_chassis != null and is_instance_valid(_titan_chassis):
			SaveManager.save_slot(SaveManager.autosave_id, _serialize_game_state())


func _load_enemy_config() -> void:
	_enemy_config = _read_json_dict(ENEMY_CONFIG_PATH)
	_patrol_spawn_distance = maxf(1400.0, float(_enemy_config.get("patrol_spawn_distance", _patrol_spawn_distance)))
	_auto_spawn_timer = maxf(2.0, float(_enemy_config.get("auto_spawn_delay_sec", _auto_spawn_timer)))
	_harpoon_range_gap = maxf(240.0, float(_enemy_config.get("harpoon_range_gap", _harpoon_range_gap)))

	var colors_raw: Variant = _enemy_config.get("colors", {})
	var colors: Dictionary = colors_raw if colors_raw is Dictionary else {}
	var ring_alpha: float = clampf(float(colors.get("range_ring_alpha", 0.28)), 0.0, 1.0)
	_harpoon_ring_color = Color(str(colors.get("range_ring", "#C88A6B")), ring_alpha)


func _load_combat_config() -> void:
	_combat_config = _read_json_dict(COMBAT_CONFIG_PATH)
	_player_furnace_max_hp = maxi(100, int(_combat_config.get("player_furnace_max_hp", _player_furnace_max_hp)))
	_enemy_furnace_max_hp = maxi(100, int(_combat_config.get("enemy_furnace_max_hp", _enemy_furnace_max_hp)))
	_max_active_enemies = maxi(1, int(_combat_config.get("max_active_enemies", _max_active_enemies)))
	_enemy_reinforce_interval_sec = maxf(3.0, float(_combat_config.get("enemy_reinforce_interval_sec", _enemy_reinforce_interval_sec)))

	var squad_raw: Variant = _combat_config.get("initial_enemy_squad", [])
	if squad_raw is Array and not (squad_raw as Array).is_empty():
		_initial_enemy_squad.clear()
		for item in squad_raw as Array:
			_initial_enemy_squad.append(str(item))

	var units_raw: Variant = _combat_config.get("units", {})
	_combat_units_cfg = units_raw if units_raw is Dictionary else {}

	var colors_raw: Variant = _combat_config.get("colors", {})
	_combat_colors = colors_raw if colors_raw is Dictionary else {}

	var salvage_raw: Variant = _combat_config.get("victory_salvage", {})
	var salvage: Dictionary = salvage_raw if salvage_raw is Dictionary else {}
	_salvage_coal = maxf(0.0, float(salvage.get("coal", _salvage_coal)))
	_salvage_lumber = maxi(0, int(salvage.get("lumber", _salvage_lumber)))
	_salvage_planks = maxi(0, int(salvage.get("planks", _salvage_planks)))


func _load_crew_economy_config() -> void:
	var cfg: Dictionary = _read_json_dict(CREW_ECONOMY_CONFIG_PATH)
	_speech_duration_sec = maxf(1.5, float(cfg.get("speech_duration_sec", _speech_duration_sec)))
	_speech_cooldown_sec = maxf(1.0, float(cfg.get("speech_cooldown_sec", _speech_cooldown_sec)))
	var lines_raw: Variant = cfg.get("speech_lines", {})
	_speech_lines = lines_raw if lines_raw is Dictionary else {}


func _apply_sector_config(sec_cfg: Dictionary, reset_rival_timer: bool) -> void:
	var burn_mult: float = maxf(0.25, float(sec_cfg.get("coal_burn_multiplier", 1.0)))
	_titan_chassis.set_sector_modifiers(burn_mult)
	_sector_reinforce_mult = maxf(0.5, float(sec_cfg.get("enemy_reinforce_multiplier", 1.0)))
	if reset_rival_timer:
		_auto_spawn_timer = maxf(3.0, float(sec_cfg.get("rival_auto_spawn_delay_sec", 16.0)))

	var sec_name: String = str(sec_cfg.get("name", "Sector 1 — Timber Forest"))
	var hazard: String = str(sec_cfg.get("hazard_label", "Low Hazard"))
	_sector_banner_label.text = "%s  •  %s" % [sec_name.to_upper(), hazard]


func _build_radar_snapshot() -> Dictionary:
	return {
		"titan_pos": _titan_chassis.global_position,
		"titan_anchored": _titan_chassis.anchor_state == TitanChassis.AnchorState.ANCHORED,
		"gateway_pos": _forest_ground.get_gateway_world_pos(),
		"has_next_sector": _forest_ground.has_next_sector(),
		"enemy_active": _enemy_titan != null and is_instance_valid(_enemy_titan),
		"enemy_pos": _enemy_titan.global_position if (_enemy_titan != null and is_instance_valid(_enemy_titan)) else Vector2.ZERO,
		"nodes": _forest_ground.get_radar_nodes(),
	}


func _on_radar_toggled(toggled_on: bool) -> void:
	AudioManager.play_sfx("ui_click")
	_radar_drawer_panel.visible = toggled_on
	_radar_toggle_button.text = "Radar  ▲" if toggled_on else "Radar  ▼"
	_radar_minimap.set_active(toggled_on)


func _check_sector_gateway() -> void:
	if _titan_chassis.is_grappled or _battle_active:
		return
	if _forest_ground.is_at_gateway(_titan_chassis.position):
		if not _gateway_prompt_dismissed and not _sector_gateway_overlay.visible:
			_titan_chassis.is_marching = false
			_destination_marker.hide_marker()
			_open_sector_gateway_prompt()
	else:
		_gateway_prompt_dismissed = false


func _open_sector_gateway_prompt() -> void:
	if _forest_ground.has_next_sector():
		var next_cfg: Dictionary = _forest_ground.get_sector_config(_forest_ground.current_sector_index + 1)
		var next_name: String = str(next_cfg.get("name", "Next Sector"))
		var next_hazard: String = str(next_cfg.get("hazard_label", "Hazard"))
		var next_desc: String = str(next_cfg.get("description", ""))
		_gateway_title_label.text = "SECTOR GATEWAY REACHED"
		_gateway_body_label.text = "Advance to %s?\n%s — %s\n\nA checkpoint will be saved automatically. Your Titan, deck buildings, crew, and cargo travel with you." % [
			next_name,
			next_hazard,
			next_desc,
		]
		_advance_sector_button.visible = true
		_advance_sector_button.text = "Advance to Next Sector"
		_stay_sector_button.text = "Stay in Sector"
	else:
		_gateway_title_label.text = "IRON WASTES FRONTIER"
		_gateway_body_label.text = "You have reached the far frontier of Sector 3 — Iron Wastes.\nMine high-yield Iron Ore Veins and repel hostile rival Titan patrols."
		_advance_sector_button.visible = false
		_stay_sector_button.text = "Continue Exploring"

	_sector_gateway_overlay.visible = true


func _on_stay_sector_pressed() -> void:
	AudioManager.play_sfx("ui_click")
	_sector_gateway_overlay.visible = false
	_gateway_prompt_dismissed = true


func _on_advance_sector_pressed() -> void:
	AudioManager.play_sfx("ui_click")
	_sector_gateway_overlay.visible = false
	if not _forest_ground.has_next_sector():
		_gateway_prompt_dismissed = true
		return

	# Save pre-transition checkpoint automatically
	SaveManager.save_slot(SaveManager.autosave_id, _serialize_game_state())

	# Clear sector-local combat/enemy entities while keeping player Titan deck, buildings, crew & cargo intact
	_clear_all_combat_units()
	_combat_vfx.clear_all()
	_speech_bubbles.clear_all()
	_harpoon_bridge.reset_grapple()
	if _enemy_titan != null and is_instance_valid(_enemy_titan):
		_enemy_titan.queue_free()
		_enemy_titan = null

	_rival_spawned = false
	_battle_active = false
	_gateway_prompt_dismissed = false
	_fire_harpoons_button.visible = false
	_summon_rival_button.text = "Summon Rival"
	_destination_marker.hide_marker()

	var next_index: int = _forest_ground.current_sector_index + 1
	var next_cfg: Dictionary = _forest_ground.load_sector(next_index, _ysort_layer)
	_titan_chassis.prepare_sector_transition(_forest_ground.sector_spawn_pos)
	_titan_chassis.award_sector_survival_xp()
	_apply_sector_config(next_cfg, true)
	_last_titan_pos = _titan_chassis.global_position
	_camera.focus_world_position(_deck_grid.get_grid_center_global(), true)
	_radar_minimap.refresh_now()

	# Save arrival sector checkpoint
	_save_checkpoint()
	SaveManager.save_slot(SaveManager.autosave_id, _serialize_game_state())
	_show_status_alert("Entered %s (Checkpoint Saved)" % str(next_cfg.get("name", "Next Sector")))


func _process(delta: float) -> void:
	if get_tree().paused or _pause_overlay.visible:
		return

	# Keep any pre-recruited staged soldiers riding cleanly with the player Titan before boarding
	var titan_delta: Vector2 = _titan_chassis.global_position - _last_titan_pos
	_last_titan_pos = _titan_chassis.global_position
	if titan_delta.length_squared() > 0.0001 and not _harpoon_bridge.is_bridge_ready():
		for unit in _player_units:
			if is_instance_valid(unit) and not unit.is_dead:
				unit.global_position += titan_delta

	if _battle_result_overlay.visible or _sector_gateway_overlay.visible:
		return

	_check_sector_gateway()

	if not _rival_spawned:
		_auto_spawn_timer -= delta
		if _auto_spawn_timer <= 0.0:
			_spawn_rival_titan()

	_update_harpoon_range_check()
	_titan_chassis.tick_turrets(delta, _enemy_units, _enemy_titan, _combat_vfx)
	_tick_combat(delta)


func _on_pause_button_pressed() -> void:
	if _battle_result_overlay.visible or _sector_gateway_overlay.visible:
		return
	AudioManager.play_sfx("ui_click")
	if _pause_overlay.visible:
		_close_pause_menu()
	else:
		_open_pause_menu()


func _open_pause_menu() -> void:
	get_tree().paused = true
	_pause_feedback_label.text = ""
	_pause_overlay.visible = true
	_set_pause_tab(_pause_tab_mode)


func _close_pause_menu() -> void:
	_pause_overlay.visible = false
	get_tree().paused = false


func _on_resume_pressed() -> void:
	AudioManager.play_sfx("ui_click")
	_close_pause_menu()


func _on_quick_save_pressed() -> void:
	AudioManager.play_sfx("ui_click")
	var ok: bool = SaveManager.save_slot(SaveManager.quick_save_id, _serialize_game_state())
	_pause_feedback_label.text = "Quick Save completed." if ok else "Quick Save failed."
	_refresh_pause_slots()


func _set_pause_tab(mode: String) -> void:
	_pause_tab_mode = mode
	_save_tab_button.set_pressed_no_signal(mode == "save")
	_load_tab_button.set_pressed_no_signal(mode == "load")
	_refresh_pause_slots()


func _refresh_pause_slots() -> void:
	for child in _pause_slots_vbox.get_children():
		child.queue_free()

	var slot_ids: Array[String] = SaveManager.get_manual_slot_ids()
	if _pause_tab_mode == "load":
		slot_ids.append(SaveManager.quick_save_id)
		slot_ids.append(SaveManager.autosave_id)

	for slot_id in slot_ids:
		var summary: Dictionary = SaveManager.get_slot_summary(slot_id)
		_pause_slots_vbox.add_child(_build_slot_row(summary, _pause_tab_mode == "save"))


func _build_slot_row(summary: Dictionary, is_save_mode: bool) -> PanelContainer:
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#1B1E24", 0.94)
	style.border_color = Color("#C88A6B", 0.55)
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	style.content_margin_left = 16.0
	style.content_margin_right = 16.0
	style.content_margin_top = 10.0
	style.content_margin_bottom = 10.0
	panel.add_theme_stylebox_override("panel", style)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 16)
	panel.add_child(hbox)

	var info_vbox := VBoxContainer.new()
	info_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_vbox.add_theme_constant_override("separation", 2)
	hbox.add_child(info_vbox)

	var slot_id: String = str(summary.get("slot_id", ""))
	var display_name: String = str(summary.get("display_name", slot_id))
	var exists: bool = bool(summary.get("exists", false))

	var title_lbl := Label.new()
	title_lbl.add_theme_font_size_override("font_size", 19)
	title_lbl.add_theme_color_override("font_color", Color("#C88A6B") if exists else Color("#F4EFE6", 0.7))
	if exists:
		title_lbl.text = "%s  —  %s  (%s)" % [display_name, str(summary.get("biome", "Timber Forest")), str(summary.get("saved_at", ""))]
	else:
		title_lbl.text = "%s  —  Empty Slot" % display_name
	info_vbox.add_child(title_lbl)

	var detail_lbl := Label.new()
	detail_lbl.add_theme_font_size_override("font_size", 15)
	detail_lbl.add_theme_color_override("font_color", Color("#F4EFE6", 0.85 if exists else 0.45))
	if exists:
		detail_lbl.text = "Coal %d | L %d | P %d | Ore %d | Steel %d | Food %d | M %d%%" % [
			int(summary.get("coal", 0)),
			int(summary.get("lumber", 0)),
			int(summary.get("planks", 0)),
			int(summary.get("ore", 0)),
			int(summary.get("steel", 0)),
			int(summary.get("food", 40)),
			int(summary.get("morale", 75)),
		]
	else:
		detail_lbl.text = "No saved game data"
	info_vbox.add_child(detail_lbl)

	var action_btn := Button.new()
	action_btn.custom_minimum_size = Vector2(126, 46)
	action_btn.focus_mode = Control.FOCUS_NONE
	action_btn.add_theme_font_size_override("font_size", 18)
	action_btn.add_theme_color_override("font_color", Color("#F4EFE6"))
	action_btn.add_theme_color_override("font_pressed_color", Color("#141518"))
	action_btn.add_theme_color_override("font_disabled_color", Color("#F4EFE6", 0.35))

	var btn_style := StyleBoxFlat.new()
	btn_style.bg_color = Color("#141518", 0.95)
	btn_style.border_color = Color("#C88A6B", 0.9)
	btn_style.set_border_width_all(2)
	btn_style.set_corner_radius_all(6)
	action_btn.add_theme_stylebox_override("normal", btn_style)

	var btn_pressed := StyleBoxFlat.new()
	btn_pressed.bg_color = Color("#C88A6B", 1.0)
	btn_pressed.border_color = Color("#F4EFE6", 1.0)
	btn_pressed.set_border_width_all(2)
	btn_pressed.set_corner_radius_all(6)
	action_btn.add_theme_stylebox_override("pressed", btn_pressed)

	if is_save_mode:
		action_btn.text = "Save"
		action_btn.pressed.connect(func() -> void: _on_save_slot_pressed(slot_id, display_name))
	else:
		action_btn.text = "Load"
		action_btn.disabled = not exists
		action_btn.pressed.connect(func() -> void: _on_load_slot_pressed(slot_id, display_name))
	hbox.add_child(action_btn)

	return panel


func _on_save_slot_pressed(slot_id: String, display_name: String) -> void:
	AudioManager.play_sfx("ui_click")
	var ok: bool = SaveManager.save_slot(slot_id, _serialize_game_state())
	_pause_feedback_label.text = "Saved to %s." % display_name if ok else "Failed to save %s." % display_name
	_refresh_pause_slots()


func _on_load_slot_pressed(slot_id: String, display_name: String) -> void:
	AudioManager.play_sfx("ui_click")
	var loaded: Dictionary = SaveManager.load_slot(slot_id)
	if loaded.is_empty():
		_pause_feedback_label.text = "Could not load %s." % display_name
		return

	_restore_game_state(loaded)
	_close_pause_menu()
	_show_status_alert("Loaded %s" % display_name)


func _serialize_game_state() -> Dictionary:
	var player_units_arr: Array = []
	for u in _player_units:
		if is_instance_valid(u) and not u.is_dead:
			player_units_arr.append({
				"unit_type": u.unit_type,
				"position": [u.global_position.x, u.global_position.y],
				"current_hp": u.current_hp,
			})

	var enemy_units_arr: Array = []
	for eu in _enemy_units:
		if is_instance_valid(eu) and not eu.is_dead:
			enemy_units_arr.append({
				"unit_type": eu.unit_type,
				"position": [eu.global_position.x, eu.global_position.y],
				"current_hp": eu.current_hp,
			})

	var enemy_dict: Dictionary = {}
	if _enemy_titan != null and is_instance_valid(_enemy_titan):
		enemy_dict = _enemy_titan.serialize_state()

	var sec_cfg: Dictionary = _forest_ground.get_current_sector_config()
	return {
		"biome": str(sec_cfg.get("name", SaveManager.default_biome)),
		"sector_index": _forest_ground.current_sector_index,
		"ui": {
			"radar_open": _radar_drawer_panel.visible,
		},
		"camera": _camera.serialize_state(),
		"titan": _titan_chassis.serialize_state(),
		"forest": _forest_ground.serialize_state(),
		"combat": {
			"rival_spawned": _rival_spawned,
			"auto_spawn_timer": _auto_spawn_timer,
			"battle_active": _battle_active,
			"enemy_reinforce_timer": _enemy_reinforce_timer,
			"target_mode": int(_target_mode),
			"enemy_titan": enemy_dict,
			"harpoon_bridge": _harpoon_bridge.serialize_state(),
			"player_units": player_units_arr,
			"enemy_units": enemy_units_arr,
			"checkpoint": {
				"coal": _checkpoint_coal,
				"lumber": _checkpoint_lumber,
				"planks": _checkpoint_planks,
				"titan_pos": [_checkpoint_titan_pos.x, _checkpoint_titan_pos.y],
			},
		},
	}


func _restore_game_state(data: Dictionary) -> void:
	# Reset transient UI / build previews cleanly
	_clear_build_selection()
	_build_drawer_panel.visible = false
	_build_drawer_toggle_button.set_pressed_no_signal(false)
	_update_build_button_labels()
	_battle_result_overlay.visible = false
	_sector_gateway_overlay.visible = false

	# Clear active combat units, VFX, speech bubbles, bridge, and enemy Titan before restoring
	_clear_all_combat_units()
	_combat_vfx.clear_all()
	_speech_bubbles.clear_all()
	_harpoon_bridge.reset_grapple()
	if _enemy_titan != null and is_instance_valid(_enemy_titan):
		_enemy_titan.queue_free()
		_enemy_titan = null

	# 1. Restore Sector index, terrain, tree lumber pools, and Coal/Ore vein yields first
	var forest_raw: Variant = data.get("forest", {})
	var forest_dict: Dictionary = (forest_raw as Dictionary).duplicate(true) if forest_raw is Dictionary else {}
	if not forest_dict.has("sector_index"):
		forest_dict["sector_index"] = int(data.get("sector_index", 0))
	var sec_cfg: Dictionary = _forest_ground.restore_state(forest_dict, _ysort_layer)
	_apply_sector_config(sec_cfg, false)

	# 2. Restore Player Titan, Deck Buildings, Port/Starboard balance & tilt, and Workers
	var titan_raw: Variant = data.get("titan", {})
	if titan_raw is Dictionary:
		_titan_chassis.restore_state(titan_raw as Dictionary)
	_last_titan_pos = _titan_chassis.global_position
	_gateway_prompt_dismissed = _forest_ground.is_at_gateway(_titan_chassis.position)

	if _titan_chassis.is_marching:
		_destination_marker.show_at(_titan_chassis.target_position)
	else:
		_destination_marker.hide_marker()

	# 3. Restore Combat, Enemy Titan, Harpoon Bridge, and Deployed Units
	var combat_raw: Variant = data.get("combat", {})
	var combat: Dictionary = combat_raw if combat_raw is Dictionary else {}
	_rival_spawned = bool(combat.get("rival_spawned", false))
	_auto_spawn_timer = maxf(0.0, float(combat.get("auto_spawn_timer", 12.0)))
	_battle_active = bool(combat.get("battle_active", false))
	_enemy_reinforce_timer = maxf(0.0, float(combat.get("enemy_reinforce_timer", _enemy_reinforce_interval_sec)))

	var saved_target_mode: int = int(combat.get("target_mode", int(CombatUnit.TargetMode.ATTACK_SQUAD)))
	_target_mode = saved_target_mode as CombatUnit.TargetMode
	var focus_furnace: bool = (_target_mode == CombatUnit.TargetMode.FOCUS_FURNACE)
	_target_mode_button.set_pressed_no_signal(focus_furnace)
	_target_mode_button.text = "Target: Heart Furnace" if focus_furnace else "Target: Enemy Squad"

	var cp_raw: Variant = combat.get("checkpoint", {})
	if cp_raw is Dictionary:
		var cp: Dictionary = cp_raw as Dictionary
		_checkpoint_coal = float(cp.get("coal", _titan_chassis.coal))
		_checkpoint_lumber = int(cp.get("lumber", _titan_chassis.lumber))
		_checkpoint_planks = int(cp.get("planks", _titan_chassis.planks))
		var cp_pos: Variant = cp.get("titan_pos", [_titan_chassis.position.x, _titan_chassis.position.y])
		if cp_pos is Array and (cp_pos as Array).size() >= 2:
			var arr: Array = cp_pos as Array
			_checkpoint_titan_pos = Vector2(float(arr[0]), float(arr[1]))

	var enemy_raw: Variant = combat.get("enemy_titan", {})
	if enemy_raw is Dictionary and not (enemy_raw as Dictionary).is_empty():
		var e_dict: Dictionary = enemy_raw as Dictionary
		_enemy_titan = EnemyTitan.new()
		_ysort_layer.add_child(_enemy_titan)
		_enemy_titan.setup(_enemy_config, _titan_chassis)
		_enemy_titan.restore_state(e_dict)
		_enemy_titan.furnace_destroyed.connect(_on_enemy_furnace_destroyed)
		_summon_rival_button.text = "Reset Rival"
	else:
		_summon_rival_button.text = "Summon Rival"

	var bridge_raw: Variant = combat.get("harpoon_bridge", {})
	if bridge_raw is Dictionary and _enemy_titan != null:
		_harpoon_bridge.restore_state(bridge_raw as Dictionary, _titan_chassis, _enemy_titan)

	match _harpoon_bridge.state:
		HarpoonBridge.GrappleState.IDLE:
			_fire_harpoons_button.visible = false
		HarpoonBridge.GrappleState.LOCKED:
			_fire_harpoons_button.visible = true
			_fire_harpoons_button.text = "Harpoons Locked"
			_fire_harpoons_button.disabled = true
		_:
			_fire_harpoons_button.visible = true
			_fire_harpoons_button.text = "Firing..."
			_fire_harpoons_button.disabled = true

	var p_units_raw: Variant = combat.get("player_units", [])
	if p_units_raw is Array:
		for item in p_units_raw as Array:
			if item is Dictionary:
				_restore_combat_unit(item as Dictionary, CombatUnit.Team.PLAYER)

	var e_units_raw: Variant = combat.get("enemy_units", [])
	if e_units_raw is Array:
		for item in e_units_raw as Array:
			if item is Dictionary:
				_restore_combat_unit(item as Dictionary, CombatUnit.Team.ENEMY)

	# 4. Restore Camera view & collapsible Radar Drawer open/closed state
	var cam_raw: Variant = data.get("camera", {})
	if cam_raw is Dictionary:
		_camera.restore_state(cam_raw as Dictionary)

	var ui_raw: Variant = data.get("ui", {})
	var radar_open: bool = bool((ui_raw as Dictionary).get("radar_open", false)) if ui_raw is Dictionary else false
	_radar_drawer_panel.visible = radar_open
	_radar_toggle_button.set_pressed_no_signal(radar_open)
	_radar_toggle_button.text = "Radar  ▲" if radar_open else "Radar  ▼"
	_radar_minimap.set_active(radar_open)


func _restore_combat_unit(u_dict: Dictionary, team: CombatUnit.Team) -> void:
	var u_type: String = str(u_dict.get("unit_type", "vanguard"))
	var cfg_raw: Variant = _combat_units_cfg.get(u_type, {})
	var cfg: Dictionary = cfg_raw if cfg_raw is Dictionary else {}

	var unit := CombatUnit.new()
	var pos_raw: Variant = u_dict.get("position", [0.0, 0.0])
	if pos_raw is Array and (pos_raw as Array).size() >= 2:
		var arr: Array = pos_raw as Array
		unit.global_position = Vector2(float(arr[0]), float(arr[1]))
	_combat_layer.add_child(unit)
	unit.setup(u_type, team, cfg, _combat_colors)
	unit.current_hp = clampi(int(u_dict.get("current_hp", unit.max_hp)), 1, unit.max_hp)
	unit.died.connect(_on_combat_unit_died)
	unit.queue_redraw()

	if team == CombatUnit.Team.PLAYER:
		_player_units.append(unit)
	else:
		_enemy_units.append(unit)


func _update_harpoon_range_check() -> void:
	if _enemy_titan == null or not is_instance_valid(_enemy_titan):
		return
	if _harpoon_bridge.state != HarpoonBridge.GrappleState.IDLE:
		return

	var diff: Vector2 = _enemy_titan.global_position - _titan_chassis.global_position
	var dist: float = diff.length()
	var dir: Vector2 = (diff / dist) if dist > 1.0 else Vector2.RIGHT

	var p_ext: Vector2 = _titan_chassis.get_hull_half_extents()
	var e_ext: Vector2 = _enemy_titan.get_hull_half_extents()
	var p_edge: float = _diamond_edge_distance(dir, p_ext.x, p_ext.y)
	var e_edge: float = _diamond_edge_distance(dir, e_ext.x, e_ext.y)
	var surface_gap: float = dist - (p_edge + e_edge)

	if surface_gap <= _harpoon_range_gap:
		var visual_ring_radius: float = p_edge + _harpoon_range_gap
		_titan_chassis.set_harpoon_range_indicator(true, visual_ring_radius, _harpoon_ring_color)
		if not _fire_harpoons_button.visible:
			_fire_harpoons_button.text = "Fire Harpoons"
			_fire_harpoons_button.disabled = false
			_fire_harpoons_button.visible = true
	else:
		_titan_chassis.set_harpoon_range_indicator(false, 0.0, _harpoon_ring_color)
		_fire_harpoons_button.visible = false


func _tick_combat(delta: float) -> void:
	var bridge_ready: bool = _battle_active and _harpoon_bridge.is_bridge_ready() and _enemy_titan != null and is_instance_valid(_enemy_titan)

	if bridge_ready:
		_enemy_reinforce_timer -= delta * _sector_reinforce_mult
		if _enemy_reinforce_timer <= 0.0:
			_enemy_reinforce_timer = _enemy_reinforce_interval_sec
			if _enemy_units.size() < _max_active_enemies:
				var reinforce_type: String = "vanguard" if (_enemy_units.size() % 2 == 0) else "rifleman"
				_spawn_enemy_unit(reinforce_type, _enemy_units.size())

	var p_entry: Vector2 = _harpoon_bridge.get_player_bridge_entry_world() if bridge_ready else Vector2.ZERO
	var e_entry: Vector2 = _harpoon_bridge.get_enemy_bridge_entry_world() if bridge_ready else Vector2.ZERO
	var enemy_furnace_pos: Vector2 = _enemy_titan.get_furnace_world_pos() if bridge_ready else Vector2.ZERO
	var player_furnace_pos: Vector2 = _titan_chassis.get_furnace_world_pos()

	var enemy_furnace_cb: Callable = Callable(_enemy_titan, "take_furnace_damage") if bridge_ready else Callable()
	var player_furnace_cb: Callable = Callable(_titan_chassis, "take_furnace_damage")

	for unit in _player_units.duplicate():
		if not is_instance_valid(unit) or unit.is_dead:
			continue
		unit.tick_combat(
			delta,
			_enemy_units,
			_target_mode,
			bridge_ready,
			p_entry,
			e_entry,
			enemy_furnace_pos,
			enemy_furnace_cb,
			_combat_vfx
		)

	if not bridge_ready:
		return

	for enemy_unit in _enemy_units.duplicate():
		if not is_instance_valid(enemy_unit) or enemy_unit.is_dead:
			continue
		enemy_unit.tick_combat(
			delta,
			_player_units,
			CombatUnit.TargetMode.ATTACK_SQUAD,
			bridge_ready,
			p_entry,
			e_entry,
			player_furnace_pos,
			player_furnace_cb,
			_combat_vfx
		)


func _on_mute_button_pressed() -> void:
	var muted_now: bool = AudioManager.toggle_mute()
	_mute_button.set_muted_visual(muted_now)
	if not muted_now:
		AudioManager.play_sfx("ui_click")


func _on_summon_rival_pressed() -> void:
	if _battle_result_overlay.visible or _pause_overlay.visible:
		return
	AudioManager.play_sfx("ui_click")
	_spawn_rival_titan()


func _spawn_rival_titan() -> void:
	_rival_spawned = true
	_battle_active = false
	_clear_enemy_units()
	_combat_vfx.clear_all()

	_harpoon_bridge.reset_grapple()
	_titan_chassis.set_grappled(false)
	_titan_chassis.restore_furnace_hp()
	_titan_chassis.set_harpoon_range_indicator(false, 0.0, _harpoon_ring_color)
	_fire_harpoons_button.visible = false

	if _enemy_titan != null and is_instance_valid(_enemy_titan):
		_enemy_titan.queue_free()
		_enemy_titan = null

	var spawn_dir := Vector2(1.0, -0.22).normalized()
	if _titan_chassis.global_position.x > 500.0:
		spawn_dir = Vector2(-1.0, -0.22).normalized()

	var spawn_pos: Vector2 = _titan_chassis.global_position + spawn_dir * _patrol_spawn_distance
	_enemy_titan = EnemyTitan.new()
	_enemy_titan.global_position = spawn_pos
	_ysort_layer.add_child(_enemy_titan)
	_enemy_titan.setup(_enemy_config, _titan_chassis)
	_enemy_titan.set_furnace_max_hp(_enemy_furnace_max_hp)
	_enemy_titan.furnace_destroyed.connect(_on_enemy_furnace_destroyed)

	_summon_rival_button.text = "Reset Rival"
	_show_status_alert("Rival Titan approaching!")
	_on_crew_speech_event("rival_spotted")


func _on_fire_harpoons_pressed() -> void:
	if _enemy_titan == null or not is_instance_valid(_enemy_titan) or _pause_overlay.visible:
		return
	if _harpoon_bridge.state != HarpoonBridge.GrappleState.IDLE:
		return

	_save_checkpoint()
	_titan_chassis.set_grappled(true)
	_enemy_titan.lock_for_grapple()
	_harpoon_bridge.fire_harpoons(_titan_chassis, _enemy_titan)

	_fire_harpoons_button.text = "Firing..."
	_fire_harpoons_button.disabled = true


func _on_bridge_locked() -> void:
	_battle_active = true
	_enemy_reinforce_timer = _enemy_reinforce_interval_sec
	_fire_harpoons_button.text = "Harpoons Locked"
	_fire_harpoons_button.disabled = true

	for i in range(_initial_enemy_squad.size()):
		_spawn_enemy_unit(_initial_enemy_squad[i], i)

	_show_status_alert("Boarding Bridge locked — deploy squad!")


func _on_recruit_pressed(unit_type: String) -> void:
	if _battle_result_overlay.visible or _pause_overlay.visible:
		return

	var cfg_raw: Variant = _combat_units_cfg.get(unit_type, {})
	var cfg: Dictionary = cfg_raw if cfg_raw is Dictionary else {}
	var l_cost: int = maxi(0, int(cfg.get("lumber_cost", 10)))
	var p_cost: int = maxi(0, int(cfg.get("planks_cost", 0)))

	if not _titan_chassis.spend_resources(l_cost, p_cost):
		if p_cost > 0:
			_show_status_alert("Need %d Lumber, %d Planks" % [l_cost, p_cost])
		else:
			_show_status_alert("Need %d Lumber" % l_cost)
		return

	AudioManager.play_sfx("ui_click")

	var spawn_base: Vector2 = _titan_chassis.get_deck_center_world()
	if _harpoon_bridge.is_bridge_ready():
		spawn_base = _harpoon_bridge.get_player_bridge_entry_world()

	var idx: int = _player_units.size()
	var jitter := Vector2(randf_range(-42.0, 42.0), randf_range(-28.0, 28.0))
	if idx == 0:
		jitter = Vector2(-18.0, 0.0)

	var unit := CombatUnit.new()
	unit.global_position = spawn_base + jitter
	_combat_layer.add_child(unit)
	unit.setup(unit_type, CombatUnit.Team.PLAYER, cfg, _combat_colors)
	unit.died.connect(_on_combat_unit_died)
	_player_units.append(unit)


func _spawn_enemy_unit(unit_type: String, slot_index: int) -> void:
	if _enemy_titan == null or not is_instance_valid(_enemy_titan):
		return

	var cfg_raw: Variant = _combat_units_cfg.get(unit_type, {})
	var cfg: Dictionary = cfg_raw if cfg_raw is Dictionary else {}
	var furnace_pos: Vector2 = _enemy_titan.get_furnace_world_pos()
	var angle: float = float(slot_index) * 1.45 + 0.6
	var offset := Vector2(cos(angle) * 125.0, sin(angle) * 68.0)

	var unit := CombatUnit.new()
	unit.global_position = furnace_pos + offset
	_combat_layer.add_child(unit)
	unit.setup(unit_type, CombatUnit.Team.ENEMY, cfg, _combat_colors)
	unit.died.connect(_on_combat_unit_died)
	_enemy_units.append(unit)


func _on_combat_unit_died(unit: CombatUnit) -> void:
	_player_units.erase(unit)
	_enemy_units.erase(unit)
	if is_instance_valid(unit):
		unit.queue_free()


func _on_target_mode_toggled(toggled_on: bool) -> void:
	AudioManager.play_sfx("ui_click")
	if toggled_on:
		_target_mode = CombatUnit.TargetMode.FOCUS_FURNACE
		_target_mode_button.text = "Target: Heart Furnace"
	else:
		_target_mode = CombatUnit.TargetMode.ATTACK_SQUAD
		_target_mode_button.text = "Target: Enemy Squad"


func _update_squad_dock_labels() -> void:
	_vanguard_button.text = _format_recruit_label("vanguard", "Vanguard")
	_rifleman_button.text = _format_recruit_label("rifleman", "Rifleman")
	_breacher_button.text = _format_recruit_label("breacher", "Breacher")
	_target_mode_button.text = "Target: Enemy Squad"


func _format_recruit_label(unit_type: String, fallback_name: String) -> String:
	var cfg_raw: Variant = _combat_units_cfg.get(unit_type, {})
	var cfg: Dictionary = cfg_raw if cfg_raw is Dictionary else {}
	var label_name: String = str(cfg.get("display_name", fallback_name))
	var l_cost: int = maxi(0, int(cfg.get("lumber_cost", 10)))
	var p_cost: int = maxi(0, int(cfg.get("planks_cost", 0)))
	if p_cost > 0:
		return "%s\n%dL  %dP" % [label_name, l_cost, p_cost]
	return "%s\n%dL" % [label_name, l_cost]


func _on_enemy_furnace_destroyed() -> void:
	if _enemy_titan == null or _battle_result_overlay.visible:
		return
	_battle_active = false
	_last_result_was_victory = true
	AudioManager.play_sfx("victory_fanfare")

	_clear_all_combat_units()
	_combat_vfx.clear_all()
	_harpoon_bridge.reset_grapple()
	_titan_chassis.set_grappled(false)
	_titan_chassis.restore_furnace_hp()
	_fire_harpoons_button.visible = false
	_summon_rival_button.text = "Summon Rival"

	if _enemy_titan != null and is_instance_valid(_enemy_titan):
		_enemy_titan.queue_free()
		_enemy_titan = null

	_titan_chassis.award_salvage(_salvage_coal, _salvage_lumber, _salvage_planks)
	_save_checkpoint()

	_result_title_label.text = "VICTORY"
	_result_title_label.add_theme_color_override("font_color", Color("#C88A6B"))
	_result_body_label.text = "Enemy Heart Furnace destroyed!\nSalvage: +%d Coal   |   +%d Lumber   |   +%d Planks" % [
		int(round(_salvage_coal)),
		_salvage_lumber,
		_salvage_planks,
	]
	_result_action_button.text = "Claim Salvage & Continue"
	_battle_result_overlay.visible = true


func _on_player_furnace_destroyed() -> void:
	if not _battle_active:
		return
	_battle_active = false
	_last_result_was_victory = false
	AudioManager.play_sfx("defeat_chord")

	_result_title_label.text = "DEFEAT"
	_result_title_label.add_theme_color_override("font_color", Color("#C95A5A"))
	_result_body_label.text = "Your Heart Furnace was destroyed.\nReload your pre-battle checkpoint to try again."
	_result_action_button.text = "Restart from Checkpoint"
	_battle_result_overlay.visible = true


func _on_result_action_pressed() -> void:
	AudioManager.play_sfx("ui_click")
	_battle_result_overlay.visible = false
	if _last_result_was_victory:
		return

	_clear_all_combat_units()
	_combat_vfx.clear_all()
	_speech_bubbles.clear_all()
	_harpoon_bridge.reset_grapple()

	if _enemy_titan != null and is_instance_valid(_enemy_titan):
		_enemy_titan.queue_free()
		_enemy_titan = null

	_titan_chassis.set_grappled(false)
	_titan_chassis.restore_furnace_hp()
	_titan_chassis.position = _checkpoint_titan_pos
	_last_titan_pos = _titan_chassis.global_position
	_titan_chassis.restore_checkpoint_resources(_checkpoint_coal, _checkpoint_lumber, _checkpoint_planks)
	_destination_marker.hide_marker()

	_fire_harpoons_button.visible = false
	_summon_rival_button.text = "Summon Rival"
	_camera.focus_world_position(_deck_grid.get_grid_center_global(), false)
	_show_status_alert("Restored from Checkpoint")


func _save_checkpoint() -> void:
	_checkpoint_coal = _titan_chassis.coal
	_checkpoint_lumber = _titan_chassis.lumber
	_checkpoint_planks = _titan_chassis.planks
	_checkpoint_titan_pos = _titan_chassis.position


func _clear_enemy_units() -> void:
	for unit in _enemy_units:
		if is_instance_valid(unit):
			unit.queue_free()
	_enemy_units.clear()


func _clear_all_combat_units() -> void:
	for unit in _player_units:
		if is_instance_valid(unit):
			unit.queue_free()
	_player_units.clear()
	_clear_enemy_units()


static func _diamond_edge_distance(dir: Vector2, hw: float, hh: float) -> float:
	var denom: float = absf(dir.x) / maxf(1.0, hw) + absf(dir.y) / maxf(1.0, hh)
	if denom <= 0.0001:
		return hw
	return 1.0 / denom


func _clear_build_selection() -> void:
	_selected_build_id = ""
	_demolish_mode = false
	_build_sawmill_button.set_pressed_no_signal(false)
	_build_coop_button.set_pressed_no_signal(false)
	_build_kitchen_button.set_pressed_no_signal(false)
	_build_smeltery_button.set_pressed_no_signal(false)
	_build_autocannon_button.set_pressed_no_signal(false)
	_demolish_button.set_pressed_no_signal(false)
	_deck_grid.set_show_balance_spine(false)
	_deck_grid.clear_placement_preview()


func _on_build_drawer_toggled(toggled_on: bool) -> void:
	AudioManager.play_sfx("ui_click")
	_build_drawer_panel.visible = toggled_on
	if not toggled_on:
		_clear_build_selection()
	_update_build_button_labels()


func _on_build_option_toggled(building_id: String, toggled_on: bool) -> void:
	AudioManager.play_sfx("ui_click")
	if toggled_on:
		_selected_build_id = building_id
		_demolish_mode = false
		_build_sawmill_button.set_pressed_no_signal(building_id == "sawmill")
		_build_coop_button.set_pressed_no_signal(building_id == "poultry_coop")
		_build_kitchen_button.set_pressed_no_signal(building_id == "mess_kitchen")
		_build_smeltery_button.set_pressed_no_signal(building_id == "smeltery")
		_build_autocannon_button.set_pressed_no_signal(building_id == "autocannon")
		_demolish_button.set_pressed_no_signal(false)
		_deck_grid.set_show_balance_spine(true)
	elif _selected_build_id == building_id:
		_selected_build_id = ""
		_deck_grid.set_show_balance_spine(_demolish_mode)
		_deck_grid.clear_placement_preview()
	_update_build_button_labels()


func _on_demolish_toggled(toggled_on: bool) -> void:
	AudioManager.play_sfx("ui_click")
	_demolish_mode = toggled_on
	if _demolish_mode:
		_selected_build_id = ""
		_build_sawmill_button.set_pressed_no_signal(false)
		_build_coop_button.set_pressed_no_signal(false)
		_build_kitchen_button.set_pressed_no_signal(false)
		_build_smeltery_button.set_pressed_no_signal(false)
		_build_autocannon_button.set_pressed_no_signal(false)
		_deck_grid.clear_placement_preview()

	_deck_grid.set_show_balance_spine(not _selected_build_id.is_empty() or _demolish_mode)
	_update_build_button_labels()


func _format_build_button_label(building_id: String) -> String:
	var b_name: String = _titan_chassis.get_building_display_name(building_id)
	if _selected_build_id == building_id:
		return "Placing: %s" % b_name
	var parts: Array[String] = []
	var l_cost: int = _titan_chassis.get_building_lumber_cost(building_id)
	var p_cost: int = _titan_chassis.get_building_planks_cost(building_id)
	var o_cost: int = _titan_chassis.get_building_ore_cost(building_id)
	var s_cost: int = _titan_chassis.get_building_steel_cost(building_id)
	if l_cost > 0:
		parts.append("%dL" % l_cost)
	if p_cost > 0:
		parts.append("%dP" % p_cost)
	if o_cost > 0:
		parts.append("%dO" % o_cost)
	if s_cost > 0:
		parts.append("%dS" % s_cost)
	return "%s (%s)" % [b_name, " ".join(parts)]


func _update_build_button_labels() -> void:
	if _build_drawer_panel.visible:
		_build_drawer_toggle_button.text = "Build  ▼"
	else:
		_build_drawer_toggle_button.text = "Build  ▲"
	_build_sawmill_button.text = _format_build_button_label("sawmill")
	_build_coop_button.text = _format_build_button_label("poultry_coop")
	_build_kitchen_button.text = _format_build_button_label("mess_kitchen")
	_build_smeltery_button.text = _format_build_button_label("smeltery")
	_build_autocannon_button.text = _format_build_button_label("autocannon")
	_demolish_button.text = "Removing..." if _demolish_mode else "Remove Building"


func _on_camera_short_tap(screen_pos: Vector2) -> void:
	if _battle_result_overlay.visible or _pause_overlay.visible or _sector_gateway_overlay.visible:
		return

	var tapped_tile: Vector2i = _deck_grid.screen_to_grid(screen_pos)
	var on_deck: bool = _deck_grid.is_in_bounds(tapped_tile)

	if not _selected_build_id.is_empty():
		if not on_deck:
			_deck_grid.clear_placement_preview()
			return
		var footprint: Vector2i = _titan_chassis.get_building_footprint(_selected_build_id)
		var origin: Vector2i = _deck_grid.clamp_footprint_origin(tapped_tile, footprint)
		var result: Dictionary = _titan_chassis.try_place_building(_selected_build_id, origin)
		if bool(result.get("ok", false)):
			AudioManager.play_sfx("ui_click")
			_deck_grid.clear_placement_preview()
		else:
			_show_status_alert(str(result.get("reason", "Cannot build here")))
		return

	if _demolish_mode:
		if not on_deck:
			return
		var dem_res: Dictionary = _titan_chassis.try_demolish_at(tapped_tile)
		if bool(dem_res.get("ok", false)):
			AudioManager.play_sfx("ui_click")
			var b_name: String = str(dem_res.get("display_name", "Building"))
			var ref_parts: Array[String] = []
			if int(dem_res.get("refund_lumber", 0)) > 0:
				ref_parts.append("+%dL" % int(dem_res["refund_lumber"]))
			if int(dem_res.get("refund_planks", 0)) > 0:
				ref_parts.append("+%dP" % int(dem_res["refund_planks"]))
			if int(dem_res.get("refund_ore", 0)) > 0:
				ref_parts.append("+%dO" % int(dem_res["refund_ore"]))
			if int(dem_res.get("refund_steel", 0)) > 0:
				ref_parts.append("+%dS" % int(dem_res["refund_steel"]))
			if ref_parts.is_empty():
				_show_status_alert("%s removed" % b_name)
			else:
				_show_status_alert("%s removed (%s)" % [b_name, ", ".join(ref_parts)])
		else:
			_show_status_alert("No building on tile")
		return

	if on_deck:
		_deck_grid.select_tile_at_screen_pos(screen_pos)
		return

	_deck_grid.select_tile_at_screen_pos(screen_pos)
	var world_pos: Vector2 = get_viewport().get_canvas_transform().affine_inverse() * screen_pos
	var walk_target: Vector2 = _titan_chassis.clamp_walk_target(world_pos)

	if not _forest_ground.is_open_ground(walk_target, _titan_chassis.tree_clearance_px):
		return

	if _titan_chassis.command_walk_to(walk_target):
		_destination_marker.show_at(_titan_chassis.target_position)


func _on_camera_pointer_hover(screen_pos: Vector2) -> void:
	if _battle_result_overlay.visible or _pause_overlay.visible or _sector_gateway_overlay.visible:
		return

	if not _selected_build_id.is_empty():
		var tile: Vector2i = _deck_grid.screen_to_grid(screen_pos)
		if _deck_grid.is_in_bounds(tile):
			var footprint: Vector2i = _titan_chassis.get_building_footprint(_selected_build_id)
			var origin: Vector2i = _deck_grid.clamp_footprint_origin(tile, footprint)
			var place_check: Dictionary = _titan_chassis.can_place_building_at(_selected_build_id, origin)
			var is_valid: bool = (
				bool(place_check.get("ok", false))
				and _titan_chassis.can_afford_building(_selected_build_id)
			)
			_deck_grid.set_placement_preview(true, origin, footprint, is_valid)
		else:
			_deck_grid.clear_placement_preview()
		return

	_deck_grid.select_tile_at_screen_pos(screen_pos)


func _on_anchor_button_pressed() -> void:
	if _pause_overlay.visible or _battle_result_overlay.visible or _sector_gateway_overlay.visible:
		return
	if _titan_chassis.anchor_state == TitanChassis.AnchorState.RAISED:
		_titan_chassis.drop_anchor()
	elif _titan_chassis.anchor_state == TitanChassis.AnchorState.ANCHORED:
		_titan_chassis.raise_anchor()


func _on_anchor_state_changed(new_state: TitanChassis.AnchorState) -> void:
	match new_state:
		TitanChassis.AnchorState.RAISED:
			_anchor_button.text = "Drop Anchor"
			_anchor_button.disabled = false
		TitanChassis.AnchorState.DROPPING:
			_anchor_button.text = "Dropping..."
			_anchor_button.disabled = true
		TitanChassis.AnchorState.ANCHORED:
			_anchor_button.text = "Raise Anchor"
			_anchor_button.disabled = false
		TitanChassis.AnchorState.RECALLING:
			_anchor_button.text = "Recalling..."
			_anchor_button.disabled = true
		TitanChassis.AnchorState.RAISING:
			_anchor_button.text = "Raising..."
			_anchor_button.disabled = true


func _on_active_tile_changed(tile: Vector2i) -> void:
	if _deck_grid.is_in_bounds(tile):
		_tile_coord_label.text = "Tile: %d, %d" % [tile.x, tile.y]
	else:
		_tile_coord_label.text = "Tile: --"


func _on_coal_changed(current_coal: float, max_coal: float) -> void:
	_coal_bar.max_value = max_coal
	_coal_bar.value = current_coal
	_coal_value_label.text = "%d / %d" % [ceili(current_coal), int(round(max_coal))]


func _on_lumber_changed(total_lumber: int) -> void:
	_lumber_value_label.text = "%d" % total_lumber


func _on_planks_changed(total_planks: int) -> void:
	_planks_value_label.text = "%d" % total_planks


func _on_ore_changed(total_ore: int) -> void:
	_ore_value_label.text = "%d" % total_ore


func _on_steel_changed(total_steel: int) -> void:
	_steel_value_label.text = "%d" % total_steel


func _on_worker_promoted(slot_index: int, new_title: String) -> void:
	_show_status_alert("Worker #%d promoted to %s!" % [slot_index + 1, new_title])


func _on_crew_economy_changed(
	current_food: float,
	max_food_val: float,
	total_eggs: int,
	total_forage: int,
	current_morale: float,
	_max_morale_val: float
) -> void:
	var food_int: int = ceili(current_food)
	var max_food_int: int = int(round(max_food_val))
	_food_value_label.text = "%d / %d" % [food_int, max_food_int]
	_food_value_label.add_theme_color_override("font_color", Color("#C95A5A") if food_int <= 0 else Color("#F4EFE6"))
	_pantry_value_label.text = "Eggs %d  |  Forage %d" % [total_eggs, total_forage]

	var morale_pct: int = int(round(current_morale))
	_morale_value_label.text = "%d%%" % morale_pct
	if food_int <= 0 or morale_pct < 40:
		_morale_value_label.add_theme_color_override("font_color", Color("#C95A5A"))
	elif morale_pct >= int(round(_titan_chassis.high_morale_threshold)):
		_morale_value_label.add_theme_color_override("font_color", Color("#C88A6B"))
	else:
		_morale_value_label.add_theme_color_override("font_color", Color("#F4EFE6"))


func _on_crew_speech_event(event_key: String) -> void:
	var pool_raw: Variant = _speech_lines.get(event_key, [])
	if not (pool_raw is Array) or (pool_raw as Array).is_empty():
		return
	var pool: Array = pool_raw as Array
	var line: String = str(pool[randi() % pool.size()])
	var anchor_info: Dictionary = _titan_chassis.get_speech_anchor()
	var anchor_node: Node2D = anchor_info.get("node", _titan_chassis) as Node2D
	var anchor_offset: Vector2 = anchor_info.get("offset", Vector2(0.0, -88.0)) as Vector2
	_speech_bubbles.show_bubble(
		line,
		anchor_node,
		anchor_offset,
		_speech_duration_sec,
		event_key,
		_speech_cooldown_sec
	)


func _on_balance_changed(
	port_tons: float,
	starboard_tons: float,
	normalized_balance: float,
	penalty_ratio: float
) -> void:
	_port_weight_label.text = "PORT %dt" % int(round(port_tons))
	_starboard_weight_label.text = "%dt STBD" % int(round(starboard_tons))
	_balance_meter_bar.set_balance(normalized_balance)

	var penalty_pct: int = int(round(penalty_ratio * 100.0))
	if penalty_pct <= 0:
		_balance_status_label.text = "BALANCED"
		_balance_status_label.add_theme_color_override("font_color", Color("#F4EFE6"))
	elif normalized_balance < 0.0:
		_balance_status_label.text = "PORT HEAVY (-%d%% SPD)" % penalty_pct
		_balance_status_label.add_theme_color_override("font_color", Color("#C88A6B"))
	else:
		_balance_status_label.text = "STBD HEAVY (-%d%% SPD)" % penalty_pct
		_balance_status_label.add_theme_color_override("font_color", Color("#C88A6B"))


func _on_destination_reached() -> void:
	_destination_marker.hide_marker()


func _on_movement_halted() -> void:
	_destination_marker.hide_marker()


func _on_walk_blocked_anchored() -> void:
	_show_status_alert("Anchored — Raise Anchor to Move")


func _on_walk_blocked_grappled() -> void:
	_show_status_alert("Locked by Harpoons — Boarding Active")


func _on_area_cleared() -> void:
	_show_status_alert("Area cleared — raise anchor to march")


func _on_out_of_coal() -> void:
	_destination_marker.hide_marker()
	_show_status_alert("Out of Coal")


func _show_status_alert(message: String) -> void:
	if _alert_tween != null and _alert_tween.is_valid():
		_alert_tween.kill()

	_status_alert_label.text = message
	_status_alert_panel.modulate = Color(1.0, 1.0, 1.0, 1.0)
	_status_alert_panel.visible = true

	var hold_time: float = maxf(0.4, _titan_chassis.alert_duration_sec - 0.5)
	_alert_tween = create_tween()
	_alert_tween.tween_interval(hold_time)
	_alert_tween.tween_property(_status_alert_panel, "modulate:a", 0.0, 0.5)
	_alert_tween.tween_callback(func() -> void: _status_alert_panel.visible = false)


func _read_json_dict(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		push_warning("Main: missing config at %s, using defaults." % path)
		return {}

	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_warning("Main: unable to open %s, using defaults." % path)
		return {}

	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		return parsed as Dictionary

	push_warning("Main: invalid JSON in %s, using defaults." % path)
	return {}
