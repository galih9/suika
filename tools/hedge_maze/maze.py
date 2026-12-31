"""Draws the Hedge Maze, a merge line of three levels: python3 tools/hedge_maze/maze.py [folder]
  maze_1.png  32 wide a frame, one tile;  maze_2.png  64, 2x2 tiles;  maze_3.png  96, 3x3 tiles.
Each is a row of FRAMES frames: one shy ghost cat peeks over a hedge, looks left and right, and hides again.
The ticket house is closed on all sides. The sign of the line is a hedge clipped into a sitting cat.
Visiting cats are not in the sheets: they are the game's own cats, at SPOTS. Shares its bricks with the Juice Bar."""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', 'juice_bar'))
sys.dont_write_bytecode = True
import numpy as np
from PIL import Image
import bar, iso
from bar import MERGE, setup
from iso import C, P, box, rod, ball, frustum, Field, flat, round_, pick, light, noise
FRAMES = 12
LEAF = P('#A6E07A', '#6CC46A', '#3F9F60', '#2A7C56', '#1C5C4A', '#133F3A')      # light to dark, bluer than the Hedge decoration
GLINE = '#0E2F30'; LINE = '#4A2030'; ROSE = P('#FFE3EC', '#FF8FB4', '#D94E86')
WALL = P('#FFF8E6', '#FBE8C8', '#D2B19C'); TRIM = P('#C4704E', '#9E4E3C', '#743434'); ROOF = P('#E8705A', '#CC4C46', '#97323E'); GOLD = P('#FFE98A', '#FFCB3A', '#DE9524')
# visiting cats: level -> (u, v, z, faces left)
SPOTS = {1: [(5.6, 1.4, 0, 1)], 2: [(-1.9, 6.4, 2, 0)], 3: [(-3.4, 10.4, 2, 0), (6.4, 10.2, 2, 1)]}
PEEK = (0, 3, 8, 11, 11, 11, 11, 11, 11, 8, 3, 0); LOOK = (0, 0, 0, 0, -1, -1, -1, 1, 1, 1, 0, 0)

def leaves(c, tone):
    """Many small leafy clumps: tone is 0 (light) to 5 (dark); each clump has a lit upper left and a dark foot."""
    x, y = np.floor(2*(c.u-c.v)), np.floor(c.u+c.v-c.z); best = np.full(x.shape, 1e9); dx = np.zeros(x.shape); dy = dx.copy(); own = dx.copy()
    q, r = np.floor(x/4), np.floor(y/3.4)
    for i in (-1, 0, 1):
        for j in (-1, 0, 1):
            a, b = q+i, r+j; X, Y = (a+.2+.6*noise(a, b, 3))*4, (b+.2+.6*noise(a, b, 4))*3.4; d = (x-X)**2+(y-Y)**2*1.4; m = d < best
            best = np.where(m, d, best); dx = np.where(m, x-X, dx); dy = np.where(m, y-Y, dy); own = np.where(m, noise(a, b, 7), own)
    k = dx*.5+dy; return pick(np.round(tone+(own-.5)*.7+np.where(k < -.9, -.8, np.where(k > 1.1, .8, 0))).astype(int), LEAF)
def roses(c, o, m, s=0, dens=.16):
    """Small wild roses, each a clean 2 x 2 blossom."""
    x, y = np.floor(2*(c.u-c.v)), np.floor(c.u+c.v-c.z); q, r = np.floor(x/5), np.floor(y/5); on = m & (noise(q, r, 11+s) < dens)
    lx, ly = x-q*5-1, y-r*5-1; f = on & (lx >= 0) & (lx < 2) & (ly >= 0) & (ly < 2); o[f] = ROSE[1]; o[f & (lx == 0) & (ly == 0)] = ROSE[0]; o[f & (lx == 1) & (ly == 1)] = ROSE[2]; return o
