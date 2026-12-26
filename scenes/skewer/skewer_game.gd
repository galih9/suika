extends Control

## Skewer Sizzle: the Grill Stall's mini-game (rules in SkewerPuzzle).
## Grill pots stand in a grid of three columns, each with its serving tray underneath showing the
## next round of skewers. Drag a skewer onto another pot (or tap it, then tap a pot) to move it.
## Three alike in one pot sizzle and get served. Clearing every pot and tray moves on to the next,
## bigger level with a fresh timer; the run ends when time runs out or the grill jams. The run
## pays cash like the other mini-games.
## The first time it's played a short how-to card opens (timer paused); the "?" button opens it
## again any time.
## A forest challenge from Merge Mode (SceneManager.forest_challenge with mode SKEWER) shows its
## target under the timer and settles at the end of the run, like the other mini-games.
## Gimmick skewers (see SkewerPuzzle) wear a round badge on top with their logo and a countdown
## ring. A level that brings in a new gimmick explains it on a card the first time the player
## meets it (timer paused), and later just names it.
## Everything is built in code; the .tscn is only the root node.

const SKEWERS := preload("res://assets/skewer/skewers.png")
const POT := preload("res://assets/skewer/grill_pot.png")
const PLATE := preload("res://assets/skewer/plate.png")
const GIMMICK_ICONS := preload("res://assets/skewer/gimmicks.png")
const GIMMICK_ICON := 11.0  # Source px of one logo in gimmicks.png.
const BADGE := 13.0  # Source px across a badge.
## Countdown ring colour per gimmick (SkewerPuzzle.GIMMICKS order).
const GIMMICK_COLORS: Array[Color] = [Color("#4FB84E"), Color("#F0679A"), Color("#E8503A"), Color("#6E7684"), Color("#F09A1E")]

const COLUMNS := SkewerPuzzle.GRID_COLUMNS
const SIDE_W := 440.0  # The column with the score, timer and hint on a wide screen.
const POT_SIZE := Vector2(72.0, 62.0)  # Source pixels.
const PLATE_SIZE := Vector2(72.0, 22.0)
const SKEWER_SIZE := Vector2(16.0, 56.0)
const POT_SLOTS: Array[Vector2] = [Vector2(10, 4), Vector2(28, 4), Vector2(46, 4)]
const PLATE_GAP := 6.0  # Source px between a pot and its tray.
const CELL_GAP := Vector2(6.0, 8.0)  # Source px between cells.
const PLATE_SKEWER_SCALE := 0.4  # Skewers waiting on a tray, relative to the ones on the grill.
const DRAG_SLOP := 14.0
const BG := Color("#F3E2C6")
const BG_TILE := Color("#EAD5B2")

var puzzle := SkewerPuzzle.new()
var _playing := false
var _over := false

var _px := 3.0  # Screen pixels per source pixel.
var _cell_origin: Array[Vector2] = []  # Top-left of each pot, in board coordinates.
var _board: Control
var _fx: Control
var _pot_nodes: Array[TextureRect] = []
var _skewer_nodes := {}  # Vector2i(pot, slot) -> TextureRect
var _plate_nodes: Array[Control] = []

## The skewer being dragged or picked with a tap: {"pot", "slot", "node", "start", "grab"}.
var _held := {}
var _press_pos := Vector2.ZERO
var _dragging := false

var _score_label: Label
var _level_label: Label
var _timer_back: Panel
var _timer_fill: Panel
var _home_button: Button
var _hint: Label
var _displayed_score := 0.0
var _hud_bottom := 170.0

var _over_layer: Control
var _over_card: PanelContainer
var _over_title: Label
var _over_score: Label
var _over_info: Label
var _again_button: Button
var _over_home_button: Button
var _best_badge: Label

var _help_button: Button
var _music_button: MusicButton
var _leaderboard_button: LeaderboardButton
var _goal_label: Label
## Forest challenge ({"cell", "target", "mode"}), empty for a normal run.
var _challenge := {}
var _challenge_hit := false
var _tutorial_layer: Control
var _tutorial_card: PanelContainer
var _gimmick_layer: Control
var _gimmick_card: PanelContainer
var _gimmick_title: Label
var _gimmick_text: Label
var _gimmick_pic: HBoxContainer
var _gimmick_shown := -1  # The gimmick on the card while it's open.
var _badges := {}  # Vector2i(pot, slot) -> GimmickBadge
var _goo: Control  # The strands between moved sticky skewers and where they'll be pulled back to.


## The round badge on a gimmick skewer: its logo and, for timed gimmicks, a ring that empties as
## the countdown runs out (and blinks in the last moments).
class GimmickBadge extends Control:
	var kind := 0
	var fraction := -1.0
	var px := 3.0
	var ring := Color.WHITE

	const ICONS := preload("res://assets/skewer/gimmicks.png")

	func _draw() -> void:
		var c := size * 0.5
		var r := size.x * 0.5
		draw_circle(c, r, Color("#3A1E16"))
		draw_circle(c, r - px, Color("#FFF6E4"))
		if fraction >= 0.0:
			var col := ring
			if fraction < 0.3 and fmod(float(Time.get_ticks_msec()) / 1000.0, 0.3) < 0.15:
				col = Color("#FFD84A")
			draw_arc(c, r - px * 0.5, -PI * 0.5, -PI * 0.5 + TAU * fraction, 32, col, px * 1.4)
		var icon := 11.0 * px * 0.82
		var src := Rect2(float(kind) * 11.0, 0.0, 11.0, 11.0)
		draw_texture_rect_region(ICONS, Rect2(c - Vector2(icon, icon) * 0.5, Vector2(icon, icon)), src)


func _ready() -> void:
	UITheme.apply_to(self)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if int(SceneManager.forest_challenge.get("mode", -1)) == GameMode.Mode.SKEWER:
		_challenge = SceneManager.forest_challenge.duplicate()
	_build_ui()
	get_viewport().size_changed.connect(_layout)
	AdManager.banner_height_changed.connect(_on_banner_height_changed)
	AdManager.show_banner()
	AudioManager.play_music(GameMode.Mode.SKEWER)
	start_run()


func _exit_tree() -> void:
	AudioManager.stop_music(GameMode.Mode.SKEWER)
	if AdManager.banner_height_changed.is_connected(_on_banner_height_changed):
		AdManager.banner_height_changed.disconnect(_on_banner_height_changed)
	if is_inside_tree() and get_viewport().size_changed.is_connected(_layout):
		get_viewport().size_changed.disconnect(_layout)


