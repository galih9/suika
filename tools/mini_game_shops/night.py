"""python3 -I tools/mini_game_shops/night.py : what shines at night on the Tile Workshop, Camel Stable, Treasure Museum and
Hedge Maze (assets/merge/night/), worked out from their own drawing scripts, and shop_props.png: what the cats there carry
home. Prints the halos for LIGHTS in merge_night.gd. (The Lantern Shop's script writes its own night pictures.)"""
import importlib, os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.dont_write_bytecode = True
for d in ('tile_workshop', 'camel_stable', 'treasure_museum', 'hedge_maze', 'juice_bar', 'desert_empire'): sys.path.insert(0, os.path.join(HERE, '..', d))
import numpy as np
from PIL import Image
from iso import C
MERGE = os.path.join(HERE, '..', '..', 'assets', 'merge')

def mark(sc, before, only=None, but=(), halo=True):
    """What was drawn since `before` (a copy of the colours) shines: these colours only, or all but those."""
    m = (np.abs(sc.rgb-before).sum(-1) > 0) & sc.a & ~sc.line
    near = lambda cols: np.any([np.abs(sc.rgb-C(q)*s).sum(-1) < 4 for q in cols for s in (1, .8, .84, .86)], 0)
    if only: m &= near(only)
    if but: m &= ~near(but)
    if m.any(): sc.nightly.append((m, sc.rgb.copy(), halo))
def wrap(mod, name, when=lambda a, kw: True, **how):
    f = getattr(mod, name)
    def g(sc, *a, **kw):
        if not hasattr(sc, 'nightly'): sc.nightly = []
        before = sc.rgb.copy(); out = f(sc, *a, **kw)
        if when(a, kw): mark(sc, before, **how)
        return out
    setattr(mod, name, g)

W, S, M, Z = (importlib.import_module(n) for n in ('workshop', 'stable', 'museum', 'maze'))
is_window = lambda a, kw: not (kw.get('door') or (len(a) > 6 and a[6] is True))
wrap(W, 'opening', is_window, but=('#FFFDF0', '#FFF6DC', '#E0CDB4')); wrap(W, 'sign'); wrap(W, 'kiln', only=('#FF9A2E', '#FFB23A', '#FF8A26', '#FFE27A'))
wrap(S, 'window', only=('#FFE08A', '#C98A3B')); wrap(S, 'tip')
wrap(M, 'window', only=('#FFE9A0', '#FFCF6A', '#C98A3A')); wrap(M, 'mask')
wrap(Z, 'house', only=('#FFE9A0', '#FFC95E', '#F2C66A')); wrap(Z, 'peek', halo=False)

def night(mod, n, k):
    sc = (mod.level_1, mod.level_2, mod.level_3)[n-1](k); a = np.zeros(sc.a.shape, bool); halos = []
    for m, was, halo in sc.nightly:
        m = m & (np.abs(sc.rgb-was).sum(-1) == 0); a |= m                       # not where something stands in front
        if halo and m.sum() > 5: y, x = np.nonzero(m); halos.append([int(x.mean()), int(y.mean()), int(min(20, 8+max(np.ptp(x), np.ptp(y))/3))])
    return Image.fromarray(np.dstack([(sc.rgb*1.04+4).clip(0, 255)*a[..., None], a*255.]).astype('uint8')), halos

# What the cats hold (at the paws of a 24x20 frame): 3 tiles, 3 toy camels, 3 finds, 3 lanterns, 3 roses, 3 mugs of soda (Midnight Pub, whose night pictures come from its own script).
INK = dict(zip('.#wrgbypotnk', (None, '#4A2036', '#FFF6E4', '#E8384E', '#3FA84A', '#3C6EE0', '#FFD23E', '#FF8FB4', '#F58A1E', '#3CCFBE', '#D9964E', '#8A5A2C')))
TILE = ('#######', '#wwwww#', '#wXwXw#', '#wwYww#', '#wXwXw#', '#wwwww#', '#######')
CAMEL = ('.....##', '..#.#n#', '.#X##n#', '#nXXnn#', '#nnnnn#', '#n#.#n#', '##...##')
FINDS = (('.......', '.#####.', '#rprrr#', '#prrrr#', '.#rrr#.', '..#r#..', '...#...'), ('.##.##.', '..#t#..', '.#ttt#.', '#tytyt#', '#ttytt#', '.#ttt#.', '..###..'), ('..###..', '..#o#..', '.#ooo#.', '#ttttt#', '#ooooo#', '.#ooo#.', '..###..'))
LAMP = ('...#...', '..#y#..', '.#####.', '.#XwX#.', '.#XwX#.', '.#XXX#.', '.#####.')
ROSE = ('..###..', '.#pXp#.', '.#XpX#.', '..#X#..', '...g...', '..gg...', '...g...')
MUG = ('.###...', '#www#..', '#www###', '#XXX#.#', '#XwX###', '#XXX#..', '#####..')
def props():
    F = [[r.replace('X', x).replace('Y', y) for r in TILE] for x, y in ('ry', 'bo', 'pg')]+[[r.replace('X', x) for r in CAMEL] for x in 'rbt']+list(FINDS)+[[r.replace('X', x) for r in LAMP] for x in 'otp']+[[r.replace('X', x) for r in ROSE] for x in 'rwo']+[[r.replace('X', x) for r in MUG] for x in 'bpo']
    im = Image.new('RGBA', (24*len(F), 20))
    for i, rows in enumerate(F):
        for y, r in enumerate(rows):
            for x, q in enumerate(r):
                if q != '.': im.putpixel((24*i+15+x, 9+y), (*(int(v) for v in C(INK[q])), 255))
    return im

if __name__ == '__main__':
    props().save(os.path.join(MERGE, 'shop_props.png'))
    for mod, name in ((W, 'tiles'), (S, 'camel'), (M, 'museum'), (Z, 'maze')):
        for n in (1, 2, 3):
            fr = [night(mod, n, k) for k in range(12)]; w, h = fr[0][0].size; s = Image.new('RGBA', (w*12, h))
            for k, f in enumerate(fr): s.paste(f[0], (w*k, 0))
            assert s.size == Image.open(os.path.join(MERGE, f'{name}_{n}.png')).size
            s.save(os.path.join(MERGE, 'night', f'{name}_{n}.png'), optimize=True); print(name, n, fr[0][1])
