class_name Economy
extends RefCounted

## Cash rules: what a mini-game run pays out and what Merge Mode boxes cost in the Store.
## (Google Play leaderboards still receive the plain score, nothing here changes that.)

## Every finished run pays at least this much, so short runs still feel rewarded.
const RUN_BASE_CASH := 10
## Plus one cash for every this many points scored.
const POINTS_PER_CASH := 5
## Games with much higher scores than the others: this many of their points count as one.
const BIG_POINTS := {27: 28}  # Purrfect Pour.
## Runs and daily missions pay more on an island that earns more: this much extra, as a share, for every
## cash a minute of its best income so far (see SaveManager.get_best_income), up to REWARD_SCALE_MOST times.
const REWARD_PER_INCOME := 1.0 / 150.0
const REWARD_SCALE_MOST := 10.0

## Store price of each Merge Mode box level (index = level). A bought level-2 box costs a bit
## more than two level-1 boxes, so merging stays the cheaper way up.
const BOX_PRICES: Array[int] = [25, 60, 150]
## Cash earned when tapping (consuming) a Merge Mode box (index = level). Merging two boxes
## pays more than consuming them separately, while staying below the Store buy cost.
const BOX_TAP_PAY: Array[int] = [15, 35, 90]
## Store price of the Juice Table (first Juice Stand tier, item id MergeBoard.JUICE_STAND).
## Merge two into a cart, two carts into the full stand.
const JUICE_TABLE_PRICE := 100

## Cash a customer pays after drinking at each Juice Stand tier (table ... store).
## A merged stand earns a little more than the two that went into it, seats included (measured with the
## stand on its own and plenty of cats). Fractions add up from one customer to the next.
const CUSTOMER_PAY: Array[float] = [1.0, 2.25, 4.75, 5.5, 12.0, 13.5]

## How many customers each bush level sends, counted in level-1 bushes. Two merged bushes send a bit
## more than they did apart, and free a tile.
const BUSH_CUSTOMERS: Array[float] = [1.0, 2.2, 5.0]
## Customers on the island at once: CUSTOMERS_AT_START on the land the player starts with, and
## CUSTOMERS_PER_LAND more for every other land, up to CUSTOMERS_MOST. If an island stutters on cheaper
## phones, CUSTOMERS_MOST is the number to lower.
const CUSTOMERS_AT_START := 16
const CUSTOMERS_PER_LAND := 3
const CUSTOMERS_MOST := 32
## Seconds between two customers at the very least, on the starting land. A higher limit makes it
## shorter, by a bit more than the limit grows, or a big island would never fill up.
const CUSTOMER_GAP := 1.5

