class_name GameShops
extends RefCounted

## Normal buildings that merge like a Juice Stand and have a mini-game of their own, which used to be in the menu
## of a grand building. One entry each, by the first item of its line; almost everything about such a building
## follows from it (its name, popup and Play button, Quick Play, XP, daily missions, seats, pay, the ruby for
## a merge).
##
## To add one: an entry here, its mode out of the grand building's list in GameMode and in DailyMissions, its
## item in QuickPlayModal.GAMES, its pictures, line and sizes in MergeBoard, its price and shop tab in Economy, its
## level in Levels (OPENS and BUILDINGS), its lights in MergeNight (LIGHTS and GLOW_FILES), a place for each level on
## ShowcaseIsland, and these texts in every language: merge.<name>_1 to _3, <name>.prompt and store.desc_<first item>.

## "from": the grand building the game comes from. "pay": what a customer pays, for each level. "seats": where
## customers go, for each level, like MergeCustomers.SEATS; true as the fourth value makes the cat face left, false right.
## "food" (can be left out: they have juice) is what they eat: a sheet of 24x20 frames with "kinds" foods of 3 frames each
## (whole, bitten, nearly gone) next to each other, and "pose": "fruit" (picks it from a display) or "cake" (gets it served).
## "gift": instead, they get one of three things to hold: the first of them on MergeCustomers.SHOP_PROPS.
## "on_water": it stands on open water, on a deck of its own (its picture goes on MergeBoard.PIER_DROP below its tiles).
const ALL := {
	107: {
		"name": "dock", "mode": GameMode.Mode.HOOK, "from": MergeBoard.SUMMER_ISLAND, "on_water": true, "pay": [4.0, 4.5, 7.0],
		"seats": [
			[[-0.4, 2.4, 0.0, true]],
			[[-4.4, 6.0, 0.0, true], [6.4, 3.6, 0.0, false]],
			[[-8.4, 9.6, 0.0, true], [10.8, 1.6, 0.0, false], [7.6, 10.0, 0.0, true]],
		],
	},
	110: {
		"name": "cheese", "mode": GameMode.Mode.WHACK, "from": MergeBoard.HARVEST, "pay": [2.5, 2.75, 4.25],
		"food": {"sheet": preload("res://assets/merge/cheese_props.png"), "kinds": 1, "pose": "fruit"},
		# Beside the burrows, so that the rats stay in sight.
		"seats": [
			[[5.0, 3.0, 0.0]],
			[[-4.0, 6.0, 1.0], [8.0, 1.0, 1.0]],
			[[1.0, 8.0, 1.0], [8.0, 1.0, 1.0], [8.5, -4.5, 1.0]],
		],
	},
	113: {
		"name": "record", "mode": GameMode.Mode.DJ, "from": MergeBoard.FESTIVAL, "pay": [3.5, 3.75, 4.5],
		"seats": [  # In front of the crates.
			[[0.2, 6.0, 0.0, false]],
			[[-5.3, 8.8, 0.0, false], [8.8, -4.8, 0.0, true]],
			[[-9.4, 12.6, 0.0, false], [12.6, -6.6, 0.0, true], [2.2, 12.6, 0.0, false], [12.6, 0.4, 0.0, true]],
		],
	},
	116: {
		"name": "studio", "mode": GameMode.Mode.DANCE, "from": MergeBoard.FESTIVAL, "pay": [3.75, 4.0, 5.5],
		"seats": [  # On the light floor (SPOTS in tools/dance_studio/studio.py).
			[[0.4, 0.9, 5.0, false]],
			[[-5.2, 5.6, 5.0, false], [1.2, 4.6, 5.0, true]],
			[[-8.6, 8.4, 5.0, false], [-2.6, 7.6, 5.0, true], [3.8, 6.8, 5.0, false]],
		],
	},
	119: {
		"name": "guitar", "mode": GameMode.Mode.BAND, "from": MergeBoard.FESTIVAL, "pay": [4.0, 4.5, 6.5],
		"seats": [  # Around the buskers, so that they stay in sight.
			[[6.0, -0.4, 0.0, true]],
			[[-3.0, 9.4, 0.0, false], [9.4, -2.0, 0.0, true]],
			[[-1.6, 13.4, 0.0, false], [13.0, -6.4, 0.0, true], [13.0, 1.2, 0.0, true]],
		],
	},
	122: {
		"name": "farm", "mode": GameMode.Mode.GUARD, "from": MergeBoard.HARVEST, "pay": [3.75, 4.0, 4.75],
		"food": {"sheet": preload("res://assets/merge/farm_props.png"), "kinds": 3, "pose": "fruit"},
		"seats": [  # On the path and beside the beds.
			[[-1.6, 6.0, 0.0, false]],
			[[-2.4, 6.6, 1.0, false], [8.8, 4.6, 0.0, true]],
			[[-10.4, 12.8, 0.0, false], [-3.4, 8.0, 1.0, false], [12.8, 7.4, 0.0, true], [12.8, -1.0, 0.0, true]],
		],
	},
	125: {
		"name": "bar", "mode": GameMode.Mode.SIP, "from": MergeBoard.HARVEST, "pay": [4.0, 4.25, 6.25],
		"seats": [  # Beside the counter, and on its fruit cushions (SPOTS in tools/juice_bar/bar.py), so that the drinks stay in sight.
			[[6.0, 0.6, 0.0, true]],
			[[3.4, 7.0, 4.5, false], [9.0, -0.4, 0.0, true]],
			[[-9.4, 10.4, 4.5, false], [5.6, 10.4, 4.5, false], [12.8, 3.4, 0.0, true]],
		],
	},
	128: {
		"name": "ice", "mode": GameMode.Mode.IGLOO, "from": MergeBoard.SKI_RESORT, "pay": [4.75, 5.25, 7.75],
		"food": {"sheet": preload("res://assets/merge/ice_shop_props.png"), "kinds": 3, "pose": "cake"},  # Ice lollies.
		# On the right, so that the cats at work stay in sight.
		"seats": [
			[[5.4, -1.0, 0.0, true]],
			[[9.8, 2.4, 0.0, true], [9.8, -4.2, 0.0, true]],
			[[13.4, 9.0, 0.0, true], [13.4, 2.6, 0.0, true], [13.4, -3.8, 0.0, true]],
		],
	},
	131: {
		"name": "ski_shop", "mode": GameMode.Mode.SKI, "from": MergeBoard.SKI_RESORT, "pay": [4.25, 4.5, 7.25],
		"seats": [  # At the rack, or where there's room to try skis on (see MergeCustomers.SKI_SEATS).
			[[1.2, 2.9, 3.0, false]],
			[[1.5, 6.3, 3.0, false], [6.4, -1.6, 3.0, true]],
			[[4.4, 9.2, 3.0, false], [9.4, -1.6, 3.0, true], [-2.6, 9.6, 3.0, true]],
		],
	},
	134: {
		"name": "cabin", "mode": GameMode.Mode.ICE_HOLES, "from": MergeBoard.SKI_RESORT, "pay": [4.0, 4.25, 6.25],
		"food": {"sheet": preload("res://assets/merge/ice_cabin_props.png"), "kinds": 2, "pose": "fruit"},
		"seats": [  # Beside the pond, so that the cats that fish and their holes stay in sight.
			[[6.2, -0.6, 0.0, true]],
			[[4.2, 10.2, 0.0, false], [9.6, -1.4, 0.0, true]],
			[[-3.5, 14.0, 0.0, false], [14.0, -4.6, 0.0, true], [13.6, 8.4, 0.0, true]],
		],
	},
	137: {
		"name": "coconut", "mode": GameMode.Mode.COCO, "from": MergeBoard.SUMMER_ISLAND, "pay": [4.25, 4.5, 6.5],
		"food": {"sheet": preload("res://assets/merge/coconut_props.png"), "kinds": 1, "pose": "fruit"},
		"seats": [  # Beside the table, so that the shells stay in sight.
			[[5.8, 0.6, 0.0, true]],
			[[6.4, 6.4, 2.0, true], [9.2, -0.6, 0.0, true]],
			[[2.6, 13.4, 0.0, false], [12.8, 6.6, 0.0, true], [12.8, -0.4, 0.0, true]],
		],
	},
	140: {
		"name": "booth", "mode": GameMode.Mode.SHOOTER, "from": MergeBoard.SUMMER_ISLAND, "pay": [4.0, 4.5, 6.5],
		"seats": [  # In front of the counter, beside the targets (SPOTS in tools/carnival_booth/booth.py).
			[[6.0, 0.6, 0.0, true]],
			[[-1.2, 7.4, 2.0, false], [9.2, 4.0, 0.0, true]],
			[[-6.6, 10.6, 2.0, false], [4.4, 10.6, 2.0, true], [13.0, 6.4, 0.0, true]],
		],
	},
	143: {
		"name": "tile_shop", "mode": GameMode.Mode.PYRAMID, "from": MergeBoard.DESERT_EMPIRE, "pay": [4.25, 4.5, 6.5], "gift": 0,
		"seats": [  # Beside the painter, so that the picture stays in sight.
			[[5.8, 0.2, 0.0, true]],
			[[-2.0, 9.6, 0.0, false], [9.4, 0.6, 0.0, true]],
			[[-5.0, 13.2, 0.0, false], [2.4, 13.2, 0.0, false], [13.2, -1.0, 0.0, true]],
		],
	},
	146: {
		"name": "camel_stable", "mode": GameMode.Mode.CARAVAN, "from": MergeBoard.DESERT_EMPIRE, "pay": [4.25, 4.5, 6.5], "gift": 3,
		"seats": [  # Beside the camels.
			[[5.8, 0.2, 0.0, true]],
			[[4.8, 5.4, 2.0, true], [9.4, -1.0, 0.0, true]],
			[[-4.0, 13.2, 0.0, false], [0.4, 10.4, 2.0, false], [13.2, 1.6, 0.0, true]],
		],
	},
	149: {
		"name": "museum", "mode": GameMode.Mode.DIG, "from": MergeBoard.DESERT_EMPIRE, "pay": [4.25, 4.5, 6.5], "gift": 6,
		"seats": [  # Beside the dig, so that the find stays in sight.
			[[5.8, 0.0, 0.0, true]],
			[[5.6, 4.6, 2.0, true], [9.4, -0.6, 0.0, true]],
			[[4.0, 10.2, 2.0, true], [13.2, -4.6, 0.0, true], [13.2, 2.4, 0.0, true]],
		],
	},
	152: {
		"name": "lantern_shop", "mode": GameMode.Mode.GHOST, "from": MergeBoard.HAUNTED_MANOR, "pay": [4.75, 5.0, 7.25], "gift": 9,
		"seats": [  # SPOTS in tools/lantern_shop/shop.py.
			[[3.2, -1.2, 2.0, false]],
			[[-0.8, 6.8, 2.0, false], [6.6, 1.4, 2.0, true]],
			[[-3.4, 10.0, 2.0, false], [5.6, 9.8, 2.0, true], [9.8, 3.0, 2.0, false]],
		],
	},
	155: {
		"name": "hedge_maze", "mode": GameMode.Mode.MAZE, "from": MergeBoard.HAUNTED_MANOR, "pay": [4.75, 5.0, 7.25], "gift": 12,
		"seats": [  # SPOTS in tools/hedge_maze/maze.py, and beside the hedge.
			[[5.6, 1.4, 0.0, true]],
			[[-1.9, 6.4, 2.0, false], [9.4, 1.6, 0.0, true]],
			[[-3.4, 10.4, 2.0, false], [6.4, 10.2, 2.0, true], [13.2, 2.0, 0.0, true]],
		],
	},
	158: {
		"name": "pub", "mode": GameMode.Mode.POUR, "from": MergeBoard.HAUNTED_MANOR, "pay": [4.75, 5.0, 7.25], "gift": 15,
		"seats": [  # SPOTS in tools/midnight_pub/pub.py. They get a mug of soda.
			[[3.4, -1.0, 2.0, false]],
			[[-1.6, 7.0, 2.0, false], [6.8, 2.6, 2.0, true]],
			[[-4.4, 10.2, 2.0, false], [4.2, 9.8, 2.0, true], [10.2, 4.4, 2.0, false]],
		],
	},
}


