extends Control

## Banana Boat Dash: the Boat Shop's endless run (rules in BoatDash).
## A cat rides a banana boat up a river of three lanes, seen from above. Swipe left or right, tap a
## side of the screen or use the arrow keys (or A and D) to switch lanes, away from rocks and other
## cats on banana boats. One crash ends the run: the cat flies overboard and paddles about in a
## panic, then the summary comes up. A run pays cash like the other mini-games.
## The first time it's played a short how-to card opens (the game waits); the "?" button opens it
## again any time.
## A forest challenge from Merge Mode (SceneManager.forest_challenge with mode BOAT) shows its
## target under the score and settles at the end of the run, like the other mini-games.
## Everything is built in code; the .tscn is only the root node. Art: tools/generate_boat_assets.gd.

const BOATS := preload("res://assets/boat/boats.png")
const SWIM := preload("res://assets/boat/swim.png")
const ROCKS := preload("res://assets/boat/rocks.png")
const WAKE := preload("res://assets/boat/wake.png")
const SPLASH := preload("res://assets/boat/splash.png")
const WATER := preload("res://assets/boat/water.png")
const SHORE := preload("res://assets/boat/shore.png")
const PROPS := preload("res://assets/boat/props.png")

const PX := 4.0  # Screen pixels per art pixel, for everything.
const LANE_W := BoatDash.LANE * PX
const CATS := 5  # Rows of boats.png and swim.png.
## Columns of boats.png: two frames each way, the leans, and so on.
const BOAT_COLUMNS := 8
const LEAN_LEFT := 2
const LEAN_RIGHT := 3
const COMING := 4
const STARTLED := 6
const EMPTY := 7
const SWIM_COLUMNS := 5
const FLYING := 4
const ROCK_COLUMNS := 2
const SPLASH_FRAMES := 5
const STERN := 30.0  # From the middle of a boat to its end, in art pixels.
const SHORE_WATER := 38.0  # Columns of shore.png beyond the lanes.
const GRASS := Color("#7ACB55")
const PROP_GAP := 230.0  # Art pixels between two palms or parasols on a bank.
const SWIPE := 36.0  # How far a finger has to slide.
const FLIGHT_TIME := 0.6
const PANIC_TIME := 2.2  # How long the cat has the screen to itself before the summary.
const PANIC_SPAN := 58.0  # How far it paddles to and fro.

var game := BoatDash.new()
var _over := false
var _time := 0.0
var _cat := 0
var _last_cat := -1
var _me_y := 1000.0

var _world: Control  # Everything that shakes.
var _grass: Array[ColorRect] = []
var _water: TextureRect
var _shores: Array[TextureRect] = []
var _wake_layer: Node2D
var _things: Node2D  # Rocks and boats, the ones further up behind.
var _prop_layer: Node2D
var _props: Array[Sprite2D] = []
var _views := {}  # Obstacle id -> {"sprite", "wake" (boats only), "cat", "obstacle"}
var _me: Sprite2D
var _my_wake: Sprite2D
var _swimmer: Sprite2D
var _swim_at := Vector2.ZERO
var _swim_time := -1.0  # Seconds in the water, or below 0 while it isn't.
var _splatter: EdgeSplatter
var _fx: Control
var _press := Vector2.ZERO
var _pressed := false
var _swiped := false

var _home_button: Button
var _help_button: Button
var _music_button: MusicButton
var _score_label: Label
var _metres_label: Label
var _challenge_label: Label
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


func _ready() -> void:
	UITheme.apply_to(self)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if int(SceneManager.forest_challenge.get("mode", -1)) == GameMode.Mode.BOAT:
		_challenge = SceneManager.forest_challenge.duplicate()
	_build_world()
	_build_hud()
	_build_over_card()
	_build_tutorial()
	get_viewport().size_changed.connect(_layout)
	AdManager.banner_height_changed.connect(_on_banner_height_changed)
	AdManager.show_banner()
	AudioManager.play_music(GameMode.Mode.BOAT)
	start_run()


func _exit_tree() -> void:
	AudioManager.stop_music(GameMode.Mode.BOAT)
	if AdManager.banner_height_changed.is_connected(_on_banner_height_changed):
		AdManager.banner_height_changed.disconnect(_on_banner_height_changed)
	if is_inside_tree() and get_viewport().size_changed.is_connected(_layout):
		get_viewport().size_changed.disconnect(_layout)


