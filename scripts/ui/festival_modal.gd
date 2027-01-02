class_name FestivalModal
extends Control

## Opens when the player taps a finished grand building: what's on, and its mini-games to pick from. Each
## grand building has one of its own (see GAMES). Emits play_pressed(mode); the scene starts the game.

signal play_pressed(mode: int)
signal closed

## The mini-games of each grand building, and the sheets with pictures of the first ones.
const GAMES := {MergeBoard.FESTIVAL: GameMode.FESTIVAL, MergeBoard.HARVEST: GameMode.HARVEST, MergeBoard.SKI_RESORT: GameMode.RESORT, MergeBoard.SUMMER_ISLAND: GameMode.SUMMER, MergeBoard.DESERT_EMPIRE: GameMode.DESERT, MergeBoard.HAUNTED_MANOR: GameMode.MANOR, MergeBoard.ANCIENT_CASTLE: GameMode.CASTLE, MergeBoard.SUMMER_TOURNAMENT: GameMode.TOURNAMENT}
const PICTURES := {MergeBoard.FESTIVAL: preload("res://assets/festival/menu.png"), MergeBoard.HARVEST: preload("res://assets/harvest/menu.png")}
## The rows of those sheets. A game that moves to a building of its own (see GameShops) keeps its row.
const ROWS := {MergeBoard.FESTIVAL: [GameMode.Mode.DANCE, GameMode.Mode.DJ, GameMode.Mode.BAND], MergeBoard.HARVEST: [GameMode.Mode.GUARD, GameMode.Mode.WHACK, GameMode.Mode.SIP]}
## Newer games have a picture (140x56) of their own instead of a row in their building's sheet.
const OWN_PICTURES := {
	GameMode.Mode.IGLOO: preload("res://assets/ski/igloo_menu.png"),
	GameMode.Mode.SKI: preload("res://assets/ski/race_menu.png"),
	GameMode.Mode.ICE_HOLES: preload("res://assets/ski/ice_holes_menu.png"),
	GameMode.Mode.HOOK: preload("res://assets/summer/hook_menu.png"),
	GameMode.Mode.COCO: preload("res://assets/summer/coco_menu.png"),
	GameMode.Mode.SHOOTER: preload("res://assets/summer/shoot_menu.png"),
	GameMode.Mode.PYRAMID: preload("res://assets/desert/pyramid_menu.png"),
	GameMode.Mode.CARAVAN: preload("res://assets/desert/caravan_menu.png"),
	GameMode.Mode.DIG: preload("res://assets/desert/dig_menu.png"),
	GameMode.Mode.GHOST: preload("res://assets/manor/ghost_menu.png"),
	GameMode.Mode.MAZE: preload("res://assets/manor/labyrinth_menu.png"),
	GameMode.Mode.POUR: preload("res://assets/manor/pour_menu.png"),
	GameMode.Mode.POTIONS: preload("res://assets/castle/potion_menu.png"),
	GameMode.Mode.FRENZY: preload("res://assets/tournament/frenzy_menu.png"),
}
const PICTURE := Vector2(140.0, 56.0)
const CARD_ROWS := 48.0  # What a card shows of it, so all three fit on a short screen.

var _building := MergeBoard.FESTIVAL
var _show_key := "grand.show_rock"
var _dim: ColorRect
var _card: PanelContainer
var _title_label: Label
var _subtitle_label: Label
var _info_label: Label
var _names := {}  # Mode -> Label
var _bests := {}
var _buttons := {}
var _games: GridContainer
var _pictures: Array[TextureRect] = []
var _is_open := false


## A mini-game's picture, whole or only its square middle.
static func picture(mode: int, square: bool = false) -> Texture2D:
	var at := AtlasTexture.new()
	var width := PICTURE.y if square else PICTURE.x
	if OWN_PICTURES.has(mode):
		at.atlas = OWN_PICTURES[mode]
		at.region = Rect2((PICTURE.x - width) * 0.5, 0.0, width, PICTURE.y)
		return at
	for building: int in ROWS:
		var row := (ROWS[building] as Array).find(mode)
		if row >= 0:
			at.atlas = PICTURES[building]
			at.region = Rect2((PICTURE.x - width) * 0.5, PICTURE.y * row, width, PICTURE.y)
	return at


static func has_picture(mode: int) -> bool:
	return OWN_PICTURES.has(mode) or ROWS.values().any(func(modes: Array) -> bool: return modes.has(mode))


