class_name MergeManor
extends RefCounted

## What goes on at the open Haunted Cat Manor (see MergeGrand). By day cats stroll through the garden and round the
## fence; at night a band plays on the lawn, guests dance under the bulbs and ghost cats and bats come out. Whoever
## has been there goes home with a pumpkin on its head, in Dracula's cape or with Frankenstein's bandage on: numbers
## from MergeCustomers.HATS on (see MergeCustomers.COSTUMES). Visitors go in at the front door or one of the two shops.
##
## Every sprite is a child of the building, sorted by its meta "depth" like the rest of it. The art is in
## tools/haunted_manor/, and so are the places below: iso units from the footprint's centre, and the height.

## The paths: places on the ground, and which are joined.
const NODES := [
	# 0 on the lane, 1 in the gate, 2 to 7 round the fountain; 7 is at the foot of the front steps.
	Vector2(-8.0, 77.0), Vector2(-8.0, 62.0), Vector2(-8.0, 44.0), Vector2(-23.0, 27.0), Vector2(-17.0, 39.0), Vector2(7.0, 27.0), Vector2(1.0, 39.0), Vector2(-8.0, 12.0),
	# 8 to 11 over the lawn, 12 the sweet shop.
	Vector2(-30.0, 28.0), Vector2(-49.0, 31.0), Vector2(-27.0, 61.5), Vector2(-47.0, 49.0), Vector2(-58.0, 51.0),
	# 13 and 14 to the side gate, 15 on the lane there, 16 and 17 the costume shop, 18 the end.
	Vector2(18.0, 24.0), Vector2(50.0, 24.0), Vector2(77.0, 24.0), Vector2(77.0, -22.5), Vector2(77.0, -14.0), Vector2(77.0, -66.0),
	# 19 the front corner, 20 the other end of the lane, 21 to 23 the graveyard.
	Vector2(77.0, 77.0), Vector2(-70.0, 77.0), Vector2(2.0, 46.0), Vector2(18.0, 52.0), Vector2(33.0, 52.0),
]
const LINKS := [
	[0, 1], [1, 2], [2, 4], [4, 3], [2, 6], [6, 5], [3, 7], [5, 7], [3, 8], [8, 9], [9, 11], [11, 12], [1, 10], [5, 13], [13, 14], [14, 15],
	[15, 17], [17, 16], [16, 18], [15, 19], [19, 0], [0, 20], [2, 21], [21, 22], [22, 23],
]
const STEPS := 7
## The place each of the visitors' spots (see MergeGrand.BUILDINGS) is reached from.
const FROM := [7, 7, 7, 7, 12, 12, 16, 17, 9, 9, 8, 10, 10, 4, 22]
const FRONT_DOOR := Vector3(-8.0, -6.0, 5.0)
## The doors by the spots in front of them: where a cat goes in.
const DOORS := {0: FRONT_DOOR, 1: FRONT_DOOR, 2: FRONT_DOOR, 3: FRONT_DOOR, 4: Vector3(-58.0, 47.0, 0.0), 6: Vector3(69.5, -22.5, 0.0)}
## A visit indoors, as shares of the whole: going in, and coming out in costume.
const IN_BY := 0.08
const OUT_AT := 0.62
const OUT_BY := 0.70
const DRESSED_AT := 0.72  # Those who stay outside put theirs on late in the visit.

