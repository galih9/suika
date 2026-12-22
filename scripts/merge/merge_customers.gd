class_name MergeCustomers
extends Node

## Juice Stand customers for Merge Mode. Little cats jump out of Bush items (the bush rustles),
## walk to a free seat (a stool or a spot on the ground) at any stand, sit down, drink, pay cash,
## then walk back and jump into a bush.
## Poses come from assets/merge/cats.png, which can be edited by hand: 12 columns x 5 cats of
## 24x20 frames (see tools/generate_merge_assets.gd): a 4-step walk towards the viewer, a 4-step
## walk away, stand, stand + drink, sit, sit + drink. Frames face right and are mirrored for left.
## (The earlier human sheet, customers.png, has a different layout and isn't used any more.)
## After paying, a cat may stop at a free Bench for a nap or at a Fountain for a drink before
## going home (columns 12 asleep and 13 drinking water).
## Customers aren't saved: they only come by while Merge Mode is open.

## A customer finished their juice. local_pos is in MergeBoard-local pixels.
signal paid(amount: int, local_pos: Vector2)

const SHEET := preload("res://assets/merge/cats.png")
## More poses for the same cats (sitting down, sipping, licking a paw...), and the things they
## have in front of them. Same frame size and layout; see tools/generate_merge_assets.gd.
const ACTIONS := preload("res://assets/merge/cat_actions.png")
const PROPS := preload("res://assets/merge/cat_props.png")
const MEALS := preload("res://assets/merge/cat_meals.png")
const PROP_COLUMNS := 23
## Columns of cat_props.png: a cup (3 frames), the skewers (4 each) and the fruits (3 each).
const CUP := 0
const CUP_FRAMES := 3
const SKEWER := 3
const SKEWER_KINDS := 2
const SKEWER_FRAMES := 4
const FRUIT := 11
const FRUIT_KINDS := 4
const FRUIT_FRAMES := 3
const COLUMNS := 14  # Of both cat sheets.
const VARIANTS := 5
const WALK_FRONT := 0  # 4 frames, walking down the screen.
const WALK_BACK := 4  # 4 frames, walking up the screen.
const STAND := 8
const STAND_DRINK := 9
const SIT := 10  # 9-11 are the older drinking poses; cat_actions.png has the ones used now.
const SIT_DRINK := 11
const SLEEP := 12
const DRINK_WATER := 13
# Columns of cat_actions.png.
const CROUCH := 0
const SITTING := 1
const TAIL_OUT := 2
const TAIL_UP := 3
const BLINK := 4
const EAR_FLICK := 5
const LEAN_IN := 6
const SIP := 7
const PAW_UP := 8
const LICK_1 := 9
const LICK_2 := 10
const LOOK_DOWN := 11
const YAWN := 12
const SMILE := 13
# Columns of cat_meals.png.
const HOLD := 0
const HOLD_TAIL_OUT := 1
const HOLD_TAIL_UP := 2
const HOLD_BLINK := 3
const BITE := 4
const CHEW_1 := 5
const CHEW_2 := 6
const SNIFF_1 := 7
const SNIFF_2 := 8
const REACH_1 := 9
const REACH_2 := 10
## Places to rest on the way home: [u, v, z, ground u, ground v] in iso units from the item's
## footprint centre (z > 0: up on the seat, asleep; 0: standing at the water, drinking).
const REST_SPOTS := {
	MergeBoard.BENCH: [[0.0, -0.3, 5.0, 0.0, 3.5]],
	MergeBoard.FOUNTAIN: [[8.0, 1.0, 0.0, 8.0, 1.0], [1.0, 8.0, 0.0, 1.0, 8.0]],
}
const REST_CHANCE := 0.6
const REST_TIME := 7.0
const WALK_FPS := 8.0
const FRAME_ANCHOR := Vector2(12.0, 17.0)  # Feet (or seat) pixel of a frame.

