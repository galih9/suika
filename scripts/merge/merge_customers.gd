class_name MergeCustomers
extends Node

## Juice Stand customers for Merge Mode. Little cats jump out of Bush items (the bush rustles),
## walk to a free seat (a stool or a spot on the ground) at any stand, sit down, drink, pay cash,
## then walk back and jump into a bush.
## Poses come from assets/merge/cats.png, which can be edited by hand: 12 columns x 5 cats of
## 24x20 frames (see tools/generate_merge_assets.gd): a 4-step walk towards the viewer, a 4-step
## walk away, stand, stand + drink, sit, sit + drink. Frames face right and are mirrored for left.
## (The earlier human sheet, customers.png, has a different layout and isn't used any more.)
## After paying, a cat may stop on its way home: a nap on a Bench or under a Cherry Tree, a drink
## at a Fountain or from a Vending Machine, a go at the fish in a Pond, or a butterfly to chase at
## a Flowerbed (see REST_SPOTS and rest_pose), a ride from the Boat Shop (see MergeBoats) or a swim from the
## Lifebuoy Ring Center, whose life rings also let cats cross water (see MergeRings). Cat furniture gives it more to do: climbing the Cat
## Tree, dancing by the Speaker, toasting marshmallows at the Campfire... (see fun_pose).
## Now and then one goes to play on an empty land of sand instead (see MergeSand).
## Customers aren't saved: they only come by while Merge Mode is open. What they would have paid in the
## meantime is worked out by MergeAway.

## A customer finished their juice. local_pos is in MergeBoard-local pixels.
signal paid(amount: int, local_pos: Vector2)
## A customer paid double, thanks to a Lucky Cat.
signal lucky(local_pos: Vector2)

const SHEET := preload("res://assets/merge/cats.png")
## More poses for the same cats (sitting down, sipping, licking a paw...), and the things they
## have in front of them. Same frame size and layout; see tools/generate_merge_assets.gd.
const ACTIONS := preload("res://assets/merge/cat_actions.png")
const PROPS := preload("res://assets/merge/cat_props.png")
const MEALS := preload("res://assets/merge/cat_meals.png")
const PLAY := preload("res://assets/merge/cat_play.png")
const FUN := preload("res://assets/merge/cat_fun.png")
## Every one of these sheets once more for each winter look (a jumper, a Santa hat, or both), one below the
## other in this order. See tools/generate_ski_assets.gd.
const OUTFITS := preload("res://assets/merge/cat_outfits.png")
const WARDROBE: Array[Texture2D] = [SHEET, ACTIONS, MEALS, PLAY, ORCHARD_CATS, FUN]
const LOOKS := 3
const DRESS_CHANCE := 0.6  # That a cat near the Skiing Resort puts something warm on.
## The sheets of WARDROBE once more in what cats buy at the Desert Cat Empire (a head scarf, a shemagh, a fez or a
## pharaoh's mask), one below the other in this order. Frames are HAT_ROOM rows taller, for what goes on top. See
## tools/desert_empire/headwear.py.
const HEADWEAR := preload("res://assets/merge/cat_headwear.png")
const HATS := 4
const HAT_ROOM := 6.0
## The same in what they come out of the Haunted Cat Manor in: a pumpkin head, Dracula's cape or Frankenstein's bandage. Their numbers
## follow the HATS. See tools/haunted_manor/costumes.py.
const COSTUME_CATS := preload("res://assets/merge/cat_costumes.png")
const COSTUMES := 3
## And in what they come out of the Grand Summer Tournament in: a straw hat, a cap or a sun hat, each with sunglasses. Their numbers
## follow the COSTUMES. See tools/summer_tournament/export.py.
const SUMMER_CATS := preload("res://assets/merge/cat_summer.png")
const SUMMER_HAT := HATS + COSTUMES
const SUMMER_HATS := 3
const FUN_PROPS := preload("res://assets/merge/cat_fun_props.png")
const FUN_PROP_COLUMNS := 3  # A marshmallow: white, toasted, half eaten.
const RECORD_PROPS := preload("res://assets/merge/record_props.png")
const RECORD_KINDS := 4  # A record in a sleeve of each colour, a frame each.
const GUITAR_PROPS := preload("res://assets/merge/guitar_props.png")
const GUITAR_KINDS := 4  # A small guitar in each colour, a frame each.
const PLUSH_PROPS := preload("res://assets/merge/booth_props.png")
const PLUSH_KINDS := 4  # A plush cat in each colour, a frame each.
const SHOP_PROPS := preload("res://assets/merge/shop_props.png")  # What cats get at the buildings with a "gift" in GameShops.
const SHOP_PROP_COLUMNS := 18
const GIFT_KINDS := 3  # In a row, for each of those buildings.
const ORCHARD_CATS := preload("res://assets/merge/cat_orchard.png")
const ORCHARD_PROPS := preload("res://assets/merge/orchard_props.png")
const ORCHARD_PROP_COLUMNS := 4
const BAKERY_PROPS := preload("res://assets/merge/bakery_props.png")
const BAKERY_PROP_COLUMNS := 9  # 3 kinds of cake, 3 frames each.
const CAFE_PROPS := preload("res://assets/merge/cafe_props.png")
const CAFE_PROP_COLUMNS := 6  # A mug of coffee and a glass of strawberry milk, 3 frames each.
const CAKE_KINDS := 3
const CAKE_FRAMES := 3
const PROP_COLUMNS := 39
## Columns of cat_props.png: a cup (3 frames), the skewers (4 each) and the fruits (3 each).
const CUP := 0
const CUP_FRAMES := 3
const SKEWER := 3
const SKEWER_KINDS := 2
const SKEWER_FRAMES := 4
const FRUIT := 11
const FRUIT_KINDS := 4
const FRUIT_FRAMES := 3
const CAN := 23  # 2 frames each (held, tipped up) for the 3 vending machines.
const BUTTERFLY := 29  # 2 frames each (wings open, shut) in 3 colours.
const BUTTERFLY_KINDS := 3
const ZZ := 35  # 2 frames.
const SPLASH := 37  # 2 frames.
const COLUMNS := 14  # Of both cat sheets.
const VARIANTS := 5
const WALK_FRONT := 0  # 4 frames, walking down the screen.
const WALK_BACK := 4  # 4 frames, walking up the screen.
const STAND := 8
const STAND_DRINK := 9
const SIT := 10  # 9-11 are the older drinking poses; cat_actions.png has the ones used now.
const SIT_DRINK := 11
const SLEEP := 12  # 12 and 13: older too, cat_play.png has the ones used now.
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
# Columns of cat_play.png.
const SLEEP_1 := 0
const SLEEP_2 := 1
const STRETCH_1 := 2
const STRETCH_2 := 3
const STALK_1 := 4
const STALK_2 := 5
const LEAP := 6
const BAT_1 := 7
const BAT_2 := 8
const LAP_1 := 9
const LAP_2 := 10
const LIP_LICK := 11
const LOOK_UP := 12
const ROLL := 13
# Columns of cat_orchard.png, plus 4 with an apple in the basket and 8 with a full one.
const CATCH_LOOK := 0
const CATCH_TAIL_UP := 1
const CATCH_STEP := 2
const CATCH_GOT := 3
const CATCH_PLEASED := 12  # 2 frames.
# Columns of cat_fun.png.
const PEEK := 0
const DUCK := 1
const PEEK_SMILE := 2
const DANCE := 4  # 4 frames.
const SCRATCH := 8  # 2 frames.
const LOUNGE := 10  # 2 frames.
const SWING_BACK := 12
const SWING_FRONT := 13
## Places to stop on the way home: [u, v, z, ground u, ground v] in iso units from the item's
## footprint centre (z > 0: up on the seat; 0: on the ground next to the item). None of them pay.
const REST_SPOTS := {
	MergeBoard.BENCH: [[0.0, -0.3, 5.0, 0.0, 3.5]],
	MergeBoard.FOUNTAIN: [[8.0, 1.0, 0.0, 8.0, 1.0], [1.0, 8.0, 0.0, 1.0, 8.0]],
	MergeBoard.POND: [[-4.0, 12.5, 0.0, -4.0, 12.5], [12.5, -2.0, 0.0, 12.5, -2.0]],
	MergeBoard.VENDING: [[-2.0, 6.5, 0.0, -2.0, 6.5]],
	MergeBoard.VENDING + 1: [[-2.0, 6.5, 0.0, -2.0, 6.5]],
	MergeBoard.VENDING + 2: [[-2.0, 6.5, 0.0, -2.0, 6.5]],
	MergeBoard.FLOWERBED: [[0.5, 6.0, 0.0, 0.5, 6.0]],
	MergeBoard.CHERRY: [[-1.0, 5.0, 0.0, -1.0, 5.0], [5.0, -1.0, 0.0, 5.0, -1.0]],
	MergeBoard.CAT_TREE: [[-1.0, -1.0, 33.0, 4.5, 4.5], [-1.0, 4.0, 0.0, -1.0, 4.0]],
	MergeBoard.SPEAKER: [[-1.5, 6.0, 0.0, -1.5, 6.0], [6.0, -1.5, 0.0, 6.0, -1.5]],
	MergeBoard.CAMPFIRE: [[-6.2, 2.2, 3.0, -7.5, 5.5], [2.2, -6.2, 3.0, 5.5, -7.5], [1.4, 6.2, 3.0, 2.0, 8.5], [6.2, 1.4, 3.0, 8.5, 2.0]],
	MergeBoard.CAT_BOX: [[0.0, 0.0, 2.0, 4.0, 4.0]],
	MergeBoard.YARN: [[-2.5, 3.5, 0.0, -2.5, 3.5]],
	MergeBoard.HAMMOCK: [[0.3, 0.0, 9.0, 1.5, 5.0]],
	MergeBoard.PICNIC: [[-3.0, 4.0, 1.0, -5.0, 8.0], [4.0, -3.0, 1.0, 8.0, -5.0]],
	MergeBoard.SWING: [[0.0, 0.0, 8.0, 0.0, 6.0]],
	# Its porch, with the water towards the lower left. The rest of the visit is up to MergeBoats.
	MergeBoard.BOAT_SHOP: [[6.0, -4.0, 0.0, 6.0, -4.0], [6.0, -4.0, 0.0, 6.0, -4.0]],
	# On its deck, by the rings. The swim is up to MergeRings.
	MergeBoard.RING_CENTER: [[2.5, 3.2, 0.0, 2.5, 3.2], [-3.0, 3.2, 0.0, -3.0, 3.2], [7.0, 3.2, 0.0, 7.0, 3.2]],
}
## Stops in fun_pose: cats hop up to those off the ground (and down again).
const FUN_ITEMS: Array[int] = [MergeBoard.CAT_TREE, MergeBoard.SPEAKER, MergeBoard.CAMPFIRE, MergeBoard.CAT_BOX, MergeBoard.YARN, MergeBoard.HAMMOCK, MergeBoard.PICNIC, MergeBoard.SWING]
## Perches on the way up to a stop, in iso units like REST_SPOTS.
const CLIMB := {MergeBoard.CAT_TREE: [[1.3, 1.3, 14.0]]}
const CLIMB_HOP := 0.35  # Seconds for each jump, with a short rest between two.
const CLIMB_REST := 0.25
const CLIMB_HEIGHT := 7.0
## What goes in front of a cat inside the item, as frames like the item's own.
const FRONTS := {
	MergeBoard.CAT_BOX: preload("res://assets/merge/cat_box_front.png"),
	MergeBoard.HAMMOCK: preload("res://assets/merge/hammock_front.png"),
	MergeBoard.SWING: preload("res://assets/merge/swing_front.png"),
}
const SWING_PERIOD := 2.0
const SWING_ROPE := 26.0  # As drawn: the ropes' length, and the angle of the widest frame.
const SWING_ANGLE := 26.0
const HAMMOCK_PERIOD := 3.2
## A cat picks at random among the kinds of stop it can reach within this many board pixels more
## than the nearest one.
const REST_DETOUR := 96.0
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
const FLIP_TIME := 2.6  # A Record Shop cat flips through a crate, looks at the record it picked until LISTEN_TIME, then dances to it.
const LISTEN_TIME := 4.0
const TUNE_TIME := 1.8  # A Guitar Shop cat listens to the busker, tries out a guitar until JAM_TIME, then dances.
const JAM_TIME := 4.4
const STUDIO_BREAK := [3.0, 3.9]  # A Dance Studio cat dances, stops to look at its feet from here to here, then dances on.
const SKIS_ON := 1.7  # A Ski Shop cat reaches for a pair of skis until now, then tries them on.
## The seats where there's room for that, for each level. The other cats only look round.
const SKI_SEATS := [[], [0, 1], [0, 1]]
const SKI_BOB := [0, 0, 1, 1, 2, 2, 1, 1]  # Columns of ski_cats.png.
const CATCH_ROUND := 0.95  # An Orchard cat has 3 goes at catching an apple, this long each.
const CATCH_DROP := 0.2  # In each: when the apple lets go, and when it lands in the basket.
const CATCH_LAND := 0.65
const CATCH_SPOTS := [2.0, -2.0, 0.0]  # How far the cat steps aside for each apple.
const CATCH_HEIGHT := 13.0  # How far an apple falls.
const LICKS := [PAW_UP, LICK_1, LICK_2, LICK_1, LICK_2, LICK_1, LICK_2, PAW_UP]
const CONTENT := [SMILE, SMILE, SITTING, TAIL_OUT, YAWN, YAWN, BLINK, SITTING]
const SPAWN_EVERY := 8.0  # Seconds between customers for one level-1 bush; more or bigger bushes, more customers.
## Jumping out of / into a bush.
const HOP_TIME := 0.45
const HOP_HEIGHT := 14.0
const BUSH_LOOK := 0.5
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
## Apple Orchard: four cats along its two open front edges, their baskets under the leaves. The
## two at the side corners come first: they stand further back, so they are drawn first.
const ORCHARD_SPOTS := [[-5.5, 8.5, 0.0], [8.5, -5.5, 0.0], [2.5, 8.5, 0.0], [8.5, 2.5, 0.0]]
## Bakery: its three cushions, by the window, by the door and in the front corner.
const BAKERY_SEATS := [[-5.5, 5.5, 4.0], [5.5, -5.5, 4.0], [5.5, 5.5, 4.0]]
## Fishing Dock: rods in 6 frames (see tools/fishing_dock_art): 0-2 the float bobs, 3 a bite, 4 and 5 a fish on the line.
const DOCK_RODS := preload("res://assets/merge/dock_rods.png")
const DOCK_ROD_FRAMES := 6
const DOCK_ROD_RIGHT := Vector2(14.0, -14.0)  # From the corner of the cat's frame to the rod's, facing right...
const DOCK_ROD_LEFT := Vector2(-29.0, -14.0)  # ...and left.
const BITE_AT := 4.6  # Seconds into the visit: the float goes under, then the fish comes up.
const HAUL_AT := 5.3
const LAND_AT := 6.9
## Cat Café: a pouf on either side of its two tables, the left table first.
const CAFE_SEATS := [[-8.5, 8.5, 5.0], [-3.0, 3.0, 5.0], [3.0, -3.0, 5.0], [8.5, -8.5, 5.0]]

