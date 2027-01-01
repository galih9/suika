class_name StoreModal
extends Control

## A shop: spend cash earned from mini-game runs on items for the Merge Mode island. There are two (see
## Economy.Shop): the Building Shop sells all that stands on the island, the Potion Shop the potions.
## Bought items go to the stash (SaveManager.get_stash); the player taps them there to put them
## on the island. Boxes aren't sold: they come from daily mission rewards.
## The Ruby Shop is a tab of the Potion Shop: what it sells is paid for with rubies.

signal closed
signal purchased(level: int)

const CARD_WIDTH := 620.0
const WIDE_CARD_WIDTH := 1200.0  # Two columns, on landscape screens.
const CARD_PADDING := 26.0
const TAB_GAP := 8.0
const TAB_PADDING := 8.0

var _dim: ColorRect
var _card: PanelContainer
var _title_label: Label
var _subtitle_label: Label
var _status_label: Label
var _cash_chip: CashChip
var _ruby_chip: CashChip  # In the place of the cash while the Ruby Shop is open.
var _done_button: Button
var _rows: Array[Dictionary] = []
var _row_of := {}  # Item id -> its row
var _shop := Economy.Shop.BUILDINGS
var _tab_buttons := {}  # Index in Economy.STORE_TABS -> Button, for this shop's tabs.
var _tab := 0
var _group_row: HFlowContainer  # Chips for the tab's groups (only tabs with "groups").
var _group_buttons: Array[Button] = []
var _group := 0
var _scroll: TouchScroll
var _list: GridContainer
var _center: PopupCenter
var _is_open: bool = false


func _init(shop: Economy.Shop = Economy.Shop.BUILDINGS) -> void:
	_shop = shop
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
	SaveManager.cash_changed.connect(_on_wallet_changed)
	SaveManager.rubies_changed.connect(_on_wallet_changed)
	SaveManager.merge_items_changed.connect(_on_island_changed)
	SaveManager.xp_changed.connect(_on_island_changed)


func _exit_tree() -> void:
	if SaveManager.cash_changed.is_connected(_on_wallet_changed):
		SaveManager.cash_changed.disconnect(_on_wallet_changed)
	if SaveManager.rubies_changed.is_connected(_on_wallet_changed):
		SaveManager.rubies_changed.disconnect(_on_wallet_changed)
	if SaveManager.merge_items_changed.is_connected(_on_island_changed):
		SaveManager.merge_items_changed.disconnect(_on_island_changed)
	if SaveManager.xp_changed.is_connected(_on_island_changed):
		SaveManager.xp_changed.disconnect(_on_island_changed)


