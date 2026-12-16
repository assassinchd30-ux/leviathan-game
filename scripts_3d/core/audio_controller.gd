extends Node

## Realistic mechanical/combat audio controller for 3D mode.
## Strict policy: NO duration filtering, NO retro/chiptune synthesis.

const SFX_POOL_SIZE: int = 16

var _muted: bool = false
var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_cursor: int = 0
var _loop_players: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in range(SFX_POOL_SIZE):
		var player := AudioStreamPlayer.new()
		player.name = "SfxPlayer_%d" % i
		add_child(player)
		_sfx_players.append(player)


func set_muted(muted: bool) -> void:
	_muted = muted
	var master_idx: int = AudioServer.get_bus_index("Master")
	if master_idx != -1:
		AudioServer.set_bus_mute(master_idx, _muted)


func is_muted() -> bool:
	return _muted


func toggle_mute() -> bool:
	set_muted(not _muted)
	return _muted


func play_sfx(clip_id: String, volume_db: float = -4.0, pitch_scale: float = 1.0) -> void:
	if _muted or _sfx_players.is_empty():
		return
	var stream: AudioStream = AssetLoader.load_audio(clip_id)
	if stream == null:
		return
	var player: AudioStreamPlayer = _sfx_players[_sfx_cursor]
	_sfx_cursor = (_sfx_cursor + 1) % _sfx_players.size()
	player.stop()
	player.stream = stream
	player.volume_db = volume_db
	player.pitch_scale = clampf(pitch_scale, 0.5, 1.8)
	player.play()


func start_battle_loop(loop_id: String, volume_db: float = -10.0) -> void:
	var stream: AudioStream = AssetLoader.load_audio(loop_id)
	if stream == null:
		return
	var player: AudioStreamPlayer = _loop_players.get(loop_id, null) as AudioStreamPlayer
	if player == null or not is_instance_valid(player):
		player = AudioStreamPlayer.new()
		player.name = "Loop_" + loop_id
		add_child(player)
		_loop_players[loop_id] = player
	player.stream = stream
	player.volume_db = volume_db
	if not player.playing:
		player.play()


func stop_battle_loop(loop_id: String) -> void:
	var player: AudioStreamPlayer = _loop_players.get(loop_id, null) as AudioStreamPlayer
	if player != null and is_instance_valid(player):
		player.stop()


func stop_all_battle_loops() -> void:
	for player_var in _loop_players.values():
		var player: AudioStreamPlayer = player_var as AudioStreamPlayer
		if player != null and is_instance_valid(player):
			player.stop()
			player.stream = null
			player.queue_free()
	_loop_players.clear()
	for sfx in _sfx_players:
		if is_instance_valid(sfx):
			sfx.stop()
			sfx.stream = null