static var _outfits := {}
static var _hatted := {}

var _board: MergeBoard
var _customers: Array[Dictionary] = []
var _spawn_timer := 2.0
var _carry := 0.0  # Fractions of cash from juice bonuses, paid once they add up to 1.
var _tips := 0.0  # The same for coins that go in a Tip Jar.
var _simplified := false
var _boats: MergeBoats
var _rings: MergeRings
var _grand: MergeGrand
var _sand: MergeSand


func setup(board: MergeBoard) -> void:
	_board = board
	_boats = MergeBoats.new(board, self)
	_rings = MergeRings.new(board, self)
	_grand = MergeGrand.new(board, self)
	_sand = MergeSand.new(board, self)


## Hides or shows customer sprites (and bush rustles) while keeping income running.
func get_cat_sprites() -> Array[Sprite2D]:
	var out: Array[Sprite2D] = []
	for c in _customers:
		if is_instance_valid(c["sprite"]):
			out.append(c["sprite"])
	return out


func set_simplified(on: bool) -> void:
	_simplified = on
	for c in _customers:
		var sprite: Variant = c.get("sprite")
		if is_instance_valid(sprite) and not (sprite as Node).is_queued_for_deletion():
			(sprite as Sprite2D).visible = (not _simplified) and (String(c["state"]) != "inside") and not bool(c.get("hidden", false))
		if is_instance_valid(c.get("front")):
			(c["front"] as Sprite2D).visible = not _simplified
	_boats.set_simplified(on)
	_grand.set_simplified(on)
	_sand.set_simplified(on)


## Cash a customer pays at this shop, before any bonus.
static func pay_for(item_id: int) -> float:
	if MergeBoard.is_grill(item_id):
		return Economy.GRILL_PAY
	if MergeBoard.is_orchard(item_id):
		return Economy.ORCHARD_PAY
	if MergeBoard.is_bakery(item_id):
		return Economy.BAKERY_PAY
	if MergeBoard.is_cafe(item_id):
		return Economy.CAFE_PAY
	if MergeBoard.is_grand(item_id):
		return float(Economy.GRAND_PAY[item_id])
	if MergeBoard.is_fruit_shop(item_id):
		return Economy.FRUIT_PAY[clampi(MergeBoard.tier_of(item_id), 0, Economy.FRUIT_PAY.size() - 1)]
	if MergeBoard.is_dojo(item_id):
		return Economy.DOJO_PAY[clampi(MergeBoard.tier_of(item_id), 0, Economy.DOJO_PAY.size() - 1)]
	if GameShops.has(item_id):
		return GameShops.pay_for(item_id)
	if MergeBoard.is_mine(item_id):
		return RubyMine.PAY[RubyMine.step_of(item_id)]
	return Economy.customer_pay(MergeBoard.tier_of(item_id))


static func seats_for(item_id: int) -> Array:
	if MergeBoard.is_dojo(item_id):
		return DOJO_SPOTS
	if MergeBoard.is_grill(item_id):
		return GRILL_SEATS
	if MergeBoard.is_orchard(item_id):
		return ORCHARD_SPOTS
	if MergeBoard.is_bakery(item_id):
		return BAKERY_SEATS
	if MergeBoard.is_cafe(item_id):
		return CAFE_SEATS
	if MergeBoard.is_grand(item_id):
		return MergeGrand.BUILDINGS[item_id]["spots"]
	if MergeBoard.is_fruit_shop(item_id):
		return FRUIT_SPOTS[clampi(MergeBoard.tier_of(item_id), 0, FRUIT_SPOTS.size() - 1)]
	if GameShops.has(item_id):
		return GameShops.seats_for(item_id)
	if MergeBoard.is_mine(item_id):
		return RubyMine.SEATS[RubyMine.step_of(item_id)]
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
	step(delta, true)


const UNSEEN_EVERY := 0.1  # Seconds between two steps of a cat that isn't on screen,
const POSED_EVERY := 0.045  # and of one that only changes its pose now and then.
const SEEN_MARGIN := 48.0  # Board pixels round the screen that still count.
var _seen_rect := Rect2()


## The part of the board that's on screen, in board pixels.
func seen_rect() -> Rect2:
	return _seen_rect


