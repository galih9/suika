extends FestivalGame

## Protect the Fruit, the Cat Harvest Market's tower defense (rules in FruitGuard). Drag a cat or a helper
## from the tray into a cell, or onto one just like it to merge; two alike on the green merge by dragging
## one onto the other. Tapping a card and then a cell works too. Rats come down from the fence and carry
## off the fruit in the boxes; the run is over when it's all gone.
## Art: tools/generate_harvest_games_assets.gd, whose header lists every sheet.

const ARENA := preload("res://assets/harvest/arena.png")
const GUARDS := preload("res://assets/harvest/guards.png")
const HELPERS := {
	FruitGuard.HAY: preload("res://assets/harvest/hay.png"),
	FruitGuard.JUKEBOX: preload("res://assets/harvest/jukebox.png"),
	FruitGuard.FISH_BOWL: preload("res://assets/harvest/fish_bowl.png"),
}
const SHOTS := preload("res://assets/harvest/shots.png")
const RATS := preload("res://assets/harvest/rats.png")
const KING := preload("res://assets/harvest/king.png")
const HONEY := preload("res://assets/harvest/honey.png")
const POT := preload("res://assets/harvest/pot.png")
const MARKET_FX := preload("res://assets/harvest/market_fx.png")
const FRUITS := preload("res://assets/harvest/fruits.png")
const CRATE := preload("res://assets/harvest/crate.png")
const CARD := preload("res://assets/harvest/card.png")
const TRAY := preload("res://assets/harvest/tray.png")
const MARKS := preload("res://assets/harvest/marks.png")

## Rows of arena.png.
const ARENA_ROWS := 400
const GRID_Y := 128
const BOX_Y := 318
const CARD_Y := 350
const FEET := 34  # Down from the top of a cell.
const GRID_X := 10
const CELL := Vector2i(32, 38)
const CARD_X := 3
const CARD_STEP := 29
const CARD_SIZE := Vector2i(28, 46)
## What has to be on the screen under the ad: the buttons, the fence and everything below it.
const ROWS_NEEDED := 344
const ZOOM_SMALL := 3.0  # For short screens and wide ones, where that doesn't fit at PX.

## Rows of rats.png, and of market_fx.png.
const RAT_ROWS := {FruitGuard.STREET: 0, FruitGuard.RUNNER: 1, FruitGuard.POT: 2}
const NO_POT_ROW := 3
const FX_PUFF := 3
const FX_STAR := 4
const FX_COIN := 5
const FX_SCRATCH := 6
const FX_TIME := 0.4
const SCRATCH_TIME := 0.34
const COIN_TIME := 0.7
const FALL_TIME := 1.05  # From being beaten until the rat is gone.
const LEAVE_TIME := 1.1
const HONEY_TINT := Color(1.6, 1.28, 0.45)
const HURT_TINT := Color(1.5, 1.5, 1.5)
const LIFT := 14.0  # What's dragged is held this much above the finger.
const TAP := 6.0  # A press that moves less than this is a tap.
const MARK_FREE := 0
const MARK_MERGE := 1
const MARK_NO := 2
const NONE := Vector2i(-1, -1)

var guard := FruitGuard.new()
var _zoom := PX
var _up := 0  # The row of arena.png at the top of the screen, less than 0 when there's room above it.
var _fxs: Array[Dictionary] = []  # {"row", "at", "age", "life"}, or with "pot" or "note" instead of a row
var _fallen: Array[Dictionary] = []  # Beaten rats: {"rat", "age"}
var _thieves: Array[Dictionary] = []  # Rats making off: {"rat", "at", "to", "fruits", "age"}
var _leaving: Array[Dictionary] = []  # Cats running home: {"unit", "cell", "age"}
## What's being dragged: {"kind", "level", "from" (a cell, or NONE for the tray), "at", "start"}, or {}.
var _held := {}
var _finger := -1
var _picked := ""  # The card that was tapped, waiting for a cell.
var _note_wait := 0.0
var _fruit_chip: Dictionary
var _gold_chip: Dictionary
var _wave_label: Label


func _mode() -> int:
	return GameMode.Mode.GUARD


func current_score() -> int:
	return guard.score


func _over_key() -> String:
	return "guard.over"


func _over_lines() -> Array[String]:
	return [Loc.t("game.wave_reached", [guard.wave]), Loc.t("guard.beaten", [UITheme.format_number(guard.beaten)])]


