extends Control

## Slash Mode Game Scene: clear sky backdrop, HUD with score & 3-heart meter,
## floating score/combo/bomb/miss feedback, EdgeSplatter combos, SlashIntroModal,
## Pause overlay, and Game Over summary.

const SCORE_MILESTONES := [500, 1000, 2500, 5000, 10000]

@onready var _arena: SlashArena = %SlashArena
@onready var _fx_layer: Control = %FxLayer
@onready var _bomb_flash: ColorRect = %BombFlash

@onready var _top_margin: MarginContainer = %TopMargin
@onready var _pause_button: Button = %PauseButton
@onready var _score_value: Label = %ScoreValue
@onready var _best_chip: PanelContainer = %BestChip
@onready var _best_row: HBoxContainer = %BestRow
@onready var _best_value: Label = %BestValue
@onready var _hearts_pill: PanelContainer = %HeartsPill
@onready var _hearts_row: HBoxContainer = %HeartsRow
@onready var _toasts: ToastStack = %Toasts

@onready var _pause_overlay: Control = %PauseOverlay
@onready var _pause_card: PanelContainer = %PauseCard
@onready var _pause_title: Label = %PauseTitle
@onready var _resume_button: Button = %ResumeButton
@onready var _pause_restart_button: Button = %PauseRestartButton
@onready var _pause_sound_button: Button = %PauseSoundButton
@onready var _pause_skins_button: Button = %PauseSkinsButton
@onready var _pause_language_button: Button = %PauseLanguageButton
@onready var _pause_menu_button: Button = %PauseMenuButton

@onready var _game_over_overlay: Control = %GameOverOverlay
@onready var _game_over_dim: ColorRect = %GameOverDim
@onready var _game_over_card: PanelContainer = %GameOverCard
@onready var _game_over_title: Label = %GameOverTitle
@onready var _new_best_badge: PanelContainer = %NewBestBadge
@onready var _new_best_label: Label = %NewBestLabel
@onready var _final_score_label: Label = %FinalScoreLabel
@onready var _final_best_label: Label = %FinalBestLabel
@onready var _run_card: PanelContainer = %RunCard
@onready var _run_title: Label = %RunTitle
@onready var _run_info_label: Label = %RunInfoLabel
@onready var _play_again_button: Button = %PlayAgainButton
@onready var _game_over_menu_button: Button = %GameOverMenuButton

var _top_hud_bottom: float = 160.0
var _heart_icons: Array[TextureRect] = []
var _slash_intro_modal: SlashIntroModal
var _skin_modal: SkinModal
var _language_modal: LanguageModal
var _edge_splatter: EdgeSplatter
var _intro_paused_game: bool = false

var _displayed_score: float = 0.0
var _target_score: int = 0
var _best_at_start: int = 0
var _best_toast_done: bool = false
var _milestone_index: int = 0
var _shake: float = 0.0


## Forest challenge from Merge Mode ({"cell", "target"}), empty for a normal run.
var _challenge := {}
var _challenge_done := false
var _challenge_hit := false


