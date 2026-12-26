class_name SlideSip
extends RefCounted

## The rules of Juice Slide (first called Slide & Sip, hence the file names), without anything on the
## screen (see scenes/harvest/sip_game.gd). The cat slides
## drinks up a table, and two of the same kind that touch become the next one. Three cats at the far end
## each want a certain drink: it's taken as soon as it's on the table and adds time. Only the clock ends
## the round. A drink that stays over the line spills, which costs time.
##
## Places are in art pixels of sip_field.png, x from 0 to 180. The table is seen at an angle, so what's
## round on it is SQUASH times as high as it's wide. Drinks are counted from 0.

const DRINKS := 10
## Half as wide as each drink is on the table.
const RADII: Array[float] = [7.0, 8.5, 10.0, 11.5, 13.0, 15.0, 17.0, 19.5, 22.0, 25.0]
## Seconds each drink adds when a cat takes it. Later in the round it's less (see bonus).
const SECONDS: Array[float] = [2.0, 2.0, 3.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 10.0]
const ROUND_TIME := 60.0
const SPILL_PENALTY := 5.0
const LAST := DRINKS - 1  # The Harvest Punch: nobody orders it, making one is the big prize.
const LAST_SECONDS := 20.0
const LAST_POINTS := 100

const MIDDLE := 90.0
const TOP := 154.0  # The table's far edge...
const FAR := 173.0  # ...where drinks stop...
const NEAR := 362.0  # ...and the edge by the player's cat.
const LINE := 328.0
const START := 348.0  # Where a drink is before it's slid.
const SQUASH := 0.8

const SPEED := 330.0
const PULL := 150.0  # Drinks keep gliding to the far end, so gaps close.
const DRAG := 1.5
const STEP := 1.0 / 120.0
const ROUNDS := 4  # Times drinks that overlap are pushed apart in every step.
const BOUNCE := 0.15

const PAUSE := 0.35  # From one drink to the next.
const SEATS := 3
const LOOKS := 5
const ARRIVE := 0.7  # A cat is served this long after it comes, at the earliest.
const SHOWN := 0.3  # A new drink can be seen this long before it's taken.
const SIP := 1.5  # A cat that was served stays this long.
const LINE_TIME := 2.0
const FIRST_ORDERS: Array[int] = [2, 1, 3]
## The longer the round lasts, the bigger the drinks the cats want: around this one at first, and one more
## after every ORDERS_STEP seconds, up to ORDERS_MOST.
const ORDERS_FROM := 3
const ORDERS_STEP := 25.0
const ORDERS_MOST := 7
## How often each of the first four drinks comes; all move up by one after every DRINKS_STEP cats, up to
## DRINKS_MOST. That stays well below the orders: with more, quick players never ran out of time.
const ODDS: Array[int] = [35, 30, 22, 13]
const DRINKS_STEP := 10
const DRINKS_MOST := 3
## A cat adds less and less time: all of it at first, BONUS_LEAST of it after BONUS_CATS cats.
const BONUS_CATS := 60.0
const BONUS_LEAST := 0.1

var score := 0
var served := 0
var best := 0  # The biggest drink so far.
var time := 0.0  # Seconds that were played.
var time_left := ROUND_TIME
## On the table: {"id", "kind", "at", "speed", "age", "over" (seconds over the line), "merged" (or slid)}
var drinks: Array[Dictionary] = []
## The three cats: {"look", "want", "age", "served" (seconds since, less than 0 before)}
var cats: Array[Dictionary] = []
var kind := 0  # The drink in front of the cat,
var next := 0  # and the one after it.
var aim := MIDDLE
var _wait := 0.0
var _left_over := 0.0
var _spilled := 9.0
var _ids := 0
var _rng := RandomNumberGenerator.new()


func _init(seed_value: int = 0) -> void:
	if seed_value == 0:
		_rng.randomize()
	else:
		_rng.seed = seed_value
	for i in range(SEATS):
		cats.append({"look": i, "want": FIRST_ORDERS[i], "age": -0.25 * i, "served": -1.0})
	kind = _pick_drink()
	next = _pick_drink()


func is_over() -> bool:
	return time_left <= 0.0