const WALK_SPEED := 24.0  # Board pixels per second.
const DRINK_TIME := 8.0
const SIT_TIME := 0.35  # Getting onto the seat, and the crouch before leaving it.
const SEAT_HOP := 5.0  # How high a cat jumps to get up on a stool.
const CUP_TIME := 6.0  # When the cup is empty; the rest of the visit is for cleaning up.
const GROOM_CHANCE := 0.5
const IDLE_STEP := 0.15
## What a seated cat does between sips, IDLE_STEP seconds a pose.
const IDLE_POSES := [
	[TAIL_OUT, TAIL_UP, TAIL_UP, TAIL_OUT, SITTING, BLINK],
	[SITTING, SITTING, EAR_FLICK, SITTING, EAR_FLICK, SITTING],
	[SITTING, BLINK, SITTING, TAIL_OUT, TAIL_UP, TAIL_OUT],
]
## Holding food between bites, IDLE_STEP seconds a pose.
const HOLD_POSES := [
	[HOLD, HOLD_BLINK, HOLD],
	[HOLD_TAIL_OUT, HOLD_TAIL_UP, HOLD_TAIL_OUT],
]
const BITE_TIME := 0.3
const SERVE_TIME := 1.4  # When a Grill Stall cat gets its skewer.
const SNIFF_TIME := 1.2  # A Fruit Shop cat sniffs the display, then reaches up until PICK_TIME.
const PICK_TIME := 2.0
const LICKS := [PAW_UP, LICK_1, LICK_2, LICK_1, LICK_2, LICK_1, LICK_2, PAW_UP]
const CONTENT := [SMILE, SMILE, SITTING, TAIL_OUT, YAWN, YAWN, BLINK, SITTING]
const SPAWN_EVERY := 8.0  # Seconds between customers for one bush; more bushes, more customers.
const MIN_SPAWN_GAP := 1.5
const MAX_CUSTOMERS := 16
## Jumping out of / into a bush.
const HOP_TIME := 0.45
const HOP_HEIGHT := 14.0
const HOP_LAND := 9.0  # How far in front of the bush a customer lands (board px, towards the viewer).
const LEAF_COLORS := [Color("#5CBF4A"), Color("#8DDB69"), Color("#3E9A3A")]

## Where customers go at each Juice Stand tier, in the item art's iso units (see
## tools/generate_merge_assets.gd): u, v from the footprint centre, z = seat height in px
## (0 = standing on the ground). Seats high up (the Juice Store terrace) are reached from the door.
const SEATS := [
	[[-0.5, 5.5, 0.0]],  # Juice Table: one standing spot.
	[[-0.5, 5.5, 0.0]],  # Juice Cart.
	[[-0.5, 5.5, 0.0]],  # Juice Stand.
	[[4.5, -3.0, 9.0], [-3.0, 4.5, 9.0]],  # Juice Corner: its two stools.
	[[-4.5, 4.0, 9.0], [5.0, 8.0, 0.0]],  # Juice Bar: the stool, and the floor in front of the table.
	[[-0.5, -4.5, 33.0], [-4.5, -0.5, 33.0], [1.0, 4.5, 33.0], [4.5, 1.0, 33.0]],  # Juice Store terrace.
]
const DOOR := Vector2(0.75, 8.5)  # Juice Store door, for the terrace seats.
## Dojo: up to 4 customers at a time walk up to the door (z = -1 marks "goes inside"), vanish
## into the building, train for a while, then come back out and pay.
const DOJO_SPOTS := [[-0.5, 8.0, -1.0], [0.5, 8.5, -1.0], [-1.0, 9.0, -1.0], [1.0, 9.0, -1.0]]
const DOJO_DOOR := Vector2(0.0, 6.0)  # Where they step in (on the wall, behind the spots).
const TRAIN_TIME := 10.0
## Grill Stall: its two stools in front of the grill counter (see _make_grill in the generator).
const GRILL_SEATS := [[-4.0, 4.5, 9.0], [4.0, 4.5, 9.0]]
## Fruit Shop: customers stand at the front to pick fruit. One at the crate, two along the glass
## counter (2x1, so u reaches -8..8), three in front of the stall's display (see _make_fruit_*).
const FRUIT_SPOTS := [
	[[-0.5, 5.5, 0.0]],
	[[-4.0, 6.0, 0.0], [4.0, 6.0, 0.0]],
	[[-5.0, 5.0, 0.0], [0.5, 5.5, 0.0], [5.5, 5.0, 0.0]],
]

