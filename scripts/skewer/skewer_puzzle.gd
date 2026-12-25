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
## when every slot is full and nothing can be served (stuck). Each level's timer is shorter than
## the one before.
##
## Gimmicks: from level 2 on, some skewers that land on the grill (in the deal or coming up from a
## plate) carry a gimmick. GIMMICK_LEVELS says which level brings in which, and the chance of a
## skewer getting one grows with the level:
## - Jumping: when its countdown ends it hops into a random free slot of another pot. On higher
##   levels it has more hops in it, so it can count down and jump again.
## - Shy: when its countdown ends it drops into the same slot of the pot right below it, if that
##   slot is free (otherwise it waits another round). On the bottom row it calms down.
## - Bomb: when its countdown ends every other skewer in its pot is thrown into random free slots
##   of other pots.
## - Sticky: calm until the player moves it. Then its countdown starts, and if it hasn't been served
##   when that ends it's pulled back to the slot it came from, or to a random free slot of another pot
##   if that one is taken. Back in place it's calm again. So: bring its partners together first.
## - Heavy: can't be moved (by the player or by other gimmicks) until it's served, so its match has
##   to be built in its own pot. Its pot can't empty while it's there, so the plate under it stays
##   shut until it's served. A skewer only turns heavy when every heavy on the grill can still get
##   two partners from outside the shut plates (heavies_servable), one heavy per pot at most; if a
##   board ever fails that anyway, heavies are lightened until it holds, so no level dead-ends.
## A gimmick stays on its skewer when the player moves it; the countdown keeps running.

## Food ids: index into these (same order as the art in assets/skewer/).
const FOODS := ["shrimp", "lobster", "fish", "sausage", "broccoli", "pepper", "cucumber", "squid"]
const POT_SLOTS := 3
const EMPTY := -1
## Pots stand in rows of this many (the scene lays them out the same way); "below" for shy
## skewers is the pot GRID_COLUMNS further on.
const GRID_COLUMNS := 3

const SERVE_POINTS := 30
## Serving again within this many seconds of the last serve raises the combo (x2, x3...).
const COMBO_WINDOW := 4.0
const MAX_COMBO := 5
const CLEAR_BONUS := 100
const TIME_BONUS_PER_SECOND := 5

## Gimmick kinds, in the order of assets/skewer/gimmicks.png. The save remembers by this number which
## cards were shown, so new ones go at the end.
const JUMP := 0
const SHY := 1
const BOMB := 2
const HEAVY := 3
const STICKY := 4
const GIMMICKS := ["jump", "shy", "bomb", "heavy", "sticky"]
## The level that brings in each kind.
const GIMMICK_LEVELS := [2, 3, 4, 16, 5]
const FIRST_GIMMICK_LEVEL := 2
## Countdown seconds per kind at its first level (heavy has none).
const GIMMICK_TIME := [7.0, 6.5, 9.0, 0.0, 9.0]
const NOWHERE := Vector2i(-1, -1)

## Pots, each an Array of POT_SLOTS food ids (EMPTY for a free slot).
var pots: Array = []
## Gimmick on each skewer, same shape as pots: {} for none, else
## {"kind": int, "t": seconds left, "t_max": float, "hops": jumps left (jumping only),
##  "home": the slot a sticky one is pulled back to, NOWHERE while it's calm}.
var tags: Array = []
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
var _clear_paid := false
var _rng := RandomNumberGenerator.new()


