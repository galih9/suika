extends Node

## Persists high scores, audio preference, the fruit collection (fruits ever discovered),
## seen power-up tips, a few lifetime stats, the cash wallet and the Merge Mode island in
## user://save_data.cfg.

signal fruit_discovered(level: int)
signal skin_unlocked(skin_id: String)
## The player switched the music on or off.
signal music_enabled_changed(enabled: bool)
signal sfx_enabled_changed(enabled: bool)
signal cash_changed(cash: int)
signal rubies_changed(rubies: int)
signal xp_changed
signal merge_items_changed
signal merge_land_changed
## A land plot got another look (a potion was poured on it).
signal land_looks_changed
## Day turned into night on the island, or night into day.
signal sky_changed
## Another weather over the island (see MergeWeather.Kind).
signal weather_changed
signal progress_reset
## Daily missions changed (progress, claims, or a new day's set). See DailyMissions.
signal missions_changed
## The Merge stash changed (items bought or won, waiting to be placed on the island).
signal stash_changed
## The cardboard box changed (items put away from the island).
signal box_changed

const SAVE_PATH := "user://save_data.cfg"
## The game used to be called "Fruity-zer" and before that "Buah Merge". On desktop Godot keeps
## user data in a folder named after the project, so old saves live next to the new folder.
## The newest one found is copied over once.
const LEGACY_APP_DIR_NAMES: Array[String] = ["Fruity-zer", "Buah Merge"]
const SECTION_STATS := "stats"
const KEY_HIGH_SCORE := "high_score"
const KEY_FRENZY_HIGH_SCORE := "frenzy_high_score"
const KEY_SLASH_HIGH_SCORE := "slash_high_score"
const KEY_SKEWER_HIGH_SCORE := "skewer_high_score"
const KEY_JUMBLE_HIGH_SCORE := "jumble_high_score"
const KEY_BASKET_HIGH_SCORE := "basket_high_score"
const KEY_CAKE_HIGH_SCORE := "cake_high_score"
const KEY_CAFE_HIGH_SCORE := "cafe_high_score"
const KEY_BOAT_HIGH_SCORE := "boat_high_score"
## The mini-games of the grand buildings: each has <name>_high_score and <name>_tutorial_seen.
const FESTIVAL_KEYS := {GameMode.Mode.DANCE: "dance", GameMode.Mode.DJ: "dj", GameMode.Mode.BAND: "band", GameMode.Mode.GUARD: "guard", GameMode.Mode.WHACK: "whack", GameMode.Mode.SIP: "sip", GameMode.Mode.IGLOO: "igloo", GameMode.Mode.SKI: "ski", GameMode.Mode.ICE_HOLES: "ice_holes", GameMode.Mode.HOOK: "hook", GameMode.Mode.COCO: "coco", GameMode.Mode.SHOOTER: "shooter", GameMode.Mode.PYRAMID: "pyramid", GameMode.Mode.CARAVAN: "caravan", GameMode.Mode.DIG: "dig", GameMode.Mode.GHOST: "ghost", GameMode.Mode.MAZE: "maze", GameMode.Mode.POUR: "pour", GameMode.Mode.POTIONS: "potions"}
const KEY_TOTAL_MERGES := "total_merges"
const KEY_GAMES_PLAYED := "games_played"
const SECTION_AUDIO := "audio"
const KEY_SFX_ENABLED := "sfx_enabled"
const KEY_MUSIC_ENABLED := "music_enabled"
const SECTION_SETTINGS := "settings"
const KEY_LANGUAGE := "language"
const KEY_SKIN := "skin"
const KEY_HIDE_FRENZY_INTRO := "hide_frenzy_intro"
const KEY_HIDE_SLASH_INTRO := "hide_slash_intro"
const KEY_SKEWER_TUTORIAL_SEEN := "skewer_tutorial_seen"
const KEY_SKEWER_GIMMICKS_SEEN := "skewer_gimmicks_seen"
const KEY_JUMBLE_TUTORIAL_SEEN := "jumble_tutorial_seen"
const KEY_BASKET_TUTORIAL_SEEN := "basket_tutorial_seen"
const KEY_CAKE_TUTORIAL_SEEN := "cake_tutorial_seen"
const KEY_CAFE_TUTORIAL_SEEN := "cafe_tutorial_seen"
const KEY_BOAT_TUTORIAL_SEEN := "boat_tutorial_seen"
const SECTION_COLLECTION := "collection"
const KEY_DISCOVERED := "discovered_mask"
const KEY_SEEN_POWERUPS := "seen_powerups_mask"
const KEY_UNLOCKED_SKINS := "unlocked_skins"
const SECTION_WALLET := "wallet"
const KEY_CASH := "cash"
const KEY_RUBIES := "rubies"
const SECTION_MERGE := "merge"
## Today's daily missions: {"day": "YYYY-MM-DD", "list": [{...}, ...]} (see DailyMissions).
const SECTION_MISSIONS := "missions"
const KEY_MISSIONS := "daily"
## Flat [x, y, level, x, y, level, ...] list of the boxes on the Merge Mode island.
const KEY_MERGE_ITEMS := "items"
const KEY_BUSH_LOOKS := "bush_looks"
const KEY_TIP_JARS := "tip_jars"
const KEY_MINES := "mines"
const KEY_PIERS := "piers"
const KEY_GRAND := "grand"
const KEY_MERGE_STARTED := "started"
## Flat [x, y, x, y, ...] list of the 8x8 land plots the player owns (plot (0, 0) is free).
const KEY_MERGE_PLOTS := "plots"
## Flat [x, y, look, ...] list of the plots that aren't spring (see MergeBoard.Land).
const KEY_LAND_LOOKS := "land_looks"
const KEY_NIGHT := "night"
const KEY_WEATHER := "weather"
## How many forests the player has cleared (prices and challenge targets grow with it).
const KEY_FORESTS_CLEARED := "forests_cleared"
## Forests that went to a potion: they don't make the next one dearer, so they are counted apart.
const KEY_FORESTS_BURNT := "forests_burnt"
## Whether the Merge Mode intro tutorial was finished or skipped.
const KEY_MERGE_TUTORIAL := "tutorial_done"
## Ids of the island goals that are done (see IslandGoals).
const KEY_GOALS := "goals"
## The most cash a minute the island has brought in so far (see Economy.reward_scale).
const KEY_BEST_INCOME := "best_income"
## The player's XP, the last level whose reward was paid, and by the first item of their line: the buildings
## the player has had, and the items that stay open from before there were levels (see Levels).
const KEY_XP := "xp"
const KEY_LEVEL_SEEN := "level_seen"
const KEY_BUILT := "built"
const KEY_KEPT_OPEN := "kept_open"
const KEY_CERTIFICATES := "certificates"
## Every building that has ever stood on the island, by item id (see BuildingBook).
const KEY_BOOK := "book"
## Mini-games that have moved to a building of their own (see GameShops): those this save has been checked for, and
## those that stay open without that building, because the player had them before.
const KEY_MOVED_GAMES := "moved_games"
const KEY_KEPT_GAMES := "kept_games"
const KEY_MERGE_STASH := "stash"
const KEY_STASHED_GRAND := "stashed_grand"
const KEY_MERGE_BOX := "storage_box"
const KEY_BOXED_GRAND := "boxed_grand"
## What CloudSave needs to know to tell which of two saves is ahead. It belongs to this phone and is never
## sent. It lives in the save itself, so if the save is ever lost, this is lost with it and an empty island
## can't pass for the newest one.
const SECTION_CLOUD := "cloud"
const KEY_PLAYED_SECONDS := "played_seconds"
## The time the island still has to be paid for (see AwayClock), and when this phone last saved. They stay in
## the phone's own section: a save that comes from another phone never brings time to be paid for along.
const KEY_SEEN_AT := "seen_at"
const KEY_AWAY_PLAYED := "away_played"
const KEY_AWAY_OFFLINE := "away_offline"
const KEY_AWAY_MINING := "away_mining"
## Copies of the saves that another one took the place of, newest last.
const REPLACED_DIR := "user://replaced_saves"
const REPLACED_KEPT := 5

