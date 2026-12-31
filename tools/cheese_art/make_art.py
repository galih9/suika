"""Draws the Cheese Shop, a merge line of three levels: python3 tools/cheese_art/make_art.py
  assets/merge/cheese_1.png   32x52 a frame, one tile: the Cheese Stand
  assets/merge/cheese_2.png   64x92 a frame, 2x2 tiles: the Cheese Hut
  assets/merge/cheese_3.png   64x112 a frame, 2x2 tiles: the Cheese Shop
  assets/merge/night/cheese_1..3.png   what shines in the dark
  assets/merge/cheese_props.png   24x20 a frame: a piece of cheese in a cat's paw, whole and after one and two bites
Each building is a row of FRAMES frames that differ only in the rats: 0 hidden, 1 ears out, 2 looking out, 3 blinking.
The renderer is the Desert Cat Empire's (one tile is 8 x 8 units, a point (u, v, z) is at x = CX + 2(u - v), y = CY + u + v - z)."""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', 'desert_empire'))
sys.dont_write_bytecode = True
import iso
from iso import *
from PIL import Image
OUT = os.path.join(HERE, '..', '..', 'assets', 'merge', '')
FRAMES = 4
LINE = '#5A3418'
CREAM = P('#FFF6DC', '#FBE9C0', '#DDBE8E')
BEAM = P('#A86C3C', '#8E5630', '#6E4024')
WOOD = P('#E3A768', '#C98A4B', '#A0683A')
STONE = P('#E9DFC8', '#CFC0A2', '#A99878')
RIND = P('#FFE27A', '#FFC93A', '#F0A41E', '#C97A14')
PASTE = P('#FFF3B0', '#FFE27E', '#F3BE4C')
HOLE = C('#D9962A')
WAX = P('#FF8A6E', '#E2463A', '#B42C30', '#8A1F2A')
SHINGLE = P('#F2A03C', '#DE7F2A', '#B55C20')
GLASS = P('#DDF6FF', '#A6DDF2', '#6FB4D8')
DARK = C('#4A2A1C')
HATCH = C('#523024')                           # Its own colour, so that it can light up.
EARTH = P('#C08A56', '#9C683C', '#754A2A')

def setup(tiles, h):
    iso.W, iso.H, iso.CX, iso.CY = 32*tiles, h, 16*tiles, h-8*tiles
    for k in ('W', 'H', 'CX', 'CY'): globals()[k] = getattr(iso, k)
    return Scene()

def wall(rules, pal=CREAM):
    """A wall in pal; each rule (face, a0, a1, z0, z1, colour) paints a rectangle on face 1 (a is u) or 2 (a is v).
    a goes in half units, which are single pixels."""
    def paint(c):
        r = pick(c.face, pal).copy()
        for f, a0, a1, z0, z1, col in rules:
            a = c.u if f == 1 else c.v
            m = (c.face == f) & (a >= a0) & (a < a1) & (c.z >= z0) & (c.z < z1)
            r[m] = C(col) if isinstance(col, str) else col
        return r
    return paint

def stripes(a, b, along_u, every=2.):
    def paint(c):
        k = np.floor((c.u if along_u else c.v)/every).astype(int) % 2 == 0
        r = np.where(k[:, None], pick(c.face, a), pick(c.face, b)); return r
    return paint
YEL = P('#FFC93A', '#F0A41E', '#C97A14')
CLOTH = P('#FFFDF2', '#F6E9CC', '#D8C4A0')

def planks(pal, along_u, every=2):
    def paint(c):
        r = pick(c.face, pal).copy(); a = c.v if along_u else c.u
        m = (c.face == 0) & (np.floor(a) % every == 0); r[m] = r[m]*.6+pal[1]*.4; return r
    return paint

