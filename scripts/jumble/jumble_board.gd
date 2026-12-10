class_name JumbleBoard
extends RefCounted

## Rules of Juice Jumble, the Fruit Shop's match-3 game (no drawing here, so tests can play it).
## A grid of fruit tiles (kinds = Fruit Drop levels, see assets/match3/fruits.png). Swap two
## neighbours to line up 3 or more of a kind across or down: they get squeezed (cleared), the
## tiles above fall, and new ones drop in from the top. Lines formed by the fall clear too, as a
## cascade worth more points each step.
## Lining up 4 or more leaves a Blender on the swapped tile: when a Blender is squeezed it also
## squeezes its whole row and column.
## Each level asks for a number of squeezed fruits before the timer runs out; reaching it moves on
## to the next level (more kinds of fruit, a bigger goal, a fresh timer). The run ends when time is
## up. A board with no move left is reshuffled.

const COLS := 7
const ROWS := 8
const KINDS_TOTAL := 15
const EMPTY := -1

const POINTS_PER_FRUIT := 10
## Each cascade step after the first adds this much to the points multiplier.
const CASCADE_STEP := 0.5
const BIG_MATCH_BONUS := {4: 20, 5: 50}  # Extra points for a line of 4, of 5 or more.
const BLENDER_MIN := 4
const LEVEL_TIME := 60.0
const TIME_BONUS_PER_SECOND := 5

## grid[y * COLS + x] = fruit kind (0..14) or EMPTY.
var grid: Array[int] = []
## Cells holding a Blender (Vector2i -> true).
var blenders := {}
## Fruit kinds dealt this level.
var kinds: Array[int] = []
var level := 1
var goal := 0
var progress := 0  # Fruits squeezed this level.
var squeezed := 0  # Fruits squeezed this run.
var score := 0
var best_cascade := 0
var time_left := 0.0
var time_total := 0.0
var _rng := RandomNumberGenerator.new()


## Sets up a level: picks its fruit kinds and deals a board with no lines on it and at least one
## move. seed makes the deal repeatable (tests); 0 = random.
func start_level(new_level: int, seed_value: int = 0) -> void:
	level = maxi(new_level, 1)
	if seed_value != 0:
		_rng.seed = seed_value
	else:
		_rng.randomize()
	var all: Array = range(KINDS_TOTAL)
	_shuffle(all)
	kinds.clear()
	for k in all.slice(0, kinds_for(level)):
		kinds.append(int(k))
	goal = goal_for(level)
	progress = 0
	time_total = LEVEL_TIME
	time_left = LEVEL_TIME
	blenders.clear()
	_deal()


static func kinds_for(lvl: int) -> int:
	return mini(4 + lvl, 7)


static func goal_for(lvl: int) -> int:
	return 30 + 15 * (lvl - 1)


## Counts the timer down. Returns true once time is up.
func tick(delta: float) -> bool:
	time_left = maxf(time_left - delta, 0.0)
	return time_left <= 0.0


func is_level_done() -> bool:
	return progress >= goal


## Points for the seconds left, added when a level is done.
func time_bonus() -> int:
	return int(ceil(time_left)) * TIME_BONUS_PER_SECOND


func in_bounds(c: Vector2i) -> bool:
	return c.x >= 0 and c.y >= 0 and c.x < COLS and c.y < ROWS


func at(c: Vector2i) -> int:
	# EMPTY before the first deal too (the grid is filled by start_level).
	return grid[c.y * COLS + c.x] if in_bounds(c) and not grid.is_empty() else EMPTY


func set_at(c: Vector2i, kind: int) -> void:
	grid[c.y * COLS + c.x] = kind


static func adjacent(a: Vector2i, b: Vector2i) -> bool:
	return absi(a.x - b.x) + absi(a.y - b.y) == 1