## Forests (Merge Mode obstacles): the cash price to clear one, and the Slash score that clears
## one for free plus a bonus. Both grow with every forest already cleared.
const FOREST_BASE_PRICE := 60
const FOREST_PRICE_STEP := 20
## The challenge is one of these mini-games (GameMode.Mode), picked at random per forest. Each has
## its own target: [base, + this per forest cleared, at most] (the games score on different scales).
const FOREST_CHALLENGE_MODES: Array[int] = [0, 1, 2, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 21, 20, 22, 23, 24, 25, 26, 27, 28]  # Fruit Drop, Frenzy, Slash, Skewer Sizzle, Juice Jumble, Fruit Basket, Cake Stack, Café Rush, Banana Boat Dash, Dance Floor, DJ Cats, Cat Band, Protect the Fruit, Whack-a-Rat, Juice Slide, Build the Igloo, Ski Race, Patch the Ice, Hook a Fish, Lucky Coco, Fruit Shooter, Pyramid Tiles, Cat Caravan, Treasure Dig
const FOREST_CHALLENGE_TARGETS := {
	0: [600, 150, 2500],  # Normal falling-fruit run
	1: [300, 75, 1200],  # Frenzy
	2: [150, 50, 800],  # Slash
	4: [400, 100, 1500],  # Skewer Sizzle (clearing level 1 is worth about 500; gimmicks from level 2 make later levels tough)
	5: [600, 150, 2500],  # Juice Jumble (soaking the 4x4 and 5x5 boards is worth about 600)
	6: [300, 75, 1200],  # Fruit Basket (10 to 20 points a fruit)
	7: [250, 50, 900],  # Cake Stack (20 points a layer, up to 70 for perfect drops in a row)
	8: [300, 75, 1200],  # Café Rush (10 to 40 points a cat)
	9: [300, 75, 1200],  # Banana Boat Dash (a point a metre, 5 for each rock or boat)
	10: [300, 75, 1200],  # Dance Floor (18 for 3 tiles, 60 for 5, 126 for 7)
	11: [200, 50, 900],  # DJ Cats (2 or 3 a beat, up to 4 times that in a combo)
	12: [200, 50, 900],  # Cat Band (the same)
	13: [200, 50, 900],  # Protect the Fruit (5 to 50 a rat, 10 a wave; about 190 by wave 6, 850 by wave 11)
	14: [250, 25, 450],  # Whack-a-Rat (5 to 50 a rat; about 400 for slow hands, 650 for quick ones)
	15: [200, 25, 400],  # Juice Slide (1 to 9 a merge or an order; about 180 for slow hands, 700 for usual ones)
	16: [200, 50, 900],  # Build the Igloo (10 to 100 for one to four rows, 50 an igloo; an igloo is worth about 150)
	17: [250, 40, 600],  # Ski Race (5 a booster, 100 and 20 a level for coming in first; about 200 a level)
	18: [250, 50, 1000],  # Patch the Ice (1 a cell, 5 a cell when the hole closes; lake 1 is worth about 300, lake 3 about 1,000)
	19: [100, 20, 280],  # Hook a Fish (10 to 80 a fish, twice that for a perfect one)
	21: [150, 25, 400],  # Lucky Coco (30 to 90 a find and up to 50 more for finds in a row)
	20: [150, 25, 400],  # Fruit Shooter (about 300 for fair aim, 550 for good; 1 a popped fruit, 2 a dropped one, up to 5 times that for throws in a row)
	22: [120, 30, 450],  # Pyramid Tiles (10 for three of the same, 50 a pyramid: 120 for the first, 300 with the second, 530 with the third)
	23: [100, 20, 350],  # Cat Caravan (level 1 is worth 85, levels 1 to 3 about 475: 5 x the level a treasure and 5 a camel that gets home)
	24: [150, 25, 400],  # Treasure Dig (a whole level is about 200: 1 a square, 110 for the treasures, 50 for the level)
	25: [150, 25, 450],  # Ghost Light (rooms 1 to 3 are worth about 90, 220 and 390 together)
	26: [150, 25, 450],  # Haunted Labyrinth (a maze is worth about 250: 1 a candy, 30 for the last one, 10 to 80 a ghost)
	27: [2000, 400, 6000],  # Purrfect Pour (about 2,300 for slow hands, 5,000 for usual ones, 12,000 for quick ones; 75 to 300 a glass)
	28: [150, 40, 600],  # Potion Sort (levels 1 to 4 are worth about 140, 160, 190 and 220: 5 a layer in a finished bottle, 50 a level and 1 a second left)
}

