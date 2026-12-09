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


## Price of the next 8x8 land plot: grows with every plot already owned.
const LAND_BASE_PRICE := 200


static func land_price(plots_owned: int) -> int:
	return LAND_BASE_PRICE * maxi(plots_owned, 1)


static func cash_for_run(score: int) -> int:
	return RUN_BASE_CASH + floori(float(maxi(score, 0)) / float(POINTS_PER_CASH))


static func box_price(level: int) -> int:
	return BOX_PRICES[clampi(level, 0, BOX_PRICES.size() - 1)]


## Pays out a finished run and returns the amount, for the game-over card.
static func award_run(score: int) -> int:
	var amount := cash_for_run(score)
	SaveManager.add_cash(amount)
	return amount
