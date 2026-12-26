extends Control

## Café Rush: the Cat Café's serving game (rules in CafeRush).
## Up to three cats wait at the counter, each with its order in a bubble: the dish, what goes in it
## and how much patience is left. Tapping an ingredient at the bottom (or its number key, 1 to 9)
## adds it to the order of the chosen cat, whose bubble is yellow; tapping another cat chooses that
## one. A cat that waits too long walks off and costs a heart; the run ends with the last of the 3
## and pays cash like the other mini-games.
## The first time it's played a short how-to card opens (the game waits); the "?" button opens it
## again any time.
## A forest challenge from Merge Mode (SceneManager.forest_challenge with mode CAFE) shows its
## target under the score and settles at the end of the run, like the other mini-games.
## Everything is built in code; the .tscn is only the root node. Art: tools/generate_cafe_assets.gd.

const GUESTS := preload("res://assets/cafe/guests.png")
const INGREDIENTS := preload("res://assets/cafe/ingredients.png")
const DISHES := preload("res://assets/cafe/dishes.png")
const WALL := preload("res://assets/cafe/wall.png")
const COUNTER := preload("res://assets/cafe/counter.png")
const DECOR := preload("res://assets/cafe/decor.png")
const BUNTING := preload("res://assets/cafe/bunting.png")

const PX := 4.0  # Screen pixels per art pixel, for the room and the cats.
const GUEST := 48.0  # A frame of guests.png.
const DISH := 32.0  # A picture in dishes.png.
const INGREDIENT := 24.0  # A picture in ingredients.png.
const GUEST_COLUMNS := 5
const GUEST_ROWS := 5
const COUNTER_LIP := 13.0  # Art pixels of counter top above its front.
const BUBBLE_H := 206.0  # About how tall an order's bubble is.
const WALL_REPEAT := 80.0  # The rows of wall.png that can repeat upwards.
const BUBBLE_W := 224.0
const SEAT_GAP := 240.0
const TILE_H := 128.0
const TILE_GAP := 12.0
const WIDE_COLUMNS := 5  # On wide screens the ingredients take two rows, to leave the cats more room.
## Columns of guests.png.
const CALM := 0
const BLINK := 1
const IMPATIENT := 2
const ANGRY := 3
const DELIGHTED := 4
const BUBBLE := Color("#FFFFFF")
const TILE_FACE := Color("#FFF3DF")  # The ingredient buttons: cream trays with a wooden edge.
const TILE_EDGE := Color("#D9A066")
const BUBBLE_CHOSEN := Color("#FFF1B8")

var game := CafeRush.new()
var _over := false
var _time := 0.0
var _counter_y := 780.0

var _world: Control  # Everything that shakes.
var _wall_top: TextureRect
var _wall: TextureRect
var _decor: TextureRect  # Shelves and the menu board.
var _bunting: TextureRect
var _counter: TextureRect
var _counter_front: TextureRect  # More of its planks, down to the bottom of any screen.
var _guest_layer: Node2D  # The cats, behind the counter.
## Per seat: {} or {"sprite", "cat": row of guests.png, "bubble", "tail", "fill", "slots": the
## ingredient pictures, "upset": seconds it still looks angry about a mistake}.
var _views: Array[Dictionary] = [{}, {}, {}]
var _bubble_layer: Control
var _tiles: Array[Button] = []
var _last_cat := -1
var _splatter: EdgeSplatter
var _fx: Control

var _home_button: Button
var _help_button: Button
var _music_button: MusicButton
var _leaderboard_button: LeaderboardButton
var _score_label: Label
var _streak_label: Label
var _hearts_pill: PanelContainer
var _hearts: Array[TextureRect] = []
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
	if int(SceneManager.forest_challenge.get("mode", -1)) == GameMode.Mode.CAFE:
		_challenge = SceneManager.forest_challenge.duplicate()
	_build_world()
	_build_hud()
	_build_over_card()
	_build_tutorial()
	get_viewport().size_changed.connect(_layout)
	AdManager.banner_height_changed.connect(_on_banner_height_changed)
	AdManager.show_banner()
	AudioManager.play_music(GameMode.Mode.CAFE)
	start_run()