func _on_banner_height_changed(_h: int) -> void:
	_layout()


## A fresh run from level 1 (also Play Again).
func start_run(seed_value: int = 0) -> void:
	puzzle = SkewerPuzzle.new()
	_over = false
	_over_layer.visible = false
	_displayed_score = 0.0
	_challenge_hit = false
	_goal_label.visible = not _challenge.is_empty()
	if not _challenge.is_empty():
		_goal_label.text = Loc.t("forest.goal", [UITheme.format_number(int(_challenge["target"]))])
		_goal_label.add_theme_color_override("font_color", UITheme.TEXT_DARK)
	_start_level(1, seed_value)
	_hint.visible = true
	_hint.modulate.a = 1.0
	if not SaveManager.is_skewer_tutorial_seen():
		open_tutorial()


func _start_level(lvl: int, seed_value: int = 0) -> void:
	var keep_score := puzzle.score
	var keep_served := puzzle.served
	puzzle.start_level(lvl, seed_value)
	puzzle.score = keep_score
	puzzle.served = keep_served
	_held = {}
	_playing = true
	_level_label.text = Loc.t("skewer.level", [lvl])
	_build_pots()
	_layout()
	var fresh := SkewerPuzzle.new_gimmick(lvl)
	if fresh >= 0:
		if SaveManager.is_skewer_gimmick_seen(fresh) or is_tutorial_open():
			var key: String = SkewerPuzzle.GIMMICKS[fresh]
			_float_text(Loc.t("skewer.new_named", [Loc.t("skewer.g_" + key)]), get_viewport_rect().size * 0.5, 40, GIMMICK_COLORS[fresh], 0.3, 1.6)
		else:
			open_gimmick_card(fresh)
	# Pots drop in one after another.
	for i in range(_pot_nodes.size()):
		var pot := _pot_nodes[i]
		pot.modulate.a = 0.0
		var tw := pot.create_tween()
		tw.tween_interval(0.04 * float(i))
		tw.tween_property(pot, "modulate:a", 1.0, 0.18)


func _process(delta: float) -> void:
	if _playing and not _over and not is_paused():
		if puzzle.tick(delta):
			_end_run("skewer.time_up")
		else:
			var frozen := Vector2i(int(_held["pot"]), int(_held["slot"])) if not _held.is_empty() else Vector2i(-1, -1)
			var events := puzzle.tick_gimmicks(delta, frozen)
			if not events.is_empty():
				_play_gimmick_events(events)
	_refresh_badges()
	_refresh_timer()
	if absf(_displayed_score - float(puzzle.score)) > 0.5:
		_displayed_score = lerpf(_displayed_score, float(puzzle.score), minf(delta * 10.0, 1.0))
	else:
		_displayed_score = float(puzzle.score)
	_score_label.text = UITheme.format_number(roundi(_displayed_score))
	if not _challenge.is_empty() and not _challenge_hit and puzzle.score >= int(_challenge["target"]):
		_challenge_hit = true
		_goal_label.text = Loc.t("forest.goal_reached")
		_goal_label.add_theme_color_override("font_color", UITheme.GREEN_SHADOW)
		_punch(_goal_label)


# --- Building the screen -----------------------------------------------------------------------

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = BG
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	# A few soft stripes like a wooden table top.
	for i in range(12):
		var stripe := ColorRect.new()
		stripe.color = BG_TILE
		stripe.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stripe.anchor_right = 1.0
		stripe.offset_top = 40.0 + float(i) * 120.0
		stripe.offset_bottom = stripe.offset_top + 6.0
		add_child(stripe)

	_board = Control.new()
	_board.mouse_filter = Control.MOUSE_FILTER_STOP
	_board.gui_input.connect(_on_board_input)
	add_child(_board)
	_fx = Control.new()
	_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fx.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_fx)

	# HUD: home button, level, score, and the timer bar.
	_home_button = UITheme.make_icon_button("home")
	_home_button.pressed.connect(_on_home_pressed)
	add_child(_home_button)
	_help_button = UITheme.make_icon_button("question")
	_help_button.pressed.connect(_on_help_pressed)
	add_child(_help_button)
	_music_button = MusicButton.make_icon()
	add_child(_music_button)
	_leaderboard_button = LeaderboardButton.make_icon(GameMode.Mode.SKEWER)
	add_child(_leaderboard_button)
	_level_label = UITheme.make_label("", 30, UITheme.TEXT_DARK, true)
	_level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(_level_label)
	_score_label = UITheme.make_label("0", 64, Color.WHITE, true, 16, UITheme.OUTLINE_DARK)
	_score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_score_label)
	_timer_back = Panel.new()
	_timer_back.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color("#5A3420"), Color("#3A2216"), 14, 0, 0, 0))
	_timer_back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_timer_back)
	_timer_fill = Panel.new()
	_timer_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_timer_back.add_child(_timer_fill)

	_goal_label = UITheme.make_label("", 26, UITheme.TEXT_DARK, true)
	_goal_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_goal_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_goal_label.visible = false
	add_child(_goal_label)

	_hint = UITheme.make_label(Loc.t("skewer.hint"), 26, UITheme.TEXT_DARK, true)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_hint)

	_build_over_card()
	_build_tutorial()
	_build_gimmick_card()


