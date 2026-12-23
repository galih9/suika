class_name MergeBoats
extends RefCounted

## Banana boat rides at the Boat Shop. A cat on its way home that picks the shop as its stop (see
## MergeCustomers.REST_SPOTS) goes in through the door, comes out on the jetty and hops on the banana
## boat, which waits a moment for a second cat. Then it goes round the open water (tiles without a
## pier or an item) and brings them back. Every shop has one boat with two seats.
## Boats aren't saved: they only go out while Merge Mode is open.

const SHEET := preload("res://assets/merge/banana_boat.png")
const FRAMES := 4  # Coming towards the viewer (2 frames of ripples), then going away.
const ANCHOR := Vector2(24.0, 24.0)  # The pixel of a frame that floats on the boat's spot.
const SEATS := 2

## Places at a shop with its water towards the lower left, in iso units from its footprint centre:
## u, v and height. A shop that faces the other way has u and v swapped.
const DOOR := Vector3(3.6, -4.0, 2.0)
const PORCH := Vector3(6.0, -4.0, 2.0)
const JETTY := Vector3(6.0, 4.2, 2.0)
const BERTH := Vector3(-1.8, 4.6, 0.0)  # Where the boat is tied up, as drawn in boat_shop.png.
## How far each seat is from the middle of the boat, along its length, and how high.
const SEAT_AT: Array[float] = [-2.4, 2.2]
const SEAT_HEIGHT: Array[float] = [4.0, 3.5]

const DOOR_TIME := 0.35
const INSIDE_TIME := 1.5
const HOP_TIME := 0.4
const HOP_HEIGHT := 8.0
const WAIT_ALONE := 2.5  # How long the boat waits for a second cat when none is coming...
const WAIT_FOR_FRIEND := 9.0  # ...and at most, when one is on its way.
const RIDE_TIME := 16.0  # Then it heads back.
const SPEED := 22.0  # Board pixels a second.
const LEG := 7  # About how many tiles the boat goes before it picks another way.
const STEPS: Array[Vector2i] = [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]

var _board: MergeBoard
var _cats: MergeCustomers
var _boats := {}  # Shop Sprite2D -> its boat, while it's in use (see _launch).


func _init(board: MergeBoard, cats: MergeCustomers) -> void:
	_board = board
	_cats = cats


## A place at `shop` (see the constants above) in board pixels.
func _spot(shop: Sprite2D, at: Vector3) -> Vector2:
	var u := at.x
	var v := at.y
	if _side(shop) == 1:
		u = at.y
		v = at.x
	return shop.position + Vector2(2.0 * u - 2.0 * v, u + v - at.z)


func _side(shop: Sprite2D) -> int:
	return maxi(MergeBoard.boat_side(_board.anchor_of(shop), _board.is_water), 0)


static func _shop_ok(shop: Variant) -> bool:
	return is_instance_valid(shop) and not (shop as Node).is_queued_for_deletion()


## How many cats sit in boats right now.
func riding_count() -> int:
	var n := 0
	for b in _boats.values():
		n += (b["riders"] as Array).filter(func(c: Dictionary) -> bool: return c["boat_step"] == "ride").size()
	return n


## The boats in use, for tests: each has "sprite", "state", "riders" and "cell".
func get_boats() -> Array:
	return _boats.values()


func set_simplified(on: bool) -> void:
	for b in _boats.values():
		(b["sprite"] as Sprite2D).visible = not on


# --- Cats --------------------------------------------------------------------------------------

## A cat has walked up to the porch: from here on this script moves it.
func arrive(c: Dictionary, s: Sprite2D) -> void:
	c["state"] = "boat"
	c["idle"] = randi()
	_step_to(c, "enter")
	s.offset = -MergeCustomers.FRAME_ANCHOR
	s.scale = Vector2.ONE


static func _step_to(c: Dictionary, step: String) -> void:
	c["boat_step"] = step
	c["t"] = 0.0


