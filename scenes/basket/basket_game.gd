extends Control

## Fruit Basket: the Apple Orchard's catching game (rules in BasketRound).
## A cat runs along the ground with a basket on its head. Drag anywhere (or use the arrow keys) to
## move it under the falling fruit, and keep it clear of the bombs. A fruit on the ground or a bomb
## in the basket costs one of 3 hearts; the run ends with the last one and pays cash like the other
## mini-games.
## The first time it's played a short how-to card opens (the game waits); the "?" button opens it
## again any time.
## A forest challenge from Merge Mode (SceneManager.forest_challenge with mode BASKET) shows its
## target under the score and settles at the end of the run, like the other mini-games.
## Everything is built in code; the .tscn is only the root node. Art: tools/generate_basket_assets.gd.

const JumbleGame := preload("res://scenes/jumble/jumble_game.gd")
const FRUITS := preload("res://assets/match3/fruits.png")
const CATCHER := preload("res://assets/basket/catcher.png")
const BASKET_BACK := preload("res://assets/basket/basket_back.png")
const BOMB := preload("res://assets/basket/bomb.png")
const CANOPY := preload("res://assets/basket/canopy.png")
const HILLS := preload("res://assets/basket/hills.png")
const GRASS := preload("res://assets/basket/grass.png")
const CLOUD := preload("res://assets/basket/cloud.png")

const PX := 3.0  # Screen pixels per source pixel, for everything.
const FEET := Vector2(24.0, 54.0)  # The cat's feet in its frame.
const RIM_Y := 8.0  # The basket's opening in the cat's frame.
const COLUMNS := 8
const VARIANTS := 5
const RUN := 2  # Columns of catcher.png: 0-1 waiting, 2-5 running, 6 happy, 7 hurt.
const HAPPY := 6
const HURT := 7
const MOVE_SPEED := 2600.0  # The cat keeps up with a quick finger.
const KEY_SPEED := 1000.0
const MAX_FIELD := 860.0  # On wide screens the fruit still falls in a strip this wide.
## Where the last few catches lie in the basket, in the cat's frame.
const HEAP := [Vector2(15.0, 5.0), Vector2(33.0, 5.0), Vector2(24.0, 2.0)]
const SKY := Color("#BFEFFF")
const SKY_LOW := Color("#E4F9F2")
const LEAF_DEEP := Color("#2B7440")
const SOIL := Color("#B9784A")

var game := BasketRound.new()
var _over := false
var _started := false
var _cat_x := 360.0
var _target_x := 360.0
var _face_time := 0.0  # Seconds left of the happy or hurt face.
var _face := HAPPY
var _run_time := 0.0
var _time := 0.0
var _variant := 0

var _field_left := 0.0
var _field_right := 720.0
var _ground_y := 1000.0

var _sky: TextureRect
var _clouds: Array[TextureRect] = []
var _hills: TextureRect
var _canopy: TextureRect
var _canopy_fill: ColorRect
var _grass: TextureRect
var _soil: ColorRect
var _world: Control  # Everything that shakes when a bomb goes off.
var _back: Node2D  # The inside of the basket and what's in it.
var _heap: Array[Sprite2D] = [null, null, null]
var _heap_next := 0
var _items_layer: Node2D
var _front: Node2D
var _cat: Sprite2D
var _shadow: Panel
var _sprites := {}  # Item id -> Sprite2D
var _splatter: EdgeSplatter
var _fx: Control
var _flash: ColorRect

var _home_button: Button
var _help_button: Button
var _music_button: MusicButton
var _leaderboard_button: LeaderboardButton
var _score_label: Label
var _streak_label: Label
var _hearts_pill: PanelContainer
var _hearts: Array[TextureRect] = []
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


func _ready() -> void:
	UITheme.apply_to(self)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if int(SceneManager.forest_challenge.get("mode", -1)) == GameMode.Mode.BASKET:
		_challenge = SceneManager.forest_challenge.duplicate()
	_build_world()
	_build_hud()
	_build_over_card()
	_build_tutorial()
	get_viewport().size_changed.connect(_layout)
	AdManager.banner_height_changed.connect(_on_banner_height_changed)
	AdManager.show_banner()
	AudioManager.play_music(GameMode.Mode.BASKET)
	start_run()


