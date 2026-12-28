class_name MergeSummer
extends RefCounted

## What goes on at the open Summer Melon Island (see MergeGrand): lava boils in the crater, with smoke
## and light over it, cats dance by the huts, sunbathe, play volleyball with a melon, swim round in life rings
## and come ashore from a banana boat.
## At night they toast marshmallows round the bonfire. It's all for show; the visitors who pay come and go
## like at any grand building, but they swim over and land on a beach (see GATES).
##
## Every sprite is a child of the building, sorted by its meta "depth" like the rest of it. The art is in
## tools/generate_summer_assets.gd, and so are the places below: iso units from the footprint's centre, and
## the height.

const FOAM := preload("res://assets/merge/summer_3_foam.png")
const LAVA := preload("res://assets/merge/summer_lava.png")
const LAVA_LIGHT := preload("res://assets/merge/summer_lava_light.png")
const SMOKE := preload("res://assets/merge/summer_smoke.png")
const SMOKE_GLOW := preload("res://assets/merge/summer_smoke_glow.png")
const FIRE := preload("res://assets/merge/summer_fire.png")
const TORCH := preload("res://assets/merge/summer_torch.png")
const DANCERS := preload("res://assets/merge/summer_dancers.png")
const BALL := preload("res://assets/merge/summer_ball.png")

const ANCHOR := Vector2(320.0, 310.0)  # The pixel of the island's pictures that sits on its centre.
const LAVA_AT := Vector2(297.0, 120.0)
const LAVA_STEPS := 8
const LAVA_BEAT := 0.22
const CRATER := Vector2(319.0, 131.0)
const LIGHT_FOOT := Vector2(100.0, 66.0)
const LIGHT_BEAT := 0.45
const LIGHT_BY_DAY := 0.3  # How much of the lava's light is left in the sun.
const SMOKE_STEPS := 32
const SMOKE_FOOT := Vector2(40.0, 120.0)
const SMOKE_BEAT := 0.17
const SMOKE_GLOW_BY_DAY := 0.6
const FOAM_BEAT := 0.55
const FLAME_BEAT := 0.13
const BONFIRE := Vector3(42.0, 46.0, 2.0)
const FIRE_FOOT := Vector2(36.0, 54.0)
const TORCHES := [Vector2(31.0, -48.0), Vector2(59.0, -50.0), Vector2(32.0, -21.0), Vector2(59.5, -23.0)]
const TORCH_TOP := 33.0

const DANCE_SPOTS := [[Vector3(36.0, -39.0, 5.0), 0], [Vector3(45.0, -46.0, 5.0), 3], [Vector3(54.0, -38.0, 5.0), 1], [Vector3(45.0, -35.0, 5.0), 4]]
## On the towels: place, which cat, mirrored.
const LOUNGERS := [[Vector3(68.0, 28.0, 4.0), 2, false], [Vector3(65.0, 39.0, 4.0), 0, false]]
const PLAYERS := [[Vector3(46.5, 6.0, 2.0), 1, true], [Vector3(62.0, 6.0, 2.0), 2, false]]
const RALLY := 1.4  # Seconds the ball is in the air.
const BALL_HEIGHT := 22.0
## Residents round the bonfire at night: place, which cat, mirrored. Visitors take the other seats.
const TOASTERS := [[Vector3(27.5, 41.5, 6.0), 0, false], [Vector3(38.0, 31.5, 6.0), 2, true], [Vector3(57.0, 41.0, 2.0), 1, true], [Vector3(34.0, 59.5, 2.0), 4, false]]
const LOG_DEPTH := 75.0  # In front of the logs they sit on.
## They swim to and fro: from, to, which cat, seconds there and back. Only the first one stays up at night.
const SWIMMERS := [[Vector2(75.0, 58.0), Vector2(75.0, 22.0), 2, 24.0], [Vector2(8.0, 76.0), Vector2(26.0, 76.0), 0, 18.0], [Vector2(78.0, -44.0), Vector2(78.0, -10.0), 3, 26.0]]

