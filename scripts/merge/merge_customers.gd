class_name MergeCustomers
extends Node

## Juice Stand customers for Merge Mode. Tiny people walk out of Bush items to a free seat (or
## standing spot) at any Juice Stand, sit straight down, drink, pay cash and walk back into a bush.
## Walking isn't animated (just a little bob); poses come from assets/merge/customers.png, which
## can be edited by hand: 4 columns (stand, stand + drink, sit, sit + drink) x 5 customers.
## Customers aren't saved: they only come by while Merge Mode is open.

## A customer finished their juice. local_pos is in MergeBoard-local pixels.
signal paid(amount: int, local_pos: Vector2)

const SHEET := preload("res://assets/merge/customers.png")
const COLUMNS := 4
const VARIANTS := 5
const STAND := 0
const STAND_DRINK := 1
const SIT := 2
const SIT_DRINK := 3
const FRAME_ANCHOR := Vector2(6.0, 16.0)  # Feet (or seat) pixel of a frame.

const WALK_SPEED := 24.0  # Board pixels per second.
const DRINK_TIME := 8.0
const SPAWN_EVERY := 8.0  # Seconds between customers for one bush; more bushes, more customers.
const MIN_SPAWN_GAP := 1.5
const MAX_CUSTOMERS := 16

## Where customers go at each Juice Stand tier, in the item art's iso units (see
## tools/generate_merge_assets.gd): u, v from the footprint centre, z = seat height in px
## (0 = standing on the ground). Seats high up (the Juice Store terrace) are reached from the door.
const SEATS := [
	[[-0.5, 5.5, 0.0]],  # Juice Table: one standing spot.
	[[-0.5, 5.5, 0.0]],  # Juice Cart.
	[[-0.5, 5.5, 0.0]],  # Juice Stand.
	[[4.5, -3.0, 9.0], [-3.0, 4.5, 9.0]],  # Juice Corner: its two stools.
	[[-4.5, 4.0, 9.0], [-1.0, 2.0, 2.0]],  # Juice Bar: the stool, and one spot at the counter.
	[[-0.5, -4.5, 33.0], [-4.5, -0.5, 33.0], [1.0, 4.5, 33.0], [4.5, 1.0, 33.0]],  # Juice Store terrace.
]
const DOOR := Vector2(0.75, 8.5)  # Juice Store door, for the terrace seats.

var _board: MergeBoard
var _customers: Array[Dictionary] = []
var _spawn_timer := 2.0


func setup(board: MergeBoard) -> void:
	_board = board


## Cash a customer pays after drinking at this Juice Stand tier.
static func pay_for(item_id: int) -> int:
	return Economy.customer_pay(MergeBoard.tier_of(item_id))


static func seats_for(item_id: int) -> Array:
	if not MergeBoard.is_juice_stand(item_id):
		return []
	return SEATS[clampi(MergeBoard.tier_of(item_id), 0, SEATS.size() - 1)]


## Sprite-local offset of a seat from its item's origin (the footprint centre).
static func seat_offset(seat: Array) -> Vector2:
	var u: float = seat[0]
	var v: float = seat[1]
	return Vector2(2.0 * u - 2.0 * v, u + v - float(seat[2]))


## Ground point a customer walks to before sitting down on this seat.
static func seat_ground(seat: Array) -> Vector2:
	var at := Vector2(seat[0], seat[1])
	if float(seat[2]) > 20.0:
		at = DOOR
	return Vector2(2.0 * at.x - 2.0 * at.y, at.x + at.y)


func count() -> int:
	return _customers.size()


func _process(delta: float) -> void:
	step(delta)


## Advances every customer and the spawn timer (called each frame; tests call it directly).
func step(delta: float) -> void:
	if _board == null:
		return
	_spawn_timer -= delta
	if _spawn_timer <= 0.0:
		var bushes := _bushes().size()
		_spawn_timer = maxf(MIN_SPAWN_GAP, SPAWN_EVERY / float(maxi(bushes, 1))) * randf_range(0.8, 1.2)
		try_spawn()
	for c in _customers.duplicate():
		_update(c, delta)


## Sends one customer from a bush to a free seat. Returns false if there's no bush or no seat.
func try_spawn() -> bool:
	if _customers.size() >= MAX_CUSTOMERS:
		return false
	var bushes := _bushes()
	if bushes.is_empty():
		return false
	var spots: Array = []
	for item in _board.get_item_sprites():
		var seats := seats_for(int(item.get_meta("level")))
		for i in range(seats.size()):
			if not _is_taken(item, i):
				spots.append([item, i])
	if spots.is_empty():
		return false
	var spot: Array = spots[randi() % spots.size()]
	var item: Sprite2D = spot[0]
	var home: Vector2 = _nearest(bushes, item.position)
	var sprite := Sprite2D.new()
	sprite.texture = SHEET
	sprite.hframes = COLUMNS
	sprite.vframes = VARIANTS
	sprite.centered = false
	sprite.offset = -FRAME_ANCHOR
	var variant := randi() % VARIANTS
	sprite.frame = variant * COLUMNS + STAND
	sprite.position = home + Vector2(0.0, 2.0)
	_board.get_items_layer().add_child(sprite)
	_customers.append({
		"sprite": sprite, "item": item, "seat": spot[1], "variant": variant,
		"state": "walk_in", "t": 0.0, "home": home,
	})
	return true


