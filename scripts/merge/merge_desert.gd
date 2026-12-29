class_name MergeDesert
extends RefCounted

## What goes on at the open Desert Cat Empire (see MergeGrand): cats stroll along the streets and round the
## pyramids, swim in the hotel's pool and the palm pond, nap on the great cat, and go shopping. Whoever goes
## into one of its shops comes out in a head scarf, a shemagh, a fez or a pharaoh's mask (see
## MergeCustomers.HEADWEAR). The visitors who pay come and go like at any grand building, by the ways below, and
## keep what they bought on until they're home.
##
## Every sprite is a child of the building, sorted by its meta "depth" like the rest of it. The art is in
## tools/desert_empire/, and so are the places below: iso units from the footprint's centre, and the height.

const STREET := 0.0
## The paths: places on the ground, and which are joined.
const NODES := [
	# 0 the way in; to the left: 1 past the tower, 2 stalls, 3 terrace, 4 and 5 restaurant.
	Vector2(18.0, 91.0), Vector2(-9.0, 91.0), Vector2(-37.0, 90.0), Vector2(-58.0, 90.0), Vector2(-81.0, 90.0), Vector2(-91.0, 89.0),
	# To the right: 6 tea house, 7 the front corner, 8 and 9 jewels, 10 the lane, 11 carpets, 12 the pool, 13 hotel, 14 the end.
	Vector2(51.0, 91.0), Vector2(91.0, 91.0), Vector2(91.0, 51.0), Vector2(91.0, 36.0), Vector2(91.0, 23.5), Vector2(91.0, 6.5), Vector2(91.0, -30.0), Vector2(92.0, -44.0), Vector2(92.0, -88.0),
	# 15 between the gate towers, 16 and 17 either side of the great cat's paws.
	Vector2(18.0, 78.0), Vector2(0.0, 70.8), Vector2(36.0, 70.8),
	# On the right of the great cat, back to the pyramids: 18 to 22.
	Vector2(46.6, 64.0), Vector2(47.0, -30.0), Vector2(38.0, -33.4), Vector2(-4.0, -36.0), Vector2(-4.0, -92.0),
	# On its left: 23 to 27.
	Vector2(-8.3, 69.5), Vector2(-8.3, 4.0), Vector2(-14.0, -4.0), Vector2(-60.0, -4.0), Vector2(-94.0, -4.0),
	# Round the obelisk to the small pyramid: 28 to 30. 31 between the hotel and the pool, 32 the tea house's door, 33 the jewel shop's, 34 the end of the lane.
	Vector2(-22.0, 70.0), Vector2(-30.0, 61.0), Vector2(-56.0, 60.3), Vector2(66.0, -30.8), Vector2(63.0, 89.0), Vector2(77.0, 51.0), Vector2(61.0, 23.5),
]
const LINKS := [
	[0, 1], [1, 2], [2, 3], [3, 4], [4, 5], [0, 6], [6, 32], [32, 7], [7, 8], [8, 9], [9, 10], [10, 11], [11, 12], [12, 13], [13, 14], [0, 15], [15, 16], [15, 17], [17, 18], [18, 19], [19, 20], [20, 21], [21, 22],
	[16, 23], [23, 24], [24, 25], [25, 26], [26, 27], [23, 28], [28, 29], [29, 30], [25, 21], [19, 31], [31, 12], [8, 33], [10, 34],
]
## The place each of the visitors' spots (see MergeGrand.BUILDINGS) is reached from.
const FROM := [5, 5, 4, 2, 1, 6, 32, 33, 33, 9, 11, 11, 13, 13, 13, 3, 3, 3, 2, 15, 15, 15]
## The shops' doors by the spots in front of them: where a cat goes in.
const DOORS := {
	0: Vector2(-90.5, 80.0), 1: Vector2(-90.5, 80.0), 6: Vector2(56.0, 77.0), 7: Vector2(74.5, 41.0), 8: Vector2(74.5, 41.0),
	10: Vector2(80.0, 6.5), 11: Vector2(80.0, 6.5), 12: Vector2(83.0, -44.0), 13: Vector2(83.0, -44.0), 14: Vector2(83.0, -44.0),
}
const HOTEL := 12
## Spots at a counter: the cat puts on what it buys there too.
const COUNTERS: Array[int] = [2, 3, 4, 5, 9]
## A visit to a shop, as shares of the whole: going in, coming out in something new, and showing it off.
const IN_BY := 0.05
const OUT_AT := 0.62
const OUT_BY := 0.67
const BOUGHT_AT := 0.72  # At a counter.

