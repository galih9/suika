class_name LeaderboardModal
extends Control

## Pop-up card letting players submit their Normal & Frenzy high scores to Google Play Games
## Services (PGS) and open the native Play Games leaderboards UI.

signal closed

var _dim: ColorRect
var _card: PanelContainer
var _title_label: Label
var _subtitle_label: Label
var _account_pill: PanelContainer
var _account_label: Label
var _sign_in_button: Button
var _status_label: Label
var _all_button: Button
var _done_button: Button
var _mode_entries: Array[Dictionary] = []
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

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	_card = PanelContainer.new()
	_card.custom_minimum_size = Vector2(600, 0)
	_card.add_theme_stylebox_override("panel", UITheme.make_card_style(UITheme.CARD_WHITE, UITheme.CARD_SHADOW, 34, 26, 24, 9))
	center.add_child(_card)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	_card.add_child(col)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	col.add_child(header)

	var trophy_icon := PixelIcons.make_rect("trophy", 40.0, UITheme.GOLD)
	trophy_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	header.add_child(trophy_icon)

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

	_status_label = UITheme.make_label("", 16, UITheme.TEXT_MUTED, true)
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_label.custom_minimum_size = Vector2(540, 0)
	_status_label.visible = false
	col.add_child(_status_label)

	_mode_entries.clear()
	for mode in [GameMode.Mode.NORMAL, GameMode.Mode.FRENZY]:
		var entry := _make_mode_card(mode)
		col.add_child(entry["card"])
		_mode_entries.append(entry)

	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 12)
	col.add_child(footer)

	_all_button = Button.new()
	_all_button.custom_minimum_size = Vector2(0, 78)
	_all_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_all_button.focus_mode = Control.FOCUS_NONE
	UITheme.style_orange_button(_all_button, 26, 24)
	UITheme.set_button_content(_all_button, "trophy", Loc.t("lb.view_all"), 24, Color.WHITE, UITheme.ORANGE_SHADOW.darkened(0.2), 26.0)
	_all_button.pressed.connect(_on_all_pressed)
	footer.add_child(_all_button)

	_done_button = Button.new()
	_done_button.text = Loc.t("lb.done")
	_done_button.custom_minimum_size = Vector2(170, 78)
	_done_button.focus_mode = Control.FOCUS_NONE
	UITheme.style_primary_button(_done_button, 26, 28)
	_done_button.pressed.connect(close)
	footer.add_child(_done_button)

	refresh_state()


func _make_mode_card(mode: GameMode.Mode) -> Dictionary:
	var is_frenzy := mode == GameMode.Mode.FRENZY
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UITheme.make_card_style(Color("#F4FAFD"), Color("#D3E6EE"), 24, 18, 14, 5))

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	card.add_child(vbox)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	vbox.add_child(top)

	var icon := PixelIcons.make_rect("fire" if is_frenzy else "crown", 32.0, UITheme.PINK if is_frenzy else UITheme.GOLD)
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(icon)

	var mode_lbl := UITheme.make_label(GameMode.get_display_name(mode), 28, UITheme.TEXT_DARK, true)
	mode_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(mode_lbl)

	var score_lbl := UITheme.make_label("0", 30, UITheme.PINK_SHADOW if is_frenzy else UITheme.GOLD_SHADOW, true)
	top.add_child(score_lbl)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 10)
	vbox.add_child(btn_row)

	var submit_btn := Button.new()
	submit_btn.custom_minimum_size = Vector2(0, 68)
	submit_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	submit_btn.focus_mode = Control.FOCUS_NONE
	UITheme.style_primary_button(submit_btn, 22, 24)
	submit_btn.text = Loc.t("lb.submit")
	submit_btn.pressed.connect(_on_submit_mode_pressed.bind(mode))
	btn_row.add_child(submit_btn)

	var view_btn := Button.new()
	view_btn.custom_minimum_size = Vector2(0, 68)
	view_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	view_btn.focus_mode = Control.FOCUS_NONE
	UITheme.style_blue_button(view_btn, 22, 24)
	UITheme.set_button_content(view_btn, "trophy", Loc.t("lb.view"), 24, Color.WHITE, UITheme.BLUE_SHADOW.darkened(0.2), 24.0)
	view_btn.pressed.connect(_on_view_mode_pressed.bind(mode))
	btn_row.add_child(view_btn)

	return {
		"mode": mode,
		"card": card,
		"mode_label": mode_lbl,
		"score_label": score_lbl,
		"submit_button": submit_btn,
		"view_button": view_btn,
	}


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

	for entry in _mode_entries:
		var mode: GameMode.Mode = entry["mode"]
		var card: PanelContainer = entry["card"]
		var score_lbl: Label = entry["score_label"]
		var submit_btn: Button = entry["submit_button"]

		var best := SaveManager.get_high_score(mode)
		score_lbl.text = UITheme.format_number(best)
		submit_btn.disabled = best <= 0

		var highlighted := (_highlight_mode == int(mode))
		if highlighted:
			var accent := UITheme.PINK if mode == GameMode.Mode.FRENZY else UITheme.GOLD
			var face := Color("#FFF0F5") if mode == GameMode.Mode.FRENZY else Color("#FFF9E6")
			card.add_theme_stylebox_override("panel", UITheme.make_card_style(face, accent, 24, 18, 14, 5))
		else:
			card.add_theme_stylebox_override("panel", UITheme.make_card_style(Color("#F4FAFD"), Color("#D3E6EE"), 24, 18, 14, 5))


