extends Control

## Merge Mode — the game's home screen (there is no separate Main Menu any more). The boot
## splash goes straight here, and every mini-game returns here.
## A floating isometric grass island over the cloudy pixel sky. Drag boxes around
## the grid; drop one onto a matching box to merge them into the next level. Pinch or scroll to
## zoom, drag empty space to look around. Items bought in the Building Shop and the Potion Shop with
## cash earned from the mini-games (and boxes won from daily missions) wait in the stash bar until
## tapped onto the island. Dropping something from the island on the cardboard box button puts it away;
## tapping the button shows what's inside. Expand buys more 8x8 land. Everything is saved.
## Production items open the mini-games: a Juice Stand (any tier) plays the falling-fruit game
## (normal or Frenzy) and a Dojo plays Fruit Slash. The gear button opens Settings (sound,
## language, skins, leaderboards, power-ups, best scores and Reset progress). The play button
## next to it opens Quick Play: every mini-game in one list, locked ones showing what unlocks them.

@onready var _board: MergeBoard = %MergeBoard
@onready var _sky: CasualBackground = $Background
@onready var _top_margin: MarginContainer = %TopMargin
@onready var _bottom_margin: MarginContainer = %BottomMargin
@onready var _fx_layer: Control = %FxLayer
@onready var _toasts: ToastStack = %Toasts

var _settings_button: Button
var _missions_button: Button
var _missions_badge: Label
var _missions_modal: MissionsModal
var _quick_button: Button
var _leaderboard_button: Button
var _book_button: Button
var _book_modal: BookModal
var _certificate_modal: CertificateModal
var _certificates_due := true  # Whether a certificate may be waiting to be handed out.
var _quick_modal: QuickPlayModal
## Items bought in the shops, won from missions or taken out of the cardboard box wait here; tap one to put it on the island.
var _stash_bar: PanelContainer
var _stash_title: Label
var _stash_row: GridContainer
var _stash_buttons := {}  # item id -> Button
var _wide := false  # Whether the bars at the bottom are arranged for a wide screen.
var _stash_press := {}  # The stash button being pressed: {"id", "at", "dragging"}
const STASH_DRAG_SLOP := 14.0
var _store_button: Button  # The Building Shop
var _potion_button: Button
var _box_button: Button
var _box_badge: Label
var _box_tween: Tween
const BOX_ICON := preload("res://assets/merge/storage_box.png")
var _recenter_button: Button
var _camera_button: Button
var _expand_button: Button
var _simplify_button: Button
var _simplify_icon: TextureRect
var _simplify_label: Label
var _simplify_track: Panel
var _simplify_knob: Panel
var _simplify_tween: Tween
var _plot_buttons := {}  # Vector2i plot -> Button
var _cash_chip: CashChip
var _ruby_chip: CashChip
var _store_modal: StoreModal  # The Building Shop
var _potion_modal: StoreModal
var _box_modal: StorageBoxModal
var _juice_modal: JuiceStandModal
var _forest_modal: ForestModal
var _grand_modal: GrandModal
var _festival_modal: FestivalModal
var _harvest_modal: FestivalModal
var _resort_modal: FestivalModal
var _summer_modal: FestivalModal
var _empire_modal: FestivalModal
var _manor_modal: FestivalModal
var _castle_modal: FestivalModal
var _tournament_modal: FestivalModal
var _purgatory_modal: PurgatoryModal
var _welcome_modal: WelcomeBackModal
var _undo_button: Button
var _goal_card: GoalCard
var _level_badge: LevelBadge
var _level_places: Array[Container]  # Where it goes on upright and on wide screens.
var _level_modal: LevelModal
var _goal_places: Array[Control] = []  # Where the goal card goes: upright, and on wide screens.
var _purgatory_at := MergeBoard.NO_CELL  # Where the Purgatory Potion was let go of.
var _stash_page := 0
var _settings_modal: SettingsModal
var _redeem_modal: RedeemModal
var _language_modal: LanguageModal
var _skin_modal: SkinModal
var _leaderboard_modal: LeaderboardModal
var _power_up_modal: PowerUpModal
var _cloud_modal: CloudChoiceModal
var _tutorial: MergeTutorial
var _sky_tween: Tween
var _weather: MergeWeather
var _clear_button: Button  # Ends the weather; only there while there is some.
const LEVEL_CHECK_EVERY := 0.5
const SKY_FADE := 1.4  # Seconds for night to fall, or day to break.
var _play_item := MergeBoard.JUICE_STAND  # What opened the play popup (Juice Stand or Dojo).


func _ready() -> void:
	UITheme.apply_to(self)
	_build_hud()
	_board.merged.connect(_on_board_merged)
	_board.view_changed.connect(_position_plot_buttons)
	_board.land_changed.connect(_on_land_changed)
	_board.item_tapped.connect(_on_item_tapped)
	_board.merge_blocked.connect(_on_merge_blocked)
	_board.customer_paid.connect(_on_customer_paid)
	_board.customer_lucky.connect(_on_customer_lucky)
	_board.ruby_dropped.connect(_on_ruby_dropped)
	_board.mine_emptied.connect(_show_ruby_pay)
	_board.forest_burnt.connect(_on_forest_burnt)
	_board.item_vanished.connect(_on_item_vanished)
	_board.wages_paid.connect(_on_wages_paid)
	_board.grand_phase_done.connect(_on_grand_phase_done)
	_board.grand_broke.connect(_on_grand_broke)
	SaveManager.cash_changed.connect(_on_cash_changed)
	_store_modal = StoreModal.new()
	add_child(_store_modal)
	_potion_modal = StoreModal.new(Economy.Shop.POTIONS)
	add_child(_potion_modal)
	_box_modal = StorageBoxModal.new()
	add_child(_box_modal)
	_board.box_zone = _is_over_box
	_board.drag_changed.connect(_on_board_drag_changed)
	_board.boxed.connect(_on_item_boxed)
	_board.undo_changed.connect(_on_undo_changed)
	_juice_modal = JuiceStandModal.new()
	_juice_modal.play_confirmed.connect(_on_juice_play_confirmed)
	_juice_modal.frenzy_confirmed.connect(_on_juice_frenzy_confirmed)
	add_child(_juice_modal)
	_forest_modal = ForestModal.new()
	_forest_modal.pay_pressed.connect(_on_forest_pay)
	_forest_modal.challenge_pressed.connect(_on_forest_challenge)
	add_child(_forest_modal)
	_grand_modal = GrandModal.new()
	_grand_modal.setup(_board)
	add_child(_grand_modal)
	_festival_modal = FestivalModal.new()
	_festival_modal.play_pressed.connect(launch_minigame)
	add_child(_festival_modal)
	_harvest_modal = FestivalModal.new(MergeBoard.HARVEST)
	_harvest_modal.play_pressed.connect(launch_minigame)
	add_child(_harvest_modal)
	_resort_modal = FestivalModal.new(MergeBoard.SKI_RESORT)
	_resort_modal.play_pressed.connect(launch_minigame)
	add_child(_resort_modal)
	_summer_modal = FestivalModal.new(MergeBoard.SUMMER_ISLAND)
	_summer_modal.play_pressed.connect(launch_minigame)
	add_child(_summer_modal)
	_empire_modal = FestivalModal.new(MergeBoard.DESERT_EMPIRE)
	_empire_modal.play_pressed.connect(launch_minigame)
	add_child(_empire_modal)
	_manor_modal = FestivalModal.new(MergeBoard.HAUNTED_MANOR)
	_manor_modal.play_pressed.connect(launch_minigame)
	add_child(_manor_modal)
	_castle_modal = FestivalModal.new(MergeBoard.ANCIENT_CASTLE)
	_castle_modal.play_pressed.connect(launch_minigame)
	add_child(_castle_modal)
	_tournament_modal = FestivalModal.new(MergeBoard.SUMMER_TOURNAMENT)
	_tournament_modal.play_pressed.connect(launch_minigame)
	add_child(_tournament_modal)
	_purgatory_modal = PurgatoryModal.new()
	_purgatory_modal.confirmed.connect(_on_purgatory_confirmed)
	_purgatory_modal.closed.connect(func() -> void: _board.mark_doomed(MergeBoard.NO_CELL))
	add_child(_purgatory_modal)
	_welcome_modal = WelcomeBackModal.new()
	add_child(_welcome_modal)
	_level_modal = LevelModal.new()
	_level_modal.show_pressed.connect(_on_new_item_pressed)
	add_child(_level_modal)
	_certificate_modal = CertificateModal.new()
	add_child(_certificate_modal)
	_book_modal = BookModal.new()
	add_child(_book_modal)
	_build_settings()
	_missions_modal = MissionsModal.new()
	add_child(_missions_modal)
	_quick_modal = QuickPlayModal.new()
	_quick_modal.play_pressed.connect(_on_quick_play)
	_quick_modal.unlock_pressed.connect(_on_quick_unlock)
	add_child(_quick_modal)
	SaveManager.missions_changed.connect(_refresh_missions_badge)
	_refresh_missions_badge()
	SaveManager.stash_changed.connect(_refresh_stash)
	SaveManager.sky_changed.connect(_fade_sky)
	_set_night(1.0 if SaveManager.is_night() else 0.0)
	_weather = MergeWeather.new()
	_weather.setup(_board, _sky)
	add_child(_weather)
	move_child(_weather, _board.get_parent().get_index() + 1)  # Over the island, under the HUD.
	SaveManager.weather_changed.connect(_on_weather_changed)
	_weather.show_weather(SaveManager.get_weather(), true)
	_refresh_clear_button()
	_refresh_stash()
	SaveManager.box_changed.connect(_refresh_box_badge)
	_refresh_box_badge()
	_announce_missions.call_deferred()
	SceneManager.forest_challenge = {}
	SceneManager.selected_mode = GameMode.Mode.MERGE
	_announce_forest_result.call_deferred()
	Loc.language_changed.connect(_on_language_changed)
	AdManager.banner_height_changed.connect(_on_banner_height_changed)
	get_viewport().size_changed.connect(_layout)
	AdManager.show_banner()
	AudioManager.play_music(GameMode.Mode.MERGE)
	await get_tree().process_frame
	_layout()
	AwayClock.came_back.connect(_catch_up)
	AwayClock.island_opened()
	_catch_up()
	if MergeTutorial.should_run():
		start_tutorial()
	else:
		_goal_card.held_back = false
		_goal_card.check()
	var help := GoalHelp.new()
	help.setup(self, _board)
	add_child(help)
	CloudSave.on_home_ready()
	if SceneManager.visit_begins:
		SceneManager.visit_begins = false
		_welcome_to_showcase()
	var timer := Timer.new()
	timer.wait_time = LEVEL_CHECK_EVERY
	timer.autostart = true
	timer.timeout.connect(_check_level)
	add_child(timer)