func _exit_tree() -> void:
	AudioManager.stop_music(GameMode.Mode.CAFE)
	if AdManager.banner_height_changed.is_connected(_on_banner_height_changed):
		AdManager.banner_height_changed.disconnect(_on_banner_height_changed)
	if is_inside_tree() and get_viewport().size_changed.is_connected(_layout):
		get_viewport().size_changed.disconnect(_layout)


func _on_banner_height_changed(_h: int) -> void:
	_layout()


## A fresh run with 3 hearts (also Play Again).
func start_run(seed_value: int = 0) -> void:
	game = CafeRush.new(seed_value)
	_over = false
	_over_layer.visible = false
	_displayed_score = 0.0
	_splatter.clear()
	for i in range(_views.size()):
		_clear_seat(i)
	for n in _guest_layer.get_children():
		n.queue_free()
	_challenge_hit = false
	_challenge_label.visible = not _challenge.is_empty()
	if not _challenge.is_empty():
		_challenge_label.text = Loc.t("forest.goal", [UITheme.format_number(int(_challenge["target"]))])
		_challenge_label.add_theme_color_override("font_color", Color.WHITE)
	_streak_label.text = ""
	_refresh_hearts()
	_layout()
	if not SaveManager.is_cafe_tutorial_seen():
		open_tutorial()


func _process(delta: float) -> void:
	_time += delta
	if not _over and not is_tutorial_open():
		for e in game.tick(delta):
			if String(e["type"]) == "arrive":
				_show_guest(int(e["seat"]), e["guest"])
			else:
				_guest_walks_off(int(e["seat"]))
		_refresh_chosen()
		if game.is_over():
			_end_run()
	_animate_guests(delta)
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


# --- Serving ------------------------------------------------------------------------------------

func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key != null and key.pressed and not key.echo and key.keycode >= KEY_1 and key.keycode <= KEY_9:
		tap(int(key.keycode - KEY_1))


## Adds an ingredient to the chosen cat's order.
func tap(ingredient: int) -> void:
	if _over or is_tutorial_open():
		return
	var e := game.add(ingredient)
	if e.is_empty():
		return
	var seat := int(e["seat"])
	var view := _views[seat]
	if String(e["type"]) == "wrong":
		view["upset"] = 0.6
		_shake_bubble(view)
		_streak_label.text = ""
		AudioManager.play_sticky()
		return
	_fill_slot(view, ingredient)
	if String(e["type"]) == "add":
		AudioManager.play_pop(1.0 + 0.1 * float((e["guest"]["need"] as Array).size()))
		return
	_serve(seat, e)
	_refresh_chosen()


