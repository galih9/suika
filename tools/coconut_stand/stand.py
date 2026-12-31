"""Draws the Coconut Stand, a merge line of three levels: python3 tools/coconut_stand/stand.py [folder]
  coconut_1.png  32x62 a frame, one tile;  coconut_2.png  64x100, 2x2 tiles;  coconut_3.png  96x150, 3x3 tiles.
  night/coconut_1..3.png   what shines in the dark: the windows and the torches
  coconut_props.png   24x20 a frame: half a coconut in a cat's paw, whole and after one and two bites
Each building is a row of FRAMES frames, one loop: the middle shell is lifted off a strawberry, then the cat swaps the shells
three times, and the strawberry is back in the middle. The cats are in the picture.
The renderer is the Desert Cat Empire's (one tile is 8 x 8 units)."""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, '..', 'desert_empire'), os.path.join(HERE, '..', 'juice_bar')]
sys.dont_write_bytecode = True
import numpy as np
from PIL import Image
import iso
from iso import C, P, box, rod, lathe, frustum, ball, Field, flat, round_, pick, light, noise
from bar import setup
MERGE = os.path.join(HERE, '..', '..', 'assets', 'merge', '')
FRAMES = 12
LINE = '#5A3012'; GLINE = '#17492E'; HLINE = '#3A1D10'; RLINE = '#7A1E3A'
BAMBOO = P('#FFE9A0', '#F2C45C', '#C98F3A'); POST = P('#E0A552', '#B9772F', '#8A561E'); WOOD = P('#E8B070', '#C98A4B', '#9C6338')
HUSK = P('#D6A066', '#B47A48', '#8E5A32', '#6B3F22', '#4A2A17'); CORAL = P('#FF9AA0', '#FF6F7D', '#CF4560')
PANE = P('#FFE9A4', '#FFC95E'); FLAME = P('#FFF3A0', '#FFC23A', '#FF7A2E')       # Their own colours, so that they can light up.
LEAF = P('#B6E85A', '#7FD04A', '#4DB046', '#2F8A42', '#1F6A3A')

def sand(sc, n):
    e = 4*n-.4
    def paint(c):
        o = pick(c.face, P('#FBE6AE', '#DDB56C', '#B98C4E')); t = c.face == 0; r = noise(c.u*2, c.v*2, 5); o[t & (r > .93)] = C('#EFCF88'); o[t & (r < .04)] = C('#FFF6D8'); return o
    sc.add([box(-e, -e, 0, e, e, 2, paint)], LINE)

def walls(sc, u0, v0, u1, v1, z0, z1):
    """Closed walls of standing bamboo canes, with a tied band and corner posts."""
    def paint(c):
        o = pick(c.face, BAMBOO); a = np.where(c.face == 1, c.u-u0, c.v-v0); f = c.face > 0; w = np.floor(a/1.5); r = a-w*1.5
        o[f & (r < .5)] *= np.array([.86, .78, .66]); o[f & (np.floor(c.z-z0+w*5) % 11 == 0)] *= np.array([.84, .74, .62])
        hi = np.where(c.face == 1, u1-u0, v1-v0); m = f & ((a < .9) | (a >= hi-.9)); o[m] = pick(c.face, POST)[m]
        m = f & (c.z < z0+2); o[m] = pick(c.face, POST)[m]; return o
    sc.add([box(u0, v0, z0, u1, v1, z1, paint)], LINE)