func _exit_tree() -> void:
	AudioManager.stop_music(GameMode.Mode.BASKET)
	if AdManager.banner_height_changed.is_connected(_on_banner_height_changed):
		AdManager.banner_height_changed.disconnect(_on_banner_height_changed)
	if is_inside_tree() and get_viewport().size_changed.is_connected(_layout):
		get_viewport().size_changed.disconnect(_layout)


func _on_banner_height_changed(_h: int) -> void:
	_layout()


## A fresh run with 3 hearts (also Play Again), with one of the five cats.
func start_run(seed_value: int = 0) -> void:
	game = BasketRound.new(seed_value)
	_over = false
	_started = false
	_over_layer.visible = false
	_displayed_score = 0.0
	_face_time = 0.0
	_variant = randi() % VARIANTS
	_splatter.clear()
	for s in _sprites.values():
		(s as Node).queue_free()
	_sprites.clear()
	for i in range(_heap.size()):
		if is_instance_valid(_heap[i]):
			_heap[i].queue_free()
		_heap[i] = null
	_heap_next = 0
	_challenge_hit = false
	_challenge_label.visible = not _challenge.is_empty()
	if not _challenge.is_empty():
		_challenge_label.text = Loc.t("forest.goal", [UITheme.format_number(int(_challenge["target"]))])
		_challenge_label.add_theme_color_override("font_color", Color.WHITE)
	_layout()
	_cat_x = (_field_left + _field_right) * 0.5
	_target_x = _cat_x
	_place_cat()
	_refresh_hearts()
	_streak_label.text = ""
	_hint.visible = true
	_hint.modulate.a = 1.0
	if not SaveManager.is_basket_tutorial_seen():
		open_tutorial()


func _process(delta: float) -> void:
	_time += delta
	for i in range(_clouds.size()):
		var c := _clouds[i]
		c.position.x += delta * (8.0 + 5.0 * float(i))
		if c.position.x > size.x + 20.0:
			c.position.x = -float(CLOUD.get_width()) * PX - 20.0
	if not _over and not is_tutorial_open():
		_move_cat(delta)
		for e in game.tick(delta, _cat_x):
			_play_event(e)
		_place_items()
		if game.is_over() and not _over:
			_end_run()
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


# --- The cat ------------------------------------------------------------------------------------

func _input_pad(event: InputEvent) -> void:
	# Touches arrive as mouse events too, so this is a finger dragging or a mouse moving.
	if event is InputEventMouseMotion or (event is InputEventMouseButton and (event as InputEventMouseButton).pressed):
		move_to((event as InputEventMouse).position.x)


## Sends the cat towards x, as far as the field goes.
func move_to(x: float) -> void:
	_target_x = clampf(x, _field_left, _field_right)
	if not _started and not is_tutorial_open():
		_started = true
		var tw := _hint.create_tween()
		tw.tween_interval(1.5)
		tw.tween_property(_hint, "modulate:a", 0.0, 0.5)


func _move_cat(delta: float) -> void:
	var dir := 0.0
	if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A):
		dir -= 1.0
	if Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D):
		dir += 1.0
	if dir != 0.0:
		move_to(_cat_x + dir * KEY_SPEED * delta)
	var before := _cat_x
	_cat_x = move_toward(_cat_x, _target_x, MOVE_SPEED * delta)
	var moved := absf(_cat_x - before)
	_face_time = maxf(_face_time - delta, 0.0)
	var col := 0 if fmod(_time, 0.8) < 0.4 else 1
	if moved > 20.0 * delta:
		_run_time += delta * clampf(moved / delta / 400.0, 0.7, 1.6)
		col = RUN + int(_run_time * 12.0) % 4
	if _face_time > 0.0:
		col = _face
	_cat.frame = _variant * COLUMNS + col
	_place_cat()


func _place_cat() -> void:
	var at := Vector2(roundf(_cat_x), _ground_y)
	_back.position = at
	_front.position = at
	_shadow.position = at + Vector2(-54.0, -12.0)


## A point of the cat's frame, from its feet.
func _in_frame(p: Vector2) -> Vector2:
	return (p - FEET) * PX


