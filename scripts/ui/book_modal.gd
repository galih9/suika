class_name BookModal
extends Control

## The player's collection book. Three bookmarks divide it: the achievements (see Achievements), the certificates
## (see Certificates) and every building there is, those not built yet as a dark shape (see BuildingBook).
## Upright screens show one page at a time, wide ones two. Pages turn with the arrows or a swipe; a tap on a
## building says how to get it.

enum Tab { ACHIEVEMENTS, CERTIFICATES, BUILDINGS }
const TAB_KEYS: Array[String] = ["book.achievements", "cert.all", "store.nav_buildings"]
const TAB_ICONS: Array[String] = ["trophy", "medal", "home"]
const RIBBONS: Array[Texture2D] = [preload("res://assets/book/ribbon_0.png"), preload("res://assets/book/ribbon_1.png"), preload("res://assets/book/ribbon_2.png")]
const RIBBON := Vector2(168.0, 112.0)
const RIBBON_GAP := 8.0
const RIBBON_TEXT := 54.0  # The part of a bookmark that always sticks out of the book.
const RIBBON_RISE := 8.0  # The open one sticks out this much more, and hangs over the page.

const COVER := preload("res://assets/book/cover.png")
const PAGE_LEFT := preload("res://assets/book/page_left.png")
const PAGE_RIGHT := preload("res://assets/book/page_right.png")
const PAGE := Vector2(612.0, 1010.0)
const BORDER := 20.0  # How far the cover shows round the pages.
const TOP := RIBBON_TEXT + RIBBON_RISE  # Room for the bookmarks over the book.
const FOOTER := 92.0  # Kept free at the foot of a page, for the arrows.

const COLUMNS := 3
const ROWS := 5  # Of buildings on a page.
const CELL := Vector2(168.0, 146.0)
const NAME_HEIGHT := 42.0  # For a name of up to three lines.
const NAME_SPACING := -3
const NOT_BUILT := Color(0.0, 0.0, 0.0, 0.26)
const BLANKS := 4  # Empty places for achievements still to come.

const INK := Color("#5B3A1A")
const INK_SOFT := Color("#96703F")
const FRAME := Color("#EBCB84")
const FRAME_EMPTY := Color("#E6D9B8")
const TURN_TIME := 0.16
const SWIPE := 70.0
const TAP_SLACK := 16.0

var _dim: ColorRect
var _center: PopupCenter
var _book: Control
var _cover: Panel
var _ribbons: Array[Button] = []
var _close_button: Button
var _holder: Control  # The pages.
var _prev_button: Button
var _next_button: Button
var _foot_label: Label  # The page number, or about the building that was tapped.
var _tab := Tab.BUILDINGS
var _spread := 0  # Which page is open, or which two.
var _pages: Array[Control] = []
var _cells := {}  # Item id -> its place on the open pages.
var _specs: Array = []  # What is on each page of this bookmark.
var _picked := -1
var _press := Vector2.INF
var _turning: Tween
var _wide := false
var _is_open := false


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_dim = ColorRect.new()
	_dim.color = Color(0.1, 0.16, 0.3, 0.6)
	_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dim.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and (event as InputEventMouseButton).pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			close()
	)
	add_child(_dim)
	_center = PopupCenter.new()
	_center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_center)
	_book = Control.new()
	_book.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_center.add_child(_book)

	_cover = Panel.new()
	_cover.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_cover.add_theme_stylebox_override("panel", _nine_patch(COVER, 48.0))
	_book.add_child(_cover)
	_holder = Control.new()
	_holder.gui_input.connect(_on_page_input)
	_book.add_child(_holder)
	for tab in range(Tab.size()):
		_ribbons.append(_make_ribbon(tab))
	_close_button = UITheme.make_icon_button("close", UITheme.CARD_WHITE, UITheme.CARD_SHADOW, UITheme.TEXT_MUTED, 56.0, 26.0)
	_close_button.pressed.connect(close)
	_book.add_child(_close_button)

	_prev_button = UITheme.make_icon_button("arrow_left", Color("#F0B02C"), Color("#B9791A"), INK, 64.0, 30.0)
	_prev_button.pressed.connect(turn.bind(-1))
	_book.add_child(_prev_button)
	_next_button = UITheme.make_icon_button("arrow_right", Color("#F0B02C"), Color("#B9791A"), INK, 64.0, 30.0)
	_next_button.pressed.connect(turn.bind(1))
	_book.add_child(_next_button)
	_foot_label = UITheme.make_label("", 22, INK_SOFT, true)
	_foot_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_foot_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_foot_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_foot_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_book.add_child(_foot_label)
	get_viewport().size_changed.connect(_on_screen_changed)


