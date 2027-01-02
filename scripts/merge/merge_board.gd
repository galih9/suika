class_name MergeBoard
extends Node2D

## Merge Mode board: a floating isometric grass island made of checkerboard tiles.
## Items sit on tiles; drag one onto an empty tile to move it, onto a matching item to merge
## both into the next level, or onto a different item to swap places.
## Most items fill one tile; the big Juice Stand tiers fill 2x2 tiles (see ITEM_SIZES). An item is
## saved at its anchor cell, the footprint's back corner (smallest x and y).
## The island is saved in SaveManager; the Store adds bought boxes through add_box_to_save().
## View: pinch or mouse wheel zooms, dragging empty space (or two fingers) pans around.
## Land: the island is made of 8x8 plots. Plot (0, 0) is free; more are bought in expand mode,
## one plot to the north (-y), south (+y), east (+x) or west (-x) of land already owned.
## Each plot has a look (see LAND_SHEETS), saved in SaveManager. Potions change it: dragged out of the
## stash and let go over a plot, they're used up. Water only holds Piers, and the front half of a Boat
## Shop. A tile with a Pier counts as dry ground: anything can stand on it.

## new_level is the merged item's id (see ITEM_TEXTURES); tier_of() gives its level in its line.
signal merged(new_level: int, screen_pos: Vector2)
## A merge was refused because the bigger result has no free space around the target.
signal merge_blocked(screen_pos: Vector2, size: int)
## A ruby turned up. If `landed` is false there was no free tile for it, and it went into the wallet.
signal ruby_dropped(screen_pos: Vector2, landed: bool)
## Rubies from a mine went straight into the wallet: it was put away, or two full ones merged.
signal mine_emptied(amount: int, screen_pos: Vector2)
## A Juice Stand customer paid (see MergeCustomers); screen_pos is where to show the cash.
signal customer_paid(amount: int, screen_pos: Vector2)
## The cats working on a grand building got their wages.
signal wages_paid(amount: int, screen_pos: Vector2)
## A phase of a grand building is finished (phases_done counts from 1).
signal grand_phase_done(item_id: int, phases_done: int, screen_pos: Vector2)
## A forest the Fire Hazard Potion was used on bursts into flames.
signal forest_burnt(screen_pos: Vector2)
## Something was teleported into the cardboard box, or destroyed by the Purgatory Potion.
signal item_vanished(screen_pos: Vector2, destroyed: bool)
## There is no cash left to pay every cat working on a grand building.
signal grand_broke(item_id: int)
## That customer paid double thanks to a Lucky Cat.
signal customer_lucky(screen_pos: Vector2)
## The player tapped (pressed and released without dragging) an item at anchor `cell`.
signal item_tapped(item_id: int, screen_pos: Vector2, cell: Vector2i)
## The board moved or zoomed (screen positions of plots changed).
signal view_changed
## The island grew; the scene should re-run its layout.
signal land_changed
## An item on the island was picked up (true), or let go of (false).
signal drag_changed(dragging: bool)
## An item on the island was let go of over the cardboard box, and is in it now.
signal boxed(item_id: int)
## The last change can be undone, or not anymore (see undo).
signal undo_changed(available: bool)

const TILE_TEXTURES: Array[Texture2D] = [
	preload("res://assets/merge/grass_a.png"),
	preload("res://assets/merge/grass_b.png"),
]
## The looks a land plot can have. They are saved by number, and the potion that gives look n is item
## POTION + n, so only ever add new ones at the end.
enum Land { SPRING, FALL, WINTER, SUMMER, DESERT, ORIENTAL, BLOSSOM, GRAVE, ANCIENT, WATER }
## Tile sheets of every look but spring, which is the grass above (see tools/generate_land_assets.gd).
const LAND_SHEETS := {
	Land.FALL: preload("res://assets/merge/land_fall.png"),
	Land.WINTER: preload("res://assets/merge/land_winter.png"),
	Land.SUMMER: preload("res://assets/merge/land_summer.png"),
	Land.DESERT: preload("res://assets/merge/land_desert.png"),
	Land.ORIENTAL: preload("res://assets/merge/land_oriental.png"),
	Land.BLOSSOM: preload("res://assets/merge/land_blossom.png"),
	Land.GRAVE: preload("res://assets/merge/land_grave.png"),
	Land.ANCIENT: preload("res://assets/merge/land_ancient.png"),
	Land.WATER: preload("res://assets/merge/land_water.png"),
}
const WATER_FOAM := preload("res://assets/merge/water_foam.png")
## Main colour of each look, for the splash when a potion is poured.
const LAND_COLORS: Array[Color] = [Color("#7FD65E"), Color("#F08A2C"), Color("#FFFFFF"), Color("#FFDC4A"), Color("#EBCB84"), Color("#4F9F4A"), Color("#FF9FC2"), Color("#7F848E"), Color("#6680B4"), Color("#48B4EA")]
const TILE_SIZE := Vector2(32.0, 28.0)
const LAND_DETAIL_EVERY := 7  # About one tile in this many has a small detail on it.
const WATER_STEPS := 3
const WATER_STEP_TIME := 0.5
const POUR_SPEED := 14.0  # Tiles a second a new look spreads from where the potion landed.
const ITEM_TEXTURES: Array[Texture2D] = [
	preload("res://assets/merge/box_1.png"),
	preload("res://assets/merge/box_2.png"),
	preload("res://assets/merge/box_3.png"),
	preload("res://assets/merge/juice_1.png"),
	preload("res://assets/merge/juice_2.png"),
	preload("res://assets/merge/juice_3.png"),
	preload("res://assets/merge/juice_4.png"),
	preload("res://assets/merge/juice_5.png"),
	preload("res://assets/merge/juice_6.png"),
	preload("res://assets/merge/bush_1.png"),  # Bushes: a row of variations, see item_texture().
	preload("res://assets/merge/forest.png"),
	preload("res://assets/merge/toilet.png"),
	preload("res://assets/merge/cherry.png"),
	preload("res://assets/merge/trash.png"),
	preload("res://assets/merge/path.png"),  # Autotile sheets: see item_texture().
	preload("res://assets/merge/hedge.png"),
	preload("res://assets/merge/dojo_1.png"),
	preload("res://assets/merge/dojo_2.png"),
	preload("res://assets/merge/pond.png"),
	preload("res://assets/merge/vending_1.png"),
	preload("res://assets/merge/vending_2.png"),
	preload("res://assets/merge/vending_3.png"),
	preload("res://assets/merge/pine.png"),
	preload("res://assets/merge/flowerbed.png"),
	preload("res://assets/merge/fence.png"),
	preload("res://assets/merge/bench.png"),
	preload("res://assets/merge/fountain.png"),
	preload("res://assets/merge/lantern.png"),
	preload("res://assets/merge/bamboo.png"),
	preload("res://assets/merge/grill.png"),
	preload("res://assets/merge/fruit_1.png"),
	preload("res://assets/merge/fruit_2.png"),
	preload("res://assets/merge/fruit_3.png"),
	preload("res://assets/merge/bush_2.png"),
	preload("res://assets/merge/bush_3.png"),
	preload("res://assets/merge/orchard.png"),
	preload("res://assets/merge/bakery.png"),
	preload("res://assets/merge/cafe.png"),
	preload("res://assets/merge/cat_tree.png"),
	preload("res://assets/merge/lucky_cat.png"),  # Moving items are a row of frames: see ITEM_FRAMES.
	preload("res://assets/merge/speaker.png"),
	preload("res://assets/merge/signpost.png"),
	preload("res://assets/merge/tip_jar.png"),
	preload("res://assets/merge/campfire.png"),
	preload("res://assets/merge/cat_box.png"),
	preload("res://assets/merge/yarn.png"),
	preload("res://assets/merge/hammock.png"),
	preload("res://assets/merge/picnic.png"),
	preload("res://assets/merge/swing.png"),
	preload("res://assets/merge/snowman.png"),
	preload("res://assets/merge/fairy_lights.png"),
	preload("res://assets/merge/potion_spring.png"),
	preload("res://assets/merge/potion_fall.png"),
	preload("res://assets/merge/potion_winter.png"),
	preload("res://assets/merge/potion_summer.png"),
	preload("res://assets/merge/potion_desert.png"),
	preload("res://assets/merge/potion_oriental.png"),
	preload("res://assets/merge/potion_blossom.png"),
	preload("res://assets/merge/potion_grave.png"),
	preload("res://assets/merge/potion_ancient.png"),
	preload("res://assets/merge/potion_poseidon.png"),
	preload("res://assets/merge/decor_maple.png"),
	preload("res://assets/merge/decor_pumpkins.png"),
	preload("res://assets/merge/decor_scarecrow.png"),
	preload("res://assets/merge/decor_igloo.png"),
	preload("res://assets/merge/decor_snowy_pine.png"),
	preload("res://assets/merge/decor_ice_cat.png"),
	preload("res://assets/merge/decor_beach.png"),
	preload("res://assets/merge/decor_palm.png"),
	preload("res://assets/merge/decor_sandcastle.png"),
	preload("res://assets/merge/decor_pyramid.png"),
	preload("res://assets/merge/decor_cactus.png"),
	preload("res://assets/merge/decor_pots.png"),
	preload("res://assets/merge/decor_torii.png"),
	preload("res://assets/merge/decor_bonsai.png"),
	preload("res://assets/merge/decor_lanterns.png"),
	preload("res://assets/merge/decor_flower_arch.png"),
	preload("res://assets/merge/decor_heart.png"),
	preload("res://assets/merge/decor_tulips.png"),
	preload("res://assets/merge/decor_crypt.png"),
	preload("res://assets/merge/decor_tombstone.png"),
	preload("res://assets/merge/decor_dead_tree.png"),
	preload("res://assets/merge/decor_portal.png"),
	preload("res://assets/merge/decor_obelisk.png"),
	preload("res://assets/merge/decor_columns.png"),
	preload("res://assets/merge/pier.png"),
	preload("res://assets/merge/boat_shop.png"),
	preload("res://assets/merge/festival_3.png"),
	preload("res://assets/merge/potion_day.png"),
	preload("res://assets/merge/potion_night.png"),
	preload("res://assets/merge/potion_rain.png"),
	preload("res://assets/merge/potion_storm.png"),
	preload("res://assets/merge/potion_sand.png"),
	preload("res://assets/merge/potion_snow.png"),
	preload("res://assets/merge/potion_leaves.png"),
	preload("res://assets/merge/ruby_1.png"),
	preload("res://assets/merge/ruby_2.png"),
	preload("res://assets/merge/ruby_3.png"),
	preload("res://assets/merge/potion_fire.png"),
	preload("res://assets/merge/potion_teleport.png"),
	preload("res://assets/merge/potion_purgatory.png"),
	preload("res://assets/merge/harvest_4.png"),
	preload("res://assets/merge/ski_5.png"),
	preload("res://assets/merge/ring_center.png"),
	preload("res://assets/merge/summer_3.png"),
	preload("res://assets/merge/empire_6.png"),
	preload("res://assets/merge/manor_6.png"),
	preload("res://assets/merge/dock_1.png"),
	preload("res://assets/merge/dock_2.png"),
	preload("res://assets/merge/dock_3.png"),
	preload("res://assets/merge/cheese_1.png"),
	preload("res://assets/merge/cheese_2.png"),
	preload("res://assets/merge/cheese_3.png"),
	preload("res://assets/merge/record_1.png"),  # The records turn: see ITEM_FRAMES.
	preload("res://assets/merge/record_2.png"),
	preload("res://assets/merge/record_3.png"),
	preload("res://assets/merge/studio_1.png"),  # The lights change: see ITEM_FRAMES.
	preload("res://assets/merge/studio_2.png"),
	preload("res://assets/merge/studio_3.png"),
	preload("res://assets/merge/guitar_1.png"),  # The buskers play: see ITEM_FRAMES.
	preload("res://assets/merge/guitar_2.png"),
	preload("res://assets/merge/guitar_3.png"),
	preload("res://assets/merge/farm_1.png"),  # The guard cat looks round and the flag waves: see ITEM_FRAMES.
	preload("res://assets/merge/farm_2.png"),
	preload("res://assets/merge/farm_3.png"),
	preload("res://assets/merge/bar_1.png"),  # A drink slides down the counter: see ITEM_FRAMES.
	preload("res://assets/merge/bar_2.png"),
	preload("res://assets/merge/bar_3.png"),
	preload("res://assets/merge/ice_shop_1.png"),  # Cats saw and stack ice: see ITEM_FRAMES.
	preload("res://assets/merge/ice_shop_2.png"),
	preload("res://assets/merge/ice_shop_3.png"),
	preload("res://assets/merge/ski_shop_1.png"),  # The chimney smokes: see ITEM_FRAMES.
	preload("res://assets/merge/ski_shop_2.png"),
	preload("res://assets/merge/ski_shop_3.png"),
	preload("res://assets/merge/ice_cabin_1.png"),  # The cats fish and the stove smokes: see ITEM_FRAMES.
	preload("res://assets/merge/ice_cabin_2.png"),
	preload("res://assets/merge/ice_cabin_3.png"),
	preload("res://assets/merge/coconut_1.png"),  # A cat shuffles the shells: see ITEM_FRAMES.
	preload("res://assets/merge/coconut_2.png"),
	preload("res://assets/merge/coconut_3.png"),
	preload("res://assets/merge/booth_1.png"),  # A fruit knocks a target down and the bulbs blink: see ITEM_FRAMES.
	preload("res://assets/merge/booth_2.png"),
	preload("res://assets/merge/booth_3.png"),
	preload("res://assets/merge/tiles_1.png"),
	preload("res://assets/merge/tiles_2.png"),
	preload("res://assets/merge/tiles_3.png"),
	preload("res://assets/merge/camel_1.png"),
	preload("res://assets/merge/camel_2.png"),
	preload("res://assets/merge/camel_3.png"),
	preload("res://assets/merge/museum_1.png"),
	preload("res://assets/merge/museum_2.png"),
	preload("res://assets/merge/museum_3.png"),
	preload("res://assets/merge/lantern_shop_1.png"),
	preload("res://assets/merge/lantern_shop_2.png"),
	preload("res://assets/merge/lantern_shop_3.png"),
	preload("res://assets/merge/maze_1.png"),
	preload("res://assets/merge/maze_2.png"),
	preload("res://assets/merge/maze_3.png"),
	preload("res://assets/merge/pub_1.png"),
	preload("res://assets/merge/pub_2.png"),
	preload("res://assets/merge/pub_3.png"),
	preload("res://assets/merge/mine_1.png"),  # What Royal Rubies merge into: see RubyMine.
	preload("res://assets/merge/mine_2.png"),
	preload("res://assets/merge/mine_3.png"),
	preload("res://assets/merge/castle_3.png"),
	preload("res://assets/merge/tournament_3.png"),
]

## Source-pixel geometry (see tools/generate_merge_assets.gd).
const TILE_HALF := Vector2(16.0, 8.0)  # Half a tile step on screen: (x, y) per grid unit.
const TILE_ANCHOR := Vector2(16.0, 8.0)  # Tile image pixel that sits on the cell centre.
const ITEM_ANCHOR := Vector2(16.0, 32.0)  # Box image pixel that sits on the cell centre.
const GRID_SIZE := 8  # Tiles per side of one land plot.
const PLOT_DIRS: Array[Vector2i] = [Vector2i(0, -1), Vector2i(0, 1), Vector2i(1, 0), Vector2i(-1, 0)]

