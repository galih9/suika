extends Control

## Cake Stack: the Bakery's stacking game (rules in CakeStack).
## Cake layers slide from side to side over a cake on its stand. Tap anywhere (or press space) to
## drop one: what hangs over the edge is cut off and the cake gets narrower, unless the drop is
## perfect. The view climbs with the cake, from the garden up to the stars. The run ends when a
## layer misses; the finished cake is shown whole, and it pays cash like the other mini-games.
## Two of the island's cats sit by the stand and eat what falls off.
## The first time it's played a short how-to card opens (the game waits); the "?" button opens it
## again any time.
## A forest challenge from Merge Mode (SceneManager.forest_challenge with mode CAKE) shows its
## target under the score and settles at the end of the run, like the other mini-games.
## Everything is built in code; the .tscn is only the root node. Art: tools/generate_cake_assets.gd.

const LAYERS := preload("res://assets/cake/layers.png")
const STAND := preload("res://assets/cake/stand.png")
const TABLE := preload("res://assets/cake/table.png")
const TOPPER := preload("res://assets/cake/topper.png")
const HILLS := preload("res://assets/basket/hills.png")
const CLOUD := preload("res://assets/basket/cloud.png")

const PX := 4.0  # Screen pixels per art pixel, for everything.
const LAYER_H := 16
const STEP := 15  # From one layer to the next: their dark lines overlap.
const HOVER := 7.0  # How far above the cake the sliding layer is.
const LINE := Color("#4A2A2E")
const TABLE_Y := 12.0  # The back edge of the table, below the top of the stand.
const CAT_X := 71.0
const CAT_Y := 25.0
const TAP_GAP := 0.15  # A second tap this soon after a drop is a slip of the finger.
const SCRAP_GRAVITY := 420.0
## The sky at some heights (in layers): the top of the screen, then the bottom.
const SKIES := [
	[0.0, Color("#BFEFFF"), Color("#E9FAF4")],
	[12.0, Color("#8FD3F7"), Color("#D8F3FF")],
	[18.0, Color("#A9B8F2"), Color("#FFE4DC")],
	[24.0, Color("#F9A98F"), Color("#FFE3A8")],
	[36.0, Color("#7B5FB8"), Color("#F29BB0")],
	[50.0, Color("#232A5C"), Color("#5A4C9A")],
]
const SKY_BANDS := 6
const STARS := 46

var game := CakeStack.new()
var _over := false
var _time := 0.0
var _since_drop := 1.0
var _cam := 0.0  # How far the view has climbed, in screen pixels.
var _zoom := 1.0
var _base_y := 960.0  # Where the top of the stand is on the screen before the view climbs.
var _hills_y := 700.0
var _clouds_y := 200.0

var _world: Control  # Everything that shakes.
var _bands: Array[ColorRect] = []
var _stars: Control
var _clouds: Array[TextureRect] = []
var _hills: TextureRect
var _stage: Node2D  # The table and the cake, in art pixels from the middle of the stand's top.
var _cake: Node2D
var _moving: Sprite2D
var _scraps: Array[Dictionary] = []  # {"sprite", "vel", "spin", "side"}
var _cats: Array[Sprite2D] = []
var _cat_mood: Array[Dictionary] = [{}, {}]  # {"mood": "happy" | "eat" | "sad", "left": seconds}
var _splatter: EdgeSplatter
var _fx: Control

var _home_button: Button
var _help_button: Button
var _music_button: MusicButton
var _leaderboard_button: LeaderboardButton
var _score_label: Label
var _streak_label: Label
var _height_pill: PanelContainer
var _height_label: Label
var _challenge_label: Label
var _hint: Label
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

static var _art: Image


func _ready() -> void:
	UITheme.apply_to(self)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if int(SceneManager.forest_challenge.get("mode", -1)) == GameMode.Mode.CAKE:
		_challenge = SceneManager.forest_challenge.duplicate()
	_build_world()
	_build_hud()
	_build_over_card()
	_build_tutorial()
	get_viewport().size_changed.connect(_layout)
	AdManager.banner_height_changed.connect(_on_banner_height_changed)
	AdManager.show_banner()
	AudioManager.play_music(GameMode.Mode.CAKE)
	start_run()