def shingles(c):
    r = pick(c.face, SHINGLE).copy(); row = np.floor(c.z/3).astype(int)
    a = np.where(c.face == 2, c.v, c.u)
    r[np.floor(c.z) % 3 == 0] *= .86
    m = (np.floor(a+row % 2) % 2 == 0) & (np.floor(c.z) % 3 != 0); r[m] = r[m]*.86+C('#FFD27A')*.14
    return r

def paving(c):
    r = pick(c.face, STONE).copy(); s = noise(c.u/2, c.v/2, 5)
    top = c.face == 0; r[top & (s > .66)] = C('#DCCFB2'); r[top & (s < .16)] = C('#F4ECD8')
    r[top & ((np.floor(c.u) % 4 == 0) & (np.floor(c.v) % 2 == 0))] = C('#D3C5A6'); return r

def cheese(u, v, z, r, h, cut=(0, 0), holes=(), rind=RIND):
    """A lying wheel with a slice taken out between two angles (degrees; 0 looks along +u, 90 along +v)."""
    a0, a1 = cut
    def inside(a, b): return (np.degrees(np.arctan2(b-v, a-u)) % 360 > a0) & (np.degrees(np.arctan2(b-v, a-u)) % 360 < a1)
    def f(a, b, c):
        d = np.maximum(np.hypot(a-u, b-v)-r, np.maximum(z-c, c-z-h)/ZK)
        return np.where(inside(a, b), 1., d) if a1 > a0 else d
    def paint(c):
        d = np.hypot(c.u-u, c.v-v); out = np.zeros((len(c.u), 3)); top = c.z > z+h-.6; side = d > r-.35
        lit = ((c.v-v)-(c.u-u))/r
        out[:] = PASTE[1]; out[(c.v-v) < (c.u-u)*np.tan(np.radians((a0+a1)/2))] = PASTE[2] if a1 > a0 else PASTE[1]
        s = side & ~top; out[s] = pick((lit < .9).astype(int)+(lit < .1)+(lit < -.7), rind)[s]
        out[top] = rind[0]; out[top & (d > r-1.1)] = rind[1]
        for hu, hv, hr in holes: out[top & (np.hypot(c.u-u-hu, c.v-v-hv) < hr)] = rind[2]
        inner = ~side & ~top
        out[inner & (noise(d/1.6, (c.z-z)/2.6, 3) > .72)] = HOLE
        return out
    return Field(f, ((u-r-.1, v-r-.1, z), (u+r+.1, v+r+.1, z+h)), paint, .15)

def disc_v(u, v, z, r, t, holes=()):
    """A wheel standing on its rim that looks to the lower left (+v), with a slice missing."""
    def f(a, b, c):
        x, y = a-u, (c-z)/ZK; d = np.maximum(np.hypot(x, y)-r, np.abs(b-v)-t); an = np.degrees(np.arctan2(y, x))
        return np.where((an > 38) & (an < 78), 1., d)
    def paint(c):
        x, y = c.u-u, (c.z-z)/ZK; out = np.tile(RIND[2], (len(x), 1)); face = c.v > v+t-.3
        out[face] = RIND[0]; out[face & (np.hypot(x, y) > r-.62)] = RIND[1]
        for a, b, k in holes: out[face & (np.hypot(x-a, y-b) < k)] = RIND[2]
        return out
    return Field(f, ((u-r, v-t, z-r*ZK), (u+r, v+t, z+r*ZK)), paint, .15)

