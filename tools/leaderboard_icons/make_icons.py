"""Draws the leaderboard icons from the game's own sprites. Run: make_icons.py <assets folder> <output folder>"""
import sys, math, os
from PIL import Image, ImageDraw, ImageFont
A, OUT = sys.argv[1], sys.argv[2]
DARK = (47, 34, 58, 255)
_c = {}

def sheet(p):
    if p not in _c: _c[p] = Image.open(f'{A}/{p}.png').convert('RGBA')
    return _c[p]

def cell(p, w, h, c=0, r=0, trim=True):
    im = sheet(p).crop((c*w, r*h, c*w+w, r*h+h))
    return im.crop(im.getbbox()) if trim else im

def face(i):
    """One of the 15 smiling fruits, which stand side by side in their sheet."""
    s = sheet('suika_fruits_spritesheet'); a = s.getchannel('A').load(); runs = []; on = False
    for x in range(s.width+1):
        full = x < s.width and any(a[x, y] for y in range(s.height))
        if full and not on: x0 = x
        if on and not full: runs.append((x0, x))
        on = full
    im = s.crop((runs[i][0], 0, runs[i][1], s.height)); return im.crop(im.getbbox())

class Icon:
    def __init__(s, g, c1, c2=None, rays=True, mid=None):
        s.g = g; s.bg = Image.new('RGBA', (g, g), c1); s.fg = Image.new('RGBA', (g, g)); s.top = Image.new('RGBA', (g, g))
        if c2 and rays:
            cx, cy = mid or (g/2, g/2); col = Image.new('RGBA', (1, 1), c2).getpixel((0, 0))
            for y in range(g):
                for x in range(g):
                    if int((math.atan2(y+.5-cy, x+.5-cx)/math.tau*24) % 24) % 2: s.bg.putpixel((x, y), col)
    def put(s, im, cx, cy, layer='fg', flip=False, rot=0):
        if flip: im = im.transpose(Image.FLIP_LEFT_RIGHT)
        if rot: im = im.rotate(rot, 0, expand=True)
        L = getattr(s, layer); t = Image.new('RGBA', L.size); t.paste(im, (round(cx-im.width/2), round(cy-im.height/2))); L.alpha_composite(t)
    def d(s, layer='fg'): return ImageDraw.Draw(getattr(s, layer))
    def px(s, x, y, rows, pal, layer='top'):
        L = getattr(s, layer)
        for j, r in enumerate(rows):
            for i, ch in enumerate(r):
                if ch in pal and 0 <= x+i < s.g and 0 <= y+j < s.g: L.putpixel((x+i, y+j), pal[ch])
    def spark(s, x, y, r=3, col=(255, 255, 255, 255)):
        d = s.d('top'); d.line((x-r, y, x+r, y), fill=col); d.line((x, y-r, x, y+r), fill=col)
        if r > 2: d.rectangle((x-1, y-1, x+1, y+1), fill=col)
    def save(s, name, edge=(255, 255, 255, 255)):
        im = s.bg.copy()
        if edge:  # Everything in front gets the same white sticker edge.
            a = s.fg.getchannel('A').point(lambda v: 255 if v > 90 else 0); e = Image.new('L', a.size)
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                t = Image.new('L', a.size); t.paste(a, (dx, dy)); e = Image.composite(Image.new('L', a.size, 255), e, t)
            im.paste(Image.new('RGBA', a.size, edge), (0, 0), e)
        im.alpha_composite(s.fg); im.alpha_composite(s.top)
        k = -(-512//s.g); im = im.resize((s.g*k,)*2, 0); o = (im.width-512)//2
        im.crop((o, o, o+512, o+512)).convert('RGB').save(f'{OUT}/{name}.png')

BOLT = ['...XX', '..XX.', '.XX..', 'XXXXX', '..XX.', '.XX..', 'XX...', 'X....']
Y = {'X': (255, 226, 74, 255)}

# 1. Fruit Drop: an orange falls into the jar, right onto another one.
i = Icon(64, '#8fdcff', '#7bd0f8')
d = i.d('bg'); d.rectangle((5, 20, 58, 61), fill='#fff6e0'); d.rectangle((2, 16, 5, 63), fill='white'); d.rectangle((58, 16, 61, 63), fill='white'); d.rectangle((2, 60, 61, 63), fill='white')
d.rectangle((1, 16, 1, 63), fill='#5fa9d6'); d.rectangle((62, 16, 62, 63), fill='#5fa9d6'); d.line([(6, 20), (6, 59), (57, 59), (57, 20)], fill='#5fa9d6')
i.put(face(8), 42, 43); i.put(face(6), 17, 48); i.put(face(6), 18, 21)
d = i.d('top')
for x, h in ((10, 5), (18, 7), (26, 5)): d.line((x, 1, x, h-1), fill='white')
for x, y in ((4, 35), (32, 34)): i.spark(x+1, y, 2, (255, 190, 40, 255))
i.save('fruit-drop')

# 2. Frenzy: a fruit on fire, with a bomb and lightning.
i = Icon(64, '#d8307c', '#c02068', mid=(32, 40))
f = i.d('fg')
for c, pts in (('#ff5a28', [(5, 63), (3, 42), (9, 28), (13, 37), (17, 14), (25, 24), (32, 2), (39, 23), (47, 12), (50, 34), (57, 27), (61, 44), (59, 63)]),
               ('#ffb52e', [(9, 63), (9, 46), (14, 40), (18, 26), (25, 32), (32, 13), (39, 31), (46, 24), (50, 42), (55, 42), (55, 63)])): f.polygon(pts, fill=c)
i.put(face(11), 31, 43)
k = Icon(64, '#000'); k.put(cell('basket/bomb', 24, 24, 0), 51, 51); a = k.fg.getchannel('A')
for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)): i.top.paste((255, 255, 255, 255), (dx, dy), a)
i.top.alpha_composite(k.fg); i.px(3, 5, BOLT, Y); i.px(55, 4, BOLT, Y); i.px(3, 50, BOLT, Y)
i.save('frenzy')