## How much time may add up before this cat is moved on. Walking cats go on every frame.
func _patience(c: Dictionary) -> float:
	var sprite: Variant = c["sprite"]
	if not is_instance_valid(sprite):
		return 0.0
	var s := sprite as Sprite2D
	var at := s.position
	var parent := s.get_parent()
	if parent is Sprite2D:
		at += (parent as Sprite2D).position
	if not _seen_rect.has_point(at):
		return UNSEEN_EVERY
	var t := float(c["t"])
	if c["state"] == "drink" and t > SIT_TIME * 2.0 and t < DRINK_TIME - SIT_TIME * 2.0 and is_instance_valid(c["item"]) and not MergeBoard.is_orchard(int((c["item"] as Sprite2D).get_meta("level"))):
		return POSED_EVERY
	return 0.0


## Advances every customer and the spawn timer (tests call it directly). With `save_work`, as the game does
## each frame, cats that look the same for a while or that nobody sees wait until enough time has added up.
func step(delta: float, save_work: bool = false) -> void:
	if _board == null:
		return
	if save_work:
		_seen_rect = (_board.get_global_transform_with_canvas().affine_inverse() * _board.get_viewport_rect()).grow(SEEN_MARGIN)
	_spawn_timer -= delta
	if _spawn_timer <= 0.0:
		_spawn_timer = spawn_every() * randf_range(0.8, 1.2)
		try_spawn()
	for c: Dictionary in _customers.duplicate():
		var since := delta + float(c.get("wait", 0.0))
		if save_work:
			if since < _patience(c):
				c["wait"] = since
				continue
			c["wait"] = 0.0
		if c.has("bare"):
			_rings.undress(c)
		if c.has("hatless"):
			_hat_off(c)
		if c.has("skis"):
			_skis_off(c)
		_update(c, since)
		_dress_up(c)
		if c.has("ring"):
			_rings.dress(c)
	_boats.update_boats(delta)
	_rings.update(delta)
	_grand.update_sites(delta, save_work)
	_sand.update(delta)


## One of the cat sheets in winter clothes.
static func dressed(sheet: Texture2D, look: int) -> Texture2D:
	var at := look * WARDROBE.size() + WARDROBE.find(sheet)
	if not _outfits.has(at):
		var tex := AtlasTexture.new()
		tex.atlas = OUTFITS
		tex.region = Rect2(Vector2(0.0, float(at * sheet.get_height())), sheet.get_size())
		_outfits[at] = tex
	return _outfits[at]


## One of the cat sheets in something from the Desert Cat Empire, a costume from the Haunted Cat Manor, or a hat from the Grand Summer Tournament. Draw it HAT_ROOM higher.
static func hatted(sheet: Texture2D, hat: int) -> Texture2D:
	var at := hat * WARDROBE.size() + WARDROBE.find(sheet)
	if not _hatted.has(at):
		var tall := sheet.get_height() + int(HAT_ROOM) * VARIANTS
		var tex := AtlasTexture.new()
		tex.atlas = HEADWEAR if hat < HATS else COSTUME_CATS if hat < SUMMER_HAT else SUMMER_CATS
		tex.region = Rect2(0.0, float((at - (0 if hat < HATS else HATS if hat < SUMMER_HAT else SUMMER_HAT) * WARDROBE.size()) * tall), sheet.get_width(), tall)
		_hatted[at] = tex
	return _hatted[at]


## Puts a cat back in its plain sheet before it moves on (see _dress_up).
static func _hat_off(c: Dictionary) -> void:
	if not c.has("hatless"):
		return
	var sprite: Variant = c["sprite"]
	if is_instance_valid(sprite):
		(sprite as Sprite2D).texture = c["hatless"]
		(sprite as Sprite2D).offset.y += HAT_ROOM
	c.erase("hatless")


## A Ski Shop cat on a pair of skis, in the clothes of the Skiing Resort. Those pictures are bigger than its own, so
## they come off again before it moves on (see _skis_off).
static func _skis_on(c: Dictionary, s: Sprite2D, t: float) -> void:
	s.frame = 0
	s.texture = MergeSki.SKIERS
	s.hframes = MergeSki.SKI_COLUMNS
	s.vframes = MergeSki.CATS
	s.frame = int(c["variant"]) * MergeSki.SKI_COLUMNS + int(SKI_BOB[int(t / 0.13) % SKI_BOB.size()])
	var feet := MergeSki.SKI_FEET
	s.offset = -Vector2(MergeSki.SKI_WIDE - feet.x if s.flip_h else feet.x, feet.y)
	c["skis"] = true


static func _skis_off(c: Dictionary) -> void:
	if not c.has("skis"):
		return
	c.erase("skis")
	var sprite: Variant = c["sprite"]
	if is_instance_valid(sprite):
		var s := sprite as Sprite2D
		s.frame = 0
		s.texture = ACTIONS
		s.hframes = COLUMNS
		s.vframes = VARIANTS
		s.offset = -FRAME_ANCHOR


## A cat that comes near the Skiing Resort may put on a jumper, a Santa hat or both, and wears it until it's
## home. It makes up its mind once.
func _dress_up(c: Dictionary) -> void:
	var sprite: Variant = c["sprite"]
	if c.get("worker", false) or not is_instance_valid(sprite) or (sprite as Node).is_queued_for_deletion():
		return
	var s := sprite as Sprite2D
	if c.has("hat"):  # From the Desert Cat Empire, the Haunted Cat Manor or the Grand Summer Tournament: on until it's home, over anything else.
		if WARDROBE.has(s.texture):
			c["hatless"] = s.texture
			s.texture = hatted(s.texture, int(c["hat"]))
			s.offset.y -= HAT_ROOM
		return
	if not c.has("look"):
		var at := s.position + ((s.get_parent() as Sprite2D).position if s.get_parent() is Sprite2D else Vector2.ZERO)
		if not _grand.is_wintry(at):
			return
		c["look"] = randi() % LOOKS if randf() < DRESS_CHANCE else -1
	if int(c["look"]) >= 0 and WARDROBE.has(s.texture):
		s.texture = dressed(s.texture, int(c["look"]))


## Seconds between two customers, on average.
func spawn_every() -> float:
	return maxf(Economy.customer_gap(SaveManager.get_merge_plots().size()), SPAWN_EVERY / maxf(bush_power(), 1.0) / _toilet_boost() / _cat_tree_boost())


## How many customers may be on the island at once (grand buildings' visitors and workers come on top).
func customer_limit() -> int:
	return Economy.customer_limit(SaveManager.get_merge_plots().size())


func get_boats() -> MergeBoats:
	return _boats


func get_rings() -> MergeRings:
	return _rings


func get_grand() -> MergeGrand:
	return _grand


func get_sand() -> MergeSand:
	return _sand


## Cats at this Boat Shop or on their way to it (at most one per seat of its boat).
func boat_guests(shop: Sprite2D) -> int:
	return _customers.filter(func(c: Dictionary) -> bool: return c.get("rest_item") == shop and ["to_rest", "boat"].has(c["state"])).size()


## Sends one customer from a bush to a free seat. Returns false if there's no bush or no seat.
func try_spawn() -> bool:
	if _customers.filter(func(c: Dictionary) -> bool: return not c.get("grand", false) and not c.has("sand")).size() >= customer_limit():
		return false
	var bushes := _bushes()
	if bushes.is_empty():
		return false
	var spots: Array = []
	var taken := _taken_seats()
	var known := _board.items_by_level()
	for id: int in known:
		if MergeBoard.is_grand(id):
			continue  # They call their own cats.
		var seats := seats_for(id)
		for item: Sprite2D in known[id] if not seats.is_empty() else []:
			var weight := _board.customer_weight(_board.anchor_of(item))
			var full: Dictionary = taken.get(item, {})
			for i in range(seats.size()):
				if not full.has(i):
					spots.append([item, i, weight])
	if spots.is_empty():
		return false
	# Toilets and Cat Trees in range make a shop more likely to be picked.
	var total := 0.0
	for s in spots:
		total += float(s[2])
	var roll := randf() * total
	var spot: Array = spots[spots.size() - 1]
	for s in spots:
		roll -= float(s[2])
		if roll <= 0.0:
			spot = s
			break
	send_cat(spot[0], spot[1])
	return true


## Makes a cat jump out of the bush nearest to `item` and head for this seat (or post) there. Without
## a bush it turns up at the entrance; only grand buildings ask for that.
func send_cat(item: Sprite2D, seat: int) -> Dictionary:
	var c := new_cat({"item": item, "seat": seat, "grand": MergeBoard.is_grand(int(item.get_meta("level")))}, item.position)
	if String(c["state"]) == "walk_in":
		c["home"] = item.position + _grand.entrance(c)
		(c["sprite"] as Sprite2D).position = c["home"]
	return c


## A cat that jumps out of the bush nearest to `goal`, with `info` about where it's going. Without a bush it
## stands at `goal`, ready to walk in from wherever the caller puts it.
func new_cat(info: Dictionary, goal: Vector2) -> Dictionary:
	var bushes := _bushes()
	var sprite := Sprite2D.new()
	sprite.texture = SHEET
	sprite.hframes = COLUMNS
	sprite.vframes = VARIANTS
	sprite.centered = false
	sprite.offset = -FRAME_ANCHOR
	var variant := randi() % VARIANTS
	sprite.frame = variant * COLUMNS + STAND
	sprite.visible = not _simplified
	_board.get_items_layer().add_child(sprite)
	var c := {"sprite": sprite, "variant": variant, "t": 0.0}
	c.merge(info)
	_customers.append(c)
	if bushes.is_empty():
		c["state"] = "walk_in"
		c["home"] = goal
		sprite.position = goal
		return c
	var bush := _nearest(bushes, goal)
	# Starts just behind the bush (hidden by its leaves), then jumps out over the front.
	var from := bush.position - Vector2(0.0, 1.0)
	var to := bush.position + Vector2(randf_range(-8.0, 8.0), HOP_LAND)
	sprite.position = from
	sprite.scale = Vector2(0.5, 0.5)
	sprite.flip_h = to.x < from.x
	c.merge({"state": "hop_out", "home": bush.position, "from": from, "to": to})
	_rustle(bush)
	return c


