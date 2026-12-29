class_name LuckyCoco
extends RefCounted

## The rules of Lucky Coco, without anything on the screen (see scenes/summer/coco_game.gd): a shell game.
## A fruit is shown under one of the coconut shells, the shells change places, and the player says which
## one hides it. More shells come and they move faster the longer it goes. Three wrong guesses end it.
##
## Places are in art pixels, where a shell's foot stands.

const LIVES := 3
const SHELLS_FIRST := 3
const SHELLS_MOST := 9
const ROUNDS_A_SHELL := 3  # Rounds until one more shell comes.
const SWAP_FIRST := 0.6  # Seconds for two shells to change places in the first round...
const SWAP_FASTER := 0.955  # ...times this for every round after it...
const SWAP_LEAST := 0.22  # ...but never less.
const REST := 0.12  # Between two swaps, as a part of a swap's time.
const FRUITS := 6

const SET := "set"  # The shells go to their places.
const SHOW := "show"  # The fruit is shown.
const MIX := "mix"
const ASK := "ask"  # Waits for the player.
const OPEN := "open"  # The shell the player picked is lifted.
const CLOSE := "close"
const OVER := "over"

const DROP := 0.42  # How long a new shell falls.
const LIFT := 0.2
const PLACES := {
	3: [[250, 3]],
	4: [[222, 2], [288, 2]],
	5: [[222, 3], [288, 2]],
	6: [[222, 3], [288, 3]],
	7: [[206, 2], [254, 3], [302, 2]],
	8: [[206, 3], [254, 2], [302, 3]],
	9: [[206, 3], [254, 3], [302, 3]],
}
const COLUMNS := {2: [63, 117], 3: [44, 90, 136]}

var score := 0
var lives := LIVES
var round_number := 1
var found := 0
var streak := 0
var phase := SET
var phase_time := 0.0
## {"at", "from", "lift" (0 to 1), "up" (it should be lifted), "drop" (0 to 1 while it falls, 1 when it's down)}
var shells: Array[Dictionary] = []
var fruit := 0  # The shell that hides it.
var kind := 0  # Which fruit it is.
var picked := -1
var fresh := false  # A new shell came this round.
## The swaps going on: {"a", "b" (places), "side" (1 or -1), "feint" (they turn back)}
var moves: Array[Dictionary] = []
var move_time := 0.0
var _order: Array[int] = []  # The shell on every place.
var _left := 0
var _last := Vector2i(-1, -1)
var _told := false
var _rng := RandomNumberGenerator.new()


func _init(seed_value: int = 0, from_round: int = 1) -> void:
	if seed_value == 0:
		_rng.randomize()
	else:
		_rng.seed = seed_value
	round_number = from_round
	_next_round()


static func shells_in(in_round: int) -> int:
	return mini(SHELLS_MOST, SHELLS_FIRST + (in_round - 1) / ROUNDS_A_SHELL)


static func swaps_in(in_round: int) -> int:
	return mini(16, 4 + int(in_round * 0.6))


static func swap_time(in_round: int) -> float:
	return maxf(SWAP_LEAST, SWAP_FIRST * pow(SWAP_FASTER, in_round - 1))


## How likely it is that two pairs move at once.
static func pair_odds(in_round: int) -> float:
	return 0.0 if in_round < 5 else minf(0.6, 0.15 + 0.04 * (in_round - 5))


## How likely it is that a swap turns back halfway.
static func feint_odds(in_round: int) -> float:
	return 0.0 if in_round < 8 else 0.14


static func look_time(in_round: int) -> float:
	return maxf(0.75, 1.25 - 0.04 * in_round)


static func points_for(count: int, in_a_row: int) -> int:
	return 10 * count + 10 * mini(in_a_row - 1, 5)


static func places(count: int) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for row: Array in PLACES[count]:
		for x: int in COLUMNS[row[1]]:
			out.append(Vector2(x, row[0]))
	return out


func is_over() -> bool:
	return phase == OVER


func _go(to: String) -> void:
	phase = to
	phase_time = 0.0


func _next_round() -> void:
	var before := shells.size()
	var at := places(shells_in(round_number))
	for i in range(at.size()):
		if i >= before:
			# The first ones come one after another.
			shells.append({"at": at[i], "from": at[i], "lift": 0.0, "up": false, "drop": 0.0 if before > 0 else -0.25 * i})
		shells[i]["from"] = shells[i]["at"]
	fresh = before > 0 and at.size() > before
	_order.assign(range(at.size()))
	fruit = _rng.randi_range(0, at.size() - 1)
	kind = (kind + _rng.randi_range(1, FRUITS - 1)) % FRUITS  # Another one than the last.
	picked = -1
	moves.clear()
	_left = swaps_in(round_number)
	_go(SET)


## The player's guess. False when it isn't the time for one.
func pick(shell: int) -> bool:
	if phase != ASK or shell < 0 or shell >= shells.size():
		return false
	picked = shell
	_told = false
	_go(OPEN)
	return true


