class_name MissionsModal
extends Control

## Today's daily missions (see DailyMissions): what each asks, progress, its cash reward and a
## Claim button once it's done. New missions arrive every day.

signal closed

var _dim: ColorRect
var _card: PanelContainer
var _title_label: Label
var _timer_label: Label
var _list: VBoxContainer
var _ruby_box: VBoxContainer  # The ruby mission, under a heading of its own.
var _status_label: Label
var _done_button: Button
var _is_open := false
var _tick := 0.0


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
	SaveManager.missions_changed.connect(_on_missions_changed)


func _exit_tree() -> void:
	if SaveManager.missions_changed.is_connected(_on_missions_changed):
		SaveManager.missions_changed.disconnect(_on_missions_changed)


func _build() -> void:
	_dim = ColorRect.new()
	_dim.color = Color(0.1, 0.16, 0.3, 0.6)
	_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dim.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
			close()
	)
	add_child(_dim)

	var center := PopupCenter.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	_card = PanelContainer.new()
	_card.custom_minimum_size = Vector2(620, 0)
	_card.add_theme_stylebox_override("panel", UITheme.make_card_style(UITheme.CARD_WHITE, UITheme.CARD_SHADOW, 34, 26, 24, 9))
	center.add_child(_card)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	_card.add_child(col)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	col.add_child(header)
	var icon := PixelIcons.make_rect("trophy", 40.0, UITheme.GOLD_SHADOW)
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	header.add_child(icon)
	_title_label = UITheme.make_label("", 40, UITheme.TEXT_DARK, true)
	_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(_title_label)
	var close_btn := UITheme.make_icon_button("close", UITheme.CARD_WHITE, UITheme.CARD_SHADOW, UITheme.TEXT_MUTED, 60.0, 26.0)
	close_btn.pressed.connect(close)
	header.add_child(close_btn)

	_timer_label = UITheme.make_label("", 20, UITheme.TEXT_MUTED)
	col.add_child(_timer_label)

	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 10)
	col.add_child(_list)
	_ruby_box = VBoxContainer.new()
	_ruby_box.add_theme_constant_override("separation", 10)
	col.add_child(_ruby_box)

	_status_label = UITheme.make_label("", 20, UITheme.GREEN_SHADOW, true)
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_label.custom_minimum_size = Vector2(560, 0)
	col.add_child(_status_label)

	_done_button = Button.new()
	_done_button.custom_minimum_size = Vector2(0, 80)
	_done_button.focus_mode = Control.FOCUS_NONE
	UITheme.style_primary_button(_done_button, 28, 32)
	_done_button.pressed.connect(close)
	col.add_child(_done_button)

	refresh_language()


func refresh_language() -> void:
	_title_label.text = Loc.t("missions.title")
	_done_button.text = Loc.t("skin.done")
	_refresh()


func _refresh() -> void:
	_timer_label.text = Loc.t("missions.reset", [DailyMissions.time_left_text()])
	for child in _list.get_children():
		child.queue_free()
	var missions := DailyMissions.get_missions()
	var all_claimed := true
	for i in range(missions.size()):
		var m: Dictionary = missions[i]
		_list.add_child(_make_row(m, i))
		if not bool(m.get("claimed", false)):
			all_claimed = false
	for child in _ruby_box.get_children():
		child.queue_free()
	var ruby := DailyMissions.get_ruby_mission()
	_ruby_box.add_child(UITheme.make_label(Loc.t("missions.ruby_title"), 24, UITheme.RUBY_SHADOW, true))
	_ruby_box.add_child(_make_row(ruby, -1))
	all_claimed = all_claimed and bool(ruby["claimed"])
	_status_label.text = Loc.t("missions.all_done") if all_claimed else ""
	_status_label.visible = all_claimed


