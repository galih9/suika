"""Draws the Tile Workshop, a merge line of three levels: python3 tools/tile_workshop/workshop.py [folder]
  tiles_1.png  32 wide a frame, one tile;  tiles_2.png  64, 2x2 tiles;  tiles_3.png  96, 3x3 tiles.
Each is a row of FRAMES frames, one loop: a cat paints a picture on a blank tile, and it sparkles when it is done.
The sign on the roof is a pyramid of picture tiles that gets one more row with every level, like in Pyramid Tiles.
The cats are in the picture. The renderer is the Desert Cat Empire's (one tile is 8 x 8 units)."""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, '..', 'desert_empire'), os.path.join(HERE, '..', 'juice_bar')]
sys.dont_write_bytecode = True
import numpy as np
from PIL import Image
import iso
from iso import C, P, box, rod, lathe, ball, flat, round_, pick, light, noise
from bar import setup
MERGE = os.path.join(HERE, '..', '..', 'assets', 'merge', '')
FRAMES = 12
LINE = '#6B3A1E'; BLINE = '#173A5E'; TLINE = '#4A2A1A'
STONE = P('#FFE9B8', '#F6CF8C', '#CF9A5C'); JOINT = P('#EBC98C', '#E2B26C', '#B98448'); BLUE = P('#5AA0F0', '#2F74D0', '#1F4F9C'); TEAL = P('#7DEBDC', '#2FC0B4', '#1B8C90')
CREAM = P('#FFFDF0', '#FFF6DC', '#E0CDB4'); WOOD = P('#E8B070', '#C98A4B', '#9C6338'); BACK = P('#E8B070', '#C98A4B', '#A8693A'); CLAY = P('#F2A070', '#D9774A', '#B25636', '#8A3E2C')
INK = {'g': '#FFC23A', 'd': '#D98A1E', 'b': '#2F6FE0', 'n': '#1B3C96', 't': '#17A89C', 'k': '#2A1A3A', 'p': '#FF9AC8', 'q': '#E8559A', 'e': '#3FA84A', 'o': '#FF8A2A', 'w': '#FFFFFF',
       'v': '#8A4AE0', 'l': '#C79BFF', 'm': '#5E2BB0', 'r': '#F0503A', 'y': '#FFD84A', 'h': '#FFA070'}
ART = {
 'cat': ['d........d', 'dg......gd', 'dggbggbggd', 'gggbggbggg', 'ggkggggkgg', 'ggkggggkgg', 'gggggggggg', 'dgggqqgggd', '.dggggggd.'],
 'scarab': ['....yy....', 'n..yyyy..n', '.nbbbbbbn.', '..blnnbb..', 'nnblnnbbnn', '..blnnbb..', '.nbbnnbbn.', 'n.bbnnbb.n', '...bbbb...'],
 'lotus': ['....pp....', '.p..pp..p.', '.pp.pp.pp.', 'pqppppppqp', 'pqqpqqpqqp', '.pqqqqqqp.', '..pqqqqp..', '...eeee...', '..eeeeee..'],
 'fish': ['..........', '...ooo...o', '..owoowooo', '.oowoowoo.', 'okowoowoo.', '.oowoowoo.', '..owoowooo', '...ooo...o', '..........'],
 'gem': ['..........', '..vvvvvv..', '.vllvvvmv.', 'vlllvvmmmv', 'vvvvvvvvvv', '.vllvvmmv.', '..vlvvmv..', '...vvvv...', '....vv....'],
 'sun': ['....yy....', '.y.yyyy.y.', '..rrrrrr..', '.yrhhrrry.', 'yyrhrrrryy', '.yrrrrrry.', '..rrrrrr..', '.y.yyyy.y.', '....yy....']}

def art(name):
    """A small picture as an array of colours, -1 where there is nothing."""
    return np.array([[C(INK[q]) if q != '.' else np.full(3, -1.) for q in row] for row in ART[name]])
def game_art(col):
    """The picture of one of the real tiles of Pyramid Tiles."""
    a = np.asarray(Image.open(os.path.join(MERGE, '..', 'desert', 'pyramid_tiles.png')).convert('RGBA')).astype(float)[2:23, 25*col+2:25*col+23]
    o = a[..., :3].copy(); o[(a[..., :3].min(-1) > 200) & (a[..., 0] > 240)] = -1; return o

