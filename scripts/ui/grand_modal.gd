class_name GrandModal
extends Control

## Opens when the player taps a grand building that's still being built (see MergeGrand): how far its
## phase is, and how many cats should work on it. It keeps up with the building while it's open. Rubies
## finish the phase at once; that takes a second tap, as they're rare and it can't be undone.

signal closed

const ASK_TIME := 4.0  # Seconds the ruby button waits for its second tap.
const HOLD_FIRST := 0.45  # Holding +1 or -1 goes on by itself after this long...
const HOLD_EVERY := 0.12  # ...once every so many seconds.
const NOTE_TIME := 4.0  # And how long it says that there aren't enough.

var _board: MergeBoard
var _cell := MergeBoard.NO_CELL
var _dim: ColorRect
var _card: PanelContainer
var _icon: TextureRect
var _title_label: Label
var _phase_label: Label
var _bar: ProgressBar
var _bar_label: Label
var _less_button: Button
var _more_button: Button
var _workers_label: Label
var _wage_label: Label
var _status_label: Label
var _hint_label: Label
var _prize_row: HBoxContainer  # The certificate it's for, until the player has it.
var _prize_medal: TextureRect
var _prize_label: Label
var _rush_button: Button
var _rush_look := ""  # What the ruby button shows now.
var _ask_phase := -1  # The phase it asks about, or -1.
var _ask_left := 0.0
var _note_left := 0.0
var _close_button: Button
var _held := 0.0  # How long a +1 or -1 button has been held down.
var _is_open := false


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false


func setup(board: MergeBoard) -> void:
	_board = board


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	offset_left = 0.0
	offset_top = 0.0
	offset_right = 0.0
	offset_bottom = 0.0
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
	_card.custom_minimum_size = Vector2(580, 0)
	_card.add_theme_stylebox_override("panel", UITheme.make_card_style(UITheme.CARD_WHITE, UITheme.CARD_SHADOW, 34, 30, 26, 9))
	center.add_child(_card)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 14)
	_card.add_child(col)

	_icon = TextureRect.new()
	_icon.custom_minimum_size = Vector2(0.0, 224.0)  # Exactly the picture's own size.
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(_icon)

	_title_label = _make_line(col, 38, UITheme.TEXT_DARK, true)
	_phase_label = _make_line(col, 24, UITheme.TEXT_MUTED, true)

	_bar = ProgressBar.new()
	_bar.custom_minimum_size = Vector2(0, 36)
	_bar.max_value = 1.0
	_bar.step = 0.0
	_bar.show_percentage = false
	var back := StyleBoxFlat.new()
	back.bg_color = Color("#DCE8EE")
	back.set_corner_radius_all(14)
	var fill := StyleBoxFlat.new()
	fill.bg_color = UITheme.GOLD
	fill.set_corner_radius_all(14)
	_bar.add_theme_stylebox_override("background", back)
	_bar.add_theme_stylebox_override("fill", fill)
	_bar_label = UITheme.make_label("", 20, UITheme.TEXT_DARK, true)
	_bar_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bar_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_bar_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_bar.add_child(_bar_label)
	col.add_child(_bar)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	col.add_child(row)
	_less_button = _make_step_button(row, "-1", -1)
	var middle := VBoxContainer.new()
	middle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	middle.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	middle.add_theme_constant_override("separation", 2)
	row.add_child(middle)
	_workers_label = _make_line(middle, 28, UITheme.TEXT_DARK, true, 340.0)
	_wage_label = _make_line(middle, 21, UITheme.TEXT_MUTED, false, 340.0)
	_more_button = _make_step_button(row, "+1", 1)

	_status_label = _make_line(col, 22, UITheme.GREEN_SHADOW, true)
	_rush_button = Button.new()
	_rush_button.custom_minimum_size = Vector2(0, 80)
	_rush_button.focus_mode = Control.FOCUS_NONE
	UITheme.style_chunky_button(_rush_button, UITheme.RUBY, UITheme.RUBY_SHADOW, Color.WHITE, 28, 26)
	_rush_button.pressed.connect(_on_rush_pressed)
	col.add_child(_rush_button)

	_prize_row = HBoxContainer.new()
	_prize_row.add_theme_constant_override("separation", 12)
	col.add_child(_prize_row)
	_prize_medal = TextureRect.new()
	_prize_medal.custom_minimum_size = Vector2(72.0, 92.0)
	_prize_medal.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_prize_medal.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_prize_medal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prize_row.add_child(_prize_medal)
	_prize_label = _make_line(_prize_row, 21, UITheme.GOLD_SHADOW.darkened(0.25), true, 430.0)
	_prize_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_prize_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER

	_hint_label = _make_line(col, 19, UITheme.TEXT_MUTED, false)

	_close_button = Button.new()
	_close_button.custom_minimum_size = Vector2(0, 84)
	_close_button.focus_mode = Control.FOCUS_NONE
	UITheme.style_primary_button(_close_button, 26, 30)
	_close_button.pressed.connect(close)
	col.add_child(_close_button)


func _make_line(parent: Control, font_size: int, color: Color, bold: bool, width: float = 520.0) -> Label:
	var label := UITheme.make_label("", font_size, color, bold)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size = Vector2(width, 0)
	parent.add_child(label)
	return label


