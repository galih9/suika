"""Draws the Juice Bar, a merge line of three levels: python3 tools/juice_bar/bar.py [folder]
  bar_1.png  32x60 a frame, one tile;  bar_2.png  64x106, 2x2 tiles;  bar_3.png  96x156, 3x3 tiles.
Each is a row of FRAMES frames: a drink slides down the counter, and bubbles rise in the big glass.
night/bar_1..3.png hold only what shines at night. The waiters behind the counter are in the picture. The guests are not:
they are the game's own cats, at SPOTS (the same as the seats in scripts/data/game_shops.gd).
The renderer is the Desert Cat Empire's (one tile is 8 x 8 units)."""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', 'desert_empire'))
sys.dont_write_bytecode = True
import numpy as np
from PIL import Image
import iso
from iso import C, P, box, rod, lathe, slope, Solid, Field, flat, round_, pick, light, noise
MERGE = os.path.join(HERE, '..', '..', 'assets', 'merge', '')
FRAMES = 8
LINE = '#17465A'; WLINE = '#5A2E22'; RLINE = '#6E1F3A'
AQUA = P('#9CF0E2', '#4CCDC4', '#2A9DA6'); DEEP = P('#3BB4B4', '#249099', '#1A6E80')
WHITE = P('#FFFFFF', '#FFF6E4', '#D6DCE0'); SUN = P('#FFE36A', '#FFCB3A', '#E59A24'); WOOD = P('#E8B070', '#C98A4B', '#9C6338')
LIME = '#B8EC5A', '#7CC83A'; ORANGE = '#FFB648', '#F58A1E'; PINK = '#FF9AA8', '#F0526E'; LEMON = '#FFF07A', '#FFD02E'
# guests: level -> (u, v, z, faces left)
SPOTS = {1: [(6.0, .6, 0, 1)], 2: [(3.4, 7.0, 4.5, 0), (9.0, -.4, 0, 1)], 3: [(-9.4, 10.4, 4.5, 0), (5.6, 10.4, 4.5, 0), (12.8, 3.4, 0, 1)]}

def setup(n, h):
    iso.W, iso.H, iso.CX, iso.CY = 32*n, h, 16*n, h-8*n; sc = iso.Scene(); sc.shine = {}; return sc
def shine(sc, but=()):
    """What was drawn last is lit at night, except for these colours. Whatever is drawn in front of it later hides it."""
    m = (sc.id == sc.n) & ~sc.line
    for p in but: m &= np.abs(sc.rgb-p).sum(-1) > 3
    sc.shine[sc.n] = m

def citrus(a, b, r, cols, turn=.2):
    """The face of a cut fruit: peel, white pith, and segments."""
    d = np.hypot(a, b)/r; g = np.arctan2(b, a)+turn; o = np.tile(C(cols[0]), (len(d), 1))
    if r > 2:                                             # spokes of an even width; small slices stay plain
        for t in (0, np.pi/3, 2*np.pi/3): o[np.abs(np.sin(g-t))*d*r < .24] = C('#FFFBE0')
    o[d > .72] = C('#FFFBE0'); o[d > .86] = C(cols[1]); return o
def slice_wall(u, v, z, r, th, cols):
    """A slice that stands along the wall that looks to +v, as slanted as the wall."""
    K = iso.ZK
    def paint(c): o = citrus(c.u-u, (c.z-z)/K, r, cols); o[c.v < v+th-.1] = C(cols[1])*.85; return o
    return Field(lambda a, b, c: np.maximum(np.hypot(a-u, (c-z)/K)-r, np.maximum(v-b, b-v-th)), ((u-r, v, z-r*K), (u+r, v+th, z+r*K)), paint, .1)
def slice_side(u, v, z, r, th, cols):
    K = iso.ZK
    def paint(c): o = citrus(c.v-v, (c.z-z)/K, r, cols)*.9; o[c.u < u+th-.1] = C(cols[1])*.7; return o
    return Field(lambda a, b, c: np.maximum(np.hypot(b-v, (c-z)/K)-r, np.maximum(u-a, a-u-th)), ((u, v-r, z-r*K), (u+th, v+r, z+r*K)), paint, .1)

