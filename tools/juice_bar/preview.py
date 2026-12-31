"""Shows the Juice Bar's three levels on the game's own tiles, with its guests: python3 tools/juice_bar/preview.py <folder for the pictures>"""
import os, sys
from bar import MERGE, FRAMES, SPOTS, picture, Image
from PIL import ImageDraw, ImageFont
OUT = sys.argv[1]; os.makedirs(OUT, exist_ok=True)
im = lambda f: Image.open(MERGE+f+'.png').convert('RGBA')
FONT = os.path.join(MERGE, '..', 'fonts', 'Fredoka-Bold.ttf')
CATS = im('cats')
SIT, DRINK = 10, 11
def cat(row, col, flip=False, shadow=True):
    p = CATS.crop((col*24, row*20, col*24+24, row*20+20))
    if not shadow: p.putalpha(p.getchannel('A').point(lambda a: a if a > 249 else 0))
    return p.transpose(0) if flip else p
def level(n):
    """The sheet's frames with the guests on their stools; they sip in turn."""
    out = []
    for k in range(FRAMES):
        p = picture(n, k); w, h = p.size
        for i, (u, v, z, f) in enumerate(SPOTS[n]):
            c = cat(((3,), (4,), (0, 3))[n-1][i], DRINK if (k+3*i) % 8 >= 4 else SIT, f, z == 0); b = c.getchannel('A').point(lambda a: 255*(a > 249)).getbbox()
            x, y = w//2+2*(u-v), h-8*n+u+v-z
            if z == 0: big = Image.new('RGBA', (w+32, h+16)); big.paste(p, (16, 0)); big.alpha_composite(c, (int(x+16-12), int(y-b[3]))); p = big; continue
            p.alpha_composite(c, (int(x-12), int(y-b[3]+1)))
        out.append((p, 16 if p.height > h else 0))
    return out
def island(nx, ny, things, cats, top, labels=()):
    w, h = 16*(nx+ny)+24, 8*(nx+ny)+top+22; ox = 16*ny+12; at = lambda x, y: (ox+16*(x-y), top+8*(x+y)); g = im('grass_a'), im('grass_b'); out = []
    for k in range(FRAMES*2):
        s = Image.new('RGBA', (w, h), '#7CCBEA')
        for y in range(ny):
            for x in range(nx): q = at(x, y); s.alpha_composite(g[(x+y) % 2], (q[0]-16, q[1]))
        d = []
        for i, (p, x, y, n) in enumerate(things):
            p, low = p[(k//2 if len(p) == 1 else k) % len(p)] if isinstance(p, list) else (p, 0); q = at(x+n/2, y+n/2); d.append((x+y+n, i, p, (int(q[0]-p.width//2), int(q[1]-p.height+low+8*n))))
        for i, (r, c, x, y, f) in enumerate(cats): q = at(x, y); d.append((x+y, 99+i, cat(r, c[(k//2) % len(c)], f), (int(q[0]-12), int(q[1]-17))))
        for *_, p, q in sorted(d, key=lambda e: e[:2]): s.alpha_composite(p, q)
        out.append((s, [(a, *at(x, y)) for a, x, y in labels]))
    return out
def save(fr, name, z=4):
    big = []
    for s, labels in fr:
        b = s.resize((s.width*z, s.height*z), 0).convert('RGB'); d = ImageDraw.Draw(b)
        for a, x, y in labels: d.text((x*z, y*z), a, font=ImageFont.truetype(FONT, 34), fill='white', stroke_width=4, stroke_fill='#23406B', anchor='mm')
        big.append(b)
    big[3].save(f'{OUT}/{name}.png'); pal = big[3].quantize(255, dither=0); g = [b.quantize(palette=pal, dither=0) for b in big]
    g[0].save(f'{OUT}/{name}.gif', save_all=True, append_images=g[1:], duration=140, loop=0)
BAR = [level(n) for n in (1, 2, 3)]
save(island(11, 7, [(BAR[0], 1, 4, 1), (BAR[1], 3, 2, 2), (BAR[2], 7, 1, 3)], [], 82, [('Level 1', 2.5, 6.0), ('Level 2', 5.1, 5.1), ('Level 3', 9.7, 5.2)]), 'three_levels')
B = [(BAR[2], 5, 1, 3), (BAR[1], 1, 5, 2), (BAR[0], 6, 7, 1), (im('juice_6'), 1, 1, 2), (im('juice_3'), 3, 9, 1), (im('cherry'), 0, 0, 1), (im('pine'), 0, 9, 1), (im('fruit_1'), 9, 5, 1), (im('bench'), 8, 8, 1), (im('lantern'), 4, 5, 1)]
save(island(10, 10, B, [(1, (0, 1, 2, 3), 5.2, 5.8, 0), (2, (0, 1, 2, 3), 1.7, 8.4, 0), (4, (8, 9), 9.4, 7.4, 1)], 96), 'on_the_island')