func _make_face(face: int, seconds: float) -> void:
	_face = face
	_face_time = seconds
	_cat.frame = _variant * COLUMNS + face
	var squash := Vector2(1.06, 0.94) if face == HAPPY else Vector2(1.12, 0.88)
	for n in [_front, _back]:
		var node := n as Node2D
		node.scale = squash
		node.create_tween().tween_property(node, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


# --- What falls ---------------------------------------------------------------------------------

func _fruit_sprite(kind: int) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = FRUITS
	s.hframes = BasketRound.FRUIT_KINDS
	s.frame = kind
	s.scale = Vector2(PX, PX)
	return s


func _place_items() -> void:
	for item in game.items:
		var s: Sprite2D = _sprites.get(int(item["id"]))
		if s == null:
			continue
		s.position = Vector2(float(item["x"]), roundf(float(item["y"])))
		if bool(item["bomb"]):
			s.frame = int(_time * 10.0) % 2
			s.rotation = sin(_time * 6.0 + float(item["id"])) * 0.12
		else:
			s.rotation = sin(_time * 3.0 + float(item["id"])) * 0.3


func _play_event(e: Dictionary) -> void:
	var item: Dictionary = e["item"]
	var id := int(item["id"])
	if String(e["type"]) == "drop":
		var made: Sprite2D
		if bool(item["bomb"]):
			made = Sprite2D.new()
			made.texture = BOMB
			made.hframes = 2
			made.scale = Vector2(PX, PX)
		else:
			made = _fruit_sprite(int(item["kind"]))
		_items_layer.add_child(made)
		_sprites[id] = made
		_burst(Vector2(float(item["x"]), float(item["y"]) + 20.0), Color("#85D85F"), 6, 90.0)  # Leaves shaken loose.
		return
	var s: Sprite2D = _sprites.get(id)
	_sprites.erase(id)
	var at := Vector2(float(item["x"]), float(item["y"]))
	var juice: Color = JumbleGame.JUICE[int(item["kind"])]
	match String(e["type"]):
		"catch":
			_into_basket(s, at)
			_make_face(HAPPY, 0.35)
			_burst(at, juice, 8, 130.0)
			_float_text("+%d" % int(e["points"]), at - Vector2(0.0, 50.0), 36, UITheme.GOLD)
			AudioManager.play_pop(1.0 + 0.04 * float(mini(game.streak, 15)))
			_punch(_score_label)
			_refresh_streak()
			if game.streak % 10 == 0:
				_splatter.splash(PackedColorArray([juice, juice.lightened(0.2)]), 2 + game.streak / 10)
				AudioManager.try_play_combo_splash(4)
			if bool(e["faster"]):
				_float_text(Loc.t("basket.faster"), Vector2(size.x * 0.5, size.y * 0.42), 56, UITheme.ORANGE, 1.2)
				AudioManager.play_wave_clear()
		"miss":
			s.queue_free()
			_burst(Vector2(at.x, _ground_y), juice, 18, 200.0)
			_float_text(Loc.t("slash.missed"), Vector2(at.x, _ground_y - 90.0), 36, UITheme.DANGER_RED)
			AudioManager.play_heart_loss()
			_make_face(HURT, 0.4)
			_heart_lost()
		"boom":
			s.queue_free()
			_burst(at, Color("#FF8A2E"), 30, 320.0)
			_burst(at, Color("#4A4A52"), 16, 200.0)
			_float_text(Loc.t("slash.boom"), at - Vector2(0.0, 80.0), 52, UITheme.DANGER_RED)
			AudioManager.play_bomb_explode()
			_make_face(HURT, 0.8)
			_shake()
			_heart_lost()
		"dud":
			s.queue_free()
			_burst(Vector2(at.x, _ground_y), Color("#8D94AA"), 10, 110.0)


## The caught fruit drops in with the last few others: the oldest one in its place goes.
func _into_basket(s: Sprite2D, at: Vector2) -> void:
	var slot := _heap_next
	_heap_next = (_heap_next + 1) % HEAP.size()
	if is_instance_valid(_heap[slot]):
		_heap[slot].queue_free()
	_heap[slot] = s
	s.get_parent().remove_child(s)
	_back.add_child(s)
	if slot < HEAP.size() - 1:
		_back.move_child(s, 1)  # Behind the one on top, in front of the basket's inside.
	s.position = at - _back.position
	s.rotation = 0.0
	var to := _in_frame(HEAP[slot])
	var tw := s.create_tween()
	tw.tween_property(s, "position", to + Vector2(0.0, 12.0), 0.07)
	tw.tween_property(s, "position", to, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _refresh_streak() -> void:
	_streak_label.text = Loc.t("basket.streak", [game.streak]) if game.streak >= BasketRound.STREAK_STEP else ""
	if game.streak % BasketRound.STREAK_STEP == 0:
		_punch(_streak_label)


func _refresh_hearts() -> void:
	for i in range(_hearts.size()):
		_hearts[i].modulate = UITheme.DANGER_RED if i < game.hearts else Color(0.35, 0.38, 0.45, 0.35)


func _heart_lost() -> void:
	_refresh_hearts()
	_refresh_streak()
	_punch(_hearts_pill)
	if game.hearts < _hearts.size():
		_punch(_hearts[game.hearts])
	_flash.color = Color(UITheme.DANGER_RED, 0.35)
	_flash.create_tween().tween_property(_flash, "color:a", 0.0, 0.35)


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


func _fill(color: Color) -> ColorRect:
	var r := ColorRect.new()
	r.color = color
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_world.add_child(r)
	return r


func _build_world() -> void:
	var base := ColorRect.new()  # Shows at the edges while the screen shakes.
	base.color = LEAF_DEEP
	base.set_anchors_preset(Control.PRESET_FULL_RECT)
	base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(base)
	_world = Control.new()
	_world.set_anchors_preset(Control.PRESET_FULL_RECT)
	_world.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_world)
	var ramp := Gradient.new()
	ramp.colors = PackedColorArray([SKY, SKY, SKY.lerp(SKY_LOW, 0.5), SKY_LOW])
	ramp.offsets = PackedFloat32Array([0.0, 0.4, 0.55, 0.7])
	ramp.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT  # Flat bands, like the rest.
	var grad := GradientTexture2D.new()
	grad.gradient = ramp
	grad.fill_to = Vector2(0.0, 1.0)
	grad.width = 4
	grad.height = 256
	_sky = TextureRect.new()
	_sky.texture = grad
	_sky.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_sky.stretch_mode = TextureRect.STRETCH_SCALE
	_sky.set_anchors_preset(Control.PRESET_FULL_RECT)
	_sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_world.add_child(_sky)
	for i in range(3):
		var c := _strip(CLOUD)
		c.position = Vector2(40.0 + float(i) * 270.0, 0.0)
		_clouds.append(c)
	_hills = _strip(HILLS)
	_soil = _fill(SOIL)
	_grass = _strip(GRASS)
	_shadow = Panel.new()
	_shadow.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color(0.1, 0.25, 0.1, 0.28), Color(0, 0, 0, 0), 12, 0, 0, 0))
	_shadow.size = Vector2(108.0, 24.0)
	_shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_world.add_child(_shadow)

	_back = Node2D.new()
	_world.add_child(_back)
	var inside := Sprite2D.new()
	inside.texture = BASKET_BACK
	inside.centered = false
	inside.scale = Vector2(PX, PX)
	inside.position = -FEET * PX
	_back.add_child(inside)
	_items_layer = Node2D.new()
	_world.add_child(_items_layer)
	_front = Node2D.new()
	_world.add_child(_front)
	_cat = Sprite2D.new()
	_cat.texture = CATCHER
	_cat.hframes = COLUMNS
	_cat.vframes = VARIANTS
	_cat.centered = false
	_cat.scale = Vector2(PX, PX)
	_cat.position = -FEET * PX
	_front.add_child(_cat)

	# The treetops hang over whatever has only just started falling.
	_canopy_fill = _fill(LEAF_DEEP)
	_canopy = _strip(CANOPY)

	var pad := Control.new()
	pad.set_anchors_preset(Control.PRESET_FULL_RECT)
	pad.mouse_filter = Control.MOUSE_FILTER_STOP
	pad.gui_input.connect(_input_pad)
	add_child(pad)
	_fx = Control.new()
	_fx.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fx)
	_splatter = EdgeSplatter.new()
	add_child(_splatter)
	_flash = ColorRect.new()
	_flash.color = Color(0, 0, 0, 0)
	_flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_flash)