def big_glass(sc, u, v, z, h, r0, r1, k, umbrella=True):
    """The sign of the line: a tall glass of sunrise juice with a straw, a lime slice and a little parasol."""
    rad = lambda q: r0+(r1-r0)*np.clip(q/h, 0, 1)
    top = z+h; K = iso.ZK
    def paint(c):
        q = (c.z-z)/h; l = light(c.n); i = np.clip((l < .55).astype(int)+(l < .0), 0, 2)
        o = pick(i, P('#FFC24A', '#FFA22E', '#E07A1E')); m = q < .56; o[m] = pick(i, P('#FF9A5A', '#FF7A48', '#D9543A'))[m]; m = q < .30; o[m] = pick(i, P('#FF7C92', '#F0526E', '#C23558'))[m]
        g = np.arctan2(c.v-v, c.u-u)                                    # a clean streak of light down the glass
        o[(np.abs(g-1.95) < .17) & (q > .12) & (q < .84)] = C('#FFF3D6')
        o[q < 2.2/h] = pick(i, P('#F2FFFF', '#CFEFF2', '#9CCBD6'))[q < 2.2/h]
        o[q > 1-3/h] = pick(i, P('#F2FFFF', '#D8F6F6', '#A6D6DE'))[q > 1-3/h]
        t = c.n[:, 2] > .8*1.6; t = (c.face == 0) & (c.z > top-.8); d = np.hypot(c.u-u, c.v-v)/r1
        o[t] = C('#FFD977'); o[t & (d > .84)] = C('#F2FFFF')
        for n, (a, b) in enumerate(((-.42, .1), (.2, .45), (.35, -.35))):
            x = np.maximum(np.abs(c.u-u-a*r1), np.abs(c.v-v-b*r1)) < .22*r1; o[t & x] = C('#FFFFFF' if n % 2 else '#D9F6FA')
        return o
    sc.add([lathe(u, v, z, h, rad, paint)], RLINE)
    shine(sc, P('#F2FFFF', '#CFEFF2', '#9CCBD6', '#D8F6F6', '#A6D6DE')); n = sc.n
    for i, (a, s) in enumerate(((.95, 0), (1.3, 3), (.55, 5), (2.35, 6))):     # bubbles
        q = (.2+.55*((k+s) % FRAMES)/FRAMES); zz = z+q*h; e = rad(q*h); x, y = iso.scr(u+np.cos(a)*e, v+np.sin(a)*e, zz); x, y = int(x), int(y)
        if h > 16 and 0 <= y < iso.H and 0 <= x < iso.W and sc.id[y, x] == n and not sc.line[y, x]: sc.rgb[y, x] = C('#FFF3D6')
    red = lambda c: np.where((np.floor((c.z-top)/2.5) % 2 == 0)[:, None], C('#FFFFFF'), C('#38B6D8'))
    w = max(r1*.10, .3); L = r1*3.3
    sc.add([rod((u-.3*r1, v-.4*r1, top-1), (u-.75*r1, v-.75*r1, top+L), w, red), rod((u-.75*r1, v-.75*r1, top+L), (u-1.6*r1, v-.55*r1, top+L+1), w, red)], LINE)
    sc.add([slice_wall(u+.62*r1, v+.62*r1, top+.6*r1, r1*.62, max(r1*.16, .4), LIME)], '#2C6B2A')
    if umbrella:
        a, b, zt = u+.95*r1, v-.75*r1, top+r1*4.0; R = r1*.95; H = r1*1.35
        sc.add([rod((u+.4*r1, v-.35*r1, top-1), (a, b, zt), .25, flat(*WOOD))], WLINE)
        def par(c):
            s = np.floor((np.arctan2(c.v-b, c.u-a)/np.pi+1)*4+.5) % 2 == 0; j = (light(c.n) < .35).astype(int)
            return np.where(s[:, None], pick(j, P('#FF8FC0', '#E0589A')), pick(j, P('#FFFFFF', '#F2D6E6')))
        sc.add([lathe(a, b, zt-H, H+.8, lambda q: R*(1-np.clip(q/H, 0, 1))+.12, par)], RLINE)

