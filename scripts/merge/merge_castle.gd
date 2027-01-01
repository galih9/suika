class_name MergeCastle
extends RefCounted

## What goes on at the open Ancient Castle (see MergeGrand). Cats in helmets walk their rounds on the lane, the walls, the
## terraces and in the courtyard, and others stand guard at the bridge, the door and the portal. Blue fire burns day and night.
## Visitors go in at the gate, cross the courtyard, and step through the portal or in at the castle's door for a while;
## the rest of them sit on the lane and look on.
##
## Every sprite is a child of the building, sorted by its meta "depth" like the rest of it. The art is in
## tools/ancient_castle/, and so are the places below: iso units from the footprint's centre, and the height.

const HELMETS := preload("res://assets/merge/cat_helmets.png")
## The sheets in it, below each other for each helmet: an open one with a plume, a great helm, a wide iron hat.
const ARMOURY: Array[Texture2D] = [MergeCustomers.SHEET, MergeCustomers.ACTIONS, MergeCustomers.FUN]
const PLUME := 0
const GREAT_HELM := 1
const IRON_HAT := 2

const SPEED := MergeCustomers.WALK_SPEED * 0.7
const LOOK_ROUND := 2.4  # Seconds a guard sits at either end of its round.
## Guards on their rounds: which cat, its helmet, there and back again, and where on the way they start.
const GUARDS := [
	# The lane
	[0, PLUME, Vector3(-58.0, 76.0, 0.0), Vector3(-30.0, 76.0, 0.0), 0.1], [3, GREAT_HELM, Vector3(12.0, 76.0, 0.0), Vector3(50.0, 76.0, 0.0), 0.55],
	[4, IRON_HAT, Vector3(76.0, 52.0, 0.0), Vector3(76.0, 20.0, 0.0), 0.3], [1, PLUME, Vector3(76.0, -8.0, 0.0), Vector3(76.0, -46.0, 0.0), 0.7],
	# The walls
	[2, PLUME, Vector3(10.0, 53.4, 28.0), Vector3(40.0, 53.4, 28.0), 0.2], [4, GREAT_HELM, Vector3(53.4, 38.0, 28.0), Vector3(53.4, 4.0, 28.0), 0.65],
	[1, IRON_HAT, Vector3(53.4, -14.0, 28.0), Vector3(53.4, -46.0, 28.0), 0.15], [3, PLUME, Vector3(-50.0, 53.4, 28.0), Vector3(-32.0, 53.4, 28.0), 0.8],
	# The terraces, all the way up
	[0, GREAT_HELM, Vector3(-45.0, -15.5, 62.0), Vector3(-26.0, -15.5, 62.0), 0.4], [2, IRON_HAT, Vector3(29.0, -20.0, 62.0), Vector3(29.0, -44.0, 62.0), 0.0],
	[3, PLUME, Vector3(-38.0, -27.5, 106.0), Vector3(14.0, -27.5, 106.0), 0.35], [0, IRON_HAT, Vector3(13.0, -30.0, 106.0), Vector3(13.0, -50.0, 106.0), 0.8],
	[4, PLUME, Vector3(-24.0, -33.0, 172.0), Vector3(0.0, -33.0, 172.0), 0.6],
	# The courtyard
	[1, GREAT_HELM, Vector3(-19.0, 36.0, 14.0), Vector3(-19.0, 16.0, 14.0), 0.25], [3, IRON_HAT, Vector3(-10.0, 12.0, 14.0), Vector3(-2.0, 30.0, 14.0), 0.5],
]
## On guard: sheet, which cat, its two poses, place, helmet. The last one trains with the straw men.
const POSTS := [
	[MergeCustomers.ACTIONS, 2, [0, 1], Vector3(-19.0, 73.0, 0.0), PLUME], [MergeCustomers.ACTIONS, 1, [1, 0], Vector3(3.5, 73.0, 0.0), GREAT_HELM],
	[MergeCustomers.ACTIONS, 4, [0, 1], Vector3(-19.5, 8.5, 14.0), GREAT_HELM], [MergeCustomers.ACTIONS, 0, [1, 0], Vector3(12.5, 20.0, 14.0), PLUME],
	[MergeCustomers.ACTIONS, 2, [0, 1], Vector3(-10.0, -6.0, 74.0), GREAT_HELM], [MergeCustomers.FUN, 0, [8, 9], Vector3(-45.5, 29.0, 14.0), IRON_HAT],
]

