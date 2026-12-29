class_name MergeRings
extends RefCounted

## Life rings from the Lifebuoy Ring Center. With one on, a cat swims over water tiles as easily as it walks
## over land. A cat fetches one when its way leads over water, or when swimming saves it a long walk round (see
## plan), and wears it until it's home. On its way home a cat may also stop at the center just for a swim: it
## takes a ring, paddles about for a while and brings it back.
## Any walk through MergeCustomers._follow does this by itself, so cats bound for something out on the water
## need nothing more than a target there.
## The ring is put on the cats' own sheets while the game runs, so changes to those carry over.

const RINGS := preload("res://assets/merge/life_rings.png")
const KINDS := 3  # Rows of life_rings.png.
const FRAME := Vector2i(24, 20)
const COLUMN_BACK := 0
const COLUMN_FRONT := 1
const COLUMN_RIPPLES := 2  # 2 frames.
const DRY_LIFT := 2  # How much higher the ring sits on land, so the legs show.
const WATERLINE := 14  # First row of a frame that is under water.
const SINK := 4.0  # How much lower a swimming cat is drawn.
const BOB_TIME := 1.4

const TAKE_TIME := 0.9  # Seconds to pick a ring and get into it (or to hang it back up).
const SWIM_SPEED := 0.75  # Next to walking.
const SWIM_TIME := 24.0  # How long a swim just for fun lasts, about.
const LEG := 6  # At most this many tiles between two rests in the water.
const NEAR_WATER := 12.0  # Cats only stop for a swim at a center with water at most this many tiles away.
## Fetching a ring has to save at least this much walking cost (see MergeBoard.WALK_COST_GRASS).
const WORTH_IT := 12.0
const NEAREST := 3  # Only this many of the closest centers are looked at.
## Where a cat stands to take a ring, in iso units from the center's middle: on its deck, so always dry.
const PICK_UP := Vector2(2.5, 3.2)
## States in which a cat has its ring on. (It's put aside for a drink, a nap, a ride...)
## At a grand building at sea it's only on in the water (c["afloat"], see MergeGrand).
const WORN_IN: Array[String] = ["walk_in", "to_rest", "leave", "hop_in", "swim"]
const FLOAT_POSES: Array[int] = [MergeCustomers.SITTING, MergeCustomers.BLINK, MergeCustomers.SITTING, MergeCustomers.EAR_FLICK, MergeCustomers.SMILE, MergeCustomers.SMILE]

static var _sheets := {}  # [bare sheet, kind, in water] -> the same cats with that ring on.

var _board: MergeBoard
var _cats: MergeCustomers
var _time := 0.0


func _init(board: MergeBoard, cats: MergeCustomers) -> void:
	_board = board
	_cats = cats


func update(delta: float) -> void:
	_time += delta


## Whether this cat has a ring (it may have put it aside for now).
static func has_ring(c: Dictionary) -> bool:
	return c.has("ring")


## Whether a spot on the board is open water, where a cat with a ring swims.
func is_wet(at: Vector2) -> bool:
	return _board.is_open_water(_board.local_to_cell(at))


static func _center_ok(center: Variant) -> bool:
	return is_instance_valid(center) and not (center as Node).is_queued_for_deletion() and (center as Sprite2D).z_index == 0


static func _pick_up_at(center: Sprite2D) -> Vector2:
	return center.position + MergeCustomers._iso(PICK_UP.x, PICK_UP.y)


# --- Getting about -----------------------------------------------------------------------------

## The way for a cat from `from` to `to`. If it's better off with a ring and hasn't got one, this is the way to
## the center to fetch it, and c["fetch"] says so (see fetch).
func plan(c: Dictionary, from: Vector2, to: Vector2) -> Array[Vector2]:
	c.erase("fetch")
	if has_ring(c):
		return _board.walk_route(from, to, true)
	var center := _center_for(from, to)
	if center == null:
		return _board.walk_route(from, to)
	c["fetch"] = {"center": center, "at": center.position, "t": 0.0}
	return _board.walk_route(from, _pick_up_at(center))


## The center worth going past on the way from `from` to `to`, or null.
func _center_for(from: Vector2, to: Vector2) -> Sprite2D:
	var centers: Array = _board.get_item_sprites().filter(func(item: Sprite2D) -> bool:
		return int(item.get_meta("level")) == MergeBoard.RING_CENTER and _center_ok(item))
	if centers.is_empty() or not _board.has_open_water():
		return null
	centers.sort_custom(func(a: Sprite2D, b: Sprite2D) -> bool:
		return a.position.distance_squared_to(from) < b.position.distance_squared_to(from))
	var best: Sprite2D = null
	var least := float(_board.walk_cost(from, to)["cost"]) - WORTH_IT
	for center: Sprite2D in centers.slice(0, NEAREST):
		var there := _board.walk_cost(from, _pick_up_at(center))
		if there["wet"] or float(there["cost"]) >= least:
			continue
		var cost := float(there["cost"]) + float(_board.walk_cost(_pick_up_at(center), to, true)["cost"])
		if cost < least:
			least = cost
			best = center
	return best