func _ready() -> void:
	FruitRegistry.ensure_textures_ready()
	if int(SceneManager.forest_challenge.get("mode", GameMode.Mode.SLASH)) == GameMode.Mode.SLASH:
		_challenge = SceneManager.forest_challenge.duplicate()
	UITheme.apply_to(self)
	_apply_styles()
	_build_hearts()

	_arena.score_changed.connect(_on_arena_score_changed)
	_arena.hearts_changed.connect(_on_arena_hearts_changed)
	_arena.fruit_slashed.connect(_on_arena_fruit_slashed)
	_arena.combo_achieved.connect(_on_arena_combo_achieved)
	_arena.bomb_slashed.connect(_on_arena_bomb_slashed)
	_arena.fruit_missed.connect(_on_arena_fruit_missed)
	_arena.game_over.connect(_on_arena_game_over)
	if not _challenge.is_empty():
		_announce_challenge.call_deferred()

	_pause_button.pressed.connect(_on_pause_pressed)
	_resume_button.pressed.connect(_on_resume_pressed)
	_pause_restart_button.pressed.connect(_on_restart_pressed)
	_pause_sound_button.pressed.connect(_on_sound_pressed)
	_pause_skins_button.pressed.connect(_on_skins_pressed)
	_pause_language_button.pressed.connect(_on_language_pressed)
	_pause_menu_button.pressed.connect(_on_menu_pressed)
	_play_again_button.pressed.connect(_on_restart_pressed)
	_game_over_menu_button.pressed.connect(_on_menu_pressed)

	var pause_leaderboard := LeaderboardButton.make_wide(GameMode.Mode.SLASH)
	_pause_menu_button.add_sibling(pause_leaderboard)
	_pause_menu_button.get_parent().move_child(pause_leaderboard, _pause_menu_button.get_index())
	var results := _game_over_menu_button.get_parent()
	results.remove_child(_game_over_menu_button)
	results.add_child(LeaderboardButton.row_with(_game_over_menu_button, GameMode.Mode.SLASH))

	_edge_splatter = EdgeSplatter.new()
	add_child(_edge_splatter)
	move_child(_edge_splatter, _pause_overlay.get_index())

	_slash_intro_modal = SlashIntroModal.new()
	add_child(_slash_intro_modal)
	_slash_intro_modal.closed.connect(_on_slash_intro_closed)

	_skin_modal = SkinModal.new()
	add_child(_skin_modal)

	_language_modal = LanguageModal.new()
	add_child(_language_modal)

	FruitRegistry.skin_changed.connect(_on_skin_changed)
	Loc.language_changed.connect(_on_language_changed)
	AdManager.banner_height_changed.connect(_on_banner_height_changed)
	get_viewport().size_changed.connect(_layout_arena)

	_pause_overlay.visible = false
	_game_over_overlay.visible = false

	_reset_run_state()
	_refresh_sound_button()
	_on_arena_score_changed(_arena.score, _arena.best_score, 0)
	_refresh_hearts(_arena.hearts)
	_maybe_open_slash_intro()
	AdManager.show_banner()
	AudioManager.play_music(GameMode.Mode.SLASH)
	await get_tree().process_frame
	_layout_arena()


func _exit_tree() -> void:
	AudioManager.stop_music(GameMode.Mode.SLASH)
	if Loc.language_changed.is_connected(_on_language_changed):
		Loc.language_changed.disconnect(_on_language_changed)
	if FruitRegistry.skin_changed.is_connected(_on_skin_changed):
		FruitRegistry.skin_changed.disconnect(_on_skin_changed)
	if AdManager.banner_height_changed.is_connected(_on_banner_height_changed):
		AdManager.banner_height_changed.disconnect(_on_banner_height_changed)
	if is_inside_tree():
		if get_viewport().size_changed.is_connected(_layout_arena):
			get_viewport().size_changed.disconnect(_layout_arena)
		get_viewport().canvas_transform = Transform2D.IDENTITY
		if _intro_paused_game:
			_intro_paused_game = false
			get_tree().paused = false


func _process(delta: float) -> void:
	if absf(_displayed_score - float(_target_score)) > 0.5:
		_displayed_score = lerpf(_displayed_score, float(_target_score), minf(delta * 12.0, 1.0))
		_score_value.text = UITheme.format_number(roundi(_displayed_score))
	elif _score_value.text != UITheme.format_number(_target_score):
		_displayed_score = float(_target_score)
		_score_value.text = UITheme.format_number(_target_score)

	if _shake > 0.01:
		_shake = move_toward(_shake, 0.0, delta * 42.0)
		var off := Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * _shake
		get_viewport().canvas_transform = Transform2D(0.0, off.round())
	elif get_viewport().canvas_transform != Transform2D.IDENTITY:
		get_viewport().canvas_transform = Transform2D.IDENTITY


# --- Styling & Layout --------------------------------------------------------------------------