## Moves one cat along. Its shop may be gone, or picked up by the player: then it's put ashore.
func update_cat(c: Dictionary, s: Sprite2D, delta: float) -> void:
	var shop: Variant = c["rest_item"]
	var step := String(c["boat_step"])
	if step == "ride":
		return  # Sits in the boat, which update_boats moves.
	if not _shop_ok(shop) or (shop as Sprite2D).z_index > 0:
		_ashore(c, s)
		return
	var home := shop as Sprite2D
	var t := float(c["t"])
	match step:
		"enter":
			var k := minf(t / DOOR_TIME, 1.0)
			s.position = _spot(home, PORCH).lerp(_spot(home, DOOR), k)
			s.modulate.a = 1.0 - k
			if k >= 1.0:
				_hide(c, s, true)
				_step_to(c, "inside")
		"inside":
			if t >= INSIDE_TIME and _take_seat(c, home):
				_hide(c, s, false)
				s.position = _spot(home, PORCH)
				s.create_tween().tween_property(s, "modulate:a", 1.0, 0.25)
				_step_to(c, "jetty")
		"jetty":
			if _cats._walk(s, _spot(home, JETTY), delta, t):
				_step_to(c, "hop_on")
		"hop_on":
			var boat: Dictionary = _boats[home]
			if _hop(s, _spot(home, JETTY), _seat_position(boat, c), t):
				_sit(boat, c, s)
		"hop_off":
			if _hop(s, c["from"], _spot(home, JETTY), t):
				_step_to(c, "porch")
		"porch":
			if _cats._walk(s, _spot(home, PORCH), delta, t):
				_cats._leave(c, s.position)


func _hide(c: Dictionary, s: Sprite2D, on: bool) -> void:
	c["hidden"] = on
	s.visible = not on and not _board.is_simplify_mode()


## Puts a cat in the leap pose t seconds into its jump. Returns true once it has landed.
func _hop(s: Sprite2D, from: Vector2, to: Vector2, t: float) -> bool:
	var k := minf(t / HOP_TIME, 1.0)
	s.flip_h = to.x < from.x
	s.texture = MergeCustomers.PLAY
	s.frame = s.frame / MergeCustomers.COLUMNS * MergeCustomers.COLUMNS + MergeCustomers.LEAP
	s.position = from.lerp(to, k)
	s.offset = -MergeCustomers.FRAME_ANCHOR - Vector2(0.0, roundf(sin(k * PI) * HOP_HEIGHT))
	if k < 1.0:
		return false
	s.offset = -MergeCustomers.FRAME_ANCHOR
	s.texture = MergeCustomers.SHEET
	return true


## Books a seat in the shop's boat, if it's at the jetty with room left.
func _take_seat(c: Dictionary, shop: Sprite2D) -> bool:
	if not _boats.has(shop):
		_launch(shop)
	var boat: Dictionary = _boats[shop]
	var riders: Array = boat["riders"]
	if boat["state"] != "berth" or riders.size() >= SEATS or boat["unloading"]:
		return false
	var taken := riders.map(func(r: Dictionary) -> int: return r["boat_seat"])
	c["boat_seat"] = 1 if not taken.has(1) else 0
	riders.append(c)
	return true


## Where a cat's seat is, seen from the boat's spot.
func _seat_offset(boat: Dictionary, c: Dictionary) -> Vector2:
	var seat := int(c["boat_seat"])
	var across := 1.0 if not (boat["sprite"] as Sprite2D).flip_h else -1.0
	return Vector2(2.0 * SEAT_AT[seat] * across, SEAT_AT[seat] - SEAT_HEIGHT[seat])


func _seat_position(boat: Dictionary, c: Dictionary) -> Vector2:
	return (boat["sprite"] as Sprite2D).position + _seat_offset(boat, c)


## The cat becomes part of the boat, the nearer seat in front of the other one.
func _sit(boat: Dictionary, c: Dictionary, s: Sprite2D) -> void:
	var sprite: Sprite2D = boat["sprite"]
	s.get_parent().remove_child(s)
	sprite.add_child(s)
	if int(c["boat_seat"]) == 0:
		sprite.move_child(s, 0)
	s.modulate.a = 1.0
	s.texture = MergeCustomers.ACTIONS
	_step_to(c, "ride")
	boat["waited"] = 0.0


## Back on the board, at `at`.
func _get_up(c: Dictionary, s: Sprite2D, at: Vector2) -> void:
	s.get_parent().remove_child(s)
	_board.get_items_layer().add_child(s)
	s.position = at
	s.texture = MergeCustomers.SHEET
	s.frame = int(c["variant"]) * MergeCustomers.COLUMNS + MergeCustomers.STAND


## The ride is off (the shop was moved, or there's no way back): the cat goes on home from the
## nearest dry tile.
func _ashore(c: Dictionary, s: Sprite2D) -> void:
	for b in _boats.values():
		(b["riders"] as Array).erase(c)
	var at := _board.get_items_layer().to_local(s.global_position)
	_hide(c, s, false)
	s.modulate.a = 0.0
	s.create_tween().tween_property(s, "modulate:a", 1.0, 0.3)
	_cats._leave(c, _board.nearest_dry(at))


