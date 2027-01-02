class_name MergeTournament
extends RefCounted

## What goes on at the open Grand Summer Tournament (see MergeGrand). By day the programme in the stadium changes: football,
## then athletics, then tug of war with trampolines. There's beach volleyball on the two courts outside. At night the stadium is
## lit for the ceremony: the winners on the podium, a parade of flags, dancers, confetti, light sticks and fireworks.
## Cats stroll about, sit in the sun, go in and out of the tent and stand at the juice stands, in hats and sunglasses by day.
## Visitors go in at the gate, into the tent or to a juice stand, and come out in a hat and sunglasses that they wear home.
##
## The crowd on the stands is two pictures with a shader (tournament_crowd.gdshader). Every other sprite is a child of the
## building, sorted by its meta "depth". The art is in tools/summer_tournament/, and so are the places below: iso units
## from the footprint's centre, and the height.

const ATHLETES := preload("res://assets/merge/tournament_athletes.png")
const GUESTS := preload("res://assets/merge/tournament_guests.png")
const DANCERS := preload("res://assets/merge/tournament_dancers.png")
const PROPS := preload("res://assets/merge/tournament_props.png")
const CAT_ANCHOR := MergeCustomers.FRAME_ANCHOR + Vector2(0.0, MergeCustomers.HAT_ROOM)
const WALK := 0  # 4 frames down the screen, 4 up, on both sheets.
# Columns of ATHLETES.
const ATHLETE_COLUMNS := 17
const PAWS_UP := 8
const STANDING := 9
const JUMPING := 10
const WAVING := 11
const PULLING := 12
const DIVING := 14
const ON_GUARD := 15
# Rows of ATHLETES: two teams of five with their keepers first, eight runners (four colours), six with a cap for the parade.
const ATHLETE_ROWS := 24
const REDS := 0
const BLUES := 5
const RUNNERS := 10
const PARADE := 18
# GUESTS: a straw hat, a cap and a sun hat on each of the five cats, all of it with sunglasses and then without.
const GUEST_COLUMNS := 19
const GUEST_ROWS := 30
const DARK_ROWS := 15
const GUEST_PAWS_UP := 13
const GUEST_STANDING := 14
const GUEST_WAVING := 16

# --- The stadium ---
const CENTRE := Vector2(-17.0, -31.0)
const STRAIGHT := Vector2(22.0, 8.0)  # Half the straight parts of the ring, and the radius of its corners.
const CORNER := 34.0
const QUARTER := 8.0 + (CORNER + 12.0) * PI / 2.0 + 22.0
const ROUND := 4.0 * QUARTER
const PROGRAMME := 18.0  # Seconds of each sport: three rounds of ACT.
const ACT := 6.0
const FOOTBALL := 0
const ATHLETICS := 1
const GAMES := 2
const CEREMONY := 3
## What is different in there from the picture of the building (football), and where its upper left corner goes.
const FIELDS := {
	ATHLETICS: [preload("res://assets/merge/tournament_athletics.png"), Vector2(-91.0, -217.0)],
	GAMES: [preload("res://assets/merge/tournament_games.png"), Vector2(-91.0, -219.0)],
}
const DEPTHS: Array[Texture2D] = [
	preload("res://assets/merge/tournament_3_depth.png"), preload("res://assets/merge/tournament_athletics_depth.png"),
	preload("res://assets/merge/tournament_games_depth.png"), preload("res://assets/merge/tournament_ceremony_depth.png"),
]
const CROWD_SHADER := preload("res://shaders/tournament_crowd.gdshader")
## The stands on the far side and on the near one: picture, its blocks, upper left corner, depth.
const CROWDS := [
	[preload("res://assets/merge/tournament_crowd_back.png"), preload("res://assets/merge/tournament_bays_back.png"), Vector2(-194.0, -213.0), -900.0],
	[preload("res://assets/merge/tournament_crowd_front.png"), preload("res://assets/merge/tournament_bays_front.png"), Vector2(-190.0, -106.0), 31.0],
]
const CALM := 0.05  # Cheering now and then.

# --- Football ---
const RED_PLACES: Array[Vector2] = [Vector2(-34, 0), Vector2(-18, -12), Vector2(-16, 13), Vector2(3, -8), Vector2(8, 12)]
const BLUE_PLACES: Array[Vector2] = [Vector2(34, 0), Vector2(20, 12), Vector2(19, -11), Vector2(-5, 8), Vector2(-6, -13)]
## The reds play the ball round and score: when, who has it, where.
const PASSES := [[0.0, 3, Vector2(0, 0)], [0.9, 1, Vector2(-13, -13)], [1.8, 4, Vector2(6, 15)], [2.7, 3, Vector2(17, -9)], [3.6, 4, Vector2(25, 9)], [4.25, -1, Vector2(38, -1)]]
const LOFT: Array[float] = [5.0, 5.0, 18.0, 5.0, 8.0]  # How high each pass goes.
const GOAL_AT := 4.25
const STEPS := 12.0  # A second, of the match that is worked out once (see _match).

# --- Athletics and games ---
const LANES := 2.75
const HURDLE_GAP := 16.0
const HIGH_JUMP := Vector2(-23.0, -39.0)
const LONG_JUMP := Vector2(-17.0, -16.0)
const LIFTERS := Vector2(1.0, -43.0)
const TRAMPOLINES: Array[Vector2] = [Vector2(-41.0, -44.0), Vector2(-17.0, -46.0), Vector2(7.0, -44.0)]
const ROPE := Rect2(64.0, 10.0, 120.0, 66.0)
const BAR := Rect2(80.0, 0.0, 25.0, 5.0)
const BALL := Rect2(64.0, 0.0, 6.0, 6.0)
const BEACH_BALL := Rect2(72.0, 0.0, 6.0, 6.0)
const BALL_SHADOW := Rect2(112.0, 1.0, 7.0, 4.0)

