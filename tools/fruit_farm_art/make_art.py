"""Draws the Fruit Farm, a merge line of three levels: python3 tools/fruit_farm_art/make_art.py [folder]
  farm_1.png   32x64 a frame, one tile: the Fruit Stand
  farm_2.png   64x96 a frame, 2x2 tiles: the Small Farm
  farm_3.png   96x124 a frame, 3x3 tiles: the Fruit Farm
  night/farm_1..3.png   what shines in the dark
  farm_props.png   24x20 a frame: a slice of melon, a strawberry and a pineapple in a cat's paw, whole and after one and two bites
Each building is a row of FRAMES frames: the flag waves in four steps, and the guard cat looks right in 0-3 and left in 4-7.
The renderer is the Desert Cat Empire's (one tile is 8 x 8 units, a point (u, v, z) is at x = CX + 2(u - v), y = CY + u + v - z)."""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', 'desert_empire'))
sys.dont_write_bytecode = True
import iso
from iso import *
from PIL import Image
MERGE = os.path.join(HERE, '..', '..', 'assets', 'merge', '')
FRAMES = 8
LINE = '#4E2A20'
GLINE = '#1F5A34'
RED = P('#F47A62', '#DD4A40', '#AE2F38')
WHITE = P('#FFFDF4', '#FFF3DC', '#DCC4B0')
SLATE = P('#8E9CC8', '#6A78A8', '#4C5788')
WOOD = P('#E3A768', '#C98A4B', '#A0683A')
HAY = P('#FFE27A', '#F7C544', '#D0922C')
SOIL = P('#9A6238', '#7E4C2C', '#613722')
GRASS = P('#8EDB62', '#62B848', '#4A9A3E')
PATH = P('#F0D9A4', '#D2B278', '#AC8A58')
DARK = C('#4A2028')
PANE = C('#FFD98A')
SLIT, HATCH = C('#452433'), C('#522028')       # Their own colours, so that they can light up.
STEEL = '#B9C6DA', '#8496B4', '#3A4460'

def setup(n, h):
    iso.W, iso.H, iso.CX, iso.CY = 32*n, h, 16*n, h-8*n
    return iso.Scene()

# --- wood ---------------------------------------------------------------------------------------
def planks(c, pal, every=2):
    """Standing boards with a thin dark seam."""
    r = pick(c.face, pal).copy(); a = np.where(c.face == 1, c.u, c.v)
    r[(c.face > 0) & (np.floor(a*2) % (every*2) == 0)] *= .88
    return r

def crossed(c, r, face, a0, a1, z0, z1, body):
    """A barn door: a white frame with a white X on red boards."""
    a = c.u if face == 1 else c.v; m = (c.face == face) & (a >= a0) & (a < a1) & (c.z >= z0) & (c.z < z1)
    n = int(round((a1-a0)*2)); i = np.floor((a-a0)*2); y = (c.z-z0)/(z1-z0); j = np.clip(np.floor(1+y*(n-2)), 1, n-2)   # whole pixels
    edge = (i < 1) | (i > n-2) | (c.z < z0+1) | (c.z >= z1-1); cross = ((i == j) | (i == n-1-j)) & (n > 8)            # a small door stays plain
    r[m] = body; r[m & (edge | cross)] = WHITE[face]

