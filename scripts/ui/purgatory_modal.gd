class_name PurgatoryModal
extends Control

## Asks before the Purgatory Potion destroys a land for good: what is on it, and how many rubies will be
## left behind. Emits confirmed, or closed when the player thinks better of it (the potion is kept).

signal confirmed
signal closed

var _dim: ColorRect
var _card: PanelContainer
var _title_label: Label
var _body_label: Label
var _counts_label: Label
var _rubies_label: Label
var _warning_label: Label
var _cancel_button: Button
var _confirm_button: Button
var _is_open := false
var _info := {}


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
	_dim.color = Color(0.2, 0.04, 0.1, 0.5)
	_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dim.gui_input.connect(_on_dim_input)
	add_child(_dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	_card = PanelContainer.new()
	_card.custom_minimum_size = Vector2(580, 0)
	_card.add_theme_stylebox_override("panel", UITheme.make_card_style(UITheme.CARD_WHITE, UITheme.CARD_SHADOW, 34, 30, 26, 9))
	center.add_child(_card)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 14)
	_card.add_child(col)

	var icon := TextureRect.new()
	icon.texture = MergeBoard.item_texture(MergeBoard.PURGATORY_POTION)
	icon.custom_minimum_size = Vector2(0.0, 160.0)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(icon)

	_title_label = _add_label(col, 38, UITheme.TEXT_DARK, true)
	_body_label = _add_label(col, 22, UITheme.TEXT_MUTED)
	_counts_label = _add_label(col, 22, UITheme.TEXT_DARK, true)
	_rubies_label = _add_label(col, 24, UITheme.RUBY_SHADOW, true)
	_warning_label = _add_label(col, 22, UITheme.DANGER_SHADOW, true)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	col.add_child(row)
	_cancel_button = _add_button(row)
	UITheme.style_secondary_button(_cancel_button, 26, 28)
	_cancel_button.pressed.connect(close)
	_confirm_button = _add_button(row)
	UITheme.style_chunky_button(_confirm_button, UITheme.DANGER_RED, UITheme.DANGER_SHADOW, Color.WHITE, 28, 26)
	_confirm_button.pressed.connect(func() -> void:
		if _is_open:
			close()
			confirmed.emit()
	)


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
	if _info.is_empty():
		return
	_title_label.text = Loc.t("purgatory.title")
	_body_label.text = Loc.t("purgatory.body")
	_counts_label.text = Loc.t("purgatory.counts", [_info["buildings"], _info["others"], _info["forests"]])
	_rubies_label.text = Loc.t("purgatory.rubies", [_info["rubies"]])
	var warnings: Array[String] = []
	if int(_info["grand"]) >= 0:
		warnings.append(Loc.t("purgatory.grand", [Loc.t(MergeBoard.item_name_key(int(_info["grand"])))]))
	if _info["shared"]:
		warnings.append(Loc.t("purgatory.shared"))
	_warning_label.text = "\n".join(warnings)
	_warning_label.visible = not warnings.is_empty()
	_cancel_button.text = Loc.t("settings.cancel")
	_confirm_button.text = Loc.t("purgatory.confirm")


## `info` is what MergeBoard.land_contents says about the land.
func open(info: Dictionary) -> void:
	if _is_open:
		return
	_is_open = true
	_info = info
	refresh_language()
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
	closed.emit()
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_dim, "modulate:a", 0.0, 0.14)
	tw.tween_property(_card, "modulate:a", 0.0, 0.12)
	tw.tween_property(_card, "scale", Vector2(0.9, 0.9), 0.12)
	tw.chain().tween_callback(func() -> void: visible = _is_open)


func is_open() -> bool:
	return _is_open


func _on_dim_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		close()