const FIRE := preload("res://assets/merge/castle_flames.png")
const FIRE_FRAMES := 12
const FIRE_SIZES := 4
const FIRE_ANCHOR := Vector2(10.0, 33.0)
const FIRE_FPS := 10.0
## Where it burns, and its size.
const FLAMES := [
	[Vector3(36.0, -10.0, 94.2), 3], [Vector3(-18.6, 0.2, 35.8), 0], [Vector3(-1.4, 0.2, 35.8), 0], [Vector3(20.0, -7.8, 38.8), 0], [Vector3(-23.0, 2.5, 31.3), 1],
	[Vector3(3.5, 2.5, 31.3), 1], [Vector3(53.0, 53.0, 60.4), 3], [Vector3(-22.0, 57.0, 60.8), 2], [Vector3(6.0, 57.0, 60.8), 2], [Vector3(-64.0, 74.6, 17.7), 1],
	[Vector3(-45.0, 74.6, 17.7), 1], [Vector3(-27.0, 75.0, 19.5), 2], [Vector3(13.0, 75.0, 19.5), 2], [Vector3(37.0, 74.6, 17.7), 1], [Vector3(60.0, 74.6, 17.7), 1],
	[Vector3(74.6, 60.0, 17.7), 1], [Vector3(74.6, 30.0, 17.7), 1], [Vector3(74.6, 0.0, 17.7), 1], [Vector3(74.6, -30.0, 17.7), 1], [Vector3(74.6, -62.0, 17.7), 1],
]
const SWIRL := preload("res://assets/merge/castle_portal.png")
const SWIRL_FRAMES := 18
const SWIRL_FPS := 9.0
const SWIRL_AT := Vector2(11.0, -12.0)  # Its upper left corner, in pixels from the middle.
const PORTAL := Vector3(26.0, 13.0, 18.0)
## Small lights that drift out of the portal and up past the towers.
const MOTES := preload("res://assets/merge/castle_motes.png")
const MOTE_COUNT := 10
const MOTE_TIME := 6.0

# --- Visitors ---
const GATE := Vector3(-8.0, 60.0, 3.0)
## From behind the gate across the courtyard, and on into the portal or through the door.
const TO_PORTAL := [Vector3(-8.0, 46.0, 14.0), Vector3(-8.0, 27.0, 14.0), Vector3(26.0, 28.0, 14.0), Vector3(26.0, 20.0, 18.0), Vector3(26.0, 14.5, 18.0)]
const TO_DOOR := [Vector3(-8.0, 46.0, 14.0), Vector3(-10.0, 7.0, 14.0), Vector3(-10.0, 1.0, 18.0), Vector3(-10.0, -1.5, 19.0)]
## What each of the visitors' spots (see MergeGrand.BUILDINGS) is for: those on the bridge go in, the others look on.
const TOURS := {0: TO_PORTAL, 1: TO_DOOR, 2: TO_PORTAL, 3: TO_PORTAL, 4: TO_DOOR, 5: TO_PORTAL}
## A visit, as shares of the whole: in at the gate, at the end of the way in, out again, and back at the gate.
const IN_BY := 0.04
const THERE_BY := 0.40
const OUT_AT := 0.60
const BACK_BY := 0.96
const STEP := 0.03  # Fading out of or into sight at the end of the way.
const LANE := 77.3
const IN_FRONT := 6.0  # A cat at the portal is this much nearer than it, so that none of it disappears before it's in.

static var _worn := {}


static func _at(p: Vector3) -> Vector2:
	return MergeCustomers._iso(p.x, p.y, p.z)


## The turns between the way in and a visitor's spot: along the lane, for those who stay there.
static func turns(seat: int) -> Array:
	if TOURS.has(seat):
		return []
	var spot: Array = MergeGrand.BUILDINGS[MergeBoard.ANCIENT_CASTLE]["spots"][seat]
	if float(spot[0]) < LANE - 8.0:
		return [_at(Vector3(spot[0], LANE, 0.0))]
	return [_at(Vector3(LANE, LANE, 0.0)), _at(Vector3(LANE, spot[1], 0.0))]