func _exit_tree() -> void:
	AudioManager.stop_music(GameMode.Mode.CAKE)
	if AdManager.banner_height_changed.is_connected(_on_banner_height_changed):
		AdManager.banner_height_changed.disconnect(_on_banner_height_changed)
	if is_inside_tree() and get_viewport().size_changed.is_connected(_layout):
		get_viewport().size_changed.disconnect(_layout)


func _on_banner_height_changed(_h: int) -> void:
	_layout()


## A fresh cake (also Play Again).
func start_run(seed_value: int = 0) -> void:
	game = CakeStack.new(seed_value)
	_over = false
	_over_layer.visible = false
	_displayed_score = 0.0
	_since_drop = 1.0
	_cam = 0.0
	_zoom = 1.0
	_splatter.clear()
	for n in _cake.get_children():
		n.queue_free()
	for s in _scraps:
		(s["sprite"] as Node).queue_free()
	_scraps.clear()
	_cat_mood = [{}, {}]
	_challenge_hit = false
	_challenge_label.visible = not _challenge.is_empty()
	if not _challenge.is_empty():
		_challenge_label.text = Loc.t("forest.goal", [UITheme.format_number(int(_challenge["target"]))])
		_challenge_label.add_theme_color_override("font_color", Color.WHITE)
	_put_layer(game.top(), 0)
	_show_moving()
	_streak_label.text = ""
	_height_label.text = "0"
	_hint.visible = true
	_hint.modulate.a = 1.0
	_layout()
	if not SaveManager.is_cake_tutorial_seen():
		open_tutorial()


func _process(delta: float) -> void:
	_time += delta
	_since_drop += delta
	if not _over and not is_tutorial_open():
		game.tick(delta)
		_place_moving()
	if not _over:
		_cam = lerpf(_cam, _cam_target(), minf(delta * 6.0, 1.0))
	_move_scraps(delta)
	_animate_cats(delta)
	for i in range(_clouds.size()):
		var c := _clouds[i]
		c.position.x += delta * (8.0 + 5.0 * float(i))
		if c.position.x > size.x + 20.0:
			c.position.x = -float(CLOUD.get_width()) * PX - 20.0
	_place_view()
	if absf(_displayed_score - float(game.score)) > 0.5:
		_displayed_score = lerpf(_displayed_score, float(game.score), minf(delta * 10.0, 1.0))
	else:
		_displayed_score = float(game.score)
	_score_label.text = UITheme.format_number(roundi(_displayed_score))
	if not _challenge.is_empty() and not _challenge_hit and game.score >= int(_challenge["target"]):
		_challenge_hit = true
		_challenge_label.text = Loc.t("forest.goal_reached")
		_challenge_label.add_theme_color_override("font_color", UITheme.GOLD)
		_punch(_challenge_label)


# --- Dropping -----------------------------------------------------------------------------------

func _input_pad(event: InputEvent) -> void:
	# Touches arrive as mouse events too.
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			drop()


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key != null and key.pressed and not key.echo and (key.keycode == KEY_SPACE or key.keycode == KEY_ENTER):
		drop()