var _config := ConfigFile.new()
## The player's own progress while they visit the showcase island, or null (see start_visit).
var _home: ConfigFile = null
var _last_save_ok := true
var _high_score: int = 0
var _frenzy_high_score: int = 0
var _slash_high_score: int = 0
var _skewer_high_score: int = 0
var _jumble_high_score: int = 0
var _basket_high_score: int = 0
var _cake_high_score: int = 0
var _cafe_high_score: int = 0
var _boat_high_score: int = 0
var _festival_high_scores := {}  # Mode -> best score
var _sfx_enabled: bool = true
var _music_enabled: bool = true
var _discovered_mask: int = 1
var _seen_powerups_mask: int = 0
var _total_merges: int = 0
var _games_played: int = 0
var _language: String = ""
var _skin_id: String = SkinCatalog.DEFAULT_SKIN_ID
var _unlocked_skins: Array[String] = [SkinCatalog.DEFAULT_SKIN_ID]
var _hide_frenzy_intro: bool = false
var _hide_slash_intro: bool = false
var _skewer_tutorial_seen: bool = false
var _skewer_gimmicks_seen: int = 0  # Bit per SkewerPuzzle gimmick whose card was shown.
var _jumble_tutorial_seen: bool = false
var _basket_tutorial_seen: bool = false
var _cake_tutorial_seen: bool = false
var _cafe_tutorial_seen: bool = false
var _boat_tutorial_seen: bool = false
var _festival_tutorials := {}  # Mode -> true once its how-to card was seen
var _cash: int = 0
var _rubies: int = 0
var _merge_items := {}  # Vector2i -> level
var _bush_looks := {}  # Vector2i -> which variation the bush there is (see MergeBoard.BUSH_LOOKS)
var _tip_jars := {}  # Vector2i -> coins waiting in the Tip Jar there
var _mines := {}  # Vector2i -> what the ruby mine there has dug up (see MergeBoard.work_mines)
var _grand := {}  # Vector2i anchor -> {"phase", "work", "hired"} of each grand building (see MergeGrand)
var _piers := {}  # Vector2i -> 1 for each water tile with a Pier on it (items can stand on them)
var _merge_started: bool = false
var _merge_plots: Array[Vector2i] = [Vector2i.ZERO]
var _land_looks := {}  # Vector2i plot -> look; plots still in spring are left out
var _night := false  # The sky over the island.
var _weather: int = MergeWeather.Kind.CLEAR
var _forests_cleared: int = 0
var _forests_burnt: int = 0
var _merge_tutorial_done: bool = false
var _goals: Variant = null  # Ids of the goals that are done, or null before the island has had any.
var _missions := {}
var _stash: Array[int] = []
## How far the grand buildings in the stash are, furthest first: {"id", "phase", "work"}. Those without an
## entry haven't been started.
var _stashed_grand: Array[Dictionary] = []
## Items the player put away from the island, oldest first, and how far the grand buildings among them are.
var _box: Array[int] = []
var _boxed_grand: Array[Dictionary] = []
## Seconds the island wasn't on screen and hasn't been paid for yet: in mini-games, and with the game away.
var _away_played := 0.0
var _best_income := 0.0
var _xp := 0
var _level_seen := 1
var _built: Array[int] = []
var _kept_open: Array[int] = []
var _certificates: Array[int] = []  # The grand buildings whose certificate the player has (see Certificates).
var _book := {}  # Item id -> true for every building the player has ever built (see BuildingBook).
var _moved_games: Array[int] = []
var _kept_games: Array[int] = []
var _away_offline := 0.0
var _away_mining := 0.0  # All of the time away, without the limit: ruby mines go on until they are full.
## Seconds until what customers paid is written down, or -1 if nothing waits (see _save_soon).
var _save_in := -1.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_load()
	_load_away_time(int(Time.get_unix_time_from_system()))


func _process(delta: float) -> void:
	if _save_in >= 0.0:
		_save_in -= delta
		if _save_in < 0.0:
			_save()


func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_WM_GO_BACK_REQUEST, NOTIFICATION_EXIT_TREE]:
		save_waiting()


func _load() -> void:
	var err := _config.load(SAVE_PATH)
	if err != OK:
		err = _try_load_legacy_save()
	_read_config(err == OK)


## Takes everything over from _config, or starts a new game without one.
func _read_config(found: bool) -> void:
	if found:
		_high_score = int(_config.get_value(SECTION_STATS, KEY_HIGH_SCORE, 0))
		_frenzy_high_score = int(_config.get_value(SECTION_STATS, KEY_FRENZY_HIGH_SCORE, 0))
		_slash_high_score = int(_config.get_value(SECTION_STATS, KEY_SLASH_HIGH_SCORE, 0))
		_skewer_high_score = int(_config.get_value(SECTION_STATS, KEY_SKEWER_HIGH_SCORE, 0))
		_jumble_high_score = int(_config.get_value(SECTION_STATS, KEY_JUMBLE_HIGH_SCORE, 0))
		_basket_high_score = int(_config.get_value(SECTION_STATS, KEY_BASKET_HIGH_SCORE, 0))
		_cake_high_score = int(_config.get_value(SECTION_STATS, KEY_CAKE_HIGH_SCORE, 0))
		_cafe_high_score = int(_config.get_value(SECTION_STATS, KEY_CAFE_HIGH_SCORE, 0))
		_boat_high_score = int(_config.get_value(SECTION_STATS, KEY_BOAT_HIGH_SCORE, 0))
		for mode in FESTIVAL_KEYS:
			_festival_high_scores[mode] = int(_config.get_value(SECTION_STATS, FESTIVAL_KEYS[mode] + "_high_score", 0))
			_festival_tutorials[mode] = bool(_config.get_value(SECTION_SETTINGS, FESTIVAL_KEYS[mode] + "_tutorial_seen", false))
		_total_merges = int(_config.get_value(SECTION_STATS, KEY_TOTAL_MERGES, 0))
		_games_played = int(_config.get_value(SECTION_STATS, KEY_GAMES_PLAYED, 0))
		_sfx_enabled = bool(_config.get_value(SECTION_AUDIO, KEY_SFX_ENABLED, true))
		# Players who had muted the game before the music switch existed keep a silent game.
		_music_enabled = bool(_config.get_value(SECTION_AUDIO, KEY_MUSIC_ENABLED, _sfx_enabled))
		_discovered_mask = int(_config.get_value(SECTION_COLLECTION, KEY_DISCOVERED, 1))
		_seen_powerups_mask = int(_config.get_value(SECTION_COLLECTION, KEY_SEEN_POWERUPS, 0))
		_language = String(_config.get_value(SECTION_SETTINGS, KEY_LANGUAGE, ""))
		_skin_id = String(_config.get_value(SECTION_SETTINGS, KEY_SKIN, SkinCatalog.DEFAULT_SKIN_ID))
		_hide_frenzy_intro = bool(_config.get_value(SECTION_SETTINGS, KEY_HIDE_FRENZY_INTRO, false))
		_hide_slash_intro = bool(_config.get_value(SECTION_SETTINGS, KEY_HIDE_SLASH_INTRO, false))
		_skewer_tutorial_seen = bool(_config.get_value(SECTION_SETTINGS, KEY_SKEWER_TUTORIAL_SEEN, false))
		_skewer_gimmicks_seen = int(_config.get_value(SECTION_SETTINGS, KEY_SKEWER_GIMMICKS_SEEN, 0))
		_jumble_tutorial_seen = bool(_config.get_value(SECTION_SETTINGS, KEY_JUMBLE_TUTORIAL_SEEN, false))
		_basket_tutorial_seen = bool(_config.get_value(SECTION_SETTINGS, KEY_BASKET_TUTORIAL_SEEN, false))
		_cake_tutorial_seen = bool(_config.get_value(SECTION_SETTINGS, KEY_CAKE_TUTORIAL_SEEN, false))
		_cafe_tutorial_seen = bool(_config.get_value(SECTION_SETTINGS, KEY_CAFE_TUTORIAL_SEEN, false))
		_boat_tutorial_seen = bool(_config.get_value(SECTION_SETTINGS, KEY_BOAT_TUTORIAL_SEEN, false))
		_load_unlocked_skins(_config.get_value(SECTION_COLLECTION, KEY_UNLOCKED_SKINS, PackedStringArray([SkinCatalog.DEFAULT_SKIN_ID])))
		_cash = maxi(int(_config.get_value(SECTION_WALLET, KEY_CASH, 0)), 0)
		_rubies = maxi(int(_config.get_value(SECTION_WALLET, KEY_RUBIES, 0)), 0)
		_merge_started = bool(_config.get_value(SECTION_MERGE, KEY_MERGE_STARTED, false))
		_merge_items = _unpack_merge_items(_config.get_value(SECTION_MERGE, KEY_MERGE_ITEMS, PackedInt32Array()))
		_bush_looks = _unpack_merge_items(_config.get_value(SECTION_MERGE, KEY_BUSH_LOOKS, PackedInt32Array()))
		_tip_jars = _unpack_merge_items(_config.get_value(SECTION_MERGE, KEY_TIP_JARS, PackedInt32Array()))
		_mines = _unpack_merge_items(_config.get_value(SECTION_MERGE, KEY_MINES, PackedInt32Array()))
		_piers = _unpack_merge_items(_config.get_value(SECTION_MERGE, KEY_PIERS, PackedInt32Array()))
		_grand = _unpack_grand(_config.get_value(SECTION_MERGE, KEY_GRAND, PackedInt32Array()))
		_load_merge_plots(_config.get_value(SECTION_MERGE, KEY_MERGE_PLOTS, PackedInt32Array()))
		_land_looks = _unpack_merge_items(_config.get_value(SECTION_MERGE, KEY_LAND_LOOKS, PackedInt32Array()))
		_night = bool(_config.get_value(SECTION_MERGE, KEY_NIGHT, false))
		_weather = clampi(int(_config.get_value(SECTION_MERGE, KEY_WEATHER, 0)), 0, MergeWeather.Kind.size() - 1)
		_forests_cleared = int(_config.get_value(SECTION_MERGE, KEY_FORESTS_CLEARED, 0))
		_forests_burnt = int(_config.get_value(SECTION_MERGE, KEY_FORESTS_BURNT, 0))
		_merge_tutorial_done = bool(_config.get_value(SECTION_MERGE, KEY_MERGE_TUTORIAL, false))
		_goals = Array(_config.get_value(SECTION_MERGE, KEY_GOALS)) if _config.has_section_key(SECTION_MERGE, KEY_GOALS) else null
		_best_income = maxf(float(_config.get_value(SECTION_MERGE, KEY_BEST_INCOME, 0.0)), 0.0)
		_stash.clear()
		var stash: Variant = _config.get_value(SECTION_MERGE, KEY_MERGE_STASH, [])
		if stash is Array:
			for id in stash:
				_stash.append(int(id))
		_stashed_grand = _unpack_kept_grand(_config.get_value(SECTION_MERGE, KEY_STASHED_GRAND, PackedInt32Array()))
		_box.clear()
		var box: Variant = _config.get_value(SECTION_MERGE, KEY_MERGE_BOX, [])
		if box is Array:
			for id in box:
				_box.append(int(id))
		_boxed_grand = _unpack_kept_grand(_config.get_value(SECTION_MERGE, KEY_BOXED_GRAND, PackedInt32Array()))
		_load_levels()
		_load_moved_games()
		var missions: Variant = _config.get_value(SECTION_MISSIONS, KEY_MISSIONS, {})
		_missions = missions if missions is Dictionary else {}
		if not QuickPlayModal.is_unlocked(GameMode.Mode.FRENZY):  # Missions from when it was open to all.
			for m: Dictionary in _missions.get("list", []) + ([_missions["ruby"]] if _missions.has("ruby") else []):
				if int(m.get("mode", -1)) == GameMode.Mode.FRENZY:
					m["mode"] = GameMode.Mode.NORMAL
	else:
		_high_score = 0
		_frenzy_high_score = 0
		_slash_high_score = 0
		_skewer_high_score = 0
		_jumble_high_score = 0
		_basket_high_score = 0
		_cake_high_score = 0
		_cafe_high_score = 0
		_boat_high_score = 0
		_festival_high_scores = {}
		_festival_tutorials = {}
		_total_merges = 0
		_games_played = 0
		_sfx_enabled = true
		_music_enabled = true
		_discovered_mask = 1
		_seen_powerups_mask = 0
		_skin_id = SkinCatalog.DEFAULT_SKIN_ID
		_unlocked_skins = [SkinCatalog.DEFAULT_SKIN_ID]
		_hide_frenzy_intro = false
		_hide_slash_intro = false
		_skewer_tutorial_seen = false
		_skewer_gimmicks_seen = 0
		_jumble_tutorial_seen = false
		_basket_tutorial_seen = false
		_cake_tutorial_seen = false
		_cafe_tutorial_seen = false
		_boat_tutorial_seen = false
		_cash = 0
		_rubies = 0
		_merge_items = {}
		_bush_looks = {}
		_tip_jars = {}
		_mines = {}
		_piers = {}
		_grand = {}
		_merge_started = false
		_merge_plots = [Vector2i.ZERO]
		_land_looks = {}
		_night = false
		_weather = MergeWeather.Kind.CLEAR
		_forests_cleared = 0
		_forests_burnt = 0
		_merge_tutorial_done = false
		_goals = null
		_best_income = 0.0
		_forget_levels()
		_moved_games = _all_moved_games()
		_kept_games.clear()
		_missions = {}
		_stash.clear()
		_stashed_grand.clear()
		_box.clear()
		_boxed_grand.clear()
	# The first fruit (Blueberry) is always known.
	_discovered_mask |= 1


