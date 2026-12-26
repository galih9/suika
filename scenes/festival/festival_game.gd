class_name FestivalGame
extends Control

## What the Cat Music Festival's three mini-games share: the pixel canvas, the song's clock, the
## buttons and score on top, the how-to card, forest challenges and the summary. The games themselves
## are dance_game.gd, dj_game.gd and band_game.gd, and scenes/harvest/guard_game.gd; each fills in the functions under "For the games".
## Everything is painted again every frame in art pixels, PX screen pixels each, with (0, 0) at the
## top left of the 180 px wide middle of the screen. Art: tools/generate_festival_games_assets.gd,
## whose header lists every sheet.

const PX := 4.0
const ART_WIDTH := 180
const DARK := Color("#1E1034")
const SHEETS := {
	"cats": preload("res://assets/festival/cats.png"),
	"fx": preload("res://assets/festival/fx.png"),
	"shadow": preload("res://assets/festival/shadow.png"),
}
## Columns of fx.png.
const FX_ANGER := 0
const FX_HEART := 1
const FX_NOTE := 2
const FX_SPARK := 5
const FX_HAPPY := 6
const FX_BORED := 7
const FX_ANGRY := 8
const FX_SIGH := 9
const CATS := 5
const LAST_LOOK := 1.8  # Seconds to see how it ended before the summary.

var mode: int = GameMode.Mode.DANCE
## Seconds of the song so far. It goes by itself and is kept in step with the music that's heard.
var clock := 0.0
var _off_time := 0.0
var _time := 0.0
var _over := false

## The screen in art pixels: its height, and what the ad and the notch take at the top and bottom.
var _tall := 360
var _inset := 0
var _foot := 0
## The middle of the game's bar or counter: under the score, or next to it on a short screen, where it
## would cover the cats.
var _gauge_at := Vector2.ZERO
var _compact := false
## Landscape screens: the scenery goes on to both sides, and the score and gauge are in the top right.
var _wide := false
const SIDE_W := 440.0

var _canvas: Control
var _pad: Control
var _fx: Control
var _home_button: Button
var _help_button: Button
var _music_button: MusicButton
var _leaderboard_button: LeaderboardButton
var _score_label: Label
var _challenge_label: Label
var _banner: Label
var _displayed_score := 0.0

## Forest challenge ({"cell", "target", "mode"}), empty for a normal run.
var _challenge := {}
var _challenge_hit := false
var _tutorial_layer: Control
var _tutorial_card: PanelContainer
var _over_layer: Control
var _over_card: PanelContainer
var _over_score: Label
var _over_info: Label
var _best_badge: Label
var _run_id := 0


# --- For the games -------------------------------------------------------------------------------

func _mode() -> int:
	return GameMode.Mode.DANCE


func _new_run(_seed_value: int) -> void:
	pass


## Goes on by `delta` real seconds (not called while the how-to card is open or after the end).
func _play(_delta: float) -> void:
	pass


func _paint() -> void:
	pass


func _place() -> void:
	pass


func _build_more_hud() -> void:
	pass


func current_score() -> int:
	return 0


## Pictures and texts of the how-to card: [picture, translation key].
func _tutorial_rows() -> Array:
	return []


func _over_key() -> String:
	return ""


func _over_lines() -> Array[String]:
	return []


func _pointer(_at: Vector2, _finger: int, _down: bool) -> void:
	pass


func _pointer_moved(_at: Vector2, _finger: int) -> void:
	pass


func song_speed() -> float:
	return 1.0


# --- The run -------------------------------------------------------------------------------------

func _ready() -> void:
	mode = _mode()
	UITheme.apply_to(self)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if int(SceneManager.forest_challenge.get("mode", -1)) == mode:
		_challenge = SceneManager.forest_challenge.duplicate()
	_canvas = _layer()
	_canvas.draw.connect(_paint_all)
	_pad = _layer()
	_pad.mouse_filter = Control.MOUSE_FILTER_STOP
	_pad.gui_input.connect(_on_pad_input)
	_build_hud()
	_build_more_hud()
	_fx = _layer()
	_banner = _hud_label("", 72, Color.WHITE, 22)
	_banner.add_theme_color_override("font_outline_color", UITheme.ORANGE_SHADOW)
	_banner.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_banner.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_build_over_card()
	_build_tutorial()
	get_viewport().size_changed.connect(_layout)
	AdManager.banner_height_changed.connect(_on_banner_height_changed)
	AdManager.show_banner()
	AudioManager.play_music(mode)
	start_run()