func _make_step_button(row: Control, text: String, by: int) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(84, 84)
	button.focus_mode = Control.FOCUS_NONE
	UITheme.style_blue_button(button, 26, 32)
	button.pressed.connect(_change_workers.bind(by))
	row.add_child(button)
	return button


func _process(delta: float) -> void:
	if _is_open:
		_note_left = maxf(_note_left - delta, 0.0)
		_ask_left = maxf(_ask_left - delta, 0.0)
		if _ask_left <= 0.0:
			_ask_phase = -1
		_repeat_step(delta)
		refresh_language()


## A button that's held down goes on counting, for buildings with a big crew.
func _repeat_step(delta: float) -> void:
	var by := 1 if _more_button.button_pressed and not _more_button.disabled else -1 if _less_button.button_pressed and not _less_button.disabled else 0
	if by == 0:
		_held = 0.0
		return
	_held += delta
	if _held >= HOLD_FIRST + HOLD_EVERY:
		_held -= HOLD_EVERY
		_change_workers(by)


## Shows the building as it is right now (and in the current language).
func refresh_language() -> void:
	if not _is_open:
		return
	var info := _board.grand_info(_cell)
	if info.is_empty() or info["open"]:
		close()  # Finished, or gone.
		return
	var id := int(info["id"])
	var phase := int(info["phase"])
	var hired := int(info["hired"])
	_icon.texture = MergeBoard.item_texture(id, phase + 1)
	_title_label.text = Loc.t(MergeBoard.item_name_key(id))
	_phase_label.text = Loc.t("grand.phase", [phase + 1, int(info["phases"])]) + ": " + Loc.t("grand.phase_%d_%d" % [id, phase + 1])
	var done := float(info["work"]) / float(info["need"])
	_bar.value = done
	_bar_label.text = "%d%%" % floori(done * 100.0)
	_workers_label.text = Loc.t("grand.workers", [hired, int(info["crew"])])
	_wage_label.text = Loc.t("grand.wage", [roundi(hired * Economy.WORKER_WAGE * 60.0 / Economy.WAGE_TIME)])
	_less_button.disabled = hired <= 0
	_more_button.disabled = hired >= int(info["crew"])
	_less_button.modulate.a = 0.45 if _less_button.disabled else 1.0
	_more_button.modulate.a = 0.45 if _more_button.disabled else 1.0
	var color := UITheme.GREEN_SHADOW
	if hired == 0:
		_status_label.text = Loc.t("grand.hire_hint")
		color = UITheme.TEXT_MUTED
	elif info["cut_off"]:
		_status_label.text = Loc.t("grand.cut_off")
		color = UITheme.DANGER_RED
	elif int(info["resting"]) > 0:
		_status_label.text = Loc.t("grand.no_cash")
		color = UITheme.DANGER_RED
	else:
		_status_label.text = Loc.t("grand.time_left", [ceili((float(info["need"]) - float(info["work"])) / float(hired) / 60.0)])
	_status_label.add_theme_color_override("font_color", color)
	if _ask_phase != phase:
		_ask_phase = -1  # The cats finished that one themselves.
	_refresh_rush(int(info["rush"]))
	_prize_row.visible = not Certificates.has(id)
	_prize_medal.texture = Certificates.medal(id)
	_prize_label.text = Loc.t("cert.prize", [Certificates.describe(id)])
	_hint_label.text = Loc.t("store.not_enough_rubies" if _note_left > 0.0 else "grand.move_hint")
	_hint_label.add_theme_color_override("font_color", UITheme.DANGER_SHADOW if _note_left > 0.0 else UITheme.TEXT_MUTED)
	_close_button.text = Loc.t("skin.done")


func _refresh_rush(price: int) -> void:
	_rush_button.modulate.a = 1.0 if SaveManager.get_rubies() >= price else 0.55  # A tap still says why.
	var text := Loc.t("grand.rush_sure" if _ask_phase >= 0 else "grand.rush", [price])
	if text != _rush_look:
		_rush_look = text
		UITheme.set_button_content(_rush_button, "ruby", text, 26, Color.WHITE, UITheme.RUBY_SHADOW.darkened(0.2), 32.0)


## The first tap asks, the second one pays.
func _on_rush_pressed() -> void:
	var info := _board.grand_info(_cell)
	if not _is_open or info.is_empty() or info["open"]:
		return
	if SaveManager.get_rubies() < int(info["rush"]):
		_ask_phase = -1
		_note_left = NOTE_TIME
		AudioManager.play_pop(0.6)
	elif _ask_phase != int(info["phase"]):
		_ask_phase = int(info["phase"])
		_ask_left = ASK_TIME
		_note_left = 0.0
		AudioManager.play_click()
	else:
		_ask_phase = -1
		if _board.rush_grand(_cell):
			var burst := PixelBurst.new()
			burst.color = UITheme.RUBY
			burst.position = _rush_button.get_global_rect().get_center() - get_global_rect().position
			add_child(burst)
	refresh_language()


func _change_workers(by: int) -> void:
	var info := _board.grand_info(_cell)
	if not _is_open or info.is_empty():
		return
	AudioManager.play_click()
	_board.set_workers(_cell, int(info["hired"]) + by)
	refresh_language()


func open(cell: Vector2i) -> void:
	if _is_open:
		return
	_is_open = true
	_cell = cell
	_ask_phase = -1
	_note_left = 0.0
	refresh_language()
	if not _is_open:
		return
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
