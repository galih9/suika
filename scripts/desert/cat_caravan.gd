class_name CatCaravan
extends RefCounted

## The rules of Cat Caravan, without anything on the screen (see scenes/desert/caravan_game.gd).
## Like Snake: a cat on a camel rides through a walled yard and never stops. Every treasure it finds adds
## a camel to the caravan behind it. With all treasures found the gate opens; the caravan goes in, every
## camel pays, and the next level is faster and has more ruins in the way. Riding into a wall, a ruin or
## its own camels ends the round. There's no clock.
##
## A place is (column, row) in squares; the gate is above GATE.

const COLUMNS := 8
const ROWS := 12
const GATE := Vector2i(4, 0)
const START := Vector2i(4, 10)  # Where a level starts, with the way in below it.
const FINDS := 6  # Kinds of treasure.
const OUT := 2  # Treasures lying about at once.
const FIRST_GOAL := 8
const MORE_GOAL := 2
const MOST_GOAL := 20
const FIRST_SPEED := 3.8  # Squares a second,
const MORE_SPEED := 0.3
const MOST_SPEED := 6.5
const HOME_SPEED := 7.5  # and into the gate.
const FIND_POINTS := 5  # Times the level, up to MOST_WORTH.
const MOST_WORTH := 5
const HOME_POINTS := 5  # For each camel that gets home.
const LATE := 0.14  # So long there's still time to turn away in front of something.
const WAIT := 0.9  # Before a level starts.
const MOST_RUINS := 9
const QUEUE := 2  # Turns that are remembered.

## Kinds of ruins. The head takes two squares, its own and the one to the right.
enum {COLUMN, BLOCKS, CACTUS, POTS, HEAD}

const WAYS: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]

var score := 0
var level := 1
var found := 0  # Treasures in this level.
var found_in_all := 0
var longest := 1  # Camels.
var brought_home := 0
var ruins := {}  # Vector2i -> kind
var finds := {}  # Vector2i -> kind
var carried: Array[int] = []  # What the camels behind the cat carry, the nearest first.
## The squares the cat came by, the last one being where it's going to right now; and how much of the way
## to it is done. Camel n is n squares behind it.
var path: Array[Vector2i] = []
var gone := 1.0
var heading := Vector2i.UP
var wait := 0.0
var _turns: Array[Vector2i] = []
var _late := 0.0
var _home := 0  # Camels through the gate, the cat's included.
var _going_home := false
var _next_kind := 0
var _over := false
var _blocked := {}
var _rng := RandomNumberGenerator.new()


func _init(seed_value: int = 0) -> void:
	if seed_value == 0:
		_rng.randomize()
	else:
		_rng.seed = seed_value
	_next_kind = _rng.randi_range(0, FINDS - 1)
	_start_level()


func is_over() -> bool:
	return _over


func is_open() -> bool:
	return found >= goal()


func is_going_home() -> bool:
	return _going_home


func camels() -> int:
	return carried.size() + 1


func goal() -> int:
	return mini(FIRST_GOAL + MORE_GOAL * (level - 1), MOST_GOAL)


func speed() -> float:
	return HOME_SPEED if _going_home else minf(FIRST_SPEED + MORE_SPEED * (level - 1), MOST_SPEED)


func ruin_count() -> int:
	return mini(3 + level, MOST_RUINS)


func find_points() -> int:
	return FIND_POINTS * mini(level, MOST_WORTH)


## Remembers a turn; going straight back isn't one. False when it changes nothing.
func turn(new_way: Vector2i) -> bool:
	if _over or _going_home or _turns.size() >= QUEUE:
		return false
	var before: Vector2i = heading if _turns.is_empty() else _turns[-1]
	# Back is where the first camel is, even while it stands in front of something.
	var back: Vector2i = path[-2] - path[-1] if _turns.is_empty() else -before
	if new_way == before or new_way == back:
		return false
	_turns.append(new_way)
	return true


## Goes on by `delta` seconds and tells what happened, in order:
## {"type": "find", "at", "kind", "points"}, {"type": "open"}, {"type": "enter"} the cat is in the gate,
## {"type": "home", "points"} a camel is in, {"type": "level"}, {"type": "bump", "way"}.
func tick(delta: float) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	if _over:
		return events
	if wait > 0.0:
		wait -= delta
		if wait > 0.0:
			return events
		delta = -wait
		wait = 0.0
	var left := delta
	while left > 0.0 and not _over and wait <= 0.0:
		if gone >= 1.0:
			var used := _next_step(left, events)
			if used < 0.0:
				break
			left -= used
			continue
		var need := (1.0 - gone) / speed()
		if left < need:
			gone += left * speed()
			break
		left -= need
		gone = 1.0
		_arrive(events)
	return events


## Where camel n is, in squares: n = 0 is the cat's.
func place(n: int) -> Vector2:
	var at := path.size() - 1 - n
	if at < 1:
		return Vector2(path[0])
	return Vector2(path[at - 1]).lerp(Vector2(path[at]), gone)


## And the way it goes.
func way(n: int) -> Vector2i:
	var at := path.size() - 1 - n
	return path[at] - path[at - 1] if at >= 1 else Vector2i.UP


## Whether the cat can't go there in the next step. The last camel leaves its square in time.
func is_blocked(cell: Vector2i) -> bool:
	if cell == GATE + Vector2i.UP:
		return not is_open()
	if not _inside(cell) or _blocked.has(cell):
		return true
	for n in range(1, carried.size()):
		if path[path.size() - 1 - n] == cell:
			return true
	return false


