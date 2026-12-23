extends SceneTree

## Generates the land looks (tile sheets) and the potions that pour them, for the Merge island, and
## the Day, Night and weather potions, which change the sky.
## Run from the project folder:
##   godot --headless --path . --script res://tools/generate_land_assets.gd
## Output goes to res://assets/merge/. Files that already exist are left alone, so they can be
## touched up by hand; to draw some again: ... -- --only=land_fall.png,potion_fall.png
## The tiles are made from grass_a.png and grass_b.png (which are only read, never written), so
## every land has the same outline and edges as the grass.
##
## Tile sheets are rows of 32x28 tiles. Even tile, odd tile (the checkerboard), then the same two
## with a small detail on them if the land has any. Water: three ripple steps of the even tile, then
## of the odd one. water_foam.png: the foam along each side of a tile, north, east, south, west.

const DIR := "res://assets/merge/"
const W := 32
const H := 28

## The colours of the grass tiles, in the order lands list theirs: top, light, dark.
const GRASS := [
	[Color("#7FD65E"), Color("#A2E67C"), Color("#66BE4A")],
	[Color("#6CC64F"), Color("#8DDB69"), Color("#56AD3D")],
]
## Lip left and right, dirt left and right, speck, bottom edge.
const SIDES := [Color("#5AB043"), Color("#47933A"), Color("#B9784A"), Color("#94593A"), Color("#D59A63"), Color("#6E3F2C")]

const LANDS := {
	"fall": {
		"a": ["#F6AE55", "#FFCB85", "#DE8E38"], "b": ["#DB7A2C", "#F09A4C", "#BC5E1C"],
		"sides": ["#C96A22", "#A34F18", "#A8683F", "#834A30", "#C88B58", "#5C3323"], "tufts": true,
	},
	"winter": {
		"a": ["#FCFEFF", "#FFFFFF", "#D5E4F1"], "b": ["#E6EFF8", "#F8FBFE", "#C4D6E8"],
		"sides": ["#DCE9F5", "#B9CDE2", "#9C8478", "#7A645E", "#C4B1A6", "#574745"], "tufts": false,
	},
	"summer": {
		"a": ["#BCE85A", "#D9F589", "#9CCB40"], "b": ["#F8DD5C", "#FFF09A", "#DDBB3A"],
		"sides": ["#A9C840", "#86A530", "#C58A50", "#9E673C", "#E0AC70", "#74492C"], "tufts": true,
	},
	"desert": {
		"a": ["#F3DA9C", "#FDEDC2", "#DCBC76"], "b": ["#E7C983", "#F5DEA4", "#CDA95F"],
		"sides": ["#D9B56B", "#BC944F", "#D29C5A", "#AF7842", "#E8BC7E", "#855630"], "tufts": false,
	},
	"oriental": {
		"a": ["#4F9F4A", "#6FB863", "#3D873B"], "b": ["#3F8B40", "#5CA557", "#307232"],
		"sides": ["#35793A", "#28612F", "#94603E", "#734530", "#B07E54", "#523024"], "tufts": true,
	},
	"blossom": {
		"a": ["#FFD6E4", "#FFECF2", "#F2B3CA"], "b": ["#FFA9C8", "#FFC8DC", "#EC86AE"],
		"sides": ["#EE8FB2", "#CF6E95", "#B57B62", "#905A4C", "#D3A084", "#6A3E3A"], "tufts": true,
	},
	"grave": {
		"a": ["#666A73", "#7F848E", "#50535C"], "b": ["#53565F", "#6A6E78", "#404249"],
		"sides": ["#484B53", "#383A41", "#574C4C", "#433A3C", "#756766", "#2C2628"], "tufts": false,
	},
	"ancient": {
		"a": ["#465F92", "#6680B4", "#344A78"], "b": ["#374D7C", "#536B9E", "#283A63"],
		"sides": ["#304471", "#243459", "#3B4A70", "#2B3757", "#5A6C98", "#1A2340"], "tufts": false,
	},
}

const WATER := {
	"a": ["#48B4EA", "#6CC8F3", "#3AA2DC"], "b": ["#3FA9E3", "#60BFEF", "#3297D3"],
	"sides": ["#7FD6F7", "#55B9E8", "#3696D4", "#2A7ABB", "#5DB6E8", "#1F5F9C"],
}
const GLINT := Color("#BDEBFC")
const FOAM := Color("#F2FCFF")

