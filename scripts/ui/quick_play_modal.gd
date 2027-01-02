class_name QuickPlayModal
extends Control

## Quick Play: every mini-game in one list, opened from the play button on the island's top bar,
## so the player can jump into one without finding its stall on the island. A mini-game is open
## once the player owns the item that plays it (on the island, in the stash or in the cardboard box); a grand
## building has to be finished too. Locked
## ones stay in the list, dimmed with a padlock, naming the item to get and a button that opens
## the Store on it (games that have moved, see GameShops, stay open for whoever had them), or the level that opens it (see Levels). Emits play_pressed(mode) / unlock_pressed(item_id); the scene does the rest.

signal play_pressed(mode: int)
signal unlock_pressed(item_id: int)
signal closed

## The mini-games in list order: the mode it starts, the item that unlocks it (any tier of that
## item's line counts) and the Loading screen's hint.
const GAMES: Array[Dictionary] = [
	{"mode": GameMode.Mode.NORMAL, "item": MergeBoard.JUICE_STAND, "hint": "load.filling"},
	{"mode": GameMode.Mode.FRENZY, "item": MergeBoard.JUICE_STAND, "hint": "load.charging"},
	{"mode": GameMode.Mode.SLASH, "item": MergeBoard.DOJO, "hint": "load.sharpening"},
	{"mode": GameMode.Mode.SKEWER, "item": MergeBoard.GRILL, "hint": "load.grill"},
	{"mode": GameMode.Mode.JUMBLE, "item": MergeBoard.FRUIT_SHOP, "hint": "load.squeeze"},
	{"mode": GameMode.Mode.BASKET, "item": MergeBoard.ORCHARD, "hint": "load.basket"},
	{"mode": GameMode.Mode.CAKE, "item": MergeBoard.BAKERY, "hint": "load.cake"},
	{"mode": GameMode.Mode.CAFE, "item": MergeBoard.CAFE, "hint": "load.cafe"},
	{"mode": GameMode.Mode.BOAT, "item": MergeBoard.BOAT_SHOP, "hint": "load.boat"},
	{"mode": GameMode.Mode.DANCE, "item": MergeBoard.DANCE_STUDIO, "hint": "load.dance"},
	{"mode": GameMode.Mode.DJ, "item": MergeBoard.RECORD_SHOP, "hint": "load.dj"},
	{"mode": GameMode.Mode.BAND, "item": MergeBoard.GUITAR_SHOP, "hint": "load.band"},
	{"mode": GameMode.Mode.GUARD, "item": MergeBoard.FRUIT_FARM, "hint": "load.guard"},
	{"mode": GameMode.Mode.WHACK, "item": MergeBoard.CHEESE_SHOP, "hint": "load.whack"},
	{"mode": GameMode.Mode.SIP, "item": MergeBoard.JUICE_BAR, "hint": "load.sip"},
	{"mode": GameMode.Mode.IGLOO, "item": MergeBoard.ICE_WORKSHOP, "hint": "load.igloo"},
	{"mode": GameMode.Mode.SKI, "item": MergeBoard.SKI_SHOP, "hint": "load.ski"},
	{"mode": GameMode.Mode.ICE_HOLES, "item": MergeBoard.ICE_CABIN, "hint": "load.holes"},
	{"mode": GameMode.Mode.HOOK, "item": MergeBoard.FISHING_DOCK, "hint": "load.hook"},
	{"mode": GameMode.Mode.COCO, "item": MergeBoard.COCONUT_STAND, "hint": "load.coco"},
	{"mode": GameMode.Mode.SHOOTER, "item": MergeBoard.CARNIVAL_BOOTH, "hint": "load.shooter"},
	{"mode": GameMode.Mode.PYRAMID, "item": MergeBoard.TILE_WORKSHOP, "hint": "load.pyramid"},
	{"mode": GameMode.Mode.CARAVAN, "item": MergeBoard.CAMEL_STABLE, "hint": "load.caravan"},
	{"mode": GameMode.Mode.DIG, "item": MergeBoard.TREASURE_MUSEUM, "hint": "load.dig"},
	{"mode": GameMode.Mode.GHOST, "item": MergeBoard.LANTERN_SHOP, "hint": "load.ghost"},
	{"mode": GameMode.Mode.MAZE, "item": MergeBoard.HEDGE_MAZE, "hint": "load.maze"},
	{"mode": GameMode.Mode.POUR, "item": MergeBoard.MIDNIGHT_PUB, "hint": "load.pour"},
	{"mode": GameMode.Mode.POTIONS, "item": MergeBoard.ANCIENT_CASTLE, "hint": "load.sort"},
]