func _build_hud() -> void:
	_home_button = UITheme.make_icon_button("home")
	_home_button.pressed.connect(_on_home_pressed)
	add_child(_home_button)
	_help_button = UITheme.make_icon_button("question")
	_help_button.pressed.connect(_on_help_pressed)
	add_child(_help_button)
	_music_button = MusicButton.make_icon()
	add_child(_music_button)
	_leaderboard_button = LeaderboardButton.make_icon(GameMode.Mode.BASKET)
	add_child(_leaderboard_button)
	_score_label = UITheme.make_label("0", 64, Color.WHITE, true, 16, UITheme.OUTLINE_DARK)
	_score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_score_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_score_label)
	_streak_label = UITheme.make_label("", 28, UITheme.GOLD, true, 10, UITheme.OUTLINE_DARK)
	_streak_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_streak_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_streak_label)
	_hearts_pill = PanelContainer.new()
	_hearts_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hearts_pill.add_theme_stylebox_override("panel", UITheme.make_card_style(UITheme.CARD_WHITE, UITheme.CARD_SHADOW, 24, 14, 12, 6))
	add_child(_hearts_pill)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	_hearts_pill.add_child(row)
	for i in range(BasketRound.HEARTS):
		var heart := PixelIcons.make_rect("heart", 34.0, UITheme.DANGER_RED)
		heart.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(heart)
		_hearts.append(heart)
	_challenge_label = UITheme.make_label("", 26, Color.WHITE, true, 10, UITheme.OUTLINE_DARK)
	_challenge_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_challenge_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_challenge_label.visible = false
	add_child(_challenge_label)
	_hint = UITheme.make_label(Loc.t("basket.hint"), 28, Color.WHITE, true, 10, UITheme.OUTLINE_DARK)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_hint)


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
	_hearts_pill.reset_size()
	_hearts_pill.position = Vector2(screen.x - _hearts_pill.get_combined_minimum_size().x - 24.0, top + 4.0)
	_score_label.position = Vector2(score_x - 130.0, top - 6.0)
	_score_label.size = Vector2(260.0, 80.0)
	_streak_label.position = Vector2(score_x - 200.0, top + 76.0)
	_streak_label.size = Vector2(400.0, 40.0)
	_challenge_label.position = Vector2(40.0, top + 116.0)
	_challenge_label.size = Vector2(screen.x - 80.0, 36.0)

	# The strips repeat sideways; whole screen pixels keep them crisp.
	var wide := ceilf(screen.x / PX)
	var leaves := top + 210.0
	_canopy.size = Vector2(wide, CANOPY.get_height())
	_canopy.position = Vector2(0.0, roundf(leaves - CANOPY.get_height() * PX))
	_canopy_fill.position = Vector2.ZERO
	_canopy_fill.size = Vector2(screen.x, maxf(_canopy.position.y, 0.0) + 2.0)
	# Room under the cat for a thumb, so it isn't in the way.
	_ground_y = roundf(screen.y - bottom - 190.0)
	_grass.size = Vector2(wide, GRASS.get_height())
	_grass.position = Vector2(0.0, _ground_y - 30.0)
	_soil.position = Vector2(0.0, _ground_y + 60.0)
	_soil.size = Vector2(screen.x, maxf(screen.y - _soil.position.y, 0.0))
	_hills.size = Vector2(wide, HILLS.get_height())
	_hills.position = Vector2(0.0, _grass.position.y + 12.0 - HILLS.get_height() * PX)
	for i in range(_clouds.size()):
		_clouds[i].size = CLOUD.get_size()
		_clouds[i].position.y = leaves + 50.0 + [40.0, 150.0, 0.0][i]
	_hint.position = Vector2(60.0, _ground_y + 70.0)
	_hint.size = Vector2(screen.x - 120.0, 80.0)

	var field := minf(screen.x, MAX_FIELD)
	_field_left = (screen.x - field) * 0.5 + 60.0
	_field_right = (screen.x + field) * 0.5 - 60.0
	game.set_field(_field_left, _field_right, leaves - 50.0, _ground_y + (RIM_Y - FEET.y) * PX, _ground_y - 24.0)
	_cat_x = clampf(_cat_x, _field_left, _field_right)
	_target_x = clampf(_target_x, _field_left, _field_right)
	_place_cat()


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
	# 1. Move: the cat with an arrow on each side.
	var move_pic := HBoxContainer.new()
	move_pic.add_theme_constant_override("separation", 4)
	move_pic.add_child(_arrow(PI))
	move_pic.add_child(_pic(CATCHER, Rect2(0.0, 0.0, 48.0, 56.0), 2.5))
	move_pic.add_child(_arrow(0.0))
	col.add_child(_tutorial_row(move_pic, Loc.t("basket.tut_1")))
	# 2. Catch: a few fruits.
	var fruit_pic := HBoxContainer.new()
	fruit_pic.add_theme_constant_override("separation", 0)
	for kind in [8, 6, 9]:
		fruit_pic.add_child(_pic(FRUITS, Rect2(24.0 * float(kind), 0.0, 24.0, 24.0), 2.5))
	col.add_child(_tutorial_row(fruit_pic, Loc.t("basket.tut_2")))
	# 3. Avoid: a bomb, and a heart.
	var bomb_pic := HBoxContainer.new()
	bomb_pic.add_theme_constant_override("separation", 8)
	bomb_pic.add_child(_pic(BOMB, Rect2(0.0, 0.0, 24.0, 24.0), 3.5))
	var heart := PixelIcons.make_rect("heart", 48.0, UITheme.DANGER_RED)
	heart.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bomb_pic.add_child(heart)
	col.add_child(_tutorial_row(bomb_pic, Loc.t("basket.tut_3")))
	var ok := Button.new()
	ok.custom_minimum_size = Vector2(0.0, 90.0)
	UITheme.style_primary_button(ok)
	UITheme.set_button_content(ok, "play", Loc.t("jumble.tut_ok"), 32, Color.WHITE, UITheme.GREEN_SHADOW.darkened(0.2), 32.0)
	ok.pressed.connect(close_tutorial)
	col.add_child(ok)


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
	SaveManager.set_basket_tutorial_seen(true)