func _build() -> void:
	_dim = ColorRect.new()
	_dim.color = Color(0.1, 0.16, 0.3, 0.6)
	_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dim.gui_input.connect(_on_dim_input)
	add_child(_dim)

	var center := PopupCenter.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	_center = center

	_card = PanelContainer.new()
	_card.custom_minimum_size = Vector2(CARD_WIDTH, 0)
	_card.add_theme_stylebox_override("panel", UITheme.make_card_style(UITheme.CARD_WHITE, UITheme.CARD_SHADOW, 34, int(CARD_PADDING), 24, 9))
	center.add_child(_card)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	_card.add_child(col)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	col.add_child(header)
	var potions := _shop == Economy.Shop.POTIONS
	var cart := PixelIcons.make_rect("potion" if potions else "cart", 40.0, UITheme.PURPLE_SHADOW if potions else UITheme.GREEN_SHADOW)
	cart.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	header.add_child(cart)
	_title_label = UITheme.make_label(title_text(_shop), 40, UITheme.TEXT_DARK, true)
	_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	header.add_child(_title_label)
	_cash_chip = CashChip.new()
	_cash_chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(_cash_chip)
	_ruby_chip = CashChip.new()
	_ruby_chip.rubies = true
	_ruby_chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(_ruby_chip)
	var close_btn := UITheme.make_icon_button("close", UITheme.CARD_WHITE, UITheme.CARD_SHADOW, UITheme.TEXT_MUTED, 60.0, 26.0)
	close_btn.pressed.connect(close)
	header.add_child(close_btn)

	_subtitle_label = UITheme.make_label("", 20, UITheme.TEXT_MUTED)
	_subtitle_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_subtitle_label.custom_minimum_size = Vector2(560, 0)
	col.add_child(_subtitle_label)

	# Tabs (see Economy.STORE_TABS), then the selected tab's rows, which scroll.
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", int(TAB_GAP))
	col.add_child(tabs)
	_tab_buttons.clear()
	for i in Economy.tabs_of(_shop):
		var tb := Button.new()
		tb.custom_minimum_size = Vector2(0.0, 60.0)
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tb.focus_mode = Control.FOCUS_NONE
		tb.clip_text = true
		tb.pressed.connect(func() -> void:
			AudioManager.play_click()
			select_tab(i)
		)
		(col if _is_ruby_tab(i) else tabs).add_child(tb)
		_tab_buttons[i] = tb
	_group_row = HFlowContainer.new()  # Wraps onto a second line when they don't fit on one.
	_group_row.add_theme_constant_override("h_separation", 6)
	_group_row.add_theme_constant_override("v_separation", 6)
	col.add_child(_group_row)
	_scroll = TouchScroll.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.custom_minimum_size = Vector2(0.0, 520.0)
	col.add_child(_scroll)
	_list = GridContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("h_separation", 12)
	_list.add_theme_constant_override("v_separation", 10)
	_scroll.add_child(_list)
	_rows.clear()
	_row_of.clear()
	for i in Economy.tabs_of(_shop):
		for item_id in Economy.STORE_TABS[i]["items"]:
			var row := _make_row(item_id)
			_list.add_child(row["panel"])
			_rows.append(row)
			_row_of[item_id] = row
	select_tab(Economy.tabs_of(_shop)[0])

	_status_label = UITheme.make_label("", 20, UITheme.TEXT_MUTED, true)
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_label.custom_minimum_size = Vector2(560, 0)
	col.add_child(_status_label)

	_done_button = Button.new()
	_done_button.custom_minimum_size = Vector2(0, 80)
	_done_button.focus_mode = Control.FOCUS_NONE
	UITheme.style_primary_button(_done_button, 28, 32)
	_done_button.text = Loc.t("skin.done")
	_done_button.pressed.connect(close)
	col.add_child(_done_button)

	_refresh_rows()
	_fit_width()
	resized.connect(_fit_width)


func _card_width() -> float:
	return WIDE_CARD_WIDTH if WideLayout.is_wide(get_viewport()) else CARD_WIDTH


## One column of items on an upright screen, two on a wide one.
func _fit_width() -> void:
	if not is_inside_tree() or _card.custom_minimum_size.x == _card_width():
		return
	_card.custom_minimum_size.x = _card_width()
	_list.columns = 2 if _card_width() > CARD_WIDTH else 1
	_card.reset_size()
	select_tab(_tab, _group)  # The tabs' texts have more or less room now.


## Keeps the card off the bottom of a wide screen, for the walkthrough's own card.
func set_bottom_room(room: float) -> void:
	_center.bottom_room = room


func _make_row(level: int) -> Dictionary:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	panel.add_child(row)

	var icon := TextureRect.new()
	icon.texture = MergeBoard.item_texture(level)
	icon.custom_minimum_size = Vector2(80.0, 100.0)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(icon)

	var text_col := VBoxContainer.new()
	text_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_col.alignment = BoxContainer.ALIGNMENT_CENTER
	text_col.add_theme_constant_override("separation", 0)
	row.add_child(text_col)
	var name_lbl := UITheme.make_label(Loc.t(MergeBoard.item_name_key(level)), 26, UITheme.TEXT_DARK, true)
	name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART  # Long names must not widen the card.
	text_col.add_child(name_lbl)
	var level_lbl := UITheme.make_label(_row_detail(level), 18, UITheme.TEXT_MUTED)
	level_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_col.add_child(level_lbl)

	var buy := Button.new()
	buy.custom_minimum_size = Vector2(170.0, 72.0)
	buy.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	buy.focus_mode = Control.FOCUS_NONE
	buy.pressed.connect(_on_buy_pressed.bind(level))
	row.add_child(buy)

	var r := {"panel": panel, "icon": icon, "name": name_lbl, "level": level_lbl, "buy": buy, "lvl": level, "locked": not Levels.is_open(level)}
	_style_row(r)
	return r


