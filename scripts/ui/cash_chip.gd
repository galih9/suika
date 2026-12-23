class_name CashChip
extends Button

## Gold pill showing the player's cash (coin icon + amount), or a red one with their rubies. Keeps itself up to date and,
## when pressed, emits `pressed` like any Button (screens use it to open the Store).

## Set before adding to the tree: icon shown next to the amount, and a solid gold look (for the
## menu's Store button) instead of the white pill.
var icon_name: String = "coin"
var solid: bool = false
## Set before adding to the tree: shows rubies instead of cash.
var rubies: bool = false
var font_size: int = 26

var _label: Label
var _shown: float = 0.0
var _target: int = 0


func _init() -> void:
	focus_mode = Control.FOCUS_NONE
	custom_minimum_size = Vector2(0.0, 72.0)


func _ready() -> void:
	if rubies:
		icon_name = "ruby"
	var edge := UITheme.RUBY if rubies else UITheme.GOLD
	var text_col := Color.WHITE if solid else UITheme.TEXT_DARK
	if solid:
		UITheme.style_chunky_button(self, UITheme.GOLD, UITheme.GOLD_SHADOW, text_col, font_size, 30, false)
	else:
		UITheme.style_chunky_button(self, UITheme.CARD_WHITE, edge, text_col, font_size, 24, false)
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 14.0
	row.offset_right = -16.0
	row.offset_bottom = -4.0
	add_child(row)
	var coin := PixelIcons.make_rect(icon_name, float(font_size) + 6.0, Color.WHITE if solid else UITheme.RUBY if rubies else UITheme.GOLD_SHADOW)
	coin.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(coin)
	if solid:
		_label = UITheme.make_label("0", font_size, Color.WHITE, true, 8, UITheme.GOLD_SHADOW.darkened(0.2))
	else:
		_label = UITheme.make_label("0", font_size, text_col, true)
	_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(_label)
	_target = SaveManager.get_rubies() if rubies else SaveManager.get_cash()
	_shown = float(_target)
	_refresh_text()
	_wallet_signal().connect(_on_cash_changed)


func _exit_tree() -> void:
	if _wallet_signal().is_connected(_on_cash_changed):
		_wallet_signal().disconnect(_on_cash_changed)


func _wallet_signal() -> Signal:
	return SaveManager.rubies_changed if rubies else SaveManager.cash_changed


func _process(delta: float) -> void:
	if absf(_shown - float(_target)) < 0.5:
		return
	_shown = lerpf(_shown, float(_target), minf(delta * 10.0, 1.0))
	if absf(_shown - float(_target)) < 0.5:
		_shown = float(_target)
	_refresh_text()


func _refresh_text() -> void:
	_label.text = UITheme.format_number(roundi(_shown))
	custom_minimum_size.x = float(font_size) + 50.0 + _label.get_minimum_size().x


func _on_cash_changed(cash: int) -> void:
	_target = cash
	pivot_offset = size * 0.5
	var tw := create_tween()
	tw.tween_property(self, "scale", Vector2(1.1, 1.1), 0.08)
	tw.tween_property(self, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