func _on_banner_height_changed(_h: int) -> void:
	_layout()


## A fresh run with another cat (also Play Again).
func start_run(seed_value: int = 0) -> void:
	game = BoatDash.new(seed_value)
	_over = false
	_over_layer.visible = false
	_displayed_score = 0.0
	_pressed = false
	_splatter.clear()
	for id in _views.keys():
		_drop_view(id)
	for n in _fx.get_children():
		n.queue_free()
	_cat = (_last_cat + 1 + randi() % (CATS - 1)) % CATS if _last_cat >= 0 else randi() % CATS
	_last_cat = _cat
	if is_instance_valid(_swimmer):
		_swimmer.queue_free()
	_swimmer = null
	_swim_time = -1.0
	_new_boat()
	_challenge_hit = false
	_challenge_label.visible = not _challenge.is_empty()
	if not _challenge.is_empty():
		_challenge_label.text = Loc.t("forest.goal", [UITheme.format_number(int(_challenge["target"]))])
		_challenge_label.add_theme_color_override("font_color", Color.WHITE)
	_layout()
	if not SaveManager.is_boat_tutorial_seen():
		open_tutorial()


func _process(delta: float) -> void:
	_time += delta
	if not _over and not is_tutorial_open():
		for e in game.tick(delta):
			match String(e["type"]):
				"faster":
					_float_text(Loc.t("basket.faster"), Vector2(size.x * 0.5, _me_y - 330.0), 56, UITheme.ORANGE, 1.2)
					AudioManager.play_wave_clear()
				"crash":
					_crash(e["obstacle"])
	_draw_world()
	if _swim_time >= 0.0:
		_panic(delta)
	var score := game.score()
	if absf(_displayed_score - float(score)) > 0.5:
		_displayed_score = lerpf(_displayed_score, float(score), minf(delta * 10.0, 1.0))
	else:
		_displayed_score = float(score)
	_score_label.text = UITheme.format_number(roundi(_displayed_score))
	_metres_label.text = "%s m" % UITheme.format_number(game.metres())
	if not _challenge.is_empty() and not _challenge_hit and score >= int(_challenge["target"]):
		_challenge_hit = true
		_challenge_label.text = Loc.t("forest.goal_reached")
		_challenge_label.add_theme_color_override("font_color", UITheme.GOLD)
		_punch(_challenge_label)


# --- Steering -----------------------------------------------------------------------------------

func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	if key.keycode == KEY_LEFT or key.keycode == KEY_A:
		steer(-1)
	elif key.keycode == KEY_RIGHT or key.keycode == KEY_D:
		steer(1)


## A swipe counts as soon as the finger has slid far enough, and may go on into the next lane. A
## press that never slides is a tap on that side of the screen.
func _on_pad_input(event: InputEvent) -> void:
	# Touches arrive as mouse events too.
	var button := event as InputEventMouseButton
	if button != null and button.button_index == MOUSE_BUTTON_LEFT:
		if button.pressed:
			_pressed = true
			_swiped = false
			_press = button.position
		elif _pressed:
			_pressed = false
			if not _swiped:
				steer(-1 if button.position.x < size.x * 0.5 else 1)
		return
	var motion := event as InputEventMouseMotion
	if motion == null or not _pressed:
		return
	var slid := motion.position.x - _press.x
	# Once it has switched, the next lane takes a longer slide, so one flick is one lane.
	if absf(slid) >= (SWIPE if not _swiped else SWIPE * 3.0):
		_swiped = true
		_press = motion.position
		steer(-1 if slid < 0.0 else 1)


## Off to the next lane, to the left (-1) or right (1).
func steer(way: int) -> void:
	if _over or is_tutorial_open() or not game.steer(way):
		return
	AudioManager.play_whoosh()


# --- The river ----------------------------------------------------------------------------------

func _lane_x(lane: float) -> float:
	return size.x * 0.5 + (lane - 1.0) * LANE_W


func _new_boat() -> void:
	for old in [_me, _my_wake]:
		if is_instance_valid(old):
			old.queue_free()
	_me = _sprite(BOATS, BOAT_COLUMNS, CATS)
	_things.add_child(_me)
	_my_wake = _sprite(WAKE, 2, 1)
	_wake_layer.add_child(_my_wake)