def tile(sc, u, v, z, w, h, pic, th=1.8, shown=None, rim=None):
    """A standing picture tile whose face looks the way the front wall looks. w is in pixels, u its left edge.
    shown: the share of the picture that is painted; the rest is only a thin pencil outline."""
    ph, pw = pic.shape[:2]; ox, oy = (w-pw)//2, (h-ph)//2
    def paint(c):
        o = pick(c.face, BACK); f = c.face == 1; o[(c.face == 2) & (np.floor((c.v-v)/th*3) == 2)] = CREAM[2]
        x = np.clip(np.floor((c.u-u)*2+1e-6), 0, w-1).astype(int); y = np.clip(np.floor(h-(c.z-z)), 0, h-1).astype(int)
        o[f] = C('#FFF6DC'); o[f & (x == w-1)] = C('#E8CFA4'); o[f & (y >= h-2)] = C('#C98A4B'); o[c.face == 0] = C('#FFFFFF')
        if rim: o[f & ((x < 1) | (x == w-1) | (y < 1) | (y == h-3))] = C(rim)
        i, j = x-ox, y-oy; m = f & (i >= 0) & (i < pw) & (j >= 0) & (j < ph); q = pic[np.clip(j, 0, ph-1), np.clip(i, 0, pw-1)]; m &= q[:, 0] >= 0
        done = np.ones(len(x), bool) if shown is None else j+.35*i < shown*(ph+.35*pw)
        o[m & done] = q[m & done]; s = m & ~done
        full = np.pad(pic[..., 0] >= 0, 1); edge = full & ~(np.roll(full, 1, 0) & np.roll(full, -1, 0) & np.roll(full, 1, 1) & np.roll(full, -1, 1))
        o[s & edge[np.clip(j, 0, ph-1)+1, np.clip(i, 0, pw-1)+1]] = C('#D9BF98'); return o
    sc.add([box(u, v, z, u+w/2, v+th, z+h, paint)], TLINE); sc.noshade[sc.id == sc.n] = True

def sign(sc, mid, v, z, rows, w=12, h=14):
    """The pyramid of tiles on the roof, from the bottom row up."""
    for j, row in enumerate(rows):
        for i, name in enumerate(row): tile(sc, mid+(i-len(row)/2)*w/2, v, z+j*h, w, h, art(name), 2.2, rim='#2FC0B4' if name == 'cat' else None)

def pave(sc, n):
    """A floor of tiles, blue and white along the edge."""
    e = 4*n-.4
    def paint(c):
        o = pick(c.face, P('#FBE6B4', '#D9B27A', '#B08850')); t = c.face == 0; a, b = np.floor((c.u+e)/1.9), np.floor((c.v+e)/1.9); m = np.floor(2*e/1.9)
        o[t & ((a+b) % 2 == 0)] = C('#F5D99C'); r = t & ((a < 1) | (b < 1) | (a >= m-1) | (b >= m-1)); o[r] = np.where(((a+b) % 2 == 0)[:, None], C('#4CC9BE'), C('#FFF6DC'))[r]; return o
    sc.add([box(-e, -e, 0, e, e, 2, paint)], LINE)

def band(c, a, z0, n=0):
    """A row of little diamonds, 5 pixels high."""
    x = np.floor(a*2).astype(int) % 6; y = np.floor(c.z-z0).astype(int); d = np.abs(x-2)+np.abs(y-2); s = np.where(c.face == 2, .82, 1.)[:, None]
    o = np.tile(C('#2F74D0'), (len(x), 1)); o[d <= 2] = C('#FFF6DC'); o[d <= 1] = C('#2FC0B4' if n % 2 == 0 else '#FF7A5A'); return o*s

def walls(sc, u0, v0, u1, v1, z0, z1, dado=True):
    """Closed walls of sandstone blocks with a band of painted tiles at the top and blue tiles along the foot."""
    def paint(c):
        o = pick(c.face, STONE); a = np.where(c.face == 1, c.u-u0, c.v-v0); f = c.face > 0; k = np.floor((c.z-z0)/5); y = np.floor(c.z-z0) % 5; x = np.floor(a*2+5*(k % 2)) % 11
        o[f & ((y == 0) | (x == 0))] = pick(c.face, JOINT)[f & ((y == 0) | (x == 0))]; b = f & (noise(np.floor((a*2+5*(k % 2))/11), k, 4+int(z0)) > .8) & (y > 0) & (x > 0); o[b] *= .95
        m = f & (c.z >= z1-5); o[m] = band(c, a, z1-5)[m]
        if dado:
            m = f & (c.z < z0+4); chk = (np.floor(a)+np.floor((c.z-z0)/2)) % 2 == 0; o[m] = np.where(chk[:, None], pick(c.face, TEAL), pick(c.face, CREAM))[m]
        return o
    sc.add([box(u0, v0, z0, u1, v1, z1, paint)], LINE)

