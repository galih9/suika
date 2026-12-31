extends SceneTree

## Generates what shines at night on the Merge island: for each item with a light, a picture the size
## of its own sheet holding only its lit windows, bulbs and flames (see shaders/night_item.gdshader).
## Run from the project folder:
##   godot --headless --path . --script res://tools/generate_night_assets.gd
## The items' own pictures are only read. Output goes to res://assets/merge/night/. Files that already
## exist are left alone; to draw some again: ... -- --only=bakery.png,cafe.png

const DIR := "res://assets/merge/"
const BULB := [".YY.", "YWWY", "YWWY", ".YY."]
const TINY := ["Y", "W"]
const COLORS := {"Y": Color("#FFC95C"), "W": Color("#FFF6CF"), "K": Color("#4A3020")}

## "frames": how many across and down. "parts": [kind of pixel, area in the frame, what to do with
## them]. "stamps": bulbs that only hang there at night: [pattern, x, y].
const ITEMS := {
	"juice_1": {"stamps": [[BULB, 20, 21]]},
	"juice_2": {"stamps": [[BULB, 20, 21]]},
	"juice_3": {"stamps": [[BULB, 14, 21]]},
	"juice_4": {"stamps": [[BULB, 30, 26], [BULB, 30, 51]]},
	"juice_5": {"stamps": [[BULB, 26, 45], [BULB, 39, 51], [BULB, 27, 74]]},
	"juice_6": {"parts": [["glass", Rect2i(0, 80, 64, 24), "warm"], ["bright", Rect2i(36, 82, 24, 20), "keep"]], "stamps": [[BULB, 30, 62]]},
	"dojo_1": {"parts": [["paper", Rect2i(38, 54, 18, 20), "paper"], ["dark", Rect2i(17, 60, 7, 15), "warm"]]},
	"dojo_2": {"parts": [["paper", Rect2i(38, 74, 18, 22), "paper"], ["dark", Rect2i(17, 78, 7, 15), "warm"], ["dark", Rect2i(20, 52, 26, 12), "warm"]]},
	"grill": {"parts": [["bright", Rect2i(20, 42, 24, 14), "keep"], ["bright", Rect2i(19, 32, 7, 8), "keep"]], "stamps": [[BULB, 46, 44]]},
	"fruit_1": {"stamps": [[BULB, 21, 17]]},
	"fruit_2": {"parts": [["glass", Rect2i(6, 10, 36, 30), "cool"], ["bright", Rect2i(6, 16, 32, 22), "keep"]]},
	"fruit_3": {"stamps": [[BULB, 24, 45], [BULB, 38, 50], [BULB, 53, 48]]},
	"orchard": {"stamps": [[TINY, 14, 22], [TINY, 21, 28], [TINY, 27, 13], [TINY, 35, 20], [TINY, 30, 34], [TINY, 41, 28], [TINY, 48, 19], [TINY, 54, 27], [TINY, 38, 38], [TINY, 9, 29]]},
	"bakery": {"parts": [["glass", Rect2i(8, 50, 48, 26), "warm"], ["bright", Rect2i(14, 56, 16, 18), "keep"]]},
	"cafe": {"parts": [["mint", Rect2i(42, 38, 14, 18), "warm"], ["glass", Rect2i(50, 38, 14, 22), "warm"], ["pale", Rect2i(38, 4, 24, 19), "sign"], ["yellow", Rect2i(24, 33, 5, 5), "keep"], ["yellow", Rect2i(68, 33, 5, 5), "keep"]]},
	"boat_shop": {"frames": Vector2i(2, 2), "parts": [["glass", Rect2i(8, 36, 50, 28), "warm"]]},
	"vending_1": {"parts": [["glass", Rect2i(8, 12, 11, 16), "keep"], ["bright", Rect2i(8, 15, 9, 13), "keep"], ["pale", Rect2i(8, 12, 11, 14), "keep"]]},
	"vending_2": {"parts": [["glass", Rect2i(8, 12, 11, 16), "keep"], ["bright", Rect2i(8, 15, 9, 13), "keep"], ["pale", Rect2i(8, 12, 11, 14), "keep"]]},
	"vending_3": {"parts": [["glass", Rect2i(8, 12, 11, 16), "keep"], ["bright", Rect2i(8, 15, 9, 13), "keep"], ["pale", Rect2i(8, 12, 11, 14), "keep"]]},
	"lantern": {"parts": [["yellow", Rect2i(8, 22, 16, 6), "keep"]]},
	"campfire": {"frames": Vector2i(4, 1), "parts": [["fire", Rect2i(20, 8, 24, 35), "keep"]]},
	"fairy_lights": {"frames": Vector2i(4, 8), "parts": [["bright", Rect2i(0, 0, 32, 7), "keep"], ["bright", Rect2i(0, 7, 14, 30), "keep"], ["bright", Rect2i(18, 7, 14, 30), "keep"]]},
	"decor_lanterns": {"parts": [["bright", Rect2i(1, 6, 12, 23), "keep"], ["bright", Rect2i(18, 16, 13, 23), "keep"]]},
	"decor_portal": {"frames": Vector2i(4, 1), "parts": [["blue", Rect2i(9, 16, 25, 40), "keep"]]},
	"decor_obelisk": {"parts": [["blue", Rect2i(9, 14, 14, 36), "keep"]]},
	"decor_crypt": {"parts": [["green", Rect2i(8, 0, 48, 62), "keep"]]},
	"decor_igloo": {"parts": [["dark", Rect2i(12, 28, 16, 24), "warm"]]},
	"dock_1": {"stamps": [[BULB, 17, 17]]},
	"dock_2": {"parts": [["glass", Rect2i(42, 58, 7, 8), "warm"]], "stamps": [[BULB, 21, 58], [BULB, 31, 62]]},
	"dock_3": {"parts": [["glass", Rect2i(31, 76, 24, 18), "warm"], ["glass", Rect2i(64, 80, 10, 14), "warm"], ["glass", Rect2i(68, 94, 9, 13), "warm"], ["glass", Rect2i(50, 102, 5, 7), "warm"], ["yellow", Rect2i(19, 84, 5, 5), "keep"]], "stamps": [[BULB, 31, 97], [BULB, 42, 102]]},
	"festival_3": {"frames": Vector2i(3, 2), "parts": [
		["yellow", Rect2i(116, 40, 92, 88), "keep"], ["bright", Rect2i(146, 66, 50, 58), "keep"], ["yellow", Rect2i(82, 82, 12, 14), "keep"],
		["bright", Rect2i(38, 90, 50, 34), "keep"], ["bright", Rect2i(48, 134, 106, 54), "keep"], ["pale", Rect2i(148, 50, 22, 22), "keep"],
	]},
}

