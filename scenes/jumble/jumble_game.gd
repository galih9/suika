extends Control

## Juice Jumble: the Fruit Shop's match-3 game (rules in JumbleBoard).
## Swap two neighbouring fruits (drag one onto the other, or tap one then the other) to line up 3
## or more alike. Most squeezes splash juice in from the screen edges (EdgeSplatter, like the
## other mini-games), bigger on cascades and Blender blasts. Every tile starts dry (golden straw);
## squeezing fruit soaks the tiles it sat on in its juice. Soak the whole board before the timer
## runs out to clear the level; boards grow from 4x4 to 9x9. The run ends when time is up and pays
## cash like the other mini-games.
## The first time it's played a short how-to card opens (timer paused); the "?" button opens it
## again any time.
## A forest challenge from Merge Mode (SceneManager.forest_challenge with mode JUMBLE) shows its
## target under the goal bar and settles at the end of the run, like the other mini-games.
## Everything is built in code; the .tscn is only the root node.

const TILES := preload("res://assets/match3/fruits.png")
const TILE := 24.0  # Source px per tile.
const BOARD_PAD := 4.0  # Source px of tray around the tiles.
const DRAG_SLOP := 18.0
const HINT_AFTER := 6.0  # Seconds without a move before a possible move wiggles.
## Chance that a squeeze splashes juice in from the screen edges (Blender blasts always do).
const SPLASH_CHANCE := 0.8
const BG := Color("#FFF1DC")
const BG_STRIPE := Color("#FFE4C2")
const TRAY := Color("#8A5A36")
const TRAY_DARK := Color("#5A3420")
## Dry tiles (not squeezed yet): fresh golden straw.
const DRY_A := Color("#F6D98E")
const DRY_B := Color("#EDCB78")
const DRY_LIGHT := Color("#FFF0C2")
## Wet tiles: dark damp wood with a juice stain on top.
const WET_A := Color("#8E5C3A")
const WET_B := Color("#845335")
const MAX_PX := 5.0  # Small boards don't blow up past this scale...
const WIDE_MAX_PX := 7.0  # ...or this one on a wide screen.
const SIDE_W := 440.0  # The column with the score, bars and hint on a wide screen.
## Juice colour of each fruit kind (index = Fruit Drop level), for splashes.
const JUICE: Array[Color] = [
	Color("#4C6EDC"), Color("#E02838"), Color("#F23A52"), Color("#8E4CCC"), Color("#8CC63F"),
	Color("#7CCB36"), Color("#F7A229"), Color("#F2601C"), Color("#DE2E3C"), Color("#E6D348"),
	Color("#F7A6A2"), Color("#E2388A"), Color("#F5BE26"), Color("#A8DC84"), Color("#E8423F"),
]

var puzzle := JumbleBoard.new()
var _playing := false
var _over := false
var _busy := false  # A swap is playing out: input waits.

var _px := 4.0  # Screen pixels per source pixel.
var _board: Control
var _cells_layer: Control
var _splatter: EdgeSplatter
var _tiles_layer: Control
var _fx: Control
var _tiles := {}  # Vector2i -> TextureRect
var _cell_nodes := {}  # Vector2i -> Control (the tile's floor: dry or wet)
var _stain_tex: ImageTexture
var _wet_colors := {}  # Vector2i -> juice colour of a wet tile (this level)
var _tile_tex: Array[AtlasTexture] = []

var _selected := Vector2i(-1, -1)
var _press_cell := Vector2i(-1, -1)
var _press_pos := Vector2.ZERO
var _idle := 0.0
var _time := 0.0

var _score_label: Label
var _level_label: Label
var _goal_label: Label
var _timer_back: Panel
var _timer_fill: Panel
var _goal_back: Panel
var _goal_fill: Panel
var _home_button: Button
var _hint: Label
var _displayed_score := 0.0
var _hud_bottom := 200.0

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
var _challenge_label: Label
## Forest challenge ({"cell", "target", "mode"}), empty for a normal run.
var _challenge := {}
var _challenge_hit := false
var _tutorial_layer: Control
var _tutorial_card: PanelContainer


func _ready() -> void:
	UITheme.apply_to(self)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for k in range(JumbleBoard.KINDS_TOTAL):
		var at := AtlasTexture.new()
		at.atlas = TILES
		at.region = Rect2(float(k) * TILE, 0.0, TILE, TILE)
		_tile_tex.append(at)
	if int(SceneManager.forest_challenge.get("mode", -1)) == GameMode.Mode.JUMBLE:
		_challenge = SceneManager.forest_challenge.duplicate()
	_build_ui()
	get_viewport().size_changed.connect(_layout)
	AdManager.banner_height_changed.connect(_on_banner_height_changed)
	AdManager.show_banner()
	AudioManager.play_music(GameMode.Mode.JUMBLE)
	start_run()


