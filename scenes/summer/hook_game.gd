extends FestivalGame

## Hook a Fish, the Summer Melon Island's fishing game (rules in HookFish). A tap lifts the float in the bar
## on the right; the hooked fish swims as deep as the bar's zone is. Art: tools/hook_art/make_sheets.py,
## whose header lists every sheet.

const SEA := preload("res://assets/summer/hook_sea.png")
const WATER := preload("res://assets/summer/hook_water.png")
const BED := preload("res://assets/summer/hook_bed.png")
const WEED := preload("res://assets/summer/hook_weed.png")
const DOCK := preload("res://assets/summer/hook_dock.png")
const CAT := preload("res://assets/summer/hook_cat.png")
const ROD := preload("res://assets/summer/hook_rod.png")
const FISHES := preload("res://assets/summer/hook_fish.png")
const SMALL := preload("res://assets/summer/hook_small.png")
const BUCKET := preload("res://assets/summer/hook_bucket.png")
const BITS := preload("res://assets/summer/hook_bits.png")
const BAR := preload("res://assets/summer/hook_bar.png")
const ZONE := preload("res://assets/summer/hook_zone.png")
const GULL := preload("res://assets/summer/hook_gull.png")

const SKY := Color("#62BCEE")
const LINE := Color("#EBF6FC")
const LINE_DEEP := Color("#D6F2FA")
const FOAM := Color("#A8F0F8")
const SPRAY := Color("#96E2F6")
const BUBBLE := Color("#E1FAFF")
const CONFETTI: Array[Color] = [Color("#FF6FA5"), Color("#FFC533"), Color("#54C975"), Color("#5088F4"), Color.WHITE]

## Places, those above the water counted from the waterline (`_sea`).
const LINE_X := 108.0  # Where the line goes into the water.
const CAT_AT := Vector2(22, -69)
const PAW := Vector2(58, -39)
const BUCKET_AT := Vector2(4, -40)
const DOCK_AT := Vector2(-330, -94)
const HORIZON := -66.0
const POST_EVERY := 60.0  # The dock's posts, from x 12 to the left (and one at 72).
const BAR_X := 147.0
const BAR_W := 15.0
const BAR_MOST := 172
const TEXT_X := 71.0  # The middle of the water next to the bar.

const BIT_HOOK := 0
const BIT_WORM := 1
const BIT_NO_WORM := 2
const BIT_FLOAT := 3
const LAND_TIME := 1.0  # A caught fish takes this long to the bucket.
const NAME_TIME := 0.55
const THROW_TIME := 0.36
const GULLS_EVERY := 17.0
const GULLS_TIME := 6.5
## Fish that only swim by: kind, how deep (0 to 1), where at first, direction.
const PASSERS: Array[Array] = [[1, 0.27, 0.0, 1], [0, 0.47, 0.3, -1], [2, 0.63, 0.55, 1], [4, 0.72, 0.8, -1], [3, 0.39, 0.45, -1]]
## Seaweed: x, row of the sheet, how far its feet are above the bottom. The later ones are for wide screens.
const WEEDS: Array[Array] = [[2, 0, 9], [128, 1, 5], [58, 2, 7], [-70, 0, 8], [-140, 1, 6], [-215, 2, 7], [-262, 0, 8], [205, 1, 7], [250, 0, 8], [330, 2, 6], [405, 0, 8]]

var hook := HookFish.new()
var _sea := 172  # The row of the waterline.
var _bar_top := 190.0
var _bar_h := 172.0
var _tapped := 9.0  # Seconds since the last tap.
var _named := true  # The caught fish's name was shown.
var _thrown := true
var _landed := true
var _splashes: Array[Dictionary] = []  # {"age", "big"}
var _party := 9.0  # Seconds since a fish landed in the bucket.
var _hint: Label
var _bait_box: Panel
var _worms: Array[TextureRect] = []


func _mode() -> int:
	return GameMode.Mode.HOOK


