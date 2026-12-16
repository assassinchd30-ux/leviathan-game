extends Node3D

## Modular 3D Battle Session shell enforcing the mandatory teardown contract.

@onready var _units_container: Node3D = $UnitsContainer
@onready var _projectiles_pool: Node3D = $ProjectilesPool
@onready var _vfx_pool: Node3D = $VfxPool
@onready var _hud_layer: CanvasLayer = $MobileHUD
@onready var _mode_label: Label = $MobileHUD/TopBar/ModeLabel
@onready var _pause_button: Button = $MobileHUD/TopBar/PauseButton
@onready var _speed_button: Button = $MobileHUD/TopBar/SpeedButton
@onready var _audio_button: Button = $MobileHUD/TopBar/AudioButton
@onready var _pause_overlay: PanelContainer = $MobileHUD/PauseOverlay
@onready var _resume_button: Button = $MobileHUD/PauseOverlay/VBox/ResumeButton
@onready var _exit_menu_button: Button = $MobileHUD/PauseOverlay/VBox/ExitMenuButton
@onready var _tick_timer: Timer = $SessionTickTimer

var active_mode_id: String = Constants3D.MODE_CAMPAIGN
var active_biome_id: String = "timber_forest"
var _sim_speed: float = 1.0
var _is_torn_down: bool = false


func _ready() -> void:
	_pause_overlay.visible = false
	_pause_button.pressed.connect(_on_pause_pressed)
	_speed_button.pressed.connect(_on_speed_pressed)
	_audio_button.pressed.connect(_on_audio_pressed)
	_resume_button.pressed.connect(_on_resume_pressed)
	_exit_menu_button.pressed.connect(_on_exit_menu_pressed)
	_tick_timer.timeout.connect(_on_session_tick)
	_sync_audio_button()
	_sync_speed_button()


func setup_session(mode_id: String, biome_id: String) -> void:
	active_mode_id = mode_id
	active_biome_id = biome_id
	var mode_cfg: Dictionary = DataRegistry.get_game_mode(mode_id)
	var mode_name: String = str(mode_cfg.get("display_name", mode_id.to_upper()))
	var biome_name: String = biome_id.replace("_", " ").capitalize()
	if is_instance_valid(_mode_label):
		_mode_label.text = "%s  |  %s" % [mode_name, biome_name]
	_tick_timer.start()
	AudioController.start_battle_loop("titan_engine_loop", -14.0)


func teardown() -> void:
	if _is_torn_down:
		return
	_is_torn_down = true

	# 1. Reset time scale and pause state
	Engine.time_scale = 1.0
	var tree: SceneTree = get_tree()
	if tree != null:
		tree.paused = false

	# 2. Stop all active Timer nodes in this session
	_stop_all_timers_recursive(self)

	# 3. Clear pooled projectiles, VFX, and spawned units
	_clear_container(_projectiles_pool)
	_clear_container(_vfx_pool)
	_clear_container(_units_container)

	# 4. Stop all battle audio loops
	AudioController.stop_all_battle_loops()

	# 5. Disconnect all session signals on EventBus
	EventBus.clear_session_signals()
	EventBus.disconnect_all_for(self)
	if is_instance_valid(_hud_layer):
		EventBus.disconnect_all_for(_hud_layer)

	# 6. Notify and free the entire BattleSession3D instance
	EventBus.battle_teardown_completed.emit()
	queue_free()


func _stop_all_timers_recursive(node: Node) -> void:
	for child in node.get_children():
		if child is Timer:
			(child as Timer).stop()
		_stop_all_timers_recursive(child)


func _clear_container(container: Node) -> void:
	if container == null or not is_instance_valid(container):
		return
	for child in container.get_children():
		if is_instance_valid(child):
			child.queue_free()


func _set_paused(paused: bool) -> void:
	var tree: SceneTree = get_tree()
	if tree != null:
		tree.paused = paused
	_pause_overlay.visible = paused
	EventBus.battle_paused.emit(paused)


func _on_pause_pressed() -> void:
	AudioController.play_sfx("ui_click")
	var tree: SceneTree = get_tree()
	var currently_paused: bool = tree.paused if tree != null else false
	_set_paused(not currently_paused)


func _on_resume_pressed() -> void:
	AudioController.play_sfx("ui_click")
	_set_paused(false)


func _on_speed_pressed() -> void:
	AudioController.play_sfx("ui_click")
	_sim_speed = 2.0 if _sim_speed < 1.5 else 1.0
	Engine.time_scale = _sim_speed
	_sync_speed_button()
	EventBus.sim_speed_changed.emit(_sim_speed)


func _on_audio_pressed() -> void:
	AudioController.toggle_mute()
	AudioController.play_sfx("ui_click")
	_sync_audio_button()


func _on_exit_menu_pressed() -> void:
	AudioController.play_sfx("ui_click")
	EventBus.battle_exit_requested.emit()


func _on_session_tick() -> void:
	# 4 Hz throttled session heartbeat (populated in Milestones 2-4)
	pass


func _sync_speed_button() -> void:
	if is_instance_valid(_speed_button):
		_speed_button.text = "2x" if _sim_speed >= 1.5 else "1x"


func _sync_audio_button() -> void:
	if is_instance_valid(_audio_button):
		_audio_button.text = "MUTE" if AudioController.is_muted() else "SFX"