func _bushes() -> Array[Vector2]:
	var out: Array[Vector2] = []
	for item in _board.get_item_sprites():
		if int(item.get_meta("level")) == MergeBoard.BUSH:
			out.append(item.position)
	return out


func _nearest(points: Array[Vector2], to: Vector2) -> Vector2:
	var best := points[0]
	for p in points:
		if p.distance_squared_to(to) < best.distance_squared_to(to):
			best = p
	return best


func _is_taken(item: Sprite2D, seat: int) -> bool:
	for c in _customers:
		if c["item"] == item and int(c["seat"]) == seat and c["state"] != "leave":
			return true
	return false


func _seat(c: Dictionary) -> Array:
	return seats_for(int((c["item"] as Sprite2D).get_meta("level")))[int(c["seat"])]


func _item_ok(c: Dictionary) -> bool:
	var item: Variant = c["item"]
	return is_instance_valid(item) and not (item as Node).is_queued_for_deletion() \
		and int(c["seat"]) < seats_for(int((item as Sprite2D).get_meta("level"))).size()


func _update(c: Dictionary, delta: float) -> void:
	var sprite: Variant = c["sprite"]
	if not is_instance_valid(sprite) or (sprite as Node).is_queued_for_deletion():
		_customers.erase(c)  # Freed along with the stand it sat at (merged away).
		return
	var s := sprite as Sprite2D
	c["t"] = float(c["t"]) + delta
	match String(c["state"]):
		"walk_in":
			if not _item_ok(c):
				_leave(c, s.position)
				return
			var item: Sprite2D = c["item"]
			var target := item.position + seat_ground(_seat(c))
			if _walk(s, target, delta, float(c["t"])):
				_sit_down(c, s)
		"drink":
			if not _item_ok(c):
				_customers.erase(c)
				return
			var seated := float(_seat(c)[2]) > 0.0
			var t := float(c["t"])
			var sipping := fmod(t, 2.0) > 1.1
			var col := (SIT_DRINK if sipping else SIT) if seated else (STAND_DRINK if sipping else STAND)
			s.frame = int(c["variant"]) * COLUMNS + col
			if t >= DRINK_TIME:
				var item: Sprite2D = c["item"]
				var amount := pay_for(int(item.get_meta("level")))
				var at := item.position + seat_offset(_seat(c))
				SaveManager.add_cash(amount)
				paid.emit(amount, at - Vector2(0.0, 18.0))
				_leave(c, item.position + seat_ground(_seat(c)))
		"leave":
			var bushes := _bushes()
			var home: Vector2 = _nearest(bushes, s.position) if not bushes.is_empty() else c["home"]
			if _walk(s, home + Vector2(0.0, 2.0), delta, float(c["t"])):
				_customers.erase(c)
				var tw := s.create_tween()
				tw.tween_property(s, "modulate:a", 0.0, 0.2)
				tw.tween_callback(s.queue_free)


## Moves a walking customer towards target with a small hop. Returns true on arrival.
func _walk(s: Sprite2D, target: Vector2, delta: float, t: float) -> bool:
	var to := target - s.position
	var step_len := WALK_SPEED * delta
	s.offset = -FRAME_ANCHOR - Vector2(0.0, roundf(absf(sin(t * 10.0))))
	if absf(to.x) > 0.5:
		s.flip_h = to.x < 0.0
	if to.length() <= step_len:
		s.position = target
		s.offset = -FRAME_ANCHOR
		return true
	s.position += to.normalized() * step_len
	return false


## Hops straight onto the seat: the customer becomes a child of the stand's sprite, so it moves
## (and disappears) with the stand.
func _sit_down(c: Dictionary, s: Sprite2D) -> void:
	var item: Sprite2D = c["item"]
	var off := seat_offset(_seat(c))
	s.get_parent().remove_child(s)
	item.add_child(s)
	s.position = off
	s.offset = -FRAME_ANCHOR
	s.flip_h = off.x > 0.0  # Face in towards the table.
	s.frame = int(c["variant"]) * COLUMNS + (SIT if float(_seat(c)[2]) > 0.0 else STAND)
	c["state"] = "drink"
	c["t"] = 0.0


func _leave(c: Dictionary, from_local: Vector2) -> void:
	var s: Sprite2D = c["sprite"]
	if s.get_parent() != _board.get_items_layer():
		s.get_parent().remove_child(s)
		_board.get_items_layer().add_child(s)
	s.position = from_local
	s.frame = int(c["variant"]) * COLUMNS + STAND
	c["state"] = "leave"
	c["t"] = 0.0