## Drops the sliding layer on the cake.
func drop() -> void:
	if _over or is_tutorial_open() or _since_drop < TAP_GAP:
		return
	_since_drop = 0.0
	var e := game.drop()
	var from_y := _moving.position.y
	if not (e["scrap"] as Dictionary).is_empty():
		_throw_scrap(e["scrap"], int(e["side"]), from_y)
	if String(e["type"]) == "miss":
		_moving.visible = false
		AudioManager.play_heart_loss()
		_set_mood("sad", 2.0)
		_shake()
		_end_run()
		return
	var index := game.layers.size() - 1
	var layer: Dictionary = e["layer"]
	var s := _put_layer(layer, index)
	var rest := s.position.y
	s.position.y = from_y
	var tw := s.create_tween()
	tw.tween_property(s, "position:y", rest, 0.07).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	var mid := Vector2(float(layer["x"]) + float(layer["w"]) * 0.5, rest + 4.0)
	var at := _to_screen(mid)
	var icing := icing_color(int(layer["flavour"]))
	if String(e["type"]) == "perfect":
		s.modulate = Color(1.9, 1.9, 1.9)
		tw.parallel().tween_property(s, "modulate", Color.WHITE, 0.35)
		for side in [0.0, float(layer["w"])]:
			_burst(_to_screen(Vector2(float(layer["x"]) + side, rest + 8.0)), UITheme.GOLD, 9, 170.0)
		_float_text(Loc.t("cake.perfect"), at - Vector2(0.0, 110.0), 46, UITheme.GOLD)
		AudioManager.play_pop(1.0 + 0.08 * float(mini(game.streak, 10)))
		_set_mood("happy", 0.8)
		if game.streak % 5 == 0:
			_splatter.splash(PackedColorArray([icing, icing.lightened(0.3)]), 2 + game.streak / 5)
			AudioManager.try_play_combo_splash(4)
	else:
		var edge := float(layer["x"]) + (float(layer["w"]) if int(e["side"]) > 0 else 0.0)
		_burst(_to_screen(Vector2(edge, rest + 8.0)), icing, 8, 120.0)
		_float_text("+%d" % int(e["points"]), at - Vector2(0.0, 100.0), 34, Color.WHITE)
		AudioManager.play_slice()
	if bool(e["faster"]):
		_float_text(Loc.t("basket.faster"), Vector2(size.x * 0.5, size.y * 0.62), 56, UITheme.ORANGE, 1.2)
		AudioManager.play_wave_clear()
	_height_label.text = str(game.height)
	_height_pill.reset_size()
	_punch(_height_pill)
	_streak_label.text = Loc.t("cake.streak", [game.streak]) if game.streak >= 2 else ""
	if game.streak >= 2:
		_punch(_streak_label)
	if game.height == 1:
		_hint.create_tween().tween_property(_hint, "modulate:a", 0.0, 0.4)
	_show_moving()


## The art of one piece of a layer: cut out of its flavour's strip, with a dark line down both ends
## and the light coming from the left.
static func layer_texture(piece: Dictionary) -> ImageTexture:
	if _art == null:
		_art = LAYERS.get_image()
		if _art.is_compressed():
			_art.decompress()
		_art.convert(Image.FORMAT_RGBA8)
	var w := int(piece["w"])
	var img := _art.get_region(Rect2i(int(piece["from"]), int(piece["flavour"]) * LAYER_H, w, LAYER_H))
	for y in range(LAYER_H):
		if w > 5 and y > 0 and y < LAYER_H - 1:
			img.set_pixel(1, y, img.get_pixel(1, y).lightened(0.25))
			img.set_pixel(w - 2, y, img.get_pixel(w - 2, y).darkened(0.12))
		img.set_pixel(0, y, LINE if y > 0 else Color(LINE, 0.0))
		img.set_pixel(w - 1, y, LINE if y > 0 else Color(LINE, 0.0))
	return ImageTexture.create_from_image(img)


static func icing_color(flavour: int) -> Color:
	if _art == null:
		layer_texture({"x": 0, "w": 8, "flavour": 0, "from": 0})
	return _art.get_pixel(3, flavour * LAYER_H + 2)


func _put_layer(piece: Dictionary, index: int) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = layer_texture(piece)
	s.centered = false
	s.position = Vector2(float(piece["x"]), float(-STEP * (index + 1)))
	_cake.add_child(s)
	return s


func _show_moving() -> void:
	_moving.texture = layer_texture(game.moving)
	_moving.visible = true
	_moving.modulate.a = 0.0
	_moving.create_tween().tween_property(_moving, "modulate:a", 1.0, 0.12)
	_place_moving()


func _place_moving() -> void:
	_moving.position = Vector2(roundf(float(game.moving["x"]) * PX) / PX, float(-STEP * (game.layers.size() + 1)) - HOVER)


# --- What falls off -----------------------------------------------------------------------------

