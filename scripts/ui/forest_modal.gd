class_name ForestModal
extends Control

## Opens when the player taps a Forest in Merge Mode: clear it by paying cash, or by taking the
## Slash challenge (beat the target score to clear it for free and earn a bonus).

signal pay_pressed(cell: Vector2i)
signal challenge_pressed(cell: Vector2i)
signal closed

var _dim: ColorRect
var _card: PanelContainer
var _icon: TextureRect
var _title_label: Label
var _body_label: Label
var _status_label: Label
var _pay_button: Button
var _challenge_button: Button
var _challenge_label: Label
var _cancel_button: Button
var _is_open: bool = false
var _cell := Vector2i.ZERO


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
	SaveManager.cash_changed.connect(_on_cash_changed)


func _exit_tree() -> void:
	if SaveManager.cash_changed.is_connected(_on_cash_changed):
		SaveManager.cash_changed.disconnect(_on_cash_changed)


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
	_card.custom_minimum_size = Vector2(580, 0)
	_card.add_theme_stylebox_override("panel", UITheme.make_card_style(UITheme.CARD_WHITE, UITheme.CARD_SHADOW, 34, 30, 26, 9))
	center.add_child(_card)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 14)
	_card.add_child(col)

	_icon = TextureRect.new()
	_icon.texture = MergeBoard.ITEM_TEXTURES[MergeBoard.FOREST]
	_icon.custom_minimum_size = Vector2(0.0, 190.0)
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(_icon)

	_title_label = UITheme.make_label("", 44, UITheme.TEXT_DARK, true)
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_title_label)

	_body_label = UITheme.make_label("", 22, UITheme.TEXT_MUTED)
	_body_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body_label.custom_minimum_size = Vector2(520, 0)
	col.add_child(_body_label)

	# Challenge: the main call to action, with the target score under it.
	_challenge_button = Button.new()
	_challenge_button.custom_minimum_size = Vector2(0, 88)
	_challenge_button.focus_mode = Control.FOCUS_NONE
	UITheme.style_blue_button(_challenge_button, 26, 30)
	_challenge_button.pressed.connect(func() -> void:
		if _is_open:
			_is_open = false
			challenge_pressed.emit(_cell)
	)
	col.add_child(_challenge_button)
	_challenge_label = UITheme.make_label("", 20, UITheme.BLUE_SHADOW, true)
	_challenge_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_challenge_label)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	col.add_child(row)

	_cancel_button = Button.new()
	_cancel_button.custom_minimum_size = Vector2(0, 80)
	_cancel_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cancel_button.focus_mode = Control.FOCUS_NONE
	UITheme.style_secondary_button(_cancel_button, 26, 26)
	_cancel_button.pressed.connect(close)
	row.add_child(_cancel_button)

	_pay_button = Button.new()
	_pay_button.custom_minimum_size = Vector2(0, 80)
	_pay_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pay_button.focus_mode = Control.FOCUS_NONE
	UITheme.style_chunky_button(_pay_button, UITheme.GOLD, UITheme.GOLD_SHADOW, Color.WHITE, 26, 28)
	_pay_button.pressed.connect(func() -> void:
		if _is_open:
			pay_pressed.emit(_cell)
	)
	row.add_child(_pay_button)

	_status_label = UITheme.make_label("", 20, UITheme.DANGER_SHADOW, true)
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_label.custom_minimum_size = Vector2(520, 0)
	_status_label.visible = false
	col.add_child(_status_label)

	refresh_language()


func refresh_language() -> void:
	_title_label.text = Loc.t("merge.forest")
	_body_label.text = Loc.t("forest.prompt")
	_cancel_button.text = Loc.t("juice.cancel")
	var mode := MergeBoard.forest_challenge_mode(_cell)
	UITheme.set_button_content(_challenge_button, "play", Loc.t("forest.challenge", [GameMode.get_minigame_name(mode)]), 30, Color.WHITE, UITheme.BLUE_SHADOW.darkened(0.2), 30.0)
	_challenge_label.text = Loc.t("forest.challenge_desc", [UITheme.format_number(MergeBoard.forest_challenge_target(mode)), UITheme.format_number(Economy.forest_challenge_bonus(SaveManager.get_forests_cleared()))])
	UITheme.set_button_content(_pay_button, "coin", UITheme.format_number(MergeBoard.forest_price()), 28, Color.WHITE, UITheme.GOLD_SHADOW.darkened(0.2), 28.0)
	_refresh_pay()


func _refresh_pay() -> void:
	_pay_button.modulate = Color.WHITE if SaveManager.get_cash() >= MergeBoard.forest_price() else Color(1.0, 1.0, 1.0, 0.6)


func _on_cash_changed(_cash: int) -> void:
	_refresh_pay()


## Shown when paying failed for lack of cash.
func show_not_enough() -> void:
	_status_label.text = Loc.t("store.not_enough")
	_status_label.visible = true


func open(cell: Vector2i) -> void:
	if _is_open:
		return
	_is_open = true
	_cell = cell
	_status_label.visible = false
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
	if not visible:
		return
	_is_open = false
	AudioManager.play_click()
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_dim, "modulate:a", 0.0, 0.14)
	tw.tween_property(_card, "modulate:a", 0.0, 0.12)
	tw.tween_property(_card, "scale", Vector2(0.9, 0.9), 0.12)
	tw.chain().tween_callback(func() -> void:
		visible = false
		closed.emit()
	)


func is_open() -> bool:
	return _is_open


func _on_dim_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			close()