const SPEED := MergeCustomers.WALK_SPEED
const PUMPKIN := MergeCustomers.HATS
const CAPE := PUMPKIN + 1
const BANDAGE := PUMPKIN + 2
## They stroll to and fro: which cat, what it wears (-1: nothing), the way, and where on it they start.
const WALKERS := [
	[0, CAPE, [Vector2(-66.0, 77.0), Vector2(-26.0, 77.0)], 0.1], [1, PUMPKIN, [Vector2(12.0, 77.0), Vector2(60.0, 77.0)], 0.6],
	[4, -1, [Vector2(77.0, 66.0), Vector2(77.0, 30.0)], 0.2], [2, BANDAGE, [Vector2(77.0, 8.0), Vector2(77.0, -12.0)], 0.7],
	[3, -1, [Vector2(20.0, 24.0), Vector2(48.0, 24.0)], 0.4], [0, PUMPKIN, [Vector2(77.0, -34.0), Vector2(77.0, -68.0)], 0.0],
]
## Settled for the day, or the night: sheet, which cat, its two poses, place, mirrored, what it wears.
const BY_DAY := [
	[MergeCustomers.ACTIONS, 2, [0, 1], Vector2(6.0, 14.0), true, -1], [MergeCustomers.FUN, 0, [10, 11], Vector2(-42.0, 26.0), false, -1],
	[MergeCustomers.PLAY, 3, [0, 1], Vector2(-34.0, 20.0), false, -1], [MergeCustomers.FUN, 4, [10, 11], Vector2(14.0, 14.0), true, -1],
	[MergeCustomers.ACTIONS, 1, [1, 0], Vector2(38.0, 52.0), false, CAPE], [MergeCustomers.MEALS, 1, [0, 1], Vector2(-45.5, 61.5), true, -1],
]
const BY_NIGHT := [
	[MergeCustomers.ACTIONS, 2, [0, 1], Vector2(6.0, 14.0), true, BANDAGE], [MergeCustomers.MEALS, 1, [0, 1], Vector2(-45.5, 61.5), true, CAPE],
]
## Dancing at night: which cat, what it wears, where.
const DANCERS := [[0, PUMPKIN, Vector2(-34.0, 45.0)], [4, CAPE, Vector2(-47.0, 42.0)], [3, BANDAGE, Vector2(-26.0, 32.0)], [1, -1, Vector2(-52.0, 24.0)]]
## The band: part of it (see MergeGrand), which cat, where.
const BAND := [[MergeGrand.GUITAR, 3, Vector2(-47.0, 14.0)], [MergeGrand.SINGER, 0, Vector2(-38.0, 14.0)]]
const BAND_ANCHOR := Vector2(26.0, 40.0)

const GHOST_CATS := preload("res://assets/merge/manor_ghosts.png")
const GHOST_ANCHOR := Vector2(14.0, 21.0)
const GHOST_SHOW := 0.85
const GHOST_ROUND := 11.0  # Seconds for a round.
## Ghost cats at night: the middle of its round, how wide and how far that is, how high it floats, and where it starts.
const GHOSTS := [
	[Vector2(-49.0, 29.0), Vector2(3.0, 3.0), 8.0, 0.0], [Vector2(-30.0, 23.0), Vector2(3.0, 3.0), 8.0, 0.6], [Vector2(-8.0, 30.0), Vector2(16.0, 15.0), 14.0, 0.15],
	[Vector2(-8.0, 27.0), Vector2(16.0, 16.0), 17.0, 0.65], [Vector2(33.0, 52.0), Vector2(14.0, 6.0), 9.0, 0.4], [Vector2(46.0, 52.0), Vector2(8.0, 8.0), 11.0, 0.9],
	[Vector2(-70.0, 10.0), Vector2(5.0, 14.0), 26.0, 0.2], [Vector2(38.0, 20.0), Vector2(9.0, 5.0), 14.0, 0.7], [Vector2(-8.0, -30.0), Vector2(17.0, 14.0), 128.0, 0.1], [Vector2(24.0, -24.0), Vector2(14.0, 5.0), 100.0, 0.55],
]
const BATS := preload("res://assets/merge/manor_bats.png")
## Bats round the tower at night, in pixels from the middle: where, how wide, how high, where they start.
const BAT_ROUNDS := [[Vector2(-55.0, -200.0), Vector2(70.0, 22.0), 0.0], [Vector2(5.0, -205.0), Vector2(95.0, 18.0), 0.4], [Vector2(120.0, -170.0), Vector2(60.0, 20.0), 0.7]]
## Cats of its own that come out at the front door in costume, take a walk and go in again.
const GUESTS := 4
const SIGHTS: Array[int] = [23, 11, 14, 20, 19, 18]
const INSIDE_TIME := 5.0
const STEP_TIME := 0.8  # Through the door.

