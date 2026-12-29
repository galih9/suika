class_name IceHoles
extends RefCounted

## The rules of Patch the Ice, without anything on the screen (see scenes/ski/ice_holes_game.gd). The
## lake is SIZE x SIZE cells of ice with holes in it. The player fills them with the three blocks on the
## sled, which can't be turned; when all three are used, three more come. A full hole freezes shut and
## another one opens, until enough are closed for the next lake, where the holes are bigger and odder.
## It's over when no block on the sled fits anywhere.

const SIZE := 8
## Every block as its cells, in the order of ice_blocks.png.
const SHAPES: Array[Array] = [
	[Vector2i(0, 0)],
	[Vector2i(0, 0), Vector2i(1, 0)],
	[Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0)],
	[Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1)],
	[Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0)],
	[Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)],
	[Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1)],
	[Vector2i(2, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1)],
	[Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(1, 1)],
	[Vector2i(1, 0), Vector2i(2, 0), Vector2i(0, 1), Vector2i(1, 1)],
	[Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(2, 1)],
	[Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(0, 2)],
	[Vector2i(0, 0), Vector2i(2, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1)],
	[Vector2i(0, 0), Vector2i(0, 1), Vector2i(0, 2), Vector2i(1, 2), Vector2i(2, 2)],
	[Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1)],
]
## How often each comes, as far as it fits, and how much more often on every further lake.
const ODDS: Array[float] = [1.0, 3.0, 4.0, 4.0, 3.0, 4.0, 3.0, 3.0, 3.0, 2.0, 2.0, 2.0, 0.0, 0.0, 1.0]
const ODDS_MORE: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.3, 0.4, 0.4, 0.4]
const LAST_SHAPES := 5  # When nothing fits any more, one of the first few comes.

const TRAY := 3
const EMPTY := -1
## Lake 1 is done after 5 holes, every further one takes one more, up to GOAL_MOST.
const GOAL_FROM := 4
const GOAL_MOST := 12
const OPEN_MOST := 4  # Holes at once.
const HOLE_POINTS := 5  # For each cell of a hole that closes, times the holes closed by blocks in a row.
const LAKE_POINTS := 50
const SIDES: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]

var lake := 1
var goal := 5
var closed := 0  # On this lake,
var closed_ever := 0  # and in the whole run.
var score := 0
var chain := 0  # Holes closed by the last blocks in a row.
## {"id", "cells": {cell: true}, "left": {cell: true} still water, "blocks": [{"shape", "at"}]}
var holes: Array[Dictionary] = []
var tray: Array[int] = []
## The lake is done; the next one comes with next_lake().
var finished := false
var _ids := 0
var _rng := RandomNumberGenerator.new()


func _init(seed_value: int = 0) -> void:
	if seed_value != 0:
		_rng.seed = seed_value
	else:
		_rng.randomize()
	_start_lake()


func next_lake() -> void:
	if finished:
		lake += 1
		_start_lake()


func _start_lake() -> void:
	finished = false
	closed = 0
	goal = mini(GOAL_FROM + lake, GOAL_MOST)
	holes.clear()
	for i in range(_open_holes()):
		_saw()
	_deal()


func _open_holes() -> int:
	return mini(2 + (lake + 1) / 2, OPEN_MOST)


# --- Playing -----------------------------------------------------------------------------------------