func _new_run(seed_value: int) -> void:
	guard = FruitGuard.new(seed_value)
	for list in [_fxs, _fallen, _thieves, _leaving]:
		list.clear()
	_drop_held()
	_picked = ""


func _announce() -> void:
	_float_text(Loc.t("rhythm.ready"), Vector2(90, _row(GRID_Y + 95)), 60, Color.WHITE, 1.4)


func _process(delta: float) -> void:
	super(delta)
	(_fruit_chip["text"] as Label).text = "%d/%d" % [guard.fruits_left(), FruitGuard.FRUITS]
	(_gold_chip["text"] as Label).text = UITheme.format_number(int(guard.gold))
	_wave_label.text = Loc.t("frenzy.wave", [maxi(guard.wave, 1)])


func _play(delta: float) -> void:
	clock += delta
	for e in guard.tick(delta):
		_show(e)
	_move_effects(delta)
	if not _held.is_empty() and _held["from"] != NONE and not guard.units.has(_held["from"]):
		_drop_held()  # A rat got it out of the player's hand.
	if guard.is_over():
		_drop_held()
		_picked = ""
		_end_run()


# --- What happened -----------------------------------------------------------------------------------

func _show(e: Dictionary) -> void:
	match e["type"]:
		"wave":
			AudioManager.play_wave_clear()
			var text := Loc.t("toast.wave", [e["wave"]])
			if e["king"]:
				text += "\n" + Loc.t("guard.king")
			_float_text(text, Vector2(90, _row(GRID_Y + 95)), 64, UITheme.GOLD, 1.3)
		"throw":
			AudioManager.play_throw(0.75 if e["kind"] == FruitGuard.PUMPKIN else 1.0)
		"coin":
			_coin(_feet(e["cell"]) - Vector2(0, 42), e["gold"])
		"hit":
			var row: int = FruitGuard.THROWERS.find(e["kind"])
			_add_fx(row, _spot(e["col"], e["y"]) - Vector2(0, 18))
			AudioManager.play_splat(0.75 if e["kind"] == FruitGuard.PUMPKIN else 1.0)
		"pot":
			_fxs.append({"pot": true, "at": _spot(e["col"], e["y"]) - Vector2(0, 34), "age": 0.0, "life": 0.8})
			AudioManager.play_clang()
		"beaten":
			_fallen.append({"rat": e["rat"], "age": 0.0})
			_coin(_spot(e["rat"]["col"], e["rat"]["y"]) - Vector2(0, 30), e["gold"])
			AudioManager.play_squeak(0.6 if e["rat"]["kind"] == FruitGuard.KING else 1.0)
		"bite":
			var cell: Vector2i = e["cell"]
			var down := 0.0
			if guard.units.has(cell) and guard.units[cell]["kind"] == FruitGuard.HAY:
				down = float(_wear(guard.units[cell])) * 3.0  # Lower, as there's less of it.
			_add_fx(FX_SCRATCH, _feet(cell) + Vector2([-3, 3].pick_random(), down - 19.0), SCRATCH_TIME)
			AudioManager.play_scratch()
		"gone":
			_add_fx(FX_PUFF, _feet(e["cell"]) - Vector2(0, 12))
			if FruitGuard.THROWERS.has(e["unit"]["kind"]):
				_leaving.append({"unit": e["unit"], "cell": e["cell"], "age": 0.0})
			AudioManager.play_concrete_crush()
		"steal":
			var rat: Dictionary = e["rat"]
			var at := _spot(rat["col"], rat["y"])
			var side := -30.0 if int(rat["col"]) < 2 or (int(rat["col"]) == 2 and randf() < 0.5) else 210.0
			_thieves.append({"rat": rat, "at": at, "to": side, "fruits": e["fruits"], "age": 0.0})
			AudioManager.play_heart_loss()
			_punch(_fruit_chip["back"])


func _coin(at: Vector2, amount: int) -> void:
	_add_fx(FX_COIN, at, COIN_TIME)
	_float_text("+%d" % amount, at + Vector2(0, _up_shift() - 8.0), 30, UITheme.GOLD, 0.5)


func _add_fx(row: int, at: Vector2, life := FX_TIME) -> void:
	_fxs.append({"row": row, "at": at, "age": 0.0, "life": life})


