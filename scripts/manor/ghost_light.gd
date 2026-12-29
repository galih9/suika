class_name GhostLight
extends RefCounted

## The rules of Ghost Light, without anything on the screen (see scenes/manor/ghost_game.gd).
## Ghost cats come out of the furniture of a dark room and drift towards the three guests. In the lantern's
## light a ghost stands still, and when it has been lit long enough it's caught. One that gets to a guest
## scares it and costs a heart. A room is done when all its ghosts are gone; the next has more of them, and
## they're faster. Shy ghosts dart away the first time they're lit, big ones take longer to catch.
##
## Places are pixels of the room: 0 to 180 across the middle of the screen, rows as in ghost_rooms.png.

enum {PLAIN, SHY, BIG}

const HEARTS := 3
const ROOMS := 3  # Library, dining room, music room, and round again.
const LIGHT := 31.0  # How far from its middle the light catches a ghost.
const CATCH_TIME: Array[float] = [0.75, 0.6, 1.5]  # Seconds in the light, by kind.
const POINTS: Array[int] = [10, 15, 25]
const TOGETHER_POINTS := 5  # More for each ghost that's caught while another is in the light.
const HEART_POINTS := 10  # At the end of a room, for each heart left.
const FADE := 0.35  # Of a second's light is lost again per second in the dark.
const APPEAR_TIME := 0.9  # It stays where it came out for so long.
const DART_AT := 0.45  # A shy ghost gets away when it's caught this far,
const DART_TIME := 0.35
const DART := 58.0  # and flees this many pixels.
const SPEED := 12.0  # Pixels a second in the first room,
const FASTER := 2.6  # and more in each room after it.
const PACE: Array[float] = [1.0, 1.15, 0.7]
const SWAY := 13.0
const REACH := 13.0  # This close to a guest it says boo.
const EDGE := Rect2(16, 108, 148, 178)  # Where ghosts can be.
const GUESTS: Array[Vector2] = [Vector2(32, 292), Vector2(90, 292), Vector2(148, 292)]  # Their heads.
## Where ghosts come out, by room.
const NOOKS: Array = [
	[Vector2(22, 140), Vector2(24, 196), Vector2(90, 122), Vector2(158, 140), Vector2(156, 200), Vector2(62, 168), Vector2(118, 176)],
	[Vector2(22, 134), Vector2(28, 186), Vector2(90, 118), Vector2(156, 134), Vector2(152, 188), Vector2(90, 172), Vector2(60, 132)],
	[Vector2(22, 136), Vector2(26, 194), Vector2(70, 130), Vector2(110, 130), Vector2(158, 138), Vector2(154, 194), Vector2(90, 180)],
]

var score := 0
var level := 1
var hearts := HEARTS
var caught := 0  # In the whole run.
var together := 0  # The most in one go.
var to_come := 0  # Ghosts of this room that aren't out yet.
var gone := 0  # Ghosts of this room that were caught or scared somebody.
## {"id", "kind", "from", "at", "guest", "age", "lit" (0 to 1), "darts", "dart" (time left), "to", "phase", "in_light"}
var ghosts: Array[Dictionary] = []
var _wait := 0.0
var _next_id := 0
var _rng := RandomNumberGenerator.new()


func _init(seed_value: int = 0) -> void:
	if seed_value == 0:
		_rng.randomize()
	else:
		_rng.seed = seed_value
	_open_room()


## Ghosts in a room, and how many can be out at once.
static func ghosts_in(room_level: int) -> int:
	return mini(5 + room_level, 18)


static func most_out(room_level: int) -> int:
	return mini(2 + room_level / 2, 6)


static func speed_in(room_level: int) -> float:
	return SPEED + FASTER * (room_level - 1)


static func pause_in(room_level: int) -> float:
	return maxf(2.9 - 0.25 * room_level, 0.8)


func room() -> int:
	return (level - 1) % ROOMS


func is_over() -> bool:
	return hearts <= 0


func is_clear() -> bool:
	return to_come == 0 and ghosts.is_empty()


func next_room() -> void:
	level += 1
	_open_room()


func _open_room() -> void:
	ghosts.clear()
	to_come = ghosts_in(level)
	gone = 0
	_wait = 0.4


