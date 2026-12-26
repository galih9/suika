class_name MergeSki
extends RefCounted

## What goes on at the open Winter Skiing Resort (see MergeGrand): cats ski down the run and stroll to the
## cocoa hut, others ride the lift to the top, nap on the balcony or skate on the pond. It's all for
## show; the visitors who pay come and go like at any grand building.
##
## Every sprite is a child of the building, sorted by its meta "depth" like the rest of it. The art is in
## tools/generate_ski_assets.gd, and so are the places below: iso units from the footprint's centre.

const SKIERS := preload("res://assets/merge/ski_cats.png")
const CHAIRS := preload("res://assets/merge/ski_chairs.png")
const NAPS := preload("res://assets/merge/ski_naps.png")
const CATS := 5
const SKI_COLUMNS := 6  # 0-1 gliding, 2 tucked, 3 braking, 4-5 skating.
const SKI_FEET := Vector2(19.0, 27.0)
const SKI_WIDE := 40.0

const FLOOR := 3.0  # Height of the resort's ground.
const RUN := [Vector3(-1.0, -14.0, 122.0), Vector3(-17.0, 2.0, 100.0), Vector3(2.0, 2.0, 72.0), Vector3(-13.0, 23.0, 44.0), Vector3(5.0, 23.0, 19.0), Vector3(2.0, 42.0, 0.0)]
## From the end of the run to the cocoa hut, on foot.
const STROLL := [Vector3(2.0, 43.0, 0.0), Vector3(-2.0, 54.0, 0.0), Vector3(-9.0, 57.5, 0.0), Vector3(-22.0, 57.5, 0.0)]
const RUN_SHARE := 0.74  # How much of a round is skiing.
const ROUND := 15.0  # Seconds from the top to the hut, and for the lift from one end to the other.
## The lift's arms, from the valley to the top, and how far the two cables are from their middle.
const LIFT := [Vector3(33.0, -21.0, 22.0), Vector3(21.0, -20.3, 34.0), Vector3(11.5, -19.6, 70.7), Vector3(1.0, -19.0, 142.0)]
const LIFT_HALF := 4.6
const LIFT_SAG := 3.0
const CHAIRS_UP := 4
const CHAIRS_DOWN := 3
const CHAIR_HOOK := Vector2(14.0, 1.0)
## Deck chairs on the balcony: place, which cat, mirrored.
const BEDS := [[Vector3(19.5, 29.0, 20.0), 0, false], [Vector3(31.5, 29.0, 20.0), 1, false], [Vector3(36.8, 17.0, 20.0), 4, true], [Vector3(36.8, 5.0, 20.0), 3, true]]
const BED_MIDDLE := Vector2(20.0, 26.0)
const POND := Vector3(26.0, 47.5, 0.0)
const CHIMNEY := Vector3(28.5, 17.0, 66.0)
const PUFFS := 5
const FLECKS_DEPTH := 999.0

const SNOW := [Color("#FFFFFF"), Color("#A8C6E8")]


static func _at(p: Vector3) -> Vector2:
	return MergeCustomers._iso(p.x, p.y, p.z + FLOOR)


static func _along(way: Array, k: float) -> Vector3:
	var at := clampf(k, 0.0, 0.9999) * float(way.size() - 1)
	return (way[int(at)] as Vector3).lerp(way[int(at) + 1], fposmod(at, 1.0))


static func _cable(k: float, side: float) -> Vector3:
	var f := fposmod(clampf(k, 0.0, 0.9999) * float(LIFT.size() - 1), 1.0)
	return _along(LIFT, k) + Vector3(0.0, side * LIFT_HALF, -LIFT_SAG * 4.0 * f * (1.0 - f))


## Puts everyone in their places. What it returns goes to update().
static func open_up(item: Sprite2D, shown: bool) -> Dictionary:
	var life := {"t": randf() * ROUND, "skiers": [], "up": [], "down": [], "beds": [], "nodes": []}
	for i in range(CATS):
		(life["skiers"] as Array).append(_add(item, life, SKIERS, SKI_COLUMNS, CATS, SKI_FEET))
	for i in range(CHAIRS_UP + CHAIRS_DOWN):
		var chair := _add(item, life, CHAIRS, CATS + 1, 1, CHAIR_HOOK)
		chair.set_meta("depth", -FLECKS_DEPTH)  # Behind everyone, over the masts.
		if i < CHAIRS_UP:
			chair.frame = 1 + i
		(life["up" if i < CHAIRS_UP else "down"] as Array).append(chair)
	for bed in BEDS:
		var s := _add(item, life, NAPS, 2, CATS, BED_MIDDLE)
		s.position = _at(bed[0])
		s.flip_h = bed[2]
		s.set_meta("depth", bed[0].x + bed[0].y)
		(life["beds"] as Array).append(s)
	life["skater"] = _add(item, life, SKIERS, SKI_COLUMNS, CATS, SKI_FEET)
	var flecks := Node2D.new()  # Snow behind the skis, smoke, and the sleepers' Zs.
	flecks.set_meta("depth", FLECKS_DEPTH)
	flecks.draw.connect(_draw_flecks.bind(flecks, life))
	item.add_child(flecks)
	life["flecks"] = flecks
	(life["nodes"] as Array).append(flecks)
	show_all(life, shown)
	update(life, 0.0)
	return life


static func _add(item: Sprite2D, life: Dictionary, sheet: Texture2D, columns: int, rows: int, foot: Vector2) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = sheet
	s.hframes = columns
	s.vframes = rows
	s.centered = false
	s.offset = -foot
	item.add_child(s)
	(life["nodes"] as Array).append(s)
	return s


