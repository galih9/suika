extends Control

## Main Game scene: responsive portrait layout, casual HUD (score, best, next bubble), the fruit
## guide with unlock animations, toasts for fun moments, floating score pops, combos, screen
## shake, and the Pause / Game Over cards.

const COMBO_WINDOW := 1.1
const SCORE_MILESTONES := [1000, 2500, 5000, 10000, 20000, 50000]
const BIG_FRUIT_TOAST_LEVEL := 9
const BOARD_HEIGHT := 860.0
## On wide screens the score, the next fruit and the fruit guide stay close around the jar.
const WIDE_WIDTH := 1180.0
const WIDE_GUIDE_WIDTH := 250.0

@onready var _board: GameBoard = %GameBoard
@onready var _board_layer: Node2D = $BoardLayer
@onready var _fx_layer: Control = %FxLayer

@onready var _top_margin: MarginContainer = %TopMargin
@onready var _pause_button: Button = %PauseButton
@onready var _mode_badge: PanelContainer = %ModeBadge
@onready var _mode_label: Label = %ModeLabel
@onready var _score_value: Label = %ScoreValue
@onready var _best_chip: PanelContainer = %BestChip
@onready var _best_row: HBoxContainer = %BestRow
@onready var _best_value: Label = %BestValue
@onready var _next_bubble: PanelContainer = %NextBubble
@onready var _next_title: Label = %NextTitle
@onready var _next_icon: TextureRect = %NextIcon
@onready var _next_prop_tag: PanelContainer = %NextPropTag
@onready var _next_prop_label: Label = %NextPropLabel
@onready var _wave_bar: PanelContainer = %WaveBar
@onready var _wave_badge: PanelContainer = %WaveBadge
@onready var _wave_label: Label = %WaveLabel
@onready var _wave_progress_bar: ProgressBar = %WaveProgressBar
@onready var _wave_goal_label: Label = %WaveGoalLabel
@onready var _wave_timer_pill: PanelContainer = %WaveTimerPill
@onready var _wave_timer_label: Label = %WaveTimerLabel

@onready var _danger_banner: PanelContainer = %DangerBanner
@onready var _danger_label: Label = %DangerLabel
@onready var _bottom_margin: MarginContainer = %BottomMargin
@onready var _fruit_guide: FruitGuideStrip = %FruitGuide
@onready var _toasts: ToastStack = %Toasts

@onready var _pause_overlay: Control = %PauseOverlay
@onready var _pause_card: PanelContainer = %PauseCard
@onready var _pause_title: Label = %PauseTitle
@onready var _resume_button: Button = %ResumeButton
@onready var _pause_restart_button: Button = %PauseRestartButton
@onready var _pause_sound_button: Button = %PauseSoundButton
@onready var _pause_power_ups_button: Button = %PausePowerUpsButton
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
@onready var _run_fruits_row: HBoxContainer = %RunFruitsRow
@onready var _run_info_label: Label = %RunInfoLabel
@onready var _play_again_button: Button = %PlayAgainButton
@onready var _game_over_leaderboard_button: Button = %GameOverLeaderboardButton
@onready var _game_over_menu_button: Button = %GameOverMenuButton

var _top_hud_bottom: float = 170.0
var _bottom_bar_height: float = 124.0
var _power_up_modal: PowerUpModal
var _frenzy_intro_modal: FrenzyIntroModal
var _skin_modal: SkinModal
var _leaderboard_modal: LeaderboardModal
var _language_modal: LanguageModal
var _edge_splatter: EdgeSplatter
var _power_info_button: Button
var _modal_paused_game: bool = false
var _intro_paused_game: bool = false

# Run state
var _displayed_score: float = 0.0
var _target_score: int = 0
var _best_at_start: int = 0
var _best_toast_done: bool = false
var _milestone_index: int = 0
var _combo: int = 0
var _last_merge_time: float = -10.0
var _combo_toast_done: bool = false
var _run_merges: int = 0
var _run_cash: int = 0
var _run_new_discoveries: Array[int] = []
var _run_max_level: int = 0
var _danger_peak: float = 0.0
var _last_phew_time: float = -100.0
var _danger_time: float = 0.0
var _clock: float = 0.0
var _shake: float = 0.0
var _next_prop_seen_this_run: Dictionary = {}
var _max_drop_level: int = 4
var _wave_fill_normal: StyleBoxFlat
var _wave_fill_cleared: StyleBoxFlat
var _wave_timer_normal: StyleBoxFlat
var _wave_timer_cleared: StyleBoxFlat
var _wave_timer_urgent: StyleBoxFlat
var _wave_timer_state: int = -1
## Forest challenge from Merge Mode ({"cell", "target", "mode"}), empty for a normal run. Only the
## first run counts: playing again afterwards is a normal run.
var _challenge := {}
var _challenge_hit := false
var _challenge_line := ""
## End-of-run: hide the results card to look at the final jar, then bring it back.
var _view_board_button: Button
var _show_results_button: Button
## The tutorial's first run: it says how to play and ends at MergeTutorial.TRAINING_SCORE.
var _training := false
var _training_card: PanelContainer
const TRAINING_CARD_UNTIL := 40  # Points