static var _paths: AStar2D


static func _at(p: Vector2, z: float = 0.0) -> Vector2:
	return MergeCustomers._iso(p.x, p.y, z)


# --- Finding the way ---------------------------------------------------------------------------

## The places on the way from one to another, both of them included.
static func way(from: int, to: int) -> Array[Vector2]:
	if _paths == null:
		_paths = AStar2D.new()
		for i in range(NODES.size()):
			_paths.add_point(i, NODES[i])
		for link in LINKS:
			_paths.connect_points(link[0], link[1])
	var out: Array[Vector2] = []
	for i in _paths.get_id_path(from, to):
		out.append(_at(NODES[i]))
	return out


## The turns between the way in and a visitor's spot.
static func turns(seat: int) -> Array:
	return Array(way(0, FROM[seat])).slice(1)


# --- Visitors ----------------------------------------------------------------------------------

## Shows a visitor `k` (0 to 1) of the way through its visit: in at the door, out of sight, and out again in costume. False if
## its spot isn't in front of a door.
static func visit(c: Dictionary, s: Sprite2D, spot: Vector2, k: float, t: float) -> bool:
	var seat := int(c["seat"])
	if not DOORS.has(seat):
		if k >= DRESSED_AT:
			_dress(c)
		return false
	var inside := 0.0
	if k < IN_BY:
		inside = k / IN_BY
	elif k < OUT_AT:
		inside = 1.0
	elif k < OUT_BY:
		inside = 1.0 - (k - OUT_AT) / (OUT_BY - OUT_AT)
	if k >= OUT_AT:
		_dress(c)
	var row := int(c["variant"]) * MergeCustomers.COLUMNS
	s.offset = -MergeCustomers.FRAME_ANCHOR
	step_in(s, row, spot, DOORS[seat], inside, k >= OUT_AT, t)
	if k >= OUT_BY:
		s.texture = MergeCustomers.ACTIONS
		s.frame = row + ([MergeCustomers.SMILE, MergeCustomers.SMILE, MergeCustomers.TAIL_OUT, MergeCustomers.TAIL_UP, MergeCustomers.SITTING] as Array)[int(t / 0.4) % 5]
	return true


static func any_costume() -> int:
	return MergeCustomers.HATS + randi() % MergeCustomers.COSTUMES


## Gives a visitor a costume, once. It goes on instead of anything from the desert.
static func _dress(c: Dictionary) -> void:
	if int(c.get("hat", -1)) < MergeCustomers.HATS:
		c["hat"] = any_costume()


## A cat part of the way through a door: `k` 0 in front of it, 1 out of sight. Up the steps, if there are any.
static func step_in(s: Sprite2D, row: int, front: Vector2, door: Vector3, k: float, out: bool, t: float) -> void:
	var to := Vector2(door.x, door.y)
	var at := front.lerp(to, k)
	var heads := _at(to) - _at(front)
	if out:
		heads = -heads
	s.position = _at(at, door.z * k).round()
	s.set_meta("depth", at.x + at.y + 3.0)
	s.modulate.a = clampf((1.0 - k) * 3.0, 0.0, 1.0)
	s.texture = MergeCustomers.SHEET
	s.flip_h = heads.x < 0.0
	s.frame = row + (MergeCustomers.WALK_BACK if heads.y < 0.0 else MergeCustomers.WALK_FRONT) + int(t * MergeCustomers.WALK_FPS) % 4


# --- Life at the manor -------------------------------------------------------------------------

