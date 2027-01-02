extends Node

var _failures: Array[String] = []


## The tests change the real save as they go. The whole file is copied aside first and put back
## at the end, so a test that stops half-way can't leave the player's island or cash changed. If
## a run was killed before it could put it back, the copy from that run is kept (it's the real
## save) and restored this time.
const SAVE_BACKUP := "user://save_data.test_backup.cfg"


func _ready() -> void:
	if not FileAccess.file_exists(SAVE_BACKUP) and FileAccess.file_exists(SaveManager.SAVE_PATH):
		DirAccess.copy_absolute(ProjectSettings.globalize_path(SaveManager.SAVE_PATH), ProjectSettings.globalize_path(SAVE_BACKUP))
	call_deferred("_run_all")


func _restore_real_save() -> void:
	if FileAccess.file_exists(SAVE_BACKUP):
		DirAccess.copy_absolute(ProjectSettings.globalize_path(SAVE_BACKUP), ProjectSettings.globalize_path(SaveManager.SAVE_PATH))
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_BACKUP))


func _assert(cond: bool, msg: String) -> void:
	if not cond:
		_failures.append(msg)
		push_error("ASSERT FAILED: " + msg)


## Every test, in the order they run. To run only some of them, name them (with or without "_test_") on the
## command line: godot --headless res://tests/verify_runner.tscn -- --only=rubies,cloud_save
const TESTS: Array[String] = [
	"_test_scenes_load_and_instantiate",
	"_test_fruit_catalog_and_extension",
	"_test_sprite_assets_and_power_up_visuals",
	"_test_fruit_pool_reuse",
	"_test_game_board_merge_logic",
	"_test_spawn_progression_unlocks",
	"_test_spawn_phases_scale_with_progress",
	"_test_continuous_merge_sweep_and_clusters",
	"_test_dropper_input_and_no_teleport",
	"_test_no_stale_contact_teleport",
	"_test_danger_detector_rules",
	"_test_combo_splash_chance",
	"_test_music",
	"_test_edge_splatter_layout_and_edges",
	"_test_modes_and_save_manager",
	"_test_frenzy_sticky_property",
	"_test_frenzy_bomb_property",
	"_test_frenzy_nuclear_property",
	"_test_frenzy_concrete_property",
	"_test_frenzy_charged_property",
	"_test_frenzy_waves_and_obstacle_progression",
	"_test_frenzy_intro_modal",
	"_test_frenzy_low_gravity_property",
	"_test_frenzy_shadow_property",
	"_test_skin_system",
	"_test_ad_manager_and_banner_layout",
	"_test_localization_and_language_modal",
	"_test_splash_and_loading_config",
	"_test_start_guard",
	"_test_versioning",
	"_test_play_games_leaderboards",
	"_test_leaderboard_buttons",
	"_test_lumberjack_achievement",
	"_test_island_achievements",
	"_test_slash_mode",
	"_test_cash_store_and_merge_island",
	"_test_touch_scroll",
	"_test_store_tabs_and_merge_tutorial",
	"_test_daily_missions_and_random_challenges",
	"_test_forest_goal_popup",
	"_test_new_decorations_and_tester_tools",
	"_test_stash_and_box_rewards",
	"_test_shops_and_cardboard_box",
	"_test_bush_levels_and_looks",
	"_test_cat_walk_frames",
	"_test_cat_sitting",
	"_test_cat_stops",
	"_test_cat_fun_poses",
	"_test_cat_furniture",
	"_test_decorating_and_beauty",
	"_test_land_potions",
	"_test_sky_potions",
	"_test_weather_potions",
	"_test_rubies",
	"_test_ruby_mines",
	"_test_sand_cats",
	"_test_land_spells",
	"_test_night_lights",
	"_test_land_decorations",
	"_test_skewer_sizzle",
	"_test_juice_jumble",
	"_test_fruit_basket",
	"_test_cake_stack",
	"_test_cafe_rush",
	"_test_boat_dash",
	"_test_festival_games",
	"_test_protect_the_fruit",
	"_test_whack_a_rat",
	"_test_cheese_shop",
	"_test_fruit_farm",
	"_test_slide_and_sip",
	"_test_ice_cabin",
	"_test_patch_the_ice",
	"_test_build_the_igloo",
	"_test_ski_race",
	"_test_lucky_coco",
	"_test_coconut_stand",
	"_test_pyramid_tiles",
	"_test_hook_a_fish",
	"_test_fruit_shooter",
	"_test_cat_caravan",
	"_test_treasure_dig",
	"_test_ghost_light",
	"_test_haunted_labyrinth",
	"_test_purrfect_pour",
	"_test_potion_sort",
	"_test_quick_play",
	"_test_wide_screens",
	"_test_pier_and_boat_shop",
	"_test_fishing_dock",
	"_test_ring_center",
	"_test_grand_building",
	"_test_grand_rush",
	"_test_certificates",
	"_test_collection_book",
	"_test_harvest_market",
	"_test_ski_resort",
	"_test_summer_island",
	"_test_desert_empire",
	"_test_haunted_manor",
	"_test_ancient_castle",
	"_test_summer_tournament",
	"_test_record_shop",
	"_test_guitar_shop",
	"_test_guitar_shop",
	"_test_dance_studio",
	"_test_ski_shop",
	"_test_juice_bar",
	"_test_carnival_booth",
	"_test_desert_and_manor_shops",
	"_test_ice_workshop",
	"_test_simplify_mode",
	"_test_camera_only",
	"_test_away_earnings",
	"_test_reward_balance",
	"_test_levels",
	"_test_level_ups_on_the_island",
	"_test_next_goal",
	"_test_undo",
	"_test_customer_limit",
	"_test_reset_progress",
	"_test_cloud_save",
	"_test_showcase_island",
	"_test_big_island_saves_work",
]


func _chosen_tests() -> Array[String]:
	for arg in OS.get_cmdline_user_args():
		if not arg.begins_with("--only="):
			continue
		var out: Array[String] = []
		for part in arg.trim_prefix("--only=").split(",", false):
			var test := part if part.begins_with("_test_") else "_test_" + part
			_assert(TESTS.has(test), "There is no test called %s" % test)
			if TESTS.has(test):
				out.append(test)
		return out
	return TESTS


func _run_all() -> void:
	await get_tree().process_frame
	# The Merge Mode tutorial tops up cash when it starts: keep it out of the other tests.
	var tutorial_was_done := SaveManager.is_merge_tutorial_done()
	SaveManager.set_merge_tutorial_done(true)
	AwayClock.enabled = false  # Nor may the island earn between them.
	# Everything is open, except where a test says otherwise.
	_set_level(Levels.MOST)

	for test in _chosen_tests():
		SaveManager._certificates.clear()  # Scenes with a finished grand building hand some out.
		await call(test)
	SaveManager.set_merge_tutorial_done(tutorial_was_done)

	await get_tree().process_frame
	await get_tree().process_frame
	_restore_real_save()

	if _failures.is_empty():
		print("ALL CHECKS PASSED")
		get_tree().quit(0)
	else:
		printerr("FAILED CHECKS (%d):" % _failures.size())
		for f in _failures:
			printerr("  - " + f)
		get_tree().quit(1)


func _set_level(level: int) -> void:
	SaveManager._xp = Levels.xp_for(level)
	SaveManager._level_seen = level


## Skewer Sizzle (the Grill Stall's mini-game): the puzzle rules, then the scene playing them.
func _test_skewer_sizzle() -> void:
	var E := SkewerPuzzle.EMPTY
	var pz := SkewerPuzzle.new()
	pz.start_level(1, 4242)
	_assert(pz.pots.size() == SkewerPuzzle.pots_for(1) and pz.plates.size() == pz.pots.size(), "Level 1 must deal one tray per grill pot")
	var counts := {}
	var free := 0
	for p in range(pz.pots.size()):
		var pot: Array = pz.pots[p]
		_assert(not (pot[0] != E and pot[0] == pot[1] and pot[1] == pot[2]), "No pot may start as a finished triple")
		for f in pot:
			if int(f) == E:
				free += 1
			else:
				counts[int(f)] = int(counts.get(int(f), 0)) + 1
		for round in pz.plates[p]:
			for f in round:
				counts[int(f)] = int(counts.get(int(f), 0)) + 1
	_assert(free >= 2, "A new level must leave free slots to move into (got %d)" % free)
	for f in counts.keys():
		_assert(int(counts[f]) % 3 == 0, "Every skewer kind must come in threes (food %d: %d)" % [f, counts[f]])
	var pz2 := SkewerPuzzle.new()
	pz2.start_level(5, 7)
	_assert(pz2.pots.size() > pz.pots.size() and pz2.time_total < pz.time_total, "Later levels must have more pots and less time")
	for lvl in range(1, 12):
		_assert(SkewerPuzzle.time_for(lvl + 1) <= SkewerPuzzle.time_for(lvl), "Each level's timer must be no longer than the one before (level %d)" % lvl)
		_assert(SkewerPuzzle.gimmick_chance(lvl + 1) >= SkewerPuzzle.gimmick_chance(lvl), "Gimmicks must get likelier with the level (level %d)" % lvl)
	_assert(SkewerPuzzle.gimmicks_unlocked(1).is_empty() and SkewerPuzzle.new_gimmick(1) == -1, "Level 1 has no gimmicks")
	for g in range(SkewerPuzzle.GIMMICKS.size()):
		var lvl: int = SkewerPuzzle.GIMMICK_LEVELS[g]
		_assert(SkewerPuzzle.new_gimmick(lvl) == g and SkewerPuzzle.gimmicks_unlocked(lvl).has(g) and not SkewerPuzzle.gimmicks_unlocked(lvl - 1).has(g), "Level %d must bring in gimmick %d" % [lvl, g])
		var shown := false
		for sd in range(1, 6):
			var gp := SkewerPuzzle.new()
			gp.start_level(lvl, sd * 31)
			for p in range(gp.pots.size()):
				for s in range(SkewerPuzzle.POT_SLOTS):
					if gp.gimmick_at(p, s) == g:
						shown = true
					_assert(gp.gimmick_at(p, s) < 0 or SkewerPuzzle.gimmicks_unlocked(lvl).has(gp.gimmick_at(p, s)), "A level may only use gimmicks brought in so far")
		_assert(shown, "The level that brings in a gimmick must deal it")
	for lvl in range(1, 16):
		_assert(not SkewerPuzzle.gimmicks_unlocked(lvl).has(SkewerPuzzle.HEAVY), "Locked skewers must stay away until level 16 (level %d)" % lvl)
	# Heavy skewers never make a level unsolvable.
	for sd in range(1, 40):
		var hp := SkewerPuzzle.new()
		hp.start_level(16, sd)
		var per_food := {}
		for p in range(hp.pots.size()):
			var in_pot := 0
			for s in range(SkewerPuzzle.POT_SLOTS):
				if hp.gimmick_at(p, s) == SkewerPuzzle.HEAVY:
					in_pot += 1
					per_food[hp.food_at(p, s)] = int(per_food.get(hp.food_at(p, s), 0)) + 1
			_assert(in_pot <= 1, "A pot may hold one heavy skewer at most")
		_assert(hp.heavies_servable(), "Every heavy skewer in a deal must be servable (seed %d)" % sd)

	# Serving, refilling from the tray, combos and clearing.
	pz.pots = [[0, 0, E], [0, 1, 1], [2, 2, E], [1, E, E]]
	pz.plates = [[[3, 3, 3]], [], [], []]
	pz.score = 0
	pz.served = 0
	pz.time_left = 10.0
	_assert(not pz.can_move(0, 2, 1), "An empty slot can't be moved")
	_assert(not pz.can_move(1, 1, 1), "A skewer can't move into its own pot")
	var r := pz.move(1, 0, 0)
	_assert(r["ok"] and (r["served"] as Array) == [0] and pz.served == 1 and pz.score == SkewerPuzzle.SERVE_POINTS, "Three alike in a pot must be served")
	_assert((r["refilled"] as Array).has(0) and pz.pots[0] == [3, 3, 3] or pz.food_at(0, 2) == E, "An emptied pot must take the next round from its tray")
	_assert(pz.plates[0].is_empty(), "The tray round must leave the tray")
	pz.pots = [[E, E, E], [1, 1, E], [2, 2, E], [1, 2, E]]
	pz.plates = [[], [], [], []]
	pz.combo = 0
	var before := pz.score
	pz.move(3, 0, 1)
	_assert(pz.combo == 1, "A first serve starts the combo at 1")
	pz.tick(1.0)
	pz.move(3, 1, 2)
	_assert(pz.combo == 2 and pz.score - before >= SkewerPuzzle.SERVE_POINTS * 3, "A quick second serve must score double")
	_assert(pz.is_cleared(), "Empty pots and trays mean the level is cleared")
	pz.pots = [[0, 1, 2], [1, 2, 0], [2, 0, 1], [3, 3, 4]]
	_assert(pz.is_stuck(), "A full grill with nothing to serve is jammed")
	pz.time_left = 0.5
	_assert(pz.tick(1.0) and pz.time_left == 0.0, "The timer must run out")

	# Gimmicks (4 pots: pot 3 sits below pot 0).
	var gz := SkewerPuzzle.new()
	gz.start_level(8, 5)
	gz.pots = [[5, 1, 2], [E, E, E], [3, 3, 4], [E, E, E]]
	gz.plates = [[], [], [], []]
	gz.clear_gimmicks()
	gz.time_left = 30.0
	_assert(gz.set_gimmick(0, 0, SkewerPuzzle.JUMP) and gz.gimmick_fraction(0, 0) == 1.0, "A jumping skewer starts a full countdown")
	var hops: int = gz.tags[0][0]["hops"]
	_assert(hops >= 2, "On later levels jumping skewers have more than one hop in them")
	_assert(gz.tick_gimmicks(1.0, Vector2i(0, 0)).is_empty() and gz.gimmick_fraction(0, 0) == 1.0, "A held skewer's countdown must wait")
	var evs := gz.tick_gimmicks(60.0)
	_assert(evs.size() == 1 and evs[0]["type"] == "jump" and gz.food_at(0, 0) == E, "A jumping skewer must hop out when its countdown ends")
	var landed: Vector2i = evs[0]["moves"][0][1]
	_assert(landed.x != 0 and gz.food_at(landed.x, landed.y) == 5, "It must land in a free slot of another pot")
	_assert(gz.gimmick_at(landed.x, landed.y) == SkewerPuzzle.JUMP and gz.gimmick_fraction(landed.x, landed.y) == 1.0, "With hops left it counts down again")
	gz.pots = [[5, 1, 2], [E, E, E], [3, 3, 4], [E, 6, E]]
	gz.clear_gimmicks()
	gz.set_gimmick(0, 0, SkewerPuzzle.SHY)
	_assert(not gz.set_gimmick(3, 1, SkewerPuzzle.SHY), "Shy skewers need a pot below them")
	evs = gz.tick_gimmicks(60.0)
	_assert(evs.size() == 1 and evs[0]["type"] == "shy" and gz.food_at(3, 0) == 5 and gz.food_at(0, 0) == E, "A shy skewer must drop into the same slot of the pot below")
	_assert(gz.gimmick_at(3, 0) == -1, "On the bottom row a shy skewer calms down")
	gz.pots = [[5, 1, 2], [E, E, E], [3, 3, 4], [7, 6, E]]
	gz.clear_gimmicks()
	gz.set_gimmick(0, 0, SkewerPuzzle.SHY)
	_assert(gz.tick_gimmicks(60.0).is_empty() and gz.food_at(0, 0) == 5 and gz.gimmick_fraction(0, 0) == 1.0, "A shy skewer waits when the slot below is taken")
	gz.pots = [[5, 1, 2], [E, E, E], [3, 3, 4], [E, 6, E]]
	gz.clear_gimmicks()
	gz.set_gimmick(0, 0, SkewerPuzzle.BOMB)
	evs = gz.tick_gimmicks(60.0)
	_assert(evs.size() == 1 and evs[0]["type"] == "bomb" and (evs[0]["moves"] as Array).size() == 2, "A bomb must throw the other skewers out of its pot")
	_assert(gz.food_at(0, 0) == 5 and gz.food_at(0, 1) == E and gz.food_at(0, 2) == E and gz.gimmick_at(0, 0) == -1, "The bomb skewer stays put, its fuse spent")
	gz.pots = [[5, 1, 2], [E, E, E], [3, 3, 4], [5, 5, E]]
	gz.plates = [[], [], [], [[5, 5, 5]]]
	gz.clear_gimmicks()
	_assert(gz.set_gimmick(0, 0, SkewerPuzzle.HEAVY), "A skewer can be heavy")
	_assert(not gz.set_gimmick(0, 1, SkewerPuzzle.HEAVY), "Never two heavies in one pot")
	_assert(not gz.can_move(0, 0, 1), "A heavy skewer can't be moved")
	gz.set_gimmick(0, 2, SkewerPuzzle.BOMB)
	gz.tick_gimmicks(60.0)
	_assert(gz.food_at(0, 0) == 5 and gz.gimmick_at(0, 0) == SkewerPuzzle.HEAVY and gz.food_at(0, 1) == E, "A bomb can't move a heavy skewer")
	gz.move(0, 2, 1)
	gz.move(3, 0, 0)
	var srv := gz.move(3, 1, 0)
	_assert((srv["served"] as Array).has(0) and gz.food_at(0, 0) == E, "Bringing two partners serves a heavy skewer")
	# The dead end from kiki's level 5: a heavy squid whose third squid waits on the plate under
	# its own pot can never be served, so it must never be dealt.
	gz.pots = [[E, E, E], [7, 7, E], [E, E, E], [E, E, E]]
	gz.plates = [[], [[7, 1, 3]], [], []]
	gz.clear_gimmicks()
	_assert(not gz.set_gimmick(1, 1, SkewerPuzzle.HEAVY), "A heavy skewer whose partner is shut under it must not be dealt")
	gz.plates = [[[7, 1, 3]], [], [], []]
	_assert(gz.set_gimmick(1, 1, SkewerPuzzle.HEAVY), "With its partner on another plate it's fine")
	# Two heavies each waiting on a partner shut under the other: neither can go first.
	gz.pots = [[7, 1, E], [3, 3, E], [E, E, E], [E, E, E]]
	gz.plates = [[[3]], [[7, 7]], [], []]
	gz.clear_gimmicks()
	_assert(gz.set_gimmick(0, 0, SkewerPuzzle.HEAVY) and not gz.set_gimmick(1, 0, SkewerPuzzle.HEAVY), "Heavies may not lock each other's partners away")
	# The safety net: a board that dead-ends anyway gets its heavy lightened on the next settle.
	gz.tags[1][0] = {"kind": SkewerPuzzle.HEAVY, "t": 0.0, "t_max": 0.0, "hops": 0}
	_assert(not gz.heavies_servable(), "That board is a dead end")
	var fixed := gz.move(0, 1, 2)
	_assert(gz.heavies_servable() and (fixed.get("lightened", []) as Array).size() >= 1, "A dead end must be undone by lightening a heavy")
	# A jumping skewer won't hop out if the round coming up would fill the grill.
	gz.pots = [[1, 2, 3], [4, E, 5], [6, 7, 1], [5, E, E]]
	gz.plates = [[], [], [], [[2, 3, 4]]]
	gz.clear_gimmicks()
	gz.set_gimmick(3, 0, SkewerPuzzle.JUMP)
	_assert(gz.tick_gimmicks(60.0).is_empty() and gz.food_at(3, 0) == 5, "A gimmick must not jam the grill")

	# Sticky: calm until it's moved, then pulled back unless it's served in time.
	gz.pots = [[5, 1, 2], [E, E, 4], [3, 3, 4], [E, 6, E]]
	gz.plates = [[], [], [], []]
	gz.clear_gimmicks()
	gz.set_gimmick(0, 0, SkewerPuzzle.STICKY)
	_assert(gz.gimmick_fraction(0, 0) == -1.0 and gz.tick_gimmicks(60.0).is_empty() and gz.food_at(0, 0) == 5, "A sticky skewer must stay calm until it's moved")
	gz.move(0, 0, 1, 0)
	_assert(gz.gimmick_fraction(1, 0) == 1.0 and gz.sticky_home(1, 0) == Vector2i(0, 0), "Moving a sticky skewer must start its countdown")
	_assert(gz.tick_gimmicks(1.0).is_empty() and gz.food_at(1, 0) == 5, "It must stay while the countdown runs")
	evs = gz.tick_gimmicks(60.0)
	_assert(evs.size() == 1 and evs[0]["type"] == "sticky" and gz.food_at(0, 0) == 5 and gz.food_at(1, 0) == E, "A sticky skewer must go back to its slot when its countdown ends")
	_assert(gz.gimmick_at(0, 0) == SkewerPuzzle.STICKY and gz.gimmick_fraction(0, 0) == -1.0, "Back in place it's calm, and still sticky")
	gz.move(0, 0, 1, 0)
	gz.move(3, 1, 0, 0)
	evs = gz.tick_gimmicks(60.0)
	_assert(evs.size() == 1 and gz.food_at(0, 0) == 6 and gz.food_at(1, 0) == E and gz.count_food(5) == 1, "With its slot taken it must go to another free one")
	gz.pots = [[5, 1, 2], [1, 2, 3], [3, 3, 4], [E, 6, 4]]
	gz.clear_gimmicks()
	gz.set_gimmick(0, 0, SkewerPuzzle.STICKY)
	gz.move(0, 0, 3)
	gz.move(1, 0, 0)
	gz.pots[1][0] = 7
	_assert(gz.tick_gimmicks(60.0).is_empty() and gz.food_at(3, 0) == 5 and gz.gimmick_fraction(3, 0) == 1.0, "With no free slot at all it must wait another round")
	gz.pots = [[5, 1, 2], [5, 5, E], [E, E, E], [E, E, E]]
	gz.clear_gimmicks()
	gz.set_gimmick(0, 0, SkewerPuzzle.STICKY)
	_assert((gz.move(0, 0, 1)["served"] as Array) == [1] and gz.tick_gimmicks(60.0).is_empty(), "A sticky skewer served in time must not come back")
	gz.pots = [[5, 1, 2], [E, E, E], [E, E, E], [E, E, E]]
	gz.clear_gimmicks()
	gz.set_gimmick(0, 0, SkewerPuzzle.STICKY)
	gz.move(0, 0, 1)
	gz.move(1, 0, 0)
	_assert(gz.gimmick_fraction(0, 0) == -1.0, "Put back by hand it must be calm again")

	# The scene: drawing, moving a skewer, and paying out at the end.
	var tut_was_seen := SaveManager.is_skewer_tutorial_seen()
	SaveManager.set_skewer_tutorial_seen(false)
	var scene: Control = (load("res://scenes/skewer/skewer_game.tscn") as PackedScene).instantiate()
	get_tree().root.add_child(scene)
	await get_tree().process_frame
	_assert(scene.is_tutorial_open(), "The how-to card must open the first time Skewer Sizzle is played")
	var t_before: float = scene.puzzle.time_left
	scene._process(1.0)
	_assert(scene.puzzle.time_left == t_before, "The timer must wait while the how-to card is open")
	scene.close_tutorial()
	_assert(not scene.is_tutorial_open() and SaveManager.is_skewer_tutorial_seen(), "Closing the how-to card must remember it was seen")
	scene.start_run(99)
	await get_tree().process_frame
	_assert(not scene.is_tutorial_open(), "The how-to card must not open by itself once seen")
	scene._on_help_pressed()
	_assert(scene.is_tutorial_open(), "The help button must open the how-to card again")
	scene.close_tutorial()
	SaveManager.set_skewer_tutorial_seen(tut_was_seen)
	_assert(scene._pot_nodes.size() == SkewerPuzzle.pots_for(1), "The scene must draw one grill pot per pot")
	scene.puzzle.pots = [[0, 0, E], [0, 1, 1], [2, 2, E], [1, E, E]]
	scene.puzzle.plates = [[[3, 4, 5]], [[6]], [], []]
	scene._refresh_skewers()
	_assert(scene._skewer_nodes.size() == 8, "The scene must draw every skewer on the grill")
	var res: Dictionary = scene.try_move(1, 0, 0, -1)
	_assert(res["ok"] and scene.puzzle.served == 1 and scene._skewer_nodes.has(Vector2i(0, 0)), "Moving the third skewer in must serve and bring the tray's round up")
	# Gimmicks on screen: badges, heavy skewers refusing to lift, and a jump played out.
	scene.puzzle.pots = [[0, 1, 2], [E, E, E], [3, 0, 5], [0, E, E]]
	scene.puzzle.plates = [[], [], [], []]
	scene.puzzle.clear_gimmicks()
	scene.puzzle.set_gimmick(0, 0, SkewerPuzzle.HEAVY)
	scene.puzzle.set_gimmick(2, 0, SkewerPuzzle.JUMP)
	scene._refresh_skewers()
	_assert(scene._badges.size() == 2, "Every gimmick skewer must wear a badge")
	scene._pick(0, 0, scene.slot_position(0, 0))
	_assert(scene._held.is_empty(), "A heavy skewer can't be picked up")
	scene.puzzle.tags[2][0]["t"] = 0.05
	scene._process(0.1)
	_assert(scene.puzzle.food_at(2, 0) == E and not scene._skewer_nodes.has(Vector2i(2, 0)), "A jumping skewer must leave its slot on screen too")
	scene.puzzle.pots = [[0, 1, 2], [E, E, E], [3, 0, 5], [0, E, E]]
	scene.puzzle.clear_gimmicks()
	scene.puzzle.set_gimmick(0, 0, SkewerPuzzle.STICKY)
	scene._refresh_skewers()
	scene.try_move(0, 0, 1, 1)
	await get_tree().process_frame  # Paints the strand of goo.
	scene.puzzle.tags[1][1]["t"] = 0.05
	scene._process(0.1)
	_assert(scene._skewer_nodes.has(Vector2i(0, 0)) and not scene._skewer_nodes.has(Vector2i(1, 1)), "A sticky skewer must go back on screen too")
	var target: Vector2 = scene._board.position + scene.slot_position(3, 1) + Vector2(4.0, 4.0)
	_assert(scene.pot_at(target - scene._board.position) == 3, "pot_at must find the pot under a point")
	var cash := SaveManager.get_cash()
	var score: int = scene.puzzle.score
	scene.puzzle.time_left = 0.01
	scene._process(0.1)
	_assert(scene.is_over() and scene._over_layer.visible, "Running out of time must end the run and show the summary")
	_assert(SaveManager.get_cash() == cash + Economy.cash_for_run(score), "A Skewer Sizzle run must pay cash")
	_assert(SaveManager.get_high_score(GameMode.Mode.SKEWER) >= score, "The run must count for the Skewer Sizzle best")
	# A level that brings in a gimmick explains it the first time, with the timer paused.
	var seen_mask := SaveManager.get_skewer_gimmicks_seen()
	SaveManager.set_skewer_gimmicks_seen(0)
	scene._over = false
	scene._over_layer.visible = false
	scene._start_level(2, 77)
	_assert(scene.is_gimmick_card_open() and scene.is_paused(), "Level 2 must introduce the jumping skewer on a card")
	var t2: float = scene.puzzle.time_left
	scene._process(1.0)
	_assert(scene.puzzle.time_left == t2, "The timer must wait while the gimmick card is open")
	scene.close_gimmick_card()
	_assert(SaveManager.is_skewer_gimmick_seen(SkewerPuzzle.JUMP) and not scene.is_paused(), "Closing the card must remember the gimmick")
	scene._start_level(2, 78)
	_assert(not scene.is_gimmick_card_open(), "A gimmick already explained doesn't open the card again")
	SaveManager.set_skewer_gimmicks_seen(seen_mask)
	scene.queue_free()
	await get_tree().process_frame

	# A forest challenge played as Skewer Sizzle: the target shows, and beating it clears the forest.
	var island := SaveManager.get_merge_items()
	var forest_cell := Vector2i(40, 40)
	var with_forest := island.duplicate()
	with_forest[forest_cell] = MergeBoard.FOREST
	SaveManager.set_merge_items(with_forest)
	SceneManager.forest_challenge = {"cell": forest_cell, "target": 50, "mode": GameMode.Mode.SKEWER}
	var ch: Control = (load("res://scenes/skewer/skewer_game.tscn") as PackedScene).instantiate()
	get_tree().root.add_child(ch)
	await get_tree().process_frame
	_assert(ch._goal_label.visible, "A forest challenge must show its target")
	if ch.is_tutorial_open():
		ch._tutorial_layer.visible = false
	ch.puzzle.score = 60
	ch.puzzle.time_left = 0.01
	ch._process(0.1)
	_assert(not SaveManager.get_merge_items().has(forest_cell) and SceneManager.forest_challenge.is_empty() and bool(SceneManager.forest_result.get("won", false)), "Beating the target in Skewer Sizzle must clear the forest")
	ch.queue_free()
	await get_tree().process_frame
	SceneManager.forest_result = {}
	SaveManager.set_merge_items(island)

	# Skewer missions only show up once there's a Grill Stall to play at.
	var saw_skewer := false
	SaveManager.set_merge_items({Vector2i(0, 0): MergeBoard.GRILL, Vector2i(3, 3): MergeBoard.BUSH})
	for d in range(60):
		for m in DailyMissions.generate("2027-01-%02d" % (d % 28 + 1) + str(d)):
			if int(m["mode"]) == GameMode.Mode.SKEWER:
				saw_skewer = true
	_assert(saw_skewer, "With a Grill Stall, daily missions must sometimes ask for Skewer Sizzle")
	SaveManager.set_merge_items({Vector2i(3, 3): MergeBoard.BUSH})
	for d in range(60):
		for m in DailyMissions.generate("2027-02-%02d" % (d % 28 + 1) + str(d)):
			_assert(int(m["mode"]) != GameMode.Mode.SKEWER, "Without a Grill Stall, no mission may ask for Skewer Sizzle")
	SaveManager.set_merge_items(island)


## Settings > Reset progress wipes everything but language and sound. Runs on a backup of the
## real save, which is put back afterwards.
## A lineless Juice Jumble board for tests: kind (x + 2y) % 5, kinds 0..4 dealt.
func _jumble_base(jb: JumbleBoard) -> void:
	jb.kinds.assign([0, 1, 2, 3, 4])
	jb.blenders.clear()
	jb.cols = 7
	jb.rows = 8
	jb.wet.clear()
	jb.wet_count = 0
	jb.grid.resize(jb.cols * jb.rows)
	for y in range(jb.rows):
		for x in range(jb.cols):
			jb.set_at(Vector2i(x, y), (x + 2 * y) % 5)


func _test_juice_jumble() -> void:
	var jb := JumbleBoard.new()
	jb.start_level(1, 777)
	_assert(jb.cols == 4 and jb.rows == 4 and jb.kinds.size() == JumbleBoard.kinds_for(1) and jb.grid.size() == 16, "Level 1 must deal a full 4x4 board of its fruit kinds")
	_assert(jb.wet_count == 0 and not jb.wet.has(true) and not jb.is_level_done(), "Every tile must start dry")
	_assert(jb._find_groups().is_empty() and not jb.find_move().is_empty(), "A new board must have no lines and at least one move")
	for k in jb.grid:
		_assert(jb.kinds.has(k), "Only the level's fruit kinds may be dealt")
	var jb5 := JumbleBoard.new()
	jb5.start_level(5, 3)
	_assert(jb5.kinds.size() > jb.kinds.size() and jb5.cols == 8 and jb5.time_total > jb.time_total, "Later levels must bring a bigger board, more kinds and more time")
	_assert(JumbleBoard.size_for(6) == 9 and JumbleBoard.size_for(12) == 9, "Boards must stop growing at 9x9")
	_assert(JumbleBoard.time_for(7) < JumbleBoard.time_for(6) and JumbleBoard.time_for(8) < JumbleBoard.time_for(7) and JumbleBoard.time_for(40) == JumbleBoard.TIME_MIN, "Past 9x9 the timer must keep getting shorter")
	_assert(not jb.swap(Vector2i(0, 0), Vector2i(2, 0))["ok"], "Only neighbours can swap")

	# A swap that lines up three: squeezed, refilled, scored.
	_jumble_base(jb)
	jb.score = 0
	_assert(jb._find_groups().is_empty(), "The test board must start with no lines")
	var before := jb.grid.duplicate()
	var dud: Dictionary = jb.swap(Vector2i(5, 5), Vector2i(5, 6))
	_assert(not dud["ok"] and jb.grid == before, "A swap that makes no line must be undone")
	jb.set_at(Vector2i(0, 0), 10)
	jb.set_at(Vector2i(1, 0), 10)
	jb.set_at(Vector2i(2, 1), 10)
	var r: Dictionary = jb.swap(Vector2i(2, 0), Vector2i(2, 1))
	_assert(r["ok"] and not (r["steps"] as Array).is_empty(), "Lining up three must work")
	var first: Dictionary = r["steps"][0]
	_assert((first["groups"] as Array).size() == 1 and int(first["groups"][0]["kind"]) == 10 and (first["cleared"] as Dictionary).size() == 3, "The three in line must be squeezed")
	_assert(jb.squeezed >= 3 and jb.score > 0 and jb.score == int(r["points"]), "Squeezing must score")
	_assert(jb.is_wet(Vector2i(0, 0)) and jb.is_wet(Vector2i(1, 0)) and jb.is_wet(Vector2i(2, 0)) and (first["wetted"] as Array).size() == 3, "The squeezed tiles must turn wet")
	_assert(not jb.is_wet(Vector2i(6, 7)) and jb.wet_count >= 3, "Tiles nothing was squeezed on must stay dry")
	jb._reshuffle()
	_assert(jb.is_wet(Vector2i(0, 0)) and jb.is_wet(Vector2i(2, 0)), "Wet tiles must stay wet through a reshuffle")

	# Soaking the last dry tiles clears the level.
	_jumble_base(jb)
	jb.wet.resize(jb.cols * jb.rows)
	jb.wet.fill(true)
	for c in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0)]:
		jb.wet[c.y * jb.cols + c.x] = false
	jb.wet_count = jb.total_tiles() - 3
	jb.set_at(Vector2i(0, 0), 10)
	jb.set_at(Vector2i(1, 0), 10)
	jb.set_at(Vector2i(2, 1), 10)
	_assert(not jb.is_level_done(), "A level isn't done while a tile is dry")
	jb.swap(Vector2i(2, 0), Vector2i(2, 1))
	_assert(jb.is_level_done(), "Wetting every tile must clear the level")
	_assert(not jb.grid.has(JumbleBoard.EMPTY) and jb._find_groups().is_empty(), "The board must be refilled and settled after a swap")

	# Four in a line leaves a Blender; a Blender squeezed in a line blasts its row and column.
	_jumble_base(jb)
	for c in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(3, 0), Vector2i(2, 1)]:
		jb.set_at(c, 10)
	r = jb.swap(Vector2i(2, 0), Vector2i(2, 1))
	# (Checked on the first step: a refill cascade may set the new Blender off straight away.)
	_assert(r["ok"] and (r["steps"][0]["made"] as Array) == [Vector2i(2, 0)], "Four in a line must leave a Blender on the swapped tile")
	_jumble_base(jb)
	jb.blenders[Vector2i(3, 4)] = true
	for c in [Vector2i(1, 4), Vector2i(3, 4), Vector2i(2, 3)]:
		jb.set_at(c, 11)
	r = jb.swap(Vector2i(2, 3), Vector2i(2, 4))
	first = r["steps"][0]
	_assert((first["blasts"] as Array).has(Vector2i(3, 4)) and (first["cleared"] as Dictionary).size() >= jb.cols + jb.rows - 1, "A Blender must squeeze its whole row and column")
	_assert(not jb.blenders.has(Vector2i(3, 4)), "A Blender is used up when it goes off")

	jb._reshuffle()
	_assert(jb._find_groups().is_empty() and not jb.find_move().is_empty(), "A reshuffle must leave no lines and a move to make")
	jb.time_left = 0.5
	_assert(jb.tick(1.0) and jb.time_left == 0.0, "The timer must run out")

	# The scene: drawing, a swap with its splash, and paying out at the end.
	_assert(JumbleBoard.new().at(Vector2i(0, 0)) == JumbleBoard.EMPTY, "An undealt Juice Jumble board must read as empty, not crash")
	var early: Control = (load("res://scenes/jumble/jumble_game.tscn") as PackedScene).instantiate()
	early.set_meta("instant", true)
	get_tree().root.add_child(early)
	var first_tile: Node = early._tiles[Vector2i(0, 0)]
	early.puzzle = JumbleBoard.new()
	AdManager.banner_height_changed.emit(50)  # Banner news before the board is dealt (from the island).
	_assert(early._tiles[Vector2i(0, 0)] == first_tile, "A relayout before the deal must not redraw tiles from an empty board")
	early.queue_free()
	await get_tree().process_frame
	var tut_was_seen := SaveManager.is_jumble_tutorial_seen()
	SaveManager.set_jumble_tutorial_seen(false)
	var scene: Control = (load("res://scenes/jumble/jumble_game.tscn") as PackedScene).instantiate()
	scene.set_meta("instant", true)
	get_tree().root.add_child(scene)
	await get_tree().process_frame
	_assert(scene.is_tutorial_open(), "The how-to card must open the first time Juice Jumble is played")
	var t_before: float = scene.puzzle.time_left
	scene._process(1.0)
	_assert(scene.puzzle.time_left == t_before, "The timer must wait while the how-to card is open")
	scene.close_tutorial()
	_assert(not scene.is_tutorial_open() and SaveManager.is_jumble_tutorial_seen(), "Closing the how-to card must remember it was seen")
	scene.start_run(99)
	await get_tree().process_frame
	_assert(not scene.is_tutorial_open(), "The how-to card must not open by itself once seen")
	scene._on_help_pressed()
	_assert(scene.is_tutorial_open(), "The help button must open the how-to card again")
	scene.close_tutorial()
	SaveManager.set_jumble_tutorial_seen(tut_was_seen)
	_assert(scene._tiles.size() == 16 and scene._cell_nodes.size() == 16, "The scene must draw a 4x4 board on level 1")
	_jumble_base(scene.puzzle)
	scene.puzzle.blenders[Vector2i(3, 4)] = true
	for c in [Vector2i(1, 4), Vector2i(3, 4), Vector2i(2, 3)]:
		scene.puzzle.set_at(c, 11)
	scene._layout()
	var cell: Vector2i = scene.cell_at(scene._tiles_layer.position + scene.cell_position(Vector2i(4, 5)) + Vector2(3.0, 3.0))
	_assert(cell == Vector2i(4, 5), "cell_at must find the cell under a point")
	var sres: Dictionary = await scene.play_swap(Vector2i(2, 3), Vector2i(2, 4))
	_assert(sres["ok"] and scene.puzzle.score > 0, "Swapping in the scene must squeeze the line")
	_assert(not scene._splatter._splats.is_empty(), "A Blender blast must splash juice in from the screen edges")
	var stained := 0
	for c in scene._cell_nodes.keys():
		if (scene._cell_nodes[c].get_node("Stain") as CanvasItem).visible == scene.puzzle.is_wet(c):
			stained += 1
	_assert(scene.puzzle.wet_count > 0 and stained == scene.puzzle.total_tiles(), "Squeezed tiles must show wet, the rest dry")
	var drawn := 0
	for c in scene._tiles.keys():
		if is_instance_valid(scene._tiles[c]) and int(scene._tiles[c].get_meta("kind")) == scene.puzzle.at(c):
			drawn += 1
	_assert(drawn == scene.puzzle.total_tiles(), "After a swap every tile must show the puzzle's fruit")
	scene.puzzle.wet_count = scene.puzzle.total_tiles()
	scene._level_cleared()
	_assert(scene.puzzle.level == 2 and scene.puzzle.cols == 5 and scene._cell_nodes.size() == 25 and scene.puzzle.wet_count == 0, "A soaked board must move on to a bigger, dry one")
	var cash := SaveManager.get_cash()
	var score: int = scene.puzzle.score
	scene.puzzle.time_left = 0.01
	scene._process(0.1)
	_assert(scene.is_over() and scene._over_layer.visible, "Running out of time must end the run and show the summary")
	_assert(SaveManager.get_cash() == cash + Economy.cash_for_run(score), "A Juice Jumble run must pay cash")
	_assert(SaveManager.get_high_score(GameMode.Mode.JUMBLE) >= score, "The run must count for the Juice Jumble best")
	scene.queue_free()
	await get_tree().process_frame

	# A forest challenge played as Juice Jumble: the target shows, and beating it clears the forest.
	_assert(Economy.FOREST_CHALLENGE_MODES.has(GameMode.Mode.JUMBLE) and MergeBoard.challenge_scene(GameMode.Mode.JUMBLE) == SceneManager.JUMBLE_SCENE, "Forests must sometimes ask for Juice Jumble")
	_assert(GameMode.get_minigame_name(GameMode.Mode.JUMBLE) == Loc.t("minigame.5"), "Juice Jumble needs its mini-game name")
	var island := SaveManager.get_merge_items()
	var forest_cell := Vector2i(40, 40)
	var with_forest := island.duplicate()
	with_forest[forest_cell] = MergeBoard.FOREST
	SaveManager.set_merge_items(with_forest)
	SceneManager.forest_challenge = {"cell": forest_cell, "target": 50, "mode": GameMode.Mode.JUMBLE}
	var ch: Control = (load("res://scenes/jumble/jumble_game.tscn") as PackedScene).instantiate()
	ch.set_meta("instant", true)
	get_tree().root.add_child(ch)
	await get_tree().process_frame
	_assert(ch._challenge_label.visible, "A forest challenge must show its target")
	if ch.is_tutorial_open():
		ch._tutorial_layer.visible = false
	ch.puzzle.score = 60
	ch.puzzle.time_left = 0.01
	ch._process(0.1)
	_assert(not SaveManager.get_merge_items().has(forest_cell) and SceneManager.forest_challenge.is_empty() and bool(SceneManager.forest_result.get("won", false)), "Beating the target in Juice Jumble must clear the forest")
	ch.queue_free()
	await get_tree().process_frame
	SceneManager.forest_result = {}
	SaveManager.set_merge_items(island)

	# Juice Jumble missions only show up once there's a Fruit Shop to play at.
	var saw := false
	SaveManager.set_merge_items({Vector2i(0, 0): MergeBoard.FRUIT_SHOP + 1, Vector2i(3, 3): MergeBoard.BUSH})
	for d in range(60):
		for m in DailyMissions.generate("2027-02-%02d" % (d % 28 + 1) + str(d)):
			if int(m["mode"]) == GameMode.Mode.JUMBLE:
				saw = true
	_assert(saw, "With a Fruit Shop, daily missions must sometimes ask for Juice Jumble")
	SaveManager.set_merge_items({Vector2i(3, 3): MergeBoard.BUSH})
	saw = false
	for d in range(60):
		for m in DailyMissions.generate("2027-02-%02d" % (d % 28 + 1) + str(d)):
			if int(m["mode"]) == GameMode.Mode.JUMBLE:
				saw = true
	_assert(not saw, "Without a Fruit Shop, no mission may ask for Juice Jumble")
	SaveManager.set_merge_items(island)


## Fruit Basket (scripts/basket, scenes/basket) and the Apple Orchard that opens it.
func _basket_scene() -> Control:
	var scene: Control = (load("res://scenes/basket/basket_game.tscn") as PackedScene).instantiate()
	scene.set_meta("instant", true)
	get_tree().root.add_child(scene)
	return scene


## Plays on until something other than a new drop happens, with the basket at x.
func _basket_until(game: BasketRound, x: float) -> Dictionary:
	game._wait = 999.0
	for i in range(400):
		for e in game.tick(0.02, x):
			if e["type"] != "drop":
				return e
	return {}


func _test_fruit_basket() -> void:
	# Rules: catches score, misses and caught bombs cost one of 3 hearts, dodged bombs are free.
	var game := BasketRound.new(7)
	game.set_field(60.0, 660.0, 200.0, 900.0, 1040.0)
	_assert(game.hearts == 3, "Fruit Basket must start with 3 hearts")
	game.add_item(false, 300.0, 400.0)
	_assert(_basket_until(game, 320.0).get("type") == "catch" and game.score == 10 and game.hearts == 3, "A fruit in the basket must score 10")
	game.add_item(true, 300.0, 400.0)
	_assert(_basket_until(game, 500.0).get("type") == "dud" and game.hearts == 3 and game.streak == 1, "A dodged bomb must cost nothing")
	game.add_item(false, 300.0, 400.0)
	_assert(_basket_until(game, 500.0).get("type") == "miss" and game.hearts == 2 and game.streak == 0, "A missed fruit must cost a heart and the streak")
	game.add_item(true, 300.0, 400.0)
	_assert(_basket_until(game, 300.0).get("type") == "boom" and game.hearts == 1, "A caught bomb must cost a heart")
	game.streak = 10
	_assert(game.fruit_points() == 14, "A long streak must make fruit worth more")
	game.add_item(false, 300.0, 400.0)
	_basket_until(game, 600.0)
	_assert(game.is_over() and game.tick(1.0, 300.0).is_empty(), "The last heart must end the run")
	# What falls is always inside the field, bombs come later, and everything gets faster.
	var long := BasketRound.new(11)
	long.set_field(60.0, 660.0, 200.0, 900.0, 1040.0)
	var bombs := 0
	var first_speed := 0.0
	var last_speed := 0.0
	for i in range(6000):
		long.hearts = 3
		for e in long.tick(0.02, -5000.0):
			if e["type"] == "drop":
				var item: Dictionary = e["item"]
				_assert(float(item["x"]) >= 60.0 and float(item["x"]) <= 660.0, "Everything must fall inside the field")
				if bool(item["bomb"]):
					bombs += 1
					_assert(long.dropped > BasketRound.NO_BOMBS, "The first drops must all be fruit")
				if first_speed == 0.0:
					first_speed = float(item["speed"])
				last_speed = float(item["speed"])
	_assert(bombs > 10 and last_speed > first_speed * 1.8, "Bombs must fall too, and the game must speed up")

	# The scene: how-to card, moving, a catch, hearts, the summary.
	var seen := SaveManager.is_basket_tutorial_seen()
	SaveManager.set_basket_tutorial_seen(false)
	var scene := _basket_scene()
	await get_tree().process_frame
	_assert(scene.is_tutorial_open(), "The how-to card must open the first time Fruit Basket is played")
	scene._process(1.0)
	_assert(scene.game.time == 0.0, "Nothing may fall while the how-to card is open")
	scene.close_tutorial()
	_assert(SaveManager.is_basket_tutorial_seen(), "Closing the how-to card must remember it was seen")
	scene.start_run(5)
	scene.set_process(false)
	_assert(not scene.is_tutorial_open(), "The how-to card must not open by itself once seen")
	scene.move_to(-900.0)
	scene._move_cat(2.0)
	_assert(is_equal_approx(scene._cat_x, scene._field_left), "The cat must stop at the edge of the field")
	scene.move_to(scene._field_right - 80.0)
	scene._move_cat(2.0)
	_assert(is_equal_approx(scene._cat_x, scene._field_right - 80.0), "The cat must go where the finger is")
	scene.game._wait = 0.0
	scene._process(0.01)
	_assert(scene._sprites.size() == 1, "What falls must be drawn")
	scene.game._wait = 999.0
	scene.move_to(float(scene.game.items[0]["x"]))
	for i in range(300):
		scene._process(0.02)
	_assert(scene.game.caught == 1 and scene._sprites.is_empty(), "Standing under the fruit must catch it")
	scene.game.add_item(false, scene._field_left, 400.0)
	scene._play_event({"type": "drop", "item": scene.game.items[0]})
	scene.move_to(scene._field_right)
	for i in range(300):
		scene._process(0.02)
	_assert(scene.game.hearts == 2 and scene._hearts[2].modulate != UITheme.DANGER_RED and scene._hearts[1].modulate == UITheme.DANGER_RED, "A missed fruit must grey out one heart")
	var cash := SaveManager.get_cash()
	scene.game.score = 400
	scene.game.hearts = 0
	scene._process(0.02)
	_assert(scene.is_over() and scene._over_layer.visible, "Losing the last heart must end the run and show the summary")
	_assert(SaveManager.get_cash() == cash + Economy.cash_for_run(400), "A Fruit Basket run must pay cash")
	_assert(SaveManager.get_high_score(GameMode.Mode.BASKET) >= 400, "The run must count for the Fruit Basket best")
	scene._on_again_pressed()
	_assert(not scene.is_over() and scene.game.hearts == 3 and scene.game.score == 0, "Play Again must start a fresh run")
	scene.queue_free()
	await get_tree().process_frame

	# Forest challenge.
	_assert(Economy.FOREST_CHALLENGE_MODES.has(GameMode.Mode.BASKET) and Economy.FOREST_CHALLENGE_TARGETS.has(GameMode.Mode.BASKET) and MergeBoard.challenge_scene(GameMode.Mode.BASKET) == SceneManager.BASKET_SCENE, "Forests must sometimes ask for Fruit Basket")
	_assert(GameMode.get_minigame_name(GameMode.Mode.BASKET) == Loc.t("minigame.6"), "Fruit Basket needs its mini-game name")
	var island := SaveManager.get_merge_items()
	var forest_cell := Vector2i(40, 40)
	var with_forest := island.duplicate()
	with_forest[forest_cell] = MergeBoard.FOREST
	SaveManager.set_merge_items(with_forest)
	SceneManager.forest_challenge = {"cell": forest_cell, "target": 50, "mode": GameMode.Mode.BASKET}
	var ch := _basket_scene()
	await get_tree().process_frame
	_assert(ch._challenge_label.visible, "A forest challenge must show its target")
	ch.game.score = 60
	ch.game.hearts = 0
	ch._process(0.02)
	_assert(not SaveManager.get_merge_items().has(forest_cell) and SceneManager.forest_challenge.is_empty() and bool(SceneManager.forest_result.get("won", false)), "Beating the target in Fruit Basket must clear the forest")
	ch.queue_free()
	await get_tree().process_frame
	SceneManager.forest_result = {}

	# The Apple Orchard: 2x2, one tier, sold in the Store, opens Fruit Basket and its missions.
	var id := MergeBoard.ORCHARD
	_assert(MergeBoard.item_size(id) == 2 and MergeBoard.is_max_tier(id), "The Apple Orchard must be 2x2 with a single tier")
	_assert(Economy.STORE_ITEMS.has(id) and Economy.item_price(id) > 0, "The Store must sell the Apple Orchard")
	_assert(MergeCustomers.seats_for(id).size() == 4, "An Apple Orchard must have room for 4 cats")
	for owned in [true, false]:
		SaveManager.set_merge_items({Vector2i(0, 0): id if owned else MergeBoard.BOX, Vector2i(3, 3): MergeBoard.BUSH})
		_assert(QuickPlayModal.is_unlocked(GameMode.Mode.BASKET) == owned, "Fruit Basket must be in Quick Play only with an Apple Orchard")
		var saw := false
		for d in range(80):
			for m in DailyMissions.generate("2027-02-%02d" % (d % 28 + 1) + str(d)):
				if int(m["mode"]) == GameMode.Mode.BASKET:
					saw = true
		_assert(saw == owned, "Fruit Basket missions must only come up with an Apple Orchard")
	# Four cats visit at once, catch three apples each in its basket and eat one.
	for idle in range(2):
		var steps := {}
		for i in range(140):
			var pose := MergeCustomers.orchard_pose(0.05 * float(i), idle, false)
			var sheet: Texture2D = pose[0]
			_assert(int(pose[1]) >= 0 and int(pose[1]) < sheet.get_width() / 24, "Every orchard pose must exist in its sheet")
			if sheet == MergeCustomers.ORCHARD_CATS:
				steps[int(pose[1])] = true
				_assert(int(pose[2]) < MergeCustomers.ORCHARD_PROP_COLUMNS, "A falling apple must exist in its sheet")
		_assert(steps.has(MergeCustomers.CATCH_GOT + 4) and steps.has(MergeCustomers.CATCH_GOT + 8), "The basket must fill up as apples land in it")
	SaveManager.set_merge_items({Vector2i(3, 3): id, Vector2i(0, 7): MergeBoard.BUSH})
	var home: Control = (load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	get_tree().root.add_child(home)
	await get_tree().process_frame
	var crowd: MergeCustomers = home._board.get_customers()
	crowd.set_process(false)
	var guests := 0
	for i in range(8):
		if crowd.try_spawn():
			guests += 1
	_assert(guests == 4, "An Apple Orchard must take 4 cats at a time (got %d)" % guests)
	var before := SaveManager.get_cash()
	for i in range(900):
		crowd.step(0.05)
	_assert(SaveManager.get_cash() >= before + 4 * MergeCustomers.pay_for(id), "Orchard cats must pay for their apples")
	home._on_item_tapped(id, Vector2.ZERO, Vector2i(3, 3))
	_assert(home._juice_modal.is_open() and home._play_item == id, "Tapping an Apple Orchard must open the play popup")
	_assert(home._juice_modal._body_label.text == Loc.t("orchard.prompt"), "The Apple Orchard popup must offer Fruit Basket only")
	home.queue_free()
	await get_tree().process_frame
	SaveManager.set_merge_items(island)
	SaveManager.set_basket_tutorial_seen(seen)


## Cake Stack (scripts/cake, scenes/cake) and the Bakery that opens it.
func _cake_scene() -> Control:
	var scene: Control = (load("res://scenes/cake/cake_game.tscn") as PackedScene).instantiate()
	scene.set_meta("instant", true)
	get_tree().root.add_child(scene)
	return scene


## Drops the sliding layer this far off the one below.
func _cake_drop(game: CakeStack, off: int) -> Dictionary:
	game.moving["x"] = float(int(game.top()["x"]) + off)
	return game.drop()


func _test_cake_stack() -> void:
	# Rules: the overhang is cut off, a perfect drop loses nothing, a miss ends the run.
	var game := CakeStack.new(3)
	var full := CakeStack.BASE_W
	_assert(game.layers.size() == 1 and int(game.top()["w"]) == full and game.height == 0, "Cake Stack must start with one full layer on the stand")
	var e := _cake_drop(game, 10)
	_assert(e["type"] == "cut" and int(e["layer"]["w"]) == full - 10 and int(e["scrap"]["w"]) == 10 and int(e["side"]) == 1, "What hangs over on the right must be cut off")
	_assert(int(e["layer"]["x"]) == -full / 2 + 10 and int(e["scrap"]["x"]) == full / 2 and int(e["scrap"]["from"]) == full - 10, "The cut must be at the edge of the layer below")
	_assert(int(game.moving["w"]) == full - 10 and game.score == CakeStack.POINTS, "The next layer must be as wide as what was left")
	e = _cake_drop(game, -12)
	_assert(e["type"] == "cut" and int(e["layer"]["w"]) == full - 22 and int(e["layer"]["x"]) == -full / 2 + 10 and int(e["side"]) == -1, "What hangs over on the left must be cut off")
	_assert(int(e["scrap"]["from"]) + int(e["scrap"]["w"]) == int(e["layer"]["from"]), "Both pieces must come from the same layer")
	var before := game.score
	for i in range(2):
		e = _cake_drop(game, CakeStack.PERFECT * (1 if i == 0 else -1))
		_assert(e["type"] == "perfect" and int(game.top()["w"]) == full - 22 and (e["scrap"] as Dictionary).is_empty(), "A near-exact drop must be perfect and lose nothing")
	_assert(game.streak == 2 and game.score == before + 2 * CakeStack.POINTS + 3 * CakeStack.PERFECT_POINTS, "Perfect drops in a row must be worth more and more")
	e = _cake_drop(game, 0)
	_assert(bool(e["grew"]) and int(game.top()["w"]) == full - 22 + CakeStack.GROW, "A few perfect drops in a row must widen the cake")
	for i in range(40):
		e = _cake_drop(game, 0)
		var x := int(game.top()["x"])
		_assert(x >= -full / 2 and x + int(game.top()["w"]) <= full / 2, "The cake must never grow past its first layer")
	_assert(int(game.top()["w"]) == full and not bool(e["grew"]) and game.speed() > CakeStack.SPEED_FROM * 1.4, "The cake must stop growing at full width, and layers must speed up")
	var tall := game.height
	e = _cake_drop(game, full - CakeStack.MIN_W + 1)
	_assert(e["type"] == "miss" and game.over and game.height == tall and game.drop().is_empty(), "A layer that misses the cake must end the run")
	# Layers slide all the way across and back, whatever the frame rate.
	var slide := CakeStack.new(5)
	var lowest := 999.0
	var highest := -999.0
	for i in range(400):
		slide.tick(0.03)
		var mid := float(slide.moving["x"]) + float(slide.moving["w"]) * 0.5
		lowest = minf(lowest, mid)
		highest = maxf(highest, mid)
	_assert(lowest >= -CakeStack.SWING and highest <= CakeStack.SWING and lowest < -CakeStack.SWING + 4.0 and highest > CakeStack.SWING - 4.0, "Layers must slide from end to end")
	# A thin cake can still be hit perfectly.
	var thin := CakeStack.new(5)
	_cake_drop(thin, full - CakeStack.MIN_W)
	_assert(not thin.over and int(thin.top()["w"]) == CakeStack.MIN_W and _cake_drop(thin, 2)["type"] == "perfect", "The thinnest cake must still take a perfect drop")

	# The scene: how-to card, dropping, the summary.
	var seen := SaveManager.is_cake_tutorial_seen()
	SaveManager.set_cake_tutorial_seen(false)
	var scene := _cake_scene()
	await get_tree().process_frame
	_assert(scene.is_tutorial_open(), "The how-to card must open the first time Cake Stack is played")
	var x_before := float(scene.game.moving["x"])
	scene._process(0.3)
	scene.drop()
	_assert(float(scene.game.moving["x"]) == x_before and scene.game.height == 0, "Nothing may slide or drop while the how-to card is open")
	scene.close_tutorial()
	_assert(SaveManager.is_cake_tutorial_seen(), "Closing the how-to card must remember it was seen")
	scene.start_run(5)
	scene.set_process(false)
	_assert(not scene.is_tutorial_open() and scene._cake.get_child_count() >= 1, "The how-to card must not open by itself once seen")
	scene.game.moving["x"] = float(int(scene.game.top()["x"]) + 14)
	scene.drop()
	_assert(scene.game.height == 1 and scene._scraps.size() == 1, "A drop off to one side must throw a piece off the cake")
	_assert(scene._moving.texture.get_width() == full - 14, "The sliding layer must be drawn as wide as it is")
	scene.drop()
	_assert(scene.game.height == 1, "A double tap must not drop two layers")
	for i in range(100):
		scene._process(0.02)
	_assert(scene._scraps.is_empty() and scene._cat_mood[0].is_empty(), "The piece must land on the table on its own side")
	for i in range(30):
		scene._since_drop = 1.0
		scene.game.moving["x"] = float(scene.game.top()["x"])
		scene.drop()
	for i in range(100):
		scene._process(0.02)
	var y: float = scene._to_screen(scene._moving.position).y
	_assert(y > scene.size.y * 0.3 and y < scene.size.y * 0.6, "The view must climb with the cake (layer at %d)" % int(y))
	var cash := SaveManager.get_cash()
	var score: int = scene.game.score
	scene._since_drop = 1.0
	scene.game.moving["x"] = 500.0
	scene.drop()
	_assert(scene.is_over() and scene._over_layer.visible, "Missing the cake must end the run and show the summary")
	_assert(SaveManager.get_cash() == cash + Economy.cash_for_run(score), "A Cake Stack run must pay cash")
	_assert(SaveManager.get_high_score(GameMode.Mode.CAKE) >= score, "The run must count for the Cake Stack best")
	scene._on_again_pressed()
	_assert(not scene.is_over() and scene.game.height == 0 and scene.game.score == 0, "Play Again must start a fresh cake")
	scene.queue_free()
	await get_tree().process_frame

	# Forest challenge.
	_assert(Economy.FOREST_CHALLENGE_MODES.has(GameMode.Mode.CAKE) and Economy.FOREST_CHALLENGE_TARGETS.has(GameMode.Mode.CAKE) and MergeBoard.challenge_scene(GameMode.Mode.CAKE) == SceneManager.CAKE_SCENE, "Forests must sometimes ask for Cake Stack")
	_assert(GameMode.get_minigame_name(GameMode.Mode.CAKE) == Loc.t("minigame.7"), "Cake Stack needs its mini-game name")
	var island := SaveManager.get_merge_items()
	var forest_cell := Vector2i(40, 40)
	var with_forest := island.duplicate()
	with_forest[forest_cell] = MergeBoard.FOREST
	SaveManager.set_merge_items(with_forest)
	SceneManager.forest_challenge = {"cell": forest_cell, "target": 50, "mode": GameMode.Mode.CAKE}
	var ch := _cake_scene()
	await get_tree().process_frame
	_assert(ch._challenge_label.visible, "A forest challenge must show its target")
	ch.game.score = 60
	ch._since_drop = 1.0
	ch.game.moving["x"] = 500.0
	ch.drop()
	_assert(not SaveManager.get_merge_items().has(forest_cell) and SceneManager.forest_challenge.is_empty() and bool(SceneManager.forest_result.get("won", false)), "Beating the target in Cake Stack must clear the forest")
	ch.queue_free()
	await get_tree().process_frame
	SceneManager.forest_result = {}

	# The Bakery: 2x2, one tier, sold in the Store, opens Cake Stack and its missions.
	var id := MergeBoard.BAKERY
	_assert(MergeBoard.item_size(id) == 2 and MergeBoard.is_max_tier(id), "The Bakery must be 2x2 with a single tier")
	_assert(Economy.STORE_ITEMS.has(id) and Economy.item_price(id) > 0, "The Store must sell the Bakery")
	_assert(MergeCustomers.seats_for(id).size() == 3, "A Bakery must have room for 3 cats")
	for owned in [true, false]:
		SaveManager.set_merge_items({Vector2i(0, 0): id if owned else MergeBoard.BOX, Vector2i(3, 3): MergeBoard.BUSH})
		_assert(QuickPlayModal.is_unlocked(GameMode.Mode.CAKE) == owned, "Cake Stack must be in Quick Play only with a Bakery")
		var saw := false
		for d in range(80):
			for m in DailyMissions.generate("2027-02-%02d" % (d % 28 + 1) + str(d)):
				if int(m["mode"]) == GameMode.Mode.CAKE:
					saw = true
		_assert(saw == owned, "Cake Stack missions must only come up with a Bakery")
	# Three cats at once, each with a slice that gets smaller and is gone at the end.
	var bites := {}
	for i in range(160):
		var pose := MergeCustomers.bakery_pose(0.05 * float(i), 0, false)
		bites[int(pose[2])] = true
		_assert(int(pose[2]) < MergeCustomers.CAKE_FRAMES, "Every bite of cake must exist in its sheet")
	_assert(bites.size() == MergeCustomers.CAKE_FRAMES + 1, "A slice of cake must go bite by bite")
	_assert(MergeCustomers.BAKERY_PROPS.get_width() == 24 * MergeCustomers.CAKE_KINDS * MergeCustomers.CAKE_FRAMES, "The cake sheet must hold every slice")
	SaveManager.set_merge_items({Vector2i(3, 3): id, Vector2i(0, 7): MergeBoard.BUSH})
	var home: Control = (load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	get_tree().root.add_child(home)
	await get_tree().process_frame
	var crowd: MergeCustomers = home._board.get_customers()
	crowd.set_process(false)
	var guests := 0
	for i in range(8):
		if crowd.try_spawn():
			guests += 1
	_assert(guests == 3, "A Bakery must take 3 cats at a time (got %d)" % guests)
	var purse := SaveManager.get_cash()
	for i in range(900):
		crowd.step(0.05)
	_assert(SaveManager.get_cash() >= purse + 3 * Economy.BAKERY_PAY, "Bakery cats must pay for their cake")
	home._on_item_tapped(id, Vector2.ZERO, Vector2i(3, 3))
	_assert(home._juice_modal.is_open() and home._play_item == id, "Tapping a Bakery must open the play popup")
	_assert(home._juice_modal._body_label.text == Loc.t("bakery.prompt"), "The Bakery popup must offer Cake Stack only")
	home.queue_free()
	await get_tree().process_frame
	SaveManager.set_merge_items(island)
	SaveManager.set_cake_tutorial_seen(seen)


## Café Rush (scripts/cafe, scenes/cafe) and the Cat Café that opens it.
func _cafe_scene() -> Control:
	var scene: Control = (load("res://scenes/cafe/cafe_game.tscn") as PackedScene).instantiate()
	scene.set_meta("instant", true)
	get_tree().root.add_child(scene)
	return scene


## An empty counter that nobody comes to by themselves.
func _quiet_cafe() -> CafeRush:
	var game := CafeRush.new(4)
	game._wait = 9999.0
	return game


func _test_cafe_rush() -> void:
	# The menu: every ingredient is used, nothing twice in a dish, and no two dishes are alike.
	var used := {}
	var recipes := {}
	for dish in CafeRush.MENU:
		var parts := dish.duplicate()
		parts.sort()
		recipes[str(parts)] = true
		for i in dish:
			_assert(dish.count(i) == 1 and int(i) < CafeRush.INGREDIENTS, "A dish must list each ingredient once")
			used[i] = true
	_assert(used.size() == CafeRush.INGREDIENTS and recipes.size() == CafeRush.MENU.size(), "Every ingredient must be used, and every dish must be different")
	# Rules: ingredients in any order, tips for speed, streaks.
	var game := _quiet_cafe()
	_assert(game.add(CafeRush.MILK).is_empty() and not game.choose(1), "Nothing can be served to an empty counter")
	game.seat_guest(1, 0)
	_assert(game.chosen == 1, "The first cat must be chosen by itself")
	_assert(game.add(CafeRush.MILK)["type"] == "add" and game.served == 0, "An order needs all of its ingredients")
	var e := game.add(CafeRush.COFFEE)
	_assert(e["type"] == "serve" and int(e["points"]) == 2 * CafeRush.POINTS + CafeRush.TIP and game.score == int(e["points"]), "Serving at once must pay for the dish and the full tip")
	_assert(game.seats[1].is_empty() and game.chosen == -1 and game.streak == 1, "A served cat must leave its place")
	game.seat_guest(1, 4)
	game.tick(game.patience_for(4) * 0.5)
	for i in CafeRush.MENU[4]:
		e = game.add(i)
	_assert(int(e["points"]) == 3 * CafeRush.POINTS + CafeRush.TIP / 2 + CafeRush.STREAK_POINTS, "The tip must shrink with the wait, and a streak must pay extra")
	# A wrong ingredient, or the same one twice, costs patience and the streak but never a heart.
	game.seat_guest(0, 1)
	var before := game.patience_left(0)
	_assert(game.add(CafeRush.TEA)["type"] == "wrong" and game.streak == 0 and is_equal_approx(game.patience_left(0), before - CafeRush.WRONG_COST), "A wrong ingredient must cost patience and the streak")
	game.add(CafeRush.MILK)
	_assert(game.add(CafeRush.MILK)["type"] == "wrong" and game.hearts == CafeRush.HEARTS, "An ingredient that's already in must count as wrong")
	# Choosing who goes first; the most impatient cat is next once the chosen one has gone.
	game = _quiet_cafe()
	for i in range(3):
		game.seat_guest(i, i)
	game.seats[2]["patience"] = 2.0
	_assert(game.chosen == 0 and game.choose(1) and game.chosen == 1, "Tapping a cat must choose it")
	for i in CafeRush.MENU[1]:
		game.add(i)
	_assert(game.chosen == 2, "The cat with the least time left must be next")
	var events := game.tick(2.1)
	_assert(events.size() == 1 and events[0]["type"] == "leave" and int(events[0]["seat"]) == 2 and game.hearts == 2 and game.chosen == 0, "A cat that waited too long must leave and cost a heart")
	game.tick(100.0)
	game.seat_guest(0, 0)
	game.tick(100.0)
	_assert(game.is_over() and game.tick(1.0).is_empty() and game.add(0).is_empty(), "The run must end with the last heart")
	# More cats, longer orders and less patience as it goes on; never two of the same order at once.
	var long := CafeRush.new(9)
	_assert(long.open_seats() == 1 and long.dishes_on_offer() == 4, "The first cat must come alone, with an easy order")
	var first_wait := long.patience_for(0)
	var most := 0
	var dishes := {}
	for i in range(4000):
		long.tick(0.05)
		most = maxi(most, long.count())
		var now := {}
		for c in long.seats:
			if not c.is_empty():
				now[c["dish"]] = true
				dishes[c["dish"]] = true
				_assert((CafeRush.MENU[int(c["dish"])] as Array).size() == 2 or long.served >= 4, "Longer orders must wait until a few cats were served")
		_assert(now.size() == long.count(), "Two cats must not want the same thing at once")
		if i % 8 == 0 and long.chosen >= 0:
			long.add(int((long.seats[long.chosen]["need"] as Array)[0]))
	_assert(most == 3 and dishes.size() == CafeRush.MENU.size() and long.patience_for(0) < first_wait * 0.6, "The café must fill up, serve its whole menu and get faster")

	# The scene: how-to card, orders in bubbles, serving, the summary.
	var seen := SaveManager.is_cafe_tutorial_seen()
	SaveManager.set_cafe_tutorial_seen(false)
	var scene := _cafe_scene()
	await get_tree().process_frame
	_assert(scene.is_tutorial_open(), "The how-to card must open the first time Café Rush is played")
	for i in range(40):
		scene._process(0.1)
	_assert(scene.game.count() == 0, "No cat may come while the how-to card is open")
	scene.close_tutorial()
	_assert(SaveManager.is_cafe_tutorial_seen(), "Closing the how-to card must remember it was seen")
	scene.start_run(5)
	scene.set_process(false)
	_assert(not scene.is_tutorial_open() and scene._tiles.size() == CafeRush.INGREDIENTS, "The how-to card must not open by itself once seen")
	for i in range(20):
		scene._process(0.1)
	_assert(scene.game.count() == 1 and not scene._views[1].is_empty(), "A cat must come to the counter")
	var need: Array = (scene.game.seats[1]["need"] as Array).duplicate()
	_assert(scene._views[1]["slots"].size() == need.size(), "The bubble must show every ingredient of the order")
	var wrong := 0
	while need.has(wrong):
		wrong += 1
	scene._tiles[wrong].pressed.emit()
	scene._process(0.01)
	_assert(scene._views[1]["sprite"].frame % scene.GUEST_COLUMNS == scene.ANGRY, "A cat must look cross about a wrong ingredient")
	for i in need:
		scene._tiles[int(i)].pressed.emit()
	_assert(scene.game.served == 1 and scene._views[1].is_empty(), "Tapping the ingredients must serve the cat")
	# A full counter: everything stays on the screen, above the ingredients and below the score.
	scene.game._wait = 9999.0
	for i in range(3):
		scene._show_guest(i, scene.game.seat_guest(i, 8 - i)["guest"])
	await get_tree().process_frame
	var cats := {}
	for i in range(3):
		var bubble: Control = scene._views[i]["bubble"]
		cats[scene._views[i]["cat"]] = true
		_assert(bubble.position.x >= 0.0 and bubble.position.x + bubble.size.x <= scene.size.x and bubble.position.y > scene._streak_label.position.y + 40.0, "Order bubbles must fit on the screen (%s %s)" % [bubble.position, bubble.size])
		if i > 0:
			var left: Control = scene._views[i - 1]["bubble"]
			_assert(left.position.x + left.size.x <= bubble.position.x, "Order bubbles must not overlap")
	_assert(cats.size() == 3, "Three different cats must be at the counter")
	scene.choose(2)
	_assert(scene.game.chosen == 2 and int(scene._views[2]["chosen"]) == 1 and int(scene._views[0]["chosen"]) == 0, "Tapping a cat must light up its order")
	var cash := SaveManager.get_cash()
	var score: int = scene.game.score
	scene._process(100.0)
	_assert(scene.is_over() and scene._over_layer.visible, "Losing the last heart must end the run and show the summary")
	_assert(SaveManager.get_cash() == cash + Economy.cash_for_run(score), "A Café Rush run must pay cash")
	_assert(SaveManager.get_high_score(GameMode.Mode.CAFE) >= score, "The run must count for the Café Rush best")
	scene._on_again_pressed()
	_assert(not scene.is_over() and scene.game.hearts == CafeRush.HEARTS and scene.game.score == 0, "Play Again must start a fresh run")
	scene.queue_free()
	await get_tree().process_frame

	# Forest challenge.
	_assert(Economy.FOREST_CHALLENGE_MODES.has(GameMode.Mode.CAFE) and Economy.FOREST_CHALLENGE_TARGETS.has(GameMode.Mode.CAFE) and MergeBoard.challenge_scene(GameMode.Mode.CAFE) == SceneManager.CAFE_SCENE, "Forests must sometimes ask for Café Rush")
	_assert(GameMode.get_minigame_name(GameMode.Mode.CAFE) == Loc.t("minigame.8"), "Café Rush needs its mini-game name")
	var island := SaveManager.get_merge_items()
	var forest_cell := Vector2i(40, 40)
	var with_forest := island.duplicate()
	with_forest[forest_cell] = MergeBoard.FOREST
	SaveManager.set_merge_items(with_forest)
	SceneManager.forest_challenge = {"cell": forest_cell, "target": 50, "mode": GameMode.Mode.CAFE}
	var ch := _cafe_scene()
	await get_tree().process_frame
	_assert(ch._challenge_label.visible, "A forest challenge must show its target")
	ch.game.score = 60
	ch.game.hearts = 1
	ch._show_guest(0, ch.game.seat_guest(0, 0)["guest"])
	ch._process(100.0)
	_assert(not SaveManager.get_merge_items().has(forest_cell) and SceneManager.forest_challenge.is_empty() and bool(SceneManager.forest_result.get("won", false)), "Beating the target in Café Rush must clear the forest")
	ch.queue_free()
	await get_tree().process_frame
	SceneManager.forest_result = {}

	# The Cat Café: 3x3, one tier, sold in the Store, opens Café Rush and its missions.
	var id := MergeBoard.CAFE
	_assert(MergeBoard.item_size(id) == 3 and MergeBoard.is_max_tier(id), "The Cat Café must be 3x3 with a single tier")
	_assert(Economy.STORE_ITEMS.has(id) and Economy.item_price(id) > 0, "The Store must sell the Cat Café")
	for owned in [true, false]:
		SaveManager.set_merge_items({Vector2i(0, 0): id if owned else MergeBoard.BOX, Vector2i(4, 4): MergeBoard.BUSH})
		_assert(QuickPlayModal.is_unlocked(GameMode.Mode.CAFE) == owned, "Café Rush must be in Quick Play only with a Cat Café")
		var saw := false
		for d in range(80):
			for m in DailyMissions.generate("2027-03-%02d" % (d % 28 + 1) + str(d)):
				if int(m["mode"]) == GameMode.Mode.CAFE:
					saw = true
		_assert(saw == owned, "Café Rush missions must only come up with a Cat Café")
	SaveManager.set_merge_items({Vector2i(2, 2): id, Vector2i(0, 7): MergeBoard.BUSH})
	var home: Control = (load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	get_tree().root.add_child(home)
	await get_tree().process_frame
	var crowd: MergeCustomers = home._board.get_customers()
	crowd.set_process(false)
	var guests := 0
	for i in range(8):
		if crowd.try_spawn():
			guests += 1
	_assert(guests == 4, "A Cat Café must take 4 cats at a time (got %d)" % guests)
	var purse := SaveManager.get_cash()
	var foods := {}
	for i in range(900):
		crowd.step(0.05)
		for c in crowd._customers:
			if String(c["state"]) == "drink":
				var s: Sprite2D = c["sprite"]
				_assert(s.flip_h == (int(c["seat"]) % 2 == 1), "Café cats must face each other across the table")
				if (c["prop"] as Sprite2D).visible:
					foods[(c["prop"] as Sprite2D).texture] = true
	_assert(foods.has(MergeCustomers.CAFE_PROPS), "Café cats must have drinks")
	_assert(SaveManager.get_cash() >= purse + 4 * Economy.CAFE_PAY, "Café cats must pay")
	home._on_item_tapped(id, Vector2.ZERO, Vector2i(2, 2))
	_assert(home._juice_modal.is_open() and home._play_item == id, "Tapping a Cat Café must open the play popup")
	_assert(home._juice_modal._body_label.text == Loc.t("cafe.prompt"), "The Cat Café popup must offer Café Rush only")
	home.queue_free()
	await get_tree().process_frame
	SaveManager.set_merge_items(island)
	SaveManager.set_cafe_tutorial_seen(seen)


## Banana Boat Dash (scripts/boat, scenes/boat) and the Boat Shop that opens it.
func _boat_scene() -> Control:
	var scene: Control = (load("res://scenes/boat/boat_game.tscn") as PackedScene).instantiate()
	scene.set_meta("instant", true)
	get_tree().root.add_child(scene)
	return scene


## Steers for `seconds`, `delay` seconds late each time: once a row is behind, to the nearest lane
## that's free in the next one. Returns how long the boat lasted.
func _sail(game: BoatDash, seconds: float, delay: float) -> float:
	var t := 0.0
	var wait := 0.0
	while t < seconds and not game.is_over():
		var next: Array = game.obstacles.filter(func(o: Dictionary) -> bool: return not o["passed"])
		var blocked: Array = next.filter(func(o: Dictionary) -> bool: return o["at"] == next[0]["at"]).map(func(o: Dictionary) -> int: return o["lane"])
		if blocked.has(game.lane):
			wait += 1.0 / 60.0
			if wait > delay:
				var best := -9
				for l in range(BoatDash.LANES):
					if not blocked.has(l) and absi(l - game.lane) < absi(best - game.lane):
						best = l
				while game.lane != best:
					game.steer(best - game.lane)
		else:
			wait = 0.0
		game.tick(1.0 / 60.0)
		t += 1.0 / 60.0
	return t


func _test_boat_dash() -> void:
	# Lanes: one at a time, and the banks hold.
	var game := BoatDash.new(3)
	_assert(game.lane == 1 and game.steer(-1) and not game.steer(-1) and game.lane == 0, "The boat must stay in the left lane")
	_assert(game.steer(1) and game.steer(1) and not game.steer(1) and game.lane == 2, "The boat must stay in the right lane")
	game.tick(1.0)
	_assert(is_equal_approx(game.x, 2.0) and game.travelled > 100.0 and game.score() == game.metres(), "The boat must reach its lane and earn a point a metre")
	# The first rock is right ahead, so sitting still ends in a crash.
	game = BoatDash.new(4)
	_assert(int(game.obstacles[0]["lane"]) == 1 and int(game.obstacles[0]["kind"]) == BoatDash.ROCK, "The run must open with a rock right ahead")
	var events := game.tick(20.0)
	_assert(game.is_over() and events[-1]["type"] == "crash" and int(events[-1]["obstacle"]["id"]) == 0, "Hitting a rock must end the run")
	var stopped := game.travelled
	_assert(game.tick(1.0).is_empty() and game.travelled == stopped and not game.steer(1), "Nothing may move after a crash")
	# A boat comes on faster than a rock laid out at the same place.
	game = BoatDash.new(5)
	game.obstacles.clear()
	game.obstacles.append({"id": 900, "lane": 0, "kind": BoatDash.BOAT, "look": 0, "at": 200.0, "passed": false})
	_assert(game.ahead(game.obstacles[0]) > 200.0, "A boat must come from further up than a rock")
	events = game.tick(2.4)
	_assert(events.any(func(e: Dictionary) -> bool: return e["type"] == "pass") and game.passed == 1 and game.score() == game.metres() + BoatDash.PASS_POINTS, "An obstacle left behind must pay")
	game.obstacles.append({"id": 901, "lane": 1, "kind": BoatDash.BOAT, "look": 0, "at": game.travelled + 80.0, "passed": false})
	_assert(game.tick(2.0)[-1]["type"] == "crash", "Hitting another boat must end the run")
	# Every row leaves a way through, no lane is safe for long, and there's always time to get there,
	# even for somebody who steers a quarter of a second late.
	for s in range(1, 13):
		game = BoatDash.new(s * 31)
		var lasted := _sail(game, 180.0, 0.25)
		_assert(not game.is_over(), "Run %d must be possible to survive (ended after %.1f s)" % [s, lasted])
		_assert(game.speed() > BoatDash.SPEED_TO * 0.9, "The run must get faster")
	var rows := {}
	var kinds := {}
	game = BoatDash.new(8)
	for i in range(400):
		game._lay_row(1000.0 + 200.0 * i)
	for o in game.obstacles:
		if float(o["at"]) >= 1000.0:
			rows[o["at"]] = (rows.get(o["at"], []) as Array) + [int(o["lane"])]
			kinds[o["kind"]] = true
	var idle := [0, 0, 0]
	for at in rows:
		_assert((rows[at] as Array).size() <= 2, "Every row must leave a lane open")
		for l in range(3):
			idle[l] = 0 if rows[at].has(l) else idle[l] + 1
			_assert(idle[l] <= BoatDash.MAX_IDLE + 1, "No lane may stay free for long")
	_assert(kinds.size() == 2, "There must be both rocks and boats")

	# The scene: how-to card, swipes and taps, the crash, the summary.
	var seen := SaveManager.is_boat_tutorial_seen()
	SaveManager.set_boat_tutorial_seen(false)
	var scene := _boat_scene()
	await get_tree().process_frame
	_assert(scene.is_tutorial_open(), "The how-to card must open the first time Banana Boat Dash is played")
	scene._process(1.0)
	_assert(scene.game.travelled == 0.0, "The boat must wait while the how-to card is open")
	scene.close_tutorial()
	_assert(SaveManager.is_boat_tutorial_seen(), "Closing the how-to card must remember it was seen")
	scene.start_run(6)
	scene.set_process(false)
	_assert(not scene.is_tutorial_open(), "The how-to card must not open by itself once seen")
	var press := func(at: Vector2, down: bool) -> void:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = down
		e.position = at
		scene._on_pad_input(e)
	var slide := func(at: Vector2) -> void:
		var e := InputEventMouseMotion.new()
		e.position = at
		scene._on_pad_input(e)
	var right := Vector2(scene.size.x * 0.8, 900.0)
	press.call(right, true)
	_assert(scene.game.lane == 1, "A press must wait to see if it's a swipe")
	press.call(right + Vector2(2.0, 0.0), false)
	_assert(scene.game.lane == 2, "A tap on the right must go right")
	press.call(right, true)
	slide.call(right - Vector2(60.0, 5.0))
	slide.call(right - Vector2(100.0, 5.0))
	_assert(scene.game.lane == 1, "A swipe must go one lane")
	press.call(right - Vector2(100.0, 5.0), false)
	_assert(scene.game.lane == 1, "Lifting the finger after a swipe must not count as a tap")
	scene._process(0.5)
	_assert(absf(scene._me.position.x - scene.size.x * 0.5) < 0.5 and scene._views.size() == scene.game.obstacles.size(), "The scene must show the boat and every obstacle where the rules have them")
	var cats := {}
	for v in scene._views.values():
		if int(v["obstacle"]["kind"]) == BoatDash.BOAT:
			cats[v["cat"]] = true
	_assert(not cats.has(scene._cat), "The other boats must have other cats")
	var cash := SaveManager.get_cash()
	scene.game.obstacles.append({"id": 950, "lane": 1, "kind": BoatDash.BOAT, "look": 0, "at": scene.game.travelled + 60.0, "passed": false})
	scene._process(0.01)
	scene._process(1.0)
	var score: int = scene.game.score()
	_assert(scene.is_over() and scene._over_layer.visible, "A crash must end the run and show the summary")
	_assert(scene._me.frame % scene.BOAT_COLUMNS == scene.EMPTY and scene._swimmer.frame % scene.SWIM_COLUMNS == scene.FLYING, "The cat must be thrown off its boat")
	_assert(scene._views[950]["sprite"].frame % scene.BOAT_COLUMNS == scene.STARTLED, "The other cat must be startled")
	_assert(SaveManager.get_cash() == cash + Economy.cash_for_run(score) and SaveManager.get_high_score(GameMode.Mode.BOAT) >= score, "The run must pay cash and count for the best score")
	await get_tree().create_timer(scene.FLIGHT_TIME + 0.2).timeout
	_assert(scene._swim_time >= 0.0, "The cat must end up in the water")
	var strokes := {}
	for i in range(60):
		scene._process(0.03)
		strokes[scene._swimmer.frame % scene.SWIM_COLUMNS] = true
		_assert(scene._swimmer.position.y < scene.size.y and scene._swimmer.position.x > 0.0 and scene._swimmer.position.x < scene.size.x, "The swimming cat must stay on the screen")
	_assert(strokes.size() == 4 and not strokes.has(scene.FLYING), "The cat must paddle in a panic")
	scene._on_again_pressed()
	_assert(not scene.is_over() and scene.game.score() == 0 and scene._swimmer == null, "Play Again must start a fresh run")
	scene.queue_free()
	await get_tree().process_frame

	# Forest challenge.
	_assert(Economy.FOREST_CHALLENGE_MODES.has(GameMode.Mode.BOAT) and Economy.FOREST_CHALLENGE_TARGETS.has(GameMode.Mode.BOAT) and MergeBoard.challenge_scene(GameMode.Mode.BOAT) == SceneManager.BOAT_SCENE, "Forests must sometimes ask for Banana Boat Dash")
	_assert(GameMode.get_minigame_name(GameMode.Mode.BOAT) == Loc.t("minigame.9"), "Banana Boat Dash needs its mini-game name")
	var island := SaveManager.get_merge_items()
	var forest_cell := Vector2i(40, 40)
	var with_forest := island.duplicate()
	with_forest[forest_cell] = MergeBoard.FOREST
	SaveManager.set_merge_items(with_forest)
	SceneManager.forest_challenge = {"cell": forest_cell, "target": 20, "mode": GameMode.Mode.BOAT}
	var ch := _boat_scene()
	await get_tree().process_frame
	_assert(ch._challenge_label.visible, "A forest challenge must show its target")
	ch.game.passed = 4
	ch._process(20.0)
	_assert(not SaveManager.get_merge_items().has(forest_cell) and SceneManager.forest_challenge.is_empty() and bool(SceneManager.forest_result.get("won", false)), "Beating the target in Banana Boat Dash must clear the forest")
	ch.queue_free()
	await get_tree().process_frame
	SceneManager.forest_result = {}

	# The Boat Shop opens it, in its popup, in Quick Play and in the missions.
	var id := MergeBoard.BOAT_SHOP
	for owned in [true, false]:
		SaveManager.set_merge_items({Vector2i(0, 0): id if owned else MergeBoard.BOX})
		_assert(QuickPlayModal.is_unlocked(GameMode.Mode.BOAT) == owned, "Banana Boat Dash must be in Quick Play only with a Boat Shop")
		var saw := false
		for d in range(80):
			for m in DailyMissions.generate("2027-04-%02d" % (d % 28 + 1) + str(d)):
				if int(m["mode"]) == GameMode.Mode.BOAT:
					saw = true
		_assert(saw == owned, "Banana Boat Dash missions must only come up with a Boat Shop")
	SaveManager.set_merge_items(island)
	var home: Control = (load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	get_tree().root.add_child(home)
	await get_tree().process_frame
	home._on_item_tapped(id, Vector2.ZERO, Vector2i(2, 2))
	_assert(home._juice_modal.is_open() and home._play_item == id, "Tapping a Boat Shop must open the play popup")
	_assert(home._juice_modal._icon.texture == MergeBoard.item_texture(id), "The popup must show one Boat Shop, not all its facings")
	_assert(home._juice_modal._body_label.text == Loc.t("boat.prompt"), "The Boat Shop popup must offer Banana Boat Dash only")
	home.queue_free()
	await get_tree().process_frame
	SaveManager.set_merge_items(island)
	SaveManager.set_boat_tutorial_seen(seen)


func _test_cheese_shop() -> void:
	var first := MergeBoard.CHEESE_SHOP
	var mode := GameMode.Mode.WHACK
	var items := SaveManager.get_merge_items().duplicate()
	var grand := SaveManager.get_grand().duplicate(true)
	var kept := SaveManager._kept_games.duplicate()
	SaveManager._kept_games.clear()
	_assert(Economy.STORE_ITEMS.has(first) and not Economy.STORE_ITEMS.has(first + 1) and Economy.item_price(first) > 0, "The Store must sell the Cheese Stand only")
	for t in range(3):
		var id := first + t
		_assert(MergeBoard.item_size(id) == [1, 2, 2][t] and MergeBoard.tier_of(id) == t and MergeBoard.is_max_tier(id) == (t == 2), "Cheese Shop level %d must have its size" % (t + 1))
		_assert(MergeCustomers.seats_for(id).size() == t + 1 and MergeCustomers.pay_for(id) >= 2.5, "Cheese Shop level %d must serve %d cats" % [t + 1, t + 1])
		for frame in range(4):
			_assert(MergeBoard.item_texture(id, 0, frame).get_width() == 32 * MergeBoard.item_size(id), "The rats must have all their frames")
	_assert(MergeBoard.RATS.min() == 0 and MergeBoard.RATS.max() == 3, "The rats must hide, look out and blink")
	# Whack-a-Rat goes with the shop, not with the market any more, unless the player had it already.
	_assert(not GameMode.HARVEST.has(mode), "Whack-a-Rat must be out of the market's menu")
	for case: Array in [[first, false], [first + 2, false], [MergeBoard.BOX, false], [MergeBoard.BOX, true]]:
		SaveManager.set_merge_items({Vector2i(0, 0): case[0], Vector2i(4, 4): MergeBoard.BUSH}, true)
		SaveManager._kept_games.assign([mode] if case[1] else [])
		var open: bool = case[1] or case[0] != MergeBoard.BOX
		_assert(QuickPlayModal.is_unlocked(mode) == open, "Quick Play must have Whack-a-Rat with a Cheese Shop, or for those who had it")
		var asked := false
		for d in range(120):
			for m in DailyMissions.generate("2027-06-%02d" % (d % 28 + 1) + str(d)):
				asked = asked or int(m["mode"]) == mode
		_assert(asked == open, "Its missions must come up for the same players")
	SaveManager._kept_games.clear()

	# On the island: tap to play, cats come for cheese and pay, two shops merge.
	SaveManager.set_merge_items({Vector2i(0, 0): first + 1, Vector2i(3, 0): first + 1, Vector2i(6, 0): first, Vector2i(6, 6): MergeBoard.BUSH}, true)
	var home: Control = (load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	get_tree().root.add_child(home)
	await get_tree().process_frame
	home._on_item_tapped(first, Vector2.ZERO, Vector2i(6, 0))
	_assert(home._juice_modal.is_open() and home._juice_modal._body_label.text == Loc.t("cheese.prompt"), "Tapping it must offer Whack-a-Rat")
	home._juice_modal.close()
	var board: MergeBoard = home._board
	var crowd := board.get_customers()
	crowd.set_process(false)
	var guests := 0
	while crowd.try_spawn():
		guests += 1
	_assert(guests == 5, "The three shops must take 5 cats at a time (got %d)" % guests)
	var cash := SaveManager.get_cash()
	var bites := {}
	for i in range(300):
		crowd.step(0.1)
		for c in crowd._customers:
			if c["state"] == "drink" and (c["prop"] as Sprite2D).visible:
				_assert((c["prop"] as Sprite2D).texture == GameShops.info(first)["food"]["sheet"], "They must eat cheese")
				bites[(c["prop"] as Sprite2D).frame] = true
	_assert(bites.size() == 3 and SaveManager.get_cash() >= cash + 10, "The cheese must go bite by bite, and be paid for")
	for a: Vector2i in [Vector2i(0, 0), Vector2i(3, 0)]:
		_assert(board._items.has(a), "The shops must stand where they were put")
	board._merge(board._items[Vector2i(0, 0)], Vector2i(0, 0), board._items[Vector2i(3, 0)], Vector2i(3, 0))
	_assert(board._items.values().any(func(s: Sprite2D) -> bool: return int(s.get_meta("level")) == first + 2), "Two Cheese Huts must make a Cheese Shop")
	home.queue_free()
	await get_tree().process_frame
	SaveManager._kept_games.assign(kept)
	SaveManager.set_merge_items({}, true)
	SaveManager.set_merge_items(items, true, null, null, grand)


## The Fruit Farm (see GameShops): three levels that merge, cats that eat its fruit, and Protect the Fruit.
func _test_fruit_farm() -> void:
	var first := MergeBoard.FRUIT_FARM
	var mode := GameMode.Mode.GUARD
	var items := SaveManager.get_merge_items().duplicate()
	var grand := SaveManager.get_grand().duplicate(true)
	var kept := SaveManager._kept_games.duplicate()
	SaveManager._kept_games.clear()
	_assert(Economy.STORE_ITEMS.has(first) and not Economy.STORE_ITEMS.has(first + 1) and Economy.item_price(first) > 0, "The Store must sell the Fruit Stand only")
	var worth := func(id: int) -> float: return MergeCustomers.pay_for(id) * MergeCustomers.seats_for(id).size()
	for t in range(3):
		var id := first + t
		_assert(MergeBoard.item_size(id) == t + 1 and MergeBoard.tier_of(id) == t and MergeBoard.is_max_tier(id) == (t == 2), "Fruit Farm level %d must be %d tiles wide" % [t + 1, t + 1])
		_assert(Loc.t(MergeBoard.item_name_key(id)) != MergeBoard.item_name_key(id), "Every level needs a name")
		_assert(MergeBoard.item_texture(id, 0, 7).get_width() == 32 * (t + 1), "The guard cat must have all its frames")
		_assert(t == 0 or worth.call(id) > 2.0 * worth.call(id - 1), "A merged Fruit Farm must bring in more than two apart")
	_assert(MergeBoard.LOOKOUT.min() == 0 and MergeBoard.LOOKOUT.max() == 7, "The guard cat must look both ways")
	# Protect the Fruit goes with the farm, not with the market any more, unless the player had it already.
	_assert(not GameMode.HARVEST.has(mode) and GameShops.old_home(mode) == MergeBoard.HARVEST and FestivalModal.has_picture(mode), "Protect the Fruit must have left the market's menu, with its picture")
	for case: Array in [[first, false], [first + 2, false], [MergeBoard.BOX, false], [MergeBoard.BOX, true]]:
		SaveManager.set_merge_items({Vector2i(0, 0): case[0], Vector2i(4, 4): MergeBoard.BUSH}, true)
		SaveManager._kept_games.assign([mode] if case[1] else [])
		var open: bool = case[1] or case[0] != MergeBoard.BOX
		_assert(QuickPlayModal.is_unlocked(mode) == open, "Quick Play must have Protect the Fruit with a Fruit Farm, or for those who had it")
		var asked := false
		for d in range(120):
			for m in DailyMissions.generate("2027-06-%02d" % (d % 28 + 1) + str(d)):
				asked = asked or int(m["mode"]) == mode
		_assert(asked == open, "Its missions must come up for the same players")
	SaveManager._kept_games.clear()

	# On the island: tap to play, cats come for fruit and pay, two farms merge.
	SaveManager.set_merge_items({Vector2i(0, 0): first + 1, Vector2i(3, 0): first + 1, Vector2i(6, 0): first, Vector2i(6, 6): MergeBoard.BUSH}, true)
	var home: Control = (load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	get_tree().root.add_child(home)
	await get_tree().process_frame
	home._on_item_tapped(first, Vector2.ZERO, Vector2i(6, 0))
	_assert(home._juice_modal.is_open() and home._juice_modal._body_label.text == Loc.t("farm.prompt"), "Tapping it must offer Protect the Fruit")
	home._juice_modal.close()
	var board: MergeBoard = home._board
	var crowd := board.get_customers()
	crowd.set_process(false)
	var guests := 0
	while crowd.try_spawn():
		guests += 1
	_assert(guests == 5, "The three farms must take 5 cats at a time (got %d)" % guests)
	var cash := SaveManager.get_cash()
	var bites := {}
	for i in range(300):
		crowd.step(0.1)
		for c in crowd._customers:
			if c["state"] == "drink" and (c["prop"] as Sprite2D).visible:
				_assert((c["prop"] as Sprite2D).texture == GameShops.info(first)["food"]["sheet"], "They must eat the farm's fruit")
				bites[(c["prop"] as Sprite2D).frame % 3] = true
	_assert(bites.size() == 3 and SaveManager.get_cash() >= cash + 10, "The fruit must go bite by bite, and be paid for")
	board._merge(board._items[Vector2i(0, 0)], Vector2i(0, 0), board._items[Vector2i(3, 0)], Vector2i(3, 0))
	_assert(board._items.values().any(func(s: Sprite2D) -> bool: return int(s.get_meta("level")) == first + 2), "Two Small Farms must make a Fruit Farm")
	home.queue_free()
	await get_tree().process_frame
	SaveManager._kept_games.assign(kept)
	SaveManager.set_merge_items({}, true)
	SaveManager.set_merge_items(items, true, null, null, grand)


func _test_whack_a_rat() -> void:
	# The rules.
	var w := RatWhack.new(5)
	var types := func(events: Array[Dictionary]) -> Array: return events.map(func(e: Dictionary) -> String: return e["type"])
	w._next = 99.0  # Nobody comes up by themselves.
	w.put(0, RatWhack.STREET)
	w.tick(0.3)
	w.throw_at(0)
	_assert(w.score == 0 and (types.call(w.tick(0.2)) as Array).has("beaten") and w.score == 5 and w.holes[0].is_empty(), "A fruit must beat a Street Rat when it lands")
	w.throw_at(0)
	_assert(types.call(w.tick(0.2)) == ["land"] and w.score == 5 and w.time_left > 59.0, "A fruit in an empty burrow must cost nothing")
	w.put(1, RatWhack.POT)
	w.throw_at(1)
	_assert((types.call(w.tick(0.2)) as Array).has("pot") and w.score == 5, "The first fruit must take the pot off")
	w.throw_at(1)
	w.throw_at(1)
	w.tick(0.2)
	_assert(w.score == 20 and w.throws.is_empty(), "The second must beat the Pot Rat, and one too many do no harm")
	w.put(2, RatWhack.KING)
	for i in range(5):
		_assert(w.score == 20, "The King must take five fruits")
		w.throw_at(2)
		w.tick(0.2)
	_assert(w.score == 70 and w.beaten == 3, "The King must be worth 50")
	w.put(3, RatWhack.CAT)
	var left := w.time_left
	w.throw_at(3)
	w.throw_at(3)
	_assert((types.call(w.tick(0.2)) as Array).count("cat") == 1 and is_equal_approx(w.time_left, left - 0.2 - RatWhack.CAT_PENALTY) and w.score == 70, "Hitting a cat must cost 5 seconds, once")
	w.put(4, RatWhack.STREET)
	w.holes[4]["age"] = float(w.holes[4]["stay"]) - 0.02
	w.throw_at(4)
	w.tick(0.1)
	w.tick(0.1)
	_assert(w.score == 75, "A rat that was up when it was tapped can't get away")
	w.put(5, RatWhack.STREET)
	for i in range(30):
		w.tick(0.1)
	_assert(w.holes[5].is_empty() and w.score == 75, "A rat nobody hits must go down again")
	# Whole rounds, left alone and played.
	for sd in range(1, 9):
		var round_ := RatWhack.new(sd)
		var seen := {}
		while not round_.is_over():
			for e in round_.tick(0.05):
				if e["type"] == "up":
					seen[e["kind"]] = int(seen.get(e["kind"], 0)) + 1
			_assert(round_.holes.filter(func(who: Dictionary) -> bool: return who.get("kind", "") == RatWhack.CAT).size() <= 1, "Two cats must never be up at once")
			if sd % 2 == 0:
				for i in range(RatWhack.HOLES):
					var who := round_.holes[i]
					if not who.is_empty() and who["kind"] != RatWhack.CAT and float(who["age"]) > 0.5 and int(who["coming"]) == 0:
						round_.throw_at(i)
		_assert(seen.size() == 5 and int(seen[RatWhack.KING]) == 2 and absf(round_.time - 60.0) < 0.2, "A round must take 60 seconds and bring everyone, the King twice (got %s)" % seen)
		_assert(round_.score == 0 if sd % 2 else round_.score > 250, "Quick hands must score well (got %d)" % round_.score)

	# The scene, played by touch.
	var mode := GameMode.Mode.WHACK
	var music := SaveManager.is_music_enabled()
	var items := SaveManager.get_merge_items().duplicate()
	var grand := SaveManager.get_grand().duplicate(true)
	SaveManager.set_music_enabled(false)
	SaveManager.set_festival_tutorial_seen(mode, false)
	var scene := _festival_scene(mode)
	await get_tree().process_frame
	_assert(scene.is_tutorial_open(), "Whack-a-Rat must open its how-to card the first time")
	scene._process(1.0)
	_assert(scene.whack.time == 0.0, "The clock must wait while the how-to card is open")
	scene.close_tutorial()
	_assert(SaveManager.is_festival_tutorial_seen(mode) and not scene.is_tutorial_open(), "The how-to card must be remembered")
	scene.start_run(7)
	scene.set_process(false)
	var up := Vector2(0, scene._up_shift())
	for hole in range(RatWhack.HOLES):
		for off: Vector2 in [Vector2.ZERO, Vector2(0, -22), Vector2(18, 8), Vector2(-18, 8)]:
			_assert(scene.hole_at(scene.hole_middle(hole) + off) == hole, "A tap on a burrow or the rat above it must count for it (%d)" % hole)
	_assert(scene.hole_at(Vector2(90, 360)) == -1 and scene.hole_at(Vector2(90, 80)) == -1, "Taps off the field must do nothing")
	var tap := func(hole: int, finger: int) -> void:
		var event := _touch_event(scene._to_screen(scene.hole_middle(hole) - Vector2(0, 10) + up), true)
		event.index = finger
		scene._on_pad_input(event)
	scene.whack._next = 99.0
	scene.whack.put(4, RatWhack.STREET)
	scene.whack.put(7, RatWhack.RUNNER)
	scene._process(0.3)
	tap.call(4, 0)
	tap.call(7, 1)
	_assert(scene._flying.size() == 2, "Two fingers must throw two fruits")
	scene._process(0.2)
	_assert(scene.current_score() == 13 and scene._fallen.size() == 2 and scene._flying.is_empty(), "Both rats must be hit")
	scene.whack._next = 0.1
	for i in range(1400):
		if scene.is_over():
			break
		for hole in range(RatWhack.HOLES):
			var who: Dictionary = scene.whack.holes[hole]
			if not who.is_empty() and float(who["age"]) > 0.45 and int(who["coming"]) == 0 and (who["kind"] != RatWhack.CAT or i < 700):
				tap.call(hole, 0)
		if i % 12 == 0:
			await get_tree().process_frame  # Painted in every kind of state.
		scene._process(0.05)
		_assert(scene._flying.size() == scene.whack.throws.size(), "Every fruit in the air must have its picture")
	_assert(scene.is_over() and scene._over_layer.visible and scene.whack.beaten > 20, "It must end when the time is up")
	_assert(SaveManager.get_high_score(mode) >= scene.current_score(), "The run must count for the best score")
	scene._on_again_pressed()
	_assert(not scene.is_over() and scene.current_score() == 0 and scene.whack.time_left == RatWhack.ROUND_TIME, "Play Again must start afresh")
	scene.queue_free()
	await get_tree().process_frame

	# Forest challenge.
	var forest := Vector2i(40, 40)
	SaveManager.set_merge_items({forest: MergeBoard.FOREST})
	SceneManager.forest_challenge = {"cell": forest, "target": 1, "mode": mode}
	var ch := _festival_scene(mode)
	await get_tree().process_frame
	_assert(MergeBoard.challenge_scene(mode) == SceneManager.WHACK_SCENE and ch._challenge_label.visible, "A forest challenge must show its target")
	ch.whack.score = 5
	ch._end_run()
	_assert(not SaveManager.get_merge_items().has(forest), "Beating the target must clear the forest")
	ch.queue_free()
	await get_tree().process_frame
	SceneManager.forest_result = {}
	SaveManager.set_merge_items({}, true)
	SaveManager.set_merge_items(items, true, null, null, grand)
	SaveManager.set_music_enabled(music)


func _test_slide_and_sip() -> void:
	# The rules.
	var g := SlideSip.new(5)
	var types := func(events: Array[Dictionary]) -> Array: return events.map(func(e: Dictionary) -> String: return e["type"])
	var run := func(rules: SlideSip, seconds: float) -> Array:
		var all := []
		for i in range(roundi(seconds / 0.05)):
			all.append_array(types.call(rules.tick(0.05)))
		return all
	var order := func(rules: SlideSip, wants: Array) -> void:
		for i in range(SlideSip.SEATS):
			rules.cats[i]["want"] = wants[i]
	order.call(g, [7, 7, 7])
	g.kind = 0
	g.aim_at(-50.0)
	_assert(g.aim > 0.0 and absf(g.aim - 90.0) < SlideSip.half_width(SlideSip.LINE), "The drink must stay on the table")
	g.aim_at(90.0)
	_assert(g.slide() and not g.slide() and g.drinks.size() == 1, "The next drink must take a moment")
	run.call(g, 3.0)
	_assert(absf(g.drinks[0]["at"].y - SlideSip.FAR - SlideSip.RADII[0] * SlideSip.SQUASH) < 1.0, "A drink must slide to the far end")
	g.kind = 0
	g.aim_at(90.0)
	g.slide()
	_assert((run.call(g, 3.0) as Array) == ["merge"] and g.drinks.size() == 1 and g.drinks[0]["kind"] == 1 and g.score == 1, "Two of the same must become the next one")
	g.put(2, Vector2(60, 230))
	_assert((run.call(g, 3.0) as Array).is_empty() and g.drinks.size() == 2, "Different ones must stay as they are")
	order.call(g, [7, 1, 7])
	var left := g.time_left
	_assert((types.call(g.tick(0.05)) as Array).has("serve") and g.served == 1 and g.drinks.size() == 1, "A cat must take what it wants")
	_assert(is_equal_approx(snappedf(g.time_left - left, 0.01), SlideSip.SECONDS[1] - 0.05) and g.score == 3, "It must add time and points")
	_assert((run.call(g, 2.0) as Array).has("come") and g.cats[1]["served"] < 0.0, "The next cat must come")
	order.call(g, [7, 7, 7])
	g.drinks.clear()
	left = g.time_left
	g.put(8, Vector2(90, 200))
	g.put(8, Vector2(90, 220))
	_assert((run.call(g, 1.0) as Array) == ["punch"] and g.drinks.is_empty() and g.time_left > left + 18.0, "The Harvest Punch must be the big prize")
	# The table is full: the front drink spills, one at a time, and the round goes on.
	var full := SlideSip.new(3)
	full.tick(0.05)
	order.call(full, [8, 8, 8])
	for i in range(200):
		full.kind = [0, 2, 4, 1, 3, 5][i % 6]
		full.aim_at(30.0 + (i * 53) % 120)
		full.slide()
		full.time_left = 60.0
		if (run.call(full, 0.4) as Array).has("spill"):
			break
		order.call(full, [8, 8, 8])
	_assert(full.time_left < 56.0 and full.time_left > 54.0 and not full.is_over(), "A drink over the line must spill and cost 5 seconds, once (%s left)" % full.time_left)
	for a in full.drinks:
		_assert(absf(a["at"].x - 90.0) <= SlideSip.half_width(a["at"].y) - SlideSip.RADII[a["kind"]] + 0.5, "No drink may leave the table")
	for sd in range(1, 5):
		var idle := SlideSip.new(sd)
		run.call(idle, 61.0)
		_assert(idle.is_over() and idle.score == 0 and absf(idle.time - 60.0) < 0.1, "A round nobody plays must take 60 seconds")
		var busy := SlideSip.new(sd)
		while not busy.is_over() and busy.time < 40.0:
			busy.aim_at(30.0 + busy._ids * 37 % 120)
			busy.slide()
			busy.tick(0.05)
			var wants := busy.cats.filter(func(c: Dictionary) -> bool: return c["served"] < 0.0).map(func(c: Dictionary) -> int: return c["want"])
			for w: int in wants:
				_assert(wants.count(w) == 1 and w < SlideSip.LAST, "Every cat must want another drink, and never the Harvest Punch")
		_assert(busy.score > 20, "Even wild sliding must merge something")

	# The longer it takes, the bigger the orders, however many cats were served.
	var least := 0
	for step in range(8):
		var late := SlideSip.new(step + 1)
		late.time = step * SlideSip.ORDERS_STEP
		var around := mini(SlideSip.ORDERS_FROM + step, SlideSip.ORDERS_MOST)
		for i in range(30):
			var cat := late.cats[i % SlideSip.SEATS]
			cat["served"] = 1.0  # It's leaving.
			var want := late._pick_order()
			_assert(absi(want - around) <= 1 and want < SlideSip.LAST, "Orders must follow the clock (%d after %d steps)" % [want, step])
			cat["want"] = want
			cat["served"] = -1.0
		_assert(around >= least and late._pick_drink() < SlideSip.ODDS.size(), "Orders must never get smaller, and time alone must not bring bigger drinks")
		least = around

	# The scene, played by touch.
	var mode := GameMode.Mode.SIP
	var music := SaveManager.is_music_enabled()
	var items := SaveManager.get_merge_items().duplicate()
	var grand := SaveManager.get_grand().duplicate(true)
	SaveManager.set_music_enabled(false)
	SaveManager.set_festival_tutorial_seen(mode, false)
	var scene := _festival_scene(mode)
	await get_tree().process_frame
	_assert(scene.is_tutorial_open(), "Juice Slide must open its how-to card the first time")
	scene._process(1.0)
	_assert(scene.sip.time == 0.0, "The clock must wait while the how-to card is open")
	scene.close_tutorial()
	scene.start_run(7)
	scene.set_process(false)
	var touch := func(x: float, down: bool, finger: int = 0) -> void:
		var event := _touch_event(scene._to_screen(Vector2(x, scene._row(300))), down)
		event.index = finger
		scene._on_pad_input(event)
	touch.call(60.0, true)
	touch.call(120.0, true, 1)
	_assert(absf(scene.sip.aim - 60.0) < 0.5 and scene.sip.drinks.is_empty(), "The first finger must aim")
	touch.call(120.0, false, 1)
	touch.call(70.0, false)
	_assert(scene.sip.drinks.size() == 1 and absf(scene.sip.drinks[0]["at"].x - 70.0) < 0.5, "Letting go must slide the drink from there")
	touch.call(110.0, true)
	touch.call(110.0, false)
	_assert(scene.sip.drinks.size() == 1 and scene._queued, "Letting go too early must wait for the next drink")
	for i in range(10):
		scene._process(0.05)
	_assert(scene.sip.drinks.size() == 2, "And then slide it")
	scene.sip.cats[0]["want"] = 4
	scene.sip.put(4, Vector2(90, 200))
	for i in range(12):
		scene._process(0.05)
	_assert(scene._taken.size() == 1 and scene._taken[0]["kind"] == 4, "The cat must hold the drink it took")
	for i in range(4000):
		if scene.is_over():
			break
		if scene.sip.is_ready() and i < 600:
			var x := 30.0 + (i * 41) % 120
			touch.call(x, true)
			touch.call(x, false)
		if i % 12 == 0:
			await get_tree().process_frame  # Painted in every kind of state.
		scene._process(0.05)
	_assert(scene.is_over() and scene._over_layer.visible and scene.sip.served > 0, "It must end when the time is up")
	_assert(SaveManager.get_high_score(mode) >= scene.current_score(), "The run must count for the best score")
	scene._on_again_pressed()
	_assert(not scene.is_over() and scene.current_score() == 0 and scene._taken.is_empty() and scene.sip.time_left == SlideSip.ROUND_TIME, "Play Again must start afresh")
	scene.queue_free()
	await get_tree().process_frame

	# Forest challenge.
	var forest := Vector2i(40, 40)
	SaveManager.set_merge_items({forest: MergeBoard.FOREST})
	SceneManager.forest_challenge = {"cell": forest, "target": 1, "mode": mode}
	var ch := _festival_scene(mode)
	await get_tree().process_frame
	_assert(MergeBoard.challenge_scene(mode) == SceneManager.SIP_SCENE and ch._challenge_label.visible, "A forest challenge must show its target")
	ch.sip.score = 5
	ch._end_run()
	_assert(not SaveManager.get_merge_items().has(forest), "Beating the target must clear the forest")
	ch.queue_free()
	await get_tree().process_frame
	SceneManager.forest_result = {}
	SaveManager.set_merge_items({}, true)
	SaveManager.set_merge_items(items, true, null, null, grand)
	SaveManager.set_music_enabled(music)


## Patch the Ice, the ski resort's block game: rules in IceHoles, played in scenes/ski/ice_holes_game.gd.
## The Ice Fishing Cabin (see GameShops): three levels that merge, cats that eat its fish, and Patch the Ice.
func _test_ice_cabin() -> void:
	var first := MergeBoard.ICE_CABIN
	var mode := GameMode.Mode.ICE_HOLES
	var items := SaveManager.get_merge_items().duplicate()
	var grand := SaveManager.get_grand().duplicate(true)
	var kept := SaveManager._kept_games.duplicate()
	SaveManager._kept_games.clear()
	_assert(Economy.STORE_ITEMS.has(first) and not Economy.STORE_ITEMS.has(first + 1) and Economy.item_price(first) > 0, "The Store must sell the Fishing Hut only")
	var worth := func(id: int) -> float: return MergeCustomers.pay_for(id) * MergeCustomers.seats_for(id).size()
	for t in range(3):
		var id := first + t
		_assert(MergeBoard.item_size(id) == t + 1 and MergeBoard.tier_of(id) == t and MergeBoard.is_max_tier(id) == (t == 2), "Ice Fishing Cabin level %d must be %d tiles wide" % [t + 1, t + 1])
		_assert(Loc.t(MergeBoard.item_name_key(id)) != MergeBoard.item_name_key(id), "Every level needs a name")
		_assert(MergeBoard.item_texture(id, 0, 7).get_width() == 32 * (t + 1), "The cats that fish must have all their frames")
		_assert(t == 0 or worth.call(id) > 2.0 * worth.call(id - 1), "A merged Ice Fishing Cabin must bring in more than two apart")
	_assert(MergeBoard.ICE_FISHING.min() == 0 and MergeBoard.ICE_FISHING.max() == 7, "They must pull up a fish")
	# Patch the Ice goes with the cabin, not with the resort any more, unless the player had it already.
	_assert(not GameMode.RESORT.has(mode) and GameShops.old_home(mode) == MergeBoard.SKI_RESORT and FestivalModal.has_picture(mode), "Patch the Ice must have left the resort's menu, with its picture")
	for case: Array in [[first, false], [first + 2, false], [MergeBoard.BOX, false], [MergeBoard.BOX, true]]:
		SaveManager.set_merge_items({Vector2i(0, 0): case[0], Vector2i(4, 4): MergeBoard.BUSH}, true)
		SaveManager._kept_games.assign([mode] if case[1] else [])
		var open: bool = case[1] or case[0] != MergeBoard.BOX
		_assert(QuickPlayModal.is_unlocked(mode) == open, "Quick Play must have Patch the Ice with an Ice Fishing Cabin, or for those who had it")
		var asked := false
		for d in range(120):
			for m in DailyMissions.generate("2027-06-%02d" % (d % 28 + 1) + str(d)):
				asked = asked or int(m["mode"]) == mode
		_assert(asked == open, "Its missions must come up for the same players")
	SaveManager._kept_games.clear()

	# On the island: tap to play, cats come for fish and pay, two cabins merge.
	SaveManager.set_merge_items({Vector2i(0, 0): first + 1, Vector2i(3, 0): first + 1, Vector2i(6, 0): first, Vector2i(6, 6): MergeBoard.BUSH}, true)
	var home: Control = (load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	get_tree().root.add_child(home)
	await get_tree().process_frame
	home._on_item_tapped(first, Vector2.ZERO, Vector2i(6, 0))
	_assert(home._juice_modal.is_open() and home._juice_modal._body_label.text == Loc.t("cabin.prompt"), "Tapping it must offer Patch the Ice")
	home._juice_modal.close()
	var board: MergeBoard = home._board
	var crowd := board.get_customers()
	crowd.set_process(false)
	var guests := 0
	while crowd.try_spawn():
		guests += 1
	_assert(guests == 5, "The three cabins must take 5 cats at a time (got %d)" % guests)
	var cash := SaveManager.get_cash()
	var bites := {}
	for i in range(300):
		crowd.step(0.1)
		for c in crowd._customers:
			if c["state"] == "drink" and (c["prop"] as Sprite2D).visible:
				_assert((c["prop"] as Sprite2D).texture == GameShops.info(first)["food"]["sheet"], "They must eat the cabin's fish")
				bites[(c["prop"] as Sprite2D).frame % 3] = true
	_assert(bites.size() == 3 and SaveManager.get_cash() >= cash + 10, "The fish must go bite by bite, and be paid for")
	board._merge(board._items[Vector2i(0, 0)], Vector2i(0, 0), board._items[Vector2i(3, 0)], Vector2i(3, 0))
	_assert(board._items.values().any(func(s: Sprite2D) -> bool: return int(s.get_meta("level")) == first + 2), "Two Ice Fishing Cabins must make a Grand one")
	home.queue_free()
	await get_tree().process_frame
	SaveManager._kept_games.assign(kept)
	SaveManager.set_merge_items({}, true)
	SaveManager.set_merge_items(items, true, null, null, grand)


func _test_patch_the_ice() -> void:
	# Lakes: enough holes, never touching, and three blocks that all fit.
	for sd in range(1, 13):
		var g := IceHoles.new(sd)
		for lake in range(1, 5):
			g.lake = lake
			g._start_lake()
			_assert(g.goal == 4 + lake and g.holes.size() >= 2 and g.tray.size() == 3, "Lake %d must have its holes and blocks" % lake)
			for a in g.holes:
				_assert(a["cells"].size() >= 4 and a["cells"].size() == a["left"].size(), "A new hole must be all water")
				for b in g.holes:
					_assert(a == b or not (a["cells"] as Dictionary).keys().any(func(c: Vector2i) -> bool: return g._is_near(b["cells"], c)), "Holes must have ice between them")
			_assert(range(3).all(g.fits), "Every new block must have a place")

	# Filling a hole, by hand.
	var g := IceHoles.new(5)
	var hole := func(id: int, cells: Array) -> Dictionary:
		var open := {}
		for c: Vector2i in cells:
			open[c] = true
		return {"id": id, "cells": open, "left": open.duplicate(), "blocks": []}
	var square := [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]
	g.holes.assign([hole.call(90, square), hole.call(91, [Vector2i(4, 4), Vector2i(5, 4), Vector2i(6, 4)]), hole.call(92, [Vector2i(0, 7)])])
	g.tray.assign([1, 1, 2])
	_assert(g.place(0, Vector2i(1, 0)).is_empty() and g.score == 0 and g.tray[0] == 1, "A block must not lie on the ice")
	g.place(0, Vector2i(0, 0))
	_assert(g.score == 2 and g.chain == 0 and g.tray[0] == IceHoles.EMPTY and g.water().size() == 6, "A block must fill its cells")
	_assert(not g.can_place(1, Vector2i(0, 0)) and g.can_place(1, Vector2i(0, 1)), "And they're taken then")
	var did := g.place(1, Vector2i(0, 1))
	_assert(did[0]["type"] == "close" and did[0]["points"] == 20 and g.closed == 1 and g.score == 24, "A full hole must close and pay 5 a cell")
	g.holes = g.holes.filter(func(h: Dictionary) -> bool: return h["id"] == 91 or h["id"] == 92)
	did = g.place(2, Vector2i(4, 4))
	_assert(did[0]["chain"] == 2 and did[0]["points"] == 30 and did[-1]["type"] == "deal" and g.tray.count(IceHoles.EMPTY) == 0, "The next one in a row must pay double, and new blocks must come when all are used")
	g.holes.assign([hole.call(93, [Vector2i(3, 3)])])
	g.tray.assign([5, IceHoles.EMPTY, 2])
	_assert(g.is_over() and not g.finished, "It must be over when no block fits")
	g.tray[1] = 0
	_assert(not g.is_over(), "But not while one does")
	g.closed = g.goal - 1
	did = g.place(1, Vector2i(3, 3))
	_assert(did[-1]["type"] == "lake" and g.finished and not g.is_over() and g.lake == 1, "The last hole must finish the lake")
	g.next_lake()
	_assert(g.lake == 2 and g.goal == 6 and g.closed == 0 and not g.finished and not g.holes.is_empty(), "And the next one must be harder")

	# Whole runs: blocks put down anywhere must end one sooner or later.
	for sd in range(1, 9):
		var run := IceHoles.new(sd)
		var blocks := 0
		while not run.is_over() and blocks < 600:
			if run.finished:
				run.next_lake()
			for slot in range(3):
				if run.fits(slot):
					var at := IceHoles.spots(run.water(), run.tray[slot])
					run.place(slot, at[blocks * 7 % at.size()])
					blocks += 1
					break
		_assert(run.is_over() and blocks >= 3, "Careless play must end the run (%d blocks)" % blocks)

	# The scene, played by touch.
	var mode := GameMode.Mode.ICE_HOLES
	var music := SaveManager.is_music_enabled()
	var items := SaveManager.get_merge_items().duplicate()
	var grand := SaveManager.get_grand().duplicate(true)
	SaveManager.set_music_enabled(false)
	SaveManager.set_festival_tutorial_seen(mode, false)
	var scene := _festival_scene(mode)
	await get_tree().process_frame
	_assert(scene.is_tutorial_open(), "Patch the Ice must open its how-to card the first time")
	scene.close_tutorial()
	scene.start_run(7)
	scene.set_process(false)
	for i in range(20):
		scene._process(0.05)
	var touch := func(at: Vector2, down: bool, finger: int = 0) -> void:
		var event := _touch_event(scene._to_screen(Vector2(at.x, scene._row(at.y))), down)
		event.index = finger
		scene._on_pad_input(event)
	# Where the finger is when a block lies over a place.
	var over := func(shape: int, at: Vector2i) -> Vector2:
		var box: Vector2 = scene._box_of(shape) * scene.CELL
		return Vector2(scene.GRID + at * scene.CELL) + Vector2(box.x * 0.5, box.y + scene.LIFT)
	touch.call(scene.SLOTS[1], true)
	touch.call(scene.SLOTS[0], true, 1)
	_assert(scene._slot == 1, "The first finger must pick up a block")
	touch.call(Vector2(90, 300), false)
	_assert(scene._slot < 0 and scene.ice.score == 0 and scene._back["slot"] == 1, "Let go beside the water, it must go back")
	touch.call(scene.SLOTS[1], true)
	var shape: int = scene.ice.tray[1]
	var place: Vector2i = IceHoles.spots(scene.ice.water(), shape)[0]
	touch.call(over.call(shape, place) + Vector2(5, -6), false)
	_assert(scene.ice.score >= IceHoles.SHAPES[shape].size() and scene.ice.tray[1] == IceHoles.EMPTY, "Let go close to a place, it must drop in")
	scene.open_tutorial()
	_assert(scene._slot < 0, "The how-to card must take the block out of the hand")
	scene.close_tutorial()
	# On through a whole lake and until nothing fits, painted in every kind of state.
	scene.ice.closed = scene.ice.goal - 1
	var lakes := 0
	for i in range(3000):
		if scene.is_over():
			break
		if scene._skated >= 0.0:
			lakes += 1
		elif i % 6 == 0:
			for slot in range(3):
				if scene.ice.fits(slot):
					shape = scene.ice.tray[slot]
					var all := IceHoles.spots(scene.ice.water(), shape)
					touch.call(scene.SLOTS[slot], true)
					touch.call(over.call(shape, all[i * 7 % all.size()]), false)
					break
		if i % 12 == 0:
			await get_tree().process_frame
		scene._process(0.05)
	_assert(lakes > 0 and scene.ice.lake > 1, "A finished lake must make the cats skate, and then the next one comes")
	_assert(scene.is_over() and scene._over_layer.visible, "It must end when no block fits")
	_assert(SaveManager.get_high_score(mode) >= scene.current_score() and scene.current_score() > 0, "The run must count for the best score")
	scene._on_again_pressed()
	_assert(not scene.is_over() and scene.current_score() == 0 and scene.ice.lake == 1 and scene._closing.is_empty(), "Play Again must start afresh")
	scene.queue_free()
	await get_tree().process_frame

	# Forest challenge.
	var forest := Vector2i(40, 40)
	SaveManager.set_merge_items({forest: MergeBoard.FOREST})
	SceneManager.forest_challenge = {"cell": forest, "target": 1, "mode": mode}
	var ch := _festival_scene(mode)
	await get_tree().process_frame
	_assert(MergeBoard.challenge_scene(mode) == SceneManager.ICE_HOLES_SCENE and ch._challenge_label.visible, "A forest challenge must show its target")
	ch.ice.score = 5
	ch._end_run()
	_assert(not SaveManager.get_merge_items().has(forest), "Beating the target must clear the forest")
	ch.queue_free()
	await get_tree().process_frame
	SceneManager.forest_result = {}
	SaveManager.set_merge_items({}, true)
	SaveManager.set_merge_items(items, true, null, null, grand)
	SaveManager.set_music_enabled(music)


## Hook a Fish: the rules, a few rounds played by simulated players, the scene by touch and a forest challenge.
func _test_hook_a_fish() -> void:
	var g := HookFish.new(4)
	var run_to := func(rules: HookFish, phase: int) -> Array:
		var all := []
		for i in range(3000):
			if rules.phase == phase or rules.is_over():
				break
			all.append_array(rules.tick(HookFish.STEP).map(func(e: Dictionary) -> String: return e["type"]))
		return all
	_assert(not g.tap() and run_to.call(g, HookFish.Phase.FIGHT) == ["plop", "bite", "fight"], "The cat must cast, wait and hook a fish by itself")
	_assert(int(HookFish.FISH[g.fish]["from"]) == 0 and g.meter == HookFish.START_METER, "The first fish must be an easy one")
	_assert(g.tap() and g.float_speed > 0.0, "A tap must lift the float")
	_assert(run_to.call(g, HookFish.Phase.LOST) == ["lost"] and g.bait == HookFish.BAIT - 1 and g.score == 0, "A fish that gets away must cost a worm")
	for i in range(2):
		run_to.call(g, HookFish.Phase.FIGHT)
		run_to.call(g, HookFish.Phase.LOST)
	_assert(g.bait == 0 and not g.is_over(), "The last fish must be seen getting away")
	g.tick(0.25)
	run_to.call(g, HookFish.Phase.CAST)
	_assert(g.is_over(), "Without worms it must be over")

	# Whoever taps with care catches far more than someone who taps without looking.
	var careful := 0
	var blind := 0
	for sd in range(1, 5):
		for care: bool in [true, false]:
			var round_ := HookFish.new(sd)
			var last := -1
			while not round_.is_over() and round_.time < 120.0:
				if round_.phase == HookFish.Phase.FIGHT:
					if care and round_.float_at + round_.float_speed * 0.1 < round_.zone - 0.02 and round_.float_speed < 0.1:
						round_.tap()
					elif not care and int(round_.time * 60.0) % 34 == 0:
						round_.tap()
				for e in round_.tick(HookFish.STEP):
					if e["type"] == "caught":
						_assert(e["points"] == int(HookFish.FISH[e["fish"]]["points"]) * (HookFish.PERFECT if e["clean"] else 1), "A perfect catch must count twice")
						_assert(e["fish"] != last, "The same fish mustn't bite twice in a row")
						last = e["fish"]
					elif e["type"] == "lost":
						last = -1
				_assert(round_.zone - round_.zone_height * 0.5 > -0.02 and round_.zone + round_.zone_height * 0.5 < 1.02, "The zone must stay in the bar")
			if care:
				careful += round_.caught
			else:
				blind += round_.caught
	_assert(careful >= 40 and careful > blind * 2, "Careful taps must catch many more fish (%d to %d)" % [careful, blind])

	# The scene, played by touch.
	var mode := GameMode.Mode.HOOK
	var music := SaveManager.is_music_enabled()
	var items := SaveManager.get_merge_items().duplicate()
	var grand := SaveManager.get_grand().duplicate(true)
	SaveManager.set_music_enabled(false)
	SaveManager.set_festival_tutorial_seen(mode, false)
	var scene := _festival_scene(mode)
	await get_tree().process_frame
	_assert(scene.is_tutorial_open(), "Hook a Fish must open its how-to card the first time")
	scene._process(1.0)
	_assert(scene.hook.time == 0.0, "The cat must wait while the how-to card is open")
	scene.close_tutorial()
	scene.start_run(7)
	scene.set_process(false)
	var frames := 0
	while not scene.is_over() and frames < 12000:
		frames += 1
		var h: HookFish = scene.hook
		# The first four with care, then none at all.
		if h.phase == HookFish.Phase.FIGHT and h.caught < 4 and h.float_at + h.float_speed * 0.1 < h.zone and h.float_speed < 0.1:
			scene._on_pad_input(_touch_event(Vector2(200, 600), true))
			_assert(h.float_speed == HookFish.JUMP, "A tap anywhere must lift the float")
			scene._on_pad_input(_touch_event(Vector2(200, 600), false))
		scene._process(1.0 / 30.0)
		if frames % 9 == 0:
			await get_tree().process_frame  # Painted in every kind of state.
	_assert(scene.is_over() and scene._over_layer.visible and scene.hook.caught == 4 and scene.hook.bait == 0, "It must end when the worms are gone (%d caught)" % scene.hook.caught)
	_assert(SaveManager.get_high_score(mode) >= scene.current_score() and scene.current_score() > 0, "The run must count for the best score")
	# The line has to end where the sheet shows the tip of the rod.
	var rods: Image = scene.ROD.get_image()
	if rods.is_compressed():
		rods.decompress()
	for i in range(10):
		for bent: bool in [true, false]:
			var tip: Vector2 = scene._rod_tip(0 if bent else i, i if bent else 0) + Vector2(60, 75)
			var found := false
			for y in range(-2, 3):
				for x in range(-2, 3):
					found = found or rods.get_pixel(i * 130 + int(tip.x) + x, (0 if bent else 110) + int(tip.y) + y).a > 0.5
			_assert(found, "The line must start at the tip of the rod")
	scene._on_again_pressed()
	_assert(not scene.is_over() and scene.current_score() == 0 and scene.hook.bait == HookFish.BAIT and scene.hook.basket.is_empty(), "Play Again must start afresh")
	scene.queue_free()
	await get_tree().process_frame

	# Forest challenge.
	var forest := Vector2i(40, 40)
	SaveManager.set_merge_items({forest: MergeBoard.FOREST})
	SceneManager.forest_challenge = {"cell": forest, "target": 1, "mode": mode}
	var ch := _festival_scene(mode)
	await get_tree().process_frame
	_assert(MergeBoard.challenge_scene(mode) == SceneManager.HOOK_SCENE and ch._challenge_label.visible, "A forest challenge must show its target")
	ch.hook.score = 5
	ch._end_run()
	_assert(not SaveManager.get_merge_items().has(forest), "Beating the target must clear the forest")
	ch.queue_free()
	await get_tree().process_frame
	SceneManager.forest_result = {}
	SaveManager.set_merge_items({}, true)
	SaveManager.set_merge_items(items, true, null, null, grand)
	SaveManager.set_music_enabled(music)


func _test_ski_race() -> void:
	# The rules. The player's cat is steered like a careful rival.
	var drive := func(g: SkiRace, seconds: float) -> Array:
		var all := []
		for i in range(ceili(seconds / 0.05)):
			if g.is_finished():
				break
			if i % 2 == 0 and g.time > 0.0:
				g._think(g.cats[0], 1.0, 0.0)
			all.append_array(g.tick(0.05))
		return all
	var won := 0
	for sd in range(1, 13):
		var g := SkiRace.new(sd)
		_assert(g.cats.size() == 4 and not g.steer(1) and g.place() >= 1, "Level 1 must have four cats, waiting for the start")
		for o in g.things:
			_assert(o["kind"] in [SkiRace.Thing.ROCK, SkiRace.Thing.BOLT], "Level 1 must only have rocks and boosters")
		var events := drive.call(g, 90.0) as Array
		_assert(g.is_finished() and g.time > 20.0 and g.time < 45.0, "A race must take about half a minute (%.1f)" % g.time)
		var end: Dictionary = events.filter(func(e: Dictionary) -> bool: return e["type"] == "finish")[0]
		_assert(end["place"] == g.place() and g.points == g.bolts * SkiRace.BOLT_POINTS + SkiRace.PLACE_POINTS[g.place() - 1] + (SkiRace.LEVEL_POINTS if g.place() == 1 else 0), "The place and the boosters must make the points (%d)" % g.points)
		won += int(g.place() == 1)
	_assert(won >= 8, "Level 1 must be won by careful skiing (%d of 12)" % won)
	# Each level adds something, and a row never closes the whole track.
	var up := SkiRace.new(4)
	var before := 0.0
	for level in range(1, 9):
		_assert(up.level == level and up.speed >= before and up.cats.size() == SkiRace.cat_count(level), "Every level must be at least as fast")
		before = up.speed
		var kinds := {}
		var rows := {}
		for o in up.things:
			kinds[o["kind"]] = true
			if o["kind"] != SkiRace.Thing.BOLT:
				rows[o["d"]] = (rows.get(o["d"], []) as Array) + [o]
		_assert(kinds.has(SkiRace.Thing.LOG) == (level >= 2) and (level >= 3 or not kinds.has(SkiRace.Thing.ICE)) and (level >= 4 or not kinds.has(SkiRace.Thing.BALL)), "New things must come level by level (%d has %s)" % [level, kinds.keys()])
		for d in rows:
			_assert(range(SkiRace.LANES).any(func(l: int) -> bool: return not rows[d].any(func(o: Dictionary) -> bool: return SkiRace.covers(o, l))), "A row must leave a lane open")
		up.next_level()
	_assert(SkiRace.cat_count(1) == 4 and SkiRace.cat_count(2) == 5 and SkiRace.cat_count(4) == 6 and SkiRace.cat_count(30) == 6, "More cats must join, up to six")
	# What the things do.
	var meet := func(kind: SkiRace.Thing) -> Array:
		var g := SkiRace.new(2)
		while g.time < 1.0:
			g.tick(0.05)
		g.things.assign([{"kind": kind, "lane": g.cats[0]["lane"], "d": g.cats[0]["d"] + 30.0, "look": 0, "id": 0}])
		g._first = 0
		var speed: float = g.cats[0]["v"]
		var all := []
		for i in range(12):
			all.append_array(g.tick(0.05).filter(func(e: Dictionary) -> bool: return e["cat"] == 0))
		return [all.map(func(e: Dictionary) -> String: return e["type"]), g.cats[0]["v"] / speed, g]
	var boost := meet.call(SkiRace.Thing.BOLT) as Array
	_assert(boost[0] == ["boost"] and boost[1] > 1.2 and boost[2].bolts == 1, "A booster must make the cat faster, once (%s)" % [boost])
	var bump := meet.call(SkiRace.Thing.ROCK) as Array
	_assert(bump[0] == ["tumble"] and bump[1] < 0.6 and not bump[2].steer(1) and not bump[2].steer(-1), "A rock must knock it over (%s)" % [bump])
	var slide := meet.call(SkiRace.Thing.ICE) as Array
	_assert(slide[0] == ["slip"], "Ice must make it slide (%s)" % [slide])
	# Pushing: the cat in the next lane goes one further.
	var shove := SkiRace.new(2)
	while shove.time < 0.5:
		shove.tick(0.05)
	shove.things.clear()
	shove._first = 0
	shove.cats[0]["lane"] = 0
	shove.cats[0]["x"] = 0.0
	for i in range(1, 4):
		shove.cats[i]["lane"] = [1, 3, 3][i - 1]
		shove.cats[i]["x"] = float(shove.cats[i]["lane"])
		shove.cats[i]["d"] = shove.cats[0]["d"] + [0.0, 300.0, 400.0][i - 1]
	_assert(not shove.steer(-1) and shove.steer(1) and shove.pushed and shove.cats[0]["lane"] == 1 and shove.cats[1]["lane"] == 2, "A cat in the way must be pushed on")

	# The scene, played by touch.
	var mode := GameMode.Mode.SKI
	var music := SaveManager.is_music_enabled()
	var items := SaveManager.get_merge_items().duplicate()
	var grand := SaveManager.get_grand().duplicate(true)
	SaveManager.set_music_enabled(false)
	SaveManager.set_festival_tutorial_seen(mode, false)
	var scene := _festival_scene(mode)
	await get_tree().process_frame
	_assert(scene.is_tutorial_open(), "Ski Race must open its how-to card the first time")
	scene._process(1.0)
	_assert(scene.race.time == -SkiRace.COUNTDOWN, "The countdown must wait while the how-to card is open")
	scene.close_tutorial()
	scene.start_run(7)
	scene.set_process(false)
	for i in range(60):
		scene._process(0.05)
	scene.race.things.clear()
	scene.race._first = 0
	scene.race.cats[0]["lane"] = 1
	scene.race.cats[0]["tumble"] = 0.0
	var at := func(x: float) -> Vector2: return scene._to_screen(Vector2(x, 200.0))
	scene._on_pad_input(_touch_event(at.call(150.0), true))
	_assert(scene.race.cats[0]["lane"] == 1, "A press alone must do nothing yet")
	scene._on_pad_input(_touch_event(at.call(150.0), false))
	_assert(scene.race.cats[0]["lane"] == 2, "A tap on the right must go right")
	var drag := InputEventScreenDrag.new()
	scene._on_pad_input(_touch_event(at.call(150.0), true))
	drag.position = at.call(138.0)
	scene._on_pad_input(drag)
	_assert(scene.race.cats[0]["lane"] == 1, "A swipe must count while the finger is still down")
	drag.position = at.call(130.0)
	scene._on_pad_input(drag)
	scene._on_pad_input(_touch_event(at.call(130.0), false))
	_assert(scene.race.cats[0]["lane"] == 1, "One flick must be one lane")
	# Far behind five cats: there's room for four signs.
	scene.race = SkiRace.new(3, 6)
	scene._start_level()
	scene.race.time = 1.0
	for i in range(1, 6):
		scene.race.cats[i]["d"] = 900.0 + 100.0 * i
	scene._process(0.05)
	await get_tree().process_frame
	await get_tree().process_frame
	scene.start_run(7)
	# Winning goes on to the next level, with the points kept.
	var win := func() -> void:
		scene.race.things.clear()
		scene.race._first = 0
		scene.race.time = maxf(scene.race.time, 1.0)
		for c: Dictionary in scene.race.cats:
			c["d"] = scene.race.length - 500.0
		scene.race.cats[0]["d"] = scene.race.length - 5.0
	win.call()
	for i in range(50):
		scene._process(0.05)
	_assert(scene._won_layer.visible and not scene.is_over() and scene._won_list.get_child_count() == 4 and not scene.is_running(), "Coming in first must open the card with the next level")
	await get_tree().process_frame
	_assert(get_viewport().get_visible_rect().encloses(scene._won_card.get_global_rect()), "The card must fit")
	var points: int = scene.current_score()
	_assert(points >= 120, "First place at level 1 must be worth 120 (%d)" % points)
	scene._next_button.pressed.emit()
	_assert(scene.is_running() and scene.race.level == 2 and scene.race.cats.size() == 5 and scene.current_score() == points and scene.race.time == -SkiRace.COUNTDOWN, "The next level must start with the points so far")
	# Any other place ends the run. Skied through a few levels first, painted in every kind of state.
	for i in range(12000):
		if scene.is_over():
			break
		if scene._won_layer.visible:
			await get_tree().process_frame
			scene._on_next_pressed()
		if i % 2 == 0 and scene.is_running() and scene.race.time > 0.0 and scene.race.level < 6:
			scene.race._think(scene.race.cats[0], 1.0, 0.0)
		if i % 12 == 0:
			await get_tree().process_frame
		scene._process(0.05)
	_assert(scene.is_over() and scene._over_layer.visible and scene.race.place() > 1 and scene._over_list.get_child_count() == scene.race.cats.size(), "Not coming in first must end the run")
	_assert(SaveManager.get_high_score(mode) >= scene.current_score(), "The run must count for the best score")
	scene._on_again_pressed()
	_assert(not scene.is_over() and scene.race.level == 1 and scene.current_score() == 0, "Play Again must start at level 1")
	win.call()
	for i in range(50):
		scene._process(0.05)
	scene._on_stop_pressed()
	_assert(scene.is_over() and scene._over_layer.visible and not scene._won_layer.visible, "Stopping after a win must pay out the run")
	scene.queue_free()
	await get_tree().process_frame

	# Forest challenge.
	var forest := Vector2i(40, 40)
	SaveManager.set_merge_items({forest: MergeBoard.FOREST})
	SceneManager.forest_challenge = {"cell": forest, "target": 1, "mode": mode}
	var ch := _festival_scene(mode)
	await get_tree().process_frame
	_assert(MergeBoard.challenge_scene(mode) == SceneManager.SKI_SCENE and QuickPlayModal.scene_for(mode) == SceneManager.SKI_SCENE and ch._challenge_label.visible, "A forest challenge must show its target")
	ch.race.points = 5
	ch._end_run()
	_assert(not SaveManager.get_merge_items().has(forest), "Beating the target must clear the forest")
	ch.queue_free()
	await get_tree().process_frame
	SceneManager.forest_result = {}
	_assert(GameShops.modes().has(mode) and not DailyMissions.RESORT_MINIGAMES.has(mode), "It must have moved to the Ski Shop")
	SaveManager.set_merge_items({}, true)
	SaveManager.set_merge_items(items, true, null, null, grand)
	SaveManager.set_music_enabled(music)


func _test_lucky_coco() -> void:
	# The rules. A round is followed the way a player would: by the shell the fruit was shown under.
	var run_to := func(g: LuckyCoco, phase: String) -> Array:
		var all := []
		for i in range(2000):
			if g.phase == phase:
				break
			all.append_array(g.tick(1.0 / 60.0))
		_assert(g.phase == phase, "A round must reach %s (it's in %s)" % [phase, g.phase])
		return all
	var types := func(events: Array) -> Array: return events.map(func(e: Dictionary) -> String: return e["type"])
	for sd in range(1, 7):
		var g := LuckyCoco.new(sd)
		var points := 0
		for r in range(1, 26):
			_assert(g.round_number == r and g.shells.size() == mini(9, 3 + (r - 1) / 3), "One more shell must come every third round, up to nine (%d in round %d)" % [g.shells.size(), r])
			run_to.call(g, LuckyCoco.SHOW)
			_assert(not g.pick(0), "A guess must wait until the shells stand still")
			for i in range(12):
				g.tick(1.0 / 60.0)
			for i in range(g.shells.size()):
				_assert((float(g.shells[i]["lift"]) > 0.9) == (i == g.fruit), "Only the shell with the fruit must be lifted")
			run_to.call(g, LuckyCoco.MIX)
			var swaps := 0
			while g.phase == LuckyCoco.MIX:
				swaps += (types.call(g.tick(1.0 / 60.0)) as Array).count("swap")
				for s in g.shells:
					var at: Vector2 = s["at"]
					_assert(at.x > 19.0 and at.x < 161.0 and at.y > 185.0 and at.y < 325.0, "No shell may leave the table (%s in round %d)" % [at, r])
			_assert(swaps == LuckyCoco.swaps_in(r), "Round %d must have its %d swaps (got %d)" % [r, LuckyCoco.swaps_in(r), swaps])
			var stands := g.shells.map(func(s: Dictionary) -> Vector2: return (s["at"] as Vector2).round())
			for place in LuckyCoco.places(g.shells.size()):
				_assert(stands.count(place) == 1, "One shell must stand on every place after round %d's swaps" % r)
			_assert(g.pick(g.fruit) and not g.pick(0), "Only one guess a round")
			var events := run_to.call(g, LuckyCoco.SET) as Array
			points += int(events[0]["points"])
			_assert((types.call(events) as Array) == ["found"] and g.streak == r and g.lives == 3 and g.score == points, "The followed shell must have the fruit")
		_assert(points > 2500, "Finding it 25 times must score well (%d)" % points)
	_assert(LuckyCoco.points_for(3, 1) == 30 and LuckyCoco.points_for(9, 20) == 140, "A find must be worth 10 a shell and up to 50 more in a row")
	for r in range(1, 40):
		_assert(LuckyCoco.swap_time(r + 1) <= LuckyCoco.swap_time(r) and LuckyCoco.swap_time(r) >= LuckyCoco.SWAP_LEAST and LuckyCoco.swaps_in(r + 1) >= LuckyCoco.swaps_in(r), "It must only ever get faster and longer")
	# Three wrong guesses.
	var bad := LuckyCoco.new(3)
	for n in range(3):
		_assert(bad.round_number == 1 and bad.lives == 3 - n, "A wrong guess must repeat the round and cost a heart")
		run_to.call(bad, LuckyCoco.ASK)
		_assert(not bad.pick(-1) and not bad.pick(3), "A tap beside the shells is no guess")
		bad.pick((bad.fruit + 1) % 3)
		var events := run_to.call(bad, LuckyCoco.OVER if n == 2 else LuckyCoco.SET) as Array
		_assert((types.call(events) as Array) == (["empty", "over"] if n == 2 else ["empty"]), "An empty shell must be told once")
	_assert(bad.is_over() and bad.lives == 0 and bad.score == 0 and not bad.pick(0), "The third must end the game")

	# The scene, played by touch.
	var mode := GameMode.Mode.COCO
	var music := SaveManager.is_music_enabled()
	var items := SaveManager.get_merge_items().duplicate()
	var grand := SaveManager.get_grand().duplicate(true)
	var plots := SaveManager.get_merge_plots()
	SaveManager.set_music_enabled(false)
	SaveManager.set_festival_tutorial_seen(mode, false)
	var scene := _festival_scene(mode)
	await get_tree().process_frame
	_assert(scene.is_tutorial_open(), "Lucky Coco must open its how-to card the first time")
	scene._process(1.0)
	_assert(scene.coco.phase == LuckyCoco.SET and scene.coco.phase_time == 0.0, "The cat must wait while the how-to card is open")
	scene.close_tutorial()
	_assert(SaveManager.is_festival_tutorial_seen(mode) and not scene.is_tutorial_open(), "The how-to card must be remembered")
	scene.start_run(7)
	scene.set_process(false)
	for count in range(3, 10):
		scene.coco = LuckyCoco.new(5, 1 + (count - 3) * 3)
		for i in range(count):
			var foot: Vector2 = scene.coco.shells[i]["at"]
			for off: Vector2 in [Vector2(0, -16), Vector2(0, -34), Vector2(-16, -6), Vector2(16, -6)]:
				_assert(scene.shell_at(foot + off) == i, "A tap on a shell must count for it (%d of %d)" % [i, count])
	_assert(scene.shell_at(Vector2(90, 130)) == -1, "A tap on the cat must do nothing")
	scene.start_run(7)
	var tap := func(shell: int) -> void:
		scene._on_pad_input(_touch_event(scene._to_screen((scene.coco.shells[shell]["at"] as Vector2) - Vector2(0, 16 + scene._up)), true))
	var signs := {}
	for i in range(6000):
		if scene.is_over():
			break
		signs[scene.sign_key()] = true
		if i % 20 == 0:
			tap.call(0 if scene.coco.phase != LuckyCoco.ASK else (scene.coco.fruit if scene.coco.round_number < 5 else (scene.coco.fruit + 1) % scene.coco.shells.size()))
			await get_tree().process_frame  # Painted in every kind of state.
		scene._process(0.05)
	_assert(scene.is_over() and scene._over_layer.visible and scene.coco.found == 4 and scene.coco.lives == 0, "It must end after three wrong guesses (found %d)" % scene.coco.found)
	_assert(scene.current_score() == 30 + 40 + 50 + 70 and SaveManager.get_high_score(mode) >= 190, "The run must count for the best score (%d)" % scene.current_score())
	_assert(signs.size() == 5, "The sign must say what to do all along (%s)" % [signs.keys()])
	scene._on_again_pressed()
	_assert(not scene.is_over() and scene.current_score() == 0 and scene.coco.lives == 3 and scene.coco.shells.size() == 3, "Play Again must start afresh")
	scene.queue_free()
	await get_tree().process_frame

	# Forest challenge.
	var forest := Vector2i(40, 40)
	SaveManager.set_merge_items({forest: MergeBoard.FOREST})
	SceneManager.forest_challenge = {"cell": forest, "target": 1, "mode": mode}
	var ch := _festival_scene(mode)
	await get_tree().process_frame
	_assert(MergeBoard.challenge_scene(mode) == SceneManager.COCO_SCENE and ch._challenge_label.visible, "A forest challenge must show its target")
	ch.coco.score = 5
	ch._end_run()
	_assert(not SaveManager.get_merge_items().has(forest), "Beating the target must clear the forest")
	ch.queue_free()
	await get_tree().process_frame
	SceneManager.forest_result = {}

	_assert(FestivalModal.has_picture(mode) and FestivalModal.picture(mode).get_size() == FestivalModal.PICTURE, "Lucky Coco must keep its picture")
	SaveManager.set_merge_items({}, true)
	SaveManager.set_merge_plots(plots)
	SaveManager.set_merge_items(items, true, null, null, grand)
	SaveManager.set_music_enabled(music)
	await get_tree().process_frame


## The Coconut Stand (see GameShops): three levels that merge, cats that eat coconut, and Lucky Coco, which used to be
## on Summer Melon Island. Whoever had the game there keeps it.
func _test_coconut_stand() -> void:
	var first := MergeBoard.COCONUT_STAND
	var mode := GameMode.Mode.COCO
	var items := SaveManager.get_merge_items().duplicate()
	var grand := SaveManager.get_grand().duplicate(true)
	var kept := SaveManager._kept_games.duplicate()
	SaveManager._kept_games.clear()
	_assert(Economy.STORE_ITEMS.has(first) and not Economy.STORE_ITEMS.has(first + 1) and Economy.item_price(first) > 0, "The Store must sell the first Coconut Stand only")
	var worth := func(id: int) -> float: return MergeCustomers.pay_for(id) * MergeCustomers.seats_for(id).size()
	for t in range(3):
		var id := first + t
		_assert(MergeBoard.item_size(id) == t + 1 and MergeBoard.tier_of(id) == t and MergeBoard.is_max_tier(id) == (t == 2), "Coconut Stand level %d must be %d tiles wide" % [t + 1, t + 1])
		_assert(MergeBoard.item_texture(id, 0, 11).get_width() == 32 * (t + 1), "The shells must have all their frames")
		_assert(t == 0 or worth.call(id) > 2.0 * worth.call(id - 1), "A merged Coconut Stand must bring in more than two apart")
		for lang: String in Loc.TABLES:
			_assert((Loc.TABLES[lang].STRINGS as Dictionary).has(GameShops.name_key(id)), "Every level needs its name in %s" % lang)
	_assert(MergeBoard.SHELL_GAME.min() == 0 and MergeBoard.SHELL_GAME.max() == 11, "The cat must do all three swaps")
	_assert(not GameMode.SUMMER.has(mode) and GameShops.old_home(mode) == MergeBoard.SUMMER_ISLAND, "Lucky Coco must have left the island's menu")
	# Open with a stand of any level or for whoever had the game, but not with the island alone.
	var island := MergeBoard.SUMMER_ISLAND
	for case: Array in [[first, false], [first + 2, false], [island, false], [MergeBoard.BOX, false], [MergeBoard.BOX, true]]:
		var done := {Vector2i.ZERO: {"phase": MergeGrand.phase_count(island), "work": 0.0, "hired": 0}} if case[0] == island else {}
		SaveManager.set_merge_items({}, true)
		SaveManager.set_merge_items({Vector2i.ZERO: case[0]}, true, null, null, done)
		SaveManager._kept_games.assign([mode] if case[1] else [])
		var open: bool = case[1] or GameShops.has(case[0])
		_assert(QuickPlayModal.is_unlocked(mode) == open, "Quick Play must have Lucky Coco with a Coconut Stand, or for those who had it (%s)" % [case])
		var asked := false
		for d in range(120):
			for m in DailyMissions.generate("2027-06-%02d" % (d % 28 + 1) + str(d)):
				asked = asked or int(m["mode"]) == mode
		_assert(asked == open, "Its missions must come up for the same players (%s)" % [case])
	SaveManager._kept_games.clear()

	# On the island: tap to play, cats come for coconuts and pay, two huts merge.
	SaveManager.set_merge_items({}, true)
	SaveManager.set_merge_items({Vector2i(0, 0): first + 1, Vector2i(3, 0): first + 1, Vector2i(6, 0): first, Vector2i(6, 6): MergeBoard.BUSH}, true)
	var home: Control = (load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	get_tree().root.add_child(home)
	await get_tree().process_frame
	home._on_item_tapped(first, Vector2.ZERO, Vector2i(6, 0))
	_assert(home._juice_modal.is_open() and home._juice_modal._body_label.text == Loc.t("coconut.prompt") and GameShops.mode_of(home._play_item) == mode, "Tapping it must offer Lucky Coco")
	home._juice_modal.close()
	var board: MergeBoard = home._board
	var crowd := board.get_customers()
	crowd.set_process(false)
	var guests := 0
	while crowd.try_spawn():
		guests += 1
	_assert(guests == 5, "The three stands must take 5 cats at a time (got %d)" % guests)
	var cash := SaveManager.get_cash()
	var bites := {}
	for i in range(300):
		crowd.step(0.1)
		for c in crowd._customers:
			if c["state"] == "drink" and (c["prop"] as Sprite2D).visible:
				_assert((c["prop"] as Sprite2D).texture == GameShops.info(first)["food"]["sheet"], "They must eat coconut")
				bites[(c["prop"] as Sprite2D).frame % 3] = true
	_assert(bites.size() == 3 and SaveManager.get_cash() >= cash + 10, "The coconut must go bite by bite, and be paid for")
	board._merge(board._items[Vector2i(0, 0)], Vector2i(0, 0), board._items[Vector2i(3, 0)], Vector2i(3, 0))
	_assert(board._items.values().any(func(s: Sprite2D) -> bool: return int(s.get_meta("level")) == first + 2), "Two Coconut Huts must make a Grand Coconut Hut")
	home.queue_free()
	await get_tree().process_frame
	SaveManager._kept_games.assign(kept)
	SaveManager.set_merge_items({}, true)
	SaveManager.set_merge_items(items, true, null, null, grand)


## Pyramid Tiles (scripts/desert/pyramid_tiles.gd, scenes/desert/pyramid_game.gd) and its place in the empire's menu.
func _test_pyramid_tiles() -> void:
	# The rules.
	var before := 0
	for which in range(1, PyramidTiles.PYRAMIDS.size() + 1):
		var places := PyramidTiles.places(which)
		_assert(places.size() % PyramidTiles.MATCH == 0 and places.size() > before, "Pyramid %d must be bigger than the last and come out even (%d tiles)" % [which, places.size()])
		before = places.size()
		_assert(int(PyramidTiles.pyramid(which)["kinds"]) <= PyramidTiles.KINDS, "There are only %d kinds of tiles" % PyramidTiles.KINDS)
		for sd in range(1, 6):
			var g := PyramidTiles.new(sd, which)
			var counts := {}
			for tile in g.tiles:
				counts[tile["kind"]] = int(counts.get(tile["kind"], 0)) + 1
				var stuck := g.tiles.any(func(other: Dictionary) -> bool: return PyramidTiles.covers(other, tile))
				_assert(tile["free"] != stuck, "A tile must be free only when nothing lies on it")
			_assert(counts.keys().min() >= 0 and counts.values().all(func(n: int) -> bool: return n % 3 == 0), "Every kind must come in threes (%s)" % [counts])
			var free := g.tiles.filter(func(tile: Dictionary) -> bool: return tile["free"]).size()
			_assert(free >= 5, "Pyramid %d must start with a choice of tiles (%d)" % [which, free])
			# Taken apart from the top, it always comes down to nothing.
			while not g.tiles.is_empty():
				g.tray.clear()
				_assert(not g.take(g.tiles[-1]["id"]).is_empty(), "The tile on top must be free")
	_assert(PyramidTiles.pyramid(40) == PyramidTiles.pyramid(PyramidTiles.PYRAMIDS.size()), "After the last pyramid they stay as big")
	var g := PyramidTiles.new(3)
	var stuck_tile: Dictionary = g.tiles.filter(func(tile: Dictionary) -> bool: return not tile["free"])[0]
	_assert(g.take(stuck_tile["id"]).is_empty() and g.take(-5).is_empty() and g.tray.is_empty() and g.tiles.size() == 21, "A stuck tile must stay where it is")
	# Like goes next to like, and three go.
	for tile in g.tiles:
		tile["free"] = true
	var ids := g.tiles.map(func(tile: Dictionary) -> int: return tile["id"])
	for i in range(4):
		g.tiles[i]["kind"] = [1, 2, 1, 1][i]
	g.take(ids[0])
	g.take(ids[1])
	_assert(g.take(ids[2])["place"] == 1 and g.tray.map(func(t: Dictionary) -> int: return t["kind"]) == [1, 1, 2], "A tile must go next to its like")
	_assert(g.score == 0, "Only three of the same score")
	var three := g.take(ids[3])
	_assert(three["matched"] == [ids[0], ids[2], ids[3]] and three["points"] == 10 and g.score == 10 and g.tray.size() == 1, "Three of the same must go and score")
	# Seven that don't match end it.
	for i in range(6):
		g.tiles[i]["kind"] = 20 + i
	for i in range(4, 10):
		_assert(not g.is_over(), "It mustn't be over with room in the tray")
		g.take(ids[i])
	_assert(g.is_over() and not g.is_cleared() and g.take(ids[12]).is_empty(), "A full tray must end the game")
	# The last three are worth a bonus, and a bigger pyramid follows.
	g = PyramidTiles.new(4)
	while g.tiles.size() > 3:
		g.tray.clear()
		g.take(g.tiles[-1]["id"])
	g.tray.clear()
	g.score = 0
	g.next_pyramid()
	_assert(g.number == 1, "The next pyramid must wait until this one is cleared")
	for i in range(3):
		g.tiles[-1]["kind"] = 0
		g.take(g.tiles[-1]["id"])
	_assert(g.is_cleared() and g.score == 60, "Clearing it must pay a bonus (%d)" % g.score)
	g.next_pyramid()
	_assert(g.number == 2 and g.tiles.size() == 39 and g.score == 60 and g.tray.is_empty(), "A bigger pyramid must follow")

	# The scene, played by touch.
	var mode := GameMode.Mode.PYRAMID
	var music := SaveManager.is_music_enabled()
	var items := SaveManager.get_merge_items().duplicate()
	var grand := SaveManager.get_grand().duplicate(true)
	var plots := SaveManager.get_merge_plots()
	SaveManager.set_music_enabled(false)
	SaveManager.set_festival_tutorial_seen(mode, false)
	var scene := _festival_scene(mode)
	await get_tree().process_frame
	_assert(scene.is_tutorial_open(), "Pyramid Tiles must open its how-to card the first time")
	scene._process(1.0)
	_assert(scene._since_deal == 0.0, "The tiles must wait while the how-to card is open")
	scene.close_tutorial()
	_assert(SaveManager.is_festival_tutorial_seen(mode) and not scene.is_tutorial_open(), "The how-to card must be remembered")
	scene.set_process(false)
	var tap := func(id: int) -> bool:  # Taps where the tile can be seen.
		var at: Vector2 = scene.FOOT + Vector2(scene.pyramid.tiles[scene.pyramid.index_of(id)]["at"])
		for y in range(1, 31, 3):
			for x in range(1, 25, 3):
				if scene.tile_at(at + Vector2(x, y)) == id:
					scene._on_pad_input(_touch_event(scene._to_screen(at + Vector2(x, y - scene._up)), true))
					return true
		return false
	for which in range(1, PyramidTiles.PYRAMIDS.size() + 1):
		scene.pyramid = PyramidTiles.new(8, which)
		for tile: Dictionary in scene.pyramid.tiles:
			if not tile["free"]:
				continue
			var at: Vector2 = scene.FOOT + Vector2(tile["at"])
			var seen := 0
			for y in range(25):
				seen += 1 if scene.tile_at(at + Vector2(12, y)) == tile["id"] else 0
			_assert(seen >= 25 - PyramidTiles.COVER, "A free tile must be seen well enough to tap (%d rows in pyramid %d)" % [seen, which])
	scene.start_run(7)
	var first: int = scene.pyramid.tiles[-1]["id"]
	tap.call(first)
	_assert(scene.pyramid.tray.is_empty(), "No tile may be taken while they come down")
	# The first pyramid, by the kinds that can be finished; then a full tray in the second.
	var numbers := {}
	for i in range(4000):
		if scene.is_over():
			break
		numbers[scene.pyramid.number] = true
		if i % 6 == 0 and not scene._is_raining() and not scene.pyramid.tiles.is_empty():
			var best := -1
			var best_value := -INF
			for tile: Dictionary in scene.pyramid.tiles:
				if tile["free"]:
					var like := func(t: Dictionary) -> bool: return t["kind"] == tile["kind"]
					var held: int = scene.pyramid.tray.filter(like).size()
					var open: int = scene.pyramid.tiles.filter(func(t: Dictionary) -> bool: return t["free"] and like.call(t)).size()
					var value: float = held * 10.0 + (30.0 if held + open >= 3 else 0.0) + tile["layer"]
					if scene.pyramid.number > 1:
						value = -float(held)
					if value > best_value:
						best_value = value
						best = tile["id"]
			_assert(tap.call(best) or scene.pyramid.is_over(), "Every free tile must be in reach")
			await get_tree().process_frame  # Painted in every kind of state.
		scene._process(0.05)
	_assert(numbers.keys() == [1, 2] and scene.is_over() and scene._over_layer.visible and scene.pyramid.tray.size() == 7, "The second pyramid must follow the first, and a full tray end the run (%s)" % [numbers.keys()])
	_assert(scene.current_score() == 120 + (scene.pyramid.matches - 7) * 10 and SaveManager.get_high_score(mode) >= 120, "The run must count for the best score (%d)" % scene.current_score())
	scene._on_again_pressed()
	_assert(not scene.is_over() and scene.current_score() == 0 and scene.pyramid.number == 1 and scene.pyramid.tiles.size() == 21 and scene._row_tiles.is_empty(), "Play Again must start afresh")
	scene.queue_free()
	await get_tree().process_frame

	# Forest challenge.
	var forest := Vector2i(40, 40)
	SaveManager.set_merge_items({forest: MergeBoard.FOREST})
	SceneManager.forest_challenge = {"cell": forest, "target": 1, "mode": mode}
	var ch := _festival_scene(mode)
	await get_tree().process_frame
	_assert(MergeBoard.challenge_scene(mode) == SceneManager.PYRAMID_SCENE and ch._challenge_label.visible, "A forest challenge must show its target")
	ch.pyramid.score = 5
	ch._end_run()
	_assert(not SaveManager.get_merge_items().has(forest), "Beating the target must clear the forest")
	ch.queue_free()
	await get_tree().process_frame
	SceneManager.forest_result = {}

	_assert(FestivalModal.has_picture(mode) and FestivalModal.picture(mode).get_size() == FestivalModal.PICTURE, "It needs its picture")
	SaveManager.set_merge_items({}, true)
	SaveManager.set_merge_plots(plots)
	SaveManager.set_merge_items(items, true, null, null, grand)
	SaveManager.set_music_enabled(music)
	await get_tree().process_frame


## Build the Igloo (scripts/ski/igloo_stack.gd, scenes/ski/igloo_game.gd) and its place in the resort's menu.
func _test_build_the_igloo() -> void:
	# The rules.
	var types := func(events: Array[Dictionary]) -> Array: return events.map(func(e: Dictionary) -> String: return e["type"])
	var run := func(rules: IglooStack, seconds: float) -> Array:
		var all := []
		for i in range(roundi(seconds / 0.05)):
			all.append_array(types.call(rules.tick(0.05)))
		return all
	var fill := func(rules: IglooStack, rows: Array, gap: int) -> void:
		for y: int in rows:
			for x in range(IglooStack.COLS):
				if x != gap:
					rules.board[Vector2i(x, y)] = {"kind": 6, "links": 0}
	var bar := func(rules: IglooStack) -> void:  # The long piece, upright over the last column.
		rules._spawn(0)
		rules.rotate()
		while rules.move(1):
			pass
	var g := IglooStack.new(5)
	var bag := [g.kind] + g.queue
	for i in range(3):
		bag.append(g._take_next())
	bag = bag.slice(0, 4) + g.queue
	_assert(range(7).all(func(k: int) -> bool: return bag.has(k)), "Every seven pieces must have each kind once (%s)" % [bag])
	for k in range(IglooStack.KINDS):
		g._spawn(k)
		for t in range(4):
			_assert(g.cells().size() == 4, "Every piece is four blocks")
			_assert(g.rotate() == (k != IglooStack.SQUARE), "In the open every piece but the square must turn")
		while g.move(-1):
			pass
		_assert(g.cells().map(func(c: Vector2i) -> int: return c.x).min() == 0, "A piece must reach the left wall and stop there")
	g._spawn(1)
	var top := g.at.y
	run.call(g, IglooStack.FALL_TIME * 3.0 + 0.1)
	_assert(g.at.y == top + 3, "A piece must come down by itself (%d rows)" % (g.at.y - top))
	var first := g.kind
	_assert(g.hold() and g.held == first and not g.hold(), "A piece can be put aside, once")
	_assert((types.call(g.drop()) as Array) == ["land"] and g.board.size() == 4 and not g.is_falling(), "A drop must land at once")
	run.call(g, 0.1)
	_assert(g.is_falling() and g.hold() and g.kind == first, "The next time the one that was put aside must come back")
	# Rows: 10, 30, 60 and 100 points, and what's above comes down.
	for n in range(1, 5):
		var r := IglooStack.new(n)
		fill.call(r, range(18 - n, 18), 9)
		r.board[Vector2i(0, 17 - n)] = {"kind": 2, "links": 4}
		bar.call(r)
		_assert((types.call(r.drop()) as Array) == ["land", "rows"] and r.freezing.size() == n and r.score == IglooStack.ROW_POINTS[n], "%d full rows must freeze and count" % n)
		_assert((run.call(r, IglooStack.FREEZE_TIME - 0.1) as Array).is_empty() and r.board.has(Vector2i(0, 17)), "They must turn to ice first")
		_assert((run.call(r, 0.2) as Array) == ["gone"] and r.igloo_rows() == n and r.board.size() == 5 - n, "And then leave the board")
		_assert(r.board.has(Vector2i(0, 17)) and r.board[Vector2i(0, 17)]["links"] == 0, "What was on them must come down, closed off")
	# Eight rows make an igloo, the rest counts for the next one.
	var b := IglooStack.new(3)
	b.rows_done = 6
	fill.call(b, range(14, 18), 9)
	bar.call(b)
	b.drop()
	_assert((run.call(b, 0.7) as Array) == ["gone", "igloo"] and b.igloos == 1 and b.igloo_rows() == 2 and b.score == 150, "Eight rows must finish an igloo")
	_assert(b.fall_time() < IglooStack.FALL_TIME and not b.is_falling(), "The next blocks must fall faster, after a moment")
	run.call(b, 3.0)
	_assert(b.is_falling(), "And then it goes on")
	# A pile up to the top ends it, played or not.
	for sd in range(1, 4):
		var idle := IglooStack.new(sd)
		run.call(idle, 240.0)
		_assert(idle.is_over() and idle.score == 0, "A run nobody plays must end when the pile is too high")
		var wild := IglooStack.new(sd)
		for i in range(900):
			if wild.is_over():
				break
			for m in range(i * 7 % 6):
				wild.move(1 if i % 2 == 0 else -1)
			wild.rotate()
			wild.drop()
			run.call(wild, 0.1)
			for c: Vector2i in wild.board:
				_assert(c.x >= 0 and c.x < IglooStack.COLS and c.y < IglooStack.ROWS, "No block may leave the board")
		_assert(wild.is_over(), "Wild dropping must end too")

	# The scene, played by touch.
	var mode := GameMode.Mode.IGLOO
	var music := SaveManager.is_music_enabled()
	var items := SaveManager.get_merge_items().duplicate()
	var plots: Array = SaveManager.get_merge_plots().duplicate()
	var grand := SaveManager.get_grand().duplicate(true)
	SaveManager.set_music_enabled(false)
	SaveManager.set_festival_tutorial_seen(mode, false)
	var scene := _festival_scene(mode)
	await get_tree().process_frame
	_assert(scene.is_tutorial_open(), "Build the Igloo must open its how-to card the first time")
	var start: Vector2i = scene.stack.at
	scene._process(2.0)
	_assert(scene.stack.at == start, "The blocks must wait while the how-to card is open")
	scene.close_tutorial()
	scene.start_run(7)
	scene.set_process(false)
	var touch := func(button: String, down: bool, finger: int = 0) -> void:
		var middle: Vector2 = scene._card_rect(button).get_center() - Vector2(0, scene._up)
		scene._on_pad_input(_touch_event(scene._to_screen(middle), down, finger))
	start = scene.stack.at
	touch.call("left", true)
	touch.call("left", false)
	_assert(scene.stack.at.x == start.x - 1, "Left must move the piece one column")
	touch.call("right", true)
	for i in range(20):
		scene._process(0.04)
	_assert(scene.stack.cells().map(func(c: Vector2i) -> int: return c.x).max() == IglooStack.COLS - 1, "Holding right must go on to the wall")
	touch.call("right", false)
	scene.stack._spawn(2)
	touch.call("turn", true, 1)
	touch.call("turn", false, 1)
	_assert(scene.stack.turn == 1, "Turn must turn it")
	touch.call("hold", true)
	touch.call("hold", false)
	_assert(scene.stack.held == 2, "A tap on the hold card must put it aside")
	scene.stack.board.clear()
	scene.stack.rows_done = 4
	fill.call(scene.stack, range(14, 18), 9)
	bar.call(scene.stack)
	touch.call("drop", true)
	touch.call("drop", false)
	_assert(scene.stack.freezing.size() == 4, "Drop must land it")
	for i in range(18):
		scene._process(0.05)
		await get_tree().process_frame
	_assert(scene._flying.size() > 0, "The frozen blocks must fly to the igloo")
	for i in range(18):
		scene._process(0.05)
	_assert(scene._done_for >= 0.0 and scene._built == IglooStack.ROWS_PER_IGLOO, "The igloo must be finished when they are there")
	for i in range(60):
		scene._process(0.05)
	_assert(scene._village == 1 and scene._built == 0 and scene._flying.is_empty(), "And move to the village")
	for i in range(600):
		if scene.is_over():
			break
		touch.call("drop", true)
		touch.call("drop", false)
		scene._process(0.05)
		if i % 5 == 0:
			await get_tree().process_frame
	_assert(scene.is_over() and scene._over_layer.visible and scene.current_score() >= 150, "It must end when the pile is too high")
	_assert(SaveManager.get_high_score(mode) >= scene.current_score(), "The run must count for the best score")
	scene._on_again_pressed()
	_assert(not scene.is_over() and scene.current_score() == 0 and scene.stack.board.is_empty() and scene._village == 0, "Play Again must start afresh")
	scene.queue_free()
	await get_tree().process_frame

	# Forest challenge.
	var forest := Vector2i(40, 40)
	SaveManager.set_merge_items({forest: MergeBoard.FOREST})
	SceneManager.forest_challenge = {"cell": forest, "target": 1, "mode": mode}
	var ch := _festival_scene(mode)
	await get_tree().process_frame
	_assert(MergeBoard.challenge_scene(mode) == SceneManager.IGLOO_SCENE and ch._challenge_label.visible, "A forest challenge must show its target")
	ch.stack.score = 5
	ch._end_run()
	_assert(not SaveManager.get_merge_items().has(forest), "Beating the target must clear the forest")
	ch.queue_free()
	await get_tree().process_frame
	SceneManager.forest_result = {}

	# The resort's menu, only once the resort is finished: it tells which buildings have its games now.
	var id := MergeBoard.SKI_RESORT
	_assert(GameMode.RESORT.is_empty() and DailyMissions.RESORT_MINIGAMES.is_empty(), "Every game of the resort has a building of its own")
	SaveManager.set_merge_plots([Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)])
	for done in [false, true]:
		SaveManager.set_merge_items({}, true)
		SaveManager.set_merge_items({Vector2i.ZERO: id}, true, null, null, {Vector2i.ZERO: {"phase": (MergeGrand.BUILDINGS[id]["phases"] as Array).size() if done else 1, "work": 0.0, "hired": 0}})
		var home: Control = (load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
		get_tree().root.add_child(home)
		await get_tree().process_frame
		home._on_item_tapped(id, Vector2.ZERO, Vector2i.ZERO)
		_assert(home._resort_modal.is_open() == done and home._grand_modal.is_open() != done, "Tapping the resort must open its games once it's finished")
		if done:
			for shop: int in [MergeBoard.ICE_WORKSHOP, MergeBoard.SKI_SHOP, MergeBoard.ICE_CABIN]:
				_assert(home._resort_modal._subtitle_label.text.contains(Loc.t(MergeBoard.item_name_key(shop + 1))), "It must name the building that has the game")
		home.queue_free()
		await get_tree().process_frame
	SaveManager.set_merge_items({}, true)
	SaveManager.set_merge_plots(plots)
	SaveManager.set_merge_items(items, true, null, null, grand)
	SaveManager.set_music_enabled(music)


func _test_fruit_shooter() -> void:
	# The rules.
	var g := FruitShoot.new(5)
	var types := func(events: Array[Dictionary]) -> Array: return events.map(func(e: Dictionary) -> String: return e["type"])
	var throw_at := func(rules: FruitShoot, angle: float) -> Array:
		rules.angle = angle
		rules.throw_fruit()
		var all := []
		for i in range(200):
			all.append_array(types.call(rules.tick(0.02)))
			if rules.is_ready() or rules.is_over():
				break
		return all
	_assert(g.fruits.size() == FruitShoot.COLUMNS * FruitShoot.START_ROWS and g.rows_used() == FruitShoot.START_ROWS, "A round must start with five full rows")
	_assert(g.fruits.values().has(g.kind) and g.fruits.values().has(g.next), "Only fruits that are up there may come")
	for cell: Vector2i in g.fruits:
		for other in g.neighbors(cell):
			_assert(absf(g.place(cell).distance_to(g.place(other)) - 20.0) < 0.2, "Neighbors must touch")
	g.aim_at(Vector2(90, 400))
	_assert(absf(g.angle) <= FruitShoot.MOST_ANGLE, "It must never be thrown down")
	for i in range(41):
		var way := g.trace((i / 20.0 - 1.0) * FruitShoot.MOST_ANGLE)
		var path: PackedVector2Array = way["path"]
		_assert(not g.fruits.has(way["cell"]) and way["cell"].x >= 0 and way["cell"].x < FruitShoot.COLUMNS, "A throw must end in a free cell")
		for at in path:
			_assert(at.x >= FruitShoot.LEFT - 0.1 and at.x <= FruitShoot.RIGHT + 0.1, "It must stay between the palms")
		_assert(path[-1].distance_to(g.place(way["cell"])) < 16.0, "It must stick where it stopped")
	# Two strawberries with a grape hanging on them, and a lemon that stays.
	g.fruits = {Vector2i(3, 0): 0, Vector2i(4, 0): 0, Vector2i(0, 0): 1}
	var under := g.neighbors(Vector2i(3, 0)).filter(func(c: Vector2i) -> bool: return c.y == 1)
	g.fruits[under[0]] = 4
	var free: Vector2i = under[1]
	g.kind = 0
	g.next = 1
	var events: Array[Dictionary] = []
	g._land(free, 0, events)
	_assert(types.call(events) == ["land", "pop", "drop"] and g.fruits == {Vector2i(0, 0): 1}, "Three of a kind must pop and drop what hangs on them")
	_assert(g.score == 3 * FruitShoot.POP_POINTS + FruitShoot.DROP_POINTS and g.cleared == 4 and g.streak == 1, "Dropped ones must count double")
	_assert(g.kind == 1 and g.next == 1, "What comes next must still be up there")
	g._wait = 0.0
	_assert(not g.swap(), "Two of a kind can't trade places")
	g.fruits = {Vector2i(3, 0): 0, Vector2i(4, 0): 0}
	events.clear()
	g._land(Vector2i(5, 0), 0, events)
	_assert(types.call(events) == ["land", "pop", "clear", "rows"] and g.score == 5 + 6 + FruitShoot.CLEAR_POINTS and g.rows_used() == FruitShoot.START_ROWS, "Clearing everything must pay a bonus and bring new rows")
	events.clear()
	g.fruits = {Vector2i(0, 0): 0, Vector2i(7, 0): 1}
	g._land(Vector2i(4, 0), 2, events)
	_assert(g.streak == 0, "A miss must end the streak")
	g.done = g.goal() - 1
	g.fruits = {Vector2i(3, 0): 0, Vector2i(4, 0): 0, Vector2i(0, 0): 1}
	events.clear()
	g._land(Vector2i(5, 0), 0, events)
	_assert(g.level == 2 and g.done == 2 and types.call(events).has("level") and g.rows_used() >= FruitShoot.LEAST_ROWS, "Enough fruits must bring the next level")
	for sd in range(1, 4):
		var idle := FruitShoot.new(sd)
		var rows := 0
		for i in range(300):
			if idle.is_over():
				break
			rows += (throw_at.call(idle, 0.0) as Array).count("rows")
			_assert(idle._loose().is_empty(), "Nothing may hang in the air")
		_assert(idle.is_over() and idle.thrown < 300 and idle.rows_used() > FruitShoot.ROWS, "Fruits down at the flags must end the round")
		var wild := FruitShoot.new(sd)
		for i in range(300):
			if wild.is_over():
				break
			rows += (throw_at.call(wild, sin(i * 2.4) * 1.2) as Array).count("rows")
		_assert(wild.is_over() and wild.score > 0 and rows > 0, "Even wild throws must pop something, and new rows must come")

	# The scene, played by touch.
	var mode := GameMode.Mode.SHOOTER
	var music := SaveManager.is_music_enabled()
	var items := SaveManager.get_merge_items().duplicate()
	var grand := SaveManager.get_grand().duplicate(true)
	SaveManager.set_music_enabled(false)
	SaveManager.set_festival_tutorial_seen(mode, false)
	var scene := _festival_scene(mode)
	await get_tree().process_frame
	_assert(scene.is_tutorial_open(), "Fruit Shooter must open its how-to card the first time")
	scene.close_tutorial()
	scene.start_run(7)
	scene.set_process(false)
	var touch := func(x: float, y: float, down: bool, finger: int = 0) -> void:
		var event := _touch_event(scene._to_screen(Vector2(x, scene._row(y))), down)
		event.index = finger
		scene._on_pad_input(event)
	touch.call(40.0, 200.0, true)
	touch.call(150.0, 200.0, true, 1)
	_assert(scene.shoot.angle < -0.4 and scene.shoot.flying.is_empty(), "The first finger must aim")
	touch.call(150.0, 200.0, false, 1)
	touch.call(90.0, 100.0, false)
	_assert(not scene.shoot.flying.is_empty() and absf(scene.shoot.angle) < 0.01, "Letting go must throw it from there")
	touch.call(120.0, 100.0, true)
	touch.call(120.0, 100.0, false)
	_assert(scene.shoot.thrown == 1 and scene._queued, "Letting go too early must wait for the next fruit")
	for i in range(40):
		scene._process(0.05)
	_assert(scene.shoot.thrown == 2 and scene.shoot.is_ready(), "And then throw it")
	scene.shoot.kind = 0
	scene.shoot.next = 1
	touch.call(66.0, 347.0, true)
	touch.call(66.0, 347.0, false)
	_assert(scene.shoot.kind == 1 and scene.shoot.next == 0 and scene.shoot.thrown == 2, "A tap on the plank must swap the two")
	touch.call(60.0, 150.0, true)
	touch.call(60.0, 350.0, false)
	_assert(scene.shoot.thrown == 2 and scene.shoot.kind == 1, "Pulling back to the plank must not throw")
	for i in range(6000):
		if scene.is_over():
			break
		if scene.shoot.is_ready():
			var x := 90.0 + sin(i * 2.4) * 85.0
			touch.call(x, 220.0, true)
			if i % 3 == 0:
				await get_tree().process_frame  # Painted while it aims,
			touch.call(x, 220.0, false)
		if i % 12 == 0:
			await get_tree().process_frame  # and in every kind of state.
		scene._process(0.05)
	_assert(scene.is_over() and scene._over_layer.visible and scene.shoot.cleared > 0, "It must end when the fruits reach the flags")
	_assert(SaveManager.get_high_score(mode) >= scene.current_score(), "The run must count for the best score")
	scene._on_again_pressed()
	_assert(not scene.is_over() and scene.current_score() == 0 and scene._drops.is_empty() and scene.shoot.level == 1, "Play Again must start afresh")
	scene.queue_free()
	await get_tree().process_frame

	# Forest challenge.
	var forest := Vector2i(40, 40)
	SaveManager.set_merge_items({forest: MergeBoard.FOREST})
	SceneManager.forest_challenge = {"cell": forest, "target": 1, "mode": mode}
	var ch := _festival_scene(mode)
	await get_tree().process_frame
	_assert(MergeBoard.challenge_scene(mode) == SceneManager.SHOOTER_SCENE and ch._challenge_label.visible, "A forest challenge must show its target")
	ch.shoot.score = 5
	ch._end_run()
	_assert(not SaveManager.get_merge_items().has(forest), "Beating the target must clear the forest")
	ch.queue_free()
	_assert(FestivalModal.has_picture(mode), "Fruit Shooter must keep its picture")
	await get_tree().process_frame
	SceneManager.forest_result = {}
	SaveManager.set_merge_items({}, true)
	SaveManager.set_merge_items(items, true, null, null, grand)
	SaveManager.set_music_enabled(music)


## A player for Cat Caravan: rides the shortest free way to the nearest treasure (or the gate), or else to
## where there's most room. Returns the way to turn.
func _caravan_way(c: CatCaravan) -> Vector2i:
	var from: Vector2i = c.path[-1]
	var goals: Array = [CatCaravan.GATE + Vector2i.UP] if c.is_open() else c.finds.keys()
	var first := {from: Vector2i.ZERO}
	var queue: Array[Vector2i] = [from]
	while not queue.is_empty():
		var at: Vector2i = queue.pop_front()
		if at != from and goals.has(at):
			return first[at]
		for w in CatCaravan.WAYS:
			var to := at + w
			if not first.has(to) and not c.is_blocked(to) and not (at == from and w == -c.heading):  # It can't turn round.
				first[to] = w if at == from else first[at]
				queue.append(to)
	var best := c.heading
	var most := -1
	for w in CatCaravan.WAYS:
		if c.is_blocked(from + w) or w == -c.heading:
			continue
		var seen := {from + w: true}
		queue = [from + w]
		while not queue.is_empty():
			var at: Vector2i = queue.pop_front()
			for v in CatCaravan.WAYS:
				if not seen.has(at + v) and not c.is_blocked(at + v):
					seen[at + v] = true
					queue.append(at + v)
		if seen.size() > most:
			most = seen.size()
			best = w
	return best


func _test_cat_caravan() -> void:
	# The rules.
	var types := func(events: Array[Dictionary]) -> Array: return events.map(func(e: Dictionary) -> String: return e["type"])
	var c := CatCaravan.new(5)
	_assert(c.camels() == 1 and c.finds.size() == CatCaravan.OUT and c.goal() == 8 and c.path[-1] == CatCaravan.START, "A round must start with one camel and two treasures")
	c.tick(CatCaravan.WAIT * 0.5)
	_assert(c.place(0) == Vector2(CatCaravan.START), "It must wait a moment before it starts")
	_assert(not c.turn(Vector2i.DOWN) and not c.turn(Vector2i.UP), "It can't turn round or turn to where it goes")
	_assert(c.turn(Vector2i.LEFT) and c.turn(Vector2i.UP) and not c.turn(Vector2i.RIGHT), "Two turns must be remembered, no more")
	c.finds.clear()
	c.ruins.clear()
	c._blocked.clear()
	c.tick(CatCaravan.WAIT * 0.5 + 1.9 / c.speed())
	_assert(c.path[-1] == CatCaravan.START + Vector2i(-1, -1) and c.heading == Vector2i.UP, "The turns must come one square after the other")
	# A treasure adds a camel at the end, which goes the same way.
	c.finds = {c.path[-1] + Vector2i.UP: 3}
	var events := c.tick(1.2 / c.speed())
	_assert(types.call(events) == ["find"] and c.camels() == 2 and c.carried == [3] and c.score == CatCaravan.FIND_POINTS, "A treasure must add a camel")
	_assert(c.finds.size() == CatCaravan.OUT and absf(c.place(0).distance_to(c.place(1)) - 1.0) < 0.01 and c.way(1) == Vector2i.UP, "The new camel must follow, and more treasures must come")
	# Its own camels are in the way, but for the last one, which leaves its square in time.
	c.path = [Vector2i(2, 5), Vector2i(3, 5), Vector2i(3, 4), Vector2i(2, 4), Vector2i(2, 5)]
	c.carried = [0, 1, 2]
	c.gone = 1.0
	_assert(c.is_blocked(Vector2i(2, 4)) and c.is_blocked(Vector2i(3, 4)) and not c.is_blocked(Vector2i(3, 5)), "Only the last camel's square may be ridden into")
	_assert(c.is_blocked(Vector2i(-1, 3)) and c.is_blocked(Vector2i(4, -1)), "The walls and the closed gate must block")
	# In front of a wall there's a moment to turn away.
	var wall := CatCaravan.new(2)
	wall.ruins.clear()
	wall._blocked.clear()
	wall.finds.clear()
	wall.path = [Vector2i(2, 2), Vector2i(2, 1), Vector2i(2, 0)]
	wall.gone = 1.0
	wall.wait = 0.0
	_assert(wall.tick(CatCaravan.LATE * 0.7).is_empty() and wall.turn(Vector2i.LEFT) and wall.tick(0.1).is_empty() and wall.heading == Vector2i.LEFT, "A turn just in time must still count")
	var bumped: Array = []
	for i in range(100):
		bumped.append_array(types.call(wall.tick(0.05)))
	_assert(bumped.count("bump") == 1 and wall.is_over() and not wall.turn(Vector2i.UP), "Riding into a wall must end the round")
	# Every level can be ridden: ruins never touch, and every free square can be reached.
	for level in range(1, 14):
		for sd in range(1, 16):
			var l := CatCaravan.new(sd)
			l.level = level
			l._start_level()
			_assert(l.ruins.size() >= mini(4, l.ruin_count()) and l.ruins.size() <= l.ruin_count(), "Level %d must have its ruins (%d)" % [level, l.ruins.size()])
			_assert(l.ruins.values().has(CatCaravan.HEAD) == (level > 1), "The big cat head must come from level 2 on")
			var seen := {CatCaravan.START: true}
			var queue: Array[Vector2i] = [CatCaravan.START]
			while not queue.is_empty():
				var at: Vector2i = queue.pop_front()
				for w in CatCaravan.WAYS:
					if l._inside(at + w) and not l._blocked.has(at + w) and not seen.has(at + w):
						seen[at + w] = true
						queue.append(at + w)
			_assert(seen.size() == CatCaravan.COLUMNS * CatCaravan.ROWS - l._blocked.size() and seen.has(CatCaravan.GATE), "Every square must be reachable (level %d, seed %d)" % [level, sd])
			for y in range(CatCaravan.START.y - 3, CatCaravan.START.y + 1):
				_assert(not l._blocked.has(Vector2i(4, y)), "The way in must be free")
			_assert(l.speed() <= CatCaravan.MOST_SPEED and l.goal() <= CatCaravan.MOST_GOAL, "Speed and goal must have a limit")
	# Whole rounds.
	var home := 0
	var reached := []
	for sd in range(1, 9):
		var run := CatCaravan.new(sd)
		var seconds := 0.0
		while not run.is_over() and seconds < 400.0:
			if run.gone >= 0.5 and run._turns.is_empty() and not run.is_going_home():
				var here := run.gone
				run.gone = 1.0
				var way := _caravan_way(run)
				run.gone = here
				run.turn(way)
			for e in run.tick(0.03):
				if e["type"] == "home":
					home += 1
				elif e["type"] == "level":
					_assert(run.camels() == 1 and run.found == 0 and not run.is_open(), "A new level must start with one camel")
			seconds += 0.03
			_assert(run.finds.keys().all(func(f: Vector2i) -> bool: return not run._blocked.has(f)), "No treasure may lie in a ruin")
		reached.append([run.level, run.score, roundi(seconds)])
	print("Cat Caravan, simple player [level, score, seconds]: ", reached)
	_assert(home >= 9 and reached.any(func(r: Array) -> bool: return r[0] >= 2), "A careful player must get caravans home")

	# The scene, played by touch.
	var mode := GameMode.Mode.CARAVAN
	var music := SaveManager.is_music_enabled()
	var items := SaveManager.get_merge_items().duplicate()
	var grand := SaveManager.get_grand().duplicate(true)
	SaveManager.set_music_enabled(false)
	SaveManager.set_festival_tutorial_seen(mode, false)
	var scene := _festival_scene(mode)
	await get_tree().process_frame
	_assert(scene.is_tutorial_open(), "Cat Caravan must open its how-to card the first time")
	scene.close_tutorial()
	scene.start_run(7)
	scene.set_process(false)
	var swipe := func(way: Vector2i, finger: int = 0) -> void:
		var from := Vector2(90, 200)
		scene._on_pad_input(_touch_event(scene._to_screen(from), true, finger))
		for i in range(1, 4):
			var drag := InputEventScreenDrag.new()
			drag.index = finger
			drag.position = scene._to_screen(from + Vector2(way) * 4.0 * i)
			scene._on_pad_input(drag)
		scene._on_pad_input(_touch_event(scene._to_screen(from + Vector2(way) * 12.0), false, finger))
	swipe.call(Vector2i.LEFT)
	_assert(scene.caravan._turns == [Vector2i.LEFT] and scene._turned, "A swipe must turn the caravan")
	swipe.call(Vector2i.RIGHT)
	_assert(scene.caravan._turns == [Vector2i.LEFT], "A swipe straight back must do nothing")
	var key := InputEventKey.new()
	key.keycode = KEY_DOWN
	key.pressed = true
	scene._unhandled_key_input(key)
	_assert(scene.caravan._turns == [Vector2i.LEFT, Vector2i.DOWN], "The arrow keys must turn it, too")
	scene.start_run(3)
	var went_home := false
	for i in range(9000):
		if scene.is_over():
			break
		var run: CatCaravan = scene.caravan
		if run.gone >= 0.5 and run._turns.is_empty() and run.level == 1 and not run.is_going_home():
			var here := run.gone
			run.gone = 1.0
			var way := _caravan_way(run)
			run.gone = here
			if way != run.heading:
				swipe.call(way)
		went_home = went_home or run.is_going_home()
		if i % 20 == 0:
			await get_tree().process_frame  # Painted now and then, in every kind of state.
		scene._process(0.03)
	_assert(scene.is_over() and scene._over_layer.visible and scene.caravan.found_in_all > 0, "A bump must end the run")
	_assert(went_home and scene.caravan.level == 2, "The caravan must get to the next level through the gate")
	_assert(SaveManager.get_high_score(mode) >= scene.current_score(), "The run must count for the best score")
	scene._on_again_pressed()
	_assert(not scene.is_over() and scene.current_score() == 0 and scene.caravan.camels() == 1 and scene._door == 0.0, "Play Again must start afresh")
	scene.queue_free()
	await get_tree().process_frame

	# Forest challenge, and the empire's menu.
	var forest := Vector2i(40, 40)
	SaveManager.set_merge_items({forest: MergeBoard.FOREST})
	SceneManager.forest_challenge = {"cell": forest, "target": 1, "mode": mode}
	var ch := _festival_scene(mode)
	await get_tree().process_frame
	_assert(MergeBoard.challenge_scene(mode) == SceneManager.CARAVAN_SCENE and ch._challenge_label.visible, "A forest challenge must show its target")
	ch.caravan.score = 5
	ch._end_run()
	_assert(not SaveManager.get_merge_items().has(forest), "Beating the target must clear the forest")
	ch.queue_free()
	_assert(QuickPlayModal.scene_for(mode) == SceneManager.CARAVAN_SCENE and FestivalModal.has_picture(mode), "Cat Caravan must be in Quick Play")
	await get_tree().process_frame
	SceneManager.forest_result = {}
	SaveManager.set_merge_items({}, true)
	SaveManager.set_merge_items(items, true, null, null, grand)
	SaveManager.set_music_enabled(music)


## Quick Play: every mini-game in one list; the ones whose item isn't owned are locked.
func _test_quick_play() -> void:
	var items_before := SaveManager.get_merge_items().duplicate()
	var stash_before: Array[int] = SaveManager.get_stash().duplicate()
	while not SaveManager.get_stash().is_empty():
		SaveManager.take_from_stash(SaveManager.get_stash()[0])
	SaveManager.set_merge_items({Vector2i(0, 0): MergeBoard.BOX})
	for g in QuickPlayModal.GAMES:
		_assert(not QuickPlayModal.is_unlocked(int(g["mode"])), "With no stalls no mini-game may be open (%d)" % int(g["mode"]))
	SaveManager.set_merge_items({Vector2i(0, 0): MergeBoard.JUICE_STAND + 2, Vector2i(4, 4): MergeBoard.FRUIT_SHOP + 1})
	SaveManager.add_to_stash(MergeBoard.GRILL)
	_assert(QuickPlayModal.is_unlocked(GameMode.Mode.NORMAL) and not QuickPlayModal.is_unlocked(GameMode.Mode.FRENZY), "Any Juice Stand tier must open Fruit Drop, and none Frenzy")
	_assert(QuickPlayModal.is_unlocked(GameMode.Mode.JUMBLE), "Any Fruit Shop tier must open Juice Jumble")
	_assert(QuickPlayModal.is_unlocked(GameMode.Mode.SKEWER), "A Grill Stall waiting in the stash must open Skewer Sizzle")
	_assert(not QuickPlayModal.is_unlocked(GameMode.Mode.SLASH), "Slash must stay locked without a Dojo")
	_assert(QuickPlayModal.scene_for(GameMode.Mode.SLASH) == SceneManager.SLASH_SCENE and QuickPlayModal.scene_for(GameMode.Mode.FRENZY) == SceneManager.GAME_SCENE, "Each mode must open its own scene")

	var modal := QuickPlayModal.new()
	get_tree().root.add_child(modal)
	modal.open()
	await get_tree().process_frame
	_assert(modal._list.get_child_count() == QuickPlayModal.GAMES.size(), "Quick Play must list every mini-game, locked ones too")
	var played := []
	var wanted := []
	modal.play_pressed.connect(func(m: int) -> void: played.append(m))
	modal.unlock_pressed.connect(func(id: int) -> void: wanted.append(id))
	modal.get_row_button(GameMode.Mode.SLASH).pressed.emit()
	_assert(played.is_empty() and wanted == [MergeBoard.DOJO], "A locked game's button must point to the item that unlocks it")
	modal.open()
	await get_tree().process_frame
	modal.get_row_button(GameMode.Mode.JUMBLE).pressed.emit()
	_assert(played == [GameMode.Mode.JUMBLE], "An open game's Play must start it")
	modal.queue_free()

	# The island's top bar has the button.
	var island: Control = (load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	get_tree().root.add_child(island)
	await get_tree().process_frame
	_assert(is_instance_valid(island._quick_button) and island._quick_button.is_inside_tree(), "The island must have a Quick Play button")
	island._quick_button.pressed.emit()
	await get_tree().process_frame
	_assert(island._quick_modal.is_open(), "The Quick Play button must open the list")
	island.queue_free()
	await get_tree().process_frame

	while not SaveManager.get_stash().is_empty():
		SaveManager.take_from_stash(SaveManager.get_stash()[0])
	for id in stash_before:
		SaveManager.add_to_stash(id)
	SaveManager.set_merge_items(items_before)


func _test_reset_progress() -> void:
	var backup := FileAccess.get_file_as_bytes(SaveManager.SAVE_PATH)
	var lang_before := SaveManager.get_language()
	var sfx_before := SaveManager.is_sfx_enabled()
	SaveManager.set_music_enabled(false)
	SaveManager.add_cash(500)
	SaveManager.try_update_high_score(999999, GameMode.Mode.SLASH)
	SaveManager.set_merge_items({Vector2i(2, 2): 3}, false)
	SaveManager.add_merge_plot(Vector2i(1, 0))
	SaveManager.discover(4)
	SaveManager.set_merge_tutorial_done(true)
	var resets := [0]
	var on_reset := func() -> void: resets[0] += 1
	SaveManager.progress_reset.connect(on_reset)
	SaveManager.start_goals(["bush"])
	SaveManager.add_away_time(500.0, 500.0)
	SaveManager.reset_progress()
	SaveManager.progress_reset.disconnect(on_reset)
	_assert(not SaveManager.has_goals() and SaveManager.get_away_played() + SaveManager.get_away_offline() == 0.0, "Reset must forget the goals and the time away")
	_assert(resets[0] == 1, "reset_progress must emit progress_reset")
	_assert(SaveManager.get_cash() == 0, "Reset must empty the wallet")
	_assert(SaveManager.get_high_score(GameMode.Mode.SLASH) == 0, "Reset must clear high scores")
	_assert(SaveManager.get_merge_items().is_empty() and not SaveManager.is_merge_started(), "Reset must clear the island")
	_assert(SaveManager.get_merge_plots() == [Vector2i.ZERO], "Reset must keep only the starting plot")
	_assert(not SaveManager.is_discovered(4) and SaveManager.is_discovered(0), "Reset must clear the fruit collection")
	_assert(not SaveManager.is_merge_tutorial_done(), "Reset must bring the tutorial back")
	_assert(SaveManager.get_language() == lang_before and SaveManager.is_sfx_enabled() == sfx_before and not SaveManager.is_music_enabled(), "Reset must keep language, sound and music settings")
	# The reset also hits the disk, not just memory.
	SaveManager._load()
	_assert(SaveManager.get_cash() == 0 and SaveManager.get_merge_items().is_empty(), "Reset must be saved to disk")

	# The Settings popup asks for confirmation before resetting.
	var settings := SettingsModal.new()
	add_child(settings)
	await get_tree().process_frame
	var confirmed := [0]
	settings.reset_confirmed.connect(func() -> void: confirmed[0] += 1)
	settings.open()
	settings._reset_button.pressed.emit()
	_assert(settings.is_confirming_reset() and confirmed[0] == 0, "Reset progress must ask for confirmation first")
	settings._confirm_cancel.pressed.emit()
	_assert(not settings.is_confirming_reset() and confirmed[0] == 0, "Cancelling must go back without resetting")
	settings._reset_button.pressed.emit()
	settings._confirm_delete.pressed.emit()
	_assert(confirmed[0] == 1, "Confirming must emit reset_confirmed")
	settings.queue_free()

	# Put the real save back.
	if not backup.is_empty():
		var f := FileAccess.open(SaveManager.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(backup)
		f.close()
		SaveManager._config = ConfigFile.new()
		SaveManager._load()
	SaveManager.set_merge_tutorial_done(true)
	await get_tree().process_frame


func _test_scenes_load_and_instantiate() -> void:
	var paths := [
		"res://scenes/boot/boot.tscn",
		"res://scenes/loading/loading.tscn",
		"res://scenes/merge/merge_game.tscn",
		"res://scenes/game/game.tscn",
		"res://scenes/slash/slash_game.tscn",
		"res://scenes/skewer/skewer_game.tscn",
	]
	for path in paths:
		var packed := ResourceLoader.load(path) as PackedScene
		_assert(packed != null, "Failed to load scene: " + path)
		if packed != null:
			var inst := packed.instantiate()
			_assert(inst != null, "Failed to instantiate scene: " + path)
			if inst != null:
				inst.free()


func _test_fruit_catalog_and_extension() -> void:
	var catalog := FruitCatalog.new()
	var expected_names := [
		"Blueberry", "Cherry", "Strawberry", "Grape", "Kiwi",
		"Lime", "Orange", "Persimmon", "Apple", "Pear",
		"Peach", "Dragonfruit", "Pineapple", "Melon", "Watermelon",
	]
	var expected_px := [10, 12, 14, 16, 18, 20, 24, 28, 32, 36, 40, 44, 48, 56, 64]
	_assert(catalog.get_count() == 15, "Expected 15 default fruits, got %d" % catalog.get_count())

	var prev_radius := 0.0
	for i in range(expected_names.size()):
		var def := catalog.get_fruit(i)
		_assert(def != null, "Missing fruit at level %d" % i)
		if def != null:
			_assert(def.display_name == expected_names[i], "Expected %s at %d, got %s" % [expected_names[i], i, def.display_name])
			_assert(def.radius > prev_radius, "Radius did not strictly increase at level %d" % i)
			_assert(is_equal_approx(def.radius, float(expected_px[i]) * 2.0), "Radius at level %d should be 2x its %dpx sprite" % [i, expected_px[i]])
			_assert(def.texture is AtlasTexture, "Fruit %s must use its spritesheet AtlasTexture" % def.display_name)
			if def.texture is AtlasTexture:
				_assert(int((def.texture as AtlasTexture).region.size.x) == expected_px[i], "Sprite region for %s should be %dpx wide" % [def.display_name, expected_px[i]])
			prev_radius = def.radius

	_assert(is_equal_approx(catalog.get_fruit(14).radius, 128.0), "Expected Watermelon radius 128.0")
	_assert(not catalog.has_next_level(14), "Watermelon (14) should be max level before extension")

	# Verify unlock-filtered spawn selection never returns locked levels
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	for _i in range(25):
		_assert(catalog.pick_spawn_level_for_unlocked(rng, {0: true}) == 0, "Only level 0 unlocked must always pick 0")
	var picked_set := {}
	for _i in range(60):
		var lvl := catalog.pick_spawn_level_for_unlocked(rng, {0: true, 1: true, 5: true, 6: true, 14: true})
		_assert(lvl == 0 or lvl == 1, "Unlocked filter must never pick non-droppable levels (5+) or locked (2..4), got %d" % lvl)
		picked_set[lvl] = true
	_assert(picked_set.has(1), "Unlocked droppable level 1 should appear in spawn pool")

	# Test extending catalog with a 16th fruit (level 15)
	var durian := FruitDefinition.new()
	durian.id = &"durian"
	durian.display_name = "Durian"
	durian.level = 15
	durian.radius = 152.0
	durian.score = 36
	durian.mass = 16.0
	durian.primary_color = Color("#9CCC65")
	durian.secondary_color = Color("#DCE775")
	durian.accent_color = Color("#558B2F")
	durian.outline_color = Color("#33691E")
	catalog.register_fruit(durian)

	_assert(catalog.get_count() == 16, "Expected 16 fruits after register_fruit")
	_assert(catalog.has_next_level(14), "Expected has_next_level(14) == true after extending to 16 fruits")
	_assert(catalog.get_fruit(15).display_name == "Durian", "Expected Durian at level 15")


func _test_sprite_assets_and_power_up_visuals() -> void:
	FruitRegistry.ensure_textures_ready()
	var textures := FruitRegistry.textures
	var catalog := FruitRegistry.catalog
	for i in range(catalog.get_count()):
		_assert(textures.get_texture(i) != null, "Missing sprite texture for level %d" % i)
		_assert(is_equal_approx(textures.get_sprite_scale(i), 4.0), "Level %d sprite should render at 4x pixel scale, got %f" % [i, textures.get_sprite_scale(i)])

	_assert(textures.get_property_icon(FruitProperty.Type.BOMB) != null, "Bomb must use its icon asset")
	_assert(textures.get_property_icon(FruitProperty.Type.NUCLEAR) != null, "Nuclear must use its icon asset")
	for prop in [
		FruitProperty.Type.STICKY,
		FruitProperty.Type.CONCRETE,
		FruitProperty.Type.CHARGED,
		FruitProperty.Type.LOW_GRAVITY,
		FruitProperty.Type.SHADOW,
	]:
		_assert(textures.get_property_icon(prop) == null, "%s should not use an icon" % FruitProperty.get_display_name(prop))
		_assert(textures.get_property_material(prop) != null, "%s must use the tint/outline material" % FruitProperty.get_display_name(prop))
	_assert(textures.get_property_material(FruitProperty.Type.NONE) == null, "Plain fruits must not get a material")
	_assert(
		textures.get_property_material(FruitProperty.Type.STICKY) != textures.get_property_material(FruitProperty.Type.CHARGED),
		"Each tinted property needs its own shared material"
	)

	# A pooled fruit picks up / drops the visuals when configured and returned to the pool.
	var fruit := Fruit.new()
	add_child(fruit)
	var def0 := catalog.get_fruit(0)
	fruit.configure(def0, catalog.get_shape(0), textures.get_texture(0), catalog.get_physics_material(), textures.get_sprite_scale(0), FruitProperty.Type.CHARGED)
	_assert(fruit._sprite.material == textures.get_property_material(FruitProperty.Type.CHARGED), "Charged fruit sprite must use the blue material")
	_assert(not fruit._overlay.visible, "Charged fruit must not show an icon")
	fruit.configure(def0, catalog.get_shape(0), textures.get_texture(0), catalog.get_physics_material(), textures.get_sprite_scale(0), FruitProperty.Type.BOMB)
	_assert(fruit._sprite.material == null, "Bomb fruit sprite must not keep a tint material")
	_assert(fruit._overlay.visible and fruit._overlay.texture == textures.get_property_icon(FruitProperty.Type.BOMB), "Bomb fruit must show the bomb icon")
	fruit.deactivate_to_pool()
	_assert(not fruit._overlay.visible and fruit._sprite.material == null, "Pooled fruit must clear property visuals")
	fruit.free()


func _test_fruit_pool_reuse() -> void:
	var container := Node2D.new()
	add_child(container)
	var pool := FruitPool.new()
	container.add_child(pool)
	pool.initialize(container, Callable())

	var initial_total := pool.get_total_allocated()
	_assert(initial_total == FruitPool.INITIAL_POOL_SIZE, "Expected pre-warmed pool size %d" % FruitPool.INITIAL_POOL_SIZE)

	var f1 := pool.acquire()
	var f2 := pool.acquire()
	_assert(pool.active_fruits.size() == 2, "Expected 2 active fruits")
	var id1 := f1.get_instance_id()

	# Same-frame release must enter quarantine instead of being immediately reused
	pool.release(f1)
	_assert(pool.active_fruits.size() == 1, "Expected 1 active fruit after release")
	_assert(f1.in_pool, "Released fruit should be marked in_pool")
	var f_immediate := pool.acquire()
	_assert(f_immediate.get_instance_id() != id1, "Quarantined fruit must NOT be reused on the same physics frame")

	# After flushing quarantine on the next physics tick, f1 returns to free list and is reused
	pool.flush_quarantine()
	var free_before := pool.get_total_allocated()
	var reused := false
	for _i in range(FruitPool.INITIAL_POOL_SIZE):
		var fn := pool.acquire()
		if fn.get_instance_id() == id1:
			reused = true
			break
	_assert(reused, "Flushed quarantine fruit should be reused without extra allocations")
	_assert(pool.get_total_allocated() == free_before, "Pool should reuse flushed instances without growing")

	pool.release_all()
	_assert(pool.active_fruits.is_empty(), "Expected 0 active fruits after release_all")
	container.queue_free()


func _test_game_board_merge_logic() -> void:
	var board := GameBoard.new()
	add_child(board)
	await get_tree().process_frame

	var catalog := FruitRegistry.catalog
	var def0 := catalog.get_fruit(0)
	var def1 := catalog.get_fruit(1)

	var a := board.fruit_pool.acquire()
	a.configure(def0, catalog.get_shape(0), FruitRegistry.textures.get_texture(0), catalog.get_physics_material(), 1.0)
	a.activate(Vector2(-15.0, 600.0), Vector2.ZERO, false, GameBoard.DANGER_LINE_Y, false)

	var b := board.fruit_pool.acquire()
	b.configure(def0, catalog.get_shape(0), FruitRegistry.textures.get_texture(0), catalog.get_physics_material(), 1.0)
	b.activate(Vector2(15.0, 600.0), Vector2.ZERO, false, GameBoard.DANGER_LINE_Y, false)

	# Simulate duplicate contact reporting from both bodies
	board._on_fruit_merge_contact(a, b)
	board._on_fruit_merge_contact(b, a)
	await get_tree().process_frame

	_assert(board.fruit_pool.active_fruits.size() == 1, "Duplicate contact must produce exactly 1 merged fruit, got %d" % board.fruit_pool.active_fruits.size())
	_assert(board.score == def1.score, "Expected score %d after Blueberry merge, got %d" % [def1.score, board.score])
	if board.fruit_pool.active_fruits.size() == 1:
		var merged := board.fruit_pool.active_fruits[0]
		_assert(merged.level == 1, "Merged fruit should be level 1 (Cherry)")
		_assert(a.in_pool and b.in_pool and merged != a and merged != b, "Quarantined source fruits must stay in pool and not be reused on same frame")

	# Test max-level merge bonus (2 Watermelons)
	board.reset_game()
	var max_lvl := catalog.get_count() - 1
	var max_def := catalog.get_fruit(max_lvl)
	var k1 := board.fruit_pool.acquire()
	k1.configure(max_def, catalog.get_shape(max_lvl), FruitRegistry.textures.get_texture(max_lvl), catalog.get_physics_material(), 1.0)
	k1.activate(Vector2(-50.0, 600.0), Vector2.ZERO, false, GameBoard.DANGER_LINE_Y, false)
	var k2 := board.fruit_pool.acquire()
	k2.configure(max_def, catalog.get_shape(max_lvl), FruitRegistry.textures.get_texture(max_lvl), catalog.get_physics_material(), 1.0)
	k2.activate(Vector2(50.0, 600.0), Vector2.ZERO, false, GameBoard.DANGER_LINE_Y, false)

	board._on_fruit_merge_contact(k1, k2)
	await get_tree().process_frame

	_assert(board.fruit_pool.active_fruits.is_empty(), "Two max-level fruits should merge cleanly with 0 remaining fruits")
	_assert(board.score == catalog.get_max_merge_bonus(max_lvl), "Expected max-level bonus %d, got %d" % [catalog.get_max_merge_bonus(max_lvl), board.score])

	board.queue_free()


func _test_spawn_progression_unlocks() -> void:
	var board := GameBoard.new()
	add_child(board)
	await get_tree().process_frame

	# Empty box: strictly level 0 (Blueberry) for both current and next
	_assert(board.current_level == 0, "Empty box must start with current_level 0 (Blueberry), got %d" % board.current_level)
	_assert(board.next_level == 0, "Empty box must start with next_level 0 (Blueberry), got %d" % board.next_level)
	_assert(board.spawn_progression.is_level_unlocked(0), "Level 0 should be unlocked initially")
	_assert(not board.spawn_progression.is_level_unlocked(1), "Level 1 (Cherry) must start locked")

	# Dropping fruits without merging must only produce level 0
	for i in range(6):
		board._on_drop_requested(float(i * 40 - 100))
		board.dropper.cooldown_timer = 0.0
		board.dropper.has_held_fruit = true
		_assert(board.current_level == 0 and board.next_level == 0, "Before any merge, only Blueberry (0) can be queued")
	for f in board.fruit_pool.active_fruits:
		_assert(f.level == 0, "Dropped fruit before any merge must be level 0, got %d" % f.level)

	# Merging two level-0 fruits unlocks level 1 (Cherry), while level 2 remains locked
	board.reset_game()
	var catalog := FruitRegistry.catalog
	var def0 := catalog.get_fruit(0)
	var a := board.fruit_pool.acquire()
	a.configure(def0, catalog.get_shape(0), FruitRegistry.textures.get_texture(0), catalog.get_physics_material(), 1.0)
	a.activate(Vector2(-10.0, 700.0), Vector2.ZERO, false, GameBoard.DANGER_LINE_Y, false)
	var b := board.fruit_pool.acquire()
	b.configure(def0, catalog.get_shape(0), FruitRegistry.textures.get_texture(0), catalog.get_physics_material(), 1.0)
	b.activate(Vector2(10.0, 700.0), Vector2.ZERO, false, GameBoard.DANGER_LINE_Y, false)
	board._on_fruit_merge_contact(a, b)
	await get_tree().process_frame

	_assert(board.spawn_progression.is_level_unlocked(1), "Merging two Blueberries must unlock level 1 (Cherry)")
	_assert(not board.spawn_progression.is_level_unlocked(2), "Level 2 (Strawberry) must stay locked until merged")

	# Even if higher non-droppable levels (5+) are unlocked, they must never drop
	board.spawn_progression.unlock_level(5)
	board.spawn_progression.unlock_level(6)
	board.spawn_progression.unlock_level(7)
	for _i in range(30):
		board._on_drop_requested(0.0)
		board.dropper.cooldown_timer = 0.0
		board.dropper.has_held_fruit = true
		_assert(board.next_level <= 1, "Only unlocked droppable levels (0, 1) may spawn, got %d" % board.next_level)

	board.queue_free()


func _test_spawn_phases_scale_with_progress() -> void:
	var catalog := FruitRegistry.catalog
	var sp := SpawnProgression.new()
	sp.reset(catalog)
	var rng := RandomNumberGenerator.new()
	rng.seed = 12345

	_assert(sp.get_phase() == 0 and sp.get_max_drop_level() == 0, "Fresh run: phase 0, only Blueberry drops")

	# Make Cherry..Persimmon (levels 1-5): still the opening phase, drops up to Kiwi (4).
	for lvl in range(1, 6):
		sp.unlock_level(lvl)
	_assert(sp.get_phase() == 0 and sp.get_max_drop_level() == 4, "Before Orange, drops stay within the first 5 tiers")
	var early_blue := float(sp.get_drop_chances(catalog).get(0, 0.0))

	# Make Orange (6): near-even odds like Suika.
	sp.unlock_level(6)
	_assert(sp.get_phase() == 1, "Making Orange must enter phase 1")
	var mid_blue := float(sp.get_drop_chances(catalog).get(0, 0.0))
	_assert(mid_blue < early_blue, "Blueberry must get rarer as the run grows (%f -> %f)" % [early_blue, mid_blue])

	# Make up to Dragonfruit (11): Lime and Orange join the drop pool, Blueberry is rare.
	for lvl in range(7, 12):
		sp.unlock_level(lvl)
	_assert(sp.get_max_drop_level() == 6, "Late game must allow drops up to Orange (6), got %d" % sp.get_max_drop_level())
	var late := sp.get_drop_chances(catalog)
	_assert(float(late.get(0, 0.0)) < 0.08, "Late game Blueberry chance must be small, got %f" % float(late.get(0, 0.0)))

	var small_count := 0
	for _i in range(400):
		sp.consume_and_advance(catalog, rng)
		_assert(sp.next_level >= 0 and sp.next_level <= 6, "Late drops must stay within 0..6, got %d" % sp.next_level)
		if sp.next_level <= 1:
			small_count += 1
	_assert(small_count < 100, "Late game must not be flooded with tiny fruits (%d/400 were tier 1-2)" % small_count)

	# Score floor: 500 retires Blueberry, 800 retires Cherry, ... every 300 points.
	sp.current_score = 499
	_assert(sp.get_floor_level() == 0, "No floor below 500 points")
	sp.current_score = 500
	_assert(sp.get_floor_level() == 1, "500 points must retire Blueberry (floor 1)")
	sp.current_score = 800
	_assert(sp.get_floor_level() == 2, "800 points must retire Cherry (floor 2)")
	sp.current_score = 2000
	_assert(sp.get_floor_level() == 6, "2000 points must put the floor at Orange (6), got %d" % sp.get_floor_level())
	var chances := sp.get_drop_chances(catalog)
	var below := 0.0
	for lvl in range(0, 6):
		below += float(chances.get(lvl, 0.0))
	_assert(absf(below - SpawnProgression.BELOW_FLOOR_CHANCE) < 0.005, "Below-floor fruits must keep a small total chance, got %f" % below)
	_assert(float(chances.get(0, 0.0)) > 0.0, "A Blueberry must still be possible (rarely) at 2000 points")
	_assert(sp.get_max_drop_level() == SpawnProgression.MAX_DROP_LEVEL_CAP, "High floor must widen drops up to the cap")
	var under_floor := 0
	for _i in range(1000):
		sp.consume_and_advance(catalog, rng)
		if sp.next_level < 6:
			under_floor += 1
	_assert(under_floor > 0 and under_floor < 120, "Under-floor drops at 2000 points must be rare but possible (%d/1000)" % under_floor)


func _test_continuous_merge_sweep_and_clusters() -> void:
	var board := GameBoard.new()
	add_child(board)
	await get_tree().process_frame

	var catalog := FruitRegistry.catalog
	var def0 := catalog.get_fruit(0)

	# 1. Resting / sleeping touching fruits missed by body_entered must still merge via sweep
	var s1 := board.fruit_pool.acquire()
	s1.configure(def0, catalog.get_shape(0), FruitRegistry.textures.get_texture(0), catalog.get_physics_material(), 1.0)
	s1.activate(Vector2(0.0, 780.0), Vector2.ZERO, false, GameBoard.DANGER_LINE_Y, false)
	s1.sleeping = true

	var s2 := board.fruit_pool.acquire()
	s2.configure(def0, catalog.get_shape(0), FruitRegistry.textures.get_texture(0), catalog.get_physics_material(), 1.0)
	s2.activate(Vector2(def0.radius * 2.0 + 0.5, 780.0), Vector2.ZERO, false, GameBoard.DANGER_LINE_Y, false)
	s2.sleeping = true

	await get_tree().physics_frame
	await get_tree().process_frame
	_assert(board.fruit_pool.active_fruits.size() == 1, "Sweep must merge sleeping touching pair, got %d fruits" % board.fruit_pool.active_fruits.size())
	if board.fruit_pool.active_fruits.size() == 1:
		_assert(board.fruit_pool.active_fruits[0].level == 1, "Merged sleeping pair should produce level 1")

	# 2. 3-way simultaneous cluster must merge exactly one pair, leaving 1 upgraded + 1 original
	board.reset_game()
	var c1 := board.fruit_pool.acquire()
	c1.configure(def0, catalog.get_shape(0), FruitRegistry.textures.get_texture(0), catalog.get_physics_material(), 1.0)
	c1.activate(Vector2(-15.0, 780.0), Vector2.ZERO, false, GameBoard.DANGER_LINE_Y, false)
	var c2 := board.fruit_pool.acquire()
	c2.configure(def0, catalog.get_shape(0), FruitRegistry.textures.get_texture(0), catalog.get_physics_material(), 1.0)
	c2.activate(Vector2(15.0, 780.0), Vector2.ZERO, false, GameBoard.DANGER_LINE_Y, false)
	var c3 := board.fruit_pool.acquire()
	c3.configure(def0, catalog.get_shape(0), FruitRegistry.textures.get_texture(0), catalog.get_physics_material(), 1.0)
	c3.activate(Vector2(0.0, 780.0 - 28.0), Vector2.ZERO, false, GameBoard.DANGER_LINE_Y, false)

	board.merge_resolver.scan_active_contacts(board.fruit_pool.active_fruits)
	board._process_merge_queue()
	_assert(board.fruit_pool.active_fruits.size() == 2, "3-way cluster must produce 2 fruits (1 merged + 1 leftover), got %d" % board.fruit_pool.active_fruits.size())

	# 3. Live physics drop of two Blueberries at identical X must fall, collide, and merge
	board.reset_game()
	board._on_drop_requested(0.0)
	for _i in range(45):
		await get_tree().physics_frame
	board.dropper.cooldown_timer = 0.0
	board.dropper.has_held_fruit = true
	board._on_drop_requested(0.0)
	var merged_live := false
	for _i in range(120):
		await get_tree().physics_frame
		if board.fruit_pool.active_fruits.size() == 1 and board.fruit_pool.active_fruits[0].level == 1:
			merged_live = true
			break
	_assert(merged_live, "Two dropped Blueberries at same X must collide and merge into Cherry in live physics")

	board.queue_free()


func _test_dropper_input_and_no_teleport() -> void:
	var board := GameBoard.new()
	board.position = Vector2(360.0, 200.0)
	add_child(board)
	await get_tree().process_frame

	# Click deep inside the jar (global y = 780 -> local y = 580, local x = 120)
	var click_pos := Vector2(360.0 + 120.0, 200.0 + 580.0)
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	press.position = click_pos
	board._unhandled_input(press)

	var release := InputEventMouseButton.new()
	release.button_index = MOUSE_BUTTON_LEFT
	release.pressed = false
	release.position = click_pos
	board._unhandled_input(release)

	_assert(board.fruit_pool.active_fruits.size() == 1, "Click-release should spawn 1 fruit")
	if board.fruit_pool.active_fruits.size() == 1:
		var dropped := board.fruit_pool.active_fruits[0]
		_assert(is_equal_approx(dropped.position.y, GameBoard.DROP_Y), "Fruit must spawn at DROP_Y (%f), not teleport to click Y (%f)" % [GameBoard.DROP_Y, dropped.position.y])
		_assert(is_equal_approx(dropped.position.x, 120.0), "Fruit must align with click X (120.0), got %f" % dropped.position.x)
		_assert(not dropped.freeze, "Dropped fruit must not be frozen")
		var start_y := dropped.position.y
		for _i in range(10):
			await get_tree().physics_frame
		_assert(dropped.position.y > start_y + 10.0, "Dropped fruit must fall downward under gravity")

	# Rapid click during cooldown must buffer and drop smoothly at DROP_Y once cooldown ends
	var rapid_pos := Vector2(360.0 - 110.0, 200.0 + 500.0)
	var p2 := InputEventMouseButton.new()
	p2.button_index = MOUSE_BUTTON_LEFT
	p2.pressed = true
	p2.position = rapid_pos
	board._unhandled_input(p2)

	var r2 := InputEventMouseButton.new()
	r2.button_index = MOUSE_BUTTON_LEFT
	r2.pressed = false
	r2.position = rapid_pos
	board._unhandled_input(r2)

	for _i in range(30):
		await get_tree().physics_frame
	_assert(board.fruit_pool.active_fruits.size() == 2, "Buffered click during cooldown must drop once cooldown expires, got %d" % board.fruit_pool.active_fruits.size())
	if board.fruit_pool.active_fruits.size() == 2:
		var second := board.fruit_pool.active_fruits[1]
		_assert(second.position.y < 300.0, "Buffered fruit must drop from DROP_Y and fall, not teleport to click Y=500 (pos.y=%f)" % second.position.y)

	# Drag cancellation (e.g. focus loss) must prevent stray drop on release
	var count_before := board.fruit_pool.active_fruits.size()
	var p3 := InputEventMouseButton.new()
	p3.button_index = MOUSE_BUTTON_LEFT
	p3.pressed = true
	p3.position = Vector2(360.0, 400.0)
	board._unhandled_input(p3)
	board.dropper.cancel_drag()
	var r3 := InputEventMouseButton.new()
	r3.button_index = MOUSE_BUTTON_LEFT
	r3.pressed = false
	r3.position = Vector2(360.0, 400.0)
	board._unhandled_input(r3)
	_assert(board.fruit_pool.active_fruits.size() == count_before, "Cancelled drag must not drop on release")

	board.queue_free()


func _test_no_stale_contact_teleport() -> void:
	var board := GameBoard.new()
	add_child(board)
	await get_tree().process_frame

	# 1. A contact between far-apart same-level fruits (e.g. stale data on a recycled body)
	#    must never merge them.
	var far_a := _spawn_test_fruit(board, 0, Vector2(-200.0, 780.0))
	var far_b := _spawn_test_fruit(board, 0, Vector2(200.0, 780.0))
	board._on_fruit_merge_contact(far_a, far_b)
	await get_tree().process_frame
	_assert(not far_a.in_pool and not far_b.in_pool, "Far-apart fruits must not merge from a stale contact")
	_assert(board.fruit_pool.active_fruits.size() == 2, "Stale contact must not spawn a merged fruit")

	# 2. A recycled pool body must start with an empty contact list.
	board.reset_game()
	var settled := _spawn_test_fruit(board, 0, Vector2(0.0, JarContainer.FLOOR_Y - 20.0))
	var neighbour := _spawn_test_fruit(board, 1, Vector2(0.0, JarContainer.FLOOR_Y - 20.0 - 44.0))
	for _i in range(20):
		await get_tree().physics_frame
	board.fruit_pool.release(settled)
	for _i in range(3):
		await get_tree().physics_frame
	var recycled := _spawn_test_fruit(board, 0, Vector2(120.0, GameBoard.DROP_Y))
	_assert(recycled.get_colliding_bodies().is_empty(), "Re-activated fruit must not keep contacts from its previous life")
	await get_tree().physics_frame
	_assert(not recycled.in_pool and recycled.position.y < 200.0, "Freshly dropped fruit must fall from the top, not teleport (y=%f)" % recycled.position.y)
	_assert(not neighbour.in_pool, "Untouched neighbour must stay in place")

	board.queue_free()


func _test_combo_splash_chance() -> void:
	_assert(AudioManager.get_splash_chance(0) == 0.0, "No splash without a combo")
	_assert(AudioManager.get_splash_chance(1) == 0.0, "A single merge must never splash")
	var prev := 0.0
	for combo in range(2, 12):
		var c := AudioManager.get_splash_chance(combo)
		_assert(c > 0.0 and c < 1.0, "Combo x%d splash chance must be a real chance, got %f" % [combo, c])
		_assert(c >= prev, "Splash chance must not drop as the combo grows")
		prev = c


## Every mode has its own looping track, which follows the Music button and stops with its scene.
## The island theme resumes where it was.
func _test_music() -> void:
	var music_before := SaveManager.is_music_enabled()
	var mode_before := SceneManager.selected_mode
	SaveManager.set_music_enabled(true)
	var island: AudioStreamPlayer = AudioManager._island_player
	var game: AudioStreamPlayer = AudioManager._game_player
	var seen := {}
	for mode in GameMode.Mode.values():
		var path: String = AudioManager.MUSIC_PATHS.get(mode, "")
		var wav := load(path) as AudioStreamWAV
		_assert(wav != null and not seen.has(path), "Mode %d must have a track of its own" % mode)
		seen[path] = true
		if wav == null:
			continue
		_assert(wav.loop_mode == AudioStreamWAV.LOOP_FORWARD, "%s must loop" % path)
		_assert(wav.loop_begin == 0 and absf(float(wav.loop_end) / wav.mix_rate - wav.get_length()) < 0.001, "%s must loop as a whole" % path)

	var home := (load(SceneManager.HOME_SCENE) as PackedScene).instantiate()
	add_child(home)
	await get_tree().create_timer(1.0).timeout
	_assert(island.playing and not island.stream_paused, "The island must play its theme")
	_assert(is_equal_approx(island.volume_db, AudioManager.MUSIC_VOLUME_DB), "The theme must fade in fully")
	SaveManager.set_music_enabled(false)
	await get_tree().create_timer(0.6).timeout
	_assert(island.stream_paused, "Music off must silence the theme")
	SaveManager.set_music_enabled(true)
	await get_tree().create_timer(0.3).timeout
	_assert(not island.stream_paused, "Music on must bring the theme back")
	var sfx_before := SaveManager.is_sfx_enabled()
	SaveManager.set_sfx_enabled(false)
	await get_tree().create_timer(0.6).timeout
	_assert(not island.stream_paused, "The Sound button must leave the music alone")
	SaveManager.set_sfx_enabled(sfx_before)
	home.queue_free()
	await get_tree().create_timer(0.6).timeout
	_assert(island.stream_paused, "Leaving the island must pause the theme")
	var left_at := island.get_playback_position()

	for mode in GameMode.Mode.values():
		if mode == GameMode.Mode.MERGE:
			continue
		SceneManager.selected_mode = mode
		var scene := (load(MergeBoard.challenge_scene(mode)) as PackedScene).instantiate()
		add_child(scene)
		await get_tree().create_timer(0.2).timeout
		_assert(game.playing and not game.stream_paused and game.stream.resource_path == AudioManager.MUSIC_PATHS[mode], "Mode %d must play its own track" % mode)
		_assert(island.stream_paused, "The island theme must stay quiet in mode %d" % mode)
		var buttons := scene.find_children("*", "MusicButton", true, false)
		_assert(buttons.size() == 1, "Mode %d must have one Music button, got %d" % [mode, buttons.size()])
		for btn: MusicButton in buttons:
			btn.pressed.emit()
			_assert(not SaveManager.is_music_enabled(), "Mode %d: the Music button must switch the music off" % mode)
			await get_tree().create_timer(0.5).timeout
			_assert(game.stream_paused, "Mode %d: music off must silence its track" % mode)
			btn.pressed.emit()
			_assert(SaveManager.is_music_enabled() and not game.stream_paused, "Mode %d: the Music button must bring its track back" % mode)
		get_tree().paused = false
		scene.queue_free()
		await get_tree().create_timer(0.5).timeout
		_assert(game.stream_paused, "Leaving mode %d must stop its track" % mode)

	AudioManager.play_music(GameMode.Mode.MERGE)
	await get_tree().create_timer(0.3).timeout
	_assert(not island.stream_paused and island.get_playback_position() >= left_at and left_at > 0.5, "The theme must resume where it was (left at %f, now %f)" % [left_at, island.get_playback_position()])
	AudioManager.stop_music(GameMode.Mode.MERGE)
	await get_tree().create_timer(0.6).timeout
	SceneManager.selected_mode = mode_before
	SaveManager.set_music_enabled(music_before)


func _test_edge_splatter_layout_and_edges() -> void:
	var game := (ResourceLoader.load("res://scenes/game/game.tscn") as PackedScene).instantiate()
	add_child(game)
	await get_tree().process_frame
	await get_tree().process_frame

	var splatter: EdgeSplatter = game._edge_splatter
	var vp_size: Vector2 = game.get_viewport_rect().size
	_assert(splatter != null, "Game scene must create _edge_splatter")
	_assert(vp_size.x > 0.0 and vp_size.y > 0.0, "Viewport size must be positive")
	_assert(splatter.size == vp_size, "EdgeSplatter must match full viewport size %s, got %s" % [str(vp_size), str(splatter.size)])
	_assert(
		is_zero_approx(splatter.offset_left) and is_zero_approx(splatter.offset_top)
		and is_zero_approx(splatter.offset_right) and is_zero_approx(splatter.offset_bottom),
		"EdgeSplatter full-rect offsets must all be 0.0"
	)

	var w := vp_size.x
	var h := vp_size.y
	var edges: Array[int] = [
		EdgeSplatter.Edge.LEFT,
		EdgeSplatter.Edge.RIGHT,
		EdgeSplatter.Edge.TOP_LEFT,
		EdgeSplatter.Edge.TOP_RIGHT,
		EdgeSplatter.Edge.BOTTOM_LEFT,
		EdgeSplatter.Edge.BOTTOM_RIGHT,
	]
	for edge in edges:
		splatter.clear()
		splatter._spawn_splat(edge, Color.RED, 1.0, 0.0)
		_assert(splatter._splats.size() == 1, "Expected 1 splat for edge %d" % edge)
		var c := splatter._splats[0].center
		match edge:
			EdgeSplatter.Edge.LEFT:
				_assert(c.x < w * 0.25, "LEFT splat x (%f) must stay on left edge" % c.x)
				_assert(c.y >= h * 0.28 and c.y <= h * 0.72, "LEFT splat y (%f) must be in middle band" % c.y)
			EdgeSplatter.Edge.RIGHT:
				_assert(c.x > w * 0.75, "RIGHT splat x (%f) must stay on right edge" % c.x)
				_assert(c.y >= h * 0.28 and c.y <= h * 0.72, "RIGHT splat y (%f) must be in middle band" % c.y)
			EdgeSplatter.Edge.TOP_LEFT:
				_assert(c.x < w * 0.25, "TOP_LEFT splat x (%f) must stay on left edge" % c.x)
				_assert(c.y >= h * 0.10 and c.y <= h * 0.25, "TOP_LEFT splat y (%f) must be in top band" % c.y)
			EdgeSplatter.Edge.TOP_RIGHT:
				_assert(c.x > w * 0.75, "TOP_RIGHT splat x (%f) must stay on right edge" % c.x)
				_assert(c.y >= h * 0.10 and c.y <= h * 0.25, "TOP_RIGHT splat y (%f) must be in top band" % c.y)
			EdgeSplatter.Edge.BOTTOM_LEFT:
				_assert(c.x < w * 0.25, "BOTTOM_LEFT splat x (%f) must stay on left edge" % c.x)
				_assert(c.y >= h * 0.72 and c.y <= h * 0.86, "BOTTOM_LEFT splat y (%f) must be in bottom band" % c.y)
			EdgeSplatter.Edge.BOTTOM_RIGHT:
				_assert(c.x > w * 0.75, "BOTTOM_RIGHT splat x (%f) must stay on right edge" % c.x)
				_assert(c.y >= h * 0.72 and c.y <= h * 0.86, "BOTTOM_RIGHT splat y (%f) must be in bottom band" % c.y)

	splatter.clear()
	var saw_left := false
	var saw_right := false
	var saw_top := false
	var saw_middle := false
	var saw_bottom := false
	for _i in range(6):
		splatter.splash(PackedColorArray([Color.RED, Color.YELLOW]), 4)
		for s in splatter._splats:
			if s.center.x < w * 0.5:
				saw_left = true
			else:
				saw_right = true
			if s.center.y < h * 0.3:
				saw_top = true
			elif s.center.y <= h * 0.7:
				saw_middle = true
			else:
				saw_bottom = true
	_assert(saw_left and saw_right, "Splashes must span both left and right edges")
	_assert(saw_top and saw_middle and saw_bottom, "Splashes must span top, middle, and bottom regions")

	game.queue_free()


func _test_danger_detector_rules() -> void:
	var detector := DangerDetector.new()
	detector.line_y = 160.0
	detector.grace_duration = 2.0
	detector.settled_overflow_delay = 0.6
	add_child(detector)

	var game_over_count := [0]
	detector.game_over_triggered.connect(func(): game_over_count[0] += 1)

	# 1. Proximity test: fruit sitting 1px below line_y -> must NOT trigger
	var f_prox := Fruit.new()
	f_prox.radius = 30.0
	f_prox.in_pool = false
	f_prox.is_dropped = true
	f_prox.position = Vector2(0.0, detector.line_y + 1.0 + f_prox.radius)
	detector.evaluate([f_prox], 0.1)
	_assert(not detector.is_triggered, "Proximity 1px below danger line must NOT trigger")

	# 2. Top-to-bottom drop test: newly dropped fruit falling fast downward through line_y -> must NOT trigger
	detector.reset()
	var f_drop := Fruit.new()
	f_drop.radius = 30.0
	f_drop.in_pool = false
	f_drop.is_dropped = true
	f_drop.has_been_below_danger_line = false
	f_drop.linear_velocity = Vector2(0.0, 300.0)
	f_drop.position = Vector2(0.0, detector.line_y - 10.0 + f_drop.radius)
	detector.evaluate([f_drop], 0.1)
	_assert(not detector.is_triggered, "Top-to-bottom falling fruit must NOT trigger danger glow")

	# 3. Bottom-to-top rise test: fruit goes below line_y, then rises across line_y -> triggers & fires game_over
	detector.reset()
	game_over_count[0] = 0
	var f_rise := Fruit.new()
	f_rise.radius = 30.0
	f_rise.in_pool = false
	f_rise.is_dropped = true
	f_rise.position = Vector2(0.0, detector.line_y + 5.0 + f_rise.radius)
	detector.evaluate([f_rise], 0.1)
	_assert(not detector.is_triggered, "Fruit below line_y should not trigger")
	_assert(f_rise.has_been_below_danger_line, "Fruit below line_y should record has_been_below_danger_line")

	f_rise.position = Vector2(0.0, detector.line_y - 8.0 + f_rise.radius)
	for _i in range(20):
		detector.evaluate([f_rise], 0.1)
	_assert(detector.is_triggered, "Bottom-to-top crossing must trigger danger detector")
	_assert(game_over_count[0] == 1, "Game over should fire after grace_duration, fired %d times" % game_over_count[0])

	# 4. Recovery test: briefly breaches bottom -> top for 0.5s, then falls back below line_y -> resets
	detector.reset()
	game_over_count[0] = 0
	var f_rec := Fruit.new()
	f_rec.radius = 30.0
	f_rec.in_pool = false
	f_rec.is_dropped = true
	f_rec.position = Vector2(0.0, detector.line_y + 6.0 + f_rec.radius)
	detector.evaluate([f_rec], 0.1)
	f_rec.position = Vector2(0.0, detector.line_y - 8.0 + f_rec.radius)
	detector.evaluate([f_rec], 0.5)
	_assert(detector.is_triggered, "Expected trigger during brief upward breach")
	f_rec.position = Vector2(0.0, detector.line_y + 12.0 + f_rec.radius)
	detector.evaluate([f_rec], 0.1)
	_assert(not detector.is_triggered, "Expected recovery when fruit drops back below line_y")
	_assert(not detector.game_over_emitted and game_over_count[0] == 0, "Game over must not emit after recovery")

	# 5. Resting overflow soft-lock guard
	detector.reset()
	var f_rest := Fruit.new()
	f_rest.radius = 30.0
	f_rest.in_pool = false
	f_rest.is_dropped = true
	f_rest.has_been_below_danger_line = false
	f_rest.has_collided = true
	f_rest.linear_velocity = Vector2.ZERO
	f_rest.position = Vector2(0.0, detector.line_y - 12.0 + f_rest.radius)
	detector.evaluate([f_rest], 0.2)
	_assert(not detector.is_triggered, "Stationary perched fruit should not trigger before settled_overflow_delay")
	detector.evaluate([f_rest], 0.5)
	_assert(detector.is_triggered, "Stationary perched fruit must trigger after settled_overflow_delay to prevent soft-lock")

	f_prox.free()
	f_drop.free()
	f_rise.free()
	f_rec.free()
	f_rest.free()
	detector.queue_free()


func _spawn_test_fruit(
	board: GameBoard,
	lvl: int,
	pos: Vector2,
	prop: FruitProperty.Type = FruitProperty.Type.NONE,
	lin_vel: Vector2 = Vector2.ZERO
) -> Fruit:
	var catalog := FruitRegistry.catalog
	var def := catalog.get_fruit(lvl)
	var f := board.fruit_pool.acquire()
	f.configure(
		def,
		catalog.get_shape(lvl),
		FruitRegistry.textures.get_texture(lvl),
		catalog.get_physics_material_for_property(prop),
		FruitRegistry.textures.get_sprite_scale(lvl),
		prop
	)
	f.activate(pos, lin_vel, false, GameBoard.DANGER_LINE_Y, false)
	return f


func _test_modes_and_save_manager() -> void:
	var prev_normal := SaveManager.get_high_score(GameMode.Mode.NORMAL)
	var prev_frenzy := SaveManager.get_high_score(GameMode.Mode.FRENZY)

	# Verify Normal vs Frenzy high scores are independent
	SaveManager.try_update_high_score(prev_normal + 10, GameMode.Mode.NORMAL)
	_assert(SaveManager.get_high_score(GameMode.Mode.NORMAL) == prev_normal + 10, "Normal high score should update independently")
	_assert(SaveManager.get_high_score(GameMode.Mode.FRENZY) == prev_frenzy, "Updating Normal high score must not overwrite Frenzy high score")

	SaveManager.try_update_high_score(prev_frenzy + 25, GameMode.Mode.FRENZY)
	_assert(SaveManager.get_high_score(GameMode.Mode.FRENZY) == prev_frenzy + 25, "Frenzy high score should update independently")

	var board := GameBoard.new()
	add_child(board)
	await get_tree().process_frame

	_assert(board.game_mode == GameMode.Mode.NORMAL, "Default GameBoard mode should be NORMAL")
	_assert(board.current_property == FruitProperty.Type.NONE, "Normal mode must spawn NONE property")
	_assert(board.next_property == FruitProperty.Type.NONE, "Normal mode next_property must be NONE")

	board.set_game_mode(GameMode.Mode.FRENZY)
	_assert(board.game_mode == GameMode.Mode.FRENZY, "set_game_mode should switch to FRENZY")

	# Verify 20% randomized Frenzy property distribution
	var rng := RandomNumberGenerator.new()
	rng.seed = 2026
	var special_count := 0
	var none_count := 0
	var seen_types := {}
	for _i in range(500):
		var p := FruitProperty.pick_for_frenzy(rng)
		if p == FruitProperty.Type.NONE:
			none_count += 1
		else:
			special_count += 1
			seen_types[p] = true
	_assert(none_count > 0 and special_count > 0, "Frenzy property roll must produce both NONE and special properties")
	_assert(special_count >= 60 and special_count <= 140, "Expected ~20%% (60..140/500) special properties, got %d" % special_count)
	_assert(seen_types.size() == FruitProperty.FRENZY_TYPES.size(), "All %d Frenzy property types should appear in randomized rolls" % FruitProperty.FRENZY_TYPES.size())

	# Verify GameBoard in Frenzy mode drops both NONE and special-property fruits
	board._rng.seed = 2026
	board.reset_game()
	var board_none := 0
	var board_special := 0
	for i in range(40):
		board.dropper.cooldown_timer = 0.0
		board.dropper.has_held_fruit = true
		board._on_drop_requested(float((i % 5) * 40 - 80))
	for f in board.fruit_pool.active_fruits:
		if f.fruit_property == FruitProperty.Type.NONE:
			board_none += 1
		else:
			board_special += 1
	_assert(board_none > 0 and board_special > 0, "Frenzy GameBoard drops must include both normal (%d) and special (%d) fruits" % [board_none, board_special])

	board.queue_free()


func _test_frenzy_sticky_property() -> void:
	var board := GameBoard.new()
	add_child(board)
	await get_tree().process_frame
	board.set_game_mode(GameMode.Mode.FRENZY)

	# 1. Stick to jar wall
	var def0 := FruitRegistry.catalog.get_fruit(0)
	var wall_sticky := _spawn_test_fruit(
		board,
		0,
		Vector2(-JarContainer.INNER_HALF_WIDTH + def0.radius - 1.0, 420.0),
		FruitProperty.Type.STICKY,
		Vector2(-80.0, 20.0)
	)
	for _i in range(8):
		await get_tree().physics_frame
		if wall_sticky.is_stuck:
			break
	_assert(wall_sticky.is_stuck, "Sticky fruit touching jar wall must become stuck")
	_assert(wall_sticky.freeze, "Sticky fruit stuck to jar wall must freeze in place")

	# 2. Stick to jar floor
	board.reset_game()
	var floor_sticky := _spawn_test_fruit(
		board,
		0,
		Vector2(0.0, JarContainer.FLOOR_Y - def0.radius - 6.0),
		FruitProperty.Type.STICKY,
		Vector2(0.0, 120.0)
	)
	for _i in range(15):
		await get_tree().physics_frame
		if floor_sticky.is_stuck:
			break
	_assert(floor_sticky.is_stuck and floor_sticky.freeze, "Sticky fruit touching jar floor must stick to floor")

	# 3. Stick magnetically to a different-level fruit without orbiting or clipping, then detach cleanly when target merges
	board.reset_game()
	var base_a := _spawn_test_fruit(board, 1, Vector2(0.0, JarContainer.FLOOR_Y - 28.0), FruitProperty.Type.NONE)
	var sticky_top := _spawn_test_fruit(board, 0, Vector2(14.0, JarContainer.FLOOR_Y - 28.0 - 48.0), FruitProperty.Type.STICKY, Vector2(0.0, 90.0))
	for _i in range(25):
		await get_tree().physics_frame
		if sticky_top.is_stuck:
			break
	_assert(sticky_top.is_stuck and sticky_top.stuck_target == base_a, "Sticky fruit must stick to different-level fruit")

	# Push base_a laterally and run live physics to verify sticky_top follows like a magnet without orbiting or clipping
	base_a.apply_central_impulse(Vector2(180.0, 0.0))
	for _i in range(35):
		await get_tree().physics_frame
	var surface_dist := sticky_top.position.distance_to(base_a.position)
	var expected_dist := sticky_top.radius + base_a.radius
	_assert(absf(surface_dist - expected_dist) < 6.0, "Sticky fruit must stay magnetically on target surface (dist=%f, expected=%f)" % [surface_dist, expected_dist])
	var rel_angle := (sticky_top.position - base_a.position).angle() - base_a.rotation
	var angle_drift := absf(wrapf(rel_angle - sticky_top.stuck_local_angle, -PI, PI))
	_assert(angle_drift < 0.25, "Sticky fruit must not orbit around contact point (angle_drift=%f)" % angle_drift)

	# Merge base_a with another level-1 fruit -> sticky_top must detach cleanly without crashing
	var base_b := _spawn_test_fruit(board, 1, base_a.position + Vector2(base_a.radius * 2.0 - 2.0, 0.0), FruitProperty.Type.NONE)
	board._on_fruit_merge_contact(base_a, base_b)
	await get_tree().process_frame
	_assert(not sticky_top.is_stuck and sticky_top.stuck_target == null, "Sticky fruit must detach cleanly when its target fruit merges")

	# 4. Same-level sticky fruit merges instead of only sticking, and awards merge score
	board.reset_game()
	var s1 := _spawn_test_fruit(board, 0, Vector2(-18.0, 680.0), FruitProperty.Type.STICKY)
	var s2 := _spawn_test_fruit(board, 0, Vector2(18.0, 680.0), FruitProperty.Type.NONE)
	board._on_fruit_merge_contact(s1, s2)
	await get_tree().process_frame
	_assert(board.fruit_pool.active_fruits.size() == 1, "Same-level sticky + normal pair must merge")
	_assert(board.score == FruitRegistry.catalog.get_fruit(1).score, "Merging sticky fruit must award merge score")

	board.queue_free()


func _test_frenzy_bomb_property() -> void:
	var board := GameBoard.new()
	add_child(board)
	await get_tree().process_frame
	board.set_game_mode(GameMode.Mode.FRENZY)

	# 1. Merging a bomb before timer expires disarms it and awards merge score without destroying nearby fruits
	var bystander := _spawn_test_fruit(board, 2, Vector2(90.0, 720.0), FruitProperty.Type.NONE)
	var b1 := _spawn_test_fruit(board, 0, Vector2(-15.0, 720.0), FruitProperty.Type.BOMB)
	_assert(is_equal_approx(b1.bomb_timer, 10.0), "Bomb fruit must start with 10.0s timer")
	var b2 := _spawn_test_fruit(board, 0, Vector2(15.0, 720.0), FruitProperty.Type.NONE)
	board._on_fruit_merge_contact(b1, b2)
	await get_tree().process_frame
	_assert(board.fruit_pool.active_fruits.size() == 2, "Merging bomb must leave merged fruit + bystander intact")
	_assert(not bystander.in_pool, "Bystander must not be destroyed when bomb merges")
	_assert(board.score == FruitRegistry.catalog.get_fruit(1).score, "Merged bomb must award merge score")

	# 2. Expired bomb explodes, destroys itself & nearby fruits, spares distant fruit, and awards 0 score
	board.reset_game()
	var bomb := _spawn_test_fruit(board, 0, Vector2(0.0, 760.0), FruitProperty.Type.BOMB)
	var nearby := _spawn_test_fruit(board, 1, Vector2(60.0, 760.0), FruitProperty.Type.NONE)
	var distant := _spawn_test_fruit(board, 1, Vector2(230.0, 760.0), FruitProperty.Type.NONE)
	bomb.bomb_timer = 0.05
	for _i in range(10):
		await get_tree().physics_frame
		if bomb.in_pool:
			break
	_assert(bomb.in_pool, "Expired bomb must be destroyed")
	_assert(nearby.in_pool, "Nearby fruit within bomb blast radius must be destroyed")
	_assert(not distant.in_pool, "Distant fruit outside bomb blast radius must survive")
	_assert(board.score == 0, "Bomb explosion destruction must award 0 score, got %d" % board.score)

	board.queue_free()


func _test_frenzy_nuclear_property() -> void:
	var board := GameBoard.new()
	add_child(board)
	await get_tree().process_frame
	board.set_game_mode(GameMode.Mode.FRENZY)

	var n1 := _spawn_test_fruit(board, 0, Vector2(-15.0, 720.0), FruitProperty.Type.NUCLEAR)
	var n2 := _spawn_test_fruit(board, 0, Vector2(15.0, 720.0), FruitProperty.Type.NONE)
	var nearby1 := _spawn_test_fruit(board, 1, Vector2(95.0, 720.0), FruitProperty.Type.NONE)
	var nearby2 := _spawn_test_fruit(board, 2, Vector2(-110.0, 720.0), FruitProperty.Type.NONE)
	var far_fruit := _spawn_test_fruit(board, 1, Vector2(0.0, 320.0), FruitProperty.Type.NONE)

	board._on_fruit_merge_contact(n1, n2)
	await get_tree().process_frame

	_assert(nearby1.in_pool and nearby2.in_pool, "Nuclear merge must destroy nearby fruits")
	_assert(not far_fruit.in_pool, "Distant fruit outside nuclear blast radius must survive")
	_assert(board.fruit_pool.active_fruits.size() == 2, "Only leveled-up fruit and far fruit should remain, got %d" % board.fruit_pool.active_fruits.size())

	var expected_merge_score := FruitRegistry.catalog.get_fruit(1).score
	_assert(board.score == expected_merge_score, "Nuclear merge must award ONLY merge score (%d), not points for destroyed fruits, got %d" % [expected_merge_score, board.score])

	var leveled_up: Fruit = null
	for f in board.fruit_pool.active_fruits:
		if f.level == 1 and f != far_fruit:
			leveled_up = f
	_assert(leveled_up != null and leveled_up.fruit_property == FruitProperty.Type.NONE, "Leveled-up fruit from nuclear merge must survive with NONE property")

	board.queue_free()


func _test_frenzy_concrete_property() -> void:
	var board := GameBoard.new()
	add_child(board)
	await get_tree().process_frame
	board.set_game_mode(GameMode.Mode.FRENZY)

	var def0 := FruitRegistry.catalog.get_fruit(0)
	var def1 := FruitRegistry.catalog.get_fruit(1)

	# Place both a different-level fruit AND a same-level fruit in concrete's drop path
	var victim_same := _spawn_test_fruit(board, 0, Vector2(0.0, 520.0), FruitProperty.Type.NONE)
	var victim_diff := _spawn_test_fruit(board, 1, Vector2(0.0, JarContainer.FLOOR_Y - def1.radius), FruitProperty.Type.NONE)
	victim_same.freeze = true
	victim_diff.freeze = true

	var concrete := _spawn_test_fruit(board, 0, Vector2(0.0, GameBoard.DROP_Y), FruitProperty.Type.CONCRETE, Vector2(0.0, 200.0))
	_assert(concrete.is_concrete_crushing(), "Dropped concrete fruit must start in crushing state")

	for _i in range(120):
		await get_tree().physics_frame
		if concrete.concrete_landed:
			break

	_assert(concrete.concrete_landed, "Concrete fruit must land on the jar floor")
	_assert(victim_same.in_pool, "Falling concrete must destroy same-level fruit in path without merging")
	_assert(victim_diff.in_pool, "Falling concrete must destroy different-level fruit on floor")
	_assert(board.score == 0, "Concrete crush destruction must award 0 score, got %d" % board.score)
	_assert(concrete.collision_layer == Fruit.LAYER_FRUIT, "Landed concrete must restore normal fruit collision layer")

	# After landing on floor, concrete stops destroying and can merge normally for score
	var partner := _spawn_test_fruit(board, 0, Vector2(def0.radius * 2.0 + 0.5, concrete.position.y), FruitProperty.Type.NONE)
	for _i in range(15):
		await get_tree().physics_frame
		await get_tree().process_frame
		if board.score > 0:
			break
	_assert(not partner.in_pool or board.score == def1.score, "Landed concrete should merge instead of crushing")
	_assert(board.score == def1.score, "Merging landed concrete must award merge score %d, got %d" % [def1.score, board.score])

	board.queue_free()


func _test_frenzy_charged_property() -> void:
	var board := GameBoard.new()
	add_child(board)
	await get_tree().process_frame
	board.set_game_mode(GameMode.Mode.FRENZY)

	var def0 := FruitRegistry.catalog.get_fruit(0)
	var charged := _spawn_test_fruit(
		board,
		0,
		Vector2(0.0, JarContainer.FLOOR_Y - def0.radius - 120.0),
		FruitProperty.Type.CHARGED,
		Vector2(0.0, 420.0)
	)
	_assert(charged.physics_material_override.bounce > 0.8, "Charged fruit must have high-bounce physics material")

	var bounced_up := false
	for _i in range(40):
		await get_tree().physics_frame
		if charged.has_collided and charged.linear_velocity.y < -150.0:
			bounced_up = true
			break
	_assert(bounced_up, "Charged fruit must bounce strongly upward after hitting floor")

	# Merging charged fruit clears charged property and restores normal physics material
	var other := _spawn_test_fruit(board, 0, charged.position + Vector2(def0.radius * 1.6, 0.0), FruitProperty.Type.NONE)
	board._on_fruit_merge_contact(charged, other)
	await get_tree().process_frame
	_assert(board.fruit_pool.active_fruits.size() == 1, "Charged + normal same-level pair must merge")
	if board.fruit_pool.active_fruits.size() == 1:
		var merged := board.fruit_pool.active_fruits[0]
		_assert(merged.fruit_property == FruitProperty.Type.NONE, "Merged fruit must clear CHARGED property")
		_assert(merged.physics_material_override == FruitRegistry.catalog.get_physics_material(), "Merged fruit must restore normal physics material")
	_assert(board.score == FruitRegistry.catalog.get_fruit(1).score, "Merging charged fruit must award merge score")

	board.queue_free()


func _test_frenzy_waves_and_obstacle_progression() -> void:
	# 1. Obstacle unlock progression & escalating spawn probability
	var w1 := FruitProperty.get_available_types_for_wave(1)
	_assert(not w1.has(FruitProperty.Type.BOMB) and not w1.has(FruitProperty.Type.CONCRETE) and not w1.has(FruitProperty.Type.NUCLEAR), "Wave 1 must not spawn Bomb, Concrete, or Nuclear obstacles")
	_assert(w1.has(FruitProperty.Type.STICKY) and w1.has(FruitProperty.Type.CHARGED) and w1.has(FruitProperty.Type.LOW_GRAVITY) and w1.has(FruitProperty.Type.SHADOW), "Wave 1 must include Sticky, Charged, Low Gravity, and Shadow")

	var w2 := FruitProperty.get_available_types_for_wave(2)
	_assert(w2.has(FruitProperty.Type.BOMB) and not w2.has(FruitProperty.Type.CONCRETE) and not w2.has(FruitProperty.Type.NUCLEAR), "Wave 2 must unlock Bomb only")
	_assert(FruitProperty.get_obstacle_unlocked_at_wave(2) == FruitProperty.Type.BOMB, "Wave 2 unlock helper must return BOMB")

	var w4 := FruitProperty.get_available_types_for_wave(4)
	_assert(w4.has(FruitProperty.Type.BOMB) and w4.has(FruitProperty.Type.CONCRETE) and not w4.has(FruitProperty.Type.NUCLEAR), "Wave 4 must unlock Concrete")
	_assert(FruitProperty.get_obstacle_unlocked_at_wave(4) == FruitProperty.Type.CONCRETE, "Wave 4 unlock helper must return CONCRETE")

	var w6 := FruitProperty.get_available_types_for_wave(6)
	_assert(w6.size() == FruitProperty.FRENZY_TYPES.size() and w6.has(FruitProperty.Type.NUCLEAR), "Wave 6 must unlock Nuclear alongside all properties")
	_assert(FruitProperty.get_obstacle_unlocked_at_wave(6) == FruitProperty.Type.NUCLEAR, "Wave 6 unlock helper must return NUCLEAR")

	var c1 := FruitProperty.get_spawn_chance_for_wave(1)
	var c2 := FruitProperty.get_spawn_chance_for_wave(2)
	var c4 := FruitProperty.get_spawn_chance_for_wave(4)
	var c6 := FruitProperty.get_spawn_chance_for_wave(6)
	var c7 := FruitProperty.get_spawn_chance_for_wave(7)
	var c9 := FruitProperty.get_spawn_chance_for_wave(9)
	var c20 := FruitProperty.get_spawn_chance_for_wave(20)
	_assert(c1 < c2 and c2 < c4 and c4 < c6 and c6 < c7 and c7 < c9, "Property spawn chance must strictly increase across waves")
	_assert(c20 <= FruitProperty.FRENZY_MAX_SPAWN_CHANCE + 0.0001, "Property spawn chance must cap at FRENZY_MAX_SPAWN_CHANCE")

	# 2. Target score progression (+300 each wave)
	_assert(GameBoard.get_frenzy_wave_target(1) == 300, "Wave 1 target must be 300")
	_assert(GameBoard.get_frenzy_wave_target(2) == 600, "Wave 2 target must be 600")
	_assert(GameBoard.get_frenzy_wave_target(3) == 900, "Wave 3 target must be 900")
	_assert(GameBoard.get_frenzy_wave_target(6) == 1800, "Wave 6 target must be 1800")

	# 3. Board wave state, advance on sufficient score, and game over on timeout
	var board := GameBoard.new()
	add_child(board)
	await get_tree().process_frame
	board.set_game_mode(GameMode.Mode.FRENZY)

	_assert(board.frenzy_wave == 1, "Frenzy must start at Wave 1")
	_assert(is_equal_approx(board.frenzy_wave_timer, GameBoard.FRENZY_WAVE_DURATION), "Wave timer must start at 20.0s")
	_assert(board.frenzy_wave_score == 0 and board.frenzy_wave_target == 300, "Wave 1 must start at 0 / 300")

	var advanced_events: Array[Array] = []
	board.frenzy_wave_advanced.connect(func(nw: int, nt: int, uo: int) -> void:
		advanced_events.append([nw, nt, uo])
	)

	board.frenzy_wave_score = 300
	board.frenzy_wave_timer = 0.01
	board._tick_frenzy_wave(0.05)
	_assert(not board.is_game_over, "Meeting wave score before timer expiry must not end game")
	_assert(board.frenzy_wave == 2, "Meeting Wave 1 score must advance to Wave 2")
	_assert(board.frenzy_wave_score == 0 and board.frenzy_wave_target == 600, "Wave 2 must reset wave_score to 0 and set target to 600")
	_assert(is_equal_approx(board.frenzy_wave_timer, GameBoard.FRENZY_WAVE_DURATION), "Advancing wave must reset timer to 20.0s")
	_assert(advanced_events.size() == 1 and advanced_events[0] == [2, 600, FruitProperty.Type.BOMB], "Advancing to Wave 2 must emit BOMB obstacle unlock")

	# Failing wave 2 (score < 600) must end the run with WAVE_TIMEOUT
	var game_over_count := [0]
	board.game_over.connect(func(_s: int, _nb: bool) -> void: game_over_count[0] += 1)
	board.frenzy_wave_score = 599
	board.frenzy_wave_timer = 0.01
	board._tick_frenzy_wave(0.05)
	_assert(board.is_game_over, "Expiring wave timer below target score must trigger game over")
	_assert(board.game_over_reason == GameBoard.GameOverReason.WAVE_TIMEOUT, "Game over reason must be WAVE_TIMEOUT")
	_assert(game_over_count[0] == 1, "game_over signal must emit once on wave timeout")

	# Normal mode must never time out
	board.set_game_mode(GameMode.Mode.NORMAL)
	board.frenzy_wave_timer = 0.01
	for _i in range(5):
		await get_tree().physics_frame
	_assert(not board.is_game_over, "Normal mode must never trigger Frenzy wave timeout")

	board.queue_free()

	# 4. Game HUD WaveBar visibility & PowerUpModal completeness
	var prev_selected := SceneManager.selected_mode
	SceneManager.selected_mode = GameMode.Mode.FRENZY
	var frenzy_scene := (ResourceLoader.load(SceneManager.GAME_SCENE) as PackedScene).instantiate()
	add_child(frenzy_scene)
	await get_tree().process_frame
	_assert(frenzy_scene._wave_bar.visible, "WaveBar must be visible in Frenzy mode")

	SceneManager.selected_mode = GameMode.Mode.NORMAL
	var normal_scene := (ResourceLoader.load(SceneManager.GAME_SCENE) as PackedScene).instantiate()
	add_child(normal_scene)
	await get_tree().process_frame
	_assert(not normal_scene._wave_bar.visible, "WaveBar must be hidden in Normal mode")
	_assert(PowerUpModal.ENTRIES.size() == 7, "PowerUpModal must list all 7 Frenzy properties")

	frenzy_scene.queue_free()
	normal_scene.queue_free()
	SceneManager.selected_mode = prev_selected


func _test_frenzy_intro_modal() -> void:
	var prev_hidden := SaveManager.is_frenzy_intro_hidden()
	var prev_selected := SceneManager.selected_mode

	SaveManager.set_frenzy_intro_hidden(false)

	# 1. Normal mode must NOT show the Frenzy intro popup
	SceneManager.selected_mode = GameMode.Mode.NORMAL
	var normal_scene := (ResourceLoader.load(SceneManager.GAME_SCENE) as PackedScene).instantiate()
	add_child(normal_scene)
	await get_tree().process_frame
	_assert(not normal_scene._frenzy_intro_modal.is_open(), "Frenzy intro modal must stay closed in Normal mode")
	_assert(not get_tree().paused, "Normal mode must not start paused")
	normal_scene.queue_free()
	await get_tree().process_frame

	# 2. Frenzy mode MUST show the popup, pause the wave timer, and unpause on Start
	SceneManager.selected_mode = GameMode.Mode.FRENZY
	var frenzy_scene := (ResourceLoader.load(SceneManager.GAME_SCENE) as PackedScene).instantiate()
	add_child(frenzy_scene)
	await get_tree().process_frame
	var modal: FrenzyIntroModal = frenzy_scene._frenzy_intro_modal
	_assert(modal.is_open() and modal.visible, "Frenzy intro modal must open before Frenzy starts")
	_assert(get_tree().paused, "Game tree must pause while Frenzy intro modal is open")
	_assert(not modal.is_dont_show_checked(), "Don't show again checkbox must start unchecked")

	for _i in range(5):
		await get_tree().physics_frame
	_assert(is_equal_approx(frenzy_scene._board.frenzy_wave_timer, GameBoard.FRENZY_WAVE_DURATION), "Wave timer must stay paused at 20.0s while intro modal is open")

	# Dismiss without checking "Don't show again" -> unpauses and keeps preference false
	modal._start_button.pressed.emit()
	await modal.closed
	_assert(not modal.is_open() and not modal.visible, "Frenzy intro modal must close after Start pressed")
	_assert(not get_tree().paused, "Game tree must unpause after Frenzy intro modal closes")
	_assert(not SaveManager.is_frenzy_intro_hidden(), "Unchecked checkbox must keep frenzy intro enabled")

	# Restarting opens the intro again; checking the checkbox and pressing Start persists opt-out
	frenzy_scene._on_restart_pressed()
	await get_tree().process_frame
	_assert(modal.is_open() and get_tree().paused, "Restarting Frenzy while not hidden must re-open intro and pause")
	modal.set_dont_show_checked(true)
	_assert(modal.is_dont_show_checked(), "Checkbox helper must reflect checked state")
	modal._start_button.pressed.emit()
	await modal.closed
	_assert(not get_tree().paused, "Closing intro modal after checking opt-out must unpause")
	_assert(SaveManager.is_frenzy_intro_hidden(), "Checking 'Don't show this again' must persist in SaveManager")

	frenzy_scene.queue_free()
	await get_tree().process_frame

	# 3. Subsequent Frenzy session skips the popup when hidden
	var frenzy_skip := (ResourceLoader.load(SceneManager.GAME_SCENE) as PackedScene).instantiate()
	add_child(frenzy_skip)
	await get_tree().process_frame
	_assert(not frenzy_skip._frenzy_intro_modal.is_open(), "Frenzy intro modal must not open when 'Don't show this again' is saved")
	_assert(not get_tree().paused, "Frenzy must start unpaused when intro is hidden")
	frenzy_skip.queue_free()
	await get_tree().process_frame

	SaveManager.set_frenzy_intro_hidden(prev_hidden)
	SceneManager.selected_mode = prev_selected


func _test_frenzy_low_gravity_property() -> void:
	var board := GameBoard.new()
	add_child(board)
	await get_tree().process_frame
	board.set_game_mode(GameMode.Mode.FRENZY)

	var normal_fruit := _spawn_test_fruit(board, 1, Vector2(-80.0, GameBoard.DROP_Y), FruitProperty.Type.NONE, Vector2(0.0, 40.0))
	var low_grav := _spawn_test_fruit(board, 1, Vector2(80.0, GameBoard.DROP_Y), FruitProperty.Type.LOW_GRAVITY, Vector2(0.0, GameBoard.LOW_GRAVITY_DROP_VY))
	_assert(is_equal_approx(low_grav.gravity_scale, Fruit.LOW_GRAVITY_SCALE), "Low Gravity fruit must activate with reduced gravity_scale")

	for _i in range(30):
		await get_tree().physics_frame

	_assert(low_grav.position.y > GameBoard.DROP_Y + 5.0, "Low Gravity fruit must still fall downward")
	_assert(low_grav.position.y < normal_fruit.position.y - 80.0, "Low Gravity fruit must fall much slower than normal fruit (low_grav=%f, normal=%f)" % [low_grav.position.y, normal_fruit.position.y])

	# Merging clears LOW_GRAVITY and restores normal gravity_scale
	var partner := _spawn_test_fruit(board, 1, low_grav.position + Vector2(low_grav.radius * 1.8, 0.0), FruitProperty.Type.NONE)
	board._on_fruit_merge_contact(low_grav, partner)
	await get_tree().process_frame
	var merged_found: Fruit = null
	for f in board.fruit_pool.active_fruits:
		if f.level == 2:
			merged_found = f
			break
	_assert(merged_found != null and merged_found.fruit_property == FruitProperty.Type.NONE, "Merged Low Gravity fruit must become NONE property")
	if merged_found != null:
		_assert(is_equal_approx(merged_found.gravity_scale, 1.0), "Merged fruit must restore gravity_scale == 1.0")

	board.queue_free()


func _test_frenzy_shadow_property() -> void:
	var board := GameBoard.new()
	add_child(board)
	await get_tree().process_frame
	board.set_game_mode(GameMode.Mode.FRENZY)

	# Level 2 (Strawberry) Shadow + Level 2 Normal -> Level 3 (Grape) + 2x Level 2 (Strawberry) shot to each side
	var s1 := _spawn_test_fruit(board, 2, Vector2(-20.0, 680.0), FruitProperty.Type.SHADOW)
	var s2 := _spawn_test_fruit(board, 2, Vector2(20.0, 680.0), FruitProperty.Type.NONE)
	board._on_fruit_merge_contact(s1, s2)
	await get_tree().process_frame

	_assert(board.fruit_pool.active_fruits.size() == 3, "Shadow merge must leave 1 upgraded fruit + 2 side-shot fruits, got %d" % board.fruit_pool.active_fruits.size())
	var level3_count := 0
	var level2_shots: Array[Fruit] = []
	for f in board.fruit_pool.active_fruits:
		_assert(f.fruit_property == FruitProperty.Type.NONE, "Upgraded and shadow-shot fruits must have NONE property")
		if f.level == 3:
			level3_count += 1
		elif f.level == 2:
			level2_shots.append(f)

	_assert(level3_count == 1, "Shadow merge of level 2 must produce one level 3 fruit")
	_assert(level2_shots.size() == 2, "Shadow merge of level 2 must shoot two level 2 fruits")
	if level2_shots.size() == 2:
		var vxs := [level2_shots[0].linear_velocity.x, level2_shots[1].linear_velocity.x]
		vxs.sort()
		_assert(vxs[0] < -100.0 and vxs[1] > 100.0, "Shadow-shot fruits must launch toward opposite left/right sides, got %s" % str(vxs))

	var expected_score := FruitRegistry.catalog.get_fruit(3).score
	_assert(board.score == expected_score, "Shadow merge must award level 3 merge score (%d), got %d" % [expected_score, board.score])

	board.queue_free()


func _test_skin_system() -> void:
	var prev_skin := FruitRegistry.active_skin_id
	var prev_unlocked := SaveManager.get_unlocked_skins()
	var prev_normal := SaveManager._high_score
	var prev_frenzy := SaveManager._frenzy_high_score
	var catalog := FruitRegistry.catalog
	var skins := FruitRegistry.skins

	SaveManager._high_score = 0
	SaveManager._frenzy_high_score = 0
	SaveManager.set_unlocked_skins(PackedStringArray(["classic"]))
	FruitRegistry.set_skin("classic", false)

	_assert(skins.get_count() == 3, "Expected 3 skins, got %d" % skins.get_count())
	for sid in ["classic", "rotten", "livestock"]:
		_assert(skins.has_skin(sid), "Missing skin '%s' in SkinCatalog" % sid)

	_assert(skins.get_skin("classic").unlock_score == 0, "Classic skin unlock_score must be 0")
	_assert(skins.get_skin("rotten").unlock_score == 1000, "Rotten skin unlock_score must be 1000")
	_assert(skins.get_skin("livestock").unlock_score == 2500, "Livestock skin unlock_score must be 2500")

	_assert(FruitRegistry.is_skin_unlocked("classic"), "Classic skin must be unlocked by default")
	_assert(not FruitRegistry.is_skin_unlocked("rotten"), "Rotten skin must start locked")
	_assert(not FruitRegistry.is_skin_unlocked("livestock"), "Livestock skin must start locked")
	_assert(not FruitRegistry.set_skin("rotten", true), "Equipping locked skin 'rotten' must fail")
	_assert(FruitRegistry.active_skin_id == "classic", "Locked skin rejection must keep active_skin_id == 'classic'")

	# SkinModal high-score unlock flow
	var modal := SkinModal.new()
	add_child(modal)
	await get_tree().process_frame
	_assert(modal.get_card_count() == skins.get_count(), "SkinModal card count must match SkinCatalog count")
	modal.open()
	_assert(modal.is_open(), "SkinModal must report is_open() == true after open()")
	await get_tree().process_frame

	var rotten_entry := modal._find_card_entry("rotten")
	var rotten_btn: Button = rotten_entry["button"]
	var rotten_badge_lbl: Label = rotten_entry["badge_label"]
	_assert(
		rotten_badge_lbl.text == Loc.t("skin.score_req", [UITheme.format_number(1000)]),
		"Locked skin card must show score requirement badge, got '%s'" % rotten_badge_lbl.text
	)

	rotten_btn.pressed.emit()
	await get_tree().process_frame
	_assert(not FruitRegistry.is_skin_unlocked("rotten"), "Clicking locked skin must keep 'rotten' locked")
	_assert(
		modal._status_label.visible and modal._status_label.text == Loc.t("skin.locked_hint", [UITheme.format_number(1000), UITheme.format_number(0)]),
		"Clicking locked skin must show score hint"
	)

	var below_unlocks := FruitRegistry.check_score_unlocks(999)
	_assert(below_unlocks.is_empty(), "Score 999 must not unlock any skin")
	_assert(not FruitRegistry.is_skin_unlocked("rotten"), "Score 999 must leave 'rotten' locked")

	var first_unlocks := FruitRegistry.check_score_unlocks(1000)
	_assert(first_unlocks == ["rotten"], "Score 1000 must unlock ['rotten'], got %s" % str(first_unlocks))
	_assert(FruitRegistry.is_skin_unlocked("rotten") and SaveManager.is_skin_unlocked("rotten"), "Score 1000 must persist 'rotten' in SaveManager")
	_assert(not FruitRegistry.is_skin_unlocked("livestock"), "Score 1000 must leave 'livestock' locked")

	var repeat_unlocks := FruitRegistry.check_score_unlocks(1000)
	_assert(repeat_unlocks.is_empty(), "Repeated check_score_unlocks(1000) must be idempotent")

	modal._refresh_cards()
	rotten_btn.pressed.emit()
	await get_tree().process_frame
	_assert(FruitRegistry.active_skin_id == "rotten", "Clicking score-unlocked 'rotten' must equip it")
	_assert(rotten_badge_lbl.text == Loc.t("skin.equipped"), "Unlocked & equipped card must show 'Equipped' badge")

	SaveManager.try_update_high_score(2500, GameMode.Mode.FRENZY)
	_assert(FruitRegistry.is_skin_unlocked("livestock"), "Frenzy high score 2500 must satisfy is_skin_unlocked('livestock')")
	var sync_unlocks := FruitRegistry.sync_score_unlocks()
	_assert(sync_unlocks == ["livestock"], "sync_score_unlocks must persist ['livestock'] from Frenzy best score")

	modal.close()
	_assert(not modal.is_open(), "SkinModal must report is_open() == false after close()")
	modal.queue_free()

	# Unlock livestock for asset & live-refresh verification
	FruitRegistry.unlock_skin("livestock")
	_assert(FruitRegistry.is_skin_unlocked("livestock"), "unlock_skin('livestock') must unlock it")

	# Verify every skin has all 15 AtlasTextures matching classic dimensions, 4x scale, and non-empty palettes
	var classic_def := skins.get_skin("classic")
	for sid in ["classic", "rotten", "livestock"]:
		var skin := skins.get_skin(sid)
		FruitRegistry.set_skin(sid, false)
		for i in range(catalog.get_count()):
			var raw := skin.load_texture(i)
			_assert(raw is AtlasTexture, "Skin '%s' level %d must load an AtlasTexture" % [sid, i])
			var classic_raw := classic_def.load_texture(i)
			if raw is AtlasTexture and classic_raw is AtlasTexture:
				var sz := (raw as AtlasTexture).region.size
				var c_sz := (classic_raw as AtlasTexture).region.size
				_assert(sz == c_sz, "Skin '%s' level %d region size %s must match classic %s" % [sid, i, sz, c_sz])
			_assert(FruitRegistry.textures.get_texture(i) != null, "Skin '%s' baked texture missing for level %d" % [sid, i])
			_assert(is_equal_approx(FruitRegistry.textures.get_sprite_scale(i), 4.0), "Skin '%s' level %d scale must be 4.0" % [sid, i])
			_assert(not FruitRegistry.textures.get_palette(i).is_empty(), "Skin '%s' level %d palette must not be empty" % [sid, i])

	# Invalid skin id must be rejected without changing active skin
	FruitRegistry.set_skin("classic", false)
	var invalid_ok := FruitRegistry.set_skin("nonexistent", false)
	_assert(not invalid_ok, "set_skin('nonexistent') must return false")
	_assert(FruitRegistry.active_skin_id == "classic", "Invalid set_skin must not change active_skin_id")

	# Signal emission and persistence
	var signal_ids: Array[String] = []
	var on_changed := func(new_id: String) -> void: signal_ids.append(new_id)
	FruitRegistry.skin_changed.connect(on_changed)

	var switched := FruitRegistry.set_skin("rotten", true)
	_assert(switched, "Switching from classic to rotten should return true")
	_assert(signal_ids == ["rotten"], "skin_changed must emit ['rotten'], got %s" % str(signal_ids))
	_assert(SaveManager.get_skin_id() == "rotten", "SaveManager.get_skin_id() must persist 'rotten'")

	FruitRegistry.skin_changed.disconnect(on_changed)

	# Live refresh on GameBoard (active fruit + dropper)
	FruitRegistry.set_skin("classic", false)
	var board := GameBoard.new()
	add_child(board)
	await get_tree().process_frame

	var live_fruit := _spawn_test_fruit(board, 0, Vector2(0.0, 720.0))
	FruitRegistry.set_skin("livestock", false)
	var fruit_tex := live_fruit._sprite.texture as AtlasTexture
	var dropper_tex := board.dropper._sprite.texture as AtlasTexture
	_assert(fruit_tex != null and fruit_tex.atlas != null and fruit_tex.atlas.resource_path == "res://assets/skins/livestock/suika_livestock_spritesheet.png", "Active fruit sprite must live-update to livestock spritesheet")
	_assert(dropper_tex != null and dropper_tex.atlas != null and dropper_tex.atlas.resource_path == "res://assets/skins/livestock/suika_livestock_spritesheet.png", "Dropper sprite must live-update to livestock spritesheet")
	board.queue_free()

	# Restore original high scores, unlocked skins, and skin preference
	SaveManager._high_score = prev_normal
	SaveManager._frenzy_high_score = prev_frenzy
	SaveManager.set_unlocked_skins(prev_unlocked)
	if FruitRegistry.is_skin_unlocked(prev_skin):
		FruitRegistry.set_skin(prev_skin, true)
	else:
		FruitRegistry.set_skin(SkinCatalog.DEFAULT_SKIN_ID, true)
	if SaveManager.get_skin_id() != prev_skin:
		SaveManager.set_skin_id(prev_skin)
	SaveManager._save()


func _test_ad_manager_and_banner_layout() -> void:
	_assert(AdManager != null, "AdManager autoload must exist")
	_assert(AdManager.process_mode == Node.PROCESS_MODE_ALWAYS, "AdManager must stay active while paused")
	_assert(not AdManager.get_banner_ad_unit_id().is_empty(), "Banner ad unit ID must not be empty")
	_assert(not AdManager.has_method("show_rewarded_ad"), "Rewarded ads must be removed for Families compliance")
	_assert(AdsConfig.ENABLED or not (AdManager.is_ads_runtime_supported() or AdManager._is_initialized), "Without ads the SDK must stay off")
	_assert(AdManager.TAG_CHILD_DIRECTED, "TAG_CHILD_DIRECTED must be enabled")
	_assert(AdManager.MAX_AD_RATING == RequestConfiguration.MAX_AD_CONTENT_RATING_G, "MAX_AD_RATING must be G")
	var req_cfg: RequestConfiguration = AdManager._build_request_configuration()
	_assert(req_cfg.tag_for_child_directed_treatment == RequestConfiguration.TagForChildDirectedTreatment.TRUE, "Child-directed tag must be TRUE")
	_assert(req_cfg.tag_for_under_age_of_consent == RequestConfiguration.TagForUnderAgeOfConsent.TRUE, "Under-age-of-consent tag must be TRUE")
	_assert(req_cfg.max_ad_content_rating == RequestConfiguration.MAX_AD_CONTENT_RATING_G, "RequestConfiguration max_ad_content_rating must be G")

	AdManager.set_simulated_banner_height_pixels(0)
	var home_scene := (ResourceLoader.load(SceneManager.HOME_SCENE) as PackedScene).instantiate()
	var game_scene := (ResourceLoader.load(SceneManager.GAME_SCENE) as PackedScene).instantiate()
	add_child(home_scene)
	add_child(game_scene)
	await get_tree().process_frame
	await get_tree().process_frame

	var home_top_0: int = home_scene._top_margin.get_theme_constant("margin_top")
	var game_top_0: int = game_scene._top_margin.get_theme_constant("margin_top")
	var hud_bottom_0: float = game_scene._top_hud_bottom
	var board_y_0: float = game_scene._board.position.y

	AdManager.set_simulated_banner_height_pixels(100)
	await get_tree().process_frame
	await get_tree().process_frame

	_assert(home_scene._top_margin.get_theme_constant("margin_top") > home_top_0, "Merge (home) HUD top margin must shift down when top banner is active")
	_assert(game_scene._top_margin.get_theme_constant("margin_top") > game_top_0, "Game HUD top margin must shift down when top banner is active")
	_assert(game_scene._top_hud_bottom > hud_bottom_0, "Game HUD bottom bound must expand for top banner")
	_assert(game_scene._board.position.y > board_y_0, "GameBoard Y must shift down when top banner is active")

	AdManager.set_simulated_banner_height_pixels(-1)
	home_scene.queue_free()
	game_scene.queue_free()
	await get_tree().process_frame


func _test_localization_and_language_modal() -> void:
	var prev_lang := Loc.language
	var prev_saved := SaveManager.get_language()

	var expected_langs: Array[String] = ["en", "id", "ru", "ja", "sk", "cs", "pl", "ms"]
	_assert(Loc.LANGUAGES.size() == expected_langs.size(), "Expected %d languages, got %d" % [expected_langs.size(), Loc.LANGUAGES.size()])
	for code in expected_langs:
		_assert(Loc.LANGUAGES.has(code), "Missing language code '%s' in Loc.LANGUAGES" % code)
		_assert(not Loc.get_language_name(code).is_empty(), "Missing display name for '%s'" % code)
		_assert(not Loc.get_language_subtitle(code).is_empty(), "Missing subtitle for '%s'" % code)

	# Key parity & printf placeholder parity against English
	var en_table := Loc.get_strings("en")
	var placeholder_re := RegEx.new()
	placeholder_re.compile("%(?:\\.\\d+)?[sdf]")
	for code in expected_langs:
		var table := Loc.get_strings(code)
		for key in en_table.keys():
			_assert(table.has(key), "Language '%s' missing translation key '%s'" % [code, key])
			if table.has(key):
				var val := String(table[key])
				_assert(not val.is_empty(), "Language '%s' has empty string for key '%s'" % [code, key])
				var en_ph: Array[String] = []
				for m in placeholder_re.search_all(String(en_table[key])):
					en_ph.append(m.get_string())
				var tr_ph: Array[String] = []
				for m in placeholder_re.search_all(val):
					tr_ph.append(m.get_string())
				_assert(tr_ph == en_ph, "Placeholder mismatch in '%s' key '%s': expected %s, got %s" % [code, key, str(en_ph), str(tr_ph)])

	# Device locale resolution + aliases
	_assert(Loc.resolve_device_language("en") == "en", "Expected 'en' -> 'en'")
	_assert(Loc.resolve_device_language("id") == "id", "Expected 'id' -> 'id'")
	_assert(Loc.resolve_device_language("in") == "id", "Expected legacy 'in' -> 'id'")
	_assert(Loc.resolve_device_language("ru_RU") == "ru", "Expected 'ru_RU' -> 'ru'")
	_assert(Loc.resolve_device_language("ja-JP") == "ja", "Expected 'ja-JP' -> 'ja'")
	_assert(Loc.resolve_device_language("jp") == "ja", "Expected 'jp' -> 'ja'")
	_assert(Loc.resolve_device_language("sk") == "sk", "Expected 'sk' -> 'sk'")
	_assert(Loc.resolve_device_language("cs_CZ") == "cs", "Expected 'cs_CZ' -> 'cs'")
	_assert(Loc.resolve_device_language("cz") == "cs", "Expected 'cz' -> 'cs'")
	_assert(Loc.resolve_device_language("pl") == "pl", "Expected 'pl' -> 'pl'")
	_assert(Loc.resolve_device_language("ms") == "ms", "Expected 'ms' -> 'ms'")
	_assert(Loc.resolve_device_language("zsm") == "ms", "Expected 'zsm' -> 'ms'")
	_assert(Loc.resolve_device_language("xx") == "en", "Expected unknown locale -> 'en'")
	_assert(Loc.resolve_device_language("") == "en", "Expected empty locale -> 'en'")

	# set_language switching, signal emission, persistence, and invalid rejection
	Loc.set_language("en")
	var emitted: Array[String] = []
	var on_lang_changed := func(c: String) -> void: emitted.append(c)
	Loc.language_changed.connect(on_lang_changed)
	_assert(not Loc.set_language("xx"), "Invalid language 'xx' must return false")
	_assert(Loc.language == "en", "Invalid set_language must not alter Loc.language")
	_assert(Loc.set_language("ja"), "Switching en -> ja must return true")
	_assert(emitted == ["ja"], "language_changed must emit ['ja'], got %s" % str(emitted))
	_assert(SaveManager.get_language() == "ja", "SaveManager must persist 'ja'")
	_assert(not Loc.set_language("ja"), "Setting already active language must return false")
	Loc.language_changed.disconnect(on_lang_changed)

	# FlagIcons procedural patterns
	for code in expected_langs:
		_assert(FlagIcons.has_flag(code), "FlagIcons missing support for '%s'" % code)
		var tex := FlagIcons.get_flag(code)
		_assert(tex != null, "FlagIcons returned null texture for '%s'" % code)
		if tex != null:
			var img := tex.get_image()
			_assert(img.get_width() == FlagIcons.FLAG_W and img.get_height() == FlagIcons.FLAG_H, "Flag '%s' size must be %dx%d" % [code, FlagIcons.FLAG_W, FlagIcons.FLAG_H])
			var center_px := img.get_pixel(FlagIcons.FLAG_W / 2, FlagIcons.FLAG_H / 2)
			_assert(center_px.a > 0.9, "Flag '%s' center pixel must be opaque" % code)
	var ru_img := FlagIcons.get_flag("ru").get_image()
	var sk_img := FlagIcons.get_flag("sk").get_image()
	_assert(ru_img.get_pixel(27, 30) != sk_img.get_pixel(27, 30), "Slovakia shield must make its flag visually distinct from Russia")

	# Font fallback coverage across Latin, Polish, Czech/Slovak, Russian, Japanese
	for bold_flag in [false, true]:
		var font := UITheme.get_font(bold_flag)
		for sample_cp in [ord("A"), ord("ł"), ord("č"), ord("П"), ord("あ"), ord("果")]:
			_assert(font.has_char(sample_cp), "Font (bold=%s) missing glyph for U+%04X" % [str(bold_flag), sample_cp])

	# LanguageModal instantiation, card count, open/close, and selection
	Loc.set_language("en")
	var modal := LanguageModal.new()
	add_child(modal)
	await get_tree().process_frame
	_assert(modal.get_card_count() == expected_langs.size(), "LanguageModal card count must match Loc.LANGUAGES")
	modal.open()
	_assert(modal.is_open(), "LanguageModal must report is_open() == true after open()")
	await get_tree().process_frame
	var selected_emits: Array[String] = []
	modal.language_selected.connect(func(c: String) -> void: selected_emits.append(c))
	var ru_entry_btn: Button = modal._card_entries[2]["button"]
	ru_entry_btn.pressed.emit()
	_assert(Loc.language == "ru", "Clicking Russian card must set Loc.language to 'ru'")
	_assert(selected_emits == ["ru"], "LanguageModal must emit language_selected('ru')")
	modal.close()
	_assert(not modal.is_open(), "LanguageModal must report is_open() == false after close()")
	modal.queue_free()

	# Live language switching on the Merge (home) scene and its Settings popup
	Loc.set_language("en")
	var home_scene := (ResourceLoader.load(SceneManager.HOME_SCENE) as PackedScene).instantiate()
	add_child(home_scene)
	await get_tree().process_frame
	Loc.set_language("pl")
	await get_tree().process_frame
	_assert(home_scene._settings_modal._title_label.text == Loc.t("settings.title"), "Settings title must live-update to Polish")
	_assert(Loc.t("settings.title") != Loc.get_strings("en")["settings.title"], "Settings title must be translated to Polish")
	home_scene.queue_free()

	# Restore original language preference
	Loc._apply(prev_lang)
	if SaveManager.get_language() != prev_saved:
		SaveManager.set_language(prev_saved)


func _test_splash_and_loading_config() -> void:
	var boot_packed := ResourceLoader.load(SceneManager.BOOT_SCENE) as PackedScene
	_assert(boot_packed != null, "Boot scene must load")
	if boot_packed != null:
		var boot := boot_packed.instantiate()
		_assert(boot != null, "Boot scene must instantiate")
		if boot != null:
			_assert(is_equal_approx(boot.SPLASH_DURATION, 3.0), "Boot splash duration must be 3.0s")
			_assert(boot.get_node("%TitleLabel").text == "Galih9", "Boot title must be Galih9")
			_assert(boot.get_node("%GodotLogo").texture != null, "Boot GodotLogo must have a texture")
			_assert(boot.get_node("%IntroPlayer").stream != null, "Boot IntroPlayer must have intro.mp3 stream")
			_assert(boot.get_node("Background").texture is GradientTexture2D, "Boot Background must use GradientTexture2D")
			boot.free()

	var loading_packed := ResourceLoader.load(SceneManager.LOADING_SCENE) as PackedScene
	_assert(loading_packed != null, "Loading scene must load")
	if loading_packed != null:
		var loading := loading_packed.instantiate()
		_assert(loading != null, "Loading scene must instantiate")
		if loading != null:
			_assert(is_equal_approx(loading.FAKE_LOAD_DURATION, 3.0), "Loading fake load duration must be 3.0s")
			_assert(is_equal_approx(loading.compute_post_load_progress(0.0, 0.0), 0.0), "Post-load progress at t=0 must equal start_progress")
			_assert(is_equal_approx(loading.compute_post_load_progress(0.0, 1.5), 0.5), "Post-load progress at t=1.5s must be 0.5")
			_assert(loading.compute_post_load_progress(0.25, 2.5) < 1.0, "Post-load progress before 3.0s must be < 1.0")
			_assert(is_equal_approx(loading.compute_post_load_progress(0.25, 3.0), 1.0), "Post-load progress at t=3.0s must reach 1.0")
			loading.free()


class StandInGuard:
	var calls := 0

	func startedWell() -> void:
		calls += 1


## Phones draw with OpenGL, and the start is only reported as good once the island has been open for a while.
func _test_start_guard() -> void:
	_assert(ProjectSettings.get_setting("rendering/renderer/rendering_method.mobile") == "gl_compatibility", "Phones must draw with OpenGL")
	var manifest := FileAccess.get_file_as_string("res://android/build/src/main/AndroidManifest.xml")
	_assert(manifest.contains("org.godotengine.plugin.v2." + SceneManager.START_GUARD), "The start guard must be in the Android manifest")

	var real_scene := get_tree().current_scene
	var guard := StandInGuard.new()
	Engine.time_scale = 20.0
	SceneManager.watch_start(guard)
	await get_tree().create_timer(SceneManager.GOOD_START_SECONDS + 3.0).timeout
	_assert(guard.calls == 0, "The start isn't good before the island is open")
	var island := Node.new()  # The real one would change the save.
	island.scene_file_path = SceneManager.HOME_SCENE
	get_tree().root.add_child(island)
	get_tree().current_scene = island
	await get_tree().create_timer(SceneManager.GOOD_START_SECONDS + 3.0).timeout
	_assert(guard.calls == 1, "The start is good once the island has been open for a while")
	Engine.time_scale = 1.0
	get_tree().current_scene = real_scene
	island.queue_free()
	await get_tree().process_frame


func _test_versioning() -> void:
	# 1. SemVer parsing
	var p1 := AppVersion.parse_semver("1.0.0")
	_assert(p1.valid and p1.major == 1 and p1.minor == 0 and p1.patch == 0, "parse_semver('1.0.0') failed")
	var p2 := AppVersion.parse_semver("2.14.9")
	_assert(p2.valid and p2.major == 2 and p2.minor == 14 and p2.patch == 9, "parse_semver('2.14.9') failed")
	var p3 := AppVersion.parse_semver("v1.2.3")
	_assert(p3.valid and p3.major == 1 and p3.minor == 2 and p3.patch == 3, "parse_semver('v1.2.3') failed")
	var p4 := AppVersion.parse_semver("1.0")
	_assert(p4.valid and p4.major == 1 and p4.minor == 0 and p4.patch == 0, "parse_semver('1.0') failed")
	var p5 := AppVersion.parse_semver("3")
	_assert(p5.valid and p5.major == 3 and p5.minor == 0 and p5.patch == 0, "parse_semver('3') failed")
	var p6 := AppVersion.parse_semver("1.2.3-beta+7")
	_assert(p6.valid and p6.major == 1 and p6.minor == 2 and p6.patch == 3, "parse_semver('1.2.3-beta+7') failed")
	var p_empty := AppVersion.parse_semver("")
	_assert(not p_empty.valid and p_empty.major == 1 and p_empty.minor == 0 and p_empty.patch == 0, "parse_semver('') must fall back to invalid 1.0.0")
	var p_bad := AppVersion.parse_semver("abc")
	_assert(not p_bad.valid and p_bad.major == 1 and p_bad.minor == 0 and p_bad.patch == 0, "parse_semver('abc') must fall back to invalid 1.0.0")

	# 2. Patch bumping
	_assert(AppVersion.bump_patch("1.0.0") == "1.0.1", "bump_patch('1.0.0') must be '1.0.1'")
	_assert(AppVersion.bump_patch("1.0.9") == "1.0.10", "bump_patch('1.0.9') must be '1.0.10'")
	_assert(AppVersion.bump_patch("2.3") == "2.3.1", "bump_patch('2.3') must be '2.3.1'")
	_assert(AppVersion.bump_patch("") == "1.0.1", "bump_patch('') must be '1.0.1'")

	# 3. Runtime ProjectSettings version helpers
	# Compared with project.godot rather than a fixed number, since every export bumps it.
	var version_cfg := ConfigFile.new()
	_assert(version_cfg.load("res://project.godot") == OK, "project.godot must load as ConfigFile")
	var expected_version := str(version_cfg.get_value("application", "config/version", ""))
	_assert(bool(AppVersion.parse_semver(expected_version).valid), "project.godot config/version must be valid SemVer, got '%s'" % expected_version)
	_assert(AppVersion.get_version_string() == expected_version, "Expected AppVersion.get_version_string() == '%s', got '%s'" % [expected_version, AppVersion.get_version_string()])
	_assert(AppVersion.get_display_version() == "v" + expected_version, "Expected AppVersion.get_display_version() == 'v%s', got '%s'" % [expected_version, AppVersion.get_display_version()])

	# 4. ConfigFile version/code bumping helper
	var export_plugin_script := load("res://addons/auto_version/auto_version_export_plugin.gd")
	_assert(export_plugin_script != null, "AutoVersionExportPlugin script must load")
	if export_plugin_script != null:
		var cfg_empty_name := ConfigFile.new()
		cfg_empty_name.set_value("preset.0", "name", "Android")
		cfg_empty_name.set_value("preset.0.options", "version/code", 2)
		cfg_empty_name.set_value("preset.0.options", "version/name", "")
		cfg_empty_name.set_value("preset.1", "name", "iOS")
		cfg_empty_name.set_value("preset.1.options", "version/code", 10)
		var bumped_code: int = export_plugin_script.bump_config_file_version_code(cfg_empty_name, "Android", "1.0.1")
		_assert(bumped_code == 3, "Expected bumped code 3, got %d" % bumped_code)
		_assert(cfg_empty_name.get_value("preset.0.options", "version/code") == 3, "Android version/code must bump 2 -> 3")
		_assert(cfg_empty_name.get_value("preset.0.options", "version/name") == "", "Empty version/name must remain empty")
		_assert(cfg_empty_name.get_value("preset.1.options", "version/code") == 10, "Non-matching preset iOS must stay untouched")

		var cfg_with_name := ConfigFile.new()
		cfg_with_name.set_value("preset.0", "name", "Android")
		cfg_with_name.set_value("preset.0.options", "version/code", 4)
		cfg_with_name.set_value("preset.0.options", "version/name", "1.0.0")
		var bumped_code2: int = export_plugin_script.bump_config_file_version_code(cfg_with_name, "Android", "1.0.1")
		_assert(bumped_code2 == 5, "Expected bumped code 5, got %d" % bumped_code2)
		_assert(cfg_with_name.get_value("preset.0.options", "version/code") == 5, "Android version/code must bump 4 -> 5")
		_assert(cfg_with_name.get_value("preset.0.options", "version/name") == "1.0.1", "Non-empty version/name must update to '1.0.1'")

	# 5. Project configuration checks
	var project_cfg := ConfigFile.new()
	_assert(project_cfg.load("res://project.godot") == OK, "project.godot must load as ConfigFile")
	var enabled_plugins: PackedStringArray = project_cfg.get_value("editor_plugins", "enabled", PackedStringArray())
	_assert(enabled_plugins.has("res://addons/auto_version/plugin.cfg"), "res://addons/auto_version/plugin.cfg must be enabled in project.godot")

	var export_cfg := ConfigFile.new()
	_assert(export_cfg.load("res://export_presets.cfg") == OK, "export_presets.cfg must load as ConfigFile")
	var preset_code: Variant = export_cfg.get_value("preset.0.options", "version/code", 0)
	_assert(preset_code is int and int(preset_code) > 0, "export_presets.cfg preset.0.options version/code must be a positive int")

	# 6. Settings popup VersionLabel rendering
	var settings := SettingsModal.new()
	add_child(settings)
	await get_tree().process_frame
	_assert(settings._version_label != null, "Settings must have _version_label")
	if settings._version_label != null:
		_assert(settings._version_label.text == AppVersion.get_display_version(), "Settings version label must match AppVersion.get_display_version()")
		_assert(settings._version_label.visible, "Settings version label must be visible")
	settings.queue_free()


class _MockPlayGamesBackend extends RefCounted:
	signal sign_in_result(authenticated: bool, message: String)
	signal score_submitted(leaderboard_id: String, score: int, success: bool, message: String)
	signal leaderboard_error(message: String)

	var configured: bool = true
	var auto_sign_in_ok: bool = true
	var check_sign_in_calls: int = 0
	var sign_in_calls: int = 0
	var submitted_scores: Array[Dictionary] = []
	var achievements: Array[Array] = []
	var shown_leaderboards: Array[String] = []
	var show_all_calls: int = 0

	func isConfigured() -> bool:
		return configured

	func checkSignIn() -> void:
		check_sign_in_calls += 1

	func signIn() -> void:
		sign_in_calls += 1
		if auto_sign_in_ok:
			sign_in_result.emit(true, "")

	func submitScore(leaderboard_id: String, score: int) -> void:
		submitted_scores.append({"id": leaderboard_id, "score": score})
		score_submitted.emit(leaderboard_id, score, true, "")

	func reportAchievement(id: String, count: int, needed: int) -> void:
		achievements.append([id, count, needed])

	func reports_for(id: String) -> Array:
		return achievements.filter(func(report: Array) -> bool: return report[0] == id)

	func showLeaderboard(leaderboard_id: String) -> void:
		shown_leaderboards.append(leaderboard_id)

	func showAllLeaderboards() -> void:
		show_all_calls += 1


## Stands in for the Android plugin and the player's Google account.
class _MockCloudBackend extends _MockPlayGamesBackend:
	signal cloud_loaded(first: String, second: String, conflict: bool)
	signal cloud_saved
	signal cloud_failed(reason: String)

	var stored: Array[String] = [""]  # Two of them while Play Games holds two versions.
	var writes := 0
	var fail := false
	var silent := false  # The write gets through, but the game is closed before it hears so.
	var before_write := Callable()  # Another phone getting in between.

	func cloudLoad() -> void:
		if fail:
			cloud_failed.emit("open")
		else:
			cloud_loaded.emit(stored[0], stored[1] if stored.size() == 2 else "", stored.size() == 2)

	func cloudSave(data: String, expected: String, _description: String, _played: int) -> void:
		if before_write.is_valid():
			before_write.call()
			before_write = Callable()
		var hashes := PackedStringArray()
		for text in stored:
			hashes.append("" if text.is_empty() else text.sha256_text())
		if fail:
			cloud_failed.emit("commit")
		elif ",".join(hashes) != expected:
			cloudLoad()
		else:
			stored = [data]
			writes += 1
			if not silent:
				cloud_saved.emit()


## Puts another phone's save in place ("" for a game just installed) and starts the game on it.
func _use_phone(save: String, cloud: _MockCloudBackend, scene: String = SceneManager.BOOT_SCENE, sign_in: bool = true) -> void:
	PlayGamesManager.set_test_backend(null)
	SaveManager._config = ConfigFile.new()
	SaveManager._config.parse(save)
	SaveManager._config.save(SaveManager.SAVE_PATH)
	SaveManager._config = ConfigFile.new()
	SaveManager._load()
	CloudSave.set_test_scene(scene)
	PlayGamesManager.set_test_backend(cloud)
	if sign_in:
		cloud.sign_in_result.emit(true, "")


func _phone_save() -> String:
	SaveManager._save()
	return SaveManager._config.encode_to_text()


## The save in the account, changed as if by another version of the game.
func _edited(stored: String, key: String, value: Variant) -> String:
	var data: Dictionary = JSON.parse_string(stored)
	data[key] = value
	return JSON.stringify(data)


## An island someone has played on.
func _play_a_bit(cash: int) -> void:
	SaveManager.set_merge_tutorial_done(true)
	SaveManager.set_merge_items({Vector2i(2, 2): 3, Vector2i(4, 2): 5}, false)
	SaveManager.add_cash(cash)


func _test_cloud_save() -> void:
	var backup := FileAccess.get_file_as_bytes(SaveManager.SAVE_PATH)
	var asked: Array = []
	var on_ask := func(choices: Array[Dictionary]) -> void: asked.append(choices)
	CloudSave.choice_needed.connect(on_ask)
	var S := CloudSave.Status
	var HOME := SceneManager.HOME_SCENE
	var cloud := _MockCloudBackend.new()

	# A new game with nothing in the account: nothing is sent yet.
	_use_phone("", cloud)
	_assert(cloud.writes == 0, "A brand-new game must not be sent")

	# Phone A is played on and sends its island. Nothing new, nothing sent.
	_play_a_bit(1000)
	SaveManager.add_rubies(7)
	CloudSave.send_if_changed()
	_assert(cloud.writes == 1 and CloudSave.status == S.SAVED, "Progress must be sent to the account")
	CloudSave.send_if_changed()
	CloudSave.check()
	_assert(cloud.writes == 1, "An unchanged save must not be sent again")
	var phone_a := _phone_save()

	# A new phone gets it back, and keeps its own sound and language.
	_use_phone("[audio]\n\nsfx_enabled=false\n[settings]\n\nlanguage=\"ja\"\n", cloud)
	_assert(SaveManager.get_cash() == 1000 and SaveManager.get_rubies() == 7 and SaveManager.get_merge_items().size() == 2, "A new phone must get the island back")
	_assert(not SaveManager.is_sfx_enabled() and SaveManager.get_language() == "ja", "Sound and language must stay the phone's own")
	_assert(cloud.writes == 1 and asked.is_empty(), "Fetching must not ask or send")
	_assert(String(SaveManager.get_cloud_value("phone", "")).is_empty(), "The new phone must not take over the other one's id")

	# Phone B plays on. Phone A, untouched since, follows without a question.
	SaveManager.add_cash(500)
	CloudSave.send_if_changed()
	var phone_b := _phone_save()
	_assert(cloud.writes == 2, "Phone B must send its progress")
	_use_phone(phone_a, cloud)
	_assert(SaveManager.get_cash() == 1500 and asked.is_empty(), "A phone that wasn't played on must follow the newer save")
	SaveManager.add_cash(1)
	CloudSave.send_if_changed()
	phone_a = _phone_save()

	# The island earning something right after launch isn't a reason to ask. Playing on is.
	_use_phone(phone_b, cloud, SceneManager.BOOT_SCENE, false)
	SaveManager.add_cash(3)
	cloud.sign_in_result.emit(true, "")
	_assert(SaveManager.get_cash() == 1501 and asked.is_empty(), "Cash earned during the check must not cause a question")

	# Both were played on: ask, and until then change nothing on either side.
	_use_phone(phone_b, cloud, HOME, false)
	SaveManager.add_cash(40)
	var b_ahead := _phone_save()
	var before := cloud.stored.duplicate()
	_use_phone(b_ahead, cloud, HOME)
	_assert(asked.size() == 1 and asked[0].size() == 2 and CloudSave.status == S.CHOICE, "Two different islands must be put to the player")
	_assert(int(asked[0][0]["summary"]["cash"]) == 1540 and int(asked[0][1]["summary"]["cash"]) == 1501, "The question must show both saves")
	CloudSave.put_off_choice()
	CloudSave.send_if_changed()
	CloudSave.on_home_ready()
	_assert(cloud.stored == before and SaveManager.get_cash() == 1540 and asked.size() == 1, "Deciding later must leave both saves alone")
	# Keep this phone's: it goes out, and phone A then follows.
	CloudSave.on_button_pressed()
	_assert(asked.size() == 2, "Settings must ask again")
	CloudSave.choose(asked[1][0])
	_assert(CloudSave.status == S.SAVED and SaveManager.get_cash() == 1540, "The kept save must be sent")
	_use_phone(phone_a, cloud)
	_assert(SaveManager.get_cash() == 1540 and asked.size() == 2, "The other phone must follow the choice")
	# Keep the account's: the one here is replaced, but a copy stays on the phone.
	asked.clear()
	_use_phone(b_ahead, cloud, HOME, false)
	SaveManager.add_cash(9)
	_use_phone(_phone_save(), cloud, HOME)
	_assert(asked.size() == 1, "A second difference must be asked about too")
	CloudSave.set_test_scene(SceneManager.BOOT_SCENE)
	CloudSave.choose(asked[0][1])
	_assert(SaveManager.get_cash() == 1540 and CloudSave.status == S.SAVED, "The account's save must come in when chosen")
	var kept := DirAccess.get_files_at(SaveManager.REPLACED_DIR)
	var last := ConfigFile.new()
	last.load(SaveManager.REPLACED_DIR.path_join(kept[-1]))
	_assert(int(last.get_value("wallet", "cash", 0)) == 1549 and kept.size() <= SaveManager.REPLACED_KEPT, "The replaced save must be kept on the phone")

	# In a mini-game nothing comes in until it's over, and what was earned there counts.
	asked.clear()
	var fresh_a := _phone_save()
	SaveManager.add_cash(100)
	CloudSave.send_if_changed()
	_use_phone(fresh_a, cloud, SceneManager.GAME_SCENE)
	await get_tree().process_frame
	_assert(SaveManager.get_cash() == 1540, "A save must not come in during a mini-game")
	SaveManager.record_run(12)
	CloudSave._check_at -= 60.0
	CloudSave.set_test_scene(SceneManager.BOOT_SCENE)
	await get_tree().process_frame
	_assert(SaveManager.get_cash() == 1540 and CloudSave.status == S.CHOICE, "A run finished meanwhile must turn it into a question")

	# The answer to a write never arrived: the phone still knows its own save.
	asked.clear()
	cloud = _MockCloudBackend.new()
	_use_phone(fresh_a, cloud)
	cloud.silent = true
	SaveManager.add_cash(5)
	CloudSave._waiting = ""
	CloudSave.send_if_changed()
	SaveManager.add_cash(5)
	cloud.silent = false
	_use_phone(_phone_save(), cloud, HOME)
	_assert(asked.is_empty() and CloudSave.status == S.SAVED and SaveManager.get_cash() == 1550, "A lost answer must not cause a question")

	# Another phone gets in between the look and the write: it isn't overwritten.
	var mine := _phone_save()
	var other_cloud := _MockCloudBackend.new()
	other_cloud.stored = cloud.stored.duplicate()
	_use_phone("", other_cloud)
	SaveManager.add_cash(1000)
	CloudSave.send_if_changed()
	var theirs := other_cloud.stored[0]
	_use_phone(mine, cloud, HOME)
	SaveManager.add_cash(2)
	cloud.before_write = func() -> void: cloud.stored = [theirs]
	CloudSave.send_if_changed()
	_assert(cloud.stored == [theirs] and asked.size() == 1, "A save that came in between must not be overwritten")

	# Play Games holds two versions itself (sent offline from two phones).
	asked.clear()
	var ours: String = _edited(theirs, "versions", {"third": 1})
	cloud.stored = [theirs, ours]
	_use_phone(mine, cloud, HOME)
	_assert(asked.size() == 1 and asked[0].size() == 3 and asked[0][0]["here"], "Two unknown versions in the account must both be offered next to this phone's")
	CloudSave.choose(asked[0][0])
	_assert(cloud.stored.size() == 1 and CloudSave.status == S.SAVED, "A choice must settle the two versions")

	# Saves that can't be used are never written over.
	for bad in ["not a save", "{}", _edited(theirs, "save", "[wallet]\ncash=Object(Node)"), _edited(theirs, "game", "99.0.0"), _edited(theirs, "format", 2)]:
		cloud.stored = [bad]
		var writes := cloud.writes
		_use_phone(mine, cloud, HOME)
		SaveManager.add_cash(1)
		CloudSave.send_if_changed()
		_assert(cloud.stored == [bad] and cloud.writes == writes and SaveManager.get_cash() == 1551, "An unusable save must be left alone: " + bad.left(30))
		_assert(CloudSave.status in [S.FAILED, S.UPDATE_NEEDED], "An unusable save must show in Settings")

	# A failed connection changes nothing and is tried again.
	cloud.stored = [theirs]
	cloud.fail = true
	_use_phone("", cloud)
	_assert(CloudSave.status == S.FAILED and cloud.stored == [theirs], "A failed look must change nothing")
	cloud.fail = false
	CloudSave.check()
	_assert(SaveManager.get_cash() == 2550, "The next look must bring the island in")

	# A lost or broken save on the phone comes back from the account and never replaces it.
	_use_phone("[stats]\n", cloud)
	_assert(cloud.stored == [theirs] and SaveManager.get_cash() == 2550, "A lost save must come back from the account")

	# Starting over goes out, but another phone with an island is asked first.
	asked.clear()
	var with_island := _phone_save()
	SaveManager.reset_progress()
	CloudSave.send_if_changed()
	_assert(int(JSON.parse_string(cloud.stored[0])["versions"].size()) > 0 and cloud.stored != [theirs], "Starting over must replace the save in the account")
	_use_phone(_phone_save(), cloud)
	_assert(SaveManager.get_cash() == 0, "Starting over must not be undone by the account")
	_use_phone(with_island, cloud, HOME)
	_assert(SaveManager.get_cash() == 2550 and asked.size() == 1, "An island must never be replaced by an empty one without asking")

	# Not signed in: nothing leaves the phone.
	var written := cloud.writes
	_use_phone(mine, cloud, HOME, false)
	SaveManager.add_cash(1)
	CloudSave.send_if_changed()
	CloudSave.check()
	_assert(cloud.writes == written and CloudSave.status == S.SIGNED_OUT, "Without a sign-in nothing may be sent")

	# The question itself: a card has to be picked before the button works.
	var modal := CloudChoiceModal.new()
	add_child(modal)
	var typed: Array[Dictionary] = []
	typed.assign(asked[0])
	modal.open(typed)
	await get_tree().process_frame
	_assert(modal._cards.size() == 2 and modal._keep_button.disabled, "The choice must show a card per save and wait for a pick")
	modal._cards[1].pressed.emit()
	_assert(not modal._keep_button.disabled and modal.is_open(), "Picking a card must only select it")
	modal._later_button.pressed.emit()
	_assert(not modal.is_open(), "Deciding later must close the question")
	modal.queue_free()
	var settings := SettingsModal.new()
	add_child(settings)
	_assert(settings._cloud_button.visible, "Settings must show the cloud save where there is Play Games")
	PlayGamesManager.set_test_backend(null)
	_assert(not settings._cloud_button.visible, "Settings must hide the cloud save elsewhere")
	settings.queue_free()

	CloudSave.choice_needed.disconnect(on_ask)
	CloudSave.set_test_scene("")
	PlayGamesManager.reset_for_tests()
	for file in DirAccess.get_files_at(SaveManager.REPLACED_DIR):
		DirAccess.remove_absolute(SaveManager.REPLACED_DIR.path_join(file))
	var f := FileAccess.open(SaveManager.SAVE_PATH, FileAccess.WRITE)
	f.store_buffer(backup)
	f.close()
	SaveManager._config = ConfigFile.new()
	SaveManager._load()
	Loc._apply(SaveManager.get_language() if not SaveManager.get_language().is_empty() else "en")
	await get_tree().process_frame


## Every mini-game has a place for its board, sends its score there and has a button that opens it.
func _test_leaderboard_buttons() -> void:
	var prev_cash := SaveManager.get_cash()
	var prev_xp := SaveManager.get_xp()
	var seen_ids := {}
	var ids := {}
	for g in QuickPlayModal.GAMES:
		var mode := int(g["mode"])
		_assert(Leaderboards.IDS.has(mode), "%s needs a line in Leaderboards.IDS" % GameMode.get_badge_text(mode as GameMode.Mode))
		_assert(Leaderboards.ICONS.has(mode), "%s needs an icon in Leaderboards.ICONS" % GameMode.get_badge_text(mode as GameMode.Mode))
		var id := String(Leaderboards.IDS.get(mode, ""))
		_assert(id == id.strip_edges() and (id.is_empty() or not seen_ids.has(id)), "Two mini-games must not share the leaderboard %s" % id)
		seen_ids[id] = true
		ids[mode] = "lb_%d" % mode
	var backend := _MockPlayGamesBackend.new()
	PlayGamesManager.set_test_backend(backend)
	PlayGamesManager.set_test_leaderboard_ids(ids)
	PlayGamesManager.sign_in()
	for g in QuickPlayModal.GAMES:
		var mode := int(g["mode"])
		var what := GameMode.get_badge_text(mode as GameMode.Mode)
		backend.submitted_scores.clear()
		Economy.award_run(321, mode)
		_assert(backend.submitted_scores == ([{"id": ids[mode], "score": 321}] as Array[Dictionary]), "The end of a %s run must send its score" % what)

		SceneManager.selected_mode = mode as GameMode.Mode
		var scene: Node = load(QuickPlayModal.scene_for(mode)).instantiate()
		add_child(scene)
		await get_tree().process_frame
		get_tree().paused = false  # An intro may be open.
		var buttons := scene.find_children("*", "Button", true, false).filter(func(b: Node) -> bool: return b is LeaderboardButton)
		_assert(buttons.size() == 2 or (buttons.size() == 1 and scene.get("_game_over_leaderboard_button") != null), "%s needs a leaderboard button during a run and one on the results card" % what)
		for btn: LeaderboardButton in buttons:
			_assert(btn.mode == mode, "The leaderboard button of %s must open its own board" % what)
			if btn.icon_only:
				for other in [scene._home_button, scene._help_button, scene._music_button]:
					_assert(not btn.get_global_rect().intersects(other.get_global_rect()), "The leaderboard button of %s must not cover another" % what)
			btn.pressed.emit()
			_assert(get_tree().paused, "%s must stand still while the leaderboards are open" % what)
			var modal := btn._get_modal()
			_assert(modal.is_open() and modal._rows.keys()[0] == mode, "%s must be on top of the leaderboards opened from it" % what)
			modal.close()
			await get_tree().create_timer(0.3).timeout
			_assert(not get_tree().paused and not modal.visible, "%s must go on when the leaderboards close" % what)
		if not buttons.is_empty():
			buttons[0].open_board()
		scene.queue_free()
		await get_tree().process_frame
		await get_tree().process_frame
		_assert(not get_tree().paused, "Leaving %s must not leave the game paused" % what)
	SceneManager.selected_mode = GameMode.Mode.NORMAL
	PlayGamesManager.reset_for_tests()
	SaveManager.take_back_xp(SaveManager.get_xp() - prev_xp)
	SaveManager.spend_cash(SaveManager.get_cash() - prev_cash)


func _test_island_achievements() -> void:
	SaveManager._save()
	var backup := SaveManager._config
	var sent := PlayGamesManager._sent_scores.duplicate()
	SaveManager.reset_progress()
	_assert(Achievements.done_count() == 0, "New islands start without achievements")
	for i in range(1, 11):
		SaveManager.add_merge_plot(Vector2i(i, 0))
		_assert(Achievements.count_of(Achievements.LANDLORD) == i, "The initial plot is free")
	SaveManager.add_cash(99999)
	_assert(not SaveManager.spend_cash(100000), "Spending must fail without enough gold")
	SaveManager.spend_cash(99999)
	SaveManager.settle_away(50000, 1)
	_assert(Achievements.count_of(Achievements.RICH) == 100000, "Count only actual spending, including wages")
	_assert(Achievements.count_of(Achievements.PASSIVE_INCOME) == 50000, "Away income is before wages")
	SaveManager.set_night(true)
	SaveManager.set_night(true)
	SaveManager.set_night(false)
	SaveManager.set_weather(MergeWeather.Kind.RAIN)
	SaveManager.set_weather(MergeWeather.Kind.RAIN)
	SaveManager.set_weather(MergeWeather.Kind.STORM)
	SaveManager.set_weather(MergeWeather.Kind.CLEAR)
	_assert(Achievements.count_of(Achievements.WEATHER_REPORT) == 5, "Only sky changes count")
	SaveManager.add_xp(Levels.xp_for(10))
	for building in [87, 101, 102, 102]:
		SaveManager.add_certificate(building, 0, [])
	var lb := PlayGamesManager.get_leaderboard_id(GameMode.Mode.NORMAL)
	PlayGamesManager._on_plugin_score_submitted(lb, 20, false, "failed")
	for points in [1, 2, 2, 3, 4]:
		PlayGamesManager._on_plugin_score_submitted(lb, points, true, "")
	_assert(Achievements.count_of(Achievements.CHAMPION_CANDIDATES) == 4, "Failures and resyncs must not count")
	PlayGamesManager._on_plugin_score_submitted(lb, 5, true, "")
	SaveManager.try_update_high_score(10000, GameMode.Mode.FRENZY)
	SaveManager.try_update_high_score(9999)
	_assert(Achievements.count_of(Achievements.BIG_LEAGUES) == 9999, "Only Fruit Drop counts")
	SaveManager.try_update_high_score(10000)
	var store := StoreModal.new()
	add_child(store)
	await get_tree().process_frame
	store.select_tab(Economy.store_tab_of(15))
	SaveManager.advance_achievement(Achievements.PERFECTIONIST, 49)
	store._on_buy_pressed(15)
	store.queue_free()
	var board := MergeBoard.new()
	add_child(board)
	await get_tree().process_frame
	var js := MergeBoard.JUICE_STAND
	SaveManager.set_merge_items({Vector2i.ZERO: js, Vector2i.RIGHT: js})
	await get_tree().process_frame
	SaveManager.advance_achievement(Achievements.ARCHITECT, 24)
	board._merge(board._items[Vector2i.ZERO], Vector2i.ZERO, board._items[Vector2i.RIGHT], Vector2i.RIGHT)
	board._save_board()
	board.queue_free()
	await get_tree().process_frame
	SaveManager._config = ConfigFile.new()
	SaveManager._load()
	var backend := _MockPlayGamesBackend.new()
	PlayGamesManager.set_test_backend(backend)
	backend.sign_in_result.emit(true, "")
	PlayGamesManager.sync_achievements()
	var expected: Array[Array] = []
	for a in Achievements.ALL:
		if a["id"] != Achievements.LUMBERJACK:
			_assert(Achievements.is_done(a), "Missing achievement after reload: " + str(a["id"]))
			var play_id: String = Achievements.PLAY_IDS[a["id"]]
			_assert(play_id.begins_with("CgkIsO-U8bYREAIQ") and not Leaderboards.IDS.values().has(play_id), "Invalid Play ID for " + str(a["id"]))
			expected.append([play_id, a["needed"], a["needed"]])
	_assert(backend.achievements == expected, "Sign-in must report every completed standard achievement exactly once")
	PlayGamesManager.reset_for_tests()
	SaveManager.reset_progress()
	_assert(Achievements.done_count() == 0, "Reset must clear the achievements")
	PlayGamesManager._sent_scores = sent
	SaveManager._config = backup
	SaveManager._read_config(true)
	SaveManager._save()


func _test_lumberjack_achievement() -> void:
	var id := Achievements.LUMBERJACK
	_assert(id.begins_with("CgkIsO-U8bYREAIQ") and not Leaderboards.IDS.values().has(id), "Lumberjack must have an ID of this game that is no leaderboard's")
	var prev_items := SaveManager.get_merge_items()
	var prev_cleared := SaveManager.get_forests_cleared()
	var prev_burnt := SaveManager._forests_burnt
	var prev_missions := SaveManager.get_daily_missions()
	var prev_cash := SaveManager.get_cash()
	var prev_xp := SaveManager.get_xp()
	SaveManager.set_forests_cleared(0)
	SaveManager._forests_burnt = 0
	var forest := MergeBoard.FOREST
	SaveManager.set_merge_items({Vector2i(0, 0): forest, Vector2i(2, 0): forest, Vector2i(4, 0): forest, Vector2i(6, 0): forest}, true)
	var backend := _MockPlayGamesBackend.new()
	PlayGamesManager.set_test_backend(backend)

	# Signed out: nothing is sent, but it isn't lost either.
	SaveManager.add_cash(MergeBoard.forest_price())
	_assert(MergeBoard.pay_to_clear_forest(Vector2i(0, 0)) and backend.reports_for(id).is_empty(), "Nothing may be sent while signed out")
	backend.sign_in_result.emit(true, "")
	_assert(backend.reports_for(id) == [[id, 1, 3]], "Signing in must send the forest cleared before it")
	var target := MergeBoard.forest_challenge_target()
	MergeBoard.resolve_forest_challenge(Vector2i(2, 0), target, target)
	_assert(backend.reports_for(id).size() == 2 and backend.reports_for(id)[1] == [id, 2, 3], "Winning a forest must count, and two aren't enough")
	# The last two go up in flames together.
	MergeBoard.burn_forests(Vector2i.ZERO)
	_assert(backend.reports_for(id).size() == 3 and backend.reports_for(id)[2] == [id, 3, 3], "The third forest must finish the achievement")
	_assert(SaveManager.get_forests_cleared() == 2 and SaveManager.get_forests_gone() == 4, "Burnt forests must count without making the next one dearer")
	SaveManager._read_config(true)
	_assert(SaveManager.get_forests_gone() == 4, "The count must be saved")
	PlayGamesManager.sync_achievements()
	_assert(backend.reports_for(id).size() == 3, "A finished achievement must not be sent again")
	# Someone who cleared their forests before this update.
	backend.achievements.clear()
	PlayGamesManager.set_test_backend(backend)
	backend.sign_in_result.emit(true, "")
	_assert(backend.reports_for(id) == [[id, 3, 3]], "Earlier forests must count at the next sign-in")

	PlayGamesManager.reset_for_tests()
	SaveManager._forests_burnt = prev_burnt
	SaveManager.set_forests_cleared(prev_cleared)
	SaveManager.set_merge_items(prev_items, true)
	SaveManager.set_daily_missions(prev_missions)
	SaveManager.take_back_xp(SaveManager.get_xp() - prev_xp)
	SaveManager.spend_cash(SaveManager.get_cash() - prev_cash)


func _test_play_games_leaderboards() -> void:
	var prev_normal := SaveManager._high_score
	var prev_frenzy := SaveManager._frenzy_high_score
	var prev_merges := SaveManager._total_merges
	var prev_games := SaveManager._games_played
	var prev_lang := Loc.language
	var prev_saved_lang := SaveManager.get_language()
	# A game over below pays run cash and counts for daily missions: put both back afterwards.
	var prev_cash := SaveManager.get_cash()
	var prev_missions := SaveManager.get_daily_missions()

	# 1. Autoload & trophy icon
	_assert(PlayGamesManager != null, "PlayGamesManager autoload must exist")
	_assert(PlayGamesManager.process_mode == Node.PROCESS_MODE_ALWAYS, "PlayGamesManager must stay active while paused")
	_assert(PixelIcons.has_icon("trophy"), "PixelIcons must define 'trophy' icon")
	_assert(PixelIcons.get_icon("trophy") != null, "PixelIcons.get_icon('trophy') must return a texture")

	var backend := _MockPlayGamesBackend.new()
	backend.configured = false
	backend.auto_sign_in_ok = false
	PlayGamesManager.set_test_backend(backend)
	PlayGamesManager.set_test_leaderboard_ids({GameMode.Mode.NORMAL: "lb_normal_id", GameMode.Mode.FRENZY: "lb_frenzy_id"})

	var submit_events: Array[Dictionary] = []
	var on_score_submitted := func(mode: int, score: int, success: bool, msg: String) -> void:
		submit_events.append({"mode": mode, "score": score, "success": success, "msg": msg})
	PlayGamesManager.score_submitted.connect(on_score_submitted)

	# 2. Unconfigured & zero-score guards
	_assert(not PlayGamesManager.submit_score(500, GameMode.Mode.NORMAL, true), "Unconfigured submit_score must return false")
	_assert(submit_events.size() == 1 and not submit_events[0]["success"] and submit_events[0]["msg"] == "not_configured", "Unconfigured explicit submit must emit not_configured failure")
	backend.configured = true
	_assert(not PlayGamesManager.submit_score(0, GameMode.Mode.NORMAL, true), "Zero-score submit must return false")
	_assert(submit_events.size() == 2 and not submit_events[1]["success"] and submit_events[1]["msg"] == "no_score", "Zero-score explicit submit must emit no_score failure")

	# 3. Signed-out submit with prompt_sign_in = true queues & flushes after sign_in_result(true)
	SaveManager._high_score = 420
	SaveManager._frenzy_high_score = 880
	SaveManager._save()

	submit_events.clear()
	_assert(PlayGamesManager.submit_score(420, GameMode.Mode.NORMAL, true), "Signed-out explicit submit must initiate sign-in")
	_assert(backend.sign_in_calls == 1, "Explicit signed-out submit must call backend.signIn()")
	_assert(backend.submitted_scores.is_empty(), "Score must wait for sign-in completion before submitting")

	backend.sign_in_result.emit(true, "")
	_assert(PlayGamesManager.is_signed_in(), "PlayGamesManager must mark signed_in after sign_in_result(true)")
	_assert(backend.submitted_scores.size() == 2, "Sign-in completion must sync both Normal and Frenzy saved high scores")
	_assert(backend.submitted_scores[0]["id"] == "lb_normal_id" and backend.submitted_scores[0]["score"] == 420, "Normal high score must submit to lb_normal_id")
	_assert(backend.submitted_scores[1]["id"] == "lb_frenzy_id" and backend.submitted_scores[1]["score"] == 880, "Frenzy high score must submit to lb_frenzy_id")
	_assert(submit_events.size() == 2 and submit_events[0]["success"] and submit_events[1]["success"], "Successful submissions must emit score_submitted(..., true)")

	# 4. Signed-in direct submit routes Normal vs Frenzy
	backend.submitted_scores.clear()
	_assert(PlayGamesManager.submit_score(1500, GameMode.Mode.FRENZY, false), "Signed-in Frenzy submit must return true")
	_assert(backend.submitted_scores.size() == 1 and backend.submitted_scores[0]["id"] == "lb_frenzy_id" and backend.submitted_scores[0]["score"] == 1500, "Signed-in Frenzy submit must route to lb_frenzy_id")

	# 5. Show leaderboard while signed out signs in first, then opens requested board; show_all works
	PlayGamesManager.set_test_backend(backend)
	backend.auto_sign_in_ok = true
	backend.sign_in_calls = 0
	backend.shown_leaderboards.clear()
	backend.submitted_scores.clear()
	PlayGamesManager.show_leaderboard(GameMode.Mode.FRENZY)
	_assert(backend.sign_in_calls == 1, "show_leaderboard while signed out must trigger signIn()")
	_assert(backend.shown_leaderboards == ["lb_frenzy_id"], "showLeaderboard(lb_frenzy_id) must fire after sign-in completes")

	PlayGamesManager.show_all_leaderboards()
	_assert(backend.show_all_calls == 1, "show_all_leaderboards must call backend.showAllLeaderboards()")

	# 6. LeaderboardModal UI & live language switching
	Loc.set_language("en")
	var modal := LeaderboardModal.new()
	add_child(modal)
	await get_tree().process_frame
	modal.open(int(GameMode.Mode.NORMAL))
	_assert(modal.is_open(), "LeaderboardModal must report is_open() == true after open()")
	await get_tree().process_frame
	_assert(modal._rows.size() == QuickPlayModal.GAMES.size(), "The leaderboards must list every mini-game")
	_assert(modal._rows[GameMode.Mode.NORMAL]["score_label"].text == Loc.t("menu.best", [UITheme.format_number(420)]), "Modal must display Normal high score")
	_assert(modal._rows[GameMode.Mode.FRENZY]["score_label"].text == Loc.t("menu.best", [UITheme.format_number(880)]), "Modal must display Frenzy high score")
	_assert(modal._rows[GameMode.Mode.CAKE]["view_button"] == null, "A mini-game without a board must have no View button")

	backend.shown_leaderboards.clear()
	backend.submitted_scores.clear()
	(modal._rows[GameMode.Mode.FRENZY]["view_button"] as Button).pressed.emit()
	_assert(backend.shown_leaderboards == ["lb_frenzy_id"], "Modal Frenzy view button must open Frenzy leaderboard")
	_assert(backend.submitted_scores.is_empty(), "A best score Google already has must not be sent again")
	SaveManager._high_score = 555
	(modal._rows[GameMode.Mode.NORMAL]["view_button"] as Button).pressed.emit()
	_assert(backend.submitted_scores.size() == 1 and backend.submitted_scores[0]["id"] == "lb_normal_id" and backend.submitted_scores[0]["score"] == 555, "Opening a board must first send a best score it doesn't have")

	Loc.set_language("id")
	modal.refresh_language()
	_assert(modal._title_label.text == Loc.t("lb.title"), "LeaderboardModal title must update on language change")
	modal.close()
	_assert(not modal.is_open(), "LeaderboardModal must report is_open() == false after close()")
	modal.queue_free()

	# 7. Home (Merge) & Game scene wiring + auto-submit on game over
	var home_scene := (ResourceLoader.load(SceneManager.HOME_SCENE) as PackedScene).instantiate()
	add_child(home_scene)
	await get_tree().process_frame
	_assert(home_scene._settings_modal._leaderboard_button != null, "Settings must have a leaderboard button")
	_assert(home_scene._leaderboard_modal != null, "Merge (home) scene must create _leaderboard_modal")
	home_scene._settings_modal.leaderboard_pressed.emit()
	_assert(home_scene._leaderboard_modal.is_open(), "Settings leaderboard button must open the leaderboard popup")
	home_scene._leaderboard_modal.close()
	home_scene._leaderboard_button.pressed.emit()
	_assert(home_scene._leaderboard_modal.is_open(), "The island's podium button must open the leaderboard popup")
	home_scene.queue_free()

	SceneManager.selected_mode = GameMode.Mode.FRENZY
	var game_scene := (ResourceLoader.load(SceneManager.GAME_SCENE) as PackedScene).instantiate()
	add_child(game_scene)
	await get_tree().process_frame
	_assert(game_scene._game_over_leaderboard_button != null, "Game scene must have _game_over_leaderboard_button")
	_assert(game_scene._leaderboard_modal != null, "Game scene must create _leaderboard_modal")
	backend.submitted_scores.clear()
	game_scene._board.score = 1337
	game_scene._board._trigger_game_over(GameBoard.GameOverReason.OVERFLOW)
	_assert(backend.submitted_scores.size() == 1 and backend.submitted_scores[0]["id"] == "lb_frenzy_id" and backend.submitted_scores[0]["score"] == 1337, "Game over must auto-submit best Frenzy score to PGS when signed in")
	await get_tree().create_timer(0.7).timeout
	game_scene.queue_free()
	await get_tree().process_frame

	PlayGamesManager.score_submitted.disconnect(on_score_submitted)
	PlayGamesManager.reset_for_tests()
	SceneManager.selected_mode = GameMode.Mode.NORMAL
	Loc._apply(prev_lang)
	if SaveManager.get_language() != prev_saved_lang:
		SaveManager.set_language(prev_saved_lang)
	SaveManager._high_score = prev_normal
	SaveManager._frenzy_high_score = prev_frenzy
	SaveManager._total_merges = prev_merges
	SaveManager._games_played = prev_games
	SaveManager._cash = prev_cash
	SaveManager.set_daily_missions(prev_missions)
	DailyMissions.take_completed()
	SaveManager._save()


func _test_slash_mode() -> void:
	var prev_normal := SaveManager._high_score
	var prev_frenzy := SaveManager._frenzy_high_score
	var prev_slash := SaveManager._slash_high_score
	var prev_intro_hidden := SaveManager.is_slash_intro_hidden()
	var prev_selected := SceneManager.selected_mode
	var prev_total_merges := SaveManager._total_merges
	var prev_games := SaveManager._games_played

	# 1. Mode enum, PixelIcons, SaveManager high score & intro preference
	_assert(GameMode.get_badge_text(GameMode.Mode.SLASH) == "SLASH", "GameMode.Mode.SLASH badge must be SLASH")
	_assert(GameMode.get_display_name(GameMode.Mode.SLASH) == Loc.t("mode.slash"), "GameMode.Mode.SLASH display name must match Loc")
	for icon_name in ["sword", "heart", "bomb"]:
		_assert(PixelIcons.has_icon(icon_name), "PixelIcons must define '%s'" % icon_name)
		_assert(PixelIcons.get_icon(icon_name) != null, "PixelIcons.get_icon('%s') must not be null" % icon_name)

	SaveManager._slash_high_score = 0
	SaveManager._save()
	_assert(SaveManager.try_update_high_score(320, GameMode.Mode.SLASH), "Slash high score must update from 0 to 320")
	_assert(SaveManager.get_high_score(GameMode.Mode.SLASH) == 320, "Slash high score must return 320")
	_assert(SaveManager.get_high_score(GameMode.Mode.NORMAL) == prev_normal, "Updating Slash high score must not overwrite Normal")
	_assert(SaveManager.get_high_score(GameMode.Mode.FRENZY) == prev_frenzy, "Updating Slash high score must not overwrite Frenzy")

	# 2. Shader & AtlasTexture UV computation
	var slice_shader := ResourceLoader.load(SlashArena.SLICE_SHADER_PATH) as Shader
	_assert(slice_shader != null, "fruit_slice.gdshader must load cleanly")
	var wm_tex := FruitRegistry.textures.get_texture(14)
	_assert(wm_tex is AtlasTexture, "Watermelon texture must be an AtlasTexture")
	var ruv := SlashArena.compute_region_uv(wm_tex)
	_assert(ruv.z > 0.0 and ruv.z < 1.0 and ruv.w > 0.0 and ruv.w < 1.0, "AtlasTexture region_uv must map sub-region inside [0,1]")

	# 3. No Main Menu any more: the game boots straight into Merge Mode, and Settings fits on screen
	_assert(SceneManager.HOME_SCENE == SceneManager.MERGE_SCENE, "Home must be the Merge island")
	_assert(not ResourceLoader.exists("res://scenes/menu/menu.tscn"), "The old Main Menu scene must be gone")
	_assert("HOME_SCENE" in FileAccess.get_file_as_string("res://scenes/boot/boot.gd"), "Boot must go straight to the Merge island")
	AdManager.set_simulated_banner_height_pixels(100)
	var home_scene := (ResourceLoader.load(SceneManager.HOME_SCENE) as PackedScene).instantiate()
	add_child(home_scene)
	await get_tree().process_frame
	await get_tree().process_frame
	_assert(home_scene._settings_button != null and home_scene._settings_button.visible, "Merge HUD must show the Settings button")
	home_scene._on_settings_pressed()
	_assert(home_scene._settings_modal.is_open(), "The Settings button must open the Settings popup")
	var settings_h: float = home_scene._settings_modal._card.get_combined_minimum_size().y
	_assert(settings_h <= 1180.0, "Settings popup height (%.1f) must fit within the 1280px viewport" % settings_h)
	var settings_w: float = home_scene._settings_modal._card.get_combined_minimum_size().x
	_assert(settings_w <= 700.0, "Settings popup width (%.1f) must fit inside the 720px viewport" % settings_w)
	home_scene._settings_modal.close()
	AdManager.set_simulated_banner_height_pixels(-1)
	home_scene.queue_free()
	await get_tree().process_frame

	# 4. SlashGameScene intro popup, pause/unpause, opt-out persistence, and banner layout
	SaveManager.set_slash_intro_hidden(false)
	AdManager.set_simulated_banner_height_pixels(0)
	var slash_scene := (ResourceLoader.load(SceneManager.SLASH_SCENE) as PackedScene).instantiate()
	add_child(slash_scene)
	await get_tree().process_frame
	await get_tree().process_frame

	var intro: SlashIntroModal = slash_scene._slash_intro_modal
	_assert(intro != null and intro.is_open() and intro.visible, "SlashIntroModal must open on entering SlashGameScene")
	_assert(get_tree().paused, "Game tree must pause while SlashIntroModal is open")
	_assert(not intro.is_dont_show_checked(), "SlashIntroModal checkbox must start unchecked")

	var top_margin_0: int = slash_scene._top_margin.get_theme_constant("margin_top")
	AdManager.set_simulated_banner_height_pixels(100)
	await get_tree().process_frame
	_assert(slash_scene._top_margin.get_theme_constant("margin_top") > top_margin_0, "SlashGameScene top margin must shift down with AdMob banner")
	AdManager.set_simulated_banner_height_pixels(-1)

	intro.set_dont_show_checked(true)
	intro._start_button.pressed.emit()
	await intro.closed
	_assert(not intro.is_open() and not get_tree().paused, "SlashGameScene must unpause after SlashIntroModal closes")
	_assert(SaveManager.is_slash_intro_hidden(), "Checking SlashIntroModal opt-out must persist")

	slash_scene._on_restart_pressed()
	await get_tree().process_frame
	_assert(not intro.is_open() and not get_tree().paused, "Restarting SlashGameScene when opted out must stay unpaused")
	slash_scene.queue_free()
	await get_tree().process_frame

	# 5. Arena slicing, shader halves, splatter, combos, bombs, misses, and 3-heart game over
	var arena := SlashArena.new()
	add_child(arena)
	await get_tree().process_frame
	arena.set_play_area(Vector2(720.0, 1280.0), 160.0)
	arena.reset_game()

	var combo_events: Array[Dictionary] = []
	arena.combo_achieved.connect(func(cnt: int, bonus: int, _p: Vector2, _pal: PackedColorArray) -> void:
		combo_events.append({"count": cnt, "bonus": bonus})
	)
	var game_over_events: Array[Dictionary] = []
	arena.game_over.connect(func(final_s: int, is_nb: bool, slashed_n: int, best_c: int) -> void:
		game_over_events.append({"score": final_s, "new_best": is_nb, "slashed": slashed_n, "best_combo": best_c})
	)

	var big_info := arena.spawn_thrown_fruit(14, Vector2(360.0, 520.0), Vector2.ZERO)
	_assert(SlashArena.BIG_FRUIT_LEVELS.has(int(big_info["level"])), "Spawned fruit level must be in BIG_FRUIT_LEVELS")
	var slice_res := arena.apply_slash_segment(Vector2(180.0, 520.0), Vector2(540.0, 520.0))
	_assert(int(slice_res["fruits_hit"]) == 1 and arena.score > 0, "Slicing a fruit must hit 1 fruit and award points")
	_assert(arena.get_active_half_count() == 2, "Slicing 1 fruit must produce 2 shader-sliced halves")
	_assert(arena.get_splatter_count() >= 1, "Slicing 1 fruit must spawn a sky splatter")

	_assert(arena._halves[0].cuts[0].is_equal_approx(-arena._halves[1].cuts[0]), "Sliced halves must keep opposite sides of the cut")

	# Pieces can be sliced again for fun, but only the first cut of a fruit counts
	var once := [arena.score, arena.fruits_slashed, arena.best_combo, arena._combo_count]
	var recut := arena.apply_slash_segment(Vector2(360.0, 300.0), Vector2(360.0, 740.0))
	_assert(int(recut["pieces_hit"]) == 0, "The swipe that cut a fruit must not shred its fresh pieces")
	for _i in range(12):
		arena._clock += SlashArena.RECUT_DELAY + 0.01
		for angle in [0.0, 1.5]:
			var reach := Vector2.from_angle(angle) * 400.0
			for h in arena._halves.duplicate():
				arena.apply_slash_segment(h.pos - reach, h.pos + reach)
				arena._clock += SlashArena.RECUT_DELAY + 0.01
	_assert(arena.get_active_half_count() > 4, "Pieces must be sliceable again and again")
	_assert(arena.get_active_half_count() <= SlashArena.MAX_PIECES, "Extra cuts must stop at the piece limit")
	for h in arena._halves:
		_assert(h.cuts.size() <= SlashArena.MAX_CUTS and h.area > SlashArena.MIN_RECUT_AREA * 0.2, "Pieces must not become slivers")
	_assert(once == [arena.score, arena.fruits_slashed, arena.best_combo, arena._combo_count], "Slicing pieces must not change the score, fruit count or combo")

	# 3-fruit quick swipe combo
	arena.spawn_thrown_fruit(10, Vector2(200.0, 620.0), Vector2.ZERO)
	arena.spawn_thrown_fruit(12, Vector2(360.0, 620.0), Vector2.ZERO)
	arena.spawn_thrown_fruit(13, Vector2(520.0, 620.0), Vector2.ZERO)
	var combo_res := arena.apply_slash_segment(Vector2(100.0, 620.0), Vector2(620.0, 620.0))
	_assert(int(combo_res["fruits_hit"]) == 3, "Horizontal slash across 3 fruits must hit all 3")
	arena._combo_timer = 0.001
	arena._physics_process(0.02)
	_assert(combo_events.size() == 1 and int(combo_events[0]["count"]) == 4, "Quick 4-fruit streak must emit combo_achieved")

	# Heart 1 lost: bomb slashed
	arena.spawn_thrown_bomb(Vector2(360.0, 540.0), Vector2.ZERO)
	var bomb_res := arena.apply_slash_segment(Vector2(260.0, 540.0), Vector2(460.0, 540.0))
	_assert(int(bomb_res["bombs_hit"]) == 1, "Slashing a bomb must register bomb hit")
	_assert(arena.hearts == 2, "Slashing a bomb must reduce hearts 3 -> 2")

	# Falling bomb off-screen must NOT lose a heart
	arena.spawn_thrown_bomb(Vector2(360.0, 1100.0), Vector2(0.0, 600.0))
	for _i in range(25):
		arena._physics_process(0.05)
	_assert(arena.hearts == 2, "Missed bomb falling off-screen must not reduce hearts")

	# Heart 2 lost: missed fruit falling off-screen
	arena.spawn_thrown_fruit(11, Vector2(360.0, 1150.0), Vector2(0.0, 550.0))
	for _i in range(25):
		arena._physics_process(0.05)
	_assert(arena.hearts == 1, "Missed fruit falling off-screen must reduce hearts 2 -> 1")

	# Heart 3 lost: second bomb -> Game Over & high score saved
	arena.spawn_thrown_bomb(Vector2(360.0, 540.0), Vector2.ZERO)
	arena.apply_slash_segment(Vector2(260.0, 540.0), Vector2(460.0, 540.0))
	_assert(arena.hearts == 0 and arena.is_game_over, "Losing 3rd heart must trigger game over")
	_assert(game_over_events.size() == 1, "game_over signal must emit once when 3rd heart is lost")
	_assert(SaveManager.get_high_score(GameMode.Mode.SLASH) == arena.score or arena.score <= 320, "Slash high score must persist on game over")

	arena.queue_free()
	await get_tree().process_frame

	# Restore original state
	SceneManager.selected_mode = prev_selected
	SaveManager._high_score = prev_normal
	SaveManager._frenzy_high_score = prev_frenzy
	SaveManager._slash_high_score = prev_slash
	SaveManager._hide_slash_intro = prev_intro_hidden
	SaveManager._total_merges = prev_total_merges
	SaveManager._games_played = prev_games
	SaveManager._save()


func _test_cash_store_and_merge_island() -> void:
	# Keep the player's real wallet and island: restore them at the end.
	var prev_cash := SaveManager.get_cash()
	var prev_items := SaveManager.get_merge_items()
	var prev_started := SaveManager.is_merge_started()
	var prev_plots := SaveManager.get_merge_plots()

	# Cash payout per run, and the wallet.
	_assert(Economy.cash_for_run(0) == Economy.RUN_BASE_CASH, "A 0-point run must still pay the base cash")
	_assert(Economy.cash_for_run(100) == Economy.RUN_BASE_CASH + 20, "100 points must pay base + 20 cash")
	var before := SaveManager.get_cash()
	var paid := Economy.award_run(250, GameMode.Mode.NORMAL)
	_assert(paid == Economy.cash_for_run(250) and SaveManager.get_cash() == before + paid, "award_run must add the run's cash to the save")
	_assert(not SaveManager.spend_cash(SaveManager.get_cash() + 1), "Spending more than the wallet holds must fail")
	_assert(SaveManager.get_cash() == before + paid, "A failed spend must not change the wallet")

	# Saved island: round-trip and Store placement.
	SaveManager.set_merge_items({Vector2i(1, 1): 0, Vector2i(2, 3): 2}, false)
	var saved := SaveManager.get_merge_items()
	_assert(saved.size() == 2 and int(saved[Vector2i(2, 3)]) == 2, "Merge island must round-trip through SaveManager")
	_assert(MergeBoard.add_box_to_save(1), "Store must place a box on a free tile")
	_assert(SaveManager.get_merge_items().size() == 3, "Bought box must be saved on the island")
	var full := {}
	for c in MergeBoard.island_cells():
		full[c] = 0
	SaveManager.set_merge_items(full, false)
	_assert(not MergeBoard.add_box_to_save(0), "Store must refuse to add a box to a full island")

	# Store modal buys with cash into the stash and refuses without it; boxes aren't for sale.
	SaveManager.set_merge_items({}, false)
	var prev_stash := SaveManager.get_stash()
	for id in prev_stash:
		SaveManager.take_from_stash(id)
	for b in range(3):
		_assert(not Economy.STORE_ITEMS.has(b), "Boxes must not be sold in the Store")
	var store := StoreModal.new()
	add_child(store)
	await get_tree().process_frame
	SaveManager.spend_cash(SaveManager.get_cash())
	store._on_buy_pressed(MergeBoard.BUSH)
	_assert(SaveManager.get_stash().is_empty(), "Buying without enough cash must not add anything")
	SaveManager.add_cash(Economy.item_price(MergeBoard.JUICE_STAND))
	store._on_buy_pressed(MergeBoard.JUICE_STAND)
	_assert(SaveManager.get_stash() == [MergeBoard.JUICE_STAND] and SaveManager.get_merge_items().is_empty(), "A bought Juice Table must wait in the stash, not on the island")
	_assert(SaveManager.get_cash() == 0, "Buying a Juice Table must spend its price")
	store.queue_free()
	SaveManager.take_from_stash(MergeBoard.JUICE_STAND)
	for id in prev_stash:
		SaveManager.add_to_stash(id)

	# Merge scene builds its island from the save.
	SaveManager.set_merge_items({Vector2i(3, 3): 1}, false)
	var scene := (ResourceLoader.load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	add_child(scene)
	await get_tree().process_frame
	var board: MergeBoard = scene.get_node("%MergeBoard")
	_assert(board._items.size() == 1 and board._items.has(Vector2i(3, 3)), "Merge board must load boxes from the save")

	# Tapping a box consumes it (poof!) and earns cash, scaling up with box level.
	_assert(Economy.box_tap_pay(0) > 0 and Economy.box_tap_pay(1) > Economy.box_tap_pay(0) and Economy.box_tap_pay(2) > Economy.box_tap_pay(1), "Higher-level boxes must pay more cash when consumed")
	SaveManager.set_merge_items({Vector2i(1, 1): 0, Vector2i(2, 1): 1, Vector2i(3, 1): 2}, true)
	await get_tree().process_frame
	for lvl in range(3):
		var cell := Vector2i(1 + lvl, 1)
		var before_tap := SaveManager.get_cash()
		var box_pos := board.cell_to_local(cell)
		board._try_pick(box_pos)
		board._drop(box_pos, true)
		_assert(SaveManager.get_cash() == before_tap + Economy.box_tap_pay(lvl), "Consuming a level-%d box must add %d cash" % [lvl, Economy.box_tap_pay(lvl)])
		_assert(not board._items.has(cell) and not SaveManager.get_merge_items().has(cell), "Consuming a level-%d box must remove it from the board and save" % lvl)
	SaveManager.spend_cash(SaveManager.get_cash())

	# Juice Stand line: its own 3 tiers, merges only with itself, a tap opens the play popup.
	var js := MergeBoard.JUICE_STAND
	_assert(MergeBoard.ITEM_TEXTURES.size() == 166, "Merge Mode must have a Grand Summer Tournament, an Ancient Castle, 3 ruby mines, 3 each of Tile Workshops, Camel Stables, Treasure Museums, Lantern Shops, Hedge Mazes and Midnight Pubs, 3 Carnival Booths, 3 Coconut Stands, 3 Ice Fishing Cabins, 3 Ski Shops, 3 Ice Workshops, 3 Juice Bars, 3 Fruit Farms, 3 Guitar Shops, 3 Dance Studios, 3 Fishing Docks, 3 Cheese Shops, 3 Record Shops, a Haunted Cat Manor, a Desert Cat Empire, a Summer Melon Island, a Lifebuoy Ring Center, boxes, Juice Stands, 3 Bush tiers, a Forest, 3 support items, 2 Dojo tiers, 13 decorations, a Grill Stall, 3 Fruit Shop tiers, an Apple Orchard, a Bakery, a Cat Café, 5 more support items, 8 pieces of cat furniture and festive decorations, 10 potions, 24 land decorations, a Pier, a Boat Shop, the Cat Music Festival, the 7 sky potions, 3 rubies, the 3 potions of the Ruby Shop and the Cat Harvest Market")
	_assert(MergeBoard.is_juice_stand(js + 2) and not MergeBoard.is_juice_stand(2), "Juice Stand ids must be told apart from boxes")
	_assert(Economy.STORE_ITEMS.has(js) and Economy.item_price(js) > Economy.box_price(0), "The Store must sell the Juice Table")
	SaveManager.set_merge_items({Vector2i(1, 1): js, Vector2i(2, 1): js, Vector2i(3, 1): 0, Vector2i(5, 5): js + 2, Vector2i(6, 5): js + 2}, true)
	await get_tree().process_frame
	_assert(board._can_merge(board._items[Vector2i(1, 1)], board._items[Vector2i(2, 1)]), "Two Juice Tables must merge")
	_assert(not board._can_merge(board._items[Vector2i(1, 1)], board._items[Vector2i(3, 1)]), "A Juice Table must not merge with a box")
	board._merge(board._items[Vector2i(1, 1)], Vector2i(1, 1), board._items[Vector2i(2, 1)], Vector2i(2, 1))
	board._save_board()
	_assert(int(SaveManager.get_merge_items().get(Vector2i(2, 1), -1)) == js + 1, "Two Juice Tables must merge into a Juice Cart")
	var tapped := [-1]
	board.item_tapped.connect(func(id: int, _p: Vector2, _c: Vector2i) -> void: tapped[0] = id)
	var stand_at := board.cell_to_local(Vector2i(5, 5))
	board._try_pick(stand_at)
	board._drop(stand_at, true)
	_assert(tapped[0] == js + 2, "Tapping a Juice Stand must report the tap")
	_assert(scene._juice_modal.is_open(), "Tapping a Juice Stand must open the play popup")
	_assert(scene._juice_modal.find_children("*", "Button", true, false).size() == 2, "The Juice Stand popup must only offer Cancel and Fruit Drop, not Frenzy")
	_assert(SaveManager.get_merge_items().has(Vector2i(5, 5)), "A tapped Juice Stand must stay where it is")
	scene._juice_modal.close()
	await get_tree().create_timer(0.3).timeout
	# A real tap (press + release on the spot) must not lift the stand; moving the finger does.
	tapped[0] = -1
	var stand_sprite: Sprite2D = board._items[Vector2i(5, 5)]
	var at_screen := board.get_global_transform_with_canvas() * (board.footprint_center(Vector2i(5, 5), js + 2) - Vector2(0, 8))
	var down := InputEventMouseButton.new()
	down.button_index = MOUSE_BUTTON_LEFT
	down.pressed = true
	down.position = at_screen
	board._unhandled_input(down)
	_assert(board._drag_item == null and stand_sprite.z_index == 0, "Pressing a stand must not lift it before the finger moves")
	var up := InputEventMouseButton.new()
	up.button_index = MOUSE_BUTTON_LEFT
	up.pressed = false
	up.position = at_screen + Vector2(3, 2)
	board._unhandled_input(up)
	_assert(tapped[0] == js + 2 and board._drag_item == null, "A tap must open the stand without dragging it")
	scene._juice_modal.close()
	await get_tree().create_timer(0.3).timeout
	board._unhandled_input(down)
	var move := InputEventMouseMotion.new()
	move.position = at_screen + Vector2(40, 0)
	move.button_mask = MOUSE_BUTTON_MASK_LEFT
	board._unhandled_input(move)
	_assert(board._drag_item == stand_sprite, "Moving the finger past the slop must pick the stand up")
	board._cancel_drag()

	# Big tiers: two full stands grow into a 2x2 Juice Corner that covers the target's tile.
	_assert(MergeBoard.item_size(js + 3) == 2 and MergeBoard.item_size(js + 2) == 1, "Juice Stand tiers 4-6 must cover 2x2 tiles")
	_assert(board._can_merge(board._items[Vector2i(5, 5)], board._items[Vector2i(6, 5)]), "Two Juice Stands with room around them must merge")
	board._merge(board._items[Vector2i(5, 5)], Vector2i(5, 5), board._items[Vector2i(6, 5)], Vector2i(6, 5))
	board._save_board()
	var corner_at := Vector2i(-99, -99)
	for a in board._items.keys():
		if int(board._items[a].get_meta("level")) == js + 3:
			corner_at = a
	_assert(MergeBoard.footprint(corner_at, js + 3).has(Vector2i(6, 5)), "The Juice Corner must cover the tile it was merged on")
	for c in MergeBoard.footprint(corner_at, js + 3):
		_assert(board._occ.get(c, Vector2i(-99, -99)) == corner_at, "Every tile under a 2x2 item must be marked as taken")
	_assert(not MergeBoard.saved_empty_cells().has(corner_at + Vector2i(1, 1)), "A 2x2 item's tiles must not count as free in the save")
	# Moving a 2x2 item: allowed onto free land, refused off the island or onto other items.
	_assert(board._fits(Vector2i(0, 6), js + 3, []), "A 2x2 item must fit on free tiles")
	_assert(not board._fits(Vector2i(7, 7), js + 3, []), "A 2x2 item must not hang off the island")
	_assert(not board._fits(Vector2i(2, 0), js + 3, []), "A 2x2 item must not overlap other items")
	# A merge that needs room is refused when the target is boxed in.
	var boxed := {Vector2i(0, 0): js + 2, Vector2i(7, 7): js + 2}
	for c in [Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(6, 7), Vector2i(7, 6), Vector2i(6, 6)]:
		boxed[c] = 0
	SaveManager.set_merge_items(boxed, true)
	await get_tree().process_frame
	_assert(not board._can_merge(board._items[Vector2i(0, 0)], board._items[Vector2i(7, 7)]), "A Juice Stand merge must be refused without a free 2x2 space")
	SaveManager.set_merge_items({Vector2i(0, 0): js + 5, Vector2i(4, 4): js + 5}, true)
	await get_tree().process_frame
	_assert(not board._can_merge(board._items[Vector2i(0, 0)], board._items[Vector2i(4, 4)]), "The Juice Store is the last tier and must not merge")
	_assert(MergeBoard.saved_empty_cells().size() == MergeBoard.island_cells().size() - 8, "Two 2x2 items must take 8 tiles")

	# Customers: no bush, no customers; with a bush they walk to a stand, drink and pay.
	var crowd: MergeCustomers = board.get_customers()
	SaveManager.set_merge_items({Vector2i(3, 3): js + 3}, true)
	await get_tree().process_frame
	_assert(not crowd.try_spawn(), "Customers must only come out of bushes")
	_assert(Economy.STORE_ITEMS.has(MergeBoard.BUSH), "The Store must sell bushes")
	_assert(not MergeBoard.is_juice_stand(MergeBoard.BUSH) and not MergeBoard.is_max_tier(MergeBoard.BUSH), "A bush is not a juice stand, and it merges")
	SaveManager.set_merge_items({Vector2i(0, 0): MergeBoard.BUSH, Vector2i(3, 3): js + 3}, true)
	await get_tree().process_frame
	var spawned := 0
	while crowd.try_spawn():
		spawned += 1
	_assert(spawned == MergeCustomers.seats_for(js + 3).size(), "Customers must fill each free seat once (got %d)" % spawned)
	var cash_before_customers := SaveManager.get_cash()
	for i in range(200):
		crowd.step(0.1)
	_assert(SaveManager.get_cash() >= cash_before_customers + spawned * MergeCustomers.pay_for(js + 3), "Customers must pay after drinking")
	_assert(MergeCustomers.pay_for(js + 5) > MergeCustomers.pay_for(js), "Bigger juice stands must earn more per customer")

	# Forests: fixed 2x2 obstacles, cleared with cash or by beating the Slash challenge.
	var forest := MergeBoard.FOREST
	var prev_cleared := SaveManager.get_forests_cleared()
	SaveManager.set_forests_cleared(0)
	_assert(MergeBoard.item_size(forest) == 2 and MergeBoard.is_fixed(forest) and not Economy.STORE_ITEMS.has(forest), "A forest must be a fixed 2x2 item that isn't sold")
	SaveManager.set_merge_items({Vector2i(0, 0): forest, Vector2i(4, 4): forest, Vector2i(2, 0): 0}, true)
	await get_tree().process_frame
	var forest_sprite: Sprite2D = board._items[Vector2i(0, 0)]
	board._try_pick(board.footprint_center(Vector2i(0, 0), forest) - Vector2(0, 10))
	_assert(board._drag_item == null, "A forest must not be picked up")
	_assert(not board._can_merge(forest_sprite, board._items[Vector2i(4, 4)]), "Forests must not merge")
	var forest_tap := [Vector2i(-9, -9)]
	board.item_tapped.connect(func(_id: int, _p: Vector2, c: Vector2i) -> void: forest_tap[0] = c)
	scene._on_item_tapped(forest, Vector2.ZERO, Vector2i(0, 0))
	_assert(scene._forest_modal.is_open(), "Tapping a forest must open the clear-forest popup")
	scene._forest_modal.close()
	SaveManager.spend_cash(SaveManager.get_cash())
	_assert(not MergeBoard.pay_to_clear_forest(Vector2i(0, 0)), "Clearing a forest without enough cash must fail")
	SaveManager.add_cash(MergeBoard.forest_price())
	var first_price := MergeBoard.forest_price()
	_assert(MergeBoard.pay_to_clear_forest(Vector2i(0, 0)), "Paying the price must clear the forest")
	_assert(SaveManager.get_cash() == 0 and not SaveManager.get_merge_items().has(Vector2i(0, 0)), "Clearing must spend the price and remove the forest")
	_assert(MergeBoard.forest_price() > first_price, "Each cleared forest must make the next one cost more")
	var target := MergeBoard.forest_challenge_target()
	_assert(MergeBoard.resolve_forest_challenge(Vector2i(4, 4), target, target - 1) == 0 and SaveManager.get_merge_items().has(Vector2i(4, 4)), "Missing the challenge target must keep the forest")
	var bonus := MergeBoard.resolve_forest_challenge(Vector2i(4, 4), target, target)
	_assert(bonus > 0 and SaveManager.get_cash() == bonus and not SaveManager.get_merge_items().has(Vector2i(4, 4)), "Beating the challenge must clear the forest and pay a bonus")
	# A new island starts open, with a small grove at the back; bought land comes forested.
	SaveManager.set_merge_plots([Vector2i.ZERO])
	SaveManager.clear_merge_island()
	MergeBoard.ensure_island_started()
	var fresh := SaveManager.get_merge_items()
	var grove := MergeBoard.START_FORESTS.size()
	_assert(grove <= 2 and fresh.values().count(forest) == grove, "A new island must start with 1 or 2 forests")
	_assert(fresh.values().count(0) + fresh.values().count(1) == MergeBoard.START_ITEMS.size(), "The starter boxes must all be there")
	SaveManager.add_cash(MergeBoard.next_land_price())
	MergeBoard.buy_plot(Vector2i(1, 0))
	var first_grown := grove + MergeBoard.FIRST_PLOT_FORESTS
	_assert(SaveManager.get_merge_items().values().count(forest) == first_grown, "The first bought land must be mostly open")
	SaveManager.add_cash(MergeBoard.next_land_price())
	MergeBoard.buy_plot(Vector2i(0, 1))
	_assert(SaveManager.get_merge_items().values().count(forest) == first_grown + 16 - MergeBoard.NEW_PLOT_CLEARINGS, "Later land must come forested (with a couple of clearings)")
	SaveManager.set_forests_cleared(prev_cleared)

	# Support items boost Juice Stands in range; decorations join up with their neighbours.
	for sid in [MergeBoard.TOILET, MergeBoard.CHERRY, MergeBoard.TRASH, MergeBoard.PATH, MergeBoard.HEDGE]:
		_assert(Economy.STORE_ITEMS.has(sid) and Economy.item_price(sid) > 0, "Support items and decorations must be sold in the Store")
	SaveManager.set_merge_items({
		Vector2i(0, 0): js + 2, Vector2i(2, 0): MergeBoard.CHERRY, Vector2i(1, 1): MergeBoard.TRASH,
		Vector2i(0, 2): MergeBoard.TOILET, Vector2i(7, 7): js,
		Vector2i(4, 4): MergeBoard.PATH, Vector2i(5, 4): MergeBoard.PATH, Vector2i(4, 5): MergeBoard.PATH,
		Vector2i(6, 0): MergeBoard.HEDGE,
	}, true)
	await get_tree().process_frame
	_assert(is_equal_approx(board.juice_multiplier(Vector2i(0, 0)), 1.0 + Economy.CHERRY_JUICE_BONUS + Economy.TRASH_JUICE_BONUS), "A cherry tree and a trash can in range must both raise juice value")
	_assert(is_equal_approx(board.juice_multiplier(Vector2i(7, 7)), 1.0), "Stands out of range must get no bonus")
	_assert(board.customer_weight(Vector2i(0, 0)) > board.customer_weight(Vector2i(7, 7)), "A toilet in range must draw more customers")
	_assert(board.stands_reached(Vector2i(2, 0)) == [Vector2i(0, 0)], "The cherry tree must reach only the nearby stand")
	_assert(board.autotile_mask(Vector2i(4, 4), MergeBoard.PATH) == 2 | 4, "A path must connect east and south to its neighbours")
	_assert(board.autotile_mask(Vector2i(6, 0), MergeBoard.HEDGE) == 0, "A lone hedge has no connections")
	var path_sprite: Sprite2D = board._items[Vector2i(4, 4)]
	_assert((path_sprite.texture as AtlasTexture).region.position == Vector2(64, 40), "A path must show the frame for its connections")
	_assert(path_sprite.get_parent() != board.get_items_layer(), "Paths must sit on the ground layer, under everything else")
	board._try_pick(board.footprint_center(Vector2i(5, 4), MergeBoard.PATH))
	board._drop(board.footprint_center(Vector2i(5, 6), MergeBoard.PATH))
	_assert(board.autotile_mask(Vector2i(4, 4), MergeBoard.PATH) == 4, "Moving a path away must update its old neighbour")
	# Dojo: a 2x2 production item with 2 tiers; tap to play Slash; 4 customers at a time go inside.
	var dojo := MergeBoard.DOJO
	_assert(MergeBoard.item_size(dojo) == 2 and MergeBoard.item_size(dojo + 1) == 2 and MergeBoard.is_max_tier(dojo + 1), "The Dojo must be 2x2 with 2 tiers")
	_assert(Economy.store_tab_of(dojo) == 0 and not Economy.STORE_ITEMS.has(dojo + 1), "The Store must sell the first Dojo tier in the Production tab")
	SaveManager.set_merge_items({Vector2i(0, 0): dojo, Vector2i(4, 0): dojo, Vector2i(2, 6): MergeBoard.BUSH}, true)
	await get_tree().process_frame
	_assert(board._can_merge(board._items[Vector2i(0, 0)], board._items[Vector2i(4, 0)]), "Two Dojos must merge into a Grand Dojo")
	scene._on_item_tapped(dojo, Vector2.ZERO, Vector2i(0, 0))
	_assert(scene._juice_modal.is_open() and scene._play_item == dojo, "Tapping a Dojo must open the play popup for Slash")
	scene._juice_modal.close()
	SaveManager.set_merge_items({Vector2i(0, 0): dojo, Vector2i(2, 6): MergeBoard.BUSH}, true)
	await get_tree().process_frame
	var dojo_guests := 0
	while crowd.try_spawn():
		dojo_guests += 1
	_assert(dojo_guests == 4, "A Dojo must take 4 customers at a time (got %d)" % dojo_guests)
	for i in range(80):
		crowd.step(0.1)
	await get_tree().create_timer(0.5).timeout  # Let the step-inside fade play.
	var inside := 0
	for c in crowd._customers:
		if c["state"] == "inside":
			inside += 1
			_assert(not (c["sprite"] as Sprite2D).visible or (c["sprite"] as Sprite2D).modulate.a < 0.5, "Customers must vanish into the Dojo")
	_assert(inside > 0, "Customers must go inside the Dojo")
	var dojo_cash := SaveManager.get_cash()
	for i in range(160):
		crowd.step(0.1)
	_assert(SaveManager.get_cash() >= dojo_cash + inside * MergeCustomers.pay_for(dojo), "Customers must pay after training in the Dojo")
	# Grill Stall: a 2x2 production item with one tier; two customers at a time sit on its stools.
	var grill := MergeBoard.GRILL
	_assert(MergeBoard.item_size(grill) == 2 and MergeBoard.is_max_tier(grill), "The Grill Stall must be 2x2 with 1 tier")
	_assert(Economy.store_tab_of(grill) == 0 and Economy.item_price(grill) > 0, "The Store must sell the Grill Stall in the Production tab")
	SaveManager.set_merge_items({Vector2i(0, 0): grill, Vector2i(4, 0): grill, Vector2i(2, 6): MergeBoard.BUSH}, true)
	await get_tree().process_frame
	_assert(not board._can_merge(board._items[Vector2i(0, 0)], board._items[Vector2i(4, 0)]), "Grill Stalls must not merge (one tier)")
	scene._on_item_tapped(grill, Vector2.ZERO, Vector2i(0, 0))
	_assert(scene._juice_modal.is_open() and scene._play_item == grill, "Tapping a Grill Stall must open the play popup for Skewer Sizzle")
	_assert(scene._juice_modal._body_label.text == Loc.t("grill.prompt"), "The Grill Stall popup must offer Skewer Sizzle only")
	scene._juice_modal.close()
	SaveManager.set_merge_items({Vector2i(0, 0): grill, Vector2i(2, 6): MergeBoard.BUSH}, true)
	await get_tree().process_frame
	for c in crowd._customers.duplicate():
		if is_instance_valid(c["sprite"]):
			(c["sprite"] as Node).queue_free()
	crowd._customers.clear()
	var grill_guests := 0
	while crowd.try_spawn():
		grill_guests += 1
	_assert(grill_guests == 2, "A Grill Stall must take 2 customers at a time (got %d)" % grill_guests)
	var grill_cash := SaveManager.get_cash()
	for i in range(200):
		crowd.step(0.1)
	_assert(SaveManager.get_cash() >= grill_cash + 2 * MergeCustomers.pay_for(grill), "Grill Stall customers must pay for their skewers")
	# Fruit Shop: crate (1x1) -> counter (2x1) -> stall (2x2), serving 1, 2 and 3 customers.
	var fs := MergeBoard.FRUIT_SHOP
	_assert(MergeBoard.is_fruit_shop(fs) and MergeBoard.is_fruit_shop(fs + 2) and not MergeBoard.is_fruit_shop(grill), "Fruit Shop tiers must be told apart")
	_assert(MergeBoard.item_dims(fs) == Vector2i(1, 1) and MergeBoard.item_dims(fs + 1) == Vector2i(2, 1) and MergeBoard.item_dims(fs + 2) == Vector2i(2, 2), "Fruit Shop tiers must cover 1x1, 2x1 and 2x2 tiles")
	_assert(MergeBoard.footprint(Vector2i(3, 3), fs + 1) == [Vector2i(3, 3), Vector2i(4, 3)], "The Fruit Counter must cover two tiles along x")
	_assert(Economy.store_tab_of(fs) == 0 and Economy.item_price(fs) > 0 and not Economy.STORE_ITEMS.has(fs + 1), "The Store must sell the Fruit Crate (only) in the Production tab")
	for t in range(3):
		_assert(MergeCustomers.seats_for(fs + t).size() == t + 1, "Fruit Shop tier %d must serve %d customers" % [t + 1, t + 1])
		var tex := MergeBoard.item_texture(fs + t)
		var d := MergeBoard.item_dims(fs + t)
		_assert(tex.get_width() == 16 * (d.x + d.y), "Fruit Shop tier %d art must be 16 px wide per tile of its footprint" % (t + 1))
		_assert(Loc.t(MergeBoard.item_name_key(fs + t)) != MergeBoard.item_name_key(fs + t), "Fruit Shop tier %d needs a name" % (t + 1))
	_assert(MergeBoard.footprint_offset(fs + 1) == Vector2(8.0, 4.0), "The Fruit Counter's centre must sit between its two tiles")
	SaveManager.set_merge_items({Vector2i(2, 2): fs, Vector2i(5, 5): fs, Vector2i(2, 6): MergeBoard.BUSH}, true)
	await get_tree().process_frame
	scene._on_item_tapped(fs, Vector2.ZERO, Vector2i(2, 2))
	_assert(scene._juice_modal.is_open() and scene._play_item == fs, "Tapping a Fruit Shop must open the play popup for Juice Jumble")
	_assert(scene._juice_modal._body_label.text == Loc.t("fruit.prompt"), "The Fruit Shop popup must offer Juice Jumble only")
	scene._juice_modal.close()
	_assert(board._can_merge(board._items[Vector2i(2, 2)], board._items[Vector2i(5, 5)]), "Two Fruit Crates must merge")
	board._merge(board._items[Vector2i(2, 2)], Vector2i(2, 2), board._items[Vector2i(5, 5)], Vector2i(5, 5))
	board._save_board()
	var counter_at := MergeBoard.NO_CELL
	for a in board._items.keys():
		if int(board._items[a].get_meta("level")) == fs + 1:
			counter_at = a
	_assert(counter_at != MergeBoard.NO_CELL and MergeBoard.footprint(counter_at, fs + 1).has(Vector2i(5, 5)), "Two crates must make a Fruit Counter on the target's tile")
	var counter_cells := MergeBoard.footprint(counter_at, fs + 1)
	_assert(board._occ.get(counter_cells[0]) == counter_at and board._occ.get(counter_cells[1]) == counter_at, "Both of the Fruit Counter's tiles must be taken")
	SaveManager.set_merge_items({Vector2i(1, 1): fs + 1, Vector2i(4, 4): fs + 1, Vector2i(2, 6): MergeBoard.BUSH}, true)
	await get_tree().process_frame
	board._merge(board._items[Vector2i(1, 1)], Vector2i(1, 1), board._items[Vector2i(4, 4)], Vector2i(4, 4))
	var stall_at := MergeBoard.NO_CELL
	for a in board._items.keys():
		if int(board._items[a].get_meta("level")) == fs + 2:
			stall_at = a
	_assert(stall_at != MergeBoard.NO_CELL and MergeBoard.footprint(stall_at, fs + 2).has(Vector2i(4, 4)), "Two counters must make a 2x2 Fruit Stall")
	_assert(MergeBoard.is_max_tier(fs + 2), "The Fruit Stall must be the last tier")
	board._save_board()
	SaveManager.set_merge_items({Vector2i(0, 0): fs + 2, Vector2i(2, 6): MergeBoard.BUSH}, true)
	await get_tree().process_frame
	for c in crowd._customers.duplicate():
		if is_instance_valid(c["sprite"]):
			(c["sprite"] as Node).queue_free()
	crowd._customers.clear()
	var fruit_guests := 0
	while crowd.try_spawn():
		fruit_guests += 1
	_assert(fruit_guests == 3, "A Fruit Stall must take 3 customers at a time (got %d)" % fruit_guests)
	var fruit_cash := SaveManager.get_cash()
	for i in range(200):
		crowd.step(0.1)
	_assert(SaveManager.get_cash() >= fruit_cash + floori(3 * MergeCustomers.pay_for(fs + 2)), "Fruit Shop customers must pay for their fruit")

	# Customers prefer pathways: with a path along the island's edge, the route follows it.
	var route_items := {}
	for i in range(8):
		route_items[Vector2i(i, 0)] = MergeBoard.PATH
		route_items[Vector2i(7, i)] = MergeBoard.PATH
	SaveManager.set_merge_items(route_items, true)
	await get_tree().process_frame
	var route := board.walk_route(board.cell_to_local(Vector2i(0, 0)), board.cell_to_local(Vector2i(7, 7)))
	var on_path := 0
	for pt in route:
		if route_items.has(board.local_to_cell(pt)):
			on_path += 1
	_assert(route.size() >= 13 and on_path == route.size(), "Customers must walk along the pathway when there is one (%d of %d steps on it)" % [on_path, route.size()])
	SaveManager.set_merge_items({}, true)
	await get_tree().process_frame
	_assert(board.walk_route(board.cell_to_local(Vector2i(0, 0)), board.cell_to_local(Vector2i(7, 7))).size() < 10, "Without paths customers take the short way")
	crowd._spawn_timer = 8.0  # Nobody may take the seat by themselves in the next frame.
	SaveManager.set_merge_items({Vector2i(0, 0): js + 2, Vector2i(2, 0): MergeBoard.CHERRY, Vector2i(1, 1): MergeBoard.TRASH, Vector2i(3, 3): MergeBoard.BUSH}, true)
	await get_tree().process_frame
	crowd._carry = 0.0
	var seated := 0
	while crowd.try_spawn():
		seated += 1
	var paid_before := SaveManager.get_cash()
	for i in range(200):
		crowd.step(0.1)
	var boosted := floori(float(seated * MergeCustomers.pay_for(js + 2)) * board.juice_multiplier(Vector2i(0, 0)))
	_assert(seated > 0 and SaveManager.get_cash() >= paid_before + boosted, "Boosted stands must pay more per juice")
	scene.queue_free()
	await get_tree().process_frame

	# Land: one free 8x8 plot, more bought next to it with cash.
	SaveManager.set_merge_plots([Vector2i.ZERO])
	_assert(MergeBoard.island_cells().size() == 64, "Merge island must start as one 8x8 plot")
	_assert(MergeBoard.candidate_plots().size() == 4, "One plot must offer land to the north, south, east and west")
	SaveManager.spend_cash(SaveManager.get_cash())
	_assert(not MergeBoard.buy_plot(Vector2i(1, 0)), "Buying land without enough cash must fail")
	_assert(not MergeBoard.buy_plot(Vector2i(2, 0)), "Land not next to the island must not be for sale")
	SaveManager.add_cash(MergeBoard.next_land_price())
	_assert(MergeBoard.buy_plot(Vector2i(1, 0)), "Buying the east plot with enough cash must work")
	_assert(SaveManager.get_cash() == 0, "Buying land must spend its price")
	_assert(MergeBoard.island_cells().size() == 128 and MergeBoard.island_cells().has(Vector2i(15, 7)), "Bought plot must add 64 tiles to the east")
	_assert(MergeBoard.candidate_plots().size() == 6, "Two plots side by side must offer 6 neighbours")
	_assert(Economy.land_price(2) > Economy.land_price(1), "Each extra plot must cost more")

	SaveManager.set_merge_plots(prev_plots)
	if prev_started:
		SaveManager.set_merge_items(prev_items, false)
	else:
		SaveManager.clear_merge_island()
		_assert(not SaveManager.is_merge_started(), "clear_merge_island must reset the starter flag")
	SaveManager.spend_cash(SaveManager.get_cash())
	SaveManager.add_cash(prev_cash)

## Lists in popups scroll by dragging on their rows, even when the drag starts on a button, and a
## scroll doesn't click the button the finger started on.
func _test_touch_scroll() -> void:
	var store := StoreModal.new()
	add_child(store)
	store.size = Vector2(720, 1280)
	store.open()
	await get_tree().create_timer(0.5).timeout
	var scroll := _find_touch_scroll(store)
	_assert(scroll != null, "The Store list must use touch scrolling")
	if scroll == null:
		store.queue_free()
		return
	store.select_tab(2)  # The longest tab, so there is something to scroll.
	await get_tree().process_frame
	var btn: Button = store._row_of[MergeBoard.PATH]["buy"]
	var clicked := [false]
	btn.pressed.connect(func() -> void: clicked[0] = true)
	var start := btn.get_global_rect().get_center()
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	press.position = start
	scroll._input(press)
	var before := scroll.scroll_vertical
	for i in range(1, 9):
		var mm := InputEventMouseMotion.new()
		mm.position = start - Vector2(0, 20 * i)
		mm.button_mask = MOUSE_BUTTON_MASK_LEFT
		scroll._input(mm)
	_assert(scroll.is_dragging() and scroll.scroll_vertical > before, "Dragging up on a row must scroll the list")
	var release := InputEventMouseButton.new()
	release.button_index = MOUSE_BUTTON_LEFT
	release.pressed = false
	release.position = start - Vector2(0, 160)
	scroll._input(release)
	_assert(not scroll.is_dragging() and not clicked[0], "A scroll must not click the button it started on")
	for path in ["res://scripts/ui/language_modal.gd", "res://scripts/ui/power_up_modal.gd", "res://scripts/ui/skin_modal.gd"]:
		_assert((load(path) as GDScript).source_code.contains("TouchScroll.new()"), "%s must use touch scrolling" % path)
	store.queue_free()


func _find_touch_scroll(n: Node) -> TouchScroll:
	if n is TouchScroll:
		return n
	for c in n.get_children():
		var r := _find_touch_scroll(c)
		if r != null:
			return r
	return null


## The Store is split into tabs that cover every item, and a first visit to Merge Mode walks the
## player through putting down a stand and a bush, earning, a short Fruit Drop run, boxes and expanding.
func _test_store_tabs_and_merge_tutorial() -> void:
	var all: Array = []
	for tab in Economy.STORE_TABS:
		all.append_array(tab["items"])
	_assert(all == Array(Economy.STORE_ITEMS), "Store tabs must list every Store item once, in order")
	_assert(Economy.store_tab_of(MergeBoard.CHERRY) == 1 and Economy.store_tab_of(MergeBoard.PATH) == 2, "Support and decoration items must have their own tabs")
	var store := StoreModal.new()
	add_child(store)
	store.select_tab(1)
	_assert((store._row_of[MergeBoard.TOILET]["panel"] as Control).visible and not (store._row_of[MergeBoard.JUICE_STAND]["panel"] as Control).visible, "A tab must show only its own items")
	store.queue_free()

	var prev_items := SaveManager.get_merge_items()
	var prev_plots := SaveManager.get_merge_plots()
	var prev_cash := SaveManager.get_cash()
	var prev_cleared := SaveManager.get_forests_cleared()
	SaveManager.set_merge_plots([Vector2i.ZERO])
	SaveManager.clear_merge_island()
	SaveManager.spend_cash(SaveManager.get_cash())
	SaveManager.set_merge_tutorial_done(false)
	var prev_stash := SaveManager.get_stash()
	var prev_box := SaveManager.get_box()
	var prev_best: int = SaveManager.get_high_score(GameMode.Mode.NORMAL)
	SaveManager._stash = [] as Array[int]
	SaveManager._box = [] as Array[int]
	SaveManager._high_score = 0
	MergeTutorial.resume_step = -1
	var scene := (ResourceLoader.load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	add_child(scene)
	await get_tree().create_timer(0.3).timeout
	var tut: MergeTutorial = scene._tutorial
	_assert(tut != null and tut.get_step() == MergeTutorial.Step.STAND, "A first visit to Merge Mode must start the tutorial")
	_assert(SaveManager.get_cash() == MergeTutorial.STARTER_CASH and SaveManager.get_stash() == Array(MergeTutorial.STARTER_ITEMS), "The tutorial must give the starter cash, a Juice Table and a Bush")
	_assert(MergeTutorial.STARTER_CASH >= MergeBoard.next_land_price() + Economy.JUICE_TABLE_PRICE, "The starter cash must cover land and the goal after it")
	tut.start()
	MergeTutorial.resume_step = -1
	tut.start()
	_assert(SaveManager.get_stash().size() == 2 and SaveManager.get_cash() == MergeTutorial.STARTER_CASH, "The gifts must come only once")
	await get_tree().process_frame
	_assert(scene.get_stash_button(MergeBoard.JUICE_STAND) != null and tut._targets().size() == 1 and tut._targets()[0].distance_to(scene.get_stash_button(MergeBoard.JUICE_STAND).get_global_rect().get_center()) < 2.0, "The tutorial must point at the Juice Table in the stash")
	_assert(scene.place_from_stash(MergeBoard.JUICE_STAND), "Tapping the stashed Juice Table must place it")
	await get_tree().process_frame
	await get_tree().process_frame
	_assert(tut.get_step() == MergeTutorial.Step.BUSH, "Placing the Juice Table must move on to the Bush")
	_assert(scene.place_from_stash(MergeBoard.BUSH), "Tapping the stashed Bush must place it")
	await get_tree().process_frame
	await get_tree().process_frame
	_assert(tut.get_step() == MergeTutorial.Step.EARN, "Placing the Bush must move on to earning from customers")
	tut._on_paid(1, Vector2.ZERO)
	_assert(tut.get_step() == MergeTutorial.Step.PLAY and not tut._next_button.visible, "A customer paying must move on to playing")
	_assert(tut._targets().size() == 1, "The play step must point at the Juice Table")
	scene._juice_modal.open(MergeBoard.JUICE_STAND)
	await get_tree().process_frame
	_assert(tut._targets().size() == 1 and tut._targets()[0].distance_to(scene._juice_modal._play_button.get_global_rect().get_center()) < 2.0, "It must point at Play once the popup is open")
	scene.queue_free()
	await get_tree().process_frame

	# The run it sends them to ends at its score, pays, and leads back to the next step.
	_assert(not MergeTutorial.is_training(GameMode.Mode.FRENZY) and MergeTutorial.is_training(GameMode.Mode.NORMAL), "Only Fruit Drop is the tutorial's run")
	var mode_before := SceneManager.selected_mode
	SceneManager.selected_mode = GameMode.Mode.NORMAL
	SceneManager.forest_challenge = {}
	var run: Node = (ResourceLoader.load(SceneManager.GAME_SCENE) as PackedScene).instantiate()
	add_child(run)
	await get_tree().process_frame
	var cash_before := SaveManager.get_cash()
	run._board.score = MergeTutorial.TRAINING_SCORE - 1
	run._on_board_score_changed(MergeTutorial.TRAINING_SCORE - 1, 0, 10)
	await get_tree().process_frame
	_assert(not run._board.is_game_over, "The tutorial's run must go on until its score")
	run._board.score = MergeTutorial.TRAINING_SCORE
	run._on_board_score_changed(MergeTutorial.TRAINING_SCORE, 0, 10)
	await get_tree().process_frame
	_assert(run._board.is_game_over and SaveManager.get_cash() == cash_before + Economy.cash_for_run(MergeTutorial.TRAINING_SCORE), "It must end there and pay like any run")
	_assert(not run._play_again_button.visible and run._game_over_title.text == Loc.t("tutorial.run_done"), "The way on must be back to the island")
	_assert(MergeTutorial.resume_step == MergeTutorial.Step.PLAY + 1 and not MergeTutorial.is_training(GameMode.Mode.NORMAL), "The tutorial must go on after it")
	run.queue_free()
	SceneManager.selected_mode = mode_before
	await get_tree().process_frame

	scene = (ResourceLoader.load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	add_child(scene)
	await get_tree().create_timer(0.3).timeout
	tut = scene._tutorial
	_assert(tut.get_step() == MergeTutorial.Step.MERGE, "Back on the island it must go on with merging")
	var pair := tut._merge_pair()
	_assert(pair.size() == 2 and tut._targets().size() == 2, "The merge step must point from one box to its match")
	var board: MergeBoard = scene._board
	board._try_pick(board.footprint_center(pair[0], int(board._items[pair[0]].get_meta("level"))) - Vector2(0, 10))
	_assert(board._drag_item != null and board._drag_from == pair[0], "The box the tutorial points at must be pickable")
	if board._drag_item != null:
		# Let go exactly where the arrow ends.
		board._drop(board.get_global_transform_with_canvas().affine_inverse() * tut._targets()[1])
	_assert(tut.get_step() == MergeTutorial.Step.SELL, "Merging must move on to opening a box")
	var box_at := tut._best_box()
	cash_before = SaveManager.get_cash()
	board.item_tapped.emit(int(board._items[box_at].get_meta("level")), Vector2.ZERO, box_at)
	_assert(tut.get_step() == MergeTutorial.Step.EXPAND and SaveManager.get_cash() > cash_before, "Opening a box must pay and move on to expanding")
	scene._set_expand_mode(true)
	await get_tree().process_frame
	await get_tree().process_frame
	_assert(tut.get_step() == MergeTutorial.Step.EXPAND and tut._targets()[0].distance_to(scene.get_plot_button().get_global_rect().get_center()) < 2.0, "With enough cash it must point at a plot")
	scene.get_plot_button().pressed.emit()
	await get_tree().process_frame
	await get_tree().process_frame
	_assert(SaveManager.get_merge_plots().size() == 2 and tut.get_step() == MergeTutorial.Step.DONE, "Buying land must finish the steps")
	tut._advance()
	_assert(SaveManager.is_merge_tutorial_done(), "Finishing the tutorial must be saved so it doesn't come back")
	SaveManager._stash = prev_stash
	SaveManager._box = prev_box
	SaveManager._high_score = prev_best
	scene.queue_free()
	await get_tree().process_frame

	SaveManager.set_merge_plots(prev_plots)
	SaveManager.set_merge_items(prev_items, false)
	SaveManager.set_forests_cleared(prev_cleared)
	SaveManager.spend_cash(SaveManager.get_cash())
	SaveManager.add_cash(prev_cash)


## Daily missions: 3 different random missions a day, progress from runs and Merge Mode, cash
## when claimed. Forest challenges use a random mini-game with that game's own target.
func _test_daily_missions_and_random_challenges() -> void:
	var prev_missions := SaveManager.get_daily_missions()
	var prev_cash := SaveManager.get_cash()
	var prev_stash := SaveManager.get_stash()
	var a := DailyMissions.generate("2026-01-01")
	_assert(a.size() == DailyMissions.COUNT, "There must be %d daily missions" % DailyMissions.COUNT)
	_assert(str(a) == str(DailyMissions.generate("2026-01-01")), "The same day must give the same missions")
	var kinds := {}
	for m in a:
		kinds[m["type"]] = true
		_assert(not DailyMissions.describe(m).is_empty() and int(m["reward"]) > 0, "Every mission must have a description and a reward")
	_assert(kinds.size() == DailyMissions.COUNT, "A day's missions must all be different kinds")
	var differs := false
	for d in range(2, 12):
		if str(DailyMissions.generate("2026-01-%02d" % d)) != str(a):
			differs = true
	_assert(differs, "Different days must give different missions")

	# A known set: play 3 runs, score 300 in Slash, merge 5 items.
	SaveManager.set_daily_missions({"day": DailyMissions.today(), "list": [
		{"type": DailyMissions.PLAY_ANY, "goal": 3, "mode": -1, "progress": 0, "reward": 40, "claimed": false},
		{"type": DailyMissions.SCORE_MODE, "goal": 300, "mode": GameMode.Mode.SLASH, "progress": 0, "reward": 60, "claimed": false},
		{"type": DailyMissions.MERGE_ITEMS, "goal": 5, "mode": -1, "progress": 0, "reward": 40, "claimed": false},
	]})
	DailyMissions.take_completed()
	DailyMissions.record_run(GameMode.Mode.NORMAL, 5000, 10)
	DailyMissions.record_run(GameMode.Mode.SLASH, 120)
	var ms := DailyMissions.get_missions()
	_assert(int(ms[0]["progress"]) == 2 and int(ms[1]["progress"]) == 120, "Runs must count, and only the matching game's score counts")
	_assert(DailyMissions.claimable_count() == 0 and DailyMissions.claim(0) == 0, "Unfinished missions can't be claimed")
	DailyMissions.record_run(GameMode.Mode.SLASH, 350)
	_assert(DailyMissions.claimable_count() == 2, "Finishing missions must make them claimable")
	_assert(DailyMissions.take_completed().size() == 2, "Completed missions must be announced once")
	SaveManager.spend_cash(SaveManager.get_cash())
	_assert(DailyMissions.claim(1) == 60 and SaveManager.get_cash() == 60, "Claiming must pay the reward")
	_assert(DailyMissions.claim(1) == 0, "A mission can only be claimed once")
	for i in range(5):
		DailyMissions.add(DailyMissions.MERGE_ITEMS, 1)
	_assert(DailyMissions.is_complete(DailyMissions.get_missions()[2]), "Merging on the island must count")
	SaveManager.set_daily_missions({"day": "2000-01-01", "list": []})
	_assert(DailyMissions.get_missions().size() == DailyMissions.COUNT and String(SaveManager.get_daily_missions()["day"]) == DailyMissions.today(), "A new day must bring new missions")
	var modal := MissionsModal.new()
	add_child(modal)
	modal.open()
	await get_tree().process_frame
	_assert(modal._list.get_child_count() == DailyMissions.COUNT, "The Missions popup must list today's missions")
	modal.queue_free()

	# Forest challenges: a random mini-game per forest, each with its own target.
	var seen := {}
	for x in range(0, 48, 2):
		for y in range(0, 16, 2):
			seen[MergeBoard.forest_challenge_mode(Vector2i(x, y))] = true
	_assert(seen.size() == Economy.FOREST_CHALLENGE_MODES.size(), "Forest challenges must use every mini-game (got %d)" % seen.size())
	_assert(seen.has(GameMode.Mode.SKEWER), "Skewer Sizzle must be one of the forest challenges")
	_assert(MergeBoard.forest_challenge_mode(Vector2i(2, 4)) == MergeBoard.forest_challenge_mode(Vector2i(2, 4)), "A forest's challenge must not reroll")
	_assert(MergeBoard.forest_challenge_target(GameMode.Mode.NORMAL) > MergeBoard.forest_challenge_target(GameMode.Mode.SLASH), "Each mini-game must have a target on its own scale")
	_assert(MergeBoard.challenge_scene(GameMode.Mode.FRENZY) == SceneManager.GAME_SCENE and MergeBoard.challenge_scene(GameMode.Mode.SLASH) == SceneManager.SLASH_SCENE and MergeBoard.challenge_scene(GameMode.Mode.SKEWER) == SceneManager.SKEWER_SCENE, "Challenges must open the right game")
	_assert(GameMode.get_minigame_name(GameMode.Mode.SKEWER) == Loc.t("minigame.4"), "Skewer Sizzle must have its own name in missions and challenges")

	for id in SaveManager.get_stash():
		SaveManager.take_from_stash(id)
	for id in prev_stash:
		SaveManager.add_to_stash(id)
	SaveManager.set_daily_missions(prev_missions)
	SaveManager.spend_cash(SaveManager.get_cash())
	SaveManager.add_cash(prev_cash)
	DailyMissions.take_completed()


## Fishpond (3x3), three Vending Machines and a Pine Tree in the Decoration tab; the Settings
## tester button adds cash; the end-of-run card can be hidden to see the jar and brought back.
func _test_new_decorations_and_tester_tools() -> void:
	var deco: Array = Economy.STORE_TABS[2]["items"]
	for id in [MergeBoard.POND, MergeBoard.VENDING, MergeBoard.VENDING + 1, MergeBoard.VENDING + 2, MergeBoard.PINE, MergeBoard.FLOWERBED, MergeBoard.FENCE, MergeBoard.BENCH, MergeBoard.FOUNTAIN, MergeBoard.LANTERN, MergeBoard.BAMBOO]:
		_assert(deco.has(id) and Economy.STORE_ITEMS.has(id) and Economy.item_price(id) > 0, "Decoration %d must be sold in the Decoration tab" % id)
		_assert(Loc.t(MergeBoard.item_name_key(id)) != MergeBoard.item_name_key(id), "Decoration %d must have a name" % id)
		_assert(MergeBoard.is_max_tier(id), "Decoration %d must not merge" % id)
	_assert(MergeBoard.item_size(MergeBoard.POND) == 3 and MergeBoard.footprint(Vector2i(2, 2), MergeBoard.POND).size() == 9, "The Fishpond must cover 3x3 tiles")
	_assert(MergeBoard.item_size(MergeBoard.PINE) == 1 and MergeBoard.item_size(MergeBoard.VENDING) == 1, "Pine and Vending Machines must be 1x1")
	_assert(MergeBoard.item_size(MergeBoard.FOUNTAIN) == 2, "The Fountain must cover 2x2 tiles")
	_assert(MergeBoard.AUTOTILE_ITEMS.has(MergeBoard.FLOWERBED) and MergeBoard.AUTOTILE_ITEMS.has(MergeBoard.FENCE), "Flower beds and fences must join up with their neighbours")
	_assert(MergeBoard.item_texture(MergeBoard.FENCE, 2) != MergeBoard.item_texture(MergeBoard.FENCE, 8), "Fence pieces must change with their connections")
	var prev_items := SaveManager.get_merge_items()
	SaveManager.set_merge_items({}, true)
	_assert(MergeBoard.add_box_to_save(MergeBoard.POND), "A bought Fishpond must find a 3x3 spot")
	var placed := SaveManager.get_merge_items()
	var anchor: Vector2i = placed.keys()[0]
	for c in MergeBoard.footprint(anchor, MergeBoard.POND):
		_assert(MergeBoard.island_cells().has(c), "The Fishpond must sit fully on the island")
	SaveManager.set_merge_items(prev_items, true)

	var prev_cash := SaveManager.get_cash()
	_assert(not SettingsModal.SHOW_TESTER_TOOLS, "Players must not get the tester buttons")
	var plain := SettingsModal.new()
	add_child(plain)
	await get_tree().process_frame
	plain.open()
	_assert(plain._tester_cash_button == null and plain._tester_ruby_button == null and plain._tester_build_button == null, "Settings must hide the tester buttons")
	plain.queue_free()
	SettingsModal.show_tester_tools = true
	var settings := SettingsModal.new()
	add_child(settings)
	await get_tree().process_frame
	SettingsModal.show_tester_tools = SettingsModal.SHOW_TESTER_TOOLS
	_assert(settings._tester_cash_button != null, "Settings must have the tester cash button when turned on")
	settings._tester_cash_button.pressed.emit()
	_assert(SaveManager.get_cash() == prev_cash + SettingsModal.TESTER_CASH, "The tester button must add 10,000 cash")
	var had_rubies := SaveManager.get_rubies()
	settings._tester_ruby_button.pressed.emit()
	_assert(SaveManager.get_rubies() == had_rubies + 1000, "The tester button must add 1,000 rubies")
	SaveManager.spend_rubies(1000)
	settings.queue_free()
	SaveManager.spend_cash(SaveManager.get_cash())
	SaveManager.add_cash(prev_cash)

	SceneManager.selected_mode = GameMode.Mode.NORMAL
	var game: Node = load("res://scenes/game/game.tscn").instantiate()
	add_child(game)
	await get_tree().process_frame
	game._game_over_overlay.visible = true
	game.hide_results()
	await get_tree().create_timer(0.4).timeout
	_assert(not game._game_over_overlay.visible and game._show_results_button.visible, "Hiding the results must show the board and a button to bring them back")
	game.show_results()
	_assert(game._game_over_overlay.visible and not game._show_results_button.visible, "The results must come back")
	game.queue_free()
	await get_tree().process_frame



## Buildings and potions have shops of their own. Things from the island go into the cardboard box one by
## one, and a tap in its popup moves them into the stash.
func _test_shops_and_cardboard_box() -> void:
	# Two shops: every item is sold in exactly one of them, and all potions in the Potion Shop.
	var shops := {}
	for shop in [Economy.Shop.BUILDINGS, Economy.Shop.POTIONS]:
		shops[shop] = StoreModal.new(shop)
		add_child(shops[shop])
	for id in Economy.STORE_ITEMS:
		var potion := MergeBoard.is_potion(id) or MergeBoard.is_sky_potion(id) or MergeBoard.is_land_spell(id)
		_assert(shops[Economy.Shop.POTIONS]._row_of.has(id) == potion and shops[Economy.Shop.BUILDINGS]._row_of.has(id) != potion, "Item %d must be in the right shop" % id)
	for shop in shops:
		(shops[shop] as Node).queue_free()

	var prev_items := SaveManager.get_merge_items()
	var prev_looks := SaveManager.get_bush_looks()
	var prev_piers := SaveManager.get_piers()
	var prev_plots := SaveManager.get_merge_plots()
	var prev_lands := SaveManager.get_land_looks()
	var prev_cash := SaveManager.get_cash()
	var prev_stash := SaveManager.get_stash()
	var prev_box := SaveManager.get_box()
	SaveManager._stash.clear()
	SaveManager._box.clear()
	var table := MergeBoard.JUICE_STAND
	var pine := MergeBoard.PINE
	var grill := MergeBoard.GRILL
	var jar := Vector2i(6, 1)
	SaveManager.set_merge_plots([Vector2i.ZERO, Vector2i(1, 0)] as Array[Vector2i])
	SaveManager.set_land_look(Vector2i(1, 0), MergeBoard.Land.WATER)
	SaveManager.set_piers({Vector2i(8, 3): 1})
	SaveManager.set_merge_items({Vector2i(1, 1): pine, Vector2i(3, 1): pine, Vector2i(1, 4): grill, jar: MergeBoard.TIP_JAR, Vector2i(5, 5): MergeBoard.FOREST}, true)
	SaveManager.set_tip_jar(jar, 7)
	var scene: Node = (ResourceLoader.load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	add_child(scene)
	await get_tree().create_timer(0.3).timeout
	var board: MergeBoard = scene._board
	board.get_customers().set_process(false)  # So nobody pays meanwhile.
	var over: Vector2 = scene._box_button.get_global_rect().get_center()
	var to_box := func(cell: Vector2i, id: int) -> void:
		board._try_pick(board.footprint_center(cell, id) - Vector2(0, 6 if id != MergeBoard.PIER else 0))
		_assert(board._drag_item != null and board._drag_from == cell, "Item %d must be picked up" % id)
		_assert(scene.get_node("HUD").mouse_behavior_recursive == Control.MOUSE_BEHAVIOR_DISABLED, "The buttons must let a drag through")
		board._drop(board.get_global_transform_with_canvas().affine_inverse() * over)

	# One by one from the island into the box, and only what is dropped on it.
	to_box.call(Vector2i(1, 1), pine)
	_assert(SaveManager.get_box() == [pine] and SaveManager.get_stash().is_empty(), "Something dropped on the box must be in it, not in the stash")
	_assert(SaveManager.get_merge_items().values().count(pine) == 1 and not board._items.has(Vector2i(1, 1)), "Only that one may leave the island")
	_assert(scene._box_badge.visible and scene._box_badge.text == "1" and not scene._stash_bar.visible, "The box must count what's inside, and the stash stay away")
	_assert(scene.get_node("HUD").mouse_behavior_recursive == Control.MOUSE_BEHAVIOR_INHERITED, "The buttons must work again after a drag")
	to_box.call(Vector2i(1, 4), grill)
	_assert(QuickPlayModal.is_unlocked(GameMode.Mode.SKEWER), "A mini-game stays open while its building is in the box")
	to_box.call(Vector2i(3, 1), pine)
	to_box.call(Vector2i(8, 3), MergeBoard.PIER)
	var cash := SaveManager.get_cash()
	to_box.call(jar, MergeBoard.TIP_JAR)
	_assert(SaveManager.get_cash() == cash + 7, "The coins in a Tip Jar must be paid out")
	_assert(SaveManager.get_piers().is_empty() and SaveManager.get_merge_items() == {Vector2i(5, 5): MergeBoard.FOREST}, "Piers can go in too")
	SaveManager._load()
	_assert(SaveManager.get_box() == [pine, grill, pine, MergeBoard.PIER, MergeBoard.TIP_JAR], "The box must be saved")

	# The popup: a tap takes one out, into the stash.
	scene._box_button.pressed.emit()
	await get_tree().process_frame
	var modal: StorageBoxModal = scene._box_modal
	_assert(modal.is_open() and modal._buttons.size() == 4, "The popup must show one tile per kind")
	modal.get_item_button(pine).pressed.emit()
	_assert(SaveManager.get_stash() == [pine] and SaveManager.get_box().count(pine) == 1 and SaveManager.get_box().size() == 4, "A tap must move exactly one into the stash")
	modal.get_item_button(pine).pressed.emit()
	_assert(modal.get_item_button(pine) == null and SaveManager.get_stash() == [pine, pine], "The last one takes its tile along")
	for id in SaveManager.get_box():
		modal.get_item_button(id).pressed.emit()
	_assert(SaveManager.get_box().is_empty() and SaveManager.get_stash().size() == 5 and modal._empty.visible and not scene._box_badge.visible, "An empty box must say so")
	modal.close()
	_assert(scene.place_from_stash(pine) and SaveManager.get_merge_items().values().has(pine), "What was taken out can be placed again")

	# From the stash into the box, but never a potion.
	board.begin_stash_drag(pine, over)
	_assert(not scene.drop_stash_item(pine, over) and SaveManager.get_box() == [pine] and not SaveManager.get_stash().has(pine), "A stash item can be put away too")
	SaveManager.add_to_stash(MergeBoard.POTION)
	board.begin_stash_drag(MergeBoard.POTION, over)
	_assert(not scene.drop_stash_item(MergeBoard.POTION, over) and SaveManager.get_stash().has(MergeBoard.POTION) and SaveManager.get_box() == [pine], "Potions stay in the stash")

	# A festival in the box keeps its own progress, apart from a new one in the stash.
	SaveManager._stash.clear()
	SaveManager._box.clear()
	SaveManager.set_land_look(Vector2i(1, 0), MergeBoard.Land.SPRING)
	SaveManager.set_merge_items({Vector2i.ZERO: MergeBoard.FESTIVAL}, true, null, null, {Vector2i.ZERO: {"phase": 1, "work": 500.0, "hired": 0}})
	await get_tree().process_frame
	to_box.call(Vector2i.ZERO, MergeBoard.FESTIVAL)
	SaveManager.add_to_stash(MergeBoard.FESTIVAL)
	SaveManager._load()
	_assert(SaveManager.get_box() == [MergeBoard.FESTIVAL] and SaveManager.take_stashed_grand(MergeBoard.FESTIVAL).is_empty(), "A new festival must not take over the boxed one's progress")
	SaveManager.box_to_stash(MergeBoard.FESTIVAL)
	var state := SaveManager.take_stashed_grand(MergeBoard.FESTIVAL)
	_assert(int(state.get("phase", -1)) == 1 and float(state.get("work", 0.0)) >= 500.0, "A festival taken out of the box must have its progress (%s)" % str(state))

	scene.queue_free()
	SaveManager._stash = prev_stash
	SaveManager._box = prev_box
	SaveManager.set_land_look(Vector2i(1, 0), MergeBoard.Land.SPRING)
	SaveManager.set_merge_plots(prev_plots)
	for plot in prev_lands:
		SaveManager.set_land_look(plot, prev_lands[plot])
	SaveManager.set_piers(prev_piers)
	SaveManager.set_merge_items(prev_items, true, prev_looks)
	SaveManager.spend_cash(SaveManager.get_cash())
	SaveManager.add_cash(prev_cash)
	await get_tree().process_frame


## Stash: Store items and mission boxes wait there; a tap places one on a free spot.
func _test_stash_and_box_rewards() -> void:
	var prev_items := SaveManager.get_merge_items()
	var prev_stash := SaveManager.get_stash()
	var prev_missions := SaveManager.get_daily_missions()
	var prev_cash := SaveManager.get_cash()
	for id in prev_stash:
		SaveManager.take_from_stash(id)
	SaveManager.set_merge_items({Vector2i(0, 0): 0}, true)
	var scene: Node = (ResourceLoader.load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	add_child(scene)
	await get_tree().create_timer(0.3).timeout
	_assert(not scene._stash_bar.visible, "An empty stash must not show")
	SaveManager.add_to_stash(MergeBoard.PINE, 2)
	SaveManager.add_to_stash(MergeBoard.BUSH)
	await get_tree().process_frame
	_assert(scene._stash_bar.visible and scene._stash_buttons.size() == 2, "The stash bar must show one button per kind")
	_assert(scene.place_from_stash(MergeBoard.PINE), "Tapping a stashed item must place it")
	_assert(SaveManager.get_merge_items().values().count(MergeBoard.PINE) == 1 and SaveManager.get_stash().count(MergeBoard.PINE) == 1, "Placing takes exactly one from the stash")
	var full := {}
	for c in MergeBoard.island_cells():
		full[c] = MergeBoard.PATH
	SaveManager.set_merge_items(full, true)
	_assert(not scene.place_from_stash(MergeBoard.BUSH) and SaveManager.get_stash().has(MergeBoard.BUSH), "With no room the item must stay in the stash")
	scene.queue_free()
	for id in SaveManager.get_stash():
		SaveManager.take_from_stash(id)

	# Missions give a box too, straight into the stash.
	SaveManager.set_daily_missions({"day": DailyMissions.today(), "list": [
		{"type": DailyMissions.PLAY_ANY, "goal": 1, "mode": -1, "progress": 1, "reward": 60, "box": 0, "claimed": false},
		{"type": DailyMissions.SCORE_MODE, "goal": 10, "mode": 0, "progress": 10, "reward": 90, "box": 1, "claimed": false},
		{"type": DailyMissions.MERGE_ITEMS, "goal": 5, "mode": -1, "progress": 0, "reward": 60, "claimed": false},
	]})
	DailyMissions.claim(0)
	DailyMissions.claim(1)
	_assert(SaveManager.get_stash() == [MergeBoard.BOX, MergeBoard.BOX + 1], "Claiming missions must put their boxes in the stash")
	for m in DailyMissions.generate("2026-02-02"):
		_assert(MergeBoard.is_box(DailyMissions.reward_box(m)), "Every mission must reward a box")
	for id in SaveManager.get_stash():
		SaveManager.take_from_stash(id)
	for id in prev_stash:
		SaveManager.add_to_stash(id)
	SaveManager.set_daily_missions(prev_missions)
	SaveManager.set_merge_items(prev_items, true)
	SaveManager.spend_cash(SaveManager.get_cash())
	SaveManager.add_cash(prev_cash)
	await get_tree().process_frame


## Bushes merge up to level 3 whatever they look like, keep their look when moved or reloaded, and
## bigger ones bring more customers.
func _test_bush_levels_and_looks() -> void:
	var prev_items := SaveManager.get_merge_items()
	var prev_looks := SaveManager.get_bush_looks()
	var bush := MergeBoard.BUSH
	var lush := bush
	for tier in range(3):
		var id: int = MergeBoard.LINES[MergeBoard.line_of(bush)][tier]
		var sheet := MergeBoard.ITEM_TEXTURES[id]
		_assert(MergeBoard.is_bush(id) and MergeBoard.item_size(id) == 1, "Bush level %d must be a one-tile bush" % (tier + 1))
		_assert(sheet.get_width() == 32 * MergeBoard.BUSH_LOOKS, "Bush level %d must have a frame for every look" % (tier + 1))
		if tier == 1:
			lush = id
		if tier > 0:
			_assert(Economy.BUSH_CUSTOMERS[tier] > 2.0 * Economy.BUSH_CUSTOMERS[tier - 1], "A merged bush must bring more customers than the two it came from")
	SaveManager.set_merge_items({Vector2i(0, 0): bush, Vector2i(1, 0): bush, Vector2i(2, 0): lush, Vector2i(3, 0): lush, Vector2i(5, 5): bush}, false, {Vector2i(0, 0): 1, Vector2i(1, 0): 2, Vector2i(2, 0): 0, Vector2i(3, 0): 3})
	var scene: Node = (ResourceLoader.load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	add_child(scene)
	await get_tree().process_frame
	var board: MergeBoard = scene._board
	_assert(int(board._items[Vector2i(5, 5)].get_meta("look")) == MergeBoard.default_bush_look(Vector2i(5, 5)), "A bush from an older save must get a look")
	_assert(is_equal_approx(board.get_customers().bush_power(), 3.0 + 2.0 * Economy.BUSH_CUSTOMERS[1]), "Bigger bushes must count for more customers")
	var a: Sprite2D = board._items[Vector2i(0, 0)]
	var b: Sprite2D = board._items[Vector2i(1, 0)]
	_assert(a.texture != b.texture and board._can_merge(a, b), "Bushes with different looks must merge")
	_assert(not board._can_merge(b, board._items[Vector2i(2, 0)]), "Bushes of different levels must not merge")
	board._merge(a, Vector2i(0, 0), b, Vector2i(1, 0))
	board._merge(board._items[Vector2i(2, 0)], Vector2i(2, 0), board._items[Vector2i(3, 0)], Vector2i(3, 0))
	board._save_board()
	var items := SaveManager.get_merge_items()
	_assert(int(items.get(Vector2i(1, 0), -1)) == lush and MergeBoard.tier_of(int(items.get(Vector2i(3, 0), -1))) == 2, "Bushes must merge to level 2 and then level 3")
	_assert(MergeBoard.is_max_tier(int(items.get(Vector2i(3, 0), -1))), "Level 3 must be the last bush level")
	_assert(int(SaveManager.get_bush_looks().get(Vector2i(1, 0), -1)) == 2 and int(SaveManager.get_bush_looks().get(Vector2i(3, 0), -1)) == 3, "A merged bush must keep the look of the one it was dropped on")
	# Moving a bush carries its look along.
	board._try_pick(board.cell_to_local(Vector2i(1, 0)) - Vector2(0, 6))
	board._drop(board.cell_to_local(Vector2i(6, 2)))
	_assert(int(SaveManager.get_merge_items().get(Vector2i(6, 2), -1)) == lush and int(SaveManager.get_bush_looks().get(Vector2i(6, 2), -1)) == 2, "A moved bush must keep its look")
	_assert(not SaveManager.get_bush_looks().has(Vector2i(1, 0)), "The tile a bush left must forget its look")
	# A bush dragged in from the stash lands with the look it was dragged with.
	board.begin_stash_drag(bush, Vector2.ZERO)
	board._ext_drag.set_meta("look", 1)
	var dropped := board.drop_stash_drag(board.get_global_transform_with_canvas() * board.cell_to_local(Vector2i(2, 6)))
	_assert(dropped == Vector2i(2, 6) and int(board._items[dropped].get_meta("look")) == 1, "A bush from the stash must keep the look it was dragged with")
	scene._on_item_tapped(lush, Vector2.ZERO, Vector2i(6, 2))
	_assert(SaveManager.get_merge_items().has(Vector2i(6, 2)), "Tapping a bush must leave it where it is")
	scene.queue_free()
	SaveManager.set_merge_items(prev_items, true, prev_looks)
	await get_tree().process_frame


## Cats walk on four legs: the sheet has a walk cycle towards the viewer and one away, and a
## walking cat steps through the right one, mirrored when heading left.
func _test_cat_walk_frames() -> void:
	var sheet: Texture2D = MergeCustomers.SHEET
	_assert(sheet.get_width() == MergeCustomers.COLUMNS * 24 and sheet.get_height() == MergeCustomers.VARIANTS * 20, "cats.png must hold 14 frames of 24x20 for each of the 5 cats")
	var mc := MergeCustomers.new()
	var s := Sprite2D.new()
	s.hframes = MergeCustomers.COLUMNS
	s.vframes = MergeCustomers.VARIANTS
	s.texture = sheet
	s.frame = 2 * MergeCustomers.COLUMNS + MergeCustomers.STAND
	mc._walk(s, Vector2(-40, -20), 0.05, 0.3)
	var col := s.frame % MergeCustomers.COLUMNS
	_assert(s.frame / MergeCustomers.COLUMNS == 2 and col >= MergeCustomers.WALK_BACK and col < MergeCustomers.WALK_BACK + 4 and s.flip_h, "Walking up-left must use the walk-away frames, mirrored")
	mc._walk(s, s.position + Vector2(40, 20), 0.05, 0.3)
	col = s.frame % MergeCustomers.COLUMNS
	_assert(col >= MergeCustomers.WALK_FRONT and col < MergeCustomers.WALK_FRONT + 4 and not s.flip_h, "Walking down-right must use the walk-towards frames")
	var frames := {}
	for i in range(8):
		mc._walk(s, s.position + Vector2(40, 20), 0.01, float(i) / MergeCustomers.WALK_FPS)
		frames[s.frame] = true
	_assert(frames.size() == 4, "The walk must cycle through 4 steps")
	s.free()
	mc.free()


## Every seated cat sits down, sips a cup that empties, and gets up again, at every stand.
func _test_cat_sitting() -> void:
	var sheet: Texture2D = MergeCustomers.ACTIONS
	_assert(sheet.get_width() == MergeCustomers.COLUMNS * 24 and sheet.get_height() == MergeCustomers.VARIANTS * 20, "cat_actions.png must hold 14 frames of 24x20 for each of the 5 cats")
	_assert(MergeCustomers.PROPS.get_width() == MergeCustomers.PROP_COLUMNS * 24 and MergeCustomers.PROPS.get_height() == 20, "cat_props.png must hold 24x20 frames")
	for idle in range(MergeCustomers.IDLE_POSES.size()):
		for groom in [false, true]:
			var seen := {}
			var cup := 0
			for i in range(int(MergeCustomers.DRINK_TIME * 60.0)):
				var t := float(i) / 60.0
				var pose := MergeCustomers.seated_pose(t, idle, groom)
				seen[pose[0]] = true
				_assert(int(pose[0]) >= 0 and int(pose[0]) < MergeCustomers.COLUMNS and int(pose[1]) < MergeCustomers.CUP_FRAMES, "Seated poses must be on the sheets")
				if int(pose[1]) >= 0:
					_assert(int(pose[1]) >= cup, "The cup must only get emptier")
					cup = int(pose[1])
			_assert(cup == MergeCustomers.CUP_FRAMES - 1, "The cup must end up nearly empty")
			_assert(seen.has(MergeCustomers.CROUCH) and seen.has(MergeCustomers.SIP) and seen.has(MergeCustomers.TAIL_UP), "A seated cat sits down, sips and swishes its tail")
			_assert(seen.has(MergeCustomers.LICK_2) == groom, "Only some cats lick a paw before leaving")
	# Grill Stall and Fruit Shop cats eat their own food, a bite at a time.
	_assert(MergeCustomers.MEALS.get_size() == sheet.get_size(), "cat_meals.png must have the same layout as cat_actions.png")
	_assert(MergeCustomers.FRUIT == MergeCustomers.SKEWER + MergeCustomers.SKEWER_KINDS * MergeCustomers.SKEWER_FRAMES, "cat_props.png's columns must add up")
	for grill in [true, false]:
		var frames: int = MergeCustomers.SKEWER_FRAMES if grill else MergeCustomers.FRUIT_FRAMES
		for idle in range(MergeCustomers.IDLE_POSES.size()):
			var seen := {}
			var bites := 0
			for i in range(int(MergeCustomers.DRINK_TIME * 60.0)):
				var t := float(i) / 60.0
				var pose: Array = MergeCustomers.grill_pose(t, idle, true) if grill else MergeCustomers.fruit_pose(t, idle, true)
				_assert(int(pose[1]) >= 0 and int(pose[1]) < MergeCustomers.COLUMNS and int(pose[2]) < frames, "Eating poses must be on the sheets")
				if pose[0] == MergeCustomers.MEALS:
					seen[pose[1]] = true
				if int(pose[2]) >= 0:
					_assert(int(pose[2]) >= bites, "Food must only get smaller")
					bites = int(pose[2])
			_assert(bites == frames - 1, "The food must get eaten up")
			_assert(seen.has(MergeCustomers.BITE) and seen.has(MergeCustomers.CHEW_1), "Cats must bite and chew their food")
			_assert(seen.has(MergeCustomers.SNIFF_1) != grill and seen.has(MergeCustomers.REACH_1) != grill, "Only Fruit Shop cats sniff and pick a fruit")


## Stops on the way home: every kind of item has its own poses, all of them on the sheets.
func _test_cat_stops() -> void:
	_assert(MergeCustomers.PLAY.get_size() == MergeCustomers.ACTIONS.get_size(), "cat_play.png must have the same layout as cat_actions.png")
	_assert(MergeCustomers.CAN == MergeCustomers.FRUIT + MergeCustomers.FRUIT_KINDS * MergeCustomers.FRUIT_FRAMES and MergeCustomers.SPLASH + 2 == MergeCustomers.PROP_COLUMNS, "cat_props.png's columns must add up")
	var must_show := {
		MergeBoard.BENCH: [MergeCustomers.PLAY, MergeCustomers.SLEEP_2],
		MergeBoard.CHERRY: [MergeCustomers.PLAY, MergeCustomers.SLEEP_2],
		MergeBoard.FOUNTAIN: [MergeCustomers.PLAY, MergeCustomers.LAP_2],
		MergeBoard.POND: [MergeCustomers.PLAY, MergeCustomers.BAT_2],
		MergeBoard.FLOWERBED: [MergeCustomers.PLAY, MergeCustomers.LEAP],
		MergeBoard.VENDING: [MergeCustomers.MEALS, MergeCustomers.BITE],
		MergeBoard.VENDING + 1: [MergeCustomers.MEALS, MergeCustomers.BITE],
		MergeBoard.VENDING + 2: [MergeCustomers.MEALS, MergeCustomers.BITE],
	}
	_assert(must_show.size() + MergeCustomers.FUN_ITEMS.size() == MergeCustomers.REST_SPOTS.size() - 2, "Every stop must be tested (the Boat Shop and the Lifebuoy Ring Center have tests of their own)")
	for id in must_show.keys():  # _test_cat_fun_poses covers the others.
		for idle in range(6):
			for length in [MergeCustomers.REST_TIME * 0.8, MergeCustomers.REST_TIME * 1.3]:
				var shown := false
				for i in range(int(float(length) * 60.0)):
					var pose := MergeCustomers.rest_pose(id, float(i) / 60.0, length, idle)
					_assert(int(pose[1]) >= 0 and int(pose[1]) < MergeCustomers.COLUMNS and int(pose[2]) < MergeCustomers.PROP_COLUMNS, "Stop poses must be on the sheets")
					shown = shown or [pose[0], pose[1]] == must_show[id]
				_assert(shown, "A cat must do its thing at item %d" % id)


## The cat furniture: what its cats do is on the sheets, and they get up there and back.
func _test_cat_fun_poses() -> void:
	_assert(MergeCustomers.FUN.get_size() == MergeCustomers.ACTIONS.get_size(), "cat_fun.png must have the same layout as cat_actions.png")
	_assert(MergeCustomers.FUN_PROPS.get_size() == Vector2(MergeCustomers.FUN_PROP_COLUMNS * 24, 20), "cat_fun_props.png must hold 24x20 frames")
	for id in MergeCustomers.FUN_ITEMS:
		var item_frames := int(MergeBoard.ITEM_FRAMES.get(id, 1))
		var prop_frames: int = {MergeBoard.CAMPFIRE: MergeCustomers.FUN_PROP_COLUMNS, MergeBoard.PICNIC: MergeCustomers.FRUIT_FRAMES}.get(id, MergeCustomers.PROP_COLUMNS)
		var spots: Array = MergeCustomers.REST_SPOTS[id]
		for spot in range(spots.size()):
			for idle in range(6):
				for length in [MergeCustomers.REST_TIME * 0.8 - 1.0, MergeCustomers.REST_TIME * 1.3]:
					var ok := true
					var shown := {}
					for i in range(int(float(length) * 60.0)):
						var t := float(i) / 60.0
						var pose := MergeCustomers.fun_pose(id, spot, t, float(length) - t, idle)
						ok = ok and pose.size() == 6 and int(pose[1]) >= 0 and int(pose[1]) < MergeCustomers.COLUMNS and int(pose[2]) < prop_frames and int(pose[5]) < item_frames
						shown[[pose[0], pose[1]]] = true
					_assert(ok, "Poses at item %d must be on the sheets" % id)
					_assert(shown.size() >= 2, "A cat must move at item %d" % id)
			if float(spots[spot][2]) > 0.0:
				var climb := MergeCustomers.climb_time(id)
				var start: Vector2 = MergeCustomers.climb_pose(id, spots[spot], 0.0)[2]
				var top: Vector2 = MergeCustomers.climb_pose(id, spots[spot], climb - 0.001)[2]
				var seat := MergeCustomers._iso(spots[spot][0], spots[spot][1], spots[spot][2]) + Vector2(0.0, 2.0)
				_assert(start.distance_to(MergeCustomers._iso(spots[spot][3], spots[spot][4])) <= 1.0 and top.distance_to(seat) <= 1.5, "A cat must climb from the ground to its spot at item %d" % id)
	_assert((MergeCustomers.REST_SPOTS[MergeBoard.CAMPFIRE] as Array).size() == 4 and (MergeCustomers.REST_SPOTS[MergeBoard.PICNIC] as Array).size() == 2, "Four cats fit round a campfire, two on a picnic blanket")
	_assert(MergeCustomers.swing_offset(0.0)[0] == 0 and (MergeCustomers.swing_offset(0.0)[1] as Vector2).is_zero_approx(), "The swing must start at rest")


## Cat Tree, Lucky Cat, Speaker, Signpost and Tip Jar help the shops near them, tips are kept in
## the save and move with their jar, and cats leave the furniture as they found it.
func _test_cat_furniture() -> void:
	var prev_items := SaveManager.get_merge_items()
	var prev_looks := SaveManager.get_bush_looks()
	var prev_cash := SaveManager.get_cash()
	for id in range(MergeBoard.CAT_TREE, MergeBoard.FAIRY_LIGHTS + 1):
		_assert(int(Economy.ITEM_PRICES.get(id, 0)) > 0, "Item %d must have a price" % id)
		_assert(Economy.STORE_ITEMS.has(id), "Item %d must be in the Store" % id)
		_assert(Loc.t(MergeBoard.item_name_key(id)) != MergeBoard.item_name_key(id), "Item %d must have a name" % id)
		for frame in range(int(MergeBoard.ITEM_FRAMES.get(id, 1))):
			_assert(MergeBoard.item_texture(id, 0, frame) != null, "Item %d must have all its frames" % id)
	var shop := Vector2i(0, 0)
	var far := Vector2i(5, 5)
	var jar := Vector2i(2, 2)
	var signpost := Vector2i(0, 2)
	var items := {
		shop: MergeBoard.JUICE_STAND, far: MergeBoard.JUICE_STAND, jar: MergeBoard.TIP_JAR,
		Vector2i(2, 0): MergeBoard.CAT_TREE, Vector2i(2, 1): MergeBoard.LUCKY_CAT, Vector2i(1, 2): MergeBoard.SPEAKER, signpost: MergeBoard.SIGNPOST,
		Vector2i(0, 7): MergeBoard.SWING, Vector2i(7, 0): MergeBoard.BUSH,
	}
	SaveManager.set_merge_items(items, false, {}, {})
	var scene: Node = (ResourceLoader.load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	add_child(scene)
	await get_tree().create_timer(0.2).timeout
	var board: MergeBoard = scene._board
	var cats := board.get_customers()
	cats.set_process(false)
	_assert(is_equal_approx(board.cat_tree_bonus(shop), Economy.CAT_TREE_CUSTOMER_BONUS), "A Cat Tree must draw customers to the shop next to it")
	_assert(is_equal_approx(board.double_pay_chance(shop), Economy.LUCKY_CAT_CHANCE), "A Lucky Cat must give a chance of double pay")
	_assert(is_equal_approx(board.serve_speed(shop), 1.0 + Economy.SPEAKER_SPEED_BONUS), "A Speaker must speed up serving")
	_assert(is_equal_approx(board.serve_speed(far), 1.0) and is_zero_approx(board.double_pay_chance(far)) and is_equal_approx(board.customer_weight(far), 1.0), "Shops out of reach get nothing")
	_assert(is_equal_approx(board.walk_speed_at(board.cell_to_local(signpost)), Economy.SIGNPOST_SPEED) and is_equal_approx(board.walk_speed_at(board.cell_to_local(Vector2i(7, 7))), 1.0), "Cats must walk faster only near a Signpost")

	# Tips.
	_assert(board.add_tips(far, 3) == MergeBoard.NO_CELL, "A shop out of reach leaves no tips")
	_assert(board.add_tips(shop, 3) == jar and board.tips_in(jar) == 3 and int(SaveManager.get_tip_jars().get(jar, 0)) == 3, "Tips must go in the jar and in the save")
	board.add_tips(shop, 1000)
	_assert(board.tips_in(jar) == Economy.TIP_JAR_CAPACITY and MergeBoard.tip_frame(board.tips_in(jar)) == 3, "A Tip Jar must stop when it's full")
	_assert(board.add_tips(shop, 1) == MergeBoard.NO_CELL, "Nothing fits in a full Tip Jar")
	var to := Vector2i(7, 3)
	board._try_pick(board.cell_to_local(jar) - Vector2(0, 6))
	board._drop(board.cell_to_local(to))
	_assert(int(SaveManager.get_merge_items().get(to, -1)) == MergeBoard.TIP_JAR and SaveManager.get_tip_jars() == {to: Economy.TIP_JAR_CAPACITY}, "A moved Tip Jar must take its coins along")
	var cash := SaveManager.get_cash()
	scene._on_item_tapped(MergeBoard.TIP_JAR, Vector2.ZERO, to)
	_assert(SaveManager.get_cash() == cash + Economy.TIP_JAR_CAPACITY and board.tips_in(to) == 0 and SaveManager.get_tip_jars().is_empty(), "Tapping a Tip Jar must pay out its coins once")
	scene._on_item_tapped(MergeBoard.TIP_JAR, Vector2.ZERO, to)
	_assert(SaveManager.get_cash() == cash + Economy.TIP_JAR_CAPACITY, "An empty Tip Jar must pay nothing")

	# A cat on the swing: it's in front of the seat, behind the near leg, and leaves it at rest.
	var swing: Sprite2D = board._items[Vector2i(0, 7)]
	var s := Sprite2D.new()
	s.hframes = MergeCustomers.COLUMNS
	s.vframes = MergeCustomers.VARIANTS
	board.get_items_layer().add_child(s)
	var c := {"sprite": s, "item": swing, "seat": 0, "variant": 1, "state": "to_rest", "t": 0.0, "home": Vector2.ZERO, "rest_item": swing, "rest_spot": 0, "rest_time": 9.0}
	cats._customers.append(c)
	cats._settle_rest(c, s)
	var front: Node = c.get("front")
	_assert(s.get_parent() == swing and front != null and front.get_index() > s.get_index(), "A cat must sit behind the near side of the swing")
	var moved := {}
	for i in range(80):
		cats._animate_rest(c, s, float(i) * 0.1)
		moved[int(swing.get_meta("frame", 0))] = true
	_assert(moved.size() == int(MergeBoard.ITEM_FRAMES[MergeBoard.SWING]), "The swing must swing all the way")
	cats._animate_rest(c, s, 3.0)
	cats._leave(c, Vector2.ZERO)
	_assert(int(swing.get_meta("frame", 0)) == 0 and s.get_parent() == board.get_items_layer() and not c.has("front"), "The swing must be left at rest")
	scene.queue_free()
	SaveManager.set_merge_items(prev_items, true, prev_looks, {})
	SaveManager.add_cash(prev_cash - SaveManager.get_cash())
	await get_tree().process_frame


## Decorating: stash items drag onto a chosen tile, decorations near a Juice Stand add garden
## beauty (more customers and cash), cats rest at benches and fountains, and the Store's
## Decoration tab is split into groups.
func _test_decorating_and_beauty() -> void:
	var prev_items := SaveManager.get_merge_items()
	var prev_stash := SaveManager.get_stash()
	var prev_cash := SaveManager.get_cash()
	for id in prev_stash:
		SaveManager.take_from_stash(id)
	var stand := Vector2i(2, 2)
	SaveManager.set_merge_items({stand: MergeBoard.JUICE_STAND + 2, Vector2i(6, 6): MergeBoard.BUSH}, true)
	var scene: Node = (ResourceLoader.load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	add_child(scene)
	await get_tree().create_timer(0.3).timeout
	var board: MergeBoard = scene._board
	_assert(board.beauty_of(stand) == 0 and is_equal_approx(board.juice_multiplier(stand), 1.0), "A bare stand has no garden beauty")

	# Drag a fountain from the stash onto a chosen spot.
	SaveManager.add_to_stash(MergeBoard.FOUNTAIN)
	await get_tree().process_frame
	var target := Vector2i(3, 0)
	var screen := board.get_global_transform_with_canvas() * board.footprint_center(target, MergeBoard.FOUNTAIN)
	board.begin_stash_drag(MergeBoard.FOUNTAIN, screen)
	_assert(board.stash_drag_fits(), "The fountain must fit on the empty tiles it's dragged over")
	_assert(scene.drop_stash_item(MergeBoard.FOUNTAIN, screen), "Dropping a stash item on free tiles must place it")
	var items := SaveManager.get_merge_items()
	_assert(int(items.get(target, -1)) == MergeBoard.FOUNTAIN and not SaveManager.get_stash().has(MergeBoard.FOUNTAIN), "The fountain must land exactly where it was dropped and leave the stash")
	SaveManager.add_to_stash(MergeBoard.BENCH)
	var on_stand := board.get_global_transform_with_canvas() * board.footprint_center(stand, MergeBoard.JUICE_STAND + 2)
	board.begin_stash_drag(MergeBoard.BENCH, on_stand)
	_assert(not board.stash_drag_fits(), "A taken tile must not accept the dragged item")
	_assert(not scene.drop_stash_item(MergeBoard.BENCH, on_stand) and SaveManager.get_stash().has(MergeBoard.BENCH), "Dropping on a taken tile keeps the item in the stash")
	_assert(scene.place_from_stash(MergeBoard.BENCH), "A tap still places a stash item on a free spot")
	await get_tree().process_frame

	# Garden beauty.
	var pts := board.beauty_of(stand)
	_assert(pts >= int(Economy.DECOR_BEAUTY[MergeBoard.FOUNTAIN]), "A fountain next to a stand must add its beauty")
	_assert(board.juice_multiplier(stand) > 1.0 and board.customer_weight(stand) > 1.0, "Beauty must raise a stand's pay and how many cats come")
	_assert(board.stands_beautified(target) == 1, "The fountain must report the stand it makes prettier")
	_assert(is_equal_approx(Economy.beauty_bonus(999), Economy.BEAUTY_STEP * Economy.BEAUTY_MAX_POINTS), "Beauty must be capped")

	# Cats rest at the fountain on the way home.
	var cust: MergeCustomers = board._customers
	_assert(cust.try_spawn(), "A cat must come to the stand")
	var c: Dictionary = cust._customers[cust._customers.size() - 1]
	c["state"] = "leave"
	cust._maybe_rest(c, 1.0)
	_assert(String(c["state"]) == "to_rest", "A cat heading home must be able to stop at a fountain or bench")
	for i in range(600):
		cust._update(c, 0.05)
		if String(c["state"]) == "rest":
			break
	_assert(String(c["state"]) == "rest", "The cat must reach its resting spot")
	_assert((c["sprite"] as Sprite2D).texture != MergeCustomers.SHEET, "A resting cat must be doing something")
	var rest_cash := SaveManager.get_cash()
	for i in range(400):
		cust._update(c, 0.05)
		if String(c["state"]) != "rest":
			break
	_assert(String(c["state"]) == "leave" and not c.has("prop") and (c["sprite"] as Sprite2D).texture == MergeCustomers.SHEET, "A cat must head home after its stop")
	_assert(SaveManager.get_cash() == rest_cash, "Stops on the way home must not pay")

	# Store groups.
	var deco_tab := Economy.store_tab_of(MergeBoard.FOUNTAIN)
	var groups: Array = Economy.STORE_TABS[deco_tab].get("groups", [])
	var in_groups: Array = []
	for g in groups:
		in_groups.append_array(g["items"])
	in_groups.sort()
	var all_deco: Array = (Economy.STORE_TABS[deco_tab]["items"] as Array).duplicate()
	all_deco.sort()
	_assert(groups.size() >= 3 and in_groups == all_deco, "The Decoration tab's groups must hold every decoration exactly once")
	var store := StoreModal.new()
	add_child(store)
	await get_tree().process_frame
	store.focus_item(MergeBoard.FOUNTAIN)
	await get_tree().process_frame
	_assert(store.get_tab() == deco_tab and (groups[store.get_group()]["items"] as Array).has(MergeBoard.FOUNTAIN), "Focusing an item must open its group")
	store.queue_free()

	scene.queue_free()
	for id in SaveManager.get_stash():
		SaveManager.take_from_stash(id)
	for id in prev_stash:
		SaveManager.add_to_stash(id)
	SaveManager.set_merge_items(prev_items, true)
	SaveManager.spend_cash(SaveManager.get_cash())
	SaveManager.add_cash(prev_cash)
	await get_tree().process_frame


## Potions: dragged onto a land plot they change its look (saved), nothing can stand on water, and
## cats walk round it.
func _test_land_potions() -> void:
	var prev_items := SaveManager.get_merge_items()
	var prev_looks := SaveManager.get_bush_looks()
	var prev_plots := SaveManager.get_merge_plots()
	var prev_lands := SaveManager.get_land_looks()
	var prev_stash := SaveManager.get_stash()
	for id in prev_stash:
		SaveManager.take_from_stash(id)
	for plot in prev_lands.keys():
		SaveManager.set_land_look(plot, MergeBoard.Land.SPRING)
	for id in range(MergeBoard.POTION, MergeBoard.POTION + 10):
		_assert(MergeBoard.is_potion(id) and Economy.STORE_ITEMS.has(id) and int(Economy.ITEM_PRICES.get(id, 0)) > 0, "Potion %d must be sold in the Store" % id)
		_assert(Loc.t(MergeBoard.item_name_key(id)) != MergeBoard.item_name_key(id), "Potion %d must have a name" % id)
		var look := MergeBoard.potion_land(id)
		_assert(look == MergeBoard.Land.SPRING or MergeBoard.LAND_SHEETS.has(look), "Look %d must have tiles" % look)
	_assert(not MergeBoard.is_potion(MergeBoard.FAIRY_LIGHTS) and MergeBoard.is_potion(MergeBoard.LAND_DECOR - 1) and not MergeBoard.is_potion(MergeBoard.LAND_DECOR), "Only the potions count as potions")

	# Three plots in a row; a shop on the first, the other two empty.
	var plots: Array[Vector2i] = [Vector2i.ZERO, Vector2i(1, 0), Vector2i(2, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1)]
	SaveManager.set_merge_plots(plots)
	var shop := Vector2i(6, 6)
	SaveManager.set_merge_items({shop: MergeBoard.JUICE_STAND}, true)
	var scene: Node = (ResourceLoader.load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	add_child(scene)
	await get_tree().create_timer(0.2).timeout
	var board: MergeBoard = scene._board
	var fall := MergeBoard.POTION + MergeBoard.Land.FALL
	var water := MergeBoard.POTION + MergeBoard.Land.WATER
	var at := func(cell: Vector2i) -> Vector2: return board.get_global_transform_with_canvas() * board.cell_to_local(cell)
	SaveManager.add_to_stash(fall, 2)
	SaveManager.add_to_stash(water, 2)
	_assert(not scene.place_from_stash(fall) and not MergeBoard.add_box_to_save(fall) and SaveManager.get_stash().count(fall) == 2, "Tapping a potion must not use it up or put it on the island")
	board.begin_stash_drag(fall, at.call(Vector2i(10, 2)))
	_assert(scene.drop_stash_item(fall, at.call(Vector2i(10, 2))), "A potion must pour onto a land")
	_assert(SaveManager.get_land_looks() == {Vector2i(1, 0): MergeBoard.Land.FALL} and SaveManager.get_stash().count(fall) == 1, "Pouring changes only that land and uses up one potion")
	board.begin_stash_drag(fall, at.call(Vector2i(15, 7)))
	_assert(not scene.drop_stash_item(fall, at.call(Vector2i(15, 7))) and SaveManager.get_stash().count(fall) == 1, "A land that already looks like that must refuse the potion")
	board.begin_stash_drag(fall, at.call(Vector2i(-6, 2)))
	_assert(not scene.drop_stash_item(fall, at.call(Vector2i(-6, 2))) and SaveManager.get_stash().count(fall) == 1, "A potion let go off the island must be kept")

	# Water: only on an empty land, and nothing goes on it afterwards.
	board.begin_stash_drag(water, at.call(Vector2i(2, 2)))
	_assert(not scene.drop_stash_item(water, at.call(Vector2i(2, 2))) and SaveManager.get_merge_items().has(shop), "A land with something on it must refuse to become water")
	board.begin_stash_drag(water, at.call(Vector2i(10, 2)))
	_assert(scene.drop_stash_item(water, at.call(Vector2i(10, 2))) and board.is_water(Vector2i(8, 0)) and not board.is_water(Vector2i(7, 0)), "An empty land must become water")
	_assert(not board._fits(Vector2i(10, 2), MergeBoard.PINE, []) and not board._fits(Vector2i(7, 2), MergeBoard.FOUNTAIN, []) and board._fits(Vector2i(7, 2), MergeBoard.PINE, []), "Nothing may stand on water, not even partly")
	_assert(not MergeBoard.saved_empty_cells().has(Vector2i(10, 2)) and not board.get_empty_cells().has(Vector2i(10, 2)), "Water tiles must not count as free")
	SaveManager.add_to_stash(MergeBoard.PINE)
	board.begin_stash_drag(MergeBoard.PINE, at.call(Vector2i(10, 2)))
	_assert(not scene.drop_stash_item(MergeBoard.PINE, at.call(Vector2i(10, 2))) and SaveManager.get_stash().has(MergeBoard.PINE), "An item dropped on water must stay in the stash")

	# Cats go round the water when they can, and through it when there's no other way.
	var dry := true
	for p in board.walk_route(board.cell_to_local(Vector2i(6, 1)), board.cell_to_local(Vector2i(17, 1))):
		dry = dry and not board.is_water(board.local_to_cell(p))
	_assert(dry, "Cats must walk round water")
	SaveManager.set_land_look(Vector2i(1, 1), MergeBoard.Land.WATER)
	_assert(board.walk_route(board.cell_to_local(Vector2i(6, 1)), board.cell_to_local(Vector2i(17, 1))).size() > 5, "Cats must still get across when water is the only way")

	# The looks survive a reload, and a spring potion brings the grass back.
	SaveManager._load()
	_assert(int(SaveManager.get_land_looks().get(Vector2i(1, 0), 0)) == MergeBoard.Land.WATER, "Land looks must be saved")
	var spring := MergeBoard.POTION + MergeBoard.Land.SPRING
	SaveManager.add_to_stash(spring)
	board.begin_stash_drag(spring, at.call(Vector2i(10, 2)))
	_assert(scene.drop_stash_item(spring, at.call(Vector2i(10, 2))) and not SaveManager.get_land_looks().has(Vector2i(1, 0)) and board._fits(Vector2i(10, 2), MergeBoard.PINE, []), "A spring potion must turn water back into grass")

	scene.queue_free()
	for id in SaveManager.get_stash():
		SaveManager.take_from_stash(id)
	for id in prev_stash:
		SaveManager.add_to_stash(id)
	for plot in SaveManager.get_land_looks().keys():
		SaveManager.set_land_look(plot, MergeBoard.Land.SPRING)
	for plot in prev_lands.keys():
		SaveManager.set_land_look(plot, prev_lands[plot])
	SaveManager.set_merge_plots(prev_plots)
	SaveManager.set_merge_items(prev_items, true, prev_looks, {})
	await get_tree().process_frame


## Every light has its settings and a picture of what shines, the size of the item's own.
func _test_night_lights() -> void:
	_assert(MergeNight.LIGHTS.keys() == MergeNight.GLOW_FILES.keys(), "Every light must have a picture of what shines")
	for id in MergeNight.LIGHTS.keys():
		var glow: Texture2D = load("res://assets/merge/night/%s.png" % MergeNight.GLOW_FILES[id])
		_assert(glow != null and glow.get_size() == MergeBoard.ITEM_TEXTURES[id].get_size(), "The night picture of item %d must be as big as the item's" % id)
	for id in range(MergeBoard.ITEM_TEXTURES.size()):
		if MergeBoard.is_shop(id):
			_assert(MergeNight.LIGHTS.has(id), "Shop %d must be lit at night" % id)


## The easter egg on an empty land of sand: a cat comes to dig up a ruby or to scoot about. One at a time,
## never on a land with something on it.
func _test_sand_cats() -> void:
	var prev_items := SaveManager.get_merge_items()
	var prev_looks := SaveManager.get_bush_looks()
	var prev_plots := SaveManager.get_merge_plots()
	var prev_lands := SaveManager.get_land_looks()
	var prev_wait := MergeSand.wait
	var prev_seen_wait := MergeSand.seen_wait
	var sands: Array[Vector2i] = [Vector2i(1, 0), Vector2i(0, 1)]
	for plot in sands:
		SaveManager.add_merge_plot(plot)
	for plot in SaveManager.get_merge_plots():
		SaveManager.set_land_look(plot, MergeBoard.Land.DESERT if sands.has(plot) else MergeBoard.Land.SPRING)
	var bush := {Vector2i(1, 1): MergeBoard.BUSH}
	SaveManager.set_merge_items(bush, true)
	MergeSand.wait = 1000000.0
	var scene: Node = (ResourceLoader.load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	add_child(scene)
	await get_tree().create_timer(0.2).timeout
	var board: MergeBoard = scene._board
	var cats := board.get_customers()
	var sand := cats.get_sand()
	cats.set_process(false)

	_assert(sand.empty_lands().size() == 2 and not sand.is_empty_sand(Vector2i.ZERO), "Only the sand lands with nothing on them are for cats")
	var blocked := bush.duplicate()
	blocked[Vector2i(7, 4)] = MergeBoard.GRILL  # Partly on the land next to it.
	blocked[Vector2i(3, 12)] = MergeBoard.RUBY
	SaveManager.set_merge_items(blocked, true)
	await get_tree().process_frame
	_assert(MergeBoard.item_size(MergeBoard.GRILL) < 2 or sand.empty_lands().is_empty(), "Something partly on a land, or a ruby, must keep cats away")
	_assert(not sand.is_empty_sand(Vector2i(0, 1)), "A ruby lying there must keep cats away")
	SaveManager.set_merge_items(bush, true)
	await get_tree().process_frame

	# Through the timer; a second cat waits until the first is gone.
	MergeSand.wait = 0.05
	cats.step(0.1)
	_assert(cats.count() == 1 and not sand.try_visit(), "One cat at a time may visit the sand")
	_assert(MergeSand.wait >= Economy.SAND_VISIT_EVERY[0], "The next visit must take a while")
	for c in cats._customers.duplicate():
		(c["sprite"] as Node).free()
	cats._customers.clear()

	# While an empty land of sand is on screen, cats come to scoot there far more often, and never dig.
	var clear_cats := func() -> void:
		for c in cats._customers:
			(c["sprite"] as Node).free()
		cats._customers.clear()
	var home := [board._view_center, board._base_scale, board._avail_size]
	for screen: Vector2 in [Vector2(720, 1280), Vector2(2048, 1280)]:  # A phone and a tablet on its side.
		for zoom: float in [1.0, MergeBoard.MAX_ZOOM]:
			var free := screen - Vector2(40.0, 500.0)
			board.set_view_base(screen * 0.5, minf(free.x / MergeBoard.get_plot_size().x, free.y / MergeBoard.get_plot_size().y), free)
			board._zoom = zoom
			for plot in sands:
				board._pan = Vector2.ZERO
				board._apply_view()
				board.pan_by(screen * 0.5 - (board.position + board.plot_local_center(plot) * board.scale))
				_assert(sand.seen_lands().has(plot), "A land of sand in the middle of the screen must count as seen")
				MergeSand.wait = 1000000.0
				MergeSand.seen_wait = 0.4
				cats._spawn_timer = 1000000.0
				cats.step(MergeSand.LOOK_EVERY)
				_assert(cats.count() == 1 and MergeSand.seen_wait >= Economy.SAND_SEEN_EVERY[0], "A cat must come to scoot where the player looks")
				if cats.count() == 1:
					var c: Dictionary = cats._customers[0]
					var from: Vector2 = c["target"]
					_assert(not bool(c["digs"]), "Watching the sand must not bring rubies")
					_assert(board.is_in_view(from) and board.is_in_view(from + MergeSand._scoot_way(c["left"])), "The whole scoot must be on screen")
				# A visit that comes due meanwhile waits for this cat, but no longer than that.
				MergeSand.wait = 0.1
				cats.step(0.2)
				_assert(cats.count() == 1 and MergeSand.wait == 0.0, "A visit must wait until the sand is free")
				clear_cats.call()
				cats.step(0.01)
				_assert(cats.count() == 1 and MergeSand.wait >= Economy.SAND_VISIT_EVERY[0], "The visit must follow once the sand is free")
				clear_cats.call()
	MergeSand.wait = 1000000.0
	MergeSand.seen_wait = 0.4
	board.position += Vector2(9000.0, 0.0)
	cats.step(MergeSand.LOOK_EVERY)
	_assert(cats.count() == 0 and MergeSand.seen_wait == 0.4, "Sand out of sight must bring no extra cats")
	board._zoom = 1.0
	board._pan = Vector2.ZERO
	board.set_view_base(home[0], home[1], home[2])
	board.set_simplify_mode(true)
	_assert(sand.seen_lands().is_empty(), "Nobody sees the cats in the simple view")
	board.set_simplify_mode(false)

	# Digging, with and without a bush to come from, in both directions.
	for round_no in range(12):
		var digs := round_no % 2 == 0
		var items: Dictionary = bush if round_no < 6 else {}
		SaveManager.set_merge_items(items, true)
		await get_tree().process_frame
		var plot := sands[round_no / 2 % 2]
		var c := sand.send_cat(plot, digs)
		var strayed := false
		for i in range(1500):
			MergeSand.wait = 1000000.0
			cats._spawn_timer = 1000000.0
			cats._update(c, 0.1) if cats._customers.has(c) else null
			if String(c["state"]) == "sand" and MergeBoard.plot_of(board.local_to_cell((c["sprite"] as Sprite2D).position)) != plot:
				strayed = true
			if cats._customers.is_empty():
				break
		_assert(cats._customers.is_empty(), "A cat must go home after its visit")
		_assert(not strayed, "A cat must stay on its land of sand")
		var rubies := SaveManager.get_merge_items().keys().filter(func(at: Vector2i) -> bool: return SaveManager.get_merge_items()[at] == MergeBoard.RUBY)
		_assert(rubies.size() == (1 if digs else 0), "Digging must leave one saved ruby, scooting none")
		if digs and rubies.size() == 1:
			_assert(MergeBoard.plot_of(rubies[0]) == plot, "The ruby must lie on the land where it was dug up")

	# A scoot only ever goes forward, all the way, and its times add up.
	var way := 0.0
	var total := MergeSand.PULLS.reduce(func(sum: Vector2, pull: Array) -> Vector2: return sum + Vector2(pull[0], pull[1]), Vector2.ZERO) as Vector2
	_assert(is_equal_approx(total.x, MergeSand.SCOOT_TIME) and is_equal_approx(total.y, 10.0), "The pulls of a scoot must add up")
	for i in range(int(MergeSand.SCOOT_LENGTH * 60.0)):
		var next := MergeSand.scoot_distance(float(i) / 60.0)
		_assert(next >= way - 0.0001 and next - way < 0.03, "A scooting cat must slide smoothly forward")
		way = next
	_assert(is_equal_approx(way, 1.0), "A scooting cat must get to the end")

	# Something put on the land sends the cat away before it finds anything.
	SaveManager.set_merge_items(bush, true)
	await get_tree().process_frame
	var guest := sand.send_cat(Vector2i(1, 0), true)
	for i in range(600):
		cats._update(guest, 0.1)
		if String(guest["state"]) == "sand" and float(guest["t"]) > 3.0:
			break
	_assert(String(guest["state"]) == "sand", "The cat must get to the sand")
	var built := bush.duplicate()
	built[Vector2i(12, 3)] = MergeBoard.PINE
	SaveManager.set_merge_items(built, true)
	await get_tree().process_frame
	cats._update(guest, 0.1)
	_assert(String(guest["state"]) == "leave" and board.rubies_on_island() == 0, "A cat must leave a land that isn't empty any more")

	# With enough rubies about nobody digs.
	var many := {}
	for i in range(Economy.RUBY_DROP_LIMIT):
		many[Vector2i(i, 0)] = MergeBoard.RUBY
	SaveManager.set_merge_items(many, true)
	await get_tree().process_frame
	for i in range(100):
		for c in cats._customers.duplicate():
			(c["sprite"] as Node).free()
		cats._customers.clear()
		_assert(sand.try_visit() and not cats._customers[0]["digs"], "No cat may dig while enough rubies lie around")

	scene.queue_free()
	await get_tree().process_frame
	MergeSand.wait = prev_wait
	MergeSand.seen_wait = prev_seen_wait
	SaveManager.set_merge_plots(prev_plots)
	for plot in prev_plots:
		SaveManager.set_land_look(plot, int(prev_lands.get(plot, MergeBoard.Land.SPRING)))
	SaveManager.set_merge_items(prev_items, true, prev_looks)


## The Day and Night Potions: one use each changes the sky for good (saved), and at night cats, shops
## and lamps stay brighter than the ground.
## Rubies: the daily ruby mission, those dropped by building merges and by full top-level shops, merging
## and collecting them, the Ruby Shop, and the Fire Hazard Potion it sells.
func _test_rubies() -> void:
	var ruby := MergeBoard.RUBY
	var fire := MergeBoard.FIRE_POTION
	var prev_items := SaveManager.get_merge_items()
	var prev_looks := SaveManager.get_bush_looks()
	var prev_plots := SaveManager.get_merge_plots()
	var prev_stash := SaveManager.get_stash()
	var prev_missions := SaveManager.get_daily_missions()
	var prev_rubies := SaveManager.get_rubies()
	var prev_cash := SaveManager.get_cash()
	for id in prev_stash:
		SaveManager.take_from_stash(id)
	SaveManager.spend_rubies(prev_rubies)
	_assert(not SaveManager.spend_rubies(1) and SaveManager.get_rubies() == 0, "Rubies that aren't there can't be spent")
	for id in [ruby, ruby + 1, ruby + 2, fire]:
		_assert(Loc.t(MergeBoard.item_name_key(id)) != MergeBoard.item_name_key(id), "Item %d must have a name" % id)
		_assert(not Economy.ITEM_PRICES.has(id), "Item %d must not be sold for cash" % id)
	for tier in range(2):
		_assert(Economy.ruby_pay(tier + 1) > 2 * Economy.ruby_pay(tier), "A merged ruby must pay more than the two that went into it")

	# The mission.
	for d in range(1, 29):
		var day := "2027-06-%02d" % d
		var list := DailyMissions.generate(day)
		var m := DailyMissions.generate_ruby(day, list)
		_assert(str(m) == str(DailyMissions.generate_ruby(day, list)) and int(m["rubies"]) == 3 and int(m["goal"]) > 1, "A day must have one ruby mission worth 3 rubies")
		var normal: Array = DailyMissions.SCORE_GOALS[m["mode"]] if m["type"] == DailyMissions.SCORE_MODE else DailyMissions.GOALS[m["type"]]
		_assert(int(m["goal"]) > int(normal.max()), "The ruby mission must be harder than the others (%s)" % str(m))
	var easy := {"type": DailyMissions.MERGE_ITEMS, "goal": 5, "mode": -1, "progress": 2, "reward": 40, "claimed": false}
	SaveManager.set_daily_missions({"day": DailyMissions.today(), "list": [easy, easy.duplicate(), easy.duplicate()]})
	_assert(DailyMissions.get_ruby_mission()["type"] != DailyMissions.MERGE_ITEMS and int(DailyMissions.get_missions()[0]["progress"]) == 2, "A day begun before there were rubies must get its ruby mission and keep its progress")
	var data := SaveManager.get_daily_missions()
	data["ruby"] = {"type": DailyMissions.PLAY_ANY, "goal": 2, "mode": -1, "progress": 0, "rubies": 3, "claimed": false}
	SaveManager.set_daily_missions(data)
	DailyMissions.take_completed()
	DailyMissions.record_run(GameMode.Mode.NORMAL, 10)
	_assert(DailyMissions.claim_ruby() == 0, "An unfinished ruby mission can't be claimed")
	DailyMissions.record_run(GameMode.Mode.NORMAL, 10)
	_assert(DailyMissions.claimable_count() == 1 and DailyMissions.take_completed().size() == 1, "Finishing the ruby mission must be announced")
	var modal := MissionsModal.new()
	add_child(modal)
	modal.open()
	modal._on_claim(-1, modal._done_button)
	_assert(SaveManager.get_rubies() == 3 and DailyMissions.claim_ruby() == 0, "The ruby mission must pay 3 rubies, once")
	modal.queue_free()

	# The Ruby Shop.
	SaveManager.add_rubies(4)
	var store := StoreModal.new(Economy.Shop.POTIONS)
	add_child(store)
	await get_tree().process_frame
	store.select_tab(Economy.store_tab_of(fire))
	_assert((store._row_of[fire]["panel"] as Control).visible and store._ruby_chip.visible and not store._cash_chip.visible, "The Ruby Shop must show its potion and the player's rubies")
	store._on_buy_pressed(fire)
	_assert(SaveManager.get_rubies() == 2 and SaveManager.get_cash() == prev_cash and SaveManager.get_stash() == [fire], "The Fire Hazard Potion must cost 5 rubies and no cash")
	store._on_buy_pressed(fire)
	_assert(SaveManager.get_rubies() == 2 and SaveManager.get_stash() == [fire], "It can't be bought without enough rubies")
	store.queue_free()
	SaveManager._load()
	_assert(SaveManager.get_rubies() == 2, "Rubies must be saved")

	# Buildings drop a ruby when they level up, nothing else does.
	var table := MergeBoard.JUICE_STAND
	SaveManager.add_merge_plot(Vector2i(1, 0))
	var there := {Vector2i(1, 1): table, Vector2i(2, 1): table, Vector2i(4, 4): 0, Vector2i(5, 4): 0, Vector2i(0, 6): MergeBoard.FOREST, Vector2i(6, 6): MergeBoard.FOREST, Vector2i(8, 0): MergeBoard.FOREST, Vector2i(12, 2): MergeBoard.PINE}
	SaveManager.set_merge_items(there, true)
	var scene: Node = (ResourceLoader.load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	add_child(scene)
	await get_tree().create_timer(0.2).timeout
	var board: MergeBoard = scene._board
	board._merge(board._items[Vector2i(4, 4)], Vector2i(4, 4), board._items[Vector2i(5, 4)], Vector2i(5, 4))
	_assert(board.rubies_on_island() == 0, "Merging boxes must not drop a ruby")
	board._merge(board._items[Vector2i(1, 1)], Vector2i(1, 1), board._items[Vector2i(2, 1)], Vector2i(2, 1))
	_assert(board.rubies_on_island() == 1 and SaveManager.get_merge_items().values().count(ruby) == 1 and SaveManager.get_rubies() == 2, "Merging a building must drop one ruby on the ground, and save it")
	var at := board.drop_ruby(Vector2i(2, 1))
	_assert(maxi(absi(at.x - 2), absi(at.y - 1)) <= 2, "A ruby must land near its building")
	var cells := SaveManager.get_merge_items().keys().filter(func(c: Vector2i) -> bool: return SaveManager.get_merge_items()[c] == ruby)
	board._merge(board._items[cells[0]], cells[0], board._items[cells[1]], cells[1])
	_assert(board.rubies_on_island() == 1 and int(board._items[cells[1]].get_meta("level")) == ruby + 1, "Two rubies must merge into the next level, without dropping another")
	board._tap_item(cells[1])
	_assert(SaveManager.get_rubies() == 2 + Economy.ruby_pay(1) and board.rubies_on_island() == 0, "Tapping a ruby must collect it")

	# A shop at its best: top level, every seat taken.
	var grill := Vector2i(2, 4)
	SaveManager.set_merge_items({grill: MergeBoard.GRILL, Vector2i(6, 1): MergeBoard.BUSH, Vector2i(5, 6): table}, true)
	await get_tree().process_frame
	var cats := board.get_customers()
	cats.set_process(false)
	for c in cats._customers.duplicate():
		(c["sprite"] as Node).free()
	cats._customers.clear()
	for seat in range(2):
		_assert(not cats.at_full_tilt(grill), "A shop with a free seat isn't as productive as it can be")
		cats.send_cat(board._items[grill], seat)["state"] = "drink"
	_assert(cats.at_full_tilt(grill), "A top-level shop with every seat taken is as productive as it can be")
	cats.send_cat(board._items[Vector2i(5, 6)], 0)["state"] = "drink"
	_assert(not cats.at_full_tilt(Vector2i(5, 6)), "A shop that can still level up isn't")
	for i in range(6000):
		board.maybe_drop_ruby(Vector2i(5, 6))
	_assert(board.rubies_on_island() == 0, "Only a shop at its best may drop rubies")
	for i in range(6000):
		board.maybe_drop_ruby(grill)
	_assert(board.rubies_on_island() == Economy.RUBY_DROP_LIMIT, "Drops must stop while enough rubies lie around")

	# Without a free tile the ruby isn't lost.
	var full := {grill: MergeBoard.GRILL}
	for c in MergeBoard.island_cells():
		if not MergeBoard.footprint(grill, MergeBoard.GRILL).has(c):
			full[c] = MergeBoard.PINE
	SaveManager.set_merge_items(full, true)
	await get_tree().process_frame
	var had := SaveManager.get_rubies()
	_assert(board.drop_ruby(grill) == MergeBoard.NO_CELL and SaveManager.get_rubies() == had + 1, "With no room a ruby must go into the wallet")

	# The Fire Hazard Potion.
	SaveManager.set_merge_items(there, true)
	await get_tree().process_frame
	var price := MergeBoard.forest_price()
	_assert(not scene.place_from_stash(fire) and not MergeBoard.add_box_to_save(fire) and SaveManager.get_stash() == [fire], "The Fire Hazard Potion must be dragged onto a land")
	_assert(board.burn_problem(Vector2i(5, 5)) != "" and board.burn_problem(Vector2i.ZERO) == "", "It only works on the player's land")
	var spot := board.plot_screen_center(Vector2i.ZERO)
	board.begin_stash_drag(fire, spot)
	_assert(scene.drop_stash_item(fire, spot), "The Fire Hazard Potion must work on a land with forests")
	var left := there.duplicate()
	left.erase(Vector2i(0, 6))
	left.erase(Vector2i(6, 6))
	_assert(SaveManager.get_merge_items() == left, "It must remove every forest of that land, and nothing else")
	_assert(SaveManager.get_stash().is_empty() and MergeBoard.forest_price() == price, "It must be used up, and not make other forests dearer")
	SaveManager.add_to_stash(fire)
	board.begin_stash_drag(fire, spot)
	_assert(not scene.drop_stash_item(fire, spot) and SaveManager.get_stash() == [fire], "On a land without forests it must be kept")
	await get_tree().create_timer(1.2).timeout
	scene.queue_free()

	SaveManager.take_from_stash(fire)
	for id in prev_stash:
		SaveManager.add_to_stash(id)
	SaveManager.spend_rubies(SaveManager.get_rubies())
	SaveManager.add_rubies(prev_rubies)
	SaveManager.spend_cash(SaveManager.get_cash())
	SaveManager.add_cash(prev_cash)
	SaveManager.set_daily_missions(prev_missions)
	SaveManager._merge_plots = prev_plots
	SaveManager.merge_land_changed.emit()
	SaveManager.set_merge_items(prev_items, true, prev_looks, {})
	DailyMissions.take_completed()
	await get_tree().process_frame


## Ruby levels 4 to 6: mines that dig up rubies until they are full, here and away, and that cats visit.
func _test_ruby_mines() -> void:
	var mine := MergeBoard.RUBY_MINE
	var items := SaveManager.get_merge_items()
	var had := SaveManager.get_rubies()
	var was_counting := AwayClock.enabled
	AwayClock.enabled = false
	_assert(MergeBoard.next_tier(MergeBoard.RUBY + 2) == mine and MergeBoard.is_max_tier(mine + 2), "Two Royal Rubies must merge into a mine, and there are six levels")
	for i in range(3):
		var id := mine + i
		_assert(MergeBoard.tier_of(id) == 3 + i and MergeBoard.item_size(id) == [2, 2, 3][i], "Mine %d must be level %d and have its size" % [i, 4 + i])
		_assert(RubyMine.per_round(id) == [1, 2, 5][i] and RubyMine.capacity(id) == [50, 65, 100][i], "Mine %d must dig and hold what it should" % i)
		_assert(MergeBoard.is_mine(id) and not MergeBoard.is_ruby(id) and MergeBoard.is_small_shop(id) and not Economy.STORE_ITEMS.has(id), "Mine %d must be a building, not sold" % i)
		_assert(MergeCustomers.seats_for(id).size() == i + 1 and MergeCustomers.pay_for(id) > 0.0, "Cats must have a place at mine %d" % i)
		_assert(MergeBoard.item_texture(id).get_width() == [64, 64, 96][i], "Mine %d must have a picture for its size" % i)
		var loop: Array = MergeBoard.ITEM_LOOPS[id][1]
		_assert(loop.min() == 0 and loop.max() == int(MergeBoard.ITEM_FRAMES[id]) - 1, "Mine %d must show every frame" % i)
		var glow: Texture2D = load("res://assets/merge/night/%s.png" % MergeNight.GLOW_FILES[id])
		_assert(glow.get_size() == (MergeBoard.ITEM_TEXTURES[id] as Texture2D).get_size(), "The night picture of mine %d must fit" % i)
		for lang: String in Loc.TABLES:
			for key: String in [MergeBoard.item_name_key(id), "mine.rate", "mine.holds", "mine.inside", "away.rubies"]:
				_assert((Loc.TABLES[lang].STRINGS as Dictionary).has(key), "%s is missing in %s" % [key, lang])

	# Two Royal Rubies become a cave. It digs, stops when it's full, and a tap empties it.
	var royal := MergeBoard.RUBY + 2
	SaveManager.set_merge_items({Vector2i(1, 1): royal, Vector2i(2, 1): royal}, true)
	var home: Control = (load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	get_tree().root.add_child(home)
	await get_tree().process_frame
	var board: MergeBoard = home._board
	board.set_process(false)
	var find := func(level: int) -> Array: return board._items.keys().filter(func(c: Vector2i) -> bool: return int(board._items[c].get_meta("level")) == level)
	board._merge(board._items[Vector2i(1, 1)], Vector2i(1, 1), board._items[Vector2i(2, 1)], Vector2i(2, 1))
	board._save_board()
	_assert(find.call(mine).size() == 1, "Two Royal Rubies must make a Ruby Mining Cave")
	var at: Vector2i = find.call(mine)[0]
	_assert(board.rubies_in(at) == 0 and board.work_mines(599.0) == 0 and board.work_mines(1.0) == 1, "A cave must dig up its first ruby in 10 minutes")
	_assert(int(SaveManager.get_mines()[at]) == 600, "What a mine holds must be saved")
	_assert(board._items[at].get_node_or_null("Ready") == null, "One ruby isn't worth a bubble yet")
	board.work_mines(1e6)
	_assert(board.rubies_in(at) == 50 and (board._items[at].get_node("Ready") as Sprite2D).visible, "A cave must stop at 50 rubies and show its bubble")
	var bubble := board._items[at].get_node("Ready") as Sprite2D
	_assert(board._pick_cell(board._items[at].position + bubble.position) == at, "Its bubble must be a place to tap")
	var purse := SaveManager.get_rubies()
	home._on_item_tapped(mine, Vector2.ZERO, at)
	_assert(SaveManager.get_rubies() == purse + 50 and board.rubies_in(at) == 0 and find.call(mine).size() == 1 and not bubble.visible, "A tap must collect the rubies and leave the cave")
	home._on_item_tapped(mine, Vector2.ZERO, at)
	_assert(SaveManager.get_rubies() == purse + 50, "An empty cave gives nothing")

	# Away: at full speed and past the limit of the shops. Paid once.
	SaveManager._forget_away_time()
	SaveManager.add_away_time(60.0, 5.0 * 3600.0 - 60.0)
	var info := MergeAway.settle(board)
	_assert(int(info["rubies"]) == 30 and board.rubies_in(at) == 30, "5 hours away must dig up 30 rubies (got %s)" % info["rubies"])
	_assert(MergeAway.settle(board).is_empty() and board.rubies_in(at) == 30, "Only once")
	SaveManager.save_waiting()
	SaveManager._load()
	_assert(int(SaveManager.get_mines().get(at, 0)) == 30 * 600, "A mine must keep its rubies when the game is closed")
	SaveManager._forget_away_time()

	# Merging: what is in both comes along; what there is no room for is paid. Undo gives nothing twice.
	SaveManager.set_merge_items({Vector2i(0, 0): mine, Vector2i(3, 0): mine}, true, {}, {}, {}, {Vector2i(0, 0): 20 * 600, Vector2i(3, 0): 10 * 600 + 300})
	await get_tree().process_frame
	_assert(board.rubies_in(Vector2i(0, 0)) == 20, "Saved rubies must be in the mine")
	purse = SaveManager.get_rubies()
	var drag := func(from: Vector2i, to: Vector2i) -> void:
		board._try_pick(board.footprint_center(from, int(board._items[from].get_meta("level"))))
		board._drop(board.footprint_center(to, int(board._items[to].get_meta("level"))))
	drag.call(Vector2i(0, 0), Vector2i(3, 0))
	_assert(find.call(mine + 1).size() == 1, "Two caves must make a Deep Ruby Mine")
	at = find.call(mine + 1)[0]
	_assert(board.rubies_in(at) == 30 and SaveManager.get_rubies() == purse, "Its rubies must come along (got %d)" % board.rubies_in(at))
	_assert(board.undo() and board.rubies_in(Vector2i(0, 0)) == 20 and board.rubies_in(Vector2i(3, 0)) == 10, "Undo must put them back where they were")
	drag.call(Vector2i(0, 0), Vector2i(3, 0))
	at = find.call(mine + 1)[0]
	_assert(board.take_rubies(at) == 30 and not board.can_undo(), "Once they are collected there is no undo")
	board.work_mines(600.0)
	_assert(board.rubies_in(at) == 2, "A Deep Ruby Mine must dig up 2 rubies in 10 minutes")
	SaveManager.set_merge_items({Vector2i(0, 0): mine + 1, Vector2i(3, 0): mine + 1}, true, {}, {}, {}, {Vector2i(0, 0): 65 * 600, Vector2i(3, 0): 65 * 600})
	await get_tree().process_frame
	purse = SaveManager.get_rubies()
	drag.call(Vector2i(0, 0), Vector2i(3, 0))
	_assert(find.call(mine + 2).size() == 1, "Two Deep Ruby Mines must make a Ruby Mining Facility")
	at = find.call(mine + 2)[0]
	_assert(board.rubies_in(at) == 100 and SaveManager.get_rubies() == purse + 30, "What doesn't fit must be paid (got %d and %d)" % [board.rubies_in(at), SaveManager.get_rubies() - purse])
	board.take_rubies(at)
	board.work_mines(600.0)
	_assert(board.rubies_in(at) == 5, "A Ruby Mining Facility must dig up 5 rubies in 10 minutes")

	# Into the cardboard box and back: its rubies are paid once. And to purgatory.
	purse = SaveManager.get_rubies()
	board.box_zone = func(_p: Vector2) -> bool: return true
	board._try_pick(board.footprint_center(at, mine + 2))
	board._drop(board.footprint_center(at, mine + 2))
	board.box_zone = Callable()
	_assert(SaveManager.get_rubies() == purse + 5 and SaveManager.get_mines().is_empty() and SaveManager.get_box().has(mine + 2), "Putting a mine away must pay its rubies")
	_assert(board.undo() and board.rubies_in(at) == 0 and find.call(mine + 2).size() == 1, "Taken back, it must be empty")
	board.work_mines(1200.0)
	board.purge_land(at)
	_assert(SaveManager.get_rubies() == purse + 16, "Purgatory must pay what is in a mine, and 1 for the building (got %d)" % (SaveManager.get_rubies() - purse))

	# Cats come, pay a little, and take a gem home.
	SaveManager.set_merge_items({Vector2i(1, 1): mine + 2, Vector2i(2, 6): MergeBoard.BUSH}, true)
	await get_tree().process_frame
	var cats := board.get_customers()
	for seat in range(3):
		cats.send_cat(board._items[Vector2i(1, 1)], seat)
	var cash := SaveManager.get_cash()
	var gems := false
	for i in range(900):
		cats.step(0.05)
		for c: Dictionary in cats._customers:
			gems = gems or (c["state"] == "drink" and (c["prop"] as Sprite2D).visible and (c["prop"] as Sprite2D).texture == RubyMine.PROPS)
	_assert(gems and SaveManager.get_cash() > cash, "Cats must come to a mine, get a gem and pay")
	home.queue_free()
	await get_tree().process_frame
	for id in SaveManager.get_box():
		if MergeBoard.is_mine(id):
			SaveManager._box.erase(id)
	SaveManager.spend_rubies(SaveManager.get_rubies())
	SaveManager.add_rubies(had)
	SaveManager.set_merge_items(items, true)
	AwayClock.enabled = was_counting


## The Ruby Shop's other potions: teleportation stashes a land (a festival keeps its progress), purgatory
## asks first, then destroys a land and leaves rubies.
func _test_land_spells() -> void:
	var teleport := MergeBoard.TELEPORT_POTION
	var purgatory := MergeBoard.PURGATORY_POTION
	var prev_items := SaveManager.get_merge_items()
	var prev_looks := SaveManager.get_bush_looks()
	var prev_plots := SaveManager.get_merge_plots()
	var prev_lands := SaveManager.get_land_looks()
	var prev_piers := SaveManager.get_piers()
	var prev_stash := SaveManager.get_stash()
	var prev_missions := SaveManager.get_daily_missions()
	var prev_rubies := SaveManager.get_rubies()
	var prev_cash := SaveManager.get_cash()
	for id in prev_stash:
		SaveManager.take_from_stash(id)
	SaveManager.spend_rubies(prev_rubies)
	for id in [teleport, purgatory]:
		_assert(Loc.t(MergeBoard.item_name_key(id)) != MergeBoard.item_name_key(id) and Economy.costs_rubies(id) and Economy.store_tab_of(id) == Economy.store_tab_of(MergeBoard.FIRE_POTION), "Potion %d must be sold in the Ruby Shop" % id)
		_assert(MergeBoard.is_land_spell(id) and not MergeBoard.add_box_to_save(id), "Potion %d can't stand on the island" % id)
	# Destroying a building must never leave more than merging it would have given, and cost cash anyway.
	for id in Economy.STORE_ITEMS:
		var left := Economy.purgatory_rubies(id)
		_assert(left == 0 or Economy.item_price(id) >= 80 * left, "Item %d must not be a cheap way to rubies" % id)

	SaveManager.add_merge_plot(Vector2i(1, 0))
	SaveManager.add_merge_plot(Vector2i(0, 1))
	SaveManager.add_merge_plot(Vector2i(1, 1))
	var table := MergeBoard.JUICE_STAND
	var home := Vector2i.ZERO
	var shared := Vector2i(7, 2)  # A 2x2 Grill Stall, half of it on the next land.
	var there := {
		Vector2i(0, 0): MergeBoard.FOREST, Vector2i(2, 0): table, Vector2i(3, 0): table, Vector2i(4, 0): MergeBoard.PINE,
		Vector2i(5, 0): MergeBoard.TIP_JAR, shared: MergeBoard.GRILL, Vector2i(2, 5): MergeBoard.RUBY + 1, Vector2i(5, 5): MergeBoard.BUSH,
		Vector2i(12, 4): MergeBoard.PINE, Vector2i(12, 6): MergeBoard.FOREST,
	}
	SaveManager.set_merge_items(there, true)
	SaveManager.set_tip_jar(Vector2i(5, 0), 7)
	var scene: Node = (ResourceLoader.load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	add_child(scene)
	await get_tree().create_timer(0.3).timeout
	var board: MergeBoard = scene._board
	var cats := board.get_customers()
	cats.send_cat(board._items[shared], 0)["state"] = "drink"
	cats.send_cat(board._items[Vector2i(2, 0)], 0)

	# Teleportation.
	SaveManager.add_to_stash(teleport, 2)
	_assert(not scene.place_from_stash(teleport) and SaveManager.get_stash().size() == 2, "The Teleportation Potion must be dragged onto a land")
	var spot := board.plot_screen_center(home)
	var cash := SaveManager.get_cash()
	board.begin_stash_drag(teleport, spot)
	_assert(scene.drop_stash_item(teleport, spot), "The Teleportation Potion must work on a land with things on it")
	_assert(SaveManager.get_merge_items() == {Vector2i(0, 0): MergeBoard.FOREST, Vector2i(12, 4): MergeBoard.PINE, Vector2i(12, 6): MergeBoard.FOREST}, "It must take all but forests, also what stands half on the next land, and nothing else")
	var stash := SaveManager.get_box()
	stash.sort()
	var want := [table, table, MergeBoard.PINE, MergeBoard.TIP_JAR, MergeBoard.GRILL, MergeBoard.RUBY + 1, MergeBoard.BUSH]
	want.sort()
	_assert(stash == want, "Everything it takes must be in the cardboard box (%s)" % str(stash))
	_assert(SaveManager.get_cash() >= cash + 7, "The coins in a Tip Jar must be paid out")
	await get_tree().create_timer(0.3).timeout
	_assert(board._items.size() == 3, "The island must show what is left")
	board.begin_stash_drag(teleport, spot)
	_assert(not scene.drop_stash_item(teleport, spot) and SaveManager.get_stash() == [teleport], "On a land with only forests it must be kept")
	SaveManager._box.clear()
	for id in SaveManager.get_stash():
		SaveManager.take_from_stash(id)

	# A festival keeps how far it is, also over a restart, and a finished one opens without hiring.
	var site := Vector2i(4, 0)
	SaveManager.set_merge_items({site: MergeBoard.FESTIVAL, Vector2i(1, 1): MergeBoard.BUSH}, true, null, null, {site: {"phase": 1, "work": 1234.0, "hired": 3}})
	await get_tree().create_timer(0.3).timeout
	for on_land in [Vector2i(1, 0), home]:
		SaveManager.add_to_stash(teleport)
		spot = board.plot_screen_center(on_land)
		board.begin_stash_drag(teleport, spot)
		_assert(scene.drop_stash_item(teleport, spot) and SaveManager.get_box().has(MergeBoard.FESTIVAL), "A festival must be teleported from either land it stands on")
		SaveManager.box_to_stash(MergeBoard.FESTIVAL)
		SaveManager._load()
		await get_tree().process_frame
		var at := board.get_global_transform_with_canvas() * board.footprint_center(site, MergeBoard.FESTIVAL)
		board.begin_stash_drag(MergeBoard.FESTIVAL, at)
		_assert(scene.drop_stash_item(MergeBoard.FESTIVAL, at), "A stashed festival must go back on the island")
		var state: Dictionary = SaveManager.get_grand().get(site, {})
		_assert(int(state.get("phase", -1)) == 1 and float(state.get("work", 0.0)) >= 1234.0 and int(board.grand_info(site)["phase"]) == 1, "A festival must keep its progress in the stash (%s)" % str(state))
		_assert(scene._grand_modal.is_open(), "An unfinished festival must ask for cats again")
		scene._grand_modal.close()
		await get_tree().create_timer(0.2).timeout
	SaveManager.set_merge_items({site: MergeBoard.FESTIVAL}, true, null, null, {})
	await get_tree().process_frame
	board.finish_grand_buildings()
	SaveManager.set_merge_items({site: MergeBoard.FESTIVAL}, false, null, null, {site: {"phase": 2, "work": 0.0, "hired": 0}})
	board.teleport_land(site)
	SaveManager.box_to_stash(MergeBoard.FESTIVAL)
	_assert(scene.place_from_stash(MergeBoard.FESTIVAL) and MergeGrand.any_open() and not scene._grand_modal.is_open(), "A finished festival must come back finished")

	# Purgatory asks first.
	SaveManager.set_land_look(home, MergeBoard.Land.FALL)
	SaveManager.set_merge_items(there, true)
	await get_tree().process_frame
	SaveManager.spend_rubies(SaveManager.get_rubies())
	SaveManager.add_to_stash(purgatory, 2)
	spot = board.plot_screen_center(home)
	board.begin_stash_drag(purgatory, spot)
	_assert(not scene.drop_stash_item(purgatory, spot) and scene._purgatory_modal.is_open(), "The Purgatory Potion must ask first")
	_assert(MergeBoard.land_contents(home) == {"buildings": 3, "forests": 1, "others": 4, "rubies": 3, "grand": -1, "shared": true}, "It must say what's on the land")
	scene._purgatory_modal._cancel_button.pressed.emit()
	_assert(SaveManager.get_merge_items() == there and SaveManager.get_stash().count(purgatory) == 2 and board._doomed_plot == MergeBoard.NO_CELL, "Saying no must change nothing")
	board.begin_stash_drag(purgatory, spot)
	scene.drop_stash_item(purgatory, spot)
	scene._purgatory_modal._confirm_button.pressed.emit()
	var after := SaveManager.get_merge_items()
	var on_land := MergeBoard.saved_items_on(home)
	_assert(on_land.size() == 3 and on_land.all(func(c: Vector2i) -> bool: return after[c] == MergeBoard.RUBY), "Only a ruby for each building may be left on the land")
	_assert(after.size() == 5 and SaveManager.get_stash().count(purgatory) == 1, "The other lands must be left alone, and the potion used up")
	_assert(SaveManager.get_rubies() == Economy.ruby_pay(1) and int(SaveManager.get_land_looks()[home]) == MergeBoard.Land.FALL, "A ruby that lay there is collected, and the land keeps its look")
	_assert(board._items.size() == 5, "The island must show the rubies")
	scene._purgatory_modal._confirm_button.pressed.emit()
	_assert(SaveManager.get_stash().count(purgatory) == 1, "A second tap on the button must do nothing")
	await get_tree().create_timer(2.6).timeout
	for c in on_land:
		var ruby: Sprite2D = board._items[c]
		_assert(ruby.visible and ruby.offset == -MergeBoard.item_anchor(ruby.texture), "The rubies must come to rest on their tiles")
	_assert(board.find_children("*", "MergeSpell", true, false).is_empty(), "The effect must clean up after itself")
	var bare := Vector2i(1, 1)
	_assert(board.spell_problem(purgatory, bare) != "" and board.spell_problem(purgatory, Vector2i(5, 5)) != "", "It must refuse an empty land, or none at all")

	# On water: piers go too, and rubies that can't lie anywhere go into the wallet.
	SaveManager.set_land_look(bare, MergeBoard.Land.WATER)
	SaveManager.set_piers({Vector2i(9, 9): 1, Vector2i(10, 9): 1})
	var with_pier := SaveManager.get_merge_items()
	with_pier[Vector2i(9, 9)] = table
	SaveManager.set_merge_items(with_pier, true)
	var had := SaveManager.get_rubies()
	SaveManager.spend_cash(SaveManager.get_cash())
	board.purge_land(Vector2i(9, 9))
	_assert(SaveManager.get_piers().is_empty() and MergeBoard.saved_items_on(bare).is_empty() and SaveManager.get_rubies() == had + 1, "On water the rubies must go into the wallet")

	# Nobody is left without a way to earn.
	SaveManager.set_merge_items({Vector2i(2, 0): table}, true)
	await get_tree().process_frame
	SaveManager.spend_cash(SaveManager.get_cash())
	_assert(SaveManager.get_box() == [MergeBoard.BUSH], "The bush teleported along with the festival must be in the box")
	SaveManager._box.clear()
	board.begin_stash_drag(purgatory, spot)
	scene.drop_stash_item(purgatory, spot)
	scene._purgatory_modal._confirm_button.pressed.emit()
	_assert(SaveManager.get_stash() == [table], "Losing the last building without cash must give a Juice Table (%s)" % str(SaveManager.get_stash()))

	# A stash with more kinds than fit has pages.
	for id in range(MergeBoard.LAND_DECOR, MergeBoard.LAND_DECOR + 20):
		SaveManager.add_to_stash(id)
	await get_tree().process_frame
	var seen := {}
	for page in range(2):
		for id in scene._stash_buttons:
			seen[id] = true
		(scene._stash_row.get_child(-1) as Button).pressed.emit()
	_assert(seen.size() == 21, "Every kind in the stash must be on one of its pages (%d)" % seen.size())
	scene.queue_free()

	for id in SaveManager.get_stash():
		SaveManager.take_from_stash(id)
	for id in prev_stash:
		SaveManager.add_to_stash(id)
	SaveManager._stashed_grand.clear()
	SaveManager._boxed_grand.clear()
	SaveManager.set_daily_missions(prev_missions)
	SaveManager.spend_rubies(SaveManager.get_rubies())
	SaveManager.add_rubies(prev_rubies)
	SaveManager.spend_cash(SaveManager.get_cash())
	SaveManager.add_cash(prev_cash)
	SaveManager._merge_plots = prev_plots
	SaveManager._land_looks = prev_lands
	SaveManager.set_piers(prev_piers, false)
	SaveManager.set_merge_items(prev_items, true, prev_looks)
	await get_tree().process_frame


func _test_sky_potions() -> void:
	var day := MergeBoard.DAY_POTION
	var dark := MergeBoard.NIGHT_POTION
	var prev_items := SaveManager.get_merge_items()
	var prev_looks := SaveManager.get_bush_looks()
	var prev_stash := SaveManager.get_stash()
	var prev_night := SaveManager.is_night()
	for id in prev_stash:
		SaveManager.take_from_stash(id)
	SaveManager.set_night(false)
	for id in [day, dark]:
		_assert(MergeBoard.is_sky_potion(id) and not MergeBoard.is_potion(id) and Economy.STORE_ITEMS.has(id) and Economy.item_price(id) > 0, "Sky potion %d must be sold in the Store" % id)
		for key in [MergeBoard.item_name_key(id), "store.desc_%d" % id]:
			_assert(Loc.t(key) != key, "%s must be translated" % key)
	var lamp := Vector2i(1, 1)
	var pine := Vector2i(6, 6)
	SaveManager.set_merge_items({lamp: MergeBoard.LANTERN, pine: MergeBoard.PINE}, true)
	var scene: Node = (ResourceLoader.load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	add_child(scene)
	await get_tree().create_timer(0.2).timeout
	var board: MergeBoard = scene._board
	_assert(board.night == 0.0 and board.modulate == Color.WHITE, "A new island must start by day")
	SaveManager.add_to_stash(day)
	SaveManager.add_to_stash(dark, 2)
	_assert(not scene.place_from_stash(day) and SaveManager.get_stash().has(day), "A Day Potion must be kept if it's day already")
	_assert(not MergeBoard.add_box_to_save(dark), "A sky potion must never stand on the island")
	_assert(scene.place_from_stash(dark) and SaveManager.is_night() and SaveManager.get_stash().count(dark) == 1, "Tapping a Night Potion must use one up and make it night")
	_assert(not scene.place_from_stash(dark) and SaveManager.get_stash().count(dark) == 1, "A Night Potion must be kept if it's night already")
	await get_tree().create_timer(scene.SKY_FADE + 0.3).timeout
	_assert(board.night == 1.0 and scene._sky.night == 1.0 and board.modulate.r < 0.7, "The sky and the island must get dark")
	var night: MergeNight = board._night
	_assert(night.visible and night.cell_light.has(lamp) and not night.cell_light.has(pine), "A lamp must light up the ground round it")
	_assert(board._items[lamp].material != board._items[pine].material and board._items[pine].material != null, "A lamp must shine by itself, a tree only be lit")
	# A wall stops the light: the tile behind it is darker than one as far away on the open side.
	SaveManager.set_merge_items({lamp: MergeBoard.LANTERN, lamp + Vector2i(1, 0): MergeBoard.HEDGE, pine: MergeBoard.PINE}, true)
	night.refresh()
	_assert((night.cell_light[lamp + Vector2i(2, 0)] as Color).r < (night.cell_light[lamp + Vector2i(0, 2)] as Color).r * 0.5, "A hedge must throw a shadow")
	board.set_simplify_mode(true)
	_assert(board.modulate == Color.WHITE and not night.visible and board._items[lamp].material == null, "Simplify Mode must keep its colours at night")
	board.set_simplify_mode(false)
	SaveManager._load()
	_assert(SaveManager.is_night(), "Night must be saved")
	board.begin_stash_drag(day, Vector2(360, 500))
	_assert(scene.drop_stash_item(day, Vector2(360, 500)) and not SaveManager.is_night() and not SaveManager.get_stash().has(day), "A Day Potion dragged onto the island must bring the day back")
	await get_tree().create_timer(scene.SKY_FADE + 0.3).timeout
	_assert(board.modulate == Color.WHITE and board.self_modulate == Color.WHITE and not board._night.visible and board._items[lamp].material == null, "Nothing of the night may be left by day")
	scene.queue_free()
	for id in SaveManager.get_stash():
		SaveManager.take_from_stash(id)
	for id in prev_stash:
		SaveManager.add_to_stash(id)
	SaveManager.set_night(prev_night)
	SaveManager.set_merge_items(prev_items, true, prev_looks, {})
	await get_tree().process_frame


## The weather potions: one use brings their weather, on top of day or night, until another one or the
## Clear sky button ends it (saved).
func _test_weather_potions() -> void:
	var kinds := {MergeBoard.RAIN_POTION: MergeWeather.Kind.RAIN, MergeBoard.STORM_POTION: MergeWeather.Kind.STORM, MergeBoard.SNOW_POTION: MergeWeather.Kind.SNOW, MergeBoard.LEAVES_POTION: MergeWeather.Kind.LEAVES, MergeBoard.SAND_POTION: MergeWeather.Kind.SAND}
	var rain := MergeBoard.RAIN_POTION
	var prev_items := SaveManager.get_merge_items()
	var prev_looks := SaveManager.get_bush_looks()
	var prev_stash := SaveManager.get_stash()
	var prev_night := SaveManager.is_night()
	var prev_weather := SaveManager.get_weather()
	for id in prev_stash:
		SaveManager.take_from_stash(id)
	SaveManager.set_night(false)
	SaveManager.set_weather(MergeWeather.Kind.CLEAR)
	SaveManager.set_merge_items({Vector2i(1, 1): MergeBoard.LANTERN, Vector2i(6, 6): MergeBoard.PINE}, true)
	var scene: Node = (ResourceLoader.load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	add_child(scene)
	await get_tree().create_timer(0.2).timeout
	var board: MergeBoard = scene._board
	var weather: MergeWeather = scene._weather
	_assert(board.modulate == Color.WHITE and not scene._clear_button.visible and scene._sky.cover == 0.0, "A new island must have clear weather")
	for id in kinds.keys():
		var kind: int = kinds[id]
		_assert(MergeBoard.is_sky_potion(id) and MergeBoard.potion_weather(id) == kind and Economy.STORE_ITEMS.has(id) and Economy.item_price(id) > 0, "Weather potion %d must be sold in the Store" % id)
		_assert(ResourceLoader.exists(AudioManager.WEATHER_SOUNDS[kind][0]) and MergeWeather.LOOKS.has(kind), "Weather %d must have a sound and a look" % kind)
		for key in [MergeBoard.item_name_key(id), "store.desc_%d" % id]:
			_assert(Loc.t(key) != key, "%s must be translated" % key)
		_assert(not MergeBoard.add_box_to_save(id), "A weather potion must never stand on the island")
		SaveManager.add_to_stash(id, 2)
		_assert(scene.place_from_stash(id) and SaveManager.get_weather() == kind and SaveManager.get_stash().count(id) == 1, "Tapping weather potion %d must use one up" % id)
		_assert(not scene.place_from_stash(id) and SaveManager.get_stash().count(id) == 1, "Weather potion %d must be kept if the weather is like that already" % id)
		await get_tree().create_timer(MergeWeather.FADE + 0.3).timeout
		for other in kinds.values():
			_assert(weather.amount_of(other) == (1.0 if other == kind else 0.0), "Only one weather may be left once it has changed")
		_assert(board.modulate != Color.WHITE and scene._sky.cover > 0.5 and scene._clear_button.visible, "Weather %d must change the light and the sky" % kind)
	_assert(ResourceLoader.exists(AudioManager.THUNDER_PATH), "Thunder must have a sound")
	SaveManager.set_night(true)
	await get_tree().create_timer(scene.SKY_FADE + 0.3).timeout
	_assert(board.night == 1.0 and SaveManager.get_weather() == MergeWeather.Kind.SAND and board.moon_tint().is_equal_approx(MergeNight.MOONLIGHT), "Weather must stay when night falls")
	var ground: Color = board._night._ground.modulate * board.modulate
	_assert(is_equal_approx(ground.r, 1.0) and is_equal_approx(ground.b, 1.0), "The light map must not be tinted twice")
	board.set_simplify_mode(true)
	await get_tree().process_frame
	await get_tree().process_frame
	_assert(board.modulate == Color.WHITE and not weather._layers[MergeWeather.Kind.SAND][0].visible, "Simplify Mode must show no weather on the island")
	board.set_simplify_mode(false)
	SaveManager._load()
	_assert(SaveManager.get_weather() == MergeWeather.Kind.SAND, "The weather must be saved")
	board.begin_stash_drag(rain, Vector2(360, 500))
	_assert(scene.drop_stash_item(rain, Vector2(360, 500)) and SaveManager.get_weather() == MergeWeather.Kind.RAIN and not SaveManager.get_stash().has(rain), "A weather potion dragged onto the island must work too")
	scene._clear_button.pressed.emit()
	_assert(SaveManager.get_weather() == MergeWeather.Kind.CLEAR and not scene._clear_button.visible, "Clear sky must end the weather")
	SaveManager.set_night(false)
	await get_tree().create_timer(scene.SKY_FADE + 0.4).timeout
	_assert(board.modulate.is_equal_approx(Color.WHITE) and scene._sky.cover == 0.0 and not weather._layers[MergeWeather.Kind.RAIN][0].visible, "Nothing of the weather may be left once it's clear")
	scene.queue_free()
	for id in SaveManager.get_stash():
		SaveManager.take_from_stash(id)
	for id in prev_stash:
		SaveManager.add_to_stash(id)
	SaveManager.set_night(prev_night)
	SaveManager.set_weather(prev_weather)
	SaveManager.set_merge_items(prev_items, true, prev_looks, {})
	await get_tree().process_frame


## Every land look but spring and water has three decorations: sold in a Store group of their own,
## drawn inside their footprint, and at home on any land.
func _test_land_decorations() -> void:
	var tab := Economy.store_tab_of(MergeBoard.LAND_DECOR)
	var groups: Array = Economy.STORE_TABS[tab]["groups"]
	_assert(groups.size() == MergeBoard.Land.WATER - MergeBoard.Land.FALL, "Every land look but spring and water must have a group in the Store")
	var listed: Array = []
	for g in groups:
		_assert((g["items"] as Array).size() == 3 and Loc.t(g["key"]) != g["key"], "Each land must have three decorations and a name")
		listed.append_array(g["items"])
	_assert(listed == Economy.STORE_TABS[tab]["items"] and listed.size() == 24, "The groups must hold every land decoration")
	for id in listed:
		_assert(Economy.STORE_ITEMS.has(id) and int(Economy.ITEM_PRICES.get(id, 0)) > 0 and int(Economy.DECOR_BEAUTY.get(id, 0)) > 0, "Land decoration %d must have a price and beauty" % id)
		_assert(MergeBoard.is_max_tier(id) and MergeBoard.tier_of(id) == 0 and not MergeBoard.is_potion(id), "Land decoration %d must not merge" % id)
		for key in [MergeBoard.item_name_key(id), "store.desc_%d" % id]:
			_assert(Loc.t(key) != key, "%s must be translated" % key)
		var d := MergeBoard.item_dims(id)
		for frame in range(int(MergeBoard.ITEM_FRAMES.get(id, 1))):
			var img := MergeBoard.item_texture(id, 0, frame).get_image()
			_assert(img.get_width() == (d.x + d.y) * 16, "Land decoration %d must be as wide as its footprint" % id)
			var used := img.get_used_rect()
			_assert(used.position.x > 0 and used.position.y > 0 and used.end.x < img.get_width(), "Land decoration %d must not be cut off" % id)
			var spill := 0
			for y in range(img.get_height()):
				for x in range(img.get_width()):
					var q := Vector2(float(x) + 0.5 - float(img.get_width()) * 0.5, float(y) + 0.5 - float(img.get_height()) + float(img.get_width()) * 0.25)
					if img.get_pixel(x, y).a > 0.0 and (q.y + q.x * 0.5 > float(d.x) * 8.0 + 1.0 or q.y - q.x * 0.5 > float(d.y) * 8.0 + 1.0):
						spill += 1
			_assert(spill == 0, "Land decoration %d must stay on its tiles" % id)


## The Lifebuoy Ring Center: cats fetch a ring there to cross water, or stop for a swim just for fun.
func _test_ring_center() -> void:
	var prev_items := SaveManager.get_merge_items()
	var prev_looks := SaveManager.get_bush_looks()
	var prev_plots := SaveManager.get_merge_plots()
	var prev_lands := SaveManager.get_land_looks()
	var prev_piers := SaveManager.get_piers()
	for plot in prev_lands.keys():
		SaveManager.set_land_look(plot, MergeBoard.Land.SPRING)
	var id := MergeBoard.RING_CENTER
	_assert(Economy.STORE_ITEMS.has(id) and Economy.item_price(id) > 0 and Economy.store_tab_of(id) == 2 and Levels.level_for(id) == 14, "The Lifebuoy Ring Center must be sold with the decorations from level 14")

	# Land, a land of water, then land again: no way round.
	var plots: Array[Vector2i] = [Vector2i.ZERO, Vector2i(1, 0), Vector2i(2, 0)]
	SaveManager.set_merge_plots(plots)
	SaveManager.set_piers({})
	SaveManager.set_land_look(Vector2i(1, 0), MergeBoard.Land.WATER)
	var shore := {Vector2i(1, 1): MergeBoard.BUSH, Vector2i(20, 3): MergeBoard.JUICE_STAND}
	SaveManager.set_merge_items(shore, true)
	var scene: Node = (ResourceLoader.load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	add_child(scene)
	await get_tree().create_timer(0.2).timeout
	var board: MergeBoard = scene._board
	var cats := board.get_customers()
	cats.set_process(false)
	var rings := cats.get_rings()
	var walk := func(until: Callable) -> int:
		var steps := 0
		while steps < 4000 and not until.call():
			cats._spawn_timer = INF
			cats.step(0.05)
			steps += 1
		return steps
	var clear_cats := func() -> void:
		for c in cats._customers.duplicate():
			(c["sprite"] as Sprite2D).free()
		cats._customers.clear()

	_assert(cats.try_spawn(), "A cat must come")
	var c: Dictionary = cats._customers[0]
	walk.call(func() -> bool: return c["state"] == "drink")
	_assert(not c.has("ring"), "Without a center there are no rings")
	clear_cats.call()

	# With a center on the near shore the cat fetches a ring first, and is never in the water without it.
	shore[Vector2i(4, 5)] = id
	SaveManager.set_merge_items(shore, true)
	cats.try_spawn()
	c = cats._customers[0]
	var seen := {"swam": false, "waded": false, "drawn": false}
	var arrived: int = walk.call(func() -> bool:
		if rings.is_wet((c["sprite"] as Sprite2D).position):
			seen["swam"] = seen["swam"] or c.has("ring")
			seen["waded"] = seen["waded"] or not c.has("ring")
			seen["drawn"] = seen["drawn"] or (c.has("bare") and float(c["sunk"]) >= MergeRings.SINK)
		return c["state"] == "drink")
	_assert(arrived < 4000 and seen["swam"] and seen["drawn"] and not seen["waded"], "A cat must fetch a ring, then swim over (%s)" % seen)
	_assert(c.has("ring") and not c.has("bare"), "The ring must be put aside for the drink")
	var home: int = walk.call(func() -> bool: return cats._customers.is_empty())
	_assert(home < 4000, "The cat must swim home again")

	# The center is taken away while a cat is on its way there: it goes on without.
	cats.try_spawn()
	c = cats._customers[0]
	walk.call(func() -> bool: return c.has("fetch"))
	_assert(c.has("fetch"), "The cat must head for the center")
	shore.erase(Vector2i(4, 5))
	SaveManager.set_merge_items(shore, true)
	await get_tree().process_frame
	_assert(int(walk.call(func() -> bool: return c["state"] == "drink")) < 4000 and not c.has("ring"), "Without the center the cat must still get there")
	clear_cats.call()

	# A short walk on dry land isn't worth a ring.
	SaveManager.set_merge_items({Vector2i(1, 1): MergeBoard.BUSH, Vector2i(4, 1): MergeBoard.JUICE_STAND, Vector2i(4, 5): id}, true)
	cats.try_spawn()
	c = cats._customers[0]
	walk.call(func() -> bool: return c["state"] == "drink")
	_assert(not c.has("ring"), "Cats that stay on land need no ring")

	# On the way home: a swim for fun, on open water only, and the ring goes back.
	c["state"] = "leave"
	cats._maybe_rest(c, 2.0)
	_assert(c["state"] == "to_rest" and int((c["rest_item"] as Sprite2D).get_meta("level")) == id, "A cat must stop for a swim")
	var rests := {"dry": false}
	var tiles := {}
	var swum: int = walk.call(func() -> bool:
		if c["state"] == "swim" and c["swim_step"] == "float":
			tiles[board.local_to_cell((c["sprite"] as Sprite2D).position)] = true
			rests["dry"] = rests["dry"] or not rings.is_wet((c["sprite"] as Sprite2D).position)
		return c["state"] == "leave")
	_assert(swum < 4000 and tiles.size() >= 2 and not rests["dry"], "It must paddle about on the water (%d places)" % tiles.size())
	_assert(not c.has("ring") and not c.has("bare") and (c["sprite"] as Sprite2D).texture == MergeCustomers.SHEET, "It must hand its ring back afterwards")

	# The water goes while cats are in it: they come ashore, and nobody stops at a center without water.
	cats._maybe_rest(c, 2.0)
	walk.call(func() -> bool: return c["state"] == "swim" and rings.is_wet((c["sprite"] as Sprite2D).position))
	_assert(rings.swimming_count() == 1, "One cat must be swimming")
	SaveManager.set_land_look(Vector2i(1, 0), MergeBoard.Land.SPRING)
	_assert(int(walk.call(func() -> bool: return c["state"] == "leave")) < 4000 and not c.has("ring"), "Without water the cat must bring its ring back")
	_assert(cats._free_rest_spot(Vector2.ZERO).is_empty(), "Without water nobody goes swimming")

	scene.queue_free()
	await get_tree().process_frame
	SaveManager.set_merge_plots(prev_plots)
	SaveManager.set_piers(prev_piers)
	for plot in prev_lands.keys():
		SaveManager.set_land_look(plot, prev_lands[plot])
	SaveManager.set_merge_items(prev_items, true, prev_looks, {})


## Piers go on water and carry other items; the Boat Shop needs land behind and water in front, and
## takes up to two cats out on its banana boat.
func _test_pier_and_boat_shop() -> void:
	var prev_items := SaveManager.get_merge_items()
	var prev_looks := SaveManager.get_bush_looks()
	var prev_plots := SaveManager.get_merge_plots()
	var prev_lands := SaveManager.get_land_looks()
	var prev_piers := SaveManager.get_piers()
	var prev_stash := SaveManager.get_stash()
	for id in prev_stash:
		SaveManager.take_from_stash(id)
	for plot in prev_lands.keys():
		SaveManager.set_land_look(plot, MergeBoard.Land.SPRING)
	var pier := MergeBoard.PIER
	var shop := MergeBoard.BOAT_SHOP
	for id in [pier, shop]:
		_assert(Economy.STORE_ITEMS.has(id) and Economy.item_price(id) > 0 and Economy.store_tab_of(id) == 2, "Item %d must be sold with the decorations" % id)
	_assert(MergeBoard.footprint(Vector2i.ZERO, pier).size() == 1 and MergeBoard.item_dims(shop) == Vector2i(2, 2), "A Pier is one tile, a Boat Shop 2x2")

	# Land on the left, water to its east (+x) and south (+y).
	var plots: Array[Vector2i] = [Vector2i.ZERO, Vector2i(1, 0), Vector2i(0, 1)]
	SaveManager.set_merge_plots(plots)
	SaveManager.set_merge_items({Vector2i(4, 4): MergeBoard.BENCH}, true)
	SaveManager.set_piers({})
	SaveManager.set_land_look(Vector2i(1, 0), MergeBoard.Land.WATER)
	SaveManager.set_land_look(Vector2i(0, 1), MergeBoard.Land.WATER)
	var scene: Node = (ResourceLoader.load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	add_child(scene)
	await get_tree().create_timer(0.2).timeout
	var board: MergeBoard = scene._board
	board.get_customers().set_process(false)
	var at := func(cell: Vector2i) -> Vector2: return board.get_global_transform_with_canvas() * board.cell_to_local(cell)
	var drop := func(id: int, cell: Vector2i) -> bool:
		SaveManager.add_to_stash(id)
		var center: Vector2 = board.get_global_transform_with_canvas() * board.footprint_center(cell, id)
		board.begin_stash_drag(id, center)
		var placed: bool = scene.drop_stash_item(id, center)
		if not placed:
			SaveManager.take_from_stash(id)
		return placed

	_assert(not drop.call(pier, Vector2i(5, 2)), "A Pier must not go on land")
	_assert(drop.call(pier, Vector2i(8, 2)) and drop.call(pier, Vector2i(9, 2)) and board.has_pier(Vector2i(8, 2)), "A Pier must go on water")
	_assert(not drop.call(pier, Vector2i(8, 2)), "Two Piers can't share a tile")
	_assert(board.autotile_mask(Vector2i(8, 2), pier) == 2 + 8 and board.autotile_mask(Vector2i(9, 2), pier) == 8, "Piers must join up with each other and with land")
	_assert(not drop.call(MergeBoard.PINE, Vector2i(10, 2)) and drop.call(MergeBoard.PINE, Vector2i(9, 2)), "Items stand on Piers, not on water")
	_assert(not drop.call(MergeBoard.FOUNTAIN, Vector2i(8, 2)), "A 2x2 item needs Piers under all of it")
	_assert(drop.call(pier, Vector2i(12, 4)) and drop.call(pier, Vector2i(13, 4)) and drop.call(pier, Vector2i(12, 5)) and drop.call(pier, Vector2i(13, 5)) and drop.call(MergeBoard.FOUNTAIN, Vector2i(12, 4)), "A 2x2 item must fit on 2x2 Piers")
	_assert(MergeBoard.saved_empty_cells().has(Vector2i(8, 2)) and not MergeBoard.saved_empty_cells().has(Vector2i(10, 2)), "A free Pier counts as free ground")
	_assert(board.pour_problem(MergeBoard.POTION + MergeBoard.Land.FALL, Vector2i(1, 0)) == "land.has_pier", "Water with Piers on it must stay water")

	# Dragging on the board: a free pier moves, one with an item on it stays under the item.
	var click := func(cell: Vector2i, pressed: bool) -> void:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = pressed
		e.position = at.call(cell)
		board._unhandled_input(e)
	var move := func(cell: Vector2i) -> void:
		var e := InputEventMouseMotion.new()
		e.position = at.call(cell)
		board._unhandled_input(e)
	board.zoom_at(at.call(Vector2i(8, 2)), 3.0)  # Tiles far enough apart to count as a drag.
	click.call(Vector2i(8, 2), true)
	move.call(Vector2i(8, 6))
	click.call(Vector2i(8, 6), false)
	_assert(SaveManager.get_piers().has(Vector2i(8, 6)) and not SaveManager.get_piers().has(Vector2i(8, 2)), "A Pier must move to another water tile")
	click.call(Vector2i(8, 6), true)
	move.call(Vector2i(6, 6))
	click.call(Vector2i(6, 6), false)
	_assert(SaveManager.get_piers().has(Vector2i(8, 6)) and not board.has_pier(Vector2i(6, 6)), "A Pier dropped on land must go back")
	click.call(Vector2i(9, 2), true)
	move.call(Vector2i(5, 1))
	click.call(Vector2i(5, 1), false)
	_assert(SaveManager.get_merge_items().get(Vector2i(5, 1), -1) == MergeBoard.PINE and SaveManager.get_piers().has(Vector2i(9, 2)), "Taking an item off a Pier must leave the Pier")

	# The Boat Shop: half on land or piers, half on open water, facing either way.
	_assert(not drop.call(shop, Vector2i(2, 2)) and not drop.call(shop, Vector2i(10, 0)), "A Boat Shop needs both land and water")
	_assert(not board._fits(Vector2i(7, 7), shop, []), "A corner with one dry tile and three wet ones must not do")
	_assert(board._fits(Vector2i(7, 4), shop, []) and board._fits(Vector2i(2, 7), shop, []), "A Boat Shop must fit on both shores")
	_assert(MergeBoard.boat_side(Vector2i(7, 4), board.is_water) == 1 and MergeBoard.boat_side(Vector2i(2, 7), board.is_water) == 0, "A Boat Shop must face its water")
	SaveManager.set_piers({Vector2i(10, 1): 1, Vector2i(11, 1): 1})
	_assert(board._fits(Vector2i(10, 1), shop, []), "Piers must do for the land half of a Boat Shop")
	SaveManager.set_piers({})
	_assert(drop.call(shop, Vector2i(2, 7)), "A Boat Shop must go on the shore")
	_assert(not drop.call(pier, Vector2i(2, 8)), "A Pier must not go under the Boat Shop's jetty")
	_assert(board.pour_problem(MergeBoard.POTION, Vector2i(0, 1)) == "land.has_pier" and board.pour_problem(MergeBoard.POTION + MergeBoard.Land.FALL, Vector2i.ZERO).is_empty(), "Only the water under a Boat Shop must stay as it is")

	# Three cats want a ride: two get on, and the boat keeps to open water until it's back.
	var cats := board.get_customers()
	SaveManager.set_merge_items({Vector2i(2, 7): shop, Vector2i(0, 0): MergeBoard.BUSH, Vector2i(3, 4): MergeBoard.JUICE_STAND, Vector2i(5, 4): MergeBoard.JUICE_STAND, Vector2i(1, 4): MergeBoard.JUICE_STAND}, true)
	SaveManager.set_piers({Vector2i(0, 9): 1, Vector2i(5, 10): 1})
	cats._spawn_timer = INF
	for i in range(3):
		_assert(cats.try_spawn(), "Three cats must come")
	for c in cats._customers:
		c["state"] = "leave"
		cats._maybe_rest(c, 2.0)
	_assert(cats._customers.filter(func(c: Dictionary) -> bool: return c["state"] == "to_rest").size() == 2, "Only two cats at a time may use the Boat Shop")
	var boats := cats.get_boats()
	var most := 0
	var tiles := {}
	var dry := false
	var steps := 0
	while steps < 3000 and cats._customers.any(func(c: Dictionary) -> bool: return ["to_rest", "boat"].has(c["state"])):
		cats.step(0.05)
		cats._spawn_timer = INF
		steps += 1
		most = maxi(most, boats.riding_count())
		for b in boats.get_boats():
			if b["state"] == "out":
				var cell := board.local_to_cell((b["sprite"] as Sprite2D).position)
				tiles[cell] = true
				dry = dry or not (board.is_open_water(cell) or MergeBoard.footprint(Vector2i(2, 7), shop).has(cell))
	_assert(most == 2, "Both cats must ride the banana boat together (saw %d)" % most)
	_assert(tiles.size() >= 6 and not dry, "The boat must go round the open water only (%d tiles)" % tiles.size())
	_assert(steps < 3000 and boats.get_boats().is_empty(), "The cats must get back from their ride")
	_assert(cats._customers.all(func(c: Dictionary) -> bool: return (c["sprite"] as Sprite2D).visible and (c["sprite"] as Sprite2D).get_parent() == board.get_items_layer()), "The cats must go home on foot afterwards")

	# Selling up mid-ride: the cats are put ashore instead of getting lost.
	for c in cats._customers.duplicate():
		c["state"] = "leave"
		cats._maybe_rest(c, 2.0)
	steps = 0
	while steps < 2000 and not boats.get_boats().any(func(b: Dictionary) -> bool: return b["state"] == "out"):
		cats.step(0.05)
		cats._spawn_timer = INF
		steps += 1
	_assert(boats.riding_count() > 0, "The boat must go out again")
	SaveManager.set_merge_items({Vector2i(0, 0): MergeBoard.BUSH}, true)
	await get_tree().process_frame
	cats.step(0.05)
	_assert(boats.get_boats().is_empty() and cats._customers.all(func(c: Dictionary) -> bool: return c["state"] == "leave" and not board.is_water(board.local_to_cell((c["sprite"] as Sprite2D).position))), "Without its shop the boat must put its cats ashore")

	# Piers are saved, and tapping one in the stash finds it a free water tile.
	SaveManager.set_piers({Vector2i(8, 1): 1})
	SaveManager._load()
	_assert(SaveManager.get_piers() == {Vector2i(8, 1): 1}, "Piers must be saved")
	SaveManager.add_to_stash(pier)
	_assert(scene.place_from_stash(pier) and SaveManager.get_piers().size() == 2, "Tapping a Pier must put it on the water")
	SaveManager.add_to_stash(shop)
	_assert(scene.place_from_stash(shop) and MergeBoard.boat_side(MergeBoard.last_added_cell, board.is_water) >= 0, "Tapping a Boat Shop must put it on the shore")

	scene.queue_free()
	for id in SaveManager.get_stash():
		SaveManager.take_from_stash(id)
	for id in prev_stash:
		SaveManager.add_to_stash(id)
	for plot in SaveManager.get_land_looks().keys():
		SaveManager.set_land_look(plot, MergeBoard.Land.SPRING)
	for plot in prev_lands.keys():
		SaveManager.set_land_look(plot, prev_lands[plot])
	SaveManager.set_merge_plots(prev_plots)
	SaveManager.set_piers(prev_piers)
	SaveManager.set_merge_items(prev_items, true, prev_looks, {})
	await get_tree().process_frame


## The Fishing Dock: stands on open water, merges twice, cats fish there, and it opens Hook a Fish, which used to be
## on Summer Melon Island. Whoever had the game there keeps it.
func _test_fishing_dock() -> void:
	var backup := FileAccess.get_file_as_bytes(SaveManager.SAVE_PATH)
	SaveManager.reset_progress()
	SaveManager.set_merge_tutorial_done(true)
	_set_level(Levels.MOST)
	var dock := MergeBoard.FISHING_DOCK
	var hook := GameMode.Mode.HOOK
	for id in [dock, dock + 1, dock + 2]:
		_assert(MergeBoard.item_size(id) == id - dock + 1 and GameShops.has(id) and GameShops.mode_of(id) == hook and MergeBoard.is_building(id), "Dock %d must be a building with a mini-game" % id)
		for lang in Loc.LANGUAGES:
			_assert((Loc.TABLES[lang].STRINGS as Dictionary).has(GameShops.name_key(id)), "Dock %d needs its name in %s" % [id, lang])
	_assert(Economy.STORE_ITEMS.has(dock) and not Economy.STORE_ITEMS.has(dock + 1) and Economy.item_price(dock) > 0, "The Store must sell the first dock only")
	_assert(not (FestivalModal.GAMES[MergeBoard.SUMMER_ISLAND] as Array).has(hook), "Hook a Fish must not be in the island's menu any more")
	for item in GameShops.ALL:
		var shop: Dictionary = GameShops.ALL[item]
		_assert((shop["pay"] as Array).size() == 3 and (shop["seats"] as Array).size() == 3, "Building %d needs pay and seats for each level" % item)
		_assert(int(QuickPlayModal.game_info(shop["mode"])["item"]) == item, "Quick Play must send the player to building %d" % item)
		_assert(not (FestivalModal.GAMES[shop["from"]] as Array).has(shop["mode"]), "The game of building %d must be in one place only" % item)

	# Land on the left, water to its east.
	var plots: Array[Vector2i] = [Vector2i.ZERO, Vector2i(1, 0)]
	SaveManager.set_merge_plots(plots)
	SaveManager.set_land_look(Vector2i(1, 0), MergeBoard.Land.WATER)
	SaveManager.set_merge_items({Vector2i(2, 2): MergeBoard.BUSH}, true)
	SaveManager.set_piers({})
	var scene: Node = (ResourceLoader.load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	add_child(scene)
	await get_tree().create_timer(0.2).timeout
	var board: MergeBoard = scene._board
	var cats := board.get_customers()
	cats.set_process(false)
	_assert(not board._fits(Vector2i(5, 2), dock, []) and not board._fits(Vector2i(7, 2), dock + 1, []) and board._fits(Vector2i(8, 2), dock, []), "A dock must stand on water only")
	SaveManager.add_to_stash(dock)
	_assert(scene.place_from_stash(dock) and MergeBoard.last_added_cell.x == 8, "Tapping a dock must put it on the water by the shore")

	# Four small ones make two huts, two huts a shop.
	SaveManager.set_merge_items({Vector2i(8, 1): dock, Vector2i(8, 3): dock, Vector2i(12, 1): dock, Vector2i(12, 4): dock}, true)
	await get_tree().process_frame
	var find := func(id: int) -> Array: return board._items.keys().filter(func(c: Vector2i) -> bool: return int(board._items[c].get_meta("level")) == id)
	var merge := func(a: Vector2i, b: Vector2i) -> void:
		_assert(board._can_merge(board._items[a], board._items[b]), "Docks at %s and %s must merge" % [a, b])
		board._merge(board._items[a], a, board._items[b], b)
		board._save_board()
	merge.call(Vector2i(8, 1), Vector2i(8, 3))
	merge.call(Vector2i(12, 1), Vector2i(12, 4))
	var huts: Array = find.call(dock + 1)
	_assert(huts.size() == 2, "Four small docks must make two huts")
	merge.call(huts[0], huts[1])
	var shops: Array = find.call(dock + 2)
	_assert(shops.size() == 1 and MergeBoard.footprint(shops[0], dock + 2).all(func(c: Vector2i) -> bool: return board.is_water(c) and board.is_on_deck(c)), "Two huts must make a fish shop that stands on water")

	# A tap opens the popup, for Hook a Fish.
	var at := board.footprint_center(shops[0], dock + 2)
	board._try_pick(at)
	board._drop(at, true)
	_assert(scene._juice_modal.is_open() and scene._play_item == dock + 2 and GameShops.mode_of(scene._play_item) == hook and QuickPlayModal.scene_for(hook) == SceneManager.HOOK_SCENE, "Tapping the dock must offer Hook a Fish")
	scene._juice_modal.close()

	# Cats walk over the docks to their places, fish, and pay.
	SaveManager.set_merge_items({Vector2i(2, 2): MergeBoard.BUSH, Vector2i(8, 1): dock + 2, Vector2i(8, 5): dock + 1}, true)
	await get_tree().process_frame
	var cash := SaveManager.get_cash()
	for id in [dock + 2, dock + 1]:
		var item: Sprite2D = board._items[find.call(id)[0]]
		for seat in range(GameShops.seats_for(id).size()):
			cats.send_cat(item, seat)
	_assert(cats._customers.size() == 5, "Three cats must fit on the shop's deck and two on the hut's")
	var fishing := {}
	var frames := {}
	var wet := false
	for i in range(1600):
		cats._spawn_timer = INF
		cats.step(0.05)
		for c in cats._customers:
			var cell := board.local_to_cell((c["sprite"] as Sprite2D).position)
			wet = wet or (c["state"] == "walk_in" and board.is_water(cell) and not board.is_on_deck(cell))
			if c["state"] == "drink":
				fishing[c["sprite"]] = (c["sprite"] as Sprite2D).flip_h
				if (c["prop"] as Sprite2D).visible:
					frames[(c["prop"] as Sprite2D).frame] = true
	_assert(fishing.size() == 5 and fishing.values().count(false) == 2, "All five cats must fish, looking out over the water (got %s)" % [fishing.values()])
	_assert(frames.size() == MergeCustomers.DOCK_ROD_FRAMES, "Their floats must bob, go under and come up with a fish (got %s)" % [frames.keys()])
	_assert(not wet, "Cats must not walk on the water on their way to a dock")
	_assert(SaveManager.get_cash() > cash, "The fishing cats must pay")
	scene.queue_free()
	await get_tree().process_frame

	# Who may play it: a new player with the dock, an old one as before.
	SaveManager.reset_progress()
	_assert(not SaveManager.is_game_kept(hook), "A new player must need the dock for Hook a Fish")
	SaveManager.set_merge_items({Vector2i(1, 1): MergeBoard.BUSH}, true)
	_assert(not QuickPlayModal.is_unlocked(hook), "Hook a Fish must be locked without a dock")
	for played in [0, 120]:
		SaveManager.reset_progress()
		SaveManager.try_update_high_score(played, hook)
		SaveManager._config.erase_section_key(SaveManager.SECTION_MERGE, SaveManager.KEY_MOVED_GAMES)  # A save from before the move.
		SaveManager._config.erase_section_key(SaveManager.SECTION_MERGE, SaveManager.KEY_KEPT_GAMES)
		SaveManager._load_moved_games()
		_assert(SaveManager.is_game_kept(hook) == (played > 0) and QuickPlayModal.is_unlocked(hook) == (played > 0), "Only who played Hook a Fish before must keep it without a dock (best score %d)" % played)
		SaveManager._save()
		SaveManager._load()
		_assert(SaveManager.is_game_kept(hook) == (played > 0), "That must be saved")

	if not backup.is_empty():
		var f := FileAccess.open(SaveManager.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(backup)
		f.close()
		SaveManager._config = ConfigFile.new()
		SaveManager._load()
	await get_tree().process_frame


## The collection book: what counts as built, and its three bookmarks.
func _test_collection_book() -> void:
	var backup := FileAccess.get_file_as_bytes(SaveManager.SAVE_PATH)
	SaveManager.reset_progress()
	SaveManager.set_merge_tutorial_done(true)
	_set_level(Levels.MOST)
	var table := MergeBoard.JUICE_STAND
	var fest := MergeBoard.FESTIVAL

	# Every building has its place, once, with a name.
	var all := BuildingBook.all()
	for first in Levels.BUILDINGS:
		for id: int in MergeBoard.LINES[MergeBoard.line_of(first)]:
			_assert(all.has(id), "Building %d must be in the book" % id)
	for id in range(MergeBoard.ITEM_TEXTURES.size()):
		if MergeBoard.is_grand(id) or MergeBoard.is_shop(id) or MergeBoard.is_mine(id):
			_assert(all.has(id), "Building %d must be in the book" % id)
	_assert(not all.has(MergeBoard.BOX) and not all.has(MergeBoard.PATH) and not all.has(MergeBoard.RUBY) and not all.has(MergeBoard.FOREST), "Only buildings may be in it")

	# A building counts once it stands on the island, and stays when it goes.
	_assert(BuildingBook.built_count() == 0, "A new book must be empty")
	SaveManager.add_to_stash(table)
	_assert(not BuildingBook.has(table), "In the stash it isn't built yet")
	var hash_before := SaveManager.progress_hash()
	SaveManager._book[table + 2] = true
	_assert(SaveManager.progress_hash() == hash_before, "The book alone must not make a save look newer")
	SaveManager._book.clear()
	SaveManager.set_merge_items({Vector2i.ZERO: table, Vector2i(3, 3): MergeBoard.PATH})
	_assert(BuildingBook.has(table) and BuildingBook.built_count() == 1, "A placed building must count, a path must not")
	SaveManager.set_merge_items({Vector2i.ZERO: table + 1})
	SaveManager.set_merge_items({})
	SaveManager._load()
	_assert(BuildingBook.has(table) and BuildingBook.has(table + 1) and BuildingBook.built_count() == 2, "Both levels must stay, also in the save")
	SaveManager.set_merge_items({Vector2i.ZERO: fest}, true, null, null, {Vector2i.ZERO: {"phase": 1, "work": 5.0, "hired": 0}})
	_assert(not BuildingBook.has(fest) and BuildingBook.describe(fest) == Loc.t("book.finish"), "A building site isn't built yet")
	SaveManager.add_certificate(fest, 0, [])
	_assert(BuildingBook.has(fest), "A finished grand building must count")

	# A save from before the book: what is there, what was put away, and the levels below.
	SaveManager.set_merge_items({Vector2i.ZERO: table + 2})
	SaveManager._box.assign([MergeBoard.RUBY_MINE, MergeBoard.PINE])
	SaveManager._built.assign([MergeBoard.BAKERY])
	SaveManager._save()
	SaveManager._config.erase_section_key(SaveManager.SECTION_MERGE, SaveManager.KEY_BOOK)
	SaveManager._config.save(SaveManager.SAVE_PATH)
	SaveManager._load()
	var built := all.filter(BuildingBook.has)
	built.sort()
	_assert(built == [table, table + 1, table + 2, MergeBoard.BAKERY, fest, MergeBoard.RUBY_MINE], "An older save must fill the book by what it has (got %s)" % [built])

	# The book itself, on upright and wide screens.
	var scene: Node = (ResourceLoader.load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	add_child(scene)
	await get_tree().process_frame
	var book: BookModal = scene._book_modal
	var window := get_window()
	var size_before := window.size
	for wide: bool in [false, true]:
		window.size = Vector2i(1600, 1000) if wide else Vector2i(720, 1280)
		await get_tree().process_frame
		for lang in Loc.LANGUAGES:
			Loc.set_language(lang)
			scene._book_button.pressed.emit()
			_assert(book.is_open() and scene.is_popup_open() and book._pages.size() == (2 if wide else 1), "The button must open the book")
			for tab in range(3):
				book._ribbons[tab].pressed.emit()
				_assert(book.get_tab() == tab, "A bookmark must open its part")
				var seen := {}
				for spread in range(book.spread_count()):
					book.show_tab(tab, spread)
					seen.merge(book._cells)
					for i in range(3):
						await get_tree().process_frame  # Until the texts have wrapped.
					for id: int in book._cells:
						for label: Label in book._cells[id].find_children("*", "Label", true, false):
							_assert(label.get_visible_line_count() == label.get_line_count(), "The whole name of building %d must show (%s)" % [id, lang])
					for page in book._pages:
						var need := page.get_combined_minimum_size()
						_assert(need.x <= BookModal.PAGE.x and need.y <= BookModal.PAGE.y, "Page %d of bookmark %d must fit (%s, %s)" % [spread, tab, lang, need])
				_assert(seen.size() == (all.size() if tab == BookModal.Tab.BUILDINGS else 0), "Every building must be on a page")
			book.close()
	Loc.set_language("en")
	window.size = size_before
	await get_tree().process_frame

	# Pages turn as far as they go, also while one is still turning; a tap tells about a building.
	book.open()
	book.show_tab(BookModal.Tab.BUILDINGS)
	book.turn(-1)
	_assert(book._spread == 0, "There is nothing before the first page")
	book.turn(1)
	book.turn(1)
	_assert(book._spread == 2 and book._holder.get_child_count() <= 4, "Quick turns must leave nothing behind")
	await get_tree().create_timer(0.5).timeout
	_assert(book._holder.get_child_count() == book._pages.size() and book._pages[0].scale == Vector2.ONE, "The page must lie flat")
	book.show_tab(BookModal.Tab.BUILDINGS)
	await get_tree().process_frame
	var cell: Control = book._cells[table + 1]
	_assert(book._building_at(book._holder.get_global_transform().affine_inverse() * (cell.get_global_transform() * (cell.size * 0.5))) == table + 1, "A tap must find its building")
	book._pick(table + 1)
	_assert(book._foot_label.text.contains(Loc.t("book.built")), "It must say that it's built")
	book._pick(table + 3)
	_assert(book._foot_label.text.contains(Loc.t("book.merge_two", [Loc.t("merge.juice_3")])), "It must say how to get it")
	scene.queue_free()
	await get_tree().process_frame

	SaveManager.start_visit()
	_assert(BuildingBook.built_count() == BuildingBook.total(), "The showcase must have a full book")
	SaveManager.end_visit()
	_assert(BuildingBook.built_count() == built.size(), "The player's own must come back")
	SaveManager.reset_progress()
	_assert(BuildingBook.built_count() == 0, "A reset must empty it")

	var file := FileAccess.open(SaveManager.SAVE_PATH, FileAccess.WRITE)
	file.store_buffer(backup)
	file.close()
	SaveManager._config = ConfigFile.new()
	SaveManager._load()
	SaveManager.set_merge_tutorial_done(true)
	_set_level(Levels.MOST)


## Rubies finish a phase of a grand building at once, after a second tap.
func _test_certificates() -> void:
	var backup := FileAccess.get_file_as_bytes(SaveManager.SAVE_PATH)
	SaveManager.reset_progress()
	SaveManager.set_merge_tutorial_done(true)
	_set_level(Levels.MOST)
	var P := Certificates.Perk
	var fest := MergeBoard.FESTIVAL
	var market := MergeBoard.HARVEST
	var table := MergeBoard.JUICE_STAND

	# Every grand building has one, with a gift that can be merged at once.
	_assert(Certificates.buildings().size() == MergeGrand.BUILDINGS.size() and MergeGrand.BUILDINGS.keys().all(func(id: int) -> bool: return not Certificates.of(id).is_empty()), "Every grand building must have a certificate")
	for c in Certificates.ALL:
		var gift: Array = c["gift"]
		_assert(gift.size() % 2 == 0 and gift.all(func(id: int) -> bool: return id == gift[0] and not MergeBoard.is_max_tier(id)), "The gift must be pairs that merge")
		_assert(not Certificates.describe(c["building"]).contains("cert.") and Certificates.medal(c["building"]).get_width() == 36, "A certificate must have a text and a medal")
	# The shop shows each production item in exactly one group.
	var grouped: Array = []
	for g in Economy.STORE_TABS[0]["groups"]:
		grouped.append_array(g["items"])
	_assert(grouped == Economy.STORE_TABS[0]["items"], "The groups must hold the tab's items")

	# Not before the building is finished, then once, also after it's gone.
	var full_price := Economy.item_price(table)
	SaveManager.set_merge_items({Vector2i.ZERO: fest}, true, null, null, {Vector2i.ZERO: {"phase": 1, "work": 5.0, "hired": 0}})
	_assert(Certificates.take_next().is_empty(), "A building site earns no certificate")
	SaveManager.set_grand_state(Vector2i.ZERO, {"phase": 2, "work": 0.0, "hired": 0})
	var hash_before := SaveManager.progress_hash()
	_assert(Certificates.take_next().get("building", -1) == fest and SaveManager.get_rubies() == 5 and SaveManager.get_stash() == [5, 5], "A finished building must earn its certificate, rubies and gift")
	_assert(SaveManager.progress_hash() != hash_before, "A certificate must go to the cloud")
	_assert(Certificates.take_next().is_empty() and SaveManager.get_rubies() == 5, "A certificate comes once")
	SaveManager.set_merge_items({})
	_assert(Certificates.has(fest), "It must outlast the building")
	SaveManager._load()
	_assert(SaveManager.get_certificates() == [fest], "It must be saved")
	# One that was put away before there were certificates.
	SaveManager._boxed_grand.assign([{"id": market, "phase": 2, "work": 0.0}])
	_assert(Certificates.take_next().is_empty(), "An unfinished one in the box must wait")
	SaveManager._boxed_grand.assign([{"id": market, "phase": 3, "work": 0.0}])
	_assert(Certificates.take_next().get("building", -1) == market, "A finished one in the box must count")
	SaveManager._boxed_grand.clear()

	# What they do: only for what merges, or has been merged.
	_assert(Economy.item_price(table) == roundi(full_price * 0.8) and Economy.item_price(MergeBoard.GRILL) == Economy.ITEM_PRICES[MergeBoard.GRILL] and Economy.item_price(fest) == Economy.ITEM_PRICES[fest], "Only what merges must get cheaper")
	SaveManager._certificates.assign(Certificates.buildings())
	_assert(is_equal_approx(Certificates.bonus(P.PAY), 0.75), "Two certificates for pay must add up")
	SaveManager._stash.clear()
	SaveManager.set_merge_plots([Vector2i.ZERO] as Array[Vector2i])
	SaveManager.set_merge_items({Vector2i(0, 0): table, Vector2i(2, 0): table + 1, Vector2i(4, 4): table + 4, Vector2i(0, 4): table + 4})
	var scene: Node = (ResourceLoader.load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	add_child(scene)
	await get_tree().process_frame
	var board: MergeBoard = scene._board
	board.get_customers().set_process(false)
	_assert(is_equal_approx(board.juice_multiplier(Vector2i(0, 0)), 1.0) and is_equal_approx(board.serve_speed(Vector2i(0, 0)), 1.0), "A building that wasn't merged gets nothing")
	_assert(is_equal_approx(board.juice_multiplier(Vector2i(2, 0)), 1.75) and is_equal_approx(board.serve_speed(Vector2i(2, 0)), 1.75), "A merged one must pay more and be faster")
	board._merge(board._items[Vector2i(0, 4)], Vector2i(0, 4), board._items[Vector2i(4, 4)], Vector2i(4, 4))
	_assert(board.rubies_on_island() == 3, "A merge into the top level must leave three rubies (got %d)" % board.rubies_on_island())

	# On the island: the card comes by itself, waits for other popups, and there's one for each building.
	SaveManager._certificates.clear()
	SaveManager.set_merge_items({Vector2i.ZERO: fest}, true, null, null, {Vector2i.ZERO: {"phase": 1, "work": 0.0, "hired": 0}})
	await get_tree().process_frame
	scene._certificates_due = true
	scene._check_level()
	_assert(not scene._certificates_due and not scene._certificate_modal.is_open(), "With nothing earned nothing must open")
	scene._grand_modal.open(Vector2i.ZERO)
	board.finish_grand_buildings()
	scene._check_level()
	_assert(not scene._certificate_modal.is_open(), "The card must wait for the other popup")
	scene._grand_modal.close()
	scene._check_level()
	_assert(scene._certificate_modal.is_open() and scene._certificate_modal._building == fest and Certificates.has(fest), "A finished building must bring up its certificate")
	scene._certificate_modal.close()
	scene._check_level()
	_assert(not scene._certificate_modal.is_open(), "Only once")
	scene.queue_free()
	await get_tree().process_frame

	# The showcase island has them all, and they stay there.
	SaveManager.start_visit()
	_assert(SaveManager.get_certificates().size() == Certificates.ALL.size() and Certificates.take_next().is_empty(), "The showcase must have every certificate")
	SaveManager.end_visit()
	_assert(SaveManager.get_certificates() == [fest], "The player's own must come back")
	SaveManager.reset_progress()
	_assert(SaveManager.get_certificates().is_empty(), "A reset must take them away")

	var file := FileAccess.open(SaveManager.SAVE_PATH, FileAccess.WRITE)
	file.store_buffer(backup)
	file.close()
	SaveManager._config = ConfigFile.new()
	SaveManager._load()
	SaveManager.set_merge_tutorial_done(true)
	_set_level(Levels.MOST)


func _test_grand_rush() -> void:
	var prev_items := SaveManager.get_merge_items()
	var prev_looks := SaveManager.get_bush_looks()
	var prev_plots := SaveManager.get_merge_plots()
	var prev_grand := SaveManager.get_grand()
	var prev_rubies := SaveManager.get_rubies()
	var id := MergeBoard.FESTIVAL
	_assert(Economy.rush_price(2400.0) == 4 and Economy.rush_price(1801.0) == 4 and Economy.rush_price(1800.0) == 3 and Economy.rush_price(0.5) == 1, "The price must follow the work that's left, at least 1")

	SaveManager.spend_rubies(prev_rubies)
	SaveManager.set_merge_plots([Vector2i.ZERO] as Array[Vector2i])
	var at := Vector2i.ZERO
	SaveManager.set_merge_items({at: id}, true, null, null, {at: {"phase": 0, "work": 700.0, "hired": 3}})
	var scene: Node = (ResourceLoader.load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	add_child(scene)
	await get_tree().process_frame
	var board: MergeBoard = scene._board
	board.get_customers().set_process(false)
	board.get_customers().step(0.05)
	var modal: GrandModal = scene._grand_modal
	modal.open(at)
	modal.set_process(false)
	_assert(board.grand_info(at)["rush"] == 3, "1,700 work left must cost 3 rubies (got %d)" % board.grand_info(at)["rush"])

	# Too few: nothing happens, however often it's tapped.
	SaveManager.add_rubies(2)
	for i in range(3):
		modal._on_rush_pressed()
	_assert(board.grand_info(at)["phase"] == 0 and SaveManager.get_rubies() == 2 and modal._hint_label.text == Loc.t("store.not_enough_rubies"), "Without enough rubies it must only say so")

	# The first tap asks, and is forgotten after a while. The second pays, once, and the cats stay hired.
	SaveManager.add_rubies(9)
	modal._on_rush_pressed()
	_assert(board.grand_info(at)["phase"] == 0 and SaveManager.get_rubies() == 11, "The first tap must only ask")
	modal._process(GrandModal.ASK_TIME + 0.1)
	modal._on_rush_pressed()
	_assert(board.grand_info(at)["phase"] == 0, "An old first tap must not count")
	modal._on_rush_pressed()
	var info := board.grand_info(at)
	_assert(info["phase"] == 1 and info["work"] == 0.0 and info["hired"] == 3 and SaveManager.get_rubies() == 8, "The second tap must pay 3 rubies and finish the phase (got %s, %d left)" % [str(info), SaveManager.get_rubies()])
	_assert(SaveManager.get_grand()[at]["phase"] == 1 and modal.is_open(), "It must be saved, and the popup go on with the next phase")
	modal._on_rush_pressed()
	_assert(board.grand_info(at)["phase"] == 1 and SaveManager.get_rubies() == 8, "A third tap must not buy the next phase")

	# The last phase opens the building.
	modal._on_rush_pressed()
	_assert(board.grand_info(at)["open"] and SaveManager.get_rubies() == 0 and not modal.is_open() and MergeGrand.any_open(), "The last phase must open the building and close the popup")
	SaveManager.add_rubies(50)
	_assert(not board.rush_grand(at) and not board.rush_grand(Vector2i(20, 20)) and SaveManager.get_rubies() == 50, "An open building, or none, must not take rubies")

	scene.queue_free()
	await get_tree().process_frame
	SaveManager.spend_rubies(SaveManager.get_rubies())
	SaveManager.add_rubies(prev_rubies)
	SaveManager.set_merge_plots(prev_plots)
	SaveManager.set_merge_items(prev_items, true, prev_looks, null, prev_grand)


## Grand buildings: phases built by paid cats, then the Cat Music Festival earning.
## The Cat Harvest Market: its stages, its goings-on, and its lights at night.
func _test_harvest_market() -> void:
	var prev_items := SaveManager.get_merge_items()
	var prev_looks := SaveManager.get_bush_looks()
	var prev_plots := SaveManager.get_merge_plots()
	var prev_grand := SaveManager.get_grand()
	var prev_cash := SaveManager.get_cash()
	var prev_night := SaveManager.is_night()
	var id := MergeBoard.HARVEST
	_assert(MergeBoard.is_grand(id) and MergeBoard.footprint(Vector2i.ZERO, id).size() == 81 and MergeGrand.phase_count(id) == 3, "The Cat Harvest Market must be a 9x9 grand building with three stages before it opens")
	for spot in MergeGrand.BUILDINGS[id]["spots"]:
		_assert(maxf(absf(spot[0]), absf(spot[1])) < 36.0, "Visitors must stay inside the market")
	SaveManager.set_night(false)
	SaveManager.set_merge_plots([Vector2i.ZERO, Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)] as Array[Vector2i])
	SaveManager.add_cash(20000)
	var at := Vector2i(3, 3)
	var bushes := {at: id}
	for i in range(6):
		bushes[Vector2i(1 + i * 2, 14)] = MergeBoard.BUSH
	SaveManager.set_merge_items(bushes, true, null, null, {at: {"phase": 0, "work": 0.0, "hired": 8}})
	var scene: Node = (ResourceLoader.load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	add_child(scene)
	await get_tree().process_frame
	var board: MergeBoard = scene._board
	var cats := board.get_customers()
	cats.set_process(false)
	var run := func(seconds: float) -> void:
		for i in range(int(seconds / 0.05)):
			cats.step(0.05)
	var phases := []
	board.grand_phase_done.connect(func(_id: int, done: int, _p: Vector2) -> void: phases.append(done))
	for phase in range(3):
		run.call(60.0)
		var crew := int(board.grand_info(at)["working"]) + int(board.grand_info(at)["resting"])  # One may be between two wages.
		_assert(crew == 8, "All 8 cats must be at the site in stage %d (got %d)" % [phase + 1, crew])
		board._items[at].get_meta("grand")["work"] = MergeGrand.work_for(id, phase) - 20.0
		run.call(10.0)
	_assert(phases == [1, 2, 3] and board.grand_info(at)["open"], "Three stages must open the market (got %s)" % str(phases))
	var pays := []
	cats.paid.connect(func(amount: int, _p: Vector2) -> void: pays.append(amount))
	run.call(150.0)
	_assert(pays.size() >= 5 and pays.all(func(p: int) -> bool: return p == Economy.GRAND_PAY[id]), "Visitors must pay at the market (%d did)" % pays.size())
	var market: Sprite2D = board._items[at]
	var parts := market.get_children().filter(func(n: Node) -> bool: return n.has_meta("part"))
	_assert(parts.size() == 2 and parts.all(func(n: Node) -> bool: return (n as CanvasItem).material == null), "By day the pole and the front stalls must look plain")
	board.night = 1.0
	await get_tree().process_frame
	await get_tree().process_frame
	_assert(parts.all(func(n: Node) -> bool: return (n as CanvasItem).material != null), "At night the pole and the front stalls must glow")
	_assert(board._night.band_light(market).r > 1.5, "The dancers must stand in the market's light")
	scene.queue_free()
	await get_tree().process_frame
	SaveManager.spend_cash(SaveManager.get_cash())
	SaveManager.add_cash(prev_cash)
	SaveManager.set_night(prev_night)
	SaveManager.set_merge_plots(prev_plots)
	SaveManager.set_merge_items(prev_items, true, prev_looks, null, prev_grand)


## The Winter Skiing Resort: a site that isn't square, its stages, everyone on the mountain, and warm clothes.
func _test_ski_resort() -> void:
	var prev_items := SaveManager.get_merge_items()
	var prev_looks := SaveManager.get_bush_looks()
	var prev_plots := SaveManager.get_merge_plots()
	var prev_grand := SaveManager.get_grand()
	var prev_cash := SaveManager.get_cash()
	var prev_night := SaveManager.is_night()
	var id := MergeBoard.SKI_RESORT
	var info: Dictionary = MergeGrand.BUILDINGS[id]
	_assert(MergeBoard.is_grand(id) and MergeBoard.item_dims(id) == Vector2i(10, 15) and MergeBoard.footprint(Vector2i.ZERO, id).size() == 150 and MergeGrand.phase_count(id) == 4, "The Winter Skiing Resort must be a 10x15 grand building with four stages before it opens")
	_assert((Economy.GRAND_WORK[id] as Array).size() == 4 and Economy.GRAND_PAY[id] > Economy.GRAND_PAY[MergeBoard.HARVEST], "The biggest building must have work for every stage and pay best")
	for spot in info["spots"]:
		_assert(absf(spot[0]) < 40.0 and absf(spot[1]) < 60.0, "Visitors must stay inside the resort")
	for phase: Dictionary in info["phases"]:
		_assert((phase["posts"] as Array).size() == Economy.MAX_WORKERS and (phase["texture"] as Texture2D).get_size() == MergeGrand.texture(id, 0, 0).get_size(), "Every stage needs a post for each worker and a picture as big as the resort's")
	for i in range(MergeCustomers.WARDROBE.size()):
		_assert(MergeCustomers.WARDROBE[i].get_size() == Vector2(336, 100), "The winter clothes are drawn over sheets of this size")
	_assert(MergeCustomers.OUTFITS.get_size() == Vector2(336, 100 * MergeCustomers.WARDROBE.size() * MergeCustomers.LOOKS), "Every cat sheet needs every winter look")
	SaveManager.set_night(false)
	SaveManager.set_merge_plots([Vector2i.ZERO, Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(0, 2), Vector2i(1, 2)] as Array[Vector2i])
	SaveManager.add_cash(20000)
	var at := Vector2i(2, 1)
	var bushes := {at: id}
	for i in range(6):
		bushes[Vector2i(1 + i * 2, 20)] = MergeBoard.BUSH
	SaveManager.set_merge_items(bushes, true, null, null, {at: {"phase": 0, "work": 0.0, "hired": 8}})
	var scene: Node = (ResourceLoader.load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	add_child(scene)
	await get_tree().process_frame
	var board: MergeBoard = scene._board
	var cats := board.get_customers()
	cats.set_process(false)
	var run := func(seconds: float) -> void:
		for i in range(int(seconds / 0.05)):
			cats.step(0.05)
	var phases := []
	board.grand_phase_done.connect(func(_id: int, done: int, _p: Vector2) -> void: phases.append(done))
	for phase in range(4):
		run.call(60.0)
		var crew := int(board.grand_info(at)["working"]) + int(board.grand_info(at)["resting"])
		_assert(crew == 8, "All 8 cats must be at the site in stage %d (got %d)" % [phase + 1, crew])
		_assert(not cats._customers.any(func(c: Dictionary) -> bool: return c.has("look")), "Nobody dresses up before the resort is open")
		board._items[at].get_meta("grand")["work"] = MergeGrand.work_for(id, phase) - 20.0
		run.call(10.0)
	_assert(phases == [1, 2, 3, 4] and board.grand_info(at)["open"], "Four stages must open the resort (got %s)" % str(phases))
	var pays := []
	cats.paid.connect(func(amount: int, _p: Vector2) -> void: pays.append(amount))
	var looks := {}
	for i in range(18):
		run.call(10.0)
		for c in cats._customers:
			if c.has("look"):
				looks[int(c["look"])] = true
				var s: Sprite2D = c["sprite"]
				_assert(int(c["look"]) < 0 or s.texture is AtlasTexture, "A cat must keep its warm clothes on, whatever it does")
	_assert(pays.size() >= 5 and pays.all(func(p: int) -> bool: return p == Economy.GRAND_PAY[id]), "Visitors must pay at the resort (%d did)" % pays.size())
	_assert(looks.size() == MergeCustomers.LOOKS + 1, "Some cats must dress up, in every look, and some not (got %s)" % str(looks.keys()))
	var resort: Sprite2D = board._items[at]
	var life: Dictionary = cats.get_grand()._sites[resort]["life"]
	var high := 0.0
	var low := 0.0
	for i in range(160):
		cats.step(0.1)
		var y: float = (life["skiers"][0] as Sprite2D).position.y
		high = minf(high, y)
		low = maxf(low, y)
	_assert(high < -130.0 and low > 40.0, "A skier must come all the way down the mountain (from %d to %d)" % [high, low])
	board.set_simplify_mode(true)
	_assert((life["nodes"] as Array).all(func(n: CanvasItem) -> bool: return not n.visible), "Simplify Mode must hide the skiers")
	board.set_simplify_mode(false)
	_assert((life["nodes"] as Array).all(func(n: CanvasItem) -> bool: return n.visible), "And show them again")
	var front: Array = resort.get_children().filter(func(n: Node) -> bool: return n.has_meta("part"))
	board.night = 1.0
	await get_tree().process_frame
	await get_tree().process_frame
	_assert(front.size() == 1 and (front[0] as CanvasItem).material != null, "At night the balcony and the sign must glow")
	_assert(board._night.band_light(resort).r > 1.5, "The skiers must be in the resort's light")
	scene.queue_free()
	await get_tree().process_frame
	SaveManager.spend_cash(SaveManager.get_cash())
	SaveManager.add_cash(prev_cash)
	SaveManager.set_night(prev_night)
	SaveManager.set_merge_plots(prev_plots)
	SaveManager.set_merge_items(prev_items, true, prev_looks, null, prev_grand)


## The Summer Melon Island: only on open water, cats swim over to build and visit it, and day and night differ.
func _test_summer_island() -> void:
	var prev_items := SaveManager.get_merge_items()
	var prev_looks := SaveManager.get_bush_looks()
	var prev_plots := SaveManager.get_merge_plots()
	var prev_lands := SaveManager.get_land_looks()
	var prev_piers := SaveManager.get_piers()
	var prev_grand := SaveManager.get_grand()
	var prev_cash := SaveManager.get_cash()
	var prev_night := SaveManager.is_night()
	for plot in prev_lands.keys():
		SaveManager.set_land_look(plot, MergeBoard.Land.SPRING)
	var id := MergeBoard.SUMMER_ISLAND
	var info: Dictionary = MergeGrand.BUILDINGS[id]
	_assert(MergeBoard.is_grand(id) and MergeBoard.item_dims(id) == Vector2i(20, 20) and MergeGrand.phase_count(id) == 2, "The Summer Melon Island must be a 20x20 grand building with two building stages")
	_assert((info["spots"] as Array).size() == MergeSummer.DOORS.size(), "Every spot of the island needs a way to it")
	for phase: Dictionary in info["phases"]:
		_assert((phase["posts"] as Array).size() == Economy.MAX_WORKERS and (phase["depth"] as Texture2D).get_size() == (phase["texture"] as Texture2D).get_size(), "Every stage needs a post for each worker and a depth picture")
	for gate in range(MergeSummer.GATES.size()):
		for seat in range(-1, MergeSummer.DOORS.size()):
			var spot: Array = info["spots"][maxi(seat, 0)]
			var way := MergeSummer.way_in(gate, seat, Vector3(spot[0], spot[1], spot[2]))
			_assert(way.size() >= 1 and way[0][1] and (seat < 0 or not way[-1][1]), "Cats must swim to the beach and walk from there")
			var out := MergeSummer.way_out(gate, seat, Vector3(spot[0], spot[1], spot[2]))
			_assert(out.size() == way.size() and out[-1][1], "And go back the same way")

	# 3x3 lands of water, with dry land next to them.
	SaveManager.set_night(false)
	var plots: Array[Vector2i] = [Vector2i.ZERO]
	for y in range(3):
		for x in range(3):
			plots.append(Vector2i(x + 1, y))
	SaveManager.set_piers({})
	SaveManager.set_merge_plots(plots)
	var at := Vector2i(10, 2)
	var dry := func(_c: Vector2i) -> bool: return false
	var wet := func(c: Vector2i) -> bool: return c.x >= 8
	_assert(not MergeBoard.ground_suits(at, id, dry) and MergeBoard.ground_suits(at, id, wet) and not MergeBoard.ground_suits(Vector2i(7, 2), id, wet), "The island must go on water, and only there")
	for plot in plots.slice(1):
		SaveManager.set_land_look(plot, MergeBoard.Land.WATER)
	SaveManager.add_cash(50000)
	var items := {at: id}
	for i in range(6):
		items[Vector2i(1 + i % 2 * 3, 1 + i)] = MergeBoard.BUSH
	SaveManager.set_merge_items(items, true, null, null, {at: {"phase": 0, "work": 0.0, "hired": 8}})
	var scene: Node = (ResourceLoader.load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	add_child(scene)
	await get_tree().process_frame
	var board: MergeBoard = scene._board
	var cats := board.get_customers()
	cats.set_process(false)
	var run := func(seconds: float) -> void:
		for i in range(int(seconds / 0.05)):
			cats._spawn_timer = INF
			cats.step(0.05)
	run.call(20.0)
	_assert(cats.count() == 0 and board.grand_info(at)["cut_off"], "Without a Lifebuoy Ring Center nobody can come, and the player must be told")
	_assert((MergeAway.work_out(board, 600.0, 1000)["sites"] as Array).is_empty(), "Nor does the work go on while the player is away")

	items[Vector2i(6, 4)] = MergeBoard.RING_CENTER
	SaveManager.set_merge_items(items, true)
	var phases := []
	board.grand_phase_done.connect(func(_id: int, done: int, _p: Vector2) -> void: phases.append(done))
	var swam := false
	for phase in range(2):
		for i in range(30):
			run.call(5.0)
			swam = swam or cats._customers.any(func(c: Dictionary) -> bool: return c["state"] == "grand" and c.get("afloat", false) and c.has("bare"))
		var state := board.grand_info(at)
		# One may be between two wages: it is paid on the next step.
		_assert(int(state["working"]) + int(state["resting"]) == 8, "All 8 cats must be at the site in stage %d (got %s)" % [phase + 1, state])
		board._items[at].get_meta("grand")["work"] = MergeGrand.work_for(id, phase) - 20.0
		run.call(10.0)
	_assert(swam, "Workers must swim ashore in their rings")
	_assert(phases == [1, 2] and board.grand_info(at)["open"], "Two stages must open the island (got %s)" % str(phases))
	var pays := []
	cats.paid.connect(func(amount: int, _p: Vector2) -> void: pays.append(amount))
	var used := {}
	var island: Sprite2D = board._items[at]
	var watch := func(seconds: float) -> void:
		for i in range(int(seconds / 2.0)):
			run.call(2.0)
			for c in cats._customers:
				if c["state"] == "grand" and c["step"] == "dance":
					used[int(c["seat"])] = true
	watch.call(260.0)
	_assert(pays.size() >= 8 and pays.all(func(p: int) -> bool: return p == Economy.GRAND_PAY[id]), "Visitors must pay on the island (%d did)" % pays.size())
	_assert(used.keys().any(func(s: int) -> bool: return info["by_day"].has(s)) and not used.keys().any(func(s: int) -> bool: return info["by_night"].has(s)), "By day visitors dance, and nobody sits by the cold bonfire (got %s)" % str(used.keys()))
	_assert(MergeAway.visitor_rate(board, island) > 0.0, "The island must earn while the player is away")
	var life: Dictionary = cats.get_grand()._sites[island]["life"]
	_assert((life["ball"] as Node2D).visible and not (life["fire"] as Node2D).visible and (life["lava"] as Node2D).visible, "By day they play ball, and the fire is out")
	for i in range(int(MergeSummer.BOAT_ROUND * 10.0)):
		MergeSummer.update(life, 0.1, false)
		for s: Sprite2D in life["riders"]:
			_assert(absf(s.position.x) < 320.0 and s.position.y > -80.0 and s.position.y < 160.0, "The boat's cats must stay at the island")

	board.night = 1.0
	run.call(60.0)
	used.clear()
	watch.call(120.0)
	_assert((life["fire"] as Node2D).visible and not (life["ball"] as Node2D).visible, "At night the bonfire burns and the ball is put away")
	_assert(used.keys().any(func(s: int) -> bool: return info["by_night"].has(s)) and not used.keys().any(func(s: int) -> bool: return info["by_day"].has(s)), "At night visitors sit by the bonfire (got %s)" % str(used.keys()))
	board.set_simplify_mode(true)
	_assert((life["nodes"] as Array).all(func(n: CanvasItem) -> bool: return not n.visible), "Simplify Mode must hide the cats on the island")
	board.set_simplify_mode(false)
	_assert((life["lava"] as Node2D).visible, "And show them again")
	for part in ["lava", "lava_light", "smoke", "smoke_glow"]:
		_assert((life[part] as Node2D).visible and float((life[part] as Node2D).get_meta("depth")) < -MergeGrand.FRONT_DEPTH, "The %s is in sight, and not hidden like a cat behind the mountain" % part)

	# The island goes: everyone swims home and hands nothing strange in.
	items.erase(at)
	SaveManager.set_merge_items(items, true)
	run.call(200.0)
	_assert(cats._customers.all(func(c: Dictionary) -> bool: return c["state"] != "grand"), "Nobody may stay behind when the island is gone")
	scene.queue_free()
	await get_tree().process_frame
	SaveManager.spend_cash(SaveManager.get_cash())
	SaveManager.add_cash(prev_cash)
	SaveManager.set_night(prev_night)
	for plot in plots:
		SaveManager.set_land_look(plot, prev_lands.get(plot, MergeBoard.Land.SPRING))
	for plot in prev_lands.keys():
		SaveManager.set_land_look(plot, prev_lands[plot])
	SaveManager.set_merge_plots(prev_plots)
	SaveManager.set_piers(prev_piers)
	SaveManager.set_merge_items(prev_items, true, prev_looks, null, prev_grand)


## The Desert Cat Empire: 20 cats at once, five building stages, ways to every shop, and what cats wear when they come out.
func _test_desert_empire() -> void:
	var prev_items := SaveManager.get_merge_items()
	var prev_looks := SaveManager.get_bush_looks()
	var prev_plots := SaveManager.get_merge_plots()
	var prev_grand := SaveManager.get_grand()
	var prev_cash := SaveManager.get_cash()
	var prev_night := SaveManager.is_night()
	var id := MergeBoard.DESERT_EMPIRE
	var info: Dictionary = MergeGrand.BUILDINGS[id]
	_assert(MergeBoard.is_grand(id) and MergeBoard.item_dims(id) == Vector2i(25, 25) and MergeGrand.phase_count(id) == 5, "The Desert Cat Empire must be a 25x25 grand building with five building stages")
	_assert(MergeGrand.crew_size(id) == 20 and MergeGrand.crew_size(MergeBoard.SUMMER_ISLAND) == 8 and Economy.MOST_WORKERS >= 20, "20 cats may build the empire, 8 the others")
	for phase: Dictionary in info["phases"]:
		_assert((phase["posts"] as Array).size() == 20 and (phase["depth"] as Texture2D).get_size() == (phase["texture"] as Texture2D).get_size() and (phase["texture"] as Texture2D).get_size() == (info["open"] as Texture2D).get_size(), "Every stage needs 20 posts, and pictures of one size")
		for post in phase["posts"]:
			_assert(int(post[0]) != MergeGrand.CARRY or post.size() == 6, "A carrier needs to know which way it goes")
	var spots: Array = info["spots"]
	_assert(spots.size() == MergeDesert.FROM.size(), "Every spot of the empire needs a way to it")
	for seat in range(spots.size()):
		_assert(MergeDesert.way(0, MergeDesert.FROM[seat]).size() > 1 and absf(spots[seat][0]) < 100.0 and absf(spots[seat][1]) < 100.0, "Spot %d must be inside and reached from the gate" % seat)
	for place in range(MergeDesert.NODES.size()):
		_assert(MergeDesert.way(place, MergeDesert.FROM[MergeDesert.HOTEL]).size() > 0, "Place %d must be joined to the rest" % place)
	for i in range(MergeCustomers.WARDROBE.size()):
		_assert(MergeCustomers.hatted(MergeCustomers.WARDROBE[i], 0).get_size() == Vector2(336, 130), "Hats need frames that are 6 rows taller")
	_assert(MergeCustomers.HEADWEAR.get_size() == Vector2(336, 130 * MergeCustomers.WARDROBE.size() * MergeCustomers.HATS), "Every cat sheet needs every kind of headwear")
	_assert(MergeRings.worn(MergeCustomers.hatted(MergeCustomers.SHEET, 3), 0, true).get_size() == Vector2(336, 130), "A cat with a mask on must be able to swim too")

	SaveManager.set_night(false)
	var plots: Array[Vector2i] = []
	for y in range(4):
		for x in range(4):
			plots.append(Vector2i(x, y))
	SaveManager.set_merge_plots(plots)
	SaveManager.add_cash(100000)
	var at := Vector2i(3, 1)
	var items := {at: id}
	for i in range(10):
		items[Vector2i(4 + i * 2, 29)] = MergeBoard.BUSH
	SaveManager.set_merge_items(items, true, null, null, {at: {"phase": 0, "work": 0.0, "hired": 20}})
	_assert(int(SaveManager.get_grand()[at]["hired"]) == 20, "The save must remember all 20 cats")
	var scene: Node = (ResourceLoader.load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	add_child(scene)
	await get_tree().process_frame
	var board: MergeBoard = scene._board
	var cats := board.get_customers()
	cats.set_process(false)
	var run := func(seconds: float) -> void:
		for i in range(int(seconds / 0.05)):
			cats._spawn_timer = INF
			cats.step(0.05)
	var phases := []
	board.grand_phase_done.connect(func(_id: int, done: int, _p: Vector2) -> void: phases.append(done))
	for phase in range(5):
		run.call(70.0 if phase == 0 else 12.0)
		var state := board.grand_info(at)
		# One may be between two wages: it is paid on the next step.
		_assert(int(state["working"]) + int(state["resting"]) == 20 and int(state["working"]) >= 20 - 1 and int(state["crew"]) == 20, "All 20 cats must be at work in stage %d (got %s)" % [phase + 1, state])
		board._items[at].get_meta("grand")["work"] = MergeGrand.work_for(id, phase) - 20.0
		run.call(3.0)
	_assert(phases == [1, 2, 3, 4, 5] and board.grand_info(at)["open"], "Five stages must open the empire (got %s)" % str(phases))
	_assert(MergeAway.visitor_rate(board, board._items[at]) > 0.0, "The empire must earn while the player is away")

	var pays := []
	cats.paid.connect(func(amount: int, _p: Vector2) -> void: pays.append(amount))
	var hats := {}
	var went_in := false
	var home_with_hat := false
	for i in range(320):
		run.call(1.0)
		for c in cats._customers:
			var s: Sprite2D = c["sprite"]
			if c["state"] == "grand" and c["step"] == "dance" and MergeDesert.DOORS.has(int(c["seat"])) and s.modulate.a == 0.0:
				went_in = true
				_assert(not c.has("hat"), "Cats get something to wear in the shop, not before")
			if c.has("hat"):
				hats[int(c["hat"])] = true
				home_with_hat = home_with_hat or c["state"] == "leave"
				_assert(s.texture is AtlasTexture and s.texture.get_height() == 130, "A cat keeps on what it bought, whatever it does")
	_assert(pays.size() >= 20 and pays.all(func(p: int) -> bool: return p == Economy.GRAND_PAY[id]), "Visitors must pay at the empire (%d did)" % pays.size())
	_assert(went_in and home_with_hat and hats.size() == MergeCustomers.HATS, "Cats must go into shops and walk home in all four kinds of headwear (got %s)" % str(hats.keys()))

	var empire: Sprite2D = board._items[at]
	var life: Dictionary = cats.get_grand()._sites[empire]["life"]
	var steps := {}
	for i in range(3000):
		MergeDesert.update(life, 0.1)
		for shopper: Dictionary in life["shoppers"]:
			steps[shopper["step"]] = true
			_assert(shopper["step"] != "shop" or int(shopper["hat"]) < 0, "The empire's own cats leave the hotel with nothing on")
			_assert(shopper["step"] != "sights" or int(shopper["hat"]) >= 0, "And come out of a shop in something new")
		for s: Sprite2D in life["nodes"]:
			_assert(absf(s.position.x) < 400.0 and s.position.y < 200.0, "The empire's cats must stay inside it")
	_assert(steps.size() == 7, "They must go all the way round (got %s)" % str(steps.keys()))
	board.set_simplify_mode(true)
	_assert((life["nodes"] as Array).all(func(n: CanvasItem) -> bool: return not n.visible), "Simplify Mode must hide the empire's cats")
	board.set_simplify_mode(false)
	_assert((life["nodes"] as Array).all(func(n: CanvasItem) -> bool: return n.visible), "And show them again")

	items.erase(at)
	SaveManager.set_merge_items(items, true)
	run.call(120.0)
	_assert(cats._customers.all(func(c: Dictionary) -> bool: return c["state"] != "grand"), "Nobody may stay behind when the empire is gone")
	scene.queue_free()
	await get_tree().process_frame
	SaveManager.spend_cash(SaveManager.get_cash())
	SaveManager.add_cash(prev_cash)
	SaveManager.set_night(prev_night)
	SaveManager.set_merge_plots(prev_plots)
	SaveManager.set_merge_items(prev_items, true, prev_looks, null, prev_grand)


## The Haunted Cat Manor: 12 cats, five building stages, ghosts at night only, and a costume for everyone who has been there.
func _test_haunted_manor() -> void:
	var prev_items := SaveManager.get_merge_items()
	var prev_looks := SaveManager.get_bush_looks()
	var prev_plots := SaveManager.get_merge_plots()
	var prev_grand := SaveManager.get_grand()
	var prev_cash := SaveManager.get_cash()
	var prev_night := SaveManager.is_night()
	var id := MergeBoard.HAUNTED_MANOR
	var info: Dictionary = MergeGrand.BUILDINGS[id]
	_assert(MergeBoard.is_grand(id) and MergeBoard.item_dims(id) == Vector2i(20, 20) and MergeGrand.phase_count(id) == 5 and MergeGrand.crew_size(id) == 12, "The Haunted Cat Manor must be a 20x20 grand building with five building stages for 12 cats")
	for phase: Dictionary in info["phases"]:
		_assert((phase["posts"] as Array).size() == 12 and (phase["depth"] as Texture2D).get_size() == (phase["texture"] as Texture2D).get_size() and (phase["texture"] as Texture2D).get_size() == (info["open"] as Texture2D).get_size(), "Every stage needs 12 posts, and pictures of one size")
	var spots: Array = info["spots"]
	_assert(spots.size() == MergeManor.FROM.size(), "Every spot of the manor needs a way to it")
	for seat in range(spots.size()):
		_assert(MergeManor.way(0, MergeManor.FROM[seat]).size() > 1 and absf(spots[seat][0]) < 80.0 and absf(spots[seat][1]) < 80.0, "Spot %d must be inside and reached from the gate" % seat)
	for place in range(MergeManor.NODES.size()):
		_assert(MergeManor.way(place, MergeManor.STEPS).size() > 0, "Place %d must be joined to the rest" % place)
	_assert(MergeCustomers.COSTUME_CATS.get_size() == Vector2(336, 130 * MergeCustomers.WARDROBE.size() * MergeCustomers.COSTUMES), "Every cat sheet needs every costume")
	var last := MergeCustomers.hatted(MergeCustomers.FUN, MergeManor.BANDAGE) as AtlasTexture
	_assert(last.atlas == MergeCustomers.COSTUME_CATS and last.region.end == MergeCustomers.COSTUME_CATS.get_size() and (MergeCustomers.hatted(MergeCustomers.FUN, 3) as AtlasTexture).atlas == MergeCustomers.HEADWEAR, "The last costume must be the end of its sheet, and hats come from their own")

	SaveManager.set_night(false)
	var plots: Array[Vector2i] = []
	for y in range(3):
		for x in range(3):
			plots.append(Vector2i(x, y))
	SaveManager.set_merge_plots(plots)
	SaveManager.add_cash(100000)
	var at := Vector2i(2, 1)
	var items := {at: id}
	for i in range(10):
		items[Vector2i(2 + i * 2, 23)] = MergeBoard.BUSH
	SaveManager.set_merge_items(items, true, null, null, {at: {"phase": 0, "work": 0.0, "hired": 12}})
	var scene: Node = (ResourceLoader.load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	add_child(scene)
	await get_tree().process_frame
	var board: MergeBoard = scene._board
	var cats := board.get_customers()
	cats.set_process(false)
	var run := func(seconds: float) -> void:
		for i in range(int(seconds / 0.05)):
			cats._spawn_timer = INF
			cats.step(0.05)
	var phases := []
	board.grand_phase_done.connect(func(_id: int, done: int, _p: Vector2) -> void: phases.append(done))
	for phase in range(5):
		run.call(50.0 if phase == 0 else 12.0)
		var state := board.grand_info(at)
		# One may be between two wages: it is paid on the next step.
		_assert(int(state["working"]) + int(state["resting"]) == 12 and int(state["working"]) >= 12 - 1 and int(state["crew"]) == 12, "All 12 cats must be at work in stage %d (got %s)" % [phase + 1, state])
		board._items[at].get_meta("grand")["work"] = MergeGrand.work_for(id, phase) - 12.0
		run.call(3.0)
	_assert(phases == [1, 2, 3, 4, 5] and board.grand_info(at)["open"], "Five stages must open the manor (got %s)" % str(phases))

	var pays := []
	cats.paid.connect(func(amount: int, _p: Vector2) -> void: pays.append(amount))
	var worn := {}
	var went_in := false
	var home := {}
	for i in range(320):
		run.call(1.0)
		for c in cats._customers:
			var s: Sprite2D = c["sprite"]
			if c["state"] == "grand" and c["step"] == "dance" and MergeManor.DOORS.has(int(c["seat"])) and s.modulate.a == 0.0:
				went_in = true
			if c["state"] == "grand" and c["step"] == "walk":
				_assert(not c.has("hat"), "Cats get their costume at the manor, not before")
			if c["state"] == "grand" and c["step"] == "back":
				_assert(int(c.get("hat", -1)) >= MergeCustomers.HATS, "Everyone must leave the manor in costume")
			if c.has("hat"):
				worn[int(c["hat"])] = true
				if c["state"] == "leave":
					home[int(c["hat"])] = true
				_assert(s.texture is AtlasTexture and (s.texture as AtlasTexture).atlas == MergeCustomers.COSTUME_CATS, "A cat keeps its costume on, whatever it does")
	_assert(pays.size() >= 20 and pays.all(func(p: int) -> bool: return p == Economy.GRAND_PAY[id]), "Visitors must pay at the manor (%d did)" % pays.size())
	_assert(went_in and worn.size() == 3 and home.size() == 3, "Cats must go in and walk home in all three costumes (got %s, %s)" % [worn.keys(), home.keys()])
	var fez := {"hat": 2}
	MergeManor._dress(fez)
	_assert(int(fez["hat"]) >= MergeCustomers.HATS, "A costume goes on instead of a hat from the desert")

	var life: Dictionary = cats.get_grand()._sites[board._items[at]]["life"]
	var shown := func(who: String) -> bool: return (life[who] as Array).all(func(n: CanvasItem) -> bool: return n.visible)
	var hidden := func(who: String) -> bool: return (life[who] as Array).all(func(n: CanvasItem) -> bool: return not n.visible)
	_assert(shown.call("day") and hidden.call("ghosts") and hidden.call("dancers"), "No ghosts by day")
	var steps := {}
	for i in range(3000):
		MergeManor.update(life, 0.1, i >= 1500)
		for guest: Dictionary in life["guests"]:
			steps[guest["step"]] = true
		for s: Sprite2D in life["nodes"]:
			_assert(absf(s.position.x) < 320.0 and s.position.y < 160.0, "The manor's cats must stay inside it")
	_assert(shown.call("ghosts") and shown.call("dancers") and shown.call("walkers") and hidden.call("day"), "The ghosts and the party come at night")
	_assert(steps.size() == 5, "The guests must go all the way round (got %s)" % str(steps.keys()))
	board.set_simplify_mode(true)
	_assert(hidden.call("nodes"), "Simplify Mode must hide the manor's cats")
	board.set_simplify_mode(false)
	_assert(shown.call("walkers"), "And show them again")
	scene._on_item_tapped(id, Vector2(300, 400), at)
	_assert(scene._manor_modal._is_open and (scene._manor_modal._buttons as Dictionary).is_empty() and scene._manor_modal._subtitle_label.text.contains(Loc.t("merge.lantern_shop_2")) and scene._manor_modal._subtitle_label.text.contains(Loc.t("merge.hedge_maze_2")) and scene._manor_modal._subtitle_label.text.contains(Loc.t("merge.pub_2")), "A tap on the open manor must say which buildings have its mini-games")

	items.erase(at)
	SaveManager.set_merge_items(items, true)
	run.call(120.0)
	_assert(cats._customers.all(func(c: Dictionary) -> bool: return c["state"] != "grand"), "Nobody may stay behind when the manor is gone")
	scene.queue_free()
	await get_tree().process_frame
	SaveManager.spend_cash(SaveManager.get_cash())
	SaveManager.add_cash(prev_cash)
	SaveManager.set_night(prev_night)
	SaveManager.set_merge_plots(prev_plots)
	SaveManager.set_merge_items(prev_items, true, prev_looks, null, prev_grand)


## The Ancient Castle: 12 cats, two building stages, guards in helmets all the way up, and visitors who step through the portal.
func _test_ancient_castle() -> void:
	var prev_items := SaveManager.get_merge_items()
	var prev_looks := SaveManager.get_bush_looks()
	var prev_plots := SaveManager.get_merge_plots()
	var prev_grand := SaveManager.get_grand()
	var prev_cash := SaveManager.get_cash()
	var id := MergeBoard.ANCIENT_CASTLE
	var info: Dictionary = MergeGrand.BUILDINGS[id]
	_assert(MergeBoard.is_grand(id) and MergeBoard.item_dims(id) == Vector2i(20, 20) and MergeGrand.phase_count(id) == 2 and MergeGrand.crew_size(id) == 12, "The Ancient Castle must be a 20x20 grand building with two building stages for 12 cats")
	for phase: Dictionary in info["phases"]:
		_assert((phase["posts"] as Array).size() == 12 and (phase["depth"] as Texture2D).get_size() == (phase["texture"] as Texture2D).get_size() and (phase["texture"] as Texture2D).get_size() == (info["open"] as Texture2D).get_size(), "Every stage needs 12 posts, and pictures of one size")
	_assert(MergeCastle.HELMETS.get_size() == Vector2(336, 130 * MergeCastle.ARMOURY.size() * 3), "Every helmet needs every sheet")
	_assert((MergeCastle.helmeted(MergeCustomers.FUN, MergeCastle.IRON_HAT) as AtlasTexture).region.end == MergeCastle.HELMETS.get_size(), "The last helmet must be the end of its sheet")
	_assert(MergeCastle.FIRE.get_size() == Vector2(21 * MergeCastle.FIRE_FRAMES, 34 * MergeCastle.FIRE_SIZES) and MergeCastle.SWIRL.get_width() % MergeCastle.SWIRL_FRAMES == 0, "The fire and the portal must fit their frames")
	var spots: Array = info["spots"]
	for seat in range(spots.size()):
		_assert(absf(spots[seat][0]) < 80.0 and absf(spots[seat][1]) < 80.0 and MergeCastle.TOURS.has(seat) != bool(spots[seat][3]), "Spot %d must be inside, and its cat either goes in or sits down" % seat)

	var plots: Array[Vector2i] = []
	for y in range(3):
		for x in range(3):
			plots.append(Vector2i(x, y))
	SaveManager.set_merge_plots(plots)
	SaveManager.add_cash(100000)
	var at := Vector2i(2, 1)
	var items := {at: id}
	for i in range(10):
		items[Vector2i(2 + i * 2, 23)] = MergeBoard.BUSH
	SaveManager.set_merge_items(items, true, null, null, {at: {"phase": 0, "work": 0.0, "hired": 12}})
	var scene: Node = (ResourceLoader.load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	add_child(scene)
	await get_tree().process_frame
	var board: MergeBoard = scene._board
	var cats := board.get_customers()
	cats.set_process(false)
	var run := func(seconds: float) -> void:
		for i in range(int(seconds / 0.05)):
			cats._spawn_timer = INF
			cats.step(0.05)
	var phases := []
	board.grand_phase_done.connect(func(_id: int, done: int, _p: Vector2) -> void: phases.append(done))
	for phase in range(2):
		run.call(50.0 if phase == 0 else 15.0)
		var state := board.grand_info(at)
		# One may be between two wages: it is paid on the next step.
		_assert(int(state["working"]) + int(state["resting"]) == 12 and int(state["working"]) >= 12 - 1 and int(state["crew"]) == 12, "All 12 cats must be at work in stage %d (got %s)" % [phase + 1, state])
		board._items[at].get_meta("grand")["work"] = MergeGrand.work_for(id, phase) - 12.0
		run.call(3.0)
	_assert(phases == [1, 2] and board.grand_info(at)["open"], "Two stages must open the castle (got %s)" % str(phases))

	var pays := []
	cats.paid.connect(func(amount: int, _p: Vector2) -> void: pays.append(amount))
	var through := {}
	var sat := false
	for i in range(320):
		run.call(1.0)
		for c in cats._customers:
			var s: Sprite2D = c["sprite"]
			if c["state"] == "grand" and c["step"] == "dance":
				var tour: Variant = MergeCastle.TOURS.get(int(c["seat"]))
				if tour == null:
					sat = true
				elif s.modulate.a == 0.0 and s.position.distance_to(MergeCastle._at((tour as Array)[-1])) < 1.5:
					through["portal" if tour == MergeCastle.TO_PORTAL else "door"] = true
			elif c["state"] != "grand":
				_assert(s.modulate.a > 0.0, "Nobody may stay out of sight after a visit")
	_assert(pays.size() >= 20 and pays.all(func(p: int) -> bool: return p == Economy.GRAND_PAY[id]), "Visitors must pay at the castle (%d did)" % pays.size())
	_assert(through.size() == 2 and sat, "Visitors must go through the portal, in at the door, and sit outside (got %s, %s)" % [through.keys(), sat])

	var life: Dictionary = cats.get_grand()._sites[board._items[at]]["life"]
	var heights := {}
	for i in range(1500):
		MergeCastle.update(life, 0.1)
		for s: Sprite2D in life["guards"] + life["posts"]:
			_assert((s.texture as AtlasTexture).atlas == MergeCastle.HELMETS, "The guards must keep their helmets on")
		for s: Sprite2D in life["nodes"]:
			_assert(absf(s.position.x) < 320.0 and s.position.y < 160.0, "The castle's cats and lights must stay inside it")
	for guard: Array in MergeCastle.GUARDS:
		heights[(guard[2] as Vector3).z] = true
	_assert(heights.size() >= 5, "There must be guards on every storey")
	board.set_simplify_mode(true)
	_assert((life["nodes"] as Array).all(func(n: CanvasItem) -> bool: return not n.visible), "Simplify Mode must hide the castle's cats and flames")
	board.set_simplify_mode(false)
	_assert((life["nodes"] as Array).all(func(n: CanvasItem) -> bool: return n.visible), "And show them again")
	scene._on_item_tapped(id, Vector2(300, 400), at)
	_assert(scene._castle_modal._is_open and scene._castle_modal._title_label.text == Loc.t("merge.castle") and scene._castle_modal._info_label.text.contains(Loc.t("grand.show_castle")), "A tap on the open castle must say what's on")

	items.erase(at)
	SaveManager.set_merge_items(items, true)
	run.call(120.0)
	_assert(cats._customers.all(func(c: Dictionary) -> bool: return c["state"] != "grand"), "Nobody may stay behind when the castle is gone")
	scene.queue_free()
	await get_tree().process_frame
	SaveManager.spend_cash(SaveManager.get_cash())
	SaveManager.add_cash(prev_cash)
	SaveManager.set_merge_plots(prev_plots)
	SaveManager.set_merge_items(prev_items, true, prev_looks, null, prev_grand)


## The Grand Summer Tournament: 20 cats, two building stages, three sports by day and a ceremony by night, and visitors who
## come out of the gate, the tent and the juice stands in hats and sunglasses.
func _test_summer_tournament() -> void:
	var prev_items := SaveManager.get_merge_items()
	var prev_looks := SaveManager.get_bush_looks()
	var prev_plots := SaveManager.get_merge_plots()
	var prev_grand := SaveManager.get_grand()
	var prev_cash := SaveManager.get_cash()
	var id := MergeBoard.SUMMER_TOURNAMENT
	var info: Dictionary = MergeGrand.BUILDINGS[id]
	_assert(MergeBoard.is_grand(id) and MergeBoard.item_dims(id) == Vector2i(25, 25) and MergeGrand.phase_count(id) == 2 and MergeGrand.crew_size(id) == 20, "The Grand Summer Tournament must be a 25x25 grand building with two building stages for 20 cats")
	for phase: Dictionary in info["phases"]:
		_assert((phase["posts"] as Array).size() == 20 and (phase["depth"] as Texture2D).get_size() == (phase["texture"] as Texture2D).get_size() and (phase["texture"] as Texture2D).get_size() == (info["open"] as Texture2D).get_size(), "Every stage needs 20 posts, and pictures of one size")
	for map in MergeTournament.DEPTHS:
		_assert(map.get_size() == (info["open"] as Texture2D).get_size(), "Every sport needs a depth picture of the whole building")
	_assert(MergeTournament.ATHLETES.get_size() == Vector2(24 * MergeTournament.ATHLETE_COLUMNS, 26 * MergeTournament.ATHLETE_ROWS) and MergeTournament.GUESTS.get_size() == Vector2(24 * MergeTournament.GUEST_COLUMNS, 26 * MergeTournament.GUEST_ROWS), "The cats must fit their frames")
	_assert((MergeCustomers.hatted(MergeCustomers.FUN, MergeCustomers.SUMMER_HAT + MergeCustomers.SUMMER_HATS - 1) as AtlasTexture).region.end == MergeCustomers.SUMMER_CATS.get_size(), "The last summer hat must be the end of its sheet")
	for i in range(48):  # The ring is closed and keeps to its building.
		var a := MergeTournament.ring(MergeTournament.ROUND * float(i) / 48.0, -5.0)
		var b := MergeTournament.ring(MergeTournament.ROUND * float(i + 1) / 48.0, -5.0)
		_assert(a.distance_to(b) < 11.0 and absf(a.x) < 100.0 and absf(a.y) < 100.0, "The track must go round without a gap (at %d)" % i)

	var plots: Array[Vector2i] = []
	for y in range(4):
		for x in range(4):
			plots.append(Vector2i(x, y))
	SaveManager.set_merge_plots(plots)
	SaveManager.add_cash(100000)
	var at := Vector2i(3, 2)
	var items := {at: id}
	for i in range(12):
		items[Vector2i(3 + i * 2, 29)] = MergeBoard.BUSH
	SaveManager.set_merge_items(items, true, null, null, {at: {"phase": 0, "work": 0.0, "hired": 20}})
	var scene: Node = (ResourceLoader.load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	add_child(scene)
	await get_tree().process_frame
	var board: MergeBoard = scene._board
	var cats := board.get_customers()
	cats.set_process(false)
	var run := func(seconds: float) -> void:
		for i in range(int(seconds / 0.05)):
			cats._spawn_timer = INF
			cats.step(0.05)
	var phases := []
	board.grand_phase_done.connect(func(_id: int, done: int, _p: Vector2) -> void: phases.append(done))
	for phase in range(2):
		run.call(100.0 if phase == 0 else 50.0)
		var state := board.grand_info(at)
		# One may be between two wages: it is paid on the next step.
		_assert(int(state["working"]) + int(state["resting"]) == 20 and int(state["working"]) >= 20 - 1 and int(state["crew"]) == 20, "All 20 cats must be at work in stage %d (got %s)" % [phase + 1, state])
		board._items[at].get_meta("grand")["work"] = MergeGrand.work_for(id, phase) - 20.0
		run.call(3.0)
	_assert(phases == [1, 2] and board.grand_info(at)["open"], "Two stages must open the stadium (got %s)" % str(phases))

	var pays := []
	cats.paid.connect(func(amount: int, _p: Vector2) -> void: pays.append(amount))
	var seen := {}
	var dressed := false
	for i in range(320):
		run.call(1.0)
		for c in cats._customers:
			if c["state"] == "grand" and c["step"] == "dance":
				var seat := int(c["seat"])
				seen["door" if MergeTournament.DOORS.has(seat) else "juice" if MergeTournament.COUNTERS.has(seat) else "sand"] = true
			elif c["state"] != "grand":
				_assert(c.get("worker", false) or (c["sprite"] as Sprite2D).modulate.a > 0.0, "Nobody may stay out of sight after a visit")
				dressed = dressed or int(c.get("hat", -1)) >= MergeCustomers.SUMMER_HAT
	_assert(pays.size() >= 20 and pays.all(func(p: int) -> bool: return p == Economy.GRAND_PAY[id]), "Visitors must pay at the tournament (%d did)" % pays.size())
	_assert(seen.size() == 3 and dressed, "Visitors must go to the gate, the tent, the juice stands and the sand, and go home in a hat (got %s, %s)" % [seen.keys(), dressed])

	var item: Sprite2D = board._items[at]
	var life: Dictionary = cats.get_grand()._sites[item]["life"]
	var shows := {}
	for dark in [false, true]:
		for i in range(700):
			MergeTournament.update(life, 0.1, dark)
			shows[life["show"]] = true
			_assert(item.get_meta("depth_map") == MergeTournament.DEPTHS[life["show"]], "What is played must hide what's behind it")
			for s: Sprite2D in life["moving"]:
				_assert(not s.visible or (absf(s.position.x) < 400.0 and s.position.y < 200.0), "The cats must stay inside the tournament")
		_assert((life["beams"] as CanvasItem).visible == dark and (life["volley"][0] as CanvasItem).visible != dark, "The lights and the ceremony are for the night, volleyball for the day")
	_assert(shows.size() == 4, "All three sports and the ceremony must come round (got %s)" % [shows.keys()])
	board.set_simplify_mode(true)
	_assert((life["nodes"] as Array).all(func(n: CanvasItem) -> bool: return not n.visible), "Simplify Mode must hide everyone at the tournament")
	board.set_simplify_mode(false)
	run.call(0.1)
	_assert((life["crowds"] as Array).all(func(n: CanvasItem) -> bool: return n.visible) and not (life["beams"] as CanvasItem).visible, "And show who is on again")
	scene._on_item_tapped(id, Vector2(300, 400), at)
	_assert(scene._tournament_modal._is_open and scene._tournament_modal._title_label.text == Loc.t("merge.tournament") and scene._tournament_modal._info_label.text.contains(Loc.t("grand.show_tournament")), "A tap on the open stadium must say what's on")
	_assert(FestivalModal.GAMES[id] == [GameMode.Mode.FRENZY] and FestivalModal.picture(GameMode.Mode.FRENZY).get_size() == FestivalModal.PICTURE and scene._tournament_modal.get_play_button(GameMode.Mode.FRENZY).is_visible_in_tree(), "The stadium's menu must offer Frenzy")
	_assert(scene._tournament_modal.play_pressed.is_connected(scene.launch_minigame) and QuickPlayModal.scene_for(GameMode.Mode.FRENZY) == SceneManager.GAME_SCENE, "Its Play button must start Frenzy")
	_assert(not QuickPlayModal.owns_line(MergeBoard.JUICE_STAND) and QuickPlayModal.is_unlocked(GameMode.Mode.FRENZY) and not QuickPlayModal.is_unlocked(GameMode.Mode.NORMAL), "An open stadium must open Frenzy in Quick Play, without a Juice Stand")
	_assert(DailyMissions._open_games([]).has(GameMode.Mode.FRENZY), "And missions may ask for it")

	items.erase(at)
	SaveManager.set_merge_items(items, true)
	run.call(120.0)
	_assert(cats._customers.all(func(c: Dictionary) -> bool: return c["state"] != "grand"), "Nobody may stay behind when the stadium is gone")
	scene.queue_free()
	await get_tree().process_frame
	SaveManager.spend_cash(SaveManager.get_cash())
	SaveManager.add_cash(prev_cash)
	SaveManager.set_merge_plots(prev_plots)
	SaveManager.set_merge_items(prev_items, true, prev_looks, null, prev_grand)


func _test_grand_building() -> void:
	var prev_items := SaveManager.get_merge_items()
	var prev_looks := SaveManager.get_bush_looks()
	var prev_plots := SaveManager.get_merge_plots()
	var prev_grand := SaveManager.get_grand()
	var prev_cash := SaveManager.get_cash()
	# No sand left over from another test: a cat could dig up a ruby right where the site is moved to.
	var prev_lands := SaveManager.get_land_looks()
	for plot: Vector2i in prev_lands:
		SaveManager.set_land_look(plot, MergeBoard.Land.SPRING)
	var id := MergeBoard.FESTIVAL
	_assert(MergeBoard.is_grand(id) and MergeBoard.footprint(Vector2i.ZERO, id).size() == 64 and MergeBoard.is_max_tier(id), "The Cat Music Festival must be a single-tier 8x8 grand building")
	_assert(Economy.STORE_ITEMS.has(id) and Economy.store_tab_of(id) == 0 and Economy.item_price(id) > 0, "The Store must sell the Cat Music Festival with the production items")
	for grand_id in MergeGrand.BUILDINGS.keys():
		var info: Dictionary = MergeGrand.BUILDINGS[grand_id]
		_assert((Economy.GRAND_WORK[grand_id] as Array).size() == (info["phases"] as Array).size() and Economy.GRAND_PAY.has(grand_id), "Grand building %d must have work for each phase, and a pay" % grand_id)
		for phase in info["phases"]:
			_assert((phase["posts"] as Array).size() == MergeGrand.crew_size(grand_id), "Every phase must have a post for each worker")
		for stage in range(MergeGrand.phase_count(grand_id) + 1):
			_assert(MergeBoard.item_texture(grand_id, stage).get_width() == (MergeBoard.item_dims(grand_id).x + MergeBoard.item_dims(grand_id).y) * 16, "Grand building pictures must be as wide as the footprint")

	SaveManager.spend_cash(SaveManager.get_cash())
	SaveManager.set_merge_plots([Vector2i.ZERO, Vector2i(1, 0), Vector2i(0, 1)] as Array[Vector2i])
	SaveManager.set_merge_items({Vector2i(1, 9): MergeBoard.BUSH}, true)
	SettingsModal.show_tester_tools = true
	var scene: Node = (ResourceLoader.load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	add_child(scene)
	SettingsModal.show_tester_tools = SettingsModal.SHOW_TESTER_TOOLS
	await get_tree().process_frame
	var board: MergeBoard = scene._board
	var cats := board.get_customers()
	cats.set_process(false)
	var at := Vector2i.ZERO
	SaveManager.add_to_stash(id)
	var center: Vector2 = board.get_global_transform_with_canvas() * board.footprint_center(at, id)
	board.begin_stash_drag(id, center)
	_assert(scene.drop_stash_item(id, center) and scene._grand_modal.is_open(), "Putting a grand building down must offer to hire cats")
	var run := func(seconds: float) -> void:
		for i in range(int(seconds / 0.05)):
			cats.step(0.05)
	run.call(5.0)
	_assert(board.grand_info(at)["phase"] == 0 and board.grand_info(at)["working"] == 0 and cats.count() <= 1, "Nobody must work before being hired")

	var bar: Node2D = cats.get_grand()._sites[board._items[at]]["bar"]
	_assert(bar.get_parent() == board and bar.z_index == 0, "The progress board must stay under the menus")
	# Hired without cash: they come, sit down and wait. With cash they start; one coin short, one waits.
	for i in range(10):
		scene._grand_modal._change_workers(1)
	_assert(board.grand_info(at)["hired"] == 8, "At most 8 cats may work at a time")
	var waited := 0
	while waited < 90 and board.grand_info(at)["resting"] < 8:
		run.call(1.0)
		waited += 1
	_assert(board.grand_info(at)["resting"] == 8 and board.grand_info(at)["work"] == 0.0, "Without cash all 8 cats must wait at the site without working")
	SaveManager.add_cash(7 * Economy.WORKER_WAGE + 1)
	run.call(0.1)
	_assert(board.grand_info(at)["working"] == 7 and board.grand_info(at)["resting"] == 1 and SaveManager.get_cash() == 1, "Only as many cats as can be paid may work")
	run.call(Economy.WAGE_TIME + 1.0)
	_assert(is_equal_approx(board.grand_info(at)["work"], 7.0 * Economy.WAGE_TIME) and board.grand_info(at)["working"] == 0, "Work must stop when the paid time is up (got %f)" % board.grand_info(at)["work"])

	# More cats, more work, for the same wage per cat.
	SaveManager.add_cash(10000)
	var speeds: Array[float] = []
	for n in [8, 2]:
		board.set_workers(at, n)
		run.call(2.0)
		var before := float(board.grand_info(at)["work"])
		run.call(20.0)
		speeds.append((float(board.grand_info(at)["work"]) - before) / 20.0)
	_assert(absf(speeds[0] - 8.0) < 0.1 and absf(speeds[1] - 2.0) < 0.1, "Each cat must add its share of work (got %s)" % str(speeds))

	# Progress is saved, and goes along when the site is moved.
	board.set_workers(at, 8)
	SaveManager._load()
	var saved: Dictionary = SaveManager.get_grand().get(at, {})
	_assert(saved.get("hired", -1) == 8 and float(saved.get("work", 0.0)) > 100.0, "A site's progress must be saved")
	var to := Vector2i(8, 0)
	var site: Sprite2D = board._items[at]
	board._drag_item = site
	board._drag_from = at
	board._drop(board.footprint_center(to, id))
	_assert(SaveManager.get_grand().has(to) and not SaveManager.get_grand().has(at) and float(SaveManager.get_grand()[to]["work"]) > 100.0, "Progress must move with the site")
	await get_tree().create_timer(0.2).timeout
	at = to

	# Through the phases until it opens.
	var phases := []
	board.grand_phase_done.connect(func(_id: int, done: int, _p: Vector2) -> void: phases.append(done))
	for phase in range(2):
		board._items[at].get_meta("grand")["work"] = MergeGrand.work_for(id, phase) - 20.0
		run.call(25.0)
	_assert(phases == [1, 2] and board.grand_info(at)["open"], "Both phases must finish and open the building (got %s)" % str(phases))
	_assert(SaveManager.get_grand()[at]["phase"] == 2 and MergeGrand.any_open(), "An open building must be saved as open")
	run.call(60.0)
	_assert(cats._customers.all(func(c: Dictionary) -> bool: return not c.get("worker", false)), "The workers must go home once it's open")

	# Open: no more wages, visitors pay, and the show changes.
	var pays := []
	cats.paid.connect(func(amount: int, _p: Vector2) -> void: pays.append(amount))
	var cash := SaveManager.get_cash()
	var shows := {}
	for i in range(120):
		run.call(1.0)
		shows[board.grand_info(at)["show"]] = true
	_assert(pays.size() >= 10 and pays.all(func(p: int) -> bool: return p == Economy.GRAND_PAY[id]), "Visitors must pay at the festival (%d did)" % pays.size())
	_assert(SaveManager.get_cash() == cash + pays.size() * int(Economy.GRAND_PAY[id]), "An open building must only earn")
	_assert(shows.size() >= 2, "The show must change")
	var open_site: Sprite2D = board._items[at]
	var last := -1000.0
	for child in open_site.get_children():
		_assert(float(child.get_meta("depth", 0.0)) >= last, "Cats at the festival must be drawn back to front")
		last = float(child.get_meta("depth", 0.0))
	await get_tree().process_frame  # The bands of earlier shows are gone now.
	board.set_simplify_mode(true)
	run.call(1.0)
	_assert(open_site.get_children().all(func(n: Node) -> bool: return not (n as CanvasItem).visible), "Simplify Mode must hide the show")
	board.set_simplify_mode(false)

	# Sweeping over it looks around; it only lifts when held first.
	board.set_view_base(Vector2(360, 640), 1.0)
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	press.position = board.get_global_transform_with_canvas() * board.footprint_center(at, id)
	var drag := InputEventMouseMotion.new()
	drag.position = press.position + Vector2(40, 0)
	board._unhandled_input(press)
	board._unhandled_input(drag)
	_assert(board._panning and board._drag_item == null, "A quick drag on a grand building must pan the view")
	board._panning = false
	board._unhandled_input(press)
	board._press_time -= MergeBoard.GRAND_HOLD
	board._unhandled_input(drag)
	_assert(board._drag_item == open_site, "Held first, a grand building must lift")
	board._cancel_drag()

	# The tester button in Settings opens every site at once, for free, whatever the phase.
	var spots := [Vector2i(0, 0), Vector2i(8, 0)]
	SaveManager.set_merge_items({}, true)  # The old one at the same place would stay.
	await get_tree().process_frame
	SaveManager.set_merge_items({spots[0]: id, spots[1]: id}, true, null, null, {spots[0]: {"phase": 1, "work": 5.0, "hired": 2}})
	await get_tree().process_frame
	run.call(15.0)
	_assert(cats._customers.any(func(c: Dictionary) -> bool: return c.get("worker", false)), "Cats must be on their way to the site")
	var tester: SettingsModal = scene._settings_modal
	tester.open()
	_assert(not tester._tester_build_button.disabled, "The tester button must work while something is being built")
	phases.clear()
	cash = SaveManager.get_cash()
	tester._tester_build_button.pressed.emit()
	_assert(phases == [2, 2] and spots.all(func(c: Vector2i) -> bool: return board.grand_info(c)["open"]), "The tester button must open every site (got %s)" % str(phases))
	_assert(SaveManager.get_cash() == cash and not tester.is_open() and not MergeGrand.any_unfinished(), "Finishing at once must be free, saved, and close Settings")
	run.call(60.0)
	_assert(cats._customers.all(func(c: Dictionary) -> bool: return not c.get("worker", false)), "The workers must go home after finishing at once")
	await get_tree().create_timer(0.5).timeout
	tester.open()
	_assert(tester._tester_build_button.disabled, "The tester button must be off with nothing to build")
	tester.close()

	# Gone: its visitors go with it, and so does its progress.
	SaveManager.set_merge_items({Vector2i(1, 9): MergeBoard.BUSH}, true)
	await get_tree().process_frame
	run.call(1.0)
	_assert(SaveManager.get_grand().is_empty() and cats.get_grand()._sites.is_empty(), "A removed building must leave nothing behind")

	scene.queue_free()
	SaveManager.spend_cash(SaveManager.get_cash())
	SaveManager.add_cash(prev_cash)
	SaveManager.set_merge_plots(prev_plots)
	SaveManager.set_merge_items(prev_items, true, prev_looks, {}, prev_grand)
	await get_tree().process_frame
	for plot: Vector2i in prev_lands:
		SaveManager.set_land_look(plot, int(prev_lands[plot]))


func _festival_scene(mode: int) -> FestivalGame:
	var scene: FestivalGame = (load(MergeBoard.challenge_scene(mode)) as PackedScene).instantiate()
	scene.set_meta("instant", true)
	get_tree().root.add_child(scene)
	return scene


## The Cat Music Festival's three mini-games (scripts/festival, scenes/festival) and the popup that
## opens them.
func _test_reward_balance() -> void:
	# What a shop's seats bring in at most: every merge has to beat the two items that went into it.
	var worth := func(id: int) -> float: return MergeCustomers.pay_for(id) * MergeCustomers.seats_for(id).size()
	for id in [MergeBoard.JUICE_STAND, MergeBoard.JUICE_STAND + 1, MergeBoard.JUICE_STAND + 2, MergeBoard.JUICE_STAND + 3, MergeBoard.JUICE_STAND + 4, MergeBoard.DOJO, MergeBoard.FRUIT_SHOP, MergeBoard.FRUIT_SHOP + 1]:
		_assert(worth.call(id + 1) > 2.0 * worth.call(id), "Merging two of item %d must not lower the income" % id)

	# Rewards grow with the island's best income, and stay as they were on a new one.
	var prev_income: float = SaveManager._best_income
	SaveManager._best_income = 0.0
	_assert(Economy.cash_for_run(500) == 110 and Economy.mission_cash(60) == 60 and DailyMissions.cash_goal(45) == 45, "A new island must get the plain rewards")
	SaveManager.note_income(300.7)
	SaveManager.note_income(20.0)
	_assert(SaveManager.get_best_income() == 300.0, "Only the best income may count, in whole cash")
	_assert(Economy.cash_for_run(500) == 330 and Economy.mission_cash(60) == 180 and DailyMissions.cash_goal(45) == 900, "Rewards and cash missions must grow with the island")
	SaveManager.note_income(1.0e6)
	_assert(is_equal_approx(Economy.reward_scale(), Economy.REWARD_SCALE_MOST), "Rewards must stop growing at some point")
	_assert(SaveManager.parse_save(SaveManager.export_save()).get_value(SaveManager.SECTION_MERGE, SaveManager.KEY_BEST_INCOME) == 1.0e6, "The best income must be in the cloud save")
	SaveManager._best_income = prev_income

	# Support items and decorations help every shop but the grand buildings, up to a point.
	var prev_items := SaveManager.get_merge_items()
	var cafe := Vector2i(2, 2)
	SaveManager.set_merge_items({cafe: MergeBoard.CAFE, Vector2i(1, 2): MergeBoard.CHERRY, Vector2i(1, 3): MergeBoard.TOILET, Vector2i(5, 2): MergeBoard.BENCH}, true)
	var scene: Node = (ResourceLoader.load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	add_child(scene)
	await get_tree().create_timer(0.3).timeout
	var board: MergeBoard = scene._board
	var beauty := Economy.beauty_bonus(int(Economy.DECOR_BEAUTY[MergeBoard.BENCH]))
	_assert(is_equal_approx(board.juice_multiplier(cafe), 1.0 + Economy.CHERRY_JUICE_BONUS + beauty), "A cherry tree and a bench must raise what a café earns")
	_assert(is_equal_approx(board.stand_draw(cafe), 1.0 + Economy.TOILET_CUSTOMER_BONUS + beauty), "A toilet must bring a café customers")
	_assert(board.stands_beautified(Vector2i(5, 2)) == 1, "A bench must count the café it makes prettier")
	_assert(not MergeBoard.support_helps(MergeBoard.CHERRY, MergeBoard.FESTIVAL) and MergeBoard.support_helps(MergeBoard.LUCKY_CAT, MergeBoard.FESTIVAL), "Grand buildings only take the cat furniture")
	SaveManager.set_merge_items({cafe: MergeBoard.CAFE, Vector2i(1, 1): MergeBoard.CHERRY, Vector2i(1, 2): MergeBoard.CHERRY, Vector2i(1, 3): MergeBoard.CHERRY, Vector2i(1, 4): MergeBoard.CHERRY}, true)
	await get_tree().process_frame
	_assert(is_equal_approx(board.juice_multiplier(cafe), 1.0 + Economy.SUPPORT_MAX_BONUS), "Many cherry trees must stop at the limit")
	scene.queue_free()
	SaveManager.set_merge_items(prev_items, true)
	await get_tree().process_frame


## The island earns and builds on while it isn't on screen: during mini-games and with the game closed.
func _test_away_earnings() -> void:
	var prev_items := SaveManager.get_merge_items()
	var prev_looks := SaveManager.get_bush_looks()
	var prev_plots := SaveManager.get_merge_plots()
	var prev_grand := SaveManager.get_grand()
	var prev_cash := SaveManager.get_cash()
	var prev_started := SaveManager.is_merge_started()
	SaveManager._merge_started = true
	SaveManager._forget_away_time()

	# How time is counted.
	SaveManager.add_away_time(10.0, 60.0)
	SaveManager.add_away_time(5.0, -500.0)
	_assert(SaveManager.get_away_played() == 15.0 and SaveManager.get_away_offline() == 60.0, "Time away must add up, and a clock set back must count for nothing")
	SaveManager.add_away_time(0.0, 1.0e9)
	_assert(SaveManager.get_away_offline() == Economy.AWAY_LIMIT, "Time with the game closed must stop at the limit")
	SaveManager.settle_away(0)
	_assert(SaveManager.get_away_played() == 0.0 and SaveManager.get_away_offline() == 0.0, "Paid time must be gone")
	var stamp := int(SaveManager._config.get_value(SaveManager.SECTION_CLOUD, SaveManager.KEY_SEEN_AT, 0))
	_assert(stamp > 0, "A save must know when it was made")
	SaveManager._load_away_time(stamp + 600)
	_assert(SaveManager.get_away_offline() == 600.0, "The time since the last save must count at launch")
	SaveManager._save()
	SaveManager._load_away_time(int(SaveManager._config.get_value(SaveManager.SECTION_CLOUD, SaveManager.KEY_SEEN_AT)))
	_assert(SaveManager.get_away_offline() == 600.0, "Launching again before the island opens must not count the time twice")
	SaveManager._forget_away_time()
	SaveManager._save()
	SaveManager._load_away_time(stamp - 5000)
	_assert(SaveManager.get_away_offline() == 0.0, "A clock set back must pay nothing")
	SaveManager._config.erase_section_key(SaveManager.SECTION_CLOUD, SaveManager.KEY_SEEN_AT)
	SaveManager._load_away_time(stamp + 5000)
	_assert(SaveManager.get_away_offline() == 0.0, "The first launch of an older save must pay nothing")
	var hash_before := SaveManager.progress_hash()
	SaveManager.add_away_time(30.0, 30.0)
	_assert(SaveManager.progress_hash() == hash_before, "Time away must not look like progress to the cloud save")
	var other := ConfigFile.new()
	other.parse(SaveManager._config.encode_to_text())
	other.set_value(SaveManager.SECTION_CLOUD, SaveManager.KEY_AWAY_OFFLINE, 7000.0)
	_assert(SaveManager.import_save(other), "The save must come in")
	SaveManager._load_away_time(int(Time.get_unix_time_from_system()))
	_assert(SaveManager.get_away_played() == 0.0 and SaveManager.get_away_offline() < 5.0, "A restored save must not bring time to be paid for along")
	SaveManager._forget_away_time()

	# In the background, and in another scene. (The clock is off for the other tests.)
	AwayClock.enabled = true
	AwayClock.island_closed()
	AwayClock.go_away(1000)
	AwayClock.come_back(1400)
	AwayClock.come_back(1900)
	_assert(SaveManager.get_away_offline() == 400.0, "Time in the background must count once")
	AwayClock.go_away(1000)
	AwayClock.come_back(200)
	_assert(SaveManager.get_away_offline() == 400.0, "The clock set back in the background must pay nothing")
	SaveManager._forget_away_time()
	AwayClock._process(0.5)
	AwayClock._process(30.0)
	_assert(is_equal_approx(SaveManager.get_away_played(), 1.5), "Mini-games must count at normal speed")
	AwayClock.island_opened()
	AwayClock._process(0.5)
	_assert(is_equal_approx(SaveManager.get_away_played(), 1.5), "Nothing must be counted while the island is on screen")
	AwayClock.enabled = false
	SaveManager._forget_away_time()

	# The estimate must stay under what watching brings in, but not by far.
	SaveManager.set_merge_plots([Vector2i.ZERO, Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)] as Array[Vector2i])
	SaveManager.set_merge_items({}, true)
	var scene: Node = (ResourceLoader.load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	add_child(scene)
	await get_tree().process_frame
	await get_tree().process_frame
	var board: MergeBoard = scene._board
	var cats := board.get_customers()
	cats.set_process(false)
	var income := [0]
	cats.paid.connect(func(amount: int, _p: Vector2) -> void: income[0] += amount)
	var islands := {
		"small": {Vector2i(1, 1): MergeBoard.BUSH, Vector2i(4, 4): 3},
		"far": {Vector2i(0, 0): MergeBoard.BUSH, Vector2i(14, 14): 5, Vector2i(12, 3): 30},
		"middle": {Vector2i(0, 0): 33, Vector2i(3, 3): 6, Vector2i(6, 1): 29, Vector2i(1, 6): 31, Vector2i(9, 9): MergeBoard.BENCH, Vector2i(5, 5): 4},
		"busy": {Vector2i(0, 0): 34, Vector2i(7, 7): 34, Vector2i(15, 0): 34, Vector2i(3, 0): 8, Vector2i(0, 3): 8, Vector2i(10, 0): 35, Vector2i(0, 10): 37, Vector2i(10, 10): 36, Vector2i(5, 5): 16, Vector2i(12, 6): 32, Vector2i(9, 7): MergeBoard.CHERRY},
		"festival": {Vector2i(8, 8): MergeBoard.FESTIVAL, Vector2i(6, 12): 33},
	}
	# Enough customers for a fair comparison; a busy island needs less time for that.
	var lengths := {"small": 2700, "far": 1800, "middle": 900, "busy": 240, "festival": 300}
	seed(20)
	for island in islands.keys():
		SaveManager.set_merge_items({}, true)
		SaveManager.set_merge_items(islands[island], true, null, null, {Vector2i(8, 8): {"phase": 2, "work": 0.0, "hired": 0}} if island == "festival" else {})
		await get_tree().process_frame
		cats._customers.clear()
		for i in range(600):
			cats.step(0.1)
		income[0] = 0
		var seconds: int = lengths[island]
		for i in range(seconds * 10):
			cats.step(0.1)
		var watched := float(income[0]) / float(seconds)
		var estimate := MergeAway.cash_rate(board)
		print("  away: %s island %.3f a second, watched %.3f (%d%%)" % [island, estimate, watched, roundi(100.0 * estimate / watched)])
		_assert(estimate < watched * 1.03 and estimate > watched * 0.65, "The %s island must earn a little less unwatched (%.3f, watched %.3f)" % [island, estimate, watched])

	# Paid once, without rubies or mission progress.
	var rubies := SaveManager.get_rubies()
	var rate := MergeAway.cash_rate(board)
	var cash := SaveManager.get_cash()
	SaveManager.add_away_time(100.0, 400.0)
	var info := MergeAway.settle(board)
	_assert(info["earned"] == SaveManager.get_cash() - cash and absf(float(info["earned"]) - rate * 300.0) <= 1.0, "Time away must pay normal speed in mini-games and half with the game closed (got %s)" % str(info["earned"]))
	_assert(MergeAway.settle(board).is_empty() and SaveManager.get_rubies() == rubies, "It must be paid once, and without rubies")
	SaveManager.set_merge_items({Vector2i(4, 4): 3}, true)
	await get_tree().process_frame
	_assert(MergeAway.cash_rate(board) == 0.0, "Without a bush nobody comes, watched or not")

	# Building goes on, paid from the wallet, until the cash runs out.
	var id := MergeBoard.FESTIVAL
	var site := Vector2i(0, 0)
	var start := func(state: Dictionary, wallet: int) -> void:
		SaveManager.set_merge_items({}, true)
		SaveManager.set_merge_items({site: id, Vector2i(1, 12): MergeBoard.BUSH}, true, null, null, {site: state})
		SaveManager.spend_cash(SaveManager.get_cash())
		SaveManager.add_cash(wallet)
	start.call({"phase": 0, "work": 0.0, "hired": 4}, 1000)
	await get_tree().process_frame
	SaveManager.add_away_time(100.0, 0.0)
	info = MergeAway.settle(board)
	_assert(info["wages"] == 4 * 10 * Economy.WORKER_WAGE and SaveManager.get_cash() == 1000 - int(info["wages"]), "Work while away must cost the usual wages (got %s)" % str(info["wages"]))
	_assert(is_equal_approx(SaveManager.get_grand()[site]["work"], 400.0) and is_equal_approx(board.grand_info(site)["work"], 400.0), "Work while away must move the site along")
	start.call({"phase": 0, "work": 0.0, "hired": 4}, 9)
	await get_tree().process_frame
	SaveManager.add_away_time(1000.0, 0.0)
	info = MergeAway.settle(board)
	_assert(info["broke"] and info["wages"] == 8 and SaveManager.get_cash() == 1 and is_equal_approx(SaveManager.get_grand()[site]["work"], 40.0), "Work must stop when the cash runs out")
	start.call({"phase": 0, "work": 2390.0, "hired": 8}, 100000)
	await get_tree().process_frame
	cats.step(0.1)
	SaveManager.add_away_time(0.0, 7200.0)
	info = MergeAway.settle(board)
	_assert(info["sites"][0]["opened"] and board.grand_info(site)["open"] and SaveManager.get_grand()[site]["phase"] == 2 and SaveManager.get_grand()[site]["hired"] == 0, "A building must be able to open while the player is away")
	_assert(int(info["earned"]) > 0 and int(info["earned"]) < roundi(3600.0 * MergeAway.cash_rate(board)), "It must earn from then on")
	cats.step(0.1)

	# Tip Jars fill up, and no further.
	SaveManager.set_merge_items({}, true)
	SaveManager.set_merge_items({Vector2i(1, 1): MergeBoard.BUSH, Vector2i(4, 4): 6, Vector2i(6, 4): MergeBoard.TIP_JAR}, true)
	await get_tree().process_frame
	SaveManager.add_away_time(3600.0, 0.0)
	MergeAway.settle(board)
	_assert(board.tips_in(Vector2i(6, 4)) == Economy.TIP_JAR_CAPACITY, "Tip Jars must fill up while away (got %d)" % board.tips_in(Vector2i(6, 4)))

	# What the player is told.
	AwayClock.enabled = true
	SaveManager.add_away_time(60.0, 0.0)
	scene._catch_up()
	_assert(not scene._welcome_modal.is_open(), "After a mini-game a small popup is enough")
	SaveManager.add_away_time(0.0, Economy.AWAY_LIMIT)
	AwayClock.came_back.emit()
	_assert(scene._welcome_modal.is_open() and scene._welcome_modal._limit_label.visible and scene._welcome_modal._cash_row.visible, "After a longer time away the card must open")
	scene._welcome_modal.close()
	AwayClock.enabled = false

	scene.queue_free()
	AwayClock.island_opened()
	SaveManager._forget_away_time()
	SaveManager._merge_started = prev_started
	SaveManager.spend_cash(SaveManager.get_cash())
	SaveManager.add_cash(prev_cash)
	SaveManager.set_merge_plots(prev_plots)
	SaveManager.set_merge_items(prev_items, true, prev_looks, {}, prev_grand)
	await get_tree().process_frame


## More land, more customers at once, and enough of them coming to get there.
func _test_customer_limit() -> void:
	var limits := range(1, 10).map(func(plots: int) -> int: return Economy.customer_limit(plots))
	_assert(limits == [16, 19, 22, 25, 28, 31, 32, 32, 32], "The customer limit must grow with the land, up to a cap (got %s)" % str(limits))
	_assert(is_equal_approx(Economy.customer_gap(1), 1.5) and absf(Economy.customer_gap(7) - 0.53) < 0.01, "Customers must come faster on a bigger island")
	var prev_items := SaveManager.get_merge_items()
	var prev_looks := SaveManager.get_bush_looks()
	var prev_plots := SaveManager.get_merge_plots()
	var prev_cash := SaveManager.get_cash()
	SaveManager.set_merge_items({}, true)
	var scene: Node = (ResourceLoader.load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	add_child(scene)
	await get_tree().process_frame
	var cats: MergeCustomers = scene._board.get_customers()
	cats.set_process(false)
	seed(7)
	for size in [Vector2i(1, 1), Vector2i(2, 2), Vector2i(3, 3)]:
		var plots: Array[Vector2i] = []
		var items := {}
		for x in range(size.x):
			for y in range(size.y):
				var at := Vector2i(x, y) * 8
				plots.append(Vector2i(x, y))
				items.merge({at: 34, at + Vector2i(4, 0): 35, at + Vector2i(0, 4): 35, at + Vector2i(4, 4): 37, at + Vector2i(3, 3): MergeBoard.BENCH})
		SaveManager.set_merge_items({}, true)
		SaveManager.set_merge_plots(plots)
		SaveManager.set_merge_items(items, true)
		await get_tree().process_frame
		var limit := Economy.customer_limit(plots.size())
		_assert(cats.customer_limit() == limit, "The island must use the limit for its land")
		var most := 0
		for i in range(1200):
			cats.step(0.1)
			most = maxi(most, cats.count())
		print("  customers: %d lands, limit %d, most %d" % [plots.size(), limit, most])
		# (One land has seats for 12 here, so only those on their way home come on top.)
		_assert(most <= limit and (most == limit or plots.size() == 1), "An island with enough shops must fill up (%d of %d)" % [most, limit])
		cats._customers.clear()
	scene.queue_free()
	SaveManager.spend_cash(SaveManager.get_cash())
	SaveManager.add_cash(prev_cash)
	SaveManager.set_merge_items({}, true)
	SaveManager.set_merge_plots(prev_plots)
	SaveManager.set_merge_items(prev_items, true, prev_looks)
	await get_tree().process_frame


## The last merge, move, swap or put-away can be undone for a few seconds, and only that.
func _test_undo() -> void:
	var prev_items := SaveManager.get_merge_items()
	var prev_looks := SaveManager.get_bush_looks()
	var prev_plots := SaveManager.get_merge_plots()
	var prev_grand := SaveManager.get_grand()
	var prev_cash := SaveManager.get_cash()
	var prev_rubies := SaveManager.get_rubies()
	var prev_missions := SaveManager.get_daily_missions()
	SaveManager.set_merge_plots([Vector2i.ZERO, Vector2i(1, 0)] as Array[Vector2i])
	SaveManager.set_merge_items({}, true)
	var scene: Node = (ResourceLoader.load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	add_child(scene)
	await get_tree().process_frame
	await get_tree().process_frame
	var board: MergeBoard = scene._board
	board.get_customers().set_process(false)
	var button: Button = scene._undo_button
	var mission := {"type": DailyMissions.MERGE_ITEMS, "goal": 5, "mode": -1, "progress": 0, "reward": 60, "box": 0, "claimed": false}
	var setup := func(items: Dictionary, looks: Variant = null, tips: Variant = null, grand: Variant = null) -> void:
		board.forget_undo()
		SaveManager.set_merge_items({}, true)
		SaveManager.set_merge_items(items, true, looks, tips, grand)
		SaveManager._missions = {"day": DailyMissions.today(), "list": [mission.duplicate(), {"type": DailyMissions.PLAY_ANY, "goal": 3, "mode": -1, "progress": 1, "reward": 60, "box": 0, "claimed": false}, {"type": DailyMissions.CUSTOMER_CASH, "goal": 30, "mode": -1, "progress": 3, "reward": 60, "box": 0, "claimed": false}], "ruby": {"type": DailyMissions.PLAY_ANY, "goal": 8, "mode": -1, "progress": 1, "rubies": 3, "claimed": false}}
	var drop := func(from: Vector2i, to: Vector2i) -> void:
		board._drag_item = board._items[from] if board._items.has(from) else board._piers[from]
		board._drag_from = from
		board._drop(board.footprint_center(to, int(board._drag_item.get_meta("level"))))
	var progress := func() -> int: return int(SaveManager.get_daily_missions()["list"][0]["progress"])
	var a := Vector2i(1, 1)
	var b := Vector2i(4, 1)
	var c := Vector2i(6, 6)

	# A merge: both items, the ruby and the mission progress. Again and again, nothing is gained.
	var rubies := SaveManager.get_rubies()
	setup.call({a: 3, b: 3, c: MergeBoard.TIP_JAR}, null, {c: 4})
	for round in range(3):
		drop.call(a, b)
		_assert(board.rubies_on_island() == 1 and progress.call() == 1 and button.visible, "A merge must drop a ruby, count for the mission and offer to undo it")
		board._set_tips(c, 9 + round)
		_assert(board.undo(), "The merge must be undone")
		_assert(SaveManager.get_merge_items() == {a: 3, b: 3, c: MergeBoard.TIP_JAR} and board._items.size() == 3, "Undoing a merge must bring back both items and take the ruby (got %s)" % str(SaveManager.get_merge_items()))
		_assert(progress.call() == 0 and SaveManager.get_rubies() == rubies and board.rubies_on_island() == 0, "Undoing a merge must take back what it brought in")
		_assert(board.tips_in(c) == 9 + round and int(SaveManager.get_tip_jars()[c]) == 9 + round, "Coins that came into a Tip Jar since must stay")
		_assert(not button.visible and not board.undo(), "One change can be undone once")

	# Bushes get their own looks back.
	setup.call({a: MergeBoard.BUSH, b: MergeBoard.BUSH}, {a: 1, b: 3})
	drop.call(a, b)
	_assert(board.undo() and SaveManager.get_bush_looks() == {a: 1, b: 3} and int(board._items[a].get_meta("look")) == 1, "Bushes must get their looks back")

	# Not once the ruby was picked up, the reward was claimed or the time is up.
	setup.call({a: 3, b: 3})
	drop.call(a, b)
	for cell in board._items.keys():
		if MergeBoard.is_ruby(int(board._items[cell].get_meta("level"))):
			board.consume_item(cell)
			break
	_assert(not board.undo() and SaveManager.get_merge_items() == {b: 4}, "A merge whose ruby was picked up must stay")
	mission["progress"] = 4
	setup.call({a: 3, b: 3})
	drop.call(a, b)
	DailyMissions.claim(0)
	board._process(0.01)
	_assert(not button.visible and not board.undo() and progress.call() == 5, "A merge that a claimed mission counted must stay")
	setup.call({a: 3, b: 3})
	drop.call(a, b)
	_assert(DailyMissions.claimable_count() == 1 and board.undo() and progress.call() == 4 and DailyMissions.claimable_count() == 0, "A mission the merge had finished must be unfinished again")
	mission["progress"] = 0
	setup.call({a: 3, b: 3})
	drop.call(a, b)
	board._process(Economy.UNDO_TIME - 0.5)
	_assert(button.visible, "Undo must stay for a while")
	board._process(0.6)
	_assert(not button.visible and not board.undo(), "Undo must go away after a few seconds")

	# With no free tile the ruby goes into the wallet: nothing to undo then.
	setup.call({a: 3, b: 3})
	var before: Dictionary = board._island_now()
	SaveManager.add_rubies(1)
	board._offer_undo(before, {})
	_assert(not button.visible and not board.undo(), "A merge whose ruby went into the wallet must stay")

	# Moves and swaps, with whatever goes along.
	setup.call({a: 3, c: 11})
	drop.call(a, Vector2i(2, 5))
	_assert(SaveManager.get_merge_items() == {Vector2i(2, 5): 3, c: 11} and board.undo() and SaveManager.get_merge_items() == {a: 3, c: 11}, "A move must be undone")
	drop.call(a, c)
	_assert(SaveManager.get_merge_items() == {a: 11, c: 3} and board.undo() and SaveManager.get_merge_items() == {a: 3, c: 11}, "A swap must be undone")
	drop.call(a, a)
	_assert(not button.visible, "Putting something back where it was is nothing to undo")
	drop.call(a, Vector2i(2, 5))
	SaveManager.set_merge_items({Vector2i(2, 5): 3, c: 11, a: 25}, true)
	_assert(not board.undo() and SaveManager.get_merge_items().size() == 3, "Nothing may be undone after the island changed in another way")
	drop.call(c, Vector2i(6, 2))
	drop.call(a, Vector2i(6, 4))
	_assert(board.undo() and SaveManager.get_merge_items() == {Vector2i(2, 5): 3, Vector2i(6, 2): 11, a: 25} and not board.undo(), "Only the last change may be undone")

	# Into the cardboard box and out again: a shop, a Tip Jar (paid out) and a grand building at work.
	var site := Vector2i(8, 0)
	setup.call({a: 6, c: MergeBoard.TIP_JAR, site: MergeBoard.FESTIVAL}, null, {c: 7}, {site: {"phase": 0, "work": 500.0, "hired": 3}})
	SaveManager._box = [3] as Array[int]
	SaveManager._boxed_grand = [] as Array[Dictionary]
	var put_away := func(cell: Vector2i) -> void:
		var zone := board.box_zone
		board.box_zone = func(_p: Vector2) -> bool: return true
		drop.call(cell, cell)
		board.box_zone = zone
	put_away.call(a)
	_assert(SaveManager.get_box() == ([3, 6] as Array[int]) and button.visible and board.undo(), "Putting something away must be undone")
	_assert(SaveManager.get_box() == ([3] as Array[int]) and SaveManager.get_merge_items().get(a) == 6 and board._items.has(a), "It must come back out of the box")
	var cash := SaveManager.get_cash()
	put_away.call(c)
	_assert(SaveManager.get_cash() == cash + 7 and board.undo() and board.tips_in(c) == 0 and SaveManager.get_cash() == cash + 7, "A Tip Jar that was paid out must come back empty")
	put_away.call(c)
	_assert(board.undo() and SaveManager.get_cash() == cash + 7, "Tips must be paid only once")
	MergeGrand.state_of(board._items[site])["work"] = 620.0
	put_away.call(site)
	_assert(SaveManager._boxed_grand.size() == 1 and board.undo() and SaveManager._boxed_grand.is_empty(), "A grand building must come back from the box")
	_assert(board.grand_info(site)["work"] == 620.0 and board.grand_info(site)["hired"] == 3 and SaveManager.get_grand()[site]["work"] == 620.0, "It must be as far as it was, with its cats")

	put_away.call(a)
	SaveManager.box_to_stash(6)
	_assert(not board.undo() and SaveManager.get_stash().has(6), "Something taken out of the box since must not come back twice")

	# Not during the tutorial.
	setup.call({a: 3, b: 11})
	scene.start_tutorial()
	drop.call(a, Vector2i(2, 5))
	_assert(not button.visible and not board.undo(), "Undo must stay out of the tutorial")
	scene.queue_free()

	SaveManager._box = [] as Array[int]
	SaveManager._stash = [] as Array[int]
	SaveManager.set_merge_tutorial_done(true)
	SaveManager.add_rubies(prev_rubies - SaveManager.get_rubies())
	SaveManager.spend_cash(SaveManager.get_cash())
	SaveManager.add_cash(prev_cash)
	SaveManager.set_merge_items({}, true)
	SaveManager.set_merge_plots(prev_plots)
	SaveManager.set_merge_items(prev_items, true, prev_looks, {}, prev_grand)
	SaveManager.set_daily_missions(prev_missions)
	await get_tree().process_frame


func _test_levels() -> void:
	# The plan: level 2 takes 50 XP and every level 30 more than the one before.
	_assert(Levels.xp_for(1) == 0 and Levels.xp_for(2) == 50 and Levels.xp_for(3) == 130 and Levels.xp_for(20) == 6080, "Levels must take the XP of the plan")
	_assert(Levels.level_at(49) == 1 and Levels.level_at(50) == 2 and Levels.level_at(999999) == Levels.MOST, "Levels must start at their XP")
	var times := {}
	for level in Levels.OPENS:
		for id in Levels.OPENS[level]:
			times[id] = int(times.get(id, 0)) + 1
	for id in Economy.STORE_ITEMS:
		_assert(times.get(id, 0) == 1, "Item %d must open at exactly one level" % id)
	_assert(times.size() == Economy.STORE_ITEMS.size(), "Levels may only open what the shops sell")
	_assert(Levels.level_for(MergeBoard.JUICE_STAND + 4) == 1 and Levels.level_for(MergeBoard.DOJO + 1) == 8 and Levels.level_for(MergeBoard.FOREST) == 1, "Merged items must go by their line, and other things must be open")
	var all_modes: Array[int] = []
	for level in range(1, Levels.MOST + 1):
		all_modes.append_array(Levels.modes_at(level))
	_assert(all_modes.size() == QuickPlayModal.GAMES.size() and Levels.modes_at(3).is_empty() and Levels.modes_at(Levels.MOST).has(GameMode.Mode.FRENZY) and Levels.modes_at(12).size() == 2, "Every mini-game must open at one level")

	var backup := FileAccess.get_file_as_bytes(SaveManager.SAVE_PATH)
	SaveManager.reset_progress()
	SaveManager.set_merge_tutorial_done(true)
	_assert(Levels.current() == 1 and SaveManager.get_level_seen() == 1, "A new island must start at level 1")
	_assert(Levels.is_open(MergeBoard.JUICE_STAND) and Levels.is_open(MergeBoard.BUSH) and not Levels.is_open(MergeBoard.DOJO) and Levels.is_open(MergeBoard.BOX), "Level 1 must open the first items only")
	for x in range(0, 16, 2):
		_assert(MergeBoard.forest_challenge_mode(Vector2i(x, 3)) == GameMode.Mode.NORMAL, "At level 1 forests may only ask for Fruit Drop")
	_assert(DailyMissions._open_games([]) == ([GameMode.Mode.NORMAL] as Array[int]), "Missions may only ask for open mini-games")
	# Frenzy is for the late game. Who played it before it moved to the stadium keeps it, in Quick Play and missions.
	var frenzy := GameMode.Mode.FRENZY
	_assert(DailyMissions.describe({"type": DailyMissions.FRUIT_MERGES, "goal": 30}) == Loc.t("mission.fruit_merges_drop", [30]), "Missions must not name Frenzy before it's open")
	for played in [0, 120]:
		SaveManager.reset_progress()
		SaveManager.set_merge_tutorial_done(true)
		SaveManager.set_merge_items({Vector2i(1, 1): MergeBoard.JUICE_STAND}, true)
		SaveManager.try_update_high_score(played, frenzy)
		SaveManager._moved_games.erase(frenzy)  # A save from before the move.
		SaveManager._kept_games.clear()
		SaveManager._save()
		SaveManager._load()
		_assert(SaveManager.is_game_kept(frenzy) == (played > 0) and QuickPlayModal.is_unlocked(frenzy) == (played > 0) and Levels.is_mode_open(frenzy) == (played > 0) and DailyMissions._open_games([]).has(frenzy) == (played > 0), "Only who played Frenzy before may keep it without the stadium (best score %d)" % played)
		SaveManager.set_daily_missions({"day": DailyMissions.today(), "list": [], "ruby": {"type": DailyMissions.PLAY_MODE, "goal": 2, "mode": frenzy, "progress": 0, "rubies": 3, "claimed": false}})
		SaveManager._save()
		SaveManager._load()
		_assert(SaveManager.is_game_kept(frenzy) == (played > 0), "That must be saved")
		_assert(int(SaveManager.get_daily_missions()["ruby"]["mode"]) == (frenzy if played > 0 else GameMode.Mode.NORMAL), "A mission for Frenzy must turn into one for Fruit Drop for who can't play it")
	SaveManager.reset_progress()
	SaveManager.set_merge_tutorial_done(true)

	# The goals skip what isn't open yet.
	SaveManager.start_goals(["juice_table", "bush", "juice_cart"])
	_assert(IslandGoals.current()["id"] == "land_2", "A goal must wait until its building is open")
	SaveManager.add_xp(Levels.xp_for(2))
	_assert(IslandGoals.current()["id"] == "fruit_crate", "It must come up once it is")

	# The shop.
	SaveManager.add_cash(5000)
	var store := StoreModal.new()
	add_child(store)
	store.open()
	var cash := SaveManager.get_cash()
	store._on_buy_pressed(MergeBoard.DOJO)
	_assert(SaveManager.get_cash() == cash and SaveManager.get_stash().is_empty(), "A locked item can't be bought")
	_assert(bool(store._row_of[MergeBoard.DOJO]["locked"]) and not bool(store._row_of[MergeBoard.FRUIT_SHOP]["locked"]), "Only locked items may look locked")
	var xp := SaveManager.get_xp()
	store._on_buy_pressed(MergeBoard.FRUIT_SHOP)
	_assert(SaveManager.get_xp() == xp + Levels.FIRST_BUILDING_XP, "The first Fruit Crate must give XP")
	store._on_buy_pressed(MergeBoard.FRUIT_SHOP)
	_assert(SaveManager.get_xp() == xp + Levels.FIRST_BUILDING_XP, "The second must not")
	SaveManager.add_xp(Levels.xp_for(8) - SaveManager.get_xp())
	_assert(not bool(store._row_of[MergeBoard.DOJO]["locked"]), "Reaching its level must open an item in an open shop")
	store.queue_free()

	# XP for runs and missions.
	xp = SaveManager.get_xp()
	Economy.award_run(0, GameMode.Mode.NORMAL)
	_assert(SaveManager.get_xp() == xp, "A run without a point must give no XP")
	Economy.award_run(800, GameMode.Mode.NORMAL)
	Economy.award_run(99999, GameMode.Mode.DJ)
	_assert(SaveManager.get_xp() == xp + 20 + 30, "A run must give 10 XP and up to 20 for its score (got %d)" % (SaveManager.get_xp() - xp))
	SaveManager.set_daily_missions({"day": DailyMissions.today(), "list": [
		{"type": DailyMissions.PLAY_ANY, "goal": 1, "mode": -1, "progress": 1, "reward": 40, "claimed": false},
		{"type": DailyMissions.MERGE_ITEMS, "goal": 5, "mode": -1, "progress": 0, "reward": 40, "claimed": false},
		{"type": DailyMissions.FRUIT_MERGES, "goal": 5, "mode": -1, "progress": 0, "reward": 40, "claimed": false},
	], "ruby": {"type": DailyMissions.PLAY_ANY, "goal": 1, "mode": -1, "progress": 1, "rubies": 3, "claimed": false}})
	xp = SaveManager.get_xp()
	DailyMissions.claim(0)
	DailyMissions.claim(0)
	DailyMissions.claim_ruby()
	_assert(SaveManager.get_xp() == xp + Levels.MISSION_XP + Levels.RUBY_MISSION_XP, "Missions must give XP once")

	# Rewards: paid once for every level, more for the empty ones.
	_set_level(1)
	SaveManager.add_xp(Levels.xp_for(3))
	cash = SaveManager.get_cash()
	var ups := Levels.take_level_ups()
	_assert(ups["level"] == 3 and ups["cash"] == Levels.reward_for(2)["cash"] + Levels.reward_for(3)["cash"] and SaveManager.get_cash() == cash + int(ups["cash"]), "Every level must pay its reward")
	_assert((ups["items"] as Array).has(MergeBoard.FRUIT_SHOP) and (ups["items"] as Array).has(MergeBoard.TOILET) and ups["modes"] == [GameMode.Mode.JUMBLE], "A level-up must tell all that opened")
	_assert(Levels.take_level_ups().is_empty(), "A level may only pay once")
	_assert(Levels.reward_for(17)["cash"] > Levels.reward_for(18)["cash"] and Levels.reward_for(20)["rubies"] == 10, "Levels that open nothing must pay more")
	SaveManager.add_xp(999999)
	_assert(SaveManager.get_xp() == Levels.xp_for(Levels.MOST), "XP must stop at the top")

	# Saved, in the cloud save too, and cleared by a reset.
	SaveManager._load()
	_assert(Levels.is_top() and SaveManager.get_level_seen() == 3 and not SaveManager.mark_built(MergeBoard.FRUIT_SHOP), "Levels must be saved")
	_assert(SaveManager.current_save().get_value(SaveManager.SECTION_MERGE, SaveManager.KEY_XP) == 6080, "XP must be in the cloud save")
	SaveManager.reset_progress()
	_assert(Levels.current() == 1 and SaveManager.get_kept_open().is_empty(), "Reset must clear the level")

	# A save from before there were levels.
	SaveManager.set_merge_items({Vector2i(0, 0): MergeBoard.JUICE_STAND + 2, Vector2i(2, 2): MergeBoard.DOJO + 1, Vector2i(5, 5): MergeBoard.LUCKY_CAT}, true)
	SaveManager.add_to_stash(MergeBoard.PURGATORY_POTION)
	SaveManager._box = [MergeBoard.BAKERY] as Array[int]
	SaveManager._save()
	var hash_before := SaveManager.progress_hash()
	for key in [SaveManager.KEY_XP, SaveManager.KEY_LEVEL_SEEN, SaveManager.KEY_BUILT, SaveManager.KEY_KEPT_OPEN]:
		SaveManager._config.erase_section_key(SaveManager.SECTION_MERGE, key)
	SaveManager._config.save(SaveManager.SAVE_PATH)
	SaveManager._load()
	_assert(Levels.current() == 10 and Levels.take_level_ups().is_empty(), "An older island must start at the level of its furthest building, wherever that is, without pay (got %d)" % Levels.current())
	_assert(Levels.is_open(MergeBoard.LUCKY_CAT) and not Levels.is_open(MergeBoard.TIP_JAR) and not Levels.is_open(MergeBoard.CAFE), "What the player had must stay open, and nothing else above the level")
	_assert(not SaveManager.mark_built(MergeBoard.DOJO), "Buildings from before must not count as new")
	_assert(SaveManager.progress_hash() == hash_before, "Getting a level must not look like progress to the cloud save")

	var f := FileAccess.open(SaveManager.SAVE_PATH, FileAccess.WRITE)
	f.store_buffer(backup)
	f.close()
	SaveManager._config = ConfigFile.new()
	SaveManager._load()
	SaveManager.set_merge_tutorial_done(true)
	_set_level(Levels.MOST)
	DailyMissions.take_completed()


## The badge, the level-up card, and undoing a merge that gave XP.
func _test_level_ups_on_the_island() -> void:
	var prev_items := SaveManager.get_merge_items()
	var prev_stash := SaveManager.get_stash()
	SaveManager._stash = [] as Array[int]
	SaveManager.set_merge_items({Vector2i(1, 1): 5, Vector2i(3, 1): 5, Vector2i(6, 6): MergeBoard.BUSH}, true)
	_set_level(5)
	var scene: Node = (ResourceLoader.load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	add_child(scene)
	for i in range(4):
		await get_tree().process_frame
	var board: MergeBoard = scene._board
	var modal: LevelModal = scene._level_modal
	_assert((scene._level_badge as LevelBadge).is_visible_in_tree(), "The island must show the level")
	scene._check_level()
	_assert(not modal.is_open(), "Without a new level there's no card")

	var before := board._island_now()
	SaveManager.set_merge_items({Vector2i(3, 1): 6, Vector2i(6, 6): MergeBoard.BUSH}, true)
	scene._on_board_merged(6, Vector2.ZERO)
	board._offer_undo(before, {})
	_assert(SaveManager.get_xp() == Levels.xp_for(5) + 6, "A merge must give XP by what it makes")
	_assert(board.undo() and SaveManager.get_xp() == Levels.xp_for(5), "Undoing it must take the XP back")

	SaveManager.add_xp(Levels.xp_for(6) - SaveManager.get_xp())
	scene._store_modal.open()
	scene._check_level()
	_assert(not modal.is_open(), "The card must wait for other popups")
	scene._store_modal.close()
	var cash := SaveManager.get_cash()
	scene._check_level()
	_assert(modal.is_open() and SaveManager.get_cash() > cash, "A new level must open its card and pay")
	_assert(modal._show_button.visible and modal._item_name.text == Loc.t(MergeBoard.item_name_key(MergeBoard.ORCHARD)), "The card must show what opened")
	modal._show_button.pressed.emit()
	_assert(not modal.is_open() and scene._store_modal.is_open() and scene._store_modal.get_tab() == Economy.store_tab_of(MergeBoard.ORCHARD), "Its button must go to the item in the shop")
	scene._store_modal.close()
	scene._on_new_item_pressed(MergeBoard.DAY_POTION)
	_assert(scene._potion_modal.is_open(), "Potions are in the Potion Shop")
	scene._potion_modal.close()

	# The card and the badge's row fit in every language, also at their fullest.
	var root := get_tree().root
	var size_before := root.size
	var lang_before: String = Loc.language
	SaveManager.set_weather(MergeWeather.Kind.RAIN)
	for screen: Vector2i in [Vector2i(450, 800), Vector2i(1280, 800), Vector2i(1024, 768)]:
		root.size = screen
		for language in Loc.LANGUAGES:
			Loc.set_language(language)
			for card: Dictionary in [{}, {"level": 13, "cash": 12345, "rubies": 5, "items": Levels.OPENS[13] + Levels.OPENS[15], "modes": [7, 8]}, {"level": 18, "cash": 1000, "rubies": 0, "items": [87], "modes": [10, 11, 12]}, {"level": 20, "cash": 1200, "rubies": 10, "items": [], "modes": []}]:
				modal.open(card)
				await get_tree().process_frame
				await get_tree().process_frame
				var rect: Rect2 = Rect2(modal._card.position, modal._card.size)
				_assert(rect.size.y <= root.get_visible_rect().size.y and rect.size.x <= root.get_visible_rect().size.x, "The level card must fit (%s, level %s, %s: %s)" % [language, card.get("level", 0), screen, rect])
				modal.close()
			for row: Control in [scene._level_places[0], scene._level_places[1]]:
				_assert(root.get_visible_rect().encloses(row.get_global_rect()), "The HUD rows must fit (%s, %s: %s)" % [language, screen, row.get_global_rect()])
		_set_level(3)
		SaveManager.add_xp(Levels.xp_for(7) - SaveManager.get_xp())
		SaveManager._level_seen = 7
		_assert(scene._level_badge._label.text == Loc.t("store.level", [7]), "The badge must follow the level on a %s screen" % screen)
	Loc.set_language(lang_before)
	root.size = size_before
	SaveManager.set_weather(MergeWeather.Kind.CLEAR)
	scene.queue_free()
	_set_level(Levels.MOST)
	SaveManager.set_merge_items(prev_items, true)
	SaveManager._stash = prev_stash
	await get_tree().process_frame


## One goal at a time, paid once, and nothing for what an island had before.
func _test_next_goal() -> void:
	var prev_items := SaveManager.get_merge_items()
	var prev_looks := SaveManager.get_bush_looks()
	var prev_plots := SaveManager.get_merge_plots()
	var prev_grand := SaveManager.get_grand()
	var prev_cash := SaveManager.get_cash()
	var prev_stash := SaveManager.get_stash()
	var prev_box := SaveManager.get_box()
	var ids := {}
	for goal in IslandGoals.GOALS:
		_assert(not ids.has(goal["id"]) and int(goal["cash"]) > 0, "Goal %s must be there once and pay" % goal["id"])
		ids[goal["id"]] = true
		if goal["kind"] != IslandGoals.LAND:
			_assert(Economy.STORE_ITEMS.has(IslandGoals.item_to_buy(goal)), "The Store must sell what goal %s needs" % goal["id"])

	# An island from before there were goals: what it has is done, without pay.
	SaveManager.set_merge_plots([Vector2i.ZERO, Vector2i(1, 0)] as Array[Vector2i])
	SaveManager.set_merge_items({Vector2i(1, 1): 5, Vector2i(3, 1): MergeBoard.BUSH, Vector2i(5, 1): MergeBoard.GRILL}, true)
	SaveManager._goals = null
	SaveManager._save()
	_assert(not SaveManager._config.has_section_key(SaveManager.SECTION_MERGE, SaveManager.KEY_GOALS), "An island without goals must be saved without them")
	var hash_before := SaveManager.progress_hash()
	var cash := SaveManager.get_cash()
	_assert(IslandGoals.current()["id"] == "fruit_crate" and SaveManager.get_cash() == cash, "Goals met long ago must be skipped without pay (got %s)" % IslandGoals.current()["id"])
	_assert(["juice_table", "bush", "juice_cart", "land_2", "grill"].all(SaveManager.is_goal_done) and not SaveManager.is_goal_done("lush_bush"), "Exactly the goals that were met must be done")
	_assert(SaveManager.progress_hash() == hash_before, "Getting goals must not look like progress to the cloud save")

	# The card in the scene.
	SaveManager.set_merge_tutorial_done(true)
	SaveManager._stash = [] as Array[int]
	SaveManager._box = [] as Array[int]
	var scene: Node = (ResourceLoader.load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	add_child(scene)
	for i in range(4):
		await get_tree().process_frame
	var board: MergeBoard = scene._board
	board.get_customers().set_process(false)
	var card: GoalCard = scene._goal_card
	_assert(card.visible and not card.is_met() and card.get_goal()["id"] == "fruit_crate", "The card must show the next goal")
	card.pressed.emit()
	_assert(scene._store_modal.is_open() and SaveManager.get_cash() == cash, "Tapping a goal must open the Store, not pay")
	scene._store_modal.close()
	SaveManager._stash = [30] as Array[int]
	card.pressed.emit()
	_assert(not scene._store_modal.is_open(), "With the item in the stash there's nothing to buy")
	SaveManager._stash = [] as Array[int]
	# What to do next for it, and the way to more cash.
	var merged := {"id": "", "kind": IslandGoals.HAVE, "item": 5, "cash": 1}
	SaveManager.set_merge_items({Vector2i(1, 1): 4}, true)
	var step := IslandGoals.next_step(merged)
	_assert(step["do"] == IslandGoals.Next.BUY and step["item"] == 3 and step["count"] == 2, "A Juice Stand from a cart must take two more tables (got %s)" % step)
	SaveManager.set_merge_items({Vector2i(1, 1): 4, Vector2i(4, 1): 4}, true)
	_assert(IslandGoals.next_step(merged)["do"] == IslandGoals.Next.MERGE and board.pair_to_merge(MergeBoard.line_of(3)).size() == 2, "Two carts must only have to be merged")
	SaveManager.set_merge_items({Vector2i(1, 1): 4}, true)
	SaveManager._stash = [4] as Array[int]
	_assert(IslandGoals.next_step(merged)["do"] == IslandGoals.Next.PLACE, "The second one in the stash must be put down")
	SaveManager._stash = [] as Array[int]
	SaveManager._box = [4] as Array[int]
	_assert(IslandGoals.next_step(merged)["do"] == IslandGoals.Next.UNBOX, "In the cardboard box it must be taken out")
	SaveManager._box = [] as Array[int]
	SaveManager.set_merge_items({Vector2i(1, 1): 5, Vector2i(3, 1): MergeBoard.BUSH, Vector2i(5, 1): MergeBoard.GRILL}, true)
	SaveManager.spend_cash(SaveManager.get_cash())
	card.check()
	_assert(card._short and card._how.text.contains("0 / 90"), "Without the cash the card must say how much is missing (got %s)" % card._how.text)
	card.get_go_button().pressed.emit()
	_assert(scene._quick_modal.is_open(), "Play to earn must open the mini-games")
	scene._quick_modal.close()
	SaveManager.add_cash(cash)
	SaveManager.add_cash(maxi(90 - cash, 0))
	cash = SaveManager.get_cash()
	card.check()
	_assert(not card._short, "With the cash it must show the way")
	card.get_go_button().pressed.emit()
	_assert(scene._store_modal.is_open(), "And open the Building Shop")
	scene._store_modal.close()
	# The arrow for whoever is stuck, on the first levels only.
	var help: GoalHelp = scene.get_children().filter(func(n: Node) -> bool: return n is GoalHelp)[0]
	_set_level(1)
	await get_tree().create_timer(0.4).timeout
	help._idle = 0.0
	help._process(1.0)
	_assert(not help.is_showing(), "The arrow must wait")
	help._process(GoalHelp.WAIT)
	_assert(help.is_showing() and help.targets()[0].distance_to(card.get_go_button().get_global_rect().get_center()) < 2.0, "After a while it must point at the next step")
	_set_level(Levels.MOST)
	help._process(1.0)
	_assert(not help.is_showing(), "Later on it must stay away")
	# Met: pays once, and the goals after it that are met pay when it's their turn.
	SaveManager.set_merge_items({Vector2i(1, 1): 5, Vector2i(3, 1): 33, Vector2i(5, 1): MergeBoard.GRILL, Vector2i(6, 6): 31}, true)
	card.check()
	_assert(card.is_met(), "A better one must count as well")
	card.pressed.emit()
	_assert(SaveManager.get_cash() == cash + 40 and card.get_goal()["id"] == "lush_bush" and card.is_met(), "A goal must pay and make way for the next")
	card.pressed.emit()
	_assert(SaveManager.get_cash() == cash + 80 and card.get_goal()["id"] == "orchard" and not card.is_met(), "Goals met out of order must pay in their turn")
	_assert(IslandGoals.claim() == 0 and SaveManager.get_cash() == cash + 80, "A goal that isn't met must not pay")
	SaveManager.finish_goal("lush_bush", 40)
	_assert(SaveManager.get_cash() == cash + 80, "No goal may pay twice")
	SaveManager._load()
	_assert(SaveManager.is_goal_done("lush_bush") and not SaveManager.is_goal_done("orchard"), "Goals must be saved")
	_assert(SaveManager.current_save().has_section_key(SaveManager.SECTION_MERGE, SaveManager.KEY_GOALS), "Goals must be part of the cloud save")
	var goal_cash := func(id: String) -> void: SaveManager.finish_goal(id, 0)
	goal_cash.call("orchard")
	card.check()
	card.pressed.emit()
	_assert(card.get_goal()["id"] == "land_3" and board.is_expand_mode(), "A goal for land must show the plots for sale")
	scene._set_expand_mode(false)
	for goal in IslandGoals.GOALS:
		if goal["id"] != "festival_open":
			goal_cash.call(goal["id"])
	SaveManager.set_merge_items({}, true)
	SaveManager.set_merge_items({Vector2i(0, 0): MergeBoard.FESTIVAL}, true)
	await get_tree().process_frame
	card.check()
	card.pressed.emit()
	_assert(scene._grand_modal.is_open() and not card.is_met(), "The goal to finish the festival must open its popup")
	scene._grand_modal.close()
	board.get_customers().get_grand().finish_all()
	card.check()
	_assert(card.is_met(), "An open festival must meet the goal")
	card.pressed.emit()
	_assert(not card.visible and IslandGoals.current().is_empty(), "With all goals done the card must go")

	# It fits, in every language, on phones and on wide screens, clear of the other buttons.
	SaveManager._goals = []
	var root := get_tree().root
	var size_before := root.size
	var lang_before: String = Loc.language
	for screen: Vector2i in [Vector2i(450, 800), Vector2i(1280, 800), Vector2i(1024, 768)]:
		root.size = screen
		for language in Loc.LANGUAGES:
			Loc.set_language(language)
			for goal in IslandGoals.GOALS:
				for met: bool in [false, true]:
					card._goal = goal
					card._met = met
					card.refresh()
					card.set_process(false)
					await get_tree().process_frame
					var rect := card.get_global_rect()
					var where := "%s %s on %s" % [language, goal["id"], screen]
					_assert(root.get_visible_rect().encloses(rect) and card._title.get_line_count() == 1, "The goal card must be on the screen (%s)" % where)
					_assert(met or (card._how.get_combined_minimum_size().x <= card._how.size.x and card._help.get_global_rect().end.x <= rect.end.x and card._help.get_combined_minimum_size().y <= card._help.size.y), "What to do next must fit its card (%s): %s" % [where, card._how.text])
					_assert(card._row.get_combined_minimum_size().x <= rect.size.x and card._title.size.x >= card._title.get_theme_font("font").get_string_size(card._title.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x, "The goal must fit its card (%s)" % where)
					for button: Control in [scene._settings_button, scene._missions_button, scene._quick_button, scene._cash_chip, scene._ruby_chip, scene._simplify_button, scene._recenter_button, scene._camera_button, scene._store_button]:
						_assert(not rect.intersects(button.get_global_rect()), "The goal card must not cover a button (%s)" % where)
				if not [6, 87].has(int(goal.get("item", 0))):
					continue
				_assert(scene._toasts.top_margin >= card.get_global_rect().end.y, "Popups must come below the goal card")
	Loc.set_language(lang_before)
	root.size = size_before
	await get_tree().process_frame
	card.set_process(true)

	# Not during the tutorial, and gone with the rest on a reset.
	scene.start_tutorial()
	card.check()
	_assert(not card.visible, "The card must stay away during the tutorial")
	scene._tutorial.finished.emit()
	_assert(card.visible, "It must come after the tutorial")
	scene.queue_free()
	SaveManager.set_merge_tutorial_done(true)
	SaveManager._goals = null
	SaveManager._stash = prev_stash
	SaveManager._box = prev_box
	SaveManager.spend_cash(SaveManager.get_cash())
	SaveManager.add_cash(prev_cash)
	SaveManager.set_merge_items({}, true)
	SaveManager.set_merge_plots(prev_plots)
	SaveManager.set_merge_items(prev_items, true, prev_looks, {}, prev_grand)
	await get_tree().process_frame


func _test_festival_games() -> void:
	# Dance Floor: only touching tiles of one colour connect, and sliding back lets go.
	var board := DanceBoard.new(5)
	for cell in board.tiles:
		board.tiles[cell] = (cell.x + cell.y) % 2 + 2
	for x in range(4):
		board.tiles[Vector2i(x, 0)] = 0
	board.tiles[Vector2i(3, 1)] = 0
	board.tiles[Vector2i(5, 1)] = 0
	_assert(board.touch(Vector2i(0, 0)) and not board.touch(Vector2i(2, 0)) and not board.touch(Vector2i(0, 1)) and not board.touch(Vector2i(1, 1)), "A chain must only go to touching tiles of its colour")
	_assert(board.touch(Vector2i(1, 0)) and board.release().is_empty() and board.score == 0 and board.tiles[Vector2i(0, 0)] == 0, "Two tiles must not count")
	for cell: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0), Vector2i(3, 1)]:
		_assert(board.touch(cell), "The chain must reach %s" % cell)
	_assert(board.touch(Vector2i(3, 0)) and board.path.size() == 4, "Sliding back must let go of the last tile")
	var chain := board.release()
	_assert(chain.size() == 4 and chain.all(func(c: Vector2i) -> bool: return board.tiles[c] == DanceBoard.WHITE), "A finished chain must turn white")
	_assert(board.score == DanceBoard.points_for(4) and board.longest == 4 and DanceBoard.points_for(6) > 2 * DanceBoard.points_for(3), "Longer chains must pay more a tile")
	_assert(not board.touch(Vector2i(0, 0)), "A white tile can't be held")
	board.refill(chain)
	_assert(not board.tiles.values().has(DanceBoard.WHITE), "White tiles must get new colours")
	for s in range(1, 120):
		board = DanceBoard.new(s)
		_assert(board.has_move(), "A new floor must have a move")
	for cell in board.tiles:
		board.tiles[cell] = (cell.x + 2 * cell.y) % 4
	_assert(not board.has_move(), "A floor with no three together has no move")
	_assert(board.refill([Vector2i(0, 0)]) or board.has_move(), "A floor without a move must change")
	_assert(board.has_move(), "There must always be a move")

	# The music games' beats: in order, in the song's time, in every lane, never too close together.
	for mode: int in [GameMode.Mode.DJ, GameMode.Mode.BAND]:
		var lanes := 4 if mode == GameMode.Mode.DJ else 3
		var life := {"start": 5.0, "most": 9.0, "hit": 0.0, "miss": 1.0, "combo": 8}
		var wav := load(AudioManager.MUSIC_PATHS[mode]) as AudioStreamWAV
		_assert(absf(wav.get_length() - FestivalSongs.length(mode)) < 0.01, "Song %d must be as long as its notes say" % mode)
		var run := RhythmRun.new(mode, lanes, life)
		for i in range(5):
			run._lay_round()
		var used := {}
		var counts := [0, 0, 0, 0, 0, 0]
		var last := 0.0
		for n in run.notes:
			var t: float = n["time"]
			var song_round := int(t / run.length())
			used[n["lane"]] = true
			counts[song_round] += 1
			_assert(t >= RhythmRun.LEAD_IN and t >= last and (t == last or (t - last) / RhythmRun.speed_in(song_round) > 0.14), "Beats must come in order and leave time to hit them (mode %d, %f after %f)" % [mode, t, last])
			_assert(int(n["lane"]) >= 0 and int(n["lane"]) < lanes, "A beat must be in a lane")
			last = t
		_assert(used.size() == lanes and counts[1] >= counts[0] and counts[2] > counts[1] and counts[0] >= 16, "The song must use every lane and fill up (%s)" % str(counts))

		# Somebody who never misses goes on for ever; it speeds up and pays more in a combo.
		run = RhythmRun.new(mode, lanes, life)
		var faster := 0
		while run.clock < run.length() * 7.5:
			for e in run.tick(0.01):
				_assert(e["type"] == "faster", "A beat that was hit must not count as missed")
				faster += 1
			for n in run.notes.duplicate():
				if n["state"] == RhythmRun.WAITING and float(n["time"]) <= run.clock:
					_assert(run.press(n["lane"])["type"] == "hit", "A beat on time must be hit")
		_assert(run.misses == 0 and run.combo == run.hits and run.life == 9.0 and run.multiplier() == RhythmRun.MAX_MULTIPLIER, "A perfect run must fill up")
		_assert(faster == 6 and is_equal_approx(run.speed(), RhythmRun.MAX_SPEED), "Every round must be faster, up to a limit (got %d)" % faster)
		# A press with no beat near only ends the combo; beats left alone cost a life each.
		run = RhythmRun.new(mode, lanes, life)
		run.combo = 4
		_assert(run.press(0)["type"] == "empty" and run.combo == 0 and run.life == 5.0, "A press between beats must only end the combo")
		run.clock = float(run.notes[0]["time"]) - 0.1
		var hit := run.press(run.notes[0]["lane"])
		_assert(hit["type"] == "hit" and not hit["perfect"] and run.score == RhythmRun.GOOD_POINTS, "A little early must be good, not perfect")
		var events: Array[Dictionary] = []
		while not run.is_over() and run.clock < 60.0:
			events.append_array(run.tick(0.05))
		_assert(events.size() == 5 and run.misses == 5 and run.is_over(), "Five missed beats must end this run")
		_assert(run.tick(1.0).is_empty() and run.press(0)["type"] == "empty", "Nothing may happen after the end")

	# The scenes.
	var items := SaveManager.get_merge_items().duplicate()
	var grand := SaveManager.get_grand().duplicate(true)
	var music := SaveManager.is_music_enabled()
	SaveManager.set_music_enabled(false)
	for mode: int in [GameMode.Mode.DANCE, GameMode.Mode.DJ, GameMode.Mode.BAND]:  # At the Record Shop and the Dance Studio now, and the festival.
		SaveManager.set_festival_tutorial_seen(mode, false)
		var scene := _festival_scene(mode)
		await get_tree().process_frame
		_assert(scene.is_tutorial_open(), "Mode %d must open its how-to card the first time" % mode)
		var from := scene.clock
		scene._process(1.0)
		_assert(scene.clock == from, "Mode %d must wait while the how-to card is open" % mode)
		scene.close_tutorial()
		_assert(SaveManager.is_festival_tutorial_seen(mode), "Mode %d must remember its how-to card" % mode)
		scene.start_run(7)
		scene.set_process(false)
		_assert(not scene.is_tutorial_open(), "Mode %d must not open its how-to card again" % mode)
		await get_tree().process_frame
		match mode:
			GameMode.Mode.DANCE:
				_play_dance(scene)
			GameMode.Mode.DJ:
				_play_dj(scene)
			GameMode.Mode.BAND:
				_play_band(scene)
		await get_tree().process_frame  # Painted once in this state.
		var cash := SaveManager.get_cash()
		var score := scene.current_score()
		_assert(score > 0, "Mode %d must have paid points" % mode)
		for i in range(1000):
			if scene.is_over():
				break
			scene._process(0.1)
			score = scene.current_score()
		_assert(scene.is_over() and scene._over_layer.visible, "Mode %d must end by itself when nothing is done" % mode)
		_assert(SaveManager.get_cash() == cash + Economy.cash_for_run(score) and SaveManager.get_high_score(mode as GameMode.Mode) >= score, "Mode %d must pay and count for the best score" % mode)
		await get_tree().process_frame
		scene._on_again_pressed()
		_assert(not scene.is_over() and scene.current_score() == 0, "Play Again must start mode %d afresh" % mode)
		scene.queue_free()
		await get_tree().process_frame

		# Forest challenge.
		_assert(Economy.FOREST_CHALLENGE_MODES.has(mode) and Economy.FOREST_CHALLENGE_TARGETS.has(mode) and DailyMissions.SCORE_GOALS.has(mode), "Mode %d must be in forest challenges and missions" % mode)
		var forest := Vector2i(40, 40)
		SaveManager.set_merge_items({forest: MergeBoard.FOREST})
		SceneManager.forest_challenge = {"cell": forest, "target": 1, "mode": mode}
		var ch := _festival_scene(mode)
		await get_tree().process_frame
		_assert(ch._challenge_label.visible, "Mode %d must show a forest challenge's target" % mode)
		if mode == GameMode.Mode.DANCE:
			ch.board.score = 5
		else:
			ch.run.score = 5
		ch._end_run()
		_assert(not SaveManager.get_merge_items().has(forest) and SceneManager.forest_challenge.is_empty(), "Beating the target in mode %d must clear the forest" % mode)
		ch.queue_free()
		await get_tree().process_frame
		SceneManager.forest_result = {}
	SaveManager.set_music_enabled(music)

	# The festival's popup, Quick Play and the missions, once it's finished.
	var id := MergeBoard.FESTIVAL
	var at := Vector2i(0, 0)
	for done in [false, true]:
		SaveManager.set_merge_items({}, true)
		SaveManager.set_merge_items({at: id}, true, null, null, {at: {"phase": 2 if done else 1, "work": 0.0, "hired": 0}})
		_assert(MergeGrand.any_open(id) == done and not MergeGrand.any_open(MergeBoard.BUSH), "Only the finished building is open")
		var quick := QuickPlayModal.new()
		get_tree().root.add_child(quick)
		quick.open()
		await get_tree().process_frame
		var asked := {}
		for d in range(120):
			for m in DailyMissions.generate("2027-05-%02d" % (d % 28 + 1) + str(d)):
				asked[int(m["mode"])] = true
		for mode in GameMode.FESTIVAL:
			_assert(QuickPlayModal.is_unlocked(mode) == done and (quick.get_row_button(mode) != null) == done, "Quick Play must have mode %d only once the festival is finished" % mode)
			_assert(asked.has(mode) == done, "Missions for mode %d must only come up once the festival is finished" % mode)
		quick.queue_free()
		var home: Control = (load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
		get_tree().root.add_child(home)
		await get_tree().process_frame
		home._on_item_tapped(id, Vector2.ZERO, at)
		_assert(home._festival_modal.is_open() == done and home._grand_modal.is_open() != done, "Tapping the festival must open its games once it's finished")
		if done:
			_assert(home._festival_modal._subtitle_label.text.contains(Loc.t("merge.guitar_2")), "With all its games moved, the festival must say where they are")
		home.queue_free()
		await get_tree().process_frame
	SaveManager.set_merge_items({}, true)
	SaveManager.set_merge_items(items, true, null, null, grand)
	await get_tree().process_frame


func _test_protect_the_fruit() -> void:
	# The rules: buying and merging.
	var g := FruitGuard.new(5)
	var spot := Vector2i(2, 3)
	_assert(g.buy(FruitGuard.APPLE, spot) and g.gold == 150.0 and not g.buy(FruitGuard.HONEY, spot) and g.gold == 150.0, "A cat costs its price, and another kind can't go on top of it")
	_assert(g.buy(FruitGuard.APPLE, spot) and g.units[spot]["level"] == 2, "The same cat on top must merge")
	_assert(not g.buy(FruitGuard.APPLE, spot) and not g.buy(FruitGuard.APPLE, Vector2i(5, 0)), "A level 1 can't merge into a level 2, nor stand off the green")
	_assert(g.buy(FruitGuard.APPLE, Vector2i(0, 0)) and g.buy(FruitGuard.APPLE, Vector2i(0, 0)) and not g.buy(FruitGuard.HAY, Vector2i(1, 1)), "Without gold nothing can be bought")
	_assert(not g.merge(spot, spot) and g.merge(Vector2i(0, 0), spot) and g.units[spot]["level"] == 3 and g.units.size() == 1, "Two alike on the green must merge into one")
	g.units[Vector2i(1, 1)] = g.units[spot].duplicate()
	_assert(not g.merge(Vector2i(1, 1), spot), "Level 3 is the top")

	# Honey slows, a pumpkin takes the pot off, and rats steal.
	g = FruitGuard.new(5)
	g.next_wave = 999.0
	g._add_rat(FruitGuard.STREET, 1, 9)
	g._add_rat(FruitGuard.STREET, 3, 9)
	g._land({"kind": FruitGuard.HONEY, "level": 1, "col": 1}, g.rats[0])
	g.tick(1.0)
	_assert(is_equal_approx(g.rats[0]["walked"], g.rats[1]["walked"] * FruitGuard.HONEY_SPEED) and g.rats[0]["slow"] > 0.0, "Honey must slow a rat down")
	g.rats.clear()
	g._add_rat(FruitGuard.POT, 1, 1)
	var hp: float = g.rats[0]["hp"]
	g._land({"kind": FruitGuard.APPLE, "level": 1, "col": 1}, g.rats[0])
	_assert(is_equal_approx(hp - g.rats[0]["hp"], 3.0 * FruitGuard.POT_SHIELD), "A pot must hold off apples")
	g._land({"kind": FruitGuard.PUMPKIN, "level": 1, "col": 1}, g.rats[0])
	_assert(not g.rats[0]["pot"], "A pumpkin must knock the pot off")
	g.rats[0]["y"] = FruitGuard.STEAL_Y
	var stolen := g.tick(0.05).filter(func(e: Dictionary) -> bool: return e["type"] == "steal")
	_assert(stolen.size() == 1 and stolen[0]["fruits"] == [2] and g.fruits_left() == 9 and g.rats.is_empty(), "A rat must take a fruit from the box of its column")

	# A blocker holds a rat up, a goldfish pays, and the jukebox speeds up what's around it.
	g = FruitGuard.new(5)
	g.next_wave = 999.0
	g.gold = 1000.0
	g.buy(FruitGuard.HAY, Vector2i(0, 1))
	g._add_rat(FruitGuard.STREET, 0, 1)
	var bites := 0
	for i in range(200):
		bites += g.tick(0.05).filter(func(e: Dictionary) -> bool: return e["type"] == "bite").size()
	_assert(bites > 2 and g.rats[0]["biting"] and g.rats[0]["y"] < 1.0 and g.units[Vector2i(0, 1)]["hp"] < 80.0, "Hay must hold a rat up while it's being eaten")
	g.buy(FruitGuard.FISH_BOWL, Vector2i(4, 4))
	g.buy(FruitGuard.FISH_BOWL, Vector2i(2, 4))
	g.buy(FruitGuard.JUKEBOX, Vector2i(1, 3))
	var coins := {}
	for i in range(1200):
		for e in g.tick(0.05):
			if e["type"] == "coin":
				coins[e["cell"].x] = int(coins.get(e["cell"].x, 0)) + 1
	_assert(int(coins[4]) == 10 and int(coins[2]) >= 14, "A goldfish must bring gold, more often by a jukebox (got %s)" % coins)
	for number in range(1, 21):
		var kinds := g.kinds_in(number)
		_assert(kinds.has(FruitGuard.KING) == (number % 5 == 0) and FruitGuard.rat_hp(FruitGuard.STREET, number + 1) > FruitGuard.rat_hp(FruitGuard.STREET, number), "Every 5th wave has the King, and every wave is tougher")

	# The scene, played by touch.
	var mode := GameMode.Mode.GUARD
	var items := SaveManager.get_merge_items().duplicate()
	var grand := SaveManager.get_grand().duplicate(true)
	var music := SaveManager.is_music_enabled()
	SaveManager.set_music_enabled(false)
	SaveManager.set_festival_tutorial_seen(mode, false)
	var scene := _festival_scene(mode)
	await get_tree().process_frame
	_assert(scene.is_tutorial_open(), "Protect the Fruit must open its how-to card the first time")
	scene._process(1.0)
	_assert(scene.guard.time == 0.0, "The rats must wait while the how-to card is open")
	scene.close_tutorial()
	_assert(SaveManager.is_festival_tutorial_seen(mode) and not scene.is_tutorial_open(), "The how-to card must be remembered")
	scene.start_run(7)
	scene.set_process(false)
	var up := Vector2(0, scene._up_shift())
	var card := func(i: int) -> Vector2: return scene._to_screen(scene.card_middle(i) + up)
	var on := func(cell: Vector2i) -> Vector2: return scene._to_screen(scene._feet(cell) - Vector2(0, 2) + up)
	var drag := func(from: Vector2, to: Vector2) -> void:
		scene._on_pad_input(_touch_event(from, true))
		var move := InputEventScreenDrag.new()
		move.position = to
		scene._on_pad_input(move)
		scene._on_pad_input(_touch_event(to, false))
	var guard: FruitGuard = scene.guard
	guard.gold = 400.0
	drag.call(card.call(0), on.call(Vector2i(1, 2)))
	_assert(guard.units.has(Vector2i(1, 2)) and guard.gold == 350.0, "Dragging a card onto the green must place a cat")
	drag.call(card.call(0), on.call(Vector2i(1, 2)))
	_assert(guard.units[Vector2i(1, 2)]["level"] == 2, "Dragging a card onto the same cat must merge")
	drag.call(card.call(2), card.call(4))
	_assert(guard.units.size() == 1 and guard.gold == 300.0, "Letting go off the green must cost nothing")
	scene._on_pad_input(_touch_event(card.call(3), true))
	scene._on_pad_input(_touch_event(card.call(3), false))
	_assert(scene._picked == FruitGuard.HAY and guard.gold == 300.0, "A tapped card must wait for a cell")
	var tap: Vector2 = scene._to_screen(scene._feet(Vector2i(3, 1)) - Vector2(0, 12) + up)
	scene._on_pad_input(_touch_event(tap, true))
	scene._on_pad_input(_touch_event(tap, false))
	_assert(guard.units.has(Vector2i(3, 1)) and scene._picked.is_empty(), "A tap on a cell must place the tapped card")
	drag.call(card.call(1), on.call(Vector2i(0, 4)))
	drag.call(card.call(1), on.call(Vector2i(4, 4)))
	drag.call(on.call(Vector2i(0, 4)), on.call(Vector2i(4, 4)))
	_assert(guard.units.size() == 3 and guard.units[Vector2i(4, 4)]["level"] == 2, "Dragging a cat onto one like it must merge them")
	guard.wave = 4
	guard.next_wave = 0.1
	guard._add_rat(FruitGuard.STREET, 1, 1)
	scene._process(0.2)
	_assert(guard.wave == 5 and scene._wave_label.text.contains("5"), "The wave must be on the screen")
	var shown := {}
	for i in range(3000):
		if scene.is_over():
			break
		if i % 50 == 0 and not guard.rats.is_empty():
			guard.rats[0]["slow"] = 2.0
			await get_tree().process_frame  # Painted in every kind of state.
		scene._process(0.1)
		shown["fallen"] = shown.has("fallen") or not scene._fallen.is_empty()
		for thief in scene._thieves:
			shown["thief"] = true
	_assert(scene.is_over() and scene._over_layer.visible and guard.fruits_left() == 0, "It must end once all the fruit is gone")
	_assert(guard.beaten > 0 and shown.has("fallen") and shown.has("thief"), "Rats must have been beaten and have stolen on the way")
	_assert(SaveManager.get_high_score(mode) >= guard.score and guard.score > 0, "The run must count for the best score")
	scene._on_again_pressed()
	_assert(not scene.is_over() and scene.current_score() == 0 and scene.guard.fruits_left() == 10, "Play Again must start afresh")
	scene.queue_free()
	await get_tree().process_frame

	# Forest challenge.
	var forest := Vector2i(40, 40)
	SaveManager.set_merge_items({forest: MergeBoard.FOREST})
	SceneManager.forest_challenge = {"cell": forest, "target": 1, "mode": mode}
	var ch := _festival_scene(mode)
	await get_tree().process_frame
	_assert(MergeBoard.challenge_scene(mode) == SceneManager.GUARD_SCENE and ch._challenge_label.visible, "A forest challenge must show its target")
	ch.guard.score = 5
	ch._end_run()
	_assert(not SaveManager.get_merge_items().has(forest), "Beating the target must clear the forest")
	ch.queue_free()
	await get_tree().process_frame
	SceneManager.forest_result = {}
	SaveManager.set_music_enabled(music)

	# The market's popup, Quick Play and the missions, once it's finished.
	var id := MergeBoard.HARVEST
	var plots := SaveManager.get_merge_plots()
	SaveManager.set_merge_plots([Vector2i.ZERO, Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)] as Array[Vector2i])  # It's 9x9.
	for done in [false, true]:
		SaveManager.set_merge_items({}, true)
		SaveManager.set_merge_items({Vector2i.ZERO: id}, true, null, null, {Vector2i.ZERO: {"phase": 3 if done else 1, "work": 0.0, "hired": 0}})
		_assert(not QuickPlayModal.is_unlocked(mode), "Protect the Fruit needs a Fruit Farm, not the market")
		var home: Control = (load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
		get_tree().root.add_child(home)
		await get_tree().process_frame
		home._on_item_tapped(id, Vector2.ZERO, Vector2i.ZERO)
		_assert(home._harvest_modal.is_open() == done and home._grand_modal.is_open() != done and not home._festival_modal.is_open(), "Tapping the market must open its games once it's finished")
		if done:
			for shop: int in [MergeBoard.CHEESE_SHOP, MergeBoard.JUICE_BAR]:
				_assert(home._harvest_modal._subtitle_label.text.contains(Loc.t(GameShops.name_key(shop + 1))) and home._harvest_modal._buttons.is_empty(), "The market must say where its games have gone")
		home.queue_free()
		await get_tree().process_frame
	SaveManager.set_merge_items({}, true)
	SaveManager.set_merge_plots(plots)
	SaveManager.set_merge_items(items, true, null, null, grand)
	await get_tree().process_frame


func _touch_event(at: Vector2, down: bool, finger: int = 0) -> InputEventScreenTouch:
	var e := InputEventScreenTouch.new()
	e.position = at
	e.index = finger
	e.pressed = down
	return e


func _play_dance(scene: FestivalGame) -> void:
	var board: DanceBoard = scene.board
	for cell in board.tiles:
		board.tiles[cell] = (cell.x + cell.y) % 2 + 2
	for x in range(5):
		board.tiles[Vector2i(x, 3)] = 1
	var spot := func(x: int) -> Vector2: return scene._to_screen(scene._corner(Vector2i(x, 3)) + Vector2(12, 12))
	scene._on_pad_input(_touch_event(spot.call(0), true))
	var drag := InputEventScreenDrag.new()
	drag.position = spot.call(4)
	scene._on_pad_input(drag)  # In one jump, as a fast finger.
	_assert(board.path.size() == 5 and scene._held.size() == 5 and scene._rings.size() >= 5 and scene._count_label.visible, "A quick slide must hold every tile on its way (got %d)" % board.path.size())
	var ghost := InputEventMouseButton.new()
	ghost.device = InputEvent.DEVICE_ID_EMULATION
	ghost.button_index = MOUSE_BUTTON_LEFT
	ghost.position = spot.call(4)
	scene._on_pad_input(ghost)
	_assert(board.path.size() == 5, "The mouse made up from a touch must be left out")
	scene._on_pad_input(_touch_event(spot.call(4), false))
	_assert(board.score == DanceBoard.points_for(5) and scene._cheer > 0.0 and board.tiles[Vector2i(0, 3)] == DanceBoard.WHITE, "Letting go must turn the chain white and make the cats cheer")
	_assert(scene._held.is_empty() and scene._loose.is_empty(), "A chain that scored must not go back down")
	scene._process(0.1)
	_assert(not scene._bits.is_empty(), "Notes must fly off a chain that scored")
	scene._process(scene.WHITE_TIME)
	_assert(not board.tiles.values().has(DanceBoard.WHITE), "The white tiles must change into new colours")


func _play_dj(scene: FestivalGame) -> void:
	var run: RhythmRun = scene.run
	var here := func() -> int: return scene._crowd.filter(func(c: Dictionary) -> bool: return c["state"] == scene.HERE or c["state"] == scene.ARRIVING).size()
	_assert(here.call() == int(run.life), "The crowd must have as many cats as there are lives")
	var start := int(run.life)
	var tap := func(lane: int, finger: int) -> void: scene._on_pad_input(_touch_event(scene._to_screen(Vector2(30 + 40 * lane, scene._desk_y - 20)), true, finger))
	while run.hits < 8:
		scene._process(0.02)
		for n in run.notes.duplicate():
			if n["state"] == RhythmRun.WAITING and float(n["time"]) <= run.clock:
				tap.call(n["lane"], n["lane"])
	_assert(run.misses == 0 and int(run.life) == start + 1 and here.call() == start + 1, "Eight beats in a row must bring another cat")
	while run.misses == 0:
		scene._process(0.02)
	_assert(int(run.life) == start and here.call() == start and scene._crowd.any(func(c: Dictionary) -> bool: return c["state"] == scene.ANGRY), "A missed beat must make a cat angry")
	# Two fingers at once.
	run.notes.clear()
	for lane in [0, 3]:
		run._add(run.clock, lane)
	var hits := run.hits
	tap.call(0, 0)
	tap.call(3, 1)
	_assert(run.hits == hits + 2, "Two fingers must hit two lanes")


func _play_band(scene: FestivalGame) -> void:
	var run: RhythmRun = scene.run
	while run.hits < 6:
		scene._process(0.02)
		for n in run.notes.duplicate():
			if n["state"] == RhythmRun.WAITING and float(n["time"]) <= run.clock:
				scene._on_pad_input(_touch_event(scene._to_screen(Vector2(30 + 60 * int(n["lane"]), scene._neck_y + 150)), true))
	_assert(run.misses == 0 and run.life > float(scene.LIFE["start"]), "Hit notes must lift the mood")
	while run.misses == 0:
		scene._process(0.02)
	_assert(scene._throws.size() == 1, "A missed note must get a fruit thrown")
	var target: int = scene._throws[0]["at"]
	for i in range(5):
		scene._move_fruit(0.18)
	_assert(scene._throws.is_empty() and scene._hurt[target] < scene.HURT_TIME and scene._splats.size() == 1, "The fruit must hit that cat of the band")


## Simplify Mode: flat isometric shapes on the island, exact footprint picking, hidden customers,
## and clean restoration when turned off.
func _test_simplify_mode() -> void:
	var prev_items := SaveManager.get_merge_items()
	var prev_cash := SaveManager.get_cash()

	_assert(PixelIcons.has_icon("flat"), "PixelIcons must define the 'flat' icon for Simplify Mode")
	for id in range(MergeBoard.ITEM_TEXTURES.size()):
		var tex := MergeBoard.simple_item_texture(id)
		var d := MergeBoard.item_dims(id)
		var expected_size := Vector2i((d.x + d.y) * 16, (d.x + d.y) * 8)
		_assert(tex != null and tex.get_size() == Vector2(expected_size), "Flat texture for item %d must match exact footprint %s" % [id, str(expected_size)])
		var img := tex.get_image()
		var center_px := img.get_pixel(expected_size.x / 2, expected_size.y / 2)
		_assert(center_px.a > 0.9, "Flat texture for item %d must be opaque at its center" % id)

	# Place a tall 2x2 Juice Store in front of a 1x1 Box, plus a Bush, Dojo, Path and Hedge.
	var store_cell := Vector2i(3, 3)
	var behind_box := Vector2i(2, 2)
	var empty_behind := Vector2i(2, 3)
	var path_a := Vector2i(5, 3)
	var path_b := Vector2i(6, 3)
	var hedge_cell := Vector2i(5, 4)
	var bush_cell := Vector2i(0, 0)
	var dojo_cell := Vector2i(0, 5)
	SaveManager.set_merge_items({
		store_cell: MergeBoard.JUICE_STAND + 5,
		behind_box: MergeBoard.BOX,
		path_a: MergeBoard.PATH,
		path_b: MergeBoard.PATH,
		hedge_cell: MergeBoard.HEDGE,
		bush_cell: MergeBoard.BUSH,
		dojo_cell: MergeBoard.DOJO,
	}, true)
	var scene: Node = (ResourceLoader.load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	add_child(scene)
	await get_tree().process_frame
	var board: MergeBoard = scene._board

	_assert(not board.is_simplify_mode(), "Simplify Mode must default to OFF")
	_assert(scene._simplify_button != null and scene._simplify_button.visible, "Simplify Mode switch must be visible on the island HUD")

	# Turn Simplify Mode ON via the HUD switch.
	scene._simplify_button.pressed.emit()
	_assert(board.is_simplify_mode(), "Pressing the HUD switch must turn Simplify Mode ON")
	for cell in board._items.keys():
		var spr: Sprite2D = board._items[cell]
		var id := int(spr.get_meta("level"))
		var expected_tex := MergeBoard.simple_item_texture(id)
		_assert(spr.texture == expected_tex, "Board sprite at %s must use flat simplified texture" % str(cell))
		_assert(spr.offset == -MergeBoard.item_anchor(expected_tex), "Board sprite offset at %s must match flat texture anchor" % str(cell))

	# Footprint-exact picking: tall building at (3,3) must not occlude (2,2) or empty (2,3) behind it.
	_assert(board._pick_cell(board.cell_to_local(behind_box)) == behind_box, "In Simplify Mode, tapping behind a tall building must pick the box behind it")
	_assert(board._pick_cell(board.cell_to_local(Vector2i(4, 4))) == store_cell, "In Simplify Mode, tapping any footprint tile must pick the 2x2 store anchor")
	_assert(board._pick_cell(board.cell_to_local(empty_behind)) == empty_behind, "In Simplify Mode, tapping an empty tile behind a tall building must not pick the building")

	# Autotile preservation while Simplify Mode is ON.
	board._save_board()
	board._refresh_autotiles()
	_assert((board._items[path_a] as Sprite2D).texture == MergeBoard.simple_item_texture(MergeBoard.PATH), "Refreshing autotiles in Simplify Mode must keep flat path texture")
	_assert((board._items[hedge_cell] as Sprite2D).texture == MergeBoard.simple_item_texture(MergeBoard.HEDGE), "Refreshing autotiles in Simplify Mode must keep flat hedge texture")

	# Stash drag uses simplified texture while Simplify Mode is ON.
	var drag_screen := board.get_global_transform_with_canvas() * board.cell_to_local(Vector2i(5, 5))
	board.begin_stash_drag(MergeBoard.FOUNTAIN, drag_screen)
	_assert(board._ext_drag != null and board._ext_drag.texture == MergeBoard.simple_item_texture(MergeBoard.FOUNTAIN), "Dragging from stash in Simplify Mode must show flat texture")
	board.end_stash_drag()

	# Customers spawn hidden in Simplify Mode, and "inside" Dojo cats stay hidden when toggled OFF.
	var cust: MergeCustomers = board._customers
	_assert(cust.try_spawn(), "Customer spawning must still work during Simplify Mode")
	var walking_cat: Dictionary = cust._customers[cust._customers.size() - 1]
	_assert(not (walking_cat["sprite"] as Sprite2D).visible, "Customers must be hidden while Simplify Mode is ON")
	var inside_sprite := Sprite2D.new()
	inside_sprite.texture = MergeCustomers.SHEET
	inside_sprite.hframes = MergeCustomers.COLUMNS
	inside_sprite.vframes = MergeCustomers.VARIANTS
	board.get_items_layer().add_child(inside_sprite)
	cust._customers.append({"sprite": inside_sprite, "item": board._items[dojo_cell], "seat": 0, "variant": 0, "state": "inside", "t": 0.0, "door": Vector2.ZERO})
	inside_sprite.visible = false

	# Turn Simplify Mode OFF via the HUD switch.
	scene._simplify_button.pressed.emit()
	_assert(not board.is_simplify_mode(), "Pressing the HUD switch again must turn Simplify Mode OFF")
	_assert((walking_cat["sprite"] as Sprite2D).visible, "Turning Simplify Mode OFF must show visible customers again")
	_assert(not inside_sprite.visible, "Turning Simplify Mode OFF must keep Dojo-inside customers hidden")
	for cell in board._items.keys():
		var spr: Sprite2D = board._items[cell]
		var id := int(spr.get_meta("level"))
		var expected_normal := MergeBoard.item_texture(id, board.autotile_mask(cell, id)) if MergeBoard.AUTOTILE_ITEMS.has(id) else MergeBoard.item_texture(id)
		_assert(spr.texture == expected_normal, "Turning Simplify Mode OFF must restore normal texture at %s" % str(cell))
		_assert(spr.offset == -MergeBoard.item_anchor(expected_normal), "Turning Simplify Mode OFF must restore normal offset at %s" % str(cell))

	scene.queue_free()
	SaveManager.set_merge_items(prev_items, true)
	SaveManager.spend_cash(SaveManager.get_cash())
	SaveManager.add_cash(prev_cash)
	await get_tree().process_frame

## Camera Only: a drag that starts on a building moves the view and leaves the building alone; taps still work.
func _test_camera_only() -> void:
	var prev_items := SaveManager.get_merge_items()
	var prev_piers := SaveManager.get_piers()
	var box := Vector2i(3, 3)
	var stand := Vector2i(5, 5)
	SaveManager.set_merge_items({box: MergeBoard.BOX, stand: MergeBoard.JUICE_STAND}, true)
	var scene: Node = (ResourceLoader.load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	add_child(scene)
	await get_tree().process_frame
	await get_tree().process_frame
	var board: MergeBoard = scene._board
	board.get_customers().set_process(false)
	var tapped: Array[Vector2i] = []
	board.item_tapped.connect(func(_id: int, _at: Vector2, cell: Vector2i) -> void: tapped.append(cell))
	var button := func(at: Vector2, pressed: bool) -> void:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = pressed
		e.position = at
		board._unhandled_input(e)
	# Presses on the item at `from` and moves the finger by `by`; returns whether the item was picked up.
	var drag := func(from: Vector2i, by: Vector2) -> bool:
		var at: Vector2 = board.get_global_transform_with_canvas() * board.cell_to_local(from)
		button.call(at, true)
		for i in range(1, 5):
			var e := InputEventMouseMotion.new()
			e.position = at + by * i / 4.0
			board._unhandled_input(e)
		var lifted := board.is_dragging()
		button.call(at + by, false)
		return lifted

	_assert(not board.is_camera_only() and scene._camera_button.is_visible_in_tree(), "Camera Only must be off at first, with its button on the island")
	scene._camera_button.pressed.emit()
	_assert(board.is_camera_only(), "The button must turn Camera Only on")
	for cell: Vector2i in [box, stand]:
		var pan := board._pan
		var before := SaveManager.get_merge_items().duplicate()
		_assert(not drag.call(cell, Vector2(-60.0, 40.0)), "Camera Only must never pick up a building")
		_assert(board._pan.is_equal_approx(pan + Vector2(-60.0, 40.0)), "Camera Only must move the view by the drag, got %s" % (board._pan - pan))
		_assert(board._items.has(cell) and SaveManager.get_merge_items() == before, "Camera Only must leave the buildings where they are")
	_assert(tapped.is_empty(), "Looking around must not count as a tap")
	drag.call(stand, Vector2.ZERO)
	_assert(tapped.size() == 1 and tapped[0] == stand, "A tap must still open a building")

	# Off for the tutorial, which has the player drag things.
	scene.start_tutorial()
	_assert(not board.is_camera_only() and not scene._camera_button.visible, "The tutorial must start without Camera Only")
	scene._tutorial.finished.emit()
	scene._tutorial.queue_free()
	_assert(scene._camera_button.visible, "The button must come back after the tutorial")

	_assert(drag.call(box, Vector2(80.0, 0.0)), "With Camera Only off a drag must pick up the building again")

	# The row of buttons fits, in every language, with everything in it.
	var root := get_tree().root
	var size_before := root.size
	var lang_before: String = Loc.language
	for screen: Vector2i in [Vector2i(450, 800), Vector2i(450, 1000), Vector2i(1024, 768)]:
		root.size = screen
		for language in Loc.LANGUAGES:
			Loc.set_language(language)
			for all: bool in [false, true]:
				scene._clear_button.visible = all
				scene._layout()
				await get_tree().process_frame
				await get_tree().process_frame
				var end: float = scene._simplify_button.get_global_rect().end.x
				_assert(end <= root.get_visible_rect().size.x and scene._level_badge.get_global_rect().position.x >= 0.0, "The buttons must fit the screen (%s, %s, all: %s): %s" % [language, screen, all, end])
				_assert(all or language == "ru" or scene._simplify_label.visible, "Simplify must keep its name when there's room, which Russian has not (%s, %s)" % [language, screen])
	Loc.set_language(lang_before)
	root.size = size_before
	board.set_camera_only(false)
	scene.queue_free()
	SaveManager.set_merge_tutorial_done(true)
	SaveManager.set_merge_items(prev_items, true)
	SaveManager.set_piers(prev_piers)
	await get_tree().process_frame


## Popups in the fruit games must never cover the next fruit's bubble or the fruit waiting to fall,
## wherever it's held, not even while they come and go.
func _check_toasts(game: Node, where: String) -> void:
	game._toasts.clear()
	for title in ["Hi", "A very long name for a new fruit in some language"]:
		game._toasts.show_toast(title, "And a line under it", PixelIcons.get_icon("star"), UITheme.GOLD, 0.4)
	var jar_x: float = game._board.global_position.x
	var held := Rect2(jar_x - JarContainer.INNER_HALF_WIDTH, game._top_hud_bottom, JarContainer.INNER_HALF_WIDTH * 2.0, 150.0)
	var bubble: Rect2 = game._next_bubble.get_global_rect()
	var seen := 0
	for i in range(80):
		await get_tree().create_timer(0.02).timeout
		for c: Control in game._toasts.get_children():
			if c.is_queued_for_deletion():
				continue
			seen += 1
			var box := c.get_global_rect()
			if box.intersects(held) or box.intersects(bubble):
				_assert(false, "A popup must stay clear of the next fruits (%s): %s, held %s, bubble %s" % [where, box, held, bubble])
				return
	_assert(seen > 10, "The popups must have shown (%s)" % where)


## Landscape tablets: the wide arrangement, popups clear of the ad, and back again when it's turned.
func _test_wide_screens() -> void:
	_assert(WideLayout.is_tablet(Vector2i(2560, 1600), 280) and WideLayout.is_tablet(Vector2i(1536, 2048), 264), "Tablets must be told apart from phones")
	_assert(not WideLayout.is_tablet(Vector2i(1080, 2400), 420) and not WideLayout.is_tablet(Vector2i(1440, 3200), 515) and not WideLayout.is_tablet(Vector2i(800, 1280), 0), "Phones (and unknown screens) must stay upright")
	var root := get_tree().root
	var before := root.size
	for wide_size: Vector2i in [Vector2i(1280, 800), Vector2i(1024, 768)]:
		root.size = Vector2i(450, 800)
		await get_tree().process_frame
		var home: Node = load("res://scenes/merge/merge_game.tscn").instantiate()
		add_child(home)
		await get_tree().process_frame
		await get_tree().process_frame
		_assert(not WideLayout.is_wide(root), "An upright phone must not count as wide")
		var phone_store: Rect2 = home._store_button.get_global_rect()
		root.size = wide_size
		AdManager.set_simulated_banner_height_pixels(90)
		await get_tree().process_frame
		await get_tree().process_frame
		var view := root.get_visible_rect()
		var free := Rect2(0.0, WideLayout.top_inset(root), view.size.x, view.size.y - WideLayout.top_inset(root))
		_assert(WideLayout.is_wide(root) and free.position.y > 100.0, "A landscape tablet must count as wide, with room kept for the ad")
		_assert(home._box_button.get_global_rect().end.x - home._store_button.get_global_rect().position.x <= home.NAV_WIDTH + 1.0, "The island's buttons must stay together on a wide screen")
		var popups := {home._store_modal: [], home._potion_modal: [], home._quick_modal: [], home._settings_modal: [], home._language_modal: [], home._skin_modal: [], home._leaderboard_modal: [], home._power_up_modal: [], home._missions_modal: [], home._juice_modal: [MergeBoard.JUICE_STAND, 0], home._festival_modal: ["grand.show_rock"], home._harvest_modal: ["grand.show_rock"], home._box_modal: []}
		for popup: Control in popups:
			popup.callv("open", popups[popup])
			await get_tree().create_timer(0.4).timeout
			var card: Rect2 = popup._card.get_global_rect()
			_assert(free.grow(1.0).encloses(card), "%s must fit under the ad on a %s screen, got %s in %s" % [popup.get_script().get_global_name(), wide_size, card, free])
			_assert(absf(card.get_center().x - view.size.x * 0.5) < 2.0, "%s must be in the middle" % popup.get_script().get_global_name())
			popup.close()
			await get_tree().create_timer(0.2).timeout
		_assert(home._store_modal._list.columns == 2 and home._quick_modal._list.columns == 2, "Shops and Quick Play must use two columns on a wide screen")
		root.size = Vector2i(450, 800)
		AdManager.set_simulated_banner_height_pixels(-1)
		await get_tree().process_frame
		await get_tree().process_frame
		home._festival_modal.open("grand.show_rock")
		root.size = Vector2i(768, 1024)
		AdManager.set_simulated_banner_height_pixels(90)
		await get_tree().create_timer(0.4).timeout
		_assert(home._festival_modal._card.get_global_rect().position.y >= WideLayout.top_inset(root), "The ad must not cover a tall popup on an upright tablet")
		home._festival_modal.close()
		root.size = Vector2i(450, 800)
		AdManager.set_simulated_banner_height_pixels(-1)
		await get_tree().process_frame
		await get_tree().process_frame
		_assert(home._store_button.get_global_rect().is_equal_approx(phone_store) and home._store_modal._list.columns == 1, "Turned back upright, the island must look as before")
		home.queue_free()
		await get_tree().process_frame

		# Frenzy has the tallest top bar: the jar must still fit, clear of the fruit guide.
		SceneManager.selected_mode = GameMode.Mode.FRENZY
		var game: Node = load("res://scenes/game/game.tscn").instantiate()
		add_child(game)
		await get_tree().process_frame
		await get_tree().process_frame
		var strip: Rect2 = game._fruit_guide.get_global_rect()
		root.size = wide_size
		AdManager.set_simulated_banner_height_pixels(90)
		await get_tree().process_frame
		await get_tree().process_frame
		var jar_left: float = game._board.global_position.x - JarContainer.INNER_HALF_WIDTH - 24.0  # The glass drawn around the inside.
		await _check_toasts(game, "%s" % wide_size)
		_assert(game._board.global_position.y + JarContainer.FLOOR_Y < view.size.y, "The whole Frenzy jar must be on a %s screen" % wide_size)
		var guide: Rect2 = game._fruit_guide.get_global_rect()
		_assert(guide.end.x < jar_left and view.encloses(guide) and guide.position.y > game._pause_button.get_global_rect().end.y, "The fruit guide must stand beside the jar, got %s" % guide)
		root.size = Vector2i(450, 800)
		AdManager.set_simulated_banner_height_pixels(-1)
		await get_tree().process_frame
		await get_tree().process_frame
		await _check_toasts(game, "phone")
		_assert(game._fruit_guide.get_global_rect().is_equal_approx(strip), "Turned back upright, the fruit guide must be a strip again")
		get_tree().paused = false
		game.queue_free()
		await get_tree().process_frame

		root.size = wide_size
		AdManager.set_simulated_banner_height_pixels(90)
		await get_tree().process_frame
		for path in [SceneManager.JUMBLE_SCENE, SceneManager.SKEWER_SCENE]:
			var puzzle_game: Node = load(path).instantiate()
			add_child(puzzle_game)
			await get_tree().process_frame
			await get_tree().process_frame
			var board: Rect2 = puzzle_game._board.get_global_rect()
			_assert(free.encloses(board) and board.position.x > puzzle_game._timer_back.get_global_rect().end.x, "%s must have its board beside the timer, got %s" % [path, board])
			puzzle_game.queue_free()
			await get_tree().process_frame
		var dance: Node = load(SceneManager.DANCE_SCENE).instantiate()
		add_child(dance)
		await get_tree().process_frame
		var first: Vector2 = dance._to_screen(dance._corner(Vector2i.ZERO))
		var last: Vector2 = dance._to_screen(dance._corner(Vector2i(6, 6)) + Vector2(24, 24))
		_assert(free.has_point(first) and free.has_point(last), "The whole dance floor must be on a %s screen" % wide_size)
		dance.queue_free()
		await get_tree().process_frame
		var guard: Node = load(SceneManager.GUARD_SCENE).instantiate()
		add_child(guard)
		await get_tree().process_frame
		var gate: Vector2 = guard._to_screen(Vector2(0, guard._row(guard.GRID_Y - 40)))
		var card: Vector2 = guard._to_screen(guard.card_middle(5) + Vector2(14, 23 + guard._up_shift()))
		_assert(free.has_point(gate) and free.has_point(card), "Protect the Fruit must fit from the fence to the cards on a %s screen" % wide_size)
		guard.queue_free()
		await get_tree().process_frame
		var whack: Node = load(SceneManager.WHACK_SCENE).instantiate()
		add_child(whack)
		await get_tree().process_frame
		var field_top: Vector2 = whack._to_screen(Vector2(0, whack._row(whack.HOLE_Y - 40)))
		var field_end: Vector2 = whack._to_screen(whack.CAT_FEET + Vector2(90, whack._up_shift()))
		_assert(free.has_point(field_top) and free.has_point(field_end), "Whack-a-Rat must fit from the first burrows to the cat on a %s screen" % wide_size)
		whack.queue_free()
		await get_tree().process_frame
		var sip: Node = load(SceneManager.SIP_SCENE).instantiate()
		add_child(sip)
		await get_tree().process_frame
		var bubbles: Vector2 = sip._to_screen(Vector2(0, sip._row(sip.FIRST_ROW)))
		var feet: Vector2 = sip._to_screen(Vector2(180, sip._row(sip.FEET)))
		_assert(free.has_point(bubbles) and free.has_point(feet), "Juice Slide must fit from the orders to the cat on a %s screen" % wide_size)
		sip.queue_free()
		await get_tree().process_frame
		var holes: Node = load(SceneManager.ICE_HOLES_SCENE).instantiate()
		add_child(holes)
		await get_tree().process_frame
		var hats: Vector2 = holes._to_screen(Vector2(0, holes._row(holes.FIRST_ROW)))
		var sled: Vector2 = holes._to_screen(Vector2(180, holes._row(holes.LAST_ROW)))
		_assert(free.has_point(hats) and free.has_point(sled), "Patch the Ice must fit from the cats to the sled on a %s screen" % wide_size)
		holes.queue_free()
		await get_tree().process_frame
		var igloo: Node = load(SceneManager.IGLOO_SCENE).instantiate()
		add_child(igloo)
		await get_tree().process_frame
		var flag: Vector2 = igloo._to_screen(Vector2(0, igloo._row(igloo.FIRST_ROW)))
		var drop_end: Vector2 = igloo._to_screen(Vector2(180, igloo._row(igloo.LAST_ROW)))
		_assert(free.has_point(flag) and free.has_point(drop_end), "Build the Igloo must fit from the igloo to the buttons on a %s screen" % wide_size)
		igloo.queue_free()
		await get_tree().process_frame
		var fishing: Node = load(SceneManager.HOOK_SCENE).instantiate()
		add_child(fishing)
		await get_tree().process_frame
		_assert(free.has_point(fishing._to_screen(fishing.CAT_AT + Vector2(0, fishing._sea))) and free.has_point(fishing._to_screen(Vector2(180, fishing._bar_top + fishing._bar_h + 5.0))) and fishing._bar_h > 120.0, "Hook a Fish must fit from the cat's hat to the end of the bar on a %s screen" % wide_size)
		fishing.queue_free()
		var ski: Node = load(SceneManager.SKI_SCENE).instantiate()
		add_child(ski)
		await get_tree().process_frame
		var coco: Node = load(SceneManager.COCO_SCENE).instantiate()
		add_child(coco)
		await get_tree().process_frame
		var hat: Vector2 = coco._to_screen(Vector2(0, coco._row(coco.TOP_ROW)))
		var sign_end: Vector2 = coco._to_screen(Vector2(180, coco._row(coco.LAST_ROW)))
		_assert(free.has_point(hat) and free.has_point(sign_end), "Lucky Coco must fit from the cat's hat to the sign on a %s screen" % wide_size)
		coco.queue_free()
		await get_tree().process_frame
		var tiles: Node = load(SceneManager.PYRAMID_SCENE).instantiate()
		add_child(tiles)
		await get_tree().process_frame
		var tip: Vector2 = tiles._to_screen(Vector2(0, tiles._row(tiles.FIRST_ROW)))
		var paws: Vector2 = tiles._to_screen(Vector2(180, tiles._row(tiles.LAST_ROW)))
		_assert(free.has_point(tip) and free.has_point(paws), "Pyramid Tiles must fit from the tip to the cats' feet on a %s screen" % wide_size)
		tiles.queue_free()
		await get_tree().process_frame
		var shooter: Node = load(SceneManager.SHOOTER_SCENE).instantiate()
		add_child(shooter)
		await get_tree().process_frame
		var leaves: Vector2 = shooter._to_screen(Vector2(0, shooter._row(shooter.FIRST_ROW)))
		var plank: Vector2 = shooter._to_screen(Vector2(180, shooter._row(shooter.PLANK_AT.y + 26.0)))
		_assert(free.has_point(leaves) and free.has_point(plank), "Fruit Shooter must fit from the leaves to the plank on a %s screen" % wide_size)
		shooter.queue_free()
		await get_tree().process_frame
		var ride: Node = load(SceneManager.CARAVAN_SCENE).instantiate()
		add_child(ride)
		await get_tree().process_frame
		_assert(free.has_point(ride._to_screen(Vector2(0, ride._row(ride.FIRST_ROW)))) and free.has_point(ride._to_screen(Vector2(180, ride._row(ride.LAST_ROW)))), "Cat Caravan must fit from the gate to the number of camels on a %s screen" % wide_size)
		ride.queue_free()
		await get_tree().process_frame
		var digging: Node = load(SceneManager.DIG_SCENE).instantiate()
		add_child(digging)
		await get_tree().process_frame
		var dig_hats: Vector2 = digging._to_screen(Vector2(0, digging._row(digging.FIRST_ROW)))
		var tray_end: Vector2 = digging._to_screen(Vector2(180, digging._row(digging.LAST_ROW)))
		_assert(free.has_point(dig_hats) and free.has_point(tray_end), "Treasure Dig must fit from the cats' hats to the tray on a %s screen" % wide_size)
		digging.queue_free()
		await get_tree().process_frame
		var haunted: Node = load(SceneManager.GHOST_SCENE).instantiate()
		add_child(haunted)
		await get_tree().process_frame
		_assert(free.has_point(haunted._to_screen(Vector2(0, haunted._row(haunted.FIRST_ROW)))) and free.has_point(haunted._to_screen(Vector2(180, haunted._row(haunted.LAST_ROW)))), "Ghost Light must fit from the highest ghosts to the cat's feet on a %s screen" % wide_size)
		haunted.queue_free()
		await get_tree().process_frame
		var maze: Node = load(SceneManager.MAZE_SCENE).instantiate()
		add_child(maze)
		await get_tree().process_frame
		_assert(free.has_point(maze._to_screen(Vector2(0, maze._row(maze.MAZE_ROW - 4)))) and free.has_point(maze._to_screen(Vector2(180, maze._row(maze.FRONT_ROW)))), "Haunted Labyrinth must show the whole maze on a %s screen" % wide_size)
		maze.queue_free()
		await get_tree().process_frame
		AdManager.set_simulated_banner_height_pixels(-1)
	SceneManager.selected_mode = GameMode.Mode.NORMAL
	root.size = before
	await get_tree().process_frame


## Treasure Dig: the rules, fields that never need a guess, and the scene by touch.
func _test_treasure_dig() -> void:
	# A careful player who only digs what the numbers prove always gets through.
	for seed_value in range(1, 13):
		var dig := TreasureDig.new(seed_value)
		var first := (seed_value * 11) % TreasureDig.SQUARES
		dig.level = seed_value  # Up to the most scorpions and beyond.
		var events := dig.dig(first)
		_assert(TreasureDig.count(dig.scorpions) == mini(7 + seed_value, TreasureDig.MOST_SCORPIONS), "Every level must have one more scorpion, up to the most")
		_assert(events[0]["type"] == "open" and (events[0]["squares"] as Array).size() >= 4 and (events[0]["squares"] as Array).size() <= TreasureDig.MOST_AT_FIRST and dig.found <= 1 and dig.numbers[first] == 0, "The first dig must be safe and open what's around it")
		var taken := dig.scorpions
		for t in dig.treasures:
			_assert(taken & int(t["bits"]) == 0, "Treasures and scorpions must not share squares")
			taken |= int(t["bits"])
		for s in range(TreasureDig.SQUARES):
			_assert(dig.numbers[s] == TreasureDig.count(TreasureDig.near(s) & dig.scorpions), "A number must count the scorpions around it")
		for i in range(60):
			if dig.is_done():
				break
			var known := dig.think()
			_assert(int(known["safe"]) != 0 and int(known["safe"]) & dig.scorpions == 0 and int(known["bad"]) & ~dig.scorpions == 0, "The numbers must always prove a safe square, and nothing wrong (seed %d)" % seed_value)
			if int(known["safe"]) == 0:
				break
			dig.dig(TreasureDig.squares_of(known["safe"])[0])
		_assert(dig.is_done() and dig.hearts == 3 and dig.found == 5, "A careful player must find all five treasures")
		_assert(dig.score == TreasureDig.count(dig.dug) + 110 + 50, "Points: 1 a square, the treasures, the level")
		_assert(dig.dig(TreasureDig.squares_of(dig.scorpions)[0]).is_empty(), "A finished level must not be dug any more")
		dig.next_level()
		_assert(dig.level == seed_value + 1 and dig.dug == 0 and not dig.laid and not dig.is_done(), "The next level must start with fresh sand")

	# Flags and stings.
	var rules := TreasureDig.new(3)
	_assert(rules.flag(0) and rules.has_flag(0) and rules.dig(0).is_empty() and not rules.laid, "A flag must keep its square from being dug")
	rules.flag(0)
	rules.dig(24)
	var bad := TreasureDig.squares_of(rules.scorpions)
	rules.flag(bad[3])
	_assert(rules.scorpions_left() == 7, "A flag must count one scorpion off")
	for i in range(3):
		_assert(not rules.is_over(), "Two stings must not end it")
		_assert(rules.dig(bad[i])[0]["type"] == "sting" and rules.hearts == 2 - i, "A scorpion must cost a heart")
		_assert(rules.dig(bad[i]).is_empty(), "And only once")
	_assert(rules.is_over() and rules.dig(bad[4]).is_empty(), "Three stings must end it")

	# The scene, played by touch.
	var mode := GameMode.Mode.DIG
	var music := SaveManager.is_music_enabled()
	var items := SaveManager.get_merge_items().duplicate()
	var grand := SaveManager.get_grand().duplicate(true)
	SaveManager.set_music_enabled(false)
	SaveManager.set_festival_tutorial_seen(mode, false)
	var scene := _festival_scene(mode)
	await get_tree().process_frame
	_assert(scene.is_tutorial_open(), "Treasure Dig must open its how-to card the first time")
	scene.close_tutorial()
	scene.start_run(7)
	scene.set_process(false)
	var touch := func(at: Vector2, down: bool, finger: int = 0) -> void:
		var event := _touch_event(scene._to_screen(Vector2(at.x, scene._row(at.y))), down)
		event.index = finger
		scene._on_pad_input(event)
	var tap := func(at: Vector2) -> void:
		touch.call(at, true)
		touch.call(at, false)
	var wait := func(seconds: float) -> void:
		for i in range(ceili(seconds / 0.05)):
			scene._process(0.05)
	var button := func(i: int) -> Vector2:
		return scene.BUTTONS_AT[i] + scene.BUTTON_SIZE * 0.5
	for s in range(TreasureDig.SQUARES):
		_assert(scene.square_at(scene.middle_of(s)) == s, "Every square must be where it's painted")
	_assert(scene.square_at(Vector2(9, 200)) == -1 and scene.square_at(Vector2(100, 322)) == -1, "Next to the sand there's no square")
	tap.call(scene.middle_of(24))
	_assert(not scene.pit.laid, "Sand that's still falling must not be dug")
	wait.call(1.1)
	touch.call(scene.middle_of(24), true)
	touch.call(scene.middle_of(40), true, 1)
	touch.call(scene.middle_of(40), false, 1)
	_assert(not scene.pit.laid, "A second finger must not dig")
	touch.call(scene.middle_of(24), false)
	_assert(scene.pit.laid and scene.pit.dug >> 24 & 1 == 1 and scene._has_sand(24), "A tap must dig, and the shovel comes first")
	wait.call(1.0)
	_assert(not scene._has_sand(24), "Then the sand must go")
	var hidden: Array[int] = TreasureDig.squares_of(scene.pit.scorpions)
	tap.call(button.call(1))
	tap.call(scene.middle_of(hidden[0]))
	_assert(scene.flagging and scene.pit.has_flag(hidden[0]) and scene.pit.hearts == 3, "With the flag on, a tap must put a flag there")
	tap.call(button.call(0))
	tap.call(scene.middle_of(hidden[0]))
	_assert(not scene.flagging and scene.pit.hearts == 3, "A square with a flag must not be dug by mistake")
	touch.call(scene.middle_of(hidden[1]), true)
	wait.call(0.5)
	touch.call(scene.middle_of(hidden[1]), false)
	_assert(scene.pit.has_flag(hidden[1]) and scene.pit.hearts == 3, "Holding a square must flag it, and letting go must not dig it")
	touch.call(scene.middle_of(hidden[2]), true)
	var drag := InputEventScreenDrag.new()
	drag.position = scene._to_screen(Vector2(90, scene._row(100)))
	scene._on_pad_input(drag)
	touch.call(Vector2(90, 100), false)
	_assert(scene.pit.hearts == 3, "A finger that moves away must not dig")
	# To the next level.
	for i in range(60):
		if scene.pit.is_done():
			break
		tap.call(scene.middle_of(TreasureDig.squares_of(scene.pit.think()["safe"])[0]))
		wait.call(0.3)
		await get_tree().process_frame  # Painted in every kind of state.
	_assert(scene.pit.is_done() and scene._clear_at < scene.NEVER, "Finding everything must finish the level")
	for i in range(70):
		wait.call(0.1)
		if i % 6 == 0:
			await get_tree().process_frame
	_assert(scene.pit.level == 2 and scene.is_ready() and scene._found.is_empty(), "And the next one must come by itself")
	scene.open_tutorial()
	await get_tree().process_frame
	scene.close_tutorial()
	tap.call(scene.middle_of(10))
	wait.call(1.5)
	for s in TreasureDig.squares_of(scene.pit.scorpions).slice(0, 3):
		_assert(not scene.is_over(), "It must not end before the third sting")
		tap.call(scene.middle_of(s))
		wait.call(1.0)
		await get_tree().process_frame
	_assert(scene.is_over() and scene._over_layer.visible and scene.pit.hearts == 0, "Three stings must end the run")
	_assert(SaveManager.get_high_score(mode) >= scene.current_score() and scene.current_score() > 150, "The run must count for the best score")
	scene._on_again_pressed()
	_assert(not scene.is_over() and scene.current_score() == 0 and scene._stings.is_empty() and scene.pit.level == 1, "Play Again must start afresh")
	scene.queue_free()
	await get_tree().process_frame

	# Forest challenge, and the empire's menu.
	var forest := Vector2i(40, 40)
	SaveManager.set_merge_items({forest: MergeBoard.FOREST})
	SceneManager.forest_challenge = {"cell": forest, "target": 1, "mode": mode}
	var ch := _festival_scene(mode)
	await get_tree().process_frame
	_assert(MergeBoard.challenge_scene(mode) == SceneManager.DIG_SCENE and QuickPlayModal.scene_for(mode) == SceneManager.DIG_SCENE and ch._challenge_label.visible, "A forest challenge must show its target")
	ch.pit.score = 5
	ch._end_run()
	_assert(not SaveManager.get_merge_items().has(forest), "Beating the target must clear the forest")
	ch.queue_free()
	_assert(FestivalModal.has_picture(mode), "Treasure Dig must keep its picture")
	await get_tree().process_frame
	SceneManager.forest_result = {}
	SaveManager.set_merge_items({}, true)
	SaveManager.set_merge_items(items, true, null, null, grand)
	SaveManager.set_music_enabled(music)


## Ghost Light: the rules, and the scene by touch.
func _test_ghost_light() -> void:
	var dark := Vector2(-500, -500)
	# Rooms get harder, and their ghosts come out one by one inside the room.
	for level in range(1, 25):
		_assert(GhostLight.ghosts_in(level + 1) >= GhostLight.ghosts_in(level) and GhostLight.speed_in(level + 1) > GhostLight.speed_in(level) and GhostLight.pause_in(level) > 0.0, "Every room must be at least as hard as the one before")
	for seed_value in range(1, 9):
		var rules := GhostLight.new(seed_value)
		var kinds := {}
		var spot := dark
		for i in range(12000):
			if rules.is_over() or rules.level > 5:
				break
			for g in rules.ghosts:
				_assert(GhostLight.EDGE.grow(11.0).has_point(g["at"]), "Ghosts must stay in the room, not at %s" % g["at"])
			spot = rules.ghosts[0]["at"] if not rules.ghosts.is_empty() else dark
			for e in rules.step(0.05, spot):
				if e["type"] == "out":
					kinds[[rules.level, int(e["ghost"]["kind"])]] = true
				elif e["type"] == "clear":
					_assert(rules.gone == GhostLight.ghosts_in(rules.level) and e["points"] == rules.hearts * GhostLight.HEART_POINTS, "A room must end when all its ghosts are gone, with points for the hearts")
					rules.next_room()
			_assert(rules.ghosts.size() <= GhostLight.most_out(rules.level), "Only so many ghosts may be out at once")
		_assert(rules.level > 5 and rules.hearts == 3, "Lighting ghost after ghost must get through the first rooms (seed %d, room %d)" % [seed_value, rules.level])
		_assert(not kinds.has([1, GhostLight.SHY]) and not kinds.has([1, GhostLight.BIG]) and not kinds.has([2, GhostLight.BIG]) and kinds.has([2, GhostLight.SHY]) and kinds.has([3, GhostLight.BIG]), "Shy ghosts must come with room 2, big ones with room 3")

	# One ghost at a time: lit, let go, caught.
	var make := func(kind: int, at: Vector2) -> Dictionary:
		return {"id": 90, "kind": kind, "from": at, "at": at, "guest": 1, "age": 2.0, "lit": 0.0, "darts": 1 if kind == GhostLight.SHY else 0, "dart": 0.0, "to": at, "phase": 1.0, "in_light": false}
	var one := GhostLight.new(3)
	one.to_come = 0
	one.ghosts = [make.call(GhostLight.PLAIN, Vector2(60, 150))]
	var ghost: Dictionary = one.ghosts[0]
	one.step(0.3, Vector2(60, 150))
	_assert(ghost["from"] == Vector2(60, 150) and is_equal_approx(ghost["lit"], 0.4), "A ghost in the light must stand still")
	one.step(0.3, dark)
	_assert(float(ghost["lit"]) < 0.4 and (ghost["from"] as Vector2).y > 150.0, "In the dark it must go on and slowly get free")
	var events: Array[Dictionary] = []
	for i in range(8):
		events.append_array(one.step(0.1, ghost["at"]))
	_assert(events.size() == 2 and events[0]["type"] == "caught" and events[1]["type"] == "clear" and one.score == 10 + 30, "Enough light must catch it: 10 points, and 10 for each heart")
	_assert(one.step(0.1, dark).is_empty(), "Nothing may happen in an empty room")

	# Two at once pay more, and a shy one flees first.
	var two := GhostLight.new(3)
	two.to_come = 0
	two.ghosts = [make.call(GhostLight.PLAIN, Vector2(80, 150)), make.call(GhostLight.PLAIN, Vector2(100, 150))]
	two.step(0.8, Vector2(90, 150))
	_assert(two.caught == 2 and two.score == 2 * 15 + 30 and two.together == 2, "Two ghosts caught together must pay more, got %d" % two.score)
	var shy := GhostLight.new(3)
	shy.to_come = 0
	shy.ghosts = [make.call(GhostLight.SHY, Vector2(90, 150))]
	events = shy.step(0.3, Vector2(85, 150))
	_assert(events.size() == 1 and events[0]["type"] == "dart", "A shy ghost must flee from the light")
	for i in range(10):
		shy.step(0.05, Vector2(85, 150))
	_assert((shy.ghosts[0]["at"] as Vector2).distance_to(Vector2(85, 150)) > GhostLight.LIGHT, "And get out of it")
	events = shy.step(0.6, shy.ghosts[0]["at"])
	_assert(events[0]["type"] == "caught" and events[0]["points"] == 15, "The next time it must be caught")

	# Left alone, they scare the guests three times.
	var lazy := GhostLight.new(5)
	var boos := 0
	for i in range(4000):
		for e in lazy.step(0.05, dark):
			boos += int(e["type"] == "boo")
	_assert(boos == 3 and lazy.is_over() and lazy.score == 0, "Three scares must end it")

	# The scene, played by touch.
	var mode := GameMode.Mode.GHOST
	var music := SaveManager.is_music_enabled()
	var items := SaveManager.get_merge_items().duplicate()
	var grand := SaveManager.get_grand().duplicate(true)
	SaveManager.set_music_enabled(false)
	SaveManager.set_festival_tutorial_seen(mode, false)
	var scene := _festival_scene(mode)
	await get_tree().process_frame
	_assert(scene.is_tutorial_open(), "Ghost Light must open its how-to card the first time")
	scene.close_tutorial()
	scene.start_run(7)
	scene.set_process(false)
	var finger := func(at: Vector2, down: bool, which: int = 0) -> void:
		var event := _touch_event(scene._to_screen(Vector2(at.x, scene._row(at.y + scene.FINGER))), down)
		event.index = which
		scene._on_pad_input(event)
	var drag := func(at: Vector2, which: int = 0) -> void:
		var event := InputEventScreenDrag.new()
		event.position = scene._to_screen(Vector2(at.x, scene._row(at.y + scene.FINGER)))
		event.index = which
		scene._on_pad_input(event)
	_assert(not scene.is_ready() and scene.run.ghosts.is_empty(), "The room's name must come before the ghosts")
	finger.call(Vector2(50, 150), true)
	scene._process(0.5)
	_assert(scene.light.distance_to(Vector2(50, 150)) < 1.0, "The light must go to just above the finger, not to %s" % scene.light)
	drag.call(Vector2(120, 170), 1)
	scene._process(0.5)
	_assert(scene.light.distance_to(Vector2(50, 150)) < 1.0, "A second finger must not take the light away")
	drag.call(Vector2(120, 170))
	scene._process(0.5)
	finger.call(Vector2(120, 170), false)
	scene._process(0.5)
	_assert(scene.light.distance_to(Vector2(120, 170)) < 1.0, "The light must follow the finger and stay when it's lifted")
	var mouse := InputEventMouseButton.new()
	mouse.button_index = MOUSE_BUTTON_LEFT
	mouse.pressed = true
	mouse.position = scene._to_screen(Vector2(70, scene._row(160)))
	scene._on_pad_input(mouse)
	scene._process(0.5)
	_assert(scene.light.distance_to(Vector2(70, 160)) < 1.0, "With a mouse the light must be where it points")
	mouse = mouse.duplicate()
	mouse.pressed = false
	scene._on_pad_input(mouse)
	finger.call(Vector2(90, 200), true)
	for i in range(3000):
		if scene.run.is_clear():
			break
		if not scene.run.ghosts.is_empty():
			drag.call(scene.run.ghosts[0]["at"])
		scene._process(0.05)
		if i % 15 == 0:
			await get_tree().process_frame  # Painted in every kind of state.
	_assert(scene.run.is_clear() and scene._clear_at < scene.NEVER and scene.current_score() >= 90, "Catching every ghost must finish the room")
	for i in range(60):
		scene._process(0.05)
		if i % 6 == 0:
			await get_tree().process_frame
	_assert(scene.run.level == 2 and scene._clear_at == scene.NEVER, "And the next room must open by itself")
	scene.open_tutorial()
	var from: float = scene.clock
	scene._process(1.0)
	_assert(scene.clock == from, "Ghosts must wait while the how-to card is open")
	await get_tree().process_frame
	scene.close_tutorial()
	scene._aim(Vector2(0, scene._row(90)))
	for i in range(4000):
		if scene.is_over():
			break
		scene._process(0.05)
		if i % 25 == 0:
			await get_tree().process_frame
	_assert(scene.is_over() and scene._over_layer.visible and scene.run.hearts == 0, "Three scares must end the run")
	_assert(SaveManager.get_high_score(mode) >= scene.current_score(), "The run must count for the best score")
	scene._on_again_pressed()
	_assert(not scene.is_over() and scene.current_score() == 0 and scene.run.level == 1 and scene.run.hearts == 3, "Play Again must start afresh")
	scene.queue_free()
	await get_tree().process_frame

	# Open with a Lantern Shop, and then missions and forests ask for it too.
	SaveManager.set_merge_items({}, true)
	SaveManager.set_merge_items({Vector2i(2, 2): MergeBoard.LANTERN_SHOP}, true)
	_assert(DailyMissions._open_games(SaveManager.get_merge_items().values()).has(mode), "A Lantern Shop must bring Ghost Light to the missions")
	_assert(QuickPlayModal.is_unlocked(mode) and QuickPlayModal.scene_for(mode) == SceneManager.GHOST_SCENE and MergeBoard.challenge_scene(mode) == SceneManager.GHOST_SCENE, "Quick Play must open Ghost Light")
	_assert(QuickPlayModal.game_texture(mode).get_size() == Vector2(56, 56) and GameMode.get_minigame_name(mode) == Loc.t("mode.ghost"), "Ghost Light needs its picture and name")
	_assert(Economy.FOREST_CHALLENGE_MODES.has(mode) and Economy.FOREST_CHALLENGE_TARGETS.has(mode) and DailyMissions.SCORE_GOALS.has(mode), "Forests must sometimes ask for Ghost Light")
	SaveManager.set_merge_items(items, true, null, null, grand)
	SaveManager.set_music_enabled(music)


## Haunted Labyrinth: the maze, the cat and the ghosts, then the scene played by touch.
func _test_haunted_labyrinth() -> void:
	var L := HauntedLabyrinth
	# Every maze: joined, the same on both sides, without dead ends.
	for sd in range(1, 41):
		var m := HauntedLabyrinth.new(sd)
		var seen := m._far_from(L.START)
		_assert(seen.size() == m._free.size() and m.all > 90, "Every square must be reached (seed %d)" % sd)
		for cell: Vector2i in m._free:
			_assert(m.is_free(m._mirror(cell)) and m._exits(cell) >= 2 and not L.CRYPT.has_point(cell), "No dead ends, and both sides alike (seed %d, %s)" % [sd, cell])
		for cell: Vector2i in L.LANTERNS + L.CORNERS + ([L.START, L.GATE] as Array[Vector2i]):
			_assert(m.is_free(cell), "%s must be free" % cell)
		_assert(m.lanterns.size() == 4 and not m.candies.has(L.START), "Four lanterns, and no candy under the cat")
	# The longer, the faster and the smarter.
	for r in range(30):
		_assert(L.speed_at(r + 1) >= L.speed_at(r) and L.wits_at(r + 1) >= L.wits_at(r) and L.roam_at(r + 1) <= L.roam_at(r) and L.scared_at(r + 1) <= L.scared_at(r) and L.scared_at(r) > 2.0, "Ghosts must never get easier")
	_assert(L.speed_at(3) > L.speed_at(0) and L.wits_at(3) > L.wits_at(0) and L.speed_at(0) < L.CAT_SPEED * 0.7 and L.speed_at(99) < L.CAT_SPEED * 1.1, "They must start slow and end about as fast as the cat")
	_assert(L.ghosts_in(1) == 3 and L.ghosts_in(9) == 5, "Three ghosts at first, five at most")

	# The cat on a small round course: 1..5 across, rows 13 and 15, with a way down from the middle.
	var c := HauntedLabyrinth.new(2)
	c.ghosts.clear()
	c.wait = 0.0
	c._free.clear()
	c.candies = {Vector2i(9, 9): 0}
	c.lanterns.clear()
	for x in range(1, 6):
		c._free[Vector2i(x, 13)] = true
		c._free[Vector2i(x, 15)] = true
	c._free[Vector2i(1, 14)] = true
	c._free[Vector2i(5, 14)] = true
	c._free[Vector2i(3, 14)] = true
	c.cat = {"cell": Vector2i(1, 13), "way": Vector2i.RIGHT, "gone": 0.0}
	var one := 1.0 / L.CAT_SPEED
	_assert(c.turn(Vector2i.DOWN) and c.cat["way"] == Vector2i.DOWN, "A way that's there must be taken at once")
	c.cat = {"cell": Vector2i(1, 13), "way": Vector2i.RIGHT, "gone": 0.5}
	_assert(c.turn(Vector2i.DOWN) and c.want == Vector2i.DOWN and c.cat["way"] == Vector2i.RIGHT, "A swipe must wait for its turn")
	c.step(one * 2.0)
	_assert(c.cat["cell"] == Vector2i(3, 13) and c.cat["way"] == Vector2i.DOWN and c.want == Vector2i.ZERO, "And be used at the next way down")
	c.cat = {"cell": Vector2i(1, 13), "way": Vector2i.RIGHT, "gone": 0.25}
	_assert(c.turn(Vector2i.LEFT) and c.place(c.cat).is_equal_approx(Vector2(1.25, 13)) and c.cat["way"] == Vector2i.LEFT, "Back must work on the spot")
	c.cat = {"cell": Vector2i(1, 13), "way": Vector2i.RIGHT, "gone": 0.0}
	c.want = Vector2i.ZERO
	var before := c.place(c.cat)
	for i in range(400):
		c.step(0.03)
		var now := c.place(c.cat)
		_assert(now.distance_to(before) > 0.05, "The cat must never stop running (at %s)" % now)
		before = now

	# Candy, lantern, ghost and what catches whom.
	var types := func(events: Array[Dictionary]) -> Array: return events.map(func(e: Dictionary) -> String: return e["type"])
	var e := HauntedLabyrinth.new(3)
	_assert(e.step(0.5).is_empty() and e.time == 0.0 and e.wait > 0.0, "First everybody waits a moment")
	e.wait = 0.0
	e.cat = {"cell": Vector2i(1, 1), "way": Vector2i.DOWN, "gone": 0.0}
	e.candies = {Vector2i(1, 2): 0, Vector2i(9, 17): 1}
	e.lanterns = {Vector2i(1, 3): true}
	e._free[Vector2i(1, 2)] = true
	var ghost := {"kind": L.CHASER, "state": L.OUT, "wait": 0.0, "cell": Vector2i(9, 17), "way": Vector2i.LEFT, "gone": 0.0}
	e.ghosts = [ghost]
	_assert(types.call(e.step(one)) == ["candy"] and e.score == 1, "A candy must be eaten")
	_assert(types.call(e.step(one)) == ["lantern"] and ghost["state"] == L.SCARED and e.scared > 5.0, "A lantern must scare the ghosts")
	ghost["cell"] = e.cat["cell"]
	ghost["gone"] = 0.0
	var score := e.score
	_assert(types.call(e.step(0.01)) == ["ghost"] and ghost["state"] == L.EYES and e.score == score + 10 and e.hearts == 3, "A scared ghost must be caught")
	for i in range(400):
		e.wait = 0.0
		e.cat = {"cell": Vector2i(1, 1), "way": Vector2i.DOWN, "gone": 0.0}
		e.step(0.02)
		if ghost["state"] == L.HOME:
			break
	_assert(ghost["state"] == L.HOME, "Its eyes must go home")
	ghost.merge({"state": L.OUT, "cell": Vector2i(1, 1), "gone": 0.0, "way": Vector2i.DOWN}, true)
	e.cat = {"cell": Vector2i(1, 1), "way": Vector2i.DOWN, "gone": 0.0}
	_assert(types.call(e.step(0.01)) == ["caught"] and e.hearts == 2 and not e.turn(Vector2i.UP), "Any other ghost must cost a heart")
	_assert(types.call(e.step(L.CAUGHT_TIME + 0.1)) == ["again"] and e.cat["cell"] == L.START and e.candies.size() == 1 and e.wait > 0.0, "Then it goes on from the start, with the same candy")
	e.wait = 0.0
	e.candies = {e.next_to(L.START, e.cat["way"]): 0}
	_assert(types.call(e.step(one)).has("clear"), "The last candy must finish the maze")
	_assert(types.call(e.step(L.CLEAR_TIME + 0.1)) == ["level"] and e.level == 2 and e.hearts == 3 and e.ghosts.size() == 4 and e.eaten == 0, "And bring the next one, with one more ghost and a heart back")

	# The tunnel.
	var t := HauntedLabyrinth.new(3)
	t.wait = 0.0
	t.ghosts.clear()
	t.cat = {"cell": Vector2i(0, L.TUNNEL), "way": Vector2i.LEFT, "gone": 0.0}
	t.step(one * 1.5)
	_assert(t.place(t.cat).distance_to(Vector2(L.COLUMNS - 1.5, L.TUNNEL)) < 0.01, "Out on the left must be in on the right")

	# Clever ghosts find a cat that runs up and down, ghosts at the start take longer.
	var needed := [0.0, 0.0]
	for k in range(2):
		for sd in range(1, 21):
			var g := HauntedLabyrinth.new(sd)
			g.time = L.RANK_TIME * 12.0 * k
			var from := g.time
			while g.hearts == L.HEARTS and g.time < from + 60.0:
				if g.wait <= 0.0:
					g.scared = 0.0
					g.cat = {"cell": L.START, "way": g.cat["way"], "gone": 0.0}
				g.step(0.05)
			needed[k] += g.time - from
	_assert(needed[1] < needed[0] * 0.8, "Later the ghosts must find the cat sooner (%s)" % str(needed))

	# The scene.
	var mode := GameMode.Mode.MAZE
	var music := SaveManager.is_music_enabled()
	var items := SaveManager.get_merge_items().duplicate()
	var grand := SaveManager.get_grand().duplicate(true)
	SaveManager.set_music_enabled(false)
	SaveManager.set_festival_tutorial_seen(mode, false)
	var scene := _festival_scene(mode)
	await get_tree().process_frame
	_assert(scene.is_tutorial_open(), "Haunted Labyrinth must open its how-to card the first time")
	scene.close_tutorial()
	scene.start_run(7)
	scene.set_process(false)
	scene.run.wait = 0.0
	scene.run.cat = {"cell": Vector2i(1, L.TUNNEL), "way": Vector2i.RIGHT, "gone": 0.6}
	var swipe := func(way: Vector2i, finger: int = 0) -> void:
		var from := Vector2(90, 200)
		scene._on_pad_input(_touch_event(scene._to_screen(from), true, finger))
		for i in range(1, 4):
			var drag := InputEventScreenDrag.new()
			drag.index = finger
			drag.position = scene._to_screen(from + Vector2(way) * 4.0 * i)
			scene._on_pad_input(drag)
		scene._on_pad_input(_touch_event(scene._to_screen(from + Vector2(way) * 12.0), false, finger))
	swipe.call(Vector2i.UP)
	_assert(scene.run.want == Vector2i.UP and scene._turned, "A swipe must turn the cat")
	swipe.call(Vector2i.LEFT)
	_assert(scene.run.cat["way"] == Vector2i.LEFT and scene.run.want == Vector2i.ZERO, "And back at once")
	var key := InputEventKey.new()
	key.keycode = KEY_DOWN
	key.pressed = true
	scene._unhandled_key_input(key)
	_assert(scene.run.want == Vector2i.DOWN or scene.run.cat["way"] == Vector2i.DOWN, "The arrow keys must turn it, too")
	for level in range(1, 4):  # Every place is painted, in every kind of state.
		scene.run.level = level
		scene.run._start_level()
		scene.run.wait = 0.0
		for i in range(60):
			if i == 30:
				scene.run.candies = {scene.run.next_to(scene.run.cat["cell"], scene.run.cat["way"]): 0}
			if i == 10:
				scene.run.lanterns[scene.run.next_to(scene.run.cat["cell"], scene.run.cat["way"])] = true
				scene.run.candies.clear()
				scene.run.candies[Vector2i(1, 1)] = 0
			scene._process(0.05)
			if i % 6 == 0:
				await get_tree().process_frame
	scene.open_tutorial()
	var so_far: float = scene.run.time
	scene._process(1.0)
	_assert(scene.run.time == so_far, "Ghosts must wait while the how-to card is open")
	scene.close_tutorial()
	for i in range(12000):
		if scene.is_over():
			break
		scene._process(0.05)
		if i % 40 == 0:
			await get_tree().process_frame
	_assert(scene.is_over() and scene._over_layer.visible and scene.run.hearts == 0, "Nobody steering must end the run")
	_assert(SaveManager.get_high_score(mode) >= scene.current_score(), "The run must count for the best score")
	scene._on_again_pressed()
	_assert(not scene.is_over() and scene.current_score() == 0 and scene.run.level == 1 and scene.run.hearts == 3, "Play Again must start afresh")
	scene.queue_free()
	await get_tree().process_frame

	SaveManager.set_merge_items({}, true)
	SaveManager.set_merge_items({Vector2i(2, 2): MergeBoard.HEDGE_MAZE}, true)
	_assert(DailyMissions._open_games(SaveManager.get_merge_items().values()).has(mode), "A Hedge Maze must bring it to the missions")
	_assert(QuickPlayModal.is_unlocked(mode) and QuickPlayModal.scene_for(mode) == SceneManager.MAZE_SCENE and MergeBoard.challenge_scene(mode) == SceneManager.MAZE_SCENE, "Quick Play must open Haunted Labyrinth")
	_assert(QuickPlayModal.game_texture(mode).get_size() == Vector2(56, 56) and GameMode.get_minigame_name(mode) == Loc.t("mode.maze"), "It needs its picture and name")
	_assert(Economy.FOREST_CHALLENGE_MODES.has(mode) and Economy.FOREST_CHALLENGE_TARGETS.has(mode) and DailyMissions.SCORE_GOALS.has(mode), "Forests must sometimes ask for it")
	SaveManager.set_merge_items(items, true, null, null, grand)
	SaveManager.set_music_enabled(music)


func _test_purrfect_pour() -> void:
	var P := PurrfectPour
	# Cats get less patient, but there's always time for a glass up to the highest line.
	for n in range(80):
		_assert(P.patience_for(n + 1) <= P.patience_for(n), "No cat may be more patient than the one before")
	_assert(P.patience_for(0) == P.FIRST_PATIENCE and P.patience_for(200) == P.LEAST_PATIENCE, "Patience must start long and have an end")
	_assert(P.rate(0.0) == P.PURRFECT and P.rate(-1.4) == P.PURRFECT and P.rate(3.0) == P.GREAT and P.rate(-8.0) == P.CLOSE and P.rate(12.0) == P.LITTLE and P.rate(-12.0) == P.HIGH, "The closer to the line, the better")
	_assert(P.POINTS[P.PURRFECT] > P.POINTS[P.GREAT] and P.POINTS[P.GREAT] > P.POINTS[P.CLOSE], "And the more points")
	var types := func(events: Array[Dictionary]) -> Array: return events.map(func(e: Dictionary) -> String: return e["type"])
	# Somebody who always lets go at the right moment, in time.
	var pour := func(run: PurrfectPour, off: float) -> void:
		while run.state == P.COMING:
			run.step(0.02)
		_assert(run.press() and not run.press(), "A waiting cat's tap must open, once")
		for i in range(1000):
			if run.state != P.POURING or run.settled() <= run.line + off:
				break
			run.step(0.01)
		run.release()
	var good := PurrfectPour.new(3)
	var glasses := {}
	_assert(not good.press(), "The tap must stay closed until the cat is there")
	for n in range(60):
		_assert(good.line >= P.GLASSES[good.glass]["lines"][0] and good.line <= P.GLASSES[good.glass]["lines"][1], "The line must be on the glass")
		_assert(n >= P.GLASSES[good.glass]["from"] and (n >= 3 or good.glass == P.PINT), "Harder glasses must come later")
		glasses[good.glass] = int(glasses.get(good.glass, 0)) + 1
		var was := good.cat
		pour.call(good, 0.0)
		_assert(good.state == P.SETTLING, "A glass to the line must never run over or take too long (cat %d, line %d)" % [n, good.line])
		good.step(1.6)
		_assert(good.result == P.PURRFECT, "Letting go at the line must be Purrfect")
		while good.served == n:
			good.step(0.05)
		_assert(good.cat != was and good.hearts == P.HEARTS, "Then another cat comes")
	_assert(good.score == 60 * P.POINTS[P.PURRFECT] and good.purrfects == 60, "Every Purrfect pour must count")
	_assert(glasses.size() == P.GLASSES.size() and glasses.values().min() >= 2, "Every glass must turn up, again and again (%s)" % glasses)
	# Short and thin glasses run over sooner.
	var full := func(kind: int) -> float:
		var g := PurrfectPour.new(1)
		g.glass = kind
		g.state = P.POURING
		g.patience = 99.0
		var t := 0.0
		while g.state == P.POURING:
			g.step(0.02)
			t += 0.02
		return t
	var big: float = full.call(P.PINT)
	_assert(full.call(P.TUMBLER) < big * 0.7 and full.call(P.THIN) < big * 0.65 and full.call(P.TINY) < big * 0.45, "Short and thin glasses must run over sooner than the big one")
	_assert(P.speed(P.THIN, 60.0) > 1.5, "The thin glass must fill faster")
	# Too little and too much cost no heart, a tap by accident isn't a pour.
	var run := PurrfectPour.new(4)
	while run.state == P.COMING:
		run.step(0.02)
	run.press()
	run.step(0.05)
	run.release()
	_assert(run.state == P.WAITING, "The cat must wait on after a tap by accident")
	pour.call(run, 14.0)
	run.step(1.5)
	_assert(run.result == P.LITTLE and run.hearts == 3 and run.score == 0, "Too little must give nothing, but cost no heart")
	while run.served == 0:
		run.step(0.05)
	# Running over, waiting too long, and the end.
	while run.state == P.COMING:
		run.step(0.02)
	run.press()
	_assert(types.call(run.step(5.0)).has("spill") and run.hearts == 2 and run.result == P.SPILL, "A glass that runs over must cost a heart")
	while run.served == 1:
		run.step(0.05)
	_assert(types.call(run.step(run.patience_all + 1.0)).has("late") and run.hearts == 1 and run.result == P.LATE, "So must a cat that waited too long")
	while run.served == 2:
		run.step(0.05)
	_assert(types.call(run.step(60.0)) == ["ready", "late", "over"] and run.is_over() and run.hearts == 0, "The last heart must end the game")

	# The scene.
	var mode := GameMode.Mode.POUR
	_assert(Economy.cash_for_run(5000, mode) < 2 * Economy.cash_for_run(300, GameMode.Mode.MAZE) and Economy.cash_for_run(5000, mode) > Economy.cash_for_run(100, GameMode.Mode.MAZE), "Its high scores must not pay more than other games do")
	var music := SaveManager.is_music_enabled()
	var items := SaveManager.get_merge_items().duplicate()
	var grand := SaveManager.get_grand().duplicate(true)
	SaveManager.set_music_enabled(false)
	SaveManager.set_festival_tutorial_seen(mode, false)
	var scene := _festival_scene(mode)
	await get_tree().process_frame
	_assert(scene.is_tutorial_open(), "Purrfect Pour must open its how-to card the first time")
	scene.close_tutorial()
	scene.start_run(7)
	scene.set_process(false)
	var go := func(seconds: float) -> void:  # Painted all the way.
		for i in range(ceili(seconds / 0.05)):
			scene._process(0.05)
			if i % 3 == 0:
				await get_tree().process_frame
	await go.call(0.8)
	_assert(scene.mood() == scene.BORED, "A cat that waits must look bored")
	var hearts: Rect2 = scene.hearts_rect()
	var score_at: Rect2 = scene._score_label.get_rect()
	_assert(hearts.end.x <= scene.size.x and hearts.position.x > scene.size.x * 0.5 and hearts.position.y < scene._home_button.position.y + scene._home_button.size.y, "The hearts must be in the top right corner")
	_assert(score_at.end.x <= hearts.position.x and score_at.position.x >= scene._leaderboard_button.position.x + LeaderboardButton.SIDE and absf(score_at.get_center().y - hearts.get_center().y) < 4.0, "With the score beside them")
	_assert(UITheme.get_font(true).get_string_size("12,345", HORIZONTAL_ALIGNMENT_LEFT, -1, scene.SCORE_FONT).x <= score_at.size.x, "And room for a high one")
	scene._on_pad_input(_touch_event(Vector2(300, 600), true, 0))
	_assert(scene.run.state == P.POURING, "A finger anywhere must open the tap")
	scene._on_pad_input(_touch_event(Vector2(500, 600), true, 1))
	scene._on_pad_input(_touch_event(Vector2(500, 600), false, 1))
	_assert(scene.run.state == P.POURING, "A second finger must not close it")
	var seen := {}
	for i in range(1000):
		if scene.run.settled() <= scene.run.line:
			break
		scene._process(0.01)
		seen[scene.mood()] = true
	_assert(seen.has(scene.CURIOUS) and seen.has(scene.EAGER), "The cat must get excited while the glass fills")
	scene._on_pad_input(_touch_event(Vector2(300, 600), false, 0))
	await go.call(1.6)
	_assert(scene.run.is_face() and scene.current_score() == P.POINTS[P.PURRFECT], "Purrfect must fill the screen with the cat's face")
	for i in range(200):
		if scene.run.served > 0:
			break
		_assert(scene.mood() == scene.BLISS, "The cat must keep that face until it's gone")
		await go.call(0.05)
	_assert(scene.run.served == 1, "And then it must go")
	await go.call(0.8)
	var key := InputEventKey.new()
	key.keycode = KEY_SPACE
	key.pressed = true
	scene._unhandled_key_input(key)
	_assert(scene.run.state == P.POURING, "Space must pour, too")
	await go.call(5.2)
	_assert(scene.run.hearts == 2 and scene.mood() == scene.SOAKED, "Holding on must make the glass run over")
	while scene.run.served == 1:
		await go.call(0.05)
	await go.call(0.8)
	scene.open_tutorial()
	var left: float = scene.run.patience
	scene._process(1.0)
	_assert(scene.run.patience == left, "Cats must wait while the how-to card is open")
	scene.close_tutorial()
	await go.call(left * 0.8)
	_assert(scene.mood() == scene.IMPATIENT, "Near the end a cat must look impatient")
	await go.call(left * 0.2 + 0.2)
	_assert(scene.run.hearts == 1 and scene.mood() == scene.CROSS, "Then it must be cross")
	for kind in range(P.GLASSES.size()):  # Every glass is painted, filling up and running over.
		_assert((scene.FOAMS[kind] as Texture2D).get_size() == Vector2(1320, 1360), "Glass %d needs its overflow" % kind)
		scene.run._next_cat()
		scene.run.glass = kind
		scene.run.line = P.GLASSES[kind]["lines"][0]
		scene.run.hearts = 3
		scene.run._go(P.WAITING)
		scene.run.press()
		await go.call(5.0)
		_assert(scene.run.result == P.SPILL, "Glass %d must run over" % kind)
	_assert(scene.GLASS.get_size() == Vector2(192, 106 * P.GLASSES.size()) and scene.EDGES.get_size() == Vector2(192 * P.GLASSES.size(), 498), "Every glass needs its pictures")
	for i in range(2000):
		if scene.is_over():
			break
		scene._process(0.05)
	_assert(scene.is_over() and scene._over_layer.visible and scene.run.hearts == 0, "Nobody pouring must end the run")
	_assert(SaveManager.get_high_score(mode) >= scene.current_score(), "The run must count for the best score")
	scene._on_again_pressed()
	_assert(not scene.is_over() and scene.current_score() == 0 and scene.run.hearts == 3, "Play Again must start afresh")
	scene.queue_free()
	await get_tree().process_frame

	SaveManager.set_merge_items({}, true)
	SaveManager.set_merge_items({Vector2i(2, 2): MergeBoard.MIDNIGHT_PUB}, true)
	_assert(DailyMissions._open_games(SaveManager.get_merge_items().values()).has(mode), "A Midnight Pub must bring it to the missions")
	_assert(QuickPlayModal.is_unlocked(mode) and QuickPlayModal.scene_for(mode) == SceneManager.POUR_SCENE and MergeBoard.challenge_scene(mode) == SceneManager.POUR_SCENE, "Quick Play must open Purrfect Pour")
	_assert(QuickPlayModal.game_texture(mode).get_size() == Vector2(56, 56) and GameMode.get_minigame_name(mode) == Loc.t("mode.pour"), "It needs its picture and name")
	_assert(Economy.FOREST_CHALLENGE_MODES.has(mode) and Economy.FOREST_CHALLENGE_TARGETS.has(mode) and DailyMissions.SCORE_GOALS.has(mode), "Forests must sometimes ask for it")
	SaveManager.set_merge_items(items, true, null, null, grand)
	SaveManager.set_music_enabled(music)


## Potion Sort, the Ancient Castle's mini-game: the rules, then the scene playing them.
func _test_potion_sort() -> void:
	var P := PotionSort
	_assert(P.size_of(1).x == 6, "Level 1 must have 6 bottles")
	for n in range(1, 20):
		var now := P.size_of(n)
		var next := P.size_of(n + 1)
		_assert(next.x >= now.x and next.y >= now.y and next.x <= P.MOST_BOTTLES and next.y <= P.MOST_LAYERS, "Later levels must never have fewer bottles or layers")
		_assert(n >= P.LEVELS.size() or next != now, "Every level must be bigger than the one before, up to the last size")
		_assert(PotionBottles.ALL.has(now.y), "There must be a bottle for %d layers" % now.y)
	_assert(P.size_of(99) == Vector2i(P.MOST_BOTTLES, P.MOST_LAYERS) and P.time_for(15) < P.time_for(12) and P.time_for(99) >= P.time_for(12) * 0.49, "After that there must be less and less time, but never none")
	for n in range(1, 14):  # Every level can be done, and is done by the way the solver found.
		for seed_value in range(1, 4):
			var deal := PotionSort.new(seed_value)
			deal.level = n
			deal._deal()
			var counts := {}
			var empty := 0
			for b in deal.bottles:
				empty += int(b.is_empty())
				_assert(b.is_empty() or (b.size() == deal.layers and not P._is_plain(b)), "Bottles must start full and mixed, or empty")
				for color in b:
					counts[color] = int(counts.get(color, 0)) + 1
			_assert(deal.bottles.size() == P.size_of(n).x and empty == P.EMPTY and counts.values().all(func(c: int) -> bool: return c % deal.layers == 0), "The potions must fill whole bottles")
			var way := P.solve(deal.bottles, deal.layers)
			for m in way:
				_assert(not deal.pour(m.x, m.y).is_empty(), "The way out must be made of pours that work")
			_assert(not way.is_empty() and deal.is_cleared() and deal.score == P.LAYER_POINTS * deal.layers * (deal.bottles.size() - P.EMPTY), "Level %d must be possible" % n)

	# Single pours.
	var run := PotionSort.new(1)
	var set_up := func(bottles: Array) -> void:
		run.bottles.clear()
		for b: Array in bottles:
			run.bottles.append(PackedInt32Array(b))
		run._history.clear()
	set_up.call([[1, 2, 2], [2], [1, 1], [], [3, 3, 3], [2, 1]])
	_assert(run.amount(0, 2) == 0 and run.amount(0, 0) == 0 and run.amount(3, 0) == 0 and run.amount(4, 3) == 0, "Another colour, itself, nothing and a finished bottle must not be poured")
	var got := run.pour(0, 1)
	_assert(got["count"] == 2 and got["done"] and not got["clear"] and run.bottles[0] == PackedInt32Array([1]) and run.is_done(1) and run.score == 15, "All of the top colour must go, and finish the bottle")
	_assert(run.undo() and run.score == 0 and run.finished == 0 and run.bottles[0] == PackedInt32Array([1, 2, 2]) and run.bottles[1] == PackedInt32Array([2]) and not run.undo(), "Undo must take back the pour and its points")
	_assert(run.pour(5, 2)["count"] == 1 and run.pour(0, 3)["count"] == 2, "Empty bottles must take any colour")
	_assert(run.start_over() and run.bottles[0].size() == 3 and run.bottles[3].is_empty() and run.score == 0, "Start over must go back to how the level began")
	set_up.call([[1, 1, 2], [2, 2, 1], [3, 3]])
	_assert(run.is_stuck() and run.pour(0, 1).is_empty(), "No pour left must count as stuck")
	set_up.call([[1, 1], [3, 3, 3], []])
	_assert(run.is_stuck(), "Moving one colour to an empty bottle must not count as a way out")
	set_up.call([[1, 1, 2, 2], [2, 2, 2, 1], []])
	run.layers = 4
	_assert(not run.is_stuck(), "An empty bottle must")
	_assert(not run.step(1.0) and run.step(999.0) and run.is_over() and not run.step(1.0) and run.pour(0, 2).is_empty() and not run.can_undo(), "The run must end once, when the time runs out")

	# The bottles of the sheets: tilting lets more and more out, and all of it in the end.
	for layers: int in PotionBottles.ALL:
		var s: Dictionary = PotionBottles.ALL[layers]
		var hold: Array = s["hold"]
		_assert(hold.size() == PotionBottles.FRAMES and (s["lips"] as Array).size() == PotionBottles.FRAMES and (s["areas"] as Array).size() == PotionBottles.FRAMES and hold[0] >= s["layer"] * layers and hold[-1] == 0, "A standing bottle must hold everything, a tilted one nothing")
		for f in range(1, hold.size()):
			_assert(hold[f] <= hold[f - 1], "Tilting must never make room")

	# The scene.
	var mode := GameMode.Mode.POTIONS
	var music := SaveManager.is_music_enabled()
	SaveManager.set_music_enabled(false)
	SaveManager.set_festival_tutorial_seen(mode, false)
	var scene := _festival_scene(mode)
	await get_tree().process_frame
	_assert(scene.is_tutorial_open(), "Potion Sort must open its how-to card the first time")
	var full: float = scene.run.time_left
	scene._process(2.0)
	_assert(scene.run.time_left == full, "The time must wait for the how-to card")
	scene.close_tutorial()
	scene.start_run(5)
	scene.set_process(false)
	var go := func(seconds: float) -> void:  # Painted all the way.
		for i in range(ceili(seconds / 0.05)):
			scene._process(0.05)
			if i % 4 == 0:
				await get_tree().process_frame
	var press := func(b: int) -> void:
		var at: Vector2 = scene._to_screen(scene._spots[b] + Vector2(0, 30))
		scene._on_pad_input(_touch_event(at, true, 0))
		scene._on_pad_input(_touch_event(at, false, 0))
	_assert(scene._spots.size() == 6, "Six bottles must stand on the shelves")
	press.call(0)
	_assert(scene.picked == -1, "Bottles must not be picked while they come in")
	await go.call(0.9)
	press.call(5)
	_assert(scene.picked == -1, "An empty bottle can't be picked")
	press.call(0)
	_assert(scene.picked == 0, "A tap must pick a bottle")
	press.call(0)
	_assert(scene.picked == -1, "And another must put it back")
	press.call(0)
	press.call(5)
	_assert(scene._pours.size() == 1 and scene.picked == -1 and not scene.run.bottles[5].is_empty(), "The next tap must pour it")
	var before: Array = scene._contents(5)
	_assert(before.size() == 1 and before[0][1] < 1.0, "What hasn't arrived yet must not be shown")
	press.call(5)
	_assert(scene.picked == 5 and scene._pours.size() == 1 and scene._contents(5)[0][1] > 60.0, "A bottle that's still being filled must be ready at once for somebody quick")
	press.call(4)
	_assert(scene._pours.size() == 2 and scene._pours[1]["from"] == 5 and scene.run.bottles[5].is_empty(), "And pour at once")
	await go.call(1.0)
	_assert(scene._pours.is_empty() and scene._contents(5).is_empty() and scene._contents(4)[0][1] > 60.0, "Then it must be in the other bottle")
	press.call(0)
	press.call(5)
	await go.call(1.0)
	scene._on_undo_pressed()
	_assert(scene.run.bottles[5].is_empty(), "The arrow must take it back")
	for m in P.solve(scene.run.bottles, scene.run.layers):  # As fast as nobody can.
		press.call(m.x)
		press.call(m.y)
	_assert(scene.run.is_cleared(), "No tap may get lost, however fast they come")
	await go.call(1.2)
	_assert(scene._corks.size() == 4 and scene.current_score() > 60 + P.CLEAR_POINTS, "And everything must still be counted")
	scene.start_run(5)
	await go.call(0.9)
	for n in range(2):  # Two levels, and everything about them painted.
		var bottles: int = scene.run.bottles.size()
		for m in P.solve(scene.run.bottles, scene.run.layers):
			press.call(m.x)
			press.call(m.y)
			await go.call(0.8)
		_assert(scene.run.is_cleared() and scene.run.level == n + 1 and scene._corks.size() == bottles - P.EMPTY, "Every finished bottle must get its cork")
		_assert(scene.current_score() > P.CLEAR_POINTS, "And the level its points")
		await go.call(scene.PARTY_TIME + 1.6)
		_assert(scene.run.level == n + 2 and scene._spots.size() == scene.run.bottles.size(), "Then the next level must come")
	for n: int in [7, 12]:  # The big ones must fit, on every shape of screen.
		scene.run.level = n
		scene.run._deal()
		scene._fresh_level()
		scene._layout()
		await go.call(0.9)
		for i in range(scene._spots.size()):
			var foot: Vector2 = scene._to_screen(scene._spots[i] + Vector2(0, scene._sizes()["tall"]))
			var mouth: Vector2 = scene._to_screen(scene._spots[i])
			_assert(mouth.y > scene._bar["back"].position.y + 40.0 and foot.y < scene._undo_button.position.y and mouth.x > 30.0 and mouth.x < scene.size.x - 30.0, "Bottle %d of level %d must be between the bar and the buttons" % [i, n])
			_assert(scene.bottle_at(scene._spots[i] + Vector2(0, 30)) == i, "Every bottle must have a place of its own to tap")
	scene.run.time_left = 5.0
	await go.call(0.1)
	_assert(scene._hurries(), "The wizard must worry near the end")
	for i in range(200):
		if scene.is_over():
			break
		scene._process(0.05)
	_assert(scene.is_over() and scene._over_layer.visible, "The run must end when the time is up")
	_assert(SaveManager.get_high_score(mode) >= scene.current_score(), "The run must count for the best score")
	scene._on_again_pressed()
	_assert(not scene.is_over() and scene.current_score() == 0 and scene.run.level == 1 and scene._spots.size() == 6, "Play Again must start afresh")
	scene.queue_free()
	await get_tree().process_frame

	# It's played at the Ancient Castle, once that's finished.
	var items := SaveManager.get_merge_items().duplicate()
	var grand := SaveManager.get_grand().duplicate(true)
	var castle := MergeBoard.ANCIENT_CASTLE
	_assert(FestivalModal.GAMES[castle] == [mode], "The castle's menu must offer it")
	SaveManager.set_merge_items({Vector2i(2, 1): castle}, true, null, null, {Vector2i(2, 1): {"phase": 0, "work": 0.0, "hired": 1}})
	_assert(not QuickPlayModal.is_unlocked(mode) and not DailyMissions._open_games([castle]).has(mode), "A castle that's being built must not open it")
	SaveManager.set_merge_items({Vector2i(2, 1): castle}, true, null, null, {Vector2i(2, 1): {"phase": MergeGrand.phase_count(castle), "work": 0.0, "hired": 1}})
	_assert(QuickPlayModal.is_unlocked(mode) and DailyMissions._open_games([castle]).has(mode), "A finished one must")
	_assert(QuickPlayModal.scene_for(mode) == SceneManager.POTIONS_SCENE and MergeBoard.challenge_scene(mode) == SceneManager.POTIONS_SCENE, "Quick Play must open Potion Sort")
	_assert(QuickPlayModal.game_texture(mode).get_size() == Vector2(56, 56) and GameMode.get_minigame_name(mode) == Loc.t("mode.sort"), "It needs its picture and name")
	_assert(Economy.FOREST_CHALLENGE_MODES.has(mode) and Economy.FOREST_CHALLENGE_TARGETS.has(mode) and DailyMissions.SCORE_GOALS.has(mode), "Forests must sometimes ask for it")
	SaveManager.set_merge_items(items, true, null, null, grand)
	SaveManager.set_music_enabled(music)


## The magic word opens a finished island to visit. The player's own progress isn't touched by it.
func _test_showcase_island() -> void:
	var backup := FileAccess.get_file_as_bytes(SaveManager.SAVE_PATH)
	_assert(ShowcaseIsland.is_magic_word("YESSIR99") and ShowcaseIsland.is_magic_word(" yessir99 ") and not ShowcaseIsland.is_magic_word("YESSIR9") and not ShowcaseIsland.is_magic_word(""), "Only the magic word must work")

	# Every item that can stand on an island is there, and every land look.
	var items := ShowcaseIsland.items()
	var ids := items.values()
	for id in range(MergeBoard.ITEM_TEXTURES.size()):
		if MergeBoard.is_potion(id) or MergeBoard.is_sky_potion(id) or MergeBoard.is_land_spell(id) or MergeBoard.is_ruby(id) or id == MergeBoard.PIER:
			continue
		_assert(ids.has(id), "The showcase must have item %d" % id)
	_assert(not ShowcaseIsland.piers().is_empty(), "The showcase must have piers")
	var looks := ShowcaseIsland.looks().values()
	for look in MergeBoard.Land.values():
		_assert(looks.has(look) or (look == MergeBoard.Land.SPRING and ShowcaseIsland.looks().size() < ShowcaseIsland.plots().size()), "The showcase must have land look %d" % look)
	for row in ShowcaseIsland.MAP:
		for letter in row:
			_assert(ShowcaseIsland.ITEMS.has(letter) or letter in [".", "-", " ", ShowcaseIsland.PIER], "Unknown letter %s on the showcase map" % letter)

	# The popup: a wrong word stays, the right one is taken as soon as it's typed, once.
	var popup := RedeemModal.new()
	add_child(popup)
	var redeemed := [0]
	popup.redeemed.connect(func() -> void: redeemed[0] += 1)
	popup.open()
	popup._field.text = "please"
	popup._ok_button.pressed.emit()
	_assert(redeemed[0] == 0 and popup.is_open() and popup._wrong_label.modulate.a == 1.0, "A wrong word must say so")
	popup._field.text = "YESSIR99"
	popup._on_text_changed(popup._field.text)
	popup._on_ok_pressed()
	_assert(redeemed[0] == 1, "The magic word must work once, without the button")
	popup.queue_free()

	# The visit.
	var sfx := SaveManager.is_sfx_enabled()
	SaveManager.set_night(false)
	SaveManager.add_cash(77)
	SaveManager.add_to_stash(MergeBoard.JUICE_STAND, 2)
	SaveManager._box.append(MergeBoard.BUSH)
	var own := SaveManager.export_save()
	var cash := SaveManager.get_cash()
	var file := FileAccess.get_file_as_bytes(SaveManager.SAVE_PATH)
	_assert(SaveManager.start_visit() and SaveManager.is_visiting() and not SaveManager.start_visit(), "The visit must start, once")
	_assert(SaveManager.get_cash() == 1000000 and SaveManager.get_rubies() == 250000, "The showcase must come with a million coins and 250,000 rubies")
	_assert(Levels.is_top() and SaveManager.get_level_seen() == Levels.MOST and IslandGoals.current().is_empty(), "Nothing must be left to unlock on the showcase")
	var board := MergeBoard.new()
	add_child(board)
	_assert(board._items.size() == items.size() and board._piers.size() == ShowcaseIsland.piers().size(), "Everything on the showcase must have room: %d of %d" % [board._items.size(), items.size()])
	for cell in items:
		_assert(MergeBoard.ground_suits(cell, items[cell], board.is_water), "Item %d at %s must have the right ground" % [items[cell], cell])
		if MergeBoard.is_grand(items[cell]):
			_assert(MergeGrand.is_open(board._items[cell]) and board.get_customers().get_grand().can_reach(board._items[cell]), "Grand building %d must be open" % items[cell])
	# What the board remembers about a shop follows what stands around it.
	var shop: Vector2i = items.find_key(MergeBoard.CAFE)
	var beauty := board.beauty_of(shop)
	_assert(beauty > 0 and board.beauty_of(shop) == beauty and not board.supports_for(shop).is_empty(), "The café must have decorations and support around it")
	var bare := {shop: MergeBoard.CAFE}
	SaveManager.set_merge_items(bare)
	_assert(board.beauty_of(shop) == 0 and board.supports_for(shop).is_empty() and board.get_bushes().is_empty(), "Clearing the island must be noticed")
	board.queue_free()

	SaveManager.add_cash(5000)
	SaveManager.spend_rubies(1000)
	SaveManager.try_update_high_score(9999999, GameMode.Mode.SLASH)
	SaveManager.note_seen()
	_assert(FileAccess.get_file_as_bytes(SaveManager.SAVE_PATH) == file, "A visit must not write to the save")
	_assert(not CloudSave.is_supported() and not CloudSave._can_replace(), "A visit must keep away from the Google account")
	_assert(not PlayGamesManager.submit_score(500, GameMode.Mode.SLASH), "Scores of a visit must not go to the leaderboards")
	SaveManager.set_sfx_enabled(not sfx)

	# Settings has the way back in the place of Redeem, and nothing to reset.
	var settings := SettingsModal.new()
	add_child(settings)
	var pressed := {"home": 0, "redeem": 0}
	settings.go_home_pressed.connect(func() -> void: pressed["home"] += 1)
	settings.redeem_pressed.connect(func() -> void: pressed["redeem"] += 1)
	settings._redeem_button.pressed.emit()
	_assert(pressed["home"] == 1 and pressed["redeem"] == 0 and not settings._reset_button.visible, "On a visit, Settings must offer the way back")

	SaveManager.end_visit()
	_assert(not SaveManager.is_visiting() and SaveManager.get_cash() == cash and SaveManager.export_save() == own, "The player's own progress must come back as it was")
	_assert(SaveManager.is_sfx_enabled() == not sfx, "The sound setting must stay as the player left it")
	SaveManager.set_sfx_enabled(sfx)
	settings.refresh_language()
	settings._redeem_button.pressed.emit()
	_assert(pressed["redeem"] == 1 and settings._reset_button.visible, "At home, Settings must have Redeem")
	_assert(settings._privacy_button.text == Loc.t("settings.privacy") and settings._privacy_button.pressed.is_connected(settings._on_privacy_pressed), "Settings must link to the privacy policy")
	settings.queue_free()

	if not backup.is_empty():
		var f := FileAccess.open(SaveManager.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(backup)
		f.close()
		SaveManager._config = ConfigFile.new()
		SaveManager._load()
	await get_tree().process_frame


## The Record Shop (see GameShops): three levels that merge, cats that pick records from its crates, and DJ Cats.
func _test_record_shop() -> void:
	var id := MergeBoard.RECORD_SHOP
	var mode := GameMode.Mode.DJ
	var items := SaveManager.get_merge_items().duplicate()
	var grand := SaveManager.get_grand().duplicate(true)
	var kept := SaveManager._kept_games.duplicate()
	SaveManager._kept_games.erase(mode)
	for tier in range(3):
		_assert(MergeBoard.is_building(id + tier) and MergeBoard.item_size(id + tier) == tier + 1 and MergeBoard.tier_of(id + tier) == tier, "Record Shop level %d must be %d tiles wide" % [tier + 1, tier + 1])
		var pic := MergeBoard.item_texture(id + tier)
		_assert(pic.get_width() == 32 * (tier + 1) and MergeBoard.item_texture(id + tier, 0, 7) != pic, "Its records must turn")
		_assert(Loc.t(MergeBoard.item_name_key(id + tier)) != MergeBoard.item_name_key(id + tier), "Every level needs a name")
		if tier > 0:
			var worth := func(i: int) -> float: return MergeCustomers.pay_for(i) * MergeCustomers.seats_for(i).size()
			_assert(worth.call(id + tier) > 2.0 * worth.call(id + tier - 1), "A merged Record Shop must bring in more than two apart")
	_assert(MergeBoard.is_max_tier(id + 2) and Economy.STORE_ITEMS.has(id) and not Economy.STORE_ITEMS.has(id + 1), "The shop must sell only the first level")
	_assert(not GameMode.FESTIVAL.has(mode) and GameShops.old_home(mode) == MergeBoard.FESTIVAL and FestivalModal.has_picture(mode), "DJ Cats must have left the festival's menu, with its picture")

	# What a cat does there: every pose is on its sheet, and it holds a record only while it looks at it.
	var held := false
	var danced := false
	for i in range(int(MergeCustomers.DRINK_TIME / 0.05)):
		for groom in [false, true]:
			var pose := MergeCustomers.record_pose(i * 0.05, i, groom)
			_assert(MergeCustomers.WARDROBE.has(pose[0]) and int(pose[1]) < MergeCustomers.COLUMNS and int(pose[2]) < 1, "A pose at the Record Shop must exist")
			held = held or int(pose[2]) == 0
			danced = danced or (pose[0] == MergeCustomers.FUN and int(pose[1]) >= MergeCustomers.DANCE and int(pose[1]) < MergeCustomers.SCRATCH)
	_assert(held and danced, "Cats must pick a record and dance to it")

	# Merging, level 1 up to level 3, and the popup.
	SaveManager.set_merge_items({}, true)
	SaveManager.set_merge_items({Vector2i(0, 2): id, Vector2i(1, 2): id, Vector2i(4, 2): id + 1, Vector2i(3, 7): MergeBoard.BUSH}, true)
	_assert(QuickPlayModal.is_unlocked(mode), "DJ Cats must be open with a Record Shop")
	var home: Control = (load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	get_tree().root.add_child(home)
	await get_tree().process_frame
	var board: MergeBoard = home._board
	board._merge(board._items[Vector2i(0, 2)], Vector2i(0, 2), board._items[Vector2i(1, 2)], Vector2i(1, 2))
	var two: Array = board._items.keys().filter(func(c: Vector2i) -> bool: return int(board._items[c].get_meta("level")) == id + 1)
	_assert(two.size() == 2 and board._can_merge(board._items[two[0]], board._items[two[1]]), "Two Record Stands must make a Record Shop")
	board._merge(board._items[two[0]], two[0], board._items[two[1]], two[1])
	var shop: Variant = null
	for c in board._items.keys():
		if int(board._items[c].get_meta("level")) == id + 2:
			shop = c
	_assert(shop != null, "Two Record Shops must make a Grand Record Shop")
	var cats := board.get_customers()
	for seat in range(MergeCustomers.seats_for(id + 2).size()):
		cats.send_cat(board._items[shop], seat)
	var browsing := 0
	for i in range(900):
		cats.step(0.05)
		browsing = maxi(browsing, cats._customers.filter(func(c: Dictionary) -> bool: return c["state"] == "drink" and c["item"] == board._items[shop]).size())
	_assert(browsing >= 2, "Cats must get to the crates")
	home._on_item_tapped(id + 2, Vector2.ZERO, shop)
	_assert(home._juice_modal.is_open() and home._juice_modal._body_label.text == Loc.t("record.prompt"), "Tapping it must offer DJ Cats")
	home.queue_free()
	await get_tree().process_frame

	# Without it the game is closed, but not for whoever had it before.
	SaveManager.set_merge_items({}, true)
	_assert(not QuickPlayModal.is_unlocked(mode), "DJ Cats needs a Record Shop")
	SaveManager._kept_games.append(mode)
	_assert(QuickPlayModal.is_unlocked(mode), "Whoever played DJ Cats at the festival must keep it")
	SaveManager._kept_games = kept
	SaveManager.set_merge_items(items, true, null, null, grand)
	await get_tree().process_frame


## The Dance Studio (see GameShops): three levels that merge, cats that practise on its light floor, and Dance Floor.
func _test_dance_studio() -> void:
	var id := MergeBoard.DANCE_STUDIO
	var mode := GameMode.Mode.DANCE
	var items := SaveManager.get_merge_items().duplicate()
	var grand := SaveManager.get_grand().duplicate(true)
	var kept := SaveManager._kept_games.duplicate()
	SaveManager._kept_games.erase(mode)
	for tier in range(3):
		_assert(MergeBoard.item_size(id + tier) == tier + 1 and MergeBoard.tier_of(id + tier) == tier, "Dance Studio level %d must be %d tiles wide" % [tier + 1, tier + 1])
		var pic := MergeBoard.item_texture(id + tier)
		_assert(pic.get_width() == 32 * (tier + 1) and MergeBoard.item_texture(id + tier, 0, 7) != pic, "Its lights must change")
		_assert(MergeCustomers.seats_for(id + tier).size() == tier + 1, "Level %d must have room for %d dancers" % [tier + 1, tier + 1])
		_assert(Loc.t(MergeBoard.item_name_key(id + tier)) != MergeBoard.item_name_key(id + tier), "Every level needs a name")
		if tier > 0:
			var worth := func(i: int) -> float: return MergeCustomers.pay_for(i) * MergeCustomers.seats_for(i).size()
			_assert(worth.call(id + tier) > 2.0 * worth.call(id + tier - 1), "A merged Dance Studio must bring in more than two apart")
	_assert(MergeBoard.is_max_tier(id + 2) and Economy.STORE_ITEMS.has(id) and not Economy.STORE_ITEMS.has(id + 1), "The shop must sell only the first level")
	_assert(not GameMode.FESTIVAL.has(mode) and GameShops.old_home(mode) == MergeBoard.FESTIVAL, "Dance Floor must have left the festival's menu")
	var steps := {}
	for i in range(int(MergeCustomers.DRINK_TIME / 0.05)):
		for groom in [false, true]:
			var pose := MergeCustomers.studio_pose(i * 0.05, i % 3, groom)
			_assert(MergeCustomers.WARDROBE.has(pose[0]) and int(pose[1]) < MergeCustomers.COLUMNS and int(pose[2]) == -1, "A pose at the Dance Studio must exist")
			if pose[0] == MergeCustomers.FUN:
				steps[int(pose[1])] = true
	_assert(steps.size() == 4 and steps.keys().min() == MergeCustomers.DANCE, "Cats must dance all four steps")

	# Merging, level 1 up to level 3, dancers that pay, and the popup.
	SaveManager.set_merge_items({}, true)
	SaveManager.set_merge_items({Vector2i(0, 2): id, Vector2i(1, 2): id, Vector2i(4, 2): id + 1, Vector2i(3, 7): MergeBoard.BUSH}, true)
	_assert(QuickPlayModal.is_unlocked(mode), "Dance Floor must be open with a Dance Studio")
	var home: Control = (load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	get_tree().root.add_child(home)
	await get_tree().process_frame
	var board: MergeBoard = home._board
	board._merge(board._items[Vector2i(0, 2)], Vector2i(0, 2), board._items[Vector2i(1, 2)], Vector2i(1, 2))
	var two: Array = board._items.keys().filter(func(c: Vector2i) -> bool: return int(board._items[c].get_meta("level")) == id + 1)
	_assert(two.size() == 2 and board._can_merge(board._items[two[0]], board._items[two[1]]), "Two Little Dance Floors must make a Dance Studio")
	board._merge(board._items[two[0]], two[0], board._items[two[1]], two[1])
	var shop: Variant = null
	for c in board._items.keys():
		if int(board._items[c].get_meta("level")) == id + 2:
			shop = c
	_assert(shop != null, "Two Dance Studios must make a Grand Dance Studio")
	var cats := board.get_customers()
	for seat in range(3):
		cats.send_cat(board._items[shop], seat)
	var cash := SaveManager.get_cash()
	var dancing := 0
	for i in range(900):
		cats.step(0.05)
		dancing = maxi(dancing, cats._customers.filter(func(c: Dictionary) -> bool: return c["state"] == "drink" and c["item"] == board._items[shop]).size())
	_assert(dancing >= 2 and SaveManager.get_cash() > cash, "Cats must get onto the light floor, and pay")
	home._on_item_tapped(id + 2, Vector2.ZERO, shop)
	_assert(home._juice_modal.is_open() and home._juice_modal._body_label.text == Loc.t("studio.prompt"), "Tapping it must offer Dance Floor")
	home.queue_free()
	await get_tree().process_frame

	# Without it the game is closed, but not for whoever had it before.
	SaveManager.set_merge_items({}, true)
	_assert(not QuickPlayModal.is_unlocked(mode), "Dance Floor needs a Dance Studio")
	SaveManager._kept_games.append(mode)
	_assert(QuickPlayModal.is_unlocked(mode), "Whoever played Dance Floor at the festival must keep it")
	SaveManager._kept_games = kept
	SaveManager.set_merge_items(items, true, null, null, grand)
	await get_tree().process_frame


## The Guitar Shop (see GameShops): three levels that merge, buskers, cats that try out guitars, and Cat Band.
func _test_guitar_shop() -> void:
	var id := MergeBoard.GUITAR_SHOP
	var mode := GameMode.Mode.BAND
	var items := SaveManager.get_merge_items().duplicate()
	var grand := SaveManager.get_grand().duplicate(true)
	var kept := SaveManager._kept_games.duplicate()
	SaveManager._kept_games.erase(mode)
	for tier in range(3):
		_assert(MergeBoard.is_building(id + tier) and MergeBoard.item_size(id + tier) == tier + 1 and MergeBoard.tier_of(id + tier) == tier, "Guitar Shop level %d must be %d tiles wide" % [tier + 1, tier + 1])
		var pic := MergeBoard.item_texture(id + tier)
		_assert(pic.get_width() == 32 * (tier + 1) and MergeBoard.item_texture(id + tier, 0, 7) != pic, "Its buskers must play")
		_assert(Loc.t(MergeBoard.item_name_key(id + tier)) != MergeBoard.item_name_key(id + tier), "Every level needs a name")
		if tier > 0:
			var worth := func(i: int) -> float: return MergeCustomers.pay_for(i) * MergeCustomers.seats_for(i).size()
			_assert(worth.call(id + tier) > 2.0 * worth.call(id + tier - 1), "A merged Guitar Shop must bring in more than two apart")
	_assert(MergeBoard.is_max_tier(id + 2) and Economy.STORE_ITEMS.has(id) and not Economy.STORE_ITEMS.has(id + 1), "The shop must sell only the first level")
	_assert(not GameMode.FESTIVAL.has(mode) and GameShops.old_home(mode) == MergeBoard.FESTIVAL and FestivalModal.has_picture(mode), "Cat Band must have left the festival's menu, with its picture")

	# What a cat does there: every pose is on its sheet, and it holds a guitar only while it tries it out.
	var held := false
	var danced := false
	for i in range(int(MergeCustomers.DRINK_TIME / 0.05)):
		for groom in [false, true]:
			var pose := MergeCustomers.guitar_pose(i * 0.05, i, groom)
			_assert(MergeCustomers.WARDROBE.has(pose[0]) and int(pose[1]) < MergeCustomers.COLUMNS and int(pose[2]) < 1, "A pose at the Guitar Shop must exist")
			held = held or int(pose[2]) == 0
			danced = danced or (pose[0] == MergeCustomers.FUN and int(pose[1]) >= MergeCustomers.DANCE and int(pose[1]) < MergeCustomers.SCRATCH)
	_assert(held and danced, "Cats must try out a guitar and dance")

	# Merging, level 1 up to level 3, and the popup.
	SaveManager.set_merge_items({}, true)
	SaveManager.set_merge_items({Vector2i(0, 2): id, Vector2i(1, 2): id, Vector2i(4, 2): id + 1, Vector2i(3, 7): MergeBoard.BUSH}, true)
	_assert(QuickPlayModal.is_unlocked(mode), "Cat Band must be open with a Guitar Shop")
	var home: Control = (load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	get_tree().root.add_child(home)
	await get_tree().process_frame
	var board: MergeBoard = home._board
	board._merge(board._items[Vector2i(0, 2)], Vector2i(0, 2), board._items[Vector2i(1, 2)], Vector2i(1, 2))
	var two: Array = board._items.keys().filter(func(c: Vector2i) -> bool: return int(board._items[c].get_meta("level")) == id + 1)
	_assert(two.size() == 2 and board._can_merge(board._items[two[0]], board._items[two[1]]), "Two Busking Stages must make a Guitar Shop")
	board._merge(board._items[two[0]], two[0], board._items[two[1]], two[1])
	var shop: Variant = null
	for c in board._items.keys():
		if int(board._items[c].get_meta("level")) == id + 2:
			shop = c
	_assert(shop != null, "Two Guitar Shops must make a Grand Guitar Shop")
	var cats := board.get_customers()
	for seat in range(MergeCustomers.seats_for(id + 2).size()):
		cats.send_cat(board._items[shop], seat)
	var browsing := 0
	for i in range(900):
		cats.step(0.05)
		browsing = maxi(browsing, cats._customers.filter(func(c: Dictionary) -> bool: return c["state"] == "drink" and c["item"] == board._items[shop]).size())
	_assert(browsing >= 2, "Cats must get to the buskers")
	home._on_item_tapped(id + 2, Vector2.ZERO, shop)
	_assert(home._juice_modal.is_open() and home._juice_modal._body_label.text == Loc.t("guitar.prompt"), "Tapping it must offer Cat Band")
	home.queue_free()
	await get_tree().process_frame

	# Without it the game is closed, but not for whoever had it before.
	SaveManager.set_merge_items({}, true)
	_assert(not QuickPlayModal.is_unlocked(mode), "Cat Band needs a Guitar Shop")
	SaveManager._kept_games.append(mode)
	_assert(QuickPlayModal.is_unlocked(mode), "Whoever played Cat Band at the festival must keep it")
	SaveManager._kept_games = kept
	SaveManager.set_merge_items(items, true, null, null, grand)
	await get_tree().process_frame


## The Juice Bar (see GameShops): three levels that merge, cats that wait at its counter, and Juice Slide.
func _test_juice_bar() -> void:
	var id := MergeBoard.JUICE_BAR
	var mode := GameMode.Mode.SIP
	var items := SaveManager.get_merge_items().duplicate()
	var grand := SaveManager.get_grand().duplicate(true)
	var kept := SaveManager._kept_games.duplicate()
	SaveManager._kept_games.erase(mode)
	for tier in range(3):
		_assert(MergeBoard.item_size(id + tier) == tier + 1 and MergeBoard.tier_of(id + tier) == tier and not MergeBoard.is_juice_stand(id + tier), "Juice Bar level %d must be %d tiles wide" % [tier + 1, tier + 1])
		var pic := MergeBoard.item_texture(id + tier)
		_assert(pic.get_width() == 32 * (tier + 1) and MergeBoard.item_texture(id + tier, 0, 3) != pic, "Its drink must slide")
		_assert(MergeCustomers.seats_for(id + tier).size() == tier + 1, "Level %d must have room for %d guests" % [tier + 1, tier + 1])
		for lang: String in Loc.TABLES:
			_assert((Loc.TABLES[lang].STRINGS as Dictionary).has(GameShops.name_key(id + tier)), "Every level needs its name in %s" % lang)
		_assert(Loc.t(GameShops.name_key(id + tier)) != Loc.t("merge.juice_5"), "It mustn't be called the same as a Juice Stand")
		if tier > 0:
			var worth := func(i: int) -> float: return MergeCustomers.pay_for(i) * MergeCustomers.seats_for(i).size()
			_assert(worth.call(id + tier) > 2.0 * worth.call(id + tier - 1), "A merged Juice Bar must bring in more than two apart")
	_assert(MergeBoard.is_max_tier(id + 2) and Economy.STORE_ITEMS.has(id) and not Economy.STORE_ITEMS.has(id + 1), "The shop must sell only the first level")
	_assert(not GameMode.HARVEST.has(mode) and GameShops.old_home(mode) == MergeBoard.HARVEST and FestivalModal.has_picture(mode), "Juice Slide must have left the market's menu, with its picture")

	# Merging, level 1 up to level 3, guests that pay, and the popup.
	SaveManager.set_merge_items({}, true)
	SaveManager.set_merge_items({Vector2i(0, 2): id, Vector2i(1, 2): id, Vector2i(4, 2): id + 1, Vector2i(3, 7): MergeBoard.BUSH}, true)
	_assert(QuickPlayModal.is_unlocked(mode), "Juice Slide must be open with a Juice Bar")
	var home: Control = (load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	get_tree().root.add_child(home)
	await get_tree().process_frame
	var board: MergeBoard = home._board
	board._merge(board._items[Vector2i(0, 2)], Vector2i(0, 2), board._items[Vector2i(1, 2)], Vector2i(1, 2))
	var two: Array = board._items.keys().filter(func(c: Vector2i) -> bool: return int(board._items[c].get_meta("level")) == id + 1)
	_assert(two.size() == 2 and board._can_merge(board._items[two[0]], board._items[two[1]]), "Two of level 1 must make level 2")
	board._merge(board._items[two[0]], two[0], board._items[two[1]], two[1])
	var shop: Variant = null
	for c in board._items.keys():
		if int(board._items[c].get_meta("level")) == id + 2:
			shop = c
	_assert(shop != null, "Two of level 2 must make level 3")
	var cats := board.get_customers()
	for seat in range(3):
		cats.send_cat(board._items[shop], seat)
	var cash := SaveManager.get_cash()
	var guests := 0
	for i in range(900):
		cats.step(0.05)
		guests = maxi(guests, cats._customers.filter(func(c: Dictionary) -> bool: return c["state"] == "drink" and c["item"] == board._items[shop]).size())
	_assert(guests >= 2 and SaveManager.get_cash() > cash, "Cats must come to the bar, and pay")
	home._on_item_tapped(id + 2, Vector2.ZERO, shop)
	_assert(home._juice_modal.is_open() and home._juice_modal._body_label.text == Loc.t("bar.prompt") and GameShops.mode_of(home._play_item) == mode, "Tapping it must offer Juice Slide")
	home.queue_free()
	await get_tree().process_frame

	# Without it the game is closed, but not for whoever had it before.
	SaveManager.set_merge_items({}, true)
	_assert(not QuickPlayModal.is_unlocked(mode), "Juice Slide needs a Juice Bar")
	SaveManager._kept_games.append(mode)
	_assert(QuickPlayModal.is_unlocked(mode), "Whoever played Juice Slide at the market must keep it")
	SaveManager._kept_games = kept
	SaveManager.set_merge_items(items, true, null, null, grand)
	await get_tree().process_frame


## The Ice Workshop (see GameShops): three levels that merge, cats that come for ice lollies, and Build the Igloo.
func _test_ice_workshop() -> void:
	var id := MergeBoard.ICE_WORKSHOP
	var mode := GameMode.Mode.IGLOO
	var items := SaveManager.get_merge_items().duplicate()
	var grand := SaveManager.get_grand().duplicate(true)
	var kept := SaveManager._kept_games.duplicate()
	SaveManager._kept_games.erase(mode)
	for tier in range(3):
		_assert(MergeBoard.item_size(id + tier) == tier + 1 and MergeBoard.tier_of(id + tier) == tier, "Ice Workshop level %d must be %d tiles wide" % [tier + 1, tier + 1])
		var pic := MergeBoard.item_texture(id + tier)
		_assert(pic.get_width() == 32 * (tier + 1) and MergeBoard.item_texture(id + tier, 0, 7) != pic, "Its cats must work")
		_assert(MergeCustomers.seats_for(id + tier).size() == tier + 1, "Level %d must serve %d cats" % [tier + 1, tier + 1])
		_assert(Loc.t(MergeBoard.item_name_key(id + tier)) != MergeBoard.item_name_key(id + tier), "Every level needs a name")
		if tier > 0:
			var worth := func(i: int) -> float: return MergeCustomers.pay_for(i) * MergeCustomers.seats_for(i).size()
			_assert(worth.call(id + tier) > 2.0 * worth.call(id + tier - 1), "A merged Ice Workshop must bring in more than two apart")
	_assert(MergeBoard.is_max_tier(id + 2) and Economy.STORE_ITEMS.has(id) and not Economy.STORE_ITEMS.has(id + 1) and Economy.item_price(id) > 0, "The shop must sell only the first level")
	_assert(not GameMode.RESORT.has(mode) and not DailyMissions.RESORT_MINIGAMES.has(mode) and GameShops.old_home(mode) == MergeBoard.SKI_RESORT, "Build the Igloo must have left the resort's menu")

	# Merging, level 1 up to level 3, cats with ice lollies that pay, and the popup.
	SaveManager.set_merge_items({}, true)
	SaveManager.set_merge_items({Vector2i(0, 2): id, Vector2i(1, 2): id, Vector2i(4, 2): id + 1, Vector2i(3, 7): MergeBoard.BUSH}, true)
	_assert(QuickPlayModal.is_unlocked(mode), "Build the Igloo must be open with an Ice Workshop")
	var asked := false
	for d in range(120):
		for m in DailyMissions.generate("2027-05-%02d" % (d % 28 + 1) + str(d)):
			asked = asked or int(m["mode"]) == mode
	_assert(asked, "Missions for it must come up with an Ice Workshop")
	var home: Control = (load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	get_tree().root.add_child(home)
	await get_tree().process_frame
	var board: MergeBoard = home._board
	board._merge(board._items[Vector2i(0, 2)], Vector2i(0, 2), board._items[Vector2i(1, 2)], Vector2i(1, 2))
	var two: Array = board._items.keys().filter(func(c: Vector2i) -> bool: return int(board._items[c].get_meta("level")) == id + 1)
	_assert(two.size() == 2 and board._can_merge(board._items[two[0]], board._items[two[1]]), "Two Ice Stands must make an Ice Hut")
	board._merge(board._items[two[0]], two[0], board._items[two[1]], two[1])
	var shop: Variant = null
	for c in board._items.keys():
		if int(board._items[c].get_meta("level")) == id + 2:
			shop = c
	_assert(shop != null, "Two Ice Huts must make an Ice Workshop")
	var cats := board.get_customers()
	for seat in range(3):
		cats.send_cat(board._items[shop], seat)
	var cash := SaveManager.get_cash()
	var bites := {}
	for i in range(900):
		cats.step(0.05)
		for c in cats._customers:
			if c["state"] == "drink" and c["item"] == board._items[shop] and (c["prop"] as Sprite2D).visible:
				_assert((c["prop"] as Sprite2D).texture == GameShops.info(id)["food"]["sheet"], "They must eat ice lollies")
				bites[(c["prop"] as Sprite2D).frame % 3] = true
	_assert(bites.size() == 3 and SaveManager.get_cash() > cash, "The lollies must go bite by bite, and be paid for")
	home._on_item_tapped(id + 2, Vector2.ZERO, shop)
	_assert(home._juice_modal.is_open() and home._juice_modal._body_label.text == Loc.t("ice.prompt"), "Tapping it must offer Build the Igloo")
	home.queue_free()
	await get_tree().process_frame

	# Without it the game is closed, but not for whoever had it before.
	SaveManager.set_merge_items({}, true)
	_assert(not QuickPlayModal.is_unlocked(mode), "Build the Igloo needs an Ice Workshop")
	SaveManager._kept_games.append(mode)
	_assert(QuickPlayModal.is_unlocked(mode), "Whoever played Build the Igloo at the resort must keep it")
	SaveManager._kept_games = kept
	SaveManager.set_merge_items(items, true, null, null, grand)
	await get_tree().process_frame


## The Ski Shop (see GameShops): three levels that merge, cats that try skis on, and Ski Race.
func _test_ski_shop() -> void:
	var id := MergeBoard.SKI_SHOP
	var mode := GameMode.Mode.SKI
	var items := SaveManager.get_merge_items().duplicate()
	var grand := SaveManager.get_grand().duplicate(true)
	var kept := SaveManager._kept_games.duplicate()
	SaveManager._kept_games.erase(mode)
	for tier in range(3):
		_assert(MergeBoard.item_size(id + tier) == tier + 1 and MergeBoard.tier_of(id + tier) == tier, "Ski Shop level %d must be %d tiles wide" % [tier + 1, tier + 1])
		_assert(MergeBoard.item_texture(id + tier).get_width() == 32 * (tier + 1), "Its picture must be cut into frames")
		_assert(MergeCustomers.seats_for(id + tier).size() == tier + 1, "Level %d must have room for %d cats" % [tier + 1, tier + 1])
		_assert(Loc.t(MergeBoard.item_name_key(id + tier)) != MergeBoard.item_name_key(id + tier), "Every level needs a name")
		if tier > 0:
			var worth := func(i: int) -> float: return MergeCustomers.pay_for(i) * MergeCustomers.seats_for(i).size()
			_assert(worth.call(id + tier) > 2.0 * worth.call(id + tier - 1), "A merged Ski Shop must bring in more than two apart")
	_assert(MergeBoard.is_max_tier(id + 2) and Economy.STORE_ITEMS.has(id) and not Economy.STORE_ITEMS.has(id + 1), "The shop must sell only the first level")
	_assert(not GameMode.RESORT.has(mode) and GameShops.old_home(mode) == MergeBoard.SKI_RESORT, "Ski Race must have left the resort's menu")
	for i in range(int(MergeCustomers.DRINK_TIME / 0.05)):
		for groom in [false, true]:
			var pose := MergeCustomers.ski_shop_pose(i * 0.05, i % 3, groom)
			_assert(MergeCustomers.WARDROBE.has(pose[0]) and int(pose[1]) < MergeCustomers.COLUMNS and int(pose[2]) == -1, "A pose at the Ski Shop must exist")

	# Merging, level 1 up to level 3, cats that try skis on and pay, and the popup.
	SaveManager.set_merge_items({}, true)
	SaveManager.set_merge_items({Vector2i(0, 2): id, Vector2i(1, 2): id, Vector2i(4, 2): id + 1, Vector2i(3, 7): MergeBoard.BUSH}, true)
	_assert(QuickPlayModal.is_unlocked(mode), "Ski Race must be open with a Ski Shop")
	var home: Control = (load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	get_tree().root.add_child(home)
	await get_tree().process_frame
	var board: MergeBoard = home._board
	board._merge(board._items[Vector2i(0, 2)], Vector2i(0, 2), board._items[Vector2i(1, 2)], Vector2i(1, 2))
	var two: Array = board._items.keys().filter(func(c: Vector2i) -> bool: return int(board._items[c].get_meta("level")) == id + 1)
	_assert(two.size() == 2 and board._can_merge(board._items[two[0]], board._items[two[1]]), "Two Ski Stands must make a Ski Shop")
	board._merge(board._items[two[0]], two[0], board._items[two[1]], two[1])
	var shop: Variant = null
	for c in board._items.keys():
		if int(board._items[c].get_meta("level")) == id + 2:
			shop = c
	_assert(shop != null, "Two Ski Shops must make a Grand Ski Shop")
	var cats := board.get_customers()
	for seat in range(3):
		cats.send_cat(board._items[shop], seat)
	var cash := SaveManager.get_cash()
	var skiing := 0
	var warm := false
	for i in range(900):
		cats.step(0.05)
		var on := 0
		for c: Dictionary in cats._customers:
			if not is_instance_valid(c["sprite"]):
				continue
			var s: Sprite2D = c["sprite"]
			if s.texture == MergeSki.SKIERS:
				on += 1
				_assert(c["state"] == "drink" and s.hframes == MergeSki.SKI_COLUMNS, "Skis are only for the Ski Shop")
			elif c["state"] != "grand":
				_assert(s.hframes == MergeCustomers.COLUMNS and s.vframes == MergeCustomers.VARIANTS, "A cat must be itself again without skis")
				warm = warm or (c["state"] == "leave" and int(c.get("look", -1)) >= 0)
		skiing = maxi(skiing, on)
	_assert(skiing == 2 and warm and SaveManager.get_cash() > cash, "Two cats must try skis on, and leave in something warm once they paid: %d %s" % [skiing, warm])
	home._on_item_tapped(id + 2, Vector2.ZERO, shop)
	_assert(home._juice_modal.is_open() and home._juice_modal._body_label.text == Loc.t("ski_shop.prompt"), "Tapping it must offer Ski Race")
	home.queue_free()
	await get_tree().process_frame

	# Without it the game is closed, but not for whoever had it before.
	SaveManager.set_merge_items({}, true)
	_assert(not QuickPlayModal.is_unlocked(mode), "Ski Race needs a Ski Shop")
	SaveManager._kept_games.append(mode)
	_assert(QuickPlayModal.is_unlocked(mode), "Whoever played Ski Race at the resort must keep it")
	SaveManager._kept_games = kept
	SaveManager.set_merge_items(items, true, null, null, grand)
	await get_tree().process_frame


## The Carnival Booth (see GameShops): three levels that merge, cats that win plush cats, and Fruit Shooter.
func _test_carnival_booth() -> void:
	var id := MergeBoard.CARNIVAL_BOOTH
	var mode := GameMode.Mode.SHOOTER
	var items := SaveManager.get_merge_items().duplicate()
	var grand := SaveManager.get_grand().duplicate(true)
	var kept := SaveManager._kept_games.duplicate()
	SaveManager._kept_games.erase(mode)
	for tier in range(3):
		_assert(MergeBoard.item_size(id + tier) == tier + 1 and MergeBoard.tier_of(id + tier) == tier, "Carnival Booth level %d must be %d tiles wide" % [tier + 1, tier + 1])
		var pic := MergeBoard.item_texture(id + tier)
		_assert(pic.get_width() == 32 * (tier + 1) and MergeBoard.item_texture(id + tier, 0, 7) != pic, "Its targets must move")
		_assert(MergeCustomers.seats_for(id + tier).size() == tier + 1, "Level %d must have room for %d cats" % [tier + 1, tier + 1])
		for lang: String in Loc.TABLES:
			_assert((Loc.TABLES[lang].STRINGS as Dictionary).has(GameShops.name_key(id + tier)), "Every level needs its name in %s" % lang)
		if tier > 0:
			var worth := func(i: int) -> float: return MergeCustomers.pay_for(i) * MergeCustomers.seats_for(i).size()
			_assert(worth.call(id + tier) > 2.0 * worth.call(id + tier - 1), "A merged Carnival Booth must bring in more than two apart")
	_assert(MergeBoard.BOOTH_THROW.min() == 0 and MergeBoard.BOOTH_THROW.max() == 7, "The whole throw must be shown")
	_assert(MergeBoard.is_max_tier(id + 2) and Economy.STORE_ITEMS.has(id) and not Economy.STORE_ITEMS.has(id + 1), "The shop must sell only the first level")
	_assert(not GameMode.SUMMER.has(mode) and GameShops.old_home(mode) == MergeBoard.SUMMER_ISLAND, "Fruit Shooter must have left the island's menu")

	# Merging, level 1 up to level 3, cats that win a prize and pay, and the popup.
	SaveManager.set_merge_items({}, true)
	SaveManager.set_merge_items({Vector2i(0, 2): id, Vector2i(1, 2): id, Vector2i(4, 2): id + 1, Vector2i(3, 7): MergeBoard.BUSH}, true)
	_assert(QuickPlayModal.is_unlocked(mode), "Fruit Shooter must be open with a Carnival Booth")
	var home: Control = (load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
	get_tree().root.add_child(home)
	await get_tree().process_frame
	var board: MergeBoard = home._board
	board._merge(board._items[Vector2i(0, 2)], Vector2i(0, 2), board._items[Vector2i(1, 2)], Vector2i(1, 2))
	var two: Array = board._items.keys().filter(func(c: Vector2i) -> bool: return int(board._items[c].get_meta("level")) == id + 1)
	_assert(two.size() == 2 and board._can_merge(board._items[two[0]], board._items[two[1]]), "Two of level 1 must make level 2")
	board._merge(board._items[two[0]], two[0], board._items[two[1]], two[1])
	var shop: Variant = null
	for c in board._items.keys():
		if int(board._items[c].get_meta("level")) == id + 2:
			shop = c
	_assert(shop != null, "Two of level 2 must make level 3")
	var cats := board.get_customers()
	for seat in range(3):
		cats.send_cat(board._items[shop], seat)
	var cash := SaveManager.get_cash()
	var guests := 0
	var prize := false
	for i in range(900):
		cats.step(0.05)
		var there := cats._customers.filter(func(c: Dictionary) -> bool: return c["state"] == "drink" and c["item"] == board._items[shop])
		guests = maxi(guests, there.size())
		prize = prize or there.any(func(c: Dictionary) -> bool: return (c["prop"] as Sprite2D).visible and (c["prop"] as Sprite2D).texture == MergeCustomers.PLUSH_PROPS)
	_assert(guests >= 2 and prize and SaveManager.get_cash() > cash, "Cats must come to the booth, win a plush cat, and pay")
	home._on_item_tapped(id + 2, Vector2.ZERO, shop)
	_assert(home._juice_modal.is_open() and home._juice_modal._body_label.text == Loc.t("booth.prompt") and GameShops.mode_of(home._play_item) == mode, "Tapping it must offer Fruit Shooter")
	home.queue_free()
	await get_tree().process_frame

	# Without it the game is closed, but not for whoever had it before.
	SaveManager.set_merge_items({}, true)
	_assert(not QuickPlayModal.is_unlocked(mode), "Fruit Shooter needs a Carnival Booth")
	SaveManager._kept_games.append(mode)
	_assert(QuickPlayModal.is_unlocked(mode), "Whoever played Fruit Shooter at the island must keep it")
	SaveManager._kept_games = kept
	SaveManager.set_merge_items(items, true, null, null, grand)
	await get_tree().process_frame


## The Tile Workshop, Camel Stable, Treasure Museum, Lantern Shop, Hedge Maze and Midnight Pub (see GameShops): three levels that merge,
## cats that get something to hold and pay, their mini-games, and the ghost cats round a Lantern Shop at night.
func _test_desert_and_manor_shops() -> void:
	var items := SaveManager.get_merge_items().duplicate()
	var grand := SaveManager.get_grand().duplicate(true)
	var kept := SaveManager._kept_games.duplicate()
	var night := SaveManager.is_night()
	for id: int in [MergeBoard.TILE_WORKSHOP, MergeBoard.CAMEL_STABLE, MergeBoard.TREASURE_MUSEUM, MergeBoard.LANTERN_SHOP, MergeBoard.HEDGE_MAZE, MergeBoard.MIDNIGHT_PUB]:
		var mode := GameShops.mode_of(id)
		var title := Loc.t(GameShops.name_key(id + 1))
		SaveManager._kept_games.erase(mode)
		for tier in range(3):
			_assert(MergeBoard.item_size(id + tier) == tier + 1 and MergeBoard.tier_of(id + tier) == tier, "%s level %d must be %d tiles wide" % [title, tier + 1, tier + 1])
			var pic := MergeBoard.item_texture(id + tier)
			var last := int(MergeBoard.ITEM_FRAMES[id + tier]) - 1
			_assert(pic.get_width() == 32 * (tier + 1) and MergeBoard.item_texture(id + tier, 0, last) != pic, "%s must move" % title)
			var loop: Array = MergeBoard.ITEM_LOOPS[id + tier][1]
			_assert(loop.min() == 0 and loop.max() == last, "%s must show every frame" % title)
			var glow: Texture2D = load("res://assets/merge/night/%s.png" % MergeNight.GLOW_FILES[id + tier])
			_assert(glow.get_size() == (MergeBoard.ITEM_TEXTURES[id + tier] as Texture2D).get_size(), "The night picture of %s must fit" % title)
			_assert(MergeCustomers.seats_for(id + tier).size() == tier + 1, "%s level %d must have room for %d cats" % [title, tier + 1, tier + 1])
			for lang: String in Loc.TABLES:
				for key: String in [GameShops.name_key(id + tier), GameShops.prompt_key(id), "store.desc_%d" % id]:
					_assert((Loc.TABLES[lang].STRINGS as Dictionary).has(key), "%s is missing in %s" % [key, lang])
			if tier > 0:
				var worth := func(i: int) -> float: return MergeCustomers.pay_for(i) * MergeCustomers.seats_for(i).size()
				_assert(worth.call(id + tier) > 2.0 * worth.call(id + tier - 1), "A merged %s must bring in more than two apart" % title)
		_assert(MergeBoard.is_max_tier(id + 2) and Economy.STORE_ITEMS.has(id) and not Economy.STORE_ITEMS.has(id + 1), "The shop must sell only the first level")

		# Merging up to level 3, cats that come and pay, and the popup.
		SaveManager.set_merge_items({}, true)
		_assert(not QuickPlayModal.is_unlocked(mode), "Its game must need a %s" % title)
		SaveManager.set_merge_items({Vector2i(0, 2): id, Vector2i(1, 2): id, Vector2i(4, 2): id + 1, Vector2i(3, 7): MergeBoard.BUSH}, true)
		_assert(QuickPlayModal.is_unlocked(mode), "Its game must be open with a %s" % title)
		SaveManager.set_night(true)
		var home: Control = (load(SceneManager.MERGE_SCENE) as PackedScene).instantiate()
		get_tree().root.add_child(home)
		await get_tree().process_frame
		var board: MergeBoard = home._board
		var find := func(level: int) -> Array: return board._items.keys().filter(func(c: Vector2i) -> bool: return int(board._items[c].get_meta("level")) == level)
		board._merge(board._items[Vector2i(0, 2)], Vector2i(0, 2), board._items[Vector2i(1, 2)], Vector2i(1, 2))
		var two: Array = find.call(id + 1)
		_assert(two.size() == 2 and board._can_merge(board._items[two[0]], board._items[two[1]]), "Two of level 1 must make level 2")
		board._merge(board._items[two[0]], two[0], board._items[two[1]], two[1])
		var top: Array = find.call(id + 2)
		_assert(top.size() == 1, "Two of level 2 must make level 3")
		var shop: Sprite2D = board._items[top[0]]
		var cats := board.get_customers()
		for seat in range(3):
			cats.send_cat(shop, seat)
		var cash := SaveManager.get_cash()
		var gifts := {}
		var guests := 0
		for i in range(900):
			cats.step(0.05)
			var there := cats._customers.filter(func(c: Dictionary) -> bool: return c["state"] == "drink" and c["item"] == shop)
			guests = maxi(guests, there.size())
			for c: Dictionary in there:
				var prop: Sprite2D = c["prop"]
				if prop.visible:
					_assert(prop.texture == MergeCustomers.SHOP_PROPS, "Cats must hold something from the %s" % title)
					gifts[prop.frame] = true
		var gift := int(GameShops.info(id)["gift"])
		_assert(guests >= 2 and SaveManager.get_cash() > cash, "Cats must come to the %s and pay" % title)
		_assert(not gifts.is_empty() and gifts.keys().all(func(n: int) -> bool: return n >= gift and n < gift + MergeCustomers.GIFT_KINDS), "And hold its own things (got %s)" % [gifts.keys()])
		if id == MergeBoard.LANTERN_SHOP:
			board.night = 1.0
			board._night.update(0.1)
			var ghosts: Array = shop.get_meta("ghosts", [])
			_assert(ghosts.size() == 2 and ghosts.all(func(s: Sprite2D) -> bool: return s.visible), "Two ghost cats must come to a big Lantern Shop at night")
			board.night = 0.0
			board._night.update(0.1)
			_assert(ghosts.all(func(s: Sprite2D) -> bool: return not s.visible), "And leave in the morning")
		home._on_item_tapped(id + 2, Vector2.ZERO, top[0])
		_assert(home._juice_modal.is_open() and home._juice_modal._body_label.text == Loc.t(GameShops.prompt_key(id)) and GameShops.mode_of(home._play_item) == mode, "Tapping it must offer its game")
		home.queue_free()
		await get_tree().process_frame

		SaveManager.set_merge_items({}, true)
		SaveManager._kept_games.append(mode)
		_assert(QuickPlayModal.is_unlocked(mode), "Whoever had the game before must keep it")
	var menu := FestivalModal.new(MergeBoard.DESERT_EMPIRE)
	add_child(menu)
	await get_tree().process_frame
	menu.refresh_language()
	_assert([143, 146, 149].all(func(id: int) -> bool: return menu._subtitle_label.text.contains(Loc.t(GameShops.name_key(id + 1)))), "The empire must say which buildings have its games")
	menu.queue_free()
	SaveManager._kept_games = kept
	SaveManager.set_night(night)
	SaveManager.set_merge_items({}, true)
	SaveManager.set_merge_items(items, true, null, null, grand)
	await get_tree().process_frame


## What keeps a big island smooth: it must do less work without anything turning out differently.
func _test_big_island_saves_work() -> void:
	# What customers pay is written down a little later, but never lost when the game is left.
	var cash := SaveManager.get_cash()
	var on_disk := func() -> int:
		var config := ConfigFile.new()
		config.load(SaveManager.SAVE_PATH)
		return int(config.get_value(SaveManager.SECTION_WALLET, SaveManager.KEY_CASH, -1))
	SaveManager.add_cash(1)
	_assert(on_disk.call() == cash + 1, "Cash must be written down at once")
	SaveManager.add_cash(5, true)
	_assert(SaveManager.get_cash() == cash + 6 and on_disk.call() == cash + 1, "What a customer pays must count at once and be written later")
	SaveManager._process(SaveManager.SAVE_GAP + 0.1)
	_assert(on_disk.call() == cash + 6, "What customers pay must be written down after a while")
	SaveManager.add_cash(5, true)
	SaveManager.notification(NOTIFICATION_APPLICATION_PAUSED)
	_assert(on_disk.call() == cash + 11, "Leaving the game must write down what customers paid")

	# How far apart two footprints are, against counting tile by tile.
	for x in range(-6, 7):
		for y in range(-6, 7):
			var least := 99
			for a in [Vector2i(0, 0), Vector2i(1, 0)]:
				for b in MergeBoard.footprint(Vector2i(x, y), MergeBoard.CAFE):
					least = mini(least, maxi(absi(a.x - b.x), absi(a.y - b.y)))
			_assert(MergeBoard._tiles_between(Vector2i.ZERO, Vector2i(2, 1), Vector2i(x, y), Vector2i(3, 3)) == least, "Footprints at (%d, %d) must be %d tiles apart" % [x, y, least])

	SaveManager.start_visit()
	var scene: Node = load(SceneManager.HOME_SCENE).instantiate()
	add_child(scene)
	await get_tree().process_frame
	var board: MergeBoard = scene._board
	var cats := board.get_customers()

	# A closed shop catches up when it opens, and an open one follows the wallet.
	SaveManager.spend_cash(SaveManager.get_cash())
	scene._store_modal.open()
	var buy: Button = scene._store_modal.get_buy_button(MergeBoard.CAFE)
	_assert(buy.disabled, "Without cash nothing may be for sale")
	SaveManager.add_cash(1000000)
	_assert(not buy.disabled, "An open shop must follow the wallet")
	scene._store_modal.close()

	# Cats that nobody sees are moved on less often, but get just as far.
	var lists := board.items_by_level()
	var count := 0
	for id in lists:
		count += (lists[id] as Array).size()
	_assert(count == board.get_item_sprites().size(), "Every item must be in the lists by kind")
	var from := board.cell_to_local(board.get_cells()[0])
	var far: Array[float] = []
	for looked_at in [true, false]:
		var c := cats.new_cat({"item": null, "seat": 0, "grand": false}, from)
		var s: Sprite2D = c["sprite"]
		s.position = from
		c.merge({"state": "leave", "home": from + Vector2(0.0, 300.0), "route": [from + Vector2(0.0, 20.0), from + Vector2(0.0, 300.0)], "route_to": Vector2.ZERO}, true)
		cats._customers = [c] as Array[Dictionary]
		var goal := cats._bush_home(c, s).position + Vector2(0.0, MergeCustomers.HOP_LAND)
		c["route_to"] = goal
		board._pan = Vector2.ZERO if looked_at else Vector2(1e6, 1e6)
		for i in range(120):
			c["bush_look"] = float(c["t"]) + 0.1
			cats._spawn_timer = 9.0
			cats._seen_rect = Rect2(-1e6, -1e6, 2e6, 2e6) if looked_at else Rect2()
			var since := 1.0 / 60.0 + float(c.get("wait", 0.0))
			if since < cats._patience(c):
				c["wait"] = since
			else:
				c["wait"] = 0.0
				cats._update(c, since)
		far.append(s.position.y - from.y)
	_assert(far[0] > 20.0 and absf(far[0] - far[1]) < 4.0, "Cats off the screen must walk as fast as the others (%s)" % [far])

	# The land is only drawn again where it changed.
	var plot := MergeBoard.plot_of(board.get_cells()[0])
	var looks := board.shown_looks(plot)
	_assert(board._land._plots.size() == SaveManager.get_merge_plots().size() and board._land._plots[plot]["looks"] == looks, "Every plot must have its picture")
	SaveManager.set_land_look(plot, (board.land_of(plot) + 1) % MergeBoard.Land.WATER)
	_assert(board._land._plots[plot]["looks"] != looks, "A new look must show on the land")
	scene.queue_free()
	await get_tree().process_frame
	SaveManager.end_visit()


## Every mini-game a forest can ask for: the forest is gone the moment the target is reached, and a popup
## asks whether to go home or keep playing.
func _test_forest_goal_popup() -> void:
	var items := SaveManager.get_merge_items()
	var grand := SaveManager.get_grand().duplicate(true)
	var music := SaveManager.is_music_enabled()
	var selected := SceneManager.selected_mode
	var intros := [SaveManager.is_frenzy_intro_hidden(), SaveManager.is_slash_intro_hidden()]
	SaveManager.set_frenzy_intro_hidden(true)  # The popup waits while another one is open.
	SaveManager.set_slash_intro_hidden(true)
	SaveManager.set_music_enabled(false)
	var forest := Vector2i(40, 40)
	for mode: int in Economy.FOREST_CHALLENGE_MODES:
		for go_home in [false, true]:
			SaveManager.set_merge_items({forest: MergeBoard.FOREST})
			SceneManager.selected_mode = mode as GameMode.Mode
			SceneManager.forest_challenge = {"cell": forest, "target": 1 if mode <= GameMode.Mode.SLASH else 0, "mode": mode}
			var scene: Control = (load(MergeBoard.challenge_scene(mode)) as PackedScene).instantiate()
			scene.set_meta("instant", true)
			add_child(scene)
			if mode <= GameMode.Mode.SLASH:
				(scene.get("_arena" if mode == GameMode.Mode.SLASH else "_board") as Node).emit_signal("score_changed", 5, 5, 5)
			var modal: ForestGoalModal = null
			for i in range(20):
				await get_tree().process_frame
				for child in scene.get_children():
					if child is ForestGoalModal:
						modal = child
				if modal != null and modal.is_open():
					break
			_assert(not SaveManager.get_merge_items().has(forest) and SceneManager.forest_challenge.is_empty() and bool(SceneManager.forest_result.get("won", false)), "Mode %d must clear the forest as soon as the target is reached" % mode)
			_assert(modal != null and modal.is_open() and get_tree().paused, "Mode %d must stop and ask how to go on" % mode)
			if modal == null:
				scene.free()
				continue
			var runs := SaveManager.get_games_played()
			_assert(modal._go_home.is_valid() and modal._pay_out.is_valid(), "Mode %d must know the way home" % mode)
			var left := [0]
			modal._go_home = func() -> void: left[0] += 1  # The tests stay here.
			modal._home_button.pressed.emit()
			_assert(modal.is_open() and left[0] == 0, "A tap meant for the game must not choose in mode %d" % mode)
			modal._open_for = 1.0
			if go_home:
				modal._home_button.pressed.emit()
				modal._home_button.pressed.emit()
				_assert(left[0] == 1 and SaveManager.get_games_played() == runs + 1, "Going home from mode %d must end and count the run once" % mode)
				_assert(not AudioManager.skip_game_over, "The next loss must be heard again")
			else:
				modal._keep_button.pressed.emit()
				_assert(not get_tree().paused and left[0] == 0 and SaveManager.get_games_played() == runs, "Keep playing must go on with mode %d" % mode)
				await get_tree().process_frame
				await get_tree().process_frame
				_assert(not is_instance_valid(modal) and not get_tree().paused, "Mode %d must ask only once" % mode)
				var cleared := SaveManager.get_forests_cleared()
				modal = null
				var line: Variant = scene.call("_resolve_challenge", 0)
				if mode in [GameMode.Mode.NORMAL, GameMode.Mode.FRENZY]:
					line = scene.get("_challenge_line")
				_assert(not String(line).is_empty() and SaveManager.get_forests_cleared() == cleared and bool(SceneManager.forest_result.get("won", false)), "The end of mode %d must still say it's won, and pay it only once" % mode)
			scene.queue_free()
			await get_tree().process_frame
			_assert(not get_tree().paused, "Leaving mode %d must not leave the next screen paused" % mode)
			SceneManager.forest_result = {}

	# The run ends while the popup waits for the finger: the summary says it, no popup comes after it.
	SaveManager.set_merge_items({forest: MergeBoard.FOREST})
	var challenge := {"cell": forest, "target": 5, "mode": GameMode.Mode.NORMAL}
	var host := Control.new()
	add_child(host)
	var late := ForestGoalModal.reached(host, challenge, 5, Callable(), Callable())
	_assert(not ForestGoalModal.finish(challenge, 7).is_empty(), "The summary must have its line")
	await get_tree().process_frame
	await get_tree().process_frame
	_assert(not is_instance_valid(late) and not get_tree().paused, "No popup may open after the end")
	host.queue_free()

	# Missing the target still leaves the forest.
	SaveManager.set_merge_items({forest: MergeBoard.FOREST})
	ForestGoalModal.finish({"cell": forest, "target": 5, "mode": GameMode.Mode.NORMAL}, 4)
	_assert(SaveManager.get_merge_items().has(forest) and not bool(SceneManager.forest_result.get("won", true)), "Missing the target must leave the forest")
	SceneManager.forest_result = {}
	SceneManager.selected_mode = selected
	SaveManager.set_frenzy_intro_hidden(intros[0])
	SaveManager.set_slash_intro_hidden(intros[1])
	SaveManager.set_merge_items({}, true)
	SaveManager.set_merge_items(items, true, null, null, grand)
	SaveManager.set_music_enabled(music)