## Sets up a level. Harder levels: more pots, more kinds of food, more rounds on the plates,
## fewer free slots, less time, and more gimmicks. seed makes the deal repeatable (tests);
## 0 = random.
func start_level(new_level: int, seed_value: int = 0) -> void:
	level = maxi(new_level, 1)
	if seed_value != 0:
		_rng.seed = seed_value
	else:
		_rng.randomize()
	var pot_count := pots_for(level)
	var kinds := mini(3 + level, FOODS.size())
	var triples := triples_for(level)
	var free_slots := maxi(2, 5 - level / 2)
	# Three of each skewer, the kinds picked in turn so every kind shows up.
	var pool: Array = []
	var order: Array = range(FOODS.size())
	_shuffle(order, _rng)
	for t in range(triples):
		var food: int = order[t % kinds]
		pool.append_array([food, food, food])
	_shuffle(pool, _rng)
	pots.clear()
	tags.clear()
	plates.clear()
	for p in range(pot_count):
		pots.append([EMPTY, EMPTY, EMPTY])
		tags.append([{}, {}, {}])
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
	for p in range(pot_count):
		for s in range(POT_SLOTS):
			if food_at(p, s) != EMPTY:
				_maybe_tag(p, s)
	_show_new_gimmick()
	_unjam()
	time_total = time_for(level)
	time_left = time_total
	combo = 0
	_since_serve = 999.0
	_clear_paid = false


static func pots_for(lvl: int) -> int:
	return clampi(3 + lvl, 4, 9)


## Triples dealt on a level.
static func triples_for(lvl: int) -> int:
	return pots_for(lvl) + 1 + lvl / 2


## The level's timer: shorter every level, down to 40 seconds.
static func time_for(lvl: int) -> float:
	return maxf(40.0, 72.0 - 4.0 * float(lvl - 1))


## The gimmick kinds a level uses.
static func gimmicks_unlocked(lvl: int) -> Array[int]:
	var kinds: Array[int] = []
	for g in range(GIMMICKS.size()):
		if lvl >= int(GIMMICK_LEVELS[g]):
			kinds.append(g)
	return kinds


## The gimmick a level brings in for the first time, or -1.
static func new_gimmick(lvl: int) -> int:
	return GIMMICK_LEVELS.find(lvl)


## Chance that a skewer landing on the grill gets a gimmick.
static func gimmick_chance(lvl: int) -> float:
	if lvl < FIRST_GIMMICK_LEVEL:
		return 0.0
	return minf(0.14 + 0.05 * float(lvl - FIRST_GIMMICK_LEVEL), 0.5)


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


## The gimmick kind on a skewer, or -1.
func gimmick_at(pot: int, slot: int) -> int:
	var tag: Dictionary = tags[pot][slot]
	return int(tag.get("kind", -1))


## The slot a moved sticky skewer will be pulled back to, or NOWHERE (calm, or not sticky).
func sticky_home(pot: int, slot: int) -> Vector2i:
	var tag: Dictionary = tags[pot][slot]
	return tag.get("home", NOWHERE)


## Countdown left on a skewer's gimmick, 0..1 (1 = just started), or -1 when none is running.
func gimmick_fraction(pot: int, slot: int) -> float:
	var tag: Dictionary = tags[pot][slot]
	if gimmick_at(pot, slot) == STICKY and sticky_home(pot, slot) == NOWHERE:
		return -1.0
	if tag.is_empty() or float(tag.get("t_max", 0.0)) <= 0.0:
		return -1.0
	return clampf(float(tag["t"]) / float(tag["t_max"]), 0.0, 1.0)


## Tests: no gimmicks anywhere (tags reset to fit `pots`).
func clear_gimmicks() -> void:
	tags.clear()
	for p in range(pots.size()):
		tags.append([{}, {}, {}])


## Puts a gimmick on a skewer (tests and the deal). False when the rules don't allow it there.
func set_gimmick(pot: int, slot: int, kind: int) -> bool:
	if food_at(pot, slot) == EMPTY or not _allowed(kind, pot, slot):
		return false
	tags[pot][slot] = _make_tag(kind)
	return true


func free_slot(pot: int) -> int:
	for s in range(POT_SLOTS):
		if int(pots[pot][s]) == EMPTY:
			return s
	return -1


## Whether the skewer at (from_pot, from_slot) can go into to_pot.
func can_move(from_pot: int, from_slot: int, to_pot: int) -> bool:
	if from_pot == to_pot or from_pot < 0 or to_pot < 0 or from_pot >= pots.size() or to_pot >= pots.size():
		return false
	if gimmick_at(from_pot, from_slot) == HEAVY:
		return false
	return food_at(from_pot, from_slot) != EMPTY and free_slot(to_pot) >= 0


