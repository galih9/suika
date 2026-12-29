class_name HookFish
extends RefCounted

## The rules of Hook a Fish, without anything on the screen (see scenes/summer/hook_game.gd). The cat casts
## its line, a fish bites, and then a float has to be kept inside a zone that moves with the fish: a tap
## throws the float up, and it sinks by itself. Inside, the meter fills; when it's full the fish is caught.
## Outside it empties, and an empty one lets the fish get away with the worm. Without worms it's over.
##
## Places on the bar (float, zone) go from 0, its bottom, to 1, its top.

enum Phase { CAST, WAIT, BITE, FIGHT, CAUGHT, LOST }

const BAIT := 3
## How long everything but the fight takes.
const TIMES := {Phase.CAST: 0.9, Phase.WAIT: 1.15, Phase.BITE: 0.6, Phase.CAUGHT: 1.7, Phase.LOST: 1.6}
## "wild" (0 to 1) makes the zone small and quick, "from" is how many fish were caught before it shows up,
## "odds" how often it bites. In the order of the rows of hook_fish.png.
const FISH: Array[Dictionary] = [
	{"points": 10, "wild": 0.0, "from": 0, "odds": 5.0},  # Lemon Fish
	{"points": 15, "wild": 0.18, "from": 0, "odds": 5.0},  # Orange Fish
	{"points": 20, "wild": 0.34, "from": 1, "odds": 4.0},  # Berry Fish
	{"points": 30, "wild": 0.5, "from": 3, "odds": 3.0},  # Melon Fish
	{"points": 40, "wild": 0.68, "from": 5, "odds": 2.4},  # Grape Puffer
	{"points": 80, "wild": 0.85, "from": 4, "odds": 0.7},  # Golden Pineapple Fish
]
const PERFECT := 2  # Times the points when the float never left the zone.
const HARDER := 0.035  # Every fish caught makes the next ones this much wilder,
const WILDEST := 1.25  # up to here.
const ZONE := [0.36, 0.14, 0.17]  # The zone's height: at first, less this times the wildness, at least.
const SPEED := [0.2, 0.4]  # And its speed: at first, plus this times the wildness.
const JUMP := 0.56  # What a tap does to the float's speed (bars per second), and how it sinks.
const GRAVITY := 1.95
const FASTEST_FALL := 0.85
const START_METER := 0.35
const FILL := 0.21  # Meters per second.
const DRAIN := 0.2
const STEP := 1.0 / 60.0

var score := 0
var caught := 0
var bait := BAIT
var time := 0.0  # Seconds that were played.
var phase: int = Phase.CAST
var since := 0.0  # Seconds in this phase.
var fish := 0
var basket: Array[int] = []  # The fish that were caught, newest last.
var zone := 0.45  # The middle of it.
var zone_speed := 0.0
var zone_height := 0.36
var float_at := 0.45
var float_speed := 0.0
var meter := START_METER
var inside := true
var clean := true  # The float hasn't left the zone.

var _wild := 0.0
var _goal := 0.45
var _rest := 0.0
var _last := -1
var _left_over := 0.0
var _rng := RandomNumberGenerator.new()


func _init(seed_value: int = 0) -> void:
	if seed_value == 0:
		_rng.randomize()
	else:
		_rng.seed = seed_value


func is_over() -> bool:
	return bait <= 0 and phase == Phase.LOST and since >= float(TIMES[Phase.LOST])


## Lifts the float. True if there was a fight to do it in.
func tap() -> bool:
	if phase != Phase.FIGHT:
		return false
	float_speed = JUMP
	return true


## Goes on by `delta` seconds, in steps of the same size however quick the phone is. Returns what happened:
## {"type": "plop" (the hook is in the water), "bite", "fight", "caught" (with "fish", "points", "clean"),
## "lost" (with "fish") or "cast"}.
func tick(delta: float) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	_left_over += minf(delta, 0.25)
	while _left_over >= STEP and not is_over():
		_left_over -= STEP
		time += STEP
		since += STEP
		if phase == Phase.FIGHT:
			_fight(events)
		elif since >= float(TIMES[phase]):
			_next(events)
	return events


func _go(to: int) -> void:
	phase = to
	since = 0.0


func _next(events: Array[Dictionary]) -> void:
	match phase:
		Phase.CAST:
			_go(Phase.WAIT)
			start_fish(_pick())
			events.append({"type": "plop"})
		Phase.WAIT:
			_go(Phase.BITE)
			events.append({"type": "bite"})
		Phase.BITE:
			_go(Phase.FIGHT)
			events.append({"type": "fight"})
		_:
			if bait > 0:
				_go(Phase.CAST)
				events.append({"type": "cast"})


## Any fish that shows up by now, but not the same one twice in a row.
func _pick() -> int:
	var all := 0.0
	for pick in 2:
		var at := _rng.randf() * all
		for i in range(FISH.size()):
			if i == _last or int(FISH[i]["from"]) > caught:
				continue
			if pick == 0:
				all += float(FISH[i]["odds"])
			else:
				at -= float(FISH[i]["odds"])
				if at <= 0.0:
					return i
	return 0 if _last != 0 else 1


## Puts `kind` on the hook (tests do it too).
func start_fish(kind: int) -> void:
	fish = kind
	_last = kind
	_wild = minf(float(FISH[kind]["wild"]) * 0.75 + float(caught) * HARDER, WILDEST)
	zone_height = maxf(ZONE[0] - ZONE[1] * _wild, ZONE[2])
	zone = 0.45
	zone_speed = 0.0
	_goal = zone
	_rest = 0.5
	float_at = 0.45
	float_speed = 0.0
	meter = START_METER
	inside = true
	clean = true


func _fight(events: Array[Dictionary]) -> void:
	float_speed = maxf(float_speed - GRAVITY * STEP, -FASTEST_FALL)
	float_at += float_speed * STEP
	if float_at < 0.03:
		float_at = 0.03
		float_speed = maxf(float_speed, 0.0)
	elif float_at > 0.97:
		float_at = 0.97
		float_speed = minf(float_speed, 0.0)
	_move_zone()
	inside = absf(float_at - zone) <= zone_height * 0.5
	clean = clean and inside
	meter = clampf(meter + (FILL if inside else -DRAIN) * STEP, 0.0, 1.0)
	if meter >= 1.0:
		var points := int(FISH[fish]["points"]) * (PERFECT if clean else 1)
		score += points
		caught += 1
		basket.append(fish)
		_go(Phase.CAUGHT)
		events.append({"type": "caught", "fish": fish, "points": points, "clean": clean})
	elif meter <= 0.0:
		bait -= 1
		_go(Phase.LOST)
		events.append({"type": "lost", "fish": fish})


## It swims to one place after another, resting a moment in between; wild ones hardly rest.
func _move_zone() -> void:
	_rest -= STEP
	if _rest <= 0.0 and absf(_goal - zone) < 0.02:
		var low := zone_height * 0.5 + 0.01
		var high := 0.99 - zone_height * 0.5
		var to := _rng.randf_range(low, high)
		while absf(to - zone) < 0.16:
			to = _rng.randf_range(low, high)
		_goal = to
		_rest = _rng.randf_range(0.4, 1.0) * maxf(0.9 - 0.65 * _wild, 0.12)
	var want := 0.0
	if _rest <= 0.0 or absf(_goal - zone) > 0.02:
		want = clampf((_goal - zone) * 7.0, -1.0, 1.0) * (float(SPEED[0]) + float(SPEED[1]) * _wild)
	zone_speed += (want - zone_speed) * minf(STEP * 8.0, 1.0)
	zone += zone_speed * STEP