func current_score() -> int:
	return hook.score


func _over_key() -> String:
	return "hook.over"


func _over_lines() -> Array[String]:
	return [Loc.t("hook.caught", [UITheme.format_number(hook.caught)])]


func _new_run(seed_value: int) -> void:
	hook = HookFish.new(seed_value)
	_splashes.clear()
	_tapped = 9.0
	_party = 9.0
	_named = true
	_landed = true
	_thrown = false
	_show_bait()


func _announce() -> void:
	pass


func _pointer(_at: Vector2, _finger: int, down: bool) -> void:
	if down and hook.tap():
		_tapped = 0.0
		AudioManager.play_pop(1.25)


func _process(delta: float) -> void:
	super(delta)
	_show_hint()


func _play(delta: float) -> void:
	clock += delta
	_tapped += delta
	_party += delta
	for s in _splashes:
		s["age"] += delta
	_splashes = _splashes.filter(func(s: Dictionary) -> bool: return s["age"] < 0.55)
	for e in hook.tick(delta):
		_show(e)
	if hook.phase == HookFish.Phase.CAST and not _thrown and hook.since >= THROW_TIME:
		_thrown = true
		AudioManager.play_whoosh()
	if hook.phase == HookFish.Phase.CAUGHT:
		if not _named and hook.since >= NAME_TIME:
			_named = true
			_show_catch()
		if not _landed and hook.since >= LAND_TIME:
			_landed = true
			_party = 0.0
			AudioManager.play_unlock()
	if hook.is_over():
		_end_run()


# --- What happened -----------------------------------------------------------------------------------

func _show(e: Dictionary) -> void:
	match e["type"]:
		"cast":
			_thrown = false
		"plop":
			_splashes.append({"age": 0.0, "big": false})
			AudioManager.play_splash()
		"bite":
			_float_text("!", Vector2(LINE_X, _depth(hook.zone) - 30.0), 110, UITheme.GOLD, 0.35)
			AudioManager.play_squeak(1.2)
		"caught":
			_named = false
			_landed = false
			_splashes.append({"age": -0.3, "big": true})
			AudioManager.play_splash()
			if e["clean"]:
				AudioManager.play_wave_clear()
		"lost":
			_float_text(Loc.t("hook.lost"), Vector2(TEXT_X, _sea + 31.0), 56, Color("#FFA096"), 1.0)
			AudioManager.play_heart_loss()
			_show_bait()
			_punch(_bait_box)


func _show_catch() -> void:
	var kind: int = hook.basket.back()
	var fish_name := Loc.t("hook.fish_%d" % kind) + "!"
	var points := int(HookFish.FISH[kind]["points"]) * (HookFish.PERFECT if hook.clean else 1)
	_float_text(fish_name, Vector2(TEXT_X, _sea + 31.0), 60 if fish_name.length() < 13 else 40, Color.WHITE, 0.95)
	_float_text("+%d" % points, Vector2(TEXT_X, _sea + 51.0), 60, UITheme.GOLD, 0.95)
	if hook.clean:
		_float_text(Loc.t("hook.perfect"), Vector2(TEXT_X, _sea + 71.0), 52, Color("#96FFA0"), 0.95)


func _show_bait() -> void:
	for i in range(_worms.size()):
		(_worms[i].texture as AtlasTexture).region = _bit(BIT_WORM if i < hook.bait else BIT_NO_WORM, 13, 13)


## What to do now, in the water next to the bar.
func _show_hint() -> void:
	var text := ""
	var color := Color.WHITE
	if is_running():
		if hook.phase == HookFish.Phase.WAIT:
			text = Loc.t("hook.wait")
		elif hook.phase == HookFish.Phase.FIGHT:
			if hook.meter < 0.2 and not hook.inside:
				text = Loc.t("hook.escaping")
				color = Color("#FF968C")
			elif hook.caught < 2:
				text = Loc.t("hook.tap")
	_hint.visible = not text.is_empty() and (color == Color.WHITE or int(_time * 6.0) % 2 == 0)
	if _hint.visible:
		_hint.text = text
		_hint.add_theme_color_override("font_color", color)