func _exit_tree() -> void:
	AudioManager.stop_music(GameMode.Mode.JUMBLE)
	if AdManager.banner_height_changed.is_connected(_on_banner_height_changed):
		AdManager.banner_height_changed.disconnect(_on_banner_height_changed)
	if is_inside_tree() and get_viewport().size_changed.is_connected(_layout):
		get_viewport().size_changed.disconnect(_layout)


func _on_banner_height_changed(_h: int) -> void:
	_layout()


## A fresh run from level 1 (also Play Again).
func start_run(seed_value: int = 0) -> void:
	puzzle = JumbleBoard.new()
	_over = false
	_busy = false
	_over_layer.visible = false
	_displayed_score = 0.0
	_splatter.clear()
	_challenge_hit = false
	_challenge_label.visible = not _challenge.is_empty()
	if not _challenge.is_empty():
		_challenge_label.text = Loc.t("forest.goal", [UITheme.format_number(int(_challenge["target"]))])
		_challenge_label.add_theme_color_override("font_color", UITheme.TEXT_DARK)
	_start_level(1, seed_value)
	_hint.visible = true
	_hint.modulate.a = 1.0
	if not SaveManager.is_jumble_tutorial_seen():
		open_tutorial()


func _start_level(lvl: int, seed_value: int = 0) -> void:
	puzzle.start_level(lvl, seed_value)
	_wet_colors.clear()
	_selected = Vector2i(-1, -1)
	_playing = true
	_idle = 0.0
	_level_label.text = Loc.t("jumble.level", [lvl])
	_layout()
	_build_tiles(true)


func _process(delta: float) -> void:
	_time += delta
	if _playing and not _over and not _busy and not is_tutorial_open():
		if puzzle.tick(delta):
			_end_run()
		_idle += delta
		if _idle >= HINT_AFTER:
			_idle = 0.0
			_show_move_hint()
	_refresh_timer()
	_refresh_goal()
	if absf(_displayed_score - float(puzzle.score)) > 0.5:
		_displayed_score = lerpf(_displayed_score, float(puzzle.score), minf(delta * 10.0, 1.0))
	else:
		_displayed_score = float(puzzle.score)
	_score_label.text = UITheme.format_number(roundi(_displayed_score))
	if not _challenge.is_empty() and not _challenge_hit and puzzle.score >= int(_challenge["target"]):
		_challenge_hit = true
		_challenge_label.text = Loc.t("forest.goal_reached")
		_challenge_label.add_theme_color_override("font_color", UITheme.GREEN_SHADOW)
		_punch(_challenge_label)
	# Blenders glow softly.
	var glow := 1.0 + 0.25 * (0.5 + 0.5 * sin(_time * 6.0))
	for c in puzzle.blenders.keys():
		var node: TextureRect = _tiles.get(c)
		if node != null and c != _selected:
			node.modulate = Color(glow, glow, glow)


# --- Building the screen -----------------------------------------------------------------------

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = BG
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	# Soft diagonal-free stripes, like a shop awning.
	for i in range(24):  # Enough for a wide screen.
		var stripe := ColorRect.new()
		stripe.color = BG_STRIPE
		stripe.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stripe.anchor_bottom = 1.0
		stripe.offset_left = float(i) * 120.0
		stripe.offset_right = stripe.offset_left + 60.0
		add_child(stripe)

	_board = Control.new()
	_board.mouse_filter = Control.MOUSE_FILTER_STOP
	_board.gui_input.connect(_on_board_input)
	add_child(_board)
	_cells_layer = Control.new()
	_cells_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_board.add_child(_cells_layer)
	_tiles_layer = Control.new()
	_tiles_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tiles_layer.clip_contents = true
	_board.add_child(_tiles_layer)
	_fx = Control.new()
	_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fx.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_fx)
	# Juice splashes burst in from the screen edges, over the board.
	_splatter = EdgeSplatter.new()
	add_child(_splatter)

	_home_button = UITheme.make_icon_button("home")
	_home_button.pressed.connect(_on_home_pressed)
	add_child(_home_button)
	_help_button = UITheme.make_icon_button("question")
	_help_button.pressed.connect(_on_help_pressed)
	add_child(_help_button)
	_music_button = MusicButton.make_icon()
	add_child(_music_button)
	_leaderboard_button = LeaderboardButton.make_icon(GameMode.Mode.JUMBLE)
	add_child(_leaderboard_button)
	_level_label = UITheme.make_label("", 30, UITheme.TEXT_DARK, true)
	_level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(_level_label)
	_score_label = UITheme.make_label("0", 64, Color.WHITE, true, 16, UITheme.OUTLINE_DARK)
	_score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_score_label)
	_timer_back = _bar_back()
	_timer_fill = Panel.new()
	_timer_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_timer_back.add_child(_timer_fill)
	_goal_back = _bar_back()
	_goal_fill = Panel.new()
	_goal_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_goal_back.add_child(_goal_fill)
	_goal_label = UITheme.make_label("", 24, Color.WHITE, true, 8, TRAY_DARK)
	_goal_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_goal_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_goal_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_goal_back.add_child(_goal_label)
	_challenge_label = UITheme.make_label("", 26, UITheme.TEXT_DARK, true)
	_challenge_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_challenge_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_challenge_label.visible = false
	add_child(_challenge_label)

	_hint = UITheme.make_label(Loc.t("jumble.hint"), 26, UITheme.TEXT_DARK, true)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_hint)

	_build_over_card()
	_build_tutorial()


