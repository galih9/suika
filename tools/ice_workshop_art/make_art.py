"""Draws the Ice Workshop, a merge line of three levels: python3 tools/ice_workshop_art/make_art.py [folder]
  ice_shop_1.png   32x64 a frame, one tile: the Ice Stand
  ice_shop_2.png   64x100 a frame, 2x2 tiles: the Ice Hut
  ice_shop_3.png   96x140 a frame, 3x3 tiles: the Ice Workshop
  night/ice_shop_1..3.png   what shines in the dark: the lit panes, and the ice sign on the roof of levels 1 and 2
  ice_shop_props.png   24x20 a frame: ice lollies in a cat's paw, three flavours, each whole and after one and two bites
Each is a row of FRAMES frames: the cats saw and stack ice, and the crane of level 3 lets a block down and up again.
The walls are solid ice bricks with coloured pieces from Build the Igloo set in them; nothing is see-through.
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
LINE = '#2B3F78'                                              # Cold things.
WLINE = '#4E2A20'                                             # Wood.
SNOW = P('#FFFFFF', '#DCEBFA', '#B4CBEA')
ICE = P('#DDF6FF', '#A4DCF6', '#6FB2E2')
SEAM = P('#B9E4F8', '#7DBFE8', '#4F90CC')
SHINE = P('#FFFFFF', '#DDF6FF', '#9AD0F0')
WOOD = P('#E3A768', '#C98A4B', '#A0683A')
STEEL = P('#E4EAF6', '#8C9ABA', '#6C7A9C')
LAMP = C('#FFD36A')
# The colours of the pieces in Build the Igloo: top, left, right.
RED = P('#FF9A92', '#F0585C', '#C43A4C')
ORANGE = P('#FFC07A', '#FB8F3C', '#D06A26')
YELLOW = P('#FFE98A', '#FBC733', '#D69A20')
GREEN = P('#98EE9C', '#4FC76A', '#339A52')
BLUE = P('#9CC2FF', '#5A8CF2', '#3C64C8')
PURPLE = P('#D4AEFF', '#A070EA', '#7A4CC4')
PINK = P('#FFB4DC', '#F872B4', '#CC4C90')
CELL, UP = 2., 4.                                             # A square of a piece in a wall: 4 x 4 pixels.
SAW = [0, 1, 2, 1, 0, 1, 2, 1]

def setup(n, h):
    iso.W, iso.H, iso.CX, iso.CY = 32*n, h, 16*n, h-8*n
    return iso.Scene()

# --- ice ----------------------------------------------------------------------------------------
def cube(u, v, z, e, h, pal):
    """One block of ice: a light rim on top and a glint on the lit side."""
    def paint(c):
        r = pick(c.face, pal).copy(); a = c.u-(u-e/2); b = c.v-(v-e/2); y = c.z-z
        r[(c.face > 0) & (y > h-1)] = pal[0]
        r[(c.face == 1) & (a >= .5) & (a < 1) & (y > h-3.2) & (y <= h-1)] = np.minimum(pal[0]*.5+128, 255)
        r[(c.face == 0) & (a < .55) | (c.face == 0) & (b < .55)] = np.minimum(pal[0]*.45+140, 255)
        return r
    return box(u-e/2, v-e/2, z, u+e/2, v+e/2, z+h, paint)
def blocks(sc, lst, e, h, line=LINE):
    """lst: (u, v, z, colour), each square with its own dark line, back ones first."""
    for u, v, z, pal in lst: sc.add([cube(u, v, z, e, h, pal)], line)

def bricks(c, u0, v0, z0, inlay=()):
    """A wall of ice bricks. inlay: (face, first cell, first row from the ground, cells, colour)."""
    a = np.where(c.face == 1, c.u-u0, c.v-v0); y = c.z-z0
    i, j = np.floor(a/CELL).astype(int), np.floor(y/UP).astype(int); fa, fy = a-i*CELL, y-j*UP
    r = pick(c.face, ICE).copy(); wall = c.face > 0
    end = (i+j) % 2 == 0                                       # bricks of two cells, half a brick aside in each row
    r[wall & (fy < 1)] = pick(c.face, SEAM)[wall & (fy < 1)]
    m = wall & end & (fa < .5); r[m] = pick(c.face, SEAM)[m]
    m = wall & (fy >= 3) & ~(end & (fa < .5)) & (noise(i+(~end), j, 5) > .45); r[m] = pick(c.face, SHINE)[m]
    for f, i0, j0, cells, pal in inlay:
        for di, dj in cells:
            m = (c.face == f) & (i == i0+di) & (j == j0+dj); r[m] = pal[f]
            r[m & (fy >= 3)] = pal[0] if f == 1 else pal[1]; low = m & ((fy < 1) | (fa < .5)); r[low] = pal[f]*.86
    return r
T_ = [(0, 0), (1, 0), (2, 0), (1, 1)]
L_ = [(0, 0), (1, 0), (0, 1), (0, 2)]
S_ = [(0, 0), (1, 0), (1, 1), (2, 1)]
O_ = [(0, 0), (1, 0), (0, 1), (1, 1)]
I_ = [(0, 0), (0, 1), (0, 2)]

def hall(sc, u0, v0, u1, v1, z0, z1, inlay, door, windows, over=.6):
    """A closed ice-brick house with a flat roof under thick snow. door: (middle, half width, height) on the lit
    side; windows: (face, from, to, low, high)."""
    def paint(c):
        r = bricks(c, u0, v0, z0, inlay); y = c.z-z0
        for f, a0, a1, y0, y1 in windows:
            a = c.u if f == 1 else c.v; m = (c.face == f) & (a >= a0) & (a < a1) & (y >= y0) & (y < y1); r[m] = WOOD[f]
            g = m & (a >= a0+.5) & (a < a1-.5) & (y >= y0+1) & (y < y1-1); r[g] = LAMP; r[g & (y >= y1-3)] = C('#FFF0B0')
            r[g & (np.abs(a-(a0+a1)/2) < .26)] = WOOD[f]
        if door:
            d, w, h = door; a = np.abs(c.u-d); m = (c.face == 1) & (a < w+.5) & (y < h+1); r[m] = WOOD[0]*.98
            m = (c.face == 1) & (a < w) & (y < h); r[m] = C('#A0683A'); r[m & (np.floor((c.u-d+w)*2) % 3 == 2)] = C('#7E4C2C')
            m &= (y >= h-5) & (y < h-2) & (a < w-.5); r[m] = LAMP; r[(c.face == 1) & (c.u >= d+w-1) & (c.u < d+w-.5) & (y >= 5) & (y < 6)] = C('#FFE27A')
        return r
    sc.add([box(u0, v0, z0, u1, v1, z1, paint)], LINE)
    snow(sc, u0-over, v0-over, u1+over, v1+over, z1, 3.5)

def snow(sc, u0, v0, u1, v1, z, h):
    """A thick cap of snow whose lower edge hangs down in uneven tongues."""
    def paint(c):
        r = pick(c.face, SNOW).copy(); a = np.where(c.face == 1, c.u-u0, c.v-v0+37)
        drip = 2.6*noise(np.floor(a*2/3), c.face, 11)+.1; r[(c.face > 0) & (c.z < z-drip+.6)] = -1
        r[(c.face > 0) & (c.z >= z+h-1)] = SNOW[0]
        s = noise(c.u*2-c.v*2, c.u+c.v, 4); r[(c.face == 0) & (s > .95)] = SNOW[1]
        return r
    sc.add([box(u0, v0, z-2, u1, v1, z+h, paint)], LINE)

def ground(sc, n, path=()):
    k = 4*n
    def paint(c):
        r = pick(c.face, SNOW).copy(); s = noise(c.u*2, c.v*2, 7); r[(c.face == 0) & (s > .94)] = C('#E3EEFB')
        for u0, v0, u1, v1 in path:
            m = (c.face == 0) & (c.u >= u0) & (c.u < u1) & (c.v >= v0) & (c.v < v1); r[m] = C('#CFE2F6'); r[m & (s > .8)] = C('#B9D3EE')
        return r
    sc.add([box(-k, -k, 0, k, k, 1, paint)], LINE)

# --- wood and tools --------------------------------------------------------------------------------
def boards(c, along='u'):
    r = pick(c.face, WOOD).copy(); a = c.u if along == 'u' else c.v; r[(c.face == 0) & (np.floor(a*2) % 4 == 0)] *= .88; return r
def bench(sc, u, v, z, eu, ev, h):
    legs = [box(u+a*(eu-.4)-.4, v+b*(ev-.4)-.4, z, u+a*(eu-.4)+.4, v+b*(ev-.4)+.4, z+h-1.5, flat(*WOOD)) for a in (-1, 1) for b in (-1, 1)]
    sc.add(legs+[box(u-eu, v-ev, z+h-1.5, u+eu, v+ev, z+h, boards)], WLINE)
def saw(sc, u, v, z, length, k):
    """A long hand saw that lies along u, its handle at u; it slides k pixels to and fro."""
    u = u+k*.5
    def blade(c):
        r = pick(c.face, STEEL).copy(); low = c.z < z+1; r[low & (np.floor(c.u*2) % 2 == 0)] = C('#46557E'); r[c.z >= z+2.4] = STEEL[0]; return r
    sc.add([box(u+1, v-.25, z, u+1+length, v+.25, z+3.4, blade), box(u-.4, v-.35, z+.2, u+1, v+.35, z+4, flat('#FF8A78', '#E2463A', '#B42C30'))], LINE, cast=False)
def chips(sc, u, v, z, k):
    """Crumbs of ice that fly from the cut."""
    for i, (a, b, c) in enumerate([(.6, 1.2, 2.), (1.2, .8, 4.), (-.2, 1.6, 3.), (1.6, 1.4, 1.)]):
        if (i+k) % 3: continue
        q = (k+i) % 4/4.; sc.add([box(u+a, v+b+q, z+c-q*2, u+a+.5, v+b+q+.5, z+c-q*2+1, flat('#FFFFFF', '#DDF6FF', '#BFE6FA'))], LINE, outline=False, cast=False)

# --- cats -----------------------------------------------------------------------------------------
HAT = {'red': ('#FF7A6C', '#D93A44'), 'blue': ('#7CB4FF', '#3F72D8'), 'green': ('#7EDC7C', '#2F9A56'), 'pink': ('#FF9ACB', '#DB4C96')}
def cat(sc, u, v, z, cell, hat, left=False, dy=0):
    """One of the game's own cats in its winter jumper (cat_outfits.png), with a knitted bobble hat. (u, v) is where it sits."""
    row, col = cell; im = Image.open(MERGE+'cat_outfits.png').convert('RGBA').crop((24*col, 20*row, 24*col+24, 20*row+20)); px = im.load()
    for y in range(20):                                       # its ground shadow stays behind
        for x in range(24):
            if px[x, y][3] < 250: px[x, y] = (0, 0, 0, 0)
    big = Image.new('RGBA', (24, 26)); big.alpha_composite(im, (0, 6)); px = big.load()
    xs = [(x, y) for y in range(26) for x in range(24) if px[x, y][3]]; dark = px[min(xs, key=lambda q: q[1])]
    top = min(y for x, y in xs); head = [x for x, y in xs if y <= top+3]; a, b = min(head), max(head)
    hi, lo = (tuple(int(q) for q in C(k))+(255,) for k in HAT[hat]); w, g = (255, 255, 255, 255), (206, 220, 240, 255); m = (a+b)//2
    for x in range(a+1, b): px[x, top+2] = w if x % 2 else g; px[x, top+1] = hi if x <= m else lo
    for x in range(a+2, b-1): px[x, top] = hi if x <= m else lo; px[x, top-1] = dark
    for y in (top-2, top-1):
        for x in (m, m+1): px[x, y] = w if x == m else g
    for p in ((m-1, top-2), (m+2, top-2), (m-1, top-1), (m+2, top-1), (m, top-3), (m+1, top-3)): px[p] = dark
    foot = max(y for x, y in xs); mid = 11.
    if left: big = big.transpose(Image.FLIP_LEFT_RIGHT); mid = 12.
    x0, y0 = scr(u, v, z); x0, y0 = int(round(x0-mid)), int(round(y0))-foot-dy
    rows = np.arange(26)[:, None]+y0+.5-iso.CY; sc.flat(big, x0, y0, (u+v+1.-rows)/2)