# --- The screen --------------------------------------------------------------------------------------

func _build_more_hud() -> void:
	_bait_box = Panel.new()
	_bait_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bait_box.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color.WHITE, Color("#78B0D6"), 26, 4))
	_bait_box.size = Vector2(196.0, 64.0)
	add_child(_bait_box)
	for i in range(HookFish.BAIT):
		var worm := TextureRect.new()
		worm.texture = AtlasTexture.new()
		(worm.texture as AtlasTexture).atlas = BITS
		worm.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		worm.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		worm.mouse_filter = Control.MOUSE_FILTER_IGNORE
		worm.position = Vector2(16.0 + i * 57.0, 6.0)
		worm.size = Vector2(52.0, 52.0)
		_bait_box.add_child(worm)
		_worms.append(worm)
	_hint = _hud_label("", 42, Color.WHITE, 14)
	_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


func _place() -> void:
	var ground := _tall - _foot
	_sea = maxi(roundi(ground * 0.44), _inset + 116)
	_bar_top = _sea + 18.0
	_bar_h = float(mini(BAR_MOST, ground - int(_bar_top) - 12))
	var top := _home_button.position.y
	if _wide:
		_bait_box.position = Vector2(_gauge_at.x - _bait_box.size.x * 0.5, top + 72.0)
		_challenge_label.position.y = top + 146.0
	else:
		_score_label.position = Vector2(size.x - 24.0 - 380.0, top - 4.0)
		_score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		_leaderboard_button.place(top, size.x)  # The score is out of its way here.
		_bait_box.position = Vector2(size.x - 24.0 - _bait_box.size.x, top + 84.0)
		_challenge_label.position.y = top + 156.0
	_hint.position = _to_screen(Vector2(2.0, _sea + 17.0))
	_hint.size = Vector2(138.0 * PX, 100.0)


## The row of the screen for a height on the bar; the fish on the hook is as deep.
func _depth(high: float) -> float:
	return _bar_top + _bar_h * (1.0 - high)


# --- Painting ----------------------------------------------------------------------------------------

func _paint() -> void:
	var span := _span()
	_box(span.x, 0, span.y - span.x, _sea - 171, SKY)
	_art(SEA, 240, 172, 0, 0, -30, _sea - 172)
	_sides(SEA, 0, 172, _sea - 172)
	_paint_gulls(span)
	_paint_glints(span)
	_art(WATER, 240, 300, 0, 0, -30, _sea)
	_sides(WATER, 0, 300, _sea)
	_art(BED, 240, 100, 0, 0, -30, _tall - 100)
	_sides(BED, 0, 100, _tall - 100)
	for i in range(WEEDS.size()):
		var w := WEEDS[i]
		if float(w[0]) > span.x - 26.0 and float(w[0]) < span.y:
			_art(WEED, 26, 48, (int(_time * 3.0) + i) % 4, w[1], w[0], _tall - 47 - int(w[2]))
	_paint_passers(span)
	_paint_bubbles(span)
	_art(DOCK, 420, 150, 0, 0, DOCK_AT.x, _sea + DOCK_AT.y)
	_paint_bucket()
	_paint_cat_and_line()
	_paint_waves(span)
	_paint_spray()
	_paint_bar()


## A number from 0 to 1 that's always the same for i and j.
func _some(i: int, j: int = 0) -> float:
	return fposmod(sin(float(i) * 12.9898 + float(j) * 78.233) * 43758.5453, 1.0)


func _bit(what: int, w: int = 24, h: int = 24) -> Rect2:
	return Rect2(what * 24, 0, w, h)


