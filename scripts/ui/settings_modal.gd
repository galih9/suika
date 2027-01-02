class_name SettingsModal
extends Control

## Settings popup for the Merge island (the game's home screen). Holds what used to live on
## the Main Menu: sound, music, language, skins, leaderboards, power-up info and best scores, plus a
## "Reset progress" action guarded by a confirmation page. The other popups (language, skins,
## ...) are owned by the scene; this one just asks for them through signals.

signal closed
signal language_pressed
signal skins_pressed
signal leaderboard_pressed
signal power_ups_pressed
signal reset_confirmed
signal redeem_pressed
signal go_home_pressed  # From the showcase island back to the player's own.
signal finish_building_pressed  # Tester tool.

## Shows the tester buttons: one adds TESTER_CASH, one TESTER_RUBIES, one a level, one finishes every grand building. Keep it false in a public release.
const SHOW_TESTER_TOOLS := false
## What a new Settings popup goes by: the tests turn it on to try the buttons.
static var show_tester_tools := SHOW_TESTER_TOOLS
const TESTER_CASH := 10000
const TESTER_RUBIES := 1000
## Google Play wants the privacy policy inside the game too. Opens in the browser.
const PRIVACY_POLICY_URL := "https://galih9-porto-nuxt.vercel.app/projects/fruityzer/privacy-policy"

var _dim: ColorRect
var _card: PanelContainer
var _main_page: VBoxContainer
var _confirm_page: VBoxContainer
var _title_label: Label
var _scores_title: Label
var _best_row: HFlowContainer
var _sound_button: Button
var _music_button: MusicButton
var _language_button: Button
var _skins_button: Button
var _leaderboard_button: Button
var _power_ups_button: Button
var _cloud_button: Button  # Only where there is Google Play Games.
var _redeem_button: Button  # On the showcase island it's the way back instead.
var _reset_button: Button
var _privacy_button: Button
var _tester_cash_button: Button
var _tester_ruby_button: Button
var _tester_level_button: Button
var _tester_build_button: Button
var _quit_button: Button
var _version_label: Label
var _confirm_title: Label
var _confirm_body: Label
var _confirm_cancel: Button
var _confirm_delete: Button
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
	_card.custom_minimum_size = Vector2(620, 0)
	_card.add_theme_stylebox_override("panel", UITheme.make_card_style(UITheme.CARD_WHITE, UITheme.CARD_SHADOW, 34, 26, 24, 9))
	center.add_child(_card)

	var pages := VBoxContainer.new()
	_card.add_child(pages)

	_build_main_page(pages)
	_build_confirm_page(pages)
	refresh_language()