## Moves a skewer into to_pot (into to_slot if that one is free, else its first free slot), then
## serves any triple and brings plate rounds up into empty pots. Returns what happened:
## {"ok": bool, "slot": landing slot, "served": [pot ids served], "foods": [food of each served
##  pot], "refilled": [pot ids refilled], "points": points scored}.
func move(from_pot: int, from_slot: int, to_pot: int, to_slot: int = -1) -> Dictionary:
	var out := _report()
	if not can_move(from_pot, from_slot, to_pot):
		return out
	if to_slot < 0 or to_slot >= POT_SLOTS or food_at(to_pot, to_slot) != EMPTY:
		to_slot = free_slot(to_pot)
	_shift(Vector2i(from_pot, from_slot), Vector2i(to_pot, to_slot))
	if gimmick_at(to_pot, to_slot) == STICKY:
		var tag: Dictionary = tags[to_pot][to_slot]
		# Put back by hand where it came from, it's calm again.
		var undone: bool = tag["home"] == Vector2i(to_pot, to_slot)
		tag["home"] = NOWHERE if undone else Vector2i(from_pot, from_slot)
		tag["t"] = tag["t_max"]
	out["ok"] = true
	out["slot"] = to_slot
	_settle([to_pot, from_pot], out)
	return out


static func _report() -> Dictionary:
	return {"ok": false, "slot": -1, "served": [], "foods": [], "refilled": [], "points": 0}


## Moves a skewer and its gimmick to an empty slot.
func _shift(from: Vector2i, to: Vector2i) -> void:
	pots[to.x][to.y] = pots[from.x][from.y]
	tags[to.x][to.y] = tags[from.x][from.y]
	pots[from.x][from.y] = EMPTY
	tags[from.x][from.y] = {}


## After skewers moved: serve triples in the touched pots, bring rounds up into empty ones, and
## pay the clear bonus once the level is done. Adds to the report `out`.
func _settle(touched: Array, out: Dictionary) -> void:
	for p in touched:
		if _is_triple(p) and not (out["served"] as Array).has(p):
			(out["foods"] as Array).append(food_at(p, 0))
			pots[p] = [EMPTY, EMPTY, EMPTY]
			tags[p] = [{}, {}, {}]
			served += 1
			combo = mini(combo + 1, MAX_COMBO) if _since_serve <= COMBO_WINDOW else 1
			_since_serve = 0.0
			var pts := SERVE_POINTS * combo
			score += pts
			out["points"] = int(out["points"]) + pts
			(out["served"] as Array).append(p)
	for p in touched:
		if not (out["refilled"] as Array).has(p) and _refill(p):
			(out["refilled"] as Array).append(p)
	var lightened := _unjam()
	if not lightened.is_empty():
		out["lightened"] = lightened
	if not _clear_paid and is_cleared():
		_clear_paid = true
		var bonus := CLEAR_BONUS + int(ceil(time_left)) * TIME_BONUS_PER_SECOND
		score += bonus
		out["points"] = int(out["points"]) + bonus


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
	tags[pot] = [{}, {}, {}]
	if _is_triple(pot):
		# Very rare: a round that is already a triple. Mix one into a neighbour's plate instead,
		# one that isn't shut under a heavy skewer (else back onto this pot's own plate).
		var q := pot
		for i in range(1, pots.size()):
			var c := (pot + i) % pots.size()
			if not _has_heavy(c):
				q = c
				break
		var t: int = row[2]
		row[2] = EMPTY
		(plates[q] as Array).append([t])
	for s in range(POT_SLOTS):
		if food_at(pot, s) != EMPTY:
			_maybe_tag(pot, s)
	return true


# --- Gimmicks ----------------------------------------------------------------------------------

func _has_heavy(pot: int) -> bool:
	for s in range(POT_SLOTS):
		if gimmick_at(pot, s) == HEAVY:
			return true
	return false


