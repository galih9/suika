"""Draws the Carnival Booth, a merge line of three levels: python3 tools/carnival_booth/booth.py [folder]
  booth_1.png  32 wide a frame, one tile;  booth_2.png  64, 2x2 tiles;  booth_3.png  96, 3x3 tiles.
Each is a row of FRAMES frames: a fruit flies at the target wall, one target drops and pops up again, bulbs blink.
The target wall is a solid painted wall outside a closed house, never an open room.
The cats are not in the sheets: they are the game's own cats, at SPOTS. Shares its bricks with the Juice Bar.
Also writes night/booth_1..3.png, the same frames with only what shines at night (bulbs, target wall, windows), and
booth_props.png, the plush cats that visitors win: 4 colours, in frames like those of the cats."""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', 'juice_bar'))
sys.dont_write_bytecode = True
import numpy as np
from PIL import Image
import bar, iso
from bar import MERGE, FRAMES, setup, ledge
from iso import C, P, box, rod, ball, lathe, Field, flat, round_, pick, light
def shine(sc, keep=lambda a: a[..., 0] >= 0):
    """What was drawn last is lit at night, where keep(colours) says so. Whatever is drawn in front later hides it."""
    if not hasattr(sc, 'shine'): sc.shine = {}
    sc.shine[sc.n] = (sc.id == sc.n) & ~sc.line & keep(sc.rgb)
def one_of(*cols): return lambda a: np.any([np.abs(a-C(q)).sum(-1) < 3 for q in cols], 0)
LINE = '#1E2A5E'; RLINE = '#6B1830'; WLINE = '#5A2E22'
BLUE = P('#6C8CF0', '#4468DC', '#2F4AAE'); NAVY = P('#4058B8', '#30479E', '#22337C')
RED = P('#FF6B62', '#EE4048', '#BE2A40'); CREAM = P('#FFFDF2', '#FFF3D8', '#DCCBC0'); GOLD = P('#FFE98A', '#FFCB3A', '#DE9524')
FRUIT = {'berry': ('#FF8A80', '#EE3A4C', '#B4203C'), 'lemon': ('#FFF59A', '#FFD62E', '#E0A01E'), 'blue': ('#8FB4FF', '#4A72E4', '#3048AC'),
         'lime': ('#C8F47A', '#7ED040', '#4A9A34'), 'grape': ('#D0A0FF', '#9A5CE0', '#6C38AC'), 'orange': ('#FFC870', '#FF9A2A', '#D87018')}
# cats: level -> (u, v, z, faces left)
SPOTS = {1: [(6.0, .6, 0, 1)], 2: [(-1.2, 7.4, 2, 0)], 3: [(-6.6, 10.6, 2, 0), (4.4, 10.6, 2, 1)]}

def tent(sc, u, v, z, r, h, n, top=.5, lip=4, bulbs=None):
    """A square striped tent that sweeps up to its pole, with a scalloped edge that hangs down."""
    rad = lambda c: np.where(c < z, r, top+(r-top)*(1-np.clip((c-z)/h, 0, 1))**1.45)
    def side(c): return np.where(c.face == 2, c.v-v, np.where(c.face == 1, c.u-u, np.where(np.abs(c.u-u) > np.abs(c.v-v), c.v-v, c.u-u)))
    def paint(c):
        right = (c.u-u) > (c.v-v); a = np.where(right, c.v-v, c.u-u); k = np.floor((a/np.maximum(rad(c.z), .01)+1)/2*n)
        f = np.where(right, 2, 1); up = c.z >= z; red = k % 2 == 0
        o = np.where(red[:, None], pick(f, RED), pick(f, CREAM))
        o[up & (c.z > z+h*.45) & red & ~right] = C('#FF5A58')
        q = (a/r+1)/2*n-k; hang = np.abs(q-.5)*2
        o[~up & (c.z < z-lip+1.2+hang**3*2.2)] = -1
        o[~up & (c.z > z-1.4)] = pick(f, GOLD)[~up & (c.z > z-1.4)]
        if bulbs is not None:
            b = ~up & (c.z > z-1.4) & (np.floor((a+r)*2) % 4 == 2*(bulbs % 2)); o[b] = C('#FFFFFF')
        return o
    f = lambda a, b, c: np.maximum(np.maximum(np.abs(a-u), np.abs(b-v))-rad(c), np.maximum(c-z-h, z-lip-c))
    sc.add([Field(f, ((u-r, v-r, z-lip), (u+r, v+r, z+h)), paint)], RLINE)
    if bulbs is not None: shine(sc, one_of('#FFFFFF', '#FFCB3A', '#DE9524'))