## Whether an item is one of these buildings, at any level.
static func has(item_id: int) -> bool:
	return ALL.has(_first(item_id))


## Its entry, or {}.
static func info(item_id: int) -> Dictionary:
	return ALL.get(_first(item_id), {})


static func _first(item_id: int) -> int:
	return int((MergeBoard.LINES[MergeBoard.line_of(item_id)] as Array)[0])


static func mode_of(item_id: int) -> int:
	return int(info(item_id)["mode"])


static func name_key(item_id: int) -> String:
	return "merge.%s_%d" % [info(item_id)["name"], MergeBoard.tier_of(item_id) + 1]


static func prompt_key(item_id: int) -> String:
	return "%s.prompt" % info(item_id)["name"]


static func pay_for(item_id: int) -> float:
	return info(item_id)["pay"][MergeBoard.tier_of(item_id)]


static func seats_for(item_id: int) -> Array:
	return info(item_id)["seats"][MergeBoard.tier_of(item_id)]


static func is_on_water(item_id: int) -> bool:
	return bool(info(item_id).get("on_water", false))


## Every mini-game that has moved to a building of its own.
static func modes() -> Array[int]:
	var out: Array[int] = []
	for entry: Dictionary in ALL.values():
		out.append(int(entry["mode"]))
	return out


## The grand building a game used to be played at.
static func old_home(mode: int) -> int:
	for entry: Dictionary in ALL.values():
		if int(entry["mode"]) == mode:
			return int(entry["from"])
	return -1


## The names of the buildings that took over the games of a grand building, for when its own menu is empty.
static func names_from(grand: int) -> PackedStringArray:
	var out := PackedStringArray()
	for first: int in ALL:
		if int(ALL[first]["from"]) == grand:
			out.append(Loc.t("merge.%s_2" % ALL[first]["name"]))
	return out