static func _nine_patch(tex: Texture2D, corner: float) -> StyleBoxTexture:
	var style := StyleBoxTexture.new()
	style.texture = tex
	style.set_texture_margin_all(corner)
	return style


func _make_ribbon(tab: int) -> Button:
	var ribbon := Button.new()
	ribbon.size = RIBBON
	ribbon.focus_mode = Control.FOCUS_NONE
	ribbon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for state in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		ribbon.add_theme_stylebox_override(state, _nine_patch(RIBBONS[tab], 0.0))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 5)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.position = Vector2(0.0, 4.0)
	row.size = Vector2(RIBBON.x, RIBBON_TEXT - 4.0)
	ribbon.add_child(row)
	var icon := PixelIcons.make_rect(TAB_ICONS[tab], 22.0, Color.WHITE)
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(icon)
	var label := UITheme.make_label("", 18, Color.WHITE, true)
	label.name = "Text"
	label.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(label)
	ribbon.pressed.connect(func() -> void:
		AudioManager.play_click()
		show_tab(tab)
	)
	_book.add_child(ribbon)
	return ribbon


# --- Laying it out -----------------------------------------------------------------------------

func _pages_shown() -> int:
	return 2 if _wide else 1


func _layout_book() -> void:
	_wide = WideLayout.is_wide(get_viewport())
	var width := PAGE.x * _pages_shown() + 2.0 * BORDER
	_book.custom_minimum_size = Vector2(width, TOP + PAGE.y + 2.0 * BORDER)
	_cover.position = Vector2(0.0, TOP)
	_cover.size = Vector2(width, PAGE.y + 2.0 * BORDER)
	_holder.position = Vector2(BORDER, TOP + BORDER)
	_holder.size = Vector2(PAGE.x * _pages_shown(), PAGE.y)
	_close_button.position = Vector2(width - 60.0, -2.0)
	var foot := TOP + BORDER + PAGE.y - FOOTER
	_prev_button.position = Vector2(BORDER + 34.0, foot)
	_next_button.position = Vector2(width - BORDER - 34.0 - 64.0, foot)
	_foot_label.position = Vector2(width - BORDER - PAGE.x + 106.0, foot)
	_foot_label.size = Vector2(PAGE.x - 212.0, 64.0)


func _place_ribbons() -> void:
	for tab in range(_ribbons.size()):
		var open_one := tab == _tab
		_ribbons[tab].position = Vector2(28.0 + (RIBBON.x + RIBBON_GAP) * tab, 0.0 if open_one else RIBBON_RISE)
		_book.move_child(_ribbons[tab], 0)  # Behind the book.
		_ribbons[tab].modulate = Color.WHITE if open_one else Color(0.86, 0.86, 0.9)
		var label := _ribbons[tab].find_child("Text", true, false) as Label
		label.text = Loc.t(TAB_KEYS[tab])
		var font := UITheme.get_font(true)
		var font_size := 20
		while font_size > 11 and font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_size).x > RIBBON.x - 66.0:
			font_size -= 1
		label.add_theme_font_size_override("font_size", font_size)
	_book.move_child(_ribbons[_tab], _holder.get_index())  # On the page.


func _on_screen_changed() -> void:
	if _is_open and _wide != WideLayout.is_wide(get_viewport()):
		var first := _spread * _pages_shown()
		_layout_book()
		show_tab(_tab, first / _pages_shown())


func refresh_language() -> void:
	if _is_open:
		show_tab(_tab, _spread)


## Opens the book at a bookmark.
func show_tab(tab: int, spread: int = 0) -> void:
	_tab = tab as Tab
	_specs = _make_specs()
	_spread = clampi(spread, 0, spread_count() - 1)
	_place_ribbons()
	_stop_turning()
	_fill()


func get_tab() -> int:
	return _tab


func spread_count() -> int:
	return maxi(ceili(_specs.size() / float(_pages_shown())), 1)


## Turns this many pages on (or back), if there are any.
func turn(by: int) -> void:
	var to := clampi(_spread + by, 0, spread_count() - 1)
	if to == _spread:
		return
	AudioManager.play_click()
	_stop_turning()
	var old := _pages.duplicate()
	_pages.clear()
	_spread = to
	_fill()
	_animate_turn(old, signi(by))