## Item ids are saved as ints. Each line merges tier by tier up to its last id.
## Line 0: cardboard box, blue crate, gift box.
## Line 1: juice table, cart, stand (1x1), then juice corner, bar and store (2x2).
## Tapping any Juice Stand tier offers the falling-fruit game.
## Line 2: the Bush (3 tiers). Customers walk out of bushes; bigger ones send more of them. Every
## bush has one of BUSH_LOOKS looks, which doesn't matter for merging.
## Line 3: the Forest, a 2x2 obstacle that can't be moved, merged or bought. Tap it to clear it.
## Lines 4-6: support items (Toilet, Cherry Blossom, Trash Can) that boost Juice Stands in range.
## Lines 7-8: decorations (Pathway, Hedge) that join up with their neighbours.
## Line 9: the Dojo (2x2, 2 tiers): tap it to play Slash; customers go inside to train.
## Then the Grill Stall (2x2, 1 tier): two customers at a time sit on its stools for skewers.
## Last line: the Fruit Shop: a fruit crate (1x1), a glass fruit counter (2x1) and a fruit stall
## (2x2), serving 1, 2 and 3 customers at a time.
## And the Apple Orchard (2x2, 1 tier): four apple trees; up to 4 cats catch apples in front of it.
## And the Bakery (2x2, 1 tier): up to 3 cats eat cake on the cushions round it.
## And the Cat Café (3x3, 1 tier): up to 4 cats sit at its two tables with a drink or cake.
## Then cat furniture: five support items that help every kind of shop in range (Cat Tree, Lucky
## Cat, Speaker, Signpost, Tip Jar), decorations cats play with on their way home (Campfire,
## Cardboard Box, Yarn Ball, Hammock, Picnic Blanket, Swing) and the festive Snowman and Fairy Lights.
## Then the potions: never on the island themselves, they give a land plot another look.
## Then decorations made to go with each land look, three for each (they can stand on any land).
## Last, two for the water: the Pier, a deck other items stand on, and the Boat Shop (2x2), which has
## its back half on dry ground and its front half in the water (see MergeBoats).
## And the grand buildings, built in phases by cats the player pays (see MergeGrand): the Cat Music
## Festival (8x8).
## Last, the sky potions: used up at once, they turn the sky over the whole island to day or night, or
## bring rain, a thunderstorm, a desert storm, snow or falling leaves (see MergeWeather).
## And rubies (3 levels, then three mines that dig up more of them: see RubyMine), never sold: they drop when a building levels up, or now and then by a shop
## that is as busy as it gets (see drop_ruby). Tap one to collect it. The Fire Hazard Potion, bought
## with rubies, burns down every Forest on the land it is dragged to. The Teleportation Potion puts everything else
## there in the cardboard box, and the Purgatory Potion destroys it all and leaves rubies.
## Then the second and third grand buildings, the Cat Harvest Market (9x9) and the Winter Skiing Resort (10x15).
## Then the buildings with a mini-game of their own (see GameShops): the Fishing Dock (1x1, 2x2, 3x3), on open water,
## and the Cheese Shop (1x1, then 2x2 twice), with rats that look out of their burrows.
## And the Lifebuoy Ring Center (2x1), where cats take a life ring to swim over water (see MergeRings).
const LINES: Array = [[0, 1, 2], [3, 4, 5, 6, 7, 8], [9, 33, 34], [10], [11], [12], [13], [14], [15], [16, 17], [18], [19], [20], [21], [22], [23], [24], [25], [26], [27], [28], [29], [30, 31, 32], [35], [36], [37], [38], [39], [40], [41], [42], [43], [44], [45], [46], [47], [48], [49], [50], [51], [52], [53], [54], [55], [56], [57], [58], [59], [60], [61], [62], [63], [64], [65], [66], [67], [68], [69], [70], [71], [72], [73], [74], [75], [76], [77], [78], [79], [80], [81], [82], [83], [84], [85], [86], [87], [88], [89], [90], [91], [92], [93], [94], [95, 96, 97, 161, 162, 163], [98], [99], [100], [101], [102], [103], [104], [105], [106], [107, 108, 109], [110, 111, 112], [113, 114, 115], [116, 117, 118], [119, 120, 121], [122, 123, 124], [125, 126, 127], [128, 129, 130], [131, 132, 133], [134, 135, 136], [137, 138, 139], [140, 141, 142], [143, 144, 145], [146, 147, 148], [149, 150, 151], [152, 153, 154], [155, 156, 157], [158, 159, 160], [164], [165]]
const MAX_LEVEL := 2  # Last tier of the box line (zero-based).
const BOX := 0
const JUICE_STAND := 3
const BUSH := 9  # 9, 33, 34: Bush, Lush Bush, Grand Bush
const BUSH_LOOKS := 4  # Variations in each bush sheet: berries, camellias, hydrangeas, daisies.
const FOREST := 10
const TOILET := 11
const CHERRY := 12
const TRASH := 13
const PATH := 14
const HEDGE := 15
const DOJO := 16
const POND := 18  # 3x3 decoration
const VENDING := 19  # 19, 20, 21: red, blue and yellow vending machines
const PINE := 22
const FLOWERBED := 23
const FENCE := 24
const BENCH := 25
const FOUNTAIN := 26  # 2x2
const LANTERN := 27
const BAMBOO := 28
const GRILL := 29  # 2x2 production item, one tier
const FRUIT_SHOP := 30  # 30, 31, 32: Fruit Crate (1x1), Fruit Counter (2x1), Fruit Stall (2x2)
const ORCHARD := 35  # 2x2 production item, one tier
const BAKERY := 36  # 2x2 production item, one tier
const CAFE := 37  # 3x3 production item, one tier
const CAT_TREE := 38
const LUCKY_CAT := 39
const SPEAKER := 40
const SIGNPOST := 41
const TIP_JAR := 42
const CAMPFIRE := 43  # 2x2
const CAT_BOX := 44
const YARN := 45
const HAMMOCK := 46  # 2x1
const PICNIC := 47  # 2x2
const SWING := 48  # 2x1
const SNOWMAN := 49
const FAIRY_LIGHTS := 50  # Joins up like the Fence, with a second set of pieces for blinking.
const POTION := 51  # 51 to 60: one for each Land look, in the same order.
## 61 to 84: three for each Land look from FALL to ANCIENT, in the same order (spring and water have
## none). Their pictures come from tools/generate_land_decor.gd.
const LAND_DECOR := 61
const PORTAL := 82  # 2x1
const PIER := 85  # Not in _items: piers have a layer (and a save) of their own, under the items.
const BOAT_SHOP := 86  # 2x2
const FESTIVAL := 87  # 8x8, a grand building (see MergeGrand)
const DAY_POTION := 88
const NIGHT_POTION := 89
const RAIN_POTION := 90  # The weather potions, in the order of MergeWeather.Kind.
const STORM_POTION := 91
const SAND_POTION := 92
const SNOW_POTION := 93
const LEAVES_POTION := 94
const RUBY := 95  # 95, 96, 97: Ruby, Big Ruby, Royal Ruby
const FIRE_POTION := 98
const TELEPORT_POTION := 99
const PURGATORY_POTION := 100
const HARVEST := 101  # 9x9, a grand building
const SKI_RESORT := 102  # 10x15, a grand building
const SUMMER_ISLAND := 104  # 20x20 on open water, a grand building
const DESERT_EMPIRE := 105  # 25x25, a grand building
const HAUNTED_MANOR := 106  # 20x20, a grand building
const ANCIENT_CASTLE := 164  # 20x20, a grand building
const SUMMER_TOURNAMENT := 165  # 25x25, a grand building
const RING_CENTER := 103  # 2x1
const FISHING_DOCK := 107  # 107, 108, 109 (1x1, 2x2, 3x3), on open water (see GameShops)
const RECORD_SHOP := 113  # 113, 114, 115: Record Stand, Record Shop, Grand Record Shop (1x1, 2x2, 3x3; see GameShops)
const GUITAR_SHOP := 119  # 119, 120, 121: Busking Stage, Guitar Shop, Grand Guitar Shop (1x1, 2x2, 3x3; see GameShops)
const DANCE_STUDIO := 116  # 116, 117, 118: Little Dance Floor, Dance Studio, Grand Dance Studio (1x1, 2x2, 3x3; see GameShops)
const SKI_SHOP := 131  # 131, 132, 133: Ski Stand, Ski Shop, Grand Ski Shop (1x1, 2x2, 3x3; see GameShops)
const JUICE_BAR := 125  # 125, 126, 127: Smoothie Counter, Smoothie Bar, Grand Smoothie Bar (1x1, 2x2, 3x3; see GameShops). Not the Juice Stand line.
const CHEESE_SHOP := 110  # 110, 111, 112 (1x1, 2x2, 2x2)
const ICE_WORKSHOP := 128  # 128, 129, 130: Ice Stand, Ice Hut, Ice Workshop (1x1, 2x2, 3x3; see GameShops)
const FRUIT_FARM := 122  # 122, 123, 124: Fruit Stand, Small Farm, Fruit Farm (1x1, 2x2, 3x3; see GameShops)
const ICE_CABIN := 134  # 134, 135, 136: Fishing Hut, Ice Fishing Cabin, Grand Ice Fishing Cabin (1x1, 2x2, 3x3; see GameShops)
const COCONUT_STAND := 137  # 137, 138, 139: Coconut Stand, Coconut Hut, Grand Coconut Hut (1x1, 2x2, 3x3; see GameShops)
const CARNIVAL_BOOTH := 140  # 140, 141, 142: Carnival Stall, Carnival Booth, Grand Carnival Booth (1x1, 2x2, 3x3; see GameShops)
const TILE_WORKSHOP := 143  # 143, 144, 145: Little Tile Workshop, Tile Workshop, Grand Tile Workshop (1x1, 2x2, 3x3; see GameShops)
const CAMEL_STABLE := 146  # 146, 147, 148: Little Camel Stable, Camel Stable, Grand Camel Stable (1x1, 2x2, 3x3; see GameShops)
const TREASURE_MUSEUM := 149  # 149, 150, 151: Little Museum, Treasure Museum, Grand Treasure Museum (1x1, 2x2, 3x3; see GameShops)
const LANTERN_SHOP := 152  # 152, 153, 154: Lantern Stall, Lantern Shop, Grand Lantern Shop (1x1, 2x2, 3x3; see GameShops)
const HEDGE_MAZE := 155  # 155, 156, 157: Little Hedge Maze, Hedge Maze, Grand Hedge Maze (1x1, 2x2, 3x3; see GameShops)
const MIDNIGHT_PUB := 158  # 158, 159, 160: Little Midnight Pub, Midnight Pub, Grand Midnight Pub (1x1, 2x2, 3x3; see GameShops)
const RUBY_MINE := 161  # 161, 162, 163: Ruby Mining Cave, Deep Ruby Mine (2x2), Ruby Mining Facility (3x3), ruby levels 4 to 6 (see RubyMine)
const PIER_DROP := 8  # How far a pier's picture goes on below its tile, down to the water.
## Frames in the image of each item that moves.
const ITEM_FRAMES := {LUCKY_CAT: 3, SPEAKER: 3, TIP_JAR: 4, CAMPFIRE: 4, YARN: 4, HAMMOCK: 3, SWING: 5, FAIRY_LIGHTS: 2, PORTAL: 4, BOAT_SHOP: 2, 95: 4, 96: 4, 97: 4, 110: 4, 111: 4, 112: 4, 113: 8, 114: 8, 115: 8, 116: 8, 117: 8, 118: 8, 119: 8, 120: 8, 121: 8, 122: 8, 123: 8, 124: 8, 125: 8, 126: 8, 127: 8, 128: 8, 129: 8, 130: 8, 131: 8, 132: 8, 133: 8, 134: 8, 135: 8, 136: 8, 137: 12, 138: 12, 139: 12, 140: 8, 141: 8, 142: 8, 143: 12, 144: 12, 145: 12, 146: 12, 147: 12, 148: 12, 149: 12, 150: 12, 151: 12, 152: 8, 153: 8, 154: 8, 155: 12, 156: 12, 157: 12, 158: 8, 159: 8, 160: 8, 161: 8, 162: 8, 163: 8}
## A ruby lies still for a while, then a glint runs over it.
const RUBY_GLINT := [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 2, 3, 3]
const RECORD_TURN := [0, 1, 2, 3, 4, 5, 6, 7]
const ICE_WORK := [0, 1, 2, 3, 4, 5, 6, 7]
const STUDIO_LIGHTS := [0, 1, 2, 3, 4, 5, 6, 7]
## The cats at an Ice Fishing Cabin watch their floats for a while, then pull up a fish.
const ICE_FISHING := [0, 1, 2, 3, 0, 1, 2, 3, 0, 1, 2, 3, 4, 5, 6, 6, 7]
const SKI_SHOP_SMOKE := [0, 1, 2, 3, 4, 5, 6, 7]
## A drink slides down the bar in the first five frames, then waits for its cat.
const BAR_SLIDE := [0, 1, 2, 3, 4, 5, 6, 7, 5, 6, 7, 5, 6, 7]
## The rats at a Cheese Shop: hidden, then ears, then a good look round with a blink or two.
const RATS := [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 2, 2, 2, 2, 2, 2, 2, 3, 2, 2, 2, 2, 2, 2, 3, 2, 2, 2, 2, 1]
## The guard cat of a Fruit Farm looks right, then left, while the flag goes on waving.
const LOOKOUT := [0, 1, 2, 3, 0, 1, 2, 3, 0, 1, 2, 3, 0, 1, 2, 3, 0, 1, 2, 3, 4, 5, 6, 7, 4, 5, 6, 7, 4, 5, 6, 7, 4, 5, 6, 7]
## The middle shell is held up for a good look at the strawberry, then come three quick swaps.
const SHELL_GAME := [0, 1, 1, 1, 1, 1, 1, 1, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]
## A throw at the Carnival Booth, then the targets bob for a while.
const BOOTH_THROW := [0, 1, 2, 3, 4, 5, 6, 7, 0, 0, 7, 7, 0, 0, 7, 7]
## The Tile Workshop's cat paints a tile, then it sparkles.
const TILE_PAINTING := [0, 0, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 9, 10, 10, 11, 11]
## The camels chew, blink and dip their heads.
const CAMEL_REST := [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]
## The Treasure Museum's cat digs, and a find comes up and sparkles.
const MUSEUM_DIG := [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 10, 10, 11, 11]
const LANTERN_SWING := [0, 1, 2, 3, 4, 5, 6, 7]
## The ghost cat in the Hedge Maze stays down for a while, comes up, looks left and right, and hides again.
const MAZE_PEEK := [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 2, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5, 6, 6, 7, 7, 7, 7, 8, 8, 8, 8, 9, 9, 10, 11]
## Bubbles rise in the Midnight Pub's giant mug, its sign swings and the chimney smokes.
const PUB_BUBBLES := [0, 1, 2, 3, 4, 5, 6, 7]
## The cart of the Ruby Mining Cave stands in front for a while, goes in, and comes out again.
const MINE_CART := [0, 1, 2, 3, 0, 1, 2, 3, 0, 1, 2, 3, 4, 5, 6, 7, 6, 7, 6, 7, 5, 4]
## The winding wheels of the bigger mines turn.
const MINE_WORK := [0, 1, 2, 3, 4, 5, 6, 7]
## Those that keep moving by themselves: seconds a step, then the frame of each step. (The others
## move when a cat plays with them, or as a Tip Jar fills up.)
const ITEM_LOOPS := {
	LUCKY_CAT: [0.18, [0, 0, 0, 1, 2, 2, 1, 0, 1, 2, 2, 1]],
	SPEAKER: [0.25, [0, 1, 0, 2]],
	CAMPFIRE: [0.14, [0, 1, 2, 3]],
	FAIRY_LIGHTS: [0.7, [0, 1]],
	PORTAL: [0.16, [0, 1, 2, 3]],
	95: [0.09, RUBY_GLINT],
	96: [0.09, RUBY_GLINT],
	97: [0.09, RUBY_GLINT],
	113: [0.11, RECORD_TURN],
	114: [0.11, RECORD_TURN],
	115: [0.11, RECORD_TURN],
	119: [0.13, RECORD_TURN],  # Buskers that strum, and notes that float up.
	120: [0.13, RECORD_TURN],
	121: [0.13, RECORD_TURN],
	116: [0.13, STUDIO_LIGHTS],
	117: [0.13, STUDIO_LIGHTS],
	118: [0.13, STUDIO_LIGHTS],
	132: [0.15, SKI_SHOP_SMOKE],
	133: [0.15, SKI_SHOP_SMOKE],
	125: [0.13, BAR_SLIDE],
	126: [0.13, BAR_SLIDE],
	127: [0.13, BAR_SLIDE],
	128: [0.15, ICE_WORK],
	129: [0.15, ICE_WORK],
	130: [0.15, ICE_WORK],
	143: [0.2, TILE_PAINTING],
	144: [0.2, TILE_PAINTING],
	145: [0.2, TILE_PAINTING],
	146: [0.22, CAMEL_REST],
	147: [0.22, CAMEL_REST],
	148: [0.22, CAMEL_REST],
	149: [0.15, MUSEUM_DIG],
	150: [0.15, MUSEUM_DIG],
	151: [0.15, MUSEUM_DIG],
	152: [0.15, LANTERN_SWING],
	153: [0.15, LANTERN_SWING],
	154: [0.15, LANTERN_SWING],
	155: [0.11, MAZE_PEEK],
	156: [0.11, MAZE_PEEK],
	157: [0.11, MAZE_PEEK],
	158: [0.16, PUB_BUBBLES],
	159: [0.16, PUB_BUBBLES],
	160: [0.16, PUB_BUBBLES],
	161: [0.15, MINE_CART],
	162: [0.13, MINE_WORK],
	163: [0.13, MINE_WORK],
	140: [0.14, BOOTH_THROW],
	141: [0.14, BOOTH_THROW],
	142: [0.14, BOOTH_THROW],
	110: [0.12, RATS],
	111: [0.13, RATS],
	112: [0.11, RATS],
	122: [0.13, LOOKOUT],
	123: [0.14, LOOKOUT],
	124: [0.15, LOOKOUT],
	134: [0.2, ICE_FISHING],
	135: [0.21, ICE_FISHING],
	136: [0.19, ICE_FISHING],
	137: [0.13, SHELL_GAME],
	138: [0.14, SHELL_GAME],
	139: [0.15, SHELL_GAME],
}
## Decorations drawn from a 4x4 sheet of 32x40 frames, picked by which neighbours match:
## frame = north (y-1) 1 + east (x+1) 2 + south (y+1) 4 + west (x-1) 8.
const AUTOTILE_ITEMS: Array[int] = [PATH, HEDGE, FLOWERBED, FENCE, FAIRY_LIGHTS, PIER]
## Flat items drawn under everything else.
const GROUND_ITEMS: Array[int] = [PATH]
## Tint of each support item's influence area.
const SUPPORT_COLORS := {11: Color("#4FA6E2"), 12: Color("#FF8DB5"), 13: Color("#5CBF4A"), 38: Color("#4FB3A5"), 39: Color("#FFD04A"), 40: Color("#8E7BD0"), 41: Color("#FF9A6B"), 42: Color("#FFC46B")}
const NAME_KEYS := {9: "merge.bush", 33: "merge.bush_2", 34: "merge.bush_3", 10: "merge.forest", 11: "merge.toilet", 12: "merge.cherry", 13: "merge.trash", 14: "merge.path", 15: "merge.hedge", 18: "merge.pond", 19: "merge.vending_1", 20: "merge.vending_2", 21: "merge.vending_3", 22: "merge.pine", 23: "merge.flowerbed", 24: "merge.fence", 25: "merge.bench", 26: "merge.fountain", 27: "merge.lantern", 28: "merge.bamboo", 29: "merge.grill", 35: "merge.orchard", 36: "merge.bakery", 37: "merge.cafe", 38: "merge.cat_tree", 39: "merge.lucky_cat", 40: "merge.speaker", 41: "merge.signpost", 42: "merge.tip_jar", 43: "merge.campfire", 44: "merge.cat_box", 45: "merge.yarn", 46: "merge.hammock", 47: "merge.picnic", 48: "merge.swing", 49: "merge.snowman", 50: "merge.fairy_lights", 51: "merge.potion_spring", 52: "merge.potion_fall", 53: "merge.potion_winter", 54: "merge.potion_summer", 55: "merge.potion_desert", 56: "merge.potion_oriental", 57: "merge.potion_blossom", 58: "merge.potion_grave", 59: "merge.potion_ancient", 60: "merge.potion_poseidon", 61: "merge.decor_maple", 62: "merge.decor_pumpkins", 63: "merge.decor_scarecrow", 64: "merge.decor_igloo", 65: "merge.decor_snowy_pine", 66: "merge.decor_ice_cat", 67: "merge.decor_beach", 68: "merge.decor_palm", 69: "merge.decor_sandcastle", 70: "merge.decor_pyramid", 71: "merge.decor_cactus", 72: "merge.decor_pots", 73: "merge.decor_torii", 74: "merge.decor_bonsai", 75: "merge.decor_lanterns", 76: "merge.decor_flower_arch", 77: "merge.decor_heart", 78: "merge.decor_tulips", 79: "merge.decor_crypt", 80: "merge.decor_tombstone", 81: "merge.decor_dead_tree", 82: "merge.decor_portal", 83: "merge.decor_obelisk", 84: "merge.decor_columns", 85: "merge.pier", 86: "merge.boat_shop", 87: "merge.festival", 88: "merge.potion_day", 89: "merge.potion_night", 90: "merge.potion_rain", 91: "merge.potion_storm", 92: "merge.potion_sand", 93: "merge.potion_snow", 94: "merge.potion_leaves", 95: "merge.ruby_1", 96: "merge.ruby_2", 97: "merge.ruby_3", 98: "merge.potion_fire", 99: "merge.potion_teleport", 100: "merge.potion_purgatory", 101: "merge.harvest", 102: "merge.ski", 103: "merge.ring_center", 104: "merge.summer", 105: "merge.empire", 106: "merge.manor", 164: "merge.castle", 165: "merge.tournament"}
## Forest blocks (2x2) left clear on a newly bought plot, so new land gives a little room at once.
const NEW_PLOT_CLEARINGS := 2
## Forests on the first plot a player buys. It's mostly open, so a new player can build on it right away.
const FIRST_PLOT_FORESTS := 5
## Tiles per side for square items bigger than one tile (id -> size).
const ITEM_SIZES := {6: 2, 7: 2, 8: 2, 10: 2, 16: 2, 17: 2, 18: 3, 26: 2, 29: 2, 32: 2, 35: 2, 36: 2, 37: 3, 43: 2, 47: 2, 61: 2, 64: 2, 67: 2, 70: 2, 79: 2, 86: 2, 87: 8, 101: 9, 104: 20, 105: 25, 106: 20, 164: 20, 165: 25, 108: 2, 109: 3, 111: 2, 112: 2, 114: 2, 115: 3, 117: 2, 118: 3, 120: 2, 121: 3, 123: 2, 124: 3, 126: 2, 127: 3, 129: 2, 130: 3, 132: 2, 133: 3, 135: 2, 136: 3, 138: 2, 139: 3, 141: 2, 142: 3, 144: 2, 145: 3, 147: 2, 148: 3, 150: 2, 151: 3, 153: 2, 154: 3, 156: 2, 157: 3, 159: 2, 160: 3, 161: 2, 162: 2, 163: 3}
## Items that aren't square: id -> tiles along x (u, down-right on screen) and y (v, down-left).
const ITEM_DIMS := {31: Vector2i(2, 1), 46: Vector2i(2, 1), 48: Vector2i(2, 1), 73: Vector2i(2, 1), 76: Vector2i(2, 1), 82: Vector2i(2, 1), 102: Vector2i(10, 15), 103: Vector2i(2, 1)}
const NO_CELL := Vector2i(-1048576, -1048576)
## How far (viewport px) a press may move and still count as a tap.
const TAP_SLOP := 14.0
## A grand building fills the screen, so dragging it looks around like empty ground does. It only
## lifts after being held still this long (msec).
const GRAND_HOLD := 350
const START_ITEMS := [0, 0, 0, 0, 0, 0, 1, 1]
## Where the starter boxes go, with room between them so that none hides another.
const START_SPOTS: Array[Vector2i] = [Vector2i(1, 3), Vector2i(3, 3), Vector2i(5, 3), Vector2i(7, 3), Vector2i(1, 5), Vector2i(3, 5), Vector2i(5, 5), Vector2i(7, 5)]
## The 2x2 blocks of the starting land with a forest on them: a small grove in the back corner, where it
## hides nothing.
const START_FORESTS: Array[Vector2i] = [Vector2i(0, 0), Vector2i(1, 0)]

## Merge-target glow shown while dragging (gold light on every box the dragged one can merge with).
const GLOW_COLOR := Color(1.0, 0.86, 0.3)
const BEAM_HEIGHT := 46.0

## Zoom limits, relative to the fit-to-screen scale the scene sets with set_view_base().
const MIN_ZOOM := 0.6  # Lowered automatically so a big island still fits on screen.
const MAX_ZOOM := 2.5
const WHEEL_STEP := 1.12

static var _line_ids := {}  # Item id -> its line. Cats ask for it all the time.
var _cells: Array[Vector2i] = []
var _cell_set := {}
var _items := {}  # Anchor cell (Vector2i) -> Sprite2D
var _occ := {}  # Every covered cell -> its item's anchor cell
var _piers := {}  # Water cell (Vector2i) -> the Sprite2D of the Pier on it
var _land: MergeLand
var _marks: Node2D  # What lights up on the tiles: under the items, over the land.
var _items_layer: Node2D
var _night: MergeNight
var _land_version := 0  # Goes up whenever the tiles change.
## How far night has fallen: 0 is day, 1 is night. The scene fades it.
var night := 0.0:
	set(value):
		night = clampf(value, 0.0, 1.0)
		_apply_night()
## What the weather does to the island's colours (see MergeWeather, which changes it).
var weather_light := Color.WHITE:
	set(value):
		if value == weather_light:
			return
		weather_light = value
		_apply_tint()
var _moon_tint := Color.WHITE
var _customers: MergeCustomers

var _drag_item: Sprite2D:
	set(value):
		var was := _drag_item != null
		_drag_item = value
		if was != (value != null):
			drag_changed.emit(value != null)
## Tells whether a screen position is over the cardboard box's button (set by the scene).
var box_zone := Callable()
var _over_box := false
var _drag_from := Vector2i(-1, -1)
var _undo := {}  # How to undo the last change, or {} (see _offer_undo).
var _hover_cell := Vector2i(-1, -1)  # Where the dragged item would land (its anchor).
var _hover_target := NO_CELL  # Anchor of the item under the pointer while dragging.
## An item being dragged in from the stash (not on the island yet), and where it would land.
var _ext_drag: Sprite2D
var _ext_cell := NO_CELL
var _lands := {}  # Plot -> its Land look (spring ones left out).
var _doomed_plot := NO_CELL  # The land the player is asked about before the Purgatory Potion is used.
var _pour := {}  # The look spreading over a plot: {"plot", "from" (old look), "at" (cell), "t"}.
var _water_step := 0
var _drag_offset := Vector2.ZERO
var _press_screen := Vector2.ZERO
var _press_fixed := Vector2i(-1048576, -1048576)  # A fixed item (forest) pressed: tap, no drag.
## A movable item pressed but not moved yet: it's only picked up once the finger travels past
## TAP_SLOP, so a plain tap (say, to play at a Juice Stand) doesn't lift it at all.
var _press_cell := Vector2i(-1048576, -1048576)
var _press_local := Vector2.ZERO
var _press_time := 0  # When it was pressed (msec).
var _ground_layer: Node2D  # Flat items (paths), under everything on the items layer.
var _pier_layer: Node2D  # Piers, under the paths.
var _tex_images := {}  # Texture -> Image, for pixel-exact picking.
var _area_anchor := Vector2i(-1048576, -1048576)  # Support item whose area is shown after a tap.
var _area_time := 0.0
const AREA_SHOW_TIME := 2.5
## Walking cost of a tile for customers: pathways are cheapest, so they follow them when there
## are any; other items cost the most, so they walk around them when they can.
const WALK_COST_PATH := 1.0
const WALK_COST_GRASS := 3.0
const WALK_COST_ITEM := 8.0
const WALK_COST_GRAND := 40.0  # Round a grand building, not through it.
const WALK_COST_WATER := 60.0  # Far round rather than through, but never stuck.
var _walk_grid: AStarGrid2D
var _swim_grid: AStarGrid2D  # The same for cats with a life ring (see MergeRings).
## What supports_for and beauty_of found, by anchor, until items move. On a big island they're asked for a lot.
var _bushes_known: Array[Sprite2D] = []  # Empty: look again.
var _supports_known := {}
var _beauty_known := {}
var _by_level := {}  # Item id -> its sprites on the island; empty: look again.
var _anchors := {}  # Sprite (its instance id) -> its anchor when it was last looked up.
var _signpost_cells: Variant = null  # Cells near a Signpost (a Dictionary, once worked out).
var _loop_steps := {}  # Item id -> the step of its loop that is showing (see ITEM_LOOPS).
var _time := 0.0
var _mine_wait := 0.0  # Seconds the mines have worked since that was last added up.

# View (zoom + pan), in viewport pixels.
var _view_center := Vector2.ZERO
var _base_scale := 1.0
var _zoom := 1.0
var _pan := Vector2.ZERO
var _panning := false
var _pan_last := Vector2.ZERO
# Touch tracking for pinch-zoom: finger index -> position.
var _touches := {}
var _pinching := false
var _pinch_dist := 0.0
var _pinch_mid := Vector2.ZERO
var _reset_from: Array = [1.0, Vector2.ZERO]
var _min_zoom := MIN_ZOOM
var _avail_size := Vector2.ZERO
# Expand mode: show the plots that can be bought.
var _expand_mode := false
var _simplify_mode := false
static var _camera_only := false  # Kept while the game runs, so a mini-game in between doesn't end it.
var _island_rect := Rect2()


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_land = MergeLand.new(self)
	add_child(_land)
	_marks = Node2D.new()
	_marks.draw.connect(_draw_marks)
	add_child(_marks)
	_pier_layer = Node2D.new()
	_pier_layer.y_sort_enabled = true
	add_child(_pier_layer)
	_ground_layer = Node2D.new()
	add_child(_ground_layer)
	_night = MergeNight.new()
	add_child(_night)  # Over the ground, under the items.
	_items_layer = Node2D.new()
	_items_layer.y_sort_enabled = true
	add_child(_items_layer)
	_build_island()
	ensure_island_started()
	_sync_from_save(false)
	_customers = MergeCustomers.new()
	_customers.setup(self)
	_customers.paid.connect(func(amount: int, local_pos: Vector2) -> void:
		customer_paid.emit(amount, get_global_transform_with_canvas() * local_pos)
	)
	_customers.lucky.connect(func(local_pos: Vector2) -> void:
		customer_lucky.emit(get_global_transform_with_canvas() * local_pos)
	)
	add_child(_customers)
	_night.setup(self)
	add_child(_night.get_halo_layer())
	_apply_night()
	SaveManager.merge_items_changed.connect(_on_save_changed)
	SaveManager.merge_land_changed.connect(_on_land_changed)
	SaveManager.land_looks_changed.connect(_on_land_looks_changed)


func _exit_tree() -> void:
	if SaveManager.land_looks_changed.is_connected(_on_land_looks_changed):
		SaveManager.land_looks_changed.disconnect(_on_land_looks_changed)
	if SaveManager.merge_land_changed.is_connected(_on_land_changed):
		SaveManager.merge_land_changed.disconnect(_on_land_changed)
	if SaveManager.merge_items_changed.is_connected(_on_save_changed):
		SaveManager.merge_items_changed.disconnect(_on_save_changed)


func _process(delta: float) -> void:
	_time += delta
	_update_undo(delta)
	_animate_items()
	_mine_wait += delta
	if _mine_wait >= 1.0:
		work_mines(_mine_wait)
		_mine_wait = 0.0
	_animate_land(delta)
	if night > 0.0:
		_update_night(delta)
	if _area_time > 0.0:
		_area_time -= delta
		_redraw()
	if _drag_item != null:
		_update_match_glow()
		_redraw()  # Pulse the tile highlights and light beams.
	elif _expand_mode:
		_redraw()  # Pulse the plots for sale.