## The banana boat brings two cats to the dock, waits while they have a look round, and takes them out again.
const BOAT_FAR := Vector3(-39.0, 79.0, 0.0)
const BERTH := Vector3(-39.0, 63.0, 0.0)
const STROLL := [Vector3(-39.0, 52.0, 6.0), Vector3(-9.0, 50.5, 6.0), Vector3(-8.0, 40.0, 5.0), Vector3(-2.0, 37.5, 5.0), Vector3(11.0, 36.5, 5.0)]
const BOAT_ROUND := 36.0
const SAIL_TIME := 4.0
const HOP_TIME := 0.4
const STROLL_TIME := 7.0
const LAND_AT := 4.4  # When the first cat hops off...
const BOARD_AT := 21.0  # ...and when it sets off back to the boat. The second one follows a second later.
const CAST_OFF := 31.0

## The paths for visitors: places (height 0 is out at sea), and which are joined.
const NODES := [
	Vector3(36.0, 70.0, 1.0), Vector3(31.0, 60.0, 2.0), Vector3(24.5, 52.0, 2.0), Vector3(24.0, 32.0, 5.0), Vector3(10.0, 36.5, 5.0),
	Vector3(-5.0, 38.0, 5.0), Vector3(-9.0, 50.0, 6.0), Vector3(-30.0, 52.0, 6.0), Vector3(-49.0, 50.0, 6.0), Vector3(-58.0, 43.0, 2.0),
	Vector3(-66.0, 38.0, 1.0), Vector3(36.0, 20.0, 5.0), Vector3(42.0, 8.0, 5.0), Vector3(50.0, -14.0, 5.0), Vector3(50.0, -25.0, 5.0),
	Vector3(52.0, 20.0, 3.0), Vector3(67.0, 13.0, 1.0), Vector3(59.0, -35.0, 5.0), Vector3(69.0, -38.0, 1.0), Vector3(79.0, -66.0, 0.0),
	Vector3(45.0, -36.0, 5.0),
]
const LINKS := [[0, 1], [1, 2], [2, 3], [3, 4], [4, 5], [5, 6], [6, 7], [7, 8], [8, 9], [9, 10], [3, 11], [11, 12], [12, 13], [13, 14], [11, 15], [15, 16], [14, 20], [20, 17], [17, 18], [18, 19]]
## Where cats swim up to the island, just outside the footprint, and the place they make for from there.
const GATES := [[Vector2(36.0, 84.0), 0], [Vector2(-84.0, 36.0), 10], [Vector2(84.0, 12.0), 16], [Vector2(84.0, -36.0), 18], [Vector2(60.0, -84.0), 19]]
## The place each of the visitors' spots (see MergeGrand.BUILDINGS) is reached from.
const DOORS := [11, 11, 2, 14, 14, 17, 20, 2, 15, 15, 1, 15, 1, 5]

static var _paths: AStar2D


static func _at(p: Vector3) -> Vector2:
	return MergeCustomers._iso(p.x, p.y, p.z)


# --- Finding the way ---------------------------------------------------------------------------

## The way in from a gate: [point from the building's centre, whether the cat swims to it] for each turn, up to
## the first beach if `seat` is -1, or else to that visitor's spot.
static func way_in(gate: int, seat: int, spot: Vector3 = Vector3.ZERO) -> Array:
	if _paths == null:
		_paths = AStar2D.new()
		for i in range(NODES.size()):
			_paths.add_point(i, Vector2(NODES[i].x, NODES[i].y))
		for link in LINKS:
			_paths.connect_points(link[0], link[1])
	var out := []
	var wet := true
	for i in _paths.get_id_path(GATES[gate][1], DOORS[maxi(seat, 0)]):
		out.append([_at(NODES[i]), wet])
		wet = NODES[i].z <= 0.0
		if seat < 0 and not wet:
			return out
	out.append([_at(spot), false])
	return out


