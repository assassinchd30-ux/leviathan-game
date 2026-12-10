extends Node2D

const ENEMY_CONFIG_PATH: String = "res://data/enemy_titan_config.json"

@onready var _background: ColorRect = $BackgroundLayer/Background
@onready var _forest_ground: TimberForestGround = $World/TimberForestGround
@onready var _destination_marker: DestinationMarker = $World/DestinationMarker
@onready var _ysort_layer: Node2D = $World/YSortLayer
@onready var _titan_chassis: TitanChassis = $World/YSortLayer/TitanChassis
@onready var _deck_grid: IsoDeckGrid = $World/YSortLayer/TitanChassis/IsoDeckGrid
@onready var _deck_buildings: Node2D = $World/YSortLayer/TitanChassis/IsoDeckGrid/DeckBuildings
@onready var _harpoon_bridge: HarpoonBridge = $World/YSortLayer/HarpoonBridge
@onready var _camera: CameraController = $Camera2D
@onready var _safe_area_margin: SafeAreaMargin = $HudLayer/SafeAreaMargin
@onready var _coal_value_label: Label = $HudLayer/SafeAreaMargin/TopLeftHud/TopRow/CoalPanel/CoalVBox/CoalHeader/CoalValueLabel
@onready var _coal_bar: ProgressBar = $HudLayer/SafeAreaMargin/TopLeftHud/TopRow/CoalPanel/CoalVBox/CoalBar
@onready var _lumber_value_label: Label = $HudLayer/SafeAreaMargin/TopLeftHud/TopRow/LumberPanel/LumberVBox/LumberValueLabel
@onready var _planks_value_label: Label = $HudLayer/SafeAreaMargin/TopLeftHud/TopRow/PlanksPanel/PlanksVBox/PlanksValueLabel
@onready var _tile_coord_label: Label = $HudLayer/SafeAreaMargin/TopLeftHud/TopRow/TileCoordPanel/TileCoordLabel
@onready var _status_alert_panel: PanelContainer = $HudLayer/SafeAreaMargin/TopLeftHud/StatusAlertPanel
@onready var _status_alert_label: Label = $HudLayer/SafeAreaMargin/TopLeftHud/StatusAlertPanel/StatusAlertLabel
@onready var _port_weight_label: Label = $HudLayer/SafeAreaMargin/BalancePanel/BalanceVBox/BalanceHeader/PortWeightLabel
@onready var _balance_status_label: Label = $HudLayer/SafeAreaMargin/BalancePanel/BalanceVBox/BalanceHeader/BalanceStatusLabel
@onready var _starboard_weight_label: Label = $HudLayer/SafeAreaMargin/BalancePanel/BalanceVBox/BalanceHeader/StarboardWeightLabel
@onready var _balance_meter_bar: BalanceMeterBar = $HudLayer/SafeAreaMargin/BalancePanel/BalanceVBox/BalanceMeterBar
@onready var _summon_rival_button: Button = $HudLayer/SafeAreaMargin/SummonRivalButton
@onready var _build_sawmill_button: Button = $HudLayer/SafeAreaMargin/BottomLeftHud/BuildSawmillButton
@onready var _demolish_button: Button = $HudLayer/SafeAreaMargin/BottomLeftHud/DemolishButton
@onready var _fire_harpoons_button: Button = $HudLayer/SafeAreaMargin/BottomRightHud/FireHarpoonsButton
@onready var _anchor_button: Button = $HudLayer/SafeAreaMargin/BottomRightHud/AnchorButton

var _alert_tween: Tween = null
var _build_mode: bool = false
var _demolish_mode: bool = false

var _enemy_config: Dictionary = {}
var _enemy_titan: EnemyTitan = null
var _patrol_spawn_distance: float = 2150.0
var _auto_spawn_timer: float = 12.0
var _rival_spawned: bool = false
var _harpoon_range_gap: float = 620.0
var _harpoon_ring_color: Color = Color("#C88A6B", 0.28)


