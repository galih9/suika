extends Control

## Merge Mode: a floating isometric grass island over the cloudy pixel sky. Drag boxes around
## the grid; drop one onto a matching box to merge them into the next level.

@onready var _board: MergeBoard = %MergeBoard
@onready var _top_margin: MarginContainer = %TopMargin
@onready var _bottom_margin: MarginContainer = %BottomMargin
@onready var _fx_layer: Control = %FxLayer
@onready var _toasts: ToastStack = %Toasts

var _home_button: Button
var _title_label: Label
var _hint_label: Label
var _spawn_button: Button
var _reset_button: Button
var _last_full_toast_ms: int = -100000


func _ready() -> void:
	UITheme.apply_to(self)
	_build_hud()
	_board.merged.connect(_on_board_merged)
	_board.board_full.connect(_on_board_full)
	Loc.language_changed.connect(_on_language_changed)
	AdManager.banner_height_changed.connect(_on_banner_height_changed)
	get_viewport().size_changed.connect(_layout)
	AdManager.show_banner()
	await get_tree().process_frame
	_layout()


func _exit_tree() -> void:
	if Loc.language_changed.is_connected(_on_language_changed):
		Loc.language_changed.disconnect(_on_language_changed)
	if AdManager.banner_height_changed.is_connected(_on_banner_height_changed):
		AdManager.banner_height_changed.disconnect(_on_banner_height_changed)
	if is_inside_tree() and get_viewport().size_changed.is_connected(_layout):
		get_viewport().size_changed.disconnect(_layout)


func _build_hud() -> void:
	var top_row := HBoxContainer.new()
	top_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_row.add_theme_constant_override("separation", 12)
	_top_margin.add_child(top_row)

	_home_button = UITheme.make_icon_button("home", UITheme.CARD_WHITE, UITheme.CARD_SHADOW, UITheme.TEXT_DARK, 84.0, 36.0)
	_home_button.pressed.connect(_on_home_pressed)
	top_row.add_child(_home_button)

	var title_col := VBoxContainer.new()
	title_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_col.add_theme_constant_override("separation", 2)
	top_row.add_child(title_col)

	_title_label = UITheme.make_label(Loc.t("merge.title"), 56, Color.WHITE, true, 16, UITheme.OUTLINE_DARK)
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_col.add_child(_title_label)

	_hint_label = UITheme.make_label(Loc.t("merge.hint"), 22, UITheme.TEXT_DARK, true)
	_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_col.add_child(_hint_label)

	# Keeps the title centred against the home button.
	var right_spacer := Control.new()
	right_spacer.custom_minimum_size = Vector2(84.0, 0.0)
	right_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_row.add_child(right_spacer)

	var bottom_row := HBoxContainer.new()
	bottom_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom_row.add_theme_constant_override("separation", 14)
	_bottom_margin.add_child(bottom_row)

	_spawn_button = Button.new()
	_spawn_button.custom_minimum_size = Vector2(0.0, 92.0)
	_spawn_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_spawn_button.focus_mode = Control.FOCUS_NONE
	UITheme.style_primary_button(_spawn_button, 30, 36)
	_spawn_button.pressed.connect(_on_spawn_pressed)
	bottom_row.add_child(_spawn_button)

	_reset_button = Button.new()
	_reset_button.custom_minimum_size = Vector2(92.0, 92.0)
	_reset_button.focus_mode = Control.FOCUS_NONE
	UITheme.style_secondary_button(_reset_button, 30, 26)
	UITheme.set_button_icon(_reset_button, "restart", 36.0, UITheme.TEXT_DARK)
	_reset_button.pressed.connect(_on_reset_pressed)
	bottom_row.add_child(_reset_button)

	_refresh_texts()


func _refresh_texts() -> void:
	_home_button.tooltip_text = Loc.t("game.home")
	_reset_button.tooltip_text = Loc.t("game.restart")
	_title_label.text = Loc.t("merge.title")
	_hint_label.text = Loc.t("merge.hint")
	UITheme.set_button_content(_spawn_button, "box", Loc.t("merge.spawn"), 34, Color.WHITE, UITheme.GREEN_SHADOW.darkened(0.2), 34.0)


func _layout() -> void:
	if not is_inside_tree():
		return
	var vp := get_viewport()
	var vp_size := get_viewport_rect().size
	var safe_top := UITheme.get_safe_top(vp)
	var safe_bottom := UITheme.get_safe_bottom(vp)
	var banner_top := AdManager.get_banner_height_in_viewport(vp)
	_top_margin.add_theme_constant_override("margin_top", int(roundf((12.0 if banner_top > 0.0 else 22.0) + safe_top + banner_top)))
	_bottom_margin.add_theme_constant_override("margin_bottom", int(roundf(28.0 + safe_bottom)))

	var top_h := _top_margin.get_combined_minimum_size().y
	var bottom_h := _bottom_margin.get_combined_minimum_size().y
	_toasts.top_margin = top_h + 12.0

	# Whole-number pixel scale that fits the island into the space between the HUD bars.
	var island := _board.get_island_size()
	var avail := Vector2(vp_size.x - 40.0, vp_size.y - top_h - bottom_h - 40.0)
	var s := floorf(minf(avail.x / island.x, avail.y / island.y))
	s = clampf(s, 1.0, 6.0)
	_board.scale = Vector2(s, s)
	var center := Vector2(vp_size.x * 0.5, top_h + (vp_size.y - top_h - bottom_h) * 0.5)
	_board.position = (center - _board.get_island_center() * s).round()


# --- Board events ------------------------------------------------------------------------------

func _on_board_merged(new_level: int, screen_pos: Vector2) -> void:
	var colors := [UITheme.ORANGE, UITheme.BLUE, UITheme.PINK]
	var burst := PixelBurst.new()
	burst.color = colors[clampi(new_level, 0, colors.size() - 1)]
	burst.count = 10 + new_level * 4
	burst.position = screen_pos
	_fx_layer.add_child(burst)
	if new_level >= MergeBoard.MAX_LEVEL:
		_toasts.show_toast(Loc.t("merge.max_toast"), "", PixelIcons.get_icon("star"), UITheme.GOLD, 1.6, true)
		AudioManager.play_toast(true)


func _on_board_full() -> void:
	# Don't stack the same toast when the player keeps tapping Add Box.
	if Time.get_ticks_msec() - _last_full_toast_ms < 2500:
		return
	_last_full_toast_ms = Time.get_ticks_msec()
	_toasts.show_toast(Loc.t("merge.full"), "", PixelIcons.get_icon("box"), UITheme.ORANGE)
	AudioManager.play_toast(false)


# --- Buttons -----------------------------------------------------------------------------------

func _on_spawn_pressed() -> void:
	AudioManager.play_click()
	_board.spawn_item(0)


func _on_reset_pressed() -> void:
	AudioManager.play_click()
	_board.reset()


func _on_home_pressed() -> void:
	AudioManager.play_click()
	SceneManager.goto_scene_with_loading(SceneManager.MENU_SCENE, Loc.t("load.home"))


func _on_banner_height_changed(_height_pixels: int) -> void:
	_layout()


func _on_language_changed(_code: String) -> void:
	_refresh_texts()
	_layout()
