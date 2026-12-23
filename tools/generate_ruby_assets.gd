extends SceneTree

## Generates the Merge island's rubies (3 levels) and the Fire Hazard Potion.
## Run from the project folder:
##   godot --headless --path . --script res://tools/generate_ruby_assets.gd
## Output goes to res://assets/merge/. Files that already exist are left alone, so they can be
## touched up by hand; to draw some again: ... -- --only=ruby_1.png,potion_fire.png
##
## A ruby is a row of 4 frames of 32x40: still, then a glint running over it. The ground point is
## pixel (16, 32), like every one-tile item.

const DIR := "res://assets/merge/"
const FRAMES := 4

const OUTLINE := Color("#5A0A22")
const TOP := Color("#FFB3C0")
const TOP_LIGHT := Color("#FFE3E8")
## Left to right over the front of the gem.
const CROWN := [Color("#FF7E93"), Color("#F9506C"), Color("#D92A4C"), Color("#B01A3E")]
const BODY := [Color("#F9506C"), Color("#E8304F"), Color("#BE1D40"), Color("#8C1234")]
const GLINT := Color("#FFFFFF")
const SHADOW := Color(0.1, 0.12, 0.1, 0.28)

## Each gem: ground point x and y, half width, crown height, height of the point under it.
const RUBIES := {
	1: [[16, 33, 6, 3, 8]],
	2: [[16, 34, 9, 4, 12]],
	3: [[16, 32, 11, 5, 15], [6, 34, 5, 2, 7], [26, 34, 5, 2, 7]],
}

var _only: PackedStringArray = []


func _init() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--only="):
			_only = arg.substr(7).split(",", false)
	for level in RUBIES:
		_save(_ruby(RUBIES[level]), "ruby_%d.png" % level)
	_save(_fire_potion(), "potion_fire.png")
	print("Ruby assets written to ", DIR)
	quit()


func _save(img: Image, file_name: String) -> void:
	if _only.has(file_name) or (_only.is_empty() and not FileAccess.file_exists(DIR + file_name)):
		var err := img.save_png(ProjectSettings.globalize_path(DIR + file_name))
		if err != OK:
			push_error("Could not save %s (%d)" % [file_name, err])