func _apply_styles() -> void:
	_pause_button.text = ""
	UITheme.style_chunky_button(_pause_button, UITheme.CARD_WHITE, UITheme.CARD_SHADOW, UITheme.TEXT_DARK, 20, 30, false)
	UITheme.set_button_icon(_pause_button, "pause", 36.0, UITheme.TEXT_DARK)

	UITheme.style_label(_score_value, 72, Color.WHITE, true, 18, UITheme.OUTLINE_DARK)
	_score_value.add_theme_color_override("font_shadow_color", Color(0.18, 0.23, 0.36, 0.3))
	_score_value.add_theme_constant_override("shadow_offset_y", 7)
	_score_value.add_theme_constant_override("shadow_outline_size", 18)

	_best_chip.add_theme_stylebox_override("panel", UITheme.make_card_style(UITheme.CARD_WHITE, UITheme.CARD_SHADOW, 22, 14, 4, 4))
	var crown := PixelIcons.make_rect("crown", 24.0, UITheme.ORANGE_SHADOW)
	crown.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_best_row.add_child(crown)
	_best_row.move_child(crown, 0)
	UITheme.style_label(_best_value, 22, UITheme.TEXT_DARK, true)

	_hearts_pill.add_theme_stylebox_override("panel", UITheme.make_card_style(UITheme.CARD_WHITE, UITheme.CARD_SHADOW, 24, 14, 12, 6))

	var modal_style := UITheme.make_card_style(UITheme.CARD_WHITE, UITheme.CARD_SHADOW, 36, 30, 26, 9)
	_pause_card.add_theme_stylebox_override("panel", modal_style)
	_game_over_card.add_theme_stylebox_override("panel", modal_style)
	UITheme.style_label(_pause_title, 52, UITheme.TEXT_DARK, true)
	UITheme.style_label(_game_over_title, 52, Color.WHITE, true, 16, UITheme.ORANGE_SHADOW)

	UITheme.style_primary_button(_resume_button)
	UITheme.set_button_content(_resume_button, "play", Loc.t("game.resume"), 36, Color.WHITE, UITheme.GREEN_SHADOW.darkened(0.2), 34.0)
	UITheme.style_orange_button(_pause_restart_button)
	UITheme.set_button_content(_pause_restart_button, "restart", Loc.t("game.restart"), 30, Color.WHITE, UITheme.ORANGE_SHADOW.darkened(0.2), 30.0)
	UITheme.style_secondary_button(_pause_sound_button)
	UITheme.style_blue_button(_pause_skins_button)
	UITheme.set_button_content(_pause_skins_button, "palette", Loc.t("menu.skins"), 26, Color.WHITE, UITheme.BLUE_SHADOW.darkened(0.2), 28.0)
	UITheme.style_secondary_button(_pause_language_button)
	UITheme.set_button_texture_content(_pause_language_button, FlagIcons.get_flag(Loc.language), Loc.t("menu.language"), 24, UITheme.TEXT_DARK, Color(0, 0, 0, 0), Vector2(36.0, 24.0))
	UITheme.style_secondary_button(_pause_menu_button)
	UITheme.set_button_content(_pause_menu_button, "home", Loc.t("game.home"), 28, UITheme.TEXT_DARK, Color(0, 0, 0, 0), 30.0)

	_new_best_badge.add_theme_stylebox_override("panel", UITheme.make_card_style(UITheme.GOLD, UITheme.GOLD_SHADOW, 18, 18, 4, 5))
	UITheme.style_label(_new_best_label, 24, Color.WHITE, true, 6, UITheme.GOLD_SHADOW)
	UITheme.style_label(_final_score_label, 80, UITheme.TEXT_DARK, true)
	UITheme.style_label(_final_best_label, 24, UITheme.TEXT_MUTED, true)
	_run_card.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color("#F2F9FC"), Color("#F2F9FC"), 24, 0, 16, 12))
	UITheme.style_label(_run_title, 20, UITheme.TEXT_MUTED, true)
	UITheme.style_label(_run_info_label, 22, UITheme.TEXT_DARK, true)
	_run_info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	UITheme.style_primary_button(_play_again_button)
	UITheme.set_button_content(_play_again_button, "restart", Loc.t("game.play_again"), 36, Color.WHITE, UITheme.GREEN_SHADOW.darkened(0.2), 32.0)
	UITheme.style_secondary_button(_game_over_menu_button)
	UITheme.set_button_content(_game_over_menu_button, "home", Loc.t("game.home"), 28, UITheme.TEXT_DARK, Color(0, 0, 0, 0), 30.0)

	_pause_title.text = Loc.t("game.paused")
	_new_best_label.text = Loc.t("game.new_best_badge")
	_run_title.text = Loc.t("slash.summary_title")