# --- rats and burrows ---------------------------------------------------------------------------
RAT = {'o': '#3E3442', 'g': '#9A93A8', 'l': '#BDB7CB', 'p': '#F4A0B4', 'k': '#2A2030', 'w': '#FFFFFF', 'n': '#E8607E', 'd': '#7C748C'}
LOOK = [' oo   oo ', 'oppo oppo', 'opgooogpo', ' oglllgo ', ' ogkgkgo ', ' oglnlgo ', ' oglwlgo ', ' odgggdo ']
BLINK = LOOK[:4]+[' ogoogoo ', ' oglnlgo ', ' oglwlgo ', ' odgggdo ']
def burrow(im, x, y, frame, small=False):
    """A mound with a hole. (x, y) is the middle of the hole. The rat stands in it, behind the front rim."""
    px = im.load()
    def put(a, b, c):
        if 0 <= a < im.width and 0 <= b < im.height: px[a, b] = tuple(int(q) for q in (C(c) if isinstance(c, str) else c))+(255,)
    rx, ry = (5.7, 3.4) if small is None else (6.5, 3.6) if small else (7.5, 4.4)
    ring = {}
    for b in range(-6, 7):
        for a in range(-10, 11):
            d = np.hypot((a+.0)/rx, b/ry)
            if d < 1.: ring[a, b] = d
    for (a, b), d in ring.items():
        edge = any((a+i, b+j) not in ring for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1)))
        c = LINE if edge else EARTH[0] if b < 0 or a < -2 else EARTH[1]
        if d < .62: c = '#2C1A1E'
        put(x+a, y+b, c)
    up = (0, 4, 7, 7)[frame]
    art = BLINK if frame == 3 else LOOK
    for r in range(min(up, 8)):
        for k, ch in enumerate(art[r]):
            if ch != ' ': put(x-4+k, y+2-up+r, RAT[ch])

def glow(im):
    """The panes and the open hatch, lit from inside, in a shadow or not."""
    a = np.asarray(im).astype(float); out = np.zeros(a.shape)
    for c, g in ((GLASS[0], '#FFF6CF'), (GLASS[1], '#FFE08A'), (GLASS[2], '#FFC95C'), (C('#FFE9A0'), '#FFE9A0'), (C('#F2C878'), '#FFD070'), (HATCH, '#E8923A')):
        for k in (1., np.array([.80, .72, .80])):
            m = np.abs(a[..., :3]-c*k).max(-1) < 1.5; out[m & (a[..., 3] > 0)] = [*C(g), 255]
    return Image.fromarray(out.astype('uint8'))

def props():
    """In the same place as the Bakery's cake, pointed at the mouth."""
    art = ['.....oo', '...ooyo', '.ooyyyo', 'opppppo', 'ophppho', 'opppppo', 'ooooooo']
    key = {'o': '#2A1F1A', 'y': '#FFE27A', 'p': '#FFC93A', 'h': '#D9962A'}
    sheet = Image.new('RGBA', (72, 20)); px = sheet.load()
    for f in range(3):
        for r, row in enumerate(art):
            line = row[2*f:]                             # Bitten off from the left, with a fresh edge.
            for k, ch in enumerate(line):
                if k == 0 and ch != '.' : ch = 'o'
                if ch != '.': px[24*f+17+2*f+k, 6+r] = tuple(int(q) for q in C(key[ch]))+(255,)
    sheet.save(OUT+'cheese_props.png', optimize=True)

def finish(sc, name, rats, shade=True):
    if shade: sc.shadows()
    base = Image.fromarray(np.dstack([sc.rgb.clip(0, 255), sc.a*255.]).astype('uint8'), 'RGBA')
    sheet = Image.new('RGBA', (base.width*FRAMES, base.height)); night = sheet.copy()
    for k in range(FRAMES):
        im = base.copy()
        for i, (u, v, z, small) in enumerate(rats):
            x, y = scr(u, v, z); burrow(im, int(x), int(y), k, small)
        sheet.paste(im, (base.width*k, 0)); night.paste(glow(im), (base.width*k, 0))
    a = np.asarray(base)[..., 3] > 0
    assert not a[0].any(), name+' sticks out at the top'
    sheet.save(OUT+name, optimize=True); night.save(OUT+'night/'+name, optimize=True)

