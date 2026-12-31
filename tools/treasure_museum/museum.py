"""Draws the Treasure Museum, a merge line of three levels: python3 tools/treasure_museum/museum.py [folder]
  museum_1.png  32x64 a frame, one tile;  museum_2.png  64x104, 2x2 tiles;  museum_3.png  96x152, 3x3 tiles.
Each is a row of FRAMES frames, one loop: a cat digs in the box of sand squares (the field of Treasure Dig), then a
treasure comes up and sparkles. The cats are in the picture. The renderer is the Desert Cat Empire's (one tile is 8 x 8 units)."""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, '..', 'desert_empire'), os.path.join(HERE, '..', 'juice_bar')]
sys.dont_write_bytecode = True
import numpy as np
from PIL import Image
import iso
from iso import C, P, box, rod, lathe, gable, Field, flat, round_, pick, light, noise
from bar import setup
MERGE = os.path.join(HERE, '..', '..', 'assets', 'merge', '')
FRAMES = 12; TIMES = [150]*8+[130, 170, 420, 320]
LINE = '#4A2A3A'; GLINE = '#6E3A0C'; WLINE = '#4A2516'; SLINE = '#8A5A2C'
STONE = P('#FFFFFF', '#FFF3E0', '#D6C3C4'); GOLD = P('#FFF3A6', '#FFD23E', '#D98E22'); LAPIS = P('#6FA4FF', '#3C6EE0', '#2748A8')
TEAL = P('#8FF0DC', '#3CCFBE', '#177F86'); SAND = P('#FBE6B0', '#E2B468', '#B9823F'); WOOD = P('#E8B070', '#C98A4B', '#9C6338'); TERRA = '#FFCB98', '#F49A5C', '#DA6A34', '#A8401E'
RED = P('#FF7C8A', '#E8384E', '#A8142E')

def side(c, u0, v0): return np.where(c.face == 1, c.u-u0, c.v-v0)

def ground(sc, n):
    """Pale sand with a stone edge."""
    e = 4*n-.4
    def paint(c):
        o = pick(c.face, P('#FBE7B4', '#E9D3B4', '#BFA091')); t = c.face == 0; r = noise(c.u*2, c.v*2, 5); o[t & (r > .94)] = C('#EFCF88'); o[t & (r < .04)] = C('#FFF6D8')
        o[t & (np.maximum(np.abs(c.u), np.abs(c.v)) > e-.7)] = C('#FFF9EC'); return o
    sc.add([box(-e, -e, 0, e, e, 2, paint)], LINE)

def walls(sc, u0, v0, u1, v1, z0, z1):
    """Closed walls of white blocks on a lapis foot."""
    def paint(c):
        o = pick(c.face, STONE); f = c.face > 0; a = side(c, u0, v0); r = np.floor((c.z-z0)/5); o[f & (np.floor(c.z-z0) % 5 == 4)] *= np.array([.93, .89, .88]); o[f & (np.floor(a*2+r*4) % 8 == 0)] *= np.array([.95, .91, .90])
        m = f & (c.z < z0+2); o[m] = pick(c.face, LAPIS)[m]; return o
    sc.add([box(u0, v0, z0, u1, v1, z1, paint)], LINE)

def cornice(sc, u0, v0, u1, v1, z, h=4):
    """A white edge with a band of lapis and gold."""
    def paint(c):
        o = pick(c.face, STONE); a = side(c, u0, v0); m = (c.face > 0) & (c.z > z+1) & (c.z < z+h-1); k = np.floor(a) % 2 == 0; o[m] = np.where(k[:, None], pick(c.face, LAPIS), pick(c.face, GOLD))[m]; return o
    sc.add([box(u0, v0, z, u1, v1, z+h, paint)], LINE)

def column(sc, u, v, z, h, r):
    """Fluted white stone; its head is a gold and lapis flower."""
    def rad(q): return np.where(q < 1.5, r+.25, np.where(q > h-5, r+(q-h+5)*.10*r, r*.86))
    base = round_([STONE[0], STONE[1], C('#EAD8D2'), STONE[2]], (.6, .25, -.15))
    def paint(c):
        o = base(c); k = c.z-z; i = np.where(light(c.n) > .5, 0, np.where(light(c.n) > .1, 1, 2)); m = k > h-5; o[m] = pick(i, LAPIS)[m]; m = (k > h-6) & (k < h-4); o[m] = pick(i, GOLD)[m]; m = k > h-1; o[m] = pick(i, GOLD)[m]; return o
    sc.add([lathe(u, v, z, h, rad, paint)], LINE)