func _sprite(tex: Texture2D, columns: int, rows: int) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = tex
	s.hframes = columns
	s.vframes = rows
	s.scale = Vector2(PX, PX)
	return s


## Puts everything where the rules say it is.
func _draw_world() -> void:
	var flow := game.travelled * PX
	_water.position.y = fposmod(flow, float(WATER.get_height()) * PX) - float(WATER.get_height()) * PX - 40.0
	for shore in _shores:
		shore.position.y = fposmod(flow, float(SHORE.get_height()) * PX) - float(SHORE.get_height()) * PX - 40.0
	_draw_props()
	var step := int(_time / 0.16) % 2
	for o in game.obstacles:
		if not _views.has(int(o["id"])):
			_add_view(o)
	for id in _views.keys():
		var view: Dictionary = _views[id]
		var o: Dictionary = view["obstacle"]
		var y := _me_y - game.ahead(o) * PX
		if y > size.y + 200.0:
			_drop_view(id)
			continue
		var s: Sprite2D = view["sprite"]
		s.position = Vector2(_lane_x(float(o["lane"])), y)
		s.visible = y > -200.0
		if int(o["kind"]) == BoatDash.ROCK:
			s.frame = int(o["look"]) * ROCK_COLUMNS + int(_time / 0.45) % 2
			continue
		if not bool(view["startled"]):
			s.frame = int(view["cat"]) * BOAT_COLUMNS + COMING + step
		var wake: Sprite2D = view["wake"]
		wake.position = s.position - Vector2(0.0, (STERN + 10.0) * PX)
		wake.frame = step
		wake.visible = s.visible and not _over
	if _over:
		return
	_me.position = Vector2(_lane_x(game.x), _me_y)
	var turn := float(game.lane) - game.x
	var frame := step
	if absf(turn) > 0.15:
		frame = LEAN_LEFT if turn < 0.0 else LEAN_RIGHT
	_me.frame = _cat * BOAT_COLUMNS + frame
	_my_wake.position = _me.position + Vector2(0.0, (STERN + 10.0) * PX)
	_my_wake.frame = step


func _add_view(o: Dictionary) -> void:
	var view := {"obstacle": o, "cat": 0, "startled": false}
	if int(o["kind"]) == BoatDash.ROCK:
		view["sprite"] = _sprite(ROCKS, ROCK_COLUMNS, BoatDash.ROCK_LOOKS)
	else:
		view["sprite"] = _sprite(BOATS, BOAT_COLUMNS, CATS)
		view["cat"] = (_cat + 1 + int(o["id"]) % (CATS - 1)) % CATS  # Never the player's own cat.
		var wake := _sprite(WAKE, 2, 1)
		wake.flip_v = true
		view["wake"] = wake
		_wake_layer.add_child(wake)
	_things.add_child(view["sprite"])
	_things.move_child(view["sprite"], 0)
	_views[int(o["id"])] = view


func _drop_view(id: int) -> void:
	var view: Dictionary = _views[id]
	(view["sprite"] as Node).queue_free()
	if view.has("wake"):
		(view["wake"] as Node).queue_free()
	_views.erase(id)


## Palms and parasols on both banks, in turns. Each has its place along the river, so there's no list
## to keep: the sprites are moved to the places now in sight.
func _draw_props() -> void:
	var top := (_me_y + 160.0) / PX  # Art pixels in sight ahead of the boat.
	var first := floori((game.travelled + top) / PROP_GAP)
	for i in range(_props.size()):
		var n := first - i
		var s := _props[i]
		var left := posmod(n, 2) == 0
		s.frame = 1 if posmod(n * 7, 5) == 0 else 0
		var off := LANE_W * 1.5 + 84.0 + float(posmod(n * 37, 5)) * 8.0
		s.position = Vector2(size.x * 0.5 + (-off if left else off), _me_y - (float(n) * PROP_GAP - game.travelled) * PX)
		s.flip_h = not left


# --- Overboard ----------------------------------------------------------------------------------