var _only: PackedStringArray = []


func _init() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--only="):
			_only = arg.substr(7).split(",", false)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR + "night"))
	for item in ITEMS.keys():
		var path := ProjectSettings.globalize_path(DIR + "night/%s.png" % item)
		if _only.has(item + ".png") or (_only.is_empty() and not FileAccess.file_exists(path)):
			_draw(item).save_png(path)
	print("Night assets written to ", DIR, "night/")
	quit()


func _draw(item: String) -> Image:
	var def: Dictionary = ITEMS[item]
	var art := Image.load_from_file(ProjectSettings.globalize_path(DIR + item + ".png"))
	art.convert(Image.FORMAT_RGBA8)
	var out := Image.create(art.get_width(), art.get_height(), false, Image.FORMAT_RGBA8)
	var frames: Vector2i = def.get("frames", Vector2i.ONE)
	var size := art.get_size() / frames
	for fy in range(frames.y):
		for fx in range(frames.x):
			var corner := Vector2i(fx, fy) * size
			for part in def.get("parts", []):
				var area: Rect2i = part[1]
				for y in range(area.position.y, mini(area.end.y, size.y)):
					for x in range(area.position.x, mini(area.end.x, size.x)):
						var c := art.get_pixelv(corner + Vector2i(x, y))
						if c.a > 0.5 and _is(part[0], c):
							out.set_pixelv(corner + Vector2i(x, y), _shine(part[2], c))
			for stamp in def.get("stamps", []):
				for y in range((stamp[0] as Array).size()):
					var row := String(stamp[0][y])
					for x in range(row.length()):
						if COLORS.has(row[x]):
							out.set_pixelv(corner + Vector2i(int(stamp[1]) + x, int(stamp[2]) + y), COLORS[row[x]])
	return out


static func _is(kind: String, c: Color) -> bool:
	match kind:
		"glass":
			return c.b > 0.8 and c.b > c.g and c.g > c.r and c.r > 0.35
		"mint":
			return c.g > 0.7 and c.g > c.r + 0.1 and c.b > c.r
		"pale":
			return c.v > 0.9 and c.s < 0.2
		"paper":
			return c.v > 0.75 and c.s < 0.25
		"dark":
			return c.v < 0.35
		"yellow":
			return c.r > 0.9 and c.g > 0.65 and c.s > 0.1
		"fire":
			return c.r > 0.88 and c.s > 0.6
		"blue":
			return c.b > 0.7 and c.s > 0.45
		"green":
			return c.g > 0.8 and c.g > c.b + 0.25 and c.g > c.r
		"bright":
			return c.v > 0.8 and c.s > 0.35 and not _is("glass", c)
	return false


static func _shine(how: String, c: Color) -> Color:
	match how:
		"warm":  # Somebody's home: the lighter the glass, the brighter.
			return Color("#FFE9A0") if c.v > 0.98 or c.s < 0.25 else Color("#FFC860") if c.v > 0.5 else Color("#F2A33C")
		"paper":  # Light behind a paper wall.
			return Color("#FFD98C") if c.v > 0.88 else Color("#F4BC66")
		"cool":
			return c.lerp(Color("#EAFBFF"), 0.35)
		"sign":
			return Color("#FFF7E0")
	return c