## An item whose level hasn't come yet (see Levels) is dimmed, with that level in the place of its price.
func _style_row(r: Dictionary) -> void:
	var locked: bool = r["locked"]
	var buy: Button = r["buy"]
	(r["panel"] as Control).add_theme_stylebox_override("panel", UITheme.make_chunky_style(Color("#ECEFF2") if locked else Color("#F4FAFD"), Color("#D3E6EE"), 24, false, 16, 10))
	(r["icon"] as Control).modulate = Color(0.45, 0.48, 0.55, 0.75) if locked else Color.WHITE
	(r["name"] as Control).add_theme_color_override("font_color", UITheme.TEXT_MUTED if locked else UITheme.TEXT_DARK)
	if locked:
		UITheme.style_secondary_button(buy, 28, 24)
	elif Economy.costs_rubies(r["lvl"]):
		UITheme.style_chunky_button(buy, UITheme.RUBY, UITheme.RUBY_SHADOW, Color.WHITE, 28, 24)
	else:
		UITheme.style_chunky_button(buy, UITheme.GOLD, UITheme.GOLD_SHADOW, Color.WHITE, 28, 24)


func _refresh_rows() -> void:
	for r in _rows:
		var level: int = r["lvl"]
		var price := Economy.item_price(level)
		var rubies := Economy.costs_rubies(level)
		var buy: Button = r["buy"]
		var locked := not Levels.is_open(level)
		if locked != bool(r["locked"]):
			r["locked"] = locked
			_style_row(r)
		(r["name"] as Label).text = Loc.t(MergeBoard.item_name_key(level))
		(r["level"] as Label).text = _row_detail(level)
		if locked:
			UITheme.set_button_content(buy, "lock", Loc.t("store.level", [Levels.level_for(level)]), 22, UITheme.TEXT_MUTED, Color(0, 0, 0, 0), 24.0)
			buy.disabled = false  # A tap says what the lock is about.
			continue
		UITheme.set_button_content(buy, "ruby" if rubies else "coin", UITheme.format_number(price), 28, Color.WHITE, (UITheme.RUBY_SHADOW if rubies else UITheme.GOLD_SHADOW).darkened(0.2), 28.0)
		buy.disabled = (SaveManager.get_rubies() if rubies else SaveManager.get_cash()) < price


## Second line of a row: what the item does, or its level for items that merge.
static func _row_detail(level: int) -> String:
	if MergeBoard.is_grand(level):
		return Loc.t("store.desc_%d" % level) + "\n" + Loc.t("cert.prize", [Certificates.describe(level)])
	if Economy.DECOR_BEAUTY.has(level):
		return Loc.t("store.desc_%d" % level) + " · " + Loc.t("beauty.deco", [int(Economy.DECOR_BEAUTY[level])])
	if Economy.ITEM_PRICES.has(level) or Economy.costs_rubies(level):
		return Loc.t("store.desc_%d" % level)
	return Loc.t("store.level", [MergeBoard.tier_of(level) + 1])


## Every customer that pays comes by here, so this only looks at what can be bought now. The rest of the rows
## doesn't depend on the wallet.
func _on_wallet_changed(_amount: int) -> void:
	for r in _rows:
		if r["locked"]:
			continue
		var level: int = r["lvl"]
		(r["buy"] as Button).disabled = (SaveManager.get_rubies() if Economy.costs_rubies(level) else SaveManager.get_cash()) < Economy.item_price(level)


