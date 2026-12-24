class_name MergeSand
extends RefCounted

## An easter egg: to a cat, an empty land of sand (see MergeBoard.Land.DESERT) is one giant litter box.
## Now and then one turns up there. It either digs a hole and throws out a ruby, or scoots over the
## sand on its bottom, leaving a track. It pays nothing, and goes home afterwards like any customer.
## Only one comes at a time however many sand lands there are, and a ruby left lying on a land keeps the
## next cat away from it, so more sand doesn't mean more rubies.
## While the player is looking at such a land, cats that only scoot come far more often (see seen_wait).
## The cat is one of MergeCustomers' own, with its land's plot in "sand".

const SHEET := preload("res://assets/merge/cat_sand.png")
const MARKS := preload("res://assets/merge/sand_marks.png")
const MARK_FRAMES := 4
const HOLE_FRAMES := 3
const TRACK := 3
# Columns of cat_sand.png.
const DIG := 0  # 4 frames.
const NOSE_DOWN := 4
const SCOOT := 5  # 8 frames, one pull of the front paws.
const SCOOT_FRAMES := 8
const GLIDE := 13

## A dig, in seconds: sniffing about, digging, a look in the hole, then the ruby comes out and the cat
## sits next to it, very pleased.
const SNIFF_END := 1.2
const DIG_END := 5.2
const LOOK_END := 6.0
const DIG_LENGTH := 8.4
const DIG_FPS := 9.0
const HOLE_AT := Vector2(11.0, 1.0)  # From the cat, facing right.
## A scoot: it sits down, scoots along, then acts as if nothing happened. The way there, as [seconds,
## tenths of the way]: a few slow pulls, a look round to see if anyone is watching (no way at all), faster
## and faster ones, and a long glide.
const SIT_END := 0.6
const PULLS := [[0.85, 0.8], [0.75, 0.9], [0.7, 1.0], [1.1, 0.0], [0.6, 1.0], [0.52, 1.0], [0.46, 1.0], [0.42, 1.1], [0.42, 1.1], [1.1, 2.1]]
const SCOOT_TIME := 6.92  # All of the above.
const SCOOT_TILES := 3.5
const TRACK_PIECES := 14
const SCOOT_LENGTH := SIT_END + SCOOT_TIME + 2.0
const INNOCENT := [MergeCustomers.SITTING, MergeCustomers.BLINK, MergeCustomers.SITTING, MergeCustomers.EAR_FLICK, MergeCustomers.TAIL_OUT, MergeCustomers.TAIL_UP]
const WATCHED := [MergeCustomers.SITTING, MergeCustomers.EAR_FLICK, MergeCustomers.SITTING, MergeCustomers.BLINK, MergeCustomers.SITTING]
const FADE_AFTER := 4.0  # How long holes and tracks stay, and how long they take to blow away.
const FADE_TIME := 3.0
const SAND_COLORS := [Color("#FBE9BD"), Color("#E7C983"), Color("#CDA95F")]
const RETRY := 20.0
const LOOK_EVERY := 0.5  # Seconds between checks of what the player can see.

## Seconds until the next visit. Shared, so coming back from a mini-game doesn't start the wait again.
static var wait := -1.0
## Seconds until a cat comes just to scoot. Only runs while the player can see an empty land of sand and
## no cat is out on one.
static var seen_wait := -1.0

var _board: MergeBoard
var _cats: MergeCustomers
var _marks: Node2D
var _look_time := 0.0


func _init(board: MergeBoard, cats: MergeCustomers) -> void:
	_board = board
	_cats = cats
	_marks = Node2D.new()
	board.get_ground_layer().add_child(_marks)
	if wait < 0.0:
		wait = _next_wait()
	if seen_wait < 0.0:
		seen_wait = _next_seen_wait()


static func _next_wait() -> float:
	return randf_range(Economy.SAND_VISIT_EVERY[0], Economy.SAND_VISIT_EVERY[1])