SIT, PUSH, LIFT = 11, 9, 10                                   # columns in rows 10-14: sitting, paw out, paw up

def sawyer(sc, u, v, z, row, hat, k, block=ICE, wide=2.2, table=3.):
    """A cat that saws a big block of ice on a bench. (u, v) is the cat."""
    b = u+4.6
    bench(sc, b, v, z, 1.9, 1.5, table); sc.add([cube(b, v, z+table, wide*1.25, 5, block)], LINE)
    cat(sc, u, v, z, (row, PUSH), hat); saw(sc, u+1.9, v+.5, z+8.2, 5.4, SAW[k]); chips(sc, b, v, z+table, k)

def stacker(sc, u, v, z, row, hat, k, pile, new):
    """A cat beside a pile of coloured ice: the next block rides on its head, then lies on top of the pile."""
    e, h = 2.3, 5.; pu, pv = u+4.1, v-1.1
    blocks(sc, [(pu, pv, z+i*h, p) for i, p in enumerate(pile)], e, h)
    if k > 3: blocks(sc, [(pu, pv, z+len(pile)*h+(1.5 if k == 4 else 0), new)], e, h)
    cat(sc, u, v, z, (row, LIFT if k in (3, 4) else SIT), hat)
    return (u, v, new) if k < 4 else None