def pediment(sc, u0, v0, u1, v1, z, rise):
    """The gable over the door: white front with a gold sun disc between two wings, a lapis roof."""
    m = (u0+u1)/2
    def paint(c):
        s = c.face; a = np.abs(c.u-m); top = z+rise*(1-a/((u1-u0)/2)); o = pick(np.where(c.u > m, 2, 1), LAPIS); o[np.floor(c.v*2) % 4 == 0] = pick(np.where(c.u > m, 2, 1), P('#6FA4FF', '#5E8EF0', '#345AC0'))[np.floor(c.v*2) % 4 == 0]
        f = c.v > v1-.1; o[f] = STONE[1]; o[f & (c.z > top-2.6)] = GOLD[1]; o[f & (c.z < z+1.2)] = GOLD[1]
        k = c.z-z-rise*.36; d = np.hypot(a, k/iso.ZK); w = f & (a > .8) & (a < rise*.40) & (np.abs(k-a*.35) < 1.3) & (c.z < top-3); o[w] = np.where((np.floor(a*2) % 2 == 0)[:, None], LAPIS[1], TEAL[1])[w]
        o[f & (d < max(rise*.085, .8))] = RED[1]; return o
    sc.add([gable(u0, v0, z, u1, v1, rise, False, paint)], LINE)

def mask(sc, u, v, z, R, h, th):
    """The sign of the line: the Golden Cat Mask of Treasure Dig, as slanted as the front wall. R is half its width."""
    n = int(round(R*2)); big = R > 3.2
    def shape(x, y): return np.where(y < .10, .84+1.4*y, np.where(y < .70, 1.02-.30*np.clip((y-.10)/.6, 0, 1)**1.3, .72*np.sqrt(np.clip(1-((y-.70)/.18)**2, 0, 1))))
    def ear(x, y): q = np.clip((y-.70)/.30, 0, 1); return (y >= .70) & (x > .16+.44*q) & (x < .76-.06*q)
    def f(a, b, c):
        x = np.abs(a-u)/R; y = (c-z)/h; i = ((x < shape(x, y)) & (y >= 0)) | (ear(x, y) & (y <= 1)); return np.where(i & (b <= v) & (b >= v-np.where(y > .70, np.where(ear(x, y), min(th*.45, 1.2), th*np.sqrt(np.clip(1-((y-.70)/.19)**2, 0, 1))), th)), -1., 1.)
    def paint(c):
        X = np.floor((c.u-u)*2)+.5; x = np.abs(X); Y = c.z-z; r = x/n; y = Y/h; fr = c.v > v-.15; sh = np.where(X > n*.35, 2, 1)     # x and Y in pixels
        st = np.floor((Y+x*.25)/(2 if big else 1.6)) % 2 == 0; o = np.where(st[:, None], pick(sh, GOLD), pick(sh, LAPIS)); s = ~fr; o[s] = np.where(st[:, None], GOLD[2], LAPIS[2])[s]; t = s & (y > .72); o[t] = np.where(c.u[t] > u+R*.3, 0, 1)[:, None]*LAPIS[1]+np.where(c.u[t] > u+R*.3, 1, 0)[:, None]*LAPIS[2]; o[t & ear(r, y)] = GOLD[2]
        e = fr & (y > .80); o[e] = LAPIS[1]; e = fr & (y > .79) & (ear(r, y) | (r > shape(r, y)-.02)); o[e] = pick(sh, GOLD)[e]; o[e & (r > .34+.5*(y-.8)) & (r < .60) & (y < .92)] = RED[0] if big else GOLD[0]
        cy = .47*h; F = fr & ((r/.66)**2+((Y-cy)/(h*.29))**2 < 1); o[F] = GOLD[1]; o[F & (X < -n*.16) & (Y > cy)] = GOLD[0]; o[F & ((X > n*.36) | (Y < cy-h*.19))] = GOLD[2]
        b = fr & (y > .70) & (y < .80) & (r < .66); o[b] = LAPIS[1]; b = fr & (y > .655) & (y < .70) & (r < .70); o[b] = C('#8A4E10')
        o[fr & (x < max(n*.13, 1)) & (y > .69) & (y < .83)] = RED[1]
        ew = 2.6 if n > 11 else 1.6 if big else .7; ex = round(n*.33)+.5; dy = np.abs(Y-cy-h*.02); eh = max(h*.10, 1.2); E_ = fr & (np.abs(x-ex) < ew) & (dy < eh) & ~((np.abs(x-ex) > ew-1) & (dy > eh-1) & big); o[E_] = C('#2A1A3A')
        if big:
            o[fr & (np.abs(x-ex) < (1.6 if n > 11 else 1.1)) & (dy < eh-1)] = TEAL[1]; o[fr & (np.abs(x-ex) < .55) & (dy < eh-1)] = C('#14323C'); o[fr & (n > 11) & (np.abs(X-(np.where(X > 0, ex, -ex)-1)) < .3) & (np.abs(Y-cy-h*.02-eh+1.6) < .7)] = C('#FFFFFF')
            o[fr & (x < 1.1) & (np.abs(Y-cy+h*.125) < .9)] = C('#E0506A'); o[fr & (x > .9) & (x < 2.1) & (np.abs(Y-cy+h*.19) < .6)] = C('#8A4E10')
        else: o[fr & (x < .9) & (np.abs(Y-cy+h*.12) < .8)] = C('#E0506A')
        k = fr & (y < .17) & (y > .03) & (r < .60); o[k] = np.where((np.floor(x/2) % 2 == 0)[:, None], TEAL[1], GOLD[1])[k]; return o
    sc.add([Field(f, ((u-R*1.05, v-th, z), (u+R*1.05, v+.02, z+h)), paint, .1)], GLINE)