# --- Boats -------------------------------------------------------------------------------------

## Unties the shop's boat: from now on it's a sprite of its own, and the shop is drawn without it.
func _launch(shop: Sprite2D) -> void:
	var sprite := Sprite2D.new()
	sprite.texture = SHEET
	sprite.hframes = FRAMES
	sprite.centered = false
	sprite.offset = -ANCHOR
	sprite.flip_h = _side(shop) == 1
	sprite.position = _spot(shop, BERTH)
	sprite.visible = not _board.is_simplify_mode()
	_board.get_items_layer().add_child(sprite)
	_board.set_item_frame(shop, 1)
	_boats[shop] = {
		"sprite": sprite, "state": "berth", "riders": [], "unloading": false, "waited": 0.0, "time": 0.0,
		"ride": 0.0, "at": shop.position, "cell": MergeBoard.NO_CELL, "route": [] as Array[Vector2i], "away": false,
	}


func _put_away(shop: Variant) -> void:
	var boat: Dictionary = _boats[shop]
	for c in (boat["riders"] as Array).duplicate():
		if is_instance_valid(c["sprite"]):
			_ashore(c, c["sprite"])
	(boat["sprite"] as Sprite2D).queue_free()
	_boats.erase(shop)
	if _shop_ok(shop):
		_board.set_item_frame(shop, 0)


func update_boats(delta: float) -> void:
	for shop in _boats.keys():
		var boat: Dictionary = _boats[shop]
		if not _shop_ok(shop):
			_put_away(shop)
			continue
		boat["time"] = float(boat["time"]) + delta
		match String(boat["state"]):
			"berth":
				_update_berthed(shop, boat, delta)
			"out":
				_update_out(shop, boat, delta)
		if _boats.has(shop):
			_pose(boat)


func _update_berthed(shop: Sprite2D, boat: Dictionary, delta: float) -> void:
	# The player picked the shop up: its boat goes with it.
	if shop.z_index > 0 or not shop.position.is_equal_approx(boat["at"]):
		_put_away(shop)
		return
	var riders: Array = boat["riders"]
	if boat["unloading"]:
		_unload(shop, boat, delta)
		return
	if riders.is_empty():
		_put_away(shop)
		return
	if riders.any(func(c: Dictionary) -> bool: return c["boat_step"] != "ride"):
		return
	boat["waited"] = float(boat["waited"]) + delta
	var enough := WAIT_FOR_FRIEND if riders.size() < SEATS and _cats.boat_guests(shop) > riders.size() else WAIT_ALONE
	if riders.size() >= SEATS:
		enough = 0.6
	if float(boat["waited"]) < enough:
		return
	boat["state"] = "out"
	boat["ride"] = 0.0
	boat["cell"] = _berth_cell(shop)
	boat["route"] = [] as Array[Vector2i]


## The water tile of the shop its boat is tied up on.
func _berth_cell(shop: Sprite2D) -> Vector2i:
	return _board.anchor_of(shop) + (Vector2i(0, 1) if _side(shop) == 0 else Vector2i(1, 0))


## One after the other, the nearer cat first, the cats hop back on the jetty.
func _unload(shop: Sprite2D, boat: Dictionary, delta: float) -> void:
	var riders: Array = boat["riders"]
	if riders.is_empty():
		_put_away(shop)
		return
	if float(boat["waited"]) < 0.5:
		boat["waited"] = float(boat["waited"]) + delta
		return
	boat["waited"] = 0.0
	var c: Dictionary = riders[0]
	for r in riders:
		if int(r["boat_seat"]) > int(c["boat_seat"]):
			c = r
	riders.erase(c)
	var s: Sprite2D = c["sprite"]
	var from := _seat_position(boat, c)
	_get_up(c, s, from)
	c["from"] = from
	_step_to(c, "hop_off")