## Now and then a few seagulls fly away over the sea, getting smaller.
func _paint_gulls(span: Vector2) -> void:
	var flight := int(_time / GULLS_EVERY)
	var t := fposmod(_time, GULLS_EVERY) - 1.0
	var left := flight % 2 == 1
	var from := minf(-20.0, span.x - 20.0)
	for i in range(2 + flight % 2):
		var k := (t - float(i) * 0.8) / GULLS_TIME
		if k <= 0.0 or k >= 1.0:
			continue
		var x := from + (152.0 - i * 22.0 - from) * (1.0 - pow(1.0 - k, 1.5))
		var start := -76.0 + 8.0 * _some(flight)
		var y: float = _sea + start + [0.0, -15.0, 9.0][i] - (start + 106.0) * pow(k, 0.8) * 0.75 + 3.0 * sin(_time * 1.7 + i * 2.0)
		var beat := int(_time * (5.0 + i * 0.6) + i) % 4 if fposmod(_time + i, 2.6) < 1.7 else 1
		_flip(GULL, Rect2(beat * 36, mini(5, int(k * 6.2)) * 30, 36, 30), ART_WIDTH - x if left else x, y, left, minf((1.0 - k) / 0.12, 1.0), Vector2(18, 15))


## A piece of a sheet with its `middle` at (x, y), mirrored to look left.
func _flip(sheet: Texture2D, region: Rect2, x: float, y: float, left: bool, alpha: float, middle: Vector2) -> void:
	var at := Vector2(roundf(x) - (region.size.x - middle.x if left else middle.x), roundf(y) - middle.y)
	var wide := -region.size.x if left else region.size.x
	_canvas.draw_texture_rect_region(sheet, Rect2(at.x * PX, at.y * PX, wide * PX, region.size.y * PX), region, Color(1, 1, 1, alpha))


## Fish `kind` around (x, y), its nose turned up by `turn` steps of 15 degrees.
func _fish(kind: int, tail: int, turn: int, x: float, y: float, left := false, alpha := 1.0) -> void:
	_flip(FISHES, Rect2(posmod(turn, 24) * 48, (kind * 2 + tail) * 48, 48, 48), x, y, left, alpha, Vector2(24, 24))


func _paint_glints(span: Vector2) -> void:
	var wide := span.y - span.x
	for i in range(roundi(22.0 * wide / 180.0)):
		var y := -62.0 + _some(i, 1) * 54.0
		var k := fposmod(_time * 0.5 + _some(i, 2), 1.0)
		if k < 0.6:
			var half := roundf(1.0 + (y + 66.0) * 0.14)
			var x := span.x + fposmod(_some(i, 3) * wide + _time * 2.0, wide)
			_box(roundf(x - half), roundf(_sea + y), half * 2.0 + 1.0, 1, Color(0.75, 0.93, 0.98, 0.8 * sin(k / 0.6 * PI)))


func _paint_passers(span: Vector2) -> void:
	var room := span.y - span.x + 60.0
	for p in PASSERS:
		if p[0] == hook.fish and hook.phase != HookFish.Phase.CAST:
			continue
		var phase: float = p[2]
		var x := span.x - 30.0 + fposmod(phase * room + float(p[3]) * _time * (9.0 + phase * 7.0), room)
		var y := lerpf(_sea, _tall, p[1]) + 2.5 * sin(_time * 1.3 + phase * 9.0)
		_fish(p[0], int(_time * 4.0 + phase * 5.0) % 2, 0, x, y, int(p[3]) < 0, 0.5)


func _paint_bubbles(span: Vector2) -> void:
	var wide := span.y - span.x
	for i in range(roundi(12.0 * wide / 180.0)):
		var k := fposmod(_time * (0.08 + 0.08 * _some(i, 4)) + _some(i, 5), 1.0)
		var x := span.x + _some(i, 6) * wide + 2.0 * sin(_time * 2.0 + i)
		_bubble(x, _tall - 20.0 - k * (_tall - 24.0 - _sea), 2 + i % 3, 0.75)