func _throw_scrap(piece: Dictionary, side: int, y: float) -> void:
	var s := Sprite2D.new()
	s.texture = layer_texture(piece)
	s.position = Vector2(float(piece["x"]) + float(piece["w"]) * 0.5, y + float(LAYER_H) * 0.5)
	_stage.add_child(s)
	_scraps.append({"sprite": s, "vel": Vector2(38.0 * float(side), -30.0), "spin": 2.6 * float(side), "side": side})


func _move_scraps(delta: float) -> void:
	for scrap in _scraps.duplicate():
		var s: Sprite2D = scrap["sprite"]
		var vel: Vector2 = scrap["vel"]
		vel.y += SCRAP_GRAVITY * delta
		# Falls next to the cat on that side, not past it.
		if absf(s.position.x) > CAT_X - 12.0:
			vel.x = 0.0
		scrap["vel"] = vel
		s.position += vel * delta
		s.rotation += float(scrap["spin"]) * delta
		if s.position.y >= CAT_Y - 8.0:
			_scraps.erase(scrap)
			_burst(_to_screen(s.position), Color("#F2C278"), 12, 150.0)
			s.queue_free()
			if not _over:
				_cat_mood[0 if int(scrap["side"]) < 0 else 1] = {"mood": "eat", "left": 1.4}


# --- The cats -----------------------------------------------------------------------------------

func _set_mood(mood: String, seconds: float) -> void:
	for i in range(_cat_mood.size()):
		if String(_cat_mood[i].get("mood", "")) != "eat" or mood == "sad":
			_cat_mood[i] = {"mood": mood, "left": seconds}


func _animate_cats(delta: float) -> void:
	for i in range(_cats.size()):
		var mood: Dictionary = _cat_mood[i]
		if not mood.is_empty():
			mood["left"] = float(mood["left"]) - delta
			if float(mood["left"]) <= 0.0:
				_cat_mood[i] = {}
				mood = {}
		var sheet: Texture2D = MergeCustomers.ACTIONS
		var col := MergeCustomers.SITTING
		match String(mood.get("mood", "")):
			"happy":
				col = MergeCustomers.SMILE
			"sad":
				col = MergeCustomers.LOOK_DOWN
			"eat":
				sheet = MergeCustomers.MEALS
				col = MergeCustomers.CHEW_1 if fmod(_time, 0.3) < 0.15 else MergeCustomers.CHEW_2
			_:
				# Watches the cake grow, with a swish of the tail and a blink now and then.
				var idle: Array = [-1, -1, MergeCustomers.TAIL_OUT, MergeCustomers.TAIL_UP, MergeCustomers.TAIL_OUT, -1, -1, MergeCustomers.BLINK]
				col = idle[int(_time / 0.22 + float(i) * 3.0) % idle.size()]
				if col < 0:
					sheet = MergeCustomers.PLAY
					col = MergeCustomers.LOOK_UP
		var s := _cats[i]
		s.texture = sheet
		s.frame = int(s.get_meta("variant")) * MergeCustomers.COLUMNS + col


# --- The view ------------------------------------------------------------------------------------

## High enough to keep the sliding layer a bit above the middle of the screen.
func _cam_target() -> float:
	var y := _base_y - float(STEP * (game.layers.size() + 1)) * PX
	return maxf(size.y * 0.45 - y, 0.0)


func _to_screen(at: Vector2) -> Vector2:
	return _stage.position + at * _stage.scale.x


func _place_view() -> void:
	_stage.position = Vector2(roundf(size.x * 0.5), roundf(_base_y + _cam))
	_stage.scale = Vector2(PX, PX) * _zoom
	_hills.position.y = roundf(_hills_y + _cam)
	var up := _cam / (float(STEP) * PX)
	# Clouds pass by at half the speed and come round again from the top, up to the night sky.
	for i in range(_clouds.size()):
		var c := _clouds[i]
		c.position.y = roundf(fposmod(_clouds_y + [40.0, 190.0, 330.0][i] + _cam * 0.5 + 120.0, size.y + 240.0) - 120.0)
		c.modulate.a = 1.0 - 0.75 * clampf((up - 24.0) / 20.0, 0.0, 1.0)
	_stars.modulate.a = clampf((up - 28.0) / 16.0, 0.0, 1.0)
	var i := 0
	while i < SKIES.size() - 2 and up > float(SKIES[i + 1][0]):
		i += 1
	var k := clampf((up - float(SKIES[i][0])) / (float(SKIES[i + 1][0]) - float(SKIES[i][0])), 0.0, 1.0)
	var high: Color = (SKIES[i][1] as Color).lerp(SKIES[i + 1][1], k)
	var low: Color = (SKIES[i][2] as Color).lerp(SKIES[i + 1][2], k)
	for b in range(_bands.size()):
		_bands[b].color = high.lerp(low, float(b) / float(_bands.size() - 1))