## Small details: letters are looked up in DETAIL_COLORS.
const DETAILS := {
	"fall": [[["..RR.", ".RRYR", "RRYRR", "RYRR.", "B...."], Vector2i(13, 5)]],
	"fall_b": [[["..YY.", ".YYOY", "YYOYY", "YOYY.", "B...."], Vector2i(14, 5)]],
	"winter": [[["..i..", "i.i.i", ".iii.", "i.i.i", "..i.."], Vector2i(13, 5)]],
	"winter_b": [[["..WWW..", ".WWWWs.", "WWWWsss", ".sssss."], Vector2i(13, 5)]],
	"summer": [[[".W.", "WYW", ".W.", ".g."], Vector2i(15, 5)]],
	"summer_b": [[[".O.", "OBO", ".O.", ".g."], Vector2i(15, 5)]],
	"desert": [[["..t..", ".tTd.", "tTTdd"], Vector2i(13, 6)]],
	"desert_b": [[[".NN.", "NnnN", "NnNn", ".Nn."], Vector2i(14, 5)]],
	"blossom": [[["P.P", ".Y.", "P.P"], Vector2i(15, 6)]],
	"blossom_b": [[["W.W", ".Y.", "W.W"], Vector2i(15, 6)]],
	"grave": [[["w...w", "wwwww", "w...w"], Vector2i(14, 6)]],
	"grave_b": [[[".LLL.", "LLkLL", "LkkkL", "LLkLL", "LLkLL", ".kkkk"], Vector2i(14, 4)]],
	"ancient": [[["...CC...", ".CC..CC.", "C..cc..C", ".CC..CC.", "...CC..."], Vector2i(12, 6)]],
	"ancient_b": [[["CCCCCC..", "C.....C.", "C.CCC..C", "C...C..C", ".CCC..C.", "....CC.."], Vector2i(12, 5)]],
}
const DETAIL_COLORS := {
	"R": Color("#C8391F"), "O": Color("#F28B1E"), "Y": Color("#FFDB4D"), "B": Color("#7A3E1A"),
	"W": Color("#FFFFFF"), "s": Color("#B4CBE0"), "i": Color("#9CCBEE"), "g": Color("#6FA32E"),
	"t": Color("#C2A27A"), "T": Color("#A88560"), "d": Color("#866545"), "N": Color("#FBF3DD"), "n": Color("#D3B98C"),
	"P": Color("#F0628F"), "w": Color("#E4E1D6"), "L": Color("#A7ABB5"), "l": Color("#8B8F99"), "k": Color("#33353C"),
	"C": Color("#7DE3F2"), "c": Color("#4FB4D6"),
}