func _move_effects(delta: float) -> void:
	for list in [_fxs, _fallen, _thieves, _leaving]:
		for thing: Dictionary in list:
			thing["age"] += delta
	_fxs = _fxs.filter(func(f: Dictionary) -> bool: return f["age"] < f["life"])
	for f in _fallen:
		if f["age"] >= FALL_TIME:
			_add_fx(FX_PUFF, _spot(f["rat"]["col"], f["rat"]["y"]) - Vector2(0, 8))
	_fallen = _fallen.filter(func(f: Dictionary) -> bool: return f["age"] < FALL_TIME)
	for thief in _thieves:
		thief["at"].x = move_toward(thief["at"].x, thief["to"], 90.0 * delta)
	_thieves = _thieves.filter(func(t: Dictionary) -> bool: return t["at"].x != t["to"])
	_leaving = _leaving.filter(func(l: Dictionary) -> bool: return l["age"] < LEAVE_TIME)
	_note_wait -= delta
	if _note_wait <= 0.0:
		_note_wait = 0.9
		for cell: Vector2i in guard.units:
			if guard.units[cell]["kind"] == FruitGuard.JUKEBOX:
				_fxs.append({"note": randi() % 2, "at": _feet(cell) + Vector2([-9, 9].pick_random(), -34), "age": 0.0, "life": 0.9})


# --- Placing -----------------------------------------------------------------------------------------

func _pointer(at: Vector2, finger: int, down: bool) -> void:
	var spot := at - Vector2(0, _up_shift())
	if down:
		if _finger < 0:
			_press(spot, finger)
	elif finger == _finger:
		_finger = -1
		_release(spot)


func _pointer_moved(at: Vector2, finger: int) -> void:
	if finger == _finger and not _held.is_empty():
		_held["at"] = at - Vector2(0, _up_shift())
		if (_held["at"] as Vector2).distance_to(_held["start"]) > TAP:
			_held["moved"] = true


func _press(at: Vector2, finger: int) -> void:
	var kind := _card_at(at)
	var cell := cell_at(at)
	if not kind.is_empty():
		if not guard.can_afford(kind):
			_picked = ""
			AudioManager.play_pop(0.6)
			_punch(_gold_chip["back"])
			return
		_held = {"kind": kind, "level": 1, "from": NONE}
	elif not _picked.is_empty():
		_put(_picked, cell)
		_picked = ""
		return
	elif guard.units.has(cell) and int(guard.units[cell]["level"]) < FruitGuard.MAX_LEVEL:
		_held = {"kind": guard.units[cell]["kind"], "level": guard.units[cell]["level"], "from": cell}
	else:
		return
	_held.merge({"at": at, "start": at, "moved": false})
	_finger = finger
	AudioManager.play_pop(1.0)


func _release(at: Vector2) -> void:
	if _held.is_empty():
		return
	var held := _held
	_drop_held()
	if not held["moved"]:  # A tap: on a card it waits for a cell, and a second tap lets go of it.
		_picked = held["kind"] if held["from"] == NONE and _picked != held["kind"] else ""
		return
	_picked = ""
	var cell := cell_at(at - Vector2(0, LIFT))
	if held["from"] == NONE:
		_put(held["kind"], cell)
	elif cell != held["from"] and guard.merge(held["from"], cell):
		_merged(cell)
	elif cell != held["from"]:
		AudioManager.play_pop(0.6)


func _put(kind: String, cell: Vector2i) -> void:
	var merging := guard.units.has(cell)
	if not guard.buy(kind, cell):
		AudioManager.play_pop(0.6)
	elif merging:
		_merged(cell)
	else:
		_add_fx(FX_PUFF, _feet(cell) - Vector2(0, 6))
		AudioManager.play_drop()


func _merged(cell: Vector2i) -> void:
	_add_fx(FX_STAR, _feet(cell) - Vector2(0, 18))
	AudioManager.play_merge(int(guard.units[cell]["level"]) * 3)


func _drop_held() -> void:
	_held = {}
	_finger = -1


## Places on the green, counted in pixels of the arena: 0 to 180 across, and rows of arena.png down.
func cell_at(at: Vector2) -> Vector2i:
	var cell := Vector2i(((at - Vector2(GRID_X, GRID_Y)) / Vector2(CELL)).floor())
	return cell if FruitGuard.in_grid(cell) else NONE


func card_middle(i: int) -> Vector2:
	return Vector2(CARD_X + i * CARD_STEP, CARD_Y) + Vector2(CARD_SIZE) * 0.5