func _ready() -> void:
	FruitRegistry.ensure_textures_ready()
	UITheme.apply_to(self)
	_apply_styles()
	var challenge: Dictionary = SceneManager.forest_challenge
	if not challenge.is_empty() and int(challenge.get("mode", -1)) == int(SceneManager.selected_mode):
		_challenge = challenge.duplicate()
		_announce_challenge.call_deferred()
	_training = MergeTutorial.is_training(SceneManager.selected_mode) and _challenge.is_empty()
	if _training:
		_announce_training.call_deferred()

	_board.score_changed.connect(_on_board_score_changed)
	_board.next_fruit_changed.connect(_on_board_next_fruit_changed)
	_board.danger_changed.connect(_on_board_danger_changed)
	_board.game_over.connect(_on_board_game_over)
	_board.fruit_merged.connect(_on_board_fruit_merged)
	_board.fruit_unlocked_at.connect(_on_board_fruit_unlocked_at)
	_board.explosion_triggered.connect(_on_board_explosion)
	_board.spawn_phase_changed.connect(_on_board_spawn_phase_changed)
	_board.spawn_floor_changed.connect(_on_board_spawn_floor_changed)
	_board.frenzy_wave_updated.connect(_on_board_frenzy_wave_updated)
	_board.frenzy_wave_advanced.connect(_on_board_frenzy_wave_advanced)

	_pause_button.pressed.connect(_on_pause_pressed)
	_resume_button.pressed.connect(_on_resume_pressed)
	_pause_restart_button.pressed.connect(_on_restart_pressed)
	_pause_sound_button.pressed.connect(_on_sound_pressed)
	_pause_power_ups_button.pressed.connect(_on_power_ups_pressed)
	_pause_skins_button.pressed.connect(_on_skins_pressed)
	_pause_language_button.pressed.connect(_on_language_pressed)
	_pause_menu_button.pressed.connect(_on_menu_pressed)
	_play_again_button.pressed.connect(_on_restart_pressed)
	_game_over_leaderboard_button.pressed.connect(_on_leaderboard_pressed)
	_game_over_menu_button.pressed.connect(_on_menu_pressed)
	_build_view_board_buttons()

	# Juice splats on the screen edges for combo splashes: above the HUD, below the modals.
	_edge_splatter = EdgeSplatter.new()
	add_child(_edge_splatter)
	move_child(_edge_splatter, _pause_overlay.get_index())

	_power_up_modal = PowerUpModal.new()
	add_child(_power_up_modal)
	_power_up_modal.closed.connect(_on_power_up_modal_closed)

	_frenzy_intro_modal = FrenzyIntroModal.new()
	add_child(_frenzy_intro_modal)
	_frenzy_intro_modal.closed.connect(_on_frenzy_intro_closed)

	_skin_modal = SkinModal.new()
	add_child(_skin_modal)

	_leaderboard_modal = LeaderboardModal.new()
	add_child(_leaderboard_modal)
	var pause_row := _pause_menu_button.get_parent()
	var pause_leaderboard := LeaderboardButton.make_wide(SceneManager.selected_mode)
	pause_row.add_child(pause_leaderboard)
	pause_row.move_child(pause_leaderboard, _pause_menu_button.get_index())

	_language_modal = LanguageModal.new()
	add_child(_language_modal)

	FruitRegistry.skin_changed.connect(_on_skin_changed)
	Loc.language_changed.connect(_on_language_changed)
	AdManager.banner_height_changed.connect(_on_banner_height_changed)

	get_viewport().size_changed.connect(_layout_board)
	_pause_overlay.visible = false
	_game_over_overlay.visible = false
	_danger_banner.visible = false

	_board.set_game_mode(SceneManager.selected_mode)
	var is_frenzy := _board.game_mode == GameMode.Mode.FRENZY
	# In Frenzy the pink power-up button doubles as the mode indicator.
	_mode_badge.visible = false
	_pause_power_ups_button.visible = is_frenzy
	_wave_bar.visible = is_frenzy
	if is_frenzy:
		_build_power_info_button()

	_reset_run_state()
	_refresh_sound_button()
	# Sync initial HUD values from board.
	_on_board_score_changed(_board.score, _board.best_score, 0)
	_on_board_next_fruit_changed(_board.next_level, _board.next_property)
	if is_frenzy:
		_on_board_frenzy_wave_updated(_board.frenzy_wave, _board.frenzy_wave_score, _board.frenzy_wave_target, _board.frenzy_wave_timer)
	_maybe_open_frenzy_intro()
	AdManager.show_banner()
	AudioManager.play_music(_board.game_mode)
	await get_tree().process_frame
	_layout_board()


func _exit_tree() -> void:
	AudioManager.stop_music(_board.game_mode)
	if Loc.language_changed.is_connected(_on_language_changed):
		Loc.language_changed.disconnect(_on_language_changed)
	if FruitRegistry.skin_changed.is_connected(_on_skin_changed):
		FruitRegistry.skin_changed.disconnect(_on_skin_changed)
	if AdManager.banner_height_changed.is_connected(_on_banner_height_changed):
		AdManager.banner_height_changed.disconnect(_on_banner_height_changed)
	# Never leave a screen-shake offset or paused tree behind for the next scene.
	if is_inside_tree():
		get_viewport().canvas_transform = Transform2D.IDENTITY
		if _intro_paused_game or _modal_paused_game:
			_intro_paused_game = false
			_modal_paused_game = false
			get_tree().paused = false


func _process(delta: float) -> void:
	_clock += delta
	# Count the score up smoothly.
	if absf(_displayed_score - float(_target_score)) > 0.5:
		_displayed_score = lerpf(_displayed_score, float(_target_score), minf(delta * 12.0, 1.0))
		_score_value.text = UITheme.format_number(roundi(_displayed_score))
	elif _score_value.text != UITheme.format_number(_target_score):
		_displayed_score = float(_target_score)
		_score_value.text = UITheme.format_number(_target_score)

	# Screen shake (visual only: canvas transform, physics bodies never move).
	if _shake > 0.01:
		_shake = move_toward(_shake, 0.0, delta * 40.0)
		var off := Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * _shake
		get_viewport().canvas_transform = Transform2D(0.0, off.round())
	elif get_viewport().canvas_transform != Transform2D.IDENTITY:
		get_viewport().canvas_transform = Transform2D.IDENTITY

	if _danger_banner.visible:
		var pulse := 1.0 + 0.05 * sin(_clock * 14.0)
		_danger_banner.pivot_offset = _danger_banner.size * 0.5
		_danger_banner.scale = Vector2(pulse, pulse)

	if _wave_bar.visible and _wave_timer_state == 2:
		var t_pulse := 1.0 + 0.06 * sin(_clock * 12.0)
		_wave_timer_pill.pivot_offset = _wave_timer_pill.size * 0.5
		_wave_timer_pill.scale = Vector2(t_pulse, t_pulse)
	elif _wave_timer_pill.scale != Vector2.ONE:
		_wave_timer_pill.scale = Vector2.ONE


# --- Styling ---------------------------------------------------------------------------------