## Takes a cat on to the center and lets it put on a ring. After that its way is planned again.
func fetch(c: Dictionary, s: Sprite2D, delta: float) -> void:
	var errand: Dictionary = c["fetch"]
	if not _center_ok(errand["center"]) or not (errand["center"] as Sprite2D).position.is_equal_approx(errand["at"]):
		_forget(c)
		_stand(c, s)
		return
	var route: Array = c["route"]
	if not route.is_empty():
		if _cats._walk(s, route[0], delta, float(c["t"])):
			route.pop_front()
		return
	errand["t"] = float(errand["t"]) + delta
	_reach(c, s, float(errand["t"]))
	if float(errand["t"]) >= TAKE_TIME:
		_put_on(c, s)


static func _forget(c: Dictionary) -> void:
	c.erase("fetch")
	c.erase("route")


## Up on its hind legs at the rings on the wall.
func _reach(c: Dictionary, s: Sprite2D, t: float) -> void:
	s.texture = MergeCustomers.MEALS
	s.flip_h = true
	s.offset = -MergeCustomers.FRAME_ANCHOR
	s.frame = int(c["variant"]) * MergeCustomers.COLUMNS + (MergeCustomers.REACH_1 if fmod(t, 0.4) < 0.2 else MergeCustomers.REACH_2)


func _put_on(c: Dictionary, s: Sprite2D) -> void:
	_forget(c)
	c["ring"] = randi() % KINDS
	_stand(c, s)


static func _stand(c: Dictionary, s: Sprite2D) -> void:
	s.texture = MergeCustomers.SHEET
	s.frame = int(c["variant"]) * MergeCustomers.COLUMNS + MergeCustomers.STAND


# --- A swim just for fun -----------------------------------------------------------------------

## Whether there's water near enough to this center to stop there for a swim.
func can_swim(center: Sprite2D) -> bool:
	return _water_near(center.position) != MergeBoard.NO_CELL


## The open water nearest to `at`, or NO_CELL if it's too far.
func _water_near(at: Vector2) -> Vector2i:
	var from := _board.local_to_cell(at)
	var best := MergeBoard.NO_CELL
	var least := NEAR_WATER
	for cell in _board.get_cells():
		var far := Vector2(cell - from).length()
		if far < least and _board.is_open_water(cell):
			least = far
			best = cell
	return best


## A cat has come to the center for a swim: from here on this script moves it.
func arrive(c: Dictionary, s: Sprite2D) -> void:
	c["state"] = "swim"
	c["idle"] = randi() % FLOAT_POSES.size()
	c["swim_left"] = SWIM_TIME * randf_range(0.8, 1.2)
	s.scale = Vector2.ONE
	_step_to(c, "go" if has_ring(c) else "take")


static func _step_to(c: Dictionary, step: String) -> void:
	c["swim_step"] = step
	c["t"] = 0.0


func update_cat(c: Dictionary, s: Sprite2D, delta: float) -> void:
	if not _center_ok(c["rest_item"]):
		# The center is gone, or in the player's hand. A cat with a ring on just swims home.
		_cats._leave(c, s.position)
		return
	var center: Sprite2D = c["rest_item"]
	var t := float(c["t"])
	c["swim_left"] = float(c["swim_left"]) - delta
	match String(c["swim_step"]):
		"take":
			_reach(c, s, t)
			if t >= TAKE_TIME:
				_put_on(c, s)
				_step_to(c, "go")
		"go":
			var goal: Vector2i = c.get("swim_to", MergeBoard.NO_CELL)
			if goal == MergeBoard.NO_CELL or not _board.is_open_water(goal):
				goal = _next_goal(s.position)
				if goal == MergeBoard.NO_CELL:
					_step_to(c, "back")  # The water is gone.
					return
				c["swim_to"] = goal
			if _cats._follow(c, s, _board.cell_to_local(goal), delta):
				c.erase("swim_to")
				c["float"] = randf_range(1.2, 3.2)
				_step_to(c, "float")
		"float":
			s.texture = MergeCustomers.ACTIONS
			s.offset = -MergeCustomers.FRAME_ANCHOR
			s.frame = int(c["variant"]) * MergeCustomers.COLUMNS + FLOAT_POSES[(int(t / 0.35) + int(c["idle"])) % FLOAT_POSES.size()]
			if t >= float(c["float"]) or not is_wet(s.position):
				_stand(c, s)
				_step_to(c, "go" if float(c["swim_left"]) > 0.0 else "back")
		"back":
			var spot := _cats._rest_spot(c)
			if _cats._follow(c, s, center.position + MergeCustomers._iso(spot[3], spot[4]), delta):
				c.erase("ring")
				_step_to(c, "return")
		"return":
			_reach(c, s, t)
			if t >= TAKE_TIME:
				_cats._leave(c, s.position)


