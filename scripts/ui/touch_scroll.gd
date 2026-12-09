class_name TouchScroll
extends ScrollContainer

## A ScrollContainer that scrolls by dragging anywhere on its content with a finger (or mouse),
## even when the drag starts on a button. A press that turns into a drag past DEADZONE scrolls
## and cancels the button's press, so it doesn't fire on release. Lets go with a little fling.

const DEADZONE := 12.0  # Pixels the finger can wobble before a tap becomes a scroll.
const FRICTION := 6.0  # How fast the fling slows down (per second).
const MIN_FLING := 40.0  # Slower flings than this (px/s) just stop.

var _pressing := false
var _dragging := false
var _press_pos := Vector2.ZERO
var _last_pos := Vector2.ZERO
var _velocity := 0.0


func _ready() -> void:
	scroll_deadzone = int(DEADZONE)
	set_process_input(true)


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		_pressing = false
		_dragging = false
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index != MOUSE_BUTTON_LEFT:
			return
		if mb.pressed:
			if _owns_point(mb.position):
				_pressing = true
				_dragging = false
				_press_pos = mb.position
				_last_pos = mb.position
				_velocity = 0.0
		elif _pressing:
			_pressing = false
			if _dragging:
				_dragging = false
				if absf(_velocity) < MIN_FLING:
					_velocity = 0.0
	elif event is InputEventMouseMotion and _pressing:
		var mm := event as InputEventMouseMotion
		if not _dragging and absf(mm.position.y - _press_pos.y) > DEADZONE:
			_dragging = true
			_cancel_button_presses(self)
			_last_pos = mm.position
		if _dragging:
			var dy := mm.position.y - _last_pos.y
			_last_pos = mm.position
			scroll_vertical = int(round(float(scroll_vertical) - dy))
			var dt := maxf(get_process_delta_time(), 1.0 / 120.0)
			_velocity = lerpf(_velocity, -dy / dt, 0.5)
			get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if _pressing or absf(_velocity) < 1.0:
		return
	scroll_vertical = int(round(float(scroll_vertical) + _velocity * delta))
	_velocity *= maxf(0.0, 1.0 - FRICTION * delta)
	if absf(_velocity) < MIN_FLING:
		_velocity = 0.0


## True if a press at this screen point lands on this list (not on something drawn over it).
func _owns_point(p: Vector2) -> bool:
	if not get_global_rect().has_point(p):
		return false
	var hovered := get_viewport().gui_get_hovered_control()
	return hovered == null or hovered == self or is_ancestor_of(hovered)


## Disabling a button for an instant drops its half-finished press, so lifting the finger after
## a scroll doesn't click it.
func _cancel_button_presses(node: Node) -> void:
	for child in node.get_children():
		if child is BaseButton:
			var b := child as BaseButton
			var was := b.disabled
			b.disabled = true
			b.disabled = was
		_cancel_button_presses(child)


## True while the finger is scrolling the list (for code that wants to ignore taps then).
func is_dragging() -> bool:
	return _dragging