func _bubble(x: float, y: float, wide: int, alpha: float) -> void:
	if y < _sea + 3.0 or alpha <= 0.0:
		return
	x = roundf(x)
	y = roundf(y)
	var color := Color(BUBBLE, alpha)
	if wide == 2:
		_box(x, y, 2, 2, color)
		return
	_box(x + 1, y, wide - 2, 1, color)
	_box(x + 1, y + wide - 1, wide - 2, 1, color)
	_box(x, y + 1, 1, wide - 2, color)
	_box(x + wide - 1, y + 1, 1, wide - 2, color)


func _paint_bucket() -> void:
	var at := BUCKET_AT + Vector2(0, _sea)
	_art(BUCKET, 26, 25, 0, 0, at.x, at.y)
	# The fish on the hook is still in the air. Fish stand in the bucket on their tails.
	var there := hook.basket.size() - (0 if hook.phase != HookFish.Phase.CAUGHT or hook.since >= LAND_TIME else 1)
	for i in range(mini(there, 4)):
		var kind: int = hook.basket[there - mini(there, 4) + i]
		var x: float = at.x + [-7.0, -1.0, -9.0, 2.0][i]
		var y: float = at.y - 13.0 + [0.0, 1.0, 3.0, 4.0][i]
		_canvas.draw_texture_rect_region(FISHES, Rect2(x * PX, y * PX, 32 * PX, 24 * PX), Rect2(6 * 48 + 8, kind * 96 + 4, 32, 24))
	_art(BUCKET, 26, 25, 1, 0, at.x, at.y)


## Where the rod's tip is, from the paw: raised by steps of 0.08, bent by tenths (as make_sheets.py paints it).
func _rod_tip(raised: int, bent: int) -> Vector2:
	var angle := 0.7 + raised * 0.08
	var bend := bent * 0.1
	var at := Vector2(-4.0 * cos(angle), 4.0 * sin(angle))
	for i in range(10):
		var turned := angle + 0.1 * bend - bend * 1.35 * pow(i / 9.0, 1.6)
		if i < 9:
			at += Vector2(cos(turned), -sin(turned)) * 56.0 / 9.0
	return at


func _paint_cat_and_line() -> void:
	var phase := hook.phase
	var since := hook.since
	var u := since / float(HookFish.TIMES.get(phase, 1.0))
	var raised := 0
	var bent := 0
	var look := int(_time * 1.6) % 2
	var hop := 0.0
	match phase:
		HookFish.Phase.CAST:
			var back := smoothstep(0.0, 0.4, u) if u < 0.4 else 1.0 - ease(clampf((u - 0.4) / 0.2, 0.0, 1.0), 0.4)
			raised = roundi(9.0 * back)
		HookFish.Phase.BITE:
			bent = 3 + 2 * (int(u * 6.0) % 2)
		HookFish.Phase.FIGHT:
			bent = clampi(4 + roundi(2.0 * sin(_time * 9.0) + (3.0 if hook.inside else 1.0)), 2, 9)
			if hook.inside and sin(_time * 18.0) > 0.3:
				hop = 1.0
		HookFish.Phase.CAUGHT:
			raised = roundi(5.0 * sin(minf(since * 1.3, 1.0) * PI))
			if since > 0.3:
				look = 2
			if since > 0.9:
				hop = roundf(absf(sin(since * 8.0)) * 3.0)
		HookFish.Phase.LOST:
			if u > 0.12:
				look = 3
	var paw := PAW + Vector2(0, _sea - hop + (5.0 if look == 3 else 0.0))
	var tip := paw + _rod_tip(raised, bent)
	_art(CAT, 48, 56, look, 0, CAT_AT.x, _sea + CAT_AT.y - hop)
	_art(ROD, 130, 110, bent if raised == 0 else raised, 0 if raised == 0 else 1, paw.x - 60.0, paw.y - 75.0)
	var deep := _depth(hook.zone)
	match phase:
		HookFish.Phase.CAST:
			_paint_cast(tip, u)
		HookFish.Phase.WAIT, HookFish.Phase.BITE, HookFish.Phase.FIGHT:
			_paint_hooked(tip, deep, u)
		HookFish.Phase.CAUGHT:
			_paint_caught(tip, deep, since)
		HookFish.Phase.LOST:
			_paint_lost(tip, deep, u)