def palm_roof(sc, u, v, z, ax, ay, bx, by, h, fringe=4., rows=3, wide=2.6):
    """A roof of palm leaves laid in rows, each leaf with a pale rib, and a fringe of leaf tips under the edge."""
    def leaf(a, down, row, side):
        """a: along the eave. down: 0 at the top of a row, 1 at the tips."""
        s = a/wide+.5*(row % 2); r = (s-np.floor(s)-.5)*2                       # -1..1 across one leaf
        i = np.where(r < 0, 1, 2); i = np.where(down < .25, 3, i); i = np.where(np.abs(r) > .8, 3, i)      # lit half, shaded half, gap
        i = np.where((np.abs(r) < .17) & (down > .15), 0, i)
        return pick(i+side, LEAF), r
    def slope(c):
        s = (c.plane < 2).astype(int); a = np.where(c.plane < 2, c.v-v, c.u-u); q = (1-(c.z-z)/h)*rows
        s_ = a/wide+.5*(np.floor(q) % 2); r = np.abs((s_-np.floor(s_)-.5)*2); q2 = q+.42*r-.42*0             # tips hang over the next row
        row = np.floor(q2); o, _ = leaf(a, q2-row, row, s); t = c.plane == 4; o[t] = LEAF[1]; return o
    def tips(c):
        s = (c.face == 2).astype(int); a = np.where(c.face == 2, c.v-v, c.u-u); k = (z-c.z)/fringe
        o, r = leaf(a, np.clip(.45+k*.5, 0, .99), rows, s); o[(k > 1.02-.75*np.abs(r)) & (c.face > 0)] = -1; return o
    sc.add([frustum(u, v, z, ax, ay, bx, by, h, slope), box(u-ax, v-ay, z-fringe, u+ax, v+ay, z+.05, tips)], GLINE)

def coconut(sc, u, v, z, r):
    """The sign of the line: half a giant coconut whose cut side looks the way the front wall looks. A strawberry sits in it."""
    K = iso.ZK; cut = v+.35*r; R = r*np.sqrt(1-.35**2)
    def paint(c):
        i = np.clip(sum((light(c.n) < k).astype(int) for k in (.86, .5, .1, -.3)), 0, 4); o = pick(i, HUSK)
        g = np.floor((np.arctan2(c.v-v, c.u-u)*r+c.z*.12)*1.7); h = (noise(g, np.floor(c.z/3.2), 3) > .74) & (r > 2.2); o[h] = o[h]*.80
        f = c.v > cut-.12; a, b = (c.u-u)/R, (c.z-z)/K/R; d = np.hypot(a, b)
        o[f] = C('#8E5A32'); o[f & (d < .90)] = C('#FFFFFF'); o[f & (d < .60)] = C('#EAD9BE'); o[f & (d < .60) & (b > .22-.5*a)] = C('#CDB79A')
        if r > 2.4:                                                             # the strawberry
            y = b+.04; w = .40*np.sqrt(np.clip(1-((y-.02)/.46)**2, 0, 1))*np.where(y < 0, .92, 1); m = f & (np.abs(a) < w)
            o[m] = C('#F0415A'); o[m & (a > .16)] = C('#C92A48'); o[m & (np.floor(a*R*2+20) % 3 == 0) & (np.floor(c.z-z+30) % 4 == 1)] = C('#FFE08A')
            o[f & (y > .26) & (y < .50) & (np.abs(a) < .34-.3*np.abs(y-.36))] = C('#4DB046')
        else: o[f & (d < .42)] = C('#F0415A')
        return o
    sc.add([Field(lambda a, b, c: np.maximum(np.sqrt((a-u)**2+(b-v)**2+((c-z)/K)**2)-r, b-cut), ((u-r, v-r, z-r*K), (u+r, cut, z+r*K)), paint, .12)], HLINE)

def shell(sc, u, v, z, r):
    """A coconut shell, open side down, with a cream rim and two of the coconut's eyes."""
    h = r*2.15
    def paint(c):
        i = np.clip(sum((light(c.n) < k).astype(int) for k in (.88, .55, .1)), 0, 3); o = pick(i, HUSK); o[c.z < z+1.] = C('#FFF1D8'); return o
    sc.add([lathe(u, v, z, h, lambda k: r*np.sqrt(np.clip(1-(k/h)**2, 0, 1)), paint)], HLINE); n = sc.n
    if r > 1.2:
        x, y = iso.scr(u, v+r*.75, z+h*.62); x, y = int(x), int(y)
        for a in (x-1, x+1):
            if sc.id[y, a] == n: sc.rgb[y, a] = C('#3A1D10')