const SPEED := MergeCustomers.WALK_SPEED
## They stroll to and fro: which cat, what it wears (-1: nothing), the way, and where on it they start.
const WALKERS := [
	[0, 2, [Vector2(-94.0, -4.0), Vector2(-30.0, -4.0)], 0.1], [2, 0, [Vector2(-60.0, -4.0), Vector2(-14.0, -4.0), Vector2(-11.0, 8.0)], 0.6],
	[4, -1, [Vector2(-8.3, 6.0), Vector2(-8.3, 58.0)], 0.3], [3, 1, [Vector2(-26.0, 62.0), Vector2(-56.0, 60.3)], 0.0],
	[1, 3, [Vector2(-4.0, -92.0), Vector2(-4.0, -36.0)], 0.45], [0, -1, [Vector2(-3.0, -40.0), Vector2(2.0, -33.5), Vector2(45.0, -33.5)], 0.2],
	[2, 3, [Vector2(47.0, -30.0), Vector2(47.0, 28.0)], 0.75], [4, 1, [Vector2(47.0, 58.0), Vector2(46.6, 8.0)], 0.1],
	[1, 0, [Vector2(-90.0, 91.0), Vector2(-32.0, 91.0)], 0.2], [2, -1, [Vector2(91.0, 86.0), Vector2(91.0, 34.0)], 0.1],
	[1, 2, [Vector2(91.0, -30.0), Vector2(92.0, -88.0)], 0.8], [3, -1, [Vector2(60.0, 94.0), Vector2(8.0, 94.0)], 0.55],
]
## Settled for the day: sheet, which cat, its two poses, place, mirrored, what it wears.
const SETTLED := [
	[MergeCustomers.PLAY, 0, [0, 1], Vector3(17.0, -6.0, 65.0), false, -1], [MergeCustomers.PLAY, 4, [0, 1], Vector3(-30.0, -14.4, 9.0), false, -1],
	[MergeCustomers.PLAY, 2, [1, 0], Vector3(-46.0, 55.6, 6.0), true, 2], [MergeCustomers.PLAY, 3, [0, 1], Vector3(46.0, -45.8, 6.0), false, -1],
	[MergeCustomers.FUN, 0, [10, 11], Vector3(81.0, -10.5, 5.0), false, -1], [MergeCustomers.FUN, 2, [10, 11], Vector3(81.0, -24.5, 5.0), false, 0],
	[MergeCustomers.ACTIONS, 4, [0, 1], Vector3(61.0, 58.0, 0.0), false, -1], [MergeCustomers.ACTIONS, 1, [0, 1], Vector3(75.0, 82.6, 0.0), true, 2],
	[MergeCustomers.ACTIONS, 2, [0, 1], Vector3(71.0, -72.0, 50.0), false, 2], [MergeCustomers.ACTIONS, 1, [1, 0], Vector3(-28.0, 26.0, 5.2), false, 1],
	[MergeCustomers.ACTIONS, 3, [0, 1], Vector3(88.0, 56.0, 0.0), false, 3],
]
## Round and round in the water: middle, how far from it, which cat, seconds for a round.
const SWIMMERS := [[Vector3(73.0, -18.0, 2.0), Vector2(4.5, 3.5), 4, 13.0], [Vector3(70.0, 69.0, 0.0), Vector2(7.0, 7.5), 3, 17.0]]
## Cats of its own that leave the hotel, go into a shop, come out in something new, take a stroll and go back.
const SHOPPERS := 5
const SHOP_DOORS: Array[int] = [0, 6, 7, 10]
const SIGHTS: Array[int] = [27, 22, 24, 30, 34, 5, 18, 14]
const INSIDE_TIME := 5.0
const STEP_TIME := 0.5  # Through a door.

static var _paths: AStar2D


static func _at(p: Vector3) -> Vector2:
	return MergeCustomers._iso(p.x, p.y, p.z)


static func _ground(p: Vector2) -> Vector2:
	return MergeCustomers._iso(p.x, p.y)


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
		out.append(_ground(NODES[i]))
	return out


## The turns between the way in and a visitor's spot.
static func turns(seat: int) -> Array:
	return Array(way(0, FROM[seat])).slice(1)


# --- Visitors ----------------------------------------------------------------------------------

## Shows a visitor at a shop, `k` (0 to 1) of the way through its visit: in at the door, out of sight, and out again in
## something new. False if its spot isn't in front of a door.
static func shop(c: Dictionary, s: Sprite2D, spot: Vector2, k: float, t: float) -> bool:
	var seat := int(c["seat"])
	if COUNTERS.has(seat) and k >= BOUGHT_AT:
		_dress(c)
	if not DOORS.has(seat):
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


## Gives a visitor something to wear, once.
static func _dress(c: Dictionary) -> void:
	if not c.has("hat"):
		c["hat"] = randi() % MergeCustomers.HATS