func _card_at(at: Vector2) -> String:
	var i := floori((at.x - CARD_X) / CARD_STEP)
	return FruitGuard.UNITS.keys()[i] if at.y >= CARD_Y - 4 and i >= 0 and i < FruitGuard.UNITS.size() else ""


func _feet(cell: Vector2i) -> Vector2:
	return _spot(cell.x, cell.y)


func _spot(col: int, y: float) -> Vector2:
	return Vector2(GRID_X + col * CELL.x + CELL.x / 2, GRID_Y + FEET + y * CELL.y)


# --- The screen --------------------------------------------------------------------------------------

func _build_more_hud() -> void:
	_fruit_chip = _make_chip(FRUITS, Rect2(0, 0, 16, 16))
	_gold_chip = _make_chip(MARKET_FX, Rect2(8, FX_COIN * 32 + 8, 16, 16))
	_wave_label = _hud_label("", 40, UITheme.GOLD, 12)


## A dark pill with a picture on its left.
func _make_chip(sheet: Texture2D, region: Rect2) -> Dictionary:
	var chip := _make_bar(30)
	(chip["fill"] as Panel).visible = false
	var icon := TextureRect.new()
	var tex := AtlasTexture.new()
	tex.atlas = sheet
	tex.region = region
	icon.texture = tex
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.position = Vector2(8, 0)
	icon.size = Vector2(48, 48)
	(chip["back"] as Panel).add_child(icon)
	(chip["back"] as Panel).size = Vector2(170, 48)
	(chip["text"] as Label).offset_left = 44.0
	return chip


func _place() -> void:
	var above := float(_inset) * PX
	var below := float(_foot) * PX
	_zoom = PX if (size.y - above - below) / PX >= ROWS_NEEDED and not _wide else ZOOM_SMALL
	# The tray at the bottom of the screen.
	_up = ARENA_ROWS - floori((size.y - below) / _zoom)
	var top := _home_button.position.y
	var fruit: Panel = _fruit_chip["back"]
	var gold: Panel = _gold_chip["back"]
	if _wide:
		var middle := size.x - 24.0 - SIDE_W * 0.5
		fruit.position = Vector2(middle - 180.0, top + 84.0)
		gold.position = Vector2(middle + 10.0, top + 84.0)
		_wave_label.position = Vector2(middle - 150.0, top + 140.0)
		_challenge_label.position.y = top + 196.0
	else:
		_score_label.position = Vector2(size.x - 24.0 - 380.0, top - 4.0)
		_score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		_leaderboard_button.place(top, size.x)  # The score is out of its way here.
		fruit.position = Vector2(24.0, top + 92.0)
		gold.position = Vector2(size.x - 24.0 - gold.size.x, top + 92.0)
		_wave_label.position = Vector2(size.x * 0.5 - 150.0, top + 88.0)
	_wave_label.size = Vector2(300.0, 56.0)


func _left() -> float:
	return roundf((size.x - float(ART_WIDTH) * _zoom) * 0.5)


func _to_art(at: Vector2) -> Vector2:
	return Vector2((at.x - _left()) / _zoom, at.y / _zoom)


func _to_screen(at: Vector2) -> Vector2:
	return Vector2(_left() + at.x * _zoom, at.y * _zoom)


## Down from a row of the arena to the row of the screen it's on.
func _up_shift() -> float:
	return -float(_up)


func _row(arena_row: float) -> float:
	return arena_row + _up_shift()


# --- Painting ----------------------------------------------------------------------------------------

func _paint() -> void:
	# Everything below is in pixels of the arena.
	_canvas.draw_set_transform(Vector2(_left(), float(-_up) * _zoom), 0.0, Vector2.ONE * _zoom / PX)
	_paint_ground()
	_paint_marks()
	_paint_everyone()
	_paint_boxes()
	for thief in _thieves:
		_paint_thief(thief)
	for shot in guard.shots:
		var row: int = FruitGuard.THROWERS.find(shot["kind"]) * 3 + int(shot["level"]) - 1
		var at := _spot(shot["col"], shot["y"]) - Vector2(10, 28)
		_art(SHOTS, 20, 20, int(float(shot["age"]) * 12.0) % 4, row, at.x, at.y)
	for f in _fxs:
		_paint_fx(f)
	_paint_tray()
	if not _held.is_empty() and _held["moved"]:
		var at: Vector2 = _held["at"]
		_paint_unit(_held["kind"], _held["level"], 0, at - Vector2(0, LIFT - 16.0))