def cornice(sc, u0, v0, u1, v1, z, corners=True):
    """A flat, closed roof inside a low wall with stepped corners."""
    e = .6; sc.add([box(u0-e, v0-e, z, u1+e, v1+e, z+3, flat(*STONE))], LINE)
    def top(c): o = pick(c.face, P('#E9C084', '#E9C084', '#E9C084')); o[(np.floor(c.u*1.0)+np.floor(c.v*1.0)) % 4 == 0] *= .96; return o
    sc.add([box(u0+.4, v0+.4, z+3, u1-.4, v1-.4, z+3.3, top)], LINE, outline=False, cast=False)
    if corners:
        for a, b in ((u0-e, v0-e), (u1+e-1.8, v0-e), (u0-e, v1+e-1.8), (u1+e-1.8, v1+e-1.8)): sc.add([box(a, b, z+3, a+1.8, b+1.8, z+6, flat(*STONE))], LINE)

def opening(sc, face, at, a0, a1, z0, z1, door=False, seed=0):
    """A closed blue door with an arch, or a lit window with finished tiles on its sill."""
    w = a1-a0; h = z1-z0
    def paint(c):
        a = (c.u if face == 1 else c.v)-a0; Z = c.z-z0; f = c.face == face; s = 1. if face == 1 else .84; o = pick(c.face, CREAM); i = f & (a > .5) & (a < w-.5) & (Z < h-1); x = np.floor(a*2); y = np.floor(Z)
        if door:
            arch = Z < h-1-2.2*np.abs((a-w/2)/(w/2))**2.5; i &= arch; o[i] = C('#2F74D0')*s; o[i & (x % 3 == 0)] = C('#2560B4')*s; o[i & (np.abs(a-w/2) < .25)] = C('#1F4F9C')*s
            o[i & (y == np.floor(h*.42)) & (np.abs(a-w/2) > .25) & (np.abs(a-w/2) < .8)] = C('#FFD84A')
        else:
            i &= Z > 1; o[i] = C('#FFE9A0')*s; o[i & (y >= h-4)] = C('#FFC95C')*s; j = np.floor((x-1)/4).astype(int); r = (x-1) % 4; cols = np.array([C(q) for q in ('#F0503A', '#2FC0B4', '#8A4AE0', '#FF8A2A', '#2F6FE0')])
            b = i & (r > 0) & (y < 5) & (y > 0); o[b] = C('#FFFFFF')*s; b &= (r == 2) | (y == 2); o[b] = (cols[(j+seed) % 5]*s)[b]
        return o
    sc.add([box(a0, at-.1, z0, a1, at+.35, z1, paint) if face == 1 else box(at-.1, a0, z0, at+.35, a1, z1, paint)], BLINE)

def mosaic(sc, at, a0, a1, z0, z1):
    """A diamond of small tiles on the side wall."""
    w = int(round((a1-a0)*2)); h = int(z1-z0)
    def paint(c):
        x = np.floor((c.v-a0)*2); y = np.floor(c.z-z0); f = c.face == 2; o = pick(c.face, BLUE); p, q = np.abs(x-(w-1)/2), np.abs(y-(h-1)/2)
        i = f & (x > 0) & (x < w-1) & (y > 0) & (y < h-1); o[i] = C('#F0E0C4'); d = p+q
        for m, col in ((d <= 6, '#1FA59C'), (d <= 4, '#F0E0C4'), (d <= 3, '#E8603E'), (d <= 1, '#FFD25A'), ((p >= 4) & (q >= 4) & (d >= 9), '#E8603E')): o[i & m] = C(col)
        return o
    sc.add([box(at-.1, a0, z0, at+.35, a1, z1, paint)], BLINE, cast=False)