## The how-to card: three steps, each with a little picture made from the game's own art.
func _build_tutorial() -> void:
	_tutorial_layer = Control.new()
	_tutorial_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tutorial_layer.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_tutorial_layer)
	var dim := ColorRect.new()
	dim.color = Color(0.1, 0.06, 0.04, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tutorial_layer.add_child(dim)
	var center := PopupCenter.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tutorial_layer.add_child(center)
	_tutorial_card = PanelContainer.new()
	_tutorial_card.custom_minimum_size = Vector2(620.0, 0.0)
	_tutorial_card.add_theme_stylebox_override("panel", UITheme.make_card_style(UITheme.CARD_WHITE, UITheme.CARD_SHADOW, 34, 28, 24, 9))
	center.add_child(_tutorial_card)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 18)
	_tutorial_card.add_child(col)
	var title := UITheme.make_label(Loc.t("skewer.tut_title"), 44, Color.WHITE, true, 14, UITheme.ORANGE_SHADOW)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(title)

	# 1. Move: a skewer, an arrow, a grill.
	var move_pic := HBoxContainer.new()
	move_pic.add_child(_pic(_skewer_texture(0), Vector2(32.0, 112.0)))
	move_pic.add_child(_arrow(0.0))
	move_pic.add_child(_pic(POT, Vector2(108.0, 93.0)))
	col.add_child(_tutorial_row(move_pic, Loc.t("skewer.tut_1")))
	# 2. Serve: three alike.
	var serve_pic := HBoxContainer.new()
	serve_pic.add_theme_constant_override("separation", 2)
	for i in range(3):
		serve_pic.add_child(_pic(_skewer_texture(6), Vector2(32.0, 112.0)))
	col.add_child(_tutorial_row(serve_pic, Loc.t("skewer.tut_2")))
	# 3. Trays: the next round comes up.
	var tray_pic := HBoxContainer.new()
	tray_pic.add_child(_pic(PLATE, Vector2(144.0, 44.0)))
	tray_pic.add_child(_arrow(-PI * 0.5))
	col.add_child(_tutorial_row(tray_pic, Loc.t("skewer.tut_3")))

	var ok := Button.new()
	ok.custom_minimum_size = Vector2(0.0, 90.0)
	UITheme.style_primary_button(ok)
	UITheme.set_button_content(ok, "play", Loc.t("skewer.tut_ok"), 32, Color.WHITE, UITheme.GREEN_SHADOW.darkened(0.2), 32.0)
	ok.pressed.connect(close_tutorial)
	col.add_child(ok)
	_tutorial_layer.visible = false


func _tutorial_row(picture: Control, text: String) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	var holder := CenterContainer.new()
	holder.custom_minimum_size = Vector2(200.0, 0.0)
	holder.add_child(picture)
	row.add_child(holder)
	var lbl := UITheme.make_label(text, 26, UITheme.TEXT_DARK, true)
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(lbl)
	return row


func _pic(tex: Texture2D, px_size: Vector2) -> TextureRect:
	var t := TextureRect.new()
	t.texture = tex
	t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = px_size
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return t


## An orange arrow (the play triangle), turned by angle. It sits in a plain holder because
## containers reset their children's rotation.
func _arrow(angle: float) -> Control:
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(36.0, 36.0)
	holder.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var r := PixelIcons.make_rect("play", 36.0, UITheme.ORANGE)
	r.size = Vector2(36.0, 36.0)
	r.pivot_offset = Vector2(18.0, 18.0)
	r.rotation = angle
	holder.add_child(r)
	return holder


func open_tutorial() -> void:
	_drop_back()
	_tutorial_layer.visible = true
	_tutorial_card.pivot_offset = _tutorial_card.size * 0.5
	_tutorial_card.scale = Vector2(0.8, 0.8)
	_tutorial_card.create_tween().tween_property(_tutorial_card, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func close_tutorial() -> void:
	AudioManager.play_click()
	_tutorial_layer.visible = false
	SaveManager.set_skewer_tutorial_seen(true)


func is_tutorial_open() -> bool:
	return _tutorial_layer != null and _tutorial_layer.visible


## The timer (and the gimmick countdowns) wait while a how-to card is open.
func is_paused() -> bool:
	return is_tutorial_open() or is_gimmick_card_open()


## The card that introduces a new gimmick: a skewer wearing its badge, its name and what it does.
func _build_gimmick_card() -> void:
	_gimmick_layer = Control.new()
	_gimmick_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_gimmick_layer.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_gimmick_layer)
	var dim := ColorRect.new()
	dim.color = Color(0.1, 0.06, 0.04, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_gimmick_layer.add_child(dim)
	var center := PopupCenter.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_gimmick_layer.add_child(center)
	_gimmick_card = PanelContainer.new()
	_gimmick_card.custom_minimum_size = Vector2(580.0, 0.0)
	_gimmick_card.add_theme_stylebox_override("panel", UITheme.make_card_style(UITheme.CARD_WHITE, UITheme.CARD_SHADOW, 34, 28, 24, 9))
	center.add_child(_gimmick_card)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 16)
	_gimmick_card.add_child(col)
	var head := UITheme.make_label(Loc.t("skewer.new_gimmick"), 28, UITheme.ORANGE_SHADOW, true)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(head)
	_gimmick_title = UITheme.make_label("", 42, Color.WHITE, true, 14, UITheme.ORANGE_SHADOW)
	_gimmick_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_gimmick_title)
	var pic_holder := CenterContainer.new()
	col.add_child(pic_holder)
	_gimmick_pic = HBoxContainer.new()
	_gimmick_pic.add_theme_constant_override("separation", 10)
	pic_holder.add_child(_gimmick_pic)
	_gimmick_text = UITheme.make_label("", 28, UITheme.TEXT_DARK, true)
	_gimmick_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_gimmick_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_gimmick_text.custom_minimum_size = Vector2(500.0, 0.0)
	col.add_child(_gimmick_text)
	var ok := Button.new()
	ok.custom_minimum_size = Vector2(0.0, 90.0)
	UITheme.style_primary_button(ok)
	UITheme.set_button_content(ok, "play", Loc.t("skewer.tut_ok"), 32, Color.WHITE, UITheme.GREEN_SHADOW.darkened(0.2), 32.0)
	ok.pressed.connect(close_gimmick_card)
	col.add_child(ok)
	_gimmick_layer.visible = false