## The boat hits something: it spins off, and the cat flies out and lands in the water.
func _crash(o: Dictionary) -> void:
	var hit := _me.position
	var side := 1.0 if game.lane == 0 or (game.lane == 1 and _cat % 2 == 0) else -1.0
	_shake()
	AudioManager.play_concrete_crush()
	_splash_at(hit - Vector2(0.0, 90.0), 1.0)
	_burst(hit - Vector2(0.0, 90.0), Color("#E6F9FF"), 18, 300.0)
	if int(o["kind"]) == BoatDash.BOAT and _views.has(int(o["id"])):
		var view: Dictionary = _views[int(o["id"])]
		view["startled"] = true
		var other: Sprite2D = view["sprite"]
		other.frame = int(view["cat"]) * BOAT_COLUMNS + STARTLED
	_my_wake.visible = false
	_me.frame = _cat * BOAT_COLUMNS + EMPTY
	var tw := _me.create_tween().set_parallel(true)
	tw.tween_property(_me, "position", hit + Vector2(-side * 70.0, 70.0), 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(_me, "rotation", -side * PI * 0.5, 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	_swim_at = Vector2(_lane_x(clampf(game.x + side, 0.4, 1.6)), minf(hit.y + 40.0, size.y - 130.0))
	_swimmer = _sprite(SWIM, SWIM_COLUMNS, CATS)
	_swimmer.frame = _cat * SWIM_COLUMNS + FLYING
	_swimmer.position = hit
	_world.add_child(_swimmer)
	var fly := _swimmer.create_tween()
	fly.tween_method(_fly.bind(hit, side), 0.0, 1.0, FLIGHT_TIME)
	fly.tween_callback(_fall_in)
	_end_run()


## In an arc, head over heels. It turns in quarters, so its pixels stay straight.
func _fly(k: float, from: Vector2, side: float) -> void:
	_swimmer.position = from.lerp(_swim_at, k) - Vector2(0.0, sin(k * PI) * 260.0)
	_swimmer.rotation = side * PI * 0.5 * float(int(k * 4.0) % 4)
	_swimmer.scale = Vector2.ONE * PX * (1.0 + 0.25 * sin(k * PI))


func _fall_in() -> void:
	_swimmer.rotation = 0.0
	_swimmer.scale = Vector2(PX, PX)
	_swimmer.position = _swim_at
	_swim_time = 0.0
	_splash_at(_swim_at, 1.4)
	_burst(_swim_at, Color("#E6F9FF"), 16, 260.0)
	AudioManager.play_splash()


## Paddling for its life, to and fro on the spot.
func _panic(delta: float) -> void:
	var before := int(_swim_time / 0.45)
	_swim_time += delta
	_swimmer.frame = _cat * SWIM_COLUMNS + int(_swim_time / 0.09) % 4
	# There and back, turning round sharply, with a bob for every stroke.
	var way := pingpong(_swim_time / 0.55 + 0.5, 1.0) * 2.0 - 1.0
	_swimmer.position = _swim_at + Vector2(way * PANIC_SPAN, roundf(sin(_swim_time * 17.0)) * PX)
	if int(_swim_time / 0.45) > before:
		var paw := Vector2(60.0 if int(_swim_time / 0.45) % 2 == 0 else -60.0, 10.0)
		_burst(_swimmer.position + paw, Color("#E6F9FF"), 6, 150.0)
		if _swim_time < PANIC_TIME:
			AudioManager.play_paddle()


func _splash_at(at: Vector2, big: float) -> void:
	var s := _sprite(SPLASH, SPLASH_FRAMES, 1)
	s.offset = Vector2(0.0, -10.0)  # The ring is in the lower part of the picture.
	s.position = at
	s.scale *= big
	_fx.add_child(s)
	var tw := s.create_tween()
	for i in range(SPLASH_FRAMES):
		tw.tween_callback(s.set_frame.bind(i))
		tw.tween_interval(0.08)
	tw.tween_callback(s.queue_free)


func _shake() -> void:
	var tw := _world.create_tween()
	for i in range(8):
		var far := 20.0 * (1.0 - float(i) / 8.0)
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


func _mirrored(tex: Texture2D) -> ImageTexture:
	var img := tex.get_image()
	if img.is_compressed():
		img.decompress()
	img.flip_x()
	return ImageTexture.create_from_image(img)


func _build_world() -> void:
	_world = Control.new()
	_world.set_anchors_preset(Control.PRESET_FULL_RECT)
	_world.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_world)
	_water = _strip(WATER)
	# Grass out to the edges of a wide screen, then the banks.
	for i in range(2):
		var grass := ColorRect.new()
		grass.color = GRASS
		grass.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_world.add_child(grass)
		_grass.append(grass)
	_shores = [_strip(SHORE), _strip(_mirrored(SHORE))]
	_wake_layer = Node2D.new()
	_world.add_child(_wake_layer)
	_things = Node2D.new()
	_world.add_child(_things)
	_prop_layer = Node2D.new()
	_world.add_child(_prop_layer)
	for i in range(4):
		var s := _sprite(PROPS, 2, 1)
		_prop_layer.add_child(s)
		_props.append(s)
	var pad := Control.new()
	pad.name = "Pad"
	pad.set_anchors_preset(Control.PRESET_FULL_RECT)
	pad.mouse_filter = Control.MOUSE_FILTER_STOP
	pad.gui_input.connect(_on_pad_input)
	add_child(pad)
	_splatter = EdgeSplatter.new()
	add_child(_splatter)
	_fx = Control.new()
	_fx.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fx)