var _dim: ColorRect
var _card: PanelContainer
var _title_label: Label
var _subtitle_label: Label
var _list: GridContainer
var _scroll: TouchScroll
var _done_button: Button
var _is_open := false
## Mode -> its row's Play (or Get it) button, for tests.
var _row_buttons := {}


## True if the player owns something from `item_id`'s line, on the island, in the stash or in the cardboard box.
static func owns_line(item_id: int) -> bool:
	var line := MergeBoard.line_of(item_id)
	for id in SaveManager.get_merge_items().values():
		if MergeBoard.line_of(int(id)) == line:
			return true
	for id in SaveManager.get_stash() + SaveManager.get_box():
		if MergeBoard.line_of(int(id)) == line:
			return true
	return false


static func game_info(mode: int) -> Dictionary:
	for g in GAMES:
		if int(g["mode"]) == mode:
			return g
	return GAMES[0]


## The picture that stands for a mini-game in a list: the building it's played at.
static func game_texture(mode: int) -> Texture2D:
	return FestivalModal.picture(mode, true) if FestivalModal.has_picture(mode) else MergeBoard.item_texture(int(game_info(mode)["item"]))


static func is_unlocked(mode: int) -> bool:
	var item_id := int(game_info(mode)["item"])
	if SaveManager.is_game_kept(mode):
		return true
	if mode == GameMode.Mode.FRENZY and MergeGrand.any_open(MergeBoard.SUMMER_TOURNAMENT):
		return true  # The stadium has it too.
	if mode == GameMode.Mode.FRENZY and not Levels.is_mode_open(mode):
		return false
	return MergeGrand.any_open(item_id) if MergeBoard.is_grand(item_id) else owns_line(item_id)


static func scene_for(mode: int) -> String:
	match mode:
		GameMode.Mode.SLASH:
			return SceneManager.SLASH_SCENE
		GameMode.Mode.SKEWER:
			return SceneManager.SKEWER_SCENE
		GameMode.Mode.JUMBLE:
			return SceneManager.JUMBLE_SCENE
		GameMode.Mode.BASKET:
			return SceneManager.BASKET_SCENE
		GameMode.Mode.CAKE:
			return SceneManager.CAKE_SCENE
		GameMode.Mode.CAFE:
			return SceneManager.CAFE_SCENE
		GameMode.Mode.BOAT:
			return SceneManager.BOAT_SCENE
		GameMode.Mode.DANCE:
			return SceneManager.DANCE_SCENE
		GameMode.Mode.DJ:
			return SceneManager.DJ_SCENE
		GameMode.Mode.BAND:
			return SceneManager.BAND_SCENE
		GameMode.Mode.GUARD:
			return SceneManager.GUARD_SCENE
		GameMode.Mode.WHACK:
			return SceneManager.WHACK_SCENE
		GameMode.Mode.SIP:
			return SceneManager.SIP_SCENE
		GameMode.Mode.IGLOO:
			return SceneManager.IGLOO_SCENE
		GameMode.Mode.SKI:
			return SceneManager.SKI_SCENE
		GameMode.Mode.ICE_HOLES:
			return SceneManager.ICE_HOLES_SCENE
		GameMode.Mode.PYRAMID:
			return SceneManager.PYRAMID_SCENE
		GameMode.Mode.COCO:
			return SceneManager.COCO_SCENE
		GameMode.Mode.HOOK:
			return SceneManager.HOOK_SCENE
		GameMode.Mode.SHOOTER:
			return SceneManager.SHOOTER_SCENE
		GameMode.Mode.CARAVAN:
			return SceneManager.CARAVAN_SCENE
		GameMode.Mode.DIG:
			return SceneManager.DIG_SCENE
		GameMode.Mode.GHOST:
			return SceneManager.GHOST_SCENE
		GameMode.Mode.MAZE:
			return SceneManager.MAZE_SCENE
		GameMode.Mode.POUR:
			return SceneManager.POUR_SCENE
		GameMode.Mode.POTIONS:
			return SceneManager.POTIONS_SCENE
	return SceneManager.GAME_SCENE


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	offset_left = 0.0
	offset_top = 0.0
	offset_right = 0.0
	offset_bottom = 0.0
	_build()