## A skewer landing on the grill may get a gimmick: more likely on higher levels, and the level's
## new gimmick turns up more often than the older ones.
func _maybe_tag(pot: int, slot: int) -> void:
	var unlocked := gimmicks_unlocked(level)
	if unlocked.is_empty() or _rng.randf() >= gimmick_chance(level):
		return
	var kind := unlocked[_rng.randi_range(0, unlocked.size() - 1)]
	var fresh := new_gimmick(level)
	if fresh >= 0 and _rng.randf() < 0.5:
		kind = fresh
	if _allowed(kind, pot, slot):
		tags[pot][slot] = _make_tag(kind)


## Makes sure the level's new gimmick shows up at least twice (once for heavy) in the deal.
func _show_new_gimmick() -> void:
	var fresh := new_gimmick(level)
	if fresh < 0:
		return
	var want := 1 if fresh == HEAVY else 2
	var spots: Array = []
	for p in range(pots.size()):
		for s in range(POT_SLOTS):
			if gimmick_at(p, s) == fresh:
				want -= 1
			elif food_at(p, s) != EMPTY:
				spots.append(Vector2i(p, s))
	_shuffle(spots, _rng)
	for at in spots:
		if want <= 0:
			break
		if _allowed(fresh, at.x, at.y):
			tags[at.x][at.y] = _make_tag(fresh)
			want -= 1


## Whether a gimmick may go on the skewer at (pot, slot). Shy needs a pot below it. Heavy keeps
## the level solvable: no second heavy in the pot, and no more heavies of a food than that food
## has triples left (each heavy needs two movable partners).
func _allowed(kind: int, pot: int, slot: int) -> bool:
	match kind:
		SHY:
			return pot + GRID_COLUMNS < pots.size()
		HEAVY:
			for s in range(POT_SLOTS):
				if s != slot and gimmick_at(pot, s) == HEAVY:
					return false
			# Try it: every heavy (this one too) must still be servable.
			var before: Dictionary = tags[pot][slot]
			tags[pot][slot] = {"kind": HEAVY}
			var ok := heavies_servable()
			tags[pot][slot] = before
			return ok
	return true


## Whether every heavy skewer on the grill can still be served. A heavy needs two more of its food
## brought to its pot: from the grill (any that isn't heavy) or from a plate that will come up. The
## plate under a heavy's pot only comes up once that heavy is served, so heavies are settled one at
## a time, each freeing its plate for the next, until none are left (true) or none can be (false).
func heavies_servable() -> bool:
	var pending: Array = []
	var heavy_food := {}
	var spare := {}
	for p in range(pots.size()):
		for s in range(POT_SLOTS):
			var f := food_at(p, s)
			if f == EMPTY:
				continue
			if gimmick_at(p, s) == HEAVY:
				pending.append(p)
				heavy_food[p] = f
			else:
				spare[f] = int(spare.get(f, 0)) + 1
	if pending.is_empty():
		return true
	for p in range(pots.size()):
		if not pending.has(p):
			_count_plate(p, spare)
	var progress := true
	while progress and not pending.is_empty():
		progress = false
		for p in pending.duplicate():
			var f: int = heavy_food[p]
			if int(spare.get(f, 0)) >= 2:
				spare[f] = int(spare[f]) - 2
				pending.erase(p)
				_count_plate(p, spare)
				progress = true
	return pending.is_empty()


func _count_plate(pot: int, into: Dictionary) -> void:
	for round in plates[pot]:
		for f in round:
			if int(f) != EMPTY:
				into[int(f)] = int(into.get(int(f), 0)) + 1


## Safety net: while some heavy can't be served, lighten one (it becomes a normal skewer). Returns
## the slots lightened.
func _unjam() -> Array:
	var lightened: Array = []
	while not heavies_servable():
		var found := false
		for p in range(pots.size() - 1, -1, -1):
			for s in range(POT_SLOTS):
				if not found and gimmick_at(p, s) == HEAVY:
					tags[p][s] = {}
					lightened.append(Vector2i(p, s))
					found = true
		if not found:
			break
	return lightened