## A closed shop brings its rows up to date when it opens.
func _on_island_changed() -> void:
	if _is_open:
		_refresh_rows()


func _on_buy_pressed(level: int) -> void:
	if not Levels.is_open(level):
		_set_status(Loc.t("level.opens_at", [Levels.level_for(level)]), UITheme.TEXT_DARK)
		AudioManager.play_pop(0.6)
		return
	var price := Economy.item_price(level)
	var rubies := Economy.costs_rubies(level)
	if not (SaveManager.spend_rubies(price) if rubies else SaveManager.spend_cash(price)):
		_set_status(Loc.t("store.not_enough_rubies" if rubies else "store.not_enough"), UITheme.DANGER_SHADOW)
		AudioManager.play_pop(0.6)
		return
	var tab := Economy.store_tab_of(level)
	if tab >= 0 and Economy.STORE_TABS[tab]["key"] in ["store.tab_decoration", "store.tab_lands"]:
		SaveManager.advance_achievement(Achievements.PERFECTIONIST, 1, false)
	SaveManager.add_to_stash(level)
	Levels.note_bought(level)
	AudioManager.play_unlock()
	_set_status(Loc.t("store.to_stash", [Loc.t(MergeBoard.item_name_key(level))]), UITheme.GREEN_SHADOW)
	var burst := PixelBurst.new()
	burst.color = UITheme.RUBY if rubies else UITheme.GOLD
	burst.position = get_buy_button(level).get_global_rect().get_center() - get_global_rect().position
	add_child(burst)
	purchased.emit(level)


## Shows one tab's items (an index in Economy.STORE_TABS). A tab of the other shop is ignored.
func select_tab(index: int, group: int = 0) -> void:
	if not _tab_buttons.has(index):
		return
	_tab = index
	var shown: Array = Economy.STORE_TABS[_tab]["items"]
	var groups: Array = Economy.STORE_TABS[_tab].get("groups", [])
	_group = clampi(group, 0, maxi(groups.size() - 1, 0))
	if not groups.is_empty():
		shown = groups[_group]["items"]
	_build_group_chips(groups)
	for item_id in _row_of.keys():
		(_row_of[item_id]["panel"] as Control).visible = shown.has(item_id)
	_cash_chip.visible = not _is_ruby_tab(_tab)
	_ruby_chip.visible = _is_ruby_tab(_tab)
	_refresh_subtitle()
	var font_size := _tab_font_size()
	for i in _tab_buttons:
		var tb: Button = _tab_buttons[i]
		if _is_ruby_tab(i):
			_style_ruby_tab(tb, i == _tab)
			continue
		tb.remove_theme_constant_override("outline_size")  # Left over from when it was selected.
		if i == _tab:
			UITheme.style_blue_button(tb, 22, font_size)
		else:
			UITheme.style_secondary_button(tb, 22, font_size)
		for state in ["normal", "hover", "pressed"]:
			var box := tb.get_theme_stylebox(state)
			box.content_margin_left = TAB_PADDING
			box.content_margin_right = TAB_PADDING
		tb.text = Loc.t(Economy.STORE_TABS[i]["key"])
	if _scroll != null:
		_scroll.scroll_vertical = 0


static func _is_ruby_tab(index: int) -> bool:
	return bool(Economy.STORE_TABS[index].get("rubies", false))


## The Ruby Shop's tab: a wide button in ruby red, pale while another tab is open.
func _style_ruby_tab(tb: Button, selected: bool) -> void:
	var text := Loc.t("store.tab_ruby")
	if selected:
		UITheme.style_chunky_button(tb, UITheme.RUBY, UITheme.RUBY_SHADOW, Color.WHITE, 22, 24)
		UITheme.set_button_content(tb, "ruby", text, 24, Color.WHITE, UITheme.RUBY_SHADOW.darkened(0.2), 28.0)
	else:
		UITheme.style_chunky_button(tb, Color("#FFE3E8"), Color("#F0AEBB"), UITheme.RUBY_SHADOW, 22, 24)
		UITheme.set_button_content(tb, "ruby", text, 24, UITheme.RUBY_SHADOW, Color(0, 0, 0, 0), 28.0)