func _shake() -> void:
	var tw := _world.create_tween()
	for i in range(6):
		var far := 14.0 * (1.0 - float(i) / 6.0)
		tw.tween_property(_world, "position", Vector2(randf_range(-far, far), randf_range(-far, far)), 0.04)
	tw.tween_property(_world, "position", Vector2.ZERO, 0.04)


# --- Building the screen ------------------------------------------------------------------------

func _strip(tex: Texture2D) -> TextureRect:
	var t := TextureRect.new()
	t.texture = tex
	t.stretch_mode = TextureRect.STRETCH_TILE
	t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.scale = Vector2(PX, PX)
	_world.add_child(t)
	return t


## A sprite of the stage that repeats `tex` over w x h art pixels, its top edge in the middle at y.
func _cloth(tex: Texture2D, w: float, h: float, y: float) -> void:
	var s := Sprite2D.new()
	s.texture = tex
	s.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	s.region_enabled = true
	s.region_rect = Rect2(0.0, 0.0, w, h)
	s.centered = false
	s.position = Vector2(-w * 0.5, y)
	_stage.add_child(s)


func _build_world() -> void:
	_world = Control.new()
	_world.set_anchors_preset(Control.PRESET_FULL_RECT)
	_world.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_world)
	for i in range(SKY_BANDS):
		var r := ColorRect.new()
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_world.add_child(r)
		_bands.append(r)
	_stars = Control.new()
	_stars.set_anchors_preset(Control.PRESET_FULL_RECT)
	_stars.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_world.add_child(_stars)
	for i in range(STARS):
		var star := ColorRect.new()
		star.color = [Color("#FFFFFF"), Color("#FFF3B0"), Color("#C9D6FF")][i % 3]
		star.size = Vector2(PX, PX) * (2.0 if i % 6 == 0 else 1.0)
		star.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_stars.add_child(star)
	for i in range(3):
		var c := _strip(CLOUD)
		c.size = CLOUD.get_size()
		c.position.x = 30.0 + float(i) * 270.0
		_clouds.append(c)
	_hills = _strip(HILLS)

	_stage = Node2D.new()
	_world.add_child(_stage)
	# The tablecloth, then more of its checks for when the view pulls back.
	var checks := TABLE.get_image()
	if checks.is_compressed():
		checks.decompress()
	checks = checks.get_region(Rect2i(0, 36, 48, 60))
	_cloth(ImageTexture.create_from_image(checks), 48.0 * 40.0, 60.0 * 30.0, TABLE_Y + 96.0)
	_cloth(TABLE, 48.0 * 40.0, 96.0, TABLE_Y)
	for side in [-1.0, 1.0]:
		var cat := Sprite2D.new()
		cat.texture = MergeCustomers.ACTIONS
		cat.hframes = MergeCustomers.COLUMNS
		cat.vframes = MergeCustomers.VARIANTS
		cat.centered = false
		cat.flip_h = side > 0.0
		cat.position = Vector2(CAT_X * side, CAT_Y) - MergeCustomers.FRAME_ANCHOR
		cat.set_meta("variant", randi_range(0, 1) if side < 0.0 else randi_range(2, 4))
		_stage.add_child(cat)
		_cats.append(cat)
	var stand := Sprite2D.new()
	stand.texture = STAND
	stand.centered = false
	stand.position = Vector2(-44.0, 0.0)
	_stage.add_child(stand)
	_cake = Node2D.new()
	_stage.add_child(_cake)
	_moving = Sprite2D.new()
	_moving.centered = false
	_stage.add_child(_moving)

	var pad := Control.new()
	pad.set_anchors_preset(Control.PRESET_FULL_RECT)
	pad.mouse_filter = Control.MOUSE_FILTER_STOP
	pad.gui_input.connect(_input_pad)
	add_child(pad)
	_splatter = EdgeSplatter.new()
	add_child(_splatter)
	_fx = Control.new()
	_fx.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fx)


