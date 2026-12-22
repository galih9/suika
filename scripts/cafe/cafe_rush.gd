class_name CafeRush
extends RefCounted

## Rules of Café Rush, the Cat Café's serving game (scenes/cafe/cafe_game.gd draws it).
## Cats come to the counter and each orders something from the menu. Tapping an ingredient adds it
## to the order of the chosen cat; the order of the taps doesn't matter. When everything is in, the
## cat is served, and pays more the sooner that happens. A wrong ingredient makes it lose patience.
## A cat that runs out of patience walks off and takes a heart. The run ends with the last heart.

const HEARTS := 3
const SEATS := 3

const COFFEE := 0
const MILK := 1
const TEA := 2
const LEMON := 3
const HONEY := 4
const STRAWBERRY := 5
const CHOCOLATE := 6
const SPONGE := 7
const CREAM := 8
const INGREDIENTS := 9

## What goes in each dish, in the order of assets/cafe/dishes.png, easy ones first.
const MENU: Array[Array] = [
	[COFFEE, MILK],  # Latte
	[STRAWBERRY, MILK],  # Strawberry milk
	[TEA, LEMON],  # Lemon tea
	[SPONGE, HONEY],  # Honey cake
	[COFFEE, MILK, CHOCOLATE],  # Mocha
	[TEA, MILK, HONEY],  # Honey milk tea
	[SPONGE, CREAM, STRAWBERRY],  # Strawberry shortcake
	[SPONGE, CHOCOLATE, CREAM],  # Chocolate cake
	[CREAM, STRAWBERRY, CHOCOLATE, HONEY],  # Sundae
]
## How much of the menu is on offer once this many cats were served: [served, dishes].
const MENU_STEPS := [[0, 4], [4, 6], [8, 8], [14, 9]]
## How many cats can be at the counter at once: [served, cats].
const SEAT_STEPS := [[0, 1], [2, 2], [7, 3]]

const POINTS := 5  # For each ingredient of a served order.
const TIP := 10  # Extra for serving at once, down to 0 for the very last moment.
const STREAK_POINTS := 2  # Extra for each cat served in a row without a mistake...
const STREAK_MAX := 5  # ...up to this many times.

## Seconds a cat waits, and seconds before a free place at the counter is taken: at the start, and
## what they creep towards.
const PATIENCE_FROM := 13.0
const PATIENCE_TO := 3.4
const GAP_FROM := 1.4
const GAP_TO := 0.35
const RAMP := 26.0  # How many served cats it takes to get most of the way there.
const PER_INGREDIENT := 0.12  # Longer orders get this much more time per ingredient over 2.
const WRONG_COST := 0.2  # Share of its patience a cat loses over a wrong ingredient.
const FASTER_EVERY := 10  # Served cats between "Faster!" calls.

var score := 0
var hearts := HEARTS
var served := 0
var streak := 0  # Served in a row without a wrong ingredient or a lost cat.
var best_streak := 0
## Who is at the counter: {} for a free place, or {"id", "dish", "need": ingredients still to add,
## "patience": seconds left, "max": seconds it came with}.
var seats: Array[Dictionary] = [{}, {}, {}]
var chosen := -1  # The seat that gets the next ingredient (-1: nobody is there).

var _wait := 0.5
var _next_id := 1
var _last_dish := -1
var _rng := RandomNumberGenerator.new()


func _init(seed_value: int = 0) -> void:
	if seed_value != 0:
		_rng.seed = seed_value
	else:
		_rng.randomize()


func is_over() -> bool:
	return hearts <= 0


## How far the game has sped up, 0 (start) to 1.
func pace() -> float:
	return 1.0 - exp(-float(served) / RAMP)


func _step(steps: Array) -> int:
	var out := 0
	for s in steps:
		if served >= int(s[0]):
			out = int(s[1])
	return out


func open_seats() -> int:
	return _step(SEAT_STEPS)


func dishes_on_offer() -> int:
	return _step(MENU_STEPS)


## Seconds a cat ordering this dish now would wait.
func patience_for(dish: int) -> float:
	return lerpf(PATIENCE_FROM, PATIENCE_TO, pace()) * (1.0 + PER_INGREDIENT * float(MENU[dish].size() - 2))