func open_gimmick_card(kind: int) -> void:
	_drop_back()
	_gimmick_shown = kind
	var key: String = SkewerPuzzle.GIMMICKS[kind]
	_gimmick_title.text = Loc.t("skewer.g_" + key)
	_gimmick_text.text = Loc.t("skewer.g_%s_desc" % key)
	for c in _gimmick_pic.get_children():
		c.queue_free()
	for food in [2, 4]:
		var holder := Control.new()
		holder.custom_minimum_size = Vector2(16.0, 62.0) * 3.0
		var sk := _make_skewer(food, 3.0)
		sk.position = Vector2(0.0, 6.0 * 3.0)
		holder.add_child(sk)
		var badge := _make_badge(kind, 3.0)
		badge.fraction = 0.7 if kind != SkewerPuzzle.HEAVY else -1.0
		sk.add_child(badge)
		_gimmick_pic.add_child(holder)
	_gimmick_layer.visible = true
	_gimmick_card.pivot_offset = _gimmick_card.size * 0.5
	_gimmick_card.scale = Vector2(0.8, 0.8)
	_gimmick_card.create_tween().tween_property(_gimmick_card, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func close_gimmick_card() -> void:
	AudioManager.play_click()
	_gimmick_layer.visible = false
	if _gimmick_shown >= 0:
		SaveManager.mark_skewer_gimmick_seen(_gimmick_shown)
	_gimmick_shown = -1


func is_gimmick_card_open() -> bool:
	return _gimmick_layer != null and _gimmick_layer.visible


func _on_help_pressed() -> void:
	AudioManager.play_click()
	if not _over:
		open_tutorial()


func _build_over_card() -> void:
	_over_layer = Control.new()
	_over_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_over_layer.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_over_layer)
	var dim := ColorRect.new()
	dim.color = Color(0.1, 0.06, 0.04, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_over_layer.add_child(dim)
	var center := PopupCenter.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_over_layer.add_child(center)
	_over_card = PanelContainer.new()
	_over_card.custom_minimum_size = Vector2(560.0, 0.0)
	_over_card.add_theme_stylebox_override("panel", UITheme.make_card_style(UITheme.CARD_WHITE, UITheme.CARD_SHADOW, 36, 30, 26, 9))
	center.add_child(_over_card)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 14)
	_over_card.add_child(col)
	_over_title = UITheme.make_label("", 48, Color.WHITE, true, 16, UITheme.ORANGE_SHADOW)
	_over_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_over_title)
	_best_badge = UITheme.make_label(Loc.t("game.record"), 26, UITheme.GOLD_SHADOW, true)
	_best_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_best_badge)
	_over_score = UITheme.make_label("0", 72, UITheme.TEXT_DARK, true)
	_over_score.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_over_score)
	_over_info = UITheme.make_label("", 26, UITheme.TEXT_MUTED, true)
	_over_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_over_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(_over_info)
	_again_button = Button.new()
	_again_button.custom_minimum_size = Vector2(0.0, 92.0)
	UITheme.style_primary_button(_again_button)
	UITheme.set_button_content(_again_button, "restart", Loc.t("game.restart"), 32, Color.WHITE, UITheme.GREEN_SHADOW.darkened(0.2), 32.0)
	_again_button.pressed.connect(_on_again_pressed)
	col.add_child(_again_button)
	_over_home_button = Button.new()
	_over_home_button.custom_minimum_size = Vector2(0.0, 80.0)
	UITheme.style_secondary_button(_over_home_button)
	UITheme.set_button_content(_over_home_button, "home", Loc.t("game.home"), 28, UITheme.TEXT_DARK, Color(0, 0, 0, 0), 30.0)
	_over_home_button.pressed.connect(_on_home_pressed)
	col.add_child(LeaderboardButton.row_with(_over_home_button, GameMode.Mode.SKEWER))
	_over_layer.visible = false


## (Re)creates the pot and tray nodes for the current level, then draws the skewers.
func _build_pots() -> void:
	for c in _board.get_children():
		c.queue_free()
	_pot_nodes.clear()
	_plate_nodes.clear()
	_skewer_nodes.clear()
	_goo = Control.new()
	_goo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_goo.z_index = 5
	_goo.draw.connect(_paint_goo)
	_board.add_child(_goo)
	for p in range(puzzle.pots.size()):
		var plate := Control.new()
		plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_board.add_child(plate)
		_plate_nodes.append(plate)
		var pot := TextureRect.new()
		pot.texture = POT
		pot.stretch_mode = TextureRect.STRETCH_SCALE
		pot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pot.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_board.add_child(pot)
		_pot_nodes.append(pot)


func _layout() -> void:
	if not is_inside_tree() or _board == null:
		return
	var vp := get_viewport()
	var size_vp := get_viewport_rect().size
	var top := UITheme.get_safe_top(vp) + AdManager.get_banner_height_in_viewport(vp) + 20.0
	var bottom := UITheme.get_safe_bottom(vp) + 20.0
	_home_button.position = Vector2(24.0, top)
	_help_button.position = Vector2(116.0, top)
	_music_button.position = Vector2(208.0, top)
	var wide := WideLayout.is_wide(vp)
	_level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if wide else HORIZONTAL_ALIGNMENT_RIGHT
	# In the middle of the screen, unless that would put a long score under the buttons.
	var score_x := maxf(size_vp.x * 0.5, 422.0)
	_leaderboard_button.place(top, size_vp.x if wide else 0.0)
	var bars_x := 116.0  # Beside the leaderboard button.
	_level_label.position = Vector2(size_vp.x - 224.0, top + 16.0)
	_level_label.size = Vector2(200.0, 40.0)
	_score_label.position = Vector2(score_x - 160.0, top - 6.0)
	_score_label.size = Vector2(320.0, 80.0)
	_timer_back.position = Vector2(bars_x, top + 100.0)
	_timer_back.size = Vector2(size_vp.x - bars_x - 40.0, 28.0)
	_goal_label.position = Vector2(bars_x, top + 136.0)
	_goal_label.size = Vector2(size_vp.x - bars_x - 40.0, 36.0)
	_hud_bottom = top + 186.0
	_hint.position = Vector2(40.0, size_vp.y - bottom - 90.0)
	_hint.size = Vector2(size_vp.x - 80.0, 80.0)
	if wide:
		_score_label.position = Vector2(24.0, top + 110.0)
		_score_label.size = Vector2(SIDE_W, 80.0)
		_level_label.position = Vector2(24.0, top + 200.0)
		_level_label.size = Vector2(SIDE_W, 40.0)
		_timer_back.position = Vector2(24.0, top + 262.0)
		_timer_back.size.x = SIDE_W
		_goal_label.position = Vector2(24.0, top + 304.0)
		_goal_label.size = Vector2(SIDE_W, 36.0)
		_hud_bottom = top
		_hint.position = Vector2(24.0, top + 370.0)
		_hint.size = Vector2(SIDE_W, 120.0)

	# Fit the grid: COLUMNS pots across, as many rows as needed, at a whole-pixel scale when it fits.
	var count := puzzle.pots.size()
	var rows := int(ceil(float(count) / float(COLUMNS)))
	var cell := Vector2(POT_SIZE.x, POT_SIZE.y + PLATE_GAP + PLATE_SIZE.y)
	var grid := Vector2(cell.x * COLUMNS + CELL_GAP.x * (COLUMNS - 1), cell.y * rows + CELL_GAP.y * maxi(rows - 1, 0))
	var side := SIDE_W + 48.0 if wide else 0.0
	var avail := Vector2(size_vp.x - side - 32.0, size_vp.y - _hud_bottom - bottom - (0.0 if wide else 100.0))
	_px = minf(avail.x / grid.x, avail.y / grid.y)
	if _px >= 2.0:
		_px = floorf(_px)
	_board.size = grid * _px
	# In the middle of the screen, or as near to it as the column on the left lets it.
	_board.position = Vector2(maxf((size_vp.x - _board.size.x) * 0.5, side), _hud_bottom + maxf((avail.y - _board.size.y) * 0.5, 0.0))
	_cell_origin.clear()
	for p in range(count):
		var r := p / COLUMNS
		var c := p % COLUMNS
		# Rows fill from the left, so the pot below another is always COLUMNS further on (shy
		# skewers drop into it).
		_cell_origin.append(Vector2(float(c) * (cell.x + CELL_GAP.x), float(r) * (cell.y + CELL_GAP.y)) * _px)
	for p in range(_pot_nodes.size()):
		_pot_nodes[p].position = _cell_origin[p]
		_pot_nodes[p].size = POT_SIZE * _px
	_refresh_skewers()