func _init(building: int = MergeBoard.FESTIVAL) -> void:
	_building = building
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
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
	_card.custom_minimum_size = Vector2(640, 0)
	_card.add_theme_stylebox_override("panel", UITheme.make_card_style(UITheme.CARD_WHITE, UITheme.CARD_SHADOW, 34, 26, 20, 9))
	center.add_child(_card)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	_card.add_child(col)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	col.add_child(header)
	_title_label = UITheme.make_label("", 36, UITheme.TEXT_DARK, true)
	_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	header.add_child(_title_label)
	var close_btn := UITheme.make_icon_button("close", UITheme.CARD_WHITE, UITheme.CARD_SHADOW, UITheme.TEXT_MUTED, 60.0, 26.0)
	close_btn.pressed.connect(close)
	header.add_child(close_btn)
	_subtitle_label = UITheme.make_label("", 22, UITheme.TEXT_MUTED, true)
	_subtitle_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(_subtitle_label)
	_games = GridContainer.new()
	_games.add_theme_constant_override("h_separation", 12)
	_games.add_theme_constant_override("v_separation", 10)
	col.add_child(_games)
	for mode: int in GAMES[_building]:
		_games.add_child(_make_game(mode))
	_info_label = UITheme.make_label("", 19, UITheme.TEXT_MUTED)
	_info_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(_info_label)
	refresh_language()
	_fit_width()
	resized.connect(_fit_width)


## The games under each other, or side by side with smaller pictures on a wide screen.
func _fit_width() -> void:
	if not is_inside_tree():
		return
	var wide := WideLayout.is_wide(get_viewport())
	_games.columns = maxi((GAMES[_building] as Array).size(), 1) if wide else 1
	for pic in _pictures:
		pic.custom_minimum_size = Vector2(PICTURE.x, CARD_ROWS) * (3.0 if wide else 4.0)
	_card.reset_size()


func _make_game(mode: int) -> Control:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", UITheme.make_chunky_style(Color("#F4FAFD"), Color("#D3E6EE"), 26, false, 14, 10))
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	panel.add_child(col)
	var pic := TextureRect.new()
	var tex := picture(mode) as AtlasTexture
	tex.region = tex.region.grow_side(SIDE_TOP, -(PICTURE.y - CARD_ROWS))
	pic.texture = tex
	pic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.custom_minimum_size = Vector2(PICTURE.x, CARD_ROWS) * 4.0
	pic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(pic)
	_pictures.append(pic)
	var row := HBoxContainer.new()
	col.add_child(row)
	var texts := VBoxContainer.new()
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texts.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	texts.add_theme_constant_override("separation", 0)
	row.add_child(texts)
	_names[mode] = UITheme.make_label("", 30, UITheme.TEXT_DARK, true)
	texts.add_child(_names[mode])
	_bests[mode] = UITheme.make_label("", 20, UITheme.TEXT_MUTED)
	texts.add_child(_bests[mode])
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(180, 72)
	btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	btn.focus_mode = Control.FOCUS_NONE
	UITheme.style_primary_button(btn, 24, 26)
	btn.pressed.connect(_on_play.bind(mode))
	row.add_child(btn)
	_buttons[mode] = btn
	return panel


func refresh_language() -> void:
	_title_label.text = Loc.t(MergeBoard.item_name_key(_building))
	_subtitle_label.text = Loc.t("festival.subtitle") if not (GAMES[_building] as Array).is_empty() else Loc.t("festival.games_at", [", ".join(GameShops.names_from(_building))])
	_subtitle_label.visible = not (GAMES[_building] as Array).is_empty() or not GameShops.names_from(_building).is_empty()
	_info_label.text = Loc.t("grand.now_playing", [Loc.t(_show_key)]) + "  ·  " + Loc.t("grand.pays", [int(MergeCustomers.pay_for(_building))]) + "\n" + Loc.t("grand.move_hint")
	for mode: int in GAMES[_building]:
		_names[mode].text = GameMode.get_minigame_name(mode)
		_bests[mode].text = Loc.t("menu.best", [UITheme.format_number(SaveManager.get_high_score(mode as GameMode.Mode))])
		UITheme.set_button_content(_buttons[mode], "play", Loc.t("menu.play"), 28, Color.WHITE, UITheme.GREEN_SHADOW.darkened(0.2), 26.0)


func get_play_button(mode: int) -> Button:
	return _buttons[mode]


func _on_play(mode: int) -> void:
	if not _is_open:
		return
	_is_open = false
	play_pressed.emit(mode)


## `show_key` names the show that's on stage right now.
func open(show_key: String) -> void:
	if _is_open:
		return
	_is_open = true
	_show_key = show_key
	refresh_language()
	visible = true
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
	_card.pivot_offset = _card.size * 0.5


func close() -> void:
	if not _is_open:
		return
	_is_open = false
	AudioManager.play_click()
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_dim, "modulate:a", 0.0, 0.14)
	tw.tween_property(_card, "modulate:a", 0.0, 0.12)
	tw.chain().tween_callback(func() -> void:
		visible = false
		closed.emit()
	)


func is_open() -> bool:
	return _is_open