## The how-to card: three steps, each with a little picture made from the game's own tiles.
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
	var title := UITheme.make_label(Loc.t("jumble.tut_title"), 44, Color.WHITE, true, 14, UITheme.ORANGE_SHADOW)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(title)
	var pic := Vector2(56.0, 56.0)
	# 1. Swap: two fruits with arrows both ways.
	var swap_pic := HBoxContainer.new()
	swap_pic.add_theme_constant_override("separation", 0)
	swap_pic.add_child(_pic(_tile_tex[6], pic))
	swap_pic.add_child(_arrow(PI))
	swap_pic.add_child(_arrow(0.0))
	swap_pic.add_child(_pic(_tile_tex[2], pic))
	col.add_child(_tutorial_row(swap_pic, Loc.t("jumble.tut_1")))
	# 2. Squeeze: three alike in a row soak their tiles (dry straw, then a wet stained tile).
	var line_pic := VBoxContainer.new()
	line_pic.add_theme_constant_override("separation", 6)
	var apples := HBoxContainer.new()
	apples.add_theme_constant_override("separation", 0)
	for i in range(3):
		apples.add_child(_pic(_tile_tex[8], Vector2(48.0, 48.0)))
	line_pic.add_child(apples)
	var soak := HBoxContainer.new()
	soak.alignment = BoxContainer.ALIGNMENT_CENTER
	soak.add_theme_constant_override("separation", 4)
	soak.add_child(_floor_pic(false))
	soak.add_child(_arrow(0.0))
	soak.add_child(_floor_pic(true))
	line_pic.add_child(soak)
	col.add_child(_tutorial_row(line_pic, Loc.t("jumble.tut_2")))
	# 3. Blender: a starred tile.
	var blender_pic := _pic(_tile_tex[14], Vector2(72.0, 72.0))
	var star := PixelIcons.make_rect("star", 27.0, Color.WHITE)
	star.size = Vector2(27.0, 27.0)
	star.position = Vector2(42.0, 42.0)
	blender_pic.add_child(star)
	col.add_child(_tutorial_row(blender_pic, Loc.t("jumble.tut_3")))

	var ok := Button.new()
	ok.custom_minimum_size = Vector2(0.0, 90.0)
	UITheme.style_primary_button(ok)
	UITheme.set_button_content(ok, "play", Loc.t("jumble.tut_ok"), 32, Color.WHITE, UITheme.GREEN_SHADOW.darkened(0.2), 32.0)
	ok.pressed.connect(close_tutorial)
	col.add_child(ok)
	_tutorial_layer.visible = false


## A small dry or wet tile floor for the how-to card.
func _floor_pic(is_wet: bool) -> Control:
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(40.0, 40.0)
	holder.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var saved_px := _px
	_px = 40.0 / TILE
	var cell := _make_cell(Vector2i(1, 0), is_wet, JUICE[8])
	_px = saved_px
	holder.add_child(cell)
	return holder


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


## A small orange arrow (the play triangle), turned by angle, in a plain holder because
## containers reset their children's rotation.
func _arrow(angle: float) -> Control:
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(24.0, 24.0)
	holder.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var r := PixelIcons.make_rect("play", 24.0, UITheme.ORANGE)
	r.size = Vector2(24.0, 24.0)
	r.pivot_offset = Vector2(12.0, 12.0)
	r.rotation = angle
	holder.add_child(r)
	return holder