## Support items: how far each reaches (tiles, diagonals included) and what it adds to the shops
## (all but grand buildings) in range. Several stack (bonuses add up).
const SUPPORT_RADIUS := {11: 2, 12: 2, 13: 1, 38: 2, 39: 2, 40: 2, 41: 2, 42: 2}  # Toilet, Cherry Blossom, Trash Can, Cat Tree, Lucky Cat, Speaker, Signpost, Tip Jar
const TOILET_CUSTOMER_BONUS := 0.5  # +50% chance a new customer picks that stand
const CHERRY_JUICE_BONUS := 0.5  # +50% cash per juice
const TRASH_JUICE_BONUS := 0.25  # +25% cash per juice
const SUPPORT_MAX_BONUS := 1.0  # Toilets together, and Cherry Blossoms and Trash Cans together, add no more than this.
## The cat furniture among them helps grand buildings too.
const CAT_TREE_CUSTOMER_BONUS := 0.4  # +40% chance a new customer picks that shop
const LUCKY_CAT_CHANCE := 0.25  # Chance a customer pays double, per Lucky Cat in range...
const LUCKY_CAT_MAX_CHANCE := 0.75  # ...up to this.
const SPEAKER_SPEED_BONUS := 0.25  # Customers are done this much faster, per Speaker in range...
const SPEAKER_MAX_BONUS := 1.0  # ...up to this (twice as fast).
const SIGNPOST_SPEED := 1.5  # How fast cats walk near a Signpost (several don't add up).
const TIP_SHARE := 0.25  # What a customer adds to a Tip Jar in range, as a share of what it paid.
const TIP_JAR_CAPACITY := 25  # A full jar gets no more tips until it's emptied.
## Garden beauty: decorations within BEAUTY_RADIUS tiles of a shop (not a grand building) add their points;
## each point brings BEAUTY_STEP more customers and cash there, up to BEAUTY_MAX_POINTS.
const DECOR_BEAUTY := {
	15: 1, 24: 1, 22: 1, 28: 1,  # Hedge, Fence, Pine, Bamboo
	23: 2, 25: 2, 27: 2, 19: 2, 20: 2, 21: 2,  # Flower Bed, Bench, Stone Lantern, Vending Machines
	26: 5, 18: 5,  # Fountain, Fishpond
	45: 1, 50: 1,  # Yarn Ball, Fairy Lights
	44: 2, 49: 2,  # Cardboard Box, Snowman
	46: 3, 47: 3, 48: 3,  # Hammock, Picnic Blanket, Swing
	43: 8,  # Campfire
	86: 8,  # Boat Shop
	103: 6,  # Lifebuoy Ring Center
	# Made for the land looks (from MergeBoard.LAND_DECOR on): 1x1, then 2x1, then 2x2 ones.
	62: 2, 63: 2, 65: 2, 66: 2, 68: 2, 69: 2, 71: 2, 72: 2, 74: 2, 75: 2, 77: 2, 78: 2, 80: 2, 81: 2, 83: 2, 84: 2,
	73: 3, 76: 3, 82: 3,
	61: 5, 64: 5, 67: 5, 70: 5, 79: 5,
}
const BEAUTY_RADIUS := 2
const BEAUTY_STEP := 0.04
const BEAUTY_MAX_POINTS := 10


static func beauty_bonus(points: int) -> float:
	return BEAUTY_STEP * float(clampi(points, 0, BEAUTY_MAX_POINTS))


## Flat Store prices of the items that don't merge.
const ITEM_PRICES := {9: 40, 11: 120, 12: 150, 13: 60, 14: 10, 15: 15, 16: 350, 18: 300, 19: 90, 20: 90, 21: 90, 22: 25, 23: 15, 24: 12, 25: 40, 26: 220, 27: 45, 28: 30, 29: 200, 30: 90, 35: 240, 36: 280, 37: 600, 38: 160, 39: 180, 40: 140, 41: 60, 42: 90, 43: 300, 44: 35, 45: 25, 46: 80, 47: 90, 48: 90, 49: 45, 50: 15, 51: 60, 52: 120, 53: 120, 54: 120, 55: 120, 56: 150, 57: 150, 58: 180, 59: 180, 60: 300, 61: 220, 62: 45, 63: 45, 64: 220, 65: 45, 66: 45, 67: 220, 68: 45, 69: 45, 70: 220, 71: 45, 72: 45, 73: 90, 74: 45, 75: 45, 76: 90, 77: 45, 78: 45, 79: 220, 80: 45, 81: 45, 82: 90, 83: 45, 84: 45, 85: 10, 86: 320, 87: 2500, 101: 4000, 102: 9000, 104: 15000, 105: 25000, 106: 20000, 164: 22000, 165: 28000, 107: 160, 110: 130, 88: 60, 89: 60, 90: 60, 91: 90, 92: 90, 93: 60, 94: 60, 103: 180, 113: 160, 116: 170, 119: 180, 122: 180, 125: 190, 128: 210, 131: 210, 134: 190, 137: 185, 140: 190, 143: 195, 146: 200, 149: 205, 152: 215, 155: 220, 158: 225}
## Cash a customer pays after training inside each Dojo tier.
const DOJO_PAY: Array[float] = [3.0, 6.75]
## Cash a customer pays for a skewer at the Grill Stall.
const GRILL_PAY := 3.0
## Cash a customer pays for fruit at each Fruit Shop tier (crate, counter, stall).
const FRUIT_PAY: Array[float] = [2.0, 2.25, 3.5]
## Cash a customer pays for the apples it catches at the Apple Orchard.
const ORCHARD_PAY := 2.0
## Cash a customer pays for a slice of cake at the Bakery.
const BAKERY_PAY := 3.0
## Cash a customer pays for a drink or a slice of cake at the Cat Café.
const CAFE_PAY := 5.0

