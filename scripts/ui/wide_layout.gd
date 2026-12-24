class_name WideLayout
extends RefCounted

## Landscape screens (tablets, a wide window). The canvas is always at least 1280 tall, so on those it is
## 1700 to 2300 wide: screens ask here whether to use their wide arrangement. Phones held upright and
## upright tablets never do.

const RATIO := 1.1  # Wider than this for its height is "wide"; about square is not.
const TABLET_INCHES := 3.75  # 600 dp, Android's own line between phones and tablets.


static func is_wide(vp: Viewport) -> bool:
	if vp == null:
		return false
	var view := vp.get_visible_rect().size
	return view.x > view.y * RATIO


## What the notch and the ad take at the top, in viewport units.
static func top_inset(vp: Viewport) -> float:
	return UITheme.get_safe_top(vp) + AdManager.get_banner_height_in_viewport(vp)


## The margin on both sides that leaves `width` in the middle, but never less than `least`.
static func side_margin(vp: Viewport, width: float, least: float) -> int:
	if not is_wide(vp):
		return int(least)
	return int(maxf((vp.get_visible_rect().size.x - width) * 0.5, least))


## Whether a screen is a tablet's, from its size in pixels and its dots per inch.
static func is_tablet(screen: Vector2i, dpi: int) -> bool:
	return dpi > 0 and float(mini(screen.x, screen.y)) / float(dpi) >= TABLET_INCHES


## Tablets may be held any way; phones stay upright, as set in the project.
static func apply_orientation() -> void:
	if not OS.has_feature("mobile"):
		return
	var tablet := is_tablet(DisplayServer.screen_get_size(), DisplayServer.screen_get_dpi())
	DisplayServer.screen_set_orientation(DisplayServer.SCREEN_SENSOR if tablet else DisplayServer.SCREEN_PORTRAIT)