## Anchors of the items the dragged one could merge with right now.
func _matching_cells() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if _drag_item == null:
		return out
	for cell in _items.keys():
		var item: Sprite2D = _items[cell]
		if item != _drag_item and _can_merge(_drag_item, item):
			out.append(cell)
	return out


## Brightens matching items with a pulse (stronger and a little lifted under the pointer).
func _update_match_glow() -> void:
	var pulse := 0.5 + 0.5 * sin(_time * 8.0)
	for cell in _items.keys():
		var item: Sprite2D = _items[cell]
		if item == _drag_item:
			continue
		if _can_merge(_drag_item, item):
			var hovered: bool = cell == _hover_target
			var boost := (0.45 if hovered else 0.22) + 0.15 * pulse
			item.modulate = Color(1.0 + boost, 1.0 + boost * 0.85, 1.0 + boost * 0.3)
			var s: float = (1.08 + 0.03 * pulse) if hovered else 1.0
			item.scale = Vector2(s, s)
		else:
			item.modulate = Color(0.82, 0.82, 0.86)  # Dim boxes that can't merge.


func _clear_match_glow() -> void:
	for item in _items.values():
		var s := item as Sprite2D
		s.modulate = Color.WHITE
		if s != _drag_item:
			s.scale = Vector2.ONE


## Level (0-based) of an item within its line.
static func tier_of(item_id: int) -> int:
	return (LINES[line_of(item_id)] as Array).find(item_id)


static func line_of(item_id: int) -> int:
	if _line_ids.is_empty():
		for i in range(LINES.size()):
			for id in LINES[i]:
				_line_ids[id] = i
	return int(_line_ids.get(item_id, 0))


## True for the last tier of a line (it can't merge any further).
static func is_max_tier(item_id: int) -> bool:
	var line: Array = LINES[line_of(item_id)]
	return line.find(item_id) >= line.size() - 1


## The id two of these merge into: the next one in their line (ids in a line may have gaps).
static func next_tier(item_id: int) -> int:
	var line: Array = LINES[line_of(item_id)]
	return int(line[mini(line.find(item_id) + 1, line.size() - 1)])


## Tiles per side the item covers (its longer side, for items that aren't square).
static func item_size(item_id: int) -> int:
	var d := item_dims(item_id)
	return maxi(d.x, d.y)


## Tiles the item covers along x and y.
static func item_dims(item_id: int) -> Vector2i:
	if ITEM_DIMS.has(item_id):
		return ITEM_DIMS[item_id]
	var n := int(ITEM_SIZES.get(item_id, 1))
	return Vector2i(n, n)


## Cells covered by an item anchored at `anchor`.
static func footprint(anchor: Vector2i, item_id: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var d := item_dims(item_id)
	for dy in range(d.y):
		for dx in range(d.x):
			out.append(anchor + Vector2i(dx, dy))
	return out


## Every covered cell of a saved island (anchor -> id) mapped to its anchor.
static func occupied_cells(items: Dictionary) -> Dictionary:
	var out := {}
	for a in items.keys():
		for c in footprint(a, int(items[a])):
			out[c] = a
	return out


static func is_box(item_id: int) -> bool:
	return line_of(item_id) == line_of(BOX)


static func is_juice_stand(item_id: int) -> bool:
	return line_of(item_id) == line_of(JUICE_STAND)


static func item_name_key(item_id: int) -> String:
	if NAME_KEYS.has(item_id):
		return NAME_KEYS[item_id]
	if is_dojo(item_id):
		return "merge.dojo_%d" % (tier_of(item_id) + 1)
	if is_fruit_shop(item_id):
		return "merge.fruit_%d" % (tier_of(item_id) + 1)
	if GameShops.has(item_id):
		return GameShops.name_key(item_id)
	if is_mine(item_id):
		return "merge.mine_%d" % (RubyMine.step_of(item_id) + 1)
	if is_juice_stand(item_id):
		return "merge.juice_%d" % (tier_of(item_id) + 1)
	return "merge.box_%d" % (tier_of(item_id) + 1)


static var _atlas_cache := {}
static var _simple_cache := {}

const SIMPLE_GLYPHS := {
	"box": [
		"XXXXX",
		"XX.XX",
		"XXXXX",
		"X...X",
		"XXXXX",
	],
	"cup": [
		"...X.",
		"..X..",
		"XXXXX",
		".XXX.",
		".XXX.",
	],
	"sword": [
		"...XX",
		"..XX.",
		".XX..",
		"XX...",
		"X.X..",
	],
	"grill": [
		"X.X.X",
		".....",
		"XXXXX",
		".X.X.",
		".X.X.",
	],
	"fruit": [
		"...X.",
		"..XX.",
		".XXXX",
		"XXXXX",
		".XXX.",
	],
	"cake": [
		"..X..",
		".XXX.",
		".....",
		"XXXXX",
		"XXXXX",
	],
	"mug": [
		"XXXX.",
		"XXXXX",
		"XXXXX",
		"XXXX.",
		".XX..",
	],
	"bush": [
		".XXX.",
		"XXXXX",
		"XXXXX",
		".XXX.",
		".....",
	],
	"forest": [
		"..X..",
		".XXX.",
		"XXXXX",
		"..X..",
		"..X..",
	],
	"toilet": [
		"XX...",
		"XX...",
		"XXXXX",
		".XXX.",
		".XXX.",
	],
	"cherry": [
		"..X..",
		".XXX.",
		"XXXXX",
		".X.X.",
		"..X..",
	],
	"trash": [
		".XXX.",
		"XXXXX",
		".XXX.",
		".XXX.",
		".XXX.",
	],
	"water": [
		"..X..",
		".X.X.",
		"X...X",
		".X.X.",
		"..X..",
	],
	"vending": [
		"XXXXX",
		"X.X.X",
		"XXXXX",
		"X...X",
		"XXXXX",
	],
	"pine": [
		"..X..",
		".XXX.",
		".XXX.",
		"XXXXX",
		"..X..",
	],
	"flower": [
		".X.X.",
		"XXXXX",
		".XXX.",
		"..X..",
		"..X..",
	],
	"fence": [
		"X.X.X",
		"XXXXX",
		"X.X.X",
		"XXXXX",
		"X.X.X",
	],
	"bench": [
		".....",
		"XXXXX",
		"XXXXX",
		"X...X",
		"X...X",
	],
	"lantern": [
		"..X..",
		".XXX.",
		"X.Y.X",
		".XXX.",
		"..X..",
	],
	"bamboo": [
		"X...X",
		"XX.XX",
		"X...X",
		"XX.XX",
		"X...X",
	],
	"cat": [
		"X...X",
		"XXXXX",
		"X.X.X",
		"XXXXX",
		".XXX.",
	],
	"note": [
		"..XXX",
		"..X.X",
		"..X.X",
		"XXXXX",
		"XX.XX",
	],
	"arrow": [
		"..X..",
		"...X.",
		"XXXXX",
		"...X.",
		"..X..",
	],
	"coin": [
		".XXX.",
		"XX.XX",
		"X.Y.X",
		"XX.XX",
		".XXX.",
	],
	"fire": [
		"..X..",
		".XX..",
		".XXX.",
		"XXYXX",
		".XXX.",
	],
	"ball": [
		".XXX.",
		"X.XXX",
		"XX.XX",
		"XXX.X",
		".XXX.",
	],
	"hammock": [
		"X...X",
		"XX.XX",
		"XXXXX",
		"X.X.X",
		"X...X",
	],
	"checks": [
		"X.X.X",
		".X.X.",
		"X.X.X",
		".X.X.",
		"X.X.X",
	],
	"swing": [
		"XXXXX",
		"X.X.X",
		"X.X.X",
		"XXXXX",
		"X...X",
	],
	"snow": [
		"X.X.X",
		".XXX.",
		"XXXXX",
		".XXX.",
		"X.X.X",
	],
	"star": [
		"..X..",
		"XXXXX",
		".XXX.",
		".XXX.",
		"X...X",
	],
	"target": [
		".XXX.",
		"X...X",
		"X.X.X",
		"X...X",
		".XXX.",
	],
	"tile": [
		"XXXXX",
		"X.X.X",
		"XX.XX",
		"X.X.X",
		"XXXXX",
	],
	"camel": [
		".X..X",
		"XXX.X",
		"XXXXX",
		"X..X.",
		"X..X.",
	],
	"flask": [
		".XXX.",
		"..X..",
		".XYX.",
		"XYYYX",
		".XXX.",
	],
	"gem": [
		".XXX.",
		"XXXXX",
		"XX.XX",
		".XXX.",
		"..X..",
	],
	"boat": [
		"..X..",
		"..XX.",
		"..XXX",
		"XXXXX",
		".XXX.",
	],
	"fish": [
		"X.XX.",
		"XXXXX",
		".XXXX",
		"XXXXX",
		"X.XX.",
	],
	"cheese": [
		"...XX",
		".XXXX",
		"XXXXX",
		"X.XX.",
		"XXXXX",
	],
	"barn": [
		"..X..",
		".XXX.",
		"XXXXX",
		"X...X",
		"X...X",
	],
	"float": [
		"..X..",
		".XXX.",
		"XXXXX",
		"X...X",
		".XXX.",
	],
	"coconut": [
		".XXX.",
		"X.X.X",
		"XXXXX",
		"XX.XX",
		".XXX.",
	],
	"ring": [
		".XXX.",
		"XX.XX",
		"X...X",
		"XX.XX",
		".XXX.",
	],
	"hedge": [
		".....",
		".XXX.",
		"XXXXX",
		"XXXXX",
		".....",
	],
}
const SIMPLE_DIGITS := {
	"1": ["XX.", ".X.", ".X.", ".X.", "XXX"],
	"2": ["XXX", "..X", "XXX", "X..", "XXX"],
	"3": ["XXX", "..X", ".XX", "..X", "XXX"],
	"4": ["X.X", "X.X", "XXX", "..X", "..X"],
	"5": ["XXX", "X..", "XXX", "..X", "XXX"],
	"6": ["XXX", "X..", "XXX", "X.X", "XXX"],
}


## Flat colour, border and pixel glyph for each item id in Simplify Mode.
static func _simple_style(item_id: int) -> Dictionary:
	match item_id:
		0: return {"fill": Color("#D89C58"), "border": Color("#7A4E22"), "glyph": "box", "tier": "1"}
		1: return {"fill": Color("#53B6F5"), "border": Color("#1E6499"), "glyph": "box", "tier": "2"}
		2: return {"fill": Color("#FF6FA0"), "border": Color("#A32E5C"), "glyph": "box", "tier": "3"}
		3: return {"fill": Color("#FF9B30"), "border": Color("#9E4D08"), "glyph": "cup", "tier": "1"}
		4: return {"fill": Color("#FF8F24"), "border": Color("#944505"), "glyph": "cup", "tier": "2"}
		5: return {"fill": Color("#F58020"), "border": Color("#8A3D05"), "glyph": "cup", "tier": "3"}
		6: return {"fill": Color("#FFA830"), "border": Color("#995408"), "glyph": "cup", "tier": "4"}
		7: return {"fill": Color("#F5B428"), "border": Color("#8F5B05"), "glyph": "cup", "tier": "5"}
		8: return {"fill": Color("#E8C220"), "border": Color("#856604"), "glyph": "cup", "tier": "6"}
		9: return {"fill": Color("#2D8C56"), "border": Color("#184D30"), "glyph": "bush", "tier": "1"}
		10: return {"fill": Color("#2F5D42"), "border": Color("#193625"), "glyph": "forest", "hatched": true}
		11: return {"fill": Color("#4FA6E2"), "border": Color("#1E5D8C"), "glyph": "toilet", "support": true}
		12: return {"fill": Color("#FF8DB5"), "border": Color("#A83862"), "glyph": "cherry", "support": true}
		13: return {"fill": Color("#5CBF4A"), "border": Color("#276B1E"), "glyph": "trash", "support": true}
		14: return {"fill": Color("#E2D6B8"), "border": Color("#B8A98A")}
		15: return {"fill": Color("#3D9E54"), "border": Color("#1D5C2C"), "glyph": "hedge"}
		16: return {"fill": Color("#D94646"), "border": Color("#7D1A1A"), "glyph": "sword", "tier": "1"}
		17: return {"fill": Color("#B92E3A"), "border": Color("#691019"), "glyph": "sword", "tier": "2"}
		18: return {"fill": Color("#4CC9F0"), "border": Color("#196E8F"), "glyph": "water"}
		19: return {"fill": Color("#E84C5C"), "border": Color("#8A1C28"), "glyph": "vending"}
		20: return {"fill": Color("#4B96E8"), "border": Color("#1C4E8A"), "glyph": "vending"}
		21: return {"fill": Color("#F2C94C"), "border": Color("#8F6E14"), "glyph": "vending"}
		22: return {"fill": Color("#266E43"), "border": Color("#123B22"), "glyph": "pine"}
		23: return {"fill": Color("#F078B8"), "border": Color("#942E68"), "glyph": "flower"}
		24: return {"fill": Color("#B58454"), "border": Color("#664424"), "glyph": "fence"}
		25: return {"fill": Color("#9E6338"), "border": Color("#573116"), "glyph": "bench"}
		26: return {"fill": Color("#5FD3F3"), "border": Color("#1F7491"), "glyph": "water"}
		27: return {"fill": Color("#9CA6B8"), "border": Color("#4F5766"), "glyph": "lantern"}
		28: return {"fill": Color("#7AC441"), "border": Color("#3D6E19"), "glyph": "bamboo"}
		29: return {"fill": Color("#E86838"), "border": Color("#8A2E0E"), "glyph": "grill"}
		30: return {"fill": Color("#B35CE6"), "border": Color("#5E2285"), "glyph": "fruit", "tier": "1"}
		31: return {"fill": Color("#A048DC"), "border": Color("#521A7A"), "glyph": "fruit", "tier": "2"}
		32: return {"fill": Color("#8B36CC"), "border": Color("#46126E"), "glyph": "fruit", "tier": "3"}
		33: return {"fill": Color("#27804D"), "border": Color("#14452A"), "glyph": "bush", "tier": "2"}
		34: return {"fill": Color("#207244"), "border": Color("#103C24"), "glyph": "bush", "tier": "3"}
		35: return {"fill": Color("#D8433C"), "border": Color("#7A1C1C"), "glyph": "fruit"}
		36: return {"fill": Color("#FF8FB8"), "border": Color("#8E3560"), "glyph": "cake"}
		37: return {"fill": Color("#3F9C8C"), "border": Color("#1E4F48"), "glyph": "mug"}
		38: return {"fill": Color("#4FB3A5"), "border": Color("#1F5C54"), "glyph": "cat", "support": true}
		39: return {"fill": Color("#F2B632"), "border": Color("#8A5A10"), "glyph": "cat", "support": true}
		40: return {"fill": Color("#8E7BD0"), "border": Color("#3F3370"), "glyph": "note", "support": true}
		41: return {"fill": Color("#F08A5C"), "border": Color("#84401F"), "glyph": "arrow", "support": true}
		42: return {"fill": Color("#E8A93C"), "border": Color("#80560F"), "glyph": "coin", "support": true}
		43: return {"fill": Color("#F2602E"), "border": Color("#7E2A10"), "glyph": "fire"}
		44: return {"fill": Color("#D39A60"), "border": Color("#6E4522"), "glyph": "box"}
		45: return {"fill": Color("#FF7FA5"), "border": Color("#8E3560"), "glyph": "ball"}
		46: return {"fill": Color("#FF8A6B"), "border": Color("#8C3A24"), "glyph": "hammock"}
		47: return {"fill": Color("#EE5A60"), "border": Color("#7A2430"), "glyph": "checks"}
		48: return {"fill": Color("#D13E48"), "border": Color("#6E1F28"), "glyph": "swing"}
		49: return {"fill": Color("#8FB8D8"), "border": Color("#3F6080"), "glyph": "snow"}
		50: return {"fill": Color("#3F7F5A"), "border": Color("#1D4530"), "glyph": "star"}
		61: return {"fill": Color("#D63A24"), "border": Color("#661B11"), "glyph": "pine"}
		62: return {"fill": Color("#F07A18"), "border": Color("#733A0B"), "glyph": "fruit"}
		63: return {"fill": Color("#3F74C4"), "border": Color("#1E375E"), "glyph": "star"}
		64: return {"fill": Color("#6FA8D8"), "border": Color("#355067"), "glyph": "box"}
		65: return {"fill": Color("#2F9270"), "border": Color("#164635"), "glyph": "pine"}
		66: return {"fill": Color("#5CAEE0"), "border": Color("#2C536B"), "glyph": "cat"}
		67: return {"fill": Color("#E8443F"), "border": Color("#6F201E"), "glyph": "swing"}
		68: return {"fill": Color("#3FA540"), "border": Color("#1E4F1E"), "glyph": "cherry"}
		69: return {"fill": Color("#DE9F58"), "border": Color("#6A4C2A"), "glyph": "box"}
		70: return {"fill": Color("#D89A48"), "border": Color("#674922"), "glyph": "forest"}
		71: return {"fill": Color("#3F9A4E"), "border": Color("#1E4925"), "glyph": "bamboo"}
		72: return {"fill": Color("#D06E3E"), "border": Color("#63341D"), "glyph": "trash"}
		73: return {"fill": Color("#E2412C"), "border": Color("#6C1F15"), "glyph": "fence"}
		74: return {"fill": Color("#84BE3E"), "border": Color("#3F5B1D"), "glyph": "bush"}
		75: return {"fill": Color("#EE3E33"), "border": Color("#721D18"), "glyph": "lantern"}
		76: return {"fill": Color("#52A548"), "border": Color("#274F22"), "glyph": "flower"}
		77: return {"fill": Color("#EC3B78"), "border": Color("#711C39"), "glyph": "cherry"}
		78: return {"fill": Color("#E5303C"), "border": Color("#6D171C"), "glyph": "flower"}
		79: return {"fill": Color("#6D5C98"), "border": Color("#342C48"), "glyph": "box"}
		80: return {"fill": Color("#868BA0"), "border": Color("#40424C"), "glyph": "star"}
		81: return {"fill": Color("#8E7A98"), "border": Color("#443A48"), "glyph": "forest"}
		82: return {"fill": Color("#3FA6E0"), "border": Color("#1E4F6B"), "glyph": "ball"}
		83: return {"fill": Color("#7285B4"), "border": Color("#363F56"), "glyph": "lantern"}
		84: return {"fill": Color("#9499AE"), "border": Color("#474953"), "glyph": "bamboo"}
		85: return {"fill": Color("#D3A067"), "border": Color("#7F5230")}
		86: return {"fill": Color("#3E9BE0"), "border": Color("#1F4F80"), "glyph": "boat"}
		87: return {"fill": Color("#7A4FC0"), "border": Color("#38215F"), "glyph": "note"}
		101: return {"fill": Color("#D9782D"), "border": Color("#6B3310"), "glyph": "fruit"}
		105: return {"fill": Color("#EDC05E"), "border": Color("#7A4A1A"), "glyph": "fruit"}
		106: return {"fill": Color("#8F6355"), "border": Color("#323841"), "glyph": "fruit"}
		165: return {"fill": Color("#7ACB55"), "border": Color("#AE3446"), "glyph": "star"}
		164: return {"fill": Color("#B7B0AE"), "border": Color("#2B3557"), "glyph": "star"}
		104: return {"fill": Color("#4FB35A"), "border": Color("#1C5A3A"), "glyph": "fruit"}
		102: return {"fill": Color("#CFE1F5"), "border": Color("#3E5C8C"), "glyph": "snow"}
		103: return {"fill": Color("#2FA89A"), "border": Color("#14544C"), "glyph": "ring"}
		107: return {"fill": Color("#F5894F"), "border": Color("#8A3420"), "glyph": "fish", "tier": "1"}
		108: return {"fill": Color("#F0713A"), "border": Color("#7E2C1A"), "glyph": "fish", "tier": "2"}
		109: return {"fill": Color("#E05A2B"), "border": Color("#702414"), "glyph": "fish", "tier": "3"}
		113: return {"fill": Color("#A77BE0"), "border": Color("#472A78"), "glyph": "note", "tier": "1"}
		114: return {"fill": Color("#8558C4"), "border": Color("#3B2166"), "glyph": "note", "tier": "2"}
		115: return {"fill": Color("#6F44AE"), "border": Color("#301A56"), "glyph": "note", "tier": "3"}
		119: return {"fill": Color("#D9785A"), "border": Color("#5E2416"), "glyph": "note", "tier": "1"}
		120: return {"fill": Color("#C4603F"), "border": Color("#521E12"), "glyph": "note", "tier": "2"}
		121: return {"fill": Color("#A94B30"), "border": Color("#44180E"), "glyph": "note", "tier": "3"}
		116: return {"fill": Color("#FF9CC4"), "border": Color("#8A2C63"), "glyph": "star", "tier": "1"}
		117: return {"fill": Color("#F9739F"), "border": Color("#7A2456"), "glyph": "star", "tier": "2"}
		118: return {"fill": Color("#E0558C"), "border": Color("#681B48"), "glyph": "star", "tier": "3"}
		131: return {"fill": Color("#5BB98A"), "border": Color("#1F6448"), "glyph": "snow", "tier": "1"}
		132: return {"fill": Color("#3FA06A"), "border": Color("#1A553D"), "glyph": "snow", "tier": "2"}
		133: return {"fill": Color("#2F8659"), "border": Color("#154632"), "glyph": "snow", "tier": "3"}
		125: return {"fill": Color("#5FD6CC"), "border": Color("#17605F"), "glyph": "fruit", "tier": "1"}
		126: return {"fill": Color("#38BDB6"), "border": Color("#125556"), "glyph": "fruit", "tier": "2"}
		127: return {"fill": Color("#1FA3A0"), "border": Color("#0D484B"), "glyph": "fruit", "tier": "3"}
		128: return {"fill": Color("#A4DCF6"), "border": Color("#2B5C98"), "glyph": "snow", "tier": "1"}
		129: return {"fill": Color("#86C8F0"), "border": Color("#265289"), "glyph": "snow", "tier": "2"}
		130: return {"fill": Color("#66AEE6"), "border": Color("#1F4676"), "glyph": "snow", "tier": "3"}
		110: return {"fill": Color("#F2B92E"), "border": Color("#8A5410"), "glyph": "cheese", "tier": "1"}
		111: return {"fill": Color("#EBA91F"), "border": Color("#7E4A0C"), "glyph": "cheese", "tier": "2"}
		112: return {"fill": Color("#E0980F"), "border": Color("#704008"), "glyph": "cheese", "tier": "3"}
		140: return {"fill": Color("#F2615A"), "border": Color("#6B1830"), "glyph": "target", "tier": "1"}
		141: return {"fill": Color("#E04550"), "border": Color("#5C1328"), "glyph": "target", "tier": "2"}
		142: return {"fill": Color("#C9303F"), "border": Color("#4C0E20"), "glyph": "target", "tier": "3"}
		143: return {"fill": Color("#5FA8F0"), "border": Color("#1E3F7A"), "glyph": "tile", "tier": "1"}
		144: return {"fill": Color("#3C7FE0"), "border": Color("#1A3568"), "glyph": "tile", "tier": "2"}
		145: return {"fill": Color("#2A5CC0"), "border": Color("#142A55"), "glyph": "tile", "tier": "3"}
		146: return {"fill": Color("#F0A860"), "border": Color("#6E3A18"), "glyph": "camel", "tier": "1"}
		147: return {"fill": Color("#E08E44"), "border": Color("#5E3014"), "glyph": "camel", "tier": "2"}
		148: return {"fill": Color("#C97430"), "border": Color("#4C2610"), "glyph": "camel", "tier": "3"}
		149: return {"fill": Color("#6FD0E8"), "border": Color("#1C4C6E"), "glyph": "gem", "tier": "1"}
		150: return {"fill": Color("#3FB0D4"), "border": Color("#173F5E"), "glyph": "gem", "tier": "2"}
		151: return {"fill": Color("#2890B8"), "border": Color("#10324C"), "glyph": "gem", "tier": "3"}
		152: return {"fill": Color("#7A8298"), "border": Color("#2A2F42"), "glyph": "lantern", "tier": "1"}
		153: return {"fill": Color("#5E667E"), "border": Color("#222638"), "glyph": "lantern", "tier": "2"}
		154: return {"fill": Color("#474E66"), "border": Color("#181C2C"), "glyph": "lantern", "tier": "3"}
		155: return {"fill": Color("#5CB878"), "border": Color("#1C5040"), "glyph": "hedge", "tier": "1"}
		156: return {"fill": Color("#3F9F60"), "border": Color("#174438"), "glyph": "hedge", "tier": "2"}
		157: return {"fill": Color("#2A7C56"), "border": Color("#10342C"), "glyph": "hedge", "tier": "3"}
		158: return {"fill": Color("#5A74C0"), "border": Color("#1C2750"), "glyph": "mug", "tier": "1"}
		159: return {"fill": Color("#40559A"), "border": Color("#182144"), "glyph": "mug", "tier": "2"}
		160: return {"fill": Color("#2E3F7C"), "border": Color("#111938"), "glyph": "mug", "tier": "3"}
		122: return {"fill": Color("#EE6A55"), "border": Color("#7A2026"), "glyph": "barn", "tier": "1"}
		123: return {"fill": Color("#D8483F"), "border": Color("#6A1A20"), "glyph": "barn", "tier": "2"}
		124: return {"fill": Color("#BC3338"), "border": Color("#5A141A"), "glyph": "barn", "tier": "3"}
		134: return {"fill": Color("#4F6FB8"), "border": Color("#1E2C5C"), "glyph": "float", "tier": "1"}
		135: return {"fill": Color("#3F599C"), "border": Color("#1A2650"), "glyph": "float", "tier": "2"}
		136: return {"fill": Color("#324784"), "border": Color("#151E42"), "glyph": "float", "tier": "3"}
		137: return {"fill": Color("#A8744A"), "border": Color("#3E2112"), "glyph": "coconut", "tier": "1"}
		138: return {"fill": Color("#8E5A32"), "border": Color("#34190C"), "glyph": "coconut", "tier": "2"}
		139: return {"fill": Color("#744524"), "border": Color("#281208"), "glyph": "coconut", "tier": "3"}
		88: return {"fill": Color("#5CC0F5"), "border": Color("#1C4F7C"), "glyph": "flask"}
		89: return {"fill": Color("#4A3FA0"), "border": Color("#1C1748"), "glyph": "flask"}
		90: return {"fill": Color("#6FA8CF"), "border": Color("#274A66"), "glyph": "flask"}
		91: return {"fill": Color("#4C5A80"), "border": Color("#1B2238"), "glyph": "flask"}
		92: return {"fill": Color("#D9994F"), "border": Color("#6A3E17"), "glyph": "flask"}
		93: return {"fill": Color("#8E9FE0"), "border": Color("#343F78"), "glyph": "flask"}
		94: return {"fill": Color("#9C3B4A"), "border": Color("#431620"), "glyph": "flask"}
		95: return {"fill": Color("#F9506C"), "border": Color("#7A1030"), "glyph": "gem", "tier": "1"}
		96: return {"fill": Color("#E8304F"), "border": Color("#6A0C28"), "glyph": "gem", "tier": "2"}
		97: return {"fill": Color("#C81E42"), "border": Color("#5A0A22"), "glyph": "gem", "tier": "3"}
		161: return {"fill": Color("#B0324E"), "border": Color("#4A0A20"), "glyph": "gem", "tier": "4"}
		162: return {"fill": Color("#982848"), "border": Color("#40081C"), "glyph": "gem", "tier": "5"}
		163: return {"fill": Color("#7C2044"), "border": Color("#340618"), "glyph": "gem", "tier": "6"}
		98: return {"fill": Color("#FFA52E"), "border": Color("#6A2E08"), "glyph": "fire"}
		99: return {"fill": Color("#3FB9EC"), "border": Color("#1C3F78"), "glyph": "flask"}
		100: return {"fill": Color("#8E1230"), "border": Color("#2C0614"), "glyph": "fire"}
	if is_potion(item_id):
		var col := LAND_COLORS[potion_land(item_id)]
		return {"fill": col.darkened(0.1), "border": col.darkened(0.55), "glyph": "flask"}
	return {"fill": Color("#CCCCCC"), "border": Color("#666666")}


static func _stamp_pixel_pattern(img: Image, pattern: Array, ox: int, oy: int, scale: int, fg: Color, shadow: Color, accent: Color = Color("#FFE066")) -> void:
	for py in range(pattern.size()):
		var row := String(pattern[py])
		for px in range(row.length()):
			var ch := row[px]
			if ch == ".":
				continue
			var col := accent if ch == "Y" else fg
			for dy in range(scale):
				for dx in range(scale):
					var sx := ox + px * scale + dx + 1
					var sy := oy + py * scale + dy + 1
					if sx >= 0 and sx < img.get_width() and sy >= 0 and sy < img.get_height():
						var bg := img.get_pixel(sx, sy)
						if bg.a > 0.0:
							img.set_pixel(sx, sy, bg.blend(shadow))
			for dy in range(scale):
				for dx in range(scale):
					var x := ox + px * scale + dx
					var y := oy + py * scale + dy
					if x >= 0 and x < img.get_width() and y >= 0 and y < img.get_height():
						img.set_pixel(x, y, col)


## Flat isometric footprint texture for Simplify Mode (cached per item id).
static func simple_item_texture(item_id: int) -> Texture2D:
	var id := clamp_item(item_id)
	if _simple_cache.has(id):
		return _simple_cache[id]
	var d := item_dims(id)
	var w := (d.x + d.y) * 16
	var h := (d.x + d.y) * 8
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.0, 0.0, 0.0, 0.0))

	var style := _simple_style(id)
	var fill: Color = style["fill"]
	var border: Color = style["border"]
	var hatched := bool(style.get("hatched", false))
	var support := bool(style.get("support", false))
	var pad := 0.04 if id == PATH else 0.07
	var bw := 0.09 if id == PATH else 0.11
	var foff := footprint_offset(id)

	for py in range(h):
		for px in range(w):
			var lx := (float(px) + 0.5 - float(w) * 0.5) + foff.x
			var ly := (float(py) + 0.5 - float(h) * 0.5) + foff.y
			var a := lx / TILE_HALF.x
			var b := ly / TILE_HALF.y
			var u := (a + b) * 0.5 + 0.5
			var v := (b - a) * 0.5 + 0.5
			var edge := minf(minf(u - pad, float(d.x) - pad - u), minf(v - pad, float(d.y) - pad - v))
			if edge < 0.0:
				continue
			var col := fill
			if edge < bw:
				col = border
			elif support and edge < bw + 0.08:
				col = Color(0.98, 0.99, 1.0)
			else:
				if hatched and posmod(px + py, 6) < 2:
					col = col.darkened(0.20)
				if d.x > 1 or d.y > 1:
					var gu := absf(u - roundf(u))
					var gv := absf(v - roundf(v))
					var on_inner_u := u > 0.5 and u < float(d.x) - 0.5 and gu < 0.04
					var on_inner_v := v > 0.5 and v < float(d.y) - 0.5 and gv < 0.04
					if on_inner_u or on_inner_v:
						col = col.darkened(0.22)
				if u < pad + bw + 0.07 or v < pad + bw + 0.07:
					col = col.lightened(0.16)
				elif u > float(d.x) - pad - bw - 0.07 or v > float(d.y) - pad - bw - 0.07:
					col = col.darkened(0.10)
			img.set_pixel(px, py, col)

	var glyph := String(style.get("glyph", ""))
	var tier := String(style.get("tier", ""))
	if not glyph.is_empty() and SIMPLE_GLYPHS.has(glyph):
		var pat: Array = SIMPLE_GLYPHS[glyph]
		var s := 2 if (d.x >= 2 and d.y >= 2) else 1
		var gw := 5 * s
		var gh := 5 * s
		var shadow := Color(border.darkened(0.45), 0.85)
		var fg := Color.WHITE
		if not tier.is_empty() and SIMPLE_DIGITS.has(tier):
			var dpat: Array = SIMPLE_DIGITS[tier]
			var dw := 3 * s
			var gap := s
			var total_w := gw + gap + dw
			var ox := (w - total_w) / 2
			var oy := (h - gh) / 2
			_stamp_pixel_pattern(img, pat, ox, oy, s, fg, shadow)
			_stamp_pixel_pattern(img, dpat, ox + gw + gap, oy, s, fg, shadow)
		else:
			var ox := (w - gw) / 2
			var oy := (h - gh) / 2
			_stamp_pixel_pattern(img, pat, ox, oy, s, fg, shadow)

	var tex := ImageTexture.create_from_image(img)
	_simple_cache[id] = tex
	return tex