## A cat part of the way through a door: `k` 0 in front of it, 1 out of sight.
static func step_in(s: Sprite2D, row: int, front: Vector2, door: Vector2, k: float, out: bool, t: float) -> void:
	var at := front.lerp(door, k)
	var heads := _ground(door) - _ground(front)
	if out:
		heads = -heads
	s.position = _ground(at).round()
	s.set_meta("depth", at.x + at.y)
	s.modulate.a = clampf((1.0 - k) * 2.0, 0.0, 1.0)
	s.texture = MergeCustomers.SHEET
	s.flip_h = heads.x < 0.0
	s.frame = row + (MergeCustomers.WALK_BACK if heads.y < 0.0 else MergeCustomers.WALK_FRONT) + int(t * MergeCustomers.WALK_FPS) % 4


# --- Life in the empire ------------------------------------------------------------------------

## Puts everyone in their places. What it returns goes to update().
static func open_up(item: Sprite2D, shown: bool) -> Dictionary:
	var life := {"t": randf() * 60.0, "nodes": [], "shoppers": []}
	life["walkers"] = WALKERS.map(func(_w: Array) -> Sprite2D: return _add_cat(item, life))
	life["settled"] = SETTLED.map(func(d: Array) -> Sprite2D:
		var s := _add_cat(item, life)
		s.position = _at(d[3])
		s.flip_h = d[4]
		s.set_meta("depth", (d[3] as Vector3).x + (d[3] as Vector3).y)
		_wear(s, d[0], int(d[5]))
		return s)
	life["swimmers"] = SWIMMERS.map(func(d: Array) -> Sprite2D:
		var s := _add_cat(item, life)
		s.texture = MergeRings.worn(MergeCustomers.SHEET, int(d[2]) % MergeRings.KINDS, true)
		return s)
	for i in range(SHOPPERS):
		var shopper := {"sprite": _add_cat(item, life), "cat": i, "hat": -1, "t": 0.0}
		if i % 2 == 0:  # Some are out already.
			shopper["hat"] = i / 2 % MergeCustomers.HATS
			shopper["at"] = SIGHTS[i]
			_head_for(shopper, "home", HOTEL)
			(shopper["sprite"] as Sprite2D).position = _ground(NODES[SIGHTS[i]])
		else:
			shopper["step"] = "hotel"
			shopper["t"] = INSIDE_TIME * (0.6 - 0.2 * float(i))
			(shopper["sprite"] as Sprite2D).modulate.a = 0.0
		(life["shoppers"] as Array).append(shopper)
	show_all(life, shown)
	update(life, 0.0)
	return life


static func _add_cat(item: Sprite2D, life: Dictionary) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = MergeCustomers.SHEET
	s.hframes = MergeCustomers.COLUMNS
	s.vframes = MergeCustomers.VARIANTS
	s.centered = false
	s.offset = -MergeCustomers.FRAME_ANCHOR
	s.set_meta("depth", 0.0)
	item.add_child(s)
	(life["nodes"] as Array).append(s)
	return s


static func show_all(life: Dictionary, shown: bool) -> void:
	for node: CanvasItem in life["nodes"]:
		node.visible = shown


## Draws a cat of the empire from this sheet, with something on its head if `hat` isn't -1.
static func _wear(s: Sprite2D, sheet: Texture2D, hat: int) -> void:
	s.texture = sheet if hat < 0 else MergeCustomers.hatted(sheet, hat)
	s.offset = -MergeCustomers.FRAME_ANCHOR - Vector2(0.0, 0.0 if hat < 0 else MergeCustomers.HAT_ROOM)


static func update(life: Dictionary, delta: float) -> void:
	life["t"] = float(life["t"]) + delta
	var t := float(life["t"])
	for i in range(WALKERS.size()):
		_stroll(life["walkers"][i], WALKERS[i], t)
	for i in range(SETTLED.size()):
		(life["settled"][i] as Sprite2D).frame = int(SETTLED[i][1]) * MergeCustomers.COLUMNS + int(SETTLED[i][2][int(t * 1.2 + float(i) * 0.37) % 2])
	for i in range(SWIMMERS.size()):
		_swim(life["swimmers"][i], SWIMMERS[i], t + float(i) * 0.6)
	for shopper: Dictionary in life["shoppers"]:
		_shop_round(shopper, delta)


static func _walk_frame(s: Sprite2D, cat: int, heads: Vector2, t: float) -> void:
	s.flip_h = heads.x < 0.0
	s.frame = cat * MergeCustomers.COLUMNS + (MergeCustomers.WALK_BACK if heads.y < -0.01 else MergeCustomers.WALK_FRONT) + int(t * MergeCustomers.WALK_FPS) % 4