## Sails from tile to tile. Everything is looked up again on the way, as the player may build on the
## water at any time.
func _update_out(shop: Sprite2D, boat: Dictionary, delta: float) -> void:
	boat["ride"] = float(boat["ride"]) + delta
	var riders: Array = boat["riders"]
	if riders.is_empty():
		_put_away(shop)
		return
	var sprite: Sprite2D = boat["sprite"]
	var route: Array[Vector2i] = boat["route"]
	if not route.is_empty() and not _can_sail(route[0], shop):
		route.clear()
	if route.is_empty():
		if float(boat["ride"]) >= RIDE_TIME and shop.z_index == 0 and boat["cell"] == _berth_cell(shop):
			if _sail_to(boat, _spot(shop, BERTH), delta):
				boat["state"] = "berth"
				boat["unloading"] = true
				boat["waited"] = 0.0
				boat["at"] = shop.position
				boat["away"] = false
				sprite.flip_h = _side(shop) == 1
			return
		route = _next_route(shop, boat)
		boat["route"] = route
		if route.is_empty():
			if float(boat["ride"]) >= RIDE_TIME and shop.z_index == 0 and boat["cell"] != _berth_cell(shop):
				_put_away(shop)  # Built in: no way back.
			return  # Nowhere to go: it just bobs up and down.
	if _sail_to(boat, _board.cell_to_local(route[0]), delta):
		boat["cell"] = route.pop_front()


## Moves the boat towards `to`, facing the way it goes. Returns true on arrival.
func _sail_to(boat: Dictionary, to: Vector2, delta: float) -> bool:
	var sprite: Sprite2D = boat["sprite"]
	var way := to - sprite.position
	if way.length() > 0.5:
		boat["away"] = way.y < 0.0
		# Its picture points right when it comes nearer, and left when it goes away.
		sprite.flip_h = (way.x < 0.0) != (way.y < 0.0)
	if way.length() <= SPEED * delta:
		sprite.position = to
		return true
	sprite.position += way.normalized() * SPEED * delta
	return false


func _can_sail(cell: Vector2i, shop: Sprite2D) -> bool:
	return _board.is_open_water(cell) or cell == _berth_cell(shop)


## The way to somewhere else on the water, or back to the shop once the ride is over.
func _next_route(shop: Sprite2D, boat: Dictionary) -> Array[Vector2i]:
	var from: Vector2i = boat["cell"]
	var berth := _berth_cell(shop)
	var came := {from: from}  # Tile -> the one before it.
	var far := {from: 0}
	var queue: Array[Vector2i] = [from]
	var i := 0
	while i < queue.size():
		var cell := queue[i]
		i += 1
		for d in STEPS:
			var n := cell + d
			if not came.has(n) and _can_sail(n, shop):
				came[n] = cell
				far[n] = int(far[cell]) + 1
				queue.append(n)
	var goal := berth
	if float(boat["ride"]) < RIDE_TIME:
		# Any tile about LEG away, or else as far as the water goes. Not the berth itself.
		var most := mini(int(far[queue[-1]]), LEG)
		var goals := queue.filter(func(c: Vector2i) -> bool: return int(far[c]) >= maxi(most - 2, 1) and int(far[c]) <= most and c != berth)
		if goals.is_empty():
			return [] as Array[Vector2i]
		goal = goals[randi() % goals.size()]
	elif not came.has(berth):
		return [] as Array[Vector2i]
	var route: Array[Vector2i] = []
	while goal != from:
		route.push_front(goal)
		goal = came[goal]
	return route


## Bobs on the waves, with the ripples and the cats' poses to match.
func _pose(boat: Dictionary) -> void:
	var sprite: Sprite2D = boat["sprite"]
	var time := float(boat["time"])
	var out := String(boat["state"]) == "out"
	var bob := 1.0 if fmod(time, 1.2) < 0.6 else 0.0
	sprite.offset = -ANCHOR + Vector2(0.0, bob)
	sprite.frame = (2 if boat["away"] else 0) + int(time / (0.2 if out else 0.6)) % 2
	for c in boat["riders"]:
		if c["boat_step"] != "ride":
			continue
		var s: Sprite2D = c["sprite"]
		s.position = _seat_offset(boat, c)
		s.offset = -MergeCustomers.FRAME_ANCHOR + Vector2(0.0, bob)
		s.flip_h = sprite.flip_h != bool(boat["away"])
		var poses: Array = [MergeCustomers.SMILE, MergeCustomers.SITTING, MergeCustomers.TAIL_OUT, MergeCustomers.TAIL_UP, MergeCustomers.TAIL_OUT, MergeCustomers.SMILE, MergeCustomers.EAR_FLICK, MergeCustomers.SITTING]
		s.frame = int(c["variant"]) * MergeCustomers.COLUMNS + int(poses[(int(time / 0.3) + int(c["idle"])) % poses.size()])