func _paint_cast(tip: Vector2, u: float) -> void:
	var at := tip + Vector2(4.0 if u < 0.4 else 0.0, 12.0)
	if u >= 0.55:
		var k := (u - 0.55) / 0.45
		at = Vector2(lerpf(tip.x, LINE_X, k) + 16.0 * sin(k * PI), lerpf(tip.y + 12.0, _sea, k * k) - 14.0 * sin(k * PI))
	_line(tip, at, LINE)
	_art(BITS, 24, 24, BIT_HOOK, 0, at.x - 6.0, at.y - 2.0)


func _paint_hooked(tip: Vector2, deep: float, u: float) -> void:
	var y := deep
	var x := LINE_X
	if hook.phase == HookFish.Phase.WAIT:
		y = lerpf(_sea, deep, smoothstep(0.0, 1.0, u * 1.6))
	elif hook.phase == HookFish.Phase.BITE:
		y += 2.0 * (int(u * 6.0) % 2)
	else:
		x += roundf(1.6 * sin(_time * 13.0))
	_line(tip, Vector2(LINE_X, _sea), LINE)
	_line(Vector2(LINE_X, _sea), Vector2(x, y), LINE_DEEP)
	if hook.phase == HookFish.Phase.WAIT:
		_art(BITS, 24, 24, BIT_HOOK, 0, x - 6.0, y - 2.0)
		if u > 0.35:  # It comes for the worm.
			var k := smoothstep(0.35, 1.0, u)
			_fish(hook.fish, int(_time * 7.0) % 2, 0, lerpf(-26.0, x - 17.0, k), y + 10.0 + 5.0 * sin(u * 6.0) * (1.0 - k), false, 0.5 + 0.5 * k)
	else:
		var fights := hook.phase == HookFish.Phase.FIGHT
		var left := fights and int(_time * 1.1 + hook.fish) % 3 == 1
		var turn := roundi((12.0 * sin(_time * 11.0) + hook.zone_speed * 40.0) / 15.0) if fights else 0
		_fish(hook.fish, int(_time * (14.0 if fights else 7.0)) % 2, clampi(turn, -2, 2), x + (16.0 if left else -16.0), y + 4.0, left)
		if fights:
			var side := 1.0 if left else -1.0
			for i in range(4):
				var k := fposmod(_time * 2.2 + i / 4.0, 1.0)
				_bubble(x + side * (20.0 + 18.0 * k) + _some(i, 7) * 8.0 - 4.0, y + 6.0 - 14.0 * k + _some(i, 8) * 16.0 - 8.0, 3 + i % 2, 1.0 - k)
	# Rings where the line goes in.
	var half := roundf(5.0 + 2.0 * sin(_time * 5.0))
	_box(LINE_X - half, _sea - 2, half * 2.0, 1, Color.WHITE)
	_box(LINE_X - half + 2, _sea + 1, half * 2.0 - 4.0, 1, Color.WHITE)