## Swaps two neighbours. A swap that makes no line is undone. On success the whole result is
## resolved and returned step by step for the scene to animate:
## {"ok": bool, "points": int, "shuffled": bool, "steps": [{
##     "groups": [{"kind", "cells": [Vector2i]}],  lines squeezed this step
##     "cleared": {Vector2i: kind},                every tile squeezed (blasts included)
##     "blasts": [Vector2i],                       Blenders that went off
##     "made": [Vector2i],                         new Blenders (stay on the board)
##     "falls": [{"from": Vector2i, "to": Vector2i}],
##     "spawned": [{"cell": Vector2i, "kind": int, "drop": int}],  drop = rows fallen from above
##     "points": int}]}
func swap(a: Vector2i, b: Vector2i) -> Dictionary:
	if not adjacent(a, b) or not in_bounds(a) or not in_bounds(b) or at(a) == EMPTY or at(b) == EMPTY:
		return {"ok": false}
	_swap_cells(a, b)
	if _find_groups().is_empty():
		_swap_cells(a, b)
		return {"ok": false}
	var steps: Array = []
	var total := 0
	var focus: Array[Vector2i] = [b, a]  # Where a new Blender goes: the tile the player moved in.
	var step_i := 0
	while true:
		var groups := _find_groups()
		if groups.is_empty():
			break
		var step := _resolve_step(groups, step_i, focus)
		total += int(step["points"])
		steps.append(step)
		focus = []
		step_i += 1
	best_cascade = maxi(best_cascade, step_i)
	score += total
	var shuffled := false
	if find_move().is_empty():
		_reshuffle()
		shuffled = true
	return {"ok": true, "points": total, "shuffled": shuffled, "steps": steps}


func _swap_cells(a: Vector2i, b: Vector2i) -> void:
	var t := at(a)
	set_at(a, at(b))
	set_at(b, t)
	var ba := blenders.has(a)
	var bb := blenders.has(b)
	blenders.erase(a)
	blenders.erase(b)
	if ba:
		blenders[b] = true
	if bb:
		blenders[a] = true


## Every line of 3+ alike, across and down: [{"kind", "cells"}]. A tile in both a row and a
## column line belongs to both.
func _find_groups() -> Array:
	var out: Array = []
	for y in range(ROWS):
		var x := 0
		while x < COLS:
			var k := at(Vector2i(x, y))
			var n := 1
			while k != EMPTY and x + n < COLS and at(Vector2i(x + n, y)) == k:
				n += 1
			if k != EMPTY and n >= 3:
				var cells: Array[Vector2i] = []
				for i in range(n):
					cells.append(Vector2i(x + i, y))
				out.append({"kind": k, "cells": cells})
			x += n
	for x in range(COLS):
		var y := 0
		while y < ROWS:
			var k := at(Vector2i(x, y))
			var n := 1
			while k != EMPTY and y + n < ROWS and at(Vector2i(x, y + n)) == k:
				n += 1
			if k != EMPTY and n >= 3:
				var cells: Array[Vector2i] = []
				for i in range(n):
					cells.append(Vector2i(x, y + i))
				out.append({"kind": k, "cells": cells})
			y += n
	return out


func _resolve_step(groups: Array, step_i: int, focus: Array[Vector2i]) -> Dictionary:
	var cleared := {}
	var points := 0
	var made: Array[Vector2i] = []
	for g in groups:
		var cells: Array = g["cells"]
		for c in cells:
			cleared[c] = int(g["kind"])
		points += int(BIG_MATCH_BONUS.get(mini(cells.size(), 5), 0))
		# A long line leaves a Blender: on the tile the player moved, else the line's middle.
		if cells.size() >= BLENDER_MIN:
			var spot: Vector2i = cells[cells.size() >> 1]
			for f in focus:
				if cells.has(f):
					spot = f
			if not made.has(spot):
				made.append(spot)
	# Blenders caught in the squeeze go off, squeezing their row and column (chains included).
	var blasts: Array[Vector2i] = []
	var queue: Array[Vector2i] = []
	for c in cleared.keys():
		if blenders.has(c) and not made.has(c):
			queue.append(c)
	while not queue.is_empty():
		var c: Vector2i = queue.pop_back()
		if blasts.has(c):
			continue
		blasts.append(c)
		var line: Array[Vector2i] = []
		for x in range(COLS):
			line.append(Vector2i(x, c.y))
		for y in range(ROWS):
			line.append(Vector2i(c.x, y))
		for t in line:
			if at(t) == EMPTY or made.has(t):
				continue
			if not cleared.has(t):
				cleared[t] = at(t)
			if blenders.has(t) and not blasts.has(t):
				queue.append(t)
	var mult := 1.0 + CASCADE_STEP * float(step_i)
	var squeezed_now := cleared.size() - made.size()
	points += roundi(float(POINTS_PER_FRUIT * cleared.size()) * mult)
	progress += squeezed_now
	squeezed += squeezed_now
	for c in cleared.keys():
		blenders.erase(c)
		if not made.has(c):
			set_at(c, EMPTY)
	for c in made:
		blenders[c] = true
	var fall := _collapse()
	return {
		"groups": groups, "cleared": cleared, "blasts": blasts, "made": made,
		"falls": fall["falls"], "spawned": fall["spawned"], "points": points,
	}


