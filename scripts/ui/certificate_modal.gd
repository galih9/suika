class_name CertificateModal
extends Control

## A new certificate (see Certificates) on its paper: its medal, what it does from now on, and what came with
## it. Opened from the HUD it lists all of them, those still to earn in grey.

const LIST_WIDTH := 640.0
const MEDAL := Vector2(36.0, 46.0)  # Pixels in the picture.
const PAPER := preload("res://assets/certificates/paper.png")
const PAPER_CORNER := 64
const INK := Color("#5B3A1A")
const INK_SOFT := Color("#96703F")
const NOT_YET := Color(0.35, 0.4, 0.5, 0.45)

var _dim: ColorRect
var _paper: PanelContainer
var _paper_title: Label
var _name_label: Label
var _for_label: Label
var _medal: TextureRect
var _from_now_label: Label
var _perk_label: Label
var _ruby_label: Label
var _gift_row: HBoxContainer
var _gift_label: Label
var _take_button: Button
var _list_card: PanelContainer
var _list_title: Label
var _count_label: Label
var _intro_label: Label
var _list: GridContainer
var _done_button: Button
var _building := -1  # Whose new certificate it is, or -1 for the list.
var _is_open := false


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_dim = ColorRect.new()
	_dim.color = Color(0.1, 0.16, 0.3, 0.6)
	_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dim.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and (event as InputEventMouseButton).pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			close()
	)
	add_child(_dim)
	_build_paper()
	_build_list()


func _add_card(style: StyleBox, width: float) -> PanelContainer:
	var center := PopupCenter.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(width, 0.0)
	card.add_theme_stylebox_override("panel", style)
	center.add_child(card)
	return card


func _build_paper() -> void:
	var style := StyleBoxTexture.new()
	style.texture = PAPER
	style.set_texture_margin_all(PAPER_CORNER)
	style.set_content_margin_all(PAPER_CORNER)
	_paper = _add_card(style, 640.0)
	_paper.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var col := VBoxContainer.new()
	col.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	col.add_theme_constant_override("separation", 10)
	_paper.add_child(col)
	_paper_title = _add_label(col, 50, INK)
	_for_label = _add_label(col, 21, INK_SOFT)
	_medal = _make_medal(5.0)
	col.add_child(_medal)
	_name_label = _add_label(col, 34, INK)
	_from_now_label = _add_label(col, 20, INK_SOFT)
	_perk_label = _add_label(col, 27, UITheme.GREEN_SHADOW.darkened(0.15))

	var ruby_row := HBoxContainer.new()
	ruby_row.alignment = BoxContainer.ALIGNMENT_CENTER
	ruby_row.add_theme_constant_override("separation", 8)
	col.add_child(ruby_row)
	var ruby := PixelIcons.make_rect("ruby", 38.0, UITheme.RUBY)
	ruby.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ruby_row.add_child(ruby)
	_ruby_label = UITheme.make_label("", 36, UITheme.RUBY, true)
	ruby_row.add_child(_ruby_label)
	_gift_row = HBoxContainer.new()
	_gift_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_gift_row.add_theme_constant_override("separation", 14)
	col.add_child(_gift_row)
	_gift_label = _add_label(col, 20, INK_SOFT)
	_take_button = _add_button(col)


func _build_list() -> void:
	_list_card = _add_card(UITheme.make_card_style(UITheme.CARD_WHITE, UITheme.CARD_SHADOW, 34, 26, 22, 9), LIST_WIDTH)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	_list_card.add_child(col)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	col.add_child(header)
	var icon := PixelIcons.make_rect("medal", 40.0, UITheme.PURPLE)
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	header.add_child(icon)
	_list_title = UITheme.make_label("", 38, UITheme.TEXT_DARK, true)
	_list_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(_list_title)
	_count_label = UITheme.make_label("", 30, UITheme.GOLD_SHADOW, true)
	header.add_child(_count_label)
	var close_btn := UITheme.make_icon_button("close", UITheme.CARD_WHITE, UITheme.CARD_SHADOW, UITheme.TEXT_MUTED, 60.0, 26.0)
	close_btn.pressed.connect(close)
	header.add_child(close_btn)
	_intro_label = _add_label(col, 20, UITheme.TEXT_MUTED)
	_intro_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_list = GridContainer.new()
	_list.add_theme_constant_override("h_separation", 12)
	_list.add_theme_constant_override("v_separation", 10)
	col.add_child(_list)
	_done_button = _add_button(col)


func _add_label(parent: Control, font_size: int, color: Color) -> Label:
	var label := UITheme.make_label("", font_size, color, true)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size = Vector2(500.0, 0.0)
	parent.add_child(label)
	return label