func _build() -> void:
	_dim = ColorRect.new()
	_dim.color = Color(0.1, 0.16, 0.3, 0.6)
	_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dim.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
			close()
	)
	add_child(_dim)

	var center := PopupCenter.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	_card = PanelContainer.new()
	_card.custom_minimum_size = Vector2(620, 0)
	_card.add_theme_stylebox_override("panel", UITheme.make_card_style(UITheme.CARD_WHITE, UITheme.CARD_SHADOW, 34, 26, 24, 9))
	center.add_child(_card)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	_card.add_child(col)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	col.add_child(header)
	var icon := PixelIcons.make_rect("play", 40.0, UITheme.GREEN_SHADOW)
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	header.add_child(icon)
	_title_label = UITheme.make_label("", 40, UITheme.TEXT_DARK, true)
	_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(_title_label)
	var close_btn := UITheme.make_icon_button("close", UITheme.CARD_WHITE, UITheme.CARD_SHADOW, UITheme.TEXT_MUTED, 60.0, 26.0)
	close_btn.pressed.connect(close)
	header.add_child(close_btn)

	_subtitle_label = UITheme.make_label("", 20, UITheme.TEXT_MUTED)
	col.add_child(_subtitle_label)

	_list = GridContainer.new()
	_list.add_theme_constant_override("h_separation", 12)
	_list.add_theme_constant_override("v_separation", 10)
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll = TouchScroll.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.add_child(_list)
	col.add_child(_scroll)

	_done_button = Button.new()
	_done_button.custom_minimum_size = Vector2(0, 80)
	_done_button.focus_mode = Control.FOCUS_NONE
	UITheme.style_secondary_button(_done_button, 28, 30)
	_done_button.pressed.connect(close)
	col.add_child(_done_button)

	refresh_language()
	resized.connect(func() -> void:
		if _is_open:
			_fit_list()
	)


func refresh_language() -> void:
	_title_label.text = Loc.t("quick.title")
	_subtitle_label.text = Loc.t("quick.subtitle")
	_done_button.text = Loc.t("skin.done")
	_refresh()


func _refresh() -> void:
	for child in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	_row_buttons.clear()
	for g in GAMES:
		_list.add_child(_make_row(g))


## The whole list when it fits between the ad and the bottom of the screen; it scrolls when not.
## Two columns on a wide screen.
func _fit_list() -> void:
	var vp := get_viewport()
	var wide := WideLayout.is_wide(vp)
	_card.custom_minimum_size.x = 1200.0 if wide else 620.0
	_list.columns = 2 if wide else 1
	var edge := UITheme.get_safe_top(vp) + AdManager.get_banner_height_in_viewport(vp) + 16.0
	var rest := _card.get_combined_minimum_size().y - _scroll.custom_minimum_size.y
	# On a wide screen the card is in the middle of what the ad leaves, not of the whole screen.
	var room := get_viewport_rect().size.y - (edge + 16.0 if wide else 2.0 * edge) - rest
	_scroll.custom_minimum_size.y = clampf(room, 200.0, maxf(_list.get_combined_minimum_size().y, 200.0))
	_card.reset_size()