# 3. Slash: a watermelon cut in two by one swipe.
i = Icon(64, '#ffb347', '#ffa62e')
def half(side):
    k = 4; m = Image.new('RGBA', (56, 56)); d = ImageDraw.Draw(m); r = 21; c = 28
    for y in range(56):
        for x in range(56):
            q = math.hypot(x-c, y-c)
            if y >= c and q <= r: m.putpixel((x, y), DARK if q > r-1.2 else ((36, 122, 56, 255) if int((x-c)/(1.2+math.sqrt(max(r*r-(y-c)**2, 0))/9)+20) % 3 == 0 else (72, 180, 76, 255)))
    for rx, ry, col in ((21, 8, DARK), (20, 7, (190, 236, 150, 255)), (18, 6, (255, 92, 104, 255)), (15, 3, (255, 122, 128, 255))): d.ellipse((c-rx, c-ry, c+rx, c+ry), fill=col)
    for x, y in ((-12, 0), (-6, 3), (-4, -3), (3, 1), (8, -3), (11, 2)): d.rectangle((c+x, c+y, c+x, c+y+1), fill=DARK)
    return m
low = half(0); up = half(0).transpose(Image.FLIP_TOP_BOTTOM)
i.put(low.rotate(24, 0, expand=True), 39, 41); 
top = Image.new('RGBA', (56, 56)); dd = ImageDraw.Draw(top); c = 28
for y in range(56):
    for x in range(56):
        q = math.hypot(x-c, y-c)
        if y <= c+8 and (y <= c or ((x-c)/21)**2+((y-c)/8)**2 <= 1) and q <= 21.5: top.putpixel((x, y), DARK if q > 19.8 or (y > c and ((x-c)/20)**2+((y-c)/7)**2 > 1) else ((36, 122, 56, 255) if int((x-c)/(1.2+math.sqrt(max(441-(min(y, c)-c)**2, 0))/9)+20) % 3 == 0 else (72, 180, 76, 255)))
i.put(top.rotate(24, 0, expand=True), 24, 19)
t = i.d('top'); t.polygon([(0, 47), (30, 32), (63, 12), (34, 36)], fill='white'); t.line((4, 47, 34, 35), fill='#8fe3ff')
for x, y in ((8, 38), (5, 55), (13, 57), (56, 21), (59, 33), (52, 10), (47, 5)): t.rectangle((x, y, x+1, y+1), fill='#ff4d5e')
i.save('slash')