static func half_width(y: float) -> float:
	return 66.0 + 16.0 * (y - TOP) / (NEAR - TOP)


func is_ready() -> bool:
	return _wait <= 0.0 and not is_over()


func aim_at(x: float) -> void:
	var room := half_width(LINE) - RADII[kind] - 1.0
	aim = clampf(x, MIDDLE - room, MIDDLE + room)


## Slides the drink up the table. False while the next one isn't there yet.
func slide() -> bool:
	if not is_ready():
		return false
	put(kind, Vector2(aim, START), Vector2(0, -SPEED))
	kind = next
	next = _pick_drink()
	aim_at(aim)
	_wait = PAUSE
	return true


func put(what: int, at: Vector2, speed := Vector2.ZERO) -> Dictionary:
	_ids += 1
	var d := {"id": _ids, "kind": what, "at": at, "speed": speed, "age": 0.0, "over": 0.0, "merged": false}
	drinks.append(d)
	return d


## The seconds a drink adds right now.
func bonus(what: int) -> int:
	return maxi(roundi(SECONDS[what] * maxf(1.0 - served / BONUS_CATS, BONUS_LEAST)), 1)


## Goes on by `delta` seconds. Returns what happened, each with "type":
## merge ("kind" of the new drink, "at", "points"), punch (a Harvest Punch was made: "at", "points", "seconds"),
## serve ("seat", "kind", "at", "points", "seconds"), spill ("kind", "at"), come ("seat").
func tick(delta: float) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	_left_over += minf(delta, 0.1)
	while _left_over >= STEP and not is_over():
		_left_over -= STEP
		time += STEP
		time_left = maxf(time_left - STEP, 0.0)
		_wait = maxf(_wait - STEP, 0.0)
		_spilled += STEP
		_move()
		_touch(events)
		_serve(events)
		_check_line(events)
	return events


func _move() -> void:
	var slow := 1.0 - DRAG * STEP
	for d in drinks:
		d["age"] += STEP
		var speed: Vector2 = d["speed"]
		speed.y -= PULL * STEP
		speed *= slow
		d["speed"] = speed
		d["at"] += Vector2(speed.x, speed.y * SQUASH) * STEP


func _touch(events: Array[Dictionary]) -> void:
	# Only pairs that are close can touch in this step.
	var pairs: Array[Array] = []
	for i in range(drinks.size()):
		var a := drinks[i]
		var at: Vector2 = a["at"]
		var r := RADII[a["kind"]] + 3.0
		for j in range(i + 1, drinks.size()):
			var b := drinks[j]
			var off: Vector2 = b["at"] - at
			var reach := r + RADII[b["kind"]]
			if absf(off.x) < reach and absf(off.y) < reach * SQUASH:
				pairs.append([a, b])
	var gone := {}
	for turn in range(ROUNDS):
		for pair in pairs:
			var a: Dictionary = pair[0]
			var b: Dictionary = pair[1]
			if gone.has(a["id"]) or gone.has(b["id"]):
				continue
			var off: Vector2 = b["at"] - a["at"]
			off.y /= SQUASH
			var reach := RADII[a["kind"]] + RADII[b["kind"]]
			var far := off.length()
			if a["kind"] == b["kind"] and far < reach + 0.6 and minf(a["age"], b["age"]) > 0.06:
				gone[a["id"]] = true
				gone[b["id"]] = true
				_merge(a, b, events)
				continue
			if far >= reach:
				continue
			var way := off / far if far > 0.01 else Vector2.UP
			var weight_a := RADII[a["kind"]] * RADII[a["kind"]]
			var weight_b := RADII[b["kind"]] * RADII[b["kind"]]
			var share_a := weight_b / (weight_a + weight_b)
			var push := way * (reach - far) * 0.8
			push.y *= SQUASH
			a["at"] -= push * share_a
			b["at"] += push * (1.0 - share_a)
			var closing: float = (b["speed"] - a["speed"]).dot(way)
			if closing < 0.0:
				var kick := way * closing * -(1.0 + BOUNCE)
				a["speed"] -= kick * share_a
				b["speed"] += kick * (1.0 - share_a)
		for d in drinks:
			_keep_on_table(d)
	if not gone.is_empty():
		drinks = drinks.filter(func(d: Dictionary) -> bool: return not gone.has(d["id"]))