## The same way back out, for a cat that's at the end of it.
static func way_out(gate: int, seat: int, spot: Vector3 = Vector3.ZERO) -> Array:
	var there := way_in(gate, seat, spot)
	var out := []
	for i in range(there.size() - 1, 0, -1):
		out.append([there[i - 1][0], there[i][1]])
	out.append([MergeCustomers._iso((GATES[gate][0] as Vector2).x, (GATES[gate][0] as Vector2).y), true])
	return out


# --- Life on the island ------------------------------------------------------------------------

## Puts everyone in their places. What it returns goes to update().
static func open_up(item: Sprite2D, shown: bool) -> Dictionary:
	var life := {"t": randf() * BOAT_ROUND, "nodes": [], "day": [], "night": [], "shown": shown}
	life["foam"] = _add(item, life, FOAM, 1, 4, ANCHOR, -2000.0, "ground")
	life["lava"] = _add(item, life, LAVA, LAVA_STEPS, 1, ANCHOR - LAVA_AT, -1300.0, "fire")
	life["lava_light"] = _add(item, life, LAVA_LIGHT, 3, 1, ANCHOR - CRATER + LIGHT_FOOT, -1400.0, "fire")
	var shine := CanvasItemMaterial.new()
	shine.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	(life["lava_light"] as Sprite2D).material = shine
	life["smoke"] = _add(item, life, SMOKE, 8, 4, ANCHOR - CRATER + SMOKE_FOOT, -1200.0, "smoke")
	life["smoke_glow"] = _add(item, life, SMOKE_GLOW, 8, 4, ANCHOR - CRATER + SMOKE_FOOT, -1100.0, "fire")
	life["dancers"] = DANCE_SPOTS.map(func(d: Array) -> Sprite2D: return _add_cat(item, life, DANCERS, d[0], 4))
	life["loungers"] = LOUNGERS.map(func(d: Array) -> Sprite2D: return _add_cat(item, life, MergeCustomers.FUN, d[0]))
	for s: Sprite2D in life["loungers"]:
		s.set_meta("depth", float(s.get_meta("depth")) + 9.0)  # On top of the towel.
	life["players"] = PLAYERS.map(func(d: Array) -> Sprite2D: return _add_cat(item, life, MergeCustomers.FUN, d[0]))
	life["ball"] = _add(item, life, BALL, 4, 1, Vector2(4.0, 4.0), 200.0)
	life["day"] = (life["players"] as Array) + [life["ball"]]
	life["swimmers"] = SWIMMERS.map(func(d: Array) -> Sprite2D: return _add_cat(item, life, MergeRings.worn(MergeCustomers.SHEET, int(d[2]) % MergeRings.KINDS, true), Vector3.ZERO))
	(life["day"] as Array).append_array((life["swimmers"] as Array).slice(1))
	life["boat"] = _add(item, life, MergeBoats.SHEET, MergeBoats.FRAMES, 1, MergeBoats.ANCHOR, 0.0)
	(life["boat"] as Sprite2D).flip_h = true
	life["riders"] = range(2).map(func(_i: int) -> Sprite2D: return _add_cat(item, life, MergeCustomers.ACTIONS, BERTH))
	life["fire"] = _add(item, life, FIRE, 4, 1, FIRE_FOOT, BONFIRE.x + BONFIRE.y + 0.5, "fire")
	(life["fire"] as Sprite2D).position = _at(BONFIRE)
	life["torches"] = TORCHES.map(func(at: Vector2) -> Sprite2D:
		var s := _add(item, life, TORCH, 4, 1, Vector2(6.0, 13.0), at.x + at.y + 0.5, "fire")
		s.position = _at(Vector3(at.x, at.y, TORCH_TOP))
		return s)
	life["toasters"] = TOASTERS.map(func(d: Array) -> Sprite2D:
		var s := _add_cat(item, life, MergeCustomers.MEALS, d[0])
		s.set_meta("depth", seat_depth(d[0]))
		s.flip_h = d[2]
		add_marshmallow(s)
		return s)
	life["night"] = [life["fire"]] + (life["torches"] as Array) + (life["toasters"] as Array)
	show_all(life, shown)
	update(life, 0.0, false)
	return life


