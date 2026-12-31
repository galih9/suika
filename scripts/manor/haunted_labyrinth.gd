class_name HauntedLabyrinth
extends RefCounted

## The rules of Haunted Labyrinth, without anything on the screen (see scenes/manor/labyrinth_game.gd).
## A cat that never stops running eats every candy in a maze while ghost cats hunt it. A lantern scares the
## ghosts for a moment, and then the cat can catch them. Every maze is made up anew, the same on its left and
## right, without dead ends. The longer the run, the faster and the smarter the ghosts (see rank): at first
## they often take a wrong turn and stop hunting now and then, later they know the shortest way, go where the
## cat is about to be and don't walk behind each other.
##
## Places are squares of the maze, x from the left and y from the top.

enum {CHASER, AHEAD, OTHER_SIDE, SHY, FAR_AHEAD}  # How a ghost hunts; also its row in the sheet.
enum {HOME, OUT, SCARED, EYES}

const COLUMNS := 15
const ROWS := 19
const WAYS: Array[Vector2i] = [Vector2i.UP, Vector2i.LEFT, Vector2i.DOWN, Vector2i.RIGHT]
const CRYPT := Rect2i(6, 8, 3, 3)  # The ghosts live here,
const DOOR := Vector2i(7, 10)
const GATE := Vector2i(7, 11)  # and come out on this square.
const START := Vector2i(7, 15)
const TUNNEL := 9  # The row that goes out on one side and in on the other.
const LANTERNS: Array[Vector2i] = [Vector2i(1, 3), Vector2i(13, 3), Vector2i(1, 15), Vector2i(13, 15)]
const CORNERS: Array[Vector2i] = [Vector2i(13, 1), Vector2i(1, 1), Vector2i(13, 17), Vector2i(1, 17), Vector2i(7, 1)]
const MORE_WAYS := 2  # Walls opened after there are no dead ends left.

const HEARTS := 3
const CANDY_POINTS := 1
const LANTERN_POINTS := 5
const GHOST_POINTS: Array[int] = [10, 20, 40, 80, 80]  # One after the other with the same lantern.
const MAZE_POINTS := 30
const TREAT_POINTS := 20  # And 5 more in every maze after the first.
const TREAT_TIME := 9.0
const TREATS := 5

const CAT_SPEED := 5.2  # Squares a second.
const RANK_TIME := 20.0  # Every so many seconds the ghosts get better:
const SPEED := 0.62  # as fast as the cat times this,
const FASTER := 0.035
const MOST_SPEED := 1.04
const WITS := 0.3  # and so often they take the best way instead of any.
const SMARTER := 0.06
const HUNT_TIME := 9.0  # They hunt for so long, then go for a walk.
const ROAM_TIME := 5.0
const LESS_ROAMING := 0.5
const APART_RANK := 3  # From here on they don't walk behind each other.
const SCARED_TIME := 7.0
const LESS_SCARED := 0.35
const LEAST_SCARED := 2.5
const SCARED_SPEED := 0.5
const EYES_SPEED := 2.2
const TOUCH := 0.65
const LATE := 0.3  # A swipe may come this much of a square too late.
const READY_TIME := 1.6
const CAUGHT_TIME := 1.5
const CLEAR_TIME := 2.2

var score := 0
var level := 1
var hearts := HEARTS
var time := 0.0  # That the cat has been running for in the whole run.
var candies := {}  # Square -> which of the three
var lanterns := {}
var eaten := 0  # In this maze,
var all := 0  # of so many.
var eaten_in_all := 0
var ghosts_caught := 0
var scared := 0.0  # For how much longer they are.
var treat := -1  # Which one lies on GATE,
var treat_left := 0.0
var wait := READY_TIME  # Nothing moves for so long.
var want := Vector2i.ZERO  # The swipe that's still waiting for its turn.
## {"cell", "way", "gone" (0 to 1 on the way to the next square)}, ghosts also {"kind", "state", "wait"}
var cat := {}
var ghosts: Array[Dictionary] = []
var _free := {}
var _then := ""  # What comes after the wait: "again" or "level".
var _in_a_row := 0
var _hunt := 0.0
var _rng := RandomNumberGenerator.new()


func _init(seed_value: int = 0) -> void:
	if seed_value == 0:
		_rng.randomize()
	else:
		_rng.seed = seed_value
	_start_level()


## How good the ghosts are by now: 0 at first, one more every RANK_TIME seconds.
func rank() -> int:
	return int(time / RANK_TIME)


static func speed_at(at_rank: int) -> float:
	return CAT_SPEED * minf(SPEED + FASTER * at_rank, MOST_SPEED)


static func wits_at(at_rank: int) -> float:
	return minf(WITS + SMARTER * at_rank, 1.0)


static func roam_at(at_rank: int) -> float:
	return maxf(ROAM_TIME - LESS_ROAMING * at_rank, 0.0)


