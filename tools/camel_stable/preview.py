"""Shows the Camel Stable's three levels on the game's own tiles: python3 tools/camel_stable/preview.py <folder for the pictures>"""
import os, sys
from stable import MERGE, FRAMES, sheet, Image
from PIL import ImageDraw, ImageFont
OUT = sys.argv[1]; os.makedirs(OUT, exist_ok=True)
im = lambda f: Image.open(MERGE+f+'.png').convert('RGBA')
FONT = os.path.join(MERGE, '..', 'fonts', 'Fredoka-Bold.ttf'); CATS = im('cats')
def cut(s, n): w = s.width//n; return [s.crop((w*k, 0, w*k+w, s.height)) for k in range(n)]
def cat(row, col, flip): p = CATS.crop((col*24, row*20, col*24+24, row*20+20)); return p.transpose(0) if flip else p
def island(nx, ny, things, cats, top, labels=(), sand=lambda x, y: False):
    w, h = 16*(nx+ny)+24, 8*(nx+ny)+top+22; ox = 16*ny+12; at = lambda x, y: (ox+16*(x-y), top+8*(x+y)); g = [im('grass_a'), im('grass_b')]; e = cut(im('land_desert'), 4); out = []
    for k in range(FRAMES):
        s = Image.new('RGBA', (w, h), '#7CCBEA')
        for y in range(ny):
            for x in range(nx): q = at(x, y); s.alpha_composite((e if sand(x, y) else g)[(x+y) % 2], (q[0]-16, q[1]))
        d = []
        for i, (p, x, y, n) in enumerate(things): p = p[k % len(p)] if isinstance(p, list) else p; q = at(x+n/2, y+n/2); d.append((x+y+n, i, p, (int(q[0]-p.width//2), int(q[1]-p.height+8*n))))
        for i, (r, c, x, y, f) in enumerate(cats): q = at(x, y); d.append((x+y, 99+i, cat(r, c[(k//3) % len(c)], f), (int(q[0]-12), int(q[1]-17))))
        for *_, p, q in sorted(d, key=lambda t: t[:2]): s.alpha_composite(p, q)
        out.append((s, [(a, *at(x, y)) for a, x, y in labels]))
    return out
def save(fr, name, z=4):
    big = []
    for s, labels in fr:
        b = s.resize((s.width*z, s.height*z), 0).convert('RGB'); d = ImageDraw.Draw(b)
        for a, x, y in labels: d.text((x*z, y*z), a, font=ImageFont.truetype(FONT, 34), fill='white', stroke_width=4, stroke_fill='#23406B', anchor='mm')
        big.append(b)
    big[0].save(f'{OUT}/{name}.png'); pal = big[0].quantize(255, dither=0); g = [b.quantize(palette=pal, dither=0) for b in big]
    g[0].save(f'{OUT}/{name}.gif', save_all=True, append_images=g[1:], duration=220, loop=0)
S = [cut(sheet(n), FRAMES) for n in (1, 2, 3)]
save(island(11, 7, [(S[0], 1, 4, 1), (S[1], 3, 2, 2), (S[2], 7, 1, 3)], [], 72, [('Level 1', 2.5, 6.0), ('Level 2', 5.1, 5.1), ('Level 3', 9.7, 5.2)]), 'three_levels')
coco = cut(im('coconut_3'), 12)[0]
save(island(11, 11, [(S[2], 5, 1, 3), (S[1], 1, 6, 2), (S[0], 6, 7, 1), (coco, 1, 1, 3), (im('pine'), 0, 10, 1), (im('fruit_1'), 9, 8, 1), (im('bench'), 8, 9, 1)],
    [(1, (0, 1, 2, 3), 8.6, 6.4, 0), (2, (0, 1, 2, 3), 2.4, 9.4, 0), (4, (8, 9), 9.6, 5.6, 1)], 100, sand=lambda x, y: x >= 4 and y <= 8), 'on_the_island')