## The image for an item. Decorations take the frame for their connections (see AUTOTILE_ITEMS);
## mask 0 is the lone piece, used for icons. For bushes `mask` is the look (0..BUSH_LOOKS - 1).
## For a Boat Shop it's the side its water is on (see boat_side), a column each. For a grand building
## it's 0 once it's open, or the phase it's in (from 1). `frame` picks the
## frame of a moving item (see ITEM_FRAMES).
static func item_texture(item_id: int, mask: int = 0, frame: int = 0) -> Texture2D:
	if is_grand(item_id):
		return MergeGrand.texture(item_id, mask, frame)
	var sheet := ITEM_TEXTURES[clamp_item(item_id)]
	var bush := is_bush(item_id)
	var joins := AUTOTILE_ITEMS.has(item_id)
	var frames := int(ITEM_FRAMES.get(item_id, 1))
	if not bush and not joins and frames == 1:
		return sheet
	var key := (item_id * 16 + mask) * 16 + frame
	if not _atlas_cache.has(key):
		var at := AtlasTexture.new()
		at.atlas = sheet
		if bush or joins:
			var fw := sheet.get_width() / 4
			var fh := sheet.get_height() if bush else sheet.get_height() / (4 * frames)
			at.region = Rect2((mask % 4) * fw, (mask / 4 + frame * 4) * fh, fw, fh)
		elif item_id == BOAT_SHOP:
			var size := sheet.get_size() / 2.0
			at.region = Rect2(Vector2(mask, frame) * size, size)
		else:
			var w := sheet.get_width() / frames
			at.region = Rect2(frame * w, 0, w, sheet.get_height())
		_atlas_cache[key] = at
	return _atlas_cache[key]


static func is_dojo(item_id: int) -> bool:
	return line_of(item_id) == line_of(DOJO)


static func is_bush(item_id: int) -> bool:
	return line_of(item_id) == line_of(BUSH)


## The look of a bush that has none saved yet: set by its tile, so neighbours differ.
static func default_bush_look(cell: Vector2i) -> int:
	return posmod(cell.x + cell.y * 2, BUSH_LOOKS)


static func is_potion(item_id: int) -> bool:
	return item_id >= POTION and item_id < POTION + LAND_COLORS.size()


## The Ruby Shop's potions: each does something to all that's on the land it's dragged to.
static func is_land_spell(item_id: int) -> bool:
	return item_id == FIRE_POTION or item_id == TELEPORT_POTION or item_id == PURGATORY_POTION


## The Day and Night Potions and the weather potions: they change the sky, not a land.
static func is_sky_potion(item_id: int) -> bool:
	return item_id == DAY_POTION or item_id == NIGHT_POTION or potion_weather(item_id) != MergeWeather.Kind.CLEAR


## The weather a potion brings (MergeWeather.Kind), CLEAR if it isn't one of those.
static func potion_weather(item_id: int) -> int:
	if item_id < RAIN_POTION or item_id > LEAVES_POTION:
		return MergeWeather.Kind.CLEAR
	return item_id - RAIN_POTION + MergeWeather.Kind.RAIN


## The Land look a potion gives.
static func potion_land(item_id: int) -> int:
	return item_id - POTION


## A ruby to pick up, not one of the mines they merge into.
static func is_ruby(item_id: int) -> bool:
	return line_of(item_id) == line_of(RUBY) and not is_mine(item_id)


static func is_mine(item_id: int) -> bool:
	return item_id >= RUBY_MINE and item_id < RUBY_MINE + RubyMine.RUBIES.size()


## Buildings with levels: merging two of them drops a ruby.
static func is_building(item_id: int) -> bool:
	return is_juice_stand(item_id) or is_dojo(item_id) or is_fruit_shop(item_id) or GameShops.has(item_id) or is_mine(item_id)


static func is_grill(item_id: int) -> bool:
	return item_id == GRILL


static func is_fruit_shop(item_id: int) -> bool:
	return line_of(item_id) == line_of(FRUIT_SHOP)


static func is_orchard(item_id: int) -> bool:
	return item_id == ORCHARD


static func is_bakery(item_id: int) -> bool:
	return item_id == BAKERY


static func is_cafe(item_id: int) -> bool:
	return item_id == CAFE


static func is_boat_shop(item_id: int) -> bool:
	return item_id == BOAT_SHOP


static func is_grand(item_id: int) -> bool:
	return MergeGrand.BUILDINGS.has(item_id)


static func is_support(item_id: int) -> bool:
	return Economy.SUPPORT_RADIUS.has(item_id)


## Whether a support item at `support` reaches the item anchored at `anchor`: any tile of that
## item within the support's radius (counted in tiles, diagonals included).
static func support_reaches(support: Vector2i, support_id: int, anchor: Vector2i, item_id: int) -> bool:
	var r := int(Economy.SUPPORT_RADIUS.get(support_id, -1))
	return _tiles_between(support, Vector2i.ONE, anchor, item_dims(item_id)) <= r


## How many tiles apart two footprints are, diagonals included (0: they overlap).
static func _tiles_between(a: Vector2i, a_dims: Vector2i, b: Vector2i, b_dims: Vector2i) -> int:
	var across := maxi(b.x - a.x - a_dims.x, a.x - b.x - b_dims.x)
	var down := maxi(b.y - a.y - a_dims.y, a.y - b.y - b_dims.y)
	return maxi(maxi(across, down) + 1, 0)


## True for buildings that serve customers.
static func is_shop(item_id: int) -> bool:
	return not MergeCustomers.seats_for(item_id).is_empty()


## A shop that isn't a grand building: these are what garden beauty and every support item help.
static func is_small_shop(item_id: int) -> bool:
	return is_shop(item_id) and not is_grand(item_id)


## Whether this support item does something for this kind of item (if it's in range). The first
## three help every shop but grand buildings, a Signpost only helps cats walk, the others help every shop.
static func support_helps(support_id: int, item_id: int) -> bool:
	match support_id:
		TOILET, CHERRY, TRASH:
			return is_small_shop(item_id)
		SIGNPOST:
			return false
	return is_shop(item_id)


## Support items reaching the item at `anchor`: id -> how many.
func supports_for(anchor: Vector2i) -> Dictionary:
	if _supports_known.has(anchor):
		return _supports_known[anchor]
	var out := {}
	if not _items.has(anchor):
		return out
	var id := int(_items[anchor].get_meta("level"))
	var known := items_by_level()
	for sid: int in Economy.SUPPORT_RADIUS:
		for item: Sprite2D in known.get(sid, []):
			if support_reaches(_anchor_of(item), sid, anchor, id):
				out[sid] = int(out.get(sid, 0)) + 1
	_supports_known[anchor] = out
	return out


## Garden beauty points around the shop at `anchor`: every decoration (see
## Economy.DECOR_BEAUTY) with a tile within BEAUTY_RADIUS of the stand's tiles counts.
func beauty_of(anchor: Vector2i) -> int:
	if _beauty_known.has(anchor):
		return _beauty_known[anchor]
	if not _items.has(anchor) or not is_small_shop(int(_items[anchor].get_meta("level"))):
		return 0
	var id := int(_items[anchor].get_meta("level"))
	var stand := item_dims(id)
	var points := 0
	var known := items_by_level()
	for did: int in Economy.DECOR_BEAUTY:
		var dims := item_dims(did)
		for item: Sprite2D in known.get(did, []):
			if _tiles_between(_anchor_of(item), dims, anchor, stand) <= Economy.BEAUTY_RADIUS:
				points += int(Economy.DECOR_BEAUTY[did])
	_beauty_known[anchor] = points
	return points


## Shops a decoration at `anchor` makes prettier (within BEAUTY_RADIUS of it).
func stands_beautified(anchor: Vector2i) -> int:
	if not _items.has(anchor):
		return 0
	var deco := footprint(anchor, int(_items[anchor].get_meta("level")))
	var n := 0
	for a in _items.keys():
		var id := int(_items[a].get_meta("level"))
		if not is_small_shop(id):
			continue
		var near := false
		for t in footprint(a, id):
			for c in deco:
				if maxi(absi(c.x - t.x), absi(c.y - t.y)) <= Economy.BEAUTY_RADIUS:
					near = true
			if near:
				break
		if near:
			n += 1
	return n


## What a customer of the shop at `anchor` pays, as a multiple of the base price (support items and
## garden beauty help every shop but the grand buildings, certificates the merged ones).
func juice_multiplier(anchor: Vector2i) -> float:
	if not _items.has(anchor) or not is_small_shop(int(_items[anchor].get_meta("level"))):
		return 1.0
	var s := supports_for(anchor)
	var support := Economy.CHERRY_JUICE_BONUS * int(s.get(CHERRY, 0)) + Economy.TRASH_JUICE_BONUS * int(s.get(TRASH, 0))
	var certified := 1.0 + Certificates.merged_bonus(Certificates.Perk.PAY, int(_items[anchor].get_meta("level")))
	return (1.0 + minf(support, Economy.SUPPORT_MAX_BONUS) + Economy.beauty_bonus(beauty_of(anchor))) * certified


## How strongly the shop at `anchor` draws customers (1 = normal).
func customer_weight(anchor: Vector2i) -> float:
	return stand_draw(anchor) + cat_tree_bonus(anchor)


## What Cat Trees in range add to a shop's customer_weight.
func cat_tree_bonus(anchor: Vector2i) -> float:
	return Economy.CAT_TREE_CUSTOMER_BONUS * _supports_of(CAT_TREE, anchor)


## The chance that a customer of the shop at `anchor` pays double (Lucky Cats).
func double_pay_chance(anchor: Vector2i) -> float:
	return minf(Economy.LUCKY_CAT_CHANCE * _supports_of(LUCKY_CAT, anchor), Economy.LUCKY_CAT_MAX_CHANCE)


## How fast customers are served at the shop at `anchor` (1 = normal; Speakers, and a certificate for merged ones).
func serve_speed(anchor: Vector2i) -> float:
	var certified := Certificates.merged_bonus(Certificates.Perk.SPEED, int(_items[anchor].get_meta("level"))) if _items.has(anchor) else 0.0
	return 1.0 + minf(Economy.SPEAKER_SPEED_BONUS * _supports_of(SPEAKER, anchor), Economy.SPEAKER_MAX_BONUS) + certified


## How fast a cat at board-local `p` walks (1 = normal; Signposts).
func walk_speed_at(p: Vector2) -> float:
	if _signpost_cells == null:
		var near := {}
		var r := int(Economy.SUPPORT_RADIUS[SIGNPOST])
		for a in _items.keys():
			if int(_items[a].get_meta("level")) != SIGNPOST:
				continue
			for y in range(a.y - r, a.y + r + 1):
				for x in range(a.x - r, a.x + r + 1):
					near[Vector2i(x, y)] = true
		_signpost_cells = near
	return Economy.SIGNPOST_SPEED if (_signpost_cells as Dictionary).has(local_to_cell(p)) else 1.0


## How many of this support item help the item at `anchor`.
func _supports_of(support_id: int, anchor: Vector2i) -> int:
	if not _items.has(anchor) or not support_helps(support_id, int(_items[anchor].get_meta("level"))):
		return 0
	return int(supports_for(anchor).get(support_id, 0))


# --- Grand buildings ----------------------------------------------------------------------------

## Every grand building on the island.
func grand_items() -> Array:
	var out := []
	var known := items_by_level()
	for id in MergeGrand.BUILDINGS:
		out.append_array(known.get(id, []))
	return out


func _is_grand_at(anchor: Vector2i) -> bool:
	return _items.has(anchor) and is_grand(int(_items[anchor].get_meta("level")))


## How the grand building at `anchor` is doing (see MergeGrand.info), or {} if there's none.
func grand_info(anchor: Vector2i) -> Dictionary:
	return _customers.get_grand().info(_items[anchor]) if _is_grand_at(anchor) else {}


## Sets how many cats work on the grand building at `anchor`.
func set_workers(anchor: Vector2i, count: int) -> void:
	if _is_grand_at(anchor):
		_customers.get_grand().set_workers(_items[anchor], count)


## Pays rubies to finish the phase the grand building at `anchor` is in. Returns false if there aren't enough.
func rush_grand(anchor: Vector2i) -> bool:
	return _is_grand_at(anchor) and _customers.get_grand().rush(_items[anchor])


## Tester tool: opens every grand building that's still being built. Returns how many.
func finish_grand_buildings() -> int:
	return _customers.get_grand().finish_all()


## Shows an item's picture again after something about it changed.
func refresh_item(item: Sprite2D) -> void:
	_apply_item_visual(item, _anchor_of(item))


func report_wages(item: Sprite2D, amount: int) -> void:
	wages_paid.emit(amount, get_global_transform_with_canvas() * (item.position + MergeGrand.bar_at(int(item.get_meta("level")))))


func report_phase(item: Sprite2D, phases_done: int) -> void:
	grand_phase_done.emit(int(item.get_meta("level")), phases_done, get_global_transform_with_canvas() * item.position)


# --- Tip Jars ----------------------------------------------------------------------------------

func tips_in(anchor: Vector2i) -> int:
	return int((_items[anchor] as Sprite2D).get_meta("tips", 0)) if _items.has(anchor) else 0


## Puts `coins` in a Tip Jar that reaches the shop at `shop`: a random one with room, so more jars
## hold more but don't bring in more. Returns the jar's anchor, or NO_CELL.
func add_tips(shop: Vector2i, coins: int) -> Vector2i:
	if coins <= 0 or not _items.has(shop):
		return NO_CELL
	var shop_id := int(_items[shop].get_meta("level"))
	var jars: Array[Vector2i] = []
	for item in items_of(TIP_JAR):
		var a := _anchor_of(item)
		if tips_in(a) < Economy.TIP_JAR_CAPACITY and support_reaches(a, TIP_JAR, shop, shop_id):
			jars.append(a)
	if jars.is_empty():
		return NO_CELL
	var jar: Vector2i = jars[randi() % jars.size()]
	_set_tips(jar, mini(tips_in(jar) + coins, Economy.TIP_JAR_CAPACITY))
	return jar


## Empties the Tip Jar at `anchor` and returns the coins that were in it.
func take_tips(anchor: Vector2i) -> int:
	var coins := tips_in(anchor)
	if coins > 0:
		_set_tips(anchor, 0)
	return coins


func _set_tips(anchor: Vector2i, coins: int) -> void:
	var jar: Sprite2D = _items[anchor]
	jar.set_meta("tips", coins)
	set_item_frame(jar, tip_frame(coins))
	# A jar being dragged is saved where it lands.
	if jar != _drag_item:
		SaveManager.set_tip_jar(anchor, coins)


## How full a Tip Jar looks: empty, a few coins, half full, full.
static func tip_frame(coins: int) -> int:
	if coins <= 0:
		return 0
	if coins >= Economy.TIP_JAR_CAPACITY:
		return 3
	return 1 if coins * 2 < Economy.TIP_JAR_CAPACITY else 2


# --- Ruby mines --------------------------------------------------------------------------------
# A mine's "ore" is what it has dug up: RubyMine.ROUND of it is one ruby, so a level 4 mine digs 1 a second.

## Rubies waiting in the mine at `anchor`.
func rubies_in(anchor: Vector2i) -> int:
	return floori(_ore_at(anchor) / RubyMine.ROUND)


func _ore_at(anchor: Vector2i) -> float:
	return float((_items[anchor] as Sprite2D).get_meta("ore", 0.0)) if _items.has(anchor) else 0.0