## Goes on by `delta` seconds. Returns what happened, each with "type": new_shell, swap, found ("shell",
## "points", "streak"), empty ("shell"), over.
func tick(delta: float) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	for s in shells:
		s["drop"] = minf(float(s["drop"]) + delta / DROP, 1.0)
		s["lift"] = move_toward(s["lift"], 1.0 if s["up"] else 0.0, delta / LIFT)
	if phase == OVER:
		return events
	phase_time += delta
	match phase:
		SET:
			if fresh and phase_time - delta <= 0.0:
				events.append({"type": "new_shell"})
			var k := smoothstep(0.0, 1.0, phase_time / 0.4)
			var at := places(shells.size())
			for i in range(shells.size()):
				shells[i]["at"] = (shells[i]["from"] as Vector2).lerp(at[i], k)
			if phase_time > (1.05 if fresh else 0.7):
				_go(SHOW)
		SHOW:
			var look := LIFT + look_time(round_number)
			shells[fruit]["up"] = phase_time < look
			if phase_time > look + 0.36:
				_go(MIX)
		MIX:
			_mix(delta, events)
		OPEN:
			_open(events)
		CLOSE:
			if phase_time > 0.28:
				if picked == fruit:
					round_number += 1
				_next_round()
	return events


func _mix(delta: float, events: Array[Dictionary]) -> void:
	if moves.is_empty():
		if _left == 0:
			_go(ASK)
			return
		_left -= 1
		moves = _plan()
		move_time = 0.0
		events.append({"type": "swap"})
	move_time += delta
	var part := move_time / swap_time(round_number)
	for m in moves:
		_carry(m, minf(part, 1.0))
	if part < 1.0 + REST:
		return
	for m in moves:
		if not m["feint"]:
			var one := _order[m["a"]]
			_order[m["a"]] = _order[m["b"]]
			_order[m["b"]] = one
	moves.clear()


## The next one or two pairs. Mostly the shell with the fruit is one of them.
func _plan() -> Array[Dictionary]:
	var at := places(shells.size())
	var out: Array[Dictionary] = []
	var busy: Array[int] = []
	var count := 2 if shells.size() > 3 and _rng.randf() < pair_odds(round_number) else 1
	for n in range(count):
		var pairs: Array[Vector2i] = []
		var mine: Array[Vector2i] = []
		for a in range(at.size()):
			for b in range(a + 1, at.size()):
				# Next to each other, so they don't run through the others.
				if busy.has(a) or busy.has(b) or (at.size() > 3 and at[a].distance_to(at[b]) >= 86.0):
					continue
				pairs.append(Vector2i(a, b))
				if _order[a] == fruit or _order[b] == fruit:
					mine.append(Vector2i(a, b))
		if pairs.is_empty():
			break
		var from := mine if n == 0 and not mine.is_empty() and _rng.randf() < 0.62 else pairs
		var pair := from[_rng.randi_range(0, from.size() - 1)]
		if n == 0:
			if pair == _last and from.size() > 1:
				pair = from[(from.find(pair) + 1) % from.size()]
			_last = pair
		busy.append_array([pair.x, pair.y])
		out.append({"a": pair.x, "b": pair.y, "side": 1 if _rng.randf() < 0.5 else -1, "feint": _rng.randf() < feint_odds(round_number)})
	return out


## Both shells of a swap, `part` (0 to 1) of the way round each other.
func _carry(m: Dictionary, part: float) -> void:
	var at := places(shells.size())
	var a := at[m["a"]]
	var b := at[m["b"]]
	var turn := PI * (0.42 * sin(PI * part) if m["feint"] else smoothstep(0.0, 1.0, part))
	var half := (a - b) * 0.5
	# Wide enough to get past each other, and with many shells no further than the table goes.
	var wide := clampf(half.length() * 0.56, 11.0, 26.0) if shells.size() == 3 else 14.0
	var out := half * cos(turn) + half.orthogonal().normalized() * wide * float(m["side"]) * sin(turn)
	shells[_order[m["a"]]]["at"] = (a + b) * 0.5 + out
	shells[_order[m["b"]]]["at"] = (a + b) * 0.5 - out


func _open(events: Array[Dictionary]) -> void:
	var right := picked == fruit
	shells[picked]["up"] = true
	if not _told and phase_time > 0.16:
		_told = true
		if right:
			found += 1
			streak += 1
			var points := points_for(shells.size(), streak)
			score += points
			events.append({"type": "found", "shell": picked, "points": points, "streak": streak})
		else:
			streak = 0
			lives -= 1
			events.append({"type": "empty", "shell": picked})
	if not right and phase_time > 0.75:
		shells[fruit]["up"] = true  # Where it was.
	if phase_time > (1.45 if right else 2.2):
		if lives <= 0:
			_go(OVER)
			events.append({"type": "over"})
			return
		for s in shells:
			s["up"] = false
		_go(CLOSE)
