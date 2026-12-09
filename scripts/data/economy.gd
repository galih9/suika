class_name Economy
extends RefCounted

## Cash rules: what a mini-game run pays out and what Merge Mode boxes cost in the Store.
## (Google Play leaderboards still receive the plain score, nothing here changes that.)

## Every finished run pays at least this much, so short runs still feel rewarded.
const RUN_BASE_CASH := 10
## Plus one cash for every this many points scored.
const POINTS_PER_CASH := 5

## Store price of each Merge Mode box level (index = level). A bought level-2 box costs a bit
## more than two level-1 boxes, so merging stays the cheaper way up.
const BOX_PRICES: Array[int] = [25, 60, 150]
## Store price of the Juice Table (first Juice Stand tier, item id MergeBoard.JUICE_STAND).
## Merge two into a cart, two carts into the full stand.
const JUICE_TABLE_PRICE := 100

## Cash a customer pays after drinking at each Juice Stand tier (table ... store).
const CUSTOMER_PAY: Array[int] = [1, 1, 2, 2, 3, 5]

## Forests (Merge Mode obstacles): the cash price to clear one, and the Slash score that clears
## one for free plus a bonus. Both grow with every forest already cleared.
const FOREST_BASE_PRICE := 60
const FOREST_PRICE_STEP := 20
const FOREST_CHALLENGE_BASE := 150
const FOREST_CHALLENGE_STEP := 50
const FOREST_CHALLENGE_MAX := 800

## Support items: how far each reaches (tiles, diagonals included) and what it adds to Juice
## Stands in range. Several stack (bonuses add up).
const SUPPORT_RADIUS := {11: 2, 12: 2, 13: 1}  # Toilet, Cherry Blossom, Trash Can
const TOILET_CUSTOMER_BONUS := 0.5  # +50% chance a new customer picks that stand
const CHERRY_JUICE_BONUS := 0.5  # +50% cash per juice
const TRASH_JUICE_BONUS := 0.25  # +25% cash per juice
## Flat Store prices of the items that don't merge.
const ITEM_PRICES := {9: 40, 11: 120, 12: 150, 13: 60, 14: 10, 15: 15}

## What the Store sells, top to bottom (Merge Mode item ids).
const STORE_ITEMS: Array[int] = [0, 1, 2, 3, 9, 11, 12, 13, 14, 15]


## Price of the next 8x8 land plot: grows with every plot already owned.
const LAND_BASE_PRICE := 200


static func land_price(plots_owned: int) -> int:
	return LAND_BASE_PRICE * maxi(plots_owned, 1)


static func cash_for_run(score: int) -> int:
	return RUN_BASE_CASH + floori(float(maxi(score, 0)) / float(POINTS_PER_CASH))


static func box_price(level: int) -> int:
	return BOX_PRICES[clampi(level, 0, BOX_PRICES.size() - 1)]


## Store price of any Merge Mode item id (boxes, or a Juice Stand tier).
static func item_price(item_id: int) -> int:
	if ITEM_PRICES.has(item_id):
		return ITEM_PRICES[item_id]
	if item_id < BOX_PRICES.size():
		return box_price(item_id)
	# Juice Stand line: each tier is worth a little more than two of the one below.
	var tier := MergeBoard.tier_of(item_id)
	return JUICE_TABLE_PRICE * int(pow(2.4, tier))


static func forest_clear_price(forests_cleared: int) -> int:
	return FOREST_BASE_PRICE + FOREST_PRICE_STEP * maxi(forests_cleared, 0)


static func forest_challenge_target(forests_cleared: int) -> int:
	return mini(FOREST_CHALLENGE_BASE + FOREST_CHALLENGE_STEP * maxi(forests_cleared, 0), FOREST_CHALLENGE_MAX)


## Bonus cash for beating a forest challenge: the price the player didn't have to pay.
static func forest_challenge_bonus(forests_cleared: int) -> int:
	return forest_clear_price(forests_cleared)


static func customer_pay(juice_tier: int) -> int:
	return CUSTOMER_PAY[clampi(juice_tier, 0, CUSTOMER_PAY.size() - 1)]


## Pays out a finished run and returns the amount, for the game-over card.
static func award_run(score: int) -> int:
	var amount := cash_for_run(score)
	SaveManager.add_cash(amount)
	return amount