def drink(sc, u, v, z, cols, big=1.):
    """A small glass with a straw, a few clean pixels."""
    def paint(c): o = pick(c.face, [C(cols[0]), C(cols[0]), C(cols[1])]); o[c.z > z+3.6*big] = C('#FFFFFF'); return o
    sc.add([box(u-.62*big, v-.5*big, z, u+.62*big, v+.5*big, z+4.2*big, paint)], RLINE)
    sc.add([box(u-.2, v-.2, z+4*big, u+.25, v+.2, z+7*big, flat('#FFFFFF', '#38B6D8', '#1E86AE'))], LINE, outline=False, cast=False)

def counter(sc, u0, v0, u1, v1, z, h):
    """The long bar: its front is a slice of watermelon."""
    def paint(c):
        o = pick(c.face, P('#FF8C96', '#F75F74', '#CC3F5C')); k = c.z-z; a = np.where(c.face == 1, c.u-u0, c.v-v0); f = c.face > 0
        o[f & (k < h*.40)] = pick(c.face, P('#FFFBE0', '#F4FBD0', '#CFE0B0'))[f & (k < h*.40)]
        m = f & (k < h*.27); o[m] = pick(c.face, P('#5CC046', '#4DB847', '#2F8F42'))[m]; m &= np.floor(a*2) % 5 < 2; o[m] = pick(c.face, P('#2F8F42', '#2F8F42', '#1F6A36'))[m]
        s = f & (np.floor(a*2) % 7 == 3) & (np.floor(k) == np.floor(h*.62)); s |= f & (np.floor(a*2) % 7 == 0) & (np.floor(k) == np.floor(h*.80)); o[s] = C('#4A1A2C'); return o
    sc.add([box(u0, v0, z, u1, v1, z+h, paint)], RLINE)
    sc.add([box(u0-.4, v0-.3, z+h, u1+.4, v1+.4, z+h+1.6, flat('#FFF9EA', '#F3DDB4', '#CDAE86'))], WLINE)

def stool(sc, u, v, z, h, cols, r=1.35):
    sc.add([rod((u, v, z), (u, v, z+h-1), .35, flat(*WHITE))], LINE)
    def paint(c): o = citrus(c.u-u, c.v-v, r, cols); s = c.n[:, 2] < .8; o[s] = C(cols[1])*np.where(c.n[s][:, 0:1] > .5, .8, 1.); return o
    sc.add([lathe(u, v, z+h-1.6, 1.6, lambda q: 0*q+r, paint)], WLINE)

def waiter(sc, u, v, z, row, left=False):
    """The game's sitting cat with a small white cap and an apron-white bow; the counter hides its paws."""
    im = Image.open(MERGE+'cat_actions.png').convert('RGBA').crop((0, 20*row, 24, 20*row+20)); px = im.load()
    for y in range(20):
        for x in range(24):
            if px[x, y][3] < 250: px[x, y] = (0, 0, 0, 0)
    pts = [(x, y) for y in range(20) for x in range(24) if px[x, y][3]]; top = min(y for _, y in pts); head = [x for x, y in pts if y <= top+4]
    big = Image.new('RGBA', (24, 26)); big.alpha_composite(im, (0, 6)); px = big.load(); a, b = min(head), max(head); y = top+6
    col = lambda h: tuple(int(q) for q in C(h))+(255,)
    ln = col('#17465A')
    for x in range(a+2, b-1): px[x, y] = col('#38B6D8'); px[x, y-1] = px[x, y-2] = col('#FFFFFF'); px[x, y-3] = ln
    for yy in (y, y-1, y-2): px[a+1, yy] = px[b-1, yy] = ln
    if left: big = big.transpose(Image.FLIP_LEFT_RIGHT)
    foot = max(q for _, q in pts)+6; mid = sum(x for x, _ in pts)/len(pts); mid = 23-mid if left else mid
    x0, y0 = iso.scr(u, v, z); x0, y0 = int(round(x0-mid)), int(round(y0))-foot
    rows = np.arange(26)[:, None]+y0+.5-iso.CY; t = sc.t.copy(); sc.flat(big, x0, y0, (u+v+1.-rows)/2); sc.id[sc.t != t] = -1