## The magic word worked: shows the whole island, and says that the player's own one is safe.
func _welcome_to_showcase() -> void:
	_board.zoom_at(get_viewport_rect().size * 0.5, 0.0)
	_toasts.show_toast(Loc.t("redeem.welcome"), Loc.t("redeem.welcome_sub"), PixelIcons.get_icon("sparkle"), UITheme.GOLD, 5.0, true)


## A new level or certificate gets its card as soon as nothing else is going on.
func _check_level() -> void:
	var leveled := Levels.current() > SaveManager.get_level_seen()
	if not (leveled or _certificates_due) or MergeTutorial.should_run() or is_instance_valid(_tutorial) or _board.is_expand_mode() or _board.is_dragging():
		return
	if is_popup_open():
		return
	if not leveled:
		_hand_out_certificate()
		return
	_board.forget_undo()  # What the level was for will have been paid.
	_note_income()
	_level_modal.open(Levels.take_level_ups())


## One at a time; the next one comes once the card is closed.
func _hand_out_certificate() -> void:
	var certificate := Certificates.take_next()
	_certificates_due = not certificate.is_empty()
	if not _certificates_due:
		return
	_board.forget_undo()
	_certificate_modal.open(certificate["building"])


## Whether any popup or shop is open.
func is_popup_open() -> bool:
	return get_children().any(func(n: Node) -> bool: return n.has_method("is_open") and n.is_open())


## The shop that sells what a new level opened, on that item.
func _on_new_item_pressed(item_id: int) -> void:
	var shop := _potion_modal if int(Economy.STORE_TABS[Economy.store_tab_of(item_id)].get("shop", Economy.Shop.BUILDINGS)) == Economy.Shop.POTIONS else _store_modal
	shop.open()
	shop.focus_item(item_id)


## The first-visit walkthrough (see MergeTutorial). Drawn over everything, modals included.
func start_tutorial() -> void:
	if is_instance_valid(_tutorial):
		return
	_set_camera_only(false)  # Its steps have the player drag things.
	_camera_button.visible = false
	_goal_card.held_back = true
	_goal_card.check()
	_tutorial = MergeTutorial.new()
	_tutorial.finished.connect(func() -> void:
		_camera_button.visible = true
		_goal_card.held_back = false
		_goal_card.check()
	)
	_tutorial.setup(self, _board)
	add_child(_tutorial)
	_tutorial.start()


## Remembers how much the island earns now: mini-games and daily missions pay by it.
func _note_income() -> void:
	SaveManager.note_income(MergeAway.cash_rate(_board) * 60.0)


## Pays what the island earned while it wasn't on screen, and tells the player: with a card after a longer
## time away from the game, or else (after a mini-game, say) with a small popup.
func _catch_up() -> void:
	if not AwayClock.enabled:
		return
	var info := MergeAway.settle(_board)
	if info.is_empty() or (int(info["earned"]) == 0 and int(info["rubies"]) == 0 and (info["sites"] as Array).is_empty()):
		return
	if float(info["offline"]) >= Economy.AWAY_CARD_AFTER and not MergeTutorial.should_run():
		_welcome_modal.open(info)
		return
	if float(info["seconds"]) < Economy.AWAY_TOAST_AFTER:
		return
	var lines: Array[String] = []
	if int(info["earned"]) > 0:
		lines.append(Loc.t("away.earned", [UITheme.format_number(int(info["earned"]))]))
	if int(info["wages"]) > 0:
		lines.append(Loc.t("away.wages", [UITheme.format_number(int(info["wages"]))]))
	if int(info["rubies"]) > 0:
		lines.append(Loc.t("away.rubies", [int(info["rubies"])]))
	_toasts.show_toast(Loc.t("away.toast"), "\n".join(lines), PixelIcons.get_icon("coin"), UITheme.GOLD, 2.4)


func _exit_tree() -> void:
	AwayClock.island_closed()
	if AwayClock.came_back.is_connected(_catch_up):
		AwayClock.came_back.disconnect(_catch_up)
	AudioManager.stop_music(GameMode.Mode.MERGE)
	AudioManager.play_weather(MergeWeather.Kind.CLEAR)
	if SaveManager.weather_changed.is_connected(_on_weather_changed):
		SaveManager.weather_changed.disconnect(_on_weather_changed)
	if SaveManager.cash_changed.is_connected(_on_cash_changed):
		SaveManager.cash_changed.disconnect(_on_cash_changed)
	if Loc.language_changed.is_connected(_on_language_changed):
		Loc.language_changed.disconnect(_on_language_changed)
	if SaveManager.missions_changed.is_connected(_refresh_missions_badge):
		SaveManager.missions_changed.disconnect(_refresh_missions_badge)
	if SaveManager.stash_changed.is_connected(_refresh_stash):
		SaveManager.stash_changed.disconnect(_refresh_stash)
	if SaveManager.box_changed.is_connected(_refresh_box_badge):
		SaveManager.box_changed.disconnect(_refresh_box_badge)
	if SaveManager.sky_changed.is_connected(_fade_sky):
		SaveManager.sky_changed.disconnect(_fade_sky)
	if FruitRegistry.skin_changed.is_connected(_on_skin_changed):
		FruitRegistry.skin_changed.disconnect(_on_skin_changed)
	if AdManager.banner_height_changed.is_connected(_on_banner_height_changed):
		AdManager.banner_height_changed.disconnect(_on_banner_height_changed)
	if is_inside_tree() and get_viewport().size_changed.is_connected(_layout):
		get_viewport().size_changed.disconnect(_layout)


func _build_hud() -> void:
	var top_col := VBoxContainer.new()
	top_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_col.add_theme_constant_override("separation", 10)
	_top_margin.add_child(top_col)

	var top_row := HBoxContainer.new()
	top_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_row.add_theme_constant_override("separation", 12)
	top_col.add_child(top_row)

	_settings_button = UITheme.make_icon_button("gear", UITheme.CARD_WHITE, UITheme.CARD_SHADOW, UITheme.TEXT_DARK, 84.0, 40.0)
	_settings_button.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_settings_button.pressed.connect(_on_settings_pressed)
	top_row.add_child(_settings_button)

	# Daily missions, with a badge counting rewards waiting to be claimed.
	_missions_button = UITheme.make_icon_button("trophy", UITheme.CARD_WHITE, UITheme.CARD_SHADOW, UITheme.GOLD_SHADOW, 84.0, 40.0)
	_missions_button.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_missions_button.pressed.connect(func() -> void:
		_note_income()
		_missions_modal.open()
	)
	top_row.add_child(_missions_button)
	_missions_badge = UITheme.make_label("", 20, Color.WHITE, true)
	_missions_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_missions_badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var badge_bg := StyleBoxFlat.new()
	badge_bg.bg_color = UITheme.DANGER_RED
	badge_bg.set_corner_radius_all(16)
	badge_bg.set_border_width_all(3)
	badge_bg.border_color = Color.WHITE
	_missions_badge.add_theme_stylebox_override("normal", badge_bg)
	_missions_badge.custom_minimum_size = Vector2(34, 34)
	_missions_badge.position = Vector2(60, -8)
	_missions_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_missions_button.add_child(_missions_badge)

	# Quick Play: pick any mini-game from a list instead of tapping its stall on the island.
	_quick_button = UITheme.make_icon_button("play", UITheme.GREEN, UITheme.GREEN_SHADOW, Color.WHITE, 84.0, 40.0)
	_quick_button.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_quick_button.pressed.connect(func() -> void: _quick_modal.open())
	top_row.add_child(_quick_button)

	var spacer := Control.new()
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_row.add_child(spacer)

	_ruby_chip = CashChip.new()
	_ruby_chip.rubies = true
	_ruby_chip.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_ruby_chip.pressed.connect(_on_ruby_chip_pressed)
	top_row.add_child(_ruby_chip)
	_cash_chip = CashChip.new()
	_cash_chip.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_cash_chip.pressed.connect(_on_store_pressed)
	top_row.add_child(_cash_chip)

	var simplify_row := HBoxContainer.new()
	simplify_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	simplify_row.alignment = BoxContainer.ALIGNMENT_END
	top_col.add_child(simplify_row)

	# The next goal has a row of its own, or on wide screens the free side of this one.
	_goal_card = GoalCard.new()
	_goal_card.pressed.connect(_on_goal_pressed)
	_goal_card.play_pressed.connect(_on_play_to_earn)
	_goal_card.resized_card.connect(_layout.call_deferred)
	_goal_places = [top_col, simplify_row]
	_level_places = [simplify_row, top_row]
	top_col.add_child(_goal_card)

	# The player's level: below the round buttons, or on wide screens next to them.
	_level_badge = LevelBadge.new()
	_level_badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_level_badge.pressed.connect(func() -> void: _level_modal.open())
	simplify_row.add_child(_level_badge)

	# Every mini-game's leaderboard.
	_leaderboard_button = UITheme.make_icon_button("podium", UITheme.CARD_WHITE, UITheme.CARD_SHADOW, UITheme.GOLD_SHADOW, 56.0, 28.0)
	_leaderboard_button.pressed.connect(func() -> void: _leaderboard_modal.open())
	simplify_row.add_child(_leaderboard_button)

	# The collection book: achievements, certificates and buildings.
	_book_button = UITheme.make_icon_button("book", UITheme.CARD_WHITE, UITheme.CARD_SHADOW, UITheme.PURPLE, 56.0, 28.0)
	_book_button.pressed.connect(func() -> void: _book_modal.open())
	simplify_row.add_child(_book_button)

	# Clear sky: weather lasts until the player has had enough of it.
	_clear_button = Button.new()
	_clear_button.custom_minimum_size = Vector2(0.0, 56.0)
	_clear_button.focus_mode = Control.FOCUS_NONE
	UITheme.style_chunky_button(_clear_button, UITheme.CARD_WHITE, UITheme.CARD_SHADOW, UITheme.TEXT_DARK, 21, 22, false)
	_clear_button.pressed.connect(_on_clear_weather_pressed)
	simplify_row.add_child(_clear_button)
	var gap := Control.new()
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	simplify_row.add_child(gap)

	# Zoom/pan reset, for when the player gets lost looking around.
	simplify_row.add_theme_constant_override("separation", 7)
	_recenter_button = UITheme.make_icon_button("focus", UITheme.CARD_WHITE, UITheme.CARD_SHADOW, UITheme.TEXT_DARK, 56.0, 28.0)
	_recenter_button.pressed.connect(_on_recenter_pressed)
	simplify_row.add_child(_recenter_button)

	# Camera Only, for looking around without dragging a building by accident.
	_camera_button = UITheme.make_icon_button("eye", UITheme.CARD_WHITE, UITheme.CARD_SHADOW, UITheme.TEXT_DARK, 56.0, 28.0)
	_camera_button.pressed.connect(_on_camera_pressed)
	simplify_row.add_child(_camera_button)
	_refresh_camera_button()

	_simplify_button = Button.new()
	_simplify_button.custom_minimum_size = Vector2(0.0, 56.0)
	_simplify_button.focus_mode = Control.FOCUS_NONE
	_simplify_button.pressed.connect(_on_simplify_pressed)
	simplify_row.add_child(_simplify_button)

	var sbox := HBoxContainer.new()
	sbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sbox.alignment = BoxContainer.ALIGNMENT_CENTER
	sbox.add_theme_constant_override("separation", 10)
	sbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	sbox.offset_bottom = -6.0
	_simplify_button.add_child(sbox)

	_simplify_icon = PixelIcons.make_rect("flat", 26.0, UITheme.TEXT_MUTED)
	_simplify_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sbox.add_child(_simplify_icon)

	_simplify_label = UITheme.make_label("", 21, UITheme.TEXT_DARK, true)
	_simplify_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sbox.add_child(_simplify_label)

	_simplify_track = Panel.new()
	_simplify_track.custom_minimum_size = Vector2(46.0, 26.0)
	_simplify_track.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_simplify_track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sbox.add_child(_simplify_track)

	_simplify_knob = Panel.new()
	_simplify_knob.size = Vector2(20.0, 20.0)
	_simplify_knob.position = Vector2(3.0, 3.0)
	_simplify_knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var knob_style := StyleBoxFlat.new()
	knob_style.bg_color = Color.WHITE
	knob_style.set_corner_radius_all(10)
	knob_style.anti_aliasing = true
	_simplify_knob.add_theme_stylebox_override("panel", knob_style)
	_simplify_track.add_child(_simplify_knob)

	var bottom_row := HBoxContainer.new()
	bottom_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom_row.add_theme_constant_override("separation", int(NAV_GAP))
	_bottom_margin.add_child(bottom_row)

	_store_button = _make_nav_button(UITheme.GREEN, UITheme.GREEN_SHADOW, _on_store_pressed)
	bottom_row.add_child(_store_button)
	_potion_button = _make_nav_button(UITheme.PURPLE, UITheme.PURPLE_SHADOW, func() -> void: _potion_modal.open())
	bottom_row.add_child(_potion_button)
	# Expand: shows the plots of land that can be bought around the island.
	_expand_button = _make_nav_button(UITheme.BLUE, UITheme.BLUE_SHADOW, _on_expand_pressed)
	bottom_row.add_child(_expand_button)
	_build_box_button()
	_build_undo_button()
	bottom_row.add_child(_box_button)

	_build_stash_bar()
	_refresh_texts()