func _load_unlocked_skins(raw_value: Variant) -> void:
	_unlocked_skins = [SkinCatalog.DEFAULT_SKIN_ID]
	if raw_value is PackedStringArray or raw_value is Array:
		for item in raw_value:
			var sid := String(item)
			if not sid.is_empty() and not _unlocked_skins.has(sid):
				_unlocked_skins.append(sid)


## A big island's customers pay several times a second, and each time everything would be written down. So the small things that go on by themselves (what customers pay, tips, wages) are written
## together every SAVE_GAP seconds, or along with the next real save, or when the game is left.
const SAVE_GAP := 3.0


func _save_soon() -> void:
	if _save_in < 0.0:
		_save_in = SAVE_GAP


## Writes down what _save_soon put off, if there is anything.
func save_waiting() -> void:
	if _save_in >= 0.0:
		_save()


func _save() -> void:
	_save_in = -1.0
	if _home != null:
		_save_phone_settings()  # Nothing else of a visit is kept.
		return
	_config.set_value(SECTION_STATS, KEY_HIGH_SCORE, _high_score)
	_config.set_value(SECTION_STATS, KEY_FRENZY_HIGH_SCORE, _frenzy_high_score)
	_config.set_value(SECTION_STATS, KEY_SLASH_HIGH_SCORE, _slash_high_score)
	_config.set_value(SECTION_STATS, KEY_SKEWER_HIGH_SCORE, _skewer_high_score)
	_config.set_value(SECTION_STATS, KEY_JUMBLE_HIGH_SCORE, _jumble_high_score)
	_config.set_value(SECTION_STATS, KEY_BASKET_HIGH_SCORE, _basket_high_score)
	_config.set_value(SECTION_STATS, KEY_CAKE_HIGH_SCORE, _cake_high_score)
	_config.set_value(SECTION_STATS, KEY_CAFE_HIGH_SCORE, _cafe_high_score)
	_config.set_value(SECTION_STATS, KEY_BOAT_HIGH_SCORE, _boat_high_score)
	for mode in FESTIVAL_KEYS:
		_config.set_value(SECTION_STATS, FESTIVAL_KEYS[mode] + "_high_score", int(_festival_high_scores.get(mode, 0)))
		_config.set_value(SECTION_SETTINGS, FESTIVAL_KEYS[mode] + "_tutorial_seen", bool(_festival_tutorials.get(mode, false)))
	_config.set_value(SECTION_STATS, KEY_TOTAL_MERGES, _total_merges)
	_config.set_value(SECTION_STATS, KEY_GAMES_PLAYED, _games_played)
	_config.set_value(SECTION_AUDIO, KEY_SFX_ENABLED, _sfx_enabled)
	_config.set_value(SECTION_AUDIO, KEY_MUSIC_ENABLED, _music_enabled)
	_config.set_value(SECTION_COLLECTION, KEY_DISCOVERED, _discovered_mask)
	_config.set_value(SECTION_COLLECTION, KEY_SEEN_POWERUPS, _seen_powerups_mask)
	_config.set_value(SECTION_COLLECTION, KEY_UNLOCKED_SKINS, PackedStringArray(_unlocked_skins))
	_config.set_value(SECTION_SETTINGS, KEY_LANGUAGE, _language)
	_config.set_value(SECTION_SETTINGS, KEY_SKIN, _skin_id)
	_config.set_value(SECTION_SETTINGS, KEY_HIDE_FRENZY_INTRO, _hide_frenzy_intro)
	_config.set_value(SECTION_SETTINGS, KEY_HIDE_SLASH_INTRO, _hide_slash_intro)
	_config.set_value(SECTION_SETTINGS, KEY_SKEWER_TUTORIAL_SEEN, _skewer_tutorial_seen)
	_config.set_value(SECTION_SETTINGS, KEY_SKEWER_GIMMICKS_SEEN, _skewer_gimmicks_seen)
	_config.set_value(SECTION_SETTINGS, KEY_JUMBLE_TUTORIAL_SEEN, _jumble_tutorial_seen)
	_config.set_value(SECTION_SETTINGS, KEY_BASKET_TUTORIAL_SEEN, _basket_tutorial_seen)
	_config.set_value(SECTION_SETTINGS, KEY_CAKE_TUTORIAL_SEEN, _cake_tutorial_seen)
	_config.set_value(SECTION_SETTINGS, KEY_CAFE_TUTORIAL_SEEN, _cafe_tutorial_seen)
	_config.set_value(SECTION_SETTINGS, KEY_BOAT_TUTORIAL_SEEN, _boat_tutorial_seen)
	_config.set_value(SECTION_WALLET, KEY_CASH, _cash)
	_config.set_value(SECTION_WALLET, KEY_RUBIES, _rubies)
	_config.set_value(SECTION_MERGE, KEY_MERGE_STARTED, _merge_started)
	_config.set_value(SECTION_MERGE, KEY_MERGE_ITEMS, _pack_merge_items(_merge_items))
	_config.set_value(SECTION_MERGE, KEY_BUSH_LOOKS, _pack_merge_items(_bush_looks))
	_config.set_value(SECTION_MERGE, KEY_TIP_JARS, _pack_merge_items(_tip_jars))
	_config.set_value(SECTION_MERGE, KEY_MINES, _pack_merge_items(_mines))
	_config.set_value(SECTION_MERGE, KEY_PIERS, _pack_merge_items(_piers))
	_config.set_value(SECTION_MERGE, KEY_GRAND, _pack_grand(_grand))
	_config.set_value(SECTION_MERGE, KEY_MERGE_PLOTS, _pack_merge_plots(_merge_plots))
	_config.set_value(SECTION_MERGE, KEY_LAND_LOOKS, _pack_merge_items(_land_looks))
	_config.set_value(SECTION_MERGE, KEY_NIGHT, _night)
	_config.set_value(SECTION_MERGE, KEY_WEATHER, _weather)
	_config.set_value(SECTION_MERGE, KEY_FORESTS_CLEARED, _forests_cleared)
	_config.set_value(SECTION_MERGE, KEY_FORESTS_BURNT, _forests_burnt)
	_config.set_value(SECTION_MERGE, KEY_MERGE_TUTORIAL, _merge_tutorial_done)
	_config.set_value(SECTION_MERGE, KEY_BEST_INCOME, _best_income)
	_config.set_value(SECTION_MERGE, KEY_XP, _xp)
	_config.set_value(SECTION_MERGE, KEY_LEVEL_SEEN, _level_seen)
	_config.set_value(SECTION_MERGE, KEY_BUILT, PackedInt32Array(_built))
	_config.set_value(SECTION_MERGE, KEY_KEPT_OPEN, PackedInt32Array(_kept_open))
	_config.set_value(SECTION_MERGE, KEY_MOVED_GAMES, PackedInt32Array(_moved_games))
	_config.set_value(SECTION_MERGE, KEY_KEPT_GAMES, PackedInt32Array(_kept_games))
	_config.set_value(SECTION_MERGE, KEY_CERTIFICATES, PackedInt32Array(_certificates))
	_config.set_value(SECTION_MERGE, KEY_BOOK, PackedInt32Array(_book.keys()))
	if _goals != null:
		_config.set_value(SECTION_MERGE, KEY_GOALS, PackedStringArray(_goals))
	elif _config.has_section_key(SECTION_MERGE, KEY_GOALS):
		_config.erase_section_key(SECTION_MERGE, KEY_GOALS)
	# (Copies: a visit empties these arrays while _home still holds what was saved.)
	_config.set_value(SECTION_MERGE, KEY_MERGE_STASH, _stash.duplicate())
	_config.set_value(SECTION_MERGE, KEY_STASHED_GRAND, _pack_kept_grand(_stashed_grand))
	_config.set_value(SECTION_MERGE, KEY_MERGE_BOX, _box.duplicate())
	_config.set_value(SECTION_MERGE, KEY_BOXED_GRAND, _pack_kept_grand(_boxed_grand))
	_config.set_value(SECTION_MISSIONS, KEY_MISSIONS, _missions)
	_config.set_value(SECTION_CLOUD, KEY_SEEN_AT, int(Time.get_unix_time_from_system()))
	_config.set_value(SECTION_CLOUD, KEY_AWAY_PLAYED, _away_played)
	_config.set_value(SECTION_CLOUD, KEY_AWAY_OFFLINE, _away_offline)
	_config.set_value(SECTION_CLOUD, KEY_AWAY_MINING, _away_mining)
	_last_save_ok = _config.save(SAVE_PATH) == OK