## Customers come this much faster overall: the average toilet and beauty bonus over the shops.
func _toilet_boost() -> float:
	var sum := 0.0
	var n := 0
	var known := _board.items_by_level()
	for id: int in known:
		if MergeBoard.is_small_shop(id):
			for item: Sprite2D in known[id]:
				sum += _board.stand_draw(_board.anchor_of(item))
				n += 1
	return sum / float(n) if n > 0 else 1.0


## And this much faster: the average Cat Tree bonus over all the shops.
func _cat_tree_boost() -> float:
	var sum := 0.0
	var n := 0
	var known := _board.items_by_level()
	for id: int in known:
		if MergeBoard.is_shop(id) and not MergeBoard.is_grand(id):
			for item: Sprite2D in known[id]:
				sum += 1.0 + _board.cat_tree_bonus(_board.anchor_of(item))
				n += 1
	return sum / float(n) if n > 0 else 1.0


func _bushes() -> Array[Sprite2D]:
	return _board.get_bushes()


## How many level-1 bushes all the bushes on the island are worth (see Economy.BUSH_CUSTOMERS).
func bush_power() -> float:
	var sum := 0.0
	for bush in _bushes():
		sum += Economy.BUSH_CUSTOMERS[MergeBoard.tier_of(int(bush.get_meta("level")))]
	return sum


## The bush a cat on its way home goes to, or null. It looks for a nearer one every BUSH_LOOK seconds.
func _bush_home(c: Dictionary, s: Sprite2D) -> Sprite2D:
	var known: Variant = c.get("bush_home")
	if is_instance_valid(known) and not (known as Node).is_queued_for_deletion() and float(c["t"]) < float(c["bush_look"]) and float(c["t"]) >= float(c["bush_look"]) - BUSH_LOOK:
		return known
	var bushes := _bushes()
	c["bush_home"] = _nearest(bushes, s.position) if not bushes.is_empty() else null
	c["bush_look"] = float(c["t"]) + BUSH_LOOK
	return c["bush_home"]


func _nearest(bushes: Array[Sprite2D], to: Vector2) -> Sprite2D:
	var best := bushes[0]
	for b in bushes:
		if b.position.distance_squared_to(to) < best.position.distance_squared_to(to):
			best = b
	return best


## Shakes a bush and throws a few leaves, as if someone just jumped through it.
func _rustle(bush: Sprite2D) -> void:
	if _simplified or not is_instance_valid(bush) or bush.z_index > 0:  # Leave a dragged bush alone.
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
		if c.get("rest_item") == item and int(c.get("rest_spot", -1)) == spot and ["to_rest", "rest", "boat", "swim"].has(c["state"]):
			return true
	return false


## Somewhere free to stop near `from` (board-local), as [item, spot], or []: the nearest spot of
## each kind of item, then one of the closer kinds at random so cats don't all do the same thing.
func _free_rest_spot(from: Vector2) -> Array:
	var best := {}  # Item id -> [distance, item, spot].
	var nearest := INF
	var stops: Array = []
	for id in REST_SPOTS:
		stops.append_array(_board.items_of(id))
	for item: Sprite2D in stops:
		var id := int(item.get_meta("level"))
		if item.z_index > 0:
			continue
		if id == MergeBoard.RING_CENTER and not _rings.can_swim(item):
			continue
		var d: float = (item as Sprite2D).position.distance_to(from)
		if best.has(id) and d >= float(best[id][0]):
			continue
		for i in range((REST_SPOTS[id] as Array).size()):
			if not _rest_taken(item, i):
				best[id] = [d, item, i]
				nearest = minf(nearest, d)
				break
	var near := best.values().filter(func(b: Array) -> bool: return float(b[0]) <= nearest + REST_DETOUR)
	if near.is_empty():
		return []
	var pick: Array = near[randi() % near.size()]
	return [pick[1], pick[2]]


func _rest_ok(c: Dictionary) -> bool:
	var item: Variant = c.get("rest_item")
	return is_instance_valid(item) and not (item as Node).is_queued_for_deletion() 		and REST_SPOTS.has(int((item as Sprite2D).get_meta("level"))) and (item as Sprite2D).z_index == 0


func _rest_spot(c: Dictionary) -> Array:
	var item: Sprite2D = c["rest_item"]
	var spot: Array = REST_SPOTS[int(item.get_meta("level"))][int(c["rest_spot"])]
	if int(item.get_meta("level")) == MergeBoard.BOAT_SHOP and MergeBoard.boat_side(_board.anchor_of(item), _board.is_water) == 1:
		return [spot[1], spot[0], spot[2], spot[4], spot[3]]  # It faces the other way.
	return spot


static func _iso(u: float, v: float, z: float = 0.0) -> Vector2:
	return Vector2(2.0 * u - 2.0 * v, u + v - z)


## How many cats are at a stop on their way home (napping, drinking, playing) right now.
func resting_count() -> int:
	var n := 0
	for c in _customers:
		if String(c["state"]) == "rest":
			n += 1
	return n


func _is_taken(item: Sprite2D, seat: int) -> bool:
	for c in _customers:
		if c["item"] == item and int(c["seat"]) == seat and _holds_seat(c):
			return true
	return false


static func _holds_seat(c: Dictionary) -> bool:
	return ["hop_out", "walk_in", "drink", "inside"].has(c["state"]) or (c["state"] == "grand" and not ["back", "out"].has(c["step"]))


## Every seat that's taken: item -> {seat: true}.
func _taken_seats() -> Dictionary:
	var out := {}
	for c in _customers:
		if is_instance_valid(c["item"]) and _holds_seat(c):
			out.get_or_add(c["item"], {})[int(c["seat"])] = true
	return out


## Whether the shop at `anchor` is as productive as it can be: the top level of its line, with a customer
## on every seat. A grand building only has to be open (it never fills all of its places).
func at_full_tilt(anchor: Vector2i) -> bool:
	var shop: Sprite2D = null
	for item in _board.get_item_sprites():
		if _board.anchor_of(item) == anchor:
			shop = item
	if shop == null:
		return false
	var id := int(shop.get_meta("level"))
	if MergeBoard.is_grand(id):
		return MergeGrand.is_open(shop)
	var seats := seats_for(id)
	if seats.is_empty() or not MergeBoard.is_max_tier(id):
		return false
	return range(seats.size()).all(func(i: int) -> bool: return _is_served(shop, i))


## Whether a customer sits at (or is inside for) this seat, not just on its way there.
func _is_served(item: Sprite2D, seat: int) -> bool:
	return _customers.any(func(c: Dictionary) -> bool: return c["item"] == item and int(c["seat"]) == seat and ["drink", "inside"].has(c["state"]))


func _seat(c: Dictionary) -> Array:
	return seats_for(int((c["item"] as Sprite2D).get_meta("level")))[int(c["seat"])]


func _item_ok(c: Dictionary) -> bool:
	var item: Variant = c["item"]
	if not is_instance_valid(item) or (item as Node).is_queued_for_deletion():
		return false
	var id := int((item as Sprite2D).get_meta("level"))
	# A building site can have more posts for workers than the finished building has spots for visitors.
	return int(c["seat"]) < (MergeGrand.crew_size(id) if c.get("worker", false) and MergeBoard.is_grand(id) else seats_for(id).size())


func _update(c: Dictionary, delta: float) -> void:
	var sprite: Variant = c["sprite"]
	if not is_instance_valid(sprite) or (sprite as Node).is_queued_for_deletion():
		_customers.erase(c)  # Freed along with the stand it sat at (merged away).
		return
	var s := sprite as Sprite2D
	if ["walk_in", "to_rest", "leave"].has(c["state"]):
		delta *= _board.walk_speed_at(s.position)
	elif ["drink", "inside"].has(c["state"]):
		delta *= float(c.get("speed", 1.0))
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
			if c.has("sand") and c.get("bush") == null:
				s.modulate.a = 1.0 - t
			if t >= 1.0:
				_customers.erase(c)
				var bush: Variant = c.get("bush")
				if is_instance_valid(bush):
					_rustle(bush)
				s.queue_free()
		"walk_in":
			if c.has("sand"):
				if not _sand.still_ok(c):
					_leave(c, s.position)
				elif _follow(c, s, c["target"], delta):
					_sand.arrive(c, s)
				return
			if not _item_ok(c) or c.get("worker_gone", false):
				_leave(c, s.position)
				return
			var item: Sprite2D = c["item"]
			if c["grand"]:
				if _follow(c, s, item.position + _grand.entrance(c), delta):
					_grand.arrive(c, s)
				return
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
				_pay(dojo, _worth(dojo), door - Vector2(0.0, 18.0))
			s.visible = not _simplified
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
				var amount := _worth(item)
				var at := item.position + seat_offset(_seat(c))
				_pay(item, amount, at - Vector2(0.0, 18.0))
				_leave(c, item.position + seat_ground(_seat(c)))
				_maybe_rest(c)
		"to_rest":
			if not _rest_ok(c):
				c["state"] = "leave"
				return
			var item: Sprite2D = c["rest_item"]
			var spot := _rest_spot(c)
			if _follow(c, s, item.position + _iso(spot[3], spot[4]), delta):
				if int(item.get_meta("level")) == MergeBoard.BOAT_SHOP:
					_boats.arrive(c, s)
				elif int(item.get_meta("level")) == MergeBoard.RING_CENTER:
					_rings.arrive(c, s)
				else:
					_settle_rest(c, s)
		"boat":
			_boats.update_cat(c, s, delta)
		"swim":
			_rings.update_cat(c, s, delta)
		"grand":
			_grand.update_cat(c, s, delta)
		"sand":
			_sand.update_cat(c, s)
		"rest":
			var t := float(c["t"])
			if not _rest_ok(c) or t >= float(c.get("rest_time", REST_TIME)):
				var ground := _board.get_items_layer().to_local(s.global_position)
				if _rest_ok(c) and float(_rest_spot(c)[2]) > 0.0:
					var spot := _rest_spot(c)
					ground = (c["rest_item"] as Sprite2D).position + _iso(spot[3], spot[4])
				_leave(c, ground)
				return
			_animate_rest(c, s, t)
		"leave":
			# Walk to just in front of the nearest bush, then jump into it.
			var bush := _bush_home(c, s)
			var home: Vector2 = bush.position if bush != null else c["home"]
			if _follow(c, s, home + Vector2(0.0, HOP_LAND), delta):
				c["state"] = "hop_in"
				c["t"] = 0.0
				c["from"] = s.position
				c["to"] = home - Vector2(0.0, 1.0)
				c["bush"] = bush
				s.flip_h = false


