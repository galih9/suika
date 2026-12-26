class_name RatWhack
extends RefCounted

## The rules of Whack-a-Rat, without anything on the screen (see scenes/harvest/whack_game.gd). Rats pop
## out of twelve burrows for a moment, and every tap on a burrow throws a fruit at it. Friendly cats pop up
## too, and hitting one costs time. The round is over when the time is up.
##
## Burrows are counted from the top left, COLUMNS in a row.

const COLUMNS := 3
const ROWS := 4
const HOLES := COLUMNS * ROWS
const ROUND_TIME := 60.0
const CAT_PENALTY := 5.0

const STREET := "street"
const RUNNER := "runner"
const POT := "pot"
const KING := "king"
const CAT := "cat"
## "hits" is how many fruits it takes, "stay" how many times the usual it stays up, "from" the seconds
## into the round when it first comes, "odds" how often it's picked.
const KINDS := {
	STREET: {"hits": 1, "points": 5, "stay": 1.0, "from": 0.0, "odds": 10.0},
	RUNNER: {"hits": 1, "points": 8, "stay": 0.62, "from": 8.0, "odds": 4.0},
	POT: {"hits": 2, "points": 15, "stay": 1.5, "from": 15.0, "odds": 3.0},
	CAT: {"hits": 0, "points": 0, "stay": 1.1, "from": 6.0, "odds": 3.0},
	KING: {"hits": 5, "points": 50, "stay": 1.0, "from": 0.0, "odds": 0.0},
}
const CAT_LOOKS := 3
const KING_AT: Array[float] = [22.0, 46.0]  # Seconds into the round.
const KING_STAY := 4.5
## From the start of the round to its end: how long a rat stays up, the pause between two, and how many
## are up at once.
const STAY := [1.9, 1.15]
const GAP := [0.85, 0.42]
const CROWD := [2.0, 4.4]
const MOVE_TIME := 0.18  # Coming up, and going down again.
const FLIGHT := 0.16  # From the tap until the fruit lands.
const SULK := 0.8  # How long a cat that was hit stays up.
const REST := 1.4  # A burrow is left alone this long, so a beaten rat has time to fall over.

var score := 0
var beaten := 0
var time := 0.0  # Seconds that were played.
var time_left := ROUND_TIME
## One for each burrow: {} or {"kind", "look", "age", "stay", "hits" (that landed), "coming" (on their way), "hurt" (since the last)}
var holes: Array[Dictionary] = []
## Fruits in the air: {"hole", "age", "aimed" (it was thrown at whoever was up)}
var throws: Array[Dictionary] = []
var _rest: Array[float] = []
var _next := 0.6
var _kings := 0
var _rng := RandomNumberGenerator.new()


func _init(seed_value: int = 0) -> void:
	if seed_value == 0:
		_rng.randomize()
	else:
		_rng.seed = seed_value
	for i in range(HOLES):
		holes.append({})
		_rest.append(0.0)


func is_over() -> bool:
	return time_left <= 0.0


## 0 at the start of the round, 1 at its end.
func progress() -> float:
	return clampf(1.0 - time_left / ROUND_TIME, 0.0, 1.0)


## How far whoever is in the burrow has come up, 0 to 1.
func height(hole: int) -> float:
	var who := holes[hole]
	if who.is_empty():
		return 0.0
	return clampf(minf(float(who["age"]), float(who["stay"]) - float(who["age"])) / MOVE_TIME, 0.0, 1.0)


## A tap: a fruit flies to that burrow.
func throw_at(hole: int) -> void:
	if is_over() or hole < 0 or hole >= HOLES:
		return
	var who := holes[hole]
	var aimed := not who.is_empty() and not _is_done(who)
	if aimed:
		who["coming"] += 1
		# Whoever was up when the player tapped is hit, even if it was about to duck.
		who["stay"] = maxf(who["stay"], float(who["age"]) + FLIGHT + MOVE_TIME + 0.02)
	throws.append({"hole": hole, "age": 0.0, "aimed": aimed})


## Enough fruit is on its way, or it was hit already (a cat).
func _is_done(who: Dictionary) -> bool:
	var most: int = maxi(KINDS[who["kind"]]["hits"], 1)
	return int(who["hits"]) + int(who["coming"]) >= most