# 4. Skewer Sizzle: three alike on the grill.
i = Icon(64, '#5a2a22')
g = sheet('skewer/grill_pot'); i.bg.alpha_composite(g.crop((4, 0, 68, 62)).resize((64, 62), 0), (0, 2)); i.d('bg').rectangle((0, 0, 63, 2), fill='#4a5160')
for x, y in ((14, 34), (32, 34), (50, 30)): i.put(cell('skewer/skewers', 16, 56, 1), x, y)
t = i.d('top')
i.spark(60, 6, 3, (255, 236, 130, 255)); i.spark(23, 7, 2, (255, 236, 130, 255)); i.spark(5, 9, 2, (255, 236, 130, 255))
i.save('skewer-sizzle')

# 5. Juice Jumble: swapping two fruits makes a row of three.
i = Icon(64, '#6b3d22')
d = i.d('bg')
for r in range(3):
    for q in range(3):
        x, y = q*21+1, r*21+1; d.rectangle((x, y, x+19, y+19), fill='#ffe07a' if r == 1 else '#ffedc4' if (r+q) % 2 else '#f9dfa6')
grid = [[0, 9, 12], [2, 2, 2], [12, 0, 9]]
for r in range(3):
    for q in range(3): i.put(cell('match3/fruits', 24, 24, grid[r][q]), q*21+11, r*21+11+(-3 if (r, q) == (1, 1) else 3 if (r, q) == (0, 1) else 0)*0, 'fg' if r == 1 else 'top')
for x, y in ((21, 23), (42, 41), (42, 23), (21, 41), (2, 23), (61, 41)): i.spark(x, y, 2)
i.save('juice-jumble')

# 6. Fruit Basket: the cat runs under the falling fruit.
i = Icon(64, '#a9ecff', '#97e2fb', mid=(32, 60))
i.d('bg').rectangle((0, 58, 63, 63), fill='#6cc65a')
i.put(cell('match3/fruits', 24, 24, 8), 32, 17); i.put(cell('basket/catcher', 48, 56, 6), 32, 40)
i.put(cell('match3/fruits', 24, 24, 9), 11, 10); i.put(cell('match3/fruits', 24, 24, 2), 53, 9)
t = i.d('top')
for x in (29, 35): t.line((x, 1, x, 4), fill='white')
i.save('fruit-basket')

# 7. Cake Stack: the next layer slides in over the cake.
i = Icon(64, '#ffd3e6', '#ffc4dc')
i.d('bg').rectangle((0, 58, 63, 63), fill='#ff8fb0')
def layer(k, w):
    im = sheet('cake/layers').crop((36-w//2, k*16, 36+w//2, k*16+16)); ImageDraw.Draw(im).rectangle((0, 0, im.width-1, 15), outline=DARK); return im
for k, w, x, y in ((4, 50, 32, 53), (0, 46, 32, 38)): i.put(layer(k, w), x, y)
i.put(layer(2, 44), 43, 16)
t = i.d('top')
for y, x in ((11, 7), (16, 3), (21, 9)): t.line((x, y, 17, y), fill='white'); t.line((x, y+1, 17, y+1), fill='#f58fb4')
i.save('cake-stack')

# 8. Cafe Rush: a cat gets the drink it ordered.
i = Icon(64, '#a8e6cf', '#98dcc2', mid=(26, 30))
i.put(cell('cafe/guests', 48, 48, 4), 23, 32)
d = i.d('top'); d.rectangle((0, 54, 63, 63), fill='#b97a45'); d.rectangle((0, 54, 63, 55), fill='#f0c48a'); d.rectangle((0, 56, 63, 56), fill='#7a4a2a')
k = Icon(64, '#000'); k.put(cell('cafe/dishes', 32, 32, 1), 51, 42)
a = k.fg.getchannel('A')
for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)): i.top.paste((255, 255, 255, 255), (dx, dy), a)
i.top.alpha_composite(k.fg)
i.put(cell('festival/fx', 24, 24, 1), 50, 13, 'fg')
i.save('cafe-rush')