## Loads a save from an old-name user folder (desktop only) and copies it over.
func _try_load_legacy_save() -> Error:
	var base := OS.get_user_data_dir().get_base_dir()
	for dir_name in LEGACY_APP_DIR_NAMES:
		var legacy_path := base.path_join(dir_name).path_join("save_data.cfg")
		if not FileAccess.file_exists(legacy_path):
			continue
		var err := _config.load(legacy_path)
		if err == OK:
			_config.save(SAVE_PATH)
			return OK
	return ERR_FILE_NOT_FOUND


# --- Reset ----------------------------------------------------------------------------------

## Wipes all progress (scores, stats, cash, the island, skins, collection, tutorial and intro
## flags) and starts the game over. Only the language, sound and music preferences are kept.

func reset_progress() -> void:
	var keep_language := _language
	var keep_sfx := _sfx_enabled
	var keep_music := _music_enabled
	var old_config := _config
	_config = ConfigFile.new()
	_copy_section(old_config, _config, SECTION_CLOUD)
	_high_score = 0
	_frenzy_high_score = 0
	_slash_high_score = 0
	_skewer_high_score = 0
	_jumble_high_score = 0
	_basket_high_score = 0
	_cake_high_score = 0
	_cafe_high_score = 0
	_boat_high_score = 0
	_festival_high_scores = {}
	_festival_tutorials = {}
	_total_merges = 0
	_games_played = 0
	_discovered_mask = 1
	_seen_powerups_mask = 0
	_skin_id = SkinCatalog.DEFAULT_SKIN_ID
	_unlocked_skins = [SkinCatalog.DEFAULT_SKIN_ID]
	_hide_frenzy_intro = false
	_hide_slash_intro = false
	_skewer_tutorial_seen = false
	_skewer_gimmicks_seen = 0
	_jumble_tutorial_seen = false
	_basket_tutorial_seen = false
	_cake_tutorial_seen = false
	_cafe_tutorial_seen = false
	_boat_tutorial_seen = false
	_cash = 0
	_rubies = 0
	_merge_items = {}
	_bush_looks = {}
	_tip_jars = {}
	_mines = {}
	_piers = {}
	_grand = {}
	_merge_started = false
	_merge_plots = [Vector2i.ZERO]
	_land_looks = {}
	_night = false
	_weather = MergeWeather.Kind.CLEAR
	_forests_cleared = 0
	_forests_burnt = 0
	_merge_tutorial_done = false
	_goals = null
	_best_income = 0.0
	_forget_levels()
	_moved_games = _all_moved_games()
	_kept_games.clear()
	_missions = {}
	_stash.clear()
	_stashed_grand.clear()
	_box.clear()
	_boxed_grand.clear()
	_language = keep_language
	_sfx_enabled = keep_sfx
	_music_enabled = keep_music
	_forget_away_time()
	_save()
	cash_changed.emit(_cash)
	rubies_changed.emit(_rubies)
	xp_changed.emit()
	merge_land_changed.emit()
	merge_items_changed.emit()
	missions_changed.emit()
	stash_changed.emit()
	box_changed.emit()
	progress_reset.emit()


# --- Visiting the showcase island -----------------------------------------------------------
## The showcase (see ShowcaseIsland) is a game of its own that lasts until the player goes back or closes the
## game. Until then the player's own progress stays in the save as it was, and nothing of the visit is written
## down or sent anywhere: cash, records and missions of the visit end with it. Only sound, music and language
## are changed for good. Call these between scenes, never under a running island.

func is_visiting() -> bool:
	return _home != null


## Returns false if the player is there already, or if their own progress can't be written down first.
func start_visit() -> bool:
	if _home != null:
		return false
	_save()
	if not _last_save_ok:
		return false
	_home = _config
	_config = ConfigFile.new()
	# Records, skins, known fruits and the how-to cards that were seen come along.
	for section in [SECTION_STATS, SECTION_AUDIO, SECTION_SETTINGS, SECTION_COLLECTION]:
		_copy_section(_home, _config, section)
	_config.set_value(SECTION_WALLET, KEY_CASH, ShowcaseIsland.CASH)
	_config.set_value(SECTION_WALLET, KEY_RUBIES, ShowcaseIsland.RUBIES)
	_config.set_value(SECTION_MERGE, KEY_MERGE_STARTED, true)
	_config.set_value(SECTION_MERGE, KEY_MERGE_TUTORIAL, true)
	_config.set_value(SECTION_MERGE, KEY_MERGE_ITEMS, _pack_merge_items(ShowcaseIsland.items()))
	_config.set_value(SECTION_MERGE, KEY_PIERS, _pack_merge_items(ShowcaseIsland.piers()))
	_config.set_value(SECTION_MERGE, KEY_GRAND, _pack_grand(ShowcaseIsland.grand()))
	_config.set_value(SECTION_MERGE, KEY_MERGE_PLOTS, _pack_merge_plots(ShowcaseIsland.plots()))
	_config.set_value(SECTION_MERGE, KEY_LAND_LOOKS, _pack_merge_items(ShowcaseIsland.looks()))
	# Everything has been reached: no level, goal or certificate is left to pay for.
	_config.set_value(SECTION_MERGE, KEY_XP, Levels.xp_for(Levels.MOST))
	_config.set_value(SECTION_MERGE, KEY_LEVEL_SEEN, Levels.MOST)
	_config.set_value(SECTION_MERGE, KEY_BUILT, PackedInt32Array(Levels.BUILDINGS))
	_config.set_value(SECTION_MERGE, KEY_CERTIFICATES, PackedInt32Array(Certificates.buildings()))
	_config.set_value(SECTION_MERGE, KEY_BOOK, PackedInt32Array(BuildingBook.all()))
	_config.set_value(SECTION_MERGE, KEY_GOALS, PackedStringArray(IslandGoals.GOALS.map(func(g: Dictionary) -> String: return g["id"])))
	_read_config(true)
	_forget_away_time()
	_tell_all_changed()
	return true


## Back to the player's own progress, as they left it. The time they were gone counts as time away.
func end_visit() -> void:
	if _home == null:
		return
	_config = _home
	_home = null
	_read_config(true)
	_load_away_time(int(Time.get_unix_time_from_system()))
	_save()
	_tell_all_changed()


## Sound, music and language belong to the phone, so they're kept from a visit.
func _save_phone_settings() -> void:
	var changed := false
	for at in [[SECTION_AUDIO, KEY_SFX_ENABLED, _sfx_enabled], [SECTION_AUDIO, KEY_MUSIC_ENABLED, _music_enabled], [SECTION_SETTINGS, KEY_LANGUAGE, _language]]:
		if _home.get_value(at[0], at[1], null) != at[2]:
			_home.set_value(at[0], at[1], at[2])
			changed = true
	if changed:
		_home.save(SAVE_PATH)


# --- Moving the save between phones ---------------------------------------------------------
## See CloudSave. Sound, music and language belong to the phone: they aren't sent, and stay as they are when
## a save comes in.

## The progress as text, ready to be sent.
func export_save() -> String:
	_save()
	return _portable(_config).encode_to_text()


## Changes whenever the progress does.
func progress_hash() -> String:
	_save()
	return hash_of(_config)


static func hash_of(config: ConfigFile) -> String:
	var parts := PackedStringArray()
	var portable := _portable(config)
	for section in portable.get_sections():
		for key in portable.get_section_keys(section):
			# (Goals change on their own the first time. When one is reached, the cash it pays tells. The best
			# income follows from the island. An older island gets its level on its own, and what gives XP
			# changes something else too, and so does what gets into the book. Mines fill up on their own, and emptying one changes the rubies.)
			if not key in [KEY_PLAYED_SECONDS, KEY_GOALS, KEY_BEST_INCOME, KEY_XP, KEY_LEVEL_SEEN, KEY_BUILT, KEY_KEPT_OPEN, KEY_MINES, KEY_BOOK]:
				parts.append("%s/%s=%s" % [section, key, var_to_str(portable.get_value(section, key))])
	parts.sort()
	return "\n".join(parts).sha256_text()


static func _portable(config: ConfigFile) -> ConfigFile:
	var out := ConfigFile.new()
	for section in config.get_sections():
		if section == SECTION_CLOUD or section == SECTION_AUDIO:
			continue
		_copy_section(config, out, section)
	if out.has_section_key(SECTION_SETTINGS, KEY_LANGUAGE):
		out.erase_section_key(SECTION_SETTINGS, KEY_LANGUAGE)
	return out


static func _copy_section(from: ConfigFile, to: ConfigFile, section: String) -> void:
	if from.has_section(section):
		for key in from.get_section_keys(section):
			to.set_value(section, key, from.get_value(section, key))