func _keep_on_table(d: Dictionary) -> void:
	var at: Vector2 = d["at"]
	var speed: Vector2 = d["speed"]
	var r := RADII[d["kind"]]
	var room := half_width(at.y) - r
	if absf(at.x - MIDDLE) > room:
		var side := signf(at.x - MIDDLE)
		at.x = MIDDLE + side * room
		speed.x = -side * absf(speed.x) * 0.3
	if at.y < FAR + r * SQUASH:
		at.y = FAR + r * SQUASH
		speed.y = absf(speed.y) * BOUNCE
	d["at"] = at
	d["speed"] = speed


func _merge(a: Dictionary, b: Dictionary, events: Array[Dictionary]) -> void:
	var what: int = a["kind"] + 1
	var at: Vector2 = (a["at"] + b["at"]) * 0.5
	best = maxi(best, what)
	if what == LAST:
		score += LAST_POINTS
		time_left += LAST_SECONDS
		events.append({"type": "punch", "kind": what, "at": at, "points": LAST_POINTS, "seconds": int(LAST_SECONDS)})
		return
	score += what
	put(what, at, (a["speed"] + b["speed"]) / 3.0)["merged"] = true
	events.append({"type": "merge", "kind": what, "at": at, "points": what})


func _serve(events: Array[Dictionary]) -> void:
	for seat in range(SEATS):
		var c := cats[seat]
		c["age"] += STEP
		if c["served"] >= 0.0:
			c["served"] += STEP
			if c["served"] >= SIP:
				var looks := range(LOOKS).filter(func(l: int) -> bool: return cats.all(func(o: Dictionary) -> bool: return o["look"] != l))
				cats[seat] = {"look": looks[_rng.randi() % looks.size()], "want": _pick_order(), "age": 0.0, "served": -1.0}
				events.append({"type": "come", "seat": seat})
			continue
		if c["age"] < ARRIVE:
			continue
		var pick := {}
		for d in drinks:
			if d["kind"] == c["want"] and d["age"] > SHOWN and d["at"].y < LINE and (pick.is_empty() or d["at"].y < pick["at"].y):
				pick = d
		if pick.is_empty():
			continue
		drinks.erase(pick)
		var seconds := bonus(pick["kind"])
		var points: int = pick["kind"] + 1
		c["served"] = 0.0
		served += 1
		score += points
		time_left += seconds
		events.append({"type": "serve", "seat": seat, "kind": pick["kind"], "at": pick["at"], "points": points, "seconds": seconds})


## The drink closest to the player's cat spills when it has been over the line for too long, one at a time.
func _check_line(events: Array[Dictionary]) -> void:
	var front := {}
	for d in drinks:
		if d["age"] > 0.8 and d["at"].y + RADII[d["kind"]] * SQUASH > LINE:
			d["over"] += STEP
		else:
			d["over"] = 0.0
		if front.is_empty() or d["at"].y > front["at"].y:
			front = d
	if front.is_empty() or front["over"] < LINE_TIME or _spilled < LINE_TIME:
		return
	_spilled = 0.0
	drinks.erase(front)
	time_left = maxf(time_left - SPILL_PENALTY, 0.0)
	events.append({"type": "spill", "kind": front["kind"], "at": front["at"]})


func _pick_drink() -> int:
	var total := 0
	for n in ODDS:
		total += n
	var at := _rng.randi() % total
	var what := 0
	while at >= ODDS[what]:
		at -= ODDS[what]
		what += 1
	return what + mini(served / DRINKS_STEP, DRINKS_MOST)


## Never one that another cat is waiting for.
func _pick_order() -> int:
	var around := mini(ORDERS_FROM + int(time / ORDERS_STEP), ORDERS_MOST)
	var taken := cats.map(func(c: Dictionary) -> int: return c["want"] if c["served"] < 0.0 else -1)
	var free := range(around - 1, mini(around + 1, LAST - 1) + 1).filter(func(k: int) -> bool: return not taken.has(k))
	return free[_rng.randi() % free.size()]