func _exit_tree() -> void:
	AudioManager.stop_music(mode)
	if AdManager.banner_height_changed.is_connected(_on_banner_height_changed):
		AdManager.banner_height_changed.disconnect(_on_banner_height_changed)
	if is_inside_tree() and get_viewport().size_changed.is_connected(_layout):
		get_viewport().size_changed.disconnect(_layout)


func _on_banner_height_changed(_h: int) -> void:
	_layout()


## A fresh run (also Play Again).
func start_run(seed_value: int = 0) -> void:
	_run_id += 1
	_over = false
	_over_layer.visible = false
	_banner.visible = false
	_displayed_score = 0.0
	clock = -AudioManager.music_latency()
	_off_time = 0.0
	AudioManager.set_music_speed(1.0)
	AudioManager.seek_music(0.0)
	for n in _fx.get_children():
		n.queue_free()
	_challenge_hit = false
	_challenge_label.visible = not _challenge.is_empty()
	if not _challenge.is_empty():
		_challenge_label.text = Loc.t("forest.goal", [UITheme.format_number(int(_challenge["target"]))])
		_challenge_label.add_theme_color_override("font_color", Color.WHITE)
	_new_run(seed_value)
	_layout()
	if not SaveManager.is_festival_tutorial_seen(mode):
		open_tutorial()
	else:
		_announce()


## The music games start with a few quiet seconds.
func _announce() -> void:
	if mode != GameMode.Mode.DANCE:
		_float_text(Loc.t("rhythm.ready"), Vector2(90, _tall * 0.6), 60, Color.WHITE, 1.4)


func _process(delta: float) -> void:
	_time += delta
	if is_running():
		_play(delta)
	elif _over:
		clock += delta  # The cats keep moving.
	_canvas.queue_redraw()
	var score := current_score()
	if absf(_displayed_score - float(score)) > 0.5:
		_displayed_score = lerpf(_displayed_score, float(score), minf(delta * 10.0, 1.0))
	else:
		_displayed_score = float(score)
	_score_label.text = UITheme.format_number(roundi(_displayed_score))
	if not _challenge.is_empty() and not _challenge_hit and score >= int(_challenge["target"]):
		_challenge_hit = true
		_challenge_label.text = Loc.t("forest.goal_reached")
		_challenge_label.add_theme_color_override("font_color", UITheme.GOLD)
		_punch(_challenge_label)


func is_running() -> bool:
	return not _over and not is_tutorial_open()


## How much of the song goes by in `delta` real seconds. Small drifts from the music are evened out
## bit by bit; when they're far apart (the music was off, or a card was open), the music follows.
func _song_time(delta: float) -> float:
	var go := delta * song_speed()
	var heard := AudioManager.music_position()
	if heard < 0.0:
		_off_time = 0.0
		return go
	var length := FestivalSongs.length(mode)
	var off := wrapf(heard - clock, -length * 0.5, length * 0.5)
	if absf(off) > 0.12:
		_off_time += delta
		if _off_time > 0.3:
			_off_time = -0.7  # Give it time to get going.
			AudioManager.seek_music(fposmod(clock + AudioManager.music_latency(), length))
		return go
	_off_time = minf(_off_time + delta, 0.0)
	return maxf(go + off * minf(delta * 4.0, 1.0), 0.0)


## Beats of the song so far.
func _beats() -> float:
	return maxf(clock, 0.0) / FestivalSongs.beat(mode)


# --- Touch ---------------------------------------------------------------------------------------

## Every finger counts, so two lanes can be hit at once. The first one also arrives as a mouse, which
## is left out.
func _on_pad_input(event: InputEvent) -> void:
	var touch := event as InputEventScreenTouch
	if touch != null:
		_send_pointer(touch.position, touch.index, touch.pressed and not touch.canceled)
		return
	var drag := event as InputEventScreenDrag
	if drag != null:
		if is_running():
			_pointer_moved(_to_art(drag.position), drag.index)
		return
	if event.device == InputEvent.DEVICE_ID_EMULATION:
		return
	var button := event as InputEventMouseButton
	if button != null and button.button_index == MOUSE_BUTTON_LEFT:
		_send_pointer(button.position, 0, button.pressed)
	elif event is InputEventMouseMotion and is_running():
		_pointer_moved(_to_art((event as InputEventMouseMotion).position), 0)