## The order is complete: the dish lands on the counter and the cat is delighted.
func _serve(seat: int, e: Dictionary) -> void:
	var at := Vector2(_seat_x(seat), _counter_y)
	var dish := _pic(DISHES, Rect2(float(e["guest"]["dish"]) * DISH, 0.0, DISH, DISH), PX)
	dish.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fx.add_child(dish)
	dish.size = dish.custom_minimum_size
	var rest := at + Vector2(-dish.size.x * 0.5, -dish.size.y + 26.0)
	dish.position = rest - Vector2(0.0, 40.0)
	var tw := dish.create_tween()
	tw.tween_property(dish, "position", rest, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_interval(0.25)
	tw.tween_property(dish, "modulate:a", 0.0, 0.15)
	tw.tween_callback(dish.queue_free)
	_burst(at - Vector2(0.0, 30.0), UITheme.GOLD, 12, 190.0)
	_float_text("+%d" % int(e["points"]), at - Vector2(0.0, 190.0), 44, UITheme.GOLD)
	_send_off(seat, DELIGHTED, 0.28)
	AudioManager.play_slice()
	AudioManager.play_pop(1.2 + 0.06 * float(mini(game.streak, 10)))
	_streak_label.text = Loc.t("basket.streak", [game.streak]) if game.streak >= 2 else ""
	if game.streak >= 2:
		_punch(_streak_label)
	if game.streak % 10 == 0:
		_splatter.splash(PackedColorArray([Color("#FF9DBE"), Color("#FFE057"), Color("#8A5038")]), 3)
		AudioManager.try_play_combo_splash(4)
	if bool(e["faster"]):
		_float_text(Loc.t("basket.faster"), Vector2(size.x * 0.5, _counter_y - 60.0), 56, UITheme.ORANGE, 1.2)
		AudioManager.play_wave_clear()


## A cat ran out of patience.
func _guest_walks_off(seat: int) -> void:
	_send_off(seat, ANGRY, 0.35)
	AudioManager.play_heart_loss()
	_streak_label.text = ""
	_refresh_hearts()
	_punch(_hearts_pill)
	_burst(Vector2(_seat_x(seat), _counter_y - 90.0), UITheme.DANGER_RED, 14, 180.0)
	_shake()


func _refresh_hearts() -> void:
	for i in range(_hearts.size()):
		_hearts[i].modulate = UITheme.DANGER_RED if i < game.hearts else Color(0.35, 0.38, 0.45, 0.35)


func _on_seat_input(event: InputEvent, seat: int) -> void:
	# Touches arrive as mouse events too.
	var mb := event as InputEventMouseButton
	if mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
		choose(seat)


## Serve this cat first.
func choose(seat: int) -> void:
	if _over or is_tutorial_open() or seat == game.chosen or not game.choose(seat):
		return
	AudioManager.play_click()
	_refresh_chosen()
	_punch(_views[seat]["bubble"])


# --- The cats and their orders ------------------------------------------------------------------

func _seat_x(seat: int) -> float:
	return size.x * 0.5 + SEAT_GAP * float(seat - 1)


## A cat pops up behind the counter with its order.
func _show_guest(seat: int, guest: Dictionary) -> void:
	_clear_seat(seat)
	var cats: Array[int] = []
	for row in range(GUEST_ROWS):
		if row != _last_cat and not _views.any(func(v: Dictionary) -> bool: return int(v.get("cat", -1)) == row):
			cats.append(row)
	var cat := cats[randi() % cats.size()]
	_last_cat = cat
	var s := Sprite2D.new()
	s.texture = GUESTS
	s.hframes = GUEST_COLUMNS
	s.vframes = GUEST_ROWS
	s.centered = false
	s.scale = Vector2(PX, PX)
	s.frame = cat * GUEST_COLUMNS
	s.position = Vector2(-GUEST * PX * 0.5, 0.0)
	var holder := Node2D.new()
	holder.position = Vector2(_seat_x(seat), _counter_y)
	holder.add_child(s)
	_guest_layer.add_child(holder)
	_guest_layer.move_child(holder, 0)
	s.create_tween().tween_property(s, "position:y", _guest_y(), 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	var bubble := PanelContainer.new()
	bubble.mouse_filter = Control.MOUSE_FILTER_STOP
	bubble.gui_input.connect(_on_seat_input.bind(seat))
	bubble.custom_minimum_size = Vector2(BUBBLE_W, 0.0)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bubble.add_child(col)
	var dish := int(guest["dish"])
	var pic := _pic(DISHES, Rect2(float(dish) * DISH, 0.0, DISH, DISH), 3.0)
	pic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(pic)
	var row_box := HBoxContainer.new()
	row_box.alignment = BoxContainer.ALIGNMENT_CENTER
	row_box.add_theme_constant_override("separation", 2)
	row_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(row_box)
	var slots := {}
	for ingredient in CafeRush.MENU[dish]:
		var slot := _ingredient_pic(int(ingredient), 2.0)
		row_box.add_child(slot)
		slots[int(ingredient)] = slot
	var bar := Control.new()
	bar.custom_minimum_size = Vector2(0.0, 14.0)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(bar)
	var back := ColorRect.new()
	back.color = Color("#D9E3EA")
	back.set_anchors_preset(Control.PRESET_FULL_RECT)
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(back)
	var fill := ColorRect.new()
	fill.set_anchors_preset(Control.PRESET_FULL_RECT)
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(fill)
	# The bubble's tail: three steps down to the cat.
	var tail := Control.new()
	tail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for k in range(3):
		var step := ColorRect.new()
		step.size = Vector2(24.0 - 8.0 * float(k), 4.0)
		step.position = Vector2(-step.size.x * 0.5, 4.0 * float(k))
		step.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tail.add_child(step)
	_bubble_layer.add_child(bubble)
	_bubble_layer.add_child(tail)
	_views[seat] = {"sprite": s, "holder": holder, "cat": cat, "bubble": bubble, "tail": tail, "fill": fill, "slots": slots, "upset": 0.0, "chosen": -1}
	_place_view(seat)
	_refresh_chosen()
	bubble.scale = Vector2(0.4, 0.4)
	bubble.create_tween().tween_property(bubble, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	AudioManager.play_drop()


## Where a cat's frame sits (from the counter's top edge) when it's up.
func _guest_y() -> float:
	return -(GUEST - 1.0) * PX


func _place_view(seat: int) -> void:
	var view := _views[seat]
	if view.is_empty():
		return
	(view["holder"] as Node2D).position = Vector2(_seat_x(seat), _counter_y)
	var bubble: PanelContainer = view["bubble"]
	bubble.size = bubble.get_combined_minimum_size()
	bubble.position = Vector2(_seat_x(seat) - bubble.size.x * 0.5, _counter_y + _guest_y() - bubble.size.y - 8.0)
	bubble.pivot_offset = Vector2(bubble.size.x * 0.5, bubble.size.y)
	(view["tail"] as Control).position = Vector2(_seat_x(seat), bubble.position.y + bubble.size.y)


func _clear_seat(seat: int) -> void:
	var view := _views[seat]
	if view.is_empty():
		return
	(view["bubble"] as Node).queue_free()
	(view["tail"] as Node).queue_free()
	(view["holder"] as Node).queue_free()
	_views[seat] = {}


## The cat makes one last face, then ducks out of sight. Its place is free at once.
func _send_off(seat: int, mood: int, stay: float) -> void:
	var view := _views[seat]
	(view["bubble"] as Node).queue_free()
	(view["tail"] as Node).queue_free()
	_views[seat] = {}
	var s: Sprite2D = view["sprite"]
	s.frame = int(view["cat"]) * GUEST_COLUMNS + mood
	var tw := s.create_tween()
	tw.tween_property(s, "position:y", _guest_y() - (14.0 if mood == DELIGHTED else 0.0), stay * 0.5)
	tw.tween_property(s, "position:y", _guest_y(), stay * 0.5)
	tw.tween_property(s, "position:y", 8.0, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback((view["holder"] as Node).queue_free)


## An ingredient that's in: its picture fades and gets a tick.
func _fill_slot(view: Dictionary, ingredient: int) -> void:
	var slot: TextureRect = view["slots"][ingredient]
	slot.self_modulate = Color(1.0, 1.0, 1.0, 0.35)
	var tick := PixelIcons.make_rect("check", 40.0, UITheme.GREEN_SHADOW)
	tick.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot.add_child(tick)
	tick.position = Vector2(4.0, 4.0)
	tick.pivot_offset = Vector2(20.0, 20.0)
	tick.scale = Vector2(1.8, 1.8)
	tick.create_tween().tween_property(tick, "scale", Vector2.ONE, 0.12)


func _shake_bubble(view: Dictionary) -> void:
	var bubble: Control = view["bubble"]
	var tw := bubble.create_tween()
	for angle in [0.06, -0.06, 0.04, 0.0]:
		tw.tween_property(bubble, "rotation", angle, 0.05)


## The chosen cat's bubble is yellow, the others are white.
func _refresh_chosen() -> void:
	for i in range(_views.size()):
		var view := _views[i]
		var on := 1 if i == game.chosen else 0
		if view.is_empty() or int(view["chosen"]) == on:
			continue
		view["chosen"] = on
		var face := BUBBLE_CHOSEN if on == 1 else BUBBLE
		var edge := UITheme.GOLD_SHADOW if on == 1 else UITheme.CARD_SHADOW
		(view["bubble"] as PanelContainer).add_theme_stylebox_override("panel", UITheme.make_card_style(face, edge, 22, 12, 10, 7))
		for step in (view["tail"] as Control).get_children():
			(step as ColorRect).color = edge


func _animate_guests(delta: float) -> void:
	for i in range(_views.size()):
		var view := _views[i]
		if view.is_empty():
			continue
		var left := game.patience_left(i)
		view["upset"] = maxf(float(view["upset"]) - delta, 0.0)
		var col := CALM
		if left < 0.25 or float(view["upset"]) > 0.0:
			col = ANGRY
		elif left < 0.55:
			col = IMPATIENT
		elif fmod(_time + float(i) * 0.9, 2.8) < 0.13:
			col = BLINK
		var s: Sprite2D = view["sprite"]
		s.frame = int(view["cat"]) * GUEST_COLUMNS + col
		# Trembles when it's about to go.
		s.position.x = -GUEST * PX * 0.5 + (PX * 0.5 * signf(sin(_time * 40.0)) if left < 0.25 and not _over else 0.0)
		var fill: ColorRect = view["fill"]
		fill.anchor_right = left
		fill.offset_right = 0.0
		fill.color = UITheme.GREEN if left >= 0.55 else (UITheme.ORANGE if left >= 0.25 else UITheme.DANGER_RED)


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


## Some rows of a strip as a strip of their own.
func _cut(tex: Texture2D, from: int, rows: int) -> ImageTexture:
	var img := tex.get_image()
	if img.is_compressed():
		img.decompress()
	return ImageTexture.create_from_image(img.get_region(Rect2i(0, from, img.get_width(), rows)))


func _build_world() -> void:
	_world = Control.new()
	_world.set_anchors_preset(Control.PRESET_FULL_RECT)
	_world.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_world)
	# Wallpaper up to the top of any screen, then the wall itself.
	_wall_top = _strip(_cut(WALL, 0, int(WALL_REPEAT)))
	_wall = _strip(WALL)
	_decor = _strip(DECOR)
	_decor.size = DECOR.get_size()
	_bunting = _strip(BUNTING)
	_guest_layer = Node2D.new()
	_world.add_child(_guest_layer)
	# A tap on a cat chooses it, like a tap on its bubble.
	for i in range(CafeRush.SEATS):
		var pad := Control.new()
		pad.name = "Seat%d" % i
		pad.mouse_filter = Control.MOUSE_FILTER_STOP
		pad.gui_input.connect(_on_seat_input.bind(i))
		_world.add_child(pad)
	_counter_front = _strip(_cut(COUNTER, 32, 32))
	_counter = _strip(COUNTER)
	_bubble_layer = Control.new()
	_bubble_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bubble_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_world.add_child(_bubble_layer)
	for i in range(CafeRush.INGREDIENTS):
		var tile := Button.new()
		tile.focus_mode = Control.FOCUS_NONE
		tile.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS  # No waiting for the finger to lift.
		UITheme.style_chunky_button(tile, TILE_FACE, TILE_EDGE, UITheme.TEXT_DARK, 26, 24, false)
		tile.pressed.connect(tap.bind(i))
		var center := CenterContainer.new()
		center.set_anchors_preset(Control.PRESET_FULL_RECT)
		center.offset_bottom = -8.0
		center.mouse_filter = Control.MOUSE_FILTER_IGNORE
		center.add_child(_ingredient_pic(i, 4.0))
		tile.add_child(center)
		add_child(tile)
		_tiles.append(tile)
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
	_leaderboard_button = LeaderboardButton.make_icon(GameMode.Mode.CAFE)
	add_child(_leaderboard_button)
	_score_label = _hud_label("0", 64, Color.WHITE, 16)
	_streak_label = _hud_label("", 28, UITheme.GOLD, 10)
	_hearts_pill = PanelContainer.new()
	_hearts_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hearts_pill.add_theme_stylebox_override("panel", UITheme.make_card_style(UITheme.CARD_WHITE, UITheme.CARD_SHADOW, 24, 14, 12, 6))
	add_child(_hearts_pill)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	_hearts_pill.add_child(row)
	for i in range(CafeRush.HEARTS):
		var heart := PixelIcons.make_rect("heart", 34.0, UITheme.DANGER_RED)
		heart.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(heart)
		_hearts.append(heart)
	_challenge_label = _hud_label("", 26, Color.WHITE, 10)
	_challenge_label.visible = false


func _hud_label(text: String, font_size: int, color: Color, outline: int) -> Label:
	var lbl := UITheme.make_label(text, font_size, color, true, outline, UITheme.OUTLINE_DARK)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(lbl)
	return lbl


func _ingredient_pic(ingredient: int, px: float) -> TextureRect:
	var t := _pic(INGREDIENTS, Rect2(float(ingredient) * INGREDIENT, 0.0, INGREDIENT, INGREDIENT), px)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


func _layout() -> void:
	if not is_inside_tree() or _tutorial_layer == null:
		return
	var vp := get_viewport()
	var screen := get_viewport_rect().size
	var top := UITheme.get_safe_top(vp) + AdManager.get_banner_height_in_viewport(vp) + 20.0
	var bottom := screen.y - UITheme.get_safe_bottom(vp) - 20.0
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

	# From the bottom up: the rows of ingredients, the counter, the cats, their bubbles.
	var wide := WideLayout.is_wide(vp)
	var columns := WIDE_COLUMNS if wide else 3
	var rows := ceili(float(_tiles.size()) / float(columns))
	var grid_w := minf(screen.x - 40.0, 1260.0 if wide else 760.0)
	var tile_w := (grid_w - float(columns - 1) * TILE_GAP) / float(columns)
	var grid_top := bottom - float(rows) * TILE_H - float(rows - 1) * TILE_GAP
	for i in range(_tiles.size()):
		var row := i / columns
		var in_row := mini(_tiles.size() - row * columns, columns)
		var row_w := float(in_row) * (tile_w + TILE_GAP) - TILE_GAP
		_tiles[i].position = Vector2(screen.x * 0.5 - row_w * 0.5 + float(i % columns) * (tile_w + TILE_GAP), grid_top + float(row) * (TILE_H + TILE_GAP))
		_tiles[i].size = Vector2(tile_w, TILE_H)
	_counter_y = roundf(grid_top - COUNTER_LIP * PX - 18.0)
	# A little over the edges, for when the screen shakes.
	var across := ceilf(screen.x / PX) + 10.0
	_counter.position = Vector2(-20.0, _counter_y)
	_counter.size = Vector2(across, COUNTER.get_height())
	_counter_front.position = Vector2(-20.0, _counter_y + float(COUNTER.get_height()) * PX)
	_counter_front.size = Vector2(across, maxf(ceilf((screen.y - _counter_front.position.y) / PX), 0.0) + 5.0)
	_wall.position = Vector2(-20.0, _counter_y - float(WALL.get_height()) * PX)
	_wall.size = Vector2(across, WALL.get_height())
	# Shelves and board sit right above the bubbles, but not so high that the score covers them; on
	# a short screen the bubbles hide their lower half.
	var above := _counter_y + _guest_y() - 8.0 - BUBBLE_H - float(DECOR.get_height()) * PX
	_decor.position = Vector2(roundf((screen.x - float(DECOR.get_width()) * PX) * 0.5), roundf(maxf(above, top + 64.0)))
	# The rope runs from edge to edge, in step with the board that hangs from it.
	var swag := float(BUNTING.get_width()) * PX
	var left := _decor.position.x - ceilf((_decor.position.x + 20.0) / swag) * swag
	_bunting.position = Vector2(left, _decor.position.y)
	_bunting.size = Vector2(ceilf((screen.x + 20.0 - left) / PX), BUNTING.get_height())
	var papers := ceilf((_wall.position.y + 20.0) / (WALL_REPEAT * PX))
	_wall_top.visible = papers > 0.0
	_wall_top.position = Vector2(-20.0, _wall.position.y - papers * WALL_REPEAT * PX)
	_wall_top.size = Vector2(across, papers * WALL_REPEAT)
	for i in range(CafeRush.SEATS):
		var pad := _world.get_node("Seat%d" % i) as Control
		pad.position = Vector2(_seat_x(i) - SEAT_GAP * 0.5, _counter_y + _guest_y())
		pad.size = Vector2(SEAT_GAP, GUEST * PX)
		_place_view(i)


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
	# 1. The order: a dish and what goes in it.
	var order := VBoxContainer.new()
	order.add_theme_constant_override("separation", 6)
	var dish := _pic(DISHES, Rect2(6.0 * DISH, 0.0, DISH, DISH), 3.0)
	dish.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	order.add_child(dish)
	var parts := HBoxContainer.new()
	parts.add_theme_constant_override("separation", 6)
	for ingredient in CafeRush.MENU[6]:
		parts.add_child(_ingredient_pic(int(ingredient), 2.0))
	order.add_child(parts)
	col.add_child(_tutorial_row(order, Loc.t("cafe.tut_1")))
	# 2. Two cats: the one that can't wait goes first.
	var pair := HBoxContainer.new()
	pair.add_theme_constant_override("separation", 4)
	pair.add_child(_pic(GUESTS, Rect2(0.0, 0.0, GUEST, GUEST), 2.0))
	pair.add_child(_pic(GUESTS, Rect2(GUEST * float(ANGRY), GUEST * 3.0, GUEST, GUEST), 2.0))
	col.add_child(_tutorial_row(pair, Loc.t("cafe.tut_2")))
	# 3. Hearts.
	var hearts := HBoxContainer.new()
	hearts.add_theme_constant_override("separation", 6)
	for i in range(3):
		hearts.add_child(PixelIcons.make_rect("heart", 48.0, UITheme.DANGER_RED if i < 2 else Color(0.35, 0.38, 0.45, 0.35)))
	col.add_child(_tutorial_row(hearts, Loc.t("cafe.tut_3")))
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


func open_tutorial() -> void:
	_tutorial_layer.visible = true
	_pop(_tutorial_card)


func close_tutorial() -> void:
	AudioManager.play_click()
	_tutorial_layer.visible = false
	SaveManager.set_cafe_tutorial_seen(true)


func is_tutorial_open() -> bool:
	return _tutorial_layer != null and _tutorial_layer.visible


# --- End of the run -----------------------------------------------------------------------------

func _build_over_card() -> void:
	_over_layer = _overlay()
	_over_card = _card(_over_layer, 560.0)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 14)
	_over_card.add_child(col)
	var title := UITheme.make_label(Loc.t("cafe.over"), 48, Color.WHITE, true, 16, UITheme.ORANGE_SHADOW)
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
	col.add_child(LeaderboardButton.row_with(home, GameMode.Mode.CAFE))


## The last heart is gone: pay out, let the cat walk off, then show the summary card.
func _end_run() -> void:
	_over = true
	AudioManager.play_game_over()
	var score := game.score
	SaveManager.record_run(0)
	var cash := Economy.award_run(score, GameMode.Mode.CAFE)
	var best := SaveManager.try_update_high_score(score, GameMode.Mode.CAFE)
	var lines: Array[String] = [
		Loc.t("cafe.served", [game.served]),
		Loc.t("basket.best_streak", [game.best_streak]),
		Loc.t("game.cash_earned", [UITheme.format_number(cash)]),
	]
	var challenge_line := _resolve_challenge(score)
	if not challenge_line.is_empty():
		lines.append(challenge_line)
	DailyMissions.record_run(GameMode.Mode.CAFE, score)
	for text in DailyMissions.take_completed():
		lines.append(Loc.t("missions.done_line", [text]))
	_best_badge.visible = best
	_over_score.text = UITheme.format_number(score)
	_over_info.text = "\n".join(lines) + "\n" + Loc.t("game.final_best", [UITheme.format_number(SaveManager.get_high_score(GameMode.Mode.CAFE))])
	_streak_label.text = ""
	if not has_meta("instant"):  # Tests don't wait.
		await get_tree().create_timer(0.9).timeout
		if not is_inside_tree() or not _over:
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
