class_name DailyMissions
extends RefCounted

## Daily missions: every day (the device's local date) the player gets COUNT random missions,
## such as playing a few mini-game runs or reaching a score. Progress is tracked as they play and
## each finished mission pays its cash reward when claimed in the Missions popup.
## Stored in the save (SaveManager.get/set_daily_missions) as {"day": "YYYY-MM-DD", "list": [...]};
## each mission is {"type", "goal", "mode", "progress", "reward", "box", "claimed"}: `reward` is
## cash and `box` the box tier (0-2) that also goes to the Merge stash. Boxes aren't sold in the
## Store, so missions are where they come from.
## On top of those there is one harder ruby mission a day, kept next to the list as "ruby": it pays
## `rubies` instead of cash and a box.

const COUNT := 3

## Mission kinds. Each day's missions are all of different kinds.
const PLAY_ANY := "play_any"  # Play `goal` runs of any mini-game.
const PLAY_MODE := "play_mode"  # Play `goal` runs of one mini-game (`mode`).
const SCORE_MODE := "score_mode"  # Score `goal` points in one run of `mode`.
const FRUIT_MERGES := "fruit_merges"  # Merge `goal` fruits in falling-fruit runs.
const MERGE_ITEMS := "merge_items"  # Merge `goal` items on the island.
const CLEAR_FOREST := "clear_forest"  # Clear `goal` forests.
const CUSTOMER_CASH := "customer_cash"  # Earn `goal` cash from customers.

## Per kind: possible goals and the cash reward.
const GOALS := {
	PLAY_ANY: [3, 4, 5],
	PLAY_MODE: [2, 3],
	FRUIT_MERGES: [30, 45, 60],
	MERGE_ITEMS: [5, 8, 10],
	CLEAR_FOREST: [1, 2],
	CUSTOMER_CASH: [30, 45, 60],
}
## Score goals per mini-game (GameMode.Mode), on each game's own scale.
const SCORE_GOALS := {0: [800, 1200, 1600], 1: [300, 500, 800], 2: [200, 300, 450], 4: [300, 500, 800], 5: [600, 1000, 1500], 6: [300, 500, 800], 7: [250, 400, 600], 8: [300, 500, 800], 9: [300, 500, 800], 10: [300, 500, 800], 11: [200, 350, 600], 12: [200, 350, 600], 13: [200, 400, 800], 14: [250, 400, 550], 15: [200, 350, 550], 16: [200, 350, 600], 17: [250, 450, 750], 18: [300, 500, 900], 19: [100, 180, 280], 21: [150, 350, 600], 20: [150, 300, 500], 22: [150, 300, 500], 23: [100, 250, 450], 24: [150, 300, 500], 25: [150, 300, 500], 26: [150, 300, 500], 27: [2000, 4000, 6500], 28: [150, 350, 650]}
## Box tier each kind also gives: the harder ones give a bigger box.
const BOX_REWARDS := {SCORE_MODE: 1, CLEAR_FOREST: 1, CUSTOMER_CASH: 1}
const REWARDS := {
	PLAY_ANY: 60, PLAY_MODE: 60, SCORE_MODE: 90, FRUIT_MERGES: 60,
	MERGE_ITEMS: 60, CLEAR_FOREST: 75, CUSTOMER_CASH: 75,
}
## The ruby mission: how many rubies it pays, and its goals, well above those of the others. The score to
## reach is the hardest forest challenge of that game (see hard_score).
const RUBY_REWARD := 3
const CASH_PER_MINUTE := 15.0  # See cash_goal.
const RUBY_GOALS := {
	PLAY_ANY: [8, 10],
	FRUIT_MERGES: [120, 150],
	CLEAR_FOREST: [4, 5],
	CUSTOMER_CASH: [150, 200],
}
const MINIGAMES: Array[int] = [0]  # Fruit Drop
## Slash joins them once the island has a Dojo.
const DOJO_MINIGAME := 2
## Skewer Sizzle joins the mini-game missions once the island has a Grill Stall to play it at.
const GRILL_MINIGAME := 4
## Juice Jumble joins them once the island has a Fruit Shop (any tier).
const FRUIT_MINIGAME := 5
## Fruit Basket joins them once the island has an Apple Orchard.
const ORCHARD_MINIGAME := 6
## Cake Stack joins them once the island has a Bakery.
const BAKERY_MINIGAME := 7
## Café Rush joins them once the island has a Cat Café.
const CAFE_MINIGAME := 8
## Banana Boat Dash joins them once the island has a Boat Shop.
const BOAT_MINIGAME := 9
## The Cat Music Festival's three join them once it's open.
const FESTIVAL_MINIGAMES: Array[int] = []
## The same for the Cat Harvest Market.
const HARVEST_MINIGAMES: Array[int] = []
## And for the Winter Skiing Resort.
const RESORT_MINIGAMES: Array[int] = []
## And for the Summer Melon Island.
const SUMMER_MINIGAMES: Array[int] = []
## And for the Desert Cat Empire.
const DESERT_MINIGAMES: Array[int] = []
const MANOR_MINIGAMES: Array[int] = []
## Potion Sort joins them once the Ancient Castle is open.
const CASTLE_MINIGAMES: Array[int] = [28]
## And Frenzy once the Grand Summer Tournament is, or for those who had it before it moved there.
const TOURNAMENT_MINIGAMES: Array[int] = [1]