# --- Outside ---
## The volleyball courts: middle, whether the net runs along v, the four players' rows in GUESTS.
const COURTS := [[Vector2(-66.0, 70.0), true, [0, 7, 6, 4]], [Vector2(82.0, -62.0), false, [3, 6, 7, 0]]]
const BEAT := 0.9  # From one cat to the next.
## Watching, resting, drinking: row in GUESTS (without the night), its two columns, place, mirrored.
const LOOKERS := [
	# The steps and the sand by the first court
	[0, [14, 16], Vector3(-80.0, 41.0, 10.0), false], [8, [14, 13], Vector3(-74.5, 43.4, 5.0), false], [12, [16, 14], Vector3(-70.0, 41.0, 10.0), false], [1, [14, 16], Vector3(-63.0, 43.4, 5.0), false],
	[9, [13, 15], Vector3(-57.5, 41.0, 10.0), false], [10, [16, 14], Vector3(-52.0, 43.4, 5.0), false], [2, [14, 16], Vector3(-47.5, 41.0, 10.0), false],
	[3, [17, 18], Vector3(-83.0, 57.6, 0.8), false], [14, [17, 18], Vector3(-88.0, 88.6, 0.8), true], [6, [10, 11], Vector3(-63.0, 89.0, 0.0), false], [2, [11, 10], Vector3(-73.0, 90.0, 0.0), false], [10, [10, 11], Vector3(-40.0, 68.0, 0.0), false],
	# The second court
	[1, [17, 18], Vector3(75.5, -80.4, 0.8), false], [10, [17, 18], Vector3(91.0, -86.0, 0.8), true], [8, [10, 11], Vector3(94.0, -62.0, 0.0), false], [9, [11, 10], Vector3(94.0, -54.0, 0.0), false], [12, [10, 11], Vector3(93.6, -72.0, 0.0), false], [0, [11, 10], Vector3(69.0, -48.0, 0.0), false],
	# The umpires on their high chairs
	[7, [14, 16], Vector3(69.5, -62.0, 17.0), false], [5, [14, 16], Vector3(-66.0, 49.8, 17.0), false],
	# By the juice stands and the beach huts
	[1, [12, 10], Vector3(51.5, 82.4, 0.0), false], [14, [10, 12], Vector3(60.0, 81.0, 0.0), true], [2, [10, 11], Vector3(67.6, 84.0, 0.0), false], [8, [11, 10], Vector3(77.0, 82.0, 0.0), true], [5, [10, 11], Vector3(83.5, -11.4, 0.0), false], [13, [10, 11], Vector3(85.0, 11.0, 0.0), false],
]
const NO_SHADES_EVERY := 5  # One in so many takes them off.
## They stroll to and fro: row in GUESTS, the way, where on it they start.
const WALKERS := [
	[0, [Vector2(-94, 97), Vector2(-14, 97)], 0.1], [8, [Vector2(-20, 92), Vector2(-17, 50)], 0.55], [12, [Vector2(-12, 46), Vector2(-14, 90)], 0.15], [4, [Vector2(22, 92), Vector2(44, 86), Vector2(62, 92), Vector2(92, 92)], 0.3],
	[6, [Vector2(91, 88), Vector2(91, 30)], 0.7], [10, [Vector2(88, 24), Vector2(89, -26)], 0.2], [3, [Vector2(94, -32), Vector2(88, 16)], 0.8], [7, [Vector2(62, 97), Vector2(94, 96.5)], 0.05],
	[1, [Vector2(-30, 46), Vector2(-31, 92)], 0.4], [14, [Vector2(48, 53), Vector2(90, 53)], 0.6], [5, [Vector2(64, 20), Vector2(64, -24)], 0.35], [2, [Vector2(-26, 90), Vector2(-22, 52)], 0.75],
]
## In and out of the tent, one after the other: row in GUESTS, how far to the side it turns.
const TENT_DOOR := Vector2(26.0, 76.0)
const TENT_CATS := [[1, -9.0], [9, 10.0], [12, -4.0], [0, 5.0], [8, 14.0]]
const TENT_TIME := 15.0

# --- The night ---
const PODIUM := [[RUNNERS + 2, Vector3(-17.0, -41.0, 18.5)], [REDS + 1, Vector3(-24.6, -41.0, 12.5)], [BLUES + 1, Vector3(-9.4, -41.0, 9.5)]]
const MEDALS := Rect2(128.0, 0.0, 4.0, 3.0)
const FLAG := Vector2(16.0, 26.0)
const FLAG_COLOURS := 6
const MARCHERS := 12
const RING_OF := 12  # Dancers round the podium.
const GUARDS := 4
const DANCE_FLOOR := Vector2(-17.0, -28.0)
const FIRE := preload("res://assets/merge/tournament_fire.png")
const FIRE_FRAMES := 12
const TORCH := Vector3(-84.0, -84.0, 120.0)
const BEAMS := preload("res://assets/merge/tournament_beams.png")
const BEAMS_AT := Vector2(-268.0, -228.0)
const FIREWORKS := preload("res://assets/merge/tournament_fireworks.png")
const BURST_FRAMES := 10
const BURST_KINDS := 5
const BURST_STEP := 0.16  # Seconds a frame.
const ROCKET := 0.7  # Seconds it climbs,
const CLIMB := 150.0  # and how far.
const ROCKETS := 6
const ROCKET_EVERY := 4.6  # For each of them.
const SPARKLE_EVERY := 0.08  # Seconds between two drawings of what sparkles.
const CONFETTI := 70
const CONFETTI_COLOURS: Array[Color] = [Color("#FF7C6B"), Color("#B5F2EC"), Color("#FFD54A"), Color.WHITE, Color("#FF8FC0")]
const STICK_COLOURS: Array[Color] = [Color("#FFB09A"), Color("#FFD54A"), Color("#5FD6D3")]
## Light sticks on the stands: x, y from the middle, and the colour.
const STICKS: Array[int] = [
	81, 4, 2, 53, 7, 2, -31, -18, 1, -111, -59, 0, -62, -149, 1, 0, -162, 1, 62, -149, 2, 121, -118, 1, 182, -73, 2, 185, -60, 2,
	184, -53, 2, 170, -34, 2, 153, -23, 2, -138, -90, 2, -131, -115, 0, -108, -138, 1, -73, -158, 2, -36, -169, 1, -22, -172, 0, 97, -145, 2,
	109, -138, 0, 133, -125, 1, 145, -118, 2, 167, -104, 1, 86, 8, 0, 6, 4, 0, -19, -5, 1, -79, -35, 0, -125, -59, 0, -136, -127, 2,
	-85, -165, 0, -73, -171, 0, -47, -179, 1, 2, -185, 2, 85, -164, 1, 194, -91, 1, 191, -41, 2, -155, -95, 1, -155, -106, 2, -120, -158, 0,
	-72, -184, 2, -43, -192, 1, 44, -192, 0, 204, -91, 2, 210, -62, 1, 108, 8, 2, 50, 14, 0, 15, 11, 1, -1, 7, 2, -127, -51, 1,
	-160, -83, 2, -97, -186, 1, -54, -202, 1, 97, -186, 0, 157, -153, 1, 181, -136, 2, 215, -91, 2, 177, -20, 0, -172, -100, 1, 221, -102, 0,
	227, -76, 0, -42, -1, 1, -171, -76, 2, 234, -63, 2, 223, -43, 0, 189, -19, 0,
]