func _refresh_subtitle() -> void:
	_subtitle_label.text = Loc.t("store.ruby_subtitle" if _is_ruby_tab(_tab) else "store.potion_subtitle" if _shop == Economy.Shop.POTIONS else "store.subtitle")


static func title_text(shop: int) -> String:
	return Loc.t("store.potion_title" if shop == Economy.Shop.POTIONS else "store.title")


## The biggest size at which the name of every tab in the row fits on its button, in the current language.
func _tab_font_size() -> int:
	var in_row := _tab_buttons.keys().filter(func(i: int) -> bool: return not _is_ruby_tab(i))
	var count := in_row.size()
	var room := (_card_width() - 2.0 * CARD_PADDING - TAB_GAP * float(count - 1)) / float(count) - 2.0 * TAB_PADDING
	var font := UITheme.get_font(true)
	for font_size in range(22, 13, -1):
		var fits := true
		for i in in_row:
			fits = fits and font.get_string_size(Loc.t(Economy.STORE_TABS[i]["key"]), HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_size).x <= room
		if fits:
			return font_size
	return 13


func get_tab() -> int:
	return _tab


func get_group() -> int:
	return _group


func _build_group_chips(groups: Array) -> void:
	if _group_row == null:
		return
	for b in _group_buttons:
		b.queue_free()
	_group_buttons.clear()
	_group_row.visible = not groups.is_empty()
	for g in range(groups.size()):
		var chip := Button.new()
		chip.custom_minimum_size = Vector2(150.0, 48.0)
		chip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		chip.focus_mode = Control.FOCUS_NONE
		chip.clip_text = true
		if g == _group:
			UITheme.style_chunky_button(chip, UITheme.GREEN, UITheme.GREEN_SHADOW, Color.WHITE, 18, 18)
		else:
			UITheme.style_secondary_button(chip, 18, 18)
		chip.text = Loc.t(groups[g]["key"])
		var tab := _tab
		chip.pressed.connect(func() -> void:
			AudioManager.play_click()
			select_tab(tab, g)
		)
		_group_row.add_child(chip)
		_group_buttons.append(chip)


## Switches to the item's tab and scrolls its row into view.
func focus_item(item_id: int) -> void:
	if not _row_of.has(item_id):
		return
	var tab := Economy.store_tab_of(item_id)
	var group := 0
	var groups: Array = Economy.STORE_TABS[tab].get("groups", [])
	for g in range(groups.size()):
		if (groups[g]["items"] as Array).has(item_id):
			group = g
	if tab != _tab or group != _group:
		select_tab(tab, group)
	await get_tree().process_frame
	if is_instance_valid(_scroll):
		_scroll.ensure_control_visible(_row_of[item_id]["panel"])


## The Done button (the tutorial points at it to close the Store).
func get_done_button() -> Button:
	return _done_button


## The Buy button of an item's row (the tutorial points at it).
func get_buy_button(item_id: int) -> Button:
	return _row_of[item_id]["buy"] if _row_of.has(item_id) else null


func _set_status(text: String, color: Color = UITheme.TEXT_MUTED) -> void:
	_status_label.text = text
	_status_label.add_theme_color_override("font_color", color)
	_status_label.visible = not text.is_empty()


func refresh_language() -> void:
	_title_label.text = title_text(_shop)
	_done_button.text = Loc.t("skin.done")
	select_tab(_tab, _group)
	_refresh_rows()


func open() -> void:
	if _is_open:
		return
	_is_open = true
	_set_status("")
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
	tw.tween_property(_card, "scale", Vector2(0.9, 0.9), 0.12)
	tw.chain().tween_callback(func() -> void:
		visible = false
		closed.emit()
	)


func is_open() -> bool:
	return _is_open


func _on_dim_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			close()