func _build_hearts() -> void:
	for child in _hearts_row.get_children():
		child.queue_free()
	_heart_icons.clear()
	for _i in range(SlashArena.MAX_HEARTS):
		var heart := PixelIcons.make_rect("heart", 34.0, UITheme.DANGER_RED)
		heart.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		_hearts_row.add_child(heart)
		_heart_icons.append(heart)


func _on_banner_height_changed(_height_pixels: int) -> void:
	_layout_arena()


func _layout_arena() -> void:
	if not is_inside_tree():
		return
	var vp := get_viewport()
	var vp_size := get_viewport_rect().size
	var safe_top := UITheme.get_safe_top(vp)
	var banner_top := AdManager.get_banner_height_in_viewport(vp)
	var top_pad := 12.0 if banner_top > 0.0 else 22.0
	_top_margin.add_theme_constant_override("margin_top", int(roundf(top_pad + safe_top + banner_top)))

	_top_hud_bottom = maxf(_top_margin.get_combined_minimum_size().y, 145.0 + banner_top)
	_top_margin.offset_bottom = _top_hud_bottom
	_toasts.top_margin = _top_hud_bottom + 12.0
	_arena.set_play_area(vp_size, _top_hud_bottom)


# --- Run state ---------------------------------------------------------------------------------

func _reset_run_state() -> void:
	_target_score = 0
	_displayed_score = 0.0
	_best_at_start = SaveManager.get_high_score(GameMode.Mode.SLASH)
	_best_toast_done = false
	_milestone_index = 0
	_bomb_flash.color.a = 0.0
	_toasts.clear()
	if _edge_splatter != null:
		_edge_splatter.clear()
	for child in _fx_layer.get_children():
		child.queue_free()


func _refresh_hearts(current: int) -> void:
	for i in range(_heart_icons.size()):
		var icon := _heart_icons[i]
		if i < current:
			icon.modulate = UITheme.DANGER_RED
		else:
			icon.modulate = Color(0.75, 0.81, 0.87, 0.65)


# --- Arena Signal Handlers ---------------------------------------------------------------------

func _announce_challenge() -> void:
	await get_tree().create_timer(0.9).timeout
	if is_inside_tree() and not _challenge_done:
		_toasts.show_toast(Loc.t("forest.goal", [UITheme.format_number(int(_challenge["target"]))]), "", PixelIcons.get_icon("land"), UITheme.GREEN, 2.6, true)


func _on_arena_score_changed(new_score: int, new_best: int, delta_points: int) -> void:
	_target_score = new_score
	if not _challenge.is_empty() and not _challenge_done and not _challenge_hit and new_score >= int(_challenge["target"]):
		_challenge_hit = true
		_toasts.show_toast(Loc.t("forest.goal_reached"), "", PixelIcons.get_icon("land"), UITheme.GREEN, 1.8, true)
		AudioManager.play_toast(true)
	if delta_points <= 0:
		_displayed_score = float(new_score)
		_score_value.text = UITheme.format_number(new_score)
	_best_value.text = Loc.t("game.slash_best", [UITheme.format_number(new_best)])

	if delta_points > 0:
		_punch(_score_value, 1.15)
		if not _best_toast_done and _best_at_start > 0 and new_score > _best_at_start:
			_best_toast_done = true
			_toasts.show_toast(Loc.t("toast.best"), Loc.t("toast.best_sub", [UITheme.format_number(_best_at_start)]), PixelIcons.get_icon("crown"), UITheme.GOLD, ToastStack.HOLD_TIME, true)
			_punch(_best_chip, 1.2)
		while _milestone_index < SCORE_MILESTONES.size() and new_score >= int(SCORE_MILESTONES[_milestone_index]):
			var m := int(SCORE_MILESTONES[_milestone_index])
			_milestone_index += 1
			_toasts.show_toast(Loc.t("toast.points", [UITheme.format_number(m)]), _milestone_cheer(m), PixelIcons.get_icon("star"), UITheme.ORANGE)


