class_name LeaderboardModal
extends Control

## The leaderboards of all the mini-games in one list, with the player's best score in each. A row's
## button opens that board in Google Play Games. Opened from a mini-game, that game is on top,
## highlighted. Scores go to the boards by themselves (see PlayGamesManager); mini-games whose board
## isn't there yet are "Coming soon" (see Leaderboards).

signal closed

var _dim: ColorRect
var _card: PanelContainer
var _title_label: Label
var _subtitle_label: Label
var _account_pill: PanelContainer
var _account_label: Label
var _sign_in_button: Button
var _status_label: Label
var _list: GridContainer
var _scroll: TouchScroll
var _done_button: Button
## Mode -> {"score_label", "view_button" (null while the board isn't there yet)}, in list order.
var _rows := {}
var _highlight_mode: int = -1
var _is_open: bool = false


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
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_build()

	PlayGamesManager.sign_in_changed.connect(_on_sign_in_changed)
	PlayGamesManager.score_submitted.connect(_on_score_submitted)
	PlayGamesManager.leaderboard_failed.connect(_on_leaderboard_failed)


func _exit_tree() -> void:
	if PlayGamesManager.sign_in_changed.is_connected(_on_sign_in_changed):
		PlayGamesManager.sign_in_changed.disconnect(_on_sign_in_changed)
	if PlayGamesManager.score_submitted.is_connected(_on_score_submitted):
		PlayGamesManager.score_submitted.disconnect(_on_score_submitted)
	if PlayGamesManager.leaderboard_failed.is_connected(_on_leaderboard_failed):
		PlayGamesManager.leaderboard_failed.disconnect(_on_leaderboard_failed)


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
	_card.custom_minimum_size = Vector2(620, 0)
	_card.add_theme_stylebox_override("panel", UITheme.make_card_style(UITheme.CARD_WHITE, UITheme.CARD_SHADOW, 34, 26, 24, 9))
	center.add_child(_card)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	_card.add_child(col)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	col.add_child(header)

	var podium_icon := PixelIcons.make_rect("podium", 40.0, UITheme.GOLD_SHADOW)
	podium_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	header.add_child(podium_icon)

	_title_label = UITheme.make_label(Loc.t("lb.title"), 38, UITheme.TEXT_DARK, true)
	_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(_title_label)

	var close_btn := UITheme.make_icon_button("close", UITheme.CARD_WHITE, UITheme.CARD_SHADOW, UITheme.TEXT_MUTED, 60.0, 26.0)
	close_btn.pressed.connect(close)
	header.add_child(close_btn)

	_subtitle_label = UITheme.make_label(Loc.t("lb.subtitle"), 20, UITheme.TEXT_MUTED)
	_subtitle_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_subtitle_label.custom_minimum_size = Vector2(540, 0)
	col.add_child(_subtitle_label)

	var account_row := HBoxContainer.new()
	account_row.add_theme_constant_override("separation", 10)
	col.add_child(account_row)

	_account_pill = PanelContainer.new()
	_account_pill.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	account_row.add_child(_account_pill)

	_account_label = UITheme.make_label("", 20, UITheme.TEXT_DARK, true)
	_account_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_account_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_account_pill.add_child(_account_label)

	_sign_in_button = Button.new()
	_sign_in_button.custom_minimum_size = Vector2(150, 56)
	_sign_in_button.focus_mode = Control.FOCUS_NONE
	UITheme.style_blue_button(_sign_in_button, 20, 22)
	_sign_in_button.text = Loc.t("lb.sign_in")
	_sign_in_button.pressed.connect(_on_sign_in_pressed)
	account_row.add_child(_sign_in_button)

	_status_label = UITheme.make_label("", 20, UITheme.TEXT_MUTED, true)
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_label.custom_minimum_size = Vector2(540, 0)
	_status_label.visible = false
	col.add_child(_status_label)

	_list = GridContainer.new()
	_list.add_theme_constant_override("h_separation", 12)
	_list.add_theme_constant_override("v_separation", 10)
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll = TouchScroll.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.add_child(_list)
	col.add_child(_scroll)

	_done_button = Button.new()
	_done_button.text = Loc.t("lb.done")
	_done_button.custom_minimum_size = Vector2(0, 80)
	_done_button.focus_mode = Control.FOCUS_NONE
	UITheme.style_secondary_button(_done_button, 28, 30)
	_done_button.pressed.connect(close)
	col.add_child(_done_button)

	refresh_state()
	resized.connect(func() -> void:
		if _is_open:
			_fit_list()
	)


