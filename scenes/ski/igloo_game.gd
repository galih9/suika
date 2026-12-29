extends FestivalGame

## Build the Igloo, a mini-game of the Winter Skiing Resort. Being built.


func _mode() -> int:
	return GameMode.Mode.IGLOO


func _over_key() -> String:
	return "igloo.over"