# --- the three levels ---------------------------------------------------------------------------
def wedge(u, v, z, l, h):
    """A slice of cheese: flat, pointed towards the lower left, with holes in its cut sides."""
    def paint(c):
        out = pick(c.face, [RIND[0], PASTE[0], RIND[2]]).copy()
        for f, a, b, k in ((1, .3, .42, .62), (1, 1.6, .7, .5), (1, 2.9, .35, .62), (0, 1.1, .5, .5), (0, 2.6, 1.6, .55)):
            q = np.hypot(c.u-u-a, (c.z-z)/ZK-b*h/ZK) if f == 1 else np.hypot(c.u-u-a, c.v-v+b)
            out[(c.face == f) & (q < k)] = RIND[2]
        return out
    w = l*.8                                    # pointed at the low end of u, its rind at the high end
    return Solid([((0, 1, 0), v), ((-w, -l, 0), -w*u-l*v), ((1, 0, 0), u+l), ((0, 0, 1), z+h), ((0, 0, -1), -z)], ((u, v-w, z), (u+l, v, z+h)), paint)

def level_1():
    sc = setup(1, 52)
    T, B = BEAM[1], BEAM[2]
    sc.add([box(-4.5, -4.5, 0, 2, 1, 18, wall([
        (1, -5, 3, 0, 6, WOOD[1]), (2, -5, 3, 0, 6, WOOD[2]), (1, -5, 3, 2, 3, T), (2, -5, 3, 2, 3, B), (1, -4.5, -4, 0, 18, T), (1, 1.5, 2, 0, 18, T), (2, .5, 1, 0, 18, B), (2, -4.5, -4, 0, 18, B),
        (1, -3.5, 1, 7, 14, HATCH), (1, -3, -1.5, 7, 10, RIND[1]), (1, -1, .5, 7, 9, WAX[1]), (2, -3, -.5, 8, 13, B), (2, -2.5, -1, 9, 12, GLASS[2])]))], LINE)
    sc.add([box(-4, 1, 6, 1.5, 2, 7.5, flat(*WOOD))], LINE)
    sc.add([box(-5, -5, 17, 2.6, 2, 19.5, flat(*SHINGLE))], LINE)
    sc.add([wedge(-3.7, .6, 19.5, 5, 5.5)], LINE)
    finish(sc, 'cheese_1.png', [(-.4, 3.7, 0, None)])

def level_2():
    sc = setup(2, 92)
    sc.add([box(-8, -8, 0, 8, 8, 1.5, paving)], LINE)
    T, B = BEAM[1], BEAM[2]
    sc.add([box(-7, -6.5, 1.5, 4, 2.5, 23, wall([
        (1, -7, 4, 1.5, 3.5, T), (2, -7, 3, 1.5, 3.5, B), (1, -7, -6, 0, 23, T), (1, 3, 4, 0, 23, T), (2, 1.5, 2.5, 0, 23, B), (2, -6.5, -5.5, 0, 23, B),
        (1, -.5, 2.5, 1.5, 13, DARK), (1, 0, 2, 1.5, 12, '#C4713A'), (1, 1.5, 2, 6, 7.5, '#FFD75A'),
        (1, -5.5, -1.5, 5, 12, DARK), (1, -5, -2, 6, 11, GLASS[1]), (1, -5, -3, 6, 8.5, RIND[1]), (1, -5, -4.5, 9, 11, GLASS[0]),
        (2, -4.5, .5, 5, 13, DARK), (2, -4, 0, 6, 12, GLASS[2]), (2, -3.5, -2, 6, 8, RIND[1]), (2, -1.5, -.5, 6, 9, WAX[1])]))], LINE)
    sc.add([gable(-8, -7.6, 22, 5, 3.6, 12, True, shingles)], LINE)
    sc.add([slope(-6, 2.6, 3, 4.3, 18, 15.5, 1.5, False, stripes(YEL, CLOTH, True, 1.5))], LINE)
    sc.add([disc_v(-1.5, -2, 40.5, 4, .8, [(-1.5, .6, .7), (.2, -1.7, .8), (1.7, -.6, .45), (-1.6, -1.6, .4)])], LINE)
    sc.add([cheese(6, -4.5, 1.5, 1.7, 4, rind=WAX), ], LINE)
    sc.add([cheese(6, -4.5, 5.5, 1.5, 3.5)], LINE)
    finish(sc, 'cheese_2.png', [(3.8, 5.6, 1.5, False)])

