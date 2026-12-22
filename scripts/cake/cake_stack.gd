class_name CakeStack
extends RefCounted

## Rules of Cake Stack, the Bakery's stacking game (scenes/cake/cake_game.gd draws it).
## A cake layer slides from side to side over the cake. Dropping it cuts off whatever hangs over
## the edge, and the next layer is as wide as what was left. A drop that is (almost) exactly on top
## is perfect: nothing is lost, it scores more, and a few in a row widen the cake again. The run
## ends with the first layer that misses the cake.
## Everything is measured in art pixels, across from the middle of the cake stand.

const BASE_W := 72  # The first layer, already on the stand. No layer gets wider than it.
const FLAVOURS := 8
const SWING := 54.0  # How far a layer's middle goes to either side.
const PERFECT := 2  # This far off still counts as perfect.
const MIN_W := 4  # Less cake than this on top of the last layer is a miss.
const GROW_STREAK := 3  # From this many perfect drops in a row, each one...
const GROW := 4  # ...widens the cake by this much.

const POINTS := 20
const PERFECT_POINTS := 10  # Extra for a perfect drop, times the ones in a row...
const STREAK_MAX := 5  # ...up to this many times.

## Sliding speed (art pixels per second): at the start, and what it creeps towards.
const SPEED_FROM := 72.0
const SPEED_TO := 172.0
const RAMP := 32.0  # How many layers it takes to get most of the way there.
const FASTER_EVERY := 10  # Layers between "Faster!" calls.

var score := 0
var height := 0  # Layers dropped on the cake (the first one doesn't count).
var streak := 0  # Perfect drops in a row.
var best_streak := 0
var over := false
## The cake from the bottom up: {"x": left edge, "w": width, "flavour", "from": where in the
## flavour's full-width art this piece starts}.
var layers: Array[Dictionary] = []
## The layer sliding about, the same but with a fractional "x".
var moving := {}

var _dir := 1.0
var _first_flavour := 0


func _init(seed_value: int = 0) -> void:
	var rng := RandomNumberGenerator.new()
	if seed_value != 0:
		rng.seed = seed_value
	else:
		rng.randomize()
	_first_flavour = rng.randi_range(0, FLAVOURS - 1)
	layers.append(_piece(-BASE_W / 2, BASE_W, 0))
	_next_layer()


func _piece(x: int, w: int, index: int) -> Dictionary:
	return {"x": x, "w": w, "flavour": (_first_flavour + index) % FLAVOURS, "from": (BASE_W - w) / 2}


func top() -> Dictionary:
	return layers[layers.size() - 1]


func speed() -> float:
	return lerpf(SPEED_FROM, SPEED_TO, 1.0 - exp(-float(height) / RAMP))


## The next layer comes in from the left, then the right, and so on.
func _next_layer() -> void:
	var w := int(top()["w"])
	_dir = 1.0 if layers.size() % 2 == 1 else -1.0
	moving = _piece(0, w, layers.size())
	moving["x"] = -SWING * _dir - float(w) * 0.5


func tick(delta: float) -> void:
	if over:
		return
	var half := float(moving["w"]) * 0.5
	var mid := float(moving["x"]) + half + _dir * speed() * delta
	if absf(mid) > SWING:
		# Turns round at the end, keeping what it had left to go.
		_dir = -signf(mid)
		mid = clampf(signf(mid) * 2.0 * SWING - mid, -SWING, SWING)
	moving["x"] = mid - half


## Drops the sliding layer. Returns what happened: {"type": "perfect" | "cut" | "miss",
## "points", "layer": what stays on the cake ({} for a miss), "scrap": what falls off ({} for a
## perfect drop), "side": which side it falls off (-1 or 1), "grew", "faster"}.
func drop() -> Dictionary:
	if over:
		return {}
	var below := top()
	var x := roundi(float(moving["x"]))
	var w := int(moving["w"])
	var off := x - int(below["x"])
	var side := 1 if off > 0 else -1
	var fallen := moving.duplicate()
	fallen["x"] = x
	if absi(off) > PERFECT and w - absi(off) < MIN_W:
		over = true
		streak = 0
		return {"type": "miss", "points": 0, "layer": {}, "scrap": fallen, "side": side, "grew": false, "faster": false}
	var placed := fallen.duplicate()
	var scrap := {}
	var grew := false
	var points := POINTS
	if absi(off) <= PERFECT:
		streak += 1
		best_streak = maxi(best_streak, streak)
		points += PERFECT_POINTS * mini(streak, STREAK_MAX)
		placed["x"] = below["x"]
		if streak >= GROW_STREAK and w < BASE_W:
			grew = true
			var wider := mini(w + GROW, BASE_W)
			var left := clampi(int(below["x"]) - (wider - w) / 2, -BASE_W / 2, BASE_W / 2 - wider)
			placed = _piece(left, wider, layers.size())
	else:
		streak = 0
		var cut := absi(off)
		placed["w"] = w - cut
		scrap = fallen.duplicate()
		scrap["w"] = cut
		if off > 0:
			scrap["x"] = x + w - cut
			scrap["from"] = int(fallen["from"]) + w - cut
		else:
			placed["x"] = x + cut
			placed["from"] = int(fallen["from"]) + cut
	layers.append(placed)
	height += 1
	score += points
	_next_layer()
	return {"type": "perfect" if scrap.is_empty() else "cut", "points": points, "layer": placed, "scrap": scrap, "side": side, "grew": grew, "faster": height % FASTER_EVERY == 0}