def green(z0, h, rose=0., s=0):
    def paint(c):
        d = 1-np.clip((c.z-z0)/h, 0, 1); top = c.face == 0; t = np.where(top, 1., np.where(c.face == 1, 2.3, 3.2)+d*1.6)
        o = leaves(c, t); o[top] = np.where((noise(np.floor(2*(c.u-c.v)/3), np.floor(c.u+c.v-c.z), 9) > .72)[top][:, None], LEAF[0], LEAF[1]); return roses(c, o, c.face > 0, s, rose) if rose else o
    return paint

def maze(sc, us, vs, rows, z, h, rose=.1, floor=0):
    """Hedges from a small map: # is a hedge. us and vs are the edges of its columns and rows. One thing with one outline."""
    p = []; f = green(z, h, rose); n, m = len(rows), len(rows[0])
    for j in range(n):
        i = 0
        while i < m:
            if rows[j][i] != '#': i += 1; continue
            e = i
            while e < m and rows[j][e] == '#': e += 1
            if e-i > 1 or not any(0 <= k < n and rows[k][i] == '#' for k in (j-1, j+1)): p.append(box(us[i], vs[j], z, us[e], vs[j+1], z+h, f))
            i = e
    for i in range(m):
        j = 0
        while j < n:
            if rows[j][i] != '#': j += 1; continue
            e = j
            while e < n and rows[e][i] == '#': e += 1
            if e-j > 1: p.append(box(us[i], vs[j], z, us[i+1], vs[e], z+h, f))
            j = e
    if floor:                                           # the ways lie high, so that their pale gravel shows between the hedges
        def ways(c): o = leaves(c, np.full(c.u.shape, 3.6)); t = c.face == 0; o[t] = np.where((noise(c.u*2, c.v*2, 6) > .8)[t][:, None], C('#E8D09A'), C('#FBE7B8')); return o
        p.append(box(us[0]+.1, vs[0]+.1, z, us[-1]-.1, vs[-2]+.1, z+h-floor, ways))
    sc.add(p, GLINE)
