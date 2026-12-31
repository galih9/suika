"""Shows the Hedge Maze's three levels on the game's own tiles, with its cats: python3 tools/hedge_maze/preview.py <folder for the pictures>"""
import os, sys
sys.dont_write_bytecode = True
from maze import MERGE, FRAMES, SPOTS, picture, Image
from PIL import ImageDraw, ImageFont
OUT = sys.argv[1]; os.makedirs(OUT, exist_ok=True)
im = lambda f: Image.open(MERGE+f+'.png').convert('RGBA')
FONT = os.path.join(MERGE, '..', 'fonts', 'Fredoka-Bold.ttf'); CATS = im('cats')
def cat(row, col, flip=False):
    p = CATS.crop((col*24, row*20, col*24+24, row*20+20)); return p.transpose(0) if flip else p
MAZE = [[picture(n, k) for k in range(FRAMES)] for n in (1, 2, 3)]
def island(nx, ny, things, cats, top, labels=(), grave=False):
    w, h = 16*(nx+ny)+24, 8*(nx+ny)+top+22; ox = 16*ny+12; at = lambda x, y: (ox+16*(x-y), top+8*(x+y)); out = []
    g = [im('land_grave').crop((c*32, 0, c*32+32, 28)) for c in range(4)] if grave else [im('grass_a'), im('grass_b')]
    for k in range(FRAMES):
        s = Image.new('RGBA', (w, h), '#7CCBEA'); d = []
        for y in range(ny):
            for x in range(nx): q = at(x, y); s.alpha_composite(g[(x+y) % 2 if not grave or (x*7+y*5+x*y) % 11 else 2+x % 2], (q[0]-16, q[1]))
        for i, (p, x, y, n) in enumerate(things):
            q = at(x+n/2, y+n/2); lv = p if isinstance(p, int) else 0; p = MAZE[p-1][k] if lv else p
            d.append((x+y+n, i, p, (int(q[0]-p.width//2), int(q[1]-p.height+8*n))))
            for j, (u, v, z, f) in enumerate(SPOTS.get(lv, ())):
                c = cat(((4,), (0,), (2, 3))[lv-1][j], 10, f); a, b = q[0]+2*(u-v), q[1]+u+v-z; d.append((x+y+n+.01, 50+j, c, (int(a-12), int(b-17))))
        for i, (r, c, x, y, f) in enumerate(cats): q = at(x, y); d.append((x+y, 99+i, cat(r, c[(k//2) % len(c)], f), (int(q[0]-12), int(q[1]-17))))
        for *_, p, q in sorted(d, key=lambda e: e[:2]): s.alpha_composite(p, (max(q[0], 0), max(q[1], 0)))
        out.append((s, [(a, *at(x, y)) for a, x, y in labels]))
    return out
def save(fr, name, z=4):
    big = []
    for s, labels in fr:
        b = s.resize((s.width*z, s.height*z), 0).convert('RGB'); d = ImageDraw.Draw(b)
        for a, x, y in labels: d.text((x*z, y*z), a, font=ImageFont.truetype(FONT, 34), fill='white', stroke_width=4, stroke_fill='#23406B', anchor='mm')
        big.append(b)
    big[4].save(f'{OUT}/{name}.png'); pal = big[4].quantize(255, dither=0); g = [b.quantize(palette=pal, dither=0) for b in big]
    g[0].save(f'{OUT}/{name}.gif', save_all=True, append_images=g[1:], duration=[700, 110, 110, 260, 420, 420, 260, 420, 420, 260, 110, 110], loop=0)
HEDGE = im('hedge').crop((0, 0, 32, 40))
save(island(11, 7, [(1, 1, 4, 1), (2, 3, 2, 2), (3, 7, 1, 3)], [], 84, [('Level 1', 2.5, 6.0), ('Level 2', 5.1, 5.1), ('Level 3', 9.7, 5.2)]), 'three_levels')
B = [(3, 5, 1, 3), (2, 1, 5, 2), (1, 6, 7, 1), (im('decor_crypt'), 1, 1, 2), (im('lantern_shop_3').crop((0, 0, 96, 170)), 1, 8, 3), (HEDGE, 8, 5, 1), (HEDGE, 9, 6, 1), (im('decor_dead_tree'), 0, 0, 1), (im('decor_tombstone'), 9, 9, 1), (im('decor_pumpkins'), 4, 5, 1)]
save(island(11, 11, B, [(1, (0, 1, 2, 3), 5.4, 5.6, 0), (2, (0, 1, 2, 3), 6., 9.6, 0)], 92, grave=True), 'on_grave_land')