func _skewer_texture(food: int) -> AtlasTexture:
	var at := AtlasTexture.new()
	at.atlas = SKEWERS
	at.region = Rect2(float(food) * SKEWER_SIZE.x, 0.0, SKEWER_SIZE.x, SKEWER_SIZE.y)
	return at


func _make_skewer(food: int, scale_px: float) -> TextureRect:
	var t := TextureRect.new()
	t.texture = _skewer_texture(food)
	t.stretch_mode = TextureRect.STRETCH_SCALE
	t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.size = SKEWER_SIZE * scale_px
	t.pivot_offset = t.size * 0.5
	return t


func slot_position(pot: int, slot: int) -> Vector2:
	return _cell_origin[pot] + POT_SLOTS[slot] * _px


## Redraws every skewer on the grill and the trays from the puzzle state.
func _refresh_skewers() -> void:
	# A skewer the player is holding stays in their hand if it's still there (a gimmick elsewhere
	# can redraw the grill mid-drag); otherwise it's put down.
	var keep: TextureRect = null
	var keep_at := Vector2i(-1, -1)
	if not _held.is_empty() and is_instance_valid(_held["node"]):
		keep_at = Vector2i(int(_held["pot"]), int(_held["slot"]))
		if puzzle.food_at(keep_at.x, keep_at.y) == int(_held.get("food", -2)):
			keep = _held["node"]
	if keep == null:
		_held = {}
		_dragging = false
	for at in _skewer_nodes:
		if _skewer_nodes[at] != keep:
			(_skewer_nodes[at] as Node).queue_free()
	_skewer_nodes.clear()
	_badges.clear()
	for p in range(puzzle.pots.size()):
		for s in range(SkewerPuzzle.POT_SLOTS):
			var food := puzzle.food_at(p, s)
			if food == SkewerPuzzle.EMPTY:
				continue
			var node: TextureRect = keep
			if Vector2i(p, s) != keep_at or keep == null:
				node = _make_skewer(food, _px)
				node.position = slot_position(p, s)
				_board.add_child(node)
			else:
				for c in node.get_children():
					c.queue_free()
			_skewer_nodes[Vector2i(p, s)] = node
			var kind := puzzle.gimmick_at(p, s)
			if kind >= 0:
				var badge := _make_badge(kind, _px)
				node.add_child(badge)
				_badges[Vector2i(p, s)] = badge
		_refresh_plate(p)
	_refresh_badges()


## A badge for a skewer drawn at `scale_px` screen px per source px, sat on its top end.
func _make_badge(kind: int, scale_px: float) -> GimmickBadge:
	# Never smaller than this, so the logo still reads on a crowded grill.
	var bp := maxf(scale_px, 2.6)
	var b := GimmickBadge.new()
	b.kind = kind
	b.px = bp
	b.ring = GIMMICK_COLORS[kind]
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.size = Vector2(BADGE, BADGE) * bp
	b.position = Vector2(SKEWER_SIZE.x * scale_px - b.size.x, -10.0 * bp) * 0.5
	return b


func _refresh_badges() -> void:
	for at in _badges:
		var b: GimmickBadge = _badges[at]
		if is_instance_valid(b):
			b.fraction = puzzle.gimmick_fraction(at.x, at.y)
			b.queue_redraw()
	if is_instance_valid(_goo):
		_goo.queue_redraw()


## A strand of goo from every moved sticky skewer to the slot it will be pulled back to, while that slot
## is free. It gets thinner as it's about to snap back.
func _paint_goo() -> void:
	for at: Vector2i in _badges:
		var home := puzzle.sticky_home(at.x, at.y)
		var node: TextureRect = _skewer_nodes.get(at)
		if home == SkewerPuzzle.NOWHERE or home == at or node == null or puzzle.food_at(home.x, home.y) != SkewerPuzzle.EMPTY:
			continue
		var left := puzzle.gimmick_fraction(at.x, at.y)
		var foot := Vector2(SKEWER_SIZE.x * 0.5, SKEWER_SIZE.y * 0.6) * _px
		var from := slot_position(home.x, home.y) + foot
		var to := node.position + foot
		var middle := (from + to) * 0.5 + Vector2(sin(float(Time.get_ticks_msec()) / 180.0) * 1.5, 10.0 * left + 2.0) * _px
		var steps := maxi(ceili(from.distance_to(to) / (1.5 * _px)), 6)
		for pass_i in range(2):
			for i in range(steps + 1):
				var k := float(i) / float(steps)
				var spot := from.lerp(middle, k).lerp(middle.lerp(to, k), k)
				# Thick at both ends, thin in the middle.
				var wide := (1.5 + 3.0 * absf(k - 0.5) * 2.0 * (0.4 + 0.6 * left)) * _px
				if pass_i == 0:
					wide += 1.5 * _px
				var box := Rect2(((spot - Vector2(wide, wide) * 0.5) / _px).round() * _px, Vector2(wide, wide))
				_goo.draw_rect(box, Color("#8A4A12") if pass_i == 0 else Color("#FFC23C"))
		# A puddle marks the slot.
		_goo.draw_rect(Rect2(from - Vector2(5.0, 1.0) * _px, Vector2(10.0, 4.0) * _px), Color("#FFC23C"))