## Missions completed since a scene last announced them (descriptions), whatever completed them.
## Run summaries and Merge Mode's toasts take them with take_completed().
static var _completed: Array[String] = []


static func take_completed() -> Array[String]:
	var out := _completed.duplicate()
	_completed.clear()
	return out


static func today() -> String:
	return Time.get_date_string_from_system()


## Today's missions, making a fresh set first if the day changed.
static func get_missions() -> Array:
	ensure_today()
	return SaveManager.get_daily_missions().get("list", [])


static func ensure_today() -> void:
	var data := SaveManager.get_daily_missions()
	if String(data.get("day", "")) != today() or (data.get("list", []) as Array).size() != COUNT:
		data = {"day": today(), "list": generate(today())}
	elif data.has("ruby"):
		return
	data["ruby"] = generate_ruby(today(), data["list"])
	SaveManager.set_daily_missions(data)


## Today's ruby mission.
static func get_ruby_mission() -> Dictionary:
	ensure_today()
	return SaveManager.get_daily_missions()["ruby"]


## A day's ruby mission: always the same for the same day, and of another kind than the day's other
## missions (`list`) if there is one.
static func generate_ruby(day: String, list: Array) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("ruby-mission-" + day)
	var items: Array = SaveManager.get_merge_items().values()
	var kinds: Array = [PLAY_ANY, SCORE_MODE, FRUIT_MERGES]
	if items.count(MergeBoard.FOREST) >= int((RUBY_GOALS[CLEAR_FOREST] as Array).max()):
		kinds.append(CLEAR_FOREST)
	if _has_customers(items):
		kinds.append(CUSTOMER_CASH)
	var others := kinds.filter(func(kind: String) -> bool: return not list.any(func(m: Dictionary) -> bool: return m["type"] == kind))
	if not others.is_empty():
		kinds = others
	var kind: String = kinds[rng.randi_range(0, kinds.size() - 1)]
	var m := {"type": kind, "goal": 1, "mode": -1, "progress": 0, "rubies": RUBY_REWARD, "claimed": false}
	if kind == SCORE_MODE:
		var games := _open_games(items)
		m["mode"] = games[rng.randi_range(0, games.size() - 1)]
		m["goal"] = hard_score(m["mode"])
	else:
		var goals: Array = RUBY_GOALS[kind]
		m["goal"] = int(goals[rng.randi_range(0, goals.size() - 1)])
		if kind == CUSTOMER_CASH:
			m["goal"] = cash_goal(m["goal"])
	return m


## Cash to earn from customers: `base` on a new island, or a minute of the island's best income for every
## CASH_PER_MINUTE of it if that's more, so a big island doesn't get there in seconds.
static func cash_goal(base: int) -> int:
	return maxi(base, roundi(float(base) / CASH_PER_MINUTE * SaveManager.get_best_income() / 10.0) * 10)


static func hard_score(mode: int) -> int:
	return int(Economy.FOREST_CHALLENGE_TARGETS[mode][2])


## Whether customers can earn the player cash: there is a bush and a place for them to go.
static func _has_customers(items: Array) -> bool:
	var has_venue := MergeGrand.any_open()
	for id in items:
		if MergeBoard.is_small_shop(int(id)):
			has_venue = true
	return has_venue and items.any(func(id: Variant) -> bool: return MergeBoard.is_bush(int(id)))


