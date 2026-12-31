"""Shows the Cheese Shop's three levels on the game's own tiles: python3 tools/cheese_art/preview.py <folder for the pictures>"""
import os, sys
from PIL import Image
A = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'assets', 'merge', '')
load = lambda n: Image.open(A+n+'.png').convert('RGBA')
W, H, OX, OY = 300, 236, 150, 84
def at(u, v): return OX+16*(u-v), OY+8*(u+v)          # The middle of tile (u, v).
def frame(im, n, k): w = im.width//n; return im.crop((w*k, 0, w*k+w, im.height))
CAT = lambda row, col: load('cats').crop((24*col, 20*row, 24*col+24, 20*row+20))
def item(name, u, v, tiles, n=1, k=0): return (u, v, tiles, frame(load(name), n, k))
def scene(rat):
    """rat: the frame of each level's rats."""
    im = Image.new('RGBA', (W, H), '#8FD3F0'); g = [load('grass_a'), load('grass_b')]
    for s in range(15):
        for u in range(8):
            v = s-u
            if 0 <= v < 8: x, y = at(u, v); im.alpha_composite(g[(u+v) % 2], (x-16, y-8))
    things = [item('cheese_1', 0, 5, 1, 4, rat[0]), item('cheese_2', 2, 3, 2, 4, rat[1]), item('cheese_3', 5, 1, 2, 4, rat[2]),
              item('bakery', 0, 0, 2), item('fruit_1', 7, 4, 1), item('bench', 1, 7, 1), item('bush_1', 7, 7, 1, 4, 0)]
    things += [(5, 5, 0, CAT(0, 11)), (2, 6, 0, CAT(1, 9)), (6, 4, 0, CAT(2, 0)), (3, 7, 0, CAT(3, 9))]
    def depth(t): n = max(t[2], 1); return t[0]+t[1]+(n-1)
    for u, v, n, p in sorted(things, key=depth):
        n_ = max(n, 1); x, y = at(u+(n_-1)/2, v+(n_-1)/2); x, y = int(x), int(y)
        im.alpha_composite(p, (x-p.width//2, y+(8*n_ if n else 4)-p.height))
    return im
def levels():
    """The three side by side, each on its own patch of grass."""
    im = Image.new('RGBA', (300, 150), '#8FD3F0'); g = [load('grass_a'), load('grass_b')]
    for (cx, cy, m), name, n in (((50, 112, 2), 'cheese_1', 1), ((138, 104, 3), 'cheese_2', 2), ((240, 104, 3), 'cheese_3', 2)):
        off = 0 if n == 2 else .5
        for u in range(m):
            for v in range(m): im.alpha_composite(g[(u+v) % 2], (int(cx+16*(u-v))-16, int(cy+8*(u+v-m+1))-8))
        p = frame(load(name), 4, 2); im.alpha_composite(p, (cx-p.width//2, cy+8*n-p.height+(0)))
    return im
if __name__ == '__main__':
    out = sys.argv[1]; big = lambda i, k: i.resize((i.width*k, i.height*k), 0).convert('RGB')
    big(scene((2, 2, 2)), 4).save(os.path.join(out, 'cheese_shop_on_island.png'))
    big(levels(), 5).save(os.path.join(out, 'cheese_shop_levels.png'))
    LOOP = [0]*6+[1]+[2]*7+[3]+[2]*6+[3]+[2]*3+[1]+[0]*4          # 0.12 s each
    fr = [big(scene((LOOP[i], LOOP[(i+11) % len(LOOP)], LOOP[(i+20) % len(LOOP)])), 3) for i in range(len(LOOP))]
    pal = fr[2].quantize(255); fr = [f.quantize(palette=pal, dither=0) for f in fr]
    fr[0].save(os.path.join(out, 'cheese_shop_rats.gif'), save_all=True, append_images=fr[1:], duration=120, loop=0)