func _paint_ground() -> void:
	var span := Vector2(-_left() / _zoom, (size.x - _left()) / _zoom)
	if _up < 0:  # More sky.
		_box(span.x, _up, span.y - span.x, -_up, Color("#6FC0EE"))
	_canvas.draw_texture_rect_region(ARENA, Rect2(-30 * PX, 0, 240 * PX, ARENA_ROWS * PX), Rect2(0, 0, 240, ARENA_ROWS))
	# On both sides the place goes on, mirrored each time so it has no seam.
	var left := -30.0
	var right := 210.0
	var turn := -1.0
	while left > span.x or right < span.y:
		left -= 240.0
		_canvas.draw_texture_rect_region(ARENA, Rect2(left * PX, 0, 240 * PX * turn, ARENA_ROWS * PX), Rect2(240, 0, 240, ARENA_ROWS))
		_canvas.draw_texture_rect_region(ARENA, Rect2(right * PX, 0, 240 * PX * turn, ARENA_ROWS * PX), Rect2(240, 0, 240, ARENA_ROWS))
		right += 240.0
		turn = -turn
	_box(span.x, ARENA_ROWS, span.y - span.x, 40, Color("#6B4028"))  # Under the tray, by the phone's bottom edge.


## Where what's dragged (or the picked card) can go: every one it merges with, and the cell under it.
func _paint_marks() -> void:
	var kind: String = _picked
	var level := 1
	var from := NONE
	var over := NONE
	if not _held.is_empty() and _held["moved"]:
		kind = _held["kind"]
		level = _held["level"]
		from = _held["from"]
		over = cell_at(_held["at"] - Vector2(0, LIFT))
	if kind.is_empty():
		return
	for cell: Vector2i in guard.units:
		if cell != over and guard.can_merge(kind, level, cell, from):
			_mark(MARK_MERGE, cell, 0.55)
	if over == NONE:
		return
	if guard.can_merge(kind, level, over, from):
		_mark(MARK_MERGE, over)
	elif over != from:
		_mark(MARK_NO if from != NONE or guard.units.has(over) else MARK_FREE, over)


func _mark(what: int, cell: Vector2i, alpha := 1.0) -> void:
	var at := _feet(cell)
	_art(MARKS, 40, 40, what, 0, at.x - 20, at.y - 35, Color(1, 1, 1, alpha))


## Cats, helpers and rats, the ones further up the green first.
func _paint_everyone() -> void:
	var order := []
	for cell: Vector2i in guard.units:
		order.append([_feet(cell).y, _paint_placed.bind(cell)])
	for one in _leaving:
		order.append([_feet(one["cell"]).y + 0.1, _paint_leaving.bind(one)])
	for rat in guard.rats:
		order.append([_spot(rat["col"], rat["y"]).y, _paint_walking.bind(rat)])
	for fallen in _fallen:
		order.append([_spot(fallen["rat"]["col"], fallen["rat"]["y"]).y - 0.1, _paint_fallen.bind(fallen)])
	order.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	for one: Array in order:
		(one[1] as Callable).call()


func _shadow(at: Vector2, half: int) -> void:
	var tone := Color(0.16, 0.2, 0.08, 0.3)
	_box(at.x - half, at.y - 1, half * 2, 3, tone)
	_box(at.x - half + 2, at.y - 2, half * 2 - 4, 1, tone)
	_box(at.x - half + 2, at.y + 2, half * 2 - 4, 1, tone)


func _paint_placed(cell: Vector2i) -> void:
	var unit: Dictionary = guard.units[cell]
	var kind: String = unit["kind"]
	var age := float(unit["age"])
	var at := _feet(cell)
	var bothered := _is_bothered(cell)
	_shadow(at, 13)
	var frame := 0
	match kind:
		FruitGuard.HAY:
			frame = _wear(unit)
		FruitGuard.JUKEBOX:
			frame = int(_time * 6.0) % 4
		FruitGuard.FISH_BOWL:
			frame = int(_time * 3.0 + cell.x) % 4
			if age < 0.6:  # The goldfish jumps up with a coin.
				frame = 5 if age > 0.15 and age < 0.45 else 4
		_:
			frame = int(_time * 2.0 + cell.x) % 2
			if age < FruitGuard.THROW_TIME:
				frame = 2
			elif age < FruitGuard.THROW_TIME + 0.25:
				frame = 3
			elif bothered:
				frame = 4
	if bothered:
		at.x += 1.0 if int(_time * 12.0) % 2 == 0 else -1.0
	var in_hand: bool = not _held.is_empty() and _held["moved"] and _held["from"] == cell
	_paint_unit(kind, unit["level"], frame, at, Color(1, 1, 1, 0.45 if in_hand else 1.0))