def barn(sc, u0, v0, u1, v1, z0, zw, zk, zr, door, loft, window):
    """A closed barn with a bent (gambrel) roof whose ridge runs along v; its front looks to the lower left."""
    um, w = (u0+u1)/2, (u1-u0)/2; k = w*.62
    def side(s, a, za, b, zb): n = ((zb-za)*s, 0, a-b); return n, n[0]*(um+s*a)+n[2]*za
    pl = [((1, 0, 0), u1), ((-1, 0, 0), -u0), ((0, 1, 0), v1), ((0, -1, 0), -v0), ((0, 0, -1), -z0)]
    for s in (1, -1): pl += [side(s, w, zw, k, zk), side(s, k, zk, 0, zr)]
    def paint(c):
        r = planks(c, RED); a = np.where(c.face == 1, c.u, c.v); lo = np.where(c.face == 1, u0, v0); hi = np.where(c.face == 1, u1, v1)
        r[(c.face > 0) & (c.z < z0+2)] = C('#CDBFAE'); r[(c.face == 2) & (c.z < z0+2)] = C('#A08F8C')
        for f in (1, 2): r[(c.face == f) & ((a < lo+.5) | (a >= hi-.5)) & (c.z < zw+1)] = WHITE[f]
        r[(c.face == 1) & (c.z >= zw) & (c.z < zw+1.3)] = WHITE[1]
        crossed(c, r, 1, um-door[0], um+door[0], z0, z0+door[1], C('#B8343A'))
        crossed(c, r, 1, um-loft[0], um+loft[0], zw+2.5, zw+2.5+loft[1], C('#A83036'))
        for a0 in window:
            m = (c.face == 2) & (c.v >= a0) & (c.v < a0+2.5); z = c.z-z0
            r[m & (z >= 5) & (z < 12)] = WHITE[2]; g = m & (c.v >= a0+.5) & (c.v < a0+2) & (z >= 6) & (z < 11); r[g] = PANE; r[g & (z > 8) & (z < 9)] = WHITE[2]
        return r
    sc.add([Solid(pl, ((u0, v0, z0), (u1, v1, zr)), paint)], LINE)
    def tiles(c):
        r = pick(np.where(c.n[:, 2] > .55, 0, 1), SLATE).copy(); r[c.n[:, 0] < -.1] = SLATE[0]
        r[np.floor(c.z) % 3 == 0] *= .88; r[(np.floor(c.v+np.floor(c.z/3) % 2) % 2 == 0) & (np.floor(c.z) % 3 == 1)] *= 1.07
        r[(c.face == 1) & (c.v > v1+.6)] = WHITE[1]
        return r
    e, t = .9, 2.2; dz = (zk-zw)/(w-k)*e; b = []
    for s in (1, -1):
        x = lambda q: um+s*q
        for a, za, q, zq in ((w+e, zw-dz, k, zk), (k+.05, zk, 0, zr)):
            lo, hi = (x(q), x(a)) if s > 0 else (x(a), x(q)); zl, zh = (zq, za) if s > 0 else (za, zq)
            b.append(slope(lo, v0-.6, hi, v1+1, zl+t, zh+t, t, True, tiles))
    sc.add(b, LINE)

def fence(sc, a0, a1, at, along_u, z=1.):
    """A low white picket fence."""
    p = flat(*WHITE); b = []; n = max(int(round((a1-a0)/2)), 1)
    for i in range(n+1):
        a = a0+(a1-a0)*i/n; b.append(box(a-.25, at-.25, z, a+.25, at+.25, z+5, p) if along_u else box(at-.25, a-.25, z, at+.25, a+.25, z+5, p))
    b.append(box(a0, at-.15, z+2, a1, at+.15, z+3.5, p) if along_u else box(at-.15, a0, z+2, at+.15, a1, z+3.5, p))
    sc.add(b, LINE)

def bale(sc, u, v, z, ex=3., ey=2., h=4.5):
    def paint(c):
        r = pick(c.face, HAY).copy(); s = noise(c.u*2, c.v*2+c.z, 3); r[s > .82] *= .87; r[s < .1] = C('#FFF0A8')
        a = np.abs(np.where(c.face == 2, 9, c.u-u)); r[(a > ex*.2) & (a < ex*.2+.5)] = C('#D8503C'); return r
    sc.add([box(u-ex/2, v-ey/2, z, u+ex/2, v+ey/2, z+h, paint)], LINE)

# --- the ground and what grows on it --------------------------------------------------------------
def ground(sc, n, path):
    k = 4*n
    def paint(c):
        r = pick(c.face, GRASS).copy(); s = noise(c.u*2, c.v*2, 7); r[(c.face == 0) & (s > .93)] = C('#74C850'); r[(c.face == 0) & (s < .04)] = C('#B4F07E')
        for u0, v0, u1, v1 in path:
            m = (c.u >= u0) & (c.u < u1) & (c.v >= v0) & (c.v < v1); r[m] = pick(c.face, PATH)[m]; r[m & (s > .86) & (c.face == 0)] = C('#DDC188')
        return r
    sc.add([box(-k, -k, 0, k, k, 1, paint)], LINE)

def bed(sc, u0, v0, u1, v1, z=1.):
    def paint(c):
        r = pick(c.face, SOIL).copy(); m = (c.face == 0) & (np.floor((c.v-v0)*2) % 3 == 0); r[m] = C('#7A4A2B'); return r
    sc.add([box(u0, v0, z, u1, v1, z+1, paint)], LINE, own=False)