func _build_hud() -> void:
	_home_button = UITheme.make_icon_button("home")
	_home_button.pressed.connect(_on_home_pressed)
	add_child(_home_button)
	_help_button = UITheme.make_icon_button("question")
	_help_button.pressed.connect(_on_help_pressed)
	add_child(_help_button)
	_music_button = MusicButton.make_icon()
	add_child(_music_button)
	_score_label = _hud_label("0", 64, Color.WHITE, 16)
	_metres_label = _hud_label("", 28, UITheme.GOLD, 10)
	_challenge_label = _hud_label("", 26, Color.WHITE, 10)
	_challenge_label.visible = false


func _hud_label(text: String, font_size: int, color: Color, outline: int) -> Label:
	var lbl := UITheme.make_label(text, font_size, color, true, outline, UITheme.OUTLINE_DARK)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(lbl)
	return lbl


func _layout() -> void:
	if not is_inside_tree() or _tutorial_layer == null:
		return
	var vp := get_viewport()
	var screen := get_viewport_rect().size
	var top := UITheme.get_safe_top(vp) + AdManager.get_banner_height_in_viewport(vp) + 20.0
	var bottom := screen.y - UITheme.get_safe_bottom(vp)
	_home_button.position = Vector2(24.0, top)
	_help_button.position = Vector2(116.0, top)
	_music_button.position = Vector2(208.0, top)
	# In the middle of the screen, unless that would put a long score under the buttons.
	var score_x := maxf(screen.x * 0.5, 422.0)
	_score_label.position = Vector2(score_x - 130.0, top - 6.0)
	_score_label.size = Vector2(260.0, 80.0)
	_metres_label.position = Vector2(score_x - 200.0, top + 76.0)
	_metres_label.size = Vector2(400.0, 40.0)
	_challenge_label.position = Vector2(40.0, top + 116.0)
	_challenge_label.size = Vector2(screen.x - 80.0, 36.0)

	# The boat has some water behind it, so its wake shows and a thumb fits below it.
	_me_y = roundf(bottom - 290.0)
	# Everything goes a little over the edges, for when the screen shakes.
	var tall := ceilf(screen.y / PX) + 30.0
	var left := screen.x * 0.5 - LANE_W * 1.5
	_water.position.x = left - LANE_W
	_water.size = Vector2(BoatDash.LANE * 5.0, tall + float(WATER.get_height()))
	var shore_w := SHORE_WATER * PX
	_shores[0].position.x = left - shore_w
	_shores[1].position.x = screen.x - left + shore_w - float(SHORE.get_width()) * PX
	for shore in _shores:
		shore.size = Vector2(SHORE.get_width(), tall + float(SHORE.get_height()))
	var edge := maxf(left - shore_w, 0.0) + 40.0
	_grass[0].position = Vector2(-40.0, -40.0)
	_grass[1].position = Vector2(screen.x - edge + 40.0, -40.0)
	for grass in _grass:
		grass.size = Vector2(edge, screen.y + 80.0)
		grass.visible = left > shore_w
	_draw_world()


# --- How-to card --------------------------------------------------------------------------------