def crane(sc, u, v, z, h, reach, drop, piece):
    """A wooden crane whose arm lies along v; piece hangs from its hook."""
    p = flat(*WOOD); r = lambda a, b, w=.45: rod(a, b, w, round_(WOOD, (.6, .1)))
    sc.add([box(u-1.6, v-1.6, z, u+1.6, v+1.6, z+2, p), box(u-.7, v-.7, z+2, u+.7, v+.7, z+h, p)], WLINE)
    sc.add([box(u-.6, v-3, z+h, u+.6, v+reach+1, z+h+2.6, lambda c: boards(c, 'v')), r((u, v+.7, z+h-8), (u, v+4.2, z+h))], WLINE)
    sc.add([box(u-1.3, v-3.4, z+h-2.5, u+1.3, v-1.2, z+h+1, flat('#A8B4CE', '#7E8CAC', '#5C6888'))], LINE)
    e, hh = 2.3, 5.; y = z+h-drop; low = min(b for _, b in piece[0])
    top = {a: max(b for x, b in piece[0] if x == a) for a, _ in piece[0]}; t = y+(top[1]+1)*hh
    sc.add([box(u-.2, v+reach-.2, t, u+.2, v+reach+.2, z+h, flat('#8E6A4A', '#7A5638', '#5E4028'))], WLINE, outline=False, cast=False)
    blocks(sc, [(u, v+reach+(a-1)*e, y+b*hh, piece[1]) for a, b in sorted(piece[0], key=lambda q: (q[1], q[0]))], e, hh)