## Every mini-game in the order of Quick Play, the highlighted one first.
func _build_rows() -> void:
	for child in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	_rows.clear()
	var modes: Array[int] = []
	for g in QuickPlayModal.GAMES:
		modes.append(int(g["mode"]))
	if modes.has(_highlight_mode):
		modes.erase(_highlight_mode)
		modes.push_front(_highlight_mode)
	for mode in modes:
		_list.add_child(_make_row(mode))


func _make_row(mode: int) -> Control:
	var ready_to_view := PlayGamesManager.has_leaderboard(mode as GameMode.Mode)
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var here := mode == _highlight_mode
	panel.add_theme_stylebox_override("panel", UITheme.make_chunky_style(Color("#FFF6DA") if here else Color("#F4FAFD"), UITheme.GOLD if here else Color("#D3E6EE"), 24, false, 16, 10))

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	panel.add_child(row)

	var art := TextureRect.new()
	art.texture = QuickPlayModal.game_texture(mode)
	art.custom_minimum_size = Vector2(72, 72)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	art.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(art)
	if mode == GameMode.Mode.FRENZY:  # Fruit Drop has the same stall.
		var badge := PixelIcons.make_rect("fire", 28.0, UITheme.PINK_SHADOW)
		badge.position = Vector2(46, 44)
		art.add_child(badge)

	var text_col := VBoxContainer.new()
	text_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	text_col.add_theme_constant_override("separation", 4)
	row.add_child(text_col)
	var name_label := UITheme.make_label(GameMode.get_minigame_name(mode), 26, UITheme.TEXT_DARK, true)
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.custom_minimum_size = Vector2(240, 0)
	text_col.add_child(name_label)
	var best := SaveManager.get_high_score(mode as GameMode.Mode)
	var score_label := UITheme.make_label(Loc.t("menu.best", [UITheme.format_number(best)]) if best > 0 else Loc.t("lb.not_played"), 20, UITheme.GOLD_SHADOW.darkened(0.15) if best > 0 else UITheme.TEXT_MUTED, best > 0)
	text_col.add_child(score_label)

	var view_btn: Button = null
	if ready_to_view:
		view_btn = Button.new()
		view_btn.custom_minimum_size = Vector2(170, 72)
		view_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		view_btn.focus_mode = Control.FOCUS_NONE
		UITheme.style_chunky_button(view_btn, UITheme.GOLD, UITheme.GOLD_SHADOW, Color.WHITE, 24, 24)
		UITheme.set_button_content(view_btn, "podium", Loc.t("lb.view"), 24, Color.WHITE, UITheme.GOLD_SHADOW.darkened(0.2), 24.0)
		view_btn.pressed.connect(_on_view_mode_pressed.bind(mode))
		row.add_child(view_btn)
	else:
		var soon := UITheme.make_label(Loc.t("lb.soon"), 20, UITheme.TEXT_MUTED, true)
		soon.custom_minimum_size = Vector2(170, 0)
		soon.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		soon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(soon)
	_rows[mode] = {"score_label": score_label, "view_button": view_btn}
	return panel


## The whole list when it fits between the ad and the bottom of the screen; it scrolls when not.
## Two columns on a wide screen.
func _fit_list() -> void:
	var vp := get_viewport()
	var wide := WideLayout.is_wide(vp)
	_card.custom_minimum_size.x = 1200.0 if wide else 620.0
	_list.columns = 2 if wide else 1
	var edge := UITheme.get_safe_top(vp) + AdManager.get_banner_height_in_viewport(vp) + 16.0
	var rest := _card.get_combined_minimum_size().y - _scroll.custom_minimum_size.y
	# On a wide screen the card is in the middle of what the ad leaves, not of the whole screen.
	var room := get_viewport_rect().size.y - (edge + 16.0 if wide else 2.0 * edge) - rest
	_scroll.custom_minimum_size.y = clampf(room, 200.0, maxf(_list.get_combined_minimum_size().y, 200.0))
	_card.reset_size()


