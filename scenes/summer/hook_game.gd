extends FestivalGame

## Hook a Fish, the Summer Melon Island's fishing game (rules in HookFish). Being built.

var hook := HookFish.new()


func _mode() -> int:
	return GameMode.Mode.HOOK


func current_score() -> int:
	return hook.score


func _over_key() -> String:
	return "hook.over"


func _new_run(seed_value: int) -> void:
	hook = HookFish.new(seed_value)


func _pointer(_at: Vector2, _finger: int, down: bool) -> void:
	if down:
		hook.tap()


func _play(delta: float) -> void:
	clock += delta
	hook.tick(delta)
	if hook.is_over():
		_end_run()