func _send_pointer(at: Vector2, finger: int, down: bool) -> void:
	if is_running():
		_pointer(_to_art(at), finger, down)


func _to_art(at: Vector2) -> Vector2:
	return Vector2((at.x - _left()) / PX, at.y / PX)


func _to_screen(at: Vector2) -> Vector2:
	return Vector2(_left() + at.x * PX, at.y * PX)


func _left() -> float:
	return roundf((size.x - float(ART_WIDTH) * PX) * 0.5)


# --- Painting ------------------------------------------------------------------------------------

func _paint_all() -> void:
	_canvas.draw_rect(Rect2(Vector2.ZERO, size), DARK)
	_canvas.draw_set_transform(Vector2(_left(), 0.0))
	_paint()
	_canvas.draw_set_transform(Vector2.ZERO)


## One frame of a sheet, its top left at (x, y).
func _art(sheet: Texture2D, w: int, h: int, col: int, row: int, x: float, y: float, tint := Color.WHITE) -> void:
	_canvas.draw_texture_rect_region(sheet, Rect2(roundf(x) * PX, roundf(y) * PX, w * PX, h * PX), Rect2(col * w, row * h, w, h), tint)


func _box(x: float, y: float, w: float, h: float, color: Color) -> void:
	_canvas.draw_rect(Rect2(x * PX, y * PX, w * PX, h * PX), color)


## A backdrop 240 px wide with its top at y; what's above it takes on the color of its row `from`.
func _backdrop(sheet: Texture2D, h: int, blink: int, y: int, from: int) -> void:
	if y + from > 0:
		_canvas.draw_texture_rect_region(sheet, Rect2(-30 * PX, 0.0, 240 * PX, (y + from) * PX), Rect2(0, blink * h + from, 240, 1))
	_art(sheet, 240, h, 0, blink, -30, y)


## The art pixels on the screen: from x to x (shift is how far what's painted is moved).
func _span(shift: float = 0.0) -> Vector2:
	return Vector2(-_left() / PX - shift, (size.x - _left()) / PX - shift)


## Rows `from` to `from + rows` of a 240 px wide sheet on both sides of it, mirrored again and again so
## it runs on without a seam. keep is how much of the sheet, counted from its edge, is repeated.
func _sides(sheet: Texture2D, from: int, rows: int, y: float, keep: int = 240, shift: float = 0.0) -> void:
	if not _wide:
		return
	var span := _span(shift)
	var tall := float(rows) * PX
	var left := -30.0
	var right := 210.0
	var flipped := true
	while left > span.x or right < span.y:
		left -= keep
		# A negative width mirrors the picture.
		var turn := -1.0 if flipped else 1.0
		_canvas.draw_texture_rect_region(sheet, Rect2(left * PX, roundf(y) * PX, keep * PX * turn, tall), Rect2(0, from, keep, rows))
		_canvas.draw_texture_rect_region(sheet, Rect2(right * PX, roundf(y) * PX, keep * PX * turn, tall), Rect2(240 - keep, from, keep, rows))
		right += keep
		flipped = not flipped


## One row of a sheet's edge, drawn out to both sides and over `rows` rows.
func _stretch_sides(sheet: Texture2D, from: int, rows: int, y: float, high: float = 0.0) -> void:
	if not _wide:
		return
	var span := _span()
	var tall := (high if high > 0.0 else float(rows)) * PX
	_canvas.draw_texture_rect_region(sheet, Rect2(span.x * PX, roundf(y) * PX, (-30.0 - span.x) * PX, tall), Rect2(0, from, 1, rows))
	_canvas.draw_texture_rect_region(sheet, Rect2(210.0 * PX, roundf(y) * PX, (span.y - 210.0) * PX, tall), Rect2(239, from, 1, rows))


## One of the cats of cats.png with its feet at (x, y).
func _cat(look: int, pose: int, x: float, y: float, tint := Color.WHITE) -> void:
	_art(SHEETS["cats"], 64, 72, pose, look, x - 32, y - 68, tint)


