class_name SkiRace
extends RefCounted

## The rules of the ski race, without anything on the screen (see scenes/ski/ski_game.gd). Cats ski
## down a track of four lanes. A lightning coin makes a cat faster for a moment; rocks, logs and
## snowballs make it tumble, and ice makes it slide into the lane next to it. Coming in first opens the
## next level, with more in the way and faster cats; any other place ends the run.
##
## Lengths are in art pixels, seconds are seconds. A cat is where its skis are: "d" is how far down the
## track, "x" the lane (in between while it switches) and "lane" the lane it's in or on its way to. Cat 0
## is the player's. What's on the track has "kind", "lane" (a log's is its left one), "d" and "look".

enum Thing { ROCK, LOG, ICE, BALL, BOLT }

const LANES := 4
const MOST_CATS := 6
const COUNTDOWN := 2.4  # The start: 3, 2, 1, GO!
const RACE_TIME := 30.0  # About how long a level takes.
const BOOST_GAIN := 1.2  # Boosts make up for tumbles and more: the length of a level counts on that.
const SPEED := 122.0  # At level 1, and so much more with every level, up to a point.
const SPEED_STEP := 6.0
const SPEED_MOST := 164.0
const BOOST := 1.6
const BOOST_TIME := 1.7
const TUMBLE_TIME := 0.95
const TUMBLE_SPEED := 26.0
const SAFE_TIME := 0.6  # After a tumble nothing else can hit the cat for a moment.
const SLIP_TIME := 0.55
const LANE_TIME := 0.22  # To the next lane.
const LONG := 56.0  # Between two cats behind each other.
const BESIDE := 40.0  # A cat this close in the next lane is in the way.
const REACH := 11.0
const BALL_SPEED := 12.0
const BALL_SIGHT := 260.0  # Snowballs start to roll when the player is this close.
const FIRST_ROW := 300.0
const LAST_ROW := 130.0  # Nothing is in the way this close to the finish.
const ROW_GAPS: Array[float] = [80.0, 90.0, 100.0]
const PLACE_POINTS: Array[int] = [100, 60, 30, 10, 10, 10]
const LEVEL_POINTS := 20  # For coming in first, times the level.
const BOLT_POINTS := 5
## The other cats. How fast they are next to the player (more every level, up to a point), how much they
## differ, how much they care for boosters and how often they don't see what's in the way.
const RIVAL_SPEED := 0.925
const RIVAL_STEP := 0.02
const RIVAL_MOST := 1.12
const RIVAL_SPREAD := 0.025
const RIVAL_GREED := 0.5
const RIVAL_GREED_STEP := 0.06
const RIVAL_MISS := 0.28
const RIVAL_MISS_STEP := 0.035
const RIVAL_MISS_LEAST := 0.08
const THINK := 0.1  # Seconds between two looks ahead.

var level := 1
var length := 0.0
var speed := SPEED
var time := -COUNTDOWN  # Below 0 before the start.
var points := 0
var bolts := 0
var pushed := false  # Whether the last steer pushed another cat.
var things: Array[Dictionary] = []
var cats: Array[Dictionary] = []
var _rng := RandomNumberGenerator.new()
var _first := 0  # Things before this one are far behind everyone.


func _init(seed_value: int = 0, first_level: int = 1) -> void:
	if seed_value != 0:
		_rng.seed = seed_value
	else:
		_rng.randomize()
	_set_up(first_level)


static func cat_count(for_level: int) -> int:
	return 4 if for_level < 2 else 5 if for_level < 4 else MOST_CATS


func next_level() -> void:
	_set_up(level + 1)


func _set_up(new_level: int) -> void:
	level = new_level
	time = -COUNTDOWN
	speed = minf(SPEED + SPEED_STEP * float(level - 1), SPEED_MOST)
	length = roundf(speed * RACE_TIME * BOOST_GAIN)
	_first = 0
	_lay_track()
	cats.clear()
	var lanes := [1, 0, 2, 3, 0, 3]
	var pace := minf(RIVAL_SPEED + RIVAL_STEP * float(level - 1), RIVAL_MOST)
	for i in range(cat_count(level)):
		var lane: int = lanes[i]
		var base := speed if i == 0 else speed * (pace + _rng.randf_range(-RIVAL_SPREAD, RIVAL_SPREAD))
		cats.append({
			"lane": lane, "x": float(lane), "d": 0.0 if i < LANES else -LONG - 8.0, "v": 0.0, "base": base,
			"boost": 0.0, "tumble": 0.0, "safe": 0.0, "slip": 0.0, "finish": -1.0,
			"think": _rng.randf() * THINK, "met": {}, "missed": {},
		})