static func cells_at(shape: int, at: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for c: Vector2i in SHAPES[shape]:
		out.append(c + at)
	return out


## The cells of open water.
func water() -> Dictionary:
	var out := {}
	for h in holes:
		out.merge(h["left"])
	return out


## Everywhere the first cell of the block's square can go.
static func spots(open: Dictionary, shape: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for y in range(SIZE):
		for x in range(SIZE):
			var at := Vector2i(x, y)
			if cells_at(shape, at).all(func(c: Vector2i) -> bool: return open.has(c)):
				out.append(at)
	return out


func can_place(slot: int, at: Vector2i) -> bool:
	return not finished and tray[slot] != EMPTY and spots(water(), tray[slot]).has(at)


func fits(slot: int) -> bool:
	return tray[slot] != EMPTY and not spots(water(), tray[slot]).is_empty()


## Puts a block down. What came of it, in order: "close" {"hole", "points", "chain"}, "lake" {"points",
## "holes" that were still open}, "open" {"hole"}, "deal". Nothing if it can't lie there.
func place(slot: int, at: Vector2i) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if not can_place(slot, at):
		return out
	var shape := tray[slot]
	var cells := cells_at(shape, at)
	var hole: Dictionary
	for h in holes:
		if h["left"].has(cells[0]):
			hole = h
	for c in cells:
		hole["left"].erase(c)
	hole["blocks"].append({"shape": shape, "at": at})
	tray[slot] = EMPTY
	score += cells.size()
	if hole["left"].is_empty():
		holes.erase(hole)
		closed += 1
		closed_ever += 1
		chain += 1
		var points: int = HOLE_POINTS * hole["cells"].size() * chain
		score += points
		out.append({"type": "close", "hole": hole, "points": points, "chain": chain})
		if closed >= goal:
			finished = true
			score += LAKE_POINTS
			out.append({"type": "lake", "points": LAKE_POINTS, "holes": holes.duplicate()})
			holes.clear()
			tray.fill(EMPTY)
			return out
	else:
		chain = 0
	if holes.size() < _open_holes():
		var opened := _saw()
		if not opened.is_empty():
			out.append({"type": "open", "hole": opened})
	if tray.count(EMPTY) == TRAY:
		_deal()
		out.append({"type": "deal"})
	return out


func is_over() -> bool:
	return not finished and not range(TRAY).any(fits)


# --- Holes and blocks --------------------------------------------------------------------------------

## A new hole, at least a cell of ice away from the others. Empty when there's no room for one.
func _saw() -> Dictionary:
	var free: Array[Vector2i] = []
	for y in range(SIZE):
		for x in range(SIZE):
			var c := Vector2i(x, y)
			if not holes.any(func(h: Dictionary) -> bool: return _is_near(h["cells"], c)):
				free.append(c)
	if free.is_empty():
		return {}
	for i in range(60):
		var many := _rng.randi_range(mini(4 + lake / 2, 6), mini(6 + lake, 11))
		var cells := {free[_rng.randi_range(0, free.size() - 1)]: true}
		while cells.size() < many:
			var best := Vector2i(-1, -1)
			var most := -INF
			for c in free:
				var beside := _beside(cells, c)
				if beside == 0 or cells.has(c):
					continue
				# Round holes at first; the further the lake, the more chance.
				var value := beside + _rng.randf() * (1.2 + 0.25 * lake)
				if value > most:
					most = value
					best = c
			if best.x < 0:
				break
			cells[best] = true
		if cells.size() == many:
			_ids += 1
			var hole := {"id": _ids, "cells": cells, "left": cells.duplicate(), "blocks": []}
			holes.append(hole)
			return hole
	return {}


func _is_near(cells: Dictionary, c: Vector2i) -> bool:
	for y in range(-1, 2):
		for x in range(-1, 2):
			if cells.has(c + Vector2i(x, y)):
				return true
	return false


static func _beside(cells: Dictionary, c: Vector2i) -> int:
	var n := 0
	for side in SIDES:
		if cells.has(c + side):
			n += 1
	return n


## Three blocks that all have a place, one after the other, if they're put down well.
func _deal() -> void:
	tray.clear()
	var open := water()
	for i in range(TRAY):
		var places := {}
		var sum := 0.0
		for shape in range(SHAPES.size()):
			var odds := ODDS[shape] + ODDS_MORE[shape] * lake
			var at := spots(open, shape)
			if odds > 0.0 and not at.is_empty():
				places[shape] = at
				sum += odds
		if places.is_empty():
			tray.append(_rng.randi_range(0, LAST_SHAPES - 1))
			continue
		var pick := _rng.randf() * sum
		var chosen: int = places.keys()[-1]
		for shape: int in places:
			pick -= ODDS[shape] + ODDS_MORE[shape] * lake
			if pick <= 0.0:
				chosen = shape
				break
		tray.append(chosen)
		var best := {}
		var least := INF
		for at: Vector2i in places[chosen]:
			var rest := open.duplicate()
			for c in cells_at(chosen, at):
				rest.erase(c)
			var value := roughness(rest) + _rng.randf() * 0.5
			if value < least:
				least = value
				best = rest
		open = best


## How hard water is to fill: lonely cells and ragged edges count.
static func roughness(open: Dictionary) -> float:
	const COST: Array[float] = [3.2, 1.3, 0.5, 0.2, 0.0]
	var sum := 0.0
	for c: Vector2i in open:
		sum += COST[_beside(open, c)]
	return sum