## Flask colours: liquid, its light and dark side, outline; the shape; then the badge on the front.
const POTIONS := {
	"spring": {"pal": ["#6FD153", "#A6EE86", "#46A038", "#1F5428"], "shape": "round", "badge": [".PP.PP.", "PPPPPPP", ".PPYPP.", "PPPPPPP", ".PP.PP."], "colors": {"P": "#FFFFFF", "Y": "#FFD23F"}},
	"fall": {"pal": ["#F08A2C", "#FFB765", "#C2601A", "#5E2A10"], "shape": "round", "badge": ["....LLL", "..LLLvL", ".LLLvLL", ".LLvLLL", ".LvLLL.", ".vLLL..", "v......"], "colors": {"L": "#B32F16", "v": "#FFD07A"}},
	"winter": {"pal": ["#CFE6F8", "#FFFFFF", "#9DBFDE", "#3C5C82"], "shape": "round", "badge": ["...S...", ".S.S.S.", "..SSS..", "SSS.SSS", "..SSS..", ".S.S.S.", "...S..."], "colors": {"S": "#3E8FD0"}},
	"summer": {"pal": ["#FFDC4A", "#FFF3A0", "#E0AE22", "#76510C"], "shape": "round", "badge": ["O..O..O", "..OOO..", ".OOOOO.", "OOOOOOO", ".OOOOO.", "..OOO..", "O..O..O"], "colors": {"O": "#F0801C"}},
	"desert": {"pal": ["#EBCB84", "#FBE8B8", "#C79E54", "#694420"], "shape": "cone", "badge": ["...G...", ".G.G...", ".G.G.G.", ".GGG.G.", "...GGG.", "...G...", "...G..."], "colors": {"G": "#3C8A44"}},
	"oriental": {"pal": ["#3F8F43", "#6DBB63", "#2A6A31", "#143A1C"], "shape": "cone", "badge": ["..RRR..", "RRRRRRR", ".R...R.", ".RRRRR.", ".R...R.", ".R...R."], "colors": {"R": "#FF5A3C"}},
	"blossom": {"pal": ["#FF9FC2", "#FFD3E3", "#E0709C", "#7C2A50"], "shape": "cone", "badge": ["..PPP..", "PPPPPPP", "PPPYPPP", ".PPPPP.", "PPP.PPP", ".P...P."], "colors": {"P": "#FFFFFF", "Y": "#E8457E"}},
	"grave": {"pal": ["#6C707B", "#989CA8", "#4B4E57", "#1F2025"], "shape": "square", "badge": [".WWWWW.", "WWWWWWW", "WkkWkkW", "WkkWkkW", "WWWkWWW", ".WWWWW.", ".W.W.W."], "colors": {"W": "#F2EFE4", "k": "#1F2025"}},
	"ancient": {"pal": ["#3D5690", "#6C88C6", "#293C6B", "#111A38"], "shape": "square", "badge": ["...C...", "..C.C..", ".C.C.C.", "C.CCC.C", ".C.C.C.", "..C.C..", "...C..."], "colors": {"C": "#7DE3F2"}},
	"poseidon": {"pal": ["#38A8E8", "#8FDDFB", "#1F74BE", "#0F3566"], "shape": "poseidon", "badge": [".......", ".WW....", "W..W..W", "....WW.", ".WW....", "W..W..W", "....WW."], "colors": {"W": "#F2FCFF"}},
	"day": {"pal": ["#5CC0F5", "#A9E4FF", "#3493D2", "#174A78"], "shape": "round", "badge": ["...Y...", ".Y...Y.", "..YYY..", "Y.YYY.Y", "..YYY..", ".Y...Y.", "...Y..."], "colors": {"Y": "#FFE45C"}},
	"night": {"pal": ["#4A3FA0", "#7D70D6", "#33297A", "#17123F"], "shape": "round", "badge": ["..MM...", ".MM..S.", "MM.....", "MM.....", "MMM...M", ".MMMMM.", "..MMM.."], "colors": {"M": "#FFF0B8", "S": "#FFFFFF"}},
	"rain": {"pal": ["#6FA8CF", "#A8D2EC", "#4C82AB", "#1F4059"], "shape": "round", "badge": ["..WWW..", ".WWWWW.", "WWWWWWW", ".......", ".D..D..", "D..D..D", "..D..D."], "colors": {"W": "#FFFFFF", "D": "#DDF4FF"}},
	"storm": {"pal": ["#4C5A80", "#7C8CB4", "#333E5E", "#141A2E"], "shape": "round", "badge": ["..WWW..", ".WWWWW.", "WWWWWWW", "...YY..", "..YYY..", "...Y...", "..Y...."], "colors": {"W": "#C9D3EA", "Y": "#FFE14A"}},
	"sand": {"pal": ["#D9994F", "#F3C684", "#B07432", "#553011"], "shape": "round", "badge": ["SSSSSS.", "......S", ".SSSS.S", "S....S.", ".SSSSS.", "......S", "..SSSS."], "colors": {"S": "#FFF3D2"}},
	"snow": {"pal": ["#8E9FE0", "#C3CEF8", "#6C7CC2", "#2C3668"], "shape": "round", "badge": ["..WWW..", ".WWWWW.", "WWWWWWW", ".......", "W..W..W", ".......", ".W...W."], "colors": {"W": "#FFFFFF"}},
	"leaves": {"pal": ["#9C3B4A", "#CB6A70", "#762838", "#36101A"], "shape": "round", "badge": ["..WWW..", ".WWWWW.", "WWWWWWW", ".......", "OO...Y.", ".O..YY.", "...O..."], "colors": {"W": "#FFF1DC", "O": "#FF9A3C", "Y": "#FFD84A"}},
}

var _only: PackedStringArray = []


func _init() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--only="):
			_only = arg.substr(7).split(",", false)
	for land in LANDS.keys():
		_save(_land_sheet(land), "land_%s.png" % land)
	_save(_water_sheet(), "land_water.png")
	_save(_foam_sheet(), "water_foam.png")
	for potion in POTIONS.keys():
		_save(_potion(POTIONS[potion]), "potion_%s.png" % potion)
	print("Land assets written to ", DIR)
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