def sign(sc, u, v, z, e, h, cells, pal):
    """A piece of coloured ice that stands on the roof, along u, as slanted as the wall below."""
    blocks(sc, [(u+i*e, v, z+j*h, pal) for i, j in sorted(cells, key=lambda q: (q[1], q[0]))], e, h)

def dome(sc, u, v, z, r, h):
    """The igloo on the roof: closed, of white bricks in rings."""
    def paint(c):
        l = light(c.n); y = (c.z-z)/h; ring = np.floor(y*5.); a = np.arctan2(c.v-v, c.u-u)/(2*np.pi)
        o = pick((l < .72).astype(int)+(l < .18), P('#FFFFFF', '#DCEBFA', '#B4CBEA')).copy()
        n = np.array([14, 14, 12, 9, 5, 1])[np.clip(ring, 0, 5).astype(int)]; f = (a*n+ring*.5) % 1
        k = ((y*5.) % 1 < .2) | ((f*2*np.pi*r*np.sqrt(np.clip(1-y*y, .02, 1))/n < .42) & (ring < 5)); o[k & (y > .05)] = pick((l < .72).astype(int)+(l < .18), P('#C6DCF2', '#A6C4E6', '#84A6D2'))[k & (y > .05)]
        w = np.hypot((c.u-u-.3)*2, c.z-z-5.) ; m = (c.v > v) & (w < 4); o[m] = WOOD[1]; o[m & (w < 2.9)] = LAMP; o[m & (w < 2.9) & (c.z > z+6)] = C('#FFF0B0')      # a round window
        return o
    sc.add([ball(u, v, z, r, paint, h)], LINE)