## Shows a visitor `k` (0 to 1) of the way through its visit.
static func visit(c: Dictionary, s: Sprite2D, spot: Array, k: float, t: float) -> void:
	var cat := int(c["variant"])
	s.offset = -MergeCustomers.FRAME_ANCHOR
	var seat := int(c["seat"])
	if not TOURS.has(seat):
		# Watching the castle, smiling now and then.
		var idle := int(c["idle"]) % 100
		s.texture = MergeCustomers.ACTIONS
		s.flip_h = float(spot[0]) > float(spot[1])
		var poses: Array = MergeCustomers.IDLE_POSES[(idle + int(t / 2.0)) % MergeCustomers.IDLE_POSES.size()]
		var step := int(fmod(t, 2.0) / MergeCustomers.IDLE_STEP)
		s.frame = cat * MergeCustomers.COLUMNS + (int(poses[step]) if step < poses.size() else MergeCustomers.SMILE)
		return
	s.texture = MergeCustomers.SHEET
	var front := Vector3(spot[0], spot[1], spot[2])
	if k < IN_BY:
		_step(s, cat, front, GATE, k / IN_BY, t)
		s.modulate.a = clampf((1.0 - k / IN_BY) * 2.0, 0.0, 1.0)
	elif k >= BACK_BY:
		var out := (k - BACK_BY) / (1.0 - BACK_BY)
		_step(s, cat, GATE, front, out, t)
		s.modulate.a = clampf(out * 2.0, 0.0, 1.0)
	else:
		var gone := (k - IN_BY) / (THERE_BY - IN_BY) if k < THERE_BY else 1.0 if k < OUT_AT else 1.0 - (k - OUT_AT) / (BACK_BY - OUT_AT)
		_go(s, cat, TOURS[seat], clampf(gone, 0.0, 1.0), k >= OUT_AT, t)
		s.modulate.a = clampf((absf(k - (THERE_BY + OUT_AT) * 0.5) - (OUT_AT - THERE_BY) * 0.5) / STEP, 0.0, 1.0)


static func _step(s: Sprite2D, cat: int, from: Vector3, to: Vector3, k: float, t: float) -> void:
	var at := from.lerp(to, k)
	s.position = _at(at).round()
	s.set_meta("depth", at.x + at.y)
	MergeDesert._walk_frame(s, cat, _at(to) - _at(from), t)


## A cat `k` of the way along `way`, or on its way back.
static func _go(s: Sprite2D, cat: int, way: Array, k: float, back: bool, t: float) -> void:
	var long := 0.0
	for i in range(way.size() - 1):
		long += _at(way[i]).distance_to(_at(way[i + 1]))
	var left := k * long
	for i in range(way.size() - 1):
		var leg := _at(way[i]).distance_to(_at(way[i + 1]))
		if left <= leg or i == way.size() - 2:
			var part := minf(left / leg, 1.0)
			_step(s, cat, way[i + 1] if back else way[i], way[i] if back else way[i + 1], 1.0 - part if back else part, t)
			if way == TO_PORTAL and i >= way.size() - 3:
				s.set_meta("depth", float(s.get_meta("depth")) + IN_FRONT)
			return
		left -= leg


# --- Life at the castle ------------------------------------------------------------------------

## Puts everyone in their places. What it returns goes to update(). "solid": what the castle can hide from view.
static func open_up(item: Sprite2D, shown: bool) -> Dictionary:
	var life := {"t": randf() * 60.0, "nodes": [], "solid": [], "castle": true}
	life["guards"] = GUARDS.map(func(_g: Array) -> Sprite2D: return MergeManor._add_cat(item, life))
	life["posts"] = POSTS.map(func(p: Array) -> Sprite2D:
		var s := MergeManor._add_cat(item, life)
		_place(s, p[3])
		_wear(s, p[0], int(p[4]))
		return s)
	life["fire"] = FLAMES.map(func(f: Array) -> Sprite2D:
		var s := MergeManor._add(item, life, FIRE, FIRE_FRAMES, FIRE_SIZES, FIRE_ANCHOR)
		_place(s, f[0])
		s.set_meta("depth", float(s.get_meta("depth")) + 1.2)
		s.set_meta("light", "fire")
		return s)
	life["solid"] = (life["nodes"] as Array).duplicate()
	var swirl := MergeManor._add(item, life, SWIRL, SWIRL_FRAMES, 1, Vector2.ZERO)
	swirl.position = SWIRL_AT
	swirl.set_meta("depth", PORTAL.x + PORTAL.y)
	swirl.set_meta("light", "fire")
	life["swirl"] = swirl
	life["motes"] = range(MOTE_COUNT).map(func(_i: int) -> Sprite2D:
		var s := MergeManor._add(item, life, MOTES, 2, 1, Vector2(1.0, 1.0))
		s.set_meta("depth", MergeGrand.FRONT_DEPTH)
		s.set_meta("light", "fire")
		return s)
	show_all(life, shown)
	update(life, 0.0)
	return life


