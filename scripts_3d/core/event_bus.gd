extends Node

## Typed global EventBus for 3D sessions with clean session-signal teardown.

@warning_ignore("unused_signal")
signal mode_selected(mode_id: String, biome_id: String)
@warning_ignore("unused_signal")
signal battle_started(mode_id: String, biome_id: String)
@warning_ignore("unused_signal")
signal battle_paused(is_paused: bool)
@warning_ignore("unused_signal")
signal battle_exit_requested()
@warning_ignore("unused_signal")
signal battle_teardown_completed()
@warning_ignore("unused_signal")
signal sim_speed_changed(speed_scale: float)
@warning_ignore("unused_signal")
signal status_alert(message: String)

const SESSION_SCOPED_SIGNALS: Array[String] = [
	"battle_started",
	"battle_paused",
	"sim_speed_changed",
	"status_alert",
]


func clear_session_signals(keep_targets: Array[Object] = []) -> void:
	for sig_name in SESSION_SCOPED_SIGNALS:
		if not has_signal(sig_name):
			continue
		var conns: Array[Dictionary] = get_signal_connection_list(sig_name)
		for conn in conns:
			var cb: Callable = conn.get("callable", Callable()) as Callable
			if not cb.is_valid():
				continue
			var target: Object = cb.get_object()
			if target != null and target in keep_targets:
				continue
			if is_connected(sig_name, cb):
				disconnect(sig_name, cb)


func disconnect_all_for(target: Object) -> void:
	if target == null:
		return
	for sig_info in get_signal_list():
		var sig_name: String = str(sig_info.get("name", ""))
		if sig_name.is_empty():
			continue
		for conn in get_signal_connection_list(sig_name):
			var cb: Callable = conn.get("callable", Callable()) as Callable
			if cb.is_valid() and cb.get_object() == target:
				if is_connected(sig_name, cb):
					disconnect(sig_name, cb)