# --- Visitors ---
## The spots (see MergeGrand.BUILDINGS) in front of a door, and the door.
const GATE := Vector2(-17.0, 38.0)
const DOORS := {0: GATE, 1: GATE, 2: GATE, 3: GATE, 4: GATE, 5: GATE, 6: TENT_DOOR, 7: TENT_DOOR}
const COUNTERS: Array[int] = [8, 9, 10]
const TO_TENT: Array[Vector2] = [Vector2(-17.0, 84.0), Vector2(4.0, 84.0)]
const TO_JUICE: Array[Vector2] = [Vector2(-17.0, 84.0), Vector2(30.0, 85.5), Vector2(46.0, 86.0), Vector2(47.0, 73.0)]
## As in MergeDesert: shares of the visit.
const IN_BY := 0.05
const OUT_AT := 0.72
const OUT_BY := 0.77
const BOUGHT_AT := 0.72

static var _played: Array = []  # The football match: for each step, where the ten cats and the ball are.


static func _at(p: Vector3) -> Vector2:
	return MergeCustomers._iso(p.x, p.y, p.z)


static func _ground(p: Vector2) -> Vector2:
	return MergeCustomers._iso(p.x, p.y)


# --- Visitors ----------------------------------------------------------------------------------

## The turns between the way in and a visitor's spot.
static func turns(seat: int) -> Array:
	if seat < 6:
		return []
	if COUNTERS.has(seat):
		return TO_JUICE.map(_ground)
	if DOORS.has(seat):
		return TO_TENT.map(_ground)
	var spot: Array = MergeGrand.BUILDINGS[MergeBoard.SUMMER_TOURNAMENT]["spots"][seat]
	return [_ground(Vector2(-17.0, spot[1]))]


## Shows a visitor `k` (0 to 1) of the way through its visit: in at the door, out of sight, and out again in a hat and
## sunglasses. At a juice stand it gets them with its juice. False if it isn't in front of a door.
static func visit(c: Dictionary, s: Sprite2D, spot: Vector2, k: float, t: float) -> bool:
	var seat := int(c["seat"])
	if COUNTERS.has(seat) and k >= BOUGHT_AT:
		_dress(c)
	if not DOORS.has(seat):
		return false
	var inside := 1.0
	if k < IN_BY:
		inside = k / IN_BY
	elif k >= OUT_AT:
		inside = maxf(1.0 - (k - OUT_AT) / (OUT_BY - OUT_AT), 0.0)
		_dress(c)
	var row := int(c["variant"]) * MergeCustomers.COLUMNS
	s.offset = -MergeCustomers.FRAME_ANCHOR
	MergeDesert.step_in(s, row, spot, DOORS[seat], inside, k >= OUT_AT, t)
	if k >= OUT_BY:
		s.texture = MergeCustomers.ACTIONS
		s.frame = row + ([MergeCustomers.SMILE, MergeCustomers.SMILE, MergeCustomers.TAIL_OUT, MergeCustomers.TAIL_UP, MergeCustomers.SITTING] as Array)[int(t / 0.4) % 5]
	return true


static func _dress(c: Dictionary) -> void:
	if int(c.get("hat", -1)) < MergeCustomers.SUMMER_HAT:
		c["hat"] = MergeCustomers.SUMMER_HAT + randi() % MergeCustomers.SUMMER_HATS


# --- Life at the tournament --------------------------------------------------------------------