## What the next customer of `shop` pays, with its cherry trees, trash cans and garden beauty. The fraction
## carries over, so small amounts still add up.
func _worth(shop: Sprite2D) -> int:
	var worth := pay_for(int(shop.get_meta("level"))) * _board.juice_multiplier(_board.anchor_of(shop)) + _carry
	var amount := floori(worth)
	_carry = worth - float(amount)
	return amount


## A customer of `shop` pays `amount`, or double if a Lucky Cat smiles on it, and leaves a tip if
## there's a Tip Jar in range.
func _pay(shop: Sprite2D, amount: int, at: Vector2) -> void:
	var anchor := _board.anchor_of(shop)
	if amount > 0 and randf() < _board.double_pay_chance(anchor):
		amount *= 2
		lucky.emit(at)
	SaveManager.add_cash(amount, true)
	paid.emit(amount, at)
	_board.maybe_drop_ruby(anchor)
	var tip := _tips + float(amount) * Economy.TIP_SHARE
	# Without a jar in range (or room in it) nothing is saved up for later.
	if tip < 1.0:
		_tips = tip if int(_board.supports_for(anchor).get(MergeBoard.TIP_JAR, 0)) > 0 else _tips
	elif _board.add_tips(anchor, floori(tip)) != MergeBoard.NO_CELL:
		_tips = tip - floorf(tip)


## Makes every walking cat work its way out again (the land under its route changed).
func forget_routes() -> void:
	for c in _customers:
		c.erase("route")
		c.erase("fetch")


## Walks along the board's route to target (pathways first, see MergeBoard.walk_route), working it
## out again whenever the target changes, and past a Lifebuoy Ring Center if that helps (see
## MergeRings.plan). Returns true on arrival.
func _follow(c: Dictionary, s: Sprite2D, target: Vector2, delta: float) -> bool:
	if not c.has("route") or not (c["route_to"] as Vector2).is_equal_approx(target):
		c["route"] = _rings.plan(c, s.position, target)
		c["route_to"] = target
	if c.has("fetch"):
		_rings.fetch(c, s, delta)
		return false
	if MergeRings.has_ring(c) and _rings.is_wet(s.position):
		delta *= MergeRings.SWIM_SPEED
	var route: Array = c["route"]
	if route.is_empty():
		return true
	# What's left of the time after a tile goes into the next one, so cats that are moved less often are as fast.
	while delta > 0.0:
		var needs := s.position.distance_to(route[0]) / WALK_SPEED
		if not _walk(s, route[0], delta, float(c["t"])):
			return false
		route.pop_front()
		if route.is_empty():
			return true
		delta -= needs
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
	c["speed"] = _board.serve_speed(_board.anchor_of(item))
	c["door"] = s.position
	s.offset = -FRAME_ANCHOR
	s.flip_h = false
	var tw := s.create_tween().set_parallel(true)
	tw.tween_property(s, "position", s.position.lerp(door, 0.6), 0.35)
	tw.tween_property(s, "modulate:a", 0.0, 0.35)
	tw.chain().tween_callback(func() -> void: s.visible = false)


## The sprite for whatever this cat holds or has in front of it (see cat_props.png), drawn over it.
func _add_prop(c: Dictionary, s: Sprite2D) -> void:
	var prop := Sprite2D.new()
	prop.texture = PROPS
	prop.hframes = PROP_COLUMNS
	prop.centered = false
	prop.offset = -FRAME_ANCHOR
	prop.flip_h = s.flip_h
	prop.visible = false
	s.add_child(prop)
	c["prop"] = prop


## Takes the seat, on a stool or on the ground: the customer becomes a child of the stand's sprite,
## so it moves (and disappears) with the stand. _animate_seated does the rest.
func _sit_down(c: Dictionary, s: Sprite2D) -> void:
	var item: Sprite2D = c["item"]
	s.get_parent().remove_child(s)
	item.add_child(s)
	var id := int(item.get_meta("level"))
	if (MergeBoard.is_orchard(id) or MergeBoard.is_cafe(id)) and int(c["seat"]) < 2:
		item.move_child(s, 0)
	s.offset = -FRAME_ANCHOR
	s.flip_h = seat_offset(_seat(c)).x > 0.0  # Face in towards the table.
	if MergeBoard.is_cafe(id):
		s.flip_h = int(c["seat"]) % 2 == 1  # Across the table from each other.
	if _seat(c).size() > 3:
		s.flip_h = bool(_seat(c)[3])
	_add_prop(c, s)
	c["groom"] = randf() < GROOM_CHANCE
	c["idle"] = randi() % IDLE_POSES.size()  # So cats side by side don't move in step.
	c["food"] = randi()  # Which skewer or fruit it gets.
	c["state"] = "drink"
	c["t"] = 0.0
	c["speed"] = _board.serve_speed(_board.anchor_of(item))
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
	elif MergeBoard.is_orchard(id):
		var catching := t >= SIT_TIME and t < SIT_TIME + 3.0 * CATCH_ROUND
		pose = orchard_pose(t, idle, groom)
		first = 0 if catching else FRUIT  # The apple is the first of the fruits.
		prop.texture = ORCHARD_PROPS if catching else PROPS
		prop.hframes = ORCHARD_PROP_COLUMNS if catching else PROP_COLUMNS
		var side := -1.0 if s.flip_h else 1.0
		s.position.x += roundf(float(pose[3]) * side)
		var at: Vector2 = pose[4]
		prop.offset += Vector2(roundf(at.x * side), roundf(at.y))
	elif MergeBoard.is_bakery(id):
		pose = bakery_pose(t, idle, groom)
		first = (food % CAKE_KINDS) * CAKE_FRAMES
		prop.texture = BAKERY_PROPS
		prop.hframes = BAKERY_PROP_COLUMNS
		prop.offset.x += float(maxi(int(pose[2]), 0)) * (1.0 if s.flip_h else -1.0)  # Up to the mouth.
	elif MergeBoard.line_of(id) == MergeBoard.line_of(MergeBoard.FISHING_DOCK):
		pose = fishing_pose(t, idle)
		first = 0
		prop.texture = DOCK_RODS
		prop.hframes = DOCK_ROD_FRAMES
		prop.offset += DOCK_ROD_LEFT if s.flip_h else DOCK_ROD_RIGHT
	elif GameShops.info(id).has("food"):
		var menu: Dictionary = GameShops.info(id)["food"]
		pose = fruit_pose(t, idle, groom) if menu["pose"] == "fruit" else bakery_pose(t, idle, groom)
		first = food % int(menu["kinds"]) * 3
		prop.texture = menu["sheet"]
		prop.hframes = int(menu["kinds"]) * 3
		prop.offset.x += float(maxi(int(pose[2]), 0)) * (1.0 if s.flip_h else -1.0)  # Up to the mouth.
	elif MergeBoard.line_of(id) == MergeBoard.line_of(MergeBoard.RECORD_SHOP):
		pose = record_pose(t, idle, groom)
		first = food % RECORD_KINDS
		prop.texture = RECORD_PROPS
		prop.hframes = RECORD_KINDS
	elif MergeBoard.line_of(id) == MergeBoard.line_of(MergeBoard.GUITAR_SHOP):
		pose = guitar_pose(t, idle, groom)
		first = food % GUITAR_KINDS
		prop.texture = GUITAR_PROPS
		prop.hframes = GUITAR_KINDS
		prop.offset.y -= float(pose[3])
	elif MergeBoard.line_of(id) == MergeBoard.line_of(MergeBoard.CARNIVAL_BOOTH):
		pose = guitar_pose(t, idle, groom)  # It watches the game, wins a plush cat and hugs it, then dances.
		first = food % PLUSH_KINDS
		prop.texture = PLUSH_PROPS
		prop.hframes = PLUSH_KINDS
		prop.offset.y -= float(pose[3])
	elif GameShops.info(id).has("gift"):
		pose = guitar_pose(t, idle, groom)  # It looks round, gets something nice to hold, then dances.
		first = int(GameShops.info(id)["gift"]) + food % GIFT_KINDS
		prop.texture = SHOP_PROPS
		prop.hframes = SHOP_PROP_COLUMNS
		prop.offset.y -= float(pose[3])
	elif MergeBoard.is_mine(id):
		pose = guitar_pose(t, idle, groom)  # The same, with a gem.
		first = food % RubyMine.PROP_KINDS
		prop.texture = RubyMine.PROPS
		prop.hframes = RubyMine.PROP_KINDS
		prop.offset.y -= float(pose[3])
	elif MergeBoard.line_of(id) == MergeBoard.line_of(MergeBoard.DANCE_STUDIO):
		pose = studio_pose(t, idle, groom)
	elif MergeBoard.line_of(id) == MergeBoard.line_of(MergeBoard.SKI_SHOP):
		if int(c.get("look", -1)) < 0:
			c["look"] = randi() % LOOKS  # It finds something warm to wear as well (see _dress_up).
		if t >= SKIS_ON and t < CUP_TIME and (SKI_SEATS[MergeBoard.tier_of(id)] as Array).has(int(c["seat"])):
			prop.visible = false
			_skis_on(c, s, t)
			return
		pose = ski_shop_pose(t, idle, groom)
	elif MergeBoard.is_cafe(id) and food % 3 == 2:
		# A slice of the Bakery's cake.
		pose = bakery_pose(t, idle, groom)
		first = (food / 3 % CAKE_KINDS) * CAKE_FRAMES
		prop.texture = BAKERY_PROPS
		prop.hframes = BAKERY_PROP_COLUMNS
		prop.offset.x += float(maxi(int(pose[2]), 0)) * (1.0 if s.flip_h else -1.0)
	else:
		pose = [ACTIONS] + seated_pose(t, idle, groom)
		if MergeBoard.is_cafe(id):
			first = (food % 3) * 3
			prop.texture = CAFE_PROPS
			prop.hframes = CAFE_PROP_COLUMNS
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