func _build_hud() -> void:
	_home_button = UITheme.make_icon_button("home")
	_home_button.focus_mode = Control.FOCUS_NONE  # Space drops a layer, it mustn't press a button.
	_home_button.pressed.connect(_on_home_pressed)
	add_child(_home_button)
	_help_button = UITheme.make_icon_button("question")
	_help_button.focus_mode = Control.FOCUS_NONE
	_help_button.pressed.connect(_on_help_pressed)
	add_child(_help_button)
	_music_button = MusicButton.make_icon()
	add_child(_music_button)
	_leaderboard_button = LeaderboardButton.make_icon(GameMode.Mode.CAKE)
	add_child(_leaderboard_button)
	_score_label = _hud_label("0", 64, Color.WHITE, 16)
	_streak_label = _hud_label("", 28, UITheme.GOLD, 10)
	_height_pill = PanelContainer.new()
	_height_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_height_pill.add_theme_stylebox_override("panel", UITheme.make_card_style(UITheme.CARD_WHITE, UITheme.CARD_SHADOW, 24, 14, 12, 6))
	add_child(_height_pill)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	_height_pill.add_child(row)
	row.add_child(_layer_pic(0, 20, 2.0))
	_height_label = UITheme.make_label("0", 34, UITheme.TEXT_DARK, true)
	_height_label.custom_minimum_size = Vector2(44.0, 0.0)
	_height_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	row.add_child(_height_label)
	_challenge_label = _hud_label("", 26, Color.WHITE, 10)
	_challenge_label.visible = false
	_hint = _hud_label(Loc.t("cake.hint"), 32, Color.WHITE, 12)
	_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


func _hud_label(text: String, font_size: int, color: Color, outline: int) -> Label:
	var lbl := UITheme.make_label(text, font_size, color, true, outline, UITheme.OUTLINE_DARK)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(lbl)
	return lbl


## A piece of cake layer for the HUD and the how-to card.
func _layer_pic(flavour: int, w: int, px: float) -> TextureRect:
	return _pic(layer_texture({"w": w, "flavour": flavour, "from": 0}), Rect2(0.0, 0.0, float(w), float(LAYER_H)), px)