def awning(sc, face, at, a0, a1, z, out, drop):
    def paint(c):
        a = c.u if face == 1 else c.v; return np.where((np.floor((a-a0)/1.5) % 2 == 0)[:, None], pick(np.minimum(c.face, 2), BLUE), pick(np.minimum(c.face, 2), CREAM))
    sc.add([iso.slope(a0, at, a1, at+out, z, z-drop, 2, False, paint) if face == 1 else iso.slope(at, a0, at+out, a1, z, z-drop, 2, True, paint)], BLINE); sc.noshade[sc.id == sc.n] = True

def stack(sc, u, v, z, n, s=2.6):
    """Blank tiles, lying in a heap and ready to be painted."""
    for i in range(n):
        d = (0, .3, -.2, .2, -.1)[i % 5]; sc.add([box(u-s/2+d, v-s/2-d, z+2*i, u+s/2+d, v+s/2-d, z+2*i+2, flat('#FFFDF0', '#E0A868', '#B27A44'))], TLINE)
def pot(sc, u, v, z, col, r=.95):
    """A pot of paint."""
    def paint(c): o = round_(('#FFFFFF', '#F2E4D0', '#C9B49C'), (.8, .2))(c); o[c.z > z+2.6] = C(col); return o
    sc.add([lathe(u, v, z, 3.4, lambda q: 0*q+r, paint)], TLINE)

def easel(sc, u, v, z, w, h, pic, shown):
    """Two legs in front, one behind, and the tile on its ledge."""
    W = w/2
    if w < 13: sc.add([box(u+.4, v-.2, z, u+W-.4, v+1.2, z+3, flat(*WOOD))], TLINE); tile(sc, u, v, z+3, w, h, pic, .9, shown); return
    sc.add([rod((u+W/2, v-2.2, z), (u+W/2, v, z+h+4), .3, flat(*WOOD))]+[rod((u+a, v+1.2, z), (u+W/2+(a-W/2)*.75, v+.4, z+h+3), .32, flat(*WOOD)) for a in (.6, W-.6)], TLINE)
    tile(sc, u, v+.4, z+4, w, h, pic, .9, shown); sc.add([box(u-.3, v+.6, z+3, u+W+.3, v+2., z+4.2, flat(*WOOD))], TLINE)

def dots(sc, x, y, pts, col):
    for a, b in pts:
        if 0 <= y+b < iso.H and 0 <= x+a < iso.W: sc.rgb[y+b, x+a] = C(col); sc.a[y+b, x+a] = True; sc.noshade[y+b, x+a] = True; sc.t[y+b, x+a] = 60; sc.line[y+b, x+a] = False
def sparkle(sc, x, y, big): dots(sc, x, y, [(0, 0)], '#FFFFFF'); dots(sc, x, y, [(1, 0), (-1, 0), (0, 1), (0, -1)]+([(2, 0), (-2, 0), (0, 2), (0, -2)] if big else []), '#FFE24A')

def cat(sc, u, v, z, row, col, left=False, fez=False, load=0):
    """The game's own sitting cat. The painter wears a red fez; a helper carries tiles on its head. Returns its box on the picture."""
    im = Image.open(MERGE+'cat_actions.png').convert('RGBA').crop((24*col, 20*row, 24*col+24, 20*row+20)); im.putalpha(im.getchannel('A').point(lambda a: 255*(a > 249)))
    big = Image.new('RGBA', (28, 32)); big.alpha_composite(im, (2, 12)); px = big.load(); pts = [(x, y) for y in range(32) for x in range(28) if px[x, y][3]]
    top = min(y for _, y in pts); head = [x for x, y in pts if top+2 <= y <= top+4]; a, b = min(head), max(head); q = lambda h: tuple(int(i) for i in C(h))+(255,)
    def row_(yy, x0, x1, cols, ends=TLINE):
        for x in range(x0, x1+1): px[x, yy] = q(ends if x in (x0, x1) else cols[min(int((x-x0-1)*len(cols)/max(x1-x0-1, 1)), len(cols)-1)])
    if fez:
        l, r = a+1, b-1; row_(top-3, l+1, r-1, [TLINE])
        for yy in (top-2, top-1, top): row_(yy, l, r, ['#FF7A6A', '#EE4048', '#BE2A40'])
        for yy in (top-2, top-1, top): px[r-1, yy] = q('#FFD84A')
    if load:
        for i in range(load):
            y = top+1-3*i; row_(y, a-2, b+2, ['#E0A868', '#C98A4B']); row_(y-1, a-2, b+2, ['#FFFDF0', '#FFF6DC']); row_(y-2, a-2, b+2, [('#2FC0B4', '#FF7A5A', '#2F74D0')[i % 3]] if i == load-1 else ['#FFFDF0'])
        row_(top+1-3*load, a-1, b+1, [TLINE])
    if left: big = big.transpose(Image.FLIP_LEFT_RIGHT); pts = [(27-x, y) for x, y in pts]; a, b = 27-b, 27-a
    foot = max(y for _, y in pts); mid = (min(x for x, _ in pts)+max(x for x, _ in pts))/2; x0, y0 = iso.scr(u, v, z); x0, y0 = int(round(x0-mid)), int(round(y0))-foot
    sc.flat(big, x0, y0, (u+v+1.-(np.arange(32)[:, None]+y0+.5-iso.CY))/2); return x0+a, y0+top, x0+b, y0+foot