def skin(u, v, base, stripe, ribs, wide=.33, tone=(.62, .05)):
    def paint(c):
        l = light(c.n); r = pick((l < tone[0]).astype(int)+(l < tone[1]), base).copy()
        g = np.arctan2(c.v-v, c.u-u); m = np.abs(np.sin(g*ribs/2+.6)) < wide; r[m] = pick((l < tone[0]).astype(int)+(l < tone[1]), stripe)[m]; return r
    return paint
MELON = P('#8FE05A', '#5CC046', '#3B9A3C'), P('#2F8F42', '#247A3A', '#1B6232')
PUMPKIN = P('#FFB648', '#F98A24', '#D9641C'), P('#F28A22', '#DB6A1A', '#B84C18')
def melon(sc, u, v, z, r=1.5): sc.add([ball(u, v, z+r*1.9, r, skin(u, v, *MELON, 8, .5))], GLINE)
def pumpkin(sc, u, v, z, r=1.5):
    sc.add([ball(u, v, z+r*1.6, r, skin(u, v, *PUMPKIN, 7), r*1.75), box(u-.25, v-.25, z+r*3.1, u+.25, v+.25, z+r*3.1+2, flat('#6CC04A', '#4C9A3C', '#357A34'))], '#7A3216')
LEAF = P('#A4EC68', '#6CCB4E', '#43A344', '#2C7F3C')
def bush(sc, u, v, z, r, fruit, seed=0, h=None):
    """A leafy clump with fruit in it."""
    def paint(c):
        s = noise(c.u*2-c.v*2, c.z, seed); r_ = round_(LEAF, (.8, .4, 0))(c); r_[s > .8] *= .86; return r_
    sc.add([ball(u, v, z+(h or r*1.9), r, paint, h or r*1.9)], GLINE)
    return (u, v, z+(h or r*1.9), r, fruit, seed)
def dots(im, lst):
    """Fruit on the bushes, two pixels each so that they stay clean."""
    px = im.load()
    for u, v, z, r, (hi, lo), seed in lst:
        x, y = scr(u, v, z); x, y = int(x), int(y)
        for i, (a, b) in enumerate([(-2, -1), (1, -2), (0, 1), (3, 0), (-3, 2), (2, 3)][:4 if r < 1.7 else 6]):
            for j, col in enumerate((hi, lo)):
                p = (x+a, y+b+j)
                if 0 <= p[0] < im.width and px[p][3]: px[p] = tuple(int(q) for q in C(col))+(255,)
def pineapple(sc, u, v, z):
    def paint(c):
        l = light(c.n); r = pick((l < .5).astype(int)+(l < 0), P('#FFDC5A', '#F7B52E', '#D08420')).copy()
        r[(np.floor(c.z)+np.floor((c.u-c.v)*2)) % 3 == 0] *= .84; return r
    g = lambda c: pick((light(c.n) < .4).astype(int), P('#7FD858', '#3E9E44'))
    sc.add([ball(u, v, z+3, 1.05, paint, 3)], '#7A4416')
    sc.add([rod((u, v, z+5.5), (u, v, z+10), .5, g, .1), rod((u, v, z+5.5), (u+.9, v-.9, z+8.5), .35, g, .1), rod((u, v, z+5.5), (u-.9, v+.9, z+8.5), .35, g, .1)], GLINE)
def crate(sc, u, v, z, ex, ey, h, cols):
    """A full crate: round fruit heaped over its edge."""
    def wood(c): r = pick(c.face, WOOD).copy(); r[(c.face > 0) & (np.floor(c.z-z) % 3 == 2)] *= .74; return r
    sc.add([box(u-ex/2, v-ey/2, z, u+ex/2, v+ey/2, z+h, wood)], LINE)
    nu, nv = max(int(ex/1.3), 1), max(int(ey/1.3), 1); b = []; i = 0
    for q in range(nu):
        for w in range(nv):
            a, d = u-ex/2+(q+.5)*ex/nu, v-ey/2+(w+.5)*ey/nv; col = C(cols[i % len(cols)]); i += 1
            b.append(ball(a, d, z+h+.5, .72, round_([np.minimum(col*1.1+36, 255), col, col*.78], (.75, .1))))
    sc.add(b, LINE)