## Reads what export_save wrote. Null if it isn't a whole save.
static func parse_save(text: String) -> ConfigFile:
	# A save only holds plain values, so anything that would load or build an object isn't ours.
	if text.is_empty() or text.contains("Object(") or text.contains("Resource("):
		return null
	var config := ConfigFile.new()
	if config.parse(text) != OK:
		return null
	for section in [SECTION_STATS, SECTION_WALLET, SECTION_MERGE]:
		if not config.has_section(section):
			return null
	return config


## The progress in this game right now, in the form parse_save gives.
func current_save() -> ConfigFile:
	_save()
	return _portable(_config)


## False for a save in which nothing has been done yet beyond the tutorial.
static func has_progress(config: ConfigFile) -> bool:
	return bool(config.get_value(SECTION_MERGE, KEY_MERGE_TUTORIAL, false)) \
		or int(config.get_value(SECTION_STATS, KEY_GAMES_PLAYED, 0)) > 0 \
		or int(config.get_value(SECTION_WALLET, KEY_RUBIES, 0)) > 0 \
		or int(config.get_value(SECTION_MERGE, KEY_FORESTS_CLEARED, 0)) > 1 \
		or Array(config.get_value(SECTION_MERGE, KEY_MERGE_PLOTS, PackedInt32Array())).size() > 2


## What the player needs to tell two saves apart.
static func summary_of(config: ConfigFile) -> Dictionary:
	return {
		"cash": int(config.get_value(SECTION_WALLET, KEY_CASH, 0)),
		"rubies": int(config.get_value(SECTION_WALLET, KEY_RUBIES, 0)),
		"lands": maxi(Array(config.get_value(SECTION_MERGE, KEY_MERGE_PLOTS, PackedInt32Array())).size() / 2, 1),
		"items": Array(config.get_value(SECTION_MERGE, KEY_MERGE_ITEMS, PackedInt32Array())).size() / 3,
		"best": int(config.get_value(SECTION_STATS, KEY_HIGH_SCORE, 0)),
	}


## Puts another save in the place of this one. The one that was here is kept in REPLACED_DIR, and nothing
## changes if that copy or the new save can't be written.
func import_save(config: ConfigFile) -> bool:
	_save()
	if not _keep_replaced_save():
		return false
	var incoming := _portable(config)
	_copy_section(_config, incoming, SECTION_AUDIO)
	_copy_section(_config, incoming, SECTION_CLOUD)
	# Another island: the time still to be paid for belonged to the one that was here.
	incoming.set_value(SECTION_CLOUD, KEY_AWAY_PLAYED, 0.0)
	incoming.set_value(SECTION_CLOUD, KEY_AWAY_OFFLINE, 0.0)
	incoming.set_value(SECTION_CLOUD, KEY_AWAY_MINING, 0.0)
	incoming.set_value(SECTION_SETTINGS, KEY_LANGUAGE, _language)
	if incoming.save(SAVE_PATH) != OK:
		_config.save(SAVE_PATH)
		return false
	_config = ConfigFile.new()
	_load()
	_forget_away_time()
	_tell_all_changed()
	return true


## Another save took the place of the one that was here.
func _tell_all_changed() -> void:
	cash_changed.emit(_cash)
	rubies_changed.emit(_rubies)
	xp_changed.emit()
	merge_land_changed.emit()
	merge_items_changed.emit()
	land_looks_changed.emit()
	sky_changed.emit()
	weather_changed.emit()
	missions_changed.emit()
	stash_changed.emit()
	box_changed.emit()


func _keep_replaced_save() -> bool:
	DirAccess.make_dir_recursive_absolute(REPLACED_DIR)
	var now := Time.get_unix_time_from_system()
	var stamp := "%d_%06d" % [int(now), int(fmod(now, 1.0) * 1e6)]
	if _config.save("%s/%s.cfg" % [REPLACED_DIR, stamp]) != OK:
		return false
	var files := Array(DirAccess.get_files_at(REPLACED_DIR))
	files.sort()
	while files.size() > REPLACED_KEPT:
		DirAccess.remove_absolute(REPLACED_DIR.path_join(files.pop_front()))
	return true


func get_cloud_value(key: String, default: Variant) -> Variant:
	return _config.get_value(SECTION_CLOUD, key, default)


## Returns false if it couldn't be written.
func set_cloud_values(values: Dictionary) -> bool:
	for key in values:
		_config.set_value(SECTION_CLOUD, key, values[key])
	_save()
	return _last_save_ok


func get_played_seconds() -> int:
	return int(_config.get_value(SECTION_STATS, KEY_PLAYED_SECONDS, 0))


## Written along with the next save.
func add_played_seconds(seconds: int) -> void:
	_config.set_value(SECTION_STATS, KEY_PLAYED_SECONDS, get_played_seconds() + maxi(seconds, 0))


# --- Time away from the island --------------------------------------------------------------
## See AwayClock, which counts it, and MergeAway, which pays for it.

## At launch: the game was closed since the last save. A save from before this was counted has no time in it,
## and a clock that was set back gives none.
func _load_away_time(now: int) -> void:
	_away_played = maxf(float(_config.get_value(SECTION_CLOUD, KEY_AWAY_PLAYED, 0.0)), 0.0)
	_away_offline = maxf(float(_config.get_value(SECTION_CLOUD, KEY_AWAY_OFFLINE, 0.0)), 0.0)
	_away_mining = maxf(float(_config.get_value(SECTION_CLOUD, KEY_AWAY_MINING, 0.0)), 0.0)
	var seen_at := int(_config.get_value(SECTION_CLOUD, KEY_SEEN_AT, 0))
	if seen_at > 0:
		add_away_time(0.0, float(now - seen_at))


## Written along with the next save.
func add_away_time(played: float, offline: float) -> void:
	if not _merge_started:
		return
	_away_played += maxf(played, 0.0)
	_away_offline = minf(_away_offline + maxf(offline, 0.0), Economy.AWAY_LIMIT)
	_away_mining += maxf(played, 0.0) + maxf(offline, 0.0)


func get_away_played() -> float:
	return _away_played


func get_away_offline() -> float:
	return _away_offline


func get_away_mining() -> float:
	return _away_mining


## The game may be closed any moment now: writes down when that was.
func note_seen() -> void:
	_save()


func _forget_away_time() -> void:
	_away_played = 0.0
	_away_offline = 0.0
	_away_mining = 0.0


## Track gross earnings and wages separately, then settle the net amount.
func settle_away(earned: int, wages: int = 0) -> void:
	var cash := earned - wages
	advance_achievement(Achievements.PASSIVE_INCOME, earned, false)
	advance_achievement(Achievements.RICH, wages, false)
	_forget_away_time()
	_cash = maxi(_cash + cash, 0)
	_save()
	if cash != 0:
		cash_changed.emit(_cash)


# --- Settings -------------------------------------------------------------------------------

## Saved language code from Loc.LANGUAGES, or "" if the player never picked one.
func get_language() -> String:
	return _language


func set_language(code: String) -> void:
	if _language == code:
		return
	_language = code
	_save()


func get_skin_id() -> String:
	return _skin_id


func set_skin_id(skin_id: String) -> void:
	if _skin_id == skin_id:
		return
	_skin_id = skin_id
	_save()


func is_frenzy_intro_hidden() -> bool:
	return _hide_frenzy_intro


func set_frenzy_intro_hidden(hidden: bool) -> void:
	if _hide_frenzy_intro == hidden:
		return
	_hide_frenzy_intro = hidden
	_save()


func is_slash_intro_hidden() -> bool:
	return _hide_slash_intro


func set_slash_intro_hidden(hidden: bool) -> void:
	if _hide_slash_intro == hidden:
		return
	_hide_slash_intro = hidden
	_save()


## Whether the Juice Jumble how-to card has been shown once (it then only opens from its button).
func is_basket_tutorial_seen() -> bool:
	return _basket_tutorial_seen


func set_basket_tutorial_seen(seen: bool) -> void:
	if _basket_tutorial_seen == seen:
		return
	_basket_tutorial_seen = seen
	_save()


func is_cake_tutorial_seen() -> bool:
	return _cake_tutorial_seen


func set_cake_tutorial_seen(seen: bool) -> void:
	if _cake_tutorial_seen == seen:
		return
	_cake_tutorial_seen = seen
	_save()


func is_cafe_tutorial_seen() -> bool:
	return _cafe_tutorial_seen


func set_cafe_tutorial_seen(seen: bool) -> void:
	if _cafe_tutorial_seen == seen:
		return
	_cafe_tutorial_seen = seen
	_save()


func is_boat_tutorial_seen() -> bool:
	return _boat_tutorial_seen


func set_boat_tutorial_seen(seen: bool) -> void:
	if _boat_tutorial_seen == seen:
		return
	_boat_tutorial_seen = seen
	_save()


func is_festival_tutorial_seen(mode: int) -> bool:
	return bool(_festival_tutorials.get(mode, false))


func set_festival_tutorial_seen(mode: int, seen: bool) -> void:
	if is_festival_tutorial_seen(mode) == seen:
		return
	_festival_tutorials[mode] = seen
	_save()


func is_jumble_tutorial_seen() -> bool:
	return _jumble_tutorial_seen


func set_jumble_tutorial_seen(seen: bool) -> void:
	if _jumble_tutorial_seen == seen:
		return
	_jumble_tutorial_seen = seen
	_save()


## Whether the Skewer Sizzle how-to card has been shown once (it then only opens from its button).
func is_skewer_tutorial_seen() -> bool:
	return _skewer_tutorial_seen


func set_skewer_tutorial_seen(seen: bool) -> void:
	if _skewer_tutorial_seen == seen:
		return
	_skewer_tutorial_seen = seen
	_save()