## Up out of the water and in a wide curve into the bucket.
func _paint_caught(tip: Vector2, deep: float, since: float) -> void:
	var into := BUCKET_AT + Vector2(13, 4 + _sea)
	if since >= LAND_TIME:
		var k := since - LAND_TIME
		for i in range(9 if k < 0.25 else 0):
			var angle := -PI * (i + 0.5) / 9.0
			_box(roundf(into.x + cos(angle) * (6.0 + 34.0 * k)), roundf(into.y - 2.0 + sin(angle) * (5.0 + 40.0 * k)), 2, 2, SPRAY)
		return
	var at := Vector2(LINE_X, 0)
	var turn := 6
	if since < 0.35:
		var k := since / 0.35
		at.y = lerpf(deep, _sea, k * k)
	else:
		var k := (since - 0.35) / 0.65
		at = Vector2(lerpf(LINE_X, into.x, k), lerpf(_sea, into.y, k) - 92.0 * sin(k * PI))
		turn = 6 + int(k * 24.0)
	if since < 0.87:
		_line(tip, at - Vector2(0, 12.0 if since >= 0.35 else 0.0), LINE)
	_fish(hook.fish, int(_time * 14.0) % 2, turn, at.x, at.y + 4.0)
	if since > 0.35:
		var beat := int(_time * 30.0)
		for i in range(3):
			_box(roundf(at.x - 14.0 + 28.0 * _some(i, beat)), roundf(at.y + 4.0 + 16.0 * _some(i + 5, beat)), 2, 2, SPRAY)


func _paint_lost(tip: Vector2, deep: float, u: float) -> void:
	var k := u * 1.7
	var slack := maxf(0.0, 1.0 - u * 2.2)
	_line(tip, Vector2(LINE_X - 10.0 * sin(u * 9.0) * (1.0 - u), minf(deep, tip.y + 30.0 + (deep - tip.y) * slack)), LINE)
	if u < 1.0:
		_fish(hook.fish, int(_time * 16.0) % 2, 0, LINE_X + 16.0 - (k * k * 170.0 + 20.0 * k), deep + 4.0 + 8.0 * sin(k * 4.0), true)
	for i in range(8):
		var age := u * 1.4 - i * 0.04
		if age > 0.0:
			_bubble(LINE_X - 10.0 - i * 13.0, deep - 20.0 * age + i % 3 * 4.0, 4, 1.0 - age)


## A line one pixel wide.
func _line(from: Vector2, to: Vector2, color: Color) -> void:
	from = from.round()
	to = to.round()
	var steps := int(maxf(absf(to.x - from.x), absf(to.y - from.y)))
	if from.x == to.x:
		_box(from.x, minf(from.y, to.y), 1, steps + 1, color)
		return
	for i in range(steps + 1):
		var at := from.lerp(to, float(i) / float(maxi(steps, 1))).round()
		_box(at.x, at.y, 1, 1, color)


## A light wave along the waterline, behind the dock's posts.
func _paint_waves(span: Vector2) -> void:
	var from := floori(span.x)
	var row := 99
	for x in range(from, ceili(span.y) + 1):
		var now := 99
		var post := x <= 77 and absf(fposmod(x - 12.0 + POST_EVERY * 0.5, POST_EVERY) - POST_EVERY * 0.5) < 5.0
		if not post and x < span.y:
			now = roundi(1.3 * sin(x * 0.09 + _time * 2.0) + 0.8 * sin(x * 0.21 - _time * 1.4))
		if now == row:
			continue
		if row != 99:
			var y := _sea + row
			_box(from, y - 1, x - from, 2, Color.WHITE)
			_box(from, y + 1, x - from, 1, FOAM)
			_box(from, y + 3, x - from, 1, Color(FOAM, 0.6))
		row = now
		from = x


func _paint_spray() -> void:
	for s in _splashes:
		var k: float = s["age"]
		if k <= 0.0:
			continue
		var big: bool = s["big"]
		for i in range(14 if big else 8):
			var angle := lerpf(-2.7, -0.45, _some(i, 9))
			var speed := lerpf(40.0, 95.0 if big else 60.0, _some(i, 10))
			var wide := 2 if i % 2 == 1 else 3
			_box(roundf(LINE_X + cos(angle) * speed * k * 0.8), roundf(_sea + sin(angle) * speed * k + 190.0 * k * k), wide, wide, SPRAY if i % 3 == 0 else Color.WHITE)
	if _party < 0.85:  # Confetti over the bucket.
		for i in range(20):
			_box(roundf(17.0 + lerpf(-30.0, 46.0, _some(i, 11)) * (_party + 0.35)), roundf(_sea - 44.0 - lerpf(30.0, 70.0, _some(i, 12)) * _party * 1.6 + 80.0 * _party * _party), 2, 2, CONFETTI[i % CONFETTI.size()])