STRAW = '#FF6A5C', '#D92F3C'
GRAPE = '#B07AF0', '#7440C0'
MIX = ['#F0483E', '#FFB02E', '#8E54D8', '#FF8A3C', '#7CCB46']

# --- the lookout and its cat ----------------------------------------------------------------------
def guard(sc, u, v, z, left, row=0):
    """The game's own sitting cat with a cooking pot for a helmet, like a guard in Protect the Fruit."""
    im = Image.open(MERGE+'cat_actions.png').convert('RGBA').crop((0, 20*row, 24, 20*row+20)); px = im.load()
    for y in range(20):                                       # its ground shadow stays behind
        for x in range(24):
            if px[x, y][3] < 250: px[x, y] = (0, 0, 0, 0)
    xs = [(x, y) for y in range(20) for x in range(24) if px[x, y][3]]; top = min(y for x, y in xs); head = [x for x, y in xs if y <= top+4]
    big = Image.new('RGBA', (24, 24)); big.alpha_composite(im, (0, 4)); px = big.load()
    a, b = min(head), max(head); hi, mid, line = (tuple(int(q) for q in C(k))+(255,) for k in STEEL); y = top+4
    m = (a+b)//2; pot = {y+2: (a-1, b+1), y+1: (a+1, b-1), y: (a+1, b-1), y-1: (a+2, b-2)}
    for yy, (p, q) in pot.items():
        for x in range(p, q+1): px[x, yy] = line if x in (p, q) else hi if x <= m else mid
    for x in range(a+2, b-1): px[x, y-1] = line
    if left: big = big.transpose(Image.FLIP_LEFT_RIGHT)
    foot = max(y for x, y in xs)+4; mid_x = sum(x for x, y in xs)/len(xs); mid_x = 23-mid_x if left else mid_x
    x0, y0 = scr(u, v, z); x0, y0 = int(round(x0-mid_x)), int(round(y0))-foot
    rows = np.arange(24)[:, None]+y0+.5-iso.CY
    sc.flat(big, x0, y0, (u+v+1.-rows)/2)

def tower(sc, u, v, r, z0, z1, R, left, row, cross):
    """A closed wooden lookout: boarded all round, with a railed platform on top."""
    def paint(c):
        o = planks(c, WOOD, 2); a = np.where(c.face == 1, c.u-u, c.v-v)
        for f in (1, 2): o[(c.face == f) & (np.abs(a) > r-.5)] = P('#F3C084', '#B87A40', '#84522E')[f]
        if cross:
            for lo, hi in cross:
                m = (c.face > 0) & (c.z >= lo) & (c.z < lo+2); o[m] = pick(c.face, P('#F3C084', '#F3C084', '#B87A40'))[m]
                m = (c.face > 0) & (np.abs(a) < 1) & (c.z >= hi-7) & (c.z < hi); o[m] = pick(c.face, P('#F3C084', '#F3C084', '#B87A40'))[m]; o[m & (np.abs(a) < .5) & (c.z >= hi-6) & (c.z < hi-1)] = SLIT
        d = (c.face == 1) & (np.abs(a) < 1.) & (c.z < z0+9); o[d] = DARK; o[d & (np.abs(a) < .55) & (c.z < z0+8)] = C('#D8503C')
        return o
    sc.add([box(u-r, v-r, z0, u+r, v+r, z1, paint)], LINE)
    sc.add([frustum(u, v, z1-3, r, r, R, R, 3, flat(*WOOD)), box(u-R, v-R, z1, u+R, v+R, z1+1.5, flat(*WOOD))], LINE)
    z = z1+1.5; red = lambda c: planks(c, RED, 1.5)
    sc.add([box(u-R, v-R, z, u+R, v-R+.6, z+5, red), box(u-R, v-R, z, u-R+.6, v+R, z+5, red)], LINE)
    guard(sc, u, v, z, left, row)
    rail = lambda c: np.where((c.z > z+4)[:, None], pick(c.face, WHITE), planks(c, RED, 1.5))
    sc.add([box(u-R, v+R-.6, z, u+R, v+R, z+5, rail), box(u+R-.6, v-R, z, u+R, v+R, z+5, rail)], LINE)