func is_tutorial_open() -> bool:
	return _tutorial_layer != null and _tutorial_layer.visible


# --- End of the run -----------------------------------------------------------------------------

func _build_over_card() -> void:
	_over_layer = _overlay()
	_over_card = _card(_over_layer, 560.0)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 14)
	_over_card.add_child(col)
	var title := UITheme.make_label(Loc.t("slash.over"), 48, Color.WHITE, true, 16, UITheme.ORANGE_SHADOW)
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
	col.add_child(LeaderboardButton.row_with(home, GameMode.Mode.BASKET))


## The last heart is gone: pay out, let the bang play, then show the summary card.
func _end_run() -> void:
	_over = true
	AudioManager.play_game_over()
	var score := game.score
	SaveManager.record_run(0)
	var cash := Economy.award_run(score, GameMode.Mode.BASKET)
	var best := SaveManager.try_update_high_score(score, GameMode.Mode.BASKET)
	var lines: Array[String] = [
		Loc.t("basket.caught", [game.caught]),
		Loc.t("basket.best_streak", [game.best_streak]),
		Loc.t("game.cash_earned", [UITheme.format_number(cash)]),
	]
	var challenge_line := _resolve_challenge(score)
	if not challenge_line.is_empty():
		lines.append(challenge_line)
	DailyMissions.record_run(GameMode.Mode.BASKET, score)
	for text in DailyMissions.take_completed():
		lines.append(Loc.t("missions.done_line", [text]))
	_best_badge.visible = best
	_over_score.text = UITheme.format_number(score)
	_over_info.text = "\n".join(lines) + "\n" + Loc.t("game.final_best", [UITheme.format_number(SaveManager.get_high_score(GameMode.Mode.BASKET))])
	if not has_meta("instant"):  # Tests don't wait.
		await get_tree().create_timer(0.7).timeout
		if not is_inside_tree():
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
