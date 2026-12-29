class_name IglooStack
extends RefCounted

## The rules of Build the Igloo: falling blocks of ice on a board of COLS x ROWS. A full row freezes and
## leaves the board, and becomes a course of the igloo; ROWS_PER_IGLOO rows finish one, and the
## blocks fall faster for the next. It's over when a new piece finds no room, or one stays above the top.
## Cells are Vector2i, (0, 0) at the top left; a new piece starts partly above the board, at y < 0.
## tick() and the moves tell what happened as events, {"type": ...}:
##   "land" cells, "rows" rows points, "gone" rows from (the igloo's rows before), "igloo" points

const COLS := 10
const ROWS := 18
const ROWS_PER_IGLOO := 8
const NEXT := 3
const ROW_POINTS: Array[int] = [0, 10, 30, 60, 100]  # For 0 to 4 rows at once.
const IGLOO_POINTS := 50

const FALL_TIME := 0.8  # Seconds for one row down at first,
const FASTER := 0.85  # times this for every igloo,
const FALL_LEAST := 0.09  # and never less than this.
const LOCK_TIME := 0.45  # A piece that has landed can still be moved for this long,
const LOCK_MOVES := 12  # and a move starts it again, this many times.
const FREEZE_TIME := 0.62  # A full row turns to ice before it goes.
const SETTLE_TIME := 0.3  # The next piece comes when the rest has come down.
const IGLOO_TIME := 2.1  # A finished igloo gets a moment to itself.

## The pieces, I O T S Z J L, in the square each turns in.
const SHAPES: Array[Array] = [
	["....", "####", "....", "...."],
	["##", "##"],
	[".#.", "###", "..."],
	[".##", "##.", "..."],
	["##.", ".##", "..."],
	["#..", "###", "..."],
	["..#", "###", "..."],
]
const KINDS := 7
const SQUARE := 1  # The O piece.
## Where a turned piece may go when it doesn't fit: the first place that has room.
const KICKS: Array[Vector2i] = [
	Vector2i.ZERO, Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-2, 0), Vector2i(2, 0), Vector2i(0, -2),
]
const SIDES: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]

static var _turned: Array[Array] = []

## Cell -> {"kind", "links": which sides go on in the same piece (1 up, 2 right, 4 down, 8 left)}
var board := {}
var kind := 0
var turn := 0
var at := Vector2i.ZERO
var queue: Array[int] = []
var held := -1
var can_hold := true
var score := 0
var rows_done := 0
var igloos := 0
## Full rows that are freezing right now, and for how long already.
var freezing: Array[int] = []
var frozen_for := 0.0

var _rng := RandomNumberGenerator.new()
var _bag: Array[int] = []
var _wait := 0.0  # Until the next piece, when there's none.
var _falling := false
var _fall := 0.0
var _lock := 0.0
var _lock_moves := 0
var _over := false


func _init(seed_value: int = 0) -> void:
	if seed_value == 0:
		_rng.randomize()
	else:
		_rng.seed = seed_value
	for i in range(NEXT):
		queue.append(_draw_kind())
	_spawn(_take_next())


## The cells of a piece in its square, turned `turns` times to the right.
static func shape(of: int, turns: int) -> Array:
	if _turned.is_empty():
		for rows: Array in SHAPES:
			var cells: Array[Vector2i] = []
			for y in range(rows.size()):
				for x in range(rows.size()):
					if (rows[y] as String)[x] == "#":
						cells.append(Vector2i(x, y))
			for t in range(4):
				_turned.append(cells)
				var next: Array[Vector2i] = []
				for c in cells:
					next.append(Vector2i(rows.size() - 1 - c.y, c.x))
				cells = next
	return _turned[of * 4 + posmod(turns, 4)]


static func links_in(cells: Array, cell: Vector2i) -> int:
	var links := 0
	for i in range(4):
		if cells.has(cell + SIDES[i]):
			links |= 1 << i
	return links


func is_over() -> bool:
	return _over


## True while there's a piece to move.
func is_falling() -> bool:
	return _falling


## The cells of the falling piece.
func cells(place: Vector2i = at, turns: int = turn) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for c: Vector2i in shape(kind, turns):
		out.append(place + c)
	return out


func fits(place: Vector2i, turns: int) -> bool:
	for c in cells(place, turns):
		if c.x < 0 or c.x >= COLS or c.y >= ROWS or board.has(c):
			return false
	return true