func _apply_styles() -> void:
	_pause_button.text = ""
	UITheme.style_chunky_button(_pause_button, UITheme.CARD_WHITE, UITheme.CARD_SHADOW, UITheme.TEXT_DARK, 20, 30, false)
	UITheme.set_button_icon(_pause_button, "pause", 36.0, UITheme.TEXT_DARK)

	_mode_badge.add_theme_stylebox_override("panel", UITheme.make_panel_style(UITheme.PINK, UITheme.PINK_SHADOW, 14, 0, 12, 3))
	UITheme.style_label(_mode_label, 18, Color.WHITE, true)

	UITheme.style_label(_score_value, 72, Color.WHITE, true, 18, UITheme.OUTLINE_DARK)
	_score_value.add_theme_color_override("font_shadow_color", Color(0.18, 0.23, 0.36, 0.3))
	_score_value.add_theme_constant_override("shadow_offset_y", 7)
	_score_value.add_theme_constant_override("shadow_outline_size", 18)

	_best_chip.add_theme_stylebox_override("panel", UITheme.make_card_style(UITheme.CARD_WHITE, UITheme.CARD_SHADOW, 22, 14, 4, 4))
	var crown := PixelIcons.make_rect("crown", 24.0, UITheme.GOLD_SHADOW)
	crown.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_best_row.add_child(crown)
	_best_row.move_child(crown, 0)
	UITheme.style_label(_best_value, 22, UITheme.TEXT_DARK, true)

	var bubble := UITheme.make_card_style(UITheme.CARD_WHITE, UITheme.CARD_SHADOW, 40, 8, 6, 7)
	_next_bubble.add_theme_stylebox_override("panel", bubble)
	UITheme.style_label(_next_title, 18, UITheme.TEXT_MUTED, true)

	_wave_bar.add_theme_stylebox_override("panel", UITheme.make_card_style(UITheme.CARD_WHITE, UITheme.CARD_SHADOW, 22, 12, 8, 5))
	_wave_badge.add_theme_stylebox_override("panel", UITheme.make_panel_style(UITheme.PINK, UITheme.PINK_SHADOW, 14, 0, 12, 4))
	UITheme.style_label(_wave_label, 20, Color.WHITE, true, 5, UITheme.PINK_SHADOW)

	var wave_bg := UITheme.make_panel_style(Color("#E6F2F8"), Color("#C9DFEC"), 14, 2, 0, 0)
	_wave_fill_normal = UITheme.make_panel_style(UITheme.ORANGE, UITheme.ORANGE_SHADOW, 12, 0, 0, 0)
	_wave_fill_cleared = UITheme.make_panel_style(UITheme.GREEN, UITheme.GREEN_SHADOW, 12, 0, 0, 0)
	_wave_progress_bar.add_theme_stylebox_override("background", wave_bg)
	_wave_progress_bar.add_theme_stylebox_override("fill", _wave_fill_normal)
	UITheme.style_label(_wave_goal_label, 18, Color.WHITE, true, 6, UITheme.OUTLINE_DARK)

	_wave_timer_normal = UITheme.make_panel_style(UITheme.BLUE, UITheme.BLUE_SHADOW, 14, 0, 12, 4)
	_wave_timer_cleared = UITheme.make_panel_style(UITheme.GREEN, UITheme.GREEN_SHADOW, 14, 0, 12, 4)
	_wave_timer_urgent = UITheme.make_panel_style(UITheme.DANGER_RED, UITheme.DANGER_SHADOW, 14, 0, 12, 4)
	_wave_timer_pill.add_theme_stylebox_override("panel", _wave_timer_normal)
	UITheme.style_label(_wave_timer_label, 20, Color.WHITE, true, 5, UITheme.OUTLINE_DARK)

	_danger_banner.add_theme_stylebox_override("panel", UITheme.make_card_style(UITheme.DANGER_RED, UITheme.DANGER_SHADOW, 24, 20, 6, 5))
	UITheme.style_label(_danger_label, 24, Color.WHITE, true, 6, UITheme.DANGER_SHADOW)

	var modal_style := UITheme.make_card_style(UITheme.CARD_WHITE, UITheme.CARD_SHADOW, 36, 30, 26, 9)
	_pause_card.add_theme_stylebox_override("panel", modal_style)
	_game_over_card.add_theme_stylebox_override("panel", modal_style)
	UITheme.style_label(_pause_title, 52, UITheme.TEXT_DARK, true)
	UITheme.style_label(_game_over_title, 54, Color.WHITE, true, 16, UITheme.PINK_SHADOW)

	UITheme.style_primary_button(_resume_button)
	UITheme.set_button_content(_resume_button, "play", Loc.t("game.resume"), 36, Color.WHITE, UITheme.GREEN_SHADOW.darkened(0.2), 34.0)
	UITheme.style_orange_button(_pause_restart_button)
	UITheme.set_button_content(_pause_restart_button, "restart", Loc.t("game.restart"), 30, Color.WHITE, UITheme.ORANGE_SHADOW.darkened(0.2), 30.0)
	UITheme.style_secondary_button(_pause_sound_button)
	UITheme.style_secondary_button(_pause_power_ups_button)
	UITheme.set_button_content(_pause_power_ups_button, "bolt", Loc.t("menu.powerups"), 24, UITheme.TEXT_DARK, Color(0, 0, 0, 0), 26.0)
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
	UITheme.style_label(_run_info_label, 20, UITheme.TEXT_DARK)
	_run_info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	UITheme.style_primary_button(_play_again_button)
	UITheme.set_button_content(_play_again_button, "restart", Loc.t("game.play_again"), 36, Color.WHITE, UITheme.GREEN_SHADOW.darkened(0.2), 32.0)
	UITheme.style_chunky_button(_game_over_leaderboard_button, UITheme.GOLD, UITheme.GOLD_SHADOW, Color.WHITE, 26, 26)
	UITheme.set_button_content(_game_over_leaderboard_button, "podium", Loc.t("lb.button"), 26, Color.WHITE, UITheme.GOLD_SHADOW.darkened(0.2), 28.0)
	UITheme.style_secondary_button(_game_over_menu_button)
	UITheme.set_button_content(_game_over_menu_button, "home", Loc.t("game.home"), 28, UITheme.TEXT_DARK, Color(0, 0, 0, 0), 30.0)

	_pause_title.text = Loc.t("game.paused")
	_next_title.text = Loc.t("game.next")
	_new_best_label.text = Loc.t("game.new_best_badge")


func _build_power_info_button() -> void:
	_power_info_button = UITheme.make_icon_button("bolt", UITheme.PINK, UITheme.PINK_SHADOW, Color.WHITE, 60.0, 28.0)
	_power_info_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_power_info_button.tooltip_text = Loc.t("menu.powerups")
	_power_info_button.pressed.connect(_on_power_ups_pressed)
	_mode_badge.get_parent().add_child(_power_info_button)


# --- Layout ----------------------------------------------------------------------------------

func _on_banner_height_changed(_height_pixels: int) -> void:
	_layout_board()