## Lets every mine dig for this many seconds. Returns how many rubies they found.
func work_mines(seconds: float) -> int:
	var found := 0
	for id in range(RUBY_MINE, RUBY_MINE + RubyMine.RUBIES.size()):
		for item: Sprite2D in items_of(id):
			var at := _anchor_of(item)
			var had := rubies_in(at)
			_set_ore(at, minf(_ore_at(at) + seconds * RubyMine.per_round(id), RubyMine.capacity(id) * RubyMine.ROUND))
			found += rubies_in(at) - had
	return found


func _set_ore(anchor: Vector2i, ore: float) -> void:
	var mine: Sprite2D = _items[anchor]
	var news := floori(ore / RubyMine.ROUND) != rubies_in(anchor)
	mine.set_meta("ore", ore)
	# A mine being dragged is saved where it lands.
	if mine != _drag_item:
		SaveManager.set_mine(anchor, int(ore), news)
	_show_ready(mine)


## Empties the mine at `anchor` and returns the rubies that were in it. What it's digging at goes on.
func take_rubies(anchor: Vector2i) -> int:
	var rubies := rubies_in(anchor)
	if rubies > 0:
		forget_undo()  # Undoing the merge would bring them back.
		_set_ore(anchor, fmod(_ore_at(anchor), RubyMine.ROUND))
	return rubies


## A bubble with a ruby over a mine that is worth a tap.
func _show_ready(mine: Sprite2D) -> void:
	var id := int(mine.get_meta("level"))
	var ready := float(mine.get_meta("ore", 0.0)) >= RubyMine.capacity(id) * RubyMine.ROUND * RubyMine.READY_SHARE
	var bubble := mine.get_node_or_null("Ready") as Sprite2D
	if bubble == null:
		if not ready:
			return
		bubble = Sprite2D.new()
		bubble.name = "Ready"
		bubble.texture = RubyMine.READY
		bubble.z_index = 6
		mine.add_child(bubble)
		var bob := bubble.create_tween().set_loops()
		bob.tween_property(bubble, "offset:y", -2.0, 0.5).set_trans(Tween.TRANS_SINE)
		bob.tween_property(bubble, "offset:y", 0.0, 0.5).set_trans(Tween.TRANS_SINE)
	bubble.visible = ready
	bubble.position = Vector2(0.0, roundf(mine.offset.y * 0.62))


## Anchor of the mine whose bubble is at p, or NO_CELL.
func _bubble_at(p: Vector2) -> Vector2i:
	for id in range(RUBY_MINE, RUBY_MINE + RubyMine.RUBIES.size()):
		for item: Sprite2D in items_of(id):
			var bubble := item.get_node_or_null("Ready") as Sprite2D
			if bubble != null and bubble.visible and bubble.get_rect().has_point(p - item.position - bubble.position):
				return _anchor_of(item)
	return NO_CELL


func _rubies_at(cells: Array[Vector2i]) -> int:
	return cells.reduce(func(sum: int, cell: Vector2i) -> int: return sum + rubies_in(cell), 0)


# --- Moving items ------------------------------------------------------------------------------

## Shows a frame of a moving item (see ITEM_FRAMES).
func set_item_frame(item: Sprite2D, frame: int) -> void:
	if int(item.get_meta("frame", 0)) == frame:
		return
	item.set_meta("frame", frame)
	if not _simplify_mode:
		item.texture = item_texture(int(item.get_meta("level")), int(item.get_meta("mask", 0)), frame)


## Steps the items that move by themselves (see ITEM_LOOPS).
func _animate_items() -> void:
	if _simplify_mode:
		return
	for id in ITEM_LOOPS.keys():
		var steps: Array = ITEM_LOOPS[id][1]
		var step := int(_time / float(ITEM_LOOPS[id][0])) % steps.size()
		if int(_loop_steps.get(id, -1)) == step:
			continue
		_loop_steps[id] = step
		for item: Sprite2D in items_of(id):
			set_item_frame(item, int(steps[step]))


## How strongly a Juice Stand draws customers thanks to Toilets and garden beauty (1 = normal).
func stand_draw(anchor: Vector2i) -> float:
	if not _items.has(anchor) or not is_small_shop(int(_items[anchor].get_meta("level"))):
		return 1.0
	return 1.0 + minf(Economy.TOILET_CUSTOMER_BONUS * int(supports_for(anchor).get(TOILET, 0)), Economy.SUPPORT_MAX_BONUS) + Economy.beauty_bonus(beauty_of(anchor))