func _paint_unit(kind: String, level: int, frame: int, at: Vector2, tint := Color.WHITE) -> void:
	if HELPERS.has(kind):
		_art(HELPERS[kind], 40, 48, frame, level - 1, at.x - 20, at.y - 44, tint)
	else:
		_art(GUARDS, 48, 56, frame, FruitGuard.THROWERS.find(kind) * 3 + level - 1, at.x - 24, at.y - 52, tint)


## How far hay has been eaten down, 0 to 3.
func _wear(unit: Dictionary) -> int:
	return clampi(int((1.0 - float(unit["hp"]) / float(unit["most"])) * 4.0), 0, 3)


func _is_bothered(cell: Vector2i) -> bool:
	return guard.rats.any(func(rat: Dictionary) -> bool: return rat["biting"] and int(rat["col"]) == cell.x and absf(float(cell.y) - float(rat["y"])) < FruitGuard.BLOCK_ABOVE)


## A beaten cat runs home, down between the boxes.
func _paint_leaving(one: Dictionary) -> void:
	var age := float(one["age"])
	var at := _feet(one["cell"]) + Vector2(0, age * 60.0)
	_paint_unit(one["unit"]["kind"], one["unit"]["level"], 5 + int(age * 10.0) % 2, at, Color(1, 1, 1, clampf((LEAVE_TIME - age) * 3.0, 0.0, 1.0)))


func _paint_walking(rat: Dictionary) -> void:
	var at := _spot(rat["col"], rat["y"])
	var frame := int(float(rat["walked"]) * 11.0) % 4
	if rat["biting"]:
		frame = 4 if float(rat["bite_wait"]) > FruitGuard.BITE_TIME * 0.5 else 5
	var honey := float(rat["slow"]) > 0.0
	var tint := HONEY_TINT if honey else Color.WHITE
	if float(rat["hurt"]) < 0.09:
		tint = HURT_TINT
	_paint_rat(rat, frame, at, tint, honey)
	if rat["kind"] == FruitGuard.KING:
		_box(at.x - 17, at.y + 4, 34, 5, Color("#2A1F1A"))
		_box(at.x - 16, at.y + 5, 32, 3, Color("#6E3A3A"))
		_box(at.x - 16, at.y + 5, ceilf(32.0 * float(rat["hp"]) / float(rat["most"])), 3, UITheme.DANGER_RED)


func _paint_rat(rat: Dictionary, frame: int, at: Vector2, tint := Color.WHITE, honey := false) -> void:
	var king: bool = rat["kind"] == FruitGuard.KING
	_shadow(at, 20 if king else 12)
	var drip := int(_time * 6.0) % 4
	var from := 2 if king else 0  # Rows of honey.png.
	if honey:
		_art(HONEY, 64, 72, drip, from, at.x - 32, at.y - 66)
	if king:
		_art(KING, 64, 72, frame, 0, at.x - 32, at.y - 66, tint)
	else:
		var row: int = RAT_ROWS[rat["kind"]]
		if rat["kind"] == FruitGuard.POT and not rat["pot"]:
			row = NO_POT_ROW
		_art(RATS, 40, 48, frame, row, at.x - 20, at.y - 44, tint)
	if honey:
		_art(HONEY, 64, 72, drip, from + 1, at.x - 32, at.y - 66)


## Beaten: it tips over, lies there, blinks and is gone.
func _paint_fallen(fallen: Dictionary) -> void:
	var age := float(fallen["age"])
	if age > 0.7 and int(age * 12.0) % 2 == 0:
		return
	var rat: Dictionary = fallen["rat"]
	_paint_rat(rat, 6 if age < 0.16 else (7 if age < 0.32 else 8), _spot(rat["col"], rat["y"]))