func _build_tutorial() -> void:
	_tutorial_layer = _overlay()
	_tutorial_card = _card(_tutorial_layer, 640.0)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 18)
	_tutorial_card.add_child(col)
	var title := UITheme.make_label(Loc.t("jumble.tut_title"), 44, Color.WHITE, true, 14, UITheme.ORANGE_SHADOW)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(title)
	# 1. The boat, leaning left and right.
	col.add_child(_tutorial_row(_on_water([[BOATS, Rect2(40.0 * LEAN_LEFT, 0.0, 40.0, 64.0)], [BOATS, Rect2(40.0 * LEAN_RIGHT, 0.0, 40.0, 64.0)]]), Loc.t("boat.tut_1")))
	# 2. What to stay clear of.
	col.add_child(_tutorial_row(_on_water([[ROCKS, Rect2(0.0, 0.0, 48.0, 40.0)], [BOATS, Rect2(40.0 * COMING, 64.0 * 3.0, 40.0, 64.0)]]), Loc.t("boat.tut_2")))
	# 3. What happens otherwise.
	col.add_child(_tutorial_row(_on_water([[SWIM, Rect2(0.0, 0.0, 40.0, 40.0)]]), Loc.t("boat.tut_3")))
	var ok := Button.new()
	ok.custom_minimum_size = Vector2(0.0, 90.0)
	UITheme.style_primary_button(ok)
	UITheme.set_button_content(ok, "play", Loc.t("jumble.tut_ok"), 32, Color.WHITE, UITheme.GREEN_SHADOW.darkened(0.2), 32.0)
	ok.pressed.connect(close_tutorial)
	col.add_child(ok)


## Pictures side by side on a patch of water: their foam wouldn't show on the white card.
func _on_water(pictures: Array) -> Control:
	var patch := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#4DB4DE")
	style.set_corner_radius_all(18)
	style.set_content_margin_all(8.0)
	patch.add_theme_stylebox_override("panel", style)
	patch.custom_minimum_size = Vector2(196.0, 0.0)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 0)
	patch.add_child(row)
	for p in pictures:
		row.add_child(_pic(p[0], p[1], 2.0))
	return patch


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
	var center := CenterContainer.new()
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


func open_tutorial() -> void:
	_tutorial_layer.visible = true
	_pop(_tutorial_card)


func close_tutorial() -> void:
	AudioManager.play_click()
	_tutorial_layer.visible = false
	SaveManager.set_boat_tutorial_seen(true)


func is_tutorial_open() -> bool:
	return _tutorial_layer != null and _tutorial_layer.visible


# --- End of the run -----------------------------------------------------------------------------

func _build_over_card() -> void:
	_over_layer = _overlay()
	_over_card = _card(_over_layer, 560.0)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 14)
	_over_card.add_child(col)
	var title := UITheme.make_label(Loc.t("boat.over"), 48, Color.WHITE, true, 16, UITheme.ORANGE_SHADOW)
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
	col.add_child(home)


## The crash: pay out, let the cat have its moment, then show the summary card.
func _end_run() -> void:
	_over = true
	AudioManager.play_game_over()
	var score := game.score()
	SaveManager.record_run(0)
	var cash := Economy.award_run(score)
	var best := SaveManager.try_update_high_score(score, GameMode.Mode.BOAT)
	var lines: Array[String] = [
		Loc.t("boat.distance", [UITheme.format_number(game.metres())]),
		Loc.t("boat.dodged", [game.passed]),
		Loc.t("game.cash_earned", [UITheme.format_number(cash)]),
	]
	var challenge_line := _resolve_challenge(score)
	if not challenge_line.is_empty():
		lines.append(challenge_line)
	DailyMissions.record_run(GameMode.Mode.BOAT, score)
	for text in DailyMissions.take_completed():
		lines.append(Loc.t("missions.done_line", [text]))
	_best_badge.visible = best
	_over_score.text = UITheme.format_number(score)
	_over_info.text = "\n".join(lines) + "\n" + Loc.t("game.final_best", [UITheme.format_number(SaveManager.get_high_score(GameMode.Mode.BOAT))])
	if not has_meta("instant"):  # Tests don't wait.
		var ended := game
		await get_tree().create_timer(FLIGHT_TIME + PANIC_TIME).timeout
		if not is_inside_tree() or game != ended:
			return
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