func _small(what: int, x: float, y: float, alpha := 1.0) -> void:
	_art(SHEETS["fx"], 24, 24, what, 0, x, y, Color(1, 1, 1, alpha))


## Notes (and hearts) floating up from around y.
func _paint_notes(kinds: Array, xs: Array, y: float) -> void:
	for i in range(xs.size()):
		var k := fposmod(_time * 0.5 + float(i) / float(xs.size()), 1.0)
		_small(kinds[i % kinds.size()], xs[i] - 12.0 + sin(k * 9.0) * 3.0, y - k * 40.0, 1.0 - k * k)


# --- The top of the screen -------------------------------------------------------------------------

func _layer() -> Control:
	var c := Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(c)
	return c


func _build_hud() -> void:
	_home_button = UITheme.make_icon_button("home")
	_home_button.pressed.connect(_on_home_pressed)
	add_child(_home_button)
	_help_button = UITheme.make_icon_button("question")
	_help_button.pressed.connect(_on_help_pressed)
	add_child(_help_button)
	_music_button = MusicButton.make_icon()
	add_child(_music_button)
	_leaderboard_button = LeaderboardButton.make_icon(mode)
	_leaderboard_button.closed.connect(_catch_up_music)
	add_child(_leaderboard_button)
	_score_label = _hud_label("0", 60, Color.WHITE, 16)
	_challenge_label = _hud_label("", 26, Color.WHITE, 10)
	_challenge_label.visible = false


func _hud_label(text: String, font_size: int, color: Color, outline: int) -> Label:
	var lbl := UITheme.make_label(text, font_size, color, true, outline, UITheme.OUTLINE_DARK)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(lbl)
	return lbl


## A rounded bar with a fill, `make_bar()["fill"]` being the part that shrinks.
func _make_bar(font_size: int) -> Dictionary:
	var back := Panel.new()
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	back.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color("#24143C"), Color.WHITE, 16, 4))
	add_child(back)
	var fill := Panel.new()
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	back.add_child(fill)
	var text := UITheme.make_label("", font_size, Color.WHITE, true, 10, UITheme.OUTLINE_DARK)
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	text.set_anchors_preset(Control.PRESET_FULL_RECT)
	back.add_child(text)
	return {"back": back, "fill": fill, "text": text}


func _set_bar(bar: Dictionary, value: float, color: Color) -> void:
	var back: Panel = bar["back"]
	var fill: Panel = bar["fill"]
	var room := back.size - Vector2(14.0, 14.0)
	fill.position = Vector2(7.0, 7.0)
	fill.size = Vector2(maxf(room.x * clampf(value, 0.0, 1.0), 0.0), room.y)
	fill.visible = value > 0.0
	if bar.get("color") != color:
		bar["color"] = color
		fill.add_theme_stylebox_override("panel", UITheme.make_panel_style(color, color, 10, 0))


func _face_rect() -> TextureRect:
	var r := TextureRect.new()
	r.texture = AtlasTexture.new()
	(r.texture as AtlasTexture).atlas = SHEETS["fx"]
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.size = Vector2(72.0, 72.0)
	add_child(r)
	return r


func _set_face(face: TextureRect, what: int) -> void:
	(face.texture as AtlasTexture).region = Rect2(24 * what, 0, 24, 24)


func _layout() -> void:
	if not is_inside_tree() or _tutorial_layer == null:
		return
	var vp := get_viewport()
	var screen := get_viewport_rect().size
	var above := UITheme.get_safe_top(vp) + AdManager.get_banner_height_in_viewport(vp)
	var top := above + 20.0
	_inset = ceili(above / PX)
	_foot = ceili(UITheme.get_safe_bottom(vp) / PX)
	_tall = ceili(screen.y / PX)
	_home_button.position = Vector2(24.0, top)
	_help_button.position = Vector2(116.0, top)
	_music_button.position = Vector2(208.0, top)
	_compact = _tall - _inset < 340
	var middle := 370.0 if _compact else maxf(screen.x * 0.5, 500.0)
	_score_label.position = Vector2(middle - 190.0, top - 6.0 if _compact else top - 12.0)
	_score_label.size = Vector2(380.0, 80.0)
	_gauge_at = Vector2(minf(screen.x - 24.0, 740.0) - 134.0, top + 40.0) if _compact else Vector2(middle, top + 100.0)
	_challenge_label.position = Vector2(40.0, top + 140.0)
	_challenge_label.size = Vector2(screen.x - 80.0, 36.0)
	_wide = WideLayout.is_wide(vp)
	if _wide:
		_compact = false
		_put_score(screen.x - 24.0 - SIDE_W * 0.5, top)
	_leaderboard_button.place(top, screen.x if _wide else 0.0)
	_banner.position = Vector2(30.0, screen.y * 0.5)
	_banner.size = Vector2(screen.x - 60.0, 220.0)
	_place()