def pennant(sc, u, v, z, h, k, col=BLUE):
    sc.add([rod((u, v, z), (u, v, z+h), .28, flat(*GOLD))], WLINE)
    w = (0, .3, .5, .3, 0, -.3, -.5, -.3)[k]
    def f(a, b, c):
        t = (a-u)/3.6; return np.maximum(np.maximum(-t, t-1), np.maximum(np.abs(b-v-w*t)-.25, np.abs(c-(z+h-3-t*1.))-3.2*(1-t)))
    sc.add([Field(f, ((u, v-1, z+h-8), (u+3.6, v+1, z+h+1)), lambda c: pick(np.minimum(c.face, 2), col), .12)], LINE)

def fruit(sc, u, v, z, r, kind, leaf=True):
    """A small round fruit with a clean leaf."""
    sc.add([ball(u, v, z, r, round_(FRUIT[kind], (.80, .05)))], RLINE, cast=False); shine(sc)
    if leaf: sc.add([box(u-.45, v-.3, z+r*iso.ZK-.6, u+.55, v+.3, z+r*iso.ZK+1.1, flat('#8EE05A', '#58B840', '#33803A'))], RLINE, outline=False, cast=False)

def strawberry(sc, u, v, z, r, h):
    """The sign of the line, on top of the tent: broad shoulders, a pointed foot, seeds in rows and a crown of leaves."""
    rad = lambda q: r*np.where(q < h*.68, np.sin(np.clip(q/(h*.68), 0, 1)*np.pi/2)**.75*.98+.02, np.sqrt(np.clip(1-((q-h*.68)/(h*.34))**2, 0, 1)))
    def paint(c):
        o = round_(FRUIT['berry'], (.86, .1))(c); x, y = np.floor(2*((c.u-u)-(c.v-v))), np.floor((c.u-u)+(c.v-v)-c.z)
        row = np.floor(y/4); o[(y % 4 == 0) & ((x+3*(row % 2)) % 6 == 0) & (c.z < z+h*.8)] = C('#FFE98A'); return o
    sc.add([lathe(u, v, z, h, rad, paint)], RLINE)
    top = z+h*.9
    def crown(a, b, c):                                   # hugs the fruit, with points that hang down
        g = np.arctan2(b-v, a-u); low = z+h*(.87-.17*np.cos(5*(g-np.pi/4))); return np.maximum(np.hypot(a-u, b-v)-rad(np.clip(c-z, 0, h))-.35, low-c)
    leaf = round_(P('#9AE860', '#58B840', '#33803A'), (.8, .3))
    sc.add([Field(crown, ((u-r-.4, v-r-.4, z+h*.5), (u+r+.4, v+r+.4, z+h*1.02)), leaf, .12), rod((u, v, top), (u+.4, v-.4, z+h+4), .45, leaf)], '#22582E')

def walls(sc, u0, v0, u1, v1, z0, z1):
    def paint(c):
        o = pick(c.face, BLUE); a = np.where(c.face == 1, c.u-u0, c.v-v0); f = c.face > 0; o[f & (np.floor(a*2) % 5 == 0)] *= .93
        hi = np.where(c.face == 1, u1-u0, v1-v0); m = f & (c.z < z0+3); o[m] = pick(c.face, NAVY)[m]; m = f & ((a < .8) | (a >= hi-.8)); o[m] = pick(c.face, CREAM)[m]; return o
    sc.add([box(u0, v0, z0, u1, v1, z1, paint)], LINE)

def board(sc, at, a0, a1, z0, z1):
    """The solid wall behind the targets: painted planks with sun rays, in a gold frame. No sky, or it looks see-through."""
    def paint(c):
        o = pick(c.face, GOLD); i = (c.face == 1) & (c.u > a0+.5) & (c.u < a1-.5) & (c.z > z0+1) & (c.z < z1-1)
        g = np.arctan2(c.z-z0+3, (c.u-(a0+a1)/2)*2.45); ray = np.floor(g/np.pi*11) % 2 == 0
        o[i] = np.where(ray[:, None], C('#FFF0B8'), C('#FFD98A'))[i]
        return o
    sc.add([box(a0, at-.1, z0, a1, at+.35, z1, paint)], WLINE); sc.noshade[sc.id == sc.n] = True; shine(sc)      # bright, so that it reads as a wall