func _paint_boxes() -> void:
	for col in range(FruitGuard.COLUMNS):
		var x := GRID_X + col * CELL.x
		_art(CRATE, 32, 28, 0, 0, x, BOX_Y)
		for i in [col * 2, col * 2 + 1]:
			if guard.fruits[i]:
				_art(FRUITS, 16, 16, i, 0, x + 1 + (i % 2) * 14, BOX_Y + 1)
		_art(CRATE, 32, 28, 1, 0, x, BOX_Y)


func _paint_thief(thief: Dictionary) -> void:
	var at: Vector2 = thief["at"]
	at.y -= absf(sin(float(thief["age"]) * 14.0)) * 4.0
	var rat: Dictionary = thief["rat"]
	_paint_rat(rat, 9, at)
	var stolen: Array = thief["fruits"]
	for i in range(stolen.size()):
		_art(FRUITS, 16, 16, stolen[i], 0, at.x - 8 + (i - (stolen.size() - 1) * 0.5) * 11.0, at.y - (22 if rat["kind"] == FruitGuard.KING else 16))


func _paint_fx(f: Dictionary) -> void:
	var at: Vector2 = f["at"]
	var age := float(f["age"])
	var k := age / float(f["life"])
	if f.has("pot"):
		_art(POT, 24, 20, int(age * 14.0) % 4, 0, at.x - 12 + 45.0 * age, at.y - 10 - 60.0 * age + 130.0 * age * age)
	elif f.has("note"):
		_small(FX_NOTE + int(f["note"]), at.x - 12 + sin(age * 8.0) * 2.0, at.y - 12 - 16.0 * age, 1.0 - k * k)
	elif int(f["row"]) == FX_COIN:
		_art(MARKET_FX, 32, 32, int(age * 12.0) % 4, FX_COIN, at.x - 16, at.y - 16 - 20.0 * age)
	else:
		_art(MARKET_FX, 32, 32, clampi(int(k * 4.0), 0, 3), f["row"], at.x - 16, at.y - 16)


func _paint_tray() -> void:
	var font := UITheme.get_font(true)
	var kinds := FruitGuard.UNITS.keys()
	for i in range(kinds.size()):
		var picked: bool = _picked == kinds[i] or (not _held.is_empty() and _held["from"] == NONE and _held["kind"] == kinds[i])
		var enough := guard.can_afford(kinds[i])
		var x := CARD_X + i * CARD_STEP
		var y := CARD_Y - (3 if picked else 0)
		_art(CARD, CARD_SIZE.x, CARD_SIZE.y, 1 if picked else (0 if enough else 2), 0, x, y)
		_art(TRAY, 26, 28, i, 0, x + 1, y + 2, Color.WHITE if enough or picked else Color(0.7, 0.7, 0.72))
		var text := str(FruitGuard.price(kinds[i]))
		var at := Vector2(x * PX, (y + 38.5) * PX)
		_canvas.draw_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_CENTER, CARD_SIZE.x * PX, 28, 8, UITheme.OUTLINE_DARK)
		_canvas.draw_string(font, at, text, HORIZONTAL_ALIGNMENT_CENTER, CARD_SIZE.x * PX, 28, Color("#FFE27A") if enough or picked else Color("#C9B8A8"))


# --- How-to card -------------------------------------------------------------------------------------

func _tutorial_rows() -> Array:
	var cat := Rect2(0, 0, 48, 56)
	return [
		[_picture(64, 44, [[MARKS, Rect2(0, 0, 40, 40), Vector2(12, 2)], [GUARDS, cat, Vector2(8, -9)]]), "guard.tut_1"],
		[_picture(64, 44, [[GUARDS, cat, Vector2(-9, -8)], [GUARDS, cat, Vector2(7, -8)], [GUARDS, Rect2(0, 56, 48, 56), Vector2(26, -8)]]), "guard.tut_2"],
		[_picture(64, 44, [[HELPERS[FruitGuard.HAY], Rect2(0, 0, 40, 48), Vector2(-9, -4)], [HELPERS[FruitGuard.JUKEBOX], Rect2(0, 0, 40, 48), Vector2(12, -4)], [HELPERS[FruitGuard.FISH_BOWL], Rect2(0, 0, 40, 48), Vector2(33, -4)]]), "guard.tut_3"],
		[_picture(64, 44, [[RATS, Rect2(360, 0, 40, 48), Vector2(-3, -3)], [FRUITS, Rect2(0, 0, 16, 16), Vector2(9, 25)], [RATS, Rect2(40, 48, 40, 48), Vector2(27, -3)]]), "guard.tut_4"],
	]