## Whether Skewer Sizzle has shown the card for gimmick `kind` (SkewerPuzzle.GIMMICKS index).
func is_skewer_gimmick_seen(kind: int) -> bool:
	return (_skewer_gimmicks_seen >> kind) & 1 == 1


func mark_skewer_gimmick_seen(kind: int) -> void:
	if is_skewer_gimmick_seen(kind):
		return
	_skewer_gimmicks_seen |= 1 << kind
	_save()


## Tests: read or restore which gimmick cards were shown.
func get_skewer_gimmicks_seen() -> int:
	return _skewer_gimmicks_seen


func set_skewer_gimmicks_seen(mask: int) -> void:
	_skewer_gimmicks_seen = mask
	_save()


func is_skin_unlocked(skin_id: String) -> bool:
	return _unlocked_skins.has(skin_id)


func unlock_skin(skin_id: String) -> bool:
	if skin_id.is_empty() or _unlocked_skins.has(skin_id):
		return false
	_unlocked_skins.append(skin_id)
	_save()
	skin_unlocked.emit(skin_id)
	return true


func get_unlocked_skins() -> PackedStringArray:
	return PackedStringArray(_unlocked_skins)


func set_unlocked_skins(skin_ids: PackedStringArray) -> void:
	_load_unlocked_skins(skin_ids)
	_save()


# --- High scores ----------------------------------------------------------------------------

func get_high_score(mode: GameMode.Mode = GameMode.Mode.NORMAL) -> int:
	match mode:
		GameMode.Mode.FRENZY:
			return _frenzy_high_score
		GameMode.Mode.SLASH:
			return _slash_high_score
		GameMode.Mode.SKEWER:
			return _skewer_high_score
		GameMode.Mode.JUMBLE:
			return _jumble_high_score
		GameMode.Mode.BASKET:
			return _basket_high_score
		GameMode.Mode.CAKE:
			return _cake_high_score
		GameMode.Mode.CAFE:
			return _cafe_high_score
		GameMode.Mode.BOAT:
			return _boat_high_score
		GameMode.Mode.DANCE, GameMode.Mode.DJ, GameMode.Mode.BAND, GameMode.Mode.GUARD, GameMode.Mode.WHACK, GameMode.Mode.SIP, GameMode.Mode.IGLOO, GameMode.Mode.SKI, GameMode.Mode.ICE_HOLES, GameMode.Mode.HOOK, GameMode.Mode.COCO, GameMode.Mode.SHOOTER, GameMode.Mode.PYRAMID, GameMode.Mode.CARAVAN, GameMode.Mode.DIG, GameMode.Mode.GHOST, GameMode.Mode.MAZE, GameMode.Mode.POUR, GameMode.Mode.POTIONS:
			return int(_festival_high_scores.get(mode, 0))
		_:
			return _high_score


func get_best_high_score() -> int:
	return maxi(_high_score, _frenzy_high_score)


func try_update_high_score(score: int, mode: GameMode.Mode = GameMode.Mode.NORMAL) -> bool:
	match mode:
		GameMode.Mode.FRENZY:
			if score > _frenzy_high_score:
				_frenzy_high_score = score
				_save()
				return true
			return false
		GameMode.Mode.SLASH:
			if score > _slash_high_score:
				_slash_high_score = score
				_save()
				return true
			return false
		GameMode.Mode.SKEWER:
			if score > _skewer_high_score:
				_skewer_high_score = score
				_save()
				return true
			return false
		GameMode.Mode.JUMBLE:
			if score > _jumble_high_score:
				_jumble_high_score = score
				_save()
				return true
			return false
		GameMode.Mode.BASKET:
			if score > _basket_high_score:
				_basket_high_score = score
				_save()
				return true
			return false
		GameMode.Mode.CAKE:
			if score > _cake_high_score:
				_cake_high_score = score
				_save()
				return true
			return false
		GameMode.Mode.CAFE:
			if score > _cafe_high_score:
				_cafe_high_score = score
				_save()
				return true
			return false
		GameMode.Mode.BOAT:
			if score > _boat_high_score:
				_boat_high_score = score
				_save()
				return true
			return false
		GameMode.Mode.DANCE, GameMode.Mode.DJ, GameMode.Mode.BAND, GameMode.Mode.GUARD, GameMode.Mode.WHACK, GameMode.Mode.SIP, GameMode.Mode.IGLOO, GameMode.Mode.SKI, GameMode.Mode.ICE_HOLES, GameMode.Mode.HOOK, GameMode.Mode.COCO, GameMode.Mode.SHOOTER, GameMode.Mode.PYRAMID, GameMode.Mode.CARAVAN, GameMode.Mode.DIG, GameMode.Mode.GHOST, GameMode.Mode.MAZE, GameMode.Mode.POUR, GameMode.Mode.POTIONS:
			if score > get_high_score(mode):
				_festival_high_scores[mode] = score
				_save()
				return true
			return false
		_:
			if score > _high_score:
				_high_score = score
				_save()
				PlayGamesManager.sync_achievements()
				return true
			return false


# --- Audio ----------------------------------------------------------------------------------

func is_sfx_enabled() -> bool:
	return _sfx_enabled


func set_sfx_enabled(enabled: bool) -> void:
	if _sfx_enabled == enabled:
		return
	_sfx_enabled = enabled
	_save()
	sfx_enabled_changed.emit(enabled)


func is_music_enabled() -> bool:
	return _music_enabled


## The music has its own switch: the sound effects can stay on without it, and the other way round.
func set_music_enabled(enabled: bool) -> void:
	if _music_enabled == enabled:
		return
	_music_enabled = enabled
	_save()
	music_enabled_changed.emit(enabled)


# --- Fruit collection -----------------------------------------------------------------------

func is_discovered(level: int) -> bool:
	if level < 0 or level > 62:
		return false
	return (_discovered_mask & (1 << level)) != 0


## Marks a fruit as discovered. Returns true only the very first time (ever) it happens.
func discover(level: int) -> bool:
	if level < 0 or level > 62 or is_discovered(level):
		return false
	_discovered_mask |= (1 << level)
	_save()
	fruit_discovered.emit(level)
	return true


func get_discovered_count(total: int = 15) -> int:
	var count := 0
	for i in range(total):
		if is_discovered(i):
			count += 1
	return count


## Lowest-tier fruit that has never been made, or -1 when the collection is complete.
func get_next_undiscovered(total: int = 15) -> int:
	for i in range(total):
		if not is_discovered(i):
			return i
	return -1


# --- Power-up tips --------------------------------------------------------------------------

func has_seen_power_up(prop: int) -> bool:
	return (_seen_powerups_mask & (1 << prop)) != 0


func mark_power_up_seen(prop: int) -> void:
	if has_seen_power_up(prop):
		return
	_seen_powerups_mask |= (1 << prop)
	_save()


# --- Lifetime stats -------------------------------------------------------------------------

## Stored directly in stats so save transfers, resets and visits use the same lifetime totals.
func achievement_total(id: String) -> int:
	return maxi(0, int(_config.get_value(SECTION_STATS, "ach_" + id, 0)))


## Call before the action's save, or persist separately for events without a wallet change.
func advance_achievement(id: String, amount: int = 1, persist: bool = true) -> void:
	if is_visiting() or amount <= 0:
		return
	_config.set_value(SECTION_STATS, "ach_" + id, achievement_total(id) + amount)
	if persist:
		_save()
	PlayGamesManager.sync_achievements()


func published_scores() -> PackedStringArray:
	return _config.get_value(SECTION_STATS, "published_scores", PackedStringArray())


## Signing in replays saved scores. Keep only the first five distinct board/score pairs.
func record_publication(mode: int, score: int) -> void:
	var scores := published_scores()
	var key := "%d/%d" % [mode, score]
	if is_visiting() or score <= 0 or scores.size() >= Achievements.PUBLICATION_TARGET or scores.has(key):
		return
	scores.append(key)
	_config.set_value(SECTION_STATS, "published_scores", scores)
	_save()
	PlayGamesManager.sync_achievements()


func get_total_merges() -> int:
	return _total_merges


func get_games_played() -> int:
	return _games_played


## Called once at the end of every run.
func record_run(merges: int) -> void:
	_total_merges += maxi(merges, 0)
	_games_played += 1
	_save()


# --- Cash wallet ----------------------------------------------------------------------------
## Cash is earned at the end of every mini-game run and spent in the Store on Merge Mode boxes.

func get_cash() -> int:
	return _cash


## With `soon` it's written a little later (see _save_soon), for what the island earns by itself.
func add_cash(amount: int, soon: bool = false) -> void:
	if amount <= 0:
		return
	_cash += amount
	if soon:
		_save_soon()
	else:
		_save()
	cash_changed.emit(_cash)


## Takes amount from the wallet. Returns false (and changes nothing) if there isn't enough.
func spend_cash(amount: int, soon: bool = false) -> bool:
	if amount < 0 or amount > _cash:
		return false
	_cash -= amount
	advance_achievement(Achievements.RICH, amount, false)
	if soon:
		_save_soon()
	else:
		_save()
	cash_changed.emit(_cash)
	return true


## Rubies are the rare currency: from the daily ruby mission and from rubies collected on the island,
## spent in the Store's Ruby Shop.
func get_rubies() -> int:
	return _rubies


func add_rubies(amount: int) -> void:
	if amount <= 0:
		return
	_rubies += amount
	_save()
	rubies_changed.emit(_rubies)


## Takes rubies from the wallet. Returns false (and changes nothing) if there aren't enough.
func spend_rubies(amount: int) -> bool:
	if amount < 0 or amount > _rubies:
		return false
	_rubies -= amount
	_save()
	rubies_changed.emit(_rubies)
	return true