func _layout_board() -> void:
	var vp := get_viewport()
	var vp_size := get_viewport_rect().size
	var safe_top := UITheme.get_safe_top(vp)
	var safe_bottom := UITheme.get_safe_bottom(vp)
	var banner_top := AdManager.get_banner_height_in_viewport(vp)
	var top_pad := 12.0 if banner_top > 0.0 else 22.0
	_top_margin.add_theme_constant_override("margin_top", int(roundf(top_pad + safe_top + banner_top)))
	_bottom_margin.add_theme_constant_override("margin_bottom", int(18.0 + safe_bottom))

	# A wide screen is short: the fruit guide stands beside the jar there, not under it.
	var wide := WideLayout.is_wide(vp)
	_fruit_guide.set_upright(wide)
	var side := WideLayout.side_margin(vp, WIDE_WIDTH, 22.0)
	_top_margin.add_theme_constant_override("margin_left", side)
	_top_margin.add_theme_constant_override("margin_right", side)
	_bottom_margin.add_theme_constant_override("margin_left", side if wide else 18)
	_bottom_margin.add_theme_constant_override("margin_right", int(vp_size.x - WIDE_GUIDE_WIDTH) - side if wide else 18)

	_top_hud_bottom = maxf(_top_margin.get_combined_minimum_size().y, 150.0 + banner_top)
	_top_margin.offset_bottom = _top_hud_bottom
	_bottom_bar_height = 18.0 + safe_bottom if wide else maxf(_bottom_margin.get_combined_minimum_size().y, 110.0)
	var avail_h := maxf(vp_size.y - _top_hud_bottom - _bottom_bar_height, 420.0)

	# Keep the RigidBody2D parent at unit scale so physics stays rock-solid.
	_board.scale = Vector2.ONE
	# The held fruit floats ~20px above the board origin, so leave a little air above it.
	var top_y := _top_hud_bottom + maxf((avail_h - BOARD_HEIGHT) * 0.5, 0.0)
	_board.position = Vector2(roundf(vp_size.x * 0.5), roundf(top_y))

	_toasts.area_source = _toast_area
	_toasts.single = not wide
	_toasts.from_side = wide
	_place_danger_banner()
	if is_instance_valid(_training_card):
		_training_card.reset_size()
		_training_card.position = (_board.position + Vector2(-_training_card.size.x * 0.5, 190.0)).round()


## Where popups may show: never over the fruit waiting above the jar or the next one's bubble. Upright
## that's the top row between the buttons and the bubble; on wide screens it's right of the jar.
func _toast_area() -> Rect2:
	var view := get_viewport_rect().size
	var next_col := (_next_bubble.get_parent() as Control).get_global_rect()
	if WideLayout.is_wide(get_viewport()):
		var left := _board.position.x + JarContainer.INNER_HALF_WIDTH + 44.0
		var top := maxf(next_col.end.y, _top_hud_bottom) + 16.0
		return Rect2(left, top, minf(view.x - left - 20.0, 560.0), view.y - top - 20.0)
	var from_x := _pause_button.get_global_rect().end.x + 12.0
	var row := (_next_bubble.get_parent().get_parent() as Control).get_global_rect()
	return Rect2(from_x, row.position.y, next_col.position.x - 12.0 - from_x, row.size.y)


func _place_danger_banner() -> void:
	var sz := _danger_banner.get_combined_minimum_size()
	_danger_banner.size = sz
	var anchor := _board.to_global(Vector2(0.0, JarContainer.JAR_TOP_Y + 22.0))
	_danger_banner.global_position = Vector2(anchor.x - sz.x * 0.5, anchor.y)


func _board_to_ui(local_pos: Vector2) -> Vector2:
	return _board.get_global_transform() * local_pos


# --- Run state -------------------------------------------------------------------------------

func _reset_run_state() -> void:
	_target_score = 0
	_displayed_score = 0.0
	_best_at_start = SaveManager.get_high_score(_board.game_mode)
	_best_toast_done = false
	_milestone_index = 0
	_combo = 0
	_last_merge_time = -10.0
	_combo_toast_done = false
	_run_merges = 0
	_run_cash = 0
	_run_new_discoveries.clear()
	_run_max_level = 0
	_danger_peak = 0.0
	_danger_time = 0.0
	_next_prop_seen_this_run.clear()
	_max_drop_level = 4
	_fruit_guide.reset_run()
	_toasts.clear()
	if _edge_splatter != null:
		_edge_splatter.clear()
	for child in _fx_layer.get_children():
		child.queue_free()


# --- Board signal handlers -------------------------------------------------------------------

func _announce_challenge() -> void:
	await get_tree().create_timer(0.9).timeout
	if is_inside_tree() and not _challenge.is_empty():
		_toasts.show_toast(Loc.t("forest.goal", [UITheme.format_number(int(_challenge["target"]))]), "", PixelIcons.get_icon("land"), UITheme.GREEN, 2.6, true)


## A card over the empty jar: what to reach and how to play. It lets every touch through, and goes once the
## first fruits have merged.
func _announce_training() -> void:
	_training_card = PanelContainer.new()
	_training_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_training_card.add_theme_stylebox_override("panel", UITheme.make_card_style(UITheme.CARD_WHITE, UITheme.CARD_SHADOW, 26, 22, 18, 8))
	var col := VBoxContainer.new()
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_theme_constant_override("separation", 6)
	_training_card.add_child(col)
	for line: Array in [[Loc.t("tutorial.run_goal", [UITheme.format_number(MergeTutorial.TRAINING_SCORE)]), 32, UITheme.GREEN_SHADOW], [Loc.t("tutorial.run_how"), 23, UITheme.TEXT_DARK]]:
		var label := UITheme.make_label(line[0], line[1], line[2], true)
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.custom_minimum_size = Vector2(440.0, 0.0)
		col.add_child(label)
	add_child(_training_card)
	move_child(_training_card, _pause_overlay.get_index())
	_layout_board()


## Settles a forest challenge at game over: a win clears the forest and pays the bonus.
func _resolve_challenge(final_score: int) -> void:
	_challenge_line = ""
	if _challenge.is_empty():
		return
	var target := int(_challenge["target"])
	var bonus := MergeBoard.resolve_forest_challenge(_challenge["cell"], target, final_score)
	var won := final_score >= target
	SceneManager.forest_challenge = {}
	SceneManager.forest_result = {"won": won, "bonus": bonus}
	_challenge_line = Loc.t("forest.result_won", [UITheme.format_number(bonus)]) if won else Loc.t("forest.result_lost", [UITheme.format_number(target)])
	_challenge = {}


func _on_board_score_changed(new_score: int, new_best: int, delta_points: int) -> void:
	_target_score = new_score
	if not _challenge.is_empty() and not _challenge_hit and new_score >= int(_challenge["target"]):
		_challenge_hit = true
		_toasts.show_toast(Loc.t("forest.goal_reached"), "", PixelIcons.get_icon("land"), UITheme.GREEN, 1.8, true)
	if delta_points <= 0:
		_displayed_score = float(new_score)
		_score_value.text = UITheme.format_number(new_score)
	var best_key := "game.frenzy_best" if _board.game_mode == GameMode.Mode.FRENZY else "game.best"
	_best_value.text = Loc.t(best_key, [UITheme.format_number(new_best)])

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
		_check_skin_unlocks(new_score)
		if is_instance_valid(_training_card) and new_score >= TRAINING_CARD_UNTIL:
			_training_card.queue_free()
		if _training and new_score >= MergeTutorial.TRAINING_SCORE:
			_board.finish_training.call_deferred()  # Once this merge is done with.