static func scared_at(at_rank: int) -> float:
	return maxf(SCARED_TIME - LESS_SCARED * at_rank, LEAST_SCARED)


static func ghosts_in(maze: int) -> int:
	return mini(2 + maze, 5)


func is_over() -> bool:
	return hearts <= 0


func is_free(cell: Vector2i) -> bool:
	return _free.has(cell)


func next_to(cell: Vector2i, way: Vector2i) -> Vector2i:
	return Vector2i(posmod(cell.x + way.x, COLUMNS), cell.y + way.y)


func place(who: Dictionary) -> Vector2:
	return Vector2(who["cell"]) + Vector2(who["way"]) * float(who["gone"])


# --- The maze ----------------------------------------------------------------------------------------

func _start_level() -> void:
	_build_maze()
	candies.clear()
	lanterns.clear()
	for cell: Vector2i in _free:
		if LANTERNS.has(cell):
			lanterns[cell] = true
		elif cell != START and cell.x > 0 and cell.x < COLUMNS - 1:
			candies[cell] = (cell.x * 5 + cell.y * 3) % 3
	all = candies.size()
	eaten = 0
	treat = -1
	_place_all()


## Crossings are on every second square. Ways between them are opened, always together with their mirror
## image, until all are joined; then every dead end gets a second way out.
func _build_maze() -> void:
	_free.clear()
	var group := {}
	for y in range(1, ROWS, 2):
		for x in range(1, COLUMNS, 2):
			var at := Vector2i(x, y)
			if not CRYPT.has_point(at):
				_free[at] = true
				group[at] = at
	_free[Vector2i(0, TUNNEL)] = true
	_free[Vector2i(COLUMNS - 1, TUNNEL)] = true
	_join(group, Vector2i(1, TUNNEL), Vector2i(COLUMNS - 2, TUNNEL))
	var closed: Array[Array] = []  # [square between, one crossing, the other]
	for at: Vector2i in group:
		for way: Vector2i in [Vector2i.RIGHT, Vector2i.DOWN]:
			if group.has(at + way * 2) and at.x + way.x <= COLUMNS / 2:
				closed.append([at + way, at, at + way * 2])
	for i in range(closed.size() - 1, 0, -1):
		var j := _rng.randi_range(0, i)
		var other := closed[i]
		closed[i] = closed[j]
		closed[j] = other
	var left: Array[Array] = []
	for c in closed:
		if _root(group, c[1]) != _root(group, c[2]) or _root(group, _mirror(c[1])) != _root(group, _mirror(c[2])):
			_open(c)
			_join(group, c[1], c[2])
			_join(group, _mirror(c[1]), _mirror(c[2]))
		else:
			left.append(c)
	# First where that helps two at once, so long walls stay.
	for ends: int in [2, 1]:
		closed.clear()
		for c in left:
			if int(_exits(c[1]) < 2) + int(_exits(c[2]) < 2) >= ends:
				_open(c)
			else:
				closed.append(c)
		left = closed.duplicate()
	for i in range(mini(MORE_WAYS, closed.size())):
		_open(closed[i])


func _open(c: Array) -> void:
	_free[c[0]] = true
	_free[_mirror(c[0])] = true


func _mirror(at: Vector2i) -> Vector2i:
	return Vector2i(COLUMNS - 1 - at.x, at.y)


func _root(group: Dictionary, at: Vector2i) -> Vector2i:
	while group[at] != at:
		at = group[at]
	return at


func _join(group: Dictionary, a: Vector2i, b: Vector2i) -> void:
	group[_root(group, a)] = _root(group, b)


func _exits(at: Vector2i) -> int:
	return WAYS.filter(func(way: Vector2i) -> bool: return is_free(next_to(at, way))).size()


# --- The run -----------------------------------------------------------------------------------------

func _place_all() -> void:
	cat = {"cell": START, "way": Vector2i.LEFT if _rng.randf() < 0.5 else Vector2i.RIGHT, "gone": 0.0}
	if not is_free(next_to(START, cat["way"])):  # Both sides are the same.
		cat["way"] = Vector2i.UP if is_free(next_to(START, Vector2i.UP)) else Vector2i.DOWN
	want = Vector2i.ZERO
	scared = 0.0
	_hunt = 0.0
	ghosts.clear()
	for i in range(ghosts_in(level)):
		ghosts.append({"kind": i, "state": HOME, "wait": 0.3 + 2.4 * i, "cell": DOOR, "way": Vector2i.DOWN, "gone": 0.0})
	wait = READY_TIME


