class_name ForestGoalModal
extends Control

## Forest challenges, for every mini-game. The forest is cleared the moment the target is reached, so it
## stays cleared however the player leaves after that. Then this popup asks: back to the island, or keep
## playing for a higher score?
##
## A mini-game keeps its challenge ({"cell", "target", "mode"}, empty for a normal run) and calls
## `reached()` once when the target is reached, and `finish()` when the run ends. What came of it is kept
## in the challenge itself: "line" (settled, with this summary line) and "over" (the run has ended).

## Seconds the popup waits for the finger to be lifted, so a drag isn't cut off half-way.
const WAIT_FOR_FINGER := 1.0
## Seconds after opening in which taps don't count: they were meant for the game.
const TAP_GUARD := 0.35

var _challenge := {}
var _pay_out := Callable()
var _go_home := Callable()
var _waited := 0.0
var _open_for := 0.0
var _is_open := false
var _paused_game := false
var _dim: ColorRect
var _card: PanelContainer
var _home_button: Button
var _keep_button: Button


## The target is reached: clears the forest and asks how to go on. `pay_out` ends the run (with all
## that's paid and counted then) and `go_home` leaves for the island.
static func reached(game: Control, challenge: Dictionary, score: int, pay_out: Callable, go_home: Callable) -> ForestGoalModal:
	settle(challenge, score)
	AudioManager.play_unlock()
	var modal := ForestGoalModal.new()
	modal._challenge = challenge
	modal._pay_out = pay_out
	modal._go_home = go_home
	game.add_child(modal)
	return modal


## Settles a challenge, once: a win clears the forest and pays the bonus. Returns the summary line ("" for
## a normal run).
static func settle(challenge: Dictionary, score: int) -> String:
	if challenge.is_empty():
		return ""
	if not challenge.has("line"):
		var target := int(challenge["target"])
		var won := score >= target
		var bonus := MergeBoard.resolve_forest_challenge(challenge["cell"], target, score)
		SceneManager.forest_challenge = {}
		SceneManager.forest_result = {"won": won, "bonus": bonus}
		challenge["line"] = Loc.t("forest.result_won", [UITheme.format_number(bonus)]) if won else Loc.t("forest.result_lost", [UITheme.format_number(target)])
	return challenge["line"]


## The run has ended: settles the challenge if that's still to do, and returns the summary line.
static func finish(challenge: Dictionary, score: int) -> String:
	var line := settle(challenge, score)
	if not challenge.is_empty():
		challenge["over"] = true  # A popup that's still waiting isn't needed any more.
	return line


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build()


func _exit_tree() -> void:
	_go_on()  # Never leave a paused tree behind for the next scene.


func _process(delta: float) -> void:
	if _is_open:
		_open_for += delta
		return
	if visible:
		return
	if _challenge.has("over"):
		queue_free()
		return
	if get_tree().paused:
		return  # Another popup is open.
	_waited += delta
	if _waited >= WAIT_FOR_FINGER or not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_open()


func _build() -> void:
	_dim = ColorRect.new()
	_dim.color = Color(0.1, 0.16, 0.3, 0.6)
	_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_dim)

	var center := PopupCenter.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	_card = PanelContainer.new()
	_card.custom_minimum_size = Vector2(580, 0)
	_card.add_theme_stylebox_override("panel", UITheme.make_card_style(UITheme.CARD_WHITE, UITheme.CARD_SHADOW, 34, 30, 26, 9))
	center.add_child(_card)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 16)
	_card.add_child(col)

	var icon := PixelIcons.make_rect("land", 110.0, UITheme.GREEN)
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(icon)
	col.add_child(_text(Loc.t("forest.goal_reached"), 46, UITheme.TEXT_DARK))
	col.add_child(_text(String(_challenge.get("line", "")), 28, UITheme.GREEN_SHADOW))
	col.add_child(_text(Loc.t("forest.goal_ask"), 24, UITheme.TEXT_MUTED))

	_home_button = Button.new()
	_home_button.custom_minimum_size = Vector2(0, 92)
	_home_button.focus_mode = Control.FOCUS_NONE
	UITheme.style_primary_button(_home_button)
	UITheme.set_button_content(_home_button, "home", Loc.t("forest.goal_home"), 30, Color.WHITE, UITheme.GREEN_SHADOW.darkened(0.2), 32.0)
	_home_button.pressed.connect(_on_home_pressed)
	col.add_child(_home_button)

	_keep_button = Button.new()
	_keep_button.custom_minimum_size = Vector2(0, 80)
	_keep_button.focus_mode = Control.FOCUS_NONE
	UITheme.style_secondary_button(_keep_button)
	UITheme.set_button_content(_keep_button, "play", Loc.t("forest.goal_keep"), 28, UITheme.TEXT_DARK, Color(0, 0, 0, 0), 30.0)
	_keep_button.pressed.connect(_on_keep_pressed)
	col.add_child(_keep_button)


func _text(text: String, font_size: int, color: Color) -> Label:
	var label := UITheme.make_label(text, font_size, color, true)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size = Vector2(520, 0)
	return label


func _open() -> void:
	_is_open = true
	visible = true
	move_to_front()
	get_tree().paused = true
	_paused_game = true
	_dim.modulate.a = 0.0
	_card.modulate.a = 0.0
	_card.scale = Vector2(0.85, 0.85)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_dim, "modulate:a", 1.0, 0.18)
	tw.tween_property(_card, "modulate:a", 1.0, 0.14)
	tw.tween_property(_card, "scale", Vector2.ONE, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await get_tree().process_frame
	_card.pivot_offset = _card.size * 0.5


func is_open() -> bool:
	return _is_open


## Ends the run, so its score, cash and missions count, and goes straight home. The popup stays in front
## of the summary until the screen has faded.
func _on_home_pressed() -> void:
	if not _is_open or _open_for < TAP_GUARD:
		return
	_is_open = false
	AudioManager.skip_game_over = true  # It's a win, not a loss.
	_pay_out.call()
	AudioManager.skip_game_over = false
	_go_home.call()


func _on_keep_pressed() -> void:
	if not _is_open or _open_for < TAP_GUARD:
		return
	_is_open = false
	AudioManager.play_click()
	_go_on()
	queue_free()


func _go_on() -> void:
	if _paused_game:
		_paused_game = false
		get_tree().paused = false