func _check_skin_unlocks(score: int) -> void:
	var unlocked_ids := FruitRegistry.check_score_unlocks(score)
	for skin_id in unlocked_ids:
		var skin := FruitRegistry.skins.get_skin(skin_id)
		if skin == null:
			continue
		AudioManager.play_unlock()
		var icon_lvl: int = int(skin.preview_levels[skin.preview_levels.size() - 1]) if not skin.preview_levels.is_empty() else 0
		var icon := FruitRegistry.textures.get_skin_texture(skin, icon_lvl)
		if icon == null:
			icon = PixelIcons.get_icon("palette")
		_toasts.show_toast(
			Loc.t("skin.unlocked", [Loc.t(skin.name_key)]),
			Loc.t("toast.skin_unlocked_sub"),
			icon,
			skin.accent_color,
			ToastStack.HOLD_TIME,
			true
		)


func _milestone_cheer(m: int) -> String:
	if m >= 10000:
		return Loc.t("toast.cheer4")
	if m >= 5000:
		return Loc.t("toast.cheer3")
	if m >= 2500:
		return Loc.t("toast.cheer2")
	return Loc.t("toast.cheer1")


func _on_board_next_fruit_changed(next_lvl: int, next_prop: int = FruitProperty.Type.NONE) -> void:
	var tex := FruitRegistry.textures.get_texture(next_lvl)
	_next_icon.texture = tex
	var prop := next_prop as FruitProperty.Type
	# Same tint/outline look as in the jar for Sticky / Concrete / Charged.
	_next_icon.material = FruitRegistry.textures.get_property_material(prop)
	_punch(_next_icon, 1.25)

	if prop != FruitProperty.Type.NONE:
		_next_prop_tag.visible = true
		_next_prop_label.text = FruitProperty.get_short_label(prop)
		_next_prop_tag.add_theme_stylebox_override(
			"panel",
			UITheme.make_panel_style(FruitProperty.get_color(prop), FruitProperty.get_accent_color(prop), 14, 0, 12, 2)
		)
		UITheme.style_label(_next_prop_label, 18, Color.WHITE, true, 6, FruitProperty.get_accent_color(prop))
		_punch(_next_prop_tag, 1.3)
		_maybe_show_power_up_tip(prop)
	else:
		_next_prop_tag.visible = false


func _maybe_show_power_up_tip(prop: FruitProperty.Type) -> void:
	if SaveManager.has_seen_power_up(int(prop)):
		return
	SaveManager.mark_power_up_seen(int(prop))
	var desc := Loc.t("pu.%s.tip" % Loc.prop_key(prop))
	var icon: Texture2D = FruitRegistry.textures.get_property_icon(prop)
	if icon == null:
		icon = PixelIcons.get_icon("bolt")
	_toasts.show_toast(Loc.t("toast.powerup", [FruitProperty.get_display_name(prop)]), desc, icon, FruitProperty.get_color(prop))


func _on_board_fruit_merged(level: int, local_pos: Vector2, points: int, is_max_bonus: bool) -> void:
	_run_merges += 1
	_run_max_level = maxi(_run_max_level, level)

	# Combo: merges in quick succession.
	if _clock - _last_merge_time <= COMBO_WINDOW:
		_combo += 1
	else:
		_combo = 1
	_last_merge_time = _clock

	var ui_pos := _board_to_ui(local_pos)
	var col := FruitRegistry.textures.get_primary_color(level)
	var font_size := int(lerpf(30.0, 54.0, clampf(float(level) / 14.0, 0.0, 1.0)))
	_spawn_float_text("+%d" % points, ui_pos, font_size, Color.WHITE, col.darkened(0.35))

	# Combo splash plays only sometimes (chance grows with the combo), see AudioManager.
	var splashed := AudioManager.try_play_combo_splash(_combo)
	if splashed:
		# Splat the screen edges in this fruit's own sprite colours.
		_edge_splatter.splash(FruitRegistry.textures.get_palette(level), _combo)
		_add_shake(3.0)
	if _combo >= 3:
		_spawn_float_text(Loc.t("game.combo", [_combo]), ui_pos + Vector2(0.0, -48.0), 30, UITheme.GOLD, UITheme.GOLD_SHADOW.darkened(0.3), 0.08)
		if not splashed:
			AudioManager.play_pop(1.0 + 0.08 * float(mini(_combo, 8)))
	if _combo >= 5 and not _combo_toast_done:
		_combo_toast_done = true
		_toasts.show_toast(Loc.t("game.combo", [_combo]), Loc.t("toast.combo_sub"), PixelIcons.get_icon("sparkle"), UITheme.ORANGE)

	if is_max_bonus:
		_add_shake(14.0)
		_toasts.show_toast(Loc.t("toast.smash", [Loc.fruit_name(level)]), Loc.t("toast.smash_sub", [UITheme.format_number(points)]), FruitRegistry.textures.get_texture(level), UITheme.PINK, ToastStack.HOLD_TIME, true)
	elif level >= 11:
		_add_shake(8.0)
	elif level >= 8:
		_add_shake(4.0)


func _on_board_fruit_unlocked_at(level: int, local_pos: Vector2) -> void:
	var first_ever := SaveManager.discover(level)
	if first_ever:
		_run_new_discoveries.append(level)
	_fly_to_guide(level, _board_to_ui(local_pos), first_ever)

	var fruit_name := Loc.fruit_name(level)
	var total := FruitRegistry.catalog.get_count()
	if first_ever:
		if SaveManager.get_next_undiscovered(total) < 0:
			_toasts.show_toast(Loc.t("toast.complete"), Loc.t("toast.complete_sub", [total]), FruitRegistry.textures.get_texture(level), UITheme.PINK, 3.2, true)
		else:
			_toasts.show_toast(Loc.t("toast.new_fruit", [fruit_name]), Loc.t("toast.new_fruit_sub", [SaveManager.get_discovered_count(total), total]), FruitRegistry.textures.get_texture(level), UITheme.GOLD, 2.8, true)
	elif level >= BIG_FRUIT_TOAST_LEVEL:
		_toasts.show_toast(Loc.t("toast.wow", [fruit_name]), Loc.t("toast.tier", [level + 1, total]), FruitRegistry.textures.get_texture(level), UITheme.BLUE)


func _on_board_spawn_phase_changed(_phase: int, max_drop_level: int) -> void:
	var sub := Loc.t("toast.drops_sub")
	var icon: Texture2D = PixelIcons.get_icon("bolt")
	if max_drop_level > _max_drop_level:
		sub = Loc.t("toast.drops_new", [Loc.fruit_name(max_drop_level)])
		icon = FruitRegistry.textures.get_texture(max_drop_level)
	_max_drop_level = maxi(_max_drop_level, max_drop_level)
	_toasts.show_toast(Loc.t("toast.drops"), sub, icon, UITheme.GREEN)