func _milestone_cheer(m: int) -> String:
	if m >= 5000:
		return Loc.t("toast.cheer4")
	if m >= 2500:
		return Loc.t("toast.cheer3")
	if m >= 1000:
		return Loc.t("toast.cheer2")
	return Loc.t("toast.cheer1")


func _on_arena_fruit_slashed(level: int, pos: Vector2, _swipe_dir: Vector2, points: int, _streak: int) -> void:
	var col := FruitRegistry.textures.get_primary_color(level)
	_spawn_float_text("+%d" % points, pos, 44, Color.WHITE, col.darkened(0.35))
	if level >= 13:
		_add_shake(4.0)


func _on_arena_combo_achieved(count: int, bonus: int, pos: Vector2, palette: PackedColorArray) -> void:
	_spawn_float_text(Loc.t("slash.combo", [count]), pos + Vector2(0.0, -56.0), 34, UITheme.GOLD, UITheme.GOLD_SHADOW.darkened(0.35))
	_spawn_float_text(Loc.t("slash.combo_bonus", [bonus]), pos + Vector2(0.0, -18.0), 28, Color.WHITE, UITheme.ORANGE_SHADOW, 0.06)
	_edge_splatter.splash(palette, count)
	AudioManager.try_play_combo_splash(count)
	_add_shake(6.0)


func _on_arena_bomb_slashed(pos: Vector2) -> void:
	_add_shake(16.0)
	_spawn_float_text(Loc.t("slash.boom"), pos, 48, UITheme.DANGER_RED, UITheme.DANGER_SHADOW)
	_bomb_flash.color.a = 0.45
	var tw := create_tween()
	tw.tween_property(_bomb_flash, "color:a", 0.0, 0.32)


func _on_arena_fruit_missed(_level: int, x_pos: float) -> void:
	_add_shake(7.0)
	var vp_h := get_viewport_rect().size.y
	_spawn_float_text(Loc.t("slash.missed"), Vector2(x_pos, vp_h - 90.0), 34, UITheme.DANGER_RED, UITheme.DANGER_SHADOW)


func _on_arena_hearts_changed(hearts: int, _max_hearts: int, reason: String, _world_pos: Vector2) -> void:
	_refresh_hearts(hearts)
	if reason == "bomb" or reason == "missed":
		_punch(_hearts_pill, 1.24)
		if hearts >= 0 and hearts < _heart_icons.size():
			_punch(_heart_icons[hearts], 1.45)