## Puts everyone in their places. What it returns goes to update().
static func open_up(item: Sprite2D, shown: bool, dark: bool) -> Dictionary:
	var life := {"t": randf() * 60.0, "nodes": [], "day": [], "night": [], "guests": [], "shown": shown, "dark": dark, "manor": true}
	life["walkers"] = WALKERS.map(func(_w: Array) -> Sprite2D: return _add_cat(item, life))
	for time in ["day", "night"]:
		for d: Array in (BY_DAY if time == "day" else BY_NIGHT):
			var s := _add_cat(item, life)
			s.position = _at(d[3])
			s.flip_h = d[4]
			s.set_meta("depth", (d[3] as Vector2).x + (d[3] as Vector2).y)
			_wear(s, d[0], int(d[5]))
			(life[time] as Array).append(s)
	life["settled"] = (life["day"] as Array) + (life["night"] as Array)
	life["dancers"] = DANCERS.map(func(d: Array) -> Sprite2D:
		var s := _add_cat(item, life)
		s.position = _at(d[2])
		s.set_meta("depth", (d[2] as Vector2).x + (d[2] as Vector2).y)
		_wear(s, MergeCustomers.FUN, int(d[1]))
		return s)
	life["band"] = BAND.map(func(d: Array) -> Sprite2D:
		var s := _add(item, life, MergeGrand.BAND, MergeGrand.BAND_COLUMNS, MergeCustomers.VARIANTS, BAND_ANCHOR)
		s.position = _at(d[2])
		s.set_meta("depth", (d[2] as Vector2).x + (d[2] as Vector2).y)
		return s)
	life["ghosts"] = GHOSTS.map(func(_g: Array) -> Sprite2D:
		var s := _add(item, life, GHOST_CATS, 4, 4, GHOST_ANCHOR)
		s.modulate.a = GHOST_SHOW
		s.set_meta("light", "fire")
		return s)
	life["bats"] = BAT_ROUNDS.map(func(_b: Array) -> Sprite2D:
		var s := _add(item, life, BATS, 2, 1, Vector2(6.0, 3.0))
		s.set_meta("depth", MergeGrand.FRONT_DEPTH)
		return s)
	for who in ["dancers", "band", "ghosts", "bats"]:
		(life["night"] as Array).append_array(life[who])
	for i in range(GUESTS):
		var guest := {"sprite": _add_cat(item, life), "cat": (i * 2 + 1) % MergeCustomers.VARIANTS, "hat": any_costume(), "t": -INSIDE_TIME * float(i), "step": "inside", "way": [], "at": STEPS}
		(guest["sprite"] as Sprite2D).modulate.a = 0.0
		(life["guests"] as Array).append(guest)
	_show_time(life, dark)
	update(life, 0.0, dark)
	return life


static func _add(item: Sprite2D, life: Dictionary, sheet: Texture2D, columns: int, rows: int, anchor: Vector2) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = sheet
	s.hframes = columns
	s.vframes = rows
	s.centered = false
	s.offset = -anchor
	s.set_meta("depth", 0.0)
	item.add_child(s)
	(life["nodes"] as Array).append(s)
	return s


static func _add_cat(item: Sprite2D, life: Dictionary) -> Sprite2D:
	return _add(item, life, MergeCustomers.SHEET, MergeCustomers.COLUMNS, MergeCustomers.VARIANTS, MergeCustomers.FRAME_ANCHOR)


static func show_all(life: Dictionary, shown: bool) -> void:
	life["shown"] = shown
	_show_time(life, bool(life["dark"]))


## Shows who is out by day, or by night.
static func _show_time(life: Dictionary, dark: bool) -> void:
	life["dark"] = dark
	var away: Array = life["day" if dark else "night"]
	for node: CanvasItem in life["nodes"]:
		node.visible = bool(life["shown"]) and not away.has(node)


static func _wear(s: Sprite2D, sheet: Texture2D, hat: int) -> void:
	MergeDesert._wear(s, sheet, hat)