func _ready() -> void:
	_load_enemy_config()

	_background.color = _deck_grid.background_color
	_tile_coord_label.add_theme_color_override("font_color", _deck_grid.label_text_color)
	_safe_area_margin.set_base_padding(_deck_grid.safe_area_padding)

	_forest_ground.spawn_tree_clusters(_ysort_layer)
	_titan_chassis.mount_deck(_deck_grid, _deck_buildings)
	_titan_chassis.set_worker_container(_ysort_layer)
	_titan_chassis.set_forest_ground(_forest_ground)
	_harpoon_bridge.configure(_enemy_config)

	_camera.focus_world_position(_deck_grid.get_grid_center_global(), true)
	_camera.register_ui_blocker(_anchor_button)
	_camera.register_ui_blocker(_fire_harpoons_button)
	_camera.register_ui_blocker(_summon_rival_button)
	_camera.register_ui_blocker(_build_sawmill_button)
	_camera.register_ui_blocker(_demolish_button)
	_camera.short_tap.connect(_on_camera_short_tap)
	_camera.pointer_hover.connect(_on_camera_pointer_hover)

	_deck_grid.active_tile_changed.connect(_on_active_tile_changed)
	_titan_chassis.coal_changed.connect(_on_coal_changed)
	_titan_chassis.lumber_changed.connect(_on_lumber_changed)
	_titan_chassis.planks_changed.connect(_on_planks_changed)
	_titan_chassis.balance_changed.connect(_on_balance_changed)
	_titan_chassis.out_of_coal.connect(_on_out_of_coal)
	_titan_chassis.destination_reached.connect(_on_destination_reached)
	_titan_chassis.movement_halted.connect(_on_movement_halted)
	_titan_chassis.walk_blocked_anchored.connect(_on_walk_blocked_anchored)
	_titan_chassis.walk_blocked_grappled.connect(_on_walk_blocked_grappled)
	_titan_chassis.area_cleared.connect(_on_area_cleared)
	_titan_chassis.anchor_state_changed.connect(_on_anchor_state_changed)
	_harpoon_bridge.bridge_locked.connect(_on_bridge_locked)

	_anchor_button.pressed.connect(_on_anchor_button_pressed)
	_fire_harpoons_button.pressed.connect(_on_fire_harpoons_pressed)
	_summon_rival_button.pressed.connect(_on_summon_rival_pressed)
	_build_sawmill_button.toggled.connect(_on_build_sawmill_toggled)
	_demolish_button.toggled.connect(_on_demolish_toggled)

	_status_alert_panel.visible = false
	_fire_harpoons_button.visible = false
	_update_build_button_labels()
	_on_active_tile_changed(_deck_grid.active_tile)
	_on_coal_changed(_titan_chassis.coal, _titan_chassis.max_coal)
	_on_lumber_changed(_titan_chassis.lumber)
	_on_planks_changed(_titan_chassis.planks)
	_on_balance_changed(0.0, 0.0, 0.0, 0.0)
	_on_anchor_state_changed(_titan_chassis.anchor_state)


func _load_enemy_config() -> void:
	if FileAccess.file_exists(ENEMY_CONFIG_PATH):
		var file := FileAccess.open(ENEMY_CONFIG_PATH, FileAccess.READ)
		if file != null:
			var parsed: Variant = JSON.parse_string(file.get_as_text())
			if parsed is Dictionary:
				_enemy_config = parsed as Dictionary

	_patrol_spawn_distance = maxf(1400.0, float(_enemy_config.get("patrol_spawn_distance", _patrol_spawn_distance)))
	_auto_spawn_timer = maxf(2.0, float(_enemy_config.get("auto_spawn_delay_sec", _auto_spawn_timer)))
	_harpoon_range_gap = maxf(240.0, float(_enemy_config.get("harpoon_range_gap", _harpoon_range_gap)))

	var colors_raw: Variant = _enemy_config.get("colors", {})
	var colors: Dictionary = colors_raw if colors_raw is Dictionary else {}
	var ring_alpha: float = clampf(float(colors.get("range_ring_alpha", 0.28)), 0.0, 1.0)
	_harpoon_ring_color = Color(str(colors.get("range_ring", "#C88A6B")), ring_alpha)


func _process(delta: float) -> void:
	if not _rival_spawned:
		_auto_spawn_timer -= delta
		if _auto_spawn_timer <= 0.0:
			_spawn_rival_titan()
		return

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


func _on_summon_rival_pressed() -> void:
	_spawn_rival_titan()


func _spawn_rival_titan() -> void:
	_rival_spawned = true

	# Clean reset if a previous Rival Titan or grapple bridge is active
	_harpoon_bridge.reset_grapple()
	_titan_chassis.set_grappled(false)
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

	_summon_rival_button.text = "Reset Rival"
	_show_status_alert("Rival Titan approaching!")


