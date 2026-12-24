class_name PopupCenter
extends CenterContainer

## Holds a popup's card in the middle of the screen. On wide screens, which are short, it stays clear of
## the ad and shrinks a card that would not fit. Upright screens get a plain CenterContainer, unless the
## card is so tall that the ad would cover its top (upright tablets).

const EDGE := 12.0

## Kept free at the bottom of a wide screen (the island's walkthrough puts its card there).
var bottom_room := 0.0:
	set(value):
		if bottom_room != value:
			bottom_room = value
			_fit()


var _upright_grow := Control.GROW_DIRECTION_END


func _ready() -> void:
	_upright_grow = grow_vertical
	minimum_size_changed.connect(_fit)
	get_viewport().size_changed.connect(_fit)
	AdManager.banner_height_changed.connect(func(_height: int) -> void: _fit())
	_fit()


func _fit() -> void:
	if not is_inside_tree():
		return
	var vp := get_viewport()
	var view := vp.get_visible_rect().size
	var need := get_combined_minimum_size()
	if not WideLayout.is_wide(vp) and (view.y - need.y) * 0.5 >= WideLayout.top_inset(vp):
		offset_top = 0.0
		offset_bottom = 0.0
		grow_vertical = _upright_grow
		scale = Vector2.ONE
		return
	grow_vertical = Control.GROW_DIRECTION_END
	offset_top = WideLayout.top_inset(vp) + EDGE
	offset_bottom = -(bottom_room + EDGE)
	var room := Vector2(view.x - 2.0 * EDGE, view.y + offset_bottom - offset_top)
	var k := minf(minf(room.x / maxf(need.x, 1.0), room.y / maxf(need.y, 1.0)), 1.0)
	# A card that needs more grows past the offsets, down and to both sides: scaled from the top
	# middle it ends up exactly in the room there is.
	pivot_offset = Vector2(maxf(view.x, need.x) * 0.5, 0.0)
	scale = Vector2(k, k)