func _paint_bar() -> void:
	var tall := int(_bar_h) + 10
	_piece(BAR, Rect2(0, 0, 38, tall - 12), BAR_X - 5.0, _bar_top - 5.0)
	_piece(BAR, Rect2(0, 170, 38, 12), BAR_X - 5.0, _bar_top - 5.0 + tall - 12)
	if hook.phase != HookFish.Phase.FIGHT:
		return
	var high := roundi(hook.zone_height * _bar_h) + 2
	var x := 0 if hook.inside else 19
	var y := roundf(_depth(hook.zone) - high * 0.5)
	_piece(ZONE, Rect2(x, 0, 19, 6), BAR_X - 2.0, y)
	_canvas.draw_texture_rect_region(ZONE, Rect2((BAR_X - 2.0) * PX, (y + 6.0) * PX, 19 * PX, (high - 12) * PX), Rect2(x, 6, 19, 30))
	_piece(ZONE, Rect2(x, 36, 19, 6), BAR_X - 2.0, y + high - 6.0)
	_art(SMALL, 16, 12, int(_time * 8.0) % 2, hook.fish, BAR_X - 0.5, clampf(_depth(hook.zone) - 6.0, _bar_top, _bar_top + _bar_h - 12.0))
	var lifted := 1.0 if _tapped < 0.1 else 0.0
	_art(BITS, 24, 24, BIT_FLOAT, 0, BAR_X + BAR_W * 0.5 - 10.5, _depth(hook.float_at) - 8.5 - lifted)
	var full := roundf(_bar_h * hook.meter)
	var color := Color("#E8484A") if hook.meter < 0.25 else (Color("#FFC533") if hook.meter < 0.6 else Color("#5CD66E"))
	var bottom := _bar_top + _bar_h
	_box(BAR_X + BAR_W + 5.0, bottom - full, 5, full, color)
	_box(BAR_X + BAR_W + 6.0, bottom - full, 1, full, color.lightened(0.4))
	_box(BAR_X + BAR_W + 5.0, bottom - full, 5, 1, Color.WHITE)


func _piece(sheet: Texture2D, region: Rect2, x: float, y: float) -> void:
	_canvas.draw_texture_rect_region(sheet, Rect2(roundf(x) * PX, roundf(y) * PX, region.size.x * PX, region.size.y * PX), region)


# --- How-to card -------------------------------------------------------------------------------------

func _tutorial_rows() -> Array:
	var water := [WATER, Rect2(70, 0, 64, 44), Vector2.ZERO]
	var bar := [BAR, Rect2(0, 30, 38, 44), Vector2(13, 0)]
	var float_bit := _bit(BIT_FLOAT, 21, 17)
	return [
		[_picture(64, 44, [water, [FISHES, Rect2(0, 0, 48, 48), Vector2(-5, -2)], [BITS, float_bit, Vector2(40, 3)]]), "hook.tut_1"],
		[_picture(64, 44, [water, bar, [ZONE, Rect2(0, 0, 19, 42), Vector2(16, 2)], [SMALL, Rect2(0, 36, 16, 12), Vector2(18, 24)], [BITS, float_bit, Vector2(15, 8)]]), "hook.tut_2"],
		[_picture(64, 44, [water, [FISHES, Rect2(0, 192, 48, 48), Vector2(-14, -8)], [BITS, _bit(BIT_WORM, 13, 13), Vector2(12, 29)], [BITS, _bit(BIT_WORM, 13, 13), Vector2(27, 29)], [BITS, _bit(BIT_NO_WORM, 13, 13), Vector2(42, 29)]]), "hook.tut_3"],
	]
