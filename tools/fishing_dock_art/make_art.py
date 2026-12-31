"""Draws the three levels of the Fishing Dock (Hook a Fish) and the fishing cats' rods.

python3 tools/fishing_dock_art/make_art.py [output folder, assets/merge by default]

Each picture is 32 px wide per tile. Like the Pier it stands on water: the deck lies level with the
land and its posts hang 8 px (MergeBoard.PIER_DROP) below the footprint.
"""
import math
import os
import sys
from PIL import Image

DROP = 8
WOOD = ["#C98E58", "#A66F40", "#7F5230"]
DECK = ["#E3B57C", "#D3A067", "#B9834E"]
RIM = "#F2CD97"
SIDE = ["#A66F40", "#7F5230"]
LINE = "#40261A"
SEA = "#23406B"
SCALE = ["#FFA765", "#F5793F", "#D9562F", "#A93A28"]  # Roof: glint, scale, its shade, the gaps.
WALL = [["#FFF6E2", "#F0E3CB"], ["#E3D1B2", "#D3BE9C"]]  # Left face, right face: plank, gap.
TEAL = ["#2FA3A0", "#1F7A80", "#8FE0D2"]
ICE = ["#F4FDFF", "#CDEFFB", "#9AD3EE"]
GLASS = ["#D8F6FF", "#86D3F2", "#5CB4DE"]


def rgb(c, a=255):
    if isinstance(c, tuple):
        return c
    return tuple(int(c[i:i + 2], 16) for i in (1, 3, 5)) + (a,)


def mix(c, d, k):
    c, d = rgb(c), rgb(d)
    return tuple(round(c[i] + (d[i] - c[i]) * k) for i in range(3)) + (255,)


