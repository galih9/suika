class_name FruitGuard
extends RefCounted

## The rules of Protect the Fruit, without anything on the screen (see scenes/harvest/guard_game.gd). Rats
## walk down five columns to the fruit. The player buys cats and helpers with gold that only exists in this
## run, puts them in the cells, and merges two alike of the same level into a stronger one. Waves keep
## coming, each one tougher, until all the fruit is gone.
##
## Places are counted in cells: column 0 to 4, row 0 (the top) to 4. Row -1 is the rats' own, by the fence.
## A rat's `y` is where its feet are, a whole number being the feet of whatever stands in that row.

const COLUMNS := 5
const ROWS := 5
const MAX_LEVEL := 3
## How much a level 1, 2 and 3 does, lasts and earns: a merge is always a little better than two apart.
const LEVEL_POWER: Array[float] = [1.0, 2.2, 5.0]

const APPLE := "apple"
const PUMPKIN := "pumpkin"
const HONEY := "honey"
const HAY := "hay"
const JUKEBOX := "jukebox"
const FISH_BOWL := "fish_bowl"
## What can be bought, in the order of the tray. "hp" is how much bothering it takes, "every" the seconds
## between two throws (or two coins), "hit" what a throw takes off a rat.
const UNITS := {
	APPLE: {"price": 50, "hp": 12.0, "every": 1.0, "hit": 3.0},
	PUMPKIN: {"price": 100, "hp": 12.0, "every": 2.5, "hit": 8.0},
	HONEY: {"price": 50, "hp": 12.0, "every": 1.5, "hit": 3.5},
	HAY: {"price": 50, "hp": 80.0},
	JUKEBOX: {"price": 100, "hp": 12.0},
	FISH_BOWL: {"price": 50, "hp": 12.0, "every": 6.0, "gold": 10.0},
}
const THROWERS: Array[String] = [APPLE, PUMPKIN, HONEY]
const JUKEBOX_SPEED := 1.5  # For the 8 cells around it. Two don't add up.
const HONEY_TIME := 3.0
const HONEY_SPEED := 0.4  # It walks and bothers cats at this speed.
const POT_SHIELD := 0.35  # What an apple or honey still does to a rat with its pot on.
const PUMPKIN_REACH := 1.05  # Rows up and down, and the columns next to it...
const PUMPKIN_SPLASH := 0.6  # ...where it does this much of what it does to the one it lands on.

const STREET := "street"
const RUNNER := "runner"
const POT := "pot"
const KING := "king"
## "speed" is rows a second, "bite" what it does to a cat in a second, "from" the first wave it comes in.
const RATS := {
	STREET: {"hp": 10.0, "speed": 0.35, "bite": 2.0, "gold": 5, "steals": 1, "points": 5, "from": 1},
	RUNNER: {"hp": 6.0, "speed": 0.8, "bite": 2.0, "gold": 5, "steals": 1, "points": 8, "from": 3},
	POT: {"hp": 35.0, "speed": 0.22, "bite": 3.0, "gold": 15, "steals": 1, "points": 15, "from": 5},
	KING: {"hp": 120.0, "speed": 0.18, "bite": 10.0, "gold": 50, "steals": 3, "points": 50, "from": 5},
}
const KING_EVERY := 5
const HP_GROWTH := 1.2  # Every wave, on top of the last.
const BITE_GROWTH := 1.08
const SPREAD_FROM := 4  # From this wave they come three side by side.
const SPREAD := 3

const FRUITS := 10  # Two behind every column.
const START_GOLD := 200.0
const GOLD_PER_SECOND := 3.0
const WAVE_GOLD := 25
const WAVE_POINTS := 10  # For every wave that was held.
const FIRST_WAVE := 8.0
const WAVE_TIME := 28.0
const WAVE_SPAN := 14.0  # How long a wave takes to come in.
const EARLY := 5.0  # The next wave comes this soon once the green is empty.

const START_Y := -1.4
const SEEN_Y := -1.15  # From here on it can be aimed at.
const STEAL_Y := 4.45
const BLOCK_ABOVE := 0.68  # How far above a cat's feet a rat stops.
const BLOCK_BELOW := 0.3
const BITE_TIME := 0.5
const SHOT_SPEED := 3.9
const PUMPKIN_SPEED := 2.8
const THROW_TIME := 0.2  # From the start of a throw until it leaves the paw.

