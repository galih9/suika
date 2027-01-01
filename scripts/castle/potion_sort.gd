class_name PotionSort
extends RefCounted

## The rules of Potion Sort, without anything on the screen (see scenes/castle/potion_game.gd).
## Every bottle holds layers of potion, bottom first. The top colour of a bottle can be poured onto the same colour or
## into an empty bottle, as much of it as fits. A full bottle of one colour is done: it gets its cork and stays as
## it is. When every potion is sorted the next level starts, with more bottles and later more layers. Each level has
## its time, and the run is over when that runs out.

## Bottles and layers of each level. From the last one on they stay the same and the time gets shorter.
const LEVELS: Array[Vector2i] = [
	Vector2i(6, 3), Vector2i(7, 3), Vector2i(7, 4), Vector2i(8, 4), Vector2i(9, 4), Vector2i(10, 4),
	Vector2i(11, 5), Vector2i(12, 5), Vector2i(13, 5), Vector2i(14, 6), Vector2i(15, 6), Vector2i(16, 6),
]
const MOST_BOTTLES := 16
const MOST_LAYERS := 6
const COLORS := 8  # With more bottles than that some colours fill two.
const EMPTY := 2  # Bottles that start empty.
const START_TIME := 25.0  # A level's time: this and so much for every layer of potion.
const LAYER_TIME := 2.5
const FASTER := 0.92  # After the last of LEVELS, each level has this share of the time of the one before,
const LEAST_TIME := 0.5  # down to this.
const LAYER_POINTS := 5  # For every layer of a finished bottle.
const CLEAR_POINTS := 50  # For a level, and 1 for every second left.
const SOLVER_STEPS := 600  # Gives up on a deal after looking at this many positions,
const DEALS := 40  # and after this many deals makes an easier one.

var level := 1
var bottles: Array[PackedInt32Array] = []
var layers := 3
var score := 0
var finished := 0  # Bottles, in the whole run.
var time_left := 0.0
var time_all := 1.0
var _over := false
var _cleared := false
var _history: Array[Dictionary] = []
var _rng := RandomNumberGenerator.new()


func _init(seed_value: int = 0) -> void:
	if seed_value != 0:
		_rng.seed = seed_value
	else:
		_rng.randomize()
	_deal()


static func size_of(at_level: int) -> Vector2i:
	return LEVELS[clampi(at_level, 1, LEVELS.size()) - 1]


static func time_for(at_level: int) -> float:
	var s := size_of(at_level)
	var extra := maxi(at_level - LEVELS.size(), 0)
	return roundf((START_TIME + LAYER_TIME * (s.x - EMPTY) * s.y) * maxf(pow(FASTER, extra), LEAST_TIME))


func _deal() -> void:
	var s := size_of(level)
	layers = s.y
	_history.clear()
	_cleared = false
	time_all = time_for(level)
	time_left = time_all
	var full := s.x - EMPTY
	for n in range(DEALS + 1):
		bottles = _mixed(full, mini(COLORS, full) if n < DEALS else 3)
		if not solve(bottles, layers).is_empty():
			return


func _mixed(full: int, colors: int) -> Array[PackedInt32Array]:
	var order := range(COLORS)
	_shuffle(order)
	var all := []
	for b in range(full):
		for i in range(layers):
			all.append(order[b % colors])
	var out: Array[PackedInt32Array] = []
	for attempt in range(50):
		_shuffle(all)
		out = []
		for b in range(full):
			out.append(PackedInt32Array(all.slice(b * layers, (b + 1) * layers)))
		if not out.any(func(b: PackedInt32Array) -> bool: return _is_plain(b)):
			break
	for b in range(EMPTY):
		out.append(PackedInt32Array())
	return out


func _shuffle(list: Array) -> void:
	for i in range(list.size() - 1, 0, -1):
		var j := _rng.randi_range(0, i)
		var was = list[i]
		list[i] = list[j]
		list[j] = was


static func _is_plain(b: PackedInt32Array) -> bool:
	return not b.is_empty() and b.count(b[0]) == b.size()


## How many layers of the top colour lie on each other.
static func top_count(b: PackedInt32Array) -> int:
	var n := 0
	while n < b.size() and b[b.size() - 1 - n] == b[b.size() - 1]:
		n += 1
	return n


static func _amount(from: PackedInt32Array, to: PackedInt32Array, room: int) -> int:
	if from.is_empty() or to.size() >= room or (not to.is_empty() and to[-1] != from[-1]):
		return 0
	return mini(top_count(from), room - to.size())


## A way to sort them, as a list of [from, to], or [] if none was found.
static func solve(start: Array[PackedInt32Array], room: int) -> Array[Vector2i]:
	var seen := {}
	var path: Array[Vector2i] = []
	var steps := [0]
	return path if _search(start, room, seen, path, steps) else ([] as Array[Vector2i])


