extends SceneTree

## Generates the Merge island's rubies (3 levels) and the potions of the Ruby Shop.
## Run from the project folder:
##   godot --headless --path . --script res://tools/generate_ruby_assets.gd
## Output goes to res://assets/merge/. Files that already exist are left alone, so they can be
## touched up by hand; to draw some again: ... -- --only=ruby_1.png,potion_fire.png
##
## A ruby is a row of 4 frames of 32x40: still, then a glint running over it. The ground point is
## pixel (16, 32), like every one-tile item. The gems are small 3D models, tipped over onto one side and
## drawn from the same angle as the buildings, so they lie on the ground instead of facing the camera.

const DIR := "res://assets/merge/"
const FRAMES := 4

const OUTLINE := Color("#5A0A22")
## From the darkest facet to the brightest. Only the glint reaches the last one, white.
const TONES := [Color("#7E0F30"), Color("#9C1236"), Color("#BE1A3E"), Color("#DC2A4A"), Color("#F0425C"), Color("#FB6C80"), Color("#FF9DAA"), Color("#FFDCE2"), Color("#FFFFFF")]
const GLINT := Color("#FFFFFF")
const SHADOW := Color(0.1, 0.12, 0.1, 0.28)

## A cut gem in 3D, point down, as rings of 6 corners: [radius, height]. The girdle is 1 wide.
const TABLE := [0.62, 0.36]
const GIRDLE := [1.0, 0.0]
const POINT := -1.25
const SIDES := 6
## How far it leans over: 1 is flat on its side, 0 upright on its point.
const LEAN := 0.36
## Where the light comes from: over the viewer's left shoulder, like on the buildings.
const LIGHT := Vector3(-0.1, 0.62, 0.78)

## Each gem: where its middle lies (u, v on the ground, in the island's iso units), its size, and which
## way it has tipped over (degrees; 0 is towards u, lower right, and 90 towards v, lower left).
const RUBIES := {
	1: [[0.0, 0.0, 3.1, 125.0]],
	2: [[0.0, 0.0, 4.4, 125.0]],
	3: [[0.6, -3.6, 2.6, -30.0], [-0.6, -0.6, 5.0, 125.0], [0.2, 3.2, 2.7, 125.0]],
}

var _only: PackedStringArray = []


func _init() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--only="):
			_only = arg.substr(7).split(",", false)
	for level in RUBIES:
		_save(_ruby(RUBIES[level]), "ruby_%d.png" % level)
	_save(_sign_potion(FIRE_LIQUID, NO_FIRE, SIGN), "potion_fire.png")
	_save(_sign_potion(TELEPORT_LIQUID, SWIRL, SWIRL_COLORS), "potion_teleport.png")
	_save(_sign_potion(PURGATORY_LIQUID, SKULL, SKULL_COLORS), "potion_purgatory.png")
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
		var faces: Array = gems.map(_faces)
		for i in range(gems.size()):
			_ground_shadow(img, faces[i], Vector2(gems[i][0], gems[i][1]))
		for f in faces:
			_draw_gem(img, f, frame)
		sheet.blit_rect(img, Rect2i(0, 0, 32, 40), Vector2i(frame * 32, 0))
	return sheet


## Ground (u, v) and height to picture pixels, the same way the buildings are drawn.
static func _iso(p: Vector3) -> Vector2:
	return Vector2(16.0 + 2.0 * p.x - 2.0 * p.y, 32.0 + p.x + p.y - 2.45 * p.z)