static func _place(s: Sprite2D, at: Vector3) -> void:
	s.position = _at(at).round()
	s.set_meta("depth", at.x + at.y)


## A cat in a helmet.
static func _wear(s: Sprite2D, sheet: Texture2D, helmet: int) -> void:
	s.texture = helmeted(sheet, helmet)
	s.offset = -MergeCustomers.FRAME_ANCHOR - Vector2(0.0, MergeCustomers.HAT_ROOM)


static func helmeted(sheet: Texture2D, helmet: int) -> Texture2D:
	var at := helmet * ARMOURY.size() + ARMOURY.find(sheet)
	if not _worn.has(at):
		var tall := sheet.get_height() + int(MergeCustomers.HAT_ROOM) * MergeCustomers.VARIANTS
		var tex := AtlasTexture.new()
		tex.atlas = HELMETS
		tex.region = Rect2(0.0, float(at * tall), sheet.get_width(), tall)
		_worn[at] = tex
	return _worn[at]


static func show_all(life: Dictionary, shown: bool) -> void:
	for node: CanvasItem in life["nodes"]:
		node.visible = shown


static func update(life: Dictionary, delta: float) -> void:
	life["t"] = float(life["t"]) + delta
	var t := float(life["t"])
	for i in range(GUARDS.size()):
		_patrol(life["guards"][i], GUARDS[i], t)
	for i in range(POSTS.size()):
		(life["posts"][i] as Sprite2D).frame = int(POSTS[i][1]) * MergeCustomers.COLUMNS + int(POSTS[i][2][int(t * 1.2 + float(i) * 0.37) % 2])
	for i in range(FLAMES.size()):
		(life["fire"][i] as Sprite2D).frame = int(FLAMES[i][1]) * FIRE_FRAMES + (int(t * FIRE_FPS) + i * 5) % FIRE_FRAMES
	(life["swirl"] as Sprite2D).frame = int(t * SWIRL_FPS) % SWIRL_FRAMES
	for i in range(MOTE_COUNT):
		var s: Sprite2D = life["motes"][i]
		var k := fposmod(t / MOTE_TIME + float(i) * 0.618, 1.0)
		var drift := sin(float(i) * 2.4) * 7.0 + sin(k * 6.0 + float(i)) * 2.0
		_step_mote(s, Vector3(PORTAL.x + drift, PORTAL.y + 2.0 + 5.0 * k, PORTAL.z + 6.0 + float(i % 4) * 4.0 + k * 44.0), sin(k * PI), i)


static func _step_mote(s: Sprite2D, at: Vector3, bright: float, i: int) -> void:
	s.position = _at(at).round()
	s.modulate.a = clampf(bright * 1.6, 0.0, 1.0)
	s.frame = 1 if bright > 0.75 and i % 3 == 0 else 0


## There and back again, with a stop to look round at each end.
static func _patrol(s: Sprite2D, who: Array, t: float) -> void:
	var a: Vector3 = who[2]
	var b: Vector3 = who[3]
	var leg := _at(a).distance_to(_at(b)) / SPEED + LOOK_ROUND
	var at := fposmod(t + float(who[4]) * 2.0 * leg, 2.0 * leg)
	var back := at >= leg
	if back:
		at -= leg
	var k := minf(at / (leg - LOOK_ROUND), 1.0)
	_place(s, b.lerp(a, k) if back else a.lerp(b, k))
	var heads := _at(a) - _at(b) if back else _at(b) - _at(a)
	if k < 1.0:
		_wear(s, MergeCustomers.SHEET, int(who[1]))
		MergeDesert._walk_frame(s, int(who[0]), heads, t)
	else:
		_wear(s, MergeCustomers.ACTIONS, int(who[1]))
		s.flip_h = heads.x < 0.0
		s.frame = int(who[0]) * MergeCustomers.COLUMNS + int(t * 1.5) % 2
