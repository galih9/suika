class_name WelcomeBackModal
extends Control

## Shown on coming back to the island after a while: what the shops earned and how far the cats got with
## building in the meantime (see MergeAway). Everything has been paid already; this only tells.

signal closed

var _dim: ColorRect
var _card: PanelContainer
var _title_label: Label
var _body_label: Label
var _cash_row: HBoxContainer
var _cash_label: Label
var _sites_label: Label
var _wages_label: Label
var _limit_label: Label
var _done_button: Button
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
	_card.add_theme_stylebox_override("panel", UITheme.make_card_style(UITheme.CARD_WHITE, UITheme.CARD_SHADOW, 34, 30, 26, 9))
	center.add_child(_card)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 14)
	_card.add_child(col)

	var icon := TextureRect.new()
	icon.texture = MergeBoard.item_texture(MergeBoard.LUCKY_CAT)
	icon.custom_minimum_size = Vector2(0.0, 150.0)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(icon)

	_title_label = _add_label(col, 40, UITheme.TEXT_DARK, true)
	_body_label = _add_label(col, 22, UITheme.TEXT_MUTED)

	_cash_row = HBoxContainer.new()
	_cash_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_cash_row.add_theme_constant_override("separation", 12)
	col.add_child(_cash_row)
	var coin := PixelIcons.make_rect("coin", 48.0, UITheme.GOLD_SHADOW)
	coin.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_cash_row.add_child(coin)
	_cash_label = UITheme.make_label("", 48, UITheme.GOLD_SHADOW, true)
	_cash_row.add_child(_cash_label)

	_sites_label = _add_label(col, 22, UITheme.TEXT_DARK, true)
	_wages_label = _add_label(col, 20, UITheme.TEXT_MUTED)
	_limit_label = _add_label(col, 18, UITheme.TEXT_MUTED)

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


## A line for each building site that got further: its name, and the phase it's in or that it's open.
static func site_lines(info: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for site in info["sites"]:
		var id := int(site["id"])
		var item := Loc.t(MergeBoard.item_name_key(id))
		if site["opened"]:
			out.append(Loc.t("grand.opened", [item]))
			continue
		var phase := int(site["state"]["phase"])
		var done := floori(100.0 * float(site["state"]["work"]) / MergeGrand.work_for(id, phase))
		out.append("%s\n%s: %d%%" % [item, Loc.t("grand.phase", [phase + 1, MergeGrand.phase_count(id)]), done])
	return out


func refresh_language() -> void:
	if _info.is_empty():
		return
	var minutes := int(_info["offline"]) / 60
	var limit := int(Economy.AWAY_LIMIT) / 60
	_title_label.text = Loc.t("away.title")
	_body_label.text = Loc.t("away.body")
	_cash_label.text = "+" + UITheme.format_number(int(_info["earned"]))
	_cash_row.visible = int(_info["earned"]) > 0
	var lines := site_lines(_info)
	if _info["broke"]:
		lines.append(Loc.t("grand.no_cash"))
	if int(_info["rubies"]) > 0:
		lines.append(Loc.t("away.rubies", [int(_info["rubies"])]))
	_sites_label.text = "\n".join(lines)
	_sites_label.visible = not lines.is_empty()
	_wages_label.text = Loc.t("away.wages", [UITheme.format_number(int(_info["wages"]))])
	_wages_label.visible = int(_info["wages"]) > 0
	_limit_label.text = Loc.t("away.limit", [limit / 60])
	_limit_label.visible = minutes >= limit
	_done_button.text = Loc.t("tutorial.got_it")


## `info` is what MergeAway.settle returned.
func open(info: Dictionary) -> void:
	_info = info
	refresh_language()
	if _is_open:
		return
	_is_open = true
	visible = true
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