func refresh_state() -> void:
	var supported := PlayGamesManager.is_runtime_supported()
	var configured := PlayGamesManager.is_plugin_configured()
	var signed_in := PlayGamesManager.is_signed_in()

	if not supported:
		_account_pill.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color("#EEF2F5"), Color("#D0DAE0"), 16, 2, 14, 10))
		_account_label.text = Loc.t("lb.android_only")
		_account_label.add_theme_color_override("font_color", UITheme.TEXT_MUTED)
		_sign_in_button.visible = false
	elif not configured:
		_account_pill.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color("#FFF4D6"), UITheme.GOLD, 16, 2, 14, 10))
		_account_label.text = Loc.t("lb.not_configured")
		_account_label.add_theme_color_override("font_color", UITheme.GOLD_SHADOW.darkened(0.2))
		_sign_in_button.visible = false
	elif signed_in:
		_account_pill.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color("#E8F9E5"), UITheme.GREEN, 16, 2, 14, 10))
		_account_label.text = Loc.t("lb.signed_in")
		_account_label.add_theme_color_override("font_color", UITheme.GREEN_SHADOW.darkened(0.15))
		_sign_in_button.visible = false
	else:
		_account_pill.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color("#EEF6FB"), Color("#C9DFEC"), 16, 2, 14, 10))
		_account_label.text = Loc.t("lb.not_signed_in")
		_account_label.add_theme_color_override("font_color", UITheme.TEXT_DARK)
		_sign_in_button.visible = true

	_build_rows()


func refresh_language() -> void:
	if _title_label != null:
		_title_label.text = Loc.t("lb.title")
	if _subtitle_label != null:
		_subtitle_label.text = Loc.t("lb.subtitle")
	if _sign_in_button != null:
		_sign_in_button.text = Loc.t("lb.sign_in")
	if _done_button != null:
		_done_button.text = Loc.t("lb.done")
	refresh_state()


func _set_status(text: String, color: Color = UITheme.TEXT_MUTED) -> void:
	if _status_label == null:
		return
	_status_label.text = text
	_status_label.add_theme_color_override("font_color", color)
	_status_label.visible = not text.is_empty()
	if _is_open:
		_fit_list()


func _reason_to_text(reason: String, fallback_key: String) -> String:
	match reason:
		"android_only":
			return Loc.t("lb.android_only")
		"not_configured":
			return Loc.t("lb.not_configured")
		"no_score":
			return Loc.t("lb.no_score")
		"sign_in_failed":
			return Loc.t("lb.not_signed_in")
		"submit_failed", "open_failed", "":
			return Loc.t(fallback_key)
		_:
			return "%s\n%s" % [Loc.t(fallback_key), reason]


func _on_sign_in_pressed() -> void:
	AudioManager.play_click()
	_set_status("")
	PlayGamesManager.sign_in()


func _on_view_mode_pressed(mode: GameMode.Mode) -> void:
	AudioManager.play_click()
	_set_status("")
	PlayGamesManager.show_leaderboard(mode)


func _on_sign_in_changed(is_signed_in: bool, message: String) -> void:
	refresh_state()
	if is_signed_in:
		_set_status(Loc.t("lb.signed_in"), UITheme.GREEN_SHADOW)
	elif not message.is_empty():
		_set_status(_reason_to_text(message, "lb.not_signed_in"), UITheme.ORANGE_SHADOW)


func _on_score_submitted(_mode: int, _score: int, success: bool, message: String) -> void:
	if not success:
		_set_status(_reason_to_text(message, "lb.submit_failed"), UITheme.DANGER_RED)


func _on_leaderboard_failed(reason: String) -> void:
	_set_status(_reason_to_text(reason, "lb.open_failed"), UITheme.DANGER_RED)


func open(highlight_mode: int = -1) -> void:
	_highlight_mode = highlight_mode
	if _is_open:
		refresh_state()
		return
	_is_open = true
	refresh_language()
	visible = true
	var waiting := highlight_mode >= 0 and not PlayGamesManager.has_leaderboard(highlight_mode as GameMode.Mode)
	_set_status(Loc.t("lb.soon_long") if waiting else "")
	_fit_list()
	_scroll.scroll_vertical = 0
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
	_fit_list()  # Again now that the texts have wrapped.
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


func _on_dim_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			close()