def level_3():
    sc = setup(2, 112)
    sc.add([box(-8, -8, 0, 8, 8, 1.5, paving)], LINE)
    T, B = BEAM[1], BEAM[2]
    sc.add([box(-7.5, -7.5, 1.5, 4, 4, 22, wall([
        (1, -8, 4, 1.5, 4, STONE[1]), (2, -8, 4, 1.5, 4, STONE[2]),
        (1, -1.5, 2.5, 1.5, 13, DARK), (1, -1, .5, 1.5, 12, '#C4713A'), (1, .5, 2, 1.5, 12, '#B0602E'), (1, 0, .5, 6, 7.5, '#FFD75A'), (1, .5, 1, 6, 7.5, '#FFD75A'),
        (1, -6.5, -2.5, 5, 13, DARK), (1, -6, -3, 6, 12, GLASS[1]), (1, -6, -4.5, 6, 9, RIND[1]), (1, -4, -3, 6, 8, WAX[1]),
        (2, -6.5, 3, 5, 13, DARK), (2, -6, 2.5, 6, 12, GLASS[2]), (2, -5.5, -3.5, 6, 9, RIND[1]), (2, -3, -1.5, 6, 8, WAX[1]), (2, -1, 0, 6, 10, RIND[0]), (2, .5, 2, 6, 8, RIND[2])]))], LINE)
    sc.add([box(-8, -8, 22, 4.5, 4.5, 37, wall([
        (1, -8, 5, 22, 23.5, T), (2, -8, 5, 22, 23.5, B), (1, -8, 5, 35, 37, T), (2, -8, 5, 35, 37, B),
        (1, -8, -7, 22, 37, T), (1, 3.5, 4.5, 22, 37, T), (2, 3.5, 4.5, 22, 37, B), (2, -8, -7, 22, 37, B), (1, -2.25, -1.25, 22, 37, T), (2, -2.25, -1.25, 22, 37, B),
        (1, -6, -3, 26, 33, DARK), (1, -5.5, -3.5, 27, 32, '#FFE9A0'), (1, -.5, 2.5, 26, 33, DARK), (1, 0, 2, 27, 32, '#FFE9A0'),
        (2, -6, -3, 26, 33, DARK), (2, -5.5, -3.5, 27, 32, '#F2C878'), (2, -.5, 2.5, 26, 33, DARK), (2, 0, 2, 27, 32, '#F2C878')]))], LINE)
    sc.add([slope(-7, 4, 3.5, 5.7, 19.5, 16.5, 1.5, False, stripes(YEL, CLOTH, True, 1.5))], LINE)
    sc.add([slope(4, -7, 5.7, 3.5, 19.5, 16.5, 1.5, True, stripes(YEL, CLOTH, False, 1.5))], LINE)
    sc.add([frustum(-1.75, -1.75, 37, 7, 7, 5.4, 5.4, 6, shingles)], LINE)
    sc.add([cheese(-1.75, -1.75, 43, 5.8, 11, (22, 74), [(-2.6, 1.2, .9), (-.6, -3, .8), (-3, -2, .6), (1.6, -2.2, .5), (-.4, 3.4, .6)])], LINE)
    sc.add([cheese(6.2, -5.6, 1.5, 1.6, 4, rind=WAX)], LINE)
    sc.add([cheese(6.2, -5.6, 5.5, 1.5, 3.5)], LINE)
    finish(sc, 'cheese_3.png', [(5.9, 5.9, 1.5, False), (-5.6, 6.1, 1.5, True)])

if __name__ == '__main__':
    level_1(); level_2(); level_3(); props()
