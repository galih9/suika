class_name LevelBadge
extends Button

## The player's level and how far it is to the next one, on the island's HUD (see Levels). With a crown at the
## top level. The scene opens LevelModal when it's tapped.

const HEIGHT := 56.0
const PAD := 14.0
const FILL_TIME := 0.5

var _icon: TextureRect
var _label: Label
var _bar: ProgressBar
var _tween: Tween


func _init() -> void:
	focus_mode = Control.FOCUS_NONE


func _ready() -> void:
	UITheme.style_chunky_button(self, UITheme.CARD_WHITE, UITheme.CARD_SHADOW, UITheme.TEXT_DARK, 21, 22, false)
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 8)
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.offset_left = PAD
	row.offset_right = -PAD
	row.offset_bottom = -6.0
	add_child(row)
	_icon = PixelIcons.make_rect("star", 30.0, UITheme.GOLD_SHADOW)
	_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(_icon)
	var col := VBoxContainer.new()
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 0)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(col)
	_label = UITheme.make_label("", 19, UITheme.TEXT_DARK, true)
	col.add_child(_label)
	_bar = make_bar(9.0)
	_bar.custom_minimum_size.x = 84.0
	col.add_child(_bar)
	refresh()
	_bar.value = _progress()


## (Not in _ready: the scene moves the badge to another row on wide screens.)
func _enter_tree() -> void:
	SaveManager.xp_changed.connect(refresh)


func _exit_tree() -> void:
	if SaveManager.xp_changed.is_connected(refresh):
		SaveManager.xp_changed.disconnect(refresh)


static func make_bar(height: float) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.max_value = 1.0
	bar.step = 0.0
	bar.custom_minimum_size = Vector2(0.0, height)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for part in [["background", UITheme.CARD_BORDER], ["fill", UITheme.GOLD]]:
		var box := StyleBoxFlat.new()
		box.bg_color = part[1]
		box.set_corner_radius_all(int(height * 0.5))
		bar.add_theme_stylebox_override(part[0], box)
	return bar


## How much of the current level is done, from 0 to 1.
static func _progress() -> float:
	if Levels.is_top():
		return 1.0
	var from := Levels.xp_for(Levels.current())
	return float(SaveManager.get_xp() - from) / float(Levels.xp_for(Levels.current() + 1) - from)


func refresh() -> void:
	_icon.texture = PixelIcons.get_icon("crown" if Levels.is_top() else "star")
	_label.text = Loc.t("store.level", [Levels.current()])
	tooltip_text = Loc.t("level.title")
	custom_minimum_size = Vector2(ceilf(maxf(_label.get_combined_minimum_size().x, _bar.custom_minimum_size.x)) + 38.0 + PAD * 2.0, HEIGHT)
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(_bar, "value", _progress(), FILL_TIME)