## Rows of things to get round. Every row leaves a lane open, next to or straight on from an open one of
## the row before.
func _lay_track() -> void:
	things.clear()
	var stretch := speed / SPEED
	var d := FIRST_ROW
	var open: Array[int] = [0, 1, 2, 3]
	while d < length - LAST_ROW:
		var row: Array[Dictionary] = []
		var now_open: Array[int] = []
		for tries in range(12):
			row = _make_row(d)
			now_open = _open_lanes(row)
			if now_open.any(func(l: int) -> bool: return open.any(func(o: int) -> bool: return absi(o - l) <= 1)):
				break
		things.append_array(row)
		open = now_open
		if _rng.randf() < 0.6:
			var ahead := 0.0 if _rng.randf() < 0.5 else 44.0 * stretch
			things.append({"kind": Thing.BOLT, "lane": open[_rng.randi() % open.size()], "d": d + ahead, "look": 0})
		var rolls := row.any(func(o: Dictionary) -> bool: return o["kind"] == Thing.BALL)
		d += (ROW_GAPS[_rng.randi() % ROW_GAPS.size()] + (28.0 if rolls else 0.0)) * stretch
	things.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["d"] < b["d"])
	for i in range(things.size()):
		things[i]["id"] = i


func _make_row(d: float) -> Array[Dictionary]:
	var row: Array[Dictionary] = []
	if level >= 2 and _rng.randf() < 0.28:
		row.append({"kind": Thing.LOG, "lane": _rng.randi() % (LANES - 1), "d": d, "look": 0})
		return row
	var many := 2
	if _rng.randf() < 0.6 - 0.15 * float(level - 1):
		many = 1
	elif level >= 5 and _rng.randf() < minf(0.12 * float(level - 4), 0.4):
		many = 3
	var lanes := [0, 1, 2, 3]
	for i in range(many):
		var lane: int = lanes.pop_at(_rng.randi() % lanes.size())
		var kind := Thing.ROCK
		if level >= 3 and _rng.randf() < 0.25:
			kind = Thing.ICE
		elif level >= 4 and _rng.randf() < 0.3:
			kind = Thing.BALL
		row.append({"kind": kind, "lane": lane, "d": d + _rng.randf_range(-8.0, 8.0), "look": _rng.randi() % 3})
	return row


func _open_lanes(row: Array[Dictionary]) -> Array[int]:
	var open: Array[int] = []
	for l in range(LANES):
		if not row.any(func(o: Dictionary) -> bool: return covers(o, l)):
			open.append(l)
	return open


static func covers(thing: Dictionary, lane: int) -> bool:
	return lane == thing["lane"] or (thing["kind"] == Thing.LOG and lane == int(thing["lane"]) + 1)


## The cats from first to last (numbers in `cats`).
func order() -> Array[int]:
	var list: Array[int] = []
	list.assign(range(cats.size()))
	list.sort_custom(func(a: int, b: int) -> bool:
		var one := cats[a]
		var two := cats[b]
		if one["finish"] >= 0.0 and two["finish"] >= 0.0:
			return one["finish"] < two["finish"]
		if one["finish"] >= 0.0 or two["finish"] >= 0.0:
			return one["finish"] >= 0.0
		return one["d"] > two["d"] if one["d"] != two["d"] else a < b
	)
	return list


## The player's place, from 1.
func place() -> int:
	return order().find(0) + 1


func is_finished() -> bool:
	return cats[0]["finish"] >= 0.0


## A cat's time, or what it will be about if it's still on its way.
func finish_time(cat: int) -> float:
	var c := cats[cat]
	return c["finish"] if c["finish"] >= 0.0 else time + maxf(length - c["d"], 0.0) / float(c["base"])