# --- Merge Mode island ----------------------------------------------------------------------

## True once the island has been set up for the first time (so an empty island stays empty).
func is_merge_started() -> bool:
	return _merge_started


## Copy of the island's boxes: Vector2i cell -> level.
func get_merge_items() -> Dictionary:
	return _merge_items.duplicate()


## Saved variation of each bush: Vector2i cell -> look. A bush without one hasn't been saved by the
## board yet (see MergeBoard.default_bush_look).
func get_bush_looks() -> Dictionary:
	return _bush_looks.duplicate()


## Coins waiting in each Tip Jar: Vector2i cell -> coins.
func get_tip_jars() -> Dictionary:
	return _tip_jars.duplicate()


func set_tip_jar(cell: Vector2i, coins: int) -> void:
	if coins > 0:
		_tip_jars[cell] = coins
		_save_soon()
	else:
		_tip_jars.erase(cell)
		_save()


## What each ruby mine has dug up: Vector2i anchor -> ore (see MergeBoard.work_mines).
func get_mines() -> Dictionary:
	return _mines.duplicate()


## It changes every second, so it's only written for a whole ruby (`write`), or along with the next save.
func set_mine(anchor: Vector2i, ore: int, write: bool) -> void:
	_mines[anchor] = ore
	if write:
		_save_soon()


## How far each grand building is: Vector2i anchor -> {"phase", "work", "hired"} (see MergeGrand). One
## without an entry has only just been put down.
func get_grand() -> Dictionary:
	return _grand.duplicate(true)


## With `write` off it's only written along with the next save.
func set_grand_state(anchor: Vector2i, state: Dictionary, write: bool = true) -> void:
	_grand[anchor] = state.duplicate()
	if write:
		_save()


## `bush_looks`, `tip_jars`, `grand` and `mines` replace the saved ones; without them, those of bushes, jars,
## grand buildings and mines that stay put are kept.
func set_merge_items(items: Dictionary, notify: bool = true, bush_looks: Variant = null, tip_jars: Variant = null, grand: Variant = null, mines: Variant = null) -> void:
	if bush_looks is Dictionary:
		_bush_looks = (bush_looks as Dictionary).duplicate()
	else:
		for cell in _bush_looks.keys():
			if items.get(cell, -1) != _merge_items.get(cell, -1):
				_bush_looks.erase(cell)
	if tip_jars is Dictionary:
		_tip_jars = (tip_jars as Dictionary).duplicate()
	else:
		for cell in _tip_jars.keys():
			if items.get(cell, -1) != _merge_items.get(cell, -1):
				_tip_jars.erase(cell)
	if grand is Dictionary:
		_grand = (grand as Dictionary).duplicate(true)
	else:
		for cell in _grand.keys():
			if items.get(cell, -1) != _merge_items.get(cell, -1):
				_grand.erase(cell)
	if mines is Dictionary:
		_mines = (mines as Dictionary).duplicate()
	else:
		for cell in _mines.keys():
			if items.get(cell, -1) != _merge_items.get(cell, -1):
				_mines.erase(cell)
	_merge_items = items.duplicate()
	for id: int in _merge_items.values():
		if not _book.has(id) and BuildingBook.is_building(id):
			_book[id] = true
	_merge_started = true
	_save()
	if notify:
		merge_items_changed.emit()


## Water tiles with a Pier on them: Vector2i cell -> 1. They're kept apart from the items because an
## item can stand on a pier.
func get_piers() -> Dictionary:
	return _piers.duplicate()


func set_piers(piers: Dictionary, notify: bool = true) -> void:
	_piers = piers.duplicate()
	_save()
	if notify:
		merge_items_changed.emit()


## Forgets the island entirely, so the next visit starts again with the free starter boxes.
func clear_merge_island() -> void:
	_merge_items = {}
	_bush_looks = {}
	_tip_jars = {}
	_mines = {}
	_piers = {}
	_grand = {}
	_merge_started = false
	_merge_plots = [Vector2i.ZERO]
	_land_looks = {}
	_night = false
	_weather = MergeWeather.Kind.CLEAR
	_forests_cleared = 0
	_forests_burnt = 0
	_save()
	merge_land_changed.emit()
	merge_items_changed.emit()
	sky_changed.emit()
	weather_changed.emit()


## Five numbers for each grand building: its anchor, phase, work done and cats hired.
static func _unpack_grand(raw_value: Variant) -> Dictionary:
	var out := {}
	if not (raw_value is PackedInt32Array or raw_value is Array):
		return out
	var flat: Array = Array(raw_value)
	for i in range(0, flat.size() - 4, 5):
		out[Vector2i(int(flat[i]), int(flat[i + 1]))] = {"phase": maxi(int(flat[i + 2]), 0), "work": maxf(float(flat[i + 3]), 0.0), "hired": clampi(int(flat[i + 4]), 0, Economy.MOST_WORKERS)}
	return out


static func _pack_grand(states: Dictionary) -> PackedInt32Array:
	var out := PackedInt32Array()
	for cell in states.keys():
		var st: Dictionary = states[cell]
		out.append_array(PackedInt32Array([cell.x, cell.y, int(st["phase"]), int(st["work"]), int(st["hired"])]))
	return out


static func _unpack_merge_items(raw_value: Variant) -> Dictionary:
	var out := {}
	if not (raw_value is PackedInt32Array or raw_value is Array):
		return out
	var flat: Array = Array(raw_value)
	for i in range(0, flat.size() - 2, 3):
		out[Vector2i(int(flat[i]), int(flat[i + 1]))] = int(flat[i + 2])
	return out


static func _pack_merge_items(items: Dictionary) -> PackedInt32Array:
	var out := PackedInt32Array()
	for cell in items.keys():
		var c: Vector2i = cell
		out.append(c.x)
		out.append(c.y)
		out.append(int(items[cell]))
	return out

## The 8x8 land plots the player owns (always includes the free starting plot (0, 0)).
## Items waiting in the Merge stash, oldest first (ids, see MergeBoard.ITEM_TEXTURES).
func get_stash() -> Array[int]:
	return _stash.duplicate()


func add_to_stash(item_id: int, count: int = 1) -> void:
	for i in range(count):
		_stash.append(item_id)
	_save()
	stash_changed.emit()


## Items put away in the cardboard box, oldest first.
func get_box() -> Array[int]:
	return _box.duplicate()


## Moves things from the island into the cardboard box in one go: `ids` go in, and `items` and `piers` are
## what stays on the island. `grand` says how far the grand buildings among them are (see _stashed_grand).
func move_to_box(ids: Array[int], grand: Array[Dictionary], items: Dictionary, piers: Dictionary) -> void:
	_box.append_array(ids)
	_boxed_grand.append_array(grand)
	_sort_kept_grand(_boxed_grand)
	_piers = piers.duplicate()
	set_merge_items(items)
	box_changed.emit()


## How far the grand building in the cardboard box is that was just put away from the island, where it was
## as far as `state` or a little less.
func get_boxed_grand(id: int, state: Dictionary) -> Dictionary:
	var best := {}
	for st in _boxed_grand:
		if int(st["id"]) == id and int(st["phase"]) == int(state["phase"]) and (best.is_empty() or absf(float(st["work"]) - float(state["work"])) < absf(float(best["work"]) - float(state["work"]))):
			best = st
	return best.duplicate()


## Puts the item that went into the cardboard box last back on the island (see MergeBoard.undo): `items`,
## `piers` and the rest are the island with it on. Returns false if it isn't there anymore. `kept` is how far
## a grand building was when it was put away, or {}.
func take_back_from_box(id: int, kept: Dictionary, items: Dictionary, piers: Dictionary, looks: Dictionary, tips: Dictionary, grand: Dictionary, mines: Dictionary = {}) -> bool:
	if _box.is_empty() or _box.back() != id:
		return false
	_box.pop_back()
	for i in range(_boxed_grand.size()):
		if not kept.is_empty() and _boxed_grand[i] == kept:
			_boxed_grand.remove_at(i)
			break
	_piers = piers.duplicate()
	set_merge_items(items, true, looks, tips, grand, mines)
	box_changed.emit()
	return true


## Takes one `item_id` out of the cardboard box and puts it in the stash. Returns false if there is none.
func box_to_stash(item_id: int) -> bool:
	return _hand_over(item_id, _box, _boxed_grand, _stash, _stashed_grand)


## Puts one `item_id` from the stash away in the cardboard box. Returns false if there is none.
func stash_to_box(item_id: int) -> bool:
	return _hand_over(item_id, _stash, _stashed_grand, _box, _boxed_grand)


## A grand building takes along how far it is.
func _hand_over(item_id: int, from: Array[int], from_grand: Array[Dictionary], to: Array[int], to_grand: Array[Dictionary]) -> bool:
	var i := from.find(item_id)
	if i < 0:
		return false
	from.remove_at(i)
	to.append(item_id)
	for g in range(from_grand.size()):
		if int(from_grand[g]["id"]) == item_id:
			to_grand.append(from_grand.pop_at(g))
			_sort_kept_grand(to_grand)
			break
	_save()
	stash_changed.emit()
	box_changed.emit()
	return true


## Furthest first, so that's the one that is taken first.
static func _sort_kept_grand(list: Array[Dictionary]) -> void:
	list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return float(a["phase"]) * 1e6 + float(a["work"]) > float(b["phase"]) * 1e6 + float(b["work"])
	)


static func _pack_kept_grand(list: Array[Dictionary]) -> PackedInt32Array:
	var out := PackedInt32Array()
	for st in list:
		out.append_array(PackedInt32Array([int(st["id"]), int(st["phase"]), int(st["work"])]))
	return out