## How near a cat sitting by the bonfire is: in front of its log, if it's on one.
static func seat_depth(at: Vector3) -> float:
	return maxf(at.x + at.y, LOG_DEPTH) if at.z > 5.0 else at.x + at.y


## `light`: "fire" for what shines by itself at night, "ground" for what is as dark as the ground,
## "smoke" for what is in between.
static func _add(item: Sprite2D, life: Dictionary, sheet: Texture2D, columns: int, rows: int, foot: Vector2, depth: float, light := "") -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = sheet
	s.hframes = columns
	s.vframes = rows
	s.centered = false
	s.offset = -foot
	s.set_meta("depth", depth)
	if not light.is_empty():
		s.set_meta("light", light)
	item.add_child(s)
	(life["nodes"] as Array).append(s)
	return s


static func _add_cat(item: Sprite2D, life: Dictionary, sheet: Texture2D, at: Vector3, columns := MergeCustomers.COLUMNS) -> Sprite2D:
	var s := _add(item, life, sheet, columns, MergeCustomers.VARIANTS, MergeCustomers.FRAME_ANCHOR, at.x + at.y)
	s.position = _at(at)
	return s


static func show_all(life: Dictionary, shown: bool) -> void:
	life["shown"] = shown
	_show_time(life, bool(life.get("dark", false)))


## Shows who is out by day, or by night.
static func _show_time(life: Dictionary, dark: bool) -> void:
	life["dark"] = dark
	for node: CanvasItem in life["nodes"]:
		var out: bool = not (life["day"] as Array).has(node) if dark else not (life["night"] as Array).has(node)
		node.visible = bool(life["shown"]) and out


static func update(life: Dictionary, delta: float, dark: bool) -> void:
	life["t"] = float(life["t"]) + delta
	var t := float(life["t"])
	if dark != bool(life["dark"]):
		_show_time(life, dark)
	(life["foam"] as Sprite2D).frame = int(t / FOAM_BEAT) % 4
	(life["lava"] as Sprite2D).frame = int(t / LAVA_BEAT) % LAVA_STEPS
	(life["lava_light"] as Sprite2D).frame = [0, 1, 2, 1][int(t / LIGHT_BEAT) % 4]
	(life["lava_light"] as Sprite2D).modulate.a = 1.0 if dark else LIGHT_BY_DAY
	(life["smoke"] as Sprite2D).frame = int(t / SMOKE_BEAT) % SMOKE_STEPS
	(life["smoke_glow"] as Sprite2D).frame = (life["smoke"] as Sprite2D).frame
	(life["smoke_glow"] as Sprite2D).modulate.a = 1.0 if dark else SMOKE_GLOW_BY_DAY
	for i in range(DANCE_SPOTS.size()):
		var s: Sprite2D = life["dancers"][i]
		s.frame = int(DANCE_SPOTS[i][1]) * 4 + (int(t / 0.24) + i * 2) % 4
		s.flip_h = (int(t / 3.4) + i) % 2 == 1
	for i in range(LOUNGERS.size()):
		var s: Sprite2D = life["loungers"][i]
		s.texture = MergeCustomers.PLAY if dark else MergeCustomers.FUN
		s.flip_h = LOUNGERS[i][2]
		s.frame = int(LOUNGERS[i][1]) * MergeCustomers.COLUMNS + (MergeCustomers.SLEEP_1 if dark else MergeCustomers.LOUNGE) + int(t / 0.9 + float(i) * 0.5) % 2
	_swim(life, t)
	_sail(life, t)
	if not dark:
		_play_ball(life, t)
		return
	(life["fire"] as Sprite2D).frame = int(t / FLAME_BEAT) % 4
	for i in range(TORCHES.size()):
		(life["torches"][i] as Sprite2D).frame = (int(t / FLAME_BEAT) + i) % 4
	for i in range(TOASTERS.size()):
		toast(life["toasters"][i], int(TOASTERS[i][1]), t, i * 4)


