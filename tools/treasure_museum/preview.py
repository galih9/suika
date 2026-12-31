"""Shows the Treasure Museum's three levels on the game's own tiles: python3 tools/treasure_museum/preview.py <folder for the pictures>"""
import os, sys
from museum import MERGE, FRAMES, TIMES, sheet, Image
from PIL import ImageDraw, ImageFont
OUT = sys.argv[1]; os.makedirs(OUT, exist_ok=True)
im = lambda f: Image.open(MERGE+f+'.png').convert('RGBA')
FONT = os.path.join(MERGE, '..', 'fonts', 'Fredoka-Bold.ttf'); CATS = im('cats')
def cut(s, n): w = s.width//n; return [s.crop((w*k, 0, w*k+w, s.height)) for k in range(n)]
def cat(row, col, flip): p = CATS.crop((col*24, row*20, col*24+24, row*20+20)); return p.transpose(0) if flip else p
def island(nx, ny, things, cats, top, labels=(), tiles=('grass_a', 'grass_b')):
    w, h = 16*(nx+ny)+24, 8*(nx+ny)+top+22; ox = 16*ny+12; at = lambda x, y: (ox+16*(x-y), top+8*(x+y)); g = [im(t) for t in tiles]; out = []
    for k in range(FRAMES):
        s = Image.new('RGBA', (w, h), '#7CCBEA')
        for y in range(ny):
            for x in range(nx): q = at(x, y); s.alpha_composite(g[(x+y) % 2], (q[0]-16, q[1]))
        d = []
        for i, (p, x, y, n) in enumerate(things): p = p[k % len(p)] if isinstance(p, list) else p; q = at(x+n/2, y+n/2); d.append((x+y+n, i, p, (int(q[0]-p.width//2), int(q[1]-p.height+8*n))))
        for i, (r, c, x, y, f) in enumerate(cats): q = at(x, y); d.append((x+y, 99+i, cat(r, c[(k//3) % len(c)], f), (int(q[0]-12), int(q[1]-17))))
        for *_, p, q in sorted(d, key=lambda e: e[:2]): s.alpha_composite(p, q)
        out.append((s, [(a, *at(x, y)) for a, x, y in labels]))
    return out
def save(fr, name, z=4):
    big = []
    for s, labels in fr:
        b = s.resize((s.width*z, s.height*z), 0).convert('RGB'); d = ImageDraw.Draw(b)
        for a, x, y in labels: d.text((x*z, y*z), a, font=ImageFont.truetype(FONT, 34), fill='white', stroke_width=4, stroke_fill='#23406B', anchor='mm')
        big.append(b)
    big[10].save(f'{OUT}/{name}.png'); pal = big[10].quantize(255, dither=0); g = [b.quantize(palette=pal, dither=0) for b in big]
    g[0].save(f'{OUT}/{name}.gif', save_all=True, append_images=g[1:], duration=TIMES, loop=0)
S = [cut(sheet(n), FRAMES) for n in (1, 2, 3)]
SAND = ('sand0', 'sand1'); T = im('land_desert'); G = im
im = lambda f: T.crop((32*int(f[4]), 0, 32*int(f[4])+32, 28)) if f in SAND else G(f)
save(island(11, 7, [(S[0], 1, 4, 1), (S[1], 3, 2, 2), (S[2], 7, 1, 3)], [], 62, [('Level 1', 2.5, 6.0), ('Level 2', 5.1, 5.1), ('Level 3', 9.7, 5.2)], SAND), 'three_levels')
P = [(S[2], 5, 1, 3), (S[1], 1, 5, 2), (S[0], 6, 7, 1), (G('fruit_1'), 9, 5, 1), (G('bench'), 8, 8, 1), (G('lantern'), 4, 5, 1), (G('pine'), 0, 9, 1), (G('cherry'), 9, 0, 1), (G('fruit_3'), 3, 9, 1), (cut(G('coconut_3'), 12)[1], 1, 1, 3)]
save(island(10, 10, P, [(1, (0, 1, 2, 3), 5.2, 5.8, 0), (2, (0, 1, 2, 3), 1.7, 8.4, 0), (4, (8, 9), 9.4, 7.4, 1)], 84), 'on_the_island')