## Shops the support item at `anchor` reaches and helps (see support_helps).
func stands_reached(anchor: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if not _items.has(anchor):
		return out
	var sid := int(_items[anchor].get_meta("level"))
	for a in _items.keys():
		var id := int(_items[a].get_meta("level"))
		if support_helps(sid, id) and support_reaches(anchor, sid, a, id):
			out.append(a)
	return out


## Points (board-local) a customer walks through from `from` to `to`, ending at `to`: the
## cheapest way over the island, preferring pathways. Straight there if either end is off it.
## With a life ring (`swims`), open water is as good as grass.
func walk_route(from: Vector2, to: Vector2, swims: bool = false) -> Array[Vector2]:
	var route: Array[Vector2] = []
	var cells := _walk_cells(from, to, swims)
	for i in range(1, cells.size() - 1):
		route.append(cell_to_local(cells[i]))
	route.append(to)
	return route


## The tiles of walk_route, or none if it goes straight there.
func _walk_cells(from: Vector2, to: Vector2, swims: bool) -> Array[Vector2i]:
	var a := local_to_cell(from)
	var b := local_to_cell(to)
	if a == b or not _cell_set.has(a) or not _cell_set.has(b):
		return [] as Array[Vector2i]
	return _get_walk_grid(swims).get_id_path(a, b)


## What walk_route weighs up: the "cost" of the way (see WALK_COST_GRASS), and whether it's "wet", through water.
func walk_cost(from: Vector2, to: Vector2, swims: bool = false) -> Dictionary:
	var cells := _walk_cells(from, to, swims)
	var cost := 0.0
	var wet := false
	for i in range(1, cells.size()):
		cost += _get_walk_grid(swims).get_point_weight_scale(cells[i]) * Vector2(cells[i] - cells[i - 1]).length()
		wet = wet or (is_water(cells[i]) and not is_on_deck(cells[i]))
	return {"cost": cost, "wet": wet}


func _get_walk_grid(swims: bool = false) -> AStarGrid2D:
	if swims:
		if _swim_grid == null:
			_swim_grid = _make_walk_grid(true)
		return _swim_grid
	if _walk_grid == null:
		_walk_grid = _make_walk_grid(false)
	return _walk_grid


func _make_walk_grid(swims: bool) -> AStarGrid2D:
	var lo := Vector2i(1 << 20, 1 << 20)
	var hi := -lo
	for c in _cells:
		lo = Vector2i(mini(lo.x, c.x), mini(lo.y, c.y))
		hi = Vector2i(maxi(hi.x, c.x), maxi(hi.y, c.y))
	var grid := AStarGrid2D.new()
	grid.region = Rect2i(lo, hi - lo + Vector2i.ONE) if not _cells.is_empty() else Rect2i(0, 0, 1, 1)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	for y in range(lo.y, hi.y + 1):
		for x in range(lo.x, hi.x + 1):
			var c := Vector2i(x, y)
			if not _cell_set.has(c):
				grid.set_point_solid(c, true)
			elif is_water(c) and not swims and not is_on_deck(c):
				grid.set_point_weight_scale(c, WALK_COST_WATER)
			elif _occ.has(c):
				var id := int(_items[_occ[c]].get_meta("level"))
				grid.set_point_weight_scale(c, WALK_COST_PATH if id == PATH else WALK_COST_GRAND if is_grand(id) else WALK_COST_ITEM)
			else:
				grid.set_point_weight_scale(c, WALK_COST_GRASS)
	return grid


## Whether a building with a deck of its own stands on this water tile (see GameShops), so cats keep their paws dry.
func is_on_deck(cell: Vector2i) -> bool:
	return _occ.has(cell) and GameShops.is_on_water(int(_items[_occ[cell]].get_meta("level")))


func anchor_of(item: Sprite2D) -> Vector2i:
	return _anchor_of(item)


## Shows a support item's influence area for a moment (after a tap).
func show_support_area(anchor: Vector2i) -> void:
	_area_anchor = anchor
	_area_time = AREA_SHOW_TIME
	_redraw()


## Items that stay where they are (they can still be tapped).
static func is_fixed(item_id: int) -> bool:
	return item_id == FOREST


## 2x2 forest anchors covering a plot, minus the blocks listed in `skip` (block coords 0..3).
static func forest_anchors(plot: Vector2i, skip: Array = []) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var blocks := GRID_SIZE / 2
	for by in range(blocks):
		for bx in range(blocks):
			if not skip.has(Vector2i(bx, by)):
				out.append(plot * GRID_SIZE + Vector2i(bx * 2, by * 2))
	return out


static func forest_price() -> int:
	return Economy.forest_clear_price(SaveManager.get_forests_cleared())


static func forest_challenge_target(mode: int = GameMode.Mode.SLASH) -> int:
	return Economy.forest_challenge_target(SaveManager.get_forests_cleared(), mode)


## Which mini-game clears the forest at `cell`. Random-looking but fixed for that forest until
## another forest is cleared, so closing and reopening the popup doesn't reroll an easier game.
static func forest_challenge_mode(cell: Vector2i) -> int:
	var modes := Economy.FOREST_CHALLENGE_MODES.filter(Levels.is_mode_open)
	var h := hash([cell, SaveManager.get_forests_cleared(), "forest"])
	return modes[posmod(h, modes.size())]


## The scene that plays a challenge mode.
static func challenge_scene(mode: int) -> String:
	match mode:
		GameMode.Mode.SLASH:
			return SceneManager.SLASH_SCENE
		GameMode.Mode.SKEWER:
			return SceneManager.SKEWER_SCENE
		GameMode.Mode.JUMBLE:
			return SceneManager.JUMBLE_SCENE
		GameMode.Mode.BASKET:
			return SceneManager.BASKET_SCENE
		GameMode.Mode.CAKE:
			return SceneManager.CAKE_SCENE
		GameMode.Mode.CAFE:
			return SceneManager.CAFE_SCENE
		GameMode.Mode.BOAT:
			return SceneManager.BOAT_SCENE
		GameMode.Mode.DANCE:
			return SceneManager.DANCE_SCENE
		GameMode.Mode.DJ:
			return SceneManager.DJ_SCENE
		GameMode.Mode.BAND:
			return SceneManager.BAND_SCENE
		GameMode.Mode.GUARD:
			return SceneManager.GUARD_SCENE
		GameMode.Mode.WHACK:
			return SceneManager.WHACK_SCENE
		GameMode.Mode.SIP:
			return SceneManager.SIP_SCENE
		GameMode.Mode.IGLOO:
			return SceneManager.IGLOO_SCENE
		GameMode.Mode.SKI:
			return SceneManager.SKI_SCENE
		GameMode.Mode.ICE_HOLES:
			return SceneManager.ICE_HOLES_SCENE
		GameMode.Mode.PYRAMID:
			return SceneManager.PYRAMID_SCENE
		GameMode.Mode.COCO:
			return SceneManager.COCO_SCENE
		GameMode.Mode.HOOK:
			return SceneManager.HOOK_SCENE
		GameMode.Mode.SHOOTER:
			return SceneManager.SHOOTER_SCENE
		GameMode.Mode.CARAVAN:
			return SceneManager.CARAVAN_SCENE
		GameMode.Mode.DIG:
			return SceneManager.DIG_SCENE
		GameMode.Mode.GHOST:
			return SceneManager.GHOST_SCENE
		GameMode.Mode.MAZE:
			return SceneManager.MAZE_SCENE
		GameMode.Mode.POUR:
			return SceneManager.POUR_SCENE
		GameMode.Mode.POTIONS:
			return SceneManager.POTIONS_SCENE
	return SceneManager.GAME_SCENE


## Removes the forest anchored at `cell` from the saved island and counts it. False if none.
static func clear_forest(cell: Vector2i) -> bool:
	var items := SaveManager.get_merge_items()
	if int(items.get(cell, -1)) != FOREST:
		return false
	items.erase(cell)
	SaveManager.set_forests_cleared(SaveManager.get_forests_cleared() + 1)
	DailyMissions.add(DailyMissions.CLEAR_FOREST, 1)
	SaveManager.add_xp(Levels.FOREST_XP)
	PlayGamesManager.sync_achievements()
	SaveManager.set_merge_items(items)
	return true


## Every forest on a plot of the saved island.
static func saved_forests_on(plot: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var items := SaveManager.get_merge_items()
	for cell in items.keys():
		if int(items[cell]) == FOREST and plot_of(cell) == plot:
			out.append(cell)
	return out


## Burns down every forest on `plot` (the Fire Hazard Potion) and returns where they stood. They count
## for the missions, but don't make the next forest dearer the way clearing them one by one does.
static func burn_forests(plot: Vector2i) -> Array[Vector2i]:
	var burnt := saved_forests_on(plot)
	if burnt.is_empty():
		return burnt
	var items := SaveManager.get_merge_items()
	for cell in burnt:
		items.erase(cell)
	DailyMissions.add(DailyMissions.CLEAR_FOREST, burnt.size())
	SaveManager.add_xp(Levels.FOREST_XP * burnt.size())
	SaveManager.add_forests_burnt(burnt.size())
	PlayGamesManager.sync_achievements()
	SaveManager.set_merge_items(items)
	return burnt


## Pays cash to clear the forest at `cell`. False if there isn't one there or not enough cash.
static func pay_to_clear_forest(cell: Vector2i) -> bool:
	if int(SaveManager.get_merge_items().get(cell, -1)) != FOREST:
		return false
	if not SaveManager.spend_cash(forest_price()):
		return false
	return clear_forest(cell)


## Beat (or not) a forest challenge with `score`. On a win the forest goes and the bonus is paid.
## Returns the bonus paid (0 when the score fell short or the forest is already gone).
static func resolve_forest_challenge(cell: Vector2i, target: int, score: int) -> int:
	if score < target:
		return 0
	var bonus := Economy.forest_challenge_bonus(SaveManager.get_forests_cleared())
	if not clear_forest(cell):
		return 0
	SaveManager.add_cash(bonus)
	return bonus


static func clamp_item(item_id: int) -> int:
	return clampi(item_id, 0, ITEM_TEXTURES.size() - 1)


## Image pixel that sits on the footprint centre: the middle of the base, a quarter of the width
## above the bottom edge (8 px for one-tile items, 12 px for 2x1 ones, 16 px for 2x2 ones). An
## item's image is 32 px wide per tile of (x + y) / 2, so this holds for every footprint.
static func item_anchor(tex: Texture2D) -> Vector2:
	return Vector2(floorf(tex.get_width() * 0.5), float(tex.get_height()) - floorf(tex.get_width() * 0.25))


## All tiles of the land the player owns, sorted back-to-front so each tile's dirt sides are
## hidden by the tiles in front of it, leaving them visible only along the island's outer edges.
static func island_cells() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for plot in SaveManager.get_merge_plots():
		cells.append_array(plot_cells(plot))
	cells.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		return a.x + a.y < b.x + b.y if a.x + a.y != b.x + b.y else a.x < b.x
	)
	return cells


static func plot_cells(plot: Vector2i) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for y in range(GRID_SIZE):
		for x in range(GRID_SIZE):
			cells.append(plot * GRID_SIZE + Vector2i(x, y))
	return cells


## Plots that can be bought next: north, south, east or west of land already owned.
static func candidate_plots() -> Array[Vector2i]:
	var owned := SaveManager.get_merge_plots()
	var out: Array[Vector2i] = []
	for plot in owned:
		for d in PLOT_DIRS:
			var n: Vector2i = plot + d
			if not owned.has(n) and not out.has(n):
				out.append(n)
	return out


static func next_land_price() -> int:
	return Economy.land_price(SaveManager.get_merge_plots().size())


## Buys `plot` with cash. Returns false if it isn't next to owned land or there isn't enough cash.
static func buy_plot(plot: Vector2i) -> bool:
	if not candidate_plots().has(plot):
		return false
	if not SaveManager.spend_cash(next_land_price()):
		return false
	var is_first := SaveManager.get_merge_plots().size() == 1
	SaveManager.add_merge_plot(plot)
	# New land comes overgrown: forest on every 2x2 block but a couple of random clearings. The first is mostly open.
	var blocks: Array = []
	for by in range(GRID_SIZE / 2):
		for bx in range(GRID_SIZE / 2):
			blocks.append(Vector2i(bx, by))
	blocks.shuffle()
	var clearings := blocks.size() - FIRST_PLOT_FORESTS if is_first else NEW_PLOT_CLEARINGS
	var items := SaveManager.get_merge_items()
	for a in forest_anchors(plot, blocks.slice(0, clearings)):
		items[a] = FOREST
	SaveManager.set_merge_items(items)
	return true


## Free tiles on the saved island (water doesn't count, piers on it do).
static func saved_empty_cells() -> Array[Vector2i]:
	var occ := occupied_cells(SaveManager.get_merge_items())
	var water := saved_water_cells()
	var out: Array[Vector2i] = []
	for c in island_cells():
		if not occ.has(c) and not water.has(c):
			out.append(c)
	return out


## Water tiles without a pier on the saved island, as a set.
static func saved_water_cells() -> Dictionary:
	var looks := SaveManager.get_land_looks()
	var piers := SaveManager.get_piers()
	var out := {}
	for plot in SaveManager.get_merge_plots():
		if int(looks.get(plot, Land.SPRING)) == Land.WATER:
			for c in plot_cells(plot):
				if not piers.has(c):
					out[c] = true
	return out


## Puts a new item (an id, see ITEM_TEXTURES) on a random free spot of the saved island (used by
## the Store, so it works from the menu too). Returns false when there is no room for it.
## Anchor cell of the last item add_box_to_save() placed (for effects there).
static var last_added_cell := Vector2i(-1048576, -1048576)


static func add_box_to_save(level: int) -> bool:
	if is_potion(level) or is_sky_potion(level) or is_land_spell(level):  # Poured on a plot or the sky, never put on the island.
		return false
	ensure_island_started()
	var items := SaveManager.get_merge_items()
	var id := clamp_item(level)
	var occ := occupied_cells(items)
	var water := saved_water_cells()
	var free := {}
	for c in island_cells():
		if not occ.has(c):
			free[c] = true
	var spots := free.keys()
	spots.shuffle()
	if id == PIER or GameShops.is_on_water(id):
		# Next to land or another pier if it can be, so a pier grows out from the shore.
		var by_shore := func(at: Vector2i) -> bool:
			return footprint(at, id).any(func(c: Vector2i) -> bool: return PLOT_DIRS.any(func(d: Vector2i) -> bool: return free.has(c + d) and not water.has(c + d)))
		spots = spots.filter(by_shore) + spots
	var wet := func(c: Vector2i) -> bool: return water.has(c)
	for c in spots:
		if footprint(c, id).all(func(f: Vector2i) -> bool: return free.has(f)) and ground_suits(c, id, wet):
			last_added_cell = c
			if id == PIER:
				var piers := SaveManager.get_piers()
				piers[c] = 1
				SaveManager.set_piers(piers)
			else:
				items[c] = id
				SaveManager.set_merge_items(items, true, null, null, _grand_with(c, id))
			return true
	return false


## The saved grand buildings, with the one going up at `at` as far as it was when it went into the stash.
static func _grand_with(at: Vector2i, item_id: int) -> Variant:
	var state := SaveManager.take_stashed_grand(item_id) if is_grand(item_id) else {}
	if state.is_empty():
		return null
	var grand := SaveManager.get_grand()
	grand[at] = state
	return grand


## Whether the ground at `anchor` is right for an item. `wet` tells if a cell is water without a pier.
## A Pier, a Fishing Dock and the Summer Melon Island need water, a Boat Shop needs half of each (see boat_side), all the others
## dry ground.
static func ground_suits(anchor: Vector2i, item_id: int, wet: Callable) -> bool:
	if item_id == PIER:
		return wet.call(anchor)
	if item_id == BOAT_SHOP:
		return boat_side(anchor, wet) >= 0
	if item_id == SUMMER_ISLAND or GameShops.is_on_water(item_id):
		return footprint(anchor, item_id).all(wet)
	return not footprint(anchor, item_id).any(wet)


## Which way a Boat Shop at `anchor` faces the water: 0 with it in the y + 1 row (lower left on
## screen), 1 with it in the x + 1 column (lower right), -1 if it can't stand there.
static func boat_side(anchor: Vector2i, wet: Callable) -> int:
	if wet.call(anchor) or not wet.call(anchor + Vector2i.ONE):
		return -1
	var right: bool = wet.call(anchor + Vector2i.RIGHT)
	var down: bool = wet.call(anchor + Vector2i.DOWN)
	if right == down:
		return -1
	return 0 if down else 1


func _on_land_changed() -> void:
	_build_island()
	_sync_from_save(false)
	land_changed.emit()


func _build_island() -> void:
	_lands = SaveManager.get_land_looks()
	_cells = island_cells()
	_cell_set.clear()
	for c in _cells:
		_cell_set[c] = true
	_island_rect = _compute_island_rect()
	_land.rebuild(SaveManager.get_merge_plots())
	_land_version += 1
	_walk_grid = null
	_swim_grid = null
	_forget_known()
	_redraw()

## Bounding box of the island (tile tops plus dirt sides) in board-local source pixels.
func get_island_rect() -> Rect2:
	return _island_rect


func _compute_island_rect() -> Rect2:
	var r := Rect2()
	var first := true
	for c in _cells:
		var tile := Rect2(cell_to_local(c) - TILE_ANCHOR, Vector2(32.0, 28.0))
		r = tile if first else r.merge(tile)
		first = false
	return r


## Size of the island in source pixels (for fitting it to the screen).
func get_island_size() -> Vector2:
	return get_island_rect().size


## Island centre offset from the board origin, in source pixels.
func get_island_center() -> Vector2:
	return get_island_rect().get_center()


## First visit (or first Store purchase): the island starts open, with START_FORESTS at the back and a few
## free boxes to merge.
static func ensure_island_started() -> void:
	if SaveManager.is_merge_started():
		return
	var items := {}
	for block in START_FORESTS:
		items[block * 2] = FOREST
	var spots := START_SPOTS.duplicate()
	spots.shuffle()
	for i in range(START_ITEMS.size()):
		items[spots[i]] = int(START_ITEMS[i])
	SaveManager.set_merge_items(items, false)


## Where on the screen two items of this line are that can merge now, or empty.
func pair_to_merge(line: int) -> Array[Vector2]:
	var out: Array[Vector2] = []
	var cells := _items.keys().filter(func(c: Vector2i) -> bool: return line_of(int(_items[c].get_meta("level"))) == line)
	for i in range(cells.size()):
		for j in range(i + 1, cells.size()):
			if _can_merge(_items[cells[i]], _items[cells[j]]):
				# From the body of the first to the ground under the second: that's how a drag picks up and drops.
				var id := int(_items[cells[i]].get_meta("level"))
				out.append(get_global_transform_with_canvas() * (footprint_center(cells[i], id) - Vector2(0.0, 10.0)))
				out.append(get_global_transform_with_canvas() * footprint_center(cells[j], id))
				return out
	return out


## Makes the sprites match the saved island. With animate, newly added boxes pop in.
func _sync_from_save(animate: bool) -> void:
	_cancel_drag()
	var piers := SaveManager.get_piers()
	for cell in _piers.keys():
		if not piers.has(cell):
			(_piers[cell] as Sprite2D).queue_free()
			_piers.erase(cell)
	for cell in piers.keys():
		if not _piers.has(cell) and has_cell(cell):
			_make_pier(cell, animate)
	var saved := SaveManager.get_merge_items()
	for cell in _items.keys():
		var item: Sprite2D = _items[cell]
		if not saved.has(cell) or int(saved[cell]) != int(item.get_meta("level")):
			item.queue_free()
			_items.erase(cell)
			_by_level = {}
		elif is_mine(int(saved[cell])) and int(_ore_at(cell)) != int(SaveManager.get_mines().get(cell, 0)):
			# Another save can have the same mine in the same place.
			item.set_meta("ore", float(SaveManager.get_mines().get(cell, 0)))
			_show_ready(item)
	_rebuild_occ()
	for cell in saved.keys():
		var c: Vector2i = cell
		var id := clamp_item(int(saved[cell]))
		if _items.has(c) or not _is_free(c, id, []):
			continue
		var item := _make_item(id, c)
		if animate:
			_pop_in(item)
	_refresh_autotiles()
	if _customers != null:
		_customers.forget_routes()
	_redraw()


func _pop_in(item: Sprite2D) -> void:
	item.scale = Vector2(0.2, 0.2)
	item.create_tween().tween_property(item, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _make_pier(cell: Vector2i, animate: bool) -> void:
	var pier := Sprite2D.new()
	pier.centered = false
	pier.position = cell_to_local(cell)
	pier.set_meta("level", PIER)
	_apply_item_visual(pier, cell)
	_pier_layer.add_child(pier)
	_piers[cell] = pier
	if animate:
		_pop_in(pier)


func _on_save_changed() -> void:
	_sync_from_save(true)


## Writes the current island to the save without echoing back into _on_save_changed.
func _save_board() -> void:
	var out := {}
	var looks := {}
	var tips := {}
	var grand := {}
	var mines := {}
	for cell in _items.keys():
		var id := int(_items[cell].get_meta("level"))
		out[cell] = id
		if is_bush(id):
			looks[cell] = int(_items[cell].get_meta("look", 0))
		elif id == TIP_JAR and tips_in(cell) > 0:
			tips[cell] = tips_in(cell)
		elif is_grand(id):
			grand[cell] = MergeGrand.state_of(_items[cell])
		elif is_mine(id):
			mines[cell] = int(_ore_at(cell))
	SaveManager.set_merge_items(out, false, looks, tips, grand, mines)
	_refresh_autotiles()


func _save_piers() -> void:
	var out := {}
	for cell in _piers.keys():
		out[cell] = 1
	SaveManager.set_piers(out, false)
	_refresh_autotiles()
	_customers.forget_routes()


## Neighbour mask (see AUTOTILE_ITEMS) of a decoration at `cell`. A pier joins up with dry ground too.
func autotile_mask(cell: Vector2i, item_id: int) -> int:
	var mask := 0
	var dirs := [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]
	for i in range(4):
		var n: Vector2i = cell + dirs[i]
		if item_id == PIER:
			if has_cell(n) and (not is_water(n) or is_on_deck(n)):
				mask |= 1 << i
		elif _items.has(n) and int(_items[n].get_meta("level")) == item_id:
			mask |= 1 << i
	return mask


## Gives every decoration the frame that joins it to its matching neighbours.
func _refresh_autotiles() -> void:
	_walk_grid = null  # Items moved: customers' walking costs change.
	_swim_grid = null
	_forget_known()
	_night.look_again()
	if _simplify_mode:
		return
	for cell in _items.keys():
		var id := int(_items[cell].get_meta("level"))
		if AUTOTILE_ITEMS.has(id):
			var mask := autotile_mask(cell, id)
			_items[cell].set_meta("mask", mask)
			(_items[cell] as Sprite2D).texture = item_texture(id, mask, int(_items[cell].get_meta("frame", 0)))
		elif id == BOAT_SHOP:
			_apply_item_visual(_items[cell], cell)
	for cell in _piers.keys():
		_apply_item_visual(_piers[cell], cell)


func cell_to_local(cell: Vector2i) -> Vector2:
	return Vector2(float(cell.x - cell.y) * TILE_HALF.x, float(cell.x + cell.y) * TILE_HALF.y)


func local_to_cell(p: Vector2) -> Vector2i:
	var a := p.x / TILE_HALF.x
	var b := p.y / TILE_HALF.y
	return Vector2i(roundi((a + b) * 0.5), roundi((b - a) * 0.5))


func has_cell(cell: Vector2i) -> bool:
	return _cell_set.has(cell)


## Sprites of every item on the board (customers use them to find stands and bushes).
func get_item_sprites() -> Array:
	return _items.values()


## The sprites of every item with this id. (Most of the game asks for a few kinds, over and over, and a big
## island has a thousand items.)
func items_of(item_id: int) -> Array:
	return items_by_level().get(item_id, [])


func items_by_level() -> Dictionary:
	if _by_level.is_empty():
		for item: Sprite2D in _items.values():
			var id := int(item.get_meta("level"))
			if not _by_level.has(id):
				_by_level[id] = []
			(_by_level[id] as Array).append(item)
	return _by_level


## Forgets what was worked out from the items and the land.
func _forget_known() -> void:
	_signpost_cells = null
	_bushes_known = []
	_supports_known.clear()
	_beauty_known.clear()
	_by_level = {}
	_anchors = {}


## Every bush on the board. Each cat on its way home looks for the nearest one all the time.
func get_bushes() -> Array[Sprite2D]:
	if _bushes_known.is_empty() or not _bushes_known.all(func(b: Variant) -> bool: return is_instance_valid(b) and not (b as Node).is_queued_for_deletion()):
		_bushes_known = []
		for item in _items.values():
			if is_bush(int(item.get_meta("level"))):
				_bushes_known.append(item)
	return _bushes_known


func get_items_layer() -> Node2D:
	return _items_layer


## Under the items, where the paths are.
func get_ground_layer() -> Node2D:
	return _ground_layer


## Whether nothing stands on any tile of a plot, not even partly.
func is_plot_empty(plot: Vector2i) -> bool:
	return not plot_cells(plot).any(func(c: Vector2i) -> bool: return _occ.has(c))


func get_customers() -> MergeCustomers:
	return _customers


func get_empty_cells() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for c in _cells:
		if not _occ.has(c) and not is_water(c):
			out.append(c)
	return out


func _rebuild_occ() -> void:
	_occ.clear()
	for a in _items.keys():
		for c in footprint(a, int(_items[a].get_meta("level"))):
			_occ[c] = a


## True if an item can go at `anchor`: free tiles, with the right ground under them.
func _fits(anchor: Vector2i, item_id: int, ignore: Array) -> bool:
	return _is_free(anchor, item_id, ignore) and ground_suits(anchor, item_id, is_water)


## True if every tile the item covers at `anchor` is on the island and free (or held by `ignore`).
func _is_free(anchor: Vector2i, item_id: int, ignore: Array) -> bool:
	for c in footprint(anchor, item_id):
		if not has_cell(c):
			return false
		if _occ.has(c) and not ignore.has(_occ[c]):
			return false
	return true


## Board-local centre of an item's footprint.
func footprint_center(anchor: Vector2i, item_id: int) -> Vector2:
	return cell_to_local(anchor) + footprint_offset(item_id)


## From the anchor cell's centre to the footprint centre, in board pixels.
static func footprint_offset(item_id: int) -> Vector2:
	var d := item_dims(item_id) - Vector2i.ONE
	return Vector2(float(d.x - d.y) * TILE_HALF.x * 0.5, float(d.x + d.y) * TILE_HALF.y * 0.5)


func _apply_item_visual(item: Sprite2D, cell: Vector2i = NO_CELL) -> void:
	var id := int(item.get_meta("level"))
	if _simplify_mode:
		item.texture = simple_item_texture(id)
	elif is_bush(id):
		item.texture = item_texture(id, int(item.get_meta("look", 0)))
	else:
		var mask := autotile_mask(cell, id) if AUTOTILE_ITEMS.has(id) and cell != NO_CELL else 0
		if id == BOAT_SHOP:
			mask = maxi(boat_side(cell, is_water), 0)
		elif is_grand(id) and item.has_meta("grand") and not MergeGrand.is_open(item):
			mask = int(MergeGrand.state_of(item)["phase"]) + 1
		item.set_meta("mask", mask)
		item.texture = item_texture(id, mask, int(item.get_meta("frame", 0)))
	item.offset = -item_anchor(item.texture)
	if (id == PIER or GameShops.is_on_water(id)) and not _simplify_mode:
		item.offset.y += PIER_DROP


## `look` picks a bush's variation; -1 takes the saved one.
func _make_item(level: int, cell: Vector2i, look: int = -1) -> Sprite2D:
	var item := Sprite2D.new()
	item.centered = false
	item.position = footprint_center(cell, level)
	item.set_meta("level", level)
	if is_bush(level):
		if look < 0:
			look = int(SaveManager.get_bush_looks().get(cell, default_bush_look(cell)))
		item.set_meta("look", posmod(look, BUSH_LOOKS))
	if level == TIP_JAR:
		var tips := int(SaveManager.get_tip_jars().get(cell, 0))
		item.set_meta("tips", tips)
		item.set_meta("frame", tip_frame(tips))
	if is_mine(level):
		item.set_meta("ore", float(SaveManager.get_mines().get(cell, 0)))
	if is_grand(level):
		item.set_meta("grand", SaveManager.get_grand().get(cell, MergeGrand.new_state()))
	_apply_item_visual(item, cell)
	(_ground_layer if GROUND_ITEMS.has(level) else _items_layer).add_child(item)
	_items[cell] = item
	_by_level = {}
	if is_mine(level):
		_show_ready(item)
	for c in footprint(cell, level):
		_occ[c] = cell
	return item


# --- View: zoom and pan ------------------------------------------------------------------------

## Called by the scene on layout: where the island's centre sits on screen, the scale that fits
## one land plot, and the free screen area. Zoom and pan are applied on top of this.
func set_view_base(center: Vector2, base_scale: float, avail_size: Vector2 = Vector2.ZERO) -> void:
	_view_center = center
	_base_scale = base_scale
	_avail_size = avail_size
	_update_min_zoom()
	_apply_view()


## Lets the player zoom out far enough to see the whole island, however big it grows.
func _update_min_zoom() -> void:
	_min_zoom = MIN_ZOOM
	var island := get_island_size()
	if _avail_size.x > 0.0 and island.x > 0.0:
		var fit := minf(_avail_size.x / island.x, _avail_size.y / island.y) / _base_scale
		_min_zoom = minf(MIN_ZOOM, fit)
	_zoom = clampf(_zoom, _min_zoom, MAX_ZOOM)


## Size of one 8x8 land plot in source pixels.
static func get_plot_size() -> Vector2:
	return Vector2(float(GRID_SIZE * 2) * TILE_HALF.x, float(GRID_SIZE * 2) * TILE_HALF.y + 12.0)


## Whether a board-local point is on the part of the screen the bars at the top and bottom leave free.
func is_in_view(p: Vector2) -> bool:
	return Rect2(_view_center - _avail_size * 0.5, _avail_size).has_point(position + p * scale)


func get_zoom() -> float:
	return _zoom


func reset_view() -> void:
	_zoom = 1.0
	_pan = Vector2.ZERO
	_apply_view()


## Eases the view back to the default fit: call with t going 0 -> 1 (from a tween).
func set_view_lerp(t: float) -> void:
	if t <= 0.0:
		_reset_from = [_zoom, _pan]
	var from_zoom: float = _reset_from[0]
	var from_pan: Vector2 = _reset_from[1]
	_zoom = lerpf(from_zoom, 1.0, t)
	_pan = from_pan.lerp(Vector2.ZERO, t)
	_apply_view()


## Zooms by factor, keeping the point under screen_pos (viewport pixels) still.
func zoom_at(screen_pos: Vector2, factor: float) -> void:
	var old_s := _base_scale * _zoom
	var new_zoom := clampf(_zoom * factor, _min_zoom, MAX_ZOOM)
	if is_equal_approx(new_zoom, _zoom):
		return
	var local := (screen_pos - position) / old_s
	_zoom = new_zoom
	var new_s := _base_scale * _zoom
	var new_pos := screen_pos - local * new_s
	_pan = new_pos - (_view_center - get_island_center() * new_s)
	_apply_view()


func pan_by(delta: Vector2) -> void:
	_pan += delta
	_apply_view()


func _apply_view() -> void:
	var s := _base_scale * _zoom
	# Keep at least part of the island on screen: the pan may move the centre by up to half the
	# zoomed island size (plus a little slack).
	var limit := get_island_size() * s * 0.5 + Vector2(40.0, 40.0)
	_pan = _pan.clamp(-limit, limit)
	scale = Vector2(s, s)
	position = (_view_center + _pan - get_island_center() * s).round()
	view_changed.emit()


func _handle_view_input(event: InputEvent) -> bool:
	# Pinch with two fingers (zoom + pan). Touch events arrive alongside the emulated mouse ones;
	# while two fingers are down the mouse events are ignored.
	if event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed:
			_touches[st.index] = st.position
		else:
			_touches.erase(st.index)
		if _touches.size() >= 2 and not _pinching:
			_pinching = true
			_panning = false
			_cancel_drag()
			_start_pinch()
		elif _touches.size() >= 2:
			_start_pinch()
		elif _touches.is_empty():
			_pinching = false
		return true
	if event is InputEventScreenDrag:
		var sd := event as InputEventScreenDrag
		_touches[sd.index] = sd.position
		if _pinching and _touches.size() >= 2:
			var pts := _touches.values()
			var a: Vector2 = pts[0]
			var b: Vector2 = pts[1]
			var dist := maxf(a.distance_to(b), 1.0)
			var mid := (a + b) * 0.5
			zoom_at(mid, dist / maxf(_pinch_dist, 1.0))
			pan_by(mid - _pinch_mid)
			_pinch_dist = dist
			_pinch_mid = mid
		return _pinching
	if event is InputEventMagnifyGesture:
		var mg := event as InputEventMagnifyGesture
		zoom_at(mg.position, mg.factor)
		return true
	if event is InputEventPanGesture:
		pan_by(-(event as InputEventPanGesture).delta * 12.0)
		return true
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			zoom_at(mb.position, WHEEL_STEP)
			return true
		if mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			zoom_at(mb.position, 1.0 / WHEEL_STEP)
			return true
	return false


func _start_pinch() -> void:
	var pts := _touches.values()
	var a: Vector2 = pts[0]
	var b: Vector2 = pts[1]
	_pinch_dist = maxf(a.distance_to(b), 1.0)
	_pinch_mid = (a + b) * 0.5


# --- Expand mode & Simplify mode --------------------------------------------------------------

func set_expand_mode(on: bool) -> void:
	_expand_mode = on
	if on:
		_cancel_drag()
	_redraw()


func is_expand_mode() -> bool:
	return _expand_mode


## Camera Only: a finger on the island moves the view, whatever it lands on, so nothing gets dragged by accident.
## Taps still work, and so does putting things down from the stash.
func set_camera_only(on: bool) -> void:
	_camera_only = on
	_press_cell = NO_CELL
	_cancel_drag()


func is_camera_only() -> bool:
	return _camera_only


func set_simplify_mode(on: bool) -> void:
	_simplify_mode = on
	_cancel_drag()
	for cell in _items.keys():
		_apply_item_visual(_items[cell], cell)
	for cell in _piers.keys():
		_apply_item_visual(_piers[cell], cell)
	if _ext_drag != null:
		_apply_item_visual(_ext_drag, NO_CELL)
	if _customers != null:
		_customers.set_simplified(on)
	_apply_night()
	_redraw()


func is_simplify_mode() -> bool:
	return _simplify_mode


## Board-local centre of a plot (middle of its 8x8 tiles).
func plot_local_center(plot: Vector2i) -> Vector2:
	var mid := float(GRID_SIZE - 1) * 0.5
	var cx := float(plot.x * GRID_SIZE) + mid
	var cy := float(plot.y * GRID_SIZE) + mid
	return Vector2((cx - cy) * TILE_HALF.x, (cx + cy) * TILE_HALF.y)


## Where a plot's centre is on screen (canvas pixels), for placing its buy button.
func plot_screen_center(plot: Vector2i) -> Vector2:
	return get_global_transform_with_canvas() * plot_local_center(plot)


## The plot a board-local point falls on.
func local_to_plot(p: Vector2) -> Vector2i:
	return plot_of(local_to_cell(p))


## The plot a tile belongs to.
static func plot_of(cell: Vector2i) -> Vector2i:
	return Vector2i(floori(float(cell.x) / float(GRID_SIZE)), floori(float(cell.y) / float(GRID_SIZE)))


# --- Land looks and potions --------------------------------------------------------------------

## A plot's look (see Land).
func land_of(plot: Vector2i) -> int:
	return int(_lands.get(plot, Land.SPRING))


## Whether a tile is water you can't walk or build on (one with a pier isn't).
func is_water(cell: Vector2i) -> bool:
	return land_of(plot_of(cell)) == Land.WATER and not _piers.has(cell)


func has_pier(cell: Vector2i) -> bool:
	return _piers.has(cell)


## The middle of the dry tile nearest to `p` (board-local), or `p` itself if there is none.
func nearest_dry(p: Vector2) -> Vector2:
	var best := p
	var least := INF
	for c in _cells:
		var at := cell_to_local(c)
		if not is_water(c) and at.distance_squared_to(p) < least:
			least = at.distance_squared_to(p)
			best = at
	return best


## Whether a boat can go here: water on the island with nothing on it.
func is_open_water(cell: Vector2i) -> bool:
	return has_cell(cell) and is_water(cell) and not _occ.has(cell)


func has_open_water() -> bool:
	return _cells.any(is_open_water)


func _on_land_looks_changed() -> void:
	_lands = SaveManager.get_land_looks()
	_walk_grid = null
	_swim_grid = null
	_refresh_autotiles()
	if _customers != null:
		_customers.forget_routes()
	_redraw()


## Why a potion can't be poured on a plot (a translation key), or "" if it can.
func pour_problem(potion: int, plot: Vector2i) -> String:
	if not _cell_set.has(plot * GRID_SIZE):
		return "land.drag_hint"
	if land_of(plot) == potion_land(potion):
		return "land.same"
	if potion_land(potion) == Land.WATER and plot_cells(plot).any(func(c: Vector2i) -> bool: return _occ.has(c)):
		return "land.not_empty"
	# Piers and boat shops need their water.
	if land_of(plot) == Land.WATER and plot_cells(plot).any(func(c: Vector2i) -> bool: return _occ.has(c) or _piers.has(c)):
		return "land.has_pier"
	return ""


## Lets go of the potion being dragged from the stash. Gives the plot under it its look and returns
## "", or returns what's wrong (see pour_problem).
func pour_stash_drag(screen_pos: Vector2) -> String:
	if _ext_drag == null:
		return "land.drag_hint"
	move_stash_drag(screen_pos)
	var potion := int(_ext_drag.get_meta("level"))
	var cell := _ext_cell
	end_stash_drag()
	var plot := plot_of(cell)
	var problem := pour_problem(potion, plot)
	if problem.is_empty():
		_pour = {"plot": plot, "from": land_of(plot), "at": cell, "t": 0.0}
		SaveManager.set_land_look(plot, potion_land(potion))
	return problem


## Why the Fire Hazard Potion can't be used on a plot (a translation key), or "" if it can.
func burn_problem(plot: Vector2i) -> String:
	if not _cell_set.has(plot * GRID_SIZE):
		return "land.drag_hint"
	return "land.no_forest" if saved_forests_on(plot).is_empty() else ""


## Lets go of the Fire Hazard Potion being dragged from the stash. Burns down the forests of the plot
## under it and returns "", or returns what's wrong (see burn_problem).
func burn_stash_drag(screen_pos: Vector2) -> String:
	if _ext_drag == null:
		return "land.drag_hint"
	move_stash_drag(screen_pos)
	var from := _ext_cell
	end_stash_drag()
	var plot := plot_of(from)
	var problem := burn_problem(plot)
	if problem.is_empty():
		for cell in burn_forests(plot):
			_show_burning(cell, 0.04 * Vector2(cell - from).length())
	return problem


## The forest is gone already; this is only its picture going up in flames.
func _show_burning(cell: Vector2i, delay: float) -> void:
	var tree := Sprite2D.new()
	tree.centered = false
	tree.texture = simple_item_texture(FOREST) if _simplify_mode else item_texture(FOREST)
	tree.offset = -item_anchor(tree.texture)
	tree.position = footprint_center(cell, FOREST)
	_items_layer.add_child(tree)
	var tw := tree.create_tween()
	tw.tween_interval(delay)
	tw.tween_property(tree, "modulate", Color(2.2, 1.1, 0.35), 0.12)
	tw.tween_callback(func() -> void: forest_burnt.emit(get_global_transform_with_canvas() * (tree.position - Vector2(0.0, 14.0))))
	tw.tween_property(tree, "modulate", Color(0.35, 0.16, 0.1), 0.25)
	tw.parallel().tween_property(tree, "scale", Vector2(0.9, 0.55), 0.25)
	tw.tween_property(tree, "modulate:a", 0.0, 0.2)
	tw.tween_callback(tree.queue_free)


## Lights up what a potion of the Ruby Shop would take away where it's held now.
func _mark_targets(potion: int, plot: Vector2i) -> void:
	var glow: Color = {FIRE_POTION: Color(1.5, 0.85, 0.5), TELEPORT_POTION: Color(0.75, 1.25, 1.5), PURGATORY_POTION: Color(1.6, 0.5, 0.5)}[potion]
	for cell in _items.keys():
		var item: Sprite2D = _items[cell]
		var id := int(item.get_meta("level"))
		var hit := plot != NO_CELL and touches(cell, id, plot) and (potion == PURGATORY_POTION or (id == FOREST) == (potion == FIRE_POTION))
		item.modulate = glow if hit else Color.WHITE
	if potion != FIRE_POTION:
		for cell in _piers.keys():
			(_piers[cell] as Sprite2D).modulate = glow if plot_of(cell) == plot else Color.WHITE


# --- Teleportation and Purgatory ---------------------------------------------------------------
# Both take everything that touches the land, also what stands partly on the one next to it: a land can't
# be left empty otherwise.

## Whether an item covers any tile of a plot.
static func touches(anchor: Vector2i, item_id: int, plot: Vector2i) -> bool:
	return footprint(anchor, item_id).any(func(c: Vector2i) -> bool: return plot_of(c) == plot)


## Anchors of everything on a plot of the saved island, forests too (piers are kept apart).
static func saved_items_on(plot: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var items := SaveManager.get_merge_items()
	for cell in items.keys():
		if touches(cell, int(items[cell]), plot):
			out.append(cell)
	return out


## What's on a land: how many "buildings", "forests" and "others", the "rubies" it would leave in
## purgatory, a "grand" building's id (or -1), and whether anything is "shared" with the land next to it.
static func land_contents(plot: Vector2i) -> Dictionary:
	var out := {"buildings": 0, "forests": 0, "others": 0, "rubies": 0, "grand": -1, "shared": false}
	var items := SaveManager.get_merge_items()
	for cell in saved_items_on(plot):
		var id := int(items[cell])
		out["forests" if id == FOREST else "buildings" if is_shop(id) or is_grand(id) else "others"] += 1
		out["rubies"] += Economy.purgatory_rubies(id)
		if is_grand(id):
			out["grand"] = id
		if footprint(cell, id).any(func(c: Vector2i) -> bool: return plot_of(c) != plot):
			out["shared"] = true
	for cell in SaveManager.get_piers().keys():
		if plot_of(cell) == plot:
			out["others"] += 1
	return out


## Why one of the Ruby Shop's potions can't be used on a plot (a translation key), or "" if it can.
func spell_problem(potion: int, plot: Vector2i) -> String:
	if potion == FIRE_POTION:
		return burn_problem(plot)
	if not _cell_set.has(plot * GRID_SIZE):
		return "land.drag_hint"
	var there := land_contents(plot)
	if int(there["buildings"]) + int(there["others"]) > 0:
		return ""
	if potion == TELEPORT_POTION:
		return "land.nothing_to_stash"
	return "land.nothing_here" if int(there["forests"]) == 0 else ""


## Lets go of the potion being dragged from the stash and returns the tile it landed on. Nothing happens
## yet (see teleport_land and purge_land).
func end_spell_drag(screen_pos: Vector2) -> Vector2i:
	if _ext_drag == null:
		return NO_CELL
	move_stash_drag(screen_pos)
	var at := _ext_cell
	end_stash_drag()
	return at


## Keeps a land and all that's on it marked in red while the player is asked about it. NO_CELL stops it.
func mark_doomed(plot: Vector2i) -> void:
	_doomed_plot = plot
	_mark_targets(PURGATORY_POTION, plot)
	_redraw()


## Takes everything but forests off the land around `at`, into the cardboard box. A grand building keeps how far it
## is, and the coins in Tip Jars and rubies in mines are paid out.
func teleport_land(at: Vector2i) -> void:
	var plot := plot_of(at)
	_save_board()  # How far a grand building is isn't written all the time.
	var items := SaveManager.get_merge_items()
	var piers := SaveManager.get_piers()
	var ids: Array[int] = []
	var grand: Array[Dictionary] = []
	var gone: Array[Vector2i] = []
	for cell in saved_items_on(plot):
		var id := int(items[cell])
		if id == FOREST:
			continue
		if is_grand(id):
			grand.append(_kept_state(id, cell))
		ids.append(id)
		gone.append(cell)
	_show_vanishing(gone, plot, at, false)
	var tips := _tips_at(gone)
	var rubies := _rubies_at(gone)
	for cell in gone:
		items.erase(cell)
	for cell in piers.keys():
		if plot_of(cell) == plot:
			piers.erase(cell)
			ids.append(PIER)
	SaveManager.move_to_box(ids, grand, items, piers)
	SaveManager.add_cash(tips)
	_pay_rubies(rubies, footprint_center(at, BOX))


## Destroys everything on the land around `at`, forests too, and scatters rubies over it: some for each
## building (see Economy.purgatory_rubies). Rubies that lay there already are collected, and coins in Tip
## Jars paid out. What doesn't fit on dry tiles goes into the wallet. Returns how many rubies the
## buildings left.
func purge_land(at: Vector2i) -> int:
	var plot := plot_of(at)
	_save_board()
	var there := land_contents(plot)
	var items := SaveManager.get_merge_items()
	var piers := SaveManager.get_piers()
	var gone := saved_items_on(plot)
	_show_vanishing(gone, plot, at, true)
	var tips := _tips_at(gone)
	var wallet := _rubies_at(gone)
	for cell in gone:
		var id := int(items[cell])
		if is_ruby(id):
			wallet += Economy.ruby_pay(tier_of(id))
		items.erase(cell)
	for cell in piers.keys():
		if plot_of(cell) == plot:
			piers.erase(cell)
	# The land is empty now, so rubies can go anywhere that's dry.
	var spots: Array[Vector2i] = []
	if land_of(plot) != Land.WATER:
		spots = plot_cells(plot)
	spots.shuffle()
	spots.resize(mini(spots.size(), int(there["rubies"])))
	for cell in spots:
		items[cell] = RUBY
	wallet += (int(there["rubies"]) - spots.size()) * Economy.ruby_pay(0)
	SaveManager.set_piers(piers, false)
	SaveManager.set_merge_items(items)
	SaveManager.add_cash(tips)
	SaveManager.add_rubies(wallet)
	if int(there["forests"]) > 0:
		DailyMissions.add(DailyMissions.CLEAR_FOREST, int(there["forests"]))
		SaveManager.add_xp(Levels.FOREST_XP * int(there["forests"]))
		SaveManager.add_forests_burnt(int(there["forests"]))
		PlayGamesManager.sync_achievements()
	for i in range(spots.size()):
		_rain_ruby(_items[spots[i]], 1.0 + 0.8 * float(i + 1) / float(spots.size()))
	return int(there["rubies"])


func _tips_at(cells: Array[Vector2i]) -> int:
	return cells.reduce(func(sum: int, cell: Vector2i) -> int: return sum + tips_in(cell), 0)


## Pictures of things that are about to go: beamed up, or burnt to the ground.
func _show_vanishing(cells: Array[Vector2i], plot: Vector2i, from: Vector2i, destroyed: bool) -> void:
	var sprites: Array[Sprite2D] = []
	for cell in cells:
		sprites.append(_items[cell])
	for cell in _piers.keys():
		if plot_of(cell) == plot:
			sprites.append(_piers[cell])
	for item in sprites:
		var ghost := Sprite2D.new()
		ghost.centered = false
		ghost.texture = item.texture
		ghost.offset = item.offset
		ghost.position = item.position
		item.get_parent().add_child(ghost)
		var tw := ghost.create_tween()
		tw.tween_interval(MergeSpell.delay_of(local_to_cell(item.position), from))
		tw.tween_callback(func() -> void: item_vanished.emit(get_global_transform_with_canvas() * (ghost.position - Vector2(0.0, 14.0)), destroyed))
		if destroyed:
			tw.tween_property(ghost, "modulate", Color(2.4, 0.8, 0.35), 0.15)
			tw.tween_property(ghost, "modulate", Color(0.22, 0.04, 0.09), 0.4)
			tw.parallel().tween_property(ghost, "scale", Vector2(0.95, 0.45), 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			tw.tween_property(ghost, "modulate:a", 0.0, 0.25)
		else:
			tw.tween_property(ghost, "modulate", Color(1.4, 2.2, 2.6), 0.12)
			tw.tween_property(ghost, "scale", Vector2(0.05, 1.7), 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			tw.parallel().tween_property(ghost, "modulate:a", 0.0, 0.25)
		tw.tween_callback(ghost.queue_free)
	var spell := MergeSpell.new()
	spell.setup(self, plot_cells(plot), from, destroyed)


## A ruby on its tile already, that only now falls into sight.
func _rain_ruby(ruby: Sprite2D, delay: float) -> void:
	ruby.visible = false
	var rest := ruby.offset
	var fall := func(t: float) -> void:
		ruby.offset = (rest - Vector2(0.0, 60.0 * (1.0 - t))).round() if t < 1.0 else -item_anchor(ruby.texture)
	var tw := ruby.create_tween()
	tw.tween_interval(delay)
	tw.tween_callback(ruby.show)
	tw.tween_method(fall, 0.0, 1.0, 0.45).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func() -> void: ruby_dropped.emit(get_global_transform_with_canvas() * ruby.position, true))


## The look a tile shows right now: a potion's spreads out from where it landed, and one still being
## dragged shows what it would do.
func _shown_land(cell: Vector2i, preview_plot: Vector2i) -> int:
	var plot := plot_of(cell)
	if plot == preview_plot:
		return potion_land(int(_ext_drag.get_meta("level")))
	if not _pour.is_empty() and _pour["plot"] == plot and Vector2(cell - (_pour["at"] as Vector2i)).length() > float(_pour["t"]) * POUR_SPEED:
		return int(_pour["from"])
	return land_of(plot)


## The plot that shows what the dragged potion would do to it, or NO_CELL.
func _preview_plot() -> Vector2i:
	if _ext_drag == null or not is_potion(int(_ext_drag.get_meta("level"))):
		return NO_CELL
	var plot := plot_of(_ext_cell)
	return plot if pour_problem(int(_ext_drag.get_meta("level")), plot).is_empty() else NO_CELL


func _animate_land(delta: float) -> void:
	if not _pour.is_empty():
		_pour["t"] = float(_pour["t"]) + delta
		if float(_pour["t"]) * POUR_SPEED > GRID_SIZE * 1.5:
			_pour = {}
		_redraw()
	var step := int(_time / WATER_STEP_TIME) % WATER_STEPS
	if step != _water_step:
		_water_step = step
		_land.show_wave(step)


## What a plot's tiles are drawn from: its look, the one a potion is spreading over, how far that has got, and
## (for the foam on water) the same of the plots around it.
func shown_looks(plot: Vector2i) -> Array:
	var preview_plot := _preview_plot()
	var out := []
	for p in [plot] + PLOT_DIRS.map(func(d: Vector2i) -> Vector2i: return plot + d):
		var pours: bool = p != preview_plot and not _pour.is_empty() and _pour["plot"] == p
		var look := potion_land(int(_ext_drag.get_meta("level"))) if p == preview_plot else land_of(p)
		out.append_array([look, int(_pour["from"]) if pours else look, float(_pour["t"]) if pours else 0.0])
		if p == plot and not out.has(Land.WATER):
			break
	return out


## Draws a tile of the land on `node`, with the water at this step of its waves.
func draw_tile(node: Node2D, c: Vector2i, step: int) -> void:
	var preview_plot := _preview_plot()
	var look := _shown_land(c, preview_plot)
	var at := cell_to_local(c) - TILE_ANCHOR
	var odd := posmod(c.x + c.y, 2)
	if look == Land.SPRING:
		node.draw_texture_rect_region(MergeLand.grass(), Rect2(at, TILE_SIZE), Rect2(Vector2(odd * TILE_SIZE.x, 0.0), TILE_SIZE))
		return
	var sheet: Texture2D = LAND_SHEETS[look]
	var frame := odd
	if look == Land.WATER:
		frame = odd * WATER_STEPS + step
	elif sheet.get_width() > TILE_SIZE.x * 2.0 and posmod(hash(c), LAND_DETAIL_EVERY) == 0:
		frame += 2
	node.draw_texture_rect_region(sheet, Rect2(at, TILE_SIZE), Rect2(Vector2(frame * TILE_SIZE.x, 0.0), TILE_SIZE))
	if look != Land.WATER:
		return
	# Foam where the water meets dry land.
	var sides: Array[Vector2i] = [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]
	for i in range(sides.size()):
		var n := c + sides[i]
		if _cell_set.has(n) and _shown_land(n, preview_plot) != Land.WATER:
			node.draw_texture_rect_region(WATER_FOAM, Rect2(at, TILE_SIZE), Rect2(Vector2(i * TILE_SIZE.x, 0.0), TILE_SIZE))


## Outlines the plot under the dragged potion: white if it can be poured there, red if not.
func _draw_pour_target(plot: Vector2i, ok: bool) -> void:
	var col := Color(1.0, 1.0, 1.0, 0.95) if ok else Color(1.0, 0.3, 0.3, 0.95)
	var pts := _plot_corners(plot)
	if not ok:
		_marks.draw_colored_polygon(pts, Color(1.0, 0.35, 0.35, 0.3))
	pts.append(pts[0])
	_marks.draw_polyline(pts, col, 1.5)


## The four corners of a plot: back, right, front, left.
func _plot_corners(plot: Vector2i) -> PackedVector2Array:
	var o := plot * GRID_SIZE
	var last := GRID_SIZE - 1
	return PackedVector2Array([
		cell_to_local(o) + Vector2(0.0, -TILE_HALF.y),
		cell_to_local(o + Vector2i(last, 0)) + Vector2(TILE_HALF.x, 0.0),
		cell_to_local(o + Vector2i(last, last)) + Vector2(0.0, TILE_HALF.y),
		cell_to_local(o + Vector2i(0, last)) + Vector2(-TILE_HALF.x, 0.0),
	])


func _draw_plot_for_sale(plot: Vector2i, pulse: float) -> void:
	var pts := _plot_corners(plot)
	draw_colored_polygon(pts, Color(1.0, 1.0, 1.0, 0.18 + 0.1 * pulse))
	# Dashed border so it reads as "not yours yet".
	for i in range(4):
		var a := pts[i]
		var b := pts[(i + 1) % 4]
		var steps := 16
		for k in range(0, steps, 2):
			draw_line(a.lerp(b, float(k) / steps), a.lerp(b, float(k + 1) / steps), Color(1.0, 1.0, 1.0, 0.85), 1.0)


# --- Night -------------------------------------------------------------------------------------

## How dark the island looks. Simplify Mode keeps its plain colours, which tell its items apart.
func _darkness() -> float:
	return 0.0 if _simplify_mode else night


## The whole board gets the colour of moonlight. The ground is left as it is, because MergeNight darkens
## it, with its light and shadows.
func _apply_night() -> void:
	if _night == null or _night.get_halo_layer() == null:
		return
	_moon_tint = Color.WHITE.lerp(MergeNight.MOONLIGHT, _darkness())
	_apply_tint()
	self_modulate = untinted(1.0)
	_land.modulate = self_modulate
	_marks.modulate = self_modulate
	_pier_layer.modulate = self_modulate
	_ground_layer.modulate = self_modulate
	_night.amount = _darkness()
	_light_grand_parts()


## The weather's light goes over everything on the board, on top of the moonlight. Simplify Mode keeps its
## plain colours here too.
func _apply_tint() -> void:
	modulate = _moon_tint * (Color.WHITE if _simplify_mode else weather_light)
	if _night != null:
		_night.tint_changed()


func _update_night(delta: float) -> void:
	_night.update(delta)
	_light_grand_parts()


## An open grand building's band and front are parts of their own, as bright as the building. (Its
## visitors are lit like any other cat.)
func _light_grand_parts() -> void:
	var cats := {}
	for s in get_cat_sprites():
		cats[s] = true
	for item: Sprite2D in grand_items():
		var lit := _night.band_light(item)
		for part in item.get_children():
			if cats.has(part):
				continue
			if part.has_meta("light"):  # Flames are bright by themselves, surf is as dark as the sea.
				(part as CanvasItem).self_modulate = untinted({"fire": 1.0, "smoke": 0.4}.get(part.get_meta("light"), 0.0))
			elif not _night.dress_part(item, part):
				(part as CanvasItem).self_modulate = lit
				for prop in part.get_children():  # What a cat of its own holds.
					(prop as CanvasItem).self_modulate = lit


## A colour that takes `share` (0 to 1) of the moonlight off again. The light of the weather stays.
func untinted(share: float) -> Color:
	return Color.WHITE.lerp(Color(1.0 / _moon_tint.r, 1.0 / _moon_tint.g, 1.0 / _moon_tint.b), share)


func moon_tint() -> Color:
	return _moon_tint


## Puts a layer on the ground: over the tiles and paths and their night, under the items.
func add_ground_layer(layer: Node2D) -> void:
	add_child(layer)
	move_child(layer, _night.get_index() + 1)


## Everything that stands on the island (not the paths, which are part of the ground): [sprite, cell].
## An item being dragged counts where it would land.
func placed_items() -> Array:
	var out := []
	for cell in _items.keys():
		var item: Sprite2D = _items[cell]
		var id := int(item.get_meta("level"))
		if GROUND_ITEMS.has(id):
			continue
		var at: Vector2i = cell
		if item == _drag_item and _fits(_hover_cell, id, [_drag_from]):
			at = _hover_cell
		out.append([item, at])
	return out


func dragged_item() -> Sprite2D:
	return _drag_item


func get_cells() -> Array[Vector2i]:
	return _cells


func land_version() -> int:
	return _land_version


func get_cat_sprites() -> Array[Sprite2D]:
	return _customers.get_cat_sprites()


# --- Drawing -----------------------------------------------------------------------------------

## Draws again what changes with a drag, a potion or the land. (The land itself only where it looks different.)
func _redraw() -> void:
	queue_redraw()
	_marks.queue_redraw()
	_land.refresh()


func _draw() -> void:
	# Soft shadow under the island so it floats above the sky.
	var rect := get_island_rect()
	draw_set_transform(Vector2(rect.get_center().x, rect.end.y + 14.0), 0.0, Vector2(1.0, 0.22))
	draw_circle(Vector2.ZERO, rect.size.x * 0.34, Color(0.18, 0.3, 0.45, 0.12))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	if _expand_mode:
		var sale_pulse := 0.5 + 0.5 * sin(_time * 4.0)
		for plot in candidate_plots():
			_draw_plot_for_sale(plot, sale_pulse)


## Tiles that light up while something is dragged or looked at.
func _draw_marks() -> void:
	var preview_plot := _preview_plot()
	# A support item's area: while it's dragged (where it would land), or for a moment after a tap.
	if _drag_item != null and is_support(int(_drag_item.get_meta("level"))):
		var sid := int(_drag_item.get_meta("level"))
		var at := _hover_cell if _fits(_hover_cell, sid, [_drag_from]) else _drag_from
		_draw_support_area(at, sid, 1.0, [_drag_from])
	elif _area_time > 0.0 and _items.has(_area_anchor):
		_draw_support_area(_area_anchor, int(_items[_area_anchor].get_meta("level")), clampf(_area_time / 0.5, 0.0, 1.0))

	if _ext_drag != null and is_potion(int(_ext_drag.get_meta("level"))):
		if _cell_set.has(_ext_cell):
			_draw_pour_target(plot_of(_ext_cell), preview_plot != NO_CELL)
	elif _ext_drag != null and is_land_spell(int(_ext_drag.get_meta("level"))):
		if _cell_set.has(_ext_cell):
			_draw_pour_target(plot_of(_ext_cell), spell_problem(int(_ext_drag.get_meta("level")), plot_of(_ext_cell)).is_empty())
	elif _doomed_plot != NO_CELL:
		_draw_pour_target(_doomed_plot, false)
	elif _ext_drag != null and not is_sky_potion(int(_ext_drag.get_meta("level"))):
		var eid := int(_ext_drag.get_meta("level"))
		var ok := _fits(_ext_cell, eid, [])
		var epulse := 0.5 + 0.5 * sin(_time * 8.0)
		for c in footprint(_ext_cell, eid):
			if has_cell(c):
				_draw_diamond(cell_to_local(c), Color(1.0, 1.0, 1.0, 0.3 + 0.15 * epulse) if ok else Color(1.0, 0.35, 0.35, 0.35))
		if ok and is_support(eid):
			_draw_support_area(_ext_cell, eid, 1.0)
	if _drag_item == null:
		return
	# Gold light on every tile holding a box the dragged one can merge with.
	var pulse := 0.5 + 0.5 * sin(_time * 8.0)
	for cell in _matching_cells():
		var hovered: bool = cell == _hover_target
		var n := item_size(int(_items[cell].get_meta("level")))
		_draw_match_light(footprint_center(cell, int(_items[cell].get_meta("level"))), pulse, hovered, float(n))
	var drag_id := int(_drag_item.get_meta("level"))
	var target: Sprite2D = _items.get(_hover_target)
	if (target == null or target == _drag_item) and _fits(_hover_cell, drag_id, [_drag_from]):
		for c in footprint(_hover_cell, drag_id):
			_draw_diamond(cell_to_local(c), Color(1.0, 1.0, 1.0, 0.3 + 0.15 * pulse))


## Tints the tiles a support item at `at` reaches, and lights up the shops it helps.
func _draw_support_area(at: Vector2i, sid: int, alpha: float, ignore: Array = []) -> void:
	var r := int(Economy.SUPPORT_RADIUS.get(sid, 0))
	var col: Color = SUPPORT_COLORS.get(sid, Color.WHITE)
	var pulse := 0.5 + 0.5 * sin(_time * 5.0)
	for y in range(at.y - r, at.y + r + 1):
		for x in range(at.x - r, at.x + r + 1):
			var c := Vector2i(x, y)
			if _cell_set.has(c):
				_draw_diamond(cell_to_local(c), Color(col, (0.38 + 0.12 * pulse) * alpha), 0.92)
	for a in _items.keys():
		if ignore.has(a):
			continue
		var id := int(_items[a].get_meta("level"))
		if support_helps(sid, id) and support_reaches(at, sid, a, id):
			_draw_match_light(footprint_center(a, id), pulse, false, float(item_size(id)))


## A glowing tile plus a soft light beam rising behind the box, with a few drifting sparkles.
func _draw_match_light(at: Vector2, pulse: float, hovered: bool, n: float = 1.0) -> void:
	var strength := (1.0 if hovered else 0.7) * (0.7 + 0.3 * pulse)
	# Outer halo, then the bright tile(s).
	_draw_diamond(at, Color(GLOW_COLOR, 0.3 * strength), 1.6 * n)
	_draw_diamond(at, Color(GLOW_COLOR, 0.35 * strength), 1.25 * n)
	_draw_diamond(at, Color(GLOW_COLOR, 0.65 * strength), n)
	_draw_diamond(at, Color(1.0, 1.0, 0.85, 0.5 * strength), 0.55 * n)
	if _simplify_mode:
		return
	# Beam: fades out as it rises.
	var h := BEAM_HEIGHT * (1.25 if hovered else 1.0) * (1.0 + 0.5 * (n - 1.0))
	var w := TILE_HALF.x * 0.8 * n
	var bottom := Color(1.0, 0.95, 0.6, 0.7 * strength)
	var top := Color(GLOW_COLOR, 0.0)
	_marks.draw_polygon(
		PackedVector2Array([at + Vector2(-w, 0.0), at + Vector2(w, 0.0), at + Vector2(w * 0.7, -h), at + Vector2(-w * 0.7, -h)]),
		PackedColorArray([bottom, bottom, top, top])
	)
	# Pixel sparkles drifting up the beam.
	for i in range(3):
		var phase := fposmod(_time * 0.9 + float(i) / 3.0 + at.x * 0.013, 1.0)
		var sx := floorf(at.x + (float(i) - 1.0) * 6.0)
		var sy := floorf(at.y - 4.0 - phase * h)
		_marks.draw_rect(Rect2(sx, sy, 1.0, 1.0), Color(1.0, 1.0, 0.9, (1.0 - phase) * strength))


func _draw_diamond(at: Vector2, col: Color, size: float = 1.0) -> void:
	var hx := TILE_HALF.x * size
	var hy := TILE_HALF.y * size
	var pts := PackedVector2Array([
		at + Vector2(0.0, -hy),
		at + Vector2(hx, 0.0),
		at + Vector2(0.0, hy),
		at + Vector2(-hx, 0.0),
	])
	_marks.draw_colored_polygon(pts, col)


# --- Input -------------------------------------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if _handle_view_input(event):
		get_viewport().set_input_as_handled()
		return
	if _pinching:
		# The first finger's emulated mouse events: ignore them while pinching.
		if event is InputEventMouse:
			get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		var p := (make_input_local(event) as InputEventMouse).position
		if event.pressed:
			_press_screen = (event as InputEventMouse).position
			_press_fixed = NO_CELL
			_press_cell = NO_CELL
			if not _expand_mode:
				var cell := _pick_cell(p)
				if _camera_only and (_items.has(cell) or _piers.has(cell)):
					_press_fixed = cell  # Stays where it is; a tap on it still counts.
				elif _items.has(cell):
					if is_fixed(int(_items[cell].get_meta("level"))):
						_press_fixed = cell
					else:
						_press_cell = cell
						_press_local = p
						_press_time = Time.get_ticks_msec()
				elif _piers.has(cell):
					_press_cell = cell
					_press_local = p
			if _press_cell == NO_CELL:
				# Pressed on empty space (or on something that can't move): look around instead.
				_panning = true
				_pan_last = (event as InputEventMouse).position
		else:
			var is_tap := (event as InputEventMouse).position.distance_to(_press_screen) <= TAP_SLOP
			if _drag_item != null:
				_drop(p, is_tap)
			elif is_tap and (_items.has(_press_cell) or _piers.has(_press_cell)):
				_tap_item(_press_cell)
			elif is_tap and (_items.has(_press_fixed) or _piers.has(_press_fixed)):
				_tap_item(_press_fixed)
			_press_fixed = NO_CELL
			_press_cell = NO_CELL
			_panning = false
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and _drag_item == null and (_items.has(_press_cell) or _piers.has(_press_cell)):
		# Only now, once the finger has really moved, does the item lift and follow it.
		if (event as InputEventMouse).position.distance_to(_press_screen) > TAP_SLOP and _is_grand_at(_press_cell) and Time.get_ticks_msec() - _press_time < GRAND_HOLD:
			_press_cell = NO_CELL
			_panning = true
			_pan_last = (event as InputEventMouse).position
		elif (event as InputEventMouse).position.distance_to(_press_screen) > TAP_SLOP:
			_try_pick(_press_local)
			_press_cell = NO_CELL
			if _drag_item != null:
				_unhandled_input(event)
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and _drag_item != null:
		var p := (make_input_local(event) as InputEventMouse).position
		_drag_item.position = p + _drag_offset
		var cell := _drop_anchor(p, int(_drag_item.get_meta("level")))
		var target: Vector2i = _occ.get(local_to_cell(p), NO_CELL)
		var over_box := is_over_box((event as InputEventMouse).position)
		if over_box:  # Nothing under the button lights up.
			cell = NO_CELL
			target = NO_CELL
		if over_box != _over_box:
			_over_box = over_box
			_drag_item.create_tween().tween_property(_drag_item, "scale", Vector2.ONE * (0.7 if over_box else 1.15), 0.1)
		if cell != _hover_cell or target != _hover_target:
			_hover_cell = cell
			_hover_target = target
			_face_water(_drag_item, cell, [_drag_from])
			_redraw()
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and _panning:
		var pos := (event as InputEventMouse).position
		pan_by(pos - _pan_last)
		_pan_last = pos
		get_viewport().set_input_as_handled()

## A tap on an item (pressed and let go without moving): a little squash, then the scene decides
## what it does (play popup, forest popup, cash for a box...). The item stays put.
func _tap_item(cell: Vector2i) -> void:
	var item: Sprite2D = _items[cell] if _items.has(cell) else _piers[cell]
	var id := int(item.get_meta("level"))
	item.scale = Vector2(1.08, 0.92)
	item.create_tween().tween_property(item, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	item_tapped.emit(id, get_global_transform_with_canvas() * (footprint_center(cell, id) - Vector2(0.0, 16.0)), cell)


func _try_pick(p: Vector2) -> void:
	var cell := _pick_cell(p)
	if not _items.has(cell) and not _piers.has(cell):
		return
	if _items.has(cell) and is_fixed(int(_items[cell].get_meta("level"))):
		_press_fixed = cell  # Can't be dragged; a tap on it still counts (see release).
		return
	_drag_item = _items[cell] if _items.has(cell) else _piers[cell]
	_drag_from = cell
	_hover_cell = cell
	_hover_target = cell
	# Keep the box's base under the finger, lifted a little so it isn't hidden by it.
	_drag_offset = Vector2(0.0, -4.0) if _simplify_mode else Vector2(0.0, 4.0)
	_drag_item.z_index = 10
	_drag_item.position = p + _drag_offset
	var tw := _drag_item.create_tween()
	tw.tween_property(_drag_item, "scale", Vector2(1.15, 1.15), 0.1)
	AudioManager.play_pop(1.1)
	_update_match_glow()
	_redraw()


## Picks the item under the pointer (its anchor): an item's body extends up from its tiles, so
## test items front-to-back against their sprite before falling back to the tile under the pointer.
func _pick_cell(p: Vector2) -> Vector2i:
	if _simplify_mode:
		var under_simple := local_to_cell(p)
		return _occ.get(under_simple, under_simple)
	var bubble := _bubble_at(p)
	if bubble != NO_CELL:
		return bubble
	var cells := _items.keys()
	var depth := func(a: Vector2i) -> int:
		var d := item_dims(int(_items[a].get_meta("level")))
		return a.x + a.y + d.x + d.y - 2
	cells.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return depth.call(a) > depth.call(b))
	for c in cells:
		var item: Sprite2D = _items[c]
		var lp := p - item.position + item_anchor(item.texture)
		if Rect2(Vector2.ZERO, item.texture.get_size()).has_point(lp):
			if not _tex_images.has(item.texture):
				_tex_images[item.texture] = item.texture.get_image()
			var img: Image = _tex_images[item.texture]
			if img == null or img.get_pixelv(Vector2i(lp)).a > 0.5:
				return c
	var under := local_to_cell(p)
	return _occ.get(under, under)


## Consumes the item at `cell`: removes it from the board and save, and poofs its sprite away.
func consume_item(cell: Vector2i) -> bool:
	if not _items.has(cell):
		return false
	var spr: Sprite2D = _items[cell]
	_items.erase(cell)
	_by_level = {}
	_rebuild_occ()
	_save_board()
	var tw := spr.create_tween()
	tw.tween_property(spr, "scale", Vector2(1.28, 1.28), 0.08).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(spr, "modulate:a", 0.0, 0.16).set_delay(0.05)
	tw.tween_property(spr, "scale", Vector2.ZERO, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tw.tween_callback(spr.queue_free)
	return true


## Anchor an item of this id would take if dropped with the pointer at p (footprint centred on it).
func _drop_anchor(p: Vector2, item_id: int) -> Vector2i:
	return local_to_cell(p - footprint_offset(item_id))


func _drop(p: Vector2, is_tap: bool = false) -> void:
	var item := _drag_item
	var from := _drag_from
	var id := int(item.get_meta("level"))
	var into_box := not is_tap and is_over_box(get_global_transform_with_canvas() * p)
	var to := _drop_anchor(p, id)
	var target_at: Vector2i = _occ.get(local_to_cell(p), NO_CELL)
	if is_tap:
		to = from
		target_at = from
	_clear_match_glow()
	_drag_item = null
	_hover_cell = Vector2i(-1, -1)
	_hover_target = NO_CELL
	item.z_index = 0
	_over_box = false

	var before := _island_now()
	var moved := {}  # Where things were: cell now -> cell before.
	if into_box:
		_put_in_box(from, id)
		before["rubies"] = SaveManager.get_rubies()  # What was in a mine is paid, and stays paid.
		_offer_undo(before, moved, id)
		return
	if id == PIER:
		if not is_tap and to != from and _fits(to, id, []):
			_piers.erase(from)
			_piers[to] = item
			moved[to] = from
			AudioManager.play_drop()
		else:
			to = from
		_settle(item, to)
		_save_piers()
		if not moved.is_empty():
			_offer_undo(before, moved)
		_redraw()
		return
	var merges := false
	if is_tap:
		_settle(item, from)
		item_tapped.emit(id, get_global_transform_with_canvas() * (footprint_center(from, id) - Vector2(0.0, 16.0)), from)
	elif target_at != NO_CELL and target_at != from:
		var target: Sprite2D = _items[target_at]
		if _can_merge(item, target):
			_merge(item, from, target, target_at)
			merges = true
		elif item_size(id) == 1 and item_size(int(target.get_meta("level"))) == 1:
			# Different one-tile items: swap places.
			_items[from] = target
			_items[target_at] = item
			_rebuild_occ()
			_settle(item, target_at)
			_settle(target, from)
			moved = {target_at: from, from: target_at}
			AudioManager.play_drop()
		else:
			_settle(item, from)
			if int(target.get_meta("level")) == id and not is_max_tier(id):
				merge_blocked.emit(get_global_transform_with_canvas() * footprint_center(target_at, id), item_size(next_tier(id)))
	elif to != from and _fits(to, id, [from]):
		_items.erase(from)
		_items[to] = item
		_rebuild_occ()
		_settle(item, to)
		moved[to] = from
		AudioManager.play_drop()
	else:
		_settle(item, from)
	_save_board()
	if merges or not moved.is_empty():
		_offer_undo(before, moved)
	_redraw()


# --- Undo --------------------------------------------------------------------------------------
# The last merge, move, swap or put-away can be undone for a few seconds, as long as nothing else on the
# island changed since. What went on in the meantime stays: coins in Tip Jars, work on grand buildings.

## The island as saved, with what a change on it may also bring in.
func _island_now() -> Dictionary:
	return {
		"items": SaveManager.get_merge_items(), "piers": SaveManager.get_piers(), "looks": SaveManager.get_bush_looks(),
		"grand": SaveManager.get_grand(), "mines": SaveManager.get_mines(), "missions": SaveManager.get_daily_missions(), "rubies": SaveManager.get_rubies(),
		"xp": SaveManager.get_xp(),
	}


## Everything that has to stay as it is for an undo to make sense.
static func _undo_mark() -> Array:
	return [SaveManager.get_merge_items(), SaveManager.get_piers(), SaveManager.get_box(), SaveManager.get_merge_plots(), SaveManager.get_land_looks()]


## `moved` maps the cells of things that moved to where they were. It's empty for a merge, and for
## something put in the cardboard box (`boxed_id`).
func _offer_undo(before: Dictionary, moved: Dictionary, boxed_id: int = -1) -> void:
	forget_undo()
	if SaveManager.get_rubies() != before["rubies"]:
		return  # The merge's ruby went into the wallet.
	_undo = before
	_undo["moved"] = moved
	_undo["boxed"] = boxed_id
	_undo["kept"] = {}
	if boxed_id >= 0 and is_grand(boxed_id):
		for cell in before["grand"].keys():
			if not SaveManager.get_merge_items().has(cell):
				# (_put_in_box wrote down how far it was; `before` may be a little older.)
				var in_box := SaveManager.get_boxed_grand(boxed_id, before["grand"][cell])
				_undo["kept"] = in_box
				_undo["grand"][cell] = {"phase": in_box["phase"], "work": in_box["work"], "hired": before["grand"][cell]["hired"]}
	_undo["counted"] = DailyMissions.counted_between(DailyMissions.MERGE_ITEMS, before["missions"], SaveManager.get_daily_missions())
	_undo["xp"] = SaveManager.get_xp() - int(before["xp"])
	_undo["mark"] = _undo_mark()
	_undo["left"] = Economy.UNDO_TIME
	undo_changed.emit(true)


## Whether the player is holding something, from the island or from the stash.
func is_dragging() -> bool:
	return _drag_item != null or _ext_drag != null


func can_undo() -> bool:
	return not _undo.is_empty() and not is_dragging() and _undo["mark"] == _undo_mark() and DailyMissions.can_take_back(_undo["counted"])


func forget_undo() -> void:
	if not _undo.is_empty():
		_undo = {}
		undo_changed.emit(false)


func _update_undo(delta: float) -> void:
	if _undo.is_empty():
		return
	_undo["left"] = float(_undo["left"]) - delta
	if float(_undo["left"]) <= 0.0 or (not is_dragging() and not can_undo()):
		forget_undo()


## Reverses the last change. A merge also gives back the ruby it dropped and what it counted for missions.
func undo() -> bool:
	if not can_undo():
		forget_undo()
		return false
	var u := _undo
	forget_undo()
	var moved: Dictionary = u["moved"]
	if not moved.is_empty():
		var sprites := {}
		var is_pier: bool = SaveManager.get_piers() != u["piers"]
		var from := _piers if is_pier else _items
		for cell in moved.keys():
			sprites[moved[cell]] = from[cell]
			from.erase(cell)
		for cell in sprites.keys():
			from[cell] = sprites[cell]
			_settle(sprites[cell], cell)
		if is_pier:
			_save_piers()
		else:
			_rebuild_occ()
			_save_board()
	else:
		# Coins and building work as they are now, and as they were for what comes back.
		var tips := {}
		var grand := {}
		var mines := {}
		for cell in u["items"].keys():
			var here := _items.has(cell) and int(_items[cell].get_meta("level")) == int(u["items"][cell])
			if here and tips_in(cell) > 0:
				tips[cell] = tips_in(cell)
			if is_grand(int(u["items"][cell])):
				grand[cell] = MergeGrand.state_of(_items[cell]) if here else u["grand"].get(cell, MergeGrand.new_state())
			if is_mine(int(u["items"][cell])):
				# One that comes out of the box has paid its rubies already.
				var ore := int(u["mines"].get(cell, 0))
				mines[cell] = int(_ore_at(cell)) if here else ore % int(RubyMine.ROUND) if int(u["boxed"]) >= 0 else ore
		if int(u["boxed"]) >= 0:
			SaveManager.take_back_from_box(int(u["boxed"]), u["kept"], u["items"], u["piers"], u["looks"], tips, grand, mines)
		else:
			SaveManager.set_merge_items(u["items"], true, u["looks"], tips, grand, mines)
			DailyMissions.take_back(u["counted"])
			SaveManager.take_back_xp(int(u["xp"]))
	AudioManager.play_drop()
	_redraw()
	return true


func is_over_box(screen_pos: Vector2) -> bool:
	return box_zone.is_valid() and bool(box_zone.call(screen_pos))


## Puts the item at `cell` away in the cardboard box. A grand building keeps how far it is, and the coins
## in a Tip Jar or rubies in a mine are paid out.
func _put_in_box(cell: Vector2i, id: int) -> void:
	_save_board()  # How far a grand building is isn't written all the time.
	var items := SaveManager.get_merge_items()
	var piers := SaveManager.get_piers()
	var grand: Array[Dictionary] = []
	var tips := 0
	var rubies := 0
	if id == PIER:
		piers.erase(cell)
	else:
		if is_grand(id):
			grand.append(_kept_state(id, cell))
		tips = tips_in(cell)
		rubies = rubies_in(cell)
		items.erase(cell)
	SaveManager.move_to_box([id] as Array[int], grand, items, piers)
	SaveManager.add_cash(tips)
	_pay_rubies(rubies, footprint_center(cell, id))
	boxed.emit(id)


func _pay_rubies(amount: int, at: Vector2) -> void:
	if amount > 0:
		SaveManager.add_rubies(amount)
		mine_emptied.emit(amount, get_global_transform_with_canvas() * at)


## How far the saved grand building at `cell` is, to keep while it's off the island.
static func _kept_state(id: int, cell: Vector2i) -> Dictionary:
	var st: Dictionary = SaveManager.get_grand().get(cell, MergeGrand.new_state())
	return {"id": id, "phase": st["phase"], "work": st["work"]}


func _can_merge(a: Sprite2D, b: Sprite2D) -> bool:
	var la := int(a.get_meta("level"))
	if la != int(b.get_meta("level")) or is_max_tier(la):
		return false
	# A merge that grows the item needs free space around the target.
	return _merge_anchor(_anchor_of(a), _anchor_of(b), next_tier(la)) != NO_CELL


func _anchor_of(item: Sprite2D) -> Vector2i:
	var key := item.get_instance_id()
	var known: Vector2i = _anchors.get(key, NO_CELL)
	if known != NO_CELL and is_same(_items.get(known), item):
		return known
	for at: Vector2i in _items:
		_anchors[(_items[at] as Sprite2D).get_instance_id()] = at
	known = _anchors.get(key, NO_CELL)
	return known if known != NO_CELL and is_same(_items.get(known), item) else NO_CELL


## Where the merged item goes: the target's anchor if it's the same size, otherwise the first
## placement that covers the target's tile and fits (the two merging items' tiles count as free).
func _merge_anchor(from: Vector2i, to: Vector2i, new_id: int) -> Vector2i:
	var old_d := item_dims(int(_items[to].get_meta("level"))) if _items.has(to) else Vector2i.ONE
	var d := item_dims(new_id)
	if d == old_d:
		return to
	for dy in range(d.y):
		for dx in range(d.x):
			var a := to - Vector2i(dx, dy)
			if _fits(a, new_id, [from, to]):
				return a
	return NO_CELL


func _merge(item: Sprite2D, from: Vector2i, target: Sprite2D, to: Vector2i) -> void:
	var new_level := next_tier(int(item.get_meta("level")))
	var at := _merge_anchor(from, to, new_level)
	if at == NO_CELL:
		at = to
	var ore := _ore_at(from) + _ore_at(to)
	_items.erase(from)
	_items.erase(to)
	_by_level = {}
	item.queue_free()
	target.queue_free()
	_rebuild_occ()
	# A merged bush keeps the look of the one it was dropped on.
	var merged_item := _make_item(new_level, at, int(target.get_meta("look", -1)))
	if is_mine(new_level):
		# The rubies in both come along. What the new one has no room for is paid out.
		var room := RubyMine.capacity(new_level) * RubyMine.ROUND
		_set_ore(at, minf(ore, room))
		_pay_rubies(floori(maxf(ore - room, 0.0) / RubyMine.ROUND), footprint_center(at, new_level))
	merged_item.scale = Vector2(1.4, 0.7)
	var tw := merged_item.create_tween()
	tw.tween_property(merged_item, "scale", Vector2(0.85, 1.2), 0.08)
	tw.tween_property(merged_item, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	AudioManager.play_merge(tier_of(new_level))
	var lift := 12.0 * float(item_size(new_level))
	merged.emit(new_level, get_global_transform_with_canvas() * (footprint_center(at, new_level) - Vector2(0.0, lift)))
	if is_building(new_level):
		SaveManager.advance_achievement(Achievements.ARCHITECT, 1, false)  # Saved with the board.
		drop_ruby(at)
		if is_max_tier(new_level):
			for i in range(roundi(Certificates.bonus(Certificates.Perk.TOP_RUBY))):
				drop_ruby(at)


# --- Rubies ------------------------------------------------------------------------------------

## Throws a ruby from the building at `anchor` onto the nearest free tile, in front of it if there is
## one. Without a free tile it goes straight into the wallet. Returns its tile, or NO_CELL.
func drop_ruby(anchor: Vector2i) -> Vector2i:
	return throw_ruby(footprint_center(anchor, int(_items[anchor].get_meta("level"))), 12.0)


## The same from any point (board-local), `height` pixels above the ground, and not onto the tiles in `skip`.
func throw_ruby(from: Vector2, height: float, skip: Array = []) -> Vector2i:
	var best := NO_CELL
	var least := INF
	for c in get_empty_cells():
		if skip.has(c):
			continue
		var way := cell_to_local(c) - from
		# In tiles; those behind the building count as further away, because it hides them.
		var far := Vector2(way.x / TILE_HALF.x, way.y / TILE_HALF.y).length() + (4.0 if way.y < 0.0 else 0.0)
		if far < least:
			least = far
			best = c
	if best == NO_CELL:
		SaveManager.add_rubies(Economy.ruby_pay(0))
		ruby_dropped.emit(get_global_transform_with_canvas() * from, false)
		return NO_CELL
	var ruby := _make_item(RUBY, best)
	_save_board()
	# It flies there in a bow. Only its picture moves: the item is on its tile already.
	var rest := ruby.offset
	var way := from - Vector2(0.0, height) - ruby.position
	var fly := func(t: float) -> void:
		ruby.offset = (rest + way * (1.0 - t) - Vector2(0.0, 26.0 * sin(PI * t))).round() if t < 1.0 else -item_anchor(ruby.texture)
	fly.call(0.0)
	ruby.create_tween().tween_method(fly, 0.0, 1.0, 0.5)
	_redraw()
	ruby_dropped.emit(get_global_transform_with_canvas() * ruby.position, true)
	return best


## Rubies lying on the island.
func rubies_on_island() -> int:
	return _items.values().filter(func(item: Sprite2D) -> bool: return is_ruby(int(item.get_meta("level")))).size()


## A customer just paid at `anchor`. If that shop is as productive as it can be, a ruby may turn up
## next to it. None do while plenty of them lie around uncollected.
func maybe_drop_ruby(anchor: Vector2i) -> void:
	var chance := Economy.RUBY_DROP_CHANCE * (1.0 + Certificates.merged_bonus(Certificates.Perk.RUBY_CHANCE, int(_items[anchor].get_meta("level")))) if _items.has(anchor) else 0.0
	if randf() < chance and _customers.at_full_tilt(anchor) and rubies_on_island() < Economy.RUBY_DROP_LIMIT:
		drop_ruby(anchor)


func _settle(item: Sprite2D, cell: Vector2i) -> void:
	var tw := item.create_tween()
	tw.set_parallel(true)
	tw.tween_property(item, "position", footprint_center(cell, int(item.get_meta("level"))), 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(item, "scale", Vector2.ONE, 0.12)


# --- Dragging in from the stash --------------------------------------------------------------
# The scene's stash buttons keep the touch while it's dragged, so they forward it here in screen
# (canvas) coordinates.

func begin_stash_drag(item_id: int, screen_pos: Vector2) -> void:
	end_stash_drag()
	_ext_drag = Sprite2D.new()
	_ext_drag.centered = false
	_ext_drag.set_meta("level", item_id)
	if is_bush(item_id):
		_ext_drag.set_meta("look", randi() % BUSH_LOOKS)
	_apply_item_visual(_ext_drag, NO_CELL)
	_ext_drag.z_index = 10
	_ext_drag.scale = Vector2(1.15, 1.15)
	_ext_drag.modulate = Color(1, 1, 1, 0.9)
	_items_layer.add_child(_ext_drag)
	AudioManager.play_pop(1.1)
	move_stash_drag(screen_pos)


func move_stash_drag(screen_pos: Vector2) -> void:
	if _ext_drag == null:
		return
	var p := get_global_transform_with_canvas().affine_inverse() * screen_pos
	_ext_drag.position = p + (Vector2(0.0, -4.0) if _simplify_mode else Vector2(0.0, 4.0))
	_ext_cell = _drop_anchor(p, int(_ext_drag.get_meta("level")))
	_face_water(_ext_drag, _ext_cell, [])
	if is_land_spell(int(_ext_drag.get_meta("level"))):
		_mark_targets(int(_ext_drag.get_meta("level")), plot_of(_ext_cell))
	_redraw()


## Turns a Boat Shop being dragged to face the water where it would land.
func _face_water(item: Sprite2D, cell: Vector2i, ignore: Array) -> void:
	if int(item.get_meta("level")) == BOAT_SHOP and not _simplify_mode and _fits(cell, BOAT_SHOP, ignore):
		_apply_item_visual(item, cell)


## Why the stash item being dragged doesn't fit where it is now, as a translation key.
func stash_drag_problem() -> String:
	if _ext_drag != null and _cell_set.has(_ext_cell):
		var id := int(_ext_drag.get_meta("level"))
		if not ground_suits(_ext_cell, id, is_water):
			return ground_hint(id)
	return "merge.no_room_here"


## Whether an item can't stand on dry ground alone.
static func needs_water(item_id: int) -> bool:
	return item_id == PIER or item_id == BOAT_SHOP or item_id == SUMMER_ISLAND or GameShops.is_on_water(item_id)


## What ground an item needs, as a translation key.
static func ground_hint(item_id: int) -> String:
	match item_id:
		PIER:
			return "land.pier_hint"
		BOAT_SHOP:
			return "land.boat_hint"
		SUMMER_ISLAND:
			return "land.island_hint"
		FISHING_DOCK, FISHING_DOCK + 1, FISHING_DOCK + 2:
			return "land.dock_hint"
	return "land.no_building"


## Whether the stash item being dragged would fit where it is now.
func stash_drag_fits() -> bool:
	return _ext_drag != null and _fits(_ext_cell, int(_ext_drag.get_meta("level")), [])


## Drops the stash item: puts it on the island where it is if it fits. Returns the anchor it was
## placed at, or NO_CELL (then it stays in the stash).
func drop_stash_drag(screen_pos: Vector2) -> Vector2i:
	if _ext_drag == null or is_potion(int(_ext_drag.get_meta("level"))) or is_sky_potion(int(_ext_drag.get_meta("level"))) or is_land_spell(int(_ext_drag.get_meta("level"))):
		return NO_CELL
	move_stash_drag(screen_pos)
	var id := int(_ext_drag.get_meta("level"))
	var look := int(_ext_drag.get_meta("look", 0))
	var at := _ext_cell if _fits(_ext_cell, id, []) else NO_CELL
	end_stash_drag()
	if at != NO_CELL and id == PIER:
		var piers := SaveManager.get_piers()
		piers[at] = 1
		SaveManager.set_piers(piers)
	elif at != NO_CELL:
		var items := SaveManager.get_merge_items()
		items[at] = id
		var looks := SaveManager.get_bush_looks()
		if is_bush(id):
			looks[at] = look
		SaveManager.set_merge_items(items, true, looks, null, _grand_with(at, id))
	return at


func end_stash_drag() -> void:
	if _ext_drag != null:
		if is_land_spell(int(_ext_drag.get_meta("level"))):
			_mark_targets(int(_ext_drag.get_meta("level")), NO_CELL)
		_ext_drag.queue_free()
	_ext_drag = null
	_ext_cell = NO_CELL
	_redraw()


func _cancel_drag() -> void:
	if _drag_item != null:
		_clear_match_glow()
		_drag_item.z_index = 0
		_settle(_drag_item, _drag_from)
	_drag_item = null
	_over_box = false
	_hover_cell = Vector2i(-1, -1)
	_hover_target = NO_CELL