func _layout() -> void:
	if not is_inside_tree() or _tutorial_layer == null:
		return
	var vp := get_viewport()
	var screen := get_viewport_rect().size
	var top := UITheme.get_safe_top(vp) + AdManager.get_banner_height_in_viewport(vp) + 20.0
	var bottom := UITheme.get_safe_bottom(vp)
	_home_button.position = Vector2(24.0, top)
	_help_button.position = Vector2(116.0, top)
	_music_button.position = Vector2(208.0, top)
	# In the middle of the screen, unless that would put a long score under the buttons.
	var score_x := maxf(screen.x * 0.5, 422.0)
	_leaderboard_button.place(top, score_x - 130.0)
	_height_pill.reset_size()
	_height_pill.position = Vector2(screen.x - _height_pill.get_combined_minimum_size().x - 24.0, top + 4.0)
	_score_label.position = Vector2(score_x - 130.0, top - 6.0)
	_score_label.size = Vector2(260.0, 80.0)
	_streak_label.position = Vector2(score_x - 200.0, top + 76.0)
	_streak_label.size = Vector2(400.0, 40.0)
	_challenge_label.position = Vector2(40.0, top + 116.0)
	_challenge_label.size = Vector2(screen.x - 80.0, 36.0)

	var tall := ceilf(screen.y / float(_bands.size()))
	for i in range(_bands.size()):
		# A little over the edges, for when the screen shakes.
		_bands[i].position = Vector2(-20.0, tall * float(i) - (20.0 if i == 0 else 0.0))
		_bands[i].size = Vector2(screen.x + 40.0, tall + 20.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7  # The same sky every time.
	for i in range(_stars.get_child_count()):
		var star := _stars.get_child(i) as ColorRect
		star.position = Vector2(rng.randf() * screen.x, rng.randf() * screen.y).snappedf(PX)
	_base_y = roundf(screen.y - bottom - 290.0)
	_clouds_y = top + 150.0
	_hills.size = Vector2(ceilf(screen.x / PX) + 10.0, HILLS.get_height())
	_hills.position.x = -20.0
	_hills_y = _base_y + (TABLE_Y + 3.0) * PX - float(HILLS.get_height()) * PX
	_hint.position = Vector2(60.0, _base_y + 170.0)
	_hint.size = Vector2(screen.x - 120.0, 90.0)
	_place_view()


# --- How-to card --------------------------------------------------------------------------------

func _build_tutorial() -> void:
	_tutorial_layer = _overlay()
	_tutorial_card = _card(_tutorial_layer, 620.0)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 18)
	_tutorial_card.add_child(col)
	var title := UITheme.make_label(Loc.t("jumble.tut_title"), 44, Color.WHITE, true, 14, UITheme.ORANGE_SHADOW)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(title)
	# 1. Drop: a layer sliding between two arrows, over the cake.
	var slide := HBoxContainer.new()
	slide.alignment = BoxContainer.ALIGNMENT_CENTER
	slide.add_theme_constant_override("separation", 4)
	slide.add_child(_arrow(PI))
	slide.add_child(_layer_pic(1, 44, 2.5))
	slide.add_child(_arrow(0.0))
	col.add_child(_tutorial_row(_stack_pic([slide, _layer_pic(0, 44, 2.5)], 10), Loc.t("cake.tut_1")))
	# 2. Cut: a layer with its overhang coming off.
	var cut := HBoxContainer.new()
	cut.add_theme_constant_override("separation", 10)
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(30.0, 0.0)
	cut.add_child(gap)
	cut.add_child(_layer_pic(2, 34, 2.5))
	cut.add_child(_layer_pic(2, 10, 2.5))
	col.add_child(_tutorial_row(_stack_pic([cut, _layer_pic(0, 44, 2.5)], -2), Loc.t("cake.tut_2")))
	# 3. Perfect: three layers exactly on top of each other, and the strawberry.
	var berry := _pic(TOPPER, Rect2(0.0, 0.0, 16.0, 16.0), 2.5)
	berry.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(_tutorial_row(_stack_pic([berry, _layer_pic(5, 44, 2.5), _layer_pic(3, 44, 2.5), _layer_pic(0, 44, 2.5)], -2), Loc.t("cake.tut_3")))
	var ok := Button.new()
	ok.custom_minimum_size = Vector2(0.0, 90.0)
	UITheme.style_primary_button(ok)
	UITheme.set_button_content(ok, "play", Loc.t("jumble.tut_ok"), 32, Color.WHITE, UITheme.GREEN_SHADOW.darkened(0.2), 32.0)
	ok.pressed.connect(close_tutorial)
	col.add_child(ok)


func _stack_pic(rows: Array, separation: int) -> Control:
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", separation)
	for r in rows:
		(r as Control).size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		col.add_child(r)
	return col


func _overlay() -> Control:
	var layer := Control.new()
	layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.visible = false
	add_child(layer)
	var dim := ColorRect.new()
	dim.color = Color(0.05, 0.12, 0.08, 0.55)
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


func _pic(sheet: Texture2D, region: Rect2, px: float) -> TextureRect:
	var at := AtlasTexture.new()
	at.atlas = sheet
	at.region = region
	var t := TextureRect.new()
	t.texture = at
	t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = region.size * px
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return t


## A small orange arrow in a plain holder (containers reset their children's rotation).
func _arrow(angle: float) -> Control:
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(30.0, 30.0)
	holder.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var r := PixelIcons.make_rect("play", 30.0, UITheme.ORANGE)
	r.size = Vector2(30.0, 30.0)
	r.pivot_offset = Vector2(15.0, 15.0)
	r.rotation = angle
	holder.add_child(r)
	return holder


func open_tutorial() -> void:
	_tutorial_layer.visible = true
	_pop(_tutorial_card)