## Rubies, the second currency. What one pays when collected, by level: a merged ruby is worth more than
## the two that went into it.
const RUBY_PAY: Array[int] = [1, 3, 7]
## The chance of a ruby turning up when a customer pays at a shop that is as productive as it can be (see
## MergeCustomers.at_full_tilt), and how many may lie on the island before no more do.
const RUBY_DROP_CHANCE := 0.03
const RUBY_DROP_LIMIT := 5
## A cat visits an empty sand land (see MergeSand) every so many seconds, at least and at most, however many
## such lands there are, and this is the chance that it digs up a ruby instead of just scooting about.
const SAND_VISIT_EVERY: Array[float] = [120.0, 240.0]
const SAND_RUBY_CHANCE := 0.2
## While the player can see such a land, a cat also comes to scoot there this many seconds after the last
## one went home. These cats never dig, so watching the sand is fun but earns no extra rubies.
const SAND_SEEN_EVERY: Array[float] = [15.0, 30.0]
## What the Ruby Shop sells, and for how many rubies.
const RUBY_PRICES := {98: 5, 99: 5, 100: 10}  # Fire Hazard, Teleportation and Purgatory Potions
## Rubies the Purgatory Potion leaves for each building it destroys, whatever its level: with one for every
## merge (see MergeBoard.drop_ruby), buying buildings to destroy them never beats merging them. A grand
## building costs far more, so it leaves more.
const PURGATORY_RUBIES := 1
const PURGATORY_GRAND_RUBIES := 10


static func purgatory_rubies(item_id: int) -> int:
	if MergeBoard.is_grand(item_id):
		return PURGATORY_GRAND_RUBIES
	return PURGATORY_RUBIES if MergeBoard.is_shop(item_id) else 0


static func ruby_pay(tier: int) -> int:
	return RUBY_PAY[clampi(tier, 0, RUBY_PAY.size() - 1)]


## Rubies to finish this much building work at once.
static func rush_price(work_left: float) -> int:
	return maxi(ceili(work_left / RUSH_WORK), 1)


## Whether an item is paid for with rubies, not cash.
static func costs_rubies(item_id: int) -> bool:
	return RUBY_PRICES.has(item_id)


