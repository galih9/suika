"""Shows the Fruit Farm's three levels on the game's own tiles: python3 tools/fruit_farm_art/preview.py <folder for the pictures>"""
import os, sys
from make_art import MERGE, FRAMES, picture, Image
from PIL import ImageDraw, ImageFont
OUT = sys.argv[1]; os.makedirs(OUT, exist_ok=True)
im = lambda f: Image.open(MERGE+f+'.png').convert('RGBA')
FONT = os.path.join(MERGE, '..', 'fonts', 'Fredoka-Bold.ttf')
FARM = [[picture(n, k) for k in range(FRAMES)] for n in (1, 2, 3)]
LOOP = [0, 1, 2, 3]*3+[4, 5, 6, 7]*3
def island(nx, ny, things, cats, top, labels=()):
    """things: pictures, first tile x, y, tiles wide. cats: row, frames, x, y in tiles, flipped. labels: text, x, y in tiles."""
    w, h = 16*(nx+ny)+24, 8*(nx+ny)+top+22; ox = 16*ny+12; at = lambda x, y: (ox+16*(x-y), top+8*(x+y)); g = im('grass_a'), im('grass_b'); sheet = im('cats'); out = []
    for t, k in enumerate(LOOP):
        s = Image.new('RGBA', (w, h), '#7CCBEA')
        for y in range(ny):
            for x in range(nx): q = at(x, y); s.alpha_composite(g[(x+y) % 2], (q[0]-16, q[1]))
        d = []
        for i, (p, x, y, n) in enumerate(things):
            p = p[(k+4*(i % 2)) % 8 if len(p) > 1 else 0]; q = at(x+n/2, y+n/2); d.append((x+y+n, i, p, (int(q[0]-p.width//2), int(q[1]-p.height+8*n))))
        for i, (r, c, x, y, f) in enumerate(cats):
            c = c[(t//2) % len(c)]; p = sheet.crop((c*24, r*20, c*24+24, r*20+20)); p = p.transpose(0) if f else p; q = at(x, y); d.append((x+y, 99+i, p, (int(q[0]-12), int(q[1]-17))))
        for *_, p, q in sorted(d, key=lambda e: e[:2]): s.alpha_composite(p, q)
        out.append((s, [(a, *at(x, y)) for a, x, y in labels]))
    return out
def save(fr, name, z=4):
    big = []
    for s, labels in fr:
        b = s.resize((s.width*z, s.height*z), 0).convert('RGB'); d = ImageDraw.Draw(b)
        for a, x, y in labels: d.text((x*z, y*z), a, font=ImageFont.truetype(FONT, 34), fill='white', stroke_width=4, stroke_fill='#23406B', anchor='mm')
        big.append(b)
    big[0].save(f'{OUT}/{name}.png'); pal = big[0].quantize(255, dither=0); g = [b.quantize(palette=pal, dither=0) for b in big]
    g[0].save(f'{OUT}/{name}.gif', save_all=True, append_images=g[1:], duration=130, loop=0)
save(island(11, 7, [(FARM[0], 1, 4, 1), (FARM[1], 3, 2, 2), (FARM[2], 7, 1, 3)], [], 70, [('Level 1', 1.95, 5.45), ('Level 2', 5, 5), ('Level 3', 9.6, 5.1)]), 'three_levels')
B = [(FARM[2], 5, 1, 3), (FARM[1], 2, 5, 2), (FARM[0], 6, 6, 1), ([im('orchard')], 2, 1, 2), ([im('fruit_3')], 0, 3, 2), ([im('fruit_1')], 8, 6, 1), ([im('decor_pumpkins')], 0, 7, 1),
     ([im('pine')], 0, 9, 1), ([im('cherry')], 0, 0, 1), ([im('bench')], 5, 9, 1), ([im('lantern')], 9, 5, 1), ([im('bush_1').crop((0, 0, im('bush_1').width//4, im('bush_1').height))], 9, 9, 1)]
save(island(10, 10, B, [(0, (0, 1, 2, 3), 6.1, 5.1, 0), (3, (0, 1, 2, 3), 3.4, 8.2, 0), (4, (10,), 5.6, 8.2, 0), (1, (8, 9), 8.2, 8.4, 1)], 84), 'on_the_island')