## How far down the piece would land.
func landing() -> Vector2i:
	var place := at
	while fits(place + Vector2i.DOWN, turn):
		place.y += 1
	return place


func igloo_rows() -> int:
	return rows_done % ROWS_PER_IGLOO


func fall_time() -> float:
	return maxf(FALL_TIME * pow(FASTER, igloos), FALL_LEAST)


# --- Moves -------------------------------------------------------------------------------------------

func move(dx: int) -> bool:
	return _try(at + Vector2i(dx, 0), turn)


func rotate() -> bool:
	if not _falling or kind == SQUARE:
		return false
	for kick in KICKS:
		if _try(at + kick, turn + 1):
			return true
	return false


## All the way down at once.
func drop() -> Array[Dictionary]:
	if not _falling:
		return []
	at = landing()
	return _land()


## Puts the piece aside and brings back the one that was there, once for every piece that lands.
func hold() -> bool:
	if not _falling or not can_hold:
		return false
	var before := held
	held = kind
	_spawn(before if before >= 0 else _take_next())
	can_hold = false
	return true


func _try(place: Vector2i, turns: int) -> bool:
	if not _falling or not fits(place, turns):
		return false
	at = place
	turn = posmod(turns, 4)
	if _lock > 0.0 and _lock_moves < LOCK_MOVES:
		_lock = 0.0
		_lock_moves += 1
	return true


# --- Time --------------------------------------------------------------------------------------------

func tick(delta: float) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	if _over:
		return events
	if not freezing.is_empty():
		frozen_for += delta
		if frozen_for >= FREEZE_TIME:
			_clear(events)
		return events
	if not _falling:
		_wait -= delta
		if _wait <= 0.0:
			_spawn(_take_next())
		return events
	if fits(at + Vector2i.DOWN, turn):
		_lock = 0.0
		_fall += delta
		while _fall >= fall_time() and fits(at + Vector2i.DOWN, turn):
			_fall -= fall_time()
			at.y += 1
	else:
		_fall = 0.0
		_lock += delta
		if _lock >= LOCK_TIME:
			events.append_array(_land())
	return events


func _draw_kind() -> int:
	if _bag.is_empty():  # Every piece once, in any order, and then again.
		for k in range(KINDS):
			_bag.insert(_rng.randi_range(0, _bag.size()), k)
	return _bag.pop_back()


func _take_next() -> int:
	queue.append(_draw_kind())
	return queue.pop_front()


func _spawn(what: int) -> void:
	kind = what
	turn = 0
	at = Vector2i(4 if kind == SQUARE else 3, -1)
	_fall = 0.0
	_lock = 0.0
	_lock_moves = 0
	can_hold = true
	_falling = fits(at, turn)
	if not _falling:
		_over = true


func _land() -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	var piece := cells()
	_falling = false
	_wait = 0.0
	for c in piece:
		board[c] = {"kind": kind, "links": links_in(piece, c)}
	events.append({"type": "land", "cells": piece})
	for y in range(ROWS):
		if range(COLS).all(func(x: int) -> bool: return board.has(Vector2i(x, y))):
			freezing.append(y)
	if not freezing.is_empty():
		frozen_for = 0.0
		var points := ROW_POINTS[freezing.size()]
		score += points
		events.append({"type": "rows", "rows": freezing.duplicate(), "points": points})
	elif _above():
		_over = true
	return events


func _above() -> bool:
	return board.keys().any(func(c: Vector2i) -> bool: return c.y < 0)


## The frozen rows go and what was on them comes down.
func _clear(events: Array[Dictionary]) -> void:
	var rows := freezing.duplicate()
	freezing.clear()
	var kept := {}
	for c: Vector2i in board:
		if rows.has(c.y):
			continue
		var what: Dictionary = board[c]
		for i in [0, 2]:  # Pieces that were cut are closed off.
			if rows.has(c.y + SIDES[i].y):
				what["links"] = int(what["links"]) & ~(1 << i)
		var down := rows.filter(func(y: int) -> bool: return y > c.y).size()
		kept[c + Vector2i(0, down)] = what
	board = kept
	events.append({"type": "gone", "rows": rows, "from": igloo_rows()})
	rows_done += rows.size()
	_wait = SETTLE_TIME
	if rows_done / ROWS_PER_IGLOO > igloos:
		igloos += 1
		score += IGLOO_POINTS
		_wait += IGLOO_TIME
		events.append({"type": "igloo", "points": IGLOO_POINTS})
	if _above():
		_over = true