static func _next_seen_wait() -> float:
	return randf_range(Economy.SAND_SEEN_EVERY[0], Economy.SAND_SEEN_EVERY[1])


func set_simplified(on: bool) -> void:
	_marks.visible = not on


func update(delta: float) -> void:
	# A visit that comes due while a cat is out follows as soon as that one is gone, so the extra scooting
	# cats don't cost the player any rubies.
	wait = maxf(wait - delta, 0.0)
	if is_cat_out():
		return
	if wait <= 0.0:
		wait = _next_wait() if try_visit() else RETRY
		return
	_look_time += delta
	if _look_time < LOOK_EVERY:
		return
	var lands := seen_lands()
	if not lands.is_empty():
		seen_wait -= _look_time
		if seen_wait <= 0.0:
			seen_wait = _next_seen_wait()
			send_cat(lands.pick_random(), false)
	_look_time = 0.0


func is_cat_out() -> bool:
	return _cats._customers.any(func(c: Dictionary) -> bool: return c.has("sand"))


## Lands of sand with nothing at all on them.
func empty_lands() -> Array[Vector2i]:
	return SaveManager.get_merge_plots().filter(is_empty_sand)


func is_empty_sand(plot: Vector2i) -> bool:
	return _board.land_of(plot) == MergeBoard.Land.DESERT and _board.is_plot_empty(plot)


## The empty lands of sand where the player would see a cat scoot by. None while cats are hidden.
func seen_lands() -> Array[Vector2i]:
	if _board.is_simplify_mode():
		return []
	return empty_lands().filter(func(plot: Vector2i) -> bool: return not _scoots(plot, true).is_empty())


## The ways a cat can scoot over a land, as [faces left, first cell], far enough from the edge it's heading
## for. With `seen`, only those that are on screen from start to end.
func _scoots(plot: Vector2i, seen: bool) -> Array:
	var out := []
	for along in range(2, 6):
		for edge in range(1, 3):
			for left: bool in [true, false]:
				var cell := Vector2i(along, edge) if left else Vector2i(edge, along)
				var from := _board.cell_to_local(plot * MergeBoard.GRID_SIZE + cell)
				if not seen or (_board.is_in_view(from) and _board.is_in_view(from + _scoot_way(left))):
					out.append([left, cell])
	return out


static func _scoot_way(left: bool) -> Vector2:
	return MergeBoard.TILE_HALF * Vector2(-1.0 if left else 1.0, 1.0) * SCOOT_TILES


## Sends a cat to one of the empty sand lands, one the player can see if possible. Returns false if there is none, or a cat is still out.
func try_visit() -> bool:
	if is_cat_out():
		return false
	var lands := seen_lands()
	if lands.is_empty():
		lands = empty_lands()
	if lands.is_empty():
		return false
	var digs := randf() < Economy.SAND_RUBY_CHANCE and _board.rubies_on_island() < Economy.RUBY_DROP_LIMIT
	send_cat(lands[randi() % lands.size()], digs)
	return true


func send_cat(plot: Vector2i, digs: bool) -> Dictionary:
	var left := randf() < 0.5  # Which way it faces: down along v, or along u.
	var cell := Vector2i(randi_range(2, 5), randi_range(2, 5))
	if not digs:
		var ways := _scoots(plot, true)
		var pick: Array = (_scoots(plot, false) if ways.is_empty() else ways).pick_random()
		left = pick[0]
		cell = pick[1]
	var target := _board.cell_to_local(plot * MergeBoard.GRID_SIZE + cell)
	var c := _cats.new_cat({"item": null, "seat": 0, "grand": false, "sand": plot, "digs": digs, "left": left, "target": target}, target)
	if String(c["state"]) == "walk_in":
		# No bush to come out of: it strolls in from the edge of the land.
		var s: Sprite2D = c["sprite"]
		c["home"] = _board.cell_to_local(plot * MergeBoard.GRID_SIZE + (Vector2i(0, cell.y) if left else Vector2i(cell.x, 0)))
		s.position = c["home"]
		s.modulate.a = 0.0
		s.create_tween().tween_property(s, "modulate:a", 1.0, 0.4)
	return c


