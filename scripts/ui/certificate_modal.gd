class_name CertificateModal
extends Control

## A new certificate (see Certificates) on its paper: its medal, what it does from now on, and what came with
## it. The ones the player has are in the collection book (see BookModal).

const MEDAL := Vector2(36.0, 46.0)  # Pixels in the picture.
const PAPER := preload("res://assets/certificates/paper.png")
const PAPER_CORNER := 64
const INK := Color("#5B3A1A")
const INK_SOFT := Color("#96703F")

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
var _building := -1  # Whose certificate it is.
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
	_medal = make_medal(5.0)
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


static func make_medal(zoom: float) -> TextureRect:
	var pic := picture(null, MEDAL * zoom)
	pic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	pic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return pic


static func picture(tex: Texture2D, min_size: Vector2) -> TextureRect:
	var pic := TextureRect.new()
	pic.texture = tex
	pic.custom_minimum_size = min_size
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return pic


func refresh_language() -> void:
	if _is_open:
		_fill_paper()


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
		_gift_row.add_child(picture(MergeBoard.item_texture(id), Vector2(104.0, 104.0)))
	_gift_label.text = Loc.t("cert.gift")
	_take_button.text = Loc.t("tutorial.got_it")


static func _clear(box: Control) -> void:
	for child in box.get_children():
		box.remove_child(child)
		child.queue_free()


## The new certificate of `building`.
func open(building: int) -> void:
	if _is_open:
		return
	_is_open = true
	_building = building
	refresh_language()
	visible = true
	var card := _paper
	card.reset_size()
	AudioManager.play_unlock()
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
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_dim, "modulate:a", 0.0, 0.14)
	tw.tween_property(_paper, "modulate:a", 0.0, 0.12)
	tw.chain().tween_callback(func() -> void: visible = _is_open)


func is_open() -> bool:
	return _is_open
