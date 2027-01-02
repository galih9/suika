class_name ShowcaseIsland
extends RefCounted

## The finished island the magic word opens (see RedeemModal): every building and decoration, every kind of
## land, all eight grand buildings open, and a full wallet. It's only a visit: SaveManager keeps the player's own
## progress aside and never writes this one down (see SaveManager.start_visit).

const MAGIC_WORD := "YESSIR99"
const CASH := 1000000
const RUBIES := 250000

## The island seen from straight above, a letter a tile: x goes right (down-right on screen), y goes down
## (down-left). The letter of an item stands on its anchor (see ITEMS), "-" marks the other tiles it covers,
## ":" is a Pier, "." is empty and " " isn't land.
const MAP: Array[String] = [
	"..V---------S...E-E-E-E-M-.M-U...U...UM-d.d..........Y-.....x......y...Y-.......",
	"..----------....----------.--..U...U..--F...C-....pp.--...y...R-.....v.--...x...",
	"..----------....E-P..PE-.....X--------..F...--....pp............................",
	"S.----------....--I--.--M-M-.---------M-F.....ggx.ppJ------------------------...",
	"..----------S..sGP---n.G----.-----------Fgg.p.....pp-------------------------.y.",
	"S.----------......---.....U.U---------..F..Lplg...pp-------------------------...",
	"..----------.n.S.ln..lq-M-...---------M-Fd..p.....pp-------------------------...",
	".S----------nk-.r-....----M-.-----------FFFFpFFF..pp-------------------------...",
	"S.----------.--....cpc....--.---------..K.K.p.BKy.pp-------------------------.x.",
	"..----------S..0c.9.p.e-M-..U---------M-.v.OpO....pp-------------------------...",
	".S----------.....Z-fpf..--U..-----------K...p..K..pp-------------------------...",
	"S.----------sz-.B--fpfZ-...M-..G.p.n.4...R-.p.R-..pp-------------------------...",
	"..----------.--S...fpf--F..--..FlplZ-.Z-....p.....pp-------------------------.Y-",
	".S----------S...FFFfpfFFFUwU.U.F.p.--G--K...p.v..vpp-------------------------.--",
	"S.----------.i*i.4..p..BFU.UwU.F.p.t......KOpO.K..pp-------------------------...",
	"ispppppppppppppp0.blplb.FFFFFFFFlplFFFFF....p.....pp-------------------------...",
	"Gffufflplffuffchhhuupuhh?--cffuBcpH.cuHuxY-vp.Y-..pp-------------------------...",
	"h%-c)-.p.(-c%-6hh*ffpf*h---f$-58upu.q-.c.--.px--..pp-------------------------.v.",
	"5--t--lpl--t--8hHfppppfH---t--clcpcn--ncx.l.p.l...pp-------------------------...",
	"pppppppppppppppppppN-ppppppppppppppppppppppppppppppp-------------------------...",
	"ppppppppppppppppppp--ppppppppppppppppppppppppppppppp-------------------------...",
	"6^n>n<o7n123ntcBnfppppfnc~-tp}-{A-*&-*GcxY-vpv.x..pp-------------------------.y.",
	"cpppppppppppppppp*ffff*h6--4pcfl6.t--u5c.--.pxY-..pp-------------------------...",
	"lfl+-lf=-ffl+-l=-huuuuhhofffpfff!c*uu*#@x..xp.--..pp-------------------------...",
	"...--.......--..........hc.0p0.cD-------mG.T-.mm..pp-------------------------..x",
	"........................h.4fpfq---------.]-.p.[-y.pp-------------------------...",
	"........................h.9npf----------m--LpL--..pp-------------------------...",
	".W-------------------....r-fpn..--------.lj.p..m..pp-------------------------.v.",
	".--------------------...h..Bpf4c--------mI--pjjm..ppp...ppppppppppppppppppppp...",
	".--------------------...h.e-pb..--------.---p.Pm.xppp...ppppppppppppppppppppp...",
	".--------------------...hb.lpl90--------m---pLjm......................pp........",
	".--------------------...h0.9p7B.--------P.jjp.lm..............v.......ppy.......",
	".--------------------...yanLpppppppppppppppppppp...d..............g...pp",
	".--------------------...Q-y.p.aybc.upulcGclupubc.............d.......Bpp",
	".--------------------...--B.p8Q-.q-HpHn...nHpHq-..;-------------------pp",
	".--------------------...ya..pa--.--fpf.....fpf--..--------------------pp",
	".--------------------...Q-a.py..Gc.upu...c.upuBcg.--------------------pp",
	".--------------------...--Q-p.q-.q-fpf....nfpfq-..--------------------pp",
	".--------------------...y.--py--B--fpf..G..fpf--..--------------------pp",
	".--------------------...b.=-p+-y*c.A-.lc*clA-..c..--------------------pp",
	".--------------------.......:--.                ..--------------------pp",
	".--------------------...._--:/..                .d--------------------pp",
	".--------------------....---:|-.                ..--------------------pp",
	".--------------------....---:--.                ..--------------------pp",
	".--------------------.....:::::.                ..--------------------pp",
	".--------------------.....:::::.                ..--------------------pp",
	".--------------------.....:::::.                g.--------------------pp",
	"................................                ..--------------------pp",
	"                        K..O...K.....O....K..Opp..--------------------pp",
	"                        ......................pp..--------------------pp",
	"                        ..--------------------pp..--------------------pp",
	"                        ..--------------------pp.d--------------------pp",
	"                        ..--------------------pp..--------------------pp",
	"                        ..--------------------pp..--------------------pp",
	"                        O.--------------------pppppppppppppppppppppppppp",
	"                        ..--------------------ppb...B.....g....B....b.pp",
	"                        ..--------------------pp..pppppppppppppppppppppppppppppp",
	"                        ..--------------------ppy.pppppppppppppppppppppppppppppp",
	"                        K.--------------------pp..pp....a.......y.......a.......",
	"                        ..--------------------ppQ-pp-------------------------.y.",
	"                        ..--------------------pp--pp-------------------------...",
	"                        ..--------------------pp.app-------------------------.Q-",
	"                        O.--------------------pp..pp-------------------------.--",
	"                        ..--------------------pp..pp-------------------------..a",
	"                        ..--------------------pp..pp-------------------------...",
	"                        ..--------------------ppy.pp-------------------------...",
	"                        K.--------------------pp..pp-------------------------...",
	"                        ..--------------------ppQ-pp-------------------------.y.",
	"                        ..--------------------pp--pp-------------------------...",
	"                        ..--------------------pp.app-------------------------.Q-",
	"                        pppppppppppppppppppppppp..pp-------------------------.--",
	"                        O...K....O...pp..K...Opp..pp-------------------------..a",
	"                                                ..pp-------------------------...",
	"                                                y.pp-------------------------...",
	"                                                ..pp-------------------------...",
	"                                                Q-pp-------------------------.y.",
	"                                                --pp-------------------------...",
	"                                                .app-------------------------.Q-",
	"                                                ..pp-------------------------.--",
	"                                                ..pp-------------------------..a",
	"                                                ..pp-------------------------...",
	"                                                y.pp-------------------------...",
	"                                                ..pp-------------------------...",
	"                                                ..pp-------------------------.y.",
	"                                                ..pp............................",
	"                                                a.pppppppppppppppppppppppppppppp",
	"                                                ..pppppppppppppppppppppppppppppp",
	"                                                ..pp....y.......a.......y......a",
]
const PIER := ":"
## Letter -> item id (see MergeBoard.ITEM_TEXTURES).
const ITEMS := {"p": 14, "h": 15, "f": 23, "F": 24, "b": 9, "B": 33, "G": 34, "P": 22, "m": 28, "c": 12, "l": 27, "n": 25, "t": 13, "o": 11, "S": 65, "i": 66, "s": 49, "U": 62, "w": 63, "y": 68, "a": 69, "x": 71, "v": 72, "j": 74, "L": 75, "H": 77, "u": 78, "g": 80, "d": 81, "O": 83, "K": 84, "*": 50, "1": 19, "2": 20, "3": 21, "4": 38, "5": 39, "6": 40, "7": 41, "8": 42, "9": 45, "0": 44, "!": 0, "@": 1, "#": 2, "<": 3, ">": 4, "^": 5, "{": 30, "M": 61, "Q": 67, "Y": 70, "C": 79, "k": 43, "q": 47, "z": 64, "E": 10, "N": 26, "(": 6, ")": 7, "%": 8, "[": 16, "]": 17, "&": 29, "~": 32, "Z": 35, "$": 36, "+": 86, "T": 73, "A": 76, "R": 82, "e": 46, "r": 48, "}": 31, "=": 103, "I": 18, "?": 37, "D": 87, "X": 101, "V": 102, "W": 104, "J": 105, ";": 106, "/": 107, "|": 108, "_": 109}
## Items that stand on the piers, and those without a letter: x, y, item id.
const DECK: Array[Vector3i] = [Vector3i(26, 44, 50), Vector3i(30, 44, 50), Vector3i(26, 46, 50), Vector3i(30, 46, 50), Vector3i(27, 45, 25), Vector3i(29, 45, 25), Vector3i(28, 46, 39), Vector3i(27, 44, 68), Vector3i(29, 44, 68),
	Vector3i(64, 1, 110), Vector3i(65, 1, 111), Vector3i(67, 1, 112),
	Vector3i(63, 2, 113), Vector3i(60, 1, 114), Vector3i(73, 0, 115),
	Vector3i(62, 32, 116), Vector3i(64, 30, 117), Vector3i(58, 30, 118),
	Vector3i(78, 22, 119), Vector3i(77, 18, 120), Vector3i(77, 14, 121),
	Vector3i(77, 8, 122), Vector3i(77, 10, 123), Vector3i(77, 5, 124),
	Vector3i(77, 27, 125), Vector3i(77, 24, 126), Vector3i(77, 0, 127),
	Vector3i(75, 30, 128), Vector3i(73, 30, 129), Vector3i(77, 29, 130),
	Vector3i(0, 1, 131), Vector3i(13, 4, 132), Vector3i(67, 30, 133),
	Vector3i(15, 7, 134), Vector3i(13, 9, 135), Vector3i(13, 0, 136),
	Vector3i(49, 1, 137), Vector3i(25, 11, 138), Vector3i(46, 0, 139),
	Vector3i(49, 55, 140), Vector3i(48, 52, 141), Vector3i(48, 31, 142),
	Vector3i(50, 55, 143), Vector3i(48, 49, 144), Vector3i(52, 31, 145),
	Vector3i(51, 55, 146), Vector3i(48, 47, 147), Vector3i(55, 0, 148),
	Vector3i(53, 55, 149), Vector3i(48, 44, 150), Vector3i(38, 35, 151),
	Vector3i(54, 55, 152), Vector3i(48, 42, 153), Vector3i(55, 31, 154),
	Vector3i(55, 55, 155), Vector3i(48, 39, 156), Vector3i(47, 4, 157),
	Vector3i(56, 55, 158), Vector3i(48, 37, 159), Vector3i(41, 1, 160),
	Vector3i(48, 14, 161), Vector3i(48, 22, 162), Vector3i(53, 28, 163),
	Vector3i(26, 50, 164), Vector3i(52, 59, 165)]