def pave(sc, n):
    e = 4*n-.4
    def paint(c):
        o = pick(c.face, P('#FFF0CC', '#D9B98A', '#B08C64')); t = (c.face == 0) & ((np.floor((c.u+e)/3.8)+np.floor((c.v+e)/3.8)) % 2 == 0); o[t] = C('#FBDDA6'); return o
    sc.add([box(-e, -e, 0, e, e, 2, paint)], WLINE)

def walls(sc, u0, v0, u1, v1, z0, z1):
    def paint(c):
        o = pick(c.face, AQUA); a = np.where(c.face == 1, c.u-u0, c.v-v0); f = c.face > 0; o[f & (np.floor(a*2) % 4 == 0)] *= .93
        hi = np.where(c.face == 1, u1-u0, v1-v0); m = f & ((a < .5) | (a >= hi-.5)); o[m] = pick(c.face, WHITE)[m]; m = f & (c.z < z0+2.5); o[m] = pick(c.face, DEEP)[m]; return o
    sc.add([box(u0, v0, z0, u1, v1, z1, paint)], LINE)
def ledge(sc, u0, v0, u1, v1, z, h, e=.6, pal=WHITE): sc.add([box(u0-e, v0-e, z, u1+e, v1+e, z+h, flat(*pal))], LINE)

def roof(sc, u0, v0, u1, v1, z):
    """Mint boards inside the white edge."""
    def paint(c): o = pick(c.face, P('#A9F0DF', '#A9F0DF', '#A9F0DF')); o[np.floor((c.v-v0)*2) % 5 == 0] = C('#86DFD0'); return o
    sc.add([box(u0+.7, v0+.7, z, u1-.7, v1-.7, z+.4, paint)], LINE, outline=False, cast=False)
def window(sc, face, at, a0, a1, z0, z1, seed=None, door=False):
    """Closed, with warm light; bottles of juice stand inside on the sill."""
    def paint(c):
        a = c.u if face == 1 else c.v; f = c.face == face; o = pick(c.face, WHITE); s = 1. if face == 1 else .86
        i = f & (a > a0+.5) & (a < a1-.5) & (c.z > z0+1) & (c.z < z1-1); A = a-a0-.5; Z = c.z-z0-1; w = a1-a0-1; h = z1-z0-2
        if door:
            o[i] = C('#FF9F3C')*s; o[i & (Z > h*.5) & (A > .5) & (A < w-.5) & (Z < h-1)] = C('#FFF0B8')*s; o[i & (A > w-1) & (A < w-.4) & (np.floor(Z) == np.floor(h*.36))] = C('#FFF9EA'); return o
        o[i] = C('#FFF0B8')*s; o[i & (Z > h-2)] = C('#FFD98A')*s
        if seed is not None:
            j = np.floor(A/1.5).astype(int); r = A-j*1.5; b = i & (r > .25) & (A < np.floor(w/1.5)*1.5); cols = np.array([C(q) for q in ('#F75F74', '#FF9F3C', '#8FD13F', '#A66BE8', '#FFD02E')])*s
            o[b & (Z < 5)] = cols[(j+seed) % 5][b & (Z < 5)]; o[b & (Z >= 5) & (Z < 6) & (r > .7) & (r < 1.3)] = C('#FFFFFF')
        return o
    sc.add([box(a0, at-.1, z0, a1, at+.35, z1, paint) if face == 1 else box(at-.1, a0, z0, at+.35, a1, z1, paint)], LINE)
    if not door: shine(sc, WHITE)

