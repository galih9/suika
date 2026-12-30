class_name GoalHelp
extends Control

## For players who are stuck: once nothing has been touched for a while, the tutorial's arrow comes back and
## points at the next step of the goal on the card. Any touch sends it away. Only on the first levels.

const WAIT := 15.0
const LAST_LEVEL := 5

var _game: Node  # The Merge Mode scene (merge_game.gd).
var _board: MergeBoard
var _idle := 0.0
var _shown := false


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func setup(game: Node, board: MergeBoard) -> void:
	_game = game
	_board = board


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton or event is InputEventScreenTouch or event is InputEventScreenDrag:
		_idle = 0.0


func _process(delta: float) -> void:
	_idle += delta
	var show_now := _idle >= WAIT and Levels.current() <= LAST_LEVEL and not targets().is_empty()
	if show_now or _shown:
		_shown = show_now
		queue_redraw()


func is_showing() -> bool:
	return _shown


## Where the arrow goes: one spot to tap, or two to drag between. Empty while something else is going on.
func targets() -> Array[Vector2]:
	var out: Array[Vector2] = []
	var card: GoalCard = _game._goal_card
	if not card.is_visible_in_tree() or _board.is_expand_mode() or _board.is_dragging() or _game.is_popup_open():
		return out
	if card.is_met():
		out.append(card.get_global_rect().get_center())
		return out
	var step := card.get_step()
	if step.is_empty():
		return out
	match int(step["do"]):
		IslandGoals.Next.PLACE:
			var button: Button = _game.get_stash_button(int(step["item"]))
			if button != null and button.is_visible_in_tree():
				out.append(button.get_global_rect().get_center())
				return out
		IslandGoals.Next.MERGE:
			out = _board.pair_to_merge(MergeBoard.line_of(int(step["item"])))
			if not out.is_empty():
				return out
	out.append(card.get_go_button().get_global_rect().get_center())
	return out


func _draw() -> void:
	if _shown:
		Pointer.paint(self, targets(), _idle)