static func _put(img: Image, x: int, y: int, c: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
		img.set_pixel(x, y, c)


static func _stamp(img: Image, pattern: Array, at: Vector2i, colors: Dictionary) -> void:
	for y in range(pattern.size()):
		var row := String(pattern[y])
		for x in range(row.length()):
			if colors.has(row[x]):
				_put(img, at.x + x, at.y + y, Color(colors[row[x]]))


# --- Rubies ------------------------------------------------------------------------------------

func _ruby(gems: Array) -> Image:
	var sheet := Image.create(32 * FRAMES, 40, false, Image.FORMAT_RGBA8)
	for frame in range(FRAMES):
		var img := Image.create(32, 40, false, Image.FORMAT_RGBA8)
		for g in gems:
			_ground_shadow(img, g)
		for g in gems:
			_gem(img, g, frame)
		sheet.blit_rect(img, Rect2i(0, 0, 32, 40), Vector2i(frame * 32, 0))
	return sheet


static func _ground_shadow(img: Image, g: Array) -> void:
	var w := float(g[2]) * 0.8
	for y in range(-4, 5):
		for x in range(-12, 13):
			if pow((x + 0.5) / w, 2.0) + pow(y / (w * 0.5), 2.0) <= 1.0:
				_put(img, int(g[0]) + x, int(g[1]) - 1 + y, SHADOW)


## A cut gem standing on its point, seen from above like everything on the island: its flat top (an
## octagon), the band of facets round it, then the body narrowing down to the ground.
func _gem(img: Image, g: Array, frame: int) -> void:
	var cx := int(g[0])
	var base := int(g[1])
	var w := int(g[2])
	var crown := int(g[3])
	var body := int(g[4])
	var girdle := base - body
	var rim := maxi(w / 3, 2)  # How far the girdle bows down at the front.
	var shape := {}
	for y in range(girdle - crown - rim, base + 1):
		for x in range(-w, w):
			var ax := absf(x + 0.5)
			var bow := float(rim) * (1.0 - clampf((ax / w - 0.35) / 0.65, 0.0, 1.0))
			var side := clampi(int((float(x) + 0.5 + w) / (2.0 * w) * 4.0), 0, 3)
			var c := Color.TRANSPARENT
			# The top: an octagon squashed to half its height.
			var tw := w * 0.72
			var ty := float(y - (girdle - crown)) + 0.5
			var in_top := ax <= tw and absf(ty) <= rim * minf(1.0, (tw - ax) / (tw * 0.45) + 0.25)
			var lower := girdle + bow
			if in_top:
				c = TOP_LIGHT if float(x) < -tw * 0.1 - ty else TOP
			elif y <= lower and y > girdle - crown - rim * 0.5:
				var widening := (float(y - girdle + crown) + rim * 0.5) / (crown + rim * 0.5)
				if ax <= lerpf(tw, float(w), clampf(widening, 0.0, 1.0)):
					c = CROWN[side]
			elif y > lower:
				var down := (float(y) - lower) / maxf(base - lower, 1.0)
				var half := w * (1.0 - clampf(float(y - girdle) / body, 0.0, 1.0)) + 0.6
				if ax <= half:
					var facet := clampi(int((float(x) + 0.5 + half) / (2.0 * half) * 4.0), 0, 3)
					c = BODY[facet]
					if down < 0.35 and facet == 1:
						c = CROWN[0]
			if c.a > 0.0:
				shape[Vector2i(cx + x, y)] = c
	for p in shape:
		var edge := false
		for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			edge = edge or not shape.has(p + d)
		var c: Color = OUTLINE if edge else shape[p]
		if not edge and frame > 0:
			# A slanted band of light, from the left to the right over the frames.
			var along: int = (p.x - cx) + (p.y - girdle) / 2 + w
			var at := int(2.0 * w * float(frame) / float(FRAMES))
			if along == at or along == at + 1:
				c = c.lerp(GLINT, 0.75)
		_put(img, p.x, p.y, c)
	if frame == 3:
		_stamp(img, [".W.", "WWW", ".W."], Vector2i(cx + w - 4, girdle - crown - 2), {"W": GLINT})


# --- Potion ------------------------------------------------------------------------------------

const LIQUID := [Color("#FFB52E"), Color("#FFE08A"), Color("#DB7F14"), Color("#6A2E08")]
const SIGN := {"R": Color("#E0202E"), "D": Color("#A8101F"), "W": Color("#FFFDF6"), "O": Color("#FFA51F"), "Y": Color("#FFE24A"), "F": Color("#F2690A")}
## A flame on a white plate, in the red ring of a "no fire" sign with its bar across.
const NO_FIRE := [
	".....RRRRR.....",
	"...RRRWWWRRR...",
	"..RRWWWFWWWRR..",
	".RRRWWWFFWWWRR.",
	".RWRRWFFFWWWWR.",
	"RRWWRRFOFFWFWRR",
	"RRWFWRROOFFFWRR",
	"RWWFFORROOFFWWR",
	"RRWFOOYRROOFWRR",
	"RRWFOYYYRROFWRR",
	".RWWFOYYYRRWWR.",
	".RRWFOOYYORRRR.",
	"..RRWWFFFFWRR..",
	"...RRRWWWRRR...",
	".....RRRRR.....",
]


## The other potions' flask, only wider, so the sign on it can be read.
func _fire_potion() -> Image:
	var img := Image.create(32, 40, false, Image.FORMAT_RGBA8)
	var glass := LIQUID[1].lerp(Color("#EAF6FF"), 0.7)
	var r := 12.0
	var cy := 24.0
	var half := func(y: int) -> int:
		if y < 8 or y > 36:
			return 0
		return maxi(int(round(r * sqrt(maxf(1.0 - pow((y - cy) / r, 2.0), 0.0)) + 0.4)), 4 if y < 24 else 0)
	for y in range(8, 37):
		var h: int = half.call(y)
		for x in range(16 - h, 16 + h):
			var edge: bool = x == 16 - h or x == 15 + h or mini(half.call(y - 1), half.call(y + 1)) <= maxi(15 - x, x - 16)
			var c: Color = LIQUID[0]
			if edge:
				c = LIQUID[3]
			elif y < 15:
				c = glass
			elif y == 15:
				c = LIQUID[1]
			elif x > 15 + h - 4 or y > 33:
				c = LIQUID[2]
			_put(img, x, y, c)
	_stamp(img, [
		"..KKKKKK..",
		"..KCCCDK..",
		"..KCCCDK..",
		"..KCCCDK..",
		"OOOOOOOOOO",
		"OggggggggO",
		"OOOOOOOOOO",
	], Vector2i(11, 3), {"K": Color("#5A3618"), "C": Color("#D7A062"), "D": Color("#A87240"), "O": LIQUID[3], "g": glass})
	_stamp(img, NO_FIRE, Vector2i(8, 17), SIGN)
	return img