## The facets of a gem leaning over on the ground, as {"at": corners, "normal", "kind"}. Kind 0 is the
## flat top, 1 the band round it, 2 the pointed body.
static func _faces(gem: Array) -> Array:
	var tip := deg_to_rad(float(gem[3]))
	# Half a facet off, so that a facet and not an edge points down.
	var ring := func(def: Array, i: int) -> Vector3:
		var a := tip + TAU * (float(i) + 0.5) / SIDES
		return Vector3(cos(a) * def[0], sin(a) * def[0], def[1])
	var raw: Array = []
	var top: Array = []
	for i in range(SIDES):
		top.append(ring.call(TABLE, i))
		raw.append([1, [ring.call(TABLE, i), ring.call(TABLE, i + 1), ring.call(GIRDLE, i + 1), ring.call(GIRDLE, i)]])
		raw.append([2, [ring.call(GIRDLE, i), ring.call(GIRDLE, i + 1), Vector3(0.0, 0.0, POINT)]])
	raw.append([0, top])
	var axis := Vector3(-sin(tip), cos(tip), 0.0)
	var angle := atan2(-POINT, cos(PI / SIDES)) * LEAN
	var middle := Vector3.ZERO
	var low := INF
	for f in raw:
		f[1] = (f[1] as Array).map(func(p: Vector3) -> Vector3: return p.rotated(axis, angle) * float(gem[2]))
		for p in f[1]:
			low = minf(low, p.z)
	# Centred on the ground it covers.
	var box := Rect2(Vector2(raw[0][1][0].x, raw[0][1][0].y), Vector2.ZERO)
	for f in raw:
		for p in f[1]:
			box = box.expand(Vector2(p.x, p.y))
	middle = Vector3(box.get_center().x - float(gem[0]), box.get_center().y - float(gem[1]), low)
	return raw.map(func(f: Array) -> Dictionary:
		var at: Array = (f[1] as Array).map(func(p: Vector3) -> Vector3: return p - middle)
		var normal: Vector3 = (at[1] - at[0]).cross(at[2] - at[0]).normalized()
		var centre := Vector3.ZERO
		for p in at:
			centre += p / at.size()
		var inside := Vector3(gem[0], gem[1], -low * 0.8)
		if normal.dot(centre - inside) < 0.0:
			normal = -normal
		return {"at": at, "normal": normal, "kind": f[0]}
	)


## The gem's own shape laid flat on the ground, a little towards the right. Drawn a bit small, and up
## against the gem, so the gem sits on it instead of floating over it.
static func _ground_shadow(img: Image, faces: Array, middle: Vector2) -> void:
	for f in faces:
		var flat := PackedVector2Array((f["at"] as Array).map(func(p: Vector3) -> Vector2: 
			var q := middle + (Vector2(p.x, p.y) - middle) * 0.8
			return _iso(Vector3(q.x + p.z * 0.1, q.y - p.z * 0.25, 0.0)) + Vector2(0.0, -1.0)))
		for y in range(40):
			for x in range(32):
				if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), flat):
					_put(img, x, y, SHADOW)


func _draw_gem(img: Image, faces: Array, frame: int) -> void:
	var toward := Vector3(1.0, 1.0, 0.816).normalized()  # To the viewer.
	var shape := {}
	for f in faces:
		if (f["normal"] as Vector3).dot(toward) <= 0.01:
			continue
		var flat := PackedVector2Array((f["at"] as Array).map(_iso))
		var tone := _tone(f, frame)
		for y in range(40):
			for x in range(32):
				if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), flat):
					shape[Vector2i(x, y)] = TONES[tone]
	# Corners that stick out by a pixel or two look like stray dots.
	for p in shape.keys().filter(func(q: Vector2i) -> bool: return _run(shape, q, Vector2i.RIGHT) < 3 or _run(shape, q, Vector2i.DOWN) < 3):
		shape.erase(p)
	var right := Vector2i(-1, 40)
	for p in shape:
		var edge := false
		for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			edge = edge or not shape.has(p + d)
		_put(img, p.x, p.y, OUTLINE if edge else shape[p])
		if p.y < right.y or (p.y == right.y and p.x > right.x):
			right = p
	if frame == 3:
		_stamp(img, [".W.", "WWW", ".W."], right + Vector2i(-2, -1), {"W": GLINT})


## How many filled pixels there are in a row through this one.
static func _run(shape: Dictionary, at: Vector2i, way: Vector2i) -> int:
	var count := 1
	for side in [way, -way]:
		var p: Vector2i = at + side
		while shape.has(p):
			count += 1
			p += side
	return count