## The player goes to the lane on the left (-1) or right (1). A cat that's in the way there is pushed on
## to the next lane, or has to brake. False if it's not possible: at the edge, or while it tumbles or slides.
func steer(way: int) -> bool:
	var c := cats[0]
	if time < 0.0 or is_finished() or not _in_control(c):
		return false
	var to := int(c["lane"]) + way
	if way == 0 or to < 0 or to >= LANES:
		return false
	pushed = false
	for e in cats:
		if is_same(e, c) or not _blocks(e, c, to):
			continue
		pushed = true
		var on := to + way
		if on >= 0 and on < LANES and _in_control(e) and not _is_beside(e, on):
			e["lane"] = on
			e["think"] = LANE_TIME + 0.2
		elif e["d"] <= c["d"] + 12.0:
			e["v"] *= 0.35
		else:
			e["v"] = maxf(e["v"], c["v"]) * 1.25  # It's a bit ahead: out of the way to the front.
	c["lane"] = to
	return true


func _in_control(c: Dictionary) -> bool:
	return c["tumble"] <= 0.0 and c["slip"] <= 0.0


func _is_beside(c: Dictionary, lane: int) -> bool:
	for e in cats:
		if not is_same(e, c) and _blocks(e, c, lane):
			return true
	return false


func _blocks(e: Dictionary, c: Dictionary, lane: int) -> bool:
	return absf(e["d"] - c["d"]) < BESIDE and (e["lane"] == lane or absf(e["x"] - lane) < 0.6)


## Goes on by `delta` seconds and tells what happened: {"type", "cat"} with the types "go", "boost",
## "tumble", "slip" (and "thing"), and "finish" for the player ("place" and "points").
func tick(delta: float) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	var before := time
	time += delta
	if time < 0.0:
		return events
	if before < 0.0:
		events.append({"type": "go", "cat": -1})
	var last := INF
	for c in cats:
		last = minf(last, c["d"])
	while _first < things.size() and things[_first]["d"] < last - 80.0:
		_first += 1
	for o in _near(cats[0]["d"], 0.0, BALL_SIGHT):
		if o["kind"] == Thing.BALL:
			o["d"] += BALL_SPEED * delta
	for i in range(cats.size()):
		_move(i, delta, events)
	return events


## Things between `back` behind and `ahead` in front of a place.
func _near(d: float, back: float, ahead: float) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for i in range(_first, things.size()):
		var at: float = things[i]["d"] - d
		if at > ahead + 60.0:  # Snowballs may be a little out of order.
			break
		if at >= -back and at <= ahead:
			out.append(things[i])
	return out


func _move(i: int, delta: float, events: Array[Dictionary]) -> void:
	var c := cats[i]
	var done: bool = c["finish"] >= 0.0
	if i > 0 and not done and _in_control(c):
		c["think"] -= delta
		if c["think"] <= 0.0 and absf(c["x"] - c["lane"]) < 0.05:
			c["think"] = THINK
			var greed := minf(RIVAL_GREED + RIVAL_GREED_STEP * float(level - 1), 1.0)
			_think(c, greed, maxf(RIVAL_MISS - RIVAL_MISS_STEP * float(level - 1), RIVAL_MISS_LEAST))
	c["x"] = move_toward(c["x"], float(c["lane"]), delta / LANE_TIME)
	var want: float = c["base"] * (BOOST if c["boost"] > 0.0 else 1.0)
	if i > 0 and not done:
		# Nobody gets too far away from the player.
		want *= 1.0 - clampf((c["d"] - cats[0]["d"]) / 220.0, -1.0, 1.0) * 0.05
	if c["tumble"] > 0.0:
		want = TUMBLE_SPEED
	elif c["slip"] > 0.0:
		want *= 0.75
	if done:
		want = maxf(60.0 - (c["d"] - length) * 0.55, 0.0)
	for e in cats:
		# Behind another cat, there's no going faster than it.
		if not is_same(e, c) and absf(e["x"] - c["x"]) < 0.55:
			var gap: float = e["d"] - c["d"]
			if gap > 0.0 and gap < LONG + 4.0:
				want = minf(want, e["v"] * (0.9 if gap < LONG - 2.0 else 1.0))
	c["v"] += (want - c["v"]) * minf(1.0, delta * (9.0 if c["tumble"] > 0.0 else 4.0))
	c["d"] += c["v"] * delta
	for key: String in ["boost", "tumble", "slip"]:
		c[key] = maxf(c[key] - delta, 0.0)
	c["safe"] = maxf(c["safe"] - delta, 0.0) if c["tumble"] <= 0.0 else SAFE_TIME
	if done:
		return
	_meet(i, events)
	if c["d"] >= length:
		c["finish"] = time
		if i == 0:
			var came := place()
			var won := PLACE_POINTS[came - 1] + (LEVEL_POINTS * level if came == 1 else 0)
			points += won
			events.append({"type": "finish", "cat": 0, "place": came, "points": won})


