"""Draws the Camel Stable, a merge line of three levels: python3 tools/camel_stable/stable.py [folder]
  camel_1.png  32x62 a frame, one tile;  camel_2.png  64x96, 2x2 tiles;  camel_3.png  96x132, 3x3 tiles.
Each is a row of FRAMES frames, one loop: the resting camels chew, blink and dip their heads, and on level 3 one
looks out over its half door. The camels and the stable cat are in the picture.
The renderer is the Desert Cat Empire's (one tile is 8 x 8 units)."""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, '..', d) for d in ('desert_empire', 'juice_bar', 'coconut_stand')]
sys.dont_write_bytecode = True
import numpy as np
from PIL import Image
import iso
from iso import C, P, box, rod, Field, flat, pick, light, noise, round_, ball
from bar import setup
MERGE = os.path.join(HERE, '..', '..', 'assets', 'merge', '')
FRAMES = 12
LINE = '#4A2716'; WLINE = '#5A2A1E'
CLAY = P('#FFD2A8', '#EE9A68', '#C46C48'); TRIM = P('#FFF6E4', '#FFE6C4', '#DDB490'); WOOD = P('#E8B070', '#C98A4B', '#8E5A34')
FUR = P('#FFE3A8', '#F6C67C', '#DFA157', '#BC7A3E', '#96592C'); HUMP = P('#FFE2AC', '#F5C680', '#E0A25C', '#BE7C40', '#9A5C30')
TEAL = P('#5CDCCB', '#22A59B', '#177579'); GREEN = P('#8FD06A', '#4F9E4A', '#2F7340'); GOLD = P('#FFE98A', '#FFCB3D', '#E09A28')
RED = P('#FF6A7C', '#E03C54', '#A82440'); PURPLE = P('#B08CF0', '#7F54CC', '#54309A'); BLUE = P('#86B4FF', '#3A7BE0', '#2456A8')
HAY = P('#FFE98A', '#F2C444', '#C8922C')
INK = C('#2E161E')

def yard(sc, n):
    e = 4*n-.4
    def paint(c):
        o = pick(c.face, P('#F6DB9E', '#D9A964', '#B07E44')); t = c.face == 0; r = noise(c.u*2, c.v*2, 5); o[t & (r > .94)] = C('#E3BC74'); o[t & (r < .04)] = C('#FFF0C4'); return o
    sc.add([box(-e, -e, 0, e, e, 2, paint)], WLINE)

def carpet(a, b, w, top, pal, gold=GOLD):
    """The colour of a carpet at a (across, 0 in the middle, w is half its width) and b (pixels up from its fringe). -1 is off it."""
    o = np.tile(pal[1], (len(a), 1)); e = w-np.abs(a)
    o[(np.abs(a)/2.2+np.abs((b % 9)-4.5)/4.5) < .95] = C('#FFF1D0'); o[(np.abs(a)/2.2+np.abs((b % 9)-4.5)/4.5) < .42] = TEAL[1]
    o[e < 1.1] = pal[2]; o[e < .55] = gold[1]; o[(b < 4.2) & (b >= 3)] = gold[1]
    f = b < 3; o[f] = C('#FFF1D0'); o[f & (np.floor(a*2) % 2 == 0)] = pal[2]
    return o

def house(sc, u0, v0, u1, v1, z0, z1, brick=3):
    """Closed clay walls with a cream foot, a cream cornice and corner stones."""
    def paint(c):
        o = pick(c.face, CLAY); f = c.face > 0; a = np.where(c.face == 1, c.u-u0, c.v-v0); hi = np.where(c.face == 1, u1-u0, v1-v0); k = c.z-z0
        r = np.floor(k/3); q = noise(np.floor((a+1.5*(r % 2))/3), r, 7); m = f & (q < .16) & (k % 3 < 1.2) & ((a+1.5*(r % 2)) % 3 < 2); o[m] = o[m]*.86
        m = f & (k < 3); o[m] = pick(c.face, TRIM)[m]*np.array([.92, .84, .76]); m = f & (c.z > z1-3); o[m] = pick(c.face, TRIM)[m]; return o
    sc.add([box(u0, v0, z0-1, u1, v1, z1, paint), box(u0-.5, v0-.5, z1, u1+.5, v1+.5, z1+2, flat(*TRIM))], WLINE, own=False)