## A cat with its rod out: waiting for a bite, pulling the fish up, pleased with it.
## Returns [sheet, column, frame of the rod or -1].
static func fishing_pose(t: float, idle: int) -> Array:
	if t < SIT_TIME or t > DRINK_TIME - SIT_TIME:
		return [ACTIONS, CROUCH, -1]
	if t < BITE_AT:
		var poses: Array = IDLE_POSES[(idle + int(t / 0.9)) % IDLE_POSES.size()]
		return [ACTIONS, poses[int(t / IDLE_STEP) % poses.size()], [0, 1, 2, 1][int(t / 0.3 + float(idle)) % 4]]
	if t < HAUL_AT:
		return [ACTIONS, LEAN_IN, 3]
	if t < LAND_AT:
		return [ACTIONS, SMILE, 4 + int(t / 0.16) % 2]
	return [ACTIONS, SMILE, -1]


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


## The same for a Bakery cat: it waits on its cushion, then eats a slice of cake to the last crumb.
static func bakery_pose(t: float, idle: int, groom: bool) -> Array:
	var pose := grill_pose(t, idle, groom)
	if int(pose[2]) >= CAKE_FRAMES:
		pose[2] = -1
	return pose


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


## The same for a Record Shop cat: it flips through a crate, takes out a record to look at, then dances to it.
static func record_pose(t: float, idle: int, groom: bool) -> Array:
	if t < SIT_TIME:
		return [ACTIONS, CROUCH, -1]
	if t < FLIP_TIME:
		return [FUN, SCRATCH + (0 if fmod(t - SIT_TIME, 0.5) < 0.25 else 1), -1]
	if t < LISTEN_TIME:
		var hold: Array = HOLD_POSES[idle % HOLD_POSES.size()]
		return [MEALS, hold[int((t - FLIP_TIME) / IDLE_STEP) % hold.size()], 0]
	if t < CUP_TIME:
		return [FUN, DANCE + int((t - LISTEN_TIME) / 0.2) % 4, -1]
	return [ACTIONS, _finish_pose(t, groom), -1]


## The same for a Dance Studio cat: it practises its steps on the light floor, with a short break in the middle.
static func studio_pose(t: float, idle: int, groom: bool) -> Array:
	if t < SIT_TIME:
		return [ACTIONS, CROUCH, -1]
	if t >= CUP_TIME:
		return [ACTIONS, _finish_pose(t, groom), -1]
	if t >= STUDIO_BREAK[0] and t < STUDIO_BREAK[1]:
		var poses: Array = IDLE_POSES[idle % IDLE_POSES.size()]
		return [ACTIONS, poses[mini(int((t - STUDIO_BREAK[0]) / IDLE_STEP), poses.size() - 1)], -1]
	return [FUN, DANCE + (idle + int(t / 0.2)) % 4, -1]


## The same for a Guitar Shop cat, plus how far its guitar bobs up: it listens to the busker, tries out a small
## guitar, then dances.
static func guitar_pose(t: float, idle: int, groom: bool) -> Array:
	if t < SIT_TIME:
		return [ACTIONS, CROUCH, -1, 0]
	if t < TUNE_TIME:
		var listen: Array = IDLE_POSES[idle % IDLE_POSES.size()]
		return [ACTIONS, listen[int((t - SIT_TIME) / IDLE_STEP) % listen.size()], -1, 0]
	if t < JAM_TIME:
		var hold: Array = HOLD_POSES[idle % HOLD_POSES.size()]
		return [MEALS, hold[int((t - TUNE_TIME) / IDLE_STEP) % hold.size()], 0, int((t - TUNE_TIME) / 0.26) % 2]
	if t < CUP_TIME:
		return [FUN, DANCE + int((t - JAM_TIME) / 0.2) % 4, -1, 0]
	return [ACTIONS, _finish_pose(t, groom), -1, 0]


## The same for a Ski Shop cat while it has no skis on: it reaches for a pair, looks round, and reaches again.
static func ski_shop_pose(t: float, idle: int, groom: bool) -> Array:
	if t < SIT_TIME:
		return [ACTIONS, CROUCH, -1]
	if t >= CUP_TIME:
		return [ACTIONS, _finish_pose(t, groom), -1]
	var into := fmod(t, SKIS_ON)
	if int(t / SKIS_ON) % 2 == 0:
		return [FUN, SCRATCH + (0 if fmod(into, 0.5) < 0.25 else 1), -1]
	var poses: Array = IDLE_POSES[idle % IDLE_POSES.size()]
	return [ACTIONS, poses[int(into / IDLE_STEP) % poses.size()], -1]


## The same for an Apple Orchard cat, plus how far it has stepped aside and where its apple is
## (both for a cat facing right): it catches three apples in its basket, then eats one.
static func orchard_pose(t: float, idle: int, groom: bool) -> Array:
	var none := Vector2.ZERO
	var eat_from := SIT_TIME + 3.0 * CATCH_ROUND
	if t < SIT_TIME:
		return [ACTIONS, CROUCH, -1, 0.0, none]
	if t >= CUP_TIME:
		return [ACTIONS, _finish_pose(t, groom), -1, 0.0, none]
	if t >= eat_from + 0.4:
		var bite := _eating_pose(t, eat_from + 0.4, idle)
		return [bite[0], bite[1], int(bite[2]) if int(bite[2]) < FRUIT_FRAMES else -1, 0.0, none]
	if t >= eat_from:
		return [ORCHARD_CATS, CATCH_PLEASED + (0 if t < eat_from + 0.2 else 1), -1, 0.0, none]
	var turn := mini(int((t - SIT_TIME) / CATCH_ROUND), 2)
	var into := t - SIT_TIME - float(turn) * CATCH_ROUND
	var spot: float = CATCH_SPOTS[turn]
	var from: float = CATCH_SPOTS[turn - 1] if turn > 0 else 0.0
	var walk := clampf((into - 0.1) / 0.35, 0.0, 1.0)
	var x := lerpf(from, spot, walk)
	if into >= CATCH_LAND:
		# In the basket: the knees bend, then it looks up for the next one.
		var full := mini(turn + 1, 2) * 4
		return [ORCHARD_CATS, full + (CATCH_GOT if into < CATCH_LAND + 0.15 else CATCH_LOOK), -1, x, none]
	var pose := CATCH_STEP if walk > 0.0 and walk < 1.0 and fmod(into, 0.2) < 0.1 else (CATCH_TAIL_UP if (idle + turn) % 2 == 0 else CATCH_LOOK)
	# The apple wobbles on its branch, then drops faster and faster.
	var fall := maxf((into - CATCH_DROP) / (CATCH_LAND - CATCH_DROP), 0.0)
	var wobble := 1 if fall <= 0.0 and fmod(into, 0.16) < 0.08 else 0
	return [ORCHARD_CATS, turn * 4 + pose, wobble, x, Vector2(spot - x, -CATCH_HEIGHT * (1.0 - fall * fall))]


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


## Sometimes a cat heading home stops somewhere first (see REST_SPOTS).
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


## Arrives at a stop: hops up on a bench (and moves with it), or settles on the ground next to
## the item, facing it. _animate_rest does the rest.
func _settle_rest(c: Dictionary, s: Sprite2D) -> void:
	var item: Sprite2D = c["rest_item"]
	var spot := _rest_spot(c)
	c["state"] = "rest"
	c["t"] = 0.0
	s.offset = -FRAME_ANCHOR
	s.scale = Vector2.ONE
	if float(spot[2]) > 0.0:
		s.get_parent().remove_child(s)
		_add_in_order(item, s, float(spot[0]) + float(spot[1]))
		c["rest_at"] = _iso(spot[0], spot[1], spot[2]) + Vector2(0.0, 2.0)
		var x := _iso(spot[0], spot[1]).x
		s.flip_h = randf() < 0.5 if absf(x) < 5.0 else x > 0.0
		_add_front(c, item, s)
	else:
		c["rest_at"] = s.position
		s.flip_h = _iso(spot[0], spot[1]).x > 0.0
	c["idle"] = randi() % 6  # Which of the ways to spend the time, and the butterfly's colour.
	c["food"] = randi()
	_add_prop(c, s)
	_animate_rest(c, s, 0.0)


## Adds a cat to an item's sprite, behind any cat already there that sits nearer the viewer.
func _add_in_order(item: Sprite2D, s: Sprite2D, depth: float) -> void:
	item.add_child(s)
	s.set_meta("depth", depth)
	for child in item.get_children():
		if child != s and float(child.get_meta("depth", -100.0)) > depth:
			item.move_child(s, child.get_index())
			return