def berry(sc, u, v, z, r):
    def paint(c): o = pick((light(c.n) < .4).astype(int), P('#FF5A6E', '#C92A48')); o[c.z > z+r*3.] = C('#4DB046'); return o
    sc.add([ball(u, v, z+r*1.7, r, paint, r*1.8)], RLINE)

SWAPS = ((0, 1), (0, 2), (1, 2))
def game(sc, k, mid, v, z, gap, r, lift):
    """The three shells on the table in frame k."""
    pos = [[mid+(i-1)*gap, v, z] for i in range(3)]
    if k < 3:
        pos[1][2] += lift*(.75, 1, .75)[k]; berry(sc, mid, v, z, r*.8)
    else:
        a, b = SWAPS[(k-3)//3]; q = (.2, .5, .8)[(k-3) % 3]; w = np.sin(np.pi*q)*r*1.05; ua, ub = pos[a][0], pos[b][0]
        pos[a] = [ua+(ub-ua)*q, v+w, z]; pos[b] = [ub+(ua-ub)*q, v-w, z]
    for p in sorted(pos, key=lambda p: p[0]+p[1]): shell(sc, *p, r)

def table(sc, u0, v0, u1, v1, z, h):
    """Bamboo legs and top, with a coral cloth whose white hem hangs in points."""
    def wood(c): o = pick(c.face, POST); a = np.where(c.face == 1, c.u, c.v); o[(c.face > 0) & (np.floor(a*2) % 3 == 0)] *= .8; return o
    sc.add([box(u0+.4, v0+.3, z, u1-.4, v1-.4, z+h, wood)], LINE)
    def cloth(c):
        o = pick(c.face, CORAL); t = c.face == 0; e = np.minimum(np.minimum(c.u-u0, u1-c.u), np.minimum(c.v-v0, v1-c.v)); o[t & (e < .45)] = C('#FFFFFF')
        a = np.where(c.face == 1, c.u-u0, c.v-v0); d = z+h+1-c.z; r = np.abs(a/1.5-np.floor(a/1.5)-.5)*2; f = c.face > 0; o[f & (d > 1.6)] = pick(c.face, P('#FFFFFF', '#FFFFFF', '#E6D0D8'))[f & (d > 1.6)]
        o[f & (d > 4.2-1.7*r)] = -1; return o
    sc.add([box(u0, v0, z+h-3, u1, v1, z+h+1, cloth)], RLINE)

def cat(sc, u, v, z, row, col, left=False, hat=False, garland=False):
    """The game's own sitting cat; the one who shuffles wears a straw hat, a guest a flower garland."""
    im = Image.open(MERGE+'cat_actions.png').convert('RGBA').crop((24*col, 20*row, 24*col+24, 20*row+20)); im.putalpha(im.getchannel('A').point(lambda a: 255*(a > 249)))
    big = Image.new('RGBA', (28, 28)); big.alpha_composite(im, (2, 8)); px = big.load(); pts = [(x, y) for y in range(28) for x in range(28) if px[x, y][3]]
    top = min(y for _, y in pts); head = [x for x, y in pts if top+2 <= y <= top+4]; a, b = min(head), max(head); q = lambda h: tuple(int(i) for i in C(h))+(255,)
    if hat:
        y = top+2
        def row_(yy, x0, x1, cols, ends=LINE):
            for x in range(x0, x1+1): px[x, yy] = q(ends if x in (x0, x1) else cols[min(int((x-x0-1)*len(cols)/max(x1-x0-1, 1)), len(cols)-1)])
        for yy in (top, top+1):
            for x in range(28): px[x, yy] = (0, 0, 0, 0)
        row_(y-4, a+2, b-2, [LINE]); row_(y-3, a+1, b-1, ['#FFECA8', '#F6D274', '#DDAA4C']); row_(y-2, a+1, b-1, ['#FFECA8', '#F6D274', '#DDAA4C']); row_(y-1, a+1, b-1, ['#FF7C8A', '#E8415A', '#B02438'])
        row_(y, a-2, b+2, ['#FFECA8', '#F6D274', '#F6D274', '#DDAA4C']); row_(y+1, a-1, b+1, [LINE])
    if garland:
        y = top+9
        for i, x in enumerate(range(a+1, b)): px[x, y+(i in (2, 3))] = q(('#FF9DBB', '#FFFFFF', '#FFD23E')[i % 3])
    if left: big = big.transpose(Image.FLIP_LEFT_RIGHT); pts = [(27-x, y) for x, y in pts]
    foot = max(y for _, y in pts); mid = (min(x for x, _ in pts)+max(x for x, _ in pts))/2; x0, y0 = iso.scr(u, v, z); x0, y0 = int(round(x0-mid)), int(round(y0))-foot
    sc.flat(big, x0, y0, (u+v+1.-(np.arange(28)[:, None]+y0+.5-iso.CY))/2)

def dealer(k): return (13, 13, 13, 11, 11, 1, 11, 11, 1, 11, 4, 1)[k]          # smiles, then looks down at the shells

def opening(sc, face, at, a0, a1, z0, z1, door=False, flowers=True):
    """A closed door of planks, or a window with warm light and a flower box."""
    def paint(c):
        a = (c.u if face == 1 else c.v)-a0; f = c.face == face; s = 1. if face == 1 else .82; o = pick(c.face, POST); w = a1-a0; i = f & (a > .5) & (a < w-.5) & (c.z < z1-1); Z = c.z-z0
        if door:
            o[i] = C('#2FA6A0')*s; o[i & (np.floor(a*2) % 3 == 0)] = C('#1F8088')*s; o[i & (a > w-1.5) & (a < w-.9) & (np.floor(Z) == np.floor((z1-z0)*.45))] = C('#FFE36A')
        else:
            i &= Z > 1; o[i] = PANE[0]*s; o[i & (Z > z1-z0-4)] = PANE[1]*s; o[i & flowers & (np.abs(a-w/2) < .25)] = C('#B9772F')*s
        return o
    sc.add([box(a0, at-.1, z0, a1, at+.3, z1, paint) if face == 1 else box(at-.1, a0, z0, at+.3, a1, z1, paint)], LINE)
    if flowers and not door:
        def bloom(c):
            a = c.u if face == 1 else c.v; o = pick(c.face, P('#7FD04A', '#4DB046', '#2F8A42')); t = np.floor(a*2) % 3; h = c.z > z0+.6; o[h & (t == 0)] = C('#FF6FA8'); o[h & (t == 1)] = C('#FFB3D0'); return o
        sc.add([box(a0, at+.2, z0-1.4, a1, at+1., z0+2, bloom) if face == 1 else box(at+.2, a0, z0-1.4, at+1., a1, z0+2, bloom)], GLINE)

def pile(sc, u, v, z, r, n=3):
    """Whole coconuts in a heap."""
    p = [(u, v, z+r*2), (u, v+2*r, z+r*2), (u, v+r, z+r*5.2)] if n == 3 else [(u, v, z+r*2), (u, v+2*r, z+r*2), (u+2*r, v+r, z+r*2), (u, v+4*r, z+r*2), (u, v+r, z+r*5.2), (u, v+3*r, z+r*5.2)]
    for q in p: sc.add([ball(*q, r, round_(HUSK[:4], (.85, .4, -.1)))], HLINE)

def torch(sc, u, v, z, h, k):
    sc.add([rod((u, v, z), (u, v, z+h), .32, flat(*POST))], LINE); s = (1, 1.25, .9, 1.15)[k % 4]
    sc.add([lathe(u, v, z+h-1, 2.4, lambda q: .55+.12*q, flat('#6B3F22', '#8E5A32', '#6B3F22'))], LINE)
    fire = lambda c: pick(((c.z-z-h-1.4)/(5*s)*3).astype(int), FLAME)
    sc.add([lathe(u, v, z+h+1.4, 5*s, lambda q: .75*np.sin(np.clip(q/(5*s), 0, 1)*2.3+.8), fire)], '#B8401E', cast=False); sc.noshade[sc.id == sc.n] = True

def palm(sc, u, v, z):
    """The game's own palm tree."""
    im = Image.open(MERGE+'decor_palm.png').convert('RGBA').crop((0, 0, 32, 57)); x0, y0 = iso.scr(u, v, z); x0, y0 = int(x0-15), int(y0)-53
    sc.flat(im, x0, y0, (u+v+1.-(np.arange(im.height)[:, None]+y0+.5-iso.CY))/2)

# --- the three levels -------------------------------------------------------------------------------
def level_1(k):
    sc = setup(1, 62)
    walls(sc, -3., -3.4, 3., -.8, 0, 22)
    opening(sc, 2, 3., -3., -.9, 7, 16, flowers=False)
    palm_roof(sc, -.1, -1.9, 22, 3.5, 2.1, 1.1, .7, 9, 3.4, 2, 2.4)
    coconut(sc, -.1, -1.8, 34.5, 2.)
    cat(sc, -.7, .9, 1, 0, dealer(k), hat=True)
    table(sc, -3.9, 1.5, 3.9, 3.9, 0, 5)
    game(sc, k, 0, 2.75, 6, 2.6, .95, 5)
    return sc

def level_2(k):
    sc = setup(2, 100); sand(sc, 2); u0, u1, v0, v1 = -6.6, 4.8, -6.8, .2; m, n = (u0+u1)/2, (v0+v1)/2
    walls(sc, u0, v0, u1, v1, 2, 27)
    opening(sc, 1, v1, u0+1.4, u0+4.6, 2, 20, True); opening(sc, 1, v1, u1-4.6, u1-1.3, 11, 20); opening(sc, 2, u1, v0+1.8, v1-1.6, 11, 20)
    palm_roof(sc, m, n, 26, 7., 4.8, 2.2, 1.6, 17, 5, 3, 3.4)
    coconut(sc, m, n+.3, 49.5, 3.6)
    cat(sc, -1.6, 3.2, 3.5, 4, dealer(k), hat=True)
    table(sc, -6.4, 4.2, 4.6, 7.2, 2, 6)
    game(sc, k, -.9, 5.8, 9, 3.5, 1.4, 8)
    pile(sc, 6.2, -4.6, 2, .95)
    return sc

def level_3(k):
    sc = setup(3, 150); sand(sc, 3); u0, u1, v0, v1 = -10.6, 5.6, -10.8, 1.; m, n = (u0+u1)/2, (v0+v1)/2
    walls(sc, u0, v0, u1, v1, 2, 30)
    opening(sc, 1, v1, m-2, m+2, 2, 22, True); opening(sc, 1, v1, u0+1.3, u0+4.9, 12, 21); opening(sc, 1, v1, u1-4.9, u1-1.3, 12, 21)
    opening(sc, 2, u1, v0+1.6, v0+5., 12, 21); opening(sc, 2, u1, v1-5., v1-1.6, 12, 21)
    palm_roof(sc, m, n, 28, 9.4, 7.2, 5.6, 3.8, 11, 5, 2, 3.6)
    a, b = 5.4, 3.7; walls(sc, m-a, n-b, m+a, n+b, 38, 58)
    opening(sc, 1, n+b, m-3.6, m-.8, 44, 52); opening(sc, 1, n+b, m+.8, m+3.6, 44, 52); opening(sc, 2, m+a, n-1.6, n+1.6, 44, 52)
    palm_roof(sc, m, n, 58, 7., 5.3, 2.6, 2., 17, 5, 3, 3.6)
    coconut(sc, m, n+.3, 84, 4.8)
    palm(sc, 8.4, -7., 2)
    torch(sc, -10.6, 3.8, 2, 17, k); torch(sc, 7.6, 2.6, 2, 17, k+2)
    cat(sc, -3.6, 5.2, 3.5, 0, dealer(k), hat=True)
    table(sc, -9.6, 6.6, 4., 10.2, 2, 7)
    game(sc, k, -2.8, 8.5, 10, 4.2, 1.7, 9)
    cat(sc, 6.8, 7.6, 2, 2, (13, 13, 13, 1, 6, 6, 1, 1, 5, 1, 4, 1)[k], left=True, garland=True)
    pile(sc, 9.4, .2, 2, 1.05, 6)
    return sc

def picture(n, k):
    sc = (level_1, level_2, level_3)[n-1](k); sc.shadows()
    return Image.fromarray(np.dstack([sc.rgb.clip(0, 255), sc.a*255.]).astype('uint8'), 'RGBA').copy()

def glow(im):
    """The windows and the flames, in a shadow or not."""
    a = np.asarray(im).astype(float); out = np.zeros(a.shape); dim = np.array([.80, .72, .80])
    for c, g, side in ((PANE[0], '#FFE08A', .82), (PANE[1], '#FFB84A', .82), (FLAME[0], '#FFF3A0', 1), (FLAME[1], '#FFC23A', 1), (FLAME[2], '#FF7A2E', 1)):
        for k in (1., dim, side, side*dim):
            m = (np.abs(a[..., :3]-c*k).max(-1) < 1.5) & (a[..., 3] > 0); out[m] = [*C(g), 255]
    n = sum(np.roll(out[..., 3] > 0, d, (0, 1)).astype(int) for d in ((0, 1), (0, -1), (1, 0), (-1, 0))); out[n == 0] = 0       # no lone dots
    return Image.fromarray(out.astype('uint8'), 'RGBA')

def sheet(n):
    """The frames in a row, and the same for the night."""
    fr = [picture(n, k) for k in range(FRAMES)]; w, h = fr[0].size; s = Image.new('RGBA', (w*FRAMES, h)); night = s.copy()
    for k, f in enumerate(fr):
        assert not np.asarray(f)[0, :, 3].any(), f'level {n} sticks out at the top'
        s.paste(f, (w*k, 0)); night.paste(glow(f), (w*k, 0))
    return s, night

HALF = ['.oooooo', 'owwwwwo', 'owcccwo', 'ohwwwho', '.ohhho.', '..ooo..']
def props():
    """In the same place as the Fruit Farm's fruit, pointed at the mouth."""
    im = Image.new('RGBA', (24*3, 20)); px = im.load(); key = {'o': '#2A1F1A', 'w': '#FFFFFF', 'c': '#E3CFAE', 'h': '#8E5A32'}
    for f in range(3):
        for r, row in enumerate(HALF):
            for k, ch in enumerate(row[2*f:]):                                  # Bitten off from the left, with a fresh edge.
                if f and k == 0 and ch != '.': ch = 'o'
                if ch != '.': px[24*f+17+2*f+k, 7+r] = tuple(int(q) for q in C(key[ch]))+(255,)
    return im

if __name__ == '__main__':
    out = sys.argv[1] if len(sys.argv) > 1 else MERGE; os.makedirs(os.path.join(out, 'night'), exist_ok=True)
    props().save(os.path.join(out, 'coconut_props.png'), optimize=True)
    for n in (1, 2, 3):
        day, night = sheet(n); day.save(os.path.join(out, f'coconut_{n}.png'), optimize=True); night.save(os.path.join(out, 'night', f'coconut_{n}.png'), optimize=True)