## The mini-games that can be played with these items on the island.
static func _open_games(items: Array) -> Array[int]:
	var games: Array[int] = MINIGAMES.duplicate()
	if items.any(func(id: Variant) -> bool: return MergeBoard.is_dojo(int(id))):
		games.append(DOJO_MINIGAME)
	if items.has(MergeBoard.GRILL):
		games.append(GRILL_MINIGAME)
	if items.has(MergeBoard.ORCHARD):
		games.append(ORCHARD_MINIGAME)
	if items.has(MergeBoard.BAKERY):
		games.append(BAKERY_MINIGAME)
	if items.has(MergeBoard.CAFE):
		games.append(CAFE_MINIGAME)
	if items.has(MergeBoard.BOAT_SHOP):
		games.append(BOAT_MINIGAME)
	if MergeGrand.any_open(MergeBoard.FESTIVAL):
		games.append_array(FESTIVAL_MINIGAMES)
	if MergeGrand.any_open(MergeBoard.HARVEST):
		games.append_array(HARVEST_MINIGAMES)
	if MergeGrand.any_open(MergeBoard.SKI_RESORT):
		games.append_array(RESORT_MINIGAMES)
	if MergeGrand.any_open(MergeBoard.SUMMER_ISLAND):
		games.append_array(SUMMER_MINIGAMES)
	if MergeGrand.any_open(MergeBoard.DESERT_EMPIRE):
		games.append_array(DESERT_MINIGAMES)
	if MergeGrand.any_open(MergeBoard.HAUNTED_MANOR):
		games.append_array(MANOR_MINIGAMES)
	if MergeGrand.any_open(MergeBoard.ANCIENT_CASTLE):
		games.append_array(CASTLE_MINIGAMES)
	if QuickPlayModal.is_unlocked(GameMode.Mode.FRENZY):
		games.append_array(TOURNAMENT_MINIGAMES)
	for first: int in GameShops.ALL:
		var mode := GameShops.mode_of(first)
		if SaveManager.is_game_kept(mode) or items.any(func(id: Variant) -> bool: return MergeBoard.line_of(int(id)) == MergeBoard.line_of(first)):
			games.append(mode)
	for id in items:
		if MergeBoard.is_fruit_shop(int(id)):
			games.append(FRUIT_MINIGAME)
			break
	return games