# --- The caravan -------------------------------------------------------------------------------------

## Picks the next square. Returns the time that took, or less than 0 when there's nothing more to do.
func _next_step(left: float, events: Array[Dictionary]) -> float:
	if _going_home:
		_go(Vector2i.UP)
		return 0.0
	if not _turns.is_empty():
		heading = _turns.pop_front()
	if not is_blocked(path[-1] + heading):
		_late = 0.0
		_go(heading)
		return 0.0
	# Right in front of something: a moment to still turn away.
	var time := minf(left, LATE - _late)
	_late += time
	if _late >= LATE - 0.0001:
		_over = true
		events.append({"type": "bump", "way": heading})
		return -1.0
	return maxf(time, 0.0001)


func _go(way_to: Vector2i) -> void:
	heading = way_to
	path.append(path[-1] + way_to)
	gone = 0.0
	if path.size() > 2 * (MOST_GOAL + 8):
		path = path.slice(-(MOST_GOAL + 8))


func _arrive(events: Array[Dictionary]) -> void:
	var at := path[-1]
	if _going_home or at.y < 0:
		if not _going_home:
			_going_home = true
			_turns.clear()
			events.append({"type": "enter"})
		if _home < camels():
			_home += 1
			brought_home += 1
			score += HOME_POINTS
			events.append({"type": "home", "points": HOME_POINTS})
		elif path[-1].y <= -camels() - 2:
			level += 1
			_start_level()
			events.append({"type": "level"})
		return
	if not finds.has(at):
		return
	var kind: int = finds[at]
	finds.erase(at)
	carried.append(kind)
	found += 1
	found_in_all += 1
	longest = maxi(longest, camels())
	score += find_points()
	events.append({"type": "find", "at": at, "kind": kind, "points": find_points()})
	if is_open():
		finds.clear()
		events.append({"type": "open"})
	else:
		_fill_up()


# --- A level -----------------------------------------------------------------------------------------

func _start_level() -> void:
	found = 0
	carried.clear()
	_home = 0
	_going_home = false
	_turns.clear()
	_late = 0.0
	heading = Vector2i.UP
	path = [START + Vector2i(0, 2), START + Vector2i.DOWN, START]
	gone = 1.0
	wait = WAIT
	_set_ruins()
	finds.clear()
	_fill_up()


## Ruins stand apart from each other, so there's always a way round and never a dead end.
func _set_ruins() -> void:
	ruins.clear()
	_blocked.clear()
	var cells: Array[Vector2i] = []
	for y in range(1, ROWS - 1):
		for x in range(COLUMNS):
			if x != GATE.x or (y > 2 and y < START.y - 4):  # The ways in and out stay free.
				cells.append(Vector2i(x, y))
	for i in range(cells.size() - 1, 0, -1):
		var j := _rng.randi_range(0, i)
		var other := cells[i]
		cells[i] = cells[j]
		cells[j] = other
	var kinds: Array[int] = [COLUMN, BLOCKS, CACTUS, POTS]
	var turn_of := _rng.randi_range(0, 3)
	for cell in cells:
		if ruins.size() >= ruin_count():
			break
		var kind: int = HEAD if level > 1 and ruins.is_empty() else kinds[(ruins.size() + turn_of) % 4]
		var takes: Array[Vector2i] = [cell]
		if kind == HEAD:
			takes.append(cell + Vector2i.RIGHT)
		if not takes.all(_has_room):
			continue
		ruins[cell] = kind
		for c in takes:
			_blocked[c] = true


## A ruin needs a free square on every side of it, or the wall right next to it, never one square of room.
func _has_room(cell: Vector2i) -> bool:
	if not _inside(cell) or (cell.x == GATE.x and (cell.y <= 2 or cell.y >= START.y - 4)):
		return false
	for y in range(-1, 2):
		for x in range(-1, 2):
			if _blocked.has(cell + Vector2i(x, y)):
				return false
	if cell.x == 0 or cell.x == COLUMNS - 1:
		if _blocked.has(cell + Vector2i(0, 2)) or _blocked.has(cell - Vector2i(0, 2)):
			return false
	return cell.x != 1 and cell.x != COLUMNS - 2 and cell.y != 1 and cell.y != ROWS - 2


func _inside(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < COLUMNS and cell.y < ROWS


func _is_free(cell: Vector2i) -> bool:
	if not _inside(cell) or _blocked.has(cell) or finds.has(cell):
		return false
	for n in range(mini(camels() + 1, path.size())):
		if path[path.size() - 1 - n] == cell:
			return false
	return true


func _fill_up() -> void:
	while finds.size() < mini(OUT, goal() - found):
		var best: Array[Vector2i] = []
		var most := -1
		for y in range(ROWS):
			for x in range(COLUMNS):
				var cell := Vector2i(x, y)
				if not _is_free(cell):
					continue
				# Not right in front of the cat, not next to the other one, and not in a corner.
				var good := 0
				if (cell - path[-1]).abs().x + (cell - path[-1]).abs().y >= 3:
					good += 4
				if finds.keys().all(func(f: Vector2i) -> bool: return (f - cell).abs().x + (f - cell).abs().y >= 4):
					good += 1
				if WAYS.filter(func(w: Vector2i) -> bool: return _inside(cell + w) and not _blocked.has(cell + w)).size() >= 3:
					good += 2
				if good > most:
					most = good
					best.clear()
				if good == most:
					best.append(cell)
		if best.is_empty():
			return
		finds[best[_rng.randi_range(0, best.size() - 1)]] = _next_kind
		_next_kind = (_next_kind + 1) % FINDS