def flag(sc, u, v, z, h, wave, col=P('#FF8A78', '#F0585C')):
    sc.add([box(u-.25, v-.25, z, u+.25, v+.25, z+h, flat(*WOOD))], WLINE, cast=False)
    paint = lambda c: np.where((np.sin(c.u*1.5-wave*np.pi/2) > .1)[:, None], col[0], col[1])
    def f(a, b, c):
        k = (a-u)/4.; mid = z+h-3.2+np.sin((a-u)*1.5-wave*np.pi/2)*.8*k
        return np.maximum(np.maximum(np.abs(c-mid)-3*(1-k)-.2, np.abs(b-v)*4-.8), np.maximum(u+.2-a, a-u-4))
    sc.add([Field(f, ((u, v-.3, z+h-8), (u+4, v+.3, z+h+1)), paint, .1)], WLINE, cast=False)

# --- the three levels ---------------------------------------------------------------------------
def level_1(k):
    sc = setup(1, 64); ground(sc, 1)
    hall(sc, -3.5, -3.5, 2.5, -.5, 1, 21, [(1, 1, 3, [(0, 0), (1, 0)], PINK), (2, 0, 2, [(0, 0), (0, 1)], YELLOW)], None, [], .4)
    sign(sc, -1.7, -2, 24.5, 2.3, 5, [(0, 0), (1, 0), (0, 1)], ORANGE)
    b = 2.1; bench(sc, b, 1.6, 1, 1.5, 1.3, 3); sc.add([cube(b, 1.6, 4, 2.4, 5, ICE)], LINE)
    cat(sc, -1.9, 1.9, 1, (10, PUSH), 'green'); saw(sc, -.1, 2.1, 8.6, 3.6, SAW[k]*.8); chips(sc, b-.4, 1.4, 5, k)
    return sc, None

def level_2(k):
    sc = setup(2, 100); ground(sc, 2, [(-1.4, 0, 1.6, 8)])
    hall(sc, -7, -7, 5, 0, 1, 25, [(1, 1, 2, L_, PURPLE), (2, 0, 3, T_, GREEN)], (.1, 1.5, 11), [(2, -4.5, -1.5, 3, 10)])
    sign(sc, -4., -3.5, 28.5, 3., 7, T_, ORANGE)
    sawyer(sc, -5.4, 4.6, 1, 12, 'red', k)
    q = stacker(sc, 2.6, 6.1, 1, 14, 'pink', k, [BLUE], RED)
    return sc, q

