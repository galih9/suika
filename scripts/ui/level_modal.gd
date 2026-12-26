class_name LevelModal
extends Control

## The card for a new level: what was paid for it and what it opened, with a button to that in its shop.
## Tapping the level on the HUD shows the same card with the XP so far and what the next level brings.

signal show_pressed(item_id: int)
signal closed

const COLUMNS := 5
const MOST_ITEMS := 10  # More than these are only counted.

var _dim: ColorRect
var _card: PanelContainer
var _icon: TextureRect
var _title_label: Label
var _xp_bar: ProgressBar
var _xp_label: Label
var _news_label: Label
var _items: GridContainer
var _item_name: Label
var _games_label: Label
var _reward_row: HBoxContainer
var _cash_label: Label
var _ruby_icon: Control
var _ruby_label: Label
var _how_label: Label
var _show_button: Button
var _done_button: Button
var _is_open := false
var _info := {}  # What Levels.take_level_ups returned, or {} for the card about the next level.


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	offset_left = 0.0
	offset_top = 0.0
	offset_right = 0.0
	offset_bottom = 0.0
	_build()


func _build() -> void:
	_dim = ColorRect.new()
	_dim.color = Color(0.1, 0.16, 0.3, 0.6)
	_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dim.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and (event as InputEventMouseButton).pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			close()
	)
	add_child(_dim)

	var center := PopupCenter.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	_card = PanelContainer.new()
	_card.custom_minimum_size = Vector2(580, 0)
	_card.add_theme_stylebox_override("panel", UITheme.make_card_style(UITheme.CARD_WHITE, UITheme.CARD_SHADOW, 34, 30, 24, 9))
	center.add_child(_card)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	_card.add_child(col)

	_icon = PixelIcons.make_rect("star", 76.0, UITheme.GOLD)
	_icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(_icon)
	_title_label = _add_label(col, 42, UITheme.TEXT_DARK, true)
	_xp_bar = LevelBadge.make_bar(20.0)
	col.add_child(_xp_bar)
	_xp_label = _add_label(col, 20, UITheme.TEXT_MUTED, true)
	_news_label = _add_label(col, 24, UITheme.TEXT_MUTED, true)

	_items = GridContainer.new()
	_items.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_items.add_theme_constant_override("h_separation", 10)
	_items.add_theme_constant_override("v_separation", 10)
	col.add_child(_items)
	_item_name = _add_label(col, 26, UITheme.TEXT_DARK, true)
	_games_label = _add_label(col, 22, UITheme.PINK_SHADOW, true)

	_reward_row = HBoxContainer.new()
	_reward_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_reward_row.add_theme_constant_override("separation", 10)
	col.add_child(_reward_row)
	_reward_row.add_child(_reward_icon("coin", UITheme.GOLD_SHADOW))
	_cash_label = UITheme.make_label("", 36, UITheme.GOLD_SHADOW, true)
	_reward_row.add_child(_cash_label)
	_ruby_icon = _reward_icon("ruby", UITheme.RUBY)
	_reward_row.add_child(_ruby_icon)
	_ruby_label = UITheme.make_label("", 36, UITheme.RUBY, true)
	_reward_row.add_child(_ruby_label)
	_how_label = _add_label(col, 19, UITheme.TEXT_MUTED)

	_show_button = Button.new()
	_show_button.custom_minimum_size = Vector2(0, 76)
	_show_button.focus_mode = Control.FOCUS_NONE
	UITheme.style_blue_button(_show_button, 26, 28)
	_show_button.pressed.connect(_on_show_pressed)
	col.add_child(_show_button)
	_done_button = Button.new()
	_done_button.custom_minimum_size = Vector2(0, 84)
	_done_button.focus_mode = Control.FOCUS_NONE
	UITheme.style_primary_button(_done_button, 28, 32)
	_done_button.pressed.connect(close)
	col.add_child(_done_button)


func _add_label(parent: Control, font_size: int, color: Color, bold: bool = false) -> Label:
	var lbl := UITheme.make_label("", font_size, color, bold)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.custom_minimum_size = Vector2(520, 0)
	parent.add_child(lbl)
	return lbl


func _reward_icon(icon_name: String, color: Color) -> Control:
	var icon := PixelIcons.make_rect(icon_name, 38.0, color)
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return icon