## The stick with a marshmallow that a cat by the bonfire holds.
static func add_marshmallow(s: Sprite2D) -> Sprite2D:
	var prop := Sprite2D.new()
	prop.texture = MergeCustomers.FUN_PROPS
	prop.hframes = MergeCustomers.FUN_PROP_COLUMNS
	prop.centered = false
	s.add_child(prop)
	return prop


## Poses a cat (with a marshmallow as its only child) by the bonfire, like at the Campfire.
static func toast(s: Sprite2D, variant: int, t: float, idle: int) -> void:
	var pose := MergeCustomers._marshmallow_pose(t, INF, idle)
	var prop: Sprite2D = s.get_child(0)
	s.texture = pose[0]
	s.frame = variant * MergeCustomers.COLUMNS + int(pose[1])
	prop.visible = int(pose[2]) >= 0
	if prop.visible:
		prop.frame = int(pose[2])
		prop.flip_h = s.flip_h
		prop.offset = -MergeCustomers.FRAME_ANCHOR + Vector2((pose[4] as Vector2).x * (-1.0 if s.flip_h else 1.0), (pose[4] as Vector2).y)


static func _play_ball(life: Dictionary, t: float) -> void:
	var k := fposmod(t / RALLY, 2.0)
	var ball: Sprite2D = life["ball"]
	var from: Vector3 = PLAYERS[0][0]
	var to: Vector3 = PLAYERS[1][0]
	var high := 14.0 + BALL_HEIGHT * 4.0 * fposmod(k, 1.0) * (1.0 - fposmod(k, 1.0))
	ball.position = (_at(from.lerp(to, 0.1 + 0.8 * (k if k < 1.0 else 2.0 - k))) - Vector2(0.0, high)).round()
	ball.frame = int(t / 0.12) % 4
	for i in range(2):
		var s: Sprite2D = life["players"][i]
		var hits := absf(wrapf(k - float(i), -1.0, 1.0)) < 0.22
		s.flip_h = PLAYERS[i][2]
		s.frame = int(PLAYERS[i][1]) * MergeCustomers.COLUMNS + MergeCustomers.DANCE + (2 if hits else 1)


static func _swim(life: Dictionary, t: float) -> void:
	for i in range(SWIMMERS.size()):
		var s: Sprite2D = life["swimmers"][i]
		var k := fposmod(t / float(SWIMMERS[i][3]), 1.0)
		var from: Vector2 = SWIMMERS[i][0]
		var to: Vector2 = SWIMMERS[i][1]
		var at := from.lerp(to, 2.0 * minf(k, 1.0 - k))
		var way := _at(Vector3(to.x, to.y, 0.0)) - _at(Vector3(from.x, from.y, 0.0))
		if k > 0.5:
			way = -way
		s.position = _at(Vector3(at.x, at.y, 0.0)).round()
		s.set_meta("depth", at.x + at.y)
		s.flip_h = way.x < 0.0
		s.offset.y = -MergeCustomers.FRAME_ANCHOR.y + MergeRings.SINK + (1.0 if fmod(t + float(i) * 0.3, MergeRings.BOB_TIME) < MergeRings.BOB_TIME * 0.5 else 0.0)
		s.frame = int(SWIMMERS[i][2]) * MergeCustomers.COLUMNS + (MergeCustomers.WALK_BACK if way.y < 0.0 else MergeCustomers.WALK_FRONT) + int(t * 5.0) % 4