## A tray: the plate art, the next round of skewers standing small on it, and how many more
## rounds wait under that one.
func _refresh_plate(p: int) -> void:
	var holder := _plate_nodes[p]
	for c in holder.get_children():
		c.queue_free()
	holder.position = _cell_origin[p] + Vector2(0.0, (POT_SIZE.y + PLATE_GAP) * _px)
	holder.size = PLATE_SIZE * _px
	var plate := TextureRect.new()
	plate.texture = PLATE
	plate.stretch_mode = TextureRect.STRETCH_SCALE
	plate.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.size = PLATE_SIZE * _px
	holder.add_child(plate)
	var rounds: Array = puzzle.plates[p]
	if rounds.is_empty():
		return
	var next: Array = rounds[0]
	var small := _px * PLATE_SKEWER_SCALE
	for i in range(next.size()):
		var food := int(next[i])
		if food == SkewerPuzzle.EMPTY:
			continue
		var node := _make_skewer(food, small)
		var cx := (POT_SLOTS[i].x + SKEWER_SIZE.x * 0.5) * _px
		node.position = Vector2(cx - node.size.x * 0.5, PLATE_SIZE.y * _px - 5.0 * _px - node.size.y)
		holder.add_child(node)
	if rounds.size() > 1:
		var more := UITheme.make_label("+%d" % (rounds.size() - 1), 24, Color.WHITE, true, 8, Color("#5A3420"))
		more.position = Vector2(PLATE_SIZE.x * _px - 58.0, PLATE_SIZE.y * _px - 44.0)
		holder.add_child(more)


func _refresh_timer() -> void:
	if _timer_back == null:
		return
	var frac := clampf(puzzle.time_left / maxf(puzzle.time_total, 0.01), 0.0, 1.0)
	var inner := _timer_back.size - Vector2(8.0, 8.0)
	_timer_fill.position = Vector2(4.0, 4.0)
	_timer_fill.size = Vector2(maxf(inner.x * frac, 0.0), inner.y)
	var low := puzzle.time_left < 10.0
	var col := UITheme.PINK if low else (UITheme.ORANGE if frac < 0.5 else UITheme.GOLD)
	if low and fmod(puzzle.time_left, 0.5) < 0.25:
		col = col.lightened(0.3)
	_timer_fill.add_theme_stylebox_override("panel", UITheme.make_panel_style(col, col, 10, 0, 0, 0))


# --- Input -------------------------------------------------------------------------------------

## Pot under a board point (its tray counts too), or -1.
func pot_at(point: Vector2) -> int:
	for p in range(_cell_origin.size()):
		var r := Rect2(_cell_origin[p], Vector2(POT_SIZE.x, POT_SIZE.y + PLATE_GAP + PLATE_SIZE.y) * _px).grow(CELL_GAP.x * _px * 0.5)
		if r.has_point(point):
			return p
	return -1


## Slot of the skewer under a board point in that pot, or -1.
func slot_at(pot: int, point: Vector2) -> int:
	for s in range(SkewerPuzzle.POT_SLOTS):
		if Rect2(slot_position(pot, s), SKEWER_SIZE * _px).grow(_px).has_point(point):
			return s
	return -1


func _on_board_input(event: InputEvent) -> void:
	if not _playing or _over or is_paused():
		return
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var e := event as InputEventMouseButton
		if e.pressed:
			_press(e.position)
		else:
			_release(e.position)
	elif event is InputEventMouseMotion and not _held.is_empty() and _dragging_allowed():
		var m := event as InputEventMouseMotion
		if not _dragging and m.position.distance_to(_press_pos) > DRAG_SLOP:
			_dragging = true
		if _dragging:
			var node: TextureRect = _held["node"]
			node.position = m.position - (_held["grab"] as Vector2)
			_highlight(pot_at(m.position))


func _dragging_allowed() -> bool:
	return Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or _dragging


func _press(point: Vector2) -> void:
	_press_pos = point
	_dragging = false
	var pot := pot_at(point)
	if not _held.is_empty():
		# Something is already lifted (tap mode): tapping another pot sends it there.
		if pot >= 0 and pot != int(_held["pot"]):
			var other_slot := slot_at(pot, point)
			if other_slot >= 0 and puzzle.food_at(pot, other_slot) != SkewerPuzzle.EMPTY and puzzle.free_slot(pot) < 0:
				_drop_back()
				_pick(pot, other_slot, point)
				return
			try_move(int(_held["pot"]), int(_held["slot"]), pot, -1)
			return
		var same := int(_held["pot"]) == pot and slot_at(pot, point) == int(_held["slot"])
		_drop_back()
		if same:
			return
	if pot < 0:
		return
	var slot := slot_at(pot, point)
	if slot >= 0 and puzzle.food_at(pot, slot) != SkewerPuzzle.EMPTY:
		_pick(pot, slot, point)


func _release(point: Vector2) -> void:
	if _held.is_empty():
		return
	if not _dragging:
		return  # A tap: keep it lifted until the player taps a pot.
	_dragging = false
	_highlight(-1)
	var pot := pot_at(point)
	if pot >= 0 and pot != int(_held["pot"]):
		# Dropped over a free slot: land there, else in the pot's first free slot.
		var slot := -1
		for s in range(SkewerPuzzle.POT_SLOTS):
			if Rect2(slot_position(pot, s), SKEWER_SIZE * _px).has_point(point) and puzzle.food_at(pot, s) == SkewerPuzzle.EMPTY:
				slot = s
		try_move(int(_held["pot"]), int(_held["slot"]), pot, slot)
	else:
		_drop_back()


func _pick(pot: int, slot: int, point: Vector2) -> void:
	var node: TextureRect = _skewer_nodes.get(Vector2i(pot, slot))
	if node == null:
		return
	if puzzle.gimmick_at(pot, slot) == SkewerPuzzle.HEAVY:
		# Too heavy to lift: it only budges a little.
		AudioManager.play_concrete_crush()
		_shake_node(node)
		_hint_fade()
		return
	_held = {"pot": pot, "slot": slot, "node": node, "grab": point - node.position, "food": puzzle.food_at(pot, slot)}
	node.z_index = 10
	node.create_tween().tween_property(node, "scale", Vector2(1.08, 1.08), 0.08)
	node.position = slot_position(pot, slot) - Vector2(0.0, 6.0 * _px)
	_held["grab"] = point - node.position
	AudioManager.play_pop(1.2)
	_hint_fade()


func _drop_back() -> void:
	if _held.is_empty():
		return
	var held: Variant = _held["node"]
	if is_instance_valid(held):
		var node := held as TextureRect
		node.z_index = 0
		var tw := node.create_tween().set_parallel(true)
		tw.tween_property(node, "position", slot_position(int(_held["pot"]), int(_held["slot"])), 0.12)
		tw.tween_property(node, "scale", Vector2.ONE, 0.12)
	_held = {}
	_highlight(-1)


func _highlight(pot: int) -> void:
	for p in range(_pot_nodes.size()):
		var lit := p == pot and not _held.is_empty() and p != int(_held["pot"]) and puzzle.free_slot(p) >= 0
		_pot_nodes[p].modulate = Color(1.18, 1.12, 1.0) if lit else Color.WHITE