func close_tutorial() -> void:
	AudioManager.play_click()
	_tutorial_layer.visible = false
	SaveManager.set_cake_tutorial_seen(true)


func is_tutorial_open() -> bool:
	return _tutorial_layer != null and _tutorial_layer.visible


# --- End of the run -----------------------------------------------------------------------------

func _build_over_card() -> void:
	_over_layer = _overlay()
	_over_card = _card(_over_layer, 560.0)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 14)
	_over_card.add_child(col)
	var title := UITheme.make_label(Loc.t("cake.over"), 48, Color.WHITE, true, 16, UITheme.ORANGE_SHADOW)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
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
	col.add_child(LeaderboardButton.row_with(home, GameMode.Mode.CAKE))


## A layer missed: pay out, show the whole cake with a strawberry on top, then the summary card.
func _end_run() -> void:
	_over = true
	AudioManager.play_game_over()
	var score := game.score
	SaveManager.record_run(0)
	var cash := Economy.award_run(score, GameMode.Mode.CAKE)
	var best := SaveManager.try_update_high_score(score, GameMode.Mode.CAKE)
	var lines: Array[String] = [
		Loc.t("cake.layers", [game.height]),
		Loc.t("cake.best_streak", [game.best_streak]),
		Loc.t("game.cash_earned", [UITheme.format_number(cash)]),
	]
	var challenge_line := _resolve_challenge(score)
	if not challenge_line.is_empty():
		lines.append(challenge_line)
	DailyMissions.record_run(GameMode.Mode.CAKE, score)
	for text in DailyMissions.take_completed():
		lines.append(Loc.t("missions.done_line", [text]))
	_best_badge.visible = best
	_over_score.text = UITheme.format_number(score)
	_over_info.text = "\n".join(lines) + "\n" + Loc.t("game.final_best", [UITheme.format_number(SaveManager.get_high_score(GameMode.Mode.CAKE))])
	_streak_label.text = ""
	if not has_meta("instant"):  # Tests don't wait.
		await _show_cake()
		if not is_inside_tree() or not _over:
			return
	_over_layer.visible = true
	_pop(_over_card)


## Pulls the view back until the whole cake fits, and puts the strawberry on it.
func _show_cake() -> void:
	await get_tree().create_timer(0.6).timeout
	if not is_inside_tree():
		return
	var room := _base_y - _streak_label.position.y - 40.0
	var fit := clampf(room / (float(STEP * game.layers.size() + 20) * PX), 0.2, 1.0)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(self, "_cam", 0.0, 0.9).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(self, "_zoom", fit, 0.9).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	await tw.finished
	if not is_inside_tree():
		return
	var last := game.top()
	var berry := Sprite2D.new()
	berry.texture = TOPPER
	var rest := Vector2(float(last["x"]) + float(last["w"]) * 0.5, float(-STEP * game.layers.size()) - 7.0)
	berry.position = rest - Vector2(0.0, 40.0)
	_cake.add_child(berry)
	_set_mood("happy", 6.0)
	var drop_tw := berry.create_tween()
	drop_tw.tween_property(berry, "position", rest, 0.4).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	await get_tree().create_timer(0.4).timeout
	if not is_inside_tree():
		return
	AudioManager.play_unlock()
	_burst(_to_screen(rest), UITheme.GOLD, 18, 240.0)
	await get_tree().create_timer(0.9).timeout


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


# --- Small effects ------------------------------------------------------------------------------

func _burst(at: Vector2, color: Color, count: int, speed: float) -> void:
	var b := PixelBurst.new()
	b.color = color
	b.count = count
	b.speed = speed
	b.position = at
	_fx.add_child(b)


func _float_text(text: String, pos: Vector2, font_size: int, color: Color, life: float = 0.7) -> void:
	var lbl := UITheme.make_label(text, font_size, color, true, 12, UITheme.OUTLINE_DARK)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fx.add_child(lbl)
	lbl.size = lbl.get_combined_minimum_size()
	# Kept on screen when it happens at an edge.
	lbl.position = pos - lbl.size * 0.5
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


# --- Buttons ------------------------------------------------------------------------------------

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