var _board: MergeBoard
var _customers: Array[Dictionary] = []
var _spawn_timer := 2.0
var _carry := 0.0  # Fractions of cash from juice bonuses, paid once they add up to 1.


func setup(board: MergeBoard) -> void:
	_board = board


## Cash a customer pays after drinking at this Juice Stand tier.
static func pay_for(item_id: int) -> int:
	if MergeBoard.is_grill(item_id):
		return Economy.GRILL_PAY
	if MergeBoard.is_fruit_shop(item_id):
		return Economy.FRUIT_PAY[clampi(MergeBoard.tier_of(item_id), 0, Economy.FRUIT_PAY.size() - 1)]
	if MergeBoard.is_dojo(item_id):
		return Economy.DOJO_PAY[clampi(MergeBoard.tier_of(item_id), 0, Economy.DOJO_PAY.size() - 1)]
	return Economy.customer_pay(MergeBoard.tier_of(item_id))


static func seats_for(item_id: int) -> Array:
	if MergeBoard.is_dojo(item_id):
		return DOJO_SPOTS
	if MergeBoard.is_grill(item_id):
		return GRILL_SEATS
	if MergeBoard.is_fruit_shop(item_id):
		return FRUIT_SPOTS[clampi(MergeBoard.tier_of(item_id), 0, FRUIT_SPOTS.size() - 1)]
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
		var bushes: int = _bushes().size()
		_spawn_timer = maxf(MIN_SPAWN_GAP, SPAWN_EVERY / float(maxi(bushes, 1)) / _toilet_boost()) * randf_range(0.8, 1.2)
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
	# Toilets in range make a stand more likely to be picked.
	var total := 0.0
	for s in spots:
		total += _board.customer_weight(_board.anchor_of(s[0]))
	var roll := randf() * total
	var spot: Array = spots[spots.size() - 1]
	for s in spots:
		roll -= _board.customer_weight(_board.anchor_of(s[0]))
		if roll <= 0.0:
			spot = s
			break
	var item: Sprite2D = spot[0]
	var bush := _nearest(bushes, item.position)
	var sprite := Sprite2D.new()
	sprite.texture = SHEET
	sprite.hframes = COLUMNS
	sprite.vframes = VARIANTS
	sprite.centered = false
	sprite.offset = -FRAME_ANCHOR
	var variant := randi() % VARIANTS
	sprite.frame = variant * COLUMNS + STAND
	# Starts just behind the bush (hidden by its leaves), then jumps out over the front.
	var from := bush.position - Vector2(0.0, 1.0)
	var to := bush.position + Vector2(randf_range(-8.0, 8.0), HOP_LAND)
	sprite.position = from
	sprite.scale = Vector2(0.5, 0.5)
	sprite.flip_h = to.x < from.x
	_board.get_items_layer().add_child(sprite)
	_customers.append({
		"sprite": sprite, "item": item, "seat": spot[1], "variant": variant,
		"state": "hop_out", "t": 0.0, "home": bush.position, "from": from, "to": to,
	})
	_rustle(bush)
	return true


## Customers come this much faster overall: the average toilet bonus over the Juice Stands.
func _toilet_boost() -> float:
	var sum := 0.0
	var n := 0
	for item in _board.get_item_sprites():
		if MergeBoard.is_juice_stand(int(item.get_meta("level"))):
			sum += _board.customer_weight(_board.anchor_of(item))
			n += 1
	return sum / float(n) if n > 0 else 1.0


func _bushes() -> Array[Sprite2D]:
	var out: Array[Sprite2D] = []
	for item in _board.get_item_sprites():
		if int(item.get_meta("level")) == MergeBoard.BUSH:
			out.append(item)
	return out


func _nearest(bushes: Array[Sprite2D], to: Vector2) -> Sprite2D:
	var best := bushes[0]
	for b in bushes:
		if b.position.distance_squared_to(to) < best.position.distance_squared_to(to):
			best = b
	return best