## The page that turns folds up to the spine; with two pages it comes down again on the other side.
func _animate_turn(old: Array, direction: int) -> void:
	_turning = create_tween()
	var falls: Control  # The new page that comes into sight.
	var folds: Control  # The old page that goes.
	if _wide:
		folds = old[1 if direction > 0 else 0]
		falls = _pages[0 if direction > 0 else 1]
		_holder.move_child(falls, -1)
		_holder.move_child(old[0 if direction > 0 else 1], falls.get_index())
	elif direction > 0:
		folds = old[0]
	else:
		falls = _pages[0]
	if falls != null:
		_holder.move_child(falls, -1)
		falls.scale.x = 0.0
	if folds != null:
		_holder.move_child(folds, -1)
		_turning.tween_property(folds, "scale:x", 0.0, TURN_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	if falls != null:
		_turning.tween_property(falls, "scale:x", 1.0, TURN_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_turning.tween_callback(_stop_turning)


## Every page that isn't open anymore goes, and the open ones lie flat.
func _stop_turning() -> void:
	if _turning != null:
		_turning.kill()
		_turning = null
	for page in _holder.get_children():
		if _pages.has(page):
			(page as Control).scale = Vector2.ONE
		else:
			_holder.remove_child(page)
			page.queue_free()


func _fill() -> void:
	for page in _pages:
		_holder.remove_child(page)
		page.queue_free()
	_pages.clear()
	_cells.clear()
	_picked = -1
	for i in range(_pages_shown()):
		var at := _spread * _pages_shown() + i
		var page := _make_page(_wide and i == 0, _specs[at] if at < _specs.size() else {}, at == 0)
		page.position = Vector2(PAGE.x * i, 0.0)
		_holder.add_child(page)
		_pages.append(page)
	_refresh_foot()


func _refresh_foot() -> void:
	_prev_button.visible = spread_count() > 1
	_next_button.visible = spread_count() > 1
	_prev_button.disabled = _spread == 0
	_next_button.disabled = _spread == spread_count() - 1
	_prev_button.modulate.a = 0.4 if _prev_button.disabled else 1.0
	_next_button.modulate.a = 0.4 if _next_button.disabled else 1.0
	_foot_label.visible = spread_count() > 1 or _picked >= 0
	_foot_label.text = "%d / %d" % [_spread + 1, spread_count()] if _picked < 0 else "%s\n%s" % [Loc.t(MergeBoard.item_name_key(_picked)), BuildingBook.describe(_picked)]
	_foot_label.add_theme_font_size_override("font_size", 22 if _picked < 0 else 19)
	_foot_label.add_theme_color_override("font_color", INK_SOFT if _picked < 0 else INK)
	_foot_label.add_theme_constant_override("line_spacing", -2)


# --- What is on the pages ----------------------------------------------------------------------

## One entry for each page: {"rows": what is on it from top to bottom}. A row is the key of a heading, a list of
## item ids, an achievement (or {} for an empty place), or the building of a certificate.
func _make_specs() -> Array:
	match _tab:
		Tab.ACHIEVEMENTS:
			var rows: Array = Achievements.ALL.duplicate()
			while rows.size() < BLANKS + 1 or rows.size() % (BLANKS + 1) != 0:
				rows.append({})
			return _chunk(rows, BLANKS + 1)
		Tab.CERTIFICATES:
			return _chunk(Certificates.buildings(), 3 if _wide else 6)
	var out: Array = []
	var page: Array = []
	var used := 0
	var sections := BuildingBook.sections()
	for i in range(sections.size()):
		var rows := _building_rows(sections[i])
		# A section stays in one piece if it fits on a page.
		if used > 0 and used + rows.size() > ROWS:
			out.append({"rows": page})
			page = []
			used = 0
		page.append(BuildingBook.SECTIONS[i])
		for row: Array in rows:
			if used == ROWS:
				out.append({"rows": page})
				page = [BuildingBook.SECTIONS[i]]
				used = 0
			page.append(row)
			used += 1
	out.append({"rows": page})
	return out


static func _chunk(rows: Array, size: int) -> Array:
	var out: Array = []
	for i in range(0, rows.size(), size):
		out.append({"rows": rows.slice(i, i + size)})
	return out


## A building that merges has rows of its own; those with one level stand next to each other.
static func _building_rows(lines: Array) -> Array:
	var out: Array = []
	var singles: Array = []
	for line: Array in lines:
		if line.size() == 1:
			singles.append_array(line)
			continue
		for i in range(0, line.size(), COLUMNS):
			out.append(line.slice(i, i + COLUMNS))
	for i in range(0, singles.size(), COLUMNS):
		out.append(singles.slice(i, i + COLUMNS))
	return out


func _count_text() -> String:
	match _tab:
		Tab.ACHIEVEMENTS:
			return "%d/%d" % [Achievements.done_count(), Achievements.ALL.size()]
		Tab.CERTIFICATES:
			return "%d/%d" % [SaveManager.get_certificates().size(), Certificates.ALL.size()]
	return "%d/%d" % [BuildingBook.built_count(), BuildingBook.total()]


func _make_page(left: bool, spec: Dictionary, first: bool) -> Control:
	var page := PanelContainer.new()
	page.size = PAGE
	page.pivot_offset = Vector2(PAGE.x if left else 0.0, 0.0)  # It turns at the spine.
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var style := _nine_patch(PAGE_LEFT if left else PAGE_RIGHT, 32.0)
	style.content_margin_left = 40.0
	style.content_margin_right = 40.0
	style.content_margin_top = 44.0
	style.content_margin_bottom = FOOTER + 6.0
	page.add_theme_stylebox_override("panel", style)
	var col := VBoxContainer.new()
	col.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_theme_constant_override("separation", 4 if _tab == Tab.BUILDINGS else 12)
	page.add_child(col)
	if spec.is_empty():
		return page

	var header := HBoxContainer.new()
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.custom_minimum_size.y = 44.0
	col.add_child(header)
	if first or not _wide:
		var title := UITheme.make_label(Loc.t(TAB_KEYS[_tab]), 32, INK, true)
		title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		header.add_child(title)
		header.add_child(UITheme.make_label(_count_text(), 30, UITheme.GOLD_SHADOW.darkened(0.1), true))
	if _tab == Tab.CERTIFICATES and first:
		_add_text(col, Loc.t("cert.intro"), 18, INK_SOFT)
	for row: Variant in spec["rows"]:
		if row is String:
			_add_text(col, Loc.t(row), 20, INK_SOFT)
		elif row is Array:
			col.add_child(_make_building_row(row))
		elif row is Dictionary:
			col.add_child(_make_achievement(row))
		else:
			col.add_child(_make_certificate(row))
	return page


static func _add_text(parent: Control, text: String, font_size: int, color: Color) -> Label:
	var label := UITheme.make_label(text, font_size, color, true)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	return label


static func _frame_style(full: bool, picked: bool = false) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#FFFFFF") if full else Color("#F6EBCB")
	style.border_color = UITheme.GOLD_SHADOW if picked else FRAME if full else FRAME_EMPTY
	style.set_border_width_all(4 if picked else 3)
	style.set_corner_radius_all(12)
	style.set_content_margin_all(6.0)
	return style


func _make_building_row(ids: Array) -> Control:
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 12)
	for id: int in ids:
		var built := BuildingBook.has(id)
		var cell := PanelContainer.new()
		cell.custom_minimum_size = CELL
		cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell.add_theme_stylebox_override("panel", _frame_style(built))
		row.add_child(cell)
		_cells[id] = cell
		var col := VBoxContainer.new()
		col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.add_theme_constant_override("separation", 0)
		cell.add_child(col)
		var pic := CertificateModal.picture(MergeBoard.item_texture(id), Vector2(0.0, 88.0))
		pic.size_flags_vertical = Control.SIZE_EXPAND_FILL
		if pic.texture.get_height() > 130:
			pic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR  # Made smaller, so it would lose lines.
		pic.modulate = Color.WHITE if built else NOT_BUILT
		col.add_child(pic)
		var label := _add_text(col, Loc.t(MergeBoard.item_name_key(id)), _name_size(Loc.t(MergeBoard.item_name_key(id))), INK if built else INK_SOFT)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.custom_minimum_size = Vector2(0.0, NAME_HEIGHT)
		label.clip_text = true
		label.add_theme_constant_override("line_spacing", NAME_SPACING)
	return row


## The biggest size at which a building's name fits under its picture.
static func _name_size(text: String) -> int:
	var font := UITheme.get_font(true)
	var font_size := 16
	while font_size > 10:
		var height := font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, CELL.x - 20.0, font_size).y
		var lines := maxi(roundi(height / font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_size).y), 1)
		# A label makes its lines as tall as the tallest fallback font, and every system has other ones.
		if lines * font.get_height(font_size) + NAME_SPACING * (lines - 1) <= NAME_HEIGHT:
			break
		font_size -= 1
	return font_size


