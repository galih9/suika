class_name RedeemModal
extends Control

## "Say the magic word": opened from the Redeem button in Settings. The right word (see ShowcaseIsland) emits
## redeemed as soon as it's typed, without having to press the button.

signal redeemed

const LONGEST := 24  # Letters.

var _dim: ColorRect
var _room: Control  # What the on-screen keyboard leaves free.
var _card: PanelContainer
var _title_label: Label
var _body_label: Label
var _field: LineEdit
var _wrong_label: Label
var _cancel_button: Button
var _ok_button: Button
var _is_open := false
var _shake: Tween


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build()


func _build() -> void:
	_dim = ColorRect.new()
	_dim.color = Color(0.1, 0.16, 0.3, 0.6)
	_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dim.gui_input.connect(_on_dim_input)
	add_child(_dim)

	_room = Control.new()
	_room.set_anchors_preset(Control.PRESET_FULL_RECT)
	_room.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_room)
	var center := PopupCenter.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_room.add_child(center)

	_card = PanelContainer.new()
	_card.custom_minimum_size = Vector2(580, 0)
	_card.add_theme_stylebox_override("panel", UITheme.make_card_style(UITheme.CARD_WHITE, UITheme.CARD_SHADOW, 34, 30, 26, 9))
	center.add_child(_card)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 16)
	_card.add_child(col)

	var icon := PixelIcons.make_rect("sparkle", 72.0, UITheme.GOLD)
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(icon)
	_title_label = _add_label(col, 38, UITheme.TEXT_DARK, true)
	_body_label = _add_label(col, 22, UITheme.TEXT_MUTED)

	_field = LineEdit.new()
	_field.custom_minimum_size = Vector2(0, 88)
	_field.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_field.max_length = LONGEST
	_field.context_menu_enabled = false
	_field.add_theme_font_override("font", UITheme.get_font(true))
	_field.add_theme_font_size_override("font_size", 36)
	_field.add_theme_color_override("font_color", UITheme.TEXT_DARK)
	_field.add_theme_color_override("caret_color", UITheme.BLUE)
	_field.add_theme_color_override("selection_color", Color(UITheme.BLUE, 0.35))
	_field.add_theme_stylebox_override("normal", _make_input_style(UITheme.CARD_SHADOW))
	_field.add_theme_stylebox_override("focus", _make_input_style(UITheme.BLUE))
	_field.text_changed.connect(_on_text_changed)
	_field.text_submitted.connect(func(_text: String) -> void: _on_ok_pressed())
	col.add_child(_field)

	_wrong_label = _add_label(col, 22, UITheme.DANGER_SHADOW, true)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	col.add_child(row)
	_cancel_button = _add_button(row)
	UITheme.style_secondary_button(_cancel_button, 26, 28)
	_cancel_button.pressed.connect(close)
	_ok_button = _add_button(row)
	UITheme.style_primary_button(_ok_button, 26, 28)
	_ok_button.pressed.connect(_on_ok_pressed)
	refresh_language()


static func _make_input_style(border: Color) -> StyleBoxFlat:
	return UITheme.make_panel_style(Color("#F4FAFD"), border, 22, 4, 18, 10)


func _add_label(parent: Control, font_size: int, color: Color, bold: bool = false) -> Label:
	var lbl := UITheme.make_label("", font_size, color, bold)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.custom_minimum_size = Vector2(520, 0)
	parent.add_child(lbl)
	return lbl


func _add_button(parent: Control) -> Button:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(0, 84)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.focus_mode = Control.FOCUS_NONE
	parent.add_child(btn)
	return btn


func refresh_language() -> void:
	if _title_label == null:
		return
	_title_label.text = Loc.t("redeem.title")
	_body_label.text = Loc.t("redeem.body")
	_field.placeholder_text = Loc.t("redeem.placeholder")
	_wrong_label.text = Loc.t("redeem.wrong")
	_cancel_button.text = Loc.t("settings.cancel")
	_ok_button.text = Loc.t("settings.redeem")


func open() -> void:
	if _is_open:
		return
	_is_open = true
	_field.text = ""
	_field.editable = true
	_show_wrong(false)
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
	_field.grab_focus()
	await get_tree().process_frame
	_card.pivot_offset = _card.size * 0.5


func close() -> void:
	if not _is_open:
		return
	_is_open = false
	_field.release_focus()
	AudioManager.play_click()
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_dim, "modulate:a", 0.0, 0.14)
	tw.tween_property(_card, "modulate:a", 0.0, 0.12)
	tw.tween_property(_card, "scale", Vector2(0.9, 0.9), 0.12)
	tw.chain().tween_callback(func() -> void: visible = _is_open)


func is_open() -> bool:
	return _is_open


func _process(_delta: float) -> void:
	if not visible:
		return
	# The card stays in the middle of what the on-screen keyboard leaves free.
	var keyboard := 0.0
	if DisplayServer.has_feature(DisplayServer.FEATURE_VIRTUAL_KEYBOARD):
		var window := float(DisplayServer.window_get_size().y)
		keyboard = float(DisplayServer.virtual_keyboard_get_height()) * get_viewport_rect().size.y / maxf(window, 1.0)
	_room.offset_bottom = -keyboard


func _on_text_changed(text: String) -> void:
	_show_wrong(false)
	if ShowcaseIsland.is_magic_word(text):
		_accept()


func _on_ok_pressed() -> void:
	if not _is_open:
		return
	if ShowcaseIsland.is_magic_word(_field.text):
		_accept()
		return
	AudioManager.play_click()
	_show_wrong(true)
	_field.grab_focus()
	if _shake != null:
		_shake.kill()
	_field.pivot_offset = _field.size * 0.5
	_shake = create_tween()
	for angle in [2.0, -2.0, 1.2, -1.2, 0.0]:
		_shake.tween_property(_field, "rotation_degrees", angle, 0.05)


func _accept() -> void:
	if not _is_open or not _field.editable:
		return
	_field.editable = false
	_field.release_focus()
	AudioManager.play_unlock()
	redeemed.emit()


## (Its line is always kept free, so the card doesn't jump.)
func _show_wrong(on: bool) -> void:
	_wrong_label.modulate.a = 1.0 if on else 0.0


func _on_dim_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		close()