## Goes on by `delta` seconds with the light at `light`. What happened, in order:
## {"type": "out" | "dart" | "caught" | "boo" | "clear", "ghost", "points", "guest"}
func step(delta: float, light: Vector2) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	if is_over() or is_clear():
		return events
	_wait -= delta
	if to_come > 0 and _wait <= 0.0 and ghosts.size() < most_out(level):
		_wait = pause_in(level) * _rng.randf_range(0.8, 1.2)
		events.append({"type": "out", "ghost": _come_out()})
	var in_light := 0
	for g in ghosts:
		g["in_light"] = (g["at"] as Vector2).distance_to(light) < LIGHT and float(g["dart"]) <= 0.0
		in_light += int(g["in_light"])
	for g in ghosts.duplicate():
		g["age"] = float(g["age"]) + delta
		var kind := int(g["kind"])
		if g["dart"] > 0.0:
			g["dart"] = float(g["dart"]) - delta
			g["from"] = (g["from"] as Vector2).move_toward(g["to"], DART / DART_TIME * delta)
			_place(g)
			continue
		if g["in_light"]:
			g["lit"] = float(g["lit"]) + delta / CATCH_TIME[kind]
			if int(g["darts"]) > 0 and g["lit"] >= DART_AT:
				_dart(g, light)
				events.append({"type": "dart", "ghost": g})
			elif g["lit"] >= 1.0:
				var points := POINTS[kind] + (TOGETHER_POINTS if in_light > 1 else 0)
				score += points
				caught += 1
				gone += 1
				together = maxi(together, in_light)
				ghosts.erase(g)
				events.append({"type": "caught", "ghost": g, "points": points})
			continue
		g["lit"] = maxf(float(g["lit"]) - FADE * delta, 0.0)
		if g["age"] < APPEAR_TIME:
			continue
		var goal := GUESTS[int(g["guest"])]
		g["from"] = (g["from"] as Vector2).move_toward(goal, speed_in(level) * PACE[kind] * delta)
		_place(g)
		if (g["from"] as Vector2).distance_to(goal) < REACH:
			ghosts.erase(g)
			gone += 1
			hearts -= 1
			events.append({"type": "boo", "ghost": g, "guest": g["guest"]})
			if is_over():
				return events
	if is_clear():
		var bonus := hearts * HEART_POINTS
		score += bonus
		events.append({"type": "clear", "points": bonus})
	return events


## It sways from side to side on its way, less and less the closer it gets.
func _place(g: Dictionary) -> void:
	var from: Vector2 = g["from"]
	var near := clampf(from.distance_to(GUESTS[int(g["guest"])]) / 70.0, 0.0, 1.0)
	var age := maxf(float(g["age"]) - APPEAR_TIME, 0.0)
	var way := from + Vector2(sin(age * 1.5) * SWAY * float(g["phase"]), sin(age * 2.3) * 3.0) * near
	g["at"] = Vector2(clampf(way.x, EDGE.position.x, EDGE.end.x), clampf(way.y, EDGE.position.y, EDGE.end.y + 10.0))


func _come_out() -> Dictionary:
	var free: Array = (NOOKS[room()] as Array).filter(func(at: Vector2) -> bool:
		return ghosts.all(func(g: Dictionary) -> bool: return at.distance_to(g["at"]) > 34.0)
	)
	if free.is_empty():
		free = NOOKS[room()]
	var at: Vector2 = free[_rng.randi() % free.size()]
	var g := {"id": _next_id, "kind": _pick_kind(), "from": at, "at": at, "guest": _rng.randi() % GUESTS.size(), "age": 0.0, "lit": 0.0, "darts": 0, "dart": 0.0, "to": at, "phase": 1.0 if _rng.randf() < 0.5 else -1.0, "in_light": false}
	if int(g["kind"]) == SHY:
		g["darts"] = 1 if level < 6 else 2
	_next_id += 1
	to_come -= 1
	ghosts.append(g)
	return g


## Shy ghosts from the second room on, big ones from the third. The first one of those rooms shows them.
func _pick_kind() -> int:
	var first := to_come == ghosts_in(level)
	if level == 2 and first:
		return SHY
	if level == 3 and first:
		return BIG
	var roll := _rng.randf()
	if level >= 3 and roll < 0.2:
		return BIG
	if level >= 2 and roll > 0.7:
		return SHY
	return PLAIN


## Off to the side with more room, away from the light, but never nearer to its guest.
func _dart(g: Dictionary, light: Vector2) -> void:
	var from: Vector2 = g["from"]
	var side := signf((g["at"] as Vector2).x - light.x)
	if side == 0.0:
		side = float(g["phase"])
	if from.x + side * DART > EDGE.end.x or from.x + side * DART < EDGE.position.x:
		side = -side
	g["darts"] = int(g["darts"]) - 1
	g["dart"] = DART_TIME
	g["lit"] = 0.25
	g["to"] = Vector2(clampf(from.x + side * DART, EDGE.position.x, EDGE.end.x), maxf(from.y - 14.0, EDGE.position.y))