## Grand buildings (see MergeGrand). How much work each phase is, in seconds for one cat: 8 cats build
## the Cat Music Festival in 5 + 10 minutes, the Cat Harvest Market in 5 + 8 + 10,
## the Winter Skiing Resort in 5 + 8 + 10 + 12, the Summer Melon Island in 15 + 30, and 20 cats build the Desert Cat Empire in 5 + 7 + 9 + 11 + 13.
## 12 cats build the Haunted Cat Manor in 5 + 7 + 8 + 9 + 11, and the Ancient Castle in 15 + 25.
## 20 cats build the Grand Summer Tournament in 12 + 20.
const GRAND_WORK := {87: [2400, 4800], 101: [2400, 3840, 4800], 102: [2400, 3840, 4800, 5760], 104: [7200, 14400], 105: [6000, 8400, 10800, 13200, 15600], 106: [3600, 5040, 5760, 6480, 7920], 164: [10800, 18000], 165: [14400, 24000]}
## Cats that may work on one at once. The Desert Cat Empire, the Haunted Cat Manor, the Ancient Castle and the Grand Summer Tournament take more (MOST_WORKERS, see "crew" in MergeGrand).
const MAX_WORKERS := 8
const MOST_WORKERS := 20
## Rubies can finish a phase at once: one for every RUSH_WORK of the work that's left (10 minutes for one cat,
## 75 seconds for 8), rounded up. The whole Cat Music Festival comes to 12, the Winter Skiing Resort to 29,
## the Desert Cat Empire to 90.
const RUSH_WORK := 600.0
## Each cat at work is paid this much every WAGE_TIME seconds.
const WORKER_WAGE := 2
const WAGE_TIME := 10.0
## Cash a visitor pays at each grand building once it's open.
const GRAND_PAY := {87: 16, 101: 22, 102: 32, 104: 45, 105: 65, 106: 55, 164: 60, 165: 70}
## An open grand building: seconds between visitors, how long each stays, and how long a show lasts.
const FESTIVAL_VISITOR_EVERY := 4.0
const FESTIVAL_VISIT_TIME := 20.0
const SHOW_TIME := 30.0

## The island goes on while it isn't on screen (see AwayClock and MergeAway): at normal speed during a
## mini-game, and at AWAY_SPEED while the game is closed or in the background, for at most AWAY_LIMIT seconds.
const AWAY_SPEED := 0.5
const AWAY_LIMIT := 7200.0
## The share of its estimated earnings that is paid, so that watching the island is never the worse deal.
const AWAY_SHARE := 0.9
## Away for this many seconds or more, the player is welcomed back with a card instead of a small popup.
const AWAY_CARD_AFTER := 180.0
## Less time than this (an ad, say) is paid for without a word.
const AWAY_TOAST_AFTER := 15.0

## How long the last merge, move, swap or put-away on the island can be undone, in seconds.
const UNDO_TIME := 6.0

