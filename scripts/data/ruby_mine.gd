class_name RubyMine
extends RefCounted

## What two Royal Rubies merge into, levels 4 to 6 of the ruby line: the Ruby Mining Cave and the Deep Ruby Mine
## (2x2) and the Ruby Mining Facility (3x3). Unlike a ruby they aren't used up. They dig up rubies by themselves, which
## wait inside until the player taps the building, and stop when they are full. Cats come by and pay a little cash, as
## at any shop. MergeBoard keeps what is in each of them, and MergeAway adds what they dug while nobody was looking.
## Pictures: tools/ruby_mine/mine.py.

## Every ROUND seconds a mine digs up this many rubies, and it holds this many, for each level.
const ROUND := 600.0
const RUBIES: Array[int] = [1, 2, 5]
const CAPACITY: Array[int] = [50, 65, 100]
## What a customer pays, and where customers go (like MergeCustomers.SEATS; true: it looks left).
const PAY: Array[float] = [2.0, 2.5, 4.0]
const SEATS: Array = [
	[[3.2, 6.2, 2.0, true]],
	[[-5.8, 6.2, 2.0, false], [3.2, 6.4, 2.0, true]],
	[[-9.6, 8.8, 2.0, false], [-0.6, 9.6, 2.0, true], [9.4, 8.6, 2.0, true]],
]
const PROPS := preload("res://assets/merge/mine_props.png")  # The gem a cat takes home.
const PROP_KINDS := 3
## A bubble shows over a mine once it is this full.
const READY := preload("res://assets/merge/mine_ready.png")
const READY_SHARE := 0.1


## 0 to 2 for the three mines.
static func step_of(item_id: int) -> int:
	return clampi(item_id - MergeBoard.RUBY_MINE, 0, RUBIES.size() - 1)


static func per_round(item_id: int) -> int:
	return RUBIES[step_of(item_id)]


static func capacity(item_id: int) -> int:
	return CAPACITY[step_of(item_id)]


## "1 ruby every 10 min. Holds up to 50", with what is inside first if `inside` is given.
static func describe(item_id: int, inside: int = -1) -> String:
	var line := Loc.t("mine.rate", [per_round(item_id), roundi(ROUND / 60.0)])
	if inside < 0:
		return line + "\n" + Loc.t("mine.holds", [capacity(item_id)])
	return Loc.t("mine.inside", [inside, capacity(item_id)]) + "\n" + line