## Shakes a bush and throws a few leaves, as if someone just jumped through it.
func _rustle(bush: Sprite2D) -> void:
	if not is_instance_valid(bush) or bush.z_index > 0:  # Leave a dragged bush alone.
		return
	var tw := bush.create_tween()
	tw.tween_property(bush, "scale", Vector2(1.12, 0.88), 0.06)
	tw.tween_property(bush, "scale", Vector2(0.94, 1.07), 0.08)
	tw.tween_property(bush, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	for i in range(4):
		var leaf := Sprite2D.new()
		leaf.texture = _leaf_texture()
		leaf.modulate = LEAF_COLORS[i % LEAF_COLORS.size()]
		leaf.position = bush.position + Vector2(randf_range(-7.0, 7.0), randf_range(-14.0, -6.0))
		leaf.z_index = 5
		_board.add_child(leaf)
		var drift := Vector2(randf_range(-10.0, 10.0), randf_range(-8.0, -3.0))
		var lt := leaf.create_tween().set_parallel(true)
		lt.tween_property(leaf, "position", leaf.position + drift, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		lt.tween_property(leaf, "position:y", leaf.position.y + drift.y + 8.0, 0.25).set_delay(0.35)
		lt.tween_property(leaf, "modulate:a", 0.0, 0.25).set_delay(0.35)
		lt.chain().tween_callback(leaf.queue_free)


static var _leaf_tex: Texture2D


static func _leaf_texture() -> Texture2D:
	if _leaf_tex == null:
		var img := Image.create(2, 1, false, Image.FORMAT_RGBA8)
		img.fill(Color.WHITE)
		_leaf_tex = ImageTexture.create_from_image(img)
	return _leaf_tex


## Places a hopping customer t (0..1) of the way along its jump, high in the middle.
## While on the bush's side of the jump (first half out, second half in) the customer is sorted just
## behind the bush, so its leaves cover them; only the drawn position moves forward.
func _hop(s: Sprite2D, c: Dictionary, t: float) -> void:
	var from: Vector2 = c["from"]
	var to: Vector2 = c["to"]
	var at := from.lerp(to, t)
	var going_out := String(c["state"]) == "hop_out"
	var in_bush := t < 0.5 if going_out else t > 0.5
	var sort_y := (from.y if going_out else to.y) if in_bush else at.y
	s.position = Vector2(at.x, sort_y)
	s.offset = -FRAME_ANCHOR + Vector2(0.0, roundf(at.y - sort_y - sin(t * PI) * HOP_HEIGHT))


func _rest_taken(item: Sprite2D, spot: int) -> bool:
	for c in _customers:
		if c.get("rest_item") == item and int(c.get("rest_spot", -1)) == spot and ["to_rest", "rest"].has(c["state"]):
			return true
	return false


## A free bench seat or fountain spot near `from` (board-local), as [item, spot], or [].
func _free_rest_spot(from: Vector2) -> Array:
	var best: Array = []
	var best_d := INF
	for item in _board.get_item_sprites():
		var id := int(item.get_meta("level"))
		if not REST_SPOTS.has(id) or item.z_index > 0:
			continue
		var spots: Array = REST_SPOTS[id]
		for i in range(spots.size()):
			if _rest_taken(item, i):
				continue
			var d: float = (item as Sprite2D).position.distance_squared_to(from)
			if d < best_d:
				best_d = d
				best = [item, i]
	return best


func _rest_ok(c: Dictionary) -> bool:
	var item: Variant = c.get("rest_item")
	return is_instance_valid(item) and not (item as Node).is_queued_for_deletion() 		and REST_SPOTS.has(int((item as Sprite2D).get_meta("level"))) and (item as Sprite2D).z_index == 0


func _rest_spot(c: Dictionary) -> Array:
	return REST_SPOTS[int((c["rest_item"] as Sprite2D).get_meta("level"))][int(c["rest_spot"])]


static func _iso(u: float, v: float, z: float = 0.0) -> Vector2:
	return Vector2(2.0 * u - 2.0 * v, u + v - z)


## How many cats are napping on a bench or drinking at a fountain right now.
func resting_count() -> int:
	var n := 0
	for c in _customers:
		if String(c["state"]) == "rest":
			n += 1
	return n


func _is_taken(item: Sprite2D, seat: int) -> bool:
	for c in _customers:
		if c["item"] == item and int(c["seat"]) == seat and ["hop_out", "walk_in", "drink", "inside"].has(c["state"]):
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
		"hop_out":
			var t := minf(float(c["t"]) / HOP_TIME, 1.0)
			_hop(s, c, t)
			var grow := minf(t / 0.35, 1.0)
			s.scale = Vector2.ONE * lerpf(0.5, 1.0, grow)
			if t >= 1.0:
				s.offset = -FRAME_ANCHOR
				s.scale = Vector2(1.25, 0.75)  # Squash on landing.
				s.create_tween().tween_property(s, "scale", Vector2.ONE, 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				c["state"] = "walk_in"
				c["t"] = 0.0
		"hop_in":
			var t := minf(float(c["t"]) / HOP_TIME, 1.0)
			_hop(s, c, t)
			s.scale = Vector2.ONE * lerpf(1.0, 0.5, maxf(0.0, (t - 0.6) / 0.4))
			if t >= 1.0:
				_customers.erase(c)
				var bush: Variant = c.get("bush")
				if is_instance_valid(bush):
					_rustle(bush)
				s.queue_free()
		"walk_in":
			if not _item_ok(c):
				_leave(c, s.position)
				return
			var item: Sprite2D = c["item"]
			var target := item.position + seat_ground(_seat(c))
			if _follow(c, s, target, delta):
				if float(_seat(c)[2]) < 0.0:
					_go_inside(c, s)
				else:
					_sit_down(c, s)
		"inside":
			# Training in the Dojo, out of sight. Comes back out to pay (or right away if the
			# Dojo was moved or merged).
			var item_ok := _item_ok(c)
			if item_ok and float(c["t"]) < TRAIN_TIME:
				return
			var door: Vector2 = c["door"]
			if item_ok:
				var dojo: Sprite2D = c["item"]
				door = dojo.position + seat_ground(_seat(c))
				var amount := pay_for(int(dojo.get_meta("level")))
				SaveManager.add_cash(amount)
				paid.emit(amount, door - Vector2(0.0, 18.0))
			s.visible = true
			s.modulate.a = 0.0
			s.create_tween().tween_property(s, "modulate:a", 1.0, 0.3)
			_leave(c, door)
		"drink":
			if not _item_ok(c):
				_customers.erase(c)
				return
			var t := float(c["t"])
			_animate_seated(c, s, t)
			if t >= DRINK_TIME:
				var item: Sprite2D = c["item"]
				# Cherry trees and trash cans in range make each juice worth more; the fraction
				# carries over so small bonuses still add up.
				var worth := float(pay_for(int(item.get_meta("level")))) * _board.juice_multiplier(_board.anchor_of(item)) + _carry
				var amount := floori(worth)
				_carry = worth - float(amount)
				var at := item.position + seat_offset(_seat(c))
				SaveManager.add_cash(amount)
				paid.emit(amount, at - Vector2(0.0, 18.0))
				_leave(c, item.position + seat_ground(_seat(c)))
				_maybe_rest(c)
		"to_rest":
			if not _rest_ok(c):
				c["state"] = "leave"
				return
			var item: Sprite2D = c["rest_item"]
			var spot := _rest_spot(c)
			if _follow(c, s, item.position + _iso(spot[3], spot[4]), delta):
				_settle_rest(c, s)
		"rest":
			var t := float(c["t"])
			if not _rest_ok(c) or t >= float(c.get("rest_time", REST_TIME)):
				var back: Vector2 = s.global_position
				var ground := s.position
				if _rest_ok(c):
					var spot := _rest_spot(c)
					ground = (c["rest_item"] as Sprite2D).position + _iso(spot[3], spot[4])
				else:
					ground = _board.get_items_layer().to_local(back)
				_leave(c, ground)
				return
			if float(_rest_spot(c)[2]) > 0.0:
				# Napping: breathe in and out.
				s.scale = Vector2(1.0 + 0.04 * sin(t * 2.5), 1.0 - 0.04 * sin(t * 2.5))
			else:
				var lapping := fmod(t, 1.6) > 0.5
				s.frame = int(c["variant"]) * COLUMNS + (DRINK_WATER if lapping else STAND)
		"leave":
			# Walk to just in front of the nearest bush, then jump into it.
			var bushes := _bushes()
			var bush: Sprite2D = _nearest(bushes, s.position) if not bushes.is_empty() else null
			var home: Vector2 = bush.position if bush != null else c["home"]
			if _follow(c, s, home + Vector2(0.0, HOP_LAND), delta):
				c["state"] = "hop_in"
				c["t"] = 0.0
				c["from"] = s.position
				c["to"] = home - Vector2(0.0, 1.0)
				c["bush"] = bush
				s.flip_h = false


## Walks along the board's route to target (pathways first, see MergeBoard.walk_route), working it
## out again whenever the target changes. Returns true on arrival.
func _follow(c: Dictionary, s: Sprite2D, target: Vector2, delta: float) -> bool:
	if not c.has("route") or not (c["route_to"] as Vector2).is_equal_approx(target):
		c["route"] = _board.walk_route(s.position, target)
		c["route_to"] = target
	var route: Array = c["route"]
	if route.is_empty():
		return true
	if _walk(s, route[0], delta, float(c["t"])):
		route.pop_front()
		return route.is_empty()
	return false


## Moves a walking cat towards target, stepping through its walk cycle and facing the way it
## goes (towards the viewer or away, mirrored for left). Returns true on arrival.
func _walk(s: Sprite2D, target: Vector2, delta: float, t: float) -> bool:
	var to := target - s.position
	var step_len := WALK_SPEED * delta
	s.offset = -FRAME_ANCHOR
	if absf(to.x) > 0.5:
		s.flip_h = to.x < 0.0
	var row := s.frame / COLUMNS
	var cycle := WALK_BACK if to.y < -0.3 else WALK_FRONT
	s.frame = row * COLUMNS + cycle + int(t * WALK_FPS) % 4
	if to.length() <= step_len:
		s.position = target
		s.frame = row * COLUMNS + STAND
		return true
	s.position += to.normalized() * step_len
	return false


## Steps through the Dojo door and fades out of sight.
func _go_inside(c: Dictionary, s: Sprite2D) -> void:
	var item: Sprite2D = c["item"]
	var door := item.position + Vector2(2.0 * DOJO_DOOR.x - 2.0 * DOJO_DOOR.y, DOJO_DOOR.x + DOJO_DOOR.y)
	c["state"] = "inside"
	c["t"] = 0.0
	c["door"] = s.position
	s.offset = -FRAME_ANCHOR
	s.flip_h = false
	var tw := s.create_tween().set_parallel(true)
	tw.tween_property(s, "position", s.position.lerp(door, 0.6), 0.35)
	tw.tween_property(s, "modulate:a", 0.0, 0.35)
	tw.chain().tween_callback(func() -> void: s.visible = false)


## Takes the seat, on a stool or on the ground: the customer becomes a child of the stand's sprite,
## so it moves (and disappears) with the stand. _animate_seated does the rest.
func _sit_down(c: Dictionary, s: Sprite2D) -> void:
	var item: Sprite2D = c["item"]
	s.get_parent().remove_child(s)
	item.add_child(s)
	s.offset = -FRAME_ANCHOR
	s.flip_h = seat_offset(_seat(c)).x > 0.0  # Face in towards the table.
	var prop := Sprite2D.new()
	prop.texture = PROPS
	prop.hframes = PROP_COLUMNS
	prop.centered = false
	prop.offset = -FRAME_ANCHOR
	prop.flip_h = s.flip_h
	prop.visible = false
	s.add_child(prop)
	c["prop"] = prop
	c["groom"] = randf() < GROOM_CHANCE
	c["idle"] = randi() % IDLE_POSES.size()  # So cats side by side don't move in step.
	c["food"] = randi()  # Which skewer or fruit it gets.
	c["state"] = "drink"
	c["t"] = 0.0
	_animate_seated(c, s, 0.0)


## Shows a seated cat t seconds into its visit: getting onto the seat, having its juice,
## skewer or fruit, cleaning up.
func _animate_seated(c: Dictionary, s: Sprite2D, t: float) -> void:
	var seat := _seat(c)
	var to := seat_offset(seat)
	var k := clampf(t / SIT_TIME, 0.0, 1.0)
	if float(seat[2]) > 20.0:
		s.position = to  # Up on the terrace: it came up the stairs inside.
	else:
		var hop := SEAT_HOP if float(seat[2]) > 4.0 else 0.0
		s.position = (seat_ground(seat).lerp(to, k) - Vector2(0.0, sin(k * PI) * hop)).round() if k < 1.0 else to
	var id := int((c["item"] as Sprite2D).get_meta("level"))
	var idle := int(c["idle"])
	var groom := bool(c["groom"])
	var food := int(c["food"])
	var prop: Sprite2D = c["prop"]
	prop.offset = -FRAME_ANCHOR
	var pose: Array
	var first := CUP  # Column of the untouched food.
	if MergeBoard.is_grill(id):
		pose = grill_pose(t, idle, groom)
		first = SKEWER + (food % SKEWER_KINDS) * SKEWER_FRAMES
		if pose[0] == MEALS and int(pose[1]) == BITE:
			prop.offset.y += 5.0 - 3.0 * float(pose[2])  # The next piece goes to the mouth.
	elif MergeBoard.is_fruit_shop(id):
		pose = fruit_pose(t, idle, groom)
		first = FRUIT + (food % FRUIT_KINDS) * FRUIT_FRAMES
		prop.offset.x += float(maxi(int(pose[2]), 0)) * (1.0 if s.flip_h else -1.0)  # Up to the mouth.
	else:
		pose = [ACTIONS] + seated_pose(t, idle, groom)
	s.texture = pose[0]
	s.frame = int(c["variant"]) * COLUMNS + int(pose[1])
	prop.visible = int(pose[2]) >= 0
	if prop.visible:
		prop.frame = first + int(pose[2])


## The end of every visit: licking a paw or looking pleased, then getting up.
static func _finish_pose(t: float, groom: bool) -> int:
	if t > DRINK_TIME - SIT_TIME:
		return CROUCH
	var clean: Array = LICKS if groom else CONTENT
	return clean[mini(int((t - CUP_TIME) / 0.2), clean.size() - 1)]


## Three bites between `from` and CUP_TIME, each one holding, biting, then chewing.
## Returns [MEALS, column, bites taken].
static func _eating_pose(t: float, from: float, idle: int) -> Array:
	var round_time := (CUP_TIME - from) / 3.0
	var turn := clampi(int((t - from) / round_time), 0, 2)
	var into := t - from - float(turn) * round_time
	var hold: Array = HOLD_POSES[(idle + turn) % HOLD_POSES.size()]
	var hold_time := float(hold.size()) * IDLE_STEP
	if into < hold_time:
		return [MEALS, hold[mini(int(into / IDLE_STEP), hold.size() - 1)], turn]
	if into < hold_time + BITE_TIME:
		return [MEALS, BITE, turn]
	return [MEALS, CHEW_1 if fmod(into - hold_time - BITE_TIME, 0.36) < 0.18 else CHEW_2, turn + 1]


## [sheet, column, bites taken or -1 for no food] for a Grill Stall cat: it watches the grill,
## gets a skewer and eats it a piece at a time, down to the bare stick.
static func grill_pose(t: float, idle: int, groom: bool) -> Array:
	if t < SIT_TIME:
		return [ACTIONS, CROUCH, -1]
	if t >= CUP_TIME:
		return [ACTIONS, _finish_pose(t, groom), -1]
	if t < SERVE_TIME:
		var poses: Array = IDLE_POSES[idle % IDLE_POSES.size()]
		return [ACTIONS, poses[mini(int((t - SIT_TIME) / IDLE_STEP), poses.size() - 1)], -1]
	return _eating_pose(t, SERVE_TIME, idle)


## The same for a Fruit Shop cat: it sniffs the display, stretches up to pick a fruit, then sits
## down and eats it.
static func fruit_pose(t: float, idle: int, groom: bool) -> Array:
	if t < SNIFF_TIME:
		return [MEALS, SNIFF_1 if fmod(t, 0.5) < 0.25 else SNIFF_2, -1]
	if t < PICK_TIME:
		return [MEALS, REACH_1 if fmod(t - SNIFF_TIME, 0.4) < 0.2 else REACH_2, -1]
	if t < PICK_TIME + SIT_TIME:
		return [ACTIONS, CROUCH, -1]
	if t >= CUP_TIME:
		return [ACTIONS, _finish_pose(t, groom), -1]
	var pose := _eating_pose(t, PICK_TIME + SIT_TIME, idle)
	if int(pose[2]) >= FRUIT_FRAMES:
		pose[2] = -1  # Nothing is left after the last bite.
	return pose


## [cat_actions column, cup column or -1 for no cup] for a cat t seconds into its visit.
static func seated_pose(t: float, idle: int, groom: bool) -> Array:
	if t < SIT_TIME:
		return [CROUCH, -1]
	if t >= CUP_TIME:
		return [_finish_pose(t, groom), -1]
	# Three rounds of looking about and then taking a sip; the cup empties as they go.
	var drinking := t - SIT_TIME
	var round_time := (CUP_TIME - SIT_TIME) / 3.0
	var turn := mini(int(drinking / round_time), 2)
	var into := drinking - float(turn) * round_time
	var poses: Array = IDLE_POSES[(idle + turn) % IDLE_POSES.size()]
	var look := float(poses.size()) * IDLE_STEP
	if into < look:
		return [poses[int(into / IDLE_STEP)], turn]
	var left := round_time - into
	if into < look + 0.12 or left < 0.12:
		return [LEAN_IN, turn]
	return [SIP if fmod(into - look, 0.5) < 0.34 else LEAN_IN, turn]


## Sometimes a cat heading home stops at a free bench or fountain first.
func _maybe_rest(c: Dictionary, chance: float = REST_CHANCE) -> void:
	if randf() >= chance:
		return
	var s: Sprite2D = c["sprite"]
	var spot := _free_rest_spot(s.position)
	if spot.is_empty():
		return
	c["state"] = "to_rest"
	c["rest_item"] = spot[0]
	c["rest_spot"] = spot[1]
	c["rest_time"] = REST_TIME * randf_range(0.8, 1.3)
	c["t"] = 0.0


## Arrives at a bench (hops up and curls up, moving with the bench) or a fountain (stands at the
## water's edge facing in, and laps).
func _settle_rest(c: Dictionary, s: Sprite2D) -> void:
	var item: Sprite2D = c["rest_item"]
	var spot := _rest_spot(c)
	c["state"] = "rest"
	c["t"] = 0.0
	s.offset = -FRAME_ANCHOR
	if float(spot[2]) > 0.0:
		s.get_parent().remove_child(s)
		item.add_child(s)
		s.position = _iso(spot[0], spot[1], spot[2]) + Vector2(0.0, 2.0)
		s.flip_h = randf() < 0.5
		s.frame = int(c["variant"]) * COLUMNS + SLEEP
	else:
		s.flip_h = _iso(spot[0], spot[1]).x > 0.0  # Face in towards the water.
		s.frame = int(c["variant"]) * COLUMNS + DRINK_WATER


func _leave(c: Dictionary, from_local: Vector2) -> void:
	var s: Sprite2D = c["sprite"]
	if s.get_parent() != _board.get_items_layer():
		s.get_parent().remove_child(s)
		_board.get_items_layer().add_child(s)
	var prop: Variant = c.get("prop")
	if is_instance_valid(prop):
		(prop as Node).queue_free()
	c.erase("prop")
	s.position = from_local
	s.scale = Vector2.ONE
	s.texture = SHEET
	s.frame = int(c["variant"]) * COLUMNS + STAND
	c["state"] = "leave"
	c["t"] = 0.0