def door(sc, at, a0, a1, z0, z1):
    """A closed door of teal boards in a gold frame."""
    def paint(c):
        a = c.u-a0; w = a1-a0; f = c.face == 1; o = pick(c.face, GOLD); i = f & (a > .5) & (a < w-.5) & (c.z < z1-1.2); o[i] = TEAL[2]; o[i & (np.floor(a*2) % 3 == 0)] = C('#0F5F6A')
        o[i & (np.abs(a-w/2) < .27)] = C('#0B3F4C'); o[i & (np.abs(np.abs(a-w/2)-.75) < .3) & (np.abs(c.z-z0-(z1-z0)*.42) < 1.1)] = GOLD[1]; o[i & (c.z > z1-4)] = C('#FFE9A0'); return o
    sc.add([box(a0, at-.1, z0, a1, at+.35, z1, paint)], LINE)

def window(sc, face, at, a0, a1, z0, z1):
    def paint(c):
        a = (c.u if face == 1 else c.v)-a0; w = a1-a0; f = c.face == face; s = 1. if face == 1 else .86; o = pick(c.face, GOLD); i = f & (a > .5) & (a < w-.5) & (c.z > z0+1) & (c.z < z1-1)
        o[i] = C('#FFE9A0')*s; o[i & (c.z > z1-3.5)] = C('#FFCF6A')*s; o[i & (np.abs(a-w/2) < .27)] = C('#C98A3A')*s; return o
    sc.add([box(a0, at-.1, z0, a1, at+.35, z1, paint) if face == 1 else box(at-.1, a0, z0, at+.35, a1, z1, paint)], LINE)

def banner(sc, face, at, a, z0, z1, w=2.):
    """A long red cloth with a gold hem and a paw print."""
    def paint(c):
        x = (c.u if face == 1 else c.v)-a; j = 1 if face == 1 else 2; o = np.tile(RED[j], (len(x), 1)); d = c.z-z0; o[(d < 2.4) | (c.z > z1-1.4)] = GOLD[j]
        X = np.floor(x*2)+.5; m = (z0+z1)/2; Z = np.floor(c.z-m)+.5; cream = C('#FFF1D0')*(1 if j == 1 else .85); o[(np.abs(X) < 1.2) & (Z > -2) & (Z < 0)] = cream; o[(np.abs(np.abs(X)-1.5) < .3) & (Z > .9) & (Z < 2.2)] = cream; return o
    sc.add([box(a-w/2, at, z0, a+w/2, at+.3, z1, paint) if face == 1 else box(at, a-w/2, z0, at+.3, a+w/2, z1, paint)], LINE)

