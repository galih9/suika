class_name SkewerPuzzle
extends RefCounted

## Rules of Skewer Sizzle (no drawing here, so tests can play it directly).
## Grill pots each hold POT_SLOTS skewers. Under every pot sits a plate stacked with the rounds of
## skewers that come up next: when a pot is left empty, the plate's top round moves up into it.
## The player moves one skewer at a time into a free slot of another pot. A pot holding three of
## the same skewer serves them (they leave the grill and score). Serving clears space, which is
## the only way to empty pots and bring the plates' skewers up. Emptying a pot by moving its last
## skewer away also brings its next round up, which eats free slots: careless moves can jam the
## grill.
## The level is cleared when every pot and plate is empty; it's lost when the timer runs out, or
## when every slot is full and nothing can be served (stuck).

## Food ids: index into these (same order as the art in assets/skewer/).
const FOODS := ["shrimp", "lobster", "fish", "sausage", "broccoli", "pepper", "cucumber", "squid"]
const POT_SLOTS := 3
const EMPTY := -1

const SERVE_POINTS := 30
## Serving again within this many seconds of the last serve raises the combo (x2, x3...).
const COMBO_WINDOW := 4.0
const MAX_COMBO := 5
const CLEAR_BONUS := 100
const TIME_BONUS_PER_SECOND := 5

## Pots, each an Array of POT_SLOTS food ids (EMPTY for a free slot).
var pots: Array = []
## Plates, one per pot: an Array of rounds, top round first; each round is an Array of up to
## POT_SLOTS food ids.
var plates: Array = []
var level := 1
var time_left := 0.0
var time_total := 0.0
var score := 0
var served := 0  # Triples served this run.
var combo := 0
var _since_serve := 999.0


## Sets up a level. Harder levels: more pots, more kinds of food, more rounds on the plates and
## fewer free slots to start with. seed makes the deal repeatable (tests); 0 = random.
func start_level(new_level: int, seed_value: int = 0) -> void:
	level = maxi(new_level, 1)
	var rng := RandomNumberGenerator.new()
	if seed_value != 0:
		rng.seed = seed_value
	else:
		rng.randomize()
	var pot_count := pots_for(level)
	var kinds := mini(3 + level, FOODS.size())
	var triples := pot_count + level + 1
	var free_slots := maxi(2, 5 - level / 2)
	# Three of each skewer, the kinds picked in turn so every kind shows up.
	var pool: Array = []
	var order: Array = range(FOODS.size())
	_shuffle(order, rng)
	for t in range(triples):
		var food: int = order[t % kinds]
		pool.append_array([food, food, food])
	_shuffle(pool, rng)
	pots.clear()
	plates.clear()
	for p in range(pot_count):
		pots.append([EMPTY, EMPTY, EMPTY])
		plates.append([])
	# Fill the pots, leaving the free slots spread over different pots.
	var on_grill := mini(pool.size(), pot_count * POT_SLOTS - free_slots)
	var holes := {}
	for i in range(free_slots):
		holes[Vector2i(i * pot_count / free_slots, i % POT_SLOTS)] = true
	var k := 0
	for p in range(pot_count):
		for s in range(POT_SLOTS):
			if holes.has(Vector2i(p, s)) or k >= on_grill:
				continue
			pots[p][s] = pool[k]
			k += 1
	# The rest go onto the plates, a round of up to 3 at a time, plate by plate.
	var rest := pool.slice(k)
	var plate_i := 0
	while not rest.is_empty():
		var round: Array = rest.slice(0, POT_SLOTS)
		rest = rest.slice(POT_SLOTS)
		(plates[plate_i % pot_count] as Array).append(round)
		plate_i += 1
	_break_up_starting_triples()
	time_total = 45.0 + float(triples) * 5.0
	time_left = time_total
	combo = 0
	_since_serve = 999.0


static func pots_for(lvl: int) -> int:
	return clampi(3 + lvl, 4, 9)


## A pot that starts full of one kind would serve itself: swap one of them with another pot.
func _break_up_starting_triples() -> void:
	for p in range(pots.size()):
		var pot: Array = pots[p]
		if pot[0] != EMPTY and pot[0] == pot[1] and pot[1] == pot[2]:
			var q := (p + 1) % pots.size()
			for s in range(POT_SLOTS):
				if pots[q][s] != EMPTY and pots[q][s] != pot[0]:
					var t: int = pots[q][s]
					pots[q][s] = pot[2]
					pot[2] = t
					break