func _build_main_page(parent: Control) -> void:
	_main_page = VBoxContainer.new()
	_main_page.add_theme_constant_override("separation", 14)
	parent.add_child(_main_page)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	_main_page.add_child(header)
	header.add_child(PixelIcons.make_rect("gear", 40.0, UITheme.BLUE))
	_title_label = UITheme.make_label("", 40, UITheme.TEXT_DARK, true)
	_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(_title_label)
	var close_btn := UITheme.make_icon_button("close", UITheme.CARD_WHITE, UITheme.CARD_SHADOW, UITheme.TEXT_MUTED, 60.0, 26.0)
	close_btn.pressed.connect(close)
	header.add_child(close_btn)

	# Best scores from the mini-games (they used to sit on the Main Menu).
	_scores_title = UITheme.make_label("", 22, UITheme.TEXT_MUTED, true)
	_main_page.add_child(_scores_title)
	_best_row = HFlowContainer.new()
	_best_row.add_theme_constant_override("h_separation", 8)
	_best_row.add_theme_constant_override("v_separation", 8)
	_main_page.add_child(_best_row)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	_main_page.add_child(grid)

	_sound_button = _make_grid_button(grid)
	UITheme.style_secondary_button(_sound_button, 26, 24)
	_sound_button.pressed.connect(_on_sound_pressed)

	_music_button = MusicButton.new()
	_music_button.custom_minimum_size = Vector2(278, 80)
	_music_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_child(_music_button)

	_language_button = _make_grid_button(grid)
	UITheme.style_secondary_button(_language_button, 26, 24)
	_language_button.pressed.connect(func() -> void: language_pressed.emit())

	_skins_button = _make_grid_button(grid)
	UITheme.style_blue_button(_skins_button, 26, 24)
	_skins_button.pressed.connect(func() -> void: skins_pressed.emit())

	_leaderboard_button = _make_grid_button(grid)
	UITheme.style_chunky_button(_leaderboard_button, UITheme.GOLD, UITheme.GOLD_SHADOW, Color.WHITE, 24, 26)
	_leaderboard_button.pressed.connect(func() -> void: leaderboard_pressed.emit())

	_power_ups_button = _make_grid_button(grid)
	UITheme.style_secondary_button(_power_ups_button, 26, 24)
	_power_ups_button.pressed.connect(func() -> void: power_ups_pressed.emit())

	_cloud_button = Button.new()
	_cloud_button.custom_minimum_size = Vector2(0, 80)
	_cloud_button.focus_mode = Control.FOCUS_NONE
	UITheme.style_secondary_button(_cloud_button, 26, 24)
	_cloud_button.pressed.connect(_on_cloud_pressed)
	_main_page.add_child(_cloud_button)
	CloudSave.status_changed.connect(_refresh_cloud_button)

	_redeem_button = Button.new()
	_redeem_button.custom_minimum_size = Vector2(0, 80)
	_redeem_button.focus_mode = Control.FOCUS_NONE
	UITheme.style_chunky_button(_redeem_button, UITheme.GREEN, UITheme.GREEN_SHADOW, Color.WHITE, 24, 26)
	_redeem_button.pressed.connect(_on_redeem_pressed)
	_main_page.add_child(_redeem_button)

	if show_tester_tools:
		_tester_cash_button = Button.new()
		_tester_cash_button.custom_minimum_size = Vector2(0, 72)
		_tester_cash_button.focus_mode = Control.FOCUS_NONE
		UITheme.style_chunky_button(_tester_cash_button, UITheme.GOLD, UITheme.GOLD_SHADOW, Color.WHITE, 24, 26)
		_tester_cash_button.pressed.connect(_on_tester_cash_pressed)
		_main_page.add_child(_tester_cash_button)

		_tester_ruby_button = Button.new()
		_tester_ruby_button.custom_minimum_size = Vector2(0, 72)
		_tester_ruby_button.focus_mode = Control.FOCUS_NONE
		UITheme.style_chunky_button(_tester_ruby_button, UITheme.RUBY, UITheme.RUBY_SHADOW, Color.WHITE, 24, 26)
		_tester_ruby_button.pressed.connect(_on_tester_ruby_pressed)
		_main_page.add_child(_tester_ruby_button)

		_tester_level_button = Button.new()
		_tester_level_button.custom_minimum_size = Vector2(0, 72)
		_tester_level_button.focus_mode = Control.FOCUS_NONE
		UITheme.style_chunky_button(_tester_level_button, UITheme.BLUE, UITheme.BLUE_SHADOW, Color.WHITE, 24, 26)
		_tester_level_button.pressed.connect(_on_tester_level_pressed)
		_main_page.add_child(_tester_level_button)

		_tester_build_button = Button.new()
		_tester_build_button.custom_minimum_size = Vector2(0, 72)
		_tester_build_button.focus_mode = Control.FOCUS_NONE
		UITheme.style_chunky_button(_tester_build_button, UITheme.GOLD, UITheme.GOLD_SHADOW, Color.WHITE, 24, 26)
		_tester_build_button.pressed.connect(func() -> void: finish_building_pressed.emit())
		_main_page.add_child(_tester_build_button)

	_main_page.add_child(HSeparator.new())

	_reset_button = Button.new()
	_reset_button.custom_minimum_size = Vector2(0, 80)
	_reset_button.focus_mode = Control.FOCUS_NONE
	UITheme.style_chunky_button(_reset_button, UITheme.DANGER_RED, UITheme.DANGER_SHADOW, Color.WHITE, 26, 26)
	_reset_button.pressed.connect(_on_reset_pressed)
	_main_page.add_child(_reset_button)

	_privacy_button = Button.new()
	_privacy_button.custom_minimum_size = Vector2(0, 64)
	_privacy_button.focus_mode = Control.FOCUS_NONE
	UITheme.style_secondary_button(_privacy_button, 22, 22)
	_privacy_button.pressed.connect(_on_privacy_pressed)
	_main_page.add_child(_privacy_button)

	if not OS.has_feature("mobile") and not OS.has_feature("web"):
		_quit_button = Button.new()
		_quit_button.custom_minimum_size = Vector2(0, 72)
		_quit_button.focus_mode = Control.FOCUS_NONE
		UITheme.style_secondary_button(_quit_button, 26, 24)
		_quit_button.pressed.connect(_on_quit_pressed)
		_main_page.add_child(_quit_button)

	_version_label = UITheme.make_label(AppVersion.get_display_version(), 18, Color(UITheme.TEXT_MUTED, 0.78))
	_version_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_main_page.add_child(_version_label)


