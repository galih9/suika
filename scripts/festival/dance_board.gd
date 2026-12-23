class_name DanceBoard
extends RefCounted

## The rules of the Dance Floor: a board of plain coloured tiles. The player holds a tile and slides over
## touching tiles of the same colour (not diagonally); sliding back lets go of the last one. Letting go
## of MIN_CHAIN or more turns them white, and then into new colours. There is always a move left.

const SIZE := 7
const COLORS := 4
const MIN_CHAIN := 3
const WHITE := -1
const POINTS := 3  # A chain of n pays n * (n - 1) times this.
const WAYS: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]

var tiles := {}  # Vector2i -> colour, or WHITE
var path: Array[Vector2i] = []
var score := 0
var lit := 0  # Tiles in all chains so far.
var longest := 0

var _rng := RandomNumberGenerator.new()


func _init(seed_value: int = 0) -> void:
	if seed_value != 0:
		_rng.seed = seed_value
	else:
		_rng.randomize()
	_deal()


static func points_for(chain: int) -> int:
	return chain * (chain - 1) * POINTS if chain >= MIN_CHAIN else 0


## The finger is on this tile now, at the start or further on. Returns true if the chain changed.
func touch(cell: Vector2i) -> bool:
	if int(tiles.get(cell, WHITE)) == WHITE:
		return false
	if path.is_empty():
		path.append(cell)
		return true
	if path.size() > 1 and path[-2] == cell:
		path.pop_back()
		return true
	if path.has(cell) or tiles[cell] != tiles[path[0]] or not WAYS.has(cell - path[-1]):
		return false
	path.append(cell)
	return true


## The finger lifts. A long enough chain turns white and pays; its cells are returned, to be given to
## refill() a little later. A shorter one is just let go: [].
func release() -> Array[Vector2i]:
	var chain := path.duplicate()
	path.clear()
	if chain.size() < MIN_CHAIN:
		return []
	for cell in chain:
		tiles[cell] = WHITE
	score += points_for(chain.size())
	lit += chain.size()
	longest = maxi(longest, chain.size())
	return chain


## Gives white tiles new colours. Returns true if the whole floor had to change to leave a move.
func refill(cells: Array[Vector2i]) -> bool:
	for attempt in range(30):
		for cell in cells:
			tiles[cell] = _rng.randi_range(0, COLORS - 1)
		if has_move():
			return false
	if tiles.values().has(WHITE):
		return false  # The others that are white now will see to it.
	path.clear()
	_deal()
	return true


func has_move() -> bool:
	var seen := {}
	for start in tiles:
		if seen.has(start) or tiles[start] == WHITE:
			continue
		var group: Array[Vector2i] = [start]
		seen[start] = true
		var i := 0
		while i < group.size():
			for way in WAYS:
				var next := group[i] + way
				if not seen.has(next) and int(tiles.get(next, WHITE)) == tiles[start]:
					seen[next] = true
					group.append(next)
			i += 1
		if group.size() >= MIN_CHAIN:
			return true
	return false


func _deal() -> void:
	while true:
		for y in range(SIZE):
			for x in range(SIZE):
				tiles[Vector2i(x, y)] = _rng.randi_range(0, COLORS - 1)
		if has_move():
			return