func _on_board_spawn_floor_changed(floor_level: int) -> void:
	# The fruit right below the new floor just retired from (normal) drops.
	var retired := floor_level - 1
	_toasts.show_toast(
		Loc.t("toast.floor"),
		Loc.t("toast.floor_sub", [Loc.fruit_plural(retired)]),
		FruitRegistry.textures.get_texture(floor_level),
		UITheme.GREEN
	)


func _on_board_explosion(_local_pos: Vector2, _blast_radius: float, is_nuclear: bool) -> void:
	_add_shake(16.0 if is_nuclear else 9.0)


func _on_board_frenzy_wave_updated(wave: int, wave_score: int, wave_target: int, time_left: float) -> void:
	if not _wave_bar.visible:
		return
	_wave_label.text = Loc.t("frenzy.wave", [wave])
	_wave_goal_label.text = Loc.t("frenzy.goal", [UITheme.format_number(wave_score), UITheme.format_number(wave_target)])
	_wave_progress_bar.max_value = float(maxi(wave_target, 1))
	_wave_progress_bar.value = float(mini(wave_score, wave_target))
	_wave_timer_label.text = Loc.t("frenzy.timer", [maxf(time_left, 0.0)])

	var cleared := wave_score >= wave_target
	var next_state := 1 if cleared else (2 if time_left <= 5.0 else 0)
	if next_state != _wave_timer_state:
		_wave_timer_state = next_state
		_wave_progress_bar.add_theme_stylebox_override("fill", _wave_fill_cleared if cleared else _wave_fill_normal)
		match next_state:
			1:
				_wave_timer_pill.add_theme_stylebox_override("panel", _wave_timer_cleared)
			2:
				_wave_timer_pill.add_theme_stylebox_override("panel", _wave_timer_urgent)
			_:
				_wave_timer_pill.add_theme_stylebox_override("panel", _wave_timer_normal)


func _on_board_frenzy_wave_advanced(new_wave: int, new_target: int, unlocked_obstacle: int) -> void:
	if _wave_bar.visible:
		_punch(_wave_badge, 1.25)
	var target_str := UITheme.format_number(new_target)
	if unlocked_obstacle != FruitProperty.Type.NONE:
		var prop := unlocked_obstacle as FruitProperty.Type
		var icon := FruitRegistry.textures.get_property_icon(prop)
		if icon == null:
			icon = PixelIcons.get_icon("bolt")
		_toasts.show_toast(
			Loc.t("toast.wave", [new_wave]),
			Loc.t("toast.wave_obstacle", [FruitProperty.get_display_name(prop), target_str]),
			icon,
			FruitProperty.get_color(prop),
			ToastStack.HOLD_TIME,
			true
		)
	elif new_wave > FruitProperty.WAVE_UNLOCK_NUCLEAR:
		_toasts.show_toast(
			Loc.t("toast.wave", [new_wave]),
			Loc.t("toast.wave_chaos", [target_str]),
			PixelIcons.get_icon("fire"),
			UITheme.PINK
		)
	else:
		_toasts.show_toast(
			Loc.t("toast.wave", [new_wave]),
			Loc.t("toast.wave_sub", [target_str]),
			PixelIcons.get_icon("star"),
			UITheme.GREEN
		)


func _on_board_danger_changed(is_triggered: bool, progress: float) -> void:
	var was_visible := _danger_banner.visible
	_danger_banner.visible = is_triggered
	if is_triggered:
		_danger_peak = maxf(_danger_peak, progress)
		var remaining := maxf((1.0 - progress) * _board.danger_detector.grace_duration, 0.0)
		_danger_label.text = Loc.t("game.too_full", [remaining])
		if not was_visible:
			_place_danger_banner()
			_punch(_danger_banner, 1.25)
	elif was_visible and not _board.is_game_over:
		# Survived a close call.
		if _danger_peak >= 0.4 and _clock - _last_phew_time > 15.0:
			_last_phew_time = _clock
			_toasts.show_toast(Loc.t("toast.phew"), Loc.t("toast.phew_sub"), PixelIcons.get_icon("star"), UITheme.BLUE)
		_danger_peak = 0.0


func _on_board_game_over(final_score: int, is_new_best: bool) -> void:
	_danger_banner.visible = false
	_check_skin_unlocks(maxi(final_score, SaveManager.get_best_high_score()))
	SaveManager.record_run(_run_merges)
	# However it ended, the way on from the tutorial's run is back to the island.
	if _training:
		_play_again_button.visible = false
		_game_over_leaderboard_button.visible = false
		UITheme.style_primary_button(_game_over_menu_button)
		UITheme.set_button_content(_game_over_menu_button, "home", Loc.t("game.home"), 28, Color.WHITE, UITheme.GREEN_SHADOW.darkened(0.2), 30.0)
		MergeTutorial.training_done()
	# Every finished run pays cash for the Store (Google Play still gets the plain score).
	_run_cash = Economy.award_run(final_score, _board.game_mode)
	_resolve_challenge(final_score)
	DailyMissions.record_run(_board.game_mode, final_score, _run_merges)
	_add_shake(10.0)
	AudioManager.play_pop(0.7)

	_target_score = final_score
	_new_best_badge.visible = is_new_best
	_final_score_label.text = UITheme.format_number(final_score)
	_final_best_label.text = Loc.t("game.final_best", [UITheme.format_number(SaveManager.get_high_score(_board.game_mode))])
	if _training:
		_game_over_title.text = Loc.t("tutorial.run_done")
	elif is_new_best:
		_game_over_title.text = Loc.t("game.record")
	elif _board.game_over_reason == GameBoard.GameOverReason.WAVE_TIMEOUT:
		_game_over_title.text = Loc.t("game.wave_failed")
	else:
		_game_over_title.text = Loc.t("game.over")
	_build_run_summary()

	# Let the player see the overflow for a beat before the card slides in.
	await get_tree().create_timer(0.6).timeout
	if not _board.is_game_over:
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