def flag(sc, u, v, z, h, wave, col=P('#FFE07A', '#FFC23A', '#DE9422')):
    """A pennant that lies along u, so it is as slanted as the walls."""
    sc.add([box(u-.25, v-.25, z, u+.25, v+.25, z+h, flat(*WHITE))], LINE, cast=False)
    def paint(c): return np.where((np.sin(c.u*1.5-wave*np.pi/2) > .1)[:, None], col[0], col[1])
    def f(a, b, c):
        k = (a-u)/4.; mid = z+h-3.2+np.sin((a-u)*1.5-wave*np.pi/2)*.8*k
        return np.maximum(np.maximum(np.abs(c-mid)-3*(1-k)-.2, np.abs(b-v)*4-.8), np.maximum(u+.2-a, a-u-4))
    sc.add([Field(f, ((u, v-.3, z+h-8), (u+4, v+.3, z+h+1)), paint, .1)], LINE, cast=False)

# --- the three levels ---------------------------------------------------------------------------
def level_1(k):
    sc = setup(1, 64); ground(sc, 1, [])
    def paint(c):
        r = planks(c, RED, 1.5); a = np.where(c.face == 1, c.u, c.v); lo = np.where(c.face == 1, -3.5, -3.5); hi = np.where(c.face == 1, 2.5, .5)
        for f in (1, 2): r[(c.face == f) & ((a < lo+.5) | (a >= hi-.5))] = WHITE[f]
        m = (c.face == 1) & (c.u >= -2.5) & (c.u < 1.5) & (c.z >= 8); r[m] = HATCH
        for i, col in enumerate(('#FFB02E', '#F0483E', '#8E54D8')): r[m & (np.abs(c.u+2-i*1.5) < .55) & (c.z < 10)] = C(col)
        m = (c.face == 2) & (c.v >= -2.5) & (c.v < -.5); r[m & (c.z >= 6) & (c.z < 13)] = WHITE[2]; r[m & (c.v >= -2) & (c.v < -1) & (c.z >= 7) & (c.z < 12)] = PANE
        return r
    sc.add([box(-3.5, -3.5, 1, 2.5, .5, 16, paint)], LINE)
    crate(sc, -.5, 1.1, 1, 4.6, 1.4, 4.5, MIX)
    def roof(c): r = pick(c.face, SLATE).copy(); r[(c.face == 0) & (np.floor(c.v*2) % 3 == 0)] *= .9; r[(c.face > 0) & (c.z < 17.)] = WHITE[1]; return r
    sc.add([box(-4, -4, 16, 3, 1, 18.5, roof)], LINE)
    guard(sc, -.6, -1.4, 18.5, k > 3, 0)
    pumpkin(sc, 2.7, 2.7, 1, 1.05); melon(sc, -2.3, 3., 1, .95)
    return sc, []

def level_2(k):
    sc = setup(2, 96); ground(sc, 2, [(-5, 0, -.5, 8)])
    fence(sc, -7.6, 7.6, -7.6, True); fence(sc, -7.6, 7.6, -7.6, False)
    barn(sc, -7, -6.6, 1.5, 1, 1, 14, 22.5, 28, (1.75, 10), (1.25, 6), (-5.6, -2.4))
    tower(sc, 5, -4.6, 1.9, 1, 27, 2.7, k > 3, 1, [(13, 23)])
    bed(sc, 0, 2.6, 7.4, 7.4); d = []
    for i, u in enumerate((1.6, 5.8)): d.append(bush(sc, u, 3.9, 2, 1.1, STRAW, i+1)); (melon, pumpkin)[i](sc, u, 6.2, 2, 1.3)
    bale(sc, 5, .2, 1); crate(sc, -6.5, 3.4, 1, 1.6, 3.4, 4, MIX)
    return sc, d