static func _shuffle(a: Array, rng: RandomNumberGenerator) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var t: Variant = a[i]
		a[i] = a[j]
		a[j] = t


func food_at(pot: int, slot: int) -> int:
	return int(pots[pot][slot])


func free_slot(pot: int) -> int:
	for s in range(POT_SLOTS):
		if int(pots[pot][s]) == EMPTY:
			return s
	return -1


## Whether the skewer at (from_pot, from_slot) can go into to_pot.
func can_move(from_pot: int, from_slot: int, to_pot: int) -> bool:
	if from_pot == to_pot or from_pot < 0 or to_pot < 0 or from_pot >= pots.size() or to_pot >= pots.size():
		return false
	return food_at(from_pot, from_slot) != EMPTY and free_slot(to_pot) >= 0


## Moves a skewer into to_pot (into to_slot if that one is free, else its first free slot), then
## serves any triple and brings plate rounds up into empty pots. Returns what happened:
## {"ok": bool, "slot": landing slot, "served": [pot ids served], "refilled": [pot ids refilled],
##  "points": points scored}.
func move(from_pot: int, from_slot: int, to_pot: int, to_slot: int = -1) -> Dictionary:
	var out := {"ok": false, "slot": -1, "served": [], "refilled": [], "points": 0}
	if not can_move(from_pot, from_slot, to_pot):
		return out
	if to_slot < 0 or to_slot >= POT_SLOTS or food_at(to_pot, to_slot) != EMPTY:
		to_slot = free_slot(to_pot)
	pots[to_pot][to_slot] = pots[from_pot][from_slot]
	pots[from_pot][from_slot] = EMPTY
	out["ok"] = true
	out["slot"] = to_slot
	if _is_triple(to_pot):
		pots[to_pot] = [EMPTY, EMPTY, EMPTY]
		served += 1
		combo = mini(combo + 1, MAX_COMBO) if _since_serve <= COMBO_WINDOW else 1
		_since_serve = 0.0
		var pts := SERVE_POINTS * combo
		score += pts
		out["points"] = pts
		(out["served"] as Array).append(to_pot)
	for p in [from_pot, to_pot]:
		if _refill(p):
			(out["refilled"] as Array).append(p)
	if is_cleared():
		var bonus := CLEAR_BONUS + int(ceil(time_left)) * TIME_BONUS_PER_SECOND
		score += bonus
		out["points"] = int(out["points"]) + bonus
	return out


func _is_triple(pot: int) -> bool:
	var a := food_at(pot, 0)
	return a != EMPTY and a == food_at(pot, 1) and a == food_at(pot, 2)


## An empty pot takes the top round from its plate.
func _refill(pot: int) -> bool:
	for s in range(POT_SLOTS):
		if food_at(pot, s) != EMPTY:
			return false
	var plate: Array = plates[pot]
	if plate.is_empty():
		return false
	var round: Array = plate.pop_front()
	var row: Array = [EMPTY, EMPTY, EMPTY]
	for i in range(round.size()):
		row[i] = round[i]
	pots[pot] = row
	if _is_triple(pot):
		# Very rare: a round that is already a triple. Mix one into a neighbour's plate instead.
		var q := (pot + 1) % pots.size()
		var t: int = row[2]
		row[2] = EMPTY
		(plates[q] as Array).append([t])
	return true


func is_cleared() -> bool:
	for p in range(pots.size()):
		if not (plates[p] as Array).is_empty():
			return false
		for s in range(POT_SLOTS):
			if food_at(p, s) != EMPTY:
				return false
	return true


## Every slot full and no pot can serve: no move is possible.
func is_stuck() -> bool:
	for p in range(pots.size()):
		if free_slot(p) >= 0:
			return false
	return true


## Skewers left on the grill and the plates.
func skewers_left() -> int:
	var n := 0
	for p in range(pots.size()):
		for s in range(POT_SLOTS):
			if food_at(p, s) != EMPTY:
				n += 1
		for round in plates[p]:
			for f in round:
				if int(f) != EMPTY:
					n += 1
	return n


## Advances the timer. Returns true once time is up.
func tick(delta: float) -> bool:
	_since_serve += delta
	if _since_serve > COMBO_WINDOW:
		combo = 0
	time_left = maxf(time_left - delta, 0.0)
	return time_left <= 0.0
