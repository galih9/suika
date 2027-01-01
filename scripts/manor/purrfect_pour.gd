class_name PurrfectPour
extends RefCounted

## The rules of Purrfect Pour, without anything on the screen (see scenes/manor/pour_game.gd).
## A cat points at how full it wants its glass. The tap runs for as long as the player holds; half of what comes
## out is foam, which settles to about a third of its height before the pour counts. The closer to the line, the
## more points. A glass that runs over, or a cat whose patience is up, costs a heart. Every cat is less patient
## than the one before, and it goes on until the last heart is gone.
##
## Levels are pixel rows of the glass's picture (pour_glass.png): FLOOR is empty, BRIM is full.

enum {COMING, WAITING, POURING, SETTLING, SPILLING, SHOWING, LEAVING, OVER}
enum {NONE, PURRFECT, GREAT, CLOSE, LITTLE, HIGH, SPILL, LATE}

const HEARTS := 3
const CATS := 4
const BRIM := 12.5
const FLOOR := 94.0
const HIGHEST := 40  # Where lines can be. Any higher and the foam would always run over.
const LOWEST := 78
const FLOW := 12.4  # Rows a second of soda, and as many of foam.
const FOAM_LEFT := 0.34  # What's left of foam once it has settled.
const SETTLE_POURING := 2.0  # Rows of foam a second that settle while the tap runs,
const SETTLE := 24.0  # and when it's closed.
const OFF_BY: Array[float] = [1.5, 4.5, 9.0]  # Rows from the line: Purrfect, great, close enough.
const POINTS := {PURRFECT: 300, GREAT: 150, CLOSE: 75}  # A usual run ends at about 5,000.
const FIRST_PATIENCE := 12.0  # Seconds,
const IMPATIENT := 0.94  # times this for each cat served,
const LEAST_PATIENCE := 3.4  # down to this. A glass to the highest line takes 3.3.
const TOUCH := 4.0  # A tap that poured fewer rows than this doesn't count as the pour: the cat waits on.

const COME_TIME := 0.6
const SPILL_TIME := 1.1  # The tap closes this long after the glass runs over.
const SHOW_TIME := 1.5
const SPILL_SHOW := 2.6
const FACE_TIME := 1.3  # How long a happy cat's face fills the screen after a Purrfect pour.
const LEAVE_TIME := 0.6

var score := 0
var hearts := HEARTS
var served := 0
var purrfects := 0
var cat := 0
var line := 50
var level := FLOOR  # Top of the soda,
var foam := 0.0  # and how thick the foam on it is.
var patience := FIRST_PATIENCE
var patience_all := FIRST_PATIENCE
var state := COMING
var since := 0.0  # Seconds in this state.
var spill := -1.0  # Seconds since the glass ran over, less than 0 when it didn't.
var result := NONE
var points := 0
var _rng := RandomNumberGenerator.new()


func _init(seed_value: int = 0) -> void:
	if seed_value == 0:
		_rng.randomize()
	else:
		_rng.seed = seed_value
	cat = _rng.randi_range(0, CATS - 1)
	_next_cat()


static func patience_for(cats_served: int) -> float:
	return maxf(FIRST_PATIENCE * pow(IMPATIENT, cats_served), LEAST_PATIENCE)


func _next_cat() -> void:
	cat = (cat + _rng.randi_range(1, CATS - 1)) % CATS
	line = _rng.randi_range(HIGHEST, LOWEST) if served > 0 else 58
	level = FLOOR
	foam = 0.0
	patience_all = patience_for(served)
	patience = patience_all
	spill = -1.0
	result = NONE
	points = 0
	_go(COMING)


func _go(to: int) -> void:
	state = to
	since = 0.0


func is_over() -> bool:
	return state == OVER


## The player holds: the tap opens, if there's a cat waiting.
func press() -> bool:
	if state != WAITING:
		return false
	_go(POURING)
	return true


func release() -> void:
	if state == POURING:
		_go(WAITING if FLOOR - top() < TOUCH else SETTLING)


## The row of the top of what's in the glass.
func top() -> float:
	return level - foam


## Where the soda will be when the foam has settled.
func settled() -> float:
	return level - foam * FOAM_LEFT


## How full it is, from 0 to 1 at the line (and more above it).
func near() -> float:
	return (FLOOR - top()) / maxf(1.0, FLOOR - line - 5.0)


## Goes on by `delta` seconds. Returns what happened: {"type": "ready" | "spill" | "late" | "served" | "left" | "over"}.
func step(delta: float) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	while delta > 0.0 and state != OVER:
		var d := minf(delta, 1.0 / 60.0)
		delta -= d
		_step(d, events)
	return events


func _step(d: float, events: Array[Dictionary]) -> void:
	since += d
	if spill >= 0.0:
		spill += d
	match state:
		COMING:
			if since >= COME_TIME:
				_go(WAITING)
				events.append({"type": "ready"})
		WAITING, POURING:
			patience = maxf(patience - d, 0.0)
			if state == POURING:
				level -= FLOW * d
				foam += FLOW * d
			_settle(SETTLE_POURING * d if state == POURING else SETTLE * d)
			if top() <= BRIM:
				spill = 0.0
				_go(SPILLING)
				events.append({"type": "spill"})
			elif patience <= 0.0:
				_lose(LATE)
				events.append({"type": "late"})
		SPILLING:
			if since >= SPILL_TIME + 0.3:
				_lose(SPILL)
				events.append({"type": "served", "result": result, "points": 0})
		SETTLING:
			_settle(SETTLE * d)
			if foam <= 0.0 and since >= 0.5:
				_judge()
				events.append({"type": "served", "result": result, "points": points})
		SHOWING:
			if since >= show_time():
				if hearts <= 0:
					_go(OVER)
					events.append({"type": "over"})
				else:
					_go(LEAVING)
		LEAVING:
			if since >= LEAVE_TIME:
				served += 1
				_next_cat()
				events.append({"type": "left"})


func _settle(rows: float) -> void:
	var gone := minf(foam, rows)
	foam -= gone
	level -= gone * FOAM_LEFT


func show_time() -> float:
	return SPILL_SHOW if result == SPILL else FACE_TIME + 1.0 if result == PURRFECT else SHOW_TIME


## Whether the happy face fills the screen right now.
func is_face() -> bool:
	return state == SHOWING and result == PURRFECT and since < FACE_TIME


func _judge() -> void:
	result = rate(level - line)
	points = int(POINTS.get(result, 0))
	score += points
	if result == PURRFECT:
		purrfects += 1
	_go(SHOWING)


## What a pour is worth that ended `rows` below the line (less than 0: above it).
static func rate(rows: float) -> int:
	for i in range(OFF_BY.size()):
		if absf(rows) <= OFF_BY[i]:
			return [PURRFECT, GREAT, CLOSE][i]
	return LITTLE if rows > 0.0 else HIGH


func _lose(why: int) -> void:
	result = why
	hearts -= 1
	_go(SHOWING)