## Drops every tile down into the gaps under it, then fills the top with new fruit.
func _collapse() -> Dictionary:
	var falls: Array = []
	var spawned: Array = []
	for x in range(COLS):
		var write := ROWS - 1
		for y in range(ROWS - 1, -1, -1):
			var c := Vector2i(x, y)
			var k := at(c)
			if k == EMPTY:
				continue
			if y != write:
				var to := Vector2i(x, write)
				set_at(to, k)
				set_at(c, EMPTY)
				if blenders.has(c):
					blenders.erase(c)
					blenders[to] = true
				falls.append({"from": c, "to": to})
			write -= 1
		var drop := write + 1
		for y in range(write, -1, -1):
			var k2: int = kinds[_rng.randi() % kinds.size()]
			set_at(Vector2i(x, y), k2)
			spawned.append({"cell": Vector2i(x, y), "kind": k2, "drop": drop})
	return {"falls": falls, "spawned": spawned}


## A swap that makes a line, as [a, b], or [] if the board has none.
func find_move() -> Array:
	for y in range(ROWS):
		for x in range(COLS):
			var a := Vector2i(x, y)
			for d in [Vector2i(1, 0), Vector2i(0, 1)]:
				var b: Vector2i = a + d
				if not in_bounds(b) or at(a) == at(b):
					continue
				_swap_cells(a, b)
				var ok := _makes_line(a) or _makes_line(b)
				_swap_cells(a, b)
				if ok:
					return [a, b]
	return []


func _makes_line(c: Vector2i) -> bool:
	var k := at(c)
	if k == EMPTY:
		return false
	for d in [Vector2i(1, 0), Vector2i(0, 1)]:
		var n := 1
		var p: Vector2i = c + d
		while at(p) == k:
			n += 1
			p += d
		p = c - d
		while at(p) == k:
			n += 1
			p -= d
		if n >= 3:
			return true
	return false


## Fills the board with no lines on it and at least one move.
func _deal() -> void:
	grid.resize(COLS * ROWS)
	for attempt in range(200):
		for y in range(ROWS):
			for x in range(COLS):
				var options: Array[int] = []
				for k in kinds:
					var left := x >= 2 and at(Vector2i(x - 1, y)) == k and at(Vector2i(x - 2, y)) == k
					var up := y >= 2 and at(Vector2i(x, y - 1)) == k and at(Vector2i(x, y - 2)) == k
					if not left and not up:
						options.append(k)
				set_at(Vector2i(x, y), options[_rng.randi() % options.size()])
		if not find_move().is_empty():
			return


## Mixes the tiles that are on the board into a new layout with no lines and at least one move.
func _reshuffle() -> void:
	var tiles: Array = grid.duplicate()
	for attempt in range(200):
		_shuffle(tiles)
		for i in range(tiles.size()):
			grid[i] = int(tiles[i])
		if _find_groups().is_empty() and not find_move().is_empty():
			blenders.clear()
			return
	_deal()  # Mixing didn't work out (very rare): deal a fresh board.
	blenders.clear()


func _shuffle(arr: Array) -> void:
	for i in range(arr.size() - 1, 0, -1):
		var j := _rng.randi_range(0, i)
		var t: Variant = arr[i]
		arr[i] = arr[j]
		arr[j] = t