## A wide frame with a picture on the left. Returns where its texts go.
static func _make_entry(full: bool, pic: Control) -> Array[Control]:
	var panel := PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", _frame_style(full))
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 16)
	panel.add_child(row)
	var space := Control.new()
	space.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(space)
	if pic != null:
		pic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(pic)
	var texts := VBoxContainer.new()
	texts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	texts.alignment = BoxContainer.ALIGNMENT_CENTER
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texts.add_theme_constant_override("separation", 2)
	row.add_child(texts)
	return [panel, texts]


func _make_achievement(a: Dictionary) -> Control:
	if a.is_empty():
		return _make_entry(false, null)[0]
	var done := Achievements.is_done(a)
	var needed := int(a["needed"])
	var count := mini(Achievements.count_of(a["id"]), needed)
	var pic := CertificateModal.picture(a["picture"], Vector2(104.0, 104.0))
	pic.modulate = Color.WHITE if done else NOT_BUILT
	var entry := _make_entry(done, pic)
	_add_text(entry[1], Loc.t(a["name"]), 27, INK if done else INK_SOFT)
	_add_text(entry[1], Loc.t(a["text"], [needed]), 19, INK_SOFT)
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 12)
	entry[1].add_child(row)
	var bar := ProgressBar.new()
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.show_percentage = false
	bar.max_value = needed
	bar.value = count
	bar.custom_minimum_size = Vector2(0.0, 20.0)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	for part in [["background", FRAME_EMPTY], ["fill", UITheme.GREEN if done else UITheme.GOLD]]:
		var style := StyleBoxFlat.new()
		style.bg_color = part[1]
		style.set_corner_radius_all(10)
		bar.add_theme_stylebox_override(part[0], style)
	row.add_child(bar)
	row.add_child(UITheme.make_label("%d/%d" % [count, needed], 20, INK if done else INK_SOFT, true))
	return entry[0]