static func update(life: Dictionary, delta: float, dark: bool) -> void:
	life["t"] = float(life["t"]) + delta
	var t := float(life["t"])
	if dark != bool(life["dark"]):
		_show_time(life, dark)
	for i in range(WALKERS.size()):
		MergeDesert._stroll(life["walkers"][i], WALKERS[i], t)
	var settled := BY_DAY + BY_NIGHT
	for i in range(settled.size()):
		(life["settled"][i] as Sprite2D).frame = int(settled[i][1]) * MergeCustomers.COLUMNS + int(settled[i][2][int(t * 1.2 + float(i) * 0.37) % 2])
	for i in range(DANCERS.size()):
		var s: Sprite2D = life["dancers"][i]
		s.frame = int(DANCERS[i][0]) * MergeCustomers.COLUMNS + MergeCustomers.DANCE + (int(t / 0.22) + i * 2) % 4
		s.flip_h = (int(t / 2.6) + i) % 2 == 1
	for i in range(BAND.size()):
		(life["band"][i] as Sprite2D).frame = int(BAND[i][1]) * MergeGrand.BAND_COLUMNS + int(BAND[i][0]) * 2 + int(t / 0.3 + float(i)) % 2
	for i in range(GHOSTS.size()):
		_float(life["ghosts"][i], GHOSTS[i], i, t)
	for i in range(BAT_ROUNDS.size()):
		var a := (t / 8.0 + float(BAT_ROUNDS[i][2])) * TAU
		(life["bats"][i] as Sprite2D).position = ((BAT_ROUNDS[i][0] as Vector2) + Vector2(cos(a), sin(a)) * (BAT_ROUNDS[i][1] as Vector2)).round()
		(life["bats"][i] as Sprite2D).frame = int(t * 6.0 + float(i)) % 2
	for guest: Dictionary in life["guests"]:
		_walk_round(guest, delta)


static func _float(s: Sprite2D, who: Array, i: int, t: float) -> void:
	var a := (t / GHOST_ROUND + float(who[3])) * TAU
	var wide: Vector2 = who[1]
	var at: Vector2 = (who[0] as Vector2) + Vector2(cos(a), sin(a)) * wide
	s.position = _at(at, float(who[2]) + 2.5 * sin(a * 3.0 + float(i))).round()
	s.set_meta("depth", at.x + at.y)
	s.flip_h = _at(Vector2(-sin(a) * wide.x, cos(a) * wide.y)).x < 0.0
	s.frame = (int(t / 1.7) + i) % 4 * 4 + int(t * 4.0 + float(i)) % 4


## Out at the front door in costume, a walk to one of the sights, back and in again.
static func _walk_round(guest: Dictionary, delta: float) -> void:
	var s: Sprite2D = guest["sprite"]
	var cat := int(guest["cat"])
	guest["t"] = float(guest["t"]) + delta
	var t := float(guest["t"])
	match String(guest["step"]):
		"inside":
			s.modulate.a = 0.0
			if t >= INSIDE_TIME:
				guest["step"] = "out"
				guest["hat"] = any_costume()
				guest["t"] = 0.0
		"out", "in":
			var k := clampf(t / STEP_TIME, 0.0, 1.0)
			var out: bool = guest["step"] == "out"
			step_in(s, cat * MergeCustomers.COLUMNS, NODES[STEPS], FRONT_DOOR, 1.0 - k if out else k, out, t)
			_wear(s, MergeCustomers.SHEET, int(guest["hat"]))
			if k < 1.0:
				return
			guest["t"] = 0.0
			if out:
				guest["step"] = "sights"
				guest["at"] = SIGHTS.pick_random()
				guest["way"] = way(STEPS, int(guest["at"]))
			else:
				guest["step"] = "inside"
		_:
			var steps: Array = guest["way"]
			_wear(s, MergeCustomers.SHEET, int(guest["hat"]))
			if steps.is_empty():
				guest["t"] = 0.0
				if guest["step"] == "sights":
					guest["step"] = "home"
					guest["way"] = way(int(guest["at"]), STEPS)
				else:
					guest["step"] = "in"
				return
			var to: Vector2 = (steps[0] as Vector2) - s.position
			MergeDesert._walk_frame(s, cat, to, t)
			if to.length() <= SPEED * delta:
				s.position = steps[0]
				steps.pop_front()
			else:
				s.position += to.normalized() * SPEED * delta
			s.set_meta("depth", s.position.y + 1.0)
