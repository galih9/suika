extends Node

## Manages Google Play Games Services (PGS v2) sign-in, high score submission, achievements, and
## native leaderboards UI via the in-project PlayGamesPlugin Android singleton.

signal sign_in_changed(is_signed_in: bool, message: String)
signal score_submitted(mode: int, score: int, success: bool, message: String)
signal leaderboard_opened(mode: int)
signal leaderboard_failed(reason: String)
## The Android plugin came or went (tests swap it for a stand-in). CloudSave talks to it too.
signal plugin_changed

const PLUGIN_NAME := "PlayGamesPlugin"

var _plugin: Object = null
var _signed_in: bool = false
var _sign_in_in_progress: bool = false
var _pending_scores: Dictionary = {}
var _pending_explicit_modes: Dictionary = {}
var _pending_open_mode: int = -2
## Best score per mode that Google has confirmed since signing in.
var _sent_scores: Dictionary = {}
## Achievement ID -> the furthest count sent since signing in.
var _sent_achievements: Dictionary = {}
## Mode -> ID in place of the real boards (tests).
var _test_ids: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if DisplayServer.get_name() != "headless" and OS.get_name() == "Android" and Engine.has_singleton(PLUGIN_NAME):
		_bind_plugin(Engine.get_singleton(PLUGIN_NAME))
		if is_plugin_configured():
			_plugin.checkSignIn()


func _bind_plugin(plugin: Object) -> void:
	_unbind_plugin()
	_plugin = plugin
	if _plugin == null:
		return
	if _plugin.has_signal("sign_in_result") and not _plugin.is_connected("sign_in_result", _on_plugin_sign_in_result):
		_plugin.connect("sign_in_result", _on_plugin_sign_in_result)
	if _plugin.has_signal("score_submitted") and not _plugin.is_connected("score_submitted", _on_plugin_score_submitted):
		_plugin.connect("score_submitted", _on_plugin_score_submitted)
	if _plugin.has_signal("leaderboard_error") and not _plugin.is_connected("leaderboard_error", _on_plugin_leaderboard_error):
		_plugin.connect("leaderboard_error", _on_plugin_leaderboard_error)
	plugin_changed.emit()


func _unbind_plugin() -> void:
	if _plugin == null:
		return
	if _plugin.has_signal("sign_in_result") and _plugin.is_connected("sign_in_result", _on_plugin_sign_in_result):
		_plugin.disconnect("sign_in_result", _on_plugin_sign_in_result)
	if _plugin.has_signal("score_submitted") and _plugin.is_connected("score_submitted", _on_plugin_score_submitted):
		_plugin.disconnect("score_submitted", _on_plugin_score_submitted)
	if _plugin.has_signal("leaderboard_error") and _plugin.is_connected("leaderboard_error", _on_plugin_leaderboard_error):
		_plugin.disconnect("leaderboard_error", _on_plugin_leaderboard_error)
	_plugin = null
	plugin_changed.emit()


func get_plugin() -> Object:
	return _plugin


func is_runtime_supported() -> bool:
	return _plugin != null


func is_plugin_configured() -> bool:
	return _plugin != null and bool(_plugin.isConfigured())


## The board's ID, or "" for a mini-game that has none yet.
func get_leaderboard_id(mode: GameMode.Mode) -> String:
	return String((_test_ids if not _test_ids.is_empty() else Leaderboards.IDS).get(mode, ""))


func has_leaderboard(mode: GameMode.Mode) -> bool:
	return not get_leaderboard_id(mode).is_empty()


func is_mode_configured(mode: GameMode.Mode) -> bool:
	return is_plugin_configured() and has_leaderboard(mode)


func has_any_leaderboard_configured() -> bool:
	return Leaderboards.IDS.keys().any(func(mode: int) -> bool: return is_mode_configured(mode as GameMode.Mode))


func is_signed_in() -> bool:
	return _signed_in


func sign_in() -> void:
	if not is_runtime_supported():
		sign_in_changed.emit(false, "android_only")
		return
	if not is_plugin_configured():
		sign_in_changed.emit(false, "not_configured")
		return
	if _sign_in_in_progress:
		return
	_sign_in_in_progress = true
	_plugin.signIn()


func submit_score(score: int, mode: GameMode.Mode = GameMode.Mode.NORMAL, prompt_sign_in: bool = false) -> bool:
	if SaveManager.is_visiting():
		if prompt_sign_in:
			score_submitted.emit(int(mode), score, false, "visiting")
		return false
	if score <= 0:
		if prompt_sign_in:
			score_submitted.emit(int(mode), score, false, "no_score")
		return false
	if not is_runtime_supported():
		if prompt_sign_in:
			score_submitted.emit(int(mode), score, false, "android_only")
		return false
	if not is_mode_configured(mode):
		if prompt_sign_in:
			score_submitted.emit(int(mode), score, false, "not_configured")
		return false
	if _signed_in:
		_plugin.submitScore(get_leaderboard_id(mode), score)
		return true

	var mode_key := int(mode)
	_pending_scores[mode_key] = maxi(int(_pending_scores.get(mode_key, 0)), score)
	if prompt_sign_in:
		_pending_explicit_modes[mode_key] = true
		sign_in()
		return true
	return false