func _make_row(g: Dictionary) -> Control:
	var mode := int(g["mode"])
	var item_id := int(g["item"])
	var open := is_unlocked(mode)
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var bg := Color("#F4FAFD") if open else Color("#ECEFF2")
	panel.add_theme_stylebox_override("panel", UITheme.make_chunky_style(bg, Color("#D3E6EE"), 24, false, 16, 10))

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	panel.add_child(row)

	# The item that plays it, dimmed under a padlock while it's locked.
	var art := Control.new()
	art.custom_minimum_size = Vector2(84, 84)
	art.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(art)
	var tex := TextureRect.new()
	tex.texture = game_texture(mode)
	tex.set_anchors_preset(Control.PRESET_FULL_RECT)
	tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not open:
		tex.modulate = Color(0.45, 0.48, 0.55, 0.75)
	art.add_child(tex)
	var badge_name := "lock" if not open else ("fire" if mode == GameMode.Mode.FRENZY else "")
	if not badge_name.is_empty():
		var badge := PixelIcons.make_rect(badge_name, 32.0, UITheme.TEXT_DARK if not open else UITheme.PINK_SHADOW)
		badge.position = Vector2(52, 52) if open else Vector2(26, 26)
		art.add_child(badge)

	var text_col := VBoxContainer.new()
	text_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	text_col.add_theme_constant_override("separation", 4)
	row.add_child(text_col)
	var name_label := UITheme.make_label(GameMode.get_minigame_name(mode), 26, UITheme.TEXT_DARK if open else UITheme.TEXT_MUTED, true)
	text_col.add_child(name_label)
	var sub := ""
	if open:
		sub = Loc.t("menu.best", [UITheme.format_number(SaveManager.get_high_score(mode as GameMode.Mode))])
	elif not Levels.is_mode_open(mode):
		sub = Loc.t("level.opens_at", [Levels.level_for_mode(mode)])
	elif owns_line(item_id):
		sub = Loc.t("quick.building", [Loc.t(MergeBoard.item_name_key(item_id))])
	else:
		sub = Loc.t("quick.needs", [Loc.t(MergeBoard.item_name_key(item_id))])
	var sub_label := UITheme.make_label(sub, 20, UITheme.TEXT_MUTED, not open)
	sub_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub_label.custom_minimum_size = Vector2(240, 0)
	text_col.add_child(sub_label)

	if not open and (owns_line(item_id) or not Levels.is_mode_open(mode)):
		return panel  # Nothing to buy: the building only has to be finished, or the level reached.

	var btn := Button.new()
	btn.custom_minimum_size = Vector2(170, 76)
	btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	btn.focus_mode = Control.FOCUS_NONE
	if open:
		if mode == GameMode.Mode.FRENZY:
			UITheme.style_accent_button(btn, 24, 26)
			UITheme.set_button_content(btn, "fire", Loc.t("menu.play"), 26, Color.WHITE, UITheme.PINK_SHADOW.darkened(0.2), 26.0)
		else:
			UITheme.style_primary_button(btn, 24, 26)
			UITheme.set_button_content(btn, "play", Loc.t("menu.play"), 26, Color.WHITE, UITheme.GREEN_SHADOW.darkened(0.2), 26.0)
		btn.pressed.connect(_on_play.bind(mode))
	else:
		UITheme.style_blue_button(btn, 24, 24)
		UITheme.set_button_content(btn, "cart", Loc.t("quick.get"), 24, Color.WHITE, UITheme.BLUE_SHADOW.darkened(0.2), 24.0)
		btn.pressed.connect(_on_unlock.bind(item_id))
	row.add_child(btn)
	_row_buttons[mode] = btn
	return panel


## The row's button for a mode: Play when it's open, Get it when it's locked (none while its building
## is going up).
func get_row_button(mode: int) -> Button:
	return _row_buttons.get(mode, null)


func _on_play(mode: int) -> void:
	if not _is_open or not is_unlocked(mode):
		return
	_is_open = false
	play_pressed.emit(mode)


func _on_unlock(item_id: int) -> void:
	if not _is_open:
		return
	close()
	unlock_pressed.emit(item_id)


func open() -> void:
	if _is_open:
		return
	_is_open = true
	_refresh()
	visible = true
	_fit_list()
	_scroll.scroll_vertical = 0
	AudioManager.play_click()
	_dim.modulate.a = 0.0
	_card.pivot_offset = _card.size * 0.5
	_card.scale = Vector2(0.85, 0.85)
	_card.modulate.a = 0.0
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_dim, "modulate:a", 1.0, 0.18)
	tw.tween_property(_card, "modulate:a", 1.0, 0.14)
	tw.tween_property(_card, "scale", Vector2.ONE, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await get_tree().process_frame
	_fit_list()  # Again now that the texts have wrapped.
	_card.pivot_offset = _card.size * 0.5


func close() -> void:
	if not visible:
		return
	_is_open = false
	AudioManager.play_click()
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_dim, "modulate:a", 0.0, 0.14)
	tw.tween_property(_card, "modulate:a", 0.0, 0.12)
	tw.tween_property(_card, "scale", Vector2(0.9, 0.9), 0.12)
	tw.chain().tween_callback(func() -> void:
		visible = false
		closed.emit()
	)


func is_open() -> bool:
	return _is_open