def hump(sc, u, v, z, a, b, h, w, pal):
    """A roof shaped like a camel's hump, with a carpet thrown over it like a saddle cloth (from the front to the back)."""
    f = lambda x, y, k: (np.abs((x-u)/a)**2.5+np.abs((y-v)/b)**2.5+(np.clip(k-z, 0, None)/h)**2.1)-1
    furry = round_(HUMP, (.86, .5, .12, -.25))
    def paint(c):
        o = furry(c); m = (np.abs(c.u-u) < w); o[m] = (carpet(c.u-u, c.z-z+np.where(c.v > v, 0, 30)+0., w, h, pal)*np.where(light(c.n) > .86, 1.08, np.where(light(c.n) > .3, 1, .8))[:, None]).clip(0, 255)[m]
        g = ~m & (noise(np.floor(c.u*1.5+c.v*.7), np.floor(c.z/3), 4) > .86); o[g] *= .92; return o
    sc.add([Field(f, ((u-a, v-b, z), (u+a, v+b, z+h)), paint)], LINE)

def tip(sc, u, v, z, s=1.):
    g = round_([GOLD[0], GOLD[0], GOLD[1], GOLD[2]], (.9, .5, .1)); sc.add([rod((u, v, z-1), (u, v, z+4*s), .35, g), ball(u, v, z+4.5*s, .95*s, g)], '#7A4A14', cast=False)

def door(sc, face, at, a0, a1, z0, z1, half=False):
    """A stable door: green boards in two leaves, one over the other, with a cream cross. half: the upper leaf is dark and open."""
    def paint(c):
        a = (c.u if face == 1 else c.v)-a0; w = a1-a0; k = c.z-z0; H = z1-z0; o = pick(c.face, TRIM); f = c.face == face; m = f & (a > .5) & (a < w-.5) & (k < H-1.5); s = 1. if face == 1 else .8
        cut = H*.52; low = k < cut; h = np.where(low, cut, H-1.5-cut); y = np.where(low, k, k-cut); x = (a-.5)/(w-1)
        o[m] = GREEN[1]*s; o[m & (np.floor(a*2) % 3 == 0)] = GREEN[1]*s*.86; o[m & (np.abs(x-y/h) < .11)] = C('#FFF1D0')*s; o[m & low & (np.abs(1-x-y/h) < .11)] = C('#FFF1D0')*s
        o[m & (np.abs(k-cut) < .6)] = C('#1F5230')
        if half: o[m & ~low] = C('#4A2430'); o[m & ~low & (k > H-4)] = C('#351622')
        return o
    sc.add([box(a0, at-.1, z0, a1, at+.35, z1, paint) if face == 1 else box(at-.1, a0, z0, at+.35, a1, z1, paint)], WLINE)

def window(sc, face, at, a0, a1, z0, z1):
    def paint(c):
        a = (c.u if face == 1 else c.v)-a0; w = a1-a0; k = c.z-z0; o = pick(c.face, TRIM); s = 1. if face == 1 else .84; r = np.abs(a-w/2)/(w/2); m = (c.face == face) & (a > .5) & (a < w-.5) & (k > 1) & (k < z1-z0-1-2.5*r**2)
        o[m] = C('#FFE08A')*s; o[m & ((np.floor(a*2)+np.floor(k/2)) % 2 == 0)] = C('#C98A3B')*s; return o
    sc.add([box(a0, at-.1, z0, a1, at+.3, z1, paint) if face == 1 else box(at-.1, a0, z0, at+.3, a1, z1, paint)], WLINE)

def wall_rug(sc, u, v, z0, z1, w, pal):
    """A carpet that hangs for sale on the wall that looks to the right."""
    def paint(c): o = carpet(c.v-v, c.z-z0, w, 0, pal)*.86; return o
    sc.add([box(u, v-w, z0, u+.4, v+w, z1, paint)], WLINE); wood = flat(*WOOD); sc.add([rod((u+.4, v-w-.5, z1), (u+.4, v+w+.5, z1), .28, wood)], WLINE)