# 9. Banana Boat Dash: past the rocks.
i = Icon(64, '#3f9fdc')
d = i.d('bg')
for x, y in ((4, 8), (44, 5), (54, 38), (3, 40), (40, 58), (10, 58), (24, 3)): d.line((x, y, x+6, y), fill='#7cc8f0'); d.line((x+2, y+1, x+8, y+1), fill='#7cc8f0')
i.put(cell('boat/rocks', 48, 40, 0, 1), 52, 16, 'bg'); i.put(cell('boat/rocks', 48, 40, 0, 2), 2, 14, 'bg')
i.put(cell('boat/boats', 40, 64, 4), 30, 35, 'fg', rot=0)
t = i.d('top')
for x in (7, 12, 49, 54): t.line((x, 44+abs(x-30)//4, x, 58), fill='white')
i.save('banana-boat-dash')

# 10. Dance Floor: tiles of one colour, connected, and a dancing cat.
i = Icon(74, '#2c1748')
col = [[0, 0, 0], [2, 1, 0], [3, 2, 0]]
for r in range(3):
    for q in range(3): i.put(cell('festival/tiles', 24, 24, 0, col[r][q]), q*25+12, r*25+12, 'bg')
d = i.d('bg'); path = [(12, 9), (37, 9), (65, 9), (65, 37), (65, 65)]
d.line(path, fill='white', width=3)
for x, y in path: d.rectangle((x-3, y-3, x+3, y+3), fill='white')
i.put(cell('festival/cats', 64, 72, 5), 30, 44)
i.save('dance-floor')

# 11. DJ Cats: beats fall down the lanes and a paw hits the pad.
i = Icon(74, '#33205c')
d = i.d('bg'); d.rectangle((0, 0, 36, 73), fill='#6a2a66'); d.rectangle((37, 0, 73, 73), fill='#27478c'); d.rectangle((36, 0, 37, 73), fill='#ffcf4a')
d.rectangle((0, 47, 73, 73), fill='#2a1b40'); d.rectangle((0, 47, 73, 48), fill='#ffcf4a')
for x, y, r in ((18, 12, 0), (56, 35, 1)):
    b = cell('festival/beats', 40, 32, 0, r); i.put(b.crop((2, 0, b.width-2, b.height)), x, y, 'fg')
i.put(cell('festival/pads', 40, 24, 2, 0), 18, 60, 'fg'); i.put(cell('festival/pads', 40, 24, 0, 1), 56, 60, 'fg')
paw = cell('festival/paws', 32, 80, 0, 0); i.put(paw.crop((0, 0, paw.width, 34)), 18, 58, 'top')
t = i.d('top')
for a, b in (((5, 48), (1, 43)), ((31, 48), (35, 43)), ((18, 38), (18, 32)), ((10, 41), (8, 36)), ((26, 41), (28, 36))): t.line((*a, *b), fill='white', width=2)
i.put(cell('festival/fx', 24, 24, 3), 56, 12, 'fg')
i.save('dj-cats')

# 12. Cat Band: a rocker, and the notes to catch.
i = Icon(74, '#7a3cc8', '#6c30b8', mid=(36, 28))
i.put(cell('festival/band', 96, 80, 1), 37, 31)
for q in range(3): i.put(cell('festival/notes', 40, 28, 2, q), 11+q*26, 67, 'fg')
i.put(cell('festival/fx', 24, 24, 3), 8, 24, 'fg'); i.put(cell('festival/fx', 24, 24, 2), 65, 13, 'fg')
i.save('cat-band')

# 13. Protect the Fruit: the cat throws an apple at King Rat.
i = Icon(74, '#8ccb58')
d = i.d('bg')
for r in range(4):
    for q in range(4):
        if (r+q) % 2: d.rectangle((q*19, r*19, q*19+18, r*19+18), fill='#7fbd4c')
i.put(cell('harvest/king', 64, 72, 4), 47, 30)
i.put(cell('harvest/crate', 32, 28, 1), 44, 66); i.put(cell('harvest/crate', 32, 28, 1), 73, 66)
i.put(cell('harvest/guards', 48, 56, 3, 0), 14, 57)
i.put(cell('harvest/shots', 20, 20, 0, 0), 15, 27)
t = i.d('top')
for x in (12, 15, 18): t.line((x, 35, x, 39), fill='white')
i.save('protect-the-fruit')

# 14. Whack-a-Rat: a tomato hits the rat that popped up.
i = Icon(43, '#8ccb58', '#80bf4d', mid=(21, 26))
i.put(cell('harvest/burrow', 56, 36, 0), 21, 33); r = cell('harvest/rats', 40, 48, 6, 0); i.put(r.crop((0, 0, r.width, r.height-3)), 21, 21)
i.put(cell('harvest/burrow', 56, 36, 1), 21, 36)
i.put(cell('harvest/fruit_burst', 32, 32, 1, 0), 29, 10, 'top')
i.save('whack-a-rat')

# 15. Juice Slide: a drink slides into its twin while a cat waits for the bigger one.
i = Icon(74, '#ffd98a', '#ffcf70', mid=(37, 18))
d = i.d('bg'); d.rectangle((0, 28, 73, 73), fill='#c07c44'); d.rectangle((0, 28, 73, 30), fill='#e8b478'); d.rectangle((0, 31, 73, 31), fill='#7c4a28')
for y in (45, 59): d.line((0, y, 73, y), fill='#a86a38')
i.put(cell('harvest/sip_cats', 40, 32, 1, 0), 38, 17)
g = cell('harvest/sip_drinks', 56, 64, 4); i.put(g, 25, 50); i.put(g, 56, 48)
t = i.d('top')
for y, x in ((44, 3), (52, 0), (60, 3)): t.line((x, y, x+7, y), fill='white')
i.spark(41, 40, 3); i.spark(41, 63, 3); i.spark(41, 51, 2, (255, 236, 130, 255))
i.save('slide-and-sip')

# 16. Build the Igloo: the last piece drops into the full rows, which are freezing already.
i = Icon(74, '#24376e', '#2c4482', mid=(37, 24))
def ice(col, row, x, y, layer='fg'): i.put(cell('ski/igloo_blocks', 12, 12, col, row, False), x*12+7, y*12+7, layer)
for y, r in ((4, [(2, 0), (10, 0), (8, 0), None, (2, 1), (8, 1)]), (5, ['*']*6)):
    for x, c in enumerate(r):
        if c == '*': ice(0, 7, x, y)
        elif c: ice(c[0], c[1], x, y)
ice(6, 6, 0, 3); ice(8, 6, 1, 3); ice(2, 3, 4, 3); ice(8, 3, 5, 3)
for x, y, c in ((2, 1, 2), (3, 1, 14), (4, 1, 8), (3, 2, 1)): ice(c, 2, x, y)
t = i.d('top')
for x in (38, 48): t.line((x, 41, x, 45), fill='white')
for x, y in ((8, 64), (32, 70), (62, 62)): i.spark(x, y, 3)
i.save('build-the-igloo')

# 18. Patch the Ice: the last block goes into a hole full of fruity ice.
i = Icon(74, '#b4dcf2', '#a6d3ee', mid=(37, 30))
def corner(x, y, *open_): i.put(cell('ski/ice_water', 20, 20, sum(open_), y % 3*3+x % 3, False), x*20+7, y*20+7)
hole = {(0, 0), (1, 0), (2, 0), (0, 1), (1, 1), (2, 1), (0, 2), (1, 2), (2, 2)}
for y in range(4):
    for x in range(4): corner(x, y, ((x-1, y-1) in hole), 2*((x, y-1) in hole), 4*((x-1, y) in hole), 8*((x, y) in hole))
def ice(shape, x, y, layer='fg'):
    p = cell('ski/ice_blocks', 84, 66, shape, 0); i.put(p, x+p.width/2, y+p.height/2, layer)
ice(13, 6, 6); ice(0, 46, 26)
ice(3, 31, -2, 'top')
i.spark(10, 68, 3); i.spark(67, 66, 3); i.spark(70, 8, 2)
i.save('patch-the-ice')
# 19. Hook a Fish: the clownfish is on the hook, the float is in the green zone.
i = Icon(74, '#2f9ad6', '#3da8e0', mid=(26, 8))
i.put(sheet('summer/hook_bed').crop((70, 68, 144, 100)), 37, 66, 'bg')
d = i.d('bg'); d.rectangle((0, 0, 73, 7), fill='#8fd6f6'); d.rectangle((0, 8, 73, 9), fill='white'); d.rectangle((0, 11, 73, 11), fill='#a8f0f8')
i.put(cell('summer/hook_fish', 48, 48, 1, 0), 22, 37)
d = i.d('top'); d.line((40, 0, 40, 29), fill='white')
bar = sheet('summer/hook_bar'); i.put(bar.crop((0, 0, 24, 54)), 60, 36); i.put(bar.crop((0, 174, 24, 182)), 60, 65)
i.put(sheet('summer/hook_zone').crop((0, 0, 19, 42)).resize((19, 30), 0), 60, 34, 'top')
i.put(cell('summer/hook_bits', 24, 24, 3), 60, 34, 'top')
for x, y, r in ((9, 22, 2), (6, 29, 1), (42, 52, 2)): d.ellipse((x-r, y-r, x+r, y+r), outline='#d8f6ff')
i.save('hook-a-fish')

# 17. Ski Race: down the track with a boost, just ahead of two other cats and past a rock.
i = Icon(86, '#7db4ec', rays=False)
b = i.d('bg'); b.rectangle((0, 0, 7, 86), fill='#f7fbff'); b.rectangle((78, 0, 86, 86), fill='#f7fbff')
for x in (7, 78): b.line((x, 0, x, 86), fill='#e2434a')
for x in (24, 30, 55, 61): b.line((x, 0, x, 60), fill='#a9cdf4')
sk = lambda col, row: cell('ski/race_cats', 46, 66, col, row)
th = lambda x, y, w, h: sheet('ski/race_things').crop((x, y, x+w, y+h))
i.put(sk(0, 1), 17, 24); i.put(sk(3, 3), 71, 22)
i.put(th(35, 88, 36, 32), 18, 71); i.put(th(146, 88, 28, 30), 71, 66)
t = i.d('fg')
for x, y, w, c in ((41, 2, 4, '#f97a22'), (38, 6, 10, '#f97a22'), (40, 4, 6, '#ffc23a'), (36, 11, 14, '#f97a22'), (39, 9, 8, '#ffc23a'), (41, 12, 4, '#fff7cc')): t.rectangle((x, y, x+w, y+9), fill=c)
i.put(sk(6, 0), 43, 46)
for x, y in ((58, 80), (30, 44), (57, 44)): i.spark(x, y, 3 if y > 60 else 2)
i.save('ski-race')

# 21. Lucky Coco: the middle shell goes up, and the fruit was under it.
i = Icon(86, '#5cc8ee', '#74d4f4', mid=(43, 46))
d = i.d('bg'); d.ellipse((-22, 47, 107, 140), fill='#2f9a4c'); d.ellipse((-18, 51, 103, 140), fill='#fff6ea'); d.ellipse((-15, 54, 100, 140), fill='#ff7f97')
for x, y in ((30, 80), (56, 80), (43, 82)): d.line((x, y, x, y+1), fill='#8e2b46')
d.ellipse((30, 69, 56, 77), fill='#d95a76')
down = cell('summer/coco_shells', 48, 44, 0); up = cell('summer/coco_shells', 48, 44, 2)
i.put(down, 14, 61); i.put(down, 72, 61); i.put(cell('summer/coco_fruits', 28, 28, 0), 43, 60); i.put(up, 43, 22)
for x, y in ((14, 30), (73, 27), (27, 45), (60, 45)): i.spark(x, y, 3)
i.save('lucky-coco')

# 21. Fruit Shooter: the cat throws a berry up at rows of fruit.
i = Icon(74, '#7fd2f2', '#72c8ec', mid=(37, 60))
i.d('bg').rectangle((0, 58, 73, 73), fill='#f4d694'); i.d('bg').rectangle((0, 56, 73, 57), fill='white'); i.d('bg').rectangle((0, 44, 73, 55), fill='#2f9ada')
for r, line in enumerate(((0, 1, 2, 5), (4, 2, 2, 3))):
    for c, k in enumerate(line): i.put(cell('summer/shoot_fruits', 24, 26, k, 0), 8+c*20-r*1, 9+r*18)
i.put(cell('summer/shoot_cats', 48, 56, 2, 0), 18, 57)
i.put(cell('summer/shoot_fruits', 24, 26, 2, 1), 46, 47)
t = i.d('top')
for x, y in ((41, 61), (37, 66)): t.rectangle((x, y, x+2, y+2), fill='white')
i.save('fruit-shooter')

# 22. Pyramid Tiles: a pyramid of picture tiles, the top one just picked up.
i = Icon(86, '#5cc0f0', '#7cd0f6', mid=(43, 40))
d = i.d('bg'); d.rectangle((0, 62, 86, 86), fill='#f4d594'); d.rectangle((0, 62, 86, 62), fill='#fff6d8')
tl = lambda kind, look: cell('desert/pyramid_tiles', 25, 31, kind, look)
for x, k in ((19, 5), (43, 1), (67, 2)): i.put(tl(k, 0), x, 66)
for x, k in ((31, 3), (55, 6)): i.put(tl(k, 0), x, 43)
i.put(tl(0, 1), 43, 18)
for x, y in ((17, 22), (70, 20), (12, 42), (75, 43)): i.spark(x, y, 3)
i.save('pyramid-tiles')

# 23. Cat Caravan: the cat's camel leads two more to a ruby.
i = Icon(86, '#f4d48c', '#f0c878', mid=(43, 40))
d = i.d('bg'); d.polygon(((8, 44), (34, 10), (62, 44)), fill='#e0a24e'); d.polygon(((34, 10), (62, 44), (40, 44)), fill='#bf7b38'); d.polygon(((28, 18), (34, 10), (41, 18)), fill='#ffe46a')
d.rectangle((0, 44, 86, 86), fill='#f6dd9f'); d.rectangle((0, 44, 86, 45), fill='#fbe7b4')
camel = lambda rug, step: sheet('desert/caravan_camels').crop((step*34, rug*36, step*34+34, rug*36+36))
def rides(x, y, rug, step, what, box, at):
    """a camel with something on its back, twice as large as in the game"""
    t = Image.new('RGBA', (34, 40)); t.alpha_composite(camel(rug, step), (0, 4)); t.alpha_composite(sheet('desert/caravan_'+what).crop(box), at)
    return t, x, y
for t, x, y in (rides(5, 60, 4, 2, 'finds', (72, 18, 90, 36), (6, 1)), rides(27, 60, 1, 0, 'finds', (0, 18, 18, 36), (6, 1)), rides(49, 60, 0, 1, 'rider', (0, 22, 20, 44), (5, 0))): i.put(t, x, y)
i.put(cell('desert/caravan_finds', 18, 18, 1), 74, 66)
for x, y in ((74, 52), (14, 20), (70, 22)): i.spark(x, y, 3)
i.save('cat-caravan')
# 24. Treasure Dig: a gold mask comes out of the sand, next to a scorpion.
i = Icon(74, '#b27c4a', None)
b = i.d('bg')
for y in range(4):
    for x in range(4):
        if (x+y) % 2: b.rectangle((x*23-9, y*23-9, x*23+13, y*23+13), fill='#a06c3e')
for k, (x, y) in enumerate(((-9, -9), (14, -9), (37, -9), (60, -9), (-9, 14), (60, 14), (-9, 60), (14, 60), (37, 60), (60, 60))):
    i.bg.alpha_composite(sheet('desert/dig_sand').crop((k%5*23, 0, k%5*23+23, 28)).crop((max(0, -x), max(0, -y), 23, 28)), (max(0, x), max(0, y)))
i.put(cell('desert/dig_treasures', 48, 48, 0, 0), 28, 36)
i.put(cell('desert/dig_scorpion', 27, 29, 0, 0), 60, 56)
i.put(cell('desert/dig_flag', 21, 25, 0, 0), 64, 18)
for x, y in ((6, 16), (52, 12), (8, 58)): i.spark(x, y, 3)
i.save('treasure-dig')

# 25. Ghost Light: a ghost cat caught in the lantern's light, two more pairs of eyes in the dark.
i = Icon(86, '#1c2350', None, mid=(43, 40))
i.bg.alpha_composite(sheet('manor/ghost_rooms').crop((240+77, 150, 240+163, 236)))
r = i.d('bg'); lit = sheet('manor/ghost_rooms').crop((77, 150, 163, 236))
m = Image.new('L', (86, 86)); ImageDraw.Draw(m).ellipse((10, 4, 76, 70), fill=130); ImageDraw.Draw(m).ellipse((14, 8, 72, 66), fill=255); i.bg.paste(lit, (0, 0), m)
i.put(cell('manor/ghost_ghosts', 56, 56, 4, 0), 43, 40)
i.put(cell('manor/ghost_keeper', 48, 56, 2, 0), 62, 66)
for x, y, k in ((14, 74, 0), (14, 14, 1)): i.put(cell('manor/ghost_ghosts', 56, 56, 6, k), x, y, 'top')
for x, y in ((20, 32), (66, 26)): i.spark(x, y, 3)
i.save('ghost-light')

# 26. Haunted Labyrinth: the cat runs for the candy with two ghost cats behind it, between the hedges.
i = Icon(64, '#51506e')
for y in range(6):
    for x in range(6): i.bg.alpha_composite(cell('manor/labyrinth_floors', 12, 12, (x*3+y) % 4, 0, False), (min(x*12-4, 52) if x else 0, min(y*12-4, 52) if y else 0))
for y, k in ((0, 0), (48, 1)):
    for x in range(6): i.bg.alpha_composite(cell('manor/labyrinth_walls', 12, 16, 10, (x+k) % 2, False), (max(x*12-4, 0), y))
i.put(cell('manor/labyrinth_ghosts', 24, 26, 0, 3), 11, 24); i.put(cell('manor/labyrinth_ghosts', 24, 26, 1, 0), 14, 42)
i.put(cell('manor/labyrinth_cat', 22, 24, 1, 0), 38, 32)
i.put(cell('manor/labyrinth_small', 14, 16, 1, 0), 55, 28, 'top'); i.put(cell('manor/labyrinth_small', 14, 16, 4, 0), 56, 42, 'top'); i.spark(50, 21, 2)
i.save('haunted-labyrinth')

# 27. Purrfect Pour: a happy cat behind its glass, poured right up to the dashed line.
i = Icon(128, '#f2b441', '#ffd877', mid=(56, 56))
c = cell('manor/pour_cats', 148, 176, 3, 0); i.put(c, 42, 10+c.height//2)
g = cell('manor/pour_glass', 64, 106, 0, 0, False); line = 40
g.alpha_composite(sheet('manor/pour_glass').crop((128, 30, 192, line)), (0, 30)); g.alpha_composite(sheet('manor/pour_glass').crop((64, line, 128, 94)), (0, line))
g.alpha_composite(sheet('manor/pour_edges').crop((0, 18*6, 64, 19*6)), (0, 27)); g.alpha_composite(sheet('manor/pour_edges').crop((64, 28*6, 128, 29*6)), (0, line-2))
g.alpha_composite(sheet('manor/pour_edges').crop((128, 28*6, 192, 29*6)), (0, line-3))
i.put(g, 98, 77, 'top')
for x, y in ((10, 12), (100, 12), (118, 26)): i.spark(x, y, 4)
i.save('purrfect-pour')

# 28. Potion Sort: a bottle pours its blue potion onto the blue of another, the wizard looks on.
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'potion_art'))
import make_sheets as P
i = Icon(108, '#3c2f7a', '#55449e', mid=(54, 42))
i.put(P.wizard_bust(), 25, 79)
p = Image.new('RGBA', (108, 108)); P.paint(p, 3, 0, 83, 45, [P.PUR, P.BLU]); i.put(p, 54, 54)
p = Image.new('RGBA', (108, 108)); P.paint(p, 3, 16, 83, 31, [P.YEL, P.RED, P.BLU]); i.put(p, 54, 54)
i.d('fg').rectangle((82, 37, 84, 73), fill='#'+P.BLU)
for x, y in ((14, 14), (94, 15), (58, 88)): i.spark(x, y, 4)
i.save('potion-sort')
