class_name FruitShoot
extends RefCounted

## The rules of Fruit Shooter, without anything on the screen (see scenes/summer/shoot_game.gd).
## The cat throws a fruit up at rows of fruits; it bounces off the palm trunks and sticks where it
## touches the others. Three or more of a kind that touch pop, and fruits that aren't held by anything
## after that drop into the baskets. Every few throws a new row pushes all of them down; the round is
## over when they come down to the flags. There's no clock.
##
## Places are in art pixels of shoot_field.png, x from 0 to 180. A cell is (column, row), row 0 on top.
## Every other row is half a fruit further to the right.

const COLUMNS := 8
const ROWS := 11  # A fruit below these ends the round.
const START_ROWS := 5
const LEAST_ROWS := 4  # A new level fills up to this many.
const KINDS := 7
const FIRST := Vector2(15, 65)  # The middle of the first fruit.
const ACROSS := 20.0
const DOWN := 17.4
const LEFT := 15.0  # Where the middle of a thrown fruit bounces.
const RIGHT := 165.0
const LAUNCH := Vector2(90, 284)
const HIT := 17.0  # Closer than this to another one it sticks. Less than a fruit's width, so gaps can be hit.
const MOST_ANGLE := 1.25  # From straight up, in radians.
const SPEED := 430.0
const PAUSE := 0.2  # From one throw to the next,
const ROW_PAUSE := 0.4  # and when a row came in between.
const MATCH := 3
const POP_POINTS := 1
const DROP_POINTS := 2
const CLEAR_POINTS := 50
const MOST_STREAK := 5  # Throws in a row that pop multiply the points, up to this.
const SAME := 0.42  # How often a fruit of a new row is like one of its neighbors.

var score := 0
var level := 1
var done := 0  # Fruits cleared in this level.
var cleared := 0  # And in all.
var streak := 0
var best_streak := 0
var thrown := 0
var fruits := {}  # Vector2i cell -> kind
var kind := 0  # In the cat's hands,
var next := 0  # and after that.
var angle := 0.0
## The fruit on its way, empty when there's none: {"kind", "path", "cell", "length", "gone"}
var flying := {}
var _shift := 0  # 1 when the first row is the one further to the right.
var _count := 0  # Throws since the last new row.
var _wait := 0.0
var _over := false
var _rng := RandomNumberGenerator.new()


func _init(seed_value: int = 0) -> void:
	if seed_value == 0:
		_rng.randomize()
	else:
		_rng.seed = seed_value
	for i in range(START_ROWS):
		_add_row()
	kind = _pick()
	next = _pick()


func is_over() -> bool:
	return _over


func is_ready() -> bool:
	return not _over and flying.is_empty() and _wait <= 0.0


## Fruits to clear in this level.
func goal() -> int:
	return 30 + 10 * level


## Kinds of fruit in this level.
func kinds() -> int:
	return mini(KINDS, 4 + level / 2)


## Throws from one new row to the next.
func row_every() -> int:
	return maxi(4, 9 - level)


func row_in() -> int:
	return row_every() - _count


func place(cell: Vector2i) -> Vector2:
	return FIRST + Vector2(cell.x * ACROSS + 0.5 * ACROSS * float((cell.y + _shift) % 2), cell.y * DOWN)


func neighbors(cell: Vector2i) -> Array[Vector2i]:
	var side := cell.x - 1 + (cell.y + _shift) % 2
	return [
		Vector2i(cell.x - 1, cell.y), Vector2i(cell.x + 1, cell.y),
		Vector2i(side, cell.y - 1), Vector2i(side + 1, cell.y - 1),
		Vector2i(side, cell.y + 1), Vector2i(side + 1, cell.y + 1),
	]


func rows_used() -> int:
	var rows := 0
	for cell: Vector2i in fruits:
		rows = maxi(rows, cell.y + 1)
	return rows


## Points at `at`; anything below the cat counts as far to that side.
func aim_at(at: Vector2) -> void:
	var to := at - LAUNCH
	angle = clampf(atan2(to.x, maxf(-to.y, 0.01)), -MOST_ANGLE, MOST_ANGLE)


func swap() -> bool:
	if not is_ready() or kind == next:
		return false
	var was := kind
	kind = next
	next = was
	return true


## Where a throw at this angle goes: {"path": corners, "cell": where it sticks, "length"}
func trace(toward: float) -> Dictionary:
	var at := LAUNCH
	var way := Vector2(sin(toward), -cos(toward))
	var path := PackedVector2Array([at])
	var length := 0.0
	while true:
		var go := (FIRST.y - at.y) / way.y  # Up to the first row,
		var bounce := false
		if absf(way.x) > 0.0001:  # a trunk
			var wall := ((RIGHT if way.x > 0.0 else LEFT) - at.x) / way.x
			if wall < go:
				go = wall
				bounce = true
		for cell: Vector2i in fruits:  # or a fruit, whatever comes first.
			var to := place(cell) - at
			var along := to.dot(way)
			var off := to.length_squared() - along * along
			if along > 0.0 and off < HIT * HIT:
				var hit := along - sqrt(HIT * HIT - off)
				if hit < go:
					go = maxf(hit, 0.0)
					bounce = false
		at += way * go
		length += go
		path.append(at)
		if not bounce:
			break
		way.x = -way.x
	return {"path": path, "cell": _free_cell(at), "length": length}