## The look of each plot, by row. -1 isn't land.
const LOOKS: Array = [
	[2, 2, 0, 1, 1, 7, 4, 4, 4, 4],
	[2, 2, 0, 1, 1, 8, 4, 4, 4, 4],
	[0, 0, 0, 0, 6, 4, 4, 4, 4, 4],
	[9, 9, 9, 0, 6, 5, 4, 4, 4, 4],
	[9, 9, 9, 3, 6, 6, 7, 7, 7],
	[9, 9, 9, 9, -1, -1, 7, 7, 7],
	[-1, -1, -1, 8, 8, 8, 7, 7, 7],
	[-1, -1, -1, 8, 8, 8, 3, 3, 3, 3],
	[-1, -1, -1, 8, 8, 8, 3, 3, 3, 3],
	[-1, -1, -1, -1, -1, -1, 3, 3, 3, 3],
	[-1, -1, -1, -1, -1, -1, 3, 3, 3, 3],
]


## Whether the player typed the magic word. Capitals and spaces around it don't matter.
static func is_magic_word(text: String) -> bool:
	return text.strip_edges().to_upper() == MAGIC_WORD


static func plots() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for y in range(LOOKS.size()):
		for x in range((LOOKS[y] as Array).size()):
			if int(LOOKS[y][x]) >= 0:
				out.append(Vector2i(x, y))
	return out


## Plot -> look. Spring is left out, as in the save.
static func looks() -> Dictionary:
	var out := {}
	for plot in plots():
		var look := int(LOOKS[plot.y][plot.x])
		if look != MergeBoard.Land.SPRING:
			out[plot] = look
	return out


static func items() -> Dictionary:
	var out := {}
	for y in range(MAP.size()):
		for x in range(MAP[y].length()):
			if ITEMS.has(MAP[y][x]):
				out[Vector2i(x, y)] = int(ITEMS[MAP[y][x]])
	for d in DECK:
		out[Vector2i(d.x, d.y)] = d.z
	return out


static func piers() -> Dictionary:
	var out := {}
	for y in range(MAP.size()):
		for x in range(MAP[y].length()):
			if MAP[y][x] == PIER:
				out[Vector2i(x, y)] = 1
	return out


## Every grand building is finished.
static func grand() -> Dictionary:
	var out := {}
	var all := items()
	for cell in all:
		if MergeGrand.BUILDINGS.has(all[cell]):
			out[cell] = {"phase": MergeGrand.phase_count(all[cell]), "work": 0.0, "hired": 0}
	return out