def targets(sc, at, row, z, r, k, hit=None, seed=0):
    """Fruit on a white shelf. The one that is hit drops behind the shelf and comes back up."""
    sc.add([box(row[0]-r-.5, at, z-1.4, row[-1]+r+.5, at+.9, z, flat(*CREAM))], WLINE)
    for i, u in enumerate(row):
        dz = (0, 1, 1, 0, 0, 1, 1, 0)[(k+4*i+seed) % 8]
        if i == hit:
            if k in (4, 5, 6):
                if k < 6: star(sc, u, at+1.5, z+r*2.4, 1 if k == 4 else 2)
                continue
            if k == 7: dz = -1
        fruit(sc, u, at+.75, z+r*iso.ZK+dz-.3, r, KINDS[(i*2+seed) % 6])
KINDS = ('berry', 'lemon', 'grape', 'orange', 'blue', 'lime')

def dots(sc, u, v, z, pts, col):
    """Single clean pixels round a point, in front of it."""
    x, y = iso.scr(u, v, z); x, y = int(x), int(y)
    for a, b in pts:
        if 0 <= y+b < iso.H and 0 <= x+a < iso.W: sc.rgb[y+b, x+a] = C(col); sc.a[y+b, x+a] = True; sc.noshade[y+b, x+a] = True; sc.t[y+b, x+a] = 60
def star(sc, u, v, z, s):
    if s == 1: dots(sc, u, v, z, [(0, 0), (1, 0), (-1, 0), (0, 1), (0, -1), (2, 0), (-2, 0), (0, 2), (0, -2)], '#FFE24A'); dots(sc, u, v, z, [(0, 0)], '#FFFFFF')
    else: dots(sc, u, v, z, [(3, 0), (-3, 0), (0, 3), (0, -3), (2, 2), (-2, 2), (2, -2), (-2, -2)], '#FFF6B0')

def counter(sc, u0, v0, u1, v1, z, h, n):
    def paint(c):
        a = np.where(c.face == 1, (c.u-u0), (c.v-v0)); o = np.where((np.floor(a/n) % 2 == 0)[:, None], pick(c.face, RED), pick(c.face, CREAM)); m = c.z < z+1.6; o[m] = pick(c.face, NAVY)[m]; return o
    sc.add([box(u0, v0, z, u1, v1, z+h, paint)], RLINE)
    sc.add([box(u0-.4, v0-.3, z+h, u1+.4, v1+.4, z+h+1.6, flat(*GOLD))], WLINE)

def bullseye(sc, u, v, z, r, th=.4):
    """A round target on the wall that looks to +u, as slanted as the wall."""
    K = iso.ZK
    def paint(c):
        d = np.hypot(c.v-v, (c.z-z)/K)/r; o = np.tile(C('#D6394A'), (len(d), 1)); o[d < .74] = C('#F2E4DA'); o[d < .44] = C('#D6394A'); o[c.u < u+th-.1] = C('#8E2038'); return o
    sc.add([Field(lambda a, b, c: np.maximum(np.hypot(b-v, (c-z)/K)-r, np.maximum(u-a, a-u-th)), ((u, v-r, z-r*K), (u+th, v+r, z+r*K)), paint, .1)], RLINE, cast=False)

def door(sc, at, a0, a1, z0, z1):
    def paint(c):
        o = pick(c.face, CREAM); i = (c.face == 2) & (c.v > a0+.5) & (c.v < a1-.5) & (c.z < z1-1); o[i] = C('#C0303F')
        o[i & (c.z > z1-8) & (c.z < z1-3) & (c.v > a0+1) & (c.v < a1-1)] = C('#F2D48A'); o[i & (np.floor(c.z) == z0+8) & (c.v > a1-1.5) & (c.v < a1-.9)] = C('#FFE98A'); return o
    sc.add([box(at-.1, a0, z0, at+.35, a1, z1, paint)], LINE); shine(sc, one_of('#F2D48A'))

def prize_window(sc, at, a0, a1, z0, z1):
    """A closed, lit window with a row of plush prizes on its sill."""
    def paint(c):
        o = pick(c.face, CREAM); i = (c.face == 2) & (c.v > a0+.5) & (c.v < a1-.5) & (c.z > z0+1) & (c.z < z1-1); o[i] = C('#F0D898')
        n = max(int((a1-a0-1)/2), 1); w = (a1-a0-1)/n; q = c.v-a0-.5; j = np.floor(q/w).astype(int); x = q-j*w; y = np.floor(c.z-z0-1); cols = np.array(P('#E8707C', '#6C8CE0', '#78BC48', '#A070D8'))
        b = i & (x > .25) & (x < w-.25) & (y < 5); ears = i & (y == 5) & (((x > .25) & (x < .75)) | ((x > w-.8) & (x < w-.25))); m = b | ears; o[m] = cols[j % 4][m]
        return o
    sc.add([box(at-.1, a0, z0, at+.35, a1, z1, paint)], LINE); trim = one_of(*('#%02X%02X%02X' % tuple(int(x) for x in q) for q in CREAM)); shine(sc, lambda a: ~trim(a))