func open_tutorial() -> void:
	_select(Vector2i(-1, -1))
	_tutorial_layer.visible = true
	_tutorial_card.pivot_offset = _tutorial_card.size * 0.5
	_tutorial_card.scale = Vector2(0.8, 0.8)
	_tutorial_card.create_tween().tween_property(_tutorial_card, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func close_tutorial() -> void:
	AudioManager.play_click()
	_tutorial_layer.visible = false
	SaveManager.set_jumble_tutorial_seen(true)


func is_tutorial_open() -> bool:
	return _tutorial_layer != null and _tutorial_layer.visible


func _on_help_pressed() -> void:
	AudioManager.play_click()
	if not _over:
		open_tutorial()


func _bar_back() -> Panel:
	var back := Panel.new()
	back.add_theme_stylebox_override("panel", UITheme.make_panel_style(TRAY, TRAY_DARK, 14, 0, 0, 0))
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(back)
	return back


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
	_over_title = UITheme.make_label(Loc.t("jumble.time_up"), 48, Color.WHITE, true, 16, UITheme.ORANGE_SHADOW)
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
	col.add_child(LeaderboardButton.row_with(_over_home_button, GameMode.Mode.JUMBLE))
	_over_layer.visible = false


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
	_goal_back.position = Vector2(bars_x, top + 138.0)
	_goal_back.size = Vector2(size_vp.x - bars_x - 40.0, 40.0)
	_goal_label.position = Vector2.ZERO
	_goal_label.size = _goal_back.size
	_challenge_label.position = Vector2(40.0, top + 186.0)
	_challenge_label.size = Vector2(size_vp.x - 80.0, 36.0)
	_hud_bottom = top + (236.0 if _challenge_label.visible else 200.0)
	_hint.position = Vector2(40.0, size_vp.y - bottom - 90.0)
	_hint.size = Vector2(size_vp.x - 80.0, 80.0)
	if wide:
		_score_label.position = Vector2(24.0, top + 110.0)
		_score_label.size = Vector2(SIDE_W, 80.0)
		_level_label.position = Vector2(24.0, top + 200.0)
		_level_label.size = Vector2(SIDE_W, 40.0)
		_timer_back.position = Vector2(24.0, top + 262.0)
		_timer_back.size.x = SIDE_W
		_goal_back.position = Vector2(24.0, top + 304.0)
		_goal_back.size.x = SIDE_W
		_goal_label.size = _goal_back.size
		_challenge_label.position = Vector2(24.0, top + 362.0)
		_challenge_label.size = Vector2(SIDE_W, 36.0)
		_hud_bottom = top
		_hint.position = Vector2(24.0, top + 430.0)
		_hint.size = Vector2(SIDE_W, 120.0)

	# Fit the board at a whole-pixel scale when it fits.
	var grid := Vector2(puzzle.cols, puzzle.rows) * TILE + Vector2(BOARD_PAD, BOARD_PAD) * 2.0
	var side := SIDE_W + 48.0 if wide else 0.0
	var avail := Vector2(size_vp.x - side - 32.0, size_vp.y - _hud_bottom - bottom - (0.0 if wide else 100.0))
	_px = minf(minf(avail.x / grid.x, avail.y / grid.y), WIDE_MAX_PX if wide else MAX_PX)
	if _px >= 2.0:
		_px = floorf(_px)
	_board.size = grid * _px
	# In the middle of the screen, or as near to it as the column on the left lets it.
	_board.position = Vector2(maxf((size_vp.x - _board.size.x) * 0.5, side), _hud_bottom + maxf((avail.y - _board.size.y) * 0.5, 0.0))
	_tiles_layer.position = Vector2(BOARD_PAD, BOARD_PAD) * _px
	_tiles_layer.size = Vector2(puzzle.cols, puzzle.rows) * TILE * _px
	_build_cells()
	# The ad banner can report its height before the first board is dealt (it was already showing
	# on the island): only lay out the cells then, the tiles come with start_run.
	if not _busy and not puzzle.grid.is_empty():
		_build_tiles(false)


## The wooden tray and its checkered cells.
func _build_cells() -> void:
	for c in _cells_layer.get_children():
		c.queue_free()
	var tray := Panel.new()
	tray.add_theme_stylebox_override("panel", UITheme.make_panel_style(TRAY, TRAY_DARK, int(3.0 * _px), int(2.0 * _px), 0, 0))
	tray.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tray.size = _board.size
	_cells_layer.add_child(tray)
	_cell_nodes.clear()
	for y in range(puzzle.rows):
		for x in range(puzzle.cols):
			var c := Vector2i(x, y)
			var cell := _make_cell(c, puzzle.is_wet(c), _wet_colors.get(c, JUICE[6]))
			cell.position = _tiles_layer.position + Vector2(x, y) * TILE * _px
			_cells_layer.add_child(cell)
			_cell_nodes[c] = cell


## A tile's floor: golden straw while dry, dark wood with a juice stain once squeezed.
func _make_cell(c: Vector2i, is_wet: bool, juice: Color) -> Control:
	var even := (c.x + c.y) % 2 == 0
	var cell := Control.new()
	cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cell.size = Vector2(TILE, TILE) * _px
	var floor_rect := ColorRect.new()
	floor_rect.name = "Floor"
	floor_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	floor_rect.size = cell.size
	cell.add_child(floor_rect)
	# A thin light edge along the top of dry straw, so the dry tiles read as raised and fresh.
	var shine := ColorRect.new()
	shine.name = "Shine"
	shine.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shine.color = DRY_LIGHT
	shine.position = Vector2(_px, _px)
	shine.size = Vector2(TILE - 2.0, 1.0) * _px
	cell.add_child(shine)
	var stain := TextureRect.new()
	stain.name = "Stain"
	stain.texture = _get_stain_texture()
	stain.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	stain.stretch_mode = TextureRect.STRETCH_SCALE
	stain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stain.size = cell.size
	stain.pivot_offset = cell.size * 0.5
	stain.flip_h = (c.x * 7 + c.y * 3) % 2 == 0
	stain.flip_v = (c.x * 5 + c.y) % 3 == 0
	cell.add_child(stain)
	_paint_cell(cell, even, is_wet, juice)
	return cell


func _paint_cell(cell: Control, even: bool, is_wet: bool, juice: Color) -> void:
	(cell.get_node("Floor") as ColorRect).color = (WET_A if even else WET_B) if is_wet else (DRY_A if even else DRY_B)
	(cell.get_node("Shine") as ColorRect).visible = not is_wet
	var stain := cell.get_node("Stain") as TextureRect
	stain.visible = is_wet
	stain.modulate = Color(juice.r, juice.g, juice.b, 0.75)


## Soaks a tile in juice: the straw darkens and the stain spreads out from the middle.
func _wet_cell(c: Vector2i, juice: Color) -> void:
	_wet_colors[c] = juice
	var cell: Control = _cell_nodes.get(c)
	if cell == null:
		return
	_paint_cell(cell, (c.x + c.y) % 2 == 0, true, juice)
	if _is_animated():
		var stain := cell.get_node("Stain") as TextureRect
		stain.scale = Vector2(0.2, 0.2)
		stain.create_tween().tween_property(stain, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		var floor_rect := cell.get_node("Floor") as ColorRect
		var to := floor_rect.color
		floor_rect.color = juice.lightened(0.3)
		floor_rect.create_tween().tween_property(floor_rect, "color", to, 0.35)


## The juice stain: a ragged blob with a few drips, white so it can take any juice colour.
func _get_stain_texture() -> ImageTexture:
	if _stain_tex != null:
		return _stain_tex
	var n := int(TILE)
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var blobs := [[12.0, 12.0, 8.2], [8.0, 9.0, 4.5], [16.5, 15.0, 4.8], [15.0, 7.5, 3.6], [8.5, 16.0, 3.4], [4.0, 18.5, 1.6], [20.0, 5.0, 1.5], [19.5, 19.5, 1.4], [3.5, 5.0, 1.2]]
	for y in range(n):
		for x in range(n):
			for b in blobs:
				var d := Vector2(float(x) + 0.5 - b[0], float(y) + 0.5 - b[1]).length()
				if d <= b[2]:
					# A slightly lighter middle, like juice soaking in from where it landed.
					var a := 1.0 if d > b[2] * 0.55 else 0.8
					img.set_pixel(x, y, Color(1, 1, 1, maxf(img.get_pixel(x, y).a, a)))
	_stain_tex = ImageTexture.create_from_image(img)
	return _stain_tex


func cell_position(c: Vector2i) -> Vector2:
	return Vector2(c) * TILE * _px


func _make_tile(kind: int) -> TextureRect:
	var t := TextureRect.new()
	t.texture = _tile_tex[clampi(kind, 0, _tile_tex.size() - 1)]
	t.stretch_mode = TextureRect.STRETCH_SCALE
	t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.size = Vector2(TILE, TILE) * _px
	t.pivot_offset = t.size * 0.5
	t.set_meta("kind", kind)
	return t


## Redraws every tile from the puzzle. drop_in: tiles fall in from above, column by column.
func _build_tiles(drop_in: bool) -> void:
	for n in _tiles.values():
		(n as Node).queue_free()
	_tiles.clear()
	for y in range(puzzle.rows):
		for x in range(puzzle.cols):
			var c := Vector2i(x, y)
			var node := _make_tile(puzzle.at(c))
			node.position = cell_position(c)
			_tiles_layer.add_child(node)
			_tiles[c] = node
			_mark_blender(c)
			if drop_in:
				node.position.y -= float(puzzle.rows) * TILE * _px
				var tw := node.create_tween()
				tw.tween_interval(0.03 * float(x) + 0.015 * float(puzzle.rows - y))
				tw.tween_property(node, "position", cell_position(c), 0.35).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)


## Gives the tile at c a Blender badge (a white star in its corner) if it is one.
func _mark_blender(c: Vector2i) -> void:
	var node: TextureRect = _tiles.get(c)
	if node == null:
		return
	var has := node.has_node("Blender")
	if puzzle.blenders.has(c) and not has:
		var star := PixelIcons.make_rect("star", 9.0 * _px, Color.WHITE)
		star.name = "Blender"
		star.size = Vector2(9.0, 9.0) * _px
		star.position = Vector2(14.0, 14.0) * _px
		node.add_child(star)
	elif not puzzle.blenders.has(c) and has:
		node.get_node("Blender").queue_free()
		node.modulate = Color.WHITE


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


func _refresh_goal() -> void:
	if _goal_back == null:
		return
	var frac := clampf(float(puzzle.wet_count) / float(maxi(puzzle.total_tiles(), 1)), 0.0, 1.0)
	var inner := _goal_back.size - Vector2(8.0, 8.0)
	_goal_fill.position = Vector2(4.0, 4.0)
	_goal_fill.size = Vector2(maxf(inner.x * frac, 0.0), inner.y)
	_goal_fill.add_theme_stylebox_override("panel", UITheme.make_panel_style(UITheme.GREEN, UITheme.GREEN, 10, 0, 0, 0))
	_goal_label.text = Loc.t("jumble.goal", [puzzle.wet_count, puzzle.total_tiles()])


# --- Input -------------------------------------------------------------------------------------

## Cell under a board point, or (-1, -1).
func cell_at(point: Vector2) -> Vector2i:
	var p := (point - _tiles_layer.position) / (TILE * _px)
	var c := Vector2i(floori(p.x), floori(p.y))
	return c if puzzle.in_bounds(c) else Vector2i(-1, -1)


func _on_board_input(event: InputEvent) -> void:
	if not _playing or _over or _busy or is_tutorial_open():
		return
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var e := event as InputEventMouseButton
		if e.pressed:
			_press(e.position)
		else:
			_press_cell = Vector2i(-1, -1)
	elif event is InputEventMouseMotion and _press_cell.x >= 0:
		var m := event as InputEventMouseMotion
		var d := m.position - _press_pos
		if d.length() > DRAG_SLOP:
			# Dragged: swap towards the drag's main direction.
			var step := Vector2i(signi(int(d.x)), 0) if absf(d.x) > absf(d.y) else Vector2i(0, signi(int(d.y)))
			var from := _press_cell
			_press_cell = Vector2i(-1, -1)
			_select(Vector2i(-1, -1))
			play_swap(from, from + step)


func _press(point: Vector2) -> void:
	var c := cell_at(point)
	if c.x < 0:
		return
	_press_pos = point
	if _selected.x >= 0 and JumbleBoard.adjacent(_selected, c):
		var from := _selected
		_select(Vector2i(-1, -1))
		play_swap(from, c)
		return
	_press_cell = c
	_select(Vector2i(-1, -1) if c == _selected else c)


func _select(c: Vector2i) -> void:
	if _selected.x >= 0:
		var old: TextureRect = _tiles.get(_selected)
		if old != null:
			old.create_tween().tween_property(old, "scale", Vector2.ONE, 0.08)
			old.modulate = Color.WHITE
	_selected = c
	if c.x >= 0:
		var node: TextureRect = _tiles.get(c)
		if node != null:
			node.create_tween().tween_property(node, "scale", Vector2(1.15, 1.15), 0.08)
			node.modulate = Color(1.25, 1.2, 1.1)
			AudioManager.play_pop(1.2)


## Plays a swap from input or a test: the two tiles trade places; with no line they slide back,
## otherwise every squeeze, splash, fall and refill plays out in turn. Returns the puzzle's report.
func play_swap(a: Vector2i, b: Vector2i) -> Dictionary:
	if _busy or not puzzle.in_bounds(a) or not puzzle.in_bounds(b) or not JumbleBoard.adjacent(a, b):
		return {"ok": false}
	_busy = true
	_idle = 0.0
	_hint_fade()
	var na: TextureRect = _tiles.get(a)
	var nb: TextureRect = _tiles.get(b)
	var res := puzzle.swap(a, b)
	var anim := _is_animated()
	if anim:
		var tw := create_tween().set_parallel(true)
		tw.tween_property(na, "position", cell_position(b), 0.13).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(nb, "position", cell_position(a), 0.13).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		await tw.finished
	if not bool(res["ok"]):
		AudioManager.play_pop(0.7)
		if anim:
			var back := create_tween().set_parallel(true)
			back.tween_property(na, "position", cell_position(a), 0.13)
			back.tween_property(nb, "position", cell_position(b), 0.13)
			await back.finished
		_busy = false
		return res
	_tiles[a] = nb
	_tiles[b] = na
	var steps: Array = res["steps"]
	for i in range(steps.size()):
		await _play_step(steps[i], i)
	if bool(res["shuffled"]):
		_float_text(Loc.t("jumble.shuffle"), _board.position + _board.size * 0.5, 44, UITheme.PINK)
		if anim:
			await get_tree().create_timer(0.4).timeout
	_build_tiles(bool(res["shuffled"]) and anim)
	_busy = false
	if puzzle.is_level_done() and not _over:
		_level_cleared()
	return res


## Tests drive the game without waiting on tweens.
func _is_animated() -> bool:
	return is_inside_tree() and not Engine.is_editor_hint() and not has_meta("instant")


func _play_step(step: Dictionary, index: int) -> void:
	var anim := _is_animated()
	var cleared: Dictionary = step["cleared"]
	var made: Array = step["made"]
	var origin := _board.position + _tiles_layer.position
	var half := Vector2(TILE, TILE) * _px * 0.5
	# Squeeze: tiles pop and vanish; most lines splash juice over the board.
	for c in cleared.keys():
		var node: TextureRect = _tiles.get(c)
		if node == null:
			continue
		if made.has(c):
			continue
		_tiles.erase(c)
		var tw := node.create_tween()
		tw.tween_property(node, "scale", Vector2(1.3, 1.3), 0.07)
		tw.tween_property(node, "scale", Vector2(0.1, 0.1), 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		tw.tween_callback(node.queue_free)
	for g in step["groups"]:
		var cells: Array = g["cells"]
		var mid := Vector2.ZERO
		for c in cells:
			mid += cell_position(c) + half
		mid /= float(cells.size())
		var drops := PixelBurst.new()
		drops.color = JUICE[int(g["kind"])]
		drops.count = 10 + cells.size() * 3
		drops.speed = 220.0
		drops.position = origin + mid
		_fx.add_child(drops)
	for c in step.get("wetted", []):
		_wet_cell(c, JUICE[clampi(int(cleared.get(c, 6)), 0, JUICE.size() - 1)])
	var blasts: Array = step["blasts"]
	if not blasts.is_empty() or randf() < SPLASH_CHANCE + 0.1 * float(index):
		_splash(step, index)
	for c in blasts:
		var flash := PixelBurst.new()
		flash.color = UITheme.GOLD
		flash.count = 24
		flash.speed = 260.0
		flash.position = origin + cell_position(c) + half
		_fx.add_child(flash)
	for c in made:
		_mark_blender(c)
		var node: TextureRect = _tiles.get(c)
		if node != null:
			node.scale = Vector2(1.4, 1.4)
			node.create_tween().tween_property(node, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var points := int(step["points"])
	var center := origin + _avg_cell(cleared.keys()) + half
	_float_text("+%d" % points, center, 40 + mini(index, 3) * 6, UITheme.GOLD)
	if index >= 1:
		_float_text(Loc.t("jumble.cascade", [index + 1]), center + Vector2(0.0, 44.0), 30, UITheme.PINK, 0.08)
	AudioManager.play_merge(clampi(index + 2, 0, 10))
	AudioManager.try_play_combo_splash(index + 2)
	_punch(_score_label)
	if anim:
		await get_tree().create_timer(0.2).timeout

	# Fall: tiles above slide down; new fruit drops in from the top.
	var moved := {}
	for f in step["falls"]:
		var node: TextureRect = _tiles.get(f["from"])
		if node == null:
			continue
		_tiles.erase(f["from"])
		moved[f["to"]] = node
	for to in moved.keys():
		_tiles[to] = moved[to]
	var longest := 0.0
	for to in moved.keys():
		var node: TextureRect = moved[to]
		var dist: float = absf(cell_position(to).y - node.position.y) / (TILE * _px)
		longest = maxf(longest, dist)
		if anim:
			node.create_tween().tween_property(node, "position", cell_position(to), 0.08 + 0.05 * dist).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		else:
			node.position = cell_position(to)
	for s in step["spawned"]:
		var c: Vector2i = s["cell"]
		var node := _make_tile(int(s["kind"]))
		node.position = cell_position(c) - Vector2(0.0, float(int(s["drop"])) * TILE * _px)
		_tiles_layer.add_child(node)
		_tiles[c] = node
		var dist := float(int(s["drop"]))
		longest = maxf(longest, dist)
		if anim:
			node.create_tween().tween_property(node, "position", cell_position(c), 0.08 + 0.05 * dist).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		else:
			node.position = cell_position(c)
	for c in puzzle.blenders.keys():
		_mark_blender(c)
	if anim:
		await get_tree().create_timer(0.1 + 0.05 * longest).timeout
		AudioManager.play_drop()


func _avg_cell(cells: Array) -> Vector2:
	if cells.is_empty():
		return Vector2.ZERO
	var sum := Vector2.ZERO
	for c in cells:
		sum += cell_position(c)
	return sum / float(cells.size())


## Juice splats burst in from the screen edges in the colours of the squeezed fruit: more and
## bigger ones for cascades, long lines and Blender blasts.
func _splash(step: Dictionary, index: int) -> void:
	var colors := PackedColorArray()
	var longest := 3
	for g in step["groups"]:
		var col: Color = JUICE[clampi(int(g["kind"]), 0, JUICE.size() - 1)]
		if not colors.has(col):
			colors.append(col)
		longest = maxi(longest, (g["cells"] as Array).size())
	var strength := 2 + index + (longest - 3) + (2 if not (step["blasts"] as Array).is_empty() else 0)
	_splatter.splash(colors, strength)


## Wiggles the two tiles of a possible move.
func _show_move_hint() -> void:
	var move := puzzle.find_move()
	if move.is_empty():
		return
	for c in move:
		var node: TextureRect = _tiles.get(c)
		if node == null:
			continue
		var tw := node.create_tween()
		for i in range(3):
			tw.tween_property(node, "rotation", 0.18, 0.07)
			tw.tween_property(node, "rotation", -0.18, 0.07)
		tw.tween_property(node, "rotation", 0.0, 0.07)


func _hint_fade() -> void:
	if _hint.visible and _hint.modulate.a >= 1.0:
		var tw := _hint.create_tween()
		tw.tween_interval(1.5)
		tw.tween_property(_hint, "modulate:a", 0.0, 0.5)
		tw.tween_callback(func() -> void: _hint.visible = false)


func _level_cleared() -> void:
	_playing = false
	var bonus := puzzle.time_bonus()
	puzzle.score += bonus
	AudioManager.play_unlock()
	var center := get_viewport_rect().size * 0.5
	_float_text(Loc.t("jumble.cleared"), center - Vector2(0.0, 60.0), 56, UITheme.GREEN, 0.0, 1.4)
	_float_text(Loc.t("jumble.time_bonus", [bonus]), center + Vector2(0.0, 10.0), 32, UITheme.GOLD, 0.2, 1.4)
	var burst := PixelBurst.new()
	burst.color = UITheme.GREEN
	burst.count = 30
	burst.position = center
	_fx.add_child(burst)
	if _is_animated():
		await get_tree().create_timer(1.6).timeout
	if not _over and is_inside_tree():
		_start_level(puzzle.level + 1)


## Time is up: pay out and show the summary card.
func _end_run() -> void:
	if _over:
		return
	_over = true
	_playing = false
	_select(Vector2i(-1, -1))
	AudioManager.play_game_over()
	var score := puzzle.score
	SaveManager.record_run(0)
	var cash := Economy.award_run(score, GameMode.Mode.JUMBLE)
	var best := SaveManager.try_update_high_score(score, GameMode.Mode.JUMBLE)
	var lines: Array[String] = [
		Loc.t("jumble.squeezed", [puzzle.squeezed]),
		Loc.t("jumble.reached", [puzzle.level]),
		Loc.t("game.cash_earned", [UITheme.format_number(cash)]),
	]
	var challenge_line := _resolve_challenge(score)
	if not challenge_line.is_empty():
		lines.append(challenge_line)
	DailyMissions.record_run(GameMode.Mode.JUMBLE, score)
	for text in DailyMissions.take_completed():
		lines.append(Loc.t("missions.done_line", [text]))
	_best_badge.visible = best
	_over_score.text = UITheme.format_number(score)
	_over_info.text = "\n".join(lines) + "\n" + Loc.t("game.final_best", [UITheme.format_number(SaveManager.get_high_score(GameMode.Mode.JUMBLE))])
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


# --- Buttons -----------------------------------------------------------------------------------

func _on_again_pressed() -> void:
	AudioManager.play_click()
	start_run()


func _on_home_pressed() -> void:
	AudioManager.play_click()
	SceneManager.forest_challenge = {}
	SceneManager.selected_mode = GameMode.Mode.MERGE
	SceneManager.goto_scene_with_loading(SceneManager.HOME_SCENE, Loc.t("load.home"))
