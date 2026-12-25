extends Node

## Counts the time the island isn't on screen, so it can earn and build on (see MergeAway):
## - during a mini-game, at normal speed;
## - with the game closed or in the background, at Economy.AWAY_SPEED for at most Economy.AWAY_LIMIT.
## What it has counted is kept by SaveManager until the island opens and is paid for it, once.

## Back from the background with the island on screen.
signal came_back

## Tests turn this off, so islands don't earn between them.
var enabled := true
var _counting := false  # The island was left for another scene.
var _left_at := 0  # Unix time at which the game went to the background; 0 if it's on screen.


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(delta: float) -> void:
	if _counting and enabled:
		# (A hitch, or the first frame after the background, isn't time spent playing.)
		SaveManager.add_away_time(minf(delta, 1.0), 0.0)


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_PAUSED:
			go_away(_now())
		NOTIFICATION_APPLICATION_RESUMED:
			come_back(_now())
		NOTIFICATION_WM_CLOSE_REQUEST:
			SaveManager.note_seen()


func island_opened() -> void:
	_counting = false


func island_closed() -> void:
	_counting = true


## The game goes to the background. It may never come back from there, so the time is written down too.
func go_away(now: int) -> void:
	_left_at = now
	SaveManager.note_seen()


func come_back(now: int) -> void:
	if _left_at <= 0:
		return
	var gone := now - _left_at  # Below zero if the clock was set back: that pays nothing.
	_left_at = 0
	if enabled:
		SaveManager.add_away_time(0.0, float(gone))
		if not _counting:
			came_back.emit()


static func _now() -> int:
	return int(Time.get_unix_time_from_system())
