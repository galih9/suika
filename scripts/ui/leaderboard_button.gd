class_name LeaderboardButton
extends Button

## Opens the leaderboards with one mini-game's board on top. Everything else is taken care of here:
## the popup is made when it's first needed, and the run stands still while it's open.
##
## In a mini-game: `make_icon(mode)` for the top of the screen (put it down with `place()`), and
## `row_with(home, mode)` for the card at the end of a run.

## The popup this button opened is gone again and the run goes on.
signal closed

const SIDE := 76.0

var mode: int = GameMode.Mode.NORMAL
## True: only a square podium icon. False: icon and text.
var icon_only := false
var _paused_game := false


static func make_icon(for_mode: int) -> LeaderboardButton:
	var btn := LeaderboardButton.new()
	btn.mode = for_mode
	btn.icon_only = true
	btn.custom_minimum_size = Vector2(SIDE, SIDE)
	return btn


static func make_wide(for_mode: int) -> LeaderboardButton:
	var btn := LeaderboardButton.new()
	btn.mode = for_mode
	btn.custom_minimum_size = Vector2(0.0, 80.0)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return btn


## The last row of a results card: the leaderboard next to the card's Home button.
static func row_with(home: Button, for_mode: int) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	row.add_child(make_wide(for_mode))
	home.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(home)
	return row


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	focus_mode = Control.FOCUS_NONE
	if icon_only:
		UITheme.style_chunky_button(self, UITheme.CARD_WHITE, UITheme.CARD_SHADOW, UITheme.TEXT_DARK, 20, 29, false)
	else:
		UITheme.style_chunky_button(self, UITheme.GOLD, UITheme.GOLD_SHADOW, Color.WHITE, 26, 26)
	pressed.connect(open_board)
	Loc.language_changed.connect(_on_language_changed)
	refresh()


func _exit_tree() -> void:
	if Loc.language_changed.is_connected(_on_language_changed):
		Loc.language_changed.disconnect(_on_language_changed)
	_go_on()  # Never leave a paused tree behind for the next scene.


func refresh() -> void:
	if icon_only:
		UITheme.set_button_icon(self, "podium", 36.0, UITheme.GOLD_SHADOW)
		tooltip_text = Loc.t("lb.title")
	else:
		UITheme.set_button_content(self, "podium", Loc.t("lb.button"), 26, Color.WHITE, UITheme.GOLD_SHADOW.darkened(0.2), 28.0)


## Fourth in the row of round buttons, or below the first one where the score (which starts at
## `score_left`) needs the room.
func place(top: float, score_left: float) -> void:
	position = Vector2(300.0, top) if score_left >= 300.0 + SIDE + 8.0 else Vector2(24.0, top + SIDE + 16.0)


func open_board() -> void:
	var modal := _get_modal()
	if modal.is_open():
		return
	if not get_tree().paused:
		get_tree().paused = true
		_paused_game = true
	modal.closed.connect(_on_modal_closed, CONNECT_ONE_SHOT)
	modal.move_to_front()
	modal.open(mode)


func _on_modal_closed() -> void:
	_go_on()
	closed.emit()


func _go_on() -> void:
	if _paused_game:
		_paused_game = false
		get_tree().paused = false


## The scene's own leaderboards popup; all the buttons of a scene share it.
func _get_modal() -> LeaderboardModal:
	var scene: Node = self
	while scene.get_parent() is CanvasItem:
		scene = scene.get_parent()
	for child in scene.get_children():
		if child is LeaderboardModal:
			return child
	var modal := LeaderboardModal.new()
	scene.add_child(modal)
	return modal


func _on_language_changed(_code: String) -> void:
	refresh()