## The near side of an item the cat is inside of (see FRONTS), over the cat.
func _add_front(c: Dictionary, item: Sprite2D, s: Sprite2D) -> void:
	var id := int(item.get_meta("level"))
	if not FRONTS.has(id):
		return
	var front := Sprite2D.new()
	front.texture = FRONTS[id]
	front.hframes = maxi(front.texture.get_width() / MergeBoard.item_texture(id).get_width(), 1)
	front.centered = false
	front.offset = -MergeBoard.item_anchor(MergeBoard.item_texture(id))
	item.add_child(front)
	item.move_child(front, s.get_index() + 1)
	c["front"] = front


## Shows a cat t seconds into its stop on the way home.
func _animate_rest(c: Dictionary, s: Sprite2D, t: float) -> void:
	var id := int((c["rest_item"] as Sprite2D).get_meta("level"))
	if FUN_ITEMS.has(id):
		_animate_fun(c, s, t, id)
		return
	var pose := rest_pose(id, t, float(c.get("rest_time", REST_TIME)), int(c["idle"]))
	var side := -1.0 if s.flip_h else 1.0
	var at: Vector2 = pose[3]
	var prop_at: Vector2 = pose[4]
	s.position = (c["rest_at"] as Vector2) + Vector2(roundf(at.x * side), 0.0)
	s.offset = -FRAME_ANCHOR + Vector2(0.0, roundf(at.y))
	s.texture = pose[0]
	s.frame = int(c["variant"]) * COLUMNS + int(pose[1])
	var prop: Sprite2D = c["prop"]
	prop.flip_h = s.flip_h
	prop.visible = int(pose[2]) >= 0
	if prop.visible:
		prop.frame = int(pose[2])
		prop.offset = -FRAME_ANCHOR + Vector2(roundf(prop_at.x * side), roundf(prop_at.y))


## What a cat does t seconds into a stop of `length` seconds at this item:
## [sheet, column, cat_props column or -1, the cat's offset, the prop's offset]. Offsets are for a
## cat facing right.
static func rest_pose(id: int, t: float, length: float, idle: int) -> Array:
	var left := length - t
	var none := Vector2.ZERO
	match id:
		MergeBoard.BENCH:
			return _nap_pose(t, left, idle)
		MergeBoard.CHERRY:
			# Half of them have a stretch and a roll before their nap.
			if idle % 2 == 0:
				return _nap_pose(t, left, idle)
			if t < 0.8:
				return [PLAY, STRETCH_1 if t < 0.4 else STRETCH_2, -1, none, none]
			if t < 2.6:
				return [PLAY, ROLL, -1, Vector2(1.0 if fmod(t, 0.6) < 0.3 else 0.0, 0.0), none]
			return _nap_pose(t - 2.6, left, idle)
		MergeBoard.FOUNTAIN:
			# Laps for a while, then looks up and licks its lips.
			var lap := fmod(t, 2.4)
			if left < 0.4 or lap > 1.8:
				return [PLAY, LIP_LICK if fmod(t, 0.4) < 0.2 else LAP_1, -1, none, none] if left >= 0.4 else [SHEET, STAND, -1, none, none]
			return [PLAY, LAP_1 if fmod(lap, 0.3) < 0.15 else LAP_2, -1, none, none]
		MergeBoard.POND:
			# Watches the fish, then has a go at one.
			if t < SIT_TIME or left < SIT_TIME:
				return [ACTIONS, CROUCH, -1, none, none]
			var go := fmod(t - SIT_TIME, 2.4)
			if go < 1.3:
				var watch: Array = [LOOK_DOWN, LOOK_DOWN, TAIL_OUT, TAIL_UP, TAIL_OUT, LOOK_DOWN]
				return [ACTIONS, watch[mini(int(go / 0.22), watch.size() - 1)], -1, none, none]
			var bat := fmod(go - 1.3, 0.36) >= 0.18
			return [PLAY, BAT_2 if bat else BAT_1, SPLASH + (0 if bat else 1), none, none]
		MergeBoard.FLOWERBED:
			return _butterfly_pose(t, left, BUTTERFLY + (idle % BUTTERFLY_KINDS) * 2)
	# Vending machine: press the button, take the can, sit down and drink it.
	var can := CAN + clampi(id - MergeBoard.VENDING, 0, 2) * 2
	if t < 0.9:
		return [MEALS, REACH_1 if fmod(t, 0.45) < 0.25 else REACH_2, -1, none, none]
	if t < 0.9 + SIT_TIME or left < SIT_TIME:
		return [ACTIONS, CROUCH, -1, none, none]
	if left < 1.2:
		return [ACTIONS, SMILE, -1, none, none]
	var sip := fmod(t - 0.9 - SIT_TIME, 1.5)
	if sip < 0.8:
		var hold: Array = HOLD_POSES[int(t / 1.5) % HOLD_POSES.size()]
		return [MEALS, hold[int(sip / 0.27) % hold.size()], can, none, none]
	return [MEALS, BITE, can + 1, none, none]


## The same for the cat furniture: gets the cat up there, then shows fun_pose.
func _animate_fun(c: Dictionary, s: Sprite2D, t: float, id: int) -> void:
	var item: Sprite2D = c["rest_item"]
	var spot := _rest_spot(c)
	var left := float(c.get("rest_time", REST_TIME)) - t
	var side := -1.0 if s.flip_h else 1.0
	var prop: Sprite2D = c["prop"]
	var front: Variant = c.get("front")
	s.offset = -FRAME_ANCHOR
	prop.visible = false
	var climb := climb_time(id) if float(spot[2]) > 0.0 else 0.0
	if minf(t, left) < climb:
		var up := climb_pose(id, spot, minf(t, left))
		s.texture = up[0]
		s.frame = int(c["variant"]) * COLUMNS + int(up[1])
		s.position = up[2]
		_board.set_item_frame(item, 0)
		if is_instance_valid(front):
			(front as Sprite2D).frame = 0
			(front as Sprite2D).visible = not _simplified and minf(t, left) > climb * 0.6
		return
	var pose := fun_pose(id, int(c["rest_spot"]), t - climb, left - climb, int(c["idle"]))
	var at: Vector2 = pose[3]
	var prop_at: Vector2 = pose[4]
	# On the swing and the hammock the cat goes where they go, whichever way it's facing.
	var x := at.x if id == MergeBoard.SWING or id == MergeBoard.HAMMOCK else at.x * side
	s.texture = pose[0]
	s.frame = int(c["variant"]) * COLUMNS + int(pose[1])
	s.position = (c["rest_at"] as Vector2) + Vector2(roundf(x), 0.0)
	s.offset.y += roundf(at.y)
	if int(pose[2]) >= 0:
		var fun := id == MergeBoard.CAMPFIRE
		prop.texture = FUN_PROPS if fun else PROPS
		prop.hframes = FUN_PROP_COLUMNS if fun else PROP_COLUMNS
		var first := FRUIT + (int(c["food"]) % FRUIT_KINDS) * FRUIT_FRAMES if id == MergeBoard.PICNIC else 0
		prop.frame = first + int(pose[2])
		prop.flip_h = s.flip_h
		prop.offset = -FRAME_ANCHOR + Vector2(roundf(prop_at.x * side), roundf(prop_at.y))
		prop.visible = true
	if int(pose[5]) >= 0:
		_board.set_item_frame(item, int(pose[5]))
	if is_instance_valid(front):
		var f := front as Sprite2D
		f.visible = not _simplified
		f.frame = clampi(int(pose[5]), 0, f.hframes - 1) if f.hframes > 1 else 0


## Seconds a cat takes to get up to this item's spot.
static func climb_time(id: int) -> float:
	var hops := 1 + (CLIMB.get(id, []) as Array).size()
	return CLIMB_HOP * float(hops) + CLIMB_REST * float(hops - 1)


## [sheet, column, position on the item] of a cat t seconds into its climb: from the ground next to
## the item, perch by perch, to its spot. Played backwards when it leaves.
static func climb_pose(id: int, spot: Array, t: float) -> Array:
	var stops: Array[Vector2] = [_iso(spot[3], spot[4])]
	for perch in CLIMB.get(id, []):
		stops.append(_iso(perch[0], perch[1], perch[2]))
	stops.append(_iso(spot[0], spot[1], spot[2]) + Vector2(0.0, 2.0))
	var leg := CLIMB_HOP + CLIMB_REST
	var n := mini(int(t / leg), stops.size() - 2)
	var into := t - float(n) * leg
	if into >= CLIMB_HOP:
		return [ACTIONS, SITTING, stops[n + 1]]
	var k := into / CLIMB_HOP
	var at := stops[n].lerp(stops[n + 1], k) - Vector2(0.0, sin(k * PI) * CLIMB_HEIGHT)
	return [PLAY, LEAP, at.round()] if k > 0.15 and k < 0.85 else [ACTIONS, CROUCH, at.round()]


## Where the swing's seat is t seconds in: [frame of its image, how far it has moved on screen].
static func swing_offset(t: float) -> Array:
	var k := sin(t * TAU / SWING_PERIOD)
	var step := clampi(roundi(k * 2.0), -2, 2)
	var angle := deg_to_rad(float(step) * SWING_ANGLE * 0.5)
	var v := sin(angle) * SWING_ROPE / 2.2
	# The sheet has the seat at rest first, then from the back to the front.
	return [[1, 2, 0, 3, 4][step + 2], Vector2(-2.0 * v, v - SWING_ROPE * (1.0 - cos(angle)))]


