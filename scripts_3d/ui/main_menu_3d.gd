extends Node3D

## Offline 3D Main Menu reading data/game_modes.json for all 4 offline modes.

@onready var _mode_buttons_box: VBoxContainer = $MenuLayer/SafeRoot/CenterPanel/VBox/ModesBox
@onready var _biome_option: OptionButton = $MenuLayer/SafeRoot/CenterPanel/VBox/BiomeRow/BiomeOption
@onready var _subtitle_label: Label = $MenuLayer/SafeRoot/CenterPanel/VBox/ModeDescLabel
@onready var _mute_button: Button = $MenuLayer/SafeRoot/TopRightBar/MuteButton

var _selected_biome: String = "timber_forest"
var _modes_cfg: Dictionary = {}


func _ready() -> void:
	_modes_cfg = DataRegistry.get_all_game_modes()
	_populate_biomes()
	_populate_mode_buttons()
	_sync_mute_label()
	if not _mute_button.pressed.is_connected(_on_mute_pressed):
		_mute_button.pressed.connect(_on_mute_pressed)


func _populate_biomes() -> void:
	_biome_option.clear()
	for idx in range(Constants3D.BIOMES.size()):
		var b_id: String = Constants3D.BIOMES[idx]
		_biome_option.add_item(b_id.replace("_", " ").capitalize(), idx)
	_biome_option.select(0)
	if not _biome_option.item_selected.is_connected(_on_biome_selected):
		_biome_option.item_selected.connect(_on_biome_selected)


func _populate_mode_buttons() -> void:
	for child in _mode_buttons_box.get_children():
		child.queue_free()

	for mode_id in Constants3D.ALL_OFFLINE_MODES:
		var cfg: Dictionary = _modes_cfg.get(mode_id, {}) as Dictionary
		var title: String = str(cfg.get("display_name", mode_id.to_upper()))
		var subtitle: String = str(cfg.get("subtitle", "Offline Mode"))
		var desc: String = str(cfg.get("description", ""))

		var btn := Button.new()
		btn.name = "ModeBtn_" + mode_id
		btn.custom_minimum_size = Vector2(440.0, 58.0)
		btn.text = "%s  —  %s" % [title, subtitle]
		btn.pressed.connect(_on_mode_pressed.bind(mode_id))
		btn.mouse_entered.connect(_on_mode_hovered.bind(desc))
		_mode_buttons_box.add_child(btn)


func _on_biome_selected(index: int) -> void:
	if index >= 0 and index < Constants3D.BIOMES.size():
		_selected_biome = Constants3D.BIOMES[index]
	AudioController.play_sfx("ui_click")


func _on_mode_hovered(desc: String) -> void:
	if not desc.is_empty():
		_subtitle_label.text = desc


func _on_mode_pressed(mode_id: String) -> void:
	AudioController.play_sfx("ui_click")
	EventBus.mode_selected.emit(mode_id, _selected_biome)


func _on_mute_pressed() -> void:
	AudioController.toggle_mute()
	AudioController.play_sfx("ui_click")
	_sync_mute_label()


func _sync_mute_label() -> void:
	_mute_button.text = "AUDIO: OFF" if AudioController.is_muted() else "AUDIO: ON"