def pedestal(sc, u, v, z, h, r=1.3):
    sc.add([box(u-r, v-r, z, u+r, v+r, z+1.5, flat(*STONE)), box(u-r*.75, v-r*.75, z+1.5, u+r*.75, v+r*.75, z+h-1.5, flat(*STONE)), box(u-r, v-r, z+h-1.5, u+r, v+r, z+h, flat(*GOLD))], LINE)
def vase(sc, u, v, z, s):
    h = 11*s
    def rad(q): q = q/h; return s*np.where(q < .72, .75+.95*np.sin(np.clip(q/.72, 0, 1)*np.pi*.8+.3), np.where(q < .9, .8, 1.1))
    b = round_(TERRA, (.75, .3, -.1))
    def paint(c): o = b(c); k = (c.z-z)/h; i = np.where(light(c.n) > .4, 1, 2); m = (k > .30) & (k < .48); o[m] = pick(i, TEAL)[m]; m = k > .88; o[m] = pick(i, GOLD)[m]; return o
    sc.add([lathe(u, v, z, h, rad, paint)], '#5E2412')

def field(sc, u0, v0, nu, nv, z, s, dug):
    """The field of Treasure Dig: a wooden frame with squares of loose sand; the dug ones show the ground."""
    u1, v1 = u0+nu*s, v0+nv*s; e = .55; w = flat(*WOOD)
    sc.add([box(u0-e, v0-e, z, u1+e, v0, z+2.2, w), box(u0-e, v0, z, u0, v1, z+2.2, w), box(u0, v0, z, u1, v1, z+.6, lambda c: np.where(((np.floor((c.u-u0)/s)+np.floor((c.v-v0)/s)) % 2 == 0)[:, None], C('#A06C3E'), C('#8C5A32')))], WLINE)
    def paint(c):
        o = pick(c.face, SAND); t = c.face == 0; a, b = (c.u-u0) % s, (c.v-v0) % s; o[t & (a > .5) & (a < 1.5) & (b > .5) & (b < 1)] = C('#FFFFFF'); o[t & ((a > s-.5) | (b > s-.5))] = C('#D9A75C'); return o
    sc.add([box(u0+i*s, v0+j*s, z+.6, u0+i*s+s, v0+j*s+s, z+4, paint) for i in range(nu) for j in range(nv) if (i, j) not in dug], SLINE)
    sc.add([box(u0-e, v1, z, u1+e, v1+e, z+2.2, w), box(u1, v0-e, z, u1+e, v1, z+2.2, w)], WLINE)

