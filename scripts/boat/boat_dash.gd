class_name BoatDash
extends RefCounted

## Rules of Banana Boat Dash, the Boat Shop's endless run (scenes/boat/boat_game.gd draws it).
## A cat rides its banana boat over the open sea in three lanes, faster and faster. Rocks and other banana
## boats come at it in rows that always leave a lane open, with enough water between two rows to get
## from any lane to any other. One crash ends the run.
## Lengths are in art pixels (4 screen pixels each). `travelled` is how far the boat has come. Every
## obstacle has the point where it reaches the boat ("at") and a pace: 1 for a rock, which only the
## boat's own speed brings closer, and more for a boat that sails towards it.

const LANES := 3
const LANE := 48.0  # Width of a lane.
const ROCK := 0
const BOAT := 1
const PACE: Array[float] = [1.0, 1.35]
const ROCK_LOOKS := 3
## Half the length and width that count in a crash, a little smaller than the pictures.
const MY_LENGTH := 22.0
const MY_WIDTH := 10.0
const LENGTHS: Array[float] = [11.0, 22.0]
const WIDTHS: Array[float] = [13.0, 10.0]

const METRE := 16.0
const PASS_POINTS := 5  # For each obstacle left behind, on top of 1 point per metre.
const LANE_TIME := 0.13  # Seconds to cross into the next lane.

## At the start, and what it creeps towards.
const SPEED_FROM := 120.0
const SPEED_TO := 270.0
const GAP_FROM := 1.3  # Seconds between two rows.
const GAP_TO := 0.72
const TWO_FROM := 0.15  # Share of the rows that block two lanes instead of one.
const TWO_TO := 0.65
const RAMP := 9000.0  # How far it takes to get most of the way there.
const EASY_ROWS := 3  # The first rows are single rocks.
const BOAT_SHARE := 0.4
const MAX_IDLE := 3  # No lane stays free for more rows in a row than this.
const FIRST_ROW := 420.0
const LOOK_AHEAD := 700.0  # Rows are laid out this far ahead, beyond the top of any screen.
const FASTER_EVERY := 250  # Metres between "Faster!" calls.
const STEP := 1.0 / 60.0  # Longer ticks are cut up, so nothing is jumped over.

var travelled := 0.0
var lane := 1  # Where the boat is heading.
var x := 1.0  # Where it is, in lanes: 0 left, 2 right.
var passed := 0
## {"id", "lane", "kind", "look": which rock, "at", "passed"}
var obstacles: Array[Dictionary] = []

var _rng := RandomNumberGenerator.new()
var _over := false
var _rows := 0
var _next_row := FIRST_ROW
var _next_id := 0
var _idle: Array[int] = [0, 0, 0]  # Rows since each lane was last blocked.


func _init(seed_value: int = 0) -> void:
	if seed_value != 0:
		_rng.seed = seed_value
	else:
		_rng.randomize()
	_lay_rows()


func is_over() -> bool:
	return _over


func metres() -> int:
	return int(travelled / METRE)


func score() -> int:
	return metres() + passed * PASS_POINTS


static func _ramp(at: float) -> float:
	return 1.0 - exp(-maxf(at, 0.0) / RAMP)


func speed(at: float = travelled) -> float:
	return lerpf(SPEED_FROM, SPEED_TO, _ramp(at))


## How far ahead of the boat an obstacle is (below 0 once it's behind).
func ahead(o: Dictionary) -> float:
	return (float(o["at"]) - travelled) * PACE[int(o["kind"])]


## One lane to the left (-1) or right (1). False in the outer lane.
func steer(way: int) -> bool:
	var to := clampi(lane + signi(way), 0, LANES - 1)
	if _over or to == lane:
		return false
	lane = to
	return true


## Moves on by `delta` seconds. Returns what happened, in order: {"type": "pass", "obstacle"},
## {"type": "faster"} and {"type": "crash", "obstacle"}, which is the last one.
func tick(delta: float) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	var left := delta
	while left > 0.0 and not _over:
		_step(minf(left, STEP), events)
		left -= STEP
	return events


func _step(delta: float, events: Array[Dictionary]) -> void:
	var before := metres()
	travelled += speed() * delta
	x = move_toward(x, float(lane), delta / LANE_TIME)
	if metres() / FASTER_EVERY > before / FASTER_EVERY:
		events.append({"type": "faster"})
	for o in obstacles:
		if _hits(o):
			_over = true
			events.append({"type": "crash", "obstacle": o})
			return
		if not bool(o["passed"]) and ahead(o) < -_reach(o):
			o["passed"] = true
			passed += 1
			events.append({"type": "pass", "obstacle": o})
	obstacles = obstacles.filter(func(o: Dictionary) -> bool: return ahead(o) > -LOOK_AHEAD * 0.5)
	_lay_rows()


static func _reach(o: Dictionary) -> float:
	return MY_LENGTH + LENGTHS[int(o["kind"])]


func _hits(o: Dictionary) -> bool:
	return absf(ahead(o)) < _reach(o) and absf(x - float(o["lane"])) * LANE < MY_WIDTH + WIDTHS[int(o["kind"])]


func _lay_rows() -> void:
	while _next_row < travelled + LOOK_AHEAD:
		_lay_row(_next_row)
		_next_row += speed(_next_row) * lerpf(GAP_FROM, GAP_TO, _ramp(_next_row)) * _rng.randf_range(1.0, 1.25)


func _lay_row(at: float) -> void:
	var easy := _rows < EASY_ROWS
	var count := 2 if not easy and _rng.randf() < lerpf(TWO_FROM, TWO_TO, _ramp(at)) else 1
	# In any order, but a lane that's been free for long goes first: nobody can just sit still.
	var lanes: Array[int] = [0, 1, 2]
	for i in range(LANES - 1, 0, -1):
		var j := _rng.randi_range(0, i)
		var t := lanes[i]
		lanes[i] = lanes[j]
		lanes[j] = t
	if easy and _rows == 0:
		lanes = [1, 0, 2]  # The very first rock is right ahead.
	for i in range(LANES):
		if _idle[lanes[i]] >= MAX_IDLE:
			lanes.push_front(lanes.pop_at(i))
			break
	for i in range(LANES):
		_idle[lanes[i]] = 0 if i < count else _idle[lanes[i]] + 1
	for i in range(count):
		var kind := BOAT if not easy and _rng.randf() < BOAT_SHARE else ROCK
		obstacles.append({"id": _next_id, "lane": lanes[i], "kind": kind, "look": _rng.randi_range(0, ROCK_LOOKS - 1), "at": at, "passed": false})
		_next_id += 1
	_rows += 1