func _build_confirm_page(parent: Control) -> void:
	_confirm_page = VBoxContainer.new()
	_confirm_page.add_theme_constant_override("separation", 16)
	_confirm_page.visible = false
	parent.add_child(_confirm_page)

	var icon := PixelIcons.make_rect("trash", 72.0, UITheme.DANGER_RED)
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_confirm_page.add_child(icon)

	_confirm_title = UITheme.make_label("", 40, UITheme.TEXT_DARK, true)
	_confirm_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_confirm_page.add_child(_confirm_title)

	_confirm_body = UITheme.make_label("", 24, UITheme.TEXT_MUTED)
	_confirm_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_confirm_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_confirm_body.custom_minimum_size = Vector2(560, 0)
	_confirm_page.add_child(_confirm_body)

	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 14)
	_confirm_page.add_child(buttons)

	_confirm_cancel = Button.new()
	_confirm_cancel.custom_minimum_size = Vector2(0, 84)
	_confirm_cancel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_confirm_cancel.focus_mode = Control.FOCUS_NONE
	UITheme.style_secondary_button(_confirm_cancel, 26, 28)
	_confirm_cancel.pressed.connect(_on_confirm_cancel)
	buttons.add_child(_confirm_cancel)

	_confirm_delete = Button.new()
	_confirm_delete.custom_minimum_size = Vector2(0, 84)
	_confirm_delete.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_confirm_delete.focus_mode = Control.FOCUS_NONE
	UITheme.style_chunky_button(_confirm_delete, UITheme.DANGER_RED, UITheme.DANGER_SHADOW, Color.WHITE, 28, 26)
	_confirm_delete.pressed.connect(_on_confirm_delete)
	buttons.add_child(_confirm_delete)


func _make_grid_button(grid: GridContainer) -> Button:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(278, 80)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.focus_mode = Control.FOCUS_NONE
	grid.add_child(btn)
	return btn


func _make_chip(icon_name: String, icon_color: Color, text: String) -> PanelContainer:
	var chip := PanelContainer.new()
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chip.add_theme_stylebox_override("panel", UITheme.make_card_style(Color("#F4FAFD"), UITheme.CARD_SHADOW, 22, 12, 7, 5))
	var box := HBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chip.add_child(box)
	var icon := PixelIcons.make_rect(icon_name, 24.0, icon_color)
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	box.add_child(icon)
	box.add_child(UITheme.make_label(text, 20, UITheme.TEXT_DARK, true))
	return chip


