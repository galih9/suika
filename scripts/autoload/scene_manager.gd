extends Node

## Coordinates scene transitions through the Loading screen, with a soft fade between scenes.

const BOOT_SCENE := "res://scenes/boot/boot.tscn"
const LOADING_SCENE := "res://scenes/loading/loading.tscn"
const GAME_SCENE := "res://scenes/game/game.tscn"
const SLASH_SCENE := "res://scenes/slash/slash_game.tscn"
const MERGE_SCENE := "res://scenes/merge/merge_game.tscn"
const SKEWER_SCENE := "res://scenes/skewer/skewer_game.tscn"
const JUMBLE_SCENE := "res://scenes/jumble/jumble_game.tscn"
const BASKET_SCENE := "res://scenes/basket/basket_game.tscn"
const CAKE_SCENE := "res://scenes/cake/cake_game.tscn"
const CAFE_SCENE := "res://scenes/cafe/cafe_game.tscn"
const BOAT_SCENE := "res://scenes/boat/boat_game.tscn"
const DANCE_SCENE := "res://scenes/festival/dance_game.tscn"
const DJ_SCENE := "res://scenes/festival/dj_game.tscn"
const BAND_SCENE := "res://scenes/festival/band_game.tscn"
const GUARD_SCENE := "res://scenes/harvest/guard_game.tscn"
const WHACK_SCENE := "res://scenes/harvest/whack_game.tscn"
const SIP_SCENE := "res://scenes/harvest/sip_game.tscn"
const IGLOO_SCENE := "res://scenes/ski/igloo_game.tscn"
const SKI_SCENE := "res://scenes/ski/ski_game.tscn"
const ICE_HOLES_SCENE := "res://scenes/ski/ice_holes_game.tscn"
const PYRAMID_SCENE := "res://scenes/desert/pyramid_game.tscn"
const COCO_SCENE := "res://scenes/summer/coco_game.tscn"
const HOOK_SCENE := "res://scenes/summer/hook_game.tscn"
const SHOOTER_SCENE := "res://scenes/summer/shoot_game.tscn"
const CARAVAN_SCENE := "res://scenes/desert/caravan_game.tscn"
const DIG_SCENE := "res://scenes/desert/dig_game.tscn"
const GHOST_SCENE := "res://scenes/manor/ghost_game.tscn"
const MAZE_SCENE := "res://scenes/manor/labyrinth_game.tscn"
const POUR_SCENE := "res://scenes/manor/pour_game.tscn"
const POTIONS_SCENE := "res://scenes/castle/potion_game.tscn"
## The game revolves around Merge Mode: the island is home, and the falling-fruit and Slash
## games are mini-games opened from production items on it. "Home" always means the island.
const HOME_SCENE := MERGE_SCENE

## Android only: remembers whether the game got going, and changes the graphics driver after a crash
## while starting (see StartGuardPlugin.java).
const START_GUARD := "StartGuardPlugin"
## Seconds on the island after which the start counts as good.
const GOOD_START_SECONDS := 5

const FADE_OUT_TIME := 0.16
const FADE_IN_TIME := 0.24
const FADE_COLOR := Color("#BFEFFF")

var next_scene_path: String = HOME_SCENE
var loading_hint: String = "Loading..."
var selected_mode: GameMode.Mode = GameMode.Mode.NORMAL
## Set by Merge Mode before starting a forest challenge: {"cell": Vector2i, "target": int}.
## The Slash game reads and clears it at game over.
var forest_challenge := {}
## Outcome of the last forest challenge, for Merge Mode to announce: {"won": bool, "bonus": int}.
var forest_result := {}

## Run once by the next Loading screen, when nothing is running that holds a part of the save.
var while_loading := Callable()
## The showcase island is about to open for the first time on this visit: Merge Mode says welcome.
var visit_begins := false

var _fade_layer: CanvasLayer
var _fade_rect: ColorRect
var _fade_tween: Tween
var _is_transitioning: bool = false
var _pending_swap: Callable = Callable()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	WideLayout.apply_orientation()
	_fade_layer = CanvasLayer.new()
	_fade_layer.layer = 120
	add_child(_fade_layer)

	_fade_rect = ColorRect.new()
	_fade_rect.color = Color(FADE_COLOR.r, FADE_COLOR.g, FADE_COLOR.b, 0.0)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade_layer.add_child(_fade_rect)
	if OS.get_name() == "Android" and Engine.has_singleton(START_GUARD):
		watch_start(Engine.get_singleton(START_GUARD))


## Tells `guard` once that the game started well: when the island has been open for a while.
func watch_start(guard: Object) -> void:
	var seconds := 0
	while seconds < GOOD_START_SECONDS:
		await get_tree().create_timer(1.0).timeout
		var scene := get_tree().current_scene
		seconds = seconds + 1 if is_island(scene) else 0
	guard.startedWell()


static func is_island(scene: Node) -> bool:
	return scene != null and scene.scene_file_path == HOME_SCENE


func goto_scene_with_loading(target_path: String, hint: String = "Loading...") -> void:
	next_scene_path = target_path
	loading_hint = hint
	_transition(func() -> void: get_tree().change_scene_to_file(LOADING_SCENE))


## To the showcase island (see ShowcaseIsland), or back to the player's own.
func visit_showcase(on: bool) -> void:
	forest_challenge = {}
	forest_result = {}
	selected_mode = GameMode.Mode.MERGE
	while_loading = _begin_visit if on else _end_visit
	goto_scene_with_loading(HOME_SCENE, Loc.t("load.opening"))


func _begin_visit() -> void:
	if SaveManager.start_visit():
		MergeTutorial.resume_step = -1
		visit_begins = true


func _end_visit() -> void:
	SaveManager.end_visit()
	FruitRegistry.set_skin(SaveManager.get_skin_id(), false)
	MergeTutorial.resume_step = -1
	PlayGamesManager.sync_saved_high_scores()


func goto_scene_direct(target_path: String) -> void:
	_transition(func() -> void: get_tree().change_scene_to_file(target_path))


## Used by the Loading screen once the threaded load finished.
func change_to_packed(packed: PackedScene, fallback_path: String = "") -> void:
	_transition(func() -> void:
		if packed != null:
			get_tree().change_scene_to_packed(packed)
		elif not fallback_path.is_empty():
			get_tree().change_scene_to_file(fallback_path)
	)


func is_transitioning() -> bool:
	return _is_transitioning


func _transition(swap: Callable) -> void:
	if _is_transitioning:
		# Another transition is mid-way: run this one as soon as it finishes.
		_pending_swap = swap
		return
	_is_transitioning = true
	get_tree().paused = false
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_STOP

	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	_fade_tween = create_tween()
	_fade_tween.tween_property(_fade_rect, "color:a", 1.0, FADE_OUT_TIME)
	_fade_tween.tween_callback(swap)
	# Give the new scene a frame to build its first layout before revealing it.
	_fade_tween.tween_interval(0.05)
	_fade_tween.tween_callback(_on_swap_done)
	_fade_tween.tween_property(_fade_rect, "color:a", 0.0, FADE_IN_TIME)
	_fade_tween.tween_callback(func() -> void: _fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE)


func _on_swap_done() -> void:
	_is_transitioning = false
	if _pending_swap.is_valid():
		var next := _pending_swap
		_pending_swap = Callable()
		_transition(next)