## The two shops (see StoreModal): everything that stands on the island, and the potions.
enum Shop { BUILDINGS, POTIONS }
## The shops' tabs, left to right: a name (translation key) and the item ids it sells, top to bottom.
## Tabs are in the Building Shop unless they say otherwise. To add a tab or an item, add it here (and its
## strings); the shops build themselves from it.
const STORE_TABS: Array[Dictionary] = [
	{"key": "store.tab_production", "items": [3, 9, 30, 16, 110, 107, 113, 116, 119, 122, 125, 128, 131, 134, 137, 140, 143, 146, 149, 152, 155, 158, 29, 35, 36, 37, 87, 101, 102, 104, 106, 164, 105, 165], "groups": [
		{"key": "store.group_merge", "items": [3, 9, 30, 16, 110, 107, 113, 116, 119, 122, 125, 128, 131, 134, 137, 140, 143, 146, 149, 152, 155, 158]},  # Juice Table, Bush, Fruit Crate, Dojo, Cheese Stand, Fishing Dock, Record Stand, Little Dance Floor, Busking Stage, Fruit Stand, Smoothie Counter, Ice Stand, Ski Stand, Fishing Hut, Coconut Stand, Carnival Stall, Little Tile Workshop, Little Camel Stable, Little Museum, Lantern Stall, Little Hedge Maze, Little Midnight Pub (boxes are rewards only)
		{"key": "store.group_shops", "items": [29, 35, 36, 37]},  # Grill Stall, Apple Orchard, Bakery, Cat Café
		{"key": "store.group_grand", "items": [87, 101, 102, 104, 106, 164, 105, 165]},  # Cat Music Festival, Cat Harvest Market, Winter Skiing Resort, Summer Melon Island, Haunted Cat Manor, Ancient Castle, Desert Cat Empire, Grand Summer Tournament
	]},
	{"key": "store.tab_support", "items": [11, 12, 13, 38, 39, 40, 41, 42]},  # Toilet, Cherry Blossom, Trash Can, Cat Tree, Lucky Cat, Speaker, Signpost, Tip Jar
	# These come in groups too, chosen with a second row of chips under the tabs.
	{"key": "store.tab_decoration", "items": [15, 23, 22, 28, 14, 24, 25, 27, 19, 20, 21, 26, 18, 85, 86, 103, 43, 44, 45, 46, 47, 48, 49, 50], "groups": [
		{"key": "store.group_nature", "items": [15, 23, 22, 28]},  # Hedge, Flower Bed, Pine, Bamboo
		{"key": "store.group_paths", "items": [14, 24]},  # Pathway, Fence
		{"key": "store.group_furniture", "items": [25, 27, 19, 20, 21]},  # Bench, Stone Lantern, Vending Machines
		{"key": "store.group_water", "items": [26, 18, 85, 86, 103]},  # Fountain, Fishpond, Pier, Boat Shop, Lifebuoy Ring Center
		{"key": "store.group_cats", "items": [43, 44, 45, 46, 47, 48]},  # Campfire, Cardboard Box, Yarn Ball, Hammock, Picnic Blanket, Swing
		{"key": "store.group_festive", "items": [49, 50]},  # Snowman, Fairy Lights
	]},
	# Decorations made to go with each land look, one group for each.
	{"key": "store.tab_lands", "items": [61, 62, 63, 64, 65, 66, 67, 68, 69, 70, 71, 72, 73, 74, 75, 76, 77, 78, 79, 80, 81, 82, 83, 84], "groups": [
		{"key": "store.land_fall", "items": [61, 62, 63]},  # Maple Tree, Pumpkins, Scarecrow
		{"key": "store.land_winter", "items": [64, 65, 66]},  # Igloo, Snowy Pine, Ice Cat
		{"key": "store.land_summer", "items": [67, 68, 69]},  # Beach Spot, Palm Tree, Sandcastle
		{"key": "store.land_desert", "items": [70, 71, 72]},  # Pyramid, Cactus, Clay Pots
		{"key": "store.land_oriental", "items": [73, 74, 75]},  # Torii Gate, Bonsai, Paper Lanterns
		{"key": "store.land_blossom", "items": [76, 77, 78]},  # Flower Arch, Heart Topiary, Tulip Barrel
		{"key": "store.land_grave", "items": [79, 80, 81]},  # Crypt, Tombstone, Dead Tree
		{"key": "store.land_ancient", "items": [82, 83, 84]},  # Ancient Portal, Obelisk, Ruined Columns
	]},
	{"key": "store.tab_land_potions", "shop": Shop.POTIONS, "items": [51, 52, 53, 54, 55, 56, 57, 58, 59, 60]},  # In the order of MergeBoard.Land
	{"key": "store.tab_sky_potions", "shop": Shop.POTIONS, "items": [88, 89, 90, 91, 92, 93, 94]},  # Day, Night, Light Rain, Thunderstorm, Desert Storm, Snowfall, Falling Leaves
	# Paid for with rubies (see RUBY_PRICES). It gets a wide button of its own under the others.
	{"key": "store.tab_ruby", "shop": Shop.POTIONS, "items": [98, 99, 100], "rubies": true},  # Fire Hazard, Teleportation and Purgatory Potions
]
## Everything the shops sell, in tab order.
const STORE_ITEMS: Array[int] = [3, 9, 30, 16, 110, 107, 113, 116, 119, 122, 125, 128, 131, 134, 137, 140, 143, 146, 149, 152, 155, 158, 29, 35, 36, 37, 87, 101, 102, 104, 106, 164, 105, 165, 11, 12, 13, 38, 39, 40, 41, 42, 15, 23, 22, 28, 14, 24, 25, 27, 19, 20, 21, 26, 18, 85, 86, 103, 43, 44, 45, 46, 47, 48, 49, 50, 61, 62, 63, 64, 65, 66, 67, 68, 69, 70, 71, 72, 73, 74, 75, 76, 77, 78, 79, 80, 81, 82, 83, 84, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60, 88, 89, 90, 91, 92, 93, 94, 98, 99, 100]


## Indices in STORE_TABS of a shop's tabs.
static func tabs_of(shop: int) -> Array[int]:
	var out: Array[int] = []
	for i in range(STORE_TABS.size()):
		if int(STORE_TABS[i].get("shop", Shop.BUILDINGS)) == shop:
			out.append(i)
	return out


