class_name GoalCard
extends Button

## Shows the island's next goal and its reward in a small card (see IslandGoals). It turns green when the
## goal is met. Until then it says what to do next for it, with a button that goes there, or to the
## mini-games when there isn't enough cash. The scene decides what a tap does.

## The card came up, went away or changed size.
signal resized_card
## "Play to earn" was tapped.
signal play_pressed

const HEIGHT := 78.0
const HELP_HEIGHT := 60.0  # More, while the goal isn't met.
const PAD := 18.0
const CHECK_EVERY := 0.5

## Set by the scene while the card has to stay away (during the tutorial).
var held_back := true
var max_width := 640.0

var _goal := {}
var _met := false
var _wait := 0.0
var _row: HBoxContainer
var _icon: TextureRect
var _small: Label
var _title: Label
var _reward: Label
var _coin: TextureRect
var _help: HBoxContainer
var _how: Label
var _go: Button
var _step := {}
var _short := false  # Of cash.


func _init() -> void:
	focus_mode = Control.FOCUS_NONE
	visible = false
	size_flags_horizontal = Control.SIZE_SHRINK_BEGIN


func _ready() -> void:
	_row = HBoxContainer.new()
	_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_row.add_theme_constant_override("separation", 12)
	_row.set_anchors_preset(Control.PRESET_FULL_RECT)
	_row.offset_left = PAD
	_row.offset_right = -PAD
	_row.anchor_bottom = 0.0
	_row.offset_bottom = HEIGHT - 6.0
	add_child(_row)

	_icon = TextureRect.new()
	_icon.custom_minimum_size = Vector2(52.0, 52.0)
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_row.add_child(_icon)

	var texts := VBoxContainer.new()
	texts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	texts.alignment = BoxContainer.ALIGNMENT_CENTER
	texts.add_theme_constant_override("separation", -4)
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_row.add_child(texts)
	_small = UITheme.make_label("", 17, UITheme.TEXT_MUTED, true)
	texts.add_child(_small)
	_title = UITheme.make_label("", 22, UITheme.TEXT_DARK, true)
	_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	texts.add_child(_title)

	_coin = PixelIcons.make_rect("coin", 26.0, UITheme.GOLD_SHADOW)
	_coin.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_row.add_child(_coin)
	_reward = UITheme.make_label("", 24, UITheme.GOLD_SHADOW, true)
	_reward.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_row.add_child(_reward)

	_help = HBoxContainer.new()
	_help.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_help.add_theme_constant_override("separation", 12)
	_help.set_anchors_preset(Control.PRESET_FULL_RECT)
	_help.offset_left = PAD
	_help.offset_right = -PAD
	_help.offset_top = HEIGHT - 8.0
	_help.offset_bottom = -14.0
	add_child(_help)
	_how = UITheme.make_label("", 18, UITheme.BLUE_SHADOW, true)
	_how.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_how.add_theme_constant_override("line_spacing", -2)
	_how.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_help.add_child(_how)
	_go = Button.new()
	_go.focus_mode = Control.FOCUS_NONE
	_go.pressed.connect(func() -> void: (play_pressed if _short else pressed).emit())
	_help.add_child(_go)
	refresh()


func _process(delta: float) -> void:
	_wait -= delta
	if _wait <= 0.0:
		_wait = CHECK_EVERY
		check()


func get_goal() -> Dictionary:
	return _goal


func is_met() -> bool:
	return _met


## The next step for the goal (see IslandGoals.next_step); {} if it's met or there is none.
func get_step() -> Dictionary:
	return _step


func get_go_button() -> Button:
	return _go