func _hint_fade() -> void:
	if _hint.visible and _hint.modulate.a >= 1.0:
		var tw := _hint.create_tween()
		tw.tween_interval(1.5)
		tw.tween_property(_hint, "modulate:a", 0.0, 0.5)
		tw.tween_callback(func() -> void: _hint.visible = false)


## Moves a skewer (from a drag, a tap or a test) and plays the result. Returns the puzzle's report.
func try_move(from_pot: int, from_slot: int, to_pot: int, to_slot: int) -> Dictionary:
	var held_node: TextureRect = null
	if not _held.is_empty() and is_instance_valid(_held["node"]):
		held_node = _held["node"]
	var res := puzzle.move(from_pot, from_slot, to_pot, to_slot)
	if not bool(res["ok"]):
		_drop_back()
		AudioManager.play_pop(0.7)
		if to_pot >= 0 and to_pot < _pot_nodes.size():
			_shake_node(_pot_nodes[to_pot])
		return res
	_held = {}
	_highlight(-1)
	var landed_at := slot_position(to_pot, int(res["slot"]))
	var from_at := held_node.position if held_node != null else slot_position(from_pot, from_slot)
	if puzzle.gimmick_at(to_pot, int(res["slot"])) == SkewerPuzzle.STICKY and (res["served"] as Array).is_empty():
		AudioManager.play_sticky()
	else:
		AudioManager.play_drop()
	var served: Array = res["served"]
	for i in range(served.size()):
		_serve_effect(int(served[i]), int(res["foods"][i]), int(res["points"]) if i == 0 else 0)
	_refresh_skewers()
	# Slide the moved skewer in from where it was dropped.
	if served.is_empty():
		var node: TextureRect = _skewer_nodes.get(Vector2i(to_pot, int(res["slot"])))
		if node != null:
			node.position = from_at
			node.create_tween().tween_property(node, "position", landed_at, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	for p in res["refilled"]:
		_refill_effect(int(p))
	_lightened_effect(res)
	_check_board()
	return res


## A heavy skewer whose partners ran out (say, served elsewhere) turns light, so the level can
## still be won: say so over its pot.
func _lightened_effect(report: Dictionary) -> void:
	for at in report.get("lightened", []):
		var pot := int((at as Vector2i).x)
		var mid := _board.position + _cell_origin[pot] + POT_SIZE * _px * 0.5
		_float_text(Loc.t("skewer.lighter"), mid, 34, UITheme.GREEN, 0.2, 1.2)


## After any change: the level is cleared, or the grill is jammed.
func _check_board() -> void:
	if not _playing or _over:
		return
	if puzzle.is_cleared():
		_level_cleared()
	elif puzzle.is_stuck():
		_end_run("skewer.stuck")


## Gimmicks went off: redraw the grill, then send each moved skewer on its way from where it was
## (a hop for jumping skewers, a drop for shy ones, a blast for bombs), and play any serve.
func _play_gimmick_events(events: Array) -> void:
	var origin := _board.position
	for ev in events:
		var kind: String = ev["type"]
		var pot := int(ev["pot"])
		var pot_mid := origin + _cell_origin[pot] + POT_SIZE * _px * 0.5
		if kind == "bomb":
			var burst := PixelBurst.new()
			burst.color = UITheme.DANGER_RED
			burst.count = 26
			burst.position = pot_mid
			_fx.add_child(burst)
			_shake_node(_pot_nodes[pot])
			AudioManager.play_bomb_explode()
			_float_text(Loc.t("skewer.boom"), pot_mid, 40, UITheme.DANGER_RED)
		elif kind == "jump":
			AudioManager.play_charged_bounce()
		elif kind == "shy":
			AudioManager.play_whoosh()
		elif kind == "sticky":
			AudioManager.play_sticky()
			var drops := PixelBurst.new()
			drops.color = GIMMICK_COLORS[SkewerPuzzle.STICKY]
			drops.count = 12
			drops.position = origin + slot_position(ev["moves"][0][0].x, ev["moves"][0][0].y) + SKEWER_SIZE * _px * 0.5
			_fx.add_child(drops)
	_refresh_skewers()
	for ev in events:
		var kind: String = ev["type"]
		for mv in ev["moves"]:
			var from: Vector2i = mv[0]
			var to: Vector2i = mv[1]
			var node: TextureRect = _skewer_nodes.get(to)
			if node == null:
				continue  # Served on landing.
			var end := node.position
			node.position = slot_position(from.x, from.y)
			var tw := node.create_tween()
			match kind:
				"jump":
					var top := Vector2((node.position.x + end.x) * 0.5, minf(node.position.y, end.y) - 30.0 * _px)
					tw.tween_property(node, "position", top, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
					tw.tween_property(node, "position", end, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
				"shy":
					node.modulate.a = 0.4
					tw.set_parallel(true)
					tw.tween_property(node, "position", end, 0.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
					tw.tween_property(node, "modulate:a", 1.0, 0.35)
				"sticky":
					# Stretches away first, then snaps back like a rubber band.
					node.z_index = 6
					tw.tween_property(node, "position", node.position + (node.position - end).normalized() * 8.0 * _px, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
					tw.tween_property(node, "position", end, 0.45).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
					tw.tween_callback(func() -> void: node.z_index = 0)
				_:
					node.rotation = randf_range(-0.6, 0.6)
					tw.set_parallel(true)
					tw.tween_property(node, "position", end, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
					tw.tween_property(node, "rotation", 0.0, 0.4)
		var served: Array = ev["served"]
		for i in range(served.size()):
			_serve_effect(int(served[i]), int(ev["foods"][i]), int(ev["points"]) if i == 0 else 0)
		for p in ev["refilled"]:
			_refill_effect(int(p))
		_lightened_effect(ev)
	_check_board()


## Three skewers lift off the pot, flash and fly up, with sparkles and the points.
func _serve_effect(pot: int, food: int, points: int) -> void:
	var origin := _board.position
	for s in range(SkewerPuzzle.POT_SLOTS):
		var ghost := _make_skewer(food, _px)
		ghost.position = origin + slot_position(pot, s)
		_fx.add_child(ghost)
		var tw := ghost.create_tween().set_parallel(true)
		tw.tween_property(ghost, "modulate", Color(1.6, 1.4, 1.0), 0.1)
		tw.tween_property(ghost, "position:y", ghost.position.y - 70.0, 0.45).set_delay(0.08 * float(s)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		tw.tween_property(ghost, "modulate:a", 0.0, 0.3).set_delay(0.2 + 0.08 * float(s))
		tw.chain().tween_callback(ghost.queue_free)
	var mid := origin + _cell_origin[pot] + POT_SIZE * _px * 0.5
	var burst := PixelBurst.new()
	burst.color = UITheme.GOLD
	burst.count = 14 + puzzle.combo * 3
	burst.position = mid
	_fx.add_child(burst)
	if points > 0:
		_float_text("+%d" % points, mid - Vector2(0.0, 40.0), 44, UITheme.GOLD)
	if puzzle.combo >= 2:
		_float_text(Loc.t("skewer.combo", [puzzle.combo]), mid + Vector2(0.0, 10.0), 32, UITheme.PINK, 0.1)
	AudioManager.play_merge(clampi(puzzle.combo + 2, 0, 10))
	_punch(_score_label)


## The next round hops up from the tray into the pot.
func _refill_effect(pot: int) -> void:
	for s in range(SkewerPuzzle.POT_SLOTS):
		var node: TextureRect = _skewer_nodes.get(Vector2i(pot, s))
		if node == null:
			continue
		var to := node.position
		node.position = to + Vector2(0.0, 40.0 * _px)
		node.scale = Vector2(0.5, 0.5)
		var tw := node.create_tween().set_parallel(true)
		tw.tween_property(node, "position", to, 0.3).set_delay(0.05 * float(s)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(node, "scale", Vector2.ONE, 0.3).set_delay(0.05 * float(s))


func _level_cleared() -> void:
	_playing = false
	AudioManager.play_unlock()
	var center := get_viewport_rect().size * 0.5
	_float_text(Loc.t("skewer.cleared"), center - Vector2(0.0, 60.0), 56, UITheme.GREEN, 0.0, 1.4)
	_float_text(Loc.t("skewer.time_bonus", [int(ceil(puzzle.time_left)) * SkewerPuzzle.TIME_BONUS_PER_SECOND]), center + Vector2(0.0, 10.0), 32, UITheme.GOLD, 0.2, 1.4)
	var burst := PixelBurst.new()
	burst.color = UITheme.GREEN
	burst.count = 30
	burst.position = center
	_fx.add_child(burst)
	await get_tree().create_timer(1.6).timeout
	if not _over and is_inside_tree():
		_start_level(puzzle.level + 1)


## The run is over (time up or jammed): pay out and show the summary card.
func _end_run(title_key: String) -> void:
	if _over:
		return
	_over = true
	_playing = false
	_drop_back()
	AudioManager.play_game_over()
	var score := puzzle.score
	SaveManager.record_run(0)
	var cash := Economy.award_run(score, GameMode.Mode.SKEWER)
	var best := SaveManager.try_update_high_score(score, GameMode.Mode.SKEWER)
	var lines: Array[String] = [
		Loc.t("skewer.served_count", [puzzle.served]),
		Loc.t("skewer.reached", [puzzle.level]),
		Loc.t("game.cash_earned", [UITheme.format_number(cash)]),
	]
	var challenge_line := _resolve_challenge(score)
	if not challenge_line.is_empty():
		lines.append(challenge_line)
	DailyMissions.record_run(GameMode.Mode.SKEWER, score)
	for text in DailyMissions.take_completed():
		lines.append(Loc.t("missions.done_line", [text]))
	_over_title.text = Loc.t(title_key)
	_best_badge.visible = best
	_best_badge.text = Loc.t("game.record") if best else ""
	_over_score.text = UITheme.format_number(score)
	_over_info.text = "\n".join(lines) + "\n" + Loc.t("game.final_best", [UITheme.format_number(SaveManager.get_high_score(GameMode.Mode.SKEWER))])
	_over_layer.visible = true
	_over_card.pivot_offset = _over_card.size * 0.5
	_over_card.scale = Vector2(0.7, 0.7)
	_over_card.create_tween().tween_property(_over_card, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Settles a forest challenge at the end of the run: a win clears the forest and pays the bonus.
## Returns the summary line ("" for a normal run).
func _resolve_challenge(final_score: int) -> String:
	if _challenge.is_empty():
		return ""
	var target := int(_challenge["target"])
	var bonus := MergeBoard.resolve_forest_challenge(_challenge["cell"], target, final_score)
	var won := final_score >= target
	SceneManager.forest_challenge = {}
	SceneManager.forest_result = {"won": won, "bonus": bonus}
	_challenge = {}
	if won:
		return Loc.t("forest.result_won", [UITheme.format_number(bonus)])
	return Loc.t("forest.result_lost", [UITheme.format_number(target)])


func is_over() -> bool:
	return _over


# --- Small effects -----------------------------------------------------------------------------

func _float_text(text: String, pos: Vector2, font_size: int, color: Color, delay: float = 0.0, life: float = 0.8) -> void:
	var lbl := UITheme.make_label(text, font_size, color, true, 12, UITheme.OUTLINE_DARK)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.size = Vector2(600.0, font_size * 1.5)
	lbl.position = pos - Vector2(300.0, font_size * 0.75)
	lbl.modulate.a = 0.0
	_fx.add_child(lbl)
	var tw := lbl.create_tween()
	tw.tween_interval(delay)
	tw.tween_property(lbl, "modulate:a", 1.0, 0.1)
	tw.parallel().tween_property(lbl, "position:y", lbl.position.y - 50.0, life).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.25)
	tw.tween_callback(lbl.queue_free)


func _punch(node: Control) -> void:
	node.pivot_offset = node.size * 0.5
	var tw := node.create_tween()
	tw.tween_property(node, "scale", Vector2(1.15, 1.15), 0.08)
	tw.tween_property(node, "scale", Vector2.ONE, 0.15)


func _shake_node(node: Control) -> void:
	var at := node.position
	var tw := node.create_tween()
	for i in range(4):
		tw.tween_property(node, "position:x", at.x + (6.0 if i % 2 == 0 else -6.0), 0.04)
	tw.tween_property(node, "position:x", at.x, 0.04)


# --- Buttons -----------------------------------------------------------------------------------

func _on_again_pressed() -> void:
	AudioManager.play_click()
	start_run()


func _on_home_pressed() -> void:
	AudioManager.play_click()
	SceneManager.forest_challenge = {}
	SceneManager.selected_mode = GameMode.Mode.MERGE
	SceneManager.goto_scene_with_loading(SceneManager.HOME_SCENE, Loc.t("load.home"))
