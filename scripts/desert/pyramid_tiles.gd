class_name PyramidTiles
extends RefCounted

## The rules of Pyramid Tiles, without anything on the screen (see scenes/desert/pyramid_game.gd).
## Picture tiles lie on a stone pyramid in layers. A tile with nothing on top of it can be taken: it goes
## into the tray, next to its likes. Three of the same in the tray disappear. The pyramid is done when
## all of its tiles are gone, and a bigger one follows; a full tray ends the game. There's no clock.
##
## Places are in art pixels from the middle of the bottom row, where the top left of a tile is.

const TRAY := 7
const MATCH := 3
const KINDS := 12
const TILE := Vector2i(25, 25)  # The top of a tile...
const FRONT := 6  # ...and the rows of its front below that. Every layer lies this much higher.
const STEP := 24  # From one tile to the next.
const COVER := 8  # A tile is stuck when a higher one hides more rows of its top than this.
const MATCH_POINTS := 10
const CLEAR_POINTS := 50

## Each pyramid: how many kinds of tiles, and its layers from the bottom up. A layer is a triangle:
## [rows, how many rows higher than the bottom row it starts]. From the last one on they stay this big.
const PYRAMIDS: Array[Dictionary] = [
	{"kinds": 5, "layers": [[5, 0.0], [3, 0.5]]},
	{"kinds": 8, "layers": [[7, 0.0], [4, 1.5], [1, 3.0]]},
	{"kinds": 10, "layers": [[7, 0.0], [5, 1.0], [4, 1.5], [1, 3.0]]},
	{"kinds": 10, "layers": [[7, 0.0], [6, 1.0], [5, 1.5], [4, 2.0], [3, 2.5], [1, 3.5]]},
	{"kinds": 11, "layers": [[7, 0.0], [6, 1.0], [5, 1.5], [4, 2.0], [3, 2.5], [2, 3.0], [1, 3.5]]},
	{"kinds": 12, "layers": [[7, 0.0], [6, 1.0], [5, 1.0], [5, 1.5], [4, 2.0], [3, 2.5], [3, 3.0], [1, 3.5]]},
]

var number := 1  # Which pyramid.
var score := 0
var matches := 0
## The tiles still on the pyramid, in the order they're painted: {"id", "layer", "at": Vector2i, "kind", "free"}.
var tiles: Array[Dictionary] = []
var total := 0
## What's in the tray, from left to right: {"id", "kind"}.
var tray: Array[Dictionary] = []
var _random := RandomNumberGenerator.new()
var _under := {}  # Tile id -> the tiles it lies on.
var _on_top := {}  # Tile id -> how many lie on it.


func _init(seed_value: int = 0, first: int = 1) -> void:
	if seed_value == 0:
		_random.randomize()
	else:
		_random.seed = seed_value
	number = first
	_deal()


static func pyramid(which: int) -> Dictionary:
	return PYRAMIDS[clampi(which, 1, PYRAMIDS.size()) - 1]


## Rows of the stone pyramid under the tiles.
static func stone_rows(which: int) -> int:
	return int(pyramid(which)["layers"][0][0])


## Where the tiles of a pyramid lie: {"layer", "at"}, those on top last.
static func places(which: int) -> Array[Dictionary]:
	var all: Array[Dictionary] = []
	var layers: Array = pyramid(which)["layers"]
	for layer in range(layers.size()):
		var rows := int(layers[layer][0])
		for row in range(rows):
			for column in range(row + 1):
				var y := (row - rows + 1 - float(layers[layer][1])) * STEP
				var x := (column - row * 0.5) * STEP
				all.append({"layer": layer, "at": Vector2i(roundi(x), roundi(y) - layer * FRONT) - Vector2i(12, 12)})
	return all