def bale(sc, u, v, z, s, h):
    def paint(c):
        o = pick(c.face, HAY); r = noise(c.u*2, c.v*2+c.z*1., 3); o[r > .72] = o[r > .72]*.86; o[(r < .16)] = C('#FFF3B0'); a = np.where(c.face == 2, c.v-v, c.u-u); o[np.abs(np.abs(a)-s*.27) < .28] = RED[2]; return o
    sc.add([box(u-s/2, v-s/2, z, u+s/2, v+s/2, z+h, paint)], '#6E4412')

def trough(sc, u0, v0, u1, v1, z, h):
    def paint(c):
        o = pick(c.face, WOOD); t = c.face == 0; e = np.minimum(np.minimum(c.u-u0, u1-c.u), np.minimum(c.v-v0, v1-c.v)); o[t & (e > .6)] = C('#58C8EE'); o[t & (e > .6) & (np.floor(c.u*1.4+c.v) % 4 == 0)] = C('#C8F2FF'); o[(c.face > 0) & (np.abs(c.z-z-h*.5) < .5)] *= .8; return o
    sc.add([box(u0, v0, z, u1, v1, z+h, paint)], LINE)

# --- the camels: solid ones, so that they lie on the ground the way the building stands on it ---------------------
def camel(sc, U, V, Z, s, way, pal, dip=0., chew=0, blink=False, head=1., only_head=0):
    """A resting camel, legs folded under it. way 'u' looks to the lower right, 'v' to the lower left. dip lowers the head."""
    K = iso.ZK
    def loc(u, v, z):
        a, b = (u-U)/s, (v-V)/s; return (a, b, (z-Z)/K/s) if way == 'u' else (b, a, (z-Z)/K/s)
    el = lambda l, w, h, c, r: (np.sqrt(((l-c[0])/r[0])**2+((w-c[1])/r[1])**2+((h-c[2])/r[2])**2)-1)*min(r)
    def cap(l, w, h, a, b, r):
        a, b = np.array(a, float), np.array(b, float); d = b-a; k = np.clip(((l-a[0])*d[0]+(w-a[1])*d[1]+(h-a[2])*d[2])/(d@d), 0, 1); return np.sqrt((l-a[0]-k*d[0])**2+(w-a[1]-k*d[1])**2+(h-a[2]-k*d[2])**2)-r
    hl, hh = 6.2+.35*dip, 7.6-dip; q = head
    def skull(l, w, h):
        a = np.abs(w); m = np.minimum(el(l, w, h, (hl, 0, hh), (1.75*q, 1.35*q, 1.35*q)), el(l, w, h, (hl+1.7*q, .28*chew, hh-.45*q), (1.35*q, 1.05*q, .95*q)))
        return np.minimum(m, el(l, a, h, (hl-.9*q, 1.15*q, hh+1.35*q), (.5*q, .5*q, .85*q)))
    def neck(l, w, h): return np.minimum(cap(l, w, h, (3.3, 0, 2.4), (5.2, 0, 3.0), 1.15), cap(l, w, h, (5.2, 0, 3.0), (hl-.5, 0, hh-.4), .95))
    def f(u, v, z):
        l, w, h = loc(u, v, z); a = np.abs(w); m = np.minimum(skull(l, w, h), neck(l, w, h))
        if only_head: return np.maximum(m*s, (only_head-z)/K)
        m = np.minimum(m, el(l, w, h, (0, 0, 2.2), (4.4, 2.5, 2.3))); m = np.minimum(m, el(l, w, h, (-.4, 0, 4.3), (2.1, 1.6, 2.3)))
        m = np.minimum(m, cap(l, a, h, (2.2, 2.0, .7), (4.4, 1.9, .6), .7)); m = np.minimum(m, el(l, a, h, (-2.6, 1.9, 1.4), (1.9, 1.0, 1.5))); return np.maximum(m, -h)*s
    def paint(c):
        l, w, h = loc(c.u, c.v, c.z); o = pick(sum((light(c.n) < k).astype(int) for k in (.88, .5, .08, -.3)), FUR)
        if not only_head:
            r = (np.abs(l+.4) < 2.3) & (h > 1.5) & (np.minimum(skull(l, w, h), neck(l, w, h)) > .12); d = light(c.n); x = np.abs(l+.4)
            o[r] = pick(np.where(d > .75, 0, np.where(d > .15, 1, 2)), pal)[r]; o[r & (x > 1.75)] = GOLD[1]; o[r & (h < 2.2)] = GOLD[1]; o[r & (h < 1.85) & (np.floor(l*s*2) % 2 == 0)] = C('#FFF1D0')
            o[r & (np.abs(h-3.3) < .3)] = C('#FFF1D0')
        k = skull(l, w, h) < .1; o[k & (l > hl+1.35*q) & (h < hh+.1)] = C('#FFF4D8'); o[k & (np.abs(l-hl-.75*q) < .3)] = pal[1]; o[k & (h > hh+1.45*q)] = FUR[3]
        n = ~k & (neck(l, w, h) < .1) & (np.abs(h-4.6+dip*.3) < .45); o[n] = pal[1]; return o
    r = 11*s; B = ((U-r, V-r, Z), (U+r, V+r, Z+10.5*K*s))
    sc.add([Field(f, B, paint, .2)], LINE); n = sc.n
    def dot(l, w, h, col, dy=0):
        u, v = (U+l*s, V+w*s) if way == 'u' else (U+w*s, V+l*s); x, y = iso.scr(u, v, Z+h*K*s); x, y = int(np.floor(x)), int(np.floor(y))+dy
        if 0 <= y < iso.H and 0 <= x < iso.W and sc.id[y, x] == n: sc.rgb[y, x] = C(col) if isinstance(col, str) else col; sc.line[y, x] = True
    big = s > .7
    if blink: dot(hl+.1, 1.3*q, hh+.25, '#8E5A34'); big and dot(hl+.6, 1.3*q, hh+.25, '#8E5A34')
    else: dot(hl+.2, 1.3*q, hh+.25, INK); big and dot(hl+.2, 1.3*q, hh+.25, INK, -1)
    if big: dot(hl+2.5*q, .6*q, hh-.25, '#8E5A34')