def awning(sc, face, at, a0, a1, z, out, drop):
    def paint(c):
        a = c.u if face == 1 else c.v; k = np.floor((a-a0)/2.) % 2 == 0; f = np.minimum(c.face, 2); return np.where(k[:, None], pick(f, SUN), pick(f, WHITE))
    sc.add([slope(a0, at, a1, at+out, z, z-drop, 2, False, paint) if face == 1 else slope(at, a0, at+out, a1, z, z-drop, 2, True, paint)], WLINE); sc.noshade[sc.id == sc.n] = True

def crate(sc, u, v, z, ex, ey, h, cols):
    def wood(c): o = pick(c.face, WOOD).copy(); o[(c.face > 0) & (np.floor(c.z-z) % 3 == 2)] *= .76; return o
    sc.add([box(u-ex/2, v-ey/2, z, u+ex/2, v+ey/2, z+h, wood)], WLINE); nu, nv = max(int(ex/1.6), 1), max(int(ey/1.6), 1); b = []
    for q in range(nu):
        for w in range(nv):
            col = C(cols[(q+w) % len(cols)]); b.append(iso.ball(u-ex/2+(q+.5)*ex/nu, v-ey/2+(w+.5)*ey/nv, z+h+.6, .85, round_([np.minimum(col*1.1+30, 255), col, col*.8], (.75, .1))))
    sc.add(b, WLINE); sc.noshade[(sc.id == sc.n) | (sc.id == sc.n-1)] = True

def slide(k, a, b):
    """Where the sliding drink is: off with a push, slower and slower, then it waits for its cat."""
    q = min(k/5., 1.); return a+(b-a)*(1-(1-q)**2)

# --- the three levels -------------------------------------------------------------------------------
def level_1(k):
    sc = setup(1, 60)
    counter(sc, -3.4, -3., 3.4, 3.2, 0, 9)
    big_glass(sc, -1.7, -1.9, 10.6, 14, 1.35, 2.1, k, False)
    drink(sc, slide(k, -2.6, 2.5), 2.3, 10.6, PINK)
    drink(sc, 2.4, -1.6, 10.6, LIME)
    return sc

def level_2(k):
    sc = setup(2, 106); pave(sc, 2); u0, u1, v0, v1, Z = -6.8, 5., -7, .4, 30
    walls(sc, u0, v0, u1, v1, 2, Z); ledge(sc, u0, v0, u1, v1, Z, 4)
    window(sc, 1, v1, u0+4.4, u1-.8, 13, 24, 0); window(sc, 1, v1, u0+.8, u0+3.8, 2, 22, door=True); window(sc, 2, u1, v0+1.2, v1-1.2, 9, 22, 2)
    awning(sc, 1, v1, u0-.2, u1+.2, 29, 1.8, 3.4); awning(sc, 2, u1, v0+.4, v1-.2, 29, 1.8, 3.4)
    roof(sc, u0, v0, u1, v1, Z+4)
    big_glass(sc, -.9, -3.3, Z+4, 23, 2.3, 3.6, k)
    waiter(sc, -4.2, 2.7, 3.5, 2)
    counter(sc, -7, 3.6, 5.2, 5.4, 2, 9)
    for u, c in ((-5.2, ORANGE), (-.9, LIME), (3.4, ORANGE)): stool(sc, u, 7, 2, 2.6, c, 1.2)
    drink(sc, slide(k, -4.4, 1.4), 4.5, 12.6, PINK); drink(sc, -6.1, 4.5, 12.6, LEMON)
    crate(sc, 6.5, -4.6, 2, 1.8, 3.6, 4, ('#FF9F3C', '#8FD13F'))
    return sc