func refresh_language() -> void:
	var news := not _info.is_empty()
	var level: int = _info["level"] if news else Levels.current()
	var top := level >= Levels.MOST
	var items: Array = _info["items"] if news else Levels.OPENS.get(level + 1, [])
	var modes: Array = _info["modes"] if news else Levels.modes_at(level + 1)
	_icon.texture = PixelIcons.get_icon("crown" if top else "star")
	_title_label.text = Loc.t("level.up" if news else "store.level", [level])
	_xp_bar.visible = not news and not top
	_xp_label.visible = _xp_bar.visible
	if _xp_bar.visible:
		var from := Levels.xp_for(level)
		var done := SaveManager.get_xp() - from
		var step := Levels.xp_for(level + 1) - from
		_xp_bar.value = float(done) / float(step)
		_xp_label.text = Loc.t("level.xp", [UITheme.format_number(done), UITheme.format_number(step)])

	if top:
		_news_label.text = Loc.t("level.top")
	elif not news:
		_news_label.text = Loc.t("level.next", [level + 1])
	else:
		_news_label.text = Loc.t("level.big_reward" if items.is_empty() else "level.new_items")
	_show_items(items)
	_games_label.visible = not modes.is_empty()
	_games_label.text = Loc.t("level.new_game" if modes.size() == 1 else "level.new_games", [", ".join(modes.map(GameMode.get_minigame_name))])

	var reward: Dictionary = _info if news else Levels.reward_for(level + 1)
	_reward_row.visible = news or not top
	_cash_label.text = "+" + UITheme.format_number(int(reward["cash"]))
	_ruby_label.text = "+%d" % int(reward["rubies"])
	_ruby_label.visible = int(reward["rubies"]) > 0
	_ruby_icon.visible = _ruby_label.visible
	_how_label.visible = not news and not top
	_how_label.text = Loc.t("level.how")
	_show_button.visible = news and not items.is_empty()
	UITheme.set_button_content(_show_button, "cart", Loc.t("level.show"), 28, Color.WHITE, UITheme.BLUE_SHADOW.darkened(0.2), 28.0)
	_done_button.text = Loc.t("tutorial.got_it")


## Pictures of the items, with the name if there's only one. The last place is a count if they don't all fit.
func _show_items(items: Array) -> void:
	for child in _items.get_children():
		_items.remove_child(child)
		child.queue_free()
	var fits := items.size() <= MOST_ITEMS
	var shown: Array = items if fits else items.slice(0, MOST_ITEMS - 1)
	_items.visible = not items.is_empty()
	_items.columns = clampi(items.size(), 1, COLUMNS)
	for id in shown:
		var picture := TextureRect.new()
		picture.texture = MergeBoard.item_texture(int(id))
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_items.add_child(_tile(picture, 150.0 if items.size() == 1 else 92.0))
	if not fits:
		var more := UITheme.make_label("+%d" % (items.size() - shown.size()), 30, UITheme.TEXT_MUTED, true)
		more.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		more.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_items.add_child(_tile(more, 92.0))
	_item_name.visible = items.size() == 1
	if _item_name.visible:
		_item_name.text = Loc.t(MergeBoard.item_name_key(int(items[0])))


func _tile(content: Control, side: float) -> Control:
	var tile := PanelContainer.new()
	tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile.add_theme_stylebox_override("panel", UITheme.make_chunky_style(Color("#F4FAFD"), Color("#D3E6EE"), 18, false, 8, 6))
	tile.custom_minimum_size = Vector2(side, side)
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile.add_child(content)
	return tile


## `info` is what Levels.take_level_ups returned. Without it the card is about the level the player is on.
func open(info: Dictionary = {}) -> void:
	if _is_open:
		return
	_is_open = true
	_info = info
	refresh_language()
	visible = true
	_card.reset_size()
	if info.is_empty():
		AudioManager.play_click()
	else:
		AudioManager.play_unlock()
	_dim.modulate.a = 0.0
	_card.pivot_offset = _card.size * 0.5
	_card.scale = Vector2(0.85, 0.85)
	_card.modulate.a = 0.0
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_dim, "modulate:a", 1.0, 0.18)
	tw.tween_property(_card, "modulate:a", 1.0, 0.14)
	tw.tween_property(_card, "scale", Vector2.ONE, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await get_tree().process_frame
	_card.pivot_offset = _card.size * 0.5
	if not info.is_empty():
		var burst := PixelBurst.new()
		burst.color = UITheme.GOLD
		burst.count = 26
		burst.position = _icon.get_global_rect().get_center() - get_global_rect().position
		add_child(burst)


func close() -> void:
	if not _is_open:
		return
	_is_open = false
	AudioManager.play_click()
	closed.emit()
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_dim, "modulate:a", 0.0, 0.14)
	tw.tween_property(_card, "modulate:a", 0.0, 0.12)
	tw.tween_property(_card, "scale", Vector2(0.9, 0.9), 0.12)
	tw.chain().tween_callback(func() -> void: visible = _is_open)


func is_open() -> bool:
	return _is_open


func _on_show_pressed() -> void:
	if not _is_open:
		return
	close()
	show_pressed.emit(int((_info["items"] as Array)[0]))
