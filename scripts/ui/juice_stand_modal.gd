class_name JuiceStandModal
extends Control

## Opens when the player taps a production item in Merge Mode and asks whether to go play its
## mini-game: a Juice Stand offers the falling-fruit game (Play, or Frenzy with power-up fruits),
## a Dojo offers Fruit Slash, a Grill Stall offers Skewer Sizzle, a Fruit Shop offers Juice Jumble, an
## Apple Orchard offers Fruit Basket, a Bakery offers Cake Stack, a Cat
## Café offers Café Rush, a Boat Shop offers Banana Boat Dash. Confirming emits play_confirmed / frenzy_confirmed; the scene
## starts the game.

signal play_confirmed
signal frenzy_confirmed
signal closed

var _dim: ColorRect
var _card: PanelContainer
var _icon: TextureRect
var _title_label: Label
var _body_label: Label
var _beauty_label: Label
var _beauty := -1  # Garden beauty points around the stand (-1: not shown, e.g. the Dojo).
var _play_button: Button
var _cancel_button: Button
var _frenzy_button: Button
var _is_open: bool = false
var _item_id: int = MergeBoard.JUICE_STAND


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
	_dim.gui_input.connect(_on_dim_input)
	add_child(_dim)

	var center := PopupCenter.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	_card = PanelContainer.new()
	_card.custom_minimum_size = Vector2(560, 0)
	_card.add_theme_stylebox_override("panel", UITheme.make_card_style(UITheme.CARD_WHITE, UITheme.CARD_SHADOW, 34, 30, 26, 9))
	center.add_child(_card)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 14)
	_card.add_child(col)

	_icon = TextureRect.new()
	_icon.custom_minimum_size = Vector2(0.0, 200.0)
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(_icon)

	_title_label = UITheme.make_label("", 44, UITheme.TEXT_DARK, true)
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_title_label)

	_body_label = UITheme.make_label("", 24, UITheme.TEXT_MUTED)
	_body_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body_label.custom_minimum_size = Vector2(500, 0)
	col.add_child(_body_label)

	_beauty_label = UITheme.make_label("", 22, UITheme.GREEN_SHADOW, true)
	_beauty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_beauty_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_beauty_label.custom_minimum_size = Vector2(500, 0)
	col.add_child(_beauty_label)

	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 14)
	col.add_child(buttons)

	_cancel_button = Button.new()
	_cancel_button.custom_minimum_size = Vector2(0, 84)
	_cancel_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cancel_button.focus_mode = Control.FOCUS_NONE
	UITheme.style_secondary_button(_cancel_button, 26, 28)
	_cancel_button.pressed.connect(close)
	buttons.add_child(_cancel_button)

	_play_button = Button.new()
	_play_button.custom_minimum_size = Vector2(0, 84)
	_play_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_play_button.focus_mode = Control.FOCUS_NONE
	UITheme.style_primary_button(_play_button, 26, 32)
	_play_button.pressed.connect(_on_play_pressed)
	buttons.add_child(_play_button)

	# Juice Stands also offer Frenzy, the power-up flavour of the falling-fruit game.
	_frenzy_button = Button.new()
	_frenzy_button.custom_minimum_size = Vector2(0, 84)
	_frenzy_button.focus_mode = Control.FOCUS_NONE
	_frenzy_button.pressed.connect(_on_frenzy_pressed)
	col.add_child(_frenzy_button)

	refresh_language()


func refresh_language() -> void:
	_icon.texture = MergeBoard.item_texture(_item_id)
	_title_label.text = Loc.t(MergeBoard.item_name_key(_item_id))
	var prompt := "juice.prompt"
	if MergeBoard.is_dojo(_item_id):
		prompt = "dojo.prompt"
	elif MergeBoard.is_grill(_item_id):
		prompt = "grill.prompt"
	elif MergeBoard.is_fruit_shop(_item_id):
		prompt = "fruit.prompt"
	elif MergeBoard.is_orchard(_item_id):
		prompt = "orchard.prompt"
	elif MergeBoard.is_bakery(_item_id):
		prompt = "bakery.prompt"
	elif MergeBoard.is_cafe(_item_id):
		prompt = "cafe.prompt"
	elif MergeBoard.is_boat_shop(_item_id):
		prompt = "boat.prompt"
	elif GameShops.has(_item_id):
		prompt = GameShops.prompt_key(_item_id)
	_body_label.text = Loc.t(prompt)
	_cancel_button.text = Loc.t("juice.cancel")
	UITheme.set_button_content(_play_button, "play", Loc.t("menu.play"), 32, Color.WHITE, UITheme.GREEN_SHADOW.darkened(0.2), 32.0)
	var frenzy_open := Levels.is_mode_open(GameMode.Mode.FRENZY)
	_frenzy_button.disabled = not frenzy_open
	if frenzy_open:
		UITheme.style_accent_button(_frenzy_button, 26, 32)
		UITheme.set_button_content(_frenzy_button, "fire", Loc.t("menu.frenzy"), 32, Color.WHITE, UITheme.PINK_SHADOW.darkened(0.2), 32.0)
	else:
		UITheme.style_secondary_button(_frenzy_button, 26, 26)
		UITheme.set_button_content(_frenzy_button, "lock", "%s · %s" % [Loc.t("menu.frenzy"), Loc.t("store.level", [Levels.FRENZY_LEVEL])], 26, UITheme.TEXT_MUTED, Color(0, 0, 0, 0), 28.0)
	_frenzy_button.visible = MergeBoard.is_juice_stand(_item_id)
	_beauty_label.visible = _beauty >= 0
	if _beauty > 0:
		var pct := roundi(Economy.beauty_bonus(_beauty) * 100.0)
		_beauty_label.text = Loc.t("beauty.stand", [pct])
		_beauty_label.add_theme_color_override("font_color", UITheme.GREEN_SHADOW)
	elif _beauty == 0:
		_beauty_label.text = Loc.t("beauty.stand_none", [roundi(Economy.beauty_bonus(Economy.BEAUTY_MAX_POINTS) * 100.0)])
		_beauty_label.add_theme_color_override("font_color", UITheme.TEXT_MUTED)


## Shows the popup for the tapped Juice Stand tier (its art and name).
func open(item_id: int = MergeBoard.JUICE_STAND, beauty: int = -1) -> void:
	if _is_open:
		return
	_is_open = true
	_item_id = item_id
	_beauty = beauty if MergeBoard.is_small_shop(item_id) else -1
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


func _on_play_pressed() -> void:
	if not _is_open:
		return
	_is_open = false
	play_confirmed.emit()


func _on_frenzy_pressed() -> void:
	if not _is_open:
		return
	_is_open = false
	frenzy_confirmed.emit()


func _on_dim_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			close()