## The free cell closest to `at` that's held by the first row or another fruit.
func _free_cell(at: Vector2) -> Vector2i:
	var best := Vector2i.ZERO
	var closest := INF
	var row := floori((at.y - FIRST.y) / DOWN)
	for y in range(maxi(row - 1, 0), row + 3):
		for x in range(COLUMNS):
			var cell := Vector2i(x, y)
			if fruits.has(cell):
				continue
			var far := place(cell).distance_squared_to(at)
			if far < closest and (y == 0 or neighbors(cell).any(func(c: Vector2i) -> bool: return fruits.has(c))):
				closest = far
				best = cell
	return best


func throw_fruit() -> bool:
	if not is_ready():
		return false
	flying = trace(angle)
	flying["kind"] = kind
	flying["gone"] = 0.0
	thrown += 1
	kind = next
	next = _pick()
	return true


## The place `far` pixels along a path.
static func along(path: PackedVector2Array, far: float) -> Vector2:
	for i in range(path.size() - 1):
		var part := path[i].distance_to(path[i + 1])
		if far < part:
			return path[i].lerp(path[i + 1], maxf(far, 0.0) / part)
		far -= part
	return path[-1]


## Goes on by `delta` seconds. Returns what happened, in order:
## {"type": "land", "cell", "at", "kind"}
## {"type": "pop", "at": [places], "kind", "points", "streak"}
## {"type": "drop", "fruits": [{"at", "kind"}], "points"}
## {"type": "clear", "points"}, {"type": "level"}, {"type": "rows", "count"}, {"type": "over"}
func tick(delta: float) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	if _over:
		return events
	_wait = maxf(_wait - delta, 0.0)
	if flying.is_empty():
		return events
	flying["gone"] += SPEED * delta
	if flying["gone"] >= flying["length"]:
		var cell: Vector2i = flying["cell"]
		var what: int = flying["kind"]
		flying = {}
		_land(cell, what, events)
	return events


func _land(cell: Vector2i, what: int, events: Array[Dictionary]) -> void:
	_wait = PAUSE
	fruits[cell] = what
	events.append({"type": "land", "cell": cell, "at": place(cell), "kind": what})
	var group := _connected([cell], what)
	if group.size() < MATCH:
		streak = 0
	else:
		streak += 1
		best_streak = maxi(best_streak, streak)
		var times := mini(streak, MOST_STREAK)
		var places: Array[Vector2] = []
		for c in group:
			places.append(place(c))
			fruits.erase(c)
		var points := group.size() * POP_POINTS * times
		score += points
		events.append({"type": "pop", "at": places, "kind": what, "points": points, "streak": streak})
		var loose := _loose()
		if not loose.is_empty():
			var falling: Array[Dictionary] = []
			for c in loose:
				falling.append({"at": place(c), "kind": fruits[c]})
				fruits.erase(c)
			points = loose.size() * DROP_POINTS * times
			score += points
			events.append({"type": "drop", "fruits": falling, "points": points})
		done += group.size() + loose.size()
		cleared += group.size() + loose.size()
	_count += 1
	var rows := 0
	if fruits.is_empty():
		score += CLEAR_POINTS
		events.append({"type": "clear", "points": CLEAR_POINTS})
		rows = START_ROWS
	if done >= goal():
		done -= goal()
		level += 1
		events.append({"type": "level"})
		rows = maxi(rows, LEAST_ROWS - rows_used())
	if _count >= row_every():
		_count = 0
		rows = maxi(rows, 1)
	for i in range(rows):
		_add_row()
	if rows > 0:
		_wait = ROW_PAUSE
		events.append({"type": "rows", "count": rows})
	_keep_useful()
	if rows_used() > ROWS:
		_over = true
		events.append({"type": "over"})


## All cells that hang together with these: of one kind, or of any when it's less than 0.
func _connected(from: Array[Vector2i], what: int) -> Array[Vector2i]:
	var found := from.duplicate()
	var seen := {}
	for cell in found:
		seen[cell] = true
	var i := 0
	while i < found.size():
		for cell in neighbors(found[i]):
			if fruits.has(cell) and not seen.has(cell) and (what < 0 or fruits[cell] == what):
				seen[cell] = true
				found.append(cell)
		i += 1
	return found


## Fruits that don't hang on the first row any more.
func _loose() -> Array[Vector2i]:
	var top: Array[Vector2i] = []
	for cell: Vector2i in fruits:
		if cell.y == 0:
			top.append(cell)
	var held := {}
	for cell in _connected(top, -1):
		held[cell] = true
	var loose: Array[Vector2i] = []
	for cell: Vector2i in fruits:
		if not held.has(cell):
			loose.append(cell)
	return loose


func _add_row() -> void:
	var moved := {}
	for cell: Vector2i in fruits:
		moved[cell + Vector2i.DOWN] = fruits[cell]
	fruits = moved
	_shift = 1 - _shift
	for x in range(COLUMNS):
		var near: Array[int] = []
		for cell in neighbors(Vector2i(x, 0)):
			if fruits.has(cell):
				near.append(fruits[cell])
		var same := not near.is_empty() and _rng.randf() < SAME
		fruits[Vector2i(x, 0)] = near[_rng.randi() % near.size()] if same else _rng.randi() % kinds()


## Only kinds that are still up there come.
func _pick() -> int:
	var there := {}
	for cell: Vector2i in fruits:
		there[fruits[cell]] = true
	if there.is_empty():
		return _rng.randi() % kinds()
	var list := there.keys()
	list.sort()
	return list[_rng.randi() % list.size()]


func _keep_useful() -> void:
	var there := fruits.values()
	if not there.has(kind):
		kind = _pick()
	if not there.has(next):
		next = _pick()