## A swipe. Back the way it came the cat turns at once, to a side as soon as there's a way. False if it does nothing.
func turn(way: Vector2i) -> bool:
	if is_over() or _then != "":
		return false
	if way == cat["way"]:
		want = Vector2i.ZERO
		return false
	if way == -(cat["way"] as Vector2i):
		if cat["gone"] > 0.0:
			cat["cell"] = next_to(cat["cell"], cat["way"])
			cat["gone"] = 1.0 - float(cat["gone"])
		elif not is_free(next_to(cat["cell"], way)):
			return false
		cat["way"] = way
		want = Vector2i.ZERO
	elif float(cat["gone"]) < LATE and is_free(next_to(cat["cell"], way)):
		cat["way"] = way
		want = Vector2i.ZERO
	else:
		want = way
	return true


## Goes on by `delta` seconds. What happened, in order:
## {"type": "candy" | "lantern" | "ghost" | "treat" | "treat_out" | "rank" | "caught" | "clear" | "again" | "level", "at", "points"}
func step(delta: float) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	if is_over():
		return events
	if wait > 0.0:
		wait -= delta
		if wait <= 0.0 and _then != "":
			var what := _then
			_then = ""
			if what == "level":
				level += 1
				hearts = mini(hearts + 1, HEARTS)
				_start_level()
			else:
				_place_all()
			events.append({"type": what})
		return events
	var before := rank()
	time += delta
	if rank() > before:
		events.append({"type": "rank"})
	if scared > 0.0:
		scared -= delta
		if scared <= 0.0:
			for g in ghosts:
				if g["state"] == SCARED:
					g["state"] = OUT
	else:
		_hunt += delta
	if treat >= 0:
		treat_left -= delta
		if treat_left <= 0.0:
			treat = -1
	_go(cat, CAT_SPEED * delta, _steer_cat, _eat.bind(events))
	if _then != "":
		return events
	for g in ghosts:
		if g["state"] == HOME:
			g["wait"] = float(g["wait"]) - delta
			if g["wait"] <= 0.0:
				g["state"] = OUT
			continue
		var pace: float = speed_at(rank())
		if g["state"] == SCARED:
			pace = CAT_SPEED * SCARED_SPEED
		elif g["state"] == EYES:
			pace = CAT_SPEED * EYES_SPEED
		_go(g, pace * delta, _steer_ghost, _ghost_there)
	var at := place(cat)
	for g in ghosts:
		if (g["state"] == OUT or g["state"] == SCARED) and place(g).distance_to(at) < TOUCH:
			if g["state"] == SCARED:
				var points := GHOST_POINTS[mini(_in_a_row, GHOST_POINTS.size() - 1)]
				_in_a_row += 1
				ghosts_caught += 1
				score += points
				g["state"] = EYES
				events.append({"type": "ghost", "at": place(g), "points": points, "kind": g["kind"]})
			else:
				hearts -= 1
				_then = "again"
				wait = CAUGHT_TIME
				events.append({"type": "caught", "at": at, "kind": g["kind"]})
				break
	return events


func _go(who: Dictionary, by: float, steer: Callable, there: Callable) -> void:
	while by > 0.0001:
		if float(who["gone"]) <= 0.0:
			steer.call(who)
		var go := minf(by, 1.0 - float(who["gone"]))
		who["gone"] = float(who["gone"]) + go
		by -= go
		if who["gone"] > 0.9999:
			who["cell"] = next_to(who["cell"], who["way"])
			who["gone"] = 0.0
			there.call(who)
			if _then != "" or who.get("state", OUT) == HOME:
				return


## The cat never stops: it goes round corners by itself, and where a way ends with two ways on, it takes the
## one that leads away from the nearest ghost.
func _steer_cat(_who: Dictionary) -> void:
	var cell: Vector2i = cat["cell"]
	var way: Vector2i = cat["way"]
	if want != Vector2i.ZERO and is_free(next_to(cell, want)):
		cat["way"] = want
		want = Vector2i.ZERO
		return
	if is_free(next_to(cell, way)):
		return
	var sides: Array[Vector2i] = [Vector2i(way.y, way.x), Vector2i(-way.y, -way.x)]
	sides = sides.filter(func(w: Vector2i) -> bool: return is_free(next_to(cell, w)))
	var best := -way
	var far := -1.0
	for w in sides:
		var near := 99.0
		for g in ghosts:
			if g["state"] == OUT:
				near = minf(near, place(g).distance_to(Vector2(cell + w * 2)))
		if near > far:
			far = near
			best = w
	cat["way"] = best
	if want == -best:
		want = Vector2i.ZERO


