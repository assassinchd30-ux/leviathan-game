extends Node2D

const ENEMY_CONFIG_PATH: String = "res://data/enemy_titan_config.json"
const COMBAT_CONFIG_PATH: String = "res://data/combat_config.json"
const CREW_ECONOMY_CONFIG_PATH: String = "res://data/crew_economy_config.json"
const DIPLOMACY_CONFIG_PATH: String = "res://data/diplomacy_upgrades_config.json"
const STORY_CONFIG_PATH: String = "res://data/campaign_story_config.json"
const LOGISTICS_CONFIG_PATH: String = "res://data/logistics_housing_config.json"
const AI_DIRECTOR_CONFIG_PATH: String = "res://data/ai_director_config.json"
const MISSIONS_CONFIG_PATH: String = "res://data/campaign_missions_config.json"
const WEAPONS_CONFIG_PATH: String = "res://data/weapons.json"
const UNITS_CONFIG_PATH: String = "res://data/units.json"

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
@onready var _relics_value_label: Label = $HudLayer/SafeAreaMargin/TopLeftHud/TopRow2/RelicsPanel/RelicsVBox/RelicsValueLabel
@onready var _furnace_tier_label: Label = $HudLayer/SafeAreaMargin/TopLeftHud/TopRow2/FurnacePanel/FurnaceVBox/FurnaceTierLabel
@onready var _crew_cap_value_label: Label = $HudLayer/SafeAreaMargin/TopLeftHud/TopRow2/CrewCapPanel/CrewCapVBox/CrewCapValueLabel
@onready var _tile_coord_label: Label = $HudLayer/SafeAreaMargin/TopLeftHud/TopRow2/TileCoordPanel/TileCoordLabel
@onready var _status_alert_panel: PanelContainer = $HudLayer/SafeAreaMargin/TopLeftHud/StatusAlertPanel
@onready var _status_alert_label: Label = $HudLayer/SafeAreaMargin/TopLeftHud/StatusAlertPanel/StatusAlertLabel
@onready var _port_weight_label: Label = $HudLayer/SafeAreaMargin/TopCenterHud/BalancePanel/BalanceVBox/BalanceHeader/PortWeightLabel
@onready var _balance_status_label: Label = $HudLayer/SafeAreaMargin/TopCenterHud/BalancePanel/BalanceVBox/BalanceHeader/BalanceStatusLabel
@onready var _starboard_weight_label: Label = $HudLayer/SafeAreaMargin/TopCenterHud/BalancePanel/BalanceVBox/BalanceHeader/StarboardWeightLabel
@onready var _balance_meter_bar: BalanceMeterBar = $HudLayer/SafeAreaMargin/TopCenterHud/BalancePanel/BalanceVBox/BalanceMeterBar
@onready var _chapter_badge_label: Label = $HudLayer/SafeAreaMargin/TopCenterHud/TopCenterStatusRow/ChapterBadgePanel/ChapterBadgeLabel
@onready var _day_badge_label: Label = $HudLayer/SafeAreaMargin/TopCenterHud/TopCenterStatusRow/DayBadgePanel/DayBadgeLabel
@onready var _sector_banner_label: Label = $HudLayer/SafeAreaMargin/TopCenterHud/TopCenterStatusRow/SectorBannerPanel/SectorBannerLabel
@onready var _mission_tracker_panel: PanelContainer = $HudLayer/SafeAreaMargin/TopCenterHud/MissionTrackerPanel
@onready var _mission_tracker_label: Label = $HudLayer/SafeAreaMargin/TopCenterHud/MissionTrackerPanel/MissionTrackerLabel
@onready var _scout_alert_panel: PanelContainer = $HudLayer/SafeAreaMargin/TopCenterHud/ScoutAlertPanel
@onready var _scout_alert_label: Label = $HudLayer/SafeAreaMargin/TopCenterHud/ScoutAlertPanel/ScoutAlertLabel
@onready var _missions_button: Button = $HudLayer/SafeAreaMargin/TopRightHud/TopRightRow/MissionsButton
@onready var _market_button: Button = $HudLayer/SafeAreaMargin/TopRightHud/TopRightRow/MarketButton
@onready var _comms_toggle_button: Button = $HudLayer/SafeAreaMargin/TopRightHud/TopRightRow/CommsToggleButton
@onready var _radar_toggle_button: Button = $HudLayer/SafeAreaMargin/TopRightHud/TopRightRow/RadarToggleButton
@onready var _summon_rival_button: Button = $HudLayer/SafeAreaMargin/TopRightHud/TopRightRow/SummonRivalButton
@onready var _mute_button: SoundToggleButton = $HudLayer/SafeAreaMargin/TopRightHud/TopRightRow/MuteButton
@onready var _speed_toggle_button: Button = $HudLayer/SafeAreaMargin/TopRightHud/TopRightRow/SpeedToggleButton
@onready var _pause_button: PauseToggleButton = $HudLayer/SafeAreaMargin/TopRightHud/TopRightRow/PauseButton
@onready var _radar_drawer_panel: PanelContainer = $HudLayer/SafeAreaMargin/TopRightHud/RadarDrawerPanel
@onready var _radar_minimap: RadarMinimap = $HudLayer/SafeAreaMargin/TopRightHud/RadarDrawerPanel/RadarVBox/RadarMinimap
@onready var _build_drawer_panel: PanelContainer = $HudLayer/SafeAreaMargin/BottomLeftHud/BuildDrawerPanel
@onready var _build_sawmill_button: Button = $HudLayer/SafeAreaMargin/BottomLeftHud/BuildDrawerPanel/BuildDrawerGrid/BuildSawmillButton
@onready var _build_coop_button: Button = $HudLayer/SafeAreaMargin/BottomLeftHud/BuildDrawerPanel/BuildDrawerGrid/BuildCoopButton
@onready var _build_kitchen_button: Button = $HudLayer/SafeAreaMargin/BottomLeftHud/BuildDrawerPanel/BuildDrawerGrid/BuildKitchenButton
@onready var _build_smeltery_button: Button = $HudLayer/SafeAreaMargin/BottomLeftHud/BuildDrawerPanel/BuildDrawerGrid/BuildSmelteryButton
@onready var _build_armory_button: Button = $HudLayer/SafeAreaMargin/BottomLeftHud/BuildDrawerPanel/BuildDrawerGrid/BuildArmoryButton
@onready var _build_autocannon_button: Button = $HudLayer/SafeAreaMargin/BottomLeftHud/BuildDrawerPanel/BuildDrawerGrid/BuildAutocannonButton
@onready var _build_broadside_button: Button = $HudLayer/SafeAreaMargin/BottomLeftHud/BuildDrawerPanel/BuildDrawerGrid/BuildBroadsideButton
@onready var _build_quarters_button: Button = $HudLayer/SafeAreaMargin/BottomLeftHud/BuildDrawerPanel/BuildDrawerGrid/BuildQuartersButton
@onready var _build_granary_button: Button = $HudLayer/SafeAreaMargin/BottomLeftHud/BuildDrawerPanel/BuildDrawerGrid/BuildGranaryButton
@onready var _build_market_button: Button = $HudLayer/SafeAreaMargin/BottomLeftHud/BuildDrawerPanel/BuildDrawerGrid/BuildMarketButton
@onready var _build_wall_button: Button = $HudLayer/SafeAreaMargin/BottomLeftHud/BuildDrawerPanel/BuildDrawerGrid/BuildWallButton
@onready var _demolish_button: Button = $HudLayer/SafeAreaMargin/BottomLeftHud/BuildDrawerPanel/BuildDrawerGrid/DemolishButton
@onready var _floor1_button: Button = $HudLayer/SafeAreaMargin/BottomLeftHud/FloorSelectorRow/Floor1Button
@onready var _floor2_button: Button = $HudLayer/SafeAreaMargin/BottomLeftHud/FloorSelectorRow/Floor2Button
@onready var _floor3_button: Button = $HudLayer/SafeAreaMargin/BottomLeftHud/FloorSelectorRow/Floor3Button
@onready var _rotate_shape_button: Button = $HudLayer/SafeAreaMargin/BottomLeftHud/FloorSelectorRow/RotateShapeButton
@onready var _build_drawer_toggle_button: Button = $HudLayer/SafeAreaMargin/BottomLeftHud/BuildDrawerToggleButton
@onready var _squad_dock_panel: PanelContainer = $HudLayer/SafeAreaMargin/SquadDockPanel
@onready var _squad_title_label: Label = $HudLayer/SafeAreaMargin/SquadDockPanel/SquadVBox/SquadHeader/SquadTitleLabel
@onready var _induct_worker_button: Button = $HudLayer/SafeAreaMargin/SquadDockPanel/SquadVBox/SquadHeader/InductWorkerButton
@onready var _rally_order_button: Button = $HudLayer/SafeAreaMargin/SquadDockPanel/SquadVBox/SquadHeader/RallyOrderButton
@onready var _target_mode_button: Button = $HudLayer/SafeAreaMargin/SquadDockPanel/SquadVBox/SquadHeader/TargetModeButton
@onready var _vanguard_button: Button = $HudLayer/SafeAreaMargin/SquadDockPanel/SquadVBox/SquadButtons/VanguardButton
@onready var _bulwark_button: Button = $HudLayer/SafeAreaMargin/SquadDockPanel/SquadVBox/SquadButtons/BulwarkButton
@onready var _rifleman_button: Button = $HudLayer/SafeAreaMargin/SquadDockPanel/SquadVBox/SquadButtons/RiflemanButton
@onready var _breacher_button: Button = $HudLayer/SafeAreaMargin/SquadDockPanel/SquadVBox/SquadButtons/BreacherButton
@onready var _harpooner_button: Button = $HudLayer/SafeAreaMargin/SquadDockPanel/SquadVBox/SquadButtons/HarpoonerButton
@onready var _artisan_button: Button = $HudLayer/SafeAreaMargin/SquadDockPanel/SquadVBox/SquadButtons/ArtisanButton
@onready var _siege_ramp_button: Button = $HudLayer/SafeAreaMargin/BottomRightHud/SiegeRampButton
@onready var _hail_outpost_button: Button = $HudLayer/SafeAreaMargin/BottomRightHud/HailOutpostButton
@onready var _fire_harpoons_button: Button = $HudLayer/SafeAreaMargin/BottomRightHud/FireHarpoonsButton
@onready var _anchor_button: Button = $HudLayer/SafeAreaMargin/BottomRightHud/AnchorButton
@onready var _guide_advisor: GuideAdvisor = $HudLayer/SafeAreaMargin/GuideAdvisor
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
@onready var _pause_missions_button: Button = $HudLayer/PauseMenuOverlay/PauseCenter/PauseCard/PauseVBox/PauseTopActions/PauseMissionsButton
@onready var _save_tab_button: Button = $HudLayer/PauseMenuOverlay/PauseCenter/PauseCard/PauseVBox/PauseTabs/SaveTabButton
@onready var _load_tab_button: Button = $HudLayer/PauseMenuOverlay/PauseCenter/PauseCard/PauseVBox/PauseTabs/LoadTabButton
@onready var _pause_slots_vbox: VBoxContainer = $HudLayer/PauseMenuOverlay/PauseCenter/PauseCard/PauseVBox/PauseSlotsVBox
@onready var _pause_feedback_label: Label = $HudLayer/PauseMenuOverlay/PauseCenter/PauseCard/PauseVBox/PauseFeedbackLabel
@onready var _outpost_overlay: ColorRect = $HudLayer/OutpostModalOverlay
@onready var _outpost_title_label: Label = $HudLayer/OutpostModalOverlay/OutpostCenter/OutpostCard/OutpostVBox/OutpostHeader/OutpostHeaderLeft/OutpostTitleLabel
@onready var _outpost_desc_label: Label = $HudLayer/OutpostModalOverlay/OutpostCenter/OutpostCard/OutpostVBox/OutpostHeader/OutpostHeaderLeft/OutpostDescLabel
@onready var _outpost_close_button: Button = $HudLayer/OutpostModalOverlay/OutpostCenter/OutpostCard/OutpostVBox/OutpostHeader/OutpostCloseButton
@onready var _outpost_rep_badge_label: Label = $HudLayer/OutpostModalOverlay/OutpostCenter/OutpostCard/OutpostVBox/OutpostRepRow/OutpostRepBadgeLabel
@onready var _outpost_rep_bar: ProgressBar = $HudLayer/OutpostModalOverlay/OutpostCenter/OutpostCard/OutpostVBox/OutpostRepRow/OutpostRepBar
@onready var _outpost_tab_button: Button = $HudLayer/OutpostModalOverlay/OutpostCenter/OutpostCard/OutpostVBox/OutpostTabs/OutpostTabButton
@onready var _furnace_tab_button: Button = $HudLayer/OutpostModalOverlay/OutpostCenter/OutpostCard/OutpostVBox/OutpostTabs/FurnaceTabButton
@onready var _outpost_content_vbox: VBoxContainer = $HudLayer/OutpostModalOverlay/OutpostCenter/OutpostCard/OutpostVBox/OutpostContentVBox
@onready var _outpost_feedback_label: Label = $HudLayer/OutpostModalOverlay/OutpostCenter/OutpostCard/OutpostVBox/OutpostFeedbackLabel
@onready var _comms_overlay: CenterContainer = $HudLayer/CommsModalOverlay
@onready var _comms_card: PanelContainer = $HudLayer/CommsModalOverlay/CommsCard
@onready var _comms_officer_portrait: OfficerPortrait = $HudLayer/CommsModalOverlay/CommsCard/CommsVBox/CommsHeader/OfficerPortrait
@onready var _comms_officer_name_label: Label = $HudLayer/CommsModalOverlay/CommsCard/CommsVBox/CommsHeader/CommsHeaderText/CommsOfficerNameLabel
@onready var _comms_officer_role_label: Label = $HudLayer/CommsModalOverlay/CommsCard/CommsVBox/CommsHeader/CommsHeaderText/CommsOfficerRoleLabel
@onready var _comms_close_button: Button = $HudLayer/CommsModalOverlay/CommsCard/CommsVBox/CommsHeader/CommsCloseButton
@onready var _comms_dispatch_tab_button: Button = $HudLayer/CommsModalOverlay/CommsCard/CommsVBox/CommsTabs/CommsDispatchTabButton
@onready var _comms_log_tab_button: Button = $HudLayer/CommsModalOverlay/CommsCard/CommsVBox/CommsTabs/CommsLogTabButton
@onready var _comms_content_vbox: VBoxContainer = $HudLayer/CommsModalOverlay/CommsCard/CommsVBox/CommsScroll/CommsContentVBox
@onready var _comms_feedback_label: Label = $HudLayer/CommsModalOverlay/CommsCard/CommsVBox/CommsFeedbackLabel
@onready var _market_overlay: ColorRect = $HudLayer/MarketModalOverlay
@onready var _market_subtitle_label: Label = $HudLayer/MarketModalOverlay/MarketCenter/MarketCard/MarketVBox/MarketHeader/MarketHeaderLeft/MarketSubtitleLabel
@onready var _market_close_button: Button = $HudLayer/MarketModalOverlay/MarketCenter/MarketCard/MarketVBox/MarketHeader/MarketCloseButton
@onready var _market_content_vbox: VBoxContainer = $HudLayer/MarketModalOverlay/MarketCenter/MarketCard/MarketVBox/MarketScroll/MarketContentVBox
@onready var _market_feedback_label: Label = $HudLayer/MarketModalOverlay/MarketCenter/MarketCard/MarketVBox/MarketFeedbackLabel
@onready var _mission_select_overlay: ColorRect = $HudLayer/MissionSelectOverlay
@onready var _mission_close_button: Button = $HudLayer/MissionSelectOverlay/MissionCenter/MissionCard/MissionVBox/MissionHeader/MissionCloseButton
@onready var _mission_cards_vbox: VBoxContainer = $HudLayer/MissionSelectOverlay/MissionCenter/MissionCard/MissionVBox/MissionScroll/MissionCardsVBox
@onready var _mission_feedback_label: Label = $HudLayer/MissionSelectOverlay/MissionCenter/MissionCard/MissionVBox/MissionFeedbackLabel
@onready var _highlight_pulse_layer: HighlightPulseLayer = $HudLayer/HighlightPulseLayer

var _weapons_cfg: Dictionary = {}
var _units_master_cfg: Dictionary = {}
var _hit_stop_timer: float = 0.0
var _slowmo_timer: float = 0.0
var _slowmo_scale: float = 0.35
var _harpoon_yank_cooldown: float = 0.0
var _kill_streak_count: int = 0
var _kill_streak_timer: float = 0.0
var _kill_streak_dmg_bonus: float = 0.0
var _fps_accum: float = 0.0
var _fps_panel: PanelContainer = null
var _fps_label: Label = null
var _streak_panel: PanelContainer = null
var _streak_label: Label = null
var _ram_charge_button: Button = null
var _harpoon_yank_button: Button = null
var _quality_buttons: Dictionary = {}
var _fps_toggle_btn: Button = null
var _named_heroes: Array[Dictionary] = []
var _game_modes_cfg: Dictionary = {}
var _active_game_mode: String = "campaign"
var _in_main_menu: bool = false
var _main_menu_overlay: MainMenuOverlay = null
var _mode_badge_label: Label = null
var _survival_wave: int = 0
var _survival_score: int = 0
var _survival_kills: int = 0
var _survival_titans_defeated: int = 0
var _survival_timer: float = 16.0
var _survival_prep_active: bool = true
var _audio_master_slider: HSlider = null
var _audio_sfx_slider: HSlider = null
var _audio_music_slider: HSlider = null
var _pause_main_menu_button: Button = null
var _result_main_menu_button: Button = null

var _alert_tween: Tween = null
var _sim_speed: int = 1
var _missions_list: Array[Dictionary] = []
var _missions_by_id: Dictionary = {}
var _codex_cfg: Dictionary = {}
var _active_mission_id: String = "mission_1"
var _completed_missions: Dictionary = {}
var _reward_claimed_missions: Dictionary = {}
var _guide_step_index: int = 0
var _highlight_active: bool = false
var _mission_enemies_defeated: int = 0
var _mission_eval_accum: float = 0.0
var _selected_build_id: String = ""
var _build_rotation: int = 0
var _demolish_mode: bool = false
var _pause_tab_mode: String = "save"
var _outpost_tab_mode: String = "outpost"
var _comms_tab_mode: String = "dispatch"
var _gateway_prompt_dismissed: bool = false
var _sector_reinforce_mult: float = 1.0

var _market_commodities: Array[Dictionary] = []
var _market_rates: Dictionary = {}
var _market_refresh_interval: float = 35.0
var _market_refresh_timer: float = 35.0
var _market_min_mult: float = 0.75
var _market_max_mult: float = 1.35
var _market_sell_ratio: float = 0.78

var _director_config: Dictionary = {}
var _doctrines: Dictionary = {}
var _expedition_day: int = 1
var _day_duration_sec: float = 65.0
var _day_elapsed_sec: float = 0.0
var _scout_warning_lead_sec: float = 15.0
var _day_hp_scale: float = 0.22
var _day_armor_scale: float = 0.06
var _max_armor_reduction: float = 0.38
var _squad_bonus_interval: int = 2
var _max_bonus_squad: int = 3
var _unit_hp_scale: float = 0.12
var _unit_dmg_scale: float = 0.08
var _cf_range: float = 1750.0
var _cf_cooldown: float = 3.2
var _cf_base_dmg: int = 22
var _cf_dmg_per_day: int = 4
var _building_repair_sec: float = 12.0
var _defender_leash_px: float = 270.0

var _active_doctrine_id: String = ""
var _active_doctrine_name: String = ""
var _scout_warning_active: bool = false
var _scout_warning_timer: float = 0.0
var _scout_direction_label: String = "East"
var _scout_spawn_dir: Vector2 = Vector2(1.0, -0.22)
var _pending_doctrine_id: String = ""
var _scout_pulse_phase: float = 0.0

var _chapters: Array[Dictionary] = []
var _chapter_index: int = 0
var _next_chapter_unlocked: bool = false
var _conquered_fortresses: Dictionary = {}
var _claimed_fortress_loot: Dictionary = {}
var _unlocked_blueprints: Dictionary = {}
var _fortress_siege_active: bool = false
var _fortress_reinforce_timer: float = 10.0
var _sponson_tower_bonus_range: float = 280.0
var _sponson_blueprint_dmg_mult: float = 1.0
var _applied_furnace_bp_bonus: int = 0
var _pending_advance_chapter_from_result: bool = false
var _rally_order_mode: bool = false
var _has_rally_point: bool = false
var _rally_world_pos: Vector2 = Vector2.ZERO
var _focus_enemy_unit: CombatUnit = null
var _last_wall_paint_tile: Vector2i = Vector2i(-99, -99)

var _diplomacy_config: Dictionary = {}
var _rep_tiers: Array[Dictionary] = []
var _rep_min: int = -100
var _rep_max: int = 100
var _outpost_reputations: Dictionary = {}
var _raided_outposts: Dictionary = {}
var _escort_claimed_outposts: Dictionary = {}

var _story_config: Dictionary = {}
var _officers: Dictionary = {}
var _story_events_by_id: Dictionary = {}
var _sector_dispatch_ids: Dictionary = {}
var _endgame_twist_id: String = "heart_furnace_reckoning"
var _tribute_interval_sec: float = 25.0
var _tribute_timer: float = 25.0
var _tribute_rewards: Dictionary = {}
var _triggered_story_events: Dictionary = {}
var _resolved_story_events: Dictionary = {}
var _pending_story_event_ids: Array[String] = []
var _chosen_story_flags: Dictionary = {}
var _unlocked_ending: String = ""
var _expedition_loop: int = 1
var _radio_log: Array[Dictionary] = []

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
var _last_ysort_titan_y: float = INF
var _last_ysort_enemy_y: float = INF

var _checkpoint_coal: float = 100.0
var _checkpoint_lumber: int = 0
var _checkpoint_planks: int = 0
var _checkpoint_titan_pos: Vector2 = Vector2.ZERO

# Step 2 (leviathan2.md): Living world, Supply Posts, Auto-Defense Control Pill & Stronghold Enemy Lords
var _structures_master_cfg: Dictionary = {}
var _difficulty_master_cfg: Dictionary = {}
var _enemy_lord: EnemyLordController = null
var _supply_posts: Array[SupplyPost] = []
var _supply_post_place_mode: bool = false
var _selected_turret_bldg: DeckBuilding = null
var _roam_workers_button: Button = null
var _supply_post_button: Button = null
var _repair_parts_button: Button = null
var _turret_pill_panel: PanelContainer = null
var _turret_pill_title: Label = null
var _turret_prio_btn: Button = null
var _turret_upgrade_btn: Button = null
var _turret_repair_btn: Button = null
var _worker_combat_tick: float = 0.0

# Step 3 (leviathan2.md): Siege Engines, 4 Titan Archetypes, Sky-Drifters & 6-Tab Build Drawer
var _enemies_master_cfg: Dictionary = {}
var _siege_assault_mgr: SiegeAssaultManager = null
var _enemy_archetype_cycle: int = 0
var _active_build_category: String = "economy"
var _build_cat_tab_buttons: Dictionary = {}
var _build_cat_grid: GridContainer = null
var _sky_drifter_button: Button = null
var _quick_extract_button: Button = null
var _stomp_button: Button = null
var _heart_surge_button: Button = null

# Step 4 (leviathan2.md): 6-Biome Campaign, AI 1-10, Weather/Set Pieces, Heroes/Lyra Bond, Multi-Part Bosses & Arena
var _missions_master_cfg: Dictionary = {}
var _regions_master_cfg: Dictionary = {}
var _ai_master_cfg: Dictionary = {}
var _weather_master_cfg: Dictionary = {}
var _maps_master_cfg: Dictionary = {}
var _world_hazards: WorldHazardsController = null
var _weather_overlay: WeatherScreenOverlay = null
var _active_boss: BossWarlordTitan = null
var _boss_damage_tick: float = 0.0

var _campaign_mission_index: int = 1
var _current_ai_level: int = 1
var _current_stage_id: String = "easy"
var _active_template: String = "mystery"
var _active_twist: String = "none"
var _active_biome_id: String = "timber_forest"
var _active_faction_name: String = "Timber Wardens"
var _beaten_bosses: Dictionary = {}
var _unlocked_regions: Dictionary = { "timber_forest": true }
var _unlocked_regional_units: Array[String] = []
var _lyra_bond: int = 15
var _lyra_ability_cooldown: float = 0.0
var _sandbox_mode: bool = false
var _arena_difficulty_mult: float = 1.0
var _ruins_discovered_count: int = 0
var _pending_boss_mission: Dictionary = {}
var _pending_arena_boss_id: String = ""

var _step4_campaign_btn: Button = null
var _step4_weather_label: Label = null
var _step4_modal_overlay: ColorRect = null
var _step4_tab_body: VBoxContainer = null
var _step4_tab_buttons: Dictionary = {}
var _debrief_overlay: ColorRect = null
var _debrief_body_label: Label = null
var _boss_prompt_overlay: ColorRect = null
var _boss_prompt_label: Label = null
var _ruin_overlay: ColorRect = null
var _ruin_title_label: Label = null
var _ruin_text_label: Label = null
var _ruin_choices_box: VBoxContainer = null
var _loaded_data_packs: Array[Dictionary] = []

# Concept-Art Integrated HUD Overhaul references
var _hud_coal_lumber_lbl: Label = null
var _hud_coal_bar: ProgressBar = null
var _hud_ore_steel_lbl: Label = null
var _hud_food_morale_lbl: Label = null
var _hud_tier_lbl: Label = null
var _hud_tier_bar: ProgressBar = null
var _hud_tier_crest_lbl: Label = null
var _hud_load_lbl: Label = null
var _hud_raid_countdown_btn: Button = null
var _hud_unit_cards: Dictionary = {}
var _hud_refresh_accum: float = 0.0
var _furnace_redraw_accum: float = 0.0
var _deck_redraw_interval: float = 0.12
var _hud_tick_interval: float = 0.1
var _hud_tick_accum: float = 0.0


func _ready() -> void:
	_load_enemy_config()
	_load_combat_config()
	_load_crew_economy_config()
	_load_diplomacy_config()
	_load_story_config()
	_load_market_config()
	_load_director_config()
	_load_campaign_chapters_config()
	_load_missions_config()
	_structures_master_cfg = _read_json_dict("res://data/structures.json")
	_difficulty_master_cfg = _read_json_dict("res://data/difficulty.json")
	_enemies_master_cfg = _read_json_dict("res://data/enemies.json")
	_missions_master_cfg = _read_json_dict("res://data/missions.json")
	_regions_master_cfg = _read_json_dict("res://data/regions.json")
	_ai_master_cfg = _read_json_dict("res://data/ai.json")
	_weather_master_cfg = _read_json_dict("res://data/weather.json")
	_maps_master_cfg = _read_json_dict("res://data/maps.json")
	_loaded_data_packs = DataPackLoader.load_and_merge_packs(_missions_master_cfg, _difficulty_master_cfg, _regions_master_cfg)

	_background.color = _deck_grid.background_color
	_tile_coord_label.add_theme_color_override("font_color", _deck_grid.label_text_color)
	_safe_area_margin.set_base_padding(_deck_grid.safe_area_padding)

	var sec_cfg: Dictionary = _forest_ground.load_sector(_forest_ground.current_sector_index, _ysort_layer)
	_bind_active_fortress()
	_titan_chassis.mount_deck(_deck_grid, _deck_buildings)
	_titan_chassis.set_worker_container(_ysort_layer)
	_titan_chassis.set_forest_ground(_forest_ground)
	_titan_chassis.set_worker_dropoff_provider(Callable(self, "_get_worker_dropoff_world"))
	if not _titan_chassis.worker_killed_in_field.is_connected(_on_player_worker_killed):
		_titan_chassis.worker_killed_in_field.connect(_on_player_worker_killed)
	_titan_chassis.apply_furnace_tier(_titan_chassis.furnace_tier, false)
	_titan_chassis.ore = _forest_ground.starting_ore
	_apply_sector_config(sec_cfg, true)
	_update_chapter_badge()
	_harpoon_bridge.configure(_enemy_config)
	_last_titan_pos = _titan_chassis.global_position
	_sync_ysort_depth_bands(true)
	_save_checkpoint()

	var rad_cfg: Dictionary = _forest_ground.get_radar_config()
	var rad_bounds_raw: Variant = rad_cfg.get("world_bounds", {})
	var rad_bounds: Dictionary = rad_bounds_raw if rad_bounds_raw is Dictionary else {}
	var rad_refresh: float = float(rad_cfg.get("refresh_interval_sec", 0.1))
	_radar_minimap.configure(rad_bounds, rad_refresh, Callable(self, "_build_radar_snapshot"))

	_camera.focus_world_position(_deck_grid.get_grid_center_global(), true)
	_camera.register_ui_blocker(_anchor_button)
	_camera.register_ui_blocker(_siege_ramp_button)
	_camera.register_ui_blocker(_hail_outpost_button)
	_camera.register_ui_blocker(_fire_harpoons_button)
	_camera.register_ui_blocker(_missions_button)
	_camera.register_ui_blocker(_market_button)
	_camera.register_ui_blocker(_comms_toggle_button)
	_camera.register_ui_blocker(_comms_card)
	_camera.register_ui_blocker(_radar_toggle_button)
	_camera.register_ui_blocker(_radar_drawer_panel)
	_camera.register_ui_blocker(_summon_rival_button)
	_camera.register_ui_blocker(_mute_button)
	_camera.register_ui_blocker(_speed_toggle_button)
	_camera.register_ui_blocker(_pause_button)
	_camera.register_ui_blocker(_build_drawer_toggle_button)
	_camera.register_ui_blocker(_build_drawer_panel)
	_camera.register_ui_blocker(_floor1_button)
	_camera.register_ui_blocker(_floor2_button)
	_camera.register_ui_blocker(_floor3_button)
	_camera.register_ui_blocker(_rotate_shape_button)
	_camera.register_ui_blocker(_squad_dock_panel)
	_camera.register_ui_blocker(_battle_result_overlay)
	_camera.register_ui_blocker(_sector_gateway_overlay)
	_camera.register_ui_blocker(_pause_overlay)
	_camera.register_ui_blocker(_outpost_overlay)
	_camera.register_ui_blocker(_market_overlay)
	_camera.register_ui_blocker(_mission_select_overlay)
	for guide_ctrl in _guide_advisor.get_interactive_controls():
		_camera.register_ui_blocker(guide_ctrl)
	_camera.short_tap.connect(_on_camera_short_tap)
	_camera.pointer_hover.connect(_on_camera_pointer_hover)
	_camera.drag_paint.connect(_on_camera_drag_paint)

	_deck_grid.active_tile_changed.connect(_on_active_tile_changed)
	_titan_chassis.coal_changed.connect(_on_coal_changed)
	_titan_chassis.lumber_changed.connect(_on_lumber_changed)
	_titan_chassis.planks_changed.connect(_on_planks_changed)
	_titan_chassis.ore_changed.connect(_on_ore_changed)
	_titan_chassis.steel_changed.connect(_on_steel_changed)
	_titan_chassis.relics_changed.connect(_on_relics_changed)
	_titan_chassis.furnace_upgraded.connect(_on_furnace_upgraded)
	_titan_chassis.deck_floors_changed.connect(_on_deck_floors_changed)
	_titan_chassis.logistics_changed.connect(_on_logistics_changed)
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
	_siege_ramp_button.pressed.connect(_on_siege_ramp_pressed)
	_hail_outpost_button.pressed.connect(_on_hail_outpost_pressed)
	_fire_harpoons_button.pressed.connect(_on_fire_harpoons_pressed)
	_missions_button.pressed.connect(_on_missions_button_pressed)
	_pause_missions_button.pressed.connect(_on_pause_missions_pressed)
	_mission_close_button.pressed.connect(_close_mission_select_modal)
	_guide_advisor.highlight_toggled.connect(_on_guide_highlight_toggled)
	_guide_advisor.open_missions_requested.connect(_on_missions_button_pressed)
	_guide_advisor.open_core_upgrade_requested.connect(_on_guide_core_upgrade_requested)
	_market_button.pressed.connect(_on_market_button_pressed)
	_market_close_button.pressed.connect(_close_market_modal)
	_comms_toggle_button.toggled.connect(_on_comms_toggled)
	_comms_close_button.pressed.connect(_close_comms_modal)
	_comms_dispatch_tab_button.pressed.connect(func() -> void: _set_comms_tab("dispatch"))
	_comms_log_tab_button.pressed.connect(func() -> void: _set_comms_tab("log"))
	_radar_toggle_button.toggled.connect(_on_radar_toggled)
	_summon_rival_button.pressed.connect(_on_summon_rival_pressed)
	_mute_button.pressed.connect(_on_mute_button_pressed)
	_speed_toggle_button.toggled.connect(_on_speed_toggled)
	_pause_button.pressed.connect(_on_pause_button_pressed)
	_resume_button.pressed.connect(_on_resume_pressed)
	_quick_save_button.pressed.connect(_on_quick_save_pressed)
	_save_tab_button.pressed.connect(func() -> void: _set_pause_tab("save"))
	_load_tab_button.pressed.connect(func() -> void: _set_pause_tab("load"))
	_outpost_close_button.pressed.connect(_close_outpost_modal)
	_outpost_tab_button.pressed.connect(func() -> void: _set_outpost_tab("outpost"))
	_furnace_tab_button.pressed.connect(func() -> void: _set_outpost_tab("furnace"))
	_build_drawer_toggle_button.toggled.connect(_on_build_drawer_toggled)
	_build_sawmill_button.toggled.connect(func(on: bool) -> void: _on_build_option_toggled("sawmill", on))
	_build_coop_button.toggled.connect(func(on: bool) -> void: _on_build_option_toggled("poultry_coop", on))
	_build_kitchen_button.toggled.connect(func(on: bool) -> void: _on_build_option_toggled("mess_kitchen", on))
	_build_smeltery_button.toggled.connect(func(on: bool) -> void: _on_build_option_toggled("smeltery", on))
	_build_armory_button.toggled.connect(func(on: bool) -> void: _on_build_option_toggled("heavy_armory", on))
	_build_autocannon_button.toggled.connect(func(on: bool) -> void: _on_build_option_toggled("autocannon", on))
	_build_broadside_button.toggled.connect(func(on: bool) -> void: _on_build_option_toggled("broadside_cannon", on))
	_build_quarters_button.toggled.connect(func(on: bool) -> void: _on_build_option_toggled("crew_quarters", on))
	_build_granary_button.toggled.connect(func(on: bool) -> void: _on_build_option_toggled("granary_stockpile", on))
	_build_market_button.toggled.connect(func(on: bool) -> void: _on_build_option_toggled("deck_marketplace", on))
	_build_wall_button.toggled.connect(func(on: bool) -> void: _on_build_option_toggled("obsidian_wall", on))
	_demolish_button.toggled.connect(_on_demolish_toggled)
	_floor1_button.pressed.connect(func() -> void: _on_floor_button_pressed(0))
	_floor2_button.pressed.connect(func() -> void: _on_floor_button_pressed(1))
	_floor3_button.pressed.connect(func() -> void: _on_floor_button_pressed(2))
	_rotate_shape_button.pressed.connect(_on_rotate_shape_pressed)
	_induct_worker_button.pressed.connect(_on_induct_worker_pressed)
	_rally_order_button.toggled.connect(_on_rally_order_toggled)
	_target_mode_button.toggled.connect(_on_target_mode_toggled)
	_vanguard_button.pressed.connect(func() -> void: _on_recruit_pressed("vanguard"))
	_bulwark_button.pressed.connect(func() -> void: _on_recruit_pressed("bulwark"))
	_rifleman_button.pressed.connect(func() -> void: _on_recruit_pressed("rifleman"))
	_breacher_button.pressed.connect(func() -> void: _on_recruit_pressed("breacher"))
	_harpooner_button.pressed.connect(func() -> void: _on_recruit_pressed("harpooner"))
	_artisan_button.pressed.connect(_on_recruit_artisan_pressed)
	_result_action_button.pressed.connect(_on_result_action_pressed)
	_stay_sector_button.pressed.connect(_on_stay_sector_pressed)
	_advance_sector_button.pressed.connect(_on_advance_sector_pressed)

	_mute_button.set_muted_visual(AudioManager.is_muted)
	_weapons_cfg = _read_json_dict(WEAPONS_CONFIG_PATH)
	_units_master_cfg = _read_json_dict(UNITS_CONFIG_PATH)
	_titan_chassis.footstep_landed.connect(_on_titan_footstep_landed)
	_titan_chassis.weapon_operator_changed.connect(_on_weapon_operator_changed)
	_titan_chassis.terrain_impact.connect(_on_titan_terrain_impact)
	_titan_chassis.terrain_blocked.connect(_on_titan_terrain_blocked)
	process_mode = Node.PROCESS_MODE_ALWAYS
	_game_modes_cfg = _read_json_dict("res://data/game_modes.json")
	var saved_aud: Dictionary = SaveManager.get_audio_settings()
	AudioManager.set_master_volume(float(saved_aud.get("master_volume", 1.0)))
	AudioManager.set_sfx_volume(float(saved_aud.get("sfx_volume", 0.95)))
	AudioManager.set_music_ambient_volume(float(saved_aud.get("music_ambient_volume", 0.72)))
	if not SaveManager.quality_changed.is_connected(_on_quality_changed):
		SaveManager.quality_changed.connect(_on_quality_changed)
	_setup_step1_hud()
	_apply_quality_profile(SaveManager.get_quality_profile())
	_apply_sim_speed()
	if _guide_advisor != null and is_instance_valid(_guide_advisor):
		_guide_advisor.configure_codex(_codex_cfg)
	if _highlight_pulse_layer != null and is_instance_valid(_highlight_pulse_layer):
		_highlight_pulse_layer.clear_target()
	_status_alert_panel.visible = false
	_scout_alert_panel.visible = false
	_hail_outpost_button.visible = false
	_fire_harpoons_button.visible = false
	_build_drawer_panel.visible = false
	_rotate_shape_button.visible = false
	_radar_drawer_panel.visible = false
	_battle_result_overlay.visible = false
	_sector_gateway_overlay.visible = false
	_pause_overlay.visible = false
	_outpost_overlay.visible = false
	_comms_overlay.visible = false
	_market_overlay.visible = false
	_mission_select_overlay.visible = false
	_pause_feedback_label.text = ""
	_outpost_feedback_label.text = ""
	_comms_feedback_label.text = ""
	_market_feedback_label.text = ""
	_mission_feedback_label.text = ""
	_update_build_button_labels()
	_refresh_floor_selector()
	_update_squad_dock_labels()
	_update_logistics_hud()
	_update_day_badge()
	_on_active_tile_changed(_deck_grid.active_tile)
	_on_coal_changed(_titan_chassis.coal, _titan_chassis.max_coal)
	_on_lumber_changed(_titan_chassis.lumber)
	_on_planks_changed(_titan_chassis.planks)
	_on_ore_changed(_titan_chassis.ore)
	_on_steel_changed(_titan_chassis.steel)
	_on_relics_changed(_titan_chassis.relics)
	_update_furnace_tier_badge()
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
	_update_outpost_proximity()
	_trigger_sector_dispatch(_forest_ground.current_sector_index)
	_update_comms_button_badge()
	_evaluate_mission_progress(true)
	_setup_step2_living_world()
	_setup_step3_sieges_and_drawer()
	_setup_step4_campaign_and_bosses()
	_apply_concept_art_hud_overhaul()
	_setup_main_menu_and_mode_ui()
	_enter_main_menu()


func _exit_tree() -> void:
	Engine.time_scale = 1.0


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		Engine.time_scale = 1.0
		if not _in_main_menu and _active_game_mode == "campaign" and _titan_chassis != null and is_instance_valid(_titan_chassis):
			SaveManager.save_slot(SaveManager.autosave_id, _serialize_game_state())
	elif what == NOTIFICATION_APPLICATION_RESUMED:
		_apply_sim_speed()
	elif what == NOTIFICATION_CRASH:
		Engine.time_scale = 1.0
		SaveManager.log_error("Main", "NOTIFICATION_CRASH received during mission=%s sector=%d" % [_active_mission_id, _forest_ground.current_sector_index if _forest_ground != null and is_instance_valid(_forest_ground) else -1])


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


func _load_diplomacy_config() -> void:
	_diplomacy_config = _read_json_dict(DIPLOMACY_CONFIG_PATH)
	_rep_min = int(_diplomacy_config.get("reputation_min", -100))
	_rep_max = int(_diplomacy_config.get("reputation_max", 100))

	_rep_tiers.clear()
	var tiers_raw: Variant = _diplomacy_config.get("reputation_tiers", [])
	if tiers_raw is Array:
		for item in tiers_raw as Array:
			if item is Dictionary:
				_rep_tiers.append((item as Dictionary).duplicate(true))
	if _rep_tiers.is_empty():
		_rep_tiers = [
			{ "id": "hostile", "name": "Hostile", "min_rep": -100, "max_rep": -20, "price_multiplier": 1.35, "can_trade": false, "escort_unlocked": false, "color": "#C95A5A" },
			{ "id": "wary", "name": "Wary", "min_rep": -19, "max_rep": 19, "price_multiplier": 1.15, "can_trade": true, "escort_unlocked": false, "color": "#D99B66" },
			{ "id": "neutral", "name": "Neutral", "min_rep": 20, "max_rep": 59, "price_multiplier": 1.0, "can_trade": true, "escort_unlocked": false, "color": "#F4EFE6" },
			{ "id": "allied", "name": "Allied", "min_rep": 60, "max_rep": 100, "price_multiplier": 0.75, "can_trade": true, "escort_unlocked": true, "color": "#C88A6B" },
		]

	_outpost_reputations.clear()
	var outposts_raw: Variant = _diplomacy_config.get("outposts", [])
	if outposts_raw is Array:
		for o_item in outposts_raw as Array:
			if o_item is Dictionary:
				var o_dict: Dictionary = o_item as Dictionary
				var o_id: String = str(o_dict.get("id", ""))
				if not o_id.is_empty():
					_outpost_reputations[o_id] = clampi(int(o_dict.get("starting_reputation", 0)), _rep_min, _rep_max)


func _get_outpost_reputation(outpost_id: String, fallback_rep: int = 0) -> int:
	if _outpost_reputations.has(outpost_id):
		return clampi(int(_outpost_reputations[outpost_id]), _rep_min, _rep_max)
	return clampi(fallback_rep, _rep_min, _rep_max)


func _set_outpost_reputation(outpost_id: String, new_rep: int) -> void:
	if outpost_id.is_empty():
		return
	_outpost_reputations[outpost_id] = clampi(new_rep, _rep_min, _rep_max)
	_update_outpost_proximity()


func _resolve_reputation_tier(rep_value: int) -> Dictionary:
	for tier in _rep_tiers:
		var lo: int = int(tier.get("min_rep", -100))
		var hi: int = int(tier.get("max_rep", 100))
		if rep_value >= lo and rep_value <= hi:
			return tier
	return _rep_tiers[0]


func _is_outpost_raided(outpost_id: String) -> bool:
	return _raided_outposts.has(outpost_id)


func _is_outpost_escort_claimed(outpost_id: String) -> bool:
	return _escort_claimed_outposts.has(outpost_id)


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
	var outpost: CulturalOutpost = _forest_ground.get_active_outpost()
	var outpost_active: bool = outpost != null
	var fortress: EnemyFortress = _forest_ground.get_active_fortress()
	var fortress_active: bool = fortress != null
	var enemy_active: bool = _enemy_titan != null and is_instance_valid(_enemy_titan) and not _enemy_titan.is_stealthed
	var enemy_heading: Vector2 = Vector2.ZERO
	if enemy_active and not _titan_chassis.is_grappled:
		var diff: Vector2 = _titan_chassis.global_position - _enemy_titan.global_position
		if diff.length_squared() > 1.0:
			enemy_heading = diff.normalized()

	var p_positions: Array[Vector2] = []
	for pu in _player_units:
		if is_instance_valid(pu) and not pu.is_dead:
			p_positions.append(pu.global_position)

	var e_positions: Array[Vector2] = []
	for eu in _enemy_units:
		if is_instance_valid(eu) and not eu.is_dead:
			e_positions.append(eu.global_position)

	var sp_positions: Array[Vector2] = []
	for sp in _supply_posts:
		if is_instance_valid(sp) and not sp.is_destroyed:
			sp_positions.append(sp.global_position)

	var pw_positions: Array[Vector2] = []
	for pw in _titan_chassis.get_active_workers():
		pw_positions.append(pw.global_position)

	var ew_positions: Array[Vector2] = []
	var lord_power: int = 0
	var lord_army: int = 0
	if _enemy_lord != null and is_instance_valid(_enemy_lord):
		for ew in _enemy_lord.get_active_enemy_workers():
			ew_positions.append(ew.global_position)
		lord_power = _enemy_lord.get_strength_power()
		lord_army = _enemy_lord.get_visible_army_count()

	var enemy_power: int = lord_power + e_positions.size() * 18
	if enemy_active:
		enemy_power += _enemy_titan.get_strength_power()
	var enemy_army: int = lord_army + e_positions.size()
	var player_power: int = _titan_chassis.get_strength_power(p_positions.size())

	return {
		"titan_pos": _titan_chassis.global_position,
		"titan_anchored": _titan_chassis.anchor_state == TitanChassis.AnchorState.ANCHORED,
		"gateway_pos": _forest_ground.get_gateway_world_pos(),
		"has_next_sector": _forest_ground.has_next_sector() or _can_advance_campaign_chapter(),
		"enemy_active": enemy_active,
		"enemy_pos": _enemy_titan.global_position if enemy_active else Vector2.ZERO,
		"enemy_heading": enemy_heading,
		"outpost_active": outpost_active,
		"outpost_pos": outpost.global_position if outpost_active else Vector2.ZERO,
		"outpost_color": outpost.accent_color if outpost_active else Color("#C88A6B"),
		"outpost_raided": _is_outpost_raided(outpost.outpost_id) if outpost_active else false,
		"fortress_active": fortress_active,
		"fortress_pos": fortress.global_position if fortress_active else Vector2.ZERO,
		"fortress_destroyed": fortress.is_destroyed if fortress_active else false,
		"fortress_siege_active": _fortress_siege_active and fortress_active and not fortress.is_destroyed,
		"scout_warning_active": _scout_warning_active,
		"scout_spawn_dir": _scout_spawn_dir,
		"rally_active": _has_rally_point,
		"rally_pos": _rally_world_pos,
		"player_units": p_positions,
		"enemy_units": e_positions,
		"supply_posts": sp_positions,
		"player_workers": pw_positions,
		"enemy_workers": ew_positions,
		"player_power": player_power,
		"player_army_count": p_positions.size(),
		"enemy_power": enemy_power,
		"enemy_army_count": enemy_army,
		"nodes": _forest_ground.get_radar_nodes(),
	}


func _on_radar_toggled(toggled_on: bool) -> void:
	AudioManager.play_sfx("ui_click")
	_radar_drawer_panel.visible = toggled_on
	_radar_toggle_button.text = "Radar  ▲" if toggled_on else "Radar  ▼"
	_radar_minimap.set_active(toggled_on)


func _update_outpost_proximity() -> void:
	var outpost: CulturalOutpost = _forest_ground.get_active_outpost()
	if outpost == null:
		_hail_outpost_button.visible = false
		return

	var o_cfg: Dictionary = _forest_ground.get_active_outpost_config()
	var o_id: String = outpost.outpost_id
	var rep: int = _get_outpost_reputation(o_id, int(o_cfg.get("starting_reputation", 0)))
	var tier: Dictionary = _resolve_reputation_tier(rep)
	var raided: bool = _is_outpost_raided(o_id)
	var in_range: bool = outpost.is_world_pos_in_hail_range(_titan_chassis.global_position) and not _titan_chassis.is_grappled

	outpost.set_status(
		str(tier.get("name", "Neutral")),
		Color(str(tier.get("color", "#F4EFE6"))),
		raided,
		in_range
	)

	_hail_outpost_button.visible = in_range
	if in_range:
		if _titan_chassis.anchor_state == TitanChassis.AnchorState.ANCHORED:
			_hail_outpost_button.text = "Hail Outpost"
		else:
			_hail_outpost_button.text = "Anchor to Hail"


func _on_hail_outpost_pressed() -> void:
	if _pause_overlay.visible or _battle_result_overlay.visible or _sector_gateway_overlay.visible or _outpost_overlay.visible:
		return
	var outpost: CulturalOutpost = _forest_ground.get_active_outpost()
	if outpost == null or not outpost.is_world_pos_in_hail_range(_titan_chassis.global_position):
		return
	AudioManager.play_sfx("ui_click")
	if _titan_chassis.anchor_state != TitanChassis.AnchorState.ANCHORED:
		_show_status_alert("Drop Anchor near the outpost to hail!")
		return
	_open_outpost_modal("outpost")


func _open_outpost_modal(tab_mode: String = "outpost") -> void:
	_comms_overlay.visible = false
	_comms_toggle_button.set_pressed_no_signal(false)
	get_tree().paused = true
	_apply_sim_speed()
	if _highlight_pulse_layer != null and is_instance_valid(_highlight_pulse_layer):
		_highlight_pulse_layer.clear_target()
	_outpost_feedback_label.text = ""
	_outpost_overlay.visible = true
	_set_outpost_tab(tab_mode)


func _close_outpost_modal() -> void:
	AudioManager.play_sfx("ui_click")
	_outpost_overlay.visible = false
	get_tree().paused = false
	_apply_sim_speed()
	_update_outpost_proximity()
	_refresh_highlight_target()


func _set_outpost_tab(mode: String) -> void:
	_outpost_tab_mode = mode
	_outpost_tab_button.set_pressed_no_signal(mode == "outpost")
	_furnace_tab_button.set_pressed_no_signal(mode == "furnace")
	_refresh_outpost_modal()


func _refresh_outpost_modal() -> void:
	var o_cfg: Dictionary = _forest_ground.get_active_outpost_config()
	var o_id: String = str(o_cfg.get("id", ""))
	var o_name: String = str(o_cfg.get("name", "Rival Culture Outpost"))
	var o_desc: String = str(o_cfg.get("description", ""))
	var rep: int = _get_outpost_reputation(o_id, int(o_cfg.get("starting_reputation", 0)))
	var tier: Dictionary = _resolve_reputation_tier(rep)
	var tier_name: String = str(tier.get("name", "Neutral"))
	var tier_color: Color = Color(str(tier.get("color", "#F4EFE6")))
	var price_mult: float = float(tier.get("price_multiplier", 1.0))
	var can_trade: bool = bool(tier.get("can_trade", true))
	var escort_unlocked: bool = bool(tier.get("escort_unlocked", false))
	var raided: bool = _is_outpost_raided(o_id)

	_outpost_title_label.text = o_name.to_upper()
	_outpost_desc_label.text = o_desc
	var rate_note: String = "RAIDED" if raided else (
		"TRADE LOCKED" if not can_trade else (
			"-25% ALLIED DISCOUNT" if price_mult < 0.9 else (
				"+15% WARY MARKUP" if price_mult > 1.05 else "STANDARD RATES"
			)
		)
	)
	_outpost_rep_badge_label.text = "STANDING: %s (%d)  •  %s" % [tier_name.to_upper(), rep, rate_note]
	_outpost_rep_badge_label.add_theme_color_override("font_color", Color("#C95A5A") if raided else tier_color)
	_outpost_rep_bar.min_value = float(_rep_min)
	_outpost_rep_bar.max_value = float(_rep_max)
	_outpost_rep_bar.value = float(rep)
	_furnace_tab_button.text = "Heart Furnace Upgrades (Tier %d)" % _titan_chassis.furnace_tier

	for child in _outpost_content_vbox.get_children():
		child.queue_free()

	if _outpost_tab_mode == "furnace":
		_populate_furnace_tab()
	else:
		_populate_outpost_tab(o_cfg, o_id, price_mult, can_trade, escort_unlocked, raided)


func _populate_outpost_tab(
	o_cfg: Dictionary,
	o_id: String,
	price_mult: float,
	can_trade: bool,
	escort_unlocked: bool,
	raided: bool
) -> void:
	if raided:
		var raided_card: PanelContainer = _make_modal_row_panel()
		var r_vbox := VBoxContainer.new()
		r_vbox.add_theme_constant_override("separation", 8)
		raided_card.add_child(r_vbox)
		var r_lbl := Label.new()
		r_lbl.text = "This outpost has been raided and its garrison dispersed. Barter and diplomacy are unavailable here."
		r_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		r_lbl.add_theme_font_size_override("font_size", 17)
		r_lbl.add_theme_color_override("font_color", Color("#C95A5A"))
		r_vbox.add_child(r_lbl)
		var switch_btn: Button = _make_modal_action_button("Open Heart Furnace Upgrades", 260, 44)
		switch_btn.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui_click")
			_set_outpost_tab("furnace")
		)
		r_vbox.add_child(switch_btn)
		_outpost_content_vbox.add_child(raided_card)
		return

	# Barter Offers
	var offers_raw: Variant = o_cfg.get("barter_offers", [])
	if offers_raw is Array:
		for offer_item in offers_raw as Array:
			if not (offer_item is Dictionary):
				continue
			var offer: Dictionary = offer_item as Dictionary
			var cost_type: String = str(offer.get("cost_type", "planks"))
			var base_cost: float = maxf(1.0, float(offer.get("cost_amount", 4)))
			var eff_cost: int = maxi(1, int(round(base_cost * price_mult)))
			var reward_type: String = str(offer.get("reward_type", "coal"))
			var reward_amt: int = maxi(1, int(offer.get("reward_amount", 10)))
			var bonus_unit: String = str(offer.get("bonus_unit", ""))
			var rep_gain: int = int(offer.get("rep_gain", 4))

			var row: PanelContainer = _make_modal_row_panel()
			var hbox := HBoxContainer.new()
			hbox.add_theme_constant_override("separation", 12)
			row.add_child(hbox)

			var info := VBoxContainer.new()
			info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			info.add_theme_constant_override("separation", 2)
			hbox.add_child(info)

			var title := Label.new()
			title.text = str(offer.get("label", "Barter Trade"))
			title.add_theme_font_size_override("font_size", 18)
			title.add_theme_color_override("font_color", Color("#F4EFE6"))
			info.add_child(title)

			var reward_text: String = ""
			if reward_type == "veteran_recruit":
				reward_text = "+%d Worker XP & Free %s" % [reward_amt, bonus_unit.capitalize()]
			else:
				reward_text = "+%d %s" % [reward_amt, _format_resource_name(reward_type)]
			var sub := Label.new()
			sub.text = "Pay %d %s  →  %s  (+%d Rep)" % [eff_cost, _format_resource_name(cost_type), reward_text, rep_gain]
			sub.add_theme_font_size_override("font_size", 14)
			sub.add_theme_color_override("font_color", Color("#C88A6B"))
			info.add_child(sub)

			var btn: Button = _make_modal_action_button("Trade" if can_trade else "Hostile", 122, 42)
			btn.disabled = (not can_trade) or (not _titan_chassis.has_resource_amount(cost_type, float(eff_cost)))
			btn.pressed.connect(func() -> void:
				_execute_barter_offer(o_id, offer, eff_cost)
			)
			hbox.add_child(btn)
			_outpost_content_vbox.add_child(row)

	# Diplomacy Gifts, Allied Escort & Raid Action Row
	var actions_panel: PanelContainer = _make_modal_row_panel()
	var actions_vbox := VBoxContainer.new()
	actions_vbox.add_theme_constant_override("separation", 8)
	actions_panel.add_child(actions_vbox)

	var sec_lbl := Label.new()
	sec_lbl.text = "DIPLOMACY, ESCORT SUPPORT & RAID"
	sec_lbl.add_theme_font_size_override("font_size", 14)
	sec_lbl.add_theme_color_override("font_color", Color("#C88A6B"))
	actions_vbox.add_child(sec_lbl)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 8)
	actions_vbox.add_child(btn_row)

	var gifts_raw: Variant = o_cfg.get("gifts", [])
	if gifts_raw is Array:
		for g_item in gifts_raw as Array:
			if not (g_item is Dictionary):
				continue
			var gift: Dictionary = g_item as Dictionary
			var g_cost_type: String = str(gift.get("cost_type", "food"))
			var g_cost_amt: int = maxi(1, int(gift.get("cost_amount", 15)))
			var g_rep: int = int(gift.get("rep_gain", 20))
			var g_btn: Button = _make_modal_action_button(
				"%s\n-%d %s (+%d Rep)" % [str(gift.get("label", "Gift")), g_cost_amt, _format_resource_name(g_cost_type), g_rep],
				176,
				52
			)
			g_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			g_btn.disabled = not _titan_chassis.has_resource_amount(g_cost_type, float(g_cost_amt))
			g_btn.pressed.connect(func() -> void:
				_execute_outpost_gift(o_id, gift)
			)
			btn_row.add_child(g_btn)

	# Call Allied Escort (unlocked at Allied standing)
	var escort_claimed: bool = _is_outpost_escort_claimed(o_id)
	var escort_text: String = "Escort Deployed" if escort_claimed else (
		"Call Allied Escort\n(Free 2 Soldiers)" if escort_unlocked else "Allied Escort\n(Need 60+ Rep)"
	)
	var escort_btn: Button = _make_modal_action_button(escort_text, 176, 52)
	escort_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	escort_btn.disabled = (not escort_unlocked) or escort_claimed
	escort_btn.pressed.connect(func() -> void:
		_execute_call_allied_escort(o_id, o_cfg)
	)
	btn_row.add_child(escort_btn)

	# Raid Outpost with Boarding Squad
	var raid_raw: Variant = o_cfg.get("raid", {})
	var raid_cfg: Dictionary = raid_raw if raid_raw is Dictionary else {}
	var req_squad: int = maxi(1, int(raid_cfg.get("required_squad_count", 2)))
	var active_squad_count: int = _get_alive_player_squad_count()
	var raid_btn: Button = _make_modal_action_button(
		"Raid Outpost\nSquad %d / %d" % [active_squad_count, req_squad],
		176,
		52
	)
	raid_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	raid_btn.add_theme_color_override("font_color", Color("#E89090"))
	raid_btn.pressed.connect(func() -> void:
		_execute_outpost_raid(o_id, o_cfg)
	)
	btn_row.add_child(raid_btn)

	_outpost_content_vbox.add_child(actions_panel)


func _populate_furnace_tab() -> void:
	var cur_info: Dictionary = _titan_chassis.get_furnace_tier_info(_titan_chassis.furnace_tier)
	var next_info: Dictionary = _titan_chassis.get_next_furnace_tier_info()

	# Current Heart Furnace status card
	var cur_panel: PanelContainer = _make_modal_row_panel()
	var cur_vbox := VBoxContainer.new()
	cur_vbox.add_theme_constant_override("separation", 4)
	cur_panel.add_child(cur_vbox)

	var cur_title := Label.new()
	cur_title.text = "ACTIVE HEART FURNACE — TIER %d: %s" % [_titan_chassis.furnace_tier, str(cur_info.get("name", "Boiler")).to_upper()]
	cur_title.add_theme_font_size_override("font_size", 18)
	cur_title.add_theme_color_override("font_color", Color("#C88A6B"))
	cur_vbox.add_child(cur_title)

	var eff_pct: int = int(round((1.0 - _titan_chassis.furnace_coal_burn_multiplier) * 100.0))
	var cur_stats := Label.new()
	cur_stats.text = "Max HP: %d  |  Coal Burn: -%d%%  |  Balance: ±%dt (Max ±%dt)  |  Decks: F1–F%d" % [
		_titan_chassis.furnace_max_hp,
		eff_pct,
		int(round(_titan_chassis.tilt_threshold_tons + _titan_chassis.get_floor_tilt_threshold_bonus_tons())),
		int(round(_titan_chassis.max_imbalance_tons + _titan_chassis.get_floor_capacity_bonus_tons())),
		_titan_chassis.unlocked_floors,
	]
	cur_stats.add_theme_font_size_override("font_size", 15)
	cur_stats.add_theme_color_override("font_color", Color("#F4EFE6"))
	cur_vbox.add_child(cur_stats)

	var stock_lbl := Label.new()
	stock_lbl.text = "Available Stockpile:  Steel %d   |   Coal %d   |   Relics %d" % [
		_titan_chassis.steel,
		ceili(_titan_chassis.coal),
		_titan_chassis.relics,
	]
	stock_lbl.add_theme_font_size_override("font_size", 14)
	stock_lbl.add_theme_color_override("font_color", Color("#F4EFE6", 0.78))
	cur_vbox.add_child(stock_lbl)
	_outpost_content_vbox.add_child(cur_panel)

	# Next Tier Upgrade card
	var up_panel: PanelContainer = _make_modal_row_panel()
	var up_vbox := VBoxContainer.new()
	up_vbox.add_theme_constant_override("separation", 8)
	up_panel.add_child(up_vbox)

	if next_info.is_empty():
		var max_lbl := Label.new()
		max_lbl.text = "MAXIMUM HEART FURNACE TIER REACHED (TIER %d)" % _titan_chassis.furnace_tier
		max_lbl.add_theme_font_size_override("font_size", 19)
		max_lbl.add_theme_color_override("font_color", Color("#C88A6B"))
		max_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		up_vbox.add_child(max_lbl)
	else:
		var next_tier: int = int(next_info.get("tier", _titan_chassis.furnace_tier + 1))
		var next_title := Label.new()
		next_title.text = "NEXT UPGRADE — TIER %d: %s" % [next_tier, str(next_info.get("name", "Upgrade")).to_upper()]
		next_title.add_theme_font_size_override("font_size", 18)
		next_title.add_theme_color_override("font_color", Color("#F4EFE6"))
		up_vbox.add_child(next_title)

		var next_desc := Label.new()
		next_desc.text = str(next_info.get("description", ""))
		next_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		next_desc.add_theme_font_size_override("font_size", 15)
		next_desc.add_theme_color_override("font_color", Color("#F4EFE6", 0.85))
		up_vbox.add_child(next_desc)

		var next_eff: int = int(round((1.0 - float(next_info.get("coal_burn_multiplier", 1.0))) * 100.0))
		var floor_perk: String = "  |  Unlocks Deck F%d" % next_tier if next_tier <= 3 else ""
		var next_stats := Label.new()
		next_stats.text = "New Specs:  %d HP  |  -%d%% Coal Burn  |  ±%dt Tilt Tolerance (Max ±%dt)%s" % [
			int(next_info.get("max_hp", 900)),
			next_eff,
			int(round(float(next_info.get("tilt_threshold_tons", 12.0)))),
			int(round(float(next_info.get("max_imbalance_tons", 48.0)))),
			floor_perk,
		]
		next_stats.add_theme_font_size_override("font_size", 15)
		next_stats.add_theme_color_override("font_color", Color("#C88A6B"))
		up_vbox.add_child(next_stats)

		var req_steel: int = int(next_info.get("cost_steel", 0))
		var req_coal: int = int(next_info.get("cost_coal", 0))
		var req_relics: int = int(next_info.get("cost_relics", 0))
		var cost_lbl := Label.new()
		cost_lbl.text = "Upgrade Cost:  %d Steel Plates   +   %d Coal   +   %d Relic%s" % [
			req_steel,
			req_coal,
			req_relics,
			"" if req_relics == 1 else "s",
		]
		cost_lbl.add_theme_font_size_override("font_size", 16)
		cost_lbl.add_theme_color_override("font_color", Color("#F4EFE6"))
		up_vbox.add_child(cost_lbl)

		var check: Dictionary = _titan_chassis.can_upgrade_furnace()
		var up_btn: Button = _make_modal_action_button("Upgrade Heart Furnace to Tier %d" % next_tier, 360, 52)
		up_btn.disabled = not bool(check.get("ok", false))
		up_btn.pressed.connect(_on_upgrade_furnace_pressed)
		up_vbox.add_child(up_btn)

	_outpost_content_vbox.add_child(up_panel)


func _execute_barter_offer(outpost_id: String, offer: Dictionary, eff_cost: int) -> void:
	var cost_type: String = str(offer.get("cost_type", "planks"))
	if not _titan_chassis.spend_resource_amount(cost_type, float(eff_cost)):
		_outpost_feedback_label.text = "Not enough %s for this barter." % _format_resource_name(cost_type)
		return

	var reward_type: String = str(offer.get("reward_type", "coal"))
	var reward_amt: int = maxi(1, int(offer.get("reward_amount", 10)))
	var rep_gain: int = int(offer.get("rep_gain", 4))
	AudioManager.play_sfx("deposit_chime")

	if reward_type == "veteran_recruit":
		var idx: int = _titan_chassis.grant_lowest_worker_xp(reward_amt)
		var bonus_unit: String = str(offer.get("bonus_unit", "vanguard"))
		_spawn_player_unit_free(bonus_unit)
		_outpost_feedback_label.text = "Hired Veteran! Worker #%d +%d XP and 1 %s joined deck." % [idx + 1, reward_amt, bonus_unit.capitalize()]
	else:
		_titan_chassis.add_resource_amount(reward_type, float(reward_amt))
		_outpost_feedback_label.text = "Traded %d %s for +%d %s." % [eff_cost, _format_resource_name(cost_type), reward_amt, _format_resource_name(reward_type)]

	if rep_gain != 0:
		var o_cfg: Dictionary = _forest_ground.get_active_outpost_config()
		var cur_rep: int = _get_outpost_reputation(outpost_id, int(o_cfg.get("starting_reputation", 0)))
		_set_outpost_reputation(outpost_id, cur_rep + rep_gain)

	_refresh_outpost_modal()


func _execute_outpost_gift(outpost_id: String, gift: Dictionary) -> void:
	var cost_type: String = str(gift.get("cost_type", "food"))
	var cost_amt: int = maxi(1, int(gift.get("cost_amount", 15)))
	var rep_gain: int = int(gift.get("rep_gain", 20))
	if not _titan_chassis.spend_resource_amount(cost_type, float(cost_amt)):
		_outpost_feedback_label.text = "Not enough %s to gift." % _format_resource_name(cost_type)
		return

	AudioManager.play_sfx("deposit_chime")
	var o_cfg: Dictionary = _forest_ground.get_active_outpost_config()
	var cur_rep: int = _get_outpost_reputation(outpost_id, int(o_cfg.get("starting_reputation", 0)))
	var next_rep: int = clampi(cur_rep + rep_gain, _rep_min, _rep_max)
	_set_outpost_reputation(outpost_id, next_rep)
	var new_tier: Dictionary = _resolve_reputation_tier(next_rep)
	_outpost_feedback_label.text = "Gift accepted! Reputation +%d → %s (%d)." % [rep_gain, str(new_tier.get("name", "Neutral")), next_rep]
	_refresh_outpost_modal()


func _execute_call_allied_escort(outpost_id: String, o_cfg: Dictionary) -> void:
	if _is_outpost_escort_claimed(outpost_id):
		return
	var units_raw: Variant = o_cfg.get("escort_units", ["vanguard", "rifleman"])
	var spawned_names: Array[String] = []
	if units_raw is Array:
		for u_item in units_raw as Array:
			var u_type: String = str(u_item)
			_spawn_player_unit_free(u_type)
			spawned_names.append(u_type.capitalize())
	_escort_claimed_outposts[outpost_id] = true
	AudioManager.play_sfx("victory_fanfare")
	_outpost_feedback_label.text = "Allied Escort deployed to deck: %s!" % ", ".join(spawned_names)
	_refresh_outpost_modal()


func _execute_outpost_raid(outpost_id: String, o_cfg: Dictionary) -> void:
	if _is_outpost_raided(outpost_id):
		return
	var raid_raw: Variant = o_cfg.get("raid", {})
	var raid_cfg: Dictionary = raid_raw if raid_raw is Dictionary else {}
	var req_squad: int = maxi(1, int(raid_cfg.get("required_squad_count", 2)))
	var rep_penalty: int = int(raid_cfg.get("rep_penalty", -55))
	var squad_dmg: int = maxi(10, int(raid_cfg.get("squad_damage", 45)))

	var alive_units: Array[CombatUnit] = []
	for u in _player_units:
		if is_instance_valid(u) and not u.is_dead:
			alive_units.append(u)

	if alive_units.size() < req_squad:
		AudioManager.play_sfx("ui_click")
		_outpost_feedback_label.text = "Raid requires at least %d deployed squad units (you have %d). Recruit from Squad Dock first!" % [req_squad, alive_units.size()]
		return

	# Execute raid: fire visuals, apply garrison counter-fire damage, drop standing to Hostile, award loot
	var outpost: CulturalOutpost = _forest_ground.get_active_outpost()
	if outpost != null:
		for u in alive_units:
			_combat_vfx.spawn_tracer(u.global_position, outpost.global_position + Vector2(randf_range(-40.0, 40.0), randf_range(-20.0, 20.0)), Color("#C88A6B"))
	AudioManager.play_sfx("breacher_blast")

	var dmg_per_unit: int = maxi(12, int(round(float(squad_dmg) / float(alive_units.size()))))
	for u in alive_units:
		if is_instance_valid(u) and not u.is_dead:
			u.take_damage(dmg_per_unit)

	var cur_rep: int = _get_outpost_reputation(outpost_id, int(o_cfg.get("starting_reputation", 0)))
	_set_outpost_reputation(outpost_id, cur_rep + rep_penalty)
	_raided_outposts[outpost_id] = true

	var loot_raw: Variant = raid_cfg.get("loot", {})
	var loot: Dictionary = loot_raw if loot_raw is Dictionary else {}
	var loot_parts: Array[String] = []
	for k in ["coal", "lumber", "planks", "ore", "steel", "relics"]:
		var amt: int = int(loot.get(k, 0))
		if amt > 0:
			_titan_chassis.add_resource_amount(k, float(amt))
			loot_parts.append("+%d %s" % [amt, _format_resource_name(k)])

	AudioManager.play_sfx("victory_fanfare")
	_update_outpost_proximity()
	_radar_minimap.refresh_now()
	_outpost_feedback_label.text = "Outpost raided! Loot: %s (Standing now Hostile)." % ", ".join(loot_parts)
	_refresh_outpost_modal()


func _on_upgrade_furnace_pressed() -> void:
	var res: Dictionary = _titan_chassis.try_upgrade_furnace()
	if bool(res.get("ok", false)):
		_outpost_feedback_label.text = "Heart Furnace upgraded to Tier %d — %s!" % [int(res.get("tier", 2)), str(res.get("name", ""))]
		_update_furnace_tier_badge()
		_refresh_outpost_modal()
	else:
		_outpost_feedback_label.text = str(res.get("reason", "Cannot upgrade Heart Furnace"))


func _get_alive_player_squad_count() -> int:
	var count: int = 0
	for u in _player_units:
		if is_instance_valid(u) and not u.is_dead:
			count += 1
	return count


func _format_resource_name(res_type: String) -> String:
	match res_type:
		"coal":
			return "Coal"
		"lumber":
			return "Lumber"
		"planks":
			return "Planks"
		"ore":
			return "Ore"
		"steel":
			return "Steel"
		"relics":
			return "Relic"
		"food":
			return "Rations"
	return res_type.capitalize()


func _make_modal_row_panel() -> PanelContainer:
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#1B1E24", 0.94)
	style.border_color = Color("#C88A6B", 0.55)
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	style.content_margin_left = 14.0
	style.content_margin_right = 14.0
	style.content_margin_top = 8.0
	style.content_margin_bottom = 8.0
	panel.add_theme_stylebox_override("panel", style)
	return panel


func _make_modal_action_button(label_text: String, min_w: int, min_h: int) -> Button:
	var btn := Button.new()
	btn.text = label_text
	btn.custom_minimum_size = Vector2(min_w, min_h)
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_size_override("font_size", 15)
	btn.add_theme_color_override("font_color", Color("#F4EFE6"))
	btn.add_theme_color_override("font_hover_color", Color("#F4EFE6"))
	btn.add_theme_color_override("font_pressed_color", Color("#141518"))
	btn.add_theme_color_override("font_disabled_color", Color("#F4EFE6", 0.35))

	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("#141518", 0.95)
	normal.border_color = Color("#C88A6B", 0.9)
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(6)
	btn.add_theme_stylebox_override("normal", normal)

	var pressed := StyleBoxFlat.new()
	pressed.bg_color = Color("#C88A6B", 1.0)
	pressed.border_color = Color("#F4EFE6", 1.0)
	pressed.set_border_width_all(2)
	pressed.set_corner_radius_all(6)
	btn.add_theme_stylebox_override("pressed", pressed)

	var disabled := StyleBoxFlat.new()
	disabled.bg_color = Color("#141518", 0.55)
	disabled.border_color = Color("#C88A6B", 0.25)
	disabled.set_border_width_all(1)
	disabled.set_corner_radius_all(6)
	btn.add_theme_stylebox_override("disabled", disabled)
	return btn


func _load_story_config() -> void:
	_story_config = _read_json_dict(STORY_CONFIG_PATH)
	_tribute_interval_sec = maxf(5.0, float(_story_config.get("tribute_interval_sec", 25.0)))
	_tribute_timer = _tribute_interval_sec
	var trib_raw: Variant = _story_config.get("tribute_rewards", {})
	_tribute_rewards = trib_raw as Dictionary if trib_raw is Dictionary else { "coal": 10, "lumber": 6, "steel": 2 }

	_officers.clear()
	var off_raw: Variant = _story_config.get("officers", {})
	if off_raw is Dictionary:
		for k in (off_raw as Dictionary).keys():
			var entry: Variant = (off_raw as Dictionary)[k]
			if entry is Dictionary:
				_officers[str(k)] = (entry as Dictionary).duplicate(true)

	_story_events_by_id.clear()
	_sector_dispatch_ids.clear()
	var disp_raw: Variant = _story_config.get("sector_dispatches", [])
	if disp_raw is Array:
		for item in disp_raw as Array:
			if item is Dictionary:
				var ev: Dictionary = (item as Dictionary).duplicate(true)
				var ev_id: String = str(ev.get("id", ""))
				if not ev_id.is_empty():
					_story_events_by_id[ev_id] = ev
					_sector_dispatch_ids[int(ev.get("sector_index", 0))] = ev_id

	var end_raw: Variant = _story_config.get("endgame_twist", {})
	if end_raw is Dictionary and not (end_raw as Dictionary).is_empty():
		var end_ev: Dictionary = (end_raw as Dictionary).duplicate(true)
		_endgame_twist_id = str(end_ev.get("id", "heart_furnace_reckoning"))
		_story_events_by_id[_endgame_twist_id] = end_ev


func _trigger_sector_dispatch(sector_idx: int) -> void:
	if not _sector_dispatch_ids.has(sector_idx):
		return
	var ev_id: String = str(_sector_dispatch_ids[sector_idx])
	_queue_story_event(ev_id)


func _check_endgame_twist_trigger(rival_defeated_in_sector3: bool = false) -> void:
	if _endgame_twist_id.is_empty() or _triggered_story_events.has(_endgame_twist_id):
		return
	var in_sector_3: bool = _forest_ground.current_sector_index >= 2
	if not in_sector_3:
		return
	if rival_defeated_in_sector3 or _titan_chassis.furnace_tier >= 2:
		_queue_story_event(_endgame_twist_id)


func _queue_story_event(event_id: String) -> void:
	if event_id.is_empty() or not _story_events_by_id.has(event_id):
		return
	if _triggered_story_events.has(event_id):
		return
	_triggered_story_events[event_id] = true
	if not _pending_story_event_ids.has(event_id):
		_pending_story_event_ids.append(event_id)
	_update_comms_button_badge()
	AudioManager.play_sfx("deposit_chime")
	var ev: Dictionary = _story_events_by_id[event_id] as Dictionary
	var off: Dictionary = _get_officer_info(str(ev.get("officer_id", "bram")))
	_show_status_alert("Comms (!): %s — %s" % [str(off.get("name", "Officer")), str(ev.get("title", "Transmission"))])
	if _comms_overlay.visible:
		_refresh_comms_modal()


func _get_officer_info(officer_id: String) -> Dictionary:
	if _officers.has(officer_id):
		return _officers[officer_id] as Dictionary
	return {
		"id": "bram",
		"name": "Chief Engineer Bram",
		"role": "Heart Furnace & Propulsion",
		"monogram": "BR",
		"accent_color": "#C88A6B",
	}


func _update_comms_button_badge() -> void:
	var unread: int = _pending_story_event_ids.size()
	if unread > 0:
		_comms_toggle_button.text = "Comms (!)"
		_comms_toggle_button.add_theme_color_override("font_color", Color("#C88A6B"))
	else:
		_comms_toggle_button.text = "Comms"
		_comms_toggle_button.add_theme_color_override("font_color", Color("#F4EFE6"))


func _on_comms_toggled(toggled_on: bool) -> void:
	AudioManager.play_sfx("ui_click")
	if toggled_on:
		if _pause_overlay.visible or _outpost_overlay.visible or _sector_gateway_overlay.visible or _battle_result_overlay.visible:
			_comms_toggle_button.set_pressed_no_signal(false)
			return
		_comms_feedback_label.text = ""
		_comms_overlay.visible = true
		var default_tab: String = "dispatch" if not _pending_story_event_ids.is_empty() else "log"
		_set_comms_tab(default_tab)
	else:
		_comms_overlay.visible = false


func _close_comms_modal() -> void:
	AudioManager.play_sfx("ui_click")
	_comms_overlay.visible = false
	_comms_toggle_button.set_pressed_no_signal(false)


func _set_comms_tab(mode: String) -> void:
	_comms_tab_mode = mode
	_comms_dispatch_tab_button.set_pressed_no_signal(mode == "dispatch")
	_comms_log_tab_button.set_pressed_no_signal(mode == "log")
	_refresh_comms_modal()


func _refresh_comms_modal() -> void:
	var pending_count: int = _pending_story_event_ids.size()
	_comms_dispatch_tab_button.text = "Incoming Dispatch (%d)" % pending_count if pending_count > 0 else "Incoming Dispatch"
	_comms_log_tab_button.text = "Radio Log (%d)" % _radio_log.size()

	# Set officer header portrait based on active pending dispatch (or latest log entry / Bram)
	var header_officer_id: String = "bram"
	if _comms_tab_mode == "dispatch" and pending_count > 0:
		var ev_id: String = _pending_story_event_ids[0]
		if _story_events_by_id.has(ev_id):
			header_officer_id = str((_story_events_by_id[ev_id] as Dictionary).get("officer_id", "bram"))
	elif not _radio_log.is_empty():
		header_officer_id = str((_radio_log[_radio_log.size() - 1] as Dictionary).get("officer_id", "bram"))

	var off: Dictionary = _get_officer_info(header_officer_id)
	var oid: String = str(off.get("id", header_officer_id)).to_lower()
	var p_sprite: String = str(off.get("sprite_id", ""))
	if p_sprite.is_empty():
		if oid == "lyra" or oid == "guide" or oid == "navigator":
			p_sprite = "portrait_lyra"
		elif oid == "vane" or oid == "lord_vane" or oid == "player":
			p_sprite = "portrait_lord_vane"
		elif oid.contains("enemy") or oid.contains("warden") or oid.contains("rival") or oid.contains("cinder") or oid.contains("iron") or oid.contains("raid"):
			p_sprite = "enemy_commander_portrait_alt"
	_comms_officer_portrait.set_officer(
		str(off.get("monogram", "BR")),
		Color(str(off.get("accent_color", "#C88A6B"))),
		str(off.get("role", "")),
		p_sprite
	)
	if _comms_overlay != null and is_instance_valid(_comms_overlay) and _comms_overlay.visible:
		AudioManager.play_sfx("radio_cue", 0.7)
	_comms_officer_name_label.text = str(off.get("name", "Chief Engineer Bram")).to_upper()
	_comms_officer_role_label.text = str(off.get("role", "Officer"))

	for child in _comms_content_vbox.get_children():
		child.queue_free()

	if _comms_tab_mode == "log":
		_populate_comms_log_tab()
	else:
		_populate_comms_dispatch_tab()


func _populate_comms_dispatch_tab() -> void:
	if _pending_story_event_ids.is_empty():
		var empty_panel: PanelContainer = _make_modal_row_panel()
		var evbox := VBoxContainer.new()
		evbox.add_theme_constant_override("separation", 8)
		empty_panel.add_child(evbox)
		var lbl := Label.new()
		lbl.text = "All officer transmissions resolved. Advance to new sectors, upgrade your Heart Furnace to Tier 2+ in Sector 3, or defeat the Iron Wastes Rival for new dispatches."
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.add_theme_font_size_override("font_size", 16)
		lbl.add_theme_color_override("font_color", Color("#F4EFE6", 0.85))
		evbox.add_child(lbl)

		var log_btn: Button = _make_modal_action_button("Review Radio Log (%d)" % _radio_log.size(), 220, 42)
		log_btn.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui_click")
			_set_comms_tab("log")
		)
		evbox.add_child(log_btn)
		_comms_content_vbox.add_child(empty_panel)
		return

	var ev_id: String = _pending_story_event_ids[0]
	var ev: Dictionary = _story_events_by_id.get(ev_id, {}) as Dictionary
	if ev.is_empty():
		_pending_story_event_ids.remove_at(0)
		_update_comms_button_badge()
		_refresh_comms_modal()
		return

	var body_panel: PanelContainer = _make_modal_row_panel()
	var b_vbox := VBoxContainer.new()
	b_vbox.add_theme_constant_override("separation", 6)
	body_panel.add_child(b_vbox)

	var t_lbl := Label.new()
	t_lbl.text = str(ev.get("title", "Officer Dispatch")).to_upper()
	t_lbl.add_theme_font_size_override("font_size", 18)
	t_lbl.add_theme_color_override("font_color", Color("#C88A6B"))
	b_vbox.add_child(t_lbl)

	var body_lbl := Label.new()
	body_lbl.text = str(ev.get("body", ""))
	body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body_lbl.add_theme_font_size_override("font_size", 16)
	body_lbl.add_theme_color_override("font_color", Color("#F4EFE6"))
	b_vbox.add_child(body_lbl)
	_comms_content_vbox.add_child(body_panel)

	var choices_raw: Variant = ev.get("choices", [])
	if choices_raw is Array:
		for c_item in choices_raw as Array:
			if not (c_item is Dictionary):
				continue
			var choice: Dictionary = c_item as Dictionary
			var c_panel: PanelContainer = _make_modal_row_panel()
			var c_hbox := HBoxContainer.new()
			c_hbox.add_theme_constant_override("separation", 12)
			c_panel.add_child(c_hbox)

			var c_info := VBoxContainer.new()
			c_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			c_info.add_theme_constant_override("separation", 2)
			c_hbox.add_child(c_info)

			var c_title := Label.new()
			c_title.text = str(choice.get("label", "Option"))
			c_title.add_theme_font_size_override("font_size", 17)
			c_title.add_theme_color_override("font_color", Color("#F4EFE6"))
			c_info.add_child(c_title)

			var c_sum := Label.new()
			c_sum.text = str(choice.get("summary", ""))
			c_sum.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			c_sum.add_theme_font_size_override("font_size", 14)
			c_sum.add_theme_color_override("font_color", Color("#C88A6B"))
			c_info.add_child(c_sum)

			var c_btn: Button = _make_modal_action_button("Order", 110, 44)
			c_btn.pressed.connect(func() -> void:
				_resolve_story_choice(ev_id, ev, choice)
			)
			c_hbox.add_child(c_btn)
			_comms_content_vbox.add_child(c_panel)


func _populate_comms_log_tab() -> void:
	# Active Campaign Ending / Permanent Bonus Banner
	if not _unlocked_ending.is_empty():
		var end_panel: PanelContainer = _make_modal_row_panel()
		var e_vbox := VBoxContainer.new()
		e_vbox.add_theme_constant_override("separation", 6)
		end_panel.add_child(e_vbox)

		var end_info: Dictionary = _get_ending_choice_info(_unlocked_ending)
		var e_title := Label.new()
		e_title.text = "CAMPAIGN OUTCOME: %s  (EXPEDITION #%d)" % [str(end_info.get("ending_title", _unlocked_ending.to_upper())), _expedition_loop]
		e_title.add_theme_font_size_override("font_size", 16)
		e_title.add_theme_color_override("font_color", Color("#C88A6B"))
		e_vbox.add_child(e_title)

		var e_desc := Label.new()
		e_desc.text = str(end_info.get("ending_desc", "Campaign twist bonus active."))
		e_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		e_desc.add_theme_font_size_override("font_size", 14)
		e_desc.add_theme_color_override("font_color", Color("#F4EFE6"))
		e_vbox.add_child(e_desc)

		if _unlocked_ending == "ending_seal":
			var ng_btn: Button = _make_modal_action_button("Launch Free Expedition+ Loop (Sector 1)", 340, 42)
			ng_btn.pressed.connect(func() -> void:
				_close_comms_modal()
				_launch_free_expedition_loop()
			)
			e_vbox.add_child(ng_btn)
		_comms_content_vbox.add_child(end_panel)

	if _radio_log.is_empty():
		var empty_lbl := Label.new()
		empty_lbl.text = "No resolved transmissions logged yet."
		empty_lbl.add_theme_font_size_override("font_size", 16)
		empty_lbl.add_theme_color_override("font_color", Color("#F4EFE6", 0.7))
		_comms_content_vbox.add_child(empty_lbl)
		return

	# Show newest log entries first
	for i in range(_radio_log.size() - 1, -1, -1):
		var entry: Dictionary = _radio_log[i]
		var off: Dictionary = _get_officer_info(str(entry.get("officer_id", "bram")))
		var row: PanelContainer = _make_modal_row_panel()
		var rvbox := VBoxContainer.new()
		rvbox.add_theme_constant_override("separation", 3)
		row.add_child(rvbox)

		var head := Label.new()
		head.text = "[%s] %s — %s" % [str(off.get("monogram", "BR")), str(off.get("name", "Officer")), str(entry.get("title", "Dispatch"))]
		head.add_theme_font_size_override("font_size", 15)
		head.add_theme_color_override("font_color", Color("#C88A6B"))
		rvbox.add_child(head)

		var ch := Label.new()
		ch.text = "Order: %s  (%s)" % [str(entry.get("choice_label", "")), str(entry.get("summary", ""))]
		ch.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ch.add_theme_font_size_override("font_size", 14)
		ch.add_theme_color_override("font_color", Color("#F4EFE6"))
		rvbox.add_child(ch)
		_comms_content_vbox.add_child(row)


func _resolve_story_choice(event_id: String, ev: Dictionary, choice: Dictionary) -> void:
	if _resolved_story_events.has(event_id):
		return
	AudioManager.play_sfx("victory_fanfare" if choice.has("ending_id") else "deposit_chime")

	_resolved_story_events[event_id] = true
	_pending_story_event_ids.erase(event_id)

	var flag: String = str(choice.get("flag", ""))
	if not flag.is_empty():
		_chosen_story_flags[flag] = true

	var effects_raw: Variant = choice.get("effects", {})
	var effects: Dictionary = effects_raw if effects_raw is Dictionary else {}
	for res_key in ["coal", "lumber", "planks", "ore", "steel", "relics", "food"]:
		var val: float = float(effects.get(res_key, 0.0))
		if val > 0.0:
			_titan_chassis.add_resource_amount(res_key, val)
		elif val < 0.0:
			_titan_chassis.spend_resource_amount(res_key, absf(val))

	var morale_delta: float = float(effects.get("morale", 0.0))
	if not is_zero_approx(morale_delta):
		_titan_chassis.adjust_morale(morale_delta)

	var rep_outpost_id: String = str(effects.get("outpost_rep_id", ""))
	var rep_delta: int = int(effects.get("outpost_rep", 0))
	if not rep_outpost_id.is_empty() and rep_delta != 0:
		var cur_rep: int = _get_outpost_reputation(rep_outpost_id, 0)
		_set_outpost_reputation(rep_outpost_id, cur_rep + rep_delta)

	var all_rep_delta: int = int(effects.get("all_outposts_rep", 0))
	if all_rep_delta != 0:
		for o_key in _outpost_reputations.keys():
			var o_id_str: String = str(o_key)
			_set_outpost_reputation(o_id_str, _get_outpost_reputation(o_id_str, 0) + all_rep_delta)

	var bonus_unit: String = str(effects.get("bonus_unit", ""))
	if not bonus_unit.is_empty():
		_spawn_player_unit_free(bonus_unit)

	var ending_id: String = str(choice.get("ending_id", ""))
	if not ending_id.is_empty():
		_unlocked_ending = ending_id
		_apply_unlocked_ending_bonuses()
		if _chapter_index + 1 < _chapters.size():
			_next_chapter_unlocked = true

	_radio_log.append({
		"event_id": event_id,
		"officer_id": str(ev.get("officer_id", "bram")),
		"title": str(ev.get("title", "Dispatch")),
		"choice_label": str(choice.get("label", "")),
		"summary": str(choice.get("summary", "")),
		"flag": flag,
	})

	_update_comms_button_badge()
	_comms_feedback_label.text = "Order executed: %s" % str(choice.get("summary", choice.get("label", "")))
	_show_status_alert("Comms Order: %s" % str(choice.get("label", "Resolved")))
	_check_endgame_twist_trigger()

	if _pending_story_event_ids.is_empty():
		_set_comms_tab("log")
	else:
		_refresh_comms_modal()


func _get_ending_choice_info(ending_id: String) -> Dictionary:
	var end_ev: Dictionary = _story_events_by_id.get(_endgame_twist_id, {}) as Dictionary
	var choices_raw: Variant = end_ev.get("choices", [])
	if choices_raw is Array:
		for item in choices_raw as Array:
			if item is Dictionary and str((item as Dictionary).get("ending_id", "")) == ending_id:
				return item as Dictionary
	return {}


func _apply_unlocked_ending_bonuses() -> void:
	match _unlocked_ending:
		"ending_overclock":
			_titan_chassis.set_story_bonuses(1.30, 1, 0.0)
		"ending_blueprint":
			_titan_chassis.set_story_bonuses(1.0, 0, 85.0)
			_tribute_timer = _tribute_interval_sec
		"ending_seal":
			_titan_chassis.set_story_bonuses(1.10, 0, 0.0)
		_:
			_titan_chassis.set_story_bonuses(1.0, 0, 0.0)


func _tick_allied_tribute(delta: float) -> void:
	if _unlocked_ending != "ending_blueprint":
		return
	_tribute_timer -= delta
	if _tribute_timer <= 0.0:
		_tribute_timer = _tribute_interval_sec
		var parts: Array[String] = []
		for k in ["coal", "lumber", "steel"]:
			var amt: int = int(_tribute_rewards.get(k, 0))
			if amt > 0:
				_titan_chassis.add_resource_amount(k, float(amt))
				parts.append("+%d %s" % [amt, _format_resource_name(k)])
		if not parts.is_empty():
			AudioManager.play_sfx("deposit_chime")
			_show_status_alert("Allied Tribute: %s" % ", ".join(parts))


func _load_campaign_chapters_config() -> void:
	_chapters = _forest_ground.get_chapters_config()
	if _chapters.is_empty():
		_chapters = [
			{ "id": "chapter_1", "code": "CH I", "name": "Chapter I: The Frontier", "subtitle": "March from Timber Forest to the Iron Citadel.", "fortress_hp_mult": 1.0, "fortress_dmg_mult": 1.0, "enemy_hp_mult": 1.0, "loot_mult": 1.0 },
			{ "id": "chapter_2", "code": "CH II", "name": "Chapter II: The Ashen Reach", "subtitle": "Reinforced bastion walls and hardened warbands.", "fortress_hp_mult": 1.45, "fortress_dmg_mult": 1.25, "enemy_hp_mult": 1.3, "loot_mult": 1.5 },
			{ "id": "chapter_3", "code": "CH III", "name": "Chapter III: The Iron Crown", "subtitle": "Sovereign Citadels await.", "fortress_hp_mult": 1.95, "fortress_dmg_mult": 1.55, "enemy_hp_mult": 1.65, "loot_mult": 2.1 },
		]
	var siege_cfg: Dictionary = _forest_ground.get_siege_config()
	_sponson_tower_bonus_range = maxf(120.0, float(siege_cfg.get("sponson_tower_range_bonus_px", _sponson_tower_bonus_range)))
	_apply_current_chapter_scaling()


func _get_current_chapter_cfg() -> Dictionary:
	if _chapters.is_empty():
		return { "id": "chapter_1", "code": "CH I", "name": "Chapter I: The Frontier", "fortress_hp_mult": 1.0, "fortress_dmg_mult": 1.0, "enemy_hp_mult": 1.0, "loot_mult": 1.0 }
	var idx: int = clampi(_chapter_index, 0, _chapters.size() - 1)
	return _chapters[idx]


func _apply_current_chapter_scaling() -> void:
	var ch: Dictionary = _get_current_chapter_cfg()
	_forest_ground.set_chapter_fortress_scaling(
		float(ch.get("fortress_hp_mult", 1.0)),
		float(ch.get("fortress_dmg_mult", 1.0))
	)


func _update_chapter_badge() -> void:
	var ch: Dictionary = _get_current_chapter_cfg()
	_chapter_badge_label.text = str(ch.get("code", "CH I"))


func _can_advance_campaign_chapter() -> bool:
	return _next_chapter_unlocked and (_chapter_index + 1 < _chapters.size())


func _fortress_conquest_key(fort_id: String) -> String:
	return "ch%d_%s" % [_chapter_index, fort_id]


func _apply_blueprint_bonuses() -> void:
	var dmg_mult: float = 1.0
	var target_furnace_bonus: int = 0
	if _unlocked_blueprints.has("bp_bastion_plating"):
		target_furnace_bonus += 80
	if _unlocked_blueprints.has("bp_cinder_shells"):
		dmg_mult += 0.12
	if _unlocked_blueprints.has("bp_citadel_crown"):
		target_furnace_bonus += 120
		dmg_mult += 0.15
	_sponson_blueprint_dmg_mult = dmg_mult
	if target_furnace_bonus > _applied_furnace_bp_bonus:
		_titan_chassis.boost_furnace_max_hp(target_furnace_bonus - _applied_furnace_bp_bonus)
		_applied_furnace_bp_bonus = target_furnace_bonus


func _bind_active_fortress() -> void:
	_fortress_siege_active = false
	var fort: EnemyFortress = _forest_ground.get_active_fortress()
	if fort == null:
		_siege_ramp_button.visible = false
		return
	if not fort.fortress_destroyed.is_connected(_on_fortress_destroyed):
		fort.fortress_destroyed.connect(_on_fortress_destroyed)
	if not fort.tower_destroyed.is_connected(_on_fortress_tower_destroyed):
		fort.tower_destroyed.connect(_on_fortress_tower_destroyed)
	if not fort.siege_engine_launched.is_connected(_on_fortress_siege_engine_launched):
		fort.siege_engine_launched.connect(_on_fortress_siege_engine_launched)

	var c_key: String = _fortress_conquest_key(fort.fortress_id)
	if _conquered_fortresses.has(c_key):
		fort.restore_state({
			"is_destroyed": true,
			"loot_claimed": _claimed_fortress_loot.has(c_key),
			"current_keep_hp": 0,
			"siege_active": false,
		})
	_update_fortress_siege_proximity()
	_bind_sector_enemy_lord(fort)


func _update_fortress_siege_proximity() -> void:
	var fort: EnemyFortress = _forest_ground.get_active_fortress()
	if fort == null or fort.is_destroyed or _titan_chassis.is_grappled or _battle_active:
		_siege_ramp_button.visible = false
		return

	var in_range: bool = fort.is_within_siege_range(_titan_chassis.global_position)
	if not in_range:
		if _fortress_siege_active:
			_stop_fortress_siege()
		_siege_ramp_button.visible = false
		return

	_siege_ramp_button.visible = true
	if _fortress_siege_active:
		_siege_ramp_button.text = "Retract Siege Ramp"
		_siege_ramp_button.disabled = false
	elif _titan_chassis.anchor_state == TitanChassis.AnchorState.ANCHORED:
		_siege_ramp_button.text = "Deploy Siege Ramp"
		_siege_ramp_button.disabled = false
	else:
		_siege_ramp_button.text = "Drop Anchor & Siege"
		_siege_ramp_button.disabled = false


func _on_siege_ramp_pressed() -> void:
	if _pause_overlay.visible or _battle_result_overlay.visible or _sector_gateway_overlay.visible or _outpost_overlay.visible or _market_overlay.visible:
		return
	var fort: EnemyFortress = _forest_ground.get_active_fortress()
	if fort == null or fort.is_destroyed or not fort.is_within_siege_range(_titan_chassis.global_position):
		return

	AudioManager.play_sfx("ui_click")
	if _fortress_siege_active:
		_stop_fortress_siege()
		_show_status_alert("Siege Ramp retracted")
		return

	if _titan_chassis.anchor_state == TitanChassis.AnchorState.RAISED:
		_titan_chassis.drop_anchor()
	_start_fortress_siege(fort)


func _start_fortress_siege(fort: EnemyFortress) -> void:
	if fort == null or fort.is_destroyed:
		return
	_save_checkpoint()
	_fortress_siege_active = true
	_fortress_reinforce_timer = fort.reinforce_interval_sec
	var ramp_origin: Vector2 = _titan_chassis.get_siege_ramp_origin_world(fort.get_gate_world_pos())
	fort.set_siege_active(true, ramp_origin)
	AudioManager.play_sfx("bridge_drop")

	# Spawn Castle garrison defenders in courtyard if none are active yet
	if _enemy_units.is_empty():
		for i in range(fort.garrison_roster.size()):
			_spawn_fortress_garrison_unit(fort, fort.garrison_roster[i], i)

	_show_status_alert("Siege Ramp locked onto %s — deploy squad to storm the courtyard!" % fort.display_name)
	_update_fortress_siege_proximity()
	_radar_minimap.refresh_now()


func _stop_fortress_siege() -> void:
	_fortress_siege_active = false
	var fort: EnemyFortress = _forest_ground.get_active_fortress()
	if fort != null:
		fort.set_siege_active(false)
	if not _battle_active:
		_clear_enemy_units()
	_update_fortress_siege_proximity()
	_radar_minimap.refresh_now()


func _spawn_fortress_garrison_unit(fort: EnemyFortress, unit_type: String, idx: int, is_sally: bool = false) -> void:
	var cfg_raw: Variant = _combat_units_cfg.get(unit_type, {})
	var cfg: Dictionary = cfg_raw if cfg_raw is Dictionary else {}
	var ch: Dictionary = _get_current_chapter_cfg()
	var ch_hp: float = float(ch.get("enemy_hp_mult", 1.0))
	var ch_dmg: float = float(ch.get("fortress_dmg_mult", 1.0))
	var day_steps: int = maxi(0, _expedition_day - 1)

	var unit := CombatUnit.new()
	unit.global_position = fort.get_gate_world_pos() + Vector2(randf_range(-28.0, 28.0), randf_range(8.0, 32.0)) if is_sally else fort.get_garrison_spawn_world(idx)
	_ysort_layer.add_child(unit)
	unit.setup(unit_type, CombatUnit.Team.ENEMY, cfg, _combat_colors)
	unit.is_sally_raider = is_sally
	unit.z_index = 0 if is_sally else 15
	unit.apply_day_scaling(
		(1.0 + float(day_steps) * _unit_hp_scale) * ch_hp,
		(1.0 + float(day_steps) * _unit_dmg_scale) * ch_dmg
	)
	unit.died.connect(_on_combat_unit_died)
	_enemy_units.append(unit)


func _damage_active_fortress_keep(amount: int) -> void:
	var fort: EnemyFortress = _forest_ground.get_active_fortress()
	if fort != null and not fort.is_destroyed:
		fort.take_keep_damage(amount, _combat_vfx)


func _on_fortress_tower_destroyed(fort: EnemyFortress, _tower_idx: int) -> void:
	var left: int = fort.get_alive_tower_count()
	if left > 0:
		_show_status_alert("%s cannon tower destroyed! (%d remaining)" % [fort.display_name, left])
	else:
		_show_status_alert("All %s towers neutralized — Keep armor weakened!" % fort.display_name)


func _on_fortress_destroyed(fort: EnemyFortress) -> void:
	if fort == null:
		return
	var c_key: String = _fortress_conquest_key(fort.fortress_id)
	_conquered_fortresses[c_key] = true
	_fortress_siege_active = false
	_clear_enemy_units()
	_siege_ramp_button.visible = false
	AudioManager.play_sfx("victory_fanfare")
	AudioManager.play_sfx("explosion_heavy", 1.1)
	if _combat_vfx != null and is_instance_valid(_combat_vfx):
		_combat_vfx.spawn_explosion(fort.global_position, 2.2)
	if _forest_ground != null and is_instance_valid(_forest_ground):
		_forest_ground.record_ground_decal(fort.global_position, "vfx_scorch_mark", 1.8)
		_forest_ground.record_ground_decal(fort.global_position + Vector2(36.0, 20.0), "ground_blast_crater", 1.5)

	var ch: Dictionary = _get_current_chapter_cfg()
	var loot_mult: float = maxf(1.0, float(ch.get("loot_mult", 1.0)))
	var loot_lines: Array[String] = []
	if not _claimed_fortress_loot.has(c_key):
		_claimed_fortress_loot[c_key] = true
		var l_coal: float = round(float(fort.loot_cfg.get("coal", 50)) * loot_mult)
		var l_lumber: int = int(round(float(fort.loot_cfg.get("lumber", 30)) * loot_mult))
		var l_planks: int = int(round(float(fort.loot_cfg.get("planks", 12)) * loot_mult))
		var l_steel: int = int(round(float(fort.loot_cfg.get("steel", 6)) * loot_mult))
		var l_relics: int = maxi(1, int(round(float(fort.loot_cfg.get("relics", 1)) * loot_mult)))
		_titan_chassis.award_fortress_loot(l_coal, l_lumber, l_planks, l_steel, l_relics)
		loot_lines.append("+%d Relics  |  +%d Steel  |  +%d Coal  |  +%d Lumber  |  +%d Planks" % [
			l_relics, l_steel, int(l_coal), l_lumber, l_planks
		])
		var bp_id: String = str(fort.loot_cfg.get("blueprint_id", ""))
		var bp_label: String = str(fort.loot_cfg.get("blueprint_label", ""))
		if not bp_id.is_empty() and not _unlocked_blueprints.has(bp_id):
			_unlocked_blueprints[bp_id] = true
			_apply_blueprint_bonuses()
			loot_lines.append("Blueprint Unlocked: %s" % bp_label)

	if _active_game_mode == "survival":
		var surv_raw: Variant = _game_modes_cfg.get("survival", {})
		var surv_cfg: Dictionary = surv_raw if surv_raw is Dictionary else {}
		var bonus_pts: int = int(surv_cfg.get("score_per_titan", 600))
		_survival_score += bonus_pts
		_titan_chassis.restore_furnace_hp()
		_update_mode_badge()
		if _radar_minimap != null and is_instance_valid(_radar_minimap):
			_radar_minimap.refresh_now()
		_show_status_alert("ENEMY KEEP SHATTERED! +%d Survival Score & Full Spoils!" % bonus_pts)
		return

	if _active_game_mode == "normal":
		SaveManager.record_normal_result(true)
		_titan_chassis.restore_furnace_hp()
		if _radar_minimap != null and is_instance_valid(_radar_minimap):
			_radar_minimap.refresh_now()
		_last_result_was_victory = true
		_pending_advance_chapter_from_result = false
		_result_title_label.text = "SKIRMISH VICTORY"
		_result_title_label.add_theme_color_override("font_color", Color("#8AC8A0"))
		_result_body_label.text = "%s conquered in %s!\n%s" % [fort.display_name, _get_biome_display_name(_active_biome_id), "\n".join(loot_lines)]
		_result_action_button.text = "Play Skirmish Again"
		if _result_main_menu_button != null and is_instance_valid(_result_main_menu_button):
			_result_main_menu_button.visible = true
		_battle_result_overlay.visible = true
		return

	var conquered_iron_citadel: bool = (fort.fortress_id == "iron_citadel" or _forest_ground.current_sector_index >= 2)
	_pending_advance_chapter_from_result = false
	if conquered_iron_citadel and _chapter_index + 1 < _chapters.size():
		_next_chapter_unlocked = true
		_pending_advance_chapter_from_result = true
		var next_ch: Dictionary = _chapters[_chapter_index + 1]
		loot_lines.append("\nForward Chapter Unlocked: %s!" % str(next_ch.get("name", "Next Chapter")))
	elif conquered_iron_citadel:
		loot_lines.append("\nAll Sovereign Citadels of %s have fallen!" % str(ch.get("name", "The Iron Crown")))

	_titan_chassis.restore_furnace_hp()
	_save_checkpoint()
	SaveManager.save_slot(SaveManager.autosave_id, _serialize_game_state())
	_radar_minimap.refresh_now()

	_last_result_was_victory = true
	_result_title_label.text = "%s CONQUERED" % fort.display_name.to_upper()
	_result_title_label.add_theme_color_override("font_color", Color("#C88A6B"))
	_result_body_label.text = "Garrison broken and Keep shattered!\n%s" % "\n".join(loot_lines)
	if _pending_advance_chapter_from_result:
		var next_ch_name: String = str(_chapters[_chapter_index + 1].get("name", "Next Chapter"))
		_result_action_button.text = "Advance to %s" % next_ch_name
	else:
		_result_action_button.text = "Claim Spoils & Continue"
	if _result_main_menu_button != null and is_instance_valid(_result_main_menu_button):
		_result_main_menu_button.visible = true
	_battle_result_overlay.visible = true


func _launch_next_campaign_chapter() -> void:
	if _chapter_index + 1 >= _chapters.size():
		return
	SaveManager.save_slot(SaveManager.autosave_id, _serialize_game_state())
	_chapter_index += 1
	_next_chapter_unlocked = false
	_apply_current_chapter_scaling()
	_update_chapter_badge()
	# Carry over full multi-floor Titan (F1-F3), placed buildings, weapon sponsons, veteran Workers,
	# stockpiles, Relics, Blueprints, and Heart Furnace tier directly into Sector 1 of the new chapter!
	_transition_to_sector_index(0, false, true)


func _launch_free_expedition_loop() -> void:
	SaveManager.save_slot(SaveManager.autosave_id, _serialize_game_state())
	_expedition_loop += 1
	_transition_to_sector_index(0, true, false)


func _transition_to_sector_index(target_index: int, is_loop: bool = false, is_new_chapter: bool = false) -> void:
	# Clear sector-local combat/enemy entities while keeping player Titan deck, buildings, crew, Relics & Furnace intact
	_stop_fortress_siege()
	_clear_all_combat_units()
	_combat_vfx.clear_all()
	_speech_bubbles.clear_all()
	_harpoon_bridge.reset_grapple()
	if _enemy_titan != null and is_instance_valid(_enemy_titan):
		_enemy_titan.queue_free()
		_enemy_titan = null

	_rival_spawned = false
	_battle_active = false
	_scout_warning_active = false
	_scout_warning_timer = 0.0
	_gateway_prompt_dismissed = false
	_fire_harpoons_button.visible = false
	_siege_ramp_button.visible = false
	_refresh_scout_alert_banner()
	_update_day_badge()
	_update_chapter_badge()
	_destination_marker.hide_marker()

	_apply_current_chapter_scaling()
	var next_cfg: Dictionary = _forest_ground.load_sector(target_index, _ysort_layer)
	_bind_active_fortress()
	_titan_chassis.prepare_sector_transition(_forest_ground.sector_spawn_pos)
	_titan_chassis.award_sector_survival_xp()
	_apply_sector_config(next_cfg, true)
	_last_titan_pos = _titan_chassis.global_position
	_sync_ysort_depth_bands(true)
	_camera.focus_world_position(_deck_grid.get_grid_center_global(), true)
	_update_outpost_proximity()
	_update_fortress_siege_proximity()
	_radar_minimap.refresh_now()

	if not is_loop and not is_new_chapter:
		_trigger_sector_dispatch(target_index)
	_check_endgame_twist_trigger()

	# Save arrival sector checkpoint
	_save_checkpoint()
	SaveManager.save_slot(SaveManager.autosave_id, _serialize_game_state())
	if is_new_chapter:
		var ch: Dictionary = _get_current_chapter_cfg()
		_show_status_alert("%s Begun! Full Titan & Veteran Crew Carried Over." % str(ch.get("name", "Next Chapter")))
	elif is_loop:
		_show_status_alert("Free Expedition+ #%d — Returned to %s!" % [_expedition_loop, str(next_cfg.get("short_name", "Timber Forest"))])
	else:
		_show_status_alert("Entered %s (Checkpoint Saved)" % str(next_cfg.get("name", "Next Sector")))


func _check_sector_gateway() -> void:
	if _titan_chassis.is_grappled or _battle_active or _fortress_siege_active:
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
	elif _can_advance_campaign_chapter():
		var next_ch: Dictionary = _chapters[_chapter_index + 1]
		_gateway_title_label.text = "FORWARD CAMPAIGN CHAPTER UNLOCKED"
		_gateway_body_label.text = "Advance into %s?\n%s\n\nYour entire multi-floor Titan (F1–F3), polyomino buildings, weapon sponsons, Veteran Workers, stockpiles, Relics, and Heart Furnace tier carry over against stronger enemy Citadels and richer spoils." % [
			str(next_ch.get("name", "Next Chapter")),
			str(next_ch.get("subtitle", "")),
		]
		_advance_sector_button.visible = true
		_advance_sector_button.text = "Advance to %s" % str(next_ch.get("code", "Next Chapter"))
		_stay_sector_button.text = "Stay in Sector 3"
	elif _unlocked_ending == "ending_seal":
		_gateway_title_label.text = "FREE EXPEDITION+ FRONTIER"
		_gateway_body_label.text = "The Heart Furnace is sealed for endless expeditions (Loop #%d).\nReturn to Sector 1 — Timber Forest with your upgraded Titan, deck buildings, Relics, and Veteran crew intact?" % _expedition_loop
		_advance_sector_button.visible = true
		_advance_sector_button.text = "Loop to Sector 1 (NG+)"
		_stay_sector_button.text = "Stay in Sector 3"
	else:
		_gateway_title_label.text = "IRON WASTES FRONTIER"
		_gateway_body_label.text = "You have reached the far frontier of Sector 3 — Iron Wastes.\nConquer the Iron Citadel or resolve the Heart Furnace Reckoning to unlock the next Forward Campaign Chapter."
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
	if _forest_ground.has_next_sector():
		SaveManager.save_slot(SaveManager.autosave_id, _serialize_game_state())
		_transition_to_sector_index(_forest_ground.current_sector_index + 1, false, false)
	elif _can_advance_campaign_chapter():
		_launch_next_campaign_chapter()
	elif _unlocked_ending == "ending_seal":
		_launch_free_expedition_loop()
	else:
		_gateway_prompt_dismissed = true


func _load_market_config() -> void:
	var cfg: Dictionary = _read_json_dict(LOGISTICS_CONFIG_PATH)
	var m_raw: Variant = cfg.get("market", {})
	var m_cfg: Dictionary = m_raw if m_raw is Dictionary else {}
	_market_refresh_interval = maxf(8.0, float(m_cfg.get("rate_refresh_interval_sec", _market_refresh_interval)))
	_market_refresh_timer = _market_refresh_interval
	_market_min_mult = clampf(float(m_cfg.get("min_rate_multiplier", _market_min_mult)), 0.4, 1.0)
	_market_max_mult = clampf(float(m_cfg.get("max_rate_multiplier", _market_max_mult)), 1.0, 2.5)
	_market_sell_ratio = clampf(float(m_cfg.get("sell_return_ratio", _market_sell_ratio)), 0.35, 0.95)

	_market_commodities.clear()
	var comm_raw: Variant = m_cfg.get("commodities", [])
	if comm_raw is Array:
		for item in comm_raw as Array:
			if item is Dictionary:
				_market_commodities.append((item as Dictionary).duplicate(true))
	if _market_commodities.is_empty():
		_market_commodities = [
			{ "id": "coal", "label": "Coal Fuel", "resource_type": "coal", "batch_amount": 18, "currency_type": "planks", "base_buy_cost": 4 },
			{ "id": "lumber", "label": "Timber Lumber", "resource_type": "lumber", "batch_amount": 20, "currency_type": "coal", "base_buy_cost": 9 },
			{ "id": "planks", "label": "Milled Planks", "resource_type": "planks", "batch_amount": 6, "currency_type": "coal", "base_buy_cost": 10 },
			{ "id": "ore", "label": "Iron Ore", "resource_type": "ore", "batch_amount": 12, "currency_type": "coal", "base_buy_cost": 11 },
			{ "id": "steel", "label": "Steel Plates", "resource_type": "steel", "batch_amount": 3, "currency_type": "coal", "base_buy_cost": 15 },
			{ "id": "food", "label": "Hot Rations", "resource_type": "food", "batch_amount": 24, "currency_type": "coal", "base_buy_cost": 8 },
		]
	_roll_market_rates()


func _roll_market_rates() -> void:
	for comm in _market_commodities:
		var cid: String = str(comm.get("id", ""))
		if not cid.is_empty():
			var r: float = snappedf(randf_range(_market_min_mult, _market_max_mult), 0.02)
			_market_rates[cid] = r
	if _market_overlay.visible:
		_refresh_market_modal()


func _tick_market_rates(delta: float) -> void:
	_market_refresh_timer -= delta
	if _market_refresh_timer <= 0.0:
		_market_refresh_timer = _market_refresh_interval
		_roll_market_rates()


func _get_resource_amount_and_cap(res_type: String) -> Vector2i:
	match res_type:
		"coal":
			return Vector2i(ceili(_titan_chassis.coal), int(round(_titan_chassis.max_coal)))
		"lumber":
			return Vector2i(_titan_chassis.lumber, _titan_chassis.max_lumber)
		"planks":
			return Vector2i(_titan_chassis.planks, _titan_chassis.max_planks)
		"ore":
			return Vector2i(_titan_chassis.ore, _titan_chassis.max_ore)
		"steel":
			return Vector2i(_titan_chassis.steel, _titan_chassis.max_steel)
		"food":
			return Vector2i(ceili(_titan_chassis.food), int(round(_titan_chassis.max_food)))
	return Vector2i(0, 100)


func _on_market_button_pressed() -> void:
	if _pause_overlay.visible or _battle_result_overlay.visible or _sector_gateway_overlay.visible or _outpost_overlay.visible:
		return
	AudioManager.play_sfx("ui_click")
	if _market_overlay.visible:
		_close_market_modal()
		return
	if not _titan_chassis.has_marketplace:
		_show_status_alert("Build a Deck Marketplace (L3) on deck to trade anywhere!")
		return
	_open_market_modal()


func _open_market_modal() -> void:
	_comms_overlay.visible = false
	_comms_toggle_button.set_pressed_no_signal(false)
	get_tree().paused = true
	_apply_sim_speed()
	if _highlight_pulse_layer != null and is_instance_valid(_highlight_pulse_layer):
		_highlight_pulse_layer.clear_target()
	_market_feedback_label.text = ""
	_market_overlay.visible = true
	_refresh_market_modal()


func _close_market_modal() -> void:
	AudioManager.play_sfx("ui_click")
	_market_overlay.visible = false
	get_tree().paused = false
	_apply_sim_speed()
	_refresh_highlight_target()


func _refresh_market_modal() -> void:
	_market_subtitle_label.text = "Expedition Exchange — live rates shift in %ds" % maxi(1, ceili(_market_refresh_timer))
	for child in _market_content_vbox.get_children():
		child.queue_free()

	for comm in _market_commodities:
		var cid: String = str(comm.get("id", ""))
		var res_type: String = str(comm.get("resource_type", cid))
		var cur_type: String = str(comm.get("currency_type", "coal"))
		var batch_amt: int = maxi(1, int(comm.get("batch_amount", 10)))
		var base_cost: float = maxf(1.0, float(comm.get("base_buy_cost", 8)))
		var rate: float = clampf(float(_market_rates.get(cid, 1.0)), _market_min_mult, _market_max_mult)
		var buy_cost: int = maxi(1, int(round(base_cost * rate)))
		var sell_payout: int = maxi(1, int(round(float(buy_cost) * _market_sell_ratio)))
		var pct_delta: int = int(round((rate - 1.0) * 100.0))
		var rate_tag: String = "PAR" if abs(pct_delta) <= 3 else (("+%d%% HIGH" % pct_delta) if pct_delta > 0 else ("%d%% LOW" % pct_delta))
		var rate_col: Color = Color("#F4EFE6") if abs(pct_delta) <= 3 else (Color("#D98866") if pct_delta > 0 else Color("#8AC8A0"))

		var stock_cap: Vector2i = _get_resource_amount_and_cap(res_type)
		var cur_cap: Vector2i = _get_resource_amount_and_cap(cur_type)

		var row: PanelContainer = _make_modal_row_panel()
		var hbox := HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 10)
		row.add_child(hbox)

		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_theme_constant_override("separation", 2)
		hbox.add_child(info)

		var title_row := HBoxContainer.new()
		title_row.add_theme_constant_override("separation", 10)
		info.add_child(title_row)

		var title_lbl := Label.new()
		title_lbl.text = "%s  (%d / %d)" % [str(comm.get("label", res_type.capitalize())), stock_cap.x, stock_cap.y]
		title_lbl.add_theme_font_size_override("font_size", 17)
		title_lbl.add_theme_color_override("font_color", Color("#F4EFE6"))
		title_row.add_child(title_lbl)

		var badge_lbl := Label.new()
		badge_lbl.text = rate_tag
		badge_lbl.add_theme_font_size_override("font_size", 14)
		badge_lbl.add_theme_color_override("font_color", rate_col)
		title_row.add_child(badge_lbl)

		var sub_lbl := Label.new()
		sub_lbl.text = "Batch: %d %s  •  Priced in %s (%d/%d)" % [
			batch_amt,
			_format_resource_name(res_type),
			_format_resource_name(cur_type),
			cur_cap.x,
			cur_cap.y,
		]
		sub_lbl.add_theme_font_size_override("font_size", 13)
		sub_lbl.add_theme_color_override("font_color", Color("#C88A6B"))
		info.add_child(sub_lbl)

		var buy_btn: Button = _make_modal_action_button("Buy +%d\n-%d %s" % [batch_amt, buy_cost, _format_resource_name(cur_type)], 136, 46)
		buy_btn.disabled = (not _titan_chassis.has_resource_amount(cur_type, float(buy_cost))) or (stock_cap.x >= stock_cap.y)
		buy_btn.pressed.connect(func() -> void:
			_execute_market_buy(res_type, batch_amt, cur_type, buy_cost)
		)
		hbox.add_child(buy_btn)

		var sell_btn: Button = _make_modal_action_button("Sell -%d\n+%d %s" % [batch_amt, sell_payout, _format_resource_name(cur_type)], 136, 46)
		sell_btn.disabled = (not _titan_chassis.has_resource_amount(res_type, float(batch_amt))) or (cur_cap.x >= cur_cap.y)
		sell_btn.pressed.connect(func() -> void:
			_execute_market_sell(res_type, batch_amt, cur_type, sell_payout)
		)
		hbox.add_child(sell_btn)

		_market_content_vbox.add_child(row)


func _execute_market_buy(res_type: String, batch_amt: int, cur_type: String, buy_cost: int) -> void:
	if not _titan_chassis.spend_resource_amount(cur_type, float(buy_cost)):
		_market_feedback_label.text = "Not enough %s!" % _format_resource_name(cur_type)
		return
	_titan_chassis.add_resource_amount(res_type, float(batch_amt), true)
	_market_feedback_label.text = "Purchased +%d %s for %d %s." % [
		batch_amt,
		_format_resource_name(res_type),
		buy_cost,
		_format_resource_name(cur_type),
	]
	_refresh_market_modal()


func _execute_market_sell(res_type: String, batch_amt: int, cur_type: String, sell_payout: int) -> void:
	if not _titan_chassis.spend_resource_amount(res_type, float(batch_amt)):
		_market_feedback_label.text = "Not enough %s to sell!" % _format_resource_name(res_type)
		return
	_titan_chassis.add_resource_amount(cur_type, float(sell_payout), true)
	_market_feedback_label.text = "Sold %d %s for +%d %s." % [
		batch_amt,
		_format_resource_name(res_type),
		sell_payout,
		_format_resource_name(cur_type),
	]
	_refresh_market_modal()


func _on_induct_worker_pressed() -> void:
	if _battle_result_overlay.visible or _pause_overlay.visible or _outpost_overlay.visible or _market_overlay.visible:
		return
	var res: Dictionary = _titan_chassis.try_induct_worker()
	if bool(res.get("ok", false)):
		AudioManager.play_sfx("ui_click")
		_show_status_alert("Inducted Deck Worker (%d/%d)!" % [int(res["worker_count"]), int(res["max_workers"])])
	else:
		_show_status_alert(str(res.get("reason", "Cannot induct worker")))
	_update_logistics_hud()


func _on_logistics_changed() -> void:
	_on_lumber_changed(_titan_chassis.lumber)
	_on_planks_changed(_titan_chassis.planks)
	_on_ore_changed(_titan_chassis.ore)
	_on_steel_changed(_titan_chassis.steel)
	_update_logistics_hud()


func _update_logistics_hud() -> void:
	var alive_squad: int = _get_alive_player_squad_count()
	_crew_cap_value_label.text = "W %d/%d  •  S %d/%d" % [
		_titan_chassis.worker_count,
		_titan_chassis.max_workers,
		alive_squad,
		_titan_chassis.max_squad,
	]
	_squad_title_label.text = "SQUAD %d/%d" % [alive_squad, _titan_chassis.max_squad]
	if _titan_chassis.worker_count >= _titan_chassis.max_workers:
		_induct_worker_button.text = "Workers %d/%d (Max)" % [_titan_chassis.worker_count, _titan_chassis.max_workers]
	else:
		_induct_worker_button.text = "+Worker %d/%d (%dL %dF)" % [
			_titan_chassis.worker_count,
			_titan_chassis.max_workers,
			_titan_chassis.worker_induct_lumber_cost,
			int(round(_titan_chassis.worker_induct_food_cost)),
		]
	if _titan_chassis.has_marketplace:
		_market_button.text = "Market"
		_market_button.modulate = Color(1.0, 1.0, 1.0, 1.0)
	else:
		_market_button.text = "Market +"
		_market_button.modulate = Color(0.82, 0.78, 0.74, 0.65)


func _load_director_config() -> void:
	_director_config = _read_json_dict(AI_DIRECTOR_CONFIG_PATH)
	var clock_raw: Variant = _director_config.get("day_clock", {})
	var clock: Dictionary = clock_raw if clock_raw is Dictionary else {}
	_expedition_day = maxi(1, int(clock.get("starting_day", 1)))
	_day_duration_sec = maxf(20.0, float(clock.get("day_duration_sec", _day_duration_sec)))
	_scout_warning_lead_sec = maxf(5.0, float(clock.get("scout_warning_lead_sec", _scout_warning_lead_sec)))
	_day_hp_scale = maxf(0.0, float(clock.get("hp_scale_per_day", _day_hp_scale)))
	_day_armor_scale = maxf(0.0, float(clock.get("armor_reduction_per_day", _day_armor_scale)))
	_max_armor_reduction = clampf(float(clock.get("max_armor_reduction", _max_armor_reduction)), 0.0, 0.55)
	_squad_bonus_interval = maxi(1, int(clock.get("squad_bonus_every_n_days", _squad_bonus_interval)))
	_max_bonus_squad = maxi(0, int(clock.get("max_bonus_squad_units", _max_bonus_squad)))
	_unit_hp_scale = maxf(0.0, float(clock.get("unit_hp_scale_per_day", _unit_hp_scale)))
	_unit_dmg_scale = maxf(0.0, float(clock.get("unit_dmg_scale_per_day", _unit_dmg_scale)))

	var cf_raw: Variant = _director_config.get("enemy_counterfire", {})
	var cf: Dictionary = cf_raw if cf_raw is Dictionary else {}
	_cf_range = maxf(600.0, float(cf.get("range_px", _cf_range)))
	_cf_cooldown = maxf(1.2, float(cf.get("cooldown_sec", _cf_cooldown)))
	_cf_base_dmg = maxi(6, int(cf.get("base_damage", _cf_base_dmg)))
	_cf_dmg_per_day = maxi(0, int(cf.get("damage_per_day", _cf_dmg_per_day)))
	_building_repair_sec = maxf(4.0, float(cf.get("building_repair_time_sec", _building_repair_sec)))
	_defender_leash_px = maxf(120.0, float(cf.get("defender_engage_leash_px", _defender_leash_px)))

	_doctrines.clear()
	var doc_raw: Variant = _director_config.get("doctrines", {})
	if doc_raw is Dictionary:
		for dk in (doc_raw as Dictionary).keys():
			var dv: Variant = (doc_raw as Dictionary)[dk]
			if dv is Dictionary:
				_doctrines[str(dk)] = (dv as Dictionary).duplicate(true)


func _get_doctrine_cfg(doc_id: String) -> Dictionary:
	if _doctrines.has(doc_id):
		return _doctrines[doc_id] as Dictionary
	return {
		"id": "dreadnought_vanguard",
		"name": "Dreadnought Vanguard",
		"callout": "Balanced warband closing for full boarding assault",
		"titan_hp_multiplier": 1.15,
		"bonus_armor": 0.06,
		"speed_multiplier": 1.0,
		"counterfire_cooldown_multiplier": 1.0,
		"initial_squad": ["vanguard", "rifleman", "breacher"],
		"reinforce_pool": ["vanguard", "rifleman", "breacher"],
	}


func _update_day_badge() -> void:
	_day_badge_label.text = "DAY %d" % _expedition_day
	if _scout_warning_active:
		_summon_rival_button.text = "Launch Raid Now"
	else:
		_summon_rival_button.text = "Next Day Raid"


func _refresh_scout_alert_banner() -> void:
	if not _scout_warning_active:
		_scout_alert_panel.visible = false
		return
	var doc: Dictionary = _get_doctrine_cfg(_pending_doctrine_id)
	var doc_name: String = str(doc.get("name", "Raider"))
	_scout_alert_panel.visible = true
	_scout_alert_label.text = "SCOUT ALERT (DAY %d): %s Warband from %s in %ds!" % [
		_expedition_day,
		doc_name,
		_scout_direction_label,
		maxi(1, ceili(_scout_warning_timer)),
	]


func _select_adaptive_doctrine() -> Dictionary:
	var profile: Dictionary = _titan_chassis.get_deck_tactical_profile()
	var port_sp: int = int(profile.get("port_sponsons", 0))
	var stbd_sp: int = int(profile.get("stbd_sponsons", 0))
	var armories: int = int(profile.get("heavy_armories", 0))
	var f_tier: int = int(profile.get("furnace_tier", 1))
	var is_anchored: bool = bool(profile.get("anchored", false))
	var low_coal: bool = bool(profile.get("low_coal", false))
	var low_food: bool = bool(profile.get("low_food", false))

	var chosen_id: String = "dreadnought_vanguard"
	var spawn_dir := Vector2(1.0, -0.22).normalized()
	var dir_label: String = "East"

	if armories >= 1 or f_tier >= 2:
		chosen_id = "siege_breaker"
	elif port_sp != stbd_sp or (port_sp + stbd_sp) > 0:
		chosen_id = "flank_broadside"
		# Target whichever flank (Port=West vs Starboard=East) has fewer mounted weapon sponsons!
		if port_sp < stbd_sp:
			spawn_dir = Vector2(-1.0, 0.22).normalized()
			dir_label = "West (Port)"
		elif stbd_sp < port_sp:
			spawn_dir = Vector2(1.0, -0.22).normalized()
			dir_label = "East (Starboard)"
		else:
			if _titan_chassis.global_position.x > 500.0:
				spawn_dir = Vector2(-1.0, 0.22).normalized()
				dir_label = "West (Port)"
			else:
				spawn_dir = Vector2(1.0, -0.22).normalized()
				dir_label = "East (Starboard)"
	elif is_anchored or low_coal or low_food:
		chosen_id = "raider_harasser"
	elif _expedition_day >= 3:
		chosen_id = "dreadnought_vanguard"
	else:
		chosen_id = "raider_harasser"

	if chosen_id != "flank_broadside":
		if _titan_chassis.global_position.x > 500.0:
			spawn_dir = Vector2(-1.0, -0.22).normalized()
			dir_label = "West"
		else:
			spawn_dir = Vector2(1.0, -0.22).normalized()
			dir_label = "East"

	return {
		"doctrine_id": chosen_id,
		"spawn_dir": spawn_dir,
		"dir_label": dir_label,
	}


func _begin_scout_warning() -> void:
	var plan: Dictionary = _select_adaptive_doctrine()
	_pending_doctrine_id = str(plan.get("doctrine_id", "dreadnought_vanguard"))
	_scout_spawn_dir = plan.get("spawn_dir", Vector2(1.0, -0.22)) as Vector2
	_scout_direction_label = str(plan.get("dir_label", "East"))
	_scout_warning_active = true
	_scout_warning_timer = _scout_warning_lead_sec
	_rival_spawned = true

	var doc: Dictionary = _get_doctrine_cfg(_pending_doctrine_id)
	AudioManager.play_sfx("harpoon_lock")
	_refresh_scout_alert_banner()
	_update_day_badge()
	_show_status_alert("Day %d: %s — %s" % [
		_expedition_day,
		str(doc.get("name", "Warband")),
		str(doc.get("callout", "Prepare defenses!")),
	])
	_on_crew_speech_event("rival_spotted")
	if _radar_drawer_panel.visible:
		_radar_minimap.refresh_now()


func _tick_expedition_day_and_director(delta: float) -> void:
	_titan_chassis.tick_building_repairs(delta)
	if _active_game_mode == "survival":
		return

	# Advance Expedition Day clock continuously while active
	_day_elapsed_sec += delta
	if _day_elapsed_sec >= _day_duration_sec:
		_day_elapsed_sec -= _day_duration_sec
		_expedition_day += 1
		_update_day_badge()
		if _enemy_titan == null and not _scout_warning_active:
			_begin_scout_warning()
		else:
			_show_status_alert("Expedition Day %d — Raiders grow stronger!" % _expedition_day)

	# Initial patrol countdown triggers a Scout Warning rather than a silent spawn
	if not _rival_spawned and not _scout_warning_active and _enemy_titan == null:
		_auto_spawn_timer -= delta
		if _auto_spawn_timer <= 0.0:
			_begin_scout_warning()

	if _scout_warning_active:
		_scout_pulse_phase = fmod(_scout_pulse_phase + delta * 5.2, TAU)
		_scout_alert_panel.modulate = Color(1.0, 0.88 + 0.12 * sin(_scout_pulse_phase), 0.88 + 0.12 * sin(_scout_pulse_phase), 1.0)
		_scout_warning_timer -= delta
		if _scout_warning_timer <= 0.0:
			_scout_warning_active = false
			_scout_alert_panel.visible = false
			_spawn_rival_titan(_pending_doctrine_id, _scout_spawn_dir)
		else:
			_refresh_scout_alert_banner()


func _process(delta: float) -> void:
	var unscaled_dt: float = clampf(delta / maxf(0.05, Engine.time_scale), 0.0, 0.1)

	# Debug FPS readout (always live even while paused, visibility controlled by settings)
	if _fps_panel != null and is_instance_valid(_fps_panel):
		_fps_panel.visible = SaveManager.show_debug_fps
		if _fps_panel.visible and _fps_label != null and is_instance_valid(_fps_label):
			_fps_accum += unscaled_dt
			if _fps_accum >= 0.25:
				_fps_accum = 0.0
				var q_tag: String = SaveManager.quality_tier.substr(0, 3).to_upper()
				_fps_label.text = "FPS %d • %s" % [int(Engine.get_frames_per_second()), q_tag]

	# Hit-stop & slow-motion harpoon lock decay (real-time unscaled timers)
	var time_fx_changed: bool = false
	if _hit_stop_timer > 0.0:
		_hit_stop_timer = maxf(0.0, _hit_stop_timer - unscaled_dt)
		if _hit_stop_timer <= 0.0:
			time_fx_changed = true
	if _slowmo_timer > 0.0:
		_slowmo_timer = maxf(0.0, _slowmo_timer - unscaled_dt)
		if _slowmo_timer <= 0.0:
			time_fx_changed = true
	if time_fx_changed:
		_apply_sim_speed()

	if _in_main_menu or get_tree().paused or _pause_overlay.visible or _outpost_overlay.visible or _market_overlay.visible or _mission_select_overlay.visible:
		return

	if _harpoon_yank_cooldown > 0.0:
		_harpoon_yank_cooldown = maxf(0.0, _harpoon_yank_cooldown - delta)

	# Kill-streak window decay & unit bonus propagation
	if _kill_streak_timer > 0.0:
		_kill_streak_timer = maxf(0.0, _kill_streak_timer - delta)
		if _kill_streak_timer <= 0.0:
			_kill_streak_count = 0
			_kill_streak_dmg_bonus = 0.0
			if _streak_panel != null and is_instance_valid(_streak_panel):
				_streak_panel.visible = false
	for u in _player_units:
		if is_instance_valid(u):
			u.streak_damage_bonus = _kill_streak_dmg_bonus

	# Solid Titan-vs-Titan Collision (Section 7: hulls & legs push, slide, and stop without overlapping!)
	if _enemy_titan != null and is_instance_valid(_enemy_titan):
		var col_res: Dictionary = _titan_chassis.resolve_titan_collision(_enemy_titan)
		if bool(col_res.get("ram_hit", false)):
			var ram_raw: Variant = _weapons_cfg.get("ram_charge", {})
			var ram_cfg: Dictionary = ram_raw if ram_raw is Dictionary else {}
			var ram_dmg: int = maxi(40, int(round(float(ram_cfg.get("impact_damage", 170)) * (1.0 + _kill_streak_dmg_bonus))))
			var kb_px: float = float(ram_cfg.get("knockback_px", 185.0))
			var impact_pos: Vector2 = col_res.get("impact_pos", _enemy_titan.global_position) as Vector2
			var sep_dir: Vector2 = col_res.get("sep_normal", Vector2.RIGHT) as Vector2
			_enemy_titan.take_furnace_damage(ram_dmg)
			_enemy_titan.apply_knockback(sep_dir * kb_px * 3.2)
			_combat_vfx.spawn_damage_tick(impact_pos, ram_dmg, Color("#E87A3E"), true)
			_combat_vfx.spawn_banner_callout(impact_pos, "RAM IMPACT!", Color("#F4EFE6"))
			_combat_vfx.spawn_debris_burst(impact_pos, int(ram_cfg.get("debris_count", 14)), Color("#E87A3E"), Color("#F4EFE6"))
			_camera.add_shake(float(ram_cfg.get("shake_intensity", 18.0)))
			_trigger_hit_stop(float(ram_cfg.get("hit_stop_sec", 0.085)))
			AudioManager.play_sfx("breacher_blast")
			_show_status_alert("RAM IMPACT! %d damage & hull knockback!" % ram_dmg)

	# Keep staged soldiers on deck riding cleanly with the player Titan (leave disembarked land squads on terrain!)
	var titan_delta: Vector2 = _titan_chassis.global_position - _last_titan_pos
	_last_titan_pos = _titan_chassis.global_position
	if titan_delta.length_squared() > 0.0001 and not _harpoon_bridge.is_bridge_ready() and not _fortress_siege_active:
		var rally_on_deck: bool = _has_rally_point and _titan_chassis.is_world_point_under_hull(_rally_world_pos)
		for unit in _player_units:
			if is_instance_valid(unit) and not unit.is_dead:
				if not _has_rally_point or rally_on_deck or _titan_chassis.is_world_point_under_hull(unit.global_position):
					unit.global_position += titan_delta
		if rally_on_deck:
			_rally_world_pos += titan_delta
			_combat_vfx.set_rally_banner(true, _rally_world_pos)

	if _battle_result_overlay.visible or _sector_gateway_overlay.visible:
		return

	_check_sector_gateway()
	_update_outpost_proximity()
	_update_fortress_siege_proximity()
	_tick_allied_tribute(delta)
	_tick_market_rates(delta)
	_tick_expedition_day_and_director(delta)

	var active_fortress: EnemyFortress = _forest_ground.get_active_fortress()
	if active_fortress != null:
		# Ram Charge slamming into an Enemy Castle Gate!
		if _titan_chassis.is_ram_charging and not _titan_chassis._ram_hit_fortress and not active_fortress.is_destroyed:
			if _titan_chassis.global_position.distance_to(active_fortress.global_position) <= 560.0:
				_titan_chassis._ram_hit_fortress = true
				_titan_chassis.is_ram_charging = false
				var ram_raw: Variant = _weapons_cfg.get("ram_charge", {})
				var ram_cfg: Dictionary = ram_raw if ram_raw is Dictionary else {}
				var c_dmg: int = maxi(40, int(ram_cfg.get("castle_damage", 150)))
				active_fortress.take_keep_damage(c_dmg, _combat_vfx)
				var g_pos: Vector2 = active_fortress.get_gate_world_pos()
				_combat_vfx.spawn_banner_callout(g_pos, "GATE RAMMED!", Color("#E87A3E"))
				_combat_vfx.spawn_debris_burst(g_pos, int(ram_cfg.get("debris_count", 14)), Color("#C88A6B"), Color("#F4EFE6"))
				_camera.add_shake(float(ram_cfg.get("shake_intensity", 18.0)))
				_trigger_hit_stop(float(ram_cfg.get("hit_stop_sec", 0.085)))
				AudioManager.play_sfx("breacher_blast")
				_show_status_alert("RAM CHARGE smashed %s for %d damage!" % [active_fortress.display_name, c_dmg])

		if _fortress_siege_active and not active_fortress.is_destroyed:
			active_fortress.update_siege_ramp_anchor(_titan_chassis.get_siege_ramp_origin_world(active_fortress.get_gate_world_pos()))
		# Sallying garrison soldiers march out of the Castle Gate automatically on sight to intercept the Titan!
		if not active_fortress.is_destroyed and not active_fortress.sally_dispatched and not _battle_active:
			if active_fortress.is_within_sally_range(_titan_chassis.global_position):
				active_fortress.sally_dispatched = true
				for s_i in range(active_fortress.sally_count):
					var g_type: String = active_fortress.garrison_roster[s_i % active_fortress.garrison_roster.size()]
					_spawn_fortress_garrison_unit(active_fortress, g_type, s_i, true)
				AudioManager.play_sfx("harpoon_launch")
				_show_status_alert("ALERT: %s garrison sallying out to intercept!" % active_fortress.display_name)
				_radar_minimap.refresh_now()
		var fort_res: Dictionary = active_fortress.tick_fortress(delta, _titan_chassis, _combat_vfx, _building_repair_sec)
		var fort_disabled: Variant = fort_res.get("disabled_building", null)
		if fort_disabled is DeckBuilding and is_instance_valid(fort_disabled):
			_show_status_alert("Castle artillery wrecked %s — tap rubble to repair!" % (fort_disabled as DeckBuilding).display_name)

	_hud_tick_accum += delta
	if _hud_tick_accum >= _hud_tick_interval:
		_hud_tick_accum = 0.0
		_update_harpoon_range_check()
		_update_step1_combat_buttons()
		_update_step2_hud_buttons()
		_update_step3_hud_buttons()

	# Keep visible strength banners synced with live squad counts
	_titan_chassis.visible_squad_count = _player_units.size()
	if _enemy_titan != null and is_instance_valid(_enemy_titan):
		_enemy_titan.visible_army_count = _enemy_units.size()
		if _siege_assault_mgr != null:
			var arch_msg: String = _enemy_titan.tick_archetype_behavior(delta, _titan_chassis, _siege_assault_mgr, _combat_vfx)
			if not arch_msg.is_empty():
				_show_status_alert(arch_msg)

	# Manned Main Cannon heavy bombardment (boosted by Heart Surge overdrive!)
	var surge_dmg_mult: float = _titan_chassis.get_heart_surge_damage_mult()
	var cannon_res: Dictionary = _titan_chassis.tick_main_cannon(
		delta,
		_enemy_titan,
		active_fortress,
		_combat_vfx,
		(1.0 + _kill_streak_dmg_bonus) * surge_dmg_mult
	)
	if bool(cannon_res.get("fired", false)):
		_camera.add_shake(float(cannon_res.get("shake", 8.0)))
		var hs: float = float(cannon_res.get("hit_stop", 0.04))
		if hs > 0.0:
			_trigger_hit_stop(hs)

	var active_enemy_workers: Array = _enemy_lord.get_active_enemy_workers() if (_enemy_lord != null and is_instance_valid(_enemy_lord)) else []
	_titan_chassis.tick_turrets(
		delta,
		_enemy_units,
		_enemy_titan,
		_combat_vfx,
		active_fortress,
		_sponson_tower_bonus_range,
		_sponson_blueprint_dmg_mult * surge_dmg_mult,
		_player_units,
		active_enemy_workers
	)
	if _titan_chassis != null:
		_titan_chassis.tick_step3_defenses_and_utilities(delta, _player_units, _enemy_units, _siege_assault_mgr, _combat_vfx)
	if _siege_assault_mgr != null and is_instance_valid(_siege_assault_mgr):
		_siege_assault_mgr.tick_siege_engines(delta, _titan_chassis, _enemy_titan, active_fortress, _player_units, _combat_vfx)
	_tick_step4_world_and_boss(delta)
	_tick_step2_living_world(delta)
	_tick_ground_world_hazards(delta)
	if _active_game_mode == "survival":
		_tick_survival_mode(delta)
	_tick_combat(delta)
	_sync_ysort_depth_bands(false)

	# Step 5: Dynamic 3-state music (calm / tense / battle), boiler fuel burn & hull tilt groans
	var in_full_battle: bool = _battle_active or _fortress_siege_active or not _enemy_units.is_empty() or (_active_boss != null and is_instance_valid(_active_boss) and not _active_boss.is_dead)
	var in_tense: bool = _scout_warning_active or (_enemy_titan != null and is_instance_valid(_enemy_titan)) or (_siege_assault_mgr != null and (not _siege_assault_mgr.ladders.is_empty() or not _siege_assault_mgr.siege_towers.is_empty() or not _siege_assault_mgr.battering_rams.is_empty()))
	if in_full_battle:
		AudioManager.set_music_state("battle")
	elif in_tense:
		AudioManager.set_music_state("tense")
	else:
		AudioManager.set_music_state("calm")

	var burn_level: float = 0.0
	if _titan_chassis.heart_surge_active:
		burn_level = 1.45
	elif _titan_chassis.is_ram_charging:
		burn_level = 1.25
	elif _titan_chassis.is_marching:
		burn_level = 0.85
	AudioManager.set_boiler_fuel_burn(burn_level)
	var imb_ratio: float = absf(_titan_chassis.port_weight_tons - _titan_chassis.starboard_weight_tons) / maxf(1.0, _titan_chassis.max_imbalance_tons)
	AudioManager.set_hull_tilt(imb_ratio)

	_mission_eval_accum += delta
	if _mission_eval_accum >= 0.25:
		_mission_eval_accum = 0.0
		_evaluate_mission_progress(false)
		if _highlight_active:
			_refresh_highlight_target()

	_update_concept_art_hud(unscaled_dt)
	_furnace_redraw_accum += unscaled_dt
	if _furnace_redraw_accum >= _deck_redraw_interval:
		_furnace_redraw_accum = 0.0
		if _deck_grid != null and is_instance_valid(_deck_grid):
			_deck_grid.queue_redraw()


func _sync_ysort_depth_bands(force_props: bool = false) -> void:
	if _titan_chassis == null or not is_instance_valid(_titan_chassis):
		return
	var ti_cfg: Dictionary = TerrainPhysics.get_section("titan")
	var behind_z: int = int(ti_cfg.get("ysort_behind_z", 0))
	var titan_z: int = int(ti_cfg.get("ysort_titan_z", 2))
	var front_z: int = int(ti_cfg.get("ysort_front_z", 12))
	_titan_chassis.z_index = titan_z
	var split_y: float = _titan_chassis.get_ysort_line_y()
	if _harpoon_bridge != null and is_instance_valid(_harpoon_bridge):
		_harpoon_bridge.z_index = 11
	var enemy_y: float = -INF
	if _enemy_titan != null and is_instance_valid(_enemy_titan):
		_enemy_titan.z_index = titan_z
		enemy_y = _enemy_titan.get_ysort_line_y()
	if _active_boss != null and is_instance_valid(_active_boss):
		_active_boss.z_index = titan_z
	if _forest_ground != null and is_instance_valid(_forest_ground):
		if force_props or absf(split_y - _last_ysort_titan_y) >= 2.0 or absf(enemy_y - _last_ysort_enemy_y) >= 2.0:
			_forest_ground.sync_prop_depth_bands(split_y, behind_z, front_z, _enemy_titan)
			_last_ysort_titan_y = split_y
			_last_ysort_enemy_y = enemy_y
	for pw in _titan_chassis.get_active_workers():
		if is_instance_valid(pw) and not pw.is_dead:
			var on_ramp_or_hull: bool = pw.is_under_titan_hull or pw.state == DeckWorker.WorkerState.EXITING_RAMP or pw.state == DeckWorker.WorkerState.RECALLING
			pw.z_index = 14 if on_ramp_or_hull else (front_z if pw.global_position.y > split_y else behind_z)
	if _enemy_lord != null and is_instance_valid(_enemy_lord):
		for ew_raw in _enemy_lord.get_active_enemy_workers():
			var ew: EnemyWorker = ew_raw as EnemyWorker
			if ew != null and is_instance_valid(ew) and not ew.is_dead:
				ew.z_index = 14 if ew.is_under_titan_hull else (front_z if ew.global_position.y > split_y else behind_z)


func _on_pause_button_pressed() -> void:
	if _battle_result_overlay.visible or _sector_gateway_overlay.visible or _outpost_overlay.visible or _market_overlay.visible or _mission_select_overlay.visible:
		return
	AudioManager.play_sfx("ui_click")
	if _pause_overlay.visible:
		_close_pause_menu()
	else:
		_open_pause_menu()


func _open_pause_menu() -> void:
	_comms_overlay.visible = false
	_comms_toggle_button.set_pressed_no_signal(false)
	get_tree().paused = true
	_apply_sim_speed()
	if _highlight_pulse_layer != null and is_instance_valid(_highlight_pulse_layer):
		_highlight_pulse_layer.clear_target()
	if _audio_master_slider != null and is_instance_valid(_audio_master_slider):
		_audio_master_slider.set_value_no_signal(AudioManager.master_volume)
	if _audio_sfx_slider != null and is_instance_valid(_audio_sfx_slider):
		_audio_sfx_slider.set_value_no_signal(AudioManager.sfx_volume)
	if _audio_music_slider != null and is_instance_valid(_audio_music_slider):
		_audio_music_slider.set_value_no_signal(AudioManager.music_ambient_volume)
	if _pause_main_menu_button != null and is_instance_valid(_pause_main_menu_button):
		_pause_main_menu_button.visible = not _in_main_menu
	_pause_feedback_label.text = ""
	_pause_overlay.visible = true
	_set_pause_tab(_pause_tab_mode)


func _close_pause_menu() -> void:
	_pause_overlay.visible = false
	get_tree().paused = _in_main_menu
	if _in_main_menu:
		Engine.time_scale = 1.0
		if _main_menu_overlay != null and is_instance_valid(_main_menu_overlay):
			_main_menu_overlay.visible = true
		return
	_apply_sim_speed()
	_refresh_highlight_target()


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
		detail_lbl.text = "%s | %s | Day %d | Coal %d | L %d | P %d | O %d | S %d | Core T%d | F%d" % [
			str(summary.get("mission_code", "M1")),
			str(summary.get("chapter_code", "CH I")),
			int(summary.get("expedition_day", 1)),
			int(summary.get("coal", 0)),
			int(summary.get("lumber", 0)),
			int(summary.get("planks", 0)),
			int(summary.get("ore", 0)),
			int(summary.get("steel", 0)),
			int(summary.get("furnace_tier", 1)),
			int(summary.get("unlocked_floors", 1)),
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

	_in_main_menu = false
	_active_game_mode = "campaign"
	if _main_menu_overlay != null and is_instance_valid(_main_menu_overlay):
		_main_menu_overlay.visible = false
	AudioManager.set_menu_mode(false)
	_restore_game_state(loaded)
	_update_mode_badge()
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

	var raided_arr: Array = []
	for rk in _raided_outposts.keys():
		raided_arr.append(str(rk))
	var escort_arr: Array = []
	for ek in _escort_claimed_outposts.keys():
		escort_arr.append(str(ek))

	var triggered_arr: Array = []
	for tk in _triggered_story_events.keys():
		triggered_arr.append(str(tk))
	var resolved_arr: Array = []
	for res_k in _resolved_story_events.keys():
		resolved_arr.append(str(res_k))
	var flags_arr: Array = []
	for fk in _chosen_story_flags.keys():
		flags_arr.append(str(fk))
	var pending_arr: Array = []
	for pe in _pending_story_event_ids:
		pending_arr.append(pe)

	var conquered_arr: Array = []
	for ck in _conquered_fortresses.keys():
		conquered_arr.append(str(ck))
	var claimed_loot_arr: Array = []
	for lk in _claimed_fortress_loot.keys():
		claimed_loot_arr.append(str(lk))
	var bp_arr: Array = []
	for bk in _unlocked_blueprints.keys():
		bp_arr.append(str(bk))
	var active_fort_dict: Dictionary = {}
	var cur_fort: EnemyFortress = _forest_ground.get_active_fortress()
	if cur_fort != null:
		active_fort_dict = cur_fort.serialize_state()
	var cur_ch: Dictionary = _get_current_chapter_cfg()

	var comp_missions_arr: Array = []
	for mk in _completed_missions.keys():
		comp_missions_arr.append(str(mk))
	var claimed_missions_arr: Array = []
	for rmk in _reward_claimed_missions.keys():
		claimed_missions_arr.append(str(rmk))
	var cur_mission: Dictionary = _get_active_mission_cfg()

	var sec_cfg: Dictionary = _forest_ground.get_current_sector_config()
	return {
		"biome": str(sec_cfg.get("name", SaveManager.default_biome)),
		"sector_index": _forest_ground.current_sector_index,
		"ui": {
			"radar_open": _radar_drawer_panel.visible,
			"sim_speed": _sim_speed,
		},
		"camera": _camera.serialize_state(),
		"titan": _titan_chassis.serialize_state(),
		"heroes": _named_heroes.duplicate(true),
		"market": {
			"rates": _market_rates.duplicate(true),
			"refresh_timer": _market_refresh_timer,
		},
		"director": {
			"expedition_day": _expedition_day,
			"day_elapsed_sec": _day_elapsed_sec,
			"active_doctrine_id": _active_doctrine_id,
			"active_doctrine_name": _active_doctrine_name,
			"scout_warning_active": _scout_warning_active,
			"scout_warning_timer": _scout_warning_timer,
			"scout_direction_label": _scout_direction_label,
			"scout_spawn_dir": [_scout_spawn_dir.x, _scout_spawn_dir.y],
			"pending_doctrine_id": _pending_doctrine_id,
		},
		"campaign": {
			"chapter_index": _chapter_index,
			"chapter_code": str(cur_ch.get("code", "CH I")),
			"chapter_name": str(cur_ch.get("name", "Chapter I: The Frontier")),
			"next_chapter_unlocked": _next_chapter_unlocked,
			"conquered_fortresses": conquered_arr,
			"claimed_fortress_loot": claimed_loot_arr,
			"unlocked_blueprints": bp_arr,
			"active_fortress_state": active_fort_dict,
		},
		"missions": {
			"active_mission_id": _active_mission_id,
			"active_mission_code": str(cur_mission.get("code", "M1")),
			"completed_missions": comp_missions_arr,
			"reward_claimed_missions": claimed_missions_arr,
			"guide_step_index": _guide_step_index,
			"lyra_expanded": _guide_advisor.is_expanded() if (_guide_advisor != null and is_instance_valid(_guide_advisor)) else true,
			"highlight_active": _highlight_active,
			"mission_enemies_defeated": _mission_enemies_defeated,
		},
		"diplomacy": {
			"reputations": _outpost_reputations.duplicate(true),
			"raided_outposts": raided_arr,
			"escort_claimed_outposts": escort_arr,
		},
		"story": {
			"triggered_events": triggered_arr,
			"resolved_events": resolved_arr,
			"pending_event_ids": pending_arr,
			"chosen_flags": flags_arr,
			"unlocked_ending": _unlocked_ending,
			"expedition_loop": _expedition_loop,
			"radio_log": _radio_log.duplicate(true),
		},
		"forest": _forest_ground.serialize_state(),
		"living_world": {
			"supply_posts": _serialize_supply_posts(),
			"enemy_lord": _enemy_lord.serialize_state() if (_enemy_lord != null and is_instance_valid(_enemy_lord)) else {},
		},
		"campaign_v2": _serialize_step4_state(),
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
	_outpost_overlay.visible = false
	_comms_overlay.visible = false
	_comms_toggle_button.set_pressed_no_signal(false)
	_market_overlay.visible = false

	# Clear active combat units, VFX, speech bubbles, bridge, and enemy Titan before restoring
	_clear_all_combat_units()
	_combat_vfx.clear_all()
	_speech_bubbles.clear_all()
	_harpoon_bridge.reset_grapple()
	if _enemy_titan != null and is_instance_valid(_enemy_titan):
		_enemy_titan.queue_free()
		_enemy_titan = null

	# 0a. Restore Deck Marketplace exchange rates & refresh timer
	_roll_market_rates()
	_market_refresh_timer = _market_refresh_interval
	var mkt_raw: Variant = data.get("market", {})
	if mkt_raw is Dictionary:
		var m_dict: Dictionary = mkt_raw as Dictionary
		_market_refresh_timer = clampf(float(m_dict.get("refresh_timer", _market_refresh_interval)), 1.0, _market_refresh_interval)
		var r_raw: Variant = m_dict.get("rates", {})
		if r_raw is Dictionary:
			for rk in (r_raw as Dictionary).keys():
				_market_rates[str(rk)] = clampf(float((r_raw as Dictionary)[rk]), _market_min_mult, _market_max_mult)

	# 0a2. Restore Expedition Day Clock, Active AI Director Doctrine & Pending Scout Alert
	_expedition_day = 1
	_day_elapsed_sec = 0.0
	_active_doctrine_id = ""
	_active_doctrine_name = ""
	_scout_warning_active = false
	_scout_warning_timer = 0.0
	_scout_direction_label = "East"
	_scout_spawn_dir = Vector2(1.0, -0.22).normalized()
	_pending_doctrine_id = ""
	var dir_raw: Variant = data.get("director", {})
	if dir_raw is Dictionary:
		var d_dict: Dictionary = dir_raw as Dictionary
		_expedition_day = maxi(1, int(d_dict.get("expedition_day", 1)))
		_day_elapsed_sec = clampf(float(d_dict.get("day_elapsed_sec", 0.0)), 0.0, _day_duration_sec)
		_active_doctrine_id = str(d_dict.get("active_doctrine_id", ""))
		_active_doctrine_name = str(d_dict.get("active_doctrine_name", ""))
		_scout_warning_active = bool(d_dict.get("scout_warning_active", false))
		_scout_warning_timer = maxf(0.0, float(d_dict.get("scout_warning_timer", 0.0)))
		_scout_direction_label = str(d_dict.get("scout_direction_label", "East"))
		_pending_doctrine_id = str(d_dict.get("pending_doctrine_id", ""))
		var sd_raw: Variant = d_dict.get("scout_spawn_dir", [1.0, -0.22])
		if sd_raw is Array and (sd_raw as Array).size() >= 2:
			var s_arr: Array = sd_raw as Array
			var s_vec := Vector2(float(s_arr[0]), float(s_arr[1]))
			_scout_spawn_dir = s_vec.normalized() if s_vec.length_squared() > 0.01 else Vector2(1.0, -0.22).normalized()
	_update_day_badge()
	_refresh_scout_alert_banner()

	# 0. Restore Rival Culture Outpost reputations, raided flags, and escort claims
	_load_diplomacy_config()
	_raided_outposts.clear()
	_escort_claimed_outposts.clear()
	var dip_raw: Variant = data.get("diplomacy", {})
	if dip_raw is Dictionary:
		var dip_dict: Dictionary = dip_raw as Dictionary
		var reps_raw: Variant = dip_dict.get("reputations", {})
		if reps_raw is Dictionary:
			for rk in (reps_raw as Dictionary).keys():
				_outpost_reputations[str(rk)] = clampi(int((reps_raw as Dictionary)[rk]), _rep_min, _rep_max)
		var raided_raw: Variant = dip_dict.get("raided_outposts", [])
		if raided_raw is Array:
			for r_id in raided_raw as Array:
				_raided_outposts[str(r_id)] = true
		var escort_raw: Variant = dip_dict.get("escort_claimed_outposts", [])
		if escort_raw is Array:
			for e_id in escort_raw as Array:
				_escort_claimed_outposts[str(e_id)] = true

	# 0b. Restore Campaign Narrative, Officer Comms Log, Story Flags, and Unlocked Endings
	_triggered_story_events.clear()
	_resolved_story_events.clear()
	_pending_story_event_ids.clear()
	_chosen_story_flags.clear()
	_radio_log.clear()
	_unlocked_ending = ""
	_expedition_loop = 1
	var story_raw: Variant = data.get("story", {})
	if story_raw is Dictionary:
		var s_dict: Dictionary = story_raw as Dictionary
		var trig_raw: Variant = s_dict.get("triggered_events", [])
		if trig_raw is Array:
			for tid in trig_raw as Array:
				_triggered_story_events[str(tid)] = true
		var res_raw: Variant = s_dict.get("resolved_events", [])
		if res_raw is Array:
			for rid in res_raw as Array:
				_resolved_story_events[str(rid)] = true
		var pend_raw: Variant = s_dict.get("pending_event_ids", [])
		if pend_raw is Array:
			for pid in pend_raw as Array:
				var pid_s: String = str(pid)
				if not pid_s.is_empty() and not _resolved_story_events.has(pid_s):
					_pending_story_event_ids.append(pid_s)
		var flg_raw: Variant = s_dict.get("chosen_flags", [])
		if flg_raw is Array:
			for flg in flg_raw as Array:
				_chosen_story_flags[str(flg)] = true
		_unlocked_ending = str(s_dict.get("unlocked_ending", ""))
		_expedition_loop = maxi(1, int(s_dict.get("expedition_loop", 1)))
		var log_raw: Variant = s_dict.get("radio_log", [])
		if log_raw is Array:
			for l_item in log_raw as Array:
				if l_item is Dictionary:
					_radio_log.append((l_item as Dictionary).duplicate(true))
	_apply_unlocked_ending_bonuses()
	_update_comms_button_badge()

	# 0c. Restore Forward Campaign Chapter index, Fortress conquest flags, loot claims & Blueprints
	_chapter_index = 0
	_next_chapter_unlocked = false
	_conquered_fortresses.clear()
	_claimed_fortress_loot.clear()
	_unlocked_blueprints.clear()
	_fortress_siege_active = false
	_applied_furnace_bp_bonus = 0
	_sponson_blueprint_dmg_mult = 1.0
	var active_fort_state: Dictionary = {}
	var camp_raw: Variant = data.get("campaign", {})
	if camp_raw is Dictionary:
		var c_dict: Dictionary = camp_raw as Dictionary
		_chapter_index = clampi(int(c_dict.get("chapter_index", 0)), 0, maxi(0, _chapters.size() - 1))
		_next_chapter_unlocked = bool(c_dict.get("next_chapter_unlocked", false))
		var cf_raw: Variant = c_dict.get("conquered_fortresses", [])
		if cf_raw is Array:
			for cid in cf_raw as Array:
				_conquered_fortresses[str(cid)] = true
		var cl_raw: Variant = c_dict.get("claimed_fortress_loot", [])
		if cl_raw is Array:
			for lid in cl_raw as Array:
				_claimed_fortress_loot[str(lid)] = true
		var bp_raw: Variant = c_dict.get("unlocked_blueprints", [])
		if bp_raw is Array:
			for bid in bp_raw as Array:
				_unlocked_blueprints[str(bid)] = true
		var af_raw: Variant = c_dict.get("active_fortress_state", {})
		if af_raw is Dictionary:
			active_fort_state = af_raw as Dictionary
	_apply_current_chapter_scaling()
	_update_chapter_badge()

	# 1. Restore Sector index, terrain, tree lumber pools, Coal/Ore vein yields, Cultural Outpost & Enemy Castle
	var forest_raw: Variant = data.get("forest", {})
	var forest_dict: Dictionary = (forest_raw as Dictionary).duplicate(true) if forest_raw is Dictionary else {}
	if not forest_dict.has("sector_index"):
		forest_dict["sector_index"] = int(data.get("sector_index", 0))
	var sec_cfg: Dictionary = _forest_ground.restore_state(forest_dict, _ysort_layer)
	_apply_sector_config(sec_cfg, false)
	_bind_active_fortress()

	# 2. Restore Player Titan, Deck Buildings, Heart Furnace tier, Relics, Port/Starboard balance & Workers
	var titan_raw: Variant = data.get("titan", {})
	if titan_raw is Dictionary:
		_titan_chassis.restore_state(titan_raw as Dictionary)
	_apply_blueprint_bonuses()
	_update_furnace_tier_badge()
	_refresh_floor_selector()
	_on_active_tile_changed(_deck_grid.active_tile)
	_last_titan_pos = _titan_chassis.global_position
	_sync_ysort_depth_bands(true)
	_gateway_prompt_dismissed = _forest_ground.is_at_gateway(_titan_chassis.position)
	_update_outpost_proximity()

	var restored_fort: EnemyFortress = _forest_ground.get_active_fortress()
	if restored_fort != null and not active_fort_state.is_empty():
		restored_fort.restore_state(active_fort_state)
		_fortress_siege_active = restored_fort.siege_active and not restored_fort.is_destroyed
		if _fortress_siege_active:
			restored_fort.update_siege_ramp_anchor(_titan_chassis.get_siege_ramp_origin_world(restored_fort.get_gate_world_pos()))
	_update_fortress_siege_proximity()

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
		if not _enemy_titan.furnace_destroyed.is_connected(_on_enemy_furnace_destroyed):
			_enemy_titan.furnace_destroyed.connect(_on_enemy_furnace_destroyed)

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

	# 4. Restore Camera view, Named Heroes & collapsible Radar Drawer open/closed state
	_named_heroes.clear()
	var heroes_raw: Variant = data.get("heroes", [])
	if heroes_raw is Array:
		for h_item in heroes_raw as Array:
			if h_item is Dictionary:
				_named_heroes.append((h_item as Dictionary).duplicate(true))

	var cam_raw: Variant = data.get("camera", {})
	if cam_raw is Dictionary:
		_camera.restore_state(cam_raw as Dictionary)

	var ui_raw: Variant = data.get("ui", {})
	var radar_open: bool = bool((ui_raw as Dictionary).get("radar_open", false)) if ui_raw is Dictionary else false
	var saved_speed: int = int((ui_raw as Dictionary).get("sim_speed", 1)) if ui_raw is Dictionary else 1
	_sim_speed = 2 if saved_speed >= 2 else 1
	_close_turret_control_pill()
	_restore_living_world_state(data.get("living_world", {}))
	_restore_step4_state(data.get("campaign_v2", {}))
	_apply_sim_speed()
	_radar_drawer_panel.visible = true
	_radar_toggle_button.set_pressed_no_signal(true)
	_radar_toggle_button.text = "Radar  ▲"
	_radar_minimap.set_active(true)
	_update_day_badge()
	_refresh_scout_alert_banner()
	_update_logistics_hud()
	_update_squad_dock_labels()

	# 5. Restore Campaign Mission progress, completed mission stars, guide step, and Navigator Lyra state
	if _mission_select_overlay != null and is_instance_valid(_mission_select_overlay):
		_mission_select_overlay.visible = false
	_completed_missions.clear()
	_reward_claimed_missions.clear()
	_active_mission_id = "mission_1"
	_guide_step_index = 0
	_highlight_active = false
	_mission_enemies_defeated = 0
	var mis_raw: Variant = data.get("missions", {})
	var lyra_open: bool = true
	if mis_raw is Dictionary:
		var m_dict: Dictionary = mis_raw as Dictionary
		var mid: String = str(m_dict.get("active_mission_id", "mission_1"))
		if _missions_by_id.has(mid):
			_active_mission_id = mid
		var comp_raw: Variant = m_dict.get("completed_missions", [])
		if comp_raw is Array:
			for cid in comp_raw as Array:
				_completed_missions[str(cid)] = true
		var clm_raw: Variant = m_dict.get("reward_claimed_missions", [])
		if clm_raw is Array:
			for rcid in clm_raw as Array:
				_reward_claimed_missions[str(rcid)] = true
		_guide_step_index = maxi(0, int(m_dict.get("guide_step_index", 0)))
		lyra_open = bool(m_dict.get("lyra_expanded", true))
		_highlight_active = bool(m_dict.get("highlight_active", false))
		_mission_enemies_defeated = maxi(0, int(m_dict.get("mission_enemies_defeated", 0)))
	if _guide_advisor != null and is_instance_valid(_guide_advisor):
		_guide_advisor.set_expanded(lyra_open, true)
		_guide_advisor.set_highlight_active(_highlight_active)
	_evaluate_mission_progress(true)
	_refresh_highlight_target()


func _restore_combat_unit(u_dict: Dictionary, team: CombatUnit.Team) -> void:
	var u_type: String = str(u_dict.get("unit_type", "vanguard"))
	var cfg_raw: Variant = _combat_units_cfg.get(u_type, {})
	var cfg: Dictionary = cfg_raw if cfg_raw is Dictionary else {}

	var unit := CombatUnit.new()
	var pos_raw: Variant = u_dict.get("position", [0.0, 0.0])
	if pos_raw is Array and (pos_raw as Array).size() >= 2:
		var arr: Array = pos_raw as Array
		unit.global_position = Vector2(float(arr[0]), float(arr[1]))
	_ysort_layer.add_child(unit)
	unit.setup(u_type, team, cfg, _combat_colors)
	unit.z_index = 15 if _is_point_under_any_titan(unit.global_position) else 0
	if team == CombatUnit.Team.ENEMY:
		var day_idx: int = maxi(0, _expedition_day - 1)
		unit.apply_day_scaling(
			1.0 + float(day_idx) * _unit_hp_scale,
			1.0 + float(day_idx) * _unit_dmg_scale
		)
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

	# Unprovoked Auto-Boarding: approaching Enemy Titans never wait for player permission!
	if surface_gap <= _harpoon_range_gap:
		_stop_fortress_siege()
		_save_checkpoint()
		_titan_chassis.set_grappled(true)
		_enemy_titan.set_grappled(true)
		_destination_marker.hide_marker()
		_titan_chassis.set_harpoon_range_indicator(false, 0.0, _harpoon_ring_color)
		_fire_harpoons_button.visible = true
		_fire_harpoons_button.disabled = true
		_fire_harpoons_button.text = "Boarded!"
		_harpoon_bridge.fire_harpoons(_titan_chassis, _enemy_titan, true)
		_show_status_alert("ALERT: %s fired crimson harpoons — auto-boarding!" % _active_doctrine_name)
	elif surface_gap <= _harpoon_range_gap + 220.0:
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
	if _focus_enemy_unit != null and (not is_instance_valid(_focus_enemy_unit) or _focus_enemy_unit.is_dead):
		_focus_enemy_unit = null
		_combat_vfx.set_focus_target(null)

	if _enemy_titan != null and is_instance_valid(_enemy_titan):
		var disabled_sponson: DeckBuilding = _enemy_titan.tick_counterfire(delta, _titan_chassis, _combat_vfx)
		if disabled_sponson != null:
			_show_status_alert("%s wrecked into rubble — tap to repair!" % disabled_sponson.display_name)

	var titan_bridge_ready: bool = _battle_active and _harpoon_bridge.is_bridge_ready() and _enemy_titan != null and is_instance_valid(_enemy_titan)
	var active_fort: EnemyFortress = _forest_ground.get_active_fortress()
	var siege_ready: bool = (not titan_bridge_ready) and _fortress_siege_active and active_fort != null and not active_fort.is_destroyed
	var bridge_ready: bool = titan_bridge_ready or siege_ready

	if titan_bridge_ready:
		var day_bonus_cap: int = mini(_max_bonus_squad, (_expedition_day - 1) / maxi(1, _squad_bonus_interval))
		var effective_max_enemies: int = _max_active_enemies + day_bonus_cap
		_enemy_reinforce_timer -= delta * _sector_reinforce_mult
		if _enemy_reinforce_timer <= 0.0:
			_enemy_reinforce_timer = _enemy_reinforce_interval_sec
			if _enemy_units.size() < effective_max_enemies:
				var doc: Dictionary = _get_doctrine_cfg(_active_doctrine_id)
				var pool_raw: Variant = doc.get("reinforce_pool", ["vanguard", "rifleman"])
				var pool: Array = pool_raw as Array if (pool_raw is Array and not (pool_raw as Array).is_empty()) else ["vanguard", "rifleman"]
				var reinforce_type: String = str(pool[_enemy_units.size() % pool.size()])
				_spawn_enemy_unit(reinforce_type, _enemy_units.size())
	elif siege_ready:
		var max_garrison: int = maxi(3, active_fort.garrison_roster.size())
		_fortress_reinforce_timer -= delta
		if _fortress_reinforce_timer <= 0.0:
			_fortress_reinforce_timer = active_fort.reinforce_interval_sec
			if _enemy_units.size() < max_garrison and not active_fort.garrison_roster.is_empty():
				var g_type: String = active_fort.garrison_roster[_enemy_units.size() % active_fort.garrison_roster.size()]
				_spawn_fortress_garrison_unit(active_fort, g_type, _enemy_units.size())

	var p_entry: Vector2 = Vector2.ZERO
	var e_entry: Vector2 = Vector2.ZERO
	var enemy_objective_pos: Vector2 = Vector2.ZERO
	var enemy_objective_cb: Callable = Callable()

	if titan_bridge_ready:
		p_entry = _harpoon_bridge.get_player_bridge_entry_world()
		e_entry = _harpoon_bridge.get_enemy_bridge_entry_world()
		enemy_objective_pos = _enemy_titan.get_furnace_world_pos()
		enemy_objective_cb = Callable(_enemy_titan, "take_furnace_damage")
	elif siege_ready:
		p_entry = _titan_chassis.get_siege_ramp_origin_world(active_fort.get_gate_world_pos())
		e_entry = active_fort.get_gate_world_pos()
		enemy_objective_pos = active_fort.get_keep_world_pos()
		enemy_objective_cb = Callable(self, "_damage_active_fortress_keep")

	var player_furnace_pos: Vector2 = _titan_chassis.get_furnace_world_pos()
	var player_furnace_cb: Callable = Callable(_titan_chassis, "take_furnace_damage")
	var exposed_bldg_cb: Callable = Callable(_titan_chassis, "find_exposed_deck_building")
	var cover_cb: Callable = Callable(_titan_chassis, "get_cover_bonus_at")
	var terrain_cb: Callable = Callable(_forest_ground, "get_terrain_info_at")
	var ti_cfg: Dictionary = TerrainPhysics.get_section("titan")
	var behind_z: int = int(ti_cfg.get("ysort_behind_z", 0))
	var front_z: int = int(ti_cfg.get("ysort_front_z", 12))
	var split_y: float = _titan_chassis.get_ysort_line_y()

	for unit in _player_units.duplicate():
		if not is_instance_valid(unit) or unit.is_dead:
			continue
		var in_fort_p: bool = active_fort != null and is_instance_valid(active_fort) and not active_fort.is_destroyed and unit.global_position.distance_to(active_fort.global_position) < 220.0
		unit.z_index = 15 if (unit.is_under_titan_hull or titan_bridge_ready or in_fort_p) else (front_z if unit.global_position.y > split_y else behind_z)
		unit.tick_combat(
			delta,
			_enemy_units,
			_target_mode,
			bridge_ready,
			p_entry,
			e_entry,
			enemy_objective_pos,
			enemy_objective_cb,
			_combat_vfx,
			Callable(),
			_defender_leash_px,
			_building_repair_sec,
			_focus_enemy_unit,
			_has_rally_point,
			_rally_world_pos,
			cover_cb,
			terrain_cb
		)

	for enemy_unit in _enemy_units.duplicate():
		if not is_instance_valid(enemy_unit) or enemy_unit.is_dead:
			continue
		if not bridge_ready and not enemy_unit.is_sally_raider:
			continue
		var in_fort_e: bool = active_fort != null and is_instance_valid(active_fort) and not active_fort.is_destroyed and enemy_unit.global_position.distance_to(active_fort.global_position) < 220.0
		enemy_unit.z_index = 15 if (enemy_unit.is_under_titan_hull or titan_bridge_ready or in_fort_e) else (front_z if enemy_unit.global_position.y > split_y else behind_z)
		enemy_unit.tick_combat(
			delta,
			_player_units,
			CombatUnit.TargetMode.ATTACK_SQUAD,
			bridge_ready,
			p_entry,
			e_entry,
			player_furnace_pos,
			player_furnace_cb,
			_combat_vfx,
			exposed_bldg_cb,
			_defender_leash_px,
			_building_repair_sec,
			null,
			false,
			Vector2.ZERO,
			Callable(),
			terrain_cb
		)


func _on_mute_button_pressed() -> void:
	var muted_now: bool = AudioManager.toggle_mute()
	_mute_button.set_muted_visual(muted_now)
	if not muted_now:
		AudioManager.play_sfx("ui_click")


func _on_speed_toggled(toggled_on: bool) -> void:
	AudioManager.play_sfx("ui_click")
	_sim_speed = 2 if toggled_on else 1
	_apply_sim_speed()
	_show_status_alert("Game Speed: %dx" % _sim_speed)


func _apply_sim_speed() -> void:
	_sim_speed = 2 if _sim_speed >= 2 else 1
	if _speed_toggle_button != null and is_instance_valid(_speed_toggle_button):
		_speed_toggle_button.set_pressed_no_signal(_sim_speed >= 2)
		_speed_toggle_button.text = "%dx" % _sim_speed
	var tree: SceneTree = get_tree()
	var is_paused: bool = (tree != null and tree.paused)
	if is_paused:
		Engine.time_scale = 1.0
	elif _hit_stop_timer > 0.0:
		Engine.time_scale = 0.05
	elif _slowmo_timer > 0.0:
		Engine.time_scale = clampf(_slowmo_scale, 0.2, 0.8)
	else:
		Engine.time_scale = clampf(float(_sim_speed), 1.0, 2.0)


func _on_summon_rival_pressed() -> void:
	if _battle_result_overlay.visible or _pause_overlay.visible or _outpost_overlay.visible or _market_overlay.visible:
		return
	AudioManager.play_sfx("ui_click")
	if _scout_warning_active:
		# Second tap during warning launches the warband immediately for fast testing
		_scout_warning_active = false
		_scout_warning_timer = 0.0
		_scout_alert_panel.visible = false
		_spawn_rival_titan(_pending_doctrine_id, _scout_spawn_dir)
		return
	_expedition_day += 1
	_day_elapsed_sec = 0.0
	_begin_scout_warning()


func _spawn_rival_titan(doctrine_override_id: String = "", spawn_dir_override: Vector2 = Vector2.ZERO) -> void:
	_rival_spawned = true
	_battle_active = false
	_scout_warning_active = false
	_scout_alert_panel.visible = false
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

	var doc_id: String = doctrine_override_id
	var spawn_dir: Vector2 = spawn_dir_override
	if doc_id.is_empty() or spawn_dir.length_squared() < 0.01:
		var plan: Dictionary = _select_adaptive_doctrine()
		if doc_id.is_empty():
			doc_id = str(plan.get("doctrine_id", "dreadnought_vanguard"))
		if spawn_dir.length_squared() < 0.01:
			spawn_dir = plan.get("spawn_dir", Vector2(1.0, -0.22)) as Vector2
	spawn_dir = spawn_dir.normalized()

	var doc: Dictionary = _get_doctrine_cfg(doc_id)
	_active_doctrine_id = doc_id
	_active_doctrine_name = str(doc.get("name", "Warband"))

	var day_steps: int = maxi(0, _expedition_day - 1)
	var ch_hp_mult: float = float(_get_current_chapter_cfg().get("enemy_hp_mult", 1.0))
	var hp_scale: float = (1.0 + float(day_steps) * _day_hp_scale) * float(doc.get("titan_hp_multiplier", 1.0)) * ch_hp_mult
	var scaled_hp: int = maxi(200, int(round(float(_enemy_furnace_max_hp) * hp_scale)))
	var armor_val: float = minf(_max_armor_reduction, float(day_steps) * _day_armor_scale + float(doc.get("bonus_armor", 0.0)))
	var speed_mult: float = float(doc.get("speed_multiplier", 1.0))
	var cf_cd: float = _cf_cooldown * float(doc.get("counterfire_cooldown_multiplier", 1.0))
	var cf_dmg: int = _cf_base_dmg + day_steps * _cf_dmg_per_day

	var spawn_pos: Vector2 = _compute_map_edge_spawn_pos(spawn_dir)
	_enemy_titan = EnemyTitan.new()
	_enemy_titan.global_position = spawn_pos
	_ysort_layer.add_child(_enemy_titan)
	_enemy_titan.setup(_enemy_config, _titan_chassis)
	_enemy_titan.apply_director_profile(
		_expedition_day,
		_active_doctrine_id,
		_active_doctrine_name,
		scaled_hp,
		armor_val,
		speed_mult,
		_cf_range,
		cf_cd,
		cf_dmg,
		_building_repair_sec
	)
	var arch_pool: Array[String] = ["fast_hunter", "armored_fortress", "long_range_artillery", "stealth_ambusher"]
	var arch_id: String = arch_pool[_enemy_archetype_cycle % arch_pool.size()]
	_enemy_archetype_cycle += 1
	_enemy_titan.configure_archetype(arch_id, _enemies_master_cfg)
	if not _enemy_titan.furnace_destroyed.is_connected(_on_enemy_furnace_destroyed):
		_enemy_titan.furnace_destroyed.connect(_on_enemy_furnace_destroyed)

	_update_day_badge()
	_show_status_alert("Day %d %s [%s] crossed the %s border (%d HP)!" % [
		_expedition_day,
		_enemy_titan.archetype_name,
		_active_doctrine_name,
		_scout_direction_label,
		_enemy_titan.max_hp,
	])
	_on_crew_speech_event("rival_spotted")
	_radar_minimap.refresh_now()


func _compute_map_edge_spawn_pos(dir: Vector2) -> Vector2:
	var rad_cfg: Dictionary = _forest_ground.get_radar_config()
	var b_raw: Variant = rad_cfg.get("world_bounds", {})
	var b: Dictionary = b_raw if b_raw is Dictionary else {}
	var left: float = float(b.get("left", -1750.0))
	var right: float = float(b.get("right", 1750.0))
	var top: float = float(b.get("top", -1150.0))
	var bottom: float = float(b.get("bottom", 1150.0))

	var center := Vector2((left + right) * 0.5, (top + bottom) * 0.5)
	var hw: float = maxf(400.0, (right - left) * 0.5 + 140.0)
	var hh: float = maxf(300.0, (bottom - top) * 0.5 + 120.0)
	var d: Vector2 = dir.normalized() if dir.length_squared() > 0.001 else Vector2.RIGHT
	var tx: float = (hw / absf(d.x)) if absf(d.x) > 0.001 else INF
	var ty: float = (hh / absf(d.y)) if absf(d.y) > 0.001 else INF
	var t: float = minf(tx, ty)
	return center + d * t


func _on_fire_harpoons_pressed() -> void:
	if _enemy_titan == null or not is_instance_valid(_enemy_titan) or _pause_overlay.visible or _outpost_overlay.visible or _market_overlay.visible:
		return
	if _harpoon_bridge.state != HarpoonBridge.GrappleState.IDLE:
		return
	if not _titan_chassis.is_harpoon_manned():
		_show_status_alert("Twin Harpoons paused — operator killed, replacing crew (%.1fs)!" % _titan_chassis.harpoon_op_replace_timer)
		return

	_save_checkpoint()
	_titan_chassis.set_grappled(true)
	_enemy_titan.lock_for_grapple()
	_harpoon_bridge.fire_harpoons(_titan_chassis, _enemy_titan)

	# Slow-motion dramatic lock feel + camera shake from /data/weapons.json
	var th_raw: Variant = _weapons_cfg.get("twin_harpoons", {})
	var th_cfg: Dictionary = th_raw if th_raw is Dictionary else {}
	_trigger_slowmo(float(th_cfg.get("lock_slowmo_scale", 0.35)), float(th_cfg.get("lock_slowmo_duration_sec", 0.48)))
	_camera.add_shake(float(th_cfg.get("lock_shake_intensity", 10.5)))

	_fire_harpoons_button.text = "Firing..."
	_fire_harpoons_button.disabled = true


func _on_bridge_locked() -> void:
	_battle_active = true
	_enemy_reinforce_timer = _enemy_reinforce_interval_sec
	_fire_harpoons_button.text = "Harpoons Locked"
	_fire_harpoons_button.disabled = true

	# Camera swoop & slam impact feel when the Boarding Bridge locks down
	if _enemy_titan != null and is_instance_valid(_enemy_titan):
		var mid_bridge: Vector2 = _titan_chassis.global_position.lerp(_enemy_titan.global_position, 0.5)
		_camera.trigger_swoop(mid_bridge)
		_camera.add_shake(9.5)
		_combat_vfx.spawn_debris_burst(mid_bridge, 8, Color("#C88A6B"), Color("#F4EFE6"))

	var doc: Dictionary = _get_doctrine_cfg(_active_doctrine_id)
	var sq_raw: Variant = doc.get("initial_squad", _initial_enemy_squad)
	var sq_list: Array = sq_raw as Array if (sq_raw is Array and not (sq_raw as Array).is_empty()) else _initial_enemy_squad
	var bonus_cnt: int = mini(_max_bonus_squad, (_expedition_day - 1) / maxi(1, _squad_bonus_interval))
	var total_spawns: int = sq_list.size() + bonus_cnt
	for i in range(total_spawns):
		var u_type: String = str(sq_list[i % sq_list.size()])
		_spawn_enemy_unit(u_type, i)

	# Allied sector outpost sends an escort defender to reinforce the boarding assault
	var o_cfg: Dictionary = _forest_ground.get_active_outpost_config()
	var o_id: String = str(o_cfg.get("id", ""))
	if not o_id.is_empty() and not _is_outpost_raided(o_id):
		var rep: int = _get_outpost_reputation(o_id, int(o_cfg.get("starting_reputation", 0)))
		var tier: Dictionary = _resolve_reputation_tier(rep)
		if bool(tier.get("escort_unlocked", false)):
			var esc_raw: Variant = o_cfg.get("escort_units", ["vanguard"])
			var esc_unit: String = str((esc_raw as Array)[0]) if (esc_raw is Array and not (esc_raw as Array).is_empty()) else "vanguard"
			_spawn_player_unit_free(esc_unit)
			_show_status_alert("Boarding Bridge locked — Allied %s escort joined!" % str(o_cfg.get("short_name", "Outpost")))
			return

	_show_status_alert("Boarding Bridge locked (%s) — deploy squad!" % _active_doctrine_name)


func _on_recruit_pressed(unit_type: String) -> void:
	if _battle_result_overlay.visible or _pause_overlay.visible or _outpost_overlay.visible or _market_overlay.visible:
		return

	var alive_squad: int = _get_alive_player_squad_count()
	if alive_squad >= _titan_chassis.max_squad:
		_show_status_alert("Squad cap full (%d/%d) — build Crew Quarters!" % [alive_squad, _titan_chassis.max_squad])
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
	_spawn_player_unit_free(unit_type)


func _spawn_player_unit_free(unit_type: String) -> void:
	var cfg_raw: Variant = _combat_units_cfg.get(unit_type, {})
	var cfg: Dictionary = cfg_raw if cfg_raw is Dictionary else {}

	var spawn_base: Vector2 = _titan_chassis.get_deck_center_world()
	if _harpoon_bridge.is_bridge_ready():
		spawn_base = _harpoon_bridge.get_player_bridge_entry_world()

	var idx: int = _player_units.size()
	var jitter := Vector2(randf_range(-42.0, 42.0), randf_range(-28.0, 28.0))
	if idx == 0:
		jitter = Vector2(-18.0, 0.0)

	var unit := CombatUnit.new()
	unit.global_position = spawn_base + jitter
	_ysort_layer.add_child(unit)
	unit.setup(unit_type, CombatUnit.Team.PLAYER, cfg, _combat_colors)
	unit.z_index = 15
	unit.died.connect(_on_combat_unit_died)
	_player_units.append(unit)
	_update_logistics_hud()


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
	_ysort_layer.add_child(unit)
	unit.setup(unit_type, CombatUnit.Team.ENEMY, cfg, _combat_colors)
	unit.z_index = 15
	var day_steps: int = maxi(0, _expedition_day - 1)
	if day_steps > 0:
		unit.apply_day_scaling(1.0 + float(day_steps) * _unit_hp_scale, 1.0 + float(day_steps) * _unit_dmg_scale)
	unit.died.connect(_on_combat_unit_died)
	_enemy_units.append(unit)


func _on_combat_unit_died(unit: CombatUnit) -> void:
	var was_enemy: bool = (unit != null and is_instance_valid(unit) and unit.team == CombatUnit.Team.ENEMY)
	var was_hero: bool = (unit != null and is_instance_valid(unit) and not was_enemy and unit.is_hero)
	var h_name: String = unit.hero_name if was_hero else ""
	var death_pos: Vector2 = unit.global_position if (unit != null and is_instance_valid(unit)) else Vector2.ZERO
	_player_units.erase(unit)
	_enemy_units.erase(unit)
	if is_instance_valid(unit):
		unit.queue_free()
	if was_enemy:
		_on_enemy_unit_slain(death_pos)
	elif was_hero and not h_name.is_empty():
		_handle_named_hero_fallen(h_name)
	_update_logistics_hud()


func _on_target_mode_toggled(toggled_on: bool) -> void:
	AudioManager.play_sfx("ui_click")
	if toggled_on:
		_target_mode = CombatUnit.TargetMode.FOCUS_FURNACE
		_target_mode_button.text = "Target: Heart Furnace"
	else:
		_target_mode = CombatUnit.TargetMode.ATTACK_SQUAD
		_target_mode_button.text = "Target: Enemy Squad"


func _on_recruit_artisan_pressed() -> void:
	if _battle_result_overlay.visible or _pause_overlay.visible or _outpost_overlay.visible or _market_overlay.visible:
		return
	var cfg_raw: Variant = _combat_units_cfg.get("artisan", {})
	var cfg: Dictionary = cfg_raw if cfg_raw is Dictionary else {}
	var l_cost: int = maxi(0, int(cfg.get("lumber_cost", 8)))
	var res: Dictionary = _titan_chassis.recruit_deck_civilian(l_cost)
	if bool(res.get("ok", false)):
		_show_status_alert("Deck %s inducted (%d/%d) — hauling & hammering repairs!" % [
			str(res.get("trade", "Artisan")),
			int(res.get("count", 1)),
			int(res.get("cap", 8)),
		])
	else:
		_show_status_alert(str(res.get("reason", "Cannot recruit Artisan")))
	_update_squad_dock_labels()


func _update_squad_dock_labels() -> void:
	_vanguard_button.text = _format_recruit_label("vanguard", "Vanguard")
	_bulwark_button.text = _format_recruit_label("bulwark", "Bulwark")
	_rifleman_button.text = _format_recruit_label("rifleman", "Ranger")
	_breacher_button.text = _format_recruit_label("breacher", "Breacher")
	_harpooner_button.text = _format_recruit_label("harpooner", "Harpooner")
	var art_cfg_raw: Variant = _combat_units_cfg.get("artisan", {})
	var art_cfg: Dictionary = art_cfg_raw if art_cfg_raw is Dictionary else {}
	var art_cost: int = maxi(0, int(art_cfg.get("lumber_cost", 8)))
	_artisan_button.text = "+Artisan %d/%d\n%dL" % [_titan_chassis.civilian_count, _titan_chassis.max_civilians, art_cost]
	_target_mode_button.text = "Target: Heart Furnace" if _target_mode == CombatUnit.TargetMode.FOCUS_FURNACE else "Target: Enemy Squad"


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
	var e_pos: Vector2 = _enemy_titan.global_position
	_battle_active = false
	_last_result_was_victory = true
	_pending_advance_chapter_from_result = false
	AudioManager.play_sfx("victory_fanfare")
	AudioManager.play_sfx("explosion_heavy", 1.1)

	if _active_game_mode == "survival":
		_clear_enemy_units()
	else:
		_clear_all_combat_units()
		_combat_vfx.clear_all()
	if _combat_vfx != null and is_instance_valid(_combat_vfx):
		_combat_vfx.spawn_explosion(e_pos, 2.0)
	if _forest_ground != null and is_instance_valid(_forest_ground):
		_forest_ground.record_ground_decal(e_pos, "vfx_scorch_mark", 1.6)
		_forest_ground.record_ground_decal(e_pos + Vector2(-28.0, 14.0), "ground_blast_crater", 1.4)

	_harpoon_bridge.reset_grapple()
	_titan_chassis.set_grappled(false)
	_titan_chassis.restore_furnace_hp()
	_fire_harpoons_button.visible = false
	_update_day_badge()

	if _enemy_titan != null and is_instance_valid(_enemy_titan):
		_enemy_titan.queue_free()
		_enemy_titan = null

	_titan_chassis.award_salvage(_salvage_coal, _salvage_lumber, _salvage_planks)
	_mission_enemies_defeated += 1

	if _active_game_mode == "survival":
		var surv_raw: Variant = _game_modes_cfg.get("survival", {})
		var surv_cfg: Dictionary = surv_raw if surv_raw is Dictionary else {}
		var t_pts: int = int(surv_cfg.get("score_per_titan", 600))
		_survival_titans_defeated += 1
		_survival_score += t_pts
		_update_mode_badge()
		if _radar_minimap != null and is_instance_valid(_radar_minimap):
			_radar_minimap.refresh_now()
		_show_status_alert("RIVAL TITAN DESTROYED! +%d Score" % t_pts)
		return

	if _active_game_mode == "normal":
		SaveManager.record_normal_result(true)
		_result_title_label.text = "SKIRMISH VICTORY"
		_result_title_label.add_theme_color_override("font_color", Color("#8AC8A0"))
		_result_body_label.text = "Enemy Rival Titan destroyed! Victory achieved in %s.\nSalvage: +%d Coal   |   +%d Lumber   |   +%d Planks" % [
			_get_biome_display_name(_active_biome_id),
			int(round(_salvage_coal)),
			_salvage_lumber,
			_salvage_planks,
		]
		_result_action_button.text = "Play Skirmish Again"
		if _result_main_menu_button != null and is_instance_valid(_result_main_menu_button):
			_result_main_menu_button.visible = true
		_battle_result_overlay.visible = true
		return

	_evaluate_mission_progress(false)
	_save_checkpoint()
	if _forest_ground.current_sector_index >= 2:
		_check_endgame_twist_trigger(true)

	_result_title_label.text = "VICTORY"
	_result_title_label.add_theme_color_override("font_color", Color("#C88A6B"))
	_result_body_label.text = "Enemy Heart Furnace destroyed!\nSalvage: +%d Coal   |   +%d Lumber   |   +%d Planks" % [
		int(round(_salvage_coal)),
		_salvage_lumber,
		_salvage_planks,
	]
	_result_action_button.text = "Claim Salvage & Continue"
	if _result_main_menu_button != null and is_instance_valid(_result_main_menu_button):
		_result_main_menu_button.visible = true
	_battle_result_overlay.visible = true


func _on_player_furnace_destroyed() -> void:
	if _battle_result_overlay.visible:
		return
	_battle_active = false
	_stop_fortress_siege()
	_last_result_was_victory = false
	_pending_advance_chapter_from_result = false
	AudioManager.play_sfx("defeat_chord")

	if _result_main_menu_button != null and is_instance_valid(_result_main_menu_button):
		_result_main_menu_button.visible = true

	if _active_game_mode == "survival":
		var rec: Dictionary = SaveManager.record_survival_run(_survival_wave, _survival_score)
		_result_title_label.text = "SURVIVAL OVER — WAVE %d" % _survival_wave
		_result_title_label.add_theme_color_override("font_color", Color("#E87A3E"))
		_result_body_label.text = "Kills: %d  |  Titans Felled: %d  |  Score: %d\nBest Wave: %d  |  High Score: %d" % [
			_survival_kills,
			_survival_titans_defeated,
			_survival_score,
			int(rec.get("survival_best_wave", _survival_wave)),
			int(rec.get("survival_high_score", _survival_score)),
		]
		_result_action_button.text = "Retry Survival"
		_battle_result_overlay.visible = true
		return

	if _active_game_mode == "normal":
		SaveManager.record_normal_result(false)
		_result_title_label.text = "SKIRMISH DEFEAT"
		_result_title_label.add_theme_color_override("font_color", Color("#C95A5A"))
		_result_body_label.text = "Your Heart Furnace fell in %s." % _get_biome_display_name(_active_biome_id)
		_result_action_button.text = "Retry Skirmish"
		_battle_result_overlay.visible = true
		return

	var stage_cfg: Dictionary = _get_current_difficulty_stage()
	var has_auto_cp: bool = bool(stage_cfg.get("auto_checkpoint_enabled", false))
	_result_title_label.text = "HEART FURNACE DESTROYED"
	_result_title_label.add_theme_color_override("font_color", Color("#C95A5A"))
	if has_auto_cp:
		_result_body_label.text = "Your Heart Furnace fell (Easy Stage — Auto-Checkpoint active).\nReload your checkpoint or load a Save Slot from Pause."
		_result_action_button.text = "Restart from Checkpoint"
	else:
		_result_body_label.text = "Your Heart Furnace fell (%s — No Auto-Checkpoint).\nMission restarts from start unless you load a Manual or Quick Save." % str(stage_cfg.get("label", "Fair+"))
		_result_action_button.text = "Restart Mission"
	_battle_result_overlay.visible = true


func _on_result_action_pressed() -> void:
	AudioManager.play_sfx("ui_click")
	_battle_result_overlay.visible = false
	if _active_game_mode == "survival":
		_start_survival_mode(_active_biome_id)
		return
	if _active_game_mode == "normal":
		_start_normal_mode(_active_biome_id)
		return
	if _last_result_was_victory:
		if _pending_advance_chapter_from_result:
			_pending_advance_chapter_from_result = false
			_launch_next_campaign_chapter()
		return

	_stop_fortress_siege()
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

	_scout_warning_active = false
	_scout_warning_timer = 0.0
	_fire_harpoons_button.visible = false
	_refresh_scout_alert_banner()
	_update_day_badge()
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
	_has_rally_point = false
	_focus_enemy_unit = null
	_rally_order_mode = false
	_rally_order_button.set_pressed_no_signal(false)
	_rally_order_button.text = "Rally Order"
	if _combat_vfx != null:
		_combat_vfx.set_rally_banner(false)
		_combat_vfx.set_focus_target(null)
	_update_logistics_hud()


static func _diamond_edge_distance(dir: Vector2, hw: float, hh: float) -> float:
	var denom: float = absf(dir.x) / maxf(1.0, hw) + absf(dir.y) / maxf(1.0, hh)
	if denom <= 0.0001:
		return hw
	return 1.0 / denom


func _clear_build_selection() -> void:
	_selected_build_id = ""
	_build_rotation = 0
	_demolish_mode = false
	_last_wall_paint_tile = Vector2i(-99, -99)
	_camera.drag_paint_enabled = false
	_build_sawmill_button.set_pressed_no_signal(false)
	_build_coop_button.set_pressed_no_signal(false)
	_build_kitchen_button.set_pressed_no_signal(false)
	_build_smeltery_button.set_pressed_no_signal(false)
	_build_armory_button.set_pressed_no_signal(false)
	_build_autocannon_button.set_pressed_no_signal(false)
	_build_broadside_button.set_pressed_no_signal(false)
	_build_quarters_button.set_pressed_no_signal(false)
	_build_granary_button.set_pressed_no_signal(false)
	_build_market_button.set_pressed_no_signal(false)
	_build_wall_button.set_pressed_no_signal(false)
	_demolish_button.set_pressed_no_signal(false)
	_rotate_shape_button.visible = false
	_deck_grid.set_show_balance_spine(false)
	_deck_grid.set_highlight_sponsons(false)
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
		_build_rotation = 0
		_demolish_mode = false
		_last_wall_paint_tile = Vector2i(-99, -99)
		_camera.drag_paint_enabled = (building_id == "obsidian_wall")
		_build_sawmill_button.set_pressed_no_signal(building_id == "sawmill")
		_build_coop_button.set_pressed_no_signal(building_id == "poultry_coop")
		_build_kitchen_button.set_pressed_no_signal(building_id == "mess_kitchen")
		_build_smeltery_button.set_pressed_no_signal(building_id == "smeltery")
		_build_armory_button.set_pressed_no_signal(building_id == "heavy_armory")
		_build_autocannon_button.set_pressed_no_signal(building_id == "autocannon")
		_build_broadside_button.set_pressed_no_signal(building_id == "broadside_cannon")
		_build_quarters_button.set_pressed_no_signal(building_id == "crew_quarters")
		_build_granary_button.set_pressed_no_signal(building_id == "granary_stockpile")
		_build_market_button.set_pressed_no_signal(building_id == "deck_marketplace")
		_build_wall_button.set_pressed_no_signal(building_id == "obsidian_wall")
		_demolish_button.set_pressed_no_signal(false)
		var is_sponson: bool = _titan_chassis.is_building_sponson_only(building_id)
		var is_rotatable: bool = _titan_chassis.is_building_rotatable(building_id)
		_rotate_shape_button.visible = is_rotatable
		_rotate_shape_button.text = "Rotate 0°"
		_deck_grid.set_show_balance_spine(true)
		_deck_grid.set_highlight_sponsons(is_sponson)
		_deck_grid.clear_placement_preview()
		if is_sponson and _titan_chassis.active_floor != 0:
			_titan_chassis.set_active_floor(0)
		if building_id == "obsidian_wall":
			_show_status_alert("Obsidian Wall: tap or drag across deck tiles to paint walls!")
	elif _selected_build_id == building_id:
		_selected_build_id = ""
		_build_rotation = 0
		_last_wall_paint_tile = Vector2i(-99, -99)
		_camera.drag_paint_enabled = false
		_rotate_shape_button.visible = false
		_deck_grid.set_show_balance_spine(_demolish_mode)
		_deck_grid.set_highlight_sponsons(_demolish_mode)
		_deck_grid.clear_placement_preview()
	_update_build_button_labels()


func _on_demolish_toggled(toggled_on: bool) -> void:
	AudioManager.play_sfx("ui_click")
	_demolish_mode = toggled_on
	if _demolish_mode:
		_selected_build_id = ""
		_build_rotation = 0
		_camera.drag_paint_enabled = false
		_build_sawmill_button.set_pressed_no_signal(false)
		_build_coop_button.set_pressed_no_signal(false)
		_build_kitchen_button.set_pressed_no_signal(false)
		_build_smeltery_button.set_pressed_no_signal(false)
		_build_armory_button.set_pressed_no_signal(false)
		_build_autocannon_button.set_pressed_no_signal(false)
		_build_broadside_button.set_pressed_no_signal(false)
		_build_quarters_button.set_pressed_no_signal(false)
		_build_granary_button.set_pressed_no_signal(false)
		_build_market_button.set_pressed_no_signal(false)
		_build_wall_button.set_pressed_no_signal(false)
		_rotate_shape_button.visible = false
		_deck_grid.clear_placement_preview()

	_deck_grid.set_show_balance_spine(not _selected_build_id.is_empty() or _demolish_mode)
	_deck_grid.set_highlight_sponsons(_demolish_mode)
	_update_build_button_labels()


func _on_rotate_shape_pressed() -> void:
	if _selected_build_id.is_empty() or not _titan_chassis.is_building_rotatable(_selected_build_id):
		return
	AudioManager.play_sfx("ui_click")
	_build_rotation = (_build_rotation + 1) % 4
	_rotate_shape_button.text = "Rotate %d°" % (_build_rotation * 90)
	_deck_grid.clear_placement_preview()


func _on_floor_button_pressed(floor_idx: int) -> void:
	if _battle_result_overlay.visible or _pause_overlay.visible or _sector_gateway_overlay.visible or _outpost_overlay.visible or _market_overlay.visible:
		_refresh_floor_selector()
		return
	AudioManager.play_sfx("ui_click")
	if floor_idx < _titan_chassis.unlocked_floors:
		if _titan_chassis.active_floor != floor_idx:
			_titan_chassis.set_active_floor(floor_idx)
			_deck_grid.clear_placement_preview()
			var info: Dictionary = _titan_chassis.get_floor_info(floor_idx)
			_show_status_alert("F%d: %s" % [floor_idx + 1, str(info.get("name", "Deck"))])
	else:
		var unlock_res: Dictionary = _titan_chassis.try_unlock_floor(floor_idx)
		if bool(unlock_res.get("ok", false)):
			_deck_grid.clear_placement_preview()
			_show_status_alert("Unlocked F%d: %s!" % [floor_idx + 1, str(unlock_res.get("floor_name", "Upper Deck"))])
		else:
			_show_status_alert(str(unlock_res.get("reason", "Floor locked")))
	_refresh_floor_selector()


func _on_deck_floors_changed(_unlocked_count: int, _active_idx: int) -> void:
	_refresh_floor_selector()
	_on_active_tile_changed(_deck_grid.active_tile)


func _refresh_floor_selector() -> void:
	var buttons: Array[Button] = [_floor1_button, _floor2_button, _floor3_button]
	for idx in range(buttons.size()):
		var btn: Button = buttons[idx]
		var is_unlocked: bool = idx < _titan_chassis.unlocked_floors
		var is_active: bool = is_unlocked and idx == _titan_chassis.active_floor
		btn.set_pressed_no_signal(is_active)
		if is_unlocked:
			btn.text = "F%d" % (idx + 1)
			btn.modulate = Color(1.0, 1.0, 1.0, 1.0)
		else:
			btn.text = "F%d +" % (idx + 1)
			btn.modulate = Color(0.85, 0.80, 0.76, 0.72)


func _format_build_button_label(building_id: String) -> String:
	var short_names: Dictionary = {
		"sawmill": "Sawmill",
		"poultry_coop": "Coop",
		"mess_kitchen": "Kitchen",
		"smeltery": "Smeltery",
		"heavy_armory": "Armory",
		"autocannon": "Autocannon",
		"broadside_cannon": "Broadside",
		"crew_quarters": "Quarters",
		"granary_stockpile": "Granary",
		"deck_marketplace": "Market",
	}
	var b_name: String = str(short_names.get(building_id, _titan_chassis.get_building_display_name(building_id)))
	var shape_tag: String = _titan_chassis.get_building_shape_label(building_id)
	if _selected_build_id == building_id:
		return "Placing: %s %s" % [b_name, shape_tag]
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
	return "%s %s (%s)" % [b_name, shape_tag, " ".join(parts)]


func _update_build_button_labels() -> void:
	if _build_drawer_panel.visible:
		_build_drawer_toggle_button.text = "Build  ▼"
	else:
		_build_drawer_toggle_button.text = "Build  ▲"
	_build_sawmill_button.text = _format_build_button_label("sawmill")
	_build_coop_button.text = _format_build_button_label("poultry_coop")
	_build_kitchen_button.text = _format_build_button_label("mess_kitchen")
	_build_smeltery_button.text = _format_build_button_label("smeltery")
	_build_armory_button.text = _format_build_button_label("heavy_armory")
	_build_autocannon_button.text = _format_build_button_label("autocannon")
	_build_broadside_button.text = _format_build_button_label("broadside_cannon")
	_build_quarters_button.text = _format_build_button_label("crew_quarters")
	_build_granary_button.text = _format_build_button_label("granary_stockpile")
	_build_market_button.text = _format_build_button_label("deck_marketplace")
	_build_wall_button.text = _format_build_button_label("obsidian_wall")
	_demolish_button.text = "Removing..." if _demolish_mode else "Remove Building"


func _on_rally_order_toggled(toggled_on: bool) -> void:
	AudioManager.play_sfx("ui_click")
	_rally_order_mode = toggled_on
	if _rally_order_mode:
		_clear_build_selection()
		_rally_order_button.text = "Tap to Rally..."
		_show_status_alert("Rally Mode: tap deck wall cover, enemy unit, or Castle gate!")
	else:
		_rally_order_button.text = "Rally Order"


func _on_camera_drag_paint(screen_pos: Vector2) -> void:
	if _selected_build_id != "obsidian_wall":
		return
	if _battle_result_overlay.visible or _pause_overlay.visible or _sector_gateway_overlay.visible or _outpost_overlay.visible or _market_overlay.visible:
		return
	var tile: Vector2i = _deck_grid.screen_to_grid(screen_pos)
	if not _deck_grid.is_in_bounds(tile) or tile == _last_wall_paint_tile:
		return
	_last_wall_paint_tile = tile
	var shape_cells: Array[Vector2i] = _titan_chassis.get_building_rotated_cells("obsidian_wall", 0)
	var origin: Vector2i = _deck_grid.clamp_shape_origin(tile, shape_cells)
	var res: Dictionary = _titan_chassis.try_place_building("obsidian_wall", origin, 0)
	if bool(res.get("ok", false)):
		AudioManager.play_sfx("ui_click")
	else:
		var reason: String = str(res.get("reason", ""))
		if reason.begins_with("Need"):
			_show_status_alert(reason)


func _find_enemy_unit_near_world(world_pos: Vector2, max_radius: float = 68.0) -> CombatUnit:
	var best: CombatUnit = null
	var best_d2: float = max_radius * max_radius
	for eu in _enemy_units:
		if not is_instance_valid(eu) or eu.is_dead:
			continue
		var d2: float = world_pos.distance_squared_to(eu.global_position + Vector2(0.0, -14.0))
		if d2 <= best_d2:
			best_d2 = d2
			best = eu
	return best


func _show_demolish_feedback(dem_res: Dictionary) -> void:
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


func _on_camera_short_tap(screen_pos: Vector2) -> void:
	if _battle_result_overlay.visible or _pause_overlay.visible or _sector_gateway_overlay.visible or _outpost_overlay.visible or _market_overlay.visible:
		return

	var tapped_tile: Vector2i = _deck_grid.screen_to_grid(screen_pos)
	var on_deck: bool = _deck_grid.is_in_bounds(tapped_tile)
	var tapped_sponson: String = _deck_grid.screen_to_sponson_id(screen_pos)
	var world_pos: Vector2 = get_viewport().get_canvas_transform().affine_inverse() * screen_pos

	# Step 3: Tap any enemy scaling ladder / grapple hook on the hull to cut it immediately!
	if _siege_assault_mgr != null and _siege_assault_mgr.try_cut_ladder_near(world_pos, _titan_chassis, _combat_vfx):
		_show_status_alert("Cut enemy scaling ladder — climbers dropped!")
		return

	# Step 4: Tap any physical part on an active Boss Warlord Titan to focus fire onto that part!
	if _active_boss != null and is_instance_valid(_active_boss) and not _active_boss.is_dead:
		var sel_part: String = _active_boss.try_select_part_at_world(world_pos)
		if not sel_part.is_empty():
			AudioManager.play_sfx("ui_click")
			_show_status_alert("Focusing Boss %s: %s!" % [_active_boss.boss_name, sel_part.replace("_", " ").to_upper()])
			return

	# Step 2: Place forward Supply Post on open ground to shorten roaming worker haul trips
	if _supply_post_place_mode:
		if on_deck or not tapped_sponson.is_empty():
			_show_status_alert("Tap open terrain outside your Titan to build a Supply Post!")
			return
		_try_place_supply_post_at(world_pos)
		return

	if not _selected_build_id.is_empty():
		if _titan_chassis.is_building_sponson_only(_selected_build_id):
			if tapped_sponson.is_empty():
				_deck_grid.clear_placement_preview()
				if on_deck:
					_show_status_alert("Tap a highlighted Port or Starboard sponson!")
				return
			var sp_result: Dictionary = _titan_chassis.try_place_sponson_weapon(_selected_build_id, tapped_sponson)
			if bool(sp_result.get("ok", false)):
				AudioManager.play_sfx("ui_click")
				_deck_grid.clear_placement_preview()
			else:
				_show_status_alert(str(sp_result.get("reason", "Cannot mount here")))
			return

		if not on_deck:
			_deck_grid.clear_placement_preview()
			return
		var shape_cells: Array[Vector2i] = _titan_chassis.get_building_rotated_cells(_selected_build_id, _build_rotation)
		var origin: Vector2i = _deck_grid.clamp_shape_origin(tapped_tile, shape_cells)
		var result: Dictionary = _titan_chassis.try_place_building(_selected_build_id, origin, _build_rotation)
		if bool(result.get("ok", false)):
			AudioManager.play_sfx("ui_click")
			_deck_grid.clear_placement_preview()
		else:
			_show_status_alert(str(result.get("reason", "Cannot build here")))
		return

	if _demolish_mode:
		if not tapped_sponson.is_empty():
			var sp_dem: Dictionary = _titan_chassis.try_demolish_sponson(tapped_sponson)
			if bool(sp_dem.get("ok", false)):
				_show_demolish_feedback(sp_dem)
			else:
				_show_status_alert("No weapon on sponson")
			return
		if not on_deck:
			return
		var dem_res: Dictionary = _titan_chassis.try_demolish_at(tapped_tile)
		if bool(dem_res.get("ok", false)):
			_show_demolish_feedback(dem_res)
		else:
			_show_status_alert("No building on F%d tile" % (_titan_chassis.active_floor + 1))
		return

	# Interactive Squad Focus-Target: tapping an enemy soldier anytime locks squad focus onto that threat!
	var tapped_enemy: CombatUnit = _find_enemy_unit_near_world(world_pos, 72.0)
	if tapped_enemy != null and not _player_units.is_empty():
		_focus_enemy_unit = tapped_enemy
		_combat_vfx.set_focus_target(_focus_enemy_unit)
		AudioManager.play_sfx("ui_click")
		if _rally_order_mode:
			_rally_order_mode = false
			_rally_order_button.set_pressed_no_signal(false)
			_rally_order_button.text = "Rally Order"
		_show_status_alert("Squad Focus Target: Enemy %s!" % tapped_enemy.unit_type.capitalize())
		return

	# Interactive Rally Banner mode: tap any deck wall cover, open terrain (disembark on land!), enemy worker, or Castle gate!
	if _rally_order_mode:
		_has_rally_point = true
		_rally_world_pos = world_pos
		_focus_enemy_unit = null
		_combat_vfx.set_focus_target(null)
		_combat_vfx.set_rally_banner(true, _rally_world_pos)
		_rally_order_mode = false
		_rally_order_button.set_pressed_no_signal(false)
		_rally_order_button.text = "Rally Order"
		AudioManager.play_sfx("ui_click")
		var cov_bonus: float = _titan_chassis.get_cover_bonus_at(_rally_world_pos)
		if cov_bonus > 0.01:
			_show_status_alert("Squad Rally: Obsidian Wall Cover (+%d%% Def)!" % int(round(cov_bonus * 100.0)))
		elif not on_deck:
			_show_status_alert("Squads disembarking onto land — marching to Rally Banner!")
		else:
			_show_status_alert("Squad Rally Banner planted on deck!")
		_radar_minimap.refresh_now()
		return

	if on_deck or not tapped_sponson.is_empty():
		# Step 2: Tap any placed turret / sponson on deck to inspect range ring, toggle priority, upgrade, or repair!
		var tapped_bldg: DeckBuilding = _titan_chassis.find_building_near_world(world_pos, 96.0)
		if tapped_bldg != null and tapped_bldg.is_turret:
			_select_turret_for_control(tapped_bldg)
			AudioManager.play_sfx("ui_click")
			return
		_close_turret_control_pill()
		# Tap wrecked/damaged deck rubble for quick manual field repair!
		if on_deck:
			var rep_res: Dictionary = _titan_chassis.try_repair_building_at_tile(tapped_tile)
			if bool(rep_res.get("ok", false)):
				_show_status_alert("Repaired %s (-%dL)" % [str(rep_res.get("name", "Building")), int(rep_res.get("cost", 4))])
				return
			elif rep_res.has("reason"):
				_show_status_alert(str(rep_res["reason"]))
				return
		_deck_grid.select_tile_at_screen_pos(screen_pos)
		return

	_close_turret_control_pill()
	_deck_grid.select_tile_at_screen_pos(screen_pos)
	var walk_target: Vector2 = _titan_chassis.clamp_walk_target(world_pos)
	var foot_offs: Array[Vector2] = _titan_chassis.get_ground_foot_local_offsets(false)

	if not _forest_ground.is_open_ground(walk_target, _titan_chassis.tree_clearance_px, _titan_chassis.leg_spread_x, _titan_chassis.leg_drop_y, foot_offs):
		if _forest_ground.is_blocked_by_terrain_solid(walk_target, _titan_chassis.leg_spread_x, _titan_chassis.leg_drop_y, foot_offs):
			_show_status_alert("Solid rock or cliff — tap open ground or forest to march.")
		return

	if _titan_chassis.command_walk_to(walk_target):
		_destination_marker.show_at(_titan_chassis.target_position)


func _on_camera_pointer_hover(screen_pos: Vector2) -> void:
	if _battle_result_overlay.visible or _pause_overlay.visible or _sector_gateway_overlay.visible or _outpost_overlay.visible or _market_overlay.visible:
		return

	if not _selected_build_id.is_empty():
		if _titan_chassis.is_building_sponson_only(_selected_build_id):
			var sp_id: String = _deck_grid.screen_to_sponson_id(screen_pos)
			if not sp_id.is_empty():
				var sp_check: Dictionary = _titan_chassis.can_place_sponson_weapon(_selected_build_id, sp_id)
				var sp_valid: bool = (
					bool(sp_check.get("ok", false))
					and _titan_chassis.can_afford_building(_selected_build_id)
				)
				_deck_grid.set_sponson_placement_preview(sp_id, sp_valid)
			else:
				_deck_grid.clear_placement_preview()
			return

		var tile: Vector2i = _deck_grid.screen_to_grid(screen_pos)
		if _deck_grid.is_in_bounds(tile):
			var shape_cells: Array[Vector2i] = _titan_chassis.get_building_rotated_cells(_selected_build_id, _build_rotation)
			var origin: Vector2i = _deck_grid.clamp_shape_origin(tile, shape_cells)
			var place_check: Dictionary = _titan_chassis.can_place_building_at(_selected_build_id, origin, _build_rotation)
			var is_valid: bool = (
				bool(place_check.get("ok", false))
				and _titan_chassis.can_afford_building(_selected_build_id)
			)
			_deck_grid.set_shape_placement_preview(true, origin, shape_cells, is_valid)
		else:
			_deck_grid.clear_placement_preview()
		return

	_deck_grid.select_tile_at_screen_pos(screen_pos)


func _on_anchor_button_pressed() -> void:
	if _pause_overlay.visible or _battle_result_overlay.visible or _sector_gateway_overlay.visible or _outpost_overlay.visible or _market_overlay.visible:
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
			if _fortress_siege_active:
				_stop_fortress_siege()
		TitanChassis.AnchorState.DROPPING:
			_anchor_button.text = "Dropping..."
			_anchor_button.disabled = true
		TitanChassis.AnchorState.ANCHORED:
			_anchor_button.text = "Raise Anchor"
			_anchor_button.disabled = false
		TitanChassis.AnchorState.RECALLING:
			_anchor_button.text = "Recalling..."
			_anchor_button.disabled = true
			if _fortress_siege_active:
				_stop_fortress_siege()
		TitanChassis.AnchorState.RAISING:
			_anchor_button.text = "Raising..."
			_anchor_button.disabled = true
			if _fortress_siege_active:
				_stop_fortress_siege()
	_update_outpost_proximity()
	_update_fortress_siege_proximity()


func _on_active_tile_changed(tile: Vector2i) -> void:
	var fl: int = _titan_chassis.active_floor + 1
	if _deck_grid.is_in_bounds(tile):
		_tile_coord_label.text = "F%d: %d, %d" % [fl, tile.x, tile.y]
	else:
		_tile_coord_label.text = "F%d: --" % fl


func _on_coal_changed(current_coal: float, max_coal: float) -> void:
	_coal_bar.max_value = max_coal
	_coal_bar.value = current_coal
	_coal_value_label.text = "%d / %d" % [ceili(current_coal), int(round(max_coal))]


func _on_lumber_changed(total_lumber: int) -> void:
	_lumber_value_label.text = "%d/%d" % [total_lumber, _titan_chassis.max_lumber]


func _on_planks_changed(total_planks: int) -> void:
	_planks_value_label.text = "%d/%d" % [total_planks, _titan_chassis.max_planks]


func _on_ore_changed(total_ore: int) -> void:
	_ore_value_label.text = "%d/%d" % [total_ore, _titan_chassis.max_ore]


func _on_steel_changed(total_steel: int) -> void:
	_steel_value_label.text = "%d/%d" % [total_steel, _titan_chassis.max_steel]


func _on_relics_changed(total_relics: int) -> void:
	_relics_value_label.text = "%d" % total_relics


func _on_furnace_upgraded(new_tier: int, tier_name: String) -> void:
	_update_furnace_tier_badge()
	_show_status_alert("Heart Furnace Tier %d: %s!" % [new_tier, tier_name])
	_check_endgame_twist_trigger()


func _update_furnace_tier_badge() -> void:
	_furnace_tier_label.text = "T%d" % _titan_chassis.furnace_tier
	_furnace_tier_label.add_theme_color_override("font_color", Color("#C88A6B") if _titan_chassis.furnace_tier >= 2 else Color("#F4EFE6"))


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


# ==============================================================================
# Campaign Missions, Live Objective Tracker & Navigator Lyra (Interactive Guide)
# ==============================================================================

func _load_missions_config() -> void:
	var cfg: Dictionary = _read_json_dict(MISSIONS_CONFIG_PATH)
	_active_mission_id = str(cfg.get("default_mission_id", "mission_1"))
	_missions_list.clear()
	_missions_by_id.clear()
	var m_raw: Variant = cfg.get("missions", [])
	if m_raw is Array:
		for item in m_raw as Array:
			if item is Dictionary:
				var m_dict: Dictionary = (item as Dictionary).duplicate(true)
				var mid: String = str(m_dict.get("id", ""))
				if not mid.is_empty():
					_missions_list.append(m_dict)
					_missions_by_id[mid] = m_dict
	var codex_raw: Variant = cfg.get("codex", {})
	_codex_cfg = (codex_raw as Dictionary).duplicate(true) if codex_raw is Dictionary else {}
	if not _missions_by_id.has(_active_mission_id) and not _missions_list.is_empty():
		_active_mission_id = str(_missions_list[0].get("id", "mission_1"))


func _get_active_mission_cfg() -> Dictionary:
	if _missions_by_id.has(_active_mission_id):
		return _missions_by_id[_active_mission_id] as Dictionary
	if not _missions_list.is_empty():
		return _missions_list[0]
	return {}


func _is_fortress_conquered_any_chapter(fortress_id: String) -> bool:
	var active_fort: EnemyFortress = _forest_ground.get_active_fortress()
	if active_fort != null and active_fort.fortress_id == fortress_id and active_fort.is_destroyed:
		return true
	var suffix: String = ":" + fortress_id
	for k in _conquered_fortresses.keys():
		if str(k).ends_with(suffix):
			return true
	return false


func _evaluate_objective(obj: Dictionary) -> Dictionary:
	var o_type: String = str(obj.get("type", ""))
	var target: int = maxi(1, int(obj.get("target", 1)))
	var current: int = 0
	var done: bool = false

	match o_type:
		"resource_or_building":
			var res_k: String = str(obj.get("resource", "lumber"))
			var b_id: String = str(obj.get("building_id", ""))
			var r_val: int = _get_resource_amount_and_cap(res_k).x
			if not b_id.is_empty() and _titan_chassis.get_placed_building_count(b_id) >= 1:
				current = target
				done = true
			else:
				current = mini(r_val, target)
				done = r_val >= target
		"building_count":
			var b_id: String = str(obj.get("building_id", ""))
			current = _titan_chassis.get_placed_building_count(b_id)
			done = current >= target
		"resource_at_least":
			var res_k: String = str(obj.get("resource", "steel"))
			current = _get_resource_amount_and_cap(res_k).x
			done = current >= target
		"morale_at_least":
			current = int(round(_titan_chassis.morale))
			done = current >= target
		"defeat_enemy_titan":
			current = _mission_enemies_defeated
			done = current >= target
		"sponson_count":
			current = _titan_chassis.get_mounted_sponson_count()
			done = current >= target
		"squad_count":
			current = _get_alive_player_squad_count()
			done = current >= target
		"fortress_siege_or_conquered":
			var fid: String = str(obj.get("fortress_id", "timber_keep"))
			var active_fort: EnemyFortress = _forest_ground.get_active_fortress()
			var sieging: bool = _fortress_siege_active and active_fort != null and active_fort.fortress_id == fid
			done = sieging or _is_fortress_conquered_any_chapter(fid)
			current = 1 if done else 0
		"fortress_conquered":
			var fid: String = str(obj.get("fortress_id", "timber_keep"))
			done = _is_fortress_conquered_any_chapter(fid)
			current = 1 if done else 0
		"unlocked_floors":
			current = _titan_chassis.unlocked_floors
			done = current >= target
		"furnace_tier":
			current = _titan_chassis.furnace_tier
			done = current >= target
		"sandbox_endless":
			current = _completed_missions.size()
			done = false
		_:
			current = 0
			done = false

	var progress_txt: String = "DONE" if done else (("%d/%d" % [mini(current, target), target]) if target > 1 else "ACTIVE")
	if o_type == "morale_at_least":
		progress_txt = "%d%% / %d%%" % [mini(current, 100), target]
	elif o_type == "sandbox_endless":
		progress_txt = "SANDBOX"

	return {
		"current": current,
		"target": target,
		"done": done,
		"progress_text": progress_txt,
	}


func _evaluate_mission_progress(silent: bool = false) -> void:
	var mission: Dictionary = _get_active_mission_cfg()
	if mission.is_empty():
		return

	var m_id: String = str(mission.get("id", _active_mission_id))
	var m_code: String = str(mission.get("code", "M1"))
	var m_short: String = str(mission.get("short_title", "Expedition"))
	var objs_raw: Variant = mission.get("objectives", [])
	var objs: Array = objs_raw if objs_raw is Array else []
	if objs.is_empty():
		return

	var is_sandbox: bool = (m_id == "free_expedition")
	var first_incomplete: int = -1
	var active_eval: Dictionary = {}

	for i in range(objs.size()):
		var obj_raw: Variant = objs[i]
		if not (obj_raw is Dictionary):
			continue
		var obj: Dictionary = obj_raw as Dictionary
		var ev: Dictionary = _evaluate_objective(obj)
		if not bool(ev.get("done", false)) and first_incomplete == -1:
			first_incomplete = i
			active_eval = ev

	if first_incomplete == -1 and not is_sandbox:
		# All mission objectives completed!
		_guide_step_index = objs.size()
		var newly_completed: bool = not _completed_missions.has(m_id)
		_completed_missions[m_id] = true
		if newly_completed and not silent:
			_award_mission_completion(mission)

		if _mission_tracker_label != null and is_instance_valid(_mission_tracker_label):
			_mission_tracker_label.text = "★ %s COMPLETE — Open Missions for Next!" % m_code
			_mission_tracker_label.add_theme_color_override("font_color", Color("#F4EFE6"))
		var rew_raw: Variant = mission.get("rewards", {})
		var rew_dict: Dictionary = rew_raw if rew_raw is Dictionary else {}
		if _guide_advisor != null and is_instance_valid(_guide_advisor):
			_guide_advisor.update_guidance(
				m_code,
				m_short,
				objs.size() - 1,
				objs.size(),
				"★ Mission Complete!",
				"COMPLETE",
				"All mission objectives achieved! Keep fortifying or collect spoils.",
				"Tap Missions below to launch the next Campaign Mission or Free Expedition.",
				str(rew_dict.get("label", "Mission Star Unlocked!")),
				"happy",
				false
			)
		if _highlight_active:
			_refresh_highlight_target()
		return

	var step_idx: int = clampi(0 if is_sandbox else first_incomplete, 0, objs.size() - 1)
	if step_idx > _guide_step_index and not silent:
		AudioManager.play_sfx("deposit_chime")
		if _guide_advisor != null and is_instance_valid(_guide_advisor):
			_guide_advisor.set_new_step_badge(true)
		# Auto-trigger Scout Alert in Mission 2 as soon as player finishes placing Obsidian Walls!
		if m_id == "mission_2" and step_idx == 3 and _enemy_titan == null and not _scout_warning_active:
			_begin_scout_warning()
	_guide_step_index = step_idx

	var cur_obj_raw: Variant = objs[step_idx]
	var cur_obj: Dictionary = cur_obj_raw if cur_obj_raw is Dictionary else {}
	var obj_label: String = str(cur_obj.get("label", "Objective"))
	var prog_txt: String = str(active_eval.get("progress_text", ""))
	if _mission_tracker_label != null and is_instance_valid(_mission_tracker_label):
		if is_sandbox:
			_mission_tracker_label.text = "FREE • %s  (%d/5 ★)" % [obj_label, _count_completed_campaign_missions()]
		elif prog_txt == "ACTIVE":
			_mission_tracker_label.text = "%s • %s" % [m_code, obj_label]
		else:
			_mission_tracker_label.text = "%s • %s: %s" % [m_code, obj_label, prog_txt]
		_mission_tracker_label.add_theme_color_override("font_color", Color("#C88A6B"))

	var show_core_shortcut: bool = (str(cur_obj.get("type", "")) == "furnace_tier")
	if _guide_advisor != null and is_instance_valid(_guide_advisor):
		_guide_advisor.update_guidance(
			m_code,
			m_short,
			step_idx,
			objs.size(),
			obj_label,
			prog_txt,
			str(cur_obj.get("lyra_gather", "")),
			str(cur_obj.get("lyra_build", "")),
			str(cur_obj.get("lyra_reward", "")),
			str(cur_obj.get("lyra_mood", "happy")),
			show_core_shortcut
		)


func _count_completed_campaign_missions() -> int:
	var c: int = 0
	for m in _missions_list:
		var mid: String = str(m.get("id", ""))
		if mid != "free_expedition" and _completed_missions.has(mid):
			c += 1
	return c


func _award_mission_completion(mission: Dictionary) -> void:
	var m_id: String = str(mission.get("id", ""))
	var m_title: String = str(mission.get("title", "Mission"))
	var rew_raw: Variant = mission.get("rewards", {})
	var rew: Dictionary = rew_raw if rew_raw is Dictionary else {}
	if not _reward_claimed_missions.has(m_id):
		_reward_claimed_missions[m_id] = true
		if _titan_chassis != null and is_instance_valid(_titan_chassis):
			_titan_chassis.award_fortress_loot(
				float(rew.get("coal", 0)),
				int(rew.get("lumber", 0)),
				int(rew.get("planks", 0)),
				int(rew.get("steel", 0)),
				int(rew.get("relics", 0))
			)
	AudioManager.play_sfx("victory_fanfare")
	if _guide_advisor != null and is_instance_valid(_guide_advisor):
		_guide_advisor.set_new_step_badge(true)
	_show_status_alert("★ %s COMPLETE! %s" % [m_title, str(rew.get("label", ""))])
	SaveManager.save_campaign_carryover(_serialize_campaign_carryover())
	SaveManager.save_slot(SaveManager.autosave_id, _serialize_game_state())


func _on_guide_highlight_toggled(active: bool) -> void:
	_highlight_active = active
	_refresh_highlight_target()


func _on_guide_core_upgrade_requested() -> void:
	if _pause_overlay.visible or _battle_result_overlay.visible or _sector_gateway_overlay.visible or _market_overlay.visible or _mission_select_overlay.visible:
		return
	_open_outpost_modal("furnace")


func _refresh_highlight_target() -> void:
	if _highlight_pulse_layer == null or not is_instance_valid(_highlight_pulse_layer):
		return
	if not _highlight_active or _pause_overlay.visible or _mission_select_overlay.visible or _outpost_overlay.visible or _market_overlay.visible:
		_highlight_pulse_layer.clear_target()
		return

	var mission: Dictionary = _get_active_mission_cfg()
	if mission.is_empty():
		_highlight_pulse_layer.clear_target()
		return

	var m_id: String = str(mission.get("id", ""))
	if _completed_missions.has(m_id) and m_id != "free_expedition":
		if _missions_button != null and is_instance_valid(_missions_button):
			_highlight_pulse_layer.set_target_control(_missions_button, "NEXT MISSION")
		return

	var objs_raw: Variant = mission.get("objectives", [])
	var objs: Array = objs_raw if objs_raw is Array else []
	if objs.is_empty():
		_highlight_pulse_layer.clear_target()
		return

	var idx: int = clampi(_guide_step_index, 0, objs.size() - 1)
	var cur_obj_raw: Variant = objs[idx]
	var cur_obj: Dictionary = cur_obj_raw if cur_obj_raw is Dictionary else {}
	var h_key: String = str(cur_obj.get("highlight_key", ""))
	var resolved: Dictionary = _resolve_highlight_control(h_key)
	var ctrl_raw: Variant = resolved.get("control", null)
	var ctrl: Control = ctrl_raw if ctrl_raw is Control else null
	var callout: String = str(resolved.get("callout", "NEXT STEP"))
	if ctrl != null and is_instance_valid(ctrl) and ctrl.is_visible_in_tree():
		_highlight_pulse_layer.set_target_control(ctrl, callout)
	else:
		_highlight_pulse_layer.clear_target()


func _resolve_highlight_control(h_key: String) -> Dictionary:
	var build_map: Dictionary = {
		"build_sawmill": { "control": _build_sawmill_button, "callout": "PLACE SAWMILL" },
		"build_kitchen": { "control": _build_kitchen_button, "callout": "PLACE KITCHEN" },
		"build_coop": { "control": _build_coop_button, "callout": "PLACE COOP" },
		"build_smeltery": { "control": _build_smeltery_button, "callout": "PLACE SMELTERY" },
		"build_wall": { "control": _build_wall_button, "callout": "DRAG-PLACE WALLS" },
		"build_autocannon": { "control": _build_autocannon_button, "callout": "MOUNT SPONSON" },
		"build_quarters": { "control": _build_quarters_button, "callout": "PLACE QUARTERS" },
		"build_granary": { "control": _build_granary_button, "callout": "PLACE GRANARY" },
	}
	if build_map.has(h_key):
		if _build_drawer_panel == null or not is_instance_valid(_build_drawer_panel) or not _build_drawer_panel.visible:
			return { "control": _build_drawer_toggle_button, "callout": "OPEN BUILD DRAWER" }
		var mapped_raw: Variant = build_map.get(h_key, {})
		return mapped_raw if mapped_raw is Dictionary else { "control": _build_drawer_toggle_button, "callout": "BUILD DRAWER" }

	match h_key:
		"anchor_button":
			return { "control": _anchor_button, "callout": "DROP ANCHOR" }
		"build_drawer":
			return { "control": _build_drawer_toggle_button, "callout": "BUILD DRAWER" }
		"floor2":
			return { "control": _floor2_button, "callout": "UNLOCK FLOOR F2" }
		"floor3":
			return { "control": _floor3_button, "callout": "UNLOCK FLOOR F3" }
		"squad_dock":
			return { "control": _squad_dock_panel, "callout": "RECRUIT SQUAD" }
		"rally_order":
			return { "control": _rally_order_button, "callout": "RALLY / FOCUS" }
		"summon_rival":
			return { "control": _hud_raid_countdown_btn if _hud_raid_countdown_btn != null else _summon_rival_button, "callout": "START RAID" }
		"speed_toggle":
			return { "control": _speed_toggle_button, "callout": "1x / 2x SPEED" }
		"radar_toggle":
			return { "control": _radar_drawer_panel, "callout": "CHECK RADAR" }
		"siege_ramp":
			if _siege_ramp_button != null and is_instance_valid(_siege_ramp_button) and _siege_ramp_button.visible:
				return { "control": _siege_ramp_button, "callout": "DEPLOY SIEGE RAMP" }
			return { "control": _radar_drawer_panel, "callout": "MARCH EAST TO KEEP" }
		"hail_outpost":
			if _hail_outpost_button != null and is_instance_valid(_hail_outpost_button) and _hail_outpost_button.visible:
				return { "control": _hail_outpost_button, "callout": "HAIL OUTPOST" }
			return { "control": _radar_drawer_panel, "callout": "UPGRADE CORE T3" }
		"missions_button":
			return { "control": _pause_button, "callout": "CAMPAIGN & MISSIONS" }
	return { "control": _pause_button, "callout": "NEXT STEP" }


func _on_missions_button_pressed() -> void:
	if _battle_result_overlay.visible or _sector_gateway_overlay.visible or _outpost_overlay.visible or _market_overlay.visible:
		return
	AudioManager.play_sfx("ui_click")
	if _mission_select_overlay.visible:
		_close_mission_select_modal()
	else:
		_open_mission_select_modal()


func _on_pause_missions_pressed() -> void:
	AudioManager.play_sfx("ui_click")
	_pause_overlay.visible = false
	_open_mission_select_modal()


func _open_mission_select_modal() -> void:
	_comms_overlay.visible = false
	_comms_toggle_button.set_pressed_no_signal(false)
	var tree: SceneTree = get_tree()
	if tree != null:
		tree.paused = true
	_apply_sim_speed()
	if _highlight_pulse_layer != null and is_instance_valid(_highlight_pulse_layer):
		_highlight_pulse_layer.clear_target()
	if _mission_feedback_label != null and is_instance_valid(_mission_feedback_label):
		_mission_feedback_label.text = ""
	if _mission_select_overlay != null and is_instance_valid(_mission_select_overlay):
		_mission_select_overlay.visible = true
	_refresh_mission_select_modal()


func _close_mission_select_modal() -> void:
	AudioManager.play_sfx("ui_click")
	if _mission_select_overlay != null and is_instance_valid(_mission_select_overlay):
		_mission_select_overlay.visible = false
	var tree: SceneTree = get_tree()
	if tree != null:
		tree.paused = _in_main_menu
	if _in_main_menu:
		Engine.time_scale = 1.0
		if _main_menu_overlay != null and is_instance_valid(_main_menu_overlay):
			_main_menu_overlay.visible = true
		return
	_apply_sim_speed()
	_refresh_highlight_target()


func _refresh_mission_select_modal() -> void:
	if _mission_cards_vbox == null or not is_instance_valid(_mission_cards_vbox):
		return
	for child in _mission_cards_vbox.get_children():
		if is_instance_valid(child):
			child.queue_free()

	for m in _missions_list:
		var m_id: String = str(m.get("id", ""))
		var m_code: String = str(m.get("code", "M1"))
		var m_title: String = str(m.get("title", "Mission"))
		var m_cat: String = str(m.get("category", "Campaign"))
		var m_desc: String = str(m.get("description", ""))
		var is_active: bool = (m_id == _active_mission_id)
		var is_completed: bool = _completed_missions.has(m_id)
		var rew_raw: Variant = m.get("rewards", {})
		var rew_d: Dictionary = rew_raw if rew_raw is Dictionary else {}
		var rew_lbl: String = str(rew_d.get("label", ""))

		var row: PanelContainer = _make_modal_row_panel()
		var hbox := HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 12)
		row.add_child(hbox)

		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_theme_constant_override("separation", 4)
		hbox.add_child(info)

		var title_row := HBoxContainer.new()
		title_row.add_theme_constant_override("separation", 10)
		info.add_child(title_row)

		var title_lbl := Label.new()
		title_lbl.text = "%s  [%s]" % [m_title, m_cat]
		title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		title_lbl.add_theme_font_size_override("font_size", 17)
		title_lbl.add_theme_color_override("font_color", Color("#F4EFE6"))
		title_row.add_child(title_lbl)

		var badge_lbl := Label.new()
		if is_completed:
			badge_lbl.text = "★ COMPLETED"
			badge_lbl.add_theme_color_override("font_color", Color("#C88A6B"))
		elif is_active:
			badge_lbl.text = "● ACTIVE"
			badge_lbl.add_theme_color_override("font_color", Color("#8AC8A0"))
		else:
			badge_lbl.text = m_code
			badge_lbl.add_theme_color_override("font_color", Color("#F4EFE6", 0.65))
		badge_lbl.add_theme_font_size_override("font_size", 14)
		title_row.add_child(badge_lbl)

		var desc_lbl := Label.new()
		desc_lbl.text = m_desc
		desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_lbl.add_theme_font_size_override("font_size", 13)
		desc_lbl.add_theme_color_override("font_color", Color("#F4EFE6", 0.85))
		info.add_child(desc_lbl)

		var checklist_lines: Array[String] = []
		var objs_raw: Variant = m.get("objectives", [])
		if objs_raw is Array:
			for obj_item in objs_raw as Array:
				if not (obj_item is Dictionary):
					continue
				var obj_d: Dictionary = obj_item as Dictionary
				var mark: String = "[✓]" if is_completed else "[ ]"
				var extra: String = ""
				if is_active:
					var ev: Dictionary = _evaluate_objective(obj_d)
					mark = "[✓]" if bool(ev.get("done", false)) else "[•]"
					extra = " (%s)" % str(ev.get("progress_text", ""))
				checklist_lines.append("%s %s%s" % [mark, str(obj_d.get("label", "")), extra])

		var check_lbl := Label.new()
		check_lbl.text = "  •  ".join(checklist_lines)
		check_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		check_lbl.add_theme_font_size_override("font_size", 12)
		check_lbl.add_theme_color_override("font_color", Color("#F4EFE6", 0.78))
		info.add_child(check_lbl)

		if not rew_lbl.is_empty():
			var r_lbl := Label.new()
			r_lbl.text = "REWARD: %s" % rew_lbl
			r_lbl.add_theme_font_size_override("font_size", 12)
			r_lbl.add_theme_color_override("font_color", Color("#C88A6B"))
			info.add_child(r_lbl)

		var btn_label: String = "Restart" if is_active else ("Play Sandbox" if m_id == "free_expedition" else "Launch")
		var launch_btn: Button = _make_modal_action_button(btn_label, 134, 50)
		var captured_id: String = m_id
		launch_btn.pressed.connect(func() -> void:
			_launch_mission(captured_id)
		)
		hbox.add_child(launch_btn)

		_mission_cards_vbox.add_child(row)


func _launch_mission(mission_id: String) -> void:
	if not _missions_by_id.has(mission_id):
		return
	var mission_raw: Variant = _missions_by_id.get(mission_id, {})
	if not (mission_raw is Dictionary):
		return
	var mission: Dictionary = mission_raw as Dictionary
	var start_raw: Variant = mission.get("starting_state", {})
	var start_cfg: Dictionary = start_raw if start_raw is Dictionary else {}
	var target_sector: int = clampi(int(mission.get("sector_index", 0)), 0, 2)

	# Section 3 (leviathan2.md): Carry over all soldiers, heroes, buildings, weapons, upgrades, Titan tier & Furnace level!
	var is_restarting_same: bool = (mission_id == _active_mission_id)
	var carry_payload: Dictionary = {}
	if not is_restarting_same:
		carry_payload = _serialize_campaign_carryover()
		SaveManager.save_campaign_carryover(carry_payload)

	_in_main_menu = false
	_active_game_mode = "campaign"
	if _main_menu_overlay != null and is_instance_valid(_main_menu_overlay):
		_main_menu_overlay.visible = false
	AudioManager.set_menu_mode(false)
	AudioManager.play_sfx("ui_click")
	_clear_build_selection()
	_stop_fortress_siege()
	_clear_all_combat_units()
	if _combat_vfx != null and is_instance_valid(_combat_vfx):
		_combat_vfx.clear_all()
	if _speech_bubbles != null and is_instance_valid(_speech_bubbles):
		_speech_bubbles.clear_all()
	if _harpoon_bridge != null and is_instance_valid(_harpoon_bridge):
		_harpoon_bridge.reset_grapple()
	if _enemy_titan != null and is_instance_valid(_enemy_titan):
		_enemy_titan.queue_free()
		_enemy_titan = null

	_active_mission_id = mission_id
	_guide_step_index = 0
	_mission_enemies_defeated = 0
	_rival_spawned = false
	_battle_active = false
	_scout_warning_active = false
	_scout_warning_timer = 0.0
	_auto_spawn_timer = maxf(12.0, float(start_cfg.get("auto_spawn_delay_sec", 45.0)))
	_expedition_day = 1
	_day_elapsed_sec = 0.0
	_gateway_prompt_dismissed = false
	_kill_streak_count = 0
	_kill_streak_timer = 0.0
	_kill_streak_dmg_bonus = 0.0
	if _streak_panel != null and is_instance_valid(_streak_panel):
		_streak_panel.visible = false
	if _fire_harpoons_button != null and is_instance_valid(_fire_harpoons_button):
		_fire_harpoons_button.visible = false
	if _siege_ramp_button != null and is_instance_valid(_siege_ramp_button):
		_siege_ramp_button.visible = false
	if _destination_marker != null and is_instance_valid(_destination_marker):
		_destination_marker.hide_marker()

	var m_biome: String = str(mission.get("biome", ""))
	if m_biome.is_empty():
		var sec_biomes: Array[String] = ["timber_forest", "cinder_ridge", "iron_wastes"]
		m_biome = sec_biomes[clampi(target_sector, 0, 2)]
	_active_biome_id = m_biome
	if _forest_ground != null and is_instance_valid(_forest_ground):
		_forest_ground.set_biome(_active_biome_id)
	AudioManager.set_biome_ambience(_active_biome_id)

	_apply_current_chapter_scaling()
	var sec_cfg: Dictionary = _forest_ground.load_sector(target_sector, _ysort_layer)
	_bind_active_fortress()
	if not carry_payload.is_empty():
		var carry_titan_raw: Variant = carry_payload.get("titan", {})
		var carry_titan: Dictionary = carry_titan_raw if carry_titan_raw is Dictionary else {}
		_titan_chassis.apply_campaign_carryover(carry_titan, start_cfg, _forest_ground.sector_spawn_pos)
	else:
		_titan_chassis.apply_mission_start_state(start_cfg, _forest_ground.sector_spawn_pos)
	_apply_sector_config(sec_cfg, true)
	_last_titan_pos = _titan_chassis.global_position
	_sync_ysort_depth_bands(true)

	if not carry_payload.is_empty():
		var carry_soldiers_raw: Variant = carry_payload.get("soldiers", [])
		if carry_soldiers_raw is Array:
			_restore_carried_soldiers(carry_soldiers_raw as Array)

	_camera.focus_world_position(_deck_grid.get_grid_center_global(), true)
	_update_day_badge()
	_refresh_scout_alert_banner()
	_update_furnace_tier_badge()
	_refresh_floor_selector()
	_update_logistics_hud()
	_update_squad_dock_labels()
	_update_outpost_proximity()
	_update_fortress_siege_proximity()
	_update_mode_badge()
	if _radar_minimap != null and is_instance_valid(_radar_minimap):
		_radar_minimap.refresh_now()

	_close_mission_select_modal()
	if _guide_advisor != null and is_instance_valid(_guide_advisor):
		_guide_advisor.set_expanded(true)
	_evaluate_mission_progress(true)
	_refresh_highlight_target()
	_save_checkpoint()
	SaveManager.save_slot(SaveManager.autosave_id, _serialize_game_state())
	var carry_tag: String = " (Fleet & Army Carried Over!)" if not carry_payload.is_empty() else ""
	_show_status_alert("Launched %s%s" % [str(mission.get("title", "Mission")), carry_tag])


# ============================================================================
# STEP 1 (leviathan2.md): Quality Tiers, FPS Counter, Combat Abilities,
# Hit-Feel & Full Campaign Carry-Over
# ============================================================================

func _setup_step1_hud() -> void:
	# 1. Compact Debug FPS + Quality Tier pill & Kill-Streak badge in TopRightHud
	var top_right_hud: Node = get_node_or_null("HudLayer/SafeAreaMargin/TopRightHud")
	if top_right_hud is VBoxContainer:
		var status_row := HBoxContainer.new()
		status_row.name = "Step1StatusRow"
		status_row.size_flags_horizontal = Control.SIZE_SHRINK_END
		status_row.add_theme_constant_override("separation", 8)
		top_right_hud.add_child(status_row)
		top_right_hud.move_child(status_row, 1)

		_streak_panel = _make_step1_badge_panel(Color("#C88A6B"))
		_streak_panel.visible = false
		_streak_label = Label.new()
		_streak_label.text = "2x STREAK"
		_streak_label.add_theme_font_size_override("font_size", 13)
		_streak_label.add_theme_color_override("font_color", Color("#F4EFE6"))
		_streak_panel.add_child(_streak_label)
		status_row.add_child(_streak_panel)

		_fps_panel = _make_step1_badge_panel(Color("#C88A6B", 0.72))
		_fps_panel.visible = SaveManager.show_debug_fps
		_fps_label = Label.new()
		_fps_label.text = "FPS 60 • MED"
		_fps_label.add_theme_font_size_override("font_size", 13)
		_fps_label.add_theme_color_override("font_color", Color("#F4EFE6", 0.92))
		_fps_panel.add_child(_fps_label)
		status_row.add_child(_fps_panel)

	# 2. Ram Charge & Harpoon Yank tactical buttons in BottomRightHud
	var bottom_right_hud: Node = get_node_or_null("HudLayer/SafeAreaMargin/BottomRightHud")
	if bottom_right_hud is VBoxContainer:
		_harpoon_yank_button = _make_step1_action_button("Harpoon Yank (7C)", 236, 54)
		_harpoon_yank_button.visible = false
		_harpoon_yank_button.pressed.connect(_on_harpoon_yank_pressed)
		bottom_right_hud.add_child(_harpoon_yank_button)
		bottom_right_hud.move_child(_harpoon_yank_button, 0)
		_camera.register_ui_blocker(_harpoon_yank_button)

		_ram_charge_button = _make_step1_action_button("Ram Charge (12C)", 236, 54)
		_ram_charge_button.visible = true
		_ram_charge_button.pressed.connect(_on_ram_charge_pressed)
		bottom_right_hud.add_child(_ram_charge_button)
		bottom_right_hud.move_child(_ram_charge_button, 1)
		_camera.register_ui_blocker(_ram_charge_button)

	# 3. Quality Tier (Low / Medium / High) + Debug FPS Toggle inside Pause / Settings modal
	var pause_vbox: Node = get_node_or_null("HudLayer/PauseMenuOverlay/PauseCenter/PauseCard/PauseVBox")
	if pause_vbox is VBoxContainer:
		var q_panel := _make_step1_badge_panel(Color("#C88A6B", 0.55))
		var q_row := HBoxContainer.new()
		q_row.add_theme_constant_override("separation", 8)
		q_panel.add_child(q_row)

		var q_lbl := Label.new()
		q_lbl.text = "Visual Quality:"
		q_lbl.add_theme_font_size_override("font_size", 14)
		q_lbl.add_theme_color_override("font_color", Color("#F4EFE6"))
		q_row.add_child(q_lbl)

		_quality_buttons.clear()
		for tier_key in ["low", "medium", "high"]:
			var q_btn: Button = _make_modal_action_button(tier_key.capitalize(), 86, 38)
			q_btn.toggle_mode = true
			var cap_tier: String = tier_key
			q_btn.pressed.connect(func() -> void:
				AudioManager.play_sfx("ui_click")
				SaveManager.set_quality_tier(cap_tier)
				_refresh_quality_settings_ui()
			)
			_quality_buttons[tier_key] = q_btn
			q_row.add_child(q_btn)

		var spacer := Control.new()
		spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		q_row.add_child(spacer)

		_fps_toggle_btn = _make_modal_action_button("FPS: ON", 104, 38)
		_fps_toggle_btn.toggle_mode = true
		_fps_toggle_btn.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui_click")
			SaveManager.set_show_debug_fps(not SaveManager.show_debug_fps)
			_refresh_quality_settings_ui()
		)
		q_row.add_child(_fps_toggle_btn)

		pause_vbox.add_child(q_panel)
		pause_vbox.move_child(q_panel, 2)
		_refresh_quality_settings_ui()

		var audio_panel := _make_step1_badge_panel(Color("#5CCCE8", 0.55))
		var audio_row := HBoxContainer.new()
		audio_row.add_theme_constant_override("separation", 14)
		audio_panel.add_child(audio_row)

		var saved_aud: Dictionary = SaveManager.get_audio_settings()
		var sliders_spec: Array = [
			{ "id": "master", "title": "Master", "val": float(saved_aud.get("master_volume", 1.0)) },
			{ "id": "sfx", "title": "SFX", "val": float(saved_aud.get("sfx_volume", 0.95)) },
			{ "id": "music", "title": "Music/Amb", "val": float(saved_aud.get("music_ambient_volume", 0.72)) },
		]
		for spec_raw in sliders_spec:
			var spec: Dictionary = spec_raw as Dictionary
			var sid: String = str(spec.get("id", "master"))
			var stitle: String = str(spec.get("title", "Vol"))
			var sval: float = clampf(float(spec.get("val", 1.0)), 0.0, 1.0)
			var col := VBoxContainer.new()
			col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			col.add_theme_constant_override("separation", 2)
			audio_row.add_child(col)

			var val_lbl := Label.new()
			val_lbl.text = "%s: %d%%" % [stitle, int(round(sval * 100.0))]
			val_lbl.add_theme_font_size_override("font_size", 12)
			val_lbl.add_theme_color_override("font_color", Color("#F4EFE6"))
			col.add_child(val_lbl)

			var sl := HSlider.new()
			sl.min_value = 0.0
			sl.max_value = 1.0
			sl.step = 0.05
			sl.value = sval
			sl.custom_minimum_size = Vector2(120, 22)
			sl.focus_mode = Control.FOCUS_NONE
			col.add_child(sl)
			if sid == "master":
				_audio_master_slider = sl
			elif sid == "sfx":
				_audio_sfx_slider = sl
			else:
				_audio_music_slider = sl

			var cap_id: String = sid
			var cap_title: String = stitle
			var cap_lbl: Label = val_lbl
			sl.value_changed.connect(func(new_val: float) -> void:
				var nv: float = clampf(new_val, 0.0, 1.0)
				cap_lbl.text = "%s: %d%%" % [cap_title, int(round(nv * 100.0))]
				if cap_id == "master":
					AudioManager.set_master_volume(nv)
				elif cap_id == "sfx":
					AudioManager.set_sfx_volume(nv)
				else:
					AudioManager.set_music_ambient_volume(nv)
				SaveManager.set_audio_settings(
					AudioManager.master_volume,
					AudioManager.sfx_volume,
					AudioManager.music_ambient_volume
				)
			)

		pause_vbox.add_child(audio_panel)
		pause_vbox.move_child(audio_panel, 3)


func _make_step1_badge_panel(border_col: Color) -> PanelContainer:
	var panel := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#141518", 0.90)
	sb.border_color = border_col
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 10.0
	sb.content_margin_right = 10.0
	sb.content_margin_top = 4.0
	sb.content_margin_bottom = 4.0
	panel.add_theme_stylebox_override("panel", sb)
	return panel


func _make_step1_action_button(label_text: String, min_w: int, min_h: int) -> Button:
	var btn := Button.new()
	btn.text = label_text
	btn.custom_minimum_size = Vector2(min_w, min_h)
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_size_override("font_size", 18)
	btn.add_theme_color_override("font_color", Color("#F4EFE6"))
	btn.add_theme_color_override("font_hover_color", Color("#F4EFE6"))
	btn.add_theme_color_override("font_pressed_color", Color("#141518"))
	btn.add_theme_color_override("font_disabled_color", Color("#F4EFE6", 0.48))

	var norm := StyleBoxFlat.new()
	norm.bg_color = Color("#181B20", 0.94)
	norm.border_color = Color("#C88A6B", 0.95)
	norm.set_border_width_all(2)
	norm.set_corner_radius_all(8)
	btn.add_theme_stylebox_override("normal", norm)

	var hov := norm.duplicate() as StyleBoxFlat
	hov.bg_color = Color("#28211E", 0.98)
	hov.border_color = Color("#F4EFE6", 0.95)
	btn.add_theme_stylebox_override("hover", hov)

	var prs := norm.duplicate() as StyleBoxFlat
	prs.bg_color = Color("#C88A6B", 1.0)
	prs.border_color = Color("#F4EFE6", 1.0)
	btn.add_theme_stylebox_override("pressed", prs)

	var dis := norm.duplicate() as StyleBoxFlat
	dis.bg_color = Color("#141518", 0.72)
	dis.border_color = Color("#C88A6B", 0.35)
	btn.add_theme_stylebox_override("disabled", dis)
	return btn


func _refresh_quality_settings_ui() -> void:
	for tier_key in _quality_buttons.keys():
		var btn: Variant = _quality_buttons[tier_key]
		if btn is Button and is_instance_valid(btn):
			(btn as Button).set_pressed_no_signal(str(tier_key) == SaveManager.quality_tier)
	if _fps_toggle_btn != null and is_instance_valid(_fps_toggle_btn):
		_fps_toggle_btn.set_pressed_no_signal(SaveManager.show_debug_fps)
		_fps_toggle_btn.text = "FPS: ON" if SaveManager.show_debug_fps else "FPS: OFF"
	if _fps_panel != null and is_instance_valid(_fps_panel):
		_fps_panel.visible = SaveManager.show_debug_fps


func _on_quality_changed(_tier: String, profile: Dictionary) -> void:
	_apply_quality_profile(profile)
	_refresh_quality_settings_ui()
	_show_status_alert("Visual Quality: %s (visual-only)" % str(profile.get("label", SaveManager.quality_tier.capitalize())))


func _apply_quality_profile(profile: Dictionary) -> void:
	_deck_redraw_interval = clampf(float(profile.get("deck_redraw_sec", 0.12)), 0.04, 0.4)
	_hud_tick_interval = clampf(float(profile.get("hud_tick_sec", 0.1)), 0.03, 0.3)
	if _combat_vfx != null and is_instance_valid(_combat_vfx):
		_combat_vfx.apply_quality_profile(profile)
	if _camera != null and is_instance_valid(_camera):
		_camera.shake_multiplier = clampf(float(profile.get("camera_shake_mult", 1.0)), 0.0, 1.5)
	var shadows_on: bool = bool(profile.get("shadows_enabled", true))
	if _titan_chassis != null and is_instance_valid(_titan_chassis):
		_titan_chassis.shadows_enabled = shadows_on
		_titan_chassis.queue_redraw()
	if _enemy_titan != null and is_instance_valid(_enemy_titan):
		_enemy_titan.shadows_enabled = shadows_on
		_enemy_titan.queue_redraw()


func _trigger_hit_stop(duration_sec: float) -> void:
	if duration_sec <= 0.0:
		return
	_hit_stop_timer = maxf(_hit_stop_timer, clampf(duration_sec, 0.02, 0.14))
	_apply_sim_speed()


func _trigger_slowmo(scale_val: float, duration_sec: float) -> void:
	if duration_sec <= 0.0:
		return
	_slowmo_scale = clampf(scale_val, 0.2, 0.8)
	_slowmo_timer = maxf(_slowmo_timer, clampf(duration_sec, 0.15, 1.0))
	_apply_sim_speed()


func _on_titan_footstep_landed(left_foot: Vector2, right_foot: Vector2) -> void:
	var hf_raw: Variant = _weapons_cfg.get("hit_feel", {})
	var hf: Dictionary = hf_raw if hf_raw is Dictionary else {}
	var dust_cnt: int = maxi(1, int(hf.get("footstep_dust_count", 4)))
	var step_shake: float = float(hf.get("footstep_shake", 2.2))
	if _combat_vfx != null and is_instance_valid(_combat_vfx):
		_combat_vfx.spawn_footstep_dust(left_foot, dust_cnt)
		_combat_vfx.spawn_footstep_dust(right_foot, dust_cnt)
	if _camera != null and is_instance_valid(_camera):
		_camera.add_shake(step_shake * (1.8 if _titan_chassis.is_ram_charging else 1.0))


func _on_titan_terrain_impact(world_pos: Vector2, kind: String, intensity: float) -> void:
	var vfx_cfg: Dictionary = TerrainPhysics.get_section("vfx")
	var col1 := Color("#6A4E38")
	var col2 := Color("#8E785F")
	var cols_raw: Variant = vfx_cfg.get("debris_colors", [])
	if cols_raw is Array and (cols_raw as Array).size() >= 2:
		var cols: Array = cols_raw as Array
		col1 = Color(str(cols[0]))
		col2 = Color(str(cols[1]))
	var vfx_ok: bool = _combat_vfx != null and is_instance_valid(_combat_vfx)
	var cam_ok: bool = _camera != null and is_instance_valid(_camera)
	match kind:
		"tree":
			if vfx_ok:
				_combat_vfx.spawn_debris_burst(world_pos, maxi(3, int(vfx_cfg.get("tree_crush_debris", 6))), col1, Color("#D8B88A"))
				_combat_vfx.spawn_debris_burst(world_pos + Vector2(0.0, -18.0), 3, Color("#334739"), Color("#25362B"))
			if cam_ok:
				_camera.add_shake(float(vfx_cfg.get("crush_shake", 2.5)))
		"bush":
			if vfx_ok:
				_combat_vfx.spawn_debris_burst(world_pos, 3, Color("#334739"), Color("#25362B"))
		"rock_break":
			if vfx_ok:
				_combat_vfx.spawn_debris_burst(world_pos, maxi(4, int(vfx_cfg.get("rock_break_debris", 14))), col2, Color("#F4EFE6"))
				_combat_vfx.spawn_banner_callout(world_pos + Vector2(0.0, -32.0), "ROCK SHATTERED! +ORE", Color("#C88A6B"))
			if cam_ok:
				_camera.add_shake(float(vfx_cfg.get("break_shake", 7.0)))
			AudioManager.play_sfx("breacher_blast")
		"rock_hit", "cliff_hit":
			if vfx_ok:
				_combat_vfx.spawn_debris_burst(world_pos, maxi(2, int(vfx_cfg.get("rock_hit_debris", 4))), col2, Color("#F4EFE6"))
			if cam_ok:
				_camera.add_shake(maxf(2.0, intensity * 0.5))
			AudioManager.play_sfx("anchor_slam")


func _on_titan_terrain_blocked(blocker_kind: String) -> void:
	_show_status_alert("Path blocked by %s — steer around or smash boulders with Ram / Stomp!" % blocker_kind.capitalize())


func _on_weapon_operator_changed(weapon_id: String, is_alive: bool) -> void:
	var w_name: String = "Main Cannon" if weapon_id == "main_cannon" else "Twin Harpoons"
	if is_alive:
		AudioManager.play_sfx("deposit_chime")
		_show_status_alert("Replacement gunner manned %s — weapon online!" % w_name)
	else:
		AudioManager.play_sfx("furnace_pulse")
		_show_status_alert("%s operator killed — weapon paused until replaced!" % w_name)


func _on_ram_charge_pressed() -> void:
	if _pause_overlay.visible or _battle_result_overlay.visible or _outpost_overlay.visible or _market_overlay.visible:
		return
	var ram_dir: Vector2 = Vector2.RIGHT
	if _enemy_titan != null and is_instance_valid(_enemy_titan):
		ram_dir = (_enemy_titan.global_position - _titan_chassis.global_position).normalized()
	else:
		var active_fort: EnemyFortress = _forest_ground.get_active_fortress()
		if active_fort != null and not active_fort.is_destroyed:
			ram_dir = (active_fort.global_position - _titan_chassis.global_position).normalized()
		elif _titan_chassis.is_marching:
			ram_dir = (_titan_chassis.target_position - _titan_chassis.position).normalized()

	if _titan_chassis.start_ram_charge(ram_dir):
		_destination_marker.hide_marker()
		_camera.add_shake(7.5)
		_combat_vfx.spawn_banner_callout(_titan_chassis.get_deck_center_world(), "RAM CHARGE!", Color("#E87A3E"))
		_show_status_alert("RAM CHARGE! Full steam ahead!")
	else:
		if _titan_chassis.anchor_state != TitanChassis.AnchorState.RAISED:
			_show_status_alert("Raise Anchor before launching Ram Charge!")
		elif _titan_chassis.is_grappled:
			_show_status_alert("Cannot Ram Charge while grappled — use Harpoon Yank!")
		elif _titan_chassis.get_ram_cooldown() > 0.0:
			_show_status_alert("Ram Charge cooling down (%.1fs)" % _titan_chassis.get_ram_cooldown())
		else:
			_show_status_alert("Need more Coal for Ram Charge!")


func _on_harpoon_yank_pressed() -> void:
	if _pause_overlay.visible or _battle_result_overlay.visible or _outpost_overlay.visible or _market_overlay.visible:
		return
	if _enemy_titan == null or not is_instance_valid(_enemy_titan) or not _harpoon_bridge.is_bridge_ready():
		return
	if not _titan_chassis.is_harpoon_manned():
		_show_status_alert("Harpoon Yank unavailable — operator killed, replacing crew!")
		return
	if _harpoon_yank_cooldown > 0.0:
		return

	var hy_raw: Variant = _weapons_cfg.get("harpoon_yank", {})
	var hy_cfg: Dictionary = hy_raw if hy_raw is Dictionary else {}
	var coal_cost: float = float(hy_cfg.get("coal_cost", 7.0))
	if _titan_chassis.coal < coal_cost:
		_show_status_alert("Need %.0f Coal for Harpoon Yank!" % coal_cost)
		return

	_titan_chassis.coal = maxf(0.0, _titan_chassis.coal - coal_cost)
	_titan_chassis.coal_changed.emit(_titan_chassis.coal, _titan_chassis.max_coal)
	_harpoon_yank_cooldown = maxf(3.0, float(hy_cfg.get("cooldown_sec", 8.5)))

	var pull_dir: Vector2 = (_titan_chassis.global_position - _enemy_titan.global_position).normalized()
	var pull_px: float = float(hy_cfg.get("pull_distance_px", 210.0))
	var stun_sec: float = float(hy_cfg.get("stun_duration_sec", 2.2))
	var yank_dmg: int = maxi(25, int(round(float(hy_cfg.get("hull_damage", 92)) * (1.0 + _kill_streak_dmg_bonus))))

	_enemy_titan.apply_yank_jolt(pull_dir * pull_px, stun_sec)
	# Immediately enforce solid collision so Harpoon Yank never causes overlap!
	_titan_chassis.resolve_titan_collision(_enemy_titan)
	_enemy_titan.take_furnace_damage(yank_dmg)

	for eu in _enemy_units:
		if is_instance_valid(eu) and not eu.is_dead:
			eu.apply_stun(stun_sec * 0.75)

	var mid_pt: Vector2 = _titan_chassis.global_position.lerp(_enemy_titan.global_position, 0.55)
	_combat_vfx.spawn_grapple_pull(_titan_chassis.get_harpoon_mount_world_pos(), _enemy_titan.get_deck_center_world(), Color("#5CCCE8"))
	_combat_vfx.spawn_damage_tick(_enemy_titan.get_furnace_world_pos(), yank_dmg, Color("#5CCCE8"), true)
	_combat_vfx.spawn_banner_callout(mid_pt, "HARPOON YANK!", Color("#5CCCE8"))
	_combat_vfx.spawn_debris_burst(mid_pt, int(hy_cfg.get("sparks_count", 12)), Color("#5CCCE8"), Color("#F4EFE6"))
	_camera.add_shake(float(hy_cfg.get("shake_intensity", 13.5)))
	_trigger_hit_stop(float(hy_cfg.get("hit_stop_sec", 0.065)))
	AudioManager.play_sfx("harpoon_lock")
	_show_status_alert("HARPOON YANK! %d hull damage & enemy stunned %.1fs!" % [yank_dmg, stun_sec])


func _update_step1_combat_buttons() -> void:
	if _ram_charge_button != null and is_instance_valid(_ram_charge_button):
		var ram_raw: Variant = _weapons_cfg.get("ram_charge", {})
		var ram_cfg: Dictionary = ram_raw if ram_raw is Dictionary else {}
		var r_cost: int = int(round(float(ram_cfg.get("coal_cost", 12.0))))
		var r_cd: float = _titan_chassis.get_ram_cooldown()
		if _titan_chassis.is_ram_charging:
			_ram_charge_button.text = "RAMMING!"
			_ram_charge_button.disabled = true
		elif r_cd > 0.05:
			_ram_charge_button.text = "Ram Charge (%.0fs)" % ceilf(r_cd)
			_ram_charge_button.disabled = true
		else:
			_ram_charge_button.text = "Ram Charge (%dC)" % r_cost
			_ram_charge_button.disabled = not _titan_chassis.can_start_ram_charge()

	if _harpoon_yank_button != null and is_instance_valid(_harpoon_yank_button):
		var locked_on: bool = (_enemy_titan != null and is_instance_valid(_enemy_titan) and _harpoon_bridge.is_bridge_ready())
		_harpoon_yank_button.visible = locked_on
		if locked_on:
			if not _titan_chassis.is_harpoon_manned():
				_harpoon_yank_button.text = "Yank: NO CREW (%.0fs)" % ceilf(_titan_chassis.harpoon_op_replace_timer)
				_harpoon_yank_button.disabled = true
			elif _harpoon_yank_cooldown > 0.05:
				_harpoon_yank_button.text = "Harpoon Yank (%.0fs)" % ceilf(_harpoon_yank_cooldown)
				_harpoon_yank_button.disabled = true
			else:
				var hy_raw: Variant = _weapons_cfg.get("harpoon_yank", {})
				var hy_cfg: Dictionary = hy_raw if hy_raw is Dictionary else {}
				var y_cost: int = int(round(float(hy_cfg.get("coal_cost", 7.0))))
				_harpoon_yank_button.text = "Harpoon Yank (%dC)" % y_cost
				_harpoon_yank_button.disabled = (_titan_chassis.coal < float(y_cost))


func _on_enemy_unit_slain(death_pos: Vector2) -> void:
	var hf_raw: Variant = _weapons_cfg.get("hit_feel", {})
	var hf: Dictionary = hf_raw if hf_raw is Dictionary else {}
	var window_sec: float = maxf(2.0, float(hf.get("kill_streak_window_sec", 8.0)))

	_kill_streak_count += 1
	_kill_streak_timer = window_sec
	if _active_game_mode == "survival":
		var surv_raw: Variant = _game_modes_cfg.get("survival", {})
		var surv_cfg: Dictionary = surv_raw if surv_raw is Dictionary else {}
		_survival_kills += 1
		_survival_score += int(surv_cfg.get("score_per_kill", 25))
		_update_mode_badge()
	if _combat_vfx != null and is_instance_valid(_combat_vfx):
		_combat_vfx.spawn_debris_burst(death_pos, 6, Color("#C95A5A"), Color("#C88A6B"))

	var tiers_raw: Variant = hf.get("kill_streak_tiers", [])
	var matched_tier: Dictionary = {}
	if tiers_raw is Array:
		for item in tiers_raw as Array:
			if item is Dictionary and _kill_streak_count >= int((item as Dictionary).get("kills", 99)):
				matched_tier = item as Dictionary

	if not matched_tier.is_empty():
		_kill_streak_dmg_bonus = float(matched_tier.get("dmg_bonus", 0.10))
		var morale_b: float = float(matched_tier.get("morale_bonus", 2.0))
		var coal_b: float = float(matched_tier.get("coal_bonus", 3.0))
		var lbl: String = str(matched_tier.get("label", "%dx STREAK" % _kill_streak_count))
		_titan_chassis.morale = minf(_titan_chassis.max_morale, _titan_chassis.morale + morale_b)
		_titan_chassis.coal = minf(_titan_chassis.max_coal, _titan_chassis.coal + coal_b)
		_titan_chassis.coal_changed.emit(_titan_chassis.coal, _titan_chassis.max_coal)
		if _streak_panel != null and is_instance_valid(_streak_panel) and _streak_label != null and is_instance_valid(_streak_label):
			_streak_panel.visible = true
			_streak_label.text = "%dx %s" % [_kill_streak_count, lbl]
		if _kill_streak_count == int(matched_tier.get("kills", 0)):
			_combat_vfx.spawn_banner_callout(death_pos, lbl, Color("#C88A6B"))
			AudioManager.play_sfx("deposit_chime")

	# Promote veteran soldiers with >= promote_kills_required kills into Named Heroes!
	var hero_raw: Variant = _units_master_cfg.get("named_heroes", {})
	var hero_cfg: Dictionary = hero_raw if hero_raw is Dictionary else {}
	var req_kills: int = maxi(2, int(hero_cfg.get("promote_kills_required", 4)))
	var name_pool_raw: Variant = hero_cfg.get("name_pool", ["Vane", "Korr", "Mira", "Dax"])
	var trait_pool_raw: Variant = hero_cfg.get("trait_pool", ["iron_nerve", "deadeye", "siege_master"])
	var name_pool: Array = name_pool_raw if name_pool_raw is Array else ["Vane"]
	var trait_pool: Array = trait_pool_raw if trait_pool_raw is Array else ["iron_nerve"]

	for pu in _player_units:
		if is_instance_valid(pu) and not pu.is_dead and not pu.is_hero and pu.kill_count >= req_kills:
			pu.is_hero = true
			pu.hero_level = 2
			pu.hero_name = str(name_pool[_named_heroes.size() % maxi(1, name_pool.size())])
			pu.hero_trait = str(trait_pool[_named_heroes.size() % maxi(1, trait_pool.size())])
			_named_heroes.append({
				"name": pu.hero_name,
				"unit_type": pu.unit_type,
				"trait": pu.hero_trait,
				"level": pu.hero_level,
				"kills": pu.kill_count,
			})
			_combat_vfx.spawn_banner_callout(pu.global_position, "HERO: %s!" % pu.hero_name.to_upper(), Color("#F4EFE6"))
			_show_status_alert("Hero Promoted: %s (%s) joins your permanent campaign roster!" % [pu.hero_name, pu.hero_trait])


func _serialize_campaign_carryover() -> Dictionary:
	var soldiers_arr: Array = []
	for pu in _player_units:
		if is_instance_valid(pu) and not pu.is_dead:
			soldiers_arr.append({
				"unit_type": pu.unit_type,
				"current_hp": pu.current_hp,
				"max_hp": pu.max_hp,
				"kill_count": pu.kill_count,
				"is_hero": pu.is_hero,
				"hero_name": pu.hero_name,
				"hero_trait": pu.hero_trait,
				"hero_level": pu.hero_level,
			})
	var bp_arr: Array = []
	for bk in _unlocked_blueprints.keys():
		bp_arr.append(str(bk))
	return {
		"save_version": SaveManager.save_version,
		"source_mission_id": _active_mission_id,
		"titan": _titan_chassis.serialize_state(),
		"soldiers": soldiers_arr,
		"heroes": _named_heroes.duplicate(true),
		"upgrades": {
			"blueprints": bp_arr,
			"furnace_tier": _titan_chassis.furnace_tier,
			"titan_tier": _titan_chassis.titan_tier,
			"unlocked_floors": _titan_chassis.unlocked_floors,
			"story_flags": _chosen_story_flags.keys(),
		},
	}


func _restore_carried_soldiers(soldiers_arr: Array) -> void:
	for s_raw in soldiers_arr:
		if not (s_raw is Dictionary):
			continue
		var s: Dictionary = s_raw as Dictionary
		var u_type: String = str(s.get("unit_type", "vanguard"))
		_spawn_player_unit_free(u_type)
		if not _player_units.is_empty():
			var unit: CombatUnit = _player_units[_player_units.size() - 1]
			if is_instance_valid(unit):
				unit.max_hp = maxi(unit.max_hp, int(s.get("max_hp", unit.max_hp)))
				unit.current_hp = unit.max_hp
				unit.kill_count = maxi(0, int(s.get("kill_count", 0)))
				unit.is_hero = bool(s.get("is_hero", false))
				unit.hero_name = str(s.get("hero_name", ""))
				unit.hero_trait = str(s.get("hero_trait", ""))
				unit.hero_level = maxi(1, int(s.get("hero_level", 1)))
				unit.queue_redraw()


# ============================================================================
# STEP 2 (leviathan2.md): Living World Rules, Physical Destruction,
# Auto-Defense Turret Controls & Stronghold-Style Enemy Lords
# ============================================================================

func _setup_step2_living_world() -> void:
	# 1. Compact Step 2 utility buttons in BottomRightHud (Roam Gather, Supply Post, Repair Parts)
	var bottom_right_hud: Node = get_node_or_null("HudLayer/SafeAreaMargin/BottomRightHud")
	if bottom_right_hud is VBoxContainer:
		var step2_row := HBoxContainer.new()
		step2_row.name = "Step2LivingWorldRow"
		step2_row.size_flags_horizontal = Control.SIZE_SHRINK_END
		step2_row.add_theme_constant_override("separation", 6)

		_roam_workers_button = _make_step1_action_button("Roam Gather", 122, 42)
		_roam_workers_button.add_theme_font_size_override("font_size", 13)
		_roam_workers_button.toggle_mode = true
		_roam_workers_button.pressed.connect(_on_roam_workers_pressed)
		step2_row.add_child(_roam_workers_button)
		_camera.register_ui_blocker(_roam_workers_button)

		var sp_raw: Variant = _structures_master_cfg.get("supply_post", {})
		var sp_cfg: Dictionary = sp_raw if sp_raw is Dictionary else {}
		var sp_l: int = int(sp_cfg.get("lumber_cost", 16))
		var sp_p: int = int(sp_cfg.get("planks_cost", 2))
		_supply_post_button = _make_step1_action_button("Post (%dL/%dP)" % [sp_l, sp_p], 118, 42)
		_supply_post_button.add_theme_font_size_override("font_size", 13)
		_supply_post_button.toggle_mode = true
		_supply_post_button.pressed.connect(_on_supply_post_pressed)
		step2_row.add_child(_supply_post_button)
		_camera.register_ui_blocker(_supply_post_button)

		bottom_right_hud.add_child(step2_row)
		bottom_right_hud.move_child(step2_row, 0)

		_repair_parts_button = _make_step1_action_button("Repair Hull", 246, 40)
		_repair_parts_button.add_theme_font_size_override("font_size", 14)
		_repair_parts_button.visible = false
		_repair_parts_button.pressed.connect(_on_repair_parts_pressed)
		bottom_right_hud.add_child(_repair_parts_button)
		bottom_right_hud.move_child(_repair_parts_button, 0)
		_camera.register_ui_blocker(_repair_parts_button)

	# 2. Compact non-blocking Auto-Defense Turret Control Pill (Priority, Upgrade, Repair + visible range ring)
	var hud_root: Node = get_node_or_null("HudLayer/SafeAreaMargin")
	if hud_root is Control:
		_turret_pill_panel = _make_step1_badge_panel(Color("#C88A6B", 0.95))
		_turret_pill_panel.name = "TurretControlPill"
		_turret_pill_panel.visible = false
		_turret_pill_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_turret_pill_panel.size_flags_vertical = Control.SIZE_SHRINK_END

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		_turret_pill_panel.add_child(row)

		_turret_pill_title = Label.new()
		_turret_pill_title.text = "Turret Lv 1"
		_turret_pill_title.add_theme_font_size_override("font_size", 13)
		_turret_pill_title.add_theme_color_override("font_color", Color("#F4EFE6"))
		row.add_child(_turret_pill_title)

		_turret_prio_btn = _make_modal_action_button("Prio: NEAREST", 138, 34)
		_turret_prio_btn.pressed.connect(func() -> void:
			if _selected_turret_bldg != null and is_instance_valid(_selected_turret_bldg):
				AudioManager.play_sfx("ui_click")
				var next_p: String = _selected_turret_bldg.cycle_target_priority()
				_refresh_turret_control_pill()
				_show_status_alert("%s targeting: %s first!" % [_selected_turret_bldg.display_name, next_p.to_upper()])
		)
		row.add_child(_turret_prio_btn)

		_turret_upgrade_btn = _make_modal_action_button("Upgrade", 112, 34)
		_turret_upgrade_btn.pressed.connect(func() -> void:
			if _selected_turret_bldg != null and is_instance_valid(_selected_turret_bldg):
				var res: Dictionary = _titan_chassis.upgrade_deck_building(_selected_turret_bldg)
				if bool(res.get("ok", false)):
					_show_status_alert("%s upgraded to Lv %d!" % [str(res.get("name", "Turret")), int(res.get("level", 2))])
					_refresh_turret_control_pill()
				else:
					_show_status_alert(str(res.get("reason", "Cannot upgrade")))
		)
		row.add_child(_turret_upgrade_btn)

		_turret_repair_btn = _make_modal_action_button("Repair", 84, 34)
		_turret_repair_btn.pressed.connect(func() -> void:
			if _selected_turret_bldg != null and is_instance_valid(_selected_turret_bldg):
				var res: Dictionary = _titan_chassis.repair_deck_building(_selected_turret_bldg, _is_free_repair_mission())
				if bool(res.get("ok", false)):
					_show_status_alert("Repaired %s!" % str(res.get("name", "Turret")))
					_refresh_turret_control_pill()
				else:
					_show_status_alert(str(res.get("reason", "Cannot repair")))
		)
		row.add_child(_turret_repair_btn)

		var close_btn: Button = _make_modal_action_button("X", 34, 34)
		close_btn.pressed.connect(_close_turret_control_pill)
		row.add_child(close_btn)

		var pill_anchor := CenterContainer.new()
		pill_anchor.name = "TurretControlAnchor"
		pill_anchor.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pill_anchor.set_anchors_preset(Control.PRESET_TOP_WIDE)
		pill_anchor.offset_top = 86.0
		pill_anchor.add_child(_turret_pill_panel)
		hud_root.add_child(pill_anchor)
		_camera.register_ui_blocker(_turret_pill_panel)

	# Bind EnemyLordController for the initial sector if not already bound
	var init_fort: EnemyFortress = _forest_ground.get_active_fortress()
	if _enemy_lord == null and init_fort != null:
		_bind_sector_enemy_lord(init_fort)
	_update_step2_hud_buttons()


func _is_free_repair_mission() -> bool:
	if _sandbox_mode:
		return true
	var st: Dictionary = _get_current_difficulty_stage()
	return bool(st.get("free_repairs", _campaign_mission_index <= 3))


func _get_worker_dropoff_world(worker_pos: Vector2) -> Vector2:
	var best_pos: Vector2 = _titan_chassis.to_global(_titan_chassis._get_ramp_foot_local())
	var best_d2: float = worker_pos.distance_squared_to(best_pos)
	for sp in _supply_posts:
		if is_instance_valid(sp) and not sp.is_destroyed:
			var d2: float = worker_pos.distance_squared_to(sp.global_position)
			if d2 < best_d2:
				best_d2 = d2
				best_pos = sp.global_position
	return best_pos


func _is_point_under_any_titan(world_pos: Vector2) -> bool:
	if _titan_chassis != null and is_instance_valid(_titan_chassis) and _titan_chassis.is_world_point_under_hull(world_pos):
		return true
	if _enemy_titan != null and is_instance_valid(_enemy_titan) and _enemy_titan.is_world_point_under_hull(world_pos):
		return true
	return false


func _bind_sector_enemy_lord(fort: EnemyFortress) -> void:
	if _enemy_lord != null and is_instance_valid(_enemy_lord):
		_enemy_lord._clear_workers()
		_enemy_lord.queue_free()
		_enemy_lord = null
	if fort == null or not is_instance_valid(fort):
		return
	_enemy_lord = EnemyLordController.new()
	_ysort_layer.add_child(_enemy_lord)
	var diff_mult: float = 1.0 + float(_chapter_index) * 0.25 + float(maxi(0, _expedition_day - 1)) * 0.08
	_enemy_lord.setup_for_sector(_forest_ground.current_sector_index, fort.global_position, _ysort_layer, diff_mult)
	_enemy_lord.is_defeated = fort.is_destroyed
	_enemy_lord.wave_ready.connect(_on_lord_wave_ready)
	_enemy_lord.structure_built.connect(_on_lord_structure_built)
	_enemy_lord.enemy_worker_killed.connect(_on_lord_enemy_worker_killed)


func _on_lord_wave_ready(lord: EnemyLordController, wave_units: Array[String], rally_world: Vector2) -> void:
	var fort: EnemyFortress = _forest_ground.get_active_fortress()
	if fort == null or fort.is_destroyed:
		return
	for i in range(wave_units.size()):
		var u_type: String = wave_units[i]
		_spawn_fortress_garrison_unit(fort, u_type, i, true)
		if not _enemy_units.is_empty():
			var spawned: CombatUnit = _enemy_units[_enemy_units.size() - 1]
			if is_instance_valid(spawned):
				spawned.global_position = rally_world + Vector2(randf_range(-48.0, 48.0), randf_range(-28.0, 28.0))
	AudioManager.play_sfx("harpoon_launch")
	_show_status_alert("LYRA ALERT: %s launched an organized %d-unit warband!" % [lord.lord_name, wave_units.size()])
	_radar_minimap.refresh_now()


func _on_lord_structure_built(lord: EnemyLordController, structure_name: String) -> void:
	_show_status_alert("%s constructed a %s — raid their camp to weaken their economy!" % [lord.lord_name, structure_name])


func _on_lord_enemy_worker_killed(world_pos: Vector2) -> void:
	var wc_raw: Variant = _structures_master_cfg.get("worker_combat", {})
	var wc: Dictionary = wc_raw if wc_raw is Dictionary else {}
	var l_gain: int = maxi(1, int(wc.get("enemy_worker_kill_lumber", 6)))
	var c_gain: float = maxf(1.0, float(wc.get("enemy_worker_kill_coal", 4.0)))
	_titan_chassis.award_salvage(c_gain, l_gain, 0)
	_combat_vfx.spawn_banner_callout(world_pos, "+%dL +%dC RAID!" % [l_gain, int(c_gain)], Color("#C88A6B"))
	_show_status_alert("Raided enemy worker! Salvaged +%d Lumber & +%d Coal." % [l_gain, int(c_gain)])
	_radar_minimap.refresh_now()


func _on_player_worker_killed(world_pos: Vector2) -> void:
	_combat_vfx.spawn_debris_burst(world_pos, 6, Color("#C95A5A"), Color("#F4EFE6"))
	_combat_vfx.spawn_banner_callout(world_pos, "WORKER LOST!", Color("#C95A5A"))
	_show_status_alert("ALERT: Enemy raiders killed a roaming Worker! Escort workers with squads.")


func _tick_step2_living_world(delta: float) -> void:
	# 1. Tick Stronghold-style Enemy Lord economy & roaming enemy workers
	var active_fort: EnemyFortress = _forest_ground.get_active_fortress()
	if _enemy_lord != null and is_instance_valid(_enemy_lord):
		if active_fort != null and active_fort.is_destroyed:
			_enemy_lord.is_defeated = true
		_enemy_lord.tick_lord(delta, _forest_ground, _ysort_layer, Callable(self, "_is_point_under_any_titan"))

	# 2. Section 7: Shadow tint + bright rim outline whenever workers or soldiers walk underneath a Titan hull
	var active_p_workers: Array[DeckWorker] = _titan_chassis.get_active_workers()
	for pw in active_p_workers:
		pw.set_under_titan_hull(_is_point_under_any_titan(pw.global_position))
	for pu in _player_units:
		if is_instance_valid(pu) and not pu.is_dead:
			pu.set_under_titan_hull(_is_point_under_any_titan(pu.global_position))
	for eu in _enemy_units:
		if is_instance_valid(eu) and not eu.is_dead:
			eu.set_under_titan_hull(_is_point_under_any_titan(eu.global_position))

	# 3. Living-world worker & camp raids (0.5s combat cadence so 60 FPS stays rock solid)
	_worker_combat_tick -= delta
	if _worker_combat_tick > 0.0:
		return
	_worker_combat_tick = 0.50

	# Enemies attack roaming player workers & forward Supply Posts
	for eu in _enemy_units:
		if not is_instance_valid(eu) or eu.is_dead:
			continue
		var hit_something: bool = false
		for pw in active_p_workers:
			if is_instance_valid(pw) and not pw.is_dead and eu.global_position.distance_to(pw.global_position) <= maxf(eu.attack_range, 92.0):
				var dmg: int = maxi(8, int(round(float(eu.attack_damage) * 0.65)))
				pw.take_damage(dmg, _combat_vfx)
				_combat_vfx.spawn_melee_slash(eu.global_position, pw.global_position, Color("#C95A5A"))
				hit_something = true
				break
		if hit_something:
			continue
		for sp in _supply_posts:
			if is_instance_valid(sp) and not sp.is_destroyed and eu.global_position.distance_to(sp.global_position) <= maxf(eu.attack_range, 110.0):
				var dmg: int = maxi(10, int(round(float(eu.attack_damage) * 0.75)))
				sp.take_damage(dmg, _combat_vfx)
				_combat_vfx.spawn_melee_slash(eu.global_position, sp.global_position, Color("#C95A5A"))
				break

	# Player squads on land raid roaming Enemy Workers & Enemy Lord camp structures!
	if _enemy_lord != null and is_instance_valid(_enemy_lord) and not _enemy_lord.is_defeated:
		for pu in _player_units:
			if not is_instance_valid(pu) or pu.is_dead:
				continue
			var reach: float = maxf(pu.attack_range, 105.0)
			var ew: EnemyWorker = _enemy_lord.find_nearest_enemy_worker(pu.global_position, reach)
			if ew != null:
				var dmg: int = maxi(12, int(round(float(pu.attack_damage) * (1.0 + _kill_streak_dmg_bonus))))
				ew.take_damage(dmg, _combat_vfx)
				if pu.attack_range > 85.0:
					_combat_vfx.spawn_tracer(pu.global_position + Vector2(0.0, -14.0), ew.global_position + Vector2(0.0, -10.0), Color("#F4EFE6"))
				else:
					_combat_vfx.spawn_melee_slash(pu.global_position, ew.global_position, Color("#F4EFE6"))
				continue
			var wrecked_id: String = _enemy_lord.damage_nearest_camp_structure(pu.global_position, reach + 32.0, maxi(10, pu.attack_damage), _combat_vfx)
			if not wrecked_id.is_empty():
				_combat_vfx.spawn_banner_callout(pu.global_position, "CAMP RAIDED!", Color("#C88A6B"))
				_show_status_alert("Squad destroyed %s's %s — enemy economy crippled!" % [_enemy_lord.lord_name, wrecked_id.capitalize()])


func _update_step2_hud_buttons() -> void:
	if _roam_workers_button != null and is_instance_valid(_roam_workers_button):
		var active: bool = _titan_chassis.roaming_workers_active
		_roam_workers_button.set_pressed_no_signal(active)
		_roam_workers_button.text = "Recall Roam" if active else "Roam Gather"

	if _supply_post_button != null and is_instance_valid(_supply_post_button):
		_supply_post_button.set_pressed_no_signal(_supply_post_place_mode)
		if _supply_post_place_mode:
			_supply_post_button.text = "Tap Ground..."
		else:
			var sp_raw: Variant = _structures_master_cfg.get("supply_post", {})
			var sp_cfg: Dictionary = sp_raw if sp_raw is Dictionary else {}
			_supply_post_button.text = "Post (%dL/%dP)" % [int(sp_cfg.get("lumber_cost", 16)), int(sp_cfg.get("planks_cost", 2))]

	if _repair_parts_button != null and is_instance_valid(_repair_parts_button):
		var needs_rep: bool = _titan_chassis.has_damaged_parts_or_buildings()
		_repair_parts_button.visible = needs_rep
		if needs_rep:
			if _is_free_repair_mission():
				_repair_parts_button.text = "Repair Hull & Deck (FREE)"
			else:
				var tp_raw: Variant = _structures_master_cfg.get("titan_parts", {})
				var tp: Dictionary = tp_raw if tp_raw is Dictionary else {}
				_repair_parts_button.text = "Repair Hull (%dL/%dS)" % [int(tp.get("repair_pulse_lumber", 6)), int(tp.get("repair_pulse_steel", 2))]

	if _turret_pill_panel != null and is_instance_valid(_turret_pill_panel) and _turret_pill_panel.visible:
		if _selected_turret_bldg == null or not is_instance_valid(_selected_turret_bldg):
			_close_turret_control_pill()
		else:
			_refresh_turret_control_pill()


func _on_roam_workers_pressed() -> void:
	if _pause_overlay.visible or _battle_result_overlay.visible or _sector_gateway_overlay.visible:
		return
	var now_roaming: bool = _titan_chassis.toggle_roaming_workers()
	if now_roaming:
		_show_status_alert("Workers dispatched to gather across the whole map! Build Supply Posts or escort them.")
	else:
		_show_status_alert("Recalling roaming Workers back to Titan deck.")
	_update_step2_hud_buttons()


func _on_supply_post_pressed() -> void:
	if _pause_overlay.visible or _battle_result_overlay.visible or _sector_gateway_overlay.visible:
		return
	AudioManager.play_sfx("ui_click")
	_supply_post_place_mode = not _supply_post_place_mode
	if _supply_post_place_mode:
		_clear_build_selection()
		_rally_order_mode = false
		_rally_order_button.set_pressed_no_signal(false)
		_rally_order_button.text = "Rally Order"
		_show_status_alert("Tap open terrain to build a forward Supply Post (shortens worker trips)!")
	_update_step2_hud_buttons()


func _try_place_supply_post_at(world_pos: Vector2) -> void:
	var sp_raw: Variant = _structures_master_cfg.get("supply_post", {})
	var sp_cfg: Dictionary = sp_raw if sp_raw is Dictionary else {}
	var l_cost: int = maxi(0, int(sp_cfg.get("lumber_cost", 16)))
	var p_cost: int = maxi(0, int(sp_cfg.get("planks_cost", 2)))
	var hp_val: int = maxi(80, int(sp_cfg.get("max_hp", 180)))
	if not _titan_chassis.can_afford(l_cost, p_cost):
		_show_status_alert("Need %d Lumber & %d Planks to build a Supply Post!" % [l_cost, p_cost])
		return
	_titan_chassis.spend_resources(l_cost, p_cost)
	var post := SupplyPost.new()
	_ysort_layer.add_child(post)
	post.setup(world_pos, hp_val)
	_supply_posts.append(post)
	_supply_post_place_mode = false
	AudioManager.play_storage_sfx("planks")
	_combat_vfx.spawn_banner_callout(world_pos, "SUPPLY POST!", Color("#C88A6B"))
	_show_status_alert("Supply Post built! Roaming workers now drop off loads at the nearest depot.")
	_radar_minimap.refresh_now()
	_update_step2_hud_buttons()


func _on_repair_parts_pressed() -> void:
	if _pause_overlay.visible or _battle_result_overlay.visible or _sector_gateway_overlay.visible:
		return
	var res: Dictionary = _titan_chassis.repair_titan_parts(_is_free_repair_mission())
	if bool(res.get("ok", false)):
		var cost_tag: String = "FREE" if bool(res.get("free", false)) else "-%dL -%dS" % [int(res.get("lumber_cost", 0)), int(res.get("steel_cost", 0))]
		_combat_vfx.spawn_banner_callout(_titan_chassis.global_position, "HULL REPAIRED!", Color("#F4EFE6"))
		_show_status_alert("Repaired Titan legs, boilers & deck structures (%s)!" % cost_tag)
	else:
		_show_status_alert(str(res.get("reason", "Cannot repair")))
	_update_step2_hud_buttons()


func _select_turret_for_control(bldg: DeckBuilding) -> void:
	if _selected_turret_bldg != null and is_instance_valid(_selected_turret_bldg):
		_selected_turret_bldg.show_range_circle = false
		_selected_turret_bldg.queue_redraw()
	_selected_turret_bldg = bldg
	if _selected_turret_bldg != null and is_instance_valid(_selected_turret_bldg):
		_selected_turret_bldg.show_range_circle = true
		_selected_turret_bldg.queue_redraw()
		if _turret_pill_panel != null and is_instance_valid(_turret_pill_panel):
			_turret_pill_panel.visible = true
		_refresh_turret_control_pill()


func _close_turret_control_pill() -> void:
	if _selected_turret_bldg != null and is_instance_valid(_selected_turret_bldg):
		_selected_turret_bldg.show_range_circle = false
		_selected_turret_bldg.queue_redraw()
	_selected_turret_bldg = null
	if _turret_pill_panel != null and is_instance_valid(_turret_pill_panel):
		_turret_pill_panel.visible = false


func _refresh_turret_control_pill() -> void:
	if _selected_turret_bldg == null or not is_instance_valid(_selected_turret_bldg):
		return
	var crew_tag: String = " • CREW +25%" if _selected_turret_bldg.crew_stationed else ""
	var ammo_tag: String = " • NO AMMO" if _selected_turret_bldg.no_ammo_flag else ""
	if _turret_pill_title != null:
		_turret_pill_title.text = "%s Lv%d%s%s" % [_selected_turret_bldg.display_name, _selected_turret_bldg.upgrade_level, crew_tag, ammo_tag]
	if _turret_prio_btn != null:
		_turret_prio_btn.text = "Prio: %s" % _selected_turret_bldg.target_priority.to_upper()
	if _turret_upgrade_btn != null:
		if _selected_turret_bldg.upgrade_level >= 3:
			_turret_upgrade_btn.text = "MAX Lv3"
			_turret_upgrade_btn.disabled = true
		else:
			var next_lv: int = _selected_turret_bldg.upgrade_level + 1
			_turret_upgrade_btn.text = "Upgr Lv%d" % next_lv
			_turret_upgrade_btn.disabled = false
	if _turret_repair_btn != null:
		var dmgd: bool = _selected_turret_bldg.current_hp < _selected_turret_bldg.max_hp or _selected_turret_bldg.is_disabled
		_turret_repair_btn.visible = dmgd


func _clear_supply_posts() -> void:
	for sp in _supply_posts:
		if is_instance_valid(sp):
			sp.queue_free()
	_supply_posts.clear()


func _serialize_supply_posts() -> Array:
	var out: Array = []
	for sp in _supply_posts:
		if is_instance_valid(sp) and not sp.is_destroyed:
			out.append(sp.serialize_state())
	return out


func _restore_living_world_state(lw_raw: Variant) -> void:
	_clear_supply_posts()
	if not (lw_raw is Dictionary):
		return
	var lw: Dictionary = lw_raw as Dictionary
	var sp_raw: Variant = lw.get("supply_posts", [])
	if sp_raw is Array:
		for item in sp_raw as Array:
			if item is Dictionary:
				var d: Dictionary = item as Dictionary
				var p_raw: Variant = d.get("position", [0.0, 0.0])
				if p_raw is Array and (p_raw as Array).size() >= 2:
					var pa: Array = p_raw as Array
					var post := SupplyPost.new()
					_ysort_layer.add_child(post)
					post.setup(Vector2(float(pa[0]), float(pa[1])), maxi(80, int(d.get("max_hp", 180))))
					post.current_hp = clampi(int(d.get("current_hp", post.max_hp)), 0, post.max_hp)
					post.is_destroyed = bool(d.get("is_destroyed", false))
					post.queue_redraw()
					_supply_posts.append(post)

	var lord_raw: Variant = lw.get("enemy_lord", {})
	if lord_raw is Dictionary and not (lord_raw as Dictionary).is_empty():
		if _enemy_lord != null and is_instance_valid(_enemy_lord):
			_enemy_lord.restore_state(lord_raw as Dictionary)


# ============================================================================
# STEP 3 (leviathan2.md): Siege Engines, 4 Titan Archetypes, Sky-Drifter Gliders,
# 6-Tab Categorized Build Drawer, Stomp & Shake & Heart Surge Overdrive
# ============================================================================

func _setup_step3_sieges_and_drawer() -> void:
	# 1. Create Y-sorted SiegeAssaultManager for all 6 Section 6.2 boarding engines + Sky-Drifter gliders
	_siege_assault_mgr = SiegeAssaultManager.new()
	_siege_assault_mgr.name = "SiegeAssaultManager"
	_siege_assault_mgr.z_index = 18
	_ysort_layer.add_child(_siege_assault_mgr)
	_siege_assault_mgr.configure(_enemies_master_cfg, _units_master_cfg)
	_siege_assault_mgr.enemy_boarder_spawn_requested.connect(_on_siege_boarder_spawn)
	_siege_assault_mgr.player_sky_drifter_landed.connect(_on_player_sky_drifter_landed)
	_siege_assault_mgr.status_alert_requested.connect(_show_status_alert)

	# 2. Add compact Stomp & Shake + Heart Surge quick-action strip in BottomRightHud
	var bottom_right_hud: Node = get_node_or_null("HudLayer/SafeAreaMargin/BottomRightHud")
	if bottom_right_hud is VBoxContainer:
		var act_row := HBoxContainer.new()
		act_row.name = "Step3TitanActionsRow"
		act_row.size_flags_horizontal = Control.SIZE_SHRINK_END
		act_row.add_theme_constant_override("separation", 6)

		_stomp_button = _make_step1_action_button("Stomp (8C)", 118, 42)
		_stomp_button.add_theme_font_size_override("font_size", 13)
		_stomp_button.pressed.connect(_on_stomp_and_shake_pressed)
		act_row.add_child(_stomp_button)
		_camera.register_ui_blocker(_stomp_button)

		_heart_surge_button = _make_step1_action_button("Heart Surge", 122, 42)
		_heart_surge_button.add_theme_font_size_override("font_size", 13)
		_heart_surge_button.pressed.connect(_on_heart_surge_pressed)
		act_row.add_child(_heart_surge_button)
		_camera.register_ui_blocker(_heart_surge_button)

		bottom_right_hud.add_child(act_row)
		bottom_right_hud.move_child(act_row, 0)

	# 3. Add Sky-Drifter Glider deploy & Quick Extract buttons to SquadDockPanel
	var squad_vbox: Node = get_node_or_null("HudLayer/SafeAreaMargin/SquadDockPanel/SquadVBox")
	if squad_vbox is VBoxContainer:
		var glider_row := HBoxContainer.new()
		glider_row.name = "SkyDrifterRow"
		glider_row.add_theme_constant_override("separation", 6)

		_sky_drifter_button = _make_modal_action_button("Sky-Drifter (14L/4P) • Dive+Flare", 240, 34)
		_sky_drifter_button.pressed.connect(_on_deploy_sky_drifter_pressed)
		glider_row.add_child(_sky_drifter_button)

		_quick_extract_button = _make_modal_action_button("Quick Extract", 124, 34)
		_quick_extract_button.pressed.connect(_on_quick_extract_pressed)
		glider_row.add_child(_quick_extract_button)

		squad_vbox.add_child(glider_row)

	# 4. Upgrade bottom-left BuildDrawerPanel to the 6 Section 8 Category Tabs
	if _build_drawer_panel != null and is_instance_valid(_build_drawer_panel):
		var old_grid: Node = _build_drawer_panel.get_node_or_null("BuildDrawerGrid")
		if old_grid is Control:
			(old_grid as Control).visible = false

		var cat_vbox := VBoxContainer.new()
		cat_vbox.name = "CategorizedBuildVBox"
		cat_vbox.add_theme_constant_override("separation", 6)
		_build_drawer_panel.add_child(cat_vbox)

		var tab_row := HBoxContainer.new()
		tab_row.name = "BuildCategoryTabs"
		tab_row.add_theme_constant_override("separation", 4)
		cat_vbox.add_child(tab_row)

		var cats: Array[Dictionary] = [
			{ "id": "attack", "label": "Attack" },
			{ "id": "deck_defense", "label": "Deck Def" },
			{ "id": "hull_defense", "label": "Hull Def" },
			{ "id": "titan_actions", "label": "Actions" },
			{ "id": "utility", "label": "Utility" },
			{ "id": "economy", "label": "Economy" },
		]
		_build_cat_tab_buttons.clear()
		for c in cats:
			var cid: String = str(c["id"])
			var t_btn: Button = _make_modal_action_button(str(c["label"]), 78, 32)
			t_btn.toggle_mode = true
			t_btn.add_theme_font_size_override("font_size", 12)
			t_btn.pressed.connect(func() -> void:
				AudioManager.play_sfx("ui_click")
				_select_build_category(cid)
			)
			_build_cat_tab_buttons[cid] = t_btn
			tab_row.add_child(t_btn)

		_build_cat_grid = GridContainer.new()
		_build_cat_grid.name = "BuildCategoryGrid"
		_build_cat_grid.columns = 2
		_build_cat_grid.add_theme_constant_override("h_separation", 6)
		_build_cat_grid.add_theme_constant_override("v_separation", 6)
		cat_vbox.add_child(_build_cat_grid)

		var footer_row := HBoxContainer.new()
		footer_row.add_theme_constant_override("separation", 6)
		var rot_btn: Button = _make_modal_action_button("Rotate Shape", 136, 32)
		rot_btn.pressed.connect(_on_rotate_shape_pressed)
		footer_row.add_child(rot_btn)
		var rem_btn: Button = _make_modal_action_button("Remove Building", 148, 32)
		rem_btn.pressed.connect(func() -> void:
			_on_demolish_toggled(not _demolish_mode)
		)
		footer_row.add_child(rem_btn)
		cat_vbox.add_child(footer_row)

		_select_build_category("attack")

	_update_step3_hud_buttons()


func _select_build_category(cat_id: String) -> void:
	_active_build_category = cat_id
	for k in _build_cat_tab_buttons.keys():
		var tb: Variant = _build_cat_tab_buttons[k]
		if tb is Button and is_instance_valid(tb):
			(tb as Button).set_pressed_no_signal(str(k) == cat_id)
	if _build_cat_grid == null or not is_instance_valid(_build_cat_grid):
		return
	for ch in _build_cat_grid.get_children():
		ch.queue_free()

	if cat_id == "hull_defense":
		var hull_items: Array[Dictionary] = [
			{ "id": "spiked_armor", "name": "Spiked Armor (6P/5S)", "done": _titan_chassis.has_spiked_armor },
			{ "id": "steam_vents", "name": "Steam Vents (6P/4S)", "done": _titan_chassis.has_steam_vents },
			{ "id": "reinforced_legs", "name": "Reinforced Legs (8P/6S)", "done": _titan_chassis.has_reinforced_legs },
		]
		for hi in hull_items:
			var hid: String = str(hi["id"])
			var done: bool = bool(hi["done"])
			var btn: Button = _make_modal_action_button(str(hi["name"]) + (" [ON]" if done else ""), 225, 36)
			btn.disabled = done
			btn.pressed.connect(func() -> void:
				var res: Dictionary = _titan_chassis.install_hull_upgrade(hid)
				if bool(res.get("ok", false)):
					_show_status_alert("Installed %s!" % str(res.get("name", "Hull Upgrade")))
					_select_build_category("hull_defense")
				else:
					_show_status_alert(str(res.get("reason", "Cannot install")))
			)
			_build_cat_grid.add_child(btn)
		return

	if cat_id == "titan_actions":
		var acts: Array[Dictionary] = [
			{ "label": "Stomp & Shake (8C)", "cb": Callable(self, "_on_stomp_and_shake_pressed") },
			{ "label": "Heart Surge (>=80% C)", "cb": Callable(self, "_on_heart_surge_pressed") },
			{ "label": "Ram Charge (12C)", "cb": Callable(self, "_on_ram_charge_pressed") },
			{ "label": "Harpoon Yank (7C)", "cb": Callable(self, "_on_harpoon_yank_pressed") },
		]
		for a in acts:
			var abtn: Button = _make_modal_action_button(str(a["label"]), 225, 36)
			abtn.pressed.connect(a["cb"] as Callable)
			_build_cat_grid.add_child(abtn)
		return

	var bldg_ids: Array[String] = []
	if cat_id == "attack":
		bldg_ids = ["chain_cannons", "ballistae", "broadside_cannon", "autocannon"]
	elif cat_id == "deck_defense":
		bldg_ids = ["obsidian_wall", "armored_gate", "flak_battery", "flamethrower", "boiling_oil", "spike_trap", "heavy_armory"]
	elif cat_id == "utility":
		bldg_ids = ["searchlight", "radar_upgrade", "repair_drone_bay", "medic_station"]
	else:
		bldg_ids = ["sawmill", "smeltery", "mint", "granary_stockpile", "poultry_coop", "deck_marketplace", "mess_kitchen", "crew_quarters"]

	for bid in bldg_ids:
		var cap_id: String = bid
		var lbl: String = _format_build_button_label(cap_id)
		var b_btn: Button = _make_modal_action_button(lbl, 225, 36)
		b_btn.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui_click")
			_demolish_mode = false
			_supply_post_place_mode = false
			_selected_build_id = "" if _selected_build_id == cap_id else cap_id
			_build_rotation = 0
			_rotate_shape_button.visible = not _selected_build_id.is_empty()
			_update_build_button_labels()
			if not _selected_build_id.is_empty():
				_show_status_alert("Tap deck/sponson to place %s" % _titan_chassis.get_building_display_name(cap_id))
		)
		_build_cat_grid.add_child(b_btn)

	if cat_id == "utility":
		var sp_btn: Button = _make_modal_action_button("Field Supply Post (16L/2P)", 225, 36)
		sp_btn.pressed.connect(_on_supply_post_pressed)
		_build_cat_grid.add_child(sp_btn)


func _on_stomp_and_shake_pressed() -> void:
	if _pause_overlay.visible or _battle_result_overlay.visible or _sector_gateway_overlay.visible:
		return
	var res: Dictionary = _titan_chassis.trigger_stomp()
	if not bool(res.get("ok", false)):
		_show_status_alert(str(res.get("reason", "Stomp unavailable")))
		return
	var cleared: int = _siege_assault_mgr.clear_all_climbers(_titan_chassis, _combat_vfx, "STOMP & SHAKE!") if _siege_assault_mgr != null else 0
	var dmg: int = int(res.get("damage", 28))
	var rad: float = float(res.get("radius", 540.0))
	var hit_cnt: int = 0
	for eu in _enemy_units:
		if is_instance_valid(eu) and not eu.is_dead and eu.global_position.distance_to(_titan_chassis.global_position) <= rad:
			eu.take_damage(dmg, _combat_vfx)
			hit_cnt += 1
	var t_res: Dictionary = {}
	if _forest_ground != null:
		var ti_cfg: Dictionary = TerrainPhysics.get_section("titan")
		var t_rad: float = rad * float(ti_cfg.get("stomp_terrain_radius_scale", 0.6))
		var t_dmg: float = float(ti_cfg.get("stomp_terrain_damage", 95.0))
		t_res = _forest_ground.damage_terrain_at(_titan_chassis.global_position, t_rad, t_dmg, "stomp")
		var drops_raw: Variant = t_res.get("drops", {})
		if drops_raw is Dictionary:
			_titan_chassis.award_terrain_drops(drops_raw as Dictionary)
		var evs_raw: Variant = t_res.get("events", [])
		if evs_raw is Array:
			var count_ev: int = 0
			for ev in evs_raw as Array:
				if ev is Dictionary:
					_on_titan_terrain_impact((ev as Dictionary).get("pos", _titan_chassis.global_position) as Vector2, str((ev as Dictionary).get("kind", "rock_hit")), 4.0)
					count_ev += 1
					if count_ev >= 6:
						break
	_camera.add_shake(float(res.get("shake", 16.0)))
	_combat_vfx.spawn_debris_burst(_titan_chassis.global_position, 12, Color("#C88A6B"), Color("#F4EFE6"))
	var alert_msg: String = "STOMP & SHAKE! Threw off %d ladders & shocked %d boarders!" % [cleared, hit_cnt]
	if int(t_res.get("broken", 0)) > 0:
		alert_msg += " Shattered %d boulder(s)!" % int(t_res["broken"])
	_show_status_alert(alert_msg)
	_update_step3_hud_buttons()


func _on_heart_surge_pressed() -> void:
	if _pause_overlay.visible or _battle_result_overlay.visible or _sector_gateway_overlay.visible:
		return
	var res: Dictionary = _titan_chassis.trigger_heart_surge()
	if not bool(res.get("ok", false)):
		_show_status_alert(str(res.get("reason", "Heart Surge unavailable")))
		return
	_camera.add_shake(12.0)
	_combat_vfx.spawn_banner_callout(_titan_chassis.global_position + Vector2(0.0, -90.0), "HEART SURGE OVERDRIVE!", Color("#E87A3E"))
	_show_status_alert("HEART SURGE IGNITED! +55% Cannon Power & +45% Leg Speed for %.0fs!" % float(res.get("duration", 8.0)))
	_update_step3_hud_buttons()


func _on_deploy_sky_drifter_pressed() -> void:
	if _pause_overlay.visible or _battle_result_overlay.visible or _sector_gateway_overlay.visible:
		return
	if _player_units.size() >= _titan_chassis.max_squad_cap:
		_show_status_alert("Squad cap reached (%d/%d)! Build Crew Quarters." % [_player_units.size(), _titan_chassis.max_squad_cap])
		return
	if not _titan_chassis.can_afford(14, 4):
		_show_status_alert("Need 14 Lumber & 4 Planks to launch a Sky-Drifter!")
		return
	_titan_chassis.spend_resources(14, 4)

	var target_pos: Vector2 = _titan_chassis.global_position + Vector2(540.0, 0.0)
	if _has_rally_point:
		target_pos = _rally_world_pos
	elif _enemy_titan != null and is_instance_valid(_enemy_titan):
		target_pos = _enemy_titan.global_position
	else:
		var active_fort: EnemyFortress = _forest_ground.get_active_fortress()
		if active_fort != null and not active_fort.is_destroyed:
			target_pos = active_fort.get_keep_world_pos()
	if _siege_assault_mgr != null:
		_siege_assault_mgr.launch_player_sky_drifter(_titan_chassis.global_position + Vector2(0.0, -64.0), target_pos, true)
	_show_status_alert("Sky-Drifter airborne! Dive Ambush & Flare Blind inbound!")


func _on_quick_extract_pressed() -> void:
	if _pause_overlay.visible or _battle_result_overlay.visible or _sector_gateway_overlay.visible:
		return
	var extracted: int = 0
	for pu in _player_units:
		if is_instance_valid(pu) and not pu.is_dead and pu.unit_type == "sky_drifter":
			pu.global_position = _titan_chassis.global_position + Vector2(randf_range(-60.0, 60.0), -34.0)
			pu.current_hp = mini(pu.max_hp, pu.current_hp + 25)
			pu.queue_redraw()
			extracted += 1
	if extracted > 0:
		AudioManager.play_sfx("harpoon_launch")
		_combat_vfx.spawn_banner_callout(_titan_chassis.global_position + Vector2(0.0, -75.0), "QUICK EXTRACT!", Color("#5CCCE8"))
		_show_status_alert("Extracted %d Sky-Drifter(s) safely back to the Titan deck!" % extracted)
	else:
		_show_status_alert("No deployed Sky-Drifters in the field to extract.")


func _on_siege_boarder_spawn(unit_type: String, world_pos: Vector2, _source_tag: String) -> void:
	var cfg_raw: Variant = _combat_units_cfg.get(unit_type, {})
	var cfg: Dictionary = cfg_raw if cfg_raw is Dictionary else {}
	var unit := CombatUnit.new()
	unit.global_position = world_pos
	_ysort_layer.add_child(unit)
	unit.setup(unit_type, CombatUnit.Team.ENEMY, cfg, _combat_colors)
	unit.is_sally_raider = true
	unit.z_index = 15 if _is_point_under_any_titan(unit.global_position) else 0
	unit.died.connect(_on_combat_unit_died)
	_enemy_units.append(unit)
	_radar_minimap.refresh_now()


func _on_player_sky_drifter_landed(world_pos: Vector2, flare_blind: bool) -> void:
	_spawn_player_unit_free("sky_drifter")
	if not _player_units.is_empty():
		var sd: CombatUnit = _player_units[_player_units.size() - 1]
		if is_instance_valid(sd):
			sd.global_position = world_pos
	if flare_blind:
		_show_status_alert("Sky-Drifter landed! Flare Blind suppressed nearby enemy weapons!")
	_update_squad_dock_labels()


func _on_fortress_siege_engine_launched(engine_type: String, origin_world: Vector2) -> void:
	if _siege_assault_mgr == null:
		return
	if engine_type == "ladder":
		_siege_assault_mgr.spawn_scaling_ladder(_titan_chassis)
	elif engine_type == "siege_tower":
		_siege_assault_mgr.spawn_siege_tower(origin_world)
	elif engine_type == "battering_ram":
		_siege_assault_mgr.spawn_battering_ram(origin_world)
	elif engine_type == "ground_cannon":
		_siege_assault_mgr.spawn_ground_cannon(origin_world + Vector2(randf_range(-100.0, 100.0), randf_range(-70.0, 70.0)))


func _update_step3_hud_buttons() -> void:
	if _stomp_button != null and is_instance_valid(_stomp_button):
		if _titan_chassis.stomp_cooldown > 0.0:
			_stomp_button.text = "Stomp (%.0fs)" % _titan_chassis.stomp_cooldown
			_stomp_button.disabled = true
		else:
			var ladder_cnt: int = _siege_assault_mgr.ladders.size() if _siege_assault_mgr != null else 0
			_stomp_button.text = "STOMP! (%d)" % ladder_cnt if ladder_cnt > 0 else "Stomp (8C)"
			_stomp_button.disabled = not _titan_chassis.can_trigger_stomp()

	if _heart_surge_button != null and is_instance_valid(_heart_surge_button):
		if _titan_chassis.heart_surge_active:
			_heart_surge_button.text = "SURGE %.0fs!" % _titan_chassis.heart_surge_timer
			_heart_surge_button.disabled = true
		elif _titan_chassis.heart_overheat_timer > 0.0:
			_heart_surge_button.text = "COOL %.0fs" % _titan_chassis.heart_overheat_timer
			_heart_surge_button.disabled = true
		elif _titan_chassis.heart_surge_cooldown > 0.0:
			_heart_surge_button.text = "Surge (%.0fs)" % _titan_chassis.heart_surge_cooldown
			_heart_surge_button.disabled = true
		else:
			_heart_surge_button.text = "Heart Surge"
			_heart_surge_button.disabled = not _titan_chassis.can_trigger_heart_surge()


# ============================================================================
# STEP 4 (leviathan2.md): 6-Biome Campaign (24 Missions), Progressive Difficulty,
# AI Lv 1-10, Heroes & Regional Units, Lyra Bond, Weather/Set Pieces,
# Multi-Part Bosses, Boss Arena & Sandbox Mode
# ============================================================================

func _setup_step4_campaign_and_bosses() -> void:
	# 1. Create WorldHazardsController (Y-sorted world set pieces) & WeatherScreenOverlay (HUD screen tint/streaks)
	_world_hazards = WorldHazardsController.new()
	_world_hazards.name = "WorldHazardsController"
	_world_hazards.z_index = 14
	_ysort_layer.add_child(_world_hazards)
	_world_hazards.configure(_weather_master_cfg)
	_world_hazards.ruin_discovered.connect(_open_ruin_log_modal)
	_world_hazards.convoy_reached_gateway.connect(func() -> void:
		_complete_current_campaign_mission("Convoy reached the Sector Gateway safely!")
	)
	_world_hazards.convoy_destroyed.connect(func() -> void:
		_show_status_alert("ESCORT FAILED! Allied Supply Convoy was destroyed.")
		_on_player_furnace_destroyed()
	)
	_world_hazards.superweapon_detonated.connect(func() -> void:
		_show_status_alert("DOOMSDAY BLAST! Enemy Superweapon fired across the sector!")
		_camera.add_shake(22.0)
	)
	_world_hazards.superweapon_destroyed.connect(func() -> void:
		_titan_chassis.award_fortress_loot(50.0, 20, 10, 12, 2)
		_show_status_alert("Superweapon Obelisk shattered! +50 Coal, +12 Steel, +2 Relics!")
	)
	_world_hazards.wild_beast_slain.connect(func(_pos: Vector2) -> void:
		_titan_chassis.award_fortress_loot(65.0, 25, 10, 14, 2)
		_show_status_alert("Giant Wild Beast slain! Salvaged +65 Coal, +14 Steel, +2 Relics!")
		if _active_template == "hunt":
			_complete_current_campaign_mission("Giant Wild Beast hunted down!")
	)
	_world_hazards.traitor_spawn_requested.connect(func(wpos: Vector2) -> void:
		_on_siege_boarder_spawn("vanguard", wpos, "traitor")
	)
	_world_hazards.status_alert_requested.connect(_show_status_alert)

	var hud_layer: Node = get_node_or_null("HudLayer")
	if hud_layer != null:
		_weather_overlay = WeatherScreenOverlay.new()
		_weather_overlay.name = "WeatherScreenOverlay"
		hud_layer.add_child(_weather_overlay)
		hud_layer.move_child(_weather_overlay, 0)

	# 2. Compact Top-Right Campaign/Boss Arena Button & Live AI Lv / Weather Pill
	var top_right_hud: Node = get_node_or_null("HudLayer/SafeAreaMargin/TopRightHud")
	if top_right_hud is VBoxContainer:
		var s4_row := HBoxContainer.new()
		s4_row.name = "Step4CampaignRow"
		s4_row.size_flags_horizontal = Control.SIZE_SHRINK_END
		s4_row.add_theme_constant_override("separation", 6)

		var weather_panel := _make_step1_badge_panel(Color("#5CCCE8", 0.78))
		_step4_weather_label = Label.new()
		_step4_weather_label.text = "AI 1 • DAY • CLEAR"
		_step4_weather_label.add_theme_font_size_override("font_size", 12)
		_step4_weather_label.add_theme_color_override("font_color", Color("#F4EFE6"))
		weather_panel.add_child(_step4_weather_label)
		s4_row.add_child(weather_panel)

		_step4_campaign_btn = _make_modal_action_button("Campaign & Bosses", 154, 34)
		_step4_campaign_btn.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui_click")
			_open_step4_hub_modal("campaign")
		)
		s4_row.add_child(_step4_campaign_btn)
		_camera.register_ui_blocker(_step4_campaign_btn)

		top_right_hud.add_child(s4_row)
		top_right_hud.move_child(s4_row, 1)

	# 3. Build Step 4 Hub Modal (Campaign / Boss Arena / Heroes & Lyra / Sandbox)
	_build_step4_modals()
	_sync_ai_and_stage_from_mission(_campaign_mission_index)


func _build_step4_modals() -> void:
	var hud_layer: Node = get_node_or_null("HudLayer")
	if hud_layer == null:
		return

	# A. Main 4-Tab Campaign / Boss Arena / Heroes & Lyra / Sandbox Modal
	_step4_modal_overlay = ColorRect.new()
	_step4_modal_overlay.name = "Step4HubOverlay"
	_step4_modal_overlay.color = Color(0.05, 0.06, 0.08, 0.78)
	_step4_modal_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_step4_modal_overlay.visible = false
	hud_layer.add_child(_step4_modal_overlay)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_step4_modal_overlay.add_child(center)

	var card := _make_step1_badge_panel(Color("#C88A6B", 0.95))
	card.custom_minimum_size = Vector2(920, 560)
	center.add_child(card)

	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 8)
	card.add_child(root_v)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 8)
	root_v.add_child(header)

	var title := Label.new()
	title.text = "LEVIATHAN COMMAND — CAMPAIGN, BOSS ARENA & SANDBOX"
	title.add_theme_font_size_override("font_size", 17)
	title.add_theme_color_override("font_color", Color("#C88A6B"))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)

	var close_hub: Button = _make_modal_action_button("Close", 84, 34)
	close_hub.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui_click")
		_step4_modal_overlay.visible = false
	)
	header.add_child(close_hub)

	var tabs_row := HBoxContainer.new()
	tabs_row.add_theme_constant_override("separation", 6)
	root_v.add_child(tabs_row)
	_step4_tab_buttons.clear()
	for t_info in [
		{ "id": "campaign", "label": "6-Chapter Campaign" },
		{ "id": "arena", "label": "Boss Arena" },
		{ "id": "heroes", "label": "Heroes, Regions & Lyra" },
		{ "id": "sandbox", "label": "Sandbox & Weather" },
	]:
		var tid: String = str(t_info["id"])
		var tbtn: Button = _make_modal_action_button(str(t_info["label"]), 196, 36)
		tbtn.toggle_mode = true
		tbtn.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui_click")
			_populate_step4_hub_tab(tid)
		)
		_step4_tab_buttons[tid] = tbtn
		tabs_row.add_child(tbtn)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_v.add_child(scroll)

	_step4_tab_body = VBoxContainer.new()
	_step4_tab_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_step4_tab_body.add_theme_constant_override("separation", 8)
	scroll.add_child(_step4_tab_body)

	# B. "Save before this fight?" Boss Confirmation Prompt (Section 4)
	_boss_prompt_overlay = ColorRect.new()
	_boss_prompt_overlay.name = "BossSavePromptOverlay"
	_boss_prompt_overlay.color = Color(0.05, 0.06, 0.08, 0.80)
	_boss_prompt_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_boss_prompt_overlay.visible = false
	hud_layer.add_child(_boss_prompt_overlay)

	var bp_center := CenterContainer.new()
	bp_center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_boss_prompt_overlay.add_child(bp_center)

	var bp_card := _make_step1_badge_panel(Color("#D64B3A", 0.95))
	bp_card.custom_minimum_size = Vector2(540, 220)
	bp_center.add_child(bp_card)

	var bp_v := VBoxContainer.new()
	bp_v.add_theme_constant_override("separation", 12)
	bp_card.add_child(bp_v)

	var bp_t := Label.new()
	bp_t.text = "BOSS ENCOUNTER — SAVE BEFORE THIS FIGHT?"
	bp_t.add_theme_font_size_override("font_size", 17)
	bp_t.add_theme_color_override("font_color", Color("#E87A3E"))
	bp_v.add_child(bp_t)

	_boss_prompt_label = Label.new()
	_boss_prompt_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_boss_prompt_label.add_theme_font_size_override("font_size", 14)
	_boss_prompt_label.add_theme_color_override("font_color", Color("#F4EFE6"))
	bp_v.add_child(_boss_prompt_label)

	var bp_row := HBoxContainer.new()
	bp_row.add_theme_constant_override("separation", 10)
	bp_v.add_child(bp_row)

	var save_go_btn: Button = _make_modal_action_button("Quick Save & Fight", 180, 42)
	save_go_btn.pressed.connect(func() -> void:
		SaveManager.save_slot(SaveManager.quick_save_id, _serialize_game_state())
		_boss_prompt_overlay.visible = false
		_confirm_pending_boss_launch()
	)
	bp_row.add_child(save_go_btn)

	var just_go_btn: Button = _make_modal_action_button("Fight Now", 132, 42)
	just_go_btn.pressed.connect(func() -> void:
		_boss_prompt_overlay.visible = false
		_confirm_pending_boss_launch()
	)
	bp_row.add_child(just_go_btn)

	var cancel_go_btn: Button = _make_modal_action_button("Cancel", 110, 42)
	cancel_go_btn.pressed.connect(func() -> void:
		_boss_prompt_overlay.visible = false
		_pending_boss_mission.clear()
		_pending_arena_boss_id = ""
	)
	bp_row.add_child(cancel_go_btn)

	# C. Ruin Log / Memory Fragment Story Modal (Section 12)
	_ruin_overlay = ColorRect.new()
	_ruin_overlay.name = "RuinLogOverlay"
	_ruin_overlay.color = Color(0.05, 0.06, 0.08, 0.78)
	_ruin_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ruin_overlay.visible = false
	hud_layer.add_child(_ruin_overlay)

	var r_center := CenterContainer.new()
	r_center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ruin_overlay.add_child(r_center)

	var r_card := _make_step1_badge_panel(Color("#5CCCE8", 0.95))
	r_card.custom_minimum_size = Vector2(580, 270)
	r_center.add_child(r_card)

	var r_v := VBoxContainer.new()
	r_v.add_theme_constant_override("separation", 10)
	r_card.add_child(r_v)

	_ruin_title_label = Label.new()
	_ruin_title_label.add_theme_font_size_override("font_size", 17)
	_ruin_title_label.add_theme_color_override("font_color", Color("#5CCCE8"))
	r_v.add_child(_ruin_title_label)

	_ruin_text_label = Label.new()
	_ruin_text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_ruin_text_label.add_theme_font_size_override("font_size", 14)
	_ruin_text_label.add_theme_color_override("font_color", Color("#F4EFE6"))
	r_v.add_child(_ruin_text_label)

	_ruin_choices_box = VBoxContainer.new()
	_ruin_choices_box.add_theme_constant_override("separation", 8)
	r_v.add_child(_ruin_choices_box)

	# D. Post-Mission Debrief & Next Mission Modal (Section 3)
	_debrief_overlay = ColorRect.new()
	_debrief_overlay.name = "PostMissionDebriefOverlay"
	_debrief_overlay.color = Color(0.05, 0.06, 0.08, 0.82)
	_debrief_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_debrief_overlay.visible = false
	hud_layer.add_child(_debrief_overlay)

	var d_center := CenterContainer.new()
	d_center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_debrief_overlay.add_child(d_center)

	var d_card := _make_step1_badge_panel(Color("#C88A6B", 0.98))
	d_card.custom_minimum_size = Vector2(620, 340)
	d_center.add_child(d_card)

	var d_v := VBoxContainer.new()
	d_v.add_theme_constant_override("separation", 12)
	d_card.add_child(d_v)

	var d_title := Label.new()
	d_title.text = "MISSION DEBRIEF — CAMPAIGN CARRY-OVER SAVED"
	d_title.add_theme_font_size_override("font_size", 18)
	d_title.add_theme_color_override("font_color", Color("#C88A6B"))
	d_v.add_child(d_title)

	_debrief_body_label = Label.new()
	_debrief_body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_debrief_body_label.add_theme_font_size_override("font_size", 14)
	_debrief_body_label.add_theme_color_override("font_color", Color("#F4EFE6"))
	_debrief_body_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	d_v.add_child(_debrief_body_label)

	var d_row := HBoxContainer.new()
	d_row.add_theme_constant_override("separation", 10)
	d_v.add_child(d_row)

	var next_m_btn: Button = _make_modal_action_button("Next Mission ->", 190, 44)
	next_m_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui_click")
		_debrief_overlay.visible = false
		var nxt: Dictionary = _find_campaign_mission_by_index(_campaign_mission_index + 1)
		if not nxt.is_empty():
			_request_start_campaign_mission(nxt)
		else:
			_open_step4_hub_modal("arena")
	)
	d_row.add_child(next_m_btn)

	var hub_btn: Button = _make_modal_action_button("Campaign Menu", 160, 44)
	hub_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui_click")
		_debrief_overlay.visible = false
		_open_step4_hub_modal("campaign")
	)
	d_row.add_child(hub_btn)


func _get_current_difficulty_stage() -> Dictionary:
	var stages_raw: Variant = _difficulty_master_cfg.get("stages", [])
	if stages_raw is Array:
		for s in stages_raw as Array:
			if s is Dictionary:
				var sd: Dictionary = s as Dictionary
				if _campaign_mission_index >= int(sd.get("min_mission", 1)) and _campaign_mission_index <= int(sd.get("max_mission", 99)):
					return sd
	return { "id": "easy", "label": "Easy & Teaching", "free_repairs": true, "auto_checkpoint_enabled": true, "hero_can_be_wounded": false, "hero_permadeath": false }


func _get_ai_level_cfg(level_num: int) -> Dictionary:
	var lv: int = clampi(level_num, 1, 10)
	var levels_raw: Variant = _ai_master_cfg.get("levels", [])
	if levels_raw is Array:
		for item in levels_raw as Array:
			if item is Dictionary and int((item as Dictionary).get("level", 1)) == lv:
				return item as Dictionary
	return { "level": lv, "targets_weakest_side": lv >= 3, "counter_weapons": lv >= 4, "feint_chance": 0.1 }


func _get_region_cfg(biome_id: String) -> Dictionary:
	var regs_raw: Variant = _regions_master_cfg.get("regions", [])
	if regs_raw is Array:
		for r in regs_raw as Array:
			if r is Dictionary and str((r as Dictionary).get("id", "")) == biome_id:
				return r as Dictionary
	return { "id": biome_id, "name": biome_id.capitalize(), "faction": "Frontier", "unlock_unit": "forest_ranger", "unlock_reward": "Titan Salvage" }


func _sync_ai_and_stage_from_mission(m_idx: int) -> void:
	_campaign_mission_index = clampi(m_idx, 1, 99)
	_current_ai_level = clampi(_campaign_mission_index, 1, 10)
	var st: Dictionary = _get_current_difficulty_stage()
	_current_stage_id = str(st.get("id", "easy"))
	var reg: Dictionary = _get_region_cfg(_active_biome_id)
	_active_faction_name = str(reg.get("faction", "Timber Wardens"))
	AudioManager.set_biome_ambience(_active_biome_id)


func _find_campaign_mission_by_index(target_idx: int) -> Dictionary:
	var chs_raw: Variant = _missions_master_cfg.get("chapters", [])
	if chs_raw is Array:
		for ch in chs_raw as Array:
			if not (ch is Dictionary):
				continue
			var ch_d: Dictionary = ch as Dictionary
			var ms_raw: Variant = ch_d.get("missions", [])
			if ms_raw is Array:
				for m in ms_raw as Array:
					if m is Dictionary and int((m as Dictionary).get("index", 0)) == target_idx:
						var copy: Dictionary = (m as Dictionary).duplicate(true)
						copy["chapter"] = int(ch_d.get("chapter", 1))
						copy["biome"] = str(ch_d.get("biome", "timber_forest"))
						copy["sector_index"] = int(ch_d.get("sector_index", 0))
						copy["chapter_title"] = str(ch_d.get("title", "Chapter"))
						copy["chapter_story"] = str(ch_d.get("chapters_story", ""))
						return copy
	return {}


func _open_step4_hub_modal(default_tab: String = "campaign") -> void:
	if _step4_modal_overlay == null:
		return
	_step4_modal_overlay.visible = true
	_populate_step4_hub_tab(default_tab)


func _populate_step4_hub_tab(tab_id: String) -> void:
	for k in _step4_tab_buttons.keys():
		var b: Variant = _step4_tab_buttons[k]
		if b is Button and is_instance_valid(b):
			(b as Button).set_pressed_no_signal(str(k) == tab_id)
	if _step4_tab_body == null:
		return
	for ch in _step4_tab_body.get_children():
		ch.queue_free()

	if tab_id == "campaign":
		var stage_info: Dictionary = _get_current_difficulty_stage()
		var hdr := Label.new()
		hdr.text = "Active: Mission %d • %s • AI Lv %d • Faction: %s • Full Carry-Over Active" % [
			_campaign_mission_index,
			str(stage_info.get("label", "Easy")),
			_current_ai_level,
			_active_faction_name,
		]
		hdr.add_theme_font_size_override("font_size", 14)
		hdr.add_theme_color_override("font_color", Color("#F4EFE6"))
		_step4_tab_body.add_child(hdr)

		# External & Bundled Data Packs status bar (Section 12 & 14)
		var pack_row := HBoxContainer.new()
		pack_row.add_theme_constant_override("separation", 8)
		_step4_tab_body.add_child(pack_row)
		var pack_names: Array[String] = []
		for pk in _loaded_data_packs:
			pack_names.append("%s (+%dM/+%dB)" % [str(pk.get("name", "Pack")), int(pk.get("missions", 0)), int(pk.get("bosses", 0))])
		var pk_lbl := Label.new()
		pk_lbl.text = "Data Packs (%d loaded from data/packs & user://data_packs): %s" % [_loaded_data_packs.size(), ", ".join(pack_names) if not pack_names.is_empty() else "None"]
		pk_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pk_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		pk_lbl.add_theme_font_size_override("font_size", 12)
		pk_lbl.add_theme_color_override("font_color", Color("#5CCCE8"))
		pack_row.add_child(pk_lbl)
		var reload_pk_btn: Button = _make_modal_action_button("Reload Data Packs", 148, 32)
		reload_pk_btn.pressed.connect(func() -> void:
			_missions_master_cfg = _read_json_dict("res://data/missions.json")
			_difficulty_master_cfg = _read_json_dict("res://data/difficulty.json")
			_regions_master_cfg = _read_json_dict("res://data/regions.json")
			_loaded_data_packs = DataPackLoader.load_and_merge_packs(_missions_master_cfg, _difficulty_master_cfg, _regions_master_cfg)
			_show_status_alert("Reloaded %d external/bundled Data Pack(s)!" % _loaded_data_packs.size())
			_populate_step4_hub_tab("campaign")
		)
		pack_row.add_child(reload_pk_btn)

		var chs_raw: Variant = _missions_master_cfg.get("chapters", [])
		if chs_raw is Array:
			for ch in chs_raw as Array:
				if not (ch is Dictionary):
					continue
				var ch_d: Dictionary = ch as Dictionary
				var ch_lbl := Label.new()
				ch_lbl.text = "%s — %s" % [str(ch_d.get("title", "")), str(ch_d.get("chapters_story", ""))]
				ch_lbl.add_theme_font_size_override("font_size", 14)
				ch_lbl.add_theme_color_override("font_color", Color("#C88A6B"))
				ch_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				_step4_tab_body.add_child(ch_lbl)

				var m_grid := GridContainer.new()
				m_grid.columns = 2
				m_grid.add_theme_constant_override("h_separation", 8)
				m_grid.add_theme_constant_override("v_separation", 6)
				_step4_tab_body.add_child(m_grid)

				var ms_raw: Variant = ch_d.get("missions", [])
				if ms_raw is Array:
					for m in ms_raw as Array:
						if not (m is Dictionary):
							continue
						var m_copy: Dictionary = (m as Dictionary).duplicate(true)
						m_copy["chapter"] = int(ch_d.get("chapter", 1))
						m_copy["biome"] = str(ch_d.get("biome", "timber_forest"))
						m_copy["sector_index"] = int(ch_d.get("sector_index", 0))
						m_copy["chapter_title"] = str(ch_d.get("title", ""))
						m_copy["chapter_story"] = str(ch_d.get("chapters_story", ""))
						var m_idx: int = int(m_copy.get("index", 1))
						var done_tag: String = " ✓" if _completed_missions.has(str(m_copy.get("id", ""))) else ""
						var boss_tag: String = " [BOSS]" if bool(m_copy.get("boss", false)) else ""
						var btn_txt: String = "M%d: %s%s%s\n%s • Twist: %s" % [
							m_idx,
							str(m_copy.get("title", "")),
							boss_tag,
							done_tag,
							str(m_copy.get("template", "siege")).to_upper(),
							str(m_copy.get("twist", "none")).replace("_", " ").capitalize(),
						]
						var m_btn: Button = _make_modal_action_button(btn_txt, 415, 54)
						m_btn.add_theme_font_size_override("font_size", 12)
						m_btn.pressed.connect(func() -> void:
							_step4_modal_overlay.visible = false
							_request_start_campaign_mission(m_copy)
						)
						m_grid.add_child(m_btn)

	elif tab_id == "arena":
		var diff_row := HBoxContainer.new()
		diff_row.add_theme_constant_override("separation", 10)
		_step4_tab_body.add_child(diff_row)

		var d_lbl := Label.new()
		d_lbl.text = "Boss Arena Difficulty Multiplier: %.2fx" % _arena_difficulty_mult
		d_lbl.add_theme_font_size_override("font_size", 15)
		d_lbl.add_theme_color_override("font_color", Color("#F4EFE6"))
		diff_row.add_child(d_lbl)

		var slider := HSlider.new()
		slider.min_value = 0.75
		slider.max_value = 2.50
		slider.step = 0.25
		slider.value = _arena_difficulty_mult
		slider.custom_minimum_size = Vector2(260, 28)
		slider.value_changed.connect(func(v: float) -> void:
			_arena_difficulty_mult = v
			d_lbl.text = "Boss Arena Difficulty Multiplier: %.2fx" % _arena_difficulty_mult
		)
		diff_row.add_child(slider)

		var b_defs_raw: Variant = _missions_master_cfg.get("boss_definitions", {})
		if b_defs_raw is Dictionary:
			for bk in (b_defs_raw as Dictionary).keys():
				var bd: Dictionary = (b_defs_raw as Dictionary)[bk] as Dictionary
				var beaten_tag: String = " [BEATEN]" if _beaten_bosses.has(str(bk)) else " [CHALLENGE]"
				var b_row := HBoxContainer.new()
				b_row.add_theme_constant_override("separation", 10)
				_step4_tab_body.add_child(b_row)

				var info := Label.new()
				info.text = "%s%s — Move: %s\nCounter: %s" % [
					str(bd.get("name", bk)),
					beaten_tag,
					str(bd.get("signature_move", "")),
					str(bd.get("counter_hint", "")),
				]
				info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				info.add_theme_font_size_override("font_size", 13)
				info.add_theme_color_override("font_color", Color("#F4EFE6"))
				b_row.add_child(info)

				var cap_bk: String = str(bk)
				var f_btn: Button = _make_modal_action_button("Fight Boss", 132, 44)
				f_btn.pressed.connect(func() -> void:
					_step4_modal_overlay.visible = false
					_pending_boss_mission.clear()
					_pending_arena_boss_id = cap_bk
					_show_boss_save_prompt("Boss Arena: %s (%.2fx Difficulty)" % [str(bd.get("name", cap_bk)), _arena_difficulty_mult])
				)
				b_row.add_child(f_btn)

	elif tab_id == "heroes":
		# Lyra Bond Meter & Bonus Ability (Section 9)
		var lyra_hdr := Label.new()
		lyra_hdr.text = "LYRA BOND METER: %d / 100  (Ability unlocks at 60 Bond)" % _lyra_bond
		lyra_hdr.add_theme_font_size_override("font_size", 15)
		lyra_hdr.add_theme_color_override("font_color", Color("#5CCCE8"))
		_step4_tab_body.add_child(lyra_hdr)

		var lyra_row := HBoxContainer.new()
		lyra_row.add_theme_constant_override("separation", 8)
		_step4_tab_body.add_child(lyra_row)

		var talk_btn: Button = _make_modal_action_button("Consult Lyra (+8 Bond)", 196, 36)
		talk_btn.pressed.connect(func() -> void:
			_lyra_bond = mini(100, _lyra_bond + 8)
			_show_status_alert("Lyra Bond rose to %d/100!" % _lyra_bond)
			_populate_step4_hub_tab("heroes")
		)
		lyra_row.add_child(talk_btn)

		var ability_btn: Button = _make_modal_action_button("Lyra Tactical Overdrive (60+ Bond)", 260, 36)
		ability_btn.disabled = (_lyra_bond < 60 or _lyra_ability_cooldown > 0.0)
		ability_btn.pressed.connect(func() -> void:
			_lyra_ability_cooldown = 40.0
			_titan_chassis.repair_titan_parts(true)
			_titan_chassis.morale = minf(_titan_chassis.max_morale, _titan_chassis.morale + 18.0)
			_titan_chassis.award_salvage(25.0, 0, 0)
			_combat_vfx.spawn_banner_callout(_titan_chassis.global_position + Vector2(0.0, -90.0), "LYRA OVERDRIVE!", Color("#5CCCE8"))
			_show_status_alert("Lyra's Tactical Overdrive: Hull Repaired, +25 Coal & +18 Morale!")
			_step4_modal_overlay.visible = false
		)
		lyra_row.add_child(ability_btn)

		var scenes_raw: Variant = _missions_master_cfg.get("lyra_bond_scenes", [])
		if scenes_raw is Array:
			for sc in scenes_raw as Array:
				if sc is Dictionary and _lyra_bond >= int((sc as Dictionary).get("threshold", 25)):
					var sc_lbl := Label.new()
					sc_lbl.text = "• %s: %s" % [str((sc as Dictionary).get("title", "")), str((sc as Dictionary).get("text", ""))]
					sc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
					sc_lbl.add_theme_font_size_override("font_size", 12)
					sc_lbl.add_theme_color_override("font_color", Color("#F4EFE6", 0.9))
					_step4_tab_body.add_child(sc_lbl)

		# Regional Soldiers Unlock & One-Tap Recruit
		var reg_hdr := Label.new()
		reg_hdr.text = "REGIONAL SOLDIERS (Unlocked by Conquering Biomes)"
		reg_hdr.add_theme_font_size_override("font_size", 15)
		reg_hdr.add_theme_color_override("font_color", Color("#C88A6B"))
		_step4_tab_body.add_child(reg_hdr)

		var reg_grid := GridContainer.new()
		reg_grid.columns = 2
		reg_grid.add_theme_constant_override("h_separation", 8)
		reg_grid.add_theme_constant_override("v_separation", 6)
		_step4_tab_body.add_child(reg_grid)

		var regs_raw: Variant = _regions_master_cfg.get("regions", [])
		if regs_raw is Array:
			for r in regs_raw as Array:
				if not (r is Dictionary):
					continue
				var rd: Dictionary = r as Dictionary
				var rid: String = str(rd.get("id", ""))
				var u_id: String = str(rd.get("unlock_unit", "forest_ranger"))
				var unlocked: bool = _unlocked_regions.has(rid) or _sandbox_mode
				var rbtn: Button = _make_modal_action_button(
					"%s (%s)%s" % [u_id.replace("_", " ").capitalize(), str(rd.get("name", "")), "" if unlocked else " [LOCKED]"],
					400,
					38
				)
				rbtn.disabled = not unlocked
				rbtn.pressed.connect(func() -> void:
					if _player_units.size() >= _titan_chassis.max_squad_cap:
						_show_status_alert("Squad cap reached!")
						return
					_spawn_player_unit_free(u_id)
					_show_status_alert("Recruited Regional %s!" % u_id.replace("_", " ").capitalize())
					_update_squad_dock_labels()
				)
				reg_grid.add_child(rbtn)

		# Named Heroes Roster
		var h_hdr := Label.new()
		h_hdr.text = "NAMED HEROES (%d Active — Hard: Wounds, Hardcore M15+: Permadeath)" % _named_heroes.size()
		h_hdr.add_theme_font_size_override("font_size", 15)
		h_hdr.add_theme_color_override("font_color", Color("#C88A6B"))
		_step4_tab_body.add_child(h_hdr)
		if _named_heroes.is_empty():
			var empty_h := Label.new()
			empty_h.text = "Get 4 kills with any soldier to promote them into a persistent Named Hero!"
			empty_h.add_theme_font_size_override("font_size", 13)
			empty_h.add_theme_color_override("font_color", Color("#F4EFE6", 0.78))
			_step4_tab_body.add_child(empty_h)
		else:
			for h in _named_heroes:
				var w_tag: String = " [WOUNDED]" if bool(h.get("wounded", false)) else " [READY]"
				var hl := Label.new()
				hl.text = "• %s (Lv %d %s • Trait: %s • %d Kills)%s" % [
					str(h.get("name", "Hero")),
					int(h.get("level", 2)),
					str(h.get("unit_type", "vanguard")).capitalize(),
					str(h.get("trait", "iron_nerve")),
					int(h.get("kills", 0)),
					w_tag,
				]
				hl.add_theme_font_size_override("font_size", 13)
				hl.add_theme_color_override("font_color", Color("#F4EFE6"))
				_step4_tab_body.add_child(hl)

	elif tab_id == "sandbox":
		var sb_lbl := Label.new()
		sb_lbl.text = "SANDBOX MODE — Free Building, Weather Testing & Set-Piece Spawners"
		sb_lbl.add_theme_font_size_override("font_size", 15)
		sb_lbl.add_theme_color_override("font_color", Color("#C88A6B"))
		_step4_tab_body.add_child(sb_lbl)

		var sb_toggle: Button = _make_modal_action_button("Enable Sandbox Resources & Unlock All Regions" if not _sandbox_mode else "Sandbox Active — Grant Full Stockpiles Again", 420, 42)
		sb_toggle.pressed.connect(func() -> void:
			_sandbox_mode = true
			_titan_chassis.award_fortress_loot(200.0, 100, 50, 40, 10)
			_lyra_bond = maxi(_lyra_bond, 70)
			_show_status_alert("SANDBOX MODE: Stockpiles filled, all regions & Lyra Overdrive unlocked!")
			_populate_step4_hub_tab("sandbox")
		)
		_step4_tab_body.add_child(sb_toggle)

		var w_row := HBoxContainer.new()
		w_row.add_theme_constant_override("separation", 6)
		_step4_tab_body.add_child(w_row)
		for w_opt in ["clear", "storm", "sandstorm", "blizzard"]:
			var cw: String = w_opt
			var wb: Button = _make_modal_action_button("Weather: %s" % cw.capitalize(), 145, 36)
			wb.pressed.connect(func() -> void:
				if _world_hazards != null:
					_world_hazards.set_weather_override(cw, _world_hazards.is_night)
				_show_status_alert("Weather switched to %s!" % cw.capitalize())
			)
			w_row.add_child(wb)
		var dn_btn: Button = _make_modal_action_button("Toggle Day/Night", 150, 36)
		dn_btn.pressed.connect(func() -> void:
			if _world_hazards != null:
				_world_hazards.set_weather_override(_world_hazards.current_weather, not _world_hazards.is_night)
		)
		w_row.add_child(dn_btn)

		var sp_row := HBoxContainer.new()
		sp_row.add_theme_constant_override("separation", 8)
		_step4_tab_body.add_child(sp_row)
		for sp_item in [
			{ "tw": "wild_beast", "lbl": "Spawn Wild Beast" },
			{ "tw": "avalanche", "lbl": "Trigger Avalanche" },
			{ "tw": "superweapon_countdown", "lbl": "Spawn Superweapon" },
			{ "tw": "ruin", "lbl": "Open Ruin Log" },
		]:
			var sp_tw: String = str(sp_item["tw"])
			var spb: Button = _make_modal_action_button(str(sp_item["lbl"]), 185, 38)
			spb.pressed.connect(func() -> void:
				_step4_modal_overlay.visible = false
				if sp_tw == "ruin":
					_open_ruin_log_modal(randi() % 3)
				elif _world_hazards != null:
					_world_hazards.setup_mission_environment(_active_biome_id, _active_template, sp_tw, _titan_chassis.global_position, _forest_ground.get_gateway_world_pos())
			)
			sp_row.add_child(spb)


func _show_boss_save_prompt(label_text: String) -> void:
	if _boss_prompt_overlay == null:
		_confirm_pending_boss_launch()
		return
	_boss_prompt_label.text = "%s\n\nSave before this fight? Bosses have destructible Legs, Boilers, Armor Plates, Weapon Mounts, Bridge, and Heart Furnace across 3 tactical phases." % label_text
	_boss_prompt_overlay.visible = true


func _request_start_campaign_mission(m_entry: Dictionary) -> void:
	if bool(m_entry.get("boss", false)):
		_pending_boss_mission = m_entry
		_pending_arena_boss_id = ""
		_show_boss_save_prompt("Mission %d: %s" % [int(m_entry.get("index", 1)), str(m_entry.get("title", "Boss Fight"))])
	else:
		_start_campaign_mission_now(m_entry)


func _confirm_pending_boss_launch() -> void:
	if not _pending_arena_boss_id.is_empty():
		var bid: String = _pending_arena_boss_id
		_pending_arena_boss_id = ""
		_spawn_boss_warlord(bid, _arena_difficulty_mult)
		return
	if not _pending_boss_mission.is_empty():
		var m_copy: Dictionary = _pending_boss_mission.duplicate(true)
		_pending_boss_mission.clear()
		_start_campaign_mission_now(m_copy)


func _start_campaign_mission_now(m_entry: Dictionary) -> void:
	_in_main_menu = false
	_active_game_mode = "campaign"
	if _main_menu_overlay != null and is_instance_valid(_main_menu_overlay):
		_main_menu_overlay.visible = false
	var tree: SceneTree = get_tree()
	if tree != null:
		tree.paused = false
	AudioManager.set_menu_mode(false)
	_apply_sim_speed()

	var carry: Dictionary = _serialize_campaign_carryover()
	SaveManager.save_campaign_carryover(carry)

	_active_biome_id = str(m_entry.get("biome", "timber_forest"))
	_active_template = str(m_entry.get("template", "siege"))
	_active_twist = str(m_entry.get("twist", "none"))
	_ruins_discovered_count = 0
	_sync_ai_and_stage_from_mission(int(m_entry.get("index", 1)))

	if _forest_ground != null and is_instance_valid(_forest_ground):
		_forest_ground.set_biome(_active_biome_id)
	AudioManager.set_biome_ambience(_active_biome_id)
	var sec_idx: int = clampi(int(m_entry.get("sector_index", 0)), 0, 2)
	var sec_cfg: Dictionary = _forest_ground.load_sector(sec_idx, _ysort_layer)
	_bind_active_fortress()
	_apply_sector_config(sec_cfg, false)
	_sync_ysort_depth_bands(true)

	# Full Campaign Carry-Over into the new mission!
	_titan_chassis.apply_campaign_carryover(carry.get("titan", {}) as Dictionary, { "coal": 55.0 if _active_twist == "low_fuel" else 100.0 }, Vector2(0.0, 0.0))
	_clear_all_combat_units()
	_restore_carried_soldiers(carry.get("soldiers", []) as Array)

	# Clear any previous Boss
	if _active_boss != null and is_instance_valid(_active_boss):
		_active_boss.queue_free()
		_active_boss = null

	if _world_hazards != null:
		_world_hazards.setup_mission_environment(
			_active_biome_id,
			_active_template,
			_active_twist,
			_titan_chassis.global_position,
			_forest_ground.get_gateway_world_pos()
		)

	# Three-way war spawns an extra warring rival skirmisher wave immediately
	if _active_twist == "three_way_war":
		_show_status_alert("THREE-WAY TITAN WAR! Rival factions are clashing across %s!" % _active_biome_id.replace("_", " ").capitalize())

	if bool(m_entry.get("boss", false)):
		var b_id: String = str(m_entry.get("boss_id", "warden_canopy"))
		var diff_scale: float = 1.0 + float(maxi(0, _campaign_mission_index - 1)) * 0.08
		_spawn_boss_warlord(b_id, diff_scale)
	elif _active_template == "hunt":
		_enemy_archetype_cycle = 3 # Force Stealth Ambusher for Hunt missions!
		_spawn_rival_titan("", Vector2(1.0, -0.25).normalized())
	else:
		_show_status_alert("Mission %d: %s [%s • AI Lv %d]" % [
			_campaign_mission_index,
			str(m_entry.get("title", "")),
			_active_template.to_upper(),
			_current_ai_level,
		])
	_update_mode_badge()
	_camera.focus_world_position(_titan_chassis.global_position, true)


func _spawn_boss_warlord(boss_id: String, diff_mult: float) -> void:
	if _active_boss != null and is_instance_valid(_active_boss):
		_active_boss.queue_free()
		_active_boss = null
	var defs_raw: Variant = _missions_master_cfg.get("boss_definitions", {})
	var defs: Dictionary = defs_raw if defs_raw is Dictionary else {}
	var b_def: Dictionary = defs.get(boss_id, {}) as Dictionary if defs.has(boss_id) else {}
	_active_boss = BossWarlordTitan.new()
	_ysort_layer.add_child(_active_boss)
	_active_boss.setup_boss(b_def, diff_mult, _titan_chassis.global_position + Vector2(1450.0, -120.0))
	if not _active_boss.boss_defeated.is_connected(_on_boss_defeated):
		_active_boss.boss_defeated.connect(_on_boss_defeated)
	_active_boss.part_destroyed.connect(func(pk: String, bname: String) -> void:
		_show_status_alert("Destroyed %s's %s!" % [bname, pk.replace("_", " ").to_upper()])
	)
	_active_boss.phase_changed.connect(func(_ph: int, _bn: String, callout: String) -> void:
		_show_status_alert(callout)
		_camera.add_shake(14.0)
	)
	_active_boss.signature_move_triggered.connect(func(bn: String, mv: String) -> void:
		_show_status_alert("BOSS SIGNATURE: %s unleashed %s!" % [bn, mv])
	)
	_show_status_alert("BOSS WARLORD ARRIVED: %s — Tap any Boss Part to focus fire!" % _active_boss.boss_name)


func _on_boss_defeated(boss_id: String, boss_name: String) -> void:
	_beaten_bosses[boss_id] = true
	_complete_current_campaign_mission("Defeated Warlord Boss: %s!" % boss_name)


func _complete_current_campaign_mission(summary_line: String) -> void:
	var m_cfg: Dictionary = _find_campaign_mission_by_index(_campaign_mission_index)
	var m_id: String = str(m_cfg.get("id", "m%d" % _campaign_mission_index))
	_completed_missions[m_id] = true

	var c_rew: float = float(m_cfg.get("reward_coal", 60.0))
	var s_rew: int = int(m_cfg.get("reward_steel", 12))
	var r_rew: int = int(m_cfg.get("reward_relics", 2))
	_titan_chassis.award_fortress_loot(c_rew, 20, 8, s_rew, r_rew)
	_lyra_bond = mini(100, _lyra_bond + 12)

	# Unlock regional unit & biome reward
	_unlocked_regions[_active_biome_id] = true
	var reg: Dictionary = _get_region_cfg(_active_biome_id)
	var unlock_u: String = str(reg.get("unlock_unit", "forest_ranger"))
	if not _unlocked_regional_units.has(unlock_u):
		_unlocked_regional_units.append(unlock_u)

	# Heal wounded heroes between missions
	for h in _named_heroes:
		h["wounded"] = false

	SaveManager.save_campaign_carryover(_serialize_campaign_carryover())
	SaveManager.save_slot(SaveManager.autosave_id, _serialize_game_state())

	if _debrief_overlay != null and _debrief_body_label != null:
		_debrief_body_label.text = "%s\n\n• Loot Earned: +%d Coal, +%d Steel, +%d Relics\n• Region Unlocked: %s (%s recruit unlocked!)\n• Lyra Bond: %d / 100 | Named Heroes: %d carried forward\n• Heart Furnace Beat: %s\n\nAll soldiers, heroes, deck buildings, weapons & upgrades carried forward!" % [
			summary_line,
			int(c_rew),
			s_rew,
			r_rew,
			str(reg.get("name", _active_biome_id)),
			unlock_u.replace("_", " ").capitalize(),
			_lyra_bond,
			_named_heroes.size(),
			str(m_cfg.get("chapter_story", "Your Heart Furnace pulses stronger with every conquered region.")),
		]
		_debrief_overlay.visible = true
	AudioManager.play_sfx("victory_fanfare")


func _open_ruin_log_modal(ruin_idx: int) -> void:
	if _ruin_overlay == null:
		return
	var logs_raw: Variant = _missions_master_cfg.get("ruin_logs", [])
	if not (logs_raw is Array) or (logs_raw as Array).is_empty():
		return
	var logs: Array = logs_raw as Array
	var entry: Dictionary = logs[ruin_idx % logs.size()] as Dictionary
	_ruin_title_label.text = str(entry.get("title", "Ancient Ruin Log"))
	_ruin_text_label.text = str(entry.get("text", ""))
	for ch in _ruin_choices_box.get_children():
		ch.queue_free()
	var choices_raw: Variant = entry.get("choices", [])
	if choices_raw is Array:
		for c in choices_raw as Array:
			if not (c is Dictionary):
				continue
			var cd: Dictionary = c as Dictionary
			var btn: Button = _make_modal_action_button(str(cd.get("label", "Inspect")), 520, 40)
			btn.pressed.connect(func() -> void:
				_ruin_overlay.visible = false
				_ruins_discovered_count += 1
				_titan_chassis.award_fortress_loot(float(cd.get("coal", 20)), 0, 0, int(cd.get("steel", 0)), int(cd.get("relics", 1)))
				_lyra_bond = mini(100, _lyra_bond + int(cd.get("bond", 8)))
				_show_status_alert("Ruin Fragment logged! Lyra Bond: %d/100" % _lyra_bond)
				if _active_template == "mystery" and _ruins_discovered_count >= 2:
					_complete_current_campaign_mission("Recovered 2 Ancient Memory Fragments!")
			)
			_ruin_choices_box.add_child(btn)
	_ruin_overlay.visible = true


func _handle_named_hero_fallen(hero_name: String) -> void:
	var st: Dictionary = _get_current_difficulty_stage()
	var permadeath: bool = bool(st.get("hero_permadeath", false))
	var wounds: bool = bool(st.get("hero_can_be_wounded", false))
	for i in range(_named_heroes.size() - 1, -1, -1):
		var h: Dictionary = _named_heroes[i]
		if str(h.get("name", "")) == hero_name:
			if permadeath:
				_named_heroes.remove_at(i)
				_show_status_alert("HARDCORE LOSS: Hero %s fell permanently in battle!" % hero_name)
			elif wounds:
				h["wounded"] = true
				_show_status_alert("HERO WOUNDED: %s was pulled back to recover!" % hero_name)
			break


func _tick_step4_world_and_boss(delta: float) -> void:
	if _lyra_ability_cooldown > 0.0:
		_lyra_ability_cooldown = maxf(0.0, _lyra_ability_cooldown - delta)

	if _world_hazards != null and is_instance_valid(_world_hazards):
		_world_hazards.tick_hazards(delta, _titan_chassis, _player_units, _enemy_units, _combat_vfx)
		if _weather_overlay != null and is_instance_valid(_weather_overlay):
			_weather_overlay.sync_weather(_world_hazards.current_weather, _world_hazards.is_night, _world_hazards._lightning_flash, delta)
		if _step4_weather_label != null and is_instance_valid(_step4_weather_label):
			_step4_weather_label.text = "AI %d • %s" % [_current_ai_level, _world_hazards.get_weather_status_text()]

	# Tick Multi-Part Boss Warlord Titan & let player Cannons/Turrets/Squads/Ram damage its targeted part!
	if _active_boss != null and is_instance_valid(_active_boss) and not _active_boss.is_dead:
		_active_boss.tick_boss(delta, _titan_chassis, _siege_assault_mgr, _combat_vfx)
		_boss_damage_tick -= delta
		if _boss_damage_tick <= 0.0:
			_boss_damage_tick = 1.0
			var dist: float = _titan_chassis.global_position.distance_to(_active_boss.global_position)
			var surge_m: float = _titan_chassis.get_heart_surge_damage_mult()
			if _titan_chassis.is_main_cannon_manned() and dist <= 1550.0:
				var c_dmg: int = int(round(56.0 * surge_m * (1.0 + _kill_streak_dmg_bonus)))
				_active_boss.take_part_damage(c_dmg, "", _combat_vfx)
				_combat_vfx.spawn_artillery_shell(_titan_chassis.get_main_cannon_world_pos(), _active_boss.get_part_world_pos(_active_boss.targeted_part), Color("#F4EFE6"), 115.0)
			for bldg in _titan_chassis._placed_buildings:
				if is_instance_valid(bldg) and bldg.is_turret and not bldg.is_disabled:
					if bldg.global_position.distance_to(_active_boss.global_position) <= bldg.turret_range_px + 240.0:
						var mult: float = 1.5 if bldg.building_id == "ballistae" else 1.0
						_active_boss.take_part_damage(int(round(float(bldg.turret_damage) * mult * surge_m)), "", _combat_vfx)
			for pu in _player_units:
				if is_instance_valid(pu) and not pu.is_dead and pu.global_position.distance_to(_active_boss.global_position) <= maxf(pu.attack_range, 280.0):
					_active_boss.take_part_damage(maxi(14, pu.attack_damage), "", _combat_vfx)
		if _titan_chassis.is_ram_charging and _titan_chassis.global_position.distance_to(_active_boss.global_position) <= 680.0:
			_titan_chassis.is_ram_charging = false
			_active_boss.take_part_damage(180, "legs", _combat_vfx)
			_camera.add_shake(18.0)


func _serialize_step4_state() -> Dictionary:
	return {
		"campaign_mission_index": _campaign_mission_index,
		"active_biome_id": _active_biome_id,
		"active_template": _active_template,
		"active_twist": _active_twist,
		"beaten_bosses": _beaten_bosses.keys(),
		"unlocked_regions": _unlocked_regions.keys(),
		"unlocked_regional_units": _unlocked_regional_units.duplicate(),
		"lyra_bond": _lyra_bond,
		"sandbox_mode": _sandbox_mode,
	}


func _restore_step4_state(raw: Variant) -> void:
	if not (raw is Dictionary):
		return
	var d: Dictionary = raw as Dictionary
	_campaign_mission_index = clampi(int(d.get("campaign_mission_index", 1)), 1, 24)
	_active_biome_id = str(d.get("active_biome_id", "timber_forest"))
	_active_template = str(d.get("active_template", "mystery"))
	_active_twist = str(d.get("active_twist", "none"))
	_lyra_bond = clampi(int(d.get("lyra_bond", 15)), 0, 100)
	_sandbox_mode = bool(d.get("sandbox_mode", false))
	_beaten_bosses.clear()
	var bb_raw: Variant = d.get("beaten_bosses", [])
	if bb_raw is Array:
		for bk in bb_raw as Array:
			_beaten_bosses[str(bk)] = true
	_unlocked_regions = { "timber_forest": true }
	var ur_raw: Variant = d.get("unlocked_regions", [])
	if ur_raw is Array:
		for rk in ur_raw as Array:
			_unlocked_regions[str(rk)] = true
	_unlocked_regional_units.clear()
	var uu_raw: Variant = d.get("unlocked_regional_units", [])
	if uu_raw is Array:
		for uk in uu_raw as Array:
			_unlocked_regional_units.append(str(uk))
	_sync_ai_and_stage_from_mission(_campaign_mission_index)


# ============================================================================
# VISUAL & HUD OVERHAUL: Concept-Art Dieselpunk Integrated HUD Layout
# ============================================================================

func _make_concept_panel(border_col: Color, pad_x: float = 10.0, pad_y: float = 6.0) -> PanelContainer:
	var panel := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#141518", 0.92)
	sb.border_color = border_col
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	panel.add_theme_stylebox_override("panel", sb)
	return panel


func _make_concept_bar(fill_col: Color, min_h: float = 7.0) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(180, min_h)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color("#0C0D10", 0.95)
	bg.border_color = Color("#C88A6B", 0.45)
	bg.set_border_width_all(1)
	bg.set_corner_radius_all(3)
	bar.add_theme_stylebox_override("background", bg)
	var fill := StyleBoxFlat.new()
	fill.bg_color = fill_col
	fill.set_corner_radius_all(3)
	bar.add_theme_stylebox_override("fill", fill)
	return bar


func _apply_concept_art_hud_overhaul() -> void:
	# ------------------------------------------------------------------
	# 1. TOP-LEFT: Bold LEVIATHAN Crest + 3 Clean Stacked Resource/Tier Cards
	# ------------------------------------------------------------------
	var top_left: Node = get_node_or_null("HudLayer/SafeAreaMargin/TopLeftHud")
	if top_left is VBoxContainer:
		var old_r1: Node = top_left.get_node_or_null("TopRow1")
		if old_r1 is Control:
			(old_r1 as Control).visible = false
		var old_r2: Node = top_left.get_node_or_null("TopRow2")
		if old_r2 is Control:
			(old_r2 as Control).visible = false

		var tl_box := VBoxContainer.new()
		tl_box.name = "ConceptTopLeftVBox"
		tl_box.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		tl_box.add_theme_constant_override("separation", 5)

		# Bold framed LEVIATHAN Title Crest
		var crest_panel := _make_concept_panel(Color("#C88A6B", 0.96), 12.0, 5.0)
		crest_panel.custom_minimum_size = Vector2(262, 0)
		var crest_row := HBoxContainer.new()
		crest_row.add_theme_constant_override("separation", 8)
		crest_panel.add_child(crest_row)

		var title_lbl := Label.new()
		title_lbl.text = "LEVIATHAN"
		title_lbl.add_theme_font_size_override("font_size", 24)
		title_lbl.add_theme_color_override("font_color", Color("#F4EFE6"))
		title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		crest_row.add_child(title_lbl)

		_hud_tier_crest_lbl = Label.new()
		_hud_tier_crest_lbl.text = "TIER 1"
		_hud_tier_crest_lbl.add_theme_font_size_override("font_size", 13)
		_hud_tier_crest_lbl.add_theme_color_override("font_color", Color("#C88A6B"))
		crest_row.add_child(_hud_tier_crest_lbl)
		tl_box.add_child(crest_panel)
		_camera.register_ui_blocker(crest_panel)

		# Card 1: Coal Fuel + Lumber & Planks
		var res1_panel := _make_concept_panel(Color("#C88A6B", 0.78), 10.0, 5.0)
		res1_panel.custom_minimum_size = Vector2(262, 0)
		var res1_v := VBoxContainer.new()
		res1_v.add_theme_constant_override("separation", 3)
		res1_panel.add_child(res1_v)

		_hud_coal_lumber_lbl = Label.new()
		_hud_coal_lumber_lbl.text = "COAL 100/100  •  L:0  P:0"
		_hud_coal_lumber_lbl.add_theme_font_size_override("font_size", 13)
		_hud_coal_lumber_lbl.add_theme_color_override("font_color", Color("#F4EFE6"))
		res1_v.add_child(_hud_coal_lumber_lbl)

		_hud_coal_bar = _make_concept_bar(Color("#E87A35"), 7.0)
		res1_v.add_child(_hud_coal_bar)
		tl_box.add_child(res1_panel)
		_camera.register_ui_blocker(res1_panel)

		# Card 2: Ore, Steel, Cores + Food & Morale
		var res2_panel := _make_concept_panel(Color("#C88A6B", 0.72), 10.0, 5.0)
		res2_panel.custom_minimum_size = Vector2(262, 0)
		var res2_v := VBoxContainer.new()
		res2_v.add_theme_constant_override("separation", 2)
		res2_panel.add_child(res2_v)

		_hud_ore_steel_lbl = Label.new()
		_hud_ore_steel_lbl.text = "ORE 0  •  STEEL 0  •  CORES 0"
		_hud_ore_steel_lbl.add_theme_font_size_override("font_size", 13)
		_hud_ore_steel_lbl.add_theme_color_override("font_color", Color("#F4EFE6"))
		res2_v.add_child(_hud_ore_steel_lbl)

		_hud_food_morale_lbl = Label.new()
		_hud_food_morale_lbl.text = "FOOD 100  •  MORALE 80%"
		_hud_food_morale_lbl.add_theme_font_size_override("font_size", 12)
		_hud_food_morale_lbl.add_theme_color_override("font_color", Color("#C88A6B"))
		res2_v.add_child(_hud_food_morale_lbl)
		tl_box.add_child(res2_panel)
		_camera.register_ui_blocker(res2_panel)

		# Card 3: War Walker Tier & Crew Cap Bar
		var tier_panel := _make_concept_panel(Color("#C88A6B", 0.72), 10.0, 5.0)
		tier_panel.custom_minimum_size = Vector2(262, 0)
		var tier_v := VBoxContainer.new()
		tier_v.add_theme_constant_override("separation", 3)
		tier_panel.add_child(tier_v)

		_hud_tier_lbl = Label.new()
		_hud_tier_lbl.text = "WAR WALKER T1  •  CREW 3/3"
		_hud_tier_lbl.add_theme_font_size_override("font_size", 12)
		_hud_tier_lbl.add_theme_color_override("font_color", Color("#F4EFE6"))
		tier_v.add_child(_hud_tier_lbl)

		_hud_tier_bar = _make_concept_bar(Color("#C88A6B"), 6.0)
		_hud_tier_bar.max_value = 3.0
		_hud_tier_bar.value = 1.0
		tier_v.add_child(_hud_tier_bar)
		tl_box.add_child(tier_panel)
		_camera.register_ui_blocker(tier_panel)

		top_left.add_child(tl_box)
		top_left.move_child(tl_box, 0)

	# ------------------------------------------------------------------
	# 2. TOP-CENTER: Clean LIVE TITAN BALANCE Bar + Single Compact Mission Pill
	# ------------------------------------------------------------------
	var top_center: Node = get_node_or_null("HudLayer/SafeAreaMargin/TopCenterHud")
	if top_center is VBoxContainer:
		var old_status_row: Node = top_center.get_node_or_null("TopCenterStatusRow")
		if old_status_row is Control:
			(old_status_row as Control).visible = false

		var bal_panel: Node = top_center.get_node_or_null("BalancePanel")
		if bal_panel is PanelContainer:
			var b_sb := StyleBoxFlat.new()
			b_sb.bg_color = Color("#141518", 0.92)
			b_sb.border_color = Color("#C88A6B", 0.95)
			b_sb.set_border_width_all(2)
			b_sb.set_corner_radius_all(6)
			b_sb.content_margin_left = 14.0
			b_sb.content_margin_right = 14.0
			b_sb.content_margin_top = 5.0
			b_sb.content_margin_bottom = 6.0
			(bal_panel as PanelContainer).add_theme_stylebox_override("panel", b_sb)
			var bal_vbox: Node = bal_panel.get_node_or_null("BalanceVBox")
			if bal_vbox is VBoxContainer:
				var title_bar := HBoxContainer.new()
				title_bar.add_theme_constant_override("separation", 10)
				var bal_title := Label.new()
				bal_title.text = "LIVE TITAN BALANCE"
				bal_title.add_theme_font_size_override("font_size", 12)
				bal_title.add_theme_color_override("font_color", Color("#C88A6B"))
				bal_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				title_bar.add_child(bal_title)

				_hud_load_lbl = Label.new()
				_hud_load_lbl.text = "LOAD: 0 / 120 WT"
				_hud_load_lbl.add_theme_font_size_override("font_size", 12)
				_hud_load_lbl.add_theme_color_override("font_color", Color("#F4EFE6", 0.9))
				title_bar.add_child(_hud_load_lbl)

				bal_vbox.add_child(title_bar)
				bal_vbox.move_child(title_bar, 0)

	# ------------------------------------------------------------------
	# 3. TOP-RIGHT: Red NEXT RAID WAVE Alert + Always-Visible Circular Mini-Radar + Compact Controls
	# ------------------------------------------------------------------
	var top_right: Node = get_node_or_null("HudLayer/SafeAreaMargin/TopRightHud")
	if top_right is VBoxContainer:
		var old_tr_row: Node = top_right.get_node_or_null("TopRightRow")
		var old_s4_row: Node = top_right.get_node_or_null("Step4CampaignRow")
		if old_tr_row is Control:
			(old_tr_row as Control).visible = false
		if old_s4_row is Control:
			(old_s4_row as Control).visible = false

		var tr_wrap := VBoxContainer.new()
		tr_wrap.name = "ConceptTopRightVBox"
		tr_wrap.size_flags_horizontal = Control.SIZE_SHRINK_END
		tr_wrap.add_theme_constant_override("separation", 6)

		# Row 1: Red NEXT RAID WAVE countdown box beside Always-Visible Circular Mini-Radar
		var radar_row := HBoxContainer.new()
		radar_row.size_flags_horizontal = Control.SIZE_SHRINK_END
		radar_row.add_theme_constant_override("separation", 8)
		tr_wrap.add_child(radar_row)

		var raid_col := VBoxContainer.new()
		raid_col.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		raid_col.add_theme_constant_override("separation", 5)
		radar_row.add_child(raid_col)

		_hud_raid_countdown_btn = Button.new()
		_hud_raid_countdown_btn.text = "NEXT RAID WAVE\n00:18"
		_hud_raid_countdown_btn.custom_minimum_size = Vector2(142, 60)
		_hud_raid_countdown_btn.focus_mode = Control.FOCUS_NONE
		_hud_raid_countdown_btn.add_theme_font_size_override("font_size", 13)
		_hud_raid_countdown_btn.add_theme_color_override("font_color", Color("#F4EFE6"))
		var r_norm := StyleBoxFlat.new()
		r_norm.bg_color = Color("#2C1414", 0.94)
		r_norm.border_color = Color("#D94A4A", 0.98)
		r_norm.set_border_width_all(2)
		r_norm.set_corner_radius_all(6)
		_hud_raid_countdown_btn.add_theme_stylebox_override("normal", r_norm)
		var r_hov := r_norm.duplicate() as StyleBoxFlat
		r_hov.bg_color = Color("#441C1C", 0.98)
		r_hov.border_color = Color("#F4EFE6", 0.95)
		_hud_raid_countdown_btn.add_theme_stylebox_override("hover", r_hov)
		_hud_raid_countdown_btn.pressed.connect(_on_summon_rival_pressed)
		raid_col.add_child(_hud_raid_countdown_btn)
		_camera.register_ui_blocker(_hud_raid_countdown_btn)

		# Move compact Step 1 FPS / Streak status row neatly underneath the Raid Wave alert box
		var s1_row: Node = top_right.get_node_or_null("Step1StatusRow")
		if s1_row != null and s1_row.get_parent() == top_right:
			top_right.remove_child(s1_row)
			raid_col.add_child(s1_row)

		# Always-visible Circular Mini-Radar directly in top-right corner
		if _radar_drawer_panel != null and is_instance_valid(_radar_drawer_panel):
			_radar_drawer_panel.visible = true
			var r_sb := StyleBoxFlat.new()
			r_sb.bg_color = Color("#141518", 0.94)
			r_sb.border_color = Color("#C88A6B", 0.96)
			r_sb.set_border_width_all(2)
			r_sb.set_corner_radius_all(72)
			r_sb.content_margin_left = 4.0
			r_sb.content_margin_right = 4.0
			r_sb.content_margin_top = 4.0
			r_sb.content_margin_bottom = 4.0
			_radar_drawer_panel.add_theme_stylebox_override("panel", r_sb)
			var rvbox: Node = _radar_drawer_panel.get_node_or_null("RadarVBox")
			if rvbox is VBoxContainer:
				for ch in rvbox.get_children():
					if ch != _radar_minimap and ch is Control:
						(ch as Control).visible = false
			if _radar_minimap != null and is_instance_valid(_radar_minimap):
				_radar_minimap.custom_minimum_size = Vector2(126, 126)
				_radar_minimap.set_active(true)
			if _radar_drawer_panel.get_parent() == top_right:
				top_right.remove_child(_radar_drawer_panel)
				radar_row.add_child(_radar_drawer_panel)
			_camera.register_ui_blocker(_radar_drawer_panel)

		# Row 2: Sleek 4-button brass strip (Campaign, 1x/2x, Sound, Pause)
		var ctrl_row := HBoxContainer.new()
		ctrl_row.size_flags_horizontal = Control.SIZE_SHRINK_END
		ctrl_row.add_theme_constant_override("separation", 6)
		tr_wrap.add_child(ctrl_row)

		var camp_btn: Button = _make_modal_action_button("Campaign", 104, 38)
		camp_btn.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui_click")
			_open_step4_hub_modal("campaign")
		)
		ctrl_row.add_child(camp_btn)
		_camera.register_ui_blocker(camp_btn)

		for reused_btn in [_speed_toggle_button, _mute_button, _pause_button]:
			if reused_btn != null and is_instance_valid(reused_btn):
				var p: Node = reused_btn.get_parent()
				if p != null:
					p.remove_child(reused_btn)
				reused_btn.custom_minimum_size = Vector2(46, 38)
				ctrl_row.add_child(reused_btn)
				_camera.register_ui_blocker(reused_btn)

		top_right.add_child(tr_wrap)
		top_right.move_child(tr_wrap, 0)

	# Keep Market, Comms & Missions accessible inside Pause modal so ZERO features are lost
	var pause_vbox: Node = get_node_or_null("HudLayer/PauseMenuOverlay/PauseCenter/PauseCard/PauseVBox")
	if pause_vbox is VBoxContainer:
		var cmd_row := HBoxContainer.new()
		cmd_row.name = "PauseQuickCommandRow"
		cmd_row.add_theme_constant_override("separation", 8)
		var mkt_btn: Button = _make_modal_action_button("Deck Market", 160, 38)
		mkt_btn.pressed.connect(func() -> void:
			_on_resume_pressed()
			_on_market_button_pressed()
		)
		cmd_row.add_child(mkt_btn)
		var com_btn: Button = _make_modal_action_button("Officer Comms", 160, 38)
		com_btn.pressed.connect(func() -> void:
			_on_resume_pressed()
			_on_comms_toggled(true)
		)
		cmd_row.add_child(com_btn)
		var mis_btn: Button = _make_modal_action_button("Campaign Hub", 148, 38)
		mis_btn.pressed.connect(func() -> void:
			_on_resume_pressed()
			_open_step4_hub_modal("campaign")
		)
		cmd_row.add_child(mis_btn)
		_pause_main_menu_button = _make_modal_action_button("Main Menu", 136, 38)
		_pause_main_menu_button.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui_click")
			_pause_overlay.visible = false
			_enter_main_menu()
		)
		cmd_row.add_child(_pause_main_menu_button)
		pause_vbox.add_child(cmd_row)
		pause_vbox.move_child(cmd_row, 4)

	# ------------------------------------------------------------------
	# 4. BOTTOM-CENTER: Framed BATTLE DEPLOYMENT Tray with 6 Illustrated UnitCardButtons
	# ------------------------------------------------------------------
	if _squad_dock_panel != null and is_instance_valid(_squad_dock_panel):
		var sd_sb := StyleBoxFlat.new()
		sd_sb.bg_color = Color("#141518", 0.94)
		sd_sb.border_color = Color("#C88A6B", 0.95)
		sd_sb.set_border_width_all(2)
		sd_sb.set_corner_radius_all(8)
		sd_sb.content_margin_left = 10.0
		sd_sb.content_margin_right = 10.0
		sd_sb.content_margin_top = 6.0
		sd_sb.content_margin_bottom = 6.0
		_squad_dock_panel.add_theme_stylebox_override("panel", sd_sb)

		var sq_vbox: Node = _squad_dock_panel.get_node_or_null("SquadVBox")
		if sq_vbox is VBoxContainer:
			var old_sq_btns: Node = sq_vbox.get_node_or_null("SquadButtons")
			if old_sq_btns is Control:
				(old_sq_btns as Control).visible = false
			var old_sky_row: Node = sq_vbox.get_node_or_null("SkyDrifterRow")
			if old_sky_row is Control:
				(old_sky_row as Control).visible = false

			# Add compact +Artisan & Extract buttons into SquadHeader so everything fits on 1 crisp header line
			var sq_hdr: Node = sq_vbox.get_node_or_null("SquadHeader")
			if sq_hdr is HBoxContainer:
				var art_chip: Button = _make_modal_action_button("+Artisan", 78, 28)
				art_chip.add_theme_font_size_override("font_size", 11)
				art_chip.pressed.connect(_on_recruit_artisan_pressed)
				sq_hdr.add_child(art_chip)
				_camera.register_ui_blocker(art_chip)

				var ext_chip: Button = _make_modal_action_button("Extract", 72, 28)
				ext_chip.add_theme_font_size_override("font_size", 11)
				ext_chip.pressed.connect(_on_quick_extract_pressed)
				sq_hdr.add_child(ext_chip)
				_camera.register_ui_blocker(ext_chip)

			# Add 6 illustrated dieselpunk portrait unit cards!
			var card_row := HBoxContainer.new()
			card_row.name = "BattleDeploymentCards"
			card_row.add_theme_constant_override("separation", 7)
			sq_vbox.add_child(card_row)

			var card_defs: Array[Dictionary] = [
				{ "id": "vanguard", "title": "VANGUARD", "cost": "10L", "pwr": 18, "col": Color("#C88A6B") },
				{ "id": "bulwark", "title": "BULWARK", "cost": "14L 2P", "pwr": 26, "col": Color("#8A9BAE") },
				{ "id": "rifleman", "title": "RANGER", "cost": "12L 2P", "pwr": 24, "col": Color("#5CCCE8") },
				{ "id": "breacher", "title": "SAPPER", "cost": "14L 4P", "pwr": 38, "col": Color("#F07A2A") },
				{ "id": "sky_drifter", "title": "DRIFTER", "cost": "14L 4P", "pwr": 34, "col": Color("#5CCCE8") },
				{ "id": "harpooner", "title": "HARPOON", "cost": "12L 3P", "pwr": 30, "col": Color("#D8A068") },
			]
			_hud_unit_cards.clear()
			for cd in card_defs:
				var uid: String = str(cd["id"])
				var card := UnitCardButton.new()
				card.configure_card(uid, str(cd["title"]), str(cd["cost"]), int(cd["pwr"]), cd["col"] as Color)
				card.custom_minimum_size = Vector2(90, 96)
				if uid == "sky_drifter":
					card.pressed.connect(_on_deploy_sky_drifter_pressed)
				else:
					card.pressed.connect(func() -> void: _on_recruit_pressed(uid))
				card_row.add_child(card)
				_camera.register_ui_blocker(card)
				_hud_unit_cards[uid] = card

	# ------------------------------------------------------------------
	# 5. BOTTOM-LEFT & BOTTOM-RIGHT: Clean Compact Corner Action Clusters
	# ------------------------------------------------------------------
	var bottom_left: Node = get_node_or_null("HudLayer/SafeAreaMargin/BottomLeftHud")
	if bottom_left is VBoxContainer and _build_drawer_toggle_button != null:
		var bl_act_row := HBoxContainer.new()
		bl_act_row.name = "ConceptBottomLeftActions"
		bl_act_row.add_theme_constant_override("separation", 6)
		var p_bl: Node = _build_drawer_toggle_button.get_parent()
		if p_bl != null:
			p_bl.remove_child(_build_drawer_toggle_button)
		_build_drawer_toggle_button.custom_minimum_size = Vector2(138, 46)
		bl_act_row.add_child(_build_drawer_toggle_button)

		var rep_btn: Button = _make_step1_action_button("Repair Deck", 124, 46)
		rep_btn.add_theme_font_size_override("font_size", 14)
		rep_btn.pressed.connect(_on_repair_parts_pressed)
		bl_act_row.add_child(rep_btn)
		_camera.register_ui_blocker(rep_btn)
		bottom_left.add_child(bl_act_row)

	# Compact Bottom-Right into 2 sleek side-by-side rows so it never collides with Navigator Lyra!
	var bottom_right: Node = get_node_or_null("HudLayer/SafeAreaMargin/BottomRightHud")
	if bottom_right is VBoxContainer:
		if _ram_charge_button != null and is_instance_valid(_ram_charge_button):
			_ram_charge_button.custom_minimum_size = Vector2(118, 42)
			_ram_charge_button.add_theme_font_size_override("font_size", 13)
			var s3_row: Node = bottom_right.get_node_or_null("Step3TitanActionsRow")
			if s3_row is HBoxContainer:
				var p_rc: Node = _ram_charge_button.get_parent()
				if p_rc != null:
					p_rc.remove_child(_ram_charge_button)
				s3_row.add_child(_ram_charge_button)
		if _anchor_button != null and is_instance_valid(_anchor_button):
			_anchor_button.custom_minimum_size = Vector2(242, 46)

	_update_concept_art_hud(1.0)


func _update_concept_art_hud(dt: float) -> void:
	_hud_refresh_accum += dt
	if _hud_refresh_accum < 0.15:
		return
	_hud_refresh_accum = 0.0
	if _titan_chassis == null or not is_instance_valid(_titan_chassis):
		return

	# Top-left clean cards
	if _hud_tier_crest_lbl != null:
		_hud_tier_crest_lbl.text = "TIER %d" % _titan_chassis.furnace_tier
	if _hud_coal_lumber_lbl != null:
		_hud_coal_lumber_lbl.text = "COAL %d/%d  •  L:%d  P:%d" % [
			ceili(_titan_chassis.coal),
			int(round(_titan_chassis.max_coal)),
			_titan_chassis.lumber,
			_titan_chassis.planks,
		]
	if _hud_coal_bar != null:
		_hud_coal_bar.max_value = maxf(1.0, _titan_chassis.max_coal)
		_hud_coal_bar.value = _titan_chassis.coal
	if _hud_ore_steel_lbl != null:
		_hud_ore_steel_lbl.text = "ORE %d  •  STEEL %d  •  CORES %d" % [
			_titan_chassis.ore,
			_titan_chassis.steel,
			_titan_chassis.relics,
		]
	if _hud_food_morale_lbl != null:
		_hud_food_morale_lbl.text = "FOOD %d/%d  •  MORALE %d%%" % [
			ceili(_titan_chassis.food),
			int(round(_titan_chassis.max_food)),
			int(round(_titan_chassis.morale)),
		]
	if _hud_tier_lbl != null:
		_hud_tier_lbl.text = "WAR WALKER T%d  •  CREW %d/%d" % [
			_titan_chassis.furnace_tier,
			_titan_chassis.worker_count,
			_titan_chassis.max_workers,
		]
	if _hud_tier_bar != null:
		_hud_tier_bar.value = clampf(float(_titan_chassis.furnace_tier), 1.0, 3.0)

	# Top-center load indicator
	if _hud_load_lbl != null:
		var total_wt: int = int(round(_titan_chassis.port_weight_tons + _titan_chassis.starboard_weight_tons))
		var cap_wt: int = int(round(maxf(40.0, _titan_chassis.max_imbalance_tons * 3.0)))
		_hud_load_lbl.text = "LOAD: %d / %d WT  •  DAY %d" % [total_wt, cap_wt, _expedition_day]

	# Top-right red NEXT RAID WAVE live countdown box
	if _hud_raid_countdown_btn != null:
		if _active_game_mode == "survival":
			var w_rem: int = maxi(0, ceili(_survival_timer))
			var w_m: int = int(floor(float(w_rem) / 60.0))
			var w_s: int = w_rem % 60
			if _survival_prep_active:
				_hud_raid_countdown_btn.text = "PREP PHASE\nWAVE 1 IN %02d:%02d" % [w_m, w_s]
			elif _enemy_titan != null and is_instance_valid(_enemy_titan):
				_hud_raid_countdown_btn.text = "WAVE %d BOSS\nNEXT %02d:%02d" % [_survival_wave, w_m, w_s]
			else:
				_hud_raid_countdown_btn.text = "SURVIVAL W%d\nNEXT %02d:%02d" % [_survival_wave, w_m, w_s]
		elif _enemy_titan != null and is_instance_valid(_enemy_titan):
			_hud_raid_countdown_btn.text = "RAID ACTIVE!\nENGAGE RIVAL"
		elif _scout_warning_active:
			var sec_rem: int = maxi(0, ceili(_scout_warning_timer))
			_hud_raid_countdown_btn.text = "INCOMING RAID!\n00:%02d" % sec_rem
		else:
			var rem_day: int = maxi(0, ceili(_day_duration_sec - _day_elapsed_sec))
			var mins: int = int(floor(float(rem_day) / 60.0))
			var secs: int = rem_day % 60
			_hud_raid_countdown_btn.text = "NEXT RAID WAVE\n%02d:%02d" % [mins, secs]

	if _active_game_mode == "survival":
		_update_mode_badge()

	# Update live active squad counts on our 6 illustrated UnitCardButtons
	if not _hud_unit_cards.is_empty():
		var counts: Dictionary = {}
		for u in _player_units:
			if is_instance_valid(u) and not u.is_dead:
				var ut: String = u.unit_type
				counts[ut] = int(counts.get(ut, 0)) + 1
		for uid in _hud_unit_cards.keys():
			var card: UnitCardButton = _hud_unit_cards[uid] as UnitCardButton
			if card != null and is_instance_valid(card):
				card.set_active_count(int(counts.get(uid, 0)))


# ============================================================================
# MAIN MENU ARCHITECTURE & DISTINCT GAME MODES (Campaign / Normal / Survival)
# ============================================================================

func _setup_main_menu_and_mode_ui() -> void:
	var hud_layer: Node = get_node_or_null("HudLayer")
	if hud_layer == null:
		return

	var top_center: Node = get_node_or_null("HudLayer/SafeAreaMargin/TopCenterHud")
	if top_center is VBoxContainer:
		var mode_panel := _make_step1_badge_panel(Color("#C88A6B", 0.85))
		mode_panel.name = "ModeBadgePanel"
		_mode_badge_label = Label.new()
		_mode_badge_label.text = "CAMPAIGN  •  TIMBER FOREST"
		_mode_badge_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_mode_badge_label.add_theme_font_size_override("font_size", 13)
		_mode_badge_label.add_theme_color_override("font_color", Color("#F4EFE6"))
		mode_panel.add_child(_mode_badge_label)
		top_center.add_child(mode_panel)
		top_center.move_child(mode_panel, 0)

	var result_vbox: Node = get_node_or_null("HudLayer/BattleResultOverlay/ResultCenter/ResultCard/ResultVBox")
	if result_vbox is VBoxContainer and (_result_main_menu_button == null or not is_instance_valid(_result_main_menu_button)):
		_result_main_menu_button = _make_modal_action_button("Return to Main Menu", 240, 44)
		_result_main_menu_button.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui_click")
			_battle_result_overlay.visible = false
			_enter_main_menu()
		)
		result_vbox.add_child(_result_main_menu_button)

	if _main_menu_overlay == null or not is_instance_valid(_main_menu_overlay):
		_main_menu_overlay = MainMenuOverlay.new()
		_main_menu_overlay.name = "MainMenuOverlay"
		hud_layer.add_child(_main_menu_overlay)
		var safe_area: Node = hud_layer.get_node_or_null("SafeAreaMargin")
		var insert_idx: int = clampi((safe_area.get_index() + 1) if safe_area != null else 1, 0, hud_layer.get_child_count() - 1)
		hud_layer.move_child(_main_menu_overlay, insert_idx)
		if _camera != null and is_instance_valid(_camera):
			_camera.register_ui_blocker(_main_menu_overlay)
		if not _main_menu_overlay.campaign_continue_requested.is_connected(_on_menu_campaign_continue):
			_main_menu_overlay.campaign_continue_requested.connect(_on_menu_campaign_continue)
		if not _main_menu_overlay.campaign_new_requested.is_connected(_on_menu_campaign_new):
			_main_menu_overlay.campaign_new_requested.connect(_on_menu_campaign_new)
		if not _main_menu_overlay.campaign_missions_requested.is_connected(_on_menu_campaign_missions):
			_main_menu_overlay.campaign_missions_requested.connect(_on_menu_campaign_missions)
		if not _main_menu_overlay.normal_start_requested.is_connected(_start_normal_mode):
			_main_menu_overlay.normal_start_requested.connect(_start_normal_mode)
		if not _main_menu_overlay.survival_start_requested.is_connected(_start_survival_mode):
			_main_menu_overlay.survival_start_requested.connect(_start_survival_mode)
		if not _main_menu_overlay.open_settings_requested.is_connected(_on_menu_settings_requested):
			_main_menu_overlay.open_settings_requested.connect(_on_menu_settings_requested)


func _teardown_active_battle_state() -> void:
	Engine.time_scale = 1.0
	_hit_stop_timer = 0.0
	_slowmo_timer = 0.0
	_battle_active = false
	_fortress_siege_active = false
	_rival_spawned = false
	_scout_warning_active = false
	_scout_warning_timer = 0.0
	_kill_streak_count = 0
	_kill_streak_timer = 0.0
	_kill_streak_dmg_bonus = 0.0
	_survival_prep_active = false
	_pending_advance_chapter_from_result = false
	AudioManager.set_boiler_fuel_burn(0.0)
	AudioManager.set_hull_tilt(0.0)
	AudioManager.set_combat_music_intensity(false)
	AudioManager.set_music_state("calm")
	_hud_tick_accum = 0.0
	if _streak_panel != null and is_instance_valid(_streak_panel):
		_streak_panel.visible = false

	_clear_build_selection()
	_stop_fortress_siege()
	_clear_all_combat_units()
	_clear_supply_posts()

	if _siege_assault_mgr != null and is_instance_valid(_siege_assault_mgr):
		_siege_assault_mgr.clear_all()
	if _combat_vfx != null and is_instance_valid(_combat_vfx):
		_combat_vfx.reset_all()
	if _speech_bubbles != null and is_instance_valid(_speech_bubbles):
		_speech_bubbles.clear_all()
	if _harpoon_bridge != null and is_instance_valid(_harpoon_bridge):
		_harpoon_bridge.reset_grapple()
	if _world_hazards != null and is_instance_valid(_world_hazards):
		_world_hazards.reset_all()
	if _weather_overlay != null and is_instance_valid(_weather_overlay):
		_weather_overlay.sync_weather("clear", false, 0.0, 1.0)
	if _enemy_lord != null and is_instance_valid(_enemy_lord):
		_enemy_lord.reset_lord()
	if _enemy_titan != null and is_instance_valid(_enemy_titan):
		_enemy_titan.queue_free()
		_enemy_titan = null
	if _active_boss != null and is_instance_valid(_active_boss):
		_active_boss.queue_free()
		_active_boss = null
	if _titan_chassis != null and is_instance_valid(_titan_chassis):
		_titan_chassis.reset_transient_state()
	if _destination_marker != null and is_instance_valid(_destination_marker):
		_destination_marker.hide_marker()
	if _fire_harpoons_button != null and is_instance_valid(_fire_harpoons_button):
		_fire_harpoons_button.visible = false
	if _siege_ramp_button != null and is_instance_valid(_siege_ramp_button):
		_siege_ramp_button.visible = false
	if _scout_alert_panel != null and is_instance_valid(_scout_alert_panel):
		_scout_alert_panel.visible = false
	if _highlight_pulse_layer != null and is_instance_valid(_highlight_pulse_layer):
		_highlight_pulse_layer.clear_target()

	for ov in [
		_battle_result_overlay,
		_sector_gateway_overlay,
		_outpost_overlay,
		_comms_overlay,
		_market_overlay,
		_mission_select_overlay,
		_pause_overlay,
		_step4_modal_overlay,
		_debrief_overlay,
		_boss_prompt_overlay,
		_ruin_overlay,
	]:
		if ov != null and is_instance_valid(ov):
			ov.visible = false


func _enter_main_menu() -> void:
	_teardown_active_battle_state()
	_in_main_menu = true
	var tree: SceneTree = get_tree()
	if tree != null:
		tree.paused = true
	_apply_sim_speed()
	AudioManager.set_menu_mode(true)

	var has_save: bool = SaveManager.slot_exists(SaveManager.autosave_id)
	var active_m: Dictionary = _get_active_mission_cfg()
	var m_title: String = str(active_m.get("title", "First Smoke & Timber"))
	if has_save:
		var slot_sum: Dictionary = SaveManager.get_slot_summary(SaveManager.autosave_id)
		var s_code: String = str(slot_sum.get("mission_code", ""))
		if not s_code.is_empty():
			m_title = "%s (%s)" % [m_title, s_code]
	var summary: Dictionary = {
		"has_campaign_save": has_save,
		"completed_missions": _completed_missions.size(),
		"active_mission_name": m_title,
		"mode_records": SaveManager.get_mode_records(),
	}
	if _main_menu_overlay != null and is_instance_valid(_main_menu_overlay):
		_main_menu_overlay.refresh_state(summary)
		_main_menu_overlay.visible = true
	_update_mode_badge()


func _on_menu_campaign_continue() -> void:
	AudioManager.play_sfx("ui_click")
	if SaveManager.slot_exists(SaveManager.autosave_id):
		var loaded: Dictionary = SaveManager.load_slot(SaveManager.autosave_id)
		if not loaded.is_empty():
			_teardown_active_battle_state()
			_in_main_menu = false
			_active_game_mode = "campaign"
			if _main_menu_overlay != null and is_instance_valid(_main_menu_overlay):
				_main_menu_overlay.visible = false
			_restore_game_state(loaded)
			if _forest_ground != null and is_instance_valid(_forest_ground):
				_forest_ground.set_biome(_active_biome_id)
			var tree: SceneTree = get_tree()
			if tree != null:
				tree.paused = false
			AudioManager.set_menu_mode(false)
			AudioManager.set_biome_ambience(_active_biome_id)
			_apply_sim_speed()
			_update_mode_badge()
			_show_status_alert("Resumed Campaign Autosave")
			return
	_on_menu_campaign_new()


func _on_menu_campaign_new() -> void:
	_teardown_active_battle_state()
	_in_main_menu = false
	_active_game_mode = "campaign"
	_sandbox_mode = false
	_completed_missions.clear()
	_reward_claimed_missions.clear()
	_beaten_bosses.clear()
	_unlocked_regions = { "timber_forest": true }
	_unlocked_regional_units.clear()
	_named_heroes.clear()
	_lyra_bond = 15
	_campaign_mission_index = 1
	_active_biome_id = "timber_forest"
	_active_mission_id = "mission_1"
	_launch_mission("mission_1")
	var tree: SceneTree = get_tree()
	if tree != null:
		tree.paused = false
	AudioManager.set_menu_mode(false)
	_apply_sim_speed()
	_update_mode_badge()


func _on_menu_campaign_missions() -> void:
	AudioManager.play_sfx("ui_click")
	_open_mission_select_modal()


func _on_menu_settings_requested() -> void:
	AudioManager.play_sfx("ui_click")
	_open_pause_menu()


func _get_biome_sector_index(biome_id: String) -> int:
	match biome_id:
		"cinder_ridge", "ash_desert":
			return 1
		"iron_wastes", "glacial_ridge":
			return 2
		_:
			return 0


func _get_biome_display_name(biome_id: String) -> String:
	return biome_id.replace("_", " ").capitalize()


func _start_normal_mode(biome_id: String) -> void:
	AudioManager.play_sfx("ui_click")
	_teardown_active_battle_state()
	_in_main_menu = false
	_active_game_mode = "normal"
	_sandbox_mode = false
	if _main_menu_overlay != null and is_instance_valid(_main_menu_overlay):
		_main_menu_overlay.visible = false
	_active_biome_id = biome_id if not biome_id.is_empty() else "timber_forest"

	var norm_raw: Variant = _game_modes_cfg.get("normal", {})
	var norm_cfg: Dictionary = norm_raw if norm_raw is Dictionary else {}
	var start_raw: Variant = norm_cfg.get("starting_state", {})
	var start_cfg: Dictionary = start_raw if start_raw is Dictionary else {}
	var sec_idx: int = clampi(_get_biome_sector_index(_active_biome_id), 0, 2)
	var ai_lv: int = int(norm_cfg.get("ai_level", 3))
	var diff_m: float = float(norm_cfg.get("difficulty_multiplier", 1.15))
	var f_scale: float = float(norm_cfg.get("fortress_scale", 1.0))
	_current_ai_level = ai_lv
	_current_stage_id = "fair"
	if _forest_ground != null and is_instance_valid(_forest_ground):
		_forest_ground.set_biome(_active_biome_id)
		_forest_ground.set_chapter_fortress_scaling(diff_m, f_scale)
	var sec_cfg: Dictionary = _forest_ground.load_sector(sec_idx, _ysort_layer)
	_bind_active_fortress()
	_titan_chassis.apply_mission_start_state(start_cfg, _forest_ground.sector_spawn_pos)
	_apply_sector_config(sec_cfg, true)
	_expedition_day = 1
	_day_elapsed_sec = 0.0
	_mission_enemies_defeated = 0
	_rival_spawned = false
	_last_titan_pos = _titan_chassis.global_position
	_sync_ysort_depth_bands(true)

	_camera.focus_world_position(_deck_grid.get_grid_center_global(), true)
	_update_day_badge()
	_refresh_scout_alert_banner()
	_update_furnace_tier_badge()
	_refresh_floor_selector()
	_update_logistics_hud()
	_update_squad_dock_labels()
	_update_outpost_proximity()
	_update_fortress_siege_proximity()
	_update_mode_badge()
	if _radar_minimap != null and is_instance_valid(_radar_minimap):
		_radar_minimap.refresh_now()
	if _guide_advisor != null and is_instance_valid(_guide_advisor):
		_guide_advisor.set_expanded(false)

	var tree: SceneTree = get_tree()
	if tree != null:
		tree.paused = false
	AudioManager.set_menu_mode(false)
	AudioManager.set_biome_ambience(_active_biome_id)
	_apply_sim_speed()
	_save_checkpoint()
	_show_status_alert("Normal Skirmish (%s): Destroy the Enemy Keep or Rival Titan!" % _get_biome_display_name(_active_biome_id))


func _start_survival_mode(biome_id: String) -> void:
	AudioManager.play_sfx("ui_click")
	_teardown_active_battle_state()
	_in_main_menu = false
	_active_game_mode = "survival"
	_sandbox_mode = false
	if _main_menu_overlay != null and is_instance_valid(_main_menu_overlay):
		_main_menu_overlay.visible = false
	_active_biome_id = biome_id if not biome_id.is_empty() else "timber_forest"

	var surv_raw: Variant = _game_modes_cfg.get("survival", {})
	var surv_cfg: Dictionary = surv_raw if surv_raw is Dictionary else {}
	var start_raw: Variant = surv_cfg.get("starting_state", {})
	var start_cfg: Dictionary = start_raw if start_raw is Dictionary else {}
	var sec_idx: int = clampi(_get_biome_sector_index(_active_biome_id), 0, 2)
	_current_ai_level = 4
	_current_stage_id = "fair"
	if _forest_ground != null and is_instance_valid(_forest_ground):
		_forest_ground.set_biome(_active_biome_id)
		_forest_ground.set_chapter_fortress_scaling(1.1, 1.05)
	var sec_cfg: Dictionary = _forest_ground.load_sector(sec_idx, _ysort_layer)

	_survival_wave = 0
	_survival_score = 0
	_survival_kills = 0
	_survival_titans_defeated = 0
	_survival_prep_active = true
	_survival_timer = maxf(6.0, float(surv_cfg.get("prep_sec", 16.0)))
	_bind_active_fortress()
	_titan_chassis.apply_mission_start_state(start_cfg, _forest_ground.sector_spawn_pos)
	_apply_sector_config(sec_cfg, false)
	_rival_spawned = true
	_auto_spawn_timer = 9999.0
	_expedition_day = 1
	_day_elapsed_sec = 0.0
	_last_titan_pos = _titan_chassis.global_position
	_sync_ysort_depth_bands(true)

	_camera.focus_world_position(_deck_grid.get_grid_center_global(), true)
	_update_day_badge()
	_refresh_scout_alert_banner()
	_update_furnace_tier_badge()
	_refresh_floor_selector()
	_update_logistics_hud()
	_update_squad_dock_labels()
	_update_outpost_proximity()
	_update_fortress_siege_proximity()
	_update_mode_badge()
	if _radar_minimap != null and is_instance_valid(_radar_minimap):
		_radar_minimap.refresh_now()
	if _guide_advisor != null and is_instance_valid(_guide_advisor):
		_guide_advisor.set_expanded(false)

	var tree: SceneTree = get_tree()
	if tree != null:
		tree.paused = false
	AudioManager.set_menu_mode(false)
	AudioManager.set_biome_ambience(_active_biome_id)
	_apply_sim_speed()
	_save_checkpoint()
	_show_status_alert("SURVIVAL (%s): Build defenses! Wave 1 arrives in %ds!" % [_get_biome_display_name(_active_biome_id), ceili(_survival_timer)])


func _tick_survival_mode(delta: float) -> void:
	_auto_spawn_timer = 9999.0
	_survival_timer -= delta
	if _survival_timer > 0.0:
		return

	_survival_prep_active = false
	_survival_wave += 1
	var surv_raw: Variant = _game_modes_cfg.get("survival", {})
	var surv_cfg: Dictionary = surv_raw if surv_raw is Dictionary else {}
	var base_interval: float = maxf(12.0, float(surv_cfg.get("wave_interval_sec", 28.0)))
	_survival_timer = maxf(14.0, base_interval - float(maxi(0, _survival_wave - 1)) * 0.4)

	if _survival_wave > 1:
		var wave_pts: int = int(surv_cfg.get("score_per_wave", 250))
		_survival_score += wave_pts
		var drop_raw: Variant = surv_cfg.get("wave_supply_drop", {})
		if drop_raw is Dictionary and _titan_chassis != null and is_instance_valid(_titan_chassis):
			var drop: Dictionary = drop_raw as Dictionary
			for rk in drop.keys():
				_titan_chassis.add_resource_amount(str(rk), float(drop[rk]), false)
			AudioManager.play_sfx("salvage_collect", 0.85)

	var scale_mult: float = 1.0 + float(maxi(0, _survival_wave - 1)) * float(surv_cfg.get("scale_per_wave", 0.16))
	var base_n: int = maxi(2, int(surv_cfg.get("base_enemies_per_wave", 4)))
	var add_n: int = maxi(1, int(surv_cfg.get("enemies_added_per_wave", 2)))
	var count_n: int = mini(22, base_n + (_survival_wave - 1) * add_n)
	var boss_every: int = maxi(2, int(surv_cfg.get("boss_every_n_waves", 3)))

	var wave_angle: float = randf_range(0.0, TAU)
	var wave_dir := Vector2(cos(wave_angle), sin(wave_angle))
	var raider_pool: Array[String] = ["vanguard", "rifleman", "bulwark", "breacher", "harpooner"]
	var titan_pos: Vector2 = _titan_chassis.global_position if (_titan_chassis != null and is_instance_valid(_titan_chassis)) else Vector2.ZERO
	for i in range(count_n):
		var u_type: String = raider_pool[(i + _survival_wave) % raider_pool.size()]
		var spread_a: float = wave_angle + randf_range(-0.55, 0.55)
		var spawn_dist: float = randf_range(760.0, 1020.0)
		var spawn_pos: Vector2 = titan_pos + Vector2(cos(spread_a) * spawn_dist, sin(spread_a) * spawn_dist * 0.68)
		_spawn_survival_raider(u_type, spawn_pos, scale_mult)

	if _survival_wave % boss_every == 0 and (_enemy_titan == null or not is_instance_valid(_enemy_titan)):
		_spawn_rival_titan("", wave_dir)

	AudioManager.play_sfx("wave_horn", 1.0)
	if _camera != null and is_instance_valid(_camera):
		_camera.add_shake(7.0)
	_update_mode_badge()
	_show_status_alert("SURVIVAL WAVE %d INCOMING! (%d Raiders • x%.2f Power)" % [_survival_wave, count_n, scale_mult])


func _spawn_survival_raider(unit_type: String, world_pos: Vector2, scale_mult: float) -> void:
	if _ysort_layer == null or not is_instance_valid(_ysort_layer):
		return
	var cfg_raw: Variant = _combat_units_cfg.get(unit_type, {})
	var cfg: Dictionary = cfg_raw if cfg_raw is Dictionary else {}
	var unit := CombatUnit.new()
	unit.global_position = world_pos
	_ysort_layer.add_child(unit)
	unit.setup(unit_type, CombatUnit.Team.ENEMY, cfg, _combat_colors)
	unit.z_index = 15
	unit.apply_day_scaling(scale_mult, scale_mult)
	if not unit.died.is_connected(_on_combat_unit_died):
		unit.died.connect(_on_combat_unit_died)
	_enemy_units.append(unit)


func _tick_ground_world_hazards(delta: float) -> void:
	if _forest_ground == null or not is_instance_valid(_forest_ground):
		return
	var ground_actors: Array = []
	for pu in _player_units:
		if is_instance_valid(pu) and not pu.is_dead:
			ground_actors.append(pu)
	for eu in _enemy_units:
		if is_instance_valid(eu) and not eu.is_dead:
			ground_actors.append(eu)
	if _titan_chassis != null and is_instance_valid(_titan_chassis):
		for pw in _titan_chassis.get_active_workers():
			if is_instance_valid(pw) and not pw.is_dead:
				ground_actors.append(pw)
	if _enemy_lord != null and is_instance_valid(_enemy_lord):
		for ew_raw in _enemy_lord.get_active_enemy_workers():
			var ew: EnemyWorker = ew_raw as EnemyWorker
			if ew != null and is_instance_valid(ew) and not ew.is_dead:
				ground_actors.append(ew)
	_forest_ground.tick_world_hazards(delta, ground_actors, _combat_vfx)


func _update_mode_badge() -> void:
	if _mode_badge_label == null or not is_instance_valid(_mode_badge_label):
		return
	var b_name: String = _get_biome_display_name(_active_biome_id).to_upper()
	if _active_game_mode == "survival":
		var rem_s: int = maxi(0, ceili(_survival_timer))
		_mode_badge_label.text = "SURVIVAL  •  WAVE %d  •  SCORE %d  •  KILLS %d  •  NEXT %ds  •  %s" % [
			_survival_wave,
			_survival_score,
			_survival_kills,
			rem_s,
			b_name,
		]
		_mode_badge_label.add_theme_color_override("font_color", Color("#E87A3E"))
	elif _active_game_mode == "normal":
		_mode_badge_label.text = "NORMAL SKIRMISH  •  %s  •  STANDARD PACING" % b_name
		_mode_badge_label.add_theme_color_override("font_color", Color("#8AC8A0"))
	else:
		var act_m: Dictionary = _get_active_mission_cfg()
		var m_code: String = str(act_m.get("code", "M1"))
		_mode_badge_label.text = "CAMPAIGN  •  %s  •  %s" % [m_code, b_name]
		_mode_badge_label.add_theme_color_override("font_color", Color("#F4EFE6"))