static func show_all(life: Dictionary, shown: bool) -> void:
	for node: CanvasItem in life["nodes"]:
		node.visible = shown


static func update(life: Dictionary, delta: float) -> void:
	life["t"] = float(life["t"]) + delta
	var t := float(life["t"])
	var turn := t / ROUND
	for i in range(CATS):
		_move_skier(life["skiers"][i], i, fposmod(turn + float(i) / float(CATS), 1.0), t)
	for i in range(CHAIRS_UP):
		(life["up"][i] as Sprite2D).position = _at(_cable(fposmod(turn + float(i) / float(CHAIRS_UP), 1.0), 1.0)).round()
	for i in range(CHAIRS_DOWN):
		(life["down"][i] as Sprite2D).position = _at(_cable(1.0 - fposmod(turn + float(i) / float(CHAIRS_DOWN), 1.0), -1.0)).round()
	for i in range(BEDS.size()):
		(life["beds"][i] as Sprite2D).frame = int(BEDS[i][1]) * 2 + int(t / 1.1 + float(i) * 0.4) % 2
	# A figure of eight on the ice.
	var skater: Sprite2D = life["skater"]
	var a := t * TAU / 7.5
	skater.position = (_at(POND) + Vector2(15.0 * sin(a), 3.0 + 4.0 * sin(2.0 * a))).round()
	skater.frame = 4 * SKI_COLUMNS + 4 + int(t / 0.45) % 2
	_face(skater, cos(a) < 0.0)
	skater.set_meta("depth", skater.position.y + FLOOR)
	if int(t * 10.0) != int(life.get("drawn", -1)) and (life["flecks"] as Node2D).visible:
		life["drawn"] = int(t * 10.0)
		(life["flecks"] as Node2D).queue_redraw()


static func _face(s: Sprite2D, left: bool) -> void:
	s.flip_h = left
	s.offset.x = -(SKI_WIDE - SKI_FEET.x if left else SKI_FEET.x)


## `k`: how far round this cat is, from the top of the run (0) to the hut (1).
static func _move_skier(s: Sprite2D, cat: int, k: float, t: float) -> void:
	var skiing := k < RUN_SHARE
	var way: Array = RUN if skiing else STROLL
	var f := k / RUN_SHARE if skiing else (k - RUN_SHARE) / (1.0 - RUN_SHARE)
	var at := _along(way, f)
	s.position = _at(at).round()
	s.set_meta("depth", at.x + at.y + (0.0 if skiing else FLOOR))
	var leg := int(f * 0.9999 * float(way.size() - 1))
	var left := _at(way[leg + 1]).x < _at(way[leg]).x
	if not skiing:
		s.texture = MergeCustomers.dressed(MergeCustomers.SHEET, cat % 3)
		s.hframes = MergeCustomers.COLUMNS
		s.frame = cat * MergeCustomers.COLUMNS + MergeCustomers.WALK_FRONT + int(t * MergeCustomers.WALK_FPS) % 4
		s.offset = -MergeCustomers.FRAME_ANCHOR
		s.flip_h = left
		s.modulate.a = clampf((1.0 - f) * 10.0, 0.0, 1.0)
		return
	if s.texture != SKIERS:
		s.frame = 0
		s.texture = SKIERS
		s.hframes = SKI_COLUMNS
		s.offset = -SKI_FEET
	s.modulate.a = clampf(f * 30.0, 0.0, 1.0)
	var on := fposmod(f * float(RUN.size() - 1), 1.0)
	var column := int(t / 0.25) % 2 if leg % 2 == 0 else 2
	if minf(on, 1.0 - on) < 0.1 and f > 0.02:
		column = 3  # Round the bend.
	s.frame = cat * SKI_COLUMNS + column
	_face(s, left)


static func _draw_flecks(node: Node2D, life: Dictionary) -> void:
	var t := float(life["t"])
	var beat := int(t * 10.0)
	for i in range(CATS):
		var s: Sprite2D = life["skiers"][i]
		if s.texture != SKIERS or s.frame_coords.x != 3:
			continue
		for n in range(7):
			var h := absi(hash(beat * 31 + i * 7 + n))
			var back := float(4 + h % 11) * (1.0 if s.flip_h else -1.0)
			node.draw_rect(Rect2(s.position + Vector2(back, -float(h / 11 % 8)), Vector2(2.0, 2.0)), SNOW[n % 2])
	for i in range(PUFFS):
		var k := fposmod(t / 3.6 + float(i) / float(PUFFS), 1.0)
		var at := _at(CHIMNEY) + Vector2(k * 16.0 + sin(k * 6.0) * 2.0, -k * 34.0)
		var r := roundf(2.0 + k * 4.0)
		var col := Color(0.98, 0.98, 1.0, 0.82 * (1.0 - k))
		for y in range(-int(r), int(r)):
			var half := roundf(sqrt(r * r - (float(y) + 0.5) * (float(y) + 0.5)))
			node.draw_rect(Rect2((at + Vector2(-half, float(y))).round(), Vector2(half * 2.0, 1.0)), col)
	for i in range(BEDS.size()):
		var k := fposmod(t / 3.0 + float(i) * 0.4, 1.0)
		var at := ((life["beds"][i] as Sprite2D).position + Vector2(6.0 + k * 4.0, -20.0 - k * 10.0)).round()
		var col := Color(1.0, 1.0, 1.0, minf((1.0 - k) * 4.0, 1.0))
		node.draw_rect(Rect2(at, Vector2(3.0, 1.0)), col)
		node.draw_rect(Rect2(at + Vector2(1.0, 1.0), Vector2(1.0, 1.0)), col)
		node.draw_rect(Rect2(at + Vector2(0.0, 2.0), Vector2(3.0, 1.0)), col)