## A day's missions: random but the same for the same day, from kinds that make sense for the
## island right now (no forest missions without forests, no customer missions without a bush and
## a place for customers to go).
static func generate(day: String) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("missions-" + day)
	var kinds: Array = [PLAY_ANY, PLAY_MODE, SCORE_MODE, FRUIT_MERGES, MERGE_ITEMS]
	var items: Array = SaveManager.get_merge_items().values()
	if items.has(MergeBoard.FOREST):
		kinds.append(CLEAR_FOREST)
	if _has_customers(items):
		kinds.append(CUSTOMER_CASH)
	# Shuffle with the day's RNG so the set is stable for the day.
	for i in range(kinds.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var t: Variant = kinds[i]
		kinds[i] = kinds[j]
		kinds[j] = t
	var out: Array = []
	for kind in kinds.slice(0, COUNT):
		var m := {"type": kind, "goal": 1, "mode": -1, "progress": 0, "reward": int(REWARDS[kind]), "box": int(BOX_REWARDS.get(kind, 0)), "claimed": false}
		if kind == SCORE_MODE or kind == PLAY_MODE:
			var games := _open_games(items)
			m["mode"] = games[rng.randi_range(0, games.size() - 1)]
		if kind == SCORE_MODE:
			var goals: Array = SCORE_GOALS[m["mode"]]
			m["goal"] = int(goals[rng.randi_range(0, goals.size() - 1)])
		else:
			var goals: Array = GOALS[kind]
			m["goal"] = int(goals[rng.randi_range(0, goals.size() - 1)])
			if kind == CUSTOMER_CASH:
				m["goal"] = cash_goal(m["goal"])
		out.append(m)
	return out


static func is_complete(m: Dictionary) -> bool:
	return int(m.get("progress", 0)) >= int(m.get("goal", 1))


## Missions finished but not claimed yet (for the badge on the Missions button).
static func claimable_count() -> int:
	var n := 0
	for m in get_missions() + [get_ruby_mission()]:
		if is_complete(m) and not bool(m.get("claimed", false)):
			n += 1
	return n


## Adds progress to every mission of `kind` (and `mode`, when given). `best` sets progress to at
## least `amount` instead of adding (score missions). Returns the missions this just completed.
static func add(kind: String, amount: int, mode: int = -1, best: bool = false) -> Array:
	if amount <= 0:
		return []
	ensure_today()
	var data := SaveManager.get_daily_missions()
	var list: Array = data.get("list", [])
	var done: Array = []
	var changed := false
	for m in list + [data["ruby"]]:
		if String(m["type"]) != kind or is_complete(m):
			continue
		if int(m.get("mode", -1)) >= 0 and int(m["mode"]) != mode:
			continue
		var before := int(m["progress"])
		m["progress"] = mini(int(m["goal"]), maxi(before, amount) if best else before + amount)
		if int(m["progress"]) != before:
			changed = true
			if is_complete(m):
				done.append(m)
				_completed.append(describe(m))
	if changed:
		data["list"] = list
		SaveManager.set_daily_missions(data, kind == CUSTOMER_CASH and done.is_empty())
	return done


## What add(kind, ...) counted between two copies of the missions, for take_back.
static func counted_between(kind: String, before: Dictionary, after: Dictionary) -> Dictionary:
	var out := {"day": String(after.get("day", "")), "steps": {}}
	if String(before.get("day", "")) != out["day"]:
		return out
	var old := _all_in(before)
	var new := _all_in(after)
	for i in range(mini(old.size(), new.size())):
		var step := int(new[i]["progress"]) - int(old[i]["progress"])
		if String(new[i]["type"]) == kind and step > 0:
			out["steps"][i] = step
	return out


static func _all_in(data: Dictionary) -> Array:
	return data.get("list", []) + ([data["ruby"]] if data.has("ruby") else [])


## Whether take_back can: not once a reward was claimed for it.
static func can_take_back(counted: Dictionary) -> bool:
	var data := SaveManager.get_daily_missions()
	var all := _all_in(data)
	return String(data.get("day", "")) != counted["day"] or (counted["steps"] as Dictionary).keys().all(func(i: int) -> bool: return i < all.size() and not bool(all[i]["claimed"]))


## Undoes progress (see counted_between). Another day's missions never had it.
static func take_back(counted: Dictionary) -> void:
	var data := SaveManager.get_daily_missions()
	if String(data.get("day", "")) != counted["day"] or (counted["steps"] as Dictionary).is_empty():
		return
	var all := _all_in(data)
	for i in counted["steps"].keys():
		all[i]["progress"] = maxi(int(all[i]["progress"]) - int(counted["steps"][i]), 0)
	SaveManager.set_daily_missions(data)


## A mini-game run ended. Returns the missions it completed.
static func record_run(mode: int, score: int, fruit_merges: int = 0) -> Array:
	var done: Array = []
	done.append_array(add(PLAY_ANY, 1))
	done.append_array(add(PLAY_MODE, 1, mode))
	done.append_array(add(SCORE_MODE, score, mode, true))
	if mode != GameMode.Mode.SLASH:
		done.append_array(add(FRUIT_MERGES, fruit_merges))
	return done


## Pays a finished mission's reward. Returns the cash paid (0 if not claimable).
static func claim(index: int) -> int:
	ensure_today()
	var data := SaveManager.get_daily_missions()
	var list: Array = data.get("list", [])
	if index < 0 or index >= list.size():
		return 0
	var m: Dictionary = list[index]
	if not is_complete(m) or bool(m.get("claimed", false)):
		return 0
	m["claimed"] = true
	data["list"] = list
	SaveManager.set_daily_missions(data)
	var cash := cash_reward(m)
	SaveManager.add_cash(cash)
	SaveManager.add_xp(Levels.MISSION_XP)
	SaveManager.add_to_stash(reward_box(m))
	return cash


## Pays the finished ruby mission's rubies. Returns how many (0 if not claimable).
static func claim_ruby() -> int:
	ensure_today()
	var data := SaveManager.get_daily_missions()
	var m: Dictionary = data["ruby"]
	if not is_complete(m) or bool(m["claimed"]):
		return 0
	m["claimed"] = true
	SaveManager.set_daily_missions(data)
	SaveManager.add_rubies(int(m["rubies"]))
	SaveManager.add_xp(Levels.RUBY_MISSION_XP)
	return int(m["rubies"])


## What a mission pays: more on an island that earns more (see Economy.reward_scale).
static func cash_reward(m: Dictionary) -> int:
	return Economy.mission_cash(int(m["reward"]))


## The box a mission gives besides its cash (older saved missions give the smallest one).
static func reward_box(m: Dictionary) -> int:
	return MergeBoard.BOX + clampi(int(m.get("box", 0)), 0, MergeBoard.MAX_LEVEL)


## What the mission asks, in the current language.
static func describe(m: Dictionary) -> String:
	var goal := int(m.get("goal", 1))
	var game := GameMode.get_minigame_name(int(m.get("mode", 0)))
	match String(m.get("type", "")):
		PLAY_ANY:
			return Loc.t("mission.play_any", [goal])
		PLAY_MODE:
			return Loc.t("mission.play_mode", [goal, game])
		SCORE_MODE:
			return Loc.t("mission.score_mode", [UITheme.format_number(goal), game])
		FRUIT_MERGES:
			return Loc.t("mission.fruit_merges" if QuickPlayModal.is_unlocked(GameMode.Mode.FRENZY) else "mission.fruit_merges_drop", [goal])
		MERGE_ITEMS:
			return Loc.t("mission.merge_items", [goal])
		CLEAR_FOREST:
			return Loc.t("mission.clear_forest_1") if goal == 1 else Loc.t("mission.clear_forest", [goal])
		CUSTOMER_CASH:
			return Loc.t("mission.customer_cash", [UITheme.format_number(goal)])
	return ""


## Time left until tomorrow's missions, like "5h 12m".
static func time_left_text() -> String:
	var t := Time.get_time_dict_from_system()
	var left := 86400 - (int(t["hour"]) * 3600 + int(t["minute"]) * 60 + int(t["second"]))
	return "%dh %02dm" % [left / 3600, (left % 3600) / 60]