# --- Tiles -------------------------------------------------------------------------------------

## Half the width of row `y` of the tile's top face.
static func _half(y: int) -> int:
	return 2 * (y + 1) if y < 8 else 2 * (16 - y)


## On the top face, but not on its light or dark rim.
static func _inside(x: int, y: int) -> bool:
	return y >= 1 and y < 15 and x >= 16 - _half(y) + 2 and x < 16 + _half(y) - 2


## A grass tile in other colours. Without `tufts` its top is left plain.
static func _recolour(odd: bool, top: Array, sides: Array, tufts: bool) -> Image:
	var img := Image.load_from_file(ProjectSettings.globalize_path(DIR + ("grass_b.png" if odd else "grass_a.png")))
	img.convert(Image.FORMAT_RGBA8)
	var from: Array = (GRASS[1 if odd else 0] as Array) + SIDES
	var to: Array = top + sides
	for y in range(H):
		for x in range(W):
			var c := img.get_pixel(x, y)
			if c.a < 0.5:
				continue
			if not tufts and _inside(x, y):
				img.set_pixel(x, y, Color(to[0]))
				continue
			var best := 0
			for i in range(from.size()):
				if _distance(c, from[i]) < _distance(c, from[best]):
					best = i
			img.set_pixel(x, y, Color(to[best]))
	return img


static func _distance(a: Color, b: Color) -> float:
	return absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b)


func _land_sheet(land: String) -> Image:
	var def: Dictionary = LANDS[land]
	var frames: Array = []
	for detail in range(2 if DETAILS.has(land) else 1):
		for odd in [false, true]:
			var pal: Array = def["b" if odd else "a"]
			var plain := bool(def["tufts"]) and detail == 0
			var img := _recolour(odd, pal, def["sides"], plain)
			if detail == 0 or land == "ancient":  # The runes are carved into a slab too.
				_ground_marks(img, land, odd, Color(pal[1]), Color(pal[2]))
			if detail == 1:
				for d in DETAILS[land + ("_b" if odd else "")]:
					_stamp(img, d[0], d[1], DETAIL_COLORS)
			frames.append(img)
	return _row(frames)


## What the plain tiles of the lands without tufts have on them.
func _ground_marks(img: Image, land: String, odd: bool, light: Color, dark: Color) -> void:
	match land:
		"winter":  # Soft dents in the snow.
			for p in ([Vector2i(10, 6), Vector2i(19, 9)] if not odd else [Vector2i(17, 5), Vector2i(11, 9)]):
				_stamp(img, ["ddd.", ".lll"], p, {"d": dark, "l": light})
		"desert":  # Wind ripples.
			for p in ([Vector2i(8, 6), Vector2i(17, 8)] if not odd else [Vector2i(14, 4), Vector2i(12, 10)]):
				_stamp(img, [".ddd...", "d.l.dd."], p, {"d": dark, "l": light})
		"grave":  # Cracks.
			_stamp(img, ["dd....", "..dd..", "...ld.", "....dd"] if not odd else ["....dd", "..dd..", ".dl...", "d....."], Vector2i(11, 5) if not odd else Vector2i(14, 6), {"d": dark, "l": light})
		"ancient":  # A paving slab: a carved line inside its edge.
			for y in range(3, 13):
				var h := _half(y) - 6
				for x in [16 - h, 17 - h, 14 + h, 15 + h]:
					_put(img, x, y, dark if y < 8 else light)


static func _row(frames: Array) -> Image:
	var first: Image = frames[0]
	var out := Image.create(first.get_width() * frames.size(), first.get_height(), false, Image.FORMAT_RGBA8)
	for i in range(frames.size()):
		out.blit_rect(frames[i], Rect2i(Vector2i.ZERO, first.get_size()), Vector2i(i * first.get_width(), 0))
	return out


func _water_sheet() -> Image:
	var frames: Array = []
	for odd in [false, true]:
		for step in range(3):
			var pal: Array = WATER["b" if odd else "a"]
			# No rim: the tiles run together into one sheet of water.
			var img := _recolour(odd, [pal[0], pal[0], pal[0]], WATER["sides"], false)
			var shift: int = [0, 2, 4][step]
			for p in ([Vector2i(7, 6), Vector2i(15, 11)] if not odd else [Vector2i(13, 4), Vector2i(9, 9)]):
				_stamp(img, [".LL..LL", "L..LL.."], p + Vector2i(shift, 0), {"L": Color(pal[1])})
			_stamp(img, ["GG"] if step != 1 else ["GGG"], (Vector2i(18, 5) if not odd else Vector2i(17, 10)) + Vector2i(step, 0), {"G": GLINT})
			frames.append(img)
	return _row(frames)