## Somewhere else on the same water, or its nearest tile for a cat that isn't in yet.
func _next_goal(at: Vector2) -> Vector2i:
	var from := _board.local_to_cell(at)
	if not _board.is_open_water(from):
		return _water_near(at)
	var far := {from: 0}
	var queue: Array[Vector2i] = [from]
	var i := 0
	while i < queue.size():
		var cell := queue[i]
		i += 1
		if int(far[cell]) == LEG:
			continue
		for d in MergeBoats.STEPS:
			if not far.has(cell + d) and _board.is_open_water(cell + d):
				far[cell + d] = int(far[cell]) + 1
				queue.append(cell + d)
	return queue[randi_range(1, queue.size() - 1)] if queue.size() > 1 else from


## How many cats are swimming at this moment.
func swimming_count() -> int:
	return _cats._customers.filter(func(c: Dictionary) -> bool:
		return has_ring(c) and WORN_IN.has(c["state"]) and is_wet((c["sprite"] as Sprite2D).position)).size()


# --- Looks -------------------------------------------------------------------------------------

## Takes the ring off the picture again before the cat's next step, which then finds it as it left it.
func undress(c: Dictionary) -> void:
	if not c.has("bare"):
		return
	var s: Variant = c["sprite"]
	if is_instance_valid(s):
		(s as Sprite2D).texture = c["bare"]
		(s as Sprite2D).offset.y -= float(c["sunk"])
	c.erase("bare")
	c.erase("sunk")


## Draws the ring on a cat that has one on, floating in it if it's in the water.
func dress(c: Dictionary) -> void:
	var sprite: Variant = c["sprite"]
	var ashore: bool = c["state"] == "grand" and not c.get("afloat", false)
	if not has_ring(c) or ashore or not (WORN_IN.has(c["state"]) or c["state"] == "grand") or not is_instance_valid(sprite) or (sprite as Node).is_queued_for_deletion():
		return
	var s := sprite as Sprite2D
	var wet: bool = c["state"] == "grand" or (String(c["state"]) != "hop_in" and is_wet(s.position))
	c["bare"] = s.texture
	c["sunk"] = SINK + (1.0 if fmod(_time + float(c["variant"]) * 0.3, BOB_TIME) < BOB_TIME * 0.5 else 0.0) if wet else 0.0
	s.texture = worn(s.texture, int(c["ring"]), wet)
	s.offset.y += float(c["sunk"])


## A whole cat sheet with this ring round every cat, or with every cat floating in it.
static func worn(sheet: Texture2D, kind: int, wet: bool) -> Texture2D:
	var key := [sheet, kind, wet]
	if _sheets.has(key):
		return _sheets[key]
	var cats := _readable(sheet)
	var rings := _readable(RINGS)
	var out := Image.create(cats.get_width(), cats.get_height(), false, Image.FORMAT_RGBA8)
	var part := func(column: int) -> Rect2i: return Rect2i(Vector2i(column, kind) * FRAME, FRAME)
	var lift := Vector2i(0, 0 if wet else DRY_LIFT)
	var tall := cats.get_height() / MergeCustomers.VARIANTS
	var room := Vector2i(0, tall - FRAME.y)  # Cats with something on their heads have taller frames (see MergeCustomers.hatted).
	# (One frame at a time, so a ring never ends up in the frame above.)
	for y in range(0, cats.get_height(), tall):
		for x in range(0, cats.get_width(), FRAME.x):
			var one := Image.create(FRAME.x, tall, false, Image.FORMAT_RGBA8)
			one.blend_rect(rings, part.call(COLUMN_BACK), room - lift)
			one.blend_rect(cats, Rect2i(x, y, FRAME.x, room.y + (WATERLINE if wet else FRAME.y)), Vector2i.ZERO)
			one.blend_rect(rings, part.call(COLUMN_FRONT), room - lift)
			if wet:
				one.blend_rect(rings, part.call(COLUMN_RIPPLES + x / FRAME.x % 2), room)
			out.blit_rect(one, Rect2i(0, 0, FRAME.x, tall), Vector2i(x, y))
	_sheets[key] = ImageTexture.create_from_image(out)
	return _sheets[key]


static func _readable(texture: Texture2D) -> Image:
	var img := texture.get_image()
	if img.is_compressed():
		img.decompress()
	if img.get_format() != Image.FORMAT_RGBA8:
		img.convert(Image.FORMAT_RGBA8)
	return img