## The share of its patience a cat has left (0 for a free place).
func patience_left(seat: int) -> float:
	var c := seats[seat]
	return 0.0 if c.is_empty() else clampf(float(c["patience"]) / float(c["max"]), 0.0, 1.0)


func count() -> int:
	var n := 0
	for c in seats:
		n += 0 if c.is_empty() else 1
	return n


## Lets time pass. Returns what happened, in order: {"type": "arrive" | "leave", "seat", "guest"}.
func tick(delta: float) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	if is_over():
		return events
	for i in range(SEATS):
		var c := seats[i]
		if c.is_empty():
			continue
		c["patience"] = float(c["patience"]) - delta
		if float(c["patience"]) <= 0.0:
			seats[i] = {}
			hearts -= 1
			streak = 0
			events.append({"type": "leave", "seat": i, "guest": c})
			_choose_next(i)
			if is_over():
				return events
	if count() < open_seats():
		_wait -= delta
		if _wait <= 0.0:
			_wait = lerpf(GAP_FROM, GAP_TO, pace()) * _rng.randf_range(0.8, 1.2)
			events.append(_arrive())
	return events


## A cat takes a free place, the middle one first, and orders something nobody else is having.
func _arrive() -> Dictionary:
	var seat := -1
	for i in [1, 0, 2]:
		if seats[i].is_empty():
			seat = i
			break
	var taken: Array[int] = [_last_dish]
	for c in seats:
		if not c.is_empty():
			taken.append(int(c["dish"]))
	var free: Array[int] = []
	for d in range(dishes_on_offer()):
		if not taken.has(d):
			free.append(d)
	# Once the longer orders are on the menu, they come up more often.
	var dish := free[maxi(_rng.randi_range(0, free.size() - 1), _rng.randi_range(0, free.size() - 1))]
	return seat_guest(seat, dish)


## Puts a cat ordering this dish at a free place.
func seat_guest(seat: int, dish: int) -> Dictionary:
	var time := patience_for(dish)
	var guest := {"id": _next_id, "dish": dish, "need": MENU[dish].duplicate(), "patience": time, "max": time}
	_next_id += 1
	_last_dish = dish
	seats[seat] = guest
	if chosen < 0:
		chosen = seat
	return {"type": "arrive", "seat": seat, "guest": guest}


## Serve this cat first. Returns false if nobody is there.
func choose(seat: int) -> bool:
	if seat < 0 or seat >= SEATS or seats[seat].is_empty():
		return false
	chosen = seat
	return true


## When the chosen cat has gone, the one with the least time left is next.
func _choose_next(gone: int) -> void:
	if chosen != gone:
		return
	chosen = -1
	for i in range(SEATS):
		if not seats[i].is_empty() and (chosen < 0 or float(seats[i]["patience"]) < float(seats[chosen]["patience"])):
			chosen = i


## Adds an ingredient to the chosen cat's order. Returns what happened, {} if nobody is there:
## {"type": "add" | "wrong" | "serve", "seat", "guest", "points", "faster"}.
func add(ingredient: int) -> Dictionary:
	if is_over() or chosen < 0:
		return {}
	var seat := chosen
	var guest := seats[seat]
	var e := {"type": "add", "seat": seat, "guest": guest, "points": 0, "faster": false}
	var need: Array = guest["need"]
	if not need.has(ingredient):
		streak = 0
		# Never the last straw: the cat walks off on the next tick at the earliest.
		guest["patience"] = maxf(float(guest["patience"]) - WRONG_COST * float(guest["max"]), 0.01)
		e["type"] = "wrong"
		return e
	need.erase(ingredient)
	if not need.is_empty():
		return e
	var points := POINTS * MENU[int(guest["dish"])].size() + roundi(float(TIP) * patience_left(seat)) + STREAK_POINTS * mini(streak, STREAK_MAX)
	score += points
	served += 1
	streak += 1
	best_streak = maxi(best_streak, streak)
	seats[seat] = {}
	_choose_next(seat)
	e["type"] = "serve"
	e["points"] = points
	e["faster"] = served % FASTER_EVERY == 0
	return e