## `index` is the mission's place in the list, or -1 for the ruby mission.
func _make_row(m: Dictionary, index: int) -> Control:
	var ruby := index < 0
	var done := DailyMissions.is_complete(m)
	var claimed := bool(m.get("claimed", false))
	var panel := PanelContainer.new()
	var bg := Color("#EAF8E4") if done else Color("#FFF0F3") if ruby else Color("#F4FAFD")
	panel.add_theme_stylebox_override("panel", UITheme.make_chunky_style(bg, Color("#F3C3CE") if ruby else Color("#D3E6EE"), 24, false, 16, 10))
	panel.modulate = Color(1, 1, 1, 0.65) if claimed else Color.WHITE

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	panel.add_child(row)

	var text_col := VBoxContainer.new()
	text_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_col.add_theme_constant_override("separation", 6)
	row.add_child(text_col)
	var what := UITheme.make_label(DailyMissions.describe(m), 22, UITheme.TEXT_DARK, true)
	what.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	what.custom_minimum_size = Vector2(320, 0)
	text_col.add_child(what)

	# Progress bar with "3 / 5" on it.
	var goal := int(m["goal"])
	var progress := int(m["progress"])
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(0, 26)
	bar.max_value = goal
	bar.value = progress
	bar.show_percentage = false
	var back := StyleBoxFlat.new()
	back.bg_color = Color("#DCE8EE")
	back.set_corner_radius_all(10)
	var fill := StyleBoxFlat.new()
	fill.bg_color = UITheme.GREEN if done else UITheme.RUBY if ruby else UITheme.BLUE
	fill.set_corner_radius_all(10)
	bar.add_theme_stylebox_override("background", back)
	bar.add_theme_stylebox_override("fill", fill)
	var count := UITheme.make_label("%s / %s" % [UITheme.format_number(progress), UITheme.format_number(goal)], 16, UITheme.TEXT_DARK, true)
	count.set_anchors_preset(Control.PRESET_FULL_RECT)
	count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	count.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bar.add_child(count)
	text_col.add_child(bar)

	if not ruby:
		row.add_child(_make_box(m))

	var claim := Button.new()
	claim.custom_minimum_size = Vector2(150, 72)
	claim.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	claim.focus_mode = Control.FOCUS_NONE
	if claimed:
		UITheme.style_secondary_button(claim, 22, 22)
		UITheme.set_button_content(claim, "check", Loc.t("missions.claimed"), 22, UITheme.GREEN_SHADOW, Color(0, 0, 0, 0), 24.0)
		claim.disabled = true
	else:
		var face := UITheme.RUBY if ruby else UITheme.GOLD
		var shadow := UITheme.RUBY_SHADOW if ruby else UITheme.GOLD_SHADOW
		UITheme.style_chunky_button(claim, face, shadow, Color.WHITE, 24, 26)
		UITheme.set_button_content(claim, "ruby" if ruby else "coin", "+%s" % UITheme.format_number(int(m["rubies"]) if ruby else DailyMissions.cash_reward(m)), 26, Color.WHITE, shadow.darkened(0.2), 26.0)
		claim.disabled = not done
		claim.modulate = Color.WHITE if done else Color(1, 1, 1, 0.55)
		claim.pressed.connect(_on_claim.bind(index, claim))
	row.add_child(claim)
	return panel


## The box that comes with a mission's cash.
func _make_box(m: Dictionary) -> Control:
	var box_col := VBoxContainer.new()
	box_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	box_col.add_theme_constant_override("separation", 0)
	var box_icon := TextureRect.new()
	box_icon.texture = MergeBoard.item_texture(DailyMissions.reward_box(m))
	box_icon.custom_minimum_size = Vector2(48, 60)
	box_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	box_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	box_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	box_icon.tooltip_text = Loc.t(MergeBoard.item_name_key(DailyMissions.reward_box(m)))
	box_col.add_child(box_icon)
	var plus := UITheme.make_label("+1", 16, UITheme.TEXT_MUTED, true)
	plus.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box_col.add_child(plus)
	return box_col


func _on_claim(index: int, btn: Button) -> void:
	var ruby := index < 0
	var paid := DailyMissions.claim_ruby() if ruby else DailyMissions.claim(index)
	if paid <= 0:
		return
	AudioManager.play_unlock()
	var burst := PixelBurst.new()
	burst.color = UITheme.RUBY if ruby else UITheme.GOLD
	burst.position = btn.get_global_rect().get_center() - get_global_rect().position
	add_child(burst)


func _on_missions_changed() -> void:
	if visible:
		_refresh.call_deferred()


func _process(delta: float) -> void:
	if not visible:
		return
	_tick += delta
	if _tick >= 1.0:
		_tick = 0.0
		_timer_label.text = Loc.t("missions.reset", [DailyMissions.time_left_text()])


func open() -> void:
	if _is_open:
		return
	_is_open = true
	_refresh()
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