func _meet(i: int, events: Array[Dictionary]) -> void:
	var c := cats[i]
	for o in _near(c["d"], REACH, REACH):
		if (c["met"] as Dictionary).has(o["id"]) or not covers(o, roundi(c["x"])) or o.has("taken"):
			continue
		if o["kind"] == Thing.BOLT:
			c["boost"] = BOOST_TIME
			c["met"][o["id"]] = true
			if i == 0:
				o["taken"] = true
				bolts += 1
				points += BOLT_POINTS
			events.append({"type": "boost", "cat": i, "thing": o})
		elif c["tumble"] <= 0.0 and c["safe"] <= 0.0:
			c["met"][o["id"]] = true
			if o["kind"] == Thing.ICE:
				_slip(c)
				events.append({"type": "slip", "cat": i, "thing": o})
			else:
				c["tumble"] = TUMBLE_TIME
				c["boost"] = 0.0
				events.append({"type": "tumble", "cat": i, "thing": o})


## Ice: the cat slides on the way it was going, or to a side it can go to.
func _slip(c: Dictionary) -> void:
	c["slip"] = SLIP_TIME
	var way := signi(roundi((float(c["lane"]) - c["x"]) * 4.0))
	if way == 0:
		way = 1 if _rng.randf() < 0.5 else -1
	for w: int in [way, -way]:
		var to := roundi(c["x"]) + w
		if to >= 0 and to < LANES and not _is_beside(c, to):
			c["lane"] = to
			return


## Another cat (or the player's, in the tests) looks at its lane and those next to it, and goes for the best one.
func _think(c: Dictionary, greed: float, miss: float) -> void:
	var near := _near(c["d"], 34.0, 150.0)
	var here: int = c["lane"]
	var worth: Array[float] = []
	for lane in range(LANES):
		var w := 0.0
		for o in near:
			if not covers(o, lane) or (c["met"] as Dictionary).has(o["id"]) or o.has("taken"):
				continue
			var gap: float = o["d"] - c["d"]
			if o["kind"] == Thing.BOLT:
				if gap > -5.0:
					w += greed * (40.0 - gap * 0.12)
			elif gap < 150.0 and (gap > -5.0 or lane != here):
				if not (c["missed"] as Dictionary).has(o["id"]):
					c["missed"][o["id"]] = _rng.randf() < miss
				if not c["missed"][o["id"]]:
					w -= 150.0 - gap
		for e in cats:
			var gap: float = e["d"] - c["d"]
			if not is_same(e, c) and gap > 0.0 and gap < 90.0 and e["v"] <= c["v"] + 8.0 and (e["lane"] == lane or absf(e["x"] - lane) < 0.6):
				w -= 30.0 - gap * 0.2
		worth.append(w)
	var best := -INF
	var to := here
	for lane: int in [here, here - 1, here + 1]:
		if lane < 0 or lane >= LANES or (lane != here and not is_same(c, cats[0]) and _is_beside(c, lane)):
			continue
		# A lane is also as good as what can be reached from it.
		var after := worth[lane]
		for side: int in [lane - 1, lane + 1]:
			if side >= 0 and side < LANES:
				after = maxf(after, worth[side])
		var w := worth[lane] + after * 0.5 - (0.0 if lane == here else 6.0)
		if w > best:
			best = w
			to = lane
	if is_same(c, cats[0]):
		steer(to - here)
	else:
		c["lane"] = to