## The score with the gauge and the goal under it, around middle (for wide screens).
func _put_score(middle: float, top: float) -> void:
	_score_label.position = Vector2(middle - 190.0, top - 12.0)
	_score_label.size = Vector2(380.0, 80.0)
	_gauge_at = Vector2(middle, top + 100.0)
	_challenge_label.position = Vector2(middle - SIDE_W * 0.5, top + 136.0)
	_challenge_label.size = Vector2(SIDE_W, 36.0)


# --- How-to card ---------------------------------------------------------------------------------

func _build_tutorial() -> void:
	_tutorial_layer = _overlay()
	_tutorial_card = _card(_tutorial_layer, 640.0)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 18)
	_tutorial_card.add_child(col)
	var title := UITheme.make_label(Loc.t("jumble.tut_title"), 44, Color.WHITE, true, 14, UITheme.ORANGE_SHADOW)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(title)
	for row: Array in _tutorial_rows():
		col.add_child(_tutorial_row(row[0], Loc.t(row[1])))
	var ok := Button.new()
	ok.custom_minimum_size = Vector2(0.0, 90.0)
	UITheme.style_primary_button(ok)
	UITheme.set_button_content(ok, "play", Loc.t("jumble.tut_ok"), 32, Color.WHITE, UITheme.GREEN_SHADOW.darkened(0.2), 32.0)
	ok.pressed.connect(close_tutorial)
	col.add_child(ok)


## A picture put together from pieces of sheets: [sheet, region, where in the picture], on the dark of
## the games' stages.
func _picture(w: int, h: int, pieces: Array) -> Control:
	const ZOOM := 3.0
	var patch := Panel.new()
	patch.clip_contents = true
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#3E2468")
	style.set_corner_radius_all(18)
	patch.add_theme_stylebox_override("panel", style)
	patch.custom_minimum_size = Vector2(w, h) * ZOOM
	for p: Array in pieces:
		var at := AtlasTexture.new()
		at.atlas = p[0]
		at.region = p[1]
		var t := TextureRect.new()
		t.texture = at
		t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.position = Vector2(p[2]) * ZOOM
		t.size = (p[1] as Rect2).size * ZOOM
		patch.add_child(t)
	return patch


func _overlay() -> Control:
	var layer := _layer()
	layer.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.visible = false
	var dim := ColorRect.new()
	dim.color = Color(0.08, 0.04, 0.16, 0.6)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(dim)
	return layer


func _card(layer: Control, width: float) -> PanelContainer:
	var center := PopupCenter.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(center)
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(width, 0.0)
	card.add_theme_stylebox_override("panel", UITheme.make_card_style(UITheme.CARD_WHITE, UITheme.CARD_SHADOW, 34, 28, 24, 9))
	center.add_child(card)
	return card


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


func open_tutorial() -> void:
	_tutorial_layer.visible = true
	_pop(_tutorial_card)


func close_tutorial() -> void:
	AudioManager.play_click()
	_tutorial_layer.visible = false
	SaveManager.set_festival_tutorial_seen(mode, true)
	_catch_up_music()
	if clock <= 0.0:
		_announce()


## The song played on while the run stood still: back to where the run is.
func _catch_up_music() -> void:
	if not _over and FestivalSongs.SONGS.has(mode):
		AudioManager.seek_music(fposmod(clock + AudioManager.music_latency(), FestivalSongs.length(mode)))


func is_tutorial_open() -> bool:
	return _tutorial_layer != null and _tutorial_layer.visible


# --- End of the run ------------------------------------------------------------------------------