## Whether tile a lies on tile b, so b can't be taken.
static func covers(a: Dictionary, b: Dictionary) -> bool:
	if a["layer"] <= b["layer"]:
		return false
	var up: Vector2i = a["at"]
	var low: Vector2i = b["at"]
	if absi(up.x - low.x) >= STEP - 2:
		return false
	return mini(up.y + TILE.y + FRONT, low.y + TILE.y) - maxi(up.y, low.y) > COVER


## The next pyramid, once this one is cleared.
func next_pyramid() -> void:
	if is_cleared():
		number += 1
		_deal()


func is_cleared() -> bool:
	return tiles.is_empty() and not is_over()


func is_over() -> bool:
	return tray.size() >= TRAY


func index_of(id: int) -> int:
	for i in range(tiles.size()):
		if tiles[i]["id"] == id:
			return i
	return -1


## Takes a tile off the pyramid. {} if it's stuck (or the game is over); otherwise what happened:
## {"id", "kind", "place" (in the tray, before any three go), "matched": the ids that go, "freed": ids, "points"}.
func take(id: int) -> Dictionary:
	var index := index_of(id)
	if index < 0 or is_over() or not tiles[index]["free"]:
		return {}
	var tile := tiles[index]
	tiles.remove_at(index)
	var kind: int = tile["kind"]
	var place := tray.size()
	for i in range(tray.size()):
		if tray[i]["kind"] == kind:
			place = i + 1
	tray.insert(place, {"id": id, "kind": kind})
	var same := tray.filter(func(t: Dictionary) -> bool: return t["kind"] == kind)
	var matched := []
	var points := 0
	if same.size() == MATCH:
		matched = same.map(func(t: Dictionary) -> int: return t["id"])
		tray = tray.filter(func(t: Dictionary) -> bool: return t["kind"] != kind)
		points = MATCH_POINTS
		matches += 1
		if tiles.is_empty():
			points += CLEAR_POINTS
		score += points
	return {"id": id, "kind": kind, "place": place, "matched": matched, "freed": _uncover(tile), "points": points}


## A tile is gone: returns the ids of those that can be taken now.
func _uncover(tile: Dictionary) -> Array:
	var fresh := []
	for low: Dictionary in _under[tile["id"]]:
		_on_top[low["id"]] -= 1
		if _on_top[low["id"]] == 0:
			low["free"] = true
			fresh.append(low["id"])
	return fresh


## Puts a new pyramid together. The kinds are dealt by taking it apart, three free tiles of a kind at a
## time, so there's always a way to clear it.
func _deal() -> void:
	tray.clear()
	tiles.clear()
	for place in places(number):
		tiles.append({"id": number * 1000 + tiles.size(), "layer": place["layer"], "at": place["at"], "kind": -1, "free": false})
	total = tiles.size()
	var bag := []
	while bag.size() < total / MATCH:
		var round_of := range(KINDS)
		_shuffle(round_of)
		bag.append_array(round_of.filter(func(k: int) -> bool: return k < int(pyramid(number)["kinds"])))
	_under.clear()
	_on_top.clear()
	for a in tiles:
		_on_top[a["id"]] = 0
	for a in tiles:
		_under[a["id"]] = tiles.filter(func(b: Dictionary) -> bool: return covers(a, b))
		for b: Dictionary in _under[a["id"]]:
			_on_top[b["id"]] += 1
	var open: Array[Dictionary] = []
	for tile in tiles:
		if _on_top[tile["id"]] == 0:
			tile["free"] = true
			open.append(tile)
	var left := _on_top.duplicate()
	for i in range(total):
		var tile: Dictionary = open.pop_at(_random.randi_range(0, open.size() - 1))
		tile["kind"] = bag[i / MATCH]
		for b: Dictionary in _under[tile["id"]]:
			left[b["id"]] -= 1
			if left[b["id"]] == 0:
				open.append(b)


func _shuffle(list: Array) -> void:
	for i in range(list.size() - 1, 0, -1):
		var j := _random.randi_range(0, i)
		var kept: Variant = list[i]
		list[i] = list[j]
		list[j] = kept