static func _unpack_kept_grand(raw: Variant) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var flat := Array(raw)
	for i in range(0, flat.size() - 2, 3):
		out.append({"id": int(flat[i]), "phase": maxi(int(flat[i + 1]), 0), "work": maxf(float(flat[i + 2]), 0.0)})
	return out


## The state to put a stashed grand building back with, or {} if it hasn't been started. It's forgotten
## here, so save it along with the island.
func take_stashed_grand(item_id: int) -> Dictionary:
	for i in range(_stashed_grand.size()):
		if int(_stashed_grand[i]["id"]) == item_id:
			var st: Dictionary = _stashed_grand.pop_at(i)
			return {"phase": int(st["phase"]), "work": float(st["work"]), "hired": 0}
	return {}


## Takes one `item_id` out of the stash. Returns false if there is none.
func take_from_stash(item_id: int) -> bool:
	var i := _stash.find(item_id)
	if i < 0:
		return false
	_stash.remove_at(i)
	_save()
	stash_changed.emit()
	return true


func get_daily_missions() -> Dictionary:
	return _missions.duplicate(true)


func set_daily_missions(data: Dictionary, soon: bool = false) -> void:
	_missions = data.duplicate(true)
	if soon:
		_save_soon()
	else:
		_save()
	missions_changed.emit()


func is_merge_tutorial_done() -> bool:
	return _merge_tutorial_done


func get_best_income() -> float:
	return _best_income


## The island brings in this much cash a minute now. Only a new best counts, so putting shops away for a
## while doesn't make mini-games pay less. Whole amounts only: less isn't worth a write.
func note_income(per_minute: float) -> void:
	var income := floorf(per_minute)
	if income > _best_income:
		_best_income = income
		_save()


func _forget_levels() -> void:
	_xp = 0
	_level_seen = 1
	_built.clear()
	_kept_open.clear()
	_certificates.clear()
	_book.clear()


## Comes after the items: a save from before there were levels starts at the level its island is worth.
func _load_levels() -> void:
	_forget_levels()
	_certificates.assign(Array(_config.get_value(SECTION_MERGE, KEY_CERTIFICATES, PackedInt32Array())))
	if _config.has_section_key(SECTION_MERGE, KEY_XP):
		_xp = clampi(int(_config.get_value(SECTION_MERGE, KEY_XP)), 0, Levels.xp_for(Levels.MOST))
		_level_seen = clampi(int(_config.get_value(SECTION_MERGE, KEY_LEVEL_SEEN, 1)), 1, Levels.MOST)
		_built.assign(Array(_config.get_value(SECTION_MERGE, KEY_BUILT, PackedInt32Array())))
		_kept_open.assign(Array(_config.get_value(SECTION_MERGE, KEY_KEPT_OPEN, PackedInt32Array())))
		_load_book()
		return
	var owned: Array = _merge_items.values() + _stash + _box
	if not _piers.is_empty():
		owned.append(MergeBoard.PIER)
	var start := Levels.start_for(owned)
	_xp = start["xp"]
	_level_seen = Levels.level_at(_xp)
	_built.assign(start["built"])
	_kept_open.assign(start["kept"])
	_load_book()


func _load_book() -> void:
	var known: Array = Array(_config.get_value(SECTION_MERGE, KEY_BOOK)) if _config.has_section_key(SECTION_MERGE, KEY_BOOK) else BuildingBook.from_owned(_merge_items.values() + _box, _built)
	for id in known:
		_book[int(id)] = true


## Whether that building has ever stood on the island.
func was_built(item_id: int) -> bool:
	return _book.has(item_id)


## Comes last: whoever played a game at its grand building, or had that finished, keeps the game when it moves.
func _load_moved_games() -> void:
	_moved_games.assign(Array(_config.get_value(SECTION_MERGE, KEY_MOVED_GAMES, PackedInt32Array())))
	_kept_games.assign(Array(_config.get_value(SECTION_MERGE, KEY_KEPT_GAMES, PackedInt32Array())))
	for mode in _all_moved_games():
		if _moved_games.has(mode):
			continue
		_moved_games.append(mode)
		if mode == GameMode.Mode.FRENZY:  # From the Juice Stands to the Grand Summer Tournament.
			if get_high_score(mode) > 0:
				_kept_games.append(mode)
			continue
		var old_home := GameShops.old_home(mode)
		if get_high_score(mode as GameMode.Mode) > 0 or _certificates.has(old_home) or MergeGrand.any_open(old_home):
			_kept_games.append(mode)


static func _all_moved_games() -> Array[int]:
	var out := GameShops.modes()
	out.append(GameMode.Mode.FRENZY)
	return out


## Whether a mini-game that has moved stays open for this player without its new building.
func is_game_kept(mode: int) -> bool:
	return _kept_games.has(mode)


func get_xp() -> int:
	return _xp


func add_xp(amount: int) -> void:
	_set_xp(_xp + maxi(amount, 0))


## For what is undone. A level that was paid for stays.
func take_back_xp(amount: int) -> void:
	_set_xp(maxi(_xp - maxi(amount, 0), Levels.xp_for(_level_seen)))


func _set_xp(xp: int) -> void:
	var now := mini(xp, Levels.xp_for(Levels.MOST))
	if now == _xp:
		return
	_xp = now
	_save()
	PlayGamesManager.sync_achievements()
	xp_changed.emit()


## The last level the player was told about and paid for.
func get_level_seen() -> int:
	return _level_seen


func finish_level_ups(level: int, cash: int, rubies: int) -> void:
	_level_seen = level
	_cash += cash
	_rubies += rubies
	_save()
	cash_changed.emit(_cash)
	rubies_changed.emit(_rubies)


func get_kept_open() -> Array[int]:
	return _kept_open


## Returns false if the player had that building before.
func mark_built(first_item: int) -> bool:
	if _built.has(first_item):
		return false
	_built.append(first_item)
	_save()
	return true


func get_certificates() -> Array[int]:
	return _certificates


## The certificate of a grand building, with what comes with it, all in one write.
func add_certificate(building: int, rubies: int, gift: Array) -> void:
	if _certificates.has(building):
		return
	_certificates.append(building)
	_rubies += rubies
	for id in gift:
		_stash.append(int(id))
	_save()
	PlayGamesManager.sync_achievements()
	rubies_changed.emit(_rubies)
	stash_changed.emit()


## How far the grand buildings in the stash and the cardboard box are: [{"id", "phase", ...}].
func get_put_away_grand() -> Array[Dictionary]:
	return _stashed_grand + _boxed_grand


func has_goals() -> bool:
	return _goals != null


## The island gets goals: `done` are those that are behind it already.
func start_goals(done: Array) -> void:
	_goals = done.duplicate()
	_save()


func is_goal_done(id: String) -> bool:
	return _goals != null and (_goals as Array).has(id)


## Ticks a goal off and pays for it.
func finish_goal(id: String, cash: int) -> void:
	if _goals == null or is_goal_done(id):
		return
	(_goals as Array).append(id)
	_cash += cash
	_save()
	cash_changed.emit(_cash)


func set_merge_tutorial_done(done: bool) -> void:
	_merge_tutorial_done = done
	_save()


func get_forests_cleared() -> int:
	return _forests_cleared


func set_forests_cleared(count: int) -> void:
	_forests_cleared = maxi(count, 0)
	_save()


func add_forests_burnt(count: int) -> void:
	_forests_burnt += maxi(count, 0)
	_save()


## Every forest the player got rid of, whichever way.
func get_forests_gone() -> int:
	return _forests_cleared + _forests_burnt


func get_merge_plots() -> Array[Vector2i]:
	return _merge_plots.duplicate()


func add_merge_plot(plot: Vector2i) -> bool:
	if _merge_plots.has(plot):
		return false
	_merge_plots.append(plot)
	_save()
	PlayGamesManager.sync_achievements()
	merge_land_changed.emit()
	return true


## Replaces the owned plots (plot (0, 0) is always kept). Used to restore a saved state.
func set_merge_plots(plots: Array[Vector2i]) -> void:
	_merge_plots = [Vector2i.ZERO]
	for plot in plots:
		if not _merge_plots.has(plot):
			_merge_plots.append(plot)
	_save()
	merge_land_changed.emit()


## Looks of the plots a potion was poured on: Vector2i plot -> look (see MergeBoard.Land).
func get_land_looks() -> Dictionary:
	return _land_looks.duplicate()


func set_land_look(plot: Vector2i, look: int) -> void:
	if look == MergeBoard.Land.SPRING:
		_land_looks.erase(plot)
	else:
		_land_looks[plot] = look
	_save()
	land_looks_changed.emit()


## Whether it's night on the island. It stays that way until a potion changes it back.
func is_night() -> bool:
	return _night


func set_night(on: bool) -> void:
	if on == _night:
		return
	_night = on
	advance_achievement(Achievements.WEATHER_REPORT, 1, false)
	_save()
	sky_changed.emit()


## The weather over the island (MergeWeather.Kind). It stays until something changes it.
func get_weather() -> int:
	return _weather


func set_weather(kind: int) -> void:
	if kind == _weather:
		return
	_weather = kind
	advance_achievement(Achievements.WEATHER_REPORT, 1, false)
	_save()
	weather_changed.emit()


func _load_merge_plots(raw_value: Variant) -> void:
	_merge_plots = [Vector2i.ZERO]
	if not (raw_value is PackedInt32Array or raw_value is Array):
		return
	var flat: Array = Array(raw_value)
	for i in range(0, flat.size() - 1, 2):
		var plot := Vector2i(int(flat[i]), int(flat[i + 1]))
		if not _merge_plots.has(plot):
			_merge_plots.append(plot)


static func _pack_merge_plots(plots: Array[Vector2i]) -> PackedInt32Array:
	var out := PackedInt32Array()
	for plot in plots:
		out.append(plot.x)
		out.append(plot.y)
	return out
