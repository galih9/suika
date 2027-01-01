class_name MergeAway
extends RefCounted

## What the island did while nobody was looking (see AwayClock): an estimate worked out from the time that
## passed, not a replay of every cat. It goes by the real shops, bushes, walks, seats, customer limit and
## support items, and leans to the low side, so watching always pays at least as well.
## Ruby mines go on digging at full speed for as long as it takes to fill them (see RubyMine). Otherwise no rubies turn up
## while the player is away, and nothing counts towards the daily missions.

const SPREAD_STEPS := 24  # Rounds to work out how the customers spread over the shops.


## Pays for the time SaveManager has counted and moves the building sites along. Returns what happened, for
## the player to be told, or {} if no time has passed:
## {"offline": seconds away from the game, "earned", "wages", "broke", "sites": [see work_out], "rubies": dug up by mines}
static func settle(board: MergeBoard) -> Dictionary:
	var played := SaveManager.get_away_played()
	var offline := SaveManager.get_away_offline()
	var seconds := played + offline * Economy.AWAY_SPEED
	if seconds < 1.0:
		return {}
	var out := work_out(board, seconds, SaveManager.get_cash())
	var tips := tip_rates(board)
	out["rubies"] = board.work_mines(SaveManager.get_away_mining())
	# The cash, the building sites, the mines and the time used up are written in one go: a crash can't pay twice.
	for site in out["sites"]:
		SaveManager.set_grand_state(site["anchor"], site["state"], false)
	SaveManager.settle_away(int(out["earned"]) - int(out["wages"]))
	for site in out["sites"]:
		board.get_customers().get_grand().catch_up(site["item"], site["state"])
	for shop in tips.keys():
		_fill_jars(board, shop, floori(float(tips[shop]) * seconds))
	out["offline"] = offline
	out["seconds"] = seconds
	return out


## Coins a second that customers of each shop (by its anchor) leave for the Tip Jars.
static func tip_rates(board: MergeBoard) -> Dictionary:
	var out := {}
	for s in _busy_shops(board):
		out[s["at"]] = float(s["rate"]) * float(s["pay"]) * Economy.TIP_SHARE * Economy.AWAY_SHARE
	return out


## Coins that don't fit in the jars in range are lost, as always.
static func _fill_jars(board: MergeBoard, shop: Vector2i, coins: int) -> void:
	while coins > 0 and board.add_tips(shop, mini(coins, Economy.TIP_JAR_CAPACITY)) != MergeBoard.NO_CELL:
		coins -= Economy.TIP_JAR_CAPACITY


## What `seconds` at normal speed bring in, starting with `cash` in the wallet: {"earned", "wages", "broke"
## (work stopped because there was no cash for it), "sites": [{"item", "anchor", "id", "state", "opened"}]}.
## Only sites that got further are listed.
static func work_out(board: MergeBoard, seconds: float, cash: int) -> Dictionary:
	var rate := cash_rate(board)
	var sites: Array[Dictionary] = []
	for item: Sprite2D in board.get_item_sprites():
		var id := int(item.get_meta("level"))
		if MergeBoard.is_grand(id) and not MergeGrand.is_open(item) and board.get_customers().get_grand().can_reach(item):
			sites.append({"item": item, "anchor": board.anchor_of(item), "id": id, "state": MergeGrand.state_of(item).duplicate(), "opened": false, "moved": false})
	var earned := 0.0
	var wages := 0
	var broke := false
	var left := seconds
	while left > 0.0:
		var span := minf(left, Economy.WAGE_TIME)
		left -= span
		# Wages come first, out of what is there already.
		var wage := ceili(Economy.WORKER_WAGE * span / Economy.WAGE_TIME)
		for site in sites:
			var state: Dictionary = site["state"]
			if site["opened"] or int(state["hired"]) <= 0:
				continue
			var cats := mini(int(state["hired"]), (cash + floori(earned) - wages) / wage)
			broke = cats < int(state["hired"])
			if cats <= 0:
				continue
			wages += cats * wage
			site["moved"] = true
			state["work"] = float(state["work"]) + float(cats) * span
			if float(state["work"]) < MergeGrand.work_for(site["id"], int(state["phase"])):
				continue
			state["phase"] = int(state["phase"]) + 1
			state["work"] = 0.0
			if int(state["phase"]) >= MergeGrand.phase_count(site["id"]):
				state["hired"] = 0
				site["opened"] = true
				broke = false
				rate += visitor_rate(board, site["item"])
		earned += rate * span
	return {"earned": floori(earned), "wages": wages, "broke": broke, "sites": sites.filter(func(s: Dictionary) -> bool: return s["moved"])}


## Cash a second from every shop and open grand building.
static func cash_rate(board: MergeBoard) -> float:
	var rate := 0.0
	for item: Sprite2D in board.get_item_sprites():
		if MergeBoard.is_grand(int(item.get_meta("level"))) and MergeGrand.is_open(item):
			rate += visitor_rate(board, item)
	for s in _busy_shops(board):
		rate += float(s["rate"]) * float(s["pay"]) * Economy.AWAY_SHARE
	return rate