## Whether the land is still as the cat likes it. Once its ruby lies there it doesn't mind.
func still_ok(c: Dictionary) -> bool:
	return c.get("found", false) or is_empty_sand(c["sand"])


func arrive(c: Dictionary, s: Sprite2D) -> void:
	c["state"] = "sand"
	c["t"] = 0.0
	c["steps"] = 0
	s.flip_h = c["left"]


func update_cat(c: Dictionary, s: Sprite2D) -> void:
	var t := float(c["t"])
	if not still_ok(c) or t >= (DIG_LENGTH if c["digs"] else SCOOT_LENGTH):
		if is_instance_valid(c.get("hole")):
			_fade(c["hole"])
		_cats._leave(c, s.position)
		return
	var pose := dig_pose(t) if c["digs"] else scoot_pose(t)
	s.texture = pose[0]
	s.frame = int(c["variant"]) * MergeCustomers.COLUMNS + int(pose[1])
	s.offset = -MergeCustomers.FRAME_ANCHOR
	if c["digs"]:
		_update_dig(c, s, t)
	else:
		_update_scoot(c, s, t)


func _update_dig(c: Dictionary, s: Sprite2D, t: float) -> void:
	var side := -1.0 if s.flip_h else 1.0
	if t < SNIFF_END:
		return
	if not c.has("hole"):
		c["hole"] = _mark(s.position + HOLE_AT * Vector2(side, 1.0), 0, s.flip_h)
	(c["hole"] as Sprite2D).frame = clampi(int((t - SNIFF_END) / (DIG_END - SNIFF_END) * HOLE_FRAMES), 0, HOLE_FRAMES - 1)
	if t < DIG_END:
		# A paw of sand flies out behind it with every other frame.
		var scoops := int((t - SNIFF_END) * DIG_FPS / 2.0) + 1
		if scoops > int(c["steps"]):
			c["steps"] = scoops
			_throw_sand(s.position + Vector2(-5.0 * side, -2.0), -side, 4, 1.0)
	elif t >= LOOK_END and not c.has("found"):
		c["found"] = true
		var hole: Vector2 = (c["hole"] as Sprite2D).position
		_throw_sand(hole, side, 6, 0.5)
		_board.throw_ruby(hole, 2.0, [_board.local_to_cell(s.position), _board.local_to_cell(hole)])


func _update_scoot(c: Dictionary, s: Sprite2D, t: float) -> void:
	var way := _scoot_way(s.flip_h)
	var done := scoot_distance(t)
	s.position = ((c["target"] as Vector2) + way * done).round()
	var steps := int(done * TRACK_PIECES + 0.001)
	if steps > int(c["steps"]):
		c["steps"] = steps
		var behind := s.position - way.normalized() * 6.0
		_fade(_mark(behind, TRACK, s.flip_h))
		_throw_sand(behind, -signf(way.x), 2, 0.4)


## [sheet, column] of a digging cat t seconds in.
static func dig_pose(t: float) -> Array:
	if t < SNIFF_END:
		return [MergeCustomers.MEALS, MergeCustomers.SNIFF_1 if fmod(t, 0.5) < 0.25 else MergeCustomers.SNIFF_2]
	if t < DIG_END:
		return [SHEET, DIG + int((t - SNIFF_END) * DIG_FPS) % 4]
	if t < LOOK_END:
		return [SHEET, NOSE_DOWN]
	if t < LOOK_END + 0.6:
		return [MergeCustomers.PLAY, MergeCustomers.LOOK_UP]  # Up goes the ruby.
	return [MergeCustomers.ACTIONS, MergeCustomers.SMILE if fmod(t, 1.0) < 0.7 else MergeCustomers.TAIL_UP]