func refresh_language() -> void:
	if _title_label != null:
		_title_label.text = Loc.t("lb.title")
	if _subtitle_label != null:
		_subtitle_label.text = Loc.t("lb.subtitle")
	if _sign_in_button != null:
		_sign_in_button.text = Loc.t("lb.sign_in")
	if _all_button != null:
		UITheme.set_button_content(_all_button, "trophy", Loc.t("lb.view_all"), 24, Color.WHITE, UITheme.ORANGE_SHADOW.darkened(0.2), 26.0)
	if _done_button != null:
		_done_button.text = Loc.t("lb.done")
	for entry in _mode_entries:
		var mode: GameMode.Mode = entry["mode"]
		var mode_lbl: Label = entry["mode_label"]
		var submit_btn: Button = entry["submit_button"]
		var view_btn: Button = entry["view_button"]
		mode_lbl.text = GameMode.get_display_name(mode)
		submit_btn.text = Loc.t("lb.submit")
		UITheme.set_button_content(view_btn, "trophy", Loc.t("lb.view"), 24, Color.WHITE, UITheme.BLUE_SHADOW.darkened(0.2), 24.0)
	refresh_state()


func _set_status(text: String, color: Color = UITheme.TEXT_MUTED) -> void:
	if _status_label == null:
		return
	_status_label.text = text
	_status_label.add_theme_color_override("font_color", color)
	_status_label.visible = not text.is_empty()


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


func _on_submit_mode_pressed(mode: GameMode.Mode) -> void:
	AudioManager.play_click()
	if PlayGamesManager.submit_high_score(mode, true):
		_set_status(Loc.t("lb.submitting"), UITheme.TEXT_MUTED)


func _on_view_mode_pressed(mode: GameMode.Mode) -> void:
	AudioManager.play_click()
	_set_status("")
	PlayGamesManager.show_leaderboard(mode)


func _on_all_pressed() -> void:
	AudioManager.play_click()
	_set_status("")
	PlayGamesManager.show_all_leaderboards()


func _on_sign_in_changed(is_signed_in: bool, message: String) -> void:
	refresh_state()
	if is_signed_in:
		_set_status(Loc.t("lb.signed_in"), UITheme.GREEN_SHADOW)
	elif not message.is_empty():
		_set_status(_reason_to_text(message, "lb.not_signed_in"), UITheme.ORANGE_SHADOW)


func _on_score_submitted(_mode: int, score: int, success: bool, message: String) -> void:
	if success:
		_set_status(Loc.t("lb.submitted", [UITheme.format_number(score)]), UITheme.GREEN_SHADOW)
	else:
		_set_status(_reason_to_text(message, "lb.submit_failed"), UITheme.DANGER_RED)


func _on_leaderboard_failed(reason: String) -> void:
	_set_status(_reason_to_text(reason, "lb.open_failed"), UITheme.DANGER_RED)


func open(highlight_mode: int = -1) -> void:
	_highlight_mode = highlight_mode
	if _is_open:
		refresh_state()
		return
	_is_open = true
	_set_status("")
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


func _on_dim_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			close()