def plush(sc, u, v, z, s, body='#FF9AC0', dark='#D8608E', light_='#FFD0E0'):
    """A big toy cat, the first prize: a round belly, a round head and two ears."""
    K = iso.ZK; pal = (light_, body, dark); p = round_(pal, (.86, .1)); tum = round_(('#FFFFFF', '#FFF0F2', '#E8C8D4'), (.86, .1))
    ear = [rod((u+a*s*.62, v-a*s*.62, z+s*6.3), (u+a*s*.8, v-a*s*.8, z+s*7.9), s*.42, p, .12) for a in (1, -1)]
    paws = [ball(u+a, v+b, z+s*.8, s*.42, tum) for a, b in ((s*1.15, s*.2), (s*.2, s*1.15))]
    sc.add([ball(u, v, z+s*2.2, s, p), ball(u, v, z+s*4.9, s*.98, p, s*2.1)]+ear+paws, '#7A2450')
    e = 2 if s < 1.6 else 3; y = -int(s*4.6); dots(sc, u, v, z, [(-e, y), (-e, y-1), (e, y), (e, y-1)], '#4A1A3C'); dots(sc, u, v, z, [(0, y+1)], '#B03060')

def bucket(sc, u, v, z, kinds):
    """The fruit to throw."""
    sc.add([iso.frustum(u, v, z, .9, .9, 1.25, 1.25, 3.4, flat(*BLUE))], LINE)
    b = []
    for (a, e), k in zip(((-.6, -.6), (.6, -.6), (-.6, .6), (.6, .6)), kinds): b.append(ball(u+a, v+e, z+3.9, .72, round_(FRUIT[k], (.75, .1))))
    sc.add(b, WLINE, cast=False); sc.noshade[sc.id == sc.n] = True

def throw(sc, k, a, b, kind, r=.8):
    """A fruit in the air on its way from the cat to the wall, frames 1 to 3."""
    if k not in (1, 2, 3): return
    q = k/4.; p = [x+(y-x)*q for x, y in zip(a, b)]; p[2] += 9*q*(1-q)*2
    fruit(sc, *p, r, kind, leaf=False)

def pave(sc, n):
    e = 4*n-.4
    def paint(c):
        o = pick(c.face, P('#FBE3B4', '#D9B98A', '#B08C64')); t = (c.face == 0) & ((np.floor((c.u+e)/3.8)+np.floor((c.v+e)/3.8)) % 2 == 0); o[t] = C('#F6D092'); return o
    sc.add([box(-e, -e, 0, e, e, 2, paint)], WLINE)