def level_3(k):
    sc = setup(3, 124); ground(sc, 3, [(-6.5, 0, -1.5, 12), (-1.5, .2, 5, 2.4)])
    fence(sc, -11.6, 11.6, -11.6, True); fence(sc, -11.6, 11.6, -11.6, False)
    barn(sc, -10.5, -10.5, 2.5, 0, 1, 19, 31, 39, (2.5, 14), (1.5, 8), (-9.3, -5.9, -2.6))
    flag(sc, -4, -.2, 40, 10, k % 4)
    tower(sc, 7.6, -7.6, 2.4, 1, 44, 3.3, k > 3, 2, [(14, 26), (30, 40)])
    d = []
    bed(sc, 5.2, -3.6, 11.4, 1.6)
    for u, v in ((6.5, -2.5), (10.1, -2.5), (6.5, .5), (10.1, .5)): pineapple(sc, u, v, 2)
    bed(sc, -11.4, 3, -7.4, 11.4)
    for i, v in enumerate((4.2, 6.2, 8.2, 10.2)):
        d.append(bush(sc, -9.4, v, 2, 1.5, GRAPE if i % 2 else STRAW, i))
    bed(sc, -.6, 3.4, 11.4, 11.4)
    for i, u in enumerate((1.5, 5.4, 9.3)):
        d.append(bush(sc, u+.2, 4.6, 2, 1.2, STRAW, i+4)); (melon if i % 2 == 0 else pumpkin)(sc, u, 7.4, 2, 1.45); (pumpkin if i % 2 == 0 else melon)(sc, u, 10, 2, 1.35)
    bale(sc, 3.9, -1.6, 1, 2., 2.6); crate(sc, -8.9, 1.4, 1, 3.4, 1.8, 4.5, MIX)
    return sc, d

def picture(n, k):
    sc, d = (level_1, level_2, level_3)[n-1](k); sc.shadows()
    im = Image.fromarray(np.dstack([sc.rgb.clip(0, 255), sc.a*255.]).astype('uint8'), 'RGBA').copy(); dots(im, d); return im

def glow(im):
    """The windows, the slits of the tower and the stand's hatch, lit from inside, in a shadow or not."""
    a = np.asarray(im).astype(float); out = np.zeros(a.shape)
    for c, g in ((PANE, '#FFE08A'), (SLIT, '#FFC95C'), (HATCH, '#E8923A')):
        for k in (1., np.array([.80, .72, .80])):
            m = np.abs(a[..., :3]-c*k).max(-1) < 1.5; out[m & (a[..., 3] > 0)] = [*C(g), 255]
    return Image.fromarray(out.astype('uint8'), 'RGBA')

FOOD = [
    (['......o', '....ooo', '..oorgo', 'oorkrgo', '.orrgwo', '..oogoo', '....oo.'], {'o': '#2A1F1A', 'r': '#F2505A', 'k': '#5A1A28', 'g': '#4FB040', 'w': '#4FB040'}),
    (['...g.g.', '..ogggo', '.orrrro', '.oryrro', '.orrryo', '..orro.', '...oo..'], {'o': '#2A1F1A', 'r': '#F0483E', 'y': '#FFD977', 'g': '#4FB040'}),
    (['..g.g.g', '...ggg.', '..oooo.', '.oyhyyo', '.oyyhyo', '.ohyyyo', '..oooo.'], {'o': '#2A1F1A', 'y': '#FFC93A', 'h': '#D08420', 'g': '#4FB040'})]
def props():
    """In the same place as the Cheese Shop's cheese, pointed at the mouth."""
    sheet = Image.new('RGBA', (24*9, 20)); px = sheet.load()
    for n, (art, key) in enumerate(FOOD):
        for f in range(3):
            for r, row in enumerate(art):
                line = row[2*f:]                          # Bitten off from the left, with a fresh edge.
                for k, ch in enumerate(line):
                    if f and k == 0 and ch not in '.g': ch = 'o'
                    if ch != '.': px[24*(3*n+f)+17+2*f+k, 6+r] = tuple(int(q) for q in C(key[ch]))+(255,)
    return sheet

if __name__ == '__main__':
    out = sys.argv[1] if len(sys.argv) > 1 else MERGE; os.makedirs(os.path.join(out, 'night'), exist_ok=True); props().save(os.path.join(out, 'farm_props.png'), optimize=True)
    for n in (1, 2, 3):
        fr = [picture(n, k) for k in range(FRAMES)]; w, h = fr[0].size; sheet = Image.new('RGBA', (w*FRAMES, h)); night = sheet.copy()
        for k, f in enumerate(fr):
            assert not np.asarray(f)[0, :, 3].any(), f'level {n} sticks out at the top'
            sheet.paste(f, (w*k, 0)); night.paste(glow(f), (w*k, 0))
        sheet.save(os.path.join(out, f'farm_{n}.png'), optimize=True); night.save(os.path.join(out, 'night', f'farm_{n}.png'), optimize=True)