class Pic:
    """A canvas for n x n tiles. Points are (u, v, z): u runs down-right, v down-left, 8 to a tile."""

    def __init__(self, n, tall):
        self.n = n
        self.img = Image.new("RGBA", (32 * n, tall))
        self.c = (16.0 * n, tall - 8.0 * n - DROP)

    def p(self, u, v, z=0.0):
        return (self.c[0] + 2 * (u - v), self.c[1] + u + v - z)

    def layer(self):
        return Image.new("RGBA", self.img.size)

    def add(self, one, line=None):
        """Lays a layer over the picture with a 1 px outline round it."""
        if line:
            w, h = one.size
            src, out = one.load(), self.img.load()
            for y in range(h):
                for x in range(w):
                    if src[x, y][3] == 0 and any(
                            0 <= x + dx < w and 0 <= y + dy < h and src[x + dx, y + dy][3] > 0
                            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                        out[x, y] = rgb(line)
        self.img.alpha_composite(one)

    def box(self, one, u, v, z, eu, ev, h, pal, top=None, left=None, right=None):
        """A box centred on (u, v), eu and ev from the middle to its sides. pal: top, left, right."""
        a, b, c, d = u - eu, u + eu, v - ev, v + ev
        panel(one, self.p(a, d, z), sub(self.p(b, d), self.p(a, d)), (0, -h), left or pal[1])
        panel(one, self.p(b, d, z), sub(self.p(b, c), self.p(b, d)), (0, -h), right or pal[2])
        o = self.p(a, c, z + h)
        panel(one, o, sub(self.p(b, c, z + h), o), sub(self.p(a, d, z + h), o), top or pal[0])


def sub(a, b):
    return (a[0] - b[0], a[1] - b[1])


def at(a, d, k):
    return (a[0] + d[0] * k, a[1] + d[1] * k)


def put(img, x, y, c):
    if c is not None and 0 <= x < img.width and 0 <= y < img.height:
        img.putpixel((int(x), int(y)), rgb(c))


def rect(img, x0, y0, x1, y1, c):
    for y in range(math.floor(y0), math.floor(y1) + 1):
        for x in range(math.floor(x0), math.floor(x1) + 1):
            put(img, x, y, c)


def line(img, a, b, c, w=1):
    n = max(abs(b[0] - a[0]), abs(b[1] - a[1]), 1)
    for i in range(math.ceil(n) + 1):
        x, y = at(a, sub(b, a), i / math.ceil(n))
        for k in range(w):
            put(img, math.floor(x), math.floor(y) + k, c)


def panel(img, o, ex, ey, paint):
    """The parallelogram from o along ex and ey. paint: a colour or a function of (s, t) in 0..1."""
    det = ex[0] * ey[1] - ex[1] * ey[0]
    if abs(det) < 1e-6:
        return
    xs = [o[0], o[0] + ex[0], o[0] + ey[0], o[0] + ex[0] + ey[0]]
    ys = [o[1], o[1] + ex[1], o[1] + ey[1], o[1] + ex[1] + ey[1]]
    for y in range(math.floor(min(ys)), math.ceil(max(ys)) + 1):
        for x in range(math.floor(min(xs)), math.ceil(max(xs)) + 1):
            q = (x + 0.5 - o[0], y + 0.5 - o[1])
            s = (q[0] * ey[1] - q[1] * ey[0]) / det
            t = (ex[0] * q[1] - ex[1] * q[0]) / det
            if 0 <= s < 1 and 0 <= t < 1:
                put(img, x, y, paint(s, t) if callable(paint) else paint)


def ball(img, cx, cy, rx, ry, pal):
    for y in range(math.floor(cy - ry), math.ceil(cy + ry) + 1):
        for x in range(math.floor(cx - rx), math.ceil(cx + rx) + 1):
            a, b = (x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry
            if a * a + b * b <= 1:
                k = a * 0.6 + b
                put(img, x, y, pal[0] if k < -0.35 else pal[2] if k > 0.45 else pal[1])


# ---- Parts ----------------------------------------------------------------------------------

def deck(pic):
    """The floor on its posts, the same boards, beam and posts as the Pier."""
    n, img = pic.n, pic.img
    half = 4.0 * n
    cx, cy = pic.c
    for x in range(32 * n):
        left = x < 16 * n
        along = x if left else 32 * n - 1 - x
        edge = int(cy) - 1 + (along + 1) // 2
        for k in range(1, 8):
            col = rgb(SIDE[0 if left else 1])
            if k == 3:
                col = LINE
            elif k > 3:
                if not 2 <= along % 8 <= 4:
                    if k > 5:
                        continue
                    col = (15, 61, 117, 115)
                elif k == 7:
                    col = "#E9FAFF"
                elif along % 8 == 4:
                    col = mix(col, "#000000", 0.25)
            put(img, x, edge + k, col)
    for y in range(int(cy) - 8 * n, int(cy) + 8 * n):
        for x in range(32 * n):
            qx, qy = x + 0.5 - cx, y + 0.5 - cy
            u, v = (qx * 0.5 + qy) * 0.5, (qy - qx * 0.5) * 0.5
            if abs(u) > half or abs(v) > half:
                continue
            w = v + half
            col = DECK[2] if w % 4 >= 3 else DECK[int(w / 4) % 2]
            if w % 4 < 3 and int(u + half + int(w / 4) * 5) % 11 == 0:
                col = DECK[2]  # Where two boards meet.
            d = half - max(abs(u), abs(v))
            put(img, x, y, LINE if d < 0.5 else RIM if d < 1.5 else col)


def post(pic, u, v, h=5):
    one = pic.layer()
    x, y = pic.p(u, v)
    x, y = math.floor(x) - 1, math.floor(y)
    rect(one, x, y - h, x + 1, y, WOOD[1])
    rect(one, x + 1, y - h + 1, x + 1, y, WOOD[2])
    rect(one, x, y - h, x + 1, y - h, RIM)
    rect(one, x, y - 2, x + 1, y - 2, "#FFF6E0")
    pic.add(one, LINE)


def barrel(pic, u, v, fish=()):
    one = pic.layer()
    x, y = pic.p(u, v)
    x, y = math.floor(x), math.floor(y)
    rect(one, x - 4, y - 7, x + 3, y, WOOD[1])
    rect(one, x - 4, y - 7, x - 3, y, WOOD[0])
    rect(one, x + 2, y - 7, x + 3, y, WOOD[2])
    rect(one, x - 3, y + 1, x + 2, y + 1, WOOD[2])
    rect(one, x - 4, y - 5, x + 3, y - 5, TEAL[1])
    rect(one, x - 4, y - 1, x + 3, y - 1, TEAL[1])
    rect(one, x - 3, y - 9, x + 2, y - 8, ICE[1])
    rect(one, x - 4, y - 8, x + 3, y - 8, ICE[0])
    pic.add(one, LINE)
    for i, col in enumerate(fish):  # Tails sticking out of the ice.
        fx = x - 3 + i * 3
        for dx, dy in ((0, -9), (0, -10), (-1, -12), (1, -12), (0, -11), (-1, -11), (1, -11)):
            put(pic.img, fx + dx, y + dy, mix(col, "#FFFFFF", 0.25) if dx < 0 else col)


def bucket(pic, u, v, col="#5CB4DE"):
    one = pic.layer()
    x, y = pic.p(u, v)
    x, y = math.floor(x), math.floor(y)
    rect(one, x - 2, y - 4, x + 2, y, col)
    rect(one, x + 1, y - 4, x + 2, y, mix(col, "#10305A", 0.35))
    rect(one, x - 2, y - 5, x + 2, y - 5, ICE[0])
    pic.add(one, SEA)
    put(pic.img, x, y - 6, "#F5793F")
    put(pic.img, x - 1, y - 7, "#F5793F")
    put(pic.img, x + 1, y - 7, "#D9562F")


def counter_fish(img, o, along, n, cols):
    """Little fish lying side by side on the ice, along a slanted counter."""
    for i in range(n):
        x, y = at(o, along, (i + 0.5) / n)
        x, y = math.floor(x), math.floor(y)
        col = cols[i % len(cols)]
        dark = mix(col, "#1B2B55", 0.4)
        for dx, dy, c in ((0, 0, col), (1, 0, col), (0, -1, mix(col, "#FFFFFF", 0.4)), (1, 1, dark),
                          (2, 1, dark), (-1, -1, dark), (-1, 0, dark)):
            put(img, x + dx, y + dy, c)


def big_fish(img, o, w, slope=0.5, deep=2):
    """A wooden clownfish w px long standing along u, so it slants with the roof under it. o is its
    middle; its thickness shows behind it."""
    h = w * 0.56
    skin = {}
    for x in range(-w // 2 - 1, w // 2 + 2):
        for y in range(-w // 2, w // 2 + 1):
            a, b = (x + 0.5) / w, (y + 0.5) / h  # a: -0.5 tail .. 0.5 nose.
            col = None
            body = ((a - 0.08) / 0.40) ** 2 + (b / 0.46) ** 2
            if a < -0.24 and a > -0.5 and abs(b) < 0.10 + (-0.24 - a) * 1.25:
                col = SCALE[1] if a > -0.44 else LINE if a < -0.47 else "#FFFFFF"
            if -0.22 < a < 0.20 and -0.68 + abs(a + 0.02) * 0.9 < b < 0:
                col = SCALE[1] if b > -0.60 + abs(a + 0.02) * 0.9 else SCALE[2]
            if -0.16 < a < 0.10 and 0 < b < 0.62 - abs(a + 0.03) * 1.4:
                col = SCALE[2]
            if body <= 1:
                col = SCALE[0] if b < -0.22 else SCALE[2] if b > 0.26 else SCALE[1]
                bend = a + 0.10 * (b * 2) ** 2
                for mid, wide in ((0.235, 0.05), (-0.01, 0.055), (-0.235, 0.035)):
                    if w > 30 and wide <= abs(bend - mid) < wide + 0.028:
                        col = "#7A2A2A"
                    if abs(bend - mid) < wide:
                        col = "#FFFFFF" if b < 0.2 else "#DCE6F2"
            if col:
                skin[(x, y)] = col
    ex, ey = round(w * 0.35), round(-h * 0.10)
    r = 1 if w < 24 else 2
    for dx in range(r + 1):
        for dy in range(r + 1):
            if (ex + dx, ey + dy) in skin:
                skin[(ex + dx, ey + dy)] = "#1C1A2B"
    skin[(ex, ey)] = "#FFFFFF" if r == 2 else "#1C1A2B"
    one = Image.new("RGBA", img.size)
    for k in range(deep, 0, -1):  # The thickness goes up and to the right, away from the viewer.
        for (x, y) in skin:
            put(one, math.floor(o[0]) + x + k, math.floor(o[1] + x * slope) + y - (k + 1) // 2, "#8C2F2A")
    for (x, y), c in skin.items():
        put(one, math.floor(o[0]) + x, math.floor(o[1] + x * slope) + y, c)
    return one


def stand(pic, top, tip, half, up):
    """Two short legs from the ridge up to the fish on it."""
    one = pic.layer()
    m = at(top, sub(tip, top), 0.5)
    for d in (-half, half):
        x, y = m[0] + d, m[1] + d * 0.5
        rect(one, x, y - up, x + 1, y + 1, WOOD[1])
        rect(one, x + 1, y - up, x + 1, y + 1, WOOD[2])
    pic.add(one, SEA)


def scales(size, wide, tall):
    """Roof shingles like fish scales. size: px of a scale; wide, tall: px of the slope."""
    def paint(s, t):
        x, y = s * wide, t * tall
        row = int(y / size)
        fx = ((x + (row % 2) * size / 2) % size) / size * 2 - 1
        fy = (y % size) / size
        if y < 1.5:
            return SCALE[0]
        if t > 0.93:
            return SCALE[3]
        if fx * fx + (fy * 0.95) ** 2 > 0.95:  # Between two scales the next row shows, in shade.
            return SCALE[3]
        if fy > 0.62 or abs(fx) > 0.8:
            return SCALE[2]
        return SCALE[1]
    return paint


def house(pic, u0, u1, v0, v1, h, rise, out=1.0, size=5, base=0.0):
    """A closed house with planked walls and a gable towards +u. Returns the ridge's two ends."""
    p = pic.p
    one = pic.layer()

    def planks(face, high):
        def paint(s, t):
            if t * high < 2:
                return TEAL[face]
            return WALL[face][1] if (t * high) % 4 < 1 else WALL[face][0]
        return paint
    left, right = sub(p(u1, v1), p(u0, v1)), sub(p(u1, v0), p(u1, v1))
    panel(one, p(u0, v1, base), left, (0, -h), planks(0, h))
    panel(one, p(u1, v1, base), right, (0, -h), planks(1, h))
    panel(one, p(u1, v1, base + h), right, (0, -rise),
          lambda s, t: planks(1, rise)(s, 0.3 + t) if t < 1 - abs(s - 0.5) * 2 else None)
    pic.add(one, SEA)
    roof = pic.layer()
    ridge = (v0 + v1) / 2
    top = p(u0 - out, ridge, base + h + rise + 2)
    eave = p(u0 - out, v1 + out, base + h)
    along = sub(p(u1 + out, 0), p(u0 - out, 0))
    tall = eave[1] - top[1] + (top[0] - eave[0]) / 2
    panel(roof, top, along, sub(eave, top), scales(size, abs(along[0]), tall))
    tip = at(top, along, 1)
    back = p(u1 + out, v0 - out, base + h)
    for k in range(2):  # Both edges of the gable.
        line(roof, (tip[0], tip[1] + k), (back[0], back[1] + k), SCALE[2])
        line(roof, (tip[0] - 1, tip[1] + k), (tip[0] - 1 + eave[0] - top[0], tip[1] + k + eave[1] - top[1]), SCALE[0])
    pic.add(roof, SEA)
    return top, tip


def window(pic, o, wall, s0, s1, h, trim):
    e = (wall[0] * (s1 - s0), wall[1] * (s1 - s0))
    w = abs(e[0])

    def paint(s, t):
        x, y = s * w, t * h
        if x < 1 or x >= w - 1 or y < 1 or y >= h - 1 or abs(x - w / 2) < 0.5:
            return trim
        k = (x + y) % 9
        return GLASS[0] if k < 3 else GLASS[1]
    panel(pic.img, at(o, wall, s0), e, (0, -h), paint)


def door(pic, o, wall, s0, s1, h):
    e = (wall[0] * (s1 - s0), wall[1] * (s1 - s0))
    w = abs(e[0])

    def paint(s, t):
        x, y = s * w, t * h
        if x < 1 or x >= w - 1 or y >= h - 1:
            return SEA
        if y > h * 0.52 and y < h - 3 and 3 <= x < w - 3:
            return GLASS[0] if x + y < h * 0.52 + 6 else GLASS[1]
        if h * 0.38 < y < h * 0.48 and x < 3:
            return "#FFD93B"
        return TEAL[0] if x < w - 2 else TEAL[1]
    panel(pic.img, at(o, wall, s0), e, (0, -h), paint)


def counter(pic, u0, u1, v0, v1, h, n, cols):
    """A wooden counter with ice and fish on it."""
    one = pic.layer()
    p = pic.p
    w = 2 * (u1 - u0)
    pic.box(one, (u0 + u1) / 2, (v0 + v1) / 2, 0, (u1 - u0) / 2, (v1 - v0) / 2, h, [ICE[1], WOOD[0], WOOD[2]],
            top=lambda s, t: ICE[0] if int(s * w + t * 7) % 5 < 2 else ICE[1],
            left=lambda s, t: ICE[2] if t > 0.86 else WOOD[2] if int(s * w) % 5 == 0 else WOOD[0] if t > 0.2 else WOOD[1],
            right=lambda s, t: ICE[2] if t > 0.86 else WOOD[2])
    pic.add(one, LINE)
    a = p(u0, (v0 + v1) / 2, h)
    counter_fish(pic.img, a, sub(p(u1, (v0 + v1) / 2, h), a), n, cols)


def awning(pic, u0, u1, v0, v1, z0, z1):
    """Striped cloth from the wall at v0 down to v1, with a scalloped edge."""
    one = pic.layer()
    a, b = pic.p(u0, v0, z0), pic.p(u0, v1, z1)
    along = sub(pic.p(u1, 0), pic.p(u0, 0))
    n = max(3, round(abs(along[0]) / 5))
    if n % 2 == 0:
        n += 1
    cloth = lambda s, t: ("#FFFFFF" if t < 0.75 else "#DFE9EE") if int(s * n) % 2 else (TEAL[0] if t < 0.75 else TEAL[1])
    panel(one, a, along, sub(b, a), cloth)
    panel(one, b, along, (0, 3), lambda s, t: cloth(s, 1) if t < 0.67 or abs(s * n % 1 - 0.5) < 0.28 else None)
    pic.add(one, SEA)


def lamp(pic, u, v, h=17):
    one = pic.layer()
    x, y = pic.p(u, v)
    x, y = math.floor(x), math.floor(y)
    rect(one, x, y - h, x, y, WOOD[2])
    rect(one, x - 2, y - h - 5, x + 2, y - h - 1, "#FFD93B")
    rect(one, x - 1, y - h - 4, x, y - h - 2, "#FFF6C2")
    rect(one, x - 2, y - h - 6, x + 2, y - h - 6, TEAL[1])
    rect(one, x - 1, y - h - 7, x + 1, y - h - 7, TEAL[1])
    pic.add(one, SEA)


FISH = ["#F5793F", "#3E7BE0", "#FFD04A", "#8E6BD8", "#F28AA8"]


# ---- The three levels -----------------------------------------------------------------------

def level_1():
    """1x1: a small table of fish on ice under a little fish sign."""
    pic = Pic(1, 52)
    deck(pic)
    post(pic, -3.2, -3.2)
    post(pic, 3.2, -3.2)
    one = pic.layer()  # The sign's pole at the back.
    x, y = pic.p(-1.6, -2.6)
    rect(one, x, y - 22, x + 1, y, WOOD[1])
    rect(one, x + 1, y - 22, x + 1, y, WOOD[2])
    pic.add(one, LINE)
    counter(pic, -3.0, 2.4, -2.6, -0.2, 6, 3, FISH)
    pic.add(big_fish(pic.img, (x + 1, y - 21), 15, deep=2), SEA)
    post(pic, -3.2, 3.2)
    return pic.img


def level_2():
    """2x2: a closed hut with a fish counter under an awning."""
    pic = Pic(2, 96)
    deck(pic)
    for q in ((-7.2, -7.2), (7.2, -7.2)):
        post(pic, *q)
    u0, u1, v0, v1 = -6.6, 3.0, -6.6, 0.0
    top, tip = house(pic, u0, u1, v0, v1, 17, 9)
    o, wall = pic.p(u0, v1), sub(pic.p(u1, v1), pic.p(u0, v1))
    window(pic, (o[0], o[1] - 6), wall, 0.12, 0.88, 7, TEAL[1])
    o, wall = pic.p(u1, v1), sub(pic.p(u1, v0), pic.p(u1, v1))
    door(pic, o, wall, 0.26, 0.76, 14)
    counter(pic, u0 + 0.8, u1 - 0.8, v1 + 0.1, v1 + 2.3, 6, 4, FISH)
    awning(pic, u0 + 0.2, u1 - 0.2, v1, v1 + 2.0, 17, 14)
    stand(pic, top, tip, 5, 6)
    pic.add(big_fish(pic.img, at(at(top, sub(tip, top), 0.5), (0, -1), 9), 24), SEA)
    barrel(pic, 5.4, -6.0, (FISH[1], FISH[2]))
    post(pic, -7.2, 7.2)
    post(pic, 7.2, 7.2)
    return pic.img


def level_3():
    """3x3: the full fish shop: a tall house, a smokehouse at its side and a long counter."""
    pic = Pic(3, 146)
    deck(pic)
    for q in ((-11.2, -11.2), (11.2, -11.2)):
        post(pic, *q)
    # The main house of two floors.
    u0, u1, v0, v1 = -10.6, 4.2, -10.6, -0.6
    h = 34
    top, tip = house(pic, u0, u1, v0, v1, h, 13, out=1.3, size=6)
    p = pic.p
    ol, left = p(u0, v1), sub(p(u1, v1), p(u0, v1))
    orr, right = p(u1, v1), sub(p(u1, v0), p(u1, v1))
    for z in (17, 18):  # The band between the floors.
        line(pic.img, (ol[0], ol[1] - z - 1), (orr[0] - 1, orr[1] - z - 1.5), TEAL[0])
        line(pic.img, (orr[0], orr[1] - z - 1.5), (orr[0] + right[0] - 1, orr[1] + right[1] - z - 1), TEAL[1])
    # Upstairs windows with flower boxes, the shop window and the door.
    for s in (0.14, 0.58):
        window(pic, (ol[0], ol[1] - 20), left, s, s + 0.28, 8, TEAL[1])
        a = at((ol[0], ol[1] - 18), left, s - 0.02)
        e = (left[0] * 0.32, left[1] * 0.32)
        panel(pic.img, a, e, (0, -3), WOOD[1])
        for i in range(4):
            x, y = at(a, e, (i + 0.5) / 4)
            put(pic.img, x, y - 4, ("#F28AA8", "#FFD04A")[i % 2])
            put(pic.img, x + 1, y - 3, "#52A548")
    window(pic, (orr[0], orr[1] - 21), right, 0.32, 0.70, 9, TEAL[1])
    window(pic, (ol[0], ol[1] - 6), left, 0.08, 0.92, 8, TEAL[1])
    door(pic, orr, right, 0.10, 0.44, 15)
    window(pic, (orr[0], orr[1] - 6), right, 0.54, 0.90, 8, TEAL[1])
    counter(pic, u0 + 1.0, u1 - 1.0, v1 + 0.1, v1 + 3.2, 6, 7, FISH)
    awning(pic, u0 + 0.2, u1 - 0.2, v1, v1 + 2.4, 18, 15)
    stand(pic, top, tip, 8, 8)
    pic.add(big_fish(pic.img, at(at(top, sub(tip, top), 0.5), (0, -1), 14), 38, deep=3), SEA)
    barrel(pic, 7.0, -8.6, (FISH[4], FISH[0]))
    barrel(pic, 8.6, -5.6, (FISH[1], FISH[2]))
    lamp(pic, -9.8, 3.4, 18)
    bucket(pic, -1.6, 5.4)
    post(pic, -11.2, 11.2)
    post(pic, 11.2, 11.2)
    return pic.img


# ---- The rods -------------------------------------------------------------------------------

ROD_SIZE = (40, 44)
ROD_PAW = (6, 26)  # The pixel at the cat's paw.


def rod(kind):
    """kind 0..2: waiting, the float bobbing; 3: a bite, the rod bends; 4, 5: a fish on the line."""
    img = Image.new("RGBA", ROD_SIZE)
    x0, y0 = ROD_PAW
    tips = {0: (24, 9), 1: (24, 9), 2: (24, 9), 3: (25, 14), 4: (22, 6), 5: (22, 5)}
    tx, ty = tips[kind]
    n = tx - x0
    for i in range(-2, n + 1):  # The handle, then a rod bending to its tip.
        k = i / n
        y = y0 + (ty - y0) * (k ** 0.8 if k > 0 else k)
        put(img, x0 + i, y, "#40261A" if i < 3 else "#8A5A34")
        put(img, x0 + i, y + 1, "#40261A" if i < 3 else "#6B4226" if i < n * 0.6 else None)
    sea = 38
    if kind < 4:
        bob = {0: 0, 1: 1, 2: 0, 3: 3}[kind]
        for y in range(ty + 1, sea - 3 + bob):
            put(img, tx + 1, y, (255, 255, 255, 190))
        if kind < 3:
            rect(img, tx, sea - 3 + bob, tx + 2, sea - 2 + bob, "#F2584E")
            rect(img, tx, sea - 1 + bob, tx + 2, sea - 1 + bob, "#FFFFFF")
        rr = (3, 4, 5, 6)[kind]
        for dx in range(-rr, rr + 1):
            if abs(dx) > 1 or kind == 3:
                put(img, tx + 1 + dx, sea + 1 + (abs(dx) < rr - 1), "#E9FAFF")
        if kind == 3:
            for dx, dy in ((-4, -4), (4, -5), (-2, -6), (6, -2), (3, -2)):
                put(img, tx + 1 + dx, sea + dy, "#E9FAFF")
    else:
        for y in range(ty + 1, ty + 9):
            put(img, tx + 1, y, (255, 255, 255, 190))
        flip = 1 if kind == 4 else -1
        rows = ["..o..", ".oOo.", ".wWw.", ".oOo.", "..o..", ".o.o."]
        cols = {"o": SCALE[2], "O": SCALE[1], "w": "#DCE6F2", "W": "#FFFFFF"}
        one = Image.new("RGBA", ROD_SIZE)
        for j, row in enumerate(rows):
            for i, ch in enumerate(row):
                put(one, tx - 1 + i + (flip if j > 3 else 0), ty + 9 + j, cols.get(ch))
        for y in range(ROD_SIZE[1]):
            for x in range(ROD_SIZE[0]):
                if one.getpixel((x, y))[3] == 0 and any(
                        0 <= x + a < 40 and 0 <= y + b < 44 and one.getpixel((x + a, y + b))[3]
                        for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                    put(img, x, y, SEA)
        img.alpha_composite(one)
        for dx, dy in ((-3, 0), (4, 1), (0, 2)):
            put(img, tx + 1 + dx, sea + dy, "#E9FAFF")
    return img


def rods():
    sheet = Image.new("RGBA", (ROD_SIZE[0] * 6, ROD_SIZE[1]))
    for i in range(6):
        sheet.paste(rod(i), (ROD_SIZE[0] * i, 0))
    return sheet


if __name__ == "__main__":
    out = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(__file__), "../../assets/merge")
    os.makedirs(out, exist_ok=True)
    for name, make in (("dock_1", level_1), ("dock_2", level_2), ("dock_3", level_3), ("dock_rods", rods)):
        make().save(os.path.join(out, name + ".png"))