func _make_certificate(building: int) -> Control:
	var earned := Certificates.has(building)
	var medal := CertificateModal.make_medal(3.0 if _wide else 2.0)
	medal.texture = Certificates.medal(building)
	medal.modulate = Color.WHITE if earned else NOT_BUILT
	var entry := _make_entry(earned, medal)
	_add_text(entry[1], Loc.t(MergeBoard.item_name_key(building)), 25, INK if earned else INK_SOFT)
	_add_text(entry[1], Certificates.describe(building), 19, UITheme.GREEN_SHADOW.darkened(0.15) if earned else INK_SOFT)
	return entry[0]


# --- Touch -------------------------------------------------------------------------------------

## A swipe turns the page, a tap on a building tells about it.
func _on_page_input(event: InputEvent) -> void:
	if not event is InputEventMouseButton or (event as InputEventMouseButton).button_index != MOUSE_BUTTON_LEFT:
		return
	var at := (event as InputEventMouseButton).position
	if event.is_pressed():
		_press = at
		return
	if _press == Vector2.INF:
		return
	var moved := at - _press
	_press = Vector2.INF
	if absf(moved.x) > SWIPE and absf(moved.x) > absf(moved.y):
		turn(-signi(int(moved.x)))
	elif moved.length() < TAP_SLACK:
		_pick(_building_at(at))


## The building at a place on the pages, or -1.
func _building_at(at: Vector2) -> int:
	var on_screen := _holder.get_global_transform() * at
	for id: int in _cells:
		var cell: Control = _cells[id]
		if Rect2(Vector2.ZERO, cell.size).has_point(cell.get_global_transform().affine_inverse() * on_screen):
			return id
	return -1


func _pick(item_id: int) -> void:
	if item_id == _picked:
		item_id = -1  # A second tap brings back the page number.
	if item_id != -1 or _picked != -1:
		AudioManager.play_click()
	if _picked != -1:
		(_cells[_picked] as Control).add_theme_stylebox_override("panel", _frame_style(BuildingBook.has(_picked)))
	_picked = item_id
	if _picked != -1:
		(_cells[_picked] as Control).add_theme_stylebox_override("panel", _frame_style(BuildingBook.has(_picked), true))
	_refresh_foot()


# --- Opening and closing -----------------------------------------------------------------------

## Opens at the bookmark and page the player was at last.
func open() -> void:
	if _is_open:
		return
	_is_open = true
	_layout_book()
	show_tab(_tab, _spread)
	visible = true
	AudioManager.play_click()
	_dim.modulate.a = 0.0
	_book.modulate.a = 0.0
	_book.pivot_offset = _book.custom_minimum_size * 0.5
	_book.scale = Vector2(0.85, 0.85)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_dim, "modulate:a", 1.0, 0.18)
	tw.tween_property(_book, "modulate:a", 1.0, 0.14)
	tw.tween_property(_book, "scale", Vector2.ONE, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func close() -> void:
	if not _is_open:
		return
	_is_open = false
	AudioManager.play_click()
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_dim, "modulate:a", 0.0, 0.14)
	tw.tween_property(_book, "modulate:a", 0.0, 0.12)
	tw.chain().tween_callback(func() -> void: visible = _is_open)


func is_open() -> bool:
	return _is_open