## What a cat does at the cat furniture, t seconds after getting there and with `left` seconds to go:
## [sheet, column, prop frame or -1, the cat's offset, the prop's offset, the item's frame or -1].
## Offsets are for a cat facing right.
static func fun_pose(id: int, spot: int, t: float, left: float, idle: int) -> Array:
	var none := Vector2.ZERO
	match id:
		MergeBoard.CAT_TREE:
			if spot == 1:
				# Sharpening its claws on the post, with a look round now and then.
				var go := fmod(t, 2.2)
				if go < 1.6:
					return [FUN, SCRATCH + (0 if fmod(go, 0.3) < 0.15 else 1), -1, none, none, -1]
				return [ACTIONS, SITTING if go < 1.9 else EAR_FLICK, -1, none, none, -1]
			if idle % 2 == 0:
				return _nap_pose(t, left, idle) + [-1]
			var looks: Array = IDLE_POSES[int(t / 0.9) % IDLE_POSES.size()]
			return [ACTIONS, looks[int(t / IDLE_STEP) % looks.size()], -1, none, none, -1]
		MergeBoard.SPEAKER:
			# On the beat, and cats side by side don't all do the same step.
			var step := int(t / 0.25) + idle
			if int(t / 2.0) % 3 == 2:
				return [FUN, DANCE + (step % 2) * 2, -1, none, none, -1]
			return [FUN, DANCE + step % 4, -1, Vector2([0.0, 1.0, 0.0, -1.0][step % 4], 0.0), none, -1]
		MergeBoard.CAMPFIRE:
			return _marshmallow_pose(t, left, idle)
		MergeBoard.CAT_BOX:
			# Ducks out of sight, peeks over the edge, then sits up and looks about.
			if left < 0.4:
				return [ACTIONS, SITTING, -1, none, none, -1]
			var go := fmod(t + float(idle) * 0.3, 3.4)
			if go < 0.8:
				return [FUN, DUCK, -1, Vector2(1.0 if fmod(go, 0.3) < 0.15 else 0.0, 0.0), none, -1]
			if go < 1.7:
				return [FUN, PEEK if go < 1.35 else PEEK_SMILE, -1, none, none, -1]
			if go < 2.0:
				return [FUN, DUCK, -1, none, none, -1]
			if go < 3.2:
				return [ACTIONS, [SITTING, BLINK, SITTING, EAR_FLICK][int((go - 2.0) / 0.3)], -1, none, none, -1]
			return [FUN, PEEK, -1, none, none, -1]
		MergeBoard.YARN:
			return _yarn_pose(t, left)
		MergeBoard.HAMMOCK:
			# Fast asleep on its back, rocking gently.
			var k := sin(t * TAU / HAMMOCK_PERIOD)
			var sway := 1 if k > 0.45 else (-1 if k < -0.45 else 0)
			if left < 0.5:
				sway = 0
			return [FUN, LOUNGE + (0 if fmod(t, 1.6) < 0.8 else 1), -1, Vector2(-2.0 * float(sway), float(sway)), none, [2, 0, 1][sway + 1]]
		MergeBoard.PICNIC:
			if t < 0.5:
				return [ACTIONS, LOOK_DOWN, -1, none, none, -1]
			if left < 1.2:
				return [ACTIONS, CONTENT[clampi(int((1.2 - left) / 0.2), 0, CONTENT.size() - 1)], -1, none, none, -1]
			var length := t + left - 1.7
			var bite := _eating_pose(SERVE_TIME + (t - 0.5) / length * (CUP_TIME - SERVE_TIME - 0.01), SERVE_TIME, idle)
			var bites := int(bite[2])
			return [bite[0], bite[1], bites if bites < FRUIT_FRAMES else -1, none, Vector2(-float(maxi(bites, 0)), 0.0), -1]
	# The swing. It comes to rest before the cat gets off.
	var swing := swing_offset(t if left > fmod(t + left, SWING_PERIOD * 0.5) else 0.0)
	return [FUN, SWING_BACK if cos(t * TAU / SWING_PERIOD) > 0.0 else SWING_FRONT, -1, swing[1], none, swing[0]]


## Holds a marshmallow over the fire until it's golden, eats it, licks its lips, and starts over.
static func _marshmallow_pose(t: float, left: float, idle: int) -> Array:
	var none := Vector2.ZERO
	if left < 0.6:
		return [ACTIONS, SMILE, -1, none, none, -1]
	const ROUND := 5.0
	var go := fmod(t + float(idle) * 0.35, ROUND)
	if go < 3.2:
		var hold: Array = HOLD_POSES[int(go / 1.6) % HOLD_POSES.size()]
		return [MEALS, hold[int(go / 0.3) % hold.size()], 0 if go < 1.7 else 1, none, Vector2(0.0, 1.0 if fmod(go, 1.2) < 0.6 else 0.0), -1]
	if go < 3.8:
		return [MEALS, BITE, 1 if go < 3.5 else 2, none, Vector2(-1.0, 2.0), -1]
	return [MEALS, CHEW_1 if fmod(go, 0.36) < 0.18 else CHEW_2, -1, none, none, -1]


## Stalks the yarn ball, bats it along, then pats it back.
static func _yarn_pose(t: float, left: float) -> Array:
	var none := Vector2.ZERO
	if left < 0.5:
		return [ACTIONS, SMILE, -1, none, none, 0]
	var go := fmod(t, 3.0)
	if go < 0.9:
		return [PLAY, STALK_1 if fmod(go, 0.3) < 0.15 else STALK_2, -1, none, none, 0]
	if go < 1.8:  # Three pats, each sending it a bit further.
		var pat := int((go - 0.9) / 0.3)
		return [PLAY, BAT_1 if fmod(go - 0.9, 0.3) < 0.15 else BAT_2, -1, Vector2(float(pat), 0.0), none, pat + 1]
	if go < 2.2:
		var k := (go - 1.8) / 0.4
		return [PLAY, LEAP, -1, Vector2(2.0, -sin(k * PI) * 5.0), none, 3]
	var back := (go - 2.2) / 0.8
	return [PLAY, BAT_2 if fmod(go, 0.3) < 0.15 else BAT_1, -1, Vector2(roundf(2.0 * (1.0 - back)), 0.0), none, 3 - int(back * 3.99)]


## Curls up, breathes slowly with a "z" floating by, and stretches before getting up.
static func _nap_pose(t: float, left: float, idle: int) -> Array:
	var none := Vector2.ZERO
	if t < 0.3:
		return [ACTIONS, CROUCH, -1, none, none]
	if left < 0.9:
		return [PLAY, STRETCH_1 if left > 0.5 else STRETCH_2, -1, none, none]
	t += float(idle) * 0.7  # So cats napping side by side don't breathe in step.
	var z := fmod(t, 2.4)
	return [PLAY, SLEEP_1 if fmod(t, 1.6) < 0.8 else SLEEP_2, -1 if z < 0.8 else ZZ + (0 if z < 1.6 else 1), none, none]


## Stalks a butterfly along the flowerbed, leaps at it, and it always gets away.
static func _butterfly_pose(t: float, left: float, butterfly: int) -> Array:
	const ROUND := 2.6
	const REACH := 7.0  # How far a leap carries the cat, in board pixels.
	var turn := int(t / ROUND)
	var into := fmod(t, ROUND)
	var flap := butterfly + (0 if fmod(t, 0.24) < 0.12 else 1)
	var hover := Vector2(sin(t * 4.0) * 1.5, sin(t * 7.0) * 1.5)
	var fly := Vector2(9.0, -5.0) + hover
	if left < 0.7:
		# Gives up and watches it fly off.
		return [PLAY, LOOK_UP, flap, Vector2(REACH * 0.5, 0.0) if turn > 0 else Vector2.ZERO, fly + Vector2(8.0, -14.0) * (0.7 - left)]
	var from := 0.0 if turn == 0 else REACH * 0.5
	if into < 1.1:
		return [PLAY, STALK_1 if fmod(into, 0.3) < 0.15 else STALK_2, flap, Vector2(from, 0.0), fly]
	if into < 1.6:
		var k := (into - 1.1) / 0.5
		return [PLAY, LEAP, flap, Vector2(lerpf(from, REACH, k), -sin(k * PI) * 6.0), fly + Vector2(0.0, -6.0 * k)]
	if into < 2.1:
		return [MEALS, REACH_2 if fmod(into, 0.25) < 0.125 else REACH_1, flap, Vector2(REACH, 0.0), fly + Vector2(0.0, -6.0)]
	var back := (into - 2.1) / (ROUND - 2.1)
	return [ACTIONS, SITTING, flap, Vector2(lerpf(REACH, REACH * 0.5, back), 0.0), fly + Vector2(0.0, -6.0 * (1.0 - back))]


func _leave(c: Dictionary, from_local: Vector2) -> void:
	var s: Sprite2D = c["sprite"]
	if s.get_parent() != _board.get_items_layer():
		s.get_parent().remove_child(s)
		_board.get_items_layer().add_child(s)
	var prop: Variant = c.get("prop")
	if is_instance_valid(prop):
		(prop as Node).queue_free()
	c.erase("prop")
	if is_instance_valid(c.get("front")):
		(c["front"] as Node).queue_free()
	c.erase("front")
	# Leave the swing, hammock or yarn ball as it was.
	var toy: Variant = c.get("rest_item")
	if c["state"] == "rest" and is_instance_valid(toy) and not MergeBoard.ITEM_LOOPS.has(int((toy as Sprite2D).get_meta("level"))):
		_board.set_item_frame(toy, 0)
	s.position = from_local
	s.material = null  # (See MergeGrand.hide_behind.)
	s.offset = -FRAME_ANCHOR
	s.scale = Vector2.ONE
	s.texture = SHEET
	s.frame = int(c["variant"]) * COLUMNS + STAND
	c["state"] = "leave"
	c["t"] = 0.0
