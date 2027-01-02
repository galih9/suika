class_name IslandGoals
extends RefCounted

## The next thing to aim for on the island, one goal at a time, each with a little cash (see GoalCard).
## SaveManager keeps which ones are done. Goals an island had already reached before it had any goals are
## done quietly, without paying. Goals met out of order pay when their turn comes.

const HAVE := "have"  # An item on the island, of this level of its line or higher.
const LAND := "land"  # Plots of land owned.
const OPEN := "open"  # A grand building that's finished.

## In the order they come up. "id" is what the save knows them by, so it must never change.
const GOALS: Array[Dictionary] = [
	{"id": "juice_table", "kind": HAVE, "item": 3, "cash": 25},
	{"id": "bush", "kind": HAVE, "item": 9, "cash": 20},
	{"id": "juice_cart", "kind": HAVE, "item": 4, "cash": 40},
	{"id": "fruit_crate", "kind": HAVE, "item": 30, "cash": 40},
	{"id": "land_2", "kind": LAND, "count": 2, "cash": 80},
	{"id": "lush_bush", "kind": HAVE, "item": 33, "cash": 40},
	{"id": "grill", "kind": HAVE, "item": 29, "cash": 70},
	{"id": "orchard", "kind": HAVE, "item": 35, "cash": 80},
	{"id": "land_3", "kind": LAND, "count": 3, "cash": 120},
	{"id": "dojo", "kind": HAVE, "item": 16, "cash": 80},
	{"id": "bakery", "kind": HAVE, "item": 36, "cash": 100},
	{"id": "juice_corner", "kind": HAVE, "item": 6, "cash": 120},
	{"id": "cafe", "kind": HAVE, "item": 37, "cash": 140},
	{"id": "land_5", "kind": LAND, "count": 5, "cash": 200},
	{"id": "boat_shop", "kind": HAVE, "item": 86, "cash": 150},
	{"id": "festival", "kind": HAVE, "item": 87, "cash": 300},
	{"id": "festival_open", "kind": OPEN, "item": 87, "cash": 500},
	{"id": "juice_store", "kind": HAVE, "item": 8, "cash": 400},
	{"id": "harvest", "kind": HAVE, "item": 101, "cash": 400},
	{"id": "harvest_open", "kind": OPEN, "item": 101, "cash": 700},
	{"id": "ski", "kind": HAVE, "item": 102, "cash": 700},
	{"id": "ski_open", "kind": OPEN, "item": 102, "cash": 1200},
	{"id": "summer", "kind": HAVE, "item": 104, "cash": 1000},
	{"id": "summer_open", "kind": OPEN, "item": 104, "cash": 2000},
	{"id": "manor", "kind": HAVE, "item": 106, "cash": 1250},
	{"id": "manor_open", "kind": OPEN, "item": 106, "cash": 2500},
	{"id": "castle", "kind": HAVE, "item": 164, "cash": 1400},
	{"id": "castle_open", "kind": OPEN, "item": 164, "cash": 2750},
	{"id": "empire", "kind": HAVE, "item": 105, "cash": 1500},
	{"id": "empire_open", "kind": OPEN, "item": 105, "cash": 3000},
	{"id": "tournament", "kind": HAVE, "item": 165, "cash": 1600},
	{"id": "tournament_open", "kind": OPEN, "item": 165, "cash": 3250},
]


static func is_met(goal: Dictionary) -> bool:
	match goal["kind"]:
		LAND:
			return SaveManager.get_merge_plots().size() >= int(goal["count"])
		OPEN:
			return MergeGrand.any_open(int(goal["item"]))
	var line := MergeBoard.line_of(int(goal["item"]))
	var tier := MergeBoard.tier_of(int(goal["item"]))
	return SaveManager.get_merge_items().values().any(func(id: int) -> bool: return MergeBoard.line_of(id) == line and MergeBoard.tier_of(id) >= tier)