func _build_over_card() -> void:
	_over_layer = _overlay()
	_over_card = _card(_over_layer, 560.0)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 14)
	_over_card.add_child(col)
	var title := UITheme.make_label(Loc.t(_over_key()), 46, Color.WHITE, true, 16, UITheme.ORANGE_SHADOW)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(title)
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
	var again := Button.new()
	again.custom_minimum_size = Vector2(0.0, 92.0)
	UITheme.style_primary_button(again)
	UITheme.set_button_content(again, "restart", Loc.t("game.restart"), 32, Color.WHITE, UITheme.GREEN_SHADOW.darkened(0.2), 32.0)
	again.pressed.connect(_on_again_pressed)
	col.add_child(again)
	var home := Button.new()
	home.custom_minimum_size = Vector2(0.0, 80.0)
	UITheme.style_secondary_button(home)
	UITheme.set_button_content(home, "home", Loc.t("game.home"), 28, UITheme.TEXT_DARK, Color(0, 0, 0, 0), 30.0)
	home.pressed.connect(_on_home_pressed)
	col.add_child(LeaderboardButton.row_with(home, mode))


## Pay out, leave the end on screen for a moment, then show the summary card.
func _end_run() -> void:
	_over = true
	AudioManager.set_music_speed(1.0)
	AudioManager.play_game_over()
	_banner.text = Loc.t(_over_key())
	_banner.visible = true
	_pop(_banner)
	var score := current_score()
	SaveManager.record_run(0)
	var cash := Economy.award_run(score, mode)
	var best := SaveManager.try_update_high_score(score, mode as GameMode.Mode)
	var lines := _over_lines()
	lines.append(Loc.t("game.cash_earned", [UITheme.format_number(cash)]))
	var challenge_line := _resolve_challenge(score)
	if not challenge_line.is_empty():
		lines.append(challenge_line)
	DailyMissions.record_run(mode, score)
	for text in DailyMissions.take_completed():
		lines.append(Loc.t("missions.done_line", [text]))
	_best_badge.visible = best
	_over_score.text = UITheme.format_number(score)
	_over_info.text = "\n".join(lines) + "\n" + Loc.t("game.final_best", [UITheme.format_number(SaveManager.get_high_score(mode as GameMode.Mode))])
	if not has_meta("instant"):  # Tests don't wait.
		var ended := _run_id
		await get_tree().create_timer(LAST_LOOK).timeout
		if not is_inside_tree() or _run_id != ended:
			return
	_banner.visible = false
	_over_layer.visible = true
	_pop(_over_card)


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


# --- Small effects -------------------------------------------------------------------------------

## A word that floats up from a place in the picture.
func _float_text(text: String, at: Vector2, font_size: int, color: Color, life: float = 0.7) -> void:
	var lbl := UITheme.make_label(text, font_size, color, true, 14, UITheme.OUTLINE_DARK)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fx.add_child(lbl)
	lbl.size = lbl.get_combined_minimum_size()
	lbl.position = _to_screen(at) - lbl.size * 0.5
	lbl.position.x = clampf(lbl.position.x, 12.0, maxf(size.x - lbl.size.x - 12.0, 12.0))
	var tw := lbl.create_tween()
	tw.tween_property(lbl, "position:y", lbl.position.y - 50.0, life).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.2)
	tw.tween_callback(lbl.queue_free)


func _punch(node: Control) -> void:
	node.pivot_offset = node.size * 0.5
	var tw := node.create_tween()
	tw.tween_property(node, "scale", Vector2(1.15, 1.15), 0.08)
	tw.tween_property(node, "scale", Vector2.ONE, 0.15)


func _pop(card: Control) -> void:
	card.pivot_offset = card.size * 0.5
	card.scale = Vector2(0.75, 0.75)
	card.create_tween().tween_property(card, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


# --- Buttons -------------------------------------------------------------------------------------

func _on_help_pressed() -> void:
	AudioManager.play_click()
	if not _over:
		open_tutorial()


func _on_again_pressed() -> void:
	AudioManager.play_click()
	start_run()


func _on_home_pressed() -> void:
	AudioManager.play_click()
	SceneManager.forest_challenge = {}
	SceneManager.selected_mode = GameMode.Mode.MERGE
	SceneManager.goto_scene_with_loading(SceneManager.HOME_SCENE, Loc.t("load.home"))