func _foam_sheet() -> Image:
	var frames: Array = []
	for side in range(4):
		var img := Image.create(W, H, false, Image.FORMAT_RGBA8)
		for y in range(16):
			# North and south have the right and left end of a row; east and west too, further down.
			var back := side == 0 or side == 3
			if back != (y < 8):
				continue
			var right := side == 0 or side == 1
			var h := _half(y)
			for k in range(4 if y % 3 == 0 else 2):
				_put(img, 15 + h - k if right else 16 - h + k, y, FOAM if k < 2 else GLINT)
		frames.append(img)
	return _row(frames)


# --- Potions -----------------------------------------------------------------------------------

## Half-width of the flask at row `y` (0: nothing there).
static func _flask_half(shape: String, y: int) -> int:
	if y >= 11 and y <= 16 and shape != "poseidon":
		return 3
	match shape:
		"cone":
			return clampi(3 + int((y - 16) * 0.55), 3, 11) if y > 16 and y < 34 else (10 if y == 34 else 0)
		"square":
			if y < 17 or y > 34:
				return 0
			return [6, 8][int(y > 17 and y < 34)] + (1 if y > 18 and y < 33 else 0)
	var cy := 25.0
	var r := 10.0
	if y < 15 or y > 34:
		return 3 if y >= 13 and y < 15 else 0
	return maxi(int(round(r * sqrt(maxf(1.0 - pow((y - cy) / r, 2.0), 0.0)) + 0.4)), 3)


func _potion(def: Dictionary) -> Image:
	var img := Image.create(32, 40, false, Image.FORMAT_RGBA8)
	var shape := String(def["shape"])
	var pal: Array = (def["pal"] as Array).map(func(c: String) -> Color: return Color(c))
	var glass: Color = (pal[1] as Color).lerp(Color("#EAF6FF"), 0.7)
	for y in range(10, 36):
		var h := _flask_half(shape, y)
		if h == 0:
			continue
		for x in range(16 - h, 16 + h):
			var edge := x == 16 - h or x == 15 + h or mini(_flask_half(shape, y - 1), _flask_half(shape, y + 1)) <= maxi(16 - x - 1, x - 16)
			var c: Color = pal[0]
			if edge:
				c = pal[3]
			elif y < 19:
				c = glass
			elif y == 19:
				c = pal[1]
			elif x > 15 + h - 4 or y > 32:
				c = pal[2]
			_put(img, x, y, c)
		# A clean streak of light down the left side.
		if y >= 21 and y <= 27 and h > 5:
			_put(img, 16 - h + 2, y, pal[1])
	if shape == "poseidon":
		# Gold collar and foot, with a golden trident for a stopper.
		var gold := {"G": Color("#FFD04A"), "D": Color("#C98A1C"), "K": Color("#6B430A")}
		_stamp(img, [
			"..K.....K.....K..",
			".KGK...KGK...KGK.",
			".KGK...KGK...KGK.",
			".KGK...KGK...KGK.",
			".KGK...KGK...KGK.",
			".KGGKKKKGKKKKGDK.",
			"..KGGGGGGGGGGDK..",
			"...KKKKGGDKKKK...",
			"......KGDK.......",
			"......KGDK.......",
			"......KGDK.......",
			"...KKKKKKKKKKK...",
			"...KGGGGGGGGDK...",
			"...KKKKKKKKKKK...",
		], Vector2i(8, 1), gold)
	else:
		_stamp(img, [
			"..KKKKKK..",
			"..KCCCDK..",
			"..KCCCDK..",
			"..KCCCDK..",
			"OOOOOOOOOO",
			"OggggggggO",
			"OOOOOOOOOO",
		], Vector2i(11, 5), {"K": Color("#5A3618"), "C": Color("#D7A062"), "D": Color("#A87240"), "O": pal[3], "g": glass})
	var badge: Array = def["badge"]
	_stamp(img, badge, Vector2i(13, 23 + (7 - badge.size()) / 2), def["colors"])
	return img