static func _sail(life: Dictionary, t: float) -> void:
	var now := fposmod(t, BOAT_ROUND)
	var turn := int(t / BOAT_ROUND)
	var boat: Sprite2D = life["boat"]
	var leaves := now >= CAST_OFF
	var k := clampf((now - CAST_OFF) / SAIL_TIME, 0.0, 1.0) if leaves else 1.0 - clampf(now / SAIL_TIME, 0.0, 1.0)
	var at := BERTH.lerp(BOAT_FAR, k * k if leaves else k)
	var moves := k > 0.0 and k < 1.0
	boat.position = _at(at).round() + Vector2(0.0, 1.0 if fmod(t, 1.2) < 0.6 else 0.0)
	boat.frame = (0 if leaves else 2) + int(t / (0.2 if moves else 0.6)) % 2
	boat.modulate.a = clampf((1.0 - k) * 8.0, 0.0, 1.0)
	boat.set_meta("depth", at.x + at.y + 4.0)
	for i in range(2):
		_ride(life["riders"][i], (turn * 2 + i) % MergeCustomers.VARIANTS, i, now, boat, leaves, t)


## One of the cats that came by boat. `seat` 1 is the nearer one, which goes first.
static func _ride(s: Sprite2D, variant: int, seat: int, now: float, boat: Sprite2D, leaves: bool, t: float) -> void:
	var late := 0.0 if seat == 1 else 1.0
	var in_seat := boat.position + Vector2(-2.0 * MergeBoats.SEAT_AT[seat], MergeBoats.SEAT_AT[seat] - MergeBoats.SEAT_HEIGHT[seat])
	var row := variant * MergeCustomers.COLUMNS
	var quay := _at(STROLL[0])
	var off := now - LAND_AT - late
	var on := now - BOARD_AT - late - STROLL_TIME
	s.offset = -MergeCustomers.FRAME_ANCHOR
	s.modulate.a = 1.0
	s.set_meta("depth", float(boat.get_meta("depth")) + 3.0 + MergeBoats.SEAT_AT[seat])
	if off < 0.0 or on >= HOP_TIME:
		s.texture = MergeCustomers.ACTIONS
		s.frame = row + ([MergeCustomers.SITTING, MergeCustomers.TAIL_OUT, MergeCustomers.TAIL_UP, MergeCustomers.SMILE][int(t / 0.35 + late * 2.0) % 4] as int)
		s.flip_h = leaves
		s.position = in_seat
		s.modulate.a = boat.modulate.a
		return
	if off < HOP_TIME or on >= 0.0:
		var hop := off / HOP_TIME if off < HOP_TIME else 1.0 - on / HOP_TIME
		s.texture = MergeCustomers.PLAY
		s.frame = row + MergeCustomers.LEAP
		s.flip_h = on >= 0.0
		s.position = in_seat.lerp(quay, hop).round() - Vector2(0.0, roundf(sin(hop * PI) * MergeBoats.HOP_HEIGHT))
		return
	# Off to the shops, or back from there.
	var back := on + STROLL_TIME >= 0.0
	var gone := (-on if back else off - HOP_TIME) / STROLL_TIME
	var place := MergeSki._along(STROLL, gone)
	var ahead := MergeSki._along(STROLL, gone + (-0.02 if back else 0.02))
	var way := _at(ahead) - _at(place)
	s.texture = MergeCustomers.SHEET
	s.frame = row + (MergeCustomers.WALK_BACK if way.y < 0.0 else MergeCustomers.WALK_FRONT) + int(t * MergeCustomers.WALK_FPS) % 4
	s.flip_h = way.x < 0.0
	s.position = _at(place).round()
	s.modulate.a = clampf((1.0 - gone) * 12.0, 0.0, 1.0)
	s.set_meta("depth", place.x + place.y + 1.0)