static func _search(now: Array[PackedInt32Array], room: int, seen: Dictionary, path: Array[Vector2i], steps: Array) -> bool:
	if _all_sorted(now, room):
		return true
	var codes := PackedInt64Array()
	for bottle in now:  # Which bottle is where makes no difference.
		var number := 0
		for color in bottle:
			number = number * (COLORS + 1) + color + 1
		codes.append(number)
	codes.sort()
	var code := hash(codes)
	if seen.has(code) or steps[0] >= SOLVER_STEPS:
		return false
	seen[code] = true
	steps[0] += 1
	var moves: Array[Vector3i] = []
	for a in range(now.size()):
		if now[a].is_empty() or (now[a].size() == room and _is_plain(now[a])):
			continue
		var top := top_count(now[a])
		var tried_empty := false
		for b in range(now.size()):
			if a == b:
				continue
			var n := _amount(now[a], now[b], room)
			if n == 0:
				continue
			if now[b].is_empty():
				if tried_empty or top == now[a].size():  # Any empty bottle is as good as the other.
					continue
				tried_empty = true
				moves.append(Vector3i(a, b, top))
			else:
				moves.append(Vector3i(a, b, 10 + n + (20 if n == top else 0) + (40 if top == now[a].size() else 0)))
	moves.sort_custom(func(x: Vector3i, y: Vector3i) -> bool: return x.z > y.z)
	for m in moves:
		var n := _amount(now[m.x], now[m.y], room)
		var next := now.duplicate()
		var color := now[m.x][-1]
		next[m.x] = now[m.x].slice(0, now[m.x].size() - n)
		var to := now[m.y].duplicate()
		for i in range(n):
			to.append(color)
		next[m.y] = to
		path.append(Vector2i(m.x, m.y))
		if _search(next, room, seen, path, steps):
			return true
		path.pop_back()
	return false


static func _all_sorted(now: Array[PackedInt32Array], room: int) -> bool:
	for b in now:
		if not b.is_empty() and not (b.size() == room and _is_plain(b)):
			return false
	return true


func is_done(bottle: int) -> bool:
	return bottles[bottle].size() == layers and _is_plain(bottles[bottle])


## Layers that would go from one bottle to another, 0 if they can't.
func amount(from: int, to: int) -> int:
	return 0 if from == to or is_done(from) else _amount(bottles[from], bottles[to], layers)


## Pours, and returns what happened: {} if it can't be done, or {"color", "count", "done" (the bottle is finished),
## "clear" (so is the level), "points"}.
func pour(from: int, to: int) -> Dictionary:
	var n := amount(from, to)
	if n == 0 or _over or _cleared:
		return {}
	_history.append({"bottles": bottles.duplicate(), "score": score, "finished": finished})
	var color := bottles[from][-1]
	bottles[from] = bottles[from].slice(0, bottles[from].size() - n)
	var into := bottles[to].duplicate()  # The history keeps the old one.
	for i in range(n):
		into.append(color)
	bottles[to] = into
	var out := {"color": color, "count": n, "done": is_done(to), "clear": false, "points": 0}
	if out["done"]:
		finished += 1
		out["points"] = layers * LAYER_POINTS
		score += out["points"]
		if _all_sorted(bottles, layers):
			_cleared = true
			out["clear"] = true
	return out


## The points for a sorted level, once its last potion is in the bottle.
func take_clear_points() -> int:
	var points := CLEAR_POINTS + floori(time_left)
	score += points
	return points


func can_undo() -> bool:
	return not _history.is_empty() and not _over and not _cleared


func undo() -> bool:
	if not can_undo():
		return false
	_go_back(_history.pop_back())
	return true


## Back to how the level began. The time that's gone stays gone.
func start_over() -> bool:
	if not can_undo():
		return false
	_go_back(_history[0])
	_history.clear()
	return true


func _go_back(to: Dictionary) -> void:
	bottles.assign(to["bottles"])
	score = to["score"]
	finished = to["finished"]


## Whether anything useful can still be poured. Pouring a bottle of one colour into an empty one doesn't help.
func is_stuck() -> bool:
	if _cleared:
		return false
	for a in range(bottles.size()):
		for b in range(bottles.size()):
			if amount(a, b) > 0 and not (bottles[b].is_empty() and _is_plain(bottles[a])):
				return false
	return true


func is_cleared() -> bool:
	return _cleared


func next_level() -> void:
	level += 1
	_deal()


## Time goes by. Returns whether it just ran out.
func step(delta: float) -> bool:
	if _over or _cleared:
		return false
	time_left = maxf(time_left - delta, 0.0)
	_over = time_left <= 0.0
	return _over


func is_over() -> bool:
	return _over