func _add_button(parent: Control) -> Button:
	var button := Button.new()
	button.custom_minimum_size = Vector2(0.0, 80.0)
	button.focus_mode = Control.FOCUS_NONE
	UITheme.style_primary_button(button, 28, 32)
	button.pressed.connect(close)
	parent.add_child(button)
	return button


static func _make_medal(zoom: float) -> TextureRect:
	var pic := _picture(null, MEDAL * zoom)
	pic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	pic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return pic


static func _picture(tex: Texture2D, min_size: Vector2) -> TextureRect:
	var pic := TextureRect.new()
	pic.texture = tex
	pic.custom_minimum_size = min_size
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return pic


func refresh_language() -> void:
	if not _is_open:
		return
	_paper.visible = _building >= 0
	_list_card.visible = _building < 0
	if _building >= 0:
		_fill_paper()
	else:
		_fill_list()


func _fill_paper() -> void:
	var c := Certificates.of(_building)
	_paper_title.text = Loc.t("cert.title")
	_for_label.text = Loc.t("cert.for")
	_medal.texture = Certificates.medal(_building)
	_name_label.text = Loc.t(MergeBoard.item_name_key(_building))
	_from_now_label.text = Loc.t("cert.from_now")
	_perk_label.text = Certificates.describe(_building)
	_ruby_label.text = "+%d" % int(c["rubies"])
	_clear(_gift_row)
	for id: int in c["gift"]:
		_gift_row.add_child(_picture(MergeBoard.item_texture(id), Vector2(104.0, 104.0)))
	_gift_label.text = Loc.t("cert.gift")
	_take_button.text = Loc.t("tutorial.got_it")


func _fill_list() -> void:
	_list_title.text = Loc.t("cert.all")
	_count_label.text = "%d/%d" % [SaveManager.get_certificates().size(), Certificates.ALL.size()]
	_intro_label.text = Loc.t("cert.intro")
	_done_button.text = Loc.t("skin.done")
	_clear(_list)
	_list.columns = 2 if WideLayout.is_wide(get_viewport()) else 1
	for c in Certificates.ALL:
		_list.add_child(_make_row(c["building"]))


func _make_row(building: int) -> Control:
	var earned := Certificates.has(building)
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", UITheme.make_chunky_style(Color("#FFF9E8") if earned else Color("#ECEFF2"), Color("#EBCB84") if earned else Color("#D3DCE4"), 22, false, 14, 8))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	panel.add_child(row)
	var medal := _make_medal(2.0)
	medal.texture = Certificates.medal(building)
	medal.modulate = Color.WHITE if earned else NOT_YET
	row.add_child(medal)
	var texts := VBoxContainer.new()
	texts.alignment = BoxContainer.ALIGNMENT_CENTER
	texts.add_theme_constant_override("separation", 0)
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(texts)
	for line in [[Loc.t(MergeBoard.item_name_key(building)), 26, INK if earned else UITheme.TEXT_MUTED], [Certificates.describe(building), 20, UITheme.GREEN_SHADOW.darkened(0.15) if earned else UITheme.TEXT_MUTED]]:
		var label := _add_label(texts, line[1], line[2])
		label.text = line[0]
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		label.custom_minimum_size.x = 440.0
	return panel


static func _clear(box: Control) -> void:
	for child in box.get_children():
		box.remove_child(child)
		child.queue_free()


## The new certificate of `building`, or without one the list.
func open(building: int = -1) -> void:
	if _is_open:
		return
	_is_open = true
	_building = building
	refresh_language()
	visible = true
	var card := _paper if building >= 0 else _list_card
	card.reset_size()
	if building >= 0:
		AudioManager.play_unlock()
	else:
		AudioManager.play_click()
	_dim.modulate.a = 0.0
	card.pivot_offset = card.size * 0.5
	card.scale = Vector2(0.85, 0.85)
	card.modulate.a = 0.0
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_dim, "modulate:a", 1.0, 0.18)
	tw.tween_property(card, "modulate:a", 1.0, 0.14)
	tw.tween_property(card, "scale", Vector2.ONE, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await get_tree().process_frame
	card.pivot_offset = card.size * 0.5
	if building >= 0:
		for color: Color in [UITheme.GOLD, UITheme.PINK]:
			var burst := PixelBurst.new()
			burst.color = color
			burst.count = 24
			burst.position = _medal.get_global_rect().get_center() - get_global_rect().position
			add_child(burst)


func close() -> void:
	if not _is_open:
		return
	_is_open = false
	AudioManager.play_click()
	var card := _paper if _building >= 0 else _list_card
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_dim, "modulate:a", 0.0, 0.14)
	tw.tween_property(card, "modulate:a", 0.0, 0.12)
	tw.chain().tween_callback(func() -> void: visible = _is_open)


func is_open() -> bool:
	return _is_open