## The goal to show now: the first that isn't done and that the shops are open for (see Levels), or {}.
static func current() -> Dictionary:
	if not SaveManager.has_goals():
		SaveManager.start_goals(GOALS.filter(is_met).map(func(g: Dictionary) -> String: return g["id"]))
	for goal in GOALS:
		if not SaveManager.is_goal_done(goal["id"]) and (goal["kind"] == LAND or Levels.is_open(int(goal["item"])) or is_met(goal)):
			return goal
	return {}


## Pays the current goal if it's met. Returns the cash, or 0.
static func claim() -> int:
	var goal := current()
	if goal.is_empty() or not is_met(goal):
		return 0
	SaveManager.finish_goal(goal["id"], int(goal["cash"]))
	SaveManager.add_xp(Levels.GOAL_XP)
	return int(goal["cash"])


## Whether the goal's item comes from merging, not from the Store.
static func is_merged(goal: Dictionary) -> bool:
	return goal["kind"] == HAVE and MergeBoard.tier_of(int(goal["item"])) > 0


## The item to buy for a goal: the first of its line.
static func item_to_buy(goal: Dictionary) -> int:
	return int((MergeBoard.LINES[MergeBoard.line_of(int(goal["item"]))] as Array)[0])


static func describe(goal: Dictionary) -> String:
	if goal["kind"] == LAND:
		return Loc.t("goal.land", [int(goal["count"])])
	var item := Loc.t(MergeBoard.item_name_key(int(goal["item"])))
	if goal["kind"] == OPEN:
		return Loc.t("goal.open", [item])
	return Loc.t("goal.merge" if is_merged(goal) else "goal.build", [item])


# --- How to get there --------------------------------------------------------------------------

## What to do next for a goal that isn't met.
enum Next { HIRE, EXPAND, PLACE, UNBOX, BUY, MERGE }


## The next thing to do: {"do": Next, "item": what to buy, take out or put down, "count": how many of it to
## buy, "price": what that costs each}. A price above the player's cash means they have to earn first.
static func next_step(goal: Dictionary) -> Dictionary:
	if goal["kind"] == LAND:
		return {"do": Next.EXPAND, "item": -1, "count": 1, "price": MergeBoard.next_land_price()}
	if goal["kind"] == OPEN:
		return {"do": Next.HIRE, "item": int(goal["item"]), "count": 0, "price": 0}
	var line: Array = MergeBoard.LINES[MergeBoard.line_of(int(goal["item"]))]
	# Everything of the line counts, in items of its first level: two of one make the next.
	var have := 0
	for id: int in SaveManager.get_merge_items().values() + SaveManager.get_stash() + SaveManager.get_box():
		if line.has(id):
			have += 1 << MergeBoard.tier_of(id)
	var missing := (1 << MergeBoard.tier_of(int(goal["item"]))) - have
	if missing > 0:
		return {"do": Next.BUY, "item": item_to_buy(goal), "count": missing, "price": Economy.item_price(item_to_buy(goal))}
	for id: int in SaveManager.get_stash():
		if line.has(id):
			return {"do": Next.PLACE, "item": id, "count": 0, "price": 0}
	for id: int in SaveManager.get_box():
		if line.has(id):
			return {"do": Next.UNBOX, "item": id, "count": 0, "price": 0}
	return {"do": Next.MERGE, "item": item_to_buy(goal), "count": 0, "price": 0}


static func needs_cash(step: Dictionary) -> bool:
	return SaveManager.get_cash() < int(step["price"])


## The next step in words, with the player's cash while there isn't enough of it.
static func explain(step: Dictionary) -> String:
	var text := ""
	match int(step["do"]):
		Next.HIRE:
			return Loc.t("goal.hire")
		Next.PLACE:
			return Loc.t("goal.in_stash")
		Next.UNBOX:
			return Loc.t("goal.in_box")
		Next.MERGE:
			return Loc.t("goal.drag")
		Next.EXPAND:
			text = Loc.t("goal.new_land")
		Next.BUY:
			text = Loc.t("goal.buy", [Loc.t(MergeBoard.item_name_key(int(step["item"]))), int(step["count"])])
	if not needs_cash(step):
		return text
	return text + "\n" + Loc.t("goal.cash", [UITheme.format_number(SaveManager.get_cash()), UITheme.format_number(int(step["price"]))])