def edges(a, w, p, n): return [a+i//2*(w+p)+(w if i % 2 else 0) for i in range(2*n+2)]

def arch(sc, u0, u1, v0, v1, z, h, r, top):
    """A clipped green arch over the way in."""
    m = (u0+u1)/2; K = iso.ZK
    def f(a, b, c):
        body = np.maximum(np.maximum(np.abs(a-m)-(u1-u0)/2, np.abs(b-(v0+v1)/2)-(v1-v0)/2), np.maximum(z-c, c-z-h-1.6*K*(1-((a-m)/(u1-u0)*2)**2)))
        hole = np.where(c < z+top, np.abs(a-m)-r, np.hypot(a-m, (c-z-top)/K)-r); return np.maximum(body, -hole)
    def paint(c):
        d = 1-np.clip((c.z-z)/h, 0, 1); o = leaves(c, np.where(c.face == 0, .3, np.where(c.face == 1, 1.3, 2.3)+d*.9)); return roses(c, o, c.face > 0, 5, .42)
    sc.add([Field(f, ((u0, v0, z), (u1, v1, z+h+1.6*K)), paint, .12)], GLINE)

def green_cat(sc, u, v, z, s, face=True):
    """The sign of the line: a hedge clipped into a sitting cat that looks to the lower left, with a collar of roses."""
    K = iso.ZK
    E = [(0, -.7, 9, 2.9, 3.3, 10.5), (0, 1.1, 10, 2.2, 1.9, 10), (0, .9, 25, 3.35, 2.7, 7.)]+[q for a in (1, -1) for q in ((a*2.1, -.3, 4.6, 1.6, 2.6, 5.4), (a*1.05, 2.7, 1.6, .95, 1.3, 2.4))]
    R = [((a*2.0, .9, 29.), (a*2.5, .9, 35.), 1.6, .3) for a in (1, -1)]+[((2.2, -3, 2.4), (4.2, -1.2, 2.4), .95, .95), ((4.2, -1.2, 2.4), (4.3, 1.8, 2.4), .95, .85)]
    def f(a, b, c):
        a, b, c = (a-u)/s, (b-v)/s, (c-z)/s; o = np.full(a.shape, 9.)
        for x, y, w, p, q, r in E: o = np.minimum(o, (np.sqrt(((a-x)/p)**2+((b-y)/q)**2+((c-w)/r)**2)-1)*min(p, q))
        for A, B, r0, r1 in R:
            A, B = np.array(A)/[1, 1, K], np.array(B)/[1, 1, K]; D = B-A; x, y, w = a-A[0], b-A[1], c/K-A[2]; k = np.clip((x*D[0]+y*D[1]+w*D[2])/(D@D), 0, 1)
            o = np.minimum(o, np.sqrt((x-k*D[0])**2+(y-k*D[1])**2+(w-k*D[2])**2)-r0-(r1-r0)*k)
        return np.maximum(o, -c)
    def paint(c):
        a, b, q = (c.u-u)/s, (c.v-v)/s, (c.z-z)/s; l = light(c.n); o = leaves(c, np.interp(l, [-.6, 0, .5, .95], [4.6, 3.2, 1.7, .4]))
        n = np.abs(q-18.2+(b-1)*.5) < 1.2/s*.9+.35; x = np.floor(2*(c.u-c.v)); o[n] = np.where((x % 3 == 0)[n][:, None], ROSE[0], np.where((l > .2)[n][:, None], ROSE[1], ROSE[2]))
        if face:
            fr = (b > 1.6) & (q > 19)
            for e in (1.3, -1.3):
                d = np.hypot((a-e)/.82, (q-26)/1.9); o[fr & (d < 1)] = C('#FFE36A'); o[fr & (np.abs(a-e) < .4) & (np.abs(q-26) < 1.2)] = C('#16302E')
            o[fr & (np.abs(a) < .42) & (np.abs(q-22.6) < .8)] = C('#FF8FB4')
        return o
    sc.add([Field(f, ((u-4.2*s, v-4.4*s, z), (u+5.4*s, v+4.2*s, z+38*s)), paint, .12)], GLINE)

def pave(sc, n):
    """Raked gravel with a low stone kerb."""
    e = 4*n-.3
    def paint(c):
        o = pick(c.face, P('#F3E2BC', '#B9A58E', '#8F7C74')); t = c.face == 0; q = noise(c.u*1.5, c.v*1.5, 4); o[t & (q < .14)] = C('#E2CB9C'); o[t & (q > .93)] = C('#FFF4D8')
        k = t & ((np.abs(c.u) > e-.7) | (np.abs(c.v) > e-.7)); o[k] = C('#D9CDBE'); return o
    sc.add([box(-e, -e, 0, e, e, 2, paint)], '#5A4038')

def house(sc, u0, v0, u1, v1, z, h, rise, big=True):
    """The ticket house: closed walls, a lit ticket window with a shelf, a door on the side, a tiled roof."""
    def paint(c):
        o = pick(c.face, WALL); a = np.where(c.face == 1, c.u-u0, c.v-v0); w = np.where(c.face == 1, u1-u0, v1-v0); f = c.face > 0
        m = f & (c.z < z+4); o[m] = pick(c.face, TRIM)[m]; j = m & ((np.floor(c.z-z) % 2 == 0) & (np.floor(a*2+np.floor((c.z-z)/2) % 2*2) % 4 == 0)); o[j] *= .84
        m = f & ((a < .5) | (a > w-.5)); o[m] = pick(c.face, TRIM)[m]; return o
    sc.add([box(u0, v0, z, u1, v1, z+h, paint)], LINE)
    m = (u0+u1)/2; e = min((u1-u0)/2-.7, 2.1); a0, a1, z0, z1 = m-e, m+e, z+6, z+(14 if big else 12)
    def win(c):
        o = pick(c.face, TRIM); i = (c.face == 1) & (c.u > a0+.45) & (c.u < a1-.45) & (c.z > z0+1) & (c.z < z1-1); o[i] = C('#FFE9A0'); o[i & (c.z > z1-3)] = C('#FFC95E')
        o[i & (np.abs(c.u-m) < .26)] = C('#9E4E3C'); return o
    sc.add([box(a0, v1-.1, z0, a1, v1+.35, z1, win)], LINE)
    sc.add([box(a0-.3, v1, z0-1.6, a1+.3, v1+1.1, z0, flat(*GOLD))], LINE)
    if big:                                             # a big golden ticket over the window
        def tick(c):
            o = pick(c.face, GOLD); q = np.abs(c.u-m); o[(c.face == 1) & (q > e*.42) & (q < e*.42+.5) & (np.floor(c.z) % 2 == 0)] = C('#A8622A'); o[(c.face == 1) & (q < e*.25) & (np.abs(c.z-z1-3.7) < 1.1)] = C('#D94E5A'); return o
        sc.add([box(m-e, v1-.1, z1+1.4, m+e, v1+.4, z1+6, tick)], LINE)
        d1 = v1-.8; d0 = d1-2.2
        def door(c):
            o = pick(c.face, TRIM); i = (c.face == 2) & (c.v > d0+.4) & (c.v < d1-.4) & (c.z < z+13); o[i] = C('#2F6E72'); o[i & (c.z > z+7) & (c.z < z+11.5) & (c.v > d0+.8) & (c.v < d1-.8)] = C('#F2C66A'); return o
        sc.add([box(u1-.1, d0, z, u1+.35, d1, z+14, door)], LINE)
    cu, cv, ax, ay = m, (v0+v1)/2, (u1-u0)/2+.7, (v1-v0)/2+.7
    def tiles(c):
        o = pick(c.face, ROOF); r = np.floor((c.z-z-h)/3); a = np.where(c.n[:, 1] > c.n[:, 0], c.u, c.v); f = np.where(c.n[:, 1] > c.n[:, 0], 1, 2); o = pick(f, ROOF)
        lo = (c.z-z-h)-r*3 < 1; o[lo] *= .82; o[~lo & (np.floor(a*2+(r % 2)*2) % 4 == 0)] *= .92; o[~lo & (noise(np.floor((a*2+(r % 2)*2)/4), r, 2) > .8)] = pick(f, P('#FF9478', '#E0665A', '#AC4048'))[~lo & (noise(np.floor((a*2+(r % 2)*2)/4), r, 2) > .8)]; return o
    sc.add([frustum(cu, cv, z+h, ax, ay, .3, .3, rise, tiles)], LINE)
    sc.add([ball(cu, cv, z+h+rise+1, .75 if big else .55, round_(GOLD, (.7, .1)))], LINE)

def ball_tree(sc, u, v, z, s=1.):
    """A clipped ball on a stem, in a white tub."""
    sc.add([frustum(u, v, z, .8*s, .8*s, 1.1*s, 1.1*s, 4*s, flat('#8A6248', '#FFF6E4', '#D0BCB4'))], LINE)
    sc.add([rod((u, v, z+4*s), (u, v, z+8*s), .3, flat('#9C6A44', '#9C6A44', '#74482F'))], LINE)
    sc.add([ball(u, v, z+11*s, 1.55*s, lambda c: roses(c, leaves(c, np.interp(light(c.n), [-.6, 0, .5, .95], [4.4, 3., 1.6, .4])), c.z > 0, 9, .3))], GLINE)

GHOST = ('..##......##..', '.#oo#....#oo#.', '.#opo####opo#.', '.#oooooooooo#.', '#oooooooooooo#', '#oooooooooooo#', '#oooooooooooo#', '#oooooooooooo#', '#oBBooooooBBo#',
         '#ooooommooooo#', '#oooooooooooo#', '#osssssssssso#', '#osssssssssso#', '#osssssssssso#', '#osssssssssso#')
def peek(sc, u, v, top, k, half=1.75):
    """One shy ghost cat with a blush, in the way behind a hedge that is top high: up, look left, look right, down."""
    up = PEEK[k % FRAMES]; e = LOOK[k % FRAMES]
    if not up: return
    col = {'#': '#5C76C4', 'o': '#F4F8FF', 'p': '#FFB4CC', 'B': '#FFB4CC', 'm': '#4A5496', 's': '#CFDEFA'}; im = Image.new('RGBA', (14, 15)); px = im.load()
    for y, r in enumerate(GHOST):
        for x, q in enumerate(r):
            if q != '.': px[x, y] = (*(int(i) for i in C(col[q])), 255)
    for x in (3+e, 9+e):
        for y in (5, 6, 7): px[x, y] = px[x+1-(e > 0), y] = (34, 38, 84, 255)
    x, y = iso.scr(u, v, top-half+up); x, y = int(round(x))-7, int(round(y)); r = np.arange(15)[:, None]+y+.5-iso.CY
    sc.flat(im, x, y, np.broadcast_to((u+v-r)/2, (15, 14)))

# --- the three levels -------------------------------------------------------------------------------
def level_1(k):
    sc = setup(1, 58)
    maze(sc, [-3.7, -1.9, 1.7, 3.7], [-3.7, -1.9, .9, 3.4], ['###', '..#', '..#'], 0, 12, .14)
    house(sc, -3.4, -.3, .8, 3.3, 0, 14, 11, False)
    peek(sc, -1.2, -4.9, 12, k, 1.2)
    return sc

def level_2(k):
    sc = setup(2, 98); pave(sc, 2); us, vs = edges(-7.5, 1.2, 3.4, 3), edges(-7.5, 1.2, 3.4, 2)
    maze(sc, us, vs, ['#######', '###...#', '###.#.#', '....#.#', '###.###'], 2, 10, floor=3)
    green_cat(sc, -5.1, -5.1, 12, .8)
    arch(sc, us[3]-1.2, us[4]+1.2, vs[4], vs[5]+.2, 2, 13.5, 1.4, 7.5)
    house(sc, -7.5, 1.2, -3.1, 5.6, 2, 19, 13)
    ball_tree(sc, 5.9, 5.8, 2, .8)
    peek(sc, us[5]+1.5, vs[3]+1.7, 12, k)
    return sc

def level_3(k):
    sc = setup(3, 158); pave(sc, 3); us, vs = edges(-11.3, 1.4, 3.9, 4), edges(-11.3, 1.4, 3.9, 3)
    maze(sc, us, vs, ['#########', '###...#.#', '###.#.#.#', '....#...#', '#.#######', '......#.#', '#####.###'], 2, 12, floor=4)
    green_cat(sc, -7.7, -7.7, 14, 1.25)
    arch(sc, us[5]-1.4, us[6]+1.4, vs[6], vs[7]+.2, 2, 18, 1.75, 10)
    house(sc, -11.3, 3.7, -5.1, 9.9, 2, 23, 18)
    ball_tree(sc, 9.8, 9.2, 2)
    peek(sc, us[7]+1.6, vs[3]+1.95, 14, k)
    return sc

def picture(n, k):
    sc = (level_1, level_2, level_3)[n-1](k); sc.shadows()
    return Image.fromarray(np.dstack([sc.rgb.clip(0, 255), sc.a*255.]).astype('uint8'), 'RGBA').copy()

if __name__ == '__main__':
    out = sys.argv[1] if len(sys.argv) > 1 else MERGE; os.makedirs(out, exist_ok=True)
    for n in (1, 2, 3):
        fr = [picture(n, k) for k in range(FRAMES)]; w, h = fr[0].size; sheet = Image.new('RGBA', (w*FRAMES, h))
        for k, f in enumerate(fr):
            assert not np.asarray(f)[0, :, 3].any(), f'level {n} sticks out at the top'
            sheet.paste(f, (w*k, 0))
        sheet.save(os.path.join(out, f'maze_{n}.png'), optimize=True)
