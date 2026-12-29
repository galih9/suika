class_name TreasureDig
extends RefCounted

## The rules of Treasure Dig, without anything on the screen (see scenes/desert/dig_game.gd).
## A field of sand hides five treasures and some scorpions. Digging a square shows how many scorpions
## are in the eight around it; when there are none, those are dug too. A treasure is found when all of
## its squares are dug, and the level is done when all five are. Every sting costs a heart, and there's
## one more scorpion in every level. The first dig is always safe but never gives much away, and every
## level can be done without guessing. There's no clock.
##
## A square is a number, x + y * COLUMNS. Sets of squares are bits of an int.

const COLUMNS := 7
const ROWS := 8
const SQUARES := COLUMNS * ROWS
const HEARTS := 3
const START_SCORPIONS := 8
const MOST_SCORPIONS := 14
const SQUARE_POINTS := 1
const LEVEL_POINTS := 50
const MOST_AT_FIRST := 20  # Squares the first dig opens at most, and it finds one treasure at most.
const TRIES := 600  # Fields laid out until one is good. Far fewer are enough.

enum {MASK, VASE, COLLAR, RUBY, SCARAB}
## Each treasure's width and height in squares, and its points.
const SIZES: Array[Vector2i] = [Vector2i(2, 2), Vector2i(1, 2), Vector2i(2, 1), Vector2i(1, 1), Vector2i(1, 1)]
const POINTS: Array[int] = [50, 20, 20, 10, 10]

var score := 0
var level := 1
var hearts := HEARTS
var found := 0  # Treasures in the whole run.
var laid := false  # The field is laid out by the first dig, around it.
var scorpions := 0
var dug := 0
var stung := 0  # Scorpions that were dug up.
var flags := 0
## By kind: {"squares": Array[int], "bits", "found"}. Empty before the first dig.
var treasures: Array[Dictionary] = []
var numbers := PackedInt32Array()
var _rng := RandomNumberGenerator.new()

static var _near: Array[int] = []  # Bits of the squares around each square.


func _init(seed_value: int = 0) -> void:
	if seed_value == 0:
		_rng.randomize()
	else:
		_rng.seed = seed_value


static func square(x: int, y: int) -> int:
	return x + y * COLUMNS


static func place(s: int) -> Vector2i:
	return Vector2i(s % COLUMNS, s / COLUMNS)


static func near(s: int) -> int:
	if _near.is_empty():
		for i in range(SQUARES):
			var bits := 0
			for y in range(maxi(i / COLUMNS - 1, 0), mini(i / COLUMNS + 2, ROWS)):
				for x in range(maxi(i % COLUMNS - 1, 0), mini(i % COLUMNS + 2, COLUMNS)):
					if square(x, y) != i:
						bits |= 1 << square(x, y)
			_near.append(bits)
	return _near[s]


static func count(bits: int) -> int:
	var n := 0
	while bits != 0:
		bits &= bits - 1
		n += 1
	return n


static func squares_of(bits: int) -> Array[int]:
	var list: Array[int] = []
	for s in range(SQUARES):
		if bits >> s & 1:
			list.append(s)
	return list


func is_over() -> bool:
	return hearts <= 0


func is_done() -> bool:
	return laid and treasures.all(func(t: Dictionary) -> bool: return t["found"])


func scorpions_in_level() -> int:
	return mini(START_SCORPIONS + level - 1, MOST_SCORPIONS)


## Scorpions that are neither flagged nor dug up, as far as the player knows. Less than 0 with too many flags.
func scorpions_left() -> int:
	return scorpions_in_level() - count(flags) - count(stung)


func found_in_level() -> int:
	var n := 0
	for t in treasures:
		n += int(t["found"])
	return n


func is_shut(s: int) -> bool:
	return not ((dug | stung) >> s & 1)


func has_flag(s: int) -> bool:
	return flags >> s & 1 == 1


## Puts a flag on a square or takes it away. Whether it did.
func flag(s: int) -> bool:
	if not is_shut(s) or is_done() or is_over():
		return false
	flags ^= 1 << s
	return true