## Puts everyone in their places. What it returns goes to update(). "moving": what the building can hide from view.
static func open_up(item: Sprite2D, shown: bool, dark: bool) -> Dictionary:
	var life := {"t": randf() * 60.0, "nodes": [], "moving": [], "tournament": true, "item": item, "dark": dark, "show": -1}
	life["field"] = MergeManor._add(item, life, FIELDS[ATHLETICS][0], 1, 1, Vector2.ZERO)
	(life["field"] as Sprite2D).set_meta("depth", -MergeGrand.FRONT_DEPTH)
	life["crowds"] = CROWDS.map(func(d: Array) -> Sprite2D:
		var s := MergeManor._add(item, life, d[0], 1, 4, Vector2.ZERO)
		s.position = d[2]
		s.set_meta("depth", d[3])
		var m := ShaderMaterial.new()
		m.shader = CROWD_SHADER
		m.set_shader_parameter("bays", d[1])
		s.material = m
		return s)
	life["cast"] = _some(item, life, 25, ATHLETES, ATHLETE_COLUMNS, ATHLETE_ROWS, CAT_ANCHOR)
	life["dancers"] = _some(item, life, RING_OF, DANCERS, 4, MergeCustomers.VARIANTS, CAT_ANCHOR)
	life["flags"] = _some(item, life, MARCHERS, _prop(Rect2(0.0, 0.0, FLAG.x * 4.0, FLAG.y * FLAG_COLOURS)), 4, FLAG_COLOURS, Vector2(4.0, 32.0))
	life["volley"] = _some(item, life, COURTS.size() * 4, GUESTS, GUEST_COLUMNS, GUEST_ROWS, CAT_ANCHOR)
	life["walkers"] = _some(item, life, WALKERS.size(), GUESTS, GUEST_COLUMNS, GUEST_ROWS, CAT_ANCHOR)
	life["tent"] = _some(item, life, TENT_CATS.size(), GUESTS, GUEST_COLUMNS, GUEST_ROWS, CAT_ANCHOR)
	life["lookers"] = LOOKERS.map(func(d: Array) -> Sprite2D:
		var s := MergeManor._add(item, life, GUESTS, GUEST_COLUMNS, GUEST_ROWS, CAT_ANCHOR)
		_place(s, d[2])
		s.flip_h = d[3]
		return s)
	life["balls"] = _some(item, life, 1, _prop(BALL), 1, 1, Vector2(3.0, 5.0))
	life["beach_balls"] = _some(item, life, COURTS.size(), _prop(BEACH_BALL), 1, 1, Vector2(3.0, 3.0))
	life["shadows"] = _some(item, life, COURTS.size(), _prop(BALL_SHADOW), 1, 1, Vector2(3.0, 2.0))
	life["bars"] = _some(item, life, 2, _prop(BAR), 1, 1, Vector2(12.0, 8.0))
	life["rope"] = _some(item, life, 1, _prop(ROPE), 1, 1, Vector2(60.0, 31.0))
	life["medals"] = range(PODIUM.size()).map(func(i: int) -> Sprite2D: return _some(item, life, 1, _prop(Rect2(MEDALS.position + Vector2(4.0 * i, 0.0), Vector2(3.0, 3.0))), 1, 1, Vector2(2.0, 8.0))[0])
	var fire := MergeManor._add(item, life, FIRE, FIRE_FRAMES, 1, Vector2(12.0, 41.0))
	_place(fire, TORCH)
	fire.set_meta("light", "fire")
	life["fire"] = fire
	var beams := MergeManor._add(item, life, BEAMS, 1, 1, Vector2.ZERO)
	beams.position = BEAMS_AT
	beams.set_meta("depth", MergeGrand.FRONT_DEPTH)
	beams.set_meta("light", "fire")
	life["beams"] = beams
	life["bursts"] = range(ROCKETS).map(func(_i: int) -> Sprite2D:
		var s := MergeManor._add(item, life, FIREWORKS, BURST_FRAMES, BURST_KINDS, Vector2(64.0, 60.0))
		s.set_meta("depth", MergeGrand.FRONT_DEPTH + 1.0)
		s.set_meta("light", "fire")
		return s)
	var sparkle := Node2D.new()
	sparkle.set_meta("depth", MergeGrand.FRONT_DEPTH + 2.0)
	sparkle.set_meta("light", "fire")
	sparkle.draw.connect(_draw_sparkle.bind(sparkle, life))
	item.add_child(sparkle)
	(life["nodes"] as Array).append(sparkle)
	life["sparkle"] = sparkle
	life["sparkle_in"] = 0.0
	show_all(life, shown)
	if shown:
		update(life, 0.0, dark)
	return life


static func _some(item: Sprite2D, life: Dictionary, count: int, sheet: Texture2D, columns: int, rows: int, anchor: Vector2) -> Array:
	var out := []
	for i in range(count):
		out.append(MergeManor._add(item, life, sheet, columns, rows, anchor))
	(life["moving"] as Array).append_array(out)
	return out


static func _prop(region: Rect2) -> AtlasTexture:
	var tex := AtlasTexture.new()
	tex.atlas = PROPS
	tex.region = region
	return tex


static func _place(s: Sprite2D, at: Vector3) -> void:
	s.position = _at(at).round()
	s.set_meta("depth", at.x + at.y)


static func show_all(life: Dictionary, shown: bool) -> void:
	for node: CanvasItem in life["nodes"]:
		node.visible = shown
	life["show"] = -1  # update() hides again who isn't on.


## What is on at time `t`.
static func show_at(t: float, dark: bool) -> int:
	return CEREMONY if dark else int(t / PROGRAMME) % 3


static func update(life: Dictionary, delta: float, dark: bool) -> void:
	life["t"] = float(life["t"]) + delta
	var t := float(life["t"])
	var show := show_at(t, dark)
	if show != int(life["show"]):
		_set_stage(life, show, dark)
	var cheer := CALM
	match show:
		FOOTBALL: cheer = _play_football(life, fmod(t, ACT))
		ATHLETICS: _athletics(life, t)
		GAMES: _games(life, t)
		CEREMONY: _ceremony(life, t, delta)
	for s: Sprite2D in life["crowds"]:
		s.set_instance_shader_parameter("time", fmod(t, 3600.0))
		s.set_instance_shader_parameter("wave", fmod(t * (0.25 if dark else 0.2), 3600.0))
		s.set_instance_shader_parameter("cheer", cheer)
	if not dark:
		for i in range(COURTS.size()):
			_volley(life, i, t + float(i) * 0.4)
	for i in range(WALKERS.size()):
		_stroll(life["walkers"][i], WALKERS[i], t, dark)
	for i in range(TENT_CATS.size()):
		_in_and_out(life["tent"][i], TENT_CATS[i], t / TENT_TIME + float(i) / TENT_CATS.size(), t, dark)
	for i in range(LOOKERS.size()):
		var d: Array = LOOKERS[i]
		(life["lookers"][i] as Sprite2D).frame = _guest(d[0], dark or i % NO_SHADES_EVERY == NO_SHADES_EVERY - 1) + int(d[1][int(t * 1.4 + float(i) * 0.37) % 2])
	(life["fire"] as Sprite2D).frame = int(t * 12.0) % FIRE_FRAMES