func _refresh_best_row() -> void:
	for child in _best_row.get_children():
		_best_row.remove_child(child)
		child.queue_free()
	_best_row.add_child(_make_chip("crown", UITheme.GOLD, Loc.t("menu.best", [UITheme.format_number(SaveManager.get_high_score(GameMode.Mode.NORMAL))])))
	if QuickPlayModal.is_unlocked(GameMode.Mode.FRENZY):
		_best_row.add_child(_make_chip("fire", UITheme.PINK, Loc.t("menu.frenzy_best", [UITheme.format_number(SaveManager.get_high_score(GameMode.Mode.FRENZY))])))
	_best_row.add_child(_make_chip("sword", UITheme.ORANGE, Loc.t("menu.slash_best", [UITheme.format_number(SaveManager.get_high_score(GameMode.Mode.SLASH))])))


func _refresh_sound_button() -> void:
	var on := SaveManager.is_sfx_enabled()
	UITheme.set_button_content(_sound_button, "sound" if on else "mute", Loc.t("game.sound_on") if on else Loc.t("game.sound_off"), 24, UITheme.TEXT_DARK if on else UITheme.TEXT_MUTED, Color(0, 0, 0, 0), 28.0)


func _refresh_cloud_button() -> void:
	_cloud_button.visible = CloudSave.is_supported()
	var key := "cloud.failed"
	var color := UITheme.TEXT_DARK
	match CloudSave.status:
		CloudSave.Status.OFF, CloudSave.Status.SIGNED_OUT:
			key = "cloud.sign_in"
		CloudSave.Status.SYNCING:
			key = "cloud.syncing"
		CloudSave.Status.SAVED:
			key = "cloud.saved"
			color = UITheme.GREEN_SHADOW
		CloudSave.Status.CHOICE:
			key = "cloud.choose"
			color = UITheme.ORANGE_SHADOW
		CloudSave.Status.UPDATE_NEEDED:
			key = "cloud.update"
			color = UITheme.ORANGE_SHADOW
	UITheme.set_button_content(_cloud_button, "cloud", Loc.t(key), 22, color, Color(0, 0, 0, 0), 28.0)
	_confirm_body.text = Loc.t("settings.reset_body")
	if CloudSave.is_supported() and PlayGamesManager.is_signed_in():
		_confirm_body.text += "\n\n" + Loc.t("cloud.reset_note")


func _on_cloud_pressed() -> void:
	AudioManager.play_click()
	CloudSave.on_button_pressed()


func refresh_language() -> void:
	if _title_label == null:
		return
	_title_label.text = Loc.t("settings.title")
	_scores_title.text = Loc.t("settings.best_scores")
	_refresh_best_row()
	_refresh_sound_button()
	UITheme.set_button_texture_content(_language_button, FlagIcons.get_flag(Loc.language), Loc.t("menu.language"), 24, UITheme.TEXT_DARK, Color(0, 0, 0, 0), Vector2(36.0, 24.0))
	UITheme.set_button_content(_skins_button, "palette", Loc.t("menu.skins"), 24, Color.WHITE, UITheme.BLUE_SHADOW.darkened(0.2), 28.0)
	UITheme.set_button_content(_leaderboard_button, "podium", Loc.t("menu.leaderboard"), 24, Color.WHITE, UITheme.GOLD_SHADOW.darkened(0.2), 28.0)
	UITheme.set_button_content(_power_ups_button, "bolt", Loc.t("menu.powerups"), 24, UITheme.TEXT_DARK, Color(0, 0, 0, 0), 28.0)
	var visiting := SaveManager.is_visiting()
	UITheme.set_button_content(_redeem_button, "home" if visiting else "sparkle", Loc.t("settings.go_home" if visiting else "settings.redeem"), 26, Color.WHITE, UITheme.GREEN_SHADOW.darkened(0.2), 28.0)
	_reset_button.visible = not visiting  # There is nothing to reset on a visit.
	UITheme.set_button_content(_reset_button, "trash", Loc.t("settings.reset"), 26, Color.WHITE, UITheme.DANGER_SHADOW.darkened(0.2), 28.0)
	_privacy_button.text = Loc.t("settings.privacy")
	if _tester_cash_button != null:
		UITheme.set_button_content(_tester_cash_button, "coin", Loc.t("settings.tester_cash", [UITheme.format_number(TESTER_CASH)]), 24, Color.WHITE, UITheme.GOLD_SHADOW.darkened(0.2), 28.0)
	if _tester_ruby_button != null:
		UITheme.set_button_content(_tester_ruby_button, "ruby", Loc.t("settings.tester_rubies", [UITheme.format_number(TESTER_RUBIES)]), 24, Color.WHITE, UITheme.RUBY_SHADOW.darkened(0.2), 28.0)
	if _tester_level_button != null:
		UITheme.set_button_content(_tester_level_button, "star", Loc.t("settings.tester_level"), 24, Color.WHITE, UITheme.BLUE_SHADOW.darkened(0.2), 28.0)
	if _tester_build_button != null:
		UITheme.set_button_content(_tester_build_button, "sparkle", Loc.t("settings.tester_build"), 24, Color.WHITE, UITheme.GOLD_SHADOW.darkened(0.2), 28.0)
		# Faded when nothing is being built.
		_tester_build_button.disabled = not MergeGrand.any_unfinished()
		_tester_build_button.modulate.a = 0.5 if _tester_build_button.disabled else 1.0
	if _quit_button != null:
		UITheme.set_button_content(_quit_button, "close", Loc.t("menu.quit"), 24, UITheme.TEXT_MUTED, Color(0, 0, 0, 0), 24.0)
	_confirm_title.text = Loc.t("settings.reset_title")
	_refresh_cloud_button()
	_confirm_cancel.text = Loc.t("settings.cancel")
	UITheme.set_button_content(_confirm_delete, "trash", Loc.t("settings.reset_confirm"), 28, Color.WHITE, UITheme.DANGER_SHADOW.darkened(0.2), 28.0)


