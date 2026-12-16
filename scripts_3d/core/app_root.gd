extends Node

## Root 3D scene switcher: holds EITHER MainMenu3D OR BattleSession3D (never both).

@onready var scene_container: Node = $SceneContainer

var _active_menu: Node = null
var _active_session: Node = null
var _is_transitioning: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if not EventBus.mode_selected.is_connected(_on_mode_selected):
		EventBus.mode_selected.connect(_on_mode_selected)
	if not EventBus.battle_exit_requested.is_connected(_on_battle_exit_requested):
		EventBus.battle_exit_requested.connect(_on_battle_exit_requested)
	_load_main_menu()


func _exit_tree() -> void:
	EventBus.disconnect_all_for(self)


func start_battle(mode_id: String, biome_id: String) -> void:
	if _is_transitioning:
		return
	_is_transitioning = true
	await _clear_active_scenes()
	var packed: PackedScene = ResourceLoader.load(Constants3D.BATTLE_SESSION_SCENE) as PackedScene
	if packed != null:
		_active_session = packed.instantiate()
		scene_container.add_child(_active_session)
		if _active_session.has_method("setup_session"):
			_active_session.call("setup_session", mode_id, biome_id)
		EventBus.battle_started.emit(mode_id, biome_id)
	_is_transitioning = false


func return_to_main_menu() -> void:
	if _is_transitioning:
		return
	_is_transitioning = true
	await _clear_active_scenes()
	_load_main_menu()
	_is_transitioning = false


func run_teardown_stress_test(cycles: int = 5) -> Dictionary:
	var leaks: int = 0
	for i in range(cycles):
		await start_battle(Constants3D.MODE_NORMAL, "timber_forest")
		await get_tree().process_frame
		await return_to_main_menu()
		await get_tree().process_frame
		if _active_session != null or scene_container.get_child_count() != 1:
			leaks += 1
	return {
		"cycles": cycles,
		"leaks": leaks,
		"active_children": scene_container.get_child_count(),
	}


func _load_main_menu() -> void:
	var packed: PackedScene = ResourceLoader.load(Constants3D.MAIN_MENU_SCENE) as PackedScene
	if packed == null:
		return
	_active_menu = packed.instantiate()
	scene_container.add_child(_active_menu)


func _clear_active_scenes() -> void:
	if _active_session != null and is_instance_valid(_active_session):
		if _active_session.has_method("teardown"):
			_active_session.call("teardown")
		else:
			_active_session.queue_free()
		_active_session = null
	if _active_menu != null and is_instance_valid(_active_menu):
		_active_menu.queue_free()
		_active_menu = null
	for child in scene_container.get_children():
		if is_instance_valid(child):
			child.queue_free()
	await get_tree().process_frame


func _on_mode_selected(mode_id: String, biome_id: String) -> void:
	start_battle(mode_id, biome_id)


func _on_battle_exit_requested() -> void:
	return_to_main_menu()