func _make_tag(kind: int) -> Dictionary:
	if kind == HEAVY:
		return {"kind": HEAVY, "t": 0.0, "t_max": 0.0, "hops": 0}
	var base: float = GIMMICK_TIME[kind]
	var t := maxf(base - 0.3 * float(clampi(level - int(GIMMICK_LEVELS[kind]), 0, 8)), 4.0)
	t += _rng.randf_range(-1.0, 1.0)
	var hops := (1 + clampi((level - FIRST_GIMMICK_LEVEL) / 3, 0, 2)) if kind == JUMP else 0
	var tag := {"kind": kind, "t": t, "t_max": t, "hops": hops}
	if kind == STICKY:
		tag["home"] = NOWHERE
	return tag


## How many skewers of a food are left on the grill and the plates.
func count_food(food: int) -> int:
	var n := 0
	for p in range(pots.size()):
		for s in range(POT_SLOTS):
			if food_at(p, s) == food:
				n += 1
		for round in plates[p]:
			for f in round:
				if int(f) == food:
					n += 1
	return n


## Runs the gimmick countdowns. `frozen` is a skewer the player is holding (its countdown waits
## and nothing moves it). Returns what fired, in order, each a move report (see move()) plus
## {"type": "jump" | "shy" | "calm" | "bomb" | "sticky", "pot": the gimmick skewer's pot,
##  "moves": [[from Vector2i, to Vector2i], ...]}.
func tick_gimmicks(delta: float, frozen := Vector2i(-1, -1)) -> Array:
	var events: Array = []
	var ticking: Array = []
	for p in range(pots.size()):
		for s in range(POT_SLOTS):
			var tag: Dictionary = tags[p][s]
			if gimmick_fraction(p, s) >= 0.0 and Vector2i(p, s) != frozen:
				ticking.append([Vector2i(p, s), tag])
	for item in ticking:
		var at: Vector2i = item[0]
		var tag: Dictionary = item[1]
		if not is_same(tags[at.x][at.y], tag):
			continue  # Moved or served by an earlier gimmick this frame.
		tag["t"] = float(tag["t"]) - delta
		if float(tag["t"]) > 0.0:
			continue
		var ev := {}
		match int(tag["kind"]):
			JUMP:
				ev = _fire_jump(at)
			SHY:
				ev = _fire_shy(at)
			BOMB:
				ev = _fire_bomb(at, frozen)
			STICKY:
				ev = _fire_sticky(at)
		if not ev.is_empty():
			events.append(ev)
	return events


func _free_slots(except_pot: int) -> Array:
	var out: Array = []
	for p in range(pots.size()):
		if p == except_pot:
			continue
		for s in range(POT_SLOTS):
			if food_at(p, s) == EMPTY:
				out.append(Vector2i(p, s))
	return out


func _fire_jump(at: Vector2i) -> Dictionary:
	var tag: Dictionary = tags[at.x][at.y]
	var spots := _free_slots(at.x)
	if spots.is_empty():
		tag["t"] = tag["t_max"]  # Nowhere to go: count down again.
		return {}
	var to: Vector2i = spots[_rng.randi_range(0, spots.size() - 1)]
	if _would_jam(at, to):
		tag["t"] = tag["t_max"]  # Leaving would bring a round up and fill the grill: stay put.
		return {}
	_shift(at, to)
	tag["hops"] = int(tag["hops"]) - 1
	if int(tag["hops"]) <= 0:
		tags[to.x][to.y] = {}
	else:
		tag["t"] = tag["t_max"]
	var ev := _report()
	ev["type"] = "jump"
	ev["pot"] = at.x
	ev["moves"] = [[at, to]]
	_settle([to.x, at.x], ev)
	return ev


