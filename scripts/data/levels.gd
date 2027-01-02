class_name Levels
extends RefCounted

## The player's level: playing earns XP, and every level up to MOST opens something new in the shops and pays
## a reward (see LevelBadge and LevelModal). SaveManager keeps the XP. XP comes from doing things, never from
## waiting. Land, merging and forests are never locked.

const MOST := 20
## XP from level 1 to 2, and how much more each level after that takes than the one before.
const FIRST_STEP := 50
const STEP_GROWTH := 30

## XP for each thing. A run gives RUN_XP, and up to RUN_SCORE_XP more for its score: all of it from the
## hardest score a daily mission asks for in that game. A merge gives MERGE_XP for every level of what it makes.
const RUN_XP := 10
const RUN_SCORE_XP := 20
const MERGE_XP := 2
const FOREST_XP := 5
const FIRST_BUILDING_XP := 25
const GOAL_XP := 20
const MISSION_XP := 30
const RUBY_MISSION_XP := 75

## What each level opens: item ids from the shops, buildings first. What isn't in here is always open.
const OPENS := {
	1: [3, 9, 14, 15],  # Juice Table, Bush, Pathway, Hedge
	2: [30],  # Fruit Crate
	3: [13, 11, 23, 22, 28, 24],  # Trash Can, Toilet, nature decorations, Fence
	4: [29],  # Grill Stall
	5: [12, 88, 89],  # Cherry Blossom, Day and Night Potions
	6: [35],  # Apple Orchard
	7: [51, 52, 53, 54, 25, 27, 19, 20, 21],  # Season potions, furniture
	8: [16],  # Dojo
	9: [110, 38, 40, 41, 43, 44, 45, 46, 47, 48],  # Cheese Stand, Cat Tree, Speaker, Signpost, cat decorations
	10: [36, 98, 99, 100],  # Bakery, Ruby Shop
	11: [113, 90, 91, 92, 93, 94, 49, 50],  # Record Stand, Weather potions, festive decorations
	12: [37, 116],  # Cat Café, Dance Floor
	13: [122, 119, 55, 56, 57, 58, 59, 60, 85, 26, 18],  # Fruit Stand, Busking Stage, the other land potions, Pier, Fountain, Fishpond
	14: [140, 137, 134, 86, 103],  # Carnival Stall, Coconut Stand, Fishing Hut, Boat Shop, Lifebuoy Ring Center
	15: [107, 61, 62, 63, 64, 65, 66, 67, 68, 69, 70, 71, 72, 73, 74, 75, 76, 77, 78, 79, 80, 81, 82, 83, 84],  # Fishing Dock, land decorations
	16: [143, 131, 125, 39, 42],  # Little Tile Workshop, Ski Stand, Smoothie Counter, Lucky Cat, Tip Jar
	18: [146, 149, 128, 87],  # Little Camel Stable, Little Museum, Ice Stand, Cat Music Festival
	19: [152, 155, 101],  # Lantern Stall, Little Hedge Maze, Cat Harvest Market
	20: [158, 102, 104, 105, 106, 164, 165],  # Little Midnight Pub, Winter Skiing Resort, Summer Melon Island, Desert Cat Empire, Haunted Cat Manor, Ancient Castle, Grand Summer Tournament
}
## Frenzy is played at a Juice Stand like Fruit Drop, but opens later.
const FRENZY_LEVEL := 3
## The buildings that give FIRST_BUILDING_XP, by the first item of their line. An island from before there were
## levels starts at the level of the furthest one it has.
const BUILDINGS: Array[int] = [3, 9, 30, 29, 35, 16, 110, 36, 113, 37, 122, 116, 119, 134, 137, 140, 86, 107, 125, 128, 131, 143, 146, 149, 152, 155, 158, 87, 101, 102, 104, 105, 106, 164, 165]

## The reward for reaching a level: this much cash for every level (on a new island, see Economy.reward_scale),
## BIG_REWARD times as much on the levels that open nothing, and rubies on some.
const LEVEL_CASH := 20
const BIG_REWARD := 3
const LEVEL_RUBIES := {5: 2, 10: 5, 15: 5, 20: 10}


## All the XP it takes to reach a level.
static func xp_for(level: int) -> int:
	var steps := clampi(level, 1, MOST) - 1
	return steps * FIRST_STEP + STEP_GROWTH * steps * (steps - 1) / 2