func open() -> void:
	if _is_open:
		return
	_is_open = true
	_show_page(false)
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


func is_confirming_reset() -> bool:
	return _confirm_page.visible


func _show_page(confirm: bool) -> void:
	_main_page.visible = not confirm
	_confirm_page.visible = confirm
	# Let the card shrink/grow to the page now showing.
	_card.reset_size()
	await get_tree().process_frame
	_card.pivot_offset = _card.size * 0.5


func _on_sound_pressed() -> void:
	var next_state := not SaveManager.is_sfx_enabled()
	SaveManager.set_sfx_enabled(next_state)
	_refresh_sound_button()
	if next_state:
		AudioManager.play_click()


## Tester tool: a big pile of cash at once, to try the Store and expansions quickly.
func _on_tester_cash_pressed() -> void:
	SaveManager.add_cash(TESTER_CASH)
	_celebrate(_tester_cash_button, UITheme.GOLD)


## Tester tool: plenty of rubies, to try the Ruby Shop.
func _on_tester_ruby_pressed() -> void:
	SaveManager.add_rubies(TESTER_RUBIES)
	_celebrate(_tester_ruby_button, UITheme.RUBY)


## Tester tool: the XP that is missing for the next level.
func _on_tester_level_pressed() -> void:
	SaveManager.add_xp(Levels.xp_for(Levels.current() + 1) - SaveManager.get_xp())
	_celebrate(_tester_level_button, UITheme.BLUE)


func _celebrate(button: Button, color: Color) -> void:
	AudioManager.play_unlock()
	var burst := PixelBurst.new()
	burst.color = color
	burst.position = button.get_global_rect().get_center() - get_global_rect().position
	add_child(burst)


func _on_redeem_pressed() -> void:
	if SaveManager.is_visiting():
		AudioManager.play_click()
		go_home_pressed.emit()
	else:
		redeem_pressed.emit()


func _on_reset_pressed() -> void:
	AudioManager.play_click()
	_show_page(true)


func _on_confirm_cancel() -> void:
	AudioManager.play_click()
	_show_page(false)


func _on_confirm_delete() -> void:
	if not _is_open:
		return
	_is_open = false
	reset_confirmed.emit()


func _on_privacy_pressed() -> void:
	AudioManager.play_click()
	OS.shell_open(PRIVACY_POLICY_URL)


func _on_quit_pressed() -> void:
	AudioManager.play_click()
	get_tree().quit()


func _on_dim_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			close()