## Gets everything out for what comes next, and puts the rest away.
static func _set_stage(life: Dictionary, show: int, dark: bool) -> void:
	life["show"] = show
	life["dark"] = dark
	(life["item"] as Sprite2D).set_meta("depth_map", DEPTHS[show])
	var field: Sprite2D = life["field"]
	field.visible = FIELDS.has(show)
	if field.visible:
		field.texture = FIELDS[show][0]
		field.position = FIELDS[show][1]
	var on := {
		"cast": [10, 14, 21, PODIUM.size() + MARCHERS + GUARDS][show], "balls": int(show == FOOTBALL), "bars": 2 * int(show == ATHLETICS), "rope": int(show == GAMES),
		"dancers": RING_OF * int(dark), "flags": MARCHERS * int(dark), "medals": PODIUM.size() * int(dark), "bursts": ROCKETS * int(dark),
		"volley": COURTS.size() * 4 * int(not dark), "beach_balls": COURTS.size() * int(not dark), "shadows": COURTS.size() * int(not dark),
	}
	for group: String in on:
		for i in range((life[group] as Array).size()):
			(life[group][i] as CanvasItem).visible = i < int(on[group])
	(life["beams"] as CanvasItem).visible = dark
	(life["sparkle"] as CanvasItem).visible = dark
	life["sparkle_in"] = 0.0


# --- Cats --------------------------------------------------------------------------------------

static func _guest(row: int, no_shades: bool) -> int:
	return (row + (DARK_ROWS if no_shades else 0)) * GUEST_COLUMNS


## An athlete in one pose, `up` pixels over its place.
static func _pose(s: Sprite2D, row: int, column: int, at: Vector3, up: float = 0.0, flip: bool = false) -> void:
	s.position = (_at(at) - Vector2(0.0, up)).round()
	s.set_meta("depth", at.x + at.y)
	s.flip_h = flip
	s.flip_v = false
	s.frame = row * ATHLETE_COLUMNS + column


## Walking or running: `way` is where it heads, in iso units.
static func _run(s: Sprite2D, first: int, at: Vector2, way: Vector2, t: float, fast: float, up: float = 0.0) -> void:
	s.position = (_ground(at) - Vector2(0.0, up)).round()
	s.set_meta("depth", at.x + at.y)
	s.flip_h = way.x < way.y
	s.frame = first + (4 if way.x + way.y < -0.01 else 0) + (1 if up > 3.0 else int(t * fast) % 4)


## The place `s` along the ring round the field, and `out` from the edge of the track.
static func ring(s: float, out: float) -> Vector2:
	s = fposmod(s, ROUND)
	var k := int(s / QUARTER)
	var q := s - float(k) * QUARTER
	if k % 2 == 1:
		q = QUARTER - q
	var p: Vector2
	if q <= STRAIGHT.y:
		p = Vector2(STRAIGHT.x + CORNER + out, q)
	elif q >= QUARTER - STRAIGHT.x:
		p = Vector2(QUARTER - q, STRAIGHT.y + CORNER + out)
	else:
		p = STRAIGHT + Vector2.from_angle((q - STRAIGHT.y) / (CORNER + 12.0)) * (CORNER + out)
	return CENTRE + p * Vector2(1.0 if k == 0 or k == 3 else -1.0, 1.0 if k < 2 else -1.0)


# --- Football ----------------------------------------------------------------------------------

static func _ball_at(t: float) -> Vector3:
	for i in range(PASSES.size() - 1):
		var next: float = PASSES[i + 1][0]
		if t < next:
			var k := (maxf(t, 0.0) - float(PASSES[i][0])) / (next - float(PASSES[i][0]))
			var at := (PASSES[i][2] as Vector2).lerp(PASSES[i + 1][2], k)
			return Vector3(at.x, at.y, LOFT[i] * 4.0 * k * (1.0 - k))
	return Vector3(38.0, -1.0, 0.0)


## Where one of them is: near its place, drawn to the ball, and on it when it's passed to.
static func _player_at(team: int, i: int, t: float) -> Vector2:
	var home: Vector2 = (RED_PLACES if team == 0 else BLUE_PLACES)[i]
	var ball := Vector2.ZERO
	for e: float in [-0.4, -0.2, 0.0, 0.2]:
		var b := _ball_at(clampf(t + e, 0.0, 4.2))
		ball += Vector2(b.x, b.y) * 0.25
	if i == 0:
		return home + Vector2(0.0, clampf(ball.y * 0.3, -4.0, 4.0) + (6.0 * clampf((t - 3.9) * 3.0, 0.0, 1.0) if team == 1 else 0.0))
	var at := home + Vector2(0.35 * ball.x + 1.5 * sin(t * 2.0 + float(i * 2 + team)), 0.2 * (ball.y - home.y) + 1.5 * cos(t * 1.7 + float(i * 3)))
	if team == 0:
		for p: Array in PASSES:
			if int(p[1]) == i:
				var k := smoothstep(0.0, 1.0, maxf(0.0, 1.0 - absf(t - float(p[0])) / 0.8))
				at = at.lerp((p[2] as Vector2) - Vector2(1.5, 0.0), k)
	return at


## The match is always the same one, so it's worked out once.
static func _match() -> Array:
	if _played.is_empty():
		for step in range(int(ACT * STEPS) + 2):
			var spots := PackedVector2Array()
			for who in range(10):
				spots.append(CENTRE + _player_at(who / 5, who % 5, minf(float(step) / STEPS, 5.9)))
			_played.append(spots)
	return _played