def flag(sc, u, v, z, k):
    sc.add([rod((u, v, z), (u, v, z+11), .22, flat(*WOOD))], WLINE); wave = (0, .5, 0, -.5)[k//2 % 4]
    def paint(c): x = np.floor((c.u-u)*2); o = np.tile(RED[1], (len(x), 1)); o[x > 3.5+wave] = RED[2]; o[(np.abs(x-2.5) < .8) & (np.abs(c.z-z-8.6) < .9)] = C('#FFF1D0'); return o
    sc.add([box(u+.2, v-.1, z+6.4, u+3.2, v+.15, z+11, paint)], '#6A1024'); sc.noshade[sc.id == sc.n] = True

def stand(sc, im, u, v, z, foot, mid, more=1.):
    """A small picture that stands on the point (u, v, z)."""
    x0, y0 = iso.scr(u, v, z); x0, y0 = int(round(x0-mid)), int(round(y0))-foot; h = im.height
    sc.flat(im, x0, y0, (u+v+more-(np.arange(h)[:, None]+y0+.5-iso.CY))/2)
def solid(im): im = im.copy(); im.putalpha(im.getchannel('A').point(lambda a: 255*(a > 249))); return im

def digger(sc, u, v, z, row, k, left=False):
    """The game's worker cat with its shovel, in the pale explorer's hat of Treasure Dig instead of the yellow helmet."""
    col = (4, 4, 5, 5, 4, 4, 5, 5, 4, 4, 4, 4)[k]; im = solid(Image.open(MERGE+'cat_workers.png').convert('RGBA').crop((24*col, 20*row, 24*col+24, 20*row+20))); px = im.load(); hat = []
    for y in range(10):
        for x in range(24):
            r, g, b, a = px[x, y]
            if a and r > 215 and 120 < g < 245 and b < 150 and y < 6 and row != 0: hat.append((x, y))
            elif a and row == 0 and y < 6 and r > 245 and g > 175 and b < 150: hat.append((x, y))
    if hat:
        top, low = min(y for _, y in hat), max(y for _, y in hat); a, b = min(x for x, _ in hat), max(x for x, _ in hat); q = lambda h: tuple(int(i) for i in C(h))+(255,)
        for x, y in hat: px[x, y] = q('#FFF6DC' if y == top else '#1FA39C' if y == low-1 and low-top > 1 else '#EAD8A8' if y < low else '#F6E6BC')
    if left: im = im.transpose(Image.FLIP_LEFT_RIGHT)
    stand(sc, im, u, v, z, 17, 16 if left else 8)

def guest(sc, u, v, z, kind, row, left=False):
    """A sitting visitor in the headwear of the Desert Cat Empire; the first sheet in the file is cats.png."""
    im = solid(Image.open(MERGE+'cat_headwear.png').convert('RGBA').crop((24*10, 26*(kind*30+row), 24*11, 26*(kind*30+row)+26)))
    if left: im = im.transpose(Image.FLIP_LEFT_RIGHT)
    stand(sc, im, u, v, z, 24, 12)

def find(sc, u, v, z, what, k):
    """What comes up out of the sand: it rises in frames 8 to 10 and sparkles; before that only its tip shows."""
    im = Image.open(os.path.join(MERGE, '..', 'desert', 'dig_treasures.png')).convert('RGBA').crop((48*what, 48, 48*what+48, 96)); im = im.crop(im.getbbox()); h = im.height
    up = {8: .55, 9: .85}.get(k, 1.) if k >= 8 else .28; n = max(int(round(h*up)), 2); p = im.crop((0, 0, im.width, n))
    hop = 2 if k == 10 else 0; stand(sc, solid(p), u, v, z+hop, n-1, im.width/2, 1.6)
    if k >= 9:
        x, y = iso.scr(u, v, z+hop+h); x, y = int(x), int(y)
        for (dx, dy), t in (((-im.width//2-2, 2), 9), ((im.width//2+1, -1), 10), ((-im.width//2-1, h//2+2), 11), ((im.width//2+2, h//2), 9)):
            arm = 1 if k == t else 0
            if k in (t, t+1):
                for a, b in [(0, 0)]+[(1, 0), (-1, 0), (0, 1), (0, -1)]*arm:
                    X, Y = x+dx+a, y+dy+b
                    if 0 < X < iso.W-1 and 0 < Y < iso.H: sc.rgb[Y, X] = C('#FFFFFF' if (a, b) == (0, 0) else '#FFF3A6'); sc.a[Y, X] = True; sc.noshade[Y, X] = True; sc.t[Y, X] = 99

# --- the three levels -------------------------------------------------------------------------------
def level_1(k):
    sc = setup(1, 64)
    walls(sc, -3.1, -3.6, 3.1, -.6, 0, 17); door(sc, -.6, -1.5, 1.5, 0, 13)
    cornice(sc, -3.5, -3.9, 3.5, -.2, 17)
    mask(sc, 0, -1.3, 21, 2.75, 15, 1.7)
    field(sc, -3, .5, 2, 1, 0, 3, {(1, 0)})
    digger(sc, -1.6, 1.9, 4, 2, k)
    find(sc, 1.7, 2.1, 1, 3, k)
    return sc

def level_2(k):
    sc = setup(2, 104); ground(sc, 2); u0, u1, v0, v1 = -6.6, 4.4, -6.8, -1.; m = (u0+u1)/2
    sc.add([box(u0-.5, v0-.4, 2, u1+.5, v1+2.2, 4, flat(*STONE))], LINE)
    walls(sc, u0, v0, u1, v1, 4, 26); door(sc, v1, m-1.9, m+1.9, 4, 21); window(sc, 2, u1, v0+1.6, v1-1.4, 11, 21)
    for u in (u0+.9, m-2.9, m+2.9, u1-.9): column(sc, u, v1+1.1, 4, 22, .85)
    cornice(sc, u0-.5, v0-.4, u1+.5, v1+2.2, 26); pediment(sc, u0-.5, v0-.4, u1+.5, v1+2.2, 30, 11)
    sc.add([box(m-2.6, -5.4, 34, m+2.6, -2.2, 42, flat(*STONE))], LINE)
    mask(sc, m, -2.6, 42, 4.5, 25, 2.4)
    field(sc, -7, 2, 4, 2, 2, 2.5, {(0, 1), (1, 1), (1, 0)})
    flag(sc, 2.3, 3.6, 6, k)
    digger(sc, -5.6, 5.8, 2.8, 3, k)
    find(sc, -1.9, 6., 2.6, 4, k)
    pedestal(sc, 6.2, -4.6, 2, 7, 1.1); vase(sc, 6.2, -4.6, 9, .8)
    return sc

def level_3(k):
    sc = setup(3, 152); ground(sc, 3); u0, u1, v0, v1 = -10.4, 5.4, -10.6, -1.8; m = (u0+u1)/2
    sc.add([box(u0-.7, v0-.5, 2, u1+.7, v1+3.4, 3.6, flat(*STONE))], LINE); sc.add([box(u0-.4, v0-.3, 3.6, u1+.4, v1+2.6, 5.2, flat(*STONE))], LINE)
    walls(sc, u0, v0, u1, v1, 5, 35); door(sc, v1, m-2.1, m+2.1, 5, 27)
    window(sc, 2, u1, v0+1.2, v0+3.8, 14, 27); window(sc, 2, u1, v1-3.8, v1-1.2, 14, 27); banner(sc, 2, u1, (v0+v1)/2, 10, 31, 1.8)
    for u in (u0+.9, m-2.9, m+2.9, u1-.9): column(sc, u, v1+1.5, 5.2, 29.8, 1.)
    cornice(sc, u0-.6, v0-.5, u1+.6, v1+2.8, 35, 5); pediment(sc, u0-.6, v1-1.6, u1+.6, v1+2.8, 40, 13)
    a0, a1, b0, b1 = m-5.6, m+5.6, v0+.8, v1-2.; walls(sc, a0, b0, a1, b1, 40, 55); window(sc, 2, a1, b0+1.4, b1-1.4, 44, 52); cornice(sc, a0-.5, b0-.5, a1+.5, b1+.5, 55)
    mask(sc, m, b1-.5, 59, 6.6, 36, 3.4)
    field(sc, -10.5, 2.5, 4, 3, 2, 3, {(0, 2), (1, 2), (2, 2), (1, 1)})
    flag(sc, -9.6, 4.8, 6, k); flag(sc, .3, 7., 6, k+4)
    digger(sc, -8.6, 9.6, 2.8, 4, k)
    find(sc, -3.9, 9.4, 2.6, 1, k)
    pedestal(sc, 9.3, -7.6, 2, 8, 1.4); vase(sc, 9.3, -7.6, 10, 1.05)
    pedestal(sc, 9.3, -1.6, 2, 8, 1.4); sc.add([iso.ball(9.3, -1.6, 13, 1.15, round_(['#B8FFF2', *TEAL], (.8, .4, 0)))], '#0F4F58')
    guest(sc, 8.4, 7.4, 2, 3, 2)
    return sc

def picture(n, k):
    sc = (level_1, level_2, level_3)[n-1](k); sc.shadows()
    return Image.fromarray(np.dstack([sc.rgb.clip(0, 255), sc.a*255.]).astype('uint8'), 'RGBA').copy()

def sheet(n):
    fr = [picture(n, k) for k in range(FRAMES)]; w, h = fr[0].size; s = Image.new('RGBA', (w*FRAMES, h))
    for k, f in enumerate(fr):
        a = np.asarray(f)[:, :, 3]; assert not a[0].any(), f'level {n} sticks out at the top'
        s.paste(f, (w*k, 0))
    return s

if __name__ == '__main__':
    out = sys.argv[1] if len(sys.argv) > 1 else MERGE; os.makedirs(out, exist_ok=True)
    for n in (1, 2, 3): sheet(n).save(os.path.join(out, f'museum_{n}.png'), optimize=True)
