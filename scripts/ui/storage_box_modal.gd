class_name StorageBoxModal
extends Control

## What's in the cardboard box: everything the player put away from the island (SaveManager.get_box). A
## tap takes one of that kind out and into the stash, from where it goes back onto the island.

const CARD_WIDTH := 620.0
const COLUMNS := 3
const TILE_HEIGHT := 158.0
const GAP := 10
const MAX_LIST_HEIGHT := 600.0

var _dim: ColorRect
var _card: PanelContainer
var _title_label: Label
var _hint_label: Label
var _status_label: Label
var _empty: VBoxContainer
var _empty_label: Label
var _scroll: TouchScroll
var _grid: GridContainer
var _done_button: Button
var _buttons := {}  # Item id -> Button
var _is_open := false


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
	SaveManager.box_changed.connect(_refresh_items)


func _exit_tree() -> void:
	if SaveManager.box_changed.is_connected(_refresh_items):
		SaveManager.box_changed.disconnect(_refresh_items)


func _build() -> void:
	_dim = ColorRect.new()
	_dim.color = Color(0.1, 0.16, 0.3, 0.6)
	_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dim.gui_input.connect(_on_dim_input)
	add_child(_dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	_card = PanelContainer.new()
	_card.custom_minimum_size = Vector2(CARD_WIDTH, 0)
	_card.add_theme_stylebox_override("panel", UITheme.make_card_style(UITheme.CARD_WHITE, UITheme.CARD_SHADOW, 34, 26, 24, 9))
	center.add_child(_card)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 14)
	_card.add_child(col)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	col.add_child(header)
	header.add_child(_picture(preload("res://assets/merge/storage_box.png"), Vector2(64.0, 60.0)))
	_title_label = UITheme.make_label("", 38, UITheme.TEXT_DARK, true)
	_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(_title_label)
	var close_btn := UITheme.make_icon_button("close", UITheme.CARD_WHITE, UITheme.CARD_SHADOW, UITheme.TEXT_MUTED, 60.0, 26.0)
	close_btn.pressed.connect(close)
	header.add_child(close_btn)

	_hint_label = _add_label(col, 20, UITheme.TEXT_MUTED)
	_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT

	_scroll = TouchScroll.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(_scroll)
	_grid = GridContainer.new()
	_grid.columns = COLUMNS
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grid.add_theme_constant_override("h_separation", GAP)
	_grid.add_theme_constant_override("v_separation", GAP)
	_scroll.add_child(_grid)

	_empty = VBoxContainer.new()
	_empty.add_theme_constant_override("separation", 16)
	col.add_child(_empty)
	_empty.add_child(_picture(preload("res://assets/merge/storage_box.png"), Vector2(192.0, 180.0)))
	_empty_label = _add_label(_empty, 24, UITheme.TEXT_DARK, true)

	_status_label = _add_label(col, 20, UITheme.GREEN_SHADOW, true)

	_done_button = Button.new()
	_done_button.custom_minimum_size = Vector2(0, 80)
	_done_button.focus_mode = Control.FOCUS_NONE
	UITheme.style_primary_button(_done_button, 28, 32)
	_done_button.pressed.connect(close)
	col.add_child(_done_button)


static func _picture(tex: Texture2D, min_size: Vector2) -> TextureRect:
	var pic := TextureRect.new()
	pic.texture = tex
	pic.custom_minimum_size = min_size
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return pic


func _add_label(parent: Control, font_size: int, color: Color, bold: bool = false) -> Label:
	var lbl := UITheme.make_label("", font_size, color, bold)
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.custom_minimum_size = Vector2(560, 0)
	parent.add_child(lbl)
	return lbl


## One tile per kind of item (oldest first), with a count.
func _refresh_items() -> void:
	if not _is_open:
		return
	for child in _grid.get_children():
		_grid.remove_child(child)
		child.queue_free()
	_buttons.clear()
	var counts := {}
	for id in SaveManager.get_box():
		counts[id] = int(counts.get(id, 0)) + 1
	for id in counts:
		_buttons[id] = _make_tile(id, counts[id])
		_grid.add_child(_buttons[id])
	var has_items := not counts.is_empty()
	_empty.visible = not has_items
	_hint_label.visible = has_items
	_scroll.visible = has_items
	var rows := ceili(float(counts.size()) / float(COLUMNS))
	_scroll.custom_minimum_size.y = minf(float(rows) * (TILE_HEIGHT + GAP), MAX_LIST_HEIGHT)


func _make_tile(item_id: int, count: int) -> Button:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(0.0, TILE_HEIGHT)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.focus_mode = Control.FOCUS_NONE
	UITheme.style_secondary_button(btn, 22, 18)
	btn.pressed.connect(_on_item_pressed.bind(item_id))
	var col := VBoxContainer.new()
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.set_anchors_preset(Control.PRESET_FULL_RECT)
	col.offset_left = 8
	col.offset_top = 8
	col.offset_right = -8
	col.offset_bottom = -12
	col.add_theme_constant_override("separation", 0)
	btn.add_child(col)
	var pic := _picture(MergeBoard.item_texture(item_id), Vector2.ZERO)
	pic.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(pic)
	var lbl := UITheme.make_label(Loc.t(MergeBoard.item_name_key(item_id)), 17, UITheme.TEXT_DARK, true)
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.custom_minimum_size.y = 44.0
	col.add_child(lbl)
	if count > 1:
		var badge := UITheme.make_label("x%d" % count, 18, Color.WHITE, true)
		var bg := StyleBoxFlat.new()
		bg.bg_color = UITheme.BLUE_SHADOW
		bg.set_corner_radius_all(10)
		bg.content_margin_left = 8
		bg.content_margin_right = 8
		badge.add_theme_stylebox_override("normal", bg)
		badge.position = Vector2(8, 8)
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(badge)
	return btn


func _on_item_pressed(item_id: int) -> void:
	if not SaveManager.box_to_stash(item_id):
		return
	AudioManager.play_pop(1.2)
	_set_status(Loc.t("store.to_stash", [Loc.t(MergeBoard.item_name_key(item_id))]))


func get_item_button(item_id: int) -> Button:
	return _buttons.get(item_id)


func _set_status(text: String) -> void:
	_status_label.text = text
	_status_label.visible = not text.is_empty()


func refresh_language() -> void:
	_title_label.text = Loc.t("box.title")
	_hint_label.text = Loc.t("box.hint")
	_empty_label.text = Loc.t("box.empty")
	_done_button.text = Loc.t("skin.done")
	_refresh_items()


func open() -> void:
	if _is_open:
		return
	_is_open = true
	_set_status("")
	refresh_language()
	_scroll.scroll_vertical = 0
	visible = true
	AudioManager.play_click()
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


func close() -> void:
	if not _is_open:
		return
	_is_open = false
	AudioManager.play_click()
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_dim, "modulate:a", 0.0, 0.14)
	tw.tween_property(_card, "modulate:a", 0.0, 0.12)
	tw.tween_property(_card, "scale", Vector2(0.9, 0.9), 0.12)
	tw.chain().tween_callback(func() -> void: visible = _is_open)


func is_open() -> bool:
	return _is_open


func _on_dim_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			close()