## Goes on by `delta` seconds. Returns what happened, each with "type" and "hole":
## up, land (a fruit, "aimed"), pot (knocked off), beaten ("kind", "points"), cat (hit by mistake).
func tick(delta: float) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	if is_over():
		return events
	time += delta
	time_left = maxf(time_left - delta, 0.0)
	for i in range(HOLES):
		_rest[i] = maxf(_rest[i] - delta, 0.0)
		var who := holes[i]
		if who.is_empty():
			continue
		who["age"] += delta
		who["hurt"] += delta
		if who["age"] >= who["stay"] and int(who["coming"]) == 0:
			holes[i] = {}
			_rest[i] = 0.35
	for t in throws:
		t["age"] += delta
		if t["age"] >= FLIGHT:
			_land(t, events)
	throws = throws.filter(func(t: Dictionary) -> bool: return t["age"] < FLIGHT)
	_come_up(delta, events)
	return events


func _land(t: Dictionary, events: Array[Dictionary]) -> void:
	var hole: int = t["hole"]
	events.append({"type": "land", "hole": hole, "aimed": t["aimed"]})
	if not t["aimed"]:
		return
	var who := holes[hole]
	who["coming"] -= 1
	who["hits"] += 1
	who["hurt"] = 0.0
	var kind: String = who["kind"]
	if kind == CAT:
		time_left = maxf(time_left - CAT_PENALTY, 0.0)
		who["stay"] = float(who["age"]) + SULK
		events.append({"type": "cat", "hole": hole})
	elif int(who["hits"]) >= int(KINDS[kind]["hits"]):
		var points: int = KINDS[kind]["points"]
		score += points
		beaten += 1
		holes[hole] = {}
		_rest[hole] = REST
		events.append({"type": "beaten", "hole": hole, "kind": kind, "points": points})
	else:
		who["stay"] = maxf(who["stay"], float(who["age"]) + 0.7)  # A chance for the next one.
		if kind == POT:
			events.append({"type": "pot", "hole": hole})


func _come_up(delta: float, events: Array[Dictionary]) -> void:
	_next -= delta
	if _next > 0.0 or time_left < 0.6:
		return
	var k := progress()
	var up := holes.filter(func(who: Dictionary) -> bool: return not who.is_empty()).size()
	var king := _kings < KING_AT.size() and ROUND_TIME - time_left >= KING_AT[_kings]
	if not king and up >= int(lerpf(CROWD[0], CROWD[1], k)):
		return
	var free: Array[int] = []
	for i in range(HOLES):
		if holes[i].is_empty() and _rest[i] <= 0.0:
			free.append(i)
	if free.is_empty():
		return
	_next = lerpf(GAP[0], GAP[1], k) * _rng.randf_range(0.7, 1.3)
	var kind := KING if king else pick_kind()
	if king:
		_kings += 1
	var hole := free[_rng.randi_range(0, free.size() - 1)]
	put(hole, kind)
	events.append({"type": "up", "hole": hole, "kind": kind})


## Puts one in a burrow, about to come up.
func put(hole: int, kind: String) -> void:
	var stay := KING_STAY if kind == KING else lerpf(STAY[0], STAY[1], progress()) * float(KINDS[kind]["stay"])
	holes[hole] = {"kind": kind, "look": _rng.randi_range(0, CAT_LOOKS - 1), "age": 0.0, "stay": stay, "hits": 0, "coming": 0, "hurt": 9.0}


func pick_kind() -> String:
	var gone := ROUND_TIME - time_left
	var open := KINDS.keys().filter(func(kind: String) -> bool: return gone >= float(KINDS[kind]["from"]) and float(KINDS[kind]["odds"]) > 0.0)
	# Never two cats at once.
	if holes.any(func(who: Dictionary) -> bool: return who.get("kind", "") == CAT):
		open.erase(CAT)
	var total := 0.0
	for kind: String in open:
		total += float(KINDS[kind]["odds"])
	var pick := _rng.randf() * total
	for kind: String in open:
		pick -= float(KINDS[kind]["odds"])
		if pick <= 0.0:
			return kind
	return STREET