func _build_run_summary() -> void:
	for child in _run_fruits_row.get_children():
		child.queue_free()
	var total := FruitRegistry.catalog.get_count()
	var top := clampi(_run_max_level, 0, total - 1)
	for i in range(total):
		if _fruit_guide.is_made_this_run(i):
			top = maxi(top, i)
	# Show the climb up to the biggest fruit made this run.
	var first := maxi(top - 5, 0)
	for i in range(first, top + 1):
		var t := float(i - first) / float(maxi(top - first, 1))
		var icon := UITheme.make_fruit_icon(i, lerpf(30.0, 64.0, t))
		icon.size_flags_vertical = Control.SIZE_SHRINK_END
		_run_fruits_row.add_child(icon)
	_run_title.text = Loc.t("game.biggest", [Loc.fruit_name(top)])

	var lines: Array[String] = []
	if not _run_new_discoveries.is_empty():
		lines.append(Loc.t("game.discoveries", [_run_new_discoveries.size(), SaveManager.get_discovered_count(total), total]))
	else:
		var next_goal := SaveManager.get_next_undiscovered(total)
		if next_goal > 0:
			lines.append(Loc.t("game.next_discover", [Loc.fruit_plural(next_goal - 1)]))
		elif next_goal < 0:
			lines.append(Loc.t("game.complete"))
	if _board.game_mode == GameMode.Mode.FRENZY:
		lines.append(Loc.t("game.wave_reached", [_board.frenzy_wave]))
	lines.append(Loc.t("game.merges", [_run_merges]))
	if _run_cash > 0:
		lines.append(Loc.t("game.cash_earned", [UITheme.format_number(_run_cash)]))
	if not _challenge_line.is_empty():
		lines.append(_challenge_line)
		_challenge_line = ""
	for text in DailyMissions.take_completed():
		lines.append(Loc.t("missions.done_line", [text]))
	_run_info_label.text = "\n".join(PackedStringArray(lines))


# --- FX helpers ------------------------------------------------------------------------------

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