const NAV_GAP := 12.0
const NAV_HEIGHT := 92.0
const NAV_MARGIN := 36.0
const NAV_WIDTH := 960.0  # On wide screens.


func _make_nav_button(face: Color, shadow: Color, on_pressed: Callable) -> Button:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(0.0, NAV_HEIGHT)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.focus_mode = Control.FOCUS_NONE
	UITheme.style_chunky_button(btn, face, shadow, Color.WHITE, 28, 22)
	btn.pressed.connect(on_pressed)
	return btn


## The biggest size at which the bottom buttons' names all fit, in the current language.
func _nav_font_size() -> int:
	var margins := float(_bottom_margin.get_theme_constant("margin_left") + _bottom_margin.get_theme_constant("margin_right"))
	var room := (get_viewport_rect().size.x - margins - NAV_HEIGHT - 3.0 * NAV_GAP) / 3.0 - 20.0
	var font := UITheme.get_font(true)
	for font_size in range(26, 14, -1):
		if ["store.nav_buildings", "store.nav_potions", "merge.expand", "skin.done"].all(func(key: String) -> bool: return font.get_string_size(Loc.t(key), HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_size).x <= room):
			return font_size
	return 14


# --- Cardboard box -----------------------------------------------------------------------------

func _build_box_button() -> void:
	_box_button = Button.new()
	_box_button.custom_minimum_size = Vector2(NAV_HEIGHT, NAV_HEIGHT)
	_box_button.focus_mode = Control.FOCUS_NONE
	_style_box_button(false)
	_box_button.pressed.connect(func() -> void: _box_modal.open())
	var icon := TextureRect.new()
	icon.texture = BOX_ICON
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.position = Vector2(14.0, 11.0)
	icon.size = Vector2(BOX_ICON.get_size()) * 2.0
	_box_button.add_child(icon)
	_box_badge = UITheme.make_label("", 18, Color.WHITE, true)
	_box_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var bg := StyleBoxFlat.new()
	bg.bg_color = UITheme.BLUE_SHADOW
	bg.set_corner_radius_all(14)
	bg.set_border_width_all(3)
	bg.border_color = Color.WHITE
	bg.content_margin_left = 8
	bg.content_margin_right = 8
	_box_badge.add_theme_stylebox_override("normal", bg)
	_box_badge.custom_minimum_size = Vector2(32.0, 30.0)
	_box_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_box_button.add_child(_box_badge)


func _style_box_button(inviting: bool) -> void:
	if inviting:
		UITheme.style_chunky_button(_box_button, UITheme.GOLD, UITheme.GOLD_SHADOW, Color.WHITE, 28, 22)
	else:
		UITheme.style_chunky_button(_box_button, UITheme.CARD_WHITE, UITheme.CARD_SHADOW, UITheme.TEXT_DARK, 28, 22, false)


func _refresh_box_badge() -> void:
	var n := SaveManager.get_box().size()
	_box_badge.visible = n > 0
	_box_badge.text = str(n)
	_box_badge.reset_size()
	_box_badge.position = Vector2(NAV_HEIGHT + 6.0 - _box_badge.size.x, -10.0)


func _is_over_box(screen_pos: Vector2) -> bool:
	return _box_button.get_global_rect().grow(10.0).has_point(screen_pos)


## While something from the island is being dragged, the box lights up to say it can go in there. The
## buttons let the finger through, or they would swallow the drag on its way.
func _on_board_drag_changed(dragging: bool) -> void:
	var mode := Control.MOUSE_BEHAVIOR_DISABLED if dragging else Control.MOUSE_BEHAVIOR_INHERITED
	($HUD as Control).mouse_behavior_recursive = mode
	_stash_bar.mouse_behavior_recursive = mode
	_invite_to_box(dragging)


func _invite_to_box(on: bool) -> void:
	_style_box_button(on)
	if _box_tween != null:
		_box_tween.kill()
	_box_button.pivot_offset = _box_button.size * 0.5
	_box_tween = create_tween()
	if on:
		_box_tween.set_loops()
		_box_tween.tween_property(_box_button, "scale", Vector2.ONE * 1.14, 0.3).set_trans(Tween.TRANS_SINE)
		_box_tween.tween_property(_box_button, "scale", Vector2.ONE * 1.04, 0.3).set_trans(Tween.TRANS_SINE)
	else:
		_box_tween.tween_property(_box_button, "scale", Vector2.ONE, 0.15)


## A goal that's met pays; any other takes the player to where they can work on it.
func _on_goal_pressed() -> void:
	_goal_card.check()
	var goal := _goal_card.get_goal()
	if goal.is_empty():
		return
	var at := _goal_card.get_global_rect().get_center()
	var text := IslandGoals.describe(goal)
	var cash := IslandGoals.claim()
	if cash > 0:
		_board.forget_undo()  # What the goal was for has been paid.
		_show_cash_pop(cash, at)
		AudioManager.play_unlock()
		_toasts.show_toast(Loc.t("goal.reached"), text, PixelIcons.get_icon("star"), UITheme.GOLD, 2.2, true)
		_goal_card.check()
		return
	AudioManager.play_click()
	match goal["kind"]:
		IslandGoals.LAND:
			if not _board.is_expand_mode():
				_set_expand_mode(true)
			return
		IslandGoals.OPEN:
			for item: Sprite2D in _board.get_item_sprites():
				if int(item.get_meta("level")) == int(goal["item"]):
					_grand_modal.open(_board.anchor_of(item))
					return
	var step := IslandGoals.next_step(goal)
	match int(step["do"]):
		IslandGoals.Next.PLACE:
			_toasts.show_toast(text, Loc.t("tutorial.place"), PixelIcons.get_icon("star"), UITheme.BLUE, 2.4)
		IslandGoals.Next.UNBOX:
			_box_modal.open()
		IslandGoals.Next.MERGE:
			_set_camera_only(false)
			_toasts.show_toast(text, Loc.t("goal.drag"), PixelIcons.get_icon("star"), UITheme.BLUE, 2.4)
		_:
			_store_modal.open()
			_store_modal.focus_item(int(step["item"]))


## Not enough cash for the goal: to the mini-game, or to the list once there are more to choose from.
func _on_play_to_earn() -> void:
	var open := QuickPlayModal.GAMES.map(func(g: Dictionary) -> int: return int(g["mode"])).filter(QuickPlayModal.is_unlocked)
	if open.size() == 1:
		launch_minigame(open[0])
	else:
		AudioManager.play_click()
		_quick_modal.open()


## Undo floats above the stash for a few seconds after a change on the island (see MergeBoard.undo).
func _build_undo_button() -> void:
	_undo_button = Button.new()
	_undo_button.custom_minimum_size = Vector2(0.0, 72.0)
	_undo_button.focus_mode = Control.FOCUS_NONE
	_undo_button.visible = false
	UITheme.style_chunky_button(_undo_button, UITheme.CARD_WHITE, UITheme.CARD_SHADOW, UITheme.TEXT_DARK, 24, 26, false)
	_undo_button.pressed.connect(_on_undo_pressed)
	$HUD.add_child(_undo_button)