# --- the three levels -------------------------------------------------------------------------------
def level_1(k):
    sc = setup(1, 66); u0, u1, v0, v1 = -3.3, 3.1, -3.3, 1.4
    walls(sc, u0, v0, u1, v1, 0, 26)
    board(sc, v1, u0+.6, u1-.6, 8, 23); targets(sc, v1+.3, (-1.6, 1.4), 12, 1.15, k, 1)
    bullseye(sc, u1, -1, 13, 1.6)
    counter(sc, u0-.1, v1+1.1, u1+.1, v1+2.3, 0, 6, 1.6)
    tent(sc, -.1, -.6, 27, 3.45, 15, 5, .3, 4, k//2)
    pennant(sc, -.1, -.6, 41, 9, k)
    return sc

def level_2(k):
    sc = setup(2, 108); pave(sc, 2); u0, u1, v0, v1, Z = -6.9, 4.9, -7, 1.2, 32
    walls(sc, u0, v0, u1, v1, 2, Z)
    board(sc, v1, u0+1.1, u1-1.1, 10, 29); targets(sc, v1+.3, (-4.4, -1, 2.4), 15, 1.4, k, 1)
    door(sc, u1, v0+1.2, v0+4.4, 2, 20); bullseye(sc, u1, v1-2.2, 17, 1.8)
    tent(sc, -1, -2.9, Z+1, 6.6, 27, 7, .5, 5, k//2)
    strawberry(sc, -1, -2.9, Z+26, 3.2, 17)
    counter(sc, u0+.2, 4., u1+.2, 5.5, 2, 6, 1.7); bucket(sc, -5.1, 4.7, 9.6, ('lemon', 'orange', 'lime', 'berry'))
    throw(sc, k, (.4, 6, 14), (-1, 2, 19), 'orange')
    plush(sc, 6.2, -4.6+5.2, 2, 1.35)
    return sc

def level_3(k):
    sc = setup(3, 166); pave(sc, 3); u0, u1, v0, v1, Z = -10.8, 6.8, -10.8, 3., 46
    walls(sc, u0, v0, u1, v1, 2, Z)
    board(sc, v1, u0+1.2, u1-1.2, 11, 42)
    targets(sc, v1+.3, (-7, -2, 3), 29, 1.6, k, seed=3); targets(sc, v1+.3, (-7.6, -3.9, -.2, 3.6), 16, 1.6, k, 1)
    door(sc, u1, v0+1, v0+4.6, 2, 22); prize_window(sc, u1, v0+5.6, v1-1.2, 9, 20); bullseye(sc, u1, (v0+v1)/2, 31, 2.6)
    tent(sc, -2, -3.9, Z+1, 9.4, 25, 9, 3.4, 6, k//2)
    sc.add([box(-5.4, -7.3, Z+23, 1.4, -.5, Z+31, lambda c: pick(c.face, BLUE))], LINE)
    tent(sc, -2, -3.9, Z+32, 4.3, 18, 5, .5, 4, k//2+1)
    strawberry(sc, -2, -3.9, Z+48, 4., 22)
    counter(sc, u0, 6.4, u1+.4, 8., 2, 7, 2); bucket(sc, -9.2, 7.2, 10.6, ('lemon', 'orange', 'lime', 'berry')); bucket(sc, 5.6, 7.2, 10.6, ('grape', 'lemon', 'berry', 'blue'))
    throw(sc, k, (-5, 9, 16), (-3.9, 4, 20), 'lemon')
    plush(sc, 9.4, -3.2, 2, 1.45, '#FFD84E', '#E0A024', '#FFF0A0'); plush(sc, 9.4, 2.6, 2, 1.7)
    return sc

def picture(n, k, night=False):
    sc = (level_1, level_2, level_3)[n-1](k); sc.shadows(); a, rgb = sc.a, sc.rgb.clip(0, 255)
    if night:
        a = np.zeros_like(sc.a)
        for i, m in sc.shine.items(): a |= m & (sc.id == i) & ~sc.line
        rgb = np.where((sc.dark & ~sc.noshade)[..., None], rgb/np.array([.80, .72, .80]), rgb).clip(0, 255)*a[..., None]
    return Image.fromarray(np.dstack([rgb, a*255.]).astype('uint8'), 'RGBA').copy()

PLUSH = ('.1...1.', '.11111.', '.14141.', '.11511.', '..111..', '.12221.', '.12221.', '.33.33.')
def props():
    """A small plush cat, as a cat holds it in its paws."""
    S = Image.new('RGBA', (24*4, 20)); px = lambda c: (*(int(q) for q in C(c)), 255)
    for i, (a, b) in enumerate((('#FF9AC0', '#D8608E'), ('#FFD84E', '#E0A024'), ('#8FB4FF', '#4A72E4'), ('#A8E070', '#5AA83A'))):
        p = {(x, y): {'1': a, '2': '#FFF6F0', '3': b, '4': '#4A1A3C', '5': '#B03060'}[q] for y, r in enumerate(PLUSH) for x, q in enumerate(r) if q != '.'}
        for x, y in {(x+d, y+e) for x, y in p for d, e in ((1, 0), (-1, 0), (0, 1), (0, -1))}-set(p): S.putpixel((24*i+15+x, 7+y), px('#5A2040'))
        for (x, y), c in p.items(): S.putpixel((24*i+15+x, 7+y), px(c))
    return S

if __name__ == '__main__':
    out = sys.argv[1] if len(sys.argv) > 1 else MERGE; os.makedirs(os.path.join(out, 'night'), exist_ok=True); props().save(os.path.join(out, 'booth_props.png'))
    for n in (1, 2, 3):
        for night in (False, True):
            fr = [picture(n, k, night) for k in range(FRAMES)]; w, h = fr[0].size; sheet = Image.new('RGBA', (w*FRAMES, h))
            for k, f in enumerate(fr):
                assert not np.asarray(f)[0, :, 3].any(), f'level {n} sticks out at the top'
                sheet.paste(f, (w*k, 0))
            sheet.save(os.path.join(out, 'night' if night else '', f'booth_{n}.png'), optimize=True)