func submit_high_score(mode: GameMode.Mode = GameMode.Mode.NORMAL, prompt_sign_in: bool = true) -> bool:
	var best := SaveManager.get_high_score(mode)
	return submit_score(best, mode, prompt_sign_in)


func sync_saved_high_scores() -> void:
	if not _signed_in or SaveManager.is_visiting():
		return
	for mode: GameMode.Mode in Leaderboards.IDS:
		var mode_key := int(mode)
		var best := maxi(SaveManager.get_high_score(mode), int(_pending_scores.get(mode_key, 0)))
		_pending_scores.erase(mode_key)
		_pending_explicit_modes.erase(mode_key)
		if best > 0 and is_mode_configured(mode):
			_plugin.submitScore(get_leaderboard_id(mode), best)


## Tells Google how far the player is with each achievement. Called whenever a count may have changed, and on
## signing in, so progress made while signed out (or before the achievement existed) still counts.
func sync_achievements() -> void:
	if not _signed_in or not is_plugin_configured() or SaveManager.is_visiting():
		return
	for a in Achievements.ALL:
		var play_id: String = Achievements.PLAY_IDS[a["id"]]
		if play_id.is_empty():
			continue
		# The new standard achievements only need one unlock. Lumberjack also reports steps.
		if a["id"] == Achievements.LUMBERJACK or Achievements.is_done(a):
			_send_achievement(play_id, Achievements.count_of(a["id"]), a["needed"])


func _send_achievement(id: String, count: int, needed: int) -> void:
	count = mini(count, needed)
	if count <= int(_sent_achievements.get(id, 0)):
		return
	_sent_achievements[id] = count
	_plugin.reportAchievement(id, count, needed)


func show_leaderboard(mode: GameMode.Mode = GameMode.Mode.NORMAL) -> void:
	if not is_runtime_supported():
		leaderboard_failed.emit("android_only")
		return
	if not is_mode_configured(mode):
		leaderboard_failed.emit("not_configured")
		return
	if not _signed_in:
		_pending_open_mode = int(mode)
		sign_in()
		return
	# The board must know the player's best, also if it's from before the board was opened.
	var best := SaveManager.get_high_score(mode)
	if best > int(_sent_scores.get(int(mode), 0)):
		_plugin.submitScore(get_leaderboard_id(mode), best)
	_plugin.showLeaderboard(get_leaderboard_id(mode))
	leaderboard_opened.emit(int(mode))


func show_all_leaderboards() -> void:
	if not is_runtime_supported():
		leaderboard_failed.emit("android_only")
		return
	if not has_any_leaderboard_configured():
		leaderboard_failed.emit("not_configured")
		return
	if not _signed_in:
		_pending_open_mode = -1
		sign_in()
		return
	_plugin.showAllLeaderboards()
	leaderboard_opened.emit(-1)


func _on_plugin_sign_in_result(authenticated: bool, message: String) -> void:
	_sign_in_in_progress = false
	_signed_in = authenticated
	_sent_scores.clear()
	_sent_achievements.clear()
	sign_in_changed.emit(authenticated, message)

	if authenticated:
		sync_saved_high_scores()
		sync_achievements()
		if _pending_open_mode != -2:
			var mode_to_open := _pending_open_mode
			_pending_open_mode = -2
			if mode_to_open == -1:
				show_all_leaderboards()
			else:
				show_leaderboard(mode_to_open as GameMode.Mode)
	else:
		var fail_reason := message if not message.is_empty() else "sign_in_failed"
		for mode_key in _pending_explicit_modes.keys():
			score_submitted.emit(int(mode_key), int(_pending_scores.get(mode_key, 0)), false, fail_reason)
		_pending_explicit_modes.clear()
		if _pending_open_mode != -2:
			_pending_open_mode = -2
			leaderboard_failed.emit(fail_reason)


func _on_plugin_score_submitted(lb_id: String, score: int, success: bool, message: String) -> void:
	for mode: int in Leaderboards.IDS:
		if get_leaderboard_id(mode as GameMode.Mode) == lb_id and not lb_id.is_empty():
			if success:
				SaveManager.record_publication(mode, score)
				_sent_scores[mode] = maxi(int(_sent_scores.get(mode, 0)), score)
			score_submitted.emit(mode, score, success, message)
			return


func _on_plugin_leaderboard_error(message: String) -> void:
	leaderboard_failed.emit(message)


# --- Test Helpers -----------------------------------------------------------------------------

func set_test_backend(backend: Object) -> void:
	_unbind_plugin()
	_signed_in = false
	_sign_in_in_progress = false
	_pending_scores.clear()
	_sent_scores.clear()
	_sent_achievements.clear()
	_pending_explicit_modes.clear()
	_pending_open_mode = -2
	if backend != null:
		_bind_plugin(backend)


## Mode -> ID; every other mini-game counts as having no board. Empty: back to the real ones.
func set_test_leaderboard_ids(ids: Dictionary) -> void:
	_test_ids = ids


func reset_for_tests() -> void:
	_test_ids = {}
	set_test_backend(null)