## Looks whether there's another goal now, or whether this one is met.
func check() -> void:
	var goal := {} if held_back or not SaveManager.is_merge_tutorial_done() else IslandGoals.current()
	var met := not goal.is_empty() and IslandGoals.is_met(goal)
	if goal == _goal and met == _met:
		if not goal.is_empty() and not met:
			_refresh_help()
		return
	var cheer := met and goal == _goal  # Reached while the player was at it.
	_goal = goal
	_met = met
	refresh()
	if cheer:
		AudioManager.play_toast(true)
		pivot_offset = size * 0.5
		var tw := create_tween()
		tw.tween_property(self, "scale", Vector2(1.08, 1.08), 0.12)
		tw.tween_property(self, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func refresh() -> void:
	if _row == null:
		return
	visible = not _goal.is_empty()
	if visible:
		if _met:
			UITheme.style_chunky_button(self, UITheme.GREEN, UITheme.GREEN_SHADOW, Color.WHITE, 22, 22, false)
		else:
			UITheme.style_chunky_button(self, UITheme.CARD_WHITE, UITheme.CARD_SHADOW, UITheme.TEXT_DARK, 22, 22, false)
		var dark := Color.WHITE if _met else UITheme.TEXT_DARK
		_small.add_theme_color_override("font_color", Color.WHITE if _met else UITheme.TEXT_MUTED)
		_title.add_theme_color_override("font_color", dark)
		_reward.add_theme_color_override("font_color", Color.WHITE if _met else UITheme.GOLD_SHADOW)
		_coin.modulate = Color.WHITE if _met else UITheme.GOLD_SHADOW
		var is_land: bool = _goal["kind"] == IslandGoals.LAND
		_icon.texture = PixelIcons.get_icon("land") if is_land else MergeBoard.item_texture(int(_goal["item"]))
		_icon.modulate = dark if is_land and _met else UITheme.BLUE if is_land else Color.WHITE
		_small.text = Loc.t("goal.done") if _met else Loc.t("goal.next")
		_title.text = IslandGoals.describe(_goal)
		_reward.text = "+" + UITheme.format_number(int(_goal["cash"]))
		_refresh_help(true)
		_fit()
	resized_card.emit()


## What to do next, and the button for it. Only what changed is redone, as this is looked at all the time.
func _refresh_help(anew: bool = false) -> void:
	_help.visible = not _met
	var step := {} if _met else IslandGoals.next_step(_goal)
	if _met:
		_step = step
		return
	var text := IslandGoals.explain(step)
	var short := IslandGoals.needs_cash(step)
	if not anew and text == _how.text and short == _short:
		return
	_step = step
	_short = short
	_how.text = text
	if short:
		UITheme.style_chunky_button(_go, UITheme.GREEN, UITheme.GREEN_SHADOW, Color.WHITE, 18, 18)
	else:
		UITheme.style_chunky_button(_go, UITheme.BLUE, UITheme.BLUE_SHADOW, Color.WHITE, 18, 18)
	var label := UITheme.set_button_content(_go, "play" if short else "", Loc.t("goal.play" if short else "goal.show"), 19, Color.WHITE, (UITheme.GREEN_SHADOW if short else UITheme.BLUE_SHADOW).darkened(0.2), 20.0)
	_go.custom_minimum_size = Vector2(ceilf(label.get_combined_minimum_size().x) + (64.0 if short else 36.0), 48.0)
	if not anew:
		_fit()
		resized_card.emit()


## As wide as its text, up to `max_width`.
func _fit() -> void:
	var font := _title.get_theme_font("font")
	var title_w := font.get_string_size(_title.text, HORIZONTAL_ALIGNMENT_LEFT, -1, _title.get_theme_font_size("font_size")).x + 4.0
	_title.custom_minimum_size.x = 0.0
	var rest := _row.get_combined_minimum_size().x + PAD * 2.0
	var small_w := _small.get_combined_minimum_size().x
	var width := rest - small_w + maxf(small_w, title_w)
	if not _met:
		width = maxf(width, _help.get_combined_minimum_size().x + PAD * 2.0)
	custom_minimum_size = Vector2(minf(width, max_width), HEIGHT if _met else HEIGHT + HELP_HEIGHT)
	reset_size()


func set_max_width(width: float) -> void:
	if not is_equal_approx(width, max_width):
		max_width = width
		if visible:
			_fit()