## Digs a square, unless it has a flag. What happened, in order:
## {"type": "open", "squares": [[square, steps from the dug one], ...]}, {"type": "sting", "square"},
## {"type": "treasure", "kind", "points"}, {"type": "clear", "points"}
func dig(s: int) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	if not is_shut(s) or has_flag(s) or is_done() or is_over():
		return events
	if not laid:
		_lay(s)
	if scorpions >> s & 1:
		stung |= 1 << s
		hearts -= 1
		events.append({"type": "sting", "square": s})
		return events
	var opened := _open(s)
	score += opened.size() * SQUARE_POINTS
	events.append({"type": "open", "squares": opened})
	for kind in range(treasures.size()):
		var t := treasures[kind]
		if not t["found"] and int(t["bits"]) & ~dug == 0:
			t["found"] = true
			found += 1
			score += POINTS[kind]
			events.append({"type": "treasure", "kind": kind, "points": POINTS[kind]})
	if is_done():
		score += LEVEL_POINTS
		events.append({"type": "clear", "points": LEVEL_POINTS})
	return events


## Fresh sand with one more scorpion under it. Hearts that were lost stay lost.
func next_level() -> void:
	level += 1
	laid = false
	treasures.clear()
	scorpions = 0
	dug = 0
	stung = 0
	flags = 0


## Opens s, and as long as there's a 0, what's around it. Flags on the way are taken off.
func _open(s: int) -> Array:
	var out := [[s, 0]]
	var seen := 1 << s
	var i := 0
	while i < out.size():
		var at: int = out[i][0]
		dug |= 1 << at
		if numbers[at] == 0:
			for n in squares_of(near(at) & ~seen & ~dug):
				seen |= 1 << n
				out.append([n, int(out[i][1]) + 1])
		i += 1
	flags &= ~dug
	return out


# --- Laying out a field ------------------------------------------------------------------------------

func _lay(first: int) -> void:
	for i in range(TRIES):
		_shuffle(first)
		if _starts_small(first) and can_be_solved(first):
			break
	laid = true


func _shuffle(first: int) -> void:
	var taken := near(first) | 1 << first
	treasures.clear()
	for kind in range(SIZES.size()):
		var wide := SIZES[kind]
		while true:
			var corner := Vector2i(_rng.randi_range(0, COLUMNS - wide.x), _rng.randi_range(0, ROWS - wide.y))
			var list: Array[int] = []
			var bits := 0
			for y in range(wide.y):
				for x in range(wide.x):
					var s := square(corner.x + x, corner.y + y)
					list.append(s)
					bits |= 1 << s
			if bits & taken == 0:
				taken |= bits
				treasures.append({"squares": list, "bits": bits, "found": false})
				break
	scorpions = 0
	var left := scorpions_in_level()
	while left > 0:
		var s := _rng.randi_range(0, SQUARES - 1)
		if taken >> s & 1 == 0:
			taken |= 1 << s
			scorpions |= 1 << s
			left -= 1
	numbers.resize(SQUARES)
	for s in range(SQUARES):
		numbers[s] = count(near(s) & scorpions)


## Whether the first dig leaves most of the field for later.
func _starts_small(first: int) -> bool:
	var flagged := flags
	var opened := _open(first).size()
	var whole := 0
	for t in treasures:
		whole += int(int(t["bits"]) & ~dug == 0)
	dug = 0
	flags = flagged
	return opened <= MOST_AT_FIRST and whole <= 1


## Whether a careful player finds all the treasures without a guess. Changes nothing.
func can_be_solved(first: int) -> bool:
	var before := dug
	var flagged := flags
	dug = 0
	_open(first)
	var goal := 0
	for t in treasures:
		goal |= int(t["bits"])
	while goal & ~dug != 0:
		var safe: int = think()["safe"]
		if safe == 0:
			break
		for s in squares_of(safe):
			if dug >> s & 1 == 0:
				_open(s)
	var solved := goal & ~dug == 0
	dug = before
	flags = flagged
	return solved


## What the open numbers prove, looking at one or two of them at a time: {"safe", "bad"}, bits of shut squares.
func think() -> Dictionary:
	var shut := ~(dug | stung) & ((1 << SQUARES) - 1)
	var rules := {}  # Bits of shut squares -> how many scorpions are in them
	for s in squares_of(dug):
		var around := near(s) & shut
		if around != 0:
			rules[around] = numbers[s] - count(near(s) & stung)
	var safe := 0
	var bad := 0
	for turn in range(6):
		var left := {}
		for bits: int in rules:
			var rest := bits & ~safe & ~bad
			var n: int = rules[bits] - count(bits & bad)
			if rest == 0:
				continue
			if n == 0:
				safe |= rest
			elif n == count(rest):
				bad |= rest
			else:
				left[rest] = n
		var keys := left.keys()
		for a: int in keys:
			for b: int in keys:
				if a != b and a & ~b == 0:  # All of a is in b, too.
					left[b & ~a] = int(left[b]) - int(left[a])
		if left == rules:
			break
		rules = left
	return {"safe": safe, "bad": bad}