## Returns how much of the crowd is on its feet.
static func _play_football(life: Dictionary, t: float) -> float:
	var game := _match()
	var step := int(t * STEPS)
	var part := t * STEPS - float(step)
	for who in range(10):
		var s: Sprite2D = life["cast"][who]
		var a: Vector2 = game[step][who]
		var b: Vector2 = game[step + 1][who]
		var at := a.lerp(b, part)
		if who < 5 and t > GOAL_AT + 0.05:
			var joy := 6.0 * absf(sin((t + float(who) * 0.13) * 7.0))
			_pose(s, who, PAWS_UP if joy < 3.0 else JUMPING, Vector3(at.x, at.y, 0.0), joy)
		elif who == BLUES and t > 4.0 and t < 4.5:
			_pose(s, who, JUMPING, Vector3(at.x, at.y, 0.0), 5.0 * sin(PI * (t - 4.0) / 0.5))
		elif a.distance_to(b) * STEPS < 1.5:
			_pose(s, who, STANDING if int(t * 2.5 + float(who)) % 2 == 0 else WAVING, Vector3(at.x, at.y, 0.0))
		else:
			_run(s, who * ATHLETE_COLUMNS, at, b - a, t, 12.0)
	var ball := _ball_at(t)
	var s: Sprite2D = life["balls"][0]
	s.position = (_ground(CENTRE + Vector2(ball.x, ball.y)) - Vector2(0.0, ball.z)).round()
	s.set_meta("depth", CENTRE.x + CENTRE.y + ball.x + ball.y + 0.5)
	return 1.0 if t > GOAL_AT else CALM


# --- Athletics, and games ----------------------------------------------------------------------

static func _runners(life: Dictionary, from: int, t: float, hurdles: bool) -> void:
	for i in range(8):
		var along := _along(i, t)
		var out := -1.4 - LANES * float(i % 4)
		var up := 0.0
		if hurdles:  # Three in a row on both long sides.
			var gap := absf(fposmod(along - QUARTER + QUARTER, 2.0 * QUARTER) - QUARTER)
			for h in range(-1, 2):
				up = maxf(up, 10.0 * (1.0 - pow((gap * 1.0 if h == 0 else absf(gap - HURDLE_GAP)) / 6.5, 2.0)))
		var at := ring(along, out)
		_run(life["cast"][from + i], (RUNNERS + i) * ATHLETE_COLUMNS, at, ring(_along(i, t + 0.1), out) - at, t, 15.0, up)


static func _along(i: int, t: float) -> float:
	return (t / ACT * 0.75 + float(i) * 0.021 + float(i / 4) * 0.5) * ROUND + 3.0 * sin(TAU * t / ACT * float(1 + i % 2) + float(i))


static func _athletics(life: Dictionary, t: float) -> void:
	_runners(life, 0, t, true)
	for i in range(2):  # The high jump: a run, over the bar, and up on the mat.
		var s: Sprite2D = life["cast"][8 + i]
		var row := RUNNERS + 1 - i
		var q := fmod(t + float(i) * 3.0, ACT)
		var mat := HIGH_JUMP + Vector2(-7.0, -5.0)
		if q < 1.5:
			_run(s, row * ATHLETE_COLUMNS, HIGH_JUMP + Vector2(-7.0 - 14.0 * (1.0 - q / 1.5), 5.0 + 16.0 * (1.0 - q / 1.5)), Vector2(14.0, -16.0), t, 14.0)
		elif q < 2.3:
			var k := (q - 1.5) / 0.8
			_pose(s, row, DIVING, Vector3(mat.x, HIGH_JUMP.y + 5.0 - 10.0 * k, 5.0 * k), 15.3 * 4.0 * k * (1.0 - k))
		else:
			_pose(s, row, PAWS_UP if int(q * 6.0) % 2 == 0 else WAVING, Vector3(mat.x, mat.y, 5.0), 3.0 * absf(sin(q * 9.0)) if q < 4.6 else 0.0)
	for i in range(2):  # The long jump, into the sand.
		var s: Sprite2D = life["cast"][10 + i]
		var row := RUNNERS + 2 + i
		var q := fmod(t + float(i) * 3.0 + 1.2, ACT)
		if q < 1.7:
			_run(s, row * ATHLETE_COLUMNS, LONG_JUMP + Vector2(-32.0 + 36.0 * q / 1.7, 0.0), Vector2.RIGHT, t, 15.0)
		elif q < 2.5:
			var k := (q - 1.7) / 0.8
			_pose(s, row, DIVING, Vector3(LONG_JUMP.x + 4.0 + 14.0 * k, LONG_JUMP.y, 0.0), 13.0 * 4.0 * k * (1.0 - k), false)
		else:
			_pose(s, row, STANDING if int(q * 3.0) % 2 == 0 else WAVING, Vector3(LONG_JUMP.x + 18.0, LONG_JUMP.y, 0.0))
	for i in range(2):  # Lifting: the bar goes up onto the head.
		var q := fmod(t * 1.1 + float(i) * 1.7, 3.0)
		var up := clampf((q - 0.6) / 0.35, 0.0, 1.0) if q < 2.3 else 0.0
		var at := Vector3(LIFTERS.x - 5.0 + 10.0 * float(i), LIFTERS.y, 2.5)
		_pose(life["cast"][12 + i], [BLUES + 2, REDS + 3][i], PAWS_UP if up > 0.5 else STANDING, at)
		var bar: Sprite2D = life["bars"][i]
		bar.position = (_at(at) - Vector2(0.0, 8.0 * up)).round()
		bar.set_meta("depth", at.x + at.y + 0.3)