func _on_undo_changed(available: bool) -> void:
	if available and is_instance_valid(_tutorial):
		_board.forget_undo()  # Its steps count what's on the island.
		return
	if _undo_button.visible == available:
		return
	_undo_button.visible = available
	if available:
		_position_undo_button()
		_undo_button.scale = Vector2(0.8, 0.8)
		create_tween().tween_property(_undo_button, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _position_undo_button() -> void:
	_undo_button.reset_size()
	var vp_size := get_viewport_rect().size
	var bottom := vp_size.y - _bottom_margin.get_combined_minimum_size().y
	if _stash_bar.visible:
		bottom = minf(bottom, _stash_bar.position.y)
	_undo_button.position = Vector2(vp_size.x - float(NAV_MARGIN) - _undo_button.size.x, bottom - _undo_button.size.y - 14.0)
	_undo_button.pivot_offset = _undo_button.size * 0.5


func _on_undo_pressed() -> void:
	AudioManager.play_click()
	_board.undo()


func _on_item_boxed(_item_id: int) -> void:
	AudioManager.play_drop()
	var burst := PixelBurst.new()
	burst.color = UITheme.GOLD
	burst.count = 14
	burst.position = _box_button.get_global_rect().get_center()
	_fx_layer.add_child(burst)


func _refresh_texts() -> void:
	if _stash_title != null:
		_stash_title.text = Loc.t("merge.stash")
	_settings_button.tooltip_text = Loc.t("settings.title")
	var undo_label := UITheme.set_button_content(_undo_button, "undo", Loc.t("merge.undo"), 26, UITheme.TEXT_DARK)
	_undo_button.custom_minimum_size.x = undo_label.get_combined_minimum_size().x + 100.0
	_missions_button.tooltip_text = Loc.t("missions.title")
	_quick_button.tooltip_text = Loc.t("quick.title")
	_leaderboard_button.tooltip_text = Loc.t("lb.title")
	_book_button.tooltip_text = Loc.t("book.title")
	_cash_chip.tooltip_text = Loc.t("store.title")
	_box_button.tooltip_text = Loc.t("box.title")
	_ruby_chip.tooltip_text = Loc.t("store.tab_ruby")
	_clear_button.tooltip_text = Loc.t("sky.clear")
	_recenter_button.tooltip_text = Loc.t("merge.recenter")
	_camera_button.tooltip_text = Loc.t("merge.camera")
	_refresh_simplify_button(false)
	_refresh_expand_texts()
	var font_size := _nav_font_size()
	UITheme.set_button_stack(_store_button, "cart", Loc.t("store.nav_buildings"), font_size, UITheme.GREEN_SHADOW.darkened(0.2))
	UITheme.set_button_stack(_potion_button, "potion", Loc.t("store.nav_potions"), font_size, UITheme.PURPLE_SHADOW.darkened(0.2))


## "Clear sky" in full, or only its sun where the row has no room for the words. If that isn't enough, the
## Simplify switch goes without its name too.
func _fit_clear_button() -> void:
	_simplify_label.visible = true
	_fit_simplify_button()
	var row := _clear_button.get_parent() as Control
	var margins := float(_top_margin.get_theme_constant("margin_left") + _top_margin.get_theme_constant("margin_right"))
	for text: String in [Loc.t("sky.clear"), ""]:
		var label := UITheme.set_button_content(_clear_button, "sun", text, 21, UITheme.TEXT_DARK, Color(0, 0, 0, 0), 26.0)
		_clear_button.custom_minimum_size.x = ceilf(label.get_combined_minimum_size().x) + (56.0 if text.is_empty() else 84.0)
		label.visible = not text.is_empty()
		if row.get_combined_minimum_size().x <= get_viewport_rect().size.x - margins:
			return
	_simplify_label.visible = false
	_fit_simplify_button()


func _refresh_expand_texts() -> void:
	var done := _board.is_expand_mode()
	UITheme.set_button_stack(_expand_button, "check" if done else "land", Loc.t("skin.done" if done else "merge.expand"), _nav_font_size(), UITheme.BLUE_SHADOW.darkened(0.2))


func _layout() -> void:
	if not is_inside_tree():
		return
	var vp := get_viewport()
	var vp_size := get_viewport_rect().size
	var safe_top := UITheme.get_safe_top(vp)
	var safe_bottom := UITheme.get_safe_bottom(vp)
	var banner_top := AdManager.get_banner_height_in_viewport(vp)
	# On a wide screen the buttons stay together in the middle instead of stretching across it.
	var nav_margin := WideLayout.side_margin(vp, NAV_WIDTH, NAV_MARGIN)
	_bottom_margin.add_theme_constant_override("margin_left", nav_margin)
	_bottom_margin.add_theme_constant_override("margin_right", nav_margin)
	if WideLayout.is_wide(vp) != _wide:
		_wide = not _wide
		_goal_card.reparent(_goal_places[int(_wide)], false)
		if _wide:
			_goal_places[1].move_child(_goal_card, 0)
		_level_badge.reparent(_level_places[int(_wide)], false)
		_level_places[int(_wide)].move_child(_level_badge, _quick_button.get_index() + 1 if _wide else 0)
		_refresh_texts()
		_refresh_stash()
	_top_margin.add_theme_constant_override("margin_top", int(roundf((12.0 if banner_top > 0.0 else 22.0) + safe_top + banner_top)))
	_bottom_margin.add_theme_constant_override("margin_bottom", int(roundf(28.0 + safe_bottom)))

	_goal_card.set_max_width(700.0 if _wide else vp_size.x - 48.0)
	_fit_clear_button()
	var top_h := _top_margin.get_combined_minimum_size().y
	var bottom_h := _bottom_margin.get_combined_minimum_size().y
	_toasts.top_margin = top_h + 12.0

	# Whole-number pixel scale that fits the island into the space between the HUD bars.
	# The default view fits one 8x8 plot; bigger islands are explored with zoom and pan.
	var plot := MergeBoard.get_plot_size()
	var avail := Vector2(vp_size.x - 40.0, vp_size.y - top_h - bottom_h - 40.0)
	var s := clampf(minf(avail.x / plot.x, avail.y / plot.y), 1.0, 6.0)
	var center := Vector2(vp_size.x * 0.5, top_h + (vp_size.y - top_h - bottom_h) * 0.5)
	# The board adds the player's zoom and pan on top of this fit-to-screen view.
	_board.set_view_base(center, s, avail)
	_position_stash_bar()


# --- Board events ------------------------------------------------------------------------------

func _on_board_merged(new_level: int, screen_pos: Vector2) -> void:
	DailyMissions.add(DailyMissions.MERGE_ITEMS, 1)
	SaveManager.add_xp(Levels.merge_xp(new_level))
	_announce_missions.call_deferred()
	var tier := MergeBoard.tier_of(new_level)
	var juice := MergeBoard.is_juice_stand(new_level)
	var colors := [UITheme.GOLD, UITheme.ORANGE, UITheme.PINK, UITheme.GREEN, UITheme.BLUE, UITheme.GOLD] if juice else [UITheme.ORANGE, UITheme.BLUE, UITheme.PINK]
	var burst := PixelBurst.new()
	burst.color = colors[clampi(tier, 0, colors.size() - 1)]
	if MergeBoard.is_ruby(new_level) or MergeBoard.is_mine(new_level):
		burst.color = UITheme.RUBY
	burst.count = 10 + tier * 4
	burst.position = screen_pos
	_fx_layer.add_child(burst)
	if MergeBoard.is_mine(new_level):
		_toasts.show_toast(Loc.t("merge.unlocked", [Loc.t(MergeBoard.item_name_key(new_level))]), RubyMine.describe(new_level), MergeBoard.item_texture(new_level), UITheme.RUBY, 3.2, true)
		AudioManager.play_toast(true)
	elif MergeBoard.is_dojo(new_level) or MergeBoard.is_bush(new_level) or MergeBoard.is_fruit_shop(new_level) or GameShops.has(new_level) or MergeBoard.is_ruby(new_level):
		_toasts.show_toast(Loc.t("merge.unlocked", [Loc.t(MergeBoard.item_name_key(new_level))]), "", PixelIcons.get_icon("star"), UITheme.GOLD, 1.6, true)
		AudioManager.play_toast(true)
	elif juice and tier >= 2:
		# Every Juice Stand tier from the full stand up gets announced by name.
		_toasts.show_toast(Loc.t("merge.unlocked", [Loc.t(MergeBoard.item_name_key(new_level))]), "", PixelIcons.get_icon("star"), UITheme.GOLD, 1.6, true)
		AudioManager.play_toast(true)
	elif not juice and MergeBoard.is_max_tier(new_level):
		_toasts.show_toast(Loc.t("merge.max_toast"), "", PixelIcons.get_icon("star"), UITheme.GOLD, 1.6, true)
		AudioManager.play_toast(true)


## A customer finished their juice: a little "+cash" pops up over their seat.
func _on_customer_paid(amount: int, screen_pos: Vector2) -> void:
	_show_cash_pop(amount, screen_pos, 1.5)
	DailyMissions.add(DailyMissions.CUSTOMER_CASH, amount)
	_announce_missions()


# --- Stash -------------------------------------------------------------------------------------

const STASH_COLUMNS := 6
const STASH_MAX_KINDS := 18  # Three rows.
const WIDE_STASH_COLUMNS := 12
const WIDE_STASH_MAX_KINDS := 24  # Two rows, as wide screens are short.


func _build_stash_bar() -> void:
	_stash_bar = PanelContainer.new()
	_stash_bar.visible = false
	_stash_bar.add_theme_stylebox_override("panel", UITheme.make_card_style(UITheme.CARD_WHITE, UITheme.CARD_SHADOW, 24, 14, 10, 6))
	add_child(_stash_bar)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	_stash_bar.add_child(row)
	_stash_title = UITheme.make_label("", 18, UITheme.TEXT_MUTED, true)
	_stash_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(_stash_title)
	_stash_row = GridContainer.new()
	_stash_row.columns = STASH_COLUMNS
	_stash_row.add_theme_constant_override("h_separation", 8)
	_stash_row.add_theme_constant_override("v_separation", 10)
	row.add_child(_stash_row)


## Rebuilds the stash bar: one button per kind of item (oldest first), with a count.
func _refresh_stash() -> void:
	if _stash_row == null:
		return
	for child in _stash_row.get_children():
		(child as Control).visible = false  # Out of the bar's size at once; it's only freed later.
		child.queue_free()
	_stash_buttons.clear()
	_stash_row.columns = WIDE_STASH_COLUMNS if _wide else STASH_COLUMNS
	var most := WIDE_STASH_MAX_KINDS if _wide else STASH_MAX_KINDS
	var counts := {}
	var order: Array[int] = []
	for id in SaveManager.get_stash():
		if not counts.has(id):
			order.append(id)
			counts[id] = 0
		counts[id] += 1
	# More kinds than fit: a button at the end turns to the next page.
	var paged := order.size() > most
	var per_page := most - 1 if paged else most
	var pages := maxi(ceili(float(order.size()) / float(per_page)), 1)
	_stash_page = mini(_stash_page, pages - 1)
	for id in order.slice(_stash_page * per_page, (_stash_page + 1) * per_page):
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(80, 80)
		btn.focus_mode = Control.FOCUS_NONE
		UITheme.style_secondary_button(btn, 18, 18)
		btn.tooltip_text = Loc.t(MergeBoard.item_name_key(id))
		btn.pressed.connect(place_from_stash.bind(id))
		btn.gui_input.connect(_on_stash_button_input.bind(id, btn))
		var icon := TextureRect.new()
		icon.texture = MergeBoard.item_texture(id)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.set_anchors_preset(Control.PRESET_FULL_RECT)
		icon.offset_left = 6
		icon.offset_top = 4
		icon.offset_right = -6
		icon.offset_bottom = -8
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(icon)
		if int(counts[id]) > 1:
			var badge := UITheme.make_label("x%d" % int(counts[id]), 16, Color.WHITE, true)
			var bg := StyleBoxFlat.new()
			bg.bg_color = UITheme.BLUE_SHADOW
			bg.set_corner_radius_all(10)
			bg.content_margin_left = 6
			bg.content_margin_right = 6
			badge.add_theme_stylebox_override("normal", bg)
			badge.position = Vector2(46, -8)
			badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
			btn.add_child(badge)
		_stash_row.add_child(btn)
		_stash_buttons[id] = btn
	if paged:
		_stash_row.add_child(_make_stash_page_button(pages))
	_stash_bar.visible = not order.is_empty()
	_position_stash_bar.call_deferred()


func _make_stash_page_button(pages: int) -> Button:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(80, 80)
	btn.focus_mode = Control.FOCUS_NONE
	UITheme.style_blue_button(btn, 18, 22)
	btn.text = "%d/%d" % [_stash_page + 1, pages]
	btn.pressed.connect(func() -> void:
		AudioManager.play_click()
		_stash_page = (_stash_page + 1) % pages
		_refresh_stash()
	)
	return btn


func _position_stash_bar() -> void:
	if _stash_bar == null or not is_inside_tree():
		return
	_stash_bar.reset_size()
	var vp_size := get_viewport_rect().size
	var bottom_h := _bottom_margin.get_combined_minimum_size().y
	_stash_bar.position = Vector2((vp_size.x - _stash_bar.size.x) * 0.5, vp_size.y - bottom_h - _stash_bar.size.y - 6.0)
	_position_undo_button()


## Press a stash item and drag it onto the island to choose its spot (a tap still places it on
## any free spot). The button keeps the touch while dragging, so it steers the board's preview.
func _on_stash_button_input(event: InputEvent, item_id: int, btn: Button) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var mb := event as InputEventMouseButton
		if mb.pressed:
			_stash_press = {"id": item_id, "at": mb.global_position, "dragging": false}
		elif not _stash_press.is_empty():
			var was_dragging := bool(_stash_press["dragging"])
			_stash_press = {}
			if was_dragging:
				btn.disabled = false
				_invite_to_box(false)
				drop_stash_item(item_id, mb.global_position)
	elif event is InputEventMouseMotion and not _stash_press.is_empty() and int(_stash_press["id"]) == item_id:
		var pos := (event as InputEventMouseMotion).global_position
		if not bool(_stash_press["dragging"]) and pos.distance_to(_stash_press["at"]) > STASH_DRAG_SLOP:
			_stash_press["dragging"] = true
			btn.disabled = true  # So letting go doesn't count as a tap.
			_board.begin_stash_drag(item_id, pos)
			_invite_to_box(not _is_any_potion(item_id))
		elif bool(_stash_press["dragging"]):
			_board.move_stash_drag(pos)


## Potions are used up from the stash; they never go into the cardboard box.
static func _is_any_potion(item_id: int) -> bool:
	return MergeBoard.is_potion(item_id) or MergeBoard.is_land_spell(item_id) or MergeBoard.is_sky_potion(item_id)


## Lets go of a stash item dragged to `screen_pos`: it goes there if it fits, or into the cardboard box
## if it's let go over that. Returns true if it was placed on the island.
func drop_stash_item(item_id: int, screen_pos: Vector2) -> bool:
	if not SaveManager.get_stash().has(item_id):
		_board.end_stash_drag()
		return false
	var over_box := _is_over_box(screen_pos)
	if over_box and not _is_any_potion(item_id):
		_board.end_stash_drag()
		SaveManager.stash_to_box(item_id)
		_on_item_boxed(item_id)
		return false
	var over_bar := over_box or _stash_bar.get_global_rect().has_point(screen_pos)
	if MergeBoard.is_potion(item_id):
		return _pour_potion(item_id, screen_pos, over_bar)
	if item_id == MergeBoard.FIRE_POTION:
		return _burn_land(screen_pos, over_bar)
	if MergeBoard.is_land_spell(item_id):
		return _cast_on_land(item_id, screen_pos, over_bar)
	if MergeBoard.is_sky_potion(item_id):
		_board.end_stash_drag()
		return not over_bar and _use_sky_potion(item_id, screen_pos)
	_board.move_stash_drag(screen_pos)
	var problem := _board.stash_drag_problem()
	var at := MergeBoard.NO_CELL if over_bar else _board.drop_stash_drag(screen_pos)
	_board.end_stash_drag()
	if at == MergeBoard.NO_CELL:
		if not over_bar:
			AudioManager.play_pop(0.6)
			_toasts.show_toast(Loc.t(problem), "", PixelIcons.get_icon("box"), UITheme.ORANGE, 1.8, false)
		return false
	SaveManager.take_from_stash(item_id)
	AudioManager.play_unlock()
	var burst := PixelBurst.new()
	burst.color = UITheme.GOLD
	burst.count = 14
	burst.position = _board.get_global_transform_with_canvas() * (_board.footprint_center(at, item_id) - Vector2(0.0, 10.0))
	_fx_layer.add_child(burst)
	if MergeBoard.is_grand(item_id):
		_hire_for(at)
	return true


## A grand building was put down: straight on to hiring cats, unless it's one that was finished already.
func _hire_for(at: Vector2i) -> void:
	if not _board.grand_info(at).get("open", true):
		_grand_modal.open(at)


## Lets go of a potion: the land under it gets its look and the potion is used up. Returns false (and
## says why) if it can't be poured there.
func _pour_potion(item_id: int, screen_pos: Vector2, over_bar: bool) -> bool:
	if over_bar:
		_board.end_stash_drag()
		return false
	var problem := _board.pour_stash_drag(screen_pos)
	if not problem.is_empty():
		_refuse_potion(item_id, problem)
		return false
	SaveManager.take_from_stash(item_id)
	AudioManager.play_unlock()
	var burst := PixelBurst.new()
	burst.color = MergeBoard.LAND_COLORS[MergeBoard.potion_land(item_id)]
	burst.count = 26
	burst.position = screen_pos
	_fx_layer.add_child(burst)
	return true


## Lets go of the Fire Hazard Potion: every forest on the land under it burns down and the potion is used
## up. Returns false (and says why) if it does nothing there.
func _burn_land(screen_pos: Vector2, over_bar: bool) -> bool:
	if over_bar:
		_board.end_stash_drag()
		return false
	var problem := _board.burn_stash_drag(screen_pos)
	if not problem.is_empty():
		_refuse_potion(MergeBoard.FIRE_POTION, problem)
		return false
	SaveManager.take_from_stash(MergeBoard.FIRE_POTION)
	AudioManager.play_unlock()
	_toasts.show_toast(Loc.t("forest.burnt"), "", MergeBoard.item_texture(MergeBoard.FIRE_POTION), UITheme.ORANGE, 1.8, true)
	_announce_missions()
	return true


## Lets go of the Teleportation Potion, which works at once, or of the Purgatory Potion, which asks first.
## Returns true if it was used up.
func _cast_on_land(item_id: int, screen_pos: Vector2, over_bar: bool) -> bool:
	var at := _board.end_spell_drag(screen_pos)
	if over_bar:
		return false
	var plot := MergeBoard.plot_of(at)
	var problem := _board.spell_problem(item_id, plot)
	if not problem.is_empty():
		_refuse_potion(item_id, problem)
		return false
	if item_id == MergeBoard.PURGATORY_POTION:
		_purgatory_at = at
		_board.mark_doomed(plot)
		_purgatory_modal.open(MergeBoard.land_contents(plot))
		return false
	SaveManager.take_from_stash(item_id)
	_board.teleport_land(at)
	AudioManager.play_whoosh()
	_toasts.show_toast(Loc.t("teleport.done"), "", MergeBoard.item_texture(item_id), UITheme.BLUE, 2.0, true)
	return true


func _on_purgatory_confirmed() -> void:
	var potion := MergeBoard.PURGATORY_POTION
	if not _board.spell_problem(potion, MergeBoard.plot_of(_purgatory_at)).is_empty() or not SaveManager.take_from_stash(potion):
		return
	var rubies := _board.purge_land(_purgatory_at)
	AudioManager.play_nuclear_explode()
	_toasts.show_toast(Loc.t("purgatory.done"), Loc.t("purgatory.rubies", [rubies]), MergeBoard.item_texture(potion), UITheme.RUBY, 2.4, true)
	# Every way to earn cash starts with a building, so nobody is left without one they can't pay for.
	if not _has_income():
		SaveManager.add_to_stash(MergeBoard.JUICE_STAND)
		_toasts.show_toast(Loc.t(MergeBoard.item_name_key(MergeBoard.JUICE_STAND)), Loc.t("purgatory.gift"), MergeBoard.item_texture(MergeBoard.JUICE_STAND), UITheme.GOLD, 3.0, true)
	_announce_missions()


## Whether the player has a mini-game to play, or the cash for a first Juice Table.
func _has_income() -> bool:
	if SaveManager.get_cash() >= Economy.JUICE_TABLE_PRICE:
		return true
	return QuickPlayModal.GAMES.any(func(g: Dictionary) -> bool: return QuickPlayModal.is_unlocked(int(g["mode"])))


func _on_item_vanished(screen_pos: Vector2, destroyed: bool) -> void:
	var burst := PixelBurst.new()
	burst.color = UITheme.DANGER_RED if destroyed else UITheme.BLUE.lightened(0.4)
	burst.count = 8
	burst.position = screen_pos
	_fx_layer.add_child(burst)


func _on_forest_burnt(screen_pos: Vector2) -> void:
	var burst := PixelBurst.new()
	burst.color = UITheme.ORANGE
	burst.count = 14
	burst.position = screen_pos
	_fx_layer.add_child(burst)


## Uses up a sky potion: day, night or weather. It stays that way until another potion (or, for weather,
## the Clear sky button) changes it. Returns false (and keeps the potion) if the sky is like that already.
func _use_sky_potion(item_id: int, screen_pos: Vector2) -> bool:
	var kind := MergeBoard.potion_weather(item_id)
	if kind != MergeWeather.Kind.CLEAR:
		if SaveManager.get_weather() == kind:
			_refuse_potion(item_id, "sky.already_weather")
			return false
		SaveManager.take_from_stash(item_id)
		SaveManager.set_weather(kind)
		_sky_burst(MergeWeather.LOOKS[kind]["bottom"], screen_pos)
		return true
	var to_night := item_id == MergeBoard.NIGHT_POTION
	if SaveManager.is_night() == to_night:
		_refuse_potion(item_id, "sky.already_night" if to_night else "sky.already_day")
		return false
	SaveManager.take_from_stash(item_id)
	SaveManager.set_night(to_night)
	_sky_burst(UITheme.SKY_NIGHT_BOTTOM if to_night else UITheme.GOLD, screen_pos)
	return true


func _sky_burst(color: Color, screen_pos: Vector2) -> void:
	AudioManager.play_unlock()
	var burst := PixelBurst.new()
	burst.color = color
	burst.count = 26
	burst.position = screen_pos
	_fx_layer.add_child(burst)


func _on_weather_changed() -> void:
	_weather.show_weather(SaveManager.get_weather())
	_refresh_clear_button()


func _refresh_clear_button() -> void:
	_clear_button.visible = SaveManager.get_weather() != MergeWeather.Kind.CLEAR
	_fit_clear_button()


func _on_clear_weather_pressed() -> void:
	AudioManager.play_click()
	SaveManager.set_weather(MergeWeather.Kind.CLEAR)


func _set_night(amount: float) -> void:
	_sky.night = amount
	_board.night = amount


func _fade_sky() -> void:
	if _sky_tween != null:
		_sky_tween.kill()
	_sky_tween = create_tween()
	_sky_tween.tween_method(_set_night, _board.night, 1.0 if SaveManager.is_night() else 0.0, SKY_FADE)


func _refuse_potion(item_id: int, why: String) -> void:
	AudioManager.play_pop(0.6)
	_toasts.show_toast(Loc.t(MergeBoard.item_name_key(item_id)), Loc.t(why), MergeBoard.item_texture(item_id), UITheme.ORANGE, 2.2, false)


func get_stash_button(item_id: int) -> Button:
	return _stash_buttons.get(item_id)


## Puts one stashed item on a free spot of the island. Returns false if there was no room.
func place_from_stash(item_id: int) -> bool:
	if not SaveManager.get_stash().has(item_id):
		return false
	if MergeBoard.is_potion(item_id) or MergeBoard.is_land_spell(item_id):  # Which land is the player's choice.
		_refuse_potion(item_id, "land.drag_hint")
		return false
	if MergeBoard.is_sky_potion(item_id):  # There is only one sky, so a tap is enough.
		return _use_sky_potion(item_id, get_viewport_rect().size * 0.5)
	if not MergeBoard.add_box_to_save(item_id):
		AudioManager.play_pop(0.6)
		var needs_water := MergeBoard.needs_water(item_id)
		var why := MergeBoard.ground_hint(item_id) if needs_water else "grand.no_room" if MergeBoard.is_grand(item_id) else "merge.no_room"
		var across := MergeBoard.item_dims(item_id)
		_toasts.show_toast(Loc.t(why, ["%dx%d" % [across.x, across.y]] if MergeBoard.is_grand(item_id) and not needs_water else []), "", PixelIcons.get_icon("box"), UITheme.ORANGE, 1.8, false)
		return false
	SaveManager.take_from_stash(item_id)
	AudioManager.play_unlock()
	var cell := MergeBoard.last_added_cell
	var burst := PixelBurst.new()
	burst.color = UITheme.GOLD
	burst.count = 14
	burst.position = _board.get_global_transform_with_canvas() * (_board.footprint_center(cell, item_id) - Vector2(0.0, 10.0))
	_fx_layer.add_child(burst)
	if MergeBoard.is_grand(item_id):
		_hire_for(cell)
	return true


# --- Daily missions ----------------------------------------------------------------------------

func _refresh_missions_badge() -> void:
	var n := DailyMissions.claimable_count()
	_missions_badge.text = str(n)
	_missions_badge.visible = n > 0


## A toast for each mission just completed (here, or in a mini-game run before coming back).
func _announce_missions() -> void:
	for text in DailyMissions.take_completed():
		_toasts.show_toast(Loc.t("missions.complete_toast"), text, PixelIcons.get_icon("trophy"), UITheme.GOLD, 2.2, true)
		AudioManager.play_toast(true)


# --- Rubies ------------------------------------------------------------------------------------

## A ruby fell on the island, or into the wallet if there was no room for it.
func _on_ruby_dropped(screen_pos: Vector2, landed: bool) -> void:
	AudioManager.play_pop(1.9)
	if landed:
		_ruby_burst(screen_pos, 10)
	else:
		_float_text("+%d" % Economy.ruby_pay(0), UITheme.RUBY.lightened(0.2), screen_pos)


## Tapping a ruby puts it in the wallet.
func _collect_ruby(item_id: int, screen_pos: Vector2, cell: Vector2i) -> void:
	if not _board.consume_item(cell):
		return
	var tier := MergeBoard.tier_of(item_id)
	var amount := Economy.ruby_pay(tier)
	SaveManager.add_rubies(amount)
	_ruby_burst(screen_pos, 14 + tier * 6)
	_float_text("+%d" % amount, UITheme.RUBY.lightened(0.2), screen_pos)
	AudioManager.play_pop(1.4 + float(tier) * 0.2)


## Tapping a mine takes the rubies out of it, and says how full it is and how fast it digs.
func _tap_mine(item_id: int, screen_pos: Vector2, cell: Vector2i) -> void:
	var amount := _board.take_rubies(cell)
	SaveManager.add_rubies(amount)
	if amount > 0:
		_show_ruby_pay(amount, screen_pos)
	_toasts.show_toast(Loc.t(MergeBoard.item_name_key(item_id)), RubyMine.describe(item_id, _board.rubies_in(cell)), MergeBoard.item_texture(MergeBoard.RUBY), UITheme.RUBY, 2.4)


func _show_ruby_pay(amount: int, screen_pos: Vector2) -> void:
	_ruby_burst(screen_pos, 12 + mini(amount, 24))
	_float_text("+%d" % amount, UITheme.RUBY.lightened(0.2), screen_pos)
	AudioManager.play_pop(1.7)


func _ruby_burst(screen_pos: Vector2, count: int) -> void:
	var burst := PixelBurst.new()
	burst.color = UITheme.RUBY
	burst.count = count
	burst.position = screen_pos
	_fx_layer.add_child(burst)


func _on_ruby_chip_pressed() -> void:
	_potion_modal.open()
	_potion_modal.select_tab(Economy.store_tab_of(MergeBoard.FIRE_POTION))


## The cats building something got paid: a small red "-cash" at the site.
func _on_wages_paid(amount: int, screen_pos: Vector2) -> void:
	_float_text("-%d" % amount, UITheme.DANGER_RED.lightened(0.25), screen_pos)


func _on_grand_phase_done(item_id: int, phases_done: int, screen_pos: Vector2) -> void:
	var opened := phases_done >= MergeGrand.phase_count(item_id)
	_certificates_due = _certificates_due or opened
	for i in range(3):
		var burst := PixelBurst.new()
		burst.color = [UITheme.GOLD, UITheme.PINK, UITheme.BLUE][i]
		burst.count = 24 if opened else 12
		burst.position = screen_pos + Vector2(float(i - 1) * 90.0, -40.0 * float(i % 2))
		_fx_layer.add_child(burst)
	var item := Loc.t(MergeBoard.item_name_key(item_id))
	var title := Loc.t("grand.opened", [item]) if opened else Loc.t("grand.phase_done", [phases_done])
	_toasts.show_toast(title, Loc.t("grand.pays", [int(MergeCustomers.pay_for(item_id))]) if opened else item, PixelIcons.get_icon("star"), UITheme.GOLD, 2.6, true)
	AudioManager.play_unlock()


func _on_grand_broke(item_id: int) -> void:
	_toasts.show_toast(Loc.t(MergeBoard.item_name_key(item_id)), Loc.t("grand.no_cash"), PixelIcons.get_icon("coin"), UITheme.ORANGE, 2.4)


func _show_cash_pop(amount: int, screen_pos: Vector2, pop_pitch: float = 1.5) -> void:
	_float_text("+%d" % amount, UITheme.GOLD, screen_pos)
	AudioManager.play_pop(pop_pitch)


func _float_text(text: String, color: Color, screen_pos: Vector2) -> void:
	var lbl := UITheme.make_label(text, 26, color, true, 8, UITheme.OUTLINE_DARK)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fx_layer.add_child(lbl)
	lbl.size = lbl.get_combined_minimum_size()
	lbl.position = screen_pos - lbl.size * 0.5
	var tw := lbl.create_tween().set_parallel(true)
	tw.tween_property(lbl, "position:y", lbl.position.y - 46.0, 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.35).set_delay(0.6)
	tw.chain().tween_callback(lbl.queue_free)


## Two items matched but the bigger result, `size` tiles wide, has no free space around the target.
func _on_merge_blocked(_screen_pos: Vector2, size: int) -> void:
	AudioManager.play_pop(0.6)
	_toasts.show_toast(Loc.t("merge.need_space").replace("2x2", "%dx%d" % [size, size]), "", PixelIcons.get_icon("land"), UITheme.ORANGE)


func _on_item_tapped(item_id: int, screen_pos: Vector2, cell: Vector2i) -> void:
	if _board.is_expand_mode():
		return
	if MergeBoard.is_box(item_id):
		if not _board.consume_item(cell):
			return
		var tier := MergeBoard.tier_of(item_id)
		var amount := Economy.box_tap_pay(tier)
		SaveManager.add_cash(amount)
		var burst := PixelBurst.new()
		burst.color = UITheme.GOLD
		burst.count = 12 + tier * 5
		burst.position = screen_pos
		_fx_layer.add_child(burst)
		_show_cash_pop(amount, screen_pos, 1.15 + float(tier) * 0.2)
	elif MergeBoard.is_ruby(item_id):
		_collect_ruby(item_id, screen_pos, cell)
	elif MergeBoard.is_mine(item_id):
		_tap_mine(item_id, screen_pos, cell)
	elif MergeBoard.is_juice_stand(item_id) or MergeBoard.is_dojo(item_id) or MergeBoard.is_grill(item_id) or MergeBoard.is_fruit_shop(item_id) or MergeBoard.is_orchard(item_id) or MergeBoard.is_bakery(item_id) or MergeBoard.is_cafe(item_id) or MergeBoard.is_boat_shop(item_id) or GameShops.has(item_id):
		_play_item = item_id
		_juice_modal.open(item_id, _board.beauty_of(cell))
	elif item_id == MergeBoard.FOREST:
		_forest_modal.open(cell)
	elif MergeBoard.is_grand(item_id):
		var info := _board.grand_info(cell)
		if info["open"] and item_id == MergeBoard.FESTIVAL:
			_festival_modal.open(String(info["show"]))
		elif info["open"] and item_id == MergeBoard.HARVEST:
			_harvest_modal.open(String(info["show"]))
		elif info["open"] and item_id == MergeBoard.SKI_RESORT:
			_resort_modal.open(String(info["show"]))
		elif info["open"] and info["cut_off"]:
			_toasts.show_toast(Loc.t(MergeBoard.item_name_key(item_id)), Loc.t("grand.cut_off"), MergeBoard.item_texture(MergeBoard.RING_CENTER), UITheme.ORANGE, 3.2)
		elif info["open"] and item_id == MergeBoard.SUMMER_ISLAND:
			_summer_modal.open(String(info["show"]))
		elif info["open"] and item_id == MergeBoard.DESERT_EMPIRE:
			_empire_modal.open(String(info["show"]))
		elif info["open"] and item_id == MergeBoard.HAUNTED_MANOR:
			_manor_modal.open(String(info["show"]))
		elif info["open"] and item_id == MergeBoard.ANCIENT_CASTLE:
			_castle_modal.open(String(info["show"]))
		elif info["open"] and item_id == MergeBoard.SUMMER_TOURNAMENT:
			_tournament_modal.open(String(info["show"]))
		elif info["open"]:
			_toasts.show_toast(Loc.t(MergeBoard.item_name_key(item_id)), Loc.t(info["show"]) + "\n" + Loc.t("grand.pays", [int(MergeCustomers.pay_for(item_id))]) + "\n" + Loc.t("grand.move_hint"), MergeBoard.item_texture(item_id), UITheme.GOLD, 2.6)
		else:
			_grand_modal.open(cell)
	elif MergeBoard.is_bush(item_id):
		var level_line := Loc.t("store.level", [MergeBoard.tier_of(item_id) + 1])
		if not MergeBoard.is_max_tier(item_id):
			level_line += "\n" + Loc.t("store.desc_%d" % MergeBoard.BUSH)
		_toasts.show_toast(Loc.t(MergeBoard.item_name_key(item_id)), level_line, PixelIcons.get_icon("sparkle"), UITheme.GREEN, 2.2)
	elif item_id == MergeBoard.TIP_JAR and _board.tips_in(cell) > 0:
		_collect_tips(cell, screen_pos)
	elif item_id == MergeBoard.SIGNPOST:
		_board.show_support_area(cell)
		_toasts.show_toast(Loc.t(MergeBoard.item_name_key(item_id)), Loc.t("store.desc_%d" % item_id), PixelIcons.get_icon("land"), UITheme.GREEN, 2.2)
	elif MergeBoard.is_support(item_id):
		# Show what it reaches, and how many shops it's helping.
		_board.show_support_area(cell)
		var n := _board.stands_reached(cell).size()
		var sub := Loc.t("merge.boosting_shops", [n]) if n > 0 else Loc.t("merge.boosting_shops_none")
		_toasts.show_toast(Loc.t(MergeBoard.item_name_key(item_id)), Loc.t("store.desc_%d" % item_id) + "
" + sub, PixelIcons.get_icon("land"), UITheme.GREEN if n > 0 else UITheme.ORANGE, 2.2)
	elif item_id == MergeBoard.PIER:
		_toasts.show_toast(Loc.t(MergeBoard.item_name_key(item_id)), Loc.t("store.desc_%d" % item_id), MergeBoard.item_texture(item_id), UITheme.GREEN, 2.2)
	elif Economy.DECOR_BEAUTY.has(item_id):
		# How pretty it makes the shops around it.
		var pts := int(Economy.DECOR_BEAUTY[item_id])
		var near := _board.stands_beautified(cell)
		var line := Loc.t("beauty.deco", [pts]) + "
" + (Loc.t("beauty.deco_stands", [near]) if near > 0 else Loc.t("beauty.deco_none", [Economy.BEAUTY_RADIUS]))
		_toasts.show_toast(Loc.t(MergeBoard.item_name_key(item_id)), line, PixelIcons.get_icon("sparkle"), UITheme.GREEN if near > 0 else UITheme.ORANGE, 2.2)


## Tapping a Tip Jar with coins in it empties it into the wallet.
func _collect_tips(cell: Vector2i, screen_pos: Vector2) -> void:
	var coins := _board.take_tips(cell)
	SaveManager.add_cash(coins)
	DailyMissions.add(DailyMissions.CUSTOMER_CASH, coins)
	var burst := PixelBurst.new()
	burst.color = UITheme.GOLD
	burst.count = 10 + coins / 2
	burst.position = screen_pos
	_fx_layer.add_child(burst)
	_show_cash_pop(coins, screen_pos, 1.3)
	_announce_missions()


## A customer paid double: a burst of gold over it, under the "+cash".
func _on_customer_lucky(screen_pos: Vector2) -> void:
	var burst := PixelBurst.new()
	burst.color = UITheme.GOLD
	burst.count = 12
	burst.position = screen_pos
	_fx_layer.add_child(burst)


# --- Forests -----------------------------------------------------------------------------------

func _on_forest_pay(cell: Vector2i) -> void:
	var at := _board.get_global_transform_with_canvas() * _board.footprint_center(cell, MergeBoard.FOREST)
	if not MergeBoard.pay_to_clear_forest(cell):
		AudioManager.play_pop(0.6)
		_forest_modal.show_not_enough()
		return
	_forest_modal.close()
	_forest_cleared_fx(at)
	_announce_missions()


func _forest_cleared_fx(at: Vector2) -> void:
	AudioManager.play_unlock()
	var burst := PixelBurst.new()
	burst.color = UITheme.GREEN
	burst.count = 22
	burst.position = at
	_fx_layer.add_child(burst)
	_toasts.show_toast(Loc.t("forest.cleared"), "", PixelIcons.get_icon("land"), UITheme.GREEN, 1.6, true)


## Off to the forest's mini-game: beating the target there clears this forest.
func _on_forest_challenge(cell: Vector2i) -> void:
	_note_income()
	AudioManager.play_click()
	var mode := MergeBoard.forest_challenge_mode(cell)
	SceneManager.forest_challenge = {"cell": cell, "target": MergeBoard.forest_challenge_target(mode), "mode": mode}
	SceneManager.selected_mode = mode as GameMode.Mode
	var hint := String(QuickPlayModal.game_info(mode)["hint"])
	SceneManager.goto_scene_with_loading(MergeBoard.challenge_scene(mode), Loc.t(hint))


## Back from a forest challenge: say how it went.
func _announce_forest_result() -> void:
	var result := SceneManager.forest_result
	SceneManager.forest_result = {}
	if result.is_empty():
		return
	await get_tree().create_timer(0.6).timeout
	if not is_inside_tree():
		return
	if bool(result.get("won", false)):
		_toasts.show_toast(Loc.t("forest.cleared"), Loc.t("forest.bonus", [UITheme.format_number(int(result.get("bonus", 0)))]), PixelIcons.get_icon("land"), UITheme.GREEN, 2.2, true)
		AudioManager.play_unlock()
	else:
		_toasts.show_toast(Loc.t("forest.still_there"), "", PixelIcons.get_icon("land"), UITheme.ORANGE, 2.0)


## Frenzy button in the Juice Stand popup: the falling-fruit game with power-up fruits.
func _on_juice_frenzy_confirmed() -> void:
	launch_minigame(GameMode.Mode.FRENZY)


## Play in a production item's popup: the Dojo plays Slash, the Grill Stall Skewer Sizzle, the
## Fruit Shop Juice Jumble, the Apple Orchard Fruit Basket, the Bakery Cake Stack, the
## Cat Café Café Rush, the Boat Shop Banana Boat Dash, the buildings in GameShops the game that moved there, and a Juice Stand the falling-fruit game.
func _on_juice_play_confirmed() -> void:
	var mode := GameMode.Mode.NORMAL
	if MergeBoard.is_dojo(_play_item):
		mode = GameMode.Mode.SLASH
	elif MergeBoard.is_fruit_shop(_play_item):
		mode = GameMode.Mode.JUMBLE
	elif MergeBoard.is_orchard(_play_item):
		mode = GameMode.Mode.BASKET
	elif MergeBoard.is_bakery(_play_item):
		mode = GameMode.Mode.CAKE
	elif MergeBoard.is_cafe(_play_item):
		mode = GameMode.Mode.CAFE
	elif MergeBoard.is_boat_shop(_play_item):
		mode = GameMode.Mode.BOAT
	elif GameShops.has(_play_item):
		mode = GameShops.mode_of(_play_item) as GameMode.Mode
	elif MergeBoard.is_grill(_play_item):
		mode = GameMode.Mode.SKEWER
	launch_minigame(mode)


## Starts a normal run (not a forest challenge) of a mini-game.
func launch_minigame(mode: int) -> void:
	_note_income()
	AudioManager.play_click()
	SceneManager.forest_challenge = {}
	SceneManager.selected_mode = mode as GameMode.Mode
	SceneManager.goto_scene_with_loading(QuickPlayModal.scene_for(mode), Loc.t(String(QuickPlayModal.game_info(mode)["hint"])))


func _on_quick_play(mode: int) -> void:
	launch_minigame(mode)


## A locked game's "Get it": the Building Shop, on the item that unlocks it.
func _on_quick_unlock(item_id: int) -> void:
	_store_modal.open()
	_store_modal.focus_item(item_id)


# --- Land ------------------------------------------------------------------------------------

func _on_expand_pressed() -> void:
	AudioManager.play_click()
	_set_expand_mode(not _board.is_expand_mode())


func _set_expand_mode(on: bool) -> void:
	_board.set_expand_mode(on)
	_refresh_expand_texts()
	_rebuild_plot_buttons()


## One price button floating over every plot that can be bought.
func _rebuild_plot_buttons() -> void:
	for b in _plot_buttons.values():
		(b as Node).queue_free()
	_plot_buttons.clear()
	if not _board.is_expand_mode():
		return
	var price := MergeBoard.next_land_price()
	for plot in MergeBoard.candidate_plots():
		var btn := Button.new()
		btn.focus_mode = Control.FOCUS_NONE
		btn.custom_minimum_size = Vector2(150.0, 70.0)
		UITheme.style_chunky_button(btn, UITheme.GOLD, UITheme.GOLD_SHADOW, Color.WHITE, 28, 24)
		UITheme.set_button_content(btn, "coin", UITheme.format_number(price), 28, Color.WHITE, UITheme.GOLD_SHADOW.darkened(0.2), 28.0)
		btn.pressed.connect(_on_plot_pressed.bind(plot))
		_fx_layer.add_child(btn)
		_plot_buttons[plot] = btn
	_refresh_plot_affordability()
	_position_plot_buttons.call_deferred()


func _position_plot_buttons() -> void:
	for plot in _plot_buttons.keys():
		var btn: Button = _plot_buttons[plot]
		var btn_size := btn.get_combined_minimum_size()
		btn.size = btn_size
		var pos := _board.plot_screen_center(plot) - btn_size * 0.5
		# Keep the price tag on screen even when the plot itself is off the edge.
		var view := get_viewport().get_visible_rect().size
		pos.x = clampf(pos.x, 8.0, maxf(8.0, view.x - btn_size.x - 8.0))
		# (On a wide screen also clear of the ad and the bars.)
		var top := 8.0 + (_top_margin.get_combined_minimum_size().y if _wide else 0.0)
		var bottom := 8.0 + (_bottom_margin.get_combined_minimum_size().y if _wide else 0.0)
		pos.y = clampf(pos.y, top, maxf(top, view.y - btn_size.y - bottom))
		btn.position = pos.round()


## A plot of land that's for sale now, while they are shown (for the tutorial).
func get_plot_button() -> Button:
	return null if _plot_buttons.is_empty() else _plot_buttons.values()[0]


func _refresh_plot_affordability() -> void:
	var can_afford := SaveManager.get_cash() >= MergeBoard.next_land_price()
	for btn in _plot_buttons.values():
		(btn as Button).modulate = Color.WHITE if can_afford else Color(1.0, 1.0, 1.0, 0.6)


func _on_plot_pressed(plot: Vector2i) -> void:
	var price := MergeBoard.next_land_price()
	if SaveManager.get_cash() < price:
		AudioManager.play_pop(0.6)
		_toasts.show_toast(Loc.t("store.not_enough"), "", PixelIcons.get_icon("coin"), UITheme.ORANGE)
		return
	var at := _board.plot_screen_center(plot)
	if not MergeBoard.buy_plot(plot):
		return
	AudioManager.play_unlock()
	var burst := PixelBurst.new()
	burst.color = UITheme.GREEN
	burst.count = 18
	burst.position = at
	_fx_layer.add_child(burst)
	_toasts.show_toast(Loc.t("merge.land_bought"), "", PixelIcons.get_icon("land"), UITheme.GREEN, 1.6, true)
	_set_expand_mode(false)


func _on_land_changed() -> void:
	_layout()
	_rebuild_plot_buttons()


func _on_cash_changed(_cash: int) -> void:
	_refresh_plot_affordability()


# --- Buttons -----------------------------------------------------------------------------------

func _on_recenter_pressed() -> void:
	AudioManager.play_click()
	var tw := create_tween()
	tw.tween_method(func(t: float) -> void: _board.set_view_lerp(t), 0.0, 1.0, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _on_camera_pressed() -> void:
	AudioManager.play_click()
	_set_camera_only(not _board.is_camera_only())
	var on := _board.is_camera_only()
	_toasts.clear()  # Only the newest matters when it's tapped again and again.
	_toasts.show_toast(Loc.t("merge.camera"), Loc.t("merge.camera_on" if on else "merge.camera_off"), PixelIcons.get_icon("eye"), UITheme.BLUE, 2.0)


func _set_camera_only(on: bool) -> void:
	_board.set_camera_only(on)
	_refresh_camera_button()


func _refresh_camera_button() -> void:
	var on := _board.is_camera_only()
	var tint := Color.WHITE if on else UITheme.TEXT_DARK
	UITheme.style_chunky_button(_camera_button, UITheme.BLUE if on else UITheme.CARD_WHITE, UITheme.BLUE_SHADOW if on else UITheme.CARD_SHADOW, tint, 20, 21, false)
	UITheme.set_button_icon(_camera_button, "eye", 28.0, tint)


func _on_simplify_pressed() -> void:
	AudioManager.play_click()
	_board.set_simplify_mode(not _board.is_simplify_mode())
	_refresh_simplify_button(true)


func _fit_simplify_button() -> void:
	_simplify_button.custom_minimum_size.x = ceilf(_simplify_label.get_combined_minimum_size().x) + 126.0 if _simplify_label.visible else 116.0


func _refresh_simplify_button(animate: bool = false) -> void:
	if _simplify_button == null:
		return
	var on := _board != null and _board.is_simplify_mode()
	_simplify_label.text = Loc.t("merge.simplify")
	_simplify_button.tooltip_text = Loc.t("merge.simplify_hint")
	if on:
		UITheme.style_chunky_button(_simplify_button, UITheme.BLUE, UITheme.BLUE_SHADOW, Color.WHITE, 21, 22)
		_simplify_icon.modulate = Color.WHITE
		UITheme.style_label(_simplify_label, 21, Color.WHITE, true, 6, UITheme.BLUE_SHADOW.darkened(0.2))
	else:
		UITheme.style_chunky_button(_simplify_button, UITheme.CARD_WHITE, UITheme.CARD_SHADOW, UITheme.TEXT_DARK, 21, 22, false)
		_simplify_icon.modulate = UITheme.TEXT_MUTED
		UITheme.style_label(_simplify_label, 21, UITheme.TEXT_DARK, true)
		_simplify_label.add_theme_constant_override("outline_size", 0)
	var track_style := StyleBoxFlat.new()
	track_style.bg_color = UITheme.GREEN if on else Color("#C8D6E2")
	track_style.set_corner_radius_all(13)
	track_style.anti_aliasing = true
	_simplify_track.add_theme_stylebox_override("panel", track_style)
	var target_x := 23.0 if on else 3.0
	if is_instance_valid(_simplify_tween):
		_simplify_tween.kill()
	if animate and is_inside_tree():
		_simplify_tween = create_tween()
		_simplify_tween.tween_property(_simplify_knob, "position:x", target_x, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	else:
		_simplify_knob.position = Vector2(target_x, 3.0)
	_fit_simplify_button()


func _on_store_pressed() -> void:
	_store_modal.open()


# --- Settings ----------------------------------------------------------------------------------

## The Settings popup plus the popups it opens. Those are added after it so they draw on top.
func _build_settings() -> void:
	_settings_modal = SettingsModal.new()
	add_child(_settings_modal)
	_power_up_modal = PowerUpModal.new()
	add_child(_power_up_modal)
	_skin_modal = SkinModal.new()
	add_child(_skin_modal)
	_leaderboard_modal = LeaderboardModal.new()
	add_child(_leaderboard_modal)
	_language_modal = LanguageModal.new()
	add_child(_language_modal)
	_redeem_modal = RedeemModal.new()
	add_child(_redeem_modal)
	_settings_modal.redeem_pressed.connect(_redeem_modal.open)
	_settings_modal.go_home_pressed.connect(func() -> void: SceneManager.visit_showcase(false))
	_redeem_modal.redeemed.connect(func() -> void: SceneManager.visit_showcase(true))
	_settings_modal.language_pressed.connect(_language_modal.open)
	_settings_modal.skins_pressed.connect(_skin_modal.open)
	_settings_modal.leaderboard_pressed.connect(func() -> void: _leaderboard_modal.open())
	_settings_modal.power_ups_pressed.connect(_power_up_modal.open)
	_settings_modal.reset_confirmed.connect(_on_reset_confirmed)
	_settings_modal.finish_building_pressed.connect(_on_finish_building_pressed)
	_cloud_modal = CloudChoiceModal.new()
	_cloud_modal.z_index = 100  # Over the tutorial too.
	add_child(_cloud_modal)
	CloudSave.choice_needed.connect(_cloud_modal.open)
	CloudSave.restored.connect(_on_cloud_restored)
	FruitRegistry.skin_changed.connect(_on_skin_changed)


func _on_settings_pressed() -> void:
	if _board.is_expand_mode():
		_set_expand_mode(false)
	_settings_modal.open()


## Tester tool: every building site opens at once, with the usual celebration.
func _on_finish_building_pressed() -> void:
	_settings_modal.close()
	_board.finish_grand_buildings()


func _on_skin_changed(_skin_id: String) -> void:
	_power_up_modal.refresh_skin()


func _on_cloud_restored() -> void:
	_certificates_due = true
	_toasts.show_toast(Loc.t("cloud.restored"), Loc.t("cloud.restored_sub"), PixelIcons.get_icon("cloud"), UITheme.BLUE, 3.0, true)


## Confirmed in Settings: wipe everything and start over on a fresh island (tutorial included).
func _on_reset_confirmed() -> void:
	AudioManager.play_click()
	SaveManager.reset_progress()
	FruitRegistry.set_skin(SkinCatalog.DEFAULT_SKIN_ID)
	MergeTutorial.resume_step = -1
	SceneManager.forest_challenge = {}
	SceneManager.forest_result = {}
	SceneManager.selected_mode = GameMode.Mode.MERGE
	SceneManager.goto_scene_with_loading(SceneManager.HOME_SCENE, Loc.t("load.opening"))


func _on_banner_height_changed(_height_pixels: int) -> void:
	_layout()


func _on_language_changed(_code: String) -> void:
	_refresh_texts()
	_store_modal.refresh_language()
	_potion_modal.refresh_language()
	_box_modal.refresh_language()
	_juice_modal.refresh_language()
	_forest_modal.refresh_language()
	_grand_modal.refresh_language()
	_festival_modal.refresh_language()
	_harvest_modal.refresh_language()
	_resort_modal.refresh_language()
	_summer_modal.refresh_language()
	_empire_modal.refresh_language()
	_manor_modal.refresh_language()
	_castle_modal.refresh_language()
	_tournament_modal.refresh_language()
	_purgatory_modal.refresh_language()
	_welcome_modal.refresh_language()
	_goal_card.refresh()
	_level_badge.refresh()
	_level_modal.refresh_language()
	_certificate_modal.refresh_language()
	_book_modal.refresh_language()
	_missions_modal.refresh_language()
	_quick_modal.refresh_language()
	_settings_modal.refresh_language()
	_redeem_modal.refresh_language()
	_power_up_modal.refresh_language()
	_skin_modal.refresh_language()
	_leaderboard_modal.refresh_language()
	_cloud_modal.refresh_language()
	_language_modal.refresh_language()
	if is_instance_valid(_tutorial):
		_tutorial.refresh_language()
	_rebuild_plot_buttons()
	_layout()