func _on_arena_game_over(final_score: int, is_new_best: bool, slashed_count: int, best_combo_val: int) -> void:
	SaveManager.record_run(0)
	var run_cash := Economy.award_run(final_score, GameMode.Mode.SLASH)
	_add_shake(10.0)
	_target_score = final_score
	_new_best_badge.visible = is_new_best
	_final_score_label.text = UITheme.format_number(final_score)
	_final_best_label.text = Loc.t("game.final_best", [UITheme.format_number(SaveManager.get_high_score(GameMode.Mode.SLASH))])
	_game_over_title.text = Loc.t("game.record") if is_new_best else Loc.t("slash.over")

	_run_title.text = Loc.t("slash.summary_title")
	_run_info_label.text = "%s\n%s\n%s" % [
		Loc.t("slash.slashed_count", [slashed_count]),
		Loc.t("slash.best_combo", [best_combo_val]),
		Loc.t("game.cash_earned", [UITheme.format_number(run_cash)]),
	]
	var challenge_line := _resolve_challenge(final_score)
	if not challenge_line.is_empty():
		_run_info_label.text += "\n" + challenge_line
	DailyMissions.record_run(GameMode.Mode.SLASH, final_score)
	for text in DailyMissions.take_completed():
		_run_info_label.text += "\n" + Loc.t("missions.done_line", [text])

	await get_tree().create_timer(0.55).timeout
	if not _arena.is_game_over:
		return
	_game_over_overlay.visible = true
	_game_over_dim.modulate.a = 0.0
	_game_over_card.pivot_offset = _game_over_card.size * 0.5
	_game_over_card.scale = Vector2(0.7, 0.7)
	_game_over_card.modulate.a = 0.0
	var tw := _game_over_card.create_tween().set_parallel(true)
	tw.tween_property(_game_over_dim, "modulate:a", 1.0, 0.25)
	tw.tween_property(_game_over_card, "modulate:a", 1.0, 0.18)
	tw.tween_property(_game_over_card, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if is_new_best:
		_new_best_badge.pivot_offset = _new_best_badge.size * 0.5
		var badge_tw := _new_best_badge.create_tween().set_loops(4)
		badge_tw.tween_property(_new_best_badge, "scale", Vector2(1.12, 1.12), 0.25)
		badge_tw.tween_property(_new_best_badge, "scale", Vector2.ONE, 0.25)


# --- FX Helpers --------------------------------------------------------------------------------

func _spawn_float_text(text: String, ui_pos: Vector2, font_size: int, color: Color, outline: Color, delay: float = 0.0) -> void:
	var lbl := UITheme.make_label(text, font_size, color, true, 10, outline)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_fx_layer.add_child(lbl)
	lbl.reset_size()
	var sz := lbl.get_combined_minimum_size()
	lbl.size = sz
	lbl.pivot_offset = sz * 0.5
	lbl.global_position = ui_pos - sz * 0.5
	lbl.scale = Vector2(0.3, 0.3)
	lbl.modulate.a = 0.0 if delay > 0.0 else 1.0
	var tw := lbl.create_tween()
	if delay > 0.0:
		tw.tween_interval(delay)
		tw.tween_property(lbl, "modulate:a", 1.0, 0.01)
	tw.tween_property(lbl, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(lbl, "position:y", lbl.position.y - 70.0, 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.25)
	tw.tween_callback(lbl.queue_free)


func _punch(node: Control, amount: float = 1.15) -> void:
	if node == null:
		return
	node.pivot_offset = node.size * 0.5
	node.scale = Vector2(amount, amount)
	var tw := node.create_tween()
	tw.tween_property(node, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _add_shake(amount: float) -> void:
	_shake = maxf(_shake, amount)


# --- Intro, Pause, Modals ----------------------------------------------------------------------

func _maybe_open_slash_intro() -> void:
	if SaveManager.is_slash_intro_hidden() or _slash_intro_modal == null:
		return
	_arena.cancel_slash()
	get_tree().paused = true
	_intro_paused_game = true
	_slash_intro_modal.open()


func _on_slash_intro_closed() -> void:
	if _intro_paused_game:
		_intro_paused_game = false
		if not _pause_overlay.visible:
			get_tree().paused = false


func _on_pause_pressed() -> void:
	if _arena.is_game_over or get_tree().paused:
		return
	AudioManager.play_click()
	_arena.cancel_slash()
	get_tree().paused = true
	_pause_overlay.visible = true
	_pause_card.pivot_offset = _pause_card.size * 0.5
	_pause_card.scale = Vector2(0.8, 0.8)
	var tw := _pause_card.create_tween()
	tw.tween_property(_pause_card, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _on_resume_pressed() -> void:
	AudioManager.play_click()
	_pause_overlay.visible = false
	get_tree().paused = false


func _on_restart_pressed() -> void:
	AudioManager.play_click()
	get_tree().paused = false
	_pause_overlay.visible = false
	_game_over_overlay.visible = false
	_arena.reset_game()
	_reset_run_state()
	_on_arena_score_changed(_arena.score, _arena.best_score, 0)
	_refresh_hearts(_arena.hearts)
	_maybe_open_slash_intro()


func _on_skins_pressed() -> void:
	_skin_modal.open()


func _on_language_pressed() -> void:
	_language_modal.open()


func _on_language_changed(_code: String) -> void:
	_pause_title.text = Loc.t("game.paused")
	UITheme.set_button_content(_resume_button, "play", Loc.t("game.resume"), 36, Color.WHITE, UITheme.GREEN_SHADOW.darkened(0.2), 34.0)
	UITheme.set_button_content(_pause_restart_button, "restart", Loc.t("game.restart"), 30, Color.WHITE, UITheme.ORANGE_SHADOW.darkened(0.2), 30.0)
	_refresh_sound_button()
	UITheme.set_button_content(_pause_skins_button, "palette", Loc.t("menu.skins"), 26, Color.WHITE, UITheme.BLUE_SHADOW.darkened(0.2), 28.0)
	UITheme.set_button_texture_content(_pause_language_button, FlagIcons.get_flag(Loc.language), Loc.t("menu.language"), 24, UITheme.TEXT_DARK, Color(0, 0, 0, 0), Vector2(36.0, 24.0))
	UITheme.set_button_content(_pause_menu_button, "home", Loc.t("game.home"), 28, UITheme.TEXT_DARK, Color(0, 0, 0, 0), 30.0)

	_new_best_label.text = Loc.t("game.new_best_badge")
	UITheme.set_button_content(_play_again_button, "restart", Loc.t("game.play_again"), 36, Color.WHITE, UITheme.GREEN_SHADOW.darkened(0.2), 32.0)
	UITheme.set_button_content(_game_over_menu_button, "home", Loc.t("game.home"), 28, UITheme.TEXT_DARK, Color(0, 0, 0, 0), 30.0)
	_best_value.text = Loc.t("game.slash_best", [UITheme.format_number(_arena.best_score)])
	_run_title.text = Loc.t("slash.summary_title")

	_slash_intro_modal.refresh_language()
	_skin_modal.refresh_language()
	_language_modal.refresh_language()


func _on_skin_changed(_skin_id: String) -> void:
	_arena.refresh_skin()


func _on_sound_pressed() -> void:
	var next_state := not SaveManager.is_sfx_enabled()
	SaveManager.set_sfx_enabled(next_state)
	_refresh_sound_button()
	if next_state:
		AudioManager.play_click()


func _refresh_sound_button() -> void:
	var on := SaveManager.is_sfx_enabled()
	UITheme.set_button_content(_pause_sound_button, "sound" if on else "mute", Loc.t("game.sound_on") if on else Loc.t("game.sound_off"), 24, UITheme.TEXT_DARK if on else UITheme.TEXT_MUTED, Color(0, 0, 0, 0), 28.0)


## Settles a forest challenge at game over: a win clears the forest and pays the bonus.
## Returns the summary line ("" for a normal run).
func _resolve_challenge(final_score: int) -> String:
	if _challenge.is_empty() or _challenge_done:
		return ""
	_challenge_done = true
	SceneManager.forest_challenge = {}
	var target := int(_challenge["target"])
	var bonus := MergeBoard.resolve_forest_challenge(_challenge["cell"], target, final_score)
	var won := final_score >= target
	SceneManager.forest_result = {"won": won, "bonus": bonus}
	if won:
		return Loc.t("forest.result_won", [UITheme.format_number(bonus)])
	return Loc.t("forest.result_lost", [UITheme.format_number(target)])


func _on_menu_pressed() -> void:
	AudioManager.play_click()
	# Always back to the Merge island (home), whether from a Dojo or a forest challenge.
	SceneManager.forest_challenge = {}
	SceneManager.selected_mode = GameMode.Mode.MERGE
	SceneManager.goto_scene_with_loading(SceneManager.HOME_SCENE, Loc.t("load.home"))