static func level_at(xp: int) -> int:
	var level := 1
	while level < MOST and xp >= xp_for(level + 1):
		level += 1
	return level


static func current() -> int:
	return level_at(SaveManager.get_xp())


static func is_top() -> bool:
	return current() >= MOST


## The level that opens an item (1 for what is always open).
static func level_for(item_id: int) -> int:
	var first := first_of(item_id)
	for level in OPENS:
		if (OPENS[level] as Array).has(first):
			return level
	return 1


## The first item of an item's line, the one the shops sell.
static func first_of(item_id: int) -> int:
	return int((MergeBoard.LINES[MergeBoard.line_of(item_id)] as Array)[0])


## Whether the shops sell this item already. What the player had before there were levels stays open.
static func is_open(item_id: int) -> bool:
	return level_for(item_id) <= current() or SaveManager.get_kept_open().has(first_of(item_id))


## The level that opens a mini-game: that of the building it's played at.
static func level_for_mode(mode: int) -> int:
	return FRENZY_LEVEL if mode == GameMode.Mode.FRENZY else level_for(int(QuickPlayModal.game_info(mode)["item"]))


## Whether a mini-game can turn up yet. Frenzy stays open for those who have played it already.
static func is_mode_open(mode: int) -> bool:
	if mode == GameMode.Mode.FRENZY:
		return current() >= FRENZY_LEVEL or SaveManager.get_high_score(GameMode.Mode.FRENZY) > 0
	return SaveManager.is_game_kept(mode) or is_open(int(QuickPlayModal.game_info(mode)["item"]))


## The mini-games a level opens.
static func modes_at(level: int) -> Array[int]:
	var out: Array[int] = []
	for game in QuickPlayModal.GAMES:
		if level_for_mode(int(game["mode"])) == level:
			out.append(int(game["mode"]))
	return out


static func reward_for(level: int) -> Dictionary:
	var cash := LEVEL_CASH * level * (1 if OPENS.has(level) else BIG_REWARD)
	return {"cash": Economy.mission_cash(cash), "rubies": int(LEVEL_RUBIES.get(level, 0))}


# --- Earning XP --------------------------------------------------------------------------------

static func run_xp(mode: int, score: int) -> int:
	if score <= 0:
		return 0
	var good := float((DailyMissions.SCORE_GOALS[mode] as Array).max())
	return RUN_XP + floori(float(RUN_SCORE_XP) * minf(float(score) / good, 1.0))


static func merge_xp(new_item: int) -> int:
	return MERGE_XP * MergeBoard.tier_of(new_item)


## The player bought something: the first of each building gives XP.
static func note_bought(item_id: int) -> void:
	var first := first_of(item_id)
	if BUILDINGS.has(first) and SaveManager.mark_built(first):
		SaveManager.add_xp(FIRST_BUILDING_XP)


# --- Level-ups ---------------------------------------------------------------------------------

## Pays for the levels reached since the last time. Returns what LevelModal shows: the new level, what was
## paid, and the items and mini-games that opened. {} if there's no new level.
static func take_level_ups() -> Dictionary:
	var before := SaveManager.get_level_seen()
	var now := current()
	if now <= before:
		return {}
	var out := {"level": now, "cash": 0, "rubies": 0, "items": [], "modes": []}
	for level in range(before + 1, now + 1):
		var reward := reward_for(level)
		out["cash"] += int(reward["cash"])
		out["rubies"] += int(reward["rubies"])
		(out["items"] as Array).append_array(OPENS.get(level, []))
		(out["modes"] as Array).append_array(modes_at(level))
	SaveManager.finish_level_ups(now, out["cash"], out["rubies"])
	return out


## Where an island from before there were levels starts, given the ids of all the player owns: the XP, the
## buildings that count as built, and the items above that level that stay open.
static func start_for(owned: Array) -> Dictionary:
	var firsts := {}
	for id in owned:
		firsts[first_of(int(id))] = true
	var built: Array = BUILDINGS.filter(func(id: int) -> bool: return firsts.has(id))
	var level: int = built.reduce(func(most: int, id: int) -> int: return maxi(most, level_for(id)), 1)
	return {"xp": xp_for(level), "built": built, "kept": firsts.keys().filter(func(id: int) -> bool: return level_for(id) > level)}