## A copy of the new fruit arcs from the merge spot into its slot in the fruit guide.
func _fly_to_guide(level: int, from_ui: Vector2, first_ever: bool) -> void:
	var def := FruitRegistry.catalog.get_fruit(level)
	var start_px := clampf((def.radius * 2.0) if def != null else 48.0, 32.0, 120.0)
	var icon := UITheme.make_fruit_icon(level, start_px)
	icon.size = Vector2(start_px, start_px)
	icon.pivot_offset = icon.size * 0.5
	_fx_layer.add_child(icon)
	icon.global_position = from_ui - icon.size * 0.5

	var end_center := _fruit_guide.get_slot_global_center(level)
	var end_scale := _fruit_guide.get_slot_icon_size(level) / start_px
	var start_center := from_ui
	var control_pt := Vector2(lerpf(start_center.x, end_center.x, 0.5), minf(start_center.y, end_center.y) - 140.0)
	var duration := 0.75 if first_ever else 0.55

	var tw := icon.create_tween()
	if first_ever:
		# Brief "look at me!" hold with a wobble before flying.
		tw.tween_property(icon, "scale", Vector2(1.35, 1.35), 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(icon, "rotation", 0.2, 0.08)
		tw.tween_property(icon, "rotation", -0.2, 0.1)
		tw.tween_property(icon, "rotation", 0.0, 0.08)
	var start_scale := 1.35 if first_ever else 1.0
	var fly := func(t: float) -> void:
		# Quadratic bezier arc from the jar up and over into the guide slot.
		var a := start_center.lerp(control_pt, t)
		var b := control_pt.lerp(end_center, t)
		icon.global_position = a.lerp(b, t) - icon.size * 0.5
		var s := lerpf(start_scale, end_scale, t)
		icon.scale = Vector2(s, s)
		icon.rotation = t * TAU * 0.5
	tw.tween_method(fly, 0.0, 1.0, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_callback(func() -> void:
		icon.queue_free()
		_fruit_guide.play_unlock(level, first_ever)
		AudioManager.play_pop(1.2 if first_ever else 1.0)
	)


func _punch(node: Control, amount: float = 1.15) -> void:
	if node == null:
		return
	node.pivot_offset = node.size * 0.5
	node.scale = Vector2(amount, amount)
	var tw := node.create_tween()
	tw.tween_property(node, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _add_shake(amount: float) -> void:
	_shake = maxf(_shake, amount)


# --- Buttons ---------------------------------------------------------------------------------

func _on_pause_pressed() -> void:
	if _board.is_game_over or get_tree().paused:
		return
	AudioManager.play_click()
	_board.dropper.cancel_drag()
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


# --- Peek at the final board ----------------------------------------------------------------

func _build_view_board_buttons() -> void:
	_view_board_button = Button.new()
	_view_board_button.custom_minimum_size = Vector2(0, 64)
	_view_board_button.focus_mode = Control.FOCUS_NONE
	UITheme.style_secondary_button(_view_board_button, 22, 22)
	_view_board_button.pressed.connect(hide_results)
	var vbox := _game_over_menu_button.get_parent().get_parent()
	vbox.add_child(_view_board_button)

	# Floats over the board while the results are hidden; tapping it brings them back.
	_show_results_button = Button.new()
	_show_results_button.visible = false
	_show_results_button.focus_mode = Control.FOCUS_NONE
	_show_results_button.process_mode = Node.PROCESS_MODE_ALWAYS
	UITheme.style_primary_button(_show_results_button, 28, 32)
	_show_results_button.pressed.connect(show_results)
	add_child(_show_results_button)
	move_child(_show_results_button, _game_over_overlay.get_index() + 1)
	_refresh_view_board_text()


func _refresh_view_board_text() -> void:
	if _view_board_button == null:
		return
	UITheme.set_button_content(_view_board_button, "focus", Loc.t("game.view_board"), 22, UITheme.TEXT_DARK, Color(0, 0, 0, 0), 24.0)
	UITheme.set_button_content(_show_results_button, "trophy", Loc.t("game.show_results"), 28, Color.WHITE, UITheme.GREEN_SHADOW.darkened(0.2), 30.0)


## Hides the results card (and its dim) so the final jar can be seen.
func hide_results() -> void:
	if not _game_over_overlay.visible:
		return
	AudioManager.play_click()
	var tw := _game_over_card.create_tween().set_parallel(true)
	tw.tween_property(_game_over_dim, "modulate:a", 0.0, 0.18)
	tw.tween_property(_game_over_card, "modulate:a", 0.0, 0.15)
	tw.tween_property(_game_over_card, "scale", Vector2(0.9, 0.9), 0.15)
	tw.chain().tween_callback(func() -> void:
		_game_over_overlay.visible = false
		# Sits where the fruit guide is (faded out meanwhile), so it never covers the jar.
		var r := _fruit_guide.get_global_rect()
		_show_results_button.position = r.position - get_global_rect().position
		_show_results_button.size = r.size
		if WideLayout.is_wide(get_viewport()):  # The guide is a tall panel beside the jar there.
			_show_results_button.position.y += r.size.y - 110.0
			_show_results_button.size.y = 110.0
		_fruit_guide.modulate.a = 0.0
		_show_results_button.visible = true
		_show_results_button.pivot_offset = _show_results_button.size * 0.5
		_show_results_button.scale = Vector2(0.7, 0.7)
		_show_results_button.create_tween().tween_property(_show_results_button, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	)


## Brings the results card back.
func show_results() -> void:
	if _game_over_overlay.visible:
		return
	AudioManager.play_click()
	_show_results_button.visible = false
	_fruit_guide.modulate.a = 1.0
	_game_over_overlay.visible = true
	_game_over_card.pivot_offset = _game_over_card.size * 0.5
	var tw := _game_over_card.create_tween().set_parallel(true)
	tw.tween_property(_game_over_dim, "modulate:a", 1.0, 0.2)
	tw.tween_property(_game_over_card, "modulate:a", 1.0, 0.15)
	tw.tween_property(_game_over_card, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _on_restart_pressed() -> void:
	AudioManager.play_click()
	get_tree().paused = false
	_pause_overlay.visible = false
	_game_over_overlay.visible = false
	_show_results_button.visible = false
	_fruit_guide.modulate.a = 1.0
	_danger_banner.visible = false
	_board.reset_game()
	_reset_run_state()
	_on_board_score_changed(_board.score, _board.best_score, 0)
	if _wave_bar.visible:
		_on_board_frenzy_wave_updated(_board.frenzy_wave, _board.frenzy_wave_score, _board.frenzy_wave_target, _board.frenzy_wave_timer)
	_maybe_open_frenzy_intro()


func _maybe_open_frenzy_intro() -> void:
	if _board.game_mode != GameMode.Mode.FRENZY:
		return
	if SaveManager.is_frenzy_intro_hidden() or _frenzy_intro_modal == null:
		return
	_board.dropper.cancel_drag()
	get_tree().paused = true
	_intro_paused_game = true
	_frenzy_intro_modal.open()


func _on_frenzy_intro_closed() -> void:
	if _intro_paused_game:
		_intro_paused_game = false
		if not _pause_overlay.visible and not _modal_paused_game:
			get_tree().paused = false


func _on_power_ups_pressed() -> void:
	if _board.is_game_over:
		return
	if not get_tree().paused:
		_board.dropper.cancel_drag()
		get_tree().paused = true
		_modal_paused_game = true
	_power_up_modal.open()


func _on_power_up_modal_closed() -> void:
	if _modal_paused_game:
		_modal_paused_game = false
		if not _pause_overlay.visible:
			get_tree().paused = false


func _on_skins_pressed() -> void:
	_skin_modal.open()


func _on_leaderboard_pressed() -> void:
	_leaderboard_modal.open(int(_board.game_mode))


func _on_language_pressed() -> void:
	_language_modal.open()


func _on_language_changed(_code: String) -> void:
	_pause_title.text = Loc.t("game.paused")
	UITheme.set_button_content(_resume_button, "play", Loc.t("game.resume"), 36, Color.WHITE, UITheme.GREEN_SHADOW.darkened(0.2), 34.0)
	UITheme.set_button_content(_pause_restart_button, "restart", Loc.t("game.restart"), 30, Color.WHITE, UITheme.ORANGE_SHADOW.darkened(0.2), 30.0)
	_refresh_sound_button()
	UITheme.set_button_content(_pause_power_ups_button, "bolt", Loc.t("menu.powerups"), 24, UITheme.TEXT_DARK, Color(0, 0, 0, 0), 26.0)
	UITheme.set_button_content(_pause_skins_button, "palette", Loc.t("menu.skins"), 26, Color.WHITE, UITheme.BLUE_SHADOW.darkened(0.2), 28.0)
	UITheme.set_button_texture_content(_pause_language_button, FlagIcons.get_flag(Loc.language), Loc.t("menu.language"), 24, UITheme.TEXT_DARK, Color(0, 0, 0, 0), Vector2(36.0, 24.0))
	UITheme.set_button_content(_pause_menu_button, "home", Loc.t("game.home"), 28, UITheme.TEXT_DARK, Color(0, 0, 0, 0), 30.0)

	_next_title.text = Loc.t("game.next")
	_new_best_label.text = Loc.t("game.new_best_badge")
	UITheme.set_button_content(_play_again_button, "restart", Loc.t("game.play_again"), 36, Color.WHITE, UITheme.GREEN_SHADOW.darkened(0.2), 32.0)
	UITheme.set_button_content(_game_over_leaderboard_button, "podium", Loc.t("lb.button"), 26, Color.WHITE, UITheme.GOLD_SHADOW.darkened(0.2), 28.0)
	UITheme.set_button_content(_game_over_menu_button, "home", Loc.t("game.home"), 28, UITheme.TEXT_DARK, Color(0, 0, 0, 0), 30.0)
	_refresh_view_board_text()

	var best_key := "game.frenzy_best" if _board.game_mode == GameMode.Mode.FRENZY else "game.best"
	_best_value.text = Loc.t(best_key, [UITheme.format_number(_board.best_score)])
	if _next_prop_tag.visible:
		_next_prop_label.text = FruitProperty.get_short_label(_board.next_property as FruitProperty.Type)
	if _power_info_button != null and is_instance_valid(_power_info_button):
		_power_info_button.tooltip_text = Loc.t("menu.powerups")
	if _wave_bar.visible:
		_on_board_frenzy_wave_updated(_board.frenzy_wave, _board.frenzy_wave_score, _board.frenzy_wave_target, _board.frenzy_wave_timer)

	_fruit_guide.refresh_language()
	_power_up_modal.refresh_language()
	_frenzy_intro_modal.refresh_language()
	_skin_modal.refresh_language()
	_leaderboard_modal.refresh_language()
	_language_modal.refresh_language()


func _on_skin_changed(_skin_id: String) -> void:
	_next_icon.texture = FruitRegistry.textures.get_texture(_board.next_level)
	_fruit_guide.refresh_skin()
	_power_up_modal.refresh_skin()


func _on_sound_pressed() -> void:
	var next_state := not SaveManager.is_sfx_enabled()
	SaveManager.set_sfx_enabled(next_state)
	_refresh_sound_button()
	if next_state:
		AudioManager.play_click()


func _refresh_sound_button() -> void:
	var on := SaveManager.is_sfx_enabled()
	UITheme.set_button_content(_pause_sound_button, "sound" if on else "mute", Loc.t("game.sound_on") if on else Loc.t("game.sound_off"), 24, UITheme.TEXT_DARK if on else UITheme.TEXT_MUTED, Color(0, 0, 0, 0), 28.0)


func _on_menu_pressed() -> void:
	AudioManager.play_click()
	SceneManager.selected_mode = GameMode.Mode.MERGE
	SceneManager.goto_scene_with_loading(SceneManager.HOME_SCENE, Loc.t("load.home"))