def level_3(k):
    sc = setup(3, 156); pave(sc, 3); u0, u1, v0, v1, F, Z = -10.8, 7, -10.8, 2.6, 30, 49
    walls(sc, u0, v0, u1, v1, 2, Z); ledge(sc, u0, v0, u1, v1, F, 3, .4); ledge(sc, u0, v0, u1, v1, Z, 5, .8)
    window(sc, 1, v1, u0+.9, u0+4.5, 2, 22, door=True); window(sc, 1, v1, u0+5.3, u0+11, 13, 25, 0); window(sc, 1, v1, u0+11.7, u1-.8, 13, 25, 3)
    window(sc, 2, u1, v0+1, v0+6.4, 9, 23, 1); window(sc, 2, u1, v0+7.2, v1-.9, 9, 23, 4)
    awning(sc, 1, v1, u0-.1, u1+.1, 30, 1.9, 4); awning(sc, 2, u1, v0+.2, v1-.2, 30, 1.9, 4)
    for a in (u0+1, u1-4.4): window(sc, 1, v1, a, a+3.4, F+6, Z-3)
    for a in (v0+.8, v1-3.8): window(sc, 2, u1, a, a+3., F+6, Z-3)
    sc.add([slice_wall((u0+u1)/2, v1, (F+Z)/2+1.5, 2.9, .4, ORANGE)], WLINE, cast=False); sc.add([slice_side(u1, (v0+v1)/2, (F+Z)/2+1.5, 2.3, .4, PINK)], RLINE, cast=False)
    roof(sc, u0, v0, u1, v1, Z+5)
    big_glass(sc, -2.4, -4.4, Z+5, 35, 3.5, 5.4, k)
    waiter(sc, -7.2, 5.2, 3.5, 0); waiter(sc, -1.4, 5.2, 3.5, 2, True)
    counter(sc, -11.2, 6.4, 8.2, 8.5, 2, 10)
    for u, c in zip((-9.4, -5.6, -1.8, 2, 5.6), (ORANGE, LIME, LEMON, ORANGE, LIME)): stool(sc, u, 10.4, 2, 2.6, c, 1.3)
    drink(sc, slide(k, -4.6, 3.6), 7.4, 13.6, PINK); drink(sc, -6.6, 7.4, 13.6, LEMON); drink(sc, 7.2, 7.1, 13.6, LIME)
    crate(sc, 9.9, -7.6, 2, 2.6, 4.2, 5, ('#FF9F3C',)); crate(sc, 9.9, -2, 2, 2.6, 4.2, 5, ('#8FD13F', '#FFD02E'))
    return sc

def picture(n, k, night=False):
    sc = (level_1, level_2, level_3)[n-1](k); day = sc.rgb.copy(); sc.shadows()
    if night:
        a = np.zeros_like(sc.a)
        for i, m in sc.shine.items(): a |= m & (sc.id == i)
        return Image.fromarray(np.dstack([(day*1.06+6).clip(0, 255)*a[..., None], a*255.]).astype('uint8'), 'RGBA').copy()
    return Image.fromarray(np.dstack([sc.rgb.clip(0, 255), sc.a*255.]).astype('uint8'), 'RGBA').copy()

if __name__ == '__main__':
    out = sys.argv[1] if len(sys.argv) > 1 else MERGE; os.makedirs(out, exist_ok=True)
    os.makedirs(os.path.join(out, 'night'), exist_ok=True)
    for n in (1, 2, 3):
        for night in (False, True):
            fr = [picture(n, k, night) for k in range(FRAMES)]; w, h = fr[0].size; sheet = Image.new('RGBA', (w*FRAMES, h))
            for k, f in enumerate(fr):
                assert not np.asarray(f)[0, :, 3].any(), f'level {n} sticks out at the top'
                sheet.paste(f, (w*k, 0))
            sheet.save(os.path.join(out, 'night' if night else '', f'bar_{n}.png'), optimize=True)