var gold := START_GOLD
var score := 0
var wave := 0
var time := 0.0
var beaten := 0
## Which fruits are left: two for each column, column 0's first.
var fruits: Array[bool] = []
## Vector2i(column, row) -> {"kind", "level", "hp", "most", "wait", "age" (since it last threw or paid), "throwing"}
var units := {}
## {"kind", "hp", "most", "col", "y", "slow" (seconds left), "pot", "biting", "bite_wait", "walked", "hurt" (since it was hit)}
var rats: Array[Dictionary] = []
## {"kind", "level", "col", "y", "age"}
var shots: Array[Dictionary] = []
var next_wave := FIRST_WAVE
var _queue: Array[Dictionary] = []  # {"at", "kind", "col"}
var _rng := RandomNumberGenerator.new()
var _events: Array[Dictionary] = []


func _init(seed_value: int = 0) -> void:
	if seed_value != 0:
		_rng.seed = seed_value
	else:
		_rng.randomize()
	fruits.resize(FRUITS)
	fruits.fill(true)


static func price(kind: String) -> int:
	return int(UNITS[kind]["price"])


static func in_grid(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.x < COLUMNS and cell.y >= 0 and cell.y < ROWS


func fruits_left() -> int:
	return fruits.count(true)


func is_over() -> bool:
	return fruits_left() == 0


# --- Placing and merging ---------------------------------------------------------------------------

func can_afford(kind: String) -> bool:
	return gold >= float(price(kind))


## Whether what's bought or dragged (a `level` of `kind`, from cell `from` or the tray) merges with what's there.
func can_merge(kind: String, level: int, cell: Vector2i, from := Vector2i(-1, -1)) -> bool:
	if cell == from or not units.has(cell) or level >= MAX_LEVEL:
		return false
	return units[cell]["kind"] == kind and int(units[cell]["level"]) == level


## Buys one and puts it in a free cell, or merges it with one like it. False if it can't go there.
func buy(kind: String, cell: Vector2i) -> bool:
	if is_over() or not in_grid(cell) or not can_afford(kind):
		return false
	if units.has(cell):
		if not can_merge(kind, 1, cell):
			return false
		_level_up(cell)
	else:
		var hp := float(UNITS[kind]["hp"])
		units[cell] = {"kind": kind, "level": 1, "hp": hp, "most": hp, "wait": float(UNITS[kind].get("every", 0.0)) * 0.5, "age": 99.0, "throwing": false}
	gold -= float(price(kind))
	return true


## Merges the one at `from` into the one like it at `to`.
func merge(from: Vector2i, to: Vector2i) -> bool:
	if is_over() or not units.has(from) or not can_merge(units[from]["kind"], units[from]["level"], to, from):
		return false
	units.erase(from)
	_level_up(to)
	return true


## One level more, and as good as new.
func _level_up(cell: Vector2i) -> void:
	var unit: Dictionary = units[cell]
	unit["level"] += 1
	unit["most"] = float(UNITS[unit["kind"]]["hp"]) * LEVEL_POWER[int(unit["level"]) - 1]
	unit["hp"] = unit["most"]


func has_music(cell: Vector2i) -> bool:
	for x in range(-1, 2):
		for y in range(-1, 2):
			var near := cell + Vector2i(x, y)
			if near != cell and units.has(near) and units[near]["kind"] == JUKEBOX:
				return true
	return false


# --- Going on --------------------------------------------------------------------------------------

## Goes on by `delta` seconds. Returns what happened, each with a "type":
## wave (wave, king) · throw (cell, kind) · coin (cell, gold) · hit (kind, level, col, y) · pot (col, y) ·
## beaten (rat, gold) · bite (cell, rat) · gone (cell, unit) · steal (rat, fruits)
func tick(delta: float) -> Array[Dictionary]:
	_events = []
	if is_over():
		return _events
	time += delta
	gold += GOLD_PER_SECOND * delta
	_bring_waves(delta)
	_run_units(delta)
	_move_shots(delta)
	_move_rats(delta)
	return _events


func _bring_waves(delta: float) -> void:
	next_wave -= delta
	if _queue.is_empty() and rats.is_empty() and wave > 0:
		next_wave = minf(next_wave, EARLY)
	if next_wave <= 0.0:
		_start_wave()
	while not _queue.is_empty() and float(_queue[0]["at"]) <= time:
		var next: Dictionary = _queue.pop_front()
		_add_rat(next["kind"], next["col"], next["wave"])


func _start_wave() -> void:
	if wave > 0:
		score += WAVE_POINTS
		gold += float(WAVE_GOLD)
	wave += 1
	next_wave = WAVE_TIME
	var kinds := kinds_in(wave)
	var gap := WAVE_SPAN / float(kinds.size())
	var side := SPREAD if wave >= SPREAD_FROM else 1
	var col := 0
	for i in range(kinds.size()):
		col = _rng.randi_range(0, COLUMNS - 1) if i % side == 0 else (col + 1) % COLUMNS
		_queue.append({"at": time + float(i - i % side) * gap, "kind": kinds[i], "col": col, "wave": wave})
	_events.append({"type": "wave", "wave": wave, "king": wave % KING_EVERY == 0})


## Which rats come in a wave. A new kind shows up in the first wave it can.
func kinds_in(number: int) -> Array[String]:
	var can: Array[String] = []
	for kind: String in [STREET, RUNNER, POT]:
		if number >= int(RATS[kind]["from"]):
			can.append(kind)
	var out: Array[String] = []
	for i in range(1 + number + number / 3):
		out.append(can[_rng.randi_range(0, can.size() - 1)])
	for kind in can:
		if number == int(RATS[kind]["from"]) and not out.has(kind):
			out[0] = kind
	if number % KING_EVERY == 0:
		out.append(KING)
	return out


static func rat_hp(kind: String, number: int) -> float:
	return float(RATS[kind]["hp"]) * pow(HP_GROWTH, number - 1)


func _add_rat(kind: String, col: int, number: int) -> void:
	var hp := rat_hp(kind, number)
	rats.append({"kind": kind, "hp": hp, "most": hp, "col": col, "y": START_Y, "slow": 0.0, "pot": kind == POT, "biting": false, "bite_wait": 0.0, "walked": 0.0, "hurt": 99.0})


func _run_units(delta: float) -> void:
	for cell: Vector2i in units.keys():
		var unit: Dictionary = units[cell]
		var kind: String = unit["kind"]
		unit["age"] += delta
		if not UNITS[kind].has("every"):
			continue
		unit["wait"] -= delta * (JUKEBOX_SPEED if has_music(cell) else 1.0)
		if unit["throwing"] and float(unit["age"]) >= THROW_TIME:
			unit["throwing"] = false
			shots.append({"kind": kind, "level": unit["level"], "col": cell.x, "y": float(cell.y) - 0.3, "age": 0.0})
			_events.append({"type": "throw", "cell": cell, "kind": kind})
		if float(unit["wait"]) > 0.0:
			continue
		if kind == FISH_BOWL:
			var coins := roundi(float(UNITS[kind]["gold"]) * LEVEL_POWER[int(unit["level"]) - 1])
			gold += float(coins)
			_events.append({"type": "coin", "cell": cell, "gold": coins})
		elif _sees_rat(cell):
			unit["throwing"] = true
		else:
			unit["wait"] = 0.0  # Ready for the next one.
			continue
		unit["age"] = 0.0
		unit["wait"] += float(UNITS[kind]["every"])


func _sees_rat(cell: Vector2i) -> bool:
	return rats.any(func(rat: Dictionary) -> bool: return int(rat["col"]) == cell.x and float(rat["y"]) > SEEN_Y and float(rat["y"]) < float(cell.y) + BLOCK_BELOW)


func _move_shots(delta: float) -> void:
	for shot in shots.duplicate():
		var from := float(shot["y"])
		shot["age"] += delta
		shot["y"] = from - (PUMPKIN_SPEED if shot["kind"] == PUMPKIN else SHOT_SPEED) * delta
		# The nearest rat it has reached: a rat counts from its feet up to its head.
		var hit := {}
		for rat in rats:
			if int(rat["col"]) == int(shot["col"]) and float(rat["y"]) >= float(shot["y"]) and float(rat["y"]) - 0.9 <= from and (hit.is_empty() or float(rat["y"]) > float(hit["y"])):
				hit = rat
		if not hit.is_empty():
			shots.erase(shot)
			_land(shot, hit)
		elif float(shot["y"]) < START_Y:
			shots.erase(shot)


func _land(shot: Dictionary, on: Dictionary) -> void:
	var kind: String = shot["kind"]
	var power := float(UNITS[kind]["hit"]) * LEVEL_POWER[int(shot["level"]) - 1]
	_events.append({"type": "hit", "kind": kind, "level": shot["level"], "col": shot["col"], "y": on["y"]})
	var y := float(on["y"])
	for rat in rats.duplicate():
		if kind == PUMPKIN:
			if absi(int(rat["col"]) - int(on["col"])) > 1 or absf(float(rat["y"]) - y) > PUMPKIN_REACH:
				continue
			if rat["pot"]:
				rat["pot"] = false
				_events.append({"type": "pot", "col": rat["col"], "y": rat["y"]})
		elif not is_same(rat, on):
			continue
		if kind == HONEY:
			rat["slow"] = HONEY_TIME
		rat["hp"] -= power * (POT_SHIELD if rat["pot"] else 1.0) * (1.0 if is_same(rat, on) else PUMPKIN_SPLASH)
		rat["hurt"] = 0.0
		if float(rat["hp"]) <= 0.0:
			_beat(rat)


func _beat(rat: Dictionary) -> void:
	rats.erase(rat)
	var info: Dictionary = RATS[rat["kind"]]
	beaten += 1
	score += int(info["points"])
	gold += float(info["gold"])
	_events.append({"type": "beaten", "rat": rat, "gold": info["gold"]})


func _move_rats(delta: float) -> void:
	for rat in rats.duplicate():
		var info: Dictionary = RATS[rat["kind"]]
		rat["hurt"] += delta
		rat["slow"] = maxf(float(rat["slow"]) - delta, 0.0)
		var pace := delta * (HONEY_SPEED if float(rat["slow"]) > 0.0 else 1.0)
		var cell := _in_the_way(rat)
		if cell.x >= 0:
			if not rat["biting"]:
				rat["biting"] = true
				rat["bite_wait"] = 0.0
			rat["bite_wait"] -= pace
			if float(rat["bite_wait"]) <= 0.0:
				rat["bite_wait"] += BITE_TIME
				_bite(rat, cell, float(info["bite"]) * BITE_TIME * pow(BITE_GROWTH, wave - 1))
			continue
		rat["biting"] = false
		var step := float(info["speed"]) * pace
		rat["y"] += step
		rat["walked"] += step
		if float(rat["y"]) >= STEAL_Y:
			_steal(rat)
			if is_over():
				return


## The cell of what stops a rat, or (-1, -1).
func _in_the_way(rat: Dictionary) -> Vector2i:
	for row in range(ROWS):
		var ahead := float(row) - float(rat["y"])
		if ahead < BLOCK_ABOVE and ahead > -BLOCK_BELOW and units.has(Vector2i(rat["col"], row)):
			return Vector2i(rat["col"], row)
	return Vector2i(-1, -1)


func _bite(rat: Dictionary, cell: Vector2i, power: float) -> void:
	var unit: Dictionary = units[cell]
	unit["hp"] -= power
	_events.append({"type": "bite", "cell": cell, "rat": rat})
	if float(unit["hp"]) <= 0.0:
		units.erase(cell)
		_events.append({"type": "gone", "cell": cell, "unit": unit})


## Takes the fruit behind its own column first, then the nearest.
func _steal(rat: Dictionary) -> void:
	rats.erase(rat)
	var taken: Array[int] = []
	for i in range(int(RATS[rat["kind"]]["steals"])):
		var best := -1
		for f in range(FRUITS):
			if fruits[f] and (best < 0 or absi(f / 2 - int(rat["col"])) < absi(best / 2 - int(rat["col"]))):
				best = f
		if best >= 0:
			fruits[best] = false
			taken.append(best)
	_events.append({"type": "steal", "rat": rat, "fruits": taken})