func _fire_shy(at: Vector2i) -> Dictionary:
	var tag: Dictionary = tags[at.x][at.y]
	var below := at.x + GRID_COLUMNS
	if below >= pots.size():
		# Bottom row: nowhere lower to hide, so it calms down.
		tags[at.x][at.y] = {}
		var calm := _report()
		calm["type"] = "calm"
		calm["pot"] = at.x
		calm["moves"] = []
		return calm
	var to := Vector2i(below, at.y)
	if food_at(to.x, to.y) != EMPTY or _would_jam(at, to):
		tag["t"] = tag["t_max"]  # The slot below is taken: wait another round.
		return {}
	_shift(at, to)
	if to.x + GRID_COLUMNS >= pots.size():
		tags[to.x][to.y] = {}
	else:
		tag["t"] = tag["t_max"]
	var ev := _report()
	ev["type"] = "shy"
	ev["pot"] = at.x
	ev["moves"] = [[at, to]]
	_settle([to.x, at.x], ev)
	return ev


func _fire_sticky(at: Vector2i) -> Dictionary:
	var tag: Dictionary = tags[at.x][at.y]
	var to: Vector2i = tag["home"]
	if to == at:  # A bomb threw it back home already.
		tag["home"] = NOWHERE
		return {}
	if food_at(to.x, to.y) != EMPTY:
		var spots := _free_slots(at.x)
		if spots.is_empty():
			tag["t"] = tag["t_max"]  # Nowhere to go: count down again.
			return {}
		to = spots[_rng.randi_range(0, spots.size() - 1)]
	if _would_jam(at, to):
		tag["t"] = tag["t_max"]
		return {}
	_shift(at, to)
	tag["home"] = NOWHERE
	tag["t"] = tag["t_max"]
	var ev := _report()
	ev["type"] = "sticky"
	ev["pot"] = at.x
	ev["moves"] = [[at, to]]
	_settle([to.x, at.x], ev)
	return ev


## Whether a gimmick moving the skewer at `from` to the free slot `to` would jam the grill: it's the
## last skewer in its pot, so the plate's next round comes up, and that would leave no free slot
## (with no serve to make room). The player may make that move; a gimmick never does it for them.
func _would_jam(from: Vector2i, to: Vector2i) -> bool:
	for s in range(POT_SLOTS):
		if s != from.y and food_at(from.x, s) != EMPTY:
			return false
	var plate: Array = plates[from.x]
	if plate.is_empty():
		return false
	var f := food_at(from.x, from.y)
	var alike := 0
	for s in range(POT_SLOTS):
		if food_at(to.x, s) == f:
			alike += 1
	if alike == 2:
		return false  # It lands as a triple and gets served.
	var holes := 0
	for p in range(pots.size()):
		holes += POT_SLOTS - _filled(p)
	# The jump itself keeps the count; the round coming up takes its size off it.
	var round_size := 0
	for x in plate[0]:
		if int(x) != EMPTY:
			round_size += 1
	return holes - round_size <= 0


func _filled(pot: int) -> int:
	var n := 0
	for s in range(POT_SLOTS):
		if food_at(pot, s) != EMPTY:
			n += 1
	return n


func _fire_bomb(at: Vector2i, frozen: Vector2i) -> Dictionary:
	tags[at.x][at.y] = {}
	var ev := _report()
	ev["type"] = "bomb"
	ev["pot"] = at.x
	var moves: Array = []
	var touched: Array = [at.x]
	for s in range(POT_SLOTS):
		var from := Vector2i(at.x, s)
		if from == at or from == frozen or food_at(at.x, s) == EMPTY or gimmick_at(at.x, s) == HEAVY:
			continue
		var spots := _free_slots(at.x)
		if spots.is_empty():
			break
		var to: Vector2i = spots[_rng.randi_range(0, spots.size() - 1)]
		_shift(from, to)
		moves.append([from, to])
		if not touched.has(to.x):
			touched.append(to.x)
	ev["moves"] = moves
	_settle(touched, ev)
	return ev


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


## Advances the level timer. Returns true once time is up. (Gimmick countdowns: tick_gimmicks.)
func tick(delta: float) -> bool:
	_since_serve += delta
	if _since_serve > COMBO_WINDOW:
		combo = 0
	time_left = maxf(time_left - delta, 0.0)
	return time_left <= 0.0
