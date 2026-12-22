class_name BasketRound
extends RefCounted

## Rules of Fruit Basket, the Apple Orchard's catching game (scenes/basket/basket_game.gd draws it).
## Fruit and bombs drop from the treetops. Every fruit that lands in the basket scores, more with a
## long streak. A fruit that hits the ground or a bomb in the basket costs a heart; a bomb that
## misses the basket does nothing. The run ends with the last heart.
## Positions are in screen pixels: the scene sets the field with set_field().

const HEARTS := 3
const FRUIT_KINDS := 15  # The match-3 fruit tiles.
const BASKET_HALF := 57.0  # Half the basket's opening.
const FRUIT_REACH := 16.0  # A fruit this far past the rim still drops in.
const BOMB_REACH := -10.0  # A bomb has to land properly inside.
## A basket slid under a fruit this soon after it passed the rim still catches it.
const LATE_CATCH := 30.0

const POINTS := 10
const STREAK_STEP := 5  # Every this many catches in a row...
const STREAK_POINTS := 2  # ...each fruit is worth this much more...
const STREAK_MAX := 5  # ...up to this many times.

## Falling speed (px/s) and seconds between drops: at the start, and what they creep towards.
const SPEED_FROM := 330.0
const SPEED_TO := 820.0
const GAP_FROM := 1.25
const GAP_TO := 0.52
const RAMP := 45.0  # How many drops it takes to get most of the way there.
const BOMB_FROM := 0.14
const BOMB_TO := 0.36
const NO_BOMBS := 4  # The first few drops are always fruit.
const FASTER_EVERY := 20  # Catches between "Faster!" calls.

## What a player can be asked to do: how fast they move the cat, and how far apart (px) a bomb and
## a fruit landing within BOMB_TIME seconds of each other have to be.
const PLAYER_SPEED := 850.0
const BOMB_ROOM := 135.0
const BOMB_TIME := 0.35

var score := 0
var hearts := HEARTS
var caught := 0
var streak := 0
var best_streak := 0
var dropped := 0
var time := 0.0
## Everything in the air: {"id", "bomb", "kind", "x", "y", "speed", "land"} (land = when it
## reaches the basket's rim).
var items: Array[Dictionary] = []

var _left := 40.0
var _right := 680.0
var _top := 200.0
var _rim := 900.0
var _ground := 1040.0
var _wait := 0.8
var _last_fruit := {}  # Where and when the newest fruit lands, kept after it's gone.
var _next_id := 1
var _rng := RandomNumberGenerator.new()


func _init(seed_value: int = 0) -> void:
	if seed_value != 0:
		_rng.seed = seed_value
	else:
		_rng.randomize()


## left..right: where things may fall. top: where they start. rim: the height of the basket's
## opening. ground: where a fruit is lost. Things already falling keep their place.
func set_field(left: float, right: float, top: float, rim: float, ground: float) -> void:
	_left = left
	_right = right
	_top = top
	_rim = rim
	_ground = ground


func is_over() -> bool:
	return hearts <= 0


## How far the game has sped up, 0 (start) to 1.
func pace() -> float:
	return 1.0 - exp(-float(dropped) / RAMP)


func bomb_chance() -> float:
	return 0.0 if dropped < NO_BOMBS else lerpf(BOMB_FROM, BOMB_TO, pace())


## What the next fruit is worth.
func fruit_points() -> int:
	return POINTS + STREAK_POINTS * mini(streak / STREAK_STEP, STREAK_MAX)


## Moves everything on with the basket's middle at basket_x. Returns what happened, in order:
## {"type": "drop" | "catch" | "miss" | "boom" | "dud", "item": item, "points": int, "faster": bool}.
func tick(delta: float, basket_x: float) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	if is_over():
		return events
	time += delta
	_wait -= delta
	if _wait <= 0.0:
		var item := _drop()
		if item.is_empty():
			_wait = 0.12  # Nowhere fair right now: try again in a moment.
		else:
			_wait = lerpf(GAP_FROM, GAP_TO, pace()) * _rng.randf_range(0.85, 1.15)
			events.append({"type": "drop", "item": item})
	for item in items.duplicate():
		var from: float = item["y"]
		item["y"] = from + float(item["speed"]) * delta
		var y: float = item["y"]
		var off := absf(float(item["x"]) - basket_x)
		if bool(item["bomb"]):
			if from < _rim and y >= _rim and off <= BASKET_HALF + BOMB_REACH:
				items.erase(item)
				_lose_heart()
				events.append({"type": "boom", "item": item})
			elif y >= _ground:
				items.erase(item)
				events.append({"type": "dud", "item": item})
		elif y >= _rim and from < _rim + LATE_CATCH and off <= BASKET_HALF + FRUIT_REACH:
			items.erase(item)
			var points := fruit_points()
			score += points
			caught += 1
			streak += 1
			best_streak = maxi(best_streak, streak)
			events.append({"type": "catch", "item": item, "points": points, "faster": caught % FASTER_EVERY == 0})
		elif y >= _ground:
			items.erase(item)
			_lose_heart()
			events.append({"type": "miss", "item": item})
		if is_over():
			break
	return events


func _lose_heart() -> void:
	hearts = maxi(hearts - 1, 0)
	streak = 0


## Puts something new in the air, somewhere the player can deal with. {} if there's no such place.
func _drop() -> Dictionary:
	var bomb := _rng.randf() < bomb_chance()
	var speed := lerpf(SPEED_FROM, SPEED_TO, pace()) * _rng.randf_range(0.93, 1.07)
	var land := time + (_rim - _top) / speed
	for i in range(24):
		var x := _rng.randf_range(_left, _right)
		if is_fair(bomb, x, land):
			return add_item(bomb, x, speed)
	return {}


func add_item(bomb: bool, x: float, speed: float) -> Dictionary:
	var item := {
		"id": _next_id, "bomb": bomb, "kind": _rng.randi_range(0, FRUIT_KINDS - 1), "x": x, "y": _top,
		"speed": speed, "land": time + (_rim - _top) / speed,
	}
	_next_id += 1
	dropped += 1
	items.append(item)
	if not bomb:
		_last_fruit = item
	return item


## Whether a player can catch every fruit and dodge every bomb if this lands at x at this time.
func is_fair(bomb: bool, x: float, land: float) -> bool:
	for other in items:
		if bool(other["bomb"]) != bomb and absf(float(other["land"]) - land) < BOMB_TIME and absf(float(other["x"]) - x) < BOMB_ROOM:
			return false
	if bomb:
		return true
	var others := items.filter(func(o: Dictionary) -> bool: return not bool(o["bomb"]))
	if not _last_fruit.is_empty() and not others.has(_last_fruit):
		others.append(_last_fruit)
	for other in others:
		var walk := absf(float(other["x"]) - x) - BASKET_HALF
		if walk > PLAYER_SPEED * absf(float(other["land"]) - land):
			return false
	return true