static func _games(life: Dictionary, t: float) -> void:
	_runners(life, 0, t, false)
	var sway := 3.2 * sin(TAU * t / 3.0) + 1.1 * sin(TAU * t / 1.5)
	var v := CENTRE.y + 6.0
	for side in range(2):
		for i in range(5):
			var tugs := (sin(TAU * t / 3.0) > 0.0) == (side == 1)
			var u := CENTRE.x + sway + (7.0 + float(i) * 4.6) * (1.0 if side == 1 else -1.0)
			_pose(life["cast"][8 + side * 5 + i], side * 5 + (i + 1) % 5, PULLING + int(t * (6.0 if tugs else 9.0) + float(i)) % 2, Vector3(u, v + (-0.9 if i % 2 == 1 else 0.9), 0.0), 0.0, side == 1)
	var rope: Sprite2D = life["rope"][0]
	rope.position = _at(Vector3(CENTRE.x + sway, v, 6.0)).round()
	rope.set_meta("depth", CENTRE.x + sway + v + 1.5)
	for i in range(3):  # Trampolines, with a somersault every third time.
		var q := fposmod(t + float(i) * 0.33, 1.0)
		var up := 26.0 * 4.0 * q * (1.0 - q)
		var s: Sprite2D = life["cast"][18 + i]
		_pose(s, RUNNERS + [1, 2, 3][i], JUMPING if up > 9.0 else PAWS_UP, Vector3(TRAMPOLINES[i].x, TRAMPOLINES[i].y, 5.0), up)
		s.flip_v = q > 0.35 and q < 0.65 and int(t + float(i) * 0.33) % 3 == 0
		if s.flip_v:
			s.position.y -= 6.0


# --- Outside -----------------------------------------------------------------------------------

static func _volley(life: Dictionary, court: int, t: float) -> void:
	var middle: Vector2 = COURTS[court][0]
	var wide: bool = COURTS[court][1]
	var turn := int(t / BEAT)
	for i in range(4):
		var s: Sprite2D = life["volley"][court * 4 + i]
		var at := _volley_place(middle, wide, i, t)
		var off := minf(fposmod(t - BEAT * float(i), 4.0 * BEAT), fposmod(BEAT * float(i) - t, 4.0 * BEAT))
		s.position = (_ground(at) - Vector2(0.0, 7.0 * maxf(0.0, 1.0 - pow(off / 0.28, 2.0)))).round()
		s.set_meta("depth", at.x + at.y)
		s.flip_h = at.x > middle.x if wide else at.y < middle.y
		s.frame = _guest(COURTS[court][2][i], false) + (GUEST_PAWS_UP if off < 0.34 else GUEST_STANDING if int(t * 3.0 + float(i)) % 2 == 0 else GUEST_WAVING)
	var k := t / BEAT - float(turn)
	var now := turn % 4
	var ball := _volley_place(middle, wide, now, float(turn) * BEAT).lerp(_volley_place(middle, wide, (now + 1) % 4, float(turn + 1) * BEAT), k)
	var high := 21.0 + 4.0 * k * (1.0 - k) * (24.0 if now % 2 == 1 else 15.0)
	var b: Sprite2D = life["beach_balls"][court]
	b.position = (_ground(ball) - Vector2(0.0, high)).round()
	b.set_meta("depth", ball.x + ball.y + high)  # High over the net.
	var shade: Sprite2D = life["shadows"][court]
	shade.position = _ground(ball).round()
	shade.set_meta("depth", ball.x + ball.y - 2.0)


static func _volley_place(middle: Vector2, wide: bool, i: int, t: float) -> Vector2:
	var at: Vector2 = ([Vector2(-15, -4), Vector2(-6, 5), Vector2(8, 4), Vector2(15, -4)] if wide else [Vector2(-4, -14), Vector2(4, -6), Vector2(4, 7), Vector2(-4, 14)])[i]
	var a := TAU * t / (4.0 * BEAT) + float(i)
	return middle + at + Vector2(1.6 * sin(a), 1.3 * cos(a + float(i)))


static func _stroll(s: Sprite2D, who: Array, t: float, dark: bool) -> void:
	var points: Array = who[1]
	var long := 0.0
	for i in range(points.size() - 1):
		long += (points[i] as Vector2).distance_to(points[i + 1])
	var gone := fposmod(t * 6.5 + float(who[2]) * 2.0 * long, 2.0 * long)
	var back := gone > long
	if back:
		gone = 2.0 * long - gone
	for i in range(points.size() - 1):
		var leg := (points[i] as Vector2).distance_to(points[i + 1])
		if gone <= leg or i == points.size() - 2:
			var way: Vector2 = (points[i + 1] - points[i]) * (-1.0 if back else 1.0)
			_run(s, _guest(int(who[0]), dark), (points[i] as Vector2).lerp(points[i + 1], minf(gone / leg, 1.0)), way, t, 7.0)
			return
		gone -= leg


## Out of the tent, a look round, and in again. `k`: whole numbers are rounds.
static func _in_and_out(s: Sprite2D, who: Array, k: float, t: float, dark: bool) -> void:
	k = fposmod(k, 1.0)
	s.modulate.a = clampf(minf(k, 0.8 - k) * 16.0, 0.0, 1.0)
	var out := clampf((k if k < 0.4 else 0.8 - k) / 0.3, 0.0, 1.0)
	var side := float(who[1])
	var at := TENT_DOOR + Vector2(side * pow(out, 1.5), 14.0 * out)
	if out < 1.0:
		_run(s, _guest(int(who[0]), dark), at, Vector2(side * out * 1.5, 14.0) * (1.0 if k < 0.4 else -1.0), t, 7.0)
	else:
		s.position = _ground(at).round()
		s.set_meta("depth", at.x + at.y)
		s.frame = _guest(int(who[0]), dark) + (GUEST_STANDING if int(t * 2.0) % 2 == 0 else GUEST_WAVING)


# --- The night ---------------------------------------------------------------------------------