def level_3(k):
    sc = setup(3, 140); ground(sc, 3, [(-3.6, 0, .4, 12), (.4, 0, 4.4, 3)])
    hall(sc, -11, -11, 5, -1, 1, 33, [(1, 1, 2, L_, PURPLE), (1, 4, 5, S_, GREEN), (2, 2, 5, T_, PINK)], (-1.6, 2, 14), [(2, -4.5, -1.5, 5, 13)])
    dome(sc, -3, -6, 36.5, 4.6, 14); flag(sc, -3, -6, 50, 10, k % 4)
    d = [0, 1, 2, 3, 3, 3, 2, 1][k]
    blocks(sc, [(8.6, 1.+(a-1)*2.3, 1+b*5, p) for a, b, p in [(0, 0, BLUE), (1, 0, BLUE), (2, 0, GREEN), (0, 1, YELLOW), (2, 1, GREEN)]], 2.3, 5)
    crane(sc, 8.6, -7.6, 1, 44, 8.6, 26+d*2, ([(0, 1), (1, 1), (2, 1), (1, 0)], ORANGE))
    sawyer(sc, -9, 6.4, 1, 13, 'blue', k)
    q = stacker(sc, 2.8, 8.6, 1, 11, 'green', k, [PURPLE], YELLOW)
    return sc, q

def picture(n, k):
    sc, q = (level_1, level_2, level_3)[n-1](k)
    sc.shadows()
    if q:                                                     # the block on the cat's head comes last
        u, v, pal = q; sc.add([cube(u+.55, v-.55, 1+18, 2.3, 5, pal)], LINE); sc.t[:] = sc.t
    return Image.fromarray(np.dstack([sc.rgb.clip(0, 255), sc.a*255.]).astype('uint8'), 'RGBA')

def glow(im, sign):
    """The lit panes (and the sign's ice), in a shadow or not."""
    a = np.asarray(im).astype(float); out = np.zeros(a.shape)
    for c, g in [(LAMP, '#FFE08A'), (C('#FFF0B0'), '#FFF6CF')]+([(ORANGE[0], '#FFC07A'), (ORANGE[1], '#FB8F3C'), (ORANGE[2], '#D06A26')] if sign else []):
        for k in (1., np.array([.80, .72, .80])): out[(np.abs(a[..., :3]-c*k).max(-1) < 1.5) & (a[..., 3] > 0)] = [*C(g), 255]
    return Image.fromarray(out.astype('uint8'))
def props():
    """In the same place as the Bakery's cake."""
    art = (['.ooo.', 'ohcco', 'ohcco', 'occco', 'occdo', 'ooooo', '..w..', '..w..'],
           ['.....', '..oo.', '.occo', 'ohcco', 'occdo', 'ooooo', '..w..', '..w..'],
           ['.....', '.....', '.....', '..oo.', '.ocdo', 'ooooo', '..w..', '..w..'])
    sheet = Image.new('RGBA', (24*9, 20)); px = sheet.load()
    for i, pal in enumerate((PINK, BLUE, YELLOW)):
        key = {'o': C('#2A1F1A'), 'h': C('#FFFFFF'), 'c': pal[1], 'd': pal[2], 'w': C('#E3A768')}
        for f, rows in enumerate(art):
            for y, row in enumerate(rows):
                for x, ch in enumerate(row):
                    if ch != '.': px[24*(3*i+f)+18+x, 5+y] = tuple(int(q) for q in key[ch])+(255,)
    return sheet

if __name__ == '__main__':
    out = sys.argv[1] if len(sys.argv) > 1 else MERGE; os.makedirs(os.path.join(out, 'night'), exist_ok=True)
    props().save(os.path.join(out, 'ice_shop_props.png'), optimize=True)
    for n in (1, 2, 3):
        fr = [picture(n, k) for k in range(FRAMES)]; w, h = fr[0].size; sheet = Image.new('RGBA', (w*FRAMES, h)); night = sheet.copy()
        for k, f in enumerate(fr):
            assert not np.asarray(f)[0, :, 3].any(), f'level {n} sticks out at the top'
            sheet.paste(f, (w*k, 0)); night.paste(glow(f, n < 3), (w*k, 0))
        sheet.save(os.path.join(out, f'ice_shop_{n}.png'), optimize=True); night.save(os.path.join(out, 'night', f'ice_shop_{n}.png'), optimize=True)