static func _stroll(s: Sprite2D, who: Array, t: float) -> void:
	var points: Array = who[2]
	var long := 0.0
	for i in range(points.size() - 1):
		long += _ground(points[i]).distance_to(_ground(points[i + 1]))
	var gone := fposmod(t * SPEED * 0.8 + float(who[3]) * 2.0 * long, 2.0 * long)
	var back := gone > long
	if back:
		gone = 2.0 * long - gone
	for i in range(points.size() - 1):
		var a := _ground(points[i])
		var b := _ground(points[i + 1])
		var leg := a.distance_to(b)
		if gone <= leg or i == points.size() - 2:
			s.position = a.lerp(b, minf(gone / leg, 1.0)).round()
			_wear(s, MergeCustomers.SHEET, int(who[1]))
			_walk_frame(s, int(who[0]), a - b if back else b - a, t)
			break
		gone -= leg
	s.set_meta("depth", s.position.y + 1.0)


static func _swim(s: Sprite2D, who: Array, t: float) -> void:
	var a := t * TAU / float(who[3])
	var wide: Vector2 = who[1]
	var at: Vector3 = (who[0] as Vector3) + Vector3(cos(a) * wide.x, sin(a) * wide.y, 0.0)
	s.position = _at(at).round()
	s.set_meta("depth", at.x + at.y + 2.0)
	_walk_frame(s, int(who[2]), _ground(Vector2(-sin(a) * wide.x, cos(a) * wide.y)), t * 0.6)
	s.offset.y = -MergeCustomers.FRAME_ANCHOR.y + MergeRings.SINK + (1.0 if fmod(t, MergeRings.BOB_TIME) < MergeRings.BOB_TIME * 0.5 else 0.0)


## Sends a shopper from the place it's at to one of the doors.
static func _head_for(shopper: Dictionary, step: String, door: int) -> void:
	shopper["step"] = step
	shopper["door"] = door
	shopper["way"] = way(int(shopper["at"]), FROM[door])
	(shopper["way"] as Array).append(_ground(_front(door)))


## Where a cat stands in front of a door.
static func _front(door: int) -> Vector2:
	var spot: Array = MergeGrand.BUILDINGS[MergeBoard.DESERT_EMPIRE]["spots"][door]
	return Vector2(spot[0], spot[1])


## Hotel, shop, a look at the pyramids, hotel.
static func _shop_round(shopper: Dictionary, delta: float) -> void:
	var s: Sprite2D = shopper["sprite"]
	var cat := int(shopper["cat"])
	var row := cat * MergeCustomers.COLUMNS
	shopper["t"] = float(shopper["t"]) + delta
	var t := float(shopper["t"])
	match String(shopper["step"]):
		"hotel", "inside":
			s.modulate.a = 0.0
			if t >= INSIDE_TIME:
				if shopper["step"] == "hotel":
					shopper["door"] = HOTEL
					shopper["hat"] = -1
				else:
					shopper["hat"] = randi() % MergeCustomers.HATS
				shopper["next"] = "shop" if shopper["step"] == "hotel" else "sights"
				shopper["step"] = "out"
				shopper["t"] = 0.0
		"out", "in":
			var k := clampf(t / STEP_TIME, 0.0, 1.0)
			var out: bool = shopper["step"] == "out"
			var door := int(shopper["door"])
			step_in(s, row, _front(door), DOORS[door], 1.0 - k if out else k, out, t)
			_wear(s, MergeCustomers.SHEET, int(shopper["hat"]))
			if k < 1.0:
				return
			shopper["t"] = 0.0
			if not out:
				shopper["step"] = "hotel" if door == HOTEL else "inside"
				return
			shopper["at"] = FROM[door]
			if shopper["next"] == "shop":
				_head_for(shopper, "shop", SHOP_DOORS.pick_random())
			else:
				shopper["step"] = "sights"
				shopper["at"] = SIGHTS.pick_random()
				shopper["way"] = way(FROM[door], int(shopper["at"]))
		_:
			var steps: Array = shopper["way"]
			_wear(s, MergeCustomers.SHEET, int(shopper["hat"]))
			if not steps.is_empty():
				var to: Vector2 = (steps[0] as Vector2) - s.position
				_walk_frame(s, cat, to, t)
				if to.length() <= SPEED * delta:
					s.position = steps[0]
					steps.pop_front()
				else:
					s.position += to.normalized() * SPEED * delta
				s.set_meta("depth", s.position.y + 1.0)
				return
			shopper["t"] = 0.0
			if shopper["step"] == "sights":
				_head_for(shopper, "home", HOTEL)
			else:
				shopper["step"] = "in"