func _on_fire_harpoons_pressed() -> void:
	if _enemy_titan == null or not is_instance_valid(_enemy_titan):
		return
	if _harpoon_bridge.state != HarpoonBridge.GrappleState.IDLE:
		return

	_titan_chassis.set_grappled(true)
	_enemy_titan.lock_for_grapple()
	_harpoon_bridge.fire_harpoons(_titan_chassis, _enemy_titan)

	_fire_harpoons_button.text = "Firing..."
	_fire_harpoons_button.disabled = true


func _on_bridge_locked() -> void:
	_fire_harpoons_button.text = "Harpoons Locked"
	_fire_harpoons_button.disabled = true
	_show_status_alert("Harpoons locked — Boarding Bridge deployed")


static func _diamond_edge_distance(dir: Vector2, hw: float, hh: float) -> float:
	var denom: float = absf(dir.x) / maxf(1.0, hw) + absf(dir.y) / maxf(1.0, hh)
	if denom <= 0.0001:
		return hw
	return 1.0 / denom


func _on_build_sawmill_toggled(toggled_on: bool) -> void:
	_build_mode = toggled_on
	if _build_mode and _demolish_mode:
		_demolish_button.set_pressed_no_signal(false)
		_demolish_mode = false

	_deck_grid.set_show_balance_spine(_build_mode or _demolish_mode)
	if not _build_mode:
		_deck_grid.clear_placement_preview()
	_update_build_button_labels()


func _on_demolish_toggled(toggled_on: bool) -> void:
	_demolish_mode = toggled_on
	if _demolish_mode and _build_mode:
		_build_sawmill_button.set_pressed_no_signal(false)
		_build_mode = false
		_deck_grid.clear_placement_preview()

	_deck_grid.set_show_balance_spine(_build_mode or _demolish_mode)
	_update_build_button_labels()


func _update_build_button_labels() -> void:
	var cost: int = _titan_chassis.get_sawmill_cost()
	_build_sawmill_button.text = "Placing: Sawmill" if _build_mode else "Build Sawmill (%d)" % cost
	_demolish_button.text = "Removing..." if _demolish_mode else "Remove"


func _on_camera_short_tap(screen_pos: Vector2) -> void:
	var tapped_tile: Vector2i = _deck_grid.screen_to_grid(screen_pos)
	var on_deck: bool = _deck_grid.is_in_bounds(tapped_tile)

	# Build placement mode: tap a valid empty 2x2 area on the 12x12 deck
	if _build_mode:
		if not on_deck:
			_deck_grid.clear_placement_preview()
			return
		var footprint: Vector2i = _titan_chassis.get_sawmill_footprint()
		var origin: Vector2i = _deck_grid.clamp_footprint_origin(tapped_tile, footprint)
		var result: Dictionary = _titan_chassis.try_place_sawmill(origin)
		if bool(result.get("ok", false)):
			_deck_grid.clear_placement_preview()
		else:
			_show_status_alert(str(result.get("reason", "Cannot build here")))
		return

	# Demolish mode: tap any placed building on the deck to remove and rebalance
	if _demolish_mode:
		if not on_deck:
			return
		var dem_res: Dictionary = _titan_chassis.try_demolish_at(tapped_tile)
		if bool(dem_res.get("ok", false)):
			var refund: int = int(dem_res.get("refund", 0))
			_show_status_alert("Sawmill removed (+%d Lumber)" % refund)
		else:
			_show_status_alert("No building on tile")
		return

	# Normal mode: deck taps highlight tiles, open forest taps walk the Titan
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
	if _build_mode:
		var tile: Vector2i = _deck_grid.screen_to_grid(screen_pos)
		if _deck_grid.is_in_bounds(tile):
			var footprint: Vector2i = _titan_chassis.get_sawmill_footprint()
			var origin: Vector2i = _deck_grid.clamp_footprint_origin(tile, footprint)
			var is_valid: bool = (
				_deck_grid.can_place_footprint(origin, footprint)
				and _titan_chassis.lumber >= _titan_chassis.get_sawmill_cost()
			)
			_deck_grid.set_placement_preview(true, origin, footprint, is_valid)
		else:
			_deck_grid.clear_placement_preview()
		return

	_deck_grid.select_tile_at_screen_pos(screen_pos)


func _on_anchor_button_pressed() -> void:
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