## How bright a facet is. The glint is the light moving from one facet to the next.
static func _tone(f: Dictionary, frame: int) -> int:
	var normal: Vector3 = f["normal"]
	var lit := maxf(normal.dot(LIGHT.normalized()), 0.0)
	var tone := int(lit * 6.5 - 1.6) + (3 if f["kind"] == 0 else 1 if f["kind"] == 1 else 0)
	if f["kind"] == 2:
		# The pointed body is turned away from the light: lighter to the left, darker to the right.
		tone = 1 + int(clampf(0.5 - normal.x * 0.55 + normal.y * 0.25, 0.0, 0.99) * 4.0)
	tone = clampi(tone, 0, TONES.size() - 2)
	if frame == 1 and f["kind"] == 1 and normal.y > normal.x:
		tone += 2
	elif frame == 2 and f["kind"] == 0:
		tone += 2
	elif frame == 3 and f["kind"] == 1 and normal.x > normal.y:
		tone += 2
	return clampi(tone, 0, TONES.size() - 1)


# --- Potion ------------------------------------------------------------------------------------

const FIRE_LIQUID := [Color("#FFB52E"), Color("#FFE08A"), Color("#DB7F14"), Color("#6A2E08")]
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


const TELEPORT_LIQUID := [Color("#38B6EE"), Color("#9BE8FF"), Color("#2783C9"), Color("#173A73")]
const SWIRL_COLORS := {"P": Color("#3B2A8C"), "V": Color("#7A5BE0"), "W": Color("#F2FDFF"), "C": Color("#8DF0FF")}
## A portal: a spiral of light.
const SWIRL := [
	".....PPPPP.....",
	"...PPWWWWWPP...",
	"..PWWWVVVWWWP..",
	".PWWVVVVVVVWWP.",
	".PWVVVCCCVVVWP.",
	"PWWVVCCWCCVVVWP",
	"PWVVCCVVWCCVVWP",
	"PWVVCWVVVWCVVVP",
	"PWVVCWVWWWCVVVP",
	"PWWVVCWWWCVVVVP",
	".PWVVVCCCVVVVP.",
	".PWWVVVVVVVVWP.",
	"..PWWWVVVVWWP..",
	"...PPWWWWWPP...",
	".....PPPPP.....",
]
const PURGATORY_LIQUID := [Color("#A3142F"), Color("#FF6A3D"), Color("#6E0A24"), Color("#2A0612")]
const SKULL_COLORS := {"K": Color("#2A0612"), "W": Color("#FFF3E2"), "S": Color("#D9B9A6"), "R": Color("#FF4A2E"), "H": Color("#FFB02E")}
## A horned skull with burning eyes.
const SKULL := [
	"HH...........HH",
	"HHH.KKKKKKK.HHH",
	".HHKWWWWWWWKHH.",
	"..KWWWWWWWWSK..",
	".KWWWWWWWWWWSK.",
	".KWKKKWWWKKKSK.",
	".KWKRRKWKRRKSK.",
	".KWKKRKWKRKKSK.",
	".KWWKKWWWKKWSK.",
	"..KWWWWKWWWSK..",
	"...KWWKKKWSK...",
	"...KWWWWWWSK...",
	"...KWKWKWKSK...",
	"...KSKSKSKSK...",
	"....KKKKKKK....",
]


## The other potions' flask, only wider, so the sign on it can be read.
func _sign_potion(liquid: Array, picture: Array, colors: Dictionary) -> Image:
	var img := Image.create(32, 40, false, Image.FORMAT_RGBA8)
	var glass: Color = liquid[1].lerp(Color("#EAF6FF"), 0.7)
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
			var c: Color = liquid[0]
			if edge:
				c = liquid[3]
			elif y < 15:
				c = glass
			elif y == 15:
				c = liquid[1]
			elif x > 15 + h - 4 or y > 33:
				c = liquid[2]
			_put(img, x, y, c)
	_stamp(img, [
		"..KKKKKK..",
		"..KCCCDK..",
		"..KCCCDK..",
		"..KCCCDK..",
		"OOOOOOOOOO",
		"OggggggggO",
		"OOOOOOOOOO",
	], Vector2i(11, 3), {"K": Color("#5A3618"), "C": Color("#D7A062"), "D": Color("#A87240"), "O": liquid[3], "g": glass})
	_stamp(img, picture, Vector2i(8, 17), colors)
	return img