def painting(sc, k, u, v, z, w, h, pic, cu, cv, cz, row):
    """The cat, its tile and its brush in frame k: 0 looks at the sketch, 1-8 paints, 9-11 is happy."""
    q = min(k/8., 1.); easel(sc, u, v, z, w, h, pic, q*1.05)
    a, t, b, f = cat(sc, cu, cv, cz, row, (13, 1, 1, 11, 1, 1, 11, 1, 1, 13, 13, 13)[k], True, True)
    hx, hy = a, f-6; col = ('#F0503A', '#2F6FE0', '#E8559A', '#3FA84A')[(k//2) % 4]; dy = (0, 0, 1, 0, 1, 0, 0, 1, 0, 2, 2, 2)[k]
    fur = {0: '#F6A040', 1: '#4A4A5C', 2: '#F4F2EE', 3: '#9AA0B0', 4: '#FFFFFF'}[row]; n = 10 if w > 14 else 7; way = [(-i-1, -int(1.4*i)+(dy if i > 1 else 0)) for i in range(n)]
    for x, y in way: dots(sc, hx+x, hy+y, [(0, 1), (-1, 0), (0, -1), (1, 0)], TLINE)              # the brush does the reaching, the paw stays short
    for i, (x, y) in enumerate(way): dots(sc, hx+x, hy+y, [(0, 0)], '#FFCB3A' if i < n-2 else col)
    dots(sc, hx+way[-1][0], hy+way[-1][1], [(-1, 0), (0, -1)], col)
    dots(sc, hx, hy, [(0, -1), (-1, -1), (-2, 0), (-2, 1), (0, 2), (-1, 2)], TLINE); dots(sc, hx, hy, [(0, 0), (-1, 0), (0, 1), (-1, 1)], fur)
    if k >= 9:
        for i, (p, s) in enumerate(((.1, .95), (.9, .75), (.4, 1.02))):
            if (k+i) % 3: x, y = iso.scr(u+w/2*p, v+1.4, z+4+h*s); sparkle(sc, int(x), int(y), (k+i) % 3 == 1 and w > 12)

def kiln(sc, u, v, z, r, k):
    """The clay oven where the tiles are baked: a closed dome with an iron door that glows, and a chimney that puffs."""
    h = r*4.1
    def paint(c):
        o = round_(CLAY, (.8, .35, -.1))(c); g = np.floor((np.arctan2(c.v-v, c.u-u)*r+30)*1.0+2*(np.floor((c.z-z)/4) % 2)); o[(np.floor(c.z-z) % 4 == 0) & (c.z < z+h*.8)] *= .9
        x = np.floor((c.u-u-(c.v-v))*2); y = np.floor(c.z-z); f = (c.u-u+c.v-v) > 0; R = r*1.25; e = np.hypot(x/R, np.clip(y-3, 0, 99)/(r*2.0)); m = f & (y > 0)
        o[m & (e < 1.0)] = C('#5A2E22'); i = m & (e < .72) & (y > 1); o[i] = C(('#FF9A2E', '#FFB23A', '#FF8A26')[k % 3]); o[m & (e < .42) & (y > 1)] = C('#FFE27A'); return o
    ch = [box(u-.9, v-.9-r*.2, z+h*.7, u+.9, v+.9-r*.2, z+h+6, flat(*CLAY[:3]))]
    sc.add(ch+[lathe(u, v, z, h, lambda q: r*np.sqrt(np.clip(1-(np.clip(q-h*.25, 0, h)/(h*.76))**2, 0, 1)), paint)], '#5A2418'); 
    sc.add([box(u-1.2, v-1.2-r*.2, z+h+5, u+1.2, v+1.2-r*.2, z+h+7, flat(*CREAM))], TLINE)
    for i in range(3):
        q = ((k+4*i) % 12)/12.; s = .6+1.1*np.sin(np.pi*min(q*1.1, 1)); sc.add([ball(u+1.3*q*q*2, v-r*.2-1.3*q*q*2, z+h+9+16*q, s*.8, round_(('#FFFFFF', '#F2F4F8', '#D3DAE6'), (.7, .1)))], '#A9B6CC', cast=False); sc.noshade[sc.id == sc.n] = True

# --- the three levels -------------------------------------------------------------------------------
def level_1(k):
    sc = setup(1, 66); u0, u1, v0, v1 = -3.2, 2.9, -3.1, .3
    walls(sc, u0, v0, u1, v1, 0, 22); cornice(sc, u0, v0, u1, v1, 22, False)
    sign(sc, -.1, -2.4, 25.3, [['cat']])
    painting(sc, k, -4.1, 2.2, 0, 11, 12, art('lotus'), 4.1, 1.7, 0, 0)
    return sc

def level_2(k):
    sc = setup(2, 104); pave(sc, 2); u0, u1, v0, v1 = -6.8, 5, -7, .4
    walls(sc, u0, v0, u1, v1, 2, 32); opening(sc, 1, v1, u1-4.6, u1-1, 6, 23, True); opening(sc, 1, v1, u0+1.2, u0+5.7, 12, 23); mosaic(sc, u1, -6.5, 0, 10, 23)
    cornice(sc, u0, v0, u1, v1, 32, False)
    sign(sc, (u0+u1)/2, -4.4, 35.3, [['scarab', 'fish'], ['cat']])
    stack(sc, 6.2, -3.6, 2, 4)
    painting(sc, k, -6.6, 4., 2, 14, 14, art('lotus'), 3.6, 5.4, 2, 4)
    pot(sc, -4.4, 6.9, 2, '#2F6FE0'); pot(sc, -1.9, 6.9, 2, '#F0503A')
    return sc

def level_3(k):
    sc = setup(3, 156); pave(sc, 3); u0, u1, v0, v1 = -10.8, 6.4, -10.8, 1.2
    walls(sc, u0, v0, u1, v1, 2, 33); opening(sc, 1, v1, u1-5.4, u1-1.2, 6, 25, True); opening(sc, 1, v1, u0+1.2, u0+6.2, 12, 23); mosaic(sc, u1, -6, .5, 10, 23); opening(sc, 2, u1, v0+.8, v0+4.3, 11, 22, seed=2)
    cornice(sc, u0, v0, u1, v1, 33, False)
    a0, a1, b0, b1 = -10.2, 5.8, -9.8, -2.4; walls(sc, a0, b0, a1, b1, 36, 56, False)
    for i in range(3): opening(sc, 1, b1, a0+1.2+i*4.9, a0+5+i*4.9, 39, 49, seed=i)
    opening(sc, 2, a1, b0+2, b1-2, 39, 49, seed=3)
    cornice(sc, a0, b0, a1, b1, 56, False)
    sign(sc, (a0+a1)/2, -6.6, 59.3, [['gem', 'sun', 'fish'], ['scarab', 'lotus'], ['cat']])
    kiln(sc, 8.8, -7.2, 2, 2.6, k); stack(sc, 9., -1.6, 2, 4)
    painting(sc, k, -10.8, 5.4, 2, 24, 24, game_art(2), 5., 7.6, 2, 0)
    for i, q in enumerate(('#2F6FE0', '#FFCB3A', '#F0503A', '#3FA84A')): pot(sc, -8.4+2.5*i, 9.8, 2, q)
    cat(sc, 10., 4.4, 2, 2, (0, 0, 1, 1, 2, 2, 1, 1, 3, 3, 13, 13)[k], True, load=3)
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
    for n in (1, 2, 3): sheet(n).save(os.path.join(out, f'tiles_{n}.png'), optimize=True)