func _eat(_who: Dictionary, events: Array[Dictionary]) -> void:
	var cell: Vector2i = cat["cell"]
	if candies.has(cell):
		candies.erase(cell)
		eaten += 1
		eaten_in_all += 1
		score += CANDY_POINTS
		events.append({"type": "candy", "at": Vector2(cell), "points": CANDY_POINTS})
		if eaten == all / 3 or eaten == all * 2 / 3:
			treat = (level - 1 + int(eaten > all / 2)) % TREATS
			treat_left = TREAT_TIME
			events.append({"type": "treat_out", "at": Vector2(GATE)})
	elif lanterns.has(cell):
		lanterns.erase(cell)
		score += LANTERN_POINTS
		scared = scared_at(rank())
		_in_a_row = 0
		for g in ghosts:
			if g["state"] == OUT:
				g["state"] = SCARED
				if g["cell"] != DOOR and float(g["gone"]) > 0.0:  # It turns round on the spot.
					g["cell"] = next_to(g["cell"], g["way"])
					g["way"] = -(g["way"] as Vector2i)
					g["gone"] = 1.0 - float(g["gone"])
		events.append({"type": "lantern", "at": Vector2(cell), "points": LANTERN_POINTS})
	if treat >= 0 and cell == GATE:
		var points := TREAT_POINTS + 5 * (level - 1)
		score += points
		events.append({"type": "treat", "at": Vector2(cell), "points": points, "kind": treat})
		treat = -1
	if candies.is_empty():
		score += MAZE_POINTS
		_then = "level"
		wait = CLEAR_TIME
		events.append({"type": "clear", "points": MAZE_POINTS})


# --- The ghosts --------------------------------------------------------------------------------------

func is_hunting() -> bool:
	return fmod(_hunt, HUNT_TIME + roam_at(rank())) < HUNT_TIME


func _ghost_there(g: Dictionary) -> void:
	if g["state"] == EYES and g["cell"] == DOOR:  # Home again: it comes back as good as new.
		g["state"] = HOME
		g["wait"] = 1.5
		g["way"] = Vector2i.DOWN


func _steer_ghost(g: Dictionary) -> void:
	var cell: Vector2i = g["cell"]
	if cell == DOOR:
		g["way"] = Vector2i.DOWN
		return
	if g["state"] == EYES and cell == GATE:
		g["way"] = Vector2i.UP
		return
	var ways := WAYS.filter(func(w: Vector2i) -> bool: return w != -(g["way"] as Vector2i) and is_free(next_to(cell, w)))
	if ways.is_empty():
		g["way"] = -(g["way"] as Vector2i)
		return
	if ways.size() == 1 and g["state"] != EYES:
		g["way"] = ways[0]
		return
	if g["state"] == SCARED or (g["state"] == OUT and _rng.randf() >= wits_at(rank())):
		g["way"] = ways[_rng.randi() % ways.size()]
		return
	var far := _far_from(GATE if g["state"] == EYES else _goal(g))
	var best := INF
	for w: Vector2i in ways:
		var next := next_to(cell, w)
		var much := float(far[next])
		if g["state"] == OUT and rank() >= APART_RANK:
			for other in ghosts:
				if other != g and other["state"] == OUT and other["way"] == w and (other["cell"] == next or other["cell"] == next_to(next, w)):
					much += 6.0
		if much < best:
			best = much
			g["way"] = w


## Where a ghost wants to go.
func _goal(g: Dictionary) -> Vector2i:
	var kind := int(g["kind"])
	var cell: Vector2i = cat["cell"]
	if not is_hunting():
		return CORNERS[kind]
	match kind:
		AHEAD:
			return _in_front(4)
		FAR_AHEAD:
			return _in_front(8)
		OTHER_SIDE:  # As far beyond the cat as the first ghost is on this side of it.
			return _nearest(cell * 2 - (ghosts[0]["cell"] as Vector2i))
		SHY:
			return cell if Vector2(cell).distance_to(Vector2(g["cell"])) > 5.0 or rank() >= 8 else CORNERS[kind]
	return cell


## The square the cat gets to if it runs on for so many squares, round corners too.
func _in_front(many: int) -> Vector2i:
	var cell: Vector2i = cat["cell"]
	var way: Vector2i = cat["way"]
	for i in range(many):
		if not is_free(next_to(cell, way)):
			var side := Vector2i(way.y, way.x)
			if is_free(next_to(cell, side)) == is_free(next_to(cell, -side)):
				break
			way = side if is_free(next_to(cell, side)) else -side
		cell = next_to(cell, way)
	return cell


func _nearest(to: Vector2i) -> Vector2i:
	var best: Vector2i = cat["cell"]
	for cell: Vector2i in _free:
		if cell.distance_squared_to(to) < best.distance_squared_to(to):
			best = cell
	return best


## Steps from every square to this one.
func _far_from(to: Vector2i) -> Dictionary:
	var far := {to: 0}
	var queue: Array[Vector2i] = [to]
	var i := 0
	while i < queue.size():
		var at := queue[i]
		i += 1
		for way in WAYS:
			var next := next_to(at, way)
			if _free.has(next) and not far.has(next):
				far[next] = int(far[at]) + 1
				queue.append(next)
	return far