## Every shop but the grand buildings (see _shop), with the customers it serves a second as its "rate".
static func _busy_shops(board: MergeBoard) -> Array[Dictionary]:
	var cats := board.get_customers()
	var shops: Array[Dictionary] = []
	if cats._bushes().is_empty():
		return shops
	for item: Sprite2D in board.get_item_sprites():
		var id := int(item.get_meta("level"))
		if MergeBoard.is_shop(id) and not MergeBoard.is_grand(id):
			shops.append(_shop(board, item, id))

	# Customers pick a free seat, so a busy shop gets fewer of them: go round until it settles.
	var gap := cats.spawn_every()
	for i in range(SPREAD_STEPS):
		var total := 0.0
		for s in shops:
			total += float(s["draw"]) * float(s["free"])
		for s in shops:
			# (Cats come one gap after another, so a seat that gets free waits for the next one.)
			var most := float(s["seats"]) / (ceilf(float(s["busy"]) / gap + 0.1) * gap)
			s["rate"] = minf(float(s["draw"]) * float(s["free"]) / maxf(total, 0.001) / gap, most)
			var free := maxf(float(s["seats"]) - float(s["rate"]) * float(s["busy"]), 0.02)
			s["free"] = lerpf(float(s["free"]), free, 0.5)
	# No more cats than may be on the island at once, counting those on their way home.
	var around := 0.0
	for s in shops:
		around += float(s["rate"]) * (float(s["busy"]) + float(s["after"]))
	for s in shops:
		s["rate"] = float(s["rate"]) * minf(float(cats.customer_limit()) / maxf(around, 0.001), 1.0)
	return shops


## A shop as cash_rate needs it: how long a customer keeps its seat ("busy", from the moment it sets off),
## how long it is around after that, and what it pays on average.
static func _shop(board: MergeBoard, item: Sprite2D, id: int) -> Dictionary:
	var at := board.anchor_of(item)
	var seats := MergeCustomers.seats_for(id)
	var walk := _walk_time(board, item.position + MergeCustomers.seat_ground(seats[0]))
	var stay := MergeCustomers.TRAIN_TIME if MergeBoard.is_dojo(id) else MergeCustomers.DRINK_TIME
	return {
		"at": at, "seats": seats.size(), "free": float(seats.size()), "rate": 0.0,
		"draw": board.customer_weight(at),
		"busy": MergeCustomers.HOP_TIME + walk + stay / board.serve_speed(at),
		"after": walk + MergeCustomers.HOP_TIME + (0.0 if MergeBoard.is_dojo(id) else _rest_time(board)),
		"pay": MergeCustomers.pay_for(id) * board.juice_multiplier(at) * (1.0 + board.double_pay_chance(at)),
	}


## Cash a second from the visitors of an open grand building. (Without a bush there are none.)
static func visitor_rate(board: MergeBoard, item: Sprite2D) -> float:
	var cats := board.get_customers()
	var bushes := cats._bushes()
	if bushes.is_empty() or not cats.get_grand().can_reach(item):
		return 0.0
	var id := int(item.get_meta("level"))
	var at := board.anchor_of(item)
	var info: Dictionary = MergeGrand.BUILDINGS[id]
	var gate := item.position + cats.get_grand().entrance({"item": item, "home": cats._nearest(bushes, item.position).position})
	var every := Economy.FESTIVAL_VISITOR_EVERY / (1.0 + board.cat_tree_bonus(at))
	var inside := 2.0 * MergeGrand._iso(info["gate"]).distance_to(MergeGrand._iso(info["inside"])) / MergeCustomers.WALK_SPEED
	var busy := MergeCustomers.HOP_TIME + _walk_time(board, gate) + inside + Economy.FESTIVAL_VISIT_TIME / board.serve_speed(at)
	var visitors := minf(1.0 / every, float(cats.get_grand().spots_now(id).size()) / (busy + every * 0.5))
	return visitors * MergeCustomers.pay_for(id) * (1.0 + board.double_pay_chance(at)) * Economy.AWAY_SHARE


## Seconds from the bush nearest to `to` (board-local) to there.
static func _walk_time(board: MergeBoard, to: Vector2) -> float:
	var cats := board.get_customers()
	var from: Vector2 = cats._nearest(cats._bushes(), to).position + Vector2(0.0, MergeCustomers.HOP_LAND)
	var seconds := 0.0
	for stop in board.walk_route(from, to):
		seconds += from.distance_to(stop) / MergeCustomers.WALK_SPEED / board.walk_speed_at(from.lerp(stop, 0.5))
		from = stop
	return seconds


## How long customers stop somewhere on their way home, on average.
static func _rest_time(board: MergeBoard) -> float:
	var kinds := {}
	for item: Sprite2D in board.get_item_sprites():
		var id := int(item.get_meta("level"))
		if MergeCustomers.REST_SPOTS.has(id):
			if id == MergeBoard.RING_CENTER:
				if board.get_customers().get_rings().can_swim(item):
					kinds[id] = MergeRings.SWIM_TIME
				continue
			kinds[id] = MergeBoats.RIDE_TIME + MergeBoats.WAIT_FOR_FRIEND if id == MergeBoard.BOAT_SHOP else MergeCustomers.REST_TIME
	if kinds.is_empty():
		return 0.0
	var sum := 0.0
	for t in kinds.values():
		sum += float(t)
	return MergeCustomers.REST_CHANCE * (sum / float(kinds.size()) + MergeCustomers.REST_DETOUR / MergeCustomers.WALK_SPEED)