static func scoot_pose(t: float) -> Array:
	if t < SIT_END:
		return [MergeCustomers.ACTIONS, MergeCustomers.CROUCH if t < 0.3 else MergeCustomers.SITTING]
	if t >= SIT_END + SCOOT_TIME:
		return [MergeCustomers.ACTIONS, INNOCENT[int((t - SIT_END - SCOOT_TIME) / 0.25) % INNOCENT.size()]]
	var pull := _pull_at(t)
	var n := int(pull[0])
	var k := float(pull[1])
	if float(PULLS[n][1]) == 0.0:
		return [MergeCustomers.ACTIONS, WATCHED[mini(int(k * WATCHED.size()), WATCHED.size() - 1)]]
	if n == PULLS.size() - 1:
		# One last push, then paws up.
		return [SHEET, SCOOT + int(k / 0.2 * 4.0) if k < 0.2 else GLIDE]
	return [SHEET, SCOOT + mini(int(k * SCOOT_FRAMES), SCOOT_FRAMES - 1)]


## How much of the way (0 to 1) a scooting cat has done. It only moves while its paws pull.
static func scoot_distance(t: float) -> float:
	if t < SIT_END:
		return 0.0
	if t >= SIT_END + SCOOT_TIME:
		return 1.0
	var pull := _pull_at(t)
	var n := int(pull[0])
	var k := float(pull[1])
	var tenths := 0.0
	for i in range(n):
		tenths += float(PULLS[i][1])
	k = 1.0 - pow(1.0 - clampf((k - 0.1) / 0.9, 0.0, 1.0), 2.0) if n == PULLS.size() - 1 else smoothstep(0.2, 0.78, k)
	return (tenths + float(PULLS[n][1]) * k) / 10.0


## [which of PULLS, how far into it (0 to 1)] t seconds into a visit.
static func _pull_at(t: float) -> Array:
	var into := t - SIT_END
	for i in range(PULLS.size()):
		if into < float(PULLS[i][0]):
			return [i, maxf(into, 0.0) / float(PULLS[i][0])]
		into -= float(PULLS[i][0])
	return [PULLS.size() - 1, 1.0]


func _mark(at: Vector2, frame: int, flip: bool) -> Sprite2D:
	var mark := Sprite2D.new()
	mark.texture = MARKS
	mark.hframes = MARK_FRAMES
	mark.frame = frame
	mark.flip_h = flip
	mark.position = at.round()
	_marks.add_child(mark)
	return mark


## The wind blows a mark away after a while.
func _fade(mark: Sprite2D) -> void:
	var tw := mark.create_tween()
	tw.tween_interval(FADE_AFTER)
	tw.tween_property(mark, "modulate:a", 0.0, FADE_TIME)
	tw.tween_callback(mark.queue_free)


## Grains of sand that fly up from `at` towards `side` (-1 left, 1 right) and drop back down.
func _throw_sand(at: Vector2, side: float, count: int, power: float) -> void:
	if not _marks.visible:
		return
	for i in range(count):
		var grain := Sprite2D.new()
		grain.texture = MergeCustomers._leaf_texture()
		grain.modulate = SAND_COLORS[randi() % SAND_COLORS.size()]
		grain.z_index = 5
		_board.add_child(grain)
		var far := randf_range(6.0, 16.0) * power * side
		var high := randf_range(7.0, 14.0) * power
		var drop := randf_range(-2.0, 4.0)
		var fly := func(k: float) -> void:
			grain.position = (at + Vector2(far * k, drop * k - sin(k * PI) * high)).round()
		fly.call(0.0)
		var tw := grain.create_tween()
		tw.tween_method(fly, 0.0, 1.0, randf_range(0.3, 0.5))
		tw.tween_property(grain, "modulate:a", 0.0, 0.3)
		tw.tween_callback(grain.queue_free)
