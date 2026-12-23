class_name CloudChoiceModal
extends Control

## Asks which progress to go on with when this phone and the player's Google account each have something the
## other lacks (see CloudSave). A tap on a card only selects it: it takes the button below to decide, because
## the other one is lost. Closing it leaves both as they are.

var _dim: ColorRect
var _card: PanelContainer
var _title_label: Label
var _body_label: Label
var _list: VBoxContainer
var _later_button: Button
var _keep_button: Button
var _choices: Array[Dictionary] = []
var _cards: Array[Button] = []
var _picked := -1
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


func _build() -> void:
	_dim = ColorRect.new()
	_dim.color = Color(0.1, 0.16, 0.3, 0.6)
	_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	_card = PanelContainer.new()
	_card.custom_minimum_size = Vector2(620, 0)
	_card.add_theme_stylebox_override("panel", UITheme.make_card_style(UITheme.CARD_WHITE, UITheme.CARD_SHADOW, 34, 26, 24, 9))
	center.add_child(_card)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 14)
	_card.add_child(col)

	var icon := PixelIcons.make_rect("cloud", 72.0, UITheme.BLUE)
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(icon)
	_title_label = _add_label(col, 34, UITheme.TEXT_DARK, true)
	_body_label = _add_label(col, 22, UITheme.TEXT_MUTED)

	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 12)
	col.add_child(_list)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	col.add_child(row)
	_later_button = _add_button(row)
	UITheme.style_secondary_button(_later_button, 26, 24)
	_later_button.pressed.connect(_on_later)
	_keep_button = _add_button(row)
	UITheme.style_primary_button(_keep_button, 26, 24)
	_keep_button.pressed.connect(_on_keep)


func _add_label(parent: Control, font_size: int, color: Color, bold: bool = false) -> Label:
	var lbl := UITheme.make_label("", font_size, color, bold)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.custom_minimum_size = Vector2(560, 0)
	parent.add_child(lbl)
	return lbl


func _add_button(parent: Control) -> Button:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(0, 84)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.focus_mode = Control.FOCUS_NONE
	parent.add_child(btn)
	return btn


func _make_choice_card(choice: Dictionary, index: int) -> Button:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(0, 176)
	btn.focus_mode = Control.FOCUS_NONE
	btn.pressed.connect(_pick.bind(index))
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 16)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	btn.add_child(box)

	var place := Loc.t("cloud.this_phone") if choice["here"] else Loc.t("cloud.account")
	if not String(choice["phone_name"]).is_empty():
		place += " (%s)" % String(choice["phone_name"]).left(18)
	box.add_child(UITheme.make_label(place, 26, UITheme.TEXT_DARK, true))

	var s: Dictionary = choice["summary"]
	var money := HBoxContainer.new()
	money.mouse_filter = Control.MOUSE_FILTER_IGNORE
	money.add_theme_constant_override("separation", 8)
	box.add_child(money)
	money.add_child(PixelIcons.make_rect("coin", 24.0, UITheme.GOLD))
	money.add_child(UITheme.make_label(UITheme.format_number(int(s["cash"])), 22, UITheme.TEXT_DARK, true))
	money.add_child(PixelIcons.make_rect("ruby", 24.0, UITheme.RUBY))
	money.add_child(UITheme.make_label(UITheme.format_number(int(s["rubies"])), 22, UITheme.TEXT_DARK, true))
	var facts := "   ".join([Loc.t("cloud.lands", [s["lands"]]), Loc.t("cloud.items", [s["items"]]), Loc.t("cloud.best", [UITheme.format_number(int(s["best"]))])])
	box.add_child(UITheme.make_label(facts, 20, UITheme.TEXT_DARK))
	box.add_child(UITheme.make_label(Loc.t("cloud.last_played", [_local_time(int(choice["played_at"]))]), 18, UITheme.TEXT_MUTED))
	return btn


static func _local_time(unix: int) -> String:
	var bias := int(Time.get_time_zone_from_system()["bias"]) * 60
	return Time.get_datetime_string_from_unix_time(unix + bias, true).left(16)


func _pick(index: int) -> void:
	_picked = index
	AudioManager.play_click()
	_refresh_picked()


func _refresh_picked() -> void:
	for i in range(_cards.size()):
		var on := i == _picked
		var style := UITheme.make_card_style(Color("#E8F9E5") if on else Color("#F4FAFD"), UITheme.GREEN if on else Color("#D3E6EE"), 24, 18, 14, 5)
		for state in ["normal", "hover", "pressed"]:
			_cards[i].add_theme_stylebox_override(state, style)
	_keep_button.disabled = _picked < 0
	_keep_button.modulate.a = 0.5 if _keep_button.disabled else 1.0


func refresh_language() -> void:
	_title_label.text = Loc.t("cloud.title")
	_body_label.text = Loc.t("cloud.body")
	_later_button.text = Loc.t("cloud.later")
	_keep_button.text = Loc.t("cloud.keep")
	for c in _cards:
		_list.remove_child(c)
		c.queue_free()
	_cards.clear()
	for i in range(_choices.size()):
		var c := _make_choice_card(_choices[i], i)
		_list.add_child(c)
		_cards.append(c)
	_refresh_picked()


func open(choices: Array[Dictionary]) -> void:
	_choices = choices
	_picked = -1
	refresh_language()
	if _is_open:
		return
	_is_open = true
	visible = true
	_dim.modulate.a = 0.0
	_card.modulate.a = 0.0
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_dim, "modulate:a", 1.0, 0.18)
	tw.tween_property(_card, "modulate:a", 1.0, 0.18)


func close() -> void:
	_is_open = false
	visible = false


func is_open() -> bool:
	return _is_open


func _on_later() -> void:
	AudioManager.play_click()
	close()
	CloudSave.put_off_choice()


func _on_keep() -> void:
	if _picked < 0 or not _is_open:
		return
	AudioManager.play_click()
	close()
	CloudSave.choose(_choices[_picked])