static func _ceremony(life: Dictionary, t: float, delta: float) -> void:
	for i in range(PODIUM.size()):
		var up := 5.0 * absf(sin(TAU * t * 0.7 + float(i)))
		var at: Vector3 = PODIUM[i][1]
		_pose(life["cast"][i], int(PODIUM[i][0]), JUMPING if up > 2.5 else PAWS_UP, at, up)
		var medal: Sprite2D = life["medals"][i]
		medal.position = (_at(at) - Vector2(0.0, up)).round()
		medal.set_meta("depth", at.x + at.y + 0.1)
	for i in range(MARCHERS):  # The parade of flags on the track.
		var along := (t / 36.0 + float(i) / MARCHERS) * ROUND
		var at := ring(along, -5.4)
		_run(life["cast"][PODIUM.size() + i], (PARADE + i % FLAG_COLOURS) * ATHLETE_COLUMNS, at, ring(along + 1.0, -5.4) - at, t, 8.0)
		var flag: Sprite2D = life["flags"][i]
		flag.position = _ground(at).round()
		flag.set_meta("depth", at.x + at.y - 0.3)
		flag.frame = (i % FLAG_COLOURS) * 4 + (int(t * 6.0) + i) % 4
	for i in range(GUARDS):  # Along the carpet.
		var side := 1.0 if i % 2 == 0 else -1.0
		_pose(life["cast"][PODIUM.size() + MARCHERS + i], PARADE + [0, 1, 4, 5][i], ON_GUARD + int(t * 1.5 + float(i) * 0.5) % 2, Vector3(CENTRE.x + 6.0 * side, CENTRE.y + 9.0 + 9.0 * float(i / 2), 0.0), 0.0, side > 0.0)
	for i in range(RING_OF):  # The dancers round the podium.
		var s: Sprite2D = life["dancers"][i]
		var a := TAU * (float(i) / RING_OF + t / 24.0)
		var at := DANCE_FLOOR + Vector2(29.0 * cos(a), 18.4 * sin(a))
		s.position = (_ground(at) - Vector2(0.0, 3.0 * absf(sin(TAU * t * 0.7 + float(i % 2) * 1.5)))).round()
		s.set_meta("depth", at.x + at.y)
		s.flip_h = i % 2 == 0
		s.frame = (i % MergeCustomers.VARIANTS) * 4 + (int(t * 4.0) + i % 2) % 4
	for i in range(ROCKETS):
		var s: Sprite2D = life["bursts"][i]
		var q := fposmod(_rocket(i, t), 1.0) * ROCKET_EVERY - ROCKET
		var frame := int(q / BURST_STEP)
		s.visible = q >= 0.0 and frame < BURST_FRAMES
		if s.visible:
			var shot := int(_rocket(i, t))
			s.frame = posmod(shot * 2 + i, BURST_KINDS) * BURST_FRAMES + frame
			s.position = _burst_at(i, shot)
	life["sparkle_in"] = float(life["sparkle_in"]) - delta
	if float(life["sparkle_in"]) <= 0.0:
		life["sparkle_in"] = SPARKLE_EVERY
		(life["sparkle"] as Node2D).queue_redraw()


## Rounds of a rocket so far: one for every shot.
static func _rocket(i: int, t: float) -> float:
	return t / ROCKET_EVERY + float(i) * 0.618


static func _burst_at(i: int, shot: int) -> Vector2:
	var a := fposmod(float(shot) * 0.618 + float(i) * 0.37, 1.0)
	var b := fposmod(float(shot) * 0.414 + float(i) * 0.71, 1.0)
	return Vector2(-250.0 + 500.0 * a, -400.0 + 150.0 * b + 60.0 * absf(a - 0.5)).round()


## Everything small that shines: light sticks on the stands, confetti over the field, and rockets on their way up.
static func _draw_sparkle(on: Node2D, life: Dictionary) -> void:
	var t := float(life["t"])
	for i in range(0, STICKS.size(), 3):
		var lean := roundf(2.0 * sin(TAU * t * 0.75 + float(STICKS[i]) * 0.03))
		var at := Vector2(STICKS[i], STICKS[i + 1])
		var col := STICK_COLOURS[STICKS[i + 2]]
		on.draw_rect(Rect2(at, Vector2(2.0, 2.0)), col)
		on.draw_rect(Rect2(at + Vector2(lean * 0.5, -2.0).round(), Vector2(2.0, 2.0)), col)
		on.draw_rect(Rect2(at + Vector2(lean, -4.0), Vector2(2.0, 2.0)), Color.WHITE)
	for i in range(CONFETTI):
		var f := fposmod(t / (3.4 + float(i % 3)) + float(i) * 0.618, 1.0)
		var u := CENTRE.x + (fposmod(float(i) * 0.754, 1.0) - 0.5) * 84.0 + 3.0 * sin(TAU * f * 2.0 + float(i))
		var v := CENTRE.y + (fposmod(float(i) * 0.569, 1.0) - 0.65) * 46.0
		on.draw_rect(Rect2(_at(Vector3(u, v, 100.0 * (1.0 - f))).round(), Vector2(2.0 if (int(t * 12.0) + i) % 3 > 0 else 1.0, 1.0)), CONFETTI_COLOURS[i % CONFETTI_COLOURS.size()])
	for i in range(ROCKETS):
		var k := fposmod(_rocket(i, t), 1.0) * ROCKET_EVERY / ROCKET
		if k >= 1.0:
			continue
		var tip := _burst_at(i, int(_rocket(i, t))) + Vector2(0.0, CLIMB * pow(1.0 - k, 1.5))
		for e in range(7):
			on.draw_rect(Rect2((tip + Vector2(sin(float(e) * 0.8 + t * 20.0) * 0.6, float(e) * 2.0)).round(), Vector2(2.0 if e < 2 else 1.0, 2.0)), Color(1.0, 0.95 - 0.08 * float(e), 0.8 - 0.1 * float(e), 1.0 - float(e) / 8.0))