## Index of the tab selling this item (-1 if none).
static func store_tab_of(item_id: int) -> int:
	for i in range(STORE_TABS.size()):
		if (STORE_TABS[i]["items"] as Array).has(item_id):
			return i
	return -1


## Price of the next 8x8 land plot: grows with every plot already owned.
const LAND_BASE_PRICE := 200


static func land_price(plots_owned: int) -> int:
	return LAND_BASE_PRICE * maxi(plots_owned, 1)


## How many times the plain reward runs and daily missions pay on this player's island.
static func reward_scale() -> float:
	return clampf(1.0 + SaveManager.get_best_income() * REWARD_PER_INCOME, 1.0, REWARD_SCALE_MOST)


static func cash_for_run(score: int, mode: int = -1) -> int:
	score = score / int(BIG_POINTS.get(mode, 1))
	return floori(float(RUN_BASE_CASH + floori(float(maxi(score, 0)) / float(POINTS_PER_CASH))) * reward_scale())


## A daily mission's cash (`base` on a new island), rounded to fives.
static func mission_cash(base: int) -> int:
	return roundi(float(base) * reward_scale() / 5.0) * 5


static func box_price(level: int) -> int:
	return BOX_PRICES[clampi(level, 0, BOX_PRICES.size() - 1)]


static func box_tap_pay(level: int) -> int:
	return BOX_TAP_PAY[clampi(level, 0, BOX_TAP_PAY.size() - 1)]


## Store price of any Merge Mode item id (boxes, or a Juice Stand tier). In rubies if it costs_rubies.
## A certificate makes what merges cheaper.
static func item_price(item_id: int) -> int:
	return Certificates.price_of(item_id, _full_price(item_id))


static func _full_price(item_id: int) -> int:
	if RUBY_PRICES.has(item_id):
		return RUBY_PRICES[item_id]
	if ITEM_PRICES.has(item_id):
		return ITEM_PRICES[item_id]
	if item_id < BOX_PRICES.size():
		return box_price(item_id)
	# Juice Stand line: each tier is worth a little more than two of the one below.
	var tier := MergeBoard.tier_of(item_id)
	return JUICE_TABLE_PRICE * int(pow(2.4, tier))


static func forest_clear_price(forests_cleared: int) -> int:
	return FOREST_BASE_PRICE + FOREST_PRICE_STEP * maxi(forests_cleared, 0)


static func forest_challenge_target(forests_cleared: int, mode: int = GameMode.Mode.SLASH) -> int:
	var t: Array = FOREST_CHALLENGE_TARGETS.get(mode, FOREST_CHALLENGE_TARGETS[GameMode.Mode.SLASH])
	return mini(int(t[0]) + int(t[1]) * maxi(forests_cleared, 0), int(t[2]))


## Bonus cash for beating a forest challenge: the price the player didn't have to pay.
static func forest_challenge_bonus(forests_cleared: int) -> int:
	return forest_clear_price(forests_cleared)


static func customer_limit(plots_owned: int) -> int:
	return mini(CUSTOMERS_AT_START + CUSTOMERS_PER_LAND * maxi(plots_owned - 1, 0), CUSTOMERS_MOST)


static func customer_gap(plots_owned: int) -> float:
	return CUSTOMER_GAP * pow(float(CUSTOMERS_AT_START) / float(customer_limit(plots_owned)), 1.5)


static func customer_pay(juice_tier: int) -> float:
	return CUSTOMER_PAY[clampi(juice_tier, 0, CUSTOMER_PAY.size() - 1)]


## Pays out a finished run, cash and XP, and returns the cash, for the game-over card. Every mini-game
## ends here, so this is also where its score goes to its leaderboard.
static func award_run(score: int, mode: int) -> int:
	var amount := cash_for_run(score, mode)
	SaveManager.add_xp(Levels.run_xp(mode, score))
	SaveManager.add_cash(amount)
	PlayGamesManager.submit_score(score, mode as GameMode.Mode, false)
	return amount