def cat(sc, u, v, z, row, col, left=False):
    """The game's own sitting cat in a white and blue head scarf (the Tile Workshop's cat has the red fez)."""
    im = Image.open(MERGE+'cat_actions.png').convert('RGBA').crop((24*col, 20*row, 24*col+24, 20*row+20)); im.putalpha(im.getchannel('A').point(lambda a: 255*(a > 249)))
    big = Image.new('RGBA', (28, 28)); big.alpha_composite(im, (2, 8)); px = big.load(); pts = [(x, y) for y in range(28) for x in range(28) if px[x, y][3]]
    top = min(y for _, y in pts); head = [x for x, y in pts if top+3 <= y <= top+5]; a, b = min(head), max(head)
    q = lambda c: tuple(int(i) for i in C(c))+(255,); L, S = '#2A2F5A', ('#FFFFFF', '#EEF2FF', '#C8D2F0')
    for y in (top, top+1):
        for x in range(28): px[x, y] = (0, 0, 0, 0)
    for y, x0, x1, kind in ((top, a+1, b-1, 'line'), (top+1, a, b, 'cloth'), (top+2, a, b, 'band'), (top+3, a, b, 'cloth')):
        for x in range(x0, x1+1):
            if kind == 'line' or x in (x0, x1): px[x, y] = q(L)
            elif kind == 'band': px[x, y] = q('#3A7BE0' if x < b-2 else '#2456A8')
            else: px[x, y] = q(S[min((x-x0-1)*3//max(x1-x0-1, 1), 2)])
    back = a if row == 0 and px[a-1, top+12][3] else b                          # the cloth hangs down on the side of the back
    d = -1 if back == a else 1
    for i in range(7): px[back, top+3+i] = q(S[1]); px[back+d, top+3+i] = q(L)
    px[back, top+10] = q(L)
    if left: big = big.transpose(Image.FLIP_LEFT_RIGHT); pts = [(27-x, y) for x, y in pts]
    foot = max(y for _, y in pts); mid = (min(x for x, _ in pts)+max(x for x, _ in pts))/2; x0, y0 = iso.scr(u, v, z); x0, y0 = int(round(x0-mid)), int(round(y0))-foot
    sc.flat(big, x0, y0, (u+v+1.-(np.arange(28)[:, None]+y0+.5-iso.CY))/2)

# --- the loop: chewing, a slow dip of the head, a blink ----------------------------------------------------------
def mood(k, shift=0):
    k = (k+shift) % FRAMES
    return dict(dip=(0, 0, 0, 0, .5, 1, 1, 1, 1, .5, 0, 0)[k], chew=(0, 1, 0, -1)[k % 4], blink=k in (2, 7))

def level_1(k):
    sc = setup(1, 62); yard(sc, 1); u0, u1, v0, v1 = -3.2, 2.2, -3.3, .3; m, n = (u0+u1)/2, (v0+v1)/2
    house(sc, u0, v0, u1, v1, 2, 18); door(sc, 1, v1, m-1.7, m+1.7, 2, 15)
    hump(sc, m, n, 20, 2.9, 2.1, 9, 1.5, RED); tip(sc, m, n, 29, .6)
    camel(sc, -.7, 2.2, 2, .47, 'u', PURPLE, head=1.3, **mood(k))
    return sc

def level_2(k):
    sc = setup(2, 96); yard(sc, 2); u0, u1, v0, v1 = -6.8, 3.8, -6.8, .2; m, n = (u0+u1)/2, (v0+v1)/2
    house(sc, u0, v0, u1, v1, 2, 26); door(sc, 1, v1, m-2.2, m+2.2, 2, 22); window(sc, 1, v1, u0+.8, u0+2.7, 11, 20); window(sc, 1, v1, u1-2.7, u1-.8, 11, 20)
    wall_rug(sc, u1, n, 6, 22, 2.1, PURPLE)
    hump(sc, m, n, 28, 5.6, 3.9, 16, 2.9, RED); tip(sc, m, n, 44, .9)
    camel(sc, -2.2, 4.4, 2, .78, 'u', BLUE, head=1.15, **mood(k)); bale(sc, 6., -4.8, 2, 2.6, 6)
    return sc

def level_3(k):
    sc = setup(3, 132); yard(sc, 3); u0, u1, v0, v1 = -10.8, 5.8, -10.8, -.6; m, n = (u0+u1)/2, (v0+v1)/2
    house(sc, u0, v0, u1, v1, 2, 32)
    door(sc, 1, v1, u0+1.6, u0+6.4, 2, 26); door(sc, 1, v1, u1-6.4, u1-1.6, 2, 26, True); window(sc, 1, v1, m-1.2, m+1.2, 13, 24)
    a = mood(k, 6); camel(sc, u1-4., v1-4.6, 3.6-4*(a['dip']), .9, 'v', TEAL, chew=a['chew'], blink=a['blink'], head=1.1, only_head=15.5)          # it stands behind the lower leaf
    wall_rug(sc, u1, n-2.4, 8, 27, 2., BLUE); wall_rug(sc, u1, n+2.6, 8, 27, 2., PURPLE)
    for i, p in ((-1, RED), (1, TEAL)): hump(sc, m+i*4.1, n, 34, 4.3, 5.3, 18, 2.3, p); tip(sc, m+i*4.1, n, 52)
    camel(sc, -6.2, 7.2, 2, .95, 'u', RED, head=1.1, **mood(k)); camel(sc, 9.2, -3.6, 2, .62, 'v', PURPLE, head=1.25, **mood(k, 4))
    bale(sc, 9.2, -9.4, 2, 3., 7); trough(sc, 8.2, 3.8, 10.8, 9.2, 2, 4)
    cat(sc, 5.2, 7.4, 2, 0, (1, 1, 1, 1, 6, 6, 1, 1, 5, 1, 4, 1)[k], left=True)
    return sc

def picture(n, k):
    sc = (level_1, level_2, level_3)[n-1](k); sc.shadows()
    return Image.fromarray(np.dstack([sc.rgb.clip(0, 255), sc.a*255.]).astype('uint8'), 'RGBA').copy()

def sheet(n):
    fr = [picture(n, k) for k in range(FRAMES)]; w, h = fr[0].size; s = Image.new('RGBA', (w*FRAMES, h))
    for k, f in enumerate(fr):
        assert not np.asarray(f)[0, :, 3].any(), f'level {n} sticks out at the top'
        s.paste(f, (w*k, 0))
    return s

if __name__ == '__main__':
    out = sys.argv[1] if len(sys.argv) > 1 else MERGE; os.makedirs(out, exist_ok=True)
    for n in (1, 2, 3): sheet(n).save(os.path.join(out, f'camel_{n}.png'), optimize=True)
